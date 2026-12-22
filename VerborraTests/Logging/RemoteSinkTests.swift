import Foundation
import os
import XCTest
@testable import Verborra

// MARK: - RemoteSinkTests (issue #30)

/// XCTest, not Swift Testing: XCTest classes run one after another, so no other test changes the
/// process-wide filter snapshot or `remoteSink` while these run.
final class RemoteSinkTests: XCTestCase {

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
        let savedSnapshot = DiagnosticLogger.filterSnapshot.withLock { $0 }
        defer {
            DiagnosticLogger.filterSnapshot.withLock { $0 = savedSnapshot }
            DiagnosticLogger.testEntrySink.withLock { $0 = nil }
            DiagnosticLogger.remoteSink.withLock { $0 = nil }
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

    func testLevelOff_errorWarnInfo_reachTheSinkOnly() {
        withLogger(level: .off, withSink: true) { file, remote in
            let log = DiagnosticLogger.logger(for: .audio)
            log.error("error \(file.marker)", errorCode: "engineStartFailed")
            log.warn("warn \(file.marker)")
            log.info("info \(file.marker)")
            XCTAssertEqual(remote.entries.map(\.level), ["ERROR", "WARN", "INFO"])
            XCTAssertEqual(remote.entries.first?.error?.errorCode, "engineStartFailed")
            XCTAssertTrue(file.entries.isEmpty)
        }
    }

    func testDebug_neverReachesTheSink() {
        withLogger(level: .debug, withSink: true) { file, remote in
            DiagnosticLogger.logger(for: .api).debug("debug \(file.marker)")
            XCTAssertTrue(remote.entries.isEmpty)
            XCTAssertEqual(file.entries.count, 1)
        }
    }

    func testLevelInfo_withSink_writesLocallyAndRemotelyOnce() {
        withLogger(level: .info, withSink: true) { file, remote in
            DiagnosticLogger.logger(for: .audio).info("info \(file.marker)")
            XCTAssertEqual(file.entries.count, 1)
            XCTAssertEqual(remote.entries.count, 1)
        }
    }

    func testNoSink_behavesAsBefore() {
        let expectedByLevel: [(LogLevel, [String])] = [
            (.off, []), (.error, ["ERROR", "WARN"]), (.info, ["ERROR", "WARN", "INFO"])
        ]
        for (level, expected) in expectedByLevel {
            withLogger(level: level, withSink: false) { file, remote in
                let log = DiagnosticLogger.logger(for: .audio)
                log.error("error \(file.marker)")
                log.warn("warn \(file.marker)")
                log.info("info \(file.marker)")
                XCTAssertEqual(file.entries.map(\.level), expected, "\(level)")
                XCTAssertTrue(remote.entries.isEmpty)
            }
        }
    }

    // MARK: - Issue #53

    /// Each read of a bare closure in a lock used to wrap it once more, so a later call overflowed the stack.
    func testSinks_readManyTimes_thenRunOnSmallStack() {
        let savedSnapshot = DiagnosticLogger.filterSnapshot.withLock { $0 }
        defer {
            DiagnosticLogger.filterSnapshot.withLock { $0 = savedSnapshot }
            DiagnosticLogger.testEntrySink.withLock { $0 = nil }
            DiagnosticLogger.remoteSink.withLock { $0 = nil }
            Analytics.sink.withLock { $0 = nil }
        }
        // OFF: `info` reads and calls only the remote sink and writes no log file.
        DiagnosticLogger.filterSnapshot.withLock { $0 = LogFilterSnapshot(level: .off, isRecordingActive: false) }
        let readCount = 100_000
        let log = DiagnosticLogger.logger(for: .audio)

        let remoteCalled = expectation(description: "remoteSink called on a small stack")
        DiagnosticLogger.remoteSink.withLock { $0 = { if $0.message == "small stack" { remoteCalled.fulfill() } } }
        for _ in 0..<readCount { log.info("read") }
        runOnSmallStack { log.info("small stack") }
        wait(for: [remoteCalled], timeout: 10)

        let entryCalled = expectation(description: "testEntrySink called on a small stack")
        let entry = LogEntry(level: .info, category: .audio, sessionId: "", message: "small stack")
        DiagnosticLogger.testEntrySink.withLock { $0 = { if $0.message == "small stack" { entryCalled.fulfill() } } }
        for _ in 0..<readCount { _ = DiagnosticLogger.testEntrySink.withLock { $0 } }
        runOnSmallStack { DiagnosticLogger.testEntrySink.withLock { $0 }?(entry) }
        wait(for: [entryCalled], timeout: 10)

        let analyticsCalled = expectation(description: "Analytics.sink called on a small stack")
        let event = AnalyticsEvent.settingChanged(setting: "small_stack")
        Analytics.sink.withLock { $0 = { if $0 == event { analyticsCalled.fulfill() } } }
        for _ in 0..<readCount { Analytics.capture(.settingChanged(setting: "read")) }
        runOnSmallStack { Analytics.capture(event) }
        wait(for: [analyticsCalled], timeout: 10)
    }

    /// 512 KB is the stack of a secondary thread, where the app crashed.
    private func runOnSmallStack(_ body: @escaping @Sendable () -> Void) {
        let thread = Thread(block: body)
        thread.stackSize = 512 * 1024
        thread.start()
    }
}
