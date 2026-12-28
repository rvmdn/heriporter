#!/usr/bin/env python3
"""Ganti katalog monster air/elf/udara/gunung api dari sheet
baru Guren 2026-12-28 (image-7ea28559/e0989bc5/fa614986/
f4da81f7). Darat tetap sheet v31. Tiap monster diberi role +
pattern modular (PROPOSED, lihat docs/DESAIN-POLA-MODULAR-
MONSTER.md). Ikon transparan 256x256 di assets/
monster_sheet_v32/<medan>/, katalog data/monster_catalog.json."""
from PIL import Image
import os, json
from collections import deque

BASE = "/home/hatch/workspace/user/media_library/image/"
SHEETS = [
    ("air", "image-7ea28559.png",
     ["ubur_ubur", "kepiting", "hiu", "gurita", "putri_duyung", "naga_laut"]),
    ("elf", "image-e0989bc5.png",
     ["treant", "laba_laba", "rusa_roh", "peri_gelap", "serigala_bayangan"]),
    ("udara", "image-fa614986.png",
     ["harpy", "griffin", "wyvern", "putri_angin", "kapal_udara"]),
    ("gunung_api", "image-f4da81f7.jpg",
     ["salamander", "golem_lava", "imp", "naga_api", "phoenix"]),
]
# Pola modular: role = fungsi roster, pattern = modul serangan
# yang bisa dipakai ulang antarmedan (detail di dokumen desain).
MODULAR = {
    "slime": ("dasar", "blok_lajur"), "goblin": ("dasar", "blok_lajur"),
    "serigala": ("cepat", "kejar_lajur"), "bandit": ("ranged", "proyektil"),
    "penyihir": ("ranged", "proyektil_sihir"),
    "kesatria": ("tank", "blok_berat"), "golem": ("boss", "blok_area"),
    "ubur_ubur": ("dasar", "blok_lajur"), "kepiting": ("tank", "blok_berat"),
    "hiu": ("cepat", "kejar_lajur"), "gurita": ("ranged", "proyektil_tinta"),
    "putri_duyung": ("ranged", "proyektil_sihir"),
    "naga_laut": ("boss", "blok_area"),
    "treant": ("tank", "blok_berat"), "laba_laba": ("dasar", "blok_lajur"),
    "rusa_roh": ("cepat", "kejar_lajur"),
    "peri_gelap": ("ranged", "proyektil_sihir"),
    "serigala_bayangan": ("cepat", "kejar_lajur"),
    "harpy": ("dasar", "blok_lajur"), "griffin": ("tank", "blok_berat"),
    "wyvern": ("cepat", "kejar_lajur"),
    "putri_angin": ("ranged", "proyektil_sihir"),
    "kapal_udara": ("boss", "proyektil_area"),
    "salamander": ("dasar", "blok_lajur"),
    "golem_lava": ("tank", "blok_berat"), "imp": ("ranged", "proyektil"),
    "naga_api": ("boss", "blok_area"), "phoenix": ("cepat", "kejar_lajur"),
}


def key_white(im):
    """JPG latar putih: flood-fill dari tepi, hanya putih
    terhubung tepi yang dibuang (putih di badan monster utuh)."""
    w, h = im.size
    px = im.load()
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append((x, 0)); q.append((x, h - 1))
    for y in range(h):
        q.append((0, y)); q.append((w - 1, y))
    while q:
        x, y = q.popleft()
        if seen[y * w + x]:
            continue
        r, g, b, a = px[x, y]
        if min(r, g, b) < 238:
            continue
        seen[y * w + x] = 1
        px[x, y] = (r, g, b, 0)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                q.append((nx, ny))
    return im


