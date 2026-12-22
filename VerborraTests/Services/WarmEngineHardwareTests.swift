import AVFoundation
import CoreAudio
import XCTest
@testable import Verborra

// MARK: - WarmEngineHardwareTests (issue #28)

/// The engine built ahead on real hardware. The indicator test opens no microphone and runs by default; it skips
/// without microphone access or a non-Bluetooth input. Tests that open the microphone run only with
/// `TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1` (xcodebuild strips the prefix). Nothing here asks for permission.
/// The tests use the default input when it is not Bluetooth, else the first non-Bluetooth input (built-in first)
/// by explicit id; they never change the default input and never open a Bluetooth one.
final class WarmEngineHardwareTests: XCTestCase {
    private var hardwareEnabled: Bool {
        ProcessInfo.processInfo.environment["VERBORRA_AUDIO_HARDWARE"] == "1"
    }

    /// The input under test: `requested` is nil when it is the default input, else its explicit id.
    private func usableInput() throws -> (device: AudioDeviceID, requested: AudioDeviceID?) {
        guard AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
            throw XCTSkip("no microphone access")
        }
        if let device = CoreAudioQuery.defaultInputDevice(), CoreAudioQuery.hasInputStreams(device),
           !CoreAudioQuery.isBluetooth(device) {
            return (device, nil)
        }
        let inputs = Self.allDevices().filter { CoreAudioQuery.hasInputStreams($0) && !CoreAudioQuery.isBluetooth($0) }
        guard let device = inputs.first(where: { Self.transport($0) == kAudioDeviceTransportTypeBuiltIn }) ?? inputs.first else {
            throw XCTSkip("no non-Bluetooth input")
        }
        return (device, device)
    }

    private static func allDevices() -> [AudioDeviceID] {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let system = AudioObjectID(kAudioObjectSystemObject)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr else { return [] }
        var devices = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &devices) == noErr else { return [] }
        return devices
    }

    private static func transport(_ device: AudioDeviceID) -> UInt32 {
        var transport: UInt32 = 0
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyTransportType,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<UInt32>.size)
        _ = AudioObjectGetPropertyData(device, &address, 0, nil, &size, &transport)
        return transport
    }

    /// Building ahead leaves the input stopped, so the orange indicator stays off.
    func testBuiltAheadEngineLeavesTheInputStopped() async throws {
        let (device, requested) = try usableInput()
        guard !CoreAudioQuery.isRunningSomewhere(device), !CoreAudioQuery.isThisProcessRunningInput() else {
            throw XCTSkip("the input is already running")
        }
        let host = AudioEngineHost()

        let outcome = await host.prewarm(deviceID: requested)

        guard case .built = outcome else { return XCTFail("got \(outcome)") }
        XCTAssertFalse(CoreAudioQuery.isRunningSomewhere(device))
        XCTAssertFalse(CoreAudioQuery.isThisProcessRunningInput())
    }

    /// a matching start records on the engine built ahead and creates none.
    func testWarmStartUsesTheBuiltAheadEngine() async throws {
        try XCTSkipUnless(hardwareEnabled, "set TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1")
        let requested = try usableInput().requested
        let host = AudioEngineHost()
        var hotPathMs: [Double] = []

        for cycle in 1...20 {
            let outcome = await host.prewarm(deviceID: requested)
            guard case .built = outcome else { return XCTFail("cycle \(cycle): \(outcome)") }
            let result = try await host.start(deviceID: requested, generation: UInt64(cycle)) { _, _ in }
            await host.stop()
            XCTAssertTrue(result.timings.usedWarmEngine, "cycle \(cycle): \(result.timings.warmFallback)")
            XCTAssertEqual(result.timings.engineCreateMs, 0, "cycle \(cycle)")
            hotPathMs.append(result.timings.installTapMs + result.timings.prepareMs + result.timings.startMs)
        }

        let median = hotPathMs.sorted()[hotPathMs.count / 2]
        // Task 4.7 gate: do not loosen; if it fails, option C needs its own plan.
        XCTAssertLessThanOrEqual(median, 200, "median installTap + prepare + start: \(Int(median)) ms")
    }

    /// a start records on its trigger engine when the rates match after the trigger ran. The trigger path is
    /// the same for any input, so it runs on a non-Bluetooth one and never switches a headset's profile.
    func testTriggerEngineRecords() async throws {
        try XCTSkipUnless(hardwareEnabled, "set TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1")
        let requested = try usableInput().requested
        let host = AudioEngineHost()
        let buffer = expectation(description: "first buffer")
        buffer.assertForOverFulfill = false

        _ = try await host.startBluetoothTrigger(deviceID: requested, generation: 1)
        let result = try await host.start(deviceID: requested, generation: 1) { _, _ in buffer.fulfill() }
        await fulfillment(of: [buffer], timeout: 1)
        await host.stop()

        XCTAssertTrue(result.timings.reusedTriggerEngine)
    }

    // MARK: - Abandoned host (issue #46)

    /// Work queued on an abandoned host opens no microphone.
    func testAbandonedHostStartsNothing() async {
        let host = AudioEngineHost()
        host.abandon()

        do {
            _ = try await host.start(deviceID: nil, generation: 1) { _, _ in }
            XCTFail("an abandoned host must not start")
            await host.stop()
        } catch {
            XCTAssertEqual(error as? AudioSetupError, .cancelled)
        }
        do {
            _ = try await host.startBluetoothTrigger(deviceID: nil, generation: 1)
            XCTFail("an abandoned host must not start a trigger")
            await host.stop()
        } catch {
            XCTAssertEqual(error as? AudioSetupError, .cancelled)
        }
        let outcome = await host.prewarm(deviceID: nil)
        XCTAssertEqual(outcome, .skipped(.disabled))
        XCTAssertFalse(host.isEngineRunning)
    }

    func testAbandonedHostReleasesTheInput() async throws {
        try XCTSkipUnless(hardwareEnabled, "set TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1")
        let requested = try usableInput().requested
        let host = AudioEngineHost()
        _ = try await host.start(deviceID: requested, generation: 1) { _, _ in }
        XCTAssertTrue(CoreAudioQuery.isThisProcessRunningInput())

        host.abandon()

        let deadline = ContinuousClock.now + .seconds(1)
        while CoreAudioQuery.isThisProcessRunningInput(), ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(20))
        }
        XCTAssertFalse(CoreAudioQuery.isThisProcessRunningInput())
    }
}
