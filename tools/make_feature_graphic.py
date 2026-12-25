#!/usr/bin/env python3
"""Feature graphic Play 1024x500 dari sprite asli game.

Komposisi: judul kiri, Heri besar di tengah, segel + ring di antara
Heri dan boss, boss besar kanan. Tengah tidak kosong, teks tidak terpotong
(lebar teks diukur sebelum digambar)."""
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def font(size):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def sprite(name, size):
    im = Image.open(os.path.join(ROOT, "assets/sprites", name + ".png"))
    return im.resize(size, Image.LANCZOS)


def main():
    img = Image.new("RGB", (1024, 500), (24, 12, 40))
    d = ImageDraw.Draw(img, "RGBA")
    # latar: gradasi ungu istana -> merah, lantai arena, pilar
    for x in range(1024):
        t = x / 1024
        d.line([(x, 0), (x, 500)],
               fill=(int(120 - 70 * t), int(28 - 10 * t), int(52 + 30 * t)))
    d.ellipse([560, -160, 1120, 420], fill=(150, 60, 170, 70))
    d.rectangle([0, 408, 1024, 500], fill=(34, 22, 54))
    for lx in (430, 610, 790):
        for y in range(424, 500, 34):
            d.rectangle([lx, y, lx + 10, y + 20], fill=(190, 150, 230, 120))
    for px in (964,):
        d.rectangle([px, 60, px + 34, 430], fill=(44, 32, 70))
        d.rectangle([px - 6, 38, px + 40, 64], fill=(212, 160, 64))
        d.ellipse([px + 6, 96, px + 28, 118], fill=(255, 160, 64))

    # boss besar kanan, Heri besar tengah, segel di antara keduanya
    boss = sprite("demon_king", (400, 495))
    img.paste(boss, (612, 2), boss)
    ring = sprite("core_ring", (190, 190))
    img.paste(ring, (717, 166), ring)  # pusat inti boss redesign
    heri = sprite("heri_porter", (240, 320))  # komposit redesign (syal oranye)
    img.paste(heri, (392, 152), heri)
    seal = sprite("seal_package", (132, 132))
    img.paste(seal, (556, 286), seal)
    fire = sprite("fireball", (96, 96))
    img.paste(fire, (548, 66), fire)
    img.paste(fire.resize((70, 70), Image.LANCZOS), (880, 372),
              fire.resize((70, 70), Image.LANCZOS))

    # judul kiri (diukur, tidak terpotong)
    for text, y, size, color in (
            ("HERI PORTER", 52, 60, (246, 236, 218)),
            ("ANTAR PAKET!", 124, 60, (255, 205, 92))):
        f = font(size)
        w = d.textlength(text, font=f)
        assert 40 + w <= 560, (text, w)
        d.text((43, y + 3), text, font=f, fill=(20, 10, 16))
        d.text((40, y), text, font=f, fill=color)
    lines = ("Kurir dunia nyata,", "porter isekai Lv.0,", "lawan Raja Iblis!")
    y = 222
    for line in lines:
        d.text((40, y), line, font=font(30), fill=(255, 255, 255))
        y += 42
    # pill info bawah kiri
    pill = "20 stage  •  Offline"
    f = font(25)
    w = d.textlength(pill, font=f)
    d.rounded_rectangle([36, 420, 36 + w + 36, 472], radius=26,
                        fill=(20, 12, 32, 220), outline=(255, 205, 92), width=3)
    d.text((54, 432), pill, font=f, fill=(246, 236, 218))
    assert 36 + w + 36 <= 640

    out = os.path.join(ROOT, "store", "feature-graphic-1024x500.png")
    img.save(out)
    print("wrote", out, img.size)


if __name__ == "__main__":
    main()
