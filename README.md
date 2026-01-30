# my_palindo_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## Background daily bill check (device-side)

This app now contains a device-side background task that checks saved customers every day at 09:00 local time and posts a local notification when a saved customer has a bill.

How it works:

- Uses `workmanager` to schedule a periodic task every 24 hours with an `initialDelay` set to the next 09:00.
- The background task calls the same API used in the app to fetch customer data and checks for common "due" fields (e.g. `due_amount`, `tagihan`, `amount_due`), then shows a local notification using `flutter_local_notifications`.

Files changed / added:

- `pubspec.yaml` — new dependencies `workmanager`, `flutter_local_notifications`
- `android/app/src/main/AndroidManifest.xml` — added permissions: `WAKE_LOCK`, `RECEIVE_BOOT_COMPLETED`
- `ios/Runner/Info.plist` — added `UIBackgroundModes` with `fetch` and notification usage description
- `lib/background_tasks.dart` — background callback and helper `performCheckNow()`
- `lib/main.dart` — initializes Workmanager + notifications and schedules the daily job
- `lib/dashboard_page.dart` — added a debug button (sync icon) to run manual check

Testing:

1. Run the app on an Android device/emulator.
2. Ensure you are logged in and have saved customers (saved_customers in `SharedPreferences`).
3. Press the top-right sync button on the dashboard to trigger an immediate manual check and verify notifications appear.
4. For testing scheduled runs, you can temporarily modify the `initialDelay` in `_scheduleDailyAt9()` to a short duration and rebuild.

Notes:

- iOS background fetch is not guaranteed to run exactly at 09:00; behavior depends on the OS.
- If you prefer server-side reliability, consider implementing cron + FCM (we discussed this earlier).
