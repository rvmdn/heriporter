#!/usr/bin/env python3
"""Ukur proporsi Heri canon vs chibi v3 -> JSON + overlay template + sheet perbandingan.

Metode (jujur, dua lapis):
1. Programatik murni: alpha bbox (alpha>32), span alpha per baris landmark,
   ketebalan outline tepi gelap, rasio lebar/tinggi siluet.
2. Landmark anatomis (chin/mata/bahu/belt/hip/knee/ankle): dibaca pada grid
   overlay 32px dari sprite ternormalisasi tinggi=640, lalu dicatat di tabel
   LANDMARKS di bawah agar hasil dapat direproduksi & diaudit. Masker kulit
   HSV dipakai sebagai cross-check posisi chin (lebar run kulit runtuh di
   bawah rahang), bukan sebagai penentu tunggal karena kostum tan/emas dan
   janggut/helm mengontaminasi masker.

Normalisasi: tinggi badan = puncak kepala (rambut/helm) ke telapak kaki = 640.
Untuk Prajurit puncak alpha adalah ujung tombak, jadi head_top=68 (puncak helm)
dan semua nilai diskalakan ulang dari sana. Prop yang menjulang di atas kepala
tidak boleh ikut menentukan skala badan.
"""
import json
import statistics
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
FONTB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

# landmark dalam koordinat bbox ternormalisasi tinggi bbox=640 (y dari atas bbox).
# head_top: y puncak kepala di dalam bbox (0 kecuali Prajurit: ujung tombak).
LANDMARKS = {
    "Heri (canon)": dict(
        file="assets/sprites_v8_canon/heri_front_isekai.png",
        head_top=0, chin=188, eye=140, face_w=134, hair_w=205,
        shoulder=240, belt=346, hip=376, knee=504, ankle=584),
    "Laras": dict(
        file="assets/karakter_hidup/chibi-party-healer-laras.png",
        head_top=0, chin=192, eye=138, face_w=112, hair_w=220,
        shoulder=232, belt=330, hip=368, knee=504, ankle=588),
    "Taji": dict(
        file="assets/karakter_hidup/chibi-party-scout-taji.png",
        head_top=0, chin=204, eye=158, face_w=105, hair_w=205,
        shoulder=228, belt=368, hip=400, knee=505, ankle=585),
    "Bram": dict(
        file="assets/karakter_hidup/chibi-party-heavy-bram.png",
        head_top=0, chin=248, eye=176, face_w=180, hair_w=205,
        shoulder=268, belt=392, hip=428, knee=522, ankle=580),
    "Prajurit": dict(
        file="assets/karakter_hidup/chibi-prajurit-loyal.png",
        head_top=68, chin=224, eye=188, face_w=108, hair_w=156,
        shoulder=252, belt=348, hip=384, knee=492, ankle=572),
    "Penyabot": dict(
        file="assets/karakter_hidup/chibi-perwira-penyabot.png",
        head_top=0, chin=238, eye=172, face_w=160, hair_w=200,
        shoulder=262, belt=410, hip=442, knee=532, ankle=600),
    "Rovan": dict(
        file="assets/karakter_hidup/chibi-bos15-rovan.png",
        head_top=0, chin=198, eye=140, face_w=140, hair_w=190,
        shoulder=228, belt=332, hip=368, knee=500, ankle=580),
}


def alpha_bbox(pil):
    a = np.array(pil)[:, :, 3] > 32
    ys, xs = np.where(a)
    return a, (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)


