import XCTest
@testable import Verborra

// MARK: - WhatsNewPolicyTests (issue #19)

@MainActor
final class WhatsNewPolicyTests: XCTestCase {
    private var suiteNames: [String] = []

    override func tearDown() {
        for name in suiteNames {
            UserDefaults().removePersistentDomain(forName: name)
        }
        suiteNames = []
        super.tearDown()
    }

    private func makeDefaults() -> UserDefaults {
        let name = "WhatsNewPolicyTests.\(UUID().uuidString)"
        suiteNames.append(name)
        return UserDefaults(suiteName: name)!
    }

    private let sample = """
    # Changelog

    ## [Unreleased]

    - Next

    ## [2.10.0] - 2027-03-01

    ### Added

    - Ten

    ## [2.9.0] - 2027-02-01

    - Nine

    ## [2.2.0] - 2027-01-02

    - Two two

    ## [2.1.0] - 2027-01-01

    - Two one

    ## [2.0.0] - 2026-12-01

    - Two

    [Unreleased]: https://example.com
    """

    private func versions(_ sections: [ChangelogSection]) -> [String] {
        sections.map(\.version)
    }

    // MARK: Sections (A1)

    func testSections_skipUnreleasedAndKeepFileOrder() {
        let sections = WhatsNewPolicy.sections(in: sample)
        XCTAssertEqual(versions(sections), ["2.10.0", "2.9.0", "2.2.0", "2.1.0", "2.0.0"])
        XCTAssertEqual(sections.first?.body, "### Added\n\n- Ten")
    }

    func testSections_betweenVersions() {
        XCTAssertEqual(versions(WhatsNewPolicy.sections(in: sample, newerThan: "2.0.0", upTo: "2.2.0")), ["2.2.0", "2.1.0"])
        XCTAssertEqual(versions(WhatsNewPolicy.sections(in: sample, newerThan: "2.9.0", upTo: "2.10.0")), ["2.10.0"])
        XCTAssertEqual(versions(WhatsNewPolicy.sections(in: sample, newerThan: "2.1.0", upTo: "2.2.0-test1")), ["2.2.0"])
        XCTAssertEqual(WhatsNewPolicy.sections(in: sample, newerThan: "2.2.0", upTo: "2.2.0"), [])
        XCTAssertEqual(WhatsNewPolicy.sections(in: sample, newerThan: "2.2.0", upTo: "2.1.0"), [])
    }

    // MARK: Launch decision (A2, A3, A4)

    func testLaunch_freshInstall_storesVersionAndShowsNothing() {
        let defaults = makeDefaults()
        XCTAssertEqual(WhatsNewPolicy.sectionsForLaunch(
            changelog: sample, currentVersion: "2.2.0", onboardingCompleted: false, defaults: defaults
        ), [])
        XCTAssertEqual(defaults.string(forKey: WhatsNewPolicy.lastSeenVersionKey), "2.2.0")
        XCTAssertEqual(WhatsNewPolicy.sectionsForLaunch(
            changelog: sample, currentVersion: "2.2.0", onboardingCompleted: true, defaults: defaults
        ), [])
    }

    func testLaunch_withoutLastSeen_repeatsUntilMarkedSeen() {
        let defaults = makeDefaults()
        let changelog = "## [1.5.0] - 2026-12-01\n\n- Five\n\n## [1.4.1] - 2026-10-15\n\n- Four one\n\n## [1.4.0]\n\n- Four"
        func launch() -> [String] {
            versions(WhatsNewPolicy.sectionsForLaunch(
                changelog: changelog, currentVersion: "1.5.0", onboardingCompleted: true, defaults: defaults
            ))
        }
        XCTAssertEqual(launch(), ["1.5.0"])
        XCTAssertNil(defaults.string(forKey: WhatsNewPolicy.lastSeenVersionKey))
        XCTAssertEqual(launch(), ["1.5.0"], "a launch that ended before the window opened shows the notes again")

        WhatsNewPolicy.markSeen("1.5.0", defaults: defaults)
        XCTAssertEqual(launch(), [])

        defaults.set("1.5.0-test1", forKey: WhatsNewPolicy.lastSeenVersionKey)
        XCTAssertEqual(launch(), [])
    }

