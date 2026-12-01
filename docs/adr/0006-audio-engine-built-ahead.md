---
status: accepted
date: 2026-12-02
decision-makers: [project owner]
areas: [audio/capture]
supersedes:
superseded-by:
---

# ADR-0006: Build the next audio engine ahead for a non-Bluetooth input

## Context
Issue #28. The hotkey-to-recording limit is 300 ms (`limits.md`, a maximum), but the log analysis in the issue
measured, from the shortcut to "Recording ready": built-in microphone through System Default 998 ms median and
1332 ms p90, the built-in microphone chosen explicitly 1613 ms, Bluetooth 2.2–4.8 s, and 12.5 % of the attempts hit
the 1.8 s setup timeout. The largest cause is creating an `AVAudioEngine` for every recording (about 600 ms on the
built-in microphone, about 2 s on Bluetooth), which the rule "new AVAudioEngine for every recording" required.
That rule exists because a long-lived engine can cache a stale device or format (a 44.1 kHz node against 48 kHz
hardware after a device change). The owner requires that the microphone stays closed between recordings: the macOS
orange indicator is off while the window is closed and no recording runs.

## Options considered
1. A + D (start capture before the window, report Recording when the engine has started) with the rule unchanged —
   no rule change / about 0.8 s median remains on the built-in microphone, the limit is not met and the setup
   timeouts stay.
2. B: build the next engine ahead and keep it stopped, with four checks at every start and a fresh engine in the same
   attempt when one fails — removes the creation step from the hot path / the engine can be minutes or hours old
   when it records, so every start must check it, and it must never open the input.
3. C: replace `AVAudioEngine` with AUHAL or AudioQueue — the lowest latency / a rewrite of the capture path.
4. I: keep the microphone running between recordings — instant / lights the orange indicator; rejected by the owner.

## Decision
B, together with A and D. For a non-Bluetooth input the host builds the next engine ahead (create, set the device,
read the formats, `prepare()`), keeps it stopped with no tap, and records on it only when it was built for the
requested device, the default input is unchanged, no configuration change was posted and its node rate equals the
hardware rate, both read at the start; otherwise, or when its tap or start fails, a fresh engine runs in the same
attempt. A Bluetooth input never gets an engine built ahead; a chosen Bluetooth microphone records on its trigger
engine when the rates match after the profile switch. The owner approved the amendment of `audio/capture` at gate A of
issue #28, including the matching change to the VBRTryCatch rule.

## Consequences
- Good: on a built-in or wired input the creation step (about 600 ms) leaves the hotkey path; the plan targets a median
  of at most 200 ms and a p90 of at most 300 ms from the shortcut to Recording.
- Good: a stale engine costs one slower start, not a failed one: every failed check or start falls back to a fresh
  engine inside the same attempt, and the failure is logged at ERROR (`warmEngineStartFailed`).
- Bad: the app holds one prepared, stopped engine while idle. A runtime guard reads this process's
  `kAudioProcessPropertyIsRunningInput` before and after each build; if the build turned the input on, the engine is
  thrown away and nothing is built ahead until relaunch (`warmEngineOpenedInput`).
- Bad (known deviation from `limits.md` hotkey-to-recording, which stays unchanged): some starts still exceed the
  300 ms maximum — the slowest 10 % allowed by the p90 target, cold starts (a fallback, the first start after launch,
  a device change or wake, or after a cancel before the rebuild finished) and every Bluetooth start, where the profile
  switch alone takes seconds. The plan file of issue #28 lists these cases.
- Bad: the rebuild runs on the host's serial queue; a build that hangs makes the next start time out once, and the host
  is then abandoned as before.

## Confirmation
`VerborraTests/Services/WarmEngineDecisionTests.swift` pins the four checks, the skip reasons and the input guard;
`VerborraTests/Services/AudioCaptureStartTests.swift` pins the rebuild after every teardown path and the ERROR logs;
`VerborraTests/Services/WarmEngineHardwareTests.swift` checks on hardware that a build leaves the input stopped and
that a warm start creates no engine. Manual checks M1–M3 of `docs/plans/2026-12-01-instant-microphone-start.md`
confirm the orange indicator and stale-engine cases on the owner's Mac.
