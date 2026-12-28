#!/usr/bin/env python3
"""Potong ikon mount per medan aset Guren (image-eea9f5ea.png):
serigala darat, kura/paus air, griffin/wyvern udara, golem
gunung, salamander api. Transparan 256x256."""
from PIL import Image
import os
from collections import deque
src = "/home/hatch/workspace/user/media_library/image/image-eea9f5ea.png"
# urutan baca: baris atas kiri->kanan, lalu baris bawah
names = ["serigala", "kura_kura", "paus", "griffin",
         "wyvern", "golem", "salamander"]
im = Image.open(src).convert("RGBA")
w, h = im.size
px = im.getchannel("A").load()
seen = bytearray(w * h)
comps = []
for y in range(h):
    for x in range(w):
        if px[x, y] > 128 and not seen[y * w + x]:
            q = deque([(x, y)]); seen[y * w + x] = 1
            minx = maxx = x; miny = maxy = y; n = 0
            while q:
                cx, cy = q.popleft(); n += 1
                minx = min(minx, cx); maxx = max(maxx, cx)
                miny = min(miny, cy); maxy = max(maxy, cy)
                for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
                    nx, ny = cx+dx, cy+dy
                    if 0 <= nx < w and 0 <= ny < h and not seen[ny*w+nx] and px[nx, ny] > 128:
                        seen[ny*w+nx] = 1; q.append((nx, ny))
            if n > 500:
                comps.append((minx, miny, maxx+1, maxy+1, n))
# kelompok baris: y tengah < h/2 baris atas
top = sorted([c for c in comps if (c[1]+c[3])/2 < h/2], key=lambda c: c[0])
bot = sorted([c for c in comps if (c[1]+c[3])/2 >= h/2], key=lambda c: c[0])
comps = top + bot
print("components", len(comps), comps)
assert len(comps) == 7, comps
os.makedirs("assets/mount_icons_v31", exist_ok=True)
for name, (x0, y0, x1, y1, n) in zip(names, comps):
    crop = im.crop((x0, y0, x1, y1))
    canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    crop.thumbnail((240, 240), Image.LANCZOS)
    canvas.alpha_composite(crop, ((256-crop.width)//2, (256-crop.height)//2))
    canvas.save(f"assets/mount_icons_v31/{name}.png")
    print(name, crop.size)
