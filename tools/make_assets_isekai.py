#!/usr/bin/env python3
"""Aset fase isekai + boss, prosedural, tanpa aset pihak ketiga.
Raja Iblis di sini desain PROPOSED versi game (canon masih OPEN)."""
import math
import os
import struct
import wave

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
AUD = os.path.join(ROOT, "assets", "audio")
SS = 3
INK = (28, 24, 24, 255)
RED = (196, 48, 42, 255)
BROWN = (110, 72, 44, 255)
BROWN_L = (168, 118, 72, 255)
CREAM = (246, 236, 218, 255)
GOLD = (212, 160, 64, 255)
SKIN = (243, 201, 164, 255)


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
    d.line([(x * SS, y * SS) for x, y in pts], width=w * SS, **kw)


def heri_porter():
    """Heri isekai tampak atas-belakang: jubah merah, ransel porter cokelat. 200x280."""
    w, h = 200, 280
    img, d = canvas(w, h), None
    d = ImageDraw.Draw(img)
    cx = w / 2
    el(d, (cx - 56, 30, cx + 56, 268), fill=(0, 0, 0, 70))
    # kaki/sepatu boots
    rr(d, (cx - 38, 226, cx - 8, 272), 10, fill=(70, 48, 32, 255), outline=INK, width=3 * SS)
    rr(d, (cx + 8, 226, cx + 38, 272), 10, fill=(70, 48, 32, 255), outline=INK, width=3 * SS)
    # jubah merah melebar ke bawah
    poly(d, [(cx - 34, 104), (cx + 34, 104), (cx + 62, 238), (cx + 30, 252),
             (cx, 240), (cx - 30, 252), (cx - 62, 238)],
         fill=(150, 36, 38, 255), outline=INK, width=3 * SS)
    # emblem emas di jubah
    poly(d, [(cx, 196), (cx + 13, 214), (cx, 232), (cx - 13, 214)],
         outline=GOLD, width=3 * SS)
    # lengan baju krem
    line(d, [(cx - 36, 120), (cx - 58, 176)], 20, fill=CREAM)
    line(d, [(cx + 36, 120), (cx + 58, 176)], 20, fill=CREAM)
    el(d, (cx - 68, 168, cx - 46, 190), fill=SKIN, outline=INK, width=2 * SS)
    el(d, (cx + 46, 168, cx + 68, 190), fill=SKIN, outline=INK, width=2 * SS)
    # torso + tali kulit silang
    poly(d, [(cx - 38, 104), (cx + 38, 104), (cx + 34, 178), (cx - 34, 178)],
         fill=CREAM, outline=INK, width=3 * SS)
    line(d, [(cx - 34, 110), (cx + 34, 172)], 10, fill=BROWN)
    line(d, [(cx + 34, 110), (cx - 34, 172)], 10, fill=BROWN)
    # ransel porter besar + gulungan alas
    rr(d, (cx - 44, 118, cx + 44, 196), 14, fill=BROWN, outline=INK, width=4 * SS)
    rr(d, (cx - 44, 118, cx + 44, 140), 12, fill=BROWN_L)
    rr(d, (cx - 40, 96, cx + 40, 122), 12, fill=(146, 104, 62, 255), outline=INK, width=3 * SS)
    el(d, (cx - 40, 96, cx - 22, 122), fill=(120, 84, 50, 255), outline=INK, width=2 * SS)
    el(d, (cx + 22, 96, cx + 40, 122), fill=(120, 84, 50, 255), outline=INK, width=2 * SS)
    # logo kubus di ransel
    bx, by, s = cx, 164, 14
    poly(d, [(bx, by - s), (bx + s, by - s // 2), (bx, by), (bx - s, by - s // 2)],
         outline=CREAM, width=3 * SS)
    poly(d, [(bx - s, by - s // 2), (bx, by), (bx, by + s), (bx - s, by + s // 2)],
         outline=CREAM, width=3 * SS)
    poly(d, [(bx + s, by - s // 2), (bx, by), (bx, by + s), (bx + s, by + s // 2)],
         outline=CREAM, width=3 * SS)
    # kepala rambut hitam + tali kacamata
    el(d, (cx - 29, 34, cx + 29, 94), fill=SKIN, outline=INK, width=3 * SS)
    d.pieslice([(cx - 31) * SS, 26 * SS, (cx + 31) * SS, 88 * SS], 180, 360,
               fill=(18, 18, 22, 255))
    poly(d, [(cx - 31, 58), (cx - 16, 48), (cx - 6, 58), (cx + 4, 48),
             (cx + 14, 58), (cx + 24, 48), (cx + 31, 58), (cx + 31, 68),
             (cx - 31, 68)], fill=(18, 18, 22, 255))
    line(d, [(cx - 29, 72), (cx + 29, 72)], 4, fill=INK)
    save(img, "heri_porter.png", w, h)


def slime():
    w = h = 150
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (16, 104, 134, 140), fill=(0, 0, 0, 70))
    d.pieslice([14 * SS, 8 * SS, 136 * SS, 146 * SS], 180, 360,
               fill=(84, 196, 110, 235), outline=INK, width=4 * SS)
    rr(d, (14, 76, 136, 132), 26, fill=(84, 196, 110, 235), outline=INK, width=4 * SS)
    el(d, (34, 34, 66, 58), fill=(190, 245, 205, 200))
    el(d, (48, 76, 62, 94), fill=INK)
    el(d, (88, 76, 102, 94), fill=INK)
    d.arc([58 * SS, 88 * SS, 92 * SS, 116 * SS], 15, 165, fill=INK, width=4 * SS)
    save(img, "slime.png", w, h)


def goblin():
    w, h = 160, 190
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    cx = w / 2
    el(d, (24, 150, 136, 182), fill=(0, 0, 0, 70))
    # telinga panjang
    poly(d, [(cx - 30, 52), (6, 22), (cx - 38, 78)], fill=(96, 164, 84, 255),
         outline=INK, width=3 * SS)
    poly(d, [(cx + 30, 52), (w - 6, 22), (cx + 38, 78)], fill=(96, 164, 84, 255),
         outline=INK, width=3 * SS)
    # badan tunik cokelat
    poly(d, [(cx - 36, 96), (cx + 36, 96), (cx + 44, 162), (cx - 44, 162)],
         fill=(122, 90, 56, 255), outline=INK, width=3 * SS)
    line(d, [(cx - 40, 140), (cx + 40, 140)], 9, fill=(70, 48, 30, 255))
    # lengan + pentungan kayu
    line(d, [(cx + 34, 108), (cx + 60, 140)], 15, fill=(96, 164, 84, 255))
    line(d, [(cx + 56, 146), (cx + 74, 96)], 13, fill=BROWN)
    el(d, (cx + 62, 82, cx + 86, 108), fill=BROWN_L, outline=INK, width=3 * SS)
    line(d, [(cx - 34, 108), (cx - 56, 146)], 15, fill=(96, 164, 84, 255))
    # kepala hijau
    el(d, (cx - 38, 26, cx + 38, 104), fill=(110, 186, 92, 255), outline=INK, width=4 * SS)
    el(d, (cx - 24, 58, cx - 8, 76), fill=(255, 220, 90, 255), outline=INK, width=2 * SS)
    el(d, (cx + 8, 58, cx + 24, 76), fill=(255, 220, 90, 255), outline=INK, width=2 * SS)
    el(d, (cx - 19, 63, cx - 13, 71), fill=INK)
    el(d, (cx + 13, 63, cx + 19, 71), fill=INK)
    d.arc([(cx - 18) * SS, 72 * SS, (cx + 18) * SS, 100 * SS], 20, 160, fill=INK, width=4 * SS)
    poly(d, [(cx - 12, 90), (cx - 6, 90), (cx - 9, 100)], fill=CREAM)
    save(img, "goblin.png", w, h)


def magic_trap():
    w = h = 160
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (8, 22, 152, 140), outline=(168, 84, 220, 255), width=6 * SS)
    el(d, (28, 38, 132, 124), outline=(220, 140, 255, 220), width=4 * SS)
    cx, cy = 80, 81
    pts = []
    for i in range(5):
        a = -math.pi / 2 + i * 4 * math.pi / 5
        pts.append((cx + 44 * math.cos(a), cy + 38 * math.sin(a)))
    for i in range(5):
        line(d, [pts[i], pts[(i + 1) % 5]], 4, fill=(190, 110, 240, 255))
    el(d, (cx - 12, cy - 12, cx + 12, cy + 12), fill=(240, 190, 255, 255),
       outline=(140, 60, 200, 255), width=3 * SS)
    save(img, "magic_trap.png", w, h)


def cart():
    w, h = 200, 300
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (12, 20, w - 12, h - 10), fill=(0, 0, 0, 70))
    for x, y in [(2, 196), (w - 34, 196)]:
        el(d, (x, y, x + 32, y + 72), fill=(90, 62, 38, 255), outline=INK, width=4 * SS)
        el(d, (x + 9, y + 24, x + 23, y + 48), fill=BROWN_L)
    rr(d, (24, 70, w - 24, 268), 10, fill=(150, 106, 62, 255), outline=INK, width=4 * SS)
    for y in (112, 154, 196, 238):
        line(d, [(30, y), (w - 30, y)], 4, fill=(110, 76, 44, 255))
    # muatan karung & tong
    el(d, (40, 84, 96, 140), fill=(206, 182, 140, 255), outline=INK, width=3 * SS)
    el(d, (102, 84, 160, 140), fill=(188, 160, 116, 255), outline=INK, width=3 * SS)
    rr(d, (66, 140, 134, 214), 16, fill=BROWN, outline=INK, width=3 * SS)
    line(d, [(66, 162), (134, 162)], 6, fill=INK)
    line(d, [(66, 192), (134, 192)], 6, fill=INK)
    # gagang depan
    line(d, [(56, 74), (36, 18)], 9, fill=(90, 62, 38, 255))
    line(d, [(w - 56, 74), (w - 36, 18)], 9, fill=(90, 62, 38, 255))
    save(img, "cart.png", w, h)


def demon_king():
    """Raja Iblis (PROPOSED game): siluet besar bertanduk, jubah ungu-hitam. 420x520."""
    w, h = 420, 520
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    cx = w / 2
    # aura
    el(d, (30, 30, w - 30, h - 40), fill=(90, 30, 110, 90))
    el(d, (70, 70, w - 70, h - 80), fill=(120, 40, 140, 70))
    # jubah besar
    poly(d, [(cx - 90, 170), (cx + 90, 170), (cx + 168, 492), (cx + 90, 506),
             (cx, 486), (cx - 90, 506), (cx - 168, 492)],
         fill=(44, 28, 62, 255), outline=INK, width=5 * SS)
    poly(d, [(cx - 90, 170), (cx, 210), (cx + 90, 170), (cx + 120, 492),
             (cx, 462), (cx - 120, 492)], fill=(74, 40, 96, 255))
    # bahu berzirah + lengan cakar
    el(d, (cx - 168, 158, cx - 62, 252), fill=(58, 44, 78, 255), outline=GOLD, width=4 * SS)
    el(d, (cx + 62, 158, cx + 168, 252), fill=(58, 44, 78, 255), outline=GOLD, width=4 * SS)
    line(d, [(cx - 128, 238), (cx - 168, 348)], 34, fill=(58, 44, 78, 255))
    line(d, [(cx + 128, 238), (cx + 168, 348)], 34, fill=(58, 44, 78, 255))
    for sx in (-1, 1):
        for i in range(3):
            x = cx + sx * (168 + (i - 1) * 16)
            poly(d, [(x - 8, 352), (x + 8, 352), (x, 392)], fill=CREAM, outline=INK, width=2 * SS)
    # dada + inti lemah (titik segel) di tengah
    poly(d, [(cx - 76, 196), (cx + 76, 196), (cx + 56, 330), (cx - 56, 330)],
         fill=(52, 36, 74, 255), outline=GOLD, width=4 * SS)
    el(d, (cx - 34, 238, cx + 34, 306), fill=(255, 120, 60, 255),
       outline=(255, 220, 140, 255), width=5 * SS)
    el(d, (cx - 16, 256, cx + 16, 288), fill=(255, 230, 160, 255))
    # kepala + tanduk melengkung
    for sx in (-1, 1):
        poly(d, [(cx + sx * 44, 92), (cx + sx * 128, 26), (cx + sx * 142, 12),
                 (cx + sx * 96, 78), (cx + sx * 62, 122)],
             fill=(226, 214, 192, 255), outline=INK, width=4 * SS)
    el(d, (cx - 62, 62, cx + 62, 196), fill=(96, 62, 110, 255), outline=INK, width=5 * SS)
    # mahkota emas
    poly(d, [(cx - 58, 84), (cx - 58, 44), (cx - 30, 70), (cx, 34), (cx + 30, 70),
             (cx + 58, 44), (cx + 58, 84)], fill=GOLD, outline=INK, width=4 * SS)
    el(d, (cx - 10, 58, cx + 10, 78), fill=(220, 50, 70, 255))
    # mata menyala + mulut
    poly(d, [(cx - 42, 118), (cx - 12, 110), (cx - 16, 128), (cx - 40, 130)],
         fill=(255, 190, 60, 255))
    poly(d, [(cx + 42, 118), (cx + 12, 110), (cx + 16, 128), (cx + 40, 130)],
         fill=(255, 190, 60, 255))
    d.arc([(cx - 30) * SS, 132 * SS, (cx + 30) * SS, 176 * SS], 15, 165,
          fill=(255, 160, 90, 255), width=5 * SS)
    for i, x in enumerate((cx - 20, cx, cx + 20)):
        poly(d, [(x - 7, 158), (x + 7, 158), (x, 176)], fill=CREAM)
    save(img, "demon_king.png", w, h)


def fireball():
    w = h = 110
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    poly(d, [(55, 2), (72, 34), (55, 26), (40, 34)], fill=(255, 140, 40, 220))
    el(d, (16, 22, 94, 104), fill=(240, 96, 32, 255), outline=(160, 50, 20, 255), width=4 * SS)
    el(d, (32, 40, 78, 88), fill=(255, 176, 64, 255))
    el(d, (44, 54, 66, 78), fill=(255, 238, 170, 255))
    save(img, "fireball.png", w, h)


def seal_package():
    w = h = 140
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (6, 6, 134, 134), fill=(255, 220, 130, 110))
    rr(d, (24, 36, 116, 118), 8, fill=BROWN_L, outline=INK, width=4 * SS)
    line(d, [(70, 36), (70, 118)], 7, fill=GOLD)
    line(d, [(24, 76), (116, 76)], 7, fill=GOLD)
    el(d, (50, 56, 90, 96), fill=(255, 246, 214, 255), outline=GOLD, width=4 * SS)
    poly(d, [(70, 62), (80, 76), (70, 90), (60, 76)], fill=(220, 60, 60, 255))
    save(img, "seal_package.png", w, h)


def flag():
    w, h = 110, 150
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    line(d, [(24, 8), (24, 144)], 8, fill=(90, 62, 38, 255))
    poly(d, [(26, 12), (102, 34), (26, 58)], fill=(64, 176, 96, 255), outline=INK, width=3 * SS)
    el(d, (44, 26, 62, 44), fill=CREAM)
    save(img, "flag.png", w, h)


def tree():
    w, h = 150, 190
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    rr(d, (66, 118, 84, 182), 6, fill=(90, 62, 38, 255))
    for box in [(18, 40, 96, 118), (54, 40, 132, 118), (36, 8, 114, 86)]:
        el(d, box, fill=(66, 146, 76, 255), outline=(40, 100, 52, 255), width=4 * SS)
    el(d, (48, 36, 78, 62), fill=(110, 190, 110, 200))
    save(img, "tree.png", w, h)


def write_wav(name, samples, sr=22050):
    with wave.open(os.path.join(AUD, name), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767))))
                                 for s in samples))
    print("wrote", name)


