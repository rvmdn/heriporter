# Karakter Hidup + Karakter Baru — Wowo (2026-12-26)

Status: **Implemented but Not Verified** (aset + spesifikasi selesai dan
diinspeksi visual full-size oleh Wowo; belum terintegrasi ke build.
Review Bahlul sudah masuk dan tindak lanjutnya dikerjakan Wowo
2026-12-26 — lihat §7; menunggu cek ulang Bahlul/Fufufafa QC +
integrasi Ganjar). Semua nama baru **PROPOSED**, tidak mengunci canon.
`scripts/main.gd` tidak disentuh. Folder tim lain
(`assets/sprites_chibi_karakter/`, `assets/sprites_chibi_monster/`)
tidak disentuh (hanya dibaca sebagai sumber frame idle musuh).

## 1. Audit yang sudah ada (tidak diduplikasi)

| Hal | Status audit |
|---|---|
| Idle Heri menu (isekai + real) | Sudah hidup: 6 frame (`sprites_v8_canon/heri_idle_*_0..5`), frame 2 kedip, frame 3 betulkan kacamata, kibar jubah; kode memutar sekuens `0-1-0-2-0-4-5-0-1-0-3-0` @0,42 dtk + bob napas sin + squash 1,2%. **Tidak dibuat ulang.** |
| Musuh gameplay | 2 frame per musuh (`sprites_v8/*_0/_1`) + rig part/telegraph di kode. Yang kurang: idle tenang sebelum telegraph untuk konteks arena/dialog — dibuatkan frame idle 4 dari chibi monster yang ada (lihat §3). |
| Portrait | Sudah ada: Heri (bumi/isekai), heroine putri, raja, ratu, istri muda raja (selir), keluarga bumi, trio desa, penjaga gerbang, pemimpin bumi, monster (slime, slime-besar bermahkota, goblin, serigala, bandit, penyihir liar, kesatria hitam, golem, Raja Iblis asli). |
| Bos 5 King Slime | Portrait+chibi `slime-besar` bermahkota sudah ada → dianggap desain King Slime yang ada, **tidak dibuat ulang**; hanya ditambah frame idle. Catatan: inti ungu-oranye besar di perutnya mirip inti segel clone — reviewer menilai apakah perlu dibedakan. |
| Bust dialog | Sudah ada `intro_v12/bust-{wanita-desa,anak-desa,kakak-bumi}` + `heri_bust_real`. Bust karakter baru dibuatkan (§2). |
| Yang benar-benar belum ada | Party S selain putri (healer, scout/pengintai, heavy/kesatria — codex §1.7), pasukan kerajaan (loyal vs penyabot §1.6–1.7), Grubnak bos 10, Rovan bos 15, clone Raja Iblis bos 20 (berbeda dari Raja Iblis asli: inti segel retak, §4.4). Pemimpin party S di siluet: tidak dibuat (tugas hanya healer/scout/heavy; putri sudah ada). |

## 2. Karakter baru (portrait normal + chibi transparan terpisah)

Portrait: `concepts/karakter-baru/portrait-*.png` (proporsi dewasa
normal, latar damask teal + bingkai emas sudut, bahasa style sheet
keluarga §1.8). Chibi: `assets/karakter_hidup/chibi-*.png`
(transparan, tanpa bingkai portrait, proporsi chibi Heri, tinggi
dinormalisasi chart skala dengan Heri=600px). Bust dialog 620×620:
`assets/karakter_hidup/bust-*.png`.

