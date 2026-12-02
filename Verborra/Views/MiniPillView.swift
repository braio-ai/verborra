import SwiftUI

// MARK: - MiniPillView (issue #4)

/// The compact mode's pill (boards 1.1–1.3): five Liquid Glass pieces in one row, 420 × 48 in every state.
/// Microphone, language and prompt bubbles open the full window's menus; the status capsule shows the level,
/// the processing stage or an error; the action bubble stops, cancels or runs the error's action. On stop the
/// view model pastes the text and closes the pill; there is no chat.
struct MiniPillView: View {
    @Bindable var viewModel: RecordingViewModel

    private let permissionManager = PermissionManager.shared
    private let l10n = LocalizationManager.shared

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    /// Follows `OverlayManager.isShown` one frame late, so the appear motion plays from the seeds.
    @State private var presented = false
    /// Each bubble's frame in the window, where its menu opens.
    @State private var bubbleFrames: [OverlayMenuKind: CGRect] = [:]

    private var motion: OverlayMotion {
        .resolve(reduceMotion: reduceMotion, appSetting: viewModel.settings.overlayReduceMotion)
    }

    private var fill: OverlayShellFill {
        .resolve(opacity: viewModel.settings.overlayGlassOpacity, reduceTransparency: reduceTransparency)
    }

    private var menus: OverlayMenuController { viewModel.overlayManager.menus }

    private var status: OverlayStatus {
        OverlayStatus.resolve(
            state: viewModel.state,
            microphoneGranted: permissionManager.microphoneStatus == .granted,
            phase: .preProcessing
        )
    }

    private var isBlocked: Bool {
        switch viewModel.state {
        case .starting, .transcribing, .formatting: return true
        default: return false
        }
    }

    var body: some View {
        let motion = motion
        let status = status
        // Spacing below the smallest gap (6): the pieces blend only while they overlap in motion (D12).
        GlassEffectContainer(spacing: 4) {
            HStack(spacing: 0) {
                microphoneBubble
                    .modifier(MiniPillPiece(index: 0, presented: presented, fill: fill))
                    .modifier(MenuAnchor(kind: .microphone, frames: $bubbleFrames))
                    .overlayJelly(trigger: viewModel.audioDeviceManager.selectedDevice?.uid, motion: motion)
                gap(OverlayLayout.miniBubbleGap)
                languageBubble
                    .modifier(MiniPillPiece(index: 1, presented: presented, fill: fill))
                    .modifier(MenuAnchor(kind: .language, frames: $bubbleFrames))
                    .overlayJelly(trigger: viewModel.selectedTextLanguage, motion: motion)
                gap(OverlayLayout.miniBubbleGap)
                promptBubble
                    .modifier(MiniPillPiece(index: 2, presented: presented, fill: fill))
                    .modifier(MenuAnchor(kind: .prompt, frames: $bubbleFrames))
                    .overlayJelly(trigger: viewModel.selectedPrompt.id, motion: motion)
                gap(OverlayLayout.miniStatusGap)
                statusCapsule(status)
                    .modifier(MiniPillPiece(index: 3, presented: presented, fill: fill, outline: outline(status)))
                    .overlayJelly(
                        trigger: RecordingView.rowKey(for: status), keyframes: motion.mini.capsuleJelly,
                        duration: motion.mini.capsuleJellyDuration
                    )
                gap(OverlayLayout.miniStatusGap)
                actionBubble(status)
                    .modifier(MiniPillPiece(index: 4, presented: presented, fill: fill))
            }
            .frame(width: OverlayLayout.miniSize.width, height: OverlayLayout.miniSize.height)
        }
        .overlayMenuAutoClose(viewModel)
        .padding(OverlayLayout.canvasMargin)
        // After the margin: the plates sit above the pill, inside the canvas. On the bare 48 pt pill the layer's
        // stack grew upward past its top and its top-leading frame pushed every plate down onto its button.
        .overlayTooltipLayer(hidden: menus.openKind != nil)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .environment(\.overlayMotion, motion)
        .environment(\.overlayShown, presented)
        .onChange(of: status) { _, newStatus in
            if let text = newStatus.announcement {
                AccessibilityNotification.Announcement(text).post()
            }
        }
        .onAppear {
            permissionManager.startMonitoring()
            presented = viewModel.overlayManager.isShown
        }
        .onChange(of: viewModel.overlayManager.isShown) { _, isShown in
            presented = isShown
        }
        // No cleanup() here: dismissOverlay() already stops everything, and the expand path keeps the error.
        .onDisappear {
            permissionManager.stopMonitoring()
        }
    }

