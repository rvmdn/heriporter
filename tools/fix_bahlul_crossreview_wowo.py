#!/usr/bin/env python3
"""Tindak lanjut cross-review Bahlul (docs/CUTSCENE-CROSSREVIEW.md, Review Bahlul).

Sumber generate baru di assets/karakter_hidup/_raw_bahlul_fix/:
1. sheet chibi 2x2 magenta: Bram / Perwira penyabot / Clone / Rovan
   (proporsi chibi Heri, mata Rovan terbuka, tanduk krem + retak inti tegas)
2. portrait 2 panel damask teal: Grubnak / Rovan (bust = crop panel)
3. sheet bust bumi 2x2: pelanggan / pengunjung-2 / pedagang / anak tetangga
   (wajah anime satu keluarga; mainan chunky transparan, tanpa berkas merah)
Plus prosedural: crop ulang bust prajurit loyal (lambang matahari terlihat),
retak inti tegas portrait+bust clone, re-pad bbox alpha 8px semua chibi baru,
regenerasi idle 4 chibi gambar ulang. Aset Bahlul & main.gd tidak disentuh.
Idempoten: backup pre-* di _raw_bahlul_fix/ adalah sumber untuk edit prosedural.
Jalankan dari root proyek: python3 tools/fix_bahlul_crossreview_wowo.py
"""
import glob
import math
import os
import random
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KH = os.path.join(ROOT, "assets/karakter_hidup")
KB = os.path.join(ROOT, "concepts/karakter-baru")
RAW = os.path.join(KH, "_raw_bahlul_fix")

SHEET_CHIBI = "media-generation-create-one-image-a-clean-2x2-g-0-1887747a-0d31-4776-a7b6-b6ab33af6916.webp"
SHEET_PORTRAIT = "media-generation-create-one-image-containing-ex-0-d798363d-d2f4-4414-bbac-5abebc36c35f.webp"
BUST_PRAJURIT = "media-generation-create-one-square-bust-portrai-0-32051b81-5c6a-442d-bc66-79f5cb5a9e7f.webp"
SHEET_BUST_BUMI = "media-generation-create-one-image-a-clean-2x2-g-0-94a7b62c-021d-4bcc-8413-da8fc8b41bec.webp"

# (kuadran, file chibi, tinggi konten chart Heri=600)
CHIBI_BARU = [
    ((0, 0), "chibi-party-heavy-bram.png", 690),       # Bram 1,15
    ((1, 0), "chibi-perwira-penyabot.png", 588),       # Penyabot 0,98
    ((0, 1), "chibi-bos20-clone-raja-iblis.png", 1320),  # Clone 2,2
    ((1, 1), "chibi-bos15-rovan.png", 630),            # Rovan 1,05
]
CHIBI_LAMA = [  # hanya re-pad 8px, gambar tidak diubah
    "chibi-party-healer-laras.png", "chibi-party-scout-taji.png",
    "chibi-prajurit-loyal.png", "chibi-bos10-grubnak.png",
]


def backup(path):
    """Simpan asli pre-* sekali; kembalikan path backup (sumber idempoten)."""
    dst = os.path.join(RAW, "pre-" + os.path.basename(path))
    if not os.path.exists(dst):
        shutil.copyfile(path, dst)
    return dst


def chroma_magenta(im):
    rgb = np.asarray(im.convert("RGB")).astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    key = np.minimum(r, b) - g
    alpha = np.clip((190.0 - key) / (190.0 - 45.0), 0.0, 1.0)
    out = rgb.copy()
    spill = np.clip(key - 20.0, 0.0, None) * (alpha < 0.99)
    out[..., 0] = np.clip(r - spill, 0, 255)
    out[..., 2] = np.clip(b - spill, 0, 255)
    return np.dstack([out, alpha * 255])


