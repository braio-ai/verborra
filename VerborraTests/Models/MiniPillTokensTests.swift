import XCTest
@testable import Verborra

// MARK: - MiniPillTokensTests (issue #4)

/// Pins the pill's layout and motion tokens (board 1.3; plan "Design reading").
final class MiniPillTokensTests: XCTestCase {

    func testPieceFramesFillThePill() {
        let frames = OverlayLayout.miniPieceFrames()
        XCTAssertEqual(frames.count, 5)
        XCTAssertEqual(frames.map(\.width), [48, 48, 48, 200, 48])
        XCTAssertTrue(frames.allSatisfy { $0.height == 48 && $0.minY == 0 })
        let gaps = zip(frames, frames.dropFirst()).map { $1.minX - $0.maxX }
        XCTAssertEqual(gaps, [6, 6, 8, 8])
        let union = frames.dropFirst().reduce(frames[0]) { $0.union($1) }
        XCTAssertEqual(union, CGRect(origin: .zero, size: OverlayLayout.miniSize))
        XCTAssertEqual(OverlayLayout.miniCapsuleSeed, CGSize(width: 110, height: 28))
        XCTAssertEqual(OverlayLayout.miniBubbleSeed, CGSize(width: 18, height: 18))
    }

    func testMiniMotionTokens() {
        let mini = OverlayMotion.standard.mini
        XCTAssertEqual(mini.pieceDelays, [0.09, 0.06, 0.03, 0, 0.03])
        XCTAssertEqual(mini.contentDelays, [0.35, 0.30, 0.25, 0.14, 0.25])
        XCTAssertEqual(mini.pieceOpacityDuration, 0.18)
        XCTAssertEqual(mini.pieceBlurDuration, 0.35)
        XCTAssertEqual(mini.seedBlur, 8)
        XCTAssertEqual(mini.contentOpacityDuration, 0.30)
        XCTAssertEqual(mini.contentBlur, 6)
        XCTAssertEqual(mini.contentBlurDuration, 0.40)
        XCTAssertEqual(mini.contentStartScale, 0.8)
        XCTAssertEqual(mini.contentScale, SpringSpec(response: 0.31, damping: 0.45))
        XCTAssertEqual(mini.contentOutDuration, 0.12)
        XCTAssertEqual(mini.contentOutScaleDuration, 0.14)
        XCTAssertEqual(mini.capsuleJellyDuration, 0.75)
        XCTAssertEqual(mini.capsuleJelly, [
            JellyKeyframe(at: 0.30, x: 1.05, y: 0.86),
            JellyKeyframe(at: 0.60, x: 0.98, y: 1.07)
        ])
    }

    func testReducedMiniMotionIsCrossFadeOnly() {
        for motion in [OverlayMotion.reduced, OverlayMotion.calm] {
            XCTAssertTrue(motion.isReduced)
            XCTAssertEqual(motion.mini.seedBlur, 0)
            XCTAssertEqual(motion.mini.contentBlur, 0)
            XCTAssertEqual(motion.mini.contentStartScale, 1)
            XCTAssertEqual(motion.mini.capsuleJelly, [])
        }
    }

    func testCapsuleJellyStepsHaveNoZeroDuration() {
        let mini = OverlayMotion.standard.mini
        let steps = JellyKeyframe.steps(mini.capsuleJelly, duration: mini.capsuleJellyDuration, delay: 0)
        XCTAssertEqual(steps.count, 3)
        XCTAssertTrue(steps.allSatisfy { $0.duration > 0 })
        XCTAssertEqual(steps.map(\.duration).reduce(0, +), mini.capsuleJellyDuration, accuracy: 1e-9)
    }
}
