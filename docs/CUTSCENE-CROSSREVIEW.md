# Cross-Review Cutscene — Checklist Independen (Fufufafa / Bahlul / Wowo)

Disiapkan Masanis (penulis naskah), 2026-12-26. Dokumen ini **bukan** hasil review:
Masanis tidak menilai karyanya sendiri di sini. Fufufafa, Bahlul, dan Wowo mengisi
kolom putusan/skor secara independen; skor self-review penulis di
`docs/CUTSCENE-DIALOG-CHAPTER.md` tidak boleh disalin sebagai skor reviewer.

Sumber yang dinilai (satu paket, jangan nilai dari ingatan):

- Naskah + staging per panel: `docs/CUTSCENE-DIALOG-CHAPTER.md`
- Pemetaan panel → background/bust: `docs/CUTSCENE-INTEGRASI.md`
- Teks yang benar-benar tampil: `data/locales/id.json` + `data/locales/en.json`
  (6 baris hasil pemendekan putaran kedua sudah diterapkan 2026-12-26 atas
  persetujuan koordinator: `cutscene.boss15.post4`, `cutscene.sabotase.pre9`,
  `cutscene.sabotase.post3`, `cutscene.ending.mid1` — frasa LOCKED
  "aku antar kalian semua!" dipertahankan — `cutscene.ending.reveal6`,
  `cutscene.ending.epilog4`; `tools/validate_locales.py` = VALID, 775=775 kunci.
  Catatan: tabel panel di dokumen dialog masih memuat teks lama 6 baris itu;
  bila ada selisih tabel vs locale, **locale yang berlaku** dan selisihnya
  dicatat sebagai temuan sinkronisasi, bukan dinilai dua kali.)
- Aturan style: `docs/CODEX-DUNIA-SEASON-1.md` §1.8 (satu bahasa visual;
  acuan sheet keluarga bumi/isekai; portrait proporsi normal, chibi in-game
  mengikuti patokan Heri; siluet/palet/kostum/penanda identitas sama persis
  antara portrait dan chibi; skala relatif chart yang ada).

## Pembagian fokus (semua tetap boleh menandai temuan di luar fokusnya)

| Reviewer | Fokus utama | Bukti yang wajib dilihat |
|---|---|---|
| Fufufafa (QC visual) | Padding teks, keterbacaan layar kecil, bust–background–teks tidak bertabrakan, konsistensi visual antar-panel | Screenshot/mock panel portrait ukuran nyata per chapter, bukan hanya file aset lepas |
| Bahlul (background/prop) | Background/prop sesuai staging dialog (tempat, waktu, prop bukti), tidak ada teks terbaca yang bocor/spoiler di prop | Aset BG/prop terpasang di panel + tabel integrasi |
| Wowo (bust/desain) | Bust sesuai pembicara/sisi/emosi, style §1.8, penanda identitas, skala relatif | Bust berdampingan dengan Heri canon + sheet keluarga |

Panel yang asetnya masih ⏳MENUNGGU di tabel integrasi dinilai **Blocked**
untuk kategori visualnya — bukan diberi skor tebakan. Dialognya tetap bisa
dinilai dari teks locale.

## Cara menilai (berlaku semua chapter)

1. **Baca keras** tiap baris ID lalu EN. Tandai baris yang butuh napas di
   tempat salah, terdengar seperti pidato/exposition, atau tidak akan diucapkan
   orang dalam situasi itu (kurir, pelanggan, prajurit, pandai besi).
2. **Anti-klise**: tidak ada peringatan barang pecah belah klise, pidato heroik
   generik, penjahat karikatur, atau humor tempelan. Humor harus lahir dari
   detail mundane/prosedur; satire ke sistem, bukan ke orang biasa/sandera.
3. **Bust–background–teks**: pembicara = bust yang tampil, sisi kiri/kanan
   konsisten (Heri kiri, lawan bicara kanan, narasi tengah tanpa bust),
   emosi bust cocok isi baris, background = tempat/waktu yang disebut dialog,
   prop bukti yang disebut dialog benar-benar terlihat (atau staging sengaja
   menghindarinya dan itu terbaca).
4. **Style §1.8**: bust/BG satu keluarga visual dengan sheet keluarga
   bumi/isekai (bentuk, garis, shading, palet teal-oranye-ungu-emas-krem);
   tidak ada aset tempelan dari bahasa style lain; penanda identitas konsisten
   portrait↔chibi; skala relatif sesuai chart (Heri 1,0).
5. **Padding teks**: teks ID **dan** EN muat di kotak dialog portrait dengan
   padding aman di semua sisi — tidak menyentuh tepi, tidak tertutup bust/
   tombol, tidak overflow/scroll. Cek baris terpanjang tiap chapter di ukuran
   layar nyata; target naskah ≤ ~140 karakter bukan pengganti cek visual.
6. **Spoiler tidak bocor**: sebelum titik reveal-nya, tidak ada dialog, bust,
   background, atau prop yang membocorkan (a) rahasia pemindah Multiverse dan
   target sebenarnya di bumi — tidak boleh disinggung sama sekali; (b) clone
   Raja Iblis sebelum reveal sesudah portal gunung; (c) nama faksi/orang di
   balik sabotase sebelum bukti resi bicara; (d) nama proper isekai yang masih
   OPEN. Seed yang sah (petunjuk fair-play tanpa kesimpulan) bukan bocoran —
   bedakan keduanya dan tulis alasannya.
7. **Clone seed/reveal** (khusus ending, tapi seed dicek sejak panel pertama
   Raja Iblis tampil): inti segel retak terlihat sejak awal, pola ucapan
   berulang persis, reveal hanya **sesudah** portal gunung, deduksi putri
   ditopang petunjuk visual (asap segel kosong/retak), gelar Pahlawan Logistik
   Kerajaan tidak diberikan sebelum reveal. Heri menang lewat
   menghindar/resi/rute/teleport/pengantaran — tidak bertarung/membunuh.
8. **Kontinuitas**: urutan unlock skill, anchor teleport, identitas bos
   Stage 5/10/15 (konflik build vs codex masih terbuka — bust yang dipasang
   ikut dinilai apakah memutuskannya diam-diam), dan tidak ada panel tampil
   ganda (mis. banner stage + panel cutscene berisi teks sama).

## Rubrik gate 85 (per reviewer, independen)

Skor 0–100 per kategori. **Lolos = rata-rata ≥ 85 DAN tidak ada kategori < 75.**
Kategori yang asetnya belum ada = Blocked (bukan 0, bukan tebakan); chapter
tidak bisa dinyatakan lolos selama ada kategori Blocked. Temuan spoiler bocor,
frasa LOCKED berubah, atau teks overflow = gagal kategori terkait berapa pun
rata-ratanya, sampai diperbaiki dan dicek ulang.

| # | Kategori | Bobot | Yang dinilai |
|---|---|---|---|
| 1 | Dialog natural (ID+EN) | 20% | Baca keras lolos; suara tiap tokoh beda; konfirmasi alamat/resi/berat/segel terasa seperti interaksi nyata |
| 2 | Anti-klise & humor | 15% | Tanpa klise terlarang/pidato generik/karikatur; humor mundane relate; satire ke sistem |
| 3 | Kesesuaian bust–background–teks | 20% | Pembicara/sisi/emosi/tempat/waktu/prop bukti selaras per panel |
| 4 | Style §1.8 | 15% | Satu bahasa visual, penanda identitas, skala relatif, bukan tempelan |
| 5 | Padding & keterbacaan teks | 15% | ID+EN muat dengan padding aman di layar portrait nyata |
| 6 | Spoiler, seed & reveal | 15% | Tidak ada bocoran; seed clone fair-play; reveal sesudah portal gunung; LOCKED utuh |

Format isian per reviewer (salin per chapter atau sekali untuk keseluruhan —
nyatakan cakupannya): skor 6 kategori, rata-rata tertimbang, putusan
Lolos / Tidak lolos / Blocked, dan daftar temuan dengan kunci locale panelnya.
Klaim "lolos" tanpa menyebut screenshot/panel yang dilihat = tidak sah.

## Checklist per chapter

Centang hanya yang benar-benar diperiksa; kosong = belum diperiksa, bukan lolos.
Fokus spesifik chapter di bawah melengkapi 8 aturan umum di atas.

### Intro Bumi Chapter 1 — Kehidupan Kurir
- [ ] Dialog pelanggan–kurir terdengar seperti serah terima paket nyata (alamat/resi/berat), bukan exposition latar Heri.
- [ ] Background gang perumahan siang + bust pelanggan di pintu sesuai staging (cek status ⏳ di tabel integrasi).
- [ ] Tidak ada petunjuk isekai/spoiler yang muncul sebelum waktunya.

### Intro Bumi Chapter 2 — Warung dan Berita
- [ ] Obrolan warung natural; berita di TV menanam konteks tanpa pidato.
- [ ] Bust pengunjung 1/2 + ibu warung beda orang secara visual (§1.8), bukan wajah sama ganti baju.
- [ ] Teks berita/prop TV tidak memuat nama/lembaga nyata atau spoiler.

### Intro Bumi Chapter 3 — Pulang ke Rumah
- [ ] Kehangatan keluarga terbaca dari detail kecil, bukan dialog sentimentil klise.
- [ ] Bust keponakan/kakak/kakak ipar satu sheet keluarga dengan Heri bumi (§1.8).
- [ ] Padding baris terpanjang chapter ini aman di panel ruang keluarga.

### Intro Bumi Chapter 4 — Tengah Malam dan Kulkas (+ pilihan unggahan)
- [ ] Humor tengah malam/kulkas relate, tidak jadi sketsa tempelan.
- [ ] Pilihan unggahan pemain terbaca sebagai pilihan, teks opsi muat padding-nya.
- [ ] Staging malam konsisten background↔bust (pencahayaan tidak siang).

### Intro Bumi Chapter 5 — Pedagang Mencurigakan
- [ ] Pedagang mencurigakan lewat perilaku/detail, bukan wajah penjahat karikatur.
- [ ] Seed kecurigaan fair-play: tidak membocorkan siapa/di balik apa.
- [ ] Background gang + bust pedagang sesuai sisi dan emosi panel.

### Intro Bumi Chapter 6 — Titik Merah Mainan
- [ ] Anak tetangga + mainan laser terbaca sebagai mainan; staging titik merah tidak meniru adegan penembakan Chapter 7 secara grafis.
- [ ] Ibu anak di pintu (jauh/kecil) tetap terbaca posisinya; dialog ibu natural.
- [ ] Tidak ada kekerasan grafis ke anak; nada tetap ringan sebelum Chapter 7.

