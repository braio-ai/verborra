import AppKit
import SwiftUI
import XCTest
@testable import Verborra

// MARK: - ChatBubbleLayoutTests (issue #5)

/// The chat rows are measured by SwiftUI as it lays them out in the 496 pt list: a long bubble's row is as tall
/// as the wrapped bubble (no overlap with the next row), a short bubble keeps the 200 pt minimum width.
@MainActor
final class ChatBubbleLayoutTests: XCTestCase {
    private let listWidth: CGFloat = 496
    private let maxWidth = ChatView.UIConstants.bubbleMaxWidth
    private let longText = String(
        repeating: "This is a long reply that must wrap over several lines in the bubble. ", count: 7
    )

    func testLongBubbleRowIsAsTallAsTheWrappedBubble() {
        XCTAssertGreaterThan(longText.count, 470)
        for role in [ChatMessageRole.assistant, .user] {
            let message = ChatMessage(role: role, content: longText)
            let row = Self.chat(message).row(for: message)
            let rowHeight = Self.size(of: row, width: listWidth).height
            let bubbleHeight = Self.size(of: Self.bubble(message).frame(width: maxWidth), width: maxWidth).height

            XCTAssertGreaterThan(bubbleHeight, 100, "\(role): the long text wraps over several lines")
            XCTAssertEqual(rowHeight, bubbleHeight, accuracy: 0.5, "\(role): the row must hold the wrapped bubble")
        }
    }

    func testShortBubbleKeepsTheMinimumWidth() {
        for role in [ChatMessageRole.assistant, .user] {
            let message = ChatMessage(role: role, content: "Short.")
            let row = Self.chat(message).row(for: message)
            let width = NSHostingView(rootView: row.fixedSize()).fittingSize.width
            XCTAssertEqual(width, ChatView.UIConstants.bubbleMinWidth, accuracy: 0.5, "\(role)")
        }
    }

    private static func chat(_ message: ChatMessage) -> ChatView {
        ChatView(messages: [message], onToggleCollapse: { _ in }, onCopyMessage: { _ in })
    }

    private static func bubble(_ message: ChatMessage) -> ChatBubbleView {
        ChatBubbleView(message: message, isLastAssistant: true, onToggleCollapse: {}, onCopy: {})
    }

    private static func size(of view: some View, width: CGFloat) -> CGSize {
        NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 10_000))
    }
}
