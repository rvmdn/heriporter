# QC Report — Heri Porter: Antar Paket! (MVP)

Tanggal: 2026-12-25. Semua bukti di bawah dari hasil nyata di VM ini.
Screenshot dari render desktop Xvfb 720×1280, **bukan** perangkat fisik.
Audio tidak teruji dengar di Xvfb (tidak ada audio device; file WAV
sintesis ada dan dipanggil kode, bunyi nyata belum terverifikasi).

## Toolchain

- Godot 4.8.stable.official.6b1d9928d (SHA512 resmi terverifikasi untuk
  editor + export templates). Riset awal menyebut 4.7.x; verifikasi
  godotengine.org menunjukkan stabil terbaru 4.8.
- Temurin OpenJDK 17.0.21.1+2.
- Android SDK: platform-tools, build-tools 36.1.0 (+35.0.0 untuk subproject
  dataLib template), platforms android-36, NDK 29.0.14206865, cmake 3.22.1.
- Gradle 8.14.5, AGP 8.13.2, Kotlin 2.1.21 (dari template Godot 4.8).
  Dependensi Gradle di-mirror lokal (`tools/mirror_maven.py`) karena
  Java/Gradle tidak bisa melewati proxy egress VM; build AAB offline.

## Verifikasi otomatis

- Import headless: bersih, tanpa SCRIPT ERROR.
- Smoke test `tests/smoke_test.gd`: **81/81 lulus** pada build iterasi
  terarah v0.4.0 (65 setelah siklus 1, +16 padding/redesign siklus 2) — struktur 20 stage, pindah lajur, tabrakan mengurangi kondisi,
  selesai/gagal, paket rapuh lebih besar penaltinya dari reguler,
  save/load, beli upgrade, order harian deterministik per tanggal, event
  pin/gate, transisi tertembak→Lv.0, skill dash/perisai/lempar, boss
  menang 2 fase / kalah / inti tertutup tidak bisa dilempar, bintang-3
  Stage 3 tercapai tanpa dash, slack campaign minimal 4 detik walau
  overweight tanpa upgrade, slow tabrakan, lempar memakai stamina dan
  menghancurkan rintangan saat proyektil tiba, slack order harian ≥5
  detik untuk 672 tanggal, dan invariant pola rintangan berpasangan
  tidak menutup tiga lajur. Catatan reviewer: uji invariant pola masih
  mereplikasi logika spawn di test, bukan memanggil spawn nyata.

## Build Android

| File | Ukuran | SHA256 |
|---|---|---|
| `builds/heri-porter-debug.apk` | 30.696.531 byte | `c48852e23684795d308b1401830285560d1861d32d2b3c16313536c1e63551ab` |
| `builds/heri-porter-debug-signed.aab` | 30.606.801 byte | `1a2447f634d1558398b35194b4d70c1b35e9e50c08c5d146fa9caa5447827648` |

- aapt2 badging APK: package `com.guren.heriporter.antarpaket`,
  versionCode 4, versionName 0.4.0, compileSdk 36, **minSdk 24,
  targetSdk 36**, label "Heri Porter: Antar Paket!".
- apksigner verify APK: **Verifies**, v2 true, v3 true, 1 signer (debug).
- AAB v0.4.0 dibuat ulang melalui jalur Gradle yang sama dan tetap
  **debug-signed — BUKAN siap upload.** Production upload key belum ada
  (keputusan + rahasia pengguna).

## Screenshot QC

`screenshots/`: menu, map, real (tutorial dunia nyata), laser (titik laser
bergetar di jidat Heri, merpati di kabel), birds (burung beterbangan +
paket di aspal, tanpa tubuh), transition (panel status Lv.0), isekai,
boss (inti terbuka + tombol LEMPAR SEGEL), result, how, shop. Semua
dibuat ulang dari render desktop Xvfb 720×1280 untuk v0.3.0. Store:
`store/icon-512.png` (512×512) dan
`store/feature-graphic-1024x500.png` (1024×500, komposisi sprite
boss/Heri/paket segel tanpa teks UI terpotong). Reviewer final mencatat
staging screenshot isekai/boss dan layar Cara Main belum layak dipakai
apa adanya untuk store listing.

## Cross-review tim

- **QC visual/gameplay (Fufufafa) ronde 1: rata-rata 63,9 — gate GAGAL**
  (syarat ≥85, tidak ada kategori <75). 8 temuan kritis: feature graphic
  teks tertutup; pacing mendesak matematis mustahil di stage 12/17 tanpa
  upgrade yang tidak dikomunikasikan; suara tembakan salah timing +
  auto-advance balapan dengan teks; laser terbaca di helm; status inti
  boss tidak terlihat; skill tanpa feedback stamina/cooldown; teks ganda
  hasil/transisi; screenshot store tidak realistis.
- Perbaikan diterapkan untuk kedelapan temuan (pacing dihitung ulang:
  durasi nominal stage 55–80 dtk, limit reguler ±1,35×, mendesak efektif
  ±1,15×; kapasitas awal 10 kg, tas +5 kg/level; toast antrian; suara
  tembakan hanya saat cut-to-black, cutscene manual kecuali hitam/fade;
  laser digeser ke wajah; ring berdenyut + teks status inti boss; bar
  stamina + cooldown tombol + toast penolakan; teks ganda dibersihkan;
  screenshot diambil ulang). Smoke test tetap 40/40 setelah perbaikan.
- **Re-review Fufufafa ronde 2: rata-rata 76,9 — gate tetap GAGAL**
  (naik dari 63,9; 2 kategori masih <75). Temuan utama: pemotongan teks
  (clipping) sistemik. Perbaikan lanjutan diterapkan setelahnya
  (`clip_text=false` pada label, teks prompt boss/panel peta dipendekkan,
  screenshot + build dibuat ulang, smoke tetap 40/40), tetapi **belum
  di-re-review ulang**, jadi skor 76,9 adalah skor terakhir yang sah dan
  gate dinyatakan belum lolos. Detail ronde 2: kategori 72/78/82/76/80/
  70/80; temuan kritis clipping sistemik, bintang hasil tidak ter-render
  (glyph), pacing mendesak overweight 0,94-0,96x tanpa peringatan
  pra-stage, near-miss menghitung semua lajur lain. Perbaikan lanjutan:
  bintang hasil memakai sprite star.png (terverifikasi tampil di
  screenshot), near-miss hanya lajur bersebelahan, peringatan overweight
  di panel peta, time_mult mendesak 0,82->0,86, laser dinaikkan ke jidat,
  ring boss cyan kontras, bintang dari limit efektif, sisa teks ganda
  dibersihkan. Build + screenshot dibuat ulang, smoke tetap 40/40.
- **Review kode/desain (Ganjar): tidak tersedia** — laporan subagent
  terhapus classifier keamanan dan tidak dapat dipulihkan/diulang.
  Skornya tidak dikarang; ini keterbatasan proses yang dicatat apa adanya.

### Iterasi polish — kejar gate 85 (2026-12-25)

Rubrik eksplisit yang dipakai konsisten pada re-review iterasi ini:
(1) keterbacaan UI & teks, (2) art direction & konsistensi visual,
(3) gameplay feel & pacing, (4) kejelasan tutorial & cutscene,
(5) feedback & juice, (6) HUD & safe-area, (7) kesiapan store asset.
Gate: rata-rata ≥85 dan tidak ada kategori <75. Reviewer independen:
Fufufafa (QC visual), menilai screenshot render terbaru + kode/data
pacing, bukan klaim koordinator.

- **Re-review awal build pasca-ronde-2: 76,0 — gate GAGAL.**
  Kategori 72/80/75/76/77/72/80. Temuan kritis: overlap teks peta, bar
  HP boss menimpa stamina, prompt tutorial terpotong, bintang-3
  matematis mustahil di sejumlah stage, timer terlalu longgar/
  deterministik, laser belum tepat di tengah jidat, konflik tap boss,
  ring inti boss belum terbukti, skill tidak diajarkan in-game, feature
  graphic memakai screenshot terlalu kecil.
- **Siklus perbaikan 1 → v0.2.0; re-review: 79,7 — gate GAGAL,**
  tanpa kategori <75. Kategori 78/82/78/80/82/78/80. Perbaikan utama:
  overlap peta/HUD/prompt, panel gelap di belakang bar kondisi/stamina,
  label HUD diperbesar, bar boss dipindah dengan label di dalam bar,
  limit stage diketatkan, `time_mult` mendesak 0,90, overweight ×0,92,
  slow tabrakan ×0,55 selama 1 detik, checkpoint +3 detik, dash 35
  stamina/regen 9 per detik/kecepatan 1,55×, lempar 25 stamina dengan
  proyektil visual, pola rintangan berpasangan stage ≥11, bintang-3
  menjadi kondisi ≥85% dan sisa waktu ≥5 detik, laser terpusat x360
  berakhir y398, tombol Lanjut cutscene terkunci 1,35 detik, prompt ajar
  skill, floater near-miss/koin/damage, trail dash, tap tidak lagi
  melempar segel, ring inti boss transparan berputar, bayangan kontak,
  bobbing pemain, feature graphic satu crop boss besar. Smoke 45/45.
  Sisa temuan: pola berpasangan kadang menutup tiga lajur, label menu
  tertutup tombol Suara, latar prompt/toast permanen, bola api boss
  pop-in terlalu dekat, order harian terpanjang bisa matematis minus,
  near-miss spam, lempar membunuh sebelum proyektil tiba, swipe baru
  bereaksi saat release, feature graphic memotong tombol/teks, panel
  hasil terlalu kosong, dokumentasi basi.
- **Siklus perbaikan 2 → v0.3.0; re-review final: 82,1 — gate GAGAL,**
  tanpa kategori <75. Kategori **80/84/83/82/83/81/82**. Perbaikan
  utama: `free_lane` hanya dari lajur selain lajur terisi sehingga pola
  berpasangan tidak menutup tiga lajur; label menu dipendekkan; prompt
  auto-hide 6 detik dan latar toast mengikuti timer; bola api spawn
  dari boss.y+110 dengan kecepatan entitas 350/395 px/detik dan interval
  1,7/1,3 detik; limit order harian diskalakan jarak/tipe/event/
  overweight; near-miss hanya bila baru pindah lajur <1 detik; lempar
  menghancurkan saat proyektil tiba; swipe terpicu saat drag >42 px;
  tombol skill x604 lebar 92; feature graphic komposisi sprite tanpa
  teks UI terpotong; panel hasil ditambah ringkasan; label Kondisi vs
  HP Heri dibedakan; XP order harian hanya sekali per hari. Smoke
  47/47, screenshot semua layar kunci dibuat ulang, APK/AAB v0.3.0
  terverifikasi badging/apksigner/ukuran/sha256 di atas.
- **Sisa temuan final persisnya:** (1) layar Cara Main overflow — teks
  event keluar panel/tertutup tombol Kembali dan baris Raja Iblis/
  bintang boss terpotong; (2) overlap boss — prompt, tombol LEMPAR
  SEGEL, dan bola api saling menimpa, HP Heri terduplikasi; (3) staging
  screenshot store tidak jujur secara gameplay — isekai menampilkan
  rintangan sejajar tiga lajur, bola api boss tersembunyi di belakang
  tombol segel, how tidak layak pakai; (4) juice lempar/segel belum
  tuntas — target proyektil memakai posisi lama, `doomed` memberi
  kekebalan tabrakan instan, lempar segel boss tanpa animasi proyektil;
  (5) safe-area notch/gesture belum ditangani/terverifikasi di HP
  fisik; (6) feature graphic komposisi masih lemah/kosong di tengah;
  (7) reward dasar+koin order harian bisa di-farm berulang pada hari
  yang sama dan panel hasil tidak menjelaskan bonus sudah diambil;
  (8) panel peta stage 20 berpotensi menampilkan syarat bintang-3
  kondisi/waktu padahal bintang boss dari sisa HP; (9) bintang-3 stage
  akhir ketat dan durasi stage akhir ±76–94 detik terasa panjang untuk
  runner kasual. Batas maksimum 2 siklus tercapai; iterasi dihentikan
  tanpa melunakkan rubrik. Keputusan berikutnya milik pengguna: buka
  iterasi baru untuk sisa temuan ini atau menerima risiko uji di bawah
  gate.

### Iterasi terarah v0.4.0 — kejar gate 85 (2026-12-25)

Dua siklus perbaikan dijalankan (batas maksimum iterasi). Siklus 1
(Ganjar): Cara Main 6 blok tanpa overflow, HUD boss satu sumber HP +
tombol LEMPAR SEGEL di luar jalur bola api, staging screenshot jujur,
proyektil lempar homing ke posisi terkini + `doomed` tidak lagi kebal
+ animasi proyektil segel, safe-area code-level
(`DisplayServer.get_display_safe_area()`, fallback desktop margin 0),
feature graphic komposisi baru, anti-farm koin/reward/XP order harian
(replay = 0 + penjelasan panel hasil), panel peta Stage 20 syarat
bintang dari sisa HP (≥70%/≥40%), pacing stage akhir dipendekkan
(nominal stage 1–19 kini 50,0–64,3 dtk; slack bintang-3 ≥9,2 dtk,
≥5,1 dtk walau overweight tanpa upgrade; bintang-3 kondisi ≥80% +
sisa waktu ≥5 dtk), wrapping audit semua layar, animasi rig per
bagian + strip frame `screenshots/anim-heri-run-strip.png` dan
`anim-boss-strip.png`. Smoke 65/65.

Siklus 2 (Ganjar), atas koreksi langsung pengguna "teks masih tembus
warp" dan keputusan redesign karakter diterapkan di v0.4.0: padding
dalam konsisten semua kontainer teks (label ≥12px dari border panel,
label tombol ≥10px — terukur: tips Cara Main ≥24px dari border bawah,
tombol skill pad ≥15px, HUD atas 28px dari tombol pause, bar/toast/
prompt/panel hasil/peta/shop/menu diaudit rect + screenshot penuh);
redesign Heri (syal oranye berkibar mengikuti gerak/dash, rambut spike
+ telinga, wajah penuh menu/cutscene, jaket teal reflektif dunia
nyata, jaket robek + jubah asimetris isekai, tas rangka kayu/kanvas
bertambal, paket berubah per tipe, upgrade tas/sepatu/jubah visual
bertingkat), slime tembus cahaya berinti, goblin bandana/taring/
pentungan, Raja Iblis armor berlapis/mahkota/tanduk/jubah/cakar/mata
menyala berubah fase 2/inti segel pusat perhatian; outline gelap +
cel-shading dua tingkat + rim-light; rig per bagian (kepala, syal,
lengan atas/bawah, kaki terpisah, jubah, tas); icon/feature
graphic/menu memakai desain baru. Smoke **81/81**. Screenshot 11 layar
kunci + strip animasi + store asset diambil ulang setelah build final
dan diaudit koordinator (menu/isekai/boss/how/strip dilihat sendiri:
padding bersih, syal + siklus lari per bagian terbaca).

**Skor gate v0.4.0: TIDAK TERSEDIA — gate TIDAK dinyatakan lolos.**
Laporan review independen siklus 1 tidak tersedia untuk koordinator
dan tidak dapat dipulihkan; skor sah terakhir tetap **82,1 (v0.3.0)**.
Rubrik tidak dilunakkan dan skor tidak dikarang. Penilaian gate
berikutnya membutuhkan review independen baru atas screenshot/frame
v0.4.0 final (keputusan parent/pengguna). Batas jujur art prosedural:
chibi tampak atas-belakang, jaket teal isekai sebagian tertutup
tas/jubah, tanduk boss agak seperti bilah, pentungan goblin kecil,
inti slime terbaca orb kuning; bukan ilustrasi tangan. Safe-area/
notch, rasa sentuh, FPS, audio HP fisik: **Implemented but Not
Verified**.


## Status per deliverable

- Gameplay MVP 20 stage + arc tutorial→tertembak→Lv.0→boss:
  **Partially Implemented** — v0.4.0 smoke 81/81 dan screenshot render
  desktop terverifikasi, tetapi skor gate v0.4.0 tidak tersedia
  (review independen tidak dapat dipulihkan); skor sah terakhir 82,1.
- APK debug v0.4.0 target SDK 36: **Implemented & Verified**
  (badging+apksigner+ukuran+sha256).
- AAB Gradle debug-signed v0.4.0: **Implemented & Verified** sebagai
  bukti jalur build; **bukan** file upload.
- Rasa sentuh, performa, safe-area notch di HP fisik:
  **Implemented but Not Verified** — menunggu uji pengguna.
- Audio berbunyi di perangkat: **Implemented but Not Verified**.
- Siap closed test menurut gate internal: **Blocked** — gate v0.4.0
  belum terbukti lolos (skor tidak tersedia; sah terakhir 82,1 <85)
  dan uji HP fisik belum dilakukan. Temuan v0.3.0 (overflow, overlap
  boss, staging, juice, feature graphic) sudah diperbaiki + padding
  teks + redesign karakter, menunggu review independen baru.
- Siap Play Store: **Blocked** — production upload key belum dibuat,
  uji perangkat fisik belum, privacy policy URL publik belum tersedia,
  IARC/Data Safety belum selesai, closed test wajib 12 tester/14 hari
  (akun personal pasca-Nov 2023, belum pernah rilis) belum dijalankan.

