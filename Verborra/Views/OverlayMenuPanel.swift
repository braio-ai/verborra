import AppKit
import SwiftUI

// MARK: - OverlayMenuController (issue #5, R19)

/// Opens one bottom-row menu at a time in a borderless child panel of the overlay: the overlay canvas has only a
/// 48 pt margin, too small for a ten-row menu. The open menu is the key window, so the overlay's key monitor (which
/// takes only events aimed at the overlay panel) leaves the arrows, Return, Esc and 1 · 2 · 3 to the menu.
@Observable
final class OverlayMenuController {
    /// The menu on screen, for the pill's pressed look and to hide the tooltips.
    private(set) var openKind: OverlayMenuKind?

    @ObservationIgnored weak var parent: NSWindow?
    @ObservationIgnored private var panel: OverlayMenuPanel?
    @ObservationIgnored private var session: OverlayMenuSession?
    /// The pill in screen coordinates: a click on it closes the menu without reopening it.
    @ObservationIgnored private var anchor: CGRect = .zero
    @ObservationIgnored private var onSelect: ((String) -> Void)?
    @ObservationIgnored private var monitors: [Any] = []
    @ObservationIgnored private var resignObserver: NSObjectProtocol?

    /// Opens `model` at the pill whose frame in the parent's content is `anchor` (SwiftUI global coordinates);
    /// closes it when that menu is already open. `onSelect` gets the chosen item's id after the menu closes.
    func toggle(_ model: OverlayMenuModel, anchor: CGRect, onSelect: @escaping (String) -> Void) {
        if openKind == model.kind {
            close()
            return
        }
        close(animated: false)
        guard let parent, let content = parent.contentView else { return }

        let local = content.isFlipped
            ? anchor : CGRect(x: anchor.minX, y: content.bounds.height - anchor.maxY, width: anchor.width, height: anchor.height)
        let screenAnchor = parent.convertToScreen(content.convert(local, to: nil))
        let visibleFrame = (parent.screen ?? NSScreen.main)?.visibleFrame ?? parent.frame

        let session = OverlayMenuSession(model)
        let host = NSHostingView(rootView: OverlayMenuView(session: session) { [weak self] id in self?.select(id) })
        let fitting = host.fittingSize
        host.sizingOptions = [] // measured once above; the frame is set below
        host.setAccessibilityRole(.menu)
        host.setAccessibilityLabel(model.title)
        let margin = OverlayMenuLayout.shadowMargin
        let menu = OverlayMenuLayout.menuFrame(
            size: CGSize(width: fitting.width - 2 * margin, height: fitting.height - 2 * margin),
            anchor: screenAnchor, visibleFrame: visibleFrame
        )

        let panel = OverlayMenuPanel()
        panel.contentView = host
        panel.setFrame(menu.insetBy(dx: -margin, dy: -margin), display: false)
        panel.level = parent.level
        panel.alphaValue = 0
        parent.addChildWindow(panel, ordered: .above)
        panel.orderFrontRegardless()
        panel.makeKey()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.fadeDuration
            panel.animator().alphaValue = 1
        }

