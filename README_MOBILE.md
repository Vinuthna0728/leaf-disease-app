# LeafCare AI — Flutter Mobile Application (Dev 2)

Offline-first Flutter frontend and camera module for the **Plant Leaf Disease Detection** project.

## Tech Stack

- **Flutter** (Material 3, nature-inspired centralized theme in `lib/core/theme.dart`)
- **State Management:** `flutter_riverpod` (`ProviderScope`, `Provider`, `AsyncNotifierProvider`)
- **Navigation:** `go_router` (`/home`, `/scan`, `/result`, `/history`)
- **Camera & Permissions:** `camera`, `permission_handler`

## Quick Start

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Screens & Routes

| Route | Screen | Description |
| --- | --- | --- |
| `/home` | `DashboardScreen` | LeafCare AI branding, welcome section, Start New Scan CTA, plant care cards, recent scans preview, View All History |
| `/scan` | `ScannerScreen` | Live back-camera preview with framing brackets, permission/unavailable-hardware fallbacks, raw `CameraImage` handoff, and separate `Demo` sample-leaf workflow |
| `/result` | `ResultsScreen` | Leaf image preview, disease name, `DEMO DATA` badge (for sample records), animated confidence bar, description, expandable Chemical & Organic remedies |
| `/history` | `HistoryScreen` | Repository-backed scan history gallery with thumbnails, timestamps, delete support, loading/empty/error states |

## Testing Without Camera Hardware (Emulators)

If you run the app on an emulator without a working virtual camera:

1. Open **Start New Scan** (`/scan`).
2. The scanner displays a clear **Camera hardware unavailable** state (it never fakes a camera preview).
3. Tap **Use Sample Leaf (Demo)** (or the **Demo** button in the scanner AppBar) to pick one of the 4 sample records (`Apple Scab`, `Tomato Early Blight`, `Grape Black Rot`, `Healthy Leaf`) and exercise the Results and History screens end-to-end.
4. All sample records are clearly marked with a `DEMO DATA` badge.

## Integration Handoff

See [`DEV2_HANDOFF.md`](DEV2_HANDOFF.md) for the complete JSON contract, raw `CameraImage` frame handoff, and exact provider swap points for **Dev 3 (TFLite ML)** and **Dev 4 (SQLite Database)**.
