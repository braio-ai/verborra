---
description: Code quality, testing, linting, build warnings and API error handling
always: true
---

# Code quality and testing

### Rule: code is testable and maintainable
The code MUST be testable and maintainable. Spec 008 adds: protocols preserve the ability to mock. Spec 009 adds: device logic must be testable without dependency on AVAudioEngine.
Why: docs/speckit_archive/constitution.md:149, docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:32, docs/speckit_archive/specs/009-audio-device-selector/research.md:92
Enforced: VerborraTests/AudioDeviceManagerTests.swift

### Rule: unit tests for business logic
Business logic MUST be covered by unit tests (XCTest / Swift Testing). Spec 003 adds: existing unit tests are adapted, and new logic is covered by tests. Spec 015 adds: new logic sits behind protocols and is unit-tested. Specs 007 and 008 add: logging logic and `SPSCRingBuffer` have unit tests.
Why: docs/speckit_archive/constitution.md:151-152, docs/speckit_archive/specs/003-multilanguage-support/plan.md:31, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:58, docs/speckit_archive/specs/007-diagnostic-logging/plan.md:38, docs/speckit_archive/specs/008-fix-async-concurrency/plan.md:32
Enforced: VerborraTests (XCTest target), incl. VerborraTests/Logging/ and VerborraTests/Services/SPSCRingBufferTests.swift

### Rule: network behind protocols
Network interaction MUST be abstracted through protocols to enable mocking.
Why: docs/speckit_archive/constitution.md:153-154
Enforced: VerborraTests/Services/TranscriptionServiceTests.swift

### Rule: UI tests recommended for critical scenarios
UI tests are NOT REQUIRED, but RECOMMENDED for critical user scenarios.
Why: docs/speckit_archive/constitution.md:155-156

### Rule: every PR passes SwiftLint
Every PR MUST pass linting (SwiftLint). Spec 013 adds: no new SwiftLint warnings; the existing style is preserved.
Why: docs/speckit_archive/constitution.md:157-158, docs/speckit_archive/specs/013-dictation-flow-rework/plan.md:39
Enforced: `swiftlint lint Verborra VerborraTests` with `.swiftlint.yml`, run locally (no CI)

### Rule: every PR builds without warnings
Every PR MUST build without warnings.
Why: docs/speckit_archive/constitution.md:158

### Rule: lint covers changed files
Linting MUST cover at least the files changed in the PR.
Why: docs/speckit_archive/constitution.md:158-159
Enforced: `swiftlint lint` with `.swiftlint.yml`, run manually

### Rule: SwiftLint is development-only
SwiftLint and similar tooling are development-only: they are installed on the developer machine or in CI (e.g. via Homebrew). Spec 015 adds: SwiftLint is installed via Homebrew and configured by a repo-root `.swiftlint.yml`.
Why: docs/speckit_archive/constitution.md:160-162, docs/speckit_archive/specs/015-reliability-shortcuts-models/plan.md:46

### Rule: SwiftLint is not shipped
SwiftLint and similar tooling MUST NOT be added as a dependency, build plugin, or bundled resource of the shipped application.
Why: docs/speckit_archive/constitution.md:162-163

### Rule: follow Swift API Design Guidelines
Code MUST follow the Swift API Design Guidelines.
Why: docs/speckit_archive/constitution.md:164

### Rule: graceful API errors with clear messages
API errors MUST be handled gracefully with clear messages for the user. Spec 005 adds: on an API call failure (network error, timeout, LLM provider error) the error message is shown in the content area.
Why: docs/speckit_archive/constitution.md:165-166, docs/speckit_archive/specs/005-recording-window-redesign/spec.md:320
Enforced: VerborraTests/ViewModels/RecordingStartTests.swift

### Rule: tests use XCTest or Swift Testing
Write tests with XCTest / Swift Testing in the existing `VerborraTests` target.
Why: docs/speckit_archive/specs/001-voice-input/plan.md:15, docs/speckit_archive/specs/002-app-settings-onboarding/plan.md:15, docs/speckit_archive/specs/013-dictation-flow-rework/plan.md:22