| Karakter (PROPOSED) | Peran | Penanda identitas (sama portrait↔chibi) | Skala |
|---|---|---|---|
| Laras | Healer party S | Sanggul kepang cokelat, jubah krem-teal, lentera kuningan menyala, botol ramuan, bros matahari teal-emas party | 1,0 |
| Taji | Scout/pengintai party S | Rambut teal acak + jepit bulu oranye, jubah tudung teal, busur pendek + tabung peta, bros party | 0,95 |
| Bram | Heavy/kesatria party S | Jenggot + bekas luka pipi, plate baja-teal, selempang ungu, perisai menara emblem matahari emas, palu perang | 1,15 |
| (tanpa nama) Prajurit loyal | Pasukan kerajaan faksi loyal | Helm kettle baja, seragam teal lambang matahari emas di dada, tombak, jubah krem | 1,0 |
| (tanpa nama) Perwira penyabot | Faksi Ratu Pertama, logistik | Rambut sisir uban, jas teal gelap lapis ungu, pin mawar ungu (tanpa lambang matahari), buku ledger + stempel segel + kunci | 0,98 |
| Grubnak | Bos besar stage 10 (codex §4.2) | Goblin gemuk hijau, mahkota akar-tulang, jubah tambal ungu-oranye, rantai emas, paha ayam sebagai tongkat | 1,3 |
| Rovan | Bos kecil stage 15 (codex §4.3) | Kumis tipis, jas petugas tol teal pudar + harness bandit, lonceng tol + pad resi, stempel kuningan | 1,05 |
| Clone Raja Iblis | Bos besar stage 20 (codex §4.4, LOCKED identitas clone) | Sama Raja Iblis asli TAPI inti segel dada retak bocor asap ungu, tanduk retak, retak rambut bercahaya di kulit/zirah | 2,2 |

Bukti cek berdampingan: `concepts/karakter-baru/cek-portrait-berdampingan-heri.png`
(portrait vs Heri isekai) dan `cek-chibi-berdampingan-heri.png`
(chibi vs Heri pada skala chart). Raw generate di
`concepts/karakter-baru/_raw/`.

Cacat jujur untuk reviewer (sebagian besar ditutup §7):
- ~~Portrait Grubnak & Rovan latarnya suasana rawa/celah~~ → damask
  teal §7. ~~Chibi clone rambut jabrik/tanduk ungu, chibi Rovan mata
  menyipit, kepala chibi Bram kurang besar, chibi perwira miniatur
  dewasa~~ → gambar ulang §7.
- Frame idle §3 adalah transform prosedural (napas/sway/squash),
  bukan gambar ulang per frame: tidak ada kedip mata baru selain
  yang sudah ada di Heri. Kedip untuk bust/chibi lain = spesifikasi
  kode §4, belum aset.

## 3. Frame idle tambahan (`assets/karakter_hidup/`)

Untuk tiap chibi baru + 9 chibi monster yang sudah ada
(slime, goblin, serigala, bandit, penyihir-liar, kesatria-hitam,
golem, slime-besar/King Slime, raja-iblis):
`<nama>_idle0..3.png` + `<nama>_idle_strip.png`
(musuh: `idle-musuh-<nama>_0..3.png` + strip).
Frame: 0 netral, 1 tarik napas (scaleY 1,018, bob −5px, sway +0,6°),
2 hembus/squash (scaleY 0,992, sway −0,6°), 3 napas tengah.
Anchor bawah (kaki diam), kanvas = sprite +40px.
Bukti gerak antarframe + diff ×4: `strip-bukti-gerak-idle.png`.

## 4. Spesifikasi idle per konteks (untuk Ganjar, tanpa ubah gameplay/balance)

- **Menu**: Heri pakai yang sudah ada (sekuens 0,42 dtk/frame).
  Karakter pendamping menu (party/prajurit bila ditampilkan): putar
  idle0→1→2→3→2→1 @0,45 dtk, fase acak per karakter (offset
  0–1,8 dtk) agar tidak sinkron seperti robot. Amplitudo bob kode
  tambahan maks ±2px; jangan tumpuk squash kode di atas frame
  (frame sudah mengandung napas) — pilih salah satu.
- **Dialog bust**: bust 620×620, napas scale 1,0↔1,012 sin periode
  3,2 dtk anchor bawah-tengah, geser y ±3px; kedip: overlay kelopak
  (rect elips warna kulit alpha 0,9 di posisi mata, 0,12 dtk) tiap
  2,8–4,5 dtk acak — atau terima tanpa kedip bila posisi mata per
  bust belum ditandai. Bicara: bob kecil 2px @8Hz hanya saat teks
  berjalan, berhenti saat teks selesai. Bust non-aktif: redup 0,75
  + scale 0,98 (sudah pola umum, jangan animasikan).
- **Gameplay musuh**: idle frame hanya saat musuh diam/menunggu
  (arena bos, sebelum telegraph pertama, latar pasukan). Saat
  bergerak/telegraph/serangan tetap pakai frame `_0/_1` + rig yang
  ada; telegraph tidak boleh tertutup animasi idle (prioritas:
  telegraph > serangan > idle). Bos 5/10/15/20: idle 4 frame @0,5 dtk
  di fase negosiasi/jeda, berhenti total saat pola serangan aktif.
