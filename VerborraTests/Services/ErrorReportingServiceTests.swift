import Sentry
import XCTest
@testable import Verborra

// MARK: - ErrorReportingServiceTests (issue #30)

@MainActor
final class ErrorReportingServiceTests: XCTestCase {
    private nonisolated static let dsn = "https://key@o0.ingest.de.sentry.io/0"

    /// Records what the service asks of the SDK.
    private final class SpyBackend: @unchecked Sendable {
        private let lock = NSLock()
        private var _starts: [Options] = []
        private var _closes = 0
        private var _captures: [(payload: ReportPayload, tags: [String: String])] = []

        var starts: [Options] { lock.withLock { _starts } }
        var closes: Int { lock.withLock { _closes } }
        var captures: [(payload: ReportPayload, tags: [String: String])] { lock.withLock { _captures } }

        var backend: ErrorReportingService.Backend {
            ErrorReportingService.Backend(
                start: { options in self.lock.withLock { self._starts.append(options) } },
                close: { self.lock.withLock { self._closes += 1 } },
                capture: { payload, tags in self.lock.withLock { self._captures.append((payload, tags)) } }
            )
        }
    }

    private var tempFolders: [URL] = []
    private var suiteNames: [String] = []

    override func tearDown() {
        DiagnosticLogger.remoteSink.withLock { $0 = nil }
        for folder in tempFolders {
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
        let name = "ErrorReportingServiceTests.\(UUID().uuidString)"
        suiteNames.append(name)
        return UserDefaults(suiteName: name)!
    }

    private func makeCacheFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("ErrorReportingServiceTests-\(UUID().uuidString)")
            .appendingPathComponent("ErrorReports")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("report".utf8).write(to: folder.appendingPathComponent("envelope"))
        tempFolders.append(folder.deletingLastPathComponent())
        return folder
    }

    private func makeService(
        dsn: String? = dsn,
        isDebugBuild: Bool = false,
        defaults: UserDefaults? = nil,
        cacheDirectory: URL? = nil,
        spy: SpyBackend,
        redactions: @escaping @Sendable () -> [String] = { [] },
        now: @escaping @Sendable () -> Date = { Date() }
    ) throws -> ErrorReportingService {
        ErrorReportingService(
            dsn: dsn,
            isDebugBuild: isDebugBuild,
            defaults: defaults ?? makeDefaults(),
            cacheDirectory: try cacheDirectory ?? makeCacheFolder(),
            backend: spy.backend,
            redactions: redactions,
            now: now
        )
    }

    private var hasRemoteSink: Bool {
        DiagnosticLogger.remoteSink.withLock { $0 != nil }
    }

    // MARK: Info.plist

    func testInfoPlistDeclaresSentryDSN() {
        XCTAssertTrue(Bundle.main.infoDictionary?["SentryDSN"] is String)
    }

    // MARK: SDK types in a hosted test

    func testHostedTestCanBuildSentryEvent() {
        let event = Event(level: .error)
        event.serverName = "host"
        XCTAssertEqual(event.serverName, "host")
    }

    // MARK: Gating

    func testFreshDefaults_reportingIsOffAndUnanswered() {
        let keys = ["errorReportingEnabled", "errorReportingPromptAnswered"]
        let saved = keys.map { UserDefaults.standard.object(forKey: $0) }
        defer {
            for (key, value) in zip(keys, saved) { UserDefaults.standard.set(value, forKey: key) }
        }
        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        let settings = AppSettings(keychainService: MockKeychainService())
        XCTAssertFalse(settings.isErrorReportingEnabled)
        XCTAssertFalse(settings.hasAnsweredErrorReportingPrompt)
    }

