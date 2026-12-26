# Heri Porter: Antar Paket! — MVP Play Store

Game casual Android (Godot 4.8, portrait 720×1280, Compatibility renderer,
offline). Arc campaign 20 stage:

1. **Stage 1–3 — Tutorial dunia nyata.** Heri kurir motor matic antar paket
   di kota Indonesia (pindah lajur → kondisi paket → timer/COD).
   Stage 3 berakhir dengan beat cerita: Heri tertembak (non-grafis,
   penembak tidak diungkap).
2. **Transisi isekai.** Heri terbangun di dunia lain sebagai porter **Lv.0**:
   tanpa motor, tanpa skill, kapasitas 10 kg.
3. **Stage 4–19 — Isekai.** Antar paket antar desa/kerajaan melewati
   hutan (rute asal → hutan/jalan → tujuan PROPOSED versi game),
   naik level dari EXP menghindari musuh, skill tree hybrid
   15 node/3 cabang (Kabur Cepat, Licin/Mengelak, Porter Tangguh)
   dengan draft 1 dari 3 kartu tiap naik level — Heri hanya skill
   kabur porter, tanpa serangan; Dash berevolusi menjadi
   Teleportasi (node Lv.5, blink melewati rintangan), Lempar Paket
   lama menjadi Lempar Pengalih. Penghalang berjenjang
   slime → goblin → serigala (stage 9) → bandit (11) → penyihir (15)
   → pengawal Raja Iblis (17), upgrade Tas Porter / Sepatu Angin /
   Jubah Pelindung (kekerasan kartun non-grafis). Stage biasa:
   Heri **auto-maju** (kamera tetap, dunia/lajur berjalan), lawan
   diam di tempat tertarik mendekat + membesar perspektif dengan
   animasi idle/telegraph/serangan — bukan lari mengejar.
   **Bos kecil tiap 5 stage**: stage 5 Slime Besar (lompatan
   bertelegraph, hindari/dash 3x, tanpa wajib teleport) dan
   stage 15 Penyihir Liar (charge glow + proyektil bolt, hindari
   4 cast). **Bos besar tiap 10 stage**: stage 10 **Golem**
   menghadang penuh 3 lajur, batu terangkat → trajektori ke
   lingkaran target; lewat hanya via blink/teleport 3x (pinjaman
   segel gerbang `Teleport*` bila node belum dimiliki, dinyatakan
   jujur di prompt/HUD) dan stage 20 Raja Iblis.
4. **Stage 20 — Boss Raja Iblis, pola bertahan** (desain PROPOSED versi
   game; canon Series Bible masih OPEN). Heri sendirian menghindar
   serangan bertelegraph 3 lajur (bola api, sapuan api, hujan meteor)
   sementara Raja Iblis mengumpulkan pasukan di latar; meter
   Dimensional Teleport terisi bertahap dan menghindar
   nyaris/sempurna mempercepatnya. Meter penuh: portal di belakang
   Heri mendatangkan party hero + pasukan kerajaan (Heri yang
   mengantar mereka), pasukan menahan pasukan iblis di latar, lalu
   portal terakhir menjatuhkan gunung menindih Raja Iblis tanpa gore.
   Tidak ada lempar segel. Menang membuka mode bebas; Order Harian terbuka setelah Stage 4 (v0.13.1, PROPOSED otonom) dengan tier pool/reward per progres.

Sistem: 3 tipe paket (reguler/mendesak/rapuh), 5 event pelanggan (pin
bergeser, COD, hujan, pos bendera, menunggu di gerbang), bintang, koin,
save lokal `user://save.json`, mute, order harian deterministik per tanggal.

**Build ini TANPA SDK iklan/IAP dan tanpa tombol monetisasi** — rencana
monetisasi ada di `docs/PLAY-STORE-CHECKLIST.md`.