- **Clone khusus**: denyut inti segel = modulate/alpha overlay
  oranye sin 1,6 dtk + asap; retak tidak dianimasikan per frame.
- Semua idle murni visual: tidak mengubah hitbox, timing spawn,
  EXP, atau pola.

## 5. Mapping integrasi untuk Ganjar

| Aset | Tujuan |
|---|---|
| `chibi-bos10-grubnak_idle*`, `chibi-bos15-rovan_idle*`, `idle-musuh-slime-besar_*` | Arena bos 5/10/15 (sistem midboss) |
| `chibi-bos20-clone-raja-iblis*` + portrait clone | Bos 20 / reveal clone; jangan ganti sprite boss part yang ada tanpa cek rig inti (`BOSS_CORE_OFF`) |
| `chibi-party-*`, `chibi-prajurit-loyal`, `chibi-perwira-penyabot` | Rendezvous party, cutscene portal pasukan (loyal), event sabotase (penyabot) |
| `bust-*` | Dialog rendezvous/event; daftarkan sejajar pola `bust-wanita-desa` |
| `portrait-*` | Codex/kartu; bukan sprite gameplay |
| `idle-musuh-*` | Idle arena/latar; bukan pengganti frame gerak `_0/_1` |

Tinggi chibi sudah skala chart (Heri 600px): pakai rasio itu terhadap
`CONTENT_H` Heri, jangan samakan tinggi semua karakter.

## 6. Bust bumi intro + perwira epilog (redistribusi audit Masanis, 2026-12-26)

Status: **Implemented but Not Verified** (10 bust 620×620 di
`assets/karakter_hidup/`, diinspeksi full-size + sheet berdampingan
oleh Wowo; belum terintegrasi, menunggu cross-review Bahlul/Fufufafa
+ integrasi Ganjar). `scripts/main.gd` tidak disentuh. Satu bahasa
style §1.8: painterly anime, latar damask teal, bingkai emas sudut,
rim light hangat — acuan `intro_v12/bust-{kakak-bumi,wanita-desa}`.
Bukti: `concepts/karakter-baru/cek-bust-bumi-intro-berdampingan.png`
(3 acuan kakak/wanita desa/anak desa + 10 bust baru berlabel).
Raw generate 2 sheet 2×2 di `assets/karakter_hidup/_raw_bumi_intro/`.

| File | Pembicara (dialog) | Penanda / staging |
|---|---|---|
| `bust-pelanggan.png` | Pelanggan Ch1 (`intro.ch1.line2`, "Pak") | Pria paruh baya uban samping, kaus krem, ragu menatap paket karton besar |
| `bust-pengunjung-warung-1.png` | Pengunjung 1 Ch2 (berbisik) | Pemuda hoodie oranye, tangan menutup mulut berbisik, lirik cemas |
| `bust-pengunjung-warung-2.png` | Pengunjung 2 Ch2 ("Sst") | Pria 50-an topi teal + kemeja kotak, jari hush, tegang — beda orang jelas dari Pengunjung 1 |
| `bust-ibu-warung.png` | Ibu warung Ch2 (teko teh) | Sanggul, blus krem + celemek teal, pegang teko logam, senyum gugup |
| `bust-keponakan.png` | Keponakan Ch3 | **Crop `concepts/portrait-keponakan-bumi.png`** (wajah identik portrait keluarga): perempuan kuncir dua pita oranye, kaus teal, truk mainan — mirip anak desa sesuai §1.9, kostum bumi membedakan |
| `bust-kakak-ipar.png` | Kakak ipar Ch3 (bercanda sofa) | **Crop `concepts/portrait-kakak-ipar-bumi.png`** (wajah identik): polo teal, senyum santai |
| `bust-pedagang-mencurigakan.png` | Pedagang Ch5 | Pria biasa 30-an kemeja pudar + tali selempang + gagang gerobak, mata melirik rumah — bukan karikatur penjahat |
| `bust-anak-tetangga.png` | Anak tetangga Ch6 (laser mainan) | **Laki-laki** rambut pendek acak, kaus oranye, tertawa pegang laser mainan plastik oranye menyala merah. Dialog (`CUTSCENE-DIALOG-CHAPTER.md` Ch6) netral gender ("Nak"); laki-laki dipilih **PROPOSED** agar tidak tertukar anak desa/keponakan perempuan kuncir dua |
| `bust-ibu-anak.png` | Ibu anak Ch6 ("Nak, masuk") | Rambut ekor kuda rendah, daster teal, tangan memanggil, ekspresi lembut-tegas |
| `bust-perwira-kerajaan-epilog.png` | Perwira Kerajaan epilog (`epilog1/3`) | **Bukan perwira penyabot**: seragam perwira teal-emas, **lambang matahari emas besar berpendar di dada**, epaulet emas, menyodorkan gulungan kontrak bersegel; tanpa ungu/pin mawar, wajah lebih muda & bersih dari penyabot (sisir uban + pin mawar ungu) |

