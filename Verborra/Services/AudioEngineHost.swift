import Atomics
@preconcurrency import AVFoundation
import CoreAudio
import Foundation
import os

// MARK: - AudioSetupError

enum AudioSetupError: Error, Equatable {
    case deviceUnavailable(step: String)
    /// Node and hardware sample rates still differ after one engine re-create.
    case formatMismatch(node: Double, hardware: Double)
    case objcException(step: String, name: String, reason: String)
    case engineStartFailed(step: String, underlying: String)
    /// Raised by the facade (`AudioCaptureService`), never by the host.
    case timeout(step: String)
    case cancelled

    var errorCode: String {
        switch self {
        case .deviceUnavailable: return "deviceUnavailable"
        case .formatMismatch: return "formatMismatch"
        case .objcException(_, let name, _): return "objcException:\(name)"
        case .engineStartFailed: return "engineStartFailed"
        case .timeout: return "timeout"
        case .cancelled: return "cancelled"
        }
    }

    var step: String {
        switch self {
        case .deviceUnavailable(let step), .objcException(let step, _, _),
             .engineStartFailed(let step, _), .timeout(let step):
            return step
        case .formatMismatch: return "readFormats"
        case .cancelled: return "cancelled"
        }
    }

    var reason: String {
        switch self {
        case .deviceUnavailable: return "device unavailable"
        case .formatMismatch(let node, let hardware): return "node \(node) Hz ≠ hardware \(hardware) Hz"
        case .objcException(_, let name, let reason): return "\(name): \(reason)"
        case .engineStartFailed(_, let underlying): return underlying
        case .timeout(let step): return "timeout at \(step)"
        case .cancelled: return "cancelled"
        }
    }

    var startFailureReason: StartFailureReason {
        switch self {
        case .deviceUnavailable, .cancelled: return .deviceUnavailable
        case .formatMismatch(let node, let hardware): return .formatMismatch(node: node, hardware: hardware)
        case .objcException(_, let name, let reason): return .audioException(name: name, reason: reason)
        case .engineStartFailed(_, let underlying): return .engineStartFailed(underlying)
        case .timeout(let step): return .timeout(step: step)
        }
    }
}

// MARK: - AudioSetupTimings

/// Per-attempt step timings.
struct AudioSetupTimings: Sendable {
    var engineCreateMs: Double = 0
    var setDeviceMs: Double = 0
    var readFormatsMs: Double = 0
    var installTapMs: Double = 0
    var prepareMs: Double = 0
    var startMs: Double = 0
    /// `clock_gettime_nsec_np(CLOCK_UPTIME_RAW)` just before `engine.start()` (issue #28).
    var engineStartUptimeNs: UInt64 = 0
    var nodeSampleRate: Double = 0
    var hwSampleRate: Double = 0
    var channels: UInt32 = 0
    var recreatedForStaleNode = false
    /// The input node's client format was set to the device's rate after choosing the device.
    var alignedClientFormat = false
    /// Issue #28: the start recorded on the engine built ahead.
    var usedWarmEngine = false
    /// Why an engine built ahead was not used: empty, `stale` (a check failed) or `startFailed`.
    var warmFallback = ""
    /// Step and reason of the exception or start error on the engine built ahead; empty otherwise.
    var warmFailure = ""
    /// A Bluetooth start recorded on its trigger engine.
    var reusedTriggerEngine = false
}

/// A failure from the host, with the timings collected up to that point.
struct AudioSetupFailure: Error {
    let error: AudioSetupError
    let timings: AudioSetupTimings
}

struct AudioHostStartResult: @unchecked Sendable {
    let timings: AudioSetupTimings
    let nodeFormat: AVAudioFormat
    let resolvedDevice: AudioDeviceID
    let deviceName: String?
    var isBluetooth = false
}

// MARK: - Engine built ahead (issue #28)

/// Why no engine was built ahead.
enum WarmSkipReason: String, Sendable {
    case bluetooth, noInputDevice, noPermission, engineActive, disabled
}

/// Result of `AudioEngineHosting.prewarm`.
enum WarmOutcome: Equatable, Sendable {
    case built(ms: Double)
    /// An engine built ahead for the same device and default input, with no configuration change, is kept.
    case kept
    case skipped(WarmSkipReason)
    /// Step and reason of the failure.
    case failed(String)
    /// This app's input started running during the build; building ahead stays off until relaunch.
    case openedInput
}