### Review QC visual independen v0.4.0 (Fufufafa, 2026-12-25)

Review baru atas screenshot final v0.4.0 (menu, map, real, laser, birds,
transition, isekai, boss, result, how, shop, strip animasi Heri/boss,
icon, feature graphic) yang dilihat reviewer sendiri pada ukuran penuh,
plus data pacing/smoke 81/81 di atas. Rubrik 7 kategori yang sama,
gate rata-rata ≥85 dan tidak ada kategori <75.

| Kategori | v0.3.0 | v0.4.0 |
|---|---:|---:|
| Keterbacaan UI & teks | 80 | **87** |
| Art direction & konsistensi visual | 84 | **86** |
| Gameplay feel & pacing | 83 | **86** |
| Kejelasan tutorial & cutscene | 82 | **87** |
| Feedback & juice | 83 | **84** |
| HUD & safe-area | 81 | **85** |
| Kesiapan store asset | 82 | **86** |
| **Rata-rata** | **82,1** | **85,9** |

**Verdict: gate 85 LOLOS (tipis), tidak ada kategori <75.**

Temuan per kategori:
1. UI & teks (87): tidak ditemukan teks menembus/menempel border di
   semua layar — tips Cara Main kini di dalam panel dengan padding,
   label Perisai/Dash di dalam tombol, HUD atas berjarak dari pause,
   wrapping Cara Main ber-seksi rapi. Minor: toast + dialog pelanggan
   bertumpuk menutup jalur bawah (real/isekai), pesan inti boss
   terduplikasi (HUD + panel bawah), panel hasil kosong di tengah,
   catatan bintang boss di peta menggantung di atas panel info.
2. Art (86): redesign terbaca — syal oranye signature, rambut spike +
   wajah Heri di menu/transisi/icon, jaket teal dunia nyata, tas
   rangka kayu, slime berinti, goblin bandana/taring, boss
   armor/mahkota/inti; konsisten menu/icon/feature graphic. Major
   tersisa: jubah merah masih terbaca lempengan datar, tanduk boss
   seperti bilah, ikon shop (sepatu/jubah) janggal, latar berulang
   sederhana, Heri di panel hasil tertutup panel/tombol.
3. Gameplay & pacing (86): data pacing kuat (stage 50,0–64,3 dtk,
   slack bintang-3 ≥9,2 dtk, ≥5,1 dtk overweight tanpa upgrade,
   anti-farm harian, syarat bintang boss dari sisa HP di peta);
   rintangan isekai/real terbaca dan tidak menutup tiga lajur.
   Minor: panel dialog menutup area lajur bawah saat tampil.
4. Tutorial & cutscene (87): Cara Main lengkap tanpa overflow; laser
   tepat di jidat dengan merpati di kabel, burung beterbangan + paket
   di aspal tanpa tubuh, transisi status Lv.0 eksplisit. Minor:
   cutscene masih dominan panel teks; titik laser sekilas seperti mata
   merah.
5. Feedback & juice (84): strip Heri menunjukkan siklus kaki/lengan/
   syal per bagian; strip boss idle/telegraph "!"/flash kena segel;
   HUD/toast/prompt jelas. Ini kategori terlemah: torso Heri kaku,
   perubahan bentuk syal kecil, idle boss sangat subtil — animasi
   membaik nyata dari v0.3.0 tetapi belum hidup penuh.
6. HUD & safe-area (85): tidak ada overlap/duplikasi HP boss, tombol
   LEMPAR SEGEL di luar jalur bola api, margin konsisten. Batas:
   safe-area code-level ada, tetapi notch/gesture/swipe/FPS/audio HP
   fisik belum teruji (Implemented but Not Verified) — skor menilai
   layout render, bukan perangkat.
7. Store asset (86): icon dan feature graphic memakai desain baru,
   komposisi feature graphic terisi dan teks tidak terpotong, staging
   screenshot jujur (isekai tidak menutup tiga lajur, bola api boss
   terlihat). Minor: lingkaran bulan icon besar kosong di sudut;
   screenshot masih render desktop, bukan perangkat fisik.

Batas review: screenshot render desktop Xvfb 720×1280, bukan HP
fisik; rasa sentuh, FPS, notch, dan audio tidak dinilai dari bukti
perangkat. Gate lolos tidak menghapus blocker rilis lain (uji HP
fisik, upload key, privacy policy, IARC/Data Safety, closed test
12 tester/14 hari).

### Art upgrade sprite v0.5.0 (2026-12-25, dua siklus)

Art karakter prosedural vektor diganti sprite berkualitas konsep
(`assets/sprites_v5/`, 20 sprite transparan: Heri front/run 4 frame
belakang-3/4/dash/hit/motor, slime/goblin 2 frame, boss/boss_p2/
boss_hit, ikon shop, merpati) di seluruh game: menu, gameplay dunia
nyata+isekai, boss, cutscene laser/burung/transisi, result, shop,
icon 512, feature graphic. Gameplay/pacing/padding teks v0.4.0 tidak
diubah; fallback per aktor ke rig lama bila sprite hilang.

Siklus 1 QC independen: **83,9 gate GAGAL** (UI 86, art 84,
gameplay 83, tutorial 86, feedback 83, HUD 83, store 82). Major:
motor tampak samping ambigu lajur, jurang gaya sprite vs
background/prop datar, run cycle lemah, inti boss fase 2 menyusut,
result kosong, artefak feature graphic, HUD tembus latar.

Siklus 2 memperbaiki major itu: motor belakang-3/4 sejajar lajur,
run 4 fase skala konsisten, boss_p2 inti besar siluet sama,
slime inti kristal lebar konsisten, goblin langkah terbaca, result
Heri besar, feature graphic/icon bersih, HUD opak, background/prop
shaded ringan, telegraph besar, shop pratinjau. Smoke **97/97**.

Siklus 2 QC independen: **85,4 gate LOLOS tipis** (UI 87, art 85,
gameplay 86, tutorial 85, feedback 85, HUD 85, store 85; tidak ada
<75). Tidak ada teks menembus border; tepi transparansi bersih.
Temuan sisa: jurang gaya background/prop masih terasa (major
terbesar), pembatas lajur isekai samar, laser terlihat di belakang
kepala vs teks jidat, run_0≈run_2 (2 pose efektif), idle boss
subtil, HUD atas besar, icon full-body kecil di 48dp. Screenshot
render desktop Xvfb; HP fisik **Implemented but Not Verified**.
AAB debug-signed bukan file upload; blocker rilis tetap uji HP,
upload key, privacy policy, IARC/Data Safety, closed test
12 tester/14 hari.

### Integrasi background/prop v0.6.0 (2026-12-26, catatan coding — TANPA skor)

Skor QC/gate v0.6 belum ada; bagian ini hanya catatan integrasi
untuk QC independen berikutnya, bukan penilaian kualitas.

- Aset `assets/bg_v6/` (45 final) terintegrasi di semua layar:
  tile jalan + prop sisi + obstacle mobil/truk/cone/lubang (dunia
  nyata), tile path + prop sisi + gerobak/lubang (isekai;
  slime/goblin/trap tetap v5), arena boss (dinding/gate/banner/
  pilar/lantai/magic ring alpha 0,36/brazier/kristal), `menu_bg`
  (menu, cara main, shop, result non-boss, transisi isekai),
  `isekai_far` + grass tile (peta), jalan statis + kabel
  (cutscene laser/burung). Fallback prosedural v0.5 bila aset
  hilang. Gameplay/pacing/half_h tabrakan/padding teks/sprite v5
  tidak diubah.
- Temuan sisa v0.5: pembatas lajur isekai eksplisit batu pipih
  x270/450; tombol skill x612 alpha 0,70 (sebelumnya x596/0,80),
  LEMPAR SEGEL x4..108; laser berhenti di jidat (tepi atas kepala
  tampak belakang-atas, y~318) dan teks "dada" -> "punggungnya";
  HUD atas satu panel 118px (prompt mulai y144, boss y198);
  icon close-up wajah (`tools/make_icon_v6.py`) + feature graphic
  berlatar `menu_bg`.
- Versi 0.6.0/versionCode 6 (project.godot + kedua preset).
  Export exclude `_raw/`, `_contact_sheet*`, `_mock_preview`,
  `_tile_test`, screenshots/, concepts/ — terverifikasi dari isi
  APK dan AAB (tidak ada file tersebut; 45 aset bg_v6 masuk).
- Smoke test **108/108** (termasuk aset v6 termuat, obstacle v6,
  posisi tombol skill/HUD ringkas, laser di jidat, versi/exclude).
- Screenshot 11 layar + 3 strip animasi dirender ulang (Xvfb
  720x1280) dan diaudit visual oleh coding agent; perbaikan audit:
  banding gradasi menu, matahari/bulan prosedural di peta,
  bayangan kontak Heri transisi.
- Build: APK debug 40.738.438 byte SHA256
  `48f1cfda7b8d3cec46a154335d1b48556c2c16a0892616496be5ea0e9ffad33f`;
  AAB debug-signed 40.645.344 byte SHA256
  `47a9809500ad6a1b2c53635efe2aa672268c03e389e44d607c4026c079627e1d`.
  Badging: versionCode 6, versionName 0.6.0, minSdk 24,
  targetSdk 36. apksigner: Verifies (v2+v3, 1 signer debug).
- Keterbatasan jujur: HP fisik belum terverifikasi (Implemented
  but Not Verified); AAB debug-signed bukan file siap upload;
  seam vertikal samar di tengah lantai boss dan pengulangan pola
  tile tiap 600px masih bisa terlihat saat diam.

### Review QC visual independen v0.6.0 siklus 1 (Fufufafa, 2026-12-26)

Reviewer tidak ikut membuat art/integrasi v0.6. Bukti yang dilihat
sendiri pada ukuran penuh: menu, map, real, laser, birds, transition,
isekai, boss, result, how, shop, strip animasi Heri/boss/obstacle,
`store/icon-512.png`, `store/feature-graphic-1024x500.png`, plus
before/after `screenshots/before_v05/` (real, isekai, menu, boss)
vs render baru, crop zoom tombol skill/laser/lantai boss, dan icon
yang diperkecil ke 48px lalu diperbesar untuk menilai keterbacaan
48dp. Rubrik 7 kategori yang sama; gate rata-rata ≥85 dan tidak ada
kategori <75. Batas: screenshot render desktop Xvfb 720×1280, bukan
HP fisik — skor HUD menilai layout render; rasa sentuh, FPS,
notch/gesture, dan audio perangkat tetap **Implemented but Not
Verified**. Smoke 108/108 dan build v0.6.0/versionCode 6/target SDK
36 diambil dari catatan integrasi di atas, bukan diuji ulang di sini.

| Kategori | v0.5.0 | v0.6.0 siklus 1 |
|---|---:|---:|
| Keterbacaan UI & teks | 87 | **86** |
| Art direction & konsistensi visual | 85 | **87** |
| Gameplay feel & pacing | 86 | **87** |
| Kejelasan tutorial & cutscene | 85 | **86** |
| Feedback & juice | 85 | **85** |
| HUD & safe-area | 85 | **87** |
| Kesiapan store asset | 85 | **84** |
| **Rata-rata** | **85,4** | **86,0** |

**Verdict: gate 85 LOLOS, tidak ada kategori <75. Kategori terlemah:
kesiapan store asset (84), disusul feedback & juice (85).** Lolos
gate bukan berarti siap upload: icon punya cacat komposisi major
(lihat kategori 7) yang harus diperbaiki sebelum listing, dan
blocker rilis lama (uji HP fisik, production upload key, privacy
policy URL, IARC/Data Safety, closed test 12 tester/14 hari) tidak
berubah.

Before/after terkonfirmasi nyata, bukan klaim: jalan/path/lantai
boss yang di v0.5 datar kini bertekstur dan berprop detail; HUD dua
panel bertumpuk menjadi satu panel ringkas; pembatas lajur isekai
kini batu pipih eksplisit di kedua garis lajur; tombol skill pindah
ke tepi kanan dan tidak lagi menutup tengah lajur kanan. Jurang
gaya background/prop vs sprite karakter — major terbesar v0.5 —
**tertutup sebagian besar**: menu, dunia nyata, isekai, dan arena
boss kini satu level detail dengan sprite. Sisa jurang berpindah ke
elemen vektor datar yang belum diganti (trap lingkaran sihir, bola
api boss, koin, paket di birds/feature graphic) dan ke peta yang
masih gelap-datar.

Temuan per kategori (major = perbaiki di siklus 2; minor = poles):

1. **UI & teks (86, turun 1).** Tidak ditemukan teks menembus atau
   menempel border di semua kontainer (menu, peta, HUD, prompt,
   dialog, panel status/transisi, result, Cara Main, shop) —
   padding v0.4/v0.5 bertahan. Turun karena background baru yang
   ramai menurunkan kontras teks tanpa panel: major-minor subjudul
   menu "Kurir dunia nyata → …" putih di atas langit peach nyaris
   menyatu di tengah (di v0.5 putih di atas biru terbaca lebih
   baik); teks "Order harian" dan footer menu di atas rumput juga
   tanpa alas. Minor: label Dash/Perisai tidak terpusat di tombol
   (Perisai mepet border kanan tombol), padding teks LEMPAR SEGEL!
   tipis kiri-kanan, ikon Jubah Pelindung di shop meluber keluar
   kotak ikonnya, jubah/syal Heri di result meluber lingkaran
   potret (terbaca disengaja, tapi tidak rapi).
2. **Art direction (87, naik 2).** Menu/isekai/dunia nyata/boss
   kini kohesif dan karakter tidak kalah oleh background: syal
   oranye dan siluet Heri tetap titik fokus, obstacle terbaca di
   atas tekstur. Tepi transparansi prop bersih, tanpa fringe putih.
   Seam: tile jalan dan path tidak menunjukkan garis sambungan
   keras; lantai boss ada seam vertikal samar di tengah dan pola
   tile berulang terlihat saat diam (sesuai catatan integrasi).
   Major sisa: (a) perspektif prop sisi campur — fasad rumah tampak
   depan berderet di tepi jalan top-down, rumah/gubuk/lentera
   isekai juga tampak depan, berulang dengan pola yang mudah
   dikenali (rumah kuning/oranye bertumpuk di kanan jalan);
   (b) peta masih rumput hijau sangat gelap hampir hitam dengan
   siluet kastil, jauh di bawah level detail layar lain;
   (c) Heri di transition melayang di atas trotoar tanpa bayangan
   kontak yang terbaca dan skalanya raksasa vs rumah; panel
   result menyisakan bintang pucat besar dan ruang kosong.
3. **Gameplay feel & pacing (87, naik 1).** Pacing tidak berubah;
   keterbacaan naik: mobil kuning, cone, slime, goblin jelas
   sebagai obstacle dan tidak menutup tiga lajur; pembatas batu
   isekai membuat lajur terbaca walau batunya sekilas seperti
   telur/topi jamur. Tombol skill di tepi hanya menimpa strip
   tepi path, bukan pusat lajur kanan. Minor: lubang jalan terbaca
   lubang hitam besar (lebih "sumur" daripada lubang aspal) dan
   koin di real tertangkap edge-on sangat tipis; garis lajur boss
   lavender di atas lantai ungu kontrasnya rendah; prop sisi yang
   ramai di dunia nyata sedikit bersaing dengan obstacle, tapi
   lajur tetap bersih.
4. **Tutorial & cutscene (86, naik 1).** Prompt dan Cara Main
   bersih tanpa overflow; burung beterbangan + paket di aspal
   tanpa tubuh sesuai staging. Laser membaik: titik merah kini di
   tepi depan-atas kepala, tetapi dari tampak belakang-atas titik
   itu masih terbaca di ubun-ubun/rambut, belum meyakinkan sebagai
   jidat yang disebut teks — jidat memang tidak terlihat dari
   sudut ini, jadi pilihannya geser titik setengah keluar siluet
   rambut di garis depan kepala atau sesuaikan kata teksnya.
   Minor: paket di birds vektor datar vs jalan detail, merpati
   kloning identik bersyal oranye, panel teks birds/transition
   besar dengan ruang kosong di bawah teks, Heri transition
   melayang (lihat kategori 2).
5. **Feedback & juice (85, tetap — terlemah kedua).** Strip tidak
   berubah dari v0.5: run Heri efektif 2 pose (run_0≈run_2,
   run_1≈run_3), dash berskala lebih besar dari run (lompat skala
   saat dash mulai), hit memerahkan seluruh sprite termasuk rambut
   dan sepatu, idle boss sangat subtil, telegraph "!" dan fase 2
   lava terbaca kuat, slime squash dan goblin ayun pentungan
   terbaca dalam 2 frame. Tekstur jalan/path baru memberi referensi
   gerak yang lebih baik, tapi tanpa bukti gerak nyata skor tidak
   dinaikkan. Ini plafon berikutnya setelah store.
