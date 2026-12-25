#!/usr/bin/env python3
"""Aset cutscene tertembak: merpati + titik laser. Prosedural, non-grafis."""
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
SS = 3
INK = (40, 42, 52, 255)
GREY = (150, 156, 168, 255)
GREY_D = (104, 112, 128, 255)
CREAM = (240, 238, 232, 255)


def canvas(w, h):
    return Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))


def save(img, name, w, h):
    img.resize((w, h), Image.LANCZOS).save(os.path.join(SPR, name))
    print("wrote", name)


def el(d, box, **kw):
    d.ellipse([c * SS for c in box], **kw)


def poly(d, pts, **kw):
    d.polygon([(x * SS, y * SS) for x, y in pts], **kw)


def line(d, pts, w=3, **kw):
    d.line([(x * SS, y * SS) for x, y in pts], width=w * SS, **kw)


def pigeon():
    w, h = 130, 110
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    # ekor
    poly(d, [(18, 66), (2, 92), (34, 88), (40, 72)], fill=GREY_D, outline=INK, width=3 * SS)
    # badan
    el(d, (24, 34, 104, 92), fill=GREY, outline=INK, width=3 * SS)
    # sayap
    el(d, (38, 44, 92, 84), fill=GREY_D)
    line(d, [(46, 62), (86, 58)], 4, fill=INK)
    # leher hijau-ungu khas merpati + kepala
    el(d, (84, 22, 116, 62), fill=(84, 150, 128, 255), outline=INK, width=3 * SS)
    el(d, (96, 12, 124, 42), fill=GREY, outline=INK, width=3 * SS)
    el(d, (110, 22, 118, 30), fill=(220, 70, 60, 255))
    poly(d, [(122, 28), (130, 32), (121, 36)], fill=(240, 170, 80, 255), outline=INK, width=2 * SS)
    # kaki di kabel
    line(d, [(58, 90), (58, 104)], 4, fill=(220, 110, 90, 255))
    line(d, [(72, 90), (72, 104)], 4, fill=(220, 110, 90, 255))
    save(img, "pigeon.png", w, h)


def pigeon_fly():
    w, h = 150, 110
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    # sayap terentang ke atas
    poly(d, [(66, 58), (14, 8), (30, 4), (74, 40)], fill=GREY_D, outline=INK, width=3 * SS)
    poly(d, [(84, 58), (136, 8), (120, 4), (76, 40)], fill=GREY, outline=INK, width=3 * SS)
    poly(d, [(62, 78), (48, 104), (70, 98), (78, 82)], fill=GREY_D, outline=INK, width=3 * SS)
    el(d, (52, 44, 104, 90), fill=GREY, outline=INK, width=3 * SS)
    el(d, (92, 34, 120, 64), fill=(84, 150, 128, 255), outline=INK, width=3 * SS)
    el(d, (104, 26, 130, 52), fill=GREY, outline=INK, width=3 * SS)
    el(d, (118, 34, 125, 41), fill=(220, 70, 60, 255))
    poly(d, [(128, 40), (140, 44), (128, 48)], fill=(240, 170, 80, 255), outline=INK, width=2 * SS)
    save(img, "pigeon_fly.png", w, h)


def laser_dot():
    w = h = 64
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    el(d, (4, 4, 60, 60), fill=(255, 40, 40, 70))
    el(d, (14, 14, 50, 50), fill=(255, 30, 30, 150))
    el(d, (23, 23, 41, 41), fill=(255, 60, 50, 255))
    el(d, (28, 28, 36, 36), fill=(255, 220, 210, 255))
    save(img, "laser_dot.png", w, h)


if __name__ == "__main__":
    pigeon()
    pigeon_fly()
    laser_dot()
    print("CUTSCENE-ASSETS-SELESAI")
