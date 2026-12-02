import os
import XCTest
@testable import Verborra

// MARK: - AnalyticsConsentTests (issue #31, A8, owner answer Q3)

@MainActor
final class AnalyticsConsentTests: XCTestCase {
    private static let keys = ["onboardingCompleted", "launchAtLogin", "errorReportingEnabled",
                               "errorReportingPromptAnswered", "analyticsEnabled"]
    private var saved: [Any?] = []
    private var tempFolders: [URL] = []

    /// Events the service hands to the SDK while it runs.
    private final class Recorder: @unchecked Sendable {
        private let lock = NSLock()
        private var _events: [(name: String, properties: [String: String])] = []
        var events: [(name: String, properties: [String: String])] { lock.withLock { _events } }
        func append(_ name: String, _ properties: [String: String]) {
            lock.withLock { _events.append((name, properties)) }
        }
    }

    private final class StubLoginItemService: LoginItemServiceProtocol {
        var status: LoginItemStatus = .notRegistered
        var lastError: String?
        var isRunningFromApplications = true
        var appFolderPath = "/Applications"
        func refresh() {}
        func setEnabled(_ enabled: Bool) {}
        func reconcileAtLaunch(onboardingCompleted: Bool) {}
        func openSystemSettings() {}
    }

    override func setUp() {
        super.setUp()
        saved = Self.keys.map { UserDefaults.standard.object(forKey: $0) }
        Self.keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }

    override func tearDown() {
        for (key, value) in zip(Self.keys, saved) {
            UserDefaults.standard.set(value, forKey: key)
        }
        Analytics.sink.withLock { $0 = nil }
        tempFolders.forEach { try? FileManager.default.removeItem(at: $0) }
        super.tearDown()
    }

    private func makeService(key: String = "phc_test", recorder: Recorder = Recorder()) -> AnalyticsService {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("AnalyticsConsentTests-\(UUID().uuidString)")
        tempFolders.append(folder)
        return AnalyticsService(
            projectKey: key,
            host: "https://eu.i.posthog.com",
            isDebugBuild: false,
            defaults: .standard,
            storageDirectory: folder,
            backend: .init(start: { _ in }, stop: {}, capture: { recorder.append($0, $1) }),
            superProperties: [:]
        )
    }

    private func makeViewModel(settings: AppSettings, service: AnalyticsService?) -> OnboardingViewModel {
        OnboardingViewModel(
            audioCaptureService: MockAudioCaptureService(),
            appSettings: settings,
            loginItemService: StubLoginItemService(),
            analytics: service
        )
    }

