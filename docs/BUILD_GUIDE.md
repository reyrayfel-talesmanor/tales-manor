# Panduan Build Mandiri — TALES MANOR

Panduan ini menjelaskan cara membangun APK/AAB sendiri dengan Flutter SDK, membuat signing key,
mengamankan keystore, dan memperbarui aplikasi tanpa kehilangan data pengguna. Semua langkah
berjalan lokal di komputer Anda — tidak memerlukan layanan atau akun Teamily.

---

## 1. Prasyarat

1. **Flutter SDK 3.24+** — https://docs.flutter.dev/get-started/install
   - Tambahkan `flutter/bin` ke `PATH`.
   - Jalankan `flutter doctor` dan pastikan bagian **Android toolchain** bercentang.
2. **Android Studio** (disarankan) atau Android SDK Command-line Tools + JDK 17.
3. **Perangkat Android** dengan USB debugging aktif, atau emulator.

Verifikasi:

```bash
flutter --version
flutter doctor -v
```

---

## 2. Build pertama

```bash
cd tales_manor
flutter pub get
flutter test                 # memastikan 60 cerita / 480 bab valid
flutter build apk --debug    # APK debug untuk pengujian
```

Hasil:

```
build/app/outputs/flutter-apk/app-debug.apk
```

Pasang ke perangkat:

```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Atau salin file APK ke ponsel dan buka dari file manager (izinkan "Instal dari sumber tidak dikenal").

---

## 3. Build Release

### 3.1 Buat signing key (sekali saja)

```bash
keytool -genkey -v -keystore ~/tales-manor-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias talesmanor
```

`keytool` ada di JDK (biasanya `C:\Program Files\Android\Android Studio\jbr\bin` di Windows,
atau `/usr/lib/jvm/.../bin` di Linux/macOS). Simpan file `.jks` di tempat aman **di luar**
folder proyek.

### 3.2 Konfigurasi signing

Buat file `android/key.properties` (jangan di-commit ke Git — sudah ada di `.gitignore`):

```properties
storePassword=GANTI_PASSWORD_ANDA
keyPassword=GANTI_PASSWORD_ANDA
keyAlias=talesmanor
storeFile=/path/absolut/ke/tales-manor-upload.jks
```

`android/app/build.gradle` sudah membaca file ini otomatis. Jika `key.properties` tidak ada,
build release memakai debug key (hanya untuk uji coba).

### 3.3 Build

```bash
flutter build apk --release
flutter build appbundle --release
```

Hasil:

```
build/app/outputs/flutter-apk/app-release.apk
build/app/outputs/bundle/release/app-release.aab
```

- **APK release** — untuk distribusi langsung / sideload.
- **AAB** — untuk diunggah ke Google Play Console.

---

## 4. Mengamankan keystore

- **Backup** file `.jks` di minimal dua tempat (mis. penyimpanan eksternal + password manager).
- Jangan pernah commit `.jks` atau `key.properties` ke repositori publik.
- Catat `keyAlias` dan password di tempat aman. Jika keystore hilang, Anda **tidak bisa**
  memperbarui aplikasi yang sudah terpasang di Play Store dengan package name yang sama.
- Untuk Play Store, aktifkan **Play App Signing** — Google menyimpan kunci penandatanganan
  aplikasi; keystore Anda menjadi *upload key* yang bisa di-reset bila hilang.

---

## 5. Memperbarui aplikasi ke versi berikutnya (tanpa kehilangan data)

Data pengguna (bookmark, riwayat, pengaturan) disimpan di `shared_preferences` dan terikat
pada **package name** (`com.talesmanor.app`). Selama package name dan signing key sama,
data tetap ada setelah update.

1. Ubah versi di `pubspec.yaml`:

   ```yaml
   version: 1.0.1+2   # versionName+versionCode
   ```

   - `versionName` (1.0.1) — ditampilkan ke pengguna.
   - `versionCode` (2) — **harus naik** setiap rilis; Play Store menolak versionCode yang sama.

2. (Opsional) perbarui teks versi di `lib/screens/settings_screen.dart` (`Versi 1.0.0`).

3. Build ulang:

   ```bash
   flutter pub get
   flutter build apk --release
   ```

4. Pasang di atas versi lama:

   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

   `-r` berarti *replace* — data aplikasi dipertahankan. Jangan uninstall dulu.

> **Penting:** jangan mengubah `applicationId` di `android/app/build.gradle` setelah rilis
> pertama. Mengubahnya membuat Android menganggapnya aplikasi baru (data lama tidak terbaca).

---

## 6. Ikon & splash screen

- Ikon launcher: `android/app/src/main/res/mipmap-*/ic_launcher.png` (mdpi 48, hdpi 72,
  xhdpi 96, xxhdpi 144, xxxhdpi 192). Master 512px ada di `assets/images/app_icon.png`.
- Splash native: `android/app/src/main/res/drawable/launch_background.xml` +
  `splash_logo.png` (latar `#0A0908`).
- Splash Flutter: `lib/screens/splash_screen.dart`.

Untuk mengganti ikon, timpa file `ic_launcher.png` di tiap folder mipmap dengan ukuran yang
sesuai (atau gunakan paket `flutter_launcher_icons`).

---

## 7. Troubleshooting

| Masalah | Solusi |
|---|---|
| `flutter: command not found` | Tambahkan `flutter/bin` ke `PATH`, buka terminal baru |
| `SDK location not found` | Jalankan `flutter doctor --android-licenses`, pastikan `ANDROID_HOME` diset, atau buka proyek sekali di Android Studio |
| `Gradle task assembleDebug failed` | Jalankan `cd android && ./gradlew clean` lalu `flutter build apk --debug` |
| `Execution failed for task ':app:...'` terkait Java | Pastikan JDK 17 dipakai (`flutter config --jdk-dir <path-jdk17>`) |
| Build lambat / kehabisan memori | Naikkan `org.gradle.jvmargs` di `android/gradle.properties` (mis. `-Xmx4G`) |
| Iklan tidak muncul di emulator | Normal saat offline atau test ID; pastikan perangkat punya koneksi |
| `key.properties` tidak terbaca | Pastikan `storeFile` memakai path absolut dan file `.jks` ada |

---

## 8. Checklist rilis

- [ ] Ganti AdMob App ID & Ad Unit ID test → produksi (`docs/ADMOB_SETUP.md`)
- [ ] Naikkan `version` di `pubspec.yaml`
- [ ] `flutter test` lulus
- [ ] `flutter build apk --release` dan `flutter build appbundle --release` berhasil
- [ ] Uji APK release di perangkat nyata (baca cerita, bookmark, riwayat, pengaturan)
- [ ] Backup keystore & `key.properties`
- [ ] Unggah AAB ke Google Play Console (jika publikasi)
