#!/usr/bin/env python3
"""Regenerasi docs/SEMUA-PERCAKAPAN-CUTSCENE.md dari locale ID.

Sumber kebenaran teks = data/locales/id.json (kunci intro.* dan
cutscene.*). Jalankan sesudah mengubah teks cutscene:
    python3 tools/gen_semua_percakapan.py
"""
import json
import re
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADER = """# Semua Percakapan Cutscene Heri Porter: Kang Paket

Sumber: data/locales/id.json (teks yang dipakai game), digenerasi
`tools/gen_semua_percakapan.py`. Intro Ch1-7 + gerbang desa + T1
malam pertama, cutscene teks Stage 1-20 (pre/post first-clear),
transisi gelap T2-T8, parade, sabotase Stage 16, dan ending
terpasang di game sejak v0.13.36. Visual CG/bust pembicara baru
menyusul (lihat docs/TODO-CUTSCENE-STAGE1-20.md §7).
"""


def group_sort_key(group):
    parts = group.split(".")
    if parts[0] == "intro":
        order = {"speaker": 0, "ch1": 1, "ch2": 2, "ch3": 3, "ch4": 4,
                 "ch5": 5, "ch6": 6, "ch7": 7, "isekai1": 8, "t1": 9}
        return (0, order.get(parts[1], 50), group)
    # cutscene.*: speaker, stage<N> numerik, boss, parade, sabotase,
    # transition, ending, sisanya alfabetis.
    name = parts[1]
    m = re.fullmatch(r"stage(\d+)", name)
    if name == "speaker":
        return (1, 0, group)
    if m:
        return (1, 1 + int(m.group(1)), group)
    order = {"boss5": 30, "boss10": 31, "boss15": 32, "parade": 33,
             "sabotase": 34, "transition": 35, "ending": 36}
    return (1, order.get(name, 50), group)


def main():
    data = json.loads((ROOT / "data/locales/id.json").read_text(
        encoding="utf-8"), object_pairs_hook=OrderedDict)
    groups = OrderedDict()
    for key, value in data.items():
        if key.startswith(("intro.", "cutscene.")):
            group = ".".join(key.split(".")[:2])
            groups.setdefault(group, []).append((key, value))
    out = [HEADER]
    for group in sorted(groups, key=group_sort_key):
        out.append(f"\n## {group}\n")
        for key, value in groups[group]:
            out.append(f"- **{key}**: {value}")
    target = ROOT / "docs/SEMUA-PERCAKAPAN-CUTSCENE.md"
    target.write_text("\n".join(out) + "\n", encoding="utf-8")
    total = sum(len(v) for v in groups.values())
    print(f"{target.name}: {total} kunci, {len(groups)} grup")


if __name__ == "__main__":
    main()