### Intro Bumi Chapter 7 — Pengiriman Terakhir (+ bangun isekai)
- [ ] Hening + layar hitam diberi ruang; tidak ada teks/bust mengisi panel yang sengaja kosong.
- [ ] Staging laser di jidat, suara offscreen, burung beterbangan — tanpa gore, tanpa penembak terlihat.
- [ ] Bangun isekai: background hutan asing/desa kejauhan + papan status terbaca sebagai UI, bukan bust; teks papan status muat padding.

### Isekai Chapter 1 — Gerbang Desa Pertama
- [ ] Heri memperkenalkan diri sebagai kurir secara natural; reaksi penjaga/wanita/anak desa masuk akal.
- [ ] Wajah wanita desa mirip kakak sesuai sheet keluarga §1.8 (kemiripan terbaca, kostum isekai) tanpa dialog membocorkan hubungan apa pun.
- [ ] Background gerbang desa konsisten antar-panel; sisi bust tidak tertukar.

### Stage 5 — Slime Besar (sebelum + sesudah gameplay)
- [ ] Petani bicara seperti petani yang ladangnya terganggu, bukan pemberi quest generik.
- [ ] Background ladang lembah embun + bust petani sesuai staging; skala slime relatif Heri (0,45) bila tampil.
- [ ] Resolusi sesudah gameplay: Heri menang tanpa membunuh; nada terima kasih tidak berlebihan.

