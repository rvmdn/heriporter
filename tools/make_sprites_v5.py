#!/usr/bin/env python3
"""Potong sprite sheet latar magenta -> PNG RGBA transparan (chroma-key + despill)."""
import os, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game")
RAW = os.path.join(BASE, "assets/sprites_v5_raw")
OUT = os.path.join(BASE, "assets/sprites_v5")
os.makedirs(OUT, exist_ok=True)

SHEETS = [
    ("media-generation-create-a-clean-2d-mobile-game-0-24c05fc1-b3aa-45b3-a372-006399f8e769.webp",
     ["heri_front", "heri_run_0", "heri_run_1", "heri_run_2",
      "heri_run_3", "heri_dash", "heri_hit", "heri_motor"], 2),
    ("media-generation-create-a-clean-2d-mobile-game-0-80236d7e-c405-41a7-868d-e260ac4596ef.webp",
     ["boss", "boss_p2", "boss_hit"], 1),
    ("media-generation-create-a-clean-2d-mobile-game-0-b378b610-e32f-41bd-b118-79bd139ca72f.webp",
     ["slime_0", "slime_1", "goblin_0", "goblin_1",
      "icon_bag", "icon_boot", "icon_cloak", "pigeon", "pigeon_fly"], 3),
]

TARGET_H = {}
for n in ["heri_front", "heri_run_0", "heri_run_1", "heri_run_2", "heri_run_3",
          "heri_dash", "heri_hit", "heri_motor"]:
    TARGET_H[n] = 512
for n in ["slime_0", "slime_1", "goblin_0", "goblin_1", "pigeon", "pigeon_fly"]:
    TARGET_H[n] = 384
for n in ["boss", "boss_p2", "boss_hit"]:
    TARGET_H[n] = 768
for n in ["icon_bag", "icon_boot", "icon_cloak"]:
    TARGET_H[n] = 256


def chroma_rgba(rgb):
    """rgb float32 HxWx3 0..255 -> RGBA float32, alpha dari keyness magenta."""
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    key = np.minimum(r, b) - g                     # magenta murni = 255
    alpha = np.clip((200.0 - key) / (200.0 - 55.0), 0.0, 1.0)
    # despill: hanya piksel tepi/semi-transparan (alpha<0.99) yang kemagentaan
    out = rgb.copy()
    spill = np.clip(key - 25.0, 0.0, None) * (alpha < 0.99)
    out[..., 0] = np.clip(r - spill, 0, 255)
    out[..., 2] = np.clip(b - spill, 0, 255)
    return np.dstack([out, alpha * 255.0])


def components(rgba, n_expected, n_rows):
    """Kelompokkan komponen alpha; komponen kecil (aura/api) ke tetangga terdekat."""
    mask = rgba[..., 3] > 127
    lab, n = ndimage.label(mask)
    objs = ndimage.find_objects(lab)
    areas = ndimage.sum(mask, lab, range(1, n + 1))
    cents = ndimage.center_of_mass(mask, lab, range(1, n + 1))
    big = [i for i in range(n) if areas[i] > 0.002 * mask.size]
    assert len(big) == n_expected, f"komponen besar {len(big)} != {n_expected} (areas={sorted(areas, reverse=True)[:12]})"
    # urutkan big per baris lalu kolom
    big.sort(key=lambda i: cents[i][0])
    per_row = n_expected // n_rows
    ordered = []
    for row in range(n_rows):
        chunk = big[row * per_row:(row + 1) * per_row]
        chunk.sort(key=lambda i: cents[i][1])
        ordered.extend(chunk)
    groups = {i: [i] for i in ordered}
    for i in range(n):
        if i in groups or areas[i] < 40:
            continue
        d = [((cents[i][0] - cents[j][0]) ** 2 + (cents[i][1] - cents[j][1]) ** 2, j) for j in ordered]
        groups[min(d)[1]].append(i)
    result = []
    for j in ordered:
        ys = [objs[i][0] for i in groups[j]]
        xs = [objs[i][1] for i in groups[j]]
        y0, y1 = min(s.start for s in ys), max(s.stop for s in ys)
        x0, x1 = min(s.start for s in xs), max(s.stop for s in xs)
        sub_lab = lab[y0:y1, x0:x1]
        keep = np.isin(sub_lab, [i + 1 for i in groups[j]])
        crop = rgba[y0:y1, x0:x1].copy()
        crop[..., 3] = np.where(keep | (crop[..., 3] <= 127), crop[..., 3], 0)
        # piksel semi-transparan di luar komponen: nolkan bila jauh dari keep
        near = ndimage.binary_dilation(keep, iterations=2)
        crop[..., 3] = np.where(near, crop[..., 3], 0)
        result.append(crop)
    return result


def finalize(crop, target_h):
    a = crop[..., 3]
    ys, xs = np.where(a > 8)
    crop = crop[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    img = Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8), "RGBA")
    # resize premultiplied agar tepi tidak berfringe
    arr = np.asarray(img).astype(np.float32)
    arr[..., :3] *= (arr[..., 3:4] / 255.0)
    pm = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    w, h = pm.size
    nw = max(1, round(w * target_h / h))
    pm = pm.resize((nw, target_h), Image.LANCZOS)
    arr = np.asarray(pm).astype(np.float32)
    alpha = arr[..., 3:4]
    arr[..., :3] = np.where(alpha > 0, arr[..., :3] * 255.0 / np.maximum(alpha, 1), 0)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    padded = Image.new("RGBA", (nw + 16, target_h + 16), (0, 0, 0, 0))
    padded.paste(img, (8, 8))
    return padded


report = {}
for fname, names, rows in SHEETS:
    rgb = np.asarray(Image.open(os.path.join(RAW, fname)).convert("RGB")).astype(np.float32)
    rgba = chroma_rgba(rgb)
    crops = components(rgba, len(names), rows)
    for name, crop in zip(names, crops):
        img = finalize(crop, TARGET_H[name])
        path = os.path.join(OUT, name + ".png")
        img.save(path)
        arr = np.asarray(img).astype(np.float32)
        vis = arr[..., 3] > 25
        key = np.minimum(arr[..., 0], arr[..., 2]) - arr[..., 1]
        report[name] = {
            "size": list(img.size), "bytes": os.path.getsize(path),
            "magentaish_px": int((vis & (key > 80)).sum()),
            "semi_px": int(((arr[..., 3] > 25) & (arr[..., 3] < 230)).sum()),
            "opaque_pct": round(100 * float((arr[..., 3] > 230).mean()), 1),
        }
        print(name, report[name])

# contact sheet: separuh gelap, separuh terang
names = [n for _, ns, _ in SHEETS for n in ns]
cols, cell = 5, 300
rows = (len(names) + cols - 1) // cols
sheet = Image.new("RGB", (cols * cell, rows * cell), (28, 28, 38))
d = ImageDraw.Draw(sheet)
for i, name in enumerate(names):
    cx, cy = (i % cols) * cell, (i // cols) * cell
    if i % 2 == 1:
        d.rectangle([cx, cy, cx + cell, cy + cell], fill=(235, 235, 230))
    im = Image.open(os.path.join(OUT, name + ".png"))
    im.thumbnail((cell - 30, cell - 44))
    sheet.paste(im, (cx + (cell - im.width) // 2, cy + 6), im)
    d.text((cx + 8, cy + cell - 24), name, fill=(255, 210, 80) if i % 2 == 0 else (30, 30, 30))
sheet.save(os.path.join(OUT, "_contact_sheet.png"))
print("contact sheet", sheet.size)
with open(os.path.join(OUT, "_report.json"), "w") as f:
    json.dump(report, f, indent=1)
