# TALES MANOR — Dark Gothic Story Library

Aplikasi Android baca cerita bergaya **Dark Gothic Story Library**: gelap, elegan, misterius, dan nyaman dibaca. Dibangun dengan **Flutter + Dart**, seluruh konten cerita tersimpan lokal (bundled seed data), **tanpa login, tanpa backend, tanpa langganan**, dan dapat dibaca **100% offline**.

- **60 cerita orisinal** — 6 genre × 10 cerita
- **480 bab** — 8 bab per cerita, ditulis lengkap dalam Bahasa Indonesia
- **± 42.000 kata** — versi 1.1.0: setiap bab diperluas menjadi 3 paragraf naratif yang lebih kaya
- **AdMob saja** (banner + interstitial dengan frekuensi wajar), memakai **test ad unit** saat development
- **Package name:** `com.talesmanor.app`
- **Fire TV / Android TV ready** — navigasi penuh dengan remote D-pad (versi 1.2.0)

> **Fire TV:** lihat [`docs/FIRE_TV_GUIDE.md`](docs/FIRE_TV_GUIDE.md) untuk pemetaan tombol remote,
> tata letak TV 16:9, dan langkah build/instal di Fire TV.

---

## 1. Fitur

| Fitur | Keterangan |
|---|---|
| Splash screen | Animasi logo TALES MANOR, lalu masuk ke beranda |
| Homepage Gothic Library | Banner cerita unggulan (PageView), "Lanjutkan Membaca", chip genre, rak cerita |
| Daftar seluruh cerita | Tab **Jelajah** — 60 cerita, filter per genre |
| Kategori & genre | 6 genre: Dark Fantasy, Horror, Psychological Thriller, Mystery, Dark Romance, Gothic Tales |
| Pencarian | Cari berdasarkan judul, penulis, genre, atau sinopsis |
| Detail cerita | Sampul, sinopsis, penulis, jumlah bab/kata/estimasi menit, daftar bab |
| Reader | Baca per bab, tombol Bab Sebelumnya / Bab Berikutnya, tap untuk sembunyikan toolbar |
| Bookmark | Simpan/hapus cerita favorit (tab **Tersimpan**) |
| Riwayat membaca | Tab **Riwayat**, hapus satu atau semua riwayat |
| Lanjutkan membaca | Kartu di beranda + tombol "Lanjutkan · Bab N" di detail cerita |
| Ukuran teks | Slider 14–28 pt, tersimpan permanen |
| Dark reading mode | Latar hitam pekat (default) atau kertas sepia lembut |
| Navigasi bawah | 5 tab: Beranda, Jelajah, Tersimpan, Riwayat, Pengaturan |
| Iklan | Banner di beranda/perpustakaan/detail/reader (bawah), interstitial setelah 4 bab & jeda ≥ 6 menit |

Semua data pengguna (bookmark, riwayat, pengaturan) disimpan lokal dengan `shared_preferences`.

---

## 2. Struktur proyek

```
tales_manor/
├── android/                     # Proyek Android (Gradle, manifest, ikon, splash)
├── assets/
│   ├── data/                    # 6 file JSON seed (60 cerita, 480 bab)
│   ├── fonts/                   # Cormorant Garamond (judul) + EB Garamond (isi) + lisensi OFL
│   └── images/app_icon.png      # Ikon aplikasi (master 512px)
├── docs/
│   ├── BUILD_GUIDE.md           # Panduan build APK/AAB, signing key, update versi
│   ├── ADMOB_SETUP.md           # Panduan ganti test ID → ID produksi
│   ├── CONTENT_GUIDE.md         # Panduan mengelola 60 cerita / menambah cerita
│   └── ARCHITECTURE.md          # Arsitektur & jalur migrasi ke Supabase/admin panel
├── lib/
│   ├── main.dart
│   ├── core/                    # theme.dart, ads_service.dart
│   ├── models/story.dart        # Model Story & Chapter (+ fromJson/toJson)
│   ├── data/story_repository.dart  # Loader seed JSON (titik ganti ke Supabase)
│   ├── state/app_state.dart     # ChangeNotifier: cerita, bookmark, riwayat, pengaturan
│   ├── screens/                 # splash, main_shell, home, library, search, genre,
│   │                            # story_detail, reader, bookmarks, history, settings
│   └── widgets/                 # story_cover.dart, banner_ad_widget.dart
├── test/seed_data_test.dart     # Test integritas 60 cerita / 480 bab
├── tool/content_tool.py         # CLI pengelolaan konten lokal (stats/validate/list/add)
├── pubspec.yaml
├── analysis_options.yaml
└── .gitignore
```

---