### Stage 10 — Golem (sebelum + sesudah gameplay)
- [ ] Penjaga peta + lelucon pos tol (`cutscene.boss10.pre4`, panel ragu #1) dinilai dengan bukti pinjaman teleport arena — UI/tutorial menampilkan pinjaman itu atau tidak.
- [ ] Background gerbang akar rawa vs staging dialog "ujung hutan kabut": cocok atau temuan staging (konfirmasi Bahlul).
- [ ] Skala golem 2,6 relatif Heri bila tampil; bust penjaga peta §1.8.

### Stage 15 — Penyihir Liar (sebelum + sesudah gameplay)
- [ ] Seed sabotase `cutscene.boss15.pre3` (panel ragu #2): fair-play atau spoiler faksi — putusan + alasan.
- [ ] Prop kantong cap gudang terlihat saat disebut (`post2`); baris pendek baru `post4` (132/134) tetap utuh makna bukti + suara resi Heri.
- [ ] Background pos tol celah vs staging "ujung hutan tambang/gerobak besi": cocok atau temuan (konfirmasi Bahlul).
- [ ] Identitas bos yang tampil (Penyihir Liar vs Rovan) tidak memutuskan konflik build/codex diam-diam.

### Sabotase — Cegatan (sebelum gameplay menghindar)
- [ ] Kapten/prajurit bukan karikatur; satire ke surat perintah palsu, bukan ke prajurit biasa.
- [ ] Sandera wanita+anak desa: ketegangan tanpa kekerasan grafis ke anak; bust mereka konsisten dengan Isekai Chapter 1.
- [ ] `cutscene.sabotase.pre9` versi pendek (135/137): cap ganda + nomor melompat terbaca dari dialog + prop dua cap besar tanpa teks terbaca di layar kecil (panel ragu #3).
- [ ] Tidak ada nama faksi/orang dalang disebut sebelum bukti bicara.

### Sabotase — Resolusi (sesudah gameplay)
- [ ] Bukti resi `cutscene.sabotase.post3` versi pendek (135/137): berat+segel tetap jadi alasan kapten mundur, bukan ancaman Heri.
- [ ] `cutscene.sabotase.post4` portal-orang (panel ragu #4): dinilai terhadap opsi kontinuitas (a/b/c) — reviewer menyatakan opsi yang didukung + biaya/efek samping yang harus terlihat; bukan memutuskan sepihak.
- [ ] Bust prajurit yang ragu: kandidat mana yang dipakai (`bust-prajurit-kerajaan` vs `bust-prajurit-loyal`) dan apakah ekspresinya terbaca ragu.
- [ ] Kepulangan ke gerbang desa konsisten background/bust dengan Isekai Chapter 1.

### Ending — Tiba di Kastil (sebelum gameplay bertahan)
- [ ] Seed clone sejak panel pertama: inti segel retak terlihat di bust, ucapan berulang persis di `cutscene.ending.pre2` (panel ragu #5).
- [ ] Teks identik `stage.20.intro` tidak tampil ganda (banner + panel) — cek jalur implementasi, bukan hanya naskah.
- [ ] Skala Raja Iblis 2,2 relatif Heri; background halaman kastil + gunung di latar tidak membocorkan portal gunung sebelum waktunya.

### Ending — Portal Pasukan + Portal Gunung
- [ ] `cutscene.ending.mid1` versi pendek (127/119): frasa LOCKED "aku antar kalian semua!" persis, daftar anchor dua tempat tidak memperlambat klimaks (panel ragu #6).
- [ ] Portal di belakang Heri mendatangkan party hero + pasukan (Heri mengantar, bukan summoner); bust party di latar §1.8 dan tidak menutupi teks.
- [ ] Gunung (`mountain_reveal.png`) satu bahasa style §1.8 dengan background kastil; narasi `mid4` muat padding.

### Ending — Reveal Clone (sesudah portal gunung)
- [ ] Reveal hanya sesudah portal gunung; tidak ada panel sebelumnya yang menyebut clone/salinan.
- [ ] `cutscene.ending.reveal2` (panel ragu #7): deduksi putri ditopang tiga petunjuk visual (inti retak + pola berulang + asap segel kosong/retak `seal_smoke.png` cek gaya §1.8), bukan tahu dari naskah.
- [ ] `cutscene.ending.reveal6` versi pendek (134/134): kualifikasi "musim ini / musim berikutnya" tetap jelas, tidak menutup ancaman season berikutnya.

### Ending — Epilog Menolak Kontrak Eksklusif (PROPOSED TL-06)
- [ ] Penolakan kontrak + gelar Pahlawan Logistik Kerajaan: kualifikasi gelar utuh, Heri tetap kurir bebas tanpa terdengar pidato.
- [ ] `cutscene.ending.epilog4` versi pendek (139/126): alamat yang belum ketemu jalannya terbaca sebagai motivasi, bukan spoiler target bumi.
- [ ] Status PROPOSED epilog dinyatakan di putusan — lolos review ≠ LOCKED tanpa persetujuan pengguna.

## Temuan awal Masanis — 7 preview panel vs teks locale (2026-12-26)

Review dialog-scene oleh Masanis (penulis naskah) atas 7 file
`previews/preview-cutscene-*.png` yang ada saat pemeriksaan dimulai
(720×1280, bahasa Indonesia), dicocokkan kata-per-kata ke
`data/locales/id.json` dan pemetaan pembicara/sisi di
`docs/CUTSCENE-INTEGRASI.md` + `docs/CUTSCENE-DIALOG-CHAPTER.md`.
Ini **bukan** QC visual final dan **bukan** skor gate: putusan/skor tetap
milik Fufufafa/Bahlul/Wowo di kolom masing-masing. Preview bahasa Inggris
tidak ada di set ini, jadi padding EN belum terverifikasi dari preview.
Catatan proses: file preview sedang diregenerasi tim lain selama
pemeriksaan (timestamp berubah 23:39→23:42 WIB dan preview chapter lain
muncul); temuan di bawah berlaku untuk versi yang benar-benar dibaca
Masanis, hash SHA-256 dicatat per baris agar selisih versi terdeteksi.

| Preview | Kunci tampil | Label pembicara / sisi | Teks vs locale ID | Teks tembus panel |
|---|---|---|---|---|
| `preview-cutscene-bos5-petani.png` (Panel 1/4, `c3192418…`) | `cutscene.boss5.pre1` | "Petani" (`cutscene.speaker.petani`), bust kanan ✅ | Persis ✅ | Tidak; 4 baris, padding kiri/kanan/bawah aman, label nama utuh di dalam panel |
| `preview-cutscene-bos10-penjaga-peta.png` (Panel 3/4, `226b8d35…`) | `cutscene.boss10.pre3` | "Penjaga Peta" (`cutscene.speaker.penjaga_peta`), bust kanan ✅ | Persis ✅ | Tidak; 4 baris, tidak menyentuh bust/tombol |
| `preview-cutscene-bos15-heri.png` (Panel 4/4, `d8a112b5…`) | `cutscene.boss15.pre4` | "Heri" (`cutscene.speaker.heri`), bust **kiri** ✅ (satu-satunya panel Heri di set ini) | Persis ✅ | Tidak; 5 baris di kanan bust, baris terakhir "tapi sampai." jauh dari tombol |
| `preview-cutscene-sabotase-kapten.png` (Panel 2/9, `69870da8…`) | `cutscene.sabotase.pre2` | "Kapten Pasukan" (`cutscene.speaker.kapten_pasukan`), bust kanan ✅ | Persis ✅ | Tidak; 5 baris, label dua kata muat tanpa terpotong |
| `preview-cutscene-sabotase-anak-desa.png` (Panel 6/9, `a54e288c…`) | `cutscene.sabotase.pre6` | "Anak Desa" (`cutscene.speaker.anak_desa`), bust kanan ✅ | Persis ✅ (termasuk "nggak?") | Tidak; 4 baris, padding aman |
| `preview-cutscene-ending-clone.png` (Panel 2/5, `d227bdce…`) | `cutscene.ending.pre2` | "Raja Iblis" (`cutscene.speaker.raja_iblis`), bust kanan ✅ — label **tidak** membocorkan clone sebelum reveal ✅ | Persis ✅, pengulangan "Antar paketmu ke neraka!" dua kali utuh (seed pola) | Tidak; 4 baris, padding aman |
| `preview-cutscene-ending-putri-reveal.png` (Panel 2/6, `eb10cb55…`) | `cutscene.ending.reveal2` | "Putri" (`cutscene.speaker.putri`), bust kanan ✅ | Persis ✅ | Tidak; terpanjang di set ini (5 baris) tetap muat, baris "invasi." tidak menabrak tombol |

Kesimpulan dialog-scene: 7/7 teks panel cocok kunci locale-nya, 7/7 label
nama pembicara benar, sisi Heri kiri / lawan bicara kanan benar di semua
panel, dan tidak ada teks tembus/overflow panel pada ukuran preview ini.

Temuan/catatan untuk reviewer (bukan putusan Masanis):

1. **Header panel bukan `cutscene.*.title`.** Header yang tampil adalah
   label lokasi ("Stage 10 • Gerbang Akar Rawa Kabut", "Stage 15 • Celah
   Pegunungan Batu Langit", "Stage Sabotase • Pos Cegatan Kerajaan",
   "Stage 20 • Halaman Kastil Benua Kelam" / "Sesudah Portal Gunung"),
   sedangkan kunci judul locale berbunyi lain ("Stage 10 — Peta yang
   Bergeser", "Stage 15 — Besi dari Desa Tambang", dst.). Bila header
   lokasi memang desainnya, ini bukan cacat — tetapi kunci `*.title`
   berarti tidak tampil di panel mana pun pada set preview ini; koordinator/
   Ganjar konfirmasi apakah judul chapter tampil di tempat lain atau kunci
   itu memang hanya metadata.
2. **Seed inti segel retak belum terbaca di bust ending-clone.** Pada
   ukuran bust preview (dan crop perbesaran yang dicek Masanis), inti segel
   di dada terbaca sebagai lingkaran oranye menyala utuh; retaknya tidak
   terlihat. Dialog `pre3` sesudahnya menyebut inti itu retak, jadi
   keterbacaan retak adalah penopang deduksi reveal (panel ragu #7).
   Wowo/Fufufafa putuskan apakah bust `bust-clone-raja-iblis-retak.png`
   perlu retak yang lebih tegas pada ukuran tampil, atau beat visual lain
   menutupnya.
3. **Gunung sudah menonjol di background panel sebelum portal.**
   `ending-clone` (Panel 2/5, sebelum portal gunung) dan
   `ending-putri-reveal` (sesudah) memakai background yang sama dengan
   gunung miring besar di tengah. Secara dialog tidak ada bocoran, tetapi
   secara visual gunung itu sudah "ada" sebelum Heri memindahkannya —
   Bahlul/Fufufafa nilai terhadap checklist ending ("gunung di latar tidak
   membocorkan portal gunung sebelum waktunya"). Selama pemeriksaan muncul
   file baru `preview-cutscene-ending-tiba-tanpa-gunung.png` di folder
   previews; file itu di luar 7 preview tugas ini dan tidak dinilai di sini.
4. **Ekspresi anak desa ceria di tengah adegan sandera.** Bust
   `sabotase-anak-desa` tersenyum lebar; sejalan dengan staging "bukan
   adegan tangis berlebihan" dan dialognya yang ringan, tetapi kontras
   dengan ancaman kapten dua panel sebelumnya. Minor; Fufufafa/Wowo nilai
   apakah perlu ekspresi lebih cemas atau justru ini penanda ketahanan anak.
5. **Yang belum terverifikasi dari set ini:** padding teks EN (tidak ada
   preview EN), panel narasi tengah tanpa bust, baris terpanjang tiap
   chapter di luar 7 panel ini (mis. `cutscene.sabotase.pre9`,
   `cutscene.ending.mid1` versi pendek), dan tampil-ganda
   `cutscene.ending.pre2` vs `stage.20.intro` di jalur implementasi
   (panel ragu #5) — preview tunggal tidak membuktikan urutan tampil.

## Review Wowo — style aset cutscene v13 vs §1.8 (2026-12-26)

Cakupan: 26 aset `assets/cutscene_v13/` (10 BG, 13 bust, 2 prop, 1 UI) +
15 `previews/preview-cutscene-*.png`, dibandingkan berdampingan dengan
`concepts/portrait-keluarga-cek-bumi-isekai.png` dan portrait istana
(raja/ratu/istri muda/heroine putri) + `intro_v12/bust-anak-desa.png`.
Uji ukuran dialog: bust dirender ulang 158px (ukuran tampil di kotak
dialog 720×1280) dan 79px. Ini review kategori 4 (Style §1.8) + putusan
per aset; kategori dialog/padding bukan cakupan putusan ini.

### Kesimpulan bahasa visual

Satu bahasa style, bukan tempelan. Semua bust berbagi latar teal damask +
filigree emas sudut + rim light hangat + palet teal-oranye-ungu-emas-krem
yang sama dengan sheet keluarga; semua BG painterly golden-hour
ungu-oranye-teal dengan bingkai emas tipis yang sama. Penyebaran yang ada
adalah gradasi, bukan bahasa lain: wajah NPC dewasa (kapten, prajurit,
pandai besi, petani, penjaga peta, Rovan) render semi-realistis sedangkan
Heri/putri/anak desa lebih anime — masih satu keluarga karena latar,
palet, dan pencahayaan identik, dan masuk akal untuk tokoh tua/pekerja.
Dua titik yang benar-benar gagal bukan soal bahasa style, melainkan
keterbacaan penanda di ukuran dialog: retak inti segel clone dan plume
kapten (di bawah).

### Empat titik wajib

1. **Bust putri pirang vs istana — Setuju, bukan tempelan.** Rambut pirang
   platinum putri justru penanda garis istana: istri muda raja di
   `concepts/portrait-istri-muda-raja.png` juga pirang platinum berkepang
   dengan gaun teal; jubah ungu + armor perak putri sepalet ratu/raja
   (ungu-teal-emas). Keluarga bumi/isekai berambut gelap adalah keluarga
   Heri, bukan patokan semua tokoh. Minor: mata biru putri satu-satunya di
   istana (istri muda bermata cokelat/abu) — tidak cukup alasan gambar
   ulang, catat saja bila portrait istana berikutnya dibuat.
2. **Retak inti segel clone — TIDAK terbaca di ukuran dialog. Gambar
   ulang (edit lokal inti).** Di resolusi penuh 640px retaknya jelas
   (garis putih menyambar lingkaran segel merah, retakan ungu di
   armor/wajah). Di 158px inti terbaca hanya sebagai bola oranye-merah
   menyala; retak menyusut jadi tekstur, dan di 79px hilang sama sekali.
   Yang masih terbaca di ukuran dialog adalah pendaran ungu di armor —
   pemain bisa merasa "ada yang salah", tetapi seed LOCKED TL-11 spesifik
   "inti segel retak" tidak tersampaikan, padahal dialog `ending.pre3`
   dan deduksi putri `reveal2` (panel ragu #7) bertumpu padanya. Ini
   mengonfirmasi temuan Masanis #2. Perbaikan yang diminta ke Bahlul:
   edit lokal saja (bukan gambar ulang bust) — inti diperbesar relatif
   dada, retak dibuat garis gelap tebal kontras menembus lingkaran segel,
   glow dikurangi agar retak tidak tenggelam; verifikasi ulang di 158px.
   Alternatif beat asap segel (panel ragu #7) melengkapi, tidak
   menggantikan, karena seed harus terlihat sejak panel pertama.
3. **Plume kapten — Gambar ulang ringan (edit lokal, prioritas rendah).**
   Di 158px plume ungu di belakang pauldron kiri terbaca sebagai gumpalan
   bulu/ornamen bahu yang melayang, bukan plume penanda faksi; tanpa helm
   tidak ada konteks yang membuatnya terbaca sebagai plume. Penanda faksi
   yang benar-benar bekerja adalah selempang ungu diagonal + emblem
   matahari emas, keduanya terbaca jelas — jadi ini tidak memblokir
   adegan, tetapi bila plume memang penanda identitas resmi faksi
   penyabot, bentuknya harus ditegakkan (tegak di pauldron/helm) atau
   dihapus sekalian agar tidak jadi noise. Mengonfirmasi catatan Bahlul
   `CUTSCENE-ASET.md` §5.4.
4. **Anak desa — Setuju, konsisten.** Preview sabotase memakai bust yang
   sama persis dengan `intro_v12/bust-anak-desa.png`: kuncir dua pita
   oranye, gaun teal, latar damask sama — penanda identitas utuh dari
   gerbang desa ke sandera ke resolusi. Ekspresi ceria di adegan sandera
   (temuan Masanis #4) adalah soal staging/emosi, bukan style; dari sisi
   desain tidak perlu gambar ulang.

### Putusan per aset

| Aset | Putusan | Alasan ringkas |
|---|---|---|
| `bg-bos5-ladang-lembah-embun` | Setuju | Ladang fajar sepalet; jejak slime halus |
| `bg-bos10-gerbang-akar-rawa` | Setuju | Gerbang akar + lampion, bahasa BG sama |
| `bg-bos15-pos-tol-celah` | Setuju | Pos tol + palang terbaca; senja ungu-oranye sama |
| `bg-sabotase-pos-cegatan` | Setuju | Gerobak tersegel, tenda + panji matahari emas |
| `bg-ending-halaman-kastil-gunung` | Setuju | Gunung miring + asap ungu satu bahasa dengan kastil |
| `bg-ending-halaman-kastil-tanpa-gunung` | Setuju | Pasangan konsisten varian gunung; minor coretan rune panji samar |
| `bg-ch1-gang-perumahan-siang` | Setuju | Siang bumi lebih terang itu benar konteksnya; tetap painterly, rumah teal, motor kurir + paket label kosong |
| `bg-hutan-bangun-isekai-pagi` | Setuju | God rays + desa kejauhan; jembatan bumi→isekai terbaca |
| `bg-epilog-halaman-istana-pagi` | Setuju | Paling terang/pastel di set (pagi seremonial, wajar); atap teal + panji matahari mengikat palet |
| `bg-epilog-jalan-keluar-kota` | Setuju | Papan penunjuk kosong, bukit pagi sepalet |
| `bust-heri-isekai` | Setuju | Kacamata + syal merah sama sheet keluarga isekai |
| `bust-petani` | Setuju | Topi jerami + cangkul; wajah weathered semi-realistis, masih satu keluarga |
| `bust-penjaga-peta` | Setuju | Kacamata kuningan + gulungan peta tanpa huruf terbaca |
| `bust-pandai-besi` | Setuju | Apron + palu + jelaga terbaca di 158px |
| `bust-kapten-pasukan-penyabot` | **Gambar ulang (edit plume)** | Lihat titik wajib 3; selempang + emblem sudah bekerja |
| `bust-prajurit-kerajaan` | Setuju | Versi sederhana kapten, emblem sama, ekspresi ragu terbaca, tombak tidak ditodongkan |
| `bust-putri` | Setuju | Lihat titik wajib 1 |
| `bust-clone-raja-iblis-retak` | **Gambar ulang (edit inti segel)** | Lihat titik wajib 2; siluet/tanduk/armor ungu-emas sudah sama desain Raja Iblis |
| `bust-king-slime` | Setuju (minor) | Render jelly glossy paling beda shading di set, tetapi material slime memang gel dan palet teal-ungu-emas + damask sama; cukup untuk kartu codex |
| `bust-goblin-king-grubnak` | Setuju | Mahkota akar + mantel bulu, painterly sama |
| `bust-bandit-lord-rovan` | Setuju | Mantel ungu-emas, kunci tol + segel kas terbaca |
| `bust-golem-fallback` | Setuju | Batu painterly + rune teal; fallback layak |
| `bust-penyihir-liar-fallback` | Setuju sebagai fallback | Desain topi runcing biru paling generik di set; rendering/palet masuk keluarga, tetapi bila naik jadi final perlu penanda khas agar tidak terasa stok |
| `prop-kantong-pembayaran-cap-gudang` | Setuju | Cap gudang + matahari terbaca besar di preview; tanpa teks |
| `prop-surat-perintah-dua-cap` | Setuju | Dua cap besar (teal + ungu) terbaca di ukuran preview, isi surat coretan tak terbaca — staging panel ragu #3 terpenuhi dari sisi aset |
| `ui-papan-status` | Setuju | Panel navy-emas kosong untuk teks; sekeluarga kotak dialog |

Catatan dokumen: `CUTSCENE-ASET.md` §5.6 masih menyatakan prop kantong/
surat + UI papan status "belum dibuat", padahal ketiganya sudah ada di
folder dan tampil di preview — Bahlul perbarui statusnya agar tidak
dibaca sebagai celah terbuka.

### Skor kategori style (Wowo)

| Sub-kategori | Skor | Dasar |
|---|---:|---|
| Kesatuan bahasa visual bust+BG | 88 | Satu damask/painterly/pencahayaan; gradasi semi-realistis↔anime minor |
| Palet teal-oranye-ungu-emas-krem | 90 | Konsisten termasuk varian pagi/siang |
| Penanda identitas & keterbacaan 158px | 78 | Emblem/selempang/pita oranye/kacamata terbaca; retak inti clone + plume gagal |
| Konsistensi vs sheet keluarga/istana | 87 | Putri nyambung garis istri muda; anak desa identik; Heri sama sheet |
| BG/prop satu bahasa, tanpa teks bocor | 90 | Prop dua cap/kantong terbaca tanpa teks spoiler |
| **Rata-rata kategori 4 Style §1.8** | **87** | (88+90+78+87+90)/5 = 86,6 |

**Putusan Wowo: skor style 87 (di atas gate 85, tidak ada sub-kategori
<75), tetapi BELUM lolos final** — seed LOCKED retak inti segel tidak
berfungsi di ukuran dialog, dan menurut aturan gate temuan seed/LOCKED
mengalahkan rata-rata sampai diperbaiki dan dicek ulang. Syarat lolos:
edit lokal inti `bust-clone-raja-iblis-retak` terbaca retak di 158px
(cek ulang oleh Wowo/Fufufafa). Edit plume kapten prioritas rendah,
tidak memblokir. Panel ragu terkait: #3 Setuju (aset dua cap memenuhi
staging), #7 Tolak bersyarat — teks deduksi putri hanya sah bila retak
terbaca + beat asap segel ada.

## Review Fufufafa — QC visual independen, gate 85 (2026-12-26)

Cakupan yang benar-benar diperiksa: dialog 103 panel
`CUTSCENE-DIALOG-CHAPTER.md`, 82 kunci `cutscene.*` ID+EN di locale
(775=775), 15 `previews/preview-cutscene-*.png` full-size 720×1280
(bust tampil 158px), aset `cutscene_v13/` (BG/bust/prop/UI),
`karakter_hidup/` (10 bust bumi+epilog, party, prajurit loyal,
clone), dan `concepts/karakter-baru/` (sheet bust bumi, cek
portrait/chibi vs Heri) terhadap §1.8. Preview EN tidak ada.
Catatan proses: Bahlul sedang mengedit inti clone + plume kapten dan
mereview karakter Wowo paralel saat QC ini; temuan itu dinilai pada
kondisi saat diperiksa dan ditandai **Blocked/menunggu**, bukan lolos.

### Skor 6 kategori (Fufufafa)

| # | Kategori | Bobot | Skor | Dasar ringkas |
|---|---|---:|---:|---|
| 1 | Dialog natural (ID+EN) | 20% | 86 | Suara Heri porter/resi/segel kuat ID+EN; putri tipis, `sabotase.post7` aforisme, EN `boss15.post1` "It arrived!" ambigu subjeknya |
| 2 | Anti-klise & humor | 15% | 87 | Humor mundane (bekal slime, penanda pindah, cap ganda, pos tol); tanpa klise pecah-belah/pidato heroik; reveal masih eksposisi |
| 3 | Bust–background–teks | 20% | 80 | 15/15 preview sisi+label benar; BG bos10 tanpa golem & bos15 tanpa gerobak besi/hutan tambang vs staging dialog; preview `ending-clone` Panel 2/5 masih BG gunung sebelum portal; ekspresi Heri statis untuk baris serius; anak desa ceria di adegan sandera |
| 4 | Style §1.8 | 15% | 83 | Satu bahasa damask/painterly/palet, sheet bumi beda orang, skala chibi chart benar (clone 2,2); gradasi semi-realistis↔anime, ibu warung/ibu anak muda, laser anak tetangga berbentuk pistol mainan chunky, crop `bust-prajurit-loyal` terlalu rapat (emblem tak terlihat) |
| 5 | Padding & keterbacaan | 15% | 84* | ID: 15/15 preview tidak tembus panel, terpanjang terpreview `epilog4` 139 & `sabotase.pre9` 135 muat 6 baris dengan padding aman, label "Kapten Pasukan"/"Penjaga Peta" utuh. *EN Implemented but Not Verified: tidak ada preview EN; skrining panjang dialog EN maks 137 (`sabotase.pre9`/`post3`) setara ID, tetapi itu bukan bukti visual |
| 6 | Spoiler, seed & reveal | 15% | 74 / **Blocked** | Dialog bersih dari rahasia Multiverse/target bumi, label "Raja Iblis" tidak bocor, pengulangan ucapan seed sah; tetapi retak inti clone tidak terbaca di 158px (bola oranye saja, sedang diedit Bahlul), preview `ending-clone` menampilkan gunung sebelum portal, dan kunci `*.summary` membocorkan clone/faksi penyabot bila dipakai sebagai ringkasan skip sebelum chapter dimainkan |

**Rata-rata tertimbang sementara: 82,4** (17,2+13,05+16+12,45+12,6+11,1).
**Putusan Fufufafa: BLOCKED / belum lolos gate 85** — rata-rata di
bawah 85, kategori 6 di bawah 75 sekaligus Blocked, dan padding EN
belum terverifikasi visual. Skor di atas bukan skor lolos tebakan
untuk bagian yang menunggu perbaikan/bukti.

### Temuan wajib (urut dampak)

1. **Seed inti segel clone — Blocked/menunggu edit Bahlul.**
   Full-size retak jelas; di bust dialog 158px pada
   `preview-cutscene-ending-clone.png` inti hanya bola oranye-merah
   menyala, retak hilang. `ending.pre3` + deduksi `reveal2` bertumpu
   padanya. Syarat cek ulang: retak terbaca di 158px (dan idealnya
   79px) sesudah edit inti selesai; beat asap segel melengkapi,
   tidak menggantikan.
2. **Gunung bocor di preview sebelum portal.** Varian
   `bg-ending-halaman-kastil-tanpa-gunung` sudah ada dan preview
   `ending-tiba-tanpa-gunung` (Panel 1/5) benar, tetapi
   `preview-cutscene-ending-clone.png` Panel 2/5 (`ending.pre2`,
   sebelum portal) masih memakai BG gunung miring + cincin portal
   yang sama dengan panel reveal. Bila preview ini mencerminkan
   integrasi, itu spoiler visual; bila hanya preview basi, regenerasi
   wajib agar bukti QC tidak menyesatkan. Integrasi `pre*` harus
   memakai varian tanpa gunung.
3. **Ringkasan skip berpotensi spoiler.** `cutscene.ending.summary`
   ("…hanya clone") dan `cutscene.sabotase.summary` ("Pasukan faksi
   penyabot… menyandera… teleport", 170 karakter ID=EN) membocorkan
   reveal/faksi bila ditampilkan saat pemain menekan Lewati atau di
   pemilih stage sebelum chapter selesai; 170 karakter juga risiko
   overflow bila masuk kotak dialog yang sama. Syarat: summary hanya
   sesudah chapter selesai, atau tulis versi bebas spoiler untuk
   skip. Ini temuan spoiler, menang atas rata-rata sampai jelas.
4. **BG bos10/bos15 tidak menampilkan staging dialog.** Bos10:
   gerbang akar rawa kosong, dialog `pre3` menyebut golem menutup
   semua lajur di ujung hutan kabut — golem tidak terlihat. Bos15:
   pos tol celah pegunungan, dialog menyebut ujung hutan tambang +
   gerobak besi — keduanya tidak terlihat. Sebagai penanda region
   terbaca, sebagai staging panel belum selaras; keputusan Bahlul/
   koordinator: terima sebagai region atau buat varian persis dialog.
   Identitas bos yang tampil juga belum boleh memutuskan konflik
   build vs codex (Slime Besar/Golem/Penyihir Liar vs King
   Slime/Grubnak/Rovan).
5. **Plume kapten — Blocked/menunggu edit Bahlul (tidak memblokir
   adegan).** Di 158px plume ungu terbaca gumpalan bulu di bahu;
   selempang ungu + emblem matahari emas yang bekerja sebagai
   penanda. Tegakkan bentuknya atau hapus; cek ulang sesudah edit.
6. **Padding EN belum ada bukti visual.** Buat preview EN minimal
   untuk baris terpanjang: `sabotase.pre9`/`post3` (137),
   `ending.reveal2`/`reveal6`/`boss15.post4` (134), `ending.epilog2`
   (130), `sabotase.pre7` (129), `ending.pre3` (122, +31% dari ID),
   plus label "Village Child"/"Royal Officer". Sampai itu ada,
   kategori 5 tidak bisa dinyatakan lolos penuh.
7. **Minor staging/emosi:** anak desa tersenyum lebar di panel
   sandera `sabotase.pre6` (konsisten identitas pita oranye, tetapi
   kontras ancaman kapten); bust Heri senyum statis dipakai juga
   untuk baris serius (`boss15.pre4`, epilog); laser anak tetangga
   oranye terbaca mainan dari warna/ekspresi, tetapi bentuk pistol
   + grip cukup dekat staging Ch7 di ukuran kecil — pertimbangkan
   bentuk mainan yang lebih bulat/tembus pandang. Gender anak
   tetangga tetap PROPOSED.
8. **Prajurit resolusi:** pakai `cutscene_v13/bust-prajurit-kerajaan`
   untuk `sabotase.post1` — ekspresi ragu melirik terbaca, emblem
   matahari terlihat, tombak tegak tidak ditodongkan.
   `karakter_hidup/bust-prajurit-loyal` crop wajah terlalu rapat
   dibanding bust lain, emblem tidak terlihat, ekspresi netral;
   simpan untuk konteks loyal lain, bukan panel ragu ini.
9. **Yang sudah benar dan jangan diutak-atik:** sisi Heri kiri /
   lawan kanan / narasi tengah (papan status) konsisten di 15
   preview; prop kantong cap gudang dan surat dua cap terbaca di
   inset 300px tanpa huruf/angka terbaca; papan status terbaca UI
   dengan padding aman; frasa LOCKED `ending.mid1` "aku antar
   kalian semua!" utuh ID dan padanan EN-nya; gelar "Pahlawan
   Logistik Kerajaan" berkualifikasi dan epilog tetap PROPOSED
   TL-06 (lolos review ≠ LOCKED).

Syarat naik ke cek ulang (satu siklus): edit inti clone (+plume)
selesai dan terbaca 158px, preview `ending-clone` diregenerasi
tanpa gunung, kejelasan pemakaian `*.summary`, preview EN baris
terpanjang, dan keputusan BG bos10/bos15. Portal-orang
`sabotase.post4` tetap keputusan koordinator/pengguna (panel ragu
#4), bukan diputuskan QC.

## Kolom putusan per panel ragu (7 panel ⚠ RAGU)

Isi: **Setuju** (putusan putaran kedua penulis diterima) / **Tolak** (sertakan
alternatif konkret) / **Blocked** (sebut bukti/aset/keputusan yang kurang).
Reviewer yang tidak memeriksa panelnya menulis "belum diperiksa", bukan Setuju.

| # | Kunci | Putusan penulis putaran kedua (yang dinilai) | Fufufafa | Bahlul | Wowo |
|---|---|---|---|---|---|
| 1 | `cutscene.boss10.pre4` | Pertahankan teks; syarat UI/tutorial menampilkan pinjaman teleport arena golem | Setuju bersyarat — teks/lelucon pos tol sah hanya bila UI menampilkan pinjaman blink sebelum gameplay; tanpa itu Blocked implementasi | | |
| 2 | `cutscene.boss15.pre3` | Pertahankan apa adanya; seed fair-play, bukan spoiler | Setuju — hanya "kiriman besi ditunggu", tanpa nama faksi/orang; seed fair-play | | |
| 3 | `cutscene.sabotase.pre9` | Makna dipertahankan, teks dipendekkan (sudah diterapkan), staging dua cap besar tanpa teks terbaca | Setuju — inset dua cap terbaca di preview, tanpa teks terbaca, 6 baris ID muat; EN 137 belum terverifikasi visual | | Setuju (aset prop dua cap terbaca, tanpa teks bocor) |
| 4 | `cutscene.sabotase.post4` | BLOCKER kontinuitas portal-orang; opsi (a) foreshadow + biaya terlihat direkomendasikan, keputusan koordinator/pengguna | Blocked — dukung opsi (a) foreshadow + biaya fisik terlihat (limbung `post7`, aturan anchor eksplisit); keputusan koordinator/pengguna, bukan QC | | |
| 5 | `cutscene.ending.pre2` | Pertahankan sebagai seed pengulangan; implementasi cegah tampil ganda dengan `stage.20.intro` | Setuju teks sebagai seed; Blocked implementasi — cegah tampil ganda `stage.20.intro` dan regenerasi preview Panel 2/5 dengan BG tanpa gunung | | |
| 6 | `cutscene.ending.mid1` | Dipendekkan ke dua anchor (sudah diterapkan), frasa LOCKED utuh | Setuju — frasa LOCKED "aku antar kalian semua!" utuh, dua anchor tidak memperlambat klimaks | | |
| 7 | `cutscene.ending.reveal2` | Pertahankan teks; tambah beat visual asap segel kosong sebelum deduksi putri | Tolak bersyarat / Blocked menunggu — retak inti tidak terbaca di 158px (sedang diedit Bahlul) + beat asap segel wajib; deduksi belum ditopang visual saat ini | | Tolak bersyarat: retak inti tidak terbaca di 158px, edit lokal inti + beat asap wajib |

## Ringkasan putusan akhir (diisi setelah tiga reviewer selesai)

| Reviewer | Cakupan chapter | Rata-rata tertimbang | Kategori < 75 / Blocked | Putusan |
|---|---|---|---|---|
| Fufufafa | Seluruh paket: dialog 103 panel, locale cutscene.* ID+EN, 15 preview, cutscene_v13 + karakter_hidup + karakter-baru; cek ulang satu siklus sesudah perbaikan | 82,4 → **85,4** (cek ulang) | Tidak ada <75/Blocked pada aset/teks/preview; integrasi kode (summary_skip di Lewati, auto-fit Godot, tampil-ganda stage.20) Implemented but Not Verified | **Lolos gate 85 (tipis) untuk naskah+aset+preview** — lihat bagian "Cek ulang Fufufafa" di akhir dokumen |
| Bahlul | | | | |
| Wowo | Aset cutscene v13 + 15 preview (kategori 4 Style §1.8) | 87 (kategori style saja) | Penanda identitas 78; seed retak inti clone gagal di 158px | Belum lolos final sampai edit inti clone dicek ulang |

Gate keseluruhan lolos hanya bila ketiga reviewer lolos (rata-rata ≥ 85,
tanpa kategori < 75, tanpa Blocked) pada cakupan yang sama. Bila satu reviewer
menemukan spoiler bocor / LOCKED berubah / overflow, temuan itu menang atas
rata-rata reviewer lain sampai diperbaiki dan dicek ulang oleh penemunya.
Maksimal dua siklus perbaikan per putaran; sisa temuan sesudah itu naik ke
koordinator/pengguna sebagai keputusan, bukan looping tanpa batas.

## Lampiran: Verifikasi padding EN programatis (Masanis, 2026-12-26)

Metode: hitung panjang karakter semua kunci `cutscene.*` di
`data/locales/id.json` vs `data/locales/en.json` (82 kunci cutscene,
775=775 total, tidak ada kunci hilang di salah satu sisi). Kriteria flag:
EN > 140 karakter **atau** EN > 20% lebih panjang dari ID. Ini skrining
programatis, bukan bukti visual: lebar piksel per karakter berbeda antar
bahasa/font, jadi baris ter-flag wajib dicek Ganjar/Fufufafa di kotak
dialog portrait ukuran nyata (preview EN belum ada). Locale tidak diubah.

Hasil: 13 dari 82 baris ter-flag (4 baris EN > 140; 9 baris EN > 20%
lebih panjang). Median panjang EN 91,5 vs ID 89 karakter — EN umumnya
hanya sedikit lebih panjang; risiko terkonsentrasi di baris berikut.

### Risiko nyata di kotak dialog (prioritas cek visual)

| Kunci | ID | EN | Selisih | Kriteria |
|---|---:|---:|---:|---|
| `cutscene.ending.reveal2` | 130 | 152 | +22 (+16,9%) | >140 — EN terpanjang di dialog |
| `cutscene.ending.epilog2` | 134 | 147 | +13 (+9,7%) | >140 |
| `cutscene.sabotase.pre7` | 129 | 143 | +14 (+10,9%) | >140 |
| `cutscene.sabotase.post4` | 111 | 138 | +27 (+24,3%) | >20%, dan nyaris 140 |
| `cutscene.ending.pre3` | 93 | 122 | +29 (+31,2%) | >20% (rasio dialog terbesar) |
| `cutscene.boss15.pre2` | 72 | 93 | +21 (+29,2%) | >20%, absolut masih pendek |

### Ter-flag tapi bukan risiko kotak dialog (konteks berbeda)

| Kunci | ID | EN | Catatan |
|---|---:|---:|---|
| `cutscene.sabotase.summary` | 170 | 170 | >140 tetapi sama panjang ID=EN; teks ringkasan stage, bukan baris dialog — cek di kartu ringkasannya, bukan kotak dialog |
| `cutscene.sabotase.title` | 38 | 47 | +23,7%, absolut pendek; judul stage |
| `cutscene.ending.title` | 28 | 34 | +21,4%, absolut pendek; judul stage |
| `cutscene.sabotase.pre8` | 13 | 24 | +84,6% dari basis sangat pendek; absolut aman |
| `cutscene.speaker.anak_desa` | 9 | 13 | Label pembicara, bukan isi dialog |
| `cutscene.speaker.narasi` | 8 | 11 | Label pembicara |
| `cutscene.speaker.putri` | 5 | 8 | Label pembicara |

### Watchlist (tidak ter-flag, EN 125–140 — ikut dicek bila preview EN dibuat)

`cutscene.sabotase.post3` (137), `cutscene.sabotase.pre9` (137),
`cutscene.ending.summary` (135), `cutscene.boss15.post4` (134),
`cutscene.ending.reveal6` (134), `cutscene.sabotase.pre1` (132,
+18,9% — nyaris kriteria rasio), `cutscene.ending.pre5` (129),
`cutscene.ending.reveal5` (128), `cutscene.ending.epilog4` (126).

Per chapter: boss5 0 flag (maks EN 95), boss10 0 flag (maks EN 110),
boss15 1, ending 4, sabotase 5, speaker 3 (label saja). Kesimpulan:
padding EN **Implemented but Not Verified** secara visual; enam baris
dialog di tabel pertama adalah daftar cek wajib Ganjar/Fufufafa sebelum
gate padding dinyatakan lolos. Bila ada yang overflow, pemendekan EN
adalah keputusan koordinator (teks ID tidak ikut diubah tanpa alasan).

### Tindak lanjut: pemendekan 4 baris EN (Masanis, 2026-12-26)

Atas redistribusi + persetujuan koordinator, empat baris dialog EN
terpanjang dipendekkan di `data/locales/en.json` saja (ID, aset, dan
`main.gd` tidak diubah); makna dan frasa penting dipertahankan:

| Kunci | EN sebelum → sesudah | Teks EN baru |
|---|---:|---|
| `cutscene.ending.reveal2` | 152 → 134 | "Its seal core was a copy. Cracked from the start, pattern repeating... This wasn't the Demon King — a clone left to lead the invasion." |
| `cutscene.ending.epilog2` | 147 → 130 | "Thank you. Title yes, exclusive contract no. If I deliver only for the palace, who delivers to the village at the end of the road?" |
| `cutscene.sabotase.pre7` | 143 → 129 | "I did. But it goes through procedure first, okay? Captain, royal orders always have sequential numbers and one seal, bottom left." |
| `cutscene.sabotase.post4` | 138 → 122 | "Ma'am, hold your child tight. Destination: the village gate, where I first delivered a package. I know that road by heart." |

Frasa yang dijaga utuh: inti segel salinan/retak sejak awal/pola
berulang/bukan Raja Iblis/clone pemimpin invasi; gelar diterima,
kontrak eksklusif ditolak, "village at the end of the road"; prosedur
dulu, nomor urut, satu cap di kiri bawah; pegang anak erat, gerbang
desa tujuan pengantaran pertama, hafal jalannya. Sesudah perubahan,
tidak ada lagi baris dialog `cutscene.*` EN > 140 karakter (satu-satunya
yang masih >140 adalah `cutscene.sabotase.summary` 170, teks ringkasan
stage ID=EN, di luar cakupan pemendekan ini). Verifikasi:
`python3 tools/validate_locales.py` → VALID (id=775 en=775 kunci,
placeholder cocok, 220 `*_key` resolve). Ini bukti programatis panjang
karakter, bukan bukti visual — padding EN tetap **Implemented but Not
Verified** sampai dicek di kotak dialog portrait ukuran nyata.

## Review Bahlul — Konsistensi visual karakter baru Wowo §1.8 (2026-12-26)

Reviewer: Bahlul (independen atas aset Wowo; aset cutscene pembanding
adalah karya saya sendiri dan ikut dikritik). Cakupan **hanya** konsistensi
visual: `concepts/karakter-baru/` (8 portrait + 3 sheet cek) +
`assets/karakter_hidup/` (8 chibi + idle strip, 8 bust karakter baru,
10 bust bumi intro/epilog). Dialog, padding teks, dan 7 panel ragu
**belum diperiksa** di bagian ini — kolom Bahlul di tabel panel ragu
sengaja tidak diisi dari review ini. Bukti yang dilihat: sheet keluarga
`concepts/portrait-keluarga-cek-bumi-isekai.png`, kedua sheet cek
berdampingan Heri, sheet cek bust bumi, montage bust Wowo berdampingan
bust cutscene (`assets/cutscene_v13/`) dan bust desa
(`assets/intro_v12/`), plus pengukuran file (dimensi, bbox alpha,
diff antarframe idle). Aset Wowo tidak diubah. Gate style: ≥85 Setuju,
<85 Gambar ulang.

### Putusan ringkas

**Belum satu bahasa style penuh — tapi jauh lebih dekat daripada set
sebelum redraw.** Portrait/bust mayoritas sudah satu keluarga sheet
(damask teal, filigree emas, rim light hangat, palet
teal-oranye-ungu-emas-krem, painterly anime). Yang masih terasa
tempelan ada di tiga tempat: (1) **chibi yang bukan chibi** — Bram,
Perwira Penyabot, dan terutama Clone adalah figur dewasa detail yang
diperkecil, bukan proporsi chibi Heri; (2) **wajah pria paruh baya
semi-realistis** di bust bumi (Pelanggan, Pengunjung 2, Pedagang) —
pola yang sama dengan raja/pemimpin sebelum redraw; (3) **dua desain
untuk orang yang sama** antara set Wowo dan bust cutscene saya
(Grubnak, Rovan, perwira/kapten penyabot, prajurit) — dipakai
bergantian antar-panel, ini tempelan orang berbeda, bukan sekadar
beda style. Skor style set karakter baru **82,3** (rata-rata 8),
bust bumi **84,8** (rata-rata 10): keduanya **di bawah gate 85,
belum lolos §1.8 sebagai set**, meski Laras/Taji dan mayoritas bust
bumi lolos per karakter.

### Karakter baru: portrait + chibi + bust + idle

| Karakter | Skor style | Putusan | Alasan spesifik |
|---|---:|---|---|
| Laras (healer) | **89** | **Setuju** | Paling sekeluarga sheet: sanggul kepang, jubah krem-teal, lentera + botol ramuan + bros matahari sama di portrait/chibi/bust, proporsi chibi kepala besar mengikuti Heri, skala 1,0 terbaca. Minor: lentera terpotong di bust (bros yang jadi penanda di sana, cukup). |
| Taji (scout) | **88** | **Setuju** | Rambut teal acak + jepit bulu oranye + tudung teal + busur/tabeng peta konsisten tiga render, chibi proporsional, 0,95 terbaca lebih kecil dari Heri. Rambut teal divergensi palet, tapi berfungsi penanda scout — jangan tambah karakter rambut teal lain tanpa alasan. |
| Bram (heavy) | 81 | **Gambar ulang chibi saja** | Portrait+bust setuju (jenggot, luka pipi, plate baja-teal, perisai matahari, palu). Chibi-nya kepala kecil badan armor dewasa dipendekkan — dwarf realistis, bukan chibi Heri (diakui Wowo). Gambar ulang chibi: kepala diperbesar rasio Heri, badan dipadatkan, semua penanda dipertahankan. |
| Prajurit loyal | 82 | **Gambar ulang bust (crop ulang cukup)** | Desain portrait/chibi bagus: helm kettle, lambang matahari emas dada terbaca di chibi, proporsi chibi benar. Tapi bust crop terlalu rapat (kepala memenuhi frame, lambang matahari — penanda loyal vs penyabot — hilang total). Crop ulang bust sejajar bust lain. Catatan identitas: prajurit ini perempuan muda, bust cutscene `bust-prajurit-kerajaan` laki-laki muda — dua orang berbeda untuk peran yang sama, wajib dipilih satu (lihat duplikasi di bawah). |
| Perwira penyabot | 79 | **Gambar ulang chibi** | Penanda desain benar dan penting: pin mawar ungu, tanpa lambang matahari, ledger+stempel — kontras loyal/penyabot terbaca. Tapi wajah portrait/bust semi-realistis tua dengan seringai penjahat (mendekati karikatur yang dilarang checklist sabotase), dan chibi-nya miniatur dewasa berkepala kecil, bukan chibi Heri. Gambar ulang chibi proporsi Heri + anime-kan wajah; pertahankan pin mawar/ledger. |
| Grubnak (bos 10) | 83 | **Gambar ulang portrait+bust (latar)** | Desain karakter kuat dan konsisten portrait↔chibi↔bust: goblin gemuk, mahkota akar-tulang, jubah tambal ungu-oranye, paha ayam. Yang melenceng: latar portrait/bust suasana rawa, bukan damask teal panel lain (diakui Wowo), dan render lebih gritty/detail dari keluarga. Samakan latar damask; karakter tidak perlu didesain ulang. Bust cutscene saya (`bust-goblin-king-grubnak`: lebih ramping, kerah bulu, tanpa paha ayam) adalah Grubnak lain — pilih satu. |
| Rovan (bos 15) | 80 | **Gambar ulang portrait+bust (latar) + mata chibi** | Versi Wowo (petugas tol: kumis tipis, jas teal pudar, lonceng+pad resi+stempel) konsisten tiga render dan lebih masuk akal untuk dialog pos tol daripada bust cutscene saya (`bust-bandit-lord-rovan`: jubah ungu bandit, jenggot — orang lain). Tapi latar portrait/bust pemandangan celah, bukan damask; wajah semi-realistis; chibi mata menyipit permanen seperti mengedip terus. Samakan latar, buka mata chibi. Keputusan identitas bos 15 (petugas tol vs bandit lord) tetap milik koordinator/pengguna — review ini merekomendasikan versi petugas tol karena penandanya nyambung bukti resi/cap gudang. |
| Clone Raja Iblis (bos 20) | 76 | **Gambar ulang chibi + tegaskan retak** | Paling jauh dari §1.8. Chibi bukan chibi: figur dewasa sangat detail berkepala kecil di skala 2,2 — berdampingan Heri terbaca boss game dark-fantasy lain, bukan sprite sekeluarga. Identitas portrait↔chibi juga beda: portrait/bust tanduk krem besar melengkung + inti oranye, chibi tanduk ungu gelap + rambut ungu jabrik + inti merah lava. Dan inti segel portrait/bust terbaca bola oranye utuh — retaknya nyaris tak terlihat di ukuran bust (menguatkan temuan Masanis panel ragu #7; bust cutscene saya retak+petir ungunya lebih terbaca, tapi itu pun belum cukup tegas). Gambar ulang chibi proporsi chibi boss (kepala besar, detail disederhanakan, tanduk krem sama portrait), retak inti dibuat tegas di semua render. |

### Skala chibi vs Heri (terukur)

Tinggi file persis chart dengan Heri=600px (Laras 600, Taji 570,
Bram 690, Prajurit 600, Penyabot 588, Grubnak 780, Rovan 630,
Clone 1320) — klaim Wowo benar di level file. **Tapi tinggi file
termasuk properti**: ujung tombak prajurit, kepala palu Bram,
mahkota Grubnak, tanduk Clone. Akibatnya skala *badan* di bawah
angka chart: badan Prajurit terbaca lebih kecil dari Heri meski
label 1,0, dan Bram 1,15 sebagian dimakan palu. Di sheet cek ini
masih terbaca wajar, tapi integrasi jangan memakai tinggi file
mentah sebagai tinggi badan — atur skala dari badan, properti
boleh menjulang. Cacat teknis semua chibi baru: **padding bbox
alpha 0px di semua sisi** (konten menempel tepi file), melanggar
standar 8px hasil redraw monster/karakter — risiko terpotong di
atlas/filter. Ini fix re-pad, bukan gambar ulang. Semi-alpha tepi
1,2–2,6% bersih (tidak ada fringe glow bermasalah).

Idle strip: terverifikasi prosedural sesuai klaim — 4 frame per
karakter, diff alpha antarframe nyata (frame napas terbesar,
hembus terkecil), kanvas +40px dari sprite dasar. Tidak ada kedip
baru; itu spesifikasi kode, bukan cacat aset. Strip tidak
memperbaiki proporsi: idle Bram/Penyabot/Clone tetap figur dewasa
yang bernapas.

### Bust bumi intro + epilog vs bust desa

Framing bust bumi (620×620, dada ke atas) justru **lebih konsisten**
daripada bust desa acuan yang ada (wanita/anak desa 1024×1024
sepinggang, kakak bumi 620×620 crop wajah rapat) — ketidakseragaman
crop itu warisan set intro, bukan kesalahan Wowo; samakan crop
desa saat integrasi, bukan bust bumi yang diubah mengikuti yang
paling rapat. Damask+bingkai+rim light satu keluarga di semua bust
bumi. Yang terbelah lagi-lagi umur: perempuan/anak anime bersih,
pria paruh baya semi-realistis.

| Bust | Skor style | Putusan | Alasan spesifik |
|---|---:|---|---|
| Pelanggan | 78 | **Gambar ulang** | Wajah pria paruh baya paling realistis/karikatur sedih di set; berdampingan kakak/wanita desa terbaca tempelan. Anime-kan wajah, pertahankan kaus krem + paket karton + ragu. |
| Pengunjung warung 1 | **87** | **Setuju** | Hoodie oranye, berbisik, anime sekeluarga; beda orang jelas dari Pengunjung 2. |
| Pengunjung warung 2 | 79 | **Gambar ulang** | Topi teal+kemeja kotak+isyarat hush benar, tapi wajah tua gritty realistis — pasangan masalah Pelanggan. Anime-kan, pertahankan penanda. |
| Ibu warung | **85** | **Setuju (catatan)** | Sanggul+celemek teal+teko membedakan dari wanita desa. Catatan: terbaca seumuran kakak, bukan ibu warung; diterima karena penanda kuat, jangan dipakai ulang sebagai wanita desa. |
| Keponakan | **90** | **Setuju** | Crop portrait keluarga: wajah identik, kuncir dua pita oranye + truk mainan; kemiripan anak desa terbaca, kostum bumi membedakan (§1.9 bekerja). |
| Kakak ipar | **88** | **Setuju** | Crop portrait keluarga, polo teal, satu bahasa sheet. |
| Pedagang mencurigakan | 83 | **Gambar ulang ringan** | Benar bukan karikatur penjahat (pria biasa, mata melirik) — itu yang diminta checklist Ch5. Wajahnya saja yang semi-realistis dibanding keluarga; anime-kan tanpa mengubah ekspresi/perilaku. |
| Anak tetangga | 84 | **Gambar ulang prop** | Anak laki-laki rambut acak+kaus oranye benar dibedakan dari anak desa/keponakan, style anime sekeluarga. Yang bermasalah staging: pistol laser oranye berbentuk pistol sungguhan + berkas merah mengarah keluar frame terlalu dekat bahasa visual penembakan Ch7 (checklist Ch6). Gambar ulang prop jadi mainan chunky yang jelas mainan (mis. bentuk blaster gemuk/transparan, tanpa berkas mengarah ke penonton), ekspresi diturunkan dari tawa manik. Gender laki-laki statusnya PROPOSED — putusan ini tidak menguncinya. |
| Ibu anak | **86** | **Setuju (catatan)** | Ekor kuda rendah+daster teal, beda orang dari ibu warung/wanita desa. Catatan sama: terbaca muda untuk ibu; gestur tangan terbuka besar sedikit janggal tapi terbaca memanggil. |
| Perwira kerajaan epilog | **88** | **Setuju** | Kontras terhadap perwira penyabot bekerja persis seperti dirancang: lambang matahari emas besar berpendar, epaulet emas, gulungan kontrak, tanpa ungu/pin mawar, wajah lebih muda bersih. Ini bukti sistem penanda loyal/penyabot bisa dibaca tanpa label — pertahankan, dan jadikan alasan bust prajurit loyal wajib menampilkan lambangnya. |

### Duplikasi desain Wowo vs cutscene (wajib diputuskan sebelum integrasi)

Lima peran punya dua desain berbeda di repo: Grubnak, Rovan,
Clone (mirip tapi retak/inti beda), perwira penyabot vs kapten
pasukan penyabot (bust cutscene saya malah memakai lambang matahari
+ selempang ungu — mengaburkan penanda loyal/penyabot yang justru
benar di versi Wowo), prajurit loyal vs prajurit kerajaan.
Rekomendasi Bahlul: **satu desain per peran**, yang kalah
diarsipkan ke rejected, tidak dipakai bergantian antar-panel.
Untuk perwira/prajurit saya merekomendasikan desain Wowo (sistem
penanda matahari vs mawar ungu konsisten sampai epilog); untuk
Rovan versi petugas tol Wowo; Grubnak versi Wowo sesudah latar
disamakan; Clone perlu satu versi retak tegas. Ini rekomendasi
reviewer, bukan keputusan canon — koordinator/pengguna yang
mengunci, apalagi identitas bos 10/15 menyentuh konflik
build vs codex yang masih terbuka.

### Skor kategori style §1.8 (rubrik cross-review, cakupan review ini)

Style §1.8: **82** (karakter baru 82,3; bust bumi 84,8; duplikasi
desain dan chibi bukan-chibi menahan di bawah gate). Kategori lain
rubrik (dialog, anti-klise, bust–background–teks per panel,
padding, spoiler) **belum diperiksa** di bagian ini — bukan 0,
bukan tebakan. Putusan Bahlul untuk cakupan visual karakter baru:
**Tidak lolos gate 85 sebagai set**; yang Setuju per karakter di
atas boleh lanjut integrasi, yang Gambar ulang masuk siklus
perbaikan (maksimal dua siklus sesuai aturan dokumen ini).

## Cek ulang Bahlul — tindak lanjut Wowo atas review di atas (2026-12-26)

Reviewer: Bahlul, atas perbaikan Wowo (`docs/KARAKTER-HIDUP.md` §7).
Bukti yang benar-benar dilihat: sheet
`concepts/karakter-baru/cek-tindak-lanjut-bahlul.png`, aset individual
full-size, render ulang bust di 158px + 79px (ukuran dialog), dan
pengukuran alpha bbox sendiri atas 8 chibi dasar + frame idle.
Aset Wowo tidak diubah. Gate per item: ≥85 Setuju, <85 Gambar ulang.

### Putusan per item

| Item temuan awal | Skor baru | Putusan | Alasan spesifik |
|---|---:|---|---|
| Chibi Bram (81) | **88** | **Setuju** | Sekarang benar chibi kepala besar proporsi Heri; jenggot, luka pipi, plate baja-teal, perisai matahari emas, palu semua dipertahankan dan terbaca. Catatan minor: selempang ungu berpotensi dibaca penanda penyabot, tetapi perisai matahari dominan — tidak memblokir. |
| Chibi perwira penyabot (79) | **84** (karakter); chibi sendiri 89 | **Setuju untuk chibi; Gambar ulang ringan bust/portrait** | Chibi tuntas: kepala besar, wajah anime bersih senyum sopan (bukan karikatur), pin mawar ungu + ledger + stempel + kunci terbaca, tanpa lambang matahari. Yang belum dikerjakan Wowo: bust/portrait perwira masih wajah semi-realistis tua dengan seringai penjahat versi lama — sekarang justru lebih jauh dari chibi-nya (beda umur/render). Temuan awal saya mencakup "anime-kan wajah", jadi karakter belum tuntas sampai bust/portrait menyusul. |
| Chibi clone + retak inti (76) | **86** | **Setuju chibi+portrait; Gambar ulang ringan crop bust** | Chibi tuntas dan kuat: proporsi chibi boss kepala besar, tanduk krem melengkung sama portrait, mahkota emas, armor ungu-emas sederhana, retak gelap diagonal membelah inti oranye terbaca jelas. Retak portrait terbaca, meski garis prosedural hitam bertitik + ring merah terasa tempelan di atas render painterly (diterima, bukan ideal). Bust clone: inti terpotong di tepi bawah frame, retak hanya samar di 158px dan hilang di 79px — seed panel dialog belum aman dari bust ini. Perbaikan cukup crop ulang bust agar inti utuh masuk frame, bukan gambar ulang karakter. |
| Bust prajurit loyal (82) | **88** | **Setuju** | Framing sejajar bust lain, lambang matahari emas dada terlihat penuh dan terbaca di 158px maupun 79px; helm kettle + tombak tegak dipertahankan. Sistem penanda loyal vs penyabot sekarang bekerja di bust. |
| Latar Grubnak portrait+bust (83) | **87** | **Setuju** | Damask teal + filigree emas sama panel lain; mahkota akar-tulang, jubah tambal ungu-oranye, paha ayam dipertahankan. Catatan minor: bust crop kepala sangat rapat dan paha ayam terpotong di sudut bawah — penanda mahkota/taring tetap terbaca, diterima. |
| Latar Rovan portrait+bust + mata chibi (80) | **85** | **Setuju (catatan)** | Latar damask tuntas; chibi Rovan kedua mata terbuka normal, lonceng + pad resi + stempel terbaca, tidak lagi mengedip permanen. Catatan: wajah bust/portrait tetap semi-realistis licik menyipit dan terbaca lebih tua dari chibi-nya yang muda-ceria — gradasi yang sama dengan NPC dewasa lain, diterima di batas gate; jangan tambah divergensi. |
| Bust pelanggan (78) | **86** | **Setuju** | Wajah anime painterly sekeluarga sheet; kaus krem + paket karton + ekspresi ragu dipertahankan, karikatur sedih realistis hilang. Shading telinga/hidung masih paling detail di set bumi, tetapi sudah satu bahasa. |
| Bust pengunjung warung 2 (79) | **86** | **Setuju** | Topi teal + kemeja kotak + isyarat hush dipertahankan; wajah anime, umur terbaca dari topi/ekspresi. Beda orang jelas dari Pengunjung 1 (hoodie oranye). |
| Bust pedagang mencurigakan (83) | **87** | **Setuju** | Wajah anime bersih, mata melirik + selempang + gagang gerobak dipertahankan; tetap pria biasa, bukan karikatur penjahat — sesuai checklist Ch5. |
| Prop anak tetangga (84) | **89** | **Setuju** | Mainan chunky transparan teal-oranye (tangki bulat bening, nozzle bulat besar, tanpa pelatuk/laras), dipegang rendah menyamping, tanpa berkas/titik merah, ekspresi senyum lembut. Tidak lagi dekat bahasa visual penembakan Ch7. Gender laki-laki tetap PROPOSED, putusan ini tidak menguncinya. |
| Padding bbox chibi 0px | — | **Setuju (catatan teknis 1px)** | Terukur sendiri: 8/8 chibi dasar padding alpha tepat 8px semua sisi, tinggi konten persis chart Heri=600 (Laras 600, Taji 570, Bram 690, Prajurit 600, Penyabot 588, Grubnak 780, Rovan 630, Clone 1320). Catatan: klaim idle "bbox ≥8px" tidak persis — `chibi-party-heavy-bram_idle2` dan `chibi-bos15-rovan_idle2` pad bawah 7px (strip-nya juga 7px). Risiko praktis nyaris nol, tetapi re-pad 1px agar klaim dan file cocok; bukan gambar ulang. Integrasi tetap pakai tinggi konten, bukan tinggi file. |

### Skor style set terbaru

Karakter baru (8, skor tak berubah untuk Laras 89/Taji 88):
89+88+88+88+84+87+85+86 = **86,9** (dari 82,3).
Bust bumi (10, skor tak berubah untuk yang sudah Setuju):
86+87+86+85+90+88+87+89+86+88 = **87,2** (dari 84,8).

Kategori 4 Style §1.8 cakupan review ini: **82 → 86** — rata-rata
kedua set di atas gate, ditahan 1 poin oleh dua sisa nyata:
bust/portrait perwira penyabot versi lama dan crop bust clone,
plus duplikasi desain Wowo vs bust cutscene (Grubnak/Rovan/Clone/
perwira/prajurit) yang **belum diputuskan** dan tetap milik
koordinator/pengguna sebelum integrasi.

**Putusan cek ulang Bahlul: Lolos gate style 85 sebagai set aset**
(86,9 / 87,2, tidak ada karakter <75), dengan dua perbaikan ringan
tersisa yang tidak memblokir set tetapi memblokir pemakaian
spesifiknya: (1) bust clone jangan dipakai di panel dialog sebelum
crop-nya memuat inti retak utuh terbaca di 158px; (2) bust/portrait
perwira penyabot di-anime-kan menyusul chibi-nya sebelum dipakai
berdampingan bust loyal/epilog. Kategori rubrik lain (dialog,
padding teks, spoiler panel, 7 panel ragu) tetap belum diperiksa
Bahlul di bagian ini.

## Cek ulang Fufufafa — satu siklus sesudah perbaikan (2026-12-26)

Cakupan cek ulang: hanya temuan yang memblokir/menahan skor pada review
Fufufafa pertama + aset gambar ulang terkait, dinilai ulang ke 6 kategori
rubrik yang sama. Bukti yang benar-benar dilihat: bust clone dirender
158px ukuran asli (+ perbesaran nearest ×3 dari render 158px itu, bukan
dari file penuh), `previews/preview-cutscene-ending-clone.png` full-size
720×1280 (SHA-256 `0c63dc3f1c08fca4…`), sheet chibi Bram/perwira/clone +
bust prajurit loyal + bust/portrait Grubnak/Rovan, sheet 10 bust bumi,
locale ID+EN (`tools/validate_locales.py` = VALID, 780=780), dan 6 panel
EN dirender ulang dengan layout persis `tools/make_preview_cutscene_v13.py`
(kotak 24,856–696,1216; bust 158px; lebar teks aman 438px; auto-fit
33→31→29→27) ke folder sementara QC — aset/dialog tidak diubah.

### Hasil per temuan wajib

1. **Inti segel clone — LULOS di 158px.** `cutscene_v13/bust-clone-raja-iblis-retak.png`
   kini inti oranye besar dengan retak hitam bercabang menembus lingkaran
   segel; retaknya terbaca pada render 158px ukuran asli dan di bust
   preview ending-clone, bukan hanya di file 640px. Seed LOCKED TL-11
   berfungsi; deduksi `ending.reveal2` (panel ragu #7) kini ditopang
   visual (retak + pengulangan ucapan; `seal_smoke.png` ada sebagai beat
   pelengkap). Catatan duplikasi: `karakter_hidup/bust-bos20-clone-raja-iblis.png`
   retaknya juga terbaca, tetapi intinya **terpotong tepi bawah frame** —
   jangan pakai versi itu untuk panel dialog; satu sumber per karakter
   tetap keputusan koordinator.
2. **Preview ending-clone tanpa gunung — LULOS.** Panel 2/5
   (`ending.pre2`, sebelum portal) kini memakai
   `bg-ending-halaman-kastil-tanpa-gunung`: tidak ada gunung miring/cincin
   portal; pegunungan jauh di latar adalah latar kastil biasa, tidak
   membocorkan portal gunung. Label tetap "Raja Iblis", pengulangan
   "Antar paketmu ke neraka!" utuh. Panel ragu #5: Setuju teks+preview;
   cegah tampil ganda `stage.20.intro` tetap syarat integrasi kode.
3. **`summary_skip` bebas spoiler + aturan pakai — LULOS (teks+aturan),
   kode Implemented but Not Verified.** 5 pasang `cutscene.*.summary_skip`
   ID+EN ada (117–136 ID / 122–134 EN karakter); pindaian kata spoiler
   (clone, penyabot/saboteur, sandera/hostage, teleport, portal,
   gunung/mountain, dibayar/paid, bukti/proof, palsu/forged, blink,
   golem) = 0 hit di kesepuluh baris; isinya hanya premis awal chapter.
   Aturan pakai tertulis mengikat di `CUTSCENE-DIALOG-CHAPTER.md` §D +
   `CUTSCENE-HANDOFF-GANJAR.md`: `summary` penuh hanya sesudah chapter
   selesai, Lewati/pemilih stage wajib `summary_skip`, status tidak
   diketahui → default `summary_skip`. `scripts/main.gd` belum merujuk
   kunci `cutscene.*` sama sekali, jadi pemilihan kunci di kode belum
   terbukti — itu pekerjaan integrasi Ganjar + smoke, bukan lagi temuan
   spoiler pada teks/aturan.
4. **Karakter gambar ulang — LULOS sebagai set, minor tersisa.**
   Chibi Bram/perwira penyabot/clone kini proporsi chibi kepala besar
   mengikuti Heri (bukan figur dewasa diperkecil); penanda utuh (perisai
   matahari+palu Bram, ledger+stempel perwira, tanduk krem + retak inti
   hitam diagonal terbaca di chibi clone); padding bbox alpha 8px semua
   sisi terverifikasi programatis. Bust prajurit loyal kini crop sejajar
   bust lain dan lambang matahari emas di dada terlihat jelas — kontras
   loyal/penyabot terbaca (panel ragu sabotase.post1 kini punya dua
   kandidat sah; tetap pilih satu). Bust+portrait Grubnak/Rovan kini
   latar damask teal sekeluarga panel lain. Bust bumi: pelanggan/
   pengunjung 2/pedagang sudah anime sekeluarga (pelanggan masih paling
   tua, wajar perannya), mainan anak tetangga kini blaster chunky
   transparan tanpa berkas merah — tidak lagi meniru staging Ch7.
   Plume kapten hilang/bersih; selempang ungu + emblem matahari terbaca
   di 158px. Minor: Rovan bust/portrait menyipit satu mata permanen
   (terbaca wink, bukan cacat style); duplikasi desain Grubnak/Rovan/
   clone/prajurit antar-folder belum diputuskan satu sumber.
5. **Padding EN baris terpanjang — LULOS di layout preview, wajib
   auto-fit di Godot.** Dialog EN terpanjang kini 137 karakter
   (`sabotase.pre9`/`post3`); tidak ada dialog EN >140. Render visual
   6 panel EN (`sabotase.pre9`, `sabotase.post3`, `ending.reveal2` 134,
   `boss15.post4` 134, `ending.pre3` 122, `sabotase.pre7` 129) semua
   muat: baris 137/134 = 6 baris font 31px, batas bawah teks y=1132 ≤
   1138, padding kiri/kanan aman, tidak menabrak bust/label/tombol
   (dicek visual full-size untuk `pre9` + `reveal2`). Pindaian
   programatis semua dialog `cutscene.*` ID+EN dengan wrap 438px:
   terburuk ID `ending.epilog4` 139 dan EN `sabotase.pre9/post3` 137,
   sama-sama 6 baris/31px/y=1132 — tidak ada overflow. Margin bawah
   hanya 6px dari batas dan font 33px akan tembus, jadi auto-fit
   33→31→29→27 + label nama adalah syarat integrasi, bukan opsional;
   bukti ini layout preview, bukan screenshot Godot/HP fisik.

### Skor ulang 6 kategori (Fufufafa, cek ulang)

| # | Kategori | Bobot | Skor lama → baru | Dasar perubahan |
|---|---|---:|---:|---|
| 1 | Dialog natural (ID+EN) | 20% | 86 → **86** | Dialog tidak berubah; EN terpanjang hasil pemendekan tetap natural (`reveal2`/`pre9` dibaca ulang di render EN) |
| 2 | Anti-klise & humor | 15% | 87 → **87** | Tidak berubah |
| 3 | Bust–background–teks | 20% | 80 → **83** | BG ending pre-portal benar, plume bersih, emblem prajurit loyal terlihat, latar Grubnak/Rovan damask; sisa: BG bos10 tanpa golem & bos15 tanpa gerobak besi/hutan tambang vs staging dialog, ekspresi Heri statis, anak desa ceria di adegan sandera, duplikasi bust antar-folder |
| 4 | Style §1.8 | 15% | 83 → **86** | Chibi Bram/perwira/clone benar proporsinya, bust bumi anime, mainan chunky, damask konsisten; sisa: gradasi semi-realistis minor, wink Rovan, inti bust clone versi karakter_hidup terpotong |
| 5 | Padding & keterbacaan | 15% | 84* → **86** | EN kini terverifikasi render visual+programatis (6 panel, terpanjang 137); margin bawah tipis + auto-fit wajib di Godot menahan skor |
| 6 | Spoiler, seed & reveal | 15% | 74/Blocked → **85** | Retak inti terbaca 158px, preview pre-portal tanpa gunung, `summary_skip` 0 kata spoiler + aturan pakai mengikat; sisa: pemilihan kunci summary di kode belum terintegrasi/terbukti smoke |

**Rata-rata tertimbang: 85,4** (17,2 + 13,05 + 16,6 + 12,9 + 12,9 + 12,75).
Tidak ada kategori <75, tidak ada Blocked pada cakupan aset/teks/preview.

**Putusan cek ulang Fufufafa: LOLOS gate 85 (tipis) untuk paket
naskah+aset+preview.** Lolos ini **bukan** klaim integrasi: cutscene belum
masuk `scripts/main.gd`, jadi tampil-ganda `ending.pre2`/`stage.20.intro`,
pemilihan `summary_skip` saat Lewati, auto-fit font di Godot, dan uji HP
fisik tetap **Implemented but Not Verified** sampai integrasi Ganjar +
smoke + screenshot portrait ID/EN membuktikannya. Keputusan yang tetap
milik koordinator/pengguna (bukan QC): identitas bos 5/10/15 + BG
bos10/bos15 persis dialog atau region, portal-orang `sabotase.post4`
(panel ragu #4, tetap Blocked keputusan), satu sumber bust per karakter,
epilog TL-06 tetap PROPOSED (lolos review ≠ LOCKED). Panel ragu #7 kini
Setuju (retak terbaca 158px + beat asap tersedia); #5 Setuju bersyarat
integrasi cegah tampil ganda.
