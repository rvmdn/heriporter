#!/usr/bin/env python3
"""Redraw chibi karakter §1.8 (siklus QC Bahlul 2026-12-26, rata-rata 80,2).

8 chibi gagal gate digambar ulang ke bahasa anime cel bersih yang lolos
(wanita-desa/anak-desa/heroine + bandit), portrait raja/ratu/pemimpin ikut
digambar ulang karena portraitnya sumber karikatur realistis. Sheet mentah
latar magenta di concepts/_karakter_raw_redraw/; script ini chroma-key,
defringe/despill, skala vs Heri=1,0 (bbox 634px), padding tepat 8px,
menimpa path yang sama, crop portrait 1024x1280, dan regenerasi preview
dengan layout yang tidak memotong (sel dihitung dari sprite terbesar,
baris bumi/isekai terpisah latarnya).

Jalan: python3 tools/make_chibi_karakter_redraw.py
"""
import glob
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game")
RAW = os.path.join(BASE, "concepts/_karakter_raw_redraw")
OUT = os.path.join(BASE, "assets/sprites_chibi_karakter")
HERI_H = 634


def raw(tag):
    hits = glob.glob(os.path.join(RAW, f"*{tag}*.webp"))
    assert len(hits) == 1, (tag, hits)
    return hits[0]


# sheet -> [(nama, skala vs Heri)] urut kiri->kanan; penjaga: skala BADAN
# 1,05, tinggi total dihitung dari rasio tombak di sheet.
SHEETS = {
    "5ac923e8": [("kakak-bumi", 0.95)],                    # +keponakan/ipar lama, diganti round2
    "e49d9224": [("istri-muda-raja", 0.90)],
    "60502dbf": [("keponakan-bumi", 0.65), ("kakak-ipar-bumi", 1.0)],
    "7c47fa1a": [("penjaga-gerbang", 1.05)],               # badan; istri lama di kanan dibuang
    "ba6899bf": [("ratu-isekai", 0.95)],                   # tengah; raja/pemimpin lama dibuang
    "51f51a5e": [("raja-isekai", 0.88), ("pemimpin-bumi", 0.88)],
}
# indeks komponen (kiri->kanan) yang diambil per sheet
TAKE = {"5ac923e8": [0], "7c47fa1a": [0], "ba6899bf": [1]}


def chroma_magenta(path):
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    key = np.minimum(r, b) - g
    alpha = np.clip((190.0 - key) / (190.0 - 45.0), 0.0, 1.0)
    out = rgb.copy()
    spill = np.clip(key - 20.0, 0.0, None) * (alpha < 0.99)
    out[..., 0] = np.clip(r - spill, 0, 255)
    out[..., 2] = np.clip(b - spill, 0, 255)
    return np.dstack([out, alpha * 255])


def components(arr, n_expected):
    mask = arr[..., 3] > 127
    lab, n = ndimage.label(mask)
    areas = ndimage.sum(mask, lab, range(1, n + 1))
    cents = ndimage.center_of_mass(mask, lab, range(1, n + 1))
    big = sorted([i for i in range(n) if areas[i] > 0.008 * mask.size],
                 key=lambda i: cents[i][1])
    assert len(big) >= n_expected, (len(big), sorted(areas, reverse=True)[:8])
    crops = []
    for i in big:
        keep = lab == (i + 1)
        ys, xs = np.where(keep)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        crop = arr[y0:y1, x0:x1].copy()
        crop[..., 3] = np.where(keep[y0:y1, x0:x1], crop[..., 3], 0)
        crops.append(crop)
    return crops


