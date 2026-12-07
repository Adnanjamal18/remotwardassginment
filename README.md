# RemoteWard Feedback Application

A Flutter user feedback collection application with Firebase Google Sign-In, BLoC state management, SQLite persistence via `get_it` dependency injection, Android MediaStore scoped storage, and biometric-gated CSV export.

## Architecture & Design Choices

- **State Management (`flutter_bloc`)**: Separated into `AuthBloc` (owner authentication), `FeedbackFormBloc` (multi-step draft state, media staging, and submission), and `ExportBloc` (biometric verification and CSV generation).
- **Dependency Injection (`get_it`)**: All services (`AuthService`, `DatabaseService`, `StorageService`, `BiometricService`, `DeviceInfoService`, `CsvExportService`) and BLoCs are registered in `lib/core/di/service_locator.dart` so UI widgets never instantiate services directly.
- **Local Persistence (`sqflite`)**: `DatabaseService` encapsulates all SQLite operations for `feedback_entries` and supports injecting a custom `DatabaseFactory` for in-memory unit testing.
- **Scoped Storage (`media_store_plus`)**: Media attachments and exported CSV files are saved into `Downloads/RemoteWard` via Android MediaStore APIs without requesting broad storage permissions.
- **Security (`local_auth`)**: CSV export requires fingerprint or device PIN/password authentication (`FlutterFragmentActivity` in `MainActivity.kt`).

## Challenges Faced

- Aligning `google_sign_in` v7 (`GoogleSignIn.instance.initialize()` and `authenticate()`) and `csv` v8 (`CsvEncoder`) APIs with `firebase_auth`.
- Ensuring `local_auth` works cleanly alongside Android 13+ granular media permissions (`READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`) and MediaStore scoped storage.

## Potential Improvements

- Cloud sync/backup of feedback entries and media to Firebase Firestore and Cloud Storage when online.
- In-app feedback history viewer with search and severity filtering for the device owner.
- Video thumbnail generation and inline video playback preview on the Media Collection screen.

## Setup

1. Run `flutterfire configure` in `remoteward/` (linked to Firebase project `marshee-demo`) or place `google-services.json` in `remoteward/android/app/` with your debug SHA-1 fingerprint registered in Firebase Console.
2. Run `flutter pub get` and `flutter run`.
