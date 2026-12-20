# Arsitektur & Jalur Pengembangan

TALES MANOR sengaja dibuat **sederhana dan mandiri**: Flutter + penyimpanan lokal, tanpa
backend. Struktur ini tetap mudah dihubungkan ke Supabase / panel admin eksternal nanti
tanpa membangun ulang aplikasi.

---

## 1. Lapisan aplikasi

```
┌─────────────────────────────────────────────────────────┐
│  Screens (UI)                                           │
│  splash, main_shell, home, library, search, genre,      │
│  story_detail, reader, bookmarks, history, settings     │
└───────────────────────┬─────────────────────────────────┘
                        │ membaca / memanggil
┌───────────────────────▼─────────────────────────────────┐
│  AppState (ChangeNotifier)                              │
│  - stories, loading, error                              │
│  - bookmarks, history, fontSize, darkReading, adsEnabled│
│  - persist ke SharedPreferences                         │
└───────────┬───────────────────────────┬─────────────────┘
            │                           │
┌───────────▼───────────┐   ┌───────────▼─────────────────┐
│ StoryRepository       │   │ SharedPreferences           │
│ loadStories()         │   │ (lokal, offline)            │
│ → assets/data/*.json  │   └─────────────────────────────┘
└───────────────────────┘
```

- **Model** (`lib/models/story.dart`): `Story` dan `Chapter` dengan `fromJson` / `toJson`.
- **Repository** (`lib/data/story_repository.dart`): satu-satunya tempat yang tahu dari mana
  cerita berasal. Saat ini membaca 6 file JSON dari `rootBundle`.
- **State** (`lib/state/app_state.dart`): satu `ChangeNotifier` global; UI memakai
  `AnimatedBuilder` di `main.dart` sehingga perubahan state langsung memperbarui layar.
- **Ads** (`lib/core/ads_service.dart`): inisialisasi AdMob, preload interstitial, aturan
  frekuensi. Banner ada di `lib/widgets/banner_ad_widget.dart`.
- **Theme** (`lib/core/theme.dart`): palet gothic (`ManorColors`) dan tipografi (`ManorTheme`).

---

## 2. Alur data

1. `main()` membuat `AppState`, memanggil `state.init()`.
2. `init()` memuat preferensi lokal (bookmark, riwayat, pengaturan) lalu
   `StoryRepository.loadStories()` membaca 6 JSON dan mem-parse menjadi `List<Story>`.
3. `SplashScreen` menampilkan animasi ±2,2 detik lalu masuk ke `MainShell`.
4. `MainShell` menampilkan 5 tab; tiap layar membaca `AppState`.
5. `ReaderScreen` memanggil `state.recordProgress(storyId, chapterIndex)` setiap membuka bab
   → tersimpan ke `SharedPreferences` → muncul di "Lanjutkan Membaca" dan tab Riwayat.

---

## 3. Skema penyimpanan lokal

| Key SharedPreferences | Tipe | Isi |
|---|---|---|
| `tm_bookmarks` | `List<String>` | ID cerita yang di-bookmark |
| `tm_history` | `String` (JSON) | `{ storyId: { storyId, chapterIndex, updatedAt } }` |
| `tm_font_size` | `double` | Ukuran teks reader (14–28) |
| `tm_dark_reading` | `bool` | Mode baca gelap (true) / sepia (false) |
| `tm_ads_enabled` | `bool` | Toggle iklan di Pengaturan |

---

## 4. Migrasi ke Supabase / panel admin eksternal

Karena semua akses cerita melewati `StoryRepository`, migrasi cukup mengganti satu kelas:

```dart
// lib/data/story_repository.dart — contoh versi Supabase
class StoryRepository {
  final SupabaseClient client;
  StoryRepository(this.client);

  Future<List<Story>> loadStories() async {
    final rows = await client.from('stories').select('*, chapters(*)');
    return (rows as List).map((e) => Story.fromJson(e)).toList();
  }
}
```

Langkah umum:

1. **Skema tabel** (Supabase/Postgres):
   - `stories`: `id text pk`, `title`, `author`, `genre`, `tagline`, `synopsis`,
     `featured bool`, `accent_index int`, `updated_at timestamptz`
   - `chapters`: `id bigserial pk`, `story_id text fk`, `number int`, `title`,
     `paragraphs jsonb` (array string), unique `(story_id, number)`
2. **Impor seed**: ekspor `assets/data/*.json` ke tabel (bisa lewat skrip atau Supabase
   Table Editor / SQL).
3. **Ganti implementasi `StoryRepository`** — layar dan `AppState` tidak perlu diubah karena
   kontraknya tetap `Future<List<Story>> loadStories()`.
4. **Cache offline (opsional)**: simpan hasil fetch ke file JSON lokal / `SharedPreferences`
   agar aplikasi tetap bisa membaca saat offline.
5. **Panel admin**: cukup CRUD tabel `stories` dan `chapters` (Supabase Studio, atau panel
   web terpisah). Tidak ada perubahan pada aplikasi selain repository.

> Catatan: `Story.fromJson` menerima `chapters` sebagai list; sesuaikan nama kolom
> (`accent_index` → `accentIndex`) di mapper bila memakai snake_case.

---

## 5. Menambah fitur dengan aman

- **Fitur baru yang butuh state** → tambahkan field + method di `AppState`, simpan ke
  `SharedPreferences` dengan key berawalan `tm_`.
- **Layar baru** → tambahkan file di `lib/screens/`, daftarkan navigasi di `MainShell` atau
  `Navigator.push`.
- **Konten baru** → ubah JSON di `assets/data/`, jalankan `tool/content_tool.py validate`.
- **Iklan** → semua ID dan aturan frekuensi terpusat di `lib/core/ads_service.dart`.

---

## 6. Batasan yang disengaja

- Tanpa login / akun / langganan.
- Tanpa backend, tanpa Firebase, tanpa Supabase (sampai Anda memutuskan migrasi).
- Tanpa jaringan iklan selain AdMob.
- Tanpa dependency berat (hanya `shared_preferences` dan `google_mobile_ads`).
