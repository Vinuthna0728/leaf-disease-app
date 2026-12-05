# Dev 2 Handoff — Flutter Mobile Application & Camera Module

**Owner:** Dev 2 (Mobile Application Engineer)  
**Project:** Offline AI-Powered Plant Leaf Disease Detection (`LeafCare AI`)  
**Scope:** Complete Flutter UI, navigation, camera module, reusable widgets, sample data layer, and integration contracts for Dev 3 (TFLite ML) and Dev 4 (SQLite DB).

---

## 1. What Dev 2 Implemented

- **App Shell & Theme:** `ProviderScope`, `MaterialApp.router`, centralized `GoRouter` (`/home`, `/scan`, `/result`, `/history`), centralized Material 3 `AppTheme`.
- **Dashboard (`/home`):** LeafCare AI branding, welcome header, Start New Scan card, plant care info cards, reactive Recent Scans preview (top 3), View All History action, and empty/loading/error states.
- **Camera Scanner (`/scan`):** Permission checks, permission-denied & permanently-denied handling, Open Settings action, back-camera selection (`ResolutionPreset.high`, `ImageFormatGroup.yuv420`), app lifecycle pause/resume, transparent framing box with 4 corner brackets, persistent instruction (`"Center the diseased leaf in the frame and hold still."`), capture button, `LoadingOverlay`, proper disposal, and a separate sample-leaf demo sheet for UI testing when hardware camera is unavailable.
- **Diagnosis Model & Sample Data:** `DiagnosisResult` and `DiagnosisRemedies` with strict validation, null safety, `fromJson()` / `toJson()`, and 4 sample records (`Apple Scab` 92%, `Tomato Early Blight` 89%, `Grape Black Rot` 95%, `Healthy Leaf` 98%) explicitly marked `isDemoData: true` (`DEMO DATA`).
- **Results Screen (`/result`):** Scrollable layout with leaf image/thumbnail, disease name, `DEMO DATA` badge & notice banner for sample records, animated `ConfidenceIndicator`, scan timestamp, description, expandable Chemical Remedies and Organic Remedies cards, New Scan and Back to Dashboard actions.
- **History Screen (`/history`):** Repository-backed gallery with thumbnails, disease name, confidence badge, formatted date/time, tap-to-view-details, delete scan action, pull-to-refresh, and loading/empty/error states.
- **Reusable Widgets:** `PrimaryButton`, `LoadingOverlay`, `EmptyState`, `ErrorState`, `ConfidenceIndicator`, `SectionHeader`, `DiagnosisCard`, `DemoDataBadge`, `LeafThumbnail`.
- **Integration Contracts:** `MLServiceInterface` + `SampleMLService` (for Dev 3) and `DiagnosisRepositoryInterface` + `SampleDiagnosisRepository` (for Dev 4), wired through Riverpod in `lib/bridges/bridge_providers.dart`.

---

## 2. Folder Structure

```text
lib/
├── main.dart
├── core/
│   ├── permissions.dart                  # Centralized camera permission helpers
│   ├── routing.dart                      # GoRouter (/home, /scan, /result, /history)
│   └── theme.dart                        # Centralized Material 3 green/nature theme
├── bridges/
│   ├── bridge_providers.dart             # <-- Dev 3 & Dev 4 swap providers here
│   ├── ml_service_interface.dart         # Dev 3 ML contract (processFrame)
│   ├── sample_ml_service.dart            # Dev 2 demo ML implementation
│   ├── diagnosis_repository_interface.dart # Dev 4 DB contract
│   └── sample_diagnosis_repository.dart  # Dev 2 in-memory sample repository
├── shared/
│   ├── models/
│   │   └── diagnosis_result.dart         # Shared JSON contract model + validation
│   ├── utils/
│   │   └── date_formatter.dart           # Lightweight timestamp formatter
│   └── widgets/
│       ├── confidence_indicator.dart
│       ├── demo_data_badge.dart
│       ├── diagnosis_card.dart
│       ├── empty_state.dart
│       ├── error_state.dart
│       ├── leaf_thumbnail.dart
│       ├── loading_overlay.dart
│       ├── primary_button.dart
│       ├── section_header.dart
│       └── widgets.dart
└── features/
    ├── dashboard/
    │   └── dashboard_screen.dart
    ├── scanner/
    │   ├── camera_controller.dart        # AppCameraController + raw CameraImage stream
    │   ├── camera_provider.dart
    │   └── scanner_screen.dart
    ├── results/
    │   └── results_screen.dart
    └── history/
        └── history_screen.dart
```

---

## 3. How to Run the Flutter App

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

---

## 4. How to Test Using Sample Data

- **Dashboard & History:** Launch the app to immediately see the 4 pre-seeded sample scans (all clearly labelled `DEMO DATA`). Tap any card to inspect the full Results screen.
- **Scanner Demo Workflow (No Camera Hardware Required):**
  1. Tap **Start New Scan** on the Dashboard.
  2. On an emulator without a virtual camera, the scanner displays **Camera hardware unavailable** (no fake camera preview).
  3. Tap **Use Sample Leaf (Demo)** (or the **Demo** button in the top-right AppBar) to select a sample leaf.
  4. The app runs `SampleMLService.runDemoDiagnosis()`, saves the record via `scanHistoryProvider`, and navigates to `/result`.

---

## 5. Diagnosis JSON Contract

Implemented in `lib/shared/models/diagnosis_result.dart`:

