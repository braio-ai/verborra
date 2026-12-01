import XCTest
@testable import Verborra

// MARK: - AudioWaveformBarsTests (issue #5)

/// The compact window's waveform: 40 bars 6–30 pt high, opacity 22–60 % by height, idle ripple in Ready.
final class AudioWaveformBarsTests: XCTestCase {
    func testSilenceKeepsEveryBarAtTheMinimum() {
        let heights = AudioWaveformView.barHeights(level: 0, count: 40)
        XCTAssertEqual(heights.count, 40)
        XCTAssertTrue(heights.allSatisfy { $0 == 6 })
    }

    func testFullLevelStaysInRangeAndPeaksInTheCentre() throws {
        let heights = AudioWaveformView.barHeights(level: 1, count: 40)
        XCTAssertEqual(heights.count, 40)
        XCTAssertTrue(heights.allSatisfy { (6...30).contains($0) })
        XCTAssertGreaterThan(try XCTUnwrap(heights.max()), 20)
        let centre = heights[18...21].reduce(0, +) / 4
        let edges = (heights[0] + heights[1] + heights[38] + heights[39]) / 4
        XCTAssertGreaterThan(centre, edges)
    }

    func testCustomRange() {
        let heights = AudioWaveformView.barHeights(level: 0.5, count: 24, range: 5...24)
        XCTAssertEqual(heights.count, 24)
        XCTAssertTrue(heights.allSatisfy { (5...24).contains($0) })
    }

    func testOpacityFollowsHeight() {
        XCTAssertEqual(AudioWaveformView.barOpacity(height: 6, range: 6...30), 0.22, accuracy: 1e-9)
        XCTAssertEqual(AudioWaveformView.barOpacity(height: 30, range: 6...30), 0.60, accuracy: 1e-9)
        XCTAssertLessThan(
            AudioWaveformView.barOpacity(height: 10, range: 6...30),
            AudioWaveformView.barOpacity(height: 20, range: 6...30)
        )
    }

    func testIdleRippleStaysInRangeAndRepeats() {
        for index in [0, 7, 39] {
            for step in 0..<50 {
                let time = Double(step) * 0.05
                let bar = AudioWaveformView.idleBar(time: time, index: index)
                XCTAssertTrue((1...1.9).contains(bar.scale), "\(bar.scale)")
                XCTAssertTrue((0.22...0.55).contains(bar.opacity), "\(bar.opacity)")
                let later = AudioWaveformView.idleBar(time: time + 2.2, index: index)
                XCTAssertEqual(later.scale, bar.scale, accuracy: 1e-6)
                XCTAssertEqual(later.opacity, bar.opacity, accuracy: 1e-6)
            }
        }
        // A ripple, not a blink: neighbours are out of phase.
        XCTAssertNotEqual(
            AudioWaveformView.idleBar(time: 0.3, index: 0).scale,
            AudioWaveformView.idleBar(time: 0.3, index: 5).scale,
            accuracy: 1e-3
        )
    }
}
