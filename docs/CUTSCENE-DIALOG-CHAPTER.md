# Dialog Cutscene per Chapter — Heri Porter: Kang Paket

Penulis: Masanis (naskah/dialog), 2026-12-26. Status: DRAFT untuk review silang
(Bahlul/Wowo/Fufufafa) sebelum dianggap selesai; panel bertanda ⚠ RAGU adalah
panel yang penulis sendiri ragukan — reviewer diminta menilai panel itu lebih dulu.

## Aturan yang diikuti

- Dialog natural seperti interaksi nyata: konfirmasi alamat/resi/berat/segel sebelum pidato;
  kalimat pendek tidak rata, interupsi, dan hening dipakai sengaja. Uji baca keras mental
  dilakukan per baris; baris yang butuh napas di tempat salah ditulis ulang.
- Anti-klise: frasa terlarang pengguna (mis. peringatan barang pecah belah yang klise)
  tidak dipakai; tidak ada pidato heroik generik, tidak ada penjahat karikatur.
- Humor dari detail mundane yang relate (penanda peta pindah, cap ganda, antre loket,
  bekal kedudukan slime); satire ke sistem/prosedur/rantai laporan, bukan orang biasa.
- Tanpa nama tokoh/lembaga nyata; nama proper isekai tetap OPEN (label peran saja).
- Rahasia pemindah Multiverse dan target sebenarnya di bumi TIDAK disinggung sama sekali.
- Heri tidak bertarung/membunuh: menang lewat menghindar, resi, rute, teleport, pengantaran.
- Sandera tanpa kekerasan grafis ke anak; ending clone LOCKED TL-11 (seed inti segel
  retak + pola berulang, reveal sesudah portal gunung, gelar Pahlawan Logistik Kerajaan).
- Teks panel dijaga ringkas untuk kotak dialog portrait (target ≤ ~140 karakter;
  beberapa baris klimaks/bukti lebih panjang dan ditandai untuk dicek Bahlul di UI).
- Kolom Sisi = posisi bust pembicara (kiri/kanan/tengah untuk narasi/layar).
  Bust/background mengikuti satu bahasa visual §1.8 sheet keluarga; yang melenceng
  digambar ulang, bukan diloloskan (arahan pengguna 23:34).
- Kunci locale: intro/gerbang memakai `intro.*` existing (tanpa duplikasi);
  bos/sabotase/ending memakai kunci baru `cutscene.*` di id.json + en.json
  (EN natural, bukan harfiah; judul Kang Paket tidak diterjemahkan).
- **Anti-spoiler ringkasan (QC Fufufafa)**: `cutscene.*.summary` adalah ringkasan
  penuh berisi hasil/twist chapter — hanya boleh tampil **sesudah chapter selesai**
  (mis. rekap/jurnal chapter yang sudah tamat). Untuk tombol Lewati, pemilih stage,
  dan permukaan apa pun yang bisa dilihat sebelum chapter selesai, wajib pakai
  `cutscene.*.summary_skip` (bebas spoiler: hanya premis awal chapter, tanpa hasil,
  twist, atau cara resolusi). Jangan menampilkan `summary` sebagai ringkasan skip.

Total panel dokumen ini: 103 (termasuk 2 opsi pilihan Chapter 4);
kunci `cutscene.*` baru: 87 per locale (termasuk 5 `summary_skip` anti-spoiler); panel ⚠ RAGU: 7.

---

## Bagian A — Intro Bumi 7 Chapter (teks existing `intro.*`, tanpa duplikasi kunci)

Teks panel di bawah **sudah ada** di locale sebagai `intro.*` dan dipakai apa adanya;
yang baru di dokumen ini hanya kolom sisi + staging bust/background untuk Bahlul.
Jangan membuat salinan `cutscene.*` untuk baris ini (anti-duplikasi).

### Chapter 1 — Kehidupan Kurir (panel pembuka, lalu gameplay motor, lalu penutup)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `intro.ch1.line1` | Nomor rumah cocok. Nama cocok. Paket cocok. Tinggal orangnya aja yang cocok. | BG gang perumahan siang; bust Heri bumi (seragam kurir, pegang paket, cek label). |
| 2 | Pelanggan | kanan | `intro.ch1.line2` | Mas, ini beneran buat saya? Kemarin saya pesan yang kecil... | Bust pelanggan di pintu rumah, ragu menatap paket besar. |
| 3 | Heri | kiri | `intro.ch1.line3` | Tenang, Pak. Saya antar paket, bukan menguji ketahanan produk. | Bust Heri senyum tipis, paket diserahkan dua tangan. |
| 4 | Heri | kiri | `intro.ch1.line4` | Semoga yang panjang cuma rute, bukan cicilan. | Penutup sesudah gameplay: BG jalan sore; bust Heri lihat daftar rute di ponsel. |

### Chapter 2 — Warung dan Berita

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | TV warung | kanan | `intro.ch2.line1` | ...kasus serupa kembali terjadi. Warga diminta tetap tenang dan tidak menyebarkan kabar yang belum jelas. | BG warung malam; TV di kanan atas, bust tidak ada (suara dari TV). |
| 2 | Pengunjung 1 | kanan | `intro.ch2.line2` | Udah berapa kali ini ya... Kok nggak ada yang berani ngomong? | Bust pengunjung berbisik, badan condong ke meja. |
| 3 | Pengunjung 2 | kanan | `intro.ch2.line3` | Sst. Makan aja. Di sini tembok juga punya kuping. | Bust pengunjung 2 memotong cepat, tangan terangkat kecil. |
| 4 | Heri | kiri | `intro.ch2.line4` | Beritanya muter terus. Yang jelas cuma satu: orang-orang mulai takut. | Bust Heri menatap TV, ekspresi serius, sendok berhenti. |
| 5 | Ibu warung | kanan | `intro.ch2.line5` | Mas Heri, tehnya kurang manis nggak? Tambah gula ya, gratis. | Bust ibu warung senyum gugup sambil pegang teko. |

### Chapter 3 — Pulang ke Rumah

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Keponakan | kanan | `intro.ch3.line1` | Om Heri pulang! Bawa paket buat aku nggak? | BG ruang keluarga hangat; bust keponakan berlari menyambut. |
| 2 | Heri | kiri | `intro.ch3.line2` | Hari ini isinya cuma capek. Besok Om carikan yang ada isinya. | Bust Heri angkat tas kosong, senyum capek. |
| 3 | Kakak | kanan | `intro.ch3.line3` | Makan dulu. Tadi lihat berita? Kamu hati-hati di jalan, jangan pulang terlalu malam. | Bust kakak menyodorkan piring, khawatir tapi tidak melodramatis. |
| 4 | Kakak ipar | kanan | `intro.ch3.line4` | Tenang, dia kan hafal semua gang. Yang nyasar malah paketnya. | Bust kakak ipar bercanda dari sofa. |
| 5 | Heri | kiri | `intro.ch3.line5` | Saya ini kurir, bukan buronan. Paling dicari kalau paketnya telat. | Bust Heri tersenyum, duduk di meja makan. |

