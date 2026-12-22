import SwiftUI

// MARK: - App Entry Point

@main
struct VerborraApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarView(onWhatsNew: { [appDelegate] in appDelegate.showCurrentWhatsNew() })
                .environment(appDelegate.appSettings)
                .environment(LocalizationManager.shared)
                .environment(appDelegate.updateService)
        } label: {
            MenuBarLabel(updateService: appDelegate.updateService)
        }
        .menuBarExtraStyle(.menu)

        Settings {
            SettingsView()
                .environment(appDelegate.appSettings)
                .environment(appDelegate.promptsStore)
                .environment(appDelegate.vocabularyStore)
                .environment(LocalizationManager.shared)
                .environment(appDelegate.appController?.audioDeviceManager)
                .environment(appDelegate.loginItemService)
                .environment(appDelegate.hotkeyService)
                .environment(\.compactHotkeyService, appDelegate.compactHotkeyService)
                .environment(appDelegate.updateService)
                .environment(appDelegate.errorReportingService)
                .environment(appDelegate.analyticsService)
                .onDisappear {
                    NSApp.setActivationPolicy(.accessory)
                }
        }
    }
}

// MARK: - AppDelegate

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    // Must stay the first property: the prompts store reads promptsDataVersion at init (#16).
    private let legacyDefaultsMigration = LegacyBundleIDMigrator.migrateDefaults()
    let appSettings = AppSettings(legacyAPIKeyMigration: {
        LegacyBundleIDMigrator.migrateAPIKey(
            from: KeychainService(service: LegacyBundleIDMigrator.legacyBundleID), to: $0
        )
    })
    let promptsStore = PromptsStore()
    let vocabularyStore = VocabularyStore()
    private(set) var appController: AppController?
    /// The only owner of SMAppService calls.
    private(set) lazy var loginItemService = LoginItemService(intentStore: appSettings)
    /// Created here, not in AppController, so the Settings scene (built before
    /// `applicationDidFinishLaunching`) gets a non-nil service for the shortcut recorder.
    let hotkeyService = GlobalHotkeyService(otherShortcut: { GlobalShortcutStore.compact.active })
    /// Issue #4: compact mode's shortcut; it yields when it equals the main one, which always registers.
    let compactHotkeyService = GlobalHotkeyService(
        name: .toggleCompact,
        store: .compact,
        otherShortcut: { GlobalShortcutStore.shared.current },
        yieldsToOther: true
    )
    /// Issue #3: the only owner of Sparkle; started after logging starts.
    let updateService = UpdateService()
    /// Issue #30: the only owner of the Sentry SDK; idle until the user opts in.
    let errorReportingService = ErrorReportingService(
        dsn: Bundle.main.infoDictionary?["SentryDSN"] as? String,
        isDebugBuild: AppDelegate.isDebugBuild,
        defaults: .standard,
        cacheDirectory: ErrorReportingService.defaultCacheDirectory,
        backend: ErrorReportingService.liveBackend,
        redactions: { ErrorReportingService.identityRedactions() }
    )
    /// Issue #31: the only owner of the PostHog SDK; on by default, idle until onboarding is done.
    let analyticsService = AnalyticsService(
        projectKey: AppDelegate.postHogProjectKey,
        host: Bundle.main.infoDictionary?["PostHogHost"] as? String,
        isDebugBuild: AppDelegate.isDebugBuild,
        defaults: .standard,
        storageDirectory: AnalyticsService.defaultStorageDirectory(projectKey: AppDelegate.postHogProjectKey),
        backend: AnalyticsService.liveBackend,
        superProperties: AnalyticsService.superProperties(
            version: WhatsNewPolicy.currentVersion(), isDebugBuild: AppDelegate.isDebugBuild
        )
    )
    private var onboardingViewModel: OnboardingViewModel?
    private let mainThreadWatchdog = MainThreadWatchdog()
    private var onboardingWindow: OnboardingWindow?
    private let lifecycleLog = DiagnosticLogger.logger(for: .lifecycle)
    /// Issue #19: the release notes decided at launch, shown once onboarding is out of the way.
    private var launchWhatsNew: [ChangelogSection] = []
    private var whatsNewWindow: WhatsNewWindow?

    /// Stored OpenSettingsAction captured from SwiftUI environment
    static var openSettingsAction: (() -> Void)?

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Log uncaught exceptions in all builds; crash on them in DEBUG only
        NSSetUncaughtExceptionHandler { exception in
            DiagnosticLogger.logger(for: .lifecycle).error(
                "Uncaught exception",
                parameters: [
                    "name": exception.name.rawValue,
                    "reason": exception.reason ?? "",
                    "thread": Thread.isMainThread ? "main" : "background",
                    "callStack": exception.callStackSymbols.prefix(20).joined(separator: "\n")
                ]
            )
            JSONLFileWriter.shared.flushSync()
        }
        #if DEBUG
        UserDefaults.standard.register(defaults: ["NSApplicationCrashOnExceptions": true])
        #endif

        // Initialize the logging system
        DiagnosticLogger.logLevelProvider = { [weak self] in
            self?.appSettings.logLevel ?? .info
        }
        DiagnosticLogger.updateFilterSnapshot(level: appSettings.logLevel)
        JSONLFileWriter.shared.start()
        LogFileManager.shared.cleanupOldLogs(retentionHours: appSettings.logRetentionHours)

        lifecycleLog.info("Application launched", metadata: [
            "sessionId": DiagnosticLogger.sessionId,
            "logLevel": appSettings.logLevel.displayName
        ])
        logLegacyDefaultsMigration()

        // Issue #54: not `apply(enabled: false)`, which deletes the developer's install ID and unsent data
        if !Self.isTestHost(environment: ProcessInfo.processInfo.environment) {
            // Issue #30: after the exception handler, so the SDK chains to it; before anything else can fail
            errorReportingService.apply(enabled: appSettings.isErrorReportingEnabled)
            // Issue #31: starts only once onboarding is complete; a fresh install sends nothing before that
            analyticsService.apply(enabled: appSettings.isAnalyticsEnabled)
        }

        // Issue #3: Sparkle checks GitHub Releases daily (stays stopped in DEBUG or without a public key)
        updateService.start()

        // Report main-thread stalls longer than 2 s
        mainThreadWatchdog.start()

        // The old in-window recording key is gone
        UserDefaults.standard.removeObject(forKey: "recordingKeyCode")
        UserDefaults.standard.removeObject(forKey: "recordingModifiers")
        // Issue #28: the window always records when it opens
        AppSettings.removeRetiredAutoRecord()

        // Move users off removed models before anything reads the model settings
        ModelSelectionMigrator.run()

        // Issue #12: users from before the English default keep their Russian languages
        if AppSettings.pinLegacyLanguages() {
            lifecycleLog.info("Legacy Russian language defaults kept")
        }

        // Issue #4: a compact shortcut left off because it equalled the main one registers once the main one changes
        hotkeyService.onShortcutChange = { [compactHotkeyService] in compactHotkeyService.register() }

        // Keep the login item in line with the user's choice
        loginItemService.reconcileAtLaunch(onboardingCompleted: appSettings.isOnboardingCompleted)
        Analytics.capture(.appLaunched(
            onboardingCompleted: appSettings.isOnboardingCompleted,
            launchAtLogin: loginItemService.status == .enabled,
            uiLanguage: appSettings.uiLanguage.rawValue
        ))

        appController = AppController(
            settings: appSettings,
            promptsStore: promptsStore,
            vocabularyStore: vocabularyStore,
            hotkeyService: hotkeyService,
            compactHotkeyService: compactHotkeyService
        )
        if let appController {
            errorReportingService.watchDevices(appController.audioDeviceManager)
        }
        runErrorReportingSelfTest()
        // Issue #31: read before sectionsForLaunch stores the running version
        if let update = AnalyticsEvent.updateInstalled(
            previous: UserDefaults.standard.string(forKey: WhatsNewPolicy.lastSeenVersionKey),
            current: WhatsNewPolicy.currentVersion()
        ) {
            Analytics.capture(update)
        }
        // Issue #19: decided before onboarding can change isOnboardingCompleted
        launchWhatsNew = WhatsNewPolicy.sectionsForLaunch(
            changelog: WhatsNewPolicy.bundledChangelog(),
            currentVersion: WhatsNewPolicy.currentVersion(),
            onboardingCompleted: appSettings.isOnboardingCompleted,
            defaults: .standard
        )
        showOnboardingIfNeeded()
        if onboardingWindow == nil {
            askErrorReportingIfNeeded()
            showLaunchWhatsNewIfPending()
        }

        NotificationCenter.default.addObserver(
            self, selector: #selector(handleOpenSettings),
            name: .openSettingsFromOverlay, object: nil
        )

        NotificationCenter.default.addObserver(
            self, selector: #selector(handleUILanguageChange(_:)),
            name: .uiLanguageDidChange, object: nil
        )

        // Issue #31: last, so the migrations above are not counted as setting changes
        analyticsService.watchSettings()
    }

    private static var postHogProjectKey: String {
        Bundle.main.infoDictionary?["PostHogProjectKey"] as? String ?? ""
    }

    /// Issue #54: true when the app hosts the unit tests.
    static func isTestHost(environment: [String: String]) -> Bool {
        environment["XCTestConfigurationFilePath"] != nil
    }

    private static var isDebugBuild: Bool {
        #if DEBUG
        true
        #else
        false
        #endif
    }

    /// Issue #30: `-errorReportingSelfTest error|crash|hang` checks the reports end to end; only while reporting runs.
    private func runErrorReportingSelfTest() {
        guard errorReportingService.isRunning,
              let kind = UserDefaults.standard.string(forKey: "errorReportingSelfTest") else { return }
        lifecycleLog.info("Error reporting self-test", metadata: ["kind": kind])
        // A few seconds, so the SDK's hang tracker is running.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            switch kind {
            case "error":
                DiagnosticLogger.logger(for: .lifecycle).error("Error reporting self-test", errorCode: "selfTest")
            case "crash":
                DispatchQueue.global().async {
                    NSException(name: .genericException, reason: "Error reporting self-test", userInfo: nil).raise()
                }
            case "hang":
                Thread.sleep(forTimeInterval: 5)
            default:
                break
            }
        }
    }

    /// Outcome and key count only, never values.
    private func logLegacyDefaultsMigration() {
        let (outcome, keys): (String, Int) = switch legacyDefaultsMigration {
        case .alreadyMigrated: ("alreadyMigrated", 0)
        case .noLegacySettings: ("noLegacySettings", 0)
        case .copied(let count): ("copied", count)
        }
        lifecycleLog.info("Legacy bundle ID migration", metadata: ["outcome": outcome, "keys": String(keys)])
    }

    func applicationWillTerminate(_ notification: Notification) {
        lifecycleLog.info("Application will terminate")
        JSONLFileWriter.shared.flushSync()
        JSONLFileWriter.shared.stop()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        lifecycleLog.info("Application did become active")
        loginItemService.refresh()
    }

    func applicationDidResignActive(_ notification: Notification) {
        lifecycleLog.info("Application did resign active")
    }

    @objc private func handleUILanguageChange(_ notification: Notification) {
        guard let language = notification.userInfo?["language"] as? SupportedLanguage else { return }
        promptsStore.updateSystemPrompts(for: language)
    }

    @objc private func handleOpenSettings() {
        NSApp.setActivationPolicy(.regular)
        Self.openSettingsAction?()
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            NSApp.windows
                .first { $0.identifier?.rawValue == "com_apple_SwiftUI_Settings_window" }?
                .makeKeyAndOrderFront(nil)
        }
    }

    private func showOnboardingIfNeeded() {
        if onboardingViewModel == nil {
            onboardingViewModel = OnboardingViewModel(
                appSettings: appSettings, loginItemService: loginItemService, errorReporting: errorReportingService,
                analytics: analyticsService
            )
        }
        // If microphone not granted, show onboarding regardless of isOnboardingCompleted
        let needsMicrophone = PermissionManager.shared.microphoneStatus != .granted
        let shouldShow = onboardingViewModel?.shouldShowOnboarding == true || needsMicrophone
        guard shouldShow, onboardingWindow == nil else { return }
        guard let onboardingViewModel else { return }

        let window = OnboardingWindow(viewModel: onboardingViewModel) { [weak self] in
            self?.onboardingWindow = nil
            NSApp.setActivationPolicy(.accessory)
            self?.showLaunchWhatsNewIfPending()
        }
        onboardingWindow = window
        Analytics.capture(.onboardingStepViewed(onboardingViewModel.currentStep))
        NSApp.setActivationPolicy(.regular)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    // MARK: - Error reporting consent (issue #30)

    /// One alert for users who finished onboarding before reporting existed; either answer is final.
    private func askErrorReportingIfNeeded() {
        guard errorReportingService.needsPrompt(
            onboardingCompleted: appSettings.isOnboardingCompleted,
            answered: appSettings.hasAnsweredErrorReportingPrompt
        ) else { return }
        let l10n = LocalizationManager.shared
        let alert = NSAlert()
        alert.messageText = l10n.string("errorReports.prompt.title")
        alert.informativeText = l10n.string("errorReports.prompt.message")
        alert.addButton(withTitle: l10n.string("errorReports.prompt.send"))
        alert.addButton(withTitle: l10n.string("errorReports.prompt.notNow"))
        NSApp.activate(ignoringOtherApps: true)
        let send = alert.runModal() == .alertFirstButtonReturn
        errorReportingService.recordAnswer(send, settings: appSettings)
    }

    // MARK: - What's New (issue #19)

    /// Launch path only: the version counts as seen once the window is open.
    private func showLaunchWhatsNewIfPending() {
        guard !launchWhatsNew.isEmpty else { return }
        showWhatsNew(launchWhatsNew, source: "launch")
        WhatsNewPolicy.markSeen(WhatsNewPolicy.currentVersion(), defaults: .standard)
        launchWhatsNew = []
    }

    /// Menu path: the newest section not newer than the running version; stores nothing.
    func showCurrentWhatsNew() {
        let sections = WhatsNewPolicy.sections(
            in: WhatsNewPolicy.bundledChangelog(), newerThan: "0", upTo: WhatsNewPolicy.currentVersion()
        )
        guard let newest = sections.first else {
            DiagnosticLogger.logger(for: .userAction).warn("What's New: no changelog section to show")
            return
        }
        showWhatsNew([newest], source: "menu")
    }

    func showWhatsNew(_ sections: [ChangelogSection], source: String) {
        whatsNewWindow?.close()
        let window = WhatsNewWindow(version: WhatsNewPolicy.currentVersion(), sections: sections)
        whatsNewWindow = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        Analytics.capture(.featureUsed(.whatsNew))
        DiagnosticLogger.logger(for: .userAction).info("What's New shown", metadata: [
            "source": source,
            "versions": sections.map(\.version).joined(separator: ",")
        ])
    }
}