```json
{
  "scan_id": "demo_scan_apple_scab",
  "timestamp": "2026-12-04T14:30:00.000Z",
  "disease_name": "Apple Scab",
  "confidence_score": 0.92,
  "description": "Olive-green to dark brown velvety lesions...",
  "remedies": {
    "chemical": [
      "Apply a captan or myclobutanil-based fungicide..."
    ],
    "organic": [
      "Spray wettable sulfur or copper-based organic fungicide..."
    ]
  },
  "image_path": "/optional/local/path/if/stored.jpg",
  "is_demo_data": true
}
```

### Validation Rules Enforced by `DiagnosisResult`
- `scan_id`, `disease_name`, `description`: required non-empty strings.
- `timestamp`: required valid ISO-8601 date-time string.
- `confidence_score`: required number in `[0.0, 1.0]` inclusive (`NaN` rejected).
- `remedies.chemical` & `remedies.organic`: lists of strings (`fromJson` also accepts a single string per field for resilience).
- `is_demo_data`: defaults to `false`. Dev 3 must leave this `false` for real AI inference so the `DEMO DATA` badge is hidden on real results.

---

## 6. Camera Frame Contract

Implemented in `lib/features/scanner/camera_controller.dart` and `lib/features/scanner/scanner_screen.dart`:

- Camera initializes with `CameraLensDirection.back`, `ResolutionPreset.high`, `enableAudio: false`, and `ImageFormatGroup.yuv420`.
- Raw frames are streamed via `controller.startImageStream(...)`.
- `AppCameraController` keeps `latestFrame` (`CameraImage?`) in memory and also supports continuous streaming via the optional `onFrame` callback (`typedef CameraFrameCallback = void Function(CameraImage frame)`).
- When the user taps **Capture**, `ScannerScreen` passes `camera.latestFrame` directly to `MLServiceInterface.processFrame(CameraImage frame)` in memory. **No JPEG is saved and re-read for ML inference.**

---

## 7. Integration Points for Dev 3 (TFLite ML)

1. Implement `MLServiceInterface` (`lib/bridges/ml_service_interface.dart`):
   - `bool get isDemoImplementation => false;`
   - `Future<void> initialize()` — load the TFLite interpreter & labels from `assets/ml_models/`.
   - `Future<DiagnosisResult?> processFrame(CameraImage frame)` — preprocess raw YUV420 `CameraImage` planes, run inference, map to disease description/remedies, and return `DiagnosisResult(..., isDemoData: false)`.
   - `Future<void> dispose()` — close the TFLite interpreter.
2. Connect your class in `lib/bridges/bridge_providers.dart`:
   - Replace `SampleMLService()` inside `mlServiceProvider` with your `TfliteMLService()`.

---

## 8. Integration Points for Dev 4 (SQLite & Remedies)

1. Implement `DiagnosisRepositoryInterface` (`lib/bridges/diagnosis_repository_interface.dart`):
   - `bool get isDemoImplementation => false;`
   - `Future<void> saveDiagnosis(DiagnosisResult result)`
   - `Future<List<DiagnosisResult>> getRecentScans({int limit = 5})`
   - `Future<List<DiagnosisResult>> getAllScans()`
   - `Future<DiagnosisResult?> getScanById(String scanId)`
   - `Future<bool> deleteScan(String scanId)`
2. Connect your class in `lib/bridges/bridge_providers.dart`:
   - Replace `SampleDiagnosisRepository()` inside `diagnosisRepositoryProvider` with your `SqliteDiagnosisRepository()`.
   - Dashboard, Results, and History screens automatically update with zero UI changes.

---

## 9. Files Other Developers Should Connect To

| File | Purpose | Owner to Connect |
| --- | --- | --- |
| `lib/bridges/bridge_providers.dart` | Riverpod wiring for ML and Repository | Dev 3 & Dev 4 |
| `lib/bridges/ml_service_interface.dart` | Raw `CameraImage` inference interface | Dev 3 |
| `lib/bridges/diagnosis_repository_interface.dart` | Persistence interface | Dev 4 |
| `lib/shared/models/diagnosis_result.dart` | Shared diagnosis data model | Dev 3 & Dev 4 |
| `lib/features/scanner/camera_controller.dart` | Raw camera frame stream (`onFrame` / `latestFrame`) | Dev 3 (read-only contract) |

---

## 10. Tests & Known Limitations

### Automated Verification
- `flutter analyze`: **0 issues**.
- `flutter test`: **18/18 tests passing**, covering:
  - `test/diagnosis_result_test.dart` — JSON serialization, round-trip, validation, confidence bounds.
  - `test/sample_diagnosis_repository_test.dart` — 4 sample records, `DEMO DATA` flags, and repository interface CRUD behavior.
  - `test/dashboard_screen_test.dart` — Dashboard rendering, sample recent scans, empty state, and navigation to `/scan`, `/history`, `/result`.
  - `test/results_screen_test.dart` — Results rendering, `DEMO DATA` indicator, confidence bar, expandable remedies, fallback empty state.
  - `test/history_screen_test.dart` — History gallery rendering, navigation to `/result`, empty state, error state, and delete action.
  - `test/widget_test.dart` — App shell startup route verification.

### Known Limitations
- **Physical Camera Hardware Not Tested Automatically:** Automated `flutter test` runs in a headless environment without physical camera hardware. Live camera preview, YUV420 frame delivery, and OS permission dialogs must be verified manually on a physical Android/iOS device (or an emulator with a configured virtual camera).
- **In-Memory Sample Storage:** Until Dev 4 connects SQLite, newly added or deleted scans persist only for the current app session.
- **No Real ML Inference Yet:** Until Dev 3 connects TFLite, `SampleMLService` returns sample records explicitly tagged `DEMO DATA`.
