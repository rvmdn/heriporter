#!/usr/bin/env python3
"""v0.13.30: tombol panjang aset Guren (image-9eab125d.jpg)
ungu/hijau/cokelat dipotong dari kolom kiri sheet, latar putih
dibuang flood-fill dari tepi, disimpan transparan untuk
StyleBoxTexture 9-slice di button() (teks render game)."""
from PIL import Image
import numpy as np
from scipy import ndimage

SRC = "/home/hatch/workspace/user/media_library/image/image-9eab125d.jpg"
ROWS = {"ungu": (20, 186), "hijau": (207, 373), "cokelat": (389, 557)}
im = Image.open(SRC).convert("RGB")
for name, (y0, y1) in ROWS.items():
    crop = im.crop((36, y0 - 2, 1217, y1 + 3))
    arr = np.array(crop).astype(int)
    near_white = (arr.min(axis=2) > 238)
    lab, _ = ndimage.label(near_white)
    edge = set(np.unique(np.concatenate(
        [lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(edge))
    rgba = np.dstack([arr, np.where(bg, 0, 255)]).astype(np.uint8)
    # tepi anti-alias: piksel terang menempel latar dibuat
    # semi-transparan agar tidak ada fringe putih di atas UI gelap
    near_bg = ndimage.binary_dilation(bg) & ~bg
    bright = arr.min(axis=2) > 200
    rgba[near_bg & bright, 3] = 110
    out = Image.fromarray(rgba, "RGBA")
    bbox = out.getchannel("A").getbbox()
    out = out.crop(bbox)
    # Kecilkan ke 418x60: margin 9-slice Godot dalam piksel
    # tujuan, cap ornamen 180/1178 lebar -> 64px tujuan utuh.
    out = out.resize((418, 60), Image.LANCZOS)
    out.save(f"assets/ui_buttons_v30/btn_{name}.png")
    print(name, out.size)
