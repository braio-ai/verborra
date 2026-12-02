# Start the microphone almost instantly and always record on open (issue #28)

Goal: recording is live within 300 ms of the shortcut on a built-in microphone, the window always records when it
opens, and the microphone stays closed between recordings. You press the shortcut and can speak at once; there is no
Start button, no "Starting microphone…" screen and no setting to choose between them.

Decision record: ADR-0006. Rule changed: `audio/capture` (one AVAudioEngine per recording, built ahead for a
non-Bluetooth input; the VBRTryCatch rule).

## Decisions (gate A, the owner)

| Question | Decision |
|---|---|
| Q1 Amend "new AVAudioEngine for every recording" | Yes. The owner, who owns the rules, approved the amendment and the matching VBRTryCatch change; ADR-0006 records it. |
| Q2 Target numbers | Built-in microphone through System Default: shortcut to Recording median ≤ 200 ms and p90 ≤ 300 ms; shortcut to first buffer median ≤ 300 ms. `limits.md` stays unchanged; the deviation below is documented. |
| Q3 Bluetooth and the engine built ahead | Never build ahead for a Bluetooth input, chosen or System Default. |
| Q4 Cancel while processing | Drops the recording and starts a new one at once. |
| Q5 The shortcut while the microphone connects | Cancels and closes the window, like Esc, ⌘W and Close. |
| Q6 Look while connecting | The Ready look of the same row: grey dot, grey bars with the slow ripple, grey timer; then recording with no row swap. |

Operator constraint: the microphone must not stay open between recordings; the orange microphone indicator is off
while the window is closed and no recording runs. No engine is ever kept built ahead for a Bluetooth input.

## Rulings

- R1: An engine still records once; "built ahead" only moves its creation before the shortcut.
- R2: No engine is built ahead for a Bluetooth input; Bluetooth gains only the start before the window, Recording at
  engine start and the trigger engine reuse.
- R3: A runtime guard reads this process's `kAudioProcessPropertyIsRunningInput` before and after a build; if the
  build turned it on, the engine is thrown away and nothing is built ahead until relaunch.
- R4: The shortcut while connecting cancels and closes (Q5).
- R5: Cancel while processing restarts through `cancelProcessingAndRestart()`; `cancelProcessing()` is unchanged (Q4).
- R6: Connecting uses the Ready look of the level row (Q6); connecting, Ready and recording share one row identity.
- R7: Done is shown disabled while connecting and under a notice; Recording Too Large and Recording Too Long get
  Retry, which drops the kept audio and starts a new recording.
- R8: The microphone, language and prompt pills stay blocked while connecting, as before.
- R9: `StartTimeouts.firstBuffer` stays in the 5 s budget maths although nothing waits on it.
- R10: The setup timeouts, the retry and the tap size (4096 frames) are unchanged.
- R11: The shortcut time is taken at the top of `toggleOverlay()`, the moment of the `Hotkey triggered` log line.
- R12: Tests that open the microphone run only with `TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1`; the indicator test runs
  by default on the first non-Bluetooth input, chosen by explicit id, and skips without permission or without such
  an input.
- R13: The caption "Switching to <name>…" goes with the starting row; VoiceOver still hears "Starting microphone…".
- R14: The window is presented one main-actor turn after the start is requested.
- R15: ADR-0006 is `accepted` on the owner's gate A answer.
- R16: A second shortcut in the one-turn gap before the window is presented is ignored, so two quick presses leave one
  window and one start.
- R17: The built-ahead engine is rebuilt only for the microphone chosen in Settings, never the one picked in the
  window for one session; nothing is built while a start runs or a recording is live.
- R18: A tap or start failure on a Bluetooth trigger engine fails the attempt as before (the VBRTryCatch amendment
  covers only the engine built ahead); the retry builds a fresh engine.
