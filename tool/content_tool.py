#!/usr/bin/env python3
"""TALES MANOR — alat pengelolaan konten lokal (untuk pengembangan).

Mengelola seed cerita di assets/data/*.json tanpa backend.
Contoh:
  python3 tool/content_tool.py stats
  python3 tool/content_tool.py validate
  python3 tool/content_tool.py list --genre Horror
  python3 tool/content_tool.py show hr-01
  python3 tool/content_tool.py add-story --genre Horror --id hr-11 --title "..." --author "..." --synopsis "..."
  python3 tool/content_tool.py set-featured hr-01 true
  python3 tool/content_tool.py export-csv
"""
import argparse
import csv
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data")

GENRE_FILES = {
    "Dark Fantasy": "dark_fantasy.json",
    "Horror": "horror.json",
    "Psychological Thriller": "psychological_thriller.json",
    "Mystery": "mystery.json",
    "Dark Romance": "dark_romance.json",
    "Gothic Tales": "gothic_tales.json",
}


def load_all():
    out = {}
    for genre, fname in GENRE_FILES.items():
        path = os.path.join(DATA, fname)
        with open(path, encoding="utf-8") as f:
            out[genre] = json.load(f)
    return out


def save_genre(genre, data):
    path = os.path.join(DATA, GENRE_FILES[genre])
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


def cmd_stats(_args):
    data = load_all()
    total_stories = 0
    total_chapters = 0
    total_words = 0
    for genre, d in data.items():
        stories = d["stories"]
        chapters = sum(len(s["chapters"]) for s in stories)
        words = sum(
            len(s["synopsis"].split())
            + sum(len(p.split()) for c in s["chapters"] for p in c["paragraphs"])
            for s in stories
        )
        total_stories += len(stories)
        total_chapters += chapters
        total_words += words
        print(f"{genre:24s} {len(stories):3d} cerita  {chapters:4d} bab  {words:6d} kata")
    print("-" * 60)
    print(f"{'TOTAL':24s} {total_stories:3d} cerita  {total_chapters:4d} bab  {total_words:6d} kata")


def cmd_validate(_args):
    data = load_all()
    errors = []
    ids = set()
    for genre, d in data.items():
        for s in d["stories"]:
            sid = s.get("id", "?")
            if sid in ids:
                errors.append(f"ID duplikat: {sid}")
            ids.add(sid)
            if s.get("genre") != genre:
                errors.append(f"{sid}: genre tidak cocok ({s.get('genre')} != {genre})")
            for key in ("title", "author", "synopsis"):
                if not str(s.get(key, "")).strip():
                    errors.append(f"{sid}: field '{key}' kosong")
            chs = s.get("chapters", [])
            if len(chs) != 8:
                errors.append(f"{sid}: jumlah bab {len(chs)} (harus 8)")
            for i, c in enumerate(chs):
                if c.get("number") != i + 1:
                    errors.append(f"{sid}: nomor bab tidak urut di indeks {i}")
                if not str(c.get("title", "")).strip():
                    errors.append(f"{sid} bab {i+1}: judul kosong")
                if len(c.get("paragraphs", [])) < 3:
                    errors.append(f"{sid} bab {i+1}: paragraf kurang dari 3")
    if errors:
        print("VALIDASI GAGAL:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    print(f"VALIDASI OK: {len(ids)} cerita, {len(ids) * 8} bab, 6 genre.")


def cmd_list(args):
    data = load_all()
    for genre, d in data.items():
        if args.genre and genre.lower() != args.genre.lower():
            continue
        for s in d["stories"]:
            flag = "*" if s.get("featured") else " "
            print(f"{flag} {s['id']:6s} [{genre}] {s['title']} — {s['author']}")


def cmd_show(args):
    data = load_all()
    for d in data.values():
        for s in d["stories"]:
            if s["id"] == args.id:
                print(json.dumps(s, ensure_ascii=False, indent=2))
                return
    print("Cerita tidak ditemukan:", args.id)
    sys.exit(1)


def cmd_set_featured(args):
    data = load_all()
    for genre, d in data.items():
        for s in d["stories"]:
            if s["id"] == args.id:
                s["featured"] = args.value.lower() in ("true", "1", "yes")
                save_genre(genre, d)
                print(f"{args.id} featured = {s['featured']}")
                return
    print("Cerita tidak ditemukan:", args.id)
    sys.exit(1)


def cmd_add_story(args):
    data = load_all()
    genre = args.genre
    if genre not in data:
        print("Genre tidak dikenal. Pilihan:", ", ".join(GENRE_FILES))
        sys.exit(1)
    for d in data.values():
        for s in d["stories"]:
            if s["id"] == args.id:
                print("ID sudah dipakai:", args.id)
                sys.exit(1)
    story = {
        "id": args.id,
        "title": args.title,
        "author": args.author,
        "genre": genre,
        "tagline": args.tagline or "",
        "synopsis": args.synopsis,
        "featured": False,
        "accentIndex": len(data[genre]["stories"]) % 6,
        "chapters": [
            {"number": i, "title": f"Bab {i}", "paragraphs": ["Tulis isi bab di sini."]}
            for i in range(1, 9)
        ],
    }
    data[genre]["stories"].append(story)
    save_genre(genre, data[genre])
    print(f"Cerita {args.id} ditambahkan ke {genre}. Lengkapi 8 babnya di {GENRE_FILES[genre]}.")


def cmd_export_csv(_args):
    data = load_all()
    out = os.path.join(ROOT, "documents", "tales_manor_stories.csv")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id", "title", "author", "genre", "featured", "chapters", "words", "synopsis"])
        for d in data.values():
            for s in d["stories"]:
                words = len(s["synopsis"].split()) + sum(
                    len(p.split()) for c in s["chapters"] for p in c["paragraphs"]
                )
                w.writerow([s["id"], s["title"], s["author"], s["genre"], s["featured"],
                            len(s["chapters"]), words, s["synopsis"]])
    print("CSV ditulis ke", out)


def main():
    p = argparse.ArgumentParser(description="TALES MANOR content tool")
    sub = p.add_subparsers(dest="cmd", required=True)

    sub.add_parser("stats").set_defaults(func=cmd_stats)
    sub.add_parser("validate").set_defaults(func=cmd_validate)

    pl = sub.add_parser("list")
    pl.add_argument("--genre")
    pl.set_defaults(func=cmd_list)

    ps = sub.add_parser("show")
    ps.add_argument("id")
    ps.set_defaults(func=cmd_show)

    pf = sub.add_parser("set-featured")
    pf.add_argument("id")
    pf.add_argument("value")
    pf.set_defaults(func=cmd_set_featured)

    pa = sub.add_parser("add-story")
    pa.add_argument("--genre", required=True)
    pa.add_argument("--id", required=True)
    pa.add_argument("--title", required=True)
    pa.add_argument("--author", required=True)
    pa.add_argument("--synopsis", required=True)
    pa.add_argument("--tagline", default="")
    pa.set_defaults(func=cmd_add_story)

    sub.add_parser("export-csv").set_defaults(func=cmd_export_csv)

    args = p.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
