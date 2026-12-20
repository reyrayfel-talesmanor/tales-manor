#!/usr/bin/env python3
"""TALES MANOR — mesin terjemahan konten (development tool).

Menerjemahkan seed Bahasa Indonesia (assets/data/*.json) ke:
  - en      (English)
  - zh_CN   (Simplified Chinese)

Sumber Indonesia TIDAK diubah. Hasil ditulis ke assets/data/<kode>/<genre>.json
dengan struktur & ID yang sama persis.

Catatan: terjemahan dihasilkan oleh mesin (Google Translate gtx) dengan
perlindungan nama tokoh; terjemahan English dan Simplified Chinese
kosakata Hong Kong. Bukan terjemahan sastra manusia.
"""
import concurrent.futures as cf
import json
import os
import re
import sys
import threading
import time
import urllib.parse
import urllib.request
import urllib.error

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data")
CACHE_PATH = os.path.join(ROOT, ".cache", "tr_cache.json")

GENRE_FILES = [
    "dark_fantasy.json",
    "horror.json",
    "psychological_thriller.json",
    "mystery.json",
    "dark_romance.json",
    "gothic_tales.json",
]

LANGS = ["en", "zh_CN"]
TL = {"en": "en", "zh_CN": "zh-CN"}

_lock = threading.Lock()
_cache = {}
_cache_dirty = 0


def load_cache():
    global _cache
    if os.path.exists(CACHE_PATH):
        try:
            with open(CACHE_PATH, encoding="utf-8") as f:
                _cache = json.load(f)
        except Exception:
            _cache = {}


def save_cache(force=False):
    global _cache_dirty
    os.makedirs(os.path.dirname(CACHE_PATH), exist_ok=True)
    with _lock:
        if not force and _cache_dirty < 20:
            return
        tmp = CACHE_PATH + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(_cache, f, ensure_ascii=False)
        os.replace(tmp, CACHE_PATH)
        _cache_dirty = 0



def _gtx(text, tl, tries=5):
    url = (
        "https://translate.googleapis.com/translate_a/single?client=gtx&sl=id&tl="
        + tl
        + "&dt=t&q="
        + urllib.parse.quote(text)
    )

    delays = [3, 6, 12, 20, 20]
    last = None

    for i in range(tries):
        try:
            req = urllib.request.Request(
                url,
                headers={"User-Agent": "Mozilla/5.0"}
            )
            with urllib.request.urlopen(req, timeout=30) as r:
                d = json.loads(r.read().decode("utf-8"))

            result = "".join(seg[0] for seg in d[0] if seg and seg[0])
            if not result:
                raise ValueError("Respons terjemahan kosong")
            return result

        except urllib.error.HTTPError as e:
            last = e
            if e.code != 429 and not 500 <= e.code <= 599:
                raise RuntimeError(
                    "GTX menolak permintaan (HTTP %s). Perlu pemeriksaan akses."
                    % e.code
                ) from e

            retry_after = e.headers.get("Retry-After")
            try:
                wait = min(int(retry_after), 60) if retry_after else delays[min(i, 4)]
            except (ValueError, TypeError):
                wait = delays[min(i, 4)]

        except (urllib.error.URLError, TimeoutError, OSError, ValueError) as e:
            last = e
            wait = delays[min(i, 4)]

        if i < tries - 1:
            print(
                f"Server terjemahan bermasalah. Coba lagi "
                f"{i + 2}/{tries} dalam {wait} detik...",
                flush=True,
            )
            time.sleep(wait)

    raise RuntimeError("GTX gagal setelah %s percobaan: %s" % (tries, last))


def translate_raw(text, lang):
    """Terjemahkan satu string (dengan cache)."""
    global _cache_dirty
    key = lang + "\u0001" + text
    with _lock:
        if key in _cache:
            return _cache[key]
    out = _gtx(text, TL[lang])
    with _lock:
        _cache[key] = out
        _cache_dirty += 1
    save_cache()
    return out


