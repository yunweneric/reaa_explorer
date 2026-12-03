# Stage 1: secrets in a bundled `.env` asset

Everything here is fake and planted on purpose.

## Planted flaws
| Flaw | Where |
|---|---|
| Secret in a shipped asset | `assets/app.env` |
| Hardcoded VIP code, checked in the app | `lib/ticket_service.dart` |
| Internal admin path in the client | `lib/ticket_service.dart` |
| Plain HTTP allowed | `AndroidManifest.xml` |
| Unneeded `READ_CONTACTS` permission | `AndroidManifest.xml` |
| Release signed with the debug key | `android/app/build.gradle.kts` |

## Build
    flutter build apk --release

## Discover
    unzip -p build/app/outputs/flutter-apk/app-release.apk assets/flutter_assets/assets/app.env

The file is readable as it is. No reverse engineering skill is needed.

`assets/app.env` is committed only because its values are fake. Never commit a real one.
