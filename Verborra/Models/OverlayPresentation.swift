import Foundation

// MARK: - OverlayNotice (issue #5)

/// An error as the floating window shows it: an orange slot with a symbol, a title, an optional hint and at
/// most one action (plan "Error map"). The full message stays in the tooltip and the accessibility label.
struct OverlayNotice: Equatable {
    enum Action: Equatable {
        case openSettings
        case openMicrophonePrivacy
        case openAccessibilityPrivacy
        case retry
        case dismiss
    }

    let symbol: String
    let title: String
    let hint: String?
    let fullMessage: String
    let action: Action?
    /// The microphone pill turns orange (E1, E2).
    let tintsMicrophone: Bool
    /// Only for `actionTitle`; tests pass their own language.
    var l10n: LocalizationManagerProtocol = LocalizationManager.shared

    var actionTitle: String? {
        switch action {
        case .openSettings: return l10n.string("recording.noMicAccess.openSettings")
        case .openMicrophonePrivacy, .openAccessibilityPrivacy: return l10n.string("recording.error.openSystemSettings")
        case .retry: return l10n.string("recording.error.retry")
        case .dismiss: return l10n.string("overlay.notice.ok")
        case nil: return nil
        }
    }

    static func == (lhs: OverlayNotice, rhs: OverlayNotice) -> Bool {
        lhs.symbol == rhs.symbol && lhs.title == rhs.title && lhs.hint == rhs.hint
            && lhs.fullMessage == rhs.fullMessage && lhs.action == rhs.action
            && lhs.tintsMicrophone == rhs.tintsMicrophone
    }

    /// The notice for `error`, or for a missing microphone permission, which wins over any state (E1).
    static func make(
        error: RecordingError?,
        microphoneGranted: Bool,
        phase: WindowPhase,
        l10n: LocalizationManagerProtocol = LocalizationManager.shared
    ) -> OverlayNotice? {
        if !microphoneGranted {
            let description = l10n.string("recording.noMicAccess.description")
            return OverlayNotice(
                symbol: "mic.slash", title: l10n.string("recording.noMicAccess.title"), hint: description,
                fullMessage: description, action: .openSettings, tintsMicrophone: true, l10n: l10n
            )
        }
        guard let error else { return nil }
        let spec = spec(for: error, l10n: l10n)
        var hint = spec.hint
        var action = spec.action
        if phase == .postProcessing {
            // E20: voice input in the chat keeps no audio, so "Recording saved" would be false.
            if error == .networkUnavailable { hint = nil }
            // A retry belongs to the pre-processing pipeline; in the chat every non-Settings action is OK.
            switch action {
            case .openSettings, .openMicrophonePrivacy, .openAccessibilityPrivacy: break
            default: action = .dismiss
            }
        }
        return OverlayNotice(
            symbol: spec.symbol, title: spec.title, hint: hint,
            fullMessage: error.errorDescription ?? spec.title, action: action,
            tintsMicrophone: error == .microphonePermissionDenied, l10n: l10n
        )
    }

