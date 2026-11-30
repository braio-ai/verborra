---
status: accepted
date: 2026-11-30
decision-makers: [project owner]
areas: [platform/stack]
supersedes:
superseded-by:
---

# ADR-0003: Minimum macOS 26

## Context
Issues #5 and #6 need macOS 26 APIs: `.glassEffect`, `GlassEffectContainer`, `.glassEffectID` and `NSGlassEffectView`.
The rule `platform/stack` required macOS 15 (Sequoia) as the minimum, with a deployment target of 15.0 (#7).

## Options considered
1. Keep macOS 15 and guard the new UI with `#available` — older Macs keep getting updates / two UI paths to build and test.
2. Raise the minimum to macOS 26 — one UI path / Macs on macOS 15–25 stop at Verborra 1.4.x.

## Decision
The minimum supported version is macOS 26.0 (Tahoe); `project.yml` sets the deployment target to 26.0.

## Consequences
- Good: new UI uses macOS 26 APIs directly, with one code path to build and test.
- Bad: Macs on macOS 15–25 stay on Verborra 1.4.x; building needs Xcode 26+ (macOS 26 SDK).
- Binding: the first release with this target is not a 1.4.x, and the appcast of #3 sets
  `sparkle:minimumSystemVersion` to 26.0.

## Confirmation
`project.yml` (`options.deploymentTarget.macOS` and `MACOSX_DEPLOYMENT_TARGET`) and `LSMinimumSystemVersion` in the
built app's `Info.plist`.
