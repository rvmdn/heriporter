# Aset Cutscene Panel per Chapter — Heri Porter: Kang Paket

Penulis: Bahlul (visual/cutscene), 2026-12-26.
Status: **Implemented but Not Verified** — aset + preview selesai dan dicek
sendiri berdampingan sheet keluarga (§1.8 codex). Review Wowo (style §1.8,
`docs/CUTSCENE-CROSSREVIEW.md`) sudah masuk: dua edit lokal yang diminta
(inti segel clone + plume kapten) selesai 2026-12-26, menunggu cek ulang
Wowo/Fufufafa sebelum dinyatakan lolos final.
Integrasi ke kode (`scripts/main.gd`) **belum** dilakukan — menyusul oleh
Ganjar setelah aset + dialog (`docs/CUTSCENE-DIALOG-CHAPTER.md`, Masanis)
lolos review.

Gaya yang dipakai (keputusan pengguna): panel gambar + teks, tanpa video
berat; latar scene terbuka ±2/3 layar atas; kotak dialog gelap
semi-transparan di bawah; bust kecil di sudut kotak + label nama kuning;
Heri (dan pihaknya) kiri, lawan kanan; tanpa portrait besar berbingkai
saat bercakap. Satu bahasa visual §1.8: painterly anime, palet medieval
teal-oranye-ungu-emas-krem, latar bust teal damask + bingkai emas tipis,
acuan `concepts/portrait-keluarga-cek-bumi-isekai.png`.

---

## 1. Audit kelengkapan intro existing (`assets/intro_v12/`, tidak dibuat ulang)

Ada: BG `ch2_warung_malam_tv`, `ch3_ruang_keluarga`,
`ch4_dapur_tengah_malam_kulkas`, `ch5_gang_pedagang_mencurigakan`,
`ch6_gang_sore_anak_tetangga`, `ch7_gang_senja_sepi`,
`ch8_gerbang_desa` (semua 720×1280); bust `bust-anak-desa` (perempuan,
kuncir dua pita oranye — konsisten), `bust-wanita-desa`,
`bust-kakak-bumi`; portrait `portrait-heri-bumi`, `portrait-heri-isekai`,
`portrait-penjaga-gerbang`, `portrait-wanita-desa-anak` (720×900).

Celah terhadap staging dialog Masanis Bagian A:

- ~~BG Chapter 1 (gang perumahan siang) belum ada~~ **DITUTUP 2026-12-26
  23:41** (redistribusi): `cutscene_v13/bg-ch1-gang-perumahan-siang.png`.
- Bust pembicara bumi belum ada: Pelanggan, Pengunjung 1, Pengunjung 2,
  Ibu Warung, Keponakan, Kakak Ipar, Pedagang, Anak Tetangga, Ibu Anak,
  dan bust Heri bumi (yang ada portrait 720×900, bisa di-crop jadi bust
  seperti `bust-heri-isekai` di v13).
- Bust Penjaga Gerbang belum ada (yang ada portrait; crop cukup).
- ~~BG hutan asing pagi (bangun isekai) belum ada~~ **DITUTUP 2026-12-26
  23:41**: `cutscene_v13/bg-hutan-bangun-isekai-pagi.png` (desa kejauhan
  terlihat di latar); `ch8_gerbang_desa` menutup cutscene gerbang.

## 2. Aset baru `assets/cutscene_v13/`

Background 720×1280 PNG (generate baru, tanpa karakter/teks, sepertiga
bawah lebih gelap untuk kotak dialog):

