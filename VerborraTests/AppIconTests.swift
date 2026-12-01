import AppKit
import XCTest
@testable import Verborra

// MARK: - AppIconTests (issue #2)

final class AppIconTests: XCTestCase {
    /// Pixels per point of the test bitmap: 18 pt render as 72 px.
    private let scale = 4
    private let side = 72

    /// Finder, Get Info, Login Items and the permission prompts read the icon through this key.
    func testBundle_declaresVerborraAppIcon() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "CFBundleIconName") as? String, "VerborraAppIcon")
    }

    func testMenuBarImage_isTemplateAt18Points() {
        for pendingUpdate in [false, true] {
            let image = MenuBarIcon.image(pendingUpdate: pendingUpdate)
            XCTAssertTrue(image.isTemplate, "pendingUpdate: \(pendingUpdate)")
            XCTAssertEqual(image.size, NSSize(width: 18, height: 18), "pendingUpdate: \(pendingUpdate)")
        }
    }

    func testIdleMenuBarImage_hasFiveBarsTallestInTheMiddle() throws {
        let bitmap = render(MenuBarIcon.image(pendingUpdate: false))
        let runs = opaqueRuns(in: bitmap, row: side / 2)
        XCTAssertEqual(runs.count, 5)
        guard runs.count == 5 else { return }

        let widths = runs.map(\.length)
        let minWidth = try XCTUnwrap(widths.min())
        let maxWidth = try XCTUnwrap(widths.max())
        XCTAssertLessThanOrEqual(maxWidth - minWidth, 1, "bar widths \(widths)")

        // The tallest column of each bar: a single center column lands on the round cap's slope unevenly.
        let heights = runs.map { run in
            (run.start..<run.start + run.length).map { opaqueHeight(in: bitmap, column: $0) }.max() ?? 0
        }
        XCTAssertLessThan(heights[0], heights[1], "bar heights \(heights)")
        XCTAssertLessThan(heights[1], heights[2], "bar heights \(heights)")
        XCTAssertLessThanOrEqual(abs(heights[0] - heights[4]), 1, "bar heights \(heights)")
        XCTAssertLessThanOrEqual(abs(heights[1] - heights[3]), 1, "bar heights \(heights)")
    }

    func testPendingUpdateMenuBarImage_addsDotInTopTrailingCorner() {
        let idle = render(MenuBarIcon.image(pendingUpdate: false))
        let pending = render(MenuBarIcon.image(pendingUpdate: true))
        // 2 pt from the top edge and 2 pt from the trailing edge; bitmap rows count from the top.
        let x = side - 2 * scale
        let y = 2 * scale

        XCTAssertFalse(isOpaque(idle, x: x, y: y), "idle image has no dot")
        XCTAssertTrue(isOpaque(pending, x: x, y: y), "pending image has the dot")
        XCTAssertEqual(opaqueRuns(in: idle, row: side / 2).count, 5)
        XCTAssertEqual(opaqueRuns(in: pending, row: side / 2).count, 5)
    }

    // MARK: - Helpers

    private func render(_ image: NSImage) -> NSBitmapImageRep {
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        )!
        bitmap.size = image.size
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        image.draw(in: NSRect(origin: .zero, size: image.size))
        NSGraphicsContext.current?.flushGraphics()
        NSGraphicsContext.restoreGraphicsState()
        return bitmap
    }

    private func isOpaque(_ bitmap: NSBitmapImageRep, x: Int, y: Int) -> Bool {
        (bitmap.colorAt(x: x, y: y)?.alphaComponent ?? 0) > 0.5
    }

    private func opaqueRuns(in bitmap: NSBitmapImageRep, row: Int) -> [(start: Int, length: Int)] {
        var runs: [(start: Int, length: Int)] = []
        var start: Int?
        for x in 0...side {
            let opaque = x < side && isOpaque(bitmap, x: x, y: row)
            if opaque, start == nil {
                start = x
            } else if !opaque, let runStart = start {
                runs.append((runStart, x - runStart))
                start = nil
            }
        }
        return runs
    }

    private func opaqueHeight(in bitmap: NSBitmapImageRep, column: Int) -> Int {
        (0..<side).filter { isOpaque(bitmap, x: column, y: $0) }.count
    }
}
