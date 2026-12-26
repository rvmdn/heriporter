#!/usr/bin/env python3
"""Potong sprite v8 menjadi part skeleton 2D transparan (assets/parts_v8/).

Tiap part = poligon mask dengan overlap di sendi (agar rotasi kecil
tidak bolong), di-crop ke bbox, dikuantisasi palet 256 (alpha utuh).
Metadata pivot/origin/center/bottom ditulis ke parts.json untuk kode.
Sumber: assets/sprites_v8/*.png (tint golden+rim, siluet identik v5/v7).
"""
import json, os
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets/parts_v8")

def R(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

# rig: (sumber, center, bottom, {part: (poligon, pivot, z)})
RIGS = {
 "slime": ("slime_0", (256, 200), 392, {
  "body": (R(0,0,512,400), (256,392), 1),
  "core": (R(185,235,330,375), (256,305), 2),
  "face": (R(150,140,365,275), (256,210), 3),
 }),
 "goblin": ("goblin_0", (160, 200), 392, {
  "leg_l": (R(85,285,175,400), (140,300), 1),
  "leg_r": (R(185,250,285,365), (215,270), 1),
  "torso": (R(105,150,245,320), (175,295), 3),
  "arm_weapon": ([(150,150),(210,20),(305,15),(320,110),(235,175),(175,190)], (160,165), 4),
  "arm_r": (R(215,190,320,300), (232,205), 2),
  "head": (R(95,65,255,205), (175,185), 5),
 }),
 "wolf": ("wolf_0", (187, 185), 367, {
  "tail": ([(150,60),(45,55),(5,140),(60,185),(155,160)], (148,115), 1),
  "body": (R(110,35,375,300), (230,190), 2),
  "leg_front": (R(190,240,300,370), (245,260), 3),
  "leg_side": (R(285,235,375,370), (325,255), 3),
  "head": (R(205,35,375,255), (255,150), 4),
 }),
 "bandit": ("bandit_0", (127, 190), 378, {
  "scarf_tail": ([(185,105),(255,125),(245,175),(190,160)], (192,130), 1),
  "leg_l": (R(70,245,150,380), (112,260), 2),
  "leg_r": (R(140,245,225,380), (178,260), 2),
  "torso": (R(65,130,225,285), (145,265), 3),
  "arm_knife": ([(95,150),(55,230),(8,315),(45,330),(105,255),(120,185)], (102,170), 4),
  "arm_r": (R(185,145,255,300), (205,165), 4),
  "head": (R(55,0,225,175), (140,150), 5),
 }),
 "wizard": ("mage_0", (141, 171), 341, {
  "robe": (R(70,150,283,342), (175,300), 2),
  "staff": ([(55,55),(15,90),(35,300),(75,305),(70,150),(95,95)], (58,235), 3),
  "arm_r": (R(195,170,283,285), (215,190), 3),
  "head": (R(85,0,245,215), (165,185), 4),
  "crystal": (R(18,105,95,185), (55,145), 5),
 }),
 "guard": ("guard_0", (123, 200), 399, {
  "cape": ([(120,190),(45,240),(8,355),(95,345),(135,270)], (118,215), 1),
  "leg_l": (R(95,300,165,400), (130,315), 2),
  "leg_r": (R(155,300,230,400), (190,315), 2),
  "torso": (R(95,175,247,345), (170,320), 3),
  "spear": ([(205,0),(235,20),(150,400),(118,392),(185,80)], (168,285), 4),
  "arm_r": (R(180,210,247,330), (205,230), 4),
  "head": (R(110,105,225,230), (168,210), 5),
 }),
 "golem": ("golem_0", (201, 174), 346, {
  "leg_l": (R(95,225,205,348), (150,245), 1),
  "leg_r": (R(215,225,330,348), (270,245), 1),
  "torso": (R(95,35,330,285), (212,255), 2),
  "arm_l": ([(130,60),(35,95),(8,265),(75,300),(135,220),(150,120)], (128,105), 3),
  "arm_r": ([(285,60),(375,95),(400,265),(335,300),(280,220),(270,120)], (292,105), 3),
  "head": (R(155,55,285,205), (220,180), 4),
  "core": (R(185,165,260,245), (222,205), 5),
 }),
 "demon_king": ("boss", (379, 392), 776, {
  "cloak_l": ([(300,220),(90,330),(30,700),(190,650),(290,450)], (295,300), 1),
  "cloak_r": ([(470,220),(670,330),(740,700),(575,650),(480,450)], (475,300), 1),
  "leg_l": (R(250,560,390,784), (320,600), 2),
  "leg_r": (R(390,560,540,784), (465,600), 2),
  "torso": (R(210,180,570,640), (390,580), 3),
  "arm_l": ([(275,230),(120,320),(95,560),(190,590),(285,430)], (268,285), 4),
  "arm_r": ([(500,230),(655,320),(680,560),(585,590),(490,430)], (508,285), 4),
  "head": (R(255,0,535,300), (395,255), 5),
  "core": (R(300,300,480,480), (390,390), 6),
 }),
}

def main():
    os.makedirs(OUT, exist_ok=True)
    meta = {}
    total = 0
    for rig, (src, center, bottom, parts) in RIGS.items():
        im = Image.open(os.path.join(ROOT, "assets/sprites_v8", src + ".png")).convert("RGBA")
        meta[rig] = {"center": list(center), "bottom": bottom, "parts": {}}
        for name, (poly, pivot, z) in parts.items():
            mask = Image.new("L", im.size, 0)
            ImageDraw.Draw(mask).polygon(poly, fill=255)
            mask = mask.filter(ImageFilter.GaussianBlur(1.2))
            part = im.copy()
            a = part.getchannel("A")
            part.putalpha(Image.composite(a, Image.new("L", im.size, 0), mask))
            bb = part.getchannel("A").getbbox()
            cropped = part.crop(bb)
            q = cropped.quantize(colors=256, method=Image.FASTOCTREE)
            path = os.path.join(OUT, f"{rig}_{name}.png")
            q.save(path, optimize=True)
            total += os.path.getsize(path)
            meta[rig]["parts"][name] = {"origin": [bb[0], bb[1]],
                                        "pivot": list(pivot), "z": z}
    with open(os.path.join(OUT, "parts.json"), "w") as f:
        json.dump(meta, f, indent=1)
    n = sum(len(v["parts"]) for v in meta.values())
    print(f"parts {n} rigs {len(meta)} total {total//1024} KB")

if __name__ == "__main__":
    main()