    /// The warning outline of an error (A8).
    private func outline(_ status: OverlayStatus) -> Color? {
        if case .notice = status { return OverlayPalette(colorScheme).warning }
        return nil
    }

    private func gap(_ width: CGFloat) -> some View {
        Color.clear.frame(width: width, height: OverlayLayout.miniSize.height)
    }

    // MARK: - Shortcut text

    private var compactShortcut: GlobalShortcut? { GlobalShortcutStore.compact.active }

    /// "Name (spoken shortcut)" for VoiceOver.
    private func labelWithShortcut(_ name: String, _ spoken: String?) -> String {
        guard let spoken else { return name }
        return l10n.string("overlay.a11y.withShortcut", args: name, spoken)
    }

    // MARK: - Bubbles

    private var bubbleSize: CGSize {
        CGSize(width: OverlayLayout.miniBubble, height: OverlayLayout.miniBubble)
    }

    /// A 48 pt bubble that opens its menu; tinted on hover and press, pressed while its menu is open.
    private func menuBubble(
        _ kind: OverlayMenuKind, warns: Bool = false, disabled: Bool, @ViewBuilder label: () -> some View
    ) -> some View {
        Button {
            guard let anchor = bubbleFrames[kind] else { return }
            menus.toggle(kind, anchor: anchor, viewModel: viewModel)
        } label: {
            label().frame(width: bubbleSize.width, height: bubbleSize.height)
        }
        .buttonStyle(OverlayPillButtonStyle(
            kind: .bare, warns: warns, dimsWhenDisabled: false, isOpen: menus.openKind == kind
        ))
        .disabled(disabled)
    }

    private var microphoneWarns: Bool {
        if case .notice(let notice) = status { return notice.tintsMicrophone }
        return false
    }

    private var microphoneBubble: some View {
        let manager = viewModel.audioDeviceManager
        let isSwitching = manager.isBluetoothSwitching
        let name = isSwitching
            ? l10n.string("controlbar.switching")
            : manager.selectedDevice?.name ?? l10n.string("settings.general.systemDefault")
        let symbol = manager.selectedDevice?.transportType.symbolName ?? "mic"
        return menuBubble(.microphone, warns: microphoneWarns, disabled: isBlocked || isSwitching) {
            if isSwitching {
                ProgressView().controlSize(.mini)
            } else {
                Image(systemName: symbol)
                    .font(.system(size: 14))
                    .id(symbol)
                    .transition(.identity)
            }
        }
        .overlayTooltip(isSwitching ? name : l10n.string("overlay.control.microphone"), keycaps: ["1"], alignment: .leading)
        .accessibilityLabel(labelWithShortcut(
            l10n.string("overlay.a11y.value", args: l10n.string("overlay.control.microphone"), name), "1"
        ))
    }

    private var languageBubble: some View {
        let code = viewModel.selectedTextLanguage.apiCode.uppercased()
        let name = viewModel.selectedTextLanguage.localizedDisplayName(for: l10n.currentLanguage)
        return menuBubble(.language, disabled: isBlocked) {
            Text(code)
                .font(.system(size: 12, weight: .bold))
                .tracking(0.36)
                .id(code)
                .transition(.identity)
        }
        .overlayTooltip(l10n.string("overlay.control.language"), keycaps: ["2"])
        .accessibilityLabel(labelWithShortcut(
            l10n.string("overlay.a11y.value", args: l10n.string("overlay.control.language"), name), "2"
        ))
    }

