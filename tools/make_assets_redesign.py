#!/usr/bin/env python3
"""Redesign karakter Heri Porter v0.4.0 (keputusan pengguna 2026-12-25).

Art prosedural PIL, tanpa aset pihak ketiga. Menghasilkan sprite BAGIAN rig
(canvas penuh per bagian agar pivot rotasi di main.gd sederhana):
- Heri: kepala depan (wajah penuh) / belakang (spike+ telinga), syal oranye
  2 segmen, torso jaket teal robek + garis reflektif, lengan atas/bawah,
  kaki terpisah, jubah pendek asimetris, tas rangka kayu + karung tambal,
  paket atas per tipe, varian visual upgrade tas/sepatu/jubah lv0-4.
- Motor matic: basis, torso, box berlogo + stiker resi.
- Slime tembus cahaya berinti, goblin bandana/taring/pentungan,
  Raja Iblis armor berlapis (kepala fase 1/2, lengan, badan+jubah).
- Komposit heri_porter/heri_motor/demon_king untuk menu/store/feature,
  ikon 512 + icon.png proyek, ikon shop boot/cloak.

Jalankan SETELAH make_assets.py / make_assets_isekai.py (keduanya tidak lagi
menimpa karakter). Outline gelap konsisten, cel-shading dua tingkat,
rim-light tipis di sisi kanan.
"""
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
STORE = os.path.join(ROOT, "store")
SS = 3

INK = (26, 22, 26, 255)
HAIR = (24, 24, 32, 255)
HAIR_L = (52, 54, 72, 255)
SKIN = (243, 201, 164, 255)
SKIN_D = (214, 164, 126, 255)
TEAL = (18, 122, 128, 255)
TEAL_D = (12, 88, 96, 255)
TEAL_L = (44, 158, 160, 255)
ORANGE = (244, 124, 32, 255)
ORANGE_D = (204, 92, 20, 255)
ORANGE_L = (255, 168, 72, 255)
CREAM = (246, 236, 218, 255)
REFLECT = (214, 230, 232, 255)
PANTS = (38, 42, 58, 255)
PANTS_D = (28, 30, 44, 255)
BROWN = (110, 72, 44, 255)
BROWN_D = (80, 52, 32, 255)
BROWN_L = (168, 118, 72, 255)
CANVAS = (196, 164, 116, 255)
CANVAS_D = (164, 132, 88, 255)
CLOAK = (128, 34, 52, 255)
CLOAK_D = (96, 24, 42, 255)
GOLD = (212, 160, 64, 255)
RED = (196, 48, 42, 255)


def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))


def save(img, name, w, h):
    img.resize((w, h), Image.LANCZOS).save(os.path.join(SPR, name))
    print("wrote", name, (w, h))


def rr(d, box, rad, **kw):
    d.rounded_rectangle([c * SS for c in box], radius=rad * SS, **kw)


def el(d, box, **kw):
    d.ellipse([c * SS for c in box], **kw)


def poly(d, pts, **kw):
    d.polygon([(x * SS, y * SS) for x, y in pts], **kw)


def line(d, pts, w=3, **kw):
    d.line([(x * SS, y * SS) for x, y in pts], width=w * SS, joint="curve", **kw)


def part(w, h):
    img = canvas(w, h)
    return img, ImageDraw.Draw(img)


# --------------------------------------------------------------- kepala Heri
# Design space porter/motor: 240x320, pusat (120,160), kepala pusat ~(120,66).

def head_back():
    img, d = part(240, 320)
    # telinga terlihat
    el(d, (82, 66, 102, 94), fill=SKIN, outline=INK, width=3 * SS)
    el(d, (138, 66, 158, 94), fill=SKIN, outline=INK, width=3 * SS)
    el(d, (88, 74, 97, 88), fill=SKIN_D)
    el(d, (143, 74, 152, 88), fill=SKIN_D)
    # leher + wajah belakang bawah (rahang)
    rr(d, (108, 92, 132, 118), 8, fill=SKIN_D)
    el(d, (88, 30, 152, 108), fill=SKIN, outline=INK, width=3 * SS)
    # rambut hitam berantakan spike (bukan helm): siluet bergerigi
    poly(d, [(86, 78), (78, 44), (94, 52), (90, 22), (108, 40), (112, 12),
             (126, 34), (140, 14), (144, 40), (160, 26), (154, 54), (164, 48),
             (156, 82), (144, 66), (132, 80), (120, 64), (106, 80), (96, 64)],
         fill=HAIR, outline=INK, width=3 * SS)
    # cel-shade + rim-light rambut
    poly(d, [(112, 12), (126, 34), (140, 14), (144, 40), (132, 52), (120, 36)],
         fill=HAIR_L)
    line(d, [(154, 54), (156, 80)], 4, fill=(120, 140, 170, 255))
    save(img, "heri_head_back.png", 240, 320)
    return img


def head_front():
    img, d = part(240, 320)
    el(d, (82, 66, 102, 94), fill=SKIN, outline=INK, width=3 * SS)
    el(d, (138, 66, 158, 94), fill=SKIN, outline=INK, width=3 * SS)
    el(d, (88, 74, 97, 88), fill=SKIN_D)
    el(d, (143, 74, 152, 88), fill=SKIN_D)
    rr(d, (108, 92, 132, 118), 8, fill=SKIN_D)
    el(d, (88, 30, 152, 110), fill=SKIN, outline=INK, width=3 * SS)
    # bayangan cel sisi kiri wajah
    d.pieslice([88 * SS, 30 * SS, 152 * SS, 110 * SS], 90, 200, fill=SKIN_D)
    el(d, (88, 30, 152, 110), outline=INK, width=3 * SS)
    # rambut spike dengan poni bergerigi
    poly(d, [(84, 72), (76, 40), (94, 50), (90, 20), (108, 38), (112, 10),
             (126, 32), (140, 12), (144, 38), (162, 24), (154, 52), (166, 46),
             (158, 76), (146, 54), (134, 68), (122, 50), (108, 66), (96, 52)],
         fill=HAIR, outline=INK, width=3 * SS)
    poly(d, [(112, 10), (126, 32), (140, 12), (144, 38), (132, 48), (120, 32)],
         fill=HAIR_L)
    line(d, [(156, 52), (158, 74)], 4, fill=(120, 140, 170, 255))
    # alis capek-ramah: miring lembut, mata setengah lelah tapi hangat
    line(d, [(98, 74), (112, 71)], 5, fill=INK)
    line(d, [(142, 74), (128, 71)], 5, fill=INK)
    el(d, (100, 78, 112, 90), fill=(255, 255, 255, 255), outline=INK, width=2 * SS)
    el(d, (128, 78, 140, 90), fill=(255, 255, 255, 255), outline=INK, width=2 * SS)
    el(d, (103, 81, 110, 89), fill=INK)
    el(d, (131, 81, 138, 89), fill=INK)
    line(d, [(99, 79), (113, 79)], 4, fill=SKIN_D)  # kelopak lelah
    line(d, [(127, 79), (141, 79)], 4, fill=SKIN_D)
    # hidung + mulut senyum tipis + garis capek bawah mata
    line(d, [(120, 86), (117, 96), (122, 98)], 3, fill=SKIN_D)
    d.arc([108 * SS, 92 * SS, 134 * SS, 112 * SS], 25, 140, fill=INK, width=4 * SS)
    line(d, [(100, 93), (110, 95)], 2, fill=SKIN_D)
    line(d, [(140, 93), (130, 95)], 2, fill=SKIN_D)
    save(img, "heri_head_front.png", 240, 320)
    return img


