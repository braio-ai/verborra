import XCTest
@testable import Verborra

// MARK: - OverlayMotionTests (issue #5)

/// Pins the motion tokens taken from the design boards 2.3 (appear and hide), 2.4 (morph) and 2.2/1.4
/// (value change). response = 2π / ω of each board's spring.
final class OverlayMotionTests: XCTestCase {
    private let motion = OverlayMotion.standard

    func testAppearTokens() {
        let appear = motion.appear
        XCTAssertEqual(appear.width, SpringSpec(response: 0.52, damping: 0.42))
        XCTAssertEqual(appear.height, SpringSpec(response: 0.37, damping: 0.36))
        XCTAssertEqual(appear.corner, SpringSpec(response: 0.185, damping: 0.36))
        XCTAssertEqual(appear.seedScale, SpringSpec(response: 0.26, damping: 0.38))
        XCTAssertEqual(appear.seedStartScale, 0.5)
        XCTAssertEqual(appear.seedBlur, 8)
        XCTAssertEqual(appear.shellOpacityDuration, 0.14)
        XCTAssertEqual(appear.shellBlurDuration, 0.30)
        XCTAssertEqual(appear.reveal, SpringSpec(response: 0.48, damping: 0.70))
        XCTAssertEqual(appear.revealDelay, 0.08)
        XCTAssertEqual(appear.revealStartScale, 0.001)
        XCTAssertEqual(appear.topRowDelay, 0.06)
        XCTAssertEqual(appear.topRowOpacityDuration, 0.30)
        XCTAssertEqual(appear.topRowBlur, 8)
        XCTAssertEqual(appear.topRowBlurDuration, 0.40)
        XCTAssertEqual(appear.topRowStartScale, 0.8)
        XCTAssertEqual(appear.topRowScale, SpringSpec(response: 0.35, damping: 0.45))
        XCTAssertEqual(appear.dividerOpacityDuration, 0.30)
        XCTAssertEqual(appear.dividerWidthDuration, 0.50)
        XCTAssertEqual(appear.dividerStartWidth, 0.2)
        XCTAssertEqual(appear.controlDelays, [0.24, 0.19, 0.14, 0.19, 0.24])
        XCTAssertEqual(appear.controlOffsetsX, [60, 40, 20, -40, -60])
        XCTAssertEqual(appear.controlOffsetY, -10)
        XCTAssertEqual(appear.controlStartScale, 0.5)
        XCTAssertEqual(appear.controlBlur, 6)
        XCTAssertEqual(appear.controlSpring, SpringSpec(response: 0.35, damping: 0.45))
        XCTAssertEqual(appear.controlOpacityDuration, 0.22)
        XCTAssertEqual(appear.controlBlurDuration, 0.35)
    }

    func testHideTokens() {
        let hide = motion.hide
        XCTAssertEqual(hide.controlOpacityDuration, 0.12)
        XCTAssertEqual(hide.controlTransformDuration, 0.16)
        XCTAssertEqual(hide.controlDelays, [0, 0.03, 0.06, 0.03, 0])
        XCTAssertEqual(hide.topRowDuration, 0.14)
        XCTAssertEqual(hide.revealDuration, 0.18)
        XCTAssertEqual(hide.widthDuration, 0.34)
        XCTAssertEqual(hide.heightDuration, 0.30)
        XCTAssertEqual(hide.cornerDuration, 0.30)
        XCTAssertEqual(hide.opacityDuration, 0.20)
        XCTAssertEqual(hide.opacityDelay, 0.14)
        XCTAssertEqual(hide.blurDuration, 0.30)
        XCTAssertEqual(hide.blurDelay, 0.06)
        XCTAssertEqual(hide.total, 0.38)
    }