    // swiftlint:disable:next cyclomatic_complexity - one case per RecordingError, the plan's error map
    private static func spec(
        for error: RecordingError,
        l10n: LocalizationManagerProtocol
    ) -> (symbol: String, title: String, hint: String?, action: Action?) {
        func text(_ key: String) -> String { l10n.string(key) }
        switch error {
        case .microphonePermissionDenied:
            return ("mic.slash", text("recording.noMicAccess.title"), text("error.micPermissionDenied"),
                    .openMicrophonePrivacy)
        case .networkUnavailable:
            return ("exclamationmark", text("overlay.notice.noConnection.title"),
                    text("overlay.notice.noConnection.hint"), .retry)
        case .apiKeyNotConfigured:
            return ("key.slash", text("overlay.notice.noApiKey.title"), text("error.apiKeyNotConfigured"), .openSettings)
        case .modelUnavailable:
            return ("exclamationmark", text("overlay.notice.modelUnavailable.title"), error.errorDescription,
                    .openSettings)
        case .transcriptionFailed(let message):
            return ("exclamationmark", text("overlay.notice.transcriptionFailed.title"), message, .retry)
        case .formattingFailed(let message):
            return ("exclamationmark", text("overlay.notice.formattingFailed.title"), message, .retry)
        case .silenceDetected, .emptyTranscription:
            return ("waveform.slash", text("overlay.notice.noSpeech.title"), nil, .retry)
        case .recordingStartFailed(let reason, let deviceName):
            return ("mic.badge.xmark", text("overlay.notice.micDidNotStart.title"),
                    "\(deviceName) (\(reason.shortDescription))", .retry)
        case .microphoneNotAvailable:
            return ("mic.slash", text("error.micNotAvailable"), nil, .retry)
        case .deviceDisconnected(let name):
            return ("cable.connector.slash", text("overlay.notice.micDisconnected.title"), name, .retry)
        case .deviceFormatChanged(let name):
            return ("mic.badge.xmark", text("overlay.notice.micFormatChanged.title"), name, .retry)
        case .deviceUnavailable:
            return ("mic.slash", text("overlay.notice.micUnavailable.title"), nil, .retry)
        case .deviceNotResponding:
            return ("mic.slash", text("error.deviceNotResponding"), nil, .retry)
        case .fileSizeLimitReached:
            // No retry: it would send the same file; Start below begins a new recording.
            return ("exclamationmark", text("overlay.notice.tooLarge.title"), text("overlay.notice.tooLarge.hint"), nil)
        case .recordingTooLong:
            return ("exclamationmark", text("error.recordingTooLong"), nil, nil)
        case .notRecording:
            return ("exclamationmark", text("error.notRecording"), nil, .retry)
        case .accessibilityNotGranted:
            return ("accessibility", text("overlay.notice.noAccessibility.title"), text("overlay.notice.copied.hint"),
                    .openAccessibilityPrivacy)
        case .pasteTargetUnavailable:
            return ("exclamationmark", text("overlay.notice.targetUnavailable.title"),
                    text("overlay.notice.copied.hint"), .dismiss)
        }
    }
}

// MARK: - OverlayStatus (issue #5)

/// The top row of the compact window. Equal across recording ticks, so views and announcements keyed on it
/// do not restart ten times a second.
enum OverlayStatus: Equatable {
    case ready
    case starting
    case recording
    case transcribing
    case formatting
    case notice(OverlayNotice)

    /// Spoken once by VoiceOver when the status changes; nil for Ready.
    var announcement: String? {
        let l10n = LocalizationManager.shared
        switch self {
        case .ready: return nil
        case .starting: return l10n.string("recording.starting")
        case .recording: return l10n.string("overlay.status.recording")
        case .transcribing: return l10n.string("recording.transcribing")
        case .formatting: return l10n.string("recording.formatting")
        case .notice(let notice): return notice.title
        }
    }

    static func resolve(state: RecordingState, microphoneGranted: Bool, phase: WindowPhase) -> OverlayStatus {
        var error: RecordingError?
        if case .error(let stateError) = state { error = stateError }
        if let notice = OverlayNotice.make(error: error, microphoneGranted: microphoneGranted, phase: phase) {
            return .notice(notice)
        }
        switch state {
        case .idle, .error: return .ready
        case .starting: return .starting
        case .recording: return .recording
        case .transcribing: return .transcribing
        case .formatting: return .formatting
        }
    }
}

// MARK: - OverlayPrimaryAction (issue #5)

/// The tinted button of the bottom row (plan "Match table").
enum OverlayPrimaryAction: Equatable {
    /// Ready or a notice: Start, disabled without an API key or while Bluetooth switches.
    case start(enabled: Bool)
    case done
    case cancelStart
    case cancelProcessing
    /// Chat: voice input into the field; disabled while a reply streams.
    case continueRecording(enabled: Bool)
    case doneInput
    /// Chat: voice input is being transcribed.
    case busy

    static func resolve(
        phase: WindowPhase,
        state: RecordingState,
        input: InputRecordingState,
        hasApiKey: Bool,
        isBluetoothSwitching: Bool,
        isAssistantStreaming: Bool
    ) -> OverlayPrimaryAction {
        if phase == .postProcessing {
            switch input {
            case .idle: return .continueRecording(enabled: !isAssistantStreaming)
            case .recording: return .doneInput
            case .processing: return .busy
            }
        }
        switch state {
        case .idle, .error: return .start(enabled: hasApiKey && !isBluetoothSwitching)
        case .starting: return .cancelStart
        case .recording: return .done
        case .transcribing, .formatting: return .cancelProcessing
        }
    }
}
