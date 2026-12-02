import AppKit
import SwiftUI

// MARK: - OverlayPanel

/// A transparent canvas around the glass shell (issue #5): the shell, its shadow and every motion are drawn
/// in SwiftUI inside it; the frame changes only at show and at compact → chat, without animation.
final class OverlayPanel: NSPanel {
    private var hostingView: NSHostingView<AnyView>?
    /// Set from the start of the hide until the next show. The window's ignore-mouse property is never assigned:
    /// once it is, AppKit stops passing clicks through the transparent canvas margin (R18).
    var dropsMouseEvents = false

    init() {
        super.init(
            contentRect: NSRect(origin: .zero, size: OverlayLayout.compactSize),
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: true
        )

        level = .floating
        becomesKeyOnlyIfNeeded = false
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false // the shadow is drawn in SwiftUI and moves with the shell
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isMovableByWindowBackground = true
    }

    var hasContent: Bool { hostingView != nil }

    func setContent(_ view: some View) {
        let hostingView = NSHostingView(rootView: AnyView(view))
        hostingView.sizingOptions = [] // OverlayManager alone sizes the panel
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = .clear
        contentView = hostingView
        self.hostingView = hostingView
    }

    func present(frame: NSRect) {
        dropsMouseEvents = false
        setFrame(frame, display: true)
        orderFrontRegardless()
        makeKey()
    }

    func removeContent() {
        orderOut(nil)
        hostingView = nil
        contentView = nil
    }

    override func sendEvent(_ event: NSEvent) {
        if dropsMouseEvents, Self.mouseEventTypes.contains(event.type) { return }
        super.sendEvent(event)
    }

    private static let mouseEventTypes: Set<NSEvent.EventType> = [
        .leftMouseDown, .leftMouseUp, .leftMouseDragged, .rightMouseDown, .rightMouseUp, .rightMouseDragged,
        .otherMouseDown, .otherMouseUp, .otherMouseDragged, .mouseMoved, .mouseEntered, .mouseExited, .scrollWheel
    ]

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

// MARK: - OverlayPresence (issue #5)

/// Shown, hiding or hidden. The panel is ordered out only after the hide motion; a show during the hide reuses
/// the content still on screen (its `onDisappear` would clean up the new session) and makes the old hide stale.
struct OverlayPresence: Equatable {
    enum Phase {
        case hidden
        case shown
        case hiding
    }

    private(set) var phase: Phase = .hidden
    private var hideToken = 0

    /// `true` when the content must be created; `false` to reuse it.
    mutating func show() -> Bool {
        let wasHidden = phase == .hidden
        if phase == .hiding { hideToken += 1 }
        phase = .shown
        return wasHidden
    }

    /// A token for `finishHide`; nil when nothing is shown.
    mutating func beginHide() -> Int? {
        guard phase == .shown else { return nil }
        phase = .hiding
        hideToken += 1
        return hideToken
    }

    /// `false` for a stale token (the window was reopened during the hide).
    mutating func finishHide(_ token: Int) -> Bool {
        guard phase == .hiding, token == hideToken else { return false }
        phase = .hidden
        return true
    }
}

// MARK: - OverlayManager

@Observable
final class OverlayManager {
    private var panel: OverlayPanel?
    @ObservationIgnored private var keyMonitor: Any?
    @ObservationIgnored private var presence = OverlayPresence()

    /// Drives the appear and hide motion; false from the start of the hide.
    private(set) var isShown = false
    /// The screen the window was shown on, for `OverlayLayout.shellSize`.
    private(set) var visibleFrame: CGRect = .zero
    /// The bottom-row menus, in child panels of this window (R19).
    let menus = OverlayMenuController()

    /// False while hiding: the shortcut then reopens the window.
    var isVisible: Bool { presence.phase == .shown }
    /// Neither shown nor hiding (issue #4: only then may the other mode open).
    var isHidden: Bool { presence.phase == .hidden }

    /// `frame` maps the screen's visible frame to the panel frame (the pill has its own, issue #4).
    func show(with view: some View, frame: (CGRect) -> CGRect = OverlayLayout.initialPanelFrame(visibleFrame:)) {
        if panel == nil {
            panel = OverlayPanel()
        }
        guard let panel else { return }
        menus.parent = panel
        if presence.show() || !panel.hasContent {
            panel.setContent(view)
        }
        let screen = NSApp.keyWindow?.screen ?? NSScreen.main ?? NSScreen.screens.first
        visibleFrame = screen?.visibleFrame ?? .zero
        panel.present(frame: frame(visibleFrame))
        isShown = true
    }

    /// Takes no clicks and no keys from the start of the hide, orders out after the hide motion, then calls
    /// `completion`. Synchronous when nothing is shown; a second call during the hide does nothing.
    func dismiss(reduceMotion: Bool = false, completion: @escaping () -> Void = {}) {
        guard let panel, let token = presence.beginHide() else {
            if presence.phase == .hidden { completion() }
            return
        }
        removeKeyMonitor()
        menus.close()
        panel.dropsMouseEvents = true
        isShown = false

        let systemReducesMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        let delay = OverlayMotion.resolve(reduceMotion: systemReducesMotion, appSetting: reduceMotion).hideDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, self.presence.finishHide(token) else { return }
            panel.removeContent()
            completion()
        }
    }

    /// Compact → chat: the canvas grows once, keeping its bottom edge and centre; the shell animates inside.
    func setPhase(_ phase: WindowPhase) {
        guard let panel else { return }
        menus.close()
        panel.setFrame(OverlayLayout.panelFrame(for: phase, from: panel.frame, visibleFrame: visibleFrame), display: true)
    }

    /// Overlay keys (1-2-3, ⌥C, Esc…) apply only to events aimed at the overlay panel, so they
    /// never intercept typing in Settings or other windows (spec 015, FR-020).
    func installKeyMonitor(_ handler: @escaping (NSEvent) -> Bool) {
        removeKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let panel = self?.panel, event.window === panel else { return event }
            return handler(event) ? nil : event
        }
    }

    private func removeKeyMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        keyMonitor = nil
    }
}
