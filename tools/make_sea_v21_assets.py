#!/usr/bin/env python3
"""Proses sheet mentah Stage 21 laut: chroma-key hijau, split, trim.

Sumber: assets/sea_v21/_raw/*.webp (generate 2026-12-28).
Output: assets/sea_v21/{heri_swim_0,heri_swim_1,jellyfish,shark,
whirlpool,reef}.png transparan. heri_swim_1 = mirror heri_swim_0
(pose sheet identik; mirror membuat kayuhan bergantian).
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets/sea_v21/_raw"
OUT = ROOT / "assets/sea_v21"


def key_green(img: Image.Image) -> Image.Image:
    img = img.convert("RGBA")
    px = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, _a = px[x, y]
            # hijau murni latar + fringe: g dominan jauh di atas r,b
            if g > 120 and g > r + 45 and g > b + 45:
                px[x, y] = (r, g, b, 0)
            elif g > r + 25 and g > b + 25:
                # tepi anti-alias: desaturasi spill hijau
                px[x, y] = (r, max(r, b), b, 255)
    return img


def trim(img: Image.Image, pad: int = 8) -> Image.Image:
    bbox = img.getchannel("A").getbbox()
    if bbox is None:
        return img
    x0 = max(0, bbox[0] - pad)
    y0 = max(0, bbox[1] - pad)
    x1 = min(img.width, bbox[2] + pad)
    y1 = min(img.height, bbox[3] + pad)
    return img.crop((x0, y0, x1, y1))


def split_columns(img: Image.Image, n: int) -> list[Image.Image]:
    w = img.width // n
    return [img.crop((i * w, 0, (i + 1) * w, img.height))
            for i in range(n)]


def main() -> None:
    swim_raw = sorted(RAW.glob("*86123fc2*.webp"))[0]
    obs_raw = sorted(RAW.glob("*eb772bc9*.webp"))[0]
    swim = key_green(Image.open(swim_raw))
    left = trim(split_columns(swim, 2)[0])
    left.save(OUT / "heri_swim_0.png")
    left.transpose(Image.FLIP_LEFT_RIGHT).save(OUT / "heri_swim_1.png")
    obs = key_green(Image.open(obs_raw))
    for name, part in zip(
            ["jellyfish", "shark", "whirlpool", "reef"],
            split_columns(obs, 4)):
        trim(part).save(OUT / f"{name}.png")
    for p in sorted(OUT.glob("*.png")):
        print(p.name, Image.open(p).size)


if __name__ == "__main__":
    main()
