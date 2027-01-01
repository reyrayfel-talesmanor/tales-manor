# Changelog — TALES MANOR

## 1.2.0+3 — Fire TV Compatibility Upgrade

### 1. Remote control (D-pad) support
- Added a global remote-input layer (`lib/core/tv_focus.dart`):
  - **UP / DOWN / LEFT / RIGHT** → directional focus traversal (Flutter `DirectionalFocusIntent`).
  - **SELECT / OK / CENTER** (`KEYCODE_DPAD_CENTER` → `LogicalKeyboardKey.select`) → `ActivateIntent`.
  - **ENTER** (and numpad ENTER) → `ActivateIntent`.
  - **BACK** (`KEYCODE_BACK` → `escape` / `goBack` / `browserBack`) → custom `TvBackIntent` that closes dialogs and bottom sheets first, then pops the current screen. It never exits the app while a screen is still on the stack.
  - **MEDIA_PLAY_PAUSE** toggles the reader chrome (top bar) in the reader.
- Every interactive element is now a focusable widget (`TvFocusable` / `TvFocusRing`), so no touchscreen interaction is required anywhere.

### 2. Focus management
- New `TvFocusable` / `FocusRing` widgets: a consistent antique-gold focus ring (2.5 px) with a soft gold glow and a subtle 1.04× scale animation (150 ms, ease-out).
- `FocusMemory` keeps the last focused node and restores it if focus is ever lost (e.g. after a rebuild or a metrics change), falling back to the first focusable element on screen.
- Flutter's per-route focus scope restores focus when returning from story details or the reader.
- `autofocus` is set on the primary action of each screen (first nav item, "Read now" button, reader scroll area) so focus is never empty on a TV.
- No focus traps: all lists are scrollable and every focusable is reachable in a logical order.

### 3. Adaptive TV interface
- New `TvMetrics` (`lib/core/tv_style.dart`): TV-safe horizontal margins (4.5 % of width, clamped 48–96 px), 1.15× typography scale, larger cards, 3–5 column library grid, max content width 1180 px for readable line lengths.
- TV layout: left navigation rail (132 px) with focusable items; mobile keeps the original bottom `NavigationBar`.
- Landscape orientation is forced only on TV devices; phones stay `portraitUp`.
- TV banner (`android/app/src/main/res/drawable/tv_banner.png`, 1280×720) added for the Fire TV launcher.
- Immersive sticky mode on TV so the system bars do not overlap content.

### 4. Story library and reader
- Home: featured rail, continue-reading card, genre chips, story rail — all focusable.
- Library: focusable genre chips + list (mobile) / grid (TV).
- Story detail: focusable back/bookmark, "Read now / Continue" button, chapter list.
- Reader: the reading area is a focus node; **UP/DOWN** scroll smoothly (22 % of screen height per press, repeat-friendly), **LEFT/RIGHT** switch chapters, **BACK** exits, **MEDIA_PLAY_PAUSE** toggles the top bar. Reader settings sheet (font size, dark mode) is fully focusable.
- Bookmarks, history, search, settings (language chips, font size, dark mode) all converted to focusable controls.

### 5. Android / Fire TV compatibility
- `AndroidManifest.xml`:
  - `android.software.leanback` declared `required="false"`.
  - `android.hardware.touchscreen` and `android.hardware.faketouch` declared `required="false"` (previously implicit-required by Flutter's default manifest, which blocked Fire TV installs).
  - `android.hardware.gamepad` and `android.hardware.type.television` declared `required="false"`.
  - `LEANBACK_LAUNCHER` intent filter added alongside the phone `LAUNCHER` filter.
  - `android:banner` set to the TV banner.
- `MainActivity.kt`: keeps the screen on for TV devices, detects Fire TV (`AFT*` model) / leanback / television, and leaves key events to Flutter so D-pad focus works.
- `Tv.init()` detects Fire TV / Android TV from `DEVICE_MODEL` / `DEVICE_BRAND` / `DEVICE_MANUFACTURER`.

### 6. Preserved
- App name **TALES MANOR**, package **com.talesmanor.app**, version 1.2.0 (versionCode 3).
- Gothic theme, all 60 stories / 480 chapters in 3 languages, offline-first architecture, SharedPreferences storage, AdMob (banner, native, interstitial) and Start.io compatibility untouched.
- No login, backend, subscription or new external dependency added.

### 7. QA
- `flutter analyze`: 0 errors, 0 warnings.
- `flutter test`: 7 tests pass, including 4 new remote-navigation tests (D-pad focus movement, SELECT/ENTER activation, BACK pop, portrait mobile layout) and 2 reader tests (D-pad scroll, chapter switching, BACK exit).
- Seed-data integrity test still passes (60 stories, 480 chapters).

### Known limitations
- No physical Fire TV device was available in this environment, so the APK was not installed or run on hardware. Verification is by widget tests that inject real `KeyEvent`s and by static analysis.
- The APK could not be built here (no Android SDK / build toolchain in this sandbox). Build it with `flutter build apk --release` (or `--debug`) as described in `docs/FIRE_TV_GUIDE.md`.
- The search field still requires the on-screen keyboard; Fire TV's remote keyboard works, but voice search is not wired.
- AdMob banner/native ads are not focusable (they are not interactive controls), so they are skipped by D-pad traversal.