    private var promptBubble: some View {
        let prompt = viewModel.selectedPrompt
        let palette = OverlayPalette(colorScheme)
        return menuBubble(.prompt, disabled: isBlocked) {
            Group {
                // Speech To Text gets a plain icon; every other prompt rewrites, shown by violet sparkles.
                if prompt.isReadOnly {
                    Image(systemName: "text.alignleft").font(.system(size: 13, weight: .semibold))
                } else {
                    Image(systemName: "sparkles").font(.system(size: 14)).foregroundStyle(palette.aiTint)
                }
            }
            .id(prompt.id)
            .transition(.identity)
        }
        .overlayTooltip(l10n.string("overlay.control.prompt"), keycaps: ["3"])
        .accessibilityLabel(labelWithShortcut(
            l10n.string("overlay.a11y.value", args: l10n.string("overlay.control.prompt"), prompt.name), "3"
        ))
    }

    // MARK: - Status capsule

    @ViewBuilder
    private func statusCapsule(_ status: OverlayStatus) -> some View {
        ZStack {
            switch status {
            case .ready, .starting:
                levelRow(isRecording: false)
            case .recording:
                levelRow(isRecording: true)
            case .transcribing:
                progressRow(l10n.string("recording.transcribing"))
            case .formatting:
                progressRow(l10n.string("recording.formatting"))
            case .notice(let notice):
                noticeRow(notice)
            }
        }
        // The row changes at once; only the capsule jelly plays (D4).
        .id(RecordingView.rowKey(for: status))
        .transition(.identity)
        .frame(width: OverlayLayout.miniStatusWidth, height: OverlayLayout.miniSize.height)
    }

    private func slot(fill: Color, @ViewBuilder content: () -> some View) -> some View {
        ZStack { content() }
            .frame(width: 20, height: 20)
            .background(fill, in: Circle())
    }