6. **HUD & safe-area (87, naik 2).** Satu panel ringkas terbaca:
   judul stage, waktu/jarak/tipe/koin, bar Kondisi dan Stamina
   berlabel di baris yang sama, pause di dalam panel, prompt di
   bawahnya tanpa tumpang tindih; bar HP boss terpisah dan status
   inti tidak terduplikasi. Minor: tombol skill alpha 0,70
   tembus pandang sehingga pintu gubuk terlihat menembus tombol
   Dash dan menurunkan kontrasnya; tombol skill dan LEMPAR SEGEL!
   rata tepi layar (area gesture tepi di HP fisik belum
   terverifikasi); bar Stamina jauh lebih pendek dari Kondisi
   sehingga sekilas terbaca "hampir habis" padahal penuh.
7. **Store asset (84, turun 1 — terlemah).** Feature graphic naik
   kelas: background menu_bg, judul dan subjudul terbaca penuh,
   pill "20 stage • Offline" di dalam border; minornya sambungan
   diagonal dua background terlihat di tengah, paket dan bola api
   vektor datar seperti stiker, Heri kecil dibanding boss. Icon
   close-up wajah terbaca di 48dp (wajah, rambut spike, syal
   oranye, lingkaran oranye) — tujuan perbaikan v0.5 tercapai —
   **tetapi major: pita jalan hitam miring di bawah memotong torso
   dan logo kubus, garis putus putihnya terbaca artefak/gigi di
   ukuran penuh maupun 48dp.** Perbaiki icon (buang pita jalan
   atau jadikan alas yang bersih) sebelum listing; ini satu-satunya
   cacat yang terlihat dalam sekali lihat di store. Screenshot
   render baru (menu/real/isekai/boss) layak jadi bahan listing,
   tetap dengan catatan render desktop, bukan perangkat fisik.

Prioritas siklus perbaikan 2 (satu siklus, urut dampak): (1) icon
tanpa pita jalan pemotong torso; (2) alas/outline teks menu tanpa
panel (subjudul, order harian, footer); (3) Heri transition
menapak + bayangan kontak + skala masuk akal; (4) laser di garis
depan siluet kepala atau kata teks disesuaikan; (5) peta
diterangkan/diberi detail setara layar lain; (6) ganti trap, bola
api, paket birds/feature ke gaya sprite; (7) pusatkan label tombol
skill, naikkan alpha/kontras Dash, samakan panjang visual bar
Stamina; (8) garis lajur boss lebih kontras dan seam tengah lantai
boss disamarkan.

### Perbaikan siklus 2 v0.6.0 (2026-12-26, catatan coding — TANPA skor)

Menindaklanjuti 8 prioritas reviewer siklus 1 (86,0 gate LOLOS,
store 84 terlemah) dalam satu siklus terarah. Skor siklus 2 dari
QC independen berikutnya; bagian siklus 1 di atas tidak diubah.
Gameplay/pacing/half_h tabrakan/padding teks/run cycle/idle boss
tidak diubah.

1. **Icon**: pita jalan hitam miring dibuang dari
   `tools/make_icon_v6.py`; crop diperluas s.d. dada sehingga logo
   kubus utuh, latar gradasi teal + lingkaran oranye ber-glow satu
   kesatuan. `store/icon-512.png` + `icon.png` diregenerasi;
   wajah+rambut spike+syal oranye terbaca di pratinjau 48dp.
2. **Kontras teks menu**: helper `pill_label()` (alas pill
   semi-transparan + border tipis + shadow, label inset 16px)
   untuk subjudul, judul stage di bawah MAIN, order harian,
   footer menu; juga label seksi/catatan peta dan teks bawah shop.
3. **Heri transition**: skala 0,92->0,74, posisi (118,492)->
   (122,552) kaki menapak jalan desa y~667, bayangan kontak
   diperkuat (`_soft_shadow` strength 2,1).
4. **Laser**: titik akhir y318->y302, garis depan siluet rambut
   setengah keluar siluet depan-atas kepala (terbaca jidat dari
   tampak belakang-atas); teks jidat dipertahankan, getar kecil +
   misteri salah sasaran tetap. Smoke diperketat y292-314.
5. **Peta diterangkan**: langit cerah + matahari/awan, `isekai_far`
   tanpa penggelapan, rumput tile terang (modulate ~1,0, sebelumnya
   0,48 + overlay gelap 0,34 dihilangkan), bayangan horizon;
   tombol/label tetap terbaca (pill alas label seksi).
6. **Prop shaded** (`tools/make_props_v6.py`, canvas sama):
   trap lingkaran sihir ber-bevel/gradasi radial/rune guratan,
   bola api lidah api melengkung berlapis outline gelap + bara,
   paket reguler/mendesak/rapuh + segel kotak 3D bergradasi/
   lakban/label/bayangan kontak. Feature graphic diregenerasi
   (glow boss diburamkan, sambungan diagonal tidak keras).
7. **Skill/HUD**: label Dash/Perisai/Lempar/LEMPAR SEGEL terpusat
   (alignment + margin konten simetris 6), alpha skill
   0,70->0,88 (segel 0,90), bar Stamina = Kondisi 190px,
   LEMPAR SEGEL! diperlebar x2..114, ikon jubah shop 132px tidak
   meluber kotak, alas result pill vertikal menampung jubah/syal
   Heri utuh.
8. **Arena boss**: marka lajur outline gelap + inti lavender
   terang alpha 245 (sebelumnya 150 redup), seam vertikal tengah
   lantai disamarkan (`heal_center_seam()` di `make_bg_v6.py`:
   crossfade blur + retak/pecahan samar melintasi seam).
   Minor: lantai edge-on koin 0,18->0,38; lubang jalan interior
   gradasi opak + tepi retak radial + pecahan aspal
   (`crack_hole()`); bintang result lebih hidup + watermark
   disesuaikan; panel teks story mengikuti panjang isi
   (berlabuh y1078) sehingga birds/transition tidak kosong di
   bawah.

Verifikasi: smoke **109/109** (cek baru: alpha/label terpusat
skill, bar Stamina=Kondisi; cek laser/seal disesuaikan),
screenshot 11 layar + 3 strip dirender ulang dan diaudit visual
ukuran penuh oleh coding agent (menu, transition, laser, map,
boss, isekai, shop, result, birds, real, how, icon 48dp).
Build ulang v0.6.0/versionCode 6 (versi tidak naik): APK debug
40.980.102 byte SHA256
`bfdbe25a1d6a679b562d43be1ec6b23ba96d89c24952d37e2408bd8a55664ef5`;
AAB debug-signed 40.890.708 byte SHA256
`407058a113ca7eaa3d185e672c4afd76a2d632a0cf134caec828f289373d871a`.
Badging versionCode 6/versionName 0.6.0/minSdk 24/targetSdk 36;
apksigner Verifies v2+v3, 1 signer debug (PATH java di
`build_android.sh` diperbaiki agar verifikasi tidak gagal
diam-diam). Isi APK: 45 aset bg_v6, tanpa `_raw`/screenshots/
concepts. Keterbatasan jujur: HP fisik **Implemented but Not
Verified**; AAB debug-signed bukan file siap upload; perspektif
prop sisi tampak depan, run cycle 2 pose efektif, dan idle boss
subtil (temuan siklus 1) tidak disentuh siklus ini.

### Koreksi pengguna: Dash berevolusi Teleportasi (2026-12-26, catatan coding — TANPA skor)

Setelah perbaikan siklus 2, pengguna menegaskan skill gerak
berprogress dua tahap: Dash adalah tahap awal, berevolusi menjadi
teleportasi saat Heri makin kuat. Diterapkan di v0.6.0 yang sama
(versi/versionCode tidak naik); skor siklus 2 tetap menunggu QC
independen berikutnya.

- **Dash Lv.2-7 (awal, tidak berubah)**: tombol "Dash" biru,
  melaju x1,55 + kebal 0,65 dtk, 35 stamina, ghost trail.
- **Teleportasi Lv.8+ (evolusi)**: tombol yang sama berubah label
  "Teleport" ungu (fs19, 78px di tombol 104px, padding +-13px;
  "Teleportasi" 113px tidak muat). Blink seketika tanpa meluncur:
  dasar 300px (~9 m), diperpanjang maks 460px agar mendarat di
  belakang rintangan terdekat di lajur yang sama; dunia digeser
  relatif + jarak maju setara (dibatasi target stage), posisi
  layar Heri tetap sehingga tidak keluar area main/boss (di boss
  bola api terlewati). Portal cincin sihir + glow + partikel di
  titik asal DAN tujuan, afterimage pose `heri_dash` (nama file
  sprite internal tetap) di asal, kebal 0,35 dtk, 40 stamina,
  cooldown 4 dtk (ritme mirip regen dash lama 35 stamina/9 per
  dtk, pacing/bintang tidak berubah), SFX `portal.wav`.
  Pilihan Lv.8: setelah Perisai Lv.4/Lempar Lv.6; campaign
  first-clear mencapai Lv.8 setelah stage 19 (1.745 XP), jadi
  teleport debut menjelang boss dan bisa dipakai ulang di
  replay/daily.
- **Teks**: `game_data` SKILLS dash/teleport + desc evolusi,
  prompt "Dash berevolusi menjadi TELEPORTASI!", panel hasil
  Lv.8, Cara Main "Dash Lv.2 (35) → Teleport Lv.8 (40, cooldown
  4 dtk)", pill shop, README, copy store ID/EN. Referensi Dash
  historis di laporan QC lama dan `V5-INTEGRATION-PLAN.md`
  dipertahankan sebagai riwayat (Dash tetap ada sebagai tahap
  awal).
- **Verifikasi**: smoke **127/127** (18 cek baru/berubah: kedua
  tahap, label tombol berubah + padding, blink melewati
  rintangan/bola api boss, stamina/cooldown/kebal, jarak
  terukur, portal/afterimage, prompt/panel hasil/Cara Main;
  exclude export kini juga `previews/*` di kedua preset setelah
  terdeteksi preview bocor ke APK). Screenshot isekai (tombol
  Teleport), how, boss dirender ulang; strip 4 frame
  `screenshots/anim-teleport-strip.png` (Dash awal → sebelum
  blink → blink portal asal+tujuan → sesudah) disalin ke
  `previews/preview-v06-09-teleportasi.png` (preview 01-08 tidak
  ditimpa) dan diaudit visual ukuran penuh bersama isekai/how.
  Build ulang v0.6.0/versionCode 6: APK debug 40.992.390 byte
  SHA256 `d70b2e7759958d6724c2da1f4b3c0c21fa291ad991633c8abf7f9a67e2edf07a`;
  AAB debug-signed 40.900.526 byte SHA256
  `1c1813ce2c3e83087a51506ebb2dd9536f34bab5c084fae5c6106a4171840985`.
  Badging versionCode 6/versionName 0.6.0/minSdk 24/targetSdk 36,
  apksigner Verifies v2+v3 (debug). HP fisik tetap
  **Implemented but Not Verified**; AAB bukan file siap upload.

### Review QC visual independen v0.6.0 siklus 2 FINAL (Fufufafa, 2026-12-26)

Reviewer tidak ikut membuat art/integrasi/perbaikan/teleportasi.
Bukti yang dilihat sendiri pada ukuran penuh: menu, map, real,
laser, birds, transition, isekai, boss, result, how, shop,
`anim-heri-run-strip`, `anim-boss-strip`, `anim-obstacle-strip`,
`anim-teleport-strip`, `previews/preview-v06-09-teleportasi.png`,
`store/icon-512.png` (termasuk diperkecil 48px lalu diperbesar
untuk keterbacaan 48dp), `store/feature-graphic-1024x500.png`,
plus crop zoom tombol Teleport dan laser. Rubrik 7 kategori yang
sama, tidak dilunakkan; gate rata-rata ≥85 dan tidak ada kategori
<75. Batas: render desktop Xvfb 720×1280, **bukan HP fisik** —
rasa sentuh, FPS, notch/gesture tepi, dan audio perangkat tetap
**Implemented but Not Verified**. Smoke 127/127, blink
300–460px/kebal 0,35 dtk/40 stamina/cooldown 4 dtk, dan build
v0.6.0 diambil dari catatan coding di atas, tidak diuji ulang di
sini; yang dinilai di sini adalah bukti visualnya.

| Kategori | v0.5.0 | v0.6 siklus 1 | v0.6 siklus 2 final |
|---|---:|---:|---:|
| Keterbacaan UI & teks | 87 | 86 | **88** |
| Art direction & konsistensi visual | 85 | 87 | **88** |
| Gameplay feel & pacing | 86 | 87 | **87** |
| Kejelasan tutorial & cutscene | 85 | 86 | **87** |
| Feedback & juice | 85 | 85 | **86** |
| HUD & safe-area | 85 | 87 | **88** |
| Kesiapan store asset | 85 | 84 | **87** |
| **Rata-rata** | **85,4** | **86,0** | **87,3** |

**Verdict: gate 85 LOLOS, tidak ada kategori <75. Kategori
terlemah: feedback & juice (86), disusul gameplay, tutorial, dan
store (87).** Lolos gate tetap bukan siap upload: blocker lama
(uji HP fisik, production upload key, privacy policy URL,
IARC/Data Safety, closed test 12 tester/14 hari) tidak berubah,
dan AAB debug-signed bukan file upload.

