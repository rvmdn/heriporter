#!/usr/bin/env python3
"""Potong 3 sheet aset Guren v0.13.28 jadi assets/items/<id>.png:
- image-6248c53f (putih, 6x2): ransel/kristal ungu/lentera/
  tabung panah/timbangan/crossbow/pancingan/teropong/kuali/
  kecapi/kapak perang(bentuk_l)/beliung
- image-b6a6e2df (putih, 5): madu/peta/peti buah/karung/guci
- image-8790f616 (hitam, 5): keju/apel/jamur/rempah/emas
Latar dihapus flood-fill dari tepi (putih/hitam) agar highlight
putih & outline gelap di dalam ikon utuh. Kanvas mengikuti
footprint sel x256, ikon contain tanpa distorsi.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

MEDIA = Path("~/workspace/user/media_library/image").expanduser()
OUT = Path(__file__).resolve().parent.parent / "assets" / "items"

# (sheet, latar, cols, rows, [(id, kanvas_w, kanvas_h), ...] urut baris)
SHEETS = [
    ("image-6248c53f.png", "putih", 6, 2, [
        ("ransel_petualang", 512, 512), ("kristal_ungu", 256, 256),
        ("lentera", 256, 512), ("tabung_panah", 256, 512),
        ("timbangan", 512, 256), ("crossbow", 768, 512),
        ("pancingan", 512, 768), ("teropong", 512, 256),
        ("kuali_ramuan", 512, 512), ("kecapi", 512, 768),
        ("bentuk_l", 512, 768), ("beliung", 768, 512)]),
    ("image-b6a6e2df.png", "putih", 5, 1, [
        ("madu", 256, 512), ("peta", 256, 768),
        ("peti_buah", 512, 512), ("karung_gandum", 512, 512),
        ("guci", 512, 512)]),
    ("image-a5258924.png", "putih", 3, 2, [
        ("tong_anggur", 512, 768), ("zirah", 512, 768),
        ("patung", 512, 768), ("peti_kerajaan", 768, 512),
        ("mesin_mana", 768, 512), ("telur_naga", 768, 768)]),
    ("image-8790f616.png", "hitam", 5, 1, [
        ("keju", 256, 256), ("apel", 256, 256),
        ("jamur", 256, 256), ("rempah", 256, 256),
        ("emas_batangan", 512, 256)]),
]


def cut_bg(path: Path, latar: str) -> np.ndarray:
    src = Image.open(path)
    rgb = np.array(src.convert("RGB")).astype(np.int16)
    src_alpha = None
    if src.mode == "RGBA":
        # Sheet putih membawa alpha latar (b6a6 bersih 0/255,
        # 6248 gradasi 56-177 di latar, ~251 di ikon).
        src_alpha = np.array(src)[:, :, 3].astype(np.int16)
        bgmask = (src_alpha < 190) | ((rgb.min(axis=2) > 200) & ((rgb.max(axis=2) - rgb.min(axis=2)) < 35))
    elif latar == "putih":
        bgmask = (rgb.min(axis=2) > 195) & ((rgb.max(axis=2) - rgb.min(axis=2)) < 30)
    else:
        bgmask = rgb.max(axis=2) < 32
    lab, _ = ndimage.label(bgmask)
    border = set(np.unique(np.concatenate(
        [lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(border))
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    # Feather 2px tepi latar agar tidak ada halo kasar.
    near = ndimage.binary_dilation(bg, iterations=2) & ~bg
    if latar == "putih":
        lum = 255 - rgb.min(axis=2)
    else:
        lum = rgb.max(axis=2)
    alpha[near] = np.clip(lum[near] * 6, 40, 255).astype(np.uint8)
    if src_alpha is not None:
        alpha = np.where(bg, 0, np.clip((src_alpha - 180) * 4, 0, 255)).astype(np.uint8)
    return np.dstack([rgb.astype(np.uint8), alpha])


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for sheet, latar, cols, rows, items in SHEETS:
        im = cut_bg(MEDIA / sheet, latar)
        h, w = im.shape[:2]
        # Sheet 6248 dua panel 3 kolom, pusat ikon tidak rata:
        # batas kolom di titik tengah antar ikon.
        xb = [0, 350, 600, 887, 1170, 1445, 1774] if cols == 6 else \
            [i * w // cols for i in range(cols + 1)]
        for i, (name, cw, ch) in enumerate(items):
            cx, cy = i % cols, i // cols
            x0, x1 = xb[cx], xb[cx + 1]
            y0, y1 = cy * h // rows, (cy + 1) * h // rows
            cell = im[y0:y1, x0:x1].copy()
            # Buang serpihan ikon tetangga/garis pembagi yang
            # menyentuh tepi sel; komponen utama selalu disimpan.
            lab, n = ndimage.label(cell[:, :, 3] > 64)
            if n > 1:
                sizes = ndimage.sum(cell[:, :, 3] > 64, lab, range(1, n + 1))
                main = int(np.argmax(sizes)) + 1
                border = set(np.unique(np.concatenate(
                    [lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]]))) - {0, main}
                cell[np.isin(lab, list(border)), 3] = 0
            occ = (cell[:, :, 3] > 64).mean(axis=0)
            cell[:, occ > 0.9, 3] = 0
            ys, xs = np.where(cell[:, :, 3] > 64)
            crop = cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
            icon = Image.fromarray(crop)
            rot = {"teropong": -45, "emas_batangan": -25}.get(name, 0)
            if rot:
                icon = icon.rotate(rot, expand=True, resample=Image.BICUBIC)
            scale = min((cw - 16) / icon.width, (ch - 16) / icon.height)
            icon = icon.resize((round(icon.width * scale),
                                round(icon.height * scale)), Image.LANCZOS)
            canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
            canvas.paste(icon, ((cw - icon.width) // 2,
                                (ch - icon.height) // 2))
            canvas.save(OUT / f"{name}.png")
            print(name, crop.shape[1], "x", crop.shape[0], "->", cw, "x", ch)


if __name__ == "__main__":
    main()