- R22: The rebuild of the engine built ahead waits one main-actor turn (`Task.yield`) and decides then; requests
  while one waits join it. A switch or a restart on a new default input resets and starts in the same turn, and the
  start reaches the host queue first. A start that suspends before it counts itself (a chosen Bluetooth microphone's
  profile switch) can still find a build in front of it.
- R23: An engine built before a sleep is never kept and never records. The host detects a sleep from the time asleep
  (`CLOCK_MONOTONIC_RAW` minus `CLOCK_UPTIME_RAW`, read signed), so the wake observer builds a new engine, and a start
  that comes before the wake notification is covered too.

## Known deviation from hotkey-to-recording (Q2)

`limits.md` hotkey-to-recording is a maximum of 300 ms and stays unchanged. Under this change some starts still exceed
it, and that is accepted and recorded here and in ADR-0006:

- the slowest 10 % of built-in starts allowed by the p90 target;
- cold starts: a fallback to a fresh engine, the first start after launch, a device change or wake before the rebuild
  finished, and a start right after a cancel;
- every Bluetooth start, chosen or System Default: the headset's profile switch alone takes seconds.

## What this replaces in the issue #5 plan

`docs/plans/2026-12-01-floating-window-liquid-glass.md` stays the record of issue #5; these of its rows and rulings no
longer hold:

- State: Starting (Processing layout with "Starting microphone…" or "Switching to <name>…" and a Cancel button):
  connecting now draws the Ready look of the level row.
- State: Ready's **Start**: there is no Start; the window always records when it opens.
- Control: primary: before processing the primary action is **Done** only, disabled while connecting and under a notice.
- D8: Cancel start's keycaps: there is no Cancel start button; Esc, ⌘W, Close and the shortcut cancel a start.
- R4: Cancel during processing returns to Ready: it now starts a new recording.
- E15 and E16 "no action; Start below": they get **Retry**, which starts a new recording.
- The shortcut cancelling a start and returning to Ready: it cancels and closes the window.

## Measurements (A10)

Before: issue analysis, from the shortcut log line to "Recording ready" — built-in through System Default 998 ms median
and 1332 ms p90; built-in chosen explicitly 1613 ms; Bluetooth 2.2–4.8 s; 12.5 % of attempts hit the 1.8 s setup
timeout.

Task 7.0 before values (a build of the commit "log start times from the shortcut on one clock", new fields, old start
path) and the after values are measured by the owner on the running app. **Pending: not measured yet.**

| Group | n | median `hotkeyToRecordingMs` | p90 | max | median `hotkeyToFirstBufferMs` |
|---|---|---|---|---|---|
| Built-in, System Default, before | pending | pending | pending | pending | pending |
| Built-in, System Default, after, `warm=true` | pending | pending | pending | pending | pending |
| Built-in, System Default, after, all | pending | pending | pending | pending | pending |
| Bluetooth chosen, before / after | pending | pending | pending | pending | pending |
| Bluetooth as System Default, before / after | pending | pending | pending | pending | pending |

Targets: at least 30 built-in System Default shortcut starts with `warm=true`, median ≤ 200 ms, p90 ≤ 300 ms,
first-buffer median ≤ 300 ms, no `outcome=timeout`, at least 90 % of all built-in System Default shortcut starts warm;
Bluetooth chosen (at least 5) and as System Default (at least 3): median not above its before value; chosen Bluetooth
starts show `reusedTrigger=true` in E1.

### Recipes

The test suite writes into the same log directory: its host logs `Recording ready` and `First audio buffer` with
`origin=hotkey`, so a recipe over all files mixes synthetic starts into every group. Every recipe therefore reads only
one measurement period: set `since` to the ISO time the period began (UTC, as in the log, for example
`2026-12-03T09:00:00Z`) and do not run the test suite during a measurement period. The recipes read line by line and skip a line that is not
valid JSON, so one torn line does not stop them.

