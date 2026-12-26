#!/usr/bin/env python3
"""Potong full-body template 512x640 jadi part skeleton tanpa duplikasi lengan/cape.

Torso = badan + cape/backpack sisi bawah belt, dikurangi kapsul lengan
(+prop tangan) dan kapsul kaki. Arm = kapsul lengan sempit saja, prop
tangan hanya untuk karakter yang memilikinya (PROPS per karakter) agar
cape tidak ikut lengan karakter lain. Leg = kapsul sempit mulai di bawah
belt agar hoodie/tangan/ujung cape tidak ikut kaki.
Input: assets/skeleton_v4/<nama>/full.png (keying+normalize dulu via
tools/key_skeleton_full.py bila sumbernya concepts/ berbackground).
"""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, os, sys
base=os.path.expanduser('~/workspace/projects/heri-porter-game')
W,H=512,640
def capsule(points,r):
    m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m)
    d.line(points,fill=255,width=r*2,joint='curve')
    for x,y in points: d.ellipse([x-r,y-r,x+r,y+r],fill=255)
    return m.filter(ImageFilter.GaussianBlur(1.2))
def rect(x0,y0,x1,y1):
    m=Image.new('L',(W,H),0); ImageDraw.Draw(m).rectangle([x0,y0,x1,y1],fill=255)
    return m.filter(ImageFilter.GaussianBlur(1.2))
def combine(a,b,op):
    x,y=np.array(a).astype(int),np.array(b).astype(int)
    r={'and':np.minimum(x,y),'or':np.maximum(x,y),'sub':np.clip(x-y,0,255)}[op]
    return Image.fromarray(r.astype(np.uint8))
# kapsul lengan: bahu->siku->pergelangan (viewer kiri=arm_r)
arm_r=capsule([(168,225),(155,320),(158,405)],30)
arm_l=capsule([(344,225),(357,320),(354,405)],30)
leg_r=capsule([(216,395),(210,500),(207,625)],42)
leg_l=capsule([(296,395),(302,500),(305,625)],42)
# prop tangan per karakter: part -> rect tambahan yang ikut lengan itu saja
PROPS={
 'laras': {'arm_r': rect(120,400,185,520)},   # lentera di bawah tangan
 'bram': {'arm_l': rect(365,285,470,445)},    # shield utuh sisi viewer kanan
 'penjaga-gerbang': {
   'arm_r': rect(70,0,140,640),               # tombak utuh di tangan kanan
   'arm_l': rect(330,420,460,640),            # shield bundar bawah viewer kanan
 },
}
# Rok gaun ikut torso (tidak terbelah kapsul kaki); kaki = betis+sepatu saja
SKIRT={'wanita-desa', 'anak-desa'}
# Celana pendek kolor ikut torso s.d. y475 agar tidak terbelah kapsul kaki
SHORTS={'heri-kolor'}
def zones_for(name):
    arms={'arm_r':arm_r,'arm_l':arm_l}
    for part,extra in PROPS.get(name,{}).items():
        arms[part]=combine(arms[part],extra,'or')
    legs={'leg_r':leg_r,'leg_l':leg_l}
    # prop tangan & rok tidak boleh duplikat di part kaki
    for extra in PROPS.get(name,{}).values():
        for part in legs:
            legs[part]=combine(legs[part],extra,'sub')
    skirt=rect(140,390,372,545) if name in SKIRT else rect(130,390,382,475) if name in SHORTS else None
    if skirt is not None:
        for part in legs:
            legs[part]=combine(legs[part],skirt,'sub')
    # torso: badan s.d. belt + sisi cape/backpack/rok di bawah belt
    torso=rect(60,165,452,390)
    torso=combine(torso,rect(55,390,165,575),'or')
    torso=combine(torso,rect(347,390,457,575),'or')
    if skirt is not None:
        torso=combine(torso,skirt,'or')
    # kolor: kaos longgar tetap di bawah lengan (tanpa celah tepi potongan)
    sub_masks=list(legs.values()) if name in SHORTS else list(arms.values())+list(legs.values())
    for mask in sub_masks:
        torso=combine(torso,mask,'sub')
    head=rect(60,0,452,208)
    for extra in PROPS.get(name,{}).values():
        head=combine(head,extra,'sub')
    return {
     'head':head,
     'torso':torso,
     'arm_r':arms['arm_r'],
     'arm_l':arms['arm_l'],
     'leg_r':legs['leg_r'],
     'leg_l':legs['leg_l'],
    }
for name in sys.argv[1:] or ['heri','laras','bram']:
    d=os.path.join(base,'assets/skeleton_v4',name)
    im=Image.open(os.path.join(d,'full.png')).convert('RGBA')
    for part,mask in zones_for(name).items():
        p=im.copy(); a=np.minimum(np.array(im.getchannel('A')),np.array(mask))
        p.putalpha(Image.fromarray(a.astype(np.uint8))); p.save(os.path.join(d,part+'.png'))
    print('sliced',name)
