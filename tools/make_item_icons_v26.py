#!/usr/bin/env python3
"""Potong sheet ikon 2 kotak (image-ab1af883.png, kanvas 512x256)
3 kotak (image-46e1ce20.png, 768x256), sabit L kecil
(image-f86bb7e1.png, 512x512), dan 1x4 tombak/tongkat sihir
(image-d9e611ef.png, 1024x256) aset Guren jadi
assets/items/<id>.png transparan mengikuti footprint.

Layout sheet 2x2: dagger/scroll/botol_anggur/kotak_perhiasan dan
pedang/tabung_mana_cair/kain_sutra/karpet_gulung (kiri-atas,
kanan-atas, kiri-bawah, kanan-bawah). Pemisahan per
connected-component alpha agar ornamen tidak terpotong garis
kolom/baris lurus.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

MEDIA = Path("~/workspace/user/media_library/image").expanduser()
SHEETS = [
    (MEDIA / "image-ab1af883.png", 2,
     ("dagger", "scroll", "botol_anggur", "kotak_perhiasan")),
    (MEDIA / "image-46e1ce20.png", 3,
     ("pedang", "tabung_mana_cair", "kain_sutra", "karpet_gulung")),
    (MEDIA / "image-9e038aea.png", 2,
     ("kotak_kayu_besar", "tameng", "telur_monster", "buku_sihir"), 512),
]
OUT = Path(__file__).resolve().parent.parent / "assets" / "items"


def cut_sheet(src: Path, cells: int, quad: tuple, h: int = 256) -> None:
    im = np.array(Image.open(src).convert("RGBA"))
    lab, _ = ndimage.label(im[:, :, 3] > 64)
    comps = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        area = int((lab[sl] == i).sum())
        if area > 5000:
            comps.append({"id": i, "x0": sl[1].start, "x1": sl[1].stop,
                          "y0": sl[0].start, "y1": sl[0].stop, "area": area})
    assert len(comps) == 4, f"komponen utama {len(comps)} != 4"
    mid_x = im.shape[1] // 2
    mid_y = im.shape[0] // 2
    names = {}
    for c in comps:
        cx = (c["x0"] + c["x1"]) // 2
        cy = (c["y0"] + c["y1"]) // 2
        if cy < mid_y:
            names[quad[0] if cx < mid_x else quad[1]] = c
        else:
            names[quad[2] if cx < mid_x else quad[3]] = c
    assert len(names) == 4, f"pemetaan kuadran gagal: {sorted(names)}"
    OUT.mkdir(parents=True, exist_ok=True)
    for name, comp in names.items():
        keep = lab == comp["id"]
        # Sertakan tepi semi-transparan di sekitar komponen saja.
        keep |= ndimage.binary_dilation(keep, iterations=2) & (im[:, :, 3] > 0) & (lab == 0)
        crop = im[comp["y0"]:comp["y1"], comp["x0"]:comp["x1"]].copy()
        crop[~keep[comp["y0"]:comp["y1"], comp["x0"]:comp["x1"]]] = 0
        icon = Image.fromarray(crop)
        # Kanvas cells:1 mengikuti footprint, ikon utuh tanpa distorsi.
        w = 256 * cells
        scale = min((w - 16) / icon.width, (h - 16) / icon.height)
        icon = icon.resize((round(icon.width * scale), round(icon.height * scale)),
                           Image.LANCZOS)
        canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        canvas.paste(icon, ((w - icon.width) // 2, (h - icon.height) // 2))
        canvas.save(OUT / f"{name}.png")
        print(name, crop.shape[1], "x", crop.shape[0], "->", OUT / f"{name}.png")



def _save_icon(im, lab, comp_ids, name, w, h):
    keep = np.isin(lab, comp_ids)
    keep |= ndimage.binary_dilation(keep, iterations=2) & (im[:, :, 3] > 0) & (lab == 0)
    ys, xs = np.where(keep)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    crop = im[y0:y1, x0:x1].copy()
    crop[~keep[y0:y1, x0:x1]] = 0
    icon = Image.fromarray(crop)
    scale = min((w - 16) / icon.width, (h - 16) / icon.height)
    icon = icon.resize((round(icon.width * scale), round(icon.height * scale)),
                       Image.LANCZOS)
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    canvas.paste(icon, ((w - icon.width) // 2, (h - icon.height) // 2))
    canvas.save(OUT / f"{name}.png")
    print(name, x1 - x0, "x", y1 - y0, "->", OUT / f"{name}.png")


def cut_rows(src: Path, names: tuple, w: int, h: int) -> None:
    """Sheet bertumpuk vertikal: komponen besar per baris; komponen
    kecil (kristal melayang tongkat) ikut baris terdekat."""
    im = np.array(Image.open(src).convert("RGBA"))
    lab, _ = ndimage.label(im[:, :, 3] > 64)
    comps = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        area = int((lab[sl] == i).sum())
        if area > 500:
            comps.append({"id": i, "cy": (sl[0].start + sl[0].stop) // 2,
                          "area": area})
    big = sorted([c for c in comps if c["area"] > 5000], key=lambda c: c["cy"])
    assert len(big) == len(names), f"baris {len(big)} != {len(names)}"
    for name, comp in zip(names, big):
        ids = [comp["id"]] + [c["id"] for c in comps if c["area"] <= 5000
                              and abs(c["cy"] - comp["cy"]) ==
                              min(abs(c["cy"] - b["cy"]) for b in big)]
        _save_icon(im, lab, ids, name, w, h)


def main() -> None:
    for sheet in SHEETS:
        cut_sheet(*sheet)
    cut_rows(MEDIA / "image-f86bb7e1.png", ("sabit",), 512, 512)
    cut_rows(MEDIA / "image-d9e611ef.png", ("tombak", "tongkat_sihir"), 1024, 256)


if __name__ == "__main__":
    main()
