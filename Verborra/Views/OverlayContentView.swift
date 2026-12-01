import SwiftUI

// MARK: - OverlayContentView

/// Composes the floating window: one Liquid Glass shell (`OverlayShellContainer`) at the bottom of the
/// transparent panel canvas (issue #5). The panel frame itself never animates.
struct OverlayContentView: View {
    @Bindable var viewModel: RecordingViewModel

    private let permissionManager = PermissionManager.shared

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    /// Follows `OverlayManager.isShown` one frame late, so the appear motion plays from the seed.
    @State private var presented = false
    /// False once the compact content has left for the chat (board 2.4).
    @State private var compactMounted = true

    private var motion: OverlayMotion {
        .resolve(reduceMotion: reduceMotion, appSetting: viewModel.settings.overlayReduceMotion)
    }
    private var phase: WindowPhase { viewModel.windowPhase }

    private var shellSize: CGSize {
        OverlayLayout.shellSize(for: phase, visibleFrame: viewModel.overlayManager.visibleFrame)
    }

    private var fill: OverlayShellFill {
        .resolve(opacity: viewModel.settings.overlayGlassOpacity, reduceTransparency: reduceTransparency)
    }

    var body: some View {
        let motion = motion
        let size = shellSize
        let appear = motion.appear
        let hide = motion.hide

        OverlayShellContainer(size: size, presented: presented, phase: phase, motion: motion, fill: fill) {
            surfaces(motion: motion)
                .frame(width: size.width, height: size.height, alignment: .bottom)
                .mask {
                    // Content opens from the centre in an ellipse (board 2.3).
                    Ellipse()
                        .scaleEffect(x: 1.5, y: 2.8)
                        .scaleEffect(presented ? 1 : appear.revealStartScale)
                        .animation(
                            presented ? motion.animation(appear.reveal, delay: appear.revealDelay)
                                : motion.easeIn(hide.revealDuration),
                            value: presented
                        )
                }
        }
        .overlayTooltipLayer(hidden: viewModel.overlayManager.menus.openKind != nil)
        .padding(OverlayLayout.canvasMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .environment(\.overlayMotion, motion)
        .environment(\.overlayShown, presented)
        .onAppear {
            permissionManager.startMonitoring()
            presented = viewModel.overlayManager.isShown
        }
        .onChange(of: viewModel.overlayManager.isShown) { _, isShown in
            presented = isShown
        }
        .onDisappear {
            viewModel.cleanup()  // T025: FR-020 — stop timers and recording
            permissionManager.stopMonitoring()
        }
    }

    // MARK: - Surfaces

    @ViewBuilder
    private func surfaces(motion: OverlayMotion) -> some View {
        ZStack(alignment: .bottom) {
            // The compact content stays mounted through its exit (board 2.4) and is removed once it is gone; a
            // removal transition would lay it out in the chat-sized box and slide it to the centre.
            if compactMounted {
                compactSurface(motion: motion)
                    .frame(width: OverlayLayout.compactSize.width, height: OverlayLayout.compactSize.height)
                    .modifier(CompactLeave(motion: motion, out: phase == .postProcessing))
                    .transition(.identity)
            }
            if phase == .postProcessing {
                chatSurface
                    .frame(width: OverlayLayout.chatSize.width, height: shellSize.height)
                    .transition(ChatRevealTransition(motion: motion).animation(.linear(duration: 0.8)))
            }
        }
        .onChange(of: phase) { _, newPhase in
            // Reopened during a hide: the compact content is back at once.
            if newPhase == .preProcessing { setCompactMounted(true) }
        }
        .task(id: phase) {
            guard phase == .postProcessing else { return }
            try? await Task.sleep(for: .seconds(motion.morph.outTransformDuration))
            if !Task.isCancelled { setCompactMounted(false) }
        }
    }

    private func setCompactMounted(_ mounted: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { compactMounted = mounted }
    }

    private func compactSurface(motion: OverlayMotion) -> some View {
        let appear = motion.appear
        let hide = motion.hide
        return VStack(spacing: 0) {
            RecordingView(viewModel: viewModel)
                .scaleEffect(presented ? 1 : appear.topRowStartScale)
                .animation(
                    presented ? motion.animation(appear.topRowScale, delay: appear.topRowDelay)
                        : motion.easeIn(hide.topRowDuration),
                    value: presented
                )
                .blur(radius: presented ? 0 : appear.topRowBlur)
                .animation(
                    presented ? motion.easeOut(appear.topRowBlurDuration, delay: appear.topRowDelay)
                        : motion.easeIn(hide.topRowDuration),
                    value: presented
                )
                .opacity(presented ? 1 : 0)
                .animation(
                    presented ? motion.easeOut(appear.topRowOpacityDuration, delay: appear.topRowDelay)
                        : motion.easeIn(hide.topRowDuration),
                    value: presented
                )

            divider
                .scaleEffect(x: presented ? 1 : appear.dividerStartWidth, y: 1)
                .animation(
                    presented
                        ? (motion.isReduced ? motion.easeOut(appear.dividerWidthDuration)
                            : .timingCurve(0.2, 0.8, 0.2, 1, duration: appear.dividerWidthDuration))
                        : motion.easeIn(hide.controlTransformDuration),
                    value: presented
                )
                .opacity(presented ? 1 : 0)
                .animation(
                    presented ? motion.easeOut(appear.dividerOpacityDuration)
                        : motion.easeIn(hide.controlOpacityDuration),
                    value: presented
                )

            ControlBarView(
                viewModel: viewModel,
                hasAccessibility: permissionManager.accessibilityStatus == .granted
            )
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(OverlayPalette(colorScheme).hairline)
            .frame(height: 0.5)
            .padding(.horizontal, 12)
    }

    private var chatStatus: OverlayStatus {
        OverlayStatus.resolve(
            state: viewModel.state,
            microphoneGranted: permissionManager.microphoneStatus == .granted,
            phase: .postProcessing
        )
    }

    private var chatSurface: some View {
        let session = viewModel.chatSession
        let messages = session?.messages ?? []
        return VStack(spacing: 0) {
            ChatView(
                messages: messages,
                onToggleCollapse: { id in
                    if let msg = messages.first(where: { $0.id == id }) {
                        msg.isCollapsed.toggle()
                    }
                },
                onCopyMessage: { id in
                    if let msg = messages.first(where: { $0.id == id }) {
                        viewModel.pasteService.copyToClipboard(msg.content)
                    }
                },
                onStartEdit: { id in
                    if let msg = messages.first(where: { $0.id == id }) {
                        msg.isEditing = true
                    }
                },
                onConfirmEdit: { id, text in
                    if let msg = messages.first(where: { $0.id == id }) {
                        msg.content = text
                        msg.isEditing = false
                    }
                },
                onCancelEdit: { id in
                    if let msg = messages.first(where: { $0.id == id }) {
                        msg.isEditing = false
                    }
                }
            )
            .frame(maxHeight: .infinity)

            // Errors raised in the chat (paste, voice input) are shown here; none is silent (E18–E20).
            if case .notice(let notice) = chatStatus {
                OverlayNoticeRow(notice: notice) { RecordingView.perform($0, on: viewModel) }
                    .frame(height: 64)
                    .transition(.identity)
            }

            InputFieldView(
                text: $viewModel.inputText,
                inputRecordingState: viewModel.inputRecordingState,
                audioLevel: viewModel.audioLevel,
                isEnabled: session?.lastAssistantMessage?.isStreaming != true,
                onSend: { viewModel.sendMessage() },
                onStopVoice: { viewModel.stopInputRecording() }
            )

            divider

            ControlBarView(
                viewModel: viewModel,
                hasAccessibility: permissionManager.accessibilityStatus == .granted
            )
            // Board 3.2: 8 + 28 + 10.
            .frame(height: 46)
        }
        .onChange(of: chatStatus) { _, status in
            if case .notice = status, let text = status.announcement {
                AccessibilityNotification.Announcement(text).post()
            }
        }
    }
}

// MARK: - Morph transitions (board 2.4)

/// The compact content leaves when `out`: fades, blurs, moves up 24 and shrinks to 0.96.
private struct CompactLeave: ViewModifier {
    let motion: OverlayMotion
    let out: Bool

    func body(content: Content) -> some View {
        let morph = motion.morph
        content
            .blur(radius: out ? morph.outBlur : 0)
            .animation(motion.easeIn(morph.outBlurDuration), value: out)
            .opacity(out ? 0 : 1)
            .animation(motion.easeIn(morph.outOpacityDuration), value: out)
            .scaleEffect(out ? morph.outScale : 1, anchor: .bottom)
            .offset(y: out ? morph.outOffsetY : 0)
            .animation(motion.easeIn(morph.outTransformDuration), value: out)
            .allowsHitTesting(!out)
            .accessibilityHidden(out)
    }
}

/// The chat content is revealed from the bottom bar upward, comes from 30 below and sharpens.
private struct ChatRevealTransition: Transition {
    let motion: OverlayMotion

    func body(content: Content, phase: TransitionPhase) -> some View {
        let morph = motion.morph
        let shown = phase.isIdentity
        content
            .mask {
                // A scale, not a measured height: a GeometryReader here reads the full height from the first frame.
                Rectangle()
                    .scaleEffect(x: 1, y: shown ? 1 : 1 - morph.revealStartInset, anchor: .bottom)
                    .animation(motion.animation(morph.inSpring, delay: morph.revealDelay), value: shown)
            }
            .blur(radius: shown ? 0 : morph.inBlur)
            .animation(motion.easeOut(morph.inBlurDuration, delay: morph.inDelay), value: shown)
            .opacity(shown ? 1 : 0)
            .animation(motion.easeOut(morph.inOpacityDuration, delay: morph.inDelay), value: shown)
            .scaleEffect(shown ? 1 : morph.inScale, anchor: .bottom)
            .offset(y: shown ? 0 : morph.inOffsetY)
            .animation(motion.animation(morph.inSpring, delay: morph.inDelay), value: shown)
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
