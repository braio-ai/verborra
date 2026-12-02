import SwiftUI

// MARK: - RecordingView

/// The compact window's 64 pt top row (board 2.2), driven by `OverlayStatus`: Ready, Starting, Recording,
/// Processing or a notice. The row swaps with the status motion and VoiceOver hears each status once.
/// Issue #28: Starting draws the grey Ready look of the level row, which turns into Recording without a swap.
struct RecordingView: View {
    @Bindable var viewModel: RecordingViewModel
    private let l10n = LocalizationManager.shared
    private let permissionManager = PermissionManager.shared

    @Environment(\.colorScheme) private var colorScheme

    private var status: OverlayStatus {
        OverlayStatus.resolve(
            state: viewModel.state,
            microphoneGranted: permissionManager.microphoneStatus == .granted,
            phase: viewModel.windowPhase
        )
    }

    var body: some View {
        let status = status
        ZStack {
            row(for: status)
                .id(Self.rowKey(for: status))
                .transition(.identity)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .onChange(of: status) { _, newStatus in
            if let text = newStatus.announcement {
                AccessibilityNotification.Announcement(text).post()
            }
        }
    }

    /// One identity per layout and caption, so a swap plays on a real change but never on a timer tick.
    /// Connecting, Ready and recording are one level row (issue #28, R6).
    static func rowKey(for status: OverlayStatus) -> String {
        switch status {
        case .ready, .starting, .recording: return "level"
        case .transcribing: return "transcribing"
        case .formatting: return "formatting"
        case .notice(let notice): return "notice." + notice.title + (notice.hint ?? "")
        }
    }

    @ViewBuilder
    private func row(for status: OverlayStatus) -> some View {
        switch status {
        case .ready, .starting:
            levelRow(isRecording: false)
        case .recording:
            levelRow(isRecording: true)
        case .transcribing:
            progressRow(l10n.string("recording.transcribing"))
        case .formatting:
            progressRow(l10n.string("recording.formatting"))
        case .notice(let notice):
            OverlayNoticeRow(notice: notice) { Self.perform($0, on: viewModel) }
        }
    }

    // MARK: - Rows

    private func levelRow(isRecording: Bool) -> some View {
        let palette = OverlayPalette(colorScheme)
        return HStack(spacing: 12) {
            ZStack {
                Circle().fill(isRecording ? palette.recordRed.opacity(0.16) : palette.pill)
                if isRecording {
                    RecordDot(color: palette.recordRed)
                } else {
                    Circle().fill(palette.secondaryText).frame(width: 9, height: 9)
                }
            }
            .frame(width: 32, height: 32)

            AudioWaveformView(audioLevel: viewModel.audioLevel, barCount: 40, isIdle: !isRecording)
                .frame(height: 48)
                .frame(maxWidth: .infinity)

            OverlayTimerText(viewModel: viewModel, isRecording: isRecording, size: 14)
        }
        .padding(.horizontal, 16)
        .help(l10n.string("recording.idle.maxDuration", args: viewModel.settings.maxRecordingDuration.displayName))
    }

    private func progressRow(_ caption: String) -> some View {
        let palette = OverlayPalette(colorScheme)
        return HStack(spacing: 12) {
            OverlaySpinner()
                .frame(width: 32, height: 32)
                .background(palette.pill, in: Circle())

            VStack(alignment: .leading, spacing: 7) {
                Text(caption)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                IndeterminateBar()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(caption)
        .accessibilityAddTraits(.updatesFrequently)
    }

    // MARK: - Actions

    /// A notice's action, in the compact top row and in the chat.
    static func perform(_ action: OverlayNotice.Action, on viewModel: RecordingViewModel) {
        switch action {
        case .openSettings: viewModel.openSettings()
        case .openMicrophonePrivacy: Self.openPrivacyPane("Privacy_Microphone")
        case .openAccessibilityPrivacy: Self.openPrivacyPane("Privacy_Accessibility")
        case .retry: viewModel.retryFromError()
        case .dismiss: viewModel.clearError()
        }
    }

    static func openPrivacyPane(_ anchor: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }

}

// MARK: - OverlayTimerText

/// The app counts down: Ready shows the full time in grey; the last 30 s are in the warning colour. Used by the
/// full window and the pill (issue #4).
struct OverlayTimerText: View {
    let viewModel: RecordingViewModel
    let isRecording: Bool
    let size: CGFloat

    @Environment(\.overlayMotion) private var motion
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        var remaining = viewModel.settings.maxRecordingDuration.timeInterval
        if case .recording(_, let left) = viewModel.state { remaining = left }
        let isWarning = isRecording && remaining <= 30 && remaining > 0
        // Running time is muted (70 % label colour, owner's call), still a step darker than Ready's grey.
        let color = !isRecording ? palette.secondaryText : isWarning ? palette.warning : palette.text.opacity(0.7)
        let text = Self.format(remaining)
        return Text(text)
            .font(.system(size: size, weight: .semibold).monospacedDigit())
            .foregroundStyle(color)
            .fixedSize()
            // Each changed digit rolls to the next value; keyed on the text, so the 10 Hz state ticks do not restart it.
            .contentTransition(motion.isReduced ? .opacity : .numericText(countsDown: true))
            .animation(.smooth(duration: 0.3), value: text)
    }

    private static func format(_ remaining: TimeInterval) -> String {
        let total = max(0, Int(remaining))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

// MARK: - OverlayNoticeRow (issue #5)

/// An error in the window: orange slot, title, hint and at most one action; the full message is in the
/// tooltip and the accessibility label. Used in the compact top row and above the chat input.
struct OverlayNoticeRow: View {
    let notice: OverlayNotice
    let onAction: (OverlayNotice.Action) -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        HStack(spacing: 12) {
            Image(systemName: notice.symbol)
                .font(.system(size: Self.glyphSize(notice.symbol), weight: .semibold))
                .foregroundStyle(palette.warning)
                .frame(width: 32, height: 32)
                .background(palette.warningFill, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(notice.title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                if let hint = notice.hint {
                    Text(hint)
                        .font(.system(size: 12))
                        .lineSpacing(1)
                        .foregroundStyle(palette.secondaryText)
                        .lineLimit(2)
                        .truncationMode(.tail)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .help(notice.fullMessage)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(notice.title)
            .accessibilityValue(notice.fullMessage)

            if let action = notice.action, let title = notice.actionTitle {
                Button {
                    onAction(action)
                } label: {
                    HStack(spacing: 5) {
                        if let symbol = notice.actionSymbol {
                            Image(systemName: symbol)
                                .font(.system(size: 10.5, weight: .semibold))
                        }
                        Text(title)
                            .font(.system(size: 12.5, weight: .semibold))
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .padding(.leading, 10)
                    .padding(.trailing, 12)
                    .frame(height: 28)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: .notice))
                // Its own width, at most 160 pt; the title and hint take everything up to it.
                .modifier(WidthCap(max: 160))
                .layoutPriority(1)
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 14)
    }

    /// Optical sizes against the board's 16 pt icon box.
    private static func glyphSize(_ symbol: String) -> CGFloat {
        switch symbol {
        case "mic.slash": return 13
        case "exclamationmark.circle": return 14
        default: return 16
        }
    }
}

/// Sizes its content to its own width, but at most `max`: unlike `.frame(maxWidth:)` it never takes the spare width.
private struct WidthCap: ViewModifier {
    let max: CGFloat

    func body(content: Content) -> some View {
        CapLayout(max: max) { content }
    }

    private struct CapLayout: Layout {
        let max: CGFloat

        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            let width = Swift.min(proposal.width ?? max, max)
            return subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: proposal.height)) ?? .zero
        }

        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        }
    }
}
