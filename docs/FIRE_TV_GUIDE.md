# TALES MANOR — Fire TV Guide

## What was added

| Area | File |
|---|---|
| TV detection (Fire TV `AFT*`, Android TV, leanback) | `lib/core/tv.dart` |
| Adaptive metrics (TV-safe margins, 1.15× type, grid columns) | `lib/core/tv_style.dart` |
| D-pad shortcuts, BACK handling, focus memory, `TvFocusable` | `lib/core/tv_focus.dart` |
| Focusable story cards, buttons, chips | `lib/widgets/tv_story_card.dart` |
| TV navigation rail | `lib/screens/main_shell.dart` |
| Manifest: leanback, optional touchscreen, TV banner, LEANBACK_LAUNCHER | `android/app/src/main/AndroidManifest.xml` |
| Native TV detection + keep-screen-on | `android/app/src/main/kotlin/com/talesmanor/app/MainActivity.kt` |
| TV banner 1280×720 | `android/app/src/main/res/drawable/tv_banner.png` |

## Remote key mapping

| Remote key | Android keycode | Flutter key | Action |
|---|---|---|---|
| Up / Down / Left / Right | `DPAD_UP/DOWN/LEFT/RIGHT` | `arrowUp/Down/Left/Right` | Move focus; in reader: scroll / change chapter |
| Select / OK / Center | `DPAD_CENTER` | `select` | Activate focused element |
| Enter | `ENTER` | `enter` | Activate focused element |
| Back | `BACK` | `escape` / `goBack` | Close dialog/sheet, then pop screen |
| Play/Pause | `MEDIA_PLAY_PAUSE` | `mediaPlayPause` | Toggle reader top bar |

## Build

```bash
flutter pub get
flutter test
flutter build apk --release     # or --debug
```

The APK is written to `build/app/outputs/flutter-apk/`.

## Install on Fire TV

1. Enable **Developer Options** on the Fire TV (Settings → My Fire TV → About → tap the device name 7 times).
2. Enable **Apps from Unknown Sources** for the installer you use.
3. Install via ADB:
   ```bash
   adb connect <fire-tv-ip>:5555
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```
   or copy the APK to the device with **Downloader** and open it.
4. The app appears in the Fire TV launcher under **Apps** with the TALES MANOR banner.

## Amazon Appstore submission notes

- `android.software.leanback` is declared `required="false"` so the same APK also installs on phones.
- `android.hardware.touchscreen` is declared `required="false"` — required for Fire TV compatibility.
- `LEANBACK_LAUNCHER` category is present, and `android:banner` is set.
- All interactive controls are reachable with the D-pad; no touch-only control remains.
- The app works offline; only ads need network.

## QA performed

- `flutter analyze` — 0 errors, 0 warnings.
- `flutter test` — 7 tests pass:
  - `test/seed_data_test.dart` — 60 stories / 480 chapters intact.
  - `test/tv_navigation_test.dart` — D-pad moves focus, SELECT/ENTER activate, BACK pops, portrait mobile keeps bottom navigation.
  - `test/tv_reader_test.dart` — D-pad scrolls the reader, LEFT/RIGHT change chapters, BACK exits.

## Not verified here

- No physical Fire TV was available, so the APK was not installed or run on hardware.
- The APK was not built in this environment (no Android SDK). Build it with the commands above.