def scarf_wrap():
    img, d = part(240, 320)
    # lilitan syal oranye di leher + simpul kanan
    poly(d, [(88, 108), (152, 108), (158, 132), (120, 142), (82, 132)],
         fill=ORANGE, outline=INK, width=3 * SS)
    poly(d, [(88, 108), (120, 114), (120, 142), (82, 132)], fill=ORANGE_D)
    line(d, [(92, 120), (150, 120)], 5, fill=ORANGE_L)
    el(d, (140, 110, 166, 136), fill=ORANGE_D, outline=INK, width=3 * SS)
    el(d, (147, 116, 160, 129), fill=ORANGE)
    save(img, "heri_scarf_wrap.png", 240, 320)
    return img


def scarf_tail():
    """Ekor syal segmen 1: dari simpul (152,114) berkibar ke kanan-bawah."""
    img, d = part(240, 320)
    poly(d, [(146, 112), (188, 122), (216, 146), (208, 166), (178, 144),
             (150, 136)], fill=ORANGE, outline=INK, width=3 * SS)
    poly(d, [(146, 124), (182, 134), (204, 154), (196, 162), (172, 142),
             (150, 136)], fill=ORANGE_D)
    line(d, [(156, 118), (196, 138)], 5, fill=ORANGE_L)
    save(img, "heri_scarf_tail.png", 240, 320)
    return img


def scarf_tip():
    """Ekor syal segmen 2 (ujung berumbai), pivot di (204,150)."""
    img, d = part(240, 320)
    poly(d, [(198, 138), (232, 158), (236, 186), (214, 184), (200, 162)],
         fill=ORANGE, outline=INK, width=3 * SS)
    poly(d, [(202, 152), (228, 168), (231, 184), (214, 182), (203, 164)],
         fill=ORANGE_D)
    for x in (214, 222, 230):
        line(d, [(x, 184), (x - 2, 198)], 4, fill=ORANGE_D)
    line(d, [(206, 146), (228, 164)], 5, fill=ORANGE_L)
    save(img, "heri_scarf_tip.png", 240, 320)
    return img


# ------------------------------------------------------------------- badan

def torso():
    img, d = part(240, 320)
    # jaket kurir teal (punggung), bahu lebar, pinggang menyempit
    poly(d, [(64, 118), (176, 118), (184, 176), (172, 232), (68, 232),
             (56, 176)], fill=TEAL, outline=INK, width=4 * SS)
    poly(d, [(64, 118), (104, 118), (100, 232), (68, 232), (56, 176)],
         fill=TEAL_D)  # cel-shade kiri
    line(d, [(178, 130), (182, 176), (172, 226)], 5, fill=TEAL_L)  # rim
    # garis reflektif horizontal + vertikal
    rr(d, (60, 168, 180, 182), 4, fill=REFLECT, outline=INK, width=2 * SS)
    rr(d, (114, 122, 126, 168), 4, fill=REFLECT)
    # robek sisi kanan: flap terangkat + tambalan krem
    poly(d, [(150, 188), (176, 196), (168, 226), (146, 218)],
         fill=TEAL_D, outline=INK, width=3 * SS)
    poly(d, [(150, 188), (164, 192), (158, 210), (146, 204)], fill=CREAM,
         outline=INK, width=2 * SS)
    line(d, [(148, 196), (160, 200)], 2, fill=BROWN_D)
    line(d, [(147, 204), (158, 208)], 2, fill=BROWN_D)
    # kerah jaket
    poly(d, [(92, 112), (148, 112), (156, 130), (84, 130)], fill=TEAL_D,
         outline=INK, width=3 * SS)
    # ikat pinggang + kantong kecil kiri-kanan
    rr(d, (70, 226, 170, 244), 6, fill=BROWN_D, outline=INK, width=3 * SS)
    rr(d, (108, 229, 132, 241), 3, fill=GOLD, outline=INK, width=2 * SS)
    rr(d, (58, 230, 86, 262), 6, fill=BROWN, outline=INK, width=3 * SS)
    rr(d, (58, 230, 86, 242), 6, fill=BROWN_L)
    rr(d, (154, 230, 182, 262), 6, fill=BROWN, outline=INK, width=3 * SS)
    rr(d, (154, 230, 182, 242), 6, fill=BROWN_L)
    save(img, "heri_torso.png", 240, 320)
    return img


def arm(side):
    """Lengan atas (sleeve digulung) + bawah (kulit+sarung tangan) terpisah.
    side=-1 kiri, +1 kanan. Pivot bahu (66/174,132), siku (50/190,186)."""
    sx = 58 if side < 0 else 182
    ex = 42 if side < 0 else 198
    img, d = part(240, 320)
    line(d, [(sx, 132), (ex, 186)], 30, fill=TEAL)
    line(d, [(sx, 132), (ex, 186)], 30, fill=None)
    # outline kasar: garis gelap di tepi luar
    line(d, [(sx + side * 14, 138), (ex + side * 14, 184)], 4, fill=INK)
    line(d, [(sx - side * 13, 140), (ex - side * 12, 182)], 4, fill=TEAL_D)
    # gulungan lengan: manset krem + garis reflektif
    line(d, [(ex + (sx - ex) * 0.16, 186 - 54 * 0.16),
             (ex + (sx - ex) * 0.03, 186 - 54 * 0.03)], 30, fill=CREAM)
    line(d, [(ex + (sx - ex) * 0.15, 186 - 54 * 0.15),
             (ex + (sx - ex) * 0.09, 186 - 54 * 0.09)], 30, fill=REFLECT)
    save(img, "heri_arm_upper_%s.png" % ("l" if side < 0 else "r"), 240, 320)
    upper = img
    img, d = part(240, 320)
    hx = 38 if side < 0 else 202
    line(d, [(ex, 186), (hx, 228)], 22, fill=SKIN)
    line(d, [(ex + side * 10, 190), (hx + side * 10, 224)], 4, fill=INK)
    line(d, [(ex - side * 9, 192), (hx - side * 9, 222)], 4, fill=SKIN_D)
    # sarung tangan teal gelap + manset oranye
    line(d, [(hx + (ex - hx) * 0.25, 228 - 42 * 0.25), (hx, 228)], 26,
         fill=TEAL_D)
    el(d, (hx - 14, 220, hx + 14, 250), fill=TEAL_D, outline=INK, width=3 * SS)
    line(d, [(hx - 12, 226), (hx + 12, 226)], 6, fill=ORANGE)
    save(img, "heri_arm_fore_%s.png" % ("l" if side < 0 else "r"), 240, 320)
    return upper, img


