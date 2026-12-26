# Skeleton Template Manusia (v4) — dari Heri Canon

Status: **Implemented but Not Verified** (template + pengukuran selesai; belum ada
karakter yang di-rig di Godot dan belum diintegrasikan ke build).
Keputusan pengguna 2026-12-27: chibi v3 ditolak karena ukuran kepala manusia
beda-beda dan struktur proporsinya tidak sama dengan MC Heri. Semua karakter
manusia berikutnya memakai **satu skeleton bersama di Godot** yang diturunkan
dari template terukur Heri di dokumen ini. Variasi karakter = kostum, rambut,
wajah, lebar badan dalam toleransi, dan skala root — bukan proporsi internal baru.

Artefak:

- Overlay landmark + bone di atas Heri: `concepts/skeleton-v4/template-overlay-heri.png`
- Sheet perbandingan proporsi v3: `concepts/skeleton-v4/perbandingan-proporsi-v3.png`
- Script pengukuran reproduksibel: `concepts/skeleton-v4/measure_skeleton.py`
  (output angka: `concepts/skeleton-v4/measurements.json`)

## 1. Metode pengukuran

1. **Programatik**: alpha bbox (ambang alpha > 32), span alpha per baris
   landmark, ketebalan outline tepi gelap, rasio lebar/tinggi siluet.
2. **Landmark anatomis** (chin, mata, bahu, belt, hip, knee, ankle): dibaca pada
   grid overlay 32 px dari sprite yang dinormalisasi, dicatat sebagai tabel di
   script agar dapat diaudit. Masker kulit HSV dipakai sebagai cross-check
   posisi chin (lebar run kulit runtuh di bawah rahang), bukan penentu tunggal:
   kostum tan/emas, janggut Bram, dan helm Prajurit mengontaminasi masker kulit.
   Ketidakpastian landmark grid ≈ ±4 px pada skala 640.
3. **Normalisasi**: tinggi badan = puncak kepala (rambut/helm) → telapak kaki
   = **640**. Prop yang menjulang di atas kepala tidak menentukan skala:
   ujung tombak Prajurit berada di y=0 bbox tetapi puncak helmnya di y=68
   (terverifikasi dari lompatan span alpha), jadi seluruh angkanya diskalakan
   ulang dari y=68. Ini penting: men-scale sprite dari alpha bbox membuat
   badan Prajurit tampil ~11% lebih kecil dari karakter lain.

## 2. Bukti drift chibi v3

Semua angka pada tinggi badan = 640. Heri adalah acuan.

| Karakter | Kepala (px / %) | Mata y | Lebar wajah | Bahu y | Belt y | Hip y | Knee y | Ankle y | Kaki hip→telapak | Siluet W/H |
|---|---|---|---|---|---|---|---|---|---|---|
| **Heri (canon)** | **188 / 29,4%** | **140** | **134** | **240** | **346** | **376** | **504** | **584** | **264** | 0,562* |
| Laras | 192 / 30,0% | 138 | 112 | 232 | 330 | 368 | 504 | 588 | 272 | 0,458 |
| Taji | 204 / 31,9% | 158 | 105 | 228 | 368 | 400 | 505 | 585 | 240 | 0,518 |
| Bram | 248 / 38,8% | 176 | 180 | 268 | 392 | 428 | 522 | 580 | 212 | 0,725 |
| Prajurit | 175 / 27,3% | 134 | 121 | 206 | 313 | 354 | 474 | 564 | 286 | 0,493 |
| Penyabot | 238 / 37,2% | 172 | 160 | 262 | 410 | 442 | 532 | 600 | 198 | 0,520 |
| Rovan | 198 / 30,9% | 140 | 140 | 228 | 332 | 368 | 500 | 580 | 272 | 0,481 |

\* W/H Heri terinflasi cape + backpack; bukan lebar badan.

