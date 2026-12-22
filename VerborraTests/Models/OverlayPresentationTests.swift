import AppKit
import XCTest
@testable import Verborra

// MARK: - OverlayPresentationTests (issue #5)

/// What the floating window shows: one notice per error.
final class OverlayPresentationTests: XCTestCase {
    private typealias Action = OverlayNotice.Action

    private struct Row {
        let id: String
        let error: RecordingError?
        let symbol: String
        let hint: String?
        let action: Action?
        let tintsMicrophone: Bool
        var chatAction: Action?
        var chatHint: String??
    }

    private var l10n: LocalizationManager { LocalizationManager.shared }

    private var rows: [Row] {
        let copied = l10n.string("overlay.notice.copied.hint")
        return [
            Row(id: "E2", error: .microphonePermissionDenied, symbol: "mic.slash",
                hint: l10n.string("error.micPermissionDenied"), action: .openMicrophonePrivacy, tintsMicrophone: true,
                chatAction: .openMicrophonePrivacy),
            Row(id: "E3", error: .networkUnavailable, symbol: "exclamationmark.circle",
                hint: l10n.string("overlay.notice.noConnection.hint"), action: .retry, tintsMicrophone: false,
                chatAction: .dismiss, chatHint: .some(nil)),
            Row(id: "E4", error: .apiKeyNotConfigured, symbol: "key.slash",
                hint: l10n.string("error.apiKeyNotConfigured"), action: .openSettings, tintsMicrophone: false,
                chatAction: .openSettings),
            Row(id: "E5", error: .modelUnavailable(modelName: "gpt-x", kind: .text), symbol: "exclamationmark.circle",
                hint: l10n.string("error.modelUnavailable.text", args: "gpt-x"), action: .openSettings,
                tintsMicrophone: false, chatAction: .openSettings),
            Row(id: "E5", error: .modelUnavailable(modelName: "whisper-x", kind: .speechToText), symbol: "exclamationmark.circle",
                hint: l10n.string("error.modelUnavailable.stt", args: "whisper-x"), action: .openSettings,
                tintsMicrophone: false, chatAction: .openSettings),
            Row(id: "E6", error: .transcriptionFailed("Bad audio"), symbol: "exclamationmark.circle",
                hint: "Bad audio", action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E7", error: .formattingFailed("Bad reply"), symbol: "exclamationmark.circle",
                hint: "Bad reply", action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E8", error: .silenceDetected, symbol: "waveform.slash",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E8", error: .emptyTranscription, symbol: "waveform.slash",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E9", error: .recordingStartFailed(.timeout(step: "setup"), deviceName: "USB Mic"),
                symbol: "mic.badge.xmark", hint: "USB Mic (timeout: setup)", action: .retry, tintsMicrophone: false,
                chatAction: .dismiss),
            Row(id: "E10", error: .microphoneNotAvailable, symbol: "mic.slash",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E11", error: .deviceDisconnected("AirPods"), symbol: "cable.connector.slash",
                hint: "AirPods", action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E11", error: .deviceDisconnected(nil), symbol: "cable.connector.slash",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E12", error: .deviceFormatChanged("AirPods"), symbol: "mic.badge.xmark",
                hint: "AirPods", action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E13", error: .deviceUnavailable, symbol: "mic.slash",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E14", error: .deviceNotResponding, symbol: "mic.slash",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E15", error: .fileSizeLimitReached, symbol: "exclamationmark.circle",
                hint: l10n.string("overlay.notice.tooLarge.hint"), action: .retry, tintsMicrophone: false,
                chatAction: .dismiss),
            Row(id: "E16", error: .recordingTooLong, symbol: "exclamationmark.circle",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E17", error: .notRecording, symbol: "exclamationmark.circle",
                hint: nil, action: .retry, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "E18", error: .accessibilityNotGranted, symbol: "accessibility",
                hint: copied, action: .openAccessibilityPrivacy, tintsMicrophone: false,
                chatAction: .openAccessibilityPrivacy),
            Row(id: "E19", error: .pasteTargetUnavailable, symbol: "exclamationmark.circle",
                hint: copied, action: .dismiss, tintsMicrophone: false, chatAction: .dismiss),
            Row(id: "outOfCredit", error: .outOfCredit, symbol: "exclamationmark.circle",
                hint: l10n.string("error.outOfCredit"), action: .dismiss, tintsMicrophone: false,
                chatAction: .dismiss),
            Row(id: "spendLimitReached", error: .spendLimitReached, symbol: "exclamationmark.circle",
                hint: l10n.string("error.spendLimitReached"), action: .dismiss, tintsMicrophone: false,
                chatAction: .dismiss),
            Row(id: "regionNotSupported", error: .regionNotSupported, symbol: "exclamationmark.circle",
                hint: l10n.string("error.regionNotSupported"), action: .dismiss, tintsMicrophone: false,
                chatAction: .dismiss)
        ]
    }

