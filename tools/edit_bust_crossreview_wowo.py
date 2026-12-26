#!/usr/bin/env python3
"""Edit lokal tindak lanjut cross-review Wowo (docs/CUTSCENE-CROSSREVIEW.md).

1. bust-clone-raja-iblis-retak: inti segel diperbesar (tekstur asli diskala),
   glow dikurangi (highlight dikompresi + ring gelap), retak garis gelap
   tebal menembus lingkaran segel agar terbaca di 158px dan 79px.
2. bust-kapten-pasukan-penyabot: plume ungu dihapus (terbaca gumpalan bulu
   di ukuran dialog); selempang ungu + emblem matahari emas tetap penanda
   faksi. Area plume diisi patch latar damask cermin dari sisi kiri.

Asli sebelum edit disimpan di assets/cutscene_v13/_raw/pre-crossreview-*.
Idempoten: selalu mulai dari backup asli bila ada.
Jalankan dari root proyek: python3 tools/edit_bust_crossreview_wowo.py
"""
import math
import os
import shutil

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = os.path.join(ROOT, "assets/cutscene_v13")
RAW = os.path.join(A, "_raw")


def source(name):
    """Path sumber: backup asli bila sudah ada (agar edit tidak menumpuk)."""
    backup = os.path.join(RAW, f"pre-crossreview-{name}")
    if not os.path.exists(backup):
        shutil.copyfile(os.path.join(A, name), backup)
    return backup


