#!/usr/bin/env python3
"""Varian kecil tombol 9-slice v0.13.31: cap ornamen separuh agar
tombol sempit (<240px) tidak didominasi ornamen dan teks muat."""
from PIL import Image
import os
src = "assets/ui_buttons_v30"
for name in ["btn_ungu", "btn_hijau", "btn_cokelat"]:
    im = Image.open(f"{src}/{name}.png")
    im.resize((209, 30), Image.LANCZOS).save(f"{src}/{name}_s.png")
    print(name + "_s", (209, 30))
for name in ["btn_point_ungu", "btn_point_cokelat", "btn_point_hijau",
             "btn_point_normal", "btn_point_hover", "btn_point_pressed",
             "btn_point_disabled"]:
    im = Image.open(f"{src}/{name}.png")
    im.resize((172, 30), Image.LANCZOS).save(f"{src}/{name}_s.png")
    print(name + "_s", (172, 30))
