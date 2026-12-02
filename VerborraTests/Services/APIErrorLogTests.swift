import Foundation
import XCTest
@testable import Verborra

// MARK: - APIErrorLogTests (issue #30, A16)

final class APIErrorLogTests: XCTestCase {
    private static let quotaBody = Data(#"""
    {"error":{"message":"You exceeded your current quota for org-secret","type":"insufficient_quota","code":"insufficient_quota"}}
    """#.utf8)

    private var session: URLSession!
    private var capture: LogCapture!
    private var restoreLogger: (() -> Void)?

    override func setUp() {
        super.setUp()
        MockURLProtocol.reset()
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        session = URLSession(configuration: config)
        capture = LogCapture()
        restoreLogger = capture.install()
    }

    override func tearDown() {
        restoreLogger?()
        MockURLProtocol.reset()
        super.tearDown()
    }

    private func response(_ status: Int, url: String) -> HTTPURLResponse {
        HTTPURLResponse(url: URL(string: url)!, statusCode: status, httpVersion: nil, headerFields: nil)!
    }

    private func transcribe() async {
        let service = TranscriptionService(apiKeyProvider: { "sk-test-key-12345678901234567890" }, session: session)
        _ = try? await service.transcribe(audioData: Data([1, 2, 3]), language: .en, model: .default)
    }

    private func format() async {
        let service = FormattingService(apiKeyProvider: { "sk-test-key-12345678901234567890" }, session: session)
        _ = try? await service.format(text: "hello", systemPrompt: "Format", textLanguage: .en, model: .default)
    }

    func testQuotaError_carriesOpenAICodeAndTypeWithoutTheMessage() async throws {
        let url = "https://api.openai.com/v1/chat/completions"
        MockURLProtocol.mockResponses = [(Self.quotaBody, response(429, url: url), nil)]
        await format()

        let entries = capture.entries.filter { $0.level == "ERROR" && $0.category == "api" }
        XCTAssertFalse(entries.isEmpty)
        for entry in entries {
            let parameters = try XCTUnwrap(entry.error?.parameters, entry.message)
            XCTAssertEqual(parameters["openaiCode"], "insufficient_quota", entry.message)
            XCTAssertEqual(parameters["openaiType"], "insufficient_quota", entry.message)
            XCTAssertNil(parameters["message"], entry.message)
        }
        let final = try XCTUnwrap(capture.entries("Chat Completions API error").last?.error?.parameters)
        XCTAssertEqual(final["status"], "429")
        XCTAssertEqual(final["attempt"], "3")
        XCTAssertEqual(final["model"], LLMModel.default.rawValue)
        XCTAssertNotNil(Int(final["elapsedMs"] ?? ""))
    }

    func testThree500s_giveOneFinalTranscriptionError() async throws {
        let url = "https://api.openai.com/v1/audio/transcriptions"
        MockURLProtocol.mockResponses = [(Data("oops".utf8), response(500, url: url), nil)]
        await transcribe()

        let finals = capture.entries("Transcription API error")
        XCTAssertEqual(finals.count, 1)
        let parameters = try XCTUnwrap(finals.first?.error?.parameters)
        XCTAssertEqual(parameters["status"], "500")
        XCTAssertEqual(parameters["attempt"], "3")
        XCTAssertEqual(parameters["model"], STTModel.default.rawValue)
        XCTAssertNotNil(Int(parameters["elapsedMs"] ?? ""))
        XCTAssertEqual(finals.first?.error?.errorCode, "500")
    }

    func testTimeout_givesURLErrorCode() async throws {
        let url = "https://api.openai.com/v1/audio/transcriptions"
        MockURLProtocol.mockResponses = [(Data(), response(200, url: url), URLError(.timedOut))]
        await transcribe()

        let parameters = try XCTUnwrap(capture.entries("Transcription API error").last?.error?.parameters)
        XCTAssertEqual(parameters["urlErrorCode"], "-1001")
        XCTAssertEqual(parameters["attempt"], "3")
        XCTAssertNil(parameters["status"])
    }

    func testCancelledRequest_logsNoFinalAPIError() async throws {
        let url = "https://api.openai.com/v1/audio/transcriptions"
        MockURLProtocol.mockResponses = [(Data(), response(200, url: url), URLError(.cancelled))]
        await transcribe()
        await format()

        XCTAssertTrue(capture.entries("Transcription API error").isEmpty)
        XCTAssertTrue(capture.entries("Chat Completions API error").isEmpty)
    }
}
