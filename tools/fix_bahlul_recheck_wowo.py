#!/usr/bin/env python3
"""Tindak lanjut cek ulang Bahlul (putaran 2, Wowo 2026-12-26).

1. Bust clone: crop ulang persegi dari portrait clone (inti segel utuh
   cx850 cy1030 r168, ring luar s.d. y~1218) — crop lama cy628+r128
   terpotong tepi bawah 620. Crop (148,0)-(1408,1260) -> 620x620:
   inti utuh dengan margin bawah ~21px, tanduk krem + mahkota utuh,
   retak gelap terbaca di render 158px.
2. Perwira penyabot: wajah bust+portrait di-anime-kan sekeluarga chibi
   barunya (raw edit di _raw_bahlul_recheck/, acuan chibi penyabot):
   senyum sopan, pin mawar ungu, tanpa seringai semi-realistis.
   Portrait tetap 480x1200, bust tetap 620x620.
3. bram_idle2 + rovan_idle2: pad bawah alpha mentah 7px -> geser isi
   naik 1px dalam kanvas yang sama (pad 8px, baseline kaki sejajar
   idle0 yang pad-nya 8px, ukuran frame seragam tidak berubah);
   strip idle diregenerasi dari frame.

Idempoten: backup pre2-* di _raw_bahlul_recheck/ adalah sumber untuk
edit prosedural; raw generate adalah sumber bust/portrait perwira.
Jalankan dari root proyek: python3 tools/fix_bahlul_recheck_wowo.py
"""
import os
import shutil

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KH = os.path.join(ROOT, "assets/karakter_hidup")
KB = os.path.join(ROOT, "concepts/karakter-baru")
RAW = os.path.join(KH, "_raw_bahlul_recheck")

RAW_PORTRAIT_PERWIRA = (
    "media-generation-edit-the-first-image-tall-full-0-"
    "165678a9-2363-4fdf-ba22-675a549c1386.webp")
RAW_BUST_PERWIRA = (
    "media-generation-edit-the-first-image-square-he-0-"
    "78577df0-de64-4465-8467-280a2779308a.webp")

# Crop bust clone dari portrait 1408x1760: inti (850,1030,r168),
# ring luar bawah y~1218, ujung tanduk atas y~15.
CLONE_CROP = (148, 0, 1408, 1260)

IDLE2 = ["chibi-party-heavy-bram", "chibi-bos15-rovan"]


def backup(path):
    """Simpan asli pre2-* sekali; kembalikan path backup."""
    dst = os.path.join(RAW, "pre2-" + os.path.basename(path))
    if not os.path.exists(dst):
        shutil.copyfile(path, dst)
    return dst


def pads(img):
    bb = img.getchannel("A").getbbox()
    return bb[0], bb[1], img.width - bb[2], img.height - bb[3]


def main():
    os.makedirs(RAW, exist_ok=True)

    # 1) Bust clone crop ulang dari portrait (inti utuh)
    bpath = os.path.join(KH, "bust-bos20-clone-raja-iblis.png")
    backup(bpath)
    portrait = Image.open(
        os.path.join(KB, "portrait-bos20-clone-raja-iblis.png")).convert("RGB")
    bust = portrait.crop(CLONE_CROP).resize((620, 620), Image.LANCZOS)
    bust.save(bpath)
    # inti di koordinat bust: cx=(850-148)*620/1260, cy=1030*620/1260,
    # r=168*620/1260 -> tepi bawah inti+ring ~599 < 620
    print(f"bust clone crop {CLONE_CROP} -> {bust.size} "
          f"inti cx345 cy507 r83 bawah~599 margin~21px")

    # 2) Perwira penyabot wajah anime (portrait + bust)
    ppath = os.path.join(KB, "portrait-perwira-penyabot.png")
    backup(ppath)
    Image.open(os.path.join(RAW, RAW_PORTRAIT_PERWIRA)).convert("RGB") \
        .resize((480, 1200), Image.LANCZOS).save(ppath)
    print("portrait perwira penyabot wajah anime -> 480x1200")
    bpath = os.path.join(KH, "bust-perwira-penyabot.png")
    backup(bpath)
    Image.open(os.path.join(RAW, RAW_BUST_PERWIRA)).convert("RGB") \
        .resize((620, 620), Image.LANCZOS).save(bpath)
    print("bust perwira penyabot wajah anime -> 620x620")

    # 3) Idle2 pad bawah 7 -> 8px (geser naik 1px, kanvas sama)
    for stem in IDLE2:
        fpath = os.path.join(KH, f"{stem}_idle2.png")
        src = Image.open(backup(fpath)).convert("RGBA")
        before = pads(src)
        canvas = Image.new("RGBA", src.size, (0, 0, 0, 0))
        canvas.paste(src, (0, -1))
        canvas.save(fpath)
        print(f"{stem}_idle2 pad {before} -> {pads(canvas)} kanvas {canvas.size}")
        # strip diregenerasi agar konsisten dengan frame baru
        frames = [Image.open(os.path.join(KH, f"{stem}_idle{i}.png"))
                  .convert("RGBA") for i in range(4)]
        strip = Image.new("RGBA", (frames[0].width * 4, frames[0].height),
                          (0, 0, 0, 0))
        for i, f in enumerate(frames):
            strip.paste(f, (i * frames[0].width, 0))
        strip.save(os.path.join(KH, f"{stem}_idle_strip.png"))
        print(f"{stem}_idle_strip diregenerasi {strip.size}")


if __name__ == "__main__":
    main()
