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
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }

    // MARK: - States

    /// One row height for idle, starting, recording, transcribing and formatting, so the content does not jump.
    private static let rowHeight: CGFloat = 40
    /// The most the fixed 120 pt window leaves for content: the error and no-microphone rows never grow past it.
    private static let contentHeight: CGFloat = 56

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
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(l10n.string("recording.noMicAccess.openSettings")) {
                viewModel.openSettings()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .frame(height: Self.contentHeight)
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

    /// One row inside the fixed window: the message takes up to three lines, the full text is in the tooltip,
    /// and the actions are icon buttons whose names are in the tooltip and the accessibility label.
    private func errorView(error: RecordingError) -> some View {
        let message = error.errorDescription ?? l10n.string("error.unknown")

        return HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 12))
                .foregroundStyle(.red)

            Text(message)
                .font(.callout)
                .foregroundStyle(.primary)
                .lineLimit(3)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
                .help(message)

            if error == .apiKeyNotConfigured || error.isModelUnavailable {
                iconButton("gearshape.fill", title: l10n.string("recording.error.openSettings")) {
                    viewModel.openSettings()
                }
            }

            if case .microphonePermissionDenied = error {
                iconButton("gearshape.fill", title: l10n.string("recording.error.openSystemSettings")) {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }

            if case .accessibilityNotGranted = error {
                iconButton("gearshape.fill", title: l10n.string("recording.error.openSystemSettings")) {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }

            if isRetryableError(error) {
                iconButton("arrow.clockwise", title: l10n.string("recording.error.retry")) {
                    viewModel.retryFromError()
                }
            }
        }
        .frame(height: Self.contentHeight)
    }

    private func iconButton(_ symbol: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.small)
        .help(title)
        .accessibilityLabel(title)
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
