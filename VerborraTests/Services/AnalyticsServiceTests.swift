@testable import PostHog
import XCTest
@testable import Verborra

// MARK: - AnalyticsServiceTests (issue #31)

@MainActor
final class AnalyticsServiceTests: XCTestCase {
    private nonisolated static let key = "phc_test"
    private nonisolated static let host = "https://eu.i.posthog.com"

    /// Records what the service asks of the SDK.
    private final class SpyBackend: @unchecked Sendable {
        private let lock = NSLock()
        private var _starts: [PostHogConfig] = []
        private var _stops = 0
        private var _folderExistedAtStop: [Bool] = []
        private var _captures: [(name: String, properties: [String: String])] = []
        var folder: URL?

        var starts: [PostHogConfig] { lock.withLock { _starts } }
        var stops: Int { lock.withLock { _stops } }
        var folderExistedAtStop: [Bool] { lock.withLock { _folderExistedAtStop } }
        var captures: [(name: String, properties: [String: String])] { lock.withLock { _captures } }

        var backend: AnalyticsService.Backend {
            AnalyticsService.Backend(
                start: { config in self.lock.withLock { self._starts.append(config) } },
                stop: {
                    let exists = self.folder.map { FileManager.default.fileExists(atPath: $0.path) } ?? false
                    self.lock.withLock {
                        self._stops += 1
                        self._folderExistedAtStop.append(exists)
                    }
                },
                capture: { name, properties in self.lock.withLock { self._captures.append((name, properties)) } }
            )
        }
    }

    private var tempFolders: [URL] = []
    private var suiteNames: [String] = []

    override func tearDown() {
        Analytics.sink.withLock { $0 = nil }
        DiagnosticLogger.testEntrySink.withLock { $0 = nil }
        for folder in tempFolders {
            try? FileManager.default.removeItem(at: folder)
        }
        for name in suiteNames {
            UserDefaults().removePersistentDomain(forName: name)
        }
        tempFolders = []
        suiteNames = []
        super.tearDown()
    }

    /// A suite where onboarding is done, unless the test says otherwise.
    private func makeDefaults(onboardingCompleted: Bool = true) -> UserDefaults {
        let name = "AnalyticsServiceTests.\(UUID().uuidString)"
        suiteNames.append(name)
        let defaults = UserDefaults(suiteName: name)!
        defaults.set(onboardingCompleted, forKey: "onboardingCompleted")
        return defaults
    }

