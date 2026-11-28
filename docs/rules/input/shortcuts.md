---
description: Global shortcuts: Fn detection, validation, Carbon and CGEventTap registration, recorder, formatting
paths: ["Verborra/**"]
---

# Shortcuts

### Rule: detect Fn only from flagsChanged of keyCode 63
Fn counts as held only from the `flagsChanged` transitions of `kVK_Function` (keyCode 63), never from the `.function` flag on keyDown: `.function` / `maskSecondaryFn` is also set on arrow keys, F1–F12, Home/End/PgUp/PgDn and Forward Delete without Fn held.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:176, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:171
Enforced: VerborraTests/Services/FnTrackingTests.swift

### Rule: validate every global shortcut with ShortcutValidator before saving
Validate every global shortcut with `ShortcutValidator.validate(_:)`, which returns `.ok` or `.rejected(reason)`, before saving; reject modifier-less, overlay-conflicting and system-reserved combos; on rejection keep the previous shortcut.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:13, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:199, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:207
Enforced: VerborraTests/Models/ShortcutValidatorTests.swift

### Rule: pause the global hotkey while a shortcut is being recorded
Pause global hotkey handling (`GlobalHotkeyService.isPaused = true`) while a shortcut is being recorded.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:180

### Rule: global shortcuts without Fn register through Carbon via KeyboardShortcuts
Register shortcuts without Fn through Carbon via KeyboardShortcuts (`setShortcut(.init(carbonKeyCode:carbonModifiers:), for: .toggleOverlay)` plus `onKeyDown`); no permission is needed. A second global-hotkey mechanism (CGEventTap) runs alongside Carbon for Fn shortcuts.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:182, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:200

### Rule: Fn shortcuts use an active CGEventTap on a dedicated background thread
For shortcuts with Fn, clear the Carbon shortcut and install an active `CGEventTap` on a dedicated background thread with its own run loop, never main; it needs Accessibility (already requested).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:13, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:183
Enforced: VerborraTests/Services/FnTrackingTests.swift

### Rule: local key monitors handle only events of their own window
A local key monitor handles an event only if it belongs to its own window (the overlay's `keyDown` monitor: only if `event.window === overlayPanel`); anything else passes through untouched.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:213, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:13

### Rule: render every shortcut with ShortcutFormatter
Render every shortcut as `🌐︎ ⌃ ⌥ ⇧ ⌘ Key` with the one formatter `ShortcutFormatter.symbols(for:)`, used everywhere (the Settings field and `ControlBarView.formattedShortcutLabel`).
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:13, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:185
Enforced: VerborraTests/Models/GlobalShortcutTests.swift

### Rule: Fn shortcuts require Accessibility permission
Fn shortcuts require Accessibility; the event tap uses the Accessibility permission the app already requests.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:57

### Rule: KeyboardShortcuts is used only for Carbon registration
Use KeyboardShortcuts only through `setShortcut`/`onKeyDown`/`disable`; do not use its `Recorder`.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:175, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:193

### Rule: the event tap re-enables itself after macOS disables it
On `tapDisabledByTimeout` or `tapDisabledByUserInput` the event tap re-enables itself and logs.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:183

### Rule: a global shortcut needs a regular key and at least one modifier
A global shortcut needs a regular key and at least one modifier: reject a shortcut with no modifier; Fn on its own (keyCode 63) or any modifier-only press is never a regular key, so Fn is supported only as a modifier with a regular key.
Why: docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:201, docs/speckit_archive/specs/015-reliability-shortcuts-models/spec.md:474
Enforced: VerborraTests/Models/ShortcutValidatorTests.swift
