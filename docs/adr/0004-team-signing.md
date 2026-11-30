---
status: accepted
date: 2026-11-30
decision-makers: [project owner]
areas: [security/app-hardening, platform/login-item, platform/storage]
supersedes: ADR-0002
superseded-by:
---

# ADR-0004: Team signing with Apple Development and the bundle ID ai.braio.verborra

## Context
Issue #16. Every ad-hoc build has a new code identity (a `cdhash` in the designated requirement), so after each
update macOS forgets the Microphone and Accessibility grants and the login item needs re-approval (ADR-0002).
The owner now has team G292C8CN3X, a free Personal Team with an `Apple Development` certificate valid to
2027-03-07. The bundle ID changes in the same release from `com.apeek.Verborra` to `ai.braio.verborra`, so the
grants are lost one last time either way.

## Options considered
1. Keep ad-hoc signing — no certificate needed / permissions and the login item are lost on every update.
2. Team signing with `Apple Development` (G292C8CN3X) — a stable identity with the free team / the certificate
   must be renewed, and Gatekeeper still asks on the first launch of a downloaded build.
3. Developer ID with notarization — no Gatekeeper warning / needs the paid Apple Developer Program (out of scope).

## Decision
Both targets sign with `CODE_SIGN_STYLE: Manual`, `CODE_SIGN_IDENTITY: "Apple Development"` and
`DEVELOPMENT_TEAM: G292C8CN3X`; Hardened Runtime and the entitlements stay as they are, and the app target sets
`CODE_SIGN_INJECT_BASE_ENTITLEMENTS: NO` for Release so it carries no `get-task-allow`. This ships together with
the bundle ID `ai.braio.verborra`; settings and the API key carry over once from `com.apeek.Verborra`.

## Consequences
- Good: the designated requirement is the bundle ID plus the certificate, with no `cdhash`, so TCC grants, the
  Keychain item and the login item survive later updates.
- Bad: a contributor without the certificate must build ad-hoc with `CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=` on the
  `xcodebuild` command line.
- Bad: the certificate expires on 2027-03-07 and must be renewed; a new certificate changes the designated
  requirement once.
- Bad: Gatekeeper still asks on the first launch of a downloaded build (no notarization).
- Binding: on this one update the user grants Microphone and Accessibility again, and macOS may ask once for the
  login password to read the old Keychain item (rule `platform/storage` › legacy bundle ID migration).

## Confirmation
`codesign -dv --verbose=4` of a build shows `TeamIdentifier=G292C8CN3X` and `runtime`; `codesign -d -r-` has no
`cdhash`; review of the signing settings in `project.yml` (rule `security/app-hardening` › team signing).
