# DevFest Buea 2026: Reverse Engineer Almost Anything

## Stage 2: dart-define and obfuscation

> A deliberately flawed Flutter ticket app for a talk. All secrets are fake.
> Only analyse apps you own or have permission to test.

The `.env` asset is gone. Values come from `env.json` (ignored by Git) through
`--dart-define-from-file`, and the build is obfuscated.

## How dart-define works
1. Flutter passes the values in `env.json` to the Dart compiler at build time.
2. `const String.fromEnvironment('NAME')` is replaced by the value. It must be `const`.
3. The release build compiles that value into `libapp.so`.

## Build the APK for analysis
    cp env.example.json env.json
    flutter build apk --release --dart-define-from-file=env.json \
      --obfuscate --split-debug-info=build/symbols

APK: `build/app/outputs/flutter-apk/app-release.apk`

## Run it

**VS Code:** pick a simulator or device in the status bar, open **Run and Debug**, choose
**Stage 2 (debug, dart-define)** and press F5. Configurations are in [`.vscode/launch.json`](.vscode/launch.json).
The `create env.json` task copies `env.example.json` if `env.json` is missing.

**Terminal:**

    test -f env.json || cp env.example.json env.json
    flutter run --dart-define-from-file=env.json

The release configurations need a physical device; the iOS simulator runs debug builds only.

## Drive it with Marionette
[Marionette](https://github.com/leancodepl/marionette_mcp) lets an agent or a shell command see and
operate the running app. The app already includes `marionette_flutter`, initialised in debug builds only.

    dart pub global activate marionette_cli   # or marionette_mcp for an MCP client
    export PATH="$PATH:$HOME/.pub-cache/bin"

Take the VM service address that `flutter run` prints and turn `http://…/` into `ws://…/ws`:

    marionette --uri ws://127.0.0.1:PORT/TOKEN=/ws get-interactive-elements
    marionette --uri <ws-uri> tap --type TextField
    marionette --uri <ws-uri> enter-text --focused --input DEVFEST-VIP-2026
    marionette --uri <ws-uri> tap --type FilledButton

Flow checked on an iPhone 11 simulator on 4 December 2026:

| Step | Result |
|---|---|
| Enter `WRONG`, tap **Unlock VIP** | `Invalid code` |
| Enter `DEVFEST-VIP-2026`, tap **Unlock VIP** | `VIP unlocked: speaker lounge access` |
| Tap **Buy ticket** | `Purchase failed` (the `.invalid` host does not exist) |

## Explore with REA
| # | REA tool | Question it answers | Result on this branch |
|---|---|---|---|
| 1 | `identify_flutter_build` | Is it Flutter? Which Dart? Which CPU types? | Flutter, Dart 3.10.9; arm64-v8a, armeabi-v7a, x86_64 |
| 2 | `inspect_android_package` | Package, SDKs, permissions, components | `com.example.reaa_explorer`, minSdk 24, targetSdk 36; `INTERNET`, `READ_CONTACTS` (unchanged); 574 classes, 66 resources |
| 3 | `inspect_apk_signature` | How is it signed? | v2 scheme, one signer (the debug key). The tool reads the signer; it does not verify the signature |
| 4 | `inspect_dart_aot` | What did obfuscation remove? (`abi: arm64-v8a`) | No match for `"reaa_explorer"` or `"Ticket"`: the file paths and class names seen in stage 1 are gone |

## The secrets are still there
REA's result above can look like a fix. It is not. Search the strings:

    unzip -p build/app/outputs/flutter-apk/app-release.apk lib/arm64-v8a/libapp.so \
      | strings | grep -E 'demo_fake|DEVFEST|/internal/|devfest-demo'

The payment key, VIP code and admin URL are all still readable.

## Lesson
dart-define is configuration management, not secret management.
It keeps values out of Git and separates environments. It does not hide them.
Obfuscation renames symbols; it leaves string values alone.

**Next:** `git checkout stage-3-backend`

## Branches
| Branch | Step | Walkthrough |
|---|---|---|
| [`main`](https://github.com/yunweneric/reaa_explorer/tree/main) | Flutter starter and REA tool map | `README.md` |
| [`stage-1-dotenv-asset`](https://github.com/yunweneric/reaa_explorer/tree/stage-1-dotenv-asset) | Secrets in a bundled `.env` | `README.md`, `docs/stage-1.md` |
| [`stage-2-dart-define`](https://github.com/yunweneric/reaa_explorer/tree/stage-2-dart-define) | dart-define and obfuscation | `README.md`, `docs/stage-2.md` |
| [`stage-3-backend`](https://github.com/yunweneric/reaa_explorer/tree/stage-3-backend) | Secrets moved to a server | `README.md`, `docs/stage-3.md` |

## Setup
- Flutter 3.38.10 (Dart 3.10.9), the version used to produce the results below.
- [REA](https://github.com/morluto/rea), connected to your AI assistant as an MCP server.
- JADX for REA's `inspect_android_package`.
- `unzip` and `strings` for the checks REA does not cover.

REA tools are called by your assistant. Ask in plain language, for example:
"Run `identify_flutter_build` on `/full/path/to/app-release.apk`."