Rentang drift antar chibi v3 (tanpa Heri): tinggi kepala **27,3–38,8%**
(rentang 11,5 poin persen, simpangan baku 4,0), garis mata y134–176
(rentang 42 px), hip y354–442 (rentang 88 px = 13,8% tinggi badan), lebar
wajah 105–180 (rentang 75 px), panjang kaki 198–286 px. Kesimpulan yang
didukung angka: keluhan pengguna benar dan terukur — Bram dan Penyabot
berkepala ±9 poin persen lebih besar dari Heri dengan kaki ±60 px lebih
pendek, Prajurit justru berkepala lebih kecil dengan torso terkompresi ke
atas, dan tidak ada dua karakter yang berbagi garis mata/hip yang sama.
Laras dan Rovan paling dekat ke Heri (kepala +0,6 dan +1,5 poin).

Catatan kejujuran ukur: lebar wajah Laras/Taji lebih sempit sebagian karena
wajah 3/4 view, bukan murni proporsi; chin Bram adalah ujung janggut
(kepala visual yang dilihat pemain); knee Laras tertutup dress (estimasi).

## 3. Heri canon terukur (acuan template)

File `assets/sprites_v8_canon/heri_front_isekai.png`: canvas 364×640, alpha
bbox (5,5)–(359,635), ukuran bbox 354×630, fill ratio alpha 0,589.
Dinormalisasi tinggi badan = 640 (faktor 1,016), pusat badan x≈188 dari kiri bbox.

| Landmark | y (dari puncak rambut) | % tinggi | Catatan ukur |
|---|---|---|---|
| Puncak rambut | 0 | 0 | spike rambut |
| Puncak tengkorak | 10 | 1,6 | di bawah spike |
| Hairline | 104 | 16,3 | |
| Garis mata | 140 | 21,9 | tengah kacamata/mata |
| Mulut | 168 | 26,3 | |
| Chin | 188 | 29,4 | kepala siluet 188; kepala anatomis tengkorak→chin 178 = **27,8% ≈ 28%** |
| Bahu (sendi) | 240 | 37,5 | sendi x = pusat ±78; lebar sendi-sendi 156 (24,4%) |
| Elbow | 332 | 51,9 | x = pusat ±92 |
| Belt (tengah) | 346 | 54,1 | pita belt y332–360 |
| Hip (sendi) | 376 | 58,8 | sendi x = pusat ±40; lebar luar pelvis ≈148 |
| Wrist | 396 | 61,9 | x = pusat ±90; ujung jari y≈428 |
| Crotch | 448 | 70,0 | |
| Knee | 504 | 78,8 | x = pusat ±54 |
| Ankle | 584 | 91,3 | x = pusat ±55; atas boot y≈544 |
| Telapak | 640 | 100 | |

Lebar: wajah 134 (20,9% tinggi), rambut maksimum 205 (span alpha y=80:
86–291), span alpha y=140 (wajah+rambut) 158. Span alpha di bawah y=168
terkontaminasi backpack (kiri) dan cape, jadi tidak dipakai sebagai lebar
badan. Outline: tepi gelap (luminansi < 80) median **2,0 px** pada skala 640,
hadir di 95% baris tepi; dengan transisi cokelatnya terbaca 3–4 px.

## 4. Koordinat bone kanonis

Ruang template: x = 0 di garis tengah badan, y dari puncak rambut (0) ke
telapak (640), y membesar ke bawah. Kolom Godot: posisi lokal dengan root di
telapak kaki (konvensi Godot 2D, y ke bawah sehingga badan bernilai negatif).
Kolom relatif: offset terhadap bone induk untuk hierarki Node2D.