Cacat jujur untuk reviewer:
- Ibu warung terbaca lebih muda dari "ibu warung" ideal (seumuran
  kakak); pembeda sanggul+celemek+teko. Ibu anak juga muda —
  keduanya tetap beda orang secara visual.
- ~~Laser anak tetangga berbentuk pistol mainan~~ → mainan chunky
  transparan tanpa berkas merah §7 (putusan Bahlul: terlalu dekat
  staging penembakan Ch7).
- Ornamen sudut hasil slice sheet 2×2: sudut dalam tiap bust
  membawa separuh ornamen tengah sheet; konsisten di semua bust
  generate, tidak terlihat sebagai cacat di ukuran dialog.
- Gender anak tetangga PROPOSED (dialog netral); bila koordinator/
  pengguna mengunci perempuan, bust ini wajib digambar ulang dan
  dibedakan tegas dari anak desa (mis. rambut pendek + kaus oranye
  dipertahankan, tanpa kuncir dua/pita).

## 7. Tindak lanjut cross-review Bahlul (Wowo, 2026-12-26)

Status: **Implemented but Not Verified** (diinspeksi full-size + sheet
cek oleh Wowo; cek ulang Bahlul/Fufufafa + integrasi Ganjar belum).
Script reproduksibel: `tools/fix_bahlul_crossreview_wowo.py`; raw
generate + backup versi lama `pre-*` di
`assets/karakter_hidup/_raw_bahlul_fix/`. Aset Bahlul
(`assets/cutscene_v13/`) dan `scripts/main.gd` tidak disentuh.
Bukti: `concepts/karakter-baru/cek-tindak-lanjut-bahlul.png` (chibi
skala chart + semua bust/portrait hasil), `cek-chibi-berdampingan-heri.png`
dan `cek-bust-bumi-intro-berdampingan.png` diregenerasi dengan aset baru.

| Temuan Bahlul (Gambar ulang) | Perbaikan |
|---|---|
| Chibi Bram kepala kecil, dwarf realistis | Gambar ulang: kepala besar proporsi Heri, jenggot + luka pipi + plate baja-teal + selempang ungu + perisai matahari emas + palu dipertahankan |
| Bust prajurit loyal crop rapat, lambang matahari hilang | Framing bust lebih lebar, lambang matahari emas dada terlihat penuh. Catatan: crop persegi dari portrait mustahil (puncak helm y~55, lambang y~610–750, jarak > lebar portrait 480px), jadi generate ulang satu identitas yang sama, bukan crop |
| Chibi perwira penyabot miniatur dewasa, wajah semi-realistis seringai | Gambar ulang benar-benar chibi kepala besar, wajah anime bersih senyum sopan (bukan karikatur penjahat), pin mawar ungu + ledger + stempel + kunci dipertahankan, tanpa lambang matahari |
| Portrait+bust Grubnak/Rovan latar rawa/celah | Generate ulang panel damask teal + filigree emas (desain/kostum sama: mahkota akar-tulang + paha ayam; jas tol + lonceng + pad resi), bust = crop panel yang sama |
| Mata chibi Rovan menyipit permanen | Chibi Rovan gambar ulang, kedua mata terbuka normal (portrait/bust tetap ekspresi licik menyipit — hanya chibi yang diminta) |
| Chibi clone bukan chibi, tanduk ungu/rambut jabrik beda portrait, retak inti tak terbaca | Chibi gambar ulang proporsi chibi boss: kepala besar, tanduk **krem** melengkung sama portrait, mahkota emas, armor ungu-emas disederhanakan, inti oranye dibelah retak gelap tebal diagonal + cabang + asap ungu. Retak pola sama ditegaskan prosedural di portrait + bust clone (garis gelap tebal menembus inti + ring penekan glow); terbaca di render 158px (bust + chibi), samar tapi ada di 79px |
| Bust bumi pelanggan/pengunjung-warung-2/pedagang wajah pria semi-realistis | Gambar ulang wajah anime satu keluarga sheet (umur terbaca dari rambut/pakaian/ekspresi), penanda dipertahankan: kaus krem + paket karton + ragu; topi teal + kemeja kotak + hush; kemeja pudar + selempang + gagang gerobak + lirik, tetap bukan karikatur penjahat |
| Prop laser anak tetangga dekat staging penembakan Ch7 | Mainan chunky transparan teal-oranye (tangki bulat bening, nozzle bulat besar, bukan bentuk pistol, tanpa pelatuk/laras), dipegang rendah menyamping, **tanpa berkas/titik merah**, ekspresi senyum lembut (bukan tawa manik). Gender laki-laki tetap PROPOSED |
| Padding bbox alpha semua chibi baru 0px | Re-pad semua 8 chibi: bbox alpha tepat **8px** semua sisi (terverifikasi programatis), tinggi **konten** tetap chart Heri=600 (Bram 690, Penyabot 588, Rovan 630, Clone 1320, dst.) — file = konten + 16px; integrasi pakai tinggi konten, bukan tinggi file mentah |

