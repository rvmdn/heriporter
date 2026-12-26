#!/usr/bin/env python3
"""UI papan status isekai (cutscene_v13): frame melayang transparan 640x340.

Teks TIDAK dibakar ke aset — dirender kode dari locale
(`intro.speaker.status_board` + `intro.ch7.status_board`) agar ID/EN
tetap satu aset. Area teks aman pada kanvas 640x340:
- header  : (70, 58)  - (570, 116), rata tengah
- divider : y = 132 (sudah tergambar di aset)
- status  : (50, 152) - (590, 248), rata tengah, baris utama
- (tidak ada area sub/stat: locale hanya punya satu baris status;
  jangan isi stat karangan — perbesar kanvas bila locale bertambah)

Bahasa visual §1.8: teal damask samar, bingkai emas ganda, medali
matahari emas (emblem kerajaan), permata ungu di sudut, glow samar.
Output: assets/cutscene_v13/ui-papan-status.png
Jalankan dari root proyek: python3 tools/make_ui_papan_status.py
"""
import math
import os

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets/cutscene_v13/ui-papan-status.png")

W, H = 640, 340
GOLD = (232, 184, 96, 255)
GOLD_DIM = (176, 132, 62, 255)
PURPLE = (138, 84, 196, 255)
TEAL_GLOW = (64, 200, 190, 255)


def rounded_mask(w, h, radius):
    m = Image.new("L", (w, h), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, w - 1, h - 1), radius=radius, fill=255)
    return m


def sun_medallion(size):
    """Medali matahari emas: cakram + sinar runcing, latar teal gelap."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = size / 2
    d.ellipse((2, 2, size - 3, size - 3), fill=(10, 42, 54, 255),
              outline=GOLD, width=3)
    for i in range(16):
        ang = math.radians(i * 22.5)
        r1 = size * 0.20
        r2 = size * (0.44 if i % 2 == 0 else 0.34)
        spread = math.radians(5)
        pts = [(c + r1 * math.cos(ang - spread), c + r1 * math.sin(ang - spread)),
               (c + r2 * math.cos(ang), c + r2 * math.sin(ang)),
               (c + r1 * math.cos(ang + spread), c + r1 * math.sin(ang + spread))]
        d.polygon(pts, fill=GOLD)
    r = size * 0.17
    d.ellipse((c - r, c - r, c + r, c + r), fill=(246, 205, 110, 255),
              outline=GOLD_DIM, width=2)
    r2 = size * 0.09
    d.ellipse((c - r2, c - r2, c + r2, c + r2), fill=(255, 228, 150, 255))
    return img


def diamond(d, cx, cy, r, fill):
    d.polygon([(cx, cy - r), (cx + r * 0.7, cy), (cx, cy + r), (cx - r * 0.7, cy)],
              fill=fill, outline=GOLD, width=2)


def main():
    pad = 28  # ruang glow di sekeliling panel
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    box = (pad, pad + 14, W - pad, H - pad)  # panel; atas ekstra untuk medali

    # Glow samar teal-emas di belakang panel.
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).rounded_rectangle(box, radius=30, fill=(46, 170, 160, 120))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(16)))

    # Isi panel: gradien vertikal navy-teal semi-transparan.
    pw, ph = box[2] - box[0], box[3] - box[1]
    fill = Image.new("RGBA", (pw, ph))
    fd = ImageDraw.Draw(fill)
    top, bot = (16, 44, 66, 228), (12, 16, 48, 238)
    for y in range(ph):
        t = y / max(ph - 1, 1)
        fd.line((0, y, pw, y),
                fill=tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(4)))
    # Damask samar: kisi belah ketupat titik emas alpha rendah.
    for gy in range(30, ph - 10, 54):
        offset = 27 if (gy // 54) % 2 else 0
        for gx in range(30 + offset, pw - 10, 54):
            fd.polygon([(gx, gy - 5), (gx + 4, gy), (gx, gy + 5), (gx - 4, gy)],
                       fill=(232, 184, 96, 13))
            fd.ellipse((gx - 1, gy - 1, gx + 1, gy + 1), fill=(232, 184, 96, 20))
    img.paste(fill, (box[0], box[1]), rounded_mask(pw, ph, 30))

    d = ImageDraw.Draw(img)
    # Bingkai emas ganda.
    d.rounded_rectangle(box, radius=30, outline=GOLD, width=4)
    inner = (box[0] + 11, box[1] + 11, box[2] - 11, box[3] - 11)
    d.rounded_rectangle(inner, radius=22, outline=GOLD_DIM, width=2)
    # Permata ungu di empat sudut bingkai dalam.
    for cx, cy in [(inner[0] + 16, inner[1] + 16), (inner[2] - 16, inner[1] + 16),
                   (inner[0] + 16, inner[3] - 16), (inner[2] - 16, inner[3] - 16)]:
        diamond(d, cx, cy, 10, PURPLE)
    # Divider header/status dengan belah ketupat tengah (y=132 kanvas).
    dy = 132
    d.line((box[0] + 70, dy, W // 2 - 26, dy), fill=GOLD_DIM, width=2)
    d.line((W // 2 + 26, dy, box[2] - 70, dy), fill=GOLD_DIM, width=2)
    diamond(d, W // 2, dy, 11, PURPLE)
    # Medali matahari menimpa tepi atas tengah.
    med = sun_medallion(64)
    img.alpha_composite(med, (W // 2 - 32, box[1] - 32))

    img.save(OUT)
    print(f"{OUT}: {W}x{H}, {os.path.getsize(OUT) // 1024} KB")


if __name__ == "__main__":
    main()