        self.panel = panel
        self.session = session
        self.anchor = screenAnchor
        self.onSelect = onSelect
        openKind = model.kind
        installMonitors(panel)
    }

    /// Fades the open menu out and gives the keys back to the overlay. Does nothing when no menu is open.
    func close(animated: Bool = true) {
        guard let panel else { return }
        removeMonitors()
        self.panel = nil
        session = nil
        onSelect = nil
        openKind = nil
        if panel.isKeyWindow, let parent, parent.isVisible {
            parent.makeKey()
        }
        let finish = { [weak parent] in
            parent?.removeChildWindow(panel)
            panel.orderOut(nil)
        }
        guard animated else { return finish() }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = Self.fadeDuration
            panel.animator().alphaValue = 0
        }, completionHandler: finish)
    }

    /// Closes the menu, then applies the choice, so the pill plays its value change with the menu gone.
    func select(_ id: String) {
        let action = onSelect
        close()
        action?(id)
    }

    /// Up and Down move the highlight, Return or Enter chooses it, Esc closes the menu only; every key is taken.
    func handleKey(_ event: NSEvent) -> Bool {
        guard let session else { return false }
        switch event.keyCode {
        case 125: session.model.moveHighlight(by: 1)    // Down
        case 126: session.model.moveHighlight(by: -1)   // Up
        case 36, 76:                                    // Return, Enter
            if let item = session.model.highlightedItem { select(item.id) }
        case 53: close()                                // Esc
        default: break
        }
        return true
    }

    /// The menu has no open or close motion in the design; it fades like the tooltips, also under Reduce Motion.
    static let fadeDuration = OverlayMotion.standard.press.hoverFade

    // MARK: Monitors

    private func installMonitors(_ panel: OverlayMenuPanel) {
        let keys = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self, weak panel] event in
            guard let self, event.window === panel else { return event }
            return handleKey(event) ? nil : event
        }
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        let localClicks = NSEvent.addLocalMonitorForEvents(matching: clicks) { [weak self, weak panel] event in
            guard let self, event.window !== panel else { return event }
            let onPill = event.window.map { self.anchor.contains($0.convertPoint(toScreen: event.locationInWindow)) } ?? false
            close()
            // The pill would reopen the menu it just closed.
            return onPill ? nil : event
        }
        let globalClicks = NSEvent.addGlobalMonitorForEvents(matching: clicks) { [weak self] _ in self?.close() }
        monitors = [keys, localClicks, globalClicks].compactMap { $0 }
        resignObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification, object: panel, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.close() }
        }
    }

    private func removeMonitors() {
        monitors.forEach(NSEvent.removeMonitor)
        monitors = []
        if let resignObserver { NotificationCenter.default.removeObserver(resignObserver) }
        resignObserver = nil
    }
}

// MARK: - Menus of the recording window (issue #5; shared with the pill, issue #4)

extension OverlayMenuController {
    /// Opens the `kind` menu with the view model's lists at `anchor` (SwiftUI global coordinates), or closes it.
    @MainActor
    func toggle(_ kind: OverlayMenuKind, anchor: CGRect, viewModel: RecordingViewModel) {
        toggle(Self.model(kind, viewModel: viewModel), anchor: anchor) { [weak viewModel] id in
            guard let viewModel else { return }
            Self.select(id, in: kind, viewModel: viewModel)
        }
    }

    /// The rows of the `kind` menu; the microphone and language menus list only what Settings shows (#34, #37).
    @MainActor
    static func model(_ kind: OverlayMenuKind, viewModel: RecordingViewModel) -> OverlayMenuModel {
        let l10n = LocalizationManager.shared
        switch kind {
        case .microphone:
            return .microphone(
                title: l10n.string("controlbar.menu.inputDevice"), devices: viewModel.menuDevices,
                selectedUID: viewModel.audioDeviceManager.selectedDevice?.uid
            )
        case .language:
            return .language(
                title: l10n.string("controlbar.menu.outputLanguage"), languages: viewModel.menuLanguages,
                selected: viewModel.selectedTextLanguage
            ) { $0.localizedDisplayName(for: l10n.currentLanguage) }
        case .prompt:
            return .prompt(
                title: l10n.string("controlbar.menu.prompt"), prompts: viewModel.promptsStore.prompts,
                selectedID: viewModel.selectedPrompt.id
            )
        }
    }

    /// The same view-model calls the native menus made; each logs the change with source `menu`.
    @MainActor
    private static func select(_ id: String, in kind: OverlayMenuKind, viewModel: RecordingViewModel) {
        switch kind {
        case .microphone:
            viewModel.switchAudioDevice(to: id)
        case .language:
            if let language = SupportedLanguage(rawValue: id) { viewModel.changeTextLanguage(language) }
        case .prompt:
            if let prompt = viewModel.promptsStore.prompts.first(where: { $0.id.uuidString == id }) {
                viewModel.changePrompt(prompt, source: .menu)
            }
        }
    }
}

extension View {
    /// A menu closes when its control is blocked (starting or processing), and the microphone menu on a Bluetooth
    /// switch or hot-plug (FR-010).
    @MainActor
    func overlayMenuAutoClose(_ viewModel: RecordingViewModel) -> some View {
        let menus = viewModel.overlayManager.menus
        let blocked: Bool = switch viewModel.state {
        case .starting, .transcribing, .formatting: true
        default: false
        }
        return onChange(of: blocked) { _, blocked in
            if blocked { menus.close() }
        }
        .onChange(of: viewModel.audioDeviceManager.isBluetoothSwitching) { _, switching in
            if switching, menus.openKind == .microphone { menus.close() }
        }
        .onChange(of: viewModel.audioDeviceManager.deviceListVersion) {
            if menus.openKind == .microphone { menus.close() }
        }
    }
}

