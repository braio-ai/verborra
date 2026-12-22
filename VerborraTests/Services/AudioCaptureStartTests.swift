import AVFoundation
import os
import XCTest
@testable import Verborra

// MARK: - ScriptedEngineHost

/// A host whose start returns at once with a running (or stopped) engine and never delivers a buffer.
final class ScriptedEngineHost: AudioEngineHosting, @unchecked Sendable {
    private let state = OSAllocatedUnfairLock(initialState: State())

    struct State {
        var engineRunning = true
        var startCalls = 0
        var teardownCalls = 0
        var stopCalls = 0
        var abandonCalls = 0
        var onBuffer: (@Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void)?
        var startFails = false
        var warmFailure = ""
        var prewarmOutcome = WarmOutcome.built(ms: 1)
        var prewarmHangs = false
        var prewarmDeviceIDs: [AudioDeviceID?] = []
        var hanging: [CheckedContinuation<WarmOutcome, Never>] = []
    }

    func configure(_ change: (inout State) -> Void) {
        state.withLock { change(&$0) }
    }

    var prewarmDeviceIDs: [AudioDeviceID?] { state.withLock { $0.prewarmDeviceIDs } }

    /// Ends every hanging build.
    func release() {
        let hanging = state.withLock { state -> [CheckedContinuation<WarmOutcome, Never>] in
            defer { state.hanging = []; state.prewarmHangs = false }
            return state.hanging
        }
        hanging.forEach { $0.resume(returning: .skipped(.disabled)) }
    }

    var engineRunning: Bool {
        get { state.withLock { $0.engineRunning } }
        set { state.withLock { $0.engineRunning = newValue } }
    }

    var startCalls: Int { state.withLock { $0.startCalls } }
    var teardownCalls: Int { state.withLock { $0.teardownCalls } }
    var stopCalls: Int { state.withLock { $0.stopCalls } }
    var abandonCalls: Int { state.withLock { $0.abandonCalls } }

    /// Feeds one buffer to the tap of the last start.
    func deliver(_ buffer: AVAudioPCMBuffer) {
        state.withLock { $0.onBuffer }?(buffer, AVAudioTime(hostTime: 0))
    }

    var currentStep: AudioSetupStep { .idle }
    var isEngineRunning: Bool { engineRunning }

    func start(
        deviceID: AudioDeviceID?,
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) async throws -> AudioHostStartResult {
        let (fails, warmFailure, queueBlocked) = state.withLock { state in
            state.startCalls += 1
            state.onBuffer = onBuffer
            return (state.startFails, state.warmFailure, !state.hanging.isEmpty)
        }
        // A build that hangs blocks the host's serial queue, so the start waits behind it.
        if queueBlocked { try await Task.sleep(for: .seconds(30)) }
        if fails {
            var timings = AudioSetupTimings()
            timings.warmFailure = warmFailure
            throw AudioSetupFailure(error: .engineStartFailed(step: "start", underlying: "scripted"), timings: timings)
        }
        let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1)!
        var timings = AudioSetupTimings()
        timings.nodeSampleRate = 48000
        timings.hwSampleRate = 48000
        timings.warmFailure = warmFailure
        return AudioHostStartResult(timings: timings, nodeFormat: format, resolvedDevice: 0, deviceName: "Test Mic")
    }

    func startBluetoothTrigger(deviceID: AudioDeviceID?, generation: UInt64) async throws -> AudioDeviceID {
        throw AudioSetupError.cancelled
    }

    func teardown(generation: UInt64?) {
        state.withLock { $0.teardownCalls += 1 }
    }

    func stop() async {
        state.withLock { $0.stopCalls += 1 }
    }

    func abandon() {
        state.withLock { $0.abandonCalls += 1 }
    }

    func prewarm(deviceID: AudioDeviceID?) async -> WarmOutcome {
        let (outcome, hangs) = state.withLock { state in
            state.prewarmDeviceIDs.append(deviceID)
            return (state.prewarmOutcome, state.prewarmHangs)
        }
        guard hangs else { return outcome }
        return await withCheckedContinuation { continuation in
            state.withLock { $0.hanging.append(continuation) }
        }
    }
}

