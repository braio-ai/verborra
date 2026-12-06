# Verborra

![Verborra demo](media/verborra-demo.gif)

Voice text input for macOS. Press a global hotkey, speak, get clean Markdown-formatted text inserted into the focused app.

![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue) ![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange) ![License: MIT](https://img.shields.io/badge/License-MIT-green)

## Requirements

- macOS 26 (Tahoe) or newer; on macOS 15–25 use Verborra 1.4.x from the Releases page
- An [OpenAI API key](https://platform.openai.com/api-keys) — stored in the macOS Keychain
- Microphone permission
- Accessibility permission (for `Cmd+V` simulation into the active app)

You are billed by OpenAI directly per request. Typical cost with the default models is a fraction of a cent per recording.

## Install

Download the latest `Verborra.app.zip` from the [Releases](https://github.com/braio-ai/verborra/releases) page, unzip, and move `Verborra.app` to `/Applications`. On first launch, right-click → Open (Gatekeeper). After that, Verborra updates itself: it checks GitHub Releases once a day with [Sparkle](https://sparkle-project.org) (turn this off in Settings › General).

## Privacy

- Audio leaves your machine only to be sent to OpenAI's API for transcription and formatting.
- Recordings are **not stored** — once the overlay closes, the audio is gone.
- The API key sits in the system Keychain.
- Besides OpenAI, the app contacts github.com: the update check sends one HTTPS request a day for the release feed, with no system profile. Turn it off in Settings › General.
- Anonymous usage statistics go to PostHog (EU region) and are on by default; on a new Mac nothing is sent until you finish the first setup with the box ticked. They hold which features you use, how long dictation takes, the models and languages you pick, the app and macOS version and a random install ID, never your speech or text, prompts, clipboard, API key, file paths or device names. Turn them off in Settings › Advanced, which also deletes the install ID and anything unsent. The full list is in [docs/usage-statistics.md](docs/usage-statistics.md).
- Anonymous crash and error reports go to Sentry (EU region) only if you turn them on: you are asked once, and the switch is in Settings › Advanced. A report holds the app and macOS version, the Mac model, what failed and how long it took, and a random install ID. It never holds your speech or text, prompts, vocabulary, clipboard, API key, device names or your name, and Sentry does not store your IP address. Turning reports off deletes the install ID and any unsent report.

## Development

Start with [AGENTS.md](AGENTS.md): its commands build, lint and test the app. How to contribute is in [CONTRIBUTING.md](CONTRIBUTING.md).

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

## License

[MIT](LICENSE)
