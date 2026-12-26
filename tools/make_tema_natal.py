#!/usr/bin/env python3
"""Aset dekorasi tema contoh Natal (Bahlul menyambi, 2026-12-26).

Programatis PIL, supersample 4x, transparan, satu palet
merah-hijau-emas (+ krem untuk salju/bulu). Ukuran kecil agar APK
tidak bengkak. Output: assets/themes/natal/*.png +
previews/preview-tema-natal-aset.png. Belum di-wire ke scripts/*.gd;
integrasi tema (loader + penempatan) adalah pekerjaan terpisah.
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "themes", "natal")
PREVIEW = os.path.join(ROOT, "previews", "preview-tema-natal-aset.png")
SS = 4

# --- satu palet merah-hijau-emas (+ krem netral salju/bulu) ---
RED = (192, 32, 40, 255)
RED_D = (138, 20, 28, 255)
RED_L = (224, 74, 74, 255)
GREEN = (27, 107, 58, 255)
GREEN_D = (16, 71, 40, 255)
GREEN_L = (52, 150, 84, 255)
GOLD = (232, 178, 58, 255)
GOLD_D = (176, 124, 28, 255)
GOLD_L = (250, 216, 120, 255)
CREAM = (253, 248, 235, 255)
CREAM_D = (226, 214, 188, 255)
INK = (46, 32, 22, 255)  # outline cokelat tua (turunan emas gelap)


def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))


def finish(img, name):
    w, h = img.size[0] // SS, img.size[1] // SS
    img = img.resize((w, h), Image.LANCZOS)
    img = img.quantize(colors=192, method=Image.FASTOCTREE).convert("RGBA")
    path = os.path.join(OUT, name)
    img.save(path, optimize=True)
    print(f"{name:28s} {w}x{h}  {os.path.getsize(path)} B")
    return img


def S(v):
    return v * SS


def line(d, pts, fill, width):
    d.line([(S(x), S(y)) for x, y in pts], fill=fill, width=int(S(width)),
           joint="curve")
    r = S(width) / 2
    for x, y in (pts[0], pts[-1]):
        d.ellipse([S(x) - r, S(y) - r, S(x) + r, S(y) + r], fill=fill)


def poly(d, pts, fill, outline=None, width=2.0):
    d.polygon([(S(x), S(y)) for x, y in pts], fill=fill)
    if outline:
        line(d, list(pts) + [pts[0]], outline, width)


def ell(d, box, fill, outline=None, width=2.0):
    d.ellipse([S(v) for v in box], fill=fill,
              outline=outline, width=int(S(width)) if outline else 1)


def rrect(d, box, radius, fill, outline=None, width=2.0):
    d.rounded_rectangle([S(v) for v in box], radius=S(radius), fill=fill,
                        outline=outline, width=int(S(width)) if outline else 1)


def star_pts(cx, cy, r_out, r_in, rot=-90):
    pts = []
    for i in range(10):
        r = r_out if i % 2 == 0 else r_in
        a = math.radians(rot + i * 36)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def bow(d, cx, cy, w=16, h=11, fill=RED, dark=RED_D):
    """Pita simpul dua loop + dua ekor."""
    for sgn in (-1, 1):
        poly(d, [(cx, cy), (cx + sgn * w, cy - h * 0.75),
                 (cx + sgn * w, cy + h * 0.75)], fill, dark, 1.8)
        poly(d, [(cx + sgn * 2, cy + 3), (cx + sgn * (w * 0.62), cy + h + 7),
                 (cx + sgn * (w * 0.30), cy + h + 3)], fill, dark, 1.6)
    ell(d, [cx - 4.5, cy - 4.5, cx + 4.5, cy + 4.5], dark)


def holly(d, cx, cy, scale=1.0, flip=1):
    for ang in (-38, 0, 38):
        a = math.radians(ang - 90)
        tip = (cx + flip * 17 * scale * math.cos(a),
               cy + 17 * scale * math.sin(a))
        side = math.radians(ang)
        p1 = (cx + flip * 6 * scale * math.cos(side),
              cy + 6 * scale * math.sin(side))
        p2 = (cx - flip * 6 * scale * math.cos(side),
              cy - 6 * scale * math.sin(side))
        poly(d, [(cx, cy), p1, tip, p2], GREEN, GREEN_D, 1.5)
    for dx, dy in ((-4, 3), (4, 3), (0, 7)):
        ell(d, [cx + dx * scale - 3.4 * scale, cy + dy * scale - 3.4 * scale,
                cx + dx * scale + 3.4 * scale, cy + dy * scale + 3.4 * scale],
            RED, RED_D, 1.2)
        ell(d, [cx + dx * scale - 1.6 * scale, cy + dy * scale - 2.2 * scale,
                cx + dx * scale - 0.2 * scale, cy + dy * scale - 0.8 * scale],
            CREAM)


# ---------------------------------------------------------------- aset
def kepingan_salju(size=128, detail=True):
    img = canvas(size, size)
    d = ImageDraw.Draw(img)
    c = size / 2
    R = size * 0.44
    arms = []
    for i in range(6):
        a = math.radians(-90 + i * 60)
        tip = (c + R * math.cos(a), c + R * math.sin(a))
        arms.append((a, tip))
    for col, wdt in ((CREAM_D, size * 0.052), (CREAM, size * 0.036)):
        for a, tip in arms:
            line(d, [(c, c), tip], col, wdt)
            if detail:
                for frac, blen in ((0.52, 0.30), (0.76, 0.20)):
                    bx, by = c + R * frac * math.cos(a), c + R * frac * math.sin(a)
                    for sgn in (-1, 1):
                        ba = a + sgn * math.radians(42)
                        line(d, [(bx, by),
                                 (bx + R * blen * math.cos(ba),
                                  by + R * blen * math.sin(ba))], col, wdt * 0.8)
    ell(d, [c - size * 0.055, c - size * 0.055,
            c + size * 0.055, c + size * 0.055], GOLD, GOLD_D, 1.5)
    return img


def untaian_lampu():
    W, H = 512, 128
    img = canvas(W, H)
    d = ImageDraw.Draw(img)
    # kabel melengkung (sag) dua bentang agar tileable menyambung
    def wire_y(x):
        return 14 + 34 * (0.5 - 0.5 * math.cos(2 * math.pi * x / (W / 2)))
    pts = [(x, wire_y(x)) for x in range(0, W + 1, 4)]
    line(d, pts, GREEN_D, 3.2)
    cols = [(RED, RED_L), (GOLD, GOLD_L), (GREEN_L, (120, 210, 150, 255))]
    n = 9
    for i in range(n):
        x = 28 + i * (W - 56) / (n - 1)
        y = wire_y(x)
        col, lite = cols[i % 3]
        # halo cahaya lembut
        for r, alpha in ((27, 13), (22, 20), (17, 28), (13, 36)):
            ell(d, [x - r, y + 26 - r, x + r, y + 26 + r],
                (col[0], col[1], col[2], alpha))
        rrect(d, [x - 5, y - 2, x + 5, y + 10], 2, GREEN_D)  # soket
        # bohlam tetes
        bulb = [(x - 9, y + 14), (x - 10, y + 26), (x - 6, y + 38),
                (x, y + 43), (x + 6, y + 38), (x + 10, y + 26),
                (x + 9, y + 14)]
        poly(d, bulb, col)
        ell(d, [x - 9, y + 8, x + 9, y + 26], col)
        ell(d, [x - 5.5, y + 15, x - 1.5, y + 26], lite)
    return img


def topi_santa():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    # badan topi melengkung jatuh ke kanan
    body = [(18, 96), (26, 52), (48, 26), (76, 18), (102, 30),
            (110, 52), (96, 62), (78, 50), (66, 66), (78, 96)]
    poly(d, body, RED, RED_D, 2.4)
    shade = [(58, 96), (64, 62), (78, 50), (96, 62), (110, 52),
             (102, 30), (88, 22), (96, 44), (84, 40), (70, 58), (78, 96)]
    poly(d, shade, RED_D)
    line(d, [(30, 88), (40, 48), (58, 30)], RED_L, 7)
    # pompom
    for dx, dy, r in ((0, 0, 15), (-10, 6, 10), (10, 6, 10), (0, 10, 11)):
        ell(d, [104 + dx - r, 58 + dy - r, 104 + dx + r, 58 + dy + r],
            CREAM, CREAM_D, 1.6)
    # brim bulu
    rrect(d, [10, 92, 88, 116], 12, CREAM, CREAM_D, 2.0)
    for x in range(22, 84, 12):
        ell(d, [x - 6, 108, x + 6, 120], CREAM)
    holly(d, 24, 92, 0.8)
    return img


def pohon_natal():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    rrect(d, [56, 104, 72, 120], 3, GOLD_D, INK, 1.6)  # batang
    tiers = [(64, 22, 34, 58), (64, 44, 46, 84), (64, 68, 56, 112)]
    for cx, top, half, bot in tiers:
        poly(d, [(cx, top), (cx + half, bot), (cx - half, bot)],
             GREEN, GREEN_D, 2.2)
        # sisi terang kiri
        poly(d, [(cx, top), (cx - half * 0.55, bot), (cx - half, bot)],
             GREEN_L)
        # salju di tepi bawah tier
        for t in range(7):
            x = cx - half + 6 + t * (2 * half - 12) / 6
            ell(d, [x - 4.5, bot - 3.5, x + 4.5, bot + 2], CREAM)
    # untaian emas melengkung
    for y0, half in ((52, 26), (78, 38), (102, 48)):
        pts = [(64 - half + t * 2 * half / 20,
                y0 + 9 * math.sin(math.pi * t / 20)) for t in range(21)]
        line(d, pts, GOLD, 2.6)
    orns = [(52, 48, RED), (76, 56, GOLD), (44, 74, GOLD), (84, 80, RED),
            (64, 70, RED), (38, 98, RED), (92, 100, GOLD), (64, 96, GOLD)]
    for x, y, col in orns:
        ell(d, [x - 5, y - 5, x + 5, y + 5], col,
            RED_D if col == RED else GOLD_D, 1.2)
        ell(d, [x - 2.4, y - 3, x - 0.6, y - 1.2], CREAM)
    poly(d, star_pts(64, 16, 13, 5.5), GOLD, GOLD_D, 1.8)
    return img


def bintang_emas():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    poly(d, star_pts(64, 64, 54, 23), GOLD, GOLD_D, 3.0)
    poly(d, star_pts(64, 64, 40, 17), GOLD_L)
    poly(d, star_pts(64, 64, 24, 10), (255, 236, 170, 255))
    ell(d, [58, 58, 70, 70], RED, RED_D, 1.6)
    return img


def lonceng_emas():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    body = [(64, 34), (82, 44), (90, 66), (96, 92), (100, 100),
            (28, 100), (32, 92), (38, 66), (46, 44)]
    poly(d, body, GOLD, GOLD_D, 2.6)
    poly(d, [(64, 34), (54, 44), (48, 68), (44, 100), (34, 100),
             (38, 66), (46, 44)], GOLD_L)
    line(d, [(34, 82), (94, 82)], GOLD_D, 3.4)
    line(d, [(40, 58), (88, 58)], GOLD_D, 2.4)
    rrect(d, [26, 98, 102, 110], 6, GOLD_D)
    ell(d, [54, 106, 74, 124], RED, RED_D, 2.0)  # bandul
    ell(d, [59, 110, 65, 116], RED_L)
    bow(d, 64, 30, w=20, h=13)
    holly(d, 38, 34, 0.85)
    holly(d, 90, 34, 0.85, flip=-1)
    return img


def karangan_daun():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    cx, cy = 64, 56
    for layer, (rad, leaf, col) in enumerate(
            ((38, 20, GREEN_D), (32, 18, GREEN))):
        n = 22
        for i in range(n):
            a = 2 * math.pi * (i + layer * 0.5) / n
            bx, by = cx + rad * math.cos(a), cy + rad * math.sin(a)
            tip = (cx + (rad + leaf) * math.cos(a),
                   cy + (rad + leaf) * math.sin(a))
            pa = a + math.pi / 2
            p1 = (bx + 8.5 * math.cos(pa), by + 8.5 * math.sin(pa))
            p2 = (bx - 8.5 * math.cos(pa), by - 8.5 * math.sin(pa))
            poly(d, [(bx, by), p1, tip, p2],
                 GREEN_L if (i + layer) % 3 == 0 else col, GREEN_D, 1.2)
    for i in range(9):  # beri merah
        a = 2 * math.pi * i / 9 + 0.3
        x, y = cx + 38 * math.cos(a), cy + 38 * math.sin(a)
        ell(d, [x - 4.6, y - 4.6, x + 4.6, y + 4.6], RED, RED_D, 1.2)
        ell(d, [x - 2.2, y - 3, x - 0.6, y - 1.4], CREAM)
    bow(d, cx, 103, w=19, h=12)
    return img


def kado_natal():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    rrect(d, [24, 52, 104, 114], 4, GREEN, GREEN_D, 2.6)      # kotak
    poly(d, [(24, 52), (44, 52), (44, 114), (24, 114)], GREEN_L)
    rrect(d, [18, 38, 110, 56], 4, GREEN_D, INK, 2.0)         # tutup
    rrect(d, [56, 38, 72, 114], 2, RED, RED_D, 1.8)           # pita vertikal
    bow(d, 64, 32, w=21, h=14, fill=RED)
    poly(d, star_pts(38, 84, 9, 4), GOLD, GOLD_D, 1.2)
    poly(d, star_pts(90, 84, 9, 4), GOLD, GOLD_D, 1.2)
    return img


def kaus_kaki_natal():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    leg = [(42, 30), (82, 30), (82, 74), (104, 88), (106, 104),
           (94, 114), (52, 114), (42, 104)]
    poly(d, leg, RED, RED_D, 2.6)
    poly(d, [(42, 30), (56, 30), (56, 114), (52, 114), (42, 104)], RED_L)
    # tumit + ujung hijau
    poly(d, [(42, 86), (60, 86), (60, 114), (52, 114), (42, 104)],
         GREEN, GREEN_D, 1.8)
    poly(d, [(88, 82), (104, 88), (106, 104), (94, 114), (84, 114),
             (84, 96)], GREEN, GREEN_D, 1.8)
    poly(d, star_pts(70, 62, 11, 4.8), GOLD, GOLD_D, 1.4)
    rrect(d, [36, 14, 88, 36], 9, CREAM, CREAM_D, 2.0)  # manset bulu
    for x in range(46, 84, 12):
        ell(d, [x - 6, 28, x + 6, 40], CREAM)
    holly(d, 88, 20, 0.75)
    return img


def permen_tongkat():
    img = canvas(128, 128)
    d = ImageDraw.Draw(img)
    # jalur tongkat: lengkung atas lalu turun lurus
    path = []
    for t in range(21):
        a = math.pi + math.pi * t / 20  # setengah lingkaran atas
        path.append((64 + 26 * math.cos(a), 44 + 26 * math.sin(a) * -1))
    path = [(38, 110), (38, 44)] + \
        [(64 - 26 * math.cos(math.pi * t / 20),
          44 - 26 * math.sin(math.pi * t / 20)) for t in range(21)] + \
        [(90, 66)]
    line(d, path, CREAM_D, 25)
    line(d, path, CREAM, 21)
    # garis merah miring di sepanjang batang lurus + lengkung
    for y in range(52, 106, 17):
        line(d, [(29, y + 8), (47, y - 6)], RED, 8.5)
    for t in range(1, 6):
        a = math.pi * t / 6
        x, y = 64 - 26 * math.cos(a), 44 - 26 * math.sin(a)
        dx, dy = math.cos(a), math.sin(a)
        line(d, [(x - 9 * dx, y + 9 * dy), (x + 9 * dx, y - 9 * dy)],
             RED, 8.5)
    bow(d, 46, 94, w=20, h=13, fill=GREEN, dark=GREEN_D)
    return img


def salju_tepi():
    """Strip salju untuk tepi atas panel; tileable horizontal."""
    W, H = 512, 96
    img = canvas(W, H)
    d = ImageDraw.Draw(img)
    # badan salju: gelombang sinus periodik (tileable)
    top = [(x, 26 + 10 * math.sin(2 * math.pi * x / 128)) for x in range(W + 1)]
    poly(d, top + [(W, 44), (0, 44)], CREAM)
    for x in range(0, W + 1, 32):  # gundukan
        y = 26 + 10 * math.sin(2 * math.pi * x / 128)
        ell(d, [x - 26, y - 14, x + 26, y + 16], CREAM)
    # es menggantung (icicle) bervariasi, periodik 128
    for base in range(0, W, 128):
        for dx, length, wdt in ((18, 24, 10), (52, 15, 8),
                                (84, 30, 11), (112, 18, 8)):
            x = base + dx
            poly(d, [(x - wdt, 38), (x + wdt, 38), (x, 38 + length)],
                 CREAM)
            line(d, [(x - wdt * 0.4, 42), (x - 1, 38 + length - 6)],
                 CREAM_D, 2.4)
    for x in range(0, W + 1, 32):  # dasar salju bergelombang
        ell(d, [x - 20, 30, x + 20, 52], CREAM)
    # kilau emas kecil
    for x, y in ((40, 22), (168, 30), (296, 20), (424, 28), (104, 34),
                 (360, 34)):
        poly(d, star_pts(x, y, 6, 2.4), GOLD)
    return img


ASSETS = [
    ("kepingan_salju.png", lambda: kepingan_salju(128, True)),
    ("kepingan_salju_kecil.png", lambda: kepingan_salju(64, False)),
    ("untaian_lampu.png", untaian_lampu),
    ("topi_santa.png", topi_santa),
    ("pohon_natal.png", pohon_natal),
    ("bintang_emas.png", bintang_emas),
    ("lonceng_emas.png", lonceng_emas),
    ("karangan_daun.png", karangan_daun),
    ("kado_natal.png", kado_natal),
    ("kaus_kaki_natal.png", kaus_kaki_natal),
    ("permen_tongkat.png", permen_tongkat),
    ("salju_tepi.png", salju_tepi),
]

LABELS = {
    "kepingan_salju.png": "Kepingan salju",
    "kepingan_salju_kecil.png": "Kepingan salju kecil",
    "untaian_lampu.png": "Untaian lampu (tileable)",
    "topi_santa.png": "Topi Santa (overlay ikon)",
    "pohon_natal.png": "Pohon Natal",
    "bintang_emas.png": "Bintang emas",
    "lonceng_emas.png": "Lonceng emas",
    "karangan_daun.png": "Karangan daun holly",
    "kado_natal.png": "Kado Natal",
    "kaus_kaki_natal.png": "Kaus kaki Natal",
    "permen_tongkat.png": "Permen tongkat",
    "salju_tepi.png": "Salju tepi panel (tileable)",
}


def preview(imgs):
    W, H = 1280, 980
    sheet = Image.new("RGB", (W, H), (18, 46, 40))  # hijau gelap ala game
    d = ImageDraw.Draw(sheet)
    f_title = ImageFont.truetype(
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 34)
    f_lab = ImageFont.truetype(
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 19)
    f_small = ImageFont.truetype(
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
    f_tiny = ImageFont.truetype(
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 14)
    d.text((36, 24), "Tema contoh Natal — aset dekorasi transparan",
           font=f_title, fill=(250, 216, 120))
    d.text((36, 68), "Palet merah-hijau-emas + krem  •  programatis PIL  •  "
           "assets/themes/natal/  •  belum di-wire ke scripts",
           font=f_small, fill=(220, 232, 222))
    # contoh pakai: lampu + salju tepi di panel mock
    panel = Image.new("RGBA", (W - 72, 210), (0, 0, 0, 0))
    pd = ImageDraw.Draw(panel)
    pd.rounded_rectangle([0, 46, W - 73, 209], radius=22,
                         fill=(253, 246, 226, 255),
                         outline=(176, 124, 28, 255), width=5)
    snow = imgs["salju_tepi.png"]
    for x in range(0, W - 72, snow.width):
        panel.alpha_composite(snow, (x, 26))
    lights = imgs["untaian_lampu.png"]
    for x in range(0, W - 72, lights.width):
        panel.alpha_composite(lights, (x, 34))
    panel.alpha_composite(imgs["topi_santa.png"].resize((96, 96),
                                                        Image.LANCZOS),
                          (W - 72 - 120, 96))
    panel.alpha_composite(imgs["pohon_natal.png"].resize((96, 96),
                                                         Image.LANCZOS),
                          (24, 100))
    sheet.paste(panel, (36, 104), panel)
    d.text((210, 268), "Contoh pakai: untaian lampu + salju tepi panel + "
           "pohon/topi Santa", font=f_lab, fill=(90, 60, 30))
    # grid aset (yang lebar tampil di baris sendiri)
    squares = [n for n, _ in ASSETS
               if imgs[n].width <= 160]
    wides = [n for n, _ in ASSETS if imgs[n].width > 160]
    cols, cell_w, cell_h = 5, (W - 72) // 5, 196
    y = 338
    for i, name in enumerate(squares):
        x = 36 + (i % cols) * cell_w
        yy = y + (i // cols) * cell_h
        d.rounded_rectangle([x + 4, yy, x + cell_w - 8, yy + cell_h - 14],
                            radius=14, fill=(24, 64, 54),
                            outline=(52, 110, 88), width=2)
        im = imgs[name]
        disp = im.resize((118, 118), Image.LANCZOS)
        sheet.paste(disp, (x + (cell_w - disp.width) // 2, yy + 8), disp)
        d.text((x + cell_w / 2, yy + 134), LABELS[name], font=f_small,
               fill=(240, 244, 238), anchor="ma")
        d.text((x + cell_w / 2, yy + 156),
               f"{name}  {im.width}x{im.height}", font=f_tiny,
               fill=(168, 196, 178), anchor="ma")
    y += ((len(squares) + cols - 1) // cols) * cell_h + 6
    for name in wides:
        im = imgs[name]
        d.rounded_rectangle([36, y, W - 36, y + 104], radius=14,
                            fill=(24, 64, 54), outline=(52, 110, 88), width=2)
        disp = im.resize((512, im.height), Image.LANCZOS)
        sheet.paste(disp, (56, y + (104 - disp.height) // 2), disp)
        d.text((596, y + 26), LABELS[name], font=f_lab, fill=(240, 244, 238))
        d.text((596, y + 56), f"{name}  {im.width}x{im.height}",
               font=f_small, fill=(168, 196, 178))
        y += 116
    sheet.save(PREVIEW, optimize=True)
    print(f"preview {PREVIEW} {sheet.size} {os.path.getsize(PREVIEW)} B")


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.dirname(PREVIEW), exist_ok=True)
    imgs = {name: finish(fn(), name) for name, fn in ASSETS}
    total = sum(os.path.getsize(os.path.join(OUT, n)) for n in imgs)
    print(f"total {len(imgs)} aset: {total} B ({total / 1024:.1f} KiB)")
    preview(imgs)


if __name__ == "__main__":
    main()
