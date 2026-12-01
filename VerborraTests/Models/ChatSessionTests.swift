import XCTest
@testable import Verborra

final class ChatSessionTests: XCTestCase {
    var session: ChatSession!

    override func setUp() {
        super.setUp()
        let prompt = SystemPrompt(name: "Test", content: "You are a test assistant")
        session = ChatSession(
            systemPrompt: prompt,
            voiceLanguage: .en,
            textLanguage: .ru
        )
    }

    func testAddMessage() {
        let message = ChatMessage(role: .user, content: "Hello")
        session.addMessage(message)
        XCTAssertEqual(session.messages.count, 1)
        XCTAssertEqual(session.messages.first?.content, "Hello")
    }

    func testLastAssistantMessage() {
        session.addMessage(ChatMessage(role: .user, content: "Hi"))
        session.addMessage(ChatMessage(role: .assistant, content: "Hello!"))
        session.addMessage(ChatMessage(role: .user, content: "How are you?"))

        XCTAssertEqual(session.lastAssistantMessage?.content, "Hello!")
    }

    func testLastAssistantMessageIsNilWhenNoAssistant() {
        session.addMessage(ChatMessage(role: .user, content: "Hi"))
        XCTAssertNil(session.lastAssistantMessage)
    }

    func testUpdateLastAssistantContent() {
        session.addMessage(ChatMessage(role: .assistant, content: ""))
        session.updateLastAssistantContent("Updated content")
        XCTAssertEqual(session.lastAssistantMessage?.content, "Updated content")
    }

    func testUpdateLastAssistantContentDoesNothingWithNoAssistant() {
        session.addMessage(ChatMessage(role: .user, content: "Hi"))
        session.updateLastAssistantContent("Should not appear")
        XCTAssertNil(session.lastAssistantMessage)
    }

    func testReset() {
        session.addMessage(ChatMessage(role: .user, content: "Hi"))
        session.addMessage(ChatMessage(role: .assistant, content: "Hello"))
        session.audioData = Data([1, 2, 3])

        session.reset()

        XCTAssertTrue(session.messages.isEmpty)
        XCTAssertNil(session.audioData)
    }

    func testPrepareMessagesForLLM() {
        session.addMessage(ChatMessage(role: .user, content: "Translate this"))
        session.addMessage(ChatMessage(role: .assistant, content: "Here is the translation"))

        let budget = 10000
        let systemTokens = 100
        let messages = session.prepareMessagesForLLM(maxTokenBudget: budget, systemPromptTokens: systemTokens, isFirstVoiceTurn: false, answerQuestionsInFirstMessage: false)

        // System prompt + 2 messages
        XCTAssertEqual(messages.count, 3)
        XCTAssertEqual(messages[0].role, "system")
        XCTAssertEqual(messages[1].role, "user")
        XCTAssertEqual(messages[2].role, "assistant")
    }

    func testPrepareMessagesTranscriptionRoleMapsToUser() {
        session.addMessage(ChatMessage(role: .transcription, content: "Dictated text"))

        let messages = session.prepareMessagesForLLM(maxTokenBudget: 10000, systemPromptTokens: 50, isFirstVoiceTurn: false, answerQuestionsInFirstMessage: false)

        XCTAssertEqual(messages.count, 2) // system + transcription-as-user
        XCTAssertEqual(messages[1].role, "user")
        XCTAssertEqual(messages[1].content, "Dictated text")
    }

    func testContextTruncationDropsOldMessages() {
        // Create many messages to exceed budget
        for i in 0..<25 {
            let role: ChatMessageRole = i % 2 == 0 ? .user : .assistant
            let content = String(repeating: "A", count: 300) // ~100 tokens each
            session.addMessage(ChatMessage(role: role, content: content))
        }

        // Tight budget: only few messages should fit
        let budget = 500 // ~500 tokens total
        let systemTokens = 100
        // First voice turn: the session's own prompt is the system message
        let messages = session.prepareMessagesForLLM(maxTokenBudget: budget, systemPromptTokens: systemTokens, isFirstVoiceTurn: true, answerQuestionsInFirstMessage: false)

        // Should have system prompt + only last few messages
        XCTAssertTrue(messages.count < 25 + 1) // less than all + system
        XCTAssertEqual(messages[0].role, "system")

        // System prompt is always first
        XCTAssertTrue(messages[0].content.contains("test assistant"))
    }

    func testSystemPromptAlwaysPreserved() {
        for _ in 0..<10 {
            session.addMessage(ChatMessage(role: .user, content: String(repeating: "X", count: 600)))
            session.addMessage(ChatMessage(role: .assistant, content: String(repeating: "Y", count: 600)))
        }

        let messages = session.prepareMessagesForLLM(maxTokenBudget: 300, systemPromptTokens: 50, isFirstVoiceTurn: false, answerQuestionsInFirstMessage: false)

        XCTAssertFalse(messages.isEmpty)
        XCTAssertEqual(messages[0].role, "system")
    }
}

