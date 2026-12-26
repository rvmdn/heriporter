#!/usr/bin/env python3
"""Keying background solid (teal) + normalize full-body ke template 512x640.

Flood-fill dari tepi: hanya piksel mirip warna background yang terhubung
ke border yang dibuat transparan (warna mirip di dalam karakter aman).
Hasil: bbox karakter y 3..637, center x=256 — sama seperti part heri.
Pemakaian: key_skeleton_full.py <src.png> <dst_full.png>
Lalu potong part: slice_skeleton_parts.py <nama_dir>
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

W, H = 512, 640
TOP, BOTTOM = 3, 637  # bbox template kanonis


def key_background(im: Image.Image) -> Image.Image:
    rgb = np.array(im.convert("RGB")).astype(np.int16)
    h, w, _ = rgb.shape
    corners = np.array([rgb[0, 0], rgb[0, w - 1], rgb[h - 1, 0], rgb[h - 1, w - 1]])
    bg = np.median(corners, axis=0)
    dist = np.sqrt(((rgb - bg) ** 2).sum(axis=2))
    # Kandidat background: dekat warna bg; ambil yang terhubung ke border.
    cand = dist < 60
    labels, _ = ndimage.label(cand)
    border = np.unique(np.concatenate(
        [labels[0, :], labels[-1, :], labels[:, 0], labels[:, -1]]))
    border = border[border != 0]
    bg_mask = np.isin(labels, border)
    alpha = np.where(bg_mask, 0, 255).astype(np.uint8)
    # Feather tepi 1px + despill: piksel semi dekat bg diturunkan alpha-nya.
    soft = np.clip((dist - 25) / 35.0, 0, 1)
    alpha = np.minimum(alpha, (soft * 255).astype(np.uint8))
    alpha = np.array(Image.fromarray(alpha).filter(ImageFilter.GaussianBlur(0.6)))
    out = np.dstack([rgb.astype(np.uint8), alpha])
    return Image.fromarray(out, "RGBA")


def normalize(im: Image.Image) -> Image.Image:
    bbox = im.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
    if bbox is None:
        raise SystemExit("keying gagal: tidak ada piksel karakter")
    crop = im.crop(bbox)
    scale = (BOTTOM - TOP + 1) / crop.height
    new_w = max(1, round(crop.width * scale))
    if new_w > W:  # karakter sangat lebar: fit lebar, tetap center
        scale = W / crop.width
        new_w = W
    new_h = max(1, round(crop.height * scale))
    crop = crop.resize((new_w, new_h), Image.LANCZOS)
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    x = (W - new_w) // 2
    y = BOTTOM - new_h + 1 if new_h < BOTTOM - TOP + 1 else TOP
    canvas.alpha_composite(crop, (x, y))
    return canvas


def main() -> None:
    src, dst = sys.argv[1], sys.argv[2]
    im = Image.open(src)
    print(f"{src}: {im.size} {im.mode}")
    out = normalize(key_background(im))
    os.makedirs(os.path.dirname(os.path.abspath(dst)), exist_ok=True)
    out.save(dst)
    print(f"-> {dst} bbox={out.getchannel('A').getbbox()}")


if __name__ == "__main__":
    main()