**Teleportasi (koreksi pengguna) — terbaca, belum bersih.**
Strip 4 frame membuktikan urutannya tanpa perlu caption penuh:
Dash biru + ghost trail (Lv.2) → Heri berlari menghadapi goblin
dengan tombol "Teleport" ungu → blink berportal → goblin sudah
di belakang/bawah Heri dan tombol menampilkan cooldown
"Teleport 4s". Itu terbaca **teleport, bukan lari cepat**: tidak
ada trail meluncur di antara dua posisi, rintangan berpindah ke
belakang Heri, dan cooldown tampil. Label "Teleport" terpusat di
tombol 104px dengan padding kiri-kanan ±13px (crop isekai/boss
terverifikasi, tidak menempel border), warna ungu membedakannya
dari Dash biru, dan label dua baris saat cooldown tetap di dalam
tombol. Progresi jelas di Cara Main ("Dash Lv.2 (35) → Teleport
Lv.8 (40, cooldown 4 dtk)") dan pill shop di kode sudah
"Dash Lv.2 → Teleport Lv.8 • …" — **tetapi screenshot shop.png
masih render pra-teleport** (pill lama tanpa Teleport), jadi
screenshot itu basi dan jangan dipakai untuk listing sebelum
dirender ulang. Kelemahan visualnya nyata: (a) portal asal dan
tujuan menyatu menjadi satu oval vertikal raksasa yang menelan
satu lajur penuh, bukan dua titik portal yang terpisah bersih;
(b) di dalam oval bawah, afterimage Heri bertumpuk persis dengan
goblin sehingga sekilas terbaca duplikasi/bertabrakan, bukan
"titik asal ditinggalkan"; (c) pose tujuan memakai pose dash
miring berskala lebih besar dari pose lari, jadi momen
kedatangan masih berbau lunge dan lompat skala dash lama ikut
terbawa; (d) Cara Main menyebut level/biaya/cooldown tetapi
tidak menjelaskan fungsi bedanya (blink melewati rintangan +
kebal sesaat) dan angka (35)/(40) tanpa satuan stamina eksplisit
— pemain bisa mengira Teleport hanya Dash yang lebih mahal;
(e) debut Lv.8 setelah stage 19 (catatan coding) berarti fitur
ini praktis baru terasa menjelang boss dan di replay/daily,
bukan progresi yang dialami sepanjang campaign. Poin (e) adalah
catatan pacing/desain untuk keputusan pengguna, bukan cacat
visual.

**8 prioritas siklus 1 — terverifikasi satu per satu:**
(1) Icon bersih: pita jalan pemotong torso hilang, logo kubus
utuh, wajah/rambut spike/syal oranye/lingkaran oranye terbaca di
512 maupun 48dp. (2) Kontras menu: subjudul, judul stage, order
harian, footer semua beralas pill terbaca; label seksi peta dan
teks bawah shop juga ber-pill. (3) Transition menapak: Heri
lebih kecil, kaki di trotoar desa, tidak lagi melayang raksasa.
(4) Laser di garis depan siluet: crop menunjukkan titik merah
ber-glow setengah keluar di depan rambut, searah jidat yang
disebut teks — membaik nyata, walau dari tampak belakang-atas
jidat tetap tidak terlihat langsung. (5) Peta terang: langit
cerah, rumput terang, label terbaca; tetapi peta masih grid
tombol di atas rumput datar tanpa jalur, layar terlemah secara
art. (6) Prop shaded: trap pentagram ungu ber-bevel terbaca di
isekai, bola api boss lidah api berlapis terbaca spiky di arena,
paket birds/feature graphic kotak 3D berlakban — jurang gaya
vektor datar tertutup sebagian besar, sisa rasa ikon pada bola
api/trap. (7) Label skill terpusat (Dash/Perisai/Lempar/Teleport/
LEMPAR SEGEL), alpha tombol naik (pintu gubuk masih samar tembus
di belakang Teleport tetapi teks kontras penuh), bar Stamina kini
sama panjang Kondisi. (8) Lajur boss lavender terang kontras di
atas lantai ungu; seam vertikal tengah lantai tinggal samar,
terlihat hanya bila dicari.

**Regresi:** tidak ditemukan teks menembus/menempel border di
semua kontainer termasuk label terpanjang baru "Teleport";
tepi transparansi sprite/prop tetap bersih tanpa fringe; obstacle
(mobil, cone, lubang bertepi retak, slime berinti kristal,
goblin, trap) terbaca dan tidak menutup tiga lajur; kontras HUD
satu panel bertahan. Sisa lama yang tidak disentuh siklus ini dan
tetap menahan skor: run cycle efektif 2 pose (run_0≈run_2,
run_1≈run_3), skala dash lebih besar dari run, hit memerahkan
seluruh sprite, idle boss sangat subtil, prop sisi tampak depan
berulang, batu pembatas lajur terbaca seperti telur/topi jamur,
lubang jalan masih agak "sumur", merpati kloning identik bersyal
oranye, panel result menyisakan bintang watermark pucat + ruang
kosong, tombol skill/LEMPAR SEGEL rata tepi layar (area gesture
HP fisik belum terverifikasi), dialog pelanggan menutup lajur
bawah saat tampil. Catatan file: `preview-v06-04-menu.png` dan
`preview-v06-05-menu-kontras.png` identik byte-per-byte (hash
sama, juga sama dengan menu.png) sehingga preview 05 tidak
membuktikan before/after kontras; `preview-v06-09` identik
dengan `anim-teleport-strip.png` (salinan disengaja).

Temuan per kategori:
1. **UI & teks (88, naik 2).** Semua temuan siklus 1 kategori ini
   tertutup; tidak ada teks menembus border. Minor: pill "Order
   harian" berbentuk beda dari tombol persegi di sebelahnya
   sehingga status bisa-dikliknya ambigu; layout result asimetris
   dengan ruang kosong kanan bawah.
2. **Art direction (88, naik 1).** Menu/dunia nyata/isekai/boss
   kohesif satu level detail; peta terang tetapi datar; perspektif
   prop sisi tampak depan dan pengulangan rumah/lentera tetap
   major sisa; oval portal teleport terlalu besar untuk bahasanya
   sendiri.
3. **Gameplay & pacing (87, tetap).** Keterbacaan obstacle naik
   (trap/bola api/lajur boss), teleport memberi agensi melewati
   rintangan; diimbangi portal yang sesaat menelan lajur dan
   menyembunyikan goblin di dalamnya, serta debut teleport yang
   sangat akhir. Pacing/bintang tidak berubah.
4. **Tutorial & cutscene (87, naik 1).** Laser, transition, birds,
   Cara Main bersih; progresi Dash→Teleport tercatat. Minor:
   fungsi teleport dan satuan biaya skill belum dijelaskan;
   cutscene tetap dominan panel teks.
5. **Feedback & juice (86, naik 1 — terlemah).** Teleport adalah
   juice baru yang nyata (portal asal+tujuan, afterimage,
   cooldown terbaca), tetapi oval menyatu + afterimage bertumpuk
   goblin + pose dash berskala besar membuatnya belum tuntas;
   run 2 pose dan idle boss subtil tidak berubah. Ini plafon
   berikutnya.
6. **HUD & safe-area (88, naik 1).** Panel ringkas, bar setara,
   label terpusat, cooldown Teleport terbaca. Batas: tombol rata
   tepi dan safe-area notch/gesture HP fisik belum terverifikasi.
7. **Store asset (87, naik 3).** Cacat major icon tertutup;
   feature graphic terbaca penuh, paket/bola api shaded,
   sambungan background melunak. Minor: Heri kecil dibanding
   boss, bola api masih rasa stiker, screenshot shop basi soal
   pill Teleport, semua screenshot render desktop.

Prioritas berikutnya (di luar dua siklus v0.6, urut dampak):
(1) portal teleport dua titik terpisah lebih kecil, afterimage
tidak bertumpuk rintangan, pose kedatangan skala lari;
(2) jelaskan fungsi Teleport di Cara Main/prompt evolusi
(blink melewati rintangan, kebal, satuan stamina);
(3) render ulang shop.png (dan audit kesegaran screenshot lain)
sebelum listing; (4) run cycle pose antara nyata + samakan skala
dash; (5) peta diberi jalur/detail setara layar lain;
(6) uji HP fisik (sentuh, gesture tepi, notch, FPS, audio) —
tanpa itu semua skor di atas menilai render desktop saja.

## Catatan implementasi v0.7.0 (2026-12-26, tanpa skor)

Implementer Ganjar mengikuti `docs/SKILL-TREE.md`: skill tree
15 node/3 cabang + draft seeded/pity/pending anti-reroll + kartu
pengisi; EXP menghindar threat-lock (mengelak 4/nyaris 7/nyaris
sempurna 12/dash-through 10/teleport-through 10 × jenjang),
anti-farm soft/hard cap + replay ×0,3 + daily, slow-mo perfect
dodge delta lokal, popup +EXP, bar EXP HUD (panel 142px), kurva
45+35L, EXP penyelesaian dipotong; rute stage 4–19
asal → hutan → tujuan PROPOSED + pool berbobot, debut serigala
9/bandit 11/golem 13/penyihir 15/pengawal 17; sprite v7
serigala/bandit skala faktor sama kedua frame anchor
bottom-center; golem/penyihir/pengawal obstacle lama + label
(sprite khusus belum ada); Lempar Paket menjadi Lempar Pengalih;
save v7 + migrasi idempoten; portal teleport dua oval lebih
kecil; Cara Main menjelaskan Teleport/EXP/draft.
Batas mengelak bersih vs nyaris: keluar lajur >300px sebelum
Heri = bersih, 300px..zona bahaya = nyaris (resolusi tumpang
tindih definisi dokumen).
Verifikasi implementer: smoke **170/170**; screenshot 15 layar
+ 7 strip dirender dan diaudit visual ukuran penuh (defek
footer draft/detail tree/Cara Main ditemukan dan diperbaiki,
render ulang); preview `previews/preview-v07-01..08-*.png`.
Build v0.7.0/versionCode 7: APK debug 41.554.370 byte SHA256
`ee76fbca0d8a09a99e6e17b52e8a8f5162c79d5ad1360dd2c68077cc1b2679db`,
AAB debug-signed 41.461.521 byte SHA256
`dc1fb13f1c92b26165edd1c8d6b3dd7880e0342b60c0fef48e40d5c8ab84af51`;
apksigner Verifies (v2+v3); isi paket memuat wolf/bandit v7,
tanpa `_raw`/contact sheet/screenshots/previews. AAB
debug-signed bukan siap upload; uji HP fisik belum dilakukan.
Skor QC v0.7.0: belum ada — reviewer independen berikutnya.

### Review QC visual independen v0.7.0 siklus 1 (Fufufafa, 2026-12-26)

Reviewer tidak ikut implementasi v0.7. Bukti yang dilihat sendiri pada
ukuran penuh: menu, map, tree, draft, real, transition, laser, birds,
isekai, enemies, perfect, boss, result, how, shop; strip
anim-heri-run, anim-boss, anim-obstacle, anim-teleport, anim-draft,
anim-perfect, anim-enemy; `store/icon-512.png` +
`store/feature-graphic-1024x500.png`. Preview
`previews/preview-v07-01..08-*.png` terverifikasi hash md5 identik
byte-per-byte dengan tree/anim-draft-strip/anim-perfect-strip/
anim-enemy-strip/map/anim-teleport-strip/how/enemies, jadi isinya
sudah terperiksa lewat file sumbernya dan tidak memberi bukti baru.
Kode `scripts/game_data.gd`/`scripts/main.gd` dibaca untuk fallback
musuh dan keseimbangan. Batas: render desktop Xvfb 720×1280, bukan HP
fisik; rasa sentuh, FPS, notch/gesture, audio tetap **Implemented but
Not Verified**.

**Smoke test diverifikasi reviewer sendiri** (bukan percaya klaim):
`godot --headless --path . --script tests/smoke_test.gd` →
`SMOKE-RESULT pass=170 fail=0`, exit 0. Ada WARNING 8 ObjectDB leaked
+ 3 resources in use saat exit (minor, tidak menggagalkan).

| Kategori | v0.6 final | v0.7 siklus 1 |
|---|---:|---:|
| Keterbacaan UI & teks | 88 | **86** |
| Art direction & konsistensi visual | 88 | **83** |
| Gameplay feel & pacing | 87 | **88** |
| Kejelasan tutorial & cutscene | 87 | **88** |
| Feedback & juice | 86 | **87** |
| HUD & safe-area | 88 | **86** |
| Kesiapan store asset | 87 | **86** |
| **Rata-rata** | **87,3** | **86,3** |

**Verdict: gate 85 LOLOS (rata-rata 86,3), tidak ada kategori <75.
Kategori terlemah: art direction (83).** Skor turun dari v0.6 bukan
karena sistemnya — sistem v0.7 adalah kemajuan gameplay terbesar
sejak v0.4 — tetapi karena tiga musuh jenjang akhir masih placeholder
dan dua regresi UI/HUD baru. Gate lolos tidak berarti siap rilis:
placeholder golem/penyihir/pengawal adalah blocker sebelum closed
test/listing (dokumen desain sendiri: "jangan rilis ke pemain dengan
placeholder"), ditambah blocker lama (uji HP fisik, production upload
key, privacy policy URL, IARC/Data Safety, closed test 12 tester/14
hari). AAB debug-signed bukan file upload.

**Keseimbangan sistem (dokumen + kode + smoke): masuk akal.**
EXP menghindar anti-farm berlapis dan teruji: threat lock (musuh tak
terkunci = 0), satu musuh satu bayaran kategori tertinggi, tabrakan/
perisai membatalkan, soft cap 80/120 + hard cap 130/rute (boss 60),
replay ×0,3, stage belum first-clear berhenti di kumulatif 120, quit
dari jeda membuang EXP rute. Kurva 45+35L + EXP penyelesaian yang
dipotong membuat draft pertama di tengah stage 4 dan Lv.5 sekitar
stage 10 (median desain), jadi level up terasa dalam satu rute dan
tidak perlu farming; angka median ini estimasi desain, belum
playtest manusia. Draft hanya menawarkan node terbuka
(`eligible_nodes`: prasyarat + level min + belum dimiliki), seeded +
pending anti-reroll, pity teleportasi 2 draft sehingga kasus terburuk
dimiliki sekitar stage 13–14 — jauh lebih terasa daripada debut
setelah stage 19 di v0.6, dengan syarat pemain mengambil Dash.
Tidak ada skill menyerang baru: 15 node semua kabur/pasif/evolusi,
Lempar Paket menjadi Lempar Pengalih non-menghancurkan; satu-satunya
serangan tetap lempar segel boss. Risiko sisa yang diakui desain dan
belum teruji playtest: cabang Licin penuh (badan_licin +
bayangan_paket + tak_terpegang) bisa membuat bintang-3 terlalu mudah,
jejak_portal bisa jadi mesin stamina, dan insentif perfect dodge
berlawanan dengan paket rapuh.

Temuan per kategori:

1. **UI & teks (86, turun 2).** Padding/wrapping kartu draft, skill
   tree (termasuk panel detail Teleportasi terpanjang), dan Cara Main
   bersih: tidak ada teks menembus/menempel border, deskripsi
   terpanjang muat dengan inset nyata. Regresi baru: (a) judul draft
   "NAIK LEVEL!" menimpa panel HUD yang masih terlihat di belakang
   overlay (Lv.1 dan 0/80 terbaca menembus di kiri/kanan judul) —
   overlay tidak menutup HUD; (b) kartu terpilih hanya dibedakan
   ketebalan/warna border cabang, samar dibanding kartu lain
   (tombol Ambil abu→hijau membantu, tapi sorot kartunya sendiri
   lemah); (c) bullet "•" menggantung di akhir baris panel result
   dan ruang kosong tengah-bawah result tetap ada; (d) menu makin
   padat (Skill Tree + Pilih Skill (1)) dan pill Order harian tetap
   ambigu bisa-diklik. Minor: hifenasi "slow-mo-nya" di kartu
   Insting Kurir, ikon emoji tree tidak konsisten gaya/ukuran.
2. **Art direction (83, turun 5 — terlemah).** Serigala dan bandit v7
   satu level detail dengan sprite v5/v6 (outline, shading, syal
   merah pengikat jenjang) dan terbaca sebagai musuh baru.
   **Major: golem/penyihir/pengawal belum punya sprite** — dari kode:
   golem = batu prop v6 (`isekai_rock`) + label "GOLEM", penyihir =
   goblin v5 bertinta ungu + label "PENYIHIR", pengawal = bandit v7
   bertinta gelap + label "PENGAWAL", dan pisau lemparan bandit =
   tekstur cone diputar. Itu placeholder yang terbaca memalukan di
   jenjang akhir (stage 13–19, musuh dominan di rute penutup) dan
   tidak ada satu pun screenshot yang menampilkannya, sehingga
   staging-nya tidak terverifikasi visual. Minor: frame 2 serigala
   (menerjang tegak, mulut terbuka) jauh lebih lebar/berbeda dari
   frame 1 sehingga siklusnya terbaca serangan, bukan lari; bandit
   frame 1≈2; peta masih grid tombol di rumput datar; prop sisi
   tampak depan berulang; merpati kloning bersyal oranye.
3. **Gameplay & pacing (88, naik 1).** Inti baru terbaca dari bukti:
   popup "+9 EXP Nyaris"/"+16 EXP Nyaris Sempurna!", draft 3 akar di
   Lv.1, rute asal→hutan→tujuan di panel peta, teleport Lv.5,
   telegraph serigala/bandit, tombol Pengalih. Lajur dan obstacle
   tetap terbaca, tidak menutup tiga lajur. Penahan skor: telegraph
   bandit "!" dan serigala "▼▼" sangat kecil dibanding telegraph
   boss, serigala lebar memakan hampir satu lajur penuh, dan
   pacing EXP/level belum dibuktikan sesi main manusia (smoke
   memeriksa aritmetika, bukan rasa).
4. **Tutorial & cutscene (88, naik 1).** Cara Main kini menjelaskan
   fungsi Teleport (blink melewati rintangan + kebal + satuan
   stamina), EXP dari musuh yang mengancam lajur dengan angka
   kategori, dan draft 1-dari-3 — prioritas v0.6 tertutup. Laser di
   garis depan siluet, birds, transition bersih. Minor: Cara Main
   padat satu layar; timing perfect dodge dan threat lock tidak
   diajarkan in-game selain teks; cutscene tetap dominan panel teks.
5. **Feedback & juice (87, naik 1).** Juice baru nyata: popup EXP
   berkategori, strip perfect (mendekat → keluar zona bahaya →
   slow-mo + EXP) terbaca urutannya, draft pause + "Siap…",
   cooldown Teleport terbaca. Portal teleport membaik dari oval
   raksasa v0.6 menjadi cincin lebih kecil, **tetapi belum dua oval
   terpisah yang bersih**: cincin asal/tujuan masih menyatu vertikal
   dan afterimage asal masih bertumpuk persis dengan goblin, pose
   kedatangan masih pose dash berskala besar. Run cycle efektif 2
   pose, hit memerahkan seluruh sprite, idle boss subtil — tidak
   berubah.
6. **HUD & safe-area (86, turun 2).** Bar EXP masuk panel atas
   dengan padding terjaga (track dan teks 85/115, 5/255, 35/360 di
   dalam panel), bar Kondisi/Stamina setara, label skill terpusat
   termasuk "Pengalih". Regresi: **bar EXP tidak berlabel "EXP"**
   (hanya "Lv.x" + angka), pemain baru bisa mengira itu bar
   ketiga yang misterius; panel atas lebih tinggi memakan area
   pandang; HUD menembus overlay draft (kategori 1); tombol skill/
   LEMPAR SEGEL rata tepi layar, safe-area HP fisik belum teruji.
7. **Store asset (86, turun 1).** Icon close-up dan feature graphic
   v0.6 tetap bersih dan terbaca; shop.png kini segar (pill skill
   tree), screenshot draft/tree/perfect/enemies adalah bahan
   listing baru yang jujur. Penahan: `enemies.png` praktis duplikat
   `isekai.png` (staging sama, hanya rotasi koin beda) sehingga
   tidak menambah bukti; tidak ada screenshot musuh jenjang akhir
   (karena placeholder, kategori 2); feature graphic belum
   menyebut skill tree/draft; semua screenshot render desktop.

Prioritas perbaikan satu siklus (urut dampak, konkret):

1. Sprite khusus golem, penyihir, pengawal (2 frame, gaya/skala/
   anchor sama dengan v7) + sprite pisau bandit; buang label
   GOLEM/PENYIHIR/PENGAWAL dan tinta placeholder. Tambahkan
   screenshot staging ketiganya (mis. `enemies-late.png`) agar
   terverifikasi visual — ini syarat sebelum closed test.
2. Overlay draft menutup HUD sepenuhnya (judul tidak menimpa
   Lv/EXP) dan sorot kartu terpilih yang tegas (skala/angkat +
   border emas tebal atau label "TERPILIH"), bukan hanya border
   cabang.
3. Label "EXP" eksplisit di bar HUD (mis. "Lv.5 EXP" atau label
   kecil di kiri track) tanpa melanggar padding panel.
4. Portal teleport dua cincin benar-benar terpisah: kecilkan lagi,
   afterimage asal jangan bertumpuk rintangan (geser/pudarkan
   lebih cepat), pose kedatangan skala lari.
5. Telegraph musuh diperbesar setara bahasa boss: "!" bandit dan
   penanda terjang serigala dalam lingkaran/ukuran terbaca sekilas;
   samakan lebar visual serigala antar frame.
6. Ganti staging `enemies.png` agar beda dari `isekai.png`
   (tampilkan serigala menerjang + bandit telegraph + golem baru),
   dan perbaiki bullet menggantung panel result.

---

## QC Siklus 2 FINAL v0.7.0 (independen, Fufufafa, 2026-12-26)

Metode: reviewer memeriksa sendiri ukuran penuh `screenshots/`
(draft, enemies, enemies-late, isekai, result, tree, perfect, boss,
menu, map, how, shop), strip teleport/draft/perfect/enemy, dan
`previews/preview-v07-09..14` (09–14 terbukti salinan identik
screenshot/strip terkait, hash sama). Smoke dijalankan reviewer
sendiri: `Godot_v4.8-stable_linux.x86_64 --headless --path .
--script tests/smoke_test.gd` → `SMOKE-RESULT pass=171 fail=0`,
exit 0 (WARNING 10 ObjectDB leaked + 4 resources in use saat exit,
minor). Hash diverifikasi reviewer: APK `builds/heri-porter-debug.apk`
42.338.147 byte, SHA256
`804474150d3ed068940c68783ee31d1db1acc5f7a87b0b9fc7d84bb3e88832ff`
— cocok persis klaim siklus 2. AAB debug-signed 42.245.394 byte,
SHA256 `defcffd15a7c867a47d048b0135ba674db5ebd96f8cd2a9c4d6c3d02c2e7a466`
(bukan file upload production). Batas sama: render desktop
720×1280, bukan HP fisik; rasa sentuh/FPS/safe-area/audio tetap
Implemented but Not Verified.

| Kategori | v0.6 final | v0.7 siklus 1 | v0.7 siklus 2 |
|---|---:|---:|---:|
| Keterbacaan UI & teks | 88 | 86 | **88** |
| Art direction & konsistensi visual | 88 | 83 | **88** |
| Gameplay feel & pacing | 87 | 88 | **89** |
| Kejelasan tutorial & cutscene | 87 | 88 | **88** |
| Feedback & juice | 86 | 87 | **88** |
| HUD & safe-area | 88 | 86 | **88** |
| Kesiapan store asset | 87 | 86 | **87** |
| **Rata-rata** | **87,3** | **86,3** | **88,0** |

**Verdict: gate ≥85 LOLOS (88,0), tidak ada kategori <75.
Terlemah: kesiapan store asset (87).** Melampaui v0.6 (87,3) karena
blocker art siklus 1 benar tertutup, bukan karena skor dilonggarkan.
Gate lolos ≠ siap rilis: blocker lama tetap (uji HP fisik,
production upload key, privacy policy URL, IARC/Data Safety,
pendaftaran Play Console, closed test 12 tester/14 hari).

### Status tiap temuan siklus 1

1. **Placeholder golem/penyihir/pengawal + pisau cone — TERTUTUP.**
   `enemies-late.png` menampilkan trio sprite asli (golem batu
   berlumut inti teal, penyihir jubah biru tongkat kristal, pengawal
   zirah hitam tombak panjang jubah merah) tanpa label
   GOLEM/PENYIHIR/PENGAWAL dan tanpa tinta placeholder; pisau bandit
   di `enemies.png` sprite pisau asli. File `assets/sprites_v7/`
   golem/guard/mage 2 frame + knife ada dan smoke membuktikan
   termuat. Catatan jujur: kode fallback placeholder berlabel masih
   ada di `main.gd` bila sprite hilang — tidak terpicu pada build
   ini, tetapi sebaiknya dihapus agar tidak regresi diam-diam.
   Konsistensi art: trio satu bahasa outline/shading dengan
   serigala/bandit v7 dan sprite v5/v6; golem terbaca paling besar
   sesuai jenjang, penyihir paling jenuh warnanya (biru) dibanding
   palet tanah rute — terbaca sebagai unit sihir, bukan jurang gaya.
2. **Judul draft menimpa HUD + sorot terpilih lemah — TERTUTUP
   (sisa minor).** Judul "NAIK LEVEL! Lv.1 — Pilih 1 skill" kini di
   panel gelap sendiri, tidak ada Lv/angka EXP menembus judul; kartu
   terpilih berbingkai emas tebal + badge "✓ TERPILIH" tegas.
   Sisa: teks HUD stage lama masih terlihat samar di strip atas di
   belakang overlay (di atas panel judul, tidak menimpa teks) —
   overlay belum 100% menutup HUD.
3. **Bar EXP tanpa label — TERTUTUP di game.** Screenshot segar
   (enemies/isekai/enemies-late/strip draft) menunjukkan "Lv.6 EXP"/
   "Lv.8 EXP"/"Lv.1 EXP" dan kode `hud_exp_label` global
   `"Lv.%d EXP"`; smoke menguji label + inset. Sisa bukti: 
   `perfect.png` dan `boss.png` masih screenshot lama (timestamp
   10:06 UTC, sebelum siklus 2 10:18+) yang menampilkan "Lv.3"/
   "Lv.9" tanpa EXP — inkonsistensi set screenshot, bukan bug HUD.
4. **Portal teleport menyatu — TERTUTUP sebagian besar.** Strip
   teleport kini dua cincin kecil benar-benar terpisah (asal di
   bawah goblin yang dilewati, tujuan di kaki Heri), pose kedatangan
   skala lari, afterimage tidak lagi bertumpuk rintangan. Sisa:
   cincin pucat/kontras rendah di atas tanah cokelat, mudah terlewat
   sekilas saat gameplay cepat — terbaca di strip, lemah di gerak.
5. **Telegraph musuh kecil — TERTUTUP.** "!" bandit, "▼▼" serigala,
   dan "!" pengawal kini badge lingkaran oranye besar setara bahasa
   boss, terbaca sekilas di enemies/enemies-late/isekai/strip enemy.
6. **enemies.png duplikat isekai.png + bullet result menggantung —
   TERTUTUP.** `enemies.png` staging baru (serigala + bandit
   telegraph + golem + pisau + popup perfect), beda jelas dari
   `isekai.png` (goblin + serigala + bandit); `enemies-late.png`
   bukti jenjang akhir baru. Bullet menggantung result hilang,
   baris statistik rapi dalam padding panel.

### Temuan sisa / regresi

- Tidak ada regresi visual baru yang major. Padding teks draft,
  tree (panel detail Teleportasi terpanjang), Cara Main, result,
  shop, map bersih: tidak ada teks menembus/menempel border.
- Minor lama yang tetap: menu padat + pill Order harian ambigu,
  peta grid tombol di rumput datar (art terlemah), prop sisi
  berulang, run cycle efektif 2 pose, frame 2 serigala jauh lebih
  lebar dari frame 1, hifenasi "slow-mo-nya", ikon emoji tree tidak
  konsisten, ruang kosong + bintang watermark besar di result,
  tombol skill rata tepi layar (safe-area HP belum teruji).
- Tombak pengawal membentang lintas lajur — sesuai desain sapuan
  lajur sebelah dan telegraph-nya ada, tetapi pemain harus belajar
  bahwa lajur sebelah ikut berbahaya; Cara Main belum menyebutnya.

Prioritas sisa (urut dampak):

1. Regenerasi screenshot basi (perfect, boss, dan set 10:06 lain)
   dari build final agar set store/QC konsisten menampilkan label
   EXP; feature graphic sebut skill tree/draft.
2. Kontras portal teleport dinaikkan (cincin lebih terang/tebal)
   tanpa kembali ke oval raksasa; overlay draft tutup strip HUD
   atas sepenuhnya.
3. Hapus fallback placeholder berlabel di kode; sebut sapuan tombak
   pengawal di Cara Main.
4. Blocker rilis lama: uji HP fisik, upload key production, privacy
   policy URL, IARC/Data Safety, Play Console + closed test
   12 tester/14 hari. Pacing EXP/level tetap belum playtest manusia.

## v0.8.0 — catatan implementasi (tanpa skor, menunggu reviewer independen)

- Skala chart Heri=1,00 (164 px): slime 0,45 goblin 0,65 serigala
  0,70 bandit/penyihir 0,95 pengawal 1,15 golem 2,60 Raja Iblis
  2,20; perspektif jarak monoton; hitbox golem satu lajur, spawn
  golem tidak berpasangan/menutup jalan. Bukti:
  `previews/preview-v08-18-skala-chart-canon.png`.
- Heri canon berkacamata hitam persegi di seluruh game/icon/
  feature graphic; desain lama syal oranye/jaket teal dihapus
  (sprite, parts, export). Idle depan frame animation 6 frame x2
  (penyederhanaan pengguna), gameplay back-3/4 run/dash/hit,
  musuh+boss skeleton part idle khas. Bukti preview 12/14/15/17/19/20.
- UI ornate: medallion 3 status + ribbon cabang + jalur akar
  (tree), kartu draft ornate per cabang, panel perkamen filigree,
  HUD kayu-emas, tombol skill lingkaran glow, serif fantasi lokal
  outline emas. Padding diaudit visual ukuran penuh (tree, draft,
  menu, isekai, boss, result, enemies-late); teks short tree
  dipotong ellipsis agar tidak tembus plaque.
- Style premium: parallax far kota berkabut + tepi hutan/kota +
  tile rune, partikel terbatas mute-safe, god rays, golden hour
  dunia nyata, arena boss ungu-emas.
- Sisa QC v0.7 murah ditutup (perfect/boss segar, kontras portal,
  overlay draft tutup HUD+sprite, placeholder trio dihapus,
  sapuan tombak di Cara Main).
- Smoke 178/178. Build v0.8.0/versionCode 8: APK debug
  47.724.845 byte SHA256
  f6b29e44717f1934b2a53edb368049b132dc183343bd2678d7e2fbbde9007adc;
  AAB debug-signed 47.622.803 byte SHA256
  b9408d9bbf144327efd61d1a072f6d5274ec9983b8cfde641caaa84ac7b8ae63.
  APK +5,39 MB (+12,7%) vs v0.7 (42.338.147) setelah exclude aset
  tak terpakai/duplikat; isi paket bersih dari _raw/contact
  sheet/mock/tile test/strip. AAB debug-signed, bukan siap upload.
- Belum terverifikasi: uji HP fisik (FPS partikel/part, safe-area,
  rasa sentuh), pacing playtest manusia, skor QC independen.

---

## QC Siklus 1 v0.8.0 (independen, Fufufafa, 2026-12-26)

Metode: reviewer memeriksa sendiri ukuran penuh `screenshots/` final
(menu, isekai, enemies, enemies-late, perfect, boss, draft, tree,
result, how, map, shop, real), `previews/preview-v08-10..20`
(01–09 pra-canon diabaikan sebagai bukti), strip idle depan/skala/
part musuh/boss/run/teleport. Screenshot laser/transition/birds di
folder terbukti basi (10:06 UTC, pra-canon, masih syal oranye/jaket
teal) sehingga reviewer me-render ulang ketiganya sendiri ke /tmp
dari build kini untuk menilai layar sebenarnya. Smoke dijalankan
reviewer: `SMOKE-RESULT pass=178 fail=0`, exit 0 (WARNING 4 ObjectDB
leaked + 2 resources in use saat exit, minor). Hash diverifikasi
reviewer: APK 47.724.845 byte SHA256
`f6b29e44717f1934b2a53edb368049b132dc183343bd2678d7e2fbbde9007adc`
— cocok persis klaim; AAB debug-signed 47.622.803 byte SHA256
`b9408d9bbf144327efd61d1a072f6d5274ec9983b8cfde641caaa84ac7b8ae63`
(bukan file upload production). Batas: render desktop 720×1280,
bukan HP fisik; FPS partikel/part, safe-area, rasa sentuh, audio,
pacing playtest manusia tetap Implemented but Not Verified.

| Kategori | v0.7 final | v0.8 siklus 1 |
|---|---:|---:|
| Keterbacaan UI & teks | 88 | **83** |
| Art direction & konsistensi visual | 88 | **88** |
| Gameplay feel & pacing | 89 | **82** |
| Kejelasan tutorial & cutscene | 88 | **85** |
| Feedback & juice | 88 | **85** |
| HUD & safe-area | 88 | **86** |
| Kesiapan store asset | 87 | **85** |
| **Rata-rata** | **88,0** | **84,9** |

**Verdict: gate ≥85 BELUM LOLOS (84,9), tidak ada kategori <75.
Terlemah: gameplay feel & pacing (82).** Turun dari v0.7 bukan
karena style gagal — background golden hour/parallax kota, canon,
dan icon/feature memang naik kelas — melainkan karena skala golem
2,6× menciptakan masalah keterbacaan baru yang inti, ditambah
regresi teks UI ornate. Satu siklus perbaikan terarah cukup untuk
melewati gate; jangan tambah fitur dulu.

### Verifikasi wajib eksplisit

1. **Skala MC vs musuh — chart BENAR, gameplay golem GAGAL terbaca.**
   Strip skala (preview-18) persis chart: Heri 164px, slime 0,45,
   goblin 0,65, serigala 0,70, bandit/penyihir 0,95, pengawal 1,15,
   golem 2,60 raksasa, Raja Iblis 2,20; smoke membuktikan rasio +
   perspektif monoton 0,55→1,0 + hitbox golem satu lajur. Tetapi di
   gameplay (`enemies.png`) badan+tangan golem menutupi visual
   **ketiga lajur**, serigala/bandit bertumpuk di lengannya, dan
   popup "+12 EXP…" tertutup badannya — pemain tidak bisa membaca
   lajur mana yang berbahaya dan celah hindar mana yang aman;
   melewati lengan golem tanpa tabrakan akan terasa bug, menabrak
   badan tengah terasa tidak adil. Di `enemies-late.png` golem
   terpotong tepi kiri dan menutupi lajur kiri+tengah. Pengawal/
   penyihir/bandit juga terbaca jauh lebih kecil dari Heri di
   gameplay (perspektif jarak), sehingga chart 1,15/0,95 tidak
   terasa; hanya golem/boss yang terasa sesuai jenjang.
2. **Canon — LULUS di layar kini, klaim "dihapus total" tidak
   sepenuhnya benar.** Kacamata hitam persegi terlihat jelas di
   idle depan 6×2, menu, result, icon (close-up sangat terbaca),
   feature graphic; hoodie merah-hitam dunia nyata dan jubah marun
   isekai konsisten; **tidak ada syal oranye/jaket teal Heri di
   layar mana pun yang dirender kini** termasuk icon/feature dan
   render ulang laser/transition. Catatan: (a) screenshot
   laser/transition/birds di folder masih desain lama — wajib
   regenerasi agar tidak terunggah ke store; (b) kode+aset rig
   syal lama masih ada di source (`heri_scarf_*`, fallback bila
   canon hilang) walau tidak masuk APK — hapus agar klaim total
   benar dan tidak regresi diam-diam; (c) merpati kloning bersyal
   oranye tetap ada di cutscene; (d) gameplay back-3/4 kacamata
   praktis tidak terlihat (wajar dari belakang, tapi identitas
   canon di gameplay hanya jubah marun).
3. **Keterbacaan style ramai golden — sebagian.** Musuh dan badge
   telegraph oranye besar terbaca sekilas; kota tujuan/parallax/
   god rays tidak menelan sprite. Tetapi **garis/rune lajur isekai
   sangat pucat** di atas tanah cokelat-oranye (nyaris hilang
   dibanding marka lajur dunia nyata yang jelas), tekstur jalan
   terbaca cerminan simetris berulang, dan popup EXP bisa tertutup
   sprite musuh (z-order). Arena boss ungu-emas terbaca baik.
4. **Teks/UI — regresi ornate.** Tidak ada teks menembus border
   panel besar (how/result/shop/map bersih, tipografi serif judul
   terbaca), tetapi: kartu draft ketiga teksnya **terpotong** di
   "Membuka: Tas Tahan Banting, Lempar" tanpa kelanjutan; ribbon
   cabang skill tree tertutup medallion sehingga nama cabang
   terbaca sebagian; deskripsi node tree hampir semua ellipsis;
   tombol LEMPAR SEGEL lingkaran ungu polos (satu-satunya UI belum
   ornate) dengan label mepet tepi kiri layar; tombol menu/peta
   masih rounded-rect polos berborder emas dan peta tetap grid
   tombol — belum selevel ornate tree/draft/HUD. Draft menyisakan
   separuh layar kosong hitam.
5. **Animasi — idle depan kuat, part musuh lemah terbukti.** Idle
   depan 6 frame benar bergerak antarframe (kedip frame 2,
   betulkan kacamata frame 3, kibar jubah, thumbs-up/lambai dunia
   nyata) dan konsisten gaya. Part boss bergerak (idle/telegraph/
   kena segel squash/fase 2), tetapi strip part musuh
   (preview-19/20, identik strip obstacle/enemy lama, berjudul
   v5/v0.7) hanya menunjukkan gerak sangat subtil slime/goblin/
   serigala/bandit — "idle khas tiap musuh" belum terbukti visual
   untuk golem/penyihir/pengawal; run cycle tetap efektif ~2 pose.
6. **Smoke/hash — LULUS** (lihat metode; 178/178, hash APK/AAB
   cocok klaim persis).

### Temuan per kategori

1. **UI & teks (83, turun 5).** Ornate tree/draft/HUD naik kelas,
   tetapi teks draft terpotong, ribbon tertutup, ellipsis massal,
   LEMPAR SEGEL polos, menu/peta masih polos, ikon tree gaya campur
   (mata/otak merah muda/siluet biru).
2. **Art direction (88, tetap).** Golden hour, parallax kota,
   arena boss, canon, icon/feature premium dan konsisten. Penahan:
   jalan cerminan berulang, mobil top-down lebih flat dari sprite,
   peta grid, merpati kloning, Heri transition kecil di tepi.
3. **Gameplay & pacing (82, turun 7 — terlemah).** Skala chart
   benar di kertas, tetapi visual golem menutupi 3 lajur vs hitbox
   1 lajur = celah/hitbox tidak terbaca; lajur isekai pucat;
   musuh bertumpuk di badan golem. Pacing EXP tetap belum playtest.
4. **Tutorial & cutscene (85, turun 3).** Cara Main lengkap
   (termasuk sapuan tombak pengawal) dan canon di render kini;
   tetapi titik laser di frame render tidak berada di jidat Heri
   (jauh di atasnya) padahal teks menyebut jidat, Heri transition
   kecil/mepet tepi, panel status polos, screenshot folder basi.
5. **Feedback & juice (85, turun 3).** Idle depan dan portal
   teleport dua cincin terpisah baik; popup EXP tertutup musuh,
   part musuh subtil, run 2 pose, hit memerahkan seluruh sprite.
6. **HUD & safe-area (86, turun 2).** HUD kayu-emas + label EXP
   terbaca, tombol skill lingkaran glow jelas; tombol skill dan
   LEMPAR SEGEL rata/mepet tepi, safe-area HP fisik belum teruji.
7. **Store asset (85, turun 2).** Icon/feature canon kuat dan
   feature kini menyebut skill tree/draft/golem; tetapi set
   screenshot folder masih memuat laser/transition/birds desain
   lama dan semua render desktop — risiko terunggah apa adanya.

Prioritas perbaikan siklus 2 (urut dampak, konkret):

1. Keterbacaan golem: penanda lajur bahaya di tanah (bayangan/
   rune merah selebar hitbox satu lajur) + lengan visual jangan
   menutupi lajur aman (perkecil lebar sprite/geser anchor), spawn
   jangan bertumpuk musuh lain di badannya; buktikan screenshot
   golem sejajar Heri dengan celah sebelah terbaca.
2. Perkuat garis lajur isekai (kontras rune) setara marka dunia
   nyata; popup EXP selalu di atas sprite musuh.
3. Perbaiki teks draft terpotong (kartu 3 dan audit semua kartu),
   ribbon cabang jangan tertutup medallion, kurangi ellipsis node.
4. Regenerasi screenshot laser/transition/birds dari build canon;
   staging titik laser benar di jidat; hapus rig/aset syal lama
   dari source.
5. Ornate-kan LEMPAR SEGEL + tombol menu/peta; strip part musuh
   jenjang akhir (golem/penyihir/pengawal) sebagai bukti idle khas.
6. Blocker rilis lama tetap: uji HP fisik, upload key production,
   privacy policy URL, IARC/Data Safety, Play Console + closed
   test 12 tester/14 hari.

### Perbaikan siklus 2 v0.8.0 (2026-12-26, catatan coding — TANPA skor)

Menindaklanjuti QC siklus 1 (84,9, gate BELUM LOLOS) + koreksi lari
pengguna. Skor siklus 2 dari QC independen berikutnya.

1. **Golem terbaca**: strip lajur bahaya merah di tanah selebar
   hitbox nyata (2x86px) dari kaki golem ke arah Heri + chevron
   berdenyut; lengan part dikompres skala x0,78 ke bahu dan alpha
   0,92->0,52 saat mendekati garis Heri (tinggi chart 2,6 tetap);
   spawn anti-tumpuk dua arah (golem hanya bila zona atas bersih,
   musuh acak tidak spawn selama golem y<300); lantai perspektif
   0,55->0,68 agar bandit/penyihir/pengawal tidak terasa jauh lebih
   kecil dari chart saat mendekat (1,0 sejajar Heri tetap).
   Bukti `screenshots/enemies.png` (golem sejajar Heri, celah kanan)
   + `previews/preview-v08-22-golem-celah.png`.
2. **Lajur + popup**: rune lajur isekai outline cokelat gelap +
   inti emas terang + cincin beroutline (digambar juga di atas tile
   v8); ui_layer z60/fx z40/floater z80 sehingga popup +EXP selalu
   di atas part musuh (z1..6) — akar masalah popup tertutup golem.
3. **Teks draft/tree**: kartu draft 540->628px, kotak desc
   164x258 fs16 menampung desc terpanjang semua kartu (Lempar
   Pengalih 253px, diaudit smoke atas 15 node + 3 filler), foot
   utuh ("Membuka: Tas Tahan Banting, Lempar Pengalih +1" terbaca);
   ribbon cabang tanpa ikon, label simetris, medallion turun
   sehingga ribbon tidak tertutup; `short` node dipendekkan maks
   30 char, muat plaque fs12 tanpa ellipsis; detail node desc
   3 baris muat tanpa tumpang tindih foot.
4. **Canon segar**: screenshot laser/transition/birds diregenerasi
   dari build canon; titik laser berhenti tepat di jidat profil
   motor (402,398; terukur dari sprite, diaudit screenshot);
   rig + aset syal oranye lama dihapus dari source (kode
   `_pose_scarf`/spec Heri/jalur v5 Heri, `assets/sprites/heri_*`,
   `sprites_v5/heri_*`, `sprites_v8/heri_*`, definisi rig heri di
   `tools/make_parts_v8.py`) dan terverifikasi tidak masuk
   APK/AAB (satu-satunya "scarf" tersisa: `bandit_scarf_tail`,
   desain musuh bandit); merpati di-recolor kerah abu-biru,
   tidak lagi bersyal oranye.
5. **Ornate**: LEMPAR SEGEL heksagon gem ui_v8 + ikon paket segel
   + label 2 baris, inset tepi 14px; tombol menu/peta/shop/result/
   pause berbingkai rim emas + garis dalam + berlian sudut;
   draft berlatar menu_bg gelap + panel bawah Heri canon + tips
   (tidak separuh kosong hitam, tombol skill disembunyikan selama
   overlay); strip part jenjang akhir baru
   `screenshots/anim-enemy-late-strip.png` (golem napas, penyihir
   cast, pengawal telegraph + sapuan tombak).
6. **Lari lurus (koreksi pengguna)**: state machine gameplay —
   default LURUS ke depan dari belakang
   (`heri_run_straight_0..5`, kanvas 460x660 baseline kaki y650,
   loop mengikuti fase kecepatan ~10-12 fps, skala sama semua
   frame), pindah lajur kanan sprite nyamping `heri_run_back`,
   kiri mirror-nya, kembali lurus saat lean kecil; dash pose dash
   + ghost canon, hit pose hit. Bukti
   `previews/preview-v08-21-lari-lurus.png` (6 frame lurus +
   kanan + kiri mirror) dan preview 22-26 berurutan sesudahnya.
- Smoke **187/187** (cek baru: state lurus/kanan/kiri, frame
  straight termuat, aset syal hilang, spawn anti-tumpuk golem,
  lengan golem transparan/terkompres, z popup, audit teks semua
  kartu + short tree). Screenshot 16 layar + 8 strip dirender
  ulang dan diaudit visual ukuran penuh oleh coding agent
  (defek audit ditemukan+dipbaiki: teks panel draft tumpang
  tindih, ikon skill bocor di overlay draft, laser meleset,
  detail tree tumpang tindih).
- Build v0.8.0/versionCode 8: APK debug 48.828.091 byte SHA256
  `b7da24c553f9fe726c5410818a487b02318a6c33c0673a2fbd9f3df3200216ce`;
  AAB debug-signed 48.725.828 byte SHA256
  `7bc88e96de18cbc41b4cc11357e9ae1c60ddd58b4dd472636a30499ffeb5c72e`.
  Badging versionCode 8/versionName 0.8.0/minSdk 24/targetSdk 36;
  apksigner Verifies v2+v3 (debug). Isi paket: 6 frame
  run_straight masuk, tanpa aset syal Heri/screenshots/previews.
  AAB debug-signed bukan siap upload; HP fisik **Implemented but
  Not Verified**; blocker rilis lama tidak berubah.

### QC independen siklus 2 FINAL v0.8.0 (2026-12-26, Fufufafa)

Metode: skill `visual_deliverable_qc`; inspeksi visual ukuran penuh
preview-v08-21 s.d. 26, screenshot final (menu/isekai/real/enemies/
enemies-late/boss/how/tree/laser/scale-chart), strip
`anim-heri-run-strip` + `anim-enemy-late-strip`, icon/feature store;
audit kode state machine lari; smoke headless + hash + isi APK/AAB
dijalankan sendiri oleh QC.

| Kategori | v0.7 | v0.8 siklus 1 | v0.8 siklus 2 |
|---|---|---|---|
| Keterbacaan UI & teks | 88 | 83 | **87** |
| Art direction & konsistensi visual | 88 | 88 | **88** |
| Gameplay feel & pacing | 89 | 82 | **87** |
| Kejelasan tutorial & cutscene | 88 | 85 | **87** |
| Feedback & juice | 88 | 85 | **86** |
| HUD & safe-area | 88 | 86 | **87** |
| Kesiapan store asset | 87 | 85 | **87** |
| **Rata-rata** | **88,0** | **84,9** | **87,0** |

**Verdict: gate ≥85 LOLOS (87,0), tidak ada kategori <75.
Terlemah: feedback & juice (86).** Naik +2,1 dari siklus 1; masih
−1,0 di bawah v0.7 karena skala golem 2,6× dan style ramai golden
menyisakan beban keterbacaan yang tidak ada di v0.7, walau kini
terbaca. Status: **Implemented & Verified** untuk perbaikan siklus
2 di render desktop/headless; HP fisik tetap **Implemented but Not
Verified**, AAB debug-signed bukan siap upload.

#### Verifikasi wajib eksplisit

1. **Arah lari sesuai gerak — LULUS.** Preview-21: 6 frame lurus
   dari belakang (ransel di tengah, kaki bergantian, jubah marun),
   pindah KANAN nyamping menghadap kanan, pindah KIRI mirror
   menghadap kiri. Kode `_pose_canon` mengonfirmasi: lean >0,045
   kanan (`heri_run_back`), lean <−0,045 kiri (mirror `flip_h`),
   selain itu loop `heri_run_straight_0..5`; smoke menguji ketiga
   state + kembali lurus. Gameplay isekai/enemies/boss semua
   menunjukkan Heri lurus dari belakang saat di lajur. Catatan:
   strip `anim-heri-run-strip.png` berlabel "lurus 1/4" padahal
   panelnya pose nyamping kanan/kiri (shot `animheri` memakai lean
   sinus) — label strip bukti salah, bukan bug gameplay; perbaiki
   label agar tidak membingungkan pengguna.
2. **Golem celah/hitbox — LULUS terbaca.** `enemies.png` +
   preview-22: strip bahaya merah selebar satu lajur tengah dari
   kaki golem ke bawah dengan chevron, Heri di lajur kanan yang
   jelas bebas, popup "+12 EXP Nyaris Sempurna!" kini **di atas**
   badan golem dan terbaca. `enemies-late.png`: strip yang sama
   terbaca walau pengawal kiri + penyihir kanan mengisi lajur lain.
   Sisa: lengan visual golem tetap melebar ke lajur sebelah
   (alpha/kompresi membantu, strip yang menyelamatkan keterbacaan)
   dan penyihir masih bertumpuk visual di tangan kanan golem.
3. **Skala chart — BENAR.** Heri 1,00/164px, slime 0,45, goblin
   0,65, serigala 0,70, bandit/penyihir 0,95, pengawal 1,15,
   golem 2,60, Raja Iblis 2,20; lantai perspektif 0,68 membuat
   musuh mendekat tidak lagi terasa jauh lebih kecil dari chart.
   Heri di chart tampil nyamping (kacamata kurang terbaca di sana).
4. **Canon — LULUS.** Kacamata hitam persegi jelas di menu, icon
   close-up, feature graphic, transisi; hoodie merah-hitam dunia
   nyata, jubah marun isekai; **tidak ada syal oranye/jaket teal
   Heri** di layar mana pun; merpati kini kerah abu-biru/hijau,
   bukan syal oranye; titik laser merah tepat di jidat profil
   motor (`laser.png`). Isi APK/AAB: 6 frame run_straight masuk,
   tanpa aset `heri_scarf`/screenshot/preview. Sisa kecil: fungsi
   generator syal lama masih ada di `tools/make_assets_redesign.py`
   (tidak masuk paket, tapi klaim "dihapus total dari source"
   belum 100% — hapus agar tidak bisa regresi).
5. **Keterbacaan golden — LULUS.** Rune lajur isekai kini garis
   emas beroutline + cincin jelas di atas tanah cokelat-oranye,
   setara marka dunia nyata; musuh/telegraph/popup terbaca sekilas;
   kota tujuan/parallax tidak menelan sprite. Sisa: tekstur jalan
   cerminan simetris berulang masih terlihat, mobil top-down lebih
   flat dari sprite karakter.
6. **Teks/UI ornate — LULUS.** Kartu draft utuh termasuk foot
   "Membuka: Tas Tahan Banting, Lempar Pengalih +1", latar draft
   terisi panel Heri canon; ribbon cabang tree tidak lagi tertutup
   medallion (teks ribbon kecil, kontras pas-pasan), short node
   tanpa ellipsis, detail node tidak tumpang tindih; LEMPAR SEGEL
   medallion ornate berlabel 2 baris inset dari tepi; tombol
   menu/peta berbingkai rim emas + berlian sudut. Tidak ada teks
   menembus panel di layar yang diperiksa. Sisa: peta tetap grid
   tombol, tombol menu masih bidang warna flat berbingkai, judul
   sheet preview-22/23 terpotong tepi kanan (cacat sheet bukti,
   bukan game).
7. **Strip part jenjang akhir — sebagian.** Preview-26/
   `anim-enemy-late-strip`: sapuan tombak pengawal + telegraph
   jelas antarframe; gerak napas golem dan cast penyihir masih
   sangat subtil nyaris identik antarframe. Run lurus 6 frame
   bergerak (kaki/jubah) walau dari belakang variasinya terbatas;
   hit masih memerahkan seluruh sprite.
8. **Smoke/hash — LULUS dijalankan sendiri.** Godot headless
   `tests/smoke_test.gd` → `SMOKE-RESULT pass=187 fail=0`.
   APK 48.828.091 byte SHA256
   `b7da24c553f9fe726c5410818a487b02318a6c33c0673a2fbd9f3df3200216ce`
   cocok klaim persis; AAB 48.725.828 byte SHA256
   `7bc88e96de18cbc41b4cc11357e9ae1c60ddd58b4dd472636a30499ffeb5c72e`.

#### Status temuan siklus 1

- Golem menutupi 3 lajur/hitbox tak terbaca → **tertutup** (strip
  bahaya + celah terbaca; lengan lebar sisa visual minor).
- Rune lajur pucat → **tertutup**. Popup EXP tertutup → **tertutup**
  (z-order, terbukti di atas golem).
- Teks draft terpotong, ribbon tertutup, ellipsis node →
  **tertutup**.
- Screenshot laser/transition/birds basi → **tertutup** (canon
  segar, laser di jidat, merpati tanpa syal oranye).
- Rig syal lama di source → **hampir tertutup** (aset/kode game
  hilang + tidak masuk paket; generator di tools lama tersisa).
- LEMPAR SEGEL/menu plain, draft separuh kosong → **tertutup**
  (ornate; peta grid + menu flat berbingkai sisa minor).
- Strip part subtil → **sebagian** (pengawal jelas; golem/
  penyihir tetap subtil), ditambah label strip run salah.

Sisa prioritas (bukan penahan gate): label strip run, hapus
generator syal di tools, gerak part golem/penyihir lebih terbaca,
jalan cerminan berulang, Heri transisi kecil di tepi, pacing EXP
belum playtest manusia. Blocker rilis lama tidak berubah: uji HP
fisik, upload key production, privacy policy URL, IARC/Data
Safety, pendaftaran Play Console + closed test 12 tester/14 hari.

### v0.9.0 — corak medieval satu palet (2026-12-26)

Perubahan v0.9.0: UI diseragamkan ke corak medieval satu palet
(`assets/ui_v9/` — tombol, ribbon cabang, panel, ikon skill satu
bahasa visual), di atas fondasi v0.8.0 (style premium, skala
chart, Heri canon lari lurus, skill tree hybrid). Bukti visual:
`previews/preview-v09-01..07-*.png`, `screenshots/v09-*.png`
(menu/map/tree/draft/how/shop/result/isekai/boss/transition).
Smoke **192/192** (`SMOKE-RESULT pass=192 fail=0`, dijalankan
ulang saat build final; warning ObjectDB/resource leak saat exit
tetap minor).

#### Riwayat QC independen v0.9.0 — gate TIDAK lolos

| Kategori | v0.8 siklus 2 | v0.9 siklus 2 final |
|---|---:|---:|
| Keterbacaan UI & teks | 87 | **84** |
| Art direction & konsistensi visual | 88 | **88** |
| Gameplay feel & pacing | 87 | **84** |
| Kejelasan tutorial & cutscene | 87 | **83** |
| Feedback & juice | 86 | **83** |
| HUD & safe-area | 87 | **84** |
| Kesiapan store asset | 87 | **86** |
| **Rata-rata** | **87,0** | **84,6** |

- **Siklus 1: 82,1 — gate GAGAL.**
- **Siklus 2 final: 84,6 — gate 85 TETAP TIDAK LOLOS** (naik
  +2,5 dari siklus 1; tidak ada kategori <75, tetapi rata-rata
  84,6 < 85). Art direction terkuat (88, corak medieval satu
  palet terbaca konsisten); tutorial dan feedback terlemah (83).
- **Batas maksimum 2 siklus sudah habis.** v0.9.0 ditutup apa
  adanya: gameplay/UI tidak diubah lagi di v0.9 dan gate tidak
  diklaim lolos. Skor v0.9.0 (84,6) berada di bawah v0.8.0
  (87,0) — dicatat jujur, bukan dibulatkan ke atas.

#### Temuan sisa v0.9.0 (ditutup di v0.10)

1. Kotak hantu bintang di layar result.
2. Ikon node placeholder: Tak Terpegang, Badan Licin, Bayangan
   Paket (belum ikon final).
3. Clip pada menu Upgrade Porter.
4. Wrap teks pada layar draft.
5. Ruang kosong di bagian bawah layar draft dan shop.
6. Pembatas lajur terlalu dominan secara visual.
7. Label LEMPAR SEGEL wrap (tidak rapi satu/dua baris tetap).

#### Build final v0.9.0

Build ulang via `bash tools/build_android.sh` (timeout 900;
import Godot headless timeout 300 sebelumnya, exit 0):

| File | Ukuran | SHA256 |
|---|---|---|
| `builds/heri-porter-debug.apk` | 50.971.600 byte | `d6db694e190baf2e7277e108976dfc2632fb9b09765322fbd51f9e0fc1b58496` |
| `builds/heri-porter-debug-signed.aab` | 50.845.584 byte | `545cf94feff75ffc616ef2789b8209793493555ab071849f2ce8af7c93994ae6` |

- aapt2 badging APK: package `com.guren.heriporter.antarpaket`,
  versionCode 9, versionName 0.9.0, compileSdk 36, minSdk 24,
  targetSdk 36, label "Heri Porter: Antar Paket!".
- apksigner verify APK: **Verifies**, v2 true, v3 true
  (v1/v3.1/v4 false), signer debug.
- AAB **debug-signed — BUKAN siap upload.** HP fisik tetap
  **Implemented but Not Verified**. Blocker rilis lama tidak
  berubah: uji HP fisik, production upload key, privacy policy
  URL, IARC/Data Safety, pendaftaran Play Console + closed test
  12 tester/14 hari. Status gate internal v0.9.0: **Blocked**
  (84,6 < 85) sampai temuan sisa ditutup dan di-review ulang
  pada v0.10.

---

## v0.10.0 — Mid-boss golem + ending gunung + audio + animasi lawan (2026-12-26)

Implementasi penuh `docs/V10-GOLEM-DAN-ENDING-GUNUNG.md` +
tambahan scope pengguna 20:08 (musik/SFX) dan 20:09 (animasi
lawan). Versi 0.10.0/versionCode 10. **QC independen v0.10 belum
dijalankan — gate 85 tidak diklaim.** APK/AAB final tidak dibuild
di iterasi ini (koordinator).

### Yang diimplementasikan

1. **Golem mid-boss akhir stage 19** (keputusan: stage 19, bukan
   stage khusus — Teleportasi Lv.5 sudah lama terbuka, pacing EXP
   cukup, latihan sebelum stage 20; timer dibekukan selama arena).
   Golem keluar dari semua pool spawn biasa. Arena 3 lajur
   menghadang penuh; batu bertelegraph bayangan lingkaran membesar
   (selalu ada lajur bebas), pecah jadi puing rintangan 1,7 dtk;
   3 fase lemparan makin rapat (interval 2,0→1,65→1,35 dtk, fase 3
   batu kedua); lewat hanya via teleport 3x, teleport final kabur.
   Teleport pinjaman segel gerbang bila node Teleportasi belum
   dimiliki: label `Teleport*`, cooldown 4 dtk, tanpa stamina,
   dinyatakan di prompt + HUD. EXP menghindar jalan (near/perfect
   batu, dash-through puing, teleport). Heri tidak menyerang.
2. **Ending hybrid stage 20**: lempar segel dihapus total (tombol,
   proyektil, pickup). Pola bertahan: bola api/sapuan api/hujan
   meteor bertelegraph 3 lajur (selalu 1 lajur bebas), pasukan
   iblis siluet bertambah di tepi arena mengikuti meter. Meter
   Dimensional Teleport pasif 1,05/dtk + bonus menghindar
   (bersih +1, nyaris +2,5, sempurna +5, dash/teleport +3); fase 2
   di meter ≥50 (serangan lebih rapat). Meter penuh → portal di
   belakang Heri, party hero (4 siluet) + pasukan kerajaan (10)
   tiba karena Heri mengantar mereka → perang latar → portal di
   atas Raja Iblis → gunung jatuh menindih tanpa gore (debu,
   retakan). Ending screen + Cara Main pola bertahan tanpa spoiler
   gunung/pasukan.
3. **Sisa mikro QC v0.9 ditutup**: bintang result prosedural (tanpa
   kotak hantu), ikon PNG final Tak Terpegang/Badan Licin/Bayangan
   Paket, judul Upgrade Porter tidak clip, wrap draft Akar satu
   baris, strip info cabang mengisi kosong bawah draft, panel info
   nyata mengisi kosong bawah shop, pembatas lajur putus-putus
   alpha rendah + titik rune (bukan pagar), floater EXP digeser
   menjauhi musuh terdekat.
4. **Audio**: musik loop prosedural buatan sendiri 3 track
   (`music_menu` menu/dunia nyata ringan, `music_isekai`
   petualangan, `music_boss` mid-boss/boss tegang), volume rendah
   (-17 dB), crossfade 1,2 dtk antar state, mute mematikan
   musik+SFX. 16 SFX dipoles (peak konsisten 0,45–0,88, tanpa
   clipping, envelope anti-klik) + baru `rock` (batu golem),
   `mountain` (portal gunung), `perfect` (nyaris sempurna);
   near-miss `swipe`, teleport `portal`. Generator
   `tools/make_audio_v10.py`, tanpa aset/sampel pihak ketiga
   (lisensi milik proyek). Kualitas audio HP fisik:
   **Implemented but Not Verified**.
5. **Animasi semua lawan** (slime, goblin, serigala, bandit,
   penyihir, kesatria hitam, golem, Raja Iblis): amplitudo
   idle/mendekat diperbesar (anti-subtil v0.8), telegraph senjata
   terangkat + getar, pose serangan ekstrem per pola, reaksi
   kena (goyang + tint merah) / terhindar sempurna (loncat kaget).
   Skala chart + keterbacaan lajur dijaga. Strip frame per lawan:
   `previews/preview-v10-07..14-*-strip.png`.

### Verifikasi

- Smoke diperluas (mid-boss state, teleport pinjaman vs asli,
  meter dimensional, ending cutscene portal→perang→gunung, lempar
  segel hilang, audio ada/ter-load + state musik + mute, animasi
  pose, ikon node, bintang prosedural): **211/211 PASS**,
  `timeout 300 godot --headless --path . --script
  tests/smoke_test.gd`, exit 0.
- Preview berurutan `previews/preview-v10-01..15-*.png`
  (mid-boss, telegraph batu pinjaman, meter, portal pasukan,
  gunung, mikro QC, strip animasi 8 lawan, strip final) +
  `screenshots/v10-*.png`, diperiksa visual satu per satu
  (teks dalam panel, HUD tidak wrap, telegraph terbaca).
- Tidak regresi: corak satu palet, skala chart, Heri canon
  berkacamata, lari lurus + nyamping mirror, idle depan, skill
  hybrid/EXP (cek lama smoke tetap hijau).

### Temuan sisa / batas jujur

- Siluet party hero/pasukan masih bentuk datar sederhana
  (sesuai desain "siluet/sederhana"), bukan sprite final.
- Gunung prosedural polygon berfaset; terbaca, tetapi gaya flat
  berbeda dari sprite detail (jurang gaya lama).
- Kualitas audio + performa/rasa main HP fisik **Implemented but
  Not Verified**; safe-area HP fisik belum teruji.
- QC independen v0.10 belum dijalankan; gate 85 belum diklaim.
- Blocker rilis lama tidak berubah: uji HP fisik, production
  upload key, privacy policy URL, IARC/Data Safety, pendaftaran
  Play Console + closed test 12 tester/14 hari.

## v0.10.0 perbaikan QC siklus 1 (QC 82,3, art 76) + lineup bos final (2026-12-26)

Keputusan pengguna 20:39–20:40 WIB menggantikan penempatan golem
akhir stage 19: **bos kecil tiap 5 stage, bos besar tiap 10 stage**
— 5 Slime Besar, 10 Golem, 15 Penyihir Liar, 20 Raja Iblis.
Stage biasa ditegaskan: Heri auto-maju (kamera tetap, dunia/lajur
berjalan secepat pendekatan lawan), lawan diam tertarik mendekat +
membesar perspektif, animasi idle/telegraph/serangan (bukan lari
mengejar; kaki idle diperkecil, kecepatan lawan = scroll dunia,
hanya proyektil lebih cepat). Arena bos: Heri dodge di tempat,
dunia berhenti.

### Perbaikan

1. **Ending art**: gunung polygon abu flat → base opak ungu-teal +
   lapisan tekstur batu + faset shading transparan palet
   teal/amber/ungu/emas, tepi rune portal cyan-emas + berlian rune,
   salju krem hanya cap puncak, retakan tipis + puing kaki.
   Pasukan kerajaan bidak flat → siluet gelap konsisten seperti
   pasukan iblis (kaki terpisah, helm jambul/tudung/helm datar/
   lingkaran emas, tombak, perisai kite, pembawa bendera
   teal-emas, rim teal, skala perspektif latar); party hero lebih
   besar berjubah warna palet + penutup kepala khas, tetap terbaca.
   Tanpa gore.
2. **Golem**: crop garis lurus pundak/kepala diperbaiki di sumber
   part (`tools/make_parts_v8.py` poligon torso/arm/head sampai
   y=0, part digenerate ulang); stretch/kompres/transparan lengan
   dihapus (skala alami); batu charge terangkat di tangan 0,55 dtk
   (bayangan target membesar sejak charge) → trajektori parabola
   ke lingkaran target → puing; aset batu baru
   `assets/bg_v6/golem_rock.png` (crop bongkahan tunggal, recolor
   hangat, masker feather) menggantikan gugusan biru jenuh.
3. **Telegraph seragam**: satu bahasa ikon `!` lingkaran merah-oranye
   + panah arah lajur + ring target tanah oranye membesar untuk
   semua lawan (serigala ▼▼ dihapus). Penyihir wajib charge glow
   (lingkaran ungu-oranye di kristal + `!`) lalu proyektil bolt
   biru-ungu ke lajur target (jebakan statis penyihir dihapus;
   trap pool tetap). Slime/goblin ancang squash/senjata naik + `!`
   saat Heri mendekat. Bandit/kesatria/boss dipertahankan.
4. **Mikro clip**: tombol menu grid (Peta Stage/Cara Main/Upgrade
   Porter/Skill Tree/Pilih Skill) plain + corak tipis + bingkai
   ornate (ornamen tekstur tidak lagi mencoret teks), lebar 252 +
   padding konten 34; panel detail tree diperlebar/dinaikkan,
   baris Butuh bebas ornamen; label menu `MVP closed-test` →
   netral `v0.10.0 • offline • tanpa iklan & IAP`; % meter
   dimensional hanya di bar (header tanpa % dobel).
5. **Lineup bos**: stage 5 Slime Besar (skala arena 2,35x dari
   chart slime, lompatan bertelegraph ke lajur Heri 3x, selesai =
   kelelahan lalu Heri lewat; **tanpa teleport/pinjaman**, dash/
   pindah lajur cukup, tidak menutup penuh), stage 10 Golem 2,6x
   menghadang 3 track (blink 3x, pinjaman jujur bila belum punya
   node), stage 15 Penyihir Liar (skala arena 1,5x, charge →
   bolt 1–2 lajur selalu ada lajur bebas, 4 cast), stage 20 Raja
   Iblis ending hybrid tetap. Teks intro/outro 5/10/15/19, Cara
   Main, detail peta, HUD arena disesuaikan; stage 19 kembali
   stage biasa gerbang istana.

### Verifikasi

- Smoke **220/220 PASS** (`timeout 300`, exit 0): cek baru lineup
  5/10/15/19, bos kecil 5 selesai tanpa teleport, bos kecil 15
  charge→bolt, lawan diam = kecepatan scroll, telegraph
  slime/goblin, batu charge→trajektori, label menu netral, %
  meter tidak dobel; cek lama wizard trap→bolt dan lengan golem
  diperbarui sesuai desain baru. Sistem/corak/skala chart/canon
  tidak regresi (cek lama hijau).
- Preview baru `previews/preview-v10-16-fix-qc.png`,
  `preview-v10-17-boss-lineup.png` (tiap boss 5/10/15/20),
  `preview-v10-18-approach-strip.png` (background/lajur bergerak
  + lawan membesar mendekat + telegraph), strip golem/penyihir/
  slime/goblin/serigala diperbarui; screenshot final dirender
  ulang `screenshots/v10-*.png` + `v10fix-*.png`, diperiksa visual.
- APK/AAB final **tidak dibuild** di siklus ini (instruksi).
  QC ulang independen belum dijalankan — gate tidak diklaim.
  Uji HP fisik tetap **Implemented but Not Verified**.

## v0.10.0 final — QC siklus 2 = 84,9, gate 85 TIDAK lolos (2026-12-26)

QC independen naik dari **82,3 (siklus 1) → 84,9 (siklus 2)**, tetapi
**belum lolos gate 85**. Skor siklus 2: UI 88, art 80, gameplay 87,
tutorial 85, feedback 84, HUD 88, store 82. Batas maksimum 2 siklus
sudah habis, jadi v0.10.0 ditutup apa adanya: tidak ada perubahan
gameplay/UI lagi di iterasi final ini dan gate tidak diklaim lolos.

### Isi final v0.10.0

- **Lineup bos**: stage 5 Slime Besar (bos kecil, lompatan
  bertelegraph, selesai tanpa wajib teleport/pinjaman), stage 10
  Golem (bos besar menghadang 3 lajur, blink/teleport 3x, pinjaman
  `Teleport*` dinyatakan jujur bila node belum dimiliki), stage 15
  Penyihir Liar (bos kecil, charge glow → proyektil bolt), stage 20
  Raja Iblis dengan ending hybrid: Heri bertahan menghindar sambil
  meter Dimensional Teleport terisi, portal di belakang Heri
  mendatangkan party hero + pasukan kerajaan yang ia antar, pasukan
  menahan pasukan iblis di latar, lalu portal gunung menindih Raja
  Iblis tanpa gore (lempar segel dihapus).
- **Audio prosedural**: musik loop 3 track (menu/dunia nyata, isekai,
  boss/mid-boss) dengan crossfade + 16 SFX poles termasuk batu
  golem, portal gunung, nyaris sempurna (`tools/make_audio_v10.py`,
  100% buatan sendiri); mute mematikan musik+SFX.
- **Animasi lawan**: idle/mendekat, telegraph, serangan, reaksi
  kena/terhindar untuk slime, goblin, serigala, bandit, penyihir,
  kesatria hitam, golem, dan Raja Iblis; stage biasa lawan diam
  tertarik mendekat + membesar perspektif (Heri auto-maju).

### Temuan sisa (jujur, belum ditutup)

- **Major**: art ending gunung/pasukan masih terlemah (art 80) —
  gunung prosedural berfaset dan siluet pasukan belum setara sprite
  detail.
- **Minor**: telegraph `!`/trajektori batu golem; pembedaan ikon
  Dash vs Teleport\* (pinjaman) masih bisa membingungkan.
- **Store asset masih v9** (`store/icon-512-v9.png`,
  `store/feature-graphic-1024x500-v9.png`), belum diperbarui ke
  v0.10 (store 82).
- Kualitas audio + uji HP fisik: **Implemented but Not Verified**.
- Blocker rilis lama tidak berubah: uji HP fisik, production upload
  key, privacy policy URL, IARC/Data Safety, pendaftaran Play
  Console + closed test 12 tester/14 hari.

### Build + verifikasi final

- Smoke ulang: **220/220 PASS** (`timeout 300 godot --headless
  --path . --script tests/smoke_test.gd`, exit 0).
- Build: `JAVA_HOME=~/workspace/toolchains/jdk-17
  ANDROID_HOME=~/workspace/toolchains/android-sdk timeout 900 bash
  tools/build_android.sh`, exit 0 (`BUILD-ANDROID-SELESAI`).
- APK `builds/heri-porter-debug.apk`: 51.948.598 byte, SHA256
  `d828d6aafc5a7d8d7da308e7e78899e490c1eccf1f803dade9e2d04ca660966a`.
- AAB `builds/heri-porter-debug-signed.aab`: 51.822.461 byte, SHA256
  `328aa605e6d5db6dc2c0eb41274eb9130726e4a26ed9f9a51b48fc7e511acea8`.
- Badging: package `com.guren.heriporter.antarpaket`, versionCode
  10, versionName 0.10.0, minSdk 24, target/compileSdk 36, label
  `Heri Porter: Antar Paket!`. apksigner: **Verifies**, v2+v3 true,
  v1/v3.1/v4 false. APK/AAB debug-signed — **bukan siap upload Play**.

## v0.11.0 — Ending art pass + telegraph golem + store v11 (2026-12-26)

Scope sempit menutup sisa major/minor QC v0.10 (84,9, art 80,
store 82): tanpa fitur/skill/ads/IAP baru, gameplay/balancing
tidak diubah.

### Yang diimplementasikan

1. **Ending art selevel sprite** (`assets/ending_v11/`, generator
   `tools/make_ending_v11.py`, sumber `_raw/` di-exclude export):
   gunung sprite detail bertekstur (strata/retakan/salju krem/
   pinus/puing, rim oranye + bayangan teal-ungu) menggantikan
   polygon berfaset; pasukan kerajaan 4 varian + party hero 4
   (tampak belakang, bendera ritmis tiap 3 prajurit) dan pasukan
   iblis 4 varian sprite chibi detail menggantikan bidak siluet
   flat; portal dimensional sprite pusaran berbingkai rune emas.
   Komposisi berlapis parallax: 3 portal di belakang Heri ->
   baris belakang pasukan kecil/gelap -> party hero besar ->
   baris depan pasukan; perang latar dua garis sisi dengan
   bob/sway/z-order perspektif + god rays krem-emas + debu
   melayang; gunung jatuh dari portal lebar + puing + debu
   berlapis + retakan, Raja Iblis tertindih/terperangkap tanpa
   gore (cakar/jubah menyembul), Heri tidak menyerang.
2. **Minor golem**: badge telegraph `!` besar di samping kepala
   golem selama batu charge/terbang + arc lintasan titik-titik
   oranye berkern putih dari tangan ke ring target (titik yang
   sudah dilewati batu meredup), di atas bayangan target lama.
3. **Ikon Dash vs Teleport dibedakan jelas**: Dash = chevron
   kecepatan teal (`btn_dash_v11`, sebelumnya pusaran portal
   sama seperti Teleport beda warna), Teleport asli = pusaran
   ungu, Teleport* pinjaman = pusaran ungu + badge segel emas
   `*`. Ikon tombol gerak berganti mengikuti fungsi nyata
   (termasuk arena golem pinjaman), label tetap jujur.
4. **Store asset v11**: `store/icon-512-v11.png` (Heri canon
   berkacamata + portal/gunung), `store/feature-graphic-1024x500-v11.png`
   (komposisi ending gunung + judul + pill), screenshot ending
   baru `store/screenshot-ending-v11.png` +
   `store/screenshot-portal-v11.png` (render nyata Xvfb);
   `icon.png`/`icon-512.png`/`feature-graphic-1024x500.png`
   diperbarui ke v11 (`tools/make_store_v11.py`).

### Verifikasi

- Smoke diperluas 220 -> **229/229 PASS** (`timeout 300`):
  aset ending 14 termuat, ikon dash/teleport/loan termuat +
  ikon tombol benar di 3 keadaan (Dash/Teleport*/Teleport),
  cutscene portal 16 node -> perang -> gunung sprite + portal
  lebar + 10 sprite iblis, gunung mendarat pusat y478.
- Preview berurutan `previews/preview-v11-01..06-*.png`
  (portal pasukan, perang latar, gunung, golem telegraph+ikon,
  store, strip ending) + `screenshots/v11-*.png`, diperiksa
  visual ukuran penuh: teks dalam panel, padding aman, pasukan
  di depan portal, badge `!` tidak tertutup prompt.
- QC independen v0.11 siklus 1: **85,4 lolos tipis** +
  fix major di bawah. Rubrik 7 kategori sama, maks 2 siklus.
- Kualitas audio + uji HP fisik: **Implemented but Not Verified**.
- Blocker rilis lama tidak berubah: uji HP fisik, production
  upload key, privacy policy URL, IARC/Data Safety, pendaftaran
  Play Console + closed test 12 tester/14 hari.

### Build v0.11.0

- `JAVA_HOME=~/workspace/toolchains/jdk-17
  ANDROID_HOME=~/workspace/toolchains/android-sdk timeout 900
  bash tools/build_android.sh`, exit 0 (`BUILD-ANDROID-SELESAI`).
- APK `builds/heri-porter-debug.apk`: 55.949.634 byte, SHA256
  `158049fb73db05238b9dd7061e76542fd7392f10a6a043a79f847ee4e5901154`.
- AAB `builds/heri-porter-debug-signed.aab`: 55.821.012 byte,
  SHA256 `a21ce7ca146d137b099697f7bb4ed79e15e6fa4f2d2b60bcc5b74e1c3604d6ac`.
- Badging versionCode 11/versionName 0.11.0/minSdk 24/
  targetSdk 36; apksigner Verifies v2+v3. Isi paket: 14 aset
  ending_v11 masuk, `_raw/` tidak masuk. Debug-signed —
  **bukan siap upload Play**.

### QC independen v0.11 siklus 1 + fix (2026-12-26)

QC independen Fufufafa siklus 1: **85,4 — gate 85 LOLOS tipis**
(UI 87, art 84, gameplay 86, tutorial 85, feedback 85, HUD 86,
store 85), tetapi major wajib fix sebelum listing. Fix siklus 1
hanya temuan itu, tanpa fitur baru, gameplay/balancing tidak
diubah:

1. **Alas gunung** tidak lagi garis lurus horizontal selebar
   layar: `assets/ending_v11/mountain.png` diregenerasi dari
   `_raw` oleh `tools/fix_qc_v11.py` (alpha feather scallop +
   bayangan kontak + puing + debu melintasi alas), sprite
   dipersempit 704→680px, runtime menambah bayangan kontak/
   puing/debu anak `mountain_node`, retakan lantai jagged
   bercabang menggantikan garis hitam diagonal lurus, dan Raja
   Iblis tertindih **disembunyikan penuh** (fragmen cakar/jubah
   pink di bawah alas hilang) — berlaku game,
   `store/screenshot-ending-v11.png`,
   `store/feature-graphic-1024x500-v11.png`, dan icon.
2. **Komposisi pasukan/portal utuh dalam frame**: baris depan
   kaki y1196 (sebelumnya 1236, kaki terpotong), belakang y1128,
   party hero kaki y1096, pasukan iblis x78/642 tinggi ≤104
   (sebelumnya separuh badan terpotong tepi), portal samping
   y1108 dan portal tengah lebih rendah/kecil (y1148) sehingga
   Heri tidak menapak oval portal tengah.
3. **HUD per fase**: portal "Portal terbuka — pasukan kerajaan
   tiba!", perang "Pasukan kerajaan menahan pasukan iblis!",
   gunung "Gunung menindih Raja Iblis!" (sebelumnya semua fase
   "Portal dimensional terbuka!"). Strip
   `previews/preview-v11-06-ending-strip.png` disusun ulang
   0-1-2-3, label di bar di atas panel, tidak menimpa HUD.
4. **Arc golem** garis menyambung tebal ber-outline + titik
   besar dari posisi batu nyata ke ring target, halo oranye
   charge + batu lebih hangat/terang kontras dari kaki, badge
   `!` pindah kiri agar tidak tertutup batu charge. Tombol
   Dash/Teleport* margin tepi 20px (kanan x592..700, kiri x20).
5. **Icon disederhanakan**: latar gradasi polos tanpa
   screenshot/gunung/fragmen pink, Heri bust besar + portal
   kecil; wajah+kacamata terbaca pada 48dp (bukti 48dp apa
   adanya + x4 nearest di `previews/preview-v11-05-store.png`).

Verifikasi fix: smoke **231/231 PASS** (229 + HUD fase gunung/
boss tersembunyi + pasukan utuh dalam frame; assertion tombol
diperbarui ke margin tepi ≥20px), preview regenerasi
`previews/preview-v11-01..06-*.png` + baru
`previews/preview-v11-07-fix-qc.png`
(`tools/make_preview_v11_fix.py`), screenshot
`screenshots/v11-bossportal|bosswar|bossmountain|midbossloan.png`
render nyata Xvfb, store asset diregenerasi
(`tools/make_store_v11.py`). Audit visual sendiri ukuran penuh:
alas tidak lurus, tanpa fragmen pink, kaki/badan utuh, label
tidak menimpa HUD, arc menyambung ke batu charge berhalo.
Re-QC siklus 2 **belum dijalankan** — skor fix tidak diklaim.
Audio + uji HP fisik tetap **Implemented but Not Verified**;
blocker rilis lama tidak berubah.
Build fix QC siklus 1: `tools/build_android.sh` exit 0
(`BUILD-ANDROID-SELESAI`); APK 55.396.674 byte SHA256
`c375f4e7ba3acd616aa7301a4d798cedc4956dcf5f4db7fb39c60327a263f030`,
AAB 55.268.574 byte SHA256
`35ad31495898290bff6afbbfcc76fbe04496f8d67144eaf3ec585ab60c86b13e`;
badging versionCode 11/versionName 0.11.0/minSdk 24/targetSdk 36,
apksigner Verifies v2+v3. Debug-signed — **bukan siap upload Play**.

### v0.11.1 — perbaikan temuan uji HP fisik (2026-12-26)

Temuan uji HP fisik pertama v0.11.0 (audit Fufufafa,
`docs/QC-HP-FISIK-V011.md`, 2 screenshot HP pengguna): **B1**
pillarbox hitam 74,7% layar di HP portrait 20:9, **B2** sprite
motor miring samping sebagai pose default (terbaca melaju
menyamping), **B3** Play Protect memblokir install sideload APK
debug. Status v0.11.0 di HP fisik dinyatakan Blocked (visual)
oleh auditor; v0.11.1 adalah siklus perbaikan temuan itu, bukan
fitur baru. Gameplay/balancing tidak diubah.

Perbaikan:

1. **Portrait penuh tanpa bar hitam (B1)**: `window/stretch/aspect`
   `keep` -> `expand`; viewport logis membesar mengikuti rasio HP
   (720x1600 di 20:9), area desain 720x1280 dipusatkan via
   `view_offset`/`_full_rect` di `scripts/main.gd`, background
   diperpanjang mengisi strip ekstra, margin safe-area dikurangi
   offset pemusatan agar HUD tidak terkompresi dua kali. Rasio
   16:9 tetap persis 720x1280. Orientasi portrait preset export
   tetap `screen/orientation=1`. Bukti
   `previews/preview-v111-02-portrait-*.png` (1080x2400, 1080x1920,
   720x1600; menu/isekai/real) + Stage 1
   `previews/preview-v111-03-stage1-portrait-1080x2400.png`:
   tanpa bar hitam, HUD selebar layar, label "Stamina" utuh.
2. **Pose motor hadap belakang (B2)**: sprite baru
   `assets/sprites_v8_canon/heri_motor_back_0.png` + `_1.png`
   (469x560, konten 273x554 vs miring 463x554, box hitam-merah
   sama) menjadi pose DEFAULT gameplay Stage 1-3 dengan animasi
   getaran 2 frame (alternasi 0,13 dtk + vib/bob prosedural).
   Sprite miring `heri_motor.png` hanya selama transisi pindah
   lajur ke kanan, mirror horizontal untuk ke kiri — pola dan
   ambang lean (0,045) sama persis state machine lari isekai
   v0.8 (`motor_pose_state`). Skala pose back x1,12 dari base
   (`MOTOR_BACK_SCALE`): tinggi tampil 184px/lebar 91px vs lajur
   180px, sebanding lebar lari lurus isekai 93px, agar konten
   yang lebih ramping tidak terasa mengecil; skala pose miring
   dan cutscene tidak berubah. Cutscene tertembak tetap profil
   samping diam (Heri berhenti di tepi gang) dan staging laser
   paket->punggung->jidat (402,398) dipertahankan persis; menu
   tetap idle depan. Bukti
   `previews/preview-v111-01-motor-back.png`,
   `previews/preview-v111-03-motor-pose-strip.png` (render nyata
   Stage 1: default belakang/kanan miring/kiri mirror) dan
   `previews/preview-v111-03-laser-cutscene.png`.
3. **Play Protect (B3)**: bukan bug game; terdokumentasi di
   `docs/UJI-HP-FISIK.md` (penyebab debug key/developer tak
   dikenal, jalur "Detail selengkapnya -> Tetap instal", opsi
   terakhir matikan sementara pemindaian lalu nyalakan lagi, dan
   catatan closed test Play Store tidak kena dialog ini).

Verifikasi implementer: smoke diperluas 234 -> **248/248 PASS**
(`timeout 300`): aset back termuat, ambang `motor_pose_state`,
default belakang + frame getaran berganti, skala back x1,12,
kanan miring apa adanya, kiri mirror, kembali belakang sesudah
transisi, cutscene berhenti tetap profil samping, laser tetap
di jidat, versi 0,11.1/code 12. Preview di atas diperiksa
visual ukuran penuh sendiri: pose benar per panel, label tidak
menimpa gameplay, portrait tanpa bar hitam, laser di jidat.

Status jujur: **Implemented but Not Verified di HP fisik** —
perbaikan B1/B2 baru terverifikasi render desktop Xvfb +
smoke; konfirmasi di HP pengguna (portrait penuh, pose motor,
safe-area notch/gesture, rasa swipe) menunggu uji ulang paket
v0.11.1. **QC gate final v0.11.1 belum dijalankan** (menyusul
dari Fufufafa) — tidak ada klaim skor/gate untuk versi ini.
Sisa temuan audit yang belum ditutup siklus ini: M2 panel toast
kegedean, M3 zona atas jalan washed-out/skyline fantasi di
stage nyata, M4 bahasa visual lubang, m1-m5 minor; blocker
rilis lama tidak berubah (uji HP fisik ulang, production
upload key, privacy policy URL, IARC/Data Safety, pendaftaran
Play Console + closed test 12 tester/14 hari).

Build v0.11.1 (versionCode 12): `JAVA_HOME=~/workspace/toolchains/jdk-17
ANDROID_HOME=~/workspace/toolchains/android-sdk timeout 900
bash tools/build_android.sh`, exit 0 (`BUILD-ANDROID-SELESAI`).
APK `builds/heri-porter-debug.apk`: 55.704.340 byte, SHA256
`788b570b3f3620d51742e20c0b79d9d199b08330d38f952bf7fcd3481af62a7a`. AAB `builds/heri-porter-debug-signed.aab`:
55.578.665 byte, SHA256 `6f163c454b4863c9b4b8fe239604e8625bbb00600b6da1b26589ac5cfdeef106`. Badging versionCode
12/versionName 0.11.1/minSdk 24/targetSdk 36; apksigner
Verifies v2+v3. Isi paket terverifikasi: sprite motor_back
masuk, `store-assets/`/`previews/` tidak masuk (exclude
`store-assets/*` ditambah ke kedua preset setelah build pertama
membengkak +11,5MB karena folder aset store itu ikut
ter-export; build diulang). Keduanya debug-signed — **bukan
siap upload Play**.

### Menu Pengaturan + hint swipe (v0.11.1, gabungan build final)

Menu Pengaturan dari menu utama + jeda: musik/SFX on-off + volume,
getar tabrakan, kualitas grafis Rendah/Sedang/Tinggi (partikel),
sensitivitas swipe, kontrol Swipe/Tap sisi/Swipe+Tap satu tangan
(tanpa analog — 3 lajur diskret), petunjuk panah samar on/off,
bahasa Indonesia (teks jujur, bukan tombol palsu), reset progres
konfirmasi dua langkah (setting dipertahankan), tentang + versi.
Semua persisten di save, langsung berlaku. Hint panah ghost
kiri-kanan muncul awal stage + setelah tabrakan, memudar, berhenti
permanen setelah 10 pindah lajur sukses. Preview
`preview-v111-04-setting.png`, `preview-v111-05-hint-swipe.png`,
`preview-v111-06-menu-setting.png`. QC independen Fufufafa:
**85,9 LOLOS** (UI 85, Art 88, Gameplay 86, Tutorial 84,
Feedback 85, HUD 87, Store 86); temuan minor judul/istilah
diperbaiki sesudahnya (PENGATURAN, Swipe+Tap). Smoke 248/248.
Build final gabungan motor/portrait + setting: APK 70.268.836
byte SHA256 `4c356b2f263f173fe1d9a16b99a4f74ce7049e346cfc2270a2f4b6f1077cfdf7`;
AAB debug-signed 70.134.008 byte SHA256
`af87aeb86d3a87971669285daca0795a9d03915385c7d4be035aae30cebecb27`
(bukan file upload Play). Getar, rasa swipe/tap, dan hint di HP
fisik: Implemented but Not Verified.