| File | Chapter | Isi |
|---|---|---|
| `bg-bos5-ladang-lembah-embun.png` | Bos Stage 5 (H1) | Jalan setapak ladang Lembah Embun fajar, jejak slime |
| `bg-bos10-gerbang-akar-rawa.png` | Bos Stage 10 (N2) | Gerbang akar benteng rawa kabut, lampion, menara goblin |
| `bg-bos15-pos-tol-celah.png` | Bos Stage 15 (N3) | Pos tol celah pegunungan, palang tol, pondok pos |
| `bg-sabotase-pos-cegatan.png` | Sabotase/sandera (TL-10) | Pos cegatan kerajaan senja: gerobak suplai tersegel, tenda pos + panji kerajaan, rak tombak |
| `bg-ending-halaman-kastil-gunung.png` | Ending Stage 20 | Halaman kastil Benua Kelam: gunung miring hasil portal, asap segel ungu, cincin portal memudar, fajar |
| `bg-ending-halaman-kastil-tanpa-gunung.png` | Ending panel tiba `pre*` | Varian edit BG gunung: kastil gelap utuh, tanpa gunung/portal/asap segel — panel tiba sebelum portal gunung (2026-12-26) |
| `bg-ch1-gang-perumahan-siang.png` | Chapter 1 bumi | Gang perumahan siang: motor kurir + box, paket label kosong di gerbang, jemuran, tanpa orang/teks (2026-12-26) |
| `bg-hutan-bangun-isekai-pagi.png` | Ch7 panel 4–6 + Isekai Ch1 panel 1–3 | Hutan asing pagi, god rays, jalan setapak, desa + menara kejauhan (2026-12-26) |
| `bg-epilog-halaman-istana-pagi.png` | Epilog `epilog1–3` | Halaman istana pagi: tangga seremonial, panji teal emblem matahari emas, air mancur (2026-12-26) |
| `bg-epilog-jalan-keluar-kota.png` | Epilog `epilog4` | Jalan keluar kota pagi: gerbang/dinding kota kiri, papan penunjuk kosong, bukit + gunung jauh (2026-12-26) |

Bust pembicara 640×640 PNG (generate baru kecuali ditandai crop):

| File | Pembicara | Catatan |
|---|---|---|
| `bust-petani.png` | Petani (bos 5) | Topi jerami, cangkul di bahu, gestur menahan |
| `bust-penjaga-peta.png` | Penjaga Peta (bos 10) | Kacamata kuningan, gulungan peta tanpa huruf terbaca |
| `bust-pandai-besi.png` | Pandai Besi (bos 15) | Apron kulit, palu di bahu, noda jelaga |
| `bust-kapten-pasukan-penyabot.png` | Kapten Pasukan (sabotase) | Pauldron baja, tabard teal emblem matahari emas, selempang ungu faksi. **Plume ungu dihapus 2026-12-26** (cross-review Wowo: terbaca gumpalan bulu melayang di 158px); selempang + emblem penanda faksi yang bekerja |
| `bust-prajurit-kerajaan.png` | Prajurit (sabotase resolusi) | Seragam versi sederhana kapten, tombak tegak tidak ditodongkan, ekspresi ragu |
| `bust-clone-raja-iblis-retak.png` | Raja Iblis / clone (ending) | Desain sama portrait Raja Iblis; **inti segel dada retak**, retakan ungu menyala di wajah/armor, asap segel bocor — seed LOCKED TL-11. **Edit lokal 2026-12-26** (cross-review Wowo): inti diperbesar dari tekstur asli, glow dikurangi, retak garis gelap tebal menembus lingkaran segel; terverifikasi terbaca di render 158px dan 79px (lihat §5) |
| `bust-heri-isekai.png` | Heri (semua chapter isekai) | Crop `intro_v12/portrait-heri-isekai.png` |
| `bust-putri.png` | Putri (ending) | Crop `concepts/portrait-heroine-putri.png` |
| `bust-king-slime.png` | King Slime (codex §4.1) | Crop `concepts/portrait-monster-slime-besar.png` — kartu bos/codex |
| `bust-goblin-king-grubnak.png` | Goblin King Grubnak (codex §4.2) | Mahkota akar, mantel bulu — kartu bos/codex |
| `bust-bandit-lord-rovan.png` | Bandit Lord Rovan (codex §4.3) | Mantel ungu-emas, kunci tol + segel buku kas — kartu bos/codex |
| `bust-golem-fallback.png` | Golem (build Stage 10) | Crop `concepts/portrait-monster-golem.png` — fallback lineup build |
| `bust-penyihir-liar-fallback.png` | Penyihir Liar (build Stage 15) | Crop `concepts/portrait-monster-penyihir-liar.png` — fallback lineup build |

