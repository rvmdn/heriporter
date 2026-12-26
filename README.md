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

Kode saat ini: **v0.9.0 (versionCode 9)** — corak medieval satu
palet di seluruh UI (`assets/ui_v9/`: tombol, ribbon cabang,
panel, dan ikon skill dengan bahasa visual yang sama, menggantikan
campuran gaya ornate v0.8), di atas fondasi v0.8.0 (style premium
golden hour, skala karakter chart Heri=1,0, Heri canon berkacamata
lari lurus dari belakang, skill tree hybrid 15 node/draft 1 dari 3,
Dash berevolusi Teleportasi). Smoke **192/192**, preview
`previews/preview-v09-01..07-*.png`, screenshot
`screenshots/v09-*.png`. AAB tetap debug-signed, **bukan file siap
upload**, uji HP fisik belum dilakukan.

**QC independen v0.9.0: siklus 1 = 82,1; siklus 2 final = 84,6 —
gate 85 BELUM lolos** (UI 84, art 88, gameplay 84, tutorial 83,
feedback 83, HUD 84, store 86; tidak ada kategori <75, tetapi
rata-rata di bawah 85). Batas maksimum 2 siklus sudah habis, jadi
v0.9.0 ditutup apa adanya tanpa mengubah gameplay/UI lagi dan
tanpa mengklaim gate lolos. Temuan sisa (kotak hantu bintang
result, ikon node placeholder Tak Terpegang/Badan Licin/Bayangan
Paket, clip menu Upgrade Porter, wrap draft, kosong bawah
draft/shop, pembatas lajur dominan, label LEMPAR SEGEL wrap)
dijadwalkan ditutup di v0.10. Riwayat: v0.8.0 QC 87,0 lolos gate,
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
- `tests/smoke_test.gd` — 192 pemeriksaan otomatis.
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
