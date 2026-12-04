# DevFest Buea 2026: Reverse Engineer Almost Anything

## Stage 1: secrets in a bundled `.env` file

> A deliberately flawed Flutter ticket app for a talk. All secrets are fake.
> Only analyse apps you own or have permission to test.

The app loads its API URL and payment key from `assets/app.env`, which ships inside the APK.
It also checks the VIP code on the device.

## Build the APK for analysis
    flutter build apk --release

APK: `build/app/outputs/flutter-apk/app-release.apk`

## Run it

**VS Code:** pick a simulator or device in the status bar, open **Run and Debug**, choose
**Stage 1 (debug)** and press F5. Configurations are in [`.vscode/launch.json`](.vscode/launch.json).

**Terminal:**

    flutter run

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
| 2 | `inspect_android_package` | Package, SDKs, permissions, components | `com.example.reaa_explorer`, minSdk 24, targetSdk 36; `INTERNET`, `READ_CONTACTS`; 574 classes, 67 resources |
| 3 | `inspect_apk_signature` | How is it signed? | v2 scheme, one signer (the debug key). The tool reads the signer; it does not verify the signature |
| 4 | `inspect_dart_aot` | What names survive in the Dart code? (`abi: arm64-v8a`) | With `pool_policy.contains: "reaa_explorer"`: our four source file paths. With `"Ticket"`: `TicketPage`, `TicketService`, `buyTicket` |
| 5 | `open_binary`, then `inspect_artifact` | What files are inside? | Lists `assets/flutter_assets/assets/app.env` |
| 6 | `extract_artifact` | Can we pull that file out? | Yes. Select its `occurrence_id` and give an empty `output_root`. The file is plain text, key included |
| 7 | `audit_release_exposure` | Would an automated audit catch it? | **No.** No exposure reported; text and credential checks were `unknown` |
| 8 | `extract_artifact` | Get the compiled Dart code | Extract `lib/arm64-v8a/libapp.so` |
| 9 | `open_binary` on `libapp.so` | Load the native library | ELF, arm64, analysed with Ghidra |
| 10 | `search_bytes` | Are the VIP code and admin path in it? | **Yes.** One match for each prefix |
| 11 | `read_bytes` | What is the full value? | `DEVFEST-VIP-2026`, `/internal/admin/tickets` |
| 12 | `close_binary` | Done | Releases the opened target |

## Find the VIP code and admin path
`search_bytes` looks for raw bytes, so give it the text as hex. It needs Ghidra.

| Looking for | `search_bytes` pattern | `read_bytes` length |
|---|---|---|
| `DEVFEST-` | `44 45 56 46 45 53 54 2d` | 16 |
| `/internal/` | `2f 69 6e 74 65 72 6e 61 6c 2f` | 23 |

Pass each match address to `read_bytes`. Addresses can change between builds, so search again after a rebuild.

Two other tools returned nothing for these values:
- `inspect_dart_aot` collects URIs and identifier-like names only.
- `search_strings` only sees data that Ghidra defined as a string.

An empty result does not mean the value is absent.

You need to know part of the value to search for it.

## Check by hand
    unzip -p build/app/outputs/flutter-apk/app-release.apk assets/flutter_assets/assets/app.env
    unzip -p build/app/outputs/flutter-apk/app-release.apk lib/arm64-v8a/libapp.so | strings | grep -E 'DEVFEST|/internal/'

## Planted flaws
| Flaw | Where | How we see it |
|---|---|---|
| Secret in a shipped asset | `assets/app.env` | `inspect_artifact`, `extract_artifact` |
| Hardcoded VIP code, checked in the app | `lib/ticket_service.dart` | `search_bytes`, `read_bytes` |
| Internal admin path in the client | `lib/ticket_service.dart` | `search_bytes`, `read_bytes` |
| Unneeded `READ_CONTACTS` permission | `AndroidManifest.xml` | `inspect_android_package` |
| Plain HTTP allowed | `AndroidManifest.xml` | `inspect_android_package` (manifest) |
| Release signed with the debug key | `android/app/build.gradle.kts` | `inspect_apk_signature`, plus the build file |

**Next:** `git checkout stage-2-dart-define`

## Branches
| Branch | Step | Walkthrough |
|---|---|---|
| [`main`](https://github.com/yunweneric/reaa_explorer/tree/main) | App screen and REA tool map | `README.md` |
| [`stage-1-dotenv-asset`](https://github.com/yunweneric/reaa_explorer/tree/stage-1-dotenv-asset) | Secrets in a bundled `.env` | `README.md`, `docs/stage-1.md` |
| [`stage-2-dart-define`](https://github.com/yunweneric/reaa_explorer/tree/stage-2-dart-define) | dart-define and obfuscation | `README.md`, `docs/stage-2.md` |
| [`stage-3-backend`](https://github.com/yunweneric/reaa_explorer/tree/stage-3-backend) | Secrets moved to a server | `README.md`, `docs/stage-3.md` |

## Setup
- Flutter 3.38.10 (Dart 3.10.9), the version used to produce the results below.
- [REA](https://github.com/morluto/rea), connected to your AI assistant as an MCP server.
- JADX for REA's `inspect_android_package`.
- Ghidra for REA's `search_bytes` and `read_bytes`.
- `unzip` and `strings` to repeat the checks by hand.

REA tools are called by your assistant. Ask in plain language, for example:
"Run `identify_flutter_build` on `/full/path/to/app-release.apk`."
