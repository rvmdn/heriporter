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
