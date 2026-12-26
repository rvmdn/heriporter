# Mapping Integrasi Cutscene — untuk Ganjar

Penulis: Masanis, 2026-12-26. Snapshot aset diaudit ulang: **2026-12-26 23:46 WIB**
(snapshot sebelumnya 23:41 WIB, redistribusi) — **semua sel BG/prop/bust yang di
snapshot 23:41 masih ⏳MENUNGGU kini sudah terisi di disk**: BG/prop/UI Bahlul di
`assets/cutscene_v13/` dan 10 bust bumi+epilog Wowo di `assets/karakter_hidup/`
(path nyata + dimensi terverifikasi di tabel dan §Audit). **Ganjar tidak perlu
menunggu aset panel lagi**; yang tersisa adalah keputusan (peringatan 1–5),
`.import` Godot untuk 13 PNG baru, dan integrasi kode. Tim masih bisa menambah
file sesudah snapshot ini, jadi cek ulang isi folder sebelum memasang. Sumber
panel/kunci: `docs/CUTSCENE-DIALOG-CHAPTER.md` (103 panel). Locale saat audit
ulang: VALID (`tools/validate_locales.py` dijalankan read-only, 775=775 kunci).
Audit ini tidak mengubah aset siapa pun, `scripts/main.gd`, maupun locale.
Dokumen pendamping yang sudah sejalan: `docs/CUTSCENE-HANDOFF-GANJAR.md` §3,
`docs/CUTSCENE-ASET.md` (Bahlul), `docs/KARAKTER-HIDUP.md` §6 (Wowo) — catatan
"menunggu Wowo/Bahlul" yang masih tersisa di prosa dokumen pendamping itu basi
per snapshot ini; path di disk + tabel ini yang berlaku.

Legenda: ✅ADA-intro_v12 = sudah ada di `assets/intro_v12/`; ✅ADA-cutscene_v13 =
sudah ada di `assets/cutscene_v13/` (Bahlul); ✅ADA-karakter_hidup/Wowo = sudah ada
di `assets/karakter_hidup/` (Wowo); ✅ADA-ending_v11 = aset ending lama.
Hitungan sel snapshot 23:46: **199/199 sel BG+bust/UI terisi**
(102 sel BG + 97 sel bust/UI papan status; 7 sel memang tanpa aset: layar hitam
Ch7, suara TV, narasi tanpa bust), **2 prop inset ✅** (`boss15.post2`,
`sabotase.pre9`), **0 sel menunggu aset**. Satu aset yang sama dipakai banyak
panel, jadi ini hitungan kebutuhan panel, bukan jumlah file unik.

## Peringatan integrasi (baca sebelum memasang aset)

1. **Konflik identitas bos Stage 5/10/15 belum diputuskan** (build: Slime Besar/Golem/
   Penyihir Liar vs codex: King Slime/Grubnak/Rovan). Di `cutscene_v13` sudah ada
   `bust-king-slime.png`, `bust-goblin-king-grubnak.png`, `bust-bandit-lord-rovan.png`
   sekaligus `bust-golem-fallback.png`, `bust-penyihir-liar-fallback.png`. Dialog ditulis
   netral terhadap konflik ini; bust yang Ganjar pasang akan memutuskannya secara visual —
   jangan pasang versi codex sebelum koordinator/pengguna memutuskan.
2. **`cutscene.ending.pre2` identik teksnya dengan `stage.20.intro`** — tampilkan salah
   satu saja (rekomendasi: panel cutscene, lewati banner intro bila cutscene dimainkan).
3. **Portal orang `cutscene.sabotase.post4`** menunggu keputusan kontinuitas
   (rekomendasi + opsi di review putaran kedua dokumen dialog). Ini keputusan
   staging, bukan aset yang belum dibuat: kandidat `assets/ending_v11/portal.png` ada.
4. BG bos10/bos15 perlu konfirmasi kesesuaian staging oleh Bahlul
   (nama file pos/gerbang vs staging hutan kabut/hutan tambang di dialog);
   varian persis dialog = 2 BG tambahan bila koordinator memintanya.
5. Metadata karakter baru (party healer/scout/heavy, pasukan penyabot) ada sebagai draft
   terpisah `docs/karakter-baru-metadata-draft.json` — belum masuk `data/characters.json`,
   dan kunci `char.*.name` usulan di draft itu belum ada di locale.
