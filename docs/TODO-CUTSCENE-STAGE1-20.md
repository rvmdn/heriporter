# TODO Cutscene Stage 1–20 — Teks Dulu, Visual Menyusul

Dibuat 2026-12-28 atas arahan Guren: cutscene Stage 1–20 belum semua ada;
yang belum ada dibuat **teks saja dulu** (dialog overlay yang sudah jalan),
dan pembuatan visualnya dicatat sebagai TODO terpisah supaya story tidak
menunggu aset.

Basis audit: build v0.13.35 (`a538992`), `scripts/main.gd`,
`data/locales/id.json` + `en.json`, `data/stages.json`.

## 0. Status implementasi v0.13.36 (2026-12-28)

**Implemented & Verified (headless + preview render):** cutscene teks
Stage 1–20 pre/post first-clear data-driven
(`stage_dialog_lines(stage_id, phase)`), transisi gelap T1 (segmen
intro `t1_night` antara gerbang dan Stage 4; gate9 lama dibuang)
dan T2–T8 di titiknya, beat Serikat Stage 11 (daftar, diremehkan,
kurir senior mengajarkan baca resi/perintah), Laras Stage 12,
Bram/Taji + surat balasan wanita desa Stage 14, interlude sabotase
Stage 16 (sebab sandera ditampilkan, bukti kantong cap dibawa
terus, aturan+biaya teleport membawa orang eksplisit), Velyn memberi
segel Stage 19, ending menyebut sabotase/bukti + gelar Pahlawan
Logistik dari Velyn. Replay dan Order Harian tidak memicu; Lewati
menampilkan `summary_skip` anti-spoiler. Locale ID+EN berpasangan
(`tools/validate_locales.py` VALID), smoke test mencakup cakupan
pre/post 1–20, replay/daily, migrasi save lama `intro_progress`
(flag `intro_t1_migrated`: save lama done tidak mengulang Stage 4,
save lama lewat gerbang melihat T1 sekali lalu Stage 4).
Preview: `previews/v01336/`.

**Masih TODO / belum dikunci:**

- Visual CG/bust §7 menyusul; pembicara baru tampil teks saja
  (Velyn memakai bust putri existing). Pengecualian v0.13.38:
  interior Serikat Pekerja + portrait Heri/resepsionis VN
  pendaftaran Stage 11 sudah terpasang (aset Guren).
- Menu Serikat/Order Harian belum dikunci sampai beat Stage 11.
- Keputusan OPEN yang dipakai sebagai **PROPOSED** di teks v0.13.36
  (belum dikunci Guren): O2 aturan+biaya teleport membawa orang
  (pegang erat jangan lepas; stamina habis, tidak bisa teleport lagi
  sampai istirahat semalam) dan slot sabotase di post Stage 16;
  O3 daftar Serikat di Stage 11; O4 perkenalan party Laras 12 /
  Bram-Taji 14 / Velyn 19. O1 spine tetap mimic/antar segel
  (keputusan Guren 2026-12-28), bukan Rute Terakhir. O5 nama boss
  mengikuti build existing. O6 tetap label peran.
- Uji HP fisik versi ini menunggu Guren.


**Update v0.13.43 (lore §1.15):** teks cutscene/codex diselaraskan
ke canon terkunci (mana napas pohon menipis, Wowah
kambinghitamkan Raja Iblis, Thorin dwarf Batuvara, Jacko di
Dark Continent, empat jenderal mantan pejabat bermutasi,
Aline). Masih TODO: CG/bust §7, reveal identitas Joyo
pertengahan cerita (perlu scene + keputusan slot stage),
menu Serikat/Order Harian dikunci sampai Stage 11.

Tabel §3 adalah audit v0.13.35 (historis); status kini §0 ini.
Keputusan canon yang belum dikunci Guren ditandai **OPEN** dan tidak boleh
dianggap terkunci hanya karena tertulis di sini.

