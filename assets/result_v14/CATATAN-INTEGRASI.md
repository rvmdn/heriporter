# result_v14 — Adegan serah terima layar hasil

Status: **Implemented, preview komposit terverifikasi; render engine
shot `result_isekai{1,3,5}`** (lihat `previews/result-isekai-layer/`).

## Koreksi arsitektur Guren (2026-12-27)

Adegan hasil **isekai bukan lagi satu gambar utuh** dengan paket
terbakar + overlay ditimpa anchor (penyebab offside/dobel).
`adegan-isekai-party.png` lama **dihapus dan tidak dimuat lagi**.
Sekarang pecahan layer digabungkan di `_build_result_isekai_layers`
(`scripts/main.gd`, hanya bagian adegan hasil):

| Layer | Sumber |
|---|---|
| 1. Background guild kosong 720×900 | `layer-isekai/bg-guild.png` |
| 2. Bayangan tanah | Polygon2D prosedural |
| 3. Karakter Heri (skin porter aktif) | skeleton/skin `skeleton_v4` via `HumanSkeleton`, x=190 |
| 4. Karakter penerima Laras (mirror) | skeleton `skeleton_v4/laras`, x=530 |
| 5. Paket isekai kain/kayu/tali/segel | `layer-isekai/paket-isekai-{rusak,agak-rusak,mulus}.png` 512×512 transparan |
| 6. Lengan bawah+glove kedua karakter | segmen `lower_arm_l` skeleton yang sama, digambar ulang **di atas** paket |
| 7. UI/button/teks/bintang | UI Godot terpisah (sudah ada) |

Frame desain 720×900, kaki y=852, skala karakter 0,98, paket pusat
(360,530) lebar 245, pose bone torso +3°, `upper_arm_l` −16°,
`lower_arm_l` −14° (Laras dimirror). Glove kedua karakter bertemu di
sisi bawah paket dan forearm menekan muka depan-bawah paket: kontak
tangan-paket nyata, tidak melayang, tidak dobel. Anchor y=530 +
`lower_arm_l` −14° (perbaikan minor 2026-12-27, sebelumnya y=512/−8°):
ujung jari glove tepat mencapai tepi bawah paket, tidak lagi
menggantung melewatinya — tanpa skeleton/part baru. Spesifikasi yang
sama tercatat di `manifest.json` → `layer_isekai`.

Pemetaan bintang isekai: 1–2 `paket-isekai-rusak` (kain robek, kayu
retak, segel pecah), 3–4 `paket-isekai-agak-rusak`, 5
`paket-isekai-mulus`. Robekan agak-rusak dipertegas 2026-12-27 (flap
kain depan-kiri terbuka memperlihatkan lining krem, robekan kecil
kedua dekat label, retak rambut segel, sudut bawah kayu splinter):
sebelumnya hanya goresan kecil sehingga bintang 3 terbaca sama dengan
mulus di lebar tampil 245. Bentuk paket tetap utuh, beda jelas dari
rusak bintang 1–2. Edit mentah di `_raw_isekai_wowo/`
(`media-generation-edit-the-first-image-keep-the-0-*.webp`, versi
sebelumnya `paket-agak-rusak-sebelum-robekan.png`); regenerasi
`tools/make_result_isekai_layers.py` memakai edit itu untuk
agak-rusak. Skin Heri `kurir_bumi`/`kolor` diganti
`porter_isekai` di adegan ini; skin porter lain dipakai apa adanya.

## Dunia nyata (tidak berubah)

| File | Ukuran | Isi |
|---|---|---|
| `adegan-bapak.png` | 720×900 | Heri kurir bumi menyerahkan paket ke bapak di pintu rumah, tangan membingkai slot |
| `adegan-ibu.png` | 720×900 | Varian ibu penerima (hijab ungu) |
| `paket-rusak.png` | 512×512 transparan | Kardus hancur — bintang 1–2 |
| `paket-agak-rusak.png` | 512×512 transparan | Kardus penyok ringan — bintang 3–4 |
| `paket-mulus.png` | 512×512 transparan | Kardus mulus + kilau — bintang 5 |

Anchor overlay dunia nyata (koordinat adegan 720×900, `manifest.json`):
bapak/ibu pusat (372,640), lebar 300. Paket kardus hanya untuk dunia
nyata; isekai memakai varian kain/kayu di atas.

## Regenerasi & preview

- Aset layer dari mentah `_raw_isekai_wowo/`: `python3 tools/make_result_isekai_layers.py`
- Preview breakdown + gabungan 1/3/5: `python3 tools/make_result_isekai_preview.py`
  → `previews/result-isekai-layer/layer-breakdown.png`,
  `sheet-gabungan-135.png`
- Render engine: `--shot=result_isekai1|3|5 --out=<png>`
- `_raw/` dan `_raw_isekai_wowo/` jangan ikut export.
