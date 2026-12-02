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

// MARK: - OverlayPalette (issue #5)

/// The colours of handoff §5 and boards 2.2 and 3.2, light and dark.
struct OverlayPalette {
    let text: Color
    let secondaryText: Color
    /// Pills at rest, on hover and pressed.
    let pill: Color
    let pillHover: Color
    let pillPress: Color
    /// The notice action pill.
    let noticeButton: Color
    let hairline: Color
    let recordRed = Color(hex: 0xE5362C)
    let softRed: Color
    let softRedHover: Color
    let softRedText: Color
    let softRedRing: Color
    let softGreen: Color
    let softGreenHover: Color
    let softGreenText: Color
    let softGreenRing: Color
    let warning: Color
    let warningFill: Color
    let aiBubble: Color
    let aiBubbleHover: Color
    let aiEdge: Color
    let aiTint: Color
    let userBubble: Color
    let userBubbleHover: Color
    let userEdge: Color
    let metaHover: Color
    let metaEdge: Color
    let iconHover: Color
    let input: Color
    let inputEdge: Color
    let success: Color
    let tooltipPlate: Color
    let tooltipEdge: Color
    let tooltipShadow: Color
    let tooltipText = Color(hex: 0xF5F5F7)
    let keycap: Color
    let keycapText = Color.white.opacity(0.8)
    /// The glass tint's base colour; the user's setting is its opacity.
    let shellBase: Color
    let shellShadow: Color
    let shellShadowNear: Color
    /// The overlay menus (board 1.2, R19): plate, 0.5 pt edge, shadow (y 14, blur 36) and divider.
    let menuBase: Color
    let menuEdge: Color
    let menuShadow: Color
    let menuDivider: Color
    /// The icon circle on the right of a menu row: neutral edge, and the prompts' violet glyph and fill.
    let menuIconEdge: Color
    let menuPrompt: Color
    let menuPromptFill: Color

