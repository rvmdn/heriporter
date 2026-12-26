#!/usr/bin/env python3
"""Potong sheet siklus-2 (latar magenta) -> sprite v5, timpa file lama.

Beda dari make_sprites_v5.py: alpha dari flood-fill latar yang terhubung
ke tepi gambar, bukan chroma global. Kristal ungu di dalam slime dan
jubah ungu boss yang tertutup siluet tidak ikut terhapus; hanya piksel
tepi yang di-despill. Grup frame (run/goblin/slime) diskalakan dengan
faktor SAMA agar skala badan konsisten antarframe, canvas grup seragam
tingginya dan rata bawah (baseline kaki sama).
"""
import os, json, glob
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game")
RAW = os.path.join(BASE, "assets/sprites_v5_raw/cycle2")
OUT = os.path.join(BASE, "assets/sprites_v5")

# (pola file, [(nama, grup, target_tinggi_grup)], baris layout)
SHEETS = [
    ("*1c2aefb7*.webp",
     [("heri_motor", "motor", 512)], "motor-only"),
    ("*fe067e55*.webp",
     [("boss_p2", "boss", 768), ("slime_0", "slime", 384),
      ("slime_1", "slime", 384)], "boss-slime"),
    ("*678ad5fa*.webp",
     [("heri_run_0", "run", 512), ("heri_run_1", "run", 512),
      ("heri_run_2", "run", 512), ("heri_run_3", "run", 512),
      ("goblin_0", "goblin", 384), ("goblin_1", "goblin", 384)], "grid32"),
]


