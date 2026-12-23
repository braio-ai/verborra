import Sparkle
import XCTest
@testable import Verborra

// MARK: - UpdateServiceTests (issue #3)

@MainActor
final class UpdateServiceTests: XCTestCase {
    private var tempFolders: [URL] = []
    private var suiteNames: [String] = []

    override func tearDown() {
        for folder in tempFolders {
            // Restore write access so the folder can be removed.
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
            try? FileManager.default.removeItem(at: folder)
        }
        for name in suiteNames {
            UserDefaults().removePersistentDomain(forName: name)
        }
        tempFolders = []
        suiteNames = []
        super.tearDown()
    }

    private func makeDefaults() -> UserDefaults {
        let name = "UpdateServiceTests.\(UUID().uuidString)"
        suiteNames.append(name)
        return UserDefaults(suiteName: name)!
    }

    // MARK: Info.plist

    func testInfoPlist_hasUpdateKeys() throws {
        let info = try XCTUnwrap(Bundle.main.infoDictionary)
        XCTAssertEqual(
            info["SUFeedURL"] as? String,
            "https://github.com/braio-ai/verborra/releases/latest/download/appcast.xml"
        )
        XCTAssertEqual((info["SUScheduledCheckInterval"] as? NSNumber)?.intValue, 86400)
        XCTAssertEqual(info["SUEnableAutomaticChecks"] as? Bool, true)
        XCTAssertEqual(info["SUAutomaticallyUpdate"] as? Bool, true)
        XCTAssertEqual(info["SUVerifyUpdateBeforeExtraction"] as? Bool, true)
        XCTAssertTrue(info["SUPublicEDKey"] is String, "SUPublicEDKey must be a String")
        XCTAssertNil(info["SUEnableSystemProfiling"], "no system profile is sent")
    }

    // MARK: Update policy

    func testShouldStartUpdater() {
        XCTAssertFalse(UpdatePolicy.shouldStartUpdater(isDebugBuild: true, publicKey: "key"))
        XCTAssertFalse(UpdatePolicy.shouldStartUpdater(isDebugBuild: false, publicKey: nil))
        XCTAssertFalse(UpdatePolicy.shouldStartUpdater(isDebugBuild: false, publicKey: ""))
        XCTAssertTrue(UpdatePolicy.shouldStartUpdater(isDebugBuild: false, publicKey: "key"))
    }

    func testIsRoutineAbort() {
        XCTAssertTrue(UpdatePolicy.isRoutineAbort(NSError(domain: SUSparkleErrorDomain, code: 1001)))
        XCTAssertTrue(UpdatePolicy.isRoutineAbort(NSError(domain: SUSparkleErrorDomain, code: 4007)))
        XCTAssertFalse(UpdatePolicy.isRoutineAbort(NSError(domain: SUSparkleErrorDomain, code: 2001)))
        XCTAssertFalse(UpdatePolicy.isRoutineAbort(NSError(domain: "other", code: 1001)))
    }

    /// Error 2001 as Sparkle 2.10.1 builds it for a failed feed fetch: 2001 around 2001 around the cause.
    private func feedError(cause: NSError?, failingURL: String? = nil) -> NSError {
        var innerInfo: [String: Any] = [NSLocalizedDescriptionKey: "inner text"]
        innerInfo[NSUnderlyingErrorKey] = cause
        innerInfo[NSURLErrorFailingURLErrorKey] = failingURL.flatMap(URL.init(string:))
        return NSError(domain: SUSparkleErrorDomain, code: 2001, userInfo: [
            NSLocalizedDescriptionKey: "outer text",
            NSUnderlyingErrorKey: NSError(domain: SUSparkleErrorDomain, code: 2001, userInfo: innerInfo)
        ])
    }

    /// `URLSession` puts a CFNetwork error under its own; the URL error is the one to name.
    private let offlineError = NSError(domain: NSURLErrorDomain, code: NSURLErrorNotConnectedToInternet, userInfo: [
        NSLocalizedDescriptionKey: "offline",
        NSUnderlyingErrorKey: NSError(domain: "kCFErrorDomainCFNetwork", code: -1009)
    ])