Kode saat ini: **v0.13.1 (versionCode 15)** — feedback Amani 6 poin (batas lajur 7px, popup EXP anti-overlap, HUD objektif paket→bendera, tombol skill 88px alpha kontekstual+swipe passthrough, Order Harian unlock Stage 4 tier progres panel terkunci non-Button); smoke 314/314, preview `previews/preview-v131-*.png`. Riwayat sebelumnya: v0.11.1 (versionCode 12) — perbaikan temuan
uji HP fisik pertama v0.11.0 (audit `docs/QC-HP-FISIK-V011.md`):
portrait penuh tanpa bar hitam di HP 20:9 (`stretch/aspect=expand`
+ `view_offset`, area desain 720×1280 dipusatkan, background
diperpanjang), pose motor Stage 1–3 default hadap belakang
(`heri_motor_back_0/1`, getaran 2 frame, skala pose ×1,12) dengan
sprite miring hanya selama transisi pindah lajur kanan dan mirror
untuk kiri (pola lari isekai v0.8; cutscene laser jidat tetap
profil samping), dan dokumentasi Play Protect di
`docs/UJI-HP-FISIK.md`. Smoke **248/248**, preview
`previews/preview-v111-01..03-*.png`. Status: **Implemented but
Not Verified di HP fisik** (baru render desktop + smoke; uji
ulang di HP pengguna menunggu) dan **QC gate final v0.11.1 belum
dijalankan** — tidak ada klaim skor untuk versi ini. Build
v0.11.1: APK debug `builds/heri-porter-debug.apk` 55.704.340
byte, SHA256 `788b570b3f3620d51742e20c0b79d9d199b08330d38f952bf7fcd3481af62a7a`; AAB debug-signed
`builds/heri-porter-debug-signed.aab` 55.578.665 byte, SHA256
`6f163c454b4863c9b4b8fe239604e8625bbb00600b6da1b26589ac5cfdeef106`. Badging versionCode 12, versionName 0.11.1,
minSdk 24, target/compileSdk 36; apksigner **Verifies** (v2+v3).
Keduanya debug-signed, **bukan file siap upload Play**.
Riwayat v0.11.0 (versionCode 11) — ending art pass
menutup sisa major QC v0.10 (84,9, art 80): gunung/pasukan
kerajaan/party hero/pasukan iblis/portal sprite detail
(`assets/ending_v11/`, komposisi berlapis parallax, bendera
ritmis, god rays + debu), telegraph golem badge `!` + arc
lintasan batu, ikon Dash chevron teal vs Teleport pusaran ungu
vs Teleport* pinjaman ber-badge segel emas, store asset v11
(`store/icon-512-v11.png`, `store/feature-graphic-1024x500-v11.png`,
`store/screenshot-ending-v11.png`). Tanpa fitur/skill/ads/IAP
baru, gameplay/balancing tidak diubah. **QC independen v0.11
siklus 1 = 85,4 — gate 85 lolos tipis** (UI 87, art 84,
gameplay 86, tutorial 85, feedback 85, HUD 86, store 85) dengan
major wajib fix sebelum listing; fix siklus 1 selesai: alas
gunung feather+puing+debu (tanpa fragmen cakar/jubah pink,
retakan jagged), pasukan/portal utuh dalam frame dan Heri
bebas portal tengah, HUD per fase + strip ending urut 0-1-2-3
label di atas panel, arc golem menyambung dari batu charge
berhalo + tombol margin tepi 20px, icon latar sederhana wajah
+kacamata terbaca 48dp. Smoke **231/231**, preview
`previews/preview-v11-01..07-*.png` (07 = bukti fix QC),
screenshot `screenshots/v11-*.png`. Re-QC siklus 2 belum
dijalankan — skor fix tidak diklaim. Kualitas audio + uji HP
fisik: **Implemented but Not Verified**. Build v0.11.0 fix QC
siklus 1 2026-12-26: APK debug `builds/heri-porter-debug.apk`
55.396.674 byte, SHA256
`c375f4e7ba3acd616aa7301a4d798cedc4956dcf5f4db7fb39c60327a263f030`;
AAB debug-signed `builds/heri-porter-debug-signed.aab`
55.268.574 byte, SHA256
`35ad31495898290bff6afbbfcc76fbe04496f8d67144eaf3ec585ab60c86b13e`.
Badging versionCode 11, versionName 0.11.0, minSdk 24,
target/compileSdk 36; apksigner **Verifies** (v2+v3).
Keduanya debug-signed, **bukan file siap upload Play**.
Riwayat v0.10.0: smoke 220/220, QC 84,9 gate tidak lolos.

