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
   slime → goblin → serigala (stage 9) → bandit (11) → golem (13)
   → penyihir (15) → pengawal Raja Iblis (17), upgrade Tas Porter /
   Sepatu Angin / Jubah Pelindung (kekerasan kartun non-grafis).
4. **Stage 20 — Boss Raja Iblis** (desain PROPOSED versi game; canon Series
   Bible masih OPEN). Hindari bola api 3 lajur, ambil paket segel, lempar
   saat inti terbuka. 2 fase. Menang membuka Order Harian + mode bebas.

Sistem: 3 tipe paket (reguler/mendesak/rapuh), 5 event pelanggan (pin
bergeser, COD, hujan, pos bendera, menunggu di gerbang), bintang, koin,
save lokal `user://save.json`, mute, order harian deterministik per tanggal.

**Build ini TANPA SDK iklan/IAP dan tanpa tombol monetisasi** — rencana
monetisasi ada di `docs/PLAY-STORE-CHECKLIST.md`.

Kode saat ini: **v0.8.0 (versionCode 8)** — style premium +
skala karakter chart (Heri acuan 164 px; slime 0,45 goblin 0,65
serigala 0,70 bandit/penyihir 0,95 pengawal 1,15 golem 2,60
Raja Iblis 2,20; perspektif jarak monoton 0,68→1,0, hitbox
golem satu lajur + penanda strip bahaya selebar hitbox di
tanah + lengan transparan/terkompres saat mendekat + spawn
tidak bertumpuk musuh lain), **Heri canon**
berkacamata hitam persegi (desain lama syal oranye/jaket teal
dihapus total dari source game/icon/feature graphic, termasuk
rig + aset sprite lama): gameplay lari **LURUS ke depan dari
belakang** 6 frame (sprite nyamping hanya pindah lajur kanan,
mirror untuk kiri; dash/hit pose khusus) + motor, idle depan
frame animation
6 frame x2 (isekai jubah marun / dunia nyata hoodie
merah-hitam; napas, kedip, betulkan kacamata, kibar) di
menu/result/cutscene, musuh+boss skeleton part per-bagian
(`assets/parts_v8/`, script `tools/make_parts_v8.py`) dengan
idle khas tiap musuh. UI ornate konsisten: medallion node
3 status + ribbon cabang + jalur akar bercahaya di skill
tree, kartu draft ornate per cabang (teks semua kartu muat,
latar terisi panel Heri), panel perkamen
filigree, HUD kayu-emas, tombol skill lingkaran glow,
LEMPAR SEGEL heksagon ornate + tombol menu/peta berbingkai
emas-berlian, rune lajur isekai kontras tinggi, popup EXP
selalu di atas sprite musuh,
tipografi serif fantasi lokal (Liberation Serif, SIL OFL)
gradien/outline emas. Background parallax v8 (far kota
berkabut, tepi hutan/kota, tile jalan rune bercahaya),
partikel kunang-kunang terbatas (mati saat mute), god rays
ringan, dunia nyata golden hour, arena boss ungu-emas.
Sisa QC v0.7 murah ditutup: screenshot perfect/boss segar,
kontras portal, overlay draft menutup HUD+sprite, fallback
placeholder trio dihapus, Cara Main menyebut sapuan tombak
pengawal ke lajur sebelah. Siklus 2 v0.8 menindaklanjuti QC
independen siklus 1 (84,9, belum lolos gate): keterbacaan
golem, kontras lajur, teks draft/tree, screenshot canon
laser/transition/birds segar (laser tepat di jidat, merpati
tanpa syal oranye), ornate segel/menu/peta, strip musuh
jenjang akhir, dan koreksi lari lurus pengguna. Smoke
**187/187**, preview `previews/preview-v08-01..26-*.png`
(21 lari lurus, 22 golem, 23 draft/tree, 24 cutscene canon,
25 ornate, 26 musuh jenjang akhir). AAB tetap
debug-signed, **bukan file siap upload**, uji HP fisik
belum dilakukan. Skor QC siklus 2 belum ada (reviewer
independen berikutnya). Riwayat v0.7.0: skill tree/draft/
EXP, QC independen 88,0, smoke 171/171. Detail:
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
- `tests/smoke_test.gd` — 187 pemeriksaan otomatis.
- `screenshots/` — screenshot asli dari render desktop (Xvfb), bukan mockup.
- `store/` — ikon 512×512 + draft feature graphic 1024×500.
- `docs/PLAY-STORE-CHECKLIST.md`, `docs/QC-REPORT.md`.

Screenshot QC dapat dibuat ulang:
`xvfb-run -a $GODOT --path . --resolution 720x1280 -- --shot=boss --out=$PWD/screenshots/boss.png`
(pilihan: menu, map, tree, draft, real, laser, birds, transition, isekai,
enemies, enemieslate, perfect, boss, result, how, shop, teleport0-3,
runstraight0-5, runright, runleft, late0-3). Strip animasi:
`screenshots/anim-heri-run-strip.png`, `anim-boss-strip.png`,
`anim-obstacle-strip.png`, `anim-teleport-strip.png`,
`anim-draft-strip.png`, `anim-perfect-strip.png`, `anim-enemy-strip.png`,
`anim-enemy-late-strip.png` (dibuat ulang `tools/make_anim_strips.py`).
