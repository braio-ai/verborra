import SwiftUI

// MARK: - OverlayShellFill (issue #5)

/// What fills the floating window's shell: system glass with the user's tint, or an opaque plate when
/// Reduce Transparency is on, whatever the slider says.
enum OverlayShellFill: Equatable {
    case glass(tintOpacity: Double)
    case opaque

    static func resolve(opacity: Double, reduceTransparency: Bool) -> OverlayShellFill {
        reduceTransparency ? .opaque : .glass(tintOpacity: opacity)
    }
}
