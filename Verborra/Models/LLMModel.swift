import Foundation

// MARK: - LLMModel (T010, spec 015 T011)

/// Text models. The case order is the order in the settings list (FR-030).
enum LLMModel: String, Codable, CaseIterable {
    case gpt52 = "gpt-5.2"
    case gpt54Mini = "gpt-5.4-mini"
    case gpt54 = "gpt-5.4"
    case gpt55 = "gpt-5.5"
    case gpt56Terra = "gpt-5.6-terra"
    case gpt56Sol = "gpt-5.6-sol"
    case gpt6Luna = "gpt-6-luna"
    case gpt6Sol = "gpt-6-sol"
    case gpt61Sol = "gpt-6.1-sol"
    case gpt6Astra = "gpt-6-astra"

    var displayName: String {
        switch self {
        case .gpt52: return "GPT-5.2"
        case .gpt54Mini: return "GPT-5.4 Mini"
        case .gpt54: return "GPT-5.4"
        case .gpt55: return "GPT-5.5"
        case .gpt56Terra: return "GPT-5.6 Terra"
        case .gpt56Sol: return "GPT-5.6 Sol"
        case .gpt6Luna: return "GPT-6 Luna"
        case .gpt6Sol: return "GPT-6 Sol"
        case .gpt61Sol: return "GPT-6.1 Sol"
        case .gpt6Astra: return "GPT-6 Astra"
        }
    }

    var infoDescription: String {
        LocalizationManager.shared.string("model.llm.\(caseName).info")
    }

    static var `default`: LLMModel { .gpt6Luna }

    /// The old default value: users without an explicit choice stored it
    /// implicitly; the migration (spec 015, US7) moves them to the new default value.
    static let legacyDefaultRawValue = "gpt-5.1"

    /// `true` if the model accepts an arbitrary `temperature` in Chat Completions.
    /// The values are set per model (FR-035, research R21) and
    /// confirmed by the live check of quickstart 5.2. If `false`, callers
    /// (`FormattingService`, `StreamingFormattingService.buildRequest`) do NOT send
    /// the `temperature` key at all: otherwise OpenAI answers 400 `unsupported_value`.
    var supportsTemperature: Bool {
        switch self {
        case .gpt52: return true
        case .gpt54Mini: return false
        case .gpt54: return true
        case .gpt55: return true
        case .gpt56Terra: return false
        case .gpt56Sol: return false
        case .gpt6Luna: return false
        case .gpt6Sol: return false
        case .gpt61Sol: return false
        case .gpt6Astra: return false
        }
    }

    /// The lowest supported `reasoning_effort` (research R20); `nil` means the key is not sent.
    /// The values are set per model and confirmed by quickstart 5.2.
    var reasoningEffort: ReasoningEffort? {
        switch self {
        case .gpt52: return nil
        case .gpt54Mini: return nil
        case .gpt54: return nil
        case .gpt55: return nil
        case .gpt56Terra: return ReasoningEffort.none
        case .gpt56Sol: return ReasoningEffort.none
        case .gpt6Luna: return ReasoningEffort.none
        case .gpt6Sol: return ReasoningEffort.none
        case .gpt61Sol: return .low
        case .gpt6Astra: return .low
        }
    }

    /// The case name for localization keys (`model.llm.<caseName>.info`).
    private var caseName: String { String(describing: self) }
}

// MARK: - ReasoningEffort (spec 015, T012)

enum ReasoningEffort: String {
    case none
    case low
}