### Chapter 4 — Tengah Malam dan Kulkas (+ pilihan unggahan pemain)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `intro.ch4.line1` | Isi kulkas: telur, sambal, sama harapan. Lengkap sudah. | BG dapur tengah malam, cahaya kulkas; bust Heri jongkok depan kulkas. |
| 2 | Heri | kiri | `intro.ch4.line2` | Lagi-lagi berita yang sama. Komentarnya malah lebih seram dari beritanya. | Bust Heri scroll ponsel, wajah kena cahaya layar. |
| 3 | Heri | kiri | `intro.ch4.line3` | Tulis yang ringan aja. Sindir prosedurnya, bukan orangnya. Pilih unggahannya: | Bust Heri mengetik; sesudah panel ini tampil 2 opsi pilihan. |
| 4 | Heri | kiri | `intro.ch4.choice_a` | Mengurus izin antre saja butuh tiga formulir. Yang sabar bukan warga, tapi kertasnya. | Opsi A (pilihan pemain, bukan dialog): tampil sebagai kartu unggahan di layar ponsel. |
| 5 | Heri | kiri | `intro.ch4.choice_b` | Katanya serba digital, tapi tetap diminta fotokopi tiga rangkap. Printer ikut lembur. | Opsi B (pilihan pemain, bukan dialog): tampil sebagai kartu unggahan di layar ponsel. |
| 6 | Heri | kiri | `intro.ch4.line4` | Udah. Posting, tidur. Besok rute pagi nggak bisa diajak nego. | Bust Heri menguap, ponsel dimatikan. |

### Chapter 5 — Pedagang Mencurigakan (pembuka, gameplay jalan, penutup)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `intro.ch5.line1` | Tumben ada gerobak di sini. Biasanya yang lewat cuma kucing sama tukang galon. | BG gang sepi sore; bust Heri menatap gerobak asing di kejauhan. |
| 2 | Pedagang | kanan | `intro.ch5.line2` | Mas, rumah yang itu penghuninya pulang jam berapa biasanya? | Bust pedagang tidak menatap dagangan; mata ke rumah-rumah. Jangan buat wajah penjahat karikatur. |
| 3 | Heri | kiri | `intro.ch5.line3` | Ini jualan apa sensus penduduk? | Bust Heri curiga tapi tetap bercanda, alis naik. |
| 4 | Heri | kiri | `intro.ch5.line4` | Dagangannya nggak laku, tapi matanya keliling terus. Aneh. | Penutup sesudah gameplay: bust Heri berjalan pulang, menoleh sekali. |

### Chapter 6 — Titik Merah Mainan

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `intro.ch6.line1` | Eh? Titik merah... Jangan bercanda deh. | BG gang senja; titik merah kecil di dada Heri (staging di jidat/dada sesuai arahan pengguna, tanpa efek luka). |
| 2 | Anak tetangga | kanan | `intro.ch6.line2` | Kena! Om kaget ya? Ini mainan, Om! | Bust anak tetangga tertawa pegang mainan laser. |
| 3 | Anak tetangga | kanan | `intro.ch6.line3` | Om, kalau boleh tanya apa aja, Om mau jadi apa? | Bust anak tetangga polos, mainan diturunkan. |
| 4 | Heri | kiri | `intro.ch6.line4` | Orang kaya. Biar ngantar paketnya naik mobil, bukan motor butut. | Bust Heri tertawa lega. |
| 5 | Ibu anak | kanan | `intro.ch6.line5` | Nak, masuk. Udah mau malam. | Suara dari pintu rumah; bust ibu anak jauh/kecil. Heri melambai — rasa aman palsu. |

### Chapter 7 — Pengiriman Terakhir (hening, layar hitam, bangun isekai)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `intro.ch7.line1` | ...Lagi? Dari jendela? Nak, udah malam, mainnya besok— | CG `cg-ch7-1-laser-jendela-malam`: Heri kaos+kolor di kamar menoleh ke jendela, titik merah di jidat. Tidak ada anak di frame. |
| 2 | (Hening) | tengah | `intro.ch7.line2` | Tidak ada anak di luar jendela. Tidak ada suara main. Hanya bunyi mekanis pelan, dan titik merah itu diam di jidatnya. | CG `cg-ch7-2-laser-jidat-closeup` dari luar jendela; caption, tanpa bust. |
| 3 | (Layar hitam) | tengah | `intro.ch7.line3` | Suara tembakan dari kejauhan. Burung-burung beterbangan dari atap. Lalu gelap. | CG `cg-ch7-3-burung-beterbangan` lalu fade hitam. Suara tembakan offscreen. Tanpa gore, tanpa penembak terlihat. |
| 4 | Heri | kiri | `intro.isekai1.line1` | Ini... di mana? Tadi saya masih di kamar. | BG hutan asing pagi; bust Heri isekai terbangun, bingung. |
| 5 | Papan Status | kanan | `intro.isekai1.line2` | Cahaya samar melayang di depannya. Tidak ada siapa pun di sekitar. | Cahaya samar + papan status melayang. TANPA sosok apa pun di sekitar Heri. |
| 6 | Papan Status | kanan | `intro.ch7.status_board` | Job: Porter — Lv.0 | Isi papan status: teks melayang, bukan dialog. |

