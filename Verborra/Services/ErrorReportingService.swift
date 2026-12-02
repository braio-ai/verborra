import Foundation
import os
import Sentry
import SystemConfiguration

// MARK: - ErrorReportingService (issue #30, ADR-0007, rule logging/error-reporting)

/// The only owner of the Sentry SDK. Nothing starts, writes or connects until the user opts in
/// (`apply(enabled: true)`) in a build that has a DSN. Log entries reach it through `DiagnosticLogger.remoteSink`.
@MainActor
@Observable
final class ErrorReportingService {
    /// The SDK calls, injected so tests never start the real SDK.
    struct Backend: Sendable {
        var start: @Sendable (Options) -> Void
        var close: @Sendable () -> Void
        var capture: @Sendable (ReportPayload, _ tags: [String: String]) -> Void
    }

    static let debugFlagKey = "errorReportingInDebug"

    /// `~/Library/Caches/ai.braio.verborra/ErrorReports`: the SDK's install ID and unsent reports.
    static var defaultCacheDirectory: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ai.braio.verborra", isDirectory: true)
            .appendingPathComponent("ErrorReports", isDirectory: true)
    }

    private(set) var isRunning = false

    /// Limit `report-events-per-fingerprint`: later events of one fingerprint in a launch become breadcrumbs.
    nonisolated static let eventsPerFingerprint = 3
    /// A `Recording error shown` this soon after another event repeats that event's failure (R9).
    nonisolated static let duplicateWindow: TimeInterval = 30
    /// Marks the breadcrumbs this service makes; `beforeBreadcrumb` drops every other one.
    nonisolated static let breadcrumbOrigin = "verborra"
    /// Log keys whose last value becomes a scope tag, and the tag's name.
    nonisolated static let tagKeys: [String: String] = [
        "mode": "mode", "model": "model", "bluetooth": "bluetooth", "warm": "warm", "selection": "selection",
        "mechanism": "mechanism", "transport": "input_transport", "family": "input_family"
    ]

    private struct RouterState {
        var tags: [String: String] = [:]
        var eventCounts: [[String]: Int] = [:]
        var lastEventAt: Date?
    }

    private let dsn: String
    private let isDebugBuild: Bool
    private let defaults: UserDefaults
    private let cacheDirectory: URL
    private let baseRedactions: @Sendable () -> [String]
    private let log = DiagnosticLogger.logger(for: .lifecycle)
    private let queue = DispatchQueue(label: "ai.braio.verborra.errorReporting", qos: .utility)
    @ObservationIgnored private weak var deviceManager: AudioDeviceManager?
    // Read on the service queue, so these are thread-safe values, never main-actor state.
    nonisolated private let backend: Backend
    nonisolated private let now: @Sendable () -> Date
    nonisolated private let redactionSnapshot = OSAllocatedUnfairLock(initialState: [String]())
    nonisolated private let routerState = OSAllocatedUnfairLock(initialState: RouterState())
    nonisolated private let scrubber: ErrorReportScrubber

    init(
        dsn: String?,
        isDebugBuild: Bool,
        defaults: UserDefaults,
        cacheDirectory: URL,
        backend: Backend,
        redactions: @escaping @Sendable () -> [String],
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.dsn = dsn ?? ""
        self.isDebugBuild = isDebugBuild
        self.defaults = defaults
        self.cacheDirectory = cacheDirectory
        self.backend = backend
        self.baseRedactions = redactions
        self.now = now
        let snapshot = redactionSnapshot
        self.scrubber = ErrorReportScrubber(redactions: { snapshot.withLock { $0 } })
        refreshRedactions()
    }

    /// The user name, full name, home folder, computer name and local host name: never sent.
    nonisolated static func identityRedactions() -> [String] {
        let computerName = SCDynamicStoreCopyComputerName(nil, nil) as String?
        let hostName = SCDynamicStoreCopyLocalHostName(nil) as String?
        return [NSUserName(), NSFullUserName(), NSHomeDirectory(), computerName, hostName]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
    }

    /// Keeps the names and UIDs of the input devices in the redaction list (R12). Called once `AppController` exists.
    func watchDevices(_ manager: AudioDeviceManager) {
        deviceManager = manager
        refreshRedactions()
        observeDevices(manager)
    }

    private func observeDevices(_ manager: AudioDeviceManager) {
        withObservationTracking {
            _ = manager.devices
        } onChange: { [weak self, weak manager] in
            Task { @MainActor in
                guard let self, let manager else { return }
                self.refreshRedactions()
                self.observeDevices(manager)
            }
        }
    }

    private func refreshRedactions() {
        let devices = (deviceManager?.devices ?? [])
            .filter { !$0.isSystemDefaultEntry }
            .flatMap { [$0.name, $0.uid] }
        let list = baseRedactions() + devices
        redactionSnapshot.withLock { $0 = list }
    }

    /// A DSN is built in, and a DEBUG build sends only with `errorReportingInDebug`.
    var isAvailable: Bool {
        !dsn.isEmpty && (!isDebugBuild || defaults.bool(forKey: Self.debugFlagKey))
    }

    /// Starts or stops reporting to match the user's consent. Off also deletes the install ID and unsent reports.
    func apply(enabled: Bool) {
        guard enabled, isAvailable else {
            DiagnosticLogger.remoteSink.withLock { $0 = nil }
            if isRunning {
                backend.close()
                isRunning = false
                log.info("Error reporting stopped")
            }
            try? FileManager.default.removeItem(at: cacheDirectory)
            return
        }
        guard !isRunning else { return }
        refreshRedactions()
        backend.start(Self.makeOptions(
            dsn: dsn, version: Self.bundleVersion, isDebugBuild: isDebugBuild, cacheDirectory: cacheDirectory
        ))
        // The sink runs on the logging thread (audio, event tap, watchdog): it only enqueues a copy.
        let queue = self.queue
        DiagnosticLogger.remoteSink.withLock { $0 = { entry in queue.async { self.route(entry) } } }
        isRunning = true
        log.info("Error reporting started")
    }

    // MARK: - Consent (A4)

    /// The one-time question for users who finished onboarding before reporting existed.
    func needsPrompt(onboardingCompleted: Bool, answered: Bool) -> Bool {
        onboardingCompleted && !answered && isAvailable
    }

    /// Stores the user's answer (onboarding, the alert or Settings) and applies it at once.
    func recordAnswer(_ enabled: Bool, settings: AppSettings) {
        let old = settings.isErrorReportingEnabled
        settings.isErrorReportingEnabled = enabled
        settings.hasAnsweredErrorReportingPrompt = true
        if old != enabled {
            DiagnosticLogger.logger(for: .settings).info("Error reporting changed", metadata: [
                "old": String(old), "new": String(enabled)
            ])
        }
        apply(enabled: enabled)
    }

    // MARK: - Routing (serial queue)

    /// Maps one log entry to an event or a breadcrumb. Runs on the service queue; reads no main-actor state.
    nonisolated func route(_ entry: LogEntry) {
        guard var payload = scrubber.payload(for: entry) else { return }
        let time = now()
        let (kind, data, message, fingerprint) = (payload.kind, payload.data, payload.message, payload.fingerprint)
        let (newKind, tags) = routerState.withLock { state -> (ReportPayload.Kind, [String: String]) in
            for (key, tag) in Self.tagKeys {
                if let value = data[key] { state.tags[tag] = value }
            }
            guard case .event = kind else { return (kind, state.tags) }
            if message == "Recording error shown",
               let last = state.lastEventAt, time.timeIntervalSince(last) < Self.duplicateWindow {
                return (.breadcrumb(level: .error), state.tags)
            }
            if message == "Uncaught exception" {
                // The crash handler reports the same exception with its stack trace.
                return (.breadcrumb(level: .error), state.tags)
            }
            let count = state.eventCounts[fingerprint, default: 0] + 1
            state.eventCounts[fingerprint] = count
            guard count <= Self.eventsPerFingerprint else { return (.breadcrumb(level: .error), state.tags) }
            state.lastEventAt = time
            return (kind, state.tags)
        }
        payload.kind = newKind
        backend.capture(payload, tags)
    }

    // MARK: - SDK options

    nonisolated static func makeOptions(
        dsn: String, version: String, isDebugBuild: Bool, cacheDirectory: URL
    ) -> Options {
        let options = Options()
        options.dsn = dsn
        options.debug = false
        options.cacheDirectoryPath = cacheDirectory.path
        options.environment = isDebugBuild ? "debug" : (version.contains("-") ? "prerelease" : "release")
        // Release and dist stay the SDK default: ai.braio.verborra@<version>+<build>.
        options.sendDefaultPii = false
        // No swizzling: the SDK never sees URLSession (no auth headers, URLs or bodies) and never
        // turns uncaught NSExceptions into crashes (D4, R4).
        options.enableSwizzling = false
        options.enableUncaughtNSExceptionReporting = false
        options.enableAutoBreadcrumbTracking = false
        options.enableNetworkBreadcrumbs = false
        options.enableNetworkTracking = false
        options.enableCaptureFailedRequests = false
        options.enableAutoPerformanceTracing = false
        options.enableMetricKit = false
        // When on, a crash report carries strings read from memory.
        options.enableMemoryIntrospection = false
        options.enableLogs = false
        options.enableCrashHandler = true
        options.enableAppHangTracking = true
        options.enableAutoSessionTracking = true
        // One session per launch (D5): the SDK would start another after each 30 s without focus.
        options.sessionTrackingIntervalMillis = UInt.max
        // Log events are captured on the service queue, whose stack says nothing about the failure.
        options.attachStacktrace = false
        options.maxBreadcrumbs = 50
        options.beforeSend = { event in
            let event = scrub(event)
            // A crash is sent on the next launch, when the current stage says nothing about it.
            if event.level != .fatal, event.tags?["stage"] == nil {
                event.tags = (event.tags ?? [:]).merging(["stage": currentStage()]) { old, _ in old }
            }
            return event
        }
        options.beforeBreadcrumb = { $0.origin == breadcrumbOrigin ? $0 : nil }
        return options
    }

    /// Layer 4 of the privacy rules for SDK-made events (crash, hang): only the install ID, no host or
    /// device name, no device hash, no time zone, and no user name in paths.
    nonisolated static func scrub(_ event: Event) -> Event {
        event.user = event.user?.userId.map { User(userId: $0) }
        event.serverName = nil
        event.request = nil
        if var context = event.context {
            for key in context.keys {
                context[key]?["timezone"] = nil
            }
            context["device"]?["name"] = nil
            // SHA-1 of the en0 hardware address, model and bundle ID: a hardware ID that survives opt-out.
            context["app"]?["device_app_hash"] = nil
            event.context = context
        }
        let stacks = [event.stacktrace]
            + (event.exceptions ?? []).map(\.stacktrace)
            + (event.threads ?? []).map(\.stacktrace)
        for frame in stacks.compactMap({ $0 }).flatMap(\.frames) {
            frame.package = frame.package.map(SensitiveMasker.maskHomePaths)
            frame.fileName = frame.fileName.map(SensitiveMasker.maskHomePaths)
        }
        for exception in event.exceptions ?? [] {
            exception.value = exception.value.map { SensitiveMasker.maskHomePaths(SensitiveMasker.maskSecrets($0)) }
        }
        for image in event.debugMeta ?? [] {
            image.codeFile = image.codeFile.map(SensitiveMasker.maskHomePaths)
        }
        return event
    }

    nonisolated static func makeBreadcrumb(_ payload: ReportPayload) -> Sentry.Breadcrumb {
        let level: ReportPayload.Level = switch payload.kind {
        case .event(let level), .breadcrumb(let level): level
        }
        let crumb = Sentry.Breadcrumb(level: sentryLevel(level), category: payload.category)
        crumb.message = payload.message
        crumb.origin = breadcrumbOrigin
        for (key, value) in payload.data {
            crumb.setData(value: value, key: key)
        }
        if let code = payload.errorCode {
            crumb.setData(value: code, key: "errorCode")
        }
        return crumb
    }

    nonisolated private static func sentryLevel(_ level: ReportPayload.Level) -> SentryLevel {
        switch level {
        case .error: .error
        case .warning: .warning
        case .info: .info
        }
    }

    nonisolated private static func currentStage() -> String {
        MainThreadWatchdog.hangContext.withLock { $0.stage }
    }

    // MARK: - Live SDK

    static let liveBackend = Backend(
        start: { options in
            SentrySDK.start(options: options)
            // The SDK starts a session when the app becomes active; a menu bar app may never do so (D5).
            // This is the hook the SDK offers hybrid SDKs; it is ignored when a session already runs.
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: Notification.Name("SentryHybridSdkDidBecomeActive"), object: nil)
            }
        },
        close: { SentrySDK.close() },
        capture: { payload, tags in
            SentrySDK.configureScope { $0.setTags(tags) }
            switch payload.kind {
            case .breadcrumb:
                SentrySDK.addBreadcrumb(makeBreadcrumb(payload))
            case .event(let level):
                let event = Event(level: sentryLevel(level))
                event.message = SentryMessage(formatted: payload.message)
                event.logger = payload.category
                var eventTags = ["category": payload.category, "stage": currentStage()]
                eventTags["error_code"] = payload.errorCode
                event.tags = eventTags
                event.extra = payload.data
                event.fingerprint = payload.fingerprint
                SentrySDK.capture(event: event)
            }
        }
    )

    private static var bundleVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
}
