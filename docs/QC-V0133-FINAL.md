# QC Final v0.13.3 — Fufufafa (independen dari Ganjar)

Tanggal: 2026-12-27. Metode: render nyata Godot 4.8 Xvfb
`previews/responsive-v0133/` (9 layar × 4 rasio 720×1280/1560/1600/1680),
hasil bintang 1/3/5, Cara Main 5 kartu, dan render in-game CG kolor
`previews/cg-kolor-v0133/` (isekai_open panel 1/2/4/5, gerbang panel
1/2/3/4/8/9). Skor gate ≥85, tidak ada kategori <75.

## Skor

| Kategori | Skor | Catatan |
|---|---|---|
| Responsif 9 layar × 4 rasio | 86 | Tidak ada UI terpotong tepi; anchor atas/bawah bekerja. Rasio tinggi menambah ruang background (bukan letterbox hitam). CG cover di 21:9 memotong sisi — wajah Heri tetap utuh, badan kiri terpotong sebagian. Temuan diperbaiki siklus ini: teks rating peta "dtk." terpotong tepi panel, tombol Kembali skill tree terpotong ornamen. Sisa minor: HUD draft redup di belakang banner. |
| Hasil bintang 1/3/5 | 85 | Bintang terisi/kosong jelas, paket rusak (1★) vs mulus (5★) terbaca, angka kondisi/sisa/EXP rapi. Minor: quote outro stage tetap sama di 1★ ("masih mulus, bintang lima") — tidak mengikuti rating; keputusan konten, belum diubah. |
| Cara Main 5 kartu | 88 | Lima kartu terbaca, ikon+teks konsisten, dot navigasi benar per halaman, teks tidak tembus kartu. Minor: glyph panah ‹ › di tombol nav nyaris tidak terlihat di atas ornamen — affordance terbantu teks "Geser untuk kartu berikutnya". Parse error label panah yang ditemukan siklus ini sudah diperbaiki. |
| CG chapter + gerbang kolor | 89 | Kontinuitas kostum benar: kolor+jubah daun bangun hutan → papan Lv.0 → asap desa → lari → dicegat penjaga → selendang wanita desa → reveal porter → paket pertama. Humor sopan, tidak ada hoodie bumi tersisa di panel isekai/gerbang. Minor: batang tombak setinggi wajah Heri panel gerbang 1–2; twin-tails anak kurang terbaca panel 3–4 (kepala sebagian tertutup bubble); kartu STATUS UI dobel dengan papan "Lv. 0" di CG. |
| Teknis | 88 | Smoke 333/333, validate_skins/locales/metadata/skills/stages lolos, 35 CG lossy WebP q0.8 total ctex 4,9 MiB, `_raw/` + 5 CG hoodie dikecualikan dari export. Uji HP fisik belum (Implemented but Not Verified). |

**Rata-rata 87,2 — lolos gate 85 tipis.** Terlemah hasil bintang (85).

## Integrasi CG kolor (Ganjar)

- `isekai_open` 5 panel: kolor-1 bangun, kolor-2 papan (panel 2–3),
  kolor-3 asap, kolor-4 lari.
- `isekai_gate` 9 panel: kolor-1 dicegat (1–2), kolor-2 selendang
  (3–7), kolor-3 reveal porter (8), kolor-4 paket pertama (9).
- CG hoodie lama (`cg-ch7-4`, `cg-gerbang-1..4`) tidak dimuat kode dan
  dikecualikan dari kedua preset export; file tetap di disk sebagai acuan.
- Perbaikan lain siklus ini: locale `skin.porter_desa.name` ID+EN
  (validate_locales sebelumnya gagal 1 kunci), shot preview panel kolor.

## Build v0.13.3 (versionCode 17)

- APK debug 68.355.315 byte, sha256
  `e75fd25fd5fc60ce14b2209680b8720e3f2e53d6a596aedba35288e2a3a37f4b`,
  apksigner v2+v3 terverifikasi, manifest `screenOrientation=1` (portrait).
- AAB debug-signed (bukan siap upload) 68.177.691 byte, sha256
  `6106445a663eb229dfd559bc6f4c71ec17a91624aefe796dbfc494b38466c0c5`.
- Kompresi tambahan agar APK tidak bengkak: intro_v12/ending_v11/
  result_v14 lossy q0.8, skeleton_v4 lossy q0.85; `_raw` skeleton/ending
  yang sempat bocor ke APK dikecualikan. APK 110 MB → 66 MB; isi APK
  terverifikasi tanpa `_raw` dan tanpa CG hoodie. Spot-check render
  menu/result/isekai sesudah lossy: tidak ada artefak terlihat.
- Uji HP fisik: belum — Implemented but Not Verified.
