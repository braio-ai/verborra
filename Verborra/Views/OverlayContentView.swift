import SwiftUI

// MARK: - OverlayContentView

/// Composes the floating window: one Liquid Glass shell at the bottom of the transparent panel canvas
/// (issue #5). The shell pops out of a small seed on show and shrinks back on hide (board 2.3), and grows
/// upward from a fixed bottom edge into the chat (board 2.4). The panel frame itself never animates.
struct OverlayContentView: View {
    @Bindable var viewModel: RecordingViewModel

    private let permissionManager = PermissionManager.shared

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var colorScheme
    /// Follows `OverlayManager.isShown` one frame late, so the appear motion plays from the seed.
    @State private var presented = false
    @State private var morphCount = 0

    private var motion: OverlayMotion { .resolve(reduceMotion: reduceMotion) }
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
        let grown = presented || motion.isReduced
        let width = grown ? size.width : OverlayLayout.seedSize.width
        let height = grown ? size.height : OverlayLayout.seedSize.height
        let corner = grown ? OverlayLayout.cornerRadius : OverlayLayout.seedCornerRadius
        let appear = motion.appear
        let hide = motion.hide
        let morph = motion.morph

        surfaces(motion: motion)
            .frame(width: size.width, height: size.height, alignment: .bottom)
            .mask {
                // Content opens from the centre in an ellipse (board 2.3).
                Ellipse()
                    .scaleEffect(x: presented ? 1.5 : 0.001, y: presented ? 2.8 : 0.001)
                    .animation(
                        presented ? motion.animation(appear.reveal, delay: appear.revealDelay)
                            : motion.easeIn(hide.revealDuration),
                        value: presented
                    )
            }
            // Width and height run on different springs: that is the jelly.
            .frame(width: width)
            .animation(motion.animation(morph.width), value: phase)
            .animation(
                presented ? motion.animation(appear.width) : motion.shrink(hide.widthDuration), value: presented
            )
            .frame(height: height)
            .animation(motion.animation(morph.height), value: phase)
            .animation(
                presented ? motion.animation(appear.height) : motion.shrink(hide.heightDuration), value: presented
            )
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlayShell(fill, cornerRadius: corner)
            .animation(
                presented ? motion.animation(appear.height) : motion.easeIn(hide.cornerDuration), value: presented
            )
            .overlayJelly(
                trigger: morphCount, keyframes: morph.jelly, duration: morph.jellyDuration,
                delay: morph.jellyDelay, anchor: .bottom
            )
            .scaleEffect(presented ? 1 : appear.seedStartScale)
            .animation(
                presented ? motion.animation(appear.seedScale) : motion.shrink(hide.widthDuration), value: presented
            )
            .blur(radius: presented ? 0 : appear.seedBlur)
            .animation(
                presented ? motion.easeOut(appear.shellBlurDuration)
                    : motion.easeIn(hide.blurDuration, delay: hide.blurDelay),
                value: presented
            )
            .opacity(presented ? 1 : 0)
            .animation(
                presented ? motion.easeOut(appear.shellOpacityDuration)
                    : motion.easeIn(hide.opacityDuration, delay: hide.opacityDelay),
                value: presented
            )
            // The compact seed sits at the centre of the compact frame; the chat shrinks toward its bottom edge.
            .offset(y: grown || phase == .postProcessing ? 0 : -(size.height - height) / 2)
            .animation(
                presented ? motion.animation(appear.height) : motion.shrink(hide.heightDuration), value: presented
            )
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
            .onChange(of: phase) { _, newPhase in
                if newPhase == .postProcessing { morphCount += 1 }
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
            if phase == .postProcessing {
                chatSurface
                    .frame(width: OverlayLayout.chatSize.width, height: shellSize.height)
                    .transition(ChatRevealTransition(motion: motion).animation(.linear(duration: 0.8)))
            } else {
                compactSurface(motion: motion)
                    .frame(width: OverlayLayout.compactSize.width, height: OverlayLayout.compactSize.height)
                    .transition(AsymmetricTransition(
                        insertion: .identity,
                        removal: CompactLeaveTransition(motion: motion).animation(.linear(duration: 0.3))
                    ))
            }
        }
    }

    private func compactSurface(motion: OverlayMotion) -> some View {
        let appear = motion.appear
        let hide = motion.hide
        return VStack(spacing: 0) {
            RecordingView(viewModel: viewModel)
                .opacity(presented ? 1 : 0)
                .blur(radius: presented ? 0 : appear.topRowBlur)
                .scaleEffect(presented ? 1 : appear.topRowStartScale)
                .animation(
                    presented ? motion.animation(appear.topRowScale, delay: appear.topRowDelay)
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
                    .transition(BlurSwapTransition.status(motion))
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
            .frame(height: OverlayLayout.compactSize.height - 64.5)
        }
        .onChange(of: chatStatus) { _, status in
            if case .notice = status, let text = status.announcement {
                AccessibilityNotification.Announcement(text).post()
            }
        }
    }
}

// MARK: - Morph transitions (board 2.4)

/// The compact content leaves: fades, blurs, moves up 24 and shrinks to 0.96.
private struct CompactLeaveTransition: Transition {
    let motion: OverlayMotion

    func body(content: Content, phase: TransitionPhase) -> some View {
        let morph = motion.morph
        let shown = phase.isIdentity
        content
            .blur(radius: shown ? 0 : morph.outBlur)
            .animation(motion.easeIn(morph.outBlurDuration), value: shown)
            .opacity(shown ? 1 : 0)
            .animation(motion.easeIn(morph.outOpacityDuration), value: shown)
            .scaleEffect(shown ? 1 : morph.outScale, anchor: .bottom)
            .offset(y: shown ? 0 : morph.outOffsetY)
            .animation(motion.easeIn(morph.outTransformDuration), value: shown)
    }
}

/// The chat content is revealed from the bottom bar upward, comes from 30 below and sharpens.
private struct ChatRevealTransition: Transition {
    let motion: OverlayMotion

    func body(content: Content, phase: TransitionPhase) -> some View {
        let morph = motion.morph
        let shown = phase.isIdentity
        content
            .mask(alignment: .bottom) {
                GeometryReader { proxy in
                    Rectangle()
                        .frame(height: proxy.size.height * (shown ? 1 : 1 - morph.revealStartInset))
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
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
