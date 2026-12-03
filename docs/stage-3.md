# Stage 3: secrets and decisions move to a backend

## What changed
- The payment key and VIP code live in server environment variables.
- The server checks the VIP code and returns the pass.
- The app holds only a public API URL, and requires HTTPS except for local hosts.
- `READ_CONTACTS` is removed and cleartext is disabled in the manifest.

## Run
    PAYMENT_API_KEY=demo_fake_payment_key_7f3a9c VIP_CODE=DEVFEST-VIP-2026 \
      dart run server/server.dart

In another terminal, with a device or emulator connected:

    adb reverse tcp:8080 tcp:8080
    cp env.example.json env.json
    flutter run --release --dart-define-from-file=env.json

## Build for analysis
    flutter build apk --release --dart-define-from-file=env.json \
      --obfuscate --split-debug-info=build/symbols

## Discover
    unzip -p build/app/outputs/flutter-apk/app-release.apk lib/arm64-v8a/libapp.so \
      | strings | grep -E 'demo_fake|DEVFEST|/internal/'

Expect no matches. The URL and the `/vip` and `/charge` paths are still visible,
so the server must protect them.

## Still not production ready
- Release is still signed with the debug key.
- `/charge` has no authentication or rate limit, so anyone can call it.
- `/vip` has no rate limit, so codes could be guessed.
- A secret that already shipped must be rotated; a new build does not revoke it.
