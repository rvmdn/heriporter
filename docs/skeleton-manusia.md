# Skeleton manusia bersama (fondasi v4)

Keputusan user 2026-12-27: satu template proporsi (acuan Heri) untuk
semua karakter manusia. Part digambar di atas template, animasi
idle/run/hit dibuat sekali, karakter dibedakan hanya lewat part.
Monster memakai rig sendiri, bukan skeleton ini. Gameplay `main.gd`
belum memakai fondasi ini (integrasi = langkah terpisah).

## File

- `scripts/human_skeleton.gd` — builder data-driven (`HumanSkeleton`),
  membangun Skeleton2D/Bone2D + sprite segmen + AnimationPlayer.
- `scenes/human_skeleton.tscn` — scene tipis di atas script di atas,
  export `character_name`.
- `tools/render_skeleton_preview.gd` — render bukti PNG (3 karakter +
  strip frame idle/run/hit, overlay bone cyan).
- `tests/skeleton_smoke_test.gd` — smoke test fondasi.

## Template kanonis (tinggi 640)

x=0 tengah badan, y=0 puncak kepala, y=640 telapak kaki.
Kepala top 0, mata 122, dagu 182, bahu 212, belt 352, hip 370,
knee 500, ankle 600, feet 640. Bahu x ±88, elbow (±105, 315),
wrist (±100, 405), hip x ±42, knee x ±48, ankle x ±52.

Hierarki bone: `hips → torso → head`, `torso → upper_arm → lower_arm`
(kiri/kanan), `hips → upper_leg → lower_leg` (kiri/kanan). Sisi
anatomis karakter menghadap viewer: `_r` di viewer kiri (x negatif),
`_l` di viewer kanan (x positif) — sama dengan nama part asli.
Origin node = titik tanah tengah kaki; kepala di y=-640.

## Kontrak part

`assets/skeleton_v4/<karakter>/{head,torso,arm_l,arm_r,leg_l,leg_r}.png`
(+ `full.png` referensi utuh, tidak dipakai rig). Canvas transparan
512x640, center x=256, bbox karakter y 3..637. Part arm/leg dipecah
otomatis jadi segmen upper/lower di elbow (y=315) / knee (y=500)
agar bisa menekuk; sprite offset = pusat rect segmen dikurang pivot
bone dalam koordinat kanonis. Crop pas kotak part juga diterima dan
diskalakan ke kotak kanonis.

API: `load_character("heri"|"laras"|"bram")` memuat part dari folder
di atas; `set_character({part: Texture2D|path})` mengganti tekstur
saja tanpa menyentuh bone; `play("idle"|"run"|"hit")`. Part yang
belum ada memakai placeholder slice `heri_front_isekai` dengan tint
per karakter dan `is_placeholder=true` (dilabeli di preview) — bukan
art final.

## Verifikasi

```
godot --headless --path . --script tests/skeleton_smoke_test.gd
xvfb-run -a godot --path . --script tools/render_skeleton_preview.gd
# -> previews/skeleton-preview.png
```

Smoke test memeriksa: 11 bone identik (nama + posisi kanonis) untuk
heri/laras/bram, posisi = template, animasi idle/run/hit ada,
`set_character` tidak mengubah bone, placeholder ditandai jujur,
fase run berlawanan, hit memiringkan torso, scene .tscn terbangun.
