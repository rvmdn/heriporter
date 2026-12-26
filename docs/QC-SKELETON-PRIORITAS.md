# QC Proporsi Empat Karakter Prioritas vs Template Heri (skeleton_v4)

Tanggal: 2026-12-27. Reviewer: Fufufafa (vision-agent-03). Status:
**Implemented but Not Verified** untuk rig/rotasi — laporan ini hanya ukur
proporsi statis pose netral; tidak ada kode yang diubah.

## Ruang lingkup & asumsi

Empat karakter yang asetnya benar-benar ada di `assets/skeleton_v4/` +
`concepts/skeleton-v4/`:

| Karakter | Sumber ukur | Part terpisah? |
|---|---|---|
| Heri (isekai, template) | `assets/skeleton_v4/heri/full.png` 512×640 | Ya (6 part) |
| Laras | `assets/skeleton_v4/laras/full.png` 512×640 | Ya (6 part) |
| Bram | `assets/skeleton_v4/bram/full.png` 512×640 | Ya (6 part) |
| Heri Kurir Bumi | `concepts/skeleton-v4/full-heri-kurir-bumi.png` 1152×2096 RGB | **Tidak** — concept saja, belum ada part |

Bila "empat prioritas" yang dimaksud koordinator berbeda (mis. Taji/
Penyabot/Rovan), aset skeleton_v4 mereka **belum ada di disk** — hanya
chibi v3 lama di `assets/karakter_hidup/` yang sudah ditolak. Itu temuan
ruang lingkup, bukan yang diukur di sini.

## Metode

1. Programatik: alpha bbox (alpha > 32) per part dan full, span alpha per
   baris landmark, ketebalan outline tepi gelap (luminansi < 80 dari tepi
   alpha ke dalam, median/p25/p75 per baris) — metode sama dengan
   `concepts/skeleton-v4/measure_skeleton.py`.
2. Landmark anatomis (mata/dagu/bahu/belt) dibaca pada grid overlay 32 px,
   tinggi badan dinormalisasi 640 dari puncak rambut ke telapak.
   Bukti visual: `concepts/skeleton-v4/qc-grid-prioritas.png`.
   Ketidakpastian landmark grid ≈ ±8 px.
3. Kurir Bumi tidak punya alpha: segmentasi jarak warna dari latar teal
   (1,71,70), bbox hasil 957×2069, lalu diskalakan ke tinggi 640
   (faktor 0,309). Angka outline-nya hasil normalisasi, bukan ukur langsung
   pada skala 640.
4. Lebar wajah dari masker kulit **tidak dipakai** sebagai angka final:
   kemeja krem Heri/Laras dan janggut Bram mengontaminasi masker (run kulit
   y=160: Heri 145, Laras 98, Bram 83 — tidak sebanding). Lebar kepala
   memakai bbox part `head`.

## Hasil ukur (tinggi badan = 640)

| Ukuran | Heri (template) | Laras | Bram | Kurir Bumi |
|---|---|---|---|---|
| Tinggi full (bbox) | 630 | 632 | 632 | 640 (norm.) |
| Kepala: tinggi part `head` | 205 | 206 | 206 | — (tanpa part) |
| Dagu y (grid) / % tinggi | ≈182 / 28,4% | ≈176 / 27,5% | ≈182, janggut s.d. ≈196 / 30,6% visual | ≈182 / 28,4% |
| Garis mata y (grid) | ≈132 | ≈128 | ≈128 | ≈132 |
| Lebar kepala (bbox head) | **259** | 206 | 209 | rambut ≈174–217 (span norm.) |
| Pusat x bbox head (canvas 512, tengah 256) | **242 (−14)** | 265 (+9) | 262 (+6) | — |
| Torso bbox | y164–392, w321 | y164–392, w326 | y164–392, w294 | — |
| Span siluet y=212 (garis bahu) | 222* | 181 | 185 | ≈226* |
| Span siluet y=240 | 235* | 202 | 211 | ≈245* |
| Belt y (grid) | ≈352 | ≈352 | ≈352 | ≈352 |
| Outline median (p25–p75) | 2,0 (1–5) | **1,0 (1–4)** | 2,0 (1–6) | ≈1,6 norm. (1,2–2,8) |
| Siluet W/H full | 0,562 | 0,566 | 0,465 | 0,463 |

