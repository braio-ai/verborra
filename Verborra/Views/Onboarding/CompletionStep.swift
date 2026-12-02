import SwiftUI

struct CompletionStep: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(LocalizationManager.self) private var l10n

    var body: some View {
        // 10, not 16: the fixed-size window needs the room for the error reports (issue #30) and usage
        // statistics (issue #31) checkboxes
        VStack(spacing: 10) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)

            Text(l10n.string("onboarding.completion.title"))
                .font(.title)
                .fontWeight(.bold)

            Text(l10n.string("onboarding.completion.description"))
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            // spec 015 (FR-028): includes 🌐︎ for Fn shortcuts
            ShortcutText(text: ShortcutFormatter.string(GlobalShortcutStore.shared.current), size: 17, weight: .semibold)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 8).fill(.quaternary))

            // API Key section
            VStack(spacing: 8) {
                SecureField(l10n.string("onboarding.completion.apiKeyPlaceholder"), text: $viewModel.apiKeyInput)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 340)

                HStack(spacing: 8) {
                    Button(l10n.string("onboarding.completion.saveAndVerify")) {
                        viewModel.validateAndSaveAPIKey()
                    }
                    .disabled(viewModel.apiKeyInput.isEmpty || viewModel.apiKeyValidationState == .validating)

                    switch viewModel.apiKeyValidationState {
                    case .validating:
                        ProgressView()
                            .controlSize(.small)
                    case .success:
                        Label(l10n.string("onboarding.completion.keySaved"), systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                    case .error(let message):
                        Label(message, systemImage: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.caption)
                    case .idle:
                        EmptyView()
                    }
                }
            }
            .padding(.top, 4)

            // spec 015 (FR-005): asked once, applied when the user finishes onboarding
            if viewModel.asksLaunchAtLogin || viewModel.asksErrorReporting || viewModel.asksAnalytics {
                VStack(alignment: .leading, spacing: 4) {
                    if viewModel.asksLaunchAtLogin {
                        Toggle(l10n.string("onboarding.completion.launchAtLogin"), isOn: $viewModel.launchAtLoginChoice)
                            .toggleStyle(.checkbox)
                        if let error = viewModel.launchAtLoginError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    // Issue #30: unticked; what is sent is in the tooltip and in Settings › Advanced
                    if viewModel.asksErrorReporting {
                        Toggle(l10n.string("onboarding.completion.errorReports"), isOn: $viewModel.errorReportingChoice)
                            .toggleStyle(.checkbox)
                            .help(l10n.string("settings.advanced.errorReports.hint"))
                    }
                    // Issue #31: ticked; nothing is sent before the user leaves this step with it ticked
                    if viewModel.asksAnalytics {
                        Toggle(l10n.string("settings.advanced.analytics.enable"), isOn: $viewModel.analyticsChoice)
                            .toggleStyle(.checkbox)
                            .help(l10n.string("settings.advanced.analytics.hint"))
                    }
                }
            }

            Text(l10n.string("onboarding.completion.skipHint"))
                .font(.caption)
                .foregroundStyle(.tertiary)

            Spacer()
        }
        .padding(.horizontal, 40)
    }
}
