# Panduan AdMob — dari Test ID ke ID Produksi

TALES MANOR hanya memakai **Google AdMob** sebagai jaringan iklan. Saat development, aplikasi
memakai **test ad unit resmi Google** sehingga aman untuk pengujian (tidak melanggar kebijakan
AdMob dan tidak menghasilkan pendapatan palsu).

---

## 1. Lokasi konfigurasi saat ini (TEST)

| Konfigurasi | File | Nilai test |
|---|---|---|
| AdMob **App ID** | `android/app/src/main/AndroidManifest.xml` → `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" ...>` | `ca-app-pub-3940256099942544~3347511713` |
| **Banner** Ad Unit ID | `lib/core/ads_service.dart` → `AdIds.bannerUnitId` | `ca-app-pub-3940256099942544/6300978111` |
| **Interstitial** Ad Unit ID | `lib/core/ads_service.dart` → `AdIds.interstitialUnitId` | `ca-app-pub-3940256099942544/1033173712` |

Test ID di atas adalah ID resmi Google untuk pengujian — **jangan dipakai di aplikasi produksi**.

---

## 2. Membuat aplikasi & ad unit di AdMob

1. Buka https://admob.google.com dan masuk dengan akun Google Anda.
2. **Apps → Add app**:
   - Platform: **Android**
   - Pilih "Is the app listed on a supported app store?" → **No** (jika belum di Play Store)
   - Nama aplikasi: **TALES MANOR**
   - Setelah dibuat, catat **App ID** formatnya `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`.
3. **Ad units → Add ad unit**:
   - **Banner** → nama mis. `TalesManor_Banner` → catat ID `ca-app-pub-.../...`
   - **Interstitial** → nama mis. `TalesManor_Interstitial` → catat ID `ca-app-pub-.../...`
4. (Disarankan) **Privacy & messaging** → buat pesan consent (UMP) jika menargetkan pengguna
   EEA/UK. Lihat bagian 5.

---

## 3. Mengganti test ID dengan ID produksi

### 3.1 App ID (AndroidManifest.xml)

Buka `android/app/src/main/AndroidManifest.xml`, ganti nilai `android:value`:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY" />
```

### 3.2 Ad Unit ID (ads_service.dart)

Buka `lib/core/ads_service.dart`, ganti dua konstanta:

```dart
class AdIds {
  static const String bannerUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/1111111111';
  static const String interstitialUnitId = 'ca-app-pub-XXXXXXXXXXXXXXXX/2222222222';
}
```

> Jangan menghapus konstanta test (`androidBannerTest`, `androidInterstitialTest`) — biarkan
> sebagai referensi. Cukup ubah `bannerUnitId` dan `interstitialUnitId`.

### 3.3 Build ulang

```bash
flutter clean
flutter pub get
flutter build apk --release
```

---

## 4. Perilaku iklan di aplikasi (tidak agresif)

- **Banner** — tampil di bagian bawah beranda, perpustakaan, detail cerita, dan reader.
  Jika gagal dimuat (offline), banner menyusut menjadi ruang kosong dan tidak mengganggu tata letak.
- **Interstitial** — hanya setelah pengguna membuka **4 bab** sejak iklan terakhir **dan**
  jeda minimal **6 menit** sejak interstitial terakhir. Tidak pernah tampil setiap kali membuka bab.
- Pengguna dapat mematikan iklan lewat **Pengaturan → Tampilkan Iklan** (opsional; bisa dihapus
  jika tidak diinginkan).
- Tidak ada jaringan iklan lain (tanpa Facebook Audience Network, Unity Ads, dll).

Konstanta frekuensi ada di `lib/core/ads_service.dart`:

```dart
static const int _chaptersBetweenAds = 4;
static const Duration _minInterval = Duration(minutes: 6);
```

---

## 5. Consent (opsional, untuk pengguna EEA/UK)

Jika menargetkan wilayah EEA/UK, tambahkan Google **User Messaging Platform (UMP)**:

1. Di AdMob: **Privacy & messaging → GDPR** → buat pesan consent.
2. Tambahkan dependency di `pubspec.yaml`:

   ```yaml
   google_mobile_ads: ^5.1.0
   ```

   (UMP sudah tersedia lewat `google_mobile_ads` — gunakan `ConsentInformation` dan
   `ConsentForm` dari paket yang sama.)
3. Panggil `ConsentInformation.instance.requestConsentInfoUpdate(...)` sebelum
   `MobileAds.instance.initialize()` di `AdsService.init()`.

Untuk pasar Indonesia saja, langkah ini umumnya belum wajib, tetapi tetap disarankan untuk
kepatuhan jangka panjang.

---

## 6. Verifikasi

- Jalankan build **debug** dengan ID produksi → iklan **tidak** akan tampil sebagai test ad
  (hati-hati: jangan klik iklan sendiri — melanggar kebijakan AdMob).
- Gunakan **test device** di AdMob (AdMob → Settings → Test devices) atau tetap pakai test ID
  sampai aplikasi siap rilis.
- Cek log `adb logcat | grep -i ads` untuk memastikan iklan termuat.

---

## 7. Checklist sebelum rilis

- [ ] App ID di `AndroidManifest.xml` sudah ID produksi
- [ ] `bannerUnitId` dan `interstitialUnitId` di `ads_service.dart` sudah ID produksi
- [ ] `flutter clean && flutter build apk --release` berhasil
- [ ] Uji di perangkat nyata: banner tampil, interstitial muncul sesuai frekuensi
- [ ] Tidak ada ID test yang tersisa di build release
- [ ] (Jika perlu) pesan consent UMP aktif
