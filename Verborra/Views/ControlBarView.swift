import SwiftUI

// MARK: - ControlBarView

/// The bottom row (boards 2.2 and 3.2): microphone, language and prompt pills (or Copy and Paste in the chat),
/// the primary action and Close. No hotkey badges: hover or keyboard focus shows the shortcut in a tooltip,
/// and every accessibility label ends with the spoken shortcut (issue #5).
struct ControlBarView: View {
    @Bindable var viewModel: RecordingViewModel
    let hasAccessibility: Bool

    @Environment(\.overlayMotion) private var motion
    @Environment(\.colorScheme) private var colorScheme
    private let l10n = LocalizationManager.shared
    private let permissionManager = PermissionManager.shared

    private var windowPhase: WindowPhase { viewModel.windowPhase }
    private var recordingState: RecordingState { viewModel.state }

    private var isProcessing: Bool {
        switch recordingState {
        case .transcribing, .formatting: return true
        default: return false
        }
    }

    private var isStarting: Bool {
        if case .starting = recordingState { return true }
        return false
    }

    var body: some View {
        HStack(spacing: 4) {
            switch windowPhase {
            case .preProcessing:
                microphonePill.overlayEntrance(0)
                languagePill.overlayEntrance(1)
                promptPill.overlayEntrance(2)
            case .postProcessing:
                copyButton.overlayEntrance(0)
                pasteButton.overlayEntrance(1)
            }

            Spacer(minLength: 4)

            primaryButton.overlayEntrance(3)
            closeButton.overlayEntrance(4)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Shortcut text

    /// The global shortcut as symbols separated by spaces, including 🌐︎ (e.g. "⌥ ␣", "🌐︎ ⌘ R") — FR-028.
    private var formattedShortcutLabel: String {
        ShortcutFormatter.string(GlobalShortcutStore.shared.current)
    }

    private var globalKeycaps: [String] {
        ShortcutFormatter.keycaps(GlobalShortcutStore.shared.current)
    }

    private var spokenGlobalShortcut: String {
        ShortcutFormatter.spoken(GlobalShortcutStore.shared.current)
    }

    private var spokenOption: String { l10n.string("shortcut.spoken.option") }

    /// "Name (spoken shortcut)" for VoiceOver.
    private func labelWithShortcut(_ name: String, _ spoken: String?) -> String {
        guard let spoken else { return name }
        return l10n.string("overlay.a11y.withShortcut", args: name, spoken)
    }

    // MARK: - Pills (before processing)

    private var microphoneTitle: String {
        viewModel.audioDeviceManager.selectedDevice?.name ?? l10n.string("settings.general.systemDefault")
    }

    private var microphoneSymbol: String {
        viewModel.audioDeviceManager.selectedDevice?.transportType.symbolName ?? "mic"
    }

    private var microphoneWarns: Bool {
        OverlayNotice.make(
            error: { if case .error(let error) = recordingState { return error }; return nil }(),
            microphoneGranted: permissionManager.microphoneStatus == .granted,
            phase: windowPhase
        )?.tintsMicrophone ?? false
    }

    private var microphonePill: some View {
        let manager = viewModel.audioDeviceManager
        let isSwitching = manager.isBluetoothSwitching
        let name = isSwitching ? l10n.string("controlbar.switching") : microphoneTitle
        return Menu {
            microphoneMenu
        } label: {
            HStack(spacing: 4) {
                ZStack {
                    if isSwitching {
                        ProgressView().controlSize(.mini)
                    } else {
                        Image(systemName: microphoneSymbol)
                            .font(.system(size: 11.5))
                            .id(microphoneSymbol)
                            .transition(BlurSwapTransition.value(motion))
                    }
                }
                .frame(width: 14, height: 14)
                chevron
            }
            .padding(.horizontal, 8)
            .frame(height: 28)
        }
        .menuStyle(.button)
        .buttonStyle(OverlayMenuPillStyle())
        .menuIndicator(.hidden)
        .fixedSize()
        .overlayPill(warns: microphoneWarns, dimsWhenDisabled: false)
        .disabled(isProcessing || isStarting || isSwitching)
        .overlayJelly(trigger: manager.selectedDevice?.uid, motion: motion)
        .overlayTooltip(isSwitching ? name : l10n.string("overlay.control.microphone"), keycaps: ["1"], alignment: .leading)
        .accessibilityLabel(labelWithShortcut(
            l10n.string("overlay.a11y.value", args: l10n.string("overlay.control.microphone"), name), "1"
        ))
        .id(manager.deviceListVersion) // FR-010: close on hot-plug
    }

    @ViewBuilder
    private var microphoneMenu: some View {
        let manager = viewModel.audioDeviceManager
        let realDevices = manager.devices.filter { !$0.isSystemDefaultEntry }
        Section(l10n.string("controlbar.menu.inputDevice")) {
            // System Default first
            if let systemDefault = manager.devices.first(where: { $0.isSystemDefaultEntry }) {
                Button {
                    viewModel.switchAudioDevice(to: systemDefault.uid)
                } label: {
                    HStack {
                        Text(systemDefault.name)
                        if manager.selectedDevice?.isSystemDefaultEntry == true {
                            Image(systemName: "checkmark")
                        }
                    }
                }

                // No trailing separator when System Default is the only entry
                if !realDevices.isEmpty {
                    Divider()
                }
            }

            // Real devices (alphabetical)
            ForEach(realDevices) { device in
                Button {
                    viewModel.switchAudioDevice(to: device.uid)
                } label: {
                    HStack {
                        Text(device.name)
                        if device.uid == manager.selectedDevice?.uid {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        }
    }

    private var languageName: String {
        viewModel.selectedTextLanguage.localizedDisplayName(for: l10n.currentLanguage)
    }

    private var languagePill: some View {
        let code = viewModel.selectedTextLanguage.apiCode.uppercased()
        return Menu {
            Section(l10n.string("controlbar.menu.outputLanguage")) {
                ForEach(SupportedLanguage.allCases, id: \.self) { language in
                    Button {
                        viewModel.changeTextLanguage(language)
                    } label: {
                        HStack {
                            Text(language.localizedDisplayName(for: l10n.currentLanguage))
                            if language == viewModel.selectedTextLanguage {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                ZStack {
                    Text(code)
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(0.36)
                        .id(code)
                        .transition(BlurSwapTransition.value(motion))
                }
                chevron
            }
            .padding(.leading, 10)
            .padding(.trailing, 8)
            .frame(height: 28)
        }
        .menuStyle(.button)
        .buttonStyle(OverlayMenuPillStyle())
        .menuIndicator(.hidden)
        .fixedSize()
        .overlayPill(dimsWhenDisabled: false)
        .disabled(isProcessing || isStarting)
        .overlayJelly(trigger: code, motion: motion)
        .overlayTooltip(l10n.string("overlay.control.language"), keycaps: ["2"])
        .accessibilityLabel(labelWithShortcut(
            l10n.string("overlay.a11y.value", args: l10n.string("overlay.control.language"), languageName), "2"
        ))
    }

    private var promptPill: some View {
        let prompt = viewModel.selectedPrompt
        let palette = OverlayPalette(colorScheme)
        return Menu {
            Section(l10n.string("controlbar.menu.prompt")) {
                ForEach(viewModel.promptsStore.prompts) { item in
                    Button {
                        viewModel.changePrompt(item, source: .menu)
                    } label: {
                        HStack {
                            Text(item.name)
                            if item.id == prompt.id {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 5) {
                ZStack(alignment: .leading) {
                    HStack(spacing: 5) {
                        // Speech To Text gets a plain icon; every other prompt rewrites, shown by violet sparkles.
                        if prompt.isReadOnly {
                            Image(systemName: "text.alignleft")
                                .font(.system(size: 9.5, weight: .semibold))
                                .frame(width: 13, height: 13)
                        } else {
                            Image(systemName: "sparkles")
                                .font(.system(size: 10))
                                .frame(width: 13, height: 13)
                                .foregroundStyle(palette.aiTint)
                        }
                        Text(PromptNameRule.display(prompt.name))
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .id(prompt.id)
                    .transition(BlurSwapTransition.value(motion))
                }
                chevron
            }
            .padding(.leading, 9)
            .padding(.trailing, 8)
            .frame(height: 28)
        }
        .menuStyle(.button)
        .buttonStyle(OverlayMenuPillStyle())
        .menuIndicator(.hidden)
        .overlayPill(dimsWhenDisabled: false)
        .disabled(isProcessing || isStarting)
        .overlayJelly(trigger: prompt.id, motion: motion)
        .overlayTooltip(l10n.string("overlay.control.prompt"), keycaps: ["3"])
        .accessibilityLabel(labelWithShortcut(
            l10n.string("overlay.a11y.value", args: l10n.string("overlay.control.prompt"), prompt.name), "3"
        ))
        .layoutPriority(-1)
    }

    private var chevron: some View {
        Image(systemName: "chevron.down")
            .font(.system(size: 6, weight: .heavy))
            .frame(width: 8, height: 8)
            .opacity(0.55)
    }

    // MARK: - Copy and Paste (chat)

    private var isInputRecording: Bool { viewModel.inputRecordingState != .idle }

    private var copyButton: some View {
        Button {
            viewModel.copyMarkdown()
        } label: {
            textPillLabel(symbol: "square.on.square", title: l10n.string("overlay.control.copy"))
        }
        .buttonStyle(OverlayPillButtonStyle(kind: .neutral))
        .disabled(isInputRecording)
        .overlayTooltip(l10n.string("overlay.tip.copy"), keycaps: ["⌥", "C"], alignment: .leading)
        .accessibilityLabel(labelWithShortcut(l10n.string("overlay.tip.copy"), spokenOption + " C"))
    }

    private var pasteButton: some View {
        Button {
            viewModel.pasteMarkdown()
        } label: {
            textPillLabel(symbol: "clipboard", title: l10n.string("overlay.control.paste"))
        }
        .buttonStyle(OverlayPillButtonStyle(kind: .neutral))
        .disabled(isInputRecording || !hasAccessibility)
        // The tooltip names why Paste is off: the app pastes only with Accessibility access.
        .overlayTooltip(
            l10n.string(hasAccessibility ? "overlay.tip.paste" : "overlay.tip.pasteNoAccess"), keycaps: ["⌥", "V"]
        )
        .accessibilityLabel(labelWithShortcut(l10n.string("overlay.tip.paste"), spokenOption + " V"))
    }

    private func textPillLabel(symbol: String, title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 10.5)).frame(width: 13, height: 13)
            Text(title).font(.system(size: 12, weight: .medium))
        }
        .lineLimit(1)
        .fixedSize()
        .padding(.leading, 9)
        .padding(.trailing, 11)
        .frame(height: 28)
    }

    // MARK: - Primary action

    private var status: OverlayStatus {
        OverlayStatus.resolve(
            state: recordingState,
            microphoneGranted: permissionManager.microphoneStatus == .granted,
            phase: windowPhase
        )
    }

    private var primaryAction: OverlayPrimaryAction {
        OverlayPrimaryAction.resolve(
            phase: windowPhase,
            state: recordingState,
            input: viewModel.inputRecordingState,
            hasApiKey: viewModel.settings.hasApiKey,
            isBluetoothSwitching: viewModel.audioDeviceManager.isBluetoothSwitching,
            isAssistantStreaming: viewModel.chatSession?.lastAssistantMessage?.isStreaming == true
        )
    }

    private enum PrimaryIcon { case play, stop, dot, spinner, none }

    private struct PrimaryLook {
        let key: String
        let kind: OverlayPillKind
        let icon: PrimaryIcon
        let title: String
        let tooltip: String
        let keycaps: [String]
        let spoken: String?
        let isEnabled: Bool
    }

    private var primaryLook: PrimaryLook {
        let start = l10n.string("controlbar.start")
        let done = l10n.string("overlay.control.done")
        let cancel = l10n.string("controlbar.cancel")
        let resume = l10n.string("overlay.control.continue")
        switch primaryAction {
        case .start(let enabled):
            // A notice in the top row: Start stays, quiet, with a grey dot (board 2.2).
            let quiet = if case .notice = status { true } else { false }
            return PrimaryLook(key: quiet ? "start.notice" : "start", kind: quiet ? .muted : .softGreen,
                               icon: quiet ? .dot : .play, title: start,
                               tooltip: l10n.string("overlay.tip.start"), keycaps: globalKeycaps,
                               spoken: spokenGlobalShortcut, isEnabled: enabled)
        case .done:
            return PrimaryLook(key: "done", kind: .softRed, icon: .stop, title: done,
                               tooltip: l10n.string("overlay.tip.done"), keycaps: globalKeycaps,
                               spoken: spokenGlobalShortcut, isEnabled: true)
        case .cancelStart:
            // Today the shortcut cancels a start, so the tooltip shows it.
            return PrimaryLook(key: "cancel", kind: .neutral, icon: .none, title: cancel,
                               tooltip: l10n.string("overlay.tip.cancelStart"), keycaps: globalKeycaps,
                               spoken: spokenGlobalShortcut, isEnabled: true)
        case .cancelProcessing:
            return PrimaryLook(key: "cancel", kind: .neutral, icon: .none, title: cancel,
                               tooltip: l10n.string("overlay.tip.cancelProcessing"), keycaps: [],
                               spoken: nil, isEnabled: true)
        case .continueRecording(let enabled):
            return PrimaryLook(key: "continue", kind: .softGreen, icon: .play, title: resume,
                               tooltip: l10n.string("overlay.tip.continue"), keycaps: globalKeycaps,
                               spoken: spokenGlobalShortcut, isEnabled: enabled)
        case .doneInput:
            return PrimaryLook(key: "done", kind: .softRed, icon: .stop, title: done,
                               tooltip: l10n.string("overlay.tip.done"), keycaps: globalKeycaps,
                               spoken: spokenGlobalShortcut, isEnabled: true)
        case .busy:
            return PrimaryLook(key: "busy", kind: .neutral, icon: .spinner, title: resume,
                               tooltip: l10n.string("overlay.tip.continue"), keycaps: globalKeycaps,
                               spoken: spokenGlobalShortcut, isEnabled: false)
        }
    }

    private func performPrimary() {
        switch primaryAction {
        case .start: viewModel.startRecording()
        case .done: viewModel.stopRecording()
        case .cancelStart: viewModel.cancelStart(trigger: "button")
        case .cancelProcessing: viewModel.cancelProcessing()
        case .continueRecording: viewModel.startInputRecording()
        case .doneInput: viewModel.stopInputRecording()
        case .busy: break
        }
    }

    private var primaryButton: some View {
        let look = primaryLook
        return Button(action: performPrimary) {
            ZStack {
                HStack(spacing: 6) {
                    switch look.icon {
                    case .play:
                        Image(systemName: "play.fill").font(.system(size: 8.5)).frame(width: 11, height: 11)
                    case .stop:
                        RoundedRectangle(cornerRadius: 2).frame(width: 8, height: 8)
                    case .dot:
                        Circle().frame(width: 8, height: 8)
                    case .spinner:
                        ProgressView().controlSize(.mini)
                    case .none:
                        EmptyView()
                    }
                    Text(look.title)
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                }
                .id(look.key)
                .transition(BlurSwapTransition.value(motion))
            }
            .fixedSize()
            .padding(.leading, look.icon == .none ? 12 : 10)
            .padding(.trailing, 12)
            .frame(height: 28)
        }
        // Only the chat's bottom bar rings the soft pill (board 3.2).
        .buttonStyle(OverlayPillButtonStyle(kind: look.kind, ringed: windowPhase == .postProcessing))
        .disabled(!look.isEnabled)
        .animation(motion.easeOut(motion.press.hoverFade), value: look.key)
        .overlayJelly(trigger: look.key, motion: motion)
        .overlayTooltip(look.tooltip, keycaps: look.keycaps)
        .accessibilityLabel(labelWithShortcut(look.title, look.spoken))
    }

    // MARK: - Close

    private var closeButton: some View {
        let palette = OverlayPalette(colorScheme)
        return Button {
            viewModel.dismissOverlay()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(palette.secondaryText)
                .frame(width: 28, height: 28)
        }
        .buttonStyle(OverlayPillButtonStyle(kind: .neutral))
        .overlayTooltip(l10n.string("overlay.control.close"), keycaps: ["Esc"], alignment: .trailing)
        .accessibilityLabel(labelWithShortcut(l10n.string("overlay.control.close"), l10n.string("overlay.key.escape")))
    }
}

// MARK: - ShortcutText

/// A shortcut label with the Space symbol ␣ drawn `ShortcutFormatter.spaceWidthScale` times wider.
struct ShortcutText: View {
    let text: String
    let size: CGFloat
    var weight: Font.Weight = .regular

    var body: some View {
        let parts = text.components(separatedBy: ShortcutFormatter.spaceSymbol)
        HStack(spacing: 0) {
            ForEach(parts.indices, id: \.self) { index in
                if index > 0 {
                    // shortcut: ␣ is about 0.6 em wide in SF Pro, so 0.15 em per side pads it to 1.5×; recompute if the scale changes.
                    Text(ShortcutFormatter.spaceSymbol)
                        .scaleEffect(x: ShortcutFormatter.spaceWidthScale, y: 1)
                        .padding(.horizontal, size * 0.15)
                }
                Text(parts[index])
            }
        }
        .font(.system(size: size, weight: weight))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}
