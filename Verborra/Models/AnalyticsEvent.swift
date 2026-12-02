import Foundation

// MARK: - AnalyticsEvent (issue #31, ADR-0008, rule logging/analytics)

/// The fixed list of anonymous usage events. Values are enums, booleans, buckets or fixed names:
/// never speech, text, prompt names, paths or device names. `docs/usage-statistics.md` lists the same table.
enum AnalyticsEvent: Equatable, Sendable {
    enum Origin: String, Sendable { case hotkey, retry, restart }
    enum Action: String, Sendable { case paste, copy }
    enum Format: String, Sendable { case plain, markdown }
    enum Outcome: String, Sendable { case pasted, copied }
    enum Feature: String, Sendable {
        case chatMessage = "chat_message"
        case whatsNew = "whats_new"
        case promptChanged = "prompt_changed"
        case languageChanged = "language_changed"
        case microphoneChanged = "microphone_changed"
    }

    struct Dictation: Equatable, Sendable {
        var mode: DictationMode
        var sttModel: String
        var llmModel: String
        /// `promptKind(_:)`: a built-in prompt's id or `custom`.
        var prompt: String
        var voiceLanguage: String
        var textLanguage: String
        var recordingSeconds: Double
        var processingSeconds: Double
    }

    case appLaunched(onboardingCompleted: Bool, launchAtLogin: Bool, uiLanguage: String)
    case updateInstalled(fromVersion: String)
    case onboardingStepViewed(OnboardingStep)
    case onboardingCompleted(apiKeySaved: Bool, microphoneGranted: Bool, accessibilityGranted: Bool,
                             launchAtLogin: Bool, errorReports: Bool)
    case dictationStarted(mode: DictationMode, origin: Origin)
    case dictationCompleted(Dictation)
    case dictationCancelled(mode: DictationMode, stage: String)
    case errorShown(mode: DictationMode, stage: String, error: String)
    case resultDelivered(mode: DictationMode, action: Action, format: Format, outcome: Outcome)
    case featureUsed(Feature)
    case settingChanged(setting: String)

    /// Event name → the only property keys it may carry. `AnalyticsService.scrub` enforces it before sending.
    static let allowedProperties: [String: Set<String>] = [
        "app_launched": ["onboarding_completed", "launch_at_login", "ui_language"],
        "update_installed": ["from_version"],
        "onboarding_step_viewed": ["step"],
        "onboarding_completed": ["api_key_saved", "microphone_granted", "accessibility_granted",
                                 "launch_at_login", "error_reports"],
        "dictation_started": ["mode", "origin"],
        "dictation_completed": ["mode", "stt_model", "llm_model", "prompt", "voice_language", "text_language",
                                "duration_bucket", "processing_bucket"],
        "dictation_cancelled": ["mode", "stage"],
        "error_shown": ["mode", "stage", "error"],
        "result_delivered": ["mode", "action", "format", "outcome"],
        "feature_used": ["feature"],
        "setting_changed": ["setting"]
    ]

    /// Every String value must match: short, no spaces, no slashes, so free text cannot ride along.
    static let valuePattern = "^[A-Za-z0-9._+-]{1,64}$"

    var name: String {
        switch self {
        case .appLaunched: "app_launched"
        case .updateInstalled: "update_installed"
        case .onboardingStepViewed: "onboarding_step_viewed"
        case .onboardingCompleted: "onboarding_completed"
        case .dictationStarted: "dictation_started"
        case .dictationCompleted: "dictation_completed"
        case .dictationCancelled: "dictation_cancelled"
        case .errorShown: "error_shown"
        case .resultDelivered: "result_delivered"
        case .featureUsed: "feature_used"
        case .settingChanged: "setting_changed"
        }
    }

    var properties: [String: String] {
        switch self {
        case let .appLaunched(onboardingCompleted, launchAtLogin, uiLanguage):
            ["onboarding_completed": String(onboardingCompleted), "launch_at_login": String(launchAtLogin),
             "ui_language": uiLanguage]
        case .updateInstalled(let fromVersion):
            ["from_version": fromVersion]
        case .onboardingStepViewed(let step):
            ["step": String(describing: step)]
        case let .onboardingCompleted(apiKeySaved, microphoneGranted, accessibilityGranted, launchAtLogin, errorReports):
            ["api_key_saved": String(apiKeySaved), "microphone_granted": String(microphoneGranted),
             "accessibility_granted": String(accessibilityGranted), "launch_at_login": String(launchAtLogin),
             "error_reports": String(errorReports)]
        case let .dictationStarted(mode, origin):
            ["mode": mode.rawValue, "origin": origin.rawValue]
        case .dictationCompleted(let dictation):
            ["mode": dictation.mode.rawValue, "stt_model": dictation.sttModel, "llm_model": dictation.llmModel,
             "prompt": dictation.prompt, "voice_language": dictation.voiceLanguage,
             "text_language": dictation.textLanguage,
             "duration_bucket": Self.durationBucket(dictation.recordingSeconds),
             "processing_bucket": Self.processingBucket(dictation.processingSeconds)]
        case let .dictationCancelled(mode, stage):
            ["mode": mode.rawValue, "stage": stage]
        case let .errorShown(mode, stage, error):
            ["mode": mode.rawValue, "stage": stage, "error": error]
        case let .resultDelivered(mode, action, format, outcome):
            ["mode": mode.rawValue, "action": action.rawValue, "format": format.rawValue, "outcome": outcome.rawValue]
        case .featureUsed(let feature):
            ["feature": feature.rawValue]
        case .settingChanged(let setting):
            ["setting": setting]
        }
    }

    static func durationBucket(_ seconds: Double) -> String {
        switch seconds {
        case ..<5: "lt5s"
        case ..<15: "5-15s"
        case ..<30: "15-30s"
        case ..<60: "30-60s"
        case ..<180: "1-3m"
        default: "gt3m"
        }
    }

    static func processingBucket(_ seconds: Double) -> String {
        switch seconds {
        case ..<1: "lt1s"
        case ..<2: "1-2s"
        case ..<5: "2-5s"
        case ..<10: "5-10s"
        default: "gt10s"
        }
    }

    /// A built-in prompt's fixed id, else `custom`: a user's prompt name or text is never sent.
    static func promptKind(_ prompt: SystemPrompt) -> String {
        guard prompt.isSystem, let systemId = prompt.systemId else { return "custom" }
        return systemId
    }

    /// The previous version when the app was updated since the last launch; nil on a fresh install.
    static func updateInstalled(previous: String?, current: String) -> AnalyticsEvent? {
        guard let previous, previous != current else { return nil }
        return .updateInstalled(fromVersion: previous)
    }
}
