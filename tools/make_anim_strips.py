#!/usr/bin/env python3
"""Strip bukti animasi: 6 frame siklus lari Heri + 6 frame boss dari
render Godot nyata (Xvfb), dipotong dan disusun dengan label frame."""
import os
import subprocess
import tempfile

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get(
    "GODOT",
    os.path.expanduser(
        "~/workspace/toolchains/godot-4.8/Godot_v4.8-stable_linux.x86_64"))


def font(size):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf"):
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def capture(shot, out):
    subprocess.run(
        ["xvfb-run", "-a", GODOT, "--path", ROOT, "--resolution",
         "720x1280", "--", "--shot=" + shot, "--out=" + out],
        check=True, capture_output=True, text=True)


def strip(shots, crop, labels, title, out_name):
    frames = []
    with tempfile.TemporaryDirectory() as td:
        for i, shot in enumerate(shots):
            path = os.path.join(td, f"{shot}.png")
            capture(shot, path)
            frames.append(Image.open(path).crop(crop))
    fw, fh = frames[0].size
    img = Image.new("RGB", (fw * len(frames), fh + 92), (24, 20, 28))
    d = ImageDraw.Draw(img)
    d.text((16, 10), title, font=font(30), fill=(246, 236, 218))
    for i, frame in enumerate(frames):
        img.paste(frame, (i * fw, 92))
        d.rectangle([i * fw, 92, (i + 1) * fw - 1, 92 + fh - 1],
                    outline=(246, 236, 218), width=2)
        d.text((i * fw + 12, 52), labels[i], font=font(24),
               fill=(255, 205, 92))
    out = os.path.join(ROOT, "screenshots", out_name)
    img.save(out)
    print("wrote", out, img.size)


def main():
    strip([f"animheri{i}" for i in range(6)], (160, 800, 560, 1095),
          [f"F{i + 1}" for i in range(6)],
          "Heri isekai — siklus lari per bagian + syal oranye berkibar (6 fase)", "anim-heri-run-strip.png")
    strip([f"animboss{i}" for i in range(6)], (110, 288, 610, 668),
          ["F1 idle", "F2 idle", "F3 idle", "F4 idle",
           "F5 telegraph", "F6 kena segel"],
          "Raja Iblis — idle / telegraph / kena segel",
          "anim-boss-strip.png")


if __name__ == "__main__":
    main()