def finalize(crop, target_h):
    """Defringe + despill + resize premultiplied + padding bbox tepat 8px."""
    ys, xs = np.where(crop[..., 3] > 8)
    crop = crop[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
    m = ndimage.binary_erosion(crop[..., 3] > 127, iterations=2)
    lab, n = ndimage.label(m)
    if n > 1:  # buang serpihan lepas kecil, pertahankan prop terpisah besar
        areas = ndimage.sum(m, lab, range(1, n + 1))
        m = np.isin(lab, [i + 1 for i in range(n)
                           if areas[i] > 0.002 * m.size])
    crop[..., 3] = np.clip(
        ndimage.gaussian_filter(m.astype(np.float32), 1.0), 0, 1) * 255
    r, g, b = crop[..., 0], crop[..., 1], crop[..., 2]
    spill = np.clip(np.minimum(r, b) - g - 15, 0, None) * (crop[..., 3] < 250)
    crop[..., 0] = np.clip(r - spill, 0, 255)
    crop[..., 2] = np.clip(b - spill, 0, 255)
    arr = crop.copy()
    arr[..., :3] *= arr[..., 3:4] / 255.0
    pm = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    nw = max(1, round(pm.width * target_h / pm.height))
    pm = pm.resize((nw, target_h), Image.LANCZOS)
    arr = np.asarray(pm).astype(np.float32)
    alpha = arr[..., 3:4]
    arr[..., :3] = np.where(alpha > 0,
                            arr[..., :3] * 255.0 / np.maximum(alpha, 1), 0)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    bbox = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    img = img.crop(bbox)
    if img.height != target_h:  # defringe memangkas beberapa px; kunci chart
        img = img.resize((max(1, round(img.width * target_h / img.height)),
                          target_h), Image.LANCZOS)
    padded = Image.new("RGBA", (img.width + 16, img.height + 16), (0, 0, 0, 0))
    padded.paste(img, (8, 8))
    return padded


def repad(path):
    """Pad kanvas agar bbox alpha (ambang >8) tepat 8px semua sisi."""
    src = backup(path)
    img = Image.open(src).convert("RGBA")
    bbox = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    img = img.crop(bbox)
    padded = Image.new("RGBA", (img.width + 16, img.height + 16), (0, 0, 0, 0))
    padded.paste(img, (8, 8))
    padded.save(path)
    print(f"re-pad {os.path.basename(path)} -> {padded.size}")


def make_idle(chibi_path):
    """Idle 4 frame prosedural (spesifikasi KARAKTER-HIDUP §3), anchor kaki,
    kanvas konten+56 agar bbox frame mana pun >=8px (clone lama idle1 pad 0)."""
    base = Image.open(chibi_path).convert("RGBA")
    bbox = base.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    content = base.crop(bbox)
    cw, ch = content.width + 56, content.height + 56
    frames_spec = [  # scaleY, bob, sway derajat
        (1.0, 0, 0.0), (1.018, -5, 0.6), (0.992, 0, -0.6), (1.006, -2, 0.3)]
    stem = chibi_path[:-4]
    frames = []
    for i, (sy, bob, sway) in enumerate(frames_spec):
        scaled = content.resize(
            (content.width, max(1, round(content.height * sy))), Image.LANCZOS)
        canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        canvas.paste(scaled, (28, ch - 8 - scaled.height + bob), scaled)
        if sway:
            canvas = canvas.rotate(sway, resample=Image.BICUBIC,
                                   center=(cw / 2, ch - 8))
        canvas.save(f"{stem}_idle{i}.png")
        frames.append(canvas)
    strip = Image.new("RGBA", (cw * 4, ch), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        strip.paste(f, (i * cw, 0))
    strip.save(f"{stem}_idle_strip.png")
    print(f"idle {os.path.basename(stem)} canvas {cw}x{ch}")


def tapered_line(draw, points, w0, w1, fill):
    n = len(points) - 1
    for i in range(n):
        w = w0 + (w1 - w0) * (i / max(n - 1, 1))
        draw.line([points[i], points[i + 1]], fill=fill,
                  width=max(int(round(w)), 1))
        r = w / 2
        x, y = points[i]
        draw.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def tegaskan_retak(im, cx, cy, r, lebar):
    """Retak gelap tebal diagonal menembus inti segel (pola sama chibi clone:
    dari kanan-atas ke kiri-bawah + cabang), ring gelap penekan glow."""
    overlay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    dark = (24, 4, 14, 250)
    for rr, alpha in ((r * 1.12, 80), (r * 1.04, 110)):
        d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr],
                  outline=(26, 6, 34, alpha), width=max(4, int(lebar * 0.7)))
    d.ellipse([cx - r, cy - r, cx + r, cy + r],
              outline=(70, 10, 8, 235), width=max(3, int(lebar * 0.55)))
    main = [(cx + r * 0.92, cy - r * 0.55), (cx + r * 0.55, cy - r * 0.38),
            (cx + r * 0.62, cy - r * 0.12), (cx + r * 0.28, cy + r * 0.05),
            (cx + r * 0.34, cy + r * 0.30), (cx - r * 0.02, cy + r * 0.42),
            (cx - r * 0.38, cy + r * 0.62), (cx - r * 0.85, cy + r * 0.95)]
    tapered_line(d, [(x + lebar * 0.55, y) for x, y in main],
                 lebar * 0.22, lebar * 0.14, (255, 150, 60, 165))
    tapered_line(d, main, lebar, lebar * 0.65, dark)
    tapered_line(d, [(cx + r * 0.28, cy + r * 0.05),
                     (cx - r * 0.10, cy - r * 0.18),
                     (cx - r * 0.55, cy - r * 0.22)], lebar * 0.6, lebar * 0.25, dark)
    tapered_line(d, [(cx - r * 0.02, cy + r * 0.42),
                     (cx + r * 0.30, cy + r * 0.72),
                     (cx + r * 0.62, cy + r * 0.80)], lebar * 0.55, lebar * 0.22, dark)
    d.ellipse([cx - lebar * 0.7, cy - lebar * 0.7,
               cx + lebar * 0.7, cy + lebar * 0.7], fill=dark)
    rng = random.Random(11)
    for (x1, y1), (x2, y2) in zip(main, main[1:]):
        for _ in range(16):
            t = rng.random()
            x = x1 + (x2 - x1) * t + rng.uniform(-lebar * 0.3, lebar * 0.3)
            y = y1 + (y2 - y1) * t + rng.uniform(-lebar * 0.3, lebar * 0.3)
            rr = rng.uniform(0.8, lebar * 0.16)
            d.ellipse([x - rr, y - rr, x + rr, y + rr],
                      fill=(255, rng.randint(90, 150), 40, rng.randint(90, 180)))
    overlay = overlay.filter(ImageFilter.GaussianBlur(0.7))
    return Image.alpha_composite(im.convert("RGBA"), overlay).convert("RGB")