    init(_ scheme: ColorScheme) {
        let red = Color(hex: 0xE5362C)
        if scheme == .dark {
            text = Color(hex: 0xF5F5F7)
            secondaryText = Color(hex: 0xA1A1A6)
            pill = .white.opacity(0.09)
            pillHover = .white.opacity(0.16)
            pillPress = .white.opacity(0.20)
            noticeButton = .white.opacity(0.16)
            hairline = .white.opacity(0.12)
            softRed = red.opacity(0.24)
            softRedHover = red.opacity(0.32)
            softRedText = Color(hex: 0xED726B) // red mixed 30 % with white
            softRedRing = red.opacity(0.45)
            softGreen = Color(hex: 0x30D158).opacity(0.12)
            softGreenHover = Color(hex: 0x30D158).opacity(0.18)
            softGreenText = Color(hex: 0x86C79A)
            softGreenRing = Color(hex: 0x30D158).opacity(0.24)
            warning = Color(hex: 0xFF9F0A)
            warningFill = Color(hex: 0xFF9F0A).opacity(0.18)
            aiBubble = Color(hex: 0xAA82FF).opacity(0.14)
            aiBubbleHover = Color(hex: 0xAA82FF).opacity(0.20)
            aiEdge = Color(hex: 0xBEA0FF).opacity(0.22)
            aiTint = Color(hex: 0xC4A5FF)
            userBubble = .white.opacity(0.07)
            userBubbleHover = .white.opacity(0.11)
            userEdge = .white.opacity(0.08)
            metaHover = .white.opacity(0.05)
            metaEdge = .white.opacity(0.12)
            iconHover = .white.opacity(0.12)
            input = .black.opacity(0.28)
            inputEdge = .white.opacity(0.10)
            success = Color(hex: 0x30D158)
            tooltipPlate = Color(hex: 0x3E3E42).opacity(0.97)
            tooltipEdge = .white.opacity(0.16)
            tooltipShadow = .black.opacity(0.45)
            keycap = .white.opacity(0.14)
            shellBase = Color(hex: 0x242428)
            shellShadow = .black.opacity(0.5)
            shellShadowNear = .black.opacity(0.3)
            menuBase = Color(hex: 0x28282C).opacity(0.88)
            menuEdge = .white.opacity(0.14)
            menuShadow = .black.opacity(0.5)
            menuDivider = .white.opacity(0.16)
            menuIconEdge = .white.opacity(0.10)
            menuPrompt = Color(hex: 0xBF9BFF)
            menuPromptFill = Color(hex: 0xBF9BFF).opacity(0.16)
        } else {
            text = Color(hex: 0x1D1D1F)
            secondaryText = Color(hex: 0x5F5F66)
            pill = .black.opacity(0.055)
            pillHover = .black.opacity(0.10)
            pillPress = .black.opacity(0.13)
            noticeButton = .black.opacity(0.08)
            hairline = .black.opacity(0.10)
            softRed = red.opacity(0.14)
            softRedHover = red.opacity(0.20)
            softRedText = red
            softRedRing = red.opacity(0.30)
            softGreen = Color(hex: 0x34C759).opacity(0.16)
            softGreenHover = Color(hex: 0x34C759).opacity(0.24)
            softGreenText = Color(hex: 0x248A3D)
            softGreenRing = Color(hex: 0x34C759).opacity(0.35)
            warning = Color(hex: 0xC93400)
            warningFill = Color(hex: 0xC93400).opacity(0.10)
            aiBubble = Color(hex: 0x6E3FD8).opacity(0.075)
            aiBubbleHover = Color(hex: 0x6E3FD8).opacity(0.12)
            aiEdge = Color(hex: 0x6E3FD8).opacity(0.16)
            aiTint = Color(hex: 0x6E3FD8)
            userBubble = .black.opacity(0.05)
            userBubbleHover = .black.opacity(0.08)
            userEdge = .black.opacity(0.07)
            metaHover = .black.opacity(0.035)
            metaEdge = .black.opacity(0.12)
            iconHover = .black.opacity(0.07)
            input = .white
            inputEdge = .black.opacity(0.14)
            success = Color(hex: 0x1A7F37)
            tooltipPlate = Color(hex: 0x242426).opacity(0.94)
            tooltipEdge = .clear
            tooltipShadow = .black.opacity(0.22)
            keycap = .white.opacity(0.16)
            shellBase = Color(hex: 0xFCFCFE)
            shellShadow = Color(red: 30 / 255, green: 40 / 255, blue: 80 / 255).opacity(0.18)
            shellShadowNear = .black.opacity(0.08)
            menuBase = Color(hex: 0xF8F8FA).opacity(0.90)
            menuEdge = .black.opacity(0.12)
            menuShadow = .black.opacity(0.18)
            menuDivider = .black.opacity(0.14)
            menuIconEdge = .black.opacity(0.08)
            menuPrompt = Color(hex: 0x6E3FD8)
            menuPromptFill = Color(hex: 0x6E3FD8).opacity(0.10)
        }
    }
}

// MARK: - OverlayShell (issue #5)

/// One system Liquid Glass shell (or an opaque plate under Reduce Transparency) with the shadow drawn in
/// SwiftUI, so it moves with the shell; the panel has no shadow of its own.
struct OverlayShell: ViewModifier {
    let fill: OverlayShellFill
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let palette = OverlayPalette(colorScheme)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        Group {
            switch fill {
            case .glass(let tintOpacity):
                content.glassEffect(.regular.tint(palette.shellBase.opacity(tintOpacity)), in: shape)
            case .opaque:
                content
                    .background(palette.shellBase, in: shape)
                    .overlay(shape.strokeBorder(palette.hairline, lineWidth: 0.5))
            }
        }
        .background(ShellShadow(cornerRadius: cornerRadius, palette: palette))
    }
}