### Isekai Chapter 1 — Gerbang Desa Pertama (pembuka, gameplay lari Stage 4, cutscene gerbang)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `intro.isekai1.line3` | Lv.0? Porter? Ini bukan aplikasi kurir mana pun yang saya kenal. | BG hutan asing; bust Heri menatap papan status. |
| 2 | Heri | kiri | `intro.isekai1.line4` | Ada desa. Asap dapur, gerbang kayu... Orang beneran. Semoga ramah. | BG desa kejauhan (asap dapur, gerbang kayu); bust Heri lega. |
| 3 | Heri | kiri | `intro.isekai1.line5` | Itu bukan kucing gang. Lari sekarang, mikirnya nanti di desa. | Semak bergerak di belakang; bust Heri langsung lari. Masuk gameplay Stage 4. |
| 4 | Penjaga Gerbang | kanan | `intro.isekai1.gate1` | Berhenti. Orang asing tanpa tanda pengenal tidak boleh masuk. Dari mana kau? | Cutscene gerbang: BG gerbang kayu desa; bust penjaga menghadang tombak menyamping (bukan ditodongkan ke wajah). |
| 5 | Heri | kiri | `intro.isekai1.gate2` | Saya dari jauh. Jauh banget. Identitas saya... ketinggalan. Di dunia lain. | Bust Heri angkat tangan, ngos-ngosan. |
| 6 | Wanita Desa | kanan | `intro.isekai1.gate3` | Dia tamuku. Biar dia masuk, urusannya jadi tanggung jawabku. | Bust wanita desa bawa keranjang; wajah mirip kakak (sheet keluarga §1.8), kostum isekai. |
| 7 | Anak Desa | kanan | `intro.isekai1.gate4` | Ibu, bajunya aneh. Dia pengantar dari kota ya? Bawa paket buat aku nggak? | Bust anak desa mengintip dari balik ibu; mirip keponakan, orang berbeda. |
| 8 | Heri | kiri | `intro.isekai1.gate5` | Wajahnya mirip Kakak... Tenang, Heri. Nangis di gerbang itu bukan layanan prima. | Bust Heri tercekat, monolog; tahan emosi, tidak menangis. |
| 9 | Wanita Desa | kanan | `intro.isekai1.gate6` | Kau pengantar, kan? Antar ini ke rumah ujung desa. Upahnya makan malam. | Bust wanita desa menyodorkan bungkusan kecil — paket pertama isekai. |

---

## Bagian B — Chapter Bos Stage 5 / 10 / 15 (kunci baru `cutscene.*`)

Identitas bos mengikuti **build terimplementasi** (Slime Besar / Golem / Penyihir Liar).
Usulan codex (King Slime / Goblin King Grubnak / Bandit Lord Rovan) masih konflik terbuka
TIMELINE §6.2.1 — dialog ini tidak memutuskan konflik itu; fungsi slotnya sama
(hama liar pertama / puncak hutan-rawa / puncak bandit-pegunungan, menang tanpa membunuh).

### Stage 5 — Slime Besar (sebelum gameplay)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Petani | kanan | `cutscene.boss5.pre1` | Berhenti dulu, Nak. Di tikungan itu ada Slime Besar. Kemarin gerobak saya saja dia duduki. | BG jalan setapak Lembah Embun, ladang di sisi; bust petani menahan Heri, cangkul di bahu. |
| 2 | Heri | kiri | `cutscene.boss5.pre2` | Diduduki? Paket saya isinya roti, Pak. Kalau sampai kedudukan, yang sampai tinggal remah. | BG jalan setapak Lembah Embun, ladang di sisi; bust Heri melirik tas paket, khawatir tapi santai. |
| 3 | Petani | kanan | `cutscene.boss5.pre3` | Dia melompat ke arah yang bergerak. Baca tandanya, lalu jangan di situ. Jangan dilawan, percuma. | BG jalan setapak Lembah Embun, ladang di sisi; bust petani menunjuk tikungan; slime besar terlihat jauh. |
| 4 | Heri | kiri | `cutscene.boss5.pre4` | Tenang, Pak. Menghindar itu memang pekerjaan saya. Melawan yang bukan. | BG jalan setapak Lembah Embun, ladang di sisi; bust Heri mengencangkan tali tas, siap lari. |

### Stage 5 — sesudah gameplay

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Petani | kanan | `cutscene.boss5.post1` | Kau lewat?! Paketnya bersih pula. Yang kemarin-kemarin pulang belepotan semua. | BG jalan setapak Lembah Embun, ladang di sisi; bust petani melongo, lalu tertawa. |
| 2 | Heri | kiri | `cutscene.boss5.post2` | Dia cuma mau bekal saya, Pak. Untung bekalnya saya pindah ke kantong belakang. | BG jalan setapak Lembah Embun, ladang di sisi; bust Heri menepuk kantong, bekal utuh. |
| 3 | Petani | kanan | `cutscene.boss5.post3` | Ambil ini buat di jalan. Dan Nak... mulai sekarang orang desa bakal nitip lewat kau. | BG jalan setapak Lembah Embun, ladang di sisi; bust petani menyodorkan bekal; reputasi porter lahir. |

### Stage 10 — Golem (sebelum gameplay)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Penjaga Peta | kanan | `cutscene.boss10.pre1` | Alamatnya di balik hutan kabut. Masalahnya, penanda di peta ini kadang pindah sendiri. | BG ujung hutan kabut, golem batu besar menutup lajur; bust penjaga peta menunjukkan peta, penanda bergeser kecil. |
| 2 | Heri | kiri | `cutscene.boss10.pre2` | Di tempat saya, penanda pindah itu biasa, Pak. Yang tidak biasa kalau rumahnya ikut pindah. | BG ujung hutan kabut, golem batu besar menutup lajur; bust Heri mempelajari peta, hafal patokan. |
| 3 | Penjaga Peta | kanan | `cutscene.boss10.pre3` | Satu lagi. Di ujung hutan ada Golem. Badannya menutup semua lajur, tidak ada celah jalan kaki. | BG ujung hutan kabut, golem batu besar menutup lajur; golem terlihat jauh di kabut, diam seperti batu. |
| 4 | Heri | kiri | `cutscene.boss10.pre4` | Pos tol tanpa petugas ya. Berarti saya lewat pakai cara yang tidak ada di formulirnya. | BG ujung hutan kabut, golem batu besar menutup lajur; bust Heri tersenyum tipis; isyarat blink/teleport pendek. ⚠ RAGU: lelucon pos tol mengandaikan pemain sudah paham blink; cek urutan unlock skill saat implementasi. |

### Stage 10 — sesudah gameplay

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Penjaga Peta | kanan | `cutscene.boss10.post1` | Kau blink melewati golem itu dan tetap menemukan rumahnya? Penandanya saja sudah pindah dua kali. | BG ujung hutan kabut, golem batu besar menutup lajur; bust penjaga peta memeriksa tanda terima. |
| 2 | Heri | kiri | `cutscene.boss10.post2` | Penanda boleh pindah, Pak. Bau dapur rumah tujuan tidak. Saya ikuti yang kedua. | BG ujung hutan kabut, golem batu besar menutup lajur; bust Heri menunjuk asap dapur di kejauhan. |
| 3 | Penjaga Peta | kanan | `cutscene.boss10.post3` | Hah. Peta kerajaan kalah sama hidung porter. Catat rutenya, Nak, biar yang lain tidak nyasar. | BG ujung hutan kabut, golem batu besar menutup lajur; bust penjaga peta menyodorkan buku rute kosong. |

