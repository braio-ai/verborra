import Foundation

// MARK: - WindowPhase

enum WindowPhase: Equatable {
    case preProcessing
    case postProcessing
}

// MARK: - DictationMode (issue #4)

/// Which window a shortcut opened: the full window with the chat, or the compact pill that pastes.
enum DictationMode: String {
    case full
    case compact
}
