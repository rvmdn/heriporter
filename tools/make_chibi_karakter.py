#!/usr/bin/env python3
"""Sprite chibi transparan per karakter utama -> assets/sprites_chibi_karakter/.

Sumber desain: sheet chibi existing di concepts/ (desain sama persis portrait,
§1.8 CODEX) dipotong latarnya dengan rembg isnet-anime; pemimpin bumi dari
concepts/chibi-pemimpin-bumi.png (latar magenta, chroma-key seperti
make_sprites_v5.py). Heri TIDAK dibuat ulang: sprite in-game existing
assets/sprites_v8_canon/heri_front_*.png adalah patokan skala (bbox 634px).

Skala relatif terhadap Heri=1,0 (chart §1.8 diterapkan ke tinggi sprite):
dewasa ~0,95-1,0, anak 0,65, raja/pemimpin pendek-gemuk 0,88.
Penjaga gerbang: tinggi total termasuk tombak 1,14 agar badan ~1,05.

Butuh rembg:  U2NET_HOME=~/workspace/.tools/u2net \
  ~/workspace/.tools/rembg-venv/bin/python tools/make_chibi_karakter.py
Preview checkerboard+jalan: previews/preview-karakter-chibi-transparan.png
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage
from rembg import remove, new_session

BASE = os.path.expanduser("~/workspace/projects/heri-porter-game")
OUT = os.path.join(BASE, "assets/sprites_chibi_karakter")
os.makedirs(OUT, exist_ok=True)
HERI_H = 634  # bbox heri_front_isekai.png

# sheet -> [(nama sprite, skala vs Heri)] urut kiri->kanan
SHEETS = {
    "chibi-trio-desa": [("wanita-desa", 0.95), ("anak-desa", 0.65),
                        ("penjaga-gerbang", 1.14)],
    "chibi-keluarga-bumi": [("kakak-bumi", 0.95), ("keponakan-bumi", 0.65),
                            ("kakak-ipar-bumi", 1.0)],
    "chibi-raja-isekai": [("raja-isekai", 0.88)],
    "chibi-ratu-isekai": [("ratu-isekai", 0.95)],
    "chibi-heroine-putri": [("heroine-putri", 0.95)],
    "chibi-istri-muda-raja": [("istri-muda-raja", 0.90)],
}
# sisa lantai/medali di bawah sepatu heroine (alpha menyentuh tepi bawah)
CLIP_BOTTOM = {"chibi-heroine-putri": 992}
# Karakter grup saling menyentuh di sheet (rambut/lengan), jadi komponen
# alpha menyatu. Garis potong manual (poliline x,y) di celah antar karakter,
# diverifikasi dari mask sheet; piksel di kiri garis = karakter kiri.
CUT_LINES = {
    "chibi-trio-desa": [
        [(520, 0), (505, 500), (515, 700), (520, 1024)],   # wanita | anak
        [(885, 0), (880, 450), (875, 650), (880, 1024)],   # anak | penjaga
    ],
    "chibi-keluarga-bumi": [
        # mengikuti siluet kiri rambut keponakan (karakter depan utuh)
        [(615, 0), (605, 280), (545, 380), (508, 520), (522, 680),
         (555, 820), (560, 1024)],
        [(965, 0), (960, 500), (965, 750), (965, 1024)],
    ],
}


def chroma_magenta(path):
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    key = np.minimum(r, b) - g
    alpha = np.clip((200.0 - key) / (200.0 - 55.0), 0.0, 1.0)
    out = rgb.copy()
    spill = np.clip(key - 25.0, 0.0, None) * (alpha < 0.99)
    out[..., 0] = np.clip(r - spill, 0, 255)
    out[..., 2] = np.clip(b - spill, 0, 255)
    return Image.fromarray(
        np.clip(np.dstack([out, alpha * 255]), 0, 255).astype(np.uint8), "RGBA")


def split_components(rgba, n_expected, cut_lines=None):
    """Pisah karakter: wilayah garis potong manual bila ada, selain itu
    komponen alpha besar urut kiri->kanan. Serpihan jauh dibuang."""
    arr = np.asarray(rgba).astype(np.float32)
    mask = arr[..., 3] > 127
    h, w = mask.shape
    if cut_lines:
        region = np.zeros((h, w), np.int32)
        xs_grid = np.arange(w)[None, :]
        for line in cut_lines:
            bx = np.interp(np.arange(h), [p[1] for p in line], [p[0] for p in line])
            region += (xs_grid >= bx[:, None])
        region_masks = [mask & (region == i) for i in range(n_expected)]
    else:
        lab, n = ndimage.label(mask)
        areas = ndimage.sum(mask, lab, range(1, n + 1))
        cents = ndimage.center_of_mass(mask, lab, range(1, n + 1))
        big = sorted([i for i in range(n) if areas[i] > 0.01 * mask.size],
                     key=lambda i: cents[i][1])
        assert len(big) == n_expected, \
            f"komponen besar {len(big)} != {n_expected} (areas={sorted(areas, reverse=True)[:8]})"
        region_masks = [lab == (i + 1) for i in big]
    crops = []
    for rm in region_masks:
        # hanya komponen terbesar wilayah ini (+serpihan menempel dekat)
        lab, n = ndimage.label(rm)
        areas = ndimage.sum(rm, lab, range(1, n + 1))
        main = int(np.argmax(areas)) + 1
        keep = lab == main  # serpihan lepas (helai rambut tetangga) dibuang
        ys, xs = np.where(keep)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        crop = arr[y0:y1, x0:x1].copy()
        crop[..., 3] = np.where(keep[y0:y1, x0:x1], crop[..., 3], 0)
        crops.append(crop)
    return crops


def finalize(crop, target_h):
    """Trim, despill teal di tepi semi-transparan, resize premultiplied, pad 8."""
    a = crop[..., 3]
    ys, xs = np.where(a > 8)
    crop = crop[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
    # alpha rembg biner + fringe halo latar: erosi 2px lalu feather
    m = ndimage.binary_erosion(crop[..., 3] > 127, iterations=2)
    crop[..., 3] = np.clip(ndimage.gaussian_filter(m.astype(np.float32), 1.1), 0, 1) * 255
    r, g, b = crop[..., 0], crop[..., 1], crop[..., 2]
    semi = crop[..., 3] < 250
    spill = np.clip(np.minimum(g, b) - r - 18, 0, None) * semi
    crop[..., 1] = np.clip(g - spill * 0.6, 0, 255)
    crop[..., 2] = np.clip(b - spill * 0.6, 0, 255)
    arr = crop.copy()
    arr[..., :3] *= arr[..., 3:4] / 255.0
    pm = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    w, h = pm.size
    nw = max(1, round(w * target_h / h))
    pm = pm.resize((nw, target_h), Image.LANCZOS)
    arr = np.asarray(pm).astype(np.float32)
    alpha = arr[..., 3:4]
    arr[..., :3] = np.where(alpha > 0, arr[..., :3] * 255.0 / np.maximum(alpha, 1), 0)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    padded = Image.new("RGBA", (nw + 16, target_h + 16), (0, 0, 0, 0))
    padded.paste(img, (8, 8))
    return padded


# Helai rambut karakter tetangga yang menyatu tipis ke komponen utama
# (koordinat sprite final, diverifikasi grid full-size): nolkan alpha di kotak.
CLEAN_BOXES = {
    "keponakan-bumi": [(0, 0, 44, 148), (44, 0, 58, 55), (44, 55, 52, 105), (52, 0, 70, 62)],
    "kakak-ipar-bumi": [(0, 268, 22, 375)],
}


def clean_sprite(name, img):
    if name not in CLEAN_BOXES:
        return img
    arr = np.asarray(img).copy()
    for x0, y0, x1, y1 in CLEAN_BOXES[name]:
        arr[y0:y1, x0:x1, 3] = 0
    return Image.fromarray(arr, "RGBA")


def main():
    sess = new_session("isnet-anime")
    made = []  # (nama, skala, path)
    for sheet, chars in SHEETS.items():
        im = Image.open(os.path.join(BASE, "concepts", sheet + ".png")).convert("RGB")
        cut = remove(im, session=sess, post_process_mask=True)
        if sheet in CLIP_BOTTOM:
            arr = np.asarray(cut).copy()
            arr[CLIP_BOTTOM[sheet]:, :, 3] = 0
            cut = Image.fromarray(arr, "RGBA")
        crops = split_components(cut, len(chars), CUT_LINES.get(sheet))
        for (name, scale), crop in zip(chars, crops):
            img = clean_sprite(name, finalize(crop, round(HERI_H * scale)))
            path = os.path.join(OUT, name + ".png")
            img.save(path)
            made.append((name, scale, path))
            print(name, img.size, "skala", scale)
    # pemimpin bumi: chroma magenta
    cut = chroma_magenta(os.path.join(BASE, "concepts/chibi-pemimpin-bumi.png"))
    crop = split_components(cut, 1)[0]
    img = finalize(crop, round(HERI_H * 0.88))
    path = os.path.join(OUT, "pemimpin-bumi.png")
    img.save(path)
    made.append(("pemimpin-bumi", 0.88, path))
    print("pemimpin-bumi", img.size, "skala 0.88")
    preview(made)


def preview(made):
    """Sheet bukti transparansi: separuh checkerboard, separuh jalan isekai,
    semua karakter sejajar tanah sesuai skala + Heri existing sebagai patokan."""
    order = ["wanita-desa", "anak-desa", "penjaga-gerbang", "kakak-bumi",
             "keponakan-bumi", "kakak-ipar-bumi", "pemimpin-bumi",
             "raja-isekai", "ratu-isekai", "heroine-putri", "istri-muda-raja"]
    by_name = {n: (s, p) for n, s, p in made}
    sprites = [("heri-isekai (existing)", 1.0,
                os.path.join(BASE, "assets/sprites_v8_canon/heri_front_isekai.png"))]
    sprites += [(n, by_name[n][0], by_name[n][1]) for n in order]
    cols, rows, cw, chh = 6, 2, 430, 900
    W, H = cols * cw, rows * chh + 70
    yy, xx = np.mgrid[0:H, 0:W]
    m = ((xx // 28) + (yy // 28)) % 2 == 0
    chk = np.zeros((H, W, 3), np.uint8)
    chk[m] = [205, 205, 205]
    chk[~m] = [130, 130, 130]
    canvas = Image.fromarray(chk)
    # separuh bawah: jalan tanah isekai (tile existing bila ada)
    tile_p = os.path.join(BASE, "assets/bg_v8/isekai_path_texture.png")
    if os.path.exists(tile_p):
        tile = Image.open(tile_p).convert("RGB")
        road = Image.new("RGB", (W, H // 2))
        for ty in range(0, H // 2, tile.height):
            for tx in range(0, W, tile.width):
                road.paste(tile, (tx, ty))
        canvas.paste(road, (0, H // 2))
    d = ImageDraw.Draw(canvas)
    try:
        font = ImageFont.truetype(
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 30)
        small = ImageFont.truetype(
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 24)
    except OSError:
        font = small = ImageFont.load_default()
    d.rectangle([0, 0, W, 62], fill=(20, 34, 40))
    d.text((18, 14), "Chibi transparan karakter utama — atas: checkerboard, "
           "bawah: jalan isekai (skala vs Heri=1,0)", fill=(255, 220, 130), font=font)
    for i, (name, scale, path) in enumerate(sprites):
        im = Image.open(path).convert("RGBA")
        # tampilkan pada skala sprite asli (1:1), kaki sejajar per baris
        cell_x, cell_y = (i % cols) * cw, 70 + (i // cols) * chh
        ground = cell_y + chh - 64
        x = cell_x + (cw - im.width) // 2
        y = ground - im.height
        # bayangan kontak lembut di preview saja (bukan di sprite)
        sh = Image.new("RGBA", (im.width, 36), (0, 0, 0, 0))
        ImageDraw.Draw(sh).ellipse([10, 4, im.width - 10, 32], fill=(0, 0, 0, 70))
        canvas.paste(sh, (x, ground - 20), sh)
        canvas.paste(im, (x, y), im)
        label = f"{name}  x{scale:.2f}"
        tw = d.textlength(label, font=small)
        d.rectangle([cell_x + (cw - tw) / 2 - 8, ground + 12,
                     cell_x + (cw + tw) / 2 + 8, ground + 48], fill=(20, 34, 40))
        d.text((cell_x + (cw - tw) / 2, ground + 16), label,
               fill=(255, 255, 255), font=small)
    out = os.path.join(BASE, "previews/preview-karakter-chibi-transparan.png")
    canvas.save(out)
    print("preview", out, canvas.size)


if __name__ == "__main__":
    main()
