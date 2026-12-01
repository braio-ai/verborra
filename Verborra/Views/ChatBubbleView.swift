import SwiftUI

// MARK: - ChatBubbleView

/// One chat entry (board 3.2): System and Transcription are collapsible rows whose whole width is the button;
/// AI replies are violet bubbles with `sparkles`, the user's are neutral. Copy and edit icons are faint until
/// the bubble is hovered; copy turns into a green check for 1.4 s.
struct ChatBubbleView: View {
    let message: ChatMessage
    let isLastAssistant: Bool
    let onToggleCollapse: () -> Void
    let onCopy: () -> Void
    var onStartEdit: (() -> Void)?
    var onConfirmEdit: ((String) -> Void)?
    var onCancelEdit: (() -> Void)?

    @State private var editText: String = ""
    @State private var isHovered = false
    @State private var showsCopied = false
    @State private var copiedTask: Task<Void, Never>?
    @Environment(\.colorScheme) private var colorScheme
    private let l10n = LocalizationManager.shared

    private var palette: OverlayPalette { OverlayPalette(colorScheme) }

    var body: some View {
        Group {
            switch message.role {
            case .system, .transcription:
                metaRow
            case .assistant where message.isStreaming && message.content.isEmpty:
                writingBubble
            case .user, .assistant:
                bubble
            }
        }
        .onHover { isHovered = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovered)
        .onAppear {
            editText = message.content
        }
        .onDisappear { copiedTask?.cancel() }
    }

    // MARK: - System and Transcription

    private var metaRow: some View {
        let isSystem = message.role == .system
        let title = l10n.string(isSystem ? "overlay.chat.system" : "overlay.chat.transcription")
        return VStack(alignment: .leading, spacing: 0) {
            Button(action: onToggleCollapse) {
                HStack(spacing: 8) {
                    Image(systemName: isSystem ? "sun.max" : "waveform")
                        .font(.system(size: 11.5, weight: .semibold))
                        .frame(width: 14)
                    Text(title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 7, weight: .heavy))
                        .frame(width: 10, height: 10)
                        .rotationEffect(.degrees(message.isCollapsed ? 0 : 180))
                        .animation(.easeInOut(duration: 0.2), value: message.isCollapsed)
                }
                .foregroundStyle(palette.secondaryText)
                .padding(.leading, 12)
                .padding(.trailing, 13)
                .frame(height: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(l10n.string(message.isCollapsed ? "overlay.chat.collapsed" : "overlay.chat.expanded"))

            if !message.isCollapsed {
                Text(message.content)
                    .font(.system(size: 12.5))
                    .lineSpacing(3)
                    .foregroundStyle(palette.secondaryText)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                    // CSS line-height 1.45 adds half-leading above and below the text.
                    .padding(.vertical, 1.6)
                    .padding(.leading, 34)
                    .padding(.trailing, 14)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(isHovered ? palette.metaHover : .clear, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(palette.metaEdge, lineWidth: 0.5))
    }

    // MARK: - Bubbles

    private var isAI: Bool { message.role == .assistant }

    private var bubble: some View {
        let shape = RoundedRectangle(cornerRadius: 16)
        let fill = isAI
            ? (isHovered ? palette.aiBubbleHover : palette.aiBubble)
            : (isHovered ? palette.userBubbleHover : palette.userBubble)
        return VStack(alignment: .leading, spacing: 2) {
            header

            if message.isEditing {
                editingView
            } else {
                Text(message.content)
                    .font(.system(size: 13.5))
                    .lineSpacing(3.5)
                    .foregroundStyle(palette.text)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                    // CSS line-height 1.45 adds half-leading above and below the text.
                    .padding(.vertical, 2)
                    .padding(.trailing, 8)

                if message.isStreaming {
                    ThinkingDots()
                        .foregroundStyle(palette.aiTint)
                        .padding(.vertical, 4)
                }
            }
        }
        .padding(.top, 8)
        .padding(.trailing, 6)
        .padding(.bottom, 11)
        .padding(.leading, 14)
        .background(fill, in: shape)
        .overlay(shape.strokeBorder(isAI ? palette.aiEdge : palette.userEdge, lineWidth: 0.5))
    }

    private var header: some View {
        HStack(spacing: 6) {
            Image(systemName: isAI ? "sparkles" : "person.fill")
                .font(.system(size: 10))
                .frame(width: 13, height: 13)
            Text(l10n.string(isAI ? "overlay.chat.ai" : "overlay.chat.you"))
                .font(.system(size: 11.5, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)

            if isLastAssistant && !message.isStreaming && !message.isEditing {
                iconButton("pencil", label: l10n.string("overlay.chat.edit")) {
                    editText = message.content
                    onStartEdit?()
                }
            }
            if !message.content.isEmpty && !message.isStreaming && !message.isEditing {
                iconButton(
                    showsCopied ? "checkmark" : "square.on.square",
                    label: l10n.string(showsCopied ? "overlay.chat.copied" : "overlay.chat.copyMessage"),
                    tint: showsCopied ? palette.success : nil,
                    action: copy
                )
            }
        }
        .foregroundStyle(isAI ? palette.aiTint : palette.secondaryText)
        .frame(height: 24)
    }

    private func copy() {
        onCopy()
        showsCopied = true
        copiedTask?.cancel()
        copiedTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.4))
            guard !Task.isCancelled else { return }
            showsCopied = false
        }
    }

    private func iconButton(
        _ symbol: String,
        label: String,
        tint: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundStyle(tint ?? palette.secondaryText)
                .frame(width: 24, height: 24)
                .contentShape(Circle())
        }
        .buttonStyle(ChatIconButtonStyle(hover: palette.iconHover))
        .opacity(isHovered || showsCopied ? 1 : 0.35)
        .help(label)
        .accessibilityLabel(label)
    }

