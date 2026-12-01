import SwiftUI

// MARK: - Motion environment (issue #5)

extension EnvironmentValues {
    /// The floating window's motion tokens; `OverlayContentView` sets it from Reduce Motion, nothing else reads
    /// Reduce Motion itself.
    @Entry var overlayMotion: OverlayMotion = .standard
}

extension OverlayMotion {
    /// The spring, or the cross-fade under Reduce Motion.
    func animation(_ spring: SpringSpec, delay: Double = 0) -> Animation {
        let base: Animation = isReduced
            ? .easeInOut(duration: crossFade)
            : .spring(response: spring.response, dampingFraction: spring.damping)
        return base.delay(isReduced ? 0 : delay)
    }

    func easeOut(_ duration: Double, delay: Double = 0) -> Animation {
        isReduced ? .easeInOut(duration: crossFade) : .easeOut(duration: duration).delay(delay)
    }

    func easeIn(_ duration: Double, delay: Double = 0) -> Animation {
        isReduced ? .easeInOut(duration: crossFade) : .easeIn(duration: duration).delay(delay)
    }

    /// Board 2.3: `cubic-bezier(.5, 0, .2, 1)`.
    func shrink(_ duration: Double, delay: Double = 0) -> Animation {
        isReduced ? .easeInOut(duration: crossFade) : .timingCurve(0.5, 0, 0.2, 1, duration: duration).delay(delay)
    }
}

// MARK: - Value change (issue #5)

/// The old value goes up and out, the new one comes in from below; both blur and scale (board 1.4).
struct BlurSwapTransition: Transition {
    let travel: CGFloat
    let scale: CGFloat
    let blur: CGFloat

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .opacity(phase.isIdentity ? 1 : 0)
            .blur(radius: phase.isIdentity ? 0 : blur)
            .scaleEffect(phase.isIdentity ? 1 : scale)
            .offset(y: phase == .willAppear ? travel : phase == .didDisappear ? -travel : 0)
    }

    /// A pill value (language, prompt, primary action): out 0.3 s ease-in, in on the swap spring.
    static func value(_ motion: OverlayMotion) -> some Transition {
        let swap = BlurSwapTransition(travel: motion.swap.travel, scale: motion.swap.scale, blur: motion.swap.blur)
        return AsymmetricTransition(
            insertion: swap.animation(motion.animation(motion.swap.inSpring)),
            removal: swap.animation(motion.easeIn(motion.swap.outDuration))
        )
    }

    /// The top row: content from 12 below with blur 10 in 0.55 s ease-out.
    static func status(_ motion: OverlayMotion) -> some Transition {
        let swap = BlurSwapTransition(travel: motion.swap.statusTravel, scale: 1, blur: motion.swap.statusBlur)
        return AsymmetricTransition(
            insertion: swap.animation(motion.easeOut(motion.swap.statusDuration)),
            removal: swap.animation(motion.easeIn(motion.swap.outDuration))
        )
    }
}

// MARK: - Jelly (issue #5)

private struct JellyScale: Equatable {
    var x: Double = 1
    var y: Double = 1
}

extension View {
    /// Squash and stretch through `keyframes` when `trigger` changes; stays at scale 1 when the list is empty.
    func overlayJelly<T: Equatable>(
        trigger: T,
        keyframes: [JellyKeyframe],
        duration: Double,
        delay: Double = 0,
        anchor: UnitPoint = .center
    ) -> some View {
        keyframeAnimator(initialValue: JellyScale(), trigger: trigger) { view, scale in
            view.scaleEffect(x: scale.x, y: scale.y, anchor: anchor)
        } keyframes: { _ in
            KeyframeTrack(\JellyScale.x) {
                LinearKeyframe(1, duration: delay)
                for (index, frame) in keyframes.enumerated() {
                    CubicKeyframe(frame.x, duration: (frame.at - (index == 0 ? 0 : keyframes[index - 1].at)) * duration)
                }
                CubicKeyframe(1, duration: (1 - (keyframes.last?.at ?? 0)) * duration)
            }
            KeyframeTrack(\JellyScale.y) {
                LinearKeyframe(1, duration: delay)
                for (index, frame) in keyframes.enumerated() {
                    CubicKeyframe(frame.y, duration: (frame.at - (index == 0 ? 0 : keyframes[index - 1].at)) * duration)
                }
                CubicKeyframe(1, duration: (1 - (keyframes.last?.at ?? 0)) * duration)
            }
        }
    }

    /// The pill jelly of a value change (board 1.4).
    func overlayJelly<T: Equatable>(trigger: T, motion: OverlayMotion) -> some View {
        overlayJelly(trigger: trigger, keyframes: motion.swap.jelly, duration: motion.swap.jellyDuration)
    }
}

// MARK: - Loops (issue #5)

/// 0…1 → 0…1 and back, eased (CSS `ease-in-out` between keyframes 0 %, 50 %, 100 %).
private func pulse(_ time: TimeInterval, period: Double, offset: Double = 0) -> Double {
    let phase = ((time - offset) / period).truncatingRemainder(dividingBy: 1)
    return (1 - cos(2 * .pi * (phase < 0 ? phase + 1 : phase))) / 2
}

/// The pulsing record dot (1.4 s: opacity 1 ↔ 0.45, scale 1 ↔ 0.8).
struct RecordDot: View {
    var color = Color(hex: 0xE5362C)
    @Environment(\.overlayMotion) private var motion

