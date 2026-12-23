# Changelog

This file lists what changed in each version of Verborra, newest first, so you know what is new after an update.

The format is based on [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [2.1.1] - 2026-12-23

Fixes for crashes, AirPods sound quality and lost recordings, and clearer messages about your OpenAI account.

### Fixed

- Verborra no longer quits by itself after it has been running for a while.
- AirPods return to their normal sound quality after a recording ends, however it ends.
- A recording that stops by itself, at the time limit or after a long silence, is no longer lost.
- When your OpenAI account is out of credit or has reached its spend limit, Verborra says so at once instead of trying again and showing "Server error: 429".
- After you switch microphones, for example when you take off a Bluetooth headset, the next dictation starts as fast as usual.
- When OpenAI does not work in your region, Verborra says so in plain words instead of showing the raw server response.

## [2.1.0] - 2026-12-02

A compact dictation mode, a Recording window settings tab, a calmer processing label, and optional crash reports and anonymous usage statistics.

**Verborra now shares anonymous usage statistics, such as which features and models are used.** They never include your speech, text, prompts or API key. To turn them off, open **Settings › Advanced** and switch off **Share anonymous usage statistics**.

**⌥ Space now opens the new compact mode, and the full window with the chat moves to ⌥ ⇧ Space. If you set your own shortcut earlier, it stays. You can change both in Settings › Hotkeys.**

### Added

- Compact mode: press ⌥ Space, speak, and press it again. A small glass pill records, then your text is copied and pasted into the app you were typing in. Without Accessibility access it is only copied.
- **Settings › Hotkeys › Compact mode shortcut** changes the compact mode shortcut, or turns it off with **Clear**.
- **Settings › Recording window › Language menu** chooses which languages the recording window's language menu and the 2 key offer, in the full window and in compact mode. Click a language to turn it on or off. The language in use always stays in the list.
- **Settings › Recording window › Microphone menu** chooses which microphones the recording window's microphone menu and the 1 key offer. **System default** is always there, and a microphone you hide stays hidden when you plug it in again.
- Anonymous usage statistics help us see which features people use and where dictation fails. The last step of the first setup has a **Share anonymous usage statistics** checkbox, and you can switch them off at any time in **Settings › Advanced**.
- You can send anonymous crash and error reports so we can fix problems faster. They are off until you turn them on in **Settings › Advanced › Send crash and error reports**, and they never include your speech, text, prompts or API key.

### Changed

- **Glass transparency** and **Reduce motion** moved from **Settings › General** to the new **Settings › Recording window** tab.
- While your recording is processed, the recording window and compact mode show a softly shimmering **Transcribing…** or **Rewriting…** instead of a sliding bar. With the system's Reduce Motion on, the label stays still.
- When **Paste** is off because Verborra has no Accessibility access, its tooltip has a **Settings** button that opens **Settings › General**, where you can grant access. Your chat stays open.

## [2.0.0] - 2026-12-02

A new glass recording window, and a microphone that starts the moment you press the shortcut.

### Added

- **Cancel** while your recording is being processed stops it and starts a new recording right away.
- **Settings › General › Glass transparency** sets how see-through the recording window is.
- **Settings › General › Reduce motion** opens and closes the recording window with a short fade instead of the bounce.
- Problems in the chat, such as pasting without Accessibility access, now show in the window with a button to fix them.

### Changed

- Recording starts the moment the window opens, and the microphone starts much faster: you can speak right after the shortcut.
- The sound wave stays grey while a microphone connects and turns live when recording begins.
- The sound wave in the recording window is taller and moves more with a quiet voice.
- The recording timer is a softer grey-black instead of full black.
- The recording window has a new look: a see-through glass panel that pops open, changes values with a soft bounce and grows upward into the chat.
- Buttons in the recording window no longer carry shortcut badges. Point at a button to see its shortcut.
- The microphone, language and prompt menus in the recording window are glass menus that match the window. Choose with the pointer, or with the arrow keys and Return.
- Errors in the recording window show a short title, a hint and one button to fix them.
- **Stop** is now called **Done**, and **Exit** is now **Close**.
- The menu bar icon is now Verborra's own sound wave. A small dot on it means an update is waiting.
- **Settings › About** and the welcome screen show the Verborra app icon.
- New installs give you text and recognize speech in English by default. If you already use Verborra, your languages stay as they were.
- The macOS microphone access prompt is in English, or in Russian on a Russian system.

### Removed

- **Start** in the recording window, and the setting that made the window wait for it. The window always records when it opens.

## [1.6.0] - 2026-12-01

### Added

- After an update, Verborra shows you what changed in a **What's New** window, once. You can open the notes again at any time with **What's New…** in the menu bar.

## [1.5.0] - 2026-12-01

**After you install this version, macOS asks you once more to allow Microphone and Accessibility access. It may also ask once for your login password to read your saved API key: choose Always Allow.**

### Added

- Automatic updates: Verborra checks GitHub for a new version once a day and installs a signed update on its own.
- Use **Check for Updates…** in the menu bar to check now, or turn the daily check off in **Settings › General**.
- If you cannot change the folder Verborra is in, it reminds you about an update once a week instead of asking for a password.

### Changed

- Verborra now needs macOS 26 (Tahoe) or newer. Macs on macOS 15 to 25 stay on Verborra 1.4.x.
- Your settings and API key carry over to this version on the first launch. Later updates keep your permissions and your launch at login setting.

## [1.4.1] - 2026-10-15

### Fixed

- Recording no longer fails every time when you choose a microphone whose sample rate differs from the system default input, for example "Couldn't start MacBook Pro Microphone (format 44100 Hz ≠ 48000 Hz)". Verborra now uses the microphone's own rate.

## [1.4.0] - 2026-10-15

Reliability fixes, a new shortcut recorder with Fn support, a reworked floating window and an updated list of OpenAI models.

### Added

- New text models: GPT-5.6 Terra, GPT-5.6 Sol, GPT-6 Luna, GPT-6 Sol, GPT-6.1 Sol and GPT-6 Astra. You see their prices in **Settings › LLM**, and the list scrolls.
- GPT Transcribe is the new speech-to-text model.
- You can use the Fn (Globe) key in your shortcut, for example Fn Space. This needs Accessibility access.
- A new shortcut recorder shows the modifier keys as you hold them and saves on the first key.
- When a shortcut cannot be used, the recorder tells you why: macOS, another app or the Verborra window already uses it.
- At the end of onboarding, Verborra asks you once whether to launch at login.
- When macOS needs your approval for launch at login, Settings says so and shows an **Open Login Items** button.
- You see a clear message when your OpenAI account cannot use the selected model.
- Each menu in the bottom bar starts with a title: **Input device**, **Output language** and **Using prompt**.
- Prompt names have a 30-character counter in Settings. Longer names you already have stay, but you must shorten them before you save.

### Changed

- GPT Transcribe and GPT-6 Luna are the new default models. If you used a model that was removed, or never changed the old default, Verborra switches you to the new default.
- In the floating window, the prompt menu moved to the bottom bar. Keys **1**, **2** and **3** open the microphone, output language and prompt menus, before and during recording.
- The prompt button is as wide as its name and never crowds the Start, Stop and Exit buttons.
- While the microphone starts, you see "Starting microphone…". You can cancel with your shortcut, Esc or the **Cancel** button.
- If the microphone cannot start, you get a **Retry** button within 5 seconds instead of a frozen app.
- Verborra no longer switches to the system default microphone without telling you when your selected one fails.

### Removed

- Models that OpenAI retired: GPT-4o Mini, GPT-4.1 Mini, GPT-5 Nano, GPT-5 Mini, GPT-5.1, GPT-5.4 Nano, GPT-4o Mini Transcribe, GPT-4o Transcribe and Whisper-1.
- GPT-5.4 Pro and GPT-5.5 Pro, because they need an OpenAI service that Verborra does not use.

### Fixed

- The launch at login switch in Settings now shows the real macOS state, for example after you install a new build.
- The app no longer freezes when recording starts, for example after a microphone sample rate change or with an unplugged USB microphone.
- The floating window keys (1, 2, 3, Esc) no longer react while you type in Settings.
- When OpenAI rejected a request, for example because of a model setting it does not support, you no longer wait for three retries before you see the error.
- A fresh install now marks a default prompt.
- Switching microphones during a recording now works for every microphone, not only System Default. You see "Switching to …" while it happens.
- Closing the window during a microphone switch no longer turns the microphone on afterwards.

## [1.3.0] - 2026-05-29

A refreshed model list, an "Answer questions" switch that works on the built-in prompt, and visible OpenAI error messages.

### Added

- Six new text models: GPT-5.5, GPT-5.5 Pro, GPT-5.4, GPT-5.4 Pro, GPT-5.4 Mini and GPT-5.4 Nano. You see the price per 1M tokens in **Settings › LLM**.
- The diagnostic log now records the OpenAI error message of every failed request, so you can see why a model refused.

### Changed

- GPT-5.1 is the new default text model, instead of GPT-4.1 Nano. If you chose a model yourself, you keep it.
- The built-in prompt is now called **Speech To Text** in every language. Your existing install picks up the new name on the first launch, and you lose no data.
- **Answer questions in the first message?** now works on every prompt, including the built-in one. Before, it was turned off in Settings and reset on every launch.
- When you switch the language in the middle of a chat, the next replies now use it. Before, only your next dictation did.

### Removed

- GPT-4.1 Nano, which OpenAI retired.
- GPT-5.3, which never existed at OpenAI.
- If you used one of them, Verborra switches you to the new default on the next launch.

### Fixed

- GPT-5 Nano and GPT-5 Mini now work. Before, every request to them failed.
- With **Answer questions in the first message?** on, the model now gives a real answer instead of repeating what you said. With it off, Verborra formats your dictation as before.

## [1.2.0] - 2026-05-28

A reworked dictation flow: you choose per prompt whether the model may answer your first voice message, the default prompt is simpler, and continuing in the chat works like a real chat.

### Added

- Every prompt you can edit has an **Answer questions in the first message?** switch in **Settings › System Prompts**, with a **?** that explains it. When it is off, the model only formats your dictation and never answers, even if you ask a question. When it is on, your first voice message can start a conversation that you continue in the chat window.
- Small models now follow the "only format, do not answer" mode reliably, in all 10 supported languages.
- While a reply is still arriving, **Send** and the record button are turned off, so you cannot send two requests at once.

### Changed

- Every prompt now only formats by default: the new switch starts off. Before, the model could answer any question in your first voice message. Turn the switch on for a prompt to get that back.
- After the first formatted reply, your next messages in the chat are answered as a conversation, not formatted as new dictation. Verborra sends the whole chat every time.
- The built-in **Simple Voice To Text** prompt is simpler: "Fix spelling errors and add punctuation. Return only the corrected text." It no longer splits text into paragraphs. You cannot edit or delete it; create your own prompt if you need a different one.
- On the first launch, Verborra replaces the text of the built-in **Simple Voice To Text** prompt with the new one, so changes you made to it are lost. Your own prompts keep their text, and their new switch starts off.
- When a chat gets too long for the model, Verborra drops the oldest messages in pairs, never messages in the middle. The prompt and your latest message always stay.

### Fixed

- Follow-up messages could lose the earlier chat, so the model answered from scratch. Every follow-up now includes the whole chat.
- When you edit a message in the chat window, the edited text is now what the model gets. Before, the old text was sent.

## [1.0.0] - 2026-05-22

The first public release: press a shortcut, speak, and Verborra writes down what you said, formats it with OpenAI and pastes it into your app.

### Added

- A global shortcut opens a floating window that records you and shows the transcription live.
- Recording can start as soon as the window opens; you can change this. Press Space or **Stop** to finish.
- OpenAI turns your speech into text and then formats it, in one step.
- The floating window has an editor that shows formatting as you type.
- Verborra pastes the result into the app you were using.
- Press the shortcut again while the window is open to close it without pasting.
- You choose a recording limit of 1, 5, 10 or 20 minutes. You get a warning 30 seconds before the end, and recording stops on its own. One recording can be up to 25 MB.
- When a request fails, a **Retry** button keeps your recording, so you do not need to speak again.
- Named prompts with Markdown support, one of them marked as the default. A **Default** prompt is created on the first launch.
- You can switch the prompt inside the floating window; Verborra formats the same recording again.
- **Vocabularies**: your own list of correct spellings and how they may sound, so names and special terms come out right.
- **Personal preferences**: your own context that Verborra adds to every formatting request.
- You choose the speech-to-text model (GPT-4o Mini Transcribe by default, GPT-4o Transcribe or Whisper-1) and the text model (GPT-4.1 Nano by default, GPT-4o Mini, GPT-4.1 Mini or GPT-5 Nano), with a price and quality guide in Settings.
- You set the speech language and the response language separately, in the General tab.
- The interface follows your system language and is available in English and Russian.
- You can pick the microphone from a list, or use **System default**, which follows your Mac's default input as it changes.
- Bluetooth headsets keep recording when they switch profiles or sample rates.
- Settings has tabs: General, Hotkeys, LLM, Prompts, Vocabularies, Advanced and About.
- Your API key is stored in the macOS Keychain and checked with OpenAI when you save it.
- Verborra can launch at login. It is on by default, and you can turn it off.
- Settings checks Microphone and Accessibility access and asks for it with one click when it is missing.
- You can turn on a diagnostic log, choose its level, and it keeps its files small on its own. It hides your API key and other secrets.
- Verborra lives in the menu bar, without a Dock icon, and comes to the front only when it needs you.
- Your audio is never saved to disk. There is no telemetry: Verborra talks only to OpenAI, with your own API key.

[Unreleased]: https://github.com/braio-ai/verborra/compare/v1.6.0...HEAD
[1.6.0]: https://github.com/braio-ai/verborra/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/braio-ai/verborra/compare/v1.4.1...v1.5.0
[1.4.1]: https://github.com/braio-ai/verborra/compare/v1.4.0...v1.4.1
[1.4.0]: https://github.com/braio-ai/verborra/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/braio-ai/verborra/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/braio-ai/verborra/compare/v1.0.0...v1.2.0
[1.0.0]: https://github.com/braio-ai/verborra/releases/tag/v1.0.0