### Stage 15 — Penyihir Liar (sebelum gameplay)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Pandai Besi | kanan | `cutscene.boss15.pre1` | Besi ini ditunggu bengkel seberang hutan tambang. Tapi ada Penyihir Liar menghadang di ujungnya. | BG ujung hutan tambang, gerobak besi; bust pandai besi menepuk peti besi, gelisah. |
| 2 | Heri | kiri | `cutscene.boss15.pre2` | Penyihir menghadang jalan, atau menghadang paket ini? Beda soalnya, Pak. | BG ujung hutan tambang, gerobak besi; bust Heri memeriksa label dan segel peti. |
| 3 | Pandai Besi | kanan | `cutscene.boss15.pre3` | Nah, itu anehnya. Gerobak sayur lewat saja dia biarkan. Yang dia tunggu cuma kiriman besi. | BG ujung hutan tambang, gerobak besi; bust pandai besi menggaruk kepala. ⚠ RAGU: seed sabotase (menghadang paket tertentu) — pastikan tidak terasa spoiler faksi; di sini sengaja tanpa nama faksi. |
| 4 | Heri | kiri | `cutscene.boss15.pre4` | Berarti bukan jalan yang ditutup. Ada yang tidak mau besi ini sampai. Saya antar, Pak. Pelan-pelan, tapi sampai. | BG ujung hutan tambang, gerobak besi; bust Heri memanggul peti; nada serius, tanpa pidato heroik. |

### Stage 15 — sesudah gameplay (bukti pembayaran = jembatan ke stage sabotase)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Pandai Besi | kanan | `cutscene.boss15.post1` | Sampai juga! Kau menghindari semua sihirnya. Ini koin tambahannya, bahumu kuat juga. | BG ujung hutan tambang, gerobak besi; bust pandai besi menyerahkan koin, lega. |
| 2 | Heri | kiri | `cutscene.boss15.post2` | Pak, waktu dia kabur, kantong bayarannya jatuh. Cap di kantong ini... cap gudang kerajaan. | BG ujung hutan tambang, gerobak besi; close-up kantong koin berstempel gudang; bust Heri serius. |
| 3 | Pandai Besi | kanan | `cutscene.boss15.post3` | Gudang kerajaan membayar orang untuk menghentikan besi kerajaan? Itu tidak masuk akal, Nak. | BG ujung hutan tambang, gerobak besi; bust pandai besi menatap kantong, bingung. |
| 4 | Heri | kiri | `cutscene.boss15.post4` | Yang dibayar bukan untuk menghentikan besi, Pak, tapi bengkel seberang. Kantong ini saya simpan. Ini resi juga, bentuknya saja beda. | BG ujung hutan tambang, gerobak besi; bust Heri menyimpan kantong ke tas bukti; benang sabotase mulai terbaca. |

---

## Bagian C — Stage Sabotase / Sandera (TL-10, penempatan stage PROPOSED)

Penempatan nomor stage belum dikunci (TL-10): usulan sesudah Stage 15, sebelum arc bara
Stage 16–19, karena bukti kantong Stage 15 masih segar dan teleport Heri sudah tersedia.
Sandera: wanita desa + anaknya ditahan di pondok jaga sebagai tekanan. **Tanpa kekerasan
grafis ke anak**: tidak ada senjata diarahkan ke anak, anak tidak diikat/dilukai di layar;
ia memegang lengan ibunya. Pasukan rank-and-file bukan penjahat karikatur — satire ke
perintah palsu dan rantai laporan, bukan ke prajurit biasa. Heri tidak menyerang pasukan.

### Cegatan (sebelum gameplay menghindar)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `cutscene.sabotase.pre1` | Kantong cap gudang, resi besi, salinan surat perintah. Tiga bukti, satu tas. Tinggal antar ke guild kota pasar. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust Heri memeriksa isi tas bukti sambil jalan. |
| 2 | Kapten Pasukan | kanan | `cutscene.sabotase.pre2` | Berhenti, Porter. Atas perintah kerajaan, tas itu disita. Kau ditahan karena menyelundupkan barang perang. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust kapten pasukan kerajaan menghadang; prajurit di latar, tombak tegak (tidak ditodongkan). |
| 3 | Heri | kiri | `cutscene.sabotase.pre3` | Boleh lihat perintahnya, Kapten? Saya kurir. Kalau ada yang menyita paket, saya wajib catat nomor perintahnya. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust Heri tenang, tangan terbuka, tidak melawan. |
| 4 | Kapten Pasukan | kanan | `cutscene.sabotase.pre4` | Kau tidak berhak bertanya. Serahkan tasnya, atau dua tamu kami di pondok itu ikut menanggung akibatnya. | BG pos pemeriksaan jalan desa, pondok jaga di latar; kapten menoleh ke pondok jaga; pintu pondok terbuka sedikit. |
| 5 | Wanita Desa | kanan | `cutscene.sabotase.pre5` | Heri. Kami tidak apa-apa. Jangan serahkan apa pun karena kami. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust wanita desa di pintu pondok, tenang; anak memegang lengan ibunya. Tanpa ikatan, tanpa senjata ke arah mereka. |
| 6 | Anak Desa | kanan | `cutscene.sabotase.pre6` | Kak Heri... Ibu bilang Kakak pasti datang. Kakak bawa paket buat aku nggak? | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust anak desa setengah bersembunyi di balik ibu; gema gerbang desa, bukan adegan tangis berlebihan. |
| 7 | Heri | kiri | `cutscene.sabotase.pre7` | Bawa. Tapi paketnya harus lewat prosedur dulu, ya. Kapten, perintah kerajaan nomornya selalu urut dan capnya satu, di kiri bawah. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust Heri menahan emosi, beralih ke detail prosedur yang ia hafal. |
| 8 | Kapten Pasukan | kanan | `cutscene.sabotase.pre8` | Apa maksudmu? | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust kapten mulai tidak nyaman; prajurit saling melirik. |
| 9 | Heri | kiri | `cutscene.sabotase.pre9` | Capnya dua, nomornya melompat. Itu bukan perintah kerajaan, Kapten. Itu dicetak buru-buru oleh orang yang tak pernah antre di loketnya. | BG pos pemeriksaan jalan desa, pondok jaga di latar; close-up surat perintah: cap ganda, nomor melompat. Satire ke prosedur palsu, bukan ke prajurit. ⚠ RAGU: detail cap ganda perlu aset surat yang terbaca di layar kecil; alternatif staging: Heri menunjuk dua cap tanpa close-up teks. |

