#!/usr/bin/env python3
"""Potong sheet ikon 1 kotak aset Guren (image-883d7440.png) jadi
assets/items/<id>.png transparan 256x256.

Urutan kiri->kanan: kecil, potion, surat, kristal, bunga,
kantong_koin, roti. Pemisahan per connected-component alpha
(ikon bunga/kantong tumpang tindih sumbu-x, jadi potong kolom
lurus akan memotong daun/koin). Remah roti (komponen kecil di
kanan) ikut roti.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

IDS = ["kecil", "potion", "surat", "kristal", "bunga", "kantong_koin", "roti"]
SRC = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(
    "~/workspace/user/media_library/image/image-883d7440.png").expanduser()
OUT = Path(__file__).resolve().parent.parent / "assets" / "items"


def main() -> None:
    im = np.array(Image.open(SRC).convert("RGBA"))
    lab, _ = ndimage.label(im[:, :, 3] > 64)
    comps = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        area = int((lab[sl] == i).sum())
        if area > 200:
            comps.append({"id": i, "x0": sl[1].start, "x1": sl[1].stop,
                          "y0": sl[0].start, "y1": sl[0].stop, "area": area})
    main_comps = sorted([c for c in comps if c["area"] > 5000],
                        key=lambda c: c["x0"])
    crumbs = [c for c in comps if c["area"] <= 5000]
    assert len(main_comps) == len(IDS), f"komponen utama {len(main_comps)} != {len(IDS)}"
    OUT.mkdir(parents=True, exist_ok=True)
    for name, comp in zip(IDS, main_comps):
        parts = [comp] + (crumbs if name == "roti" else [])
        x0 = min(p["x0"] for p in parts); x1 = max(p["x1"] for p in parts)
        y0 = min(p["y0"] for p in parts); y1 = max(p["y1"] for p in parts)
        keep = np.isin(lab, [p["id"] for p in parts])
        # Sertakan tepi semi-transparan di sekitar komponen saja,
        # bukan piksel ikon tetangga.
        keep |= ndimage.binary_dilation(keep, iterations=2) & (im[:, :, 3] > 0) & (lab == 0)
        crop = im[y0:y1, x0:x1].copy()
        crop[~keep[y0:y1, x0:x1]] = 0
        icon = Image.fromarray(crop)
        side = max(icon.size) + 16
        canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
        canvas.paste(icon, ((side - icon.width) // 2, (side - icon.height) // 2))
        canvas = canvas.resize((256, 256), Image.LANCZOS)
        canvas.save(OUT / f"{name}.png")
        print(name, icon.size, "->", OUT / f"{name}.png")


if __name__ == "__main__":
    main()
