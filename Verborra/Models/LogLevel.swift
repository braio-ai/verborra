import Foundation

// MARK: - LogLevel

/// The app's logging mode (FR-001).
/// OFF: disabled, ERROR: errors only, INFO: errors + key events, DEBUG: everything.
enum LogLevel: Int, Codable, CaseIterable, Comparable, Sendable {
    case off = 0
    case error = 1
    case info = 2
    case debug = 3

    static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// Checks whether a message of this level should be written at the current active level.
    /// For example, `.error.shouldLog(at: .info)` → true (ERROR is written at INFO).
    func shouldLog(at activeLevel: LogLevel) -> Bool {
        guard activeLevel != .off else { return false }
        return self <= activeLevel
    }

    var displayName: String {
        switch self {
        case .off: "OFF"
        case .error: "ERROR"
        case .info: "INFO"
        case .debug: "DEBUG"
        }
    }
}
