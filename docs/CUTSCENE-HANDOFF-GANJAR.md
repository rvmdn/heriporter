# Handoff Integrasi Cutscene — untuk Ganjar (satu halaman)

Penulis: Masanis, 2026-12-26. Ringkasan dari `CUTSCENE-DIALOG-CHAPTER.md` (103 panel),
`CUTSCENE-INTEGRASI.md` (mapping panel→aset), `CUTSCENE-ASET.md` (Bahlul),
`CUTSCENE-CROSSREVIEW.md` (checklist QC), `KARAKTER-HIDUP.md` (Wowo).
Status keseluruhan: **Implemented but Not Verified** — naskah+aset ada, integrasi kode
belum (`scripts/main.gd` belum merujuk kunci `cutscene.*`), cross-review independen
Fufufafa/Bahlul/Wowo belum terisi. **Peringatan basi:** tabel ⏳ di INTEGRASI adalah
snapshot 23:41 WIB; verifikasi disk sesudahnya menunjukkan BG Ch1/hutan/epilog, prop
kantong+surat, UI papan status, dan 10 bust bumi **sudah ada** (lihat §3) — jangan
menunggu aset itu, tapi cek ulang folder sebelum memasang (tim masih bekerja).

## 1. Urutan chapter/panel (103 panel; pola: pre → gameplay → post, tiap chapter bisa di-skip + ringkasan skip bebas spoiler `summary_skip`)

| Urutan | Panel | Kunci | Catatan urutan |
|---|---|---|---|
| Intro Ch1 Kurir → Ch2 Warung → Ch3 Rumah → Ch4 Kulkas (+2 opsi pilihan unggahan) → Ch5 Pedagang → Ch6 Titik Merah → Ch7 Pengiriman Terakhir (hening → layar hitam → bangun isekai + papan status) | 4+5+5+6+4+5+6 | `intro.ch1–ch7.*`, `intro.isekai1.line1–2`, `intro.ch7.status_board` | Ch1/Ch5: pembuka → gameplay → penutup |
| Isekai Ch1 Gerbang Desa | 9 (`line3–5` hutan, `gate1–6` gerbang) | `intro.isekai1.*` | `line5` masuk gameplay Stage 4, lalu cutscene gerbang |
| Bos Stage 5 / 10 / 15 | 7 / 7 / 8 (pre 4 + post 3/3/4) | `cutscene.boss5/10/15.pre*/post*` | NPC petani/penjaga peta/pandai besi; bos tidak bicara |
| Sabotase cegatan + resolusi | 9 + 9 | `cutscene.sabotase.pre*/post*` | Penempatan sesudah Stage 15 = usulan, TL-10 PROPOSED |
| Ending Stage 20: tiba → (gameplay bertahan) → portal pasukan+gunung → reveal clone → epilog | 5 + 4 + 6 + 4 | `cutscene.ending.pre*/mid*/reveal*/epilog*` | Reveal hanya sesudah portal gunung; epilog PROPOSED (§5) |

## 2. Sumber dialog/locale

- Teks tampil = `data/locales/id.json` + `en.json` saja; tabel di dokumen dialog sudah
  diselaraskan, bila selisih **locale yang berlaku**. Intro/gerbang memakai `intro.*`
  existing (jangan duplikasi jadi `cutscene.*`); bos/sabotase/ending = 87 kunci baru
  `cutscene.*` per locale (termasuk `*.title`, `*.summary` ringkasan penuh,
  `*.summary_skip` ringkasan bebas spoiler, `cutscene.speaker.*` label nama).
  Judul "Kang Paket" tidak diterjemahkan.
- **Anti-spoiler ringkasan (QC Fufufafa, wajib di kode)**: `cutscene.*.summary`
  berisi hasil/twist (ending: clone; sabotase: penyabot+sandera+teleport) — tampil
  **hanya sesudah chapter selesai** (rekap/jurnal chapter tamat). Tombol Lewati,
  pemilih stage, dan semua permukaan pra-selesai wajib memakai
  `cutscene.*.summary_skip` (boss5/boss10/boss15/sabotase/ending, ID+EN, hanya
  premis awal). Bila status selesai belum diketahui, default `summary_skip`.
  Jangan pakai `summary` sebagai ringkasan skip. Detail + teks: dialog chapter §D.
