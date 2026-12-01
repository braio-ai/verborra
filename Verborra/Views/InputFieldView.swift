import SwiftUI

// MARK: - InputFieldView

/// The chat's message field (board 3.2): 1–5 lines, a placeholder and Send. Voice input starts from the
/// bottom bar's Continue; while it records the field shows the waveform, the remaining time and a stop button,
/// and a spinner while it transcribes.
struct InputFieldView: View {
    @Binding var text: String
    let inputRecordingState: InputRecordingState
    let audioLevel: Float
    let isEnabled: Bool

    let onSend: () -> Void
    let onStopVoice: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.overlayMotion) private var motion
    @FocusState private var isFocused: Bool
    private let l10n = LocalizationManager.shared

    private var isRecording: Bool {
        if case .recording = inputRecordingState { return true }
        return false
    }

    private var isProcessing: Bool {
        inputRecordingState == .processing
    }

    private var hasText: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        let shape = RoundedRectangle(cornerRadius: 21, style: .continuous)
        let dark = colorScheme == .dark
        // Board 3.2: a fixed blue, not the system accent; a 1 pt ring inside and a 3 pt halo outside.
        let focus = Color(hex: dark ? 0x0A84FF : 0x0A64D8)
        HStack(alignment: .bottom, spacing: 4) {
            if isRecording {
                HStack(spacing: 8) {
                    AudioWaveformView(audioLevel: audioLevel)
                        .frame(height: 24)

                    if case .recording(_, let remaining) = inputRecordingState {
                        let text = formatRemaining(remaining)
                        Text(text)
                            .font(.system(size: 12, weight: .semibold).monospacedDigit())
                            .foregroundStyle(palette.secondaryText)
                            .contentTransition(motion.isReduced ? .opacity : .numericText(countsDown: true))
                            .animation(.smooth(duration: 0.3), value: text)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 30, alignment: .leading)

                Button(action: onStopVoice) {
                    RoundedRectangle(cornerRadius: 2)
                        .frame(width: 9, height: 9)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(OverlayPillButtonStyle(kind: .softRed))
                .accessibilityLabel(l10n.string("overlay.tip.done"))
            } else {
                // Text input — starts at 1 line, grows up to 5 lines
                TextField(l10n.string("overlay.chat.placeholder"), text: $text, axis: .vertical)
                    .font(.system(size: 13.5))
                    .foregroundStyle(palette.text)
                    .lineLimit(1...5)
                    .textFieldStyle(.plain)
                    .focused($isFocused)
                    .disabled(!isEnabled || isProcessing)
                    .padding(.vertical, 6)
                    .frame(minHeight: 30)

                if isProcessing {
                    OverlaySpinner()
                        .frame(width: 30, height: 30)
                } else {
                    sendButton(palette)
                }
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 6)
        .padding(.vertical, 6)
        .frame(minHeight: 42)
        .background(palette.input, in: shape)
        .overlay(
            shape.strokeBorder(isFocused ? focus.opacity(0.9) : palette.inputEdge, lineWidth: isFocused ? 1 : 0.5)
        )
        .background(shape.inset(by: -1.5).stroke(focus.opacity(isFocused ? (dark ? 0.28 : 0.20) : 0), lineWidth: 3))
        .animation(.easeOut(duration: 0.15), value: isFocused)
        .padding(.horizontal, 12)
        .padding(.top, 2)
        .padding(.bottom, 10)
    }

    private func sendButton(_ palette: OverlayPalette) -> some View {
        let active = hasText && isEnabled
        return Button(action: onSend) {
            Image(systemName: "arrow.up")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(active ? (colorScheme == .dark ? Color(hex: 0x1D1D1F) : .white) : palette.secondaryText)
                .frame(width: 30, height: 30)
                .background(active ? palette.text : palette.pill, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!active || isProcessing)
        .animation(.easeOut(duration: 0.15), value: active)
        .help(l10n.string("overlay.chat.send"))
        .accessibilityLabel(l10n.string("overlay.chat.send"))
    }

    private func formatRemaining(_ remaining: TimeInterval) -> String {
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
