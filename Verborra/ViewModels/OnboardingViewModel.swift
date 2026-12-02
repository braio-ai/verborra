import AVFoundation
import Foundation
import SwiftUI

// MARK: - OnboardingServiceProtocol

@MainActor
protocol OnboardingServiceProtocol {
    var shouldShowOnboarding: Bool { get }
    var currentStep: OnboardingStep { get set }
    func completeOnboarding()
    func resetOnboarding()
}

// MARK: - OnboardingViewModel

@MainActor
@Observable
final class OnboardingViewModel: OnboardingServiceProtocol {
    var currentStep: OnboardingStep {
        didSet {
            // Issue #31: dropped while usage statistics do not run (a fresh install before the last step)
            if currentStep != oldValue { Analytics.capture(.onboardingStepViewed(currentStep)) }
            // The box shows the switch as it is now: Settings › Advanced may have turned it off during onboarding.
            if currentStep.isLast { analyticsChoice = appSettings.isAnalyticsEnabled }
        }
    }
    var audioLevel: Float = 0.0
    /// spec 015 (US1): "Start Verborra at login" on the completion step, on by default.
    var launchAtLoginChoice: Bool = true
    var launchAtLoginError: String?
    /// The login question is asked only on the first completed onboarding.
    var asksLaunchAtLogin: Bool { !appSettings.isOnboardingCompleted }
    /// Issue #30: "Send crash and error reports" on the completion step, unticked: consent is never pre-given.
    var errorReportingChoice: Bool = false
    /// Asked when this build can report and the user has not answered yet.
    var asksErrorReporting: Bool {
        guard let errorReporting else { return false }
        return errorReporting.isAvailable && !appSettings.hasAnsweredErrorReportingPrompt
    }
    /// Issue #31: "Share anonymous usage statistics" on the completion step, ticked on a fresh install (ADR-0008);
    /// a reshown onboarding starts from the stored switch, so an earlier opt-out survives.
    var analyticsChoice: Bool
    /// Asked on the first onboarding of a build that can send.
    var asksAnalytics: Bool {
        guard let analytics else { return false }
        return analytics.isAvailable && !appSettings.isOnboardingCompleted
    }
    private let loginItemService: LoginItemServiceProtocol
    private let errorReporting: ErrorReportingService?
    private let analytics: AnalyticsService?
    private let log = DiagnosticLogger.logger(for: .lifecycle)

    // T014 [US2]: Use PermissionManager instead of local state (FR-015)
    var isMicrophoneGranted: Bool {
        PermissionManager.shared.microphoneStatus == .granted
    }
    var isAccessibilityGranted: Bool {
        PermissionManager.shared.accessibilityStatus == .granted
    }

    // API key validation (US1)
    var apiKeyInput: String = ""
    var apiKeyValidationState: APIKeyValidationState = .idle
    let appSettings: AppSettings

    enum APIKeyValidationState: Equatable {
        case idle
        case validating
        case success
        case error(String)
    }

    private let audioCaptureService: AudioCaptureServiceProtocol
    private let apiKeyValidationService: APIKeyValidationServiceProtocol

    var shouldShowOnboarding: Bool {
        !appSettings.isOnboardingCompleted
    }

    init(
        audioCaptureService: AudioCaptureServiceProtocol? = nil,
        appSettings: AppSettings = AppSettings(),
        apiKeyValidationService: APIKeyValidationServiceProtocol = APIKeyValidationService(),
        loginItemService: LoginItemServiceProtocol? = nil,
        errorReporting: ErrorReportingService? = nil,
        analytics: AnalyticsService? = nil
    ) {
        self.audioCaptureService = audioCaptureService ?? AudioCaptureService()
        self.appSettings = appSettings
        self.loginItemService = loginItemService ?? LoginItemService(intentStore: appSettings)
        self.apiKeyValidationService = apiKeyValidationService
        self.errorReporting = errorReporting
        self.analytics = analytics
        self.analyticsChoice = appSettings.isAnalyticsEnabled
        self.currentStep = .welcome
    }

    // MARK: - Navigation

    func goToNext() {
        if currentStep.isLast {
            completeOnboarding()
        } else if let next = currentStep.next {
            currentStep = next
        }
    }

    func goToPrevious() {
        if let previous = currentStep.previous {
            currentStep = previous
        }
    }

    func completeOnboarding() {
        // spec 015 (FR-005): ask once — apply the choice before onboarding is marked complete.
        // Onboarding is shown again when the microphone permission is missing; don't override
        // an earlier choice then. A failure is logged but doesn't block finishing onboarding.
        if asksLaunchAtLogin {
            loginItemService.setEnabled(launchAtLoginChoice)
            launchAtLoginError = loginItemService.lastError
        }
        if asksErrorReporting {
            errorReporting?.recordAnswer(errorReportingChoice, settings: appSettings)
        }
        let asksAnalytics = asksAnalytics
        appSettings.isOnboardingCompleted = true
        // Issue #31 (Q3): applied after onboarding is marked complete, the service's condition to start;
        // unticked stops it before `onboarding_completed`, which is then dropped.
        if asksAnalytics {
            analytics?.setEnabled(analyticsChoice, settings: appSettings)
        }
        // Choices written by onboarding are not setting changes: take a new snapshot of the tracked settings.
        analytics?.watchSettings()
        Analytics.capture(.onboardingCompleted(
            apiKeySaved: appSettings.hasApiKey,
            microphoneGranted: isMicrophoneGranted,
            accessibilityGranted: isAccessibilityGranted,
            launchAtLogin: loginItemService.status == .enabled,
            errorReports: appSettings.isErrorReportingEnabled
        ))
        stopMicTest()
    }

    func resetOnboarding() {
        appSettings.isOnboardingCompleted = false
        currentStep = .welcome
    }

    // MARK: - API Key Validation (US1)

    var hasValidApiKey: Bool {
        apiKeyValidationState == .success
    }

    func validateAndSaveAPIKey() {
        guard !apiKeyInput.isEmpty else { return }
        apiKeyValidationState = .validating

        Task { @MainActor in
            do {
                let isValid = try await apiKeyValidationService.validate(apiKey: apiKeyInput)
                if isValid {
                    appSettings.apiKey = apiKeyInput
                    apiKeyValidationState = .success
                } else {
                    apiKeyValidationState = .error(LocalizationManager.shared.string("onboarding.completion.keyInvalid"))
                }
            } catch {
                apiKeyValidationState = .error(error.localizedDescription)
            }
        }
    }

    // MARK: - Microphone Test

    private var levelTimer: Timer?

    func startMicTest() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await audioCaptureService.startRecording(deviceID: nil, maxDuration: .oneMinute)
                // T027: Timer already on main thread — use updateLevelsFromAtomic (FR-019)
                levelTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
                    MainActor.assumeIsolated {
                        guard let self else { return }
                        self.audioCaptureService.updateLevelsFromAtomic()
                        self.audioLevel = self.audioCaptureService.audioLevel
                    }
                }
                // T028: Subscribe to device errors
                audioCaptureService.onDeviceError = { @Sendable [weak self] _, _ in
                    guard let self else { return }
                    self.stopMicTest()
                    // Could set an error state here if needed
                }
            } catch {
                audioLevel = 0
            }
        }
    }

    func stopMicTest() {
        levelTimer?.invalidate()
        levelTimer = nil
        audioCaptureService.resetRecording()
        audioLevel = 0
    }

    /// T029: Cleanup resources when onboarding window closes (FR-020)
    func cleanup() {
        stopMicTest()
    }
}
