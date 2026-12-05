# LeafCare AI – Plant Leaf Disease Detection

**An Offline-First AI-Powered Mobile Application for Plant Leaf Disease Detection**

LeafCare AI is a plant leaf disease detection project designed to help identify plant diseases using artificial intelligence and provide relevant treatment recommendations.

The project combines machine learning, mobile application development, and database integration to create a solution for detecting plant leaf diseases and making disease-related information accessible through a mobile interface.

## Problem Statement

Plant diseases can negatively affect crop health and agricultural productivity. Identifying diseases at an early stage and finding appropriate treatments can be challenging.

LeafCare AI aims to simplify this process by using AI-based leaf image analysis to identify potential diseases and present useful information and remedies.

## Project Objectives

- Detect plant leaf diseases using machine learning.
- Provide disease predictions with confidence scores.
- Display relevant disease descriptions.
- Suggest chemical and organic remedies.
- Provide an easy-to-use mobile application.
- Support offline-first operation.
- Maintain scan history for previously analyzed leaves.

## Key Features

- **AI-Based Disease Detection:** Analyze plant leaf images to predict diseases.
- **Confidence Score:** Display the model's prediction confidence.
- **Remedy Recommendations:** Present chemical and organic treatment suggestions.
- **Offline-First Mobile App:** Designed to support core application workflows without continuous internet access.
- **Scan History:** View previously analyzed leaves and their results.
- **User-Friendly Interface:** Simple mobile experience for accessing disease information.

## Technology Stack

| Component | Technology |
|---|---|
| Mobile Application | Flutter, Dart |
| UI Design | Material 3 |
| State Management | Riverpod |
| Navigation | GoRouter |
| Camera Integration | Flutter Camera |
| Machine Learning | TensorFlow Lite (integration) |
| Database | SQLite (integration) |
| Development Tools | Android Studio, VS Code, Git |

## Project Architecture

The project is divided into independent development modules to support parallel development and integration.

| Developer | Responsibility |
|---|---|
| Dev 1 | Machine Learning Model Training and Export |
| Dev 2 | Flutter Mobile Application and Camera Integration |
| Dev 3 | Edge AI and TensorFlow Lite Inference Integration |
| Dev 4 | Database Management and Remedy Storage |

## Application Screens

The mobile application includes the following screens:

1. **Dashboard:** Application overview, new scan action, and recent scan history.
2. **Scanner:** Camera preview, leaf framing guidance, and image capture.
3. **Results:** Predicted disease, confidence score, description, and remedies.
4. **History:** Previously recorded scan results.

For detailed mobile architecture and implementation instructions, see [README_MOBILE.md](README_MOBILE.md).

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Android Emulator or Android device
- Git

### Run the Mobile Application

Clone the repository:

```bash
git clone <REPOSITORY_URL>
cd leaf_disease_app
```

Install dependencies:

```bash
flutter pub get
```

Analyze the project:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Run the application:

```bash
flutter run
```

## Testing

The Flutter application includes automated tests covering:

- Application startup
- Dashboard screen
- Diagnosis result model
- Sample diagnosis repository
- Results screen
- History screen

Camera hardware behavior and live machine learning inference require integration testing with the corresponding hardware and ML modules.

## Project Documentation

| Document | Description |
|---|---|
| [README_MOBILE.md](README_MOBILE.md) | Flutter application architecture, screens, setup, and testing |
| [DEV2_HANDOFF.md](DEV2_HANDOFF.md) | Mobile integration contracts and handoff instructions |

## Project Status

The Flutter mobile application implementation includes the application shell, navigation, dashboard, scanner workflow, results screen, history screen, sample data providers, and automated tests.

Integration with the final machine learning model and database modules is handled through the respective developer interfaces.

## Future Scope

- Integrate the final trained disease classification model.
- Improve real-time camera-based disease detection.
- Expand the plant disease dataset.
- Extend disease and remedy coverage.
- Perform testing across physical Android devices.

## Contributors

Developed as a collaborative engineering project with separate responsibilities for machine learning, mobile application development, edge AI inference, and database management.

---

**LeafCare AI – Making Plant Disease Detection More Accessible Through AI.**