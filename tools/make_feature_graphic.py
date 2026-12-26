#!/usr/bin/env python3
"""Feature graphic Play 1024x500 dari sprite asli game.

Komposisi: judul kiri, Heri besar di tengah, segel + ring di antara
Heri dan boss, boss besar kanan. Tengah tidak kosong, teks tidak terpotong
(lebar teks diukur sebelum digambar)."""
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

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


def sprite_v5(name, target_h):
    im = Image.open(os.path.join(ROOT, "assets/sprites_v5", name + ".png"))
    return im.resize(
        (round(im.width * target_h / im.height), target_h), Image.LANCZOS)


def main():
    # latar v0.6: menu_bg (kota kiri + desa isekai kanan + portal jauh),
    # crop pita tengah, digelapkan agar judul/karakter tetap terbaca.
    bg = Image.open(os.path.join(
        ROOT, "assets/bg_v6/menu_bg.png")).convert("RGB")
    bg = bg.resize((1024, round(1024 * bg.height / bg.width)), Image.LANCZOS)
    img = bg.crop((0, 430, 1024, 930))
    overlay = Image.new("RGBA", (1024, 500), (24, 12, 40, 0))
    od = ImageDraw.Draw(overlay)
    for x in range(1024):
        t = x / 1024
        od.line([(x, 0), (x, 500)], fill=(24, 12, 40, int(150 + 70 * t)))
    img = Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")
    # glow ungu boss diburamkan: sambungan diagonal dua background
    # (temuan minor QC siklus 1) tidak lagi berupa tepi elips keras
    glow = Image.new("RGBA", (1024, 500), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([540, -190, 1140, 410],
                                 fill=(150, 60, 170, 64))
    img = Image.alpha_composite(
        img.convert("RGBA"), glow.filter(ImageFilter.GaussianBlur(46))
    ).convert("RGB")
    d = ImageDraw.Draw(img, "RGBA")
    # bayangan kontak lembut di bawah karakter
    for cx, rw in ((470, 150), (790, 250)):
        for scale, alpha in ((1.25, 60), (1.0, 90), (0.72, 110)):
            d.ellipse([cx - rw * scale / 2, 452 - 14 * scale,
                       cx + rw * scale / 2, 452 + 14 * scale],
                      fill=(0, 0, 0, alpha))

    # boss besar kanan, Heri tengah (kepala di bawah judul, ada ruang napas)
    boss = sprite_v5("boss", 470)
    boss_x, boss_y = 1024 - boss.width - 14, 16
    img.paste(boss, (boss_x, boss_y), boss)
    ring = sprite("core_ring", (118, 118))
    # inti boss terukur di fraksi (.465, .45) canvas sprite
    img.paste(ring, (boss_x + int(boss.width * 0.465) - 59,
                     boss_y + int(boss.height * 0.45) - 59), ring)
    heri = sprite_v5("heri_front", 302)
    img.paste(heri, (398, 178), heri)
    seal = sprite("seal_package", (104, 104))
    img.paste(seal, (552, 352), seal)
    fire = sprite("fireball", (84, 84))
    img.paste(fire, (516, 84), fire)

    # judul kiri (diukur, tidak terpotong, tidak menempel kepala Heri)
    for text, y, size, color in (
            ("HERI PORTER", 44, 56, (246, 236, 218)),
            ("ANTAR PAKET!", 110, 56, (255, 205, 92))):
        f = font(size)
        w = d.textlength(text, font=f)
        assert 40 + w <= 540, (text, w)
        d.text((43, y + 3), text, font=f, fill=(20, 10, 16))
        d.text((40, y), text, font=f, fill=color)
    lines = ("Kurir dunia nyata,", "porter isekai Lv.0,", "lawan Raja Iblis!")
    y = 196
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
