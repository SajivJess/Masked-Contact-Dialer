# Contributing to Masked Contact Dialer

Thank you for contributing to **Masked Contact Dialer**! Please follow these guidelines to preserve privacy, offline-first local storage, and clean Flutter/Kotlin builds.

## Local Development Setup

1. Fork and clone the repository:
   ```bash
   git clone https://github.com/SajivJess/Masked-Contact-Dialer.git
   cd Masked-Contact-Dialer
   ```
2. Ensure **Flutter 3.13+** and Android SDK tools are installed (`flutter doctor`).
3. Install Dart/Flutter dependencies:
   ```bash
   flutter pub get
   ```
4. *(Optional, if modifying Hive `@HiveType` models)* Regenerate type adapters:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

## Verification Checks

Run static analysis and unit tests before opening a pull request:

```bash
flutter analyze
flutter test
```

## Pull Request & Privacy Guidelines

- **Never log unmasked real phone numbers** or sensitive contact fields via `print()` or Android `Log`.
- Never commit `android/local.properties`, keystore files (`*.jks`, `key.properties`), `.dart_tool/`, `build/`, `.idea/`, `.kiro/`, or `.env` files.
- Before publishing an APK/AAB externally, update `namespace` and `applicationId` in `android/app/build.gradle.kts` (and matching channel/package identifiers if needed) away from the `com.example.masked_contact_dialer` template ID.