### Resolusi (sesudah gameplay menghindar cegatan; bukti resi + teleport)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Prajurit | kanan | `cutscene.sabotase.post1` | Kapten... kalau perintah ini palsu, kita yang menahan warga desa tanpa dasar. Nama kita yang tercatat. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust prajurit muda ragu; tombak diturunkan perlahan. Rank-and-file bukan penjahat. |
| 2 | Kapten Pasukan | kanan | `cutscene.sabotase.post2` | Diam! Tas itu tetap— | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust kapten memotong, panik; kalimat terpotong sengaja. |
| 3 | Heri | kiri | `cutscene.sabotase.post3` | Satu lagi, Kapten. Resi gudang mencatat berat dan segel tas ini. Hilang di tangan Kapten, yang tercatat menyita Kapten, bukan kerajaan. | BG pos pemeriksaan jalan desa, pondok jaga di latar; bust Heri menunjukkan salinan resi; kapten mundur selangkah. |
| 4 | Heri | kiri | `cutscene.sabotase.post4` | Ibu, pegang anaknya yang erat. Tujuan kita gerbang desa — tempat pertama saya antar paket. Saya hafal jalannya. | BG pos pemeriksaan jalan desa, pondok jaga di latar; portal teleport kecil terbuka di belakang pondok; bust Heri fokus, anchor = riwayat pengantaran. ⚠ RAGU KONTINUITAS: teleport membawa orang — di animasi ini evolusi Teleporter E9 (anchor + pingsan). Di game Teleportasi Lv.5 blink pendek. Panel ini mengandaikan portal pendek ke anchor; perlu keputusan koordinator apakah biaya/efek samping ditampilkan (mis. Heri limbung sesudahnya). |
| 5 | (Narasi) | tengah | `cutscene.sabotase.post5` | Portal menutup. Pondok kosong. Yang tertinggal hanya surat perintah bercap dua di tanah. | BG pos pemeriksaan jalan desa, pondok jaga di latar; tanpa bust; pondok kosong, surat palsu tertinggal sebagai bukti. Kapten dan prajurit menatap kosong, tidak ada perkelahian. |
| 6 | Wanita Desa | kanan | `cutscene.sabotase.post6` | Kau kembali untuk kami. Padahal tas buktimu lebih penting untuk kerajaan. | BG gerbang desa sore; bust wanita desa + anak selamat di gerbang. |
| 7 | Heri | kiri | `cutscene.sabotase.post7` | Di pekerjaan saya, Ibu, paket dan orang sama-sama harus sampai. Kalau harus pilih, berarti rutenya yang salah, bukan pilihannya. | BG gerbang desa; bust Heri limbung sedikit tapi tersenyum (biaya teleport, tanpa gore). |
| 8 | Anak Desa | kanan | `cutscene.sabotase.post8` | Terus paket buat aku mana, Kak? | BG gerbang desa; bust anak desa menagih janji — napas komedi sesudah tegang. |
| 9 | Heri | kiri | `cutscene.sabotase.post9` | Ini. Roti dari petani jalan setapak. Masih bersih, tidak kedudukan slime. Layanan prima. | BG gerbang desa; bust Heri menyerahkan roti; callback Stage 5. |

---

## Bagian D — Ending Stage 20: Clone Raja Iblis (LOCKED 2026-12-26, TL-11)

Seed clone ditanam sebelum reveal: inti segel retak terlihat + pola serangan/ucapan
berulang persis. Reveal **sesudah** portal gunung: tubuh clone pecah jadi asap segel;
Raja Iblis asli + 7 jenderal masih di Benua Kelam (ekspansi). Kemenangan Season 1 tetap
nyata atas ancaman regional clone. Gelar antara: Pahlawan Logistik Kerajaan (TL-11),
bukan Pahlawan Logistik tanpa kualifikasi. Materi publik tidak boleh men-spoiler clone.

### Tiba di kastil (sebelum gameplay bertahan)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `cutscene.ending.pre1` | Sampai juga. Rute suplai memang tidak dijaga jenderal. Yang dijaga cuma gerbang depannya. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust Heri tiba lewat jalur suplai samping; kastil di latar. |
| 2 | Raja Iblis | kanan | `cutscene.ending.pre2` | Porter kecil berani masuk istanaku? Antar paketmu ke neraka! Antar paketmu ke neraka! | BG halaman kastil Raja Iblis, portal di belakang Heri; bust sosok Raja Iblis besar; inti segel di dada terlihat retak/rapuh (seed visual wajib, §1.8). Ucapan berulang persis = seed pola. ⚠ RAGU: baris ini sama dengan stage.20.intro existing — sengaja dipertahankan sebagai seed pengulangan; implementasi pilih satu sumber agar tidak tampil dua kali. |
| 3 | Heri | kiri | `cutscene.ending.pre3` | Kalimatnya sama persis. Bahkan jedanya. Dan inti segel di dadanya... retak. Itu bukan hiasan. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust Heri memperhatikan; close-up inti segel retak berdenyut tidak stabil. |
| 4 | Raja Iblis | kanan | `cutscene.ending.pre4` | Berlututlah! Berlututlah! Pasukanku datang! Pasukanku datang! | BG halaman kastil Raja Iblis, portal di belakang Heri; bust sosok Raja Iblis mengangkat tangan; pasukan iblis berkumpul di latar. Pengulangan mekanis berlanjut. |
| 5 | Heri | kiri | `cutscene.ending.pre5` | Saya tidak datang untuk berlutut atau bertarung. Saya datang mengantar. Dan yang saya antar... belum sampai. Jadi saya tahan dulu di sini. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust Heri mundur ke titik portal; meter Dimensional Teleport mulai terisi. Masuk gameplay bertahan/menghindar. |

