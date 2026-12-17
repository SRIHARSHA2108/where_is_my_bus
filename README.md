# 🚌 Where Is My Bus

See it. Track it. Reach it.

Where Is My Bus is a Flutter-based bus tracking and journey-planning application for Karnataka commuters. It combines a friendly passenger experience with KSRTC route search, intermediate-stop timelines, Google Maps, live device location, multilingual labels, profile tools, and a persistent Gandaberunda visual identity.

Flutter Android iOS Google Maps KSRTC

## Context and value proposition

Bus travel can be difficult when route information, stop names, live location, and ticket details are spread across different places. Where Is My Bus brings the core journey workflow into one mobile app: choose a starting point, choose a destination, inspect the route stops, and follow the journey on a map.

Target users: daily commuters, students, visitors, and KSRTC passengers travelling across Karnataka.

Core value: make bus travel easier to understand before and during a journey, without forcing the passenger to remember every intermediate stop.

## Implemented capabilities

- Splash and onboarding screens with the Gandaberunda symbol retained in the background.
- Login and sign-up flows with the signed-in user's name shown across the app.
- Empty From and To fields with autocomplete suggestions for express stops and major flyover/interchange points.
- KSRTC route catalog with intermediate-stop timelines, including Kempegowda Bus Station/Majestic to Tumakuru.
- Search-result cards that open a complete stop-by-stop route details view.
- Google Maps integration with route markers, polylines, traffic display, and a recenter control.
- Real device location using `geolocator`, with runtime permission handling and live position updates.
- English, Kannada, and Hindi language selection for supported interface labels.
- Time-aware dashboard greeting: Good Morning, Good Afternoon, or Good Evening.
- Profile area with editable identity, tickets, bus pass, travel history, settings, and help.
- Payment preference selection for Google Pay and PhonePe.
- Black-and-white bottom navigation with an iPhone-style system font stack.
- SOS floating actions removed from the current interface.

## Demo experience

| Area | Experience |
| --- | --- |
| First launch | Splash and onboarding flow with Gandaberunda background branding |
| Home | Time-aware greeting, route search, recent routes, and quick actions |
| Search | Express-stop and flyover autocomplete, route filters, and bus results |
| Route details | Intermediate stop timeline with estimated times |
| Live tracking | Google Map, route line, traffic, markers, and current location |
| Profile | Tickets, pass, payment preferences, travel history, settings, and support |

## Architecture and system design

The app is a Flutter Material 3 application. The main UI layer is organized around reusable widgets and screen components in `lib/ui.dart`, with `lib/app.dart` exposing the app entrypoint. Shared preferences persist the user's profile, language, payment choice, and settings on the device.

| Boundary | Responsibility |
| --- | --- |
| `lib/ui.dart` | Screens, reusable widgets, theme, localization, route catalog, and map UI |
| `KsrtcRouteCatalog` | Normalized stop search, aliases, route slicing, and intermediate-stop data |
| `MapPanel` | Google Maps rendering, markers, polylines, traffic, and live location |
| `LanguageStore` | English, Kannada, and Hindi selection persistence |
| `SharedPreferences` | Local profile, settings, identity, and payment preference storage |
| `android/`, `ios/` | Platform permissions and Google Maps configuration |

### Architecture diagram

```mermaid
flowchart LR
    Passenger[Passenger]
    Flutter[Flutter application]

    subgraph UI[Presentation layer]
        Splash[Splash and onboarding]
        Auth[Login and sign-up]
        Home[Dashboard and search]
        Results[Bus results]
        Details[Route details]
        Profile[Profile and payments]
        Map[Live map and tracking]
    end

    subgraph Domain[Application services]
        Catalog[KsrtcRouteCatalog<br/>stop search and route slicing]
        Language[LanguageStore<br/>English Kannada Hindi]
        Preferences[SharedPreferences<br/>profile settings and payments]
    end

    subgraph Device[Device and platform services]
        GoogleMaps[Google Maps SDK]
        GPS[Geolocator and GPS]
        Launcher[Phone and external actions]
        AndroidIOS[Android and iOS permissions]
    end

    Passenger --> Flutter
    Flutter --> Splash
    Splash --> Auth
    Auth --> Home
    Home --> Catalog
    Catalog --> Results
    Results --> Details
    Home --> Map
    Home --> Profile
    Auth --> Preferences
    Profile --> Preferences
    UI --> Language
    Map --> GoogleMaps
    Map --> GPS
    Profile --> Launcher
    AndroidIOS --> GoogleMaps
    AndroidIOS --> GPS
```

## End-to-end journey flow

