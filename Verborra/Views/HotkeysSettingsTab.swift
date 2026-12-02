import SwiftUI

// MARK: - HotkeysSettingsTab (spec 015, T076)

struct HotkeysSettingsTab: View {
    @Bindable var viewModel: SettingsViewModel
    @Environment(LocalizationManager.self) private var l10n
    @Environment(GlobalHotkeyService.self) private var hotkeyService: GlobalHotkeyService?
    @Environment(\.compactHotkeyService) private var compactHotkeyService

    var body: some View {
        Form {
            Section(l10n.string("settings.hotkeys.overlaySection")) {
                if let hotkeyService {
                    shortcutRow(hotkeyService, title: "settings.hotkeys.globalHotkey", isCompact: false)
                }
                if let compactHotkeyService {
                    shortcutRow(compactHotkeyService, title: "settings.hotkeys.compactHotkey", isCompact: true)
                }
            }
        }
        .formStyle(.grouped)
    }

    /// One row per service: recorder, Reset to default, rejection and status. The compact row adds Clear and a hint (issue #4).
    @ViewBuilder
    private func shortcutRow(_ service: GlobalHotkeyService, title: String, isCompact: Bool) -> some View {
        LabeledContent(l10n.string(title)) {
            HStack(spacing: 8) {
                ShortcutRecorderField(
                    shortcut: service.shortcut,
                    onCapture: { service.apply($0) },
                    onRecordingChanged: { recording in
                        // Both hotkeys pause while either field records.
                        hotkeyService?.isPaused = recording
                        compactHotkeyService?.isPaused = recording
                    }
                )
                .frame(width: 180)
                Button(l10n.string("settings.hotkeys.reset")) {
                    service.resetToDefault()
                }
                if isCompact {
                    Button(l10n.string("settings.hotkeys.clear")) {
                        service.clear()
                    }
                    .disabled(service.shortcut == nil)
                }
            }
        }

        if isCompact {
            Text(l10n.string("settings.hotkeys.compactHint"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }

        if let rejection = service.lastRejection {
            Text(rejection.message)
                .font(.caption)
                .foregroundStyle(.orange)
        }

        switch service.status {
        case .needsAccessibility:
            Text(l10n.string("settings.hotkeys.needsAccessibility"))
                .font(.caption)
                .foregroundStyle(.secondary)
            PermissionStatusView(permissionType: .accessibility)
        case .failed(let message):
            Text(message)
                .font(.caption)
                .foregroundStyle(.red)
        case .off:
            // A set shortcut left unregistered equals the other one; a cleared one needs no note.
            if service.shortcut != nil, service.lastRejection == nil {
                Text(ShortcutRejection.usedByOtherShortcut.message)
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        case .active, .paused:
            EmptyView()
        }
    }
}

extension EnvironmentValues {
    /// The compact mode's hotkey service (issue #4), set on the Settings scene.
    @Entry var compactHotkeyService: GlobalHotkeyService?
}