def main():
    os.makedirs(RAW, exist_ok=True)

    # 1) Chibi gambar ulang dari sheet magenta
    sheet = Image.open(os.path.join(RAW, SHEET_CHIBI)).convert("RGB")
    qw, qh = sheet.width // 2, sheet.height // 2
    for (qx, qy), name, target_h in CHIBI_BARU:
        path = os.path.join(KH, name)
        backup(path)
        for old in glob.glob(path[:-4] + "_idle*.png"):
            backup(old)
        quad = sheet.crop((qx * qw, qy * qh, (qx + 1) * qw, (qy + 1) * qh))
        img = finalize(chroma_magenta(quad), target_h)
        img.save(path)
        print(f"chibi {name} -> {img.size} (konten {target_h})")
        make_idle(path)

    # 2) Re-pad chibi baru lain (gambar tidak diubah)
    for name in CHIBI_LAMA:
        repad(os.path.join(KH, name))

    # 3) Portrait + bust Grubnak/Rovan latar damask teal
    panels = Image.open(os.path.join(RAW, SHEET_PORTRAIT)).convert("RGB")
    pw = panels.width // 2
    # (panel, portrait, bust, crop bust dari panel mentah)
    for idx, portrait, bust, crop in [
            (0, "portrait-bos10-grubnak.png", "bust-bos10-grubnak.png",
             (30, 0, 630, 600)),
            (1, "portrait-bos15-rovan.png", "bust-bos15-rovan.png",
             (90, 0, 690, 600))]:
        panel = panels.crop((idx * pw, 0, (idx + 1) * pw, panels.height))
        ppath = os.path.join(KB, portrait)
        backup(ppath)
        panel.resize((480, 1200), Image.LANCZOS).save(ppath)
        bpath = os.path.join(KH, bust)
        backup(bpath)
        panel.crop(crop).resize((620, 620), Image.LANCZOS).save(bpath)
        print(f"damask {portrait} + {bust}")

    # 4) Bust bumi anime + mainan chunky dari sheet 2x2 (inset divider putih)
    sheet = Image.open(os.path.join(RAW, SHEET_BUST_BUMI)).convert("RGB")
    qw, qh = sheet.width // 2, sheet.height // 2
    for (qx, qy), name in [((0, 0), "bust-pelanggan.png"),
                           ((1, 0), "bust-pengunjung-warung-2.png"),
                           ((0, 1), "bust-pedagang-mencurigakan.png"),
                           ((1, 1), "bust-anak-tetangga.png")]:
        path = os.path.join(KH, name)
        backup(path)
        quad = sheet.crop((qx * qw + 6, qy * qh + 6,
                           (qx + 1) * qw - 6, (qy + 1) * qh - 6))
        quad.resize((620, 620), Image.LANCZOS).save(path)
        print(f"bust bumi {name}")

    # 5) Bust prajurit loyal framing lebih lebar, lambang matahari terlihat.
    # Crop persegi portrait mustahil: puncak helm y~55, lambang y~610-750
    # (jarak >480px lebar portrait), jadi generate ulang framing bust.
    bpath = os.path.join(KH, "bust-prajurit-loyal.png")
    backup(bpath)
    Image.open(os.path.join(RAW, BUST_PRAJURIT)).convert("RGB").resize(
        (620, 620), Image.LANCZOS).save(bpath)
    print("bust prajurit loyal framing lebar")

    # 6) Retak inti tegas portrait + bust clone (konsisten chibi baru)
    ppath = os.path.join(KB, "portrait-bos20-clone-raja-iblis.png")
    im = Image.open(backup(ppath)).convert("RGB")
    tegaskan_retak(im, cx=850, cy=1030, r=168, lebar=26).save(ppath)
    bpath = os.path.join(KH, "bust-bos20-clone-raja-iblis.png")
    im = Image.open(backup(bpath)).convert("RGB")
    tegaskan_retak(im, cx=375, cy=628, r=128, lebar=15).save(bpath)
    print("retak inti clone portrait+bust ditegaskan")


if __name__ == "__main__":
    main()