/// What a start checks before it records on the engine built ahead. Every field but `builtFor` and
/// `deviceAtBuild` is read at the start, never cached from the build.
struct WarmFacts: Equatable, Sendable {
    /// The device the start asks for (nil = system default).
    var requested: AudioDeviceID?
    /// The device the engine was built for (nil = system default).
    var builtFor: AudioDeviceID?
    /// The system default input when the engine was built.
    var deviceAtBuild: AudioDeviceID
    /// The system default input now.
    var deviceNow: AudioDeviceID?
    /// The built-ahead engine's `inputNode.outputFormat(forBus: 0)` rate, read now.
    var nodeRate: Double
    /// `kAudioDevicePropertyNominalSampleRate`, read now.
    var hardwareRate: Double
    /// `AVAudioEngineConfigurationChange` was posted for the engine since it was built.
    var configurationChanged: Bool
    /// The Mac slept since the build (the wake state changed).
    var sleptSinceBuild = false
}

// MARK: - AudioSetupStep

enum AudioSetupStep: Int, CaseIterable {
    case idle
    case engineCreate
    case setDevice
    case readFormats
    case installTap
    case prepare
    case start
    case btTrigger

    var name: String {
        switch self {
        case .idle: return "idle"
        case .engineCreate: return "engineCreate"
        case .setDevice: return "setDevice"
        case .readFormats: return "readFormats"
        case .installTap: return "installTap"
        case .prepare: return "prepare"
        case .start: return "start"
        case .btTrigger: return "btTrigger"
        }
    }
}

// MARK: - CoreAudioQuery

/// Nonisolated CoreAudio property reads, usable from the host queue.
enum CoreAudioQuery {
    static func nominalSampleRate(_ deviceID: AudioDeviceID) -> Double? {
        var sampleRate: Float64 = 0
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyNominalSampleRate,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<Float64>.size)
        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &sampleRate) == noErr else {
            return nil
        }
        return sampleRate
    }

    static func name(_ deviceID: AudioDeviceID) -> String? {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioObjectPropertyName,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var name: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &name) == noErr,
              let cfString = name?.takeRetainedValue() else {
            return nil
        }
        return cfString as String
    }

    static func isBluetooth(_ deviceID: AudioDeviceID) -> Bool {
        var transport: UInt32 = 0
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyTransportType,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &transport) == noErr else { return false }
        return transport == kAudioDeviceTransportTypeBluetooth || transport == kAudioDeviceTransportTypeBluetoothLE
    }

    /// The system default input device; nil if there is none.
    static func defaultInputDevice() -> AudioDeviceID? {
        var deviceID = AudioDeviceID(kAudioObjectUnknown)
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &deviceID)
        guard status == noErr, deviceID != kAudioObjectUnknown else { return nil }
        return deviceID
    }

    /// `kAudioDevicePropertyDeviceIsRunningSomewhere`: any process, input or output side, runs the device.
    static func isRunningSomewhere(_ deviceID: AudioDeviceID) -> Bool {
        var running: UInt32 = 0
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceIsRunningSomewhere,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &running) == noErr else { return false }
        return running != 0
    }

    /// `kAudioProcessPropertyIsRunningInput` of this process: what lights the orange microphone indicator.
    static func isThisProcessRunningInput() -> Bool {
        var pid = getpid()
        var process = AudioObjectID(kAudioObjectUnknown)
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyTranslatePIDToProcessObject,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &address, UInt32(MemoryLayout<pid_t>.size), &pid, &size, &process
        ) == noErr, process != kAudioObjectUnknown else { return false }
        var running: UInt32 = 0
        address.mSelector = kAudioProcessPropertyIsRunningInput
        size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(process, &address, 0, nil, &size, &running) == noErr else { return false }
        return running != 0
    }

    static func hasInputStreams(_ deviceID: AudioDeviceID) -> Bool {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreams,
            mScope: kAudioObjectPropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )
        var size: UInt32 = 0
        return AudioObjectGetPropertyDataSize(deviceID, &address, 0, nil, &size) == noErr && size > 0
    }
}

// MARK: - AudioEngineHosting