// MARK: - AudioCaptureStartTests (issue #28)

/// The facade reports Recording when the engine has started, without waiting for a buffer.
@MainActor
final class AudioCaptureStartTests: XCTestCase {
    private var hosts: [ScriptedEngineHost] = []
    private var service: AudioCaptureService!

    private var permission = PermissionStatus.granted
    /// What the fake process-input reader says.
    private var inputRuns = false
    private var capture: LogCapture!
    private var restoreLogger: (() -> Void)?

    override func setUp() {
        super.setUp()
        hosts = []
        permission = .granted
        inputRuns = false
        service = AudioCaptureService(hostFactory: { [unowned self] in
            let host = ScriptedEngineHost()
            self.hosts.append(host)
            return host
        }, microphoneStatus: { [unowned self] in self.permission }, isRunningInput: { [unowned self] in self.inputRuns },
           warmRetryDelay: .milliseconds(50))
        capture = LogCapture()
        restoreLogger = capture.install()
    }

    override func tearDown() {
        service.resetRecording()
        hosts.forEach { $0.release() }
        restoreLogger?()
        super.tearDown()
    }

    private func waitUntil(timeout: TimeInterval = 3, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    private func errors(_ code: String) -> [LogEntry] {
        capture.entries.filter { $0.error?.errorCode == code }
    }

    func testStartReturnsWhenTheEngineHasStarted() async throws {
        let started = ContinuousClock.now
        try await service.startRecording(deviceID: nil, maxDuration: .default)
        let elapsed = ContinuousClock.now - started

        XCTAssertLessThan(elapsed, .milliseconds(200), "took \(elapsed)")
        XCTAssertEqual(hosts.first?.startCalls, 1)
    }

    func testEngineThatStopsBeforeTheFirstBufferReportsADeviceError() async throws {
        var reported: DeviceErrorReason?
        service.onDeviceError = { _, reason in reported = reason }
        hosts[0].engineRunning = false

        try await service.startRecording(deviceID: nil, maxDuration: .default)
        service.updateLevelsFromAtomic()

        XCTAssertEqual(reported, .disconnected)
    }

    // MARK: - Every end releases the engine (issue #46)

    func testEngineIsReleasedAfterADeviceError() async throws {
        try await service.startRecording(deviceID: nil, maxDuration: .default)
        let before = hosts[0].teardownCalls
        hosts[0].engineRunning = false

        service.updateLevelsFromAtomic()

        XCTAssertEqual(hosts[0].teardownCalls, before + 1)
    }

    func testAutoStopStopsTheEngineAndReturnsTheRecording() async throws {
        var autoStops = 0
        service.onAutoStop = { autoStops += 1 }
        try await service.startRecording(deviceID: nil, maxDuration: .default)
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1))
        let silence = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4096))
        silence.frameLength = 4096
        for _ in 1...101 { hosts[0].deliver(silence) }

        service.updateLevelsFromAtomic()
        XCTAssertEqual(autoStops, 1)
        let recording = try await service.stopRecording()

        XCTAssertEqual(hosts[0].stopCalls, 1)
        XCTAssertGreaterThan(recording.count, 44, "more than the WAV header")
    }

    // MARK: - Idle check (issue #46)

    /// Runs on its own 2 s after the stop; the engine that leaked is on the host that recorded.
    func testIdleCheckClosesALeakedInput() async throws {
        try await service.startRecording(deviceID: nil, maxDuration: .default)
        inputRuns = true
        _ = try? await service.stopRecording()
        XCTAssertEqual(hosts.count, 1, "a stop gets time to release the input")

        await waitUntil { hosts.count == 2 }
        inputRuns = false

        XCTAssertEqual(hosts.count, 2)
        XCTAssertEqual(hosts[0].abandonCalls, 1)
        XCTAssertEqual(errors("inputLeftOpen").count, 1)
        XCTAssertEqual(errors("inputLeftOpen").first?.error?.parameters?["step"], "stop")
        service.closeInputLeftOpen()
        XCTAssertEqual(hosts.count, 2, "a closed input needs nothing")
    }

    func testIdleCheckStaysQuietWhileRecording() async throws {
        inputRuns = true
        hosts[0].configure { $0.prewarmHangs = true }
        service.prewarm(deviceID: nil)
        await waitUntil { hosts[0].prewarmDeviceIDs.count == 1 }
        // The start waits behind the hanging build.
        let start = Task { try await service.startRecording(deviceID: nil, maxDuration: .default) }
        await waitUntil { hosts[0].startCalls == 1 }
        XCTAssertEqual(hosts[0].startCalls, 1)
        service.closeInputLeftOpen()
        start.cancel()
        _ = try? await start.value
        hosts[0].release()

        try await service.startRecording(deviceID: nil, maxDuration: .default)
        service.closeInputLeftOpen()

        XCTAssertEqual(hosts.count, 1)
        XCTAssertEqual(hosts[0].abandonCalls, 0)
        XCTAssertEqual(errors("inputLeftOpen").count, 0)
    }

    /// A check whose wait ended while the main thread was busy must not judge an exit that came after it (issue #46).
    func testCancelledIdleCheckGivesTheNewExitItsTwoSeconds() async throws {
        service.cancelStart()
        try await Task.sleep(for: .milliseconds(50))
        let mainIsBusy = DispatchTime.now() + 2.2
        while DispatchTime.now() < mainIsBusy {}

        inputRuns = true
        service.cancelStart()
        try await Task.sleep(for: .milliseconds(200))
        inputRuns = false

        XCTAssertEqual(hosts.count, 1)
        XCTAssertEqual(errors("inputLeftOpen").count, 0)
    }

    // MARK: - Engine built ahead

    /// The engine is rebuilt after every teardown path, for the Settings microphone, never while recording.
    func testPrewarmReachesTheHostAfterEveryTeardown() async throws {
        let host = hosts[0]
        service.prewarm(deviceID: "42")
        await waitUntil { host.prewarmDeviceIDs.count == 1 }
        XCTAssertEqual(host.prewarmDeviceIDs, [42])

        // Recording on the session microphone 77: no build while recording, then one for 43 after the stop.
        try await service.startRecording(deviceID: "77", maxDuration: .default)
        service.prewarm(deviceID: "43")
        try await Task.sleep(for: .milliseconds(50))
        XCTAssertEqual(host.prewarmDeviceIDs, [42])
        _ = try? await service.stopRecording()
        await waitUntil { host.prewarmDeviceIDs.count == 2 }
        XCTAssertEqual(host.prewarmDeviceIDs, [42, 43])

        try await service.startRecording(deviceID: "77", maxDuration: .default)
        service.resetRecording()
        await waitUntil { host.prewarmDeviceIDs.count == 3 }

        service.cancelStart()
        await waitUntil { host.prewarmDeviceIDs.count == 4 }

        host.configure { $0.startFails = true }
        _ = try? await service.startRecording(deviceID: "77", maxDuration: .default)
        await waitUntil { host.prewarmDeviceIDs.count == 5 }
        XCTAssertEqual(host.prewarmDeviceIDs, [42, 43, 43, 43, 43])
    }

    /// A switch or a restart on a new default input resets and starts again in one turn; the rebuild the reset
    /// asks for must not put a build for the Settings microphone on the host queue in front of that start.
    func testResetFollowedByAStartBuildsNothingBeforeIt() async throws {
        let host = hosts[0]
        service.prewarm(deviceID: "42")
        await waitUntil { host.prewarmDeviceIDs.count == 1 }
        try await service.startRecording(deviceID: "77", maxDuration: .default)

        service.resetRecording()
        try await service.startRecording(deviceID: "78", maxDuration: .default)
        try await Task.sleep(for: .milliseconds(50))
        XCTAssertEqual(host.prewarmDeviceIDs, [42])

        _ = try? await service.stopRecording()
        await waitUntil { host.prewarmDeviceIDs.count == 2 }
        XCTAssertEqual(host.prewarmDeviceIDs, [42, 42])
    }

    func testOpenedInputIsLoggedAtError() async throws {
        hosts[0].configure { $0.prewarmOutcome = .openedInput }
        service.prewarm(deviceID: nil)
        await waitUntil { !errors("warmEngineOpenedInput").isEmpty }

        XCTAssertEqual(errors("warmEngineOpenedInput").count, 1)
        let entries = capture.entries("Warm engine").filter { $0.metadata?["outcome"] == "openedInput" }
        XCTAssertEqual(entries.count, 1)
    }

    func testWarmFailuresAreLoggedAtError() async throws {
        let host = hosts[0]
        host.configure { $0.prewarmOutcome = .failed("prepare: NSException: boom") }
        service.prewarm(deviceID: nil)
        await waitUntil { !errors("warmEngineBuildFailed").isEmpty }
        XCTAssertEqual(errors("warmEngineBuildFailed").count, 1)
        XCTAssertEqual(errors("warmEngineBuildFailed").first?.error?.parameters?["step"], "prepare")

        host.configure { $0.warmFailure = "start: device busy" }
        try await service.startRecording(deviceID: nil, maxDuration: .default)
        XCTAssertEqual(errors("warmEngineStartFailed").count, 1)
        XCTAssertEqual(errors("warmEngineStartFailed").first?.error?.parameters?["step"], "start")
    }

    /// A new default microphone may need a moment (issue #55): one retry per request, and never an ERROR.
    func testDeviceUnavailableBuildWarnsAndRetriesOnce() async throws {
        let host = hosts[0]
        host.configure { $0.prewarmOutcome = .failed("readFormats: device unavailable") }
        service.prewarm(deviceID: "42")
        await waitUntil { !capture.entries("Warm engine device not ready").isEmpty }
        XCTAssertEqual(capture.entries("Warm engine device not ready").first?.level, "WARN")
        XCTAssertEqual(capture.entries("Warm engine device not ready").first?.metadata?["step"], "readFormats")

        await waitUntil { host.prewarmDeviceIDs.count == 2 }
        try await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(host.prewarmDeviceIDs, [42, 42], "a second failure in a row does not retry")

        service.prewarm(deviceID: "43")
        await waitUntil { host.prewarmDeviceIDs.count == 4 }
        XCTAssertEqual(host.prewarmDeviceIDs, [42, 42, 43, 43], "a new request gets its own retry")
        XCTAssertEqual(errors("warmEngineBuildFailed").count, 0)
    }

    func testNoPermissionSkipsWithoutAHostCall() async throws {
        permission = .denied
        service.prewarm(deviceID: nil)
        try await Task.sleep(for: .milliseconds(50))

        XCTAssertEqual(hosts[0].prewarmDeviceIDs.count, 0)
        // Late entries of other services may also land in the capture; this one must be there.
        let skipped = capture.entries("Warm engine").filter { $0.metadata?["reason"] == "noPermission" }
        XCTAssertEqual(skipped.first?.metadata?["outcome"], "skipped")
    }

    /// A build that hangs on the host queue makes the next start time out; the host is then abandoned.
    func testHungBuildAbandonsTheHost() async throws {
        hosts[0].configure { $0.prewarmHangs = true }
        service.prewarm(deviceID: nil)
        await waitUntil { hosts[0].prewarmDeviceIDs.count == 1 }

        do {
            try await service.startRecording(
                deviceID: nil, maxDuration: .default, awaitBluetoothSwitch: false, attempt: 1,
                timeouts: StartTimeouts(setup: .milliseconds(100))
            )
            XCTFail("the start should time out")
        } catch let error as AudioSetupError {
            XCTAssertEqual(error, .timeout(step: "idle"))
        }
        await waitUntil { hosts.count == 2 }
        XCTAssertEqual(hosts.count, 2)
        XCTAssertEqual(hosts[0].abandonCalls, 1, "the old host is told to release its engines")
    }
}
