#!/usr/bin/env python3
"""Potong 3 bingkai rarity aset Guren utuh (termasuk ornamen bawah),
buang green screen, lalu perpanjang bagian tengah polos saja menjadi
rasio kartu draft 216x628. Ornamen atas/bawah tidak diregangkan,
jadi bagian bawah tidak tampak lepas dari bingkai."""
from PIL import Image
import numpy as np, os

SRC = os.path.expanduser("~/workspace/user/media_library/image/image-4c796405.jpg")
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "ui_frames_v23")
# bbox terdeteksi dari proyeksi non-hijau; pad kecil agar ornamen utuh
BOXES = {"card_langka": (40, 88, 542, 816),
         "card_legend": (570, 88, 1102, 816),
         "card_biasa": (1136, 88, 1628, 816)}
W, H = 432, 1256          # 2x rect kartu 216x628
TOP, BOT = 180, 180       # zona ornamen yang dipertahankan apa adanya

im = Image.open(SRC).convert("RGB")
for name, box in BOXES.items():
    crop = im.crop(box)
    a = np.array(crop).astype(np.int16)
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    green = (g > 120) & (g > r * 1.6) & (g > b * 1.6)
    alpha = np.where(green, 0, 255).astype(np.uint8)
    # despill tepi: hijau berlebih dipotong ke maks(r,b)
    a[:, :, 1] = np.minimum(g, np.maximum(r, b) + 18)
    rgba = np.dstack([a.astype(np.uint8), alpha])
    img = Image.fromarray(rgba, "RGBA")
    img = img.crop(img.getbbox())                 # trim transparan
    img = img.resize((W, round(img.height * W / img.width)), Image.LANCZOS)
    top = img.crop((0, 0, W, TOP + 80))
    bot = img.crop((0, img.height - BOT - 80, W, img.height))
    # strip tengah polos (tanpa ornamen samping) yang diperpanjang,
    # supaya ornamen samping tidak ikut melar
    sy = int(img.height * 0.36)
    mid_src = img.crop((0, sy, W, sy + 40))
    mid = mid_src.resize((W, H - TOP - BOT), Image.LANCZOS)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.paste(mid, (0, TOP))
    # ornamen atas/bawah overlap 80px dengan fade agar sambungan
    # warna tidak terlihat sebagai garis lepas
    fade = 80
    ramp = np.linspace(255, 0, fade, dtype=np.float32)
    for part, y, flip in [(top, 0, False), (bot, H - BOT - 80, True)]:
        mp = np.full((part.height, W), 255, np.float32)
        if flip: mp[:fade] = ramp[::-1][:, None]
        else: mp[-fade:] = ramp[:, None]
        base = np.array(part)[:, :, 3].astype(np.float32)
        out.paste(part, (0, y),
                  Image.fromarray((mp * base / 255).astype(np.uint8)))
    path = os.path.normpath(os.path.join(OUT, name + ".png"))
    out.save(path)
    print(name, out.size, "bbox", out.getbbox())