\* Span Heri/Kurir terkontaminasi backpack + cape/hoodie; bukan lebar bahu murni.

Kesamaan struktural terverifikasi angka: tinggi part head 205–206 (selisih
≤1 px), torso y164–392 identik di tiga karakter berpart, bbox arm/leg
hampir identik (IoU alpha leg_l Heri–Laras 0,987; arm_l 0,949), garis
mata/belt/hip/knee sejajar pada grid. Drift kepala v3 (27,3–38,8%) tidak
terulang di set ini: dagu 27,5–28,4% di luar janggut Bram.

## Yang melenceng (ditandai)

1. **Bram tidak terbaca heavy secara ukuran — MELENCENG dari variasi yang
   diizinkan.** `SKELETON-TEMPLATE-MANUSIA.md` §6 mengizinkan heavy lebar
   bahu +12% dan torso +15% dengan kepala tetap. Terukur sebaliknya: torso
   Bram w294 = −8% dari Heri (321), span y=240 Bram 211 < Heri 235, siluet
   W/H 0,465 paling ramping. Sebagian karena Bram tanpa cape/backpack,
   tetapi pauldron armor belum mengompensasi: di sheet berdampingan Bram
   terbaca seukuran/ramping, bukan heavy. Perlu part torso/arm digambar
   lebih lebar, bukan skala root.
2. **Outline Laras terlalu tipis — DI BAWAH toleransi.** Median tepi gelap
   1,0 px vs toleransi QC 1,5–3,0 px (`SKELETON-TEMPLATE-MANUSIA.md` §7)
   dan vs Heri/Bram 2,0 px. Di ukuran tampil kecil Laras akan terbaca lebih
   pudar/lembut dari dua lainnya. Kurir Bumi ≈1,6 px ternormalisasi juga di
   batas bawah — bila part-nya nanti digambar dari concept ini, outline
   perlu ditebalkan ke ≈2 px pada skala 640.
3. **Janggut Bram melewati batas dagu visual — TIPIS MELENCENG.** Dagu
   anatomis ≈182 sesuai template, tetapi ujung janggut ≈196 = dagu +14,
   melewati aturan §5 butir 5 (maks dagu +12 = 194). Kepala visual Bram
   30,6% vs template 28,4%. Selisih kecil (±8 px ketidakpastian grid),
   tetapi arahnya sama dengan kegagalan Bram v3 (kepala 38,8%) — jangan
   dibiarkan membesar di iterasi berikutnya.
4. **Kepala Heri jauh lebih lebar + tidak di tengah — RISIKO PIVOT.**
   Bbox head Heri w259 vs Laras 206/Bram 209 (+25%) dan pusat x 242
   (geser −14 dari tengah canvas 256; Laras +9, Bram +6). Rambut spike +
   bedroll ikut masuk part head. Bila pivot head di x=256, rotasi kepala
   Heri akan mengayun tidak simetris dibanding karakter lain. Perlu
   dipastikan bedroll bukan bagian part head, atau pivot dikoreksi per
   karakter dan dicatat.
5. **Kurir Bumi belum bisa lolos QC skeleton — BLOCKED oleh aset.**
   Hanya concept RGB tanpa alpha/part; kepala terbaca lebih sempit dari
   Heri isekai (span rambut ternormalisasi ≈174 pada y=64 vs rambut Heri
   canon 205) meski dagu/mata/belt sejajar. Proporsi kepala:badan vertikal
   oke (≈28,4%), tetapi lebar kepala, lebar bahu murni, dan pivot tidak
   dapat diverifikasi sampai part transparan 512×640 dibuat.
