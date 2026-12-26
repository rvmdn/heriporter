#!/usr/bin/env python3
"""v0.9 corak medieval SATU palet: teal, amber-oranye, ungu, emas tua, krem perkamen.

Acuan: concepts/media-generation-redesign-the-mobile-game-ui-in-0-...webp
(damask teal, filigree emas, fleur-de-lis, kartu perkamen, ribbon cabang
teal/ungu/amber, medallion kaca patri, bingkai kayu ukir).

Output:
  assets/ui_v9/   tile seamless 256 + varian bercorak dari ui_v8 (nama sama =
                  drop-in, tinggal ganti path ui_v8 -> ui_v9) + alias semantik
                  + panel/button/medallion/divider prosedural baru
  store/          icon-512-v9.png, feature-graphic-1024x500-v9.png
                  (Heri canon berkacamata dari sprites_v8_canon, tidak digambar ulang)
  previews/       preview-v09-01-corak-sheet.png (contact sheet + bukti tile 2x2)

Semua prosedural PIL+numpy. Tile seamless: motif digambar dengan wrap 3x3,
noise periodik sinus -> tepi kiri=kanan, atas=bawah (diverifikasi numerik).
Varian v8: hue-remap ke palet tunggal (biru->teal, hijau->ungu/teal,
merah->amber; emas & perkamen netral dilindungi) + overlay corak tile
mode overlay, dilemahkan di area perkamen terang agar teks tetap terbaca.
"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
UI8 = os.path.join(ROOT, "assets/ui_v8")
UI9 = os.path.join(ROOT, "assets/ui_v9")
STORE = os.path.join(ROOT, "store")
PREV = os.path.join(ROOT, "previews")
for d in (UI9, STORE, PREV):
    os.makedirs(d, exist_ok=True)

# --- palet tunggal v0.9 -------------------------------------------------------
TEAL_D   = (10, 47, 54)      # #0A2F36
TEAL     = (15, 76, 85)      # #0F4C55
TEAL_L   = (27, 122, 126)    # #1B7A7E
PURPLE_D = (38, 20, 64)      # #261440
PURPLE   = (74, 36, 110)     # #4A246E
PURPLE_L = (110, 62, 150)    # #6E3E96
AMBER_D  = (122, 58, 16)     # #7A3A10
AMBER    = (180, 95, 27)     # #B45F1B
AMBER_L  = (224, 138, 46)    # #E08A2E
GOLD_OLD = (150, 108, 44)    # #966C2C
GOLD     = (185, 138, 60)    # #B98A3C
GOLD_L   = (227, 192, 120)   # #E3C078
CREAM    = (243, 229, 195)   # #F3E5C3
PARCH    = (234, 217, 174)   # #EAD9AE
PARCH_D  = (196, 168, 116)   # #C4A874
WOOD_D   = (42, 26, 15)      # #2A1A0F
WOOD     = (62, 40, 22)      # #3E2816
WOOD_L   = (92, 62, 34)      # #5C3E22

report = []

def save(im, path, colors=256):
    """Simpan PNG terkuantisasi (ringan) seperti pipeline v8."""
    if im.mode == "RGBA":
        q = im.quantize(colors=colors, method=Image.FASTOCTREE,
                        dither=Image.FLOYDSTEINBERG)
    elif im.mode == "RGB":
        q = im.quantize(colors=colors, method=Image.MEDIANCUT,
                        dither=Image.FLOYDSTEINBERG)
    else:
        q = im
    q.save(path, optimize=True)
    kb = os.path.getsize(path) / 1024
    report.append((os.path.relpath(path, ROOT), im.size, kb))
    print(f"{os.path.relpath(path, ROOT):58s} {im.size} {kb:7.1f}KB")
    return path

def font(size, serif=True):
    cands = [os.path.join(ROOT, "assets/fonts/LiberationSerif-Bold.ttf"),
             "/usr/share/fonts/truetype/liberation/LiberationSerif-Bold.ttf"] \
        if serif else ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]
    for p in cands:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

# --- util motif ---------------------------------------------------------------
def petal_pts(cx, cy, length, width, angle_deg, n=26):
    """Kelopak runcing (palmette) dari pangkal ke ujung arah angle."""
    a = math.radians(angle_deg)
    ux, uy = math.sin(a), -math.cos(a)      # 0 = ke atas
    vx, vy = math.cos(a), math.sin(a)
    pts = []
    for i in range(n + 1):
        t = i / n
        w = width * math.sin(math.pi * t ** 0.8) * (1 - 0.25 * t)
        pts.append((cx + ux * length * t + vx * w, cy + uy * length * t + vy * w))
    for i in range(n, -1, -1):
        t = i / n
        w = width * math.sin(math.pi * t ** 0.8) * (1 - 0.25 * t)
        pts.append((cx + ux * length * t - vx * w, cy + uy * length * t - vy * w))
    return pts

def fleur(d, cx, cy, s, fill, line=None, lw=2):
    """Fleur-de-lis stilasi: tombak tengah, kelopak samping melengkung, pita."""
    d.polygon(petal_pts(cx, cy + 0.18 * s, 0.95 * s, 0.20 * s, 0), fill=fill)
    for sgn in (-1, 1):
        d.polygon(petal_pts(cx + sgn * 0.10 * s, cy + 0.20 * s, 0.72 * s,
                            0.17 * s, sgn * 52), fill=fill)
        # gulungan bawah
        r = 0.16 * s
        d.ellipse([cx + sgn * 0.42 * s - r, cy + 0.28 * s - r,
                   cx + sgn * 0.42 * s + r, cy + 0.28 * s + r], fill=fill)
    d.polygon(petal_pts(cx, cy + 0.30 * s, 0.42 * s, 0.13 * s, 180), fill=fill)
    d.rectangle([cx - 0.34 * s, cy + 0.16 * s, cx + 0.34 * s,
                 cy + 0.30 * s], fill=line or fill)

def palmette(d, cx, cy, s, fill, accent, gold):
    """Motif damask utama: kipas kelopak + belah ketupat + titik."""
    # belah ketupat latar
    dia = [(cx, cy - 1.05 * s), (cx + 0.72 * s, cy), (cx, cy + 1.05 * s),
           (cx - 0.72 * s, cy)]
    d.polygon(dia, outline=accent, width=max(2, int(0.035 * s)))
    dia2 = [(cx, cy - 0.88 * s), (cx + 0.58 * s, cy), (cx, cy + 0.88 * s),
            (cx - 0.58 * s, cy)]
    d.polygon(dia2, outline=gold, width=max(1, int(0.02 * s)))
    for ang, ln, wd in ((0, 0.92, 0.20), (-38, 0.78, 0.17), (38, 0.78, 0.17),
                        (-74, 0.58, 0.14), (74, 0.58, 0.14)):
        d.polygon(petal_pts(cx, cy + 0.42 * s, ln * s, wd * s, ang), fill=fill)
    for ang, ln in ((0, 0.70), (-38, 0.58), (38, 0.58)):
        d.polygon(petal_pts(cx, cy + 0.42 * s, ln * s, 0.07 * s, ang), fill=accent)
    # pangkal + gulungan
    d.ellipse([cx - 0.16 * s, cy + 0.30 * s, cx + 0.16 * s, cy + 0.62 * s],
              fill=accent)
    for sgn in (-1, 1):
        r = 0.13 * s
        d.ellipse([cx + sgn * 0.40 * s - r, cy + 0.48 * s - r,
                   cx + sgn * 0.40 * s + r, cy + 0.48 * s + r], outline=fill,
                  width=max(2, int(0.045 * s)))
    d.ellipse([cx - 0.05 * s, cy - 1.14 * s, cx + 0.05 * s, cy - 1.04 * s], fill=gold)
    d.ellipse([cx - 0.05 * s, cy + 1.04 * s, cx + 0.05 * s, cy + 1.14 * s], fill=gold)

def wrap_draw(size, fn):
    """Gambar fn(d, ox, oy) pada 9 offset -> seamless di kedua sumbu."""
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for oy in (-size, 0, size):
        for ox in (-size, 0, size):
            fn(d, ox, oy)
    return im

def periodic_noise(size, seed_terms):
    """Noise sinus periodik (seamless) -1..1."""
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    n = np.zeros((size, size), np.float32)
    for kx, ky, ph, amp in seed_terms:
        n += amp * np.sin(2 * np.pi * (kx * x + ky * y) / size + ph)
    return n / max(1e-6, np.abs(n).max())

def apply_noise(im, terms, strength):
    a = np.asarray(im.convert("RGB")).astype(np.float32)
    n = periodic_noise(im.width, terms)[..., None]
    return Image.fromarray(np.clip(a * (1 + strength * n), 0, 255).astype(np.uint8))

SS = 2  # supersample motif tile: gambar 512 -> 256

def damask_tile(base, motif, accent, gold_alpha=90):
    S = 256 * SS
    im = Image.new("RGB", (S, S), base)
    # kisi belah ketupat halus
    lat = wrap_draw(S, lambda d, ox, oy: [
        d.line([(ox + i * 64 * SS, oy), (ox + i * 64 * SS + S, oy + S)],
               fill=accent + (46,), width=2 * SS) for i in range(-4, 5)] + [
        d.line([(ox + i * 64 * SS, oy), (ox + i * 64 * SS - S, oy + S)],
               fill=accent + (46,), width=2 * SS) for i in range(-4, 5)])
    im = Image.alpha_composite(im.convert("RGBA"), lat)
    def motifs(d, ox, oy):
        for gy in range(2):
            for gx in range(2):
                cx, cy = ox + (64 + gx * 128) * SS, oy + (64 + gy * 128) * SS
                palmette(d, cx, cy, 52 * SS, motif + (150,), accent + (170,),
                         GOLD + (gold_alpha,))
        for gy in range(2):
            for gx in range(2):
                cx, cy = ox + gx * 128 * SS, oy + gy * 128 * SS
                fleur(d, cx, cy, 30 * SS, motif + (120,), GOLD + (gold_alpha,))
                for dx, dy in ((64, 0), (0, 64), (-64, 0), (0, -64)):
                    r = 4 * SS
                    d.ellipse([cx + dx * SS - r, cy + dy * SS - r,
                               cx + dx * SS + r, cy + dy * SS + r],
                              fill=GOLD + (gold_alpha + 30,))
    im = Image.alpha_composite(im, wrap_draw(S, motifs))
    im = im.convert("RGB").resize((256, 256), Image.LANCZOS)
    return apply_noise(im, [(3, 5, 1.1, 1), (7, -4, 2.6, .6), (13, 11, .4, .35)], 0.045)

def tapestry_tile():
    S = 256 * SS
    im = Image.new("RGB", (S, S), AMBER_D)
    def bands(d, ox, oy):
        # pita zigzag horizontal periodik (2 pita per tile)
        for by in (0, 128):
            pts = []
            for i in range(9):
                pts.append((ox + i * 32 * SS, oy + (by + (14 if i % 2 else -14)) * SS))
            d.line(pts, fill=AMBER_L + (150,), width=5 * SS)
            pts2 = [(x, y + 22 * SS) for x, y in pts]
            d.line(pts2, fill=GOLD + (130,), width=3 * SS)
        for gy in range(2):
            for gx in range(2):
                cx, cy = ox + (64 + gx * 128) * SS, oy + (64 + gy * 128) * SS
                # medali belah ketupat berlapis
                for rr, col in ((46, AMBER), (36, AMBER_L), (26, PURPLE), (15, GOLD)):
                    d.polygon([(cx, cy - rr * SS), (cx + rr * .78 * SS, cy),
                               (cx, cy + rr * SS), (cx - rr * .78 * SS, cy)],
                              fill=col + (235,))
                fleur(d, cx, cy - 4 * SS, 20 * SS, CREAM + (230,), AMBER_D + (255,))
                for dx, dy in ((64, 0), (-64, 0), (0, 64), (0, -64)):
                    fleur(d, cx + dx * SS, cy + dy * SS, 15 * SS,
                          AMBER_L + (150,), GOLD + (140,))
    im = Image.alpha_composite(im.convert("RGBA"), wrap_draw(S, bands)).convert("RGB")
    im = im.resize((256, 256), Image.LANCZOS)
    # anyaman: garis benang periodik 2px
    a = np.asarray(im).astype(np.float32)
    yy, xx = np.mgrid[0:256, 0:256]
    weave = ((xx % 4 < 2) ^ (yy % 4 < 2)).astype(np.float32) - 0.5
    a *= (1 + 0.07 * weave[..., None])
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    return apply_noise(im, [(5, 3, .7, 1), (11, -7, 2.1, .5)], 0.04)

def parchment_tile():
    S = 256 * SS
    im = Image.new("RGB", (S, S), PARCH)
    ink = (146, 110, 62)
    def marks(d, ox, oy):
        # kontur peta konsentris + rute putus-putus + kompas + rune watermark
        for cx0, cy0 in ((64, 64), (192, 192)):
            cx, cy = ox + cx0 * SS, oy + cy0 * SS
            for r in (18, 32, 47):
                d.ellipse([cx - r * SS, cy - r * .8 * SS, cx + r * SS, cy + r * .8 * SS],
                          outline=ink + (52,), width=2 * SS)
        # rute diagonal putus-putus (periodik: dari (0,192) ke (256,-64) wrap)
        for i in range(16):
            t = i / 16
            x, y = ox + t * 256 * SS, oy + (192 - t * 256) * SS
            d.ellipse([x - 3 * SS, y - 3 * SS, x + 3 * SS, y + 3 * SS], fill=ink + (95,))
            x2, y2 = ox + t * 256 * SS, oy + (320 - t * 256) * SS
            d.ellipse([x2 - 3 * SS, y2 - 3 * SS, x2 + 3 * SS, y2 + 3 * SS], fill=ink + (95,))
        # mawar kompas di (192,64) & (64,192)
        for cx0, cy0 in ((192, 64), (64, 192)):
            cx, cy = ox + cx0 * SS, oy + cy0 * SS
            for ang in range(0, 360, 45):
                ln = (30 if ang % 90 == 0 else 19) * SS
                d.polygon(petal_pts(cx, cy, ln, 5 * SS, ang), fill=ink + (70,))
            r = 6 * SS
            d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=ink + (110,), width=2 * SS)
        # rune kecil: goresan garis
        runes = [(28, 128), (128, 28), (228, 128), (128, 228), (128, 128)]
        for rx, ry in runes:
            x, y = ox + rx * SS, oy + ry * SS
            d.line([(x, y - 12 * SS), (x, y + 12 * SS)], fill=ink + (80,), width=3 * SS)
            d.line([(x, y - 12 * SS), (x + 9 * SS, y - 4 * SS)], fill=ink + (80,), width=3 * SS)
            d.line([(x, y - 2 * SS), (x + 9 * SS, y + 6 * SS)], fill=ink + (80,), width=3 * SS)
    im = Image.alpha_composite(im.convert("RGBA"), wrap_draw(S, marks)).convert("RGB")
    im = im.resize((256, 256), Image.LANCZOS)
    return apply_noise(im, [(2, 3, .5, 1), (5, -6, 1.9, .7), (17, 13, 3.0, .3)], 0.055)

def wood_tile():
    S = 256
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
    plank = (xx // 64).astype(int)
    tone = np.array([0.92, 1.05, 0.97, 1.10], np.float32)[plank]
    # serat: sinus periodik y, fase bergeser x (periodik x via sin)
    grain = np.sin(2 * np.pi * (3 * yy / S) + 2.2 * np.sin(2 * np.pi * xx / S * 2)
                   + (xx % 64) * 0.55)
    grain2 = np.sin(2 * np.pi * (9 * yy / S) + (xx % 64) * 1.15)
    base = np.array(WOOD, np.float32)
    a = base[None, None, :] * tone[..., None] * (1 + 0.10 * grain[..., None]
                                                 + 0.05 * grain2[..., None])
    # celah antar papan
    seam = ((xx % 64) < 2) | ((xx % 64) > 62)
    a[seam] *= 0.45
    edge = (xx % 64) == 3
    a[edge] *= 1.35
    im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).convert("RGBA")
    # ukiran: roset + belah ketupat emas redup tiap papan, wrap
    def carve(d, ox, oy):
        for px in (32, 96, 160, 224):
            for py in (64, 192):
                cx, cy = ox + px, oy + py
                d.polygon([(cx, cy - 34), (cx + 24, cy), (cx, cy + 34), (cx - 24, cy)],
                          outline=GOLD_OLD + (95,), width=3)
                for ang in range(0, 360, 45):
                    d.polygon(petal_pts(cx, cy, 20, 6, ang), fill=WOOD_L + (150,))
                d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=GOLD + (120,))
            fleur(d, ox + px, oy + 128, 17, WOOD_L + (170,), GOLD_OLD + (110,))
            fleur(d, ox + px, oy + 0, 17, WOOD_L + (170,), GOLD_OLD + (110,))
    im = Image.alpha_composite(im, wrap_draw(S, carve)).convert("RGB")
    return apply_noise(im, [(4, 6, 1.4, 1), (9, -5, .2, .5)], 0.035)

TILES = {}
def make_tiles():
    TILES["tile_damask_teal"] = damask_tile(TEAL_D, TEAL_L, TEAL)
    TILES["tile_damask_ungu"] = damask_tile(PURPLE_D, PURPLE_L, PURPLE)
    TILES["tile_tapestry_amber"] = tapestry_tile()
    TILES["tile_perkamen_watermark"] = parchment_tile()
    TILES["tile_kayu_ukir"] = wood_tile()
    for name, im in TILES.items():
        # verifikasi seamless numerik: tepi berhadapan harus nyaris identik
        a = np.asarray(im).astype(int)
        dx = np.abs(a[:, 0] - a[:, -1]).mean()
        dy = np.abs(a[0, :] - a[-1, :]).mean()
        print(f"  seamless {name}: beda tepi x={dx:.2f} y={dy:.2f} (0=perfect)")
        assert dx < 12 and dy < 12, f"tile {name} tidak seamless"
        save(im, os.path.join(UI9, name + ".png"), colors=160)

def tile_fill(name, w, h):
    t = TILES[name]
    out = Image.new("RGB", (w, h))
    for y in range(0, h, 256):
        for x in range(0, w, 256):
            out.paste(t, (x, y))
    return out

# --- olah varian v8 -----------------------------------------------------------
def hue_remap(im, ranges, sat_mul=1.0, val_mul=1.0):
    """ranges: (h0,h1,target_h) dalam skala PIL 0-255. Bobot segitiga x saturasi
    -> emas (h~32-48) & perkamen (sat rendah) praktis tidak tersentuh."""
    rgba = im.convert("RGBA")
    hsv = np.asarray(rgba.convert("RGB").convert("HSV")).astype(np.float32)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    w_sat = np.clip(s / 90.0, 0, 1)
    for h0, h1, target in ranges:
        mid, half = (h0 + h1) / 2, max(1.0, (h1 - h0) / 2)
        dist = np.abs(h - mid)
        dist = np.minimum(dist, 255 - dist)
        w = np.clip((half * 1.5 - dist) / (half * 0.5), 0, 1) * w_sat  # flat-top: penuh di dalam rentang
        # geser hue menuju target lewat jalur terpendek
        delta = ((target - h + 127.5) % 255) - 127.5
        h = (h + delta * w) % 255
    hsv[..., 0] = h
    hsv[..., 1] = np.clip(s * sat_mul, 0, 255)
    hsv[..., 2] = np.clip(v * val_mul, 0, 255)
    out = Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB").convert("RGBA")
    out.putalpha(rgba.getchannel("A"))
    return out

# hue PIL: merah 0, amber 21, emas 38, hijau 85, teal 131, biru 170, ungu 191
BLUE2TEAL   = [(140, 185, 131)]
GREEN2PURPLE = [(70, 135, 190)]
GREEN2TEAL  = [(70, 135, 131)]
RED2AMBER   = [(-30, 16, 21)]
GREEN2AMBER = [(52, 140, 24)]   # QC v0.9 s1: perisai hijau -> emas-amber
AMBER2PURPLE = [(8, 32, 190)]   # QC v0.9 s1: pengalih amber -> ungu (beda dari perisai)
PURPLE2TEAL = [(155, 220, 131)]  # QC v0.9 s1: Dash teal (tint kode jadi biru, hue-remap benar)

def corak_overlay(im, tile_name, strength=0.35, parchment_guard=True):
    """Overlay corak tile (mode overlay) terklip alpha; dilemahkan di area
    terang tak-jenuh (perkamen) agar teks di atasnya tetap terbaca."""
    rgba = im.convert("RGBA")
    pat = tile_fill(tile_name, rgba.width, rgba.height)
    base = np.asarray(rgba).astype(np.float32)
    p = np.asarray(pat).astype(np.float32) / 255.0
    b = base[..., :3] / 255.0
    over = np.where(b < 0.5, 2 * b * p, 1 - 2 * (1 - b) * (1 - p))
    lum = b.mean(axis=2)
    mx, mn = b.max(axis=2), b.min(axis=2)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    guard = 1.0
    if parchment_guard:
        guard = 1 - 0.75 * np.clip((lum - 0.55) / 0.35, 0, 1) * np.clip(1 - sat * 2.2, 0, 1)
    w = (strength * guard)[..., None]
    out = np.clip((b * (1 - w) + over * w) * 255, 0, 255)
    res = np.dstack([out, base[..., 3]]).astype(np.uint8)
    return Image.fromarray(res, "RGBA")

def load8(name):
    return Image.open(os.path.join(UI8, name + ".png")).convert("RGBA")

def make_variants():
    # (sumber v8, [(nama v9, hue_ranges, tile, strength, sat, val)])
    plan = [
        ("ribbon_blue",  [("ribbon_blue", BLUE2TEAL, "tile_damask_teal", .30, 1.05, 0.86),
                          ("ribbon_teal", BLUE2TEAL, "tile_damask_teal", .30, 1.05, 0.86)]),
        ("ribbon_green", [("ribbon_green", GREEN2PURPLE, "tile_damask_ungu", .30, 1.05, 0.94),
                          ("ribbon_ungu", GREEN2PURPLE, "tile_damask_ungu", .30, 1.05, 0.94)]),
        ("ribbon_brown", [("ribbon_brown", [], "tile_tapestry_amber", .28, 1.10, 0.88),
                          ("ribbon_amber", [], "tile_tapestry_amber", .28, 1.10, 0.88)]),
        ("draft_card_green", [
            ("draft_card_green", GREEN2PURPLE, "tile_damask_ungu", .32, 1.05, 1.20),
            ("draft_card_ungu", GREEN2PURPLE, "tile_damask_ungu", .32, 1.05, 1.20),
            ("draft_card_teal", GREEN2TEAL, "tile_damask_teal", .32, 1.05, 1.0)]),
        ("draft_card_brown", [
            ("draft_card_brown", RED2AMBER, "tile_tapestry_amber", .30, 1.15, 1.04),
            ("draft_card_amber", RED2AMBER, "tile_tapestry_amber", .30, 1.15, 1.04)]),
        ("draft_card_frame", [("draft_card_frame", [], "tile_damask_teal", .26, 1.05, 1.0)]),
        ("panel_parchment", [("panel_parchment", [], "tile_perkamen_watermark", .42, 1.03, 1.0)]),
        ("hud_panel", [("hud_panel", [], "tile_kayu_ukir", .42, 1.05, 1.38)]),
        ("node_owned", [("node_owned", BLUE2TEAL + GREEN2TEAL, "tile_damask_teal", .30, 1.05, 1.0)]),
        ("node_available", [("node_available", RED2AMBER, "tile_tapestry_amber", .30, 1.12, 1.05)]),
        ("node_locked", [("node_locked", BLUE2TEAL, "tile_damask_ungu", .30, 0.82, 0.96)]),
        ("banner_red", [("banner_red", RED2AMBER, "tile_tapestry_amber", .30, 1.05, 1.02),
                        ("banner_amber", RED2AMBER, "tile_tapestry_amber", .30, 1.05, 1.02)]),
        ("btn_hex_glow", [("btn_hex_glow", BLUE2TEAL, "tile_damask_teal", .26, 1.05, 1.0)]),
        ("btn_pause", [("btn_pause", [], "tile_kayu_ukir", .30, 1.05, 1.0)]),
        ("btn_teleport", [("btn_teleport", BLUE2TEAL, "tile_damask_teal", .26, 1.05, 1.0),
                          ("btn_dash", PURPLE2TEAL, "tile_damask_teal", .26, 1.0, 1.06)]),
        ("btn_perisai", [("btn_perisai", GREEN2AMBER, "tile_tapestry_amber", .26, 1.0, 1.02)]),
        ("btn_pengalih", [("btn_pengalih", AMBER2PURPLE, "tile_damask_ungu", .26, 0.82, 1.02)]),
    ]
    for src, outs in plan:
        im0 = load8(src)
        for name, ranges, tile, strength, sat, val in outs:
            im = hue_remap(im0, ranges, sat, val) if (ranges or sat != 1 or val != 1) else im0
            im = corak_overlay(im, tile, strength)
            if name == "hud_panel":
                # sumber sangat gelap: campur tile kayu langsung agar ukiran terbaca
                wood = tile_fill("tile_kayu_ukir", im.width, im.height).convert("RGBA")
                wood.putalpha(im.getchannel("A").point(lambda a: int(a * 0.45)))
                im = Image.alpha_composite(im, wood)
            save(im, os.path.join(UI9, name + ".png"))

# --- aset prosedural baru -----------------------------------------------------
def filigree_corner(d, x, y, s, sx=1, sy=1, col=GOLD, hi=GOLD_L):
    """Sudut filigree emas: gulungan spiral + fleur kecil + daun."""
    def P(px, py):
        return (x + sx * px * s, y + sy * py * s)
    for r, wdt, c in ((0.42, 0.055, col), (0.30, 0.045, hi), (0.19, 0.04, col)):
        box = [P(0.08 - r, 0.08 - r), P(0.08 + r, 0.08 + r)]
        box = [min(box[0][0], box[1][0]), min(box[0][1], box[1][1]),
               max(box[0][0], box[1][0]), max(box[0][1], box[1][1])]
        d.arc(box, start=0, end=360, fill=c + (255,), width=max(2, int(wdt * s)))
    d.line([P(0.08, 0.02), P(1.0, 0.02)], fill=col + (255,), width=max(2, int(0.045 * s)))
    d.line([P(0.02, 0.08), P(0.02, 1.0)], fill=col + (255,), width=max(2, int(0.045 * s)))
    d.line([P(0.08, 0.14), P(0.78, 0.14)], fill=hi + (200,), width=max(1, int(0.025 * s)))
    d.line([P(0.14, 0.08), P(0.14, 0.78)], fill=hi + (200,), width=max(1, int(0.025 * s)))
    for t in (0.55, 0.8):
        d.polygon(petal_pts(*P(t, 0.10), 0.15 * s, 0.035 * s, 90 * sx), fill=col + (255,))
        d.polygon(petal_pts(*P(0.10, t), 0.15 * s, 0.035 * s, 180 if sy > 0 else 0),
                  fill=col + (255,))
    fleur(d, *P(0.30, 0.34), 0.22 * s, col + (255,), GOLD_OLD + (255,))

def panel(tile_name, w=720, h=480, margin_note="9-slice 72"):
    im = tile_fill(tile_name, w, h).convert("RGBA")
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([4, 4, w - 5, h - 5], 26, outline=GOLD_OLD + (255,), width=7)
    d.rounded_rectangle([16, 16, w - 17, h - 17], 20, outline=GOLD_L + (220,), width=3)
    d.rounded_rectangle([26, 26, w - 27, h - 27], 16, outline=GOLD + (160,), width=2)
    for (x, y, sx, sy) in ((30, 30, 1, 1), (w - 30, 30, -1, 1),
                           (30, h - 30, 1, -1), (w - 30, h - 30, -1, -1)):
        filigree_corner(d, x, y, 110, sx, sy)
    # fleur tengah tepi atas/bawah
    fleur(d, w // 2, 34, 34, GOLD_L + (255,), GOLD_OLD + (255,))
    fleur(d, w // 2, h - 34, 34, GOLD_L + (255,), GOLD_OLD + (255,))
    return im

def button(tile_name, w=480, h=128, base=TEAL_D):
    # QC v0.9 s1: garis corak damask menembus teks tombol (Beli shop) ->
    # tile di-blend 45% ke warna dasar gelap, motif tetap terbaca sebagai
    # tekstur tetapi tidak lagi mencoret label di tengah.
    tile = tile_fill(tile_name, w, h).convert("RGB")
    im = Image.blend(Image.new("RGB", (w, h), base), tile, 0.55).convert("RGBA")
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([2, 2, w - 3, h - 3], 34, fill=255)
    im.putalpha(mask)
    d = ImageDraw.Draw(im)
    # kilau atas
    sheen = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(sheen).rounded_rectangle([10, 8, w - 11, h // 2], 28,
                                            fill=(255, 240, 200, 46))
    im = Image.alpha_composite(im, sheen.filter(ImageFilter.GaussianBlur(6)))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([3, 3, w - 4, h - 4], 34, outline=GOLD_OLD + (255,), width=6)
    d.rounded_rectangle([13, 13, w - 14, h - 14], 27, outline=GOLD_L + (215,), width=3)
    for x in (30, w - 30):  # fleur di tepi, di luar zona teks (QC s1)
        fleur(d, x, h // 2 + 5, 23, GOLD_L + (255,), GOLD_OLD + (255,))
        d.ellipse([x - 5, 18, x + 5, 28], fill=GOLD_L + (255,))
        d.ellipse([x - 5, h - 28, x + 5, h - 18], fill=GOLD_L + (255,))
    return im

def medallion(base, light, accent, size=256):
    """Medali kaca patri: segmen radial + rim emas + fleur tengah."""
    S = size * SS
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c, R = S // 2, S // 2 - 6 * SS
    cols = [base, light, accent, light]
    for i in range(16):
        d.pieslice([c - R, c - R, c + R, c + R], start=i * 22.5, end=(i + 1) * 22.5,
                   fill=cols[i % 4] + (255,), outline=GOLD_OLD + (255,), width=3 * SS)
    for r_frac, wdt, col in ((0.78, 4, GOLD), (0.52, 3, GOLD_L), (0.30, 4, GOLD)):
        r = R * r_frac
        d.ellipse([c - r, c - r, c + r, c + r], outline=col + (255,), width=wdt * SS)
    d.ellipse([c - R * .30, c - R * .30, c + R * .30, c + R * .30], fill=base + (255,))
    fleur(d, c, c + 14 * SS, 52 * SS, GOLD_L + (255,), GOLD_OLD + (255,))
    for ang in range(0, 360, 30):
        x = c + (R - 12 * SS) * math.cos(math.radians(ang))
        y = c + (R - 12 * SS) * math.sin(math.radians(ang))
        d.ellipse([x - 5 * SS, y - 5 * SS, x + 5 * SS, y + 5 * SS], fill=GOLD_L + (255,))
    d.ellipse([c - R, c - R, c + R, c + R], outline=GOLD_OLD + (255,), width=8 * SS)
    d.ellipse([c - R + 9 * SS, c - R + 9 * SS, c + R - 9 * SS, c + R - 9 * SS],
              outline=GOLD_L + (230,), width=3 * SS)
    return im.resize((size, size), Image.LANCZOS)

def divider(w=640, h=72):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cy = h // 2
    for sgn in (-1, 1):
        x0, x1 = w // 2 + sgn * 52, w // 2 + sgn * (w // 2 - 14)
        d.line([(x0, cy), (x1, cy)], fill=GOLD + (255,), width=4)
        d.line([(x0, cy + 7), (x1 - sgn * 30, cy + 7)], fill=GOLD_L + (180,), width=2)
        for t in (0.35, 0.62, 0.86):
            x = x0 + (x1 - x0) * t
            d.polygon(petal_pts(x, cy, 20, 6, 90 * sgn), fill=GOLD + (255,))
            d.polygon(petal_pts(x, cy, 14, 5, -90 * sgn), fill=GOLD_L + (220,))
        d.ellipse([x1 - 6, cy - 6, x1 + 6, cy + 6], fill=GOLD_L + (255,))
    d.polygon([(w // 2, cy - 30), (w // 2 + 22, cy), (w // 2, cy + 30),
               (w // 2 - 22, cy)], outline=GOLD + (255,), width=3)
    fleur(d, w // 2, cy + 8, 30, GOLD_L + (255,), GOLD_OLD + (255,))
    return im

def corner_only(size=256):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    filigree_corner(d, 14, 14, 225, 1, 1)
    return im

def screen_frame(w=720, h=1280):
    """Bingkai layar transparan: kayu ukir tepi + filigree sudut (overlay)."""
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    wood = tile_fill("tile_kayu_ukir", w, h).convert("RGBA")
    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    md.rectangle([0, 0, w, h], fill=255)
    md.rounded_rectangle([26, 26, w - 27, h - 27], 30, fill=0)
    wood.putalpha(mask)
    im = Image.alpha_composite(im, wood)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([24, 24, w - 25, h - 25], 30, outline=GOLD + (255,), width=5)
    d.rounded_rectangle([34, 34, w - 35, h - 35], 26, outline=GOLD_L + (190,), width=2)
    for (x, y, sx, sy) in ((36, 36, 1, 1), (w - 36, 36, -1, 1),
                           (36, h - 36, 1, -1), (w - 36, h - 36, -1, -1)):
        filigree_corner(d, x, y, 120, sx, sy)
    fleur(d, w // 2, 40, 36, GOLD_L + (255,), GOLD_OLD + (255,))
    fleur(d, w // 2, h - 40, 36, GOLD_L + (255,), GOLD_OLD + (255,))
    return im

def make_new():
    save(panel("tile_damask_teal"), os.path.join(UI9, "panel_damask_teal.png"))
    save(panel("tile_damask_ungu"), os.path.join(UI9, "panel_damask_ungu.png"))
    save(panel("tile_kayu_ukir"), os.path.join(UI9, "panel_kayu_ukir.png"))
    save(panel("tile_perkamen_watermark"), os.path.join(UI9, "panel_perkamen.png"))
    save(button("tile_damask_teal", base=TEAL_D), os.path.join(UI9, "btn_primary_teal.png"))
    save(button("tile_damask_ungu", base=PURPLE_D), os.path.join(UI9, "btn_primary_ungu.png"))
    save(button("tile_tapestry_amber", base=AMBER_D), os.path.join(UI9, "btn_primary_amber.png"))
    save(medallion(TEAL_D, TEAL_L, PURPLE), os.path.join(UI9, "medallion_teal.png"))
    save(medallion(PURPLE_D, PURPLE_L, TEAL), os.path.join(UI9, "medallion_ungu.png"))
    save(medallion(AMBER_D, AMBER_L, PURPLE), os.path.join(UI9, "medallion_amber.png"))
    save(divider(), os.path.join(UI9, "divider_filigree.png"))
    save(corner_only(), os.path.join(UI9, "corner_filigree.png"))
    save(screen_frame(), os.path.join(UI9, "frame_layar_kayu.png"))


def make_cloak():
    """QC v0.9 s1: ikon Jubah Pelindung merah terang di luar palet ->
    hue-remap merah ke amber-cokelat (sewarna jubah canon Heri), disimpan
    di sprites_v8/ agar loader memprioritaskannya atas sprites_v5/."""
    src = os.path.join(ROOT, "assets/sprites_v5/icon_cloak.png")
    im = hue_remap(Image.open(src).convert("RGBA"), RED2AMBER, 0.80, 0.94)
    out = os.path.join(ROOT, "assets/sprites_v8/icon_cloak.png")
    save(im, out)

# --- store v9 -----------------------------------------------------------------
def sprite(path, target_h):
    im = Image.open(path).convert("RGBA")
    return im.resize((round(im.width * target_h / im.height), target_h), Image.LANCZOS)

def make_store():
    # icon: damask teal + medali amber + bust Heri canon berkacamata (existing)
    img = tile_fill("tile_damask_teal", 512, 512).convert("RGBA")
    d = ImageDraw.Draw(img)
    glow = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([46, 16, 466, 436], fill=AMBER_L + (150,))
    img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(20)))
    d = ImageDraw.Draw(img)
    d.ellipse([64, 34, 448, 418], fill=AMBER + (255,), outline=GOLD_L + (255,), width=6)
    d.ellipse([84, 54, 428, 398], fill=AMBER_L + (255,), outline=GOLD_OLD + (255,), width=3)
    for ang in range(0, 360, 30):  # stud emas medali
        x = 256 + 184 * math.cos(math.radians(ang))
        y = 226 + 184 * math.sin(math.radians(ang))
        d.ellipse([x - 6, y - 6, x + 6, y + 6], fill=GOLD_L + (255,))
    heri = Image.open(os.path.join(
        ROOT, "assets/sprites_v8_canon/heri_bust_real.png")).convert("RGBA")
    crop = heri.crop((40, 0, 470, 430))
    face = crop.resize((round(crop.width * 488 / crop.height), 488), Image.LANCZOS)
    img.paste(face, ((512 - face.width) // 2, 512 - 488), face)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([6, 6, 506, 506], 64, outline=GOLD + (255,), width=10)
    d.rounded_rectangle([22, 22, 490, 490], 52, outline=GOLD_L + (210,), width=4)
    for (x, y, sx, sy) in ((30, 30, 1, 1), (482, 30, -1, 1),
                           (30, 482, 1, -1), (482, 482, -1, -1)):
        filigree_corner(d, x, y, 92, sx, sy)
    save(img.convert("RGB"), os.path.join(STORE, "icon-512-v9.png"), colors=256)

    # feature graphic: damask teal + panel perkamen judul + Heri vs Raja Iblis
    img = tile_fill("tile_damask_teal", 1024, 500).convert("RGBA")
    # pita tapestry amber bawah
    strip = tile_fill("tile_tapestry_amber", 1024, 64).convert("RGBA")
    img.paste(strip, (0, 500 - 64))
    d = ImageDraw.Draw(img)
    d.line([(0, 500 - 66), (1024, 500 - 66)], fill=GOLD_L + (255,), width=4)
    # panel perkamen kiri
    parch = tile_fill("tile_perkamen_watermark", 470, 330).convert("RGBA")
    pmask = Image.new("L", (470, 330), 0)
    ImageDraw.Draw(pmask).rounded_rectangle([2, 2, 468, 328], 26, fill=255)
    parch.putalpha(pmask)
    img.paste(parch, (34, 52), parch)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([36, 54, 502, 380], 26, outline=GOLD_OLD + (255,), width=7)
    d.rounded_rectangle([48, 66, 490, 368], 20, outline=GOLD + (200,), width=3)
    for (x, y, sx, sy) in ((56, 74, 1, 1), (482, 74, -1, 1),
                           (56, 360, 1, -1), (482, 360, -1, -1)):
        filigree_corner(d, x, y, 52, sx, sy)
    ink = (52, 34, 16)
    # QC v0.9 s1: "ANTAR PAKET!" menempel border -> auto-fit font judul
    # ke lebar aman x84..456 (border dalam x490, padding >=34px).
    def fit_font(text, size, max_w, serif=True):
        while size > 20 and d.textlength(text, font=font(size, serif)) > max_w:
            size -= 2
        return font(size, serif)
    title_size = 56
    while title_size > 20 and max(
            d.textlength("HERI PORTER", font=font(title_size)),
            d.textlength("ANTAR PAKET!", font=font(title_size))) > 372:
        title_size -= 2
    d.text((84, 94), "HERI PORTER", font=font(title_size), fill=ink)
    d.text((84, 156), "ANTAR PAKET!", font=font(title_size), fill=AMBER_D)
    d.line([(86, 228), (454, 228)], fill=GOLD_OLD + (255,), width=3)
    fleur(d, 264, 240, 26, GOLD_OLD + (255,), AMBER_D + (255,))
    lines = ["Kurir nyata → porter isekai Lv.0",
             "Skill tree + draft 1 dari 3 skill",
             "Kabur dari golem & Raja Iblis!"]
    y = 262
    for ln in lines:
        d.text((92, y), ln, font=fit_font(ln, 22, 360, serif=False),
               fill=(74, 50, 26))
        y += 38
    # bayangan + sprite existing (rasio boss 2,2x Heri dipertahankan)
    for cx, rw in ((600, 130), (872, 290)):
        d.ellipse([cx - rw // 2, 428, cx + rw // 2, 452], fill=(0, 0, 0, 110))
    boss = sprite(os.path.join(ROOT, "assets/sprites_v8/boss.png"), 392)
    img.paste(boss, (1024 - boss.width - 18, 500 - 392 - 44), boss)
    heri2 = sprite(os.path.join(
        ROOT, "assets/sprites_v8_canon/heri_idle_isekai_0.png"), 238)
    img.paste(heri2, (548, 500 - 238 - 48), heri2)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([5, 5, 1019, 495], 26, outline=GOLD + (255,), width=6)
    d.rounded_rectangle([15, 15, 1009, 485], 20, outline=GOLD_L + (170,), width=2)
    save(img.convert("RGB"), os.path.join(STORE, "feature-graphic-1024x500-v9.png"),
         colors=256)

# --- contact sheet ------------------------------------------------------------
def make_sheet():
    W, cell, lab = 1600, 256, 30
    rows = []
    def row(title, items):  # items: (label, PIL image, max_h)
        rows.append((title, items))
    tiles2 = []
    for n in TILES:
        t2 = Image.new("RGB", (512, 512))
        for yy in (0, 256):
            for xx in (0, 256):
                t2.paste(TILES[n], (xx, yy))
        tiles2.append((n.replace("tile_","") + " 2x2",
                       t2.resize((cell, cell), Image.LANCZOS).convert("RGBA")))
    row("TILE SEAMLESS 256 (ditampilkan 2x2, diperkecil)", tiles2)
    def thumb(name, w=cell, h=cell):
        im = Image.open(os.path.join(UI9, name + ".png")).convert("RGBA")
        im.thumbnail((w, h), Image.LANCZOS)
        return (name, im)
    row("VARIAN v8 BERCORAK (nama sama = drop-in)",
        [thumb(n) for n in ("ribbon_teal", "ribbon_ungu", "ribbon_amber",
                            "draft_card_teal", "draft_card_ungu", "draft_card_amber")])
    row("PANEL / NODE / BANNER / HUD",
        [thumb(n) for n in ("panel_parchment", "panel_damask_teal", "panel_damask_ungu",
                            "node_owned", "node_available", "node_locked")])
    row("BUTTON / MEDALLION / ORNAMEN",
        [thumb(n) for n in ("btn_primary_teal", "btn_primary_ungu", "btn_primary_amber",
                            "medallion_teal", "medallion_ungu", "medallion_amber")])
    row("LAINNYA",
        [thumb(n) for n in ("banner_amber", "btn_hex_glow", "hud_panel",
                            "divider_filigree", "corner_filigree", "frame_layar_kayu")])
    icon = Image.open(os.path.join(STORE, "icon-512-v9.png")).convert("RGBA")
    feat = Image.open(os.path.join(STORE, "feature-graphic-1024x500-v9.png")).convert("RGBA")
    row("STORE v9", [("icon-512-v9", icon.resize((cell, cell), Image.LANCZOS)),
                     ("feature-graphic-1024x500-v9",
                      feat.resize((cell * 2 + 16, int((cell * 2 + 16) * 500 / 1024)),
                                  Image.LANCZOS))])

    # perkecil baris yang melebihi lebar sheet
    fitted = []
    for title, items in rows:
        total_w = sum(im.width for _, im in items) + 16 * (len(items) - 1)
        if total_w > W - 56:
            k = (W - 56) / total_w
            items = [(lb, im.resize((max(8, int(im.width * k)),
                                     max(8, int(im.height * k))), Image.LANCZOS))
                     for lb, im in items]
        fitted.append((title, items))
    rows = fitted
    heights = []
    for title, items in rows:
        heights.append(44 + max(im.height for _, im in items) + lab + 14)
    H = 92 + sum(heights) + 16
    sheet = Image.new("RGB", (W, H), (24, 18, 14))
    d = ImageDraw.Draw(sheet)
    d.text((28, 22), "HERI PORTER v0.9 — CORAK MEDIEVAL SATU PALET", font=font(34),
           fill=CREAM)
    d.text((28, 62), "teal • amber-oranye • ungu • emas tua • krem perkamen   "
                     "|   assets/ui_v9/ + store/*-v9", font=font(21, serif=False),
           fill=GOLD_L)
    # swatch palet
    x = W - 28 - 8 * 46
    for col in (TEAL_D, TEAL_L, PURPLE, PURPLE_L, AMBER, AMBER_L, GOLD, CREAM):
        d.rounded_rectangle([x, 24, x + 38, 62], 8, fill=col, outline=GOLD_L, width=2)
        x += 46
    y = 92
    checker = Image.new("RGB", (16, 16), (70, 64, 58))
    ImageDraw.Draw(checker).rectangle([0, 0, 8, 8], fill=(92, 86, 78))
    ImageDraw.Draw(checker).rectangle([8, 8, 16, 16], fill=(92, 86, 78))
    for (title, items), rh in zip(rows, heights):
        d.text((28, y + 8), title, font=font(22, serif=False), fill=GOLD_L)
        x = 28
        for label, im in items:
            bg = Image.new("RGB", (im.width, im.height), (70, 64, 58))
            for yy in range(0, im.height, 16):
                for xx in range(0, im.width, 16):
                    bg.paste(checker, (xx, yy))
            bg.paste(im, (0, 0), im)
            sheet.paste(bg, (x, y + 44))
            d.rectangle([x, y + 44, x + im.width - 1, y + 44 + im.height - 1],
                        outline=(120, 100, 60), width=1)
            d.text((x + 2, y + 44 + im.height + 5), label,
                   font=font(16, serif=False), fill=CREAM)
            x += im.width + 16
        y += rh
    path = os.path.join(PREV, "preview-v09-01-corak-sheet.png")
    sheet.save(path, optimize=True)
    print(f"{os.path.relpath(path, ROOT):58s} {sheet.size} "
          f"{os.path.getsize(path)/1024:.1f}KB")

if __name__ == "__main__":
    make_tiles()
    make_variants()
    make_new()
    make_cloak()
    make_store()
    make_sheet()
    total = sum(kb for _, _, kb in report)
    print(f"\n{len(report)} aset ui_v9+store, total {total:.0f}KB ({total/1024:.2f}MB)")
