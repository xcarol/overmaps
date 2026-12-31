# Development

## Architecture & Directory Structure

Overmaps follows a **Feature-First** + **Layered (UI / Services / Models)** architecture adapted from the official [**Flutter Guide to App Architecture**](https://docs.flutter.dev/app-architecture):

- **`lib/core/`**: Domain-agnostic shared building blocks (`services/`, `theme/`, `utils/`, `widgets/`). Must not import from `lib/features/`, `lib/l10n/`, or `lib/main.dart`.
- **`lib/features/map_overlay/`**: Dual-map overlay state (`StackedMapsModel`, `MapCameraState`, `GeoPoint`), `OverMap` wrapper over `flutter_map` + `flutter_map_vector_tiles`, sliders, `OsmAttributionBadge`, `StackedMapsScreen`, and `HomeScreen`.
- **`lib/features/places/`**: Place and GeoJSON boundary models (`Place`, `GeoBoundary`, `GeoPolygon`), `PlacesService` (Nominatim API + LRU cache), and `SearchPlaceScreen`.
- **`lib/l10n/`**: Localization source files (`app_ca.arb`, `app_es.arb`, `app_en.arb`) and generated `app_localizations*.dart` files.
- **`test/`**: Unit and widget tests mirroring the `lib/` structure.

See [STYLE_GUIDE.md](STYLE_GUIDE.md) for the strictly dark-mode design system, semantic tokens, and responsive rules.

## Flutter Installation & Prerequisites

- Install Java 17: `sudo apt install openjdk-17-jdk`
- Install Android Studio via snap: `sudo snap install android-studio --classic`
- Install Flutter following [Start building Flutter Android apps on Linux](https://docs.flutter.dev/get-started/install/linux/android)
- Add Flutter and Android `platform-tools` to your shell config (e.g. `~/.zshrc` or `~/.bashrc`):

  ```bash
  export PATH="$PATH:$HOME/workspace/devtools/flutter/bin:$HOME/workspace/android-sdk/platform-tools"
  ```

- Run `flutter doctor --android-licenses` to review and accept Android licenses.

### Linux Desktop Build Tools

```bash
sudo apt install build-essential cmake ninja-build clang pkg-config libgtk-3-dev
```

## Cartography & Geocoding (No API Keys)

Overmaps requires **no API keys** for maps or place search:

- **Vector Tiles:** `flutter_map` + `flutter_map_vector_tiles` render the dark OpenFreeMap style (`https://tiles.openfreemap.org/styles/fiord`) directly on Flutter's canvas across all platforms. A single `vt.Style` instance is loaded once in `StackedMapsScreen` and shared between both `OverMap` layers.
- **Geocoding & Boundaries:** `PlacesService` queries **Nominatim** (`/search` and `/lookup`) with `polygon_geojson=1` and an adaptive `polygon_threshold` computed from the place's geographic extent (`bboxSpan`):
  - OSM ways (`W`) and nodes (`N`) are never simplified (`polygon_threshold` omitted).
  - Places with `bboxSpan < 0.25°` omit `polygon_threshold` to preserve full boundary detail.
  - Larger relations scale linearly via `(bboxSpan / 8000.0).clamp(0.00005, 0.0008)`.
  - If `bboxSpan` is unavailable, a fallback threshold of `0.0005` is used.
  - Queries are debounced (`450 ms`) and stale responses are discarded.
  - Boundaries are cached in an in-memory LRU cache (50 entries) to minimize repeated requests.
  - Native platforms (`!kIsWeb`) send the required `User-Agent` header (`Overmaps/1.0 (https://github.com/xcarol/overmaps)`); Web omits it because browsers restrict overriding `User-Agent` on `fetch`.

## Firebase & Crashlytics

Project configuration at Firebase: [Overmaps](https://console.firebase.google.com/project/overmap-1503847389383/overview) (`overmap-1503847389383`).

Install FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
```

Login and configure platforms:

```bash
firebase login
flutterfire configure
```

Select project `overmap-1503847389383` and the configured platforms (`android`, `web`, `windows`). This generates `android/app/google-services.json` and `lib/firebase_options.dart`, which are versioned in Git (while `firebase.json` remains ignored).

- **Safe Multiplatform Startup:** `lib/main.dart` catches `UnsupportedError` when launching on platforms without Firebase options (Linux, macOS, iOS) so the app boots normally everywhere.
- **Crashlytics:** Enabled only on `!kIsWeb && Firebase.apps.isNotEmpty && (android || iOS)` with `setCrashlyticsCollectionEnabled(!kDebugMode)`. Transient network errors are routed through `ErrorService.log(...)` and are not reported as fatal crashes.

## VS Code Configuration

Example `.vscode/launch.json` configurations (no `--dart-define` keys required):

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Linux",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "flutterMode": "debug",
      "args": ["--device-id", "linux"]
    },
    {
      "name": "Web",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "args": ["--web-port", "8080", "--device-id", "chrome"]
    },
    {
      "name": "Android (Debug)",
      "request": "launch",
      "type": "dart",
      "program": "lib/main.dart",
      "flutterMode": "debug",
      "args": ["--device-id", "<DEVICE_ID>", "--track-widget-creation"]
    }
  ]
}
```

## Internationalization (l10n)

Configuration lives in `l10n.yaml` with source files in `lib/l10n/app_ca.arb`, `lib/l10n/app_es.arb`, and `lib/l10n/app_en.arb`.

Only edit the `.arb` source files, then regenerate `lib/l10n/app_localizations*.dart` using:

```bash
./flutter_tool.sh -l
```

## Shared Preferences & Local Cache

Local preferences (selected locations, zoom, bearings, rotation coupling, opacity, tools visibility, and color roles) are persisted via `PreferencesService` (`SharedPreferences`).

On Linux, local app data and cache live in:

- `~/.local/share/com.xicra.overmaps`
- `~/.cache/com.xicra.overmaps`

Clear both cleanly with `./flutter_tool.sh -w`.

## Icons & Assets

All image assets live in `assets/` at the repository root and are declared in `pubspec.yaml`.

The launcher icon source is `assets/logo-icon.png` with white adaptive background `#FFFFFF` (`flutter_launcher_icons`, Android and Web). After replacing the icon, regenerate platform icons with:

```bash
./flutter_tool.sh -a
```

## Flutter Tool Box (`./flutter_tool.sh`)

Run `./flutter_tool.sh --help` to list all options:

| Flag | Action |
| :--- | :--- |
| `--firebase-login` | Sign in to Firebase CLI |
| `--flutterfire-config` | Re-run `flutterfire configure` |
| `-l, --gen-l10n` | Regenerate localization files (`flutter gen-l10n`) |
| `-a, --build-assets` | Regenerate launcher icons (`dart run flutter_launcher_icons`) |
| `-b, --build-android` | Clean and build release Android App Bundle (`.aab`) |
| `-r, --build-release` | Clean and build release Android APK |
| `-x, --build-linux` | Build Linux desktop release |
| `--build-web` | Build Web release |
| `-i, --install-apk` | Select a connected ADB device and install the release APK |
| `-w, --wipe-cache` | Remove local Linux data/cache for `com.xicra.overmaps` |
| `-h, --help` | Show help message |

## Testing & Static Analysis

```bash
dart analyze
flutter test
```

## CI/CD & Quality Gates

Overmaps uses **GitHub Actions**, **Codacy**, **Codecov**, and **Gitleaks**:

- **`test-coverage.yml`**: Runs `dart analyze` and `flutter test --coverage` on pull requests and pushes to `master`, uploading `coverage/lcov.info` to Codecov.
- **`secret-scan.yml`**: Runs Gitleaks over the full Git history using `.gitleaks.toml` (allowlisting only the public Firebase client config files `lib/firebase_options.dart` and `android/app/google-services.json`).
- **`create-release.yml`, `android-build-publish.yml` & `web-build-publish.yml`**: Automatically create a GitHub Release, publish a signed `.aab` to Google Play Internal Testing, and deploy the Flutter Web build to `overmaps.xicra.com` via FTP when a `release/<version>` PR is merged into `master`.
- **Codacy (`.codacy.yml`)**: Static analysis excluding auto-generated localization and Flutter platform registrant files.

See [`.github/workflows/README.md`](.github/workflows/README.md) for the complete guide to GitHub Actions secrets, service account configuration, and troubleshooting.

## Application Signing and Publishing (Android)

### Automated Release Pipeline (Recommended)

1. Increment the version and build number in `pubspec.yaml` (`version: 1.0.0+X`).
2. Create a branch named `release/<version>` and open a Pull Request to `master`.
3. Once CI checks pass, merge the PR into `master`.
4. GitHub Actions automatically creates the GitHub Release, builds the signed `.aab`, uploads the `app-release-aab` artifact, and deploys it to the **Internal Testing** track on Google Play Console.

Full setup instructions and required GitHub Secrets are documented in [`.github/workflows/README.md`](.github/workflows/README.md).

### Manual Local Build & Upload

Create `android/key.properties` (never commit this file):

```properties
storePassword=<stored in Bitwarden under "Android signing">
keyPassword=<stored in Bitwarden under "Android signing">
keyAlias=upload
storeFile=/home/xcarol/workspace/overmaps/upload-keystore.jks
```

1. Increment the build number in `pubspec.yaml` (`version: 1.0.0+X`).
2. Build the release bundle:

   ```bash
   ./flutter_tool.sh -b
   ```

3. Upload `build/app/outputs/bundle/release/app-release.aab` in [Google Play Console](https://play.google.com/console/u/0/developers/5602401961225582177/app/4974805149532825109/app-dashboard).

## Troubleshooting

### Neverending builds or Gradle stuck (low CPU usage)

Usually caused by a corrupted Gradle Kotlin DSL cache freezing the daemon. Run the safe cleanup script (stops daemons, removes only `~/.gradle/caches/*/kotlin-dsl` and `android/.gradle`, and rebuilds):

```bash
./clean-gradle.sh
```

### `flutter doctor` cannot run `adb` / `ANDROID_HOME` not picked up in VS Code

1. Ensure `ANDROID_HOME` and `platform-tools` are exported in your shell profile.
2. Add `ANDROID_HOME` to VS Code settings if the integrated terminal does not inherit it:

   ```json
   {
     "terminal.integrated.env.linux": {
       "ANDROID_HOME": "/home/xcarol/workspace/android-sdk"
     }
   }
   ```

3. Restart VS Code and run `flutter doctor` again. If device detection still stalls, run `flutter clean && flutter pub get`.

### `adb devices`: `Access denied (insufficient permissions)` on Linux

1. Check your device vendor ID with `lsusb` (e.g. `ID 18d1:4ee2` → vendor `18d1`).
2. Create or edit `/etc/udev/rules.d/51-android-usb.rules`:

   ```text
   SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0666", GROUP="plugdev"
   ```

   *(Replace `18d1` with your device's vendor ID, or add lines for other vendors.)*

3. Set read permissions, reload `udev`, add your user to `plugdev` if needed, and restart `adb`:

   ```bash
   sudo chmod a+r /etc/udev/rules.d/51-android-usb.rules
   sudo udevadm control --reload-rules
   sudo udevadm trigger
   sudo usermod -aG plugdev "$USER"
   adb kill-server
   adb start-server
   adb devices
   ```

   Log out and back in if you were just added to `plugdev`.

### `INSTALL_FAILED_USER_RESTRICTED: Install canceled by user`

1. On the Android device, enable **Developer options → USB debugging** and (if present, e.g. Xiaomi/MIUI/HyperOS) **Install via USB**.
2. If it persists, tap **Revoke USB debugging authorizations**, reconnect the cable, and re-authorize the computer.
3. Restart `adb` and uninstall any conflicting previous build:

   ```bash
   adb kill-server
   adb start-server
   adb uninstall com.xicra.overmaps
   ```
