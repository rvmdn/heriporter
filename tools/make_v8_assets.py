#!/usr/bin/env python3
"""v0.8 premium style pass: olah sheet mentah image_gen -> aset game.

Input : assets/bg_v8/_raw/*.webp (isekai/real/boss), assets/ui_v8/_raw/*.webp
Output: assets/bg_v8/, assets/ui_v8/, assets/sprites_v8/ (tint lokal)
Geometri mengikuti game: portrait 720x1280, jalan x84..636, pembatas 270/450.
Tile seamless vertikal via crossfade cosinus antara gambar dan geseran
setengah tinggi (kontinu di seam, ghosting minimal pada tekstur tanah/daun).
"""
import os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
from scipy import ndimage

ROOT = os.path.join(os.path.dirname(__file__), "..")
BG = os.path.join(ROOT, "assets/bg_v8")
UI = os.path.join(ROOT, "assets/ui_v8")
SP = os.path.join(ROOT, "assets/sprites_v8")
for d in (BG, UI, SP):
    os.makedirs(d, exist_ok=True)

RAW_ISEKAI = os.path.join(BG, "_raw/media-generation-create-an-empty-premium-painte-0-4abbbaa5-c6d4-4ff8-912b-96a6becd16ff.webp")
RAW_REAL = os.path.join(BG, "_raw/media-generation-create-an-empty-premium-painte-0-d075aa67-6d4c-4cb5-9ce0-fd4caccb26f4.webp")
RAW_BOSS = os.path.join(BG, "_raw/media-generation-create-an-empty-premium-painte-0-20b4065a-572a-4f27-9324-61a8cd493dfd.webp")
RAW_UI = os.path.join(UI, "_raw/media-generation-create-a-premium-fantasy-mobil-0-0a4e4c8b-0f5f-42f1-b1da-baeedfc8a8ff.webp")

report = []

def save(im, path, quantize=False, colors=256):
    if quantize and im.mode in ("RGB", "RGBA"):
        method = Image.FASTOCTREE if im.mode == "RGBA" else Image.MEDIANCUT
        q = im.quantize(colors=colors, method=method,
                        dither=Image.FLOYDSTEINBERG)
        q.save(path, optimize=True)
    else:
        im.save(path, optimize=True)
    kb = os.path.getsize(path) // 1024
    report.append((os.path.relpath(path, ROOT), im.size, kb))
    print(f"{os.path.relpath(path, ROOT)} {im.size} {kb}KB")

def seamless_v(im, k=1.6):
    """Jadikan seamless vertikal: blend cosinus dgn salinan geser h/2."""
    a = np.asarray(im).astype(np.float32)
    h = a.shape[0]
    y = np.arange(h)
    w = 0.5 + 0.5 * np.tanh(k * np.cos(2 * np.pi * y / h)) / np.tanh(k)
    rolled = np.roll(a, h // 2, axis=0)
    w = w.reshape(h, 1, 1)
    out = a * (1 - w) + rolled * w
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), im.mode)

def seamless_h(im, k=1.6):
    return seamless_v(im.transpose(Image.ROTATE_90), k).transpose(Image.ROTATE_270)

def flatten_light(im, strength=0.45):
    """Redam gradasi terang perspektif agar tile tidak berdenyut saat scroll."""
    rgb = im.convert("RGB")
    lum = rgb.convert("L").filter(ImageFilter.GaussianBlur(60))
    la = np.asarray(lum).astype(np.float32)
    target = la.mean()
    factor = (target / np.maximum(la, 1)) ** strength
    a = np.asarray(rgb).astype(np.float32) * factor[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))

def grade(im, sat=1.06, bright=1.02, warm=0.04):
    im = ImageEnhance.Color(im.convert("RGB")).enhance(sat)
    im = ImageEnhance.Brightness(im).enhance(bright)
    a = np.asarray(im).astype(np.float32)
    a[..., 0] *= 1 + warm
    a[..., 2] *= 1 - warm
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))

def alpha_fade_bottom(im, fade=70):
    im = im.convert("RGBA")
    a = np.asarray(im).copy()
    h = a.shape[0]
    ramp = np.ones(h, np.float32)
    ramp[h - fade:] = np.linspace(1, 0, fade)
    a[..., 3] = (a[..., 3] * ramp[:, None]).astype(np.uint8)
    return Image.fromarray(a)

