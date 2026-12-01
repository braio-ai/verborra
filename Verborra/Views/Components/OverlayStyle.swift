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
/// the shell while it grows and shrinks.
private struct ShadowRing: Shape {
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
}

/// The capsule fill of a bottom-row control with its hover tint (handoff §6.5). Used on buttons through
/// `OverlayPillButtonStyle` and directly on the native menus.
struct OverlayPillBackground: ViewModifier {
    let kind: OverlayPillKind
    var isPressed = false
    /// Orange text for the microphone pill when the permission is missing (E1, E2).
    var warns = false
    /// The 0.5 pt ring of a soft pill; only the chat's bottom bar has it (board 3.2).
    var ringed = false
    /// False keeps a disabled pill at full opacity: the native menus while a recording starts or is processed.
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
        case .softGreen: return active || isPressed ? palette.softGreenHover : palette.softGreen
        case .softRed: return active || isPressed ? palette.softRedHover : palette.softRed
        }
    }

    private func foreground(_ palette: OverlayPalette) -> Color {
        switch kind {
        case .neutral, .notice: return palette.text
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
        case .neutral, .muted, .notice: return nil
        }
    }
}

/// Hover and press for capsule buttons: darker fill and scale 0.92 in 0.1 s on press.
struct OverlayPillButtonStyle: ButtonStyle {
    let kind: OverlayPillKind
    var ringed = false

    func makeBody(configuration: Configuration) -> some View {
        PressedPill(configuration: configuration, kind: kind, ringed: ringed)
    }

    private struct PressedPill: View {
        let configuration: Configuration
        let kind: OverlayPillKind
        let ringed: Bool
        @Environment(\.overlayMotion) private var motion

        var body: some View {
            configuration.label
                .modifier(OverlayPillBackground(kind: kind, isPressed: configuration.isPressed, ringed: ringed))
                .scaleEffect(configuration.isPressed ? motion.press.scale : 1)
                .animation(.easeOut(duration: motion.press.duration), value: configuration.isPressed)
        }
    }
}

/// The native menu pills: like the plain style, but a disabled menu keeps its label at full opacity (board 2.2).
/// The menu itself stays disabled: it does not open and VoiceOver reports it as dimmed.
struct OverlayMenuPillStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        // The plain style's press: the label at 0.75.
        configuration.label.opacity(configuration.isPressed ? 0.75 : 1)
    }
}

extension View {
    func overlayPill(
        _ kind: OverlayPillKind = .neutral, warns: Bool = false, dimsWhenDisabled: Bool = true
    ) -> some View {
        modifier(OverlayPillBackground(kind: kind, warns: warns, dimsWhenDisabled: dimsWhenDisabled))
    }
}

// MARK: - Tooltip (issue #5)

/// The action name and its keycaps on a dark plate 8 pt above the control, on hover or keyboard focus only.
/// A tooltip a hovered or focused control asks for; `OverlayTooltipLayer` draws it.
struct OverlayTooltipRequest {
    let title: String
    let keycaps: [String]
    let alignment: HorizontalAlignment
    let anchor: Anchor<CGRect>
}

private struct OverlayTooltipKey: PreferenceKey {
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
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    func body(content: Content) -> some View {
        let visible = isHovered || isFocused
        content
            .focused($isFocused)
            .onHover { isHovered = $0 }
            .anchorPreference(key: OverlayTooltipKey.self, value: .bounds) { anchor in
                visible ? [OverlayTooltipRequest(title: title, keycaps: keycaps, alignment: alignment, anchor: anchor)] : []
            }
    }
}

/// Draws the requested tooltip 8 pt above its control, on top of everything and free to leave the shell.
private struct OverlayTooltipLayer: ViewModifier {
    @Environment(\.overlayMotion) private var motion

    func body(content: Content) -> some View {
        content.overlayPreferenceValue(OverlayTooltipKey.self) { requests in
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    // Spans the layer so the alignment guides below measure from its top-left corner; without it
                    // the stack shrinks to the plate and every tooltip lands in the corner.
                    Color.clear
                    ForEach(requests, id: \.title) { request in
                        let rect = proxy[request.anchor]
                        OverlayTooltipPlate(title: request.title, keycaps: request.keycaps)
                            .fixedSize()
                            .alignmentGuide(.leading) { size in
                                switch request.alignment {
                                case .leading: -rect.minX
                                case .trailing: size.width - rect.maxX
                                default: size.width / 2 - rect.midX
                                }
                            }
                            .alignmentGuide(.top) { size in size.height + 8 - rect.minY }
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .animation(.easeOut(duration: motion.press.hoverFade), value: requests.map(\.title))
            }
            .allowsHitTesting(false)
        }
    }
}

private struct OverlayTooltipPlate: View {
    let title: String
    let keycaps: [String]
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
        }
        .foregroundStyle(palette.tooltipText)
        .padding(.leading, 9)
        .padding(.trailing, keycaps.isEmpty ? 9 : 5)
        .padding(.vertical, 5)
        .background(palette.tooltipPlate, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(palette.tooltipEdge, lineWidth: 0.5))
        .shadow(color: palette.tooltipShadow, radius: 9, y: 6)
        .accessibilityHidden(true)
    }
}

extension View {
    func overlayTooltip(_ title: String, keycaps: [String] = [], alignment: HorizontalAlignment = .center) -> some View {
        modifier(OverlayTooltip(title: title, keycaps: keycaps, alignment: alignment))
    }

    /// Mount once above the glass shell: it draws the tooltips the controls below it request.
    func overlayTooltipLayer() -> some View {
        modifier(OverlayTooltipLayer())
    }
}
