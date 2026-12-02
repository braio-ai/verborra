# Usage statistics

Verborra sends anonymous usage statistics so we can see how often the app is used, on which app and macOS versions,
which models, prompts and languages people choose, and where dictation fails. They never include what you said or
typed.

## Turning them off

Usage statistics are on by default. To turn them off, open **Settings › Advanced** and switch off
**Share anonymous usage statistics**. On a new Mac nothing is sent until you finish the first setup: its last step has
the same checkbox, and if you untick it nothing is ever sent.

Turning them off deletes the random install ID and any statistics not yet sent. If you turn them on again later, the
app makes a new install ID, so your old and new statistics cannot be linked.

## What is sent

Only these events, with only these properties. Every value is a fixed name, a yes/no answer or a rough range, never
free text.

| Event | Properties | When |
|---|---|---|
| `app_launched` | `onboarding_completed`, `launch_at_login`, `ui_language` | The app starts. |
| `update_installed` | `from_version` | The first launch after an update, with the version you had before. |
| `onboarding_step_viewed` | `step` (`welcome`, `permissions`, `microphoneTest`, `completion`) | A setup step is shown again (for example after **Reset onboarding**). A new install sends nothing before setup ends, so its steps are never sent. |
| `onboarding_completed` | `api_key_saved`, `microphone_granted`, `accessibility_granted`, `launch_at_login`, `error_reports` | You finish the first setup; each property is only yes or no. |
| `dictation_started` | `mode` (`compact`, `full`), `origin` (`hotkey`, `retry`, `restart`) | A dictation starts. |
| `dictation_completed` | `mode`, `stt_model`, `llm_model`, `prompt`, `voice_language`, `text_language`, `duration_bucket`, `processing_bucket` | Your text is ready. `prompt` is the name of a built-in prompt, or `custom` for one you wrote. The durations are ranges such as `5-15s`. |
| `dictation_cancelled` | `mode`, `stage` (`starting`, `recording`, `transcribing`, `formatting`) | You cancel a dictation or close the window before it is done. |
| `error_shown` | `mode`, `stage`, `error` | The window shows an error; `error` is a fixed code such as `transcriptionFailed`. |
| `result_delivered` | `mode`, `action` (`paste`, `copy`), `format` (`plain`, `markdown`), `outcome` (`pasted`, `copied`) | The text is pasted or copied. |
| `feature_used` | `feature` (`chat_message`, `whats_new`, `prompt_changed`, `language_changed`, `microphone_changed`) | You send a chat message, open What's New, or change the prompt, a language or the microphone. |
| `setting_changed` | `setting` | You change a setting. Only the setting's name is sent, such as `log_level`, never its new value. |

Every event also carries: the random install ID, a random ID for the current app session, the app version and build,
the macOS version, the system language, the processor type (`arch`: Apple silicon or Intel), whether the build is a
release or a prerelease (`environment`), and the name and version of the statistics library.

## What is never sent

Your speech, transcripts and rewritten text, chat messages, the names and text of your prompts, Personal Preferences,
vocabulary, the clipboard or selected text, API keys, file paths, the names of your Mac and your microphones, the app
you dictate into, your user name, your time zone and your screen size. No profile of you is built, and the statistics
are not linked to any account.

## Where they go

To PostHog Cloud in the EU region (`eu.i.posthog.com`), over HTTPS. Your IP address is not used to guess your
location, and the project is set to discard it. When the statistics start, the app also asks PostHog once for the
project's settings; that request carries only the project key, no ID of you.
