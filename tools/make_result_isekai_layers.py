#!/usr/bin/env python3
"""Layer adegan hasil isekai (koreksi Guren 2026-12-27): BUKAN gambar utuh.

Layer terpisah di assets/result_v14/layer-isekai/:
  bg-guild.png                 background guild kosong 720x900
  paket-isekai-rusak.png       bintang 1-2 (kain robek/kayu retak/segel pecah)
  paket-isekai-agak-rusak.png  bintang 3-4
  paket-isekai-mulus.png       bintang 5
Karakter TIDAK dibakar: Heri + Laras dari skeleton_v4 (HumanSkeleton),
pose lengan + anchor paket di manifest.json ("layer_isekai").
Sumber mentah: assets/result_v14/_raw_isekai_wowo/*.webp (generate).
Jalankan: python3 tools/make_result_isekai_layers.py
"""
import glob
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets/result_v14/_raw_isekai_wowo"
OUT = ROOT / "assets/result_v14/layer-isekai"
OUT.mkdir(parents=True, exist_ok=True)


def find(pat):
    hits = sorted(glob.glob(str(RAW / pat)))
    assert hits, pat
    return hits[-1]


def chroma_key(im):
    """Magenta -> transparan + despill tepi."""
    a = np.asarray(im.convert("RGB")).astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # jarak ke magenta murni: r&b tinggi, g rendah
    keyness = np.minimum(r, b) - g  # >0 di area magenta
    alpha = np.clip(255 - (keyness - 40) * 4, 0, 255).astype(np.uint8)
    out = np.dstack([a.astype(np.uint8), alpha])
    # despill: turunkan r/b berlebih di piksel semi-transparan
    semi = (alpha > 0) & (alpha < 255)
    spill = np.minimum(out[..., 0], out[..., 2]).astype(np.int16) - out[..., 1]
    fix = semi & (spill > 0)
    out[..., 0] = np.where(fix, out[..., 0] - spill // 2, out[..., 0])
    out[..., 2] = np.where(fix, out[..., 2] - spill // 2, out[..., 2])
    img = Image.fromarray(out, "RGBA")
    # buang komponen kecil jauh (noise keying), sparkle mulus dipertahankan
    return img


def largest_bbox(img, thresh=128):
    a = np.asarray(img)[..., 3] > thresh
    # bbox komponen terbesar via proyeksi kasar: pakai kolom/baris padat
    cols = a.sum(axis=0)
    rows = a.sum(axis=1)
    xs = np.where(cols > 8)[0]
    ys = np.where(rows > 8)[0]
    return int(xs[0]), int(ys[0]), int(xs[-1]) + 1, int(ys[-1]) + 1


def main():
    # --- background 720x900 ---
    bg = Image.open(find("media-generation-empty-fantasy*.webp")).convert("RGB")
    bg = bg.resize((720, 900), Image.LANCZOS)
    bg.save(OUT / "bg-guild.png")
    print("bg-guild.png", bg.size)

    # --- paket 3 state dari sheet 3 panel ---
    sheet = Image.open(find("media-generation-one-wide*.webp")).convert("RGB")
    w, h = sheet.size
    names = ["paket-isekai-rusak", "paket-isekai-agak-rusak", "paket-isekai-mulus"]
    for i, name in enumerate(names):
        panel = sheet.crop((i * w // 3, 0, (i + 1) * w // 3, h))
        keyed = chroma_key(panel)
        bbox = largest_bbox(keyed)
        # normalisasi: bbox paket lebar 440, pusat bbox di pusat kanvas 512
        scale = 440.0 / (bbox[2] - bbox[0])
        resized = keyed.resize(
            (round(keyed.width * scale), round(keyed.height * scale)), Image.LANCZOS
        )
        cx = (bbox[0] + bbox[2]) / 2 * scale
        cy = (bbox[1] + bbox[3]) / 2 * scale
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        canvas.alpha_composite(resized, (round(256 - cx), round(256 - cy)))
        # rapikan alpha sisa sangat tipis
        alpha = canvas.getchannel("A").point(lambda v: 0 if v < 12 else v)
        canvas.putalpha(alpha.filter(ImageFilter.GaussianBlur(0.4)))
        canvas.save(OUT / f"{name}.png")
        print(name, "bbox", canvas.getchannel("A").getbbox())

    # --- agak-rusak: edit robekan dipertegas (2026-12-27) ---
    # Sheet asal robekannya terlalu kecil, bintang 3 terbaca sama dengan
    # mulus di lebar tampil 245. Edit dari paket agak-rusak di atas
    # magenta, siluet sama, flap robek besar + retak segel + sudut kayu
    # splinter. Normalisasi sama: bbox lebar 440, pusat di kanvas 512.
    edited = sorted(glob.glob(str(RAW / "media-generation-edit-the-first-image-keep-the-0-*.webp")))
    if edited:
        keyed = chroma_key(Image.open(edited[-1]).convert("RGB"))
        bbox = largest_bbox(keyed)
        scale = 440.0 / (bbox[2] - bbox[0])
        resized = keyed.resize(
            (round(keyed.width * scale), round(keyed.height * scale)), Image.LANCZOS
        )
        cx = (bbox[0] + bbox[2]) / 2 * scale
        cy = (bbox[1] + bbox[3]) / 2 * scale
        canvas = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
        canvas.alpha_composite(resized, (round(256 - cx), round(256 - cy)))
        alpha = canvas.getchannel("A").point(lambda v: 0 if v < 12 else v)
        canvas.putalpha(alpha.filter(ImageFilter.GaussianBlur(0.4)))
        canvas.save(OUT / "paket-isekai-agak-rusak.png")
        print("paket-isekai-agak-rusak (edit robekan) bbox",
              canvas.getchannel("A").getbbox())


if __name__ == "__main__":
    main()