def alpha_fade_inner(im, side, fade=70):
    """Fade alpha di tepi dalam (menghadap jalan). side='left' strip kiri."""
    im = im.convert("RGBA")
    a = np.asarray(im).copy()
    w = a.shape[1]
    ramp = np.ones(w, np.float32)
    if side == "left":
        ramp[w - fade:] = np.linspace(1, 0, fade)
    else:
        ramp[:fade] = np.linspace(0, 1, fade)
    a[..., 3] = (a[..., 3] * ramp[None, :]).astype(np.uint8)
    return Image.fromarray(a)

def draw_rune_dividers(im, xs=(270, 450), period=120, color=(255, 205, 110),
                       core=(255, 246, 214)):
    """Pembatas lajur rune bercahaya persis konsep: garis tipis + lingkaran rune."""
    overlay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    h = im.size[1]
    for x in xs:
        d.line([(x, 0), (x, h)], fill=color + (70,), width=3)
        y = period // 2
        while y < h + period:
            for r, alpha in ((30, 36), (22, 70)):
                d.ellipse([x - r, y - r * 0.62, x + r, y + r * 0.62],
                          fill=color + (alpha,))
            d.ellipse([x - 17, y - 10.5, x + 17, y + 10.5],
                      outline=color + (235,), width=3)
            d.ellipse([x - 11, y - 6.8, x + 11, y + 6.8],
                      outline=color + (150,), width=2)
            d.ellipse([x - 6, y - 3.7, x + 6, y + 3.7], fill=core + (255,))
            for ang in range(0, 360, 45):
                px = x + 14 * math.cos(math.radians(ang))
                py = y + 8.7 * math.sin(math.radians(ang))
                d.ellipse([px - 1.6, py - 1.6, px + 1.6, py + 1.6],
                          fill=color + (220,))
            y += period
    overlay = overlay.filter(ImageFilter.GaussianBlur(0.6))
    base = im.convert("RGBA")
    base.alpha_composite(overlay)
    return base

def scatter_dapple(im, seed=7, n=90, warm=True):
    """Bintik cahaya/daun deterministik untuk memecah pola tile."""
    rng = random.Random(seed)
    overlay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    w, h = im.size
    for _ in range(n):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        r = rng.uniform(2, 7)
        if warm and rng.random() < 0.6:
            c = (255, 214, 130, rng.randint(28, 80))
        else:
            c = (30, 40, 30, rng.randint(20, 55))
        d.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.6], fill=c)
    overlay = overlay.filter(ImageFilter.GaussianBlur(2))
    base = im.convert("RGBA")
    base.alpha_composite(overlay)
    return base

def mirror_tile(seg, w=552):
    out = Image.new("RGB", (w, seg.size[1]))
    x, flip = 0, False
    while x < w:
        out.paste(seg.transpose(Image.FLIP_LEFT_RIGHT) if flip else seg, (x, 0))
        x += seg.size[0]
        flip = not flip
    return out

# ---------------------------------------------------------------- isekai
isekai = Image.open(RAW_ISEKAI).convert("RGB")  # 720x1280
real = Image.open(RAW_REAL).convert("RGB")
boss_raw = Image.open(RAW_BOSS).convert("RGB")

# (a) far layer kota kerajaan berkabut, drop-in 720x377, fade bawah
far = isekai.crop((0, 0, 720, 470)).resize((720, 377), Image.LANCZOS)
save(alpha_fade_bottom(grade(far, 1.05, 1.03), 80),
     os.path.join(BG, "isekai_far.png"), quantize=True)

# (b) tekstur jalan polos: ambil lajur tengah (tanpa garis rune bawaan),
#     mirror-tile horizontal ke 552, seamless vertikal, flatten cahaya
lane = isekai.crop((288, 660, 432, 1260))            # 144x600 tanah polos, jauh dari glow rune
lane = flatten_light(lane, 0.5)
mir = mirror_tile(lane)
mir = Image.blend(mir, Image.new("RGB", mir.size, (122, 86, 50)), 0.16)
path_tex = seamless_v(grade(mir, 0.94, 0.95))
path_tex = scatter_dapple(path_tex, seed=11, n=110).convert("RGB")
save(path_tex, os.path.join(BG, "isekai_path_texture.png"), quantize=True)

# strip tepi hutan untuk tile: kiri/kanan 84px
def forest_strip(box, w=84):
    s = isekai.crop(box).resize((w, 600), Image.LANCZOS)
    s = seamless_v(grade(flatten_light(s, 0.35), 1.08, 1.0))
    return scatter_dapple(s, seed=box[0], n=40).convert("RGB")

strip_l = forest_strip((0, 560, 150, 1160))
strip_r = forest_strip((570, 560, 720, 1160))