- Terverifikasi Masanis 2026-12-26: `python3 tools/validate_locales.py` → VALID,
  780=780 kunci (termasuk 5 `summary_skip`/locale), 220 `*_key` resolve. Pemendekan 6 baris ID>140 + 4 baris EN terpanjang
  sudah diterapkan; tidak ada baris dialog EN >140 lagi (sisa >140 hanya
  `cutscene.sabotase.summary` 170, teks ringkasan, bukan kotak dialog).
- Frasa LOCKED jangan diubah: `ending.mid1` "aku antar kalian semua!"; label bust clone
  tetap "Raja Iblis" sebelum reveal (jangan label "Clone", jangan spoiler di materi publik).
- Header preview Bahlul menampilkan label lokasi, bukan kunci `*.title` — konfirmasi
  apakah judul chapter tampil di tempat lain atau `*.title` hanya metadata.

## 3. Aset BG/bust/prop per folder (terverifikasi di disk, bukan salinan tabel lama)

- `assets/intro_v12/` (14 PNG, semua `.import` ada): BG `ch2`–`ch8` 720×1280 (tidak ada
  `ch1_*` di sini); bust `bust-anak-desa`/`bust-wanita-desa`/`bust-kakak-bumi`;
  portrait `portrait-heri-bumi`/`-isekai`/`portrait-penjaga-gerbang`/`-wanita-desa-anak`
  720×900. Reuse, jangan duplikasi (wanita/anak desa juga untuk sabotase; `ch8` untuk
  resolusi post6–9).
- `assets/cutscene_v13/` (26 PNG): 10 BG 720×1280 — `bg-bos5-ladang-lembah-embun`,
  `bg-bos10-gerbang-akar-rawa`, `bg-bos15-pos-tol-celah`, `bg-sabotase-pos-cegatan`,
  `bg-ending-halaman-kastil-gunung`, `bg-ending-halaman-kastil-tanpa-gunung` (wajib untuk
  `ending.pre*` agar gunung tidak bocor sebelum portal; BG gunung mulai `mid*`),
  `bg-ch1-gang-perumahan-siang`, `bg-hutan-bangun-isekai-pagi` (Ch7 panel 4–6 + Isekai
  Ch1 panel 1–3), `bg-epilog-halaman-istana-pagi`, `bg-epilog-jalan-keluar-kota`;
  13 bust 640×640 — heri-isekai, petani, penjaga-peta, pandai-besi,
  kapten-pasukan-penyabot, prajurit-kerajaan, putri, clone-raja-iblis-retak, king-slime,
  goblin-king-grubnak, bandit-lord-rovan, golem-fallback, penyihir-liar-fallback;
  prop `prop-kantong-pembayaran-cap-gudang` (`boss15.post2`),
  `prop-surat-perintah-dua-cap` (`sabotase.pre9`, dua cap besar tanpa teks terbaca),
  `ui-papan-status` (Ch7 panel 5–6). Raw di `_raw/`.
- `assets/karakter_hidup/` (112 PNG): bust bumi+epilog 620×620 — pelanggan,
  pengunjung-warung-1/2, ibu-warung, keponakan, kakak-ipar, pedagang-mencurigakan,
  anak-tetangga, ibu-anak, perwira-kerajaan-epilog (BUKAN `bust-perwira-penyabot`,
  faksi berbeda); bust party latar ending `bust-party-{healer-laras,scout-taji,heavy-bram}`;
  bust bos versi Wowo `bust-bos10-grubnak`/`bust-bos15-rovan`/`bust-bos20-clone-raja-iblis`
  + `bust-prajurit-loyal`/`bust-perwira-penyabot`; chibi + idle (§4). Portrait konsep di
  `concepts/karakter-baru/` bukan untuk APK.
- `assets/ending_v11/`: `mountain_reveal.png` (`ending.mid4`), `seal_smoke.png`
  (`ending.reveal1`, beat segel kosong sebelum deduksi putri), `portal.png` (kandidat
  `sabotase.post4`) — cek kesesuaian gaya §1.8 sebelum pakai.
