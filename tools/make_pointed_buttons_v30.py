#!/usr/bin/env python3
"""v0.13.30: tombol kosong runcing aset Guren (image-3545cdff.png)
untuk Rotasi/Meja/Profil Serikat: baris kosong ungu/cokelat/
hijau + baris state Normal/Hover/Pressed/Disabled ungu,
dipotong transparan, tinggi 60 untuk 9-slice cap 42px."""
from PIL import Image

SRC = "/home/hatch/workspace/user/media_library/image/image-3545cdff.png"
CROPS = {
    "btn_point_ungu": (141, 212, 772, 322),
    "btn_point_cokelat": (806, 213, 1390, 322),
    "btn_point_hijau": (1424, 213, 2033, 322),
    "btn_point_normal": (85, 543, 577, 627),
    "btn_point_hover": (598, 542, 1086, 627),
    "btn_point_pressed": (1100, 542, 1584, 626),
    "btn_point_disabled": (1601, 543, 2088, 626),
}
im = Image.open(SRC).convert("RGBA")
for name, box in CROPS.items():
    crop = im.crop(box)
    w = round(crop.size[0] * 60 / crop.size[1])
    crop = crop.resize((w, 60), Image.LANCZOS)
    crop.save(f"assets/ui_buttons_v30/{name}.png")
    print(name, crop.size)