/// What `AudioCaptureService` needs from an engine host; lets tests replace the real host.
protocol AudioEngineHosting: AnyObject, Sendable {
    /// The step running right now (for timeout logging).
    var currentStep: AudioSetupStep { get }
    var isEngineRunning: Bool { get }
    func start(
        deviceID: AudioDeviceID?,
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) async throws -> AudioHostStartResult
    func startBluetoothTrigger(deviceID: AudioDeviceID?, generation: UInt64) async throws -> AudioDeviceID
    /// Fire-and-forget teardown of `generation` (or whatever engine is current).
    func teardown(generation: UInt64?)
    func stop() async
    /// Issue #46: the facade drops this host. It opens no microphone from now on, and its engines are
    /// released as soon as the call that hangs returns. Never blocks.
    func abandon()
    /// Issue #28: builds the next engine ahead for `deviceID` (nil = system default) and keeps it
    /// stopped, with no tap; the next matching `start` records on it.
    func prewarm(deviceID: AudioDeviceID?) async -> WarmOutcome
}

extension AudioEngineHosting {
    func prewarm(deviceID: AudioDeviceID?) async -> WarmOutcome { .skipped(.disabled) }
    func abandon() {}
}

// MARK: - AudioEngineHost

/// Owns one `AVAudioEngine` and runs every engine/CoreAudio call made during start and stop
/// on its own serial queue, never on the main thread. Never touches `@MainActor` state.
/// If a call hangs, the facade abandons this host and creates a new one for the next attempt.
final class AudioEngineHost: AudioEngineHosting, @unchecked Sendable {
    private let queue = DispatchQueue(label: "ai.braio.verborra.audio-engine", qos: .userInitiated)
    /// Only mutated on `queue`; read under the lock for `isEngineRunning`.
    private let engineBox = OSAllocatedUnfairLock<AVAudioEngine?>(initialState: nil)
    /// Generation of the engine currently owned (only touched on `queue`).
    private var engineGeneration: UInt64 = 0

    private let currentStepRaw = ManagedAtomic<Int>(AudioSetupStep.idle.rawValue)
    /// Set once by `abandon()`; calls already queued then start nothing.
    private let abandoned = ManagedAtomic<Bool>(false)

    /// An engine built ahead: created, device set, formats read, `prepare()`d; never started, no tap.
    private final class WarmEngine {
        let engine: AVAudioEngine
        let builtFor: AudioDeviceID?
        let device: AudioDeviceID
        let deviceAtBuild: AudioDeviceID
        let sleepOffsetAtBuild = AudioEngineHost.sleepOffsetNs()
        let configurationChanged = ManagedAtomic<Bool>(false)
        var observer: NSObjectProtocol?

        init(engine: AVAudioEngine, builtFor: AudioDeviceID?, device: AudioDeviceID, deviceAtBuild: AudioDeviceID) {
            self.engine = engine
            self.builtFor = builtFor
            self.device = device
            self.deviceAtBuild = deviceAtBuild
        }
    }

    /// Only touched on `queue`. `teardown` and `stop` never touch it.
    private var warm: WarmEngine?
    /// Generation and device of the Bluetooth trigger engine in `engineBox` (only touched on `queue`).
    private var trigger: (generation: UInt64, device: AudioDeviceID)?
    /// Set when a build turned this app's input on; nothing is built ahead until relaunch.
    private static let warmDisabled = ManagedAtomic<Bool>(false)

    /// The step running right now (for timeout logging).
    var currentStep: AudioSetupStep {
        AudioSetupStep(rawValue: currentStepRaw.load(ordering: .relaxed)) ?? .idle
    }

    var isEngineRunning: Bool {
        engineBox.withLock { $0?.isRunning ?? false }
    }

    // MARK: Engine built ahead: decisions

    /// A start records on the engine built ahead only if all five checks hold: the same input, the same device, no configuration
    /// change, no sleep since the build and a node rate equal to the hardware rate.
    static func canUseWarm(_ facts: WarmFacts) -> Bool {
        facts.requested == facts.builtFor
            && facts.deviceNow == facts.deviceAtBuild
            && !facts.configurationChanged
            && !facts.sleptSinceBuild
            && facts.nodeRate > 0
            && facts.nodeRate == facts.hardwareRate
    }

