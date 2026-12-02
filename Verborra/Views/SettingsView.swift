import SwiftUI

// MARK: - SettingsView (T038, V014: Sidebar style)

enum SettingsTab: String, CaseIterable {
    case general
    case recordingWindow
    case prompts
    case hotkeys
    case llm
    case vocabularies
    case personalPreferences
    case about
    case advanced

    var title: String {
        let l10n = LocalizationManager.shared
        switch self {
        case .general: return l10n.string("settings.tab.general")
        case .recordingWindow: return l10n.string("settings.tab.recordingWindow")
        case .prompts: return l10n.string("settings.tab.prompts")
        case .hotkeys: return l10n.string("settings.tab.hotkeys")
        case .llm: return l10n.string("settings.tab.llm")
        case .vocabularies: return l10n.string("settings.tab.vocabularies")
        case .personalPreferences: return l10n.string("settings.tab.personalPreferences")
        case .about: return l10n.string("settings.tab.about")
        case .advanced: return l10n.string("settings.tab.advanced")
        }
    }

    var icon: String {
        switch self {
        case .general: return "gear"
        case .recordingWindow: return "macwindow"
        case .prompts: return "text.bubble"
        case .hotkeys: return "keyboard"
        case .llm: return "brain"
        case .vocabularies: return "character.book.closed"
        case .personalPreferences: return "person.text.rectangle"
        case .about: return "info.circle"
        case .advanced: return "gearshape.2"
        }
    }
}

struct SettingsView: View {
    @Environment(AppSettings.self) private var appSettings
    @Environment(PromptsStore.self) private var promptsStore
    @Environment(VocabularyStore.self) private var vocabularyStore
    @Environment(AudioDeviceManager.self) private var audioDeviceManager: AudioDeviceManager?
    @Environment(LoginItemService.self) private var loginItemService: LoginItemService?
    @Environment(UpdateService.self) private var updateService: UpdateService?
    @State private var viewModel: SettingsViewModel?
    @State private var selectedTab: SettingsTab = .general

    var body: some View {
        Group {
            if let viewModel {
                NavigationSplitView {
                    List(SettingsTab.allCases, id: \.self, selection: $selectedTab) { tab in
                        Label(tab.title, systemImage: tab.icon)
                    }
                    .navigationSplitViewColumnWidth(min: 240, ideal: 240, max: 240)
                    .toolbar(removing: .sidebarToggle)
                } detail: {
                    switch selectedTab {
                    case .general:
                        GeneralSettingsTab(viewModel: viewModel)
                    case .recordingWindow:
                        RecordingWindowSettingsTab(viewModel: viewModel)
                    case .prompts:
                        PromptsSettingsTab(viewModel: viewModel)
                    case .hotkeys:
                        HotkeysSettingsTab(viewModel: viewModel)
                    case .llm:
                        LLMSettingsTab(viewModel: viewModel)
                    case .vocabularies:
                        VocabulariesSettingsTab(viewModel: viewModel)
                    case .personalPreferences:
                        PersonalPreferencesSettingsTab(viewModel: viewModel)
                    case .about:
                        AboutSettingsTab()
                    case .advanced:
                        AdvancedSettingsTab(viewModel: viewModel)
                    }
                }
                .navigationSplitViewStyle(.prominentDetail)
            } else {
                ProgressView()
            }
        }
        .frame(minWidth: 980, minHeight: 620)
        // A request from the floating window may name a tab, e.g. General for Accessibility access (issue #35).
        .onReceive(NotificationCenter.default.publisher(for: .openSettingsFromOverlay)) { note in
            if let raw = note.object as? String, let tab = SettingsTab(rawValue: raw) { selectedTab = tab }
        }
        .onAppear {
            let deviceManager = audioDeviceManager ?? AudioDeviceManager(
                provider: CoreAudioDeviceProvider(), settings: appSettings
            )
            viewModel = SettingsViewModel(
                settings: appSettings,
                promptsStore: promptsStore,
                vocabularyStore: vocabularyStore,
                audioDeviceManager: deviceManager,
                loginItemService: loginItemService,
                updateService: updateService
            )
        }
    }
}

// MARK: - GeneralSettingsTab (T039, V012: Permission buttons)

struct GeneralSettingsTab: View {
    @Bindable var viewModel: SettingsViewModel
    @Environment(LocalizationManager.self) private var l10n

    private let permissionManager = PermissionManager.shared

