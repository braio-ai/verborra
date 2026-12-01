import Foundation

// MARK: - LogCategory

/// Module category for filtering in Console.app and JSONL (FR-013).
enum LogCategory: String, Codable, CaseIterable, Sendable {
    case audio        // AudioCaptureService — devices, selection
    case bluetooth    // AudioCaptureService — Bluetooth-specific events
    case engine       // AudioCaptureService — AVAudioEngine lifecycle
    case tap          // AudioCaptureService — input node tap
    case stream       // AudioCaptureService — audio streams, formats
    case api          // TranscriptionService, FormattingService, ProcessingRouter
    case permissions  // PermissionManager
    case userAction   // RecordingViewModel, GlobalHotkeyService (hotkey fired)
    case lifecycle    // VerborraApp (AppDelegate)
    case settings     // SettingsViewModel, AppSettings
    case system       // PasteService, TargetAppTracker, AutostartService
    case vocabulary   // VocabularyStore, PromptEnhancer, PersonalPreferences
    case hotkey       // GlobalHotkeyService, FnEventTap, ShortcutRecorderField
    case loginItem    // LoginItemService
    case watchdog     // MainThreadWatchdog
    case update       // UpdateService (Sparkle)
}
