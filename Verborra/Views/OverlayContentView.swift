import SwiftUI

// MARK: - OverlayContentView

struct OverlayContentView: View {
    @Bindable var viewModel: RecordingViewModel

    private let permissionManager = PermissionManager.shared

    /// Natural heights before processing; their sum is the window height (grows for a wrapped error).
    @State private var recordingHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            // Content area
            Group {
                if permissionManager.microphoneStatus != .granted {
                    measuredRecordingView
                } else if viewModel.windowPhase == .postProcessing,
                          let chatSession = viewModel.chatSession,
                          !chatSession.messages.isEmpty {
                    ChatView(
                        messages: chatSession.messages,
                        onToggleCollapse: { id in
                            if let msg = chatSession.messages.first(where: { $0.id == id }) {
                                msg.isCollapsed.toggle()
                            }
                        },
                        onCopyMessage: { id in
                            if let msg = chatSession.messages.first(where: { $0.id == id }) {
                                viewModel.pasteService.copyToClipboard(msg.content)
                            }
                        },
                        onStartEdit: { id in
                            if let msg = chatSession.messages.first(where: { $0.id == id }) {
                                msg.isEditing = true
                            }
                        },
                        onConfirmEdit: { id, text in
                            if let msg = chatSession.messages.first(where: { $0.id == id }) {
                                msg.content = text
                                msg.isEditing = false
                            }
                        },
                        onCancelEdit: { id in
                            if let msg = chatSession.messages.first(where: { $0.id == id }) {
                                msg.isEditing = false
                            }
                        }
                    )
                } else {
                    measuredRecordingView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Input field (postProcessing only)
            if viewModel.windowPhase == .postProcessing {
                InputFieldView(
                    text: $viewModel.inputText,
                    inputRecordingState: viewModel.inputRecordingState,
                    audioLevel: viewModel.audioLevel,
                    isEnabled: viewModel.chatSession?.lastAssistantMessage?.isStreaming != true,
                    onSend: { viewModel.sendMessage() },
                    onStartVoice: { viewModel.startInputRecording() },
                    onStopVoice: { viewModel.stopInputRecording() }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Control Bar (bottom)
            ControlBarView(
                viewModel: viewModel,
                hasAccessibility: permissionManager.accessibilityStatus == .granted
            )
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                barHeight = newHeight
                updatePreProcessingHeight()
            }
        }
        .background(Color(hex: 0xE9E9E9))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { newHeight in
            if viewModel.windowPhase == .postProcessing {
                viewModel.overlayManager.updateHeight(newHeight)
            }
        }
        .onAppear {
            permissionManager.startMonitoring()
        }
        .onDisappear {
            viewModel.cleanup()  // T025: FR-020 — stop timers and recording
            permissionManager.stopMonitoring()
        }
    }

    /// RecordingView at its natural height; the fixed size stays off the Group so ChatView keeps filling the window.
    private var measuredRecordingView: some View {
        RecordingView(viewModel: viewModel)
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { newHeight in
                recordingHeight = newHeight
                updatePreProcessingHeight()
            }
    }

    /// Checked when the callback runs, so a late pre-processing report never replaces the chat height.
    private func updatePreProcessingHeight() {
        guard viewModel.windowPhase == .preProcessing else { return }
        viewModel.overlayManager.updateHeight(recordingHeight + barHeight)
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
