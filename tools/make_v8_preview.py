#!/usr/bin/env python3
"""Audit visual v0.8: contact sheet, tile test, mock preview (bukan aset game)."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
BG = os.path.join(ROOT, "assets/bg_v8")
UI = os.path.join(ROOT, "assets/ui_v8")
SP = os.path.join(ROOT, "assets/sprites_v8")
FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 22)
FONT_S = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 18)

def checker(w, h, s=24, c1=(58, 58, 66), c2=(40, 40, 48)):
    im = Image.new("RGB", (w, h), c1)
    d = ImageDraw.Draw(im)
    for y in range(0, h, s):
        for x in range(0, w, s):
            if (x // s + y // s) % 2:
                d.rectangle([x, y, x + s - 1, y + s - 1], fill=c2)
    return im

def sheet(items, cols, cell_w, cell_h, out):
    rows = (len(items) + cols - 1) // cols
    canvas = Image.new("RGB", (cols * cell_w, rows * cell_h), (24, 24, 30))
    d = ImageDraw.Draw(canvas)
    for i, (label, path) in enumerate(items):
        cx, cy = (i % cols) * cell_w, (i // cols) * cell_h
        im = Image.open(path).convert("RGBA")
        thumb = im.copy()
        thumb.thumbnail((cell_w - 16, cell_h - 44), Image.LANCZOS)
        bg = checker(cell_w - 16, cell_h - 44)
        bg.paste(thumb, ((bg.size[0] - thumb.size[0]) // 2,
                         (bg.size[1] - thumb.size[1]) // 2), thumb)
        canvas.paste(bg, (cx + 8, cy + 8))
        d.text((cx + 10, cy + cell_h - 32),
               f"{label} {im.size[0]}x{im.size[1]}", font=FONT_S,
               fill=(235, 230, 215))
    canvas.quantize(256, method=Image.MEDIANCUT).save(out, optimize=True)
    print(out, canvas.size, os.path.getsize(out) // 1024, "KB")

bg_items = [(n, os.path.join(BG, n + ".png")) for n in [
    "isekai_far", "isekai_path_tile", "isekai_path_texture",
    "isekai_forest_edge_left", "isekai_forest_edge_right", "rune_divider",
    "real_far", "real_road_tile", "real_edge_left", "real_edge_right",
    "boss_arena", "boss_arena_floor", "boss_wall_tile", "menu_bg",
    "isekai_grass_tile", "real_asphalt_texture"]]
sheet(bg_items, 4, 380, 520, os.path.join(BG, "_contact_sheet.png"))

ui_items = [(n, os.path.join(UI, n + ".png")) for n in [
    "hud_panel", "btn_teleport", "btn_perisai", "btn_pengalih",
    "btn_pause", "draft_card_frame"]]
sheet(ui_items, 3, 420, 560, os.path.join(UI, "_contact_sheet.png"))

sp_items = [(n, os.path.join(SP, n + ".png")) for n in [
    "heri_run_0", "heri_dash", "slime_0", "goblin_0", "wolf_0", "bandit_0",
    "mage_0", "guard_0", "golem_0", "boss", "boss_p2", "pigeon"]]
sheet(sp_items, 4, 380, 460, os.path.join(SP, "_contact_sheet.png"))

# tile test: tumpuk 2x tiap tile utama, garis merah = seam
tiles = ["isekai_path_tile", "real_road_tile", "boss_arena_floor"]
tt = Image.new("RGB", (3 * 360, 900), (20, 20, 24))
d = ImageDraw.Draw(tt)
for i, n in enumerate(tiles):
    im = Image.open(os.path.join(BG, n + ".png")).convert("RGB")
    small = im.resize((360, 300), Image.LANCZOS)
    for k in range(3):
        tt.paste(small, (i * 360, k * 300))
    for k in range(1, 3):
        d.line([(i * 360, k * 300), (i * 360 + 360, k * 300)],
               fill=(255, 60, 60), width=2)
    d.text((i * 360 + 8, 8), n, font=FONT_S, fill=(255, 255, 255))
tt.quantize(256, method=Image.MEDIANCUT).save(os.path.join(BG, "_tile_test.png"), optimize=True)
print("tile_test", tt.size)

# mock gameplay isekai: geometri asli + skala chart (Heri tampil ~180px)
mock = Image.new("RGB", (720, 1280))
tile = Image.open(os.path.join(BG, "isekai_path_tile.png")).convert("RGB")
for y in (-120, 480, 1080):
    mock.paste(tile, (0, y))
for name, x in (("isekai_forest_edge_left", 0), ("isekai_forest_edge_right", 560)):
    edge = Image.open(os.path.join(BG, name + ".png")).convert("RGBA")
    for y in (-200, 400, 1000):
        mock.paste(edge, (x, y), edge)

def paste_h(canvas, path, cx, base_y, h):
    im = Image.open(path).convert("RGBA")
    w = round(im.size[0] * h / im.size[1])
    im = im.resize((w, h), Image.LANCZOS)
    canvas.paste(im, (round(cx - w / 2), round(base_y - h)), im)

HERI_H = 180
paste_h(mock, os.path.join(SP, "golem_0.png"), 180, 560, int(HERI_H * 2.6))
paste_h(mock, os.path.join(SP, "mage_0.png"), 540, 640, int(HERI_H * 0.95))
paste_h(mock, os.path.join(SP, "guard_0.png"), 360, 830, int(HERI_H * 1.15))
paste_h(mock, os.path.join(SP, "slime_0.png"), 180, 950, int(HERI_H * 0.45))
paste_h(mock, os.path.join(SP, "heri_run_0.png"), 360, 1130, HERI_H)
hud = Image.open(os.path.join(UI, "hud_panel.png")).convert("RGBA")
mock.paste(hud, (0, 0), hud)
for i, n in enumerate(["btn_teleport", "btn_perisai", "btn_pengalih"]):
    b = Image.open(os.path.join(UI, n + ".png")).convert("RGBA")
    b = b.resize((118, round(118 * b.size[1] / b.size[0])), Image.LANCZOS)
    mock.paste(b, (592, 700 + i * 150), b)
mock.quantize(256, method=Image.MEDIANCUT).save(os.path.join(BG, "_mock_preview.png"), optimize=True)
print("mock", mock.size, os.path.getsize(os.path.join(BG, "_mock_preview.png")) // 1024, "KB")
