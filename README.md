# DevFest Buea 2026: Reverse Engineer Almost Anything

## Stage 3: secrets and decisions move to a backend

> A deliberately flawed Flutter ticket app for a talk. All secrets are fake.
> Only analyse apps you own or have permission to test.

The payment key and VIP code live in server environment variables, and the server checks the
VIP code. The app holds only a public API URL. `READ_CONTACTS` is removed and cleartext is disabled.

## Run it

**VS Code:** pick a simulator or device in the status bar, open **Run and Debug**, choose
**Stage 3: server and app** and press F5. Configurations are in [`.vscode/launch.json`](.vscode/launch.json).
The `create env.json` task copies `env.example.json` if `env.json` is missing.
The compound configuration starts the server and the app together.

**Terminal:**

    test -f env.json || cp env.example.json env.json
    PAYMENT_API_KEY=demo_fake_payment_key_7f3a9c VIP_CODE=DEVFEST-VIP-2026 \
      dart run server/server.dart   # separate terminal
    flutter run --dart-define-from-file=env.json

The release configurations need a physical device; the iOS simulator runs debug builds only.
The iOS simulator reaches `127.0.0.1:8080` directly. For an Android device or emulator, first run
`adb reverse tcp:8080 tcp:8080`.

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
| Tap **Buy ticket** | `Ticket bought` |
| Stop the server, repeat both | `Could not reach the server`, `Purchase failed` |

## Build the APK for analysis
    cp env.example.json env.json
    flutter build apk --release --dart-define-from-file=env.json \
      --obfuscate --split-debug-info=build/symbols

APK: `build/app/outputs/flutter-apk/app-release.apk`

## Explore with REA
| # | REA tool | Question it answers | Result on this branch |
|---|---|---|---|
| 1 | `identify_flutter_build` | Is it Flutter? Which Dart? Which CPU types? | Flutter, Dart 3.10.9; arm64-v8a, armeabi-v7a, x86_64 |
| 2 | `inspect_android_package` | Package, SDKs, permissions, components | `com.example.reaa_explorer`, minSdk 24, targetSdk 36; `INTERNET` only (`READ_CONTACTS` is gone); 574 classes, 66 resources |
| 3 | `inspect_apk_signature` | How is it signed? | v2 scheme, one signer (the debug key). The tool reads the signer; it does not verify the signature |
| 4 | `inspect_dart_aot` | What names survive? (`abi: arm64-v8a`) | No match for `"reaa_explorer"` or `"Ticket"` |

## Check by hand
    unzip -p build/app/outputs/flutter-apk/app-release.apk lib/arm64-v8a/libapp.so \
      | strings | grep -E 'demo_fake|DEVFEST|/internal/'

Expect no matches. The API URL and the `/vip` and `/charge` paths are still visible, so the
server must protect them.

## Still not production ready
- The release is still signed with the debug key (`inspect_apk_signature` shows the same signer).
- `/charge` has no authentication or rate limit, so anyone can call it.
- `/vip` has no rate limit, so codes could be guessed.
- A secret that already shipped must be rotated; a new build does not revoke it.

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