def finalize(crop, target_h):
    """Defringe (erosi+feather), despill magenta di tepi, resize
    premultiplied, padding tepat 8px semua sisi."""
    a = crop[..., 3]
    ys, xs = np.where(a > 8)
    crop = crop[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
    m = ndimage.binary_erosion(crop[..., 3] > 127, iterations=2)
    # komponen serpihan lepas dibuang: hanya komponen terbesar
    lab, n = ndimage.label(m)
    if n > 1:
        areas = ndimage.sum(m, lab, range(1, n + 1))
        m = lab == (int(np.argmax(areas)) + 1)
    crop[..., 3] = np.clip(
        ndimage.gaussian_filter(m.astype(np.float32), 1.0), 0, 1) * 255
    r, g, b = crop[..., 0], crop[..., 1], crop[..., 2]
    semi = crop[..., 3] < 250
    spill = np.clip(np.minimum(r, b) - g - 15, 0, None) * semi
    crop[..., 0] = np.clip(r - spill, 0, 255)
    crop[..., 2] = np.clip(b - spill, 0, 255)
    arr = crop.copy()
    arr[..., :3] *= arr[..., 3:4] / 255.0
    pm = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    w, h = pm.size
    nw = max(1, round(w * target_h / h))
    pm = pm.resize((nw, target_h), Image.LANCZOS)
    arr = np.asarray(pm).astype(np.float32)
    alpha = arr[..., 3:4]
    arr[..., :3] = np.where(alpha > 0,
                            arr[..., :3] * 255.0 / np.maximum(alpha, 1), 0)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    # trim ulang sesudah defringe agar padding bbox tepat 8px semua sisi
    bbox = img.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    img = img.crop(bbox)
    padded = Image.new("RGBA", (img.width + 16, img.height + 16), (0, 0, 0, 0))
    padded.paste(img, (8, 8))
    return padded


def guard_total_h(crop):
    """Tinggi total agar badan penjaga = 1,05xHeri: kepala mulai di baris
    pertama yang lebar mask-nya > 18% lebar maksimum (di atas itu tombak)."""
    mask = crop[..., 3] > 127
    widths = mask.sum(axis=1)
    head_y = int(np.argmax(widths > 0.18 * widths.max()))
    body_frac = (crop.shape[0] - head_y) / crop.shape[0]
    total = round(HERI_H * 1.05 / body_frac)
    print(f"penjaga: head_y={head_y}/{crop.shape[0]} body_frac={body_frac:.3f} "
          f"total_h={total} (x{total / HERI_H:.2f} incl tombak)")
    return total


def make_chibi():
    made = {}
    for tag, chars in SHEETS.items():
        crops = components(chroma_magenta(raw(tag)), len(chars))
        take = TAKE.get(tag, list(range(len(chars))))
        for (name, scale), idx in zip(chars, take):
            crop = crops[idx]
            target = guard_total_h(crop) if name == "penjaga-gerbang" \
                else round(HERI_H * scale)
            img = finalize(crop, target)
            path = os.path.join(OUT, name + ".png")
            img.save(path)
            made[name] = (scale, path)
            print(name, img.size, "skala", scale)
    return made


def crop_panels(path, n):
    """Pisah panel portrait: kolom gelap/terang polos antar panel dicari
    dari variansi kolom; fallback bagi rata."""
    im = Image.open(path).convert("RGB")
    arr = np.asarray(im).astype(np.float32)
    colstd = arr.std(axis=(0, 2))
    # panel = rentang kolom bervariansi tinggi
    active = colstd > 18
    runs, s = [], None
    for x, v in enumerate(active):
        if v and s is None:
            s = x
        if not v and s is not None:
            if x - s > im.width * 0.15:
                runs.append((s, x))
            s = None
    if s is not None and im.width - s > im.width * 0.15:
        runs.append((s, im.width))
    if len(runs) != n:
        # celah antar panel sempit: potong di kolom variansi terendah
        # dekat posisi pecahan yang diharapkan
        x_lo, x_hi = runs[0][0], runs[-1][1]
        smooth = np.convolve(colstd, np.ones(9) / 9, mode="same")
        cuts = []
        for k in range(1, n):
            expect = x_lo + (x_hi - x_lo) * k // n
            lo, hi = expect - im.width // 10, expect + im.width // 10
            cuts.append(lo + int(np.argmin(smooth[lo:hi])))
        bounds = [x_lo] + cuts + [x_hi]
        runs = [(bounds[i], bounds[i + 1]) for i in range(n)]
    rowstd = arr.std(axis=(1, 2))
    ys = np.where(rowstd > 18)[0]
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    panels = []
    for x0, x1 in runs:
        panels.append(im.crop((x0, y0, x1, y1)))
    return panels


def fill_1024x1280(panel):
    tw, th = 1024, 1280
    scale = max(tw / panel.width, th / panel.height)
    nw, nh = round(panel.width * scale), round(panel.height * scale)
    im = panel.resize((nw, nh), Image.LANCZOS)
    x, y = (nw - tw) // 2, (nh - th) // 2
    return im.crop((x, y, x + tw, y + th))


def make_portraits():
    # ratu dari sheet 3 panel round1 (tengah), raja+pemimpin round2 anime
    p3 = crop_panels(raw("60d649c4"), 3)
    p2 = crop_panels(raw("b4b123d3"), 2)
    jobs = {"portrait-raja-isekai.png": p2[0],
            "portrait-ratu-isekai.png": p3[1],
            "portrait-pemimpin-bumi.png": p2[1]}
    for name, panel in jobs.items():
        out = fill_1024x1280(panel)
        out.save(os.path.join(BASE, "concepts", name))
        print(name, out.size, "dari panel", panel.size)


def font(sz):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, sz)
    return ImageFont.load_default()


