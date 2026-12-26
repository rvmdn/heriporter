#!/usr/bin/env python3
"""Chroma-key sprite v0.7 (wolf + bandit) dari sheet latar magenta.

Pipeline: skor magenta s=min(R,B)-G -> alpha ramp -> despill R/B ->
keep largest component -> trim+pad -> skala sepasang frame sama
(tinggi frame tertinggi = 400px, sama seperti musuh sprites_v5).
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game/assets/sprites_v7")
RAW = os.path.join(BASE, "_raw")
SHEETS = {
    "wolf": "media-generation-create-a-2d-mobile-game-enemy-0-92d67adf-d779-450a-9aee-80c0b86073fa.webp",
    "bandit": "media-generation-create-a-2d-mobile-game-enemy-0-f6bfca47-f44a-430b-887e-2ca703fd16fa.webp",
}
TARGET_H = 400
PAD = 4


def key_magenta(img: Image.Image) -> Image.Image:
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    s = np.minimum(r, b) - g  # magenta murni ~255, subjek <= ~20
    alpha = np.clip((150.0 - s) / 90.0, 0.0, 1.0)
    # despill: buang kelebihan magenta dari R dan B (fringe tepi)
    spill = np.maximum(0.0, s - 8.0)
    r2 = np.clip(r - spill, 0, 255)
    b2 = np.clip(b - spill, 0, 255)
    out = np.dstack([r2, g, b2, alpha * 255.0]).astype(np.uint8)
    # buang komponen kecil (noise/sisa latar); dua pose = dua komponen besar
    mask = out[..., 3] > 8
    lab, n = ndimage.label(mask)
    if n > 1:
        sizes = ndimage.sum(mask, lab, range(1, n + 1))
        keep = np.where(sizes > 0.01 * sizes.max())[0] + 1
        out[~np.isin(lab, keep), 3] = 0
        print(f"  komponen: {n}, disimpan {len(keep)} "
              f"(ukuran {sorted(sizes.astype(int), reverse=True)[:5]})")
    return Image.fromarray(out, "RGBA")


def trim_pad(img: Image.Image, pad=PAD) -> Image.Image:
    bbox = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    x0, y0, x1, y1 = bbox
    x0 = max(0, x0 - pad); y0 = max(0, y0 - pad)
    x1 = min(img.width, x1 + pad); y1 = min(img.height, y1 + pad)
    return img.crop((x0, y0, x1, y1))


def split_two(img: Image.Image):
    """Pisah dua pose di kolom kosong (alpha~0) terdekat tengah."""
    alpha = np.asarray(img.getchannel("A"))
    col = (alpha > 8).sum(axis=0)
    mid = img.width // 2
    # cari rentang kolom kosong yang memuat/mendekati tengah
    empty = col == 0
    assert empty.any(), "tidak ada kolom kosong untuk split"
    # kolom kosong terdekat ke tengah
    cand = np.where(empty)[0]
    cut = int(cand[np.argmin(np.abs(cand - mid))])
    return img.crop((0, 0, cut, img.height)), img.crop((cut, 0, img.width, img.height)), cut


results = {}
for name, fname in SHEETS.items():
    sheet = Image.open(os.path.join(RAW, fname))
    keyed = key_magenta(sheet)
    left, right, cut = split_two(keyed)
    frames = [trim_pad(left), trim_pad(right)]
    scale = TARGET_H / max(f.height for f in frames)
    print(f"{name}: sheet={sheet.size} cut_x={cut} "
          f"raw_frames={[f.size for f in frames]} scale={scale:.3f}")
    for i, f in enumerate(frames):
        new = (max(1, round(f.width * scale)), max(1, round(f.height * scale)))
        f = f.resize(new, Image.LANCZOS)
        # bersihkan alpha sangat tipis sisa resize
        arr = np.asarray(f).copy()
        arr[arr[..., 3] < 6, 3] = 0
        f = Image.fromarray(arr, "RGBA")
        path = os.path.join(BASE, f"{name}_{i}.png")
        f.save(path)
        results[f"{name}_{i}"] = f
        print(f"  {name}_{i}.png {f.size} -> {path}")

# --- contact sheet: 2x2 besar (gelap/terang) + strip ukuran lajur ---
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
font_s = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
CELL_W, CELL_H = 480, 430
STRIP_H = 210
sheet = Image.new("RGB", (CELL_W * 2, CELL_H * 2 + STRIP_H), (26, 29, 41))
d = ImageDraw.Draw(sheet)
order = ["wolf_0", "wolf_1", "bandit_0", "bandit_1"]
bgs = [(26, 29, 41), (242, 240, 233), (242, 240, 233), (26, 29, 41)]
for idx, key in enumerate(order):
    cx, cy = (idx % 2) * CELL_W, (idx // 2) * CELL_H
    d.rectangle([cx, cy, cx + CELL_W - 1, cy + CELL_H - 1], fill=bgs[idx])
    spr = results[key]
    fit = spr.copy()
    fit.thumbnail((CELL_W - 30, CELL_H - 55), Image.LANCZOS)
    sheet.paste(fit, (cx + (CELL_W - fit.width) // 2,
                      cy + (CELL_H - 35 - fit.height) // 2), fit)
    d.text((cx + 12, cy + CELL_H - 30), f"{key}.png  {spr.width}x{spr.height}",
           font=font, fill=(240, 200, 90) if bgs[idx][0] < 100 else (90, 70, 30))
# strip lajur: latar tanah isekai, sprite tinggi ~140px (ukuran tampil)
sy = CELL_H * 2
d.rectangle([0, sy, CELL_W * 2 - 1, sy + STRIP_H - 1], fill=(196, 154, 107))
d.text((12, sy + 8), "ukuran tampil di lajur (~140px tinggi):", font=font_s,
       fill=(60, 40, 20))
x = 40
for key in order:
    spr = results[key]
    h = 140
    w = round(spr.width * h / spr.height)
    small = spr.resize((w, h), Image.LANCZOS)
    sheet.paste(small, (x, sy + STRIP_H - 18 - h), small)
    d.text((x, sy + STRIP_H - 16), key, font=font_s, fill=(60, 40, 20))
    x += w + 55
out = os.path.join(BASE, "_contact_sheet.png")
sheet.save(out)
print("contact sheet", sheet.size, "->", out)