Reuse dari intro (jangan duplikasi): `intro_v12/bust-wanita-desa.png`,
`intro_v12/bust-anak-desa.png` (sandera + gerbang),
`intro_v12/ch8_gerbang_desa.png` (resolusi sabotase di gerbang desa).

Prop close-up + UI (redistribusi Bahlul 2026-12-26, menutup sisa
INTEGRASI; satu bahasa visual §1.8, latar teal damask + bingkai emas
sama seperti bust):

| File | Panel | Isi |
|---|---|---|
| `prop-kantong-pembayaran-cap-gudang.png` (640×640) | `cutscene.boss15.post2` | Kantong koin krem, tali ungu-emas + kunci gudang kuningan, koin emas; **satu cap lingkaran besar tinta teal: emblem matahari emas kerajaan di atas siluet gudang**, cincin tanda abstrak — tanpa huruf/angka terbaca |
| `prop-surat-perintah-dua-cap.png` (640×640) | `cutscene.sabotase.pre9` (juga bukti tertinggal `post5`) | Perkamen perintah miring, baris coretan tinta tak terbaca + baris bentuk nomor abstrak buram di atas; **dua cap lingkaran besar berdampingan tumpang tindih miring (kiri teal, kanan ungu)**, masing-masing emblem matahari emas — tanpa teks terbaca, sesuai keputusan review dialog |
| `ui-papan-status.png` (640×340, transparan) | Ch7 panel 5–6 (`intro.isekai1.line2`, `intro.ch7.status_board`) | Frame papan melayang: isi navy-teal semi-transparan, damask samar, bingkai emas ganda, medali matahari emas di tepi atas, permata ungu sudut, glow teal samar. **Teks tidak dibakar** — dirender kode dari locale (lihat §4). Regenerasi: `tools/make_ui_papan_status.py` |

Raw generate tersimpan di `assets/cutscene_v13/_raw/` (webp 1024/720×1280).
Total folder ±27 MB; BG ±1,6–2,0 MB/file, bust ±0,73–0,90 MB/file —
Ganjar pertimbangkan konversi WebP/JPG saat import agar APK tidak membengkak.

### Konflik lineup bos (jujur, belum diputuskan pengguna)

Dialog Masanis mengikuti **build** (Slime Besar / Golem / Penyihir Liar;
pembicara NPC petani/penjaga peta/pandai besi), codex §4 mengusulkan
King Slime / Grubnak / Rovan (TIMELINE §6.2.1, konflik terbuka).
Aset v13 menutup dua-duanya: bust NPC + fallback golem/penyihir untuk
dialog build, bust King Slime/Grubnak/Rovan untuk kartu bos codex.
BG bos10 gerbang akar rawa dan BG bos15 pos tol mengikuti region codex
(N2/N3); staging dialog menyebut "ujung hutan kabut" dan "ujung hutan
tambang + gerobak besi" — BG v13 masih satu region dan terbaca sebagai
lokasi stage-nya, tetapi tidak menampilkan golem/gerobak besi. Bila
koordinator mau staging persis dialog, perlu 2 BG varian tambahan.

## 3. Mapping chapter/panel (kunci dialog Masanis)

