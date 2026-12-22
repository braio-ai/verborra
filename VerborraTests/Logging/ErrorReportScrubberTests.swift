import Foundation
import Testing
@testable import Verborra

// MARK: - ErrorReportScrubberTests (issue #30)

struct ErrorReportScrubberTests {
    private static let apiKey = "sk-proj-AbCdEfGhIjKlMnOpQrStUvWx9876"
    private static let bearer = "Bearer tok_SecretBearerValue123"
    private static let transcript = "please buy milk and call my sister tomorrow"
    private static let prompt = "You are a careful editor of legal texts"
    private static let vocabularyWord = "Zyxwvutopia"
    private static let clipboard = "clipboard secret payload"
    private static let selectedText = "selected paragraph text"
    private static let deviceName = "Someone's AirPods Pro"
    private static let deviceUID = "AA-BB-CC-DD-EE-FF:input"
    private static let userName = "someoneuser"
    private static let homePath = "/Users/someoneuser/Library/Application Support/Verborra/prompts.json"
    private static let openAIBody = #"{"error":{"message":"quota exceeded for org-123"}}"#
    private static let targetApp = "com.example.SecretEditor"
    private static let xiKey = "xi-0123456789abcdef0123456789abcdef"

    private static let planted = [
        apiKey, "tok_SecretBearerValue123", transcript, prompt, vocabularyWord, clipboard, selectedText,
        deviceName, deviceUID, userName, "/Users/someoneuser", openAIBody, targetApp, xiKey
    ]

    private let scrubber = ErrorReportScrubber(redactions: { [deviceName, userName] })

    private func errorEntry(
        category: LogCategory = .audio,
        message: String = "Audio setup failed",
        parameters: [String: String]?,
        errorCode: String? = "engineStartFailed",
        activeDevice: String? = nil
    ) -> LogEntry {
        let context = ErrorContext(
            description: message,
            method: "startRecording()",
            parameters: parameters,
            errorCode: errorCode,
            state: AppState(
                activeDevice: activeDevice,
                recordingStatus: "recording",
                recordingDuration: 1.5,
                currentOperation: "start"
            ),
            breadcrumbs: []
        )
        return LogEntry(level: .error, category: category, sessionId: "s", message: message, error: context)
    }

    /// Every string the payload would send, in one text.
    private func allText(_ payload: ReportPayload) -> String {
        ([payload.category, payload.message, payload.errorCode ?? ""]
            + payload.data.keys + payload.data.values + payload.fingerprint).joined(separator: "\n")
    }

    @Test func poisonedEntry_sendsNoneOfThePlantedStrings() throws {
        let entry = errorEntry(
            message: "Audio setup failed for \(Self.userName) with \(Self.deviceName)",
            parameters: [
                "transcription": Self.transcript,
                "systemPrompt": Self.prompt,
                "targetWord": Self.vocabularyWord,
                "clipboard": Self.clipboard,
                "selectedText": Self.selectedText,
                "deviceName": Self.deviceName,
                "deviceID": Self.deviceUID,
                "body": Self.openAIBody,
                "targetApp": Self.targetApp,
                "headers": "xi-api-key: \(Self.xiKey)",
                "reason": "device \(Self.deviceName) failed, auth \(Self.bearer)",
                "error": "Incorrect API key provided: \(Self.apiKey) at \(Self.homePath)",
                "step": "start"
            ],
            errorCode: "fileWriteError \(Self.homePath)",
            activeDevice: Self.deviceName
        )
        let payload = try #require(scrubber.payload(for: entry))
        let text = allText(payload)
        for secret in Self.planted {
            #expect(!text.contains(secret), "leaked: \(secret)")
        }
        #expect(payload.data["step"] == "start")
        #expect(payload.data["reason"]?.contains("<redacted>") == true)
        #expect(payload.data["error"]?.contains("~/Library") == true)
        #expect(payload.data["recordingStatus"] == "recording")
        #expect(payload.kind == .event(level: .error))
    }

    @Test func unknownKey_isDropped() throws {
        let entry = LogEntry(level: .info, category: .audio, sessionId: "s", message: "m",
                             metadata: ["brandNewKey": "value", "step": "prepare"])
        let payload = try #require(scrubber.payload(for: entry))
        #expect(payload.data == ["step": "prepare"])
        #expect(payload.kind == .breadcrumb(level: .info))
    }

    @Test func allowListedKeys_survive() throws {
        let entry = errorEntry(parameters: [
            "step": "installTap", "status": "500", "model": "gpt-4o-transcribe",
            "totalMs": "812", "nodeSampleRate": "48000", "bt_ms": "5"
        ])
        let payload = try #require(scrubber.payload(for: entry))
        #expect(payload.data["step"] == "installTap")
        #expect(payload.data["status"] == "500")
        #expect(payload.data["model"] == "gpt-4o-transcribe")
        #expect(payload.data["totalMs"] == "812")
        #expect(payload.data["nodeSampleRate"] == "48000")
        #expect(payload.data["bt_ms"] == "5")
    }

    @Test func freeText_isCleanedAndCut() throws {
        let long = String(repeating: "x", count: 400)
        let entry = errorEntry(parameters: ["reason": long, "error": "at \(Self.homePath)"])
        let payload = try #require(scrubber.payload(for: entry))
        #expect(payload.data["reason"]?.count == 160)
        #expect(payload.data["error"] == "at ~/Library/Application Support/Verborra/prompts.json")
    }

