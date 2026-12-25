# Masked Contact Dialer

<div align="center">

[![Flutter](https://img.shields.io/badge/Flutter-3.13%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.1%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Riverpod](https://img.shields.io/badge/State-Riverpod-0091EA?style=for-the-badge)](https://riverpod.dev/)
[![Hive](https://img.shields.io/badge/Storage-Hive%20Local%20DB-FF6F00?style=for-the-badge)](https://docs.hivedb.dev/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](LICENSE)

**A privacy-first Flutter Android dialer and local contact vault that displays masked contact identities in-app and during calls via a native Android overlay while routing calls to the real underlying number.**

</div>

---

## Table of Contents

- [Purpose & What Problem Does It Solve?](#purpose--what-problem-does-it-solve)
- [Innovation & Key Highlights](#innovation--key-highlights)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Prerequisites & Step-by-Step Installation](#prerequisites--step-by-step-installation)
- [Step-by-Step How to Use](#step-by-step-how-to-use)
- [Permissions & Privacy Model](#permissions--privacy-model)
- [Project Structure](#project-structure)
- [Contributing & License](#contributing--license)

---

## Purpose & What Problem Does It Solve?

In shared-device environments, public commutes, or high-privacy personal/business workflows, standard phone dialers expose real contact names and raw phone numbers across contacts lists, recent call logs, and the active system calling screen.

**Masked Contact Dialer** solves this by separating what appears on screen from what gets dialed:
- **Dual-Identity Vault**: Every saved contact pairs a **masked display name & display number** with the **real target phone number** inside an offline **Hive** local database (`lib/services/hive_storage_service.dart`).
- **Biometric & PIN Protection**: Locks vault access behind SHA-256 PIN hashing (`crypto`) and device biometrics (`local_auth`), keeping sensitive contacts out of the system address book.
- **Native Android Call Overlay (`OverlayService.kt`, `PhoneStateHandler.kt`)**: Places calls using Android `ACTION_CALL` via a Kotlin `MethodChannel` while displaying a full-screen overlay showing only the masked identity and call timer until `TelephonyManager` reports `IDLE`.

---

## Innovation & Key Highlights

- **Dual-Identity Contact Model (`ContactModel`, `MaskedContact`)**: Stores `displayName` / `displayNumber` separately from `realNumber`, with custom validation (`contact_validator.dart`) and category tagging (`CategoryModel`).
- **Native Kotlin Call & Overlay Bridge (`MainActivity.kt`, `CallMethodChannel.kt`, `OverlayService.kt`)**: Coordinates `CALL_PHONE` intent execution (`com.example.masked_contact_dialer/call`), system overlay rendering (`SYSTEM_ALERT_WINDOW`), and live `EventChannel` call-state cleanup (`com.example.masked_contact_dialer/phone_state`).
- **100% Offline-First Persistence**: Stores contacts, categories, call history (`CallHistoryEntry`), and lock settings exclusively in local Hive boxes (`contacts`, `call_history`, `categories`, `settings`) with zero cloud backend.
- **Modular Riverpod Architecture & Unit Tests**: Clean separation across models, storage/auth/call service interfaces, Riverpod state providers (`lib/providers/`), and unit tests (`test/services/`).

---

## Features

- **Masked Contacts & Categories**: Add, edit, search, and organize masked contacts across custom categories (`add_contact_screen.dart`, `edit_contact_screen.dart`, `contacts_screen.dart`, `contact_detail_screen.dart`).
- **Custom Dialpad & Outgoing/In-Call UI**: Dial directly or from saved masked contacts with dedicated `dialer_screen.dart`, `outgoing_call_screen.dart`, and `in_call_screen.dart` screens.
- **Call History Tracking**: Records outbound calls (`call_history_screen.dart`) inside the app's local Hive log.
- **App Lock (PIN + Biometrics)**: Configurable PIN lock and fingerprint/face unlock (`pin_entry_widget.dart`, `auth_service_impl.dart`, `settings_screen.dart`).
- **Light & Dark Material Themes**: System-aware light/dark theming (`lib/utils/themes.dart`).

---

## Tech Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **UI Framework** | Flutter (`>=3.13.0`), Dart (`>=3.1.0`) | Cross-screen Material UI & custom widgets (`lib/screens/`, `lib/widgets/`) |
| **State Management** | `flutter_riverpod` (`^2.4.9`) | Reactive providers for contacts, call history, filters, auth & settings |
| **Local Persistence** | `hive`, `hive_flutter`, `path_provider` | Offline typed local boxes & generated adapters (`*.g.dart`) |
| **Native Android Bridge** | Kotlin (`MainActivity`, `CallMethodChannel`, `OverlayService`, `PhoneStateHandler`) | Direct `ACTION_CALL` dialing, call-state event stream, and masked call overlay |
| **Security & Permissions** | `local_auth`, `crypto`, `permission_handler`, `url_launcher` | Biometric/PIN verification and runtime Android permission prompts |
| **Testing & Tooling** | `flutter_test`, `flutter_lints`, `mocktail`, `glados`, `build_runner`, `hive_generator` | Static linting, Hive adapter generation, and unit/property tests |

---

## Prerequisites & Step-by-Step Installation

### Prerequisites
- **Flutter SDK 3.13+** (tested on Flutter `3.35.5` / Dart `3.9.2`)
- **Android Studio / Android SDK** (with an Android emulator or physical Android device with USB debugging enabled for `CALL_PHONE` / overlay features)
- **Git**

### Step 1: Clone the Repository
```bash
git clone https://github.com/SajivJess/Masked-Contact-Dialer.git
cd Masked-Contact-Dialer
```

### Step 2: Fetch Flutter Dependencies
```bash
flutter pub get
```

### Step 3: Verify Code Generation & Static Analysis (Optional)
If you edit Hive `@HiveType` models, regenerate `*.g.dart` adapters:
```bash
dart run build_runner build --delete-conflicting-outputs
```
Run static checks and unit tests:
```bash
flutter analyze
flutter test
```

### Step 4: Run on an Android Device or Emulator
Connect an Android device (or launch an Android AVD) and run:
```bash
flutter run
```
> **Note for Release Builds:** Before publishing externally, update `namespace` and `applicationId` in [`android/app/build.gradle.kts`](android/app/build.gradle.kts) (and matching channel/package names if changed) and configure your own release signing keystore in `android/key.properties` (gitignored).

---

## Step-by-Step How to Use

1. **Launch the app** on your Android device (`flutter run`).
2. **Create a Masked Contact**:
   - Open the **Contacts** tab and tap **Add Contact**.
   - Enter the **Display Name** and **Masked Number** (what appears on screen) alongside the **Real Phone Number** (what actually gets dialed) and assign a category.
3. **Grant Call & Overlay Permissions** (first call):
   - When placing a masked call, grant **Phone (`CALL_PHONE`)** permission so the Kotlin `CallMethodChannel` can initiate the call.
   - *(Optional)* Grant **Display over other apps (`SYSTEM_ALERT_WINDOW`)** when prompted so `OverlayService` keeps the masked caller identity visible during the call.
4. **Place a Call**:
   - Tap any contact in **Contacts** (or open **Contact Detail**) and press **Call** to route the call to the real number while displaying the masked name/number.
   - Or switch to **Dialer** (`dialer_screen.dart`) to enter any number directly.
5. **Review Call History & Settings**:
   - Check recent in-app calls in **Call History** (`call_history_screen.dart`).
   - Open **Settings** (`settings_screen.dart`) to enable **App Lock**, configure a **PIN**, toggle **Biometric Unlock**, or adjust call preferences.

---

## Permissions & Privacy Model

Declared in [`android/app/src/main/AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml):
- `CALL_PHONE` & `READ_PHONE_STATE` — Initiate calls via `CallMethodChannel` and hide the masked overlay when `TelephonyManager` returns `CALL_STATE_IDLE`.
- `READ_CALL_LOG` & `MANAGE_OWN_CALLS` — Android telephony call-state support.
- `SYSTEM_ALERT_WINDOW` — Display `overlay_call_screen.xml` with the masked contact name and timer above the dialer.
- `USE_BIOMETRIC` — Unlock the local vault via device biometrics.
- **No external network calls or telemetry**: All contacts, categories, and call history remain strictly local on-device in Hive.

---

## Project Structure

```text
Masked-Contact-Dialer/
├── .gitignore                          # Ignores .dart_tool/, build/, .idea/, .kiro/, local.properties, *.jks
├── CONTRIBUTING.md                     # Contribution, privacy & testing guide
├── LICENSE                             # MIT License
├── README.md                           # Documentation
├── analysis_options.yaml               # Dart / Flutter lint configuration
├── pubspec.yaml                        # Flutter dependencies & dev tooling
├── android/
│   ├── build.gradle.kts / settings.gradle.kts / gradle.properties
│   └── app/
│       ├── build.gradle.kts            # Android SDK & applicationId config
│       └── src/main/
│           ├── AndroidManifest.xml     # Telephony, overlay & biometric permissions
│           ├── kotlin/com/example/masked_contact_dialer/
│           │   ├── MainActivity.kt         # MethodChannel & EventChannel host
│           │   ├── CallMethodChannel.kt    # ACTION_CALL & overlay intent bridge
│           │   ├── OverlayService.kt       # Masked call screen window & timer
│           │   └── PhoneStateHandler.kt    # TelephonyManager state listener
│           └── res/                    # Launch icons, styles & overlay_call_screen.xml
├── lib/
│   ├── main.dart                       # Hive initialization, Riverpod scope & MethodChannel setup
│   ├── models/                         # ContactModel, CallHistoryEntry, CallLogEntry, CategoryModel, MaskedContact, validators
│   ├── providers/                      # Riverpod auth, contacts, call history, filters, service & settings providers
│   ├── screens/                        # Home, Contacts, ContactDetail, Add/EditContact, Dialer, CallHistory, Outgoing/InCall, Settings
│   ├── services/                       # Auth, Call, and Hive storage service interfaces & implementations
│   ├── utils/                          # App constants & light/dark themes
│   └── widgets/                        # Contact tile, gradient avatar, search bar, PIN entry & confirmation dialogs
└── test/
    └── services/                       # Unit tests for AuthServiceImpl, CallServiceImpl, and HiveStorageService
```

---

## Contributing & License

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

This project is released under the **MIT License** — see [LICENSE](LICENSE) for full terms.