    /// Why no engine may be built ahead now, in priority order; nil when one may.
    static func prewarmSkip(isBluetooth: Bool, hasInput: Bool, engineActive: Bool, disabled: Bool) -> WarmSkipReason? {
        if isBluetooth { return .bluetooth }
        if !hasInput { return .noInputDevice }
        if engineActive { return .engineActive }
        if disabled { return .disabled }
        return nil
    }

    /// Whether an engine just built ahead may stay.
    static func keepsBuilt(defaultAtBuild: AudioDeviceID?, defaultAfter: AudioDeviceID?, isBluetoothAfter: Bool) -> Bool {
        defaultAtBuild == defaultAfter && !isBluetoothAfter
    }

    /// The device whose transport decides the Bluetooth flag of a start: the one asked for, else the system
    /// default input. For System Default the engine resolves to its private aggregate, never Bluetooth, so the
    /// resolved device is only the last resort.
    static func transportDevice(requested: AudioDeviceID?, defaultInput: AudioDeviceID?, resolved: AudioDeviceID) -> AudioDeviceID {
        requested ?? defaultInput ?? resolved
    }

    /// Time spent asleep since boot: the monotonic clock runs during sleep, the uptime clock does not.
    static func sleepOffsetNs() -> UInt64 {
        clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW) &- clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
    }

    /// True when the time asleep grew by more than a second since the build. Signed, because the two clocks are
    /// read one after the other and the offset of a Mac that never slept can be a few ns below zero.
    static func slept(sleepOffsetAtBuild: UInt64, sleepOffsetNow: UInt64) -> Bool {
        Int64(bitPattern: sleepOffsetNow &- sleepOffsetAtBuild) > 1_000_000_000
    }

    /// True when the build turned this app's input on (the orange indicator).
    static func buildOpenedInput(runningBefore: Bool, runningAfter: Bool) -> Bool {
        !runningBefore && runningAfter
    }

    // MARK: Engine built ahead

    func prewarm(deviceID: AudioDeviceID?) async -> WarmOutcome {
        (try? await runOnQueue { self.performPrewarm(deviceID: deviceID) }) ?? .failed("prewarm: queue")
    }

    // MARK: Start

    func start(
        deviceID: AudioDeviceID?,
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) async throws -> AudioHostStartResult {
        try await runOnQueue {
            var result = try self.performStart(deviceID: deviceID, generation: generation, onBuffer: onBuffer)
            result.isBluetooth = CoreAudioQuery.isBluetooth(Self.transportDevice(
                requested: deviceID, defaultInput: CoreAudioQuery.defaultInputDevice(), resolved: result.resolvedDevice
            ))
            return result
        }
    }

    /// Starts the engine without a tap so a Bluetooth headset switches to its mic profile (A2DP → HFP).
    /// Returns the resolved device. The next `start` replaces this engine.
    func startBluetoothTrigger(deviceID: AudioDeviceID?, generation: UInt64) async throws -> AudioDeviceID {
        try await runOnQueue {
            try self.checkNotAbandoned()
            self.setStep(.btTrigger)
            defer { self.setStep(.idle) }
            self.discardEngine()
            let engine = AVAudioEngine()
            let resolved = try self.applyDevice(deviceID, to: engine)
            try self.checkNotAbandoned()
            var startError: Error?
            if let exception = VBRTryCatch({
                engine.prepare()
                do { try engine.start() } catch { startError = error }
            }) {
                throw AudioSetupFailure(error: .objcException(step: "btTrigger", name: Self.name(exception), reason: Self.reason(exception)), timings: AudioSetupTimings())
            }
            if let startError {
                throw AudioSetupFailure(error: .engineStartFailed(step: "btTrigger", underlying: startError.localizedDescription), timings: AudioSetupTimings())
            }
            self.engineBox.withLock { $0 = engine }
            self.engineGeneration = generation
            self.trigger = (generation, resolved)
            return resolved
        }
    }

    // MARK: Stop

    /// Fire-and-forget teardown of `generation` (or whatever engine is current). Never awaited by cancel paths.
    func teardown(generation: UInt64?) {
        queue.async {
            guard generation == nil || generation == self.engineGeneration else { return }
            self.discardEngine()
        }
    }

    /// Stops the engine after a completed capture.
    func stop() async {
        _ = try? await runOnQueue { self.discardEngine() }
    }

    func abandon() {
        abandoned.store(true, ordering: .releasing)
        queue.async {
            self.discardEngine()
            self.discardWarm()
        }
    }

    // MARK: - Private (host queue only)

    private func checkNotAbandoned() throws {
        if abandoned.load(ordering: .acquiring) { throw AudioSetupError.cancelled }
    }

    private func runOnQueue<T>(_ work: @escaping () throws -> T) async throws -> T {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    continuation.resume(returning: try work())
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func performStart(
        deviceID: AudioDeviceID?,
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) throws -> AudioHostStartResult {
        try checkNotAbandoned()
        defer { setStep(.idle) }
        if let reused = try startOnTrigger(generation: generation, onBuffer: onBuffer) {
            return reused
        }
        discardEngine()

        var timings = AudioSetupTimings()
        // Issue #28: record on the engine built ahead when every check holds; otherwise, or when
        // its tap or start fails, build a fresh engine in the same attempt.
        if let warm = takeWarm() {
            setStep(.readFormats)
            let clock = ContinuousClock.now
            let format = warm.engine.inputNode.outputFormat(forBus: 0)
            let facts = WarmFacts(
                requested: deviceID, builtFor: warm.builtFor, deviceAtBuild: warm.deviceAtBuild,
                deviceNow: CoreAudioQuery.defaultInputDevice(), nodeRate: format.sampleRate,
                hardwareRate: CoreAudioQuery.nominalSampleRate(warm.device) ?? 0,
                configurationChanged: warm.configurationChanged.load(ordering: .relaxed),
                sleptSinceBuild: Self.slept(sleepOffsetAtBuild: warm.sleepOffsetAtBuild, sleepOffsetNow: Self.sleepOffsetNs())
            )
            if Self.canUseWarm(facts) {
                var warmTimings = AudioSetupTimings()
                warmTimings.readFormatsMs = Self.ms(since: clock)
                warmTimings.nodeSampleRate = facts.nodeRate
                warmTimings.hwSampleRate = facts.hardwareRate
                warmTimings.channels = format.channelCount
                warmTimings.usedWarmEngine = true
                do {
                    return try startEngine(
                        CreatedEngine(engine: warm.engine, device: warm.device, format: format), timings: warmTimings,
                        generation: generation, onBuffer: onBuffer
                    )
                } catch let failure as AudioSetupFailure {
                    timings.warmFallback = "startFailed"
                    timings.warmFailure = "\(failure.error.step): \(failure.error.reason)"
                }
            } else {
                timings.warmFallback = "stale"
            }
            _ = VBRTryCatch { warm.engine.stop() }
        }

        var created = try createEngine(deviceID: deviceID, timings: &timings)

        // 3a: a stale node format means the engine cached an old device rate — re-create once.
        if timings.nodeSampleRate != timings.hwSampleRate {
            timings.recreatedForStaleNode = true
            created = try createEngine(deviceID: deviceID, timings: &timings)
            if timings.nodeSampleRate != timings.hwSampleRate {
                throw AudioSetupFailure(error: .formatMismatch(node: timings.nodeSampleRate, hardware: timings.hwSampleRate), timings: timings)
            }
        }
        return try startEngine(created, timings: timings, generation: generation, onBuffer: onBuffer)
    }

    /// Steps 4–6: tap in the node's own format, prepare, start; then the engine becomes current.
    private func startEngine(
        _ created: CreatedEngine,
        timings startTimings: AudioSetupTimings,
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) throws -> AudioHostStartResult {
        // The engine calls before this one may have hung until the facade gave up on this host.
        try checkNotAbandoned()
        let (engine, resolved, format) = (created.engine, created.device, created.format)
        var timings = startTimings

        // 4: tap in the node's own format
        setStep(.installTap)
        var clock = ContinuousClock.now
        if let exception = VBRTryCatch({
            engine.inputNode.installTap(onBus: 0, bufferSize: 4096, format: nil) { buffer, time in
                onBuffer(buffer, time)
            }
        }) {
            throw AudioSetupFailure(error: .objcException(step: "installTap", name: Self.name(exception), reason: Self.reason(exception)), timings: timings)
        }
        timings.installTapMs = Self.ms(since: clock)

        // 5: prepare
        setStep(.prepare)
        clock = ContinuousClock.now
        if let exception = VBRTryCatch({ engine.prepare() }) {
            Self.removeTap(engine)
            throw AudioSetupFailure(error: .objcException(step: "prepare", name: Self.name(exception), reason: Self.reason(exception)), timings: timings)
        }
        timings.prepareMs = Self.ms(since: clock)

        // 6: start
        setStep(.start)
        clock = ContinuousClock.now
        timings.engineStartUptimeNs = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        var startError: Error?
        if let exception = VBRTryCatch({
            do { try engine.start() } catch { startError = error }
        }) {
            Self.removeTap(engine)
            throw AudioSetupFailure(error: .objcException(step: "start", name: Self.name(exception), reason: Self.reason(exception)), timings: timings)
        }
        if let startError {
            Self.removeTap(engine)
            throw AudioSetupFailure(error: .engineStartFailed(step: "start", underlying: startError.localizedDescription), timings: timings)
        }
        timings.startMs = Self.ms(since: clock)

        engineBox.withLock { $0 = engine }
        engineGeneration = generation
        return AudioHostStartResult(
            timings: timings, nodeFormat: format, resolvedDevice: resolved,
            deviceName: CoreAudioQuery.name(resolved)
        )
    }

    /// Issue #28: records on this generation's Bluetooth trigger engine when, after the profile switch, the
    /// node rate equals the hardware rate; nil when there is none or the rates differ (the trigger is then dropped).
    private func startOnTrigger(
        generation: UInt64,
        onBuffer: @escaping @Sendable (AVAudioPCMBuffer, AVAudioTime) -> Void
    ) throws -> AudioHostStartResult? {
        guard let trigger, trigger.generation == generation, let engine = engineBox.withLock({ $0 }) else { return nil }
        self.trigger = nil
        engineBox.withLock { $0 = nil }
        _ = VBRTryCatch { engine.stop() }

        setStep(.readFormats)
        let clock = ContinuousClock.now
        var timings = AudioSetupTimings()
        let hwRate = CoreAudioQuery.nominalSampleRate(trigger.device) ?? 0
        timings.alignedClientFormat = Self.alignClientFormat(of: engine.inputNode, to: hwRate)
        let format = engine.inputNode.outputFormat(forBus: 0)
        timings.readFormatsMs = Self.ms(since: clock)
        timings.nodeSampleRate = format.sampleRate
        timings.hwSampleRate = hwRate
        timings.channels = format.channelCount
        guard format.channelCount > 0, format.sampleRate > 0, format.sampleRate == hwRate else { return nil }
        timings.reusedTriggerEngine = true
        return try startEngine(
            CreatedEngine(engine: engine, device: trigger.device, format: format), timings: timings,
            generation: generation, onBuffer: onBuffer
        )
    }

    /// Builds the engine ahead (steps 1–3 and `prepare()`), unless one for the same device and default input
    /// is kept or a skip applies. An old built-ahead engine is discarded first, so none is ever left stale;
    /// one built before a sleep is never kept.
    private func performPrewarm(deviceID: AudioDeviceID?) -> WarmOutcome {
        guard !abandoned.load(ordering: .acquiring) else { return .skipped(.disabled) }
        defer { setStep(.idle) }
        let defaultNow = CoreAudioQuery.defaultInputDevice()
        let isBluetooth = Self.touchesBluetooth(deviceID, defaultInput: defaultNow)
        if !isBluetooth, let warm, warm.builtFor == deviceID, warm.deviceAtBuild == defaultNow,
           !warm.configurationChanged.load(ordering: .relaxed),
           !Self.slept(sleepOffsetAtBuild: warm.sleepOffsetAtBuild, sleepOffsetNow: Self.sleepOffsetNs()) {
            return .kept
        }
        discardWarm()

        let target = deviceID ?? defaultNow
        if let reason = Self.prewarmSkip(
            isBluetooth: isBluetooth,
            hasInput: target.map(CoreAudioQuery.hasInputStreams) ?? false,
            engineActive: engineBox.withLock { $0 != nil },
            disabled: Self.warmDisabled.load(ordering: .relaxed)
        ) {
            return .skipped(reason)
        }

        let started = ContinuousClock.now
        let runningBefore = CoreAudioQuery.isThisProcessRunningInput()
        var timings = AudioSetupTimings()
        let created: CreatedEngine
        do {
            created = try createEngine(deviceID: deviceID, timings: &timings)
        } catch let failure as AudioSetupFailure {
            return .failed("\(failure.error.step): \(failure.error.reason)")
        } catch {
            return .failed("engineCreate: \(error.localizedDescription)")
        }
        setStep(.prepare)
        if let exception = VBRTryCatch({ created.engine.prepare() }) {
            _ = VBRTryCatch { created.engine.stop() }
            return .failed("prepare: \(Self.name(exception)): \(Self.reason(exception))")
        }
        if Self.buildOpenedInput(runningBefore: runningBefore, runningAfter: CoreAudioQuery.isThisProcessRunningInput()) {
            _ = VBRTryCatch { created.engine.stop() }
            Self.warmDisabled.store(true, ordering: .relaxed)
            return .openedInput
        }
        let defaultAfter = CoreAudioQuery.defaultInputDevice()
        guard Self.keepsBuilt(
            defaultAtBuild: defaultNow, defaultAfter: defaultAfter,
            isBluetoothAfter: Self.touchesBluetooth(deviceID, defaultInput: defaultAfter)
        ) else {
            _ = VBRTryCatch { created.engine.stop() }
            return .skipped(.bluetooth)
        }

        let built = WarmEngine(
            engine: created.engine, builtFor: deviceID, device: created.device,
            deviceAtBuild: defaultNow ?? AudioDeviceID(kAudioObjectUnknown)
        )
        let changed = built.configurationChanged
        built.observer = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: created.engine, queue: nil
        ) { _ in changed.store(true, ordering: .relaxed) }
        warm = built
        return .built(ms: Self.ms(since: started))
    }

    /// A new engine sits on the default input until its device is set, so a Bluetooth default input counts
    /// even when the engine is for another microphone.
    private static func touchesBluetooth(_ deviceID: AudioDeviceID?, defaultInput: AudioDeviceID?) -> Bool {
        [deviceID, defaultInput].compactMap { $0 }.contains(where: CoreAudioQuery.isBluetooth)
    }

    /// Hands the built-ahead engine to a start; it is never built ahead twice.
    private func takeWarm() -> WarmEngine? {
        guard let taken = warm else { return nil }
        warm = nil
        if let observer = taken.observer { NotificationCenter.default.removeObserver(observer) }
        return taken
    }

    private func discardWarm() {
        guard let old = takeWarm() else { return }
        _ = VBRTryCatch { old.engine.stop() }
    }

    /// Result of steps 1–3.
    private struct CreatedEngine {
        let engine: AVAudioEngine
        let device: AudioDeviceID
        let format: AVAudioFormat
    }

    /// Steps 1–3: create the engine, set the device, read the node and hardware formats.
    private func createEngine(
        deviceID: AudioDeviceID?,
        timings: inout AudioSetupTimings
    ) throws -> CreatedEngine {
        setStep(.engineCreate)
        var clock = ContinuousClock.now
        let engine = AVAudioEngine()
        _ = engine.inputNode
        timings.engineCreateMs += Self.ms(since: clock)

        setStep(.setDevice)
        clock = ContinuousClock.now
        let resolved: AudioDeviceID
        do {
            resolved = try applyDevice(deviceID, to: engine)
        } catch let failure as AudioSetupFailure {
            throw AudioSetupFailure(error: failure.error, timings: timings)
        }
        timings.setDeviceMs += Self.ms(since: clock)

        setStep(.readFormats)
        clock = ContinuousClock.now
        let hwRate = CoreAudioQuery.nominalSampleRate(resolved) ?? engine.inputNode.outputFormat(forBus: 0).sampleRate
        if Self.alignClientFormat(of: engine.inputNode, to: hwRate) {
            timings.alignedClientFormat = true
        }
        let format = engine.inputNode.outputFormat(forBus: 0)
        timings.readFormatsMs += Self.ms(since: clock)
        timings.nodeSampleRate = format.sampleRate
        timings.hwSampleRate = hwRate
        timings.channels = format.channelCount

        guard format.channelCount > 0, format.sampleRate > 0, hwRate > 0 else {
            throw AudioSetupFailure(error: .deviceUnavailable(step: "readFormats"), timings: timings)
        }
        return CreatedEngine(engine: engine, device: resolved, format: format)
    }

    /// Step 2: point the input unit at `deviceID` (nil = system default) and check the result.
    private func applyDevice(_ deviceID: AudioDeviceID?, to engine: AVAudioEngine) throws -> AudioDeviceID {
        guard let deviceID else {
            return engine.inputNode.auAudioUnit.deviceID
        }
        guard CoreAudioQuery.hasInputStreams(deviceID), let audioUnit = engine.inputNode.audioUnit else {
            throw AudioSetupFailure(error: .deviceUnavailable(step: "setDevice"), timings: AudioSetupTimings())
        }
        var device = deviceID
        let status = AudioUnitSetProperty(
            audioUnit,
            kAudioOutputUnitProperty_CurrentDevice,
            kAudioUnitScope_Global,
            0,
            &device,
            UInt32(MemoryLayout<AudioDeviceID>.size)
        )
        guard status == noErr else {
            throw AudioSetupFailure(error: .deviceUnavailable(step: "setDevice"), timings: AudioSetupTimings())
        }
        return deviceID
    }

    /// A new engine starts on the default input; after switching to another device its input node keeps
    /// the old client rate (e.g. 44.1 kHz while the microphone runs at 48 kHz), and `start()` then fails
    /// with -10868. Input AUHAL doesn't convert rates, so the client format is set to the device's rate.
    /// Returns `true` when the format was changed.
    private static func alignClientFormat(of node: AVAudioInputNode, to hardwareRate: Double) -> Bool {
        let current = node.outputFormat(forBus: 0)
        guard hardwareRate > 0, current.sampleRate != hardwareRate, let audioUnit = node.audioUnit else {
            return false
        }
        var asbd = current.streamDescription.pointee
        asbd.mSampleRate = hardwareRate
        let status = AudioUnitSetProperty(
            audioUnit,
            kAudioUnitProperty_StreamFormat,
            kAudioUnitScope_Output,
            1,
            &asbd,
            UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        )
        return status == noErr
    }

    private func discardEngine() {
        trigger = nil
        guard let engine = engineBox.withLock({ $0 }) else { return }
        _ = VBRTryCatch {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
        }
        engineBox.withLock { $0 = nil }
    }

    private func setStep(_ step: AudioSetupStep) {
        currentStepRaw.store(step.rawValue, ordering: .relaxed)
    }

    private static func removeTap(_ engine: AVAudioEngine) {
        _ = VBRTryCatch { engine.inputNode.removeTap(onBus: 0) }
    }

    private static func ms(since start: ContinuousClock.Instant) -> Double {
        let elapsed = ContinuousClock.now - start
        return Double(elapsed.components.seconds) * 1000 + Double(elapsed.components.attoseconds) / 1e15
    }

    private static func name(_ error: Error) -> String {
        ((error as NSError).userInfo["name"] as? String) ?? "NSException"
    }

    private static func reason(_ error: Error) -> String {
        ((error as NSError).userInfo["reason"] as? String) ?? ""
    }
}

