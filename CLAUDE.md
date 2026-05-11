# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Common Commands
Do not `cd` if not necessary.
```bash
flutter pub get          # Install dependencies
flutter analyze          # Lint (must pass clean — no issues)
flutter run              # Run on connected device/emulator
flutter run -d windows   # Run on Windows desktop
flutter build apk        # Build Android APK
flutter test             # Run all tests
flutter test test/widget_test.dart  # Run a single test file
```

## Architecture

**State management:** `scoped_model`. A single `MedicineModel` instance is created in `_MyMedicineReminder` (main.dart) and injected via `ScopedModel<MedicineModel>`. Widgets that need to react to state changes use `ScopedModelDescendant<MedicineModel>`. Calling `model.refreshList()` triggers a rebuild by calling `notifyListeners()`.

**Data flow:**
- `MedicineModel` (models/Medicine.dart) owns both `AppDatabase` and `NotificationManager` — widgets access them via `model.getDatabase()` and `model.notificationManager`.
- `AppDatabase` (database/moor_database.dart) is a raw sqflite wrapper — no ORM. The schema is a single `medicines_table` at version 1 with no migrations defined. Adding columns requires a new `onUpgrade` handler.
- `NotificationManager` (notifications/NotificationManager.dart) initializes asynchronously from its constructor via `_init()`. Notifications use the device's local timezone (set at startup in `main()` via `flutter_timezone`). Notification IDs are the database row IDs.

**Desktop support:** On Windows/Linux/macOS, `sqfliteFfiInit()` and `databaseFactory = databaseFactoryFfi` must be called before any DB access — this happens in `main()` before `runApp`.

**Edit vs Add flow:** `AddMedicine` widget operates in two modes controlled by the optional `existingMedicine` parameter. When non-null, it pre-populates fields, calls `updateMedicine` + `removeReminder` + `showNotificationDaily` on submit instead of insert. The grid view's `onTap` opens it in edit mode; the FAB opens it in add mode.

**Delete flow:** Long-press a card to start a drag. `LongPressDraggable` fires `model.toggleIconState()` on start/end to show/hide the `DeleteIcon` overlay. Dropping on `DeleteIcon` calls `db.deleteMedicine` + `manager.removeReminder`, then shows a snackbar. The grid does not explicitly refresh after delete — the `ScopedModelDescendant` must call `model.refreshList()` for the UI to update.

**Image assets:** Medicine icons are stored as filenames in `_icons` list inside `AddMedicine` (e.g. `'pill.png'`). The full path stored in the DB is `'assets/images/<filename>'`. All 6 icon files must exist under `assets/images/` and be declared in `pubspec.yaml`.

**File naming:** All Dart files use PascalCase (e.g. `AddMedicine.dart`) — the `file_names` lint rule is disabled in `analysis_options.yaml` to accommodate this.

## Android-Specific Notes

- `SCHEDULE_EXACT_ALARM`, `POST_NOTIFICATIONS`, and `RECEIVE_BOOT_COMPLETED` permissions are declared in the manifest. `POST_NOTIFICATIONS` is also requested at runtime in `NotificationManager._init()` (required for Android 13+).
- `launchMode="singleTop"` on MainActivity means tapping a notification brings the existing activity to the foreground without creating a new instance.
- Notification scheduling survives reboots via `ScheduledNotificationBootReceiver`.
