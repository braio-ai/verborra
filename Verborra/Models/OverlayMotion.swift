import Foundation

// MARK: - SpringSpec (issue #5)

/// A SwiftUI `.spring(response:dampingFraction:)`; the boards give ζ and ω, response = 2π / ω.
struct SpringSpec: Equatable {
    let response: Double
    let damping: Double
}

/// One step of a squash-and-stretch ("jelly"): scale `x`, `y` at `at` (0…1 of the duration).
struct JellyKeyframe: Equatable {
    let at: Double
    let x: Double
    let y: Double

    /// One keyframe of the animation: reach `x`, `y` in `duration` seconds; `isHold` marks the delay at scale 1.
    struct Step: Equatable {
        let x: Double
        let y: Double
        let duration: Double
        let isHold: Bool
    }

    /// The delay, each keyframe and the return to scale 1 as timed steps; none without keyframes. Steps without a duration are left out:
    /// a zero-length keyframe makes SwiftUI's timeline return NaN, and a NaN scale crashes AppKit-backed views.
    static func steps(_ keyframes: [JellyKeyframe], duration: Double, delay: Double) -> [Step] {
        guard !keyframes.isEmpty else { return [] }
        var steps = [Step(x: 1, y: 1, duration: delay, isHold: true)]
        var last = 0.0
        for frame in keyframes {
            steps.append(Step(x: frame.x, y: frame.y, duration: (frame.at - last) * duration, isHold: false))
            last = frame.at
        }
        steps.append(Step(x: 1, y: 1, duration: (1 - last) * duration, isHold: false))
        return steps.filter { $0.duration > 0 }
    }
}

// MARK: - OverlayMotion (issue #5)

/// Motion tokens of the floating window from the design boards: 2.3 appear and hide, 2.4 compact → chat,
/// 2.2 and 1.4 value change, handoff §6.5 and §7.4–7.6. `reduced` replaces every spring, jelly, travel,
/// scale and blur with a cross-fade (Reduce Motion).
struct OverlayMotion: Equatable {
    struct Appear: Equatable {
        var width = SpringSpec(response: 0.52, damping: 0.42)
        var height = SpringSpec(response: 0.37, damping: 0.36)
        /// Corner radius 12 → 22: board 2.3 plays the height spring's 0.9 s curve in 0.45 s.
        var corner = SpringSpec(response: 0.185, damping: 0.36)
        var seedScale = SpringSpec(response: 0.26, damping: 0.38)
        var seedStartScale = 0.5
        var seedBlur = 8.0
        var shellOpacityDuration = 0.14
        var shellBlurDuration = 0.30
        /// Elliptical reveal of the content from the centre.
        var reveal = SpringSpec(response: 0.48, damping: 0.70)
        var revealDelay = 0.08
        /// The reveal's hidden scale; 1 keeps it open, so nothing wipes in.
        var revealStartScale = 0.001
        var topRowDelay = 0.06
        var topRowOpacityDuration = 0.30
        var topRowBlur = 8.0
        var topRowBlurDuration = 0.40
        var topRowStartScale = 0.8
        var topRowScale = SpringSpec(response: 0.35, damping: 0.45)
        var dividerOpacityDuration = 0.30
        /// Width 20 % → 100 % on the curve (0.2, 0.8, 0.2, 1).
        var dividerWidthDuration = 0.50
        var dividerStartWidth = 0.2
        /// Bottom-row controls in order: microphone, language, prompt, primary, close.
        var controlDelays = [0.24, 0.19, 0.14, 0.19, 0.24]
        var controlOffsetsX: [Double] = [60, 40, 20, -40, -60]
        var controlOffsetY = -10.0
        var controlStartScale = 0.5
        var controlBlur = 6.0
        var controlSpring = SpringSpec(response: 0.35, damping: 0.45)
        var controlOpacityDuration = 0.22
        var controlBlurDuration = 0.35
    }