// MARK: - raceWithTimeout

/// Runs `operation` and returns its result, or throws `onTimeout()` after `timeout`, or
/// `CancellationError` when the calling task is cancelled — whichever happens first.
/// Unlike a task group it never waits for a stuck operation to finish.
func raceWithTimeout<T: Sendable>(
    _ timeout: Duration,
    onTimeout: @escaping @Sendable () -> Error,
    operation: @escaping @Sendable () async throws -> T
) async throws -> T {
    let state = OSAllocatedUnfairLock<CheckedContinuation<T, Error>?>(initialState: nil)
    let tasks = OSAllocatedUnfairLock<[Task<Void, Never>]>(initialState: [])

    @Sendable func finish(_ result: Result<T, Error>) {
        let continuation = state.withLock { value -> CheckedContinuation<T, Error>? in
            defer { value = nil }
            return value
        }
        continuation?.resume(with: result)
        tasks.withLock { $0.forEach { $0.cancel() } }
    }

    return try await withTaskCancellationHandler {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<T, Error>) in
            state.withLock { $0 = continuation }
            let work = Task {
                do { finish(.success(try await operation())) } catch { finish(.failure(error)) }
            }
            let timer = Task {
                try? await Task.sleep(for: timeout)
                guard !Task.isCancelled else { return }
                finish(.failure(onTimeout()))
            }
            tasks.withLock { $0 = [work, timer] }
            if Task.isCancelled { finish(.failure(CancellationError())) }
        }
    } onCancel: {
        finish(.failure(CancellationError()))
    }
}