// MARK: - AppController

@MainActor
@Observable
final class AppController {
    let recordingViewModel: RecordingViewModel
    let audioDeviceManager: AudioDeviceManager
    /// Carbon or Fn event tap, depending on the shortcut.
    let hotkeyService: GlobalHotkeyService

    let vocabularyStore: VocabularyStore
    @ObservationIgnored private var wakeObserver: NSObjectProtocol?

    init(
        settings: AppSettings,
        promptsStore: PromptsStore,
        vocabularyStore: VocabularyStore,
        hotkeyService: GlobalHotkeyService,
        compactHotkeyService: GlobalHotkeyService
    ) {
        self.vocabularyStore = vocabularyStore
        let audioCaptureService = AudioCaptureService()
        let transcriptionService = TranscriptionService(apiKeyProvider: { settings.apiKey })
        let formattingService = FormattingService(apiKeyProvider: { settings.apiKey })
        let streamingService = StreamingFormattingService(apiKeyProvider: { settings.apiKey })
        let processingRouter = ProcessingRouter(settings: settings, apiKeyProvider: { settings.apiKey })

        // AudioDeviceManager via CoreAudioDeviceProvider
        let audioDeviceProvider = CoreAudioDeviceProvider()
        let audioDeviceManager = AudioDeviceManager(provider: audioDeviceProvider, settings: settings)
        self.audioDeviceManager = audioDeviceManager

        let recordingVM = RecordingViewModel(
            audioCaptureService: audioCaptureService,
            transcriptionService: transcriptionService,
            formattingService: formattingService,
            pasteService: PasteService(targetPIDProvider: { 0 }),
            settings: settings,
            promptsStore: promptsStore,
            vocabularyStore: vocabularyStore,
            audioDeviceManager: audioDeviceManager,
            processingRouter: processingRouter,
            streamingService: streamingService
        )

        self.recordingViewModel = recordingVM
        self.hotkeyService = hotkeyService

        let targetTracker = recordingVM.targetAppTracker
        let pasteService = PasteService(targetPIDProvider: { targetTracker.targetPID })
        recordingVM.updatePasteService(pasteService)

        hotkeyService.start { [weak recordingVM] in
            recordingVM?.toggleOverlay()
        }
        // Issue #4: started after the main service, so the stored main shortcut is final when it yields.
        compactHotkeyService.start { [weak recordingVM] in
            recordingVM?.toggleCompact()
        }

        // Issue #28: build the next engine ahead at launch and after wake.
        recordingVM.prewarmMicrophone()
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak recordingVM] _ in
            MainActor.assumeIsolated { recordingVM?.prewarmMicrophone() }
        }
    }
}

