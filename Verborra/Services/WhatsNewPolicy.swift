import Foundation
import Markdown

// MARK: - ChangelogSection (issue #19)

/// One `## [x.y.z]` section of `CHANGELOG.md`; `body` is the text up to the next `## ` heading, trimmed.
struct ChangelogSection: Equatable {
    let version: String
    let body: String
}

// MARK: - WhatsNewPolicy

/// Decides which changelog sections the What's New window shows (issue #19).
enum WhatsNewPolicy {
    static let lastSeenVersionKey = "lastSeenVersion"
    /// The last release without the window: users who never stored a version saw notes up to it.
    static let baselineVersion = "1.4.1"

    /// Every released section in file order (newest first); `[Unreleased]` and other `## ` headings are skipped.
    static func sections(in changelog: String) -> [ChangelogSection] {
        var result: [ChangelogSection] = []
        var version: String?
        var lines: [Substring] = []

        func flush() {
            if let version {
                let body = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                result.append(ChangelogSection(version: version, body: body))
            }
            version = nil
            lines = []
        }

        for line in changelog.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.hasPrefix("## ") {
                flush()
                version = releasedVersion(inHeading: line)
            } else if version != nil {
                lines.append(line)
            }
        }
        flush()
        return result
    }

    /// Sections newer than `lastSeen` and not newer than `current`, newest first.
    static func sections(in changelog: String, newerThan lastSeen: String, upTo current: String) -> [ChangelogSection] {
        sections(in: changelog).filter {
            compare($0.version, lastSeen) == .orderedDescending && compare($0.version, current) != .orderedDescending
        }
    }

    /// The sections to show at launch. Stores the current version only when nothing is to show;
    /// otherwise the caller stores it with `markSeen` once the window is open.
    static func sectionsForLaunch(
        changelog: String, currentVersion: String, onboardingCompleted: Bool, defaults: UserDefaults
    ) -> [ChangelogSection] {
        let stored = defaults.string(forKey: lastSeenVersionKey)
        let pending = onboardingCompleted
            ? sections(in: changelog, newerThan: stored ?? baselineVersion, upTo: currentVersion)
            : []
        if pending.isEmpty {
            markSeen(currentVersion, defaults: defaults)
        }
        return pending
    }

    static func markSeen(_ version: String, defaults: UserDefaults) {
        defaults.set(version, forKey: lastSeenVersionKey)
    }

    /// The text of the bundled `CHANGELOG.md`; empty when the resource is missing.
    static func bundledChangelog(bundle: Bundle = .main) -> String {
        guard let url = bundle.url(forResource: "CHANGELOG", withExtension: "md") else { return "" }
        return (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    }

    static func currentVersion(bundle: Bundle = .main) -> String {
        bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    /// The GitHub release page of the version, with its `-suffix`.
    static func releaseURL(version: String) -> URL {
        URL(string: "https://github.com/braio-ai/verborra/releases/tag/v\(version)")!
    }

    // MARK: Private

    /// `## [1.2.3] - date` gives `1.2.3`; any other heading gives nil.
    private static func releasedVersion(inHeading line: Substring) -> String? {
        guard line.hasPrefix("## ["), let end = line.firstIndex(of: "]") else { return nil }
        let version = line[line.index(line.startIndex, offsetBy: 4)..<end]
        let parts = version.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3, parts.allSatisfy({ !$0.isEmpty && $0.allSatisfy(\.isASCII) && $0.allSatisfy(\.isNumber) })
        else { return nil }
        return String(version)
    }

    /// Numeric comparison of the versions without their `-suffix`, so 2.10.0 > 2.9.0 and 2.2.0-test1 == 2.2.0.
    private static func compare(_ lhs: String, _ rhs: String) -> ComparisonResult {
        func core(_ version: String) -> String { String(version.prefix { $0 != "-" }) }
        return core(lhs).compare(core(rhs), options: .numeric)
    }
}

// MARK: - ReleaseNotes

/// A block of release notes for native SwiftUI text; no Markdown marker survives (issue #19).
enum ReleaseNotesBlock: Equatable {
    case heading(level: Int, text: AttributedString)
    case paragraph(AttributedString)
    case listItem(marker: String, text: AttributedString)
}

/// Turns release notes Markdown into blocks; tables, quotes and images become plain text.
enum ReleaseNotes {
    static func blocks(from markdown: String) -> [ReleaseNotesBlock] {
        Document(parsing: markdown).blockChildren.flatMap(blocks(of:))
    }

    private static func blocks(of block: BlockMarkup) -> [ReleaseNotesBlock] {
        switch block {
        case let heading as Heading:
            return [.heading(level: heading.level, text: inlineText(heading))]
        case let paragraph as Paragraph:
            return [.paragraph(inlineText(paragraph))]
        case let list as UnorderedList:
            return list.listItems.flatMap { listItem($0, marker: "•") }
        case let list as OrderedList:
            return list.listItems.enumerated().flatMap { index, item in
                listItem(item, marker: "\(Int(list.startIndex) + index).")
            }
        case let code as CodeBlock:
            var text = AttributedString(code.code.trimmingCharacters(in: .newlines))
            text.inlinePresentationIntent = .code
            return [.paragraph(text)]
        default:
            let text = plainText(block).trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? [] : [.paragraph(AttributedString(text))]
        }
    }

    /// The item's paragraphs as one line, then the items of any nested list.
    private static func listItem(_ item: ListItem, marker: String) -> [ReleaseNotesBlock] {
        var text = AttributedString()
        var nested: [ReleaseNotesBlock] = []
        for child in item.blockChildren {
            if let paragraph = child as? Paragraph {
                if !text.characters.isEmpty { text += AttributedString(" ") }
                text += inlineText(paragraph)
            } else {
                nested += blocks(of: child)
            }
        }
        return [.listItem(marker: marker, text: text)] + nested
    }

    private static func inlineText(_ markup: Markup) -> AttributedString {
        markup.children.reduce(into: AttributedString()) { $0 += inline($1, intent: [], link: nil) }
    }

    private static func inline(_ markup: Markup, intent: InlinePresentationIntent, link: URL?) -> AttributedString {
        func styled(_ string: String, _ intent: InlinePresentationIntent) -> AttributedString {
            var text = AttributedString(string)
            if !intent.isEmpty { text.inlinePresentationIntent = intent }
            text.link = link
            return text
        }
        func children(_ intent: InlinePresentationIntent, link: URL?) -> AttributedString {
            markup.children.reduce(into: AttributedString()) { $0 += inline($1, intent: intent, link: link) }
        }
        switch markup {
        case let text as Markdown.Text: return styled(text.string, intent)
        case is Strong: return children(intent.union(.stronglyEmphasized), link: link)
        case is Emphasis: return children(intent.union(.emphasized), link: link)
        case let code as InlineCode: return styled(code.code, intent.union(.code))
        case let target as Markdown.Link: return children(intent, link: target.destination.flatMap(URL.init(string:)))
        case is SoftBreak: return styled(" ", intent)
        case is LineBreak: return styled("\n", intent)
        default: return markup.childCount > 0 ? children(intent, link: link) : styled(plainText(markup), intent)
        }
    }

    private static func plainText(_ markup: Markup) -> String {
        if let convertible = markup as? PlainTextConvertibleMarkup { return convertible.plainText }
        return markup.children.map(plainText).joined(separator: " ")
    }
}
