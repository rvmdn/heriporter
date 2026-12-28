#!/usr/bin/env python3
"""v0.13.30: slot gear persegi simetris — trim padding
transparan tekstur slot lalu pad ke kanvas persegi tengah,
agar rect persegi di game tidak mendistorsi/menggeser frame."""
from PIL import Image
import numpy as np

for name in ["slot_biasa", "slot_legend", "slot_besi", "slot_terkunci"]:
    path = f"assets/ui_frames_v23/{name}.png"
    im = Image.open(path).convert("RGBA")
    a = np.array(im)[:, :, 3]
    ys, xs = np.where(a > 16)
    box = (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)
    crop = im.crop(box)
    arr = np.array(crop)
    arr[arr[:, :, 3] <= 16, 3] = 0
    crop = Image.fromarray(arr)
    side = max(crop.size)
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(crop, ((side - crop.size[0]) // 2, (side - crop.size[1]) // 2))
    canvas.save(path)
    print(name, im.size, "->", canvas.size, "bbox", box)