// MARK: - MenuBarView

struct MenuBarView: View {
    let onWhatsNew: () -> Void
    @Environment(\.openSettings) private var openSettings
    @Environment(AppSettings.self) private var appSettings
    @Environment(LocalizationManager.self) private var l10n
    @Environment(UpdateService.self) private var updateService

    var body: some View {
        // Capture openSettings for programmatic use from outside SwiftUI
        // swiftlint:disable:next redundant_discardable_let - `let _` is required inside a view builder
        let _ = AppDelegate.openSettingsAction = { [openSettings] in openSettings() }

        Button(l10n.string("menu.settings")) {
            NSApp.setActivationPolicy(.regular)
            openSettings()
            DispatchQueue.main.async {
                NSApp.activate(ignoringOtherApps: true)
                NSApp.windows
                    .first { $0.identifier?.rawValue == "com_apple_SwiftUI_Settings_window" }?
                    .makeKeyAndOrderFront(nil)
            }
        }
        .keyboardShortcut(",", modifiers: .command)
        .disabled(!appSettings.isOnboardingCompleted)

        // Issue #3: names the version while a scheduled check found one the user has not seen.
        Button(updateService.pendingUpdateVersion.map { l10n.string("menu.updateAvailable", args: $0) }
               ?? l10n.string("menu.checkForUpdates")) {
            updateService.checkForUpdates()
        }
        .disabled(!updateService.canCheckForUpdates)

        Button(l10n.string("menu.whatsNew"), action: onWhatsNew)

        Divider()

        Button(l10n.string("menu.quit")) {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: .command)
    }
}

// MARK: - MenuBarLabel

/// A View, not the scene body, so Observation redraws the icon when `pendingUpdateVersion` changes (issue #3).
struct MenuBarLabel: View {
    let updateService: UpdateService

    var body: some View {
        Image(nsImage: MenuBarIcon.image(pendingUpdate: updateService.pendingUpdateVersion != nil))
            .accessibilityLabel("Verborra")
    }
}

extension Notification.Name {
    static let openSettingsFromOverlay = Notification.Name("openSettingsFromOverlay")
    static let uiLanguageDidChange = Notification.Name("uiLanguageDidChange")
}
