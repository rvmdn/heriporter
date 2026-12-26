#!/usr/bin/env python3
"""Icon close-up wajah Heri v0.6 siklus 2: crop wajah+rambut spike+syal
oranye+logo kubus dari sprite heri_front v5, terbaca di 48dp.

Siklus 1 punya pita jalan hitam miring yang memotong torso/logo kubus
(major QC store) — dibuang. Latar bersih satu kesatuan: gradasi teal +
lingkaran matahari oranye ber-ring lembut, torso berakhir di tepi bawah
icon tanpa garis pemotong.
Output: store/icon-512.png (512) + icon.png proyek (128)."""
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    heri = Image.open(os.path.join(
        ROOT, "assets/sprites_v5/heri_front.png")).convert("RGBA")
    # Crop kepala s.d. dada: rambut spike, wajah, syal oranye, logo kubus
    # utuh (logo berakhir ~y262 di sprite), jubah merah kiri.
    crop = heri.crop((30, 0, 286, 278))
    img = Image.new("RGB", (512, 512), (10, 66, 78))
    d = ImageDraw.Draw(img, "RGBA")
    # gradasi teal vertikal
    for y in range(512):
        t = y / 512
        d.line([(0, y), (512, y)],
               fill=(int(8 + 16 * t), int(62 + 48 * t), int(74 + 38 * t)))
    # lingkaran matahari oranye di belakang kepala + glow/ring lembut
    glow = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([52, 22, 460, 430], fill=(245, 158, 62, 120))
    img = Image.alpha_composite(
        img.convert("RGBA"), glow.filter(ImageFilter.GaussianBlur(18))
    ).convert("RGB")
    d = ImageDraw.Draw(img, "RGBA")
    d.ellipse([66, 36, 446, 416], fill=(232, 126, 44, 255))
    d.ellipse([86, 56, 426, 396], fill=(245, 158, 62, 255))
    d.ellipse([86, 56, 426, 396], outline=(255, 205, 130, 160), width=5)
    # wajah besar: crop 256x278 -> tinggi 488, dasar crop (dada/logo)
    # menempel tepi bawah icon, tanpa pita/garis pemotong.
    scale = 488 / crop.height
    face = crop.resize((round(crop.width * scale), 488), Image.LANCZOS)
    img.paste(face, ((512 - face.width) // 2, 512 - 488), face)
    img.save(os.path.join(ROOT, "store/icon-512.png"))
    img.resize((128, 128), Image.LANCZOS).save(os.path.join(ROOT, "icon.png"))
    # bukti keterbacaan 48dp: simpan pratinjau kecil di /tmp untuk audit
    img.resize((48, 48), Image.LANCZOS).resize(
        (192, 192), Image.NEAREST).save("/tmp/icon-48dp-preview.png")
    print("wrote store/icon-512.png + icon.png (128)")


if __name__ == "__main__":
    main()
