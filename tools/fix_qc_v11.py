#!/usr/bin/env python3
"""Fix QC v0.11 siklus 1 (Fufufafa): alas gunung tidak lagi garis
lurus horizontal selebar layar. Regenerasi mountain.png dari
_raw (chroma-key make_ending_v11) lalu:
- alpha feather tidak beraturan (scallop deterministik) di alas,
- bayangan kontak + puing batu + debu krem melintasi alas,
- feather ulang tepi terbawah agar puing ikut tidak beraturan.
Idempotent: selalu mulai dari _raw, bukan menumpuk di hasil lama.
Komposisi runtime (puing/debu/bayangan anak mountain_node,
boss tersembunyi penuh, retakan jagged) ada di scripts/main.gd.
"""
import glob
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
sys.path.insert(0, os.path.dirname(__file__))
from make_ending_v11 import key_magenta, trim  # noqa: E402


def feather_base(im: Image.Image) -> Image.Image:
    """Alpha alas mengikuti garis scallop, bukan garis lurus."""
    a = np.asarray(im).astype(np.float32)
    h, w = a.shape[:2]
    xs = np.arange(w, dtype=np.float32)
    # garis tepi tidak beraturan: 14..86 px dari dasar
    edge = (46.0 + 26.0 * np.sin(xs * 0.021)
            + 18.0 * np.sin(xs * 0.0073 + 1.7)
            + 10.0 * np.sin(xs * 0.055 + 0.6))
    edge = np.clip(edge, 12.0, 92.0)
    ys = np.arange(h, dtype=np.float32)[:, None]
    dist = (h - edge[None, :]) - ys  # >0 di atas garis tepi
    fade = np.clip(dist / 52.0, 0.0, 1.0)
    fade = fade * fade * (3.0 - 2.0 * fade)
    a[..., 3] *= fade
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def paint_base(im: Image.Image) -> Image.Image:
    """Bayangan kontak, puing, debu melintasi alas gunung."""
    w, h = im.size
    rng = random.Random(11)
    # bayangan kontak gelap tidak beraturan di dasar
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    for cx in range(40, w - 40, 46):
        rw = rng.randint(70, 130)
        cy = h - rng.randint(18, 52)
        sd.ellipse([cx - rw, cy - 20, cx + rw, cy + 20],
                   fill=(16, 10, 28, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(10))
    im.alpha_composite(shadow)
    # debu krem berlapis
    dust = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dust)
    for _ in range(46):
        cx = rng.randint(30, w - 30)
        cy = h - rng.randint(16, 96)
        rw = rng.randint(46, 120)
        dd.ellipse([cx - rw, cy - rw // 4, cx + rw, cy + rw // 4],
                   fill=(226, 200, 164, rng.randint(36, 84)))
    dust = dust.filter(ImageFilter.GaussianBlur(7))
    im.alpha_composite(dust)
    # puing batu berfaset melintasi garis alas
    d = ImageDraw.Draw(im)
    cols = [(92, 72, 76), (122, 92, 76), (72, 62, 96),
            (140, 106, 84), (84, 76, 88)]
    for _ in range(64):
        cx = rng.randint(24, w - 24)
        cy = h - rng.randint(14, 88)
        r = rng.randint(12, 34)
        pts = [(cx - r, cy + r * 0.55),
               (cx - r * 0.35, cy - r * 0.8),
               (cx + r * 0.5, cy - r * 0.55),
               (cx + r, cy + r * 0.5),
               (cx + r * 0.15, cy + r * 0.85)]
        d.polygon(pts, fill=cols[rng.randrange(len(cols))] + (255,))
        d.line([pts[1], pts[2]], fill=(255, 214, 170, 200), width=3)
    return im


def main() -> None:
    raw = None
    for p in sorted(glob.glob(os.path.join(
            ROOT, "assets/ending_v11/_raw/*.webp"))):
        if Image.open(p).size == (1536, 1024):
            raw = p
    assert raw, "raw gunung 1536x1024 tidak ditemukan"
    mountain = trim(key_magenta(Image.open(raw)))
    mountain = mountain.resize(
        (1100, int(mountain.height * 1100 / mountain.width)),
        Image.LANCZOS)
    mountain = feather_base(mountain)
    mountain = paint_base(mountain)
    mountain = feather_base(mountain)  # puing ikut tepi scallop
    out = os.path.join(ROOT, "assets/ending_v11/mountain.png")
    mountain.save(out, optimize=True)
    print("mountain.png", mountain.size, "alas feather+puing+debu")


if __name__ == "__main__":
    main()