def measure(name, spec):
    pil = Image.open(ROOT / spec["file"]).convert("RGBA")
    im = np.array(pil).astype(int)
    a, (x0, y0, x1, y1) = alpha_bbox(pil)
    H, W = y1 - y0, x1 - x0
    s = 640 / H
    # renormalisasi ke tinggi badan (puncak kepala -> kaki = 640)
    f = 640 / (640 - spec["head_top"])
    rel = lambda y: round((y - spec["head_top"]) * f, 1)
    m = {
        "file": spec["file"], "canvas": list(pil.size),
        "alpha_bbox": [int(x0), int(y0), int(x1), int(y1)],
        "bbox_w": int(W), "bbox_h": int(H),
        "silhouette_w_over_h": round(W / H, 3),
        "head_h": rel(spec["chin"]), "head_pct": round(rel(spec["chin"]) / 6.4, 1),
        "eye_y": rel(spec["eye"]), "chin_y": rel(spec["chin"]),
        "face_w": round(spec["face_w"] * f, 1),
        "hair_w": round(spec["hair_w"] * f, 1),
        "shoulder_y": rel(spec["shoulder"]), "belt_y": rel(spec["belt"]),
        "hip_y": rel(spec["hip"]), "knee_y": rel(spec["knee"]),
        "ankle_y": rel(spec["ankle"]),
        "torso_chin_to_hip": round(rel(spec["hip"]) - rel(spec["chin"]), 1),
        "leg_hip_to_sole": round(640 - rel(spec["hip"]), 1),
    }
    if name.startswith("Heri"):
        lum = im[:, :, :3].mean(2)
        spans = {}
        for yn in [48, 80, 112, 140, 188, 240, 346, 376, 504, 584]:
            yy = y0 + int(yn / s)
            ax = np.where(a[yy])[0]
            spans[yn] = [round((ax.min() - x0) * s), round((ax.max() - x0) * s)]
        m["alpha_span_at_y"] = spans
        th = []
        for yy in range(y0, y1):
            ax = np.where(a[yy])[0]
            if len(ax) < 20:
                continue
            for edge, step in [(ax.min(), 1), (ax.max(), -1)]:
                c, x = 0, edge
                while 0 <= x < im.shape[1] and a[yy, x] and lum[yy, x] < 80 and c < 15:
                    c += 1
                    x += step
                if c:
                    th.append(c * s)
        th = np.array(th)
        m["outline_dark_edge_px"] = {
            "median": round(float(np.median(th)), 1),
            "p25": round(float(np.percentile(th, 25)), 1),
            "p75": round(float(np.percentile(th, 75)), 1),
            "row_coverage": round(len(th) / (2 * H), 2),
        }
        m["alpha_fill_ratio"] = round(float(a[y0:y1, x0:x1].mean()), 3)
    return m


def body_crop(spec, target_h):
    """Crop dari puncak kepala ke kaki, resize ke target_h."""
    pil = Image.open(ROOT / spec["file"]).convert("RGBA")
    a, (x0, y0, x1, y1) = alpha_bbox(pil)
    s = 640 / (y1 - y0)
    top = y0 + int(spec["head_top"] / s)
    crop = pil.crop((x0, top, x1, y1))
    w = round(crop.width * target_h / crop.height)
    return crop.resize((w, target_h), Image.LANCZOS)


def make_overlay(results):
    spec = LANDMARKS["Heri (canon)"]
    sprite = body_crop(spec, 640)  # lebar ~360, pusat badan x~188
    cx = 210 + 188
    img = Image.new("RGBA", (1060, 720), (246, 244, 240, 255))
    d = ImageDraw.Draw(img)
    f13 = ImageFont.truetype(FONT, 14)
    f13b = ImageFont.truetype(FONTB, 15)
    # grid 32px
    for y in range(0, 641, 32):
        d.line([(200, 40 + y), (590, 40 + y)], fill=(200, 200, 205), width=1)
        d.text((160, 40 + y - 8), str(y), fill=(120, 120, 130), font=f13)
    img.alpha_composite(sprite, (210, 40))
    d = ImageDraw.Draw(img)
    landmarks = [
        (0, "puncak rambut 0"), (10, "puncak tengkorak 10"),
        (104, "hairline 104"), (140, "mata 140"), (168, "mulut 168"),
        (188, "chin 188"), (240, "bahu 240"), (346, "belt 346"),
        (376, "hip 376"), (448, "crotch 448"), (504, "knee 504"),
        (584, "ankle 584"), (640, "telapak 640"),
    ]
    for y, label in landmarks:
        d.line([(200, 40 + y), (640, 40 + y)], fill=(220, 40, 40), width=2)
        ly = 40 + y - 8
        if y == 0:
            ly -= 6
        elif y == 10:
            ly += 8
        d.text((650, ly), label, fill=(180, 30, 30), font=f13b)
    # skeleton kanonis (x relatif pusat badan)
    bones = {
        "root": (0, 640), "hips": (0, 376), "spine": (0, 300),
        "chest": (0, 244), "neck": (0, 216), "head": (0, 196),
        "sh_L": (-78, 240), "el_L": (-92, 332), "wr_L": (-90, 396),
        "sh_R": (78, 240), "el_R": (92, 332), "wr_R": (90, 396),
        "th_L": (-40, 376), "kn_L": (-54, 504), "an_L": (-55, 584),
        "th_R": (40, 376), "kn_R": (54, 504), "an_R": (55, 584),
    }
    links = [("hips", "spine"), ("spine", "chest"), ("chest", "neck"),
             ("neck", "head"), ("chest", "sh_L"), ("sh_L", "el_L"),
             ("el_L", "wr_L"), ("chest", "sh_R"), ("sh_R", "el_R"),
             ("el_R", "wr_R"), ("hips", "th_L"), ("th_L", "kn_L"),
             ("kn_L", "an_L"), ("hips", "th_R"), ("th_R", "kn_R"),
             ("kn_R", "an_R")]
    P = {k: (cx + x, 40 + y) for k, (x, y) in bones.items()}
    for a_, b_ in links:
        d.line([P[a_], P[b_]], fill=(0, 160, 220), width=4)
    for k, (x, y) in P.items():
        r = 7 if k in ("hips", "head") else 5
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 200, 0),
                  outline=(60, 60, 60), width=2)
    d.line([(cx, 40), (cx, 680)], fill=(0, 160, 220), width=1)
    d.text((210, 8), "Template skeleton manusia v4 - di atas Heri canon (tinggi badan = 640)",
           fill=(30, 30, 30), font=f13b)
    d.text((560, 690), "garis merah = landmark, biru/kuning = bone kanonis",
           fill=(90, 90, 90), font=f13)
    img.save(OUT / "template-overlay-heri.png")


