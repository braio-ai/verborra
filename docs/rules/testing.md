---
description: Which tests to run while building a change, before a pull request, and in CI
paths: ["Verborra/**", "VerborraTests/**", "project.yml", ".github/workflows/**"]
---

# Testing
- While building, run only the tests of what you change: `-only-testing:VerborraTests/<Class>` per affected class. The full suite is slow feedback.
- Find affected tests by the mirrored path (`Verborra/Services/X` → `VerborraTests/Services/XTests`) and by `grep -rl <Type> VerborraTests`: callers break too.
- Run the full suite locally when you change `project.yml`, a dependency, `Localizable.xcstrings` or a shared model: path-based selection misses those.
- Add or change the tests of a feature in the same change as the feature: coverage never lags behind the code.
- Delete a test in the change that removes the behaviour it covers: dead tests slow the suite and mislead.
- Never delete, skip or weaken a test to make a check pass: the check exists to catch that change.
- Let CI run the full suite on every pull request, without the hardware tests: the `test` job in `.github/workflows/ci.yml`.
- Before a pull request that touches audio capture or devices, run `WarmEngineHardwareTests` locally with `TEST_RUNNER_VERBORRA_AUDIO_HARDWARE=1`: CI has no microphone.
- Say in the pull request's Verification whether you ran the hardware tests, or why they were not needed: review checks it.
- Mark a test that needs a microphone or other hardware with `XCTSkip` and add it to the CI `-skip-testing` list: it cannot pass on a runner.