def leg(side, lv):
    """Kaki: celana gelap + sepatu bot sol terang. Varian upgrade sepatu."""
    hip_x = 98 if side < 0 else 142
    img, d = part(240, 320)
    # paha + betis celana
    poly(d, [(hip_x - 17, 232), (hip_x + 17, 232), (hip_x + 14, 282),
             (hip_x - 14, 282)], fill=PANTS, outline=INK, width=3 * SS)
    poly(d, [(hip_x - 17, 232), (hip_x - 2, 232), (hip_x - 4, 282),
             (hip_x - 14, 282)], fill=PANTS_D)
    # bot
    rr(d, (hip_x - 16, 278, hip_x + 16, 306), 8, fill=(62, 44, 34, 255),
       outline=INK, width=3 * SS)
    rr(d, (hip_x - 16, 278, hip_x + 16, 290), 6, fill=BROWN)
    # sol terang bertingkat upgrade
    sole = [(240, 240, 230, 255), (255, 214, 120, 255), ORANGE_L,
            ORANGE, (255, 190, 60, 255)][lv]
    rr(d, (hip_x - 17, 302, hip_x + 17, 312), 5, fill=sole, outline=INK,
       width=3 * SS)
    if lv >= 2:  # garis reflektif di bot
        line(d, [(hip_x - 14, 296), (hip_x + 14, 296)], 5, fill=REFLECT)
    if lv >= 3:  # sayap kecil di tumit luar
        wx = hip_x + side * 16
        poly(d, [(wx, 292), (wx + side * 22, 278), (wx + side * 24, 292),
                 (wx + side * 6, 300)], fill=(120, 200, 240, 255),
             outline=INK, width=2 * SS)
    if lv >= 4:  # sayap emas + bintang
        wx = hip_x + side * 16
        poly(d, [(wx, 292), (wx + side * 24, 274), (wx + side * 26, 290),
                 (wx + side * 6, 300)], fill=GOLD, outline=INK, width=2 * SS)
        el(d, (hip_x - 5, 288, hip_x + 5, 298), fill=GOLD, outline=INK,
           width=2 * SS)
    save(img, "heri_leg_%s_lv%d.png" % ("l" if side < 0 else "r", lv), 240, 320)
    return img