1. The passenger opens the app and sees the splash/onboarding experience.
2. The passenger signs in or creates an account.
3. The dashboard shows a time-aware greeting and empty From/To search fields.
4. Typing a stop name opens matching express or flyover suggestions.
5. Selecting both locations opens bus results.
6. Selecting a result opens the route timeline with intermediate stops.
7. Live tracking opens the map and can follow the device's current location after permission is granted.

## Technology stack

| Layer | Technology |
| --- | --- |
| UI | Flutter, Dart, Material 3 |
| Maps | `google_maps_flutter` |
| Location | `geolocator` |
| Local persistence | `shared_preferences` |
| External actions | `url_launcher` |
| Icons | Material Icons and Cupertino Icons |
| Platforms | Android, iOS, web, macOS, Windows, Linux project targets |

## Installation

### Prerequisites

- Flutter SDK compatible with Dart `^3.12.2`.
- Android Studio and Android SDK for Android builds, or Xcode for iOS builds.
- A connected device/emulator or simulator.
- A Google Maps API key configured for the target platform.

### Reproducible setup

```bash
git clone https://github.com/SRIHARSHA2108/where_is_my_bus.git
cd where_is_my_bus
flutter pub get
flutter run
```

Run static analysis:

```bash
flutter analyze
```

If the terminal says `No pubspec.yaml file found`, run the commands from the directory containing `pubspec.yaml`, not from the parent `WHERE IS BUS` folder.

## Release APK

```bash
flutter build apk --release
```

The APK is generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Install it on a connected Android device:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

If `adb` is not found, install Android SDK Platform Tools and add its `platform-tools` directory to your shell `PATH`.

## Google Maps and live location setup

The app uses `google_maps_flutter` for map rendering and `geolocator` for live device location. Add a Google Maps API key to the platform configuration before distributing a build. Android and iOS location permissions are declared in the project; the passenger must still grant location access at runtime.

For production use, restrict the API key by application identifier and platform, enable only the required Maps SDKs, and avoid committing private service credentials.

## Route data

The current local catalog is seeded with the Kempegowda Bus Station/Majestic–Tumakuru corridor and its intermediate stops. Stop-name normalization supports common aliases such as Majestic, Kempegowda, Tumkur, and Tumakuru. The catalog is intentionally structured so additional KSRTC corridors can be added without changing the search UI.

For complete Karnataka-wide coverage, replace or extend the local seed data with an official KSRTC feed or a maintained backend. The local catalog is not a live timetable or a guarantee of current service availability.

## Project structure

```text
where_is_my_bus/
├── android/                 # Android app, permissions, and Gradle configuration
├── assets/images/           # KSRTC and app visual assets
├── ios/                     # iOS app and location configuration
├── lib/
│   ├── app.dart             # Public app export
│   ├── main.dart            # Flutter entrypoint
│   ├── ui.dart              # Screens, widgets, theme, maps, catalog, localization
│   └── screens/              # Supporting screen files
├── test/                    # Widget and behavior tests
├── pubspec.yaml             # Flutter dependencies and assets
└── README.md
```

## Developer commands

```bash
flutter pub get          # Install dependencies
flutter run              # Start a debug build
flutter analyze          # Run Dart/Flutter static analysis
flutter test             # Run the test suite when test dependencies are available
flutter build apk --release  # Build the Android release APK
```

## Known limitations

| Area | Current boundary |
| --- | --- |
| Route coverage | The checked-in catalog is seeded and is not yet every KSRTC route in Karnataka |
| Timetables | Display times are route-detail estimates, not a live KSRTC timetable feed |
| Maps | A valid Google Maps API key and platform setup are required for full map rendering |
| Location | Live tracking depends on device permissions, location services, and GPS availability |
| Payments | Google Pay and PhonePe are selectable preferences; this is not a payment-gateway integration |
| Authentication | Profile login is local app behavior and is not yet connected to a production identity provider |
| Notifications | Alert screens are UI workflows; push notification delivery needs a backend integration |

## Reliability and security notes

Do not commit Google service credentials, signing keys, passwords, or user data. Restrict Maps API keys by platform and application identifier. Validate route data against an official source before using the app for operational passenger information. Review Android/iOS permission behavior on physical devices before release.

## Contributions

Contributions are welcome through focused branches and pull requests:

- Keep changes scoped and explain the user-visible behavior.
- Run `flutter analyze` before opening a pull request.
- Update this README when a workflow or setup requirement changes.
- Never commit credentials, generated build output, or private user data.

## License

This repository is currently an unpublished private Flutter application (`publish_to: none`). No open-source license has been declared yet; reuse and redistribution require permission from the repository owner.

Built to make Karnataka bus travel clearer, calmer, and easier to follow.
