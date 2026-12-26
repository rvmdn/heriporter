#!/usr/bin/env python3
"""Strip bukti animasi: siklus lari Heri, boss, obstacle, dan evolusi
skill gerak Dash -> Teleportasi, draft, perfect dodge, musuh baru, dari render Godot nyata
(Xvfb), dipotong dan disusun dengan label frame."""
import os
import shutil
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


def strip(shots, crop, labels, title, out_name, out_dir="screenshots"):
    frames = []
    with tempfile.TemporaryDirectory() as td:
        for i, shot in enumerate(shots):
            path = os.path.join(td, f"{shot}.png")
            capture(shot, path)
            c = crop[i] if isinstance(crop, list) else crop
            frames.append(Image.open(path).crop(c))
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
    out = os.path.join(ROOT, out_dir, out_name)
    img.save(out)
    print("wrote", out, img.size)


def main():
    strip([f"animheri{i}" for i in range(6)], (110, 790, 610, 1105),
          ["lurus 0", "lurus 1", "lurus 3", "lurus 4", "dash", "hit"],
          "Heri canon — lari LURUS dari belakang + dash + hit", "anim-heri-run-strip.png")
    # Koreksi pengguna: lurus default 6 frame + nyamping kanan + mirror kiri
    strip([f"runstraight{i}" for i in range(6)] + ["runright", "runleft"],
          [(180, 750, 540, 1130)] * 6 + [(240, 750, 600, 1130), (120, 750, 480, 1130)],
          [f"lurus {i}" for i in range(6)] + ["pindah KANAN", "pindah KIRI (mirror)"],
          "Heri canon v0.8 — lari lurus ke depan, nyamping hanya pindah lajur",
          "preview-v08-21-lari-lurus.png", out_dir="previews")
    strip([f"animboss{i}" for i in range(6)], (60, 290, 660, 700),
          ["idle", "idle", "telegraph", "kena segel", "fase 2", "fase 2 tele"],
          "Raja Iblis part v8 — idle / telegraph / hit / fase 2",
          "anim-boss-strip.png")
    strip([f"animobs{i}" for i in range(4)], (60, 500, 660, 820),
          ["F1", "F2", "F3", "F4"],
          "Slime + goblin part v8 — gerak sendi", "anim-obstacle-strip.png")
    # Evolusi skill gerak: Dash awal -> sebelum blink -> blink
    # (portal asal+afterimage, portal tujuan) -> sesudah.
    strip([f"teleport{i}" for i in range(4)], (40, 600, 720, 1280),
          ["Dash (awal)", "sebelum blink", "blink: 2 portal terpisah",
           "sesudah: terlewati"],
          "Skill gerak berevolusi: Dash -> Teleportasi (node Lv.5)",
          "anim-teleport-strip.png")
    strip([f"draft{i}" for i in range(3)], (0, 40, 720, 1020),
          ["penawaran 3 akar", "kartu terpilih", "sesudah ambil: Siap"],
          "Draft naik level v0.7: pilih 1 dari 3 kartu skill",
          "anim-draft-strip.png")
    strip([f"perfect{i}" for i in range(3)], (40, 560, 720, 1280),
          ["serigala mendekat", "keluar zona bahaya", "slow-mo + EXP"],
          "Nyaris sempurna v0.7: EXP menghindar + slow-mo",
          "anim-perfect-strip.png")
    strip([f"enemy{i}" for i in range(4)], (40, 440, 720, 900),
          ["frame 1", "frame 2", "telegraph serigala", "telegraph bandit"],
          "Serigala + bandit part v8 + telegraph",
          "anim-enemy-strip.png")
    strip([f"late{i}" for i in range(4)], (0, 380, 720, 1120),
          ["idle/napas", "bergerak", "cast + telegraph sapuan", "sapuan tombak"],
          "Musuh jenjang akhir part v8: golem + penyihir + pengawal",
          "anim-enemy-late-strip.png")


if __name__ == "__main__":
    main()