6. **Epilog TL-06 masih PROPOSED** (`ending.epilog1–4`): BG halaman istana/jalan
   keluar kota dan bust perwira kerajaan epilog sudah dibuat, tetapi aset jadi
   ≠ canon LOCKED — jangan tampilkan sebagai final tanpa persetujuan pengguna.
   Bust perwira epilog **bukan** `bust-perwira-penyabot` (faksi berbeda).
7. **BG ending `pre*` wajib varian tanpa gunung**
   (`bg-ending-halaman-kastil-tanpa-gunung.png`) agar gunung tidak bocor sebelum
   portal; BG gunung (`bg-ending-halaman-kastil-gunung.png`) mulai `mid*`.
   Tabel di bawah sudah diarahkan begitu per `CUTSCENE-ASET.md`/`HANDOFF` §3.

## Audit ulang 2026-12-26 23:46 WIB (Masanis, redistribusi)

Metode: `find`/`ls` nyata atas folder di bawah + verifikasi eksistensi setiap
path yang dirujuk tabel + dimensi PNG dari header IHDR. Bukan tebakan nama file.

### Inventaris nyata saat snapshot

| Folder | PNG top-level | Isi nyata (ringkas) |
|---|---|---|
| `assets/intro_v12/` | 14 | BG `ch2`–`ch8` (7 file, semua 720×1280; **tidak ada `ch1_*`** — BG Ch1 ada di cutscene_v13), bust `bust-anak-desa`/`bust-wanita-desa` (1024×1024), `bust-kakak-bumi` (620×620), portrait `portrait-heri-bumi`/`portrait-heri-isekai`/`portrait-penjaga-gerbang`/`portrait-wanita-desa-anak` (720×900). Semua punya `.import`. |
| `assets/cutscene_v13/` | 26 | 10 BG 720×1280 (bos5, bos10, bos15, sabotase, ending gunung, **ending tanpa gunung, ch1 gang siang, hutan bangun isekai pagi, epilog istana pagi, epilog jalan keluar kota**) + 13 bust 640×640 (heri-isekai, petani, penjaga-peta, pandai-besi, kapten-pasukan-penyabot, prajurit-kerajaan, putri, clone-raja-iblis-retak, king-slime, goblin-king-grubnak, bandit-lord-rovan, golem-fallback, penyihir-liar-fallback) + **2 prop 640×640 (`prop-kantong-pembayaran-cap-gudang`, `prop-surat-perintah-dua-cap`) + `ui-papan-status` 640×340**. |
| `assets/karakter_hidup/` | 112 | 8 karakter baru lengkap 8/8 file masing-masing (bust 620×620 + chibi + idle0–3 + idle_strip): bos10-grubnak, bos15-rovan, bos20-clone-raja-iblis, party-healer-laras, party-scout-taji, party-heavy-bram, perwira-penyabot, prajurit-loyal. Idle musuh 9 jenis lengkap 5/5 (slime, slime-besar, goblin, serigala, bandit, penyihir-liar, kesatria-hitam, golem, raja-iblis) + `strip-bukti-gerak-idle.png`. **+ 10 bust bumi+epilog 620×620** (pelanggan, pengunjung-warung-1/2, ibu-warung, keponakan, kakak-ipar, pedagang-mencurigakan, anak-tetangga, ibu-anak, perwira-kerajaan-epilog). |
| `concepts/karakter-baru/` | 11 | 8 portrait konsep karakter baru (bos10/bos15/perwira-penyabot/prajurit-loyal 480×1200; party laras/taji/bram 672×1248; bos20-clone 1408×1760) + 2 sheet cek berdampingan Heri (`cek-chibi-…` 5026×1500, `cek-portrait-…` 4492×980) + `cek-bust-bumi-intro-berdampingan.png` 1440×1576 (bukti 10 bust bumi Wowo). Ini konsep/bukti, bukan bust cutscene final dan bukan untuk APK. |

### Yang berubah sejak snapshot 23:41 (semua ⏳ terisi)

**Bahlul — 8 file baru `assets/cutscene_v13/`** (mtime 23:42–23:44 WIB,
dimensi terverifikasi IHDR):

