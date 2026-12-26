#!/usr/bin/env python3
"""Sprite ending reveal klon: gunung painterly + asap segel transparan.

Sumber raw hasil generate (Bahlul, 2026-12-26) di
assets/ending_v11/_raw_reveal/: gunung di latar magenta solid,
asap segel ungu-emas di latar hitam solid. Script ini meng-key
keduanya jadi PNG transparan siap integrasi:
- mountain_reveal.png : chroma-key magenta + despill + trim
- seal_smoke.png      : luminance -> alpha (asap di atas hitam)
Jalankan: python3 tools/make_reveal_sprites.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets/ending_v11/_raw_reveal"
OUT = ROOT / "assets/ending_v11"
MTN_RAW = RAW / ("media-generation-create-a-new-isolated-game-spr-0-"
                 "c9e0bd98-8524-4dc1-a749-c215b3efbabd.webp")
SMOKE_RAW = RAW / ("media-generation-create-an-isolated-visual-effe-0-"
                   "84c2c2b4-827d-4b6c-9565-633c9aa1848c.webp")
TARGET_W = 880


def trim(img: Image.Image, pad: int = 8) -> Image.Image:
    bbox = img.getchannel("A").getbbox()
    if bbox is None:
        return img
    x0 = max(0, bbox[0] - pad)
    y0 = max(0, bbox[1] - pad)
    x1 = min(img.width, bbox[2] + pad)
    y1 = min(img.height, bbox[3] + pad)
    return img.crop((x0, y0, x1, y1))


def resize_w(img: Image.Image, w: int) -> Image.Image:
    if img.width == w:
        return img
    h = round(img.height * w / img.width)
    return img.resize((w, h), Image.LANCZOS)


def mountain() -> Image.Image:
    im = Image.open(MTN_RAW).convert("RGB")
    a = np.asarray(im).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # Magenta murni: r & b tinggi, g rendah. Jarak key dari min(r,b)-g.
    key = np.minimum(r, b) - g
    alpha = np.clip(1.0 - (key - 30.0) / 90.0, 0.0, 1.0)
    # Despill: tekan kanal magenta berlebih di piksel semi-transparan.
    excess = np.maximum(0.0, np.minimum(r, b) - g - 20.0) * (1.0 - alpha)
    r2 = np.clip(r - excess, 0, 255)
    b2 = np.clip(b - excess, 0, 255)
    out = np.dstack([r2, g, b2, alpha * 255.0]).astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    img.putalpha(img.getchannel("A").filter(ImageFilter.GaussianBlur(0.6)))
    return resize_w(trim(img), TARGET_W)


def seal_smoke() -> Image.Image:
    im = Image.open(SMOKE_RAW).convert("RGB")
    a = np.asarray(im).astype(np.float32)
    lum = a.max(axis=2)
    alpha = np.clip((lum - 6.0) / 150.0, 0.0, 1.0) ** 0.8
    # Un-premultiply kasar agar warna asap tidak menggelap di tepi.
    safe = np.maximum(alpha, 0.15)[..., None]
    rgb = np.clip(a / safe, 0, 255)
    out = np.dstack([rgb, alpha * 235.0]).astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    return resize_w(trim(img), TARGET_W)


if __name__ == "__main__":
    for name, fn in [("mountain_reveal.png", mountain),
                     ("seal_smoke.png", seal_smoke)]:
        img = fn()
        img.save(OUT / name)
        print(name, img.size)
