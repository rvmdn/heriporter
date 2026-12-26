#!/usr/bin/env python3
"""Part/skin set 4 karakter prioritas di atas template skeleton v4 (512x640,
landmark docs/SKELETON-TEMPLATE-MANUSIA.md). Part = overlay canvas penuh
seperti konvensi skeleton_v4/{heri,bram,laras}: head/torso/arm_l/arm_r/
leg_l/leg_r + aksesori. Union part = full (coverage dicek)."""
import os, json, shutil
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

ROOT = os.path.expanduser('~/workspace/projects/heri-porter-game')
OUT = f'{ROOT}/assets/skeleton_v4/prioritas'
RAW = f'{OUT}/_raw'
W, H = 512, 640
CX = 256

SOURCES = {  # nama -> (file, skala root preview, aksesori: (hsv range, y-range) | None)
 'heri-kolor':   (f'{RAW}/media-generation-edit-the-first-image-keep-exac-0-b0a44ac6-ff1e-4288-8fa9-b839e2a6b2d1.webp', 1.0, None),
 'heri-bumi':    (f'{ROOT}/assets/sprites_v8_canon/heri_front_real.png', 1.0, 'backpack'),
 'penjaga-desa': (f'{RAW}/media-generation-create-a-full-body-front-facin-0-2ca2e7bd-d553-4a03-a102-a5da22275f01.webp', 1.03, 'sash-ungu'),
 'wanita-desa':  (f'{RAW}/media-generation-create-a-full-body-front-facin-0-b8b0c4da-c451-479a-b2e4-f13e003e62a5.webp', 0.98, 'selendang-oranye'),
 'anak-desa':    (f'{RAW}/media-generation-create-a-full-body-front-facin-0-abb0b2f7-0ac0-4ae1-a2a5-1d0b843da4af.webp', 0.78, 'pita-oranye'),
}

def cutout(path):
    im = Image.open(path).convert('RGBA')
    a = np.array(im).astype(int)
    if a[:, :, 3].min() < 250:  # sudah transparan
        return im
    rgb = a[:, :, :3]
    corner = np.median(np.concatenate([rgb[:20, :20].reshape(-1, 3), rgb[:20, -20:].reshape(-1, 3),
                                        rgb[-20:, :20].reshape(-1, 3), rgb[-20:, -20:].reshape(-1, 3)]), axis=0)
    dist = np.abs(rgb - corner).max(axis=2)
    bg_like = dist < 28
    lab, _ = ndimage.label(bg_like)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(border))
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    alpha = ndimage.grey_erosion(alpha, size=(3, 3))  # buang fringe bg
    out = np.dstack([rgb.astype(np.uint8), alpha])
    return Image.fromarray(out)

def normalize(im):
    """Tinggi badan -> y3..637 (634px), pusat massa x -> 256."""
    a = np.array(im)[:, :, 3] > 32
    ys, xs = np.where(a)
    crop = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    scale = 634 / crop.height
    crop = crop.resize((round(crop.width * scale), 634), Image.LANCZOS)
    ca = np.array(crop)[:, :, 3] > 32
    cx = np.where(ca)[1].mean()
    canvas = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    canvas.alpha_composite(crop, (round(CX - cx), 3))
    return canvas

def zones(alpha):
    """Mask part per zona landmark template, dengan overlap sendi."""
    yy, xx = np.mgrid[0:H, 0:W]
    dx = np.abs(xx - CX)
    z = {}
    z['head'] = yy <= 212
    z['torso'] = (yy >= 165) & (yy <= 398) & (dx <= 118)
    z['arm_r'] = (yy >= 188) & (yy <= 470) & (xx < CX - 58)
    z['arm_l'] = (yy >= 188) & (yy <= 470) & (xx > CX + 58)
    z['leg_r'] = (yy >= 355) & (xx < CX)
    z['leg_l'] = (yy >= 355) & (xx >= CX)
    # rambut/kepang/twin-tail di sisi kepala bawah garis chin -> tetap head
    z['head'] |= (yy <= 300) & (dx >= 105)
    covered = np.zeros_like(alpha)
    for m in z.values():
        covered |= m
    z['torso'] |= ~covered  # jaminan union = full
    return {k: m & alpha for k, m in z.items()}