def tapered_line(draw, points, width_start, width_end, fill):
    n = len(points) - 1
    for i in range(n):
        w = width_start + (width_end - width_start) * (i / max(n - 1, 1))
        draw.line([points[i], points[i + 1]], fill=fill, width=max(int(round(w)), 1))
        r = w / 2
        x, y = points[i]
        draw.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def edit_clone():
    name = "bust-clone-raja-iblis-retak.png"
    im = Image.open(source(name)).convert("RGB")
    cx, cy = 380, 514  # pusat inti segel (inspeksi grid)

    # Perbesar inti: crop tekstur asli diskala 1.24x, highlight dikompresi
    # (glow dikurangi) dan saturasi diturunkan sedikit.
    half = 118
    core = im.crop((cx - half, cy - half, cx + half, cy + half))
    core = core.resize((int(half * 2 * 1.24), int(half * 2 * 1.24)), Image.LANCZOS)
    core = ImageEnhance.Brightness(core).enhance(0.88)
    core = ImageEnhance.Color(core).enhance(0.92)
    core = core.point(lambda v: int(v * 0.82) if v > 200 else v)

    mask = Image.new("L", core.size, 0)
    md = ImageDraw.Draw(mask)
    md.ellipse([6, 6, core.width - 6, core.height - 6], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(10))
    im.paste(core, (cx - core.width // 2, cy - core.height // 2), mask)

    overlay = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)

    # Ring gelap di sekeliling inti: memadamkan halo glow agar retak kontras.
    for r, alpha in ((150, 70), (140, 90), (131, 110)):
        d.ellipse([cx - r, cy - r, cx + r, cy + r],
                  outline=(26, 6, 34, alpha), width=9)
    # Cincin segel ditegaskan gelap agar lingkaran terbaca di ukuran kecil.
    d.ellipse([cx - 96, cy - 96, cx + 96, cy + 96],
              outline=(74, 12, 10, 235), width=8)
    d.ellipse([cx - 70, cy - 70, cx + 70, cy + 70],
              outline=(96, 20, 8, 200), width=5)
    # Tanda rune kasar di cincin luar (bukan huruf terbaca).
    for i in range(18):
        ang = i * math.tau / 18 + 0.12
        x1, y1 = cx + 82 * math.cos(ang), cy + 82 * math.sin(ang)
        x2, y2 = cx + 92 * math.cos(ang), cy + 92 * math.sin(ang)
        d.line([(x1, y1), (x2, y2)], fill=(60, 10, 8, 220), width=5)

    # Retak utama gelap tebal menembus seluruh inti + cabang pendek di
    # dalam cakram. Jitter rapat + taper agar tidak terbaca vektor/stik.
    dark = (26, 5, 16, 248)
    main = [(344, 424), (356, 448), (342, 466), (358, 486), (374, 502),
            (362, 522), (378, 542), (366, 560), (392, 580), (386, 602),
            (404, 626)]
    # Tepi serpih terang tipis di sisi kanan retak utama (kedalaman).
    tapered_line(d, [(x + 8, y) for x, y in main], 3, 2, (255, 150, 60, 170))
    tapered_line(d, main, 15, 10, dark)
    tapered_line(d, [(374, 502), (344, 494), (322, 502), (300, 490)], 10, 4, dark)
    tapered_line(d, [(378, 542), (408, 534), (432, 548), (458, 544)], 10, 4, dark)
    tapered_line(d, [(356, 448), (388, 436), (416, 442)], 8, 4, dark)
    tapered_line(d, [(392, 580), (372, 600), (378, 624)], 8, 4, dark)
    # Serpih kecil segitiga di sepanjang retak utama.
    for x, y, s in ((350, 470, 13), (382, 518, 15), (372, 556, 12), (398, 592, 11)):
        d.polygon([(x, y), (x + s, y + s // 2), (x + 2, y + s)], fill=dark)
    # Pusat inti pecah: titik gelap di tengah agar "retak" terbaca di 79px.
    d.ellipse([cx - 12, cy - 12, cx + 12, cy + 12], fill=dark)

    # Bercak bara di dalam retak agar bidang gelap tidak rata vektor.
    import random
    rng = random.Random(11)
    for (x1, y1), (x2, y2) in zip(main, main[1:]):
        for _ in range(14):
            t = rng.random()
            x = x1 + (x2 - x1) * t + rng.uniform(-4, 4)
            y = y1 + (y2 - y1) * t + rng.uniform(-4, 4)
            r = rng.uniform(0.8, 2.2)
            d.ellipse([x - r, y - r, x + r, y + r],
                      fill=(255, rng.randint(90, 150), 40, rng.randint(90, 180)))

    overlay = overlay.filter(ImageFilter.GaussianBlur(0.7))
    im = Image.alpha_composite(im.convert("RGBA"), overlay).convert("RGB")
    im.save(os.path.join(A, name))
    print("clone selesai")


def edit_kapten():
    name = "bust-kapten-pasukan-penyabot.png"
    im = Image.open(source(name)).convert("RGB")

    # Patch latar damask dari sisi kiri, dicerminkan (bingkai emas kiri
    # menjadi bingkai kanan), diskala menutup area plume x440-640 y292-512.
    patch = im.crop((8, 84, 182, 308)).transpose(Image.FLIP_LEFT_RIGHT)
    patch = patch.resize((204, 224), Image.LANCZOS)
    patch = ImageEnhance.Brightness(patch).enhance(0.97)

    # Mask area plume + kenop helm; jaga pauldron kiri, kubah helm bawah,
    # dan filigree emas sudut kanan bawah.
    mask = Image.new("L", im.size, 0)
    md = ImageDraw.Draw(mask)
    md.polygon([
        (452, 292), (640, 292), (640, 452), (612, 462), (596, 486),
        (578, 500), (540, 492), (505, 478), (472, 482), (458, 462),
        (448, 420), (444, 360),
    ], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(5))
    im.paste(patch, (438, 290), mask.crop((438, 290, 438 + 204, 290 + 224)))

    # Sisa serat ungu di sela filigree kanan bawah digelapkan ke teal tua.
    px = im.load()
    for y in range(440, 530):
        for x in range(560, 640):
            r, g, b = px[x, y]
            if b > 55 and r > 35 and g < 85 and b > g + 25:
                px[x, y] = (int(r * 0.35), int(g * 0.8 + 18), int(b * 0.55))

    im.save(os.path.join(A, name))
    print("kapten selesai")


if __name__ == "__main__":
    edit_clone()
    edit_kapten()
