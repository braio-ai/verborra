# Verborra

![Verborra demo](media/verborra-demo.gif)

Voice text input for macOS. Press a global hotkey, speak, get clean Markdown-formatted text inserted into the focused app.

![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue) ![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange) ![License: MIT](https://img.shields.io/badge/License-MIT-green)

## What it does

1. You put the cursor in any text field — browser, terminal, IDE, chat, anywhere.
2. You press your configured global hotkey. A compact overlay appears above all windows and starts recording.
3. You speak. A live waveform shows the audio level.
4. You stop (Space or the Stop button). The audio is sent to OpenAI for speech-to-text, then formatted by an LLM using a configurable system prompt.
5. The result appears in the overlay as live, editable Markdown.
6. You press Enter (or Cmd+V) — the text is pasted into the original field via the clipboard + Cmd+V simulation.

The whole loop is designed to feel like Alfred / Raycast: instant, transient, never in your way. The app lives in the menu bar (no Dock icon).


## Features

- **Global hotkey** — configurable in Settings → Hotkeys: click the field and press the shortcut; held modifiers show up live. Shortcuts can include **Fn / 🌐︎** (e.g. `🌐︎ Space`). 🌐︎ shortcuts need Accessibility access; if you use one, set System Settings → Keyboard → "Press 🌐︎ key to" → **Do Nothing** so macOS doesn't also open the emoji picker or dictation.
- **Compact mode** — press `⌥ Space`, speak, press it again: a small glass pill records, then the formatted text is copied and pasted into the app you were typing in. Without Accessibility access it is only copied. The full window with the chat is on `⌥ ⇧ Space`.
- **OpenAI STT + LLM formatting** — speech-to-text with **GPT Transcribe** (`gpt-transcribe`), formatting with one of ten text models: GPT-5.2, GPT-5.4 Mini, GPT-5.4, GPT-5.5, GPT-5.6 Terra, GPT-5.6 Sol, GPT-6 Luna, GPT-6 Sol, GPT-6.1 Sol, GPT-6 Astra. Prices per 1M tokens are shown in Settings → LLM. Defaults: **GPT Transcribe** and **GPT-6 Luna**. If you had a model that OpenAI retired, Verborra switches you to the default automatically.
- **Named system prompts** — keep multiple prompts (one is the default), switch between them in the overlay's bottom bar; switching re-runs the formatting pass on the same audio. Each prompt has a per-prompt **"Answer questions in the first message?"** toggle: off (the default) makes the model format your dictation and stay silent on questions inside it; on lets the first voice message become a chat exchange that you can then continue in the result window.
- **WYSIWYG Markdown editor** in the overlay — real-time formatting while you edit.
- **Vocabularies** — teach the app proper spellings of names, products, jargon and their phonetic alt-spellings (so "git hub" gets recognized as "GitHub").
- **Personal preferences** — free-form context that's injected into every formatting prompt.
- **Multilingual** — choose your speech language and the response language independently; UI follows the system locale.
- **Audio device selection** — pick a specific input device or follow the system default; Bluetooth profile changes (HFP↔A2DP) are handled gracefully.
- **Permissions UX** — explicit, in-settings checks for Microphone and Accessibility, with one-click prompts when missing.
- **Diagnostic logging** — opt-in structured JSONL logs in `~/Library/Application Support/Verborra/Logs/` for debugging.
- **Floating-window keys** — **1** microphone, **2** output language, **3** prompt (the same order as the bottom bar; each menu starts with a title saying what it sets). They work before and during recording; **Esc** closes.
- **Switch microphones while recording** — pick another microphone with **1** or the menu: recording restarts on it (what you said before the switch is discarded). Closing the window during a switch turns the microphone off.
- **Prompt names** are up to 30 characters, so they fit in the bottom bar.
- **Auto-launch at login** — asked once at the end of onboarding (on by default). Settings shows the real state from macOS, including "needs approval" with a button to open Login Items.
- **Native** — pure SwiftUI + AppKit. No Electron, no web view.

## Requirements

- macOS 26 (Tahoe) or newer; on macOS 15–25 use Verborra 1.4.x from the Releases page
- An [OpenAI API key](https://platform.openai.com/api-keys) — stored in the macOS Keychain
- Microphone permission
- Accessibility permission (for `Cmd+V` simulation into the active app)

You are billed by OpenAI directly per request. Typical cost with the default models is a fraction of a cent per recording.

## Install

### From a release

Download the latest `Verborra.app.zip` from the [Releases](https://github.com/dbknv/verborra/releases) page, unzip, and move `Verborra.app` to `/Applications`. On first launch, right-click → Open (Gatekeeper). After that, Verborra updates itself: it checks GitHub Releases once a day with [Sparkle](https://sparkle-project.org) (turn this off in Settings › General).

### From source

Requires Xcode 26+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
git clone https://github.com/dbknv/verborra.git
cd verborra
xcodegen generate
open Verborra.xcodeproj
```

Build & Run in Xcode (`⌘R`). Or, for a release build:

```bash
xcodebuild -project Verborra.xcodeproj -scheme Verborra -configuration Release
```

Builds are signed with the `Apple Development` certificate of team G292C8CN3X, with Hardened Runtime. The bundle ID is `ai.braio.verborra`, and the signing identity stays the same across builds, so macOS keeps the Microphone and Accessibility permissions and the login item after an update. Check a build with:

```bash
codesign -dv --verbose=4 /Applications/Verborra.app   # expect Identifier=ai.braio.verborra, flags=0x10000(runtime), TeamIdentifier=G292C8CN3X
```

Without that certificate, build ad-hoc instead: add `CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=` to the `xcodebuild` command. An ad-hoc signature changes with every build, so macOS may ask for Accessibility again and launch at login may need re-approval in System Settings › General › Login Items (Settings shows this).

You can also build the executable target via SwiftPM (`swift build`), but the macOS app bundle and entitlements come from the Xcode project.

## First-run setup

1. Launch the app — it appears in the menu bar.
2. Open **Settings** from the menu bar item.
3. **LLM tab** → paste your OpenAI API key. The app sends a tiny validation request and tells you immediately whether the key works.
4. **Hotkeys tab** → record the shortcut for the full window (default `⌥ ⇧ Space`) and for compact mode (default `⌥ Space`, can be cleared).
5. **General tab** → grant Microphone and Accessibility permissions via the in-settings buttons.
6. **Prompts tab** → review the auto-created Default prompt or add your own.

That's it. Press your hotkey anywhere and start talking.

## Configuration

| Setting              | Where                | Notes                                                            |
| -------------------- | -------------------- | ---------------------------------------------------------------- |
| API key              | Keychain             | `kSecAttrAccessibleAfterFirstUnlock`, never written to disk      |
| Hotkey, audio device | `UserDefaults`       |                                                                  |
| Named prompts        | Application Support  | `~/Library/Application Support/Verborra/prompts.json`            |
| Vocabularies         | Application Support  | `~/Library/Application Support/Verborra/vocabularies.json`       |
| Logs (opt-in)        | Application Support  | `~/Library/Application Support/Verborra/Logs/*.jsonl`            |

The recording limit is configurable (1 / 5 / 10 / 20 minutes; capped at 25 MB per recording).

## Privacy

- Audio leaves your machine only to be sent to OpenAI's API for transcription and formatting.
- Recordings are **not stored** — once the overlay closes, the audio is gone.
- The API key sits in the system Keychain.
- Besides OpenAI, the app contacts github.com: the update check sends one HTTPS request a day for the release feed, with no system profile. Turn it off in Settings › General.
- Anonymous usage statistics go to PostHog (EU region) and are on by default; on a new Mac nothing is sent until you finish the first setup with the box ticked. They hold which features you use, how long dictation takes, the models and languages you pick, the app and macOS version and a random install ID, never your speech or text, prompts, clipboard, API key, file paths or device names. Turn them off in Settings › Advanced, which also deletes the install ID and anything unsent. The full list is in [docs/usage-statistics.md](docs/usage-statistics.md).
- Anonymous crash and error reports go to Sentry (EU region) only if you turn them on: you are asked once, and the switch is in Settings › Advanced. A report holds the app and macOS version, the Mac model, what failed and how long it took, and a random install ID. It never holds your speech or text, prompts, vocabulary, clipboard, API key, device names or your name, and Sentry does not store your IP address. Turning reports off deletes the install ID and any unsent report.

## Tech stack

- **Swift 5.9+**, **SwiftUI**, **AppKit** (`NSPanel` for the overlay)
- **AVFoundation** (`AVAudioEngine`, `AVCaptureDevice`) for capture
- **CoreAudio** for device-change listeners and Bluetooth profile detection
- **Security** (Keychain) for secrets
- **ServiceManagement** (`SMAppService`) for login-item registration
- **Accessibility API** (`AXIsProcessTrusted`) for permission checks
- **os.Logger** (Unified Logging) for runtime logs

### Dependencies

- [swift-markdown](https://github.com/swiftlang/swift-markdown) — Markdown parsing for the WYSIWYG editor
- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) — global hotkey registration
- [swift-atomics](https://github.com/apple/swift-atomics) — lock-free SPSC ring buffer for audio
- [Sparkle](https://github.com/sparkle-project/Sparkle) — auto-update from GitHub Releases

## Project layout

```
Verborra/
├── Verborra/                # App sources (Models, Views, ViewModels, Services)
├── VerborraTests/           # Unit tests
├── Verborra.xcodeproj/      # Generated by XcodeGen
├── project.yml              # XcodeGen spec
└── docs/                    # Project rules, decisions, usage statistics list
```

## Development

Agents and people follow the same rules: start with [AGENTS.md](AGENTS.md). How we build is in [docs/rules/](docs/rules/), hard-to-reverse decisions are in [docs/adr/](docs/adr/).

## Context7

Agents in this project read library documentation through the Context7 MCP server.
The repository holds neither the server nor a key: each person connects it once, for all their projects.

1. Add the server:

   ```sh
   claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp/oauth
   ```

2. In Claude Code run `/mcp`, select `context7`, then **Authenticate**, and sign in to Context7 in the browser.
3. Check: `claude mcp get context7` shows `Status: ✔ Connected`.

On a machine without a browser, use a key from <https://context7.com/dashboard> instead:
`claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp --header "Authorization: Bearer YOUR_API_KEY"`.
Never put the key in this repository.

## Contributing

Issues and pull requests are welcome. Please:

- Read [AGENTS.md](AGENTS.md) and the rules in [docs/rules/](docs/rules/) first.
- Run `xcodebuild test -project Verborra.xcodeproj -scheme Verborra` before opening a PR.
- Keep changes focused — one feature or fix per PR.
- For larger changes, open an issue first to discuss approach.

## License

[MIT](LICENSE)
