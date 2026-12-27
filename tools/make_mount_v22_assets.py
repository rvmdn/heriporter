#!/usr/bin/env python3
"""Proses sheet mount v0.13.22: chroma-key hijau, split 2 frame, trim.

Sumber: assets/mount_v22/_raw/*.webp (generate 2026-12-28).
Output layer TERPISAH (aturan Guren, bukan gambar utuh):
  kuda_0.png, kuda_1.png        badan kuda + pelana kosong, 2 frame trot
  serigala_0.png, serigala_1.png badan serigala + pelana, 2 frame trot
  heri_rider.png                 Heri pose menunggang (tanpa mount)
Frame sepasang dinormalisasi ke kanvas sama (center-x, top-align)
agar kepala/pelana tidak melompat saat animasi berganti frame.
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets/mount_v22/_raw"
OUT = ROOT / "assets/mount_v22"

SOURCES = {
    "kuda": "*5e95b31a*.webp",
    "serigala": "*cba9db0e*.webp",
    "heri_rider": "*f5497d5e*.webp",
}


def key_green(img: Image.Image) -> Image.Image:
    img = img.convert("RGBA")
    px = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, _a = px[x, y]
            if g > 120 and g > r + 45 and g > b + 45:
                px[x, y] = (r, g, b, 0)
            elif g > r + 25 and g > b + 25:
                px[x, y] = (r, max(r, b), b, 255)
    return img


def trim(img: Image.Image, pad: int = 6) -> Image.Image:
    bbox = img.getchannel("A").getbbox()
    if bbox is None:
        return img
    return img.crop((max(0, bbox[0] - pad), max(0, bbox[1] - pad),
                     min(img.width, bbox[2] + pad),
                     min(img.height, bbox[3] + pad)))


def normalize_pair(frames: list[Image.Image]) -> list[Image.Image]:
    w = max(f.width for f in frames)
    h = max(f.height for f in frames)
    out = []
    for f in frames:
        canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        canvas.alpha_composite(f, ((w - f.width) // 2, 0))
        out.append(canvas)
    return out


def downscale(img: Image.Image, max_h: int) -> Image.Image:
    if img.height <= max_h:
        return img
    w = round(img.width * max_h / img.height)
    return img.resize((w, max_h), Image.LANCZOS)


def main() -> None:
    for name in ("kuda", "serigala"):
        raw = sorted(RAW.glob(SOURCES[name]))[0]
        sheet = key_green(Image.open(raw))
        half = sheet.width // 2
        frames = [trim(sheet.crop((0, 0, half, sheet.height))),
                  trim(sheet.crop((half, 0, sheet.width, sheet.height)))]
        frames = normalize_pair(frames)
        for i, f in enumerate(frames):
            f = downscale(f, 640)
            f.save(OUT / f"{name}_{i}.png")
            print(name, i, f.size)
    raw = sorted(RAW.glob(SOURCES["heri_rider"]))[0]
    rider = downscale(trim(key_green(Image.open(raw))), 560)
    rider.save(OUT / "heri_rider.png")
    print("heri_rider", rider.size)


if __name__ == "__main__":
    main()
