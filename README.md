# SharedSecret

A secure, proximity-based file sharing application built with Flutter. Files are encrypted with AES-256-GCM and their keys are split using Shamir's Secret Sharing (2-of-2). The encrypted file and one key shard stay on your device; the second shard is transmitted via Bluetooth Low Energy (BLE) to a trusted partner device. The file can only be decrypted when both devices are physically near each other.

---

## Overview

SharedSecret enables users to protect sensitive files by ensuring they can only be accessed when two trusted parties meet in person. No cloud storage or internet connection is required for sharing or decryption.

**Key principle:**
- Your file is encrypted with a strong key.
- The key is split into two shards.
- Shard A stays on your device.
- Shard B is sent to a trusted partner device via BLE.
- The original file cannot be decrypted unless both shards are combined.

---

## Features

- **AES-256-GCM Encryption:** Files are encrypted with industry-standard authenticated encryption before leaving your device.
- **Shamir's Secret Sharing (SSS):** Encryption keys are mathematically split into shards. A configurable threshold (default 2-of-2) is required to reconstruct the key.
- **Bluetooth Low Energy (BLE) Sharing:** Key shards are transmitted directly to nearby trusted devices without using the internet.
- **Proximity-Only Decryption:** Files remain unreadable until both devices are physically present and agree to decrypt.
- **Trusted Devices Management:** Maintain a list of trusted partner devices for quick, repeated secure sharing.
- **Biometric Authentication:** Unlock the app and decryption operations with device biometrics (via `local_auth`).
- **Secure Storage:** Shards and metadata are stored in an encrypted SQLite database (`sqflite_sqlcipher`) and secure keychain/keystore (`flutter_secure_storage`).
- **Secure Memory Wiping:** Sensitive key material is explicitly zeroed from memory after use.

---

## Supported File Types

Any file type can be encrypted and shared:
- Images
- Documents (PDF, Word, text)
- Videos
- Audio
- Archives and custom formats

---

## Architecture

The project follows a layered architecture using the BLoC pattern for state management:

```
lib/
├── bloc/            # Business Logic Components (BLoC pattern)
│   ├── files_bloc.dart, files_event.dart, files_state.dart
│   ├── home_bloc.dart, home_event.dart, home_state.dart
│   └── view_secret_bloc.dart, view_secret_event.dart, view_secret_state.dart
├── models/          # Data models
│   ├── secret_file.dart       # File metadata and status
│   └── trusted_device.dart    # Trusted peer device info
├── screens/         # UI screens
│   ├── home_screen.dart           # Dashboard with quick actions
│   ├── create_secret_screen.dart  # Step 1: Select a file
│   ├── configure_split_screen.dart # Step 2: Configure shard recipients
│   ├── distribute_screen.dart    # Step 3: Encrypt, split, and transmit
│   ├── view_secret_screen.dart   # Decrypt when both parties are present
│   ├── files_screen.dart         # Browse all local shards
│   ├── nearby_devices_screen.dart # Discover peers over BLE
│   ├── trusted_devices_screen.dart# Manage trusted peers
│   └── settings_screen.dart
├── services/        # Core services
│   ├── crypto_service.dart      # AES-256-GCM + Shamir SSS + GF256 math
│   ├── ble_service.dart         # Bluetooth LE scanning and transmission
│   └── storage_service.dart     # Encrypted local persistence
├── router/          # Deep-link navigation (go_router)
├── theme/           # AppTheme, AppColors, AppTypography
└── widgets/         # Reusable UI components
```

---

## Cryptography Details

### Encryption
- **Algorithm:** AES-256-GCM via the `cryptography` package
- **Key size:** 256 bits
- **Nonce:** 96-bit random IV per encryption
- **Output:** `SecretBox` containing ciphertext, MAC, and nonce

### Key Splitting
- **Algorithm:** Shamir's Secret Sharing over GF(256)
- **Threshold:** Configurable (default 2-of-2)
- **Field:** Custom `GF256` implementation with AES reduction polynomial (`0x1B`)

### Session Security
- Session UUIDs are derived from `HMAC-SHA256(deviceId, hourEpoch)` to prevent replay attacks.
- Shards are never persisted in plaintext in app memory longer than necessary.
- `secureWipe()` is used to zero sensitive `Uint8List` buffers after cryptographic operations.

---

## Tech Stack

| Category | Package |
|---|---|
| Framework | Flutter SDK ^3.11.4 |
| State Management | `flutter_bloc` ^8.1.5 |
| Navigation | `go_router` ^14.0.0 |
| BLE / Proximity | `flutter_blue_plus` ^1.32.0 |
| Cryptography | `cryptography` ^2.7.0, `crypto` ^3.0.3, `pointycastle` ^3.7.3 |
| Secure Storage | `flutter_secure_storage` ^9.2.0, `sqflite_sqlcipher` ^2.2.0 |
| Biometric Auth | `local_auth` ^2.2.0 |
| File Handling | `file_picker` ^8.0.0+1, `mime` ^1.0.5, `path_provider` ^2.1.3 |
| Permissions | `permission_handler` ^11.3.0 |
| UI / Fonts | `google_fonts` ^6.2.1 |
| Utilities | `uuid` ^4.4.0, `intl` ^0.19.0 |

---

## Getting Started

### Prerequisites
- Flutter SDK 3.11.4 or newer
- Android Studio / Xcode (for platform toolchains)
- A BLE-capable physical device for testing proximity features (emulators do not support BLE)

### Install Dependencies
```bash
flutter pub get
```

### Run the App
```bash
flutter run
```

**Note:** BLE scanning and advertising require physical devices and appropriate permissions (Location, Bluetooth, Nearby Devices).

---

## Usage Flow

1. **Create a New Secret**
   - Tap **New Secret** on the home screen.
   - Select any file from your device.
   - Choose the trusted partner device to receive Shard B.

2. **Encryption & Distribution**
   - The app encrypts the file with AES-256-GCM.
   - The key is split into Shard A (yours) and Shard B (partner's).
   - Shard B is transmitted via BLE to the partner device.
   - Your device stores the encrypted file and Shard A locally.

3. **View / Decrypt a Secret**
   - Tap **View Secret**.
   - Both devices must be within BLE range.
   - The app retrieves Shard B from the partner device, combines it with Shard A, reconstructs the key, decrypts the file, and displays it.

4. **Manage Files & Trust**
   - Use **My Files** to browse all local shards.
   - Use **Settings** > **Trusted Devices** to add, rename, or remove partner devices.

---

## Security Considerations

- This app is a **research / proof-of-concept** for proximity-based secret sharing. It has not undergone a formal security audit.
- BLE transmission range is limited, but not guaranteed to be secure against a determined attacker with specialized radio equipment.
- Always verify the identity of the trusted device before accepting shards.
- The encrypted file and Shard A on your device are only as secure as your phone's disk encryption and screen lock.

---

## License

This project is open source. See the repository for license details.