6. **Dua dokumen template tidak sepakat — GATE AMBIGU.** 
   `SKELETON-TEMPLATE-MANUSIA.md` §3/§7: mata 140, dagu 188, bahu y240,
   belt 346. `docs/skeleton-manusia.md`: mata 122, dagu 182, bahu 212,
   belt 352. Aset terukur mengikuti dokumen kedua (bahu ≈212, belt ≈352,
   dagu ≈182, part head berakhir y210). Selama keduanya hidup, QC
   berikutnya bisa meloloskan/menggagalkan karakter yang sama. Koordinator
   perlu menetapkan satu sumber kanonis dan menandai yang lain usang.
   Laporan ini menilai terhadap angka aset/`skeleton-manusia.md` untuk
   landmark vertikal, dan toleransi §7 dokumen pertama untuk outline/kepala
   karena dokumen kedua tidak memuat toleransi.

## Vonis per karakter (proporsi statis saja)

| Karakter | Skor proporsi | Vonis |
|---|---|---|
| Heri isekai | 90 | Template itu sendiri; cacat hanya lebar/pusat part head (temuan 4) |
| Laras | 86 | Lolos proporsi; outline di bawah toleransi (temuan 2) |
| Bram | 80 | Belum lolos sebagai heavy; janggut tipis melewati batas (temuan 1, 3) |
| Heri Kurir Bumi | 82 (concept) | Vertikal sejajar template; belum terverifikasi sebagai part (temuan 5) |

Skor adalah penilaian QC reviewer dari angka di atas, bukan hasil smoke
test. Uji rotasi sendi (§5 butir 3), rig Godot, dan tampilan in-game
**belum** diverifikasi di tugas ini.

## Rekomendasi urut dampak (belum dikerjakan)

1. Tetapkan satu dokumen template kanonis (temuan 6) sebelum menggambar
   karakter berikutnya.
2. Gambar ulang part torso/arm Bram lebih lebar (+12% bahu) dan pangkas
   janggut ke ≤194.
3. Tebalkan outline Laras ke median ≈2 px; terapkan hal sama saat part
   Kurir Bumi dibuat, sekalian lebarkan rambut/kepala mendekati Heri.
4. Pisahkan bedroll dari part head Heri atau koreksi pivot head-nya.

---

# QC ULANG 4 PRIORITAS GUREN — MENGGANTIKAN PENILAIAN DI ATAS (2026-12-27)

Penilaian di atas menilai Laras/Bram/Kurir — bukan 4 prioritas Guren.
Bagian ini yang berlaku. Status: **Implemented & Verified** desktop
(render+smoke+validator); belum integrasi gameplay, menunggu Guren.

Empat prioritas: Heri, penjaga gerbang, wanita mirip kakak, anak
perempuan twin-tails skala root 0,65. Template 640: dagu 182,
bahu 212, belt 352, hip 370, knee 500.

| Karakter | Full bbox | Head bbox | Pusat x head | Span bahu y212 | Span belt y352 |
|---|---|---|---|---|---|
| Heri porter | x79–432 y5–634 | x112–370 y5–209 | 241 (−15 bedroll) | 222 | 319 cape |
| Heri kolor | x133–381 y3–636 | x155–365 y3–209 | 260 (+4) | 139 kaos | 227 |
| Penjaga | x85–426 y3–637 | x159–337 y13–209 | 248 (−8) | 203 | 256 |
| Wanita | x89–422 y3–637 | x149–358 y3–209 | 253,5 | 161 | 280 rok |
| Anak ×0,65 | x84–427 y3–637 | x137–371 y3–209 | 254 | 216 twin-tails | 133 |

Semua head berakhir y209, torso mulai y164, full y3–637: pivot sama.
Lebar head/span beda karena rambut/bedroll/cape/rok/prop, bukan
struktur. Strip idle/run/hit (`previews/skeleton-utama-preview.png`,
`previews/skeleton-skin-preview.png`) menekuk tanpa part lepas/
placeholder; kolor kaos+celana pendek sopan utuh (celana ikut torso,
torso tidak dikurangi kapsul lengan agar bahu kaos tanpa garis gelap).
Label preview terpotong/tertimpa diperbaiki.

Skema disatukan: id kanonis `canon, porter_isekai, kurir_bumi,
kolor, porter_desa` untuk runtime+mapping+validator; id lama
`bumi/piyama_kolor/isekai` dihapus. Validator OK ready=8 pending=0;
skeleton smoke 73/73. Catatan: `main.gd` parse error baris 2736
(tim lain) di luar tugas ini.