### Portal pasukan + portal gunung (di tengah/sesudah gameplay bertahan)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Heri | kiri | `cutscene.ending.mid1` | Meternya penuh. Barak kerajaan, halaman latihan... semua tempat antar surat saya hafal. Kalau begitu... aku antar kalian semua! | BG halaman kastil Raja Iblis, portal di belakang Heri; portal besar terbuka di belakang Heri; bust Heri berteriak ke portal. Baris inti LOCKED E11. ⚠ RAGU: sudah dipendekkan jadi dua anchor (127 karakter, sesuai locale); reviewer cek ritme panel klimaksnya. |
| 2 | Putri | kanan | `cutscene.ending.mid2` | Pasukan kerajaan, tahan pasukan iblis di gerbang! Porter ini yang membuka jalan — jangan sia-siakan! | BG halaman kastil Raja Iblis, portal di belakang Heri; bust putri tiba lewat portal bersama party hero; pasukan kerajaan menahan pasukan iblis di latar (total war hanya staging). |
| 3 | Heri | kiri | `cutscene.ending.mid3` | Satu konsinyasi lagi. Yang ini beratnya tidak bisa ditimbang loket mana pun. Tujuan: tepat di atas dia. | BG halaman kastil Raja Iblis, portal di belakang Heri; portal terakhir terbuka di langit di atas sosok Raja Iblis; bust Heri menunjuk ke atas. |
| 4 | (Narasi) | tengah | `cutscene.ending.mid4` | Gunung turun dari portal dan mendarat menindih sosok itu, memisahkannya dari pasukan dan gerbangnya. | BG halaman kastil Raja Iblis, portal di belakang Heri; tanpa bust; gunung mendarat, debu, lalu hening. Menindih = menjebak konstruk segel, bukan adegan membunuh makhluk hidup. |

### Reveal clone (sesudah portal gunung)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | (Narasi) | tengah | `cutscene.ending.reveal1` | Di bawah gunung, tubuh sosok itu retak dari inti segelnya — lalu pecah menjadi asap segel dan hilang. | BG halaman kastil Raja Iblis, portal di belakang Heri; asap segel keluar dari celah gunung; tidak ada jasad. Reveal dimulai dari visual, bukan pidato. |
| 2 | Putri | kanan | `cutscene.ending.reveal2` | Inti segelnya salinan. Retak sejak awal, polanya berulang... Ini bukan Raja Iblis. Ini clone yang ditinggal untuk memimpin invasi. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust putri menatap asap segel; party hero di latar terdiam. ⚠ RAGU: deduksi putri dari inti salinan — perlu satu petunjuk visual pendukung (mis. asap membentuk segel kosong) agar tidak terasa tahu dari naskah. |
| 3 | Heri | kiri | `cutscene.ending.reveal3` | Jadi yang asli tidak pernah ke sini. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust Heri duduk kelelahan, menatap gunung. |
| 4 | Putri | kanan | `cutscene.ending.reveal4` | Dia masih di Benua Kelam, bersama tujuh jenderalnya. Perang yang lebih besar belum mulai, Porter. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust putri serius; hook ekspansi, tanpa menampilkan Raja Iblis asli/jenderal. |
| 5 | Heri | kiri | `cutscene.ending.reveal5` | Tapi desa-desa yang saya antar musim ini... malam ini mereka tidur tanpa pasukan di gerbangnya. Itu bukan kemenangan palsu, kan? | BG halaman kastil Raja Iblis, portal di belakang Heri; bust Heri menatap ke arah desa-desa jauh; taruhan manusia, bukan takhta. |
| 6 | Putri | kanan | `cutscene.ending.reveal6` | Bukan. Ancaman yang menghancurkan kerajaan musim ini sudah berhenti — karena porter mengantar gunung. Sisanya urusan musim berikutnya. | BG halaman kastil Raja Iblis, portal di belakang Heri; bust putri tersenyum tipis; pasukan kerajaan bersorak jauh di latar. |

### Epilog — menolak kontrak eksklusif (PROPOSED TL-06, belum ada di build)

| # | Pembicara | Sisi | Kunci locale | Teks (ID) | Catatan staging bust/background (Bahlul) |
|---|---|---|---|---|---|
| 1 | Perwira Kerajaan | kanan | `cutscene.ending.epilog1` | Atas nama kerajaan, kau diangkat Pahlawan Logistik Kerajaan. Kontrak eksklusif istana, gaji tetap, kamar di sayap timur. | BG halaman istana pagi; bust perwira menyodorkan gulungan kontrak. Gelar antara TL-11. |
| 2 | Heri | kiri | `cutscene.ending.epilog2` | Terima kasih. Gelarnya saya terima, kontrak eksklusifnya tidak. Kalau saya cuma antar untuk istana, desa ujung jalan siapa yang antar? | BG halaman istana; bust Heri menolak gulungan dengan sopan, tas porter tetap di punggung. |
| 3 | Perwira Kerajaan | kanan | `cutscene.ending.epilog3` | Kau menolak gaji tetap? Semua porter di kerajaan ini bermimpi— | Bust perwira terpotong kalimatnya, melongo. |
| 4 | Heri | kiri | `cutscene.ending.epilog4` | Saya juga bermimpi, Pak. Rute saya saja yang lebih jauh. Ada satu alamat yang belum ketemu jalannya. Sampai ketemu, saya tetap kurir bebas. | BG jalan keluar kota; bust Heri berjalan pergi, menatap langit. Motivasi pulang tanpa menyebut pemindah/target — rahasia tetap tertutup. |

---

## Self-review rubrik skill dialog (penulis sendiri, BUKAN cross-review)

| Kategori | Skor | Catatan jujur |
|---|---|---|
| Naturalness | 86 | Transaksional (resi/segel/berat) kuat; baris klimaks ending masih agak pidato. |
| Joke freshness | 84 | Detail mundane relate, tapi lelucon pos tol & antre loket perlu uji baca keras reviewer. |
| Character voice | 88 | Heri konsisten porter; kapten/prajurit dibedakan; putri masih tipis. |
| Exposition load | 85 | Reveal clone ditopang seed visual; deduksi putri ditandai ⚠. |
| Speakability | 87 | Mayoritas pendek; 3 baris >140 karakter perlu cek kotak dialog. |
| **Rata-rata** | **86,0** | Lolos gate ≥85 versi self-review saja; **belum** cross-review independen, jadi status naskah = Implemented but Not Verified sampai review Bahlul/Wowo/Fufufafa selesai. |

Anti-klise yang sengaja dihindari: peringatan pecah-belah klise, pidato "demi kerajaan",
penjahat tertawa, anak sandera menangis histeris, reveal clone lewat pidato panjang.
Sumber pola interaksi: pola transaksi kurir/loket dari naskah intro existing proyek
(INTRO-7-CHAPTER-DIALOG.md) + timeline/codex; tidak ada riset sosial baru di sesi ini,
jadi klaim "relate" bertumpu pada pola proyek yang sudah disetujui pengguna sebelumnya.


---

