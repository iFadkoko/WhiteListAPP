# WhiteList

WhiteList is a cross-platform productivity app for organizing events, planning tasks, and tracking focused work. It is built with Flutter and keeps your data on-device by default, with optional Supabase sync.

## Screenshots

### Calendar

![WhiteList calendar on desktop](assets/screenshots/whitelist-app-hero.png)

### Tasks and event progress

![WhiteList tasks and event progress on desktop](assets/screenshots/whitelist-app-feature-1.png)

### Mobile

![WhiteList calendar, tasks, and focus mode on mobile](assets/screenshots/whitelist-app-mobile.png)

## Features

- **Calendar:** Browse a monthly calendar, create color-coded events, and see the schedule for a selected day.
- **Tasks:** Organize tasks under events, set priorities, track completion, and switch between date-based views.
- **Focus mode:** Run timed focus and break sessions and review completed sessions.
- **Companion widgets:** Use Focus, Tasks, Schedule, and Quick Capture companions from the app. A separate native Windows companion project is included in `companion_desktop/`.
- **Local-first data:** Events, tasks, focus sessions, and preferences are stored locally. Supabase sync is optional.
- **Appearance:** Choose light or dark mode.

## Requirements

- Flutter SDK with Dart SDK `^3.11.3` (see the constraint in `pubspec.yaml`)
- For Windows: Windows desktop support enabled in Flutter and Visual Studio with the Desktop development with C++ workload
- For Android: Android Studio or Android SDK and an Android emulator or device

## Run the app

From the project directory:

```shell
flutter pub get
```

Run on Windows:

```shell
flutter run -d windows
```

Run on a connected Android device or emulator:

```shell
flutter devices
flutter run -d <device-id>
```

Run the Flutter tests:

```shell
flutter test
```

## Optional Supabase sync

The app works without a Supabase project. To enable sync:

1. Create a Supabase project.
2. Run [`supabase/migrations.sql`](supabase/migrations.sql) in the Supabase SQL Editor to create the app's tables.
3. In WhiteList, open **Settings**, enter the project URL and public anon key, test the connection, and enable sync.

Use the public anon key in the app, never a service-role key. Configure appropriate database access policies for your deployment before using real data; the migration file leaves Row Level Security disabled by default.

## Windows companion project

`companion_desktop/` contains the separate Windows WPF companion application. It communicates with the Flutter Windows app over localhost. It is source code only; this repository does not currently include a packaged portable companion release.

## Project layout

```text
lib/                    Flutter application
assets/fonts/           Bundled fonts
assets/screenshots/     README screenshots
companion_desktop/      Native Windows companion source
supabase/migrations.sql Supabase database schema
```
