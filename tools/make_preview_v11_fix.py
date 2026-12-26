#!/usr/bin/env python3
"""Preview v11 fix QC siklus 1: regenerasi 01-06 dari screenshot
nyata terbaru + preview-v11-07-fix-qc.png. Label selalu di bar
di ATAS panel, tidak menimpa HUD (temuan QC v0.11 s1). Strip 06
berurutan 0-1-2-3 (bertahan -> portal -> perang -> gunung)."""
import os
import shutil

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
FONT = os.path.join(ROOT, "assets/fonts/LiberationSerif-Bold.ttf")
BG = (18, 12, 30)


def font(size):
    return ImageFont.truetype(FONT, size)


def labeled(panels, title, out, panel_w=540):
    """panels: [(label, path)] berjajar, label di bar atas panel."""
    imgs = []
    for label, path in panels:
        im = Image.open(path).convert("RGB")
        im = im.resize((panel_w, int(im.height * panel_w / im.width)),
                       Image.LANCZOS)
        imgs.append((label, im))
    ph = max(im.height for _, im in imgs)
    canvas = Image.new("RGB", (panel_w * len(imgs), ph + 118), BG)
    d = ImageDraw.Draw(canvas)
    d.text((18, 12), title, font=font(34), fill=(255, 240, 205))
    for i, (label, im) in enumerate(imgs):
        x = i * panel_w
        d.rectangle([x, 62, x + panel_w, 112], fill=(34, 22, 54))
        d.text((x + 14, 70), label, font=font(29),
               fill=(255, 214, 130))
        canvas.paste(im, (x, 118))
    canvas.save(os.path.join(ROOT, out))
    print(out, canvas.size)


def main():
    shots = {
        "boss": "screenshots/v11-boss.png",
        "portal": "screenshots/v11-bossportal.png",
        "war": "screenshots/v11-bosswar.png",
        "mountain": "screenshots/v11-bossmountain.png",
        "golem": "screenshots/v11-midbossloan.png",
    }
    for src, dst in [(shots["portal"],
                      "previews/preview-v11-01-portal-pasukan.png"),
                     (shots["war"],
                      "previews/preview-v11-02-perang-latar.png"),
                     (shots["mountain"],
                      "previews/preview-v11-03-gunung.png"),
                     (shots["golem"],
                      "previews/preview-v11-04-golem-telegraph-ikon.png")]:
        shutil.copy(os.path.join(ROOT, src), os.path.join(ROOT, dst))
        print(dst)
    # 05 store: icon + feature, label di bar atas (bukan overlay)
    icon = Image.open(os.path.join(
        ROOT, "store/icon-512-v11.png")).convert("RGB")
    feat = Image.open(os.path.join(
        ROOT, "store/feature-graphic-1024x500-v11.png")).convert("RGB")
    canvas = Image.new("RGB", (1024, 62 + 512 + 62 + 500), BG)
    d = ImageDraw.Draw(canvas)
    d.rectangle([0, 0, 1024, 62], fill=(34, 22, 54))
    d.text((16, 12), "Icon 512 v11 (latar sederhana, fix QC s1)",
           font=font(32), fill=(255, 214, 130))
    canvas.paste(icon, (0, 62))
    # icon 48dp apa adanya + perbesaran nearest untuk audit
    small = icon.resize((48, 48), Image.LANCZOS)
    canvas.paste(small, (560, 110))
    canvas.paste(small.resize((192, 192), Image.NEAREST), (560, 190))
    d.text((560, 72), "48dp:", font=font(28), fill=(255, 240, 205))
    d.text((560, 392), "48dp x4: wajah+kacamata",
           font=font(26), fill=(255, 240, 205))
    y = 62 + 512
    d.rectangle([0, y, 1024, y + 62], fill=(34, 22, 54))
    d.text((16, y + 12), "Feature graphic 1024x500 v11 (fix QC s1)",
           font=font(32), fill=(255, 214, 130))
    canvas.paste(feat, (0, y + 62))
    canvas.save(os.path.join(ROOT, "previews/preview-v11-05-store.png"))
    print("previews/preview-v11-05-store.png", canvas.size)
    # 06 strip ending berurutan 0-1-2-3
    labeled([("0 Bertahan, meter terisi", shots["boss"]),
             ("1 Portal + pasukan tiba", shots["portal"]),
             ("2 Perang latar", shots["war"]),
             ("3 Gunung menindih", shots["mountain"])],
            "Ending hybrid v0.11 fix QC s1: bertahan -> portal "
            "-> perang -> gunung",
            "previews/preview-v11-06-ending-strip.png")
    # 07 bukti fix QC siklus 1
    labeled([("Portal: kaki utuh dalam frame",
              shots["portal"]),
             ("Gunung: alas feather+puing",
              shots["mountain"]),
             ("Golem: arc + halo charge",
              shots["golem"]),
             ("Store: icon + feature",
              "previews/preview-v11-05-store.png")],
            "Fix QC v0.11 siklus 1 (gate 85,4) — bukti visual",
            "previews/preview-v11-07-fix-qc.png")


if __name__ == "__main__":
    main()
