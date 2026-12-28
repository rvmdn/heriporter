#!/usr/bin/env python3
"""Potong sheet latar hitam image-0a4bc64a.png aset Guren jadi
assets/items/<id>.png transparan mengikuti footprint:
pistol_mana L kecil 3 (2x2), cangkul L besar 4 (3x2),
palu_perang T 4 (3x2), akar_mandragora S 4 (3x2).
Latar hitam dihapus flood-fill dari tepi agar bagian gelap di
dalam ikon (mulut mandragora, outline) tidak ikut terhapus.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

SRC = Path("~/workspace/user/media_library/image/image-0a4bc64a.png").expanduser()
OUT = Path(__file__).resolve().parent.parent / "assets" / "items"
# kuadran: kiri-atas, kanan-atas, kiri-bawah, kanan-bawah
# (nama, kanvas w, h, kotak potong x0,y0,x1,y1) — kuadran sheet
# tidak sejajar: kepala palu & daun mandragora menyeberang tengah.
QUAD = [("pistol_mana", 512, 512, (120, 60, 710, 430)),
        ("cangkul", 768, 512, (790, 10, 1420, 530)),
        ("palu_perang", 768, 512, (150, 430, 650, 1024)),
        ("akar_mandragora", 768, 512, (790, 440, 1420, 1024))]


def main() -> None:
    rgb = np.array(Image.open(SRC).convert("RGB")).astype(np.int16)
    dark = rgb.max(axis=2) < 32
    lab, _ = ndimage.label(dark)
    border = set(np.unique(np.concatenate(
        [lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(border))
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    # Feather 2px di tepi latar agar tidak ada halo hitam kasar.
    near = ndimage.binary_dilation(bg, iterations=2) & ~bg
    lum = rgb.max(axis=2)
    alpha[near] = np.clip(lum[near] * 6, 40, 255).astype(np.uint8)
    im = np.dstack([rgb.astype(np.uint8), alpha])

    # Sheet 2x2 rapi: potong per kuadran lalu trim bbox alpha.
    # (Outline gelap memecah connected-component, jadi bukan itu.)
    OUT.mkdir(parents=True, exist_ok=True)
    for name, w, h, (x0, y0, x1, y1) in QUAD:
        quad = im[y0:y1, x0:x1].copy()
        # Cangkul & mandragora tumpang tindih di pojok tengah-kanan:
        # buang daun mandragora dari cangkul, ujung gagang cangkul
        # dari mandragora (koordinat sheet).
        yy, xx = np.mgrid[y0:y1, x0:x1]
        if name == "cangkul":
            quad[(xx > 1050) & (yy > 430)] = 0
        elif name == "akar_mandragora":
            quad[(xx < 950) & (yy < 530)] = 0
        ys, xs = np.where(quad[:, :, 3] > 64)
        crop = quad[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        icon = Image.fromarray(crop)
        scale = min((w - 16) / icon.width, (h - 16) / icon.height)
        icon = icon.resize((round(icon.width * scale),
                            round(icon.height * scale)), Image.LANCZOS)
        canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        canvas.paste(icon, ((w - icon.width) // 2, (h - icon.height) // 2))
        canvas.save(OUT / f"{name}.png")
        print(name, crop.shape[1], "x", crop.shape[0],
              "->", OUT / f"{name}.png")


if __name__ == "__main__":
    main()
