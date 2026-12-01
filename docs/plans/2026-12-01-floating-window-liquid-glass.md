# Plan: floating window in the macOS 27 style (issue #5)

Started 2026-12-01. Rules: `product/principles`, `platform/stack`, `platform/architecture`, `ui/localization`,
`ui/texts`, `input/shortcuts`, `logging/events`. ADR-0003 (macOS 26 APIs directly, no fallback).

The floating window (compact panel and chat) is rebuilt on system Liquid Glass (`glassEffect`) with the
designer's layout and spring motion. Every product behaviour, error message and recovery action stays. The Mini
pill (issue #4) is not part of this work; board 3.3 is an exploration and not built.

Code map:

- Tokens: `Verborra/Models/OverlayLayout.swift` (sizes, panel canvas frames), `Verborra/Models/OverlayMotion.swift`
  (every spring, delay and keyframe below; `reduced` for Reduce Motion).
- What the window shows: `Verborra/Models/OverlayPresentation.swift` (`OverlayNotice`, `OverlayStatus`,
  `OverlayPrimaryAction`).
- Style kit: `Verborra/Views/Components/OverlayStyle.swift` (palette, glass shell, pills, tooltip) and
  `OverlayTransitions.swift` (value swap, jelly, loops, control entrance).
- Panel: `OverlayPanel.swift` — a transparent canvas (shell plus 48 pt margin) whose frame changes only at show and at
  compact → chat, without animation; `OverlayPresence` defers the order-out until the hide motion ends.

## Glass transparency

**Settings › General › Recording window › Glass transparency** stores a tint opacity 0…1 over the system glass
(`overlayGlassOpacity` in UserDefaults, default 0.08). With Reduce Transparency on, the shell is opaque whatever the
slider says. The owner tuned the default by eye on the running app (M10): 0.08, down from the plan's starting
value 0.4; `AppSettings.defaultOverlayGlassOpacity` and `OverlayGlassSettingTests` hold the same number.

## Design reading
The designer's handoff (Markdown and HTML boards) was read in full for the compact, chat, morph and swap boards.

Where the handoff Markdown (MD) and the HTML disagree, and what the plan follows:

| # | Topic | MD | HTML | Plan follows |
|---|---|---|---|---|
| D1 | Value-change spring | 0.31 / 0.42 (§7.3) | Compact panel: ζ 0.45, ω 18 → 0.35 / 0.45; 0.31 / 0.42 is the Mini pill (ζ 0.42, ω 20) | HTML, 0.35 / 0.45 |
| D2 | Status swap | capsule jelly 0.75 s; content from 12 below, blur 10, 0.55 s | Compact panel defines `gCap`/`gCapJ` but binds them to nothing; the top row swaps instantly | MD for the content (12 pt, blur 10, 0.55 s ease-out); no capsule jelly, the compact panel has no capsule |
| D3 | Hide order | buttons first, then the shell shrinks | everything starts at once (shell opacity is delayed 0.14 s, blur 0.06 s); hidden after 0.38 s | HTML |
| D4 | Waveform edge fade | 22 % / 78 % | 18 % / 82 % | HTML |
| D5 | Height sums | bottom row 48 | 64 + 0.5 + (8 + 28 + 10) = 110.5, not 114; chat 392 + 54 + 0.5 + 46 = 492.5 | outer sizes 440 × 114 and 520 × 492 (MD, boards, canvas.json); top row 64, divider 0.5, the bottom row takes the rest with 28 pt pills centred |
| D6 | Hover and press tint | hover black 7 % / white 12 %, press 13 % / 20 % (Mini values) | Compact and chat: hover black 10 % / white 16 %; no press style | HTML for hover, MD for press (13 % / 20 %, scale 0.92 in 0.1 s) |
| D7 | Notice action pill | not listed | fill black 8 % / white 16 %, 28 pt high, 12.5 semibold | HTML |
| D8 | Tooltip keycaps | "⌥" "Space"; "Cancel" shows the ⌥ Space keycaps while its label says Esc | same | repo rule: `ShortcutFormatter` glyphs (␣ for Space, the user's real shortcut); Cancel start shows the global shortcut (it cancels a start today), Cancel processing shows no keycap |
| D9 | AppKit and SwiftUI snippets | `NSVisualEffectView` fallback; `.transition(.asymmetric…)` with a custom transition; 72 pt above the bottom | — | no fallback (issue #5, ADR-0003); `AsymmetricTransition(insertion:removal:)` (the form that typechecks for a custom `Transition`); the app's position stays |
| D10 | Board 2.3 extras | not described | `@keyframes cring, ciri, csweep, cspark`, `@property --ca`, theme keys `lens, ring, spark, i1…i4`, values `iriOp…sweepDelay`: defined, bound to no element in the template (`iriOp` and `sweep` are computed for inflate and deflate, `rings` for `seed` and `pop`, two phases that are never set; the board only uses hidden, inflate, shown, deflate) | not part of the appear motion; leftovers of a dropped variant; not built |
| D11 | Pause | removed | Compact panel still carries `paused`, `pauseLabel`, `togglePause` | MD; not built |
| D12 | Issue text against the handoff | — | — | the handoff is newer: radius 22 (issue: 24–28), status slot + waveform + timer in one row (issue: caption row), bar opacity by height with no accent colour (issue: newest bars in the accent colour). The transparency slider comes from the issue |
| D13 | Glass tint | — | CSS imitation: compact alpha 0.62 / 0.60, chat 0.80 / 0.62 | real system glass with one adjustable tint for both surfaces (base #FCFCFE light, #242428 dark) |
| D14 | System row icon | "gearshape-like sun icon" | a sun | `sun.max` |

HTML-only values the MD omits (all used): shell opacity 0.14 s and blur 0.30 s on appear; top-row durations; the divider motion; hide delays; the morph jelly delay 0.05 s; the spring sample windows (1.0 s, 0.9 s) are CSS sampling lengths, not SwiftUI parameters.

### Layout tokens
- Compact 440 × 114, radius 22. Top row 64 (padding 16, gap 12): status slot 32 circle (dot 9); waveform flexible, 32 high; timer 14 semibold, monospaced digits. Processing: caption 13.5 semibold over the indeterminate bar (gap 7). Notice: slot 32 with a 16 pt symbol, title 13.5 semibold, hint 12 secondary (up to two lines, full text in the tooltip and the accessibility label), action pill 28 high. Divider 0.5, inset 12. Bottom row: padding 10, pills 28 high radius 14, gap 4; microphone pill icon 14 + chevron 8; language 12 semibold, tracking 0.03 em; prompt 12 medium with a 13 pt icon; primary 12 semibold with an 11 pt icon; close 28 circle with a 10 pt `xmark`.
- Chat 520 × 492, radius 22. List padding 12 / 12 / 10, gap 8. Meta rows 36 high, radius 14, hairline edge, 12.5 semibold secondary, chevron turns 180° in 0.2 s; Transcription row 84 % wide, right. Bubbles max 84 %, min 200, radius 16, header 24 high 11.5 semibold, text 13.5 with line height 1.45; action icons 24 circles at 35 % opacity, 100 % on bubble hover; copy turns into a green check for 1.4 s. AI-writing bubble 40 high. Input 42 high (grows with the text as today), radius 21; Send 30 circle `arrow.up`. Divider, then the same bottom bar as the compact panel.
- Tooltip: plate #242426 94 % (light) or #3E3E42 97 % with a white 16 % hairline (dark), text #F5F5F7 11.5 medium, keycaps 10.5 semibold in radius-4 chips, plate radius 8, 8 pt above the control; leading-aligned for the first control, trailing for the last, centred otherwise.
- Colours: handoff §5 (text, control tint, record red #E5362C, soft red, soft green, warning #C93400 / #FF9F0A with a 10 % / 18 % fill, violet AI bubble, neutral user bubble, tooltip plate, menu selection = accent colour).

### Motion tokens
`response / damping` are SwiftUI `.spring(response:dampingFraction:)` values; ζ and ω from each board's `spring()` call give the same numbers (response = 2π / ω).

| Motion | Tokens |
|---|---|
| Appear · shell | from a 24 × 24 seed (radius 12, scale 0.5, opacity 0, blur 8) at the centre of the compact frame; width 0.52 / 0.42; height and corner 0.37 / 0.36; scale 0.26 / 0.38; opacity 0.14 s ease-out; blur 0.30 s ease-out |
| Appear · content | elliptical reveal from the centre 0.48 / 0.70 after 0.08 s; top row after 0.06 s: opacity 0.30 s, blur 8 → 0 in 0.40 s, scale 0.8 → 1 on 0.35 / 0.45; divider: opacity 0.30 s, width 20 % → 100 % in 0.50 s, curve (0.2, 0.8, 0.2, 1) |
| Appear · controls | order microphone, language, prompt, primary, close; delays 0.24, 0.19, 0.14, 0.19, 0.24 s; from x +60, +40, +20, −40, −60 and y −10, scale 0.5, blur 6; spring 0.35 / 0.45; opacity 0.22 s; blur 0.35 s |
| Hide | controls: opacity 0.12 s and transform 0.16 s ease-in, delays 0, 0.03, 0.06, 0.03, 0 s; top row 0.14 s; reveal 0.18 s; shell back to the seed: width and scale 0.34 s and height 0.30 s on curve (0.5, 0, 0.2, 1), corner 0.30 s, opacity 0.20 s after 0.14 s, blur 0.30 s after 0.06 s; order out at 0.38 s |
| Morph · shell | width 440 → 520 on 0.48 / 0.50; height 114 → 492 on 0.57 / 0.62; jelly 0.8 s ease-out after 0.05 s, anchored at the bottom: (0.985, 1.025) at 30 %, (1.008, 0.99) at 60 %, then 1 |
| Morph · content | compact out: opacity 0.16 s, blur → 8 in 0.20 s, up 24 and scale 0.96 in 0.30 s, all ease-in; chat in: opacity 0.30 s and blur 8 → 0 in 0.40 s after 0.14 s, from 30 below and scale 0.97 on 0.45 / 0.72 after 0.14 s, reveal from the bottom (top inset 78 % → 0) on 0.45 / 0.72 after 0.10 s |
| Value change | the value and the status row change instantly (R20); pill jelly 0.70 s ease-out: (1.2, 0.84) at 28 %, (0.92, 1.1) at 52 %, (1.04, 0.97) at 76 %, then 1; timer digits roll in 0.3 s (numeric text, counting down) |
| Hover, press | fill fades in 0.15 s; press: darker fill and scale 0.92 in 0.10 s |
| Loops | record dot 1.4 s: opacity 1 ↔ 0.45, scale 1 ↔ 0.8; spinner 0.9 s linear; indeterminate bar 3 high, segment 35 %, 0 ↔ 65 %, 1.1 s, curve (0.45, 0, 0.55, 1), autoreverse; AI dots 6 pt, 1.2 s, 0.15 s apart, opacity 0.25 → 1, up 3; idle bars 4 high, opacity 0.22 ↔ 0.55, height × 1 ↔ 1.9, 2.2 s, 0.06 s per bar |
| Reduce Motion | every spring, jelly, travel, scale and blur above becomes a 0.2 s cross-fade; waveform amplitude × 0.4; the spinner and the indeterminate bar stay (progress must show); dot and idle loops keep opacity only |


## Match table
Status values: matches · differs · missing in the app · in the app, missing in the design. "Plan" says what is built; the product's behaviour wins over the design's example content.

| Item | Design | App today | Status | Plan |
|---|---|---|---|---|
| State: Ready | grey dot slot, idle ripple, grey "00:00"; **Start** soft green `play.fill` | `RecordingState.idle`: microphone icon and a hint text; "Start" with a shortcut badge | differs | design look; the timer shows the full remaining time in grey (the app counts down, see Q7) |
| State: Starting | — | `.starting(attempt:)`: spinner, "Starting microphone…" or "Switching to <name>…"; "Cancel" | in the app, missing in the design | Processing layout with those captions; primary **Cancel** (neutral) = `cancelStart` |
| State: Recording | red slot with a pulsing dot, 40-bar waveform, timer; **Done** soft red `stop.fill` | 30 grey bars, countdown timer that turns red in the last 30 s; "Stop" | differs | design look; countdown kept, last 30 s in the warning colour; label "Done" |
| State: Processing | spinner slot, "Transcribing…" or "Rewriting…", indeterminate bar; **Cancel** | `.transcribing` "Recognizing speech...", then `.formatting` "Formatting result..."; `ProgressView`; a disabled "Start" | differs | design look; the caption follows the real stage with the existing strings and swaps with the status motion; **Cancel** = new `cancelProcessing()` (Q6) |
| State: No Microphone Access | `mic.slash` in an orange circle, title, hint, **Open Settings**; orange microphone pill; Start in the disabled look | red `mic.slash.fill`, title, description, bordered "Open Settings" | differs | design, except Start: it keeps today's enabled rule (see the rules under "Error map") |
| State: No Connection | "!" in an orange circle, "No Connection", "Recording saved…", **Retry** | generic error row: red triangle, "No network connection", icon-only retry | differs | design |
| State: other errors | — | generic error row for the other `RecordingError` cases | in the app, missing in the design | "Error map" |
| State: Inserted / Undo, Pause | removed | absent | matches | — |
| State: Chat | 520 × 492 glass | 440 wide, half the screen high, opaque grey | differs | design size |
| State: Chat · AI writing | violet bubble, `sparkles`, three dots | streaming message: text with a `ProgressView` and "..." | differs | dots bubble while the streamed reply is empty; then the text streams in the bubble with the dots under it |
| State: Chat · voice input | — (only **Continue**) | the input field shows the waveform, the remaining time and a stop button | in the app, missing in the design | kept in the field in the new style; primary becomes **Done** (soft red); a spinner while it transcribes |
| State: Chat · editing a reply | only the edit icon | inline editor with cancel and confirm | in the app, missing in the design | kept, restyled with the same tokens |
| State: Chat · failed follow-up | — | the error text replaces the AI bubble text | in the app, missing in the design | kept as today |
| Control: microphone pill | `mic` + chevron | transport symbol (laptop, headphones, cable, mic) + badge "1" | differs | transport symbol kept, chevron, no badge; a small spinner replaces the symbol while Bluetooth switches (today a separate spinner) |
| Control: language pill | code + chevron | output-language code + badge "2" | matches, minus the badge | code + chevron |
| Control: prompt ("mode") pill | icon + name + chevron | name + badge "3" | differs | `text.alignleft` for the built-in Speech To Text prompt, violet `sparkles` for every other prompt; name through `PromptNameRule.display` |
| Control: primary | Start / Done / Cancel | Start / Stop / Cancel + shortcut badge | differs | per state, no badge |
| Control: close | `xmark` circle, "Close" | "Exit" + "Esc" badge | differs | design |
| Control: chat rows | whole row is the button, chevron rotates | header with chevron and copy icon buttons | differs | design |
| Control: chat bubbles | AI violet with `sparkles`, user neutral with a person icon; faint action icons, green check after copy | all grey; always-visible icons, no feedback | differs | design |
| Control: chat input | field + Send; no microphone; placeholder | field (1–5 lines) + microphone + Send; no placeholder | differs | design; the microphone action moves to **Continue**; 1–5 lines kept |
| Control: chat bottom bar | Copy · Paste · Continue · Close | Copy · Paste · a "Start" that does nothing · Exit, with badges | differs | design; Copy still copies and closes the window |
| Control: Paste disabled | "No text field in focus" | disabled without Accessibility access | differs | the app's rule; the tooltip names the app's reason |
| Menu: language | English, Russian, Spanish, German, Auto-detect; code on the right | title "Output language", ten languages, check mark | differs | the app's list; Auto-detect is missing in the app and not built |
| Menu: prompt | Speech to Text, three example prompts, "Edit prompts…" | title "Using prompt", the user's prompts | differs | the app's list; "Edit prompts…" is missing in the app and not built |
| Menu: microphone | not designed | title "Input device", System Default, devices | in the app, missing in the design | kept |
| Menu: chrome | custom 232-wide glass menu, blue hover row, check column | native `Menu` | differs | the design's menus (R19) |
| Shortcut: global (⌥Space) | Start / Stop / Continue / Retry | same: start, stop, cancel a start, retry in an error, voice input in the chat; user-configurable | matches | — |
| Shortcut: Esc | cancel processing, or close | always closes | differs | the app's behaviour (Q10) |
| Shortcut: 1 · 2 · 3 | open the menus | cycle to the next value | differs | cycling kept (Q9); the prototype's click also cycles |
| Shortcut: ⌥C · ⌥V | copy, paste | same, plus ⌥⇧C and ⌥⇧V for plain text | matches; the plain variants are in the app, missing in the design | kept |
| Shortcut: ⌘, | proposed | absent | missing in the app | not built (Q3) |
| Shortcut: ⌘W, Return | Return sends | ⌘W closes, Return sends | ⌘W is in the app, missing in the design | kept |
| Animation: appear / hide | board 2.3 | instant `orderFrontRegardless` / `orderOut` | missing in the app | built |
| Animation: Compact → Chat | board 2.4 | `NSAnimationContext` height change, 0.25 s ease | differs | built; the panel frame changes once without animation, the shell animates inside |
| Animation: Chat → Compact | board 2.4 collapse | no such path | missing in the app | not built |
| Animation: value change, hover, press | boards 1.4, §6.5 | none | missing in the app | built |
| Animation: waveform and loops | §7.4, §7.5 | 30 bars with a 0.1 s ease; `ProgressView` | differs | built |
| Tooltips | custom plate with keycaps on hover or focus | system `.help` on some controls | differs | built |
| Reduce Motion, announcements, shortcut in labels | §7.6, §8 | none | missing in the app | built |
| Glass transparency setting | not in the handoff | absent | missing in the app (asked by the issue) | built |


## Error map
Titles are new strings (English / Russian); hints reuse the existing message unless given. The slot is always the 32 pt orange circle. "Shown today: no" marks errors the code raises in the chat phase, where nothing renders them (`OverlayContentView` shows only the chat there).

| # | App error and source | Shown today | Presentation | Symbol | Title | Hint | Action |
|---|---|---|---|---|---|---|---|
| E1 | Microphone permission not granted (`PermissionManager.microphoneStatus`), any state | yes | design: No Microphone Access | `mic.slash` | existing `recording.noMicAccess.title` | existing `recording.noMicAccess.description` | Open Settings → `openSettings()` |
| E2 | `.microphonePermissionDenied` (capture refused) | yes | design: No Microphone Access | `mic.slash` | same title | `error.micPermissionDenied` | ⚙︎ Settings → Microphone privacy pane |
| E3 | `.networkUnavailable` (transcription or formatting) | yes | design: No Connection | `exclamationmark` | "No Connection" / «Нет соединения» | "Recording saved" / «Запись сохранена» | Retry → `retryFromError()` |
| E4 | `.apiKeyNotConfigured` (start without a key; HTTP 401; `ProcessingError.apiKeyMissing`) | yes | proposed | `key.slash` | "No API Key" / «Нет API-ключа» | `error.apiKeyNotConfigured` | Open Settings |
| E5 | `.modelUnavailable(name, .text or .speechToText)` | yes | proposed | `exclamationmark` | "Model Unavailable" / «Модель недоступна» | `error.modelUnavailable.text` or `.stt` | Open Settings |
| E6 | `.transcriptionFailed(message)` (also `ProcessingError.transcriptionFailed`, audio conversion, unknown errors) | yes | proposed | `exclamationmark` | "Transcription Failed" / «Ошибка распознавания» | the message | Retry |
| E7 | `.formattingFailed(message)` (also `ProcessingError.formattingFailed`, `.modelNotSupported`) | yes | proposed | `exclamationmark` | "Formatting Failed" / «Ошибка форматирования» | the message | Retry |
| E8 | `.silenceDetected`, `.emptyTranscription` | yes | proposed | `waveform.slash` | "No Speech Detected" / «Речь не обнаружена» | none | Retry |
| E9 | `.recordingStartFailed(reason, deviceName)` (every `AudioSetupError`: device unavailable, format mismatch, audio exception, engine start, timeout) | yes | proposed | `mic.badge.xmark` | "Microphone Didn't Start" / «Микрофон не запустился» | "<device> (<short reason>)" | Retry |
| E10 | `.microphoneNotAvailable` (CoreAudio error) | yes | proposed | `mic.slash` | existing `error.micNotAvailable` | none | Retry (today only the shortcut) |
| E11 | `.deviceDisconnected(name)` (`DeviceErrorReason.disconnected`, device list callback) | yes | proposed | `cable.connector.slash` | "Microphone Disconnected" / «Микрофон отключён» | the device name | Retry (today only the shortcut) |
| E12 | `.deviceFormatChanged(name)` (`DeviceErrorReason.formatChanged`) | yes | proposed | `mic.badge.xmark` | "Microphone Changed Format" / «Микрофон изменил формат» | the device name | Retry |
| E13 | `.deviceUnavailable` (Bluetooth switch failed or timed out) | yes | proposed | `mic.slash` | "Microphone Unavailable" / «Микрофон недоступен» | none | Retry |
| E14 | `.deviceNotResponding` (declared, never raised) | — | proposed | `mic.slash` | existing `error.deviceNotResponding` | none | Retry |
| E15 | `.fileSizeLimitReached` | yes | proposed | `exclamationmark` | "Recording Too Large" / «Запись слишком большая» | "25 MB limit" / «Лимит 25 МБ» | none; Start below begins a new recording, as today (a retry would send the same file) |
| E16 | `.recordingTooLong` (declared, never raised) | — | proposed | `exclamationmark` | existing `error.recordingTooLong` | none | none; Start below |
| E17 | `.notRecording` | yes | proposed | `exclamationmark` | existing `error.notRecording` | none | Retry |
| E18 | `.accessibilityNotGranted` (paste, chat phase) | no | proposed, as a notice row in the chat | `accessibility` | "No Accessibility Access" / «Нет доступа Accessibility» | "Text copied to clipboard" / «Текст скопирован в буфер обмена» | ⚙︎ Settings → Accessibility privacy pane |
| E19 | `.pasteTargetUnavailable` (paste, chat phase) | no | proposed, notice row in the chat | `exclamationmark` | "Target App Unavailable" / «Целевое приложение недоступно» | "Text copied to clipboard" | ✓ OK → `clearError()` |
| E20 | Any of E2–E17 raised by voice input in the chat (`startInputRecording`, `stopInputRecording`, device callbacks) | no | notice row in the chat with the same symbol, title and hint, except E3, which has no hint there (voice input keeps no audio, so "Recording saved" would be false) | as above | as above | as above, E3 none | the Settings actions stay; every other action is OK → `clearError()`, which also frees a voice input stuck after a device error (a retry belongs to the pre-processing pipeline) |
| E21 | A follow-up chat request fails (`sendMessage`) | yes | kept: the localized error text in the AI bubble | — | — | — | send again |
| E22 | `PasteError.eventSourceUnavailable` | no window state | kept: the text is copied and the window closes | — | — | — | — |
| E23 | Bluetooth profile switch in progress (not an error) | spinner in the bar | spinner in the microphone pill, tooltip and label "Switching…" | — | — | — | — |
| E24 | No API key before recording | Start disabled | Start disabled; the shortcut shows E4 | — | — | — | — |
| E25 | Shortcut registration and validation (`GlobalHotkeyService.status`, `lastRejection`), Keychain, API key validation, update and debug-audio errors | never in this window (Settings, onboarding, logs) | unchanged | — | — | — | — |

Rules for all notices: the full message stays in the tooltip and the accessibility label; in the pre-processing phase the bottom-row Start and the global shortcut keep today's behaviour (Start begins a new recording and keeps today's enabled rule, so the design's "Start (disabled look)" in the two error boards is not used; the shortcut calls `retryFromError()`); the microphone pill turns orange only for E1 and E2.

After the owner's review on the running app: the rows marked `exclamationmark` draw `exclamationmark.circle`, every action button carries a symbol and one or two words (⚙︎ Settings, ↻ Retry, ✓ OK), and the button takes only its own width (at most 160 pt) at the trailing edge, so the title and hint run up to it.


## Decisions
The owner accepted every recommended answer below.

- Q1 (handoff 1) AI bubble colour: Violet, the component default.
- Q2 (handoff 2) Language list and prompt names: the app's own (ten output languages named in the interface language; the user's prompts). No Auto-detect and no "Edit prompts…" row in this issue.
- Q3 (handoff 3) Shortcut for Open Settings: none now; the notice button and its VoiceOver action are enough.
- Q4 (handoff 4) Menus above or below: menus stay native, so the system places them.
- Q5 (handoff 5) When the chat opens: as today, always when processing ends, for every prompt including Speech To Text.
- Q6 Cancel during processing: a real cancel that returns to Ready and discards the recording (the design's state flow; one view-model method with tests). Cheaper alternative: Cancel closes the window, which is what Esc does today.
- Q7 Timer: keep the app's countdown of the remaining time (the design counts up), with the last 30 s in the warning colour; Ready shows the full time in grey.
- Q8 Errors raised in the chat phase are invisible today (paste without Accessibility, paste target gone, voice input failing). Recommended: show them as the same notice row above the input field (E18–E20). This fixes an existing gap; say no to leave it for a separate issue.
- Q9 Keys 1 / 2 / 3: keep cycling the value (today's behaviour and what the value-change motion shows) instead of opening the menus.
- Q10 Esc during processing: keep "close the window".
- Q11 Glass transparency: a slider in Settings › General under a new "Recording window" section, stored as a tint opacity 0…1, default 0.08 (tuned by eye from the starting 0.4); the final default is recorded in `docs/plans/`.
- Q12 Labels: "Done" replaces "Stop" and "Close" replaces "Exit" (the design's wording).
- Q13 Issue #6: close it with this PR; move "the pill morphs into the full window" to #4.
- Q14 Position: keep 2 % above the bottom of the visible frame (the handoff says 72 pt).
- Q15 Visual sign-off against the canvas (light and dark, every state, slow-motion comparison of the three motions) is the owner's, at review; the prototype cannot be rendered in the build.


## Rulings
- R1: The NSPanel is a transparent canvas (shell plus a 48 pt margin) whose frame changes only twice, at show and at compact → chat, without animation; all motion is SwiftUI inside it — the AGENTS.md rule forbids animating the frame with SwiftUI, a spring cannot run through `NSAnimationContext`, and issue #6 asks for content-only animation — if the canvas blocks clicks, the margin and the shadow must shrink (M6).
- R2: Superseded by R19. Menus stay native `Menu`s — on macOS 26 they already are glass with an accent-colour row and a check column, which is what the 232 pt menu in the design imitates; keyboard navigation and VoiceOver come free — a custom menu later is a separate task. The trailing language code and the per-prompt icon circles inside the menu are not shown.
- R3: The product wins on behaviour: countdown timer, cycling number keys, Esc closes, real stage captions, the app's languages and prompts, Paste gated by Accessibility, Copy closes the window, position 2 % above the bottom — the owner's rule that the design is a prototype — each is one line to flip (Q5, Q7, Q9, Q10, Q14).
- R4: Cancel during processing is a real cancel to Ready — it is in the design's state flow and the prototype — costs one view-model method and a stored task; if unwanted, map the button to `dismissOverlay()` and drop task 5's first half (Q6).
- R5: Chat-phase errors get a notice row — the owner requires that no error loses its message or action, and today these are raised and never drawn — small view work plus `clearError()`; if rejected, drop task 10.3 and E18–E20 stay invisible as today (Q8).
- R6: The hide follows the HTML (everything starts at once, 0.38 s) and closing from the chat uses the same shrink on the chat shell, anchored at the bottom — the design has no hide for the chat and a collapse-then-hide would take about a second — a wrong feel is fixed by tokens only.
- R7: The glass tint default is 0.08, tuned by the owner on the running app from the starting 0.4 — the design's alphas describe a CSS imitation, not system glass — the final number goes into `docs/plans/` and the test.
- R8: New pure types live in `Verborra/Models` and read `LocalizationManager` for titles, as `RecordingError.errorDescription` already does — keeps the notice map unit-testable — no new layering exception beyond the existing one.
- R9: The view files keep their names and roles (`OverlayContentView` composes, `RecordingView` is the top row, `ControlBarView` the bottom row) — the rules name them, and the diff stays reviewable — none.
- R11: Lint runs strict on the changed Swift files only — at the pinned commit `swiftlint lint --strict Verborra VerborraTests` already fails on files outside Scope (trailing commas, force casts, one complexity warning), and this issue does not touch them; `ChatBubbleView.swift` had three `multiple_closures_with_trailing_closure` warnings (lines 29, 137, 149) that its restyle removes — none; a whole-tree clean-up is a separate issue.
- R12: In the chat a notice without an action (E15, E16) gets OK as well — the chat has no Start below it to move on — none.
- R13: The System and Transcription rows lose their copy icon, as in the design; their text stays selectable — the design makes the whole row the toggle — a copy icon can come back in one line.
- R14: The shell shadow uses radius 16, y 12 (the design's CSS blur 44, y 18 would reach about 62 pt below the shell) so it fits inside the 48 pt canvas margin — M1 checks it — tokens only.
- R15: While voice input records in the chat, the field keeps a small soft-red stop button next to the bottom bar's **Done**, so the stop control stays where the waveform is — none.
- R16: `OverlayNotice` carries the localization manager used for its action title (equality ignores it), so the tests check titles in English and Russian without touching the app's language — none.
- R17: Two render tests live in `VerborraTests/Views/OverlayRenderTests.swift` — the shell springs and the bubble height are visible only when SwiftUI lays out and draws the views — the tests read drawn sizes over time in the test host, so they need a display; if they prove flaky, keep the layout test and check the shell springs by M2 and M3 only.
- R18: The hide blocks clicks inside the panel (dropped mouse events), and `ignoresMouseEvents` is never assigned — AppKit stops passing clicks through a panel's transparent pixels once that property is assigned, to any value, so the whole canvas would take clicks; this keeps the 48 pt margin and the shadow of R1 — a click on the fading shell during the 0.38 s is swallowed, not passed to the app behind.
- R19: The operator overrules R2 after running the app: the microphone, language and prompt pills open the design's custom menus (handoff §6.4, board 1.2): 232 wide, padding 5, radius 14, system glass, 8 pt above the pill and aligned to its leading edge, rows 34 high with the check column, headers and dividers on the text line, accent hover row, language codes and prompt icon circles on the right; the microphone menu, not in the design, uses the same style. Each menu is a borderless, non-activating child panel of the overlay — the overlay canvas has only a 48 pt margin and a ten-row menu is about 360 pt high — it opens below the pill when the screen has no room above and is clamped to the visible frame. While a menu is open it is the key window: Up and Down move the highlight, Return selects, Esc closes only the menu, and the overlay keys (1 · 2 · 3, Esc) do not act; a click outside or on the pill again closes it. It also closes when the overlay hides, the window phase changes, the pills are disabled or the device list changes. The product's lists stay (Q2): no Auto-detect, no "Edit prompts…", one "Using prompt" section — VoiceOver reads rows as buttons with a selected state, not as native menu items.
- R20: The operator, after running the app: values inside the pills (microphone symbol, language code, prompt, primary action) and the status row change instantly; the pill keeps its jelly. The value-change blur, scale and travel (board 1.4) and the status row's slide from below are dropped — they read as the text growing and as a scroll.
- R21: The owner adds Settings › General › **Reduce motion**, off by default (`overlayReduceMotion`). It uses `OverlayMotion.calm`: the reduced appear, hide and morph (0.2 s fades, no pop, jelly, travel or blur, no flying buttons), while the waveform and the progress loops keep their full motion. The system's Reduce Motion still wins and also lowers the waveform. A change is logged with the old and new value.

## Manual check
Run the app from the branch; compare with boards 2.1, 2.3, 2.4, 3.1 and 1.4. This list goes into the PR description.

- M1 Ready, Starting, Recording, Processing, No Microphone Access and No Connection in light and dark: glass, radius, shadow, layout; the desktop shows through; the shadow is not cut off at the edge of the transparent canvas.
- M2 Appear and hide: pop from the centre, staggered buttons, hide in about 0.4 s; the shadow moves with the shell with no jump; the shortcut during the hide reopens the window; a click on Start or a press of 1 during the hide does nothing; with auto-record on, recording starts while the window is still opening; Instruments (Animation Hitches) shows no dropped frames on open, close and the morph (issue #6's check).
- M3 Compact → Chat: the bottom edge does not move, the shell grows upward, no flicker when the panel frame changes.
- M4 Value change: press 1, 2, 3 and switch microphone, language and prompt; the status row swaps between Transcribing and Formatting.
- M5 Hover, press and tooltips on every control; no badges; the tooltip shows the real global shortcut.
- M6 Clicks 10 pt outside the glass edge (sides, above, below toward the Dock) reach what is behind; the window drags by its background.
- M7 Menus open and select as before; keys 1 / 2 / 3, Esc, ⌘W, the global shortcut, ⌥C, ⌥V, ⌥⇧C, ⌥⇧V, Return.
- M8 Errors: no API key, network off (Retry), a short silent recording, microphone unplugged while recording, paste with Accessibility off (notice in the chat).
- M9 Chat: rows collapse, bubbles, copy check, edit a reply, send a message (dots, then the stream), Continue records into the field, Paste and Copy; text contrast on a white and on a black wallpaper.
- M10 Settings › General: the slider changes the open window at once and survives a restart; Reset; Reduce Transparency makes the shell opaque; the JSONL log has one settings-change line per release or reset.
- M11 Reduce Motion: only cross-fades; the waveform stays low.
- M12 VoiceOver: each control reads its name and shortcut; Recording, Transcribing and notice titles are announced once.
- M13 Russian interface: every new string is translated; long prompt names and a long shortcut (Fn ⌘ ⇧ R) do not break the bottom row.
- M14 Onboarding microphone test still shows a moving waveform.
