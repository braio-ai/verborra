import Foundation

// MARK: - SensitiveMasker (T008)

/// Masks sensitive data before it is written to JSONL (FR-011, FR-016).
enum SensitiveMasker {

    /// Masks an API key: `sk-...XXXX` (the last 4 characters).
    /// Short keys (< 8 characters) → `***`.
    static func maskAPIKey(_ key: String) -> String {
        guard key.count >= 8 else { return "***" }
        let suffix = String(key.suffix(4))
        return "sk-...\(suffix)"
    }

    /// Masks recognized text: `[transcription:Nchars]` (length only).
    static func maskTranscription(_ text: String) -> String {
        "[transcription:\(text.count)chars]"
    }

    /// Describes an audio buffer without its content: metadata only.
    static func describeAudioBuffer(sampleCount: Int, format: String) -> String {
        "[audio:\(sampleCount)samples,\(format)]"
    }

    /// Masks request headers: removes the values of `Authorization` and `Bearer` credentials.
    static func maskHeaders(_ headers: [String: String]) -> [String: String] {
        var masked = headers
        for (key, value) in masked {
            let lowered = key.lowercased()
            if lowered == "authorization" || lowered == "x-api-key" || lowered == "xi-api-key" {
                if value.contains("sk-") || value.contains("Bearer") {
                    masked[key] = "Bearer \(maskAPIKey(value.replacingOccurrences(of: "Bearer ", with: "")))"
                } else {
                    masked[key] = "***"
                }
            }
        }
        return masked
    }

    /// Masks every `sk-…` key in free text as `sk-...XXXX` and every `Bearer <token>` as `Bearer ***` (issue #30).
    static func maskSecrets(_ text: String) -> String {
        var result = text.replacingOccurrences(
            of: #"Bearer\s+\S+"#, with: "Bearer ***", options: [.regularExpression, .caseInsensitive]
        )
        // Collect first, then replace: each match becomes the existing `sk-...XXXX` form.
        let keys = result.matches(of: #/sk-[A-Za-z0-9_\-]+/#).map { String($0.output) }
        for key in Set(keys) {
            result = result.replacingOccurrences(of: key, with: maskAPIKey(key))
        }
        return result
    }

    /// Replaces `/Users/<name>` with `~`, so a path carries no user name (issue #30).
    static func maskHomePaths(_ text: String) -> String {
        text.replacingOccurrences(of: #"/Users/[^/\s]+"#, with: "~", options: .regularExpression)
    }
}
