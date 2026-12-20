#!/usr/bin/env python3
"""Validasi terjemahan TALES MANOR: Indonesia, English, Simplified Chinese."""

import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data")

GENRES = [
    "dark_fantasy.json",
    "horror.json",
    "psychological_thriller.json",
    "mystery.json",
    "dark_romance.json",
    "gothic_tales.json",
]

LANGS = ["en", "zh_CN"]
CJK = re.compile(r"[\u4e00-\u9fff]")


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def para_list(value):
    return value if isinstance(value, list) else [value]


def check_text(value, label, lang, errors):
    if not isinstance(value, str) or not value.strip():
        errors.append(f"{label}: teks kosong atau bukan string")
        return

    if lang == "en" and CJK.search(value):
        errors.append(f"{label}: ditemukan karakter CJK di English")

    if lang == "zh_CN" and not CJK.search(value):
        errors.append(f"{label}: tidak ditemukan karakter Mandarin")


def main():
    errors = []
    total_stories = 0
    total_chapters = 0

    for genre_file in GENRES:
        source_path = os.path.join(DATA, genre_file)

        try:
            source = load(source_path)
        except Exception as exc:
            errors.append(f"SUMBER {genre_file}: {exc}")
            continue

        source_stories = source.get("stories", [])

        if len(source_stories) != 10:
            errors.append(
                f"SUMBER {genre_file}: seharusnya 10 cerita, "
                f"ditemukan {len(source_stories)}"
            )

        total_stories += len(source_stories)
        total_chapters += sum(
            len(story.get("chapters", [])) for story in source_stories
        )

        for lang in LANGS:
            target_path = os.path.join(DATA, lang, genre_file)

            if not os.path.exists(target_path):
                errors.append(f"{lang}/{genre_file}: file hilang")
                continue

            try:
                target = load(target_path)
            except Exception as exc:
                errors.append(f"{lang}/{genre_file}: JSON rusak: {exc}")
                continue

            if target.get("genre") != source.get("genre"):
                errors.append(f"{lang}/{genre_file}: genre berubah")

            target_stories = target.get("stories", [])

            if len(target_stories) != len(source_stories):
                errors.append(
                    f"{lang}/{genre_file}: jumlah cerita "
                    f"{len(target_stories)} != {len(source_stories)}"
                )

            for index, src in enumerate(source_stories):
                if index >= len(target_stories):
                    break

                dst = target_stories[index]
                sid = src.get("id", f"index-{index}")

                if src.get("id") != dst.get("id"):
                    errors.append(f"{lang}/{genre_file}: ID cerita urutan {index} berubah")

                for field in ("author", "genre", "featured", "accentIndex"):
                    if src.get(field) != dst.get(field):
                        errors.append(f"{lang}/{sid}: metadata {field} berubah")

                for field in ("title", "tagline", "synopsis"):
                    check_text(
                        dst.get(field),
                        f"{lang}/{sid}/{field}",
                        lang,
                        errors,
                    )

                src_chapters = src.get("chapters", [])
                dst_chapters = dst.get("chapters", [])

                if len(src_chapters) != len(dst_chapters):
                    errors.append(
                        f"{lang}/{sid}: jumlah bab "
                        f"{len(dst_chapters)} != {len(src_chapters)}"
                    )

                for ci, src_ch in enumerate(src_chapters):
                    if ci >= len(dst_chapters):
                        break

                    dst_ch = dst_chapters[ci]
                    number = src_ch.get("number")

                    if src_ch.get("number") != dst_ch.get("number"):
                        errors.append(f"{lang}/{sid}: urutan/nomor bab berubah")

                    check_text(
                        dst_ch.get("title"),
                        f"{lang}/{sid}/bab-{number}/title",
                        lang,
                        errors,
                    )

                    src_paras = para_list(src_ch.get("paragraphs", []))
                    dst_paras = para_list(dst_ch.get("paragraphs", []))

                    if len(src_paras) != len(dst_paras):
                        errors.append(
                            f"{lang}/{sid}/bab-{number}: jumlah paragraf "
                            f"{len(dst_paras)} != {len(src_paras)}"
                        )

                    for pi, paragraph in enumerate(dst_paras):
                        check_text(
                            paragraph,
                            f"{lang}/{sid}/bab-{number}/p{pi}",
                            lang,
                            errors,
                        )

    print(f"Sumber Indonesia: {total_stories} cerita, {total_chapters} bab")

    if errors:
        print(f"GAGAL: {len(errors)} masalah")
        for error in errors[:60]:
            print(" -", error)
        sys.exit(1)

    if total_stories != 60 or total_chapters != 480:
        print("GAGAL: jumlah sumber bukan 60 cerita dan 480 bab")
        sys.exit(1)

    print("VALIDASI i18n OK: 3 bahasa total, 60 cerita, 480 bab.")
    print("English dan Simplified Chinese memiliki struktur yang cocok.")


if __name__ == "__main__":
    main()