// MARK: - OverlayMenuPanel

/// A transparent, borderless, non-activating panel that can be key, like the overlay; the menu and its shadow are
/// drawn in SwiftUI inside a margin.
final class OverlayMenuPanel: NSPanel {
    init() {
        super.init(
            contentRect: .zero,
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: true
        )
        becomesKeyOnlyIfNeeded = false
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

// MARK: - OverlayMenuView

/// The menu of one open pill; hover and arrow keys change the highlight here.
@Observable
final class OverlayMenuSession {
    var model: OverlayMenuModel

    init(_ model: OverlayMenuModel) {
        self.model = model
    }
}

/// Board 1.2: 232 wide, padding 5, radius 14, glass; rows 34 high with a 14 pt check column; headers and
/// dividers start on the text line; the highlighted row is the accent colour with white text.
struct OverlayMenuView: View {
    let session: OverlayMenuSession
    let onSelect: (String) -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        VStack(alignment: .leading, spacing: 1) {
            ForEach(Array(session.model.rows.enumerated()), id: \.offset) { index, row in
                switch row {
                case .header(let title):
                    Text(title)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(palette.secondaryText)
                        .lineLimit(1)
                        .padding(EdgeInsets(top: 7, leading: 30, bottom: 3, trailing: 8))
                        .accessibilityAddTraits(.isHeader)
                case .divider:
                    Rectangle()
                        .fill(palette.menuDivider)
                        .frame(height: 0.5)
                        .padding(EdgeInsets(top: 4, leading: 30, bottom: 4, trailing: 8))
                        .accessibilityHidden(true)
                case .item(let item):
                    OverlayMenuRowView(item: item, isHighlighted: session.model.highlighted == index, palette: palette) {
                        onSelect(item.id)
                    }
                    .onHover { inside in
                        if inside { session.model.highlight(id: item.id) }
                    }
                }
            }
        }
        .padding(5)
        .frame(width: OverlayMenuLayout.width, alignment: .leading)
        .modifier(MenuPlate(shape: shape, palette: palette, opaque: reduceTransparency))
        .overlay(shape.strokeBorder(palette.menuEdge, lineWidth: 0.5))
        .background {
            shape.fill(.black)
                .shadow(color: palette.menuShadow, radius: 18, y: 14)
                .mask { ShadowRing(cornerRadius: 14).fill(style: FillStyle(eoFill: true)) }
                .allowsHitTesting(false)
        }
        .onHover { inside in
            if !inside { session.model.highlight(id: nil) }
        }
        .padding(OverlayMenuLayout.shadowMargin)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(session.model.title)
    }
}

/// System glass tinted with the board's menu colour, or an opaque plate under Reduce Transparency, as the shell.
private struct MenuPlate: ViewModifier {
    let shape: RoundedRectangle
    let palette: OverlayPalette
    let opaque: Bool

    func body(content: Content) -> some View {
        if opaque {
            content.background(palette.shellBase, in: shape)
        } else {
            content.glassEffect(.regular.tint(palette.menuBase), in: shape)
        }
    }
}

private struct OverlayMenuRowView: View {
    let item: OverlayMenuItem
    let isHighlighted: Bool
    let palette: OverlayPalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .frame(width: 14)
                    .opacity(item.isSelected ? 1 : 0)
                Text(item.title)
                    .font(.system(size: 13))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
            .padding(.horizontal, 8)
            .frame(height: 34)
            .foregroundStyle(isHighlighted ? Color.white : palette.text)
            .background(isHighlighted ? Color.accentColor : .clear, in: RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(item.isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var trailing: some View {
        switch item.trailing {
        case .none:
            EmptyView()
        case .code(let code):
            Text(code)
                .font(.system(size: 11.5))
                .foregroundStyle(isHighlighted ? Color.white.opacity(0.8) : palette.secondaryText)
                .accessibilityHidden(true)
        case .icon(let symbol, let tinted):
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .frame(width: 12, height: 12)
                .foregroundStyle(isHighlighted ? Color.white : tinted ? palette.menuPrompt : palette.text)
                .frame(width: 24, height: 24)
                .background(
                    isHighlighted ? Color.white.opacity(0.22) : tinted ? palette.menuPromptFill : palette.pill,
                    in: Circle()
                )
                .overlay(Circle().strokeBorder(isHighlighted ? .clear : palette.menuIconEdge, lineWidth: 0.5))
                .accessibilityHidden(true)
        }
    }
}
