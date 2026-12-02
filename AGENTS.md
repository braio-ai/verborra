# Verborra

Verborra: macOS menu-bar voice-input app (Swift/SwiftUI): global hotkey → record → OpenAI transcription and formatting → paste.

Read `docs/rules/INDEX.md` and `docs/adr/INDEX.md` first; open every rule file marked always.
Plans live in `docs/plans/`.
The Spec Kit specs are archived in `docs/speckit_archive/` (read only).

## Commands

- `xcodegen generate` after editing `project.yml`; never edit `Verborra.xcodeproj` by hand.
- Build and test: `xcodebuild test -project Verborra.xcodeproj -scheme Verborra -destination platform=macOS`.
- Lint: `swiftlint lint Verborra VerborraTests` (development only, `brew install swiftlint`).
- Rules index: `scripts/knowledge-index` after adding or changing a rule file or an ADR; never edit an `INDEX.md` by hand.
- File an issue: `gh issue create --type <Bug|Feature|Task> --label "P2,area:<area>"`; priorities and areas are in `.github/labels`.

## Project

- Speech recognition: OpenAI Audio Transcriptions API; text post-processing: OpenAI Chat Completions API.
- Frameworks: SwiftUI, AppKit (NSPanel, NSWindow, NSAlert), AVFoundation, CoreAudio, Security, ServiceManagement, Observation, os.Logger.
- Packages (SPM): swift-markdown 0.4.0+, KeyboardShortcuts 2.0.0+, swift-atomics 1.2.0+ (project.yml pins from 1.3.0), Sparkle exactly 2.10.1 (auto-update, ADR-0005).
- The old CLAUDE.md said swift-markdown 4.0+ for 013/014 (a typo: there is no 4.x); project.yml has 0.4.0+.
- Toolchain: Swift 5.9+, Xcode 26+ (macOS 26 SDK); project.yml sets xcodeVersion 26.3 and deployment target macOS 26.0.
- Hotkeys: Carbon RegisterEventHotKey; CGEventTap for Fn on a background thread; one Objective-C NSException shim.
- Storage: UserDefaults/@AppStorage settings; Keychain API key; JSON in ~/Library/Application Support/Verborra/.
- Stores: prompts.json (PromptsStore), vocabularies.json (VocabularyStore); Personal Preferences text in @AppStorage.
- Defaults: response language `AppSettings.globalTextLanguage`; shortcut in UserDefaults `globalShortcut.v1`.
- Reserved system shortcuts come from Carbon CopySymbolicHotKeys.
- Prompts file is prompts.json (PromptsStore.swift:21); the old CLAUDE.md said system_prompts.json.
- The response-language resolution of the first voice turn is logged as a structured event in the JSONL log.
- Logs: JSONL in ~/Library/Application Support/Verborra/Logs/; the level lives in UserDefaults.
- Model catalog with per-model request options: Verborra/Models/LLMModel.swift and STTModel.swift.
- Code layout: Verborra/{Models,Services,ViewModels,Views}; logging in Verborra/Services/Logging/.
- SystemPromptBuilder lives in Verborra/Services/PromptEnhancer.swift (old file name kept).
- NSPanel frames animate only through NSAnimationContext; SwiftUI withAnimation does not move the window. The floating window's glass shell animates in SwiftUI inside a transparent panel canvas; the panel frame changes only without animation.
- Tests: XCTest and Swift Testing in VerborraTests.
- Bundle ID `ai.braio.verborra`, signed with team G292C8CN3X (`Apple Development`, ADR-0004); without the certificate build with `CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=`.
- `LegacyBundleIDMigrator` copies settings once from `com.apeek.Verborra` at launch and moves the API key on the first key read.
- Two global hotkeys: `.toggleCompact` (default ⌥Space, UserDefaults `compactShortcut.v1`, can be cleared) opens the compact pill; `.toggleOverlay` (default ⌥⇧Space, `globalShortcut.v1`) opens the full window with the chat. A stored full-window ⌥Space moves to ⌥⇧Space once (`shortcutDefaultsSwapped.v1`).
- Compact mode: `MiniPillView` (five glass pieces in the shared `OverlayPanel`, the shared glass menus and motion tokens), `RecordingViewModel.mode` (`DictationMode.compact|full`); the result is copied and pasted through `PasteService`, then the pill closes. One window at a time.
- Recording window menus: Settings › Recording window (`RecordingWindowSettingsTab`, also Glass transparency and Reduce motion) hides languages and devices; the hidden sets live in UserDefaults `hiddenMenuLanguages` and `hiddenMenuDeviceUIDs`. `OverlayMenuFilter` feeds both windows' language and microphone menus and the 1 · 2 keys; the selected value and System Default are always shown.
- Crash and error reports (#30, ADR-0007): opt-in Sentry (EU), pinned exactly 9.36.0; only `ErrorReportingService` imports it, fed by `DiagnosticLogger.remoteSink` through the allow-list `ErrorReportScrubber`. Consent in UserDefaults `errorReportingEnabled`/`errorReportingPromptAnswered`; DSN is the build setting `SENTRY_DSN` → Info.plist `SentryDSN`; Debug builds send only with `errorReportingInDebug`. `scripts/release-symbols` uploads the dSYM; launch argument `-errorReportingSelfTest error|crash|hang` tests the reports.
- Usage statistics (#31, ADR-0008): PostHog (EU), on by default, pinned exactly 4.2.5; only `AnalyticsService` imports it. Call sites send a fixed `AnalyticsEvent` through `Analytics.capture`; the allow-list `AnalyticsEvent.allowedProperties` and `docs/usage-statistics.md` name every event and property, and `beforeSend` scrubs the rest. Switch in UserDefaults `analyticsEnabled`; nothing starts before onboarding is complete; off deletes the install ID and queue. Build settings `POSTHOG_PROJECT_KEY` and `POSTHOG_HOST` → Info.plist `PostHogProjectKey`/`PostHogHost`; Debug builds send only with `analyticsInDebug`.
- Rule `quality/observability`: every user-facing feature ships with `DiagnosticLogger` entries at the right level and an `AnalyticsEvent` for each use and outcome.
- Processing label: `ShimmerText` (in `OverlayTransitions.swift`) shows **Transcribing…** / **Rewriting…** in both windows with a sweeping highlight; its tokens are `OverlayMotion.loops.shimmer*`, static under the system's Reduce Motion. A tooltip may carry one button (`OverlayTooltipAction`); the disabled Paste uses it for **Settings** › General when Accessibility access is missing.
- What's New: the app bundles `CHANGELOG.md` and shows unseen sections after an update (UserDefaults `lastSeenVersion`); `scripts/release-notes` feeds the same section into the appcast.
