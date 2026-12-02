import AppKit
import AVFoundation
import Foundation

// MARK: - SettingsViewModel (T036, T050)

@MainActor
@Observable
final class SettingsViewModel {
    var settings: AppSettings
    var promptsStore: PromptsStore
    var vocabularyStore: VocabularyStore
    var apiKeyInput: String = ""
    var isApiKeySaved = false
    var isValidating = false
    var validationResult: Bool?

    // T015 [US2]: Use PermissionManager instead of local state (FR-015)
    var isAccessibilityGranted: Bool {
        PermissionManager.shared.accessibilityStatus == .granted
    }
    var isMicrophoneGranted: Bool {
        PermissionManager.shared.microphoneStatus == .granted
    }

    // Prompt editing
    var selectedPromptID: UUID?
    /// Clamped to 30 characters while typing or pasting (spec 015, US10, research R32). Names loaded
    /// from the store bypass the clamp, so a longer name saved before the limit is shown as is.
    var editingPromptName: String = "" {
        didSet {
            guard !isLoadingPromptName else { return }
            let clamped = PromptNameRule.clamp(new: editingPromptName, old: oldValue)
            if clamped != editingPromptName { editingPromptName = clamped }
        }
    }
    @ObservationIgnored private var isLoadingPromptName = false
    /// The name is over the limit (only possible for prompts saved before it existed); Save is blocked.
    var isPromptNameTooLong: Bool { editingPromptName.count > SystemPrompt.maxNameLength }
    var editingPromptContent: String = ""
    /// 013: Toggle state for the active prompt's `answerQuestionsInFirstMessage`.
    /// Mirrors the persisted value while the user is editing; saved via `saveCurrentPrompt()`.
    var editingAnswerInFirstMessage: Bool = false

    private let apiKeyValidationService: APIKeyValidationServiceProtocol
    let audioCaptureService: AudioCaptureServiceProtocol
    let audioDeviceManager: AudioDeviceManager
    let loginItemService: LoginItemServiceProtocol
    /// Issue #3: nil when Sparkle is not available (previews, tests).
    private let updateService: UpdateServiceProtocol?
    private let log = DiagnosticLogger.logger(for: .settings)

    /// Non-System-Default devices for the settings picker.
    var audioDevices: [AudioDevice] {
        audioDeviceManager.devices.filter { !$0.isSystemDefaultEntry }
    }

    var selectedPrompt: SystemPrompt? {
        guard let id = selectedPromptID else { return nil }
        return promptsStore.prompts.first(where: { $0.id == id })
    }

    init(
        settings: AppSettings,
        promptsStore: PromptsStore,
        vocabularyStore: VocabularyStore,
        audioDeviceManager: AudioDeviceManager,
        apiKeyValidationService: APIKeyValidationServiceProtocol = APIKeyValidationService(),
        audioCaptureService: AudioCaptureServiceProtocol? = nil,
        loginItemService: LoginItemServiceProtocol? = nil,
        updateService: UpdateServiceProtocol? = nil
    ) {
        self.settings = settings
        self.promptsStore = promptsStore
        self.vocabularyStore = vocabularyStore
        self.audioDeviceManager = audioDeviceManager
        self.apiKeyValidationService = apiKeyValidationService
        self.audioCaptureService = audioCaptureService ?? AudioCaptureService()
        self.loginItemService = loginItemService ?? LoginItemService(intentStore: settings)
        self.updateService = updateService
        self.apiKeyInput = settings.apiKey

        if let first = promptsStore.prompts.first {
            selectPrompt(first)
        }

        // Refresh editing fields when UI language changes (system prompts update)
        NotificationCenter.default.addObserver(
            forName: .uiLanguageDidChange, object: nil, queue: .main
        ) { [weak self] _ in
            // Defer to ensure PromptsStore has already processed the same notification
            DispatchQueue.main.async {
                self?.refreshSelectedPrompt()
            }
        }
    }

    /// Re-read selected prompt from store (e.g. after language change updates system prompts)
    private func refreshSelectedPrompt() {
        guard let id = selectedPromptID,
              let prompt = promptsStore.prompts.first(where: { $0.id == id }) else { return }
        loadPromptName(prompt.name)
        editingPromptContent = prompt.content
        editingAnswerInFirstMessage = prompt.answerQuestionsInFirstMessage
    }

