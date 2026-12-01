import AppKit

// MARK: - MenuBarIcon (issue #2)
//
// The five sound-wave bars of the app icon (`VerborraAppIcon.icon`) as a menu bar template image.
// The geometry comes from the icon's `sound-waves.png` in 512 units, scaled into a centered 16 pt square.

enum MenuBarIcon {
    private static let size: CGFloat = 18
    private static let artwork: CGFloat = 16
    private static let unit = artwork / 512
    private static let barWidth: CGFloat = 76
    private static let barPitch: CGFloat = 109
    private static let barHeights: [CGFloat] = [186, 348, 512, 348, 186]
    private static let dotDiameter: CGFloat = 4

    /// Idle: five bars. Pending update: the same bars plus a dot in the top trailing corner.
    static func image(pendingUpdate: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            NSColor.black.setFill()
            let inset = (size - artwork) / 2
            let width = barWidth * unit
            for (index, height) in barHeights.enumerated() {
                let rect = NSRect(
                    x: inset + CGFloat(index) * barPitch * unit,
                    y: (size - height * unit) / 2,
                    width: width,
                    height: height * unit
                )
                NSBezierPath(roundedRect: rect, xRadius: width / 2, yRadius: width / 2).fill()
            }
            if pendingUpdate {
                let origin = size - dotDiameter
                NSBezierPath(ovalIn: NSRect(x: origin, y: origin, width: dotDiameter, height: dotDiameter)).fill()
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}