The task 7.0 baseline build (the commit "log start times from the shortcut on one clock") logs `bluetooth=false` for a
headset used as System Default: it took the flag from the engine's resolved device, which for System Default is the
engine's private aggregate. Its before values for the Bluetooth-as-System-Default group therefore come from a period in
which the headset was the default input, filtered by that period and `selection=="default"` without the `bluetooth`
filter; the same period must not contain built-in starts.

Shortcut to Recording, built-in through System Default, engine built ahead:

```sh
jq -nR --arg since "<ISO time>" '[inputs | fromjson? | select(.timestamp >= $since and .message=="Recording ready" and .metadata.origin=="hotkey" and .metadata.selection=="default" and .metadata.bluetooth=="false" and .metadata.warm=="true") | .metadata.hotkeyToRecordingMs | tonumber] | sort | {n: length, median: .[length/2|floor], p90: .[length*0.9|floor], max: .[-1]}' ~/Library/Application\ Support/Verborra/Logs/*.jsonl
```

Shortcut to first buffer: the same recipe with `"First audio buffer"` and `hotkeyToFirstBufferMs`.

All starts of the group (the warm share and the unfiltered median and p90): the same recipe without the `warm` filter;
count `warm=="true"` against all.

Timeouts in the period (must be 0):

```sh
jq -nR --arg since "<ISO time>" '[inputs | fromjson? | select(.timestamp >= $since and .message=="Audio setup timings" and .metadata.outcome=="timeout")] | length' ~/Library/Application\ Support/Verborra/Logs/*.jsonl
```

Bluetooth: the first recipe with `.metadata.bluetooth=="true"`, `.metadata.selection=="chosen"` or `"default"`, and no
`warm` filter. The before values (task 7.0) use the same recipes without the `warm` filter.

## Manual checks (the owner, on the running app)

Each gets its result here when done; screenshots go into the PR.

- M1 Indicator, built-in microphone: after launch wait 60 s; open and close the window three times; wait 60 s. The
  orange dot and the Control Center microphone entry appear only while a recording runs. — pending
- M2 Indicator, Bluetooth headset as default input and output with music playing: same steps. No dot between
  recordings, the music stays in full quality while the window is closed, and the log has `Warm engine` with
  `outcome=skipped`, `reason=bluetooth`. Then the same steps with the built-in microphone as default input and the
  headset as output only, music playing: an engine is built ahead (`outcome=built`), no dot between recordings, the
  music stays in full quality and the headset does not switch profile. If the music drops quality or the profile
  switches, stop: no engine may be built ahead while the default output is Bluetooth either, and that needs a new
  ruling before merge. — pending
- M3 Stale engine: with the window closed, change the default input, change the sample rate of the input in Audio MIDI
  Setup, unplug and plug a USB microphone, sleep and wake, and start a call in another app. After each, the next start
  records; E1 shows `warm=true` or a `warmFallback` value; no format notice appears. — pending
- M4 Screenshots, light and dark, before and after: connecting (grey row, Done disabled), recording, a notice with
  Retry, Settings › General without the toggle. — pending
- M5 While a Bluetooth microphone connects: Esc, ⌘W, Close and the shortcut each close the window; the next shortcut
  opens it and records. — pending
- M6 Motion: appear, hide, the jelly of the pills and the chat morph are as in R1–R21 of the issue #5 plan; nothing
  blinks between connecting and recording. — pending
- M7 Idle memory with the engine built ahead stays under 50 MB (Activity Monitor), and the app does not appear under
  "Preventing Sleep". — pending

Hardware tests (on the owner's Mac, built-in microphone as the default input):

```sh
TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1 xcodebuild test -quiet -project Verborra.xcodeproj -scheme Verborra -destination platform=macOS -only-testing:VerborraTests/WarmEngineHardwareTests
```

`testWarmStartUsesTheBuiltAheadEngine` is the task 4.7 gate: the median of `installTap + prepare + start` over 20
warm starts must be at most 200 ms. If it is not, do not loosen the number: option C needs its own plan.