    var body: some View {
        Form {
            Section(l10n.string("settings.general.language")) {
                Picker(l10n.string("settings.general.interfaceLanguage"), selection: Binding(
                    get: { viewModel.settings.uiLanguage },
                    set: { viewModel.settings.uiLanguage = $0 }
                )) {
                    Text("English").tag(SupportedLanguage.en)
                    Text("Русский").tag(SupportedLanguage.ru)
                }
            }

            Section(l10n.string("settings.general.recording")) {
                Picker(l10n.string("settings.general.audioDevice"), selection: Binding(
                    get: { viewModel.settings.selectedAudioDeviceUID },
                    set: { viewModel.audioDeviceManager.selectDevice(uid: $0) }
                )) {
                    Text(l10n.string("settings.general.systemDefault")).tag("")
                    ForEach(viewModel.audioDevices, id: \.uid) { device in
                        Text(device.name).tag(device.uid)
                    }
                }

                Picker(l10n.string("settings.general.maxDuration"), selection: $viewModel.settings.maxRecordingDuration) {
                    ForEach(MaxRecordingDuration.allCases, id: \.self) { duration in
                        Text(duration.displayName).tag(duration)
                    }
                }
            }

            // T013 [US2] + T023 [US3]: Permission status via PermissionStatusView
            Section(l10n.string("settings.general.permissions")) {
                PermissionStatusView(permissionType: .accessibility)
                PermissionStatusView(permissionType: .microphone)
            }

            Section(l10n.string("settings.general.system")) {
                // spec 015 (US1): the toggle mirrors the real system state, not the saved intent.
                Toggle(l10n.string("settings.general.launchAtLogin"), isOn: Binding(
                    get: { viewModel.loginItemStatus == .enabled },
                    set: { viewModel.setLaunchAtLogin($0) }
                ))

                switch viewModel.loginItemStatus {
                case .requiresApproval:
                    loginItemHint(l10n.string("settings.general.launchAtLogin.needsApproval"))
                case .notFound:
                    loginItemHint(l10n.string("settings.general.launchAtLogin.notFound"))
                case .enabled, .notRegistered:
                    EmptyView()
                }

                if !viewModel.isRunningFromApplications {
                    Text(String(format: l10n.string("settings.general.launchAtLogin.notInApplications"), viewModel.appFolderPath))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let error = viewModel.loginItemError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                // Issue #3: Sparkle's daily check (ADR-0005).
                Toggle(l10n.string("settings.general.automaticUpdates"), isOn: Binding(
                    get: { viewModel.automaticUpdateChecks },
                    set: { viewModel.setAutomaticUpdateChecks($0) }
                ))
            }
        }
        .formStyle(.grouped)
        .onAppear {
            // T013: Start monitoring via PermissionManager (FR-006)
            permissionManager.startMonitoring()
            viewModel.refreshLoginItemStatus()
        }
        .onDisappear {
            permissionManager.stopMonitoring()
        }
        // T016 [US2]: Activate window on permission status change (FR-014)
        .onChange(of: permissionManager.microphoneStatus) { _, _ in
            NSApp.activate(ignoringOtherApps: true)
        }
        .onChange(of: permissionManager.accessibilityStatus) { _, _ in
            NSApp.activate(ignoringOtherApps: true)
        }
    }
    /// Caption plus "Open Login Items" for states the user has to fix in System Settings.
    private func loginItemHint(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
            Button(l10n.string("settings.general.launchAtLogin.openLoginItems")) {
                viewModel.openLoginItemsSettings()
            }
        }
    }
}

// MARK: - PromptsSettingsTab (T047, T048, T049)

struct PromptsSettingsTab: View {
    @Bindable var viewModel: SettingsViewModel
    @Environment(LocalizationManager.self) private var l10n