/// The shell's shadow outside the shell only, so nothing dark shows through the glass.
private struct ShellShadow: View {
    let cornerRadius: CGFloat
    let palette: OverlayPalette

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(.black)
            // Design: y 18, blur 44; kept inside the 48 pt canvas margin.
            .shadow(color: palette.shellShadow, radius: 16, y: 12)
            .shadow(color: palette.shellShadowNear, radius: 3, y: 2)
            .mask { ShadowRing(cornerRadius: cornerRadius).fill(style: FillStyle(eoFill: true)) }
            .allowsHitTesting(false)
    }
}

/// The canvas margin around the shell minus the shell itself, built from the rect it is drawn in, so it follows
/// the shell while it grows and shrinks. The overlay menus use it with the same margin.
struct ShadowRing: Shape {
    var cornerRadius: CGFloat

    var animatableData: CGFloat {
        get { cornerRadius }
        set { cornerRadius = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect.insetBy(dx: -OverlayLayout.canvasMargin, dy: -OverlayLayout.canvasMargin))
        path.addRoundedRect(
            in: rect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius), style: .continuous
        )
        return path
    }
}

extension View {
    func overlayShell(_ fill: OverlayShellFill, cornerRadius: CGFloat = OverlayLayout.cornerRadius) -> some View {
        modifier(OverlayShell(fill: fill, cornerRadius: cornerRadius))
    }
}

// MARK: - Pills (issue #5)

enum OverlayPillKind {
    case neutral
    /// The neutral fill with secondary text: Start while a notice shows (board 2.2).
    case muted
    case softGreen
    case softRed
    case notice
    /// No fill at rest, the pill tints on hover and press: the pill's bubbles sit on their own glass (issue #4).
    case bare
}

/// The capsule fill of a bottom-row control with its hover tint (handoff §6.5), through `OverlayPillButtonStyle`.
struct OverlayPillBackground: ViewModifier {
    let kind: OverlayPillKind
    var isPressed = false
    /// Orange text for the microphone pill when the permission is missing (E1, E2).
    var warns = false
    /// The 0.5 pt ring of a soft pill; only the chat's bottom bar has it (board 3.2).
    var ringed = false
    /// False keeps a disabled pill at full opacity: the menu pills while a recording starts or is processed.
    var dimsWhenDisabled = true
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.overlayMotion) private var motion
    @State private var isHovered = false

    func body(content: Content) -> some View {
        let palette = OverlayPalette(colorScheme)
        let active = isHovered && isEnabled
        content
            .foregroundStyle(warns ? palette.warning : foreground(palette))
            .background(fill(palette, active: active), in: Capsule())
            .overlay {
                if let ring = ring(palette) {
                    Capsule().strokeBorder(ring, lineWidth: 0.5)
                }
            }
            .contentShape(Capsule())
            .opacity(isEnabled || !dimsWhenDisabled ? 1 : 0.4)
            .onHover { isHovered = $0 }
            .animation(.easeOut(duration: motion.press.hoverFade), value: active)
    }

    private func fill(_ palette: OverlayPalette, active: Bool) -> Color {
        switch kind {
        case .neutral, .muted: return isPressed ? palette.pillPress : active ? palette.pillHover : palette.pill
        case .notice: return isPressed ? palette.pillPress : active ? palette.pillHover : palette.noticeButton
        case .bare: return isPressed ? palette.pillPress : active ? palette.pillHover : .clear
        case .softGreen: return active || isPressed ? palette.softGreenHover : palette.softGreen
        case .softRed: return active || isPressed ? palette.softRedHover : palette.softRed
        }
    }

    private func foreground(_ palette: OverlayPalette) -> Color {
        switch kind {
        case .neutral, .notice, .bare: return palette.text
        case .muted: return palette.secondaryText
        case .softGreen: return palette.softGreenText
        case .softRed: return palette.softRedText
        }
    }

    private func ring(_ palette: OverlayPalette) -> Color? {
        guard ringed else { return nil }
        switch kind {
        case .softGreen: return palette.softGreenRing
        case .softRed: return palette.softRedRing
        case .neutral, .muted, .notice, .bare: return nil
        }
    }
}