// MARK: - ChatSessionPayloadTests (013-T007, T013)

/// Tests for `ChatSession.prepareMessagesForLLM` covering:
///   - FR-003 / FR-003a / FR-004 — do-not-answer injection (CON-3..CON-4, CON-7)
///   - FR-005 — full session history is included for continuation messages
///   - FR-006 — edited content is read at call time (CON-5)
///   - FR-007 — pair truncation when budget is exceeded (CON-6, SC-008)
///   - INV-3..INV-5 — system always first, last is `user`, no orphan assistant at the head
final class ChatSessionPayloadTests: XCTestCase {

    private func makeSession(
        promptContent: String = "BasePrompt",
        voice: SupportedLanguage = .ru,
        text: SupportedLanguage = .ru,
        isSystem: Bool = false,
        systemId: String? = nil
    ) -> ChatSession {
        let prompt = SystemPrompt(
            name: "P",
            content: promptContent,
            isSystem: isSystem,
            systemId: systemId
        )
        return ChatSession(
            systemPrompt: prompt,
            voiceLanguage: voice,
            textLanguage: text
        )
    }

    // MARK: - First-voice-turn injection

    func testInjection_whenFirstVoiceTurnAndAnswerOff_addsDoNotAnswer() {
        let session = makeSession(voice: .ru)
        session.addMessage(ChatMessage(role: .transcription, content: "Hello?"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 1000,
            systemPromptTokens: 10,
            isFirstVoiceTurn: true,
            answerQuestionsInFirstMessage: false
        )

        let system = payload.first!
        XCTAssertEqual(system.role, "system")
        XCTAssertTrue(
            system.content.contains(DoNotAnswerInstruction.text),
            "Do-not-answer instruction must be injected"
        )
    }

    func testInjection_whenAnswerOn_doesNotAddInstruction() {
        let session = makeSession(voice: .ru)
        session.addMessage(ChatMessage(role: .transcription, content: "Hello?"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 1000,
            systemPromptTokens: 10,
            isFirstVoiceTurn: true,
            answerQuestionsInFirstMessage: true
        )
        XCTAssertTrue(payload.first!.content.contains(AnswerQuestionInstruction.text))
        XCTAssertFalse(payload.first!.content.contains(DoNotAnswerInstruction.text))
    }

    /// CON-4 / CON-7: subsequent voice turns must not re-inject the instruction.
    func testInjection_whenNotFirstVoiceTurn_doesNotAddInstruction() {
        let session = makeSession(voice: .en)
        session.addMessage(ChatMessage(role: .transcription, content: "anything"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 1000,
            systemPromptTokens: 10,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        XCTAssertFalse(payload.first!.content.contains("## Response Instruction"))
    }

    /// FR-005 refinement: continuation messages must NOT inherit the
    /// dictation-oriented system prompt — the user is chatting about the
    /// formatted output, not asking for more formatting. A minimal chat-mode
    /// system message replaces it.
    func testContinuation_dropsDictationPrompt_keepsChatMode() {
        // Session whose prompt content is a formatting instruction.
        let session = makeSession(
            promptContent: "Fix spelling errors and add punctuation. Return only the corrected text.",
            voice: .ru,
            text: .ru
        )
        session.addMessage(ChatMessage(role: .transcription, content: "Привет мир"))
        session.addMessage(ChatMessage(role: .assistant, content: "Привет, мир."))
        session.addMessage(ChatMessage(role: .user, content: "А что я хотел сказать?"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 10_000,
            systemPromptTokens: 0,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )

        let systemContent = payload.first!.content
        XCTAssertFalse(
            systemContent.contains("Fix spelling errors"),
            "Continuation must not re-apply the dictation prompt"
        )
        XCTAssertFalse(
            systemContent.contains("Return only the corrected text"),
            "Continuation must not re-apply the dictation prompt"
        )
        XCTAssertTrue(
            systemContent.localizedCaseInsensitiveContains("helpful assistant"),
            "Continuation system message should be a generic chat-mode hint"
        )
        XCTAssertFalse(systemContent.contains("## Response Instruction"))
        XCTAssertTrue(
            systemContent.hasSuffix(TranslateToTargetInstruction.text(for: .ru, allowAnswering: true)),
            "Continuation system message must still pin the response language"
        )
    }

    // MARK: - Invariants on payload structure

    func testInvariant_systemAlwaysFirst() {
        let session = makeSession()
        session.addMessage(ChatMessage(role: .user, content: "u1"))
        session.addMessage(ChatMessage(role: .assistant, content: "a1"))
        session.addMessage(ChatMessage(role: .user, content: "u2"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 10_000,
            systemPromptTokens: 5,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        XCTAssertEqual(payload.first?.role, "system")
    }

    func testInvariant_lastMessageIsUser() {
        let session = makeSession()
        session.addMessage(ChatMessage(role: .user, content: "u1"))
        session.addMessage(ChatMessage(role: .assistant, content: "a1"))
        session.addMessage(ChatMessage(role: .user, content: "u2"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 10_000,
            systemPromptTokens: 5,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        XCTAssertEqual(payload.last?.role, "user")
        XCTAssertEqual(payload.last?.content, "u2")
    }

    /// FR-005: full history is included when within budget.
    func testFullHistory_whenWithinBudget() {
        let session = makeSession()
        let texts = ["u1", "a1", "u2", "a2", "u3"]
        let roles: [ChatMessageRole] = [.user, .assistant, .user, .assistant, .user]
        for (text, role) in zip(texts, roles) {
            session.addMessage(ChatMessage(role: role, content: text))
        }

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 100_000,
            systemPromptTokens: 5,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        // 1 system + 5 history
        XCTAssertEqual(payload.count, 6)
        XCTAssertEqual(payload.dropFirst().map { $0.content }, texts)
    }

    // MARK: - Edited content

    /// FR-006: `prepareMessagesForLLM` reads current `message.content`, not a cached snapshot.
    func testEditedContent_isReflectedInPayload() {
        let session = makeSession()
        let user1 = ChatMessage(role: .user, content: "remember 42")
        session.addMessage(user1)
        session.addMessage(ChatMessage(role: .assistant, content: "ok"))
        session.addMessage(ChatMessage(role: .user, content: "what was it?"))

        // Simulate onConfirmEdit on user1.
        user1.content = "remember 99"

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 100_000,
            systemPromptTokens: 5,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        // First user message in payload is at index 1 (after system).
        XCTAssertEqual(payload[1].content, "remember 99", "Edited content must be sent in the payload (FR-006/SC-007)")
    }

    // MARK: - Pair truncation (T013)

    /// SC-008: budget pressure drops oldest user/assistant pairs while preserving
    /// system + the newest user. No middle / tail messages are removed.
    func testPairTruncation_keepsTailAndSystem() {
        let session = makeSession()
        // Build 3 user/assistant pairs + a new user message (very small content for predictable tokens).
        let pairs: [(ChatMessageRole, String)] = [
            (.user, "u1"), (.assistant, "a1"),
            (.user, "u2"), (.assistant, "a2"),
            (.user, "u3"), (.assistant, "a3"),
            (.user, "u4-new")
        ]
        for (role, content) in pairs {
            session.addMessage(ChatMessage(role: role, content: content))
        }
        // TokenEstimator is max(1, count / 3): "u4-new" costs 2, every other message 1,
        // so a budget of 4 keeps u4-new plus the u3/a3 pair and drops the two oldest pairs.
        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 4,
            systemPromptTokens: 0,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        XCTAssertEqual(payload.first?.role, "system")
        XCTAssertEqual(payload.dropFirst().map { $0.content }, ["u3", "a3", "u4-new"])
    }

    /// Edge case: even when only the new user message fits, the result is `[system, u-new]`.
    func testPairTruncation_extremelyTightBudget_keepsOnlySystemAndNewUser() {
        let session = makeSession()
        session.addMessage(ChatMessage(role: .user, content: "u1"))
        session.addMessage(ChatMessage(role: .assistant, content: "a1"))
        session.addMessage(ChatMessage(role: .user, content: "u2-new"))

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 3,             // ~1 message
            systemPromptTokens: 0,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        XCTAssertEqual(payload.first?.role, "system")
        XCTAssertEqual(payload.last?.content, "u2-new")
        XCTAssertFalse(payload.contains(where: { $0.content == "u1" }))
        XCTAssertFalse(payload.contains(where: { $0.content == "a1" }))
    }

    /// INV-5: an orphan assistant at the head of the selected window must be dropped.
    func testPairTruncation_dropsOrphanedAssistantAtHead() {
        let session = makeSession()
        // Force a scenario where after token-bounded selection from the tail, the
        // earliest element in `selected` is `assistant`. Use 2-token messages and a
        // budget that selects (u2-new, a1) — orphan a1 must be removed.
        //
        // History: u1, a1, u2-new   (3 messages)
        // Budget: enough for u2-new + a1 but NOT for u1 → window = [a1, u2-new]
        // After orphan trim: window = [u2-new]
        session.addMessage(ChatMessage(role: .user, content: "u1xxxxxxxx"))      // big
        session.addMessage(ChatMessage(role: .assistant, content: "a1"))         // small
        session.addMessage(ChatMessage(role: .user, content: "u2-new"))          // small

        let payload = session.prepareMessagesForLLM(
            maxTokenBudget: 5,
            systemPromptTokens: 0,
            isFirstVoiceTurn: false,
            answerQuestionsInFirstMessage: false
        )
        // System + (no orphan assistant) + u2-new
        XCTAssertEqual(payload.first?.role, "system")
        XCTAssertFalse(payload.contains(where: { $0.content == "a1" }), "Orphan assistant at the head must be removed")
        XCTAssertEqual(payload.last?.content, "u2-new")
    }
}
