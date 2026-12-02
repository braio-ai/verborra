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

    @ObservationIgnored private let dsn: String
    @ObservationIgnored private let isDebugBuild: Bool
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let cacheDirectory: URL
    @ObservationIgnored private let backend: Backend
    @ObservationIgnored private let baseRedactions: () -> [String]
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private let log = DiagnosticLogger.logger(for: .lifecycle)
    @ObservationIgnored private let queue = DispatchQueue(label: "ai.braio.verborra.errorReporting", qos: .utility)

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
        backend.start(Self.makeOptions(
            dsn: dsn, version: Self.bundleVersion, isDebugBuild: isDebugBuild, cacheDirectory: cacheDirectory
        ))
        // The sink runs on the logging thread (audio, event tap, watchdog): it only enqueues a copy.
        let queue = self.queue
        DiagnosticLogger.remoteSink.withLock { $0 = { entry in queue.async { self.route(entry) } } }
        isRunning = true
        log.info("Error reporting started")
    }

    // MARK: - Routing (serial queue)

    /// Maps one log entry to an event or a breadcrumb. Runs on the service queue; reads no main-actor state.
    nonisolated func route(_ entry: LogEntry) {}

    // MARK: - SDK options

    static func makeOptions(dsn: String, version: String, isDebugBuild: Bool, cacheDirectory: URL) -> Options {
        let options = Options()
        options.dsn = dsn
        options.cacheDirectoryPath = cacheDirectory.path
        return options
    }

    private static var bundleVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    }
}
