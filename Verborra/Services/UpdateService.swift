import AppKit
import Foundation
import Observation
import Sparkle

// MARK: - UpdatePolicy (issue #3)

/// Pure decisions of the updater, kept apart from Sparkle so tests can call them.
enum UpdatePolicy {
    /// 7 days between reminders when the app cannot update itself (limits.md `update-reminder-interval`).
    static let defaultReminderInterval: TimeInterval = 604_800
    static let reminderIntervalKey = "updateReminderIntervalSeconds"
    static let reminderLastShownKey = "updateReminderLastShown"

    /// The updater never runs in DEBUG (tests, development) and never without the EdDSA public key.
    static func shouldStartUpdater(isDebugBuild: Bool, publicKey: String?) -> Bool {
        !isDebugBuild && !(publicKey ?? "").isEmpty
    }

    /// True when Sparkle can replace the bundle without asking for a password: the bundle and its folder
    /// are writable and the bundle belongs to the current user (as Sparkle's
    /// `SPUSystemNeedsAuthorizationAccessForBundlePath` decides).
    static func canUpdateInPlace(bundleURL: URL, fileManager: FileManager = .default) -> Bool {
        let bundlePath = bundleURL.path
        let folderPath = bundleURL.deletingLastPathComponent().path
        guard fileManager.isWritableFile(atPath: bundlePath),
              fileManager.isWritableFile(atPath: folderPath),
              let attributes = try? fileManager.attributesOfItem(atPath: bundlePath),
              let owner = attributes[.ownerAccountID] as? NSNumber else { return false }
        return owner.uint32Value == getuid()
    }

    /// The reminder interval from UserDefaults; a missing, zero or negative value means the default.
    static func reminderInterval(defaults: UserDefaults) -> TimeInterval {
        let value = defaults.double(forKey: reminderIntervalKey)
        return value > 0 ? value : defaultReminderInterval
    }

    static func shouldRemind(now: Date, lastShown: Date?, interval: TimeInterval) -> Bool {
        guard let lastShown else { return true }
        return now.timeIntervalSince(lastShown) >= interval
    }

    /// Sparkle ends every check that finds nothing with `SUNoUpdateError`, and a cancelled install with
    /// `SUInstallationCanceledError`; both are routine, not failures (rule `logging/levels`).
    static func isRoutineAbort(_ error: NSError) -> Bool {
        error.domain == SUSparkleErrorDomain
            && [SUError.noUpdateError.rawValue, SUError.installationCanceledError.rawValue].contains(Int32(error.code))
    }

    /// True when the network failed under the update: the user's situation, not a defect. A server error such as
    /// 404 has no URL error under it and stays a failure, because it can mean a broken release.
    static func isNetworkAbort(_ error: NSError) -> Bool {
        let chain = errorChain(error)
        return chain.count > 1 && chain.last?.domain == NSURLErrorDomain
    }

    /// What the "Update aborted" entry says: the top error, its cause and the host that failed. The descriptions can
    /// hold the full URL, so `ErrorReportScrubber` keeps them on the Mac.
    static func abortDetails(_ error: NSError) -> [String: String] {
        var details = [
            "domain": error.domain, "code": String(error.code), "description": error.localizedDescription
        ]
        let chain = errorChain(error)
        if chain.count > 1, let cause = chain.last {
            details["underlyingDomain"] = cause.domain
            details["underlyingCode"] = String(cause.code)
            details["underlyingDescription"] = cause.localizedDescription
        }
        details["host"] = chain.lazy.compactMap { $0.userInfo[NSURLErrorFailingURLErrorKey] as? URL }.first?.host()
        return details
    }

    /// The error and its underlying errors, outermost first. Ends at a URL error: `URLSession` puts a CFNetwork
    /// error with the same code under it, which would hide `NSURLErrorDomain`.
    private static func errorChain(_ error: NSError) -> [NSError] {
        var chain = [error]
        while let last = chain.last, last.domain != NSURLErrorDomain,
              let next = last.userInfo[NSUnderlyingErrorKey] as? NSError {
            chain.append(next)
        }
        return chain
    }
}