    // MARK: Bundled changelog (A5)

    func testBundledChangelog_hasReleasedSections() throws {
        let found = versions(WhatsNewPolicy.sections(in: WhatsNewPolicy.bundledChangelog()))
        let newer = try XCTUnwrap(found.firstIndex(of: "1.5.0"), "CHANGELOG.md is missing from the bundle or has no 1.5.0")
        let older = try XCTUnwrap(found.firstIndex(of: "1.4.1"))
        XCTAssertLessThan(newer, older)
        XCTAssertFalse(found.contains("Unreleased"))
        XCTAssertFalse(WhatsNewPolicy.currentVersion().isEmpty)
    }

    // MARK: Native rendering (A6)

    func testBlocks_headingsListsBoldCode() throws {
        let blocks = ReleaseNotes.blocks(
            from: "### Added\n\n- **Bold** and `code`\n\nPlain *text* [link](https://example.com)"
        )
        XCTAssertEqual(blocks.count, 3)
        guard case .heading(let level, let heading) = blocks[0],
              case .listItem(let marker, let item) = blocks[1],
              case .paragraph(let paragraph) = blocks[2] else {
            return XCTFail("unexpected blocks: \(blocks)")
        }
        XCTAssertEqual(level, 3)
        XCTAssertEqual(String(heading.characters), "Added")
        XCTAssertEqual(marker, "•")
        XCTAssertEqual(String(item.characters), "Bold and code")
        XCTAssertEqual(String(paragraph.characters), "Plain text link")

        let intents = item.runs.compactMap(\.inlinePresentationIntent)
        XCTAssertTrue(intents.contains(.stronglyEmphasized))
        XCTAssertTrue(intents.contains(.code))
        XCTAssertTrue(paragraph.runs.compactMap(\.inlinePresentationIntent).contains(.emphasized))
        XCTAssertTrue(paragraph.runs.contains { $0.link == URL(string: "https://example.com") })
    }

    // MARK: Window and menu (A7, A8)

    func testWhatsNewStrings_existInEnglishAndRussian() throws {
        let keys = ["menu.whatsNew", "whatsNew.title", "whatsNew.continue", "whatsNew.releaseLink"]
        for language in [SupportedLanguage.en, .ru] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"))
            let manager = LocalizationManager(language: language, bundle: try XCTUnwrap(Bundle(path: path)))
            for key in keys {
                XCTAssertNotEqual(manager.string(key), key, "\(key) is missing in \(language.rawValue)")
            }
        }
    }

    func testWindow_isNormalTitledWindow() {
        let window: NSWindow = WhatsNewWindow(version: "9.9.9", sections: [ChangelogSection(version: "9.9.9", body: "- One")])
        XCTAssertFalse(window is NSPanel)
        XCTAssertEqual(window.level, .normal)
        XCTAssertTrue(window.styleMask.contains(.titled))
        XCTAssertTrue(window.styleMask.contains(.closable))
        XCTAssertTrue(window.title.contains("9.9.9"))
        XCTAssertFalse(window.isReleasedWhenClosed)
    }

    func testReleaseURL() {
        XCTAssertEqual(
            WhatsNewPolicy.releaseURL(version: "2.1.0-test1"),
            URL(string: "https://github.com/dbknv/verborra/releases/tag/v2.1.0-test1")
        )
    }

    // MARK: Sparkle appcast notes (A9)

    private func runReleaseNotes(_ version: String, in root: URL) throws -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.arguments = [root.appendingPathComponent("scripts/release-notes").path, version]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(bytes: data, encoding: .utf8) ?? "")
    }

    func testReleaseNotesScript_matchesAppSection() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let changelog = try String(contentsOf: root.appendingPathComponent("CHANGELOG.md"), encoding: .utf8)
        let expected = try XCTUnwrap(WhatsNewPolicy.sections(in: changelog).first { $0.version == "1.4.1" })

        let found = try runReleaseNotes("1.4.1-test1", in: root)
        XCTAssertEqual(found.status, 0)
        XCTAssertEqual(found.output.trimmingCharacters(in: .whitespacesAndNewlines), expected.body)

        XCTAssertEqual(try runReleaseNotes("9.9.9", in: root).status, 1)
    }
}