    var body: some View {
        HSplitView {
            promptsList
                .frame(minWidth: 160, maxWidth: 200)

            promptEditor
                .frame(minWidth: 280, maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var promptsList: some View {
        VStack(spacing: 0) {
            List(viewModel.promptsStore.prompts, selection: $viewModel.selectedPromptID) { prompt in
                HStack {
                    Text(prompt.name)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    // T047: Lock icon for system prompts
                    if prompt.isSystem {
                        Image(systemName: "lock.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    if prompt.isDefault {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                    }
                }
                .tag(prompt.id)
            }
            .onChange(of: viewModel.selectedPromptID) { _, newID in
                if let newID, let prompt = viewModel.promptsStore.prompts.first(where: { $0.id == newID }) {
                    viewModel.selectPrompt(prompt)
                }
            }

            Divider()

            HStack(spacing: 4) {
                Button {
                    viewModel.addPrompt()
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderless)

                Button {
                    if let id = viewModel.selectedPromptID {
                        viewModel.deletePrompt(id)
                    }
                } label: {
                    Image(systemName: "minus")
                }
                .buttonStyle(.borderless)
                // FR-009b: read-only prompts (currently simple-voice-to-text) cannot be deleted.
                .disabled(viewModel.selectedPromptID == nil
                    || viewModel.promptsStore.prompts.count <= 1
                    || viewModel.selectedPrompt?.isReadOnly == true)

                Spacer()

                Button(l10n.string("settings.prompts.default")) {
                    if let id = viewModel.selectedPromptID {
                        viewModel.setDefaultPrompt(id)
                    }
                }
                .buttonStyle(.borderless)
                .font(.caption)
                .disabled(viewModel.selectedPrompt?.isDefault == true)
            }
            .padding(6)
        }
    }

    @ViewBuilder
    private var promptEditor: some View {
        if viewModel.selectedPromptID != nil {
            // FR-009b: editing/saving/deletion are gated by `isReadOnly`,
            // which currently matches `simple-voice-to-text` only.
            let isReadOnly = viewModel.selectedPrompt?.isReadOnly == true
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    TextField(l10n.string("settings.prompts.name"), text: $viewModel.editingPromptName)
                        .textFieldStyle(.roundedBorder)
                        .disabled(isReadOnly)

                    // spec 015 (US10): n/30 counter; a longer name saved earlier must be shortened before saving
                    if !isReadOnly {
                        HStack(spacing: 6) {
                            if viewModel.isPromptNameTooLong {
                                Text(l10n.string("settings.prompts.nameTooLong"))
                            }
                            Spacer()
                            Text("\(viewModel.editingPromptName.count)/\(SystemPrompt.maxNameLength)")
                                .monospacedDigit()
                        }
                        .font(.caption)
                        .foregroundStyle(viewModel.isPromptNameTooLong ? Color.red : Color.secondary)
                    }
                }

                Text(l10n.string("settings.prompts.systemPrompt"))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                TextEditor(text: $viewModel.editingPromptContent)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, minHeight: 120, maxHeight: .infinity)
                    .border(Color.secondary.opacity(0.3))
                    .disabled(isReadOnly)

                // 013 (FR-002): per-prompt toggle for first-voice-turn answering.
                answerInFirstMessageRow(isReadOnly: isReadOnly)

                if !isReadOnly {
                    HStack {
                        Spacer()
                        Button(l10n.string("settings.prompts.save")) {
                            viewModel.saveCurrentPrompt()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isPromptNameTooLong)
                    }
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            Text(l10n.string("settings.prompts.selectPrompt"))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @State private var showAnswerInFirstMessageHelp = false

    @ViewBuilder
    private func answerInFirstMessageRow(isReadOnly: Bool) -> some View {
        HStack(alignment: .center, spacing: 6) {
            // The toggle is editable for ALL prompts. The read-only guard on
            // name/content (FR-009b) does not extend to this behavioural
            // preference. Read-only prompts have no Save button, so we
            // auto-persist on change here.
            Toggle(
                l10n.string("settings.prompts.answerInFirstMessage.label"),
                isOn: $viewModel.editingAnswerInFirstMessage
            )
            .toggleStyle(.checkbox)
            .onChange(of: viewModel.editingAnswerInFirstMessage) { _, _ in
                if isReadOnly {
                    viewModel.persistAnswerInFirstMessage()
                }
            }

            Button {
                showAnswerInFirstMessageHelp.toggle()
            } label: {
                Image(systemName: "questionmark.circle")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.borderless)
            .popover(isPresented: $showAnswerInFirstMessageHelp, arrowEdge: .top) {
                Text(l10n.string("settings.prompts.answerInFirstMessage.help"))
                    .font(.callout)
                    .multilineTextAlignment(.leading)
                    .padding(12)
                    .frame(maxWidth: 360, alignment: .leading)
            }

            Spacer()
        }
    }
}

// MARK: - AboutSettingsTab (T041, V015: License and links)

struct AboutSettingsTab: View {
    @Environment(LocalizationManager.self) private var l10n

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)

            Text("Verborra")
                .font(.title)
                .fontWeight(.bold)

            Text(l10n.string("settings.about.version", args: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(l10n.string("settings.about.description"))
                .font(.body)
                .foregroundStyle(.secondary)

            Divider()
                .frame(width: 200)

            Text(l10n.string("settings.about.license"))
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Link(l10n.string("settings.about.documentation"), destination: URL(string: "https://github.com/dbknv/verborra")!)
                    .font(.caption)
                Link(l10n.string("settings.about.support"), destination: URL(string: "https://github.com/dbknv/verborra/issues")!)
                    .font(.caption)
            }

            Divider()
                .frame(width: 200)

            Text("© 2024 Apeek")
                .font(.caption)
                .foregroundStyle(.tertiary)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - RecordingWindowSettingsTab (issues #5, #34, #37)

/// Everything about the floating recording window in one place: its look, and which languages and microphones its
/// menus (and keys 1 and 2) offer. The lists toggle in place, so several items can change without reopening a menu.
struct RecordingWindowSettingsTab: View {
    @Bindable var viewModel: SettingsViewModel
    @Environment(LocalizationManager.self) private var l10n

    private let log = DiagnosticLogger.logger(for: .settings)
    /// The value when the slider drag began, for the one "old → new" log line on release.
    @State private var glassOpacityAtDragStart: Double?

    var body: some View {
        Form {
            appearanceSection
            languagesSection
            devicesSection
        }
        .formStyle(.grouped)
    }

    /// Issue #34: which languages the language menu and key 2 offer. The last shown one stays on.
    private var languagesSection: some View {
        let shown = viewModel.menuLanguages
        return Section {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 8)], spacing: 8) {
                ForEach(SupportedLanguage.allCases, id: \.self) { language in
                    let isOn = shown.contains(language)
                    MenuChoiceChip(
                        title: language.localizedDisplayName(for: l10n.currentLanguage),
                        isOn: isOn,
                        isLocked: shown == [language]
                    ) {
                        viewModel.setMenuLanguage(language, shown: !isOn)
                    }
                }
            }
            .padding(.vertical, 4)
        } header: {
            sectionHeader(l10n.string("settings.recordingWindow.languages"), summary: viewModel.menuLanguagesSummary)
        } footer: {
            sectionFooter(l10n.string("settings.recordingWindow.languages.caption"))
        }
    }

    /// Issue #37: which microphones the microphone menu and key 1 offer; System default is always there.
    private var devicesSection: some View {
        let shown = viewModel.menuDevices
        return Section {
            Toggle(isOn: .constant(true)) {
                Label(l10n.string("settings.general.systemDefault"), systemImage: "mic")
            }
            .disabled(true)
            ForEach(viewModel.audioDevices, id: \.uid) { device in
                Toggle(isOn: Binding(
                    get: { shown.contains(device) },
                    set: { viewModel.setMenuDevice(uid: device.uid, shown: $0) }
                )) {
                    Label(device.name, systemImage: device.transportType.symbolName)
                }
                .disabled(shown == [device])
            }
        } header: {
            sectionHeader(l10n.string("settings.recordingWindow.devices"), summary: viewModel.menuDevicesSummary)
        } footer: {
            sectionFooter(l10n.string("settings.recordingWindow.devices.caption"))
        }
    }

    private func sectionHeader(_ title: String, summary: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(summary)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private func sectionFooter(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    /// Issue #5: the floating window's glass tint; the open window follows it at once.
    private var appearanceSection: some View {
        Section(l10n.string("settings.recordingWindow.appearance")) {
            LabeledContent(l10n.string("settings.general.glassTransparency")) {
                HStack(spacing: 8) {
                    Slider(
                        value: $viewModel.settings.overlayGlassOpacity,
                        in: 0...1
                    ) {
                        Text(l10n.string("settings.general.glassTransparency"))
                    } minimumValueLabel: {
                        Text(l10n.string("settings.general.glassTransparency.clear"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } maximumValueLabel: {
                        Text(l10n.string("settings.general.glassTransparency.opaque"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } onEditingChanged: { editing in
                        if editing {
                            glassOpacityAtDragStart = viewModel.settings.overlayGlassOpacity
                        } else if let old = glassOpacityAtDragStart {
                            glassOpacityAtDragStart = nil
                            logGlassOpacityChange(from: old)
                        }
                    }
                    .labelsHidden()

                    Button(l10n.string("settings.general.glassTransparency.reset")) {
                        let old = viewModel.settings.overlayGlassOpacity
                        viewModel.settings.overlayGlassOpacity = AppSettings.defaultOverlayGlassOpacity
                        logGlassOpacityChange(from: old)
                    }
                    .disabled(viewModel.settings.overlayGlassOpacity == AppSettings.defaultOverlayGlassOpacity)
                }
            }

            Toggle(isOn: Binding(
                get: { viewModel.settings.overlayReduceMotion },
                set: { newValue in
                    let old = viewModel.settings.overlayReduceMotion
                    viewModel.settings.overlayReduceMotion = newValue
                    log.info("Reduce motion changed", metadata: ["old": "\(old)", "new": "\(newValue)"])
                }
            )) {
                Text(l10n.string("settings.general.reduceMotion"))
                Text(l10n.string("settings.general.reduceMotion.caption"))
            }
        }
    }

    private func logGlassOpacityChange(from old: Double) {
        let new = viewModel.settings.overlayGlassOpacity
        guard old != new else { return }
        log.info("Glass transparency changed", metadata: [
            "old": String(format: "%.2f", old),
            "new": String(format: "%.2f", new)
        ])
    }
}

/// A checkable chip: tap toggles it in place. A locked chip (the last one shown) cannot be turned off.
private struct MenuChoiceChip: View {
    let title: String
    let isOn: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isOn ? Color.accentColor : Color.secondary)
                Text(title)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isOn ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(isOn ? Color.accentColor.opacity(0.35) : Color.primary.opacity(0.08), lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
