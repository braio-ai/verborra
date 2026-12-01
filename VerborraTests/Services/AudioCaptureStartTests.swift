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
    }

    var engineRunning: Bool {
        get { state.withLock { $0.engineRunning } }
        set { state.withLock { $0.engineRunning = newValue } }
    }

    var startCalls: Int { state.withLock { $0.startCalls } }

    var currentStep: AudioSetupStep { .idle }
    var isEngineRunning: Bool { engineRunning }

    func start(
        deviceID: AudioDeviceID?,
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) async throws -> AudioHostStartResult {
        state.withLock { $0.startCalls += 1 }
        let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1)!
        var timings = AudioSetupTimings()
        timings.nodeSampleRate = 48000
        timings.hwSampleRate = 48000
        return AudioHostStartResult(timings: timings, nodeFormat: format, resolvedDevice: 0, deviceName: "Test Mic")
    }

    func startBluetoothTrigger(deviceID: AudioDeviceID?, generation: UInt64) async throws -> AudioDeviceID {
        throw AudioSetupError.cancelled
    }

    func teardown(generation: UInt64?) {
        state.withLock { $0.teardownCalls += 1 }
    }

    func stop() async {}
}

// MARK: - AudioCaptureStartTests (issue #28, A6, A4)

/// The facade reports Recording when the engine has started, without waiting for a buffer.
@MainActor
final class AudioCaptureStartTests: XCTestCase {
    private var hosts: [ScriptedEngineHost] = []
    private var service: AudioCaptureService!

    override func setUp() {
        super.setUp()
        hosts = []
        service = AudioCaptureService(hostFactory: { [unowned self] in
            let host = ScriptedEngineHost()
            self.hosts.append(host)
            return host
        }, microphoneStatus: { .granted })
    }

    override func tearDown() {
        service.resetRecording()
        super.tearDown()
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
}