## 3. Prasyarat

- **Flutter SDK 3.24+** (Dart 3.4+) — https://docs.flutter.dev/get-started/install
- **Android Studio** (atau hanya Android SDK + command line tools) dengan:
  - Android SDK Platform 34/35, Build-Tools, Platform-Tools
  - JDK 17 (bawaan Android Studio)
- Perangkat Android (min. Android 6.0 / API 23) atau emulator

Cek lingkungan:

```bash
flutter doctor
```

---

## 4. Instalasi & menjalankan

```bash
# 1. Masuk ke folder proyek
cd tales_manor

# 2. Unduh dependency
flutter pub get

# 3. (Opsional) jalankan test integritas seed data
flutter test

# 4. Jalankan di perangkat/emulator yang terhubung
flutter run
```

> Proyek ini **tidak** memerlukan `flutter create` ulang. Folder `android/` sudah lengkap
> (Gradle wrapper, manifest, ikon, splash). Jika Flutter Anda meminta regenerasi file
> platform, jalankan `flutter create --platforms=android .` — file yang ada tidak akan
> ditimpa kecuali yang hilang.

---

## 5. Build APK & AAB

### APK Debug (untuk pengujian)

```bash
flutter build apk --debug
# Hasil: build/app/outputs/flutter-apk/app-debug.apk
```

### APK Release

```bash
flutter build apk --release
# Hasil: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (untuk Google Play)

```bash
flutter build appbundle --release
# Hasil: build/app/outputs/bundle/release/app-release.aab
```

Untuk distribusi nyata, buat **signing key** sendiri terlebih dahulu — lihat
[`docs/BUILD_GUIDE.md`](docs/BUILD_GUIDE.md). Tanpa `android/key.properties`, build release
memakai debug key (hanya untuk uji coba, tidak untuk Play Store).

---

## 6. Mengganti AdMob test ID → ID produksi

Saat ini aplikasi memakai **test ad unit resmi Google**:

| Lokasi | Nilai test |
|---|---|
| `android/app/src/main/AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID` | `ca-app-pub-3940256099942544~3347511713` |
| `lib/core/ads_service.dart` → `AdIds.bannerUnitId` | `ca-app-pub-3940256099942544/6300978111` |
| `lib/core/ads_service.dart` → `AdIds.interstitialUnitId` | `ca-app-pub-3940256099942544/1033173712` |

Langkah lengkap ada di [`docs/ADMOB_SETUP.md`](docs/ADMOB_SETUP.md).

---

## 7. Mengelola konten cerita

Semua cerita ada di `assets/data/*.json` (satu file per genre). Gunakan CLI lokal:

```bash
python3 tool/content_tool.py stats       # ringkasan jumlah cerita/bab/kata
python3 tool/content_tool.py validate    # cek integritas (60 cerita, 8 bab/cerita)
python3 tool/content_tool.py list --genre Horror
python3 tool/content_tool.py show hr-01
python3 tool/content_tool.py set-featured hr-01 true
python3 tool/content_tool.py add-story --genre Horror --id hr-11 --title "..." --author "..." --synopsis "..."
```

Panduan lengkap: [`docs/CONTENT_GUIDE.md`](docs/CONTENT_GUIDE.md).

---

## 8. Offline & privasi

- Membaca cerita **tidak membutuhkan internet** — seluruh 60 cerita dibundel di dalam APK.
- Izin `INTERNET` hanya dipakai AdMob untuk memuat iklan; jika offline, iklan gagal dimuat
  dan aplikasi tetap berjalan normal (banner menyusut, tidak mengganggu tata letak).
- Tidak ada akun, tidak ada pelacakan pengguna, tidak ada backend. Bookmark, riwayat, dan
  pengaturan hanya tersimpan di perangkat.

---

## 9. Lisensi aset

- Font **Cormorant Garamond** dan **EB Garamond** — SIL Open Font License 1.1
  (lihat `assets/fonts/OFL-*.txt`).
- Seluruh 60 cerita dan 480 bab adalah konten orisinal yang ditulis untuk proyek ini.
- Ikon aplikasi dan splash dibuat khusus untuk TALES MANOR.

---

## 10. Dokumen lain

- [`docs/BUILD_GUIDE.md`](docs/BUILD_GUIDE.md) — build mandiri, signing key, update versi tanpa kehilangan data
- [`docs/ADMOB_SETUP.md`](docs/ADMOB_SETUP.md) — AdMob test → produksi
- [`docs/CONTENT_GUIDE.md`](docs/CONTENT_GUIDE.md) — struktur seed & menambah cerita
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — arsitektur & migrasi ke Supabase/admin panel
