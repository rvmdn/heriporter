#!/usr/bin/env python3
"""v0.6 background/prop assets: chroma-key cut props from generated sheets,
build seamless full-width road/path/arena tiles, contact sheet + tile test + mock.
Raw sheets live in assets/bg_v6/_raw/ (magenta key, boss green key)."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
RAW = os.path.join(ROOT, "assets/bg_v6/_raw")
OUT = os.path.join(ROOT, "assets/bg_v6")
os.makedirs(OUT, exist_ok=True)

REAL = "media-generation-create-a-2d-mobile-game-prop-s-0-dbb67954-1e2e-46cf-9567-4ab0cf07102f.webp"
ISEKAI = "media-generation-create-a-2d-mobile-game-prop-s-0-ac6be399-1611-456a-b9f7-efdde4d2f5b0.webp"
BOSS = "media-generation-create-a-2d-mobile-game-prop-s-0-4f2a231e-b815-421c-b4ae-f11506ba55c4.webp"
MENU = "media-generation-create-a-full-screen-portrait-0-3aebffa2-d899-49e2-898a-8c744bd4c188.webp"


def chroma(img, key):
    """Return RGBA with key color removed, despilled, 1px-eroded alpha."""
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    if key == "magenta":
        d = np.minimum(r, b) - g
        alpha = np.clip((95.0 - d) / 70.0, 0, 1)  # opaque d<25, clear d>95
        spill = np.maximum(0.0, d - 8.0)
        r = r - spill * 0.85
        b = b - spill * 0.85
    else:  # green; keep pale-cyan crystals opaque (their d is modest)
        d = g - np.maximum(r, b)
        alpha = np.clip((120.0 - d) / 75.0, 0, 1)  # opaque d<45, clear d>120
        spill = np.maximum(0.0, d - 10.0)
        g = g - spill * 0.85
    rgba = np.dstack([np.clip(r, 0, 255), np.clip(g, 0, 255),
                      np.clip(b, 0, 255), alpha * 255]).astype(np.uint8)
    im = Image.fromarray(rgba, "RGBA")
    al = im.getchannel("A").filter(ImageFilter.MinFilter(3))
    al = al.filter(ImageFilter.GaussianBlur(0.6))
    im.putalpha(al)
    return im


def cell(sheet, cols, rows, idx):
    w, h = sheet.size
    cw, ch = w // cols, h // rows
    x, y = (idx % cols) * cw, (idx // cols) * ch
    return sheet.crop((x, y, x + cw, y + ch))


def trim(im, pad=8):
    bbox = im.getchannel("A").point(lambda v: 255 if v > 12 else 0).getbbox()
    if not bbox:
        return im
    x0 = max(0, bbox[0] - pad); y0 = max(0, bbox[1] - pad)
    x1 = min(im.width, bbox[2] + pad); y1 = min(im.height, bbox[3] + pad)
    return im.crop((x0, y0, x1, y1))


def resize_long(im, long_side):
    s = long_side / max(im.size)
    if abs(s - 1) < 0.01:
        return im
    return im.resize((max(1, round(im.width * s)),
                      max(1, round(im.height * s))), Image.LANCZOS)


def save_prop(sheet, cols, rows, idx, key, name, long_side, sat=0.94):
    im = trim(chroma(cell(sheet, cols, rows, idx), key))
    im = resize_long(im, long_side)
    rgb = ImageEnhance.Color(im.convert("RGB")).enhance(sat)
    rgb = ImageEnhance.Brightness(rgb).enhance(0.99)
    out = rgb.convert("RGBA")
    out.putalpha(im.getchannel("A"))
    out.save(os.path.join(OUT, name))
    print(name, out.size)
    return out


def swatch(sheet, cols, rows, idx, key, inset=0.10):
    """Interior crop of a texture cell (drops chroma margin + edge vignette)."""
    c = cell(sheet, cols, rows, idx).convert("RGB")
    m = int(min(c.size) * inset)
    return c.crop((m, m, c.width - m, c.height - m))


def seamless(img, band=0.20):
    """Offset-wrap heal: roll half, blend centre seams toward mirrored copy.
    Result tiles seamlessly on both axes; only centre bands are blended."""
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    h, w = a.shape[:2]
    rolled = np.roll(a, (h // 2, w // 2), axis=(0, 1))
    flipped = rolled[::-1, ::-1]
    yy = np.abs(np.arange(h) - h / 2) / (band * h)
    xx = np.abs(np.arange(w) - w / 2) / (band * w)
    ay = np.exp(-yy ** 2)[:, None]
    ax = np.exp(-xx ** 2)[None, :]
    m = np.maximum(ay, ax)[..., None]
    out = rolled * (1 - m) + flipped * m
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8))


def tex_fill(tex, w, h, darken=1.0, sat=0.92):
    t = seamless(tex).resize((w, h), Image.LANCZOS)
    t = ImageEnhance.Color(t).enhance(sat)
    if darken != 1.0:
        t = ImageEnhance.Brightness(t).enhance(darken)
    return t


def heal_center_seam(tile, cx=360, band=56):
    """Samarkan seam vertikal tengah tile lantai (bekas blend mirror
    seamless()): crossfade pita sekitar cx ke versi blur horizontal +
    guratan retak/batu melintasi seam agar garis lurusnya putus.
    Dipanggil sebelum dashes digambar."""
    blurred = tile.resize((tile.width // 6, tile.height),
                          Image.BILINEAR).resize(tile.size, Image.BILINEAR)
    mask = Image.new("L", tile.size, 0)
    md = ImageDraw.Draw(mask)
    for x in range(cx - band, cx + band):
        t = 1.0 - abs(x - cx) / band
        md.line([(x, 0), (x, tile.height)], fill=int(215 * t * t))
    tile.paste(blurred, (0, 0), mask)
    d = ImageDraw.Draw(tile, "RGBA")
    # retak pendek samar + pecahan batu melintasi seam (deterministik,
    # alpha rendah agar menyatu dengan tekstur batu, bukan garis grafik)
    for i in range(12):
        y = 24 + (i * 97) % 552
        x0 = cx - 38 + (i * 41) % 34
        pts = [(x0, y)]
        for k in range(1, 4):
            pts.append((x0 + k * 17, y + ((i * 29 + k * 23) % 19) - 9))
        d.line(pts, fill=(34, 20, 52, 80), width=2, joint="curve")
    for i in range(10):
        x = cx - 40 + (i * 53) % 80
        y = 30 + (i * 97) % 540
        r = 7 + (i * 13) % 12
        d.ellipse([x - r, y - r // 2, x + r, y + r // 2],
                  fill=(96, 70, 140, 42), outline=(40, 24, 64, 60), width=2)
    return tile


def crack_hole(im):
    """Lubang jalan: interior tidak hitam pekat (terbaca sumur) +
    tepi retak radial + pecahan aspal agar terbaca lubang aspal.
    Post-process real_hole.png setelah save_prop."""
    im = im.convert("RGBA")
    w, h = im.size
    cx, cy = w // 2, h // 2
    # interior aset asli transparan (aspal tembus terbaca sumur):
    # isi gradasi opak gelap tepi->dasar di layer terpisah (ImageDraw
    # RGBA menimpa alpha, feather harus lewat alpha_composite)
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    for r in range(102, 0, -3):
        t = 1.0 - r / 102.0
        alpha = 255 if r <= 97 else int(255 * (102 - r) / 5.0)
        col = (int(12 + 30 * t), int(12 + 29 * t), int(16 + 31 * t), alpha)
        ld.ellipse([cx - r, cy - int(r * 0.82), cx + r, cy + int(r * 0.82)],
                   fill=col)
    im.alpha_composite(layer)
    d = ImageDraw.Draw(im, "RGBA")
    # retak radial dari tepi lubang ke luar + pecahan aspal terang
    import math
    for i in range(11):
        ang = i * 2 * math.pi / 11 + 0.35
        r0 = 96 + (i * 23) % 26
        pts = []
        for k in range(4):
            rr = r0 + k * 16
            a = ang + ((i * 31 + k * 17) % 13 - 6) * 0.02
            pts.append((cx + rr * math.cos(a), cy + rr * 0.88 * math.sin(a)))
        d.line(pts, fill=(30, 30, 34, 200), width=4, joint="curve")
        d.line([(p[0], p[1] - 2) for p in pts], fill=(190, 188, 180, 55),
               width=1, joint="curve")
    for i in range(16):
        ang = i * 2.39996
        rr = 104 + (i * 41) % 44
        x, y = cx + rr * math.cos(ang), cy + rr * 0.88 * math.sin(ang)
        r = 4 + (i * 7) % 8
        d.polygon([(x - r, y), (x, y - r * 0.7), (x + r, y - r * 0.2),
                   (x + r * 0.4, y + r * 0.6), (x - r * 0.5, y + r * 0.5)],
                  fill=(128, 126, 120, 235), outline=(52, 52, 56, 255))
    return im


def dashes(draw, xs, h, color, wdt=10, dash=62, period=120, ellipse=False):
    for x in xs:
        y = 0
        while y < h:
            if ellipse:
                draw.ellipse([x - 13, y + 16, x + 13, y + 44], fill=color)
                draw.ellipse([x - 8, y + 20, x + 6, y + 35],
                             fill=tuple(min(255, c + 22) for c in color[:3]) + color[3:])
            else:
                draw.rounded_rectangle([x - wdt // 2, y + 8, x + wdt // 2,
                                        y + 8 + dash], radius=4, fill=color)
            y += period


def main():
    real = Image.open(os.path.join(RAW, REAL))
    isekai = Image.open(os.path.join(RAW, ISEKAI))
    boss = Image.open(os.path.join(RAW, BOSS))

    # ---- real props (4x4) ----
    for i, n in enumerate(["real_building_0.png", "real_building_1.png",
                           "real_building_2.png", "real_building_3.png"]):
        save_prop(real, 4, 4, i, "magenta", n, 512)
    save_prop(real, 4, 4, 4, "magenta", "real_tree_0.png", 384)
    save_prop(real, 4, 4, 5, "magenta", "real_lamp.png", 448)
    save_prop(real, 4, 4, 6, "magenta", "real_planter.png", 384)
    save_prop(real, 4, 4, 7, "magenta", "real_cone.png", 256, sat=0.98)
    save_prop(real, 4, 4, 8, "magenta", "real_car_blue.png", 448, sat=0.97)
    save_prop(real, 4, 4, 9, "magenta", "real_car_yellow.png", 448, sat=0.97)
    save_prop(real, 4, 4, 10, "magenta", "real_car_white.png", 448, sat=0.97)
    save_prop(real, 4, 4, 11, "magenta", "real_truck.png", 448, sat=0.97)
    hole = save_prop(real, 4, 4, 14, "magenta", "real_hole.png", 320, sat=0.97)
    crack_hole(hole).save(os.path.join(OUT, "real_hole.png"))
    save_prop(real, 4, 4, 15, "magenta", "real_manhole.png", 256)

    # ---- isekai props (4x4) ----
    save_prop(isekai, 4, 4, 0, "magenta", "isekai_tree_0.png", 448)
    save_prop(isekai, 4, 4, 1, "magenta", "isekai_tree_1.png", 448)
    save_prop(isekai, 4, 4, 2, "magenta", "isekai_hut.png", 448)
    save_prop(isekai, 4, 4, 3, "magenta", "isekai_house.png", 448)
    save_prop(isekai, 4, 4, 4, "magenta", "isekai_rock.png", 384)
    save_prop(isekai, 4, 4, 5, "magenta", "isekai_mushroom.png", 384)
    save_prop(isekai, 4, 4, 6, "magenta", "isekai_lantern.png", 384)
    save_prop(isekai, 4, 4, 7, "magenta", "isekai_fence.png", 448)
    save_prop(isekai, 4, 4, 8, "magenta", "isekai_bush.png", 384)
    save_prop(isekai, 4, 4, 9, "magenta", "isekai_cart.png", 448, sat=0.97)
    save_prop(isekai, 4, 4, 10, "magenta", "isekai_well.png", 448)
    save_prop(isekai, 4, 4, 11, "magenta", "isekai_signpost.png", 384)
    far = trim(chroma(cell(isekai, 4, 4, 15), "magenta"), pad=0)
    far = far.resize((720, round(far.height * 720 / far.width)), Image.LANCZOS)
    far.save(os.path.join(OUT, "isekai_far.png"))
    print("isekai_far.png", far.size)

    # ---- boss props (4x3, green key) ----
    save_prop(boss, 4, 3, 0, "green", "boss_pillar.png", 512)
    save_prop(boss, 4, 3, 1, "green", "boss_gate.png", 512)
    save_prop(boss, 4, 3, 2, "green", "boss_crystal.png", 448)
    save_prop(boss, 4, 3, 3, "green", "boss_lava_rock.png", 448)
    save_prop(boss, 4, 3, 4, "green", "boss_brazier.png", 448)
    save_prop(boss, 4, 3, 5, "green", "boss_pillar_broken.png", 448)
    save_prop(boss, 4, 3, 6, "green", "boss_banner.png", 448)
    save_prop(boss, 4, 3, 7, "green", "boss_crystal_cyan.png", 384)
    save_prop(boss, 4, 3, 11, "green", "boss_magic_ring.png", 512)

    # ---- seamless full-width tiles 720x600 (ROAD_L=84, ROAD_R=636) ----
    H = 600
    asphalt = swatch(real, 4, 4, 12, "magenta")
    sidewalk = swatch(real, 4, 4, 13, "magenta")
    tile = Image.new("RGB", (720, H))
    tile.paste(tex_fill(sidewalk, 84, H, darken=0.72), (0, 0))
    tile.paste(tex_fill(sidewalk, 84, H, darken=0.72), (636, 0))
    tile.paste(tex_fill(asphalt, 552, H, darken=1.06), (84, 0))
    d = ImageDraw.Draw(tile, "RGBA")
    d.rectangle([58, 0, 83, H], fill=(168, 164, 156, 255))
    d.rectangle([636, 0, 661, H], fill=(168, 164, 156, 255))
    for x in range(58, 84, 13):
        d.line([x, 0, x, H], fill=(140, 136, 128, 160), width=2)
    for x in range(636, 662, 13):
        d.line([x, 0, x, H], fill=(140, 136, 128, 160), width=2)
    d.rectangle([84, 0, 90, H], fill=(235, 230, 216, 255))
    d.rectangle([629, 0, 635, H], fill=(235, 230, 216, 255))
    # soft centre light / edge shade like v0.5 road
    shade = Image.new("L", (552, 1))
    for x in range(552):
        t = abs(x - 276) / 276
        shade.putpixel((x, 0), int(28 * (1 - t * t)))
    tile.paste(Image.new("RGB", (552, H), (255, 255, 255)), (84, 0),
               shade.resize((552, H)))
    d = ImageDraw.Draw(tile, "RGBA")
    dashes(d, [270, 450], H, (242, 238, 224, 235))
    tile.save(os.path.join(OUT, "real_road_tile.png"))
    print("real_road_tile.png", tile.size)
    tex_fill(asphalt, 552, 552, darken=1.06).save(
        os.path.join(OUT, "real_asphalt_tile.png"))

    dirt = swatch(isekai, 4, 4, 12, "magenta", inset=0.04)
    grass = swatch(isekai, 4, 4, 13, "magenta", inset=0.04)
    stone = swatch(isekai, 4, 4, 14, "magenta", inset=0.04)
    tile = Image.new("RGB", (720, H))
    tile.paste(tex_fill(grass, 84, H, darken=0.88), (0, 0))
    tile.paste(tex_fill(grass, 84, H, darken=0.88), (636, 0))
    tile.paste(tex_fill(dirt, 552, H, darken=0.96), (84, 0))
    d = ImageDraw.Draw(tile, "RGBA")
    d.rectangle([84, 0, 90, H], fill=(196, 172, 128, 200))
    d.rectangle([629, 0, 635, H], fill=(196, 172, 128, 200))
    dashes(d, [270, 450], H, (186, 162, 118, 150), ellipse=True)
    tile.save(os.path.join(OUT, "isekai_path_tile.png"))
    print("isekai_path_tile.png", tile.size)
    tex_fill(grass, 256, 256, darken=0.88).save(
        os.path.join(OUT, "isekai_grass_tile.png"))
    tex_fill(stone, 384, 384, darken=0.95).save(
        os.path.join(OUT, "isekai_stone_tile.png"))

    arena = swatch(boss, 4, 3, 8, "green")
    lava = swatch(boss, 4, 3, 9, "green")
    wall = swatch(boss, 4, 3, 10, "green")
    tile = Image.new("RGB", (720, H))
    tile.paste(tex_fill(wall, 84, H, darken=0.62), (0, 0))
    tile.paste(tex_fill(wall, 84, H, darken=0.62), (636, 0))
    tile.paste(tex_fill(arena, 552, H, darken=0.92), (84, 0))
    d = ImageDraw.Draw(tile, "RGBA")
    heal_center_seam(tile)  # seam vertikal tengah disamarkan (QC siklus 2)
    d = ImageDraw.Draw(tile, "RGBA")
    d.rectangle([80, 0, 86, H], fill=(120, 92, 160, 160))
    d.rectangle([633, 0, 639, H], fill=(120, 92, 160, 160))
    # marka lajur boss kontras tinggi di lantai ungu: outline gelap +
    # inti lavender terang (sebelumnya alpha 150 redup)
    for lx in (270, 450):
        y = 0
        while y < H:
            d.rounded_rectangle([lx - 7, y + 6, lx + 7, y + 58], radius=6,
                                fill=(36, 18, 58, 220))
            d.rounded_rectangle([lx - 5, y + 8, lx + 5, y + 56], radius=5,
                                fill=(232, 206, 255, 245))
            y += 120
    tile.save(os.path.join(OUT, "boss_arena_floor.png"))
    print("boss_arena_floor.png", tile.size)
    tex_fill(lava, 384, 384, darken=0.9).save(
        os.path.join(OUT, "boss_lava_floor_tile.png"))
    tex_fill(wall, 384, 384, darken=0.8).save(
        os.path.join(OUT, "boss_wall_tile.png"))

    # ---- menu background ----
    menu = Image.open(os.path.join(RAW, MENU)).convert("RGB")
    menu = menu.resize((810, 1440), Image.LANCZOS)
    canvas = Image.new("RGB", (720, 1280))
    canvas.paste(menu, (-45, -300))
    ext = menu.crop((45, 1140, 765, 1440)).resize((720, 300))
    mask = Image.new("L", (720, 300))
    for yy in range(300):
        mask.paste(int(255 * min(1.0, yy / 160.0)), (0, yy, 720, yy + 1))
    canvas.paste(ext, (0, 980), mask)  # extend meadow, crossfaded seam
    menu = canvas
    menu = ImageEnhance.Color(menu).enhance(0.93)
    menu.save(os.path.join(OUT, "menu_bg.png"))
    print("menu_bg.png", menu.size)


if __name__ == "__main__":
    main()


def contact_sheet(dark=False):
    names = sorted(f for f in os.listdir(OUT)
                   if f.endswith(".png") and not f.startswith("_")
                   and f != "menu_bg.png")
    cols, cw, ch = 6, 300, 330
    rows = (len(names) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cw, rows * ch),
                      (24, 22, 34) if dark else (255, 255, 255))
    d = ImageDraw.Draw(sheet)
    if not dark:
        for y in range(0, sheet.height, 24):
            for x in range(0, sheet.width, 24):
                if (x // 24 + y // 24) % 2:
                    d.rectangle([x, y, x + 23, y + 23], fill=(196, 196, 204))
    for i, n in enumerate(names):
        im = Image.open(os.path.join(OUT, n)).convert("RGBA")
        im.thumbnail((cw - 24, ch - 54), Image.LANCZOS)
        x = (i % cols) * cw + (cw - im.width) // 2
        y = (i // cols) * ch + 8
        sheet.paste(im, (x, y), im)
        d.rectangle([(i % cols) * cw + 4, (i // cols) * ch + ch - 34,
                     (i % cols) * cw + cw - 4, (i // cols) * ch + ch - 6],
                    fill=(10, 10, 16))
        d.text(((i % cols) * cw + 10, (i // cols) * ch + ch - 28), n,
               fill=(255, 255, 255))
    out = "_contact_sheet_dark.png" if dark else "_contact_sheet.png"
    sheet.save(os.path.join(OUT, out))
    print(out, sheet.size, len(names), "assets")


def tile_test():
    names = ["real_road_tile.png", "isekai_path_tile.png", "boss_arena_floor.png"]
    w = 360
    sheet = Image.new("RGB", (w * 3 + 16, 640), (16, 16, 22))
    d = ImageDraw.Draw(sheet)
    for i, n in enumerate(names):
        t = Image.open(os.path.join(OUT, n)).convert("RGB")
        t = t.resize((w, 300), Image.LANCZOS)
        x = i * (w + 8)
        sheet.paste(t, (x, 28)); sheet.paste(t, (x, 328))
        d.line([x, 328, x + w, 328], fill=(255, 64, 64), width=2)
        d.text((x + 8, 8), n + "  2x stack, red = seam", fill=(255, 255, 255))
    sheet.save(os.path.join(OUT, "_tile_test.png"))
    print("_tile_test.png", sheet.size)


def paste_c(base, path, cx, cy, target_h=None, target_w=None, flip=False):
    im = Image.open(path).convert("RGBA")
    if flip:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    s = (target_h / im.height) if target_h else (target_w / im.width)
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    base.paste(im, (round(cx - im.width / 2), round(cy - im.height / 2)), im)
    return im


def mock_preview():
    """Rough composite at game geometry to audit contrast/scale (not gameplay)."""
    spr = os.path.join(ROOT, "assets/sprites_v5")
    panels = []
    # real
    p = Image.new("RGB", (720, 1280))
    t = Image.open(os.path.join(OUT, "real_road_tile.png"))
    for y in range(-300, 1280, 600):
        p.paste(t, (0, y))
    for i, y in enumerate([180, 560, 940]):
        paste_c(p, f"{OUT}/real_building_{i % 4}.png", 34, y, target_w=76)
        paste_c(p, f"{OUT}/real_building_{(i + 2) % 4}.png", 686, y + 190, target_w=76)
    paste_c(p, f"{OUT}/real_tree_0.png", 40, 760, target_w=104)
    paste_c(p, f"{OUT}/real_lamp.png", 668, 380, target_h=210)
    paste_c(p, f"{OUT}/real_car_blue.png", 180, 470, target_h=200)
    paste_c(p, f"{OUT}/real_hole.png", 360, 660, target_w=150)
    paste_c(p, f"{OUT}/real_cone.png", 540, 800, target_h=86)
    paste_c(p, os.path.join(spr, "heri_motor.png"), 360, 980, target_h=230)
    panels.append(p)
    # isekai
    p = Image.new("RGB", (720, 1280))
    t = Image.open(os.path.join(OUT, "isekai_path_tile.png"))
    for y in range(-300, 1280, 600):
        p.paste(t, (0, y))
    paste_c(p, f"{OUT}/isekai_far.png", 360, 120, target_w=720)
    paste_c(p, f"{OUT}/isekai_tree_0.png", 42, 430, target_w=124)
    paste_c(p, f"{OUT}/isekai_hut.png", 678, 560, target_w=132)
    paste_c(p, f"{OUT}/isekai_tree_1.png", 44, 900, target_w=104)
    paste_c(p, f"{OUT}/isekai_lantern.png", 676, 980, target_h=130)
    paste_c(p, f"{OUT}/isekai_mushroom.png", 40, 1180, target_w=100)
    paste_c(p, os.path.join(spr, "slime_0.png"), 180, 640, target_w=140)
    paste_c(p, os.path.join(spr, "goblin_0.png"), 540, 520, target_h=170)
    paste_c(p, f"{OUT}/isekai_cart.png", 540, 860, target_h=190)
    paste_c(p, os.path.join(spr, "heri_run_0.png"), 360, 1010, target_h=220)
    panels.append(p)
    # boss
    p = Image.new("RGB", (720, 1280), (26, 14, 40))
    wall = Image.open(os.path.join(OUT, "boss_wall_tile.png")).resize((720, 560))
    p.paste(ImageEnhance.Brightness(wall).enhance(0.55), (0, 0))
    t = Image.open(os.path.join(OUT, "boss_arena_floor.png"))
    p.paste(t, (0, 560)); p.paste(t, (0, 1160))
    paste_c(p, f"{OUT}/boss_gate.png", 360, 300, target_w=560)
    paste_c(p, f"{OUT}/boss_banner.png", 96, 300, target_h=330)
    paste_c(p, f"{OUT}/boss_banner.png", 624, 300, target_h=330)
    paste_c(p, f"{OUT}/boss_magic_ring.png", 360, 800, target_w=430)
    paste_c(p, f"{OUT}/boss_crystal.png", 52, 1120, target_w=110)
    paste_c(p, f"{OUT}/boss_brazier.png", 668, 1080, target_h=190)
    paste_c(p, os.path.join(spr, "boss.png"), 360, 470, target_h=360)
    paste_c(p, os.path.join(spr, "heri_run_0.png"), 360, 1020, target_h=210)
    panels.append(p)
    # menu
    p = Image.open(os.path.join(OUT, "menu_bg.png")).convert("RGB")
    paste_c(p, os.path.join(spr, "heri_front.png"), 360, 505, target_h=320)
    panels.append(p)
    sheet = Image.new("RGB", (720 * 2, 1280 * 2))
    for i, p in enumerate(panels):
        sheet.paste(p, ((i % 2) * 720, (i // 2) * 1280))
    sheet = sheet.resize((1080, 1920), Image.LANCZOS)
    sheet.save(os.path.join(OUT, "_mock_preview.png"))
    print("_mock_preview.png", sheet.size)
