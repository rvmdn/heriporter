#!/usr/bin/env python3
"""Potong sheet monster aset Guren (image-87eca967.png) per monster
menurut medan: darat/air/elf(hutan)/udara/gunung api.
Transparan 256x256, katalog data/monster_catalog.json."""
from PIL import Image
import os, json
from collections import deque
src = "/home/hatch/workspace/user/media_library/image/image-87eca967.png"
rows = [
 ("darat", ["slime","goblin","serigala","bandit","penyihir","kesatria","golem"]),
 ("air", ["ubur_ubur","kepiting","hiu","gurita","putri_duyung","naga_laut"]),
 ("elf", ["treant","laba_laba","rusa_roh","peri_gelap","serigala_bayangan"]),
 ("udara", ["harpy","griffin","wyvern","putri_angin","kapal_udara"]),
 ("gunung_api", ["salamander","golem_lava","imp","naga_api","phoenix"]),
]
im = Image.open(src).convert("RGBA")
w, h = im.size
px = im.getchannel("A").load()
seen = bytearray(w*h); comps=[]
for y in range(h):
    for x in range(w):
        if px[x,y] > 128 and not seen[y*w+x]:
            q=deque([(x,y)]); seen[y*w+x]=1
            minx=maxx=x; miny=maxy=y; n=0
            while q:
                cx,cy=q.popleft(); n+=1
                minx=min(minx,cx); maxx=max(maxx,cx); miny=min(miny,cy); maxy=max(maxy,cy)
                for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
                    nx,ny=cx+dx,cy+dy
                    if 0<=nx<w and 0<=ny<h and not seen[ny*w+nx] and px[nx,ny]>128:
                        seen[ny*w+nx]=1; q.append((nx,ny))
            if n>3000: comps.append((minx,miny,maxx+1,maxy+1,n))
print("components",len(comps))
# cluster baris dari y-tengah
comps.sort(key=lambda c:(c[1]+c[3])/2)
grouped=[]
for c in comps:
    cy=(c[1]+c[3])/2
    if grouped and abs(cy-grouped[-1][0])<h*0.09:
        grouped[-1][1].append(c)
    else:
        grouped.append([cy,[c]])
print("rows",[len(g[1]) for g in grouped]); print(grouped)
assert [len(g[1]) for g in grouped]==[7,6,5,5,5]
catalog={"schema_version":1,"status":"PROPOSED",
 "notes":"Sheet monster Guren 2026-12-28 dipotong per monster per medan. Katalog saja: penempatan stage/stat belum dikunci Guren, sprite lane existing belum diganti.",
 "terrains":{"darat":"Jalan/hutan Savitania","air":"Artanusa/laut","elf":"Kalpatara/hutan elf","udara":"Dirgantara/langit","gunung_api":"Batuvara/gunung api"},
 "monsters":[]}
for (terrain,names),(_,group) in zip(rows,grouped):
    group.sort(key=lambda c:c[0])
    os.makedirs(f"assets/monster_sheet_v31/{terrain}",exist_ok=True)
    for name,(x0,y0,x1,y1,n) in zip(names,group):
        crop=im.crop((x0,y0,x1,y1))
        canvas=Image.new("RGBA",(256,256),(0,0,0,0))
        crop.thumbnail((244,244),Image.LANCZOS)
        canvas.alpha_composite(crop,((256-crop.width)//2,(256-crop.height)//2))
        path=f"assets/monster_sheet_v31/{terrain}/{name}.png"
        canvas.save(path)
        catalog["monsters"].append({"id":name,"terrain":terrain,"icon":path})
        print(terrain,name,crop.size)
json.dump(catalog,open("data/monster_catalog.json","w"),indent=2,ensure_ascii=False)
open("data/monster_catalog.json","a").write("\n")