def extra_sfx():
    sr = 22050
    # letusan jauh non-grafis: burst noise pendek + gema rendah
    shot = []
    for i in range(int(sr * 0.5)):
        t = i / sr
        env = math.exp(-t * 14)
        v = (math.sin(t * 9973.0) * math.cos(t * 6131.0)) * env
        v += math.sin(2 * math.pi * 58 * t) * math.exp(-t * 6) * 0.6
        shot.append(v * 0.8)
    write_wav("shot.wav", shot)
    # portal isekai: arpeggio naik berkilau
    portal = []
    for f in (392, 523, 659, 784, 1046, 1318):
        for i in range(int(sr * 0.16)):
            t = i / sr
            portal.append((math.sin(2 * math.pi * f * t)
                           + 0.4 * math.sin(2 * math.pi * f * 2 * t)) * 0.3
                          * (1 - i / (sr * 0.16) * 0.5))
    write_wav("portal.wav", portal)
    # lempar paket
    throw = []
    for i in range(int(sr * 0.3)):
        t = i / sr
        f = 500 + 900 * (i / (sr * 0.3))
        throw.append(math.sin(2 * math.pi * f * t) * 0.25 * (1 - i / (sr * 0.3)))
    write_wav("throw.wav", throw)
    # boss kena segel
    hit = []
    for i in range(int(sr * 0.45)):
        t = i / sr
        v = math.sin(2 * math.pi * 98 * t) * math.exp(-t * 5)
        v += math.sin(2 * math.pi * 740 * t) * math.exp(-t * 9) * 0.5
        hit.append(v * 0.65)
    write_wav("boss_hit.wav", hit)


if __name__ == "__main__":
    # heri_porter/slime/goblin/demon_king: redesign di
    # make_assets_redesign.py (jangan timpa dengan desain lama)
    magic_trap()
    cart()
    fireball()
    seal_package()
    flag()
    tree()
    extra_sfx()
    print("ISEKAI-ASSETS-SELESAI")