tile = Image.new("RGB", (720, 600))
tile.paste(strip_l, (0, 0))
tile.paste(path_tex, (84, 0))
tile.paste(strip_r, (636, 0))
# bayangan tepi jalan
sh = Image.new("RGBA", (720, 600), (0, 0, 0, 0))
sd = ImageDraw.Draw(sh)
for i in range(26):
    a = int(90 * (1 - i / 26))
    sd.line([(84 + i, 0), (84 + i, 600)], fill=(20, 30, 18, a))
    sd.line([(636 - i, 0), (636 - i, 600)], fill=(20, 30, 18, a))
tile = tile.convert("RGBA"); tile.alpha_composite(sh)
tile = draw_rune_dividers(tile)
save(tile.convert("RGB"), os.path.join(BG, "isekai_path_tile.png"), quantize=True)

# (c) tepi hutan transparan 160x600 (overlay di atas tepi jalan, fade dalam)
for name, box, side in (("isekai_forest_edge_left", (0, 520, 190, 1120), "left"),
                        ("isekai_forest_edge_right", (530, 520, 720, 1120), "right")):
    e = isekai.crop(box).resize((160, 600), Image.LANCZOS)
    e = seamless_v(grade(flatten_light(e, 0.3), 1.08, 1.0))
    e = scatter_dapple(e, seed=box[0] + 3, n=50)
    e = alpha_fade_inner(e, side, fade=75)
    save(e, os.path.join(BG, name + ".png"), quantize=True)

# rune divider lepas 72x120 transparan, tile vertikal periode 120
rune = Image.new("RGBA", (72, 120), (0, 0, 0, 0))
rune = draw_rune_dividers(rune, xs=(36,), period=120)
save(rune, os.path.join(BG, "rune_divider.png"))

# tekstur rumput/hutan lantai lepas 256 seamless dua sumbu
grass = isekai.crop((10, 760, 266, 1016)).resize((256, 256), Image.LANCZOS)
grass = seamless_h(seamless_v(grade(flatten_light(grass, 0.4), 1.06, 1.0)))
save(grass, os.path.join(BG, "isekai_grass_tile.png"), quantize=True)

# ---------------------------------------------------------------- dunia nyata
far_r = real.crop((0, 0, 720, 470)).resize((720, 377), Image.LANCZOS)
save(alpha_fade_bottom(grade(far_r, 1.05, 1.03), 80),
     os.path.join(BG, "real_far.png"), quantize=True)

# aspal polos dari lajur kiri jalan (hindari marka tengah bawaan)
asp = real.crop((165, 720, 325, 1280)).resize((184, 600), Image.LANCZOS)
asp = flatten_light(asp, 0.65)
asp_full = mirror_tile(asp)
asp_full = Image.blend(asp_full, Image.new("RGB", asp_full.size, (50, 52, 64)), 0.32)
asp_tex = seamless_v(grade(asp_full, 0.78, 0.94))
asp_tex = scatter_dapple(asp_tex, seed=23, n=70).convert("RGB")
save(asp_tex, os.path.join(BG, "real_asphalt_texture.png"), quantize=True)

def real_strip(box, w=84):
    s = real.crop(box).resize((w, 600), Image.LANCZOS)
    s = seamless_v(grade(flatten_light(s, 0.35), 1.06, 1.0))
    return s

rtile = Image.new("RGB", (720, 600))
rtile.paste(real_strip((0, 560, 150, 1160)), (0, 0))
rtile.paste(asp_tex, (84, 0))
rtile.paste(real_strip((570, 560, 720, 1160)), (636, 0))
rd = ImageDraw.Draw(rtile)
# garis tepi + marka putus-putus pembatas lajur periode 120
for x in (92, 628):
    rd.line([(x, 0), (x, 600)], fill=(245, 220, 170), width=5)
for x in (270, 450):
    for y in range(0, 600, 120):
        rd.rounded_rectangle([x - 5, y + 18, x + 5, y + 78], 5,
                             fill=(250, 240, 210))
