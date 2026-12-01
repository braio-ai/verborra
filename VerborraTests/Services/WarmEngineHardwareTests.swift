import AVFoundation
import CoreAudio
import XCTest
@testable import Verborra

// MARK: - WarmEngineHardwareTests (issue #28, A7, A8, R12)

/// The engine built ahead on real hardware. The indicator test opens no microphone and runs by default; it skips
/// without microphone access or a non-Bluetooth default input. Tests that open the microphone run only with
/// `TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1` (xcodebuild strips the prefix). Nothing here asks for permission.
final class WarmEngineHardwareTests: XCTestCase {
    private var hardwareEnabled: Bool {
        ProcessInfo.processInfo.environment["VERBORRA_AUDIO_HARDWARE"] == "1"
    }

    /// The default input, if microphone access is granted and it is a non-Bluetooth device.
    private func usableDefaultInput() throws -> AudioDeviceID {
        guard AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
            throw XCTSkip("no microphone access")
        }
        guard let device = CoreAudioQuery.defaultInputDevice(), CoreAudioQuery.hasInputStreams(device) else {
            throw XCTSkip("no default input")
        }
        guard !CoreAudioQuery.isBluetooth(device) else {
            throw XCTSkip("default input is Bluetooth; nothing is built ahead for it")
        }
        return device
    }

    /// A8: building ahead leaves the input stopped, so the orange indicator stays off.
    func testBuiltAheadEngineLeavesTheInputStopped() async throws {
        let device = try usableDefaultInput()
        guard !CoreAudioQuery.isRunningSomewhere(device), !CoreAudioQuery.isThisProcessRunningInput() else {
            throw XCTSkip("the input is already running")
        }
        let host = AudioEngineHost()

        let outcome = await host.prewarm(deviceID: nil)

        guard case .built = outcome else { return XCTFail("got \(outcome)") }
        XCTAssertFalse(CoreAudioQuery.isRunningSomewhere(device))
        XCTAssertFalse(CoreAudioQuery.isThisProcessRunningInput())
    }

    /// A7: a matching start records on the engine built ahead and creates none.
    func testWarmStartUsesTheBuiltAheadEngine() async throws {
        try XCTSkipUnless(hardwareEnabled, "set TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1")
        _ = try usableDefaultInput()
        let host = AudioEngineHost()
        var hotPathMs: [Double] = []

        for cycle in 1...20 {
            let outcome = await host.prewarm(deviceID: nil)
            guard case .built = outcome else { return XCTFail("cycle \(cycle): \(outcome)") }
            let result = try await host.start(deviceID: nil, generation: UInt64(cycle)) { _, _ in }
            await host.stop()
            XCTAssertTrue(result.timings.usedWarmEngine, "cycle \(cycle): \(result.timings.warmFallback)")
            XCTAssertEqual(result.timings.engineCreateMs, 0, "cycle \(cycle)")
            hotPathMs.append(result.timings.installTapMs + result.timings.prepareMs + result.timings.startMs)
        }

        let median = hotPathMs.sorted()[hotPathMs.count / 2]
        // Task 4.7 gate: do not loosen; if it fails, option C needs its own plan.
        XCTAssertLessThanOrEqual(median, 200, "median installTap + prepare + start: \(Int(median)) ms")
    }

    /// A9: a Bluetooth start records on its trigger engine when the rates match after the switch.
    func testTriggerEngineRecords() async throws {
        try XCTSkipUnless(hardwareEnabled, "set TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1")
        guard AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
            throw XCTSkip("no microphone access")
        }
        let host = AudioEngineHost()
        let buffer = expectation(description: "first buffer")
        buffer.assertForOverFulfill = false

        _ = try await host.startBluetoothTrigger(deviceID: nil, generation: 1)
        let result = try await host.start(deviceID: nil, generation: 1) { _, _ in buffer.fulfill() }
        await fulfillment(of: [buffer], timeout: 1)
        await host.stop()

        XCTAssertTrue(result.timings.reusedTriggerEngine)
    }
}