| Bone | Template (x, y) | Godot root-telapak (x, y) | Relatif ke induk | Induk |
|---|---|---|---|---|
| root | (0, 640) | (0, 0) | — | — |
| hips | (0, 376) | (0, −264) | (0, −264) | root |
| spine | (0, 300) | (0, −340) | (0, −76) | hips |
| chest | (0, 244) | (0, −396) | (0, −56) | spine |
| neck | (0, 216) | (0, −424) | (0, −28) | chest |
| head (pivot) | (0, 196) | (0, −444) | (0, −20) | neck |
| shoulder_L / _R | (∓78, 240) | (∓78, −400) | (∓78, −4) | chest |
| elbow_L / _R | (∓92, 332) | (∓92, −308) | (∓14, +92) | shoulder |
| wrist_L / _R | (∓90, 396) | (∓90, −244) | (±2, +64) | elbow |
| thigh_L / _R | (∓40, 376) | (∓40, −264) | (∓40, 0) | hips |
| knee_L / _R | (∓54, 504) | (∓54, −136) | (∓14, +128) | thigh |
| ankle_L / _R | (∓55, 584) | (∓55, −56) | (∓1, +80) | knee |

Panjang segmen: lengan atas 93, lengan bawah 64, tangan ≈32 (wrist→ujung
jari 428), paha 128, betis 80, ankle→telapak 56, hips→chest 132,
chest→pivot kepala 48, pivot kepala→puncak tengkorak 186.
Pivot head di y=196 (8 px di bawah chin) agar rotasi kepala tidak menggeser
leher keluar dari kerah. L = sisi kiri karakter (kanan layar pada front view);
tanda ∓ mengikuti itu, mirror untuk sisi sebaliknya.

Implementasi Godot yang direkomendasikan: hierarki `Node2D` biasa per bone
dengan `Sprite2D` anak yang offset-nya = pivot part (bagian 5), dianimasikan
`AnimationPlayer` pada rotasi/posisi bone. `Skeleton2D`+IK tidak diperlukan
untuk cutout front view dan hanya menambah kompleksitas; keputusan final
integrasi ada di tugas build, bukan dokumen ini.

## 5. Aturan part (canvas, pivot, overlap sendi)

Semua part digambar pada skala template 640 (boleh digambar 2× lalu
di-scale 0,5 di Godot, pivot ikut dikali). Pivot = titik rotasi bone di
dalam canvas part.

| Part | Canvas | Pivot dalam canvas | Isi / batas |
|---|---|---|---|
| head | 256×224 | (128, 196) | rambut+wajah+leher stub selebar 48 sampai y=224 template |
| torso | 224×200 | (112, 164) | template y212–412, x ±112; termasuk pelvis/hem sampai y=412 |
| upper_arm | 96×128 | (48, 24) | elbow di (34, 116) untuk L, mirror R |
| forearm_hand | 80×128 | (40, 20) | wrist di (42, 84), ujung jari y≈120 |
| thigh | 112×168 | (56, 24) | knee di (42, 152) untuk L, mirror R |
| shin_boot | 128×164 | (64, 20) | ankle di (63, 100), telapak y=156 |
| cape/backpack/prop | bebas | anchor di chest (0, 244) atau wrist | bukan bagian skeleton; jangan mengubah skala badan |

Aturan overlap agar tidak bolong saat rotasi:

1. Setiap sendi punya **cakram overlap** yang digambar penuh pada part anak
   dan part induk: bahu r=20, elbow r=16, wrist r=14, hip r=22, knee r=18,
   ankle r=16, leher r=20. Part anak memanjang melewati pivotnya ke arah
   induk sejauh radius itu; part induk menggambar cap lingkaran penuh di
   sendi (bukan potongan lurus).
2. Outline gelap hanya pada **siluet luar**. Tepi overlap interior tidak
   diberi outline dan diisi warna kostum/kulit sendi, supaya rotasi tidak
   memunculkan garis ganda atau celah transparan. Feather alpha tepi ≤1 px.
3. Uji rotasi wajib sebelum part diterima: shoulder ±35°, elbow −10°..−70°
   (tekuk), hip ±30°, knee 0..+60°, head ±12° — tidak boleh ada lubang
   transparan di cakram sendi pada sudut mana pun dalam rentang itu.
4. Z-order front view (belakang→depan): cape/backpack, lengan jauh, kaki
   jauh, torso, kaki dekat, lengan dekat, head, prop tangan dekat.
   "Jauh/dekat" ditetapkan per karakter dan tidak ditukar di tengah animasi.