    func testAbortDetails() {
        let offline = feedError(cause: offlineError, failingURL: "https://example.com/secret/appcast.xml?q=1")
        XCTAssertEqual(UpdatePolicy.abortDetails(offline), [
            "domain": SUSparkleErrorDomain, "code": "2001", "description": "outer text",
            "underlyingDomain": NSURLErrorDomain, "underlyingCode": "-1009", "underlyingDescription": "offline",
            "host": "example.com"
        ])
        XCTAssertEqual(UpdatePolicy.abortDetails(feedError(cause: nil)), [
            "domain": SUSparkleErrorDomain, "code": "2001", "description": "outer text",
            "underlyingDomain": SUSparkleErrorDomain, "underlyingCode": "2001", "underlyingDescription": "inner text"
        ])
        let single = NSError(domain: "other", code: 7, userInfo: [NSLocalizedDescriptionKey: "text"])
        XCTAssertEqual(UpdatePolicy.abortDetails(single), ["domain": "other", "code": "7", "description": "text"])
    }

    func testIsNetworkAbort() {
        XCTAssertTrue(UpdatePolicy.isNetworkAbort(feedError(cause: offlineError)))
        XCTAssertFalse(UpdatePolicy.isNetworkAbort(feedError(cause: nil)), "an HTTP status such as 404 is a failure")
        XCTAssertFalse(UpdatePolicy.isNetworkAbort(NSError(domain: SUSparkleErrorDomain, code: 2001)))
    }

