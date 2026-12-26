#!/usr/bin/env python3
"""v0.11 ending art: chroma-key aset generate (gunung/pasukan/portal)
+ ikon Dash chevron & Teleport* pinjaman ber-badge segel.
Sumber _raw/ di-exclude dari export; hasil PNG transparan di
assets/ending_v11/ dan assets/ui_v9/btn_dash_v11.png /
btn_teleport_loan.png."""
import glob
import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
RAW = os.path.join(ROOT, "assets/ending_v11/_raw")
OUT = os.path.join(ROOT, "assets/ending_v11")


def key_magenta(im: Image.Image) -> Image.Image:
    """Magenta #FF00FF -> alpha, despill tepi (kurangi R/B berlebih)."""
    a = np.asarray(im.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # jarak ke magenta murni; magenta-ness = min(r,b)-g
    m = np.minimum(r, b) - g
    alpha = np.clip(1.0 - (m - 28.0) / 110.0, 0.0, 1.0)
    # despill: batasi r,b ke g + sisa sesuai alpha
    spill = np.maximum(m - 40.0, 0.0) * (1.0 - alpha * 0.35)
    r2 = np.clip(r - spill, 0, 255)
    b2 = np.clip(b - spill, 0, 255)
    out = np.dstack([r2, g, b2, alpha * 255.0]).astype(np.uint8)
    img = Image.fromarray(out, "RGBA")
    # erosi alpha 1px untuk membuang fringe magenta
    al = img.split()[3].filter(ImageFilter.MinFilter(3))
    img.putalpha(al)
    return img


def trim(im: Image.Image, pad: int = 6) -> Image.Image:
    box = im.split()[3].getbbox()
    if not box:
        return im
    x0 = max(box[0] - pad, 0); y0 = max(box[1] - pad, 0)
    x1 = min(box[2] + pad, im.width); y1 = min(box[3] + pad, im.height)
    return im.crop((x0, y0, x1, y1))


def save(im: Image.Image, name: str, max_w: int = 0) -> None:
    if max_w and im.width > max_w:
        im = im.resize((max_w, int(im.height * max_w / im.width)),
                       Image.LANCZOS)
    im.save(os.path.join(OUT, name), optimize=True)
    print(name, im.size)


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    raws = sorted(glob.glob(os.path.join(RAW, "*.webp")))
    by_size = {}
    for p in raws:
        by_size[Image.open(p).size] = p
    mountain = key_magenta(Image.open(by_size[(1536, 1024)]))
    save(trim(mountain), "mountain.png", 1100)
    portal = key_magenta(Image.open(by_size[(1024, 1536)]))
    save(trim(portal), "portal.png", 560)
    sheet = key_magenta(Image.open(by_size[(1536, 1536)]))
    names = (["kingdom_%d" % i for i in range(4)]
             + ["hero_%d" % i for i in range(4)]
             + ["demon_%d" % i for i in range(4)])
    cw, ch = sheet.width // 4, sheet.height // 3
    for idx, name in enumerate(names):
        cell = sheet.crop(((idx % 4) * cw, (idx // 4) * ch,
                           (idx % 4 + 1) * cw, (idx // 4 + 1) * ch))
        cell = trim(cell, 4)
        # kanvas seragam, kaki di dasar (anchor bottom-center)
        canvas = Image.new("RGBA", (384, 448), (0, 0, 0, 0))
        scale = min(376 / cell.width, 440 / cell.height)
        cell = cell.resize((int(cell.width * scale),
                            int(cell.height * scale)), Image.LANCZOS)
        canvas.alpha_composite(cell, ((384 - cell.width) // 2,
                                      448 - cell.height - 4))
        save(canvas, name + ".png")
    make_icons()


def make_icons() -> None:
    ui = os.path.join(ROOT, "assets/ui_v9")
    dash_src = Image.open(os.path.join(ui, "btn_dash.png")).convert("RGBA")
    w, h = dash_src.size
    cx, cy, rad = w / 2, h / 2 - 4, 104
    # interior teal gelap gradasi + chevron kecepatan krem-oranye
    icon = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(icon)
    for i in range(int(rad * 2)):
        t = i / (rad * 2)
        col = (int(8 + 10 * t), int(70 + 60 * (1 - t)), int(78 + 40 * (1 - t)), 255)
        d.line([(cx - rad, cy - rad + i), (cx + rad, cy - rad + i)], fill=col)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).ellipse([cx - rad, cy - rad, cx + rad, cy + rad], fill=255)
    icon.putalpha(mask)
    d = ImageDraw.Draw(icon)
    # garis kecepatan kiri
    for j, (yy, ln) in enumerate([(-46, 62), (-16, 84), (16, 84), (46, 62)]):
        d.rounded_rectangle([cx - 88, cy + yy - 6, cx - 88 + ln, cy + yy + 6],
                            6, fill=(140, 230, 225, 200))
    # tiga chevron >>> (dash = melaju, bukan portal)
    for k, col in enumerate([(255, 176, 66, 255), (255, 214, 130, 255),
                             (255, 244, 214, 255)]):
        x = cx - 34 + k * 40
        pts = [(x, cy - 58), (x + 44, cy), (x, cy + 58),
               (x + 22, cy + 58), (x + 58, cy), (x + 22, cy - 58)]
        # chevron tebal via poligon luar-dalam
        d.polygon([(x, cy - 60), (x + 52, cy), (x, cy + 60),
                   (x + 26, cy + 60), (x + 66, cy), (x + 26, cy - 60)],
                  fill=col)
    # bingkai emas dari ikon lama (anulus luar)
    ring_mask = Image.new("L", (w, h), 0)
    rd = ImageDraw.Draw(ring_mask)
    rd.ellipse([cx - rad - 22, cy - rad - 22, cx + rad + 22, cy + rad + 22], fill=255)
    rd.ellipse([cx - rad + 2, cy - rad + 2, cx + rad - 2, cy + rad - 2], fill=0)
    frame = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    frame.paste(dash_src, (0, 0), ring_mask)
    icon.alpha_composite(frame)
    icon.save(os.path.join(ui, "btn_dash_v11.png"), optimize=True)
    print("btn_dash_v11.png", icon.size)
    # Teleport* pinjaman: pusaran ungu + badge segel emas '*' + rantai
    loan = Image.open(os.path.join(ui, "btn_teleport.png")).convert("RGBA")
    d = ImageDraw.Draw(loan)
    bx, by, br = w - 56, h - 62, 48
    d.ellipse([bx - br - 5, by - br - 5, bx + br + 5, by + br + 5],
              fill=(58, 34, 8, 255))
    d.ellipse([bx - br, by - br, bx + br, by + br], fill=(232, 176, 64, 255))
    d.ellipse([bx - br + 9, by - br + 9, bx + br - 9, by + br - 9],
              outline=(140, 92, 20, 255), width=4)
    for k in range(6):  # bintang segel (asterisk pinjaman)
        ang = k * math.pi / 3
        d.line([(bx - math.cos(ang) * 22, by - math.sin(ang) * 22),
                (bx + math.cos(ang) * 22, by + math.sin(ang) * 22)],
               fill=(84, 48, 8, 255), width=9)
    d.ellipse([bx - 7, by - 7, bx + 7, by + 7], fill=(255, 240, 200, 255))
    loan.save(os.path.join(ui, "btn_teleport_loan.png"), optimize=True)
    print("btn_teleport_loan.png", loan.size)


if __name__ == "__main__":
    main()
