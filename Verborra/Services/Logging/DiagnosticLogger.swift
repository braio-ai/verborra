import Foundation
import os

// MARK: - AppStateProvider

/// Protocol for getting a snapshot of the app state (for the ERROR context).
protocol AppStateProvider: AnyObject, Sendable {
    func currentAppState() -> AppState
}

// MARK: - LogFilterSnapshot (spec 015, T006)

/// A snapshot of the filter settings, safe to read from any thread.
/// Updated on the main thread when the log level or the recording state changes.
struct LogFilterSnapshot: Sendable, Equatable {
    var level: LogLevel
    var isRecordingActive: Bool
}

// MARK: - DiagnosticLogger (T013, T015)

/// Dual-sink facade: os.Logger + JSONLFileWriter (FR-004).
/// Each service gets its own instance through `DiagnosticLogger.logger(for:)`.
final class DiagnosticLogger: @unchecked Sendable {
    /// Session ID: one for the whole app launch (FR-009).
    static let sessionId = UUID().uuidString

    /// App state provider for the ERROR context (T036).
    static weak var appStateProvider: AppStateProvider?

    /// Function that checks the current log level.
    /// Set when the app initializes.
    static var logLevelProvider: (() -> LogLevel) = { .info }

    /// Deferred switch to OFF while recording (T051).
    /// If true, OFF is deferred until the recording ends.
    static var isRecordingActiveProvider: (() -> Bool) = { false }

    /// Thread-safe snapshot for `shouldLog` (spec 015, T006). The providers above read
    /// main-actor state, so they must not be called from watchdog/event-tap/audio threads.
    static let filterSnapshot = OSAllocatedUnfairLock(
        initialState: LogFilterSnapshot(level: .info, isRecordingActive: false)
    )

    /// Entry interceptor for tests. Always `nil` in the app.
    static let testEntrySink = OSAllocatedUnfairLock<(@Sendable (LogEntry) -> Void)?>(initialState: nil)

    /// Issue #30: the error reporter's sink, set only while the user opted in. Gets INFO, WARN and ERROR entries
    /// at every local log level (OFF included), never DEBUG. Called on the caller's thread; it must only enqueue.
    static let remoteSink = OSAllocatedUnfairLock<(@Sendable (LogEntry) -> Void)?>(initialState: nil)

    static func updateFilterSnapshot(level: LogLevel) {
        filterSnapshot.withLock { $0.level = level }
    }

    static func updateFilterSnapshot(isRecordingActive: Bool) {
        filterSnapshot.withLock { $0.isRecordingActive = isRecordingActive }
    }

    private let category: LogCategory
    private let osLogger: os.Logger

    private static let subsystem = "ai.braio.verborra"

    private init(category: LogCategory) {
        self.category = category
        self.osLogger = os.Logger(subsystem: Self.subsystem, category: category.rawValue)
    }

    /// Factory method: creates a logger for the given category.
    static func logger(for category: LogCategory) -> DiagnosticLogger {
        DiagnosticLogger(category: category)
    }

    // MARK: - Public API

    /// Logs an INFO message (FR-002).
    func info(_ message: String, metadata: [String: String]? = nil) {
        let isLocal = shouldLog(level: .info)
        let remote = Self.remoteSink.withLock { $0 }
        guard isLocal || remote != nil else { return }
        let entry = LogEntry(
            level: .info,
            category: category,
            sessionId: Self.sessionId,
            message: message,
            metadata: metadata
        )
        if isLocal {
            osLogger.info("\(message, privacy: .public)")
            write(entry)
        }
        remote?(entry)
    }

    /// Logs a DEBUG message (FR-003).
    func debug(_ message: String, metadata: [String: String]? = nil) {
        guard shouldLog(level: .debug) else { return }
        let entry = LogEntry(
            level: .debug,
            category: category,
            sessionId: Self.sessionId,
            message: message,
            metadata: metadata
        )
        osLogger.debug("\(message, privacy: .public)")
        write(entry)
    }

    /// Logs an ERROR message with the full context (FR-010).
    func error(
        _ message: String,
        method: String = #function,
        parameters: [String: String]? = nil,
        errorCode: String? = nil,
        flowId: UUID? = nil
    ) {
        let isLocal = shouldLog(level: .error)
        let remote = Self.remoteSink.withLock { $0 }
        guard isLocal || remote != nil else { return }

        let breadcrumbs: [Breadcrumb]
        if let flowId {
            breadcrumbs = FlowTracker.shared.endFlow(flowId)
        } else {
            breadcrumbs = []
        }

        let errorContext = ErrorContext(
            description: message,
            method: method,
            parameters: parameters,
            errorCode: errorCode,
            // appStateProvider reads main-actor state, so it is not touched off the main thread.
            state: Thread.isMainThread ? Self.appStateProvider?.currentAppState() : nil,
            breadcrumbs: breadcrumbs
        )

        let entry = LogEntry(
            level: .error,
            category: category,
            sessionId: Self.sessionId,
            message: message,
            error: errorContext
        )

        if isLocal {
            osLogger.error("\(message, privacy: .public)")
            write(entry)
        }
        remote?(entry)
    }

    /// Logs a WARN message (spec 015, research R12). Written whenever ERROR is,
    /// but without the app state context, so it is safe to call from any thread.
    func warn(_ message: String, metadata: [String: String]? = nil) {
        let isLocal = shouldLog(level: .error)
        let remote = Self.remoteSink.withLock { $0 }
        guard isLocal || remote != nil else { return }
        let entry = LogEntry(
            severityLabel: "WARN",
            category: category,
            sessionId: Self.sessionId,
            message: message,
            metadata: metadata
        )
        if isLocal {
            osLogger.error("\(message, privacy: .public)")
            write(entry)
        }
        remote?(entry)
    }

    // MARK: - Private

    private func write(_ entry: LogEntry) {
        if let sink = Self.testEntrySink.withLock({ $0 }) {
            sink(entry)
        }
        JSONLFileWriter.shared.write(entry: entry)
    }

    private func shouldLog(level: LogLevel) -> Bool {
        let snapshot = Self.filterSnapshot.withLock { $0 }

        // T051: Deferred switch to OFF while recording
        if snapshot.level == .off && snapshot.isRecordingActive {
            // Do not turn off during recording: write at least ERROR
            return level == .error
        }

        return level.shouldLog(at: snapshot.level)
    }
}
