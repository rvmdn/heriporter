#!/usr/bin/env python3
"""Fix siklus 2 style §1.8 (review silang Bahlul: rata-rata 85,2, 6/11 lolos).

Hanya 5 aset <85 yang disentuh, timpa path yang sama:
- istri-muda-raja 80: SATU desain portrait+chibi (ibu akhir 30-an, kepang
  pirang satu sisi + dress biru-teal sederhana + bros ungu kecil, kontras
  ratu yang ornate; tanpa circlet/gelombang lepas).
- kakak-ipar-bumi 82: chibi padat kaki pendek + portrait anime.
- penjaga-gerbang 83: wajah anime saja (portrait+chibi), proporsi badan
  x1,05 dan semua penanda dipertahankan.
- kakak-bumi 84: portrait redraw ber-apron warung oranye + HP, samakan
  chibi (chibi tidak disentuh).
- pemimpin-bumi 84: chibi pendek-gemuk paralel raja + frame portrait
  filigree sudut samakan wanita/bandit (bukan frame emas tebal).

Sheet mentah di concepts/_karakter_raw_siklus2/ (panel tengah sheet
292649d9 = kakak versi kepala chibi, DIBUANG; kakak diambil dari sheet
cbaac2c0 panel kanan proporsi dewasa). Backup versi siklus 1 di
concepts/_karakter_raw_siklus2/_backup_siklus1/.

Jalan: python3 tools/make_chibi_karakter_siklus2.py
"""
import glob
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_chibi_karakter_redraw import (  # noqa: E402
    HERI_H, chroma_magenta, components, finalize, guard_total_h, preview)

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game")
RAW = os.path.join(BASE, "concepts/_karakter_raw_siklus2")
OUT = os.path.join(BASE, "assets/sprites_chibi_karakter")


def raw(tag):
    hits = glob.glob(os.path.join(RAW, f"*{tag}*.webp"))
    assert len(hits) == 1, (tag, hits)
    return hits[0]


def make_chibi():
    # sheet 3 chibi magenta: istri / kakak-ipar / pemimpin
    crops = components(chroma_magenta(raw("2946ad1f")), 3)
    jobs = [("istri-muda-raja", 0.90), ("kakak-ipar-bumi", 1.0),
            ("pemimpin-bumi", 0.88)]
    for (name, scale), crop in zip(jobs, crops):
        img = finalize(crop, round(HERI_H * scale))
        img.save(os.path.join(OUT, name + ".png"))
        print(name, img.size, "skala", scale)
    # penjaga: edit wajah saja, badan tetap x1,05
    crop = components(chroma_magenta(raw("48997f5e")), 1)[0]
    img = finalize(crop, guard_total_h(crop))
    img.save(os.path.join(OUT, "penjaga-gerbang.png"))
    print("penjaga-gerbang", img.size, "badan x1,05")


def panel(tag, idx, inset=0):
    """Panel ke-idx dari sheet 3 panel 3072x1280 -> 1024x1280."""
    im = Image.open(raw(tag)).convert("RGB")
    assert im.size == (3072, 1280), im.size
    x0 = idx * 1024 + inset
    p = im.crop((x0, 0, (idx + 1) * 1024 - inset, 1280))
    return p.resize((1024, 1280), Image.LANCZOS)


def stamp_corner(img, src_corner, dst_corner, size=300):
    """Salin motif filigree sudut yang ada ke sudut yang kosong (mirror),
    feather segitiga agar menyatu dengan damask. src/dst: 'tl','tr','bl','br'.
    Hanya untuk sudut latar kosong (bukan menimpa karakter)."""
    arr = np.asarray(img).astype(np.float32)
    h, w, _ = arr.shape
    sx = 0 if src_corner[1] == "l" else w - size
    sy = 0 if src_corner[0] == "t" else h - size
    patch = arr[sy:sy + size, sx:sx + size].copy()
    if src_corner[1] != dst_corner[1]:
        patch = patch[:, ::-1]
    if src_corner[0] != dst_corner[0]:
        patch = patch[::-1]
    dx = 0 if dst_corner[1] == "l" else w - size
    dy = 0 if dst_corner[0] == "t" else h - size
    yy, xx = np.mgrid[0:size, 0:size]
    # bobot penuh di sudut tujuan, memudar ke dalam
    cx = 0 if dst_corner[1] == "l" else size - 1
    cy = 0 if dst_corner[0] == "t" else size - 1
    dist = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / size
    alpha = np.clip(1.15 - dist * 1.5, 0, 1)[..., None]
    alpha = ndimage.gaussian_filter(alpha[..., 0], 6)[..., None]
    arr[dy:dy + size, dx:dx + size] = (
        patch * alpha + arr[dy:dy + size, dx:dx + size] * (1 - alpha))
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


def clean_left_sliver(img, width=22):
    """Hapus serpihan panel sebelah (perisai penjaga) di tepi kiri panel
    pemimpin: kolom tepi diisi cermin damask bersih tepat di kanan seam,
    feather di batas kanan patch."""
    arr = np.asarray(img).astype(np.float32)
    src = arr[:, width + 2:width + 12]          # damask bersih kanan seam
    idx = [9 - (i % 10) if (i // 10) % 2 == 0 else i % 10
           for i in range(width)]
    patch = src[:, idx]
    alpha = np.linspace(1.0, 0.0, width)[None, :, None] ** 0.5
    arr[:, :width] = patch * alpha + arr[:, :width] * (1 - alpha)
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


def make_portraits():
    jobs = {
        # sheet A: istri | kakak (dibuang, kepala chibi) | kakak-ipar
        "portrait-istri-muda-raja.png": panel("292649d9", 0, inset=3),
        "portrait-kakak-ipar-bumi.png": panel("292649d9", 2, inset=3),
        # sheet B: penjaga | pemimpin | kakak (proporsi dewasa)
        "portrait-penjaga-gerbang.png": panel("cbaac2c0", 0),
        "portrait-pemimpin-bumi.png": panel("cbaac2c0", 1),
        "portrait-kakak-bumi.png": panel("cbaac2c0", 2),
    }
    # filigree sudut yang hilang di sheet B dilengkapi dari sudut pasangannya
    jobs["portrait-penjaga-gerbang.png"] = stamp_corner(
        jobs["portrait-penjaga-gerbang.png"], "tr", "tl")
    jobs["portrait-kakak-bumi.png"] = stamp_corner(
        jobs["portrait-kakak-bumi.png"], "tl", "tr")
    jobs["portrait-pemimpin-bumi.png"] = clean_left_sliver(
        jobs["portrait-pemimpin-bumi.png"])
    for name, img in jobs.items():
        img.save(os.path.join(BASE, "concepts", name))
        print(name, img.size)


if __name__ == "__main__":
    make_chibi()
    make_portraits()
    preview()