    func testApplyFalse_neverStarts() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        service.apply(enabled: false)
        XCTAssertTrue(spy.starts.isEmpty)
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(hasRemoteSink)
    }

    func testEmptyDSN_isUnavailableAndNeverStarts() throws {
        for dsn in [nil, ""] as [String?] {
            let spy = SpyBackend()
            let service = try makeService(dsn: dsn, spy: spy)
            XCTAssertFalse(service.isAvailable)
            service.apply(enabled: true)
            XCTAssertTrue(spy.starts.isEmpty)
            XCTAssertFalse(hasRemoteSink)
        }
    }

    func testDebugBuild_startsOnlyWithTheDebugFlag() throws {
        let spy = SpyBackend()
        let defaults = makeDefaults()
        let service = try makeService(isDebugBuild: true, defaults: defaults, spy: spy)
        XCTAssertFalse(service.isAvailable)
        service.apply(enabled: true)
        XCTAssertTrue(spy.starts.isEmpty)
        XCTAssertFalse(hasRemoteSink)

        defaults.set(true, forKey: "errorReportingInDebug")
        XCTAssertTrue(service.isAvailable)
        service.apply(enabled: true)
        XCTAssertEqual(spy.starts.count, 1)
        XCTAssertTrue(hasRemoteSink)
    }

    func testApplyTrueThenFalse_startsOnceClosesOnceAndDeletesTheCache() throws {
        let spy = SpyBackend()
        let cache = try makeCacheFolder()
        let service = try makeService(cacheDirectory: cache, spy: spy)

        service.apply(enabled: true)
        service.apply(enabled: true)
        XCTAssertEqual(spy.starts.count, 1)
        XCTAssertTrue(service.isRunning)
        XCTAssertTrue(hasRemoteSink)

        service.apply(enabled: false)
        XCTAssertEqual(spy.closes, 1)
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(hasRemoteSink)
        XCTAssertFalse(FileManager.default.fileExists(atPath: cache.path))
    }

    // MARK: Routing

    private final class Clock: @unchecked Sendable {
        private let lock = NSLock()
        private var _now = Date(timeIntervalSince1970: 1_000_000)
        var now: Date { lock.withLock { _now } }
        func advance(_ seconds: TimeInterval) { lock.withLock { _now += seconds } }
    }

    private func errorEntry(
        _ message: String, code: String?, category: LogCategory = .audio, parameters: [String: String]? = nil
    ) -> LogEntry {
        let context = ErrorContext(
            description: message, method: "m()", parameters: parameters, errorCode: code, state: nil, breadcrumbs: []
        )
        return LogEntry(level: .error, category: category, sessionId: "s", message: message, error: context)
    }

    func testRoute_errorIsEvent_expectedCodeIsBreadcrumb() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        service.route(errorEntry("Audio setup failed", code: "engineStartFailed"))
        service.route(errorEntry("Microphone permission denied", code: "microphonePermissionDenied"))
        XCTAssertEqual(spy.captures.map(\.payload.kind), [.event(level: .error), .breadcrumb(level: .error)])
    }

    func testRoute_fourthEventOfOneFingerprint_isBreadcrumb() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        for _ in 0..<4 {
            service.route(errorEntry("Engine stopped unexpectedly", code: "deviceError"))
        }
        service.route(errorEntry("Ring buffer overflow", code: "ringBufferOverflow"))
        XCTAssertEqual(spy.captures.map(\.payload.kind), [
            .event(level: .error), .event(level: .error), .event(level: .error), .breadcrumb(level: .error),
            .event(level: .error)
        ])
    }

    func testRoute_recordingErrorShown_isBreadcrumbWithin30sOfAnotherEvent() throws {
        let spy = SpyBackend()
        let clock = Clock()
        let service = try makeService(spy: spy, now: { clock.now })
        let shown = errorEntry("Recording error shown", code: "recordingStartFailed", category: .userAction)

        service.route(errorEntry("Recording start failed after retry", code: "recordingStartFailed"))
        clock.advance(10)
        service.route(shown)
        clock.advance(60)
        service.route(errorEntry("Recording error shown", code: "deviceDisconnected", category: .userAction))

        XCTAssertEqual(spy.captures.map(\.payload.kind), [
            .event(level: .error), .breadcrumb(level: .error), .event(level: .error)
        ])
    }

    func testRoute_warnAndInfo_areBreadcrumbs_andUpdateTheTags() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        service.route(LogEntry(severityLabel: "WARN", category: .watchdog, sessionId: "s",
                               message: "Main thread unresponsive", metadata: ["stallMs": "2100"]))
        service.route(LogEntry(level: .info, category: .audio, sessionId: "s", message: "Recording ready", metadata: [
            "mode": "compact", "model": "gpt-4o-transcribe", "bluetooth": "true", "warm": "kept",
            "selection": "chosen", "mechanism": "carbon", "transport": "bluetooth", "family": "airpods",
            "deviceName": "Someone's AirPods"
        ]))
        service.route(errorEntry("Audio setup failed", code: "engineStartFailed"))

        XCTAssertEqual(spy.captures.map(\.payload.kind), [
            .breadcrumb(level: .warning), .breadcrumb(level: .info), .event(level: .error)
        ])
        let tags = try XCTUnwrap(spy.captures.last?.tags)
        XCTAssertEqual(tags["mode"], "compact")
        XCTAssertEqual(tags["model"], "gpt-4o-transcribe")
        XCTAssertEqual(tags["bluetooth"], "true")
        XCTAssertEqual(tags["warm"], "kept")
        XCTAssertEqual(tags["selection"], "chosen")
        XCTAssertEqual(tags["mechanism"], "carbon")
        XCTAssertEqual(tags["input_transport"], "bluetooth")
        XCTAssertEqual(tags["input_family"], "airpods")
        XCTAssertFalse(tags.values.contains { $0.contains("Someone") })
    }

    func testWatchDevices_redactsTheDeviceNameInFreeText() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        let provider = MockAudioDeviceProvider()
        provider.mockDevices = [AudioDevice(
            uid: "AA-BB-CC:input", name: "Someone's AirPods", audioDeviceID: 300,
            transportType: .bluetooth, isSystemDefault: false
        )]
        let manager = AudioDeviceManager(provider: provider, settings: AppSettings(keychainService: MockKeychainService()))
        service.watchDevices(manager)

        service.route(errorEntry("Audio setup failed", code: "engineStartFailed",
                                 parameters: ["reason": "Someone's AirPods (AA-BB-CC:input) failed"]))
        XCTAssertEqual(spy.captures.last?.payload.data["reason"], "<redacted> (<redacted>) failed")
    }

    // MARK: SDK options

    func testMakeOptions_privacyAndEnvironment() throws {
        let cache = URL(fileURLWithPath: "/tmp/ErrorReports")
        let release = ErrorReportingService.makeOptions(
            dsn: Self.dsn, version: "2.1.0", isDebugBuild: false, cacheDirectory: cache
        )
        XCTAssertEqual(release.environment, "release")
        XCTAssertEqual(ErrorReportingService.makeOptions(
            dsn: Self.dsn, version: "2.1.0-beta1", isDebugBuild: false, cacheDirectory: cache
        ).environment, "prerelease")
        XCTAssertEqual(ErrorReportingService.makeOptions(
            dsn: Self.dsn, version: "2.1.0", isDebugBuild: true, cacheDirectory: cache
        ).environment, "debug")

        XCTAssertEqual(release.dsn, Self.dsn)
        XCTAssertEqual(release.cacheDirectoryPath, cache.path)
        XCTAssertFalse(release.debug)
        XCTAssertFalse(release.sendDefaultPii)
        XCTAssertFalse(release.enableSwizzling)
        XCTAssertFalse(release.enableAutoBreadcrumbTracking)
        XCTAssertFalse(release.enableNetworkBreadcrumbs)
        XCTAssertFalse(release.enableNetworkTracking)
        XCTAssertFalse(release.enableCaptureFailedRequests)
        XCTAssertFalse(release.enableAutoPerformanceTracing)
        XCTAssertFalse(release.enableUncaughtNSExceptionReporting)
        XCTAssertFalse(release.enableLogs)
        XCTAssertFalse(release.enableMetricKit)
        XCTAssertFalse(release.enableMemoryIntrospection)
        XCTAssertNil(release.tracesSampleRate)
        XCTAssertFalse(release.isTracingEnabled)
        XCTAssertTrue(release.enableAppHangTracking)
        XCTAssertTrue(release.enableAutoSessionTracking)
        // One session per launch: a later activation never starts a second one.
        XCTAssertEqual(release.sessionTrackingIntervalMillis, UInt.max)
        XCTAssertTrue(release.enableCrashHandler)
        // The SDK default: <bundle id>@<CFBundleShortVersionString>+<CFBundleVersion>.
        let info = try XCTUnwrap(Bundle.main.infoDictionary)
        let short = try XCTUnwrap(info["CFBundleShortVersionString"] as? String)
        let build = try XCTUnwrap(info["CFBundleVersion"] as? String)
        XCTAssertEqual(release.releaseName, "ai.braio.verborra@\(short)+\(build)")
        XCTAssertNotNil(release.beforeSend)
        XCTAssertNotNil(release.beforeBreadcrumb)
    }

    func testBeforeBreadcrumb_dropsBreadcrumbsTheServiceDidNotMake() throws {
        let options = ErrorReportingService.makeOptions(
            dsn: Self.dsn, version: "2.1.0", isDebugBuild: false, cacheDirectory: URL(fileURLWithPath: "/tmp/x")
        )
        let foreign = Sentry.Breadcrumb(level: .info, category: "http")
        XCTAssertNil(options.beforeBreadcrumb?(foreign))
        let own = ErrorReportingService.makeBreadcrumb(ReportPayload(
            kind: .breadcrumb(level: .info), category: "audio", message: "m", errorCode: nil, data: [:], fingerprint: []
        ))
        XCTAssertNotNil(options.beforeBreadcrumb?(own))
    }

    // MARK: SDK events

    func testScrub_keepsOnlyTheInstallIDAndMasksHomePaths() throws {
        let event = Event(level: .fatal)
        let user = User(userId: "install-id")
        user.email = "someone@example.com"
        user.ipAddress = "203.0.113.7"
        user.username = "someone"
        event.user = user
        event.serverName = "Someones-MacBook-Pro.local"
        event.context = [
            "device": ["name": "Someone's MacBook Pro", "timezone": "Europe/Berlin", "model": "Mac14,2"],
            "culture": ["timezone": "Europe/Berlin", "locale": "en_US"],
            "app": ["device_app_hash": "0123456789abcdef", "app_version": "2.1.0"]
        ]
        let frame = Frame()
        frame.package = "/Users/someone/Applications/Verborra.app/Contents/MacOS/Verborra"
        frame.fileName = "/Users/someone/src/Verborra/App.swift"
        let exception = Exception(value: "crash at /Users/someone/file", type: "EXC_BAD_ACCESS")
        exception.stacktrace = SentryStacktrace(frames: [frame], registers: [:])
        event.exceptions = [exception]
        let thread = SentryThread(threadId: 0)
        thread.stacktrace = SentryStacktrace(frames: [frame], registers: [:])
        event.threads = [thread]
        let image = DebugMeta()
        image.codeFile = "/Users/someone/Applications/Verborra.app/Contents/MacOS/Verborra"
        event.debugMeta = [image]

        let scrubbed = ErrorReportingService.scrub(event)

        XCTAssertEqual(scrubbed.user?.userId, "install-id")
        XCTAssertNil(scrubbed.user?.email)
        XCTAssertNil(scrubbed.user?.ipAddress)
        XCTAssertNil(scrubbed.user?.username)
        XCTAssertNil(scrubbed.serverName)
        XCTAssertNil(scrubbed.context?["device"]?["name"])
        XCTAssertNil(scrubbed.context?["device"]?["timezone"])
        XCTAssertNil(scrubbed.context?["culture"]?["timezone"])
        XCTAssertEqual(scrubbed.context?["device"]?["model"] as? String, "Mac14,2")
        XCTAssertNil(scrubbed.context?["app"]?["device_app_hash"])
        XCTAssertEqual(scrubbed.context?["app"]?["app_version"] as? String, "2.1.0")
        let frames = (scrubbed.exceptions?.first?.stacktrace?.frames ?? [])
            + (scrubbed.threads?.first?.stacktrace?.frames ?? [])
        XCTAssertEqual(frames.count, 2)
        for scrubbedFrame in frames {
            XCTAssertEqual(scrubbedFrame.package, "~/Applications/Verborra.app/Contents/MacOS/Verborra")
            XCTAssertEqual(scrubbedFrame.fileName, "~/src/Verborra/App.swift")
        }
        XCTAssertEqual(scrubbed.exceptions?.first?.value, "crash at ~/file")
        XCTAssertEqual(scrubbed.debugMeta?.first?.codeFile, "~/Applications/Verborra.app/Contents/MacOS/Verborra")
    }

    /// Issue #54: a test run must not start the live Sentry and PostHog backends.
    func testTestHost_isDetected() {
        XCTAssertTrue(AppDelegate.isTestHost(environment: ProcessInfo.processInfo.environment))
        XCTAssertFalse(AppDelegate.isTestHost(environment: [:]))
    }
}
