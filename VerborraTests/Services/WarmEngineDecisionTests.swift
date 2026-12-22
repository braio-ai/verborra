import CoreAudio
import Testing
@testable import Verborra

// MARK: - WarmEngineDecisionTests (issue #28)

/// When the engine built ahead may record, when none may be built, and when a build opened the input.
struct WarmEngineDecisionTests {
    private static let builtIn: AudioDeviceID = 80
    private static let usb: AudioDeviceID = 90

    private static func facts(
        requested: AudioDeviceID? = nil,
        builtFor: AudioDeviceID? = nil,
        deviceAtBuild: AudioDeviceID = builtIn,
        deviceNow: AudioDeviceID? = builtIn,
        nodeRate: Double = 48000,
        hardwareRate: Double = 48000,
        configurationChanged: Bool = false,
        sleptSinceBuild: Bool = false
    ) -> WarmFacts {
        WarmFacts(
            requested: requested, builtFor: builtFor, deviceAtBuild: deviceAtBuild, deviceNow: deviceNow,
            nodeRate: nodeRate, hardwareRate: hardwareRate, configurationChanged: configurationChanged,
            sleptSinceBuild: sleptSinceBuild
        )
    }

    @Test func allChecksHoldUsesTheEngine() {
        #expect(AudioEngineHost.canUseWarm(Self.facts()))
        #expect(AudioEngineHost.canUseWarm(Self.facts(requested: Self.usb, builtFor: Self.usb)))
    }

    @Test(arguments: [
        facts(requested: usb),                        // other device
        facts(builtFor: usb),                          // built for another device
        facts(deviceNow: usb),                         // default input changed
        facts(deviceNow: nil),                         // no default input now
        facts(configurationChanged: true),             // configuration change posted
        facts(sleptSinceBuild: true),                  // the Mac slept since the build
        facts(nodeRate: 44100),                        // stale node
        facts(nodeRate: 0, hardwareRate: 0)            // no format
    ])
    func anyFailedCheckRejectsTheEngine(_ facts: WarmFacts) {
        #expect(!AudioEngineHost.canUseWarm(facts))
    }

    @Test func skipReasonsInPriorityOrder() {
        #expect(AudioEngineHost.prewarmSkip(isBluetooth: true, hasInput: false, engineActive: true, disabled: true) == .bluetooth)
        #expect(AudioEngineHost.prewarmSkip(isBluetooth: false, hasInput: false, engineActive: true, disabled: true) == .noInputDevice)
        #expect(AudioEngineHost.prewarmSkip(isBluetooth: false, hasInput: true, engineActive: true, disabled: true) == .engineActive)
        #expect(AudioEngineHost.prewarmSkip(isBluetooth: false, hasInput: true, engineActive: false, disabled: true) == .disabled)
        #expect(AudioEngineHost.prewarmSkip(isBluetooth: false, hasInput: true, engineActive: false, disabled: false) == nil)
    }

    /// Issue #46: a Bluetooth default input never gets an engine, whatever else holds.
    @Test func aBluetoothInputAlwaysSkips() {
        for hasInput in [true, false] {
            for engineActive in [true, false] {
                for disabled in [true, false] {
                    #expect(AudioEngineHost.prewarmSkip(
                        isBluetooth: true, hasInput: hasInput, engineActive: engineActive, disabled: disabled
                    ) == .bluetooth)
                }
            }
        }
    }

    /// Issue #46: the default input can become a headset while the engine is being built.
    @Test func aBuiltEngineStaysOnlyOnTheSameNonBluetoothInput() {
        #expect(AudioEngineHost.keepsBuilt(defaultAtBuild: Self.builtIn, defaultAfter: Self.builtIn, isBluetoothAfter: false))
        #expect(!AudioEngineHost.keepsBuilt(defaultAtBuild: Self.builtIn, defaultAfter: Self.usb, isBluetoothAfter: false))
        #expect(!AudioEngineHost.keepsBuilt(defaultAtBuild: Self.builtIn, defaultAfter: nil, isBluetoothAfter: false))
        #expect(!AudioEngineHost.keepsBuilt(defaultAtBuild: Self.builtIn, defaultAfter: Self.builtIn, isBluetoothAfter: true))
    }

    /// The Bluetooth flag of a start comes from the device asked for, else the system default input; the
    /// engine's resolved device is only the last resort (for System Default it is the engine's private aggregate).
    @Test func transportDeviceComesFromTheRequestOrTheDefaultInput() {
        let aggregate: AudioDeviceID = 70
        #expect(AudioEngineHost.transportDevice(requested: Self.usb, defaultInput: Self.builtIn, resolved: aggregate) == Self.usb)
        #expect(AudioEngineHost.transportDevice(requested: nil, defaultInput: Self.builtIn, resolved: aggregate) == Self.builtIn)
        #expect(AudioEngineHost.transportDevice(requested: nil, defaultInput: nil, resolved: aggregate) == aggregate)
    }

    /// The time asleep (monotonic clock minus uptime clock) grew since the build: the Mac slept.
    @Test func aGrowingSleepOffsetMeansTheMacSlept() {
        let atBuild: UInt64 = 5_000_000_000
        #expect(!AudioEngineHost.slept(sleepOffsetAtBuild: atBuild, sleepOffsetNow: atBuild))
        #expect(!AudioEngineHost.slept(sleepOffsetAtBuild: atBuild, sleepOffsetNow: atBuild + 1_000_000))
        #expect(AudioEngineHost.slept(sleepOffsetAtBuild: atBuild, sleepOffsetNow: atBuild + 2_000_000_000))
        // The two clocks are read one after the other, so a Mac that never slept can read a few ns below zero.
        #expect(!AudioEngineHost.slept(sleepOffsetAtBuild: 0, sleepOffsetNow: 0 &- 83))
        #expect(!AudioEngineHost.slept(sleepOffsetAtBuild: 0 &- 83, sleepOffsetNow: 0))
    }

    @Test func onlyARisingInputCountsAsOpened() {
        #expect(AudioEngineHost.buildOpenedInput(runningBefore: false, runningAfter: true))
        #expect(!AudioEngineHost.buildOpenedInput(runningBefore: false, runningAfter: false))
        #expect(!AudioEngineHost.buildOpenedInput(runningBefore: true, runningAfter: true))
        #expect(!AudioEngineHost.buildOpenedInput(runningBefore: true, runningAfter: false))
    }
}