| File | Dimensi | Panel yang terisi |
|---|---|---|
| `bg-ch1-gang-perumahan-siang.png` | 720×1280, `.import` ada | Ch1 panel 1–4 (4 sel BG) |
| `bg-hutan-bangun-isekai-pagi.png` | 720×1280, `.import` ada | Ch7 panel 4–6 + Isekai Ch1 panel 1–3 (6 sel BG) |
| `bg-epilog-halaman-istana-pagi.png` | 720×1280, `.import` ada | Epilog panel 1–3 (3 sel BG, PROPOSED TL-06) |
| `bg-epilog-jalan-keluar-kota.png` | 720×1280, `.import` ada | Epilog panel 4 (1 sel BG, PROPOSED TL-06) |
| `bg-ending-halaman-kastil-tanpa-gunung.png` | 720×1280, `.import` ada | Ending `pre1–pre5` (varian wajib, peringatan 7) |
| `prop-kantong-pembayaran-cap-gudang.png` | 640×640, **belum `.import`** | Inset `cutscene.boss15.post2` |
| `prop-surat-perintah-dua-cap.png` | 640×640, **belum `.import`** | Inset `cutscene.sabotase.pre9` (dua cap besar, tanpa teks terbaca; juga kandidat bukti tertinggal `post5`) |
| `ui-papan-status.png` | 640×340, **belum `.import`** | Ch7 panel 5–6 (2 sel UI; frame saja, teks dirender kode dari locale) |

**Wowo — 10 bust baru `assets/karakter_hidup/`** (semua 620×620, mtime
23:44 WIB, **belum `.import`**; detail penanda + cacat jujur di
`KARAKTER-HIDUP.md` §6, bukti `concepts/karakter-baru/cek-bust-bumi-intro-berdampingan.png`):

| File | Panel yang terisi |
|---|---|
| `bust-pelanggan.png` | Ch1 panel 2 (`intro.ch1.line2`) |
| `bust-pengunjung-warung-1.png` / `bust-pengunjung-warung-2.png` | Ch2 panel 2 / 3 |
| `bust-ibu-warung.png` | Ch2 panel 5 |
| `bust-keponakan.png` | Ch3 panel 1 (crop `concepts/portrait-keponakan-bumi.png`) |
| `bust-kakak-ipar.png` | Ch3 panel 4 (crop `concepts/portrait-kakak-ipar-bumi.png`) |
| `bust-pedagang-mencurigakan.png` | Ch5 panel 2 |
| `bust-anak-tetangga.png` | Ch6 panel 2–3 (2 sel; laki-laki + laser mainan = **PROPOSED**, dialog netral gender) |
| `bust-ibu-anak.png` | Ch6 panel 5 |
| `bust-perwira-kerajaan-epilog.png` | Epilog panel 1 & 3 (2 sel, PROPOSED TL-06; **bukan** perwira penyabot) |

- **Semua path ✅ADA yang dirujuk tabel benar-benar ada** (intro_v12,
  cutscene_v13, karakter_hidup, ending_v11 mountain_reveal/portal/seal_smoke).
  Tidak ada rujukan ✅ yang hilang, dan tidak ada lagi sel ⏳MENUNGGU aset.
- `.import` yang di snapshot 23:41 belum ada untuk 5 bust cutscene_v13,
  15 idle karakter_hidup, `strip-bukti-gerak-idle`, dan 2 sheet `cek-*`
  kini **sudah ada**; yang belum hanya 13 PNG terbaru di atas (+ sheet bukti
  bust bumi di concepts, tidak untuk APK).

### Temuan audit (bukan kebutuhan panel baru, tapi beban integrasi)

1. **`.import` belum ada** untuk 13 PNG panel baru: 2 prop + `ui-papan-status`
   (cutscene_v13) dan 10 bust bumi (karakter_hidup). Ganjar perlu membuka
   editor Godot agar ter-import sebelum build — jangan commit setengah.
2. **Duplikasi bust bos lintas peran**: Grubnak/Rovan/clone ada sebagai
   `cutscene_v13/bust-goblin-king-grubnak|bust-bandit-lord-rovan|bust-clone-raja-iblis-retak`
   (640×640, Bahlul) sekaligus `karakter_hidup/bust-bos10-grubnak|bust-bos15-rovan|bust-bos20-clone-raja-iblis`
   (620×620, Wowo). Koordinator/Ganjar pilih satu sumber per karakter agar APK tidak
   memuat dua-duanya; terkait langsung keputusan konflik lineup peringatan 1.
