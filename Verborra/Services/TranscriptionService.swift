import Foundation

// MARK: - TranscriptionServiceProtocol

protocol TranscriptionServiceProtocol {
    func transcribe(audioData: Data, language: SupportedLanguage?, model: STTModel) async throws -> String
}

// MARK: - TranscriptionService

final class TranscriptionService: TranscriptionServiceProtocol, STTServiceProtocol {
    private let apiKeyProvider: () -> String
    private let session: URLSession
    private let baseURL = "https://api.openai.com/v1/audio/transcriptions"
    private let maxRetries = 3
    private let log = DiagnosticLogger.logger(for: .api)

    init(apiKeyProvider: @escaping () -> String, session: URLSession = .shared) {
        self.apiKeyProvider = apiKeyProvider
        self.session = session
    }

    // STTServiceProtocol conformance (uses default STT model)
    func transcribe(audioData: Data, language: SupportedLanguage) async throws -> String {
        try await transcribe(audioData: audioData, language: language, model: .default)
    }

    func transcribe(audioData: Data, language: SupportedLanguage?, model: STTModel) async throws -> String {
        // INFO — request start
        log.info("Transcription API request", metadata: [
            "url": baseURL,
            "method": "POST",
            "payloadSize": "\(audioData.count) bytes",
            "model": model.rawValue,
            "language": language?.apiCode ?? "auto"
        ])
        let requestStart = Date()

        let apiKey = apiKeyProvider()
        guard !apiKey.isEmpty else {
            log.error("API key not configured", errorCode: "apiKeyNotConfigured")
            throw RecordingError.apiKeyNotConfigured
        }

        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60

        var body = Data()

        // file field
        body.appendMultipart(boundary: boundary, name: "file", filename: "audio.wav", mimeType: "audio/wav", data: audioData)

        // model field
        body.appendMultipart(boundary: boundary, name: "model", value: model.rawValue)

        // Language field: name depends on the model
        let languageFieldName: String
        switch model.languageField {
        case .singular: languageFieldName = "language"
        case .languagesArray: languageFieldName = "languages[]"
        }
        if let language {
            body.appendMultipart(boundary: boundary, name: languageFieldName, value: language.apiCode)
        }

        // response_format
        body.appendMultipart(boundary: boundary, name: "response_format", value: "json")

        body.append(Data("--\(boundary)--\r\n".utf8))
        request.httpBody = body

        // DEBUG — request headers and parameters
        log.debug("Transcription API request details", metadata: [
            "headers": SensitiveMasker.maskHeaders(request.allHTTPHeaderFields ?? [:]).description,
            "model": model.rawValue,
            "language": language?.apiCode ?? "auto",
            "languageField": languageFieldName,
            "responseFormat": "json",
            "audioSize": "\(audioData.count) bytes"
        ])

        let result = try await performWithRetry(request: request, model: model)
        let elapsed = Date().timeIntervalSince(requestStart)
        log.info("Transcription API response", metadata: [
            "status": "200",
            "elapsed": String(format: "%.2fs", elapsed),
            "resultLength": "\(result.count) chars"
        ])
        log.debug("Transcription API response body", metadata: [
            "transcription": String(result.prefix(500))
        ])
        return result
    }