5. Rambut/helm boleh melebihi lebar wajah, tetapi puncak tengkorak tetap di
   y=10±6 dan siluet rambut tidak lebih dari 16 px di atas tengkorak.
   Janggut/helm dihitung sebagai bagian kepala visual: ujung bawahnya tidak
   boleh melewati chin +12 (kasus Bram v3: +60, ditolak).

## 6. Variasi karakter yang diizinkan

Skeleton sama untuk semua manusia. Yang boleh beda, di luar itu ditolak QC:

- **Skala root** 0,95–1,05 untuk beda tinggi antar karakter (mis. Penyabot
  1,03, Prajurit 0,97). Skala root mengubah semua ukuran seragam; proporsi
  internal tidak berubah.
- **Lebar badan**: heavy (Bram) lebar bahu sendi-sendi sampai +12% (156→175)
  dan lebar torso +15% lewat gambar part lebih lebar, **kepala tetap 28%**;
  slim/scout −8%; perempuan bahu −8%, pelvis +6%. Panjang segmen tidak berubah.
- Rambut, wajah, kostum, warna kulit, prop: bebas, selama landmark bagian 7 lolos.
- Monster/non-manusia tidak memakai template ini.

Contoh koreksi yang dituntut template terhadap v3: Bram kepala 248→188
(−60 px), wajah 180→≤148, hip 428→376; Penyabot kepala 238→188, hip
442→376; Taji kepala 204→188, hip 400→376; Prajurit torso dinaikkan ke
garis template (hip 354→376) dan skala dihitung dari puncak helm, bukan
ujung tombak.

## 7. Toleransi QC (gate per karakter)

Diukur pada pose netral front view, tinggi badan dinormalisasi 640 dari
puncak kepala ke telapak, dengan script yang sama (`measure_skeleton.py`
diperluas tabel landmark karakter baru). Semua baris harus lolos; satu gagal
= part digambar ulang, bukan toleransi dilonggarkan.

| Ukuran | Target kanonis | Toleransi |
|---|---|---|
| Kepala anatomis (tengkorak→chin) | 179 px = **28%** tinggi | **±1,5 poin %** (±10 px) |
| Kepala siluet (rambut→chin) | 188 px = 29,4% | ±10 px, dan rambut ≤16 px di atas tengkorak |
| Garis mata y | 140 | ±8 px |
| Lebar wajah | 134 | ±14 px (3/4 view: −20 px diizinkan) |
| Bahu y / lebar sendi-sendi | 240 / 156 | ±10 px / sesuai variasi bagian 6 |
| Belt y | 346 | ±10 px |
| Hip y | 376 | ±10 px |
| Knee y / ankle y | 504 / 584 | ±10 px / ±8 px |
| Panjang kaki hip→telapak | 264 | ±12 px |
| Outline siluet | inti gelap 2 px, terbaca 3–4 px | median tepi gelap 1,5–3,0 px |
| Pivot part | sesuai tabel bagian 5 | error ≤2 px |
| Celah sendi saat rotasi | tidak ada | uji sudut bagian 5 butir 3 |

Pembanding: drift v3 pada kepala mencapai 11,5 poin persen; toleransi
±1,5 poin membuat rentang maksimum antar karakter 3 poin — cukup rapat
untuk terbaca satu keluarga gaya, cukup longgar untuk gambar tangan/AI
yang dibersihkan manual.

## 8. Yang belum terverifikasi

- Belum ada part karakter yang digambar mengikuti template ini dan belum
  ada rig Godot; angka pivot/overlap adalah spesifikasi turunan ukuran
  Heri, bukan hasil uji rotasi nyata. Status: Implemented but Not Verified.
- Landmark grid ±4 px; bila nanti ada sprite Heri resolusi lebih tinggi,
  ukur ulang dan perbarui tabel bagian 3 sebelum menggambar massal.
- Template ini front view. Pose lari dari belakang (run cycle Heri) butuh
  pemetaan part belakang tersendiri dengan panjang segmen yang sama.
