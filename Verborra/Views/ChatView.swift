import SwiftUI

// MARK: - ChatView

/// The chat list (board 3.2): System and Transcription rows, then AI bubbles on the left and the user's on the
/// right, at most 84 % of the width.
struct ChatView: View {
    let messages: [ChatMessage]
    let onToggleCollapse: (UUID) -> Void
    let onCopyMessage: (UUID) -> Void
    var onStartEdit: ((UUID) -> Void)?
    var onConfirmEdit: ((UUID, String) -> Void)?
    var onCancelEdit: ((UUID) -> Void)?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(messages) { message in
                        row(for: message)
                            .id(message.id)
                    }
                }
                .padding(.top, 12)
                .padding(.horizontal, UIConstants.listPadding)
                .padding(.bottom, 10)
            }
            .onChange(of: messages.count) { _, _ in
                if let lastMessage = messages.last {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
            .onChange(of: messages.last?.content) { _, _ in
                if let lastMessage = messages.last {
                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                }
            }
        }
    }

    @ViewBuilder
    func row(for message: ChatMessage) -> some View {
        let bubble = ChatBubbleView(
            message: message,
            isLastAssistant: isLastAssistantMessage(message),
            onToggleCollapse: { onToggleCollapse(message.id) },
            onCopy: { onCopyMessage(message.id) },
            onStartEdit: { onStartEdit?(message.id) },
            onConfirmEdit: { text in onConfirmEdit?(message.id, text) },
            onCancelEdit: { onCancelEdit?(message.id) }
        )
        switch message.role {
        case .system:
            bubble
        case .transcription:
            bubble
                .frame(width: UIConstants.bubbleMaxWidth)
                .frame(maxWidth: .infinity, alignment: .trailing)
        case .user:
            BubbleWidth(minWidth: UIConstants.bubbleMinWidth, maxWidth: UIConstants.bubbleMaxWidth) { bubble }
                .frame(maxWidth: .infinity, alignment: .trailing)
        case .assistant:
            // The AI-writing bubble keeps its own small width.
            let isWriting = message.isStreaming && message.content.isEmpty
            BubbleWidth(minWidth: isWriting ? 0 : UIConstants.bubbleMinWidth, maxWidth: UIConstants.bubbleMaxWidth) {
                bubble
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func isLastAssistantMessage(_ message: ChatMessage) -> Bool {
        guard message.role == .assistant else { return false }
        return messages.last(where: { $0.role == .assistant })?.id == message.id
    }

    enum UIConstants {
        static let listPadding: CGFloat = 12
        /// 84 % of the list width inside the 520 pt chat.
        static let bubbleMaxWidth: CGFloat = (OverlayLayout.chatSize.width - 2 * listPadding) * 0.84
        static let bubbleMinWidth: CGFloat = 200
    }
}

/// Sizes a bubble to its text: the unwrapped width clamped to `minWidth`…`maxWidth` (and the offered width), then
/// the height of the text wrapped at that width, so the row is exactly as tall as the bubble it draws.
private struct BubbleWidth: Layout {
    let minWidth: CGFloat
    let maxWidth: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let bubble = subviews.first else { return .zero }
        let limit = min(maxWidth, proposal.width ?? maxWidth)
        let width = min(max(bubble.sizeThatFits(.unspecified).width, minWidth), limit)
        return CGSize(width: width, height: bubble.sizeThatFits(ProposedViewSize(width: width, height: nil)).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(
            at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: bounds.height)
        )
    }
}