def chroma_rgba(rgb):
    """Flood-fill latar magenta dari tepi; interior sprite utuh."""
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    key = np.minimum(r, b) - g
    cand = key > 70
    lab, n = ndimage.label(cand)
    border = set(np.unique(np.concatenate(
        [lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(border))
    alpha = np.full(key.shape, 255.0, np.float32)
    # piksel latar: ramp alpha dari keyness (antialias tepi)
    alpha[bg] = np.clip((175.0 - key[bg]) / 105.0, 0.0, 1.0) * 255.0
    # celah magenta yang tertutup siluet (antara syal/tas/lengan) tidak
    # terhubung ke tepi; keyness sangat tinggi tidak pernah milik sprite
    # (kristal ungu/jubah keyness-nya jauh di bawah ambang ini).
    enclosed = key > 150
    alpha[enclosed] = np.minimum(
        alpha[enclosed],
        np.clip((215.0 - key[enclosed]) / 65.0, 0.0, 1.0) * 255.0)
    out = rgb.copy()
    near_bg = ndimage.binary_dilation(bg, iterations=2)
    spill = np.clip(key - 25.0, 0.0, None) * near_bg * (alpha < 254)
    out[..., 0] = np.clip(r - spill, 0, 255)
    out[..., 2] = np.clip(b - spill, 0, 255)
    return np.dstack([out, alpha])


def components(rgba, n_expected, layout):
    mask = rgba[..., 3] > 127
    lab, n = ndimage.label(mask)
    objs = ndimage.find_objects(lab)
    areas = ndimage.sum(mask, lab, range(1, n + 1))
    cents = ndimage.center_of_mass(mask, lab, range(1, n + 1))
    big = [i for i in range(n) if areas[i] > 0.002 * mask.size]
    if layout == "motor-only":
        big = [min(big, key=lambda i: cents[i][1])]  # paling kiri
    elif layout == "boss-slime":
        boss = min(big, key=lambda i: cents[i][1])
        rest = [i for i in big if i != boss and cents[i][0] > rgba.shape[0] / 2]
        rest.sort(key=lambda i: cents[i][1])
        big = [boss] + rest[:2]
    else:  # grid32: 2 baris x 3 kolom
        big.sort(key=lambda i: cents[i][0])
        ordered = []
        for row in range(2):
            chunk = big[row * 3:(row + 1) * 3]
            chunk.sort(key=lambda i: cents[i][1])
            ordered.extend(chunk)
        big = ordered
    assert len(big) == n_expected, f"komponen {len(big)} != {n_expected}"
    groups = {i: [i] for i in big}
    for i in range(n):
        if i in groups or areas[i] < 40 or areas[i] > 0.002 * mask.size:
            continue
        d = [((cents[i][0] - cents[j][0]) ** 2 +
              (cents[i][1] - cents[j][1]) ** 2, j) for j in big]
        groups[min(d)[1]].append(i)
    result = []
    for j in big:
        ys = [objs[i][0] for i in groups[j]]
        xs = [objs[i][1] for i in groups[j]]
        y0, y1 = min(s.start for s in ys), max(s.stop for s in ys)
        x0, x1 = min(s.start for s in xs), max(s.stop for s in xs)
        sub_lab = lab[y0:y1, x0:x1]
        keep = np.isin(sub_lab, [i + 1 for i in groups[j]])
        crop = rgba[y0:y1, x0:x1].copy()
        near = ndimage.binary_dilation(keep, iterations=2)
        crop[..., 3] = np.where(near, crop[..., 3], 0)
        result.append(crop)
    return result


def trim(crop):
    ys, xs = np.where(crop[..., 3] > 8)
    return crop[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def resize_pm(crop, nw, nh):
    img = Image.fromarray(np.clip(crop, 0, 255).astype(np.uint8), "RGBA")
    arr = np.asarray(img).astype(np.float32)
    arr[..., :3] *= (arr[..., 3:4] / 255.0)
    pm = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    pm = pm.resize((nw, nh), Image.LANCZOS)
    arr = np.asarray(pm).astype(np.float32)
    alpha = arr[..., 3:4]
    arr[..., :3] = np.where(alpha > 0,
                             arr[..., :3] * 255.0 / np.maximum(alpha, 1), 0)
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def tint_crystal(img):
    """Kristal violet slime -> pink-ungu menyala, luminansi dipertahankan."""
    arr = np.asarray(img).astype(np.float32)
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    m = (arr[..., 3] > 200) & (b > 80) & (b > r + 15) & (r > g + 15)
    lum = (0.35 * r + 0.45 * g + 0.20 * b) / 255.0
    target = np.dstack([242.0, 88.0, 212.0]) * (0.35 + 0.85 * lum[..., None])
    arr[..., :3] = np.where(m[..., None],
                             0.25 * arr[..., :3] + 0.75 * target, arr[..., :3])
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def main():
    pending = {}   # grup -> [(nama, crop, target_h)]
    for pattern, specs, layout in SHEETS:
        files = glob.glob(os.path.join(RAW, pattern))
        assert len(files) == 1, (pattern, files)
        rgb = np.asarray(Image.open(files[0]).convert("RGB")).astype(np.float32)
        crops = components(chroma_rgba(rgb), len(specs), layout)
        for (name, group, target_h), crop in zip(specs, crops):
            pending.setdefault(group, []).append((name, trim(crop), target_h))

    report = {}
    for group, items in pending.items():
        target_h = items[0][2]
        # satu faktor skala untuk seluruh grup: badan tidak berubah ukuran
        scale = target_h / max(c.shape[0] for _, c, _ in items)
        canvas_h = target_h + 16
        for name, crop, _ in items:
            nh = max(1, round(crop.shape[0] * scale))
            nw = max(1, round(crop.shape[1] * scale))
            img = resize_pm(crop, nw, nh)
            if group == "slime":
                img = tint_crystal(img)
            padded = Image.new("RGBA", (nw + 16, canvas_h), (0, 0, 0, 0))
            padded.paste(img, (8, canvas_h - 8 - nh))  # rata bawah
            path = os.path.join(OUT, name + ".png")
            padded.save(path)
            arr = np.asarray(padded).astype(np.float32)
            vis = arr[..., 3] > 25
            key = np.minimum(arr[..., 0], arr[..., 2]) - arr[..., 1]
            ys, xs = np.where(arr[..., 3] > 8)
            report[name] = {
                "size": list(padded.size),
                "bbox": [int(xs.min()), int(ys.min()),
                         int(xs.max()), int(ys.max())],
                "bytes": os.path.getsize(path),
                "magentaish_px": int((vis & (key > 110)).sum()),
            }
            print(name, report[name])

    # contact sheet seluruh 20 sprite v5 (bukti inspeksi)
    names = ["heri_front", "heri_run_0", "heri_run_1", "heri_run_2",
             "heri_run_3", "heri_dash", "heri_hit", "heri_motor",
             "boss", "boss_p2", "boss_hit", "slime_0", "slime_1",
             "goblin_0", "goblin_1", "icon_bag", "icon_boot",
             "icon_cloak", "pigeon", "pigeon_fly"]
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
        d.text((cx + 8, cy + cell - 24), name,
               fill=(255, 210, 80) if i % 2 == 0 else (30, 30, 30))
    sheet.save(os.path.join(OUT, "_contact_sheet.png"))
    with open(os.path.join(OUT, "_report_cycle2.json"), "w") as f:
        json.dump(report, f, indent=1)
    print("contact sheet", sheet.size)


if __name__ == "__main__":
    main()