    func testChoice_startsTicked_andIsAskedOnlyOnFirstOnboarding() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let viewModel = makeViewModel(settings: settings, service: makeService())
        XCTAssertTrue(viewModel.analyticsChoice)
        XCTAssertTrue(viewModel.asksAnalytics)
        XCTAssertFalse(makeViewModel(settings: settings, service: makeService(key: "")).asksAnalytics)
        XCTAssertFalse(makeViewModel(settings: settings, service: nil).asksAnalytics)
        settings.isOnboardingCompleted = true
        XCTAssertFalse(viewModel.asksAnalytics)
    }

    func testCompleteOnboarding_ticked_keepsOnAndSendsCompleted() throws {
        let settings = AppSettings(keychainService: MockKeychainService())
        let recorder = Recorder()
        let service = makeService(recorder: recorder)
        // Q3: on a fresh install nothing starts before onboarding completes.
        service.apply(enabled: settings.isAnalyticsEnabled)
        XCTAssertFalse(service.isRunning)
        let viewModel = makeViewModel(settings: settings, service: service)
        viewModel.goToNext()
        XCTAssertTrue(recorder.events.isEmpty, "step views before the end of onboarding are dropped")

        viewModel.completeOnboarding()
        XCTAssertTrue(settings.isAnalyticsEnabled)
        XCTAssertTrue(service.isRunning)
        XCTAssertEqual(recorder.events.map(\.name), ["onboarding_completed"])
        let properties = try XCTUnwrap(recorder.events.first?.properties)
        XCTAssertEqual(Set(properties.keys), [
            "api_key_saved", "microphone_granted", "accessibility_granted", "launch_at_login", "error_reports"
        ])
        XCTAssertTrue(properties.values.allSatisfy { $0 == "true" || $0 == "false" })
    }

    func testCompleteOnboarding_unticked_turnsOffAndSendsNothing() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let recorder = Recorder()
        let service = makeService(recorder: recorder)
        let viewModel = makeViewModel(settings: settings, service: service)
        viewModel.analyticsChoice = false
        viewModel.completeOnboarding()
        XCTAssertFalse(settings.isAnalyticsEnabled)
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(Analytics.sink.withLock { $0 != nil })
        XCTAssertTrue(recorder.events.isEmpty)
    }

    func testReshownOnboarding_keepsAnEarlierOptOut() {
        // Settings › Advanced › Reset onboarding after the user switched usage statistics off.
        UserDefaults.standard.set(false, forKey: "analyticsEnabled")
        let settings = AppSettings(keychainService: MockKeychainService())
        let recorder = Recorder()
        let service = makeService(recorder: recorder)
        let viewModel = makeViewModel(settings: settings, service: service)
        XCTAssertFalse(viewModel.analyticsChoice)

        viewModel.completeOnboarding()
        XCTAssertFalse(settings.isAnalyticsEnabled)
        XCTAssertFalse(service.isRunning)
        XCTAssertTrue(recorder.events.isEmpty)
    }

    func testLastStep_showsTheSwitchAsItIsNow() {
        // A new install whose user switched usage statistics off in Settings › Advanced during onboarding.
        let settings = AppSettings(keychainService: MockKeychainService())
        let service = makeService()
        let viewModel = makeViewModel(settings: settings, service: service)
        XCTAssertTrue(viewModel.analyticsChoice)
        settings.isAnalyticsEnabled = false
        viewModel.currentStep = .completion
        XCTAssertFalse(viewModel.analyticsChoice)
        viewModel.completeOnboarding()
        XCTAssertFalse(settings.isAnalyticsEnabled)
        XCTAssertFalse(service.isRunning)
    }

    func testCompleteOnboarding_choicesAreNotSettingChanges() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let recorder = Recorder()
        let service = makeService(recorder: recorder)
        service.watchSettings()
        let viewModel = makeViewModel(settings: settings, service: service)
        UserDefaults.standard.set(true, forKey: "launchAtLogin")
        viewModel.completeOnboarding()
        service.reportSettingChanges()
        XCTAssertFalse(recorder.events.contains { $0.name == "setting_changed" })
    }

    func testStepChange_sendsStepViewed() {
        let events = OSAllocatedUnfairLock<[AnalyticsEvent]>(initialState: [])
        Analytics.sink.withLock { $0 = { event in events.withLock { $0.append(event) } } }
        let viewModel = makeViewModel(settings: AppSettings(keychainService: MockKeychainService()), service: nil)
        viewModel.goToNext()
        viewModel.currentStep = .permissions
        viewModel.goToPrevious()
        XCTAssertEqual(events.withLock { $0 }, [.onboardingStepViewed(.permissions), .onboardingStepViewed(.welcome)])
    }

    func testStrings_haveEnglishAndRussian() throws {
        let keys = [
            "settings.advanced.analytics", "settings.advanced.analytics.enable",
            "settings.advanced.analytics.hint", "settings.advanced.analytics.details"
        ]
        for localization in ["en", "ru"] {
            let path = try XCTUnwrap(Bundle.main.path(
                forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: localization
            ))
            let table = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in keys {
                let value = try XCTUnwrap(table[key], "\(key) has no \(localization) text")
                if localization == "ru" {
                    XCTAssertTrue(value.unicodeScalars.contains { (0x0400...0x04FF).contains($0.value) }, key)
                }
            }
        }
    }
}
