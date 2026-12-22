import Foundation
import XCTest
@testable import Verborra

// MARK: - APIErrorLogTests (issue #30)

final class APIErrorLogTests: XCTestCase {
    private static let quotaBody = Data(#"""
    {"error":{"message":"You exceeded your current quota for org-secret","type":"insufficient_quota","code":"insufficient_quota"}}
    """#.utf8)
    private static let spendLimitBody = Data(#"""
    {"error":{"message":"org-secret reached its limit","type":"insufficient_quota","code":"project_spend_limit_exceeded"}}
    """#.utf8)
    private static let rateLimitBody = Data(#"""
    {"error":{"message":"Rate limit reached for org-secret","type":"requests","code":"rate_limit_exceeded"}}
    """#.utf8)

    private static let regionBody = Data(#"""
    {"error":{"message":"Country not supported for org-secret","type":"request_forbidden","code":"unsupported_country_region_territory"}}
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

    private func stream() async {
        let service = StreamingFormattingService(
            apiKeyProvider: { "sk-test-key-12345678901234567890" }, session: session
        )
        do {
            for try await _ in service.streamFormat(
                text: "hello", systemPrompt: "Format", textLanguage: .en, model: .default
            ) {}
        } catch {}
    }

    func testRateLimitError_carriesOpenAICodeAndTypeWithoutTheMessage() async throws {
        let url = "https://api.openai.com/v1/chat/completions"
        MockURLProtocol.mockResponses = [(Self.rateLimitBody, response(429, url: url), nil)]
        await format()

        let entries = capture.entries.filter { $0.level == "ERROR" && $0.category == "api" }
        XCTAssertFalse(entries.isEmpty)
        for entry in entries {
            let parameters = try XCTUnwrap(entry.error?.parameters, entry.message)
            XCTAssertEqual(parameters["openaiCode"], "rate_limit_exceeded", entry.message)
            XCTAssertEqual(parameters["openaiType"], "requests", entry.message)
            XCTAssertNil(parameters["message"], entry.message)
        }
        let final = try XCTUnwrap(capture.entries("Chat Completions API error").last?.error?.parameters)
        XCTAssertEqual(final["status"], "429")
        XCTAssertEqual(final["attempt"], "3")
        XCTAssertEqual(final["model"], LLMModel.default.rawValue)
        XCTAssertNotNil(Int(final["elapsedMs"] ?? ""))
    }

    /// Issue #58: each service says once that the account is at its limit, and nothing OpenAI wrote about the account.
    func testAccountLimit_logsOneEntryInEveryService() async throws {
        let cases: [(body: Data, code: String, openaiCode: String)] = [
            (Self.quotaBody, "outOfCredit", "insufficient_quota"),
            (Self.spendLimitBody, "spendLimitReached", "project_spend_limit_exceeded")
        ]
        let services: [(call: () async -> Void, model: String)] = [
            (transcribe, STTModel.default.rawValue), (format, LLMModel.default.rawValue),
            (stream, LLMModel.default.rawValue)
        ]
        for (body, code, openaiCode) in cases {
            MockURLProtocol.mockResponses = [(body, response(429, url: "https://api.openai.com"), nil)]
            for (index, service) in services.enumerated() {
                let before = capture.entries.count
                await service.call()
                let errors = capture.entries.dropFirst(before).filter { $0.level == "ERROR" && $0.category == "api" }

                XCTAssertEqual(errors.map(\.message), ["OpenAI account limit"], "\(code) \(index)")
                let context = try XCTUnwrap(errors.first?.error)
                XCTAssertEqual(context.errorCode, code)
                let parameters = try XCTUnwrap(context.parameters)
                XCTAssertEqual(parameters["openaiCode"], openaiCode)
                XCTAssertEqual(parameters["status"], "429")
                XCTAssertEqual(parameters["model"], service.model)
                XCTAssertNil(parameters["message"])
                XCTAssertNil(parameters["body"])
                XCTAssertFalse(parameters.values.contains { $0.contains("org-secret") })
            }
        }
    }

    /// Issue #56: each service warns once that OpenAI blocks the region, and logs no error.
    func testRegionBlock_logsOneWarningInEveryService() async throws {
        let services: [(call: () async -> Void, model: String)] = [
            (transcribe, STTModel.default.rawValue), (format, LLMModel.default.rawValue),
            (stream, LLMModel.default.rawValue)
        ]
        MockURLProtocol.mockResponses = [(Self.regionBody, response(403, url: "https://api.openai.com"), nil)]
        for (index, service) in services.enumerated() {
            let before = capture.entries.count
            await service.call()
            let entries = capture.entries.dropFirst(before).filter { $0.category == "api" }

            XCTAssertFalse(entries.contains { $0.level == "ERROR" }, "\(index)")
            let warnings = entries.filter { $0.level == "WARN" }
            XCTAssertEqual(warnings.map(\.message), ["OpenAI region not supported"], "\(index)")
            XCTAssertEqual(warnings.first?.metadata, [
                "code": "regionNotSupported", "status": "403", "model": service.model,
                "openaiCode": "unsupported_country_region_territory", "openaiType": "request_forbidden"
            ], "\(index)")
        }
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
