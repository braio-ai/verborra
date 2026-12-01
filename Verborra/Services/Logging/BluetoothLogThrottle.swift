import Foundation

// MARK: - BluetoothLogThrottle (T065)

/// Throttling of Bluetooth events: 100 ms per device.
/// Each device is throttled independently.
final class BluetoothLogThrottle: @unchecked Sendable {
    static let shared = BluetoothLogThrottle()

    private var lastEventTimes: [String: DispatchTime] = [:]
    private let lock = NSLock()
    private let intervalNanos: UInt64 = 100_000_000 // 100 ms

    private init() {}

    /// Checks whether an event for the device may be logged.
    /// Returns `true` if >= 100 ms passed since the last event for this deviceID.
    func shouldLog(deviceID: String) -> Bool {
        let now = DispatchTime.now()
        lock.lock()
        defer { lock.unlock() }

        if let last = lastEventTimes[deviceID] {
            let elapsed = now.uptimeNanoseconds - last.uptimeNanoseconds
            guard elapsed >= intervalNanos else { return false }
        }
        lastEventTimes[deviceID] = now
        return true
    }

    /// Resets the state (for testing).
    func reset() {
        lock.lock()
        lastEventTimes.removeAll()
        lock.unlock()
    }
}
