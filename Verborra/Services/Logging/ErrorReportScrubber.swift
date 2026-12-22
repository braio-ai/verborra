import Foundation

// MARK: - ReportPayload (issue #30)

/// What one log entry may send to the error reporter: allow-listed, cleaned values only.
struct ReportPayload: Equatable, Sendable {
    enum Level: String, Sendable {
        case error, warning, info
    }

    enum Kind: Equatable, Sendable {
        case event(level: Level)
        case breadcrumb(level: Level)
    }

    var kind: Kind
    var category: String
    var message: String
    var errorCode: String?
    var data: [String: String]
    var fingerprint: [String]
}

// MARK: - ErrorReportScrubber (issue #30)

/// Turns a `LogEntry` into a `ReportPayload`. Fails closed: a metadata key is sent only when it is allow-listed,
/// and free text loses the redaction list, API keys, bearer tokens and home paths and is cut to `textLimit`.
struct ErrorReportScrubber: Sendable {
    /// Limit `report-free-text-cap`.
    static let textLimit = 160

    static let allowedKeys: Set<String> = [
        "step", "attempt", "attempts", "outcome", "status", "statusBefore", "model", "mode", "origin", "selection",
        "bluetooth", "warm", "transport", "family", "mechanism", "hotkey", "method", "kind", "trigger", "context",
        "decision", "result", "generation", "language", "source", "granted", "valid", "enabled", "userInitiated",
        "version", "versions", "code", "domain", "stage", "requested", "open", "payloadSize", "textLength",
        "resultLength", "elapsed", "duration", "count", "keys", "entriesCount", "inputChannels", "outputChannels",
        "urlErrorCode", "openaiCode", "openaiType"
    ]

    /// Allow-listed keys whose values are free text; every kept value is cleaned anyway.
    static let freeTextKeys: Set<String> = ["reason", "error"]

    /// Keys allowed only in one category: `from`/`to` are status words in `permissions`, but setting values elsewhere.
    /// In `update` the host is the one that serves the app's own feed or archive.
    static let extraKeysByCategory: [String: Set<String>] = [
        LogCategory.permissions.rawValue: ["from", "to"],
        LogCategory.update.rawValue: ["underlyingDomain", "underlyingCode", "host"]
    ]

    /// The user's situation, not a defect: sent as a breadcrumb, never as an event.
    static let breadcrumbOnlyCodes: Set<String> = [
        "apiKeyNotConfigured", "microphonePermissionDenied", "accessibilityNotGranted", "silenceDetected",
        "emptyTranscription", "networkUnavailable", "recordingTooLong", "fileSizeLimitReached", "401",
        "outOfCredit", "spendLimitReached", "regionNotSupported"
    ]

    private let redactions: @Sendable () -> [String]

    init(redactions: @escaping @Sendable () -> [String]) {
        self.redactions = redactions
    }

    func payload(for entry: LogEntry) -> ReportPayload? {
        let kind: ReportPayload.Kind
        switch entry.level {
        case "ERROR":
            let code = entry.error?.errorCode ?? ""
            kind = Self.breadcrumbOnlyCodes.contains(code) ? .breadcrumb(level: .error) : .event(level: .error)
        case "WARN":
            kind = .breadcrumb(level: .warning)
        case "INFO":
            kind = .breadcrumb(level: .info)
        default:
            return nil  // DEBUG entries hold transcript, prompt and payload prefixes: they never leave the Mac.
        }

        let extraKeys = Self.extraKeysByCategory[entry.category] ?? []
        var data: [String: String] = [:]
        for (key, value) in entry.error?.parameters ?? entry.metadata ?? [:]
        where Self.isAllowed(key) || Self.freeTextKeys.contains(key) || extraKeys.contains(key) {
            data[key] = clean(value, limit: Self.textLimit)
        }
        if let context = entry.error {
            data["method"] = clean(context.method, limit: Self.textLimit)
            // `activeDevice` is a device name, so it is never sent.
            if let state = context.state {
                data["recordingStatus"] = clean(state.recordingStatus, limit: Self.textLimit)
                if let duration = state.recordingDuration { data["recordingDuration"] = String(duration) }
                if let operation = state.currentOperation {
                    data["currentOperation"] = clean(operation, limit: Self.textLimit)
                }
            }
        }

        let message = clean(entry.message, limit: Self.textLimit)
        let errorCode = entry.error?.errorCode.map { clean($0, limit: Self.textLimit) }
        let stableText = (errorCode ?? message).filter { !$0.isNumber }
        var fingerprint = [entry.category, stableText]
        // A code made of digits only (HTTP status, URL error) says nothing once the digits go.
        if !stableText.contains(where: \.isLetter) {
            fingerprint.append(message.filter { !$0.isNumber })
        }
        return ReportPayload(
            kind: kind,
            category: entry.category,
            message: message,
            errorCode: errorCode,
            data: data,
            fingerprint: fingerprint
        )
    }

    /// Redaction list → `<redacted>`, then API keys, bearer tokens and home paths, then the length cut.
    func clean(_ text: String, limit: Int) -> String {
        var result = text
        // Longest first, so a full name is replaced before the user name inside it. Very short values
        // would redact ordinary words; home paths are still masked below.
        for value in redactions().filter({ $0.count >= 3 }).sorted(by: { $0.count > $1.count }) {
            result = result.replacingOccurrences(of: value, with: "<redacted>", options: .caseInsensitive)
        }
        result = SensitiveMasker.maskHomePaths(SensitiveMasker.maskSecrets(result))
        return String(result.prefix(limit))
    }

    private static func isAllowed(_ key: String) -> Bool {
        allowedKeys.contains(key) || key.hasSuffix("Ms") || key.hasSuffix("_ms") || key.hasSuffix("Rate")
    }
}
