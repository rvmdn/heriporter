#!/usr/bin/env python3
"""Generate semua art 2D + SFX Heri Porter: Antar Paket! secara prosedural.
Tidak ada aset pihak ketiga. Palet mengikuti reference sheet Heri:
hitam, cokelat, merah jaket, krem, emas."""
import math
import os
import struct
import wave

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
AUD = os.path.join(ROOT, "assets", "audio")
STORE = os.path.join(ROOT, "store")
SS = 3  # supersampling

INK = (28, 24, 24, 255)
RED = (196, 48, 42, 255)
RED_D = (150, 32, 30, 255)
BROWN = (110, 72, 44, 255)
BROWN_L = (168, 118, 72, 255)
CREAM = (246, 236, 218, 255)
GOLD = (212, 160, 64, 255)
SKIN = (243, 201, 164, 255)
GLASS = (52, 74, 92, 255)
TIRE = (34, 34, 38, 255)


def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))


def save(img, path, w, h):
    img = img.resize((w, h), Image.LANCZOS)
    img.save(path)
    print("wrote", os.path.relpath(path, ROOT), img.size)


def rr(d, box, rad, **kw):
    d.rounded_rectangle([c * SS for c in box], radius=rad * SS, **kw)


def el(d, box, **kw):
    d.ellipse([c * SS for c in box], **kw)


def poly(d, pts, **kw):
    d.polygon([(x * SS, y * SS) for x, y in pts], **kw)


def line(d, pts, w=3, **kw):
    d.line([(x * SS, y * SS) for x, y in pts], width=w * SS, **kw)


