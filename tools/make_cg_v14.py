#!/usr/bin/env python3
"""Slice CG sheet 2x2 (1440x2560) v14 -> panel 720x1280 + preview per chapter."""
from PIL import Image, ImageDraw, ImageFont
import os
ROOT = os.path.join(os.path.dirname(__file__), "..")
RAW = os.path.join(ROOT, "assets/cutscene_cg_v14/_raw")
OUT = os.path.join(ROOT, "assets/cutscene_cg_v14")
PREV = os.path.join(ROOT, "previews")
SHEETS = {
 "ch1": ("media-generation-create-one-image-that-is-an-ex-0-37abbdc5-e52a-44f5-b2a6-0b3a2e5ab669.webp",
   ["cg-ch1-1-cek-label","cg-ch1-2-serah-paket","cg-ch1-3-motor-gang","cg-ch1-4-rute-panjang"]),
 "ch2": ("media-generation-create-one-image-that-is-an-ex-0-183b0587-087c-4d42-bdaa-2e98fa656048.webp",
   ["cg-ch2-1-warung-tv","cg-ch2-2-bisik-pengunjung","cg-ch2-3-heri-menatap-tv","cg-ch2-4-teh-ibu-warung"]),
 "ch3": ("media-generation-create-one-image-that-is-an-ex-0-275eca39-d993-4681-89cf-116e5720243a.webp",
   ["cg-ch3-1-keponakan-menyambut","cg-ch3-2-makan-keluarga","cg-ch3-3-kakak-mengingatkan","cg-ch3-4-sofa-keluarga"]),
 "ch4": ("media-generation-create-one-image-that-is-an-ex-0-03998887-97ae-4a24-ab46-c52cbea00b6f.webp",
   ["cg-ch4-1-kulkas-tengah-malam","cg-ch4-2-scroll-berita","cg-ch4-3-mengetik-sindiran","cg-ch4-4-menguap-tidur"]),
 "ch5": ("media-generation-create-one-image-that-is-an-ex-0-07b60aaf-fd6d-4707-a87f-c41aeb731feb.webp",
   ["cg-ch5-1-gerobak-asing","cg-ch5-2-pedagang-bertanya","cg-ch5-3-heri-curiga","cg-ch5-4-menoleh-pulang"]),
 "ch6": ("media-generation-create-one-image-that-is-an-ex-0-dd735373-a1bd-44a8-8d78-712917beafe8.webp",
   ["cg-ch6-1-titik-merah-dada","cg-ch6-2-laser-mainan","cg-ch6-3-pertanyaan-anak","cg-ch6-4-rasa-aman-palsu"]),
 "ch7": ("media-generation-create-one-image-that-is-an-ex-0-a11771b3-81fd-4834-a065-250e35bfffd2.webp",
   ["cg-ch7-1-laser-jendela-malam","cg-ch7-2-laser-jidat-closeup","cg-ch7-3-burung-beterbangan","cg-ch7-4-bangun-isekai-papan-status"]),
 "ch8-gerbang": ("media-generation-create-one-image-that-is-an-ex-0-b1b6952c-074d-45d4-8628-668d7e19cb27.webp",
   ["cg-gerbang-1-lari-ke-desa","cg-gerbang-2-dihadang-penjaga","cg-gerbang-3-wajah-yang-dikenal","cg-gerbang-4-paket-pertama"]),
}
SEAM={"ch1":1248,"ch2":1280,"ch3":1281,"ch4":1297,"ch5":1249,"ch6":1248,"ch7":1232,"ch8-gerbang":1298}  # seam terukur min(kiri,kanan)
def font(sz):
    for p in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if os.path.exists(p): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()
os.makedirs(OUT, exist_ok=True); os.makedirs(PREV, exist_ok=True)
for ch,(raw,names) in SHEETS.items():
    im = Image.open(os.path.join(RAW,raw)).convert("RGB")
    assert im.size==(1440,2560), (ch,im.size)
    panels=[]
    for i,name in enumerate(names):
        x=(i%2)*720; seam=SEAM[ch]
        y0,y1=(0,seam) if i<2 else (seam,2560)
        p=im.crop((x,y0,x+720,y1)).resize((720,1280),Image.LANCZOS)
        p.save(os.path.join(OUT,name+".png")); panels.append(p)
    # preview sheet: 4 panel 360x640 + label
    prev=Image.new("RGB",(360*4,640+44),(18,16,38)); d=ImageDraw.Draw(prev)
    for i,(p,name) in enumerate(zip(panels,names)):
        prev.paste(p.resize((360,640)),(i*360,44))
        d.text((i*360+8,14),name[:36],fill=(255,214,120),font=font(15))
    prev.save(os.path.join(PREV,f"preview-cg-{ch}.png"))
    print(ch,"ok")