    private func performWithRetry(request: URLRequest, model: STTModel) async throws -> String {
        var lastError: Error = RecordingError.transcriptionFailed("Unknown error")
        let startedAt = Date()
        // Issue #30: one ERROR for the final failure, with numbers only.
        func logFailure(_ details: [String: String], attempt: Int) {
            log.error(
                "Transcription API error",
                parameters: details.merging([
                    "attempt": "\(attempt)",
                    "model": model.rawValue,
                    "elapsedMs": "\(Int(Date().timeIntervalSince(startedAt) * 1000))"
                ]) { old, _ in old },
                errorCode: details["status"] ?? details["urlErrorCode"] ?? details["errorCode"]
            )
        }
        var lastFailure: [String: String] = [:]
        var cancelled = false

        for attempt in 0..<maxRetries {
            do {
                let (data, response) = try await session.data(for: request)
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw RecordingError.transcriptionFailed("Invalid response")
                }

                switch httpResponse.statusCode {
                case 200:
                    return try parseResponse(data)
                case 401:
                    throw RecordingError.apiKeyNotConfigured
                case 400:
                    // Don't retry on 400 (client error)
                    let message = String(data: data, encoding: .utf8) ?? "Bad request"
                    try throwIfModelUnavailable(status: 400, body: message, model: model)
                    logFailure(
                        ["status": "400"].merging(RecordingError.openAIReportParameters(in: message)) { old, _ in old },
                        attempt: attempt + 1
                    )
                    throw RecordingError.transcriptionFailed(message)
                case 413:
                    logFailure(["status": "413"], attempt: attempt + 1)
                    throw RecordingError.fileSizeLimitReached
                case 429, 500...599:
                    let body = String(data: data, encoding: .utf8) ?? ""
                    if let error = RecordingError.accountLimit(status: httpResponse.statusCode, body: body) {
                        log.error(
                            "OpenAI account limit",
                            parameters: ["model": model.rawValue, "status": "\(httpResponse.statusCode)"]
                                .merging(RecordingError.openAIReportParameters(in: body)) { old, _ in old },
                            errorCode: error.reportCode
                        )
                        throw error
                    }
                    lastError = RecordingError.transcriptionFailed("Server error: \(httpResponse.statusCode)")
                    lastFailure = ["status": "\(httpResponse.statusCode)"].merging(
                        RecordingError.openAIReportParameters(in: body)
                    ) { old, _ in old }
                    if attempt < maxRetries - 1 {
                        let delay = pow(2.0, Double(attempt))
                        try await Task.sleep(for: .seconds(delay))
                    }
                    continue
                default:
                    let message = String(data: data, encoding: .utf8) ?? "Status \(httpResponse.statusCode)"
                    try throwIfModelUnavailable(status: httpResponse.statusCode, body: message, model: model)
                    if RecordingError.isRegionNotSupported(status: httpResponse.statusCode, body: message) {
                        let error = RecordingError.regionNotSupported
                        log.warn(
                            "OpenAI region not supported",
                            metadata: ["code": error.reportCode, "model": model.rawValue, "status": "\(httpResponse.statusCode)"]
                                .merging(RecordingError.openAIReportParameters(in: message)) { old, _ in old }
                        )
                        throw error
                    }
                    logFailure(
                        ["status": "\(httpResponse.statusCode)"]
                            .merging(RecordingError.openAIReportParameters(in: message)) { old, _ in old },
                        attempt: attempt + 1
                    )
                    throw RecordingError.transcriptionFailed(message)
                }
            } catch let error as RecordingError {
                // Retryable statuses (429, 5xx) `continue` above; any RecordingError thrown
                // inside the loop (400, 401, 413, silence, bad response) is final.
                throw error
            } catch let error as URLError where error.code == .notConnectedToInternet || error.code == .networkConnectionLost {
                throw RecordingError.networkUnavailable
            } catch {
                lastError = RecordingError.transcriptionFailed(error.localizedDescription)
                lastFailure = FormattingService.failureParameters(error)
                cancelled = FormattingService.isCancellation(error)
            }
        }

        // A request the user cancelled (Cancel, Esc, closing the window) is not a failure.
        if !cancelled {
            logFailure(lastFailure, attempt: maxRetries)
        }
        throw lastError
    }

    /// The model isn't available — say so, never fall back to another model.
    private func throwIfModelUnavailable(status: Int, body: String, model: STTModel) throws {
        guard RecordingError.isModelUnavailable(status: status, body: body) else { return }
        let openAIError = RecordingError.openAIError(in: body)
        log.error(
            "Model unavailable",
            parameters: [
                "method": "transcribe",
                "model": model.rawValue,
                "status": "\(status)",
                "message": String((openAIError.message ?? body).prefix(500))
            ].merging(RecordingError.openAIReportParameters(in: body)) { old, _ in old },
            errorCode: openAIError.code ?? "\(status)"
        )
        throw RecordingError.modelUnavailable(modelName: model.displayName, kind: .speechToText)
    }

    private func parseResponse(_ data: Data) throws -> String {
        struct TranscriptionResponse: Decodable {
            let text: String
        }
        let response = try JSONDecoder().decode(TranscriptionResponse.self, from: data)
        guard !response.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw RecordingError.silenceDetected
        }
        return response.text
    }
}

// MARK: - Data + Multipart

private extension Data {
    mutating func appendMultipart(boundary: String, name: String, filename: String, mimeType: String, data: Data) {
        append(Data("--\(boundary)\r\n".utf8))
        append(Data("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\n".utf8))
        append(Data("Content-Type: \(mimeType)\r\n\r\n".utf8))
        append(data)
        append(Data("\r\n".utf8))
    }

    mutating func appendMultipart(boundary: String, name: String, value: String) {
        append(Data("--\(boundary)\r\n".utf8))
        append(Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
        append(Data("\(value)\r\n".utf8))
    }
}
