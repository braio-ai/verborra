import Foundation
import os
import PostHog

// MARK: - Analytics (issue #31)

/// The one entry point for usage events. The sink is set only while `AnalyticsService` runs; otherwise nothing happens.
enum Analytics {
    static let sink = AnalyticsSinkLock()

    static func capture(_ event: AnalyticsEvent) {
        sink.withLock { $0 }?(event)
    }
}

// MARK: - AnalyticsSinkLock

/// The same lock as `LogSinkLock`, for events. Do not merge the two into a generic type: that brings back the stack
/// overflow of issue #53.
struct AnalyticsSinkLock: Sendable {
    typealias Sink = @Sendable (AnalyticsEvent) -> Void

    private struct State {
        var call: Sink?
    }

    private let lock = OSAllocatedUnfairLock(initialState: State())

    func withLock<R: Sendable>(_ body: @Sendable (inout Sink?) throws -> R) rethrows -> R {
        try lock.withLock { try body(&$0.call) }
    }
}

// MARK: - AnalyticsService

/// The only owner of the PostHog SDK. Nothing is set up, written or sent before onboarding is complete, in a
/// build without a project key, or (DEBUG) without `analyticsInDebug`. Turning it off deletes the install ID and queue.
@MainActor
@Observable
final class AnalyticsService {
    /// The SDK calls, injected so tests never start the real SDK.
    struct Backend: Sendable {
        var start: @Sendable (PostHogConfig) -> Void
        var stop: @Sendable () -> Void
        var capture: @Sendable (_ name: String, _ properties: [String: String]) -> Void
    }

    static let debugFlagKey = "analyticsInDebug"
    /// Nothing starts before the user leaves onboarding with the box ticked.
    private static let onboardingCompletedKey = "onboardingCompleted"

