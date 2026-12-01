# Manager

[![CI](https://github.com/TomaszPaliga/Manager/actions/workflows/ci.yml/badge.svg)](https://github.com/TomaszPaliga/Manager/actions/workflows/ci.yml)

A multiplatform Flutter app for tracking personal finances: log in, see your
balance, record income and expenses, keep a photo of the receipt with each
transaction, and compare spending with your budgets. It is meant for students
and anyone who wants a simple overview of where their money goes, without
connecting a bank account. In English, with a switch to Polish on the login
screen.

| Dashboard | Transactions | Details with receipt | Budgets | Polish |
| --------- | ------------ | -------------------- | ------- | ------ |
| ![Dashboard](docs/screenshots/dashboard.png) | ![Transactions](docs/screenshots/transactions.png) | ![Details](docs/screenshots/details.png) | ![Budgets](docs/screenshots/budgets.png) | ![Polish](docs/screenshots/polish.png) |

## Download

Version 1.0.0 is on the [Releases page](https://github.com/TomaszPaliga/Manager/releases/tag/v1.0.0):

- `manager-v1.0.0-demo.apk` works on its own with sample data, log in with
  `demo` / `demo123`.
- `manager-v1.0.0.apk` talks to the API on the computer that runs the Android
  emulator (`dart run server/serve.dart`, see below).

The APKs are signed with the debug key, which is fine for this course but not
for Google Play.

## How to run

**Requirements:** Flutter (stable, Dart 3.13 or newer), for Android also
Android Studio with an emulator. On Windows, Developer Mode must be on
(plugins need symlinks), and `flutter run -d windows` needs the C++ ATL
component from Visual Studio for `flutter_secure_storage`.

After cloning, once:

```
flutter pub get
dart run flutter_launcher_icons
```

`flutter pub get` also generates the translations in `lib/l10n/`.

**From VS Code:** pick a device in the bottom right corner, open Run and Debug
and choose one of the configurations from `.vscode/launch.json`, then press F5:

- `Manager + API` starts the API and then the app (Windows, Chrome).
- `Manager + API (Android emulator)` does the same with the emulator address.
- `Manager (fake data, no server)` runs only the app on fake data.

The API keeps running in its own terminal tab after you stop the app, so the
next F5 is faster.

**From the terminal** you need two terminals in the project folder: one for
the API, one for the app.

**1. Start the API** (plain Dart, no extra packages):

```
dart run server/serve.dart
```

It listens on `http://127.0.0.1:8080`. Users come from `server/users.json`; if
that file doesn't exist the server uses `server/users.example.json`, which has
two test accounts: `demo` / `demo123` and `partner` / `partner123`. To use your
own passwords, copy the example to `server/users.json` (it is in `.gitignore`).

**2. Start the app:**

```
flutter pub get
flutter run -d windows
flutter run -d chrome
flutter run -d emulator-5554 --dart-define=MANAGER_API=http://10.0.2.2:8080
```

On the Android emulator the computer is `10.0.2.2`, not `localhost`, so the
address has to be passed with `--dart-define`. The default is
`http://127.0.0.1:8080`, which works for Windows and Chrome.

**Without the server:** `flutter run --dart-define=FAKE_DATA=true` uses the fake
repositories from Lab 2 (log in with `demo` / `demo123`). They wait 0.8 s and
fail on purpose in 10–20% of requests.

Run the checks with:

```
flutter analyze
flutter test
```

The tests need neither the server nor a device.

## Routes

All routes are in `lib/router.dart` (go_router). Signed out, every URL
redirects to `/login` and returns to the requested page after login.

| URL                       | Screen                              | Tab          |
| ------------------------- | ----------------------------------- | ------------ |
| `/login`                  | Login                               | –            |
| `/`                       | redirects to `/dashboard`           | –            |
| `/dashboard`              | Dashboard (balance, recent)         | Dashboard    |
| `/dashboard/settings`     | Settings (theme, account, log out)  | Dashboard    |
| `/transactions`           | Transaction list                    | Transactions |
| `/transactions/new`       | New transaction form                | Transactions |
| `/transactions/:id`       | Transaction details                 | Transactions |
| `/transactions/:id/edit`  | Edit transaction form               | Transactions |
| `/budgets`                | Budgets                             | Budgets      |

The three tabs are a `StatefulShellRoute`, so each tab keeps its own stack:
open a transaction, switch to Budgets and back, and the transaction is still
open. Detail and edit screens get only the id from the URL, so a browser reload
or a direct link works too.

## Data

- **Server:** transactions (read, add, edit, delete), budgets (read) and
  receipt photos (read, upload) come from our own API in `server/serve.dart`. It keeps data in memory, so it
  resets when the server stops.
- **Login:** the server checks the password and returns a token. The app keeps
  the token in `flutter_secure_storage` (not in shared_preferences) and sends
  it with every request. If the server rejects the token, the app goes back to
  the login screen.
- **On the device (shared_preferences):** the last successful response for
  transactions and budgets (the cache), the signed-in user's name, and the
  theme setting. The cache and user are removed on logout; the theme stays.
- **Without a network:** if the app has loaded data before, it shows the saved
  copy with an offline banner; pull down to try again. If it never loaded
  anything, the screen shows the error with Retry. Adding, editing and
  deleting need the network and show an error offline.

No passwords or keys are in the code: the server address comes from
`--dart-define`, and real user passwords go in the ignored `server/users.json`.

## Device feature: receipt photos

On the details screen of a transaction you can **take a photo** of the
receipt or **choose one from the gallery**. The photo is resized in the app
and stored on the server next to the transaction, so it works the same on a
phone and in the browser.

- **Plugin:** `image_picker`, used only in
  `lib/data/services/image_picker_photo_service.dart`. Everything else talks
  to the `PhotoService` interface, tests use `FakePhotoService`.
- **Permissions:** asked only when you tap one of the two buttons, never at
  start-up. iOS shows the texts from `NSCameraUsageDescription` and
  `NSPhotoLibraryUsageDescription` in `ios/Runner/Info.plist`. On Android
  the system camera app and the photo picker are used, so no extra permission
  is needed.
- **Denied or no camera:** every outcome is a value (`PhotoPicked`,
  `PhotoCancelled`, `PhotoDenied`, `PhotoUnavailable`). Denied and
  unavailable show a message, the rest of the app keeps working.
- **Offline:** an existing receipt can't be loaded and a new one can't be
  saved; the screen says so and offers Retry.

## Languages and accessibility

- English and Polish, from `lib/l10n/app_en.arb` and `app_pl.arb`. The app
  starts in English; the EN / PL switch in the top corner of the login screen
  (and in Settings) changes the language at once and is remembered on the
  device. Plural forms are handled ("1 transakcja",
  "3 transakcje", "5 transakcji"). View models hold no text, screens choose
  the translated message.
- Every icon button has a tooltip, decorative icons are hidden from screen
  readers, titles are marked as headings, tap targets are at least 48×48 and
  the income/expense colours pass the contrast check. Layouts are tested at
  200% text size.

## Tests and CI

```
flutter test
```

About 100 tests, none needs a device, the server or a network:

- **Unit:** view models (including failure paths), models and JSON parsing,
  validators, translations, the router redirect, the HTTP service with
  `MockClient`, repositories with cache and login, and the mapping of every
  camera/gallery outcome.
- **Widget:** every main screen in loading, empty, error and loaded state,
  the form, navigation through the real router, shared state, offline banner,
  receipt photos with a denied permission.
- **Accessibility:** `meetsGuideline` for tap targets, labels and contrast on
  the login and transaction screens, plus 200% text size.

GitHub Actions (`.github/workflows/ci.yml`) checks formatting, runs
`flutter analyze` and `flutter test` on every pull request. On `main` it also
builds both release APKs and attaches them to the run as an artifact.

## Architecture

```
lib/
├── main.dart              composition root: real or fake repositories
├── router.dart            all routes and URLs, login redirect
├── l10n/                  app_en.arb, app_pl.arb (+ generated code)
├── domain/
│   ├── exceptions.dart
│   └── models/            Transaction, Budget, AppUser, ThemePreference,
│                          PhotoResult, fromJson / toJson
├── data/
│   ├── services/          ManagerApi (HTTP), LocalStore (shared_preferences),
│   │                      TokenStore (flutter_secure_storage),
│   │                      PhotoService (image_picker)
│   └── repositories/      interfaces, Api* and Fake* implementations
└── ui/
    ├── app.dart           MaterialApp.router and the theme
    ├── home_shell.dart    bottom navigation around the tabs
    ├── core/              formatters, icons, shared widgets, offline banner
    ├── auth/              AuthViewModel, login screen
    ├── dashboard/         dashboard screen
    ├── transactions/      TransactionsViewModel, list, details, form
    ├── budgets/           BudgetsViewModel, budgets screen
    ├── receipts/          ReceiptsViewModel, receipt section
    └── settings/          SettingsViewModel, settings screen
server/
├── serve.dart             local API (dart:io)
└── users.example.json     test accounts
```

Data flows one way, from service to repository to view model to screen; events
flow back from a tap on a screen, through a view model method, to the
repository. Services know HTTP and storage and nothing about models. The
repositories decide what to do when the network fails (use the cache) and turn
JSON into models. Screens and view models never import `http`,
`shared_preferences`, `flutter_secure_storage` or `image_picker`.

**State management: provider + ChangeNotifier.** It is the approach used in the
lab example, it needs little code, and it keeps view models plain Dart classes
that can be tested without an emulator. Our app has a small amount of shared
state, so the extra structure of BLoC or Riverpod would not pay off yet.

View models depend only on the repository interfaces. Screens import nothing
from `data/`, and `main.dart` is the only file that knows the concrete
classes.

### Shared state

There is one `TransactionsViewModel` for the whole app. A transaction added or
edited in the form appears at once on the dashboard (balance, recent list), in
the transaction list, in the details and in the budget bars.

### Repositories

| Interface               | Provides                                        | Implementations                                          |
| ----------------------- | ----------------------------------------------- | -------------------------------------------------------- |
| `AuthRepository`        | Logging in and out, restoring the last session  | `ApiAuthRepository`, `FakeAuthRepository`                |
| `TransactionRepository` | Reading, adding, editing, deleting transactions | `ApiTransactionRepository`, `FakeTransactionRepository`  |
| `BudgetRepository`      | Reading spending limits per category            | `ApiBudgetRepository`, `FakeBudgetRepository`            |
| `SettingsRepository`    | The theme setting, stored on the device         | `LocalSettingsRepository`, `InMemorySettingsRepository`  |
| `ReceiptRepository`     | Receipt photos of transactions                  | `ApiReceiptRepository`, `InMemoryReceiptRepository`      |

## Team

TODO: names, and who was responsible for what, agreed by both of you.

| Member | Responsible for |
| ------ | --------------- |
| Tomasz Paliga | TODO |
| TODO | TODO |
