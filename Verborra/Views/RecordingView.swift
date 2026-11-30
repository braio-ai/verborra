import SwiftUI

// MARK: - RecordingView

struct RecordingView: View {
    @Bindable var viewModel: RecordingViewModel
    private let l10n = LocalizationManager.shared
    private let permissionManager = PermissionManager.shared

    var body: some View {
        VStack(spacing: 16) {
            if permissionManager.microphoneStatus != .granted {
                noMicrophoneAccessView
            } else {
                switch viewModel.state {
                case .idle:
                    idleView
                case .starting:
                    startingView
                case .recording(let duration, let remaining):
                    recordingView(duration: duration, remaining: remaining)
                case .transcribing:
                    transcribingView
                case .formatting:
                    formattingView
                case .error(let error):
                    errorView(error: error)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .padding(.top, 6)
    }

    // MARK: - States

    /// One row height for idle, starting, recording, transcribing and formatting, so the content does not jump.
    private static let rowHeight: CGFloat = 40

    private var noMicrophoneAccessView: some View {
        HStack(spacing: 8) {
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 16))
                .foregroundStyle(.red)

            VStack(alignment: .leading, spacing: 2) {
                Text(l10n.string("recording.noMicAccess.title"))
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(l10n.string("recording.noMicAccess.description"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(l10n.string("recording.noMicAccess.openSettings")) {
                viewModel.openSettings()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
    }

    private var idleView: some View {
        HStack(spacing: 8) {
            Image(systemName: "mic.fill")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)

            Text(l10n.string("recording.idle.hint"))
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(height: Self.rowHeight)
        .help(l10n.string("recording.idle.maxDuration", args: viewModel.settings.maxRecordingDuration.displayName))
    }

    private func recordingView(duration: TimeInterval, remaining: TimeInterval) -> some View {
        let isWarning = remaining <= 30 && remaining > 0

        return HStack(spacing: 8) {
            AudioWaveformView(audioLevel: viewModel.audioLevel)
                .frame(height: Self.rowHeight)

            Text(formatRemaining(remaining))
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(isWarning ? Color(hex: 0xD94040) : Color(hex: 0x9A9A9A))
                .fixedSize()
        }
    }

    /// "Starting microphone…", or "Switching to <name>…" during a microphone switch (spec 015, US9).
    private var startingCaption: String {
        if case .switching(let name) = viewModel.startKind {
            return l10n.string("recording.switching", args: name)
        }
        return l10n.string("recording.starting")
    }

    private var startingView: some View {
        progressRow(startingCaption)
    }

    private var transcribingView: some View {
        progressRow(l10n.string("recording.transcribing"))
    }

    private var formattingView: some View {
        progressRow(l10n.string("recording.formatting"))
    }

    private func progressRow(_ caption: String) -> some View {
        HStack(spacing: 8) {
            ProgressView()
                .controlSize(.small)
            Text(caption)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(height: Self.rowHeight)
    }

    private func errorView(error: RecordingError) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.red)

                Text(error.errorDescription ?? l10n.string("error.unknown"))
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 8) {
                if error == .apiKeyNotConfigured || error.isModelUnavailable {
                    Button(l10n.string("recording.error.openSettings")) {
                        viewModel.openSettings()
                    }
                    .buttonStyle(.borderedProminent)
                }

                if case .microphonePermissionDenied = error {
                    Button(l10n.string("recording.error.openSystemSettings")) {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }

                if case .accessibilityNotGranted = error {
                    Button(l10n.string("recording.error.openSystemSettings")) {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }

                if isRetryableError(error) {
                    Button {
                        viewModel.retryFromError()
                    } label: {
                        Label(l10n.string("recording.error.retry"), systemImage: "arrow.clockwise.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .controlSize(.small)
        }
    }

    // MARK: - Helpers

    private func isRetryableError(_ error: RecordingError) -> Bool {
        switch error {
        case .transcriptionFailed, .formattingFailed, .networkUnavailable, .silenceDetected, .emptyTranscription,
             .recordingStartFailed:
            return true
        default:
            return false
        }
    }

    private func formatRemaining(_ remaining: TimeInterval) -> String {
        let total = max(0, Int(remaining))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
