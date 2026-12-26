# Skeleton prioritas — 4 karakter, template terukur sama

Status: **Implemented but Not Verified** (part set + preview selesai; belum
di-rig/dianimasikan di Godot, uji rotasi sendi belum dilakukan).

Empat karakter prioritas di atas template `docs/SKELETON-TEMPLATE-MANUSIA.md`
(canvas 512×640, tinggi badan y3–637, landmark chin 188 / bahu 240 / belt 346 /
hip 376 / knee 504). Folder ini terpisah; kerja skeleton konkuren di
`skeleton_v4/{heri,bram,laras}` tidak ditimpa.

## Isi per set

`full.png` + part overlay canvas penuh (konvensi skeleton_v4):
`head`, `torso`, `arm_l`, `arm_r`, `leg_l`, `leg_r`, `aksesori`.
Union part = full, coverage 100% dan recomposite = full (terverifikasi
programatik, diff 0 px). Zona potong mengikuti landmark template dengan
overlap sendi (head ≤y212 + rambut sisi ≤y300, torso y165–398, arm
y188–470 di luar |x−256|>58, leg ≥y355 belah tengah).

| Set | Sumber | Skala root | Catatan |
|---|---|---|---|
| `heri-kolor/` | generate edit dari `skeleton_v4/heri/full.png` | 1,00 | kaus tidur krem + kolor piyama selutut motif garis teal-oranye + sandal; sopan, tanpa gear |
| `heri-porter/` | full disalin dari `skeleton_v4/heri/full.png`, part dipotong ulang di sini | 1,00 | part sumber konkuren tidak recomposite ke full-nya (diff 12.778 px), jadi dipotong ulang hanya di folder ini |
| `heri-bumi/` | `assets/sprites_v8_canon/heri_front_real.png` | 1,00 | pose canon jempol terangkat — arm_l tidak netral, perlu redraw bila rig butuh pose netral |
| `penjaga-desa/` | generate dari referensi Heri skeleton + `sprites_chibi_karakter/penjaga-gerbang.png` | 1,03 | tanpa tombak/perisai (prop terpisah), sash ungu di torso; chin+janggut di-warp 215→200 |
| `wanita-desa/` | generate dari referensi Heri skeleton + `sprites_chibi_karakter/wanita-desa.png` | 0,98 | kepang samping + dress teal + selendang oranye, hem di atas lutut |
| `anak-desa/` | generate dari referensi Heri skeleton + `sprites_chibi_karakter/anak-desa.png` | 0,78 | twin-tails pita oranye; kepala anak di-warp chin 245→205 (tetap ±32% = proporsi anak, di luar toleransi dewasa ±1,5 poin — disengaja, dikompensasi skala root) |

## Aksesori

`aksesori.png` kosong di semua set. Ekstraksi warna dan seed-grow dicoba dan
gagal (kulit/rambut/outline bocor; sash/cape hanya terambil fragmen), jadi
aksesori tetap menyatu di part induk: sash→torso, selendang→torso/arm,
pita→head, cape/backpack→torso/arm. Layer aksesori terpisah butuh gambar
ulang per aksesori, bukan ekstraksi.

## Artefak

- `preview-prioritas.png` — enam set berdampingan skala sama + garis landmark.
- `measurements.json` — bbox, coverage, px per part.
- `build_prioritas.py` — pipeline reproduksibel (cutout, normalisasi, warp
  chin, potong zona, preview). Raw generate di `_raw/`.