    // MARK: - Notices

    func testEveryErrorHasItsNotice() throws {
        for row in rows {
            let notice = try XCTUnwrap(
                OverlayNotice.make(error: row.error, microphoneGranted: true, phase: .preProcessing), row.id
            )
            XCTAssertEqual(notice.symbol, row.symbol, row.id)
            XCTAssertEqual(notice.hint, row.hint, row.id)
            XCTAssertEqual(notice.action, row.action, row.id)
            XCTAssertEqual(notice.tintsMicrophone, row.tintsMicrophone, row.id)
            XCTAssertEqual(notice.fullMessage, row.error?.errorDescription, row.id)
            XCTAssertFalse(notice.title.isEmpty, row.id)
            XCTAssertNotNil(NSImage(systemSymbolName: notice.symbol, accessibilityDescription: nil), row.symbol)
        }
    }

    /// In the chat only the Settings actions stay; everything else is OK, and the network error has no hint there.
    func testChatPhaseActions() throws {
        for row in rows {
            let notice = try XCTUnwrap(
                OverlayNotice.make(error: row.error, microphoneGranted: true, phase: .postProcessing), row.id
            )
            XCTAssertEqual(notice.action, row.chatAction, row.id)
            XCTAssertEqual(notice.hint, row.chatHint ?? row.hint, row.id)
            XCTAssertEqual(notice.symbol, row.symbol, row.id)
        }
    }

    /// a missing microphone permission wins over any state.
    func testMissingMicrophonePermission() throws {
        for error in [nil, RecordingError.networkUnavailable] {
            let notice = try XCTUnwrap(OverlayNotice.make(error: error, microphoneGranted: false, phase: .preProcessing))
            XCTAssertEqual(notice.symbol, "mic.slash")
            XCTAssertEqual(notice.title, l10n.string("recording.noMicAccess.title"))
            XCTAssertEqual(notice.hint, l10n.string("recording.noMicAccess.description"))
            XCTAssertEqual(notice.action, .openSettings)
            XCTAssertTrue(notice.tintsMicrophone)
            XCTAssertEqual(notice.fullMessage, l10n.string("recording.noMicAccess.description"))
        }
        XCTAssertNil(OverlayNotice.make(error: nil, microphoneGranted: true, phase: .preProcessing))
    }

    func testActionTitles() {
        func title(_ action: Action) -> String? {
            OverlayNotice(symbol: "x", title: "t", hint: nil, fullMessage: "m", action: action, tintsMicrophone: false)
                .actionTitle
        }
        XCTAssertEqual(title(.openSettings), l10n.string("recording.noMicAccess.openSettings"))
        XCTAssertEqual(title(.openMicrophonePrivacy), l10n.string("recording.noMicAccess.openSettings"))
        XCTAssertEqual(title(.openAccessibilityPrivacy), l10n.string("recording.noMicAccess.openSettings"))
        XCTAssertEqual(title(.retry), l10n.string("recording.error.retry"))
        XCTAssertEqual(title(.dismiss), l10n.string("overlay.notice.ok"))
    }