def heri_motor():
    """Heri naik motor matic, tampak atas-belakang. 220x300."""
    w, h = 220, 300
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    cx = w / 2
    # bayangan
    el(d, (cx - 62, 34, cx + 62, 292), fill=(0, 0, 0, 70))
    # roda
    rr(d, (cx - 10, 2, cx + 10, 46), 10, fill=TIRE)
    rr(d, (cx - 13, 232, cx + 13, 294), 12, fill=TIRE)
    # bodi matic merah
    poly(d, [(cx - 34, 78), (cx + 34, 78), (cx + 44, 150), (cx + 38, 238),
             (cx - 38, 238), (cx - 44, 150)], fill=RED, outline=INK, width=3 * SS)
    # dek kaki hitam
    poly(d, [(cx - 40, 150), (cx + 40, 150), (cx + 36, 196), (cx - 36, 196)], fill=INK)
    # spion + stang
    line(d, [(cx - 30, 84), (cx - 66, 58)], 6, fill=INK)
    line(d, [(cx + 30, 84), (cx + 66, 58)], 6, fill=INK)
    el(d, (cx - 84, 42, cx - 52, 66), fill=GLASS, outline=INK, width=3 * SS)
    el(d, (cx + 52, 42, cx + 84, 66), fill=GLASS, outline=INK, width=3 * SS)
    rr(d, (cx - 52, 76, cx + 52, 92), 8, fill=INK)
    # lengan jaket merah ke stang
    line(d, [(cx - 40, 140), (cx - 48, 88)], 20, fill=RED)
    line(d, [(cx + 40, 140), (cx + 48, 88)], 20, fill=RED)
    el(d, (cx - 58, 76, cx - 38, 96), fill=INK)  # sarung tangan
    el(d, (cx + 38, 76, cx + 58, 96), fill=INK)
    # torso jaket merah-hitam
    poly(d, [(cx - 46, 128), (cx + 46, 128), (cx + 42, 208), (cx - 42, 208)],
         fill=RED, outline=INK, width=3 * SS)
    poly(d, [(cx - 46, 128), (cx - 14, 128), (cx - 16, 208), (cx - 42, 208)], fill=INK)
    poly(d, [(cx + 14, 128), (cx + 46, 128), (cx + 42, 208), (cx + 16, 208)], fill=INK)
    rr(d, (cx - 42, 196, cx + 42, 208), 4, fill=CREAM)
    # kepala: rambut hitam berantakan + tali kacamata
    el(d, (cx - 29, 70, cx + 29, 130), fill=SKIN, outline=INK, width=3 * SS)
    # rambut hitam menutup separuh atas kepala (tampak atas-belakang)
    d.pieslice([(cx - 31) * SS, 62 * SS, (cx + 31) * SS, 124 * SS], 180, 360,
               fill=(18, 18, 22, 255))
    poly(d, [(cx - 31, 94), (cx - 18, 84), (cx - 8, 94), (cx + 2, 84),
             (cx + 12, 94), (cx + 22, 84), (cx + 31, 94), (cx + 31, 104),
             (cx - 31, 104)], fill=(18, 18, 22, 255))
    line(d, [(cx - 29, 108), (cx + 29, 108)], 4, fill=INK)  # tali kacamata
    # box paket cokelat di belakang + logo kubus
    rr(d, (cx - 52, 212, cx + 52, 282), 10, fill=BROWN, outline=INK, width=4 * SS)
    rr(d, (cx - 52, 212, cx + 52, 232), 10, fill=BROWN_L)
    line(d, [(cx, 212), (cx, 282)], 4, fill=(80, 52, 32, 255))
    # logo kubus putih
    bx, by, s = cx, 252, 15
    poly(d, [(bx, by - s), (bx + s, by - s // 2), (bx, by), (bx - s, by - s // 2)],
         outline=CREAM, width=3 * SS)
    poly(d, [(bx - s, by - s // 2), (bx, by), (bx, by + s), (bx - s, by + s // 2)],
         outline=CREAM, width=3 * SS)
    poly(d, [(bx + s, by - s // 2), (bx, by), (bx, by + s), (bx + s, by + s // 2)],
         outline=CREAM, width=3 * SS)
    # lampu belakang
    rr(d, (cx - 16, 284, cx + 16, 294), 5, fill=(230, 60, 50, 255), outline=INK, width=2 * SS)
    save(img, os.path.join(SPR, "heri_motor.png"), w, h)


def car(body, name):
    w, h = 190, 330
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (10, 14, w - 10, h - 8), fill=(0, 0, 0, 70))
    for x, y in [(6, 44), (w - 30, 44), (6, h - 92), (w - 30, h - 92)]:
        rr(d, (x, y, x + 24, y + 52), 9, fill=TIRE)
    rr(d, (18, 8, w - 18, h - 8), 42, fill=body, outline=INK, width=4 * SS)
    # kaca depan/belakang + atap
    poly(d, [(38, 92), (w - 38, 92), (w - 48, 128), (48, 128)], fill=GLASS)
    rr(d, (34, 128, w - 34, 224), 16, fill=tuple(min(255, c + 24) for c in body[:3]) + (255,),
       outline=INK, width=3 * SS)
    poly(d, [(48, 224), (w - 48, 224), (w - 38, 256), (38, 256)], fill=GLASS)
    # lampu
    el(d, (30, 16, 58, 36), fill=(255, 240, 180, 255), outline=INK, width=2 * SS)
    el(d, (w - 58, 16, w - 30, 36), fill=(255, 240, 180, 255), outline=INK, width=2 * SS)
    rr(d, (30, h - 30, 58, h - 14), 6, fill=(220, 50, 45, 255))
    rr(d, (w - 58, h - 30, w - 30, h - 14), 6, fill=(220, 50, 45, 255))
    # spion
    rr(d, (2, 104, 24, 126), 6, fill=body, outline=INK, width=3 * SS)
    rr(d, (w - 24, 104, w - 2, 126), 6, fill=body, outline=INK, width=3 * SS)
    save(img, os.path.join(SPR, name), w, h)


def truck():
    w, h = 210, 440
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (8, 16, w - 8, h - 8), fill=(0, 0, 0, 70))
    for x, y in [(4, 56), (w - 30, 56), (4, h - 110), (w - 30, h - 110), (4, h - 180), (w - 30, h - 180)]:
        rr(d, (x, y, x + 26, y + 56), 9, fill=TIRE)
    # kabin
    rr(d, (16, 8, w - 16, 128), 26, fill=(58, 110, 168, 255), outline=INK, width=4 * SS)
    poly(d, [(34, 58), (w - 34, 58), (w - 42, 96), (42, 96)], fill=GLASS)
    el(d, (28, 16, 56, 36), fill=(255, 240, 180, 255), outline=INK, width=2 * SS)
    el(d, (w - 56, 16, w - 28, 36), fill=(255, 240, 180, 255), outline=INK, width=2 * SS)
    # bak boks krem
    rr(d, (12, 136, w - 12, h - 10), 12, fill=CREAM, outline=INK, width=4 * SS)
    for y in range(176, h - 30, 44):
        line(d, [(20, y), (w - 20, y)], 3, fill=(205, 190, 160, 255))
    rr(d, (w // 2 - 34, h - 34, w // 2 + 34, h - 14), 5, fill=(240, 200, 60, 255),
       outline=INK, width=2 * SS)
    save(img, os.path.join(SPR, "truck.png"), w, h)


def cone():
    w = h = 100
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (8, 62, 92, 94), fill=(0, 0, 0, 70))
    rr(d, (12, 74, 88, 92), 6, fill=(214, 96, 32, 255), outline=INK, width=3 * SS)
    poly(d, [(50, 6), (74, 80), (26, 80)], fill=(238, 118, 36, 255), outline=INK, width=3 * SS)
    poly(d, [(41, 40), (59, 40), (65, 60), (35, 60)], fill=CREAM)
    save(img, os.path.join(SPR, "cone.png"), w, h)


def hole():
    w, h = 170, 120
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (10, 18, 160, 104), fill=(52, 48, 46, 255))
    el(d, (26, 30, 144, 92), fill=(30, 28, 28, 255))
    el(d, (48, 42, 122, 80), fill=(16, 15, 15, 255))
    for pts in [[(20, 60), (2, 52)], [(150, 56), (168, 48)], [(60, 100), (52, 116)],
                [(116, 98), (126, 114)], [(84, 20), (78, 4)]]:
        line(d, pts, 4, fill=(70, 64, 60, 255))
    el(d, (34, 74, 52, 86), fill=(96, 88, 80, 255))
    el(d, (118, 34, 134, 44), fill=(96, 88, 80, 255))
    save(img, os.path.join(SPR, "hole.png"), w, h)


def package(kind):
    w = h = 140
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    base = {"reguler": BROWN_L, "mendesak": (222, 84, 40, 255), "rapuh": (196, 168, 128, 255)}[kind]
    rr(d, (14, 30, 126, 124), 8, fill=base, outline=INK, width=4 * SS)
    poly(d, [(14, 30), (34, 12), (126, 12), (106, 30)], fill=tuple(min(255, c + 30) for c in base[:3]) + (255,),
         outline=INK, width=3 * SS)
    line(d, [(70, 12), (70, 124)], 6, fill=(90, 60, 36, 255))
    line(d, [(14, 58), (126, 58)], 4, fill=(90, 60, 36, 180))
    if kind == "mendesak":  # petir
        poly(d, [(78, 62), (56, 96), (70, 96), (62, 118), (90, 84), (75, 84)],
             fill=(255, 214, 64, 255), outline=INK, width=3 * SS)
    elif kind == "rapuh":  # gelas retak sederhana
        poly(d, [(56, 66), (84, 66), (80, 112), (60, 112)], outline=INK, width=4 * SS)
        line(d, [(70, 66), (64, 84), (74, 92), (66, 110)], 3, fill=RED_D)
    else:  # label alamat
        rr(d, (40, 72, 100, 106), 4, fill=CREAM, outline=INK, width=3 * SS)
        for y in (82, 92, 100):
            line(d, [(48, y), (92, y)], 4, fill=(120, 110, 96, 255))
    save(img, os.path.join(SPR, f"package_{kind}.png"), w, h)


def coin_star():
    img = canvas(90, 90)
    d = ImageDraw.Draw(img)
    el(d, (6, 6, 84, 84), fill=GOLD, outline=(146, 102, 28, 255), width=5 * SS)
    el(d, (18, 18, 72, 72), outline=(255, 226, 140, 255), width=4 * SS)
    save(img, os.path.join(SPR, "coin.png"), 90, 90)

    img = canvas(100, 100)
    d = ImageDraw.Draw(img)
    pts = []
    for i in range(10):
        r = 44 if i % 2 == 0 else 19
        a = -math.pi / 2 + i * math.pi / 5
        pts.append((50 + r * math.cos(a), 52 + r * math.sin(a)))
    poly(d, pts, fill=(255, 196, 48, 255), outline=(146, 102, 28, 255), width=4 * SS)
    save(img, os.path.join(SPR, "star.png"), 100, 100)


def font(size, bold=True):
    paths = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold
        else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ]
    for p in paths:
        if os.path.exists(p):
            return ImageFont.truetype(p, size * SS)
    return ImageFont.load_default()


def icon():
    """Ikon Play 512x512: Heri + box di latar merah-krem."""
    w = h = 512
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, w * SS, h * SS], fill=RED)
    # jalan diagonal
    poly(d, [(-40, 512), (210, 512), (430, 210), (512, 210), (512, 300), (330, 512)],
         fill=(52, 52, 58, 255))
    for i in range(5):
        x, y = 120 + i * 62, 470 - i * 52
        poly(d, [(x, y), (x + 16, y - 6), (x + 40, y - 38), (x + 24, y - 32)], fill=CREAM)
    # matahari krem
    el(d, (330, 36, 486, 192), fill=CREAM)
    save_bg = img.resize((w, h), Image.LANCZOS)
    heri = Image.open(os.path.join(SPR, "heri_motor.png")).resize((330, 450), Image.LANCZOS)
    save_bg.alpha_composite(heri, (66, 40))
    save_bg.save(os.path.join(STORE, "icon-512.png"))
    print("wrote store/icon-512.png", save_bg.size)
    # ikon proyek Godot (128) dari ikon yang sama
    save_bg.resize((128, 128), Image.LANCZOS).save(os.path.join(ROOT, "icon.png"))
    print("wrote icon.png 128x128")