def components(im):
    w, h = im.size
    px = im.getchannel("A").load()
    seen = bytearray(w * h)
    comps = []
    for y in range(h):
        for x in range(w):
            if px[x, y] > 128 and not seen[y * w + x]:
                q = deque([(x, y)]); seen[y * w + x] = 1
                minx = maxx = x; miny = maxy = y; n = 0
                while q:
                    cx, cy = q.popleft(); n += 1
                    minx = min(minx, cx); maxx = max(maxx, cx)
                    miny = min(miny, cy); maxy = max(maxy, cy)
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h \
                                and not seen[ny * w + nx] and px[nx, ny] > 128:
                            seen[ny * w + nx] = 1; q.append((nx, ny))
                if n > 3000:
                    comps.append((minx, miny, maxx + 1, maxy + 1, n))
    # urut baris atas->bawah, dalam baris kiri->kanan
    comps.sort(key=lambda c: (c[1] + c[3]) / 2)
    grouped = []
    for c in comps:
        cy = (c[1] + c[3]) / 2
        if grouped and abs(cy - grouped[-1][0]) < h * 0.12:
            grouped[-1][1].append(c)
        else:
            grouped.append([cy, [c]])
    out = []
    for _, group in grouped:
        out.extend(sorted(group, key=lambda c: c[0]))
    return out


catalog = {"schema_version": 2, "status": "PROPOSED",
    "notes": "Air/elf/udara/gunung api diganti sheet baru Guren 2026-12-28 (v0.13.32); darat sheet v31. Role+pattern modular PROPOSED (docs/DESAIN-POLA-MODULAR-MONSTER.md): penempatan stage/stat belum dikunci Guren, sprite lane existing belum diganti.",
    "terrains": {"darat": "Jalan/hutan Savitania", "air": "Artanusa/laut",
                 "elf": "Kalpatara/hutan elf", "udara": "Dirgantara/langit",
                 "gunung_api": "Batuvara/gunung api"},
    "monsters": []}
for name in ["slime", "goblin", "serigala", "bandit", "penyihir",
             "kesatria", "golem"]:
    role, pattern = MODULAR[name]
    catalog["monsters"].append(
        {"id": name, "terrain": "darat", "role": role, "pattern": pattern,
         "icon": f"assets/monster_sheet_v31/darat/{name}.png"})
for terrain, fname, names in SHEETS:
    im = Image.open(BASE + fname).convert("RGBA")
    if fname.endswith(".jpg"):
        im = key_white(im)
    comps = components(im)
    print(terrain, "components", len(comps), "expected", len(names))
    if len(comps) != len(names):
        # Sheet api: ekor imp menyentuh phoenix, komponen
        # menyatu. Potong sel grid 3 atas + 2 bawah lalu trim.
        w, h = im.size
        # Garis pisah di atas ujung sayap phoenix/naga baris
        # bawah (y~300/655) agar tidak ikut terpotong ke imp.
        split = int(h * 0.455)
        cells = [(0, 0, w // 3, split), (w // 3, 0, 2 * w // 3, split),
                 (2 * w // 3, 0, w, split), (0, split, w // 2, h),
                 (w // 2, split, w, h)][:len(names)]
        comps = []
        for cx0, cy0, cx1, cy1 in cells:
            bbox = im.crop((cx0, cy0, cx1, cy1)).getchannel("A").getbbox()
            comps.append((cx0 + bbox[0], cy0 + bbox[1],
                          cx0 + bbox[2], cy0 + bbox[3], 0))
    assert len(comps) == len(names), (terrain, comps)
    os.makedirs(f"assets/monster_sheet_v32/{terrain}", exist_ok=True)
    for name, (x0, y0, x1, y1, n) in zip(names, comps):
        crop = im.crop((x0, y0, x1, y1))
        canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
        crop.thumbnail((244, 244), Image.LANCZOS)
        canvas.alpha_composite(
            crop, ((256 - crop.width) // 2, (256 - crop.height) // 2))
        path = f"assets/monster_sheet_v32/{terrain}/{name}.png"
        canvas.save(path)
        role, pattern = MODULAR[name]
        catalog["monsters"].append(
            {"id": name, "terrain": terrain, "role": role,
             "pattern": pattern, "icon": path})
        print(terrain, name, crop.size)
json.dump(catalog, open("data/monster_catalog.json", "w"),
          indent=2, ensure_ascii=False)
open("data/monster_catalog.json", "a").write("\n")
print("total", len(catalog["monsters"]))
