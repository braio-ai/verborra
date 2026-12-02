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

    override func setUp() {
        super.setUp()
        RemoteSinkTestLock.lock.lock()
    }

    override func tearDown() {
        DiagnosticLogger.remoteSink.withLock { $0 = nil }
        RemoteSinkTestLock.lock.unlock()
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

    // MARK: Info.plist (A10)

    func testInfoPlistDeclaresSentryDSN() {
        XCTAssertTrue(Bundle.main.infoDictionary?["SentryDSN"] is String)
    }

    // MARK: SDK types in a hosted test (task 1.3, R6)

    func testHostedTestCanBuildSentryEvent() {
        let event = Event(level: .error)
        event.serverName = "host"
        XCTAssertEqual(event.serverName, "host")
    }

    // MARK: Gating (A1, A2, A3)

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
}
