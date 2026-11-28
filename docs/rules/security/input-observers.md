---
description: Code that observes system input: what it may log and which thread it runs on
always: true
---

# Input observers

### Rule: input observers do not log keystrokes
Code that observes system input (event taps, key monitors) MUST NOT log, store, or transmit keystrokes or characters.
Why: docs/speckit_archive/constitution.md:128-130

### Rule: input observers log only shortcut fired and own state
Input-observing code MAY log only that a configured shortcut fired and the state of the observer itself.
Why: docs/speckit_archive/constitution.md:130-131

### Rule: input observers off the main thread
System-wide input observers MUST NOT run on the main thread, so that a stalled UI cannot delay keyboard input for other applications. Spec 015 adds: never run the event tap on the main run loop; an active tap on a blocked main run loop delays all keyboard input system-wide until macOS disables it.
Why: docs/speckit_archive/constitution.md:132-134, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:40, docs/speckit_archive/specs/015-reliability-shortcuts-models/research.md:187
Enforced: VerborraTests/Services/FnTrackingTests.swift

### Rule: what counts as an input observer
"Observer" means a component that sees input destined for other applications: active or listen-only event taps (CGEventTap) and global NSEvent monitors. Registered hotkeys (Carbon `RegisterEventHotKey`) receive only their own key combination, and app-local key monitors see only the app's own events; neither is an observer under this rule.
Why: docs/speckit_archive/constitution.md:134-139