**QC independen v0.9.0: siklus 1 = 82,1; siklus 2 final = 84,6 —
gate 85 BELUM lolos** (UI 84, art 88, gameplay 84, tutorial 83,
feedback 83, HUD 84, store 86; tidak ada kategori <75, tetapi
rata-rata di bawah 85). Batas maksimum 2 siklus sudah habis, jadi
v0.9.0 ditutup apa adanya tanpa mengubah gameplay/UI lagi dan
tanpa mengklaim gate lolos. Temuan sisa (kotak hantu bintang
result, ikon node placeholder Tak Terpegang/Badan Licin/Bayangan
Paket, clip menu Upgrade Porter, wrap draft, kosong bawah
draft/shop, pembatas lajur dominan, label LEMPAR SEGEL wrap)
ditutup di v0.10. **QC independen v0.10.0: siklus 1 = 82,3 →
siklus 2 final = 84,9 — gate 85 TIDAK lolos** (UI 88, art 80,
gameplay 87, tutorial 85, feedback 84, HUD 88, store 82).
Batas maksimum 2 siklus habis; v0.10 ditutup apa adanya tanpa
mengubah gameplay/UI lagi dan tanpa mengklaim gate lolos. Sisa
major: art ending gunung/pasukan. Sisa minor: telegraph `!`/
trajektori golem dan pembedaan ikon Dash vs Teleport\*. Detail
final di `docs/QC-REPORT.md`. Riwayat: v0.8.0 QC 87,0 lolos gate,
smoke 187/187; v0.7.0 QC 88,0, smoke 171/171. Detail:
`docs/SKILL-TREE.md`, `docs/V8-ART-ASSETS.md`,
`assets/sprites_v8_canon/CATATAN-INTEGRASI.md`,
`docs/QC-REPORT.md`.

## Toolchain (versi persis yang dipakai)

Terpasang user-local di `~/workspace/toolchains/` oleh
`~/workspace/toolchains/install-toolchain.sh` (idempotent):

| Komponen | Versi |
|---|---|
| Godot | 4.8.stable.official.6b1d9928d (Linux x86_64 + export templates) |
| JDK | Temurin OpenJDK 17 |
| Android SDK | platform-tools, build-tools 36.1.0 (+35.0.0 untuk subproject dataLib template), platforms android-36, cmdline-tools latest, NDK 29.0.14206865, cmake 3.22.1 |
| Target SDK | 36 (Android 16) — syarat Play untuk aplikasi baru |
| Min SDK | 24 (Android 7.0) |
| Arsitektur | arm64-v8a saja |

Catatan: riset awal menyebut Godot 4.7.x; verifikasi ke godotengine.org
menunjukkan stabil terbaru saat build adalah **4.8** (rilis 10 Des 2026),
jadi 4.8 yang dipakai.

## Build ulang

```bash
# 1. Toolchain (sekali saja; unduhan ~2,5 GB)
~/workspace/toolchains/install-toolchain.sh

# 2. Environment
export JAVA_HOME=~/workspace/toolchains/jdk-17
export ANDROID_HOME=~/workspace/toolchains/android-sdk
GODOT=~/workspace/toolchains/godot-4.8/Godot_v4.8-stable_linux.x86_64
cd ~/workspace/projects/heri-porter-game

# 3. Import + smoke test
$GODOT --headless --path . --import
$GODOT --headless --path . --script tests/smoke_test.gd

# 4. Build APK + AAB + verifikasi (satu perintah)
bash tools/build_android.sh
```