/// Hover and press for capsule buttons: darker fill and scale 0.92 in 0.1 s on press.
struct OverlayPillButtonStyle: ButtonStyle {
    let kind: OverlayPillKind
    var ringed = false
    var warns = false
    var dimsWhenDisabled = true
    /// A menu pill keeps the pressed fill while its menu is open (board 1.2).
    var isOpen = false

    func makeBody(configuration: Configuration) -> some View {
        PressedPill(configuration: configuration, style: self)
    }

    private struct PressedPill: View {
        let configuration: Configuration
        let style: OverlayPillButtonStyle
        @Environment(\.overlayMotion) private var motion

        var body: some View {
            configuration.label
                .modifier(OverlayPillBackground(
                    kind: style.kind, isPressed: configuration.isPressed || style.isOpen, warns: style.warns,
                    ringed: style.ringed, dimsWhenDisabled: style.dimsWhenDisabled
                ))
                .scaleEffect(configuration.isPressed ? motion.press.scale : 1)
                .animation(.easeOut(duration: motion.press.duration), value: configuration.isPressed)
        }
    }
}

// MARK: - Tooltip (issue #5)

/// A button on the tooltip plate, such as **Settings** on a Paste that lacks Accessibility access (issue #35).
struct OverlayTooltipAction {
    let title: String
    let perform: () -> Void
}

/// The action name and its keycaps on a dark plate 8 pt above the control, on hover or keyboard focus only.
/// A tooltip a hovered or focused control asks for; `OverlayTooltipLayer` draws it.
struct OverlayTooltipRequest {
    let title: String
    let keycaps: [String]
    let alignment: HorizontalAlignment
    let anchor: Anchor<CGRect>
    /// A button on the plate; only then does the plate take clicks.
    var action: OverlayTooltipAction?
    var onPlateHover: (Bool) -> Void = { _ in }

    /// The plate 8 pt above the control `anchor`, aligned to its centre, leading or trailing edge.
    static func plateFrame(size: CGSize, anchor: CGRect, alignment: HorizontalAlignment) -> CGRect {
        let x: CGFloat = switch alignment {
        case .leading: anchor.minX
        case .trailing: anchor.maxX - size.width
        default: anchor.midX - size.width / 2
        }
        return CGRect(x: x, y: anchor.minY - 8 - size.height, width: size.width, height: size.height)
    }

    fileprivate func plateFrame(size: ViewDimensions, in anchor: CGRect) -> CGRect {
        Self.plateFrame(size: CGSize(width: size.width, height: size.height), anchor: anchor, alignment: alignment)
    }
}

struct OverlayTooltipKey: PreferenceKey {
    static var defaultValue: [OverlayTooltipRequest] { [] }

    static func reduce(value: inout [OverlayTooltipRequest], nextValue: () -> [OverlayTooltipRequest]) {
        value += nextValue()
    }
}

/// Reports the control's bounds while it is hovered or focused. The plate itself is drawn by the layer above the
/// glass, so the shell's clip and the native menu label cannot cut it or move it onto the control.
struct OverlayTooltip: ViewModifier {
    let title: String
    let keycaps: [String]
    let alignment: HorizontalAlignment
    var action: OverlayTooltipAction?
    @State private var isHovered = false
    @State private var hoverShown = false
    @State private var plateHovered = false
    @FocusState private var isFocused: Bool
    @Environment(\.overlayMotion) private var motion

    func body(content: Content) -> some View {
        // Hover shows the tooltip only after a pause, so passing over controls stays quiet; keyboard focus at once.
        let visible = hoverShown || isFocused || plateHovered
        content
            .focused($isFocused)
            .onHover { isHovered = $0 }
            .task(id: isHovered) {
                guard isHovered else {
                    // An action tooltip waits, so the pointer can cross the gap to its plate.
                    if action != nil, hoverShown {
                        try? await Task.sleep(for: .seconds(motion.press.tooltipDelay))
                        if Task.isCancelled { return }
                    }
                    hoverShown = false
                    return
                }
                try? await Task.sleep(for: .seconds(motion.press.tooltipDelay))
                if !Task.isCancelled { hoverShown = true }
            }
            .anchorPreference(key: OverlayTooltipKey.self, value: .bounds) { anchor in
                visible ? [request(anchor)] : []
            }
    }

