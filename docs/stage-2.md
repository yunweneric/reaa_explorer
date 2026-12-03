# Stage 2: `--dart-define-from-file` and obfuscation

## How it works
1. `env.json` holds the values and is ignored by Git (copy `env.example.json`).
2. Flutter passes them to the Dart compiler at build time.
3. `const String.fromEnvironment('NAME')` is replaced by the value. It must be `const`.
4. The release build compiles the value into `libapp.so`.

## Build
    cp env.example.json env.json
    flutter build apk --release --dart-define-from-file=env.json \
      --obfuscate --split-debug-info=build/symbols

## Discover
    unzip -p build/app/outputs/flutter-apk/app-release.apk lib/arm64-v8a/libapp.so \
      | strings | grep -E 'demo_fake|DEVFEST|/internal/|devfest-demo'

## Lesson
dart-define is configuration management, not secret management.
It keeps values out of Git and separates environments. It does not hide them.
Obfuscation renames symbols; it leaves string values alone.