    /// The AI-writing bubble shown between send and the first token.
    private var writingBubble: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 10))
                .frame(width: 13, height: 13)
            ThinkingDots()
        }
        .foregroundStyle(palette.aiTint)
        .padding(.horizontal, 16)
        .frame(height: 40)
        .background(palette.aiBubble, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(palette.aiEdge, lineWidth: 0.5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(l10n.string("overlay.chat.aiWriting"))
    }

    // MARK: - Editing View

    private var editingView: some View {
        VStack(alignment: .trailing, spacing: 8) {
            TextField("", text: $editText, axis: .vertical)
                .font(.system(size: 13.5))
                .foregroundStyle(palette.text)
                .textFieldStyle(.plain)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.trailing, 8)

            HStack(spacing: 4) {
                Button {
                    onCancelEdit?()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(palette.secondaryText)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: .neutral))
                .help(l10n.string("overlay.chat.cancelEdit"))
                .accessibilityLabel(l10n.string("overlay.chat.cancelEdit"))

                Button {
                    onConfirmEdit?(editText)
                } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: .softGreen))
                .help(l10n.string("overlay.chat.saveEdit"))
                .accessibilityLabel(l10n.string("overlay.chat.saveEdit"))
            }
        }
    }
}

/// A 24 pt circle that fills on hover (board 3.2 bubble actions).
private struct ChatIconButtonStyle: ButtonStyle {
    let hover: Color

    func makeBody(configuration: Configuration) -> some View {
        HoverCircle(configuration: configuration, hover: hover)
    }

    private struct HoverCircle: View {
        let configuration: Configuration
        let hover: Color
        @State private var isHovered = false

        var body: some View {
            configuration.label
                .background(isHovered || configuration.isPressed ? hover : .clear, in: Circle())
                .onHover { isHovered = $0 }
                .animation(.easeOut(duration: 0.15), value: isHovered)
        }
    }
}