    private func request(_ anchor: Anchor<CGRect>) -> OverlayTooltipRequest {
        var request = OverlayTooltipRequest(title: title, keycaps: keycaps, alignment: alignment, anchor: anchor)
        if let action {
            request.action = OverlayTooltipAction(title: action.title) {
                hoverShown = false
                plateHovered = false
                action.perform()
            }
            request.onPlateHover = { plateHovered = $0 }
        }
        return request
    }
}

/// Draws the requested tooltip 8 pt above its control, on top of everything and free to leave the shell.
private struct OverlayTooltipLayer: ViewModifier {
    let hidden: Bool
    @Environment(\.overlayMotion) private var motion

    func body(content: Content) -> some View {
        content.overlayPreferenceValue(OverlayTooltipKey.self) { all in
            let requests = hidden ? [] : all
            let takesClicks = requests.contains { $0.action != nil }
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    // Spans the layer so the alignment guides below measure from its top-left corner; without it
                    // the stack shrinks to the plate and every tooltip lands in the corner.
                    Color.clear
                    ForEach(requests, id: \.title) { request in
                        let rect = proxy[request.anchor]
                        OverlayTooltipPlate(title: request.title, keycaps: request.keycaps, action: request.action)
                            .fixedSize()
                            .allowsHitTesting(request.action != nil)
                            .onHover { request.onPlateHover($0) }
                            .alignmentGuide(.leading) { -request.plateFrame(size: $0, in: rect).minX }
                            .alignmentGuide(.top) { -request.plateFrame(size: $0, in: rect).minY }
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .animation(.easeOut(duration: motion.press.hoverFade), value: requests.map(\.title))
            }
            // Only an action plate takes clicks; the rest of the layer and plain tooltips stay click-through.
            .allowsHitTesting(takesClicks)
        }
    }
}

struct OverlayTooltipPlate: View {
    let title: String
    let keycaps: [String]
    var action: OverlayTooltipAction?
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = OverlayPalette(colorScheme)
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
            if !keycaps.isEmpty {
                HStack(spacing: 3) {
                    ForEach(Array(keycaps.enumerated()), id: \.offset) { _, cap in
                        ShortcutText(text: cap, size: 10.5, weight: .semibold)
                            .foregroundStyle(palette.keycapText)
                            // CSS line-height 1: the keycap is 16.5 pt high and the plate 26.5.
                            .frame(height: 10.5)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3)
                            .background(palette.keycap, in: RoundedRectangle(cornerRadius: 4))
                    }
                }
            }
            if let action {
                Button(action: action.perform) {
                    Text(action.title)
                        .font(.system(size: 11.5, weight: .semibold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(palette.keycap, in: RoundedRectangle(cornerRadius: 4))
                        .contentShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }
        }
        .foregroundStyle(palette.tooltipText)
        .padding(.leading, 9)
        .padding(.trailing, keycaps.isEmpty && action == nil ? 9 : 5)
        .padding(.vertical, 5)
        .background(palette.tooltipPlate, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(palette.tooltipEdge, lineWidth: 0.5))
        .shadow(color: palette.tooltipShadow, radius: 9, y: 6)
        .accessibilityHidden(true)
    }
}

extension View {
    func overlayTooltip(
        _ title: String, keycaps: [String] = [], alignment: HorizontalAlignment = .center,
        action: OverlayTooltipAction? = nil
    ) -> some View {
        modifier(OverlayTooltip(title: title, keycaps: keycaps, alignment: alignment, action: action))
    }

    /// Mount once above the glass shell: it draws the tooltips the controls below it request; none while `hidden`
    /// (a menu is open, board 1.2).
    func overlayTooltipLayer(hidden: Bool = false) -> some View {
        modifier(OverlayTooltipLayer(hidden: hidden))
    }
}