3. **Ukuran** (PNG top-level saja, tanpa `_raw/`): intro_v12 ±18 MB,
   cutscene_v13 ±29 MB, karakter_hidup ±82 MB (strip idle besar),
   concepts/karakter-baru ±29 MB (tidak untuk APK). Kompresi/konversi saat
   integrasi adalah beban Ganjar (sudah dicatat Bahlul di `CUTSCENE-ASET.md` §2).
4. Status aset baru = **Implemented but Not Verified** (diinspeksi pembuatnya,
   belum terintegrasi build, cross-review Bahlul/Wowo/Fufufafa belum terisi).
   Cacat yang sudah dicatat pembuatnya: ibu warung/ibu anak terbaca muda;
   laser anak tetangga berbentuk pistol mainan chunky (reviewer menilai
   kedekatannya dengan staging Ch7); gender anak tetangga PROPOSED
   (`KARAKTER-HIDUP.md` §6).

### Sisa kebutuhan per peran (setelah audit ini)

**Bahlul — 0 aset panel wajib tersisa.** Opsional/keputusan: konfirmasi staging
BG bos10/bos15 (peringatan 4) dan varian persis dialog bila diminta;
cross-review bust bumi Wowo.

**Wowo — 0 bust panel tersisa.** Opsional/keputusan: retak inti segel bust
clone terbaca/tidak di ukuran tampil; cross-review BG/prop Bahlul; gambar ulang
anak tetangga hanya bila gender dikunci perempuan.

**Ganjar — integrasi (tidak menunggu aset)**: pasang mapping tabel ke kode,
import Godot untuk 13 PNG di temuan 1, pilih sumber bust bos tunggal
(temuan 2), kompresi ukuran (temuan 3), teks papan status dirender kode dari
locale di atas `ui-papan-status.png`, BG ending `pre*` pakai varian tanpa
gunung (peringatan 7), dan jangan tampilkan `ending.pre2` + `stage.20.intro`
dua-duanya (peringatan 2).

**Koordinator/pengguna — keputusan yang menghalangi**: konflik identitas bos
Stage 5/10/15 (peringatan 1); persetujuan epilog TL-06 (peringatan 6 — asetnya
sudah jadi, tinggal tampil/tidak); kontinuitas portal `sabotase.post4`
(peringatan 3); prajurit resolusi memakai `cutscene_v13/bust-prajurit-kerajaan`
atau `karakter_hidup/bust-prajurit-loyal`; metadata karakter baru draft masuk
`data/characters.json` + kunci `char.*.name` atau tidak (peringatan 5);
gender anak tetangga PROPOSED.

## Tabel chapter → panel → kunci locale → background/bust

