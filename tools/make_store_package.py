#!/usr/bin/env python3
"""Paket aset store Play Console di store-assets/.
Icon 512 RGBA close-up wajah, feature 1024x500 margin aman,
8 phone screenshot portrait 720x1280 dari render nyata."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "store-assets")
FONT = os.path.join(ROOT, "assets/fonts/LiberationSerif-Bold.ttf")
os.makedirs(OUT, exist_ok=True)


def font(s):
    return ImageFont.truetype(FONT, s)


def paste_h(base, path, cx, cy, h, alpha=255):
    im = Image.open(path).convert("RGBA")
    im = im.resize((int(im.width * h / im.height), h), Image.LANCZOS)
    if alpha < 255:
        im.putalpha(im.split()[3].point(lambda a: a * alpha // 255))
    base.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))


def icon():
    bg = Image.new("RGBA", (512, 512))
    px = bg.load()
    for y in range(512):
        t = y / 511
        for x in range(512):
            u = x / 511
            px[x, y] = (int(26 + 30 * u + 8 * t),
                        int(16 + 44 * (1 - t) + 10 * u),
                        int(58 + 30 * (1 - u) + 18 * t), 255)
    glow = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([280, 40, 560, 420], fill=(96, 200, 220, 90))
    gd.ellipse([-140, 160, 300, 560], fill=(255, 176, 84, 46))
    bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(46)))
    paste_h(bg, os.path.join(ROOT, "assets/ending_v11/portal.png"),
            416, 268, 300, 235)
    # Close-up wajah: crop kepala+dada saja, wajah dominan
    heri = Image.open(os.path.join(
        ROOT, "assets/sprites_v8_canon/heri_front_isekai.png")).convert("RGBA")
    heri = heri.crop((30, 0, 338, 330))
    heri = heri.resize((int(heri.width * 500 / heri.height), 500),
                       Image.LANCZOS)
    bg.alpha_composite(heri, (-58, 26))
    d = ImageDraw.Draw(bg)
    d.rounded_rectangle([4, 4, 508, 508], 72, outline=(232, 176, 64, 255),
                        width=10)
    d.rounded_rectangle([16, 16, 496, 496], 62,
                        outline=(255, 230, 170, 160), width=3)
    bg.save(os.path.join(OUT, "icon-512.png"))  # RGBA 32-bit


def feature():
    # v0.13.7 (2026-12-27, Wowo): latar gerbang desa isekai
    # (intro_v12/ch8) — TANPA gunung/portal ending (spoiler,
    # temuan QC-V0136 store-readiness 79). Crop pita gerbang+jalan.
    bg = Image.open(os.path.join(
        ROOT, "assets/intro_v12/ch8_gerbang_desa.png")).convert("RGBA")
    bg = bg.crop((0, 285, 720, 637)).resize((1024, 500), Image.LANCZOS)
    shade = Image.new("RGBA", (1024, 500), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shade)
    for x in range(620):
        sd.line([(x, 0), (x, 500)], fill=(14, 10, 24, int(190 * (1 - x / 620))))
    for y in range(500):
        sd.line([(0, y), (1024, y)], fill=(0, 0, 0, int(70 * max(0, (y - 330) / 170))))
    bg.alpha_composite(shade)
    # Heri utuh kiri-bawah, margin kaki 20px dari tepi bawah
    paste_h(bg, os.path.join(
        ROOT, "assets/sprites_v8_canon/heri_front_isekai.png"),
        118, 480 - 150, 300)
    d = ImageDraw.Draw(bg)
    d.text((42, 40), "HERI PORTER", font=font(72), fill=(255, 240, 205),
           stroke_width=3, stroke_fill=(40, 20, 4))
    d.text((46, 122), "KANG PAKET", font=font(56), fill=(255, 190, 84),
           stroke_width=3, stroke_fill=(40, 20, 4))
    tag = "Kurir isekai \u2022 Hindari, jangan menyerang!"
    d.rounded_rectangle([238, 210, 238 + d.textlength(tag, font=font(27)) + 36,
                         260], 25, fill=(10, 40, 44, 225),
                        outline=(232, 176, 64, 255), width=2)
    d.text((256, 220), tag, font=font(27), fill=(255, 246, 224))
    pill = "20 stage \u2022 Offline \u2022 Tanpa iklan & IAP"
    d.rounded_rectangle([238, 274, 238 + d.textlength(pill, font=font(24)) + 36,
                         320], 23, fill=(34, 18, 54, 225),
                        outline=(150, 110, 220, 255), width=2)
    d.text((256, 283), pill, font=font(24), fill=(240, 232, 255))
    bg.convert("RGB").save(os.path.join(OUT, "feature-graphic-1024x500.png"))


SHOTS = [
    # v0.13.7 finishing (2026-12-27): 8 screenshot render nyata shot
    # mode Godot 720x1280 dari previews/store-v0137/ build v0.13.7
    # (footer menu native, judul HUD bos utuh, tanpa gambar ulang). Set:
    # hasil layer isekai + CG kolor masuk; ending portal/gunung
    # KELUAR dari set store (spoiler ending, aturan publik hanya
    # "menghadapi" Raja Iblis). Icon/feature tidak diregenerasi.
    ("previews/store-v0137/menu.png", "phone-01-menu.png"),
    ("previews/store-v0137/real.png", "phone-02-tutorial-motor.png"),
    ("previews/store-v0137/isekai.png", "phone-03-gameplay-isekai.png"),
    ("previews/store-v0137/result_isekai5.png",
     "phone-04-hasil-isekai.png"),
    ("previews/store-v0137/intro_isekai_lari.png",
     "phone-05-cg-kolor.png"),
    ("previews/store-v0137/tree.png", "phone-06-skill-tree.png"),
    ("previews/store-v0137/boss10.png", "phone-07-bos-golem.png"),
    # v0.13.14: inventory polyomino masuk set store (ganti cara-main,
    # fitur tas paket lebih menjual + menutup gap QC store v0.13.13)
    ("previews/v01314/inventory.png", "phone-08-inventory-paket.png"),
]




def shots(only=None):
    for src, dst in SHOTS:
        if only and dst not in only:
            continue
        im = Image.open(os.path.join(ROOT, src)).convert("RGB")
        if im.size == (1080, 2400):
            # Crop y=180..2100: HUD utuh di atas, motor+kerucut di
            # tengah-bawah; yang dibuang hanya langit/aspal kosong.
            im = im.crop((0, 180, 1080, 2100)).resize(
                (720, 1280), Image.LANCZOS)
        im.save(os.path.join(OUT, dst), optimize=True)


def contact():
    names = ["icon-512.png", "feature-graphic-1024x500.png"] + \
            [d for _, d in SHOTS]
    thumbs = []
    for n in names:
        im = Image.open(os.path.join(OUT, n)).convert("RGB")
        im.thumbnail((300, 300))
        thumbs.append((n, im))
    W, cols = 1240, 4
    rows = (len(thumbs) + cols - 1) // cols
    sheet = Image.new("RGB", (W, rows * 340), (24, 18, 36))
    d = ImageDraw.Draw(sheet)
    for i, (n, im) in enumerate(thumbs):
        x, y = (i % cols) * 310 + 5, (i // cols) * 340 + 24
        sheet.paste(im, (x, y))
        d.text((x, y - 18), n, fill=(255, 230, 170), font=font(15))
    sheet.save(os.path.join(OUT, "preview-paket-store.png"))


if __name__ == "__main__":
    import sys
    if "--shots-only" in sys.argv:
        # Regenerasi screenshot + kontak saja; icon/feature tetap.
        shots(); contact()
    else:
        icon(); feature(); shots(); contact()
    for f in sorted(os.listdir(OUT)):
        p = os.path.join(OUT, f)
        if f.endswith(".png"):
            im = Image.open(p)
            print(f, im.size, im.mode, os.path.getsize(p))