def cloak(lv):
    """Jubah pendek asimetris: hanya sisi kiri, ujung runcing, bukan rok."""
    img, d = part(240, 320)
    length = 262 + lv * 7
    poly(d, [(72, 112), (108, 106), (100, 190), (82, length), (50, length - 30),
             (44, 172), (54, 124)], fill=CLOAK, outline=INK, width=4 * SS)
    poly(d, [(72, 112), (86, 110), (80, 200), (66, length - 20), (50, length - 30),
             (44, 172), (54, 124)], fill=CLOAK_D)
    line(d, [(104, 112), (98, 190), (82, length - 4)], 5,
         fill=(190, 90, 110, 255))  # rim-light tepi dalam
    if lv >= 1:  # lis emas tepi bawah
        line(d, [(50, length - 30), (82, length)], 6, fill=GOLD)
    if lv >= 2:  # emblem kubus kecil
        bx, by, s = 74, 196, 11
        poly(d, [(bx, by - s), (bx + s, by - s // 2), (bx, by), (bx - s, by - s // 2)],
             outline=GOLD, width=3 * SS)
        poly(d, [(bx - s, by - s // 2), (bx, by), (bx, by + s), (bx - s, by + s // 2)],
             outline=GOLD, width=3 * SS)
        poly(d, [(bx + s, by - s // 2), (bx, by), (bx, by + s), (bx + s, by + s // 2)],
             outline=GOLD, width=3 * SS)
    if lv >= 3:  # lapisan kedua lebih pendek di dalam
        poly(d, [(92, 150), (108, 146), (100, 216), (86, 238), (80, 196)],
             fill=(160, 52, 72, 255), outline=INK, width=3 * SS)
    if lv >= 4:  # lis emas penuh + kancing permata bahu
        line(d, [(54, 124), (44, 172), (50, length - 30)], 6, fill=GOLD)
        el(d, (76, 104, 96, 124), fill=GOLD, outline=INK, width=3 * SS)
        el(d, (82, 110, 90, 118), fill=(220, 50, 70, 255))
    save(img, "heri_cloak_lv%d.png" % lv, 240, 320)
    return img


def pack(lv):
    """Tas porter: rangka kayu + karung kanvas bertambal + tali.
    Varian upgrade tas bertingkat."""
    img, d = part(240, 320)
    grow = lv * 3
    # tiang rangka kayu kiri-kanan + palang atas
    for x in (80 - grow, 152 + grow):
        rr(d, (x, 96, x + 10, 224), 4, fill=BROWN_D, outline=INK, width=3 * SS)
    rr(d, (76 - grow, 92, 164 + grow, 104), 5, fill=BROWN, outline=INK,
       width=3 * SS)
    rr(d, (76 - grow, 214, 164 + grow, 226), 5, fill=BROWN, outline=INK,
       width=3 * SS)
    # karung kanvas
    rr(d, (88 - grow, 104, 152 + grow, 216), 16, fill=CANVAS, outline=INK,
       width=4 * SS)
    rr(d, (88 - grow, 104, 112, 216), 16, fill=CANVAS_D)  # cel-shade
    rr(d, (88 - grow, 104, 152 + grow, 216), 16, outline=INK, width=4 * SS)
    # tambalan + jahitan
    rr(d, (96, 150, 128, 182), 4, fill=(176, 120, 84, 255), outline=INK,
       width=2 * SS)
    for x in range(100, 126, 7):
        line(d, [(x, 152), (x + 3, 152)], 2, fill=CREAM)
        line(d, [(x, 180), (x + 3, 180)], 2, fill=CREAM)
    if lv >= 2:
        rr(d, (128, 116, 152, 142), 4, fill=(140, 168, 140, 255),
           outline=INK, width=2 * SS)
    # tali pengikat silang + logo kubus
    line(d, [(90 - grow, 112), (150 + grow, 208)], 7, fill=BROWN_D)
    line(d, [(150 + grow, 112), (90 - grow, 208)], 7, fill=BROWN_D)
    bx, by, s = 120, 162, 15
    rr(d, (bx - 24, by - 24, bx + 24, by + 24), 8, fill=CREAM, outline=INK,
       width=3 * SS)
    poly(d, [(bx, by - s), (bx + s, by - s // 2), (bx, by), (bx - s, by - s // 2)],
         outline=TEAL_D, width=3 * SS)
    poly(d, [(bx - s, by - s // 2), (bx, by), (bx, by + s), (bx - s, by + s // 2)],
         outline=TEAL_D, width=3 * SS)
    poly(d, [(bx + s, by - s // 2), (bx, by), (bx, by + s), (bx + s, by + s // 2)],
         outline=TEAL_D, width=3 * SS)
    if lv >= 1:  # kantong samping
        rr(d, (60 - grow, 150, 86 - grow, 196), 8, fill=BROWN, outline=INK,
           width=3 * SS)
        rr(d, (60 - grow, 150, 86 - grow, 164), 8, fill=BROWN_L)
    if lv >= 3:  # pelindung sudut logam + gulungan alas samping
        for x, y in [(86 - grow, 102), (140 + grow, 102), (86 - grow, 202),
                     (140 + grow, 202)]:
            rr(d, (x, y, x + 14, y + 14), 3, fill=(150, 158, 168, 255),
               outline=INK, width=2 * SS)
        rr(d, (156 + grow, 130, 180 + grow, 196), 12, fill=(146, 104, 62, 255),
           outline=INK, width=3 * SS)
        el(d, (156 + grow, 130, 180 + grow, 150), fill=BROWN_L, outline=INK,
           width=2 * SS)
    if lv >= 4:  # lis emas rangka + bendera kecil penanda
        line(d, [(76 - grow, 98), (164 + grow, 98)], 5, fill=GOLD)
        line(d, [(160 + grow, 92), (160 + grow, 52)], 5, fill=BROWN_D)
        poly(d, [(160 + grow, 52), (190 + grow, 60), (160 + grow, 72)],
             fill=ORANGE, outline=INK, width=2 * SS)
    save(img, "heri_pack_lv%d.png" % lv, 240, 320)
    return img


def top_package(kind):
    """Paket di atas tas (offset bahu kiri, terlihat dari belakang/depan),
    berubah per tipe stage: label merah mendesak, ikon gelas rapuh."""
    img, d = part(240, 320)
    base = {"reguler": BROWN_L, "mendesak": (222, 132, 72, 255),
            "rapuh": (206, 182, 140, 255)}[kind]
    rr(d, (34, 52, 102, 102), 8, fill=base, outline=INK, width=4 * SS)
    poly(d, [(34, 52), (46, 38), (102, 38), (90, 52)],
         fill=tuple(min(255, c + 28) for c in base[:3]) + (255,),
         outline=INK, width=3 * SS)
    line(d, [(68, 38), (68, 102)], 6, fill=BROWN_D)
    if kind == "mendesak":  # label merah besar + petir
        rr(d, (40, 62, 96, 94), 5, fill=RED, outline=CREAM, width=3 * SS)
        poly(d, [(74, 64), (58, 82), (67, 82), (61, 94), (80, 76),
                 (70, 76)], fill=(255, 220, 80, 255), outline=INK, width=2 * SS)
    elif kind == "rapuh":  # ikon gelas rapuh
        rr(d, (42, 60, 94, 96), 5, fill=CREAM, outline=INK, width=3 * SS)
        poly(d, [(56, 66), (80, 66), (75, 92), (61, 92)],
             outline=INK, width=4 * SS)
        line(d, [(68, 66), (63, 76), (72, 82), (65, 92)], 3, fill=RED)
    else:  # label resi alamat
        rr(d, (42, 62, 94, 94), 4, fill=CREAM, outline=INK, width=3 * SS)
        for y in (70, 79, 86):
            line(d, [(49, y), (87, y)], 4, fill=(120, 110, 96, 255))
        rr(d, (80, 64, 92, 74), 2, fill=TEAL)
    save(img, "heri_pkg_%s.png" % kind, 240, 320)
    return img


# -------------------------------------------------------------------- motor

def motor_base():
    img, d = part(240, 320)
    cx = 120
    # roda depan/belakang + tapak
    rr(d, (cx - 16, 4, cx + 16, 60), 14, fill=(34, 34, 38, 255), outline=INK,
       width=3 * SS)
    rr(d, (cx - 14, 248, cx + 14, 310), 13, fill=(34, 34, 38, 255),
       outline=INK, width=3 * SS)
    # bodi matic krem-teal
    poly(d, [(cx - 44, 84), (cx + 44, 84), (cx + 58, 158), (cx + 48, 252),
             (cx - 48, 252), (cx - 58, 158)], fill=(238, 226, 200, 255),
         outline=INK, width=4 * SS)
    poly(d, [(cx - 44, 84), (cx - 8, 84), (cx - 14, 252), (cx - 48, 252),
             (cx - 58, 158)], fill=(214, 198, 168, 255))
    poly(d, [(cx - 58, 158), (cx + 58, 158), (cx + 54, 196), (cx - 54, 196)],
         fill=TEAL, outline=INK, width=3 * SS)  # panel teal senada jaket
    line(d, [(cx - 54, 176), (cx + 54, 176)], 6, fill=REFLECT)
    # dek kaki + kaki celana gelap sol terang di footboard
    poly(d, [(cx - 46, 196), (cx + 46, 196), (cx + 40, 232), (cx - 40, 232)],
         fill=(40, 40, 46, 255))
    for sx in (-1, 1):
        line(d, [(cx + sx * 42, 196), (cx + sx * 58, 238)], 24, fill=PANTS)
        rr(d, (cx + sx * 58 - 15, 232, cx + sx * 58 + 15, 254), 7,
           fill=(62, 44, 34, 255), outline=INK, width=3 * SS)
        rr(d, (cx + sx * 58 - 16, 248, cx + sx * 58 + 16, 258), 5,
           fill=(245, 242, 232, 255), outline=INK, width=2 * SS)
    # stang + spion
    line(d, [(cx - 34, 92), (cx - 74, 62)], 7, fill=INK)
    line(d, [(cx + 34, 92), (cx + 74, 62)], 7, fill=INK)
    el(d, (cx - 94, 44, cx - 58, 72), fill=(52, 74, 92, 255), outline=INK,
       width=3 * SS)
    el(d, (cx + 58, 44, cx + 94, 72), fill=(52, 74, 92, 255), outline=INK,
       width=3 * SS)
    el(d, (cx - 86, 50, cx - 68, 62), fill=(170, 205, 225, 255))
    el(d, (cx + 66, 50, cx + 84, 62), fill=(170, 205, 225, 255))
    rr(d, (cx - 58, 84, cx + 58, 102), 9, fill=INK)
    save(img, "heri_motor_base.png", 240, 320)
    return img


def motor_torso():
    img, d = part(240, 320)
    cx = 120
    # lengan jaket teal digulung ke stang + sarung tangan
    for sx in (-1, 1):
        line(d, [(cx + sx * 42, 142), (cx + sx * 52, 96)], 26, fill=TEAL)
        line(d, [(cx + sx * 49, 112), (cx + sx * 52, 96)], 28, fill=CREAM)
        line(d, [(cx + sx * 50, 106), (cx + sx * 52, 98)], 28, fill=REFLECT)
        el(d, (cx + sx * 52 - 13, 82, cx + sx * 52 + 13, 108), fill=TEAL_D,
           outline=INK, width=3 * SS)
        line(d, [(cx + sx * 52 - 11, 90), (cx + sx * 52 + 11, 90)], 6,
             fill=ORANGE)
    # torso jaket teal punggung + reflektif + robek kecil
    poly(d, [(cx - 50, 128), (cx + 50, 128), (cx + 46, 222), (cx - 46, 222)],
         fill=TEAL, outline=INK, width=4 * SS)
    poly(d, [(cx - 50, 128), (cx - 16, 128), (cx - 18, 222), (cx - 46, 222)],
         fill=TEAL_D)
    line(d, [(cx + 48, 138), (cx + 45, 214)], 5, fill=TEAL_L)
    rr(d, (cx - 48, 176, cx + 48, 192), 4, fill=REFLECT, outline=INK,
       width=2 * SS)
    rr(d, (cx - 7, 130, cx + 7, 176), 4, fill=REFLECT)
    poly(d, [(cx + 26, 196), (cx + 46, 202), (cx + 44, 222), (cx + 24, 216)],
         fill=CREAM, outline=INK, width=2 * SS)  # tambalan
    poly(d, [(cx - 30, 120), (cx + 30, 120), (cx + 38, 138), (cx - 38, 138)],
         fill=TEAL_D, outline=INK, width=3 * SS)  # kerah
    save(img, "heri_motor_torso.png", 240, 320)
    return img


def motor_box():
    img, d = part(240, 320)
    cx = 120
    rr(d, (cx - 52, 226, cx + 52, 300), 12, fill=BROWN, outline=INK,
       width=4 * SS)
    rr(d, (cx - 52, 226, cx + 52, 248), 12, fill=BROWN_L)
    rr(d, (cx - 52, 226, cx + 52, 300), 12, outline=INK, width=4 * SS)
    line(d, [(cx, 226), (cx, 300)], 5, fill=BROWN_D)
    # logo kubus kiri
    bx, by, s = cx - 28, 272, 14
    poly(d, [(bx, by - s), (bx + s, by - s // 2), (bx, by), (bx - s, by - s // 2)],
         outline=CREAM, width=3 * SS)
    poly(d, [(bx - s, by - s // 2), (bx, by), (bx, by + s), (bx - s, by + s // 2)],
         outline=CREAM, width=3 * SS)
    poly(d, [(bx + s, by - s // 2), (bx, by), (bx, by + s), (bx + s, by + s // 2)],
         outline=CREAM, width=3 * SS)
    # stiker resi kanan: label putih + garis alamat + barcode
    rr(d, (cx + 4, 254, cx + 46, 292), 4, fill=CREAM, outline=INK, width=2 * SS)
    line(d, [(cx + 10, 262), (cx + 40, 262)], 4, fill=(120, 110, 96, 255))
    line(d, [(cx + 10, 270), (cx + 34, 270)], 4, fill=(120, 110, 96, 255))
    x = cx + 10
    for wbar in (3, 1, 2, 1, 3, 2, 1, 2):
        rr(d, (x, 278, x + wbar, 289), 0, fill=INK)
        x += wbar + 2
    rr(d, (cx - 18, 302, cx + 18, 313), 5, fill=(230, 60, 50, 255),
       outline=INK, width=2 * SS)  # lampu belakang
    save(img, "heri_motor_box.png", 240, 320)
    return img


# ------------------------------------------------------------------- musuh

def slime():
    w = h = 150
    img, d = part(w, h)
    el(d, (16, 108, 134, 142), fill=(0, 0, 0, 70))
    # badan tembus cahaya dua tingkat
    d.pieslice([12 * SS, 6 * SS, 138 * SS, 150 * SS], 180, 360,
               fill=(84, 205, 120, 205), outline=INK, width=4 * SS)
    rr(d, (12, 74, 138, 134), 28, fill=(84, 205, 120, 205), outline=INK,
       width=4 * SS)
    d.pieslice([12 * SS, 6 * SS, 138 * SS, 150 * SS], 180, 270,
               fill=(52, 168, 92, 160))  # cel-shade kiri
    # inti terlihat di dalam + gelembung
    el(d, (60, 98, 90, 128), fill=(255, 214, 90, 235), outline=(190, 140, 40, 255),
       width=4 * SS)
    el(d, (68, 106, 82, 120), fill=(255, 240, 170, 255))
    for box in [(30, 52, 44, 66), (104, 44, 116, 56), (112, 84, 124, 96),
                (26, 92, 36, 102)]:
        el(d, box, fill=(210, 250, 220, 190), outline=(90, 190, 120, 255),
           width=2 * SS)
    el(d, (30, 26, 68, 54), fill=(215, 252, 226, 210))  # highlight
    # wajah
    el(d, (44, 70, 60, 92), fill=INK)
    el(d, (90, 70, 106, 92), fill=INK)
    el(d, (48, 74, 54, 82), fill=(255, 255, 255, 255))
    el(d, (94, 74, 100, 82), fill=(255, 255, 255, 255))
    d.arc([60 * SS, 78 * SS, 90 * SS, 104 * SS], 15, 165, fill=INK, width=4 * SS)
    el(d, (30, 92, 46, 104), fill=(255, 150, 150, 170))
    el(d, (104, 92, 120, 104), fill=(255, 150, 150, 170))
    save(img, "slime.png", w, h)


def goblin():
    w, h = 190, 200
    img, d = part(w, h)
    cx = w // 2
    el(d, (26, 162, 144, 192), fill=(0, 0, 0, 70))
    # telinga panjang + dalam telinga
    for sx in (-1, 1):
        poly(d, [(cx + sx * 30, 56), (cx + sx * 80, 18), (cx + sx * 38, 84)],
             fill=(96, 164, 84, 255), outline=INK, width=3 * SS)
        poly(d, [(cx + sx * 38, 58), (cx + sx * 68, 32), (cx + sx * 42, 76)],
             fill=(220, 160, 140, 255))
    # kaki + rompi cokelat + ikat pinggang
    rr(d, (cx - 34, 156, cx - 6, 186), 8, fill=(70, 52, 36, 255), outline=INK,
       width=3 * SS)
    rr(d, (cx + 6, 156, cx + 34, 186), 8, fill=(70, 52, 36, 255), outline=INK,
       width=3 * SS)
    poly(d, [(cx - 38, 102), (cx + 38, 102), (cx + 46, 166), (cx - 46, 166)],
         fill=(122, 90, 56, 255), outline=INK, width=3 * SS)
    poly(d, [(cx - 38, 102), (cx - 10, 102), (cx - 14, 166), (cx - 46, 166)],
         fill=(96, 68, 42, 255))
    poly(d, [(cx - 16, 104), (cx + 16, 104), (cx, 138)], fill=(110, 186, 92, 255),
         outline=INK, width=2 * SS)  # dada terbuka
    line(d, [(cx - 42, 146), (cx + 42, 146)], 10, fill=(70, 48, 30, 255))
    rr(d, (cx - 11, 140, cx + 11, 154), 3, fill=GOLD, outline=INK, width=2 * SS)
    # lengan kiri + kanan memegang pentungan berduri
    line(d, [(cx - 36, 112), (cx - 60, 150)], 16, fill=(96, 164, 84, 255))
    el(d, (cx - 70, 142, cx - 48, 164), fill=(96, 164, 84, 255), outline=INK,
       width=2 * SS)
    line(d, [(cx + 36, 112), (cx + 62, 142)], 16, fill=(96, 164, 84, 255))
    line(d, [(cx + 56, 150), (cx + 76, 100)], 15, fill=BROWN)
    el(d, (cx + 58, 62, cx + 94, 104), fill=BROWN_L, outline=INK, width=3 * SS)
    for px, py in [(cx + 68, 70), (cx + 84, 78), (cx + 74, 92)]:
        poly(d, [(px - 5, py), (px + 5, py), (px, py - 12)], fill=CREAM,
             outline=INK, width=2 * SS)
    el(d, (cx + 52, 134, cx + 74, 156), fill=(96, 164, 84, 255), outline=INK,
       width=2 * SS)
    # kepala + bandana merah bersimpul
    el(d, (cx - 40, 28, cx + 40, 110), fill=(110, 186, 92, 255), outline=INK,
       width=4 * SS)
    d.pieslice([(cx - 40) * SS, 28 * SS, (cx + 40) * SS, 110 * SS], 90, 200,
               fill=(84, 152, 72, 255))
    el(d, (cx - 40, 28, cx + 40, 110), outline=INK, width=4 * SS)
    poly(d, [(cx - 41, 52), (cx + 41, 52), (cx + 38, 34), (cx - 38, 34)],
         fill=RED, outline=INK, width=3 * SS)
    el(d, (cx + 34, 36, cx + 54, 56), fill=RED, outline=INK, width=3 * SS)
    poly(d, [(cx + 48, 52), (cx + 62, 76), (cx + 44, 72)], fill=(160, 36, 32, 255),
         outline=INK, width=2 * SS)
    el(d, (cx - 8, 38, cx + 8, 50), fill=CREAM)  # lambang bandana
    # alis galak + mata kuning + hidung + mulut bertaring dua
    line(d, [(cx - 28, 62), (cx - 8, 68)], 6, fill=INK)
    line(d, [(cx + 28, 62), (cx + 8, 68)], 6, fill=INK)
    el(d, (cx - 26, 68, cx - 8, 86), fill=(255, 220, 90, 255), outline=INK,
       width=2 * SS)
    el(d, (cx + 8, 68, cx + 26, 86), fill=(255, 220, 90, 255), outline=INK,
       width=2 * SS)
    el(d, (cx - 20, 73, cx - 14, 82), fill=INK)
    el(d, (cx + 14, 73, cx + 20, 82), fill=INK)
    poly(d, [(cx, 84), (cx - 6, 94), (cx + 6, 94)], fill=(84, 152, 72, 255),
         outline=INK, width=2 * SS)
    d.arc([(cx - 20) * SS, 84 * SS, (cx + 20) * SS, 112 * SS], 15, 165,
          fill=INK, width=4 * SS)
    poly(d, [(cx - 15, 98), (cx - 7, 98), (cx - 11, 110)], fill=CREAM,
         outline=INK, width=2 * SS)
    poly(d, [(cx + 7, 98), (cx + 15, 98), (cx + 11, 110)], fill=CREAM,
         outline=INK, width=2 * SS)
    save(img, "goblin.png", w, h)


# --------------------------------------------------------------------- boss
# Design space 420x520, pusat (210,260), inti segel di (210,272).

def demon_body():
    img, d = part(420, 520)
    cx = 210
    el(d, (26, 26, 394, 486), fill=(90, 30, 110, 80))
    el(d, (66, 66, 354, 446), fill=(120, 40, 140, 60))
    # jubah besar berlapis, hem robek, lining ungu terang
    poly(d, [(cx - 96, 168), (cx + 96, 168), (cx + 176, 486), (cx + 128, 504),
             (cx + 84, 478), (cx + 30, 506), (cx - 30, 480), (cx - 92, 506),
             (cx - 132, 480), (cx - 176, 492)],
         fill=(40, 26, 58, 255), outline=INK, width=5 * SS)
    poly(d, [(cx - 96, 168), (cx, 214), (cx + 96, 168), (cx + 128, 478),
             (cx + 60, 452), (cx, 478), (cx - 60, 452), (cx - 128, 478)],
         fill=(86, 44, 112, 255))
    poly(d, [(cx - 96, 168), (cx - 40, 196), (cx - 72, 470), (cx - 128, 478)],
         fill=(64, 32, 88, 255))  # cel-shade lining kiri
    line(d, [(cx + 150, 300), (cx + 172, 480)], 6, fill=(170, 110, 210, 255))
    # armor dada berlapis tiga plat + lis emas
    for i, (y0, y1, hw) in enumerate([(188, 252, 82), (244, 308, 74),
                                      (300, 356, 64)]):
        poly(d, [(cx - hw, y0), (cx + hw, y0), (cx + hw - 12, y1),
                 (cx - hw + 12, y1)],
             fill=[(66, 50, 92, 255), (56, 42, 80, 255), (48, 36, 70, 255)][i],
             outline=GOLD, width=4 * SS)
        poly(d, [(cx - hw, y0), (cx - hw // 3, y0), (cx - hw // 3, y1),
                 (cx - hw + 12, y1)], fill=(42, 32, 62, 255))
    # inti segel pusat perhatian: cincin emas + orb oranye berlapis
    el(d, (cx - 52, 220, cx + 52, 324), fill=(30, 20, 44, 255), outline=GOLD,
       width=6 * SS)
    el(d, (cx - 40, 232, cx + 40, 312), fill=(255, 110, 48, 255),
       outline=(255, 214, 130, 255), width=5 * SS)
    el(d, (cx - 22, 250, cx + 22, 294), fill=(255, 176, 72, 255))
    el(d, (cx - 11, 261, cx + 11, 283), fill=(255, 242, 190, 255))
    for a in range(0, 360, 45):  # paku cincin inti
        import math
        px = cx + 52 * math.cos(math.radians(a))
        py = 272 + 52 * math.sin(math.radians(a))
        el(d, (px - 6, py - 6, px + 6, py + 6), fill=GOLD, outline=INK,
           width=2 * SS)
    # sabuk + plat rok armor
    rr(d, (cx - 66, 356, cx + 66, 382), 8, fill=(36, 28, 52, 255),
       outline=GOLD, width=4 * SS)
    el(d, (cx - 14, 358, cx + 14, 382), fill=(220, 50, 70, 255), outline=GOLD,
       width=3 * SS)
    for i, dx in enumerate((-52, -18, 18, 52)):
        poly(d, [(cx + dx - 17, 382), (cx + dx + 17, 382), (cx + dx + 10, 436),
                 (cx + dx, 448), (cx + dx - 10, 436)],
             fill=(56, 42, 80, 255) if i % 2 == 0 else (66, 50, 92, 255),
             outline=GOLD, width=3 * SS)
    save(img, "demon_body.png", 420, 520)
    return img


def demon_arm(side):
    img, d = part(420, 520)
    cx = 210
    sx = cx + side * 118
    # lengan berzirah meruncing bahu -> pergelangan
    poly(d, [(sx - 26, 226), (sx + 26, 226), (cx + side * 186, 356),
             (cx + side * 146, 366)],
         fill=(52, 40, 74, 255), outline=INK, width=4 * SS)
    poly(d, [(sx - 26, 226), (sx - 4, 226), (cx + side * 156, 364),
             (cx + side * 146, 366)], fill=(42, 32, 62, 255))  # cel-shade
    # pita plat armor melintang lengan (3 tingkat)
    for t in (0.28, 0.52, 0.76):
        px = sx + (cx + side * 166 - sx) * t
        py = 226 + (360 - 226) * t
        line(d, [(px - 24, py - 6), (px + 24, py + 8)], 13,
             fill=(74, 56, 102, 255))
        line(d, [(px - 24, py - 6), (px + 24, py + 8)], 3, fill=GOLD)
    # bahu pauldron dua lapis setengah lingkaran + duri
    for dy, hw, col in [(26, 44, (54, 40, 78, 255)), (0, 54, (74, 56, 102, 255))]:
        d.pieslice([(sx - hw) * SS, (146 + dy) * SS, (sx + hw) * SS,
                    (238 + dy) * SS], 180, 360, fill=col, outline=GOLD,
                   width=4 * SS)
        rr(d, (sx - hw, 188 + dy, sx + hw, 200 + dy), 6, fill=col,
           outline=GOLD, width=3 * SS)
    poly(d, [(sx - 13, 152), (sx, 114), (sx + 13, 152)], fill=GOLD,
         outline=INK, width=3 * SS)
    # tangan + cakar panjang
    hx = cx + side * 172
    el(d, (hx - 27, 340, hx + 27, 386), fill=(96, 62, 110, 255), outline=INK,
       width=4 * SS)
    for i in range(4):
        x = hx + (i - 1.5) * 15
        poly(d, [(x - 7, 380), (x + 7, 380), (x + side * 3, 426)],
             fill=CREAM, outline=INK, width=2 * SS)
    save(img, "demon_arm_%s.png" % ("l" if side < 0 else "r"), 420, 520)
    return img


def demon_head(phase):
    img, d = part(420, 520)
    cx = 210
    # tanduk melengkung besar (segmen melengkung ke luar-atas)
    for sx in (-1, 1):
        poly(d, [(cx + sx * 24, 130), (cx + sx * 92, 108), (cx + sx * 144, 60),
                 (cx + sx * 168, 10), (cx + sx * 116, 20), (cx + sx * 88, 58),
                 (cx + sx * 50, 92), (cx + sx * 44, 148)],
             fill=(232, 220, 198, 255), outline=INK, width=4 * SS)
        line(d, [(cx + sx * 92, 88), (cx + sx * 126, 48)], 7,
             fill=(196, 178, 150, 255))
        line(d, [(cx + sx * 62, 110), (cx + sx * 100, 76)], 7,
             fill=(196, 178, 150, 255))
    # kepala
    el(d, (cx - 64, 58, cx + 64, 200), fill=(102, 66, 116, 255), outline=INK,
       width=5 * SS)
    d.pieslice([(cx - 64) * SS, 58 * SS, (cx + 64) * SS, 200 * SS], 90, 200,
               fill=(82, 52, 96, 255))
    el(d, (cx - 64, 58, cx + 64, 200), outline=INK, width=5 * SS)
    # plat alis armor
    poly(d, [(cx - 58, 108), (cx + 58, 108), (cx + 48, 88), (cx - 48, 88)],
         fill=(66, 50, 92, 255), outline=GOLD, width=3 * SS)
    # mahkota emas bertingkat + permata
    poly(d, [(cx - 60, 86), (cx - 60, 40), (cx - 32, 66), (cx, 28),
             (cx + 32, 66), (cx + 60, 40), (cx + 60, 86)],
         fill=GOLD, outline=INK, width=4 * SS)
    rr(d, (cx - 60, 76, cx + 60, 90), 4, fill=(176, 128, 44, 255),
       outline=INK, width=3 * SS)
    el(d, (cx - 11, 54, cx + 11, 76), fill=(220, 50, 70, 255), outline=INK,
       width=2 * SS)
    el(d, (cx - 42, 62, cx - 28, 76), fill=(80, 200, 220, 255))
    el(d, (cx + 28, 62, cx + 42, 76), fill=(80, 200, 220, 255))
    # mata menyala: fase1 amber, fase2 merah membara + retakan cahaya
    eye = (255, 190, 60, 255) if phase == 1 else (255, 64, 48, 255)
    glow = (255, 150, 60, 120) if phase == 1 else (255, 60, 40, 150)
    for sx in (-1, 1):
        el(d, (cx + sx * 30 - 24, 108, cx + sx * 30 + 24, 140), fill=glow)
        poly(d, [(cx + sx * 48, 122), (cx + sx * 12, 114), (cx + sx * 16, 134),
                 (cx + sx * 44, 136)], fill=eye, outline=INK, width=2 * SS)
        el(d, (cx + sx * 30 - 4, 118, cx + sx * 30 + 4, 132), fill=INK)
    if phase == 2:
        line(d, [(cx - 44, 140), (cx - 34, 162)], 4, fill=(255, 90, 60, 255))
        line(d, [(cx + 44, 140), (cx + 34, 162)], 4, fill=(255, 90, 60, 255))
        line(d, [(cx, 96), (cx - 6, 112)], 4, fill=(255, 90, 60, 255))
    # hidung + mulut bertaring
    poly(d, [(cx, 132), (cx - 9, 148), (cx + 9, 148)], fill=(82, 52, 96, 255),
         outline=INK, width=2 * SS)
    d.arc([(cx - 34) * SS, 138 * SS, (cx + 34) * SS, 186 * SS], 15, 165,
          fill=(255, 160, 90, 255), width=6 * SS)
    for x in (cx - 24, cx, cx + 24):
        poly(d, [(x - 8, 162), (x + 8, 162), (x, 184)], fill=CREAM,
             outline=INK, width=2 * SS)
    for x in (cx - 12, cx + 12):
        poly(d, [(x - 6, 178), (x + 6, 178), (x, 162)], fill=CREAM,
             outline=INK, width=2 * SS)
    save(img, "demon_head_p%d.png" % phase, 420, 520)
    return img


# ------------------------------------------------------- ikon shop + komposit

def shop_icons():
    img, d = part(140, 140)
    poly(d, [(44, 14), (88, 14), (88, 78), (122, 96), (122, 118), (44, 118)],
         fill=(62, 44, 34, 255), outline=INK, width=4 * SS)
    rr(d, (44, 14, 88, 34), 6, fill=BROWN)
    line(d, [(52, 48), (80, 48)], 6, fill=CREAM)
    line(d, [(52, 62), (80, 62)], 6, fill=CREAM)
    poly(d, [(88, 78), (122, 96), (122, 118), (88, 118)], fill=BROWN)
    rr(d, (40, 114, 126, 130), 7, fill=ORANGE_L, outline=INK, width=3 * SS)
    poly(d, [(46, 102), (18, 82), (16, 104), (42, 114)],
         fill=(120, 200, 240, 255), outline=INK, width=3 * SS)  # sayap
    save(img, "boot.png", 140, 140)

    img, d = part(140, 140)
    poly(d, [(52, 16), (96, 26), (88, 84), (66, 128), (34, 104), (30, 48)],
         fill=CLOAK, outline=INK, width=4 * SS)
    poly(d, [(52, 16), (68, 20), (62, 92), (48, 116), (34, 104), (30, 48)],
         fill=CLOAK_D)
    line(d, [(92, 34), (86, 82), (66, 124)], 5, fill=(190, 90, 110, 255))
    line(d, [(34, 104), (66, 128)], 6, fill=GOLD)
    el(d, (56, 12, 80, 36), fill=GOLD, outline=INK, width=3 * SS)
    el(d, (63, 19, 73, 29), fill=(220, 50, 70, 255))
    bx, by, s = 62, 78, 13
    poly(d, [(bx, by - s), (bx + s, by - s // 2), (bx, by), (bx - s, by - s // 2)],
         outline=GOLD, width=3 * SS)
    poly(d, [(bx - s, by - s // 2), (bx, by), (bx, by + s), (bx - s, by + s // 2)],
         outline=GOLD, width=3 * SS)
    poly(d, [(bx + s, by - s // 2), (bx, by), (bx, by + s), (bx + s, by + s // 2)],
         outline=GOLD, width=3 * SS)
    save(img, "cloak.png", 140, 140)


def composite(layers, name, w, h):
    img = Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))
    for layer in layers:
        img.alpha_composite(layer)
    save(img, name, w, h)
    return img.resize((w, h), Image.LANCZOS)


def icon(porter_front):
    """Ikon 512: Heri desain baru (wajah+syal+tas) + paket, latar teal-merah."""
    w = h = 512
    img = Image.new("RGBA", (w, h), (16, 96, 104, 255))
    d = ImageDraw.Draw(img, "RGBA")
    d.ellipse([300, -120, 620, 200], fill=(246, 236, 218, 255))  # matahari
    d.polygon([(0, 512), (0, 392), (512, 300), (512, 512)], fill=(196, 48, 42, 255))
    d.polygon([(0, 512), (0, 452), (512, 372), (512, 512)], fill=(52, 52, 58, 255))
    for i in range(4):
        x, y = 40 + i * 118, 478 - i * 18
        d.polygon([(x, y), (x + 52, y - 8), (x + 58, y + 6), (x + 6, y + 14)],
                  fill=(246, 236, 218, 255))
    heri = porter_front.resize((360, 480), Image.LANCZOS)
    img.alpha_composite(heri, (52, 18))
    pkg = Image.open(os.path.join(SPR, "package_mendesak.png")).resize(
        (150, 150), Image.LANCZOS)
    img.alpha_composite(pkg, (336, 330))
    os.makedirs(STORE, exist_ok=True)
    img.save(os.path.join(STORE, "icon-512.png"))
    print("wrote store/icon-512.png", img.size)
    img.resize((128, 128), Image.LANCZOS).save(os.path.join(ROOT, "icon.png"))
    print("wrote icon.png 128x128")


def main():
    os.makedirs(SPR, exist_ok=True)
    hb, hf = head_back(), head_front()
    wrap, tail, tip = scarf_wrap(), scarf_tail(), scarf_tip()
    tor = torso()
    arm_l = arm(-1)
    arm_r = arm(1)
    legs = {(s, lv): leg(s, lv) for s in (-1, 1) for lv in range(5)}
    cloaks = [cloak(lv) for lv in range(5)]
    packs = [pack(lv) for lv in range(5)]
    pkgs = {k: top_package(k) for k in ("reguler", "mendesak", "rapuh")}
    mb, mt, mbox = motor_base(), motor_torso(), motor_box()
    slime()
    goblin()
    dbody = demon_body()
    darm_l, darm_r = demon_arm(-1), demon_arm(1)
    dhead1, dhead2 = demon_head(1), demon_head(2)
    shop_icons()
    # komposit porter tampak depan (menu/store) lv2 visual + paket reguler
    porter_front = composite(
        [legs[(-1, 2)], legs[(1, 2)], tor, arm_l[0], arm_r[0],
         arm_l[1], arm_r[1], packs[2], cloaks[2], pkgs["reguler"], tail, tip, hf, wrap],
        "heri_porter.png", 240, 320)
    composite([mb, mt, tail, tip, hb, wrap, mbox], "heri_motor.png", 240, 320)
    composite([dbody, darm_l, darm_r, dhead1], "demon_king.png", 420, 520)
    icon(porter_front)
    print("REDESIGN-ASSETS-SELESAI")


if __name__ == "__main__":
    main()
