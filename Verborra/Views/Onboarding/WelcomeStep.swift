import SwiftUI

struct WelcomeStep: View {
    @Environment(LocalizationManager.self) private var l10n

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)

            Text(l10n.string("onboarding.welcome.title"))
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text(l10n.string("onboarding.welcome.description"))
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer()
        }
        .padding(.horizontal, 40)
    }
}
