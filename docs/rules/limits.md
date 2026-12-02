# Limits

Shared numbers that rule files link to. Change a number here, not in each rule.

| Name | Value | Used by |
|---|---|---|
| hotkey-to-recording | ≤ 300 ms from the hotkey press to ready to record (maximum) | `product/principles` |
| idle-memory | < 50 MB RAM when idle (nothing measures it yet) | `product/principles` |
| recording-start-deadline | ≤ 5 s: recording start succeeds or shows an error | `audio/capture` |
| audio-ring-buffer-capacity | 256 slots | `audio/realtime` |
| audio-drain-interval | 50 ms main-thread drain timer (the spec allowed 50–100 ms) | `audio/realtime` |
| drain-log-interval | every 50th drain cycle | `audio/realtime` |
| transcription-timeout | 60 s | `integrations/openai` |
| chat-timeout | 30 s (`FormattingService`); `StreamingFormattingService` uses 60 s | `integrations/openai` |
| max-recording-file | ≤ 25 MB audio file (maximum) | `integrations/openai` |
| log-rotation | 1 h (files also rotate at log-file-max-size, whichever comes first) | `logging/sinks` |
| log-retention | 24 h by default, configurable (code allows 1–168 h, `AppSettings.logRetentionHours`) | `logging/sinks` |
| log-file-max-size | 50 MB | `logging/implementation` |
| log-flush-interval | 5 s for INFO/DEBUG (ERROR flushes at once) | `logging/implementation` |
| logging-latency-budget | < 10 ms added by logging on the hotkey → recording path | `logging/implementation` |
| breadcrumb-depth | 20 most recent steps per flow | `logging/implementation` |
| debug-payload-max-chars | 500 characters of an API payload in DEBUG (`FormattingService` uses 200 for prompt and input) | `logging/implementation`, `logging/levels` |
| openai-error-body-log-cap | 2000 characters of an OpenAI error body | `logging/implementation` |
| streaming-error-body-log-cap | 4000 characters (streaming service) | `logging/implementation` |
| system-prompt-log-cap | 4000 characters of the system prompt in DEBUG | `logging/implementation` |
| bluetooth-log-throttle | 100 ms per device, each device independently | `logging/implementation` |
| main-thread-stall-threshold | 2 s of main-thread stall before a WARN | `logging/implementation` |
| report-events-per-fingerprint | 3 error events per fingerprint per launch; later ones become breadcrumbs | `logging/error-reporting` |
| report-free-text-cap | 160 characters of a free-text value in an error report | `logging/error-reporting` |
| prompt-name-max-length | 30 characters (`String.count`), when a prompt is created or edited in Settings | `prompts/prompt-names` |
| ui-language-switch | < 100 ms to switch the interface language | `ui/localization` |
| update-check-interval | 24 h between scheduled update checks (`SUScheduledCheckInterval` = 86400) | `platform/updates` |
| update-reminder-interval | 7 days between update reminders when the app cannot update itself (UserDefaults `updateReminderIntervalSeconds` overrides it) | `platform/updates` |
