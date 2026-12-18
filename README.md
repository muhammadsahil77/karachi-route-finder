# Karachi Route Finder (Flutter starter)

A bilingual (English/Urdu) Android app starter containing the first four supplied bus routes.

## Included
- Search bus routes by bus number, stop name, start or destination.
- English/Urdu interface toggle.
- Route detail pages with ordered stop lists.
- Route data stored separately in `assets/routes.json` so new routes can be added without rewriting UI code.

## Build requirements
Install Flutter SDK and Android Studio, then from this folder run:

```bash
flutter pub get
flutter run
```

To create a Play Store bundle:

```bash
flutter build appbundle --release
```

The generated bundle is normally at `build/app/outputs/bundle/release/app-release.aab`.

## Updating bus routes
Edit `assets/routes.json` and add another object to the `routes` array. Keep each route's `bus_number`, `starting_point`, `ending_point`, and ordered `stops` array. Urdu names can be supplied using `name_ur`, `starting_point_ur`, and `ending_point_ur`.

## Important limitations of this first build
- This is a local-data prototype; Firebase sync, maps, location pins, ads, route directions, and Play Store signing are not configured yet.
- Some existing records have only English or only Urdu names because the source material did not provide both. Missing translations are displayed using the available name rather than guessed.
- The app does not claim live bus tracking or live arrival times.
