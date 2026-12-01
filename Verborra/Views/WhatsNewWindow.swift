import AppKit
import SwiftUI

// MARK: - WhatsNewWindow (issue #19)

/// A normal titled window (not a panel) with the release notes; the recording overlay stays above it.
final class WhatsNewWindow: NSWindow {
    private let log = DiagnosticLogger.logger(for: .userAction)

    init(version: String, sections: [ChangelogSection]) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 480),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: true
        )
        title = LocalizationManager.shared.string("whatsNew.title", args: version)
        isReleasedWhenClosed = false
        center()

        let releaseURL = WhatsNewPolicy.releaseURL(version: version)
        let view = WhatsNewView(
            sections: sections,
            onContinue: { [weak self] in
                self?.log.info("What's New: Continue pressed")
                self?.close()
            },
            onOpenRelease: { [weak self] in
                self?.log.info("What's New: release page opened", metadata: ["url": releaseURL.absoluteString])
                NSWorkspace.shared.open(releaseURL)
            }
        )
        .environment(LocalizationManager.shared)
        contentView = NSHostingView(rootView: view)
    }
}

// MARK: - WhatsNewView

struct WhatsNewView: View {
    let sections: [ChangelogSection]
    let onContinue: () -> Void
    let onOpenRelease: () -> Void
    @Environment(LocalizationManager.self) private var l10n

    private var blocks: [ReleaseNotesBlock] {
        sections.flatMap { ReleaseNotes.blocks(from: "## \($0.version)\n\n\($0.body)") }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                        blockView(block)
                    }
                }
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            Divider()
            HStack {
                Button(l10n.string("whatsNew.releaseLink"), action: onOpenRelease)
                    .buttonStyle(.link)
                Spacer()
                Button(l10n.string("whatsNew.continue"), action: onContinue)
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(16)
        }
        .frame(minWidth: 420, minHeight: 320)
    }

    @ViewBuilder
    private func blockView(_ block: ReleaseNotesBlock) -> some View {
        switch block {
        case .heading(let level, let text):
            Text(text)
                .font(level <= 2 ? .title2.bold() : .headline)
                .padding(.top, level <= 2 ? 8 : 4)
                .accessibilityAddTraits(.isHeader)
        case .paragraph(let text):
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        case .listItem(let marker, let text):
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(marker).foregroundStyle(.secondary)
                Text(text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }
}