- Beban integrasi: (a) `.import` belum ada untuk 13 PNG baru (3 prop/UI cutscene_v13 +
  10 bust bumi) — buka editor Godot, jangan commit setengah; (b) duplikasi bust bos
  Grubnak/Rovan/clone di cutscene_v13 (640) vs karakter_hidup (620) — pilih satu sumber
  per karakter; (c) ukuran PNG besar (intro_v12 ±34 MB, cutscene_v13 ±40 MB,
  karakter_hidup ±86 MB di disk) — pertimbangkan WebP/JPG saat import;
  (d) metadata karakter baru masih draft `docs/karakter-baru-metadata-draft.json`,
  belum masuk `data/characters.json` dan kunci `char.*.name` belum ada di locale.

## 4. Layout bust+label+auto-fit font & idle karakter

Kanvas desain 720×1280 (acuan `previews/preview-cutscene-*.png`, 15 file +
`tools/make_preview_cutscene_v13.py`): BG full-screen, scene terbuka sampai y≈856;
bar judul pill (18,22)–(512,76) + tombol "× Menu" (528,22)–(702,76), font judul
menyusut otomatis agar tidak menabrak Menu. Kotak dialog (24,856)–(696,1216) radius 26,
isi RGBA(14,12,42,222), outline emas 3px. Bust 158×158 di sudut dalam kotak (padding 26,
radius 14, outline emas 3px): Heri/pihaknya **kiri**, lawan **kanan**, narasi tengah
tanpa bust teks rata tengah lebar penuh, layar hitam Ch7 hitam penuh, TV Ch2 tanpa bust.
Label nama kuning bold di bawah bust, rata tengah terhadap bust, **auto-fit 27→18px**
(nama panjang "Kapten Pasukan"/"Penjaga Peta" tidak boleh tembus tepi). Teks putih di
sisi berlawanan bust, lebar aman 438px, padding atas 30, font dasar 33px/line-height 44,
**auto-fit 33→31→29→27** untuk baris >~140 karakter (terbukti: `ending.reveal2` 150
karakter ID = 6 baris muat di 31px, tembus di 33px); batas bawah teks y=1138, di
bawahnya "Panel x/y" kiri + Lewati/Lanjut kanan. Dua cacat awal preview (label nama &
judul panjang tembus) sudah diperbaiki via auto-fit di script preview — wajib diterapkan
juga di Godot, bukan hanya preview.

Idle (KARAKTER-HIDUP §3–4, murni visual — tidak mengubah hitbox/timing/EXP):
bust dialog napas scale 1,0↔1,012 sin periode 3,2 dtk anchor bawah-tengah, geser y ±3px;
kedip overlay kelopak 0,12 dtk tiap 2,8–4,5 dtk acak atau terima tanpa kedip bila posisi
mata belum ditandai; bicara bob 2px @8Hz hanya saat teks berjalan; bust non-aktif redup
0,75 + scale 0,98 tanpa animasi. Chibi/menu: frame `*_idle0..3` (+`_idle_strip`) untuk
8 karakter baru + 9 musuh (`idle-musuh-*`), putar 0→1→2→3→2→1 @0,45 dtk fase acak per
karakter, bob kode maks ±2px, jangan tumpuk squash kode di atas frame; idle Heri menu
sudah ada (6 frame, jangan buat ulang). Gameplay: idle hanya saat diam/menunggu
(arena bos, sebelum telegraph, latar pasukan), prioritas telegraph > serangan > idle;
bos idle @0,5 dtk di fase jeda, berhenti saat pola serangan aktif. Clone: denyut inti
segel modulate oranye sin 1,6 dtk + asap. Tinggi chibi sudah skala chart (Heri 600px) —
pakai rasio terhadap `CONTENT_H`, jangan samakan tinggi semua karakter.

## 5. Keputusan blocker yang belum diputuskan (jangan putuskan sepihak di kode)

1. **Identitas bos Stage 5/10/15**: build = Slime Besar/Golem/Penyihir Liar vs codex =
   King Slime/Grubnak/Rovan (TIMELINE §6.2.1). Dialog netral, bust yang dipasang tidak
   netral — aset dua versi sudah ada (fallback vs codex); jangan pasang versi codex
   sebelum koordinator/pengguna memutuskan. Terkait: BG bos10/bos15 mengikuti region
   codex (gerbang akar rawa/pos tol) vs staging dialog (hutan kabut/hutan tambang+
   gerobak besi) — konfirmasi Bahlul, varian persis dialog = 2 BG tambahan.