| Chapter | BG | Bust per panel |
|---|---|---|
| Bos 5 pre/post (`cutscene.boss5.*`) | `bg-bos5-ladang-lembah-embun` | Petani kanan, Heri kiri |
| Bos 10 pre/post (`cutscene.boss10.*`) | `bg-bos10-gerbang-akar-rawa` | Penjaga Peta kanan, Heri kiri |
| Bos 15 pre/post (`cutscene.boss15.*`) | `bg-bos15-pos-tol-celah` | Pandai Besi kanan, Heri kiri; panel `post2` + inset prop `prop-kantong-pembayaran-cap-gudang` |
| Sabotase cegatan+resolusi (`cutscene.sabotase.*`) | `bg-sabotase-pos-cegatan`; post6–9 `intro_v12/ch8_gerbang_desa` | Heri kiri; Kapten/Prajurit/Wanita/Anak kanan; narasi tengah tanpa bust; panel `pre9` + inset prop `prop-surat-perintah-dua-cap` |
| Chapter 1 bumi (`intro.ch1.*`) | `bg-ch1-gang-perumahan-siang` | Heri kiri (portrait bumi existing); Pelanggan kanan menunggu Wowo |
| Bangun isekai (`intro.isekai1.line1–5`, `intro.ch7.status_board`) | `bg-hutan-bangun-isekai-pagi` | Heri kiri; panel papan status: `ui-papan-status` melayang tengah scene, tanpa bust/sosok lain |
| Ending tiba (`cutscene.ending.pre*`) | `bg-ending-halaman-kastil-tanpa-gunung` | Heri kiri; Clone (label "Raja Iblis") kanan |
| Ending portal/reveal (`cutscene.ending.mid/reveal*`) | `bg-ending-halaman-kastil-gunung` | Heri kiri; Clone/Putri kanan; narasi tengah tanpa bust |
| Ending epilog (`cutscene.ending.epilog1–3` / `epilog4`) | `bg-epilog-halaman-istana-pagi` / `bg-epilog-jalan-keluar-kota` | Heri kiri; Perwira Kerajaan kanan **menunggu Wowo** (jangan pakai bust perwira penyabot) |

Catatan staging ending (ditutup 2026-12-26): panel tiba `pre*` memakai
varian tanpa gunung; BG gunung hanya mulai panel portal gunung/reveal,
jadi gunung tidak lagi bocor terlihat sebelum waktunya.

## 4. Spesifikasi integrasi untuk Ganjar

Acuan visual: `previews/preview-cutscene-*.png` (7 panel, teks asli
dialog Masanis) + `tools/make_preview_cutscene_v13.py` (komposit
referensi, jalankan ulang untuk regenerasi preview).

Layout pada kanvas desain 720×1280:

- BG full-screen 720×1280; scene terbuka sampai y≈856 (±2/3 layar).
- Bar judul atas: pill gelap semi-transparan (18,22)–(512,76), teks
  judul chapter putih; tombol "× Menu" pill (528,22)–(702,76).
  Font judul menyusut otomatis agar tidak menabrak tombol Menu.
- Kotak dialog: (24,856)–(696,1216), radius 26, isi
  RGBA(14,12,42,222), outline emas 3px.
- Bust 158×158 di sudut dalam kotak (padding 26): kiri untuk
  Heri/pihaknya, kanan untuk lawan; radius 14, outline emas 3px.
  Label nama kuning bold di bawah bust, rata tengah terhadap bust,
  font menyusut otomatis (27→18px) agar nama panjang
  ("Kapten Pasukan", "Penjaga Peta") tidak tembus tepi kotak.
- Teks dialog putih di sisi berlawanan bust, lebar aman
  720 − 24×2 − 26×2 − 158 − 24 = 438px, padding atas 30 dari tepi kotak.
  Font dasar 33px/line-height 44; **menyusut otomatis 33→31→29→27**
  untuk baris >~140 karakter (terbukti perlu: `ending.reveal2` 150
  karakter = 6 baris, muat di 31px; di 33px tembus panel).
  Batas bawah teks y=1138; di bawahnya baris "Panel x/y" kiri +
  tombol Lewati/Lanjut kanan.
- Panel narasi (sisi tengah): tanpa bust, teks rata tengah lebar penuh
  kotak; panel layar hitam Ch7 tetap hitam penuh.
- Prop close-up (`boss15.post2`, `sabotase.pre9`): inset 300×300 di
  kanan-atas area scene (392,116)–(692,416), radius 18, outline emas
  4px + bayangan lembut; bust + dialog berjalan seperti biasa. Cap
  terbaca jelas di ukuran inset ini (terverifikasi preview).