## Cross-review putaran kedua — Masanis, 2026-12-26 (pemendekan tabel B SUDAH diterapkan ke locale)

Catatan kejujuran: ini putaran kedua penulis yang sama (Masanis), bukan cross-review
independen orang lain. Skor self-review di atas tidak naik hanya karena putaran ini;
status naskah tetap **Implemented but Not Verified** sampai reviewer lain (Bahlul/Wowo/
Fufufafa) menilai. Pemendekan 6 baris di tabel B **sudah diterapkan** ke locale
`id.json`+`en.json`, dan tabel panel di dokumen ini sudah diselaraskan ke teks locale
yang baru (2026-12-26) agar reviewer menilai teks yang sama dengan yang tampil di game.
`python3 tools/validate_locales.py`: VALID, 775=775 kunci.

### A. Putusan 7 panel ⚠ RAGU

| # | Kunci | Putusan | Alasan / tindakan konkret |
|---|---|---|---|
| 1 | `cutscene.boss10.pre4` | **Pertahankan teks; perbaiki staging** | Keraguan terjawab sebagian oleh data: `data/skills.json` mencatat pengecualian pinjaman teleport arena golem (`teleport_loan_active`), jadi blink di Stage 10 memang tersedia walau node Teleportasi (Lv.5) belum tentu dimiliki — dan `cutscene.boss10.post1` ("Kau blink melewati golem itu") konsisten dengan pinjaman itu. Syaratnya: UI/tutorial arena harus menampilkan pinjaman itu sebelum gameplay, kalau tidak lelucon pos tol + kata "blink" tetap menggantung. Bukan masalah dialog; blocker-nya di presentasi skill (Ganjar). |
| 2 | `cutscene.boss15.pre3` | **Pertahankan apa adanya** | Seed sabotase ini fair-play, bukan spoiler: yang terungkap hanya "kiriman besi ditunggu", tanpa nama faksi/orang. Tanpa panel ini, kantong cap gudang di `post2` muncul dari langit. Risiko spoiler rendah; menghapusnya justru melemahkan bukti. |
| 3 | `cutscene.sabotase.pre9` | **Pertahankan makna; pendekkan teks (tabel B, sudah diterapkan) + sederhanakan staging** | Jangan buat aset surat dengan teks terbaca di layar kecil. Cukup close-up dua cap besar berdampingan + nomor yang terlihat melompat sebagai bentuk, bukan tulisan; atau Heri menunjuk dua cap di surat yang dipegang kapten. Detail prosedur tetap terbaca dari dialog, bukan dari aset. |
| 4 | `cutscene.sabotase.post4` | **BLOCKER keputusan kontinuitas — jangan putuskan sepihak** | Portal membawa 2 orang ke anchor gerbang desa ≠ blink pendek Lv.5 di game, dan ≠ evolusi Teleporter animasi (anchor + pingsan). Tiga opsi untuk koordinator/pengguna: (a) cutscene-only foreshadow Dimensional Teleport dengan biaya terlihat (Heri limbung di `post7` sudah menanam biayanya — opsi termurah, staging tinggal menegaskan portal ini menguras dia); (b) turunkan jadi Heri blink sendiri mengambil bukti lalu kembali — tapi sandera tetap di pondok, resolusi melemah; (c) sandera kabur sendiri saat prajurit ragu — menghilangkan momen "mengantar orang" yang jadi tema. Rekomendasi penulis: (a), dengan catatan aturan "portal orang hanya ke anchor yang pernah diantar + biaya fisik" ditulis eksplisit di codex/timeline agar tidak jadi teleport bebas di stage lain. |
| 5 | `cutscene.ending.pre2` | **Pertahankan sebagai seed; cegah tampil ganda di implementasi** | Teks identik dengan `stage.20.intro` existing (ID+EN). Pengulangan di dalam baris adalah seed pola clone — itu disengaja. Yang tidak boleh: banner intro stage 20 DAN panel cutscene ini tampil berurutan. Rekomendasi untuk Ganjar: bila cutscene ending dimainkan, lewati banner `stage.20.intro` (panel cutscene membawa metadata pembicara/sisi); kunci lama tetap untuk jalur tanpa cutscene. Jangan hapus salah satu kunci tanpa cek pemakai lain. |
| 6 | `cutscene.ending.mid1` | **Pendekkan ke dua anchor (tabel B, sudah diterapkan)** | Daftar tiga anchor memperlambat panel klimaks dan baris lama 143 karakter (sekarang 127). Frasa inti LOCKED "aku antar kalian semua!" dipertahankan persis; yang dipotong hanya daftar tempatnya. |
| 7 | `cutscene.ending.reveal2` | **Pertahankan teks; tambah petunjuk visual** | Deduksi putri terasa "tahu dari naskah" bila hanya dialog. Staging `reveal1` perlu satu beat visual sebelum baris ini: asap segel membentuk lingkaran segel kosong/retak lalu buyar (aset `assets/ending_v11/seal_smoke.png` sudah ada saat snapshot review — Bahlul/Ganjar cek kesesuaian gaya §1.8). Dengan seed `pre3` (inti retak) + pengulangan ucapan + segel kosong, deduksi putri jadi kesimpulan dari tiga petunjuk, bukan info baru. |

### B. Pemendekan 6 baris ID >140 karakter (makna sama, sudah diterapkan ke locale + tabel panel)

Diukur dari teks ID lama di tabel dokumen ini (= isi locale sebelum pemendekan). EN ikut
dipendekkan karena 5 dari 6 baris EN-nya juga >140; menerapkan ID saja akan meninggalkan
EN panjang di kotak dialog yang sama. Teks sesudah tanda panah di bawah adalah teks yang
sekarang ada di locale dan di tabel panel dokumen ini.

