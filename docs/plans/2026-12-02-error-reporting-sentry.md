# Plan: opt-in crash and error reporting with Sentry (issue #30)

Started 2026-12-02. Decision: ADR-0007. Rules: `logging/error-reporting`, `security/privacy`, `platform/stack`,
`process/releases`.

## Why Sentry (dependency justification)

`platform/stack` asks for minimal dependencies, each justified. Today we learn about a crash only when a user sends
the JSONL log by hand, and Sparkle now ships every release to every user, so a bad release can crash on many Macs
before anyone reports it. Crash reporting needs a signal-safe crash handler, a report written at crash time and sent
on the next launch, main-thread hang detection with a stack trace, and server-side symbolication with dSYMs. Writing
that ourselves would take weeks and repeat audited code. The Sentry Cocoa SDK (`getsentry/sentry-cocoa`, MIT) does
all of it, has an EU data region, and lets the app filter every event before it is sent (`beforeSend`). It is pinned
to exactly 9.36.0 because `Package.resolved` is not committed. Only `ErrorReportingService` imports it.

## Prototype result

Task 1 linked the static product `Sentry` 9.36.0 and built a Release app (`arm64`, team signing):

- A hosted unit test can `import Sentry` and build an SDK `Event`, so `Sentry-Dynamic` is not needed.
- `codesign --verify --deep --strict` passes; the app keeps the Hardened Runtime flag; the entitlements are the same
  as before (audio input, app-scoped bookmarks, network client).