    struct Hide: Equatable {
        var controlOpacityDuration = 0.12
        var controlTransformDuration = 0.16
        var controlDelays = [0, 0.03, 0.06, 0.03, 0]
        var topRowDuration = 0.14
        var revealDuration = 0.18
        /// Width and scale back to the seed on the curve (0.5, 0, 0.2, 1).
        var widthDuration = 0.34
        var heightDuration = 0.30
        var cornerDuration = 0.30
        var opacityDuration = 0.20
        var opacityDelay = 0.14
        var blurDuration = 0.30
        var blurDelay = 0.06
        /// The panel is ordered out after this.
        var total = 0.38
    }

    struct Morph: Equatable {
        var width = SpringSpec(response: 0.48, damping: 0.50)
        var height = SpringSpec(response: 0.57, damping: 0.62)
        var jellyDuration = 0.8
        var jellyDelay = 0.05
        /// Anchored at the bottom.
        var jelly = [JellyKeyframe(at: 0.30, x: 0.985, y: 1.025), JellyKeyframe(at: 0.60, x: 1.008, y: 0.99)]
        var outOpacityDuration = 0.16
        var outBlur = 8.0
        var outBlurDuration = 0.20
        var outOffsetY = -24.0
        var outScale = 0.96
        var outTransformDuration = 0.30
        var inDelay = 0.14
        var inOpacityDuration = 0.30
        var inBlur = 8.0
        var inBlurDuration = 0.40
        var inOffsetY = 30.0
        var inScale = 0.97
        var inSpring = SpringSpec(response: 0.45, damping: 0.72)
        var revealDelay = 0.10
        /// The chat content is revealed from the bottom: top inset 78 % → 0.
        var revealStartInset = 0.78
    }

    /// Value change of a pill: the pill jelly only; the value itself changes instantly.
    struct Swap: Equatable {
        var jellyDuration = 0.70
        var jelly = [
            JellyKeyframe(at: 0.28, x: 1.2, y: 0.84),
            JellyKeyframe(at: 0.52, x: 0.92, y: 1.1),
            JellyKeyframe(at: 0.76, x: 1.04, y: 0.97)
        ]
    }

    /// The compact mode's pill (issue #4, board 1.3). Geometry uses `appear.width`, `appear.height`, the `hide`
    /// curve and delays; these are the pill's own tokens. Piece order: microphone, language, prompt, status, action.
    struct Mini: Equatable {
        var pieceDelays = [0.09, 0.06, 0.03, 0, 0.03]
        var pieceOpacityDuration = 0.18
        var pieceBlurDuration = 0.35
        var seedBlur = 8.0
        var contentDelays = [0.35, 0.30, 0.25, 0.14, 0.25]
        var contentOpacityDuration = 0.30
        var contentBlur = 6.0
        var contentBlurDuration = 0.40
        var contentStartScale = 0.8
        var contentScale = SpringSpec(response: 0.31, damping: 0.45)
        /// Hide: content opacity and blur, then its scale, ease-in.
        var contentOutDuration = 0.12
        var contentOutScaleDuration = 0.14
        /// Hide (owner's call): each piece collapses into a point on an accelerating curve instead of easing out
        /// at its seed, so nothing lingers as a small square at the end.
        var hideDuration = 0.24
        var hideEndScale = 0.02
        /// Status change: the capsule's own jelly.
        var capsuleJellyDuration = 0.75
        var capsuleJelly = [JellyKeyframe(at: 0.30, x: 1.05, y: 0.86), JellyKeyframe(at: 0.60, x: 0.98, y: 1.07)]
    }

    struct Press: Equatable {
        var hoverFade = 0.15
        var tooltipDelay = 0.6
        var scale = 0.92
        var duration = 0.10
    }