def make_sheet(results):
    target_h, top, label_h = 560, 70, 90
    tiles = []
    for name, spec in LANDMARKS.items():
        tiles.append((name, body_crop(spec, target_h)))
    W = sum(t.width + 16 for _, t in tiles) + 16
    img = Image.new("RGBA", (W, top + target_h + label_h), (246, 244, 240, 255))
    d = ImageDraw.Draw(img)
    f14 = ImageFont.truetype(FONT, 15)
    f14b = ImageFont.truetype(FONTB, 16)
    x = 16
    for name, tile in tiles:
        m = results[name]
        chin_y = top + m["chin_y"] / 640 * target_h
        eye_y = top + m["eye_y"] / 640 * target_h
        hip_y = top + m["hip_y"] / 640 * target_h
        # pita kepala
        d.rectangle([x, top, x + tile.width, chin_y], fill=(255, 210, 205, 255))
        img.alpha_composite(tile, (x, top))
        d = ImageDraw.Draw(img)
        for yy, col in [(chin_y, (220, 40, 40)), (eye_y, (40, 80, 220)),
                        (hip_y, (30, 150, 60))]:
            d.line([(x - 4, yy), (x + tile.width + 4, yy)], fill=col, width=2)
        d.text((x, 12), name, fill=(20, 20, 20), font=f14b)
        d.text((x, 34), f"kepala {m['head_pct']:.1f}%", fill=(180, 30, 30), font=f14)
        ly = top + target_h + 8
        d.text((x, ly), f"mata y{m['eye_y']:.0f}  hip y{m['hip_y']:.0f}",
               fill=(60, 60, 60), font=f14)
        d.text((x, ly + 22), f"wajah w{m['face_w']:.0f}  kaki {m['leg_hip_to_sole']:.0f}",
               fill=(60, 60, 60), font=f14)
        x += tile.width + 16
    d.text((16, top + target_h + 52),
           "Semua diskalakan tinggi badan (puncak kepala->kaki) sama. Pita merah muda = tinggi kepala, "
           "garis merah = chin, biru = mata, hijau = hip. Prajurit: ujung tombak di atas helm dipotong dari skala.",
           fill=(90, 90, 90), font=f14)
    img.save(OUT / "perbandingan-proporsi-v3.png")


def main():
    results = {name: measure(name, spec) for name, spec in LANDMARKS.items()}
    chibi = [v for k, v in results.items() if not k.startswith("Heri")]
    for key in ["head_pct", "eye_y", "hip_y", "face_w", "leg_hip_to_sole"]:
        vals = [c[key] for c in chibi]
        results["_drift_chibi_v3_" + key] = {
            "min": min(vals), "max": max(vals),
            "range": round(max(vals) - min(vals), 1),
            "stdev": round(statistics.pstdev(vals), 1),
        }
    (OUT / "measurements.json").write_text(json.dumps(results, indent=2))
    make_overlay(results)
    make_sheet(results)
    for name, m in results.items():
        if name.startswith("_"):
            print(name, m)
        else:
            print(f"{name:14s} head {m['head_h']:6.1f} ({m['head_pct']:.1f}%) "
                  f"eye {m['eye_y']:6.1f} face_w {m['face_w']:6.1f} "
                  f"shoulder {m['shoulder_y']:6.1f} belt {m['belt_y']:6.1f} "
                  f"hip {m['hip_y']:6.1f} knee {m['knee_y']:6.1f} "
                  f"ankle {m['ankle_y']:6.1f} leg {m['leg_hip_to_sole']:.0f} "
                  f"W/H {m['silhouette_w_over_h']}")


if __name__ == "__main__":
    main()
