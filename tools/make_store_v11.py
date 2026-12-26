#!/usr/bin/env python3
"""Store asset v11: icon 512 (Heri canon + portal/gunung),
feature graphic 1024x500 (komposisi ending), screenshot ending.
Sumber: aset ending_v11 + screenshot render nyata v11-bossmountain."""
import os
import shutil

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
FONT = os.path.join(ROOT, "assets/fonts/LiberationSerif-Bold.ttf")


def font(size):
    return ImageFont.truetype(FONT, size)


def paste_h(base, path, cx, cy, h, alpha=255):
    im = Image.open(path).convert("RGBA")
    im = im.resize((int(im.width * h / im.height), h), Image.LANCZOS)
    if alpha < 255:
        im.putalpha(im.split()[3].point(lambda a: a * alpha // 255))
    base.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))
    return im


def icon():
    # QC v0.11 s1: latar disederhanakan (gradasi ungu-teal polos,
    # tanpa screenshot/gunung/fragmen pink) agar wajah+kacamata
    # Heri terbaca di 48dp; Heri bust besar kiri, portal kecil kanan.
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
    gd.ellipse([250, 60, 540, 430], fill=(96, 200, 220, 90))
    gd.ellipse([-120, 180, 300, 560], fill=(255, 176, 84, 46))
    bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(46)))
    paste_h(bg, os.path.join(ROOT, "assets/ending_v11/portal.png"),
            398, 272, 330, 235)
    # Heri bust: crop kepala+torso, wajah jauh lebih besar dari v11 s0
    heri = Image.open(os.path.join(
        ROOT, "assets/sprites_v8_canon/heri_front_isekai.png")).convert("RGBA")
    heri = heri.crop((24, 0, 344, 428))
    heri = heri.resize((int(heri.width * 512 / heri.height), 512),
                       Image.LANCZOS)
    bg.alpha_composite(heri, (-34, 22))
    d = ImageDraw.Draw(bg)
    d.rounded_rectangle([4, 4, 508, 508], 72, outline=(232, 176, 64, 255),
                        width=10)
    d.rounded_rectangle([16, 16, 496, 496], 62,
                        outline=(255, 230, 170, 160), width=3)
    bg.convert("RGB").save(os.path.join(ROOT, "store/icon-512-v11.png"))
    bg.convert("RGB").save(os.path.join(ROOT, "store/icon-512.png"))
    bg.convert("RGB").resize((256, 256), Image.LANCZOS).save(
        os.path.join(ROOT, "icon.png"))
    print("icon-512-v11.png (latar sederhana, Heri bust)")


def feature():
    bg = Image.open(os.path.join(
        ROOT, "screenshots/v11-bossmountain.png")).convert("RGBA")
    # crop arena+gunung, skala ke 1024x500
    bg = bg.crop((0, 215, 720, 1015)).resize((1024, 500), Image.LANCZOS)
    shade = Image.new("RGBA", (1024, 500), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shade)
    for x in range(560):
        a = int(205 * (1 - x / 560))
        sd.line([(x, 0), (x, 500)], fill=(14, 8, 28, a))
    bg.alpha_composite(shade)
    paste_h(bg, os.path.join(
        ROOT, "assets/sprites_v8_canon/heri_front_isekai.png"),
        118, 350, 276)
    paste_h(bg, os.path.join(ROOT, "assets/ending_v11/kingdom_1.png"),
            268, 414, 128)
    paste_h(bg, os.path.join(ROOT, "assets/ending_v11/hero_2.png"),
            330, 420, 118)
    d = ImageDraw.Draw(bg)
    title = "HERI PORTER"
    sub = "Antar Paket!"
    d.text((42, 52), title, font=font(76), fill=(255, 240, 205),
           stroke_width=3, stroke_fill=(40, 20, 4))
    d.text((46, 140), sub, font=font(58), fill=(255, 190, 84),
           stroke_width=3, stroke_fill=(40, 20, 4))
    tag = "Kurir isekai • Hindari, jangan menyerang!"
    d.rounded_rectangle([238, 222, 238 + d.textlength(tag, font=font(27)) + 36,
                         272], 25, fill=(10, 40, 44, 225),
                        outline=(232, 176, 64, 255), width=2)
    d.text((256, 232), tag, font=font(27), fill=(255, 246, 224))
    pill = "20 stage • Offline • Tanpa iklan & IAP"
    d.rounded_rectangle([238, 286, 238 + d.textlength(pill, font=font(24)) + 36,
                         332], 23, fill=(34, 18, 54, 225),
                        outline=(150, 110, 220, 255), width=2)
    d.text((256, 295), pill, font=font(24), fill=(240, 232, 255))
    bg.convert("RGB").save(os.path.join(
        ROOT, "store/feature-graphic-1024x500-v11.png"))
    bg.convert("RGB").save(os.path.join(
        ROOT, "store/feature-graphic-1024x500.png"))
    print("feature-graphic-1024x500-v11.png")


def main():
    icon()
    feature()
    shutil.copy(os.path.join(ROOT, "screenshots/v11-bossmountain.png"),
                os.path.join(ROOT, "store/screenshot-ending-v11.png"))
    shutil.copy(os.path.join(ROOT, "screenshots/v11-bossportal.png"),
                os.path.join(ROOT, "store/screenshot-portal-v11.png"))
    print("screenshot-ending-v11.png, screenshot-portal-v11.png")


if __name__ == "__main__":
    main()
