# QC Independen v0.13.7 — Fufufafa (QC visual)

Tanggal: 2026-12-27. Metode: inspeksi visual mandiri atas bukti
v0.13.7 — `previews/responsive-v0137/` (menu/boss10/intro_isekai_gate/
result_isekai3 di 720×1280/1560/1600/1680 + sheet judul bos
5/10/15/20 ID+EN), `store-assets/` hasil regenerasi finishing
(8 phone screenshot render ulang build v0.13.7, feature graphic
gerbang desa, ikon 512, lembar kontak `preview-paket-store.png`),
phone-01/phone-07 diperiksa individual. Konteks:
`docs/QC-V0136-INDEPENDEN.md` (84,7, tidak lolos tipis),
`store-assets/QC-V0137.md`. Skor lama tidak disalin; kategori sama
dengan QC v0.13.6 agar sebanding. Tidak ada kode/aset diubah dalam
QC ini. Gerak/rasa main (juice, swipe, FPS) tidak bisa dinilai dari
still — kategori gameplay dibatasi bukti statis.

Gate: rata-rata ≥85, tidak ada kategori <75.

## Verifikasi temuan v0.13.6

1. **Judul HUD bos terpotong — TERTUTUP.** Sheet judul ID+EN:
   Stage 5/10/15/20 kedua bahasa utuh di dalam panel, termasuk
   terpanjang "Stage 10 — Bos Besar: Golem Penjaga" dan
   "Stage 10 — Big Boss: Guardian Golem", tanpa elipsis.
   Phone-07 store (render ulang) sama utuhnya.
2. **Label Teleport tertimpa badge koin — TERTUTUP.** Label
   "Teleport*" kini di bawah lingkaran ikon, terbaca penuh di
   boss10 4 rasio dan phone-07; badge koin di tepi ikon tidak
   lagi menimpa teks.
3. **Bubble menutupi kepala anak desa — TERTUTUP.** Panel 3/9
   gerbang: di 720×1280 wajah anak desa utuh di atas tepi bubble
   2 baris lebar penuh (mata, mulut, dagu bebas); rasio lebih
   tinggi lebih lega lagi. Nama "Anak Desa" terbaca.
4. **Store screenshot versi lama + feature spoiler — TERTUTUP.**
   8 screenshot render build v0.13.7 nyata, footer menu native
   "v0.13.7 • offline • tanpa iklan & IAP" (bukan gambar ulang),
   feature graphic latar gerbang desa tanpa gunung/portal/pasukan
   ending, Heri utuh margin kaki aman, teks pill di dalam panel.

## Skor

| Kategori | Skor | Bukti & catatan |
|---|---|---|
| UI / responsif | 88 | Bukti 4 rasio kini render v0.13.7 nyata (bukan v0.13.3): menu/boss10/intro gerbang/hasil isekai tidak ada UI terpotong tepi layar, anchor atas-bawah bekerja, footer v0.13.7 di semua rasio. Sisa: rasio tinggi menyisakan ruang background kosong besar (menu/hasil), teks skill tree padat-kecil di phone-06. |
| Art / cutscene CG | 89 | Bubble anak desa tertutup (di atas); kontinuitas kostum kaos+kolor dan staging gerbang konsisten, ekspresi sesuai dialog. Sisa: reuse desain anak twin-tails lintas dunia (keponakan/anak tetangga/anak desa) masih risiko baca orang yang sama; batang tombak penjaga setinggi wajah Heri. |
| Gameplay / feedback (statis) | 85 | Telegraph "!" + ring target + trayektori batu golem jelas, skala golem vs Heri meyakinkan, label skill kini terbaca semua (Dash/Teleport*/Perisai/Pengalih). Sisa: juice/gerak belum terverifikasi (perlu main/HP fisik); panah hint swipe semi-transparan menutupi lajur tepi di staging. |
| Tutorial | 87 | Cara Main phone-08 kartu ANTAR PAKETNYA rapi, teks di dalam kartu, dot navigasi benar. Sisa lama belum berubah: glyph panah nav nyaris tak terlihat di atas ornamen, kartu draft ikon bintang generik. |
| HUD | 87 | Judul bos 5/10/15/20 ID+EN utuh, baris objektif fit panel, label skill bebas badge. Sisa: bar atas padat teks kecil untuk dibaca sambil main; label "Kondisi" belum diterjemahkan di HUD EN bos 5/10/15 dan tidak konsisten dengan "HP Heri" di Stage 20; Dash pindah kiri khusus bos. |
| Store-readiness | 86 | Ikon 512 RGBA, feature 1024×500 tanpa spoiler, 8 screenshot 720×1280 render v0.13.7 native lolos dimensi dan visual kontak — aset siap upload. Sisa proses (bukan visual): render desktop belum validasi HP fisik, AAB debug-signed bukan file upload, production upload key, privacy policy URL publik, pendaftaran aplikasi, closed test 12 tester/14 hari. |

**Rata-rata 87,0 — LOLOS gate 85.** Tidak ada kategori <75.
Terlemah: gameplay/feedback statis (85), lalu store-readiness (86).

## Cacat dasar yang diperiksa

- Teks tembus panel: tidak ditemukan di render responsif maupun
  lembar kontak store v0.13.7; judul HUD bos dan footer menu utuh.
- Mulut-suara/staging: aman — dialog bubble/teks, tidak ada
  klaim lip-sync; wajah pembicara tidak tertutup bubble.
- Proporsi/skala: chibi gameplay konsisten (Heri << golem),
  CG proporsi normal konsisten.
- Keterbacaan: umumnya baik; titik lemah teks kecil HUD/tree
  dan label skill di layar kecil.

## Temuan sisa terberat (urutan)

1. Blocker proses rilis tetap: uji HP fisik, production upload
   key, privacy policy URL, pendaftaran aplikasi, closed test
   12 tester/14 hari; AAB debug-signed bukan file upload.
2. Feedback gerak/juice belum terverifikasi dari still.
3. Reuse desain anak/kakak lintas dunia; "Kondisi" EN belum
   diterjemahkan; panah nav Cara Main tak terlihat.

Status: **Implemented & Verified** terhadap gate visual v0.13.7
(87,0); upload Play **Blocked** proses, bukan visual.
