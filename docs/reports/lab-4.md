# Lab 4 report

> DRAFT. Replace every line marked TODO before tagging `v1.0.0`.

## Done

- Device feature: receipt photo for a transaction, taken with the camera or
  picked from the gallery (`image_picker`). Wrapped in `PhotoService` with
  `FakePhotoService` for tests, its own `ReceiptsViewModel`, photos stored on
  the server (`PUT/GET /transactions/:id/receipt`).
- Permissions asked only on tap, usage descriptions in `Info.plist`; denied,
  cancelled and "no camera" each have a message and the app keeps working.
- English and Polish from ARB files, including plural forms. English by
  default, EN / PL switch on the login screen and in Settings. View models and
  validators no longer hold user-facing text.
- Accessibility: tooltips, headings, decorative icons hidden from screen
  readers, 48×48 tap targets, darker income/expense colours for contrast,
  layouts checked at 200% text size, guideline tests.
- CI on every pull request (format, analyze, tests) and APK builds on `main`.
- Release: version 1.0.0+1, app name "Manager", app icon, release network
  config for the local API.

## Who did what

| Member | Part | Pull requests |
| ------ | ---- | ------------- |
| TODO   | TODO | TODO          |
| TODO   | TODO | TODO          |

## Screenshots

TODO:

- Receipt photo on the details screen: TODO
- Permission denied message: TODO
- One screen in Polish: TODO

## Test results

TODO: paste the summary line of `flutter test`.

## Problems

TODO

## Scope changes

TODO

## Plan

The project is finished with v1.0.0. TODO: anything left for later.
