#!/usr/bin/env python3
"""Ikon 512 + icon.png proyek dari sprite v5 heri_front.

Komposisi/latar mengikuti ikon redesign v0.4.0 (teal, matahari krem,
bukit merah, aspal) agar identitas store tidak berubah total; hanya
karakternya yang diganti art v5.
"""
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    w = h = 512
    img = Image.new("RGBA", (w, h), (16, 96, 104, 255))
    d = ImageDraw.Draw(img, "RGBA")
    # matahari krem kecil di sudut kanan-atas (tidak mendominasi ikon)
    d.ellipse([348, -78, 566, 140], fill=(246, 236, 218, 255))
    d.ellipse([372, -54, 542, 116], fill=(252, 244, 226, 255))
    # awan lembut kiri-atas + kilau bintang kecil
    for cx, cy, r in ((70, 74, 30), (112, 62, 38), (152, 76, 28)):
        d.ellipse([cx - r, cy - r * 0.62, cx + r, cy + r * 0.62],
                  fill=(255, 255, 255, 215))
    for cx, cy in ((300, 66), (262, 118)):
        d.polygon([(cx, cy - 13), (cx + 4, cy - 4), (cx + 13, cy),
                   (cx + 4, cy + 4), (cx, cy + 13), (cx - 4, cy + 4),
                   (cx - 13, cy), (cx - 4, cy - 4)],
                  fill=(255, 224, 130, 255))
    d.polygon([(0, 512), (0, 392), (512, 300), (512, 512)], fill=(196, 48, 42, 255))
    d.polygon([(0, 512), (0, 452), (512, 372), (512, 512)], fill=(52, 52, 58, 255))
    for i in range(4):
        x, y = 40 + i * 118, 478 - i * 18
        d.polygon([(x, y), (x + 52, y - 8), (x + 58, y + 6), (x + 6, y + 14)],
                  fill=(246, 236, 218, 255))
    heri = Image.open(os.path.join(
        ROOT, "assets/sprites_v5/heri_front.png")).convert("RGBA")
    target_h = 482
    heri = heri.resize(
        (round(heri.width * target_h / heri.height), target_h), Image.LANCZOS)
    img.alpha_composite(heri, (58, 512 - target_h - 4))
    pkg = Image.open(os.path.join(
        ROOT, "assets/sprites/package_mendesak.png")).convert("RGBA")
    pkg = pkg.resize((150, 150), Image.LANCZOS)
    img.alpha_composite(pkg, (336, 330))
    os.makedirs(os.path.join(ROOT, "store"), exist_ok=True)
    img.save(os.path.join(ROOT, "store/icon-512.png"))
    print("wrote store/icon-512.png", img.size)
    img.resize((128, 128), Image.LANCZOS).save(os.path.join(ROOT, "icon.png"))
    print("wrote icon.png 128x128")


if __name__ == "__main__":
    main()