# ---------- Perlindungan nama tokoh ----------
NAME_RE = re.compile(r"\b[A-Z][a-z]{2,}\b")
STOP = {
    "Namun", "Tetapi", "Ketika", "Setelah", "Sebelum", "Karena", "Meskipun",
    "Sementara", "Kemudian", "Akhirnya", "Malam", "Pagi", "Siang", "Sore",
    "Hari", "Tahun", "Bulan", "Minggu", "Tangga", "Pintu", "Jendela", "Lampu",
    "Suara", "Angin", "Hujan", "Kabut", "Api", "Air", "Tanah", "Langit",
    "Rumah", "Kota", "Desa", "Hutan", "Gunung", "Laut", "Sungai", "Jalan",
    "Kamar", "Lorong", "Gereja", "Mansion", "Menara", "Kastil", "Halaman",
    "Tidak", "Bukan", "Sudah", "Belum", "Masih", "Hanya", "Semua", "Setiap",
    "Seorang", "Sebuah", "Sesuatu", "Seseorang", "Dirinya", "Mereka", "Kami",
    "Kita", "Anda", "Dia", "Aku", "Saya", "Kau", "Engkau", "Ia", "Para",
    "Tapi", "Lalu", "Jadi", "Atau", "Dan", "Yang", "Itu", "Ini", "Ada",
    "Bahkan", "Hingga", "Sampai", "Sejak", "Selama", "Tanpa", "Dengan",
    "Untuk", "Dari", "Pada", "Dalam", "Antara", "Di", "Ke", "Si", "Sang",
    "Tuan", "Nyonya", "Nona", "Dokter", "Guru", "Kapten", "Pendeta", "Biksu",
    "Ibu", "Ayah", "Kakak", "Adik", "Nenek", "Kakek", "Anak", "Istri", "Suami",
    "Tuhan", "Allah", "Matahari", "Bulan", "Bintang", "Bumi", "Neraka", "Surga",
    "Inggris", "Belanda", "Jepang", "Cina", "Indonesia", "Jakarta", "Bandung",
    "Surabaya", "Yogyakarta", "Bali", "Sumatra", "Jawa", "Kalimantan",
    "Sulawesi", "Papua", "Eropa", "Amerika", "Prancis", "Jerman", "Rusia",
    "Januari", "Februari", "Maret", "April", "Mei", "Juni", "Juli", "Agustus",
    "September", "Oktober", "November", "Desember", "Senin", "Selasa", "Rabu",
    "Kamis", "Jumat", "Sabtu", "Minggu",
}


def collect_names(story):
    """Kumpulkan nama tokoh (kata berkapital di tengah kalimat) dari cerita."""
    text = story.get("synopsis", "") + " " + story.get("tagline", "")
    for ch in story.get("chapters", []):
        p = ch.get("paragraphs", "")
        text += " " + (" ".join(p) if isinstance(p, list) else p)
    counts = {}
    for m in NAME_RE.finditer(text):
        w = m.group(0)
        if w in STOP:
            continue
        # abaikan kata di awal kalimat
        start = m.start()
        prev = text[max(0, start - 2):start]
        if prev.strip() == "" or prev.endswith((".", "!", "?", "\n", '"', "'")):
            continue
        counts[w] = counts.get(w, 0) + 1
    names = [w for w, c in counts.items() if c >= 2]
    names.sort(key=lambda w: (-counts[w], w))
    return names[:12]


def protect(text, names):
    """Ganti nama dengan placeholder __N0__ dst."""
    out = text
    for i, n in enumerate(names):
        out = re.sub(r"\b" + re.escape(n) + r"\b", "__N%d__" % i, out)
    return out


def restore(text, names):
    out = text
    for i, n in enumerate(names):
        out = out.replace("__N%d__" % i, n)
    return out


def placeholders_ok(src, out, names):
    """Pastikan jumlah placeholder yang kembali sama dengan yang dikirim."""
    for i in range(len(names)):
        if src.count("__N%d__" % i) != out.count("__N%d__" % i):
            return False
    return True


def translate_segment(text, lang, names):
    """Terjemahkan satu segmen dengan perlindungan nama; fallback tanpa placeholder."""
    if not text.strip():
        return text
    if not names:
        return translate_raw(text, lang)
    src = protect(text, names)
    out = translate_raw(src, lang)
    if placeholders_ok(src, out, names):
        return restore(out, names)
    raise RuntimeError("Placeholder nama tokoh berubah; segmen dibatalkan agar nama tidak rusak.")


# ---------- Penerjemahan cerita ----------
def translate_story(story, lang):
    """Kembalikan salinan cerita dengan field teks diterjemahkan."""
    names = collect_names(story)
    out = dict(story)
    out["title"] = translate_segment(story["title"], lang, names)
    out["tagline"] = translate_segment(story.get("tagline", ""), lang, names)
    out["synopsis"] = translate_segment(story["synopsis"], lang, names)
    chapters = []
    for ch in story["chapters"]:
        c = dict(ch)
        c["title"] = translate_segment(ch["title"], lang, names)
        p = ch["paragraphs"]
        if isinstance(p, list):
            c["paragraphs"] = [translate_segment(x, lang, names) for x in p]
        else:
            c["paragraphs"] = translate_segment(p, lang, names)
        chapters.append(c)
    out["chapters"] = chapters
    return out


