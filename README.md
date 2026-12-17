# Where Is My Bus

Where Is My Bus is a Flutter bus-tracking and journey-planning app for Karnataka commuters. It combines a KSRTC-inspired interface with route search, stop autocomplete, live location, maps, profile tools, multilingual labels, and a persistent Gandaberunda background mark.

## Features

- Splash/onboarding experience with the Gandaberunda symbol preserved in the background.
- Search with empty From/To fields and autocomplete for express stops and major flyover/interchange points.
- Local KSRTC route catalog with intermediate-stop timelines, including Kempegowda Bus Station/Majestic to Tumakuru.
- Google Maps view with route markers, route lines, traffic display, and live device-location updates.
- English, Kannada, and Hindi language selection with translated interface labels.
- Time-aware greeting: Good Morning, Good Afternoon, or Good Evening.
- Persistent login identity, profile editing, tickets, bus pass, history, settings, help, and payment preferences.
- PhonePe and Google Pay options in the payment-method flow.
- Black-and-white bottom navigation and an iPhone-style system font stack.
- SOS floating actions removed from the current interface.

## Requirements

- Flutter SDK compatible with Dart `^3.12.2`
- Android Studio or Xcode
- Android device/emulator or iOS simulator/device
- Google Maps API configuration for map tiles and location features

## Run locally

Run commands from the Flutter project directory:

```bash
cd "/Users/sriharshan/WHERE IS BUS/where_is_my_bus"
flutter pub get
flutter run
```

Check the project with:

```bash
flutter analyze
```

## Build a release APK

```bash
cd "/Users/sriharshan/WHERE IS BUS/where_is_my_bus"
flutter build apk --release
```

The generated APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

Install it with Android Debug Bridge:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

If `adb` is not found, install Android SDK Platform Tools and add its `platform-tools` directory to your shell `PATH`.

## Google Maps and location setup

The app uses `google_maps_flutter` and `geolocator`. Add a Google Maps API key to the Android and iOS platform configuration before distributing a build. Location permissions are declared for Android and iOS; users must still grant location access at runtime.

## Project structure

- `lib/ui.dart` — screens, theme, route catalog, maps, localization, and reusable widgets.
- `lib/app.dart` — public app export.
- `assets/images/ksrtc-logo.png` — KSRTC branding asset.
- `android/` and `ios/` — platform configuration and permissions.
- `test/` — widget and behavior tests.

## Route data

The current local catalog includes the seeded Kempegowda Bus Station/Majestic–Tumakuru route and its intermediate stops. It is structured for adding more KSRTC corridors. For complete Karnataka-wide coverage, connect the catalog to an official KSRTC feed or maintained backend instead of relying only on local seed data.

## License

This is currently an unpublished private Flutter application (`publish_to: none`). Add the appropriate license before public redistribution.