// MARK: - UpdateServiceProtocol

@MainActor
protocol UpdateServiceProtocol: AnyObject {
    var canCheckForUpdates: Bool { get }
    var automaticallyChecksForUpdates: Bool { get set }
    var pendingUpdateVersion: String? { get }
    func start()
    func checkForUpdates()
}

// MARK: - UpdateService

/// The only place that talks to Sparkle (rule `platform/updates`).
@MainActor
@Observable
final class UpdateService: NSObject, UpdateServiceProtocol, SPUUpdaterDelegate, SPUStandardUserDriverDelegate {
    static let errorDomain = "ai.braio.verborra.update"

    /// Mirrored from `SPUUpdater` by KVO, so SwiftUI redraws the menu item.
    private(set) var canCheckForUpdates = false
    /// Mirrored from `SPUUpdater` by KVO, so the Settings toggle does not snap back; the setter writes the updater.
    var automaticallyChecksForUpdates = false {
        didSet {
            guard controller.updater.automaticallyChecksForUpdates != automaticallyChecksForUpdates else { return }
            controller.updater.automaticallyChecksForUpdates = automaticallyChecksForUpdates
        }
    }
    /// A version found by a scheduled check that the user has not looked at yet (menu bar badge).
    private(set) var pendingUpdateVersion: String?

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let canUpdateInPlace: () -> Bool
    @ObservationIgnored private let presentReminder: (String) -> Void
    @ObservationIgnored private var controller: SPUStandardUpdaterController!
    @ObservationIgnored private var observations: [NSKeyValueObservation] = []
    @ObservationIgnored private let log = DiagnosticLogger.logger(for: .update)

