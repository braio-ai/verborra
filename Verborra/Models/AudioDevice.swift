import CoreAudio
import Foundation

// MARK: - AudioDeviceTransportType

enum AudioDeviceTransportType: Sendable, Equatable, Hashable {
    case builtIn
    case usb
    case bluetooth
    case bluetoothLE
    case virtual
    case unknown

    /// Issue #30: the case name, sent with error reports as `input_transport`.
    var reportName: String { "\(self)" }

    var isBluetooth: Bool {
        self == .bluetooth || self == .bluetoothLE
    }

    /// SF Symbol shown on the microphone button of the control bar.
    var symbolName: String {
        switch self {
        case .builtIn: "laptopcomputer"
        case .bluetooth, .bluetoothLE: "headphones"
        case .usb: "cable.connector"
        case .virtual, .unknown: "mic"
        }
    }

    init(coreAudioTransportType: UInt32) {
        switch coreAudioTransportType {
        case kAudioDeviceTransportTypeBuiltIn:
            self = .builtIn
        case kAudioDeviceTransportTypeUSB:
            self = .usb
        case kAudioDeviceTransportTypeBluetooth:
            self = .bluetooth
        case kAudioDeviceTransportTypeBluetoothLE:
            self = .bluetoothLE
        case kAudioDeviceTransportTypeVirtual:
            self = .virtual
        default:
            self = .unknown
        }
    }
}

// MARK: - AudioDevice

struct AudioDevice: Identifiable, Equatable, Hashable, Sendable {
    /// Stable device UID from `kAudioDevicePropertyDeviceUID`.
    /// Empty string `""` for System Default.
    let uid: String

    /// Human-readable device name.
    let name: String

    /// CoreAudio numeric ID (unstable across reboots, internal use only).
    let audioDeviceID: AudioDeviceID

    /// Connection type (built-in, USB, Bluetooth, virtual).
    let transportType: AudioDeviceTransportType

    /// Whether this device is the current system default input.
    let isSystemDefault: Bool

    var id: String {
        uid.isEmpty ? "system-default" : uid
    }

    /// Issue #30: a fixed family from the name, so error reports can tell microphones apart without the name.
    var reportFamily: String {
        let lowered = name.lowercased()
        return ["airpods", "beats", "iphone", "macbook", "display"].first { lowered.contains($0) } ?? "other"
    }

    /// Convenience: true when this entry represents "System Default".
    var isSystemDefaultEntry: Bool {
        uid.isEmpty
    }
}
