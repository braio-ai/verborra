import SwiftUI

// MARK: - PermissionsStep

struct PermissionsStep: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(LocalizationManager.self) private var l10n

    private let permissionManager = PermissionManager.shared

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Text(l10n.string("onboarding.permissions.title"))
                .font(.title2)
                .fontWeight(.bold)

            Text(l10n.string("onboarding.permissions.description"))
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 12) {
                // Accessibility via PermissionStatusView
                PermissionStatusView(permissionType: .accessibility)

                // Microphone via PermissionStatusView
                PermissionStatusView(permissionType: .microphone)
            }
            .padding(.horizontal, 20)

            Spacer()
        }
        .padding(.horizontal, 40)
        .onAppear {
            // Start monitoring via PermissionManager
            permissionManager.startMonitoring()
        }
        .onDisappear {
            permissionManager.stopMonitoring()
        }
        // Activate window on permission status change
        .onChange(of: permissionManager.microphoneStatus) { _, _ in
            NSApp.activate(ignoringOtherApps: true)
        }
        .onChange(of: permissionManager.accessibilityStatus) { _, _ in
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
