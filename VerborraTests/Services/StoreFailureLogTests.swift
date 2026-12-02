import Foundation
import XCTest
@testable import Verborra

// MARK: - StoreFailureLogTests (issue #30, A15)

@MainActor
final class StoreFailureLogTests: XCTestCase {
    private var capture: LogCapture!
    private var restoreLogger: (() -> Void)?
    private var folder: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("StoreFailureLogTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        capture = LogCapture()
        restoreLogger = capture.install()
    }

    override func tearDown() {
        restoreLogger?()
        try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
        try? FileManager.default.removeItem(at: folder)
        super.tearDown()
    }

    /// The entry with `message` whose error code has the `domain:code` form and no path.
    private func assertOneStoreError(_ message: String, file: StaticString = #filePath, line: UInt = #line) {
        let entries = capture.entries(message)
        XCTAssertEqual(entries.count, 1, file: file, line: line)
        guard let entry = entries.first else { return }
        XCTAssertEqual(entry.level, "ERROR", file: file, line: line)
        let code = entry.error?.errorCode ?? ""
        XCTAssertNotNil(code.range(of: #"^[A-Za-z0-9_.]+:-?\d+$"#, options: .regularExpression), code, file: file, line: line)
        let text = (try? JSONEncoder().encode(entry)).flatMap { String(bytes: $0, encoding: .utf8) } ?? ""
        XCTAssertFalse(text.contains(folder.lastPathComponent), "the entry holds the path", file: file, line: line)
    }

    func testInvalidPromptsJSON_logsLoadError() throws {
        let url = folder.appendingPathComponent("prompts.json")
        try Data("{not json".utf8).write(to: url)
        _ = PromptsStore(fileURL: url)
        assertOneStoreError("Prompts load failed")
    }

    func testInvalidVocabulariesJSON_logsLoadError() throws {
        let url = folder.appendingPathComponent("vocabularies.json")
        try Data("{not json".utf8).write(to: url)
        _ = VocabularyStore(fileURL: url)
        assertOneStoreError("Vocabulary load failed")
    }

    func testSaveIntoReadOnlyFolder_logsSaveErrors() throws {
        let vocabulary = VocabularyStore(fileURL: folder.appendingPathComponent("vocabularies.json"))
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: folder.path)

        _ = PromptsStore(fileURL: folder.appendingPathComponent("prompts.json"))
        vocabulary.save()

        assertOneStoreError("Prompts save failed")
        assertOneStoreError("Vocabulary save failed")
    }
}
