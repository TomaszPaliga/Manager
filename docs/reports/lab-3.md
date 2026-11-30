# Lab 3 report

> DRAFT. Replace every line marked TODO before tagging `lab-3`.

## Done

- go_router with every screen in `lib/router.dart`, path parameter
  `/transactions/:id`, no `Navigator.push` in the app code.
- Three tabs (Dashboard, Transactions, Budgets) in a `StatefulShellRoute`, each
  keeps its own stack.
- Remote data from our own API (`server/serve.dart`): transactions and budgets.
- Login checked by the server, token in `flutter_secure_storage`, router
  redirect to `/login` when signed out, session kept after a restart.
- Local data in shared_preferences: cache of the last response and the theme
  setting (Settings screen).
- Offline: cached data with an offline banner, error with Retry if nothing was
  ever loaded.
- Service layer (`data/services/`) separate from repositories; `ui/` never calls
  HTTP or plugins.
- Server address from `--dart-define`, passwords only in the ignored
  `server/users.json`.
- Tests for the data layer with `MockClient`, router redirect tests and a
  navigation test through the real router.

## Who did what

TODO: each member, what they owned, links to their pull requests.

| Member | Part | Pull requests |
| ------ | ---- | ------------- |
| TODO   | TODO | TODO          |
| TODO   | TODO | TODO          |

## Screenshots

TODO:

- Transactions online: TODO
- Transactions offline (stop the server, pull to refresh): TODO
- Start screen signed out (login): TODO
- Start screen signed in (dashboard): TODO

## Test results

TODO: paste the summary line of `flutter test`.

## Problems

TODO

## Scope changes

TODO

## Plan

TODO: device feature for Lab 4 (camera, location, notifications, sensors…).
Issues moved from Lab 3 to Lab 4.
