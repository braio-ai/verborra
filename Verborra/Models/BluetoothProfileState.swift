import Foundation

// MARK: - Bluetooth Profile State (FR-035)

/// The detected profile of a Bluetooth device.
/// Derived from a combined analysis of three CoreAudio properties:
/// sample rate + input channels + output channels.
enum BluetoothProfileState: Sendable, Equatable {
    /// A2DP: high-quality playback (≥44.1 kHz, 0 input channels, stereo output)
    case a2dp(sampleRate: Float64)
    /// HFP: Hands-Free Profile for recording (≤24 kHz, input channels > 0, mono output)
    case hfp(sampleRate: Float64)
    /// The profile could not be detected (an intermediate state or a non-Bluetooth device)
    case unknown

    var isHFP: Bool {
        if case .hfp = self { return true }
        return false
    }

    var isA2DP: Bool {
        if case .a2dp = self { return true }
        return false
    }

    var sampleRate: Float64? {
        switch self {
        case .a2dp(let rate), .hfp(let rate): return rate
        case .unknown: return nil
        }
    }

    var profileName: String {
        switch self {
        case .a2dp: return "A2DP"
        case .hfp: return "HFP"
        case .unknown: return "unknown"
        }
    }
}

// MARK: - Bluetooth Preparation Context (FR-034)

/// The call context of the unified BT device preparation method.
enum BluetoothPreparationContext: String, Sendable {
    /// First recording start on a BT device
    case firstStart = "first_start"
    /// Switch from another device to BT
    case deviceSwitch = "device_switch"
    /// Reconnect after a disconnect
    case reconnect = "reconnect"
}

// MARK: - Bluetooth Preparation Result (FR-032)

/// The result of the unified preparation method.
enum BluetoothPreparationResult: Sendable {
    /// Switch done, the device is ready to record
    case ready(sampleRate: Float64)
    /// The device is already in HFP, no switch was needed
    case alreadyHFP(sampleRate: Float64)
    /// The switch did not finish within 5 seconds (FR-014)
    case timeout
    /// Preparation error
    case error(Error)
    /// The device is in A2DP and needs a switch: engine start triggers the switch
    case needsSwitch(currentSampleRate: Float64)
    /// The device disconnected during preparation
    case deviceDisconnected

    var isSuccess: Bool {
        switch self {
        case .ready, .alreadyHFP, .needsSwitch: return true
        case .timeout, .error, .deviceDisconnected: return false
        }
    }

    /// True if engine start should await BT format stabilization before recording
    var requiresStabilization: Bool {
        if case .needsSwitch = self { return true }
        return false
    }

    var sampleRate: Float64? {
        switch self {
        case .ready(let rate), .alreadyHFP(let rate): return rate
        case .needsSwitch(let rate): return rate
        default: return nil
        }
    }

    var statusName: String {
        switch self {
        case .ready: return "success"
        case .alreadyHFP: return "already_hfp"
        case .needsSwitch: return "needs_switch"
        case .timeout: return "timeout"
        case .error: return "error"
        case .deviceDisconnected: return "device_disconnected"
        }
    }
}

// Equatable conformance for BluetoothPreparationResult (excluding Error associated value)
extension BluetoothPreparationResult: Equatable {
    static func == (lhs: BluetoothPreparationResult, rhs: BluetoothPreparationResult) -> Bool {
        switch (lhs, rhs) {
        case (.ready(let a), .ready(let b)): return a == b
        case (.alreadyHFP(let a), .alreadyHFP(let b)): return a == b
        case (.needsSwitch(let a), .needsSwitch(let b)): return a == b
        case (.timeout, .timeout): return true
        case (.deviceDisconnected, .deviceDisconnected): return true
        case (.error, .error): return true
        default: return false
        }
    }
}