# glow hangat marka
glow = Image.new("RGBA", (720, 600), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
for x in (270, 450):
    for y in range(0, 600, 120):
        gd.rounded_rectangle([x - 11, y + 12, x + 11, y + 84], 10,
                             fill=(255, 205, 110, 60))
rtile = rtile.convert("RGBA")
rtile.alpha_composite(glow.filter(ImageFilter.GaussianBlur(6)))
save(rtile.convert("RGB"), os.path.join(BG, "real_road_tile.png"), quantize=True)

for name, box, side in (("real_edge_left", (0, 520, 190, 1120), "left"),
                        ("real_edge_right", (530, 520, 720, 1120), "right")):
    e = real.crop(box).resize((160, 600), Image.LANCZOS)
    e = seamless_v(grade(flatten_light(e, 0.3), 1.06, 1.0)).convert("RGBA")
    e = alpha_fade_inner(e, side, fade=75)
    save(e, os.path.join(BG, name + ".png"), quantize=True)

# ---------------------------------------------------------------- boss
# HUD konsep terbakar di y<~165: potong, stretch vertikal ringan ke 1280
boss = boss_raw.crop((0, 172, 720, 1280)).resize((720, 1280), Image.LANCZOS)
save(grade(boss, 1.05, 1.01), os.path.join(BG, "boss_arena.png"), quantize=True, colors=160)

floor = boss_raw.crop((288, 760, 432, 1280)).resize((184, 600), Image.LANCZOS)
floor = flatten_light(floor, 0.4)
floor = mirror_tile(floor)
floor = Image.blend(floor, Image.new("RGB", floor.size, (38, 24, 58)), 0.16)
floor_tex = seamless_v(grade(floor, 1.02, 0.98))
btile = Image.new("RGB", (720, 600))
side_b = boss_raw.crop((0, 760, 130, 1280)).resize((84, 600), Image.LANCZOS)
side_b = seamless_v(grade(flatten_light(side_b, 0.3), 1.05, 1.0))
btile.paste(side_b, (0, 0))
btile.paste(floor_tex, (84, 0))
btile.paste(side_b.transpose(Image.FLIP_LEFT_RIGHT), (636, 0))
btile = draw_rune_dividers(btile, color=(205, 140, 255), core=(246, 230, 255))
save(btile.convert("RGB"), os.path.join(BG, "boss_arena_floor.png"), quantize=True)

wall = boss_raw.crop((8, 380, 200, 572)).resize((384, 384), Image.LANCZOS)
wall = seamless_h(seamless_v(grade(flatten_light(wall, 0.4), 1.03, 0.92)))
save(wall, os.path.join(BG, "boss_wall_tile.png"), quantize=True)

# ---------------------------------------------------------------- menu
menu = grade(isekai, 1.07, 1.0).convert("RGBA")
# gradasi gelap atas (judul) & bawah (UI), vignette
ov = np.zeros((1280, 720, 4), np.uint8)
yy = np.arange(1280)
top = np.clip(1 - yy / 330, 0, 1) ** 1.4 * 120
bot = np.clip((yy - 860) / 420, 0, 1) ** 1.3 * 150
ov[..., 3] = np.maximum(top, bot)[:, None].astype(np.uint8)
ov[..., :3] = (16, 14, 34)
menu.alpha_composite(Image.fromarray(ov))
# kunang-kunang
rng = random.Random(42)
ff = Image.new("RGBA", (720, 1280), (0, 0, 0, 0))
fd = ImageDraw.Draw(ff)
for _ in range(70):
    x, y = rng.uniform(10, 710), rng.uniform(120, 1240)
    r = rng.uniform(1.2, 3.2)
    fd.ellipse([x - r * 3, y - r * 3, x + r * 3, y + r * 3],
               fill=(255, 220, 140, 36))
    fd.ellipse([x - r, y - r, x + r, y + r], fill=(255, 236, 180, 230))
menu.alpha_composite(ff.filter(ImageFilter.GaussianBlur(0.8)))
save(menu.convert("RGB"), os.path.join(BG, "menu_bg.png"), quantize=True, colors=208)

# ---------------------------------------------------------------- UI kit
ui = Image.open(RAW_UI).convert("RGB")
a = np.asarray(ui).astype(np.int16)
green = (a[..., 1] > 170) & (a[..., 1] - a[..., 0] > 110) & (a[..., 1] - a[..., 2] > 110)
lab, n = ndimage.label(green)
sizes = ndimage.sum(green, lab, range(1, n + 1))
border_ids = set(np.unique(np.concatenate(
    [lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
key = np.zeros(green.shape, bool)
for i, sz in enumerate(sizes, start=1):
    # latar luar + lubang tengah kartu (komponen hijau besar terkurung);
    # hijau perisai di dalam tombol komponennya jauh lebih kecil -> aman
    if i in border_ids or sz > 60000:
        key |= lab == i
alpha = np.where(key, 0, 255).astype(np.uint8)
# erosi 1px + despill tepi
alpha = ndimage.binary_erosion(alpha > 0).astype(np.uint8) * 255
rgb = np.asarray(ui).copy()
edge = ndimage.binary_dilation(alpha == 0, iterations=3) & (alpha > 0)
g = rgb[..., 1].astype(np.int16)
cap = np.maximum(rgb[..., 0], rgb[..., 2]).astype(np.int16) + 16
rgb[..., 1] = np.where(edge, np.minimum(g, cap), g).astype(np.uint8)
ui_rgba = Image.fromarray(np.dstack([rgb, alpha]).astype(np.uint8))

def crop_alpha(im, box, pad=6):
    c = im.crop(box)
    bbox = c.getchannel("A").getbbox()
    bbox = (max(0, bbox[0] - pad), max(0, bbox[1] - pad),
            min(c.size[0], bbox[2] + pad), min(c.size[1], bbox[3] + pad))
    return c.crop(bbox)

W, H = ui_rgba.size
hud = crop_alpha(ui_rgba, (0, 0, W, 380))
hud = hud.resize((720, round(720 * hud.size[1] / hud.size[0])), Image.LANCZOS)
save(hud, os.path.join(UI, "hud_panel.png"), quantize=True)

btns = [("btn_teleport", 0), ("btn_perisai", 1), ("btn_pengalih", 2)]
for name, i in btns:
    box = (int(W * i / 3), 380, int(W * (i + 1) / 3), 820)
    b = crop_alpha(ui_rgba, box)
    b = b.resize((256, round(256 * b.size[1] / b.size[0])), Image.LANCZOS)
    save(b, os.path.join(UI, name + ".png"), quantize=True)

card = crop_alpha(ui_rgba, (0, 820, W, H))
card = card.resize((360, round(360 * card.size[1] / card.size[0])), Image.LANCZOS)
save(card, os.path.join(UI, "draft_card_frame.png"), quantize=True)

# tombol pause turunan tombol pengalih: interior digelapkan + bar emas
pause = crop_alpha(ui_rgba, (int(W * 2 / 3), 380, W, 820))
pause = pause.resize((256, 256), Image.LANCZOS)
pd = ImageDraw.Draw(pause)
pd.ellipse([34, 34, 222, 222], fill=(46, 30, 20, 255))
for r in range(92, 20, -8):
    t = (92 - r) / 72
    pd.ellipse([128 - r, 128 - r, 128 + r, 128 + r],
               fill=(int(46 + 34 * t), int(30 + 20 * t), int(20 + 10 * t), 255))
pd.ellipse([34, 34, 222, 222], outline=(190, 140, 70, 255), width=4)
for x in (102, 138):
    pd.rounded_rectangle([x, 82, x + 18, 174], 8, fill=(250, 226, 170, 255))
save(pause, os.path.join(UI, "btn_pause.png"), quantize=True)

# ---------------------------------------------------------------- sprite tint
def tint_sprite(im):
    rgba = im.convert("RGBA")
    a = np.asarray(rgba).astype(np.float32)
    rgb, alpha = a[..., :3], a[..., 3]
    # grade hangat golden hour, saturasi naik tipis
    lum = rgb.mean(axis=2, keepdims=True)
    rgb = lum + (rgb - lum) * 1.09
    rgb[..., 0] *= 1.07
    rgb[..., 1] *= 1.01
    rgb[..., 2] *= 0.90
    rgb *= 1.03
    # rim light tepi atas-kiri (arah cahaya konsep): alpha digeser ke
    # kanan-bawah, selisihnya = tepi yang menghadap cahaya
    shifted = np.roll(np.roll(alpha, 3, axis=0), 3, axis=1)
    shifted[:3, :] = 0; shifted[:, :3] = 0
    rim = np.clip(alpha - shifted, 0, 255) / 255.0
    rim = ndimage.gaussian_filter(rim, 1.2)
    solid = (alpha > 200).astype(np.float32)
    rim *= solid
    rgb += rim[..., None] * np.array([120, 82, 26], np.float32)
    out = np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8)
    return Image.fromarray(out)

SPRITES = [
    ("sprites_v5", ["heri_run_0", "heri_run_1", "heri_run_2", "heri_run_3",
                    "heri_dash", "heri_front", "heri_hit", "heri_motor",
                    "slime_0", "slime_1", "goblin_0", "goblin_1",
                    "boss", "boss_p2", "boss_hit", "pigeon", "pigeon_fly"]),
    ("sprites_v7", ["wolf_0", "wolf_1", "bandit_0", "bandit_1", "mage_0",
                    "mage_1", "guard_0", "guard_1", "golem_0", "golem_1",
                    "knife"]),
]
for src_dir, names in SPRITES:
    for name in names:
        p = os.path.join(ROOT, "assets", src_dir, name + ".png")
        if os.path.exists(p):
            save(tint_sprite(Image.open(p)), os.path.join(SP, name + ".png"))

print("TOTAL", sum(kb for _, _, kb in report), "KB,", len(report), "file")