    private func makeStorageFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("AnalyticsServiceTests-\(UUID().uuidString)")
            .appendingPathComponent(Self.key)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("queued".utf8).write(to: folder.appendingPathComponent("queue"))
        tempFolders.append(folder.deletingLastPathComponent())
        return folder
    }

    private func makeService(
        key: String? = key,
        host: String? = host,
        isDebugBuild: Bool = false,
        defaults: UserDefaults? = nil,
        storageDirectory: URL? = nil,
        spy: SpyBackend,
        superProperties: [String: String] = [:]
    ) throws -> AnalyticsService {
        let folder = try storageDirectory ?? makeStorageFolder()
        spy.folder = folder
        return AnalyticsService(
            projectKey: key,
            host: host,
            isDebugBuild: isDebugBuild,
            defaults: defaults ?? makeDefaults(),
            storageDirectory: folder,
            backend: spy.backend,
            superProperties: superProperties
        )
    }

    private var hasSink: Bool {
        Analytics.sink.withLock { $0 != nil }
    }

    // MARK: Info.plist (A12)

    func testInfoPlistDeclaresPostHogKeys() {
        XCTAssertTrue(Bundle.main.infoDictionary?["PostHogProjectKey"] is String)
        XCTAssertTrue(Bundle.main.infoDictionary?["PostHogHost"] is String)
    }

    // MARK: SDK types in a hosted test (task 1.1)

    func testHostedTestCanBuildPostHogConfig() {
        let config = PostHogConfig(projectToken: "phc_test", host: "https://eu.i.posthog.com")
        XCTAssertEqual(config.host.absoluteString, "https://eu.i.posthog.com")
    }

    // MARK: Gating (A1, A2, A3)

    func testFreshDefaults_analyticsIsOn() {
        let saved = UserDefaults.standard.object(forKey: "analyticsEnabled")
        defer { UserDefaults.standard.set(saved, forKey: "analyticsEnabled") }
        UserDefaults.standard.removeObject(forKey: "analyticsEnabled")
        XCTAssertTrue(AppSettings(keychainService: MockKeychainService()).isAnalyticsEnabled)
    }

    func testApplyTrue_startsOnceAndInstallsTheSink() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        XCTAssertTrue(service.isAvailable)
        service.apply(enabled: true)
        service.apply(enabled: true)
        XCTAssertEqual(spy.starts.count, 1)
        XCTAssertTrue(service.isRunning)
        XCTAssertTrue(hasSink)
    }

    func testApplyFalse_neverStartsAndLeavesNoSink() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        service.apply(enabled: false)
        XCTAssertTrue(spy.starts.isEmpty)
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(hasSink)
    }

    /// Owner answer Q3: nothing is set up before onboarding completes, even with the switch on.
    func testOnboardingNotCompleted_startsNothing() throws {
        let spy = SpyBackend()
        let service = try makeService(defaults: makeDefaults(onboardingCompleted: false), spy: spy)
        service.apply(enabled: true)
        XCTAssertTrue(spy.starts.isEmpty)
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(hasSink)
    }

    func testEmptyKeyOrBadHost_isUnavailableAndNeverStarts() throws {
        let cases: [(String?, String?)] = [
            (nil, Self.host), ("", Self.host), (Self.key, "http://eu.i.posthog.com"), (Self.key, "not a url"),
            (Self.key, nil)
        ]
        for (key, host) in cases {
            let spy = SpyBackend()
            let service = try makeService(key: key, host: host, spy: spy)
            XCTAssertFalse(service.isAvailable, "\(String(describing: key)) \(String(describing: host))")
            service.apply(enabled: true)
            XCTAssertTrue(spy.starts.isEmpty)
            XCTAssertFalse(hasSink)
        }
    }

    func testEmptyKey_deletesNothing() throws {
        let spy = SpyBackend()
        let folder = try makeStorageFolder()
        let service = try makeService(key: "", storageDirectory: folder, spy: spy)
        service.apply(enabled: false)
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.appendingPathComponent("queue").path))
    }

    func testDebugBuild_startsOnlyWithTheDebugFlag() throws {
        let spy = SpyBackend()
        let defaults = makeDefaults()
        let service = try makeService(isDebugBuild: true, defaults: defaults, spy: spy)
        XCTAssertFalse(service.isAvailable)
        service.apply(enabled: true)
        XCTAssertTrue(spy.starts.isEmpty)
        defaults.set(true, forKey: AnalyticsService.debugFlagKey)
        XCTAssertTrue(service.isAvailable)
        service.apply(enabled: true)
        XCTAssertEqual(spy.starts.count, 1)
    }

    func testOff_deletesStorageBeforeStop() throws {
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        let folder = try XCTUnwrap(spy.folder)
        service.apply(enabled: true)
        service.apply(enabled: false)
        XCTAssertEqual(spy.stops, 1)
        XCTAssertEqual(spy.folderExistedAtStop, [false])
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(hasSink)
    }

    func testSetEnabled_storesLogsAndApplies() throws {
        let saved = UserDefaults.standard.object(forKey: "analyticsEnabled")
        defer { UserDefaults.standard.set(saved, forKey: "analyticsEnabled") }
        let capture = LogCapture()
        let restore = capture.install()
        defer { restore() }
        let settings = AppSettings(keychainService: MockKeychainService())
        settings.isAnalyticsEnabled = true
        let spy = SpyBackend()
        let service = try makeService(spy: spy)
        service.apply(enabled: true)

        service.setEnabled(false, settings: settings)
        XCTAssertFalse(settings.isAnalyticsEnabled)
        XCTAssertFalse(service.isRunning)
        XCTAssertFalse(hasSink)
        let changed = try XCTUnwrap(capture.entries("Usage statistics changed").first)
        XCTAssertEqual(changed.category, LogCategory.settings.rawValue)
        XCTAssertEqual(changed.metadata?["old"], "true")
        XCTAssertEqual(changed.metadata?["new"], "false")
        XCTAssertFalse(capture.entries("Usage statistics stopped").isEmpty)

        service.setEnabled(true, settings: settings)
        XCTAssertTrue(settings.isAnalyticsEnabled)
        XCTAssertTrue(service.isRunning)
        XCTAssertEqual(spy.starts.count, 2)
        XCTAssertEqual(capture.entries("Usage statistics started").count, 2)
    }

    func testCapture_addsSuperProperties() throws {
        let spy = SpyBackend()
        let supers = AnalyticsService.superProperties(version: "2.1.0", isDebugBuild: false)
        XCTAssertEqual(supers["environment"], "release")
        XCTAssertTrue(["arm64", "x86_64"].contains(supers["arch"] ?? ""))
        XCTAssertEqual(AnalyticsService.superProperties(version: "2.1.0-beta.1", isDebugBuild: false)["environment"],
                       "prerelease")
        XCTAssertEqual(AnalyticsService.superProperties(version: "2.1.0", isDebugBuild: true)["environment"], "debug")

        let service = try makeService(spy: spy, superProperties: supers)
        Analytics.capture(.featureUsed(.chatMessage))
        XCTAssertTrue(spy.captures.isEmpty, "nothing is sent before the service runs")
        service.apply(enabled: true)
        Analytics.capture(.featureUsed(.chatMessage))
        XCTAssertEqual(spy.captures.count, 1)
        XCTAssertEqual(spy.captures.first?.name, "feature_used")
        XCTAssertEqual(spy.captures.first?.properties["feature"], "chat_message")
        XCTAssertEqual(spy.captures.first?.properties["environment"], "release")
        XCTAssertNotNil(spy.captures.first?.properties["arch"])
    }

    // MARK: Settings tracker (A10)

    func testReportSettingChanges_sendsOnlyChangedTrackedKeys() throws {
        let spy = SpyBackend()
        let defaults = makeDefaults()
        let service = try makeService(defaults: defaults, spy: spy)
        service.apply(enabled: true)
        service.watchSettings()
        defaults.set("DEBUG", forKey: "logLevel")
        defaults.set("anything", forKey: "someUntrackedKey")
        service.reportSettingChanges()
        service.reportSettingChanges()
        XCTAssertEqual(spy.captures.map(\.name), ["setting_changed"])
        XCTAssertEqual(spy.captures.first?.properties["setting"], "log_level")
        XCTAssertFalse(spy.captures.first?.properties.values.contains("DEBUG") ?? true)
    }

    func testReportSettingChanges_sendsNothingWhileStopped() throws {
        let spy = SpyBackend()
        let defaults = makeDefaults()
        let service = try makeService(defaults: defaults, spy: spy)
        service.watchSettings()
        defaults.set("DEBUG", forKey: "logLevel")
        service.reportSettingChanges()
        service.apply(enabled: true)
        service.reportSettingChanges()
        XCTAssertTrue(spy.captures.isEmpty)
    }

    func testTrackedSettingNamesMatchTheValuePattern() {
        XCTAssertEqual(AnalyticsService.trackedSettings.count, 20)
        XCTAssertEqual(Set(AnalyticsService.trackedSettings.values).count, 20)
        for name in AnalyticsService.trackedSettings.values {
            XCTAssertNotNil(name.range(of: AnalyticsEvent.valuePattern, options: .regularExpression), name)
        }
    }

    // MARK: Scrub (A5)

    func testScrub_dropsUnknownEventsKeysAndFreeText() throws {
        XCTAssertNil(AnalyticsService.scrub(name: "$screen", properties: ["$screen_name": "Settings"]))
        XCTAssertNil(AnalyticsService.scrub(name: "Application Opened", properties: [:]))

        let planted: [String: Any] = [
            "feature": "chat_message",
            "transcript": "Meet me at 5 at the station",
            "prompt_text": "Turn this into a letter",
            "path": NSHomeDirectory(),
            "microphone": "Anna's AirPods Pro",
            "$timezone": "Europe/Berlin",
            "$device_name": "Anna's MacBook Pro",
            "$screen_width": 1512,
            "$set": ["name": "Anna"],
            "arch": "arm64",
            "environment": "release",
            "$lib": "posthog-ios",
            "$lib_version": "4.2.5",
            "$os_name": "macOS",
            "$os_version": "26.2.0",
            "$app_version": "2.1.0",
            "$app_build": "7",
            "$locale": "en-US",
            "$device_type": "Desktop",
            "$session_id": "0193a1b2-c3d4-7e5f-8a9b-0c1d2e3f4a5b",
            "$geoip_disable": true
        ]
        let kept = try XCTUnwrap(AnalyticsService.scrub(name: "feature_used", properties: planted))
        XCTAssertEqual(Set(kept.keys), [
            "feature", "arch", "environment", "$lib", "$lib_version", "$os_name", "$os_version", "$app_version",
            "$app_build", "$locale", "$device_type", "$session_id", "$geoip_disable"
        ])

        // A listed key with free text in it is dropped too.
        let freeText = try XCTUnwrap(AnalyticsService.scrub(
            name: "error_shown", properties: ["mode": "full", "stage": "recording", "error": "Disk \(NSHomeDirectory()) full"]
        ))
        XCTAssertEqual(Set(freeText.keys), ["mode", "stage"])
    }

    // MARK: SDK options (A6)

    func testMakeConfig_turnsEverythingOff() {
        let config = AnalyticsService.makeConfig(projectKey: Self.key, host: Self.host)
        XCTAssertEqual(config.projectToken, Self.key)
        XCTAssertEqual(config.host.absoluteString, Self.host)
        XCTAssertEqual(config.personProfiles, .never)
        XCTAssertTrue(config.disableGeoIp)
        XCTAssertFalse(config.setDefaultPersonProperties)
        XCTAssertFalse(config.captureApplicationLifecycleEvents)
        XCTAssertFalse(config.captureScreenViews)
        XCTAssertFalse(config.enableSwizzling)
        XCTAssertFalse(config.preloadFeatureFlags)
        XCTAssertFalse(config.sendFeatureFlagEvent)
        XCTAssertFalse(config.errorTrackingConfig.autoCapture)
        XCTAssertFalse(config.debug)
    }

    func testMakeConfig_installsScrubAsBeforeSend() throws {
        let config = AnalyticsService.makeConfig(projectKey: Self.key, host: Self.host)
        let planted = PostHogEvent(
            event: "feature_used",
            distinctId: "install",
            properties: ["feature": "chat_message", "$device_name": "Planted Mac"]
        )
        let sent = try XCTUnwrap(config.runBeforeSend(planted))
        XCTAssertNil(sent.properties["$device_name"])
        XCTAssertEqual(sent.properties["feature"] as? String, "chat_message")
        XCTAssertNil(config.runBeforeSend(PostHogEvent(
            event: "$screen", distinctId: "install", properties: ["$screen_name": "Settings"]
        )))
    }
}
