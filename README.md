# Heri Porter: Antar Paket! — MVP Play Store

Game casual Android (Godot 4.8, portrait 720×1280, Compatibility renderer,
offline). Arc campaign 20 stage:

1. **Stage 1–3 — Tutorial dunia nyata.** Heri kurir motor matic antar paket
   di kota Indonesia (pindah lajur → kondisi paket → timer/COD).
   Stage 3 berakhir dengan beat cerita: Heri tertembak (non-grafis,
   penembak tidak diungkap).
2. **Transisi isekai.** Heri terbangun di dunia lain sebagai porter **Lv.0**:
   tanpa motor, tanpa skill, kapasitas 10 kg.
3. **Stage 4–19 — Isekai.** Quest antar barang antar desa/kota fantasi,
   naik level, skill Dash (Lv.2) / Perisai Paket (Lv.4) / Lempar Paket
   (Lv.6), upgrade Tas Porter / Sepatu Angin / Jubah Pelindung, rintangan
   slime/goblin/jebakan sihir/gerobak (kekerasan kartun non-grafis).
4. **Stage 20 — Boss Raja Iblis** (desain PROPOSED versi game; canon Series
   Bible masih OPEN). Hindari bola api 3 lajur, ambil paket segel, lempar
   saat inti terbuka. 2 fase. Menang membuka Order Harian + mode bebas.

Sistem: 3 tipe paket (reguler/mendesak/rapuh), 5 event pelanggan (pin
bergeser, COD, hujan, pos bendera, menunggu di gerbang), bintang, koin,
save lokal `user://save.json`, mute, order harian deterministik per tanggal.

**Build ini TANPA SDK iklan/IAP dan tanpa tombol monetisasi** — rencana
monetisasi ada di `docs/PLAY-STORE-CHECKLIST.md`.

Build terakhir: **v0.4.0 (versionCode 4)**, smoke test **81/81**, APK
debug target SDK 36 terverifikasi. Iterasi terarah dua siklus
memperbaiki 9 temuan v0.3.0 + padding/wrapping teks semua layar +
animasi rig per bagian + redesign karakter (syal oranye berkibar,
jaket teal, tas rangka kayu, boss armor/mahkota). Skor gate v0.4.0
**tidak tersedia** (laporan review independen tidak dapat dipulihkan;
skor sah terakhir 82,1/100 v0.3.0) — gate tidak dinyatakan lolos.
Detail di `docs/QC-REPORT.md`. AAB tetap debug-signed, bukan file
siap upload.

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
- `assets/sprites|audio` — art & SFX prosedural buatan sendiri
  (`tools/make_assets.py`, `tools/make_assets_isekai.py`), tanpa aset
  pihak ketiga. Palet mengikuti reference sheet Heri (jaket merah-hitam,
  rambut hitam, kacamata, box/ransel cokelat logo kubus).
- `tests/smoke_test.gd` — 81 pemeriksaan otomatis.
- `screenshots/` — screenshot asli dari render desktop (Xvfb), bukan mockup.
- `store/` — ikon 512×512 + draft feature graphic 1024×500.
- `docs/PLAY-STORE-CHECKLIST.md`, `docs/QC-REPORT.md`.

Screenshot QC dapat dibuat ulang:
`xvfb-run -a $GODOT --path . --resolution 720x1280 -- --shot=boss --out=$PWD/screenshots/boss.png`
(pilihan: menu, map, real, laser, birds, transition, isekai, boss, result,
how, shop). Strip animasi: `screenshots/anim-heri-run-strip.png`,
`anim-boss-strip.png`.
