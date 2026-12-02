import XCTest
@testable import Verborra

// MARK: - AnalyticsEventTests (issue #31, A4)

final class AnalyticsEventTests: XCTestCase {
    private static let customPrompt = SystemPrompt(
        name: "Write my secret letter to Anna, please", content: "Turn this into a love letter"
    )

    /// One sample of every case.
    private static var samples: [AnalyticsEvent] {
        let dictation = AnalyticsEvent.Dictation(
            mode: .compact, sttModel: "gpt-4o-transcribe", llmModel: "gpt-4.1-mini",
            prompt: AnalyticsEvent.promptKind(customPrompt), voiceLanguage: "auto", textLanguage: "en",
            recordingSeconds: 12, processingSeconds: 1.5
        )
        return [
            .appLaunched(onboardingCompleted: true, launchAtLogin: false, uiLanguage: "ru"),
            .updateInstalled(fromVersion: "2.0.0"),
            .onboardingStepViewed(.microphoneTest),
            .onboardingCompleted(apiKeySaved: true, microphoneGranted: true, accessibilityGranted: false,
                                 launchAtLogin: true, errorReports: false),
            .dictationStarted(mode: .full, origin: .hotkey),
            .dictationCompleted(dictation),
            .dictationCancelled(mode: .full, stage: "recording"),
            .errorShown(mode: .compact, stage: "transcribing", error: "network.timeout"),
            .resultDelivered(mode: .full, action: .copy, format: .markdown, outcome: .copied),
            .featureUsed(.chatMessage),
            .settingChanged(setting: "log_level")
        ]
    }

    func testEveryEventUsesOnlyAllowedKeysAndValues() throws {
        let pattern = try NSRegularExpression(pattern: AnalyticsEvent.valuePattern)
        for event in Self.samples {
            let allowed = try XCTUnwrap(AnalyticsEvent.allowedProperties[event.name], event.name)
            XCTAssertTrue(Set(event.properties.keys).isSubset(of: allowed), event.name)
            for (key, value) in event.properties {
                let range = NSRange(value.startIndex..., in: value)
                XCTAssertNotNil(pattern.firstMatch(in: value, range: range), "\(event.name).\(key) = \(value)")
                XCTAssertFalse(value.contains("Anna"), "\(event.name).\(key)")
            }
        }
        XCTAssertEqual(Set(Self.samples.map(\.name)), Set(AnalyticsEvent.allowedProperties.keys))
    }

    func testAllowListHasExactlyTheElevenEvents() {
        XCTAssertEqual(Set(AnalyticsEvent.allowedProperties.keys), [
            "app_launched", "update_installed", "onboarding_step_viewed", "onboarding_completed",
            "dictation_started", "dictation_completed", "dictation_cancelled", "error_shown",
            "result_delivered", "feature_used", "setting_changed"
        ])
    }

    func testBuckets() {
        let duration: [(Double, String)] = [
            (0, "lt5s"), (4.9, "lt5s"), (5, "5-15s"), (15, "15-30s"), (30, "30-60s"), (60, "1-3m"),
            (179.9, "1-3m"), (180, "gt3m")
        ]
        for (seconds, bucket) in duration {
            XCTAssertEqual(AnalyticsEvent.durationBucket(seconds), bucket, "\(seconds)")
        }
        let processing: [(Double, String)] = [
            (0, "lt1s"), (1, "1-2s"), (2, "2-5s"), (5, "5-10s"), (9.9, "5-10s"), (10, "gt10s")
        ]
        for (seconds, bucket) in processing {
            XCTAssertEqual(AnalyticsEvent.processingBucket(seconds), bucket, "\(seconds)")
        }
    }

    func testPromptKind() {
        let builtIn = SystemPrompt(
            name: "Speech To Text", content: "x", isSystem: true, systemId: "simple-voice-to-text"
        )
        XCTAssertEqual(AnalyticsEvent.promptKind(builtIn), "simple-voice-to-text")
        XCTAssertEqual(AnalyticsEvent.promptKind(Self.customPrompt), "custom")
    }

    /// `docs/usage-statistics.md` is the public list: it must name every event and property that can be sent.
    func testPublishedListNamesEveryEventAndProperty() throws {
        let doc = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("docs/usage-statistics.md")
        let text = try String(contentsOf: doc, encoding: .utf8)
        for (event, keys) in AnalyticsEvent.allowedProperties {
            for name in [event] + keys.sorted() {
                XCTAssertTrue(text.contains("`\(name)`"), "\(name) is not in docs/usage-statistics.md")
            }
        }
    }

    func testUpdateInstalled() {
        XCTAssertNil(AnalyticsEvent.updateInstalled(previous: nil, current: "2.1.0"))
        XCTAssertNil(AnalyticsEvent.updateInstalled(previous: "2.1.0", current: "2.1.0"))
        let event = AnalyticsEvent.updateInstalled(previous: "2.0.0", current: "2.1.0")
        XCTAssertEqual(event?.name, "update_installed")
        XCTAssertEqual(event?.properties, ["from_version": "2.0.0"])
    }
}