`tools/build_android.sh` melakukan: setup editor settings, pasang Android
build template (`tools/install_android_template.sh`), export APK debug
(preset non-Gradle; min/target SDK default template 24/36 terverifikasi via
aapt2 badging), export AAB Gradle, lalu verifikasi badging + apksigner +
ukuran/sha256.

Catatan lingkungan VM: Java/Gradle tidak bisa melewati proxy egress VM
(koneksi ditolak tanpa respons 407), jadi dependensi Gradle di-mirror ke
`~/workspace/toolchains/maven-local/` oleh `tools/mirror_maven.py` (curl,
rekursif POM/.module termasuk file classifier) dan Gradle dijalankan
offline dengan repo file lokal itu. Template juga diset
`-Djava.net.preferIPv4Stack=true` (tanpa itu daemon Gradle gagal di VM ini)
dan distribusi Gradle 8.14.5 diambil dari file lokal. Di mesin normal
dengan internet langsung, mirror ini tidak diperlukan.

Editor settings Godot harus menunjuk ke JDK/Android SDK/debug keystore di
`~/workspace/toolchains/` — script `tools/setup_editor_settings.sh`
menuliskannya ke `~/.config/godot/editor_settings-4.8.tres`.

**Signing:** APK/AAB di `builds/` ditandatangani *debug key* standar untuk
pengujian. Itu **bukan** production upload key dan **tidak siap upload ke
Play**. Upload key adalah rahasia milik pengguna dan belum dibuat — lihat
checklist.

## Struktur

- `scripts/main.gd` — seluruh layar + gameplay + boss + story (satu scene).
- `scripts/game_data.gd` — 20 stage, tipe paket, event, upgrade, skill,
  order harian.
- `scripts/save_manager.gd` — save JSON lokal.
- `assets/sprites_v5/` — sprite frame v5 (20 file kontrak); rig prosedural
  v0.4.0 di `assets/sprites/` dipertahankan sebagai fallback per aktor.
- `assets/bg_v6/` — background/prop v6 (45 aset final); `_raw/` dan
  `_*.png` (contact sheet/mock/tile test) di-exclude dari export.
- `assets/sprites|audio` — art & SFX prosedural buatan sendiri
  (`tools/make_assets.py`, `tools/make_assets_isekai.py`), tanpa aset
  pihak ketiga. Palet mengikuti reference sheet Heri (jaket merah-hitam,
  rambut hitam, kacamata, box/ransel cokelat logo kubus).
- `tests/smoke_test.gd` — 248 pemeriksaan otomatis.
- `screenshots/` — screenshot asli dari render desktop (Xvfb), bukan mockup.
- `store/` — ikon 512×512 + draft feature graphic 1024×500.
- `docs/PLAY-STORE-CHECKLIST.md`, `docs/QC-REPORT.md`.

Screenshot QC dapat dibuat ulang:
`xvfb-run -a $GODOT --path . --resolution 720x1280 -- --shot=boss --out=$PWD/screenshots/boss.png`
(pilihan: menu, map, tree, draft, real, laser, birds, transition, isekai,
enemies, enemieslate, perfect, boss, result, how, shop, teleport0-3,
runstraight0-5, runright, runleft, motorback, motorright, motorleft,
late0-3). Strip animasi:
`screenshots/anim-heri-run-strip.png`, `anim-boss-strip.png`,
`anim-obstacle-strip.png`, `anim-teleport-strip.png`,
`anim-draft-strip.png`, `anim-perfect-strip.png`, `anim-enemy-strip.png`,
`anim-enemy-late-strip.png` (dibuat ulang `tools/make_anim_strips.py`).