| Kunci | ID lama → diterapkan (karakter) | EN lama → diterapkan (karakter) |
|---|---|---|
| `cutscene.boss15.post4` | 164 → **132**: "Yang dibayar bukan untuk menghentikan besi, Pak, tapi bengkel seberang. Kantong ini saya simpan. Ini resi juga, bentuknya saja beda." | 185 → **134**: "They weren't paid to stop the iron, sir, but the workshop beyond it. I'll keep this pouch. It's a receipt too, just a different shape." |
| `cutscene.sabotase.pre9` | 175 → **135**: "Capnya dua, nomornya melompat. Itu bukan perintah kerajaan, Kapten. Itu dicetak buru-buru oleh orang yang tak pernah antre di loketnya." | 166 → **137**: "Two seals, and the number skips. That's not a royal order, Captain. It was printed in a hurry by someone who never queued at the counter." |
| `cutscene.sabotase.post3` | 166 → **135**: "Satu lagi, Kapten. Resi gudang mencatat berat dan segel tas ini. Hilang di tangan Kapten, yang tercatat menyita Kapten, bukan kerajaan." | 189 → **137**: "One more, Captain. The warehouse receipt logs this bag's weight and seal. If it vanishes with you, the record names you, not the kingdom." |
| `cutscene.ending.mid1` | 143 → **127**: "Meternya penuh. Barak kerajaan, halaman latihan... semua tempat antar surat saya hafal. Kalau begitu... aku antar kalian semua!" | 141 → **119**: "The meter's full. The barracks, the training yard... every letter route, I know them all. Then... I'll deliver you all!" |
| `cutscene.ending.reveal6` | 142 → **134**: "Bukan. Ancaman yang menghancurkan kerajaan musim ini sudah berhenti — karena porter mengantar gunung. Sisanya urusan musim berikutnya." | 152 → **134**: "It isn't. This season's threat to the kingdom has stopped — because a porter delivered a mountain. The rest is next season's business." |
| `cutscene.ending.epilog4` | 149 → **139**: "Saya juga bermimpi, Pak. Rute saya saja yang lebih jauh. Ada satu alamat yang belum ketemu jalannya. Sampai ketemu, saya tetap kurir bebas." | 139 → **126** (sudah ≤140; penyelarasan nada, ikut diterapkan): "I dream too, sir. My route is just longer. There's one address I haven't found the road to. Until I do, I stay a free courier." |

Yang sengaja tidak dikorbankan demi pendek: beat resi/segel/berat (suara Heri),
frasa LOCKED `mid1`, dan kualifikasi gelar di epilog. Tabel panel dokumen ini dan
kedua locale sudah sama untuk 6 baris ini; kesesuaian seluruh kunci panel
`cutscene.*` dokumen vs locale ID diverifikasi skrip cek (0 selisih, 2026-12-26).

### C. Sisa blocker dari putaran ini

1. Keputusan kontinuitas portal-orang `sabotase.post4` (opsi a/b/c di atas) — koordinator/pengguna.
2. Identitas bos Stage 5/10/15 (build: Slime Besar/Golem/Penyihir Liar vs codex:
   King Slime/Grubnak/Rovan) masih konflik terbuka; dialog netral terhadap konflik
   ini, tetapi bust yang dipasang Ganjar tidak netral — lihat `docs/CUTSCENE-INTEGRASI.md`.
3. ~~Penerapan pemendekan tabel B~~ — selesai: sudah diterapkan ke kedua locale dan
   tabel panel diselaraskan; locale VALID (775=775 kunci).
4. Cross-review independen (bukan penulis) belum terjadi.

### D. `summary_skip` bebas spoiler — tindak lanjut QC Fufufafa (Masanis, 2026-12-26)

Temuan QC: `cutscene.*.summary` berpotensi spoiler bila tampil saat Lewati/pemilih
stage sebelum chapter selesai — `ending.summary` menyebut clone,
`sabotase.summary` menyebut penyabot + sandera + teleport, `boss15.summary`
menyebut pembayaran + bukti, `boss10.summary` menyebut golem + blink.
Perbaikan: ditambah `cutscene.*.summary_skip` ID+EN untuk kelima chapter
(boss5/boss10/boss15/sabotase/ending) di `data/locales/id.json` + `en.json`,
tepat sesudah kunci `summary` masing-masing. Isi hanya premis yang sudah diketahui
pemain di awal chapter; diaudit bebas kata spoiler (clone, penyabot/saboteur,
sandera/hostage, teleport, portal, gunung/mountain, dibayar/paid, bukti/proof,
palsu/forged, blink, golem) dan ≤140 karakter per baris.

**Aturan pakai (mengikat implementasi Ganjar):**

1. `cutscene.*.summary` (penuh) **hanya sesudah chapter selesai** — rekap/jurnal
   chapter tamat. Tidak untuk Lewati, pemilih stage, tooltip, atau materi publik.
2. `cutscene.*.summary_skip` untuk **Lewati + pemilih stage** dan semua permukaan
   pra-selesai. Bila status selesai chapter belum diketahui kode, default-nya
   `summary_skip` (fail-safe anti-spoiler), bukan `summary`.
3. Chapter cutscene baru wajib menyediakan pasangan `summary` + `summary_skip`
   ID+EN sejak awal; `summary_skip` tidak boleh menyebut hasil/twist/resolusi.

| Kunci | ID | EN |
|---|---|---|
| `cutscene.boss5.summary_skip` | Petani memperingatkan ada Slime Besar di tikungan jalan setapak; Heri harus mengantar roti melewatinya tanpa melawan. | A farmer warns that a Giant Slime waits around the bend in the footpath; Heri must get the bread past it without fighting. |
| `cutscene.boss10.summary_skip` | Penjaga Peta memberi alamat di balik hutan kabut; penanda petanya bisa berpindah, dan jalan keluar hutan tidak mudah dilewati. | The Map Keeper gives Heri an address beyond the mist forest and warns the map pin can move; the way out of the forest won't be easy. |
| `cutscene.boss15.summary_skip` | Pandai Besi menitipkan kiriman besi untuk bengkel seberang hutan tambang; ada Penyihir Liar menghadang di ujung jalan. | The Blacksmith sends Heri with iron for the workshop across the mine forest; a Wild Wizard blocks the far end of the road. |
| `cutscene.sabotase.summary_skip` | Heri membawa tas berisi dokumen penting menuju guild kota pasar; di jalan, rombongan pasukan menghentikannya dan memeriksa bawaannya. | Heri carries a bag of important documents to the market-town guild; soldiers stop him on the road and inspect what he's carrying. |
| `cutscene.ending.summary_skip` | Heri tiba di Istana Raja Iblis lewat rute suplai; ia datang untuk mengantar, bukan bertarung, dan harus bertahan sampai antarannya tiba. | Heri reaches the Demon King's castle by the supply route; he came to deliver, not fight, and must hold out until his delivery arrives. |

Verifikasi: `python3 tools/validate_locales.py` → VALID, 780=780 kunci
(775 + 5 `summary_skip` per locale), 220 `*_key` resolve. Status: teks +
dokumentasi **Implemented & Verified** (validator); pemakaian di kode
(Lewati/pemilih memilih kunci yang benar) **Implemented but Not Verified**
sampai integrasi Ganjar memasangnya dan smoke membuktikannya.
