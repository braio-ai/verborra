import CoreGraphics

// MARK: - OverlayMenuModel (issue #5, R19)

/// The bottom-row pill a menu belongs to.
enum OverlayMenuKind: Equatable {
    case microphone
    case language
    case prompt
}

/// One selectable row of an overlay menu.
struct OverlayMenuItem: Equatable {
    enum Trailing: Equatable {
        case none
        /// A short code on the right, e.g. the language's "EN".
        case code(String)
        /// An SF Symbol in a 24 pt circle on the right; `tinted` gives it the violet of the prompts.
        case icon(String, tinted: Bool)
    }

    let id: String
    let title: String
    let isSelected: Bool
    var trailing: Trailing = .none
}

enum OverlayMenuRow: Equatable {
    case header(String)
    case divider
    case item(OverlayMenuItem)
}

/// The rows of one open menu and the highlighted row (hover or arrow keys). Headers and dividers never highlight.
struct OverlayMenuModel: Equatable {
    let kind: OverlayMenuKind
    /// What VoiceOver calls the menu; the header shows the same text.
    let title: String
    let rows: [OverlayMenuRow]
    /// Index into `rows`; nil when nothing is highlighted, as when the menu opens (board 1.2).
    private(set) var highlighted: Int?

    init(kind: OverlayMenuKind, title: String, rows: [OverlayMenuRow]) {
        self.kind = kind
        self.title = title
        self.rows = rows
    }

    var highlightedItem: OverlayMenuItem? {
        guard let highlighted, case .item(let item) = rows[highlighted] else { return nil }
        return item
    }

    private var itemIndices: [Int] {
        rows.indices.filter { if case .item = rows[$0] { true } else { false } }
    }

    /// Down (`step` 1) or Up (-1) to the next item, wrapping around; from no highlight Down takes the first item
    /// and Up the last.
    mutating func moveHighlight(by step: Int) {
        let items = itemIndices
        guard !items.isEmpty else { return }
        guard let highlighted, let position = items.firstIndex(of: highlighted) else {
            self.highlighted = step > 0 ? items.first : items.last
            return
        }
        self.highlighted = items[(position + step % items.count + items.count) % items.count]
    }

    /// The item under the pointer; nil (or an unknown id) clears the highlight.
    mutating func highlight(id: String?) {
        highlighted = rows.firstIndex { if case .item(let item) = $0 { item.id == id } else { false } }
    }

    // MARK: Builders

    /// "Input device": System Default, a divider, then the devices; each with its transport symbol on the right.
    static func microphone(title: String, devices: [AudioDevice], selectedUID: String?) -> OverlayMenuModel {
        let item = { (device: AudioDevice) in
            OverlayMenuRow.item(OverlayMenuItem(
                id: device.uid, title: device.name, isSelected: device.uid == (selectedUID ?? ""),
                trailing: .icon(device.transportType.symbolName, tinted: false)
            ))
        }
        let systemDefault = devices.filter(\.isSystemDefaultEntry)
        let real = devices.filter { !$0.isSystemDefaultEntry }
        var rows = [OverlayMenuRow.header(title)] + systemDefault.map(item)
        // No trailing divider when System Default is the only entry.
        if !systemDefault.isEmpty, !real.isEmpty { rows.append(.divider) }
        rows += real.map(item)
        return OverlayMenuModel(kind: .microphone, title: title, rows: rows)
    }

    /// "Output language": the given languages (every language by default), its code on the right.
    static func language(
        title: String, languages: [SupportedLanguage] = SupportedLanguage.allCases, selected: SupportedLanguage,
        name: (SupportedLanguage) -> String
    ) -> OverlayMenuModel {
        let rows = languages.map { language in
            OverlayMenuRow.item(OverlayMenuItem(
                id: language.rawValue, title: name(language), isSelected: language == selected,
                trailing: .code(language.apiCode.uppercased())
            ))
        }
        return OverlayMenuModel(kind: .language, title: title, rows: [.header(title)] + rows)
    }

    /// "Using prompt": the user's prompts; Speech To Text with a neutral `text.alignleft`, the others with violet
    /// `sparkles`, as on the pill.
    static func prompt(title: String, prompts: [SystemPrompt], selectedID: SystemPrompt.ID) -> OverlayMenuModel {
        let rows = prompts.map { prompt in
            OverlayMenuRow.item(OverlayMenuItem(
                id: prompt.id.uuidString, title: prompt.name, isSelected: prompt.id == selectedID,
                trailing: prompt.isReadOnly ? .icon("text.alignleft", tinted: false) : .icon("sparkles", tinted: true)
            ))
        }
        return OverlayMenuModel(kind: .prompt, title: title, rows: [.header(title)] + rows)
    }
}

// MARK: - OverlayMenuFilter (issues #34, #37)

/// What the recording window's language and microphone menus and the 1 · 2 keys offer: everything the user did not
/// hide in Settings, in the given order. The selected value always stays (R5), and so does System Default.
enum OverlayMenuFilter {
    static func languages(
        hidden: Set<String>, selected: SupportedLanguage?, from all: [SupportedLanguage] = SupportedLanguage.allCases
    ) -> [SupportedLanguage] {
        all.filter { !hidden.contains($0.rawValue) || $0 == selected }
    }

    static func devices(_ devices: [AudioDevice], hidden: Set<String>, selectedUID: String?) -> [AudioDevice] {
        devices.filter { $0.isSystemDefaultEntry || !hidden.contains($0.uid) || $0.uid == selectedUID }
    }
}

// MARK: - OverlayMenuLayout (issue #5, R19)

/// Where an overlay menu opens: 8 pt above its pill and aligned to the pill's leading edge (board 1.2); below the
/// pill when the screen has no room above; always inside the visible frame. Screen coordinates, origin bottom-left.
enum OverlayMenuLayout {
    static let width: CGFloat = 232
    static let gap: CGFloat = 8
    /// Transparent room around the menu in its panel for the shadow (y 14, blur 36).
    static let shadowMargin: CGFloat = OverlayLayout.canvasMargin

    static func menuFrame(size: CGSize, anchor: CGRect, visibleFrame: CGRect) -> CGRect {
        var frame = CGRect(origin: CGPoint(x: anchor.minX, y: anchor.maxY + gap), size: size)
        if frame.maxY > visibleFrame.maxY {
            let below = anchor.minY - gap - size.height
            // Below when it fits there or has more room than above.
            if below >= visibleFrame.minY || anchor.minY - visibleFrame.minY > visibleFrame.maxY - anchor.maxY {
                frame.origin.y = below
            }
        }
        frame.origin.x = max(visibleFrame.minX, min(frame.minX, visibleFrame.maxX - size.width))
        frame.origin.y = max(visibleFrame.minY, min(frame.minY, visibleFrame.maxY - size.height))
        return frame
    }
}
