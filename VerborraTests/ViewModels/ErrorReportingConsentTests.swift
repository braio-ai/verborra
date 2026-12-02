import XCTest
@testable import Verborra

// MARK: - ErrorReportingConsentTests (issue #30, A4)

@MainActor
final class ErrorReportingConsentTests: XCTestCase {
    private static let keys = ["onboardingCompleted", "launchAtLogin", "errorReportingEnabled",
                               "errorReportingPromptAnswered"]
    private var saved: [Any?] = []
    private var tempFolders: [URL] = []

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
        RemoteSinkTestLock.lock.lock()
        saved = Self.keys.map { UserDefaults.standard.object(forKey: $0) }
        Self.keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }

    override func tearDown() {
        for (key, value) in zip(Self.keys, saved) {
            UserDefaults.standard.set(value, forKey: key)
        }
        DiagnosticLogger.remoteSink.withLock { $0 = nil }
        RemoteSinkTestLock.lock.unlock()
        tempFolders.forEach { try? FileManager.default.removeItem(at: $0) }
        super.tearDown()
    }

    private func makeService(dsn: String = "https://key@o0.ingest.de.sentry.io/0") -> ErrorReportingService {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("ErrorReportingConsentTests-\(UUID().uuidString)")
        tempFolders.append(folder)
        return ErrorReportingService(
            dsn: dsn,
            isDebugBuild: false,
            defaults: .standard,
            cacheDirectory: folder,
            backend: .init(start: { _ in }, close: {}, capture: { _, _ in }),
            redactions: { [] }
        )
    }

    private func makeViewModel(settings: AppSettings, service: ErrorReportingService?) -> OnboardingViewModel {
        OnboardingViewModel(
            audioCaptureService: MockAudioCaptureService(),
            appSettings: settings,
            loginItemService: StubLoginItemService(),
            errorReporting: service
        )
    }

    func testChoice_startsUnticked_andIsAskedWhenAvailable() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let viewModel = makeViewModel(settings: settings, service: makeService())
        XCTAssertFalse(viewModel.errorReportingChoice)
        XCTAssertTrue(viewModel.asksErrorReporting)
        XCTAssertFalse(makeViewModel(settings: settings, service: makeService(dsn: "")).asksErrorReporting)
        XCTAssertFalse(makeViewModel(settings: settings, service: nil).asksErrorReporting)
    }

    func testCompleteOnboarding_ticked_enablesAndAnswers() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let service = makeService()
        let viewModel = makeViewModel(settings: settings, service: service)
        viewModel.errorReportingChoice = true
        viewModel.completeOnboarding()
        XCTAssertTrue(settings.isErrorReportingEnabled)
        XCTAssertTrue(settings.hasAnsweredErrorReportingPrompt)
        XCTAssertTrue(service.isRunning)
    }

    func testCompleteOnboarding_unticked_onlyAnswers() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let service = makeService()
        makeViewModel(settings: settings, service: service).completeOnboarding()
        XCTAssertFalse(settings.isErrorReportingEnabled)
        XCTAssertTrue(settings.hasAnsweredErrorReportingPrompt)
        XCTAssertFalse(service.isRunning)
    }

    func testNeedsPrompt_onlyAfterOnboarding_whenAvailable_andUnanswered() {
        let settings = AppSettings(keychainService: MockKeychainService())
        let service = makeService()
        XCTAssertTrue(service.needsPrompt(onboardingCompleted: true, answered: false))
        XCTAssertFalse(service.needsPrompt(onboardingCompleted: false, answered: false))
        XCTAssertFalse(service.needsPrompt(onboardingCompleted: true, answered: true))
        XCTAssertFalse(makeService(dsn: "").needsPrompt(onboardingCompleted: true, answered: false))

        service.recordAnswer(false, settings: settings)
        XCTAssertFalse(service.needsPrompt(
            onboardingCompleted: true, answered: settings.hasAnsweredErrorReportingPrompt
        ))
        XCTAssertFalse(settings.isErrorReportingEnabled)
    }

    func testStrings_haveEnglishAndRussian() throws {
        let keys = [
            "settings.advanced.errorReports", "settings.advanced.errorReports.enable",
            "settings.advanced.errorReports.hint", "settings.advanced.errorReports.unavailable",
            "onboarding.completion.errorReports", "errorReports.prompt.title", "errorReports.prompt.message",
            "errorReports.prompt.send", "errorReports.prompt.notNow"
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