    // MARK: - API Key

    func saveApiKey() {
        settings.apiKey = apiKeyInput
        isApiKeySaved = true
        validationResult = nil

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            isApiKeySaved = false
        }
    }

    func validateAndSaveApiKey() {
        isValidating = true
        validationResult = nil

        Task { @MainActor in
            do {
                let isValid = try await apiKeyValidationService.validate(apiKey: apiKeyInput)
                validationResult = isValid
                if isValid {
                    settings.apiKey = apiKeyInput
                    isApiKeySaved = true
                    try? await Task.sleep(for: .seconds(2))
                    isApiKeySaved = false
                }
            } catch {
                validationResult = false
            }
            isValidating = false
        }
    }

    func validateApiKey() -> Bool {
        apiKeyInput.hasPrefix("sk-") && apiKeyInput.count > 20
    }

    // MARK: - Prompts (T050)

    private func loadPromptName(_ name: String) {
        isLoadingPromptName = true
        editingPromptName = name
        isLoadingPromptName = false
    }

    func selectPrompt(_ prompt: SystemPrompt) {
        selectedPromptID = prompt.id
        loadPromptName(prompt.name)
        editingPromptContent = prompt.content
        editingAnswerInFirstMessage = prompt.answerQuestionsInFirstMessage
    }

    func addPrompt() {
        let prompt = SystemPrompt(
            name: LocalizationManager.shared.string("settings.prompts.newPrompt"),
            content: ""
        )
        promptsStore.addPrompt(prompt)
        selectPrompt(prompt)
    }

    func saveCurrentPrompt() {
        guard let id = selectedPromptID,
              var prompt = promptsStore.prompts.first(where: { $0.id == id }) else { return }
        // FR-009b: read-only prompts (currently only simple-voice-to-text) cannot have
        // their name/content edited. The answer-toggle is still user-settable on
        // them — handled via `persistAnswerInFirstMessage()` (auto-saved on change
        // from the UI, since the read-only branch hides the Save button).
        guard !prompt.isReadOnly else { return }
        guard !isPromptNameTooLong else { return }  // FR-060

        prompt.name = editingPromptName
        prompt.content = editingPromptContent
        prompt.answerQuestionsInFirstMessage = editingAnswerInFirstMessage
        promptsStore.updatePrompt(prompt)
    }

    /// Persists the current value of `editingAnswerInFirstMessage` to the
    /// selected prompt, bypassing the read-only guard. Called from the
    /// settings UI on toggle change so that built-in prompts (which have no
    /// Save button) still pick up the change. No-op if the value is unchanged.
    func persistAnswerInFirstMessage() {
        guard let id = selectedPromptID else { return }
        promptsStore.setAnswerInFirstMessage(promptID: id, value: editingAnswerInFirstMessage)
    }

    func deletePrompt(_ id: UUID) {
        // FR-009b: read-only prompts cannot be deleted by user.
        if let prompt = promptsStore.prompts.first(where: { $0.id == id }), prompt.isReadOnly {
            return
        }
        promptsStore.deletePrompt(id)
        if selectedPromptID == id {
            if let first = promptsStore.prompts.first {
                selectPrompt(first)
            }
        }
    }

    func setDefaultPrompt(_ id: UUID) {
        promptsStore.setDefault(id)
    }

    // MARK: - Onboarding (Debug)

    func resetOnboarding() {
        UserDefaults.standard.set(false, forKey: "onboardingCompleted")
    }

    // MARK: - System

    // spec 015 (US1): launch at login goes through LoginItemService; the toggle shows the real system state.
    var loginItemStatus: LoginItemStatus { loginItemService.status }
    var loginItemError: String? { loginItemService.lastError }
    var isRunningFromApplications: Bool { loginItemService.isRunningFromApplications }
    var appFolderPath: String { loginItemService.appFolderPath }

    func setLaunchAtLogin(_ enabled: Bool) {
        loginItemService.setEnabled(enabled)
    }

    func openLoginItemsSettings() {
        loginItemService.openSystemSettings()
    }

    func refreshLoginItemStatus() {
        loginItemService.refresh()
    }

    // MARK: - Recording window languages (issue #34)

    /// What the recording window's language menu lists when it opens.
    var menuLanguages: [SupportedLanguage] {
        OverlayMenuFilter.languages(hidden: settings.hiddenMenuLanguages, selected: settings.globalTextLanguage)
    }

    /// Shows or hides `language` in the recording window. The last shown language stays; hiding the default response
    /// language moves it to the first language still shown.
    func setMenuLanguage(_ language: SupportedLanguage, shown: Bool) {
        let old = settings.hiddenMenuLanguages
        var new = old
        if shown { new.remove(language.rawValue) } else { new.insert(language.rawValue) }
        guard new != old else { return }
        // The raw set, not `menuLanguages`: that list keeps the default, which may be the language being hidden.
        let firstShown = SupportedLanguage.allCases.first { !new.contains($0.rawValue) }
        guard let firstShown else { return }

        settings.hiddenMenuLanguages = new
        var metadata = ["old": old.sorted().joined(separator: ","), "new": new.sorted().joined(separator: ",")]
        if new.contains(settings.globalTextLanguage.rawValue) {
            settings.globalTextLanguage = firstShown
            metadata["responseLanguage"] = firstShown.rawValue
        }
        log.info("Recording window languages changed", metadata: metadata)
    }

    /// The Settings row: "All languages", one or two names, or "3 of 10".
    var menuLanguagesSummary: String {
        let l10n = LocalizationManager.shared
        let shown = menuLanguages
        let total = SupportedLanguage.allCases.count
        if shown.count == total { return l10n.string("settings.general.menuLanguages.all") }
        if shown.count <= 2 {
            return shown.map { $0.localizedDisplayName(for: l10n.currentLanguage) }.joined(separator: ", ")
        }
        return l10n.string("settings.general.menuItems.count", args: shown.count, total)
    }

    // MARK: - Recording window devices (issue #37)

    /// The connected devices the recording window's microphone menu lists, without System Default.
    var menuDevices: [AudioDevice] {
        OverlayMenuFilter.devices(
            audioDevices, hidden: settings.hiddenMenuDeviceUIDs, selectedUID: settings.selectedAudioDeviceUID
        )
    }

    /// Shows or hides one device in the recording window; UIDs of unplugged devices stay stored. System Default and
    /// the last shown connected device stay; hiding the Settings microphone moves it to System Default.
    func setMenuDevice(uid: String, shown: Bool) {
        guard !uid.isEmpty else { return }
        let old = settings.hiddenMenuDeviceUIDs
        var new = old
        if shown { new.remove(uid) } else { new.insert(uid) }
        guard new != old else { return }
        guard audioDevices.contains(where: { !new.contains($0.uid) }) else { return }

        settings.hiddenMenuDeviceUIDs = new
        if !shown, settings.selectedAudioDeviceUID == uid {
            audioDeviceManager.resetStoredDeviceToSystemDefault()
        }
        // Names only: the log carries no device UID (#37).
        let names = { (hidden: Set<String>) in
            self.audioDevices.filter { hidden.contains($0.uid) }.map(\.name).joined(separator: ",")
        }
        log.info("Recording window devices changed", metadata: ["old": names(old), "new": names(new)])
    }

    /// The Settings row: "All devices", one or two names, or "3 of 4".
    var menuDevicesSummary: String {
        let l10n = LocalizationManager.shared
        let shown = menuDevices
        let total = audioDevices.count
        if shown.count == total { return l10n.string("settings.general.menuDevices.all") }
        if (1...2).contains(shown.count) { return shown.map(\.name).joined(separator: ", ") }
        return l10n.string("settings.general.menuItems.count", args: shown.count, total)
    }

    // MARK: - Updates (issue #3)

    var automaticUpdateChecks: Bool { updateService?.automaticallyChecksForUpdates ?? false }

    func setAutomaticUpdateChecks(_ enabled: Bool) {
        guard let updateService else { return }
        let old = updateService.automaticallyChecksForUpdates
        updateService.automaticallyChecksForUpdates = enabled
        log.info("Automatic update checks changed", metadata: ["old": String(old), "new": String(enabled)])
    }
}