- Xcode embeds a 64 KB stub `Sentry.framework` (it carries the SDK's privacy manifest); it is signed with the team id
  and the runtime flag. The SDK code itself is linked statically into the app binary.
- Size of `Verborra.app` before the package: 18,560 KB (binary 14,044,608 bytes).
  With the package linked but not yet called: 18,624 KB (binary 14,045,184 bytes).
- With error reporting built in (task 7.4, Release, arm64): 22,824 KB (binary 18,337,904 bytes), so the SDK adds
  about 4.2 MB (+23 %). Signature, Hardened Runtime flag and entitlements unchanged.

## Owner setup (once)

The Sentry project exists (created 2026-12-02): organization `braio`, project `verborra-macos`, data region EU
(ingest `ingest.de.sentry.io`), platform macOS, error monitoring only. Steps, for a second project or a new owner:

1. Sign in at sentry.io and create an organization with data storage in the EU. The region cannot be changed later.
2. Create a project: platform Apple › macOS. Skip the setup wizard's code: it turns on `sendDefaultPii` and `debug`,
   which the app keeps off.
3. Organization › Security & Privacy: require two-factor sign-in; turn on "Require Data Scrubber", "Require Using
   Default Scrubbers" and "Prevent Storing of IP Addresses". The last one is required: the SDK asks the server to infer
   the IP address even with `sendDefaultPii` off. Sign the data processing addendum under Legal & Compliance.
4. Project › Security & Privacy: additional sensitive fields `deviceName`, `deviceID`, `uid`, `body`, `transcription`,
   `systemPrompt`, `userText`, `targetWord`; one advanced scrubbing rule that masks "Usernames in filepaths" in
   everything. These repeat on the server what the app already removes.
5. Spike protection on; Inbound Filters › legacy releases on; data retention as short as you can work with; hide the
   `debug` environment. Leave Performance, Profiling, Session Replay, Logs and User Feedback off.
6. Alerts: a new issue in environment `release`; an issue that changes from resolved to unresolved; an issue seen
   more than 20 times in an hour; the crash-free session rate of a release below 99 %.

Three values:

- DSN — Project Settings › Client Keys. It is `SENTRY_DSN` in `project.yml` (not a secret: it only allows sending
  events). To keep it out of the repository instead, leave the setting empty and run
  `SENTRY_DSN="<dsn>" scripts/release <version>`. If the DSN is abused: generate a new key, disable the old one, ship
  the new DSN in an update.
- Organization and project slug — the defaults of `SENTRY_ORG` and `SENTRY_PROJECT` in `scripts/release-symbols`.
- Auth token — Settings › Developer Settings › Organization Tokens (scope `org:ci`; it can upload debug files and
  cannot read issues). It is a secret: keep it only in 1Password (`op://Braio DevOps/Sentry - Verborra - AuthKey/credential`,
  account `my.1password.com`). `scripts/release-symbols` reads env `SENTRY_AUTH_TOKEN` first, then `op read`
  (Touch ID). An organization token carries its server, so no `SENTRY_URL` is needed for the EU region.

Install `sentry-cli` with `brew install getsentry/tools/sentry-cli`.

## Manual checks (issue #30 acceptance criteria)

Never run `scripts/release` as a test: it tags, pushes and publishes a public prerelease. Build the way it does:

```bash
xcodebuild -quiet -project Verborra.xcodeproj -scheme Verborra -configuration Release -derivedDataPath build \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO MARKETING_VERSION=<x.y.z>-sentry1 CURRENT_PROJECT_VERSION=<x.y.z> build
scripts/release-symbols build/Build/Products/Release/Verborra.app
```

Turn reports on or off without the UI: `defaults write ai.braio.verborra errorReportingEnabled -bool YES|NO`.
Run a self-test: `open build/Build/Products/Release/Verborra.app --args -errorReportingSelfTest error|crash|hang`
(it runs 3 s after launch and only while reporting is on; the crash report is sent on the next launch).

- [x] Reports off: launch the Release build once; `~/Library/Caches/ai.braio.verborra/ErrorReports` does not exist
      and `nettop -m tcp -p Verborra` shows no connection to `sentry.io`. (2026-12-02: no connection at all in the
      first 12 s, no cache folder.)
- [ ] Reports on, `error`: one issue `Error reporting self-test` with release `ai.braio.verborra@<x.y.z>-sentry1+<x.y.z>`,
      environment `prerelease` and tag `error_code` `selfTest`. (2026-12-02, 2.0.1-sentry1: sent, the SDK left no
      unsent envelope. Sent again from build `2.0.1-sentry2` (commit 41d2dfc, after tasks 10.1 and 10.4), whose
      events the owner reads: no unsent envelope; to confirm in Sentry.)
- [ ] Reports on, `crash`: a crash issue with a symbolicated stack (function names and lines from the dSYM); the JSONL
      log of that launch holds `Uncaught exception`. (2026-12-02: the log holds it, the crash report was written and
      sent on the next launch, the dSYM was uploaded. Same on `2.0.1-sentry2`, its own dSYM uploaded; symbolication
      to confirm in Sentry.)
- [ ] Reports on, `hang`: an app hang issue with the main-thread stack and the tag `stage`. (2026-12-02: the watchdog
      logged a 5.5 s stall and the SDK left no unsent envelope. On `2.0.1-sentry2` the watchdog logged a 5.2 s stall
      and no envelope stayed unsent; to confirm in Sentry.)
- [ ] The event JSON of each holds no IP address, user name, host or device name, time zone, home path or
      `contexts.app.device_app_hash`. Read the `2.0.1-sentry2` events; the `2.0.1-sentry1` ones still hold the hash.
- [ ] Each launch counts one session in Release Health. (2026-12-02, `2.0.1-sentry2`: launched in the background
      with `open -g` and reports already on, so no window or alert opened and the JSONL log of the launch has no
      `did become active` line; the SDK still wrote `ErrorReports/io.sentry/*/session.current`. Four launches, each
      with `session.current`: error, crash, the launch that sent the crash, hang; to confirm the count in Sentry.)
- [ ] The onboarding checkbox starts unticked, the one-time alert shows once for an existing user, and the Settings
      toggle turns sending on and off without a restart. (2026-12-02: the alert showed at the first launch with a DSN
      and, once answered, did not show again; turning reports off deleted the cache folder at the next launch.)

Then change ADR-0007 to `accepted`.