def accessory(im, kind):
    # Ekstraksi warna/seed dicoba dan gagal (kulit/rambut/outline bocor,
    # sash/cape hanya terambil fragmen). Aksesori tetap menyatu di part
    # induknya (sash->torso, selendang->torso/arm, pita->head, cape->
    # torso/arm); layer aksesori kosong agar struktur set seragam.
    out = np.array(im).copy(); out[:, :, 3] = 0
    return Image.fromarray(out), 0

def save_parts(name, full, acc_kind):
    d = f'{OUT}/{name}'; os.makedirs(d, exist_ok=True)
    full.save(f'{d}/full.png')
    alpha = np.array(full)[:, :, 3] > 32
    z = zones(alpha)
    cov = np.zeros_like(alpha)
    for part, m in z.items():
        cov |= m
        p = np.array(full).copy(); p[~m, 3] = 0
        Image.fromarray(p).save(f'{d}/{part}.png')
    acc, acc_px = accessory(full, acc_kind)
    acc.save(f'{d}/aksesori.png')
    ys, xs = np.where(alpha)
    return {'bbox': [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())],
            'coverage_pct': round(100 * (cov & alpha).sum() / alpha.sum(), 2),
            'aksesori_px': acc_px,
            'part_px': {k: int(v.sum()) for k, v in z.items()}}

report = {}
fulls = {}
WARP = {'anak-desa': (245, 205), 'penjaga-desa': (215, 200)}  # chin terukur visual -> target template

def warp_y(im, chin_from, chin_to):
    ys = np.arange(H)
    src = np.where(ys <= chin_to, ys * chin_from / chin_to,
                   chin_from + (ys - chin_to) * (H - chin_from) / (H - chin_to))
    a = np.array(im)
    return Image.fromarray(a[np.clip(np.round(src).astype(int), 0, H - 1)])

for name, (path, root_scale, acc) in SOURCES.items():
    full = normalize(cutout(path))
    if name in WARP:
        full = warp_y(full, *WARP[name])
    fulls[name] = (full, root_scale)
    report[name] = save_parts(name, full, acc)
    print(name, report[name])

# heri-porter: full disalin dari skeleton_v4/heri (sumber tidak ditimpa),
# part dipotong ulang dengan zona yang sama agar recomposite = full.
porter = Image.open(f'{ROOT}/assets/skeleton_v4/heri/full.png').convert('RGBA')
fulls['heri-porter'] = (porter, 1.0)
report['heri-porter'] = save_parts('heri-porter', porter, 'cape-merah')
report['heri-porter']['sumber'] = 'full dari skeleton_v4/heri, part dipotong ulang di prioritas'
print('heri-porter', report['heri-porter'])

# Preview berdampingan skala sama + garis landmark template
order = ['heri-kolor', 'heri-porter', 'heri-bumi', 'penjaga-desa', 'wanita-desa', 'anak-desa']
labels = {'heri-kolor': 'Heri kolor piyama', 'heri-porter': 'Heri porter', 'heri-bumi': 'Heri bumi',
          'penjaga-desa': 'Penjaga desa x1.03', 'wanita-desa': 'Wanita mirip kakak x0.98',
          'anak-desa': 'Anak twin-tails x0.78'}
cell_w, top = 300, 46
sheet = Image.new('RGB', (cell_w * len(order), top + 660), (244, 241, 234))
dr = ImageDraw.Draw(sheet)
try:
    font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 17)
    small = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 13)
except Exception:
    font = small = ImageFont.load_default()
for i, name in enumerate(order):
    full, rs = fulls[name]
    h = round(634 * rs); w = round(full.width * h / H)
    im = full.resize((w, h), Image.LANCZOS)
    x = i * cell_w + (cell_w - w) // 2; y = top + 640 - h
    sheet.paste(im, (x, y), im)
    dr.text((i * cell_w + 10, 12), labels[name], fill=(40, 36, 30), font=font)
for ly, lab in [(188, 'chin 188'), (240, 'bahu 240'), (346, 'belt 346'), (376, 'hip 376'), (504, 'knee 504')]:
    y = top + ly
    for x in range(0, sheet.width, 14):
        dr.line([(x, y), (x + 7, y)], fill=(200, 90, 70), width=1)
    dr.text((sheet.width - 78, y - 16), lab, fill=(170, 60, 45), font=small)
sheet.save(f'{OUT}/preview-prioritas.png')
json.dump(report, open(f'{OUT}/measurements.json', 'w'), indent=1)
print('preview ok', sheet.size)
