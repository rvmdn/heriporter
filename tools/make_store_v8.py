#!/usr/bin/env python3
"""Store asset premium v0.8: icon close-up bingkai emas + feature graphic
dari menu_bg v8, rasio Heri:Raja Iblis 1:2,2, teks skill tree/draft."""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def font(size, serif=True):
    p = ("/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf"
         if serif else
         "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf")
    return ImageFont.truetype(p, size)

def sprite_v8(name, target_h):
    folder = "sprites_v8_canon" if name.startswith("heri") else "sprites_v8"
    im = Image.open(os.path.join(ROOT, "assets", folder, name + ".png")).convert("RGBA")
    return im.resize((round(im.width * target_h / im.height), target_h), Image.LANCZOS)

def icon():
    heri = Image.open(os.path.join(ROOT, "assets/sprites_v8_canon/heri_bust_real.png")).convert("RGBA")
    crop = heri.crop((40, 0, 470, 430))  # bust canon berkacamata
    img = Image.new("RGB", (512, 512), (16, 52, 66))
    d = ImageDraw.Draw(img, "RGBA")
    for y in range(512):
        t = y / 512
        d.line([(0, y), (512, y)], fill=(int(14 + 34 * t), int(52 + 30 * t), int(70 - 8 * t)))
    glow = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([52, 22, 460, 430], fill=(245, 158, 62, 130))
    img = Image.alpha_composite(img.convert("RGBA"), glow.filter(ImageFilter.GaussianBlur(18))).convert("RGB")
    d = ImageDraw.Draw(img, "RGBA")
    d.ellipse([66, 36, 446, 416], fill=(232, 126, 44, 255))
    d.ellipse([86, 56, 426, 396], fill=(248, 166, 66, 255))
    # god rays miring
    for x0, wdt in ((40, 70), (170, 44), (290, 30)):
        d.polygon([(x0, 0), (x0 + wdt, 0), (x0 + wdt + 150, 512), (x0 + 150, 512)],
                  fill=(255, 205, 110, 42))
    scale = 488 / crop.height
    face = crop.resize((round(crop.width * scale), 488), Image.LANCZOS)
    img.paste(face, ((512 - face.width) // 2, 512 - 488), face)
    d = ImageDraw.Draw(img, "RGBA")
    # bingkai emas ganda premium + kunang-kunang
    d.rounded_rectangle([6, 6, 506, 506], 64, outline=(212, 160, 64, 255), width=10)
    d.rounded_rectangle([22, 22, 490, 490], 52, outline=(255, 220, 150, 200), width=4)
    for x, y, r in ((70, 120, 5), (440, 90, 4), (452, 300, 5), (58, 330, 4), (120, 60, 3)):
        d.ellipse([x - r * 3, y - r * 3, x + r * 3, y + r * 3], fill=(255, 210, 110, 60))
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 230, 160, 255))
    img.save(os.path.join(ROOT, "store/icon-512.png"))
    img.resize((128, 128), Image.LANCZOS).save(os.path.join(ROOT, "icon.png"))
    print("icon 512 + 128")

def feature():
    bg = Image.open(os.path.join(ROOT, "assets/bg_v8/menu_bg.png")).convert("RGB")
    bg = bg.resize((1024, round(1024 * bg.height / bg.width)), Image.LANCZOS)
    img = bg.crop((0, 360, 1024, 860))
    overlay = Image.new("RGBA", (1024, 500), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    for x in range(1024):
        t = x / 1024
        od.line([(x, 0), (x, 500)], fill=(18, 10, 34, int(165 - 55 * t)))
    img = Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")
    d = ImageDraw.Draw(img, "RGBA")
    for cx, rw in ((452, 130), (812, 300)):
        for sc, al in ((1.25, 60), (1.0, 90), (0.72, 110)):
            d.ellipse([cx - rw * sc / 2, 466 - 13 * sc, cx + rw * sc / 2, 466 + 13 * sc],
                      fill=(0, 0, 0, al))
    # rasio chart: boss 2,2x Heri (180 -> 396)
    boss = sprite_v8("boss", 396)
    boss_x, boss_y = 1024 - boss.width - 26, 500 - 396 - 28
    img.paste(boss, (boss_x, boss_y), boss)
    heri = sprite_v8("heri_idle_isekai_0", 252)
    img.paste(heri, (408, 500 - 252 - 30), heri)
    d = ImageDraw.Draw(img, "RGBA")
    d.text((42, 40), "HERI PORTER", font=font(58), fill=(250, 240, 218),
           stroke_width=2, stroke_fill=(40, 22, 8))
    d.text((42, 108), "ANTAR PAKET!", font=font(58), fill=(255, 205, 92),
           stroke_width=2, stroke_fill=(40, 22, 8))
    lines = ["Kurir dunia nyata → porter isekai Lv.0", "Skill tree + draft 1 dari 3 skill",
             "Kabur dari golem raksasa & Raja Iblis!"]
    y = 196
    for ln in lines:
        d.text((44, y), ln, font=font(25, serif=False), fill=(255, 248, 232),
               stroke_width=1, stroke_fill=(20, 12, 6))
        y += 42
    d.rounded_rectangle([5, 5, 1019, 495], 26, outline=(212, 160, 64, 255), width=6)
    d.rounded_rectangle([15, 15, 1009, 485], 20, outline=(255, 220, 150, 160), width=2)
    img.save(os.path.join(ROOT, "store/feature-graphic-1024x500.png"))
    print("feature 1024x500")

if __name__ == "__main__":
    icon(); feature()