    @Test func fromAndTo_surviveOnlyInPermissions() throws {
        let metadata = ["from": "denied", "to": "granted"]
        let permissions = LogEntry(level: .info, category: .permissions, sessionId: "s", message: "m", metadata: metadata)
        let settings = LogEntry(level: .info, category: .settings, sessionId: "s", message: "m", metadata: metadata)
        #expect(try #require(scrubber.payload(for: permissions)).data == metadata)
        #expect(try #require(scrubber.payload(for: settings)).data.isEmpty)
    }

    /// Issue #57: an aborted update names its cause and host, never the text that holds the full URL.
    @Test func abortCause_survivesOnlyInUpdate() throws {
        let sent = ["underlyingDomain": "NSURLErrorDomain", "underlyingCode": "-1009", "host": "example.com"]
        let details = sent.merging(["underlyingDescription": "https://example.com/a failed"]) { $1 }

        let error = try #require(scrubber.payload(for: errorEntry(category: .update, parameters: details)))
        #expect(error.kind == .event(level: .error))
        #expect(error.data.filter { details.keys.contains($0.key) } == sent)

        let warning = try #require(scrubber.payload(for: LogEntry(
            severityLabel: "WARN", category: .update, sessionId: "s", message: "Update aborted", metadata: details
        )))
        #expect(warning.kind == .breadcrumb(level: .warning))
        #expect(warning.data == sent)

        let audio = try #require(scrubber.payload(for: errorEntry(category: .audio, parameters: details)))
        #expect(audio.data.keys.allSatisfy { !details.keys.contains($0) })
    }

    @Test func debugEntry_givesNil() {
        let entry = LogEntry(level: .debug, category: .api, sessionId: "s", message: Self.transcript)
        #expect(scrubber.payload(for: entry) == nil)
    }

    @Test func warnEntry_isWarningBreadcrumb() throws {
        let entry = LogEntry(severityLabel: "WARN", category: .watchdog, sessionId: "s",
                             message: "Main thread unresponsive", metadata: ["stallMs": "2100"])
        let payload = try #require(scrubber.payload(for: entry))
        #expect(payload.kind == .breadcrumb(level: .warning))
        #expect(payload.data == ["stallMs": "2100"])
    }

    @Test func expectedConditionCode_isErrorBreadcrumb() throws {
        let payload = try #require(scrubber.payload(for: errorEntry(parameters: nil, errorCode: "silenceDetected")))
        #expect(payload.kind == .breadcrumb(level: .error))
    }

    /// Issue #58: an account without credit is the user's situation, not a defect.
    @Test(arguments: ["outOfCredit", "spendLimitReached"])
    func accountLimitCode_isErrorBreadcrumb(code: String) throws {
        let payload = try #require(scrubber.payload(for: errorEntry(parameters: nil, errorCode: code)))
        #expect(payload.kind == .breadcrumb(level: .error))
    }

    /// Issue #56: a region OpenAI does not serve is the user's situation, not a defect.
    @Test func regionCode_isErrorBreadcrumb() throws {
        let payload = try #require(scrubber.payload(for: errorEntry(parameters: nil, errorCode: "regionNotSupported")))
        #expect(payload.kind == .breadcrumb(level: .error))
    }

    @Test func fingerprint_hasNoNumbers() throws {
        let withCode = try #require(scrubber.payload(for: errorEntry(parameters: nil, errorCode: "OSStatus:-50")))
        #expect(withCode.fingerprint == ["audio", "OSStatus:-"])
        let noCode = try #require(scrubber.payload(for: errorEntry(
            message: "Failed after 3 attempts", parameters: nil, errorCode: nil
        )))
        #expect(noCode.fingerprint == ["audio", "Failed after  attempts"])
    }

    @Test func numericCode_addsTheMessageToTheFingerprint() throws {
        func fingerprint(_ message: String, _ code: String) throws -> [String] {
            try #require(scrubber.payload(for: errorEntry(
                category: .api, message: message, parameters: nil, errorCode: code
            ))).fingerprint
        }
        let transcription500 = try fingerprint("Transcription API error", "500")
        #expect(transcription500 != (try fingerprint("Chat Completions API error", "429")))
        #expect(transcription500 == (try fingerprint("Transcription API error", "502")))
        #expect(transcription500.joined().allSatisfy { !$0.isNumber })
    }

    @Test func maskSecrets_masksKeysAndBearerTokens() {
        let masked = SensitiveMasker.maskSecrets("key \(Self.apiKey) and \(Self.bearer) end")
        #expect(masked == "key sk-...9876 and Bearer *** end")
    }

    @Test func maskHomePaths_replacesUserFolder() {
        #expect(SensitiveMasker.maskHomePaths("open \(Self.homePath)") ==
            "open ~/Library/Application Support/Verborra/prompts.json")
    }

    @Test func maskHeaders_masksElevenLabsKey() {
        let masked = SensitiveMasker.maskHeaders(["xi-api-key": Self.xiKey, "Accept": "json"])
        #expect(masked["xi-api-key"] == "***")
        #expect(masked["Accept"] == "json")
    }
}
