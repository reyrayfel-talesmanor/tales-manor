# Panduan Konten — 60 Cerita & 480 Bab

Seluruh konten cerita adalah **bundled seed data** di `assets/data/`. Tidak ada backend,
tidak ada database eksternal. Aplikasi memuat file JSON ini saat start.

---

## 1. Struktur file

```
assets/data/
├── dark_fantasy.json            # 10 cerita, 80 bab
├── horror.json                  # 10 cerita, 80 bab
├── psychological_thriller.json  # 10 cerita, 80 bab
├── mystery.json                 # 10 cerita, 80 bab
├── dark_romance.json            # 10 cerita, 80 bab
└── gothic_tales.json            # 10 cerita, 80 bab
```

Setiap file berformat:

```json
{
  "genre": "Horror",
  "stories": [
    {
      "id": "hr-01",
      "title": "Rumah yang Menghitung",
      "author": "Aksara Wening",
      "genre": "Horror",
      "tagline": "Setiap malam, rumah itu menghitung penghuninya.",
      "synopsis": "Sinopsis 2–3 kalimat...",
      "featured": true,
      "accentIndex": 5,
      "chapters": [
        {
          "number": 1,
          "title": "Rumah Baru",
          "paragraphs": [
            "Paragraf pertama...",
            "Paragraf kedua...",
            "Paragraf ketiga..."
          ]
        }
      ]
    }
  ]
}
```

### Aturan data

| Field | Aturan |
|---|---|
| `id` | Unik di seluruh 60 cerita. Prefix per genre: `df-` (Dark Fantasy), `hr-` (Horror), `pt-` (Psychological Thriller), `my-` (Mystery), `dr-` (Dark Romance), `gt-` (Gothic Tales) |
| `title`, `author`, `synopsis` | Wajib, tidak boleh kosong |
| `genre` | Harus sama dengan `genre` file |
| `featured` | `true` → muncul di banner unggulan beranda |
| `accentIndex` | 0–5 → memilih palet sampul (`ManorColors.covers`) |
| `chapters` | Tepat **8 bab**, `number` 1–8 berurutan |
| `paragraphs` | Minimal 3 paragraf per bab |

---

## 2. Alat pengelolaan lokal

`tool/content_tool.py` (Python 3, tanpa dependency eksternal):

```bash
python3 tool/content_tool.py stats
# Dark Fantasy             10 cerita    80 bab    ...
# TOTAL                    60 cerita   480 bab    ...

python3 tool/content_tool.py validate
# VALIDASI OK: 60 cerita, 480 bab, 6 genre.

python3 tool/content_tool.py list --genre Mystery
python3 tool/content_tool.py show my-01
python3 tool/content_tool.py set-featured my-01 true
python3 tool/content_tool.py add-story --genre Mystery --id my-11 \
  --title "Judul Baru" --author "Nama Penulis" --synopsis "Sinopsis..." --tagline "Tagline"
python3 tool/content_tool.py export-csv
# → documents/tales_manor_stories.csv
```

Setelah mengubah JSON, jalankan `flutter test` untuk memastikan integritas tetap valid.

---

## 3. Menambah cerita baru

1. Tambahkan objek cerita ke file genre yang sesuai (atau pakai `add-story`).
2. Isi 8 bab lengkap (judul + minimal 3 paragraf per bab).
3. Pastikan `id` unik dan `genre` cocok.
4. Jalankan `python3 tool/content_tool.py validate` dan `flutter test`.
5. Build ulang APK — cerita baru otomatis masuk.

> Jika menambah cerita sehingga total bukan 60 lagi, sesuaikan angka di
> `test/seed_data_test.dart` dan teks di `lib/screens/library_screen.dart` / `settings_screen.dart`.

---

## 4. Mengubah cerita unggulan

Banner beranda menampilkan semua cerita dengan `"featured": true` (saat ini 1 per genre).
Gunakan:

```bash
python3 tool/content_tool.py set-featured hr-01 true
python3 tool/content_tool.py set-featured hr-01 false
```

---

## 5. Ringkasan 60 cerita

| Genre | ID | Jumlah |
|---|---|---|
| Dark Fantasy | `df-01` … `df-10` | 10 cerita / 80 bab |
| Horror | `hr-01` … `hr-10` | 10 cerita / 80 bab |
| Psychological Thriller | `pt-01` … `pt-10` | 10 cerita / 80 bab |
| Mystery | `my-01` … `my-10` | 10 cerita / 80 bab |
| Dark Romance | `dr-01` … `dr-10` | 10 cerita / 80 bab |
| Gothic Tales | `gt-01` … `gt-10` | 10 cerita / 80 bab |
| **Total** | | **60 cerita / 480 bab** |

Semua cerita orisinal, berbahasa Indonesia, dengan karakter, latar, konflik, dan ending yang
bervariasi. Tidak ada teks placeholder atau bab yang diulang.
