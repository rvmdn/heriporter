#!/usr/bin/env python3
"""Chroma-key sprite v0.7 siklus 2 (golem/mage/guard/knife) dari sheet magenta.

Pipeline sama process_v7.py: skor magenta s=min(R,B)-G -> alpha ramp ->
despill R/B -> keep komponen besar -> trim+pad -> skala sepasang frame sama
(tinggi frame tertinggi = 400px). Knife tunggal: tinggi 400px.
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game/assets/sprites_v7")
RAW = os.path.join(BASE, "_raw")
SHEETS = {
    "golem": "media-generation-create-a-2d-mobile-game-enemy-0-dc1ab73b-0f69-42ac-9f85-26a051e3ab21.webp",
    "mage": "media-generation-create-a-2d-mobile-game-enemy-0-5c2392a1-7215-46d1-bd15-f29e45da07ce.webp",
    "guard": "media-generation-create-a-2d-mobile-game-enemy-0-dc4f6c8c-effa-4038-9ce6-f74f911d6c3a.webp",
}
KNIFE = "media-generation-create-a-single-2d-mobile-game-0-1032b31f-302f-426b-9f5b-d282056cb3d7.webp"
TARGET_H = 400
PAD = 4


def key_magenta(img: Image.Image) -> Image.Image:
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    s = np.minimum(r, b) - g
    alpha = np.clip((150.0 - s) / 90.0, 0.0, 1.0)
    spill = np.maximum(0.0, s - 8.0)
    r2 = np.clip(r - spill, 0, 255)
    b2 = np.clip(b - spill, 0, 255)
    out = np.dstack([r2, g, b2, alpha * 255.0]).astype(np.uint8)
    mask = out[..., 3] > 8
    lab, n = ndimage.label(mask)
    if n > 1:
        sizes = ndimage.sum(mask, lab, range(1, n + 1))
        keep = np.where(sizes > 0.01 * sizes.max())[0] + 1
        out[~np.isin(lab, keep), 3] = 0
        print(f"  komponen: {n}, disimpan {len(keep)} "
              f"(ukuran {sorted(sizes.astype(int), reverse=True)[:6]})")
    return Image.fromarray(out, "RGBA")


def trim_pad(img: Image.Image, pad=PAD) -> Image.Image:
    bbox = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    x0, y0, x1, y1 = bbox
    x0 = max(0, x0 - pad); y0 = max(0, y0 - pad)
    x1 = min(img.width, x1 + pad); y1 = min(img.height, y1 + pad)
    return img.crop((x0, y0, x1, y1))


def split_two(img: Image.Image):
    alpha = np.asarray(img.getchannel("A"))
    col = (alpha > 8).sum(axis=0)
    mid = img.width // 2
    empty = col == 0
    assert empty.any(), "tidak ada kolom kosong untuk split"
    cand = np.where(empty)[0]
    cut = int(cand[np.argmin(np.abs(cand - mid))])
    return img.crop((0, 0, cut, img.height)), img.crop((cut, 0, img.width, img.height)), cut


def save_scaled(frames, names):
    scale = TARGET_H / max(f.height for f in frames)
    out = {}
    for name, f in zip(names, frames):
        new = (max(1, round(f.width * scale)), max(1, round(f.height * scale)))
        f = f.resize(new, Image.LANCZOS)
        arr = np.asarray(f).copy()
        arr[arr[..., 3] < 6, 3] = 0
        # despill keras sisa: cap skor magenta di 30 (tak ada warna magenta sah)
        ai = arr.astype(np.int32)
        excess = np.maximum(0, np.minimum(ai[..., 0], ai[..., 2]) - ai[..., 1] - 30)
        ai[..., 0] -= excess; ai[..., 2] -= excess
        arr = np.clip(ai, 0, 255).astype(np.uint8)
        f = Image.fromarray(arr, "RGBA")
        path = os.path.join(BASE, f"{name}.png")
        f.save(path)
        out[name] = f
        # audit fringe: piksel terlihat yang masih magenta-ish
        a = arr.astype(np.int32)
        s = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
        fringe = int(((a[..., 3] > 8) & (s > 60)).sum())
        semi = int(((a[..., 3] > 8) & (a[..., 3] < 250)).sum())
        # centroid alpha pita bawah 25% (perkiraan pusat tumpuan/kaki)
        h = arr.shape[0]
        band = arr[int(h * 0.75):, :, 3].astype(np.float64)
        cx = float((band.sum(axis=0) * np.arange(arr.shape[1])).sum() / band.sum())
        print(f"  {name}.png {f.width}x{f.height} fringe_magenta={fringe} "
              f"semi_alpha={semi} cx_bawah={cx:.0f} ({cx / f.width:.2f} lebar) -> {path}")
    return out


results = {}
for name, fname in SHEETS.items():
    sheet = Image.open(os.path.join(RAW, fname))
    keyed = key_magenta(sheet)
    left, right, cut = split_two(keyed)
    frames = [trim_pad(left), trim_pad(right)]
    print(f"{name}: sheet={sheet.size} cut_x={cut} raw_frames={[f.size for f in frames]}")
    results.update(save_scaled(frames, [f"{name}_0", f"{name}_1"]))

knife_sheet = Image.open(os.path.join(RAW, KNIFE))
knife = trim_pad(key_magenta(knife_sheet))
print(f"knife: sheet={knife_sheet.size} raw={knife.size}")
results.update(save_scaled([knife], ["knife"]))

# --- contact sheet 2: pasangan per baris (gelap/terang) + strip ukuran lajur ---
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
font_s = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
CELL_W, CELL_H = 560, 440
STRIP_H = 250
rows = [["golem_0", "golem_1"], ["mage_0", "mage_1"],
        ["guard_0", "guard_1"], ["knife", None]]
sheet = Image.new("RGB", (CELL_W * 2, CELL_H * len(rows) + STRIP_H), (26, 29, 41))
d = ImageDraw.Draw(sheet)
dark, light = (26, 29, 41), (242, 240, 233)
for r, row in enumerate(rows):
    for c, key in enumerate(row):
        cx, cy = c * CELL_W, r * CELL_H
        bg = dark if (r + c) % 2 == 0 else light
        d.rectangle([cx, cy, cx + CELL_W - 1, cy + CELL_H - 1], fill=bg)
        if key is None:
            continue
        spr = results[key]
        fit = spr.copy()
        fit.thumbnail((CELL_W - 30, CELL_H - 55), Image.LANCZOS)
        sheet.paste(fit, (cx + (CELL_W - fit.width) // 2,
                          cy + (CELL_H - 35 - fit.height) // 2), fit)
        d.text((cx + 12, cy + CELL_H - 30), f"{key}.png  {spr.width}x{spr.height}",
               font=font, fill=(240, 200, 90) if bg == dark else (90, 70, 30))
# strip lajur: latar tanah isekai, ukuran tampil yang disarankan
sy = CELL_H * len(rows)
d.rectangle([0, sy, CELL_W * 2 - 1, sy + STRIP_H - 1], fill=(196, 154, 107))
d.text((12, sy + 8), "ukuran tampil di lajur (saran skala):", font=font_s,
       fill=(60, 40, 20))
# (key, skala tampil) golem lebar ~180, mage tinggi ~155, guard tinggi frame0 ~168, knife ~68
display = [("golem_0", 0.45), ("golem_1", 0.45), ("mage_0", 0.39),
           ("mage_1", 0.39), ("guard_0", 0.42), ("guard_1", 0.42),
           ("knife", 0.17)]
x = 15
for key, sc in display:
    spr = results[key]
    w, h = round(spr.width * sc), round(spr.height * sc)
    small = spr.resize((w, h), Image.LANCZOS)
    sheet.paste(small, (x, sy + STRIP_H - 30 - h), small)
    d.text((x, sy + STRIP_H - 24), f"{key} {w}x{h}", font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 13), fill=(60, 40, 20))
    x += w + 16
print("strip lebar terpakai:", x, "dari", CELL_W * 2)
out = os.path.join(BASE, "_contact_sheet2.png")
sheet.save(out)
print("contact sheet2", sheet.size, "->", out)