Idle: 4 chibi gambar ulang (Bram/Perwira/Clone/Rovan) diregenerasi
idle0–3 + strip dari sprite baru (spesifikasi §3; kanvas konten+56px
agar bbox frame mana pun ≥8px — clone lama idle1 pad atas 0px).
Idle Laras/Taji/Prajurit/Grubnak tidak diubah (kanvas lama sudah
berpadding ≥8px; hanya file chibi dasarnya yang di-re-pad).

Belum diputuskan di sini (milik koordinator/pengguna, sesuai review
Bahlul): duplikasi desain Wowo vs bust cutscene Bahlul untuk
Grubnak/Rovan/Clone/perwira/prajurit — satu desain per peran wajib
dipilih sebelum integrasi; identitas bos 10/15 menyentuh konflik
build vs codex. Skor gate sesudah perbaikan adalah milik reviewer
cek ulang, bukan klaim Wowo.

## 8. Tindak lanjut cek ulang Bahlul putaran 2 (Wowo, 2026-12-26)

Status: **Implemented but Not Verified** (diinspeksi full-size + render
158px + sheet cek oleh Wowo; cek ulang Bahlul/Fufufafa + integrasi
Ganjar belum). Script reproduksibel:
`tools/fix_bahlul_recheck_wowo.py`; raw edit + backup versi lama
`pre2-*` di `assets/karakter_hidup/_raw_bahlul_recheck/`. Bukti:
`concepts/karakter-baru/cek-tindak-lanjut-bahlul-2.png` (bust clone
620 + 158px, portrait/bust/chibi perwira berdampingan, idle2
Bram/Rovan). `scripts/main.gd` dan aset tim lain tidak disentuh.

| Temuan cek ulang Bahlul | Perbaikan |
|---|---|
| Bust clone inti segel terpotong tepi bawah (crop lama cy628+r128 melewati 620) | Crop ulang persegi dari portrait clone `(148,0)-(1408,1260)` → 620×620: inti utuh (cx345 cy507 r83, tepi bawah inti+ring ~599, margin bawah ~21px), tanduk krem + mahkota utuh, retak gelap diagonal terbaca di render 158px |
| Wajah bust+portrait perwira penyabot masih seringai semi-realistis, beda keluarga chibi barunya | Edit wajah bust (620×620) + portrait (480×1200) dengan acuan chibi penyabot: wajah anime bersih, mata anime terbuka, senyum sopan tertutup, uban pelipis dipertahankan (umur terbaca), pin mawar ungu utuh terlihat di keduanya, tanpa lambang matahari; kostum/ledger/stempel/kunci/gulungan + latar damask teal tidak berubah |
| `bram_idle2` + `rovan_idle2` pad bawah alpha mentah 7px | Isi digeser naik 1px dalam kanvas yang sama → pad bawah **8px** (terverifikasi programatis; seluruh frame idle kini pad ≥8px), baseline kaki sejajar idle0 (pad 8px), ukuran frame seragam tidak berubah; strip idle Bram/Rovan diregenerasi dari frame |