    func testCanUpdateInPlace() throws {
        let parent = FileManager.default.temporaryDirectory
            .appendingPathComponent("UpdateServiceTests-\(UUID().uuidString)")
        let bundle = parent.appendingPathComponent("X.app")
        try FileManager.default.createDirectory(at: bundle, withIntermediateDirectories: true)
        tempFolders.append(parent)

        XCTAssertTrue(UpdatePolicy.canUpdateInPlace(bundleURL: bundle))

        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: parent.path)
        XCTAssertFalse(UpdatePolicy.canUpdateInPlace(bundleURL: bundle))
    }

    func testShouldRemind() {
        let now = Date(timeIntervalSince1970: 1_000_000)
        XCTAssertTrue(UpdatePolicy.shouldRemind(now: now, lastShown: nil, interval: 60))
        XCTAssertFalse(UpdatePolicy.shouldRemind(now: now, lastShown: now.addingTimeInterval(-59), interval: 60))
        XCTAssertTrue(UpdatePolicy.shouldRemind(now: now, lastShown: now.addingTimeInterval(-60), interval: 60))
    }

    func testReminderInterval() {
        let defaults = makeDefaults()
        XCTAssertEqual(UpdatePolicy.reminderInterval(defaults: defaults), 604_800)
        defaults.set(0.0, forKey: "updateReminderIntervalSeconds")
        XCTAssertEqual(UpdatePolicy.reminderInterval(defaults: defaults), 604_800)
        defaults.set(-5.0, forKey: "updateReminderIntervalSeconds")
        XCTAssertEqual(UpdatePolicy.reminderInterval(defaults: defaults), 604_800)
        defaults.set(60.0, forKey: "updateReminderIntervalSeconds")
        XCTAssertEqual(UpdatePolicy.reminderInterval(defaults: defaults), 60)
    }

    // MARK: Update service

    private final class Probe {
        var now = Date(timeIntervalSince1970: 1_000_000)
        var writable = false
        var reminders: [String] = []
    }

    private func makeService(_ probe: Probe) -> UpdateService {
        UpdateService(
            defaults: makeDefaults(),
            bundleURL: URL(fileURLWithPath: "/Applications/Verborra.app"),
            now: { probe.now },
            canUpdateInPlace: { probe.writable },
            presentReminder: { probe.reminders.append($0) }
        )
    }

    func testScheduledUpdate_notWritable_throwsAndRemindsOncePerInterval() {
        let probe = Probe()
        let service = makeService(probe)

        XCTAssertThrowsError(try service.checkMayProceed(version: "2.1.0", userInitiated: false)) { error in
            XCTAssertEqual((error as NSError).domain, UpdateService.errorDomain)
        }
        XCTAssertEqual(probe.reminders, ["2.1.0"])
        XCTAssertEqual(service.pendingUpdateVersion, "2.1.0")

        probe.now = probe.now.addingTimeInterval(3_600)
        XCTAssertThrowsError(try service.checkMayProceed(version: "2.1.0", userInitiated: false))
        XCTAssertEqual(probe.reminders.count, 1, "a second check inside the interval must not remind")

        probe.now = probe.now.addingTimeInterval(UpdatePolicy.defaultReminderInterval)
        XCTAssertThrowsError(try service.checkMayProceed(version: "2.1.0", userInitiated: false))
        XCTAssertEqual(probe.reminders.count, 2, "a check after the interval reminds again")
    }

    func testUserInitiatedUpdate_notWritable_proceedsWithoutReminder() {
        let probe = Probe()
        let service = makeService(probe)

        XCTAssertNoThrow(try service.checkMayProceed(version: "2.1.0", userInitiated: true))
        XCTAssertTrue(probe.reminders.isEmpty)
    }

    func testScheduledUpdate_writable_proceedsWithoutReminder() {
        let probe = Probe()
        probe.writable = true
        let service = makeService(probe)

        XCTAssertNoThrow(try service.checkMayProceed(version: "2.1.0", userInitiated: false))
        XCTAssertTrue(probe.reminders.isEmpty)
    }

    func testPendingUpdateVersion_setByDeferredUpdate_clearedByAttention() {
        let service = makeService(Probe())

        service.deferredUpdateShown(version: "2.1.0")
        XCTAssertEqual(service.pendingUpdateVersion, "2.1.0")

        service.updateReceivedAttention()
        XCTAssertNil(service.pendingUpdateVersion)
    }

    func testGentleReminders_showOnlyInImmediateFocus() {
        let service = makeService(Probe())

        XCTAssertTrue(service.supportsGentleScheduledUpdateReminders)
        XCTAssertTrue(service.standardUserDriverShouldHandleShowingScheduledUpdate(.empty(), andInImmediateFocus: true))
        XCTAssertFalse(service.standardUserDriverShouldHandleShowingScheduledUpdate(.empty(), andInImmediateFocus: false))
    }

    // MARK: Menu bar and Settings

    func testUpdateStrings_existInEnglishAndRussian() throws {
        let keys = [
            "menu.checkForUpdates", "menu.updateAvailable", "settings.general.automaticUpdates",
            "update.reminder.title", "update.reminder.message", "update.reminder.showInFinder",
            "update.reminder.later"
        ]
        for language in [SupportedLanguage.en, .ru] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
            let manager = LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
            for key in keys {
                XCTAssertNotEqual(manager.string(key), key, "\(key) is missing in \(language.rawValue)")
            }
        }
    }

    private final class FakeUpdateService: UpdateServiceProtocol {
        var canCheckForUpdates = true
        var automaticallyChecksForUpdates = true
        var pendingUpdateVersion: String?
        func start() {}
        func checkForUpdates() {}
    }

    private func makeSettingsViewModel(updateService: UpdateServiceProtocol?) -> SettingsViewModel {
        let settings = AppSettings(keychainService: MockKeychainService())
        let folder = FileManager.default.temporaryDirectory
        return SettingsViewModel(
            settings: settings,
            promptsStore: PromptsStore(fileURL: folder.appendingPathComponent("test-prompts-\(UUID().uuidString).json")),
            vocabularyStore: VocabularyStore(
                fileURL: folder.appendingPathComponent("test-vocabularies-\(UUID().uuidString).json")
            ),
            audioDeviceManager: AudioDeviceManager(provider: MockAudioDeviceProvider(), settings: settings),
            updateService: updateService
        )
    }

    func testSettingsViewModel_automaticUpdateChecks() {
        let service = FakeUpdateService()
        let viewModel = makeSettingsViewModel(updateService: service)
        XCTAssertTrue(viewModel.automaticUpdateChecks)

        viewModel.setAutomaticUpdateChecks(false)
        XCTAssertFalse(service.automaticallyChecksForUpdates)
        XCTAssertFalse(viewModel.automaticUpdateChecks)

        let withoutService = makeSettingsViewModel(updateService: nil)
        XCTAssertFalse(withoutService.automaticUpdateChecks)
        withoutService.setAutomaticUpdateChecks(true)
        XCTAssertFalse(withoutService.automaticUpdateChecks)
    }
}