2. **Portal sabotase `cutscene.sabotase.post4`**: portal membawa 2 orang ke anchor
   gerbang desa ≠ blink pendek Lv.5, ≠ evolusi Teleporter animasi (anchor+pingsan).
   Opsi (a) foreshadow Dimensional Teleport + biaya terlihat (Heri limbung `post7`,
   rekomendasi penulis), (b) Heri blink sendiri ambil bukti, (c) sandera kabur sendiri.
   Keputusan koordinator/pengguna; bila (a), aturan "portal orang hanya ke anchor yang
   pernah diantar + biaya fisik" ditulis eksplisit di codex/timeline.
3. **Epilog TL-06 PROPOSED** (`ending.epilog1–4`, menolak kontrak eksklusif, gelar
   Pahlawan Logistik Kerajaan): BG+bust epilog sudah dibuat, tetapi lolos review ≠
   LOCKED — jangan tampilkan sebagai canon final tanpa persetujuan pengguna.
4. **Duplikasi `cutscene.ending.pre2` ≡ `stage.20.intro`** (teks identik ID+EN,
   pengulangan di dalam baris = seed clone yang disengaja): tampilkan salah satu saja —
   bila cutscene ending dimainkan, lewati banner `stage.20.intro`; jangan hapus salah
   satu kunci tanpa cek pemakai lain.
5. Kecil tapi mengganjal: prajurit resolusi `sabotase.post1` pakai
   `cutscene_v13/bust-prajurit-kerajaan` atau `karakter_hidup/bust-prajurit-loyal`;
   UI/tutorial arena Stage 10 harus menampilkan pinjaman teleport golem
   (`teleport_loan_active`) agar lelucon pos tol `boss10.pre4` tidak menggantung;
   retak inti segel bust clone belum terbaca pada ukuran tampil preview (temuan
   cross-review) — penopang deduksi reveal, perlu putusan Wowo/Fufufafa.

## 6. Langkah verifikasi smoke/QC (sesudah integrasi, sebelum klaim selesai)

1. `python3 tools/validate_locales.py` → harus tetap VALID 780=780 (atau jumlah baru
   yang disengaja, ID=EN).
2. Import Godot bersih untuk 13 PNG tanpa `.import` (§3), lalu smoke:
   `godot --headless --path . --script tests/smoke_test.gd` (keluar kode 1 bila gagal;
   catat jumlah PASS/FAIL nyata, jangan salin angka versi lama). Tambah cek smoke
   cutscene: tiap kunci panel resolve, tiap path BG/bust/prop ada, urutan pre→gameplay→
   post, skip berfungsi dan menampilkan `summary_skip` (bukan `summary`) sebelum
   chapter selesai, pemilih stage idem, `summary` penuh hanya di rekap chapter
   tamat, `ending.pre2` tidak tampil ganda dengan banner Stage 20.
3. Screenshot panel portrait ukuran nyata per chapter (ID **dan** EN — preview EN belum
   ada): cek padding semua sisi, label/judul auto-fit, baris terpanjang tiap chapter,
   prioritas EN `ending.reveal2`, `ending.epilog2`, `sabotase.pre7`, `sabotase.post4`
   (sudah dipendekkan, tetap wajib cek visual) + watchlist di CROSSREVIEW lampiran.
4. Cross-review independen Fufufafa/Bahlul/Wowo mengisi `CUTSCENE-CROSSREVIEW.md`:
   gate lolos = rata-rata tertimbang ≥85, tidak ada kategori <75, tidak ada Blocked,
   pada cakupan sama; spoiler bocor/LOCKED berubah/overflow = gagal kategori terkait.
   Panel yang asetnya belum terpasang dinilai Blocked, bukan skor tebakan. Maksimal dua
   siklus perbaikan, sisa naik ke koordinator/pengguna.
5. Uji HP fisik tetap Implemented but Not Verified sampai benar-benar dijalankan di
   perangkat; jangan klaim lolos dari render desktop/smoke saja.