# ---------------- SFX sintesis ----------------

def tone(freq, dur, vol=0.5, shape="sine", slide=0.0, sr=22050):
    out = []
    n = int(sr * dur)
    for i in range(n):
        t = i / sr
        f = freq + slide * (i / n)
        ph = 2 * math.pi * f * t
        if shape == "sine":
            v = math.sin(ph)
        elif shape == "square":
            v = 0.6 if math.sin(ph) >= 0 else -0.6
        elif shape == "noise":
            v = math.sin(ph * 12.9898) * math.cos(ph * 78.233)
        else:
            v = math.sin(ph) + 0.4 * math.sin(2 * ph)
        env = min(1.0, i / (sr * 0.008)) * (1.0 - 0.75 * (i / n))
        out.append(v * vol * env)
    return out


def write_wav(name, samples, sr=22050):
    path = os.path.join(AUD, name)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767))))
                           for s in samples)
        wf.writeframes(frames)
    print("wrote", os.path.relpath(path, ROOT), f"{len(samples)/sr:.2f}s")


def sfx():
    write_wav("click.wav", tone(720, 0.07, 0.35, "tri"))
    write_wav("coin.wav", tone(1180, 0.09, 0.4) + tone(1560, 0.16, 0.4))
    write_wav("crash.wav", tone(120, 0.32, 0.7, "noise", slide=-60) + tone(70, 0.2, 0.5, "sine", -30))
    write_wav("horn.wav", tone(392, 0.28, 0.4, "square") )
    write_wav("success.wav", tone(523, 0.13, 0.42, "tri") + tone(659, 0.13, 0.42, "tri")
              + tone(784, 0.13, 0.42, "tri") + tone(1046, 0.3, 0.46, "tri"))
    write_wav("fail.wav", tone(392, 0.2, 0.42, "tri") + tone(330, 0.2, 0.42, "tri")
              + tone(262, 0.38, 0.42, "tri"))
    write_wav("upgrade.wav", tone(880, 0.1, 0.4, "tri") + tone(1174, 0.22, 0.42, "tri"))
    write_wav("swipe.wav", tone(300, 0.14, 0.22, "noise", slide=500))
    # loop mesin matic: putt-putt rendah, 1 detik, loopable kasar
    sr = 22050
    eng = []
    for i in range(sr):
        t = i / sr
        pulse = 0.55 + 0.45 * math.sin(2 * math.pi * 11 * t)
        v = (math.sin(2 * math.pi * 72 * t) + 0.5 * math.sin(2 * math.pi * 144 * t)) * pulse
        eng.append(v * 0.16)
    write_wav("engine.wav", eng)


if __name__ == "__main__":
    os.makedirs(SPR, exist_ok=True)
    os.makedirs(AUD, exist_ok=True)
    os.makedirs(STORE, exist_ok=True)
    # heri_motor + icon: desain baru di make_assets_redesign.py (jangan timpa)
    car((70, 130, 196, 255), "car_blue.png")
    car((238, 186, 52, 255), "car_yellow.png")
    car((226, 226, 230, 255), "car_white.png")
    truck()
    cone()
    hole()
    for k in ("reguler", "mendesak", "rapuh"):
        package(k)
    coin_star()
    sfx()
    print("ASSETS-SELESAI")
