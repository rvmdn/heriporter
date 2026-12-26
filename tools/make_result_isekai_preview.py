#!/usr/bin/env python3
"""Preview layer adegan hasil isekai: breakdown + gabungan bintang 1/3/5.

Replika komposit Python dari pose/anchor yang sama dengan
_build_result_isekai_layers di scripts/main.gd (frame 720x900,
kaki y=852, skala karakter 0.98, Heri x=190, Laras mirror x=530,
paket pusat (360,530) lebar 245, upper_arm_l -16deg/lower -14deg
Godot = +16/+14 CCW di PIL (ujung jari glove di tepi bawah paket)). Bukti render engine: shot
--shot=result_isekai{1,3,5} di previews/result-isekai-layer/.
Output: previews/result-isekai-layer/layer-breakdown.png dan
sheet-gabungan-135.png. Jalankan dari root proyek.
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "previews/result-isekai-layer"
OUT.mkdir(parents=True, exist_ok=True)
FEET, SCALE, HX, LX = 852, 0.98, 190, 530
PAKET_CENTER, PAKET_W = (360, 530), 245
UPPER_DEG, LOWER_DEG = 16, 14  # CCW PIL = rotasi bone Godot negatif


def part(char, name):
    return Image.open(ROOT / f"assets/skeleton_v4/{char}/{name}.png").convert("RGBA")


def rot(im, pivot, deg):
    return im.rotate(deg, resample=Image.BICUBIC, center=pivot)


def arm_pose(char, lower_only=False):
    arm = part(char, "arm_l")
    canvas = Image.new("RGBA", (512, 640), (0, 0, 0, 0))
    lower = Image.new("RGBA", (512, 640), (0, 0, 0, 0))
    lower.alpha_composite(arm.crop((0, 315, 512, 640)), (0, 315))
    lower = rot(lower, (361, 315), LOWER_DEG)
    if not lower_only:
        canvas.alpha_composite(arm.crop((0, 0, 512, 315)), (0, 0))
    canvas.alpha_composite(lower)
    return rot(canvas, (344, 212), UPPER_DEG)


def char_layer(char, mirror=False, lower_arm_only=False):
    if lower_arm_only:
        c = arm_pose(char, lower_only=True)
    else:
        c = Image.new("RGBA", (512, 640), (0, 0, 0, 0))
        for name in ["leg_r", "leg_l", "arm_r", "torso", "head"]:
            c.alpha_composite(part(char, name))
        c.alpha_composite(arm_pose(char))
    return c.transpose(Image.FLIP_LEFT_RIGHT) if mirror else c


def place(frame, layer, cx):
    s = layer.resize((round(512 * SCALE), round(640 * SCALE)), Image.LANCZOS)
    frame.alpha_composite(s, (round(cx - 256 * SCALE), round(FEET - 640 * SCALE)))


def shadows(frame):
    sh = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(sh)
    for cx in (HX, LX):
        d.ellipse([cx - 105, FEET - 26, cx + 105, FEET + 16], fill=(30, 18, 8, 110))
    frame.alpha_composite(sh)


def paket_layer(state):
    p = Image.open(
        ROOT / f"assets/result_v14/layer-isekai/paket-isekai-{state}.png"
    ).convert("RGBA")
    return p.resize((PAKET_W, PAKET_W), Image.LANCZOS)


def combined(state):
    frame = Image.open(
        ROOT / "assets/result_v14/layer-isekai/bg-guild.png"
    ).convert("RGBA")
    shadows(frame)
    place(frame, char_layer("heri"), HX)
    place(frame, char_layer("laras", mirror=True), LX)
    frame.alpha_composite(
        paket_layer(state),
        (PAKET_CENTER[0] - PAKET_W // 2, PAKET_CENTER[1] - PAKET_W // 2),
    )
    place(frame, char_layer("heri", lower_arm_only=True), HX)
    place(frame, char_layer("laras", mirror=True, lower_arm_only=True), LX)
    return frame


def font(size):
    for path in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default()


def labeled(img, text, w=360, h=450):
    cell = Image.new("RGB", (w, h + 34), (24, 20, 28))
    cell.paste(img.resize((w, h), Image.LANCZOS).convert("RGB"), (0, 34))
    ImageDraw.Draw(cell).text((10, 8), text, fill=(255, 225, 160), font=font(17))
    return cell


def main():
    # --- breakdown: tiap layer sendiri di atas checker ---
    checker = Image.new("RGBA", (720, 900), (200, 200, 200, 255))
    d = ImageDraw.Draw(checker)
    for y in range(0, 900, 45):
        for x in range(0, 720, 45):
            if (x // 45 + y // 45) % 2:
                d.rectangle([x, y, x + 45, y + 45], fill=(150, 150, 150, 255))

    def on_checker(draw_fn):
        f = checker.copy()
        draw_fn(f)
        return f

    bg = Image.open(ROOT / "assets/result_v14/layer-isekai/bg-guild.png").convert("RGBA")
    cells = [
        labeled(bg, "1 BG guild (terpisah)"),
        labeled(on_checker(lambda f: place(f, char_layer("heri"), HX)),
                "2 Skeleton Heri porter"),
        labeled(on_checker(lambda f: place(f, char_layer("laras", mirror=True), LX)),
                "3 Skeleton Laras penerima"),
        labeled(on_checker(lambda f: f.alpha_composite(
            paket_layer("mulus"),
            (PAKET_CENTER[0] - PAKET_W // 2, PAKET_CENTER[1] - PAKET_W // 2))),
            "4 Paket kain/kayu/segel"),
        labeled(on_checker(lambda f: (
            place(f, char_layer("heri", lower_arm_only=True), HX),
            place(f, char_layer("laras", mirror=True, lower_arm_only=True), LX))),
            "5 Lengan bawah di atas paket"),
        labeled(combined("mulus"), "6 Gabungan (UI Godot terpisah)"),
    ]
    sheet = Image.new("RGB", (360 * 3, 484 * 2), (24, 20, 28))
    for i, cell in enumerate(cells):
        sheet.paste(cell, ((i % 3) * 360, (i // 3) * 484))
    sheet.save(OUT / "layer-breakdown.png")
    print("layer-breakdown.png", sheet.size)

    # --- gabungan bintang 1/3/5 ---
    cells = [
        labeled(combined("rusak"), "Bintang 1 - rusak", 480, 600),
        labeled(combined("agak-rusak"), "Bintang 3 - agak rusak", 480, 600),
        labeled(combined("mulus"), "Bintang 5 - mulus", 480, 600),
    ]
    sheet = Image.new("RGB", (480 * 3, 634), (24, 20, 28))
    for i, cell in enumerate(cells):
        sheet.paste(cell, (i * 480, 0))
    sheet.save(OUT / "sheet-gabungan-135.png")
    print("sheet-gabungan-135.png", sheet.size)


if __name__ == "__main__":
    main()