    func testMorphTokens() {
        let morph = motion.morph
        XCTAssertEqual(morph.width, SpringSpec(response: 0.48, damping: 0.50))
        XCTAssertEqual(morph.height, SpringSpec(response: 0.57, damping: 0.62))
        XCTAssertEqual(morph.jellyDuration, 0.8)
        XCTAssertEqual(morph.jellyDelay, 0.05)
        XCTAssertEqual(morph.jelly, [
            JellyKeyframe(at: 0.30, x: 0.985, y: 1.025),
            JellyKeyframe(at: 0.60, x: 1.008, y: 0.99)
        ])
        XCTAssertEqual(morph.outOpacityDuration, 0.16)
        XCTAssertEqual(morph.outBlur, 8)
        XCTAssertEqual(morph.outBlurDuration, 0.20)
        XCTAssertEqual(morph.outOffsetY, -24)
        XCTAssertEqual(morph.outScale, 0.96)
        XCTAssertEqual(morph.outTransformDuration, 0.30)
        XCTAssertEqual(morph.inDelay, 0.14)
        XCTAssertEqual(morph.inOpacityDuration, 0.30)
        XCTAssertEqual(morph.inBlur, 8)
        XCTAssertEqual(morph.inBlurDuration, 0.40)
        XCTAssertEqual(morph.inOffsetY, 30)
        XCTAssertEqual(morph.inScale, 0.97)
        XCTAssertEqual(morph.inSpring, SpringSpec(response: 0.45, damping: 0.72))
        XCTAssertEqual(morph.revealDelay, 0.10)
        XCTAssertEqual(morph.revealStartInset, 0.78)
    }

    func testValueChangeTokens() {
        let swap = motion.swap
        XCTAssertEqual(swap.jellyDuration, 0.70)
        XCTAssertEqual(swap.jelly, [
            JellyKeyframe(at: 0.28, x: 1.2, y: 0.84),
            JellyKeyframe(at: 0.52, x: 0.92, y: 1.1),
            JellyKeyframe(at: 0.76, x: 1.04, y: 0.97)
        ])
        XCTAssertEqual(motion.press.hoverFade, 0.15)
        XCTAssertEqual(motion.press.tooltipDelay, 0.6)
        XCTAssertEqual(motion.press.scale, 0.92)
        XCTAssertEqual(motion.press.duration, 0.10)
    }

    func testLoopTokens() {
        let loops = motion.loops
        XCTAssertEqual(loops.recordDotPeriod, 1.4)
        XCTAssertEqual(loops.recordDotMinOpacity, 0.45)
        XCTAssertEqual(loops.recordDotMinScale, 0.8)
        XCTAssertEqual(loops.spinnerPeriod, 0.9)
        XCTAssertEqual(loops.shimmerPeriod, 1.8)
        XCTAssertEqual(loops.shimmerBaseOpacity, 0.42)
        XCTAssertEqual(loops.shimmerBand, 0.24)
        XCTAssertEqual(loops.dotsPeriod, 1.2)
        XCTAssertEqual(loops.dotsStagger, 0.15)
        XCTAssertEqual(loops.dotsRise, 3)
        XCTAssertEqual(loops.dotsMinOpacity, 0.25)
        XCTAssertEqual(loops.idlePeriod, 2.2)
        XCTAssertEqual(loops.idleStagger, 0.06)
        XCTAssertEqual(loops.idleMaxScale, 1.9)
        XCTAssertEqual(motion.waveformAmplitude, 1)
        XCTAssertFalse(motion.isReduced)
    }

    func testReducedMotionIsCrossFadeOnly() {
        let reduced = OverlayMotion.reduced
        XCTAssertTrue(reduced.isReduced)
        XCTAssertEqual(reduced.crossFade, 0.2)
        XCTAssertEqual(reduced.waveformAmplitude, 0.4)
        // No travel
        XCTAssertEqual(reduced.appear.controlOffsetsX, [0, 0, 0, 0, 0])
        XCTAssertEqual(reduced.appear.controlOffsetY, 0)
        XCTAssertEqual(reduced.morph.outOffsetY, 0)
        XCTAssertEqual(reduced.morph.inOffsetY, 0)
        XCTAssertEqual(reduced.loops.dotsRise, 0)
        // No blur
        XCTAssertEqual(reduced.appear.seedBlur, 0)
        XCTAssertEqual(reduced.appear.topRowBlur, 0)
        XCTAssertEqual(reduced.appear.controlBlur, 0)
        XCTAssertEqual(reduced.morph.outBlur, 0)
        XCTAssertEqual(reduced.morph.inBlur, 0)
        // No scale change
        XCTAssertEqual(reduced.appear.seedStartScale, 1)
        XCTAssertEqual(reduced.appear.topRowStartScale, 1)
        XCTAssertEqual(reduced.appear.controlStartScale, 1)
        XCTAssertEqual(reduced.morph.outScale, 1)
        XCTAssertEqual(reduced.morph.inScale, 1)
        XCTAssertEqual(reduced.press.scale, 1)
        XCTAssertEqual(reduced.loops.recordDotMinScale, 1)
        XCTAssertEqual(reduced.loops.idleMaxScale, 1)
        XCTAssertEqual(reduced.appear.revealStartScale, 1, "the reveal mask stays open: a cross-fade, not a wipe")
        // No jelly
        XCTAssertTrue(reduced.morph.jelly.isEmpty)
        XCTAssertTrue(reduced.swap.jelly.isEmpty)
        // Progress still shows
        XCTAssertEqual(reduced.loops.spinnerPeriod, 0.9)
        XCTAssertEqual(reduced.loops.shimmerBaseOpacity, 1, "the label is static in full colour")
    }

