# DevFest Buea 2026: Reverse Engineer Almost Anything

> A deliberately flawed Flutter ticket app for a talk. All secrets are fake.
> Only analyse apps you own or have permission to test.

This branch is the untouched Flutter starter. Check out a stage branch to run the lab.

## Branches
| Branch | Step | Walkthrough |
|---|---|---|
| [`main`](https://github.com/yunweneric/reaa_explorer/tree/main) | Flutter starter and REA tool map | `README.md` |
| [`stage-1-dotenv-asset`](https://github.com/yunweneric/reaa_explorer/tree/stage-1-dotenv-asset) | Secrets in a bundled `.env` | `README.md`, `docs/stage-1.md` |
| [`stage-2-dart-define`](https://github.com/yunweneric/reaa_explorer/tree/stage-2-dart-define) | dart-define and obfuscation | `README.md`, `docs/stage-2.md` |
| [`stage-3-backend`](https://github.com/yunweneric/reaa_explorer/tree/stage-3-backend) | Secrets moved to a server | `README.md`, `docs/stage-3.md` |

## REA tools used in this lab
| REA tool | What we use it for | Stage 1 | Stage 2 | Stage 3 |
|---|---|:-:|:-:|:-:|
| `identify_flutter_build` | Confirm Flutter, Dart version, CPU types | yes | yes | yes |
| `inspect_android_package` | Manifest, permissions, components | yes | yes | yes |
| `inspect_apk_signature` | Signing scheme and signer | yes | yes | yes |
| `inspect_dart_aot` | Names left inside `libapp.so` | yes | yes | yes |
| `open_binary`, `inspect_artifact` | List every file in the APK | yes | | |
| `extract_artifact` | Pull the `.env` file out | yes | | |
| `audit_release_exposure` | Automated exposure check, and its limits | yes | | |
| `close_binary` | Release the opened APK | yes | | |

"yes" marks a tool we ran on that stage's APK.

## What REA did not show
- `inspect_dart_aot` returns package URIs and identifier-like names. In our runs it did not
  return the planted key or VIP code, so we search for those with `unzip` and `strings`.
- `audit_release_exposure` reported no exposure on the stage 1 APK, although the APK ships a
  `.env` file with a key. Its text and credential checks were `unknown`, not passed.

A clean tool result is not proof that an app is safe.

## Setup
- Flutter 3.38.10 (Dart 3.10.9), the version used to produce the results below.
- [REA](https://github.com/morluto/rea), connected to your AI assistant as an MCP server.
- JADX for REA's `inspect_android_package`.
- `unzip` and `strings` for the checks REA does not cover.

REA tools are called by your assistant. Ask in plain language, for example:
"Run `identify_flutter_build` on `/full/path/to/app-release.apk`."

Compare steps with `git diff stage-1-dotenv-asset stage-2-dart-define`.