    var body: some View {
        TimelineView(.animation) { context in
            let loops = motion.loops
            let value = pulse(context.date.timeIntervalSinceReferenceDate, period: loops.recordDotPeriod)
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
                .opacity(1 - (1 - loops.recordDotMinOpacity) * value)
                .scaleEffect(1 - (1 - loops.recordDotMinScale) * value)
        }
    }
}

/// A 12 pt ring spinner, one turn in 0.9 s.
struct OverlaySpinner: View {
    @Environment(\.overlayMotion) private var motion
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        TimelineView(.animation) { context in
            let period = motion.loops.spinnerPeriod
            let turn = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period) / period
            ZStack {
                Circle().stroke(palette.hairline, lineWidth: 2)
                Circle().trim(from: 0, to: 0.25).stroke(palette.text, style: StrokeStyle(lineWidth: 2, lineCap: .butt))
            }
            .frame(width: 10, height: 10)
            .rotationEffect(.degrees(360 * turn - 90))
        }
        .frame(width: 12, height: 12)
        .accessibilityHidden(true)
    }
}

/// A 3 pt track with a 35 % segment sliding 0 ↔ 65 % (1.1 s, autoreverse).
struct IndeterminateBar: View {
    @Environment(\.overlayMotion) private var motion
    @Environment(\.colorScheme) private var colorScheme
    private static let curve = UnitCurve.bezier(
        startControlPoint: UnitPoint(x: 0.45, y: 0), endControlPoint: UnitPoint(x: 0.55, y: 1)
    )

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        TimelineView(.animation) { context in
            let loops = motion.loops
            let cycle = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2 * loops.barPeriod)
            let phase = cycle < loops.barPeriod ? cycle / loops.barPeriod : 2 - cycle / loops.barPeriod
            GeometryReader { proxy in
                Capsule()
                    .fill(palette.text)
                    .frame(width: proxy.size.width * loops.barSegment, height: 3)
                    .offset(x: proxy.size.width * loops.barTravel * Self.curve.value(at: phase))
            }
        }
        .frame(height: 3)
        .background(palette.hairline, in: Capsule())
        .clipShape(Capsule())
    }
}

/// Three 6 pt dots for "AI is writing" (1.2 s, 0.15 s apart: opacity 0.25 → 1, up 3 pt).
struct ThinkingDots: View {
    @Environment(\.overlayMotion) private var motion

    var body: some View {
        TimelineView(.animation) { context in
            let loops = motion.loops
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    let value = Self.bounce(
                        context.date.timeIntervalSinceReferenceDate - Double(index) * loops.dotsStagger,
                        period: loops.dotsPeriod
                    )
                    Circle()
                        .frame(width: 6, height: 6)
                        .opacity(loops.dotsMinOpacity + (1 - loops.dotsMinOpacity) * value)
                        .scaleEffect(motion.isReduced ? 1 : 0.85 + 0.15 * value)
                        .offset(y: -loops.dotsRise * value)
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// Keyframes 0 %, 80 %, 100 % at rest and 40 % at the top, ease-in-out.
    private static func bounce(_ time: TimeInterval, period: Double) -> Double {
        var phase = (time / period).truncatingRemainder(dividingBy: 1)
        if phase < 0 { phase += 1 }
        let rise: Double
        switch phase {
        case ..<0.4: rise = phase / 0.4
        case ..<0.8: rise = 1 - (phase - 0.4) / 0.4
        default: rise = 0
        }
        return (1 - cos(.pi * rise)) / 2
    }
}

// MARK: - Appear and hide of the bottom-row controls (issue #5)

extension EnvironmentValues {
    /// False from the start of the hide; `OverlayContentView` flips it after the first frame so the appear plays.
    @Entry var overlayShown: Bool = true
}

/// Board 2.3: the controls fly out from the centre, inner ones first, and go back on hide, outer ones first.
/// `index`: 0 microphone (or Copy), 1 language (or Paste), 2 prompt, 3 primary, 4 close.
private struct OverlayEntrance: ViewModifier {
    let index: Int
    @Environment(\.overlayShown) private var isShown
    @Environment(\.overlayMotion) private var motion

    func body(content: Content) -> some View {
        let appear = motion.appear
        let hide = motion.hide
        let slot = min(max(index, 0), appear.controlDelays.count - 1)
        let delay = appear.controlDelays[slot]
        let hideDelay = hide.controlDelays[slot]
        content
            .blur(radius: isShown ? 0 : appear.controlBlur)
            .animation(
                isShown ? motion.easeOut(appear.controlBlurDuration, delay: delay)
                    : motion.easeIn(hide.controlOpacityDuration, delay: hideDelay),
                value: isShown
            )
            .opacity(isShown ? 1 : 0)
            .animation(
                isShown ? motion.easeOut(appear.controlOpacityDuration, delay: delay)
                    : motion.easeIn(hide.controlOpacityDuration, delay: hideDelay),
                value: isShown
            )
            .scaleEffect(isShown ? 1 : appear.controlStartScale)
            .offset(x: isShown ? 0 : appear.controlOffsetsX[slot], y: isShown ? 0 : appear.controlOffsetY)
            .animation(
                isShown ? motion.animation(appear.controlSpring, delay: delay)
                    : motion.easeIn(hide.controlTransformDuration, delay: hideDelay),
                value: isShown
            )
    }
}

extension View {
    func overlayEntrance(_ index: Int) -> some View {
        modifier(OverlayEntrance(index: index))
    }
}