    private func levelRow(isRecording: Bool) -> some View {
        let palette = OverlayPalette(colorScheme)
        return HStack(spacing: 10) {
            slot(fill: isRecording ? palette.recordRed.opacity(0.16) : palette.pill) {
                if isRecording {
                    RecordDot(color: palette.recordRed).scaleEffect(8 / 9)
                } else {
                    Circle().fill(palette.secondaryText).frame(width: 8, height: 8)
                }
            }
            AudioWaveformView(audioLevel: viewModel.audioLevel, barCount: 24, isIdle: !isRecording)
                .frame(height: 32)
                .frame(maxWidth: .infinity)
                .clipped()
                // The bars run past the row's edges and fade out there.
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0), .init(color: .black, location: 0.12),
                            .init(color: .black, location: 0.88), .init(color: .clear, location: 1)
                        ],
                        startPoint: .leading, endPoint: .trailing
                    )
                }
            OverlayTimerText(viewModel: viewModel, isRecording: isRecording, size: 13)
        }
        .padding(.horizontal, 14)
        .help(l10n.string("recording.idle.maxDuration", args: viewModel.settings.maxRecordingDuration.displayName))
    }

    private func progressRow(_ caption: String) -> some View {
        let palette = OverlayPalette(colorScheme)
        return HStack(spacing: 10) {
            slot(fill: palette.pill) { OverlaySpinner() }
            VStack(alignment: .leading, spacing: 5) {
                Text(caption)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                IndeterminateBar()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption)
        .accessibilityAddTraits(.updatesFrequently)
    }

    /// The error's slot and title; a click opens the full window with the same error and its actions (A8).
    private func noticeRow(_ notice: OverlayNotice) -> some View {
        let palette = OverlayPalette(colorScheme)
        return Button {
            viewModel.expandToFullWindow()
        } label: {
            HStack(spacing: 10) {
                slot(fill: palette.warningFill) {
                    Image(systemName: notice.symbol)
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(palette.warning)
                }
                Text(notice.title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(notice.fullMessage)
        .accessibilityLabel(notice.title)
        .accessibilityValue(notice.fullMessage)
        .accessibilityHint(l10n.string("mini.a11y.openFullWindow"))
    }

    // MARK: - Action bubble

    private enum ActionLook: Equatable {
        case stop(enabled: Bool)
        case cancel
        case notice(OverlayNotice.Action, symbol: String, title: String)

        var key: String {
            switch self {
            case .stop(let enabled): return enabled ? "stop" : "stop.muted"
            case .cancel: return "cancel"
            case .notice(let action, _, _): return "notice.\(action)"
            }
        }
    }

    private func actionLook(_ status: OverlayStatus) -> ActionLook {
        if case .notice(let notice) = status, let action = notice.action,
           let symbol = notice.actionSymbol, let title = notice.actionTitle {
            return .notice(action, symbol: symbol, title: title)
        }
        switch OverlayPrimaryAction.resolve(
            phase: .preProcessing, state: viewModel.state, input: .idle, isAssistantStreaming: false
        ) {
        case .cancelProcessing: return .cancel
        case .done(let enabled): return .stop(enabled: enabled)
        default: return .stop(enabled: false)
        }
    }

    private func actionBubble(_ status: OverlayStatus) -> some View {
        let look = actionLook(status)
        let keycaps = compactShortcut.map(ShortcutFormatter.keycaps) ?? []
        let spoken = compactShortcut.map { ShortcutFormatter.spoken($0) }
        return Group {
            switch look {
            case .stop(let enabled):
                Button {
                    viewModel.stopRecording()
                } label: {
                    RoundedRectangle(cornerRadius: 3)
                        .frame(width: 11, height: 11)
                        .frame(width: 34, height: 34)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: enabled ? .softRed : .muted, ringed: enabled))
                .disabled(!enabled)
                .frame(width: bubbleSize.width, height: bubbleSize.height)
                .overlayTooltip(l10n.string("overlay.tip.done"), keycaps: keycaps, alignment: .trailing)
                .accessibilityLabel(labelWithShortcut(l10n.string("overlay.control.done"), spoken))
            case .cancel:
                Button {
                    viewModel.cancelProcessingAndRestart()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: bubbleSize.width, height: bubbleSize.height)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: .bare))
                .overlayTooltip(l10n.string("overlay.tip.cancelProcessing"), alignment: .trailing)
                .accessibilityLabel(l10n.string("controlbar.cancel"))
            case .notice(let action, let symbol, let title):
                Button {
                    RecordingView.perform(action, on: viewModel)
                } label: {
                    Image(systemName: symbol)
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: bubbleSize.width, height: bubbleSize.height)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: .bare))
                // Retry is also the shortcut (handleRecordingKey retries an error).
                .overlayTooltip(title, keycaps: action == .retry ? keycaps : [], alignment: .trailing)
                .accessibilityLabel(labelWithShortcut(title, action == .retry ? spoken : nil))
            }
        }
        .id(look.key)
        .transition(.identity)
        .overlayJelly(trigger: look.key, motion: motion)
    }
}

/// Records a bubble's rest slot, where its menu opens: the bubble itself flies in from the centre during the appear.
private struct MenuAnchor: ViewModifier {
    let kind: OverlayMenuKind
    @Binding var frames: [OverlayMenuKind: CGRect]

    func body(content: Content) -> some View {
        content.onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }, action: { frames[kind] = $0 })
    }
}

// MARK: - MiniPillPiece (issue #4, board 1.3)

