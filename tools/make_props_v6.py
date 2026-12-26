#!/usr/bin/env python3
"""Gambar ulang prop prosedural dengan shading + glow.

Ukuran canvas sama persis dengan aset lama agar skala gameplay tidak
berubah: coin 90, fireball 110, magic_trap 160, core_ring 220,
seal_package 140, star 100, package_* 140. Digambar 4x lalu downscale
(antialias). Siklus 2 v0.6: trap/bola api/paket dinaikkan dari vektor
datar ke gaya sprite shaded (bevel, gradasi, outline gelap, tekstur)
agar selevel sprite karakter/background v6.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets/sprites")
SS = 4


def canvas(size):
    return Image.new("RGBA", (size * SS, size * SS), (0, 0, 0, 0))


def finish(img, size, name):
    img = img.resize((size, size), Image.LANCZOS)
    img.save(os.path.join(OUT, name + ".png"))
    print(name, img.size)


def glow(base, draw_fn, blur):
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(layer))
    base.alpha_composite(layer.filter(ImageFilter.GaussianBlur(blur * SS)))


def radial(d, cx, cy, r, stops):
    """Lingkaran gradasi radial dari stops [(fraksi, warna)] luar->dalam."""
    for frac, color in stops:
        rr = r * frac
        d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=color)


def coin():
    size, img = 90, canvas(90)
    c = size * SS / 2
    glow(img, lambda d: d.ellipse([c - 40 * SS, c - 40 * SS,
                                   c + 40 * SS, c + 40 * SS],
                                  fill=(255, 200, 60, 110)), 7)
    d = ImageDraw.Draw(img)
    radial(d, c, c, 34 * SS, [(1.0, (146, 92, 18, 255)),
                              (0.92, (212, 150, 32, 255)),
                              (0.80, (248, 196, 66, 255)),
                              (0.62, (255, 220, 110, 255))])
    d.ellipse([c - 34 * SS, c - 34 * SS, c + 34 * SS, c + 34 * SS],
              outline=(110, 66, 10, 255), width=3 * SS)
    d.ellipse([c - 26 * SS, c - 26 * SS, c + 26 * SS, c + 26 * SS],
              outline=(190, 128, 26, 255), width=2 * SS)
    # emboss bintang tengah
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rr = (15 if i % 2 == 0 else 6.5) * SS
        pts.append((c + rr * math.cos(ang), c + rr * math.sin(ang)))
    d.polygon(pts, fill=(232, 168, 44, 255), outline=(150, 96, 16, 255))
    # kilau kiri-atas
    d.ellipse([c - 22 * SS, c - 27 * SS, c - 9 * SS, c - 18 * SS],
              fill=(255, 255, 230, 110))
    finish(img, size, "coin")


def _flame_tongues(d, c, r_out, r_in, color, rot, bend=0.30, n=11):
    """Lidah api melengkung (bukan bintang lurus): tiap lidah poligon
    tetes air berpangkal sempit di inti, membengkok searah rotasi,
    panjang bervariasi dan saling tumpang tindih."""
    base = r_in * 0.45
    for i in range(n):
        ang = rot + i * 2 * math.pi / n
        length = r_out * (1.0 - 0.18 * ((i * 37) % 3) / 2.0)
        tip_a = ang + bend
        pts = []
        for t in (0.0, 0.3, 0.55, 0.8, 1.0):  # sisi kiri lidah -> ujung
            a = ang + (tip_a - ang) * t
            rr = (base + (length - base) * t) * SS
            w = math.sin(t * math.pi) * 0.24
            pts.append((c + rr * math.cos(a - w), c + rr * math.sin(a - w)))
        for t in (0.8, 0.55, 0.3, 0.0):  # sisi kanan kembali ke pangkal
            a = ang + (tip_a - ang) * t
            rr = (base + (length - base) * t) * SS
            w = math.sin(t * math.pi) * 0.24
            pts.append((c + rr * math.cos(a + w), c + rr * math.sin(a + w)))
        d.polygon(pts, fill=color)


def fireball():
    size, img = 110, canvas(110)
    c = size * SS / 2
    glow(img, lambda d: d.ellipse([c - 50 * SS, c - 50 * SS,
                                   c + 50 * SS, c + 50 * SS],
                                  fill=(255, 110, 30, 140)), 9)
    d = ImageDraw.Draw(img)
    # lidah api berlapis outline merah gelap -> merah -> oranye -> kuning,
    # tiap lapis berputar offset agar tidak terbaca bintang vektor simetris
    _flame_tongues(d, c, 49, 26, (120, 26, 10, 255), 0.10)
    _flame_tongues(d, c, 46, 25, (196, 52, 18, 255), 0.10)
    _flame_tongues(d, c, 38, 21, (240, 110, 26, 255), 0.48)
    _flame_tongues(d, c, 29, 16, (252, 176, 48, 255), 0.86)
    radial(d, c, c, 18 * SS, [(1.0, (255, 196, 70, 255)),
                              (0.65, (255, 230, 150, 255)),
                              (0.35, (255, 250, 220, 255))])
    # inti putih bergeser kiri-atas (sumber cahaya) + percik bara
    d.ellipse([c - 8 * SS, c - 10 * SS, c + 3 * SS, c + 1 * SS],
              fill=(255, 255, 240, 235))
    for ang, rr, rad in ((0.6, 47, 2.6), (2.4, 45, 2.0), (4.1, 48, 2.3),
                         (5.5, 44, 1.7)):
        x, y = c + rr * SS * math.cos(ang), c + rr * SS * math.sin(ang)
        d.ellipse([x - rad * SS, y - rad * SS, x + rad * SS, y + rad * SS],
                  fill=(255, 170, 60, 255))
    finish(img, size, "fireball")


def magic_trap():
    size, img = 160, canvas(160)
    c = size * SS / 2
    glow(img, lambda d: d.ellipse([c - 74 * SS, c - 74 * SS,
                                   c + 74 * SS, c + 74 * SS],
                                  fill=(150, 70, 230, 90)), 10)
    d = ImageDraw.Draw(img)
    # cakram tanah sihir: gradasi radial gelap di tepi -> ungu terang
    # tengah (kedalaman), bukan lingkaran datar satu warna
    radial(d, c, c, 71 * SS, [(1.0, (46, 18, 84, 215)),
                              (0.88, (76, 34, 128, 200)),
                              (0.62, (104, 52, 164, 185)),
                              (0.34, (132, 76, 196, 175))])
    # bintik energi deterministik di cakram (tekstur, bukan polos)
    for i in range(46):
        ang = i * 2.39996  # golden angle
        rr = (12 + (i * 29) % 54) * SS
        x, y = c + rr * math.cos(ang), c + rr * math.sin(ang)
        rad = (1.1 + (i % 3) * 0.7) * SS
        d.ellipse([x - rad, y - rad, x + rad, y + rad],
                  fill=(216, 170, 255, 90 + (i % 4) * 30))
    # ring ber-bevel: garis gelap luar + garis terang + highlight busur atas
    for r, w, color in ((69, 6, (52, 20, 96, 255)),
                        (67, 4, (196, 130, 255, 255)),
                        (56, 4, (70, 30, 120, 255)),
                        (55, 3, (178, 116, 250, 255)),
                        (34, 4, (70, 30, 120, 255)),
                        (33, 3, (226, 186, 255, 255))):
        d.ellipse([c - r * SS, c - r * SS, c + r * SS, c + r * SS],
                  outline=color, width=w * SS)
    d.arc([c - 67 * SS, c - 67 * SS, c + 67 * SS, c + 67 * SS],
          190, 330, fill=(255, 230, 255, 220), width=2 * SS)
    # pentagram ber-glow: garis lebar transparan di bawah garis inti terang
    pts = [(c + 52 * SS * math.cos(-math.pi / 2 + i * 4 * math.pi / 5),
            c + 52 * SS * math.sin(-math.pi / 2 + i * 4 * math.pi / 5))
           for i in range(6)]
    d.line(pts, fill=(170, 90, 255, 110), width=8 * SS, joint="curve")
    d.line(pts, fill=(238, 212, 255, 255), width=3 * SS, joint="curve")
    # rune: guratan pendek bervariasi di antara dua ring luar + titik sudut
    for i in range(12):
        ang = i * math.pi / 6
        x, y = c + 61 * SS * math.cos(ang), c + 61 * SS * math.sin(ang)
        if i % 3 == 0:
            d.ellipse([x - 3.4 * SS, y - 3.4 * SS, x + 3.4 * SS, y + 3.4 * SS],
                      fill=(255, 224, 255, 255),
                      outline=(90, 40, 150, 255), width=SS)
        else:
            tx, ty = -math.sin(ang), math.cos(ang)
            ln = (3.6 if i % 3 == 1 else 2.4) * SS
            d.line([(x - tx * ln, y - ty * ln), (x + tx * ln, y + ty * ln)],
                   fill=(240, 214, 255, 255), width=2 * SS)
            d.line([(x, y), (x + math.cos(ang) * 3 * SS,
                             y + math.sin(ang) * 3 * SS)],
                   fill=(240, 214, 255, 255), width=2 * SS)
    radial(d, c, c, 14 * SS, [(1.0, (150, 70, 240, 255)),
                              (0.6, (205, 150, 255, 255)),
                              (0.3, (245, 228, 255, 255))])
    d.ellipse([c - 14 * SS, c - 14 * SS, c + 14 * SS, c + 14 * SS],
              outline=(70, 30, 120, 255), width=2 * SS)
    finish(img, size, "magic_trap")


def core_ring():
    size, img = 220, canvas(220)
    c = size * SS / 2
    glow(img, lambda d: d.ellipse([c - 104 * SS, c - 104 * SS,
                                   c + 104 * SS, c + 104 * SS],
                                  outline=(255, 180, 60, 160), width=16 * SS), 10)
    d = ImageDraw.Draw(img)
    for r, w, color in ((96, 7, (255, 196, 80, 255)),
                        (80, 4, (255, 150, 50, 230)),
                        (62, 3, (255, 226, 160, 255))):
        d.ellipse([c - r * SS, c - r * SS, c + r * SS, c + r * SS],
                  outline=color, width=w * SS)
    for i in range(8):  # segmen arc tebal bergantian
        a0 = i * 45 + 6
        d.arc([c - 88 * SS, c - 88 * SS, c + 88 * SS, c + 88 * SS],
              a0, a0 + 30, fill=(255, 220, 140, 255), width=9 * SS)
    for i in range(12):
        ang = i * math.pi / 6
        x, y = c + 71 * SS * math.cos(ang), c + 71 * SS * math.sin(ang)
        d.ellipse([x - 4 * SS, y - 4 * SS, x + 4 * SS, y + 4 * SS],
                  fill=(255, 240, 200, 255))
    finish(img, size, "core_ring")


def _package_box(d, s, top=(242, 196, 136), front_hi=(226, 172, 108),
                 front_lo=(164, 112, 60), side=(138, 92, 50)):
    """Kotak paket 3D shaded: muka depan gradasi + serat karton, sisi
    kanan gelap bergradasi, tutup atas terang + flap, outline cokelat
    gelap, bayangan kontak lembut di bawah."""
    # bayangan kontak
    d.ellipse([18 * s, 112 * s, 124 * s, 130 * s], fill=(40, 24, 10, 90))
    # muka depan gradasi vertikal
    for i in range(84):
        t = i / 84
        col = tuple(int(a + (b - a) * t)
                    for a, b in zip(front_hi, front_lo)) + (255,)
        d.line([(24 * s, (34 + i) * s), (116 * s, (34 + i) * s)],
               fill=col, width=s)
    # serat karton: guratan horizontal samar deterministik
    for i in range(26):
        y = (40 + (i * 37) % 72) * s
        x0 = (28 + (i * 53) % 60) * s
        ln = (10 + (i * 29) % 22) * s
        d.line([(x0, y), (x0 + ln, y)], fill=(120, 78, 38, 46), width=s)
    # sisi kanan gradasi diagonal (lebih gelap)
    for i in range(84):
        t = i / 84
        col = tuple(int(a + (b - a) * t)
                    for a, b in zip(side, (104, 66, 34))) + (255,)
        d.line([(116 * s, (34 + i) * s), (128 * s, (22 + i) * s)],
               fill=col, width=s)
    # tutup atas + garis flap tengah
    d.polygon([(24 * s, 34 * s), (36 * s, 22 * s), (128 * s, 22 * s),
               (116 * s, 34 * s)], fill=top + (255,))
    d.line([(70 * s, 22 * s), (70 * s, 34 * s)], fill=(150, 104, 56, 255),
           width=2 * s)
    d.line([(24 * s, 34 * s), (116 * s, 34 * s)], fill=(110, 72, 36, 255),
           width=2 * s)
    # outline + highlight tepi kiri-atas (bevel)
    d.rectangle([24 * s, 34 * s, 116 * s, 118 * s],
                outline=(92, 58, 28, 255), width=3 * s)
    d.line([(26 * s, 36 * s), (26 * s, 116 * s)], fill=(255, 226, 170, 130),
           width=2 * s)
    d.line([(116 * s, 34 * s), (128 * s, 22 * s), (128 * s, 106 * s),
            (116 * s, 118 * s)], fill=(92, 58, 28, 255), width=3 * s,
           joint="curve")
    d.line([(24 * s, 34 * s), (36 * s, 22 * s), (128 * s, 22 * s)],
           fill=(92, 58, 28, 255), width=3 * s, joint="curve")


def _tape_cross(d, s, color=(150, 104, 56), hi=(196, 146, 88)):
    """Lakban menyilang mengikuti perspektif kotak (atas+samping+depan)."""
    d.polygon([(63 * s, 22 * s), (77 * s, 22 * s), (77 * s, 34 * s),
               (63 * s, 34 * s)], fill=color + (255,))
    d.rectangle([63 * s, 34 * s, 77 * s, 118 * s], fill=color + (255,))
    d.rectangle([63 * s, 34 * s, 68 * s, 118 * s], fill=hi + (255,))
    d.rectangle([24 * s, 69 * s, 116 * s, 83 * s], fill=color + (255,))
    d.rectangle([24 * s, 69 * s, 116 * s, 74 * s], fill=hi + (255,))
    d.polygon([(116 * s, 69 * s), (128 * s, 57 * s), (128 * s, 71 * s),
               (116 * s, 83 * s)], fill=tuple(int(v * 0.78) for v in color)
              + (255,))


def _label(d, s, accent=(70, 130, 150)):
    """Label alamat kertas ber-bayangan + garis tulisan + aksen warna."""
    d.rounded_rectangle([42 * s, 88 * s, 98 * s, 112 * s], radius=3 * s,
                        fill=(60, 38, 18, 110))
    d.rounded_rectangle([40 * s, 85 * s, 96 * s, 109 * s], radius=3 * s,
                        fill=(250, 246, 232, 255),
                        outline=(120, 92, 60, 255), width=2 * s)
    d.rectangle([40 * s, 85 * s, 96 * s, 92 * s], fill=accent + (255,))
    for i, w in enumerate((44, 36, 28)):
        y = (97 + i * 5) * s
        d.line([(46 * s, y), ((46 + w) * s, y)], fill=(110, 96, 78, 255),
               width=2 * s)


def package(name, accent, tape=(150, 104, 56), tape_hi=(196, 146, 88),
            badge=None):
    size, img = 140, canvas(140)
    s = SS
    d = ImageDraw.Draw(img)
    _package_box(d, s)
    _tape_cross(d, s, tape, tape_hi)
    _label(d, s, accent)
    if badge == "fragile":  # gelas rapuh sederhana di label
        d.polygon([(84 * s, 94 * s), (92 * s, 94 * s), (90 * s, 103 * s),
                   (86 * s, 103 * s)], outline=(190, 60, 50, 255), width=2 * s)
        d.line([(88 * s, 103 * s), (88 * s, 106 * s)],
               fill=(190, 60, 50, 255), width=2 * s)
    elif badge == "fast":  # kilat mendesak
        d.polygon([(88 * s, 93 * s), (82 * s, 101 * s), (87 * s, 101 * s),
                   (84 * s, 108 * s), (93 * s, 99 * s), (88 * s, 99 * s)],
                  fill=(240, 160, 30, 255), outline=(150, 92, 14, 255))
    finish(img, size, name)


def seal_package():
    size, img = 140, canvas(140)
    s = SS
    glow(img, lambda d: d.ellipse([8 * s, 8 * s, 132 * s, 132 * s],
                                  fill=(255, 190, 80, 90)), 9)
    d = ImageDraw.Draw(img)
    _package_box(d, s)
    _tape_cross(d, s, (178, 44, 44), (220, 88, 78))
    # medali segel menyala di tengah persilangan pita
    c = 70 * s
    radial(d, c, 76 * s, 18 * s, [(1.0, (140, 84, 16, 255)),
                                  (0.8, (240, 190, 70, 255)),
                                  (0.5, (255, 232, 160, 255))])
    d.ellipse([c - 18 * s, 58 * s, c + 18 * s, 94 * s],
              outline=(104, 60, 12, 255), width=2 * s)
    d.arc([c - 15 * s, 61 * s, c + 15 * s, 91 * s], 180, 320,
          fill=(255, 248, 210, 230), width=2 * s)
    d.polygon([(c, 65 * s), (c + 8 * s, 76 * s), (c, 87 * s), (c - 8 * s, 76 * s)],
              fill=(200, 50, 50, 255), outline=(120, 24, 24, 255))
    finish(img, size, "seal_package")


def star():
    size, img = 100, canvas(100)
    c = size * SS / 2
    glow(img, lambda d: d.ellipse([c - 44 * SS, c - 44 * SS,
                                   c + 44 * SS, c + 44 * SS],
                                  fill=(255, 205, 70, 100)), 8)
    d = ImageDraw.Draw(img)
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rr = (42 if i % 2 == 0 else 18) * SS
        pts.append((c + rr * math.cos(ang), c + rr * math.sin(ang)))
    d.polygon(pts, fill=(250, 190, 52, 255), outline=(160, 104, 16, 255))
    # faset terang separuh kiri
    d.polygon([pts[0], pts[9], (c, c), pts[1]], fill=(255, 222, 120, 255))
    d.ellipse([c - 13 * SS, c - 26 * SS, c - 4 * SS, c - 17 * SS],
              fill=(255, 255, 235, 110))
    finish(img, size, "star")


if __name__ == "__main__":
    coin(); fireball(); magic_trap(); core_ring(); seal_package(); star()
    package("package_reguler", (70, 130, 150))
    package("package_mendesak", (220, 120, 30), (196, 84, 30),
            (238, 140, 70), badge="fast")
    package("package_rapuh", (190, 60, 50), (168, 120, 84),
            (208, 164, 120), badge="fragile")