    /// Every action has a short label (at most three words) and a symbol that exists.
    func testActionsAreShortWithASymbol() {
        let actions: [Action] = [.openSettings, .openMicrophonePrivacy, .openAccessibilityPrivacy, .retry, .dismiss]
        for action in actions {
            let notice = OverlayNotice(
                symbol: "x", title: "t", hint: nil, fullMessage: "m", action: action, tintsMicrophone: false
            )
            let words = notice.actionTitle?.split(separator: " ").count ?? 99
            XCTAssertLessThanOrEqual(words, 3, "\(action)")
            let symbol = notice.actionSymbol ?? ""
            XCTAssertNotNil(NSImage(systemSymbolName: symbol, accessibilityDescription: nil), "\(action): \(symbol)")
        }
    }

    /// Every title is translated: English has no Cyrillic, Russian has, neither is a raw key.
    func testTitlesAreLocalizedInEnglishAndRussian() throws {
        for language in [SupportedLanguage.en, .ru] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
            let manager = LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
            var errors: [RecordingError?] = rows.map(\.error)
            errors.append(nil)
            for error in errors {
                let notice = try XCTUnwrap(OverlayNotice.make(
                    error: error, microphoneGranted: error != nil, phase: .preProcessing, l10n: manager
                ))
                for text in [notice.title, notice.actionTitle].compactMap({ $0 }) {
                    XCTAssertFalse(text.hasPrefix("overlay."), text)
                    XCTAssertFalse(text.hasPrefix("error."), text)
                    XCTAssertFalse(text.hasPrefix("recording."), text)
                    XCTAssertEqual(hasCyrillic(text), language == .ru, "\(language): \(text)")
                }
            }
        }
    }

    /// Issues #58 and #56: the account and region notices are read in full, in every interface language and in both windows.
    func testAccountNoticesFitTheWindowAndThePill() throws {
        func width(_ text: String, _ size: CGFloat, _ weight: NSFont.Weight) -> CGFloat {
            (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: size, weight: weight)]).width
        }
        for language in [SupportedLanguage.en, .ru] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
            let manager = LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
            for (error, hintKey) in [
                (RecordingError.outOfCredit, "error.outOfCredit"), (.spendLimitReached, "error.spendLimitReached"),
                (.regionNotSupported, "error.regionNotSupported")
            ] {
                let notice = try XCTUnwrap(OverlayNotice.make(
                    error: error, microphoneGranted: true, phase: .preProcessing, l10n: manager
                ))
                let hint = manager.string(hintKey)
                XCTAssertNotEqual(hint, hintKey)
                XCTAssertEqual(hasCyrillic(hint), language == .ru, hint)

                // `OverlayNoticeRow`: paddings 16 and 14, the 32 pt slot, two gaps of 12, and the button with
                // paddings 10 and 12, a symbol of at most 16 pt and a gap of 5.
                let button = 10 + 16 + 5 + width(try XCTUnwrap(notice.actionTitle), 12.5, .semibold) + 12
                let room = OverlayLayout.compactSize.width - 16 - 14 - 32 - 2 * 12 - button
                XCTAssertLessThanOrEqual(width(notice.title, 13.5, .semibold), room, notice.title)
                XCTAssertLessThanOrEqual(width(hint, 12, .regular), room, hint)

                // `MiniPillView.noticeRow`: paddings of 14, the 20 pt slot and a gap of 10.
                let pillRoom = OverlayLayout.miniStatusWidth - 2 * 14 - 20 - 10
                XCTAssertLessThanOrEqual(width(notice.title, 12.5, .semibold), pillRoom, notice.title)
            }
        }
    }

    // MARK: - Status

    func testStatusForEveryState() {
        func status(_ state: RecordingState, granted: Bool = true) -> OverlayStatus {
            OverlayStatus.resolve(state: state, microphoneGranted: granted, phase: .preProcessing)
        }
        XCTAssertEqual(status(.idle), .ready)
        XCTAssertEqual(status(.starting(attempt: 2)), .starting)
        XCTAssertEqual(status(.recording(duration: 3, remaining: 57)), .recording)
        XCTAssertEqual(status(.transcribing), .transcribing)
        XCTAssertEqual(status(.formatting), .formatting)
        XCTAssertEqual(
            status(.error(.networkUnavailable)),
            .notice(OverlayNotice.make(error: .networkUnavailable, microphoneGranted: true, phase: .preProcessing)!)
        )
        XCTAssertEqual(
            status(.recording(duration: 1, remaining: 59), granted: false),
            .notice(OverlayNotice.make(error: nil, microphoneGranted: false, phase: .preProcessing)!)
        )
    }

    /// `state` changes ten times a second while recording; the status must not.
    func testRecordingTicksGiveTheSameStatus() {
        let first = OverlayStatus.resolve(
            state: .recording(duration: 1.1, remaining: 58.9), microphoneGranted: true, phase: .preProcessing
        )
        let second = OverlayStatus.resolve(
            state: .recording(duration: 1.2, remaining: 58.8), microphoneGranted: true, phase: .preProcessing
        )
        XCTAssertEqual(first, second)
    }

    func testAnnouncements() {
        XCTAssertNil(OverlayStatus.ready.announcement)
        XCTAssertEqual(OverlayStatus.starting.announcement, l10n.string("recording.starting"))
        XCTAssertEqual(OverlayStatus.recording.announcement, l10n.string("overlay.status.recording"))
        XCTAssertEqual(OverlayStatus.transcribing.announcement, l10n.string("recording.transcribing"))
        XCTAssertEqual(OverlayStatus.formatting.announcement, l10n.string("recording.formatting"))
        let notice = OverlayNotice.make(error: .silenceDetected, microphoneGranted: true, phase: .preProcessing)!
        XCTAssertEqual(OverlayStatus.notice(notice).announcement, notice.title)
        XCTAssertNotEqual(l10n.string("overlay.status.recording"), "overlay.status.recording")
    }

    // MARK: - Primary action

    private func primary(
        phase: WindowPhase = .preProcessing,
        _ state: RecordingState = .idle,
        input: InputRecordingState = .idle,
        streaming: Bool = false
    ) -> OverlayPrimaryAction {
        OverlayPrimaryAction.resolve(phase: phase, state: state, input: input, isAssistantStreaming: streaming)
    }

    /// Issue #28: Done is the only primary action before processing; it works only while recording.
    func testPrimaryActionBeforeProcessing() {
        XCTAssertEqual(primary(.idle), .done(enabled: false))
        XCTAssertEqual(primary(.starting(attempt: 1)), .done(enabled: false))
        XCTAssertEqual(primary(.starting(attempt: 2)), .done(enabled: false))
        XCTAssertEqual(primary(.recording(duration: 1, remaining: 59)), .done(enabled: true))
        XCTAssertEqual(primary(.transcribing), .cancelProcessing)
        XCTAssertEqual(primary(.formatting), .cancelProcessing)
        XCTAssertEqual(primary(.error(.networkUnavailable)), .done(enabled: false))
    }

    /// Issue #28: connecting, Ready and recording are one row, so nothing swaps when recording begins.
    func testConnectingReadyAndRecordingShareOneRow() {
        let ready = RecordingView.rowKey(for: .ready)
        XCTAssertEqual(RecordingView.rowKey(for: .starting), ready)
        XCTAssertEqual(RecordingView.rowKey(for: .recording), ready)
        XCTAssertNotEqual(RecordingView.rowKey(for: .transcribing), ready)
        let notice = OverlayNotice.make(error: .silenceDetected, microphoneGranted: true, phase: .preProcessing)!
        XCTAssertNotEqual(RecordingView.rowKey(for: .notice(notice)), ready)
    }

    func testPrimaryActionInTheChat() {
        XCTAssertEqual(primary(phase: .postProcessing), .continueRecording(enabled: true))
        XCTAssertEqual(primary(phase: .postProcessing, streaming: true), .continueRecording(enabled: false))
        XCTAssertEqual(
            primary(phase: .postProcessing, input: .recording(duration: 1, remaining: 59)), .doneInput
        )
        XCTAssertEqual(primary(phase: .postProcessing, input: .processing), .busy)
    }

    private func hasCyrillic(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x0400...0x04FF).contains($0.value) }
    }
}