/// One glass piece of the pill. The rest slot keeps its layout size; inside it the piece grows from its seed at
/// the pill's centre, width and height on their own springs (the jelly), and fades and sharpens; its content
/// follows later, from blur and a smaller scale. On hide everything returns to the seed. Under Reduce Motion the
/// piece stays at its rest size and only cross-fades. `index`: 0 microphone, 1 language, 2 prompt, 3 status,
/// 4 action.
struct MiniPillPiece: ViewModifier {
    let index: Int
    let presented: Bool
    let fill: OverlayShellFill
    /// The error's 0.5 pt outline of the status piece.
    var outline: Color?
    @Environment(\.overlayMotion) private var motion
    /// True only while hiding: the collapse scale must not be the appear's starting point.
    @State private var collapsing = false

    func body(content: Content) -> some View {
        let rest = OverlayLayout.miniPieceFrames()[index]
        let seed = index == 3 ? OverlayLayout.miniCapsuleSeed : OverlayLayout.miniBubbleSeed
        let grown = presented || motion.isReduced
        let size = grown ? rest.size : seed
        // The seeds sit at the pill's centre.
        let travel = grown ? 0 : OverlayLayout.miniSize.width / 2 - rest.midX
        let mini = motion.mini
        let appear = motion.appear
        let hide = motion.hide
        let delay = mini.pieceDelays[index]
        let contentDelay = mini.contentDelays[index]

        // minWidth and minHeight 0: the clip and the glass go below the content's size (as the full window's shell).
        content
            .scaleEffect(presented ? 1 : mini.contentStartScale)
            .animation(
                presented ? motion.animation(mini.contentScale, delay: contentDelay)
                    : motion.easeIn(mini.contentOutScaleDuration),
                value: presented
            )
            .blur(radius: presented ? 0 : mini.contentBlur)
            .animation(
                presented ? motion.easeOut(mini.contentBlurDuration, delay: contentDelay)
                    : motion.easeIn(mini.contentOutDuration),
                value: presented
            )
            .opacity(presented ? 1 : 0)
            .animation(
                presented ? motion.easeOut(mini.contentOpacityDuration, delay: contentDelay)
                    : motion.easeIn(mini.contentOutDuration),
                value: presented
            )
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            .clipShape(Capsule())
            // Inside the piece, so the outline grows, shrinks and fades with it.
            .overlay {
                if let outline { Capsule().strokeBorder(outline, lineWidth: 0.5) }
            }
            // A capsule at every size: the radius is clamped to half the shorter side.
            .overlayShell(fill, cornerRadius: OverlayLayout.miniSize.height / 2)
            .modifier(ShellAxisFrame(length: size.width, axis: .horizontal, alignment: .center))
            .animation(
                presented ? motion.animation(appear.width, delay: delay) : motion.easeIn(mini.hideDuration),
                value: presented
            )
            .modifier(ShellAxisFrame(length: size.height, axis: .vertical, alignment: .center))
            .animation(
                presented ? motion.animation(appear.height, delay: delay) : motion.easeIn(mini.hideDuration),
                value: presented
            )
            .offset(x: travel)
            .animation(
                presented ? motion.animation(appear.width, delay: delay) : motion.easeIn(mini.hideDuration),
                value: presented
            )
            .blur(radius: presented ? 0 : mini.seedBlur)
            .animation(
                presented ? motion.easeOut(mini.pieceBlurDuration, delay: delay)
                    : motion.easeIn(hide.blurDuration, delay: hide.blurDelay),
                value: presented
            )
            .opacity(presented ? 1 : 0)
            .animation(
                presented ? motion.easeOut(mini.pieceOpacityDuration, delay: delay)
                    : motion.easeIn(mini.hideDuration),
                value: presented
            )
            .scaleEffect(collapsing ? mini.hideEndScale : 1)
            .animation(motion.easeIn(mini.hideDuration), value: collapsing)
            .frame(width: rest.width, height: rest.height)
            .onChange(of: presented) { _, isPresented in
                if isPresented {
                    var reset = Transaction()
                    reset.disablesAnimations = true
                    withTransaction(reset) { collapsing = false }
                } else {
                    collapsing = true
                }
            }
    }
}