| Chapter | Panel — pembicara (sisi) | Kunci locale | Background / prop | Bust pembicara |
|---|---|---|---|---|
| Chapter 1 — Kehidupan Kurir | 1 — Heri (kiri) | `intro.ch1.line1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ch1-gang-perumahan-siang.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 1 — Kehidupan Kurir | 2 — Pelanggan (kanan) | `intro.ch1.line2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ch1-gang-perumahan-siang.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-pelanggan.png` |
| Chapter 1 — Kehidupan Kurir | 3 — Heri (kiri) | `intro.ch1.line3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ch1-gang-perumahan-siang.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 1 — Kehidupan Kurir | 4 — Heri (kiri) | `intro.ch1.line4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ch1-gang-perumahan-siang.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 2 — Warung dan Berita | 1 — TV warung (kanan) | `intro.ch2.line1` | ✅ADA-intro_v12 `assets/intro_v12/ch2_warung_malam_tv.png` | — suara TV (di BG) |
| Chapter 2 — Warung dan Berita | 2 — Pengunjung 1 (kanan) | `intro.ch2.line2` | ✅ADA-intro_v12 `assets/intro_v12/ch2_warung_malam_tv.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-pengunjung-warung-1.png` |
| Chapter 2 — Warung dan Berita | 3 — Pengunjung 2 (kanan) | `intro.ch2.line3` | ✅ADA-intro_v12 `assets/intro_v12/ch2_warung_malam_tv.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-pengunjung-warung-2.png` |
| Chapter 2 — Warung dan Berita | 4 — Heri (kiri) | `intro.ch2.line4` | ✅ADA-intro_v12 `assets/intro_v12/ch2_warung_malam_tv.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 2 — Warung dan Berita | 5 — Ibu warung (kanan) | `intro.ch2.line5` | ✅ADA-intro_v12 `assets/intro_v12/ch2_warung_malam_tv.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-ibu-warung.png` |
| Chapter 3 — Pulang ke Rumah | 1 — Keponakan (kanan) | `intro.ch3.line1` | ✅ADA-intro_v12 `assets/intro_v12/ch3_ruang_keluarga.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-keponakan.png` (crop `concepts/portrait-keponakan-bumi.png`) |
| Chapter 3 — Pulang ke Rumah | 2 — Heri (kiri) | `intro.ch3.line2` | ✅ADA-intro_v12 `assets/intro_v12/ch3_ruang_keluarga.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 3 — Pulang ke Rumah | 3 — Kakak (kanan) | `intro.ch3.line3` | ✅ADA-intro_v12 `assets/intro_v12/ch3_ruang_keluarga.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-kakak-bumi.png` |
| Chapter 3 — Pulang ke Rumah | 4 — Kakak ipar (kanan) | `intro.ch3.line4` | ✅ADA-intro_v12 `assets/intro_v12/ch3_ruang_keluarga.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-kakak-ipar.png` (crop `concepts/portrait-kakak-ipar-bumi.png`) |
| Chapter 3 — Pulang ke Rumah | 5 — Heri (kiri) | `intro.ch3.line5` | ✅ADA-intro_v12 `assets/intro_v12/ch3_ruang_keluarga.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 4 — Tengah Malam dan Kulkas | 1 — Heri (kiri) | `intro.ch4.line1` | ✅ADA-intro_v12 `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 4 — Tengah Malam dan Kulkas | 2 — Heri (kiri) | `intro.ch4.line2` | ✅ADA-intro_v12 `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 4 — Tengah Malam dan Kulkas | 3 — Heri (kiri) | `intro.ch4.line3` | ✅ADA-intro_v12 `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 4 — Tengah Malam dan Kulkas | 4 — Heri (kiri) | `intro.ch4.choice_a` | ✅ADA-intro_v12 `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 4 — Tengah Malam dan Kulkas | 5 — Heri (kiri) | `intro.ch4.choice_b` | ✅ADA-intro_v12 `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 4 — Tengah Malam dan Kulkas | 6 — Heri (kiri) | `intro.ch4.line4` | ✅ADA-intro_v12 `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 5 — Pedagang Mencurigakan | 1 — Heri (kiri) | `intro.ch5.line1` | ✅ADA-intro_v12 `assets/intro_v12/ch5_gang_pedagang_mencurigakan.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 5 — Pedagang Mencurigakan | 2 — Pedagang (kanan) | `intro.ch5.line2` | ✅ADA-intro_v12 `assets/intro_v12/ch5_gang_pedagang_mencurigakan.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-pedagang-mencurigakan.png` |
| Chapter 5 — Pedagang Mencurigakan | 3 — Heri (kiri) | `intro.ch5.line3` | ✅ADA-intro_v12 `assets/intro_v12/ch5_gang_pedagang_mencurigakan.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 5 — Pedagang Mencurigakan | 4 — Heri (kiri) | `intro.ch5.line4` | ✅ADA-intro_v12 `assets/intro_v12/ch5_gang_pedagang_mencurigakan.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 6 — Titik Merah Mainan | 1 — Heri (kiri) | `intro.ch6.line1` | ✅ADA-intro_v12 `assets/intro_v12/ch6_gang_sore_anak_tetangga.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 6 — Titik Merah Mainan | 2 — Anak tetangga (kanan) | `intro.ch6.line2` | ✅ADA-intro_v12 `assets/intro_v12/ch6_gang_sore_anak_tetangga.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-anak-tetangga.png` (laki-laki + laser mainan, PROPOSED — dialog netral gender) |
| Chapter 6 — Titik Merah Mainan | 3 — Anak tetangga (kanan) | `intro.ch6.line3` | ✅ADA-intro_v12 `assets/intro_v12/ch6_gang_sore_anak_tetangga.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-anak-tetangga.png` (laki-laki + laser mainan, PROPOSED — dialog netral gender) |
| Chapter 6 — Titik Merah Mainan | 4 — Heri (kiri) | `intro.ch6.line4` | ✅ADA-intro_v12 `assets/intro_v12/ch6_gang_sore_anak_tetangga.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 6 — Titik Merah Mainan | 5 — Ibu anak (kanan) | `intro.ch6.line5` | ✅ADA-intro_v12 `assets/intro_v12/ch6_gang_sore_anak_tetangga.png` | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-ibu-anak.png` |
| Chapter 7 — Pengiriman Terakhir | 1 — Heri (kiri) | `intro.ch7.line1` | ✅ADA-intro_v12 `assets/intro_v12/ch7_gang_senja_sepi.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-heri-bumi.png` |
| Chapter 7 — Pengiriman Terakhir | 2 — (Hening) (tengah) | `intro.ch7.line2` | ✅ADA-intro_v12 `assets/intro_v12/ch7_gang_senja_sepi.png` | — tanpa bust |
| Chapter 7 — Pengiriman Terakhir | 3 — (Layar hitam) (tengah) | `intro.ch7.line3` | — layar hitam (tanpa aset BG) | — tanpa bust |
| Chapter 7 — Pengiriman Terakhir | 4 — Heri (kiri) | `intro.isekai1.line1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Chapter 7 — Pengiriman Terakhir | 5 — Papan Status (kanan) | `intro.isekai1.line2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/ui-papan-status.png` (640×340, frame saja — teks dirender kode dari locale, bukan bust) |
| Chapter 7 — Pengiriman Terakhir | 6 — Papan Status (kanan) | `intro.ch7.status_board` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/ui-papan-status.png` (640×340, frame saja — teks dirender kode dari locale, bukan bust) |
| Isekai Chapter 1 — Gerbang Desa Pertama | 1 — Heri (kiri) | `intro.isekai1.line3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 2 — Heri (kiri) | `intro.isekai1.line4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 3 — Heri (kiri) | `intro.isekai1.line5` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 4 — Penjaga Gerbang (kanan) | `intro.isekai1.gate1` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-intro_v12 `assets/intro_v12/portrait-penjaga-gerbang.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 5 — Heri (kiri) | `intro.isekai1.gate2` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 6 — Wanita Desa (kanan) | `intro.isekai1.gate3` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-wanita-desa.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 7 — Anak Desa (kanan) | `intro.isekai1.gate4` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-anak-desa.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 8 — Heri (kiri) | `intro.isekai1.gate5` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Isekai Chapter 1 — Gerbang Desa Pertama | 9 — Wanita Desa (kanan) | `intro.isekai1.gate6` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-wanita-desa.png` |
| Stage 5 — Slime Besar | 1 — Petani (kanan) | `cutscene.boss5.pre1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-petani.png` |
| Stage 5 — Slime Besar | 2 — Heri (kiri) | `cutscene.boss5.pre2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 5 — Slime Besar | 3 — Petani (kanan) | `cutscene.boss5.pre3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-petani.png` |
| Stage 5 — Slime Besar | 4 — Heri (kiri) | `cutscene.boss5.pre4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 5 — sesudah gameplay | 1 — Petani (kanan) | `cutscene.boss5.post1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-petani.png` |
| Stage 5 — sesudah gameplay | 2 — Heri (kiri) | `cutscene.boss5.post2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 5 — sesudah gameplay | 3 — Petani (kanan) | `cutscene.boss5.post3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos5-ladang-lembah-embun.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-petani.png` |
| Stage 10 — Golem | 1 — Penjaga Peta (kanan) | `cutscene.boss10.pre1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-penjaga-peta.png` |
| Stage 10 — Golem | 2 — Heri (kiri) | `cutscene.boss10.pre2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 10 — Golem | 3 — Penjaga Peta (kanan) | `cutscene.boss10.pre3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-penjaga-peta.png` |
| Stage 10 — Golem | 4 — Heri (kiri) | `cutscene.boss10.pre4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 10 — sesudah gameplay | 1 — Penjaga Peta (kanan) | `cutscene.boss10.post1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-penjaga-peta.png` |
| Stage 10 — sesudah gameplay | 2 — Heri (kiri) | `cutscene.boss10.post2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 10 — sesudah gameplay | 3 — Penjaga Peta (kanan) | `cutscene.boss10.post3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos10-gerbang-akar-rawa.png` ⚠staging dialog: ujung hutan kabut — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-penjaga-peta.png` |
| Stage 15 — Penyihir Liar | 1 — Pandai Besi (kanan) | `cutscene.boss15.pre1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-pandai-besi.png` |
| Stage 15 — Penyihir Liar | 2 — Heri (kiri) | `cutscene.boss15.pre2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 15 — Penyihir Liar | 3 — Pandai Besi (kanan) | `cutscene.boss15.pre3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-pandai-besi.png` |
| Stage 15 — Penyihir Liar | 4 — Heri (kiri) | `cutscene.boss15.pre4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 15 — sesudah gameplay | 1 — Pandai Besi (kanan) | `cutscene.boss15.post1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-pandai-besi.png` |
| Stage 15 — sesudah gameplay | 2 — Heri (kiri) | `cutscene.boss15.post2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian + prop inset ✅ADA-cutscene_v13 `assets/cutscene_v13/prop-kantong-pembayaran-cap-gudang.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Stage 15 — sesudah gameplay | 3 — Pandai Besi (kanan) | `cutscene.boss15.post3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-pandai-besi.png` |
| Stage 15 — sesudah gameplay | 4 — Heri (kiri) | `cutscene.boss15.post4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-bos15-pos-tol-celah.png` ⚠staging dialog: ujung hutan tambang/gerobak besi — Bahlul konfirmasi kesesuaian | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Cegatan | 1 — Heri (kiri) | `cutscene.sabotase.pre1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Cegatan | 2 — Kapten Pasukan (kanan) | `cutscene.sabotase.pre2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-kapten-pasukan-penyabot.png` |
| Cegatan | 3 — Heri (kiri) | `cutscene.sabotase.pre3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Cegatan | 4 — Kapten Pasukan (kanan) | `cutscene.sabotase.pre4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-kapten-pasukan-penyabot.png` |
| Cegatan | 5 — Wanita Desa (kanan) | `cutscene.sabotase.pre5` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-wanita-desa.png` |
| Cegatan | 6 — Anak Desa (kanan) | `cutscene.sabotase.pre6` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-anak-desa.png` |
| Cegatan | 7 — Heri (kiri) | `cutscene.sabotase.pre7` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Cegatan | 8 — Kapten Pasukan (kanan) | `cutscene.sabotase.pre8` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-kapten-pasukan-penyabot.png` |
| Cegatan | 9 — Heri (kiri) | `cutscene.sabotase.pre9` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` + prop inset ✅ADA-cutscene_v13 `assets/cutscene_v13/prop-surat-perintah-dua-cap.png` (dua cap besar, tanpa teks terbaca) | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Resolusi | 1 — Prajurit (kanan) | `cutscene.sabotase.post1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-prajurit-kerajaan.png` (kandidat lain Wowo: `assets/karakter_hidup/bust-prajurit-loyal.png`) ⚠konfirmasi Bahlul/Wowo mana yang untuk prajurit penyabot yang ragu |
| Resolusi | 2 — Kapten Pasukan (kanan) | `cutscene.sabotase.post2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-kapten-pasukan-penyabot.png` |
| Resolusi | 3 — Heri (kiri) | `cutscene.sabotase.post3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Resolusi | 4 — Heri (kiri) | `cutscene.sabotase.post4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` + portal anchor ⚠KEPUTUSAN kontinuitas (lihat review putaran kedua; bukan menunggu aset) — kandidat `assets/ending_v11/portal.png` ✅ADA-ending_v11, cek gaya | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Resolusi | 5 — (Narasi) (tengah) | `cutscene.sabotase.post5` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-sabotase-pos-cegatan.png` + inset opsional bukti tertinggal ✅ADA-cutscene_v13 `assets/cutscene_v13/prop-surat-perintah-dua-cap.png` | — tanpa bust |
| Resolusi | 6 — Wanita Desa (kanan) | `cutscene.sabotase.post6` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-wanita-desa.png` |
| Resolusi | 7 — Heri (kiri) | `cutscene.sabotase.post7` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Resolusi | 8 — Anak Desa (kanan) | `cutscene.sabotase.post8` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-intro_v12 `assets/intro_v12/bust-anak-desa.png` |
| Resolusi | 9 — Heri (kiri) | `cutscene.sabotase.post9` | ✅ADA-intro_v12 `assets/intro_v12/ch8_gerbang_desa.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Tiba di kastil | 1 — Heri (kiri) | `cutscene.ending.pre1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-tanpa-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Tiba di kastil | 2 — Raja Iblis (kanan) | `cutscene.ending.pre2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-tanpa-gunung.png` ⚠teks identik `stage.20.intro`: tampilkan salah satu saja | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-clone-raja-iblis-retak.png` |
| Tiba di kastil | 3 — Heri (kiri) | `cutscene.ending.pre3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-tanpa-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Tiba di kastil | 4 — Raja Iblis (kanan) | `cutscene.ending.pre4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-tanpa-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-clone-raja-iblis-retak.png` |
| Tiba di kastil | 5 — Heri (kiri) | `cutscene.ending.pre5` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-tanpa-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Portal pasukan + portal gunung | 1 — Heri (kiri) | `cutscene.ending.mid1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Portal pasukan + portal gunung | 2 — Putri (kanan) | `cutscene.ending.mid2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` + latar party hero/pasukan: `assets/karakter_hidup/bust-party-healer-laras.png`, `bust-party-scout-taji.png`, `bust-party-heavy-bram.png` ✅ADA-karakter_hidup/Wowo (snapshot) | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-putri.png` (party latar: `assets/karakter_hidup/bust-party-*.png` ✅ADA/Wowo) |
| Portal pasukan + portal gunung | 3 — Heri (kiri) | `cutscene.ending.mid3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Portal pasukan + portal gunung | 4 — (Narasi) (tengah) | `cutscene.ending.mid4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` + gunung: `assets/ending_v11/mountain_reveal.png` ✅ADA-ending_v11 (cek gaya §1.8) | — tanpa bust |
| Reveal clone | 1 — (Narasi) (tengah) | `cutscene.ending.reveal1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` + asap segel kosong/retak: `assets/ending_v11/seal_smoke.png` ✅ADA-ending_v11 (cek gaya §1.8) | — tanpa bust |
| Reveal clone | 2 — Putri (kanan) | `cutscene.ending.reveal2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-putri.png` (party latar: `assets/karakter_hidup/bust-party-*.png` ✅ADA/Wowo) |
| Reveal clone | 3 — Heri (kiri) | `cutscene.ending.reveal3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Reveal clone | 4 — Putri (kanan) | `cutscene.ending.reveal4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-putri.png` (party latar: `assets/karakter_hidup/bust-party-*.png` ✅ADA/Wowo) |
| Reveal clone | 5 — Heri (kiri) | `cutscene.ending.reveal5` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Reveal clone | 6 — Putri (kanan) | `cutscene.ending.reveal6` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-ending-halaman-kastil-gunung.png` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-putri.png` (party latar: `assets/karakter_hidup/bust-party-*.png` ✅ADA/Wowo) |
| Epilog — menolak kontrak eksklusif | 1 — Perwira Kerajaan (kanan) | `cutscene.ending.epilog1` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-epilog-halaman-istana-pagi.png` (epilog PROPOSED TL-06) | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-perwira-kerajaan-epilog.png` (epilog PROPOSED TL-06; ⚠JANGAN pakai `bust-perwira-penyabot`, faksi berbeda) |
| Epilog — menolak kontrak eksklusif | 2 — Heri (kiri) | `cutscene.ending.epilog2` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-epilog-halaman-istana-pagi.png` (epilog PROPOSED TL-06) | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
| Epilog — menolak kontrak eksklusif | 3 — Perwira Kerajaan (kanan) | `cutscene.ending.epilog3` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-epilog-halaman-istana-pagi.png` (epilog PROPOSED TL-06) | ✅ADA-karakter_hidup/Wowo `assets/karakter_hidup/bust-perwira-kerajaan-epilog.png` (epilog PROPOSED TL-06; ⚠JANGAN pakai `bust-perwira-penyabot`, faksi berbeda) |
| Epilog — menolak kontrak eksklusif | 4 — Heri (kiri) | `cutscene.ending.epilog4` | ✅ADA-cutscene_v13 `assets/cutscene_v13/bg-epilog-jalan-keluar-kota.png` (epilog PROPOSED TL-06) | ✅ADA-cutscene_v13 `assets/cutscene_v13/bust-heri-isekai.png` |
