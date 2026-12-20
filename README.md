# Field Visit Tracker

An offline-first Flutter application for field sales agents to log shop visits, track synchronization status, navigate visit history by date, and export records as CSV.

---

## Screenshots

| Dark mode | Light mode |
|---|---|
| ![Dark mode](screenshots/Screenshot_20261219_134055.jpg) | ![Light mode](screenshots/Screenshot_20261219_134106.jpg) |
| ![Add new visit](screenshots/Screenshot_20261219_134112.jpg) | ![Home screen](screenshots/Screenshot_20261219_134143.jpg) |
| ![Search](screenshots/Screenshot_20261219_134254.jpg) | ![Simulate network failure](screenshots/Screenshot_20261219_134314.jpg) |

---
## 🎥 App Demo Video

Watch the complete demo of the **Field Visit Tracker** application:

[▶️ Click Here to Watch the App Demo](https://drive.google.com/file/d/1I-859uIQ7tF7VWHiFSpsySQxIbm8rtkD/view?usp=drivesdk)

### The demo covers:

- Adding, editing, and deleting visits.
- Date-wise visit history and search functionality.
- Background synchronization and sync status.
- Simulated network failures and retry mechanism.
- CSV export functionality.
- Dark mode and light mode.
---

## Features

| Area | What it does |
|---|---|
| **Add visit** | Record shop name, visit outcome (Successful / Not Interested / Shop Closed / Follow-up Required), and an optional note |
| **Edit visit** | Update any field on a saved visit; re-queues it for sync |
| **Delete visit** | Remove a visit after confirmation; stream refreshes instantly |
| **Date navigation** | Prev/next arrows and a tappable date picker on the home screen to browse any day's visits |
| **Search** | Search visits by shop name from the app bar — filters the current day's list instantly as you type |
| **Expandable notes** | Long notes are clamped to 2 lines with a **Show more / Show less** toggle that animates the card height |
| **Offline-first persistence** | Every visit is committed to SQLite before any network call; a failed sync never loses data |
| **Background sync** | Pending visits are pushed to the remote after each create/edit; failed ones can be retried manually |
| **Simulated failures** | Toggle fake network failure from the overflow menu to demonstrate retry behaviour |
| **CSV export** | Export any date's visits as a UTF-8 CSV saved directly to the device Downloads folder |
| **Dark / Light / System theme** | Toggle from the overflow menu; preference persists across restarts |
| **Adaptive UI** | Uses Material 3 with Cupertino dialogs and progress indicators on iOS |

---

## Requirements

| Tool | Version |
|---|---|
| Flutter SDK | **≥ 3.35.0** |
| Dart SDK | **≥ 3.9.0** |
| Android | minSdk 21, targetSdk 34 |
| IDE | Android Studio, VS Code, or Kiro |

---

## Getting started

### 1. Clone

```bash
git clone https://github.com/AKSHAYK0UL/field-visit-tracker.git
cd field-visit-tracker
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run code generation (Retrofit client)

The generated file `visit_api.g.dart` is checked in. Only re-run this if you change Retrofit annotations:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Run the app

```bash
flutter run
```

### 5. Run tests and analyzer

```bash
flutter test
flutter analyze
```

### 6. Build a release APK

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

---

## Project structure

```
field_visit_tracker/
├── android/                        # Android platform runner
├── lib/
│   ├── main.dart                   # Entry point — initialises DI then runApp
│   ├── app/
│   │   ├── app.dart                # FieldVisitApp — MaterialApp.router + theme/BLoC providers
│   │   └── router/
│   │       └── app_router.dart     # GoRouter — /, /add-visit, /edit-visit
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart  # Table names, shared literals
│   │   ├── database/
│   │   │   └── database_helper.dart# SQLite open/migration helper
│   │   ├── di/
│   │   │   └── injection_container.dart # GetIt registrations
│   │   ├── error/
│   │   │   ├── exceptions.dart
│   │   │   └── failures.dart
│   │   ├── network/
│   │   │   └── dio_client.dart     # Configured Dio instance
│   │   ├── theme/
│   │   │   ├── app_colors.dart     # Shared colour palette
│   │   │   ├── app_dimensions.dart # Spacing / radius constants
│   │   │   ├── app_text_styles.dart
│   │   │   ├── app_theme.dart      # AppTheme.light / AppTheme.dark (Material 3)
│   │   │   └── theme_cubit.dart    # ThemeMode cubit with SharedPreferences persistence
│   │   └── widgets/
│   │       ├── adaptive_dialog.dart        # showAdaptiveNotice / showAdaptiveConfirm
│   │       └── adaptive_loading_indicator.dart
│   └── features/
│       └── visits/
│           ├── data/
│           │   ├── datasources/
│           │   │   ├── visit_local_data_source.dart  # SQLite CRUD + live stream
│           │   │   └── visit_remote_data_source.dart # Fake + Retrofit implementations
│           │   ├── models/
│           │   │   └── visit_model.dart    # toMap / fromMap (SQLite ↔ entity)
│           │   ├── repositories/
│           │   │   └── visit_repository_impl.dart
│           │   └── services/
│           │       ├── csv_file_generator.dart  # Writes CSV to Downloads folder
│           │       └── visit_csv_encoder.dart   # Encodes Visit list to RFC-4180 CSV
│           ├── domain/
│           │   ├── entities/
│           │   │   └── visit.dart           # Visit, VisitOutcome, SyncStatus
│           │   ├── repositories/
│           │   │   └── visit_repository.dart # Abstract contract
│           │   └── usecases/
│           │       ├── create_visit.dart
│           │       ├── update_visit.dart
│           │       ├── delete_visit.dart
│           │       ├── get_today_visits.dart
│           │       ├── get_visit_by_id.dart
│           │       ├── sync_pending_visits.dart
│           │       ├── retry_failed_visits.dart
│           │       ├── set_sync_failure_mode.dart
│           │       └── export_visits_by_date.dart
│           └── presentation/
│               ├── bloc/
│               │   ├── visit_bloc.dart
│               │   ├── visit_event.dart
│               │   └── visit_state.dart
│               ├── screens/
│               │   ├── today_visits_screen.dart  # Home — date nav, visit list
│               │   ├── add_visit_screen.dart
│               │   └── edit_visit_screen.dart
│               ├── shared/
│               │   └── visit_outcome_selector.dart
│               └── widgets/
│                   ├── visit_card.dart            # Expandable note, edit/delete actions
│                   ├── sync_status_indicator.dart
│                   └── empty_visits_view.dart
└── test/
    └── features/visits/data/
        ├── csv_file_generator_test.dart
        ├── visit_csv_encoder_test.dart
        └── visit_repository_impl_test.dart
```

---

## Architecture

The project follows **feature-based Clean Architecture** with three layers per feature.

```
Presentation  ──►  Domain  ◄──  Data
   (BLoC)       (entities,      (SQLite, Retrofit,
                use cases,       models, repo impl)
                repository
                contract)
```

- **Presentation** — Flutter screens and `VisitBloc`. Screens dispatch events and read state; they never touch SQLite, Dio, or repository implementations directly.
- **Domain** — Framework-free. Contains the `Visit` entity, `VisitRepository` abstract interface, and nine single-purpose use cases. Nothing here imports Flutter or `sqflite`.
- **Data** — Implements the repository contract. `SqliteVisitLocalDataSource` owns the SQLite connection and broadcasts a change stream so the home screen updates in real time. `FakeVisitRemoteDataSource` is the default; swap in `RetrofitVisitRemoteDataSource` for a real backend.

**Dependency injection** is handled by `GetIt`. All dependencies are constructor-injected; `injection_container.dart` is the only file that knows about concrete types.

**State management** uses `flutter_bloc`. `VisitBloc` is a `Bloc<VisitEvent, VisitState>` registered as a factory (fresh instance per route tree). `ThemeCubit` is a `Cubit<ThemeMode>` registered as a lazy singleton.

### Offline-first guarantees

1. `createVisit` and `updateVisit` commit to SQLite **before** any network call. The local row is the source of truth.
2. A failed remote sync marks the row `Failed` — it never deletes it.
3. The visit UUID is the remote idempotency key, so retrying the same visit never creates a duplicate.
4. Date range queries use a local-calendar `start ≤ created_at < end` interval — exports include exactly the selected date regardless of timezone.

---

## Packages

| Package | Purpose |
|---|---|
| `flutter_bloc` | BLoC / Cubit state management |
| `equatable` | Value equality for entities and state |
| `get_it` | Service locator / dependency injection |
| `sqflite` | Local SQLite database |
| `path` | Cross-platform file path joining |
| `dio` | HTTP client |
| `retrofit` | Declarative REST client (code-generated) |
| `go_router` | Declarative navigation |
| `uuid` | RFC 4122 visit identifiers |
| `path_provider` | Resolves Downloads / documents directories |
| `flutter_file_dialog` | Opens the system save-file dialog so users pick/create the destination folder |
| `shared_preferences` | Persists theme preference |
| `intl` | Date / time formatting |
| `logger` | Structured diagnostic logging |
| `flutter_launcher_icons` | Generates mipmap launcher icons from `app_icon.jpg` |
| `build_runner` + `retrofit_generator` | Retrofit code generation (dev) |

---

## Connecting a real backend

By default the app uses `FakeVisitRemoteDataSource`, which simulates network latency and accepts all visits locally. To connect a real backend:

1. Set the base URL in `lib/core/network/dio_client.dart`.
2. In `lib/core/di/injection_container.dart`, change:

```dart
..registerLazySingleton<VisitRemoteDataSource>(
  () => getIt<FakeVisitRemoteDataSource>(),   // ← remove this line
)
```

to:

```dart
..registerLazySingleton<VisitRemoteDataSource>(
  () => getIt<RetrofitVisitRemoteDataSource>(), // ← use this instead
)
```

The backend must expose `POST /visits` accepting the JSON body:

```json
{
  "id": "uuid",
  "shop_name": "string",
  "outcome": "successful | notInterested | shopClosed | followUpRequired",
  "note": "string | null",
  "created_at": "ISO-8601"
}
```

---

## Sync failure demo

1. Launch the app and add a visit — it appears immediately with **Pending** status.
2. Open the ⋮ overflow menu → **Simulate sync failures**.
3. Add another visit or tap **Retry sync** — it stays in SQLite and flips to **Failed**.
4. Open the menu again → **Disable simulated failures**.
5. Tap **Retry sync** — the same UUID is retried and status changes to **Synced**.

---

## CSV export

Tap the download icon (↓) in the app bar and pick a date. The CSV is generated in app storage (no storage permission required), then the system file manager's save dialog opens — browse to any folder or create a new one, and the OS writes `visits_yyyy-MM-dd.csv` there directly.

Columns: `Visit ID, Shop Name, Outcome, Note, Visit Date, Visit Time, Sync Status`

Values with commas, quotes, or newlines are RFC-4180 escaped. Selecting a date with no visits shows a notice instead of producing an empty file.

---

## License

MIT — see [LICENSE](LICENSE) for details.
