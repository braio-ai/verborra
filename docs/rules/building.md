---
description: Where the app is built and signed, and which builds may carry the team signature
paths: ["project.yml", "scripts/release*", ".github/workflows/**"]
---

# Building and signing
- Sign with team G292C8CN3X only on the owner's Mac, by `scripts/release <version>`: CI never holds the certificate or the Sparkle key.
- Never add the signing certificate, its password or the Sparkle EdDSA private key to GitHub secrets: a leaked key signs updates every installed app trusts (review).
- Build in CI ad-hoc with `CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=`: the runner has no certificate (the `test` job in `.github/workflows/ci.yml`).
- Never publish a build from CI or a contributor's Mac: an ad-hoc build makes macOS ask for every permission again (review).
- Revisit this file before moving signing to CI: it needs Developer ID, a secrets plan and a new owner decision.