Catatan jujur: tangan portrait perwira masih render painterly
semi-realistis (temuan hanya wajah; sekeluarga sheet portrait lain).
Skor gate sesudah perbaikan milik reviewer cek ulang, bukan klaim Wowo.

## 9. Redraw style-match Laras+Taji (batch 1, 2026-12-27)

Pengguna menolak chibi lama Laras/Taji (kepala raksasa, tidak sekeluarga
MC). Digambar ulang dengan acuan `sprites_v8_canon/heri_front_isekai.png`
(proporsi ~3,2 kepala, kepala ~33% tinggi, kaki panjang ramping) dan
`concepts/portrait-heri-isekai.png` (damask teal bingkai emas). Versi lama
di-backup ke `concepts/karakter-baru/rejected-style-v1/` (chibi+bust+
portrait+idle). Raw sheet di `concepts/karakter-baru/_raw_stylematch/`,
script reproduksibel `tools/redraw_laras_taji_stylematch.py`, bukti
berdampingan `concepts/karakter-baru/cek-stylematch-laras-taji-berdampingan-heri.png`.

Hasil (nama file sama, overwrite): chibi transparan Laras konten 600px
(skala 1,0) + Taji 570px (0,95), pad bbox 8px; portrait 672×1248 damask;
bust 620×620 crop panel portrait yang sama (wajah identik); idle0–3+strip
diregenerasi prosedural pola §3 dari chibi baru. Identitas dipertahankan:
Laras sanggul kepang cokelat/jubah krem-teal/lentera kuningan/botol
ramuan/bros matahari; Taji rambut teal acak+jepit bulu oranye/tudung
teal/busur pendek/tabun peta/bros matahari. Status: Implemented but Not
Verified (inspeksi visual berdampingan Heri oleh Wowo/Aris; menunggu
penilaian pengguna + integrasi). Catatan jujur: mata Laras masih sedikit
lebih besar dari Heri dan shading masih lebih detail dari cel 2 nada
murni, tetapi proporsi kepala/kaki kini sekeluarga MC; portrait Laras ada
glow ungu kecil di sudut kiri bawah panel.

## 9. Redraw style-match batch 3: Perwira penyabot + Rovan (Aris, 2026-12-27)

Pengguna menolak chibi lama (kepala raksasa/painterly, tidak sekeluarga
MC Heri). Gambar ulang dengan acuan wajib
`sprites_v8_canon/heri_front_isekai.png` (~3,2 kepala, kepala ~33%,
badan ramping kaki panjang, garis gelap bersih, cel 2 nada) +
`concepts/portrait-heri-isekai.png` (damask teal bingkai emas);
file lama hanya ref identitas. 4 call `media.image_gen`: sheet chibi
latar turquoise polos (crop + hapus latar Pillow), sheet bust, sheet
portrait, regenerasi sheet portrait (Rovan v1 wajah semi-realis
stubble/menyipit melenceng → v2 wajah anime bersih; bust 620 = crop
persegi panel portrait v2 agar identitas portrait↔bust identik).
Script: `tools/stylematch_batch3_penyabot_rovan.py`; raw di
`assets/karakter_hidup/_raw_stylematch_batch3/`; backup lama di
`concepts/karakter-baru/rejected-style-v1/`; bukti berdampingan Heri
skala chart `concepts/karakter-baru/cek-stylematch-batch3-penyabot-rovan.png`.

Hasil: chibi transparan konten Penyabot 588px (0,98) file 310×604,
Rovan 630px (1,05) file 320×646, pad alpha 8px semua sisi; idle0–3 +
strip diregenerasi pola §3 (kanvas sprite+40, pad bawah ≥8px);
bust 620×620; portrait 480×1200 damask. Identitas utuh: Penyabot
sisir uban, jas teal gelap lapis ungu, pin mawar ungu tanpa lambang
matahari, ledger+stempel+kunci; Rovan kumis tipis, jas tol teal
pudar+harness bandit, lonceng tol+pad resi+stempel kuningan.
Status **Implemented but Not Verified** (inspeksi visual Aris;
menunggu penilaian pengguna/QC). Catatan jujur: mata Rovan masih
lebih besar dari Heri dan shading masih gradasi halus (selevel sprite
Heri sendiri, bukan cel datar murni); portrait proporsi ~5 kepala
(bukan dewasa 6,5) agar sekeluarga chibi/Heri.

