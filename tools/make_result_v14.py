#!/usr/bin/env python3
"""result_v14: potong sheet adegan 3 panel + paket 3 state (chroma-key).

Sumber mentah di assets/result_v14/_raw/ (generate media.image_gen).
Keluaran:
  adegan-bapak.png / adegan-ibu.png / adegan-isekai-party.png  720x900
    (portrait 4:5, muat panel hasil 624x760; tangan kosong di tengah,
     paket ditukar sebagai overlay transparan di anchor manifest)
  paket-rusak.png (bintang 1-2) / paket-agak-rusak.png (3-4) /
  paket-mulus.png (5)  512x512 transparan, bbox terpusat sama
  manifest.json (anchor overlay per adegan, koordinat file 720x900)
  previews/preview-result-adeegan.png (sheet QC)
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets/result_v14/_raw"
OUT = ROOT / "assets/result_v14"
SCENE_SHEET = RAW / "media-generation-create-one-wide-image-divided-0-74f3f3d1-e2db-423e-829a-a31ff12100b5.webp"
PAKET_SHEET = RAW / "media-generation-create-one-wide-image-with-exa-0-a93460d5-f845-4cd4-9c96-4bb89443fdeb.webp"

SCENES = ["adegan-bapak", "adegan-ibu", "adegan-isekai-party"]
PAKET = ["paket-rusak", "paket-agak-rusak", "paket-mulus"]
# Anchor overlay paket per adegan (pusat paket + lebar tampil, px file 720x900).
# Ditentukan dari posisi tangan kosong di sheet; diverifikasi di preview komposit.
ANCHORS = {
    "adegan-bapak": {"paket_center": [372, 640], "paket_width": 300},
    "adegan-ibu": {"paket_center": [372, 640], "paket_width": 300},
    "adegan-isekai-party": {"paket_center": [420, 652], "paket_width": 288},
}


def chroma_key(im: Image.Image) -> Image.Image:
    """Green-screen -> alpha + despill (cap kanal hijau di piksel tepi)."""
    a = np.asarray(im.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    excess = g - np.maximum(r, b)  # >0 hanya di area hijau
    alpha = np.clip(1.0 - (excess - 12.0) / 70.0, 0.0, 1.0)
    # despill: hijau tidak boleh melebihi kanal terbesar lain + margin kecil
    g2 = np.minimum(g, np.maximum(r, b) + 6.0)
    out = np.dstack([r, g2, b, alpha * 255.0]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def normalize_paket(im: Image.Image, canvas=512, target_w=440) -> Image.Image:
    bbox = im.getchannel("A").point(lambda v: 255 if v > 16 else 0).getbbox()
    crop = im.crop(bbox)
    scale = target_w / crop.width
    crop = crop.resize((target_w, round(crop.height * scale)), Image.LANCZOS)
    out = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    out.alpha_composite(crop, ((canvas - crop.width) // 2, (canvas - crop.height) // 2))
    return out


def composite(scene: Image.Image, paket: Image.Image, anchor: dict) -> Image.Image:
    w = anchor["paket_width"]
    p = paket.resize((w, w), Image.LANCZOS)
    cx, cy = anchor["paket_center"]
    out = scene.convert("RGBA").copy()
    out.alpha_composite(p, (cx - w // 2, cy - w // 2))
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    sheet = Image.open(SCENE_SHEET).convert("RGB")  # 1920x800, 3 panel 640x800
    scenes = {}
    for i, name in enumerate(SCENES):
        # inset 4px membuang garis divider antar-panel
        panel = sheet.crop((i * 640 + 4, 0, (i + 1) * 640 - 4, 800))
        panel = panel.resize((720, 900), Image.LANCZOS)
        panel.save(OUT / f"{name}.png", optimize=True)
        scenes[name] = panel
        print(name, panel.size)

    psheet = Image.open(PAKET_SHEET).convert("RGB")  # 1920x640, 3 sprite 640x640
    pakets = {}
    for i, name in enumerate(PAKET):
        sprite = normalize_paket(chroma_key(psheet.crop((i * 640, 0, (i + 1) * 640, 640))))
        sprite.save(OUT / f"{name}.png", optimize=True)
        pakets[name] = sprite
        alpha = np.asarray(sprite.getchannel("A"))
        print(name, sprite.size, "alpha>16:", int((alpha > 16).sum()),
              "sudut alpha:", [int(alpha[y, x]) for y, x in [(0, 0), (0, 511), (511, 0), (511, 511)]])

    manifest = {
        "scene_size": [720, 900],
        "paket_size": [512, 512],
        "paket_states": {
            "paket-rusak": "bintang 1-2",
            "paket-agak-rusak": "bintang 3-4",
            "paket-mulus": "bintang 5",
        },
        "anchors": ANCHORS,
        "note": "Gambar paket di atas adegan: skala paket_width, pusat di paket_center "
                "(koordinat file adegan 720x900). Adegan tanpa paket terbakar; "
                "tangan kosong membingkai slot paket.",
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")

    # ---- preview sheet QC ----
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 30)
    font_s = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 24)
    combos = [("adegan-bapak", "paket-rusak", "Bapak + rusak (1-2★)"),
              ("adegan-ibu", "paket-mulus", "Ibu + mulus (5★)"),
              ("adegan-isekai-party", "paket-agak-rusak", "Party isekai + agak rusak (3-4★)")]
    cw, ch = 480, 600
    sheet_out = Image.new("RGB", (cw * 3 + 40, ch + 520), (24, 34, 38))
    d = ImageDraw.Draw(sheet_out)
    d.text((20, 14), "result_v14 — adegan serah terima hasil (paket overlay transparan, bisa ditukar)",
           font=font_s, fill=(245, 230, 200))
    for i, (scene, paket, label) in enumerate(combos):
        img = composite(scenes[scene], pakets[paket], ANCHORS[scene]).convert("RGB")
        img = img.resize((cw, ch), Image.LANCZOS)
        x = 10 + i * (cw + 10)
        sheet_out.paste(img, (x, 56))
        d.text((x + 4, 56 + ch + 8), label, font=font_s, fill=(245, 230, 200))
    # baris paket transparan di atas checker
    labels = ["paket-rusak\nbintang 1-2", "paket-agak-rusak\nbintang 3-4", "paket-mulus\nbintang 5"]
    for i, name in enumerate(PAKET):
        x = 10 + i * (cw + 10)
        y = 56 + ch + 52
        for yy in range(y, y + 300, 25):
            for xx in range(x, x + cw, 25):
                c = (200, 200, 200) if ((xx - x) // 25 + (yy - y) // 25) % 2 else (140, 140, 140)
                d.rectangle([xx, yy, xx + 24, yy + 24], fill=c)
        p = pakets[name].resize((300, 300), Image.LANCZOS)
        sheet_out.paste(p, (x + (cw - 300) // 2, y), p)
        d.multiline_text((x + cw // 2, y + 308), labels[i], font=font,
                         fill=(245, 230, 200), anchor="ma", align="center")
    prev = ROOT / "previews/preview-result-adeegan.png"
    sheet_out.save(prev, optimize=True)
    print("preview", prev, sheet_out.size)


if __name__ == "__main__":
    main()
