# Skin bebas ganti — metadata skeleton/skin

Status: **Implemented but Not Verified di gameplay** (metadata + validator
selesai dan lolos; mapping `characters` belum dibaca `main.gd`, part selain
Heri isekai belum digambar). Keputusan Guren 2026-12-27: MC bebas ganti skin,
satu skeleton manusia bersama (`scripts/human_skeleton.gd`, template 640,
kontrak part di `docs/skeleton-manusia.md`).

## Skema `data/skins.json` (schema_version 2)

Dua lapis, lapis pertama kompatibel runtime lama:

1. `skins[]` — daftar skin MC yang dibaca `scripts/metadata.gd`
   (`id`, `skeleton_character`, `overrides` slot→path). Resolusi slot:
   override skin → aset canon default; slot kosong tetap canon, jadi skin
   baru tidak wajib menggambar ulang CG/adegan hasil. `default_skin: canon`
   dipertahankan untuk save lama; `isekai` adalah alias set part yang sama.
2. `characters{}` — mapping **karakter → skin → part** untuk 4 karakter
   prioritas. Tiap skin: `status` (`ready` semua part ada / `partial` /
   `pending` semua `null`), `parts` persis
   `head, torso, arm_l, arm_r, leg_l, leg_r` (path nyata atau `null`),
   `parts_target_dir` (konvensi tujuan bila belum ready), `full_ref`
   (referensi full-body/chibi nyata atau `null`). `scale` = skala root,
   wajib sama dengan `data/characters.json` (validator mengecek drift).

## Mapping saat ini

| Karakter | Skin | Status part | Target / sumber |
|---|---|---|---|
| heri (MC, 1.0) | canon = porter_isekai | **ready** 6/6 | `assets/skeleton_v4/heri/` |
| heri | kurir_bumi | **ready** 6/6 | `assets/skeleton_v4/heri-kurir/` |
| heri | kolor (kaos krem polos + kolor teal selutut motif bintang oranye/kubus krem kecil sesuai CG isekai/gerbang, tanpa jubah daun) | **ready** 6/6 | `assets/skeleton_v4/heri-kolor/` |
| heri | porter_desa | **ready** 6/6 | `assets/skeleton_v4/heri-porter-desa/` |
| penjaga_gerbang (1.05) | desa | **ready** 6/6 | `assets/skeleton_v4/penjaga-gerbang/` |
| wanita_desa (0.95) | desa | **ready** 6/6 | `assets/skeleton_v4/wanita-desa/` |
| anak_desa (0.65) | desa | **ready** 6/6 | `assets/skeleton_v4/anak-desa/`; proporsi internal sama, beda skala root |

Catatan identitas: penjaga/wanita **bukan** Bram/Laras — Bram (party heavy)
dan Laras (party healer) sudah punya part di `assets/skeleton_v4/bram|laras`
tetapi di luar 4 karakter prioritas ini.

## Tambah skin / isi part

1. Gambar full-body di atas template 640 (canvas 512×640, center x=256),
   simpan `full.png` di `parts_target_dir`, potong part
   (`tools/slice_skeleton_parts.py` pola heri/laras/bram).
2. Isi path part di `characters.<id>.skins.<skin>.parts`, ubah `status`
   mengikuti isi (validator menolak status yang tidak konsisten).
3. Skin MC baru juga ditambah ke `skins[]` (+ `label_key` locale bila UI
   picker dibuat; skin non-canon saat ini baru `label` plain).
4. Validasi: `python3 tools/validate_skins.py` (exit 1 + daftar error bila
   path karangan, skala drift, atau karakter/skin wajib hilang).