    init(
        defaults: UserDefaults = .standard,
        bundleURL: URL = Bundle.main.bundleURL,
        now: @escaping () -> Date = Date.init,
        canUpdateInPlace: (() -> Bool)? = nil,
        presentReminder: ((String) -> Void)? = nil
    ) {
        self.defaults = defaults
        self.now = now
        self.canUpdateInPlace = canUpdateInPlace ?? { UpdatePolicy.canUpdateInPlace(bundleURL: bundleURL) }
        self.presentReminder = presentReminder ?? { Self.showReminderAlert(version: $0, bundleURL: bundleURL) }
        super.init()
        controller = SPUStandardUpdaterController(startingUpdater: false, updaterDelegate: self, userDriverDelegate: self)
        let updater = controller.updater
        observations = [
            updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
                let value = updater.canCheckForUpdates
                MainActor.assumeIsolated { self?.canCheckForUpdates = value }
            },
            updater.observe(\.automaticallyChecksForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
                let value = updater.automaticallyChecksForUpdates
                MainActor.assumeIsolated {
                    guard let self, self.automaticallyChecksForUpdates != value else { return }
                    self.automaticallyChecksForUpdates = value
                }
            }
        ]
    }

    // MARK: Public API

    func start() {
        #if DEBUG
        let isDebugBuild = true
        #else
        let isDebugBuild = false
        #endif
        let publicKey = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String
        guard UpdatePolicy.shouldStartUpdater(isDebugBuild: isDebugBuild, publicKey: publicKey) else {
            log.info("Updater not started", metadata: [
                "reason": (publicKey ?? "").isEmpty ? "missingPublicKey" : "debugBuild"
            ])
            return
        }
        controller.startUpdater()
        log.info("Updater started", metadata: [
            "automaticChecks": String(controller.updater.automaticallyChecksForUpdates)
        ])
    }

    func checkForUpdates() {
        log.info("Check for Updates pressed")
        controller.checkForUpdates(nil)
    }

    /// Stops a scheduled update that would need a password; a check the user started always proceeds.
    func checkMayProceed(version: String, userInitiated: Bool) throws {
        guard !userInitiated, !canUpdateInPlace() else {
            log.info("Update may proceed", metadata: ["version": version, "userInitiated": String(userInitiated)])
            return
        }
        pendingUpdateVersion = version
        let current = now()
        let lastShown = defaults.object(forKey: UpdatePolicy.reminderLastShownKey) as? Date
        if UpdatePolicy.shouldRemind(now: current, lastShown: lastShown,
                                     interval: UpdatePolicy.reminderInterval(defaults: defaults)) {
            defaults.set(current, forKey: UpdatePolicy.reminderLastShownKey)
            log.info("Update reminder shown", metadata: ["version": version])
            presentReminder(version)
        }
        throw NSError(domain: Self.errorDomain, code: 1, userInfo: [
            NSLocalizedDescriptionKey: "Scheduled update stopped: the app folder is not writable by the user"
        ])
    }

    func deferredUpdateShown(version: String) {
        pendingUpdateVersion = version
        log.info("Update available, shown in the menu bar", metadata: ["version": version])
    }

    func updateReceivedAttention() {
        pendingUpdateVersion = nil
    }

    // MARK: SPUUpdaterDelegate

    func updater(_ updater: SPUUpdater, shouldProceedWithUpdate updateItem: SUAppcastItem,
                 updateCheck: SPUUpdateCheck) throws {
        try checkMayProceed(version: updateItem.displayVersionString, userInitiated: updateCheck == .updates)
    }

    func updater(_ updater: SPUUpdater, didAbortWithError error: Error) {
        let nsError = error as NSError
        if nsError.domain == Self.errorDomain {
            log.info("Update stopped", metadata: ["reason": nsError.localizedDescription])
        } else if UpdatePolicy.isRoutineAbort(nsError) {
            log.info("Update check ended", metadata: [
                "code": String(nsError.code), "description": nsError.localizedDescription
            ])
        } else if UpdatePolicy.isNetworkAbort(nsError) {
            log.warn("Update aborted", metadata: UpdatePolicy.abortDetails(nsError))
        } else {
            log.error("Update aborted", parameters: UpdatePolicy.abortDetails(nsError))
        }
    }

    // MARK: SPUStandardUserDriverDelegate

    nonisolated var supportsGentleScheduledUpdateReminders: Bool { true }

    nonisolated func standardUserDriverShouldHandleShowingScheduledUpdate(
        _ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool
    ) -> Bool {
        immediateFocus
    }

    nonisolated func standardUserDriverWillHandleShowingUpdate(
        _ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState
    ) {
        guard !handleShowingUpdate else { return }
        let version = update.displayVersionString
        MainActor.assumeIsolated { deferredUpdateShown(version: version) }
    }

    nonisolated func standardUserDriverDidReceiveUserAttention(forUpdate update: SUAppcastItem) {
        MainActor.assumeIsolated { updateReceivedAttention() }
    }

    nonisolated func standardUserDriverWillFinishUpdateSession() {
        MainActor.assumeIsolated { updateReceivedAttention() }
    }

    // MARK: Reminder alert

    /// Reveals the app in Finder and never moves it (rule `platform/login-item`).
    private static func showReminderAlert(version: String, bundleURL: URL) {
        // Leave the Sparkle callback first; the alert is modal.
        DispatchQueue.main.async {
            let l10n = LocalizationManager.shared
            let alert = NSAlert()
            alert.messageText = l10n.string("update.reminder.title", args: version)
            alert.informativeText = l10n.string(
                "update.reminder.message", args: bundleURL.deletingLastPathComponent().path
            )
            alert.addButton(withTitle: l10n.string("update.reminder.showInFinder"))
            alert.addButton(withTitle: l10n.string("update.reminder.later"))
            NSApp.activate(ignoringOtherApps: true)
            let response = alert.runModal()
            let log = DiagnosticLogger.logger(for: .update)
            if response == .alertFirstButtonReturn {
                log.info("Update reminder: Show in Finder pressed")
                NSWorkspace.shared.activateFileViewerSelecting([bundleURL])
            } else {
                log.info("Update reminder: Later pressed")
            }
        }
    }
}