    /// Where the SDK keeps the install ID and unsent events: `Application Support/<bundle id>/<project key>`.
    static func defaultStorageDirectory(projectKey: String) -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "ai.braio.verborra", isDirectory: true)
            .appendingPathComponent(projectKey, isDirectory: true)
    }

    /// SDK keys kept on every event; the SDK adds more (time zone, device name, screen size), which are dropped.
    nonisolated static let sdkKeys: Set<String> = [
        "$lib", "$lib_version", "$os_name", "$os_version", "$app_version", "$app_build", "$locale",
        "$device_type", "$session_id", "$geoip_disable"
    ]
    nonisolated static let superPropertyKeys: Set<String> = ["arch", "environment"]

    private(set) var isRunning = false

    private let projectKey: String
    private let host: String
    private let isDebugBuild: Bool
    private let defaults: UserDefaults
    private let storageDirectory: URL
    private let superProperties: [String: String]
    private let log = DiagnosticLogger.logger(for: .lifecycle)
    nonisolated private let backend: Backend

    init(
        projectKey: String?,
        host: String?,
        isDebugBuild: Bool,
        defaults: UserDefaults,
        storageDirectory: URL,
        backend: Backend,
        superProperties: [String: String]
    ) {
        self.projectKey = projectKey ?? ""
        self.host = host ?? ""
        self.isDebugBuild = isDebugBuild
        self.defaults = defaults
        self.storageDirectory = storageDirectory
        self.backend = backend
        self.superProperties = superProperties
    }

    /// A project key and an https host are built in, and a DEBUG build sends only with `analyticsInDebug`.
    var isAvailable: Bool {
        guard !projectKey.isEmpty, let url = URL(string: host), url.scheme == "https", url.host != nil else {
            return false
        }
        return !isDebugBuild || defaults.bool(forKey: Self.debugFlagKey)
    }

    /// Starts or stops sending to match the switch. Off deletes the install ID and unsent events first:
    /// the SDK's `close()` flushes its queue.
    func apply(enabled: Bool) {
        guard enabled, isAvailable, defaults.bool(forKey: Self.onboardingCompletedKey) else {
            Analytics.sink.withLock { $0 = nil }
            deleteStorage()
            if isRunning {
                backend.stop()
                isRunning = false
                deleteStorage()
                log.info("Usage statistics stopped")
            }
            return
        }
        guard !isRunning else { return }
        backend.start(Self.makeConfig(projectKey: projectKey, host: host))
        let (backend, superProperties) = (self.backend, self.superProperties)
        Analytics.sink.withLock {
            $0 = { event in
                backend.capture(event.name, event.properties.merging(superProperties) { own, _ in own })
            }
        }
        isRunning = true
        log.info("Usage statistics started")
    }

    /// Stores the switch (onboarding or Settings) and applies it at once.
    func setEnabled(_ enabled: Bool, settings: AppSettings) {
        let old = settings.isAnalyticsEnabled
        settings.isAnalyticsEnabled = enabled
        if old != enabled {
            DiagnosticLogger.logger(for: .settings).info("Usage statistics changed", metadata: [
                "old": String(old), "new": String(enabled)
            ])
        }
        apply(enabled: enabled)
    }

    /// With an empty key the folder would be the SDK's parent folder, which is never deleted.
    private func deleteStorage() {
        guard !projectKey.isEmpty else { return }
        try? FileManager.default.removeItem(at: storageDirectory)
    }

    // MARK: - Settings tracker

    /// UserDefaults key → the fixed name sent in `setting_changed`. Values are never sent.
    static let trackedSettings: [String: String] = [
        "selectedSTTModelRawValue": "stt_model",
        "selectedLLMModelRawValue": "llm_model",
        "globalVoiceLanguage": "voice_language",
        "globalTextLanguage": "text_language",
        "uiLanguage": "ui_language",
        "maxRecordingDurationRawValue": "max_recording",
        "selectedAudioDeviceUID": "microphone",
        "globalShortcut.v1": "full_shortcut",
        "compactShortcut.v1": "compact_shortcut",
        "launchAtLogin": "launch_at_login",
        "SUEnableAutomaticChecks": "update_checks",
        "overlayGlassOpacity": "glass_opacity",
        "overlayReduceMotion": "reduce_motion",
        "hiddenMenuLanguages": "menu_languages",
        "hiddenMenuDeviceUIDs": "menu_microphones",
        "isAudioSaveEnabled": "audio_save",
        "logLevel": "log_level",
        "logRetentionHours": "log_retention",
        "errorReportingEnabled": "error_reports",
        "personalPreferencesText": "personal_preferences"
    ]

    @ObservationIgnored private var settingsSnapshot: [String: NSObject] = [:]
    @ObservationIgnored private var settingsObserver: NSObjectProtocol?
    @ObservationIgnored private var settingsTimer: Timer?

    /// Watches the tracked settings; a change is reported 2 s after the last one, so a slider drag counts once.
    func watchSettings() {
        settingsSnapshot = currentSettings()
        guard settingsObserver == nil else { return }
        settingsObserver = NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.settingsTimer?.invalidate()
                self.settingsTimer = Timer.scheduledTimer(withTimeInterval: 2, repeats: false) { [weak self] _ in
                    MainActor.assumeIsolated { self?.reportSettingChanges() }
                }
            }
        }
    }

    /// One `setting_changed` per tracked key that differs from the snapshot, only while running (a test writing
    /// `UserDefaults.standard` must not reach another test's recorder); the snapshot is always refreshed.
    func reportSettingChanges() {
        let current = currentSettings()
        let changed = Self.trackedSettings.keys.filter { current[$0] != settingsSnapshot[$0] }.sorted()
        settingsSnapshot = current
        guard isRunning else { return }
        for key in changed {
            if let name = Self.trackedSettings[key] {
                Analytics.capture(.settingChanged(setting: name))
            }
        }
    }

    private func currentSettings() -> [String: NSObject] {
        Self.trackedSettings.keys.reduce(into: [:]) { result, key in
            result[key] = defaults.object(forKey: key) as? NSObject
        }
    }

    // MARK: - Event properties

    nonisolated static func superProperties(version: String, isDebugBuild: Bool) -> [String: String] {
        #if arch(arm64)
        let arch = "arm64"
        #else
        let arch = "x86_64"
        #endif
        let environment = isDebugBuild ? "debug" : (version.contains("-") ? "prerelease" : "release")
        return ["arch": arch, "environment": environment]
    }

    /// The SDK's `beforeSend`: nil for an event not on the list; otherwise only allow-listed keys with safe values.
    nonisolated static func scrub(name: String, properties: [String: Any]) -> [String: Any]? {
        guard let allowed = AnalyticsEvent.allowedProperties[name] else { return nil }
        let kept = allowed.union(superPropertyKeys).union(sdkKeys)
        return properties.filter { key, value in kept.contains(key) && isSafe(value) }
    }

    nonisolated private static func isSafe(_ value: Any) -> Bool {
        if let string = value as? String {
            return string.range(of: AnalyticsEvent.valuePattern, options: .regularExpression) != nil
        }
        return value is NSNumber
    }

    // MARK: - SDK options

    nonisolated static func makeConfig(projectKey: String, host: String) -> PostHogConfig {
        let config = PostHogConfig(projectToken: projectKey, host: host)
        config.debug = false
        config.personProfiles = .never
        config.disableGeoIp = true
        config.setDefaultPersonProperties = false
        config.captureApplicationLifecycleEvents = false
        config.captureScreenViews = false
        config.enableSwizzling = false
        config.preloadFeatureFlags = false
        config.sendFeatureFlagEvent = false
        config.errorTrackingConfig.autoCapture = false
        // A random UUID v4: the SDK's default v7 carries the install time.
        config.getAnonymousId = { _ in UUID() }
        config.setBeforeSend { event in
            guard let properties = scrub(name: event.event, properties: event.properties) else { return nil }
            event.properties = properties
            return event
        }
        return config
    }

    // MARK: - Live SDK

    static let liveBackend = Backend(
        start: { PostHogSDK.shared.setup($0) },
        stop: { PostHogSDK.shared.close() },
        capture: { name, properties in PostHogSDK.shared.capture(name, properties: properties) }
    )
}