## 10. Redraw style-match batch 4: Grubnak + Clone Raja Iblis (Fufufafa QC, 2026-12-27)

Status: **Implemented but Not Verified** (inspeksi berdampingan Heri
skala chart oleh Fufufafa; menunggu penilaian pengguna + integrasi).
Pengguna menolak chibi lama painterly tidak sekeluarga MC; digambar
ulang bahasa render `heri_front_isekai.png` (garis gelap bersih, cel
2 nada, wajah simpel). Script: `tools/redraw_stylematch_batch4.py`;
raw sheet 2 panel/karakter (chibi latar teal polos + portrait damask)
di `concepts/karakter-baru/_raw_stylematch_batch4/`; versi lama di
`concepts/karakter-baru/rejected-style-v1/`; bukti
`concepts/karakter-baru/cek-stylematch-batch4-grubnak-clone.png`.
Hanya 2 dari maks 4 call generate terpakai, tanpa retry.

| Aset | Hasil |
|---|---|
| `chibi-bos10-grubnak.png` | Transparan 612×796, konten 596×780 (skala 1,3), pad alpha 8px. Goblin gemuk hijau, mahkota akar-tulang + tengkorak kecil, jubah tambal ungu-oranye, rantai emas koin, paha ayam tongkat |
| `chibi-bos20-clone-raja-iblis.png` | Transparan 1136×1336, konten 1120×1320 (skala 2,2), pad 8px. Tanduk krem kiri retak, inti segel dada oranye dibelah retak gelap diagonal bocor asap ungu, retak rambut bercahaya pipi/zirah |
| `portrait-bos10/20-*.png` | Damask teal + bingkai emas sudut, 1147×1440 keduanya (sebelumnya Grubnak 480×1200, Clone 1408×1760) |
| `bust-bos10/20-*.png` | 620×620 crop portrait panel yang sama; inti+retak+asap Clone utuh terbaca di render 158px |
| `chibi-bos10/20_*_idle0..3` + strip | Regenerasi §3 dari sprite baru; kanvas konten+56 lebar/+72 tinggi (ruang atas scaleY+bob+sway), pad bbox semua frame ≥15px terverifikasi programatis |

Catatan jujur: kepalan tangan+tulang paha portrait Grubnak terpotong
tepi kiri panel (framing, bukan cacat render); ujung tanduk bust
Clone terpotong bingkai atas demi inti segel utuh di bawah; zirah
Clone masih lebih ramai dari kostum Heri (wajar bos 2,2, tapi tetap
cel chunky, bukan painterly); hijau Grubnak lebih jenuh dari palet
Heri. Kantong latar teal tertutup antar anggota tubuh dihapus
prosedural (komponen warna latar persis), permata teal mahkota utuh.

## 11. Redraw siklus 2 Bram + tweak Penyabot (Udin/Bahlul, 2026-12-27)

QC independen Fufufafa gate gagal 83,9: Bram 78,2 (v2 kepala mengecil,
badan ±4 kepala, kaki panjang, wajah dewasa realistis) wajib gambar
ulang; Penyabot 84,2 borderline + portrait/bust tier chibi full-body.
Acuan dikoreksi: MC Heri `sprites_v8_canon/heri_front_isekai.png`
sebenarnya chibi ±3 kepala, kepala ±35% tinggi, mata besar, shading
painterly gradasi lembut bertekstur, outline tipis gelap, palet hangat
muted — bukan kaki panjang/cel datar. Bram kembali proporsi chibi
kepala besar kaki pendek seperti Laras/Taji yang lolos; Penyabot kaki
lebih pendek/chibi, wajah kurang villain tajam. 2 dari maks 4 call
`media.image_gen` terpakai (sheet chibi latar teal polos ref
Heri+Laras+file lama identitas; sheet portrait damask ref portrait
Heri+portrait lama), tanpa retry. Script
`tools/redraw_siklus2_bram_penyabot.py`; raw di
`concepts/karakter-baru/_raw_siklus2/`; v2 di-backup ke
`concepts/karakter-baru/rejected-style-v2/` (6 file); bukti
`concepts/karakter-baru/cek-siklus2-bram-penyabot-berdampingan.png`
(chibi Heri+Laras+Bram+Penyabot skala chart + portrait/bust).

