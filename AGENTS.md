# Agent entry point

Before changing anything in this repository, read:

1. [PROJECT_DOCUMENT.md](PROJECT_DOCUMENT.md) — current stage, tools, work log,
   decision records, verification results, known traps and next steps.
2. [PROJECT_GUIDE.md](PROJECT_GUIDE.md) — canonical vocabulary, flows, money rules,
   fixtures and non-negotiable contracts.
3. The relevant app README and the highest-value files listed in the project document.

After every change or turn, update `PROJECT_DOCUMENT.md` following its update protocol.
If a flow, status, rule or fixture changed, update `PROJECT_GUIDE.md` and the affected
README as well.

Verify with `flutter analyze --no-pub` and `flutter test --no-pub` in every affected
Flutter app. Do not run destructive Git commands: this checkout contains a staged
`CustomerApp` → `ZemenApp` rename and untracked `ZemenPro/` plus the living docs. Do not
rebuild APKs or claim emulator/device verification unless the owner asks for it.
