# DevFest Buea 2026: Reverse Engineer Almost Anything

A deliberately flawed Flutter ticket app for a talk. All secrets are fake.
Only analyse apps you own or have permission to test.

| Branch | Step | Notes |
|---|---|---|
| `main` | Flutter starter baseline | this file |
| `stage-1-dotenv-asset` | Secrets in a bundled `.env` | `docs/stage-1.md` |
| `stage-2-dart-define` | dart-define and obfuscation | `docs/stage-2.md` |
| `stage-3-backend` | Secrets moved to a server | `docs/stage-3.md` |

Switch with `git checkout <branch>`. Compare steps with
`git diff stage-1-dotenv-asset stage-2-dart-define`.