---

## 1. Prinsip pengerjaan

1. **Teks dulu, visual menyusul.** Cutscene baru memakai
   `show_dialog_overlay()` yang sudah ada (panel kertas + bust bila ada,
   tanpa bust pun tampil). Tidak ada stage yang menunggu CG.
2. **First-clear saja.** Cutscene pre/post hanya saat pertama kali stage
   selesai/dimainkan, pola yang sama dengan boss 5/10/15 sekarang.
   Replay tidak diganggu. Tombol Lewati menampilkan `summary_skip`
   anti-spoiler, bukan ringkasan penuh.
3. **Tutorial keluar dari dialog.** Petunjuk mekanik ("pindah sesudah
   tanda seru", "tunggu aba-aba") pindah ke hint UI; NPC bicara sebagai
   manusia di dunianya, bukan menjelaskan game ke pemain.
4. **Beat unik, bukan pujian.** Outro tidak lagi variasi "tepat waktu /
   utuh / porter terpercaya". Setiap stage minimal satu akibat: alamat
   salah, penerima berubah pikiran, bukti baru, rute baru, hubungan
   berubah, atau benang arc maju.
5. **NPC berulang.** Karakter yang sudah dikenal kembali sebagai benang
   merah (wanita desa + anak, petani Stage 5, pedagang parade,
   pandai besi, kurir senior), bukan NPC sekali pakai tiap stage.
6. **Continuity ledger (§5) wajib dicek** sebelum menulis dialog baru:
   hari/jam, tempat, Heri tahu apa, membawa apa, relasi sudah sejauh apa.
   Dialog tidak boleh mengandaikan kejadian yang belum ditampilkan
   (kasus "katanya kau pengantar" di gerbang).
7. **Lompatan waktu/tempat = transisi gelap (§6)**, bukan dialog yang
   mengandaikan. Screen gelap teks saja, murah, tanpa CG.

## 2. Keputusan OPEN yang memengaruhi isi (perlu Guren)

| # | Keputusan | Menghalangi | Bisa jalan tanpa keputusan |
|---|---|---|---|
| O1 | Spine game: "Rute Terakhir" 3 season (paket tanpa penerima → surat damai → suksesi) dipadatkan, atau tetap mimic/antar segel | Isi final Stage 16–20, epilog | Stage 1–15, transisi gelap T1–T4 |
| O2 | Slot stage sabotase/sandera + aturan teleport membawa orang & biayanya | Wiring `cutscene.sabotase.*` (teks sudah ada, smoke test saat ini memastikan belum dirujuk script) | Penulisan ulang teks sabotase |
| O3 | Titik Heri resmi daftar Serikat Kurir (usulan: Stage 11) | Beat Stage 11, menu Serikat/Order Harian yang sekarang bisa diakses sebelum daftar | — |
| O4 | Perkenalan party hero sebelum Stage 20 (usulan: Laras di 12, Bram/Taji di 14, Velyn di 19) | Setup klimaks Stage 20 | Stage 1–11 |
| O5 | Lineup boss 5/10/15: codex King Slime/Grubnak/Rovan vs build Slime Besar/Golem/Penyihir Liar | Nama/beat boss di cutscene | Struktur pre/post |
| O6 | Nama desa pertama, kota guild, penasihat Wowah | Penyebutan nama di dialog (sementara label peran) | Semua, pakai label peran |

## 3. Status cutscene saat ini (audit v0.13.35)

| Stage | Judul | Cutscene sekarang | Visual |
|---|---|---|---|
| 1 | Order Pertama: Gang Melati | Panel intro Ch1 (pre+close) | CG full-bleed ✅ |
| 2 | Macet di Perempatan | Panel intro Ch5 (pre+close), tidak terhubung pedagang mencurigakan | CG ✅ |
| 3 | Paket Terakhir Sore Ini | Panel intro Ch7 titik merah + layar hitam, lalu tertembak | CG ✅ |
| 4 | Quest Pertama: Desa Embun | Panel isekai bangun + gerbang 11 panel; **tanpa transisi malam pertama** sebelum antar roti | CG ✅ |
| 5 | Slime di Jalan Setapak | Dialog boss pre 4 + post 3 panel | Bust petani/Heri, tanpa CG |
| 6 | Obat untuk Kota Batu | Toast intro/outro 1 baris saja | — |
| 7 | Guci dari Hutan Pinus | Toast saja | — |
| 8 | Hujan di Sungai Jernih | Toast saja | — |
| 9 | Bayar di Gerbang Pasar | Toast saja | — |
| 10 | Peta yang Bergeser | Dialog boss pre 4 + post 3 panel | Bust penjaga peta/Heri, tanpa CG |
| 11 | Jalan Paving Pasar | Toast intro/outro + dialog parade post 5 panel; **belum ada beat daftar Serikat** | Bust pedagang/Heri, tanpa CG |
| 12 | Surat untuk Menara | Toast saja | — |
| 13 | Jebakan di Hutan Kabut | Toast saja | — |
| 14 | Gerobak Pasar Lampion | Toast saja | — |
| 15 | Besi dari Desa Tambang | Dialog boss pre 4 + post 4 panel (bukti cap gudang) | Bust pandai besi/Heri, tanpa CG |
| 16 | Ramuan Danau Cermin | Toast saja; arc sabotase berhenti | — |
| 17 | Undangan Kota Pelabuhan | Toast saja | — |
| 18 | Jembatan Akar Runtuh | Toast saja | — |
| 19 | Gerbang Istana | Toast saja; petunjuk mimic di outro | — |
| 20 | Istana Raja Iblis | Dialog ending pre 5 + post 10 panel; party/segel muncul mendadak | Bust putri/raja/Heri, tanpa CG |
| — | Sabotase (belum ada slot) | Teks lengkap `cutscene.sabotase.*` di locale, **belum terhubung gameplay** | — |
| 21 | Renang ke Kepulauan | Toast saja (di luar cakupan 1–20, dicatat di §6 T8) | — |

Bust yang sudah ada di `assets/dialog_bust/`: heri, petani, penjaga_peta,
pandai_besi, putri, raja_iblis. Pembicara lain tampil teks saja sampai
bust-nya dibuat (§7).

## 4. TODO cutscene teks per stage — teks selesai v0.13.36 (§0); baris Visual TODO di tiap item tetap menyusul (§7)

Format target: pre 3–5 panel, post 2–4 panel, ID+EN, kunci locale
`cutscene.stage<N>.pre<i>/post<i>` + `title` + `summary_skip`
(boss 5/10/15 dan ending mempertahankan kunci existing).
Prioritas: **P0** menutup plot hole, **P1** beat unik, **P2** poles.

- [x] **Stage 1–3 (P2)** — panel intro sudah ada; TODO hanya callback:
  pilihan unggahan Ch4 disebut lagi sekali (notifikasi/warga warung),
  pedagang Ch5 terlihat mengamati gang tertentu saat Stage 2.
  Visual: sudah CG, tidak ada TODO.
- [x] **Stage 4 (P0)** — sisipkan transisi gelap **T1 malam pertama**
  (§6) antara panel gerbang terakhir dan Stage 4; ganti dialog gate9
  "Buktikan dulu — upahnya makan malam" menjadi permintaan tolong
  keesokan hari yang normal. Post: kepala desa/penerima roti memberi
  alasan Heri boleh tinggal sementara di desa.
  Visual TODO: CG makan malam di rumah wanita desa (opsional, P2);
  bust wanita_desa + anak_desa untuk overlay.
- [x] **Stage 5 (P1)** — dialog boss sudah ada; TODO: petani memberi
  bekal roti yang kelak jadi callback sabotase (sudah ada di teks
  sabotase post9, pastikan konsisten), warga mulai menitip lewat Heri.
  Visual TODO: CG slime besar menduduki gerobak (P2).
- [x] **Stage 6 (P1)** — pre: tabib + keluarga pasien (taruhan manusiawi,
  bukan sekadar "sebelum gelap"); post: keluarga pasien, obat sampai,
  Heri ditawari menginap/dibekali — reputasi antar desa mulai.
  Visual TODO: bust tabib.
- [x] **Stage 7 (P1)** — ganti beat "guci rapuh" generik: alamat penerima
  ternyata pindah, Heri mengikuti petunjuk warga (keahlian kurir).
  Visual TODO: bust pengrajin/pemesan.
- [x] **Stage 8 (P1)** — hujan sebagai keputusan rute: jalan pintas licin
  vs memutar aman; nelayan yang sama kelak muncul lagi (benang air).
  Visual TODO: bust nelayan.
- [x] **Stage 9 (P1)** — COD + serigala; post: pedagang pasar yang sama
  dengan pedagang parade Stage 11 (NPC berulang), menyebut kota pasar
  dan Serikat untuk pertama kali.
  Visual TODO: bust pedagang (dipakai juga parade).
- [x] **Stage 10 (P1)** — dialog boss sudah ada; TODO: buang kata "blink"
  dari mulut NPC (bahasa UI bocor), ganti bahasa dunia; penjaga peta
  mencatat rute Heri (akibat nyata).
  Visual TODO: CG golem menutup lajur (P2).
- [x] **Stage 11 (P0, menunggu O3)** — beat daftar Serikat: Heri tiba di
  kota, diremehkan karena job porter, kurir senior menguji rute paving,
  parade Sang Penguasa jadi bagian chapter kota (bukan tempelan post).
  Menu Serikat/Order Harian idealnya terkunci sampai beat ini.
  Visual TODO: CG interior Serikat/meja order (P1), bust kurir_senior.
- [x] **Stage 12 (P0, menunggu O4)** — surat ternyata untuk Laras/party
  hero: perkenalan pertama party tanpa cutscene panjang (2–4 baris),
  beasiswa tetap taruhan. Checkpoint jangan mengulang pola Stage 6
  persis; beri alasan naratif berbeda.
  Visual TODO: bust penyihir_muda + laras.
- [x] **Stage 13 (P1)** — jebakan sihir + bandit: beri kaitan ke
  sabotase (jebakan bukan sisa acak, ada yang memasang di rute kiriman
  tertentu) sebagai benih sebelum Stage 15.
  Visual TODO: bust pemburu.
- [x] **Stage 14 (P0, menunggu O4)** — festival: Bram/Taji terlihat
  menjaga festival/mengawal gerobak; pedagang parade kembali; surat/
  paket balasan dari wanita desa + anak (benang rumah).
  Visual TODO: CG festival lampion (P1), bust bram + taji.
- [x] **Stage 15 (P0)** — dialog boss sudah ada dan kuat; TODO: pastikan
  bukti cap gudang dicatat di ledger sebagai barang yang Heri bawa
  terus sesudah ini, bukan hilang di stage berikutnya.
  Visual TODO: CG penyihir liar menghadang hutan tambang (P2).
- [x] **Stage 16 (P0, menunggu O1/O2)** — jangan kembali ke order
  sampingan: pasang interlude sabotase (teks `cutscene.sabotase.*`
  sudah ada) sebagai pembuka/penutup stage ini, atau ganti fungsi
  cerita Stage 16 menjadi pelarian/logistik sesudah bukti ditemukan.
  Ramuan danau tetap gameplay, alasannya terhubung arc.
  Visual TODO: bust alkemis/perawat; CG pondok sandera (P1).
- [x] **Stage 17 (P1, menunggu O1)** — undangan/COD diberi konflik jelas:
  patroli pengawal Raja Iblis mengincar kiriman tertentu, bukan patroli
  acak; kapten kapal membuka rute laut (benih Stage 21).
  Visual TODO: bust kapten_kapal.
- [x] **Stage 18 (P1)** — jembatan runtuh jadi pilihan rute nyata
  (memutar jauh vs papan lapuk) dan akibat: desa seberang kekurangan
  suplai karena jembatan — tema logistik, bukan sekadar hujan ketiga.
  Visual TODO: bust penjaga_jembatan.
- [x] **Stage 19 (P0, menunggu O4)** — Velyn memberi segel/instruksi rute
  ke Heri secara langsung (asal segel jelas, party percaya karena
  reputasi + bukti sabotase), petunjuk mimic tetap dari penjaga gerbang.
  Visual TODO: bust velyn (putri existing bisa dipakai), utusan.
- [x] **Stage 20 (P0, menunggu O1)** — dialog ending sudah ada; TODO
  penyesuaian sesudah O1 diputuskan: asal segel, rute suplai yang sudah
  dibangun stage sebelumnya, sabotase disebut di epilog, gelar Pahlawan
  Logistik dari tokoh bernama yang pernah muncul.
  Visual TODO: CG singgasana/mimic reveal (P1).

## 5. Continuity ledger (PROPOSED — wajib dicek sebelum nulis dialog)

Waktu dihitung relatif; nama tempat mengikuti region codex §2 yang masih
PROPOSED. Kolom "benang" = dibuka (→) / dibayar (✓).

| Stage | Waktu | Tempat | Heri tahu | Heri bawa | Relasi / benang |
|---|---|---|---|---|---|
| 1 | Bumi, hari kerja | Gang Melati | Rutinitas kurir | Paket Bu Sari | Keluarga belum tampil |
| 2 | Bumi, beberapa hari kemudian | Perempatan kota | Berita kematian misterius (Ch2), pedagang asing bertanya (Ch5) | Paket Pak Dedi | → misteri Bumi, → pilihan unggahan Ch4 |
| 3 | Bumi, sore terakhir | Gang Mbak Rina | Titik merah mainan (Ch6) | Paket COD terakhir | → "paket terakhir" (O1: benda ini perlu ada bila spine Rute Terakhir dipakai) |
| — | Bumi, malam | Kamar Heri | — | — | Tertembak salah sasaran; target asli tetangga (misteri, jangan dibuka) |
| 4 | Isekai hari 1 sore → **hari 2 pagi** (T1) | Hutan → gerbang → Desa Embun | Bangun berkolor, papan status Porter Lv.0, wajah mirip kakak/paman/keponakan | Roti wanita desa | Wanita desa + anak menolong; Heri menumpang, cerita asal + pekerjaan saat makan malam |
| 5 | Hari 3 | Jalan setapak desa | Slime mengincar bekal; menghindar = pekerjaan porter | Roti + bekal petani | Petani percaya; warga mulai menitip; → bekal roti callback sabotase |
| 6 | Hari 4–5 | Rute ke Kota Batu | Pos bendera membantu porter | Obat tabib | Reputasi antar desa mulai |
| 7 | Hari 6 | Hutan Pinus | Penerima bisa pindah alamat | Guci pengrajin | Keahlian alamat, bukan cuma kecepatan |
| 8 | Hari 7, hujan | Sungai Jernih | Rute licin vs memutar | Kiriman nelayan | Nelayan = benang air kelak |
| 9 | Hari 8 | Gerbang pasar | Serigala menerjang menyamping; dengar soal Serikat di kota | Paket COD pedagang | Pedagang parade dikenal di sini dulu |
| 10 | Hari 9–10 | Hutan kabut | Penanda peta bisa pindah; Dash/Teleport mulai (aturan: O2) | Paket alamat balik hutan | Penjaga peta mencatat rute Heri |
| 11 | Hari 11 | Kota Pasar Lampion | Parade hanya lewat kota besar; jalan desa rusak tak dilaporkan | Kiriman rute paving | **Daftar Serikat** (O3); kurir senior = mentor/penghubung guild |
| 12 | Hari 12 | Menara kota | Party hero ada dan butuh logistik | Surat penyihir muda | Laras dikenal (O4); beasiswa aman |
| 13 | Hari 13 | Hutan kabut/pegunungan | Jebakan sihir dipasang sengaja di rute kiriman | Kiriman pemburu | → benih sabotase |
| 14 | Hari 14, festival | Gerbang festival | Party menjaga festival; kabar dari desa pertama | Lampion panitia | Bram/Taji dikenal (O4); surat balasan wanita desa |
| 15 | Hari 15 | Hutan tambang | Penyihir dibayar menghadang besi tertentu | Besi + **kantong cap gudang kerajaan (bukti, dibawa terus)** | Pandai besi; → arc sabotase terbuka |
| 16 | Hari 16 | Danau Cermin / pondok sandera | Faksi penyabot mengejar bukti; wanita desa + anak disandera (sebab penangkapan harus ditampilkan) | Tas bukti (kantong cap + resi + salinan perintah) | ✓ bekal roti petani; teleport membawa orang (O2) |
| 17 | Hari 17 | Kota pelabuhan | Patroli Raja Iblis mengincar kiriman; rute laut ada | Undangan COD kapten | Kapten = benih Artanusa |
| 18 | Hari 18 | Jembatan akar | Desa seberang kekurangan suplai | Kiriman seberang jembatan | Tema logistik antar desa |
| 19 | Hari 19 | Gerbang istana | Sosok di dalam mengulang ucapan, tanduk tak sama | Surat peringatan + **segel dari Velyn** | Velyn/party percaya Heri (O4); asal segel jelas |
| 20 | Hari 20 | Istana Raja Iblis | Mimic, bukan Raja Iblis asli; yang asli belum datang | Segel untuk Velyn | Party menumbangkan mimic; sabotase disebut epilog; → alamat yang belum ketemu jalannya (hanya bila ditanam sejak awal, O1) |
| 21 | Sesudah klimaks | Laut Artanusa | Rute laut pertama guild | Obat menyeberang | Epilog rute antar-kerajaan (T8) |

Aturan ledger:
- Barang bukti Stage 15 tidak boleh hilang dari tas Heri di Stage 16–19
  tanpa kejadian yang menampilkannya.
- Pengetahuan birokrasi kerajaan (format nomor perintah, cap) harus
  ditanam sebelum dipakai di sabotase — mis. kurir senior Stage 11
  mengajarkan membaca resi/perintah.
- Nama monster (slime/goblin) pertama kali diucapkan orang desa, bukan
  Heri yang baru bangun.
- Bahasa sama (Indonesia) dan doppelganger keluarga: minimal satu baris
  Heri menyadari keanehannya; penjelasan penuh boleh misteri, tapi
  harus ditandai sebagai misteri yang disengaja.
- Emosi keluarga Bumi diingat minimal sekali di tengah (surat balasan
  Stage 14 / makan malam T1), bukan hanya epilog.

## 6. Transisi gelap (screen gelap, teks saja)

Format: layar hitam penuh, teks narasi krem di tengah, tap/Lanjut,
bisa dilewati dengan ringkasan satu baris. Tanpa CG, tanpa bust.
Implementasi: varian panel `dark` seperti panel Ch7 existing
(`dark1–dark3` di INTRO_SEGMENTS) diperluas ke dialog overlay stage,
atau segmen intro baru di INTRO_FLOW untuk T1. Teks ID di bawah adalah
draf siap pakai (PROPOSED), EN menyusul saat implementasi.

### T1 — Malam pertama di rumah wanita desa (P0, gerbang → Stage 4)

Pemicu: sesudah panel gerbang terakhir, sebelum Stage 4. Menutup lompatan
"katanya kau pengantar / upahnya makan malam".

> Malam itu Heri menumpang di rumah wanita yang menolongnya.
> Di meja makan, ia cerita: bangun di hutan cuma pakai kolor,
> dikejar slime dan goblin, lari mengikuti asap dapur.
> Ia juga cerita kenapa tadi sempat memanggil "Kak" —
> wajah wanita itu mirip kakaknya di rumah. Mirip sekali.
> Anaknya bertanya banyak. Heri menjawab sebisanya,
> termasuk soal pekerjaannya dulu: mengantar barang,
> dari satu alamat ke alamat lain, tiap hari.
> Keesokan paginya, sebelum Heri sempat pamit,
> wanita itu menitipkan bungkusan roti.
> "Kamu bilang dulu kerja mengantar barang. Tolong antar
> roti ini ke rumah di ujung desa, ya. Yang pagarnya miring.
> Nanti makan malam di rumah kami lagi."

Sesudah T1, dialog gate9 lama dibuang; Stage 4 intro toast yang sudah
ada ("Rumah ujung desa, yang pagarnya miring…") menjadi kelanjutan
langsung. CG makan malam = visual TODO P2, tidak menghalangi.

### T2 — Hari-hari pertama di desa (P1, Stage 4 → 5)

> Roti sampai. Kepala desa tidak banyak bicara,
> tapi sore itu juga ada warga lain yang menitip.
> Heri masih menumpang. Ia membalas dengan mengantar
> apa saja yang bisa diantar, dan desa mulai memanggilnya
> dengan nama pekerjaannya: Porter.

### T3 — Berangkat antar desa (P1, Stage 5 → 6)

> Desa pertama sudah seperti rumah singgah.
> Tapi kiriman berikutnya alamatnya di luar desa —
> obat untuk Kota Batu, ditunggu sebelum gelap.
> Untuk pertama kalinya, Heri berangkat lebih jauh
> dari yang bisa ia lihat dari gerbang.

### T4 — Tiba di kota (P0, Stage 10 → 11, menunggu O3)

> Jalan tanah berganti paving. Lampu mana menyala semua.
> Di kota sebesar ini, kata pedagang pasar, ada Serikat Kurir —
> tempat porter resmi mengambil order.
> Heri membawa tasnya masuk. Ia belum tahu
> apakah job serendah porter akan diterima di sana.

### T5 — Bukti yang dibawa terus (P0, Stage 15 → 16, menunggu O1/O2)

> Kantong bercap gudang kerajaan itu tidak Heri tinggalkan.
> Ia simpan di tas, di antara resi dan salinan surat perintah.
> Ada yang membayar orang untuk menghentikan kiriman kerajaan
> sendiri. Dan sekarang, yang membawa buktinya adalah dia.

### T6 — Menuju perbatasan (P1, Stage 16 → 17)

> Sesudah pondok itu, rute Heri tidak lagi rute biasa.
> Setiap pos pemeriksaan ia perhatikan dua kali.
> Kiriman berikutnya membawanya ke kota pelabuhan —
> dan patroli pengawal Raja Iblis sudah terlihat di jalan.

### T7 — Malam sebelum istana (P0, Stage 19 → 20, menunggu O4)

> Segel itu sekarang di tas Heri. Penerimanya Velyn,
> dan jalannya menembus gerbang yang dijaga sosok
> yang ucapannya selalu sama persis.
> Heri memeriksa tali tasnya sekali lagi.
> Ia tidak datang untuk berantem. Ia datang mengantar.

### T8 — Sesudah klimaks ke laut (P1, Stage 20 → 21)

> Mimic tumbang, tapi rute tidak berhenti.
> Order pertama dari seberang laut masuk ke Serikat:
> obat untuk kepulauan Artanusa, perahu pengantarnya kandas.
> Porter lain menolak. Heri melihat peta, lalu melihat laut.

## 7. TODO visual (menyusul, tidak menghalangi teks)

Spesifikasi mengikuti existing: CG full-bleed 720×1280
(`assets/cutscene_cg_v14/`), bust dialog crop tengah
(`assets/dialog_bust/`), satu style premium yang sama, karakter
design-lock, komponen layer terpisah bila interaktif.

Bust baru (P1, dipakai overlay teks yang sudah jalan):
- [ ] wanita_desa, anak_desa, kepala_desa (Stage 4, sabotase)
- [ ] tabib, pengrajin, nelayan, pedagang (Stage 6–9, parade)
- [ ] kurir_senior, penyihir_muda, laras (Stage 11–12)
- [ ] pemburu, panitia_festival, bram, taji (Stage 13–14)
- [ ] alkemis, kapten_kapal, penjaga_jembatan, utusan, velyn (16–19)

CG baru (P1/P2, satu CG melayani 3–5 panel):
- [ ] P1: interior Serikat Kurir / meja order (Stage 11)
- [ ] P1: festival lampion + Bram/Taji (Stage 14)
- [ ] P1: pondok sandera sabotase (Stage 16)
- [ ] P1: singgasana + reveal mimic (Stage 20)
- [ ] P2: makan malam rumah wanita desa (T1)
- [ ] P2: slime besar menduduki gerobak (Stage 5)
- [ ] P2: golem menutup lajur hutan kabut (Stage 10)
- [ ] P2: penyihir liar menghadang hutan tambang (Stage 15)

Setiap CG/bust masuk: cek visual sendiri sebelum diserahkan
(style, proporsi, tangan/kaki, teks tidak menutup subjek),
screenshot preview 720×1280/1440/1600, baru dianggap selesai.

## 8. Checklist implementasi (saat dikerjakan)

- [x] Generalisasi dialog stage: satu fungsi data-driven
  `stage_dialog_lines(stage_id, phase)` menggantikan pola khusus
  boss/parade/ending, tanpa mengubah perilaku existing.
- [x] Kunci locale ID+EN sepasang untuk semua panel baru +
  `summary_skip`; `tools/validate_locales.py` VALID.
- [x] Pembicara baru didaftarkan di `cutscene.speaker.*`;
  bust opsional (tanpa aset = teks saja, bukan portrait Heri).
- [x] Transisi gelap: varian panel dark di dialog overlay +
  T1 masuk INTRO_FLOW di antara `isekai_gate` dan `stage4`;
  save lama di tengah flow tidak rusak (migrasi progress dicek).
- [x] Wiring sabotase hanya sesudah O2 diputuskan; smoke test yang
  sekarang memastikan `cutscene.sabotase` tidak dirujuk diperbarui
  bersamaan, bukan dihapus diam-diam.
- [x] Smoke test: tiap stage 1–20 punya pre/post first-clear,
  replay tidak memicu, skip menampilkan summary aman,
  tidak ada kunci locale hilang di ID/EN.
- [x] `docs/SEMUA-PERCAKAPAN-CUTSCENE.md` diregenerasi sesudah
  teks masuk locale.
- [x] Preview screenshot tiap cutscene baru (teks terbaca, tidak
  terpotong) sebelum klaim selesai; status jujur
  Implemented & Verified / Implemented but Not Verified.
- [x] Versi terverifikasi naik GitHub `rvmdn/heriporter`
  (commit/push + Release APK) sesuai aturan tetap Guren.

## 9. Definisi selesai per stage

Sebuah stage dianggap cutscene-nya selesai (teks) bila: pre+post
tampil first-clear, beat-nya unik dan membayar/membuka benang di
ledger §5, dialog cocok dengan ledger (waktu/tempat/tahu/bawa/relasi),
tutorial tidak bocor ke mulut NPC, ID+EN lengkap, skip aman,
dan screenshot preview sudah dicek visual. Visual CG/bust adalah
penyelesaian terpisah di §7 dan tidak menahan status teks.
