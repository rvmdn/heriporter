# Paket Aset Store Play Console — Heri Porter: Antar Paket!

Disiapkan Wowo (desain) 2026-12-26 dari aset v0.11, diperbarui
Fufufafa (QC) pasca v0.11.1: phone-02 diganti render motor hadap
belakang. Generator: `tools/make_store_package.py`. Belum
di-upload ke konsol. Laporan QC: `QC-V0111.md`.

## Wajib di konsol

| File | Dimensi | Ukuran | Keterangan |
|---|---|---|---|
| `icon-512.png` | 512×512 RGBA (32-bit) | 414.816 B | App icon. Close-up wajah Heri canon berkacamata + portal, terbaca kecil |
| `feature-graphic-1024x500.png` | 1024×500 RGB | 849.211 B | Feature graphic. Heri utuh, margin kaki 24px (fix temuan v0.11 terpotong) |
| `phone-01-menu.png` | 720×1280 (9:16) | 1.459.186 B | Menu utama |
| `phone-02-tutorial-motor.png` | 720×1280 | 1.419.017 B | Stage 1 motor hadap belakang v0.11.1 (crop vertikal dari render portrait penuh 1080×2400, tanpa stretch) |
| `phone-03-gameplay-isekai.png` | 720×1280 | 1.621.398 B | Gameplay isekai Stage 11 |
| `phone-04-skill-tree.png` | 720×1280 | 1.014.040 B | Skill tree 15 node |
| `phone-05-bos-golem.png` | 720×1280 | 1.503.075 B | Bos besar Golem Stage 10 |
| `phone-06-portal-pasukan.png` | 720×1280 | 1.564.040 B | Ending: portal pasukan tiba |
| `phone-07-ending-gunung.png` | 720×1280 | 1.646.032 B | Ending: gunung menindih Raja Iblis |
| `phone-08-cara-main.png` | 720×1280 | 731.107 B | Cara Main |

Phone screenshot: 8 file (syarat Play minimal 2, maksimal 8; sisi
320–3840px, rasio maks 2:1 — 720×1280 memenuhi). Semua dari render
game nyata, tanpa bar hitam.

## Opsional

- Tablet screenshot (7"/10"): **tidak disertakan** — belum ada render
  tablet; opsional di konsol, game portrait phone-first.
- Promo video: opsional, belum dibuat untuk store (montase Bahlul
  bukan video promo resmi).

## Catatan jujur

- `phone-02` motor miring temuan uji HP fisik SUDAH diganti
  render v0.11.1 hadap belakang (2026-12-26, QC Fufufafa).
- Sisa jujur (detail `QC-V0111.md`): footer phone-01 masih
  v0.11.0/belum ada Setting, phone-08 dinding teks terlemah,
  label "HP Heri" vs "Kondisi" tidak konsisten, kostum
  jubah+harness menunggu keputusan canon syal+rompi.
- `preview-paket-store.png` hanya lembar kontak untuk review,
  jangan di-upload.