def preview():
    """Dua baris dunia terpisah; sel selebar sprite terlebar + margin,
    sprite tidak pernah terpotong. Skala tampil seragam 0,92."""
    rows = [
        ("ISEKAI — checkerboard (transparansi) / skala vs Heri=1,0",
         [("heri-isekai (existing)", 1.0,
           "assets/sprites_v8_canon/heri_front_isekai.png"),
          ("wanita-desa", 0.95, "assets/sprites_chibi_karakter/wanita-desa.png"),
          ("anak-desa", 0.65, "assets/sprites_chibi_karakter/anak-desa.png"),
          ("penjaga-gerbang (badan)", 1.05,
           "assets/sprites_chibi_karakter/penjaga-gerbang.png"),
          ("raja-isekai", 0.88, "assets/sprites_chibi_karakter/raja-isekai.png"),
          ("ratu-isekai", 0.95, "assets/sprites_chibi_karakter/ratu-isekai.png"),
          ("heroine-putri", 0.95,
           "assets/sprites_chibi_karakter/heroine-putri.png"),
          ("istri-muda-raja", 0.90,
           "assets/sprites_chibi_karakter/istri-muda-raja.png")],
         "checker"),
        ("BUMI — latar jalan kota sore (bukan isekai)",
         [("heri-bumi (existing)", 1.0,
           "assets/sprites_v8_canon/heri_front_real.png"),
          ("kakak-bumi", 0.95, "assets/sprites_chibi_karakter/kakak-bumi.png"),
          ("keponakan-bumi", 0.65,
           "assets/sprites_chibi_karakter/keponakan-bumi.png"),
          ("kakak-ipar-bumi", 1.0,
           "assets/sprites_chibi_karakter/kakak-ipar-bumi.png"),
          ("pemimpin-bumi", 0.88,
           "assets/sprites_chibi_karakter/pemimpin-bumi.png")],
         "earth"),
    ]
    S = 0.92
    loaded = []
    for title, items, bg in rows:
        sprites = []
        for name, scale, rel in items:
            im = Image.open(os.path.join(BASE, rel)).convert("RGBA")
            im = im.resize((round(im.width * S), round(im.height * S)),
                           Image.LANCZOS)
            sprites.append((name, scale, im))
        loaded.append((title, sprites, bg))
    cell_w = max(im.width for _, sp, _ in loaded for _, _, im in sp) + 48
    cols = max(len(sp) for _, sp, _ in loaded)
    W = cols * cell_w
    title_h, label_h = 54, 44
    row_h = [title_h + max(im.height for _, _, im in sp) + label_h + 24
             for _, sp, _ in loaded]
    H = sum(row_h)
    canvas = Image.new("RGB", (W, H), (24, 34, 38))
    d = ImageDraw.Draw(canvas)
    y = 0
    for (title, sprites, bg), rh in zip(loaded, row_h):
        # latar baris
        if bg == "checker":
            yy, xx = np.mgrid[0:rh, 0:W]
            m = ((xx // 28) + (yy // 28)) % 2 == 0
            chk = np.zeros((rh, W, 3), np.uint8)
            chk[m] = [205, 205, 205]
            chk[~m] = [130, 130, 130]
            canvas.paste(Image.fromarray(chk), (0, y))
        else:
            grad = np.zeros((rh, W, 3), np.uint8)
            for i in range(rh):
                t = i / rh
                grad[i, :] = [int(70 + 60 * t), int(62 + 42 * t),
                              int(58 + 30 * t)]  # aspal sore hangat
            canvas.paste(Image.fromarray(grad), (0, y))
        d.rectangle([0, y, W, y + title_h], fill=(16, 42, 48))
        d.text((24, y + 14), "Chibi transparan karakter utama — " + title,
               font=font(27), fill=(255, 214, 120))
        ground = y + rh - label_h - 12
        for i, (name, scale, im) in enumerate(sprites):
            cx = i * cell_w + cell_w // 2
            x = cx - im.width // 2
            assert 0 <= x and x + im.width <= W, (name, x, im.width, W)
            shadow = Image.new("RGBA", (im.width * 2 // 3, 22), (0, 0, 0, 0))
            ImageDraw.Draw(shadow).ellipse(
                [0, 0, shadow.width - 1, shadow.height - 1],
                fill=(0, 0, 0, 90))
            canvas.paste(shadow, (cx - shadow.width // 2, ground - 10),
                         shadow)
            canvas.paste(im, (x, ground - im.height), im)
            label = f"{name}  x{scale:.2f}".replace(".", ",")
            tw = d.textlength(label, font=font(24))
            d.rectangle([cx - tw / 2 - 10, ground + 14,
                         cx + tw / 2 + 10, ground + 14 + 34],
                        fill=(16, 42, 48))
            d.text((cx - tw / 2, ground + 18), label,
                   font=font(24), fill=(255, 255, 255))
        y += rh
    out = os.path.join(BASE, "previews/preview-karakter-chibi-transparan.png")
    canvas.save(out)
    print("preview", canvas.size, out)


if __name__ == "__main__":
    make_chibi()
    make_portraits()
    preview()