    /// The shimmer band runs edge to edge in one period, linear, autoreverse, with no pause.
    func testShimmerSweepsEdgeToEdge() {
        let loops = motion.loops
        let expected: [(TimeInterval, Double)] = [(0, 0), (0.9, 0.5), (1.8, 1), (2.7, 0.5), (3.6, 0)]
        for (time, center) in expected {
            XCTAssertEqual(loops.shimmerCenter(at: time), center, accuracy: 1e-9, "at \(time) s")
        }
    }

    /// A zero-length keyframe makes the keyframe timeline return NaN, which crashed the window on show.
    func testJellyStepsNeverHaveZeroDuration() {
        let swap = OverlayMotion.standard.swap
        let pill = JellyKeyframe.steps(swap.jelly, duration: swap.jellyDuration, delay: 0)
        XCTAssertFalse(pill.contains { $0.isHold })
        XCTAssertEqual(pill.count, swap.jelly.count + 1)
        XCTAssertEqual(pill.map(\.duration).reduce(0, +), swap.jellyDuration, accuracy: 1e-9)

        let morph = OverlayMotion.standard.morph
        let shell = JellyKeyframe.steps(morph.jelly, duration: morph.jellyDuration, delay: morph.jellyDelay)
        XCTAssertEqual(shell.first, JellyKeyframe.Step(x: 1, y: 1, duration: morph.jellyDelay, isHold: true))

        let reduced = OverlayMotion.reduced
        let all = pill + shell
            + JellyKeyframe.steps(reduced.swap.jelly, duration: reduced.swap.jellyDuration, delay: 0)
            + JellyKeyframe.steps(reduced.morph.jelly, duration: reduced.morph.jellyDuration, delay: 0)
        XCTAssertTrue(all.allSatisfy { $0.duration > 0 && $0.x.isFinite && $0.y.isFinite })
        XCTAssertTrue(JellyKeyframe.steps([], duration: 0, delay: 0).isEmpty)
        XCTAssertTrue(
            JellyKeyframe.steps(reduced.morph.jelly, duration: reduced.morph.jellyDuration, delay: 0.05).isEmpty,
            "no keyframes, no steps: Reduce Motion attaches no animator"
        )
    }

    /// The app setting removes the pop, jelly and travel but keeps the waveform and loops; the system setting wins.
    func testAppSettingGivesCalmMotion() {
        let calm = OverlayMotion.resolve(reduceMotion: false, appSetting: true)
        XCTAssertEqual(calm, .calm)
        XCTAssertTrue(calm.isReduced)
        XCTAssertEqual(calm.appear, OverlayMotion.reduced.appear)
        XCTAssertEqual(calm.morph, OverlayMotion.reduced.morph)
        XCTAssertEqual(calm.hideDuration, OverlayMotion.reduced.hideDuration)
        XCTAssertEqual(calm.waveformAmplitude, OverlayMotion.standard.waveformAmplitude)
        XCTAssertEqual(calm.loops, OverlayMotion.standard.loops)
        XCTAssertEqual(OverlayMotion.resolve(reduceMotion: true, appSetting: true), .reduced)
        XCTAssertEqual(OverlayMotion.resolve(reduceMotion: false, appSetting: false), .standard)
    }

    func testResolve() {
        XCTAssertEqual(OverlayMotion.resolve(reduceMotion: false), .standard)
        XCTAssertEqual(OverlayMotion.resolve(reduceMotion: true), .reduced)
    }
}