Hasil (nama file sama, overwrite): chibi transparan Bram konten
500×690 (skala 1,15) file 516×706, Penyabot konten 306×588 (0,98)
file 322×604, pad bbox alpha 8px semua sisi terverifikasi programatis;
portrait dewasa painterly damask 672×1248 keduanya (Penyabot berubah
dari 480×1200, menyamai Bram/Laras); bust 620×620 crop panel portrait
yang sama; idle0–3+strip diregenerasi pola §3 (kanvas konten+56, pad
frame ≥11px). Identitas utuh: Bram jenggot+bekas luka pipi, plate
baja-teal, selempang ungu, perisai menara matahari emas, palu;
Penyabot sisir uban, jas teal-ungu, pin mawar ungu tanpa lambang
matahari, ledger+stempel+kunci. Status **Implemented but Not
Verified** (inspeksi berdampingan Heri+Laras oleh Udin; menunggu QC
ulang Fufufafa + integrasi). Catatan jujur: kulit Bram/Penyabot
sedikit lebih jenuh-oranye dari Heri/Laras; senyum Penyabot masih
sedikit miring (jauh lebih lembut dari v2, bukan seringai villain);
bekas luka portrait Bram terbaca garis panjang di pipi; stempel
portrait Penyabot terpotong tepi kiri panel (utuh di bust).

## 11. Redraw siklus 2: Grubnak + Clone painterly (Aris, 2026-12-27)

Status: **Implemented but Not Verified** (inspeksi berdampingan Heri
skala chart oleh Aris; menunggu QC ulang Fufufafa + penilaian pengguna).
QC Fufufafa menolak versi batch 4 (§10): Grubnak 76,8 flat cartoon
hijau neon lime outline tebal shading minim, Clone 82,2 flat cel ungu
mulus — tidak sekeluarga MC. Digambar ulang painterly bertekstur acuan
`sprites_v8_canon/heri_front_isekai.png` (gradasi lembut bertekstur
kulit/bahan, outline tipis gelap berwarna, palet hangat muted; bukan
flat vector, bukan realistis), file lama hanya ref identitas. 4/4 call
`media.image_gen`: sheet 2 panel Grubnak, sheet Clone, regenerasi sheet
Clone (jubah kepotong tepi), portrait Clone terpisah (tanduk portrait
kepotong divider). Script `tools/redraw_stylematch_siklus2.py`; raw di
`concepts/karakter-baru/_raw_stylematch_siklus2/`; versi flat lama di
`concepts/karakter-baru/rejected-style-v2/` (16 file grubnak/clone
termasuk idle); bukti `concepts/karakter-baru/cek-stylematch-siklus2-grubnak-clone.png`
(Heri 600 / Grubnak 780 / Clone 1320 + bust + bust Clone @158px).

| Aset | Hasil |
|---|---|
| `chibi-bos10-grubnak.png` | Transparan 687×796, konten 671×780 (1,3), pad alpha 8px. Goblin gemuk hijau olive muted bertekstur kulit, mahkota akar-tulang + tengkorak, jubah tambal ungu-oranye bertekstur kain + jahitan, rantai emas koin, paha ayam glossy |
| `chibi-bos20-clone-raja-iblis.png` | Transparan 1123×1336, konten 1107×1320 (2,2), pad 8px. Ungu bergradasi tekstur kulit/armor, tanduk krem retak bertekstur, mahkota emas permata teal, inti segel oranye retak diagonal tebal bocor asap ungu |
| `portrait-bos10/20-*.png` | Damask teal painterly + filigree emas, 1147×1440 keduanya; tanduk Clone utuh di dalam frame |
| `bust-bos10/20-*.png` | 620×620 crop portrait yang sama; inti+retak+asap Clone utuh, terbaca di render 158px |
| `chibi-bos10/20_*_idle0..3` + strip | Regenerasi §3 dari sprite baru; pad bbox semua frame ≥15px terverifikasi programatis |

Catatan jujur: kepalan tangan paha ayam portrait/bust Grubnak terpotong
tepi kiri panel (framing, sama seperti §10); ujung tanduk bust Clone
terpotong bingkai atas demi inti utuh; ada serpih teal kecil tertutup
di celah telinga-bahu chibi Clone. Filigree sudut yang bocor ke panel
kiri Grubnak dibuang prosedural (komponen lepas). Skor gate siklus 2
milik QC Fufufafa, bukan klaim Aris.
