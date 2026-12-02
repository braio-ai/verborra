import SwiftUI

// MARK: - AudioWaveformView (014, issue #5)
//
// Voice level indicator: round-capped bars 3 pt wide with a 2.5 pt gap, in the label colour, taller bars
// darker (opacity 22–62 %), faded at both edges. Bar heights follow the audio level through the square-root
// curve `mapAmplitude` (014) times `displayGain`, inside a range that scales with the container: 6–30 pt in a
// 32 pt container, 9–45 pt in the floating window's 48 pt one (the owner asked for a larger, livelier wave).
// In Ready (`isIdle`) the bars ripple slowly left to right (handoff §7.4).

struct AudioWaveformView: View {
    let audioLevel: Float
    var barCount = 30
    var isIdle = false

    @Environment(\.overlayMotion) private var motion
    @Environment(\.colorScheme) private var colorScheme

    /// The design's row: bars 6–30 pt in a 32 pt container.
    private static let designHeight: CGFloat = 32
    private static let designRange: ClosedRange<CGFloat> = 6...30
    private static let idleHeight: CGFloat = 4
    private static let barWidth: CGFloat = 3
    private static let barGap: CGFloat = 2.5
    /// Lifts quiet speech: a normal voice reaches about 90 % of the range instead of 50 %.
    static let displayGain = 1.8

    var body: some View {
        GeometryReader { proxy in
            let scale = max(proxy.size.height, Self.designHeight) / Self.designHeight
            let range = (Self.designRange.lowerBound * scale)...(Self.designRange.upperBound * scale)
            Group {
                if isIdle {
                    idleBars
                } else {
                    levelBars(range: range)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .frame(minHeight: Self.designHeight)
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black, location: 0.18),
                    .init(color: .black, location: 0.82),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
        .accessibilityHidden(true)
    }

    private var barColor: Color { OverlayPalette(colorScheme).text }

    private func levelBars(range: ClosedRange<CGFloat>) -> some View {
        let level = Float(Double(audioLevel) * motion.waveformAmplitude)
        let heights = Self.barHeights(level: level, count: barCount, range: range)
        return HStack(spacing: Self.barGap) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .fill(barColor.opacity(Self.barOpacity(height: heights[index], range: range)))
                    .frame(width: Self.barWidth, height: heights[index])
            }
        }
        .animation(.easeOut(duration: 0.1), value: audioLevel)
    }

    private var idleBars: some View {
        TimelineView(.animation) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            HStack(spacing: Self.barGap) {
                ForEach(0..<barCount, id: \.self) { index in
                    let bar = Self.idleBar(time: time, index: index)
                    Capsule()
                        .fill(barColor.opacity(bar.opacity))
                        .frame(width: Self.barWidth, height: Self.idleHeight)
                        .scaleEffect(x: 1, y: motion.isReduced ? 1 : bar.scale)
                }
            }
        }
    }

    /// Bar heights for `level`: a centre-weighted envelope with a per-bar variation; all at the minimum in silence.
    static func barHeights(level: Float, count: Int, range: ClosedRange<CGFloat> = 6...30) -> [CGFloat] {
        let display = min(mapAmplitude(level) * displayGain, 1)
        let span = range.upperBound - range.lowerBound
        return (0..<count).map { index in
            let position = count > 1 ? Double(index) / Double(count - 1) : 0.5
            let envelope = 0.35 + 0.65 * sin(.pi * position)
            let variation = 0.55 + 0.45 * abs(sin(Double(index) * 1.7 + display * 6))
            return range.lowerBound + span * CGFloat(display * envelope * variation)
        }
    }

    /// Taller bars are darker: 22 % at the minimum height, 60 % at the maximum.
    static func barOpacity(height: CGFloat, range: ClosedRange<CGFloat>) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0.22 }
        let share = min(max((height - range.lowerBound) / span, 0), 1)
        return 0.22 + 0.40 * Double(share)
    }

    /// The idle ripple: each bar breathes over 2.2 s (opacity 0.22 ↔ 0.55, height × 1 ↔ 1.9), 0.06 s after its
    /// left neighbour.
    static func idleBar(time: TimeInterval, index: Int) -> (scale: CGFloat, opacity: Double) {
        let loops = OverlayMotion.standard.loops
        var phase = ((time - Double(index) * loops.idleStagger) / loops.idlePeriod).truncatingRemainder(dividingBy: 1)
        if phase < 0 { phase += 1 }
        let value = (1 - cos(2 * .pi * phase)) / 2
        return (1 + CGFloat(loops.idleMaxScale - 1) * CGFloat(value), 0.22 + 0.33 * value)
    }

    /// Pure amplitude-mapping curve. Exposed as `static` so it can be unit
    /// tested directly (see `AudioAmplitudeMappingTests`).
    /// - Parameter level: linear audio level in `[0.0, 1.0]`. Out-of-range
    ///   values are clamped to the unit interval.
    /// - Returns: display amplitude in `[0.0, 1.0]` after applying the
    ///   `pow(level, 0.5)` curve.
    static func mapAmplitude(_ level: Float) -> Double {
        let clamped = max(0.0, min(1.0, Double(level)))
        return pow(clamped, 0.5)
    }
}