- Papan status (Ch7 panel 5–6): `ui-papan-status.png` 640×340
  ditampilkan lebar 540 (x=90, y≈150) tengah scene. Teks dirender kode
  dari locale, **bukan dibakar ke aset** (satu aset untuk ID/EN):
  header `intro.speaker.status_board` ("Papan Status"/"Status Board")
  kuning bold rata tengah di area aset (70,58)–(570,116); baris utama
  `intro.ch7.status_board` ("Job: Porter — Lv.0", sama di ID/EN) putih
  bold rata tengah di area (50,152)–(590,248); divider y=132 sudah
  tergambar. Tidak ada area stat lain — locale hanya punya satu baris,
  jangan karang stat. Saran beat: panel 5 board muncul redup/kosong,
  teks fade-in di panel 6 (preview contoh menggabungkan keduanya).
  Panel 5–6 tanpa bust dan tanpa sosok lain di scene.
- Setiap chapter dapat di-skip (tombol Lewati) + ringkasan skip satu
  baris dari dokumen dialog.
- Urutan tampil: panel pre → gameplay stage → panel post; sabotase
  sesudah Stage 15 (usulan Masanis, penempatan stage PROPOSED TL-10);
  ending pre → gameplay bertahan → mid → reveal.
- Jangan tampilkan bust clone dengan label "Clone" sebelum reveal —
  label tetap "Raja Iblis" (seed hanya visual inti retak + ucapan
  berulang); materi publik tidak boleh men-spoiler clone.

## 5. Preview & hasil inspeksi

`previews/preview-cutscene-bos5-petani.png`,
`preview-cutscene-bos10-penjaga-peta.png`,
`preview-cutscene-bos15-heri.png` (Heri kiri),
`preview-cutscene-sabotase-kapten.png`,
`preview-cutscene-sabotase-anak-desa.png` (anak kuncir dua pita oranye
konsisten), `preview-cutscene-ending-clone.png`,
`preview-cutscene-ending-putri-reveal.png`. Tambahan 2026-12-26:
`preview-cutscene-ch1-gang-siang.png`, `preview-cutscene-hutan-bangun.png`,
`preview-cutscene-ending-tiba-tanpa-gunung.png`,
`preview-cutscene-epilog-istana.png`, `preview-cutscene-epilog-jalan-kota.png`
(teks asli locale `intro.ch1.line1`, `intro.isekai1.line1`,
`cutscene.ending.pre1`, `epilog2`, `epilog4`; epilog2/4 = 6 baris di 31px,
muat y=1132 ≤ 1138). Tambahan prop/UI 2026-12-26:
`preview-cutscene-bos15-prop-kantong.png` (`boss15.post2`, 4 baris 33px),
`preview-cutscene-sabotase-prop-surat.png` (`sabotase.pre9`, 6 baris 31px,
muat y=1132 ≤ 1138), `preview-cutscene-bangun-papan-status.png`
(Ch7 panel 5, narasi `isekai1.line2` lebar penuh tanpa bust + papan
status berisi teks locale). Ketiganya diinspeksi full-size: cap gudang
dan dua cap surat terbaca di inset 300px, tidak ada huruf/angka terbaca
pada prop, teks papan tidak menabrak medali/divider, teks dialog tidak
tembus panel.

Inspeksi full-size dilakukan: teks tidak tembus panel, padding aman di
semua sisi, label nama dan judul tidak terpotong (dua cacat awal —
label nama panjang dan judul chapter panjang tembus tepi — sudah
diperbaiki dengan font auto-fit di script preview dan wajib diterapkan
juga di integrasi Godot).

Tindak lanjut cross-review Wowo (2026-12-26, Bahlul): edit lokal
`bust-clone-raja-iblis-retak` (inti diperbesar, glow dikurangi, retak
gelap tebal) dan `bust-kapten-pasukan-penyabot` (plume dihapus) lewat
`tools/edit_bust_crossreview_wowo.py` (idempoten dari backup
`_raw/pre-crossreview-*`). Preview terkait diregenerasi:
`preview-cutscene-ending-clone.png` dan
`preview-cutscene-sabotase-kapten.png` (teks muat, batas bawah teks
y=1058/1101 ≤ 1138). Inspeksi: full-size 640px, render bust 158px dan
79px, dan panel preview — retak inti terbaca sebagai zigzag gelap
menembus cakram oranye di 158px **dan** 79px; kapten tanpa plume bersih,
selempang ungu + emblem matahari terbaca di kedua ukuran. Keterbatasan
jujur: retak digambar tegas bergaya grafis segel (bukan retakan
painterly halus) demi keterbacaan ukuran dialog — itu trade-off yang
diminta review; putusan lolos final tetap cek ulang Wowo/Fufufafa.

