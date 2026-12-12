# Movie Explorer

Flutter final project - a movies and series app that uses the TMDB API.

## Idea

The app shows the trending movies and series of the week, lets the user search
the whole TMDB library, opens a details page for any title, and keeps a
favorites list and a small profile form on the device.

## Screens

| Login | Sign up | Onboarding |
| --- | --- | --- |
| ![Login](screenshots/login.png) | ![Sign up](screenshots/signup.png) | ![Onboarding](screenshots/onboarding.png) |

| Home | Details | Favorites | Profile |
| --- | --- | --- | --- |
| ![Home](screenshots/home.png) | ![Details](screenshots/details.png) | ![Favorites](screenshots/favorites.png) | ![Profile](screenshots/profile.png) |

## Features

- 8 screens: setup, onboarding, login, sign up, home, details, favorites,
  profile.
- Local accounts: sign up (name, email, password, confirm password), login
  with a list of the accounts saved on the device, and logout from the
  profile screen. The password is never stored: every account gets a random
  salt and only the SHA-256 hash of salt + password is saved.
- The favorites and the profile data belong to the logged in account
  (`favorites_<email>`, `profile_<email>` in `shared_preferences`).
- `go_router` with a `ShellRoute` (bottom navigation), a details route that
  takes the id in the path and the whole item in `extra`, and a `redirect`
  route guard in three steps: the setup screen while the API key is empty,
  then the onboarding screen, then the login screen. Logging in or out moves
  the user to the right screen by itself.
- `dio` inside `TmdbService` (never inside a widget). Model classes with
  `fromJson`.
- Pagination: the next page loads automatically when the grid is close to the
  bottom.
- Loading, error and empty states on the home, details and favorites screens.
  `DioException` is mapped to a clear Arabic message, and every error state has
  a retry button.
- `shared_preferences` keeps the accounts, the session, the favorites, the
  profile form and the onboarding flag, so they are still there after closing
  the app.
- `ThemeData` in `lib/core/app_theme.dart` (colors, text styles, buttons,
  cards, inputs, navigation bar). No colors are hardcoded inside the widgets.
- Local images with `Image.asset`: the app logo, the poster placeholder and
  the empty state image (`assets/images/`).
- Form with `Form`, `TextFormField` and `GlobalKey<FormState>` on the profile
  screen, with Arabic validation messages.

## Packages

| Package | Why |
| --- | --- |
| `go_router` | Declarative navigation, deep links, and the `redirect` route guard. |
| `dio` | HTTP client with timeouts and typed errors (`DioException`). |
| `flutter_riverpod` | State management: `Provider`, `NotifierProvider`, `AsyncNotifierProvider` and `FutureProvider`. |
| `shared_preferences` | Small local storage: favorites, profile, onboarding flag. |
| `crypto` | SHA-256 hash of the password (with a per-account salt). |
| `flutter_localizations` | Arabic locale so the app runs right-to-left with Arabic Material texts. |

## State management

I used `flutter_riverpod` because it keeps the business logic outside the
widgets and does not need a `BuildContext`.

- `lib/services/` has the classes that talk to TMDB and to
  `shared_preferences`. They know nothing about widgets.
- `lib/providers/` exposes that work to the UI:
  - `mediaListProvider` (`AsyncNotifierProvider`) holds the home list: the
    selected tab, the search text, the current page and `loadMore()`.
  - `mediaDetailProvider` (`FutureProvider.family`) loads one details page and
    caches it while the screen is open.
  - `favoritesProvider` and `profileProvider` (`NotifierProvider`) read from
    `shared_preferences` and write back on every change. They watch the email
    of the logged in account, so every account has its own favorites and
    profile.
  - `authProvider` (`NotifierProvider<AuthNotifier, AuthState>`) holds the
    saved accounts and the current session. `signUp`, `signIn` and `signOut`
    are the only places that change it.
  - `onboardingDoneProvider` (`NotifierProvider`) is what the router guard
    reads.
- The screens only watch the providers and draw the result:
  `AsyncValue.when(data: ..., loading: ..., error: ...)`.

## How to run

1. `flutter pub get`
2. Get a free API key from themoviedb.org (Settings -> API) and put it in
   `lib/core/api_config.dart`:

   ```dart
   const String tmdbApiKey = 'YOUR_KEY_HERE';
   ```

3. `flutter run` (or `flutter run -d chrome`).

While the key is empty the app opens a setup screen that explains these steps.

## Project structure

```
lib/
  main.dart              starts the app, loads shared_preferences, creates ProviderScope
  app.dart               MaterialApp.router + theme + Arabic locale
  core/                  api_config, api_exception, app_theme
  models/                Account, MediaItem, MediaDetail, MediaPage, MediaListState, Profile
  services/              dio_client, tmdb_service, auth_service, favorites_service, profile_service
  providers/             app_providers, auth, media_list, media_detail, favorites, profile, onboarding
  router/                app_routes, app_router (go_router + route guard)
  screens/               setup, onboarding, login, signup, home, details, favorites, profile
  widgets/               app_shell, media_card, poster_image, state_views
  utils/                 validators
```

## Tests

```
flutter test
```

37 tests: the validators (name, email, age, password, confirm password),
`MediaItem.fromJson` / `toJson`, `TmdbService` (with a fake HTTP adapter,
including the 401 and 500 messages), the profile form, the login screen
(empty messages, saved account list, wrong password), the auth store
(sign up, hashing, duplicate email, wrong password, sign out, per-account
favorites), and the retry button.

## Note about the API key

`lib/core/api_config.dart` is committed with an empty key on purpose. Keep your
own key in your local copy only, and do not push it to a public repository.
