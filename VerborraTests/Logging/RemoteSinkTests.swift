import Foundation
import os
import Testing
@testable import Verborra

/// Serializes the suites that set `DiagnosticLogger.remoteSink` (it is process-wide).
enum RemoteSinkTestLock {
    static let lock = NSLock()
}

// MARK: - RemoteSinkTests (issue #30, A6)

@Suite(.serialized)
struct RemoteSinkTests {

    private final class Capture: @unchecked Sendable {
        private let lock = OSAllocatedUnfairLock(initialState: [LogEntry]())
        let marker: String
        init(marker: String) { self.marker = marker }
        func append(_ entry: LogEntry) {
            guard entry.message.contains(marker) else { return }
            lock.withLock { $0.append(entry) }
        }
        var entries: [LogEntry] { lock.withLock { $0 } }
    }

    /// Runs `body` at `level` with a file capture and, when `withSink`, a remote capture; restores globals.
    private func withLogger(level: LogLevel, withSink: Bool, _ body: (_ file: Capture, _ remote: Capture) -> Void) {
        RemoteSinkTestLock.lock.lock()
        let savedSnapshot = DiagnosticLogger.filterSnapshot.withLock { $0 }
        defer {
            DiagnosticLogger.filterSnapshot.withLock { $0 = savedSnapshot }
            DiagnosticLogger.testEntrySink.withLock { $0 = nil }
            DiagnosticLogger.remoteSink.withLock { $0 = nil }
            RemoteSinkTestLock.lock.unlock()
        }
        let marker = UUID().uuidString
        let file = Capture(marker: marker)
        let remote = Capture(marker: marker)
        DiagnosticLogger.filterSnapshot.withLock { $0 = LogFilterSnapshot(level: level, isRecordingActive: false) }
        DiagnosticLogger.testEntrySink.withLock { $0 = { file.append($0) } }
        if withSink {
            DiagnosticLogger.remoteSink.withLock { $0 = { remote.append($0) } }
        }
        body(file, remote)
    }

    @Test func levelOff_errorWarnInfo_reachTheSinkOnly() {
        withLogger(level: .off, withSink: true) { file, remote in
            let log = DiagnosticLogger.logger(for: .audio)
            log.error("error \(file.marker)", errorCode: "engineStartFailed")
            log.warn("warn \(file.marker)")
            log.info("info \(file.marker)")
            #expect(remote.entries.map(\.level) == ["ERROR", "WARN", "INFO"])
            #expect(remote.entries.first?.error?.errorCode == "engineStartFailed")
            #expect(file.entries.isEmpty)
        }
    }

    @Test func debug_neverReachesTheSink() {
        withLogger(level: .debug, withSink: true) { file, remote in
            DiagnosticLogger.logger(for: .api).debug("debug \(file.marker)")
            #expect(remote.entries.isEmpty)
            #expect(file.entries.count == 1)
        }
    }

    @Test func levelInfo_withSink_writesLocallyAndRemotelyOnce() {
        withLogger(level: .info, withSink: true) { file, remote in
            DiagnosticLogger.logger(for: .audio).info("info \(file.marker)")
            #expect(file.entries.count == 1)
            #expect(remote.entries.count == 1)
        }
    }

    @Test(arguments: [LogLevel.off, .error, .info])
    func noSink_behavesAsBefore(level: LogLevel) {
        withLogger(level: level, withSink: false) { file, remote in
            let log = DiagnosticLogger.logger(for: .audio)
            log.error("error \(file.marker)")
            log.warn("warn \(file.marker)")
            log.info("info \(file.marker)")
            let expected: [String] = switch level {
            case .off: []
            case .error: ["ERROR", "WARN"]
            default: ["ERROR", "WARN", "INFO"]
            }
            #expect(file.entries.map(\.level) == expected)
            #expect(remote.entries.isEmpty)
        }
    }
}