Tindak lanjut QC Fufufafa (2026-12-26, Bahlul): preview
`preview-cutscene-ending-clone.png` (Panel 2/5, `cutscene.ending.pre2`)
sebelumnya masih memakai `bg-ending-halaman-kastil-gunung` sehingga
gunung miring + cincin portal bocor sebelum waktunya. Entri panel di
`tools/make_preview_cutscene_v13.py` diganti ke
`bg-ending-halaman-kastil-tanpa-gunung` (gunung hanya mulai panel
portal/reveal, mis. `preview-cutscene-ending-putri-reveal.png`) dan
preview diregenerasi (sha256 `0c63dc3f…`, 720×1280, teks 4 baris 33px,
batas bawah y=1058 ≤ 1138). Verifikasi piksel: area scene identik BG
tanpa gunung (bukan BG gunung), dan bust 158px di kotak dialog identik
resize `bust-clone-raja-iblis-retak.png` hasil edit inti retak terbaru
(sha256 `fa6a9f4f…`, beda dari backup pre-crossreview `576d3795…`).
Inspeksi visual full-size + crop bust 158px dari preview: kastil utuh
tanpa gunung miring/portal/asap segel, label tetap "Raja Iblis", retak
gelap menembus cakram inti oranye terbaca di 158px. Menunggu cek ulang
Fufufafa untuk menutup temuan kategori 6 terkait preview ini.

Cacat/keterbatasan jujur tersisa:

1. ~~BG ending dipakai sebelum & sesudah gunung turun~~ ditutup varian
   tanpa gunung (lihat §3). Sisa: panji ungu varian tanpa gunung memuat
   coretan rune samar tak terbaca; plat motor + label paket Ch1 kosong.
2. BG bos10/bos15 tidak menampilkan golem/gerobak besi sesuai staging
   dialog (lihat konflik lineup §2).
3. Bust Putri berambut pirang mata biru (dari portrait heroine existing)
   berbeda dari keluarga bumi/isekai berambut gelap — masuk akal sebagai
   istana, tetapi wajib dicek Wowo terhadap desain raja/istri muda agar
   tidak terasa tempelan §1.8.
4. ~~Plume ungu kapten terbaca agak seperti bulu di bahu pada ukuran bust
   kecil~~ **DITUTUP 2026-12-26**: plume dihapus (edit lokal Bahlul,
   `tools/edit_bust_crossreview_wowo.py`; asli di
   `assets/cutscene_v13/_raw/pre-crossreview-*`), area diisi latar damask
   cermin; emblem matahari emas dan selempang ungu tetap terbaca di
   158px/79px dan preview `preview-cutscene-sabotase-kapten.png`.
5. Ukuran file PNG besar untuk APK (lihat §2).
6. BG epilog sudah dibuat; bust bumi intro + bust Perwira Kerajaan epilog
   masih menunggu Wowo (§1, §3). Prop kantong cap gudang
   (`prop-kantong-pembayaran-cap-gudang.png`), surat dua cap
   (`prop-surat-perintah-dua-cap.png`), dan UI papan status
   (`ui-papan-status.png`) **sudah ada** di `assets/cutscene_v13/` dan
   tampil di preview (§2 prop/UI) — bukan celah terbuka (penegasan status
   atas catatan dokumen cross-review Wowo).
   Sisa jujur prop: baris bentuk nomor abstrak di atas surat terbaca
   sebagai glif asing (bukan angka) — disengaja agar "nomor melompat"
   terasa dari bentuk, detailnya tetap dari dialog; papan status versi
   aset adalah frame programatik (bukan painterly generate) agar teks
   locale dan transparansi bersih — cek Wowo/Fufufafa apakah cukup
   menyatu §1.8 di samping BG painterly.