    struct Loops: Equatable {
        var recordDotPeriod = 1.4
        var recordDotMinOpacity = 0.45
        var recordDotMinScale = 0.8
        var spinnerPeriod = 0.9
        /// Indeterminate bar: a 35 % segment slides 0 ↔ 65 % on (0.45, 0, 0.55, 1), autoreverse.
        var barPeriod = 1.1
        var barSegment = 0.35
        var barTravel = 0.65
        /// Shimmer label: a highlight band sweeps the caption edge to edge, linear, autoreverse, no pause.
        var shimmerPeriod = 1.8
        /// The caption's colour outside the band; 1 makes the label static.
        var shimmerBaseOpacity = 0.42
        /// The band's width as a share of the gradient, which is twice the text wide.
        var shimmerBand = 0.24
        var dotsPeriod = 1.2
        var dotsStagger = 0.15
        var dotsRise = 3.0
        var dotsMinOpacity = 0.25
        var idlePeriod = 2.2
        var idleStagger = 0.06
        var idleMaxScale = 1.9

        /// The shimmer band's centre across the text at `time`: 0 leading … 1 trailing, a triangle wave.
        func shimmerCenter(at time: TimeInterval) -> Double {
            let phase = time.truncatingRemainder(dividingBy: 2 * shimmerPeriod) / shimmerPeriod
            return phase <= 1 ? phase : 2 - phase
        }
    }

    var isReduced = false
    /// Every motion's duration when `isReduced`.
    var crossFade = 0.2
    var appear = Appear()
    var hide = Hide()
    var morph = Morph()
    var swap = Swap()
    var mini = Mini()
    var press = Press()
    var loops = Loops()
    /// Multiplier of the waveform's audio-driven height.
    var waveformAmplitude = 1.0

    /// How long the panel stays on screen after a close.
    var hideDuration: Double { isReduced ? crossFade : hide.total }

    static let standard = OverlayMotion()

    static let reduced: OverlayMotion = {
        var motion = OverlayMotion()
        motion.isReduced = true
        motion.waveformAmplitude = 0.4

        motion.appear.seedStartScale = 1
        motion.appear.seedBlur = 0
        motion.appear.revealStartScale = 1
        motion.appear.topRowBlur = 0
        motion.appear.topRowStartScale = 1
        motion.appear.dividerStartWidth = 1
        motion.appear.controlOffsetsX = [0, 0, 0, 0, 0]
        motion.appear.controlOffsetY = 0
        motion.appear.controlStartScale = 1
        motion.appear.controlBlur = 0

        motion.morph.jelly = []
        motion.morph.outBlur = 0
        motion.morph.outOffsetY = 0
        motion.morph.outScale = 1
        motion.morph.inBlur = 0
        motion.morph.inOffsetY = 0
        motion.morph.inScale = 1
        motion.morph.revealStartInset = 0

        motion.swap.jelly = []

        motion.mini.seedBlur = 0
        motion.mini.contentBlur = 0
        motion.mini.contentStartScale = 1
        motion.mini.capsuleJelly = []
        motion.mini.hideEndScale = 1

        motion.press.scale = 1

        // The spinner and the indeterminate bar keep moving: progress must show.
        motion.loops.recordDotMinScale = 1
        motion.loops.dotsRise = 0
        motion.loops.idleMaxScale = 1
        motion.loops.shimmerBaseOpacity = 1
        return motion
    }()

    /// The app's own Reduce Motion setting: no pop, jelly, travel or blur, but the waveform and the loops keep their
    /// full motion because they show that recording and processing are alive.
    static let calm: OverlayMotion = {
        var motion = OverlayMotion.reduced
        motion.waveformAmplitude = OverlayMotion.standard.waveformAmplitude
        motion.loops = OverlayMotion.standard.loops
        return motion
    }()

    /// The system's Reduce Motion wins over the app setting.
    static func resolve(reduceMotion: Bool, appSetting: Bool = false) -> OverlayMotion {
        reduceMotion ? .reduced : appSetting ? .calm : .standard
    }
}