def atomic_json_write(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".tmp"
    try:
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
            f.write("\n")
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.remove(tmp)



def partial_story_valid(source, candidate):
    """Pastikan cerita parsial lengkap dan strukturnya sama dengan sumber."""
    if not isinstance(candidate, dict):
        return False

    if candidate.get("id") != source.get("id"):
        return False

    for field in ("title", "synopsis"):
        if source.get(field, "").strip() and not candidate.get(field, "").strip():
            return False

    if source.get("tagline", "").strip() and not candidate.get("tagline", "").strip():
        return False

    src_chapters = source.get("chapters")
    dst_chapters = candidate.get("chapters")

    if not isinstance(src_chapters, list) or not isinstance(dst_chapters, list):
        return False

    if len(src_chapters) != len(dst_chapters):
        return False

    for src_ch, dst_ch in zip(src_chapters, dst_chapters):
        if src_ch.get("number") != dst_ch.get("number"):
            return False

        if src_ch.get("title", "").strip() and not dst_ch.get("title", "").strip():
            return False

        src_p = src_ch.get("paragraphs")
        dst_p = dst_ch.get("paragraphs")

        if isinstance(src_p, list):
            if not isinstance(dst_p, list) or len(src_p) != len(dst_p):
                return False
            for a, b in zip(src_p, dst_p):
                if isinstance(a, str) and a.strip() and not isinstance(b, str):
                    return False
                if isinstance(a, str) and a.strip() and not b.strip():
                    return False
        elif isinstance(src_p, str):
            if not isinstance(dst_p, str):
                return False
            if src_p.strip() and not dst_p.strip():
                return False
        else:
            return False

    return True


def process_genre(fname):
    if fname not in GENRE_FILES:
        raise ValueError("Genre tidak diizinkan: " + fname)

    src_path = os.path.join(DATA, fname)
    with open(src_path, encoding="utf-8") as f:
        src = json.load(f)

    stories = src["stories"]
    if not isinstance(stories, list):
        raise ValueError("Format stories tidak valid: " + fname)

    for lang in LANGS:
        target = os.path.join(DATA, lang, fname)
        partial_path = target + ".partial"
        translated = []

        # Pulihkan cerita yang sudah selesai dari proses sebelumnya.
        if os.path.exists(partial_path):
            try:
                with open(partial_path, encoding="utf-8") as f:
                    saved = json.load(f)

                if saved.get("genre") == src["genre"] and isinstance(saved.get("stories"), list):
                    for source_story, saved_story in zip(stories, saved["stories"]):
                        if not partial_story_valid(source_story, saved_story):
                            break
                        translated.append(saved_story)
            except (OSError, ValueError, TypeError, AttributeError):
                translated = []

        print(
            f"START {lang} {fname}: lanjut dari cerita "
            f"{len(translated) + 1}/{len(stories)}",
            flush=True,
        )

        for index in range(len(translated), len(stories)):
            story = stories[index]
            print(
                f"[{lang}] {fname} cerita {index + 1}/{len(stories)} "
                f"ID={story.get('id', '?')}",
                flush=True,
            )

            result = translate_story(story, lang)
            translated.append(result)

            # Simpan setiap cerita yang selesai agar bisa dilanjutkan.
            atomic_json_write(
                partial_path,
                {"genre": src["genre"], "stories": translated},
            )
            print(
                f"SAVED PARTIAL [{lang}] {story.get('id', '?')}",
                flush=True,
            )

        output = {"genre": src["genre"], "stories": translated}
        atomic_json_write(target, output)

        if os.path.exists(partial_path):
            os.remove(partial_path)

        print("SAVED FINAL", lang, fname, flush=True)

    print("DONE", fname, flush=True)


def main():
    load_cache()

    requested = sys.argv[1:] if len(sys.argv) > 1 else GENRE_FILES
    invalid = [f for f in requested if f not in GENRE_FILES]
    if invalid:
        raise SystemExit("Nama file genre tidak dikenal: " + ", ".join(invalid))

    # Satu genre pada satu waktu untuk mengurangi risiko rate limit.
    try:
        for fname in requested:
            process_genre(fname)
    finally:
        save_cache(force=True)

    print("ALL DONE", flush=True)


if __name__ == "__main__":
    main()
