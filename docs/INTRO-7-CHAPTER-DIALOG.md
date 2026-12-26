# Intro Tutorial 7 Chapter — Naskah Panel Dialog

Game: Heri Porter: Antar Paket!
Penulis: Masanis (riset/dialog/canon), 2026-12-26
Status: DRAFT untuk implementasi koordinator

## Aturan implementasi

- Maksimal 5 panel per chapter; teks panel maksimal ~140 karakter agar muat di kotak dialog portrait.
- Setiap chapter dapat di-skip; tampilkan ringkasan skip satu baris dari tabel akhir.
- Dialog transaksional pendek, anti-klise. Frasa terlarang pengguna: "jangan dibanting" — tidak dipakai.
- Guardrail canon: tetangga sebagai target TIDAK diungkap; Heri bukan aktivis; tanpa nama tokoh/lembaga nyata; tanpa gore dan tanpa penembak terlihat; humor dipertahankan; ketegangan bertahap.
- Istilah unggahan Chapter 4 masih OPEN di canon — kata itu TIDAK dipakai di naskah ini. Satire diarahkan ke sistem/prosedur, bukan orang/lembaga nyata.
- Jumlah korban di berita Chapter 2 TIDAK disebut pasti.
- Struktur (arahan pengguna 2026-12-26 22:41): 7 chapter bumi = prolog; setelah Ch7 Heri bangun di isekai dan masuk Isekai Chapter 1.
- RAHASIA BESAR TIDAK DIUNGKAP: sosok pemindah Heri tidak ditampilkan/disebut sama sekali di intro; transisi hanya cahaya/papan status samar.
- Nama proper tokoh isekai belum dikunci: panel memakai label peran; nama usulan hanya di catatan PROPOSED terpisah.

---

## Chapter 1 — Kehidupan Kurir

- Tipe: gameplay (motor) dengan panel pembuka + penutup singkat
- Ringkasan skip: Heri kurir 27 tahun menjalani rute pengiriman hariannya dengan humor khasnya.

Panel pembuka (sebelum gameplay motor):

1. **Heri** (di depan rumah pelanggan, cek label): "Nomor rumah cocok. Nama cocok. Paket cocok. Tinggal orangnya aja yang cocok."
2. **Pelanggan** (menerima paket, ragu): "Mas, ini beneran buat saya? Kemarin saya pesan yang kecil..."
3. **Heri**: "Tenang, Pak. Saya antar paket, bukan menguji ketahanan produk."

Panel penutup (setelah gameplay motor):

4. **Heri** (monolog, lihat daftar rute): "Semoga yang panjang cuma rute, bukan cicilan."

Catatan implementasi: tiga dialog contoh outline canon dipakai apa adanya di chapter ini. Gameplay motor di antara panel 3 dan 4.

---

## Chapter 2 — Warung dan Berita

- Tipe: panel
- Ringkasan skip: Di warung, berita pembunuhan misterius membuat pengunjung takut bicara.

1. **TV warung** (suara berita, tanpa angka korban pasti): "...kasus serupa kembali terjadi. Warga diminta tetap tenang dan tidak menyebarkan kabar yang belum jelas."
2. **Pengunjung 1** (berbisik): "Udah berapa kali ini ya... Kok nggak ada yang berani ngomong?"
3. **Pengunjung 2** (cepat memotong): "Sst. Makan aja. Di sini tembok juga punya kuping."
4. **Heri** (menatap TV, pelan): "Beritanya muter terus. Yang jelas cuma satu: orang-orang mulai takut."
5. **Ibu warung** (mengalihkan, gugup): "Mas Heri, tehnya kurang manis nggak? Tambah gula ya, gratis."

---

## Chapter 3 — Pulang ke Rumah

- Tipe: panel
- Ringkasan skip: Heri pulang ke rumah kakak, ipar, dan keponakannya; suasana hangat, kakak mengingatkan hati-hati.

1. **Keponakan** (berlari menyambut): "Om Heri pulang! Bawa paket buat aku nggak?"
2. **Heri** (mengangkat tas kosong): "Hari ini isinya cuma capek. Besok Om carikan yang ada isinya."
3. **Kakak** (menyodorkan piring): "Makan dulu. Tadi lihat berita? Kamu hati-hati di jalan, jangan pulang terlalu malam."
4. **Kakak ipar** (bercanda): "Tenang, dia kan hafal semua gang. Yang nyasar malah paketnya."
5. **Heri** (tersenyum): "Saya ini kurir, bukan buronan. Paling dicari kalau paketnya telat."

---

## Chapter 4 — Tengah Malam dan Kulkas

- Tipe: panel + pilihan satire ringan (2 opsi)
- Ringkasan skip: Tengah malam Heri membuka kulkas, melihat berita, dan membuat unggahan satire ringan soal prosedur yang berbelit.

1. **Heri** (di depan kulkas terbuka, tengah malam): "Isi kulkas: telur, sambal, sama harapan. Lengkap sudah."
2. **Heri** (scroll ponsel, membaca berita): "Lagi-lagi berita yang sama. Komentarnya malah lebih seram dari beritanya."
3. **Heri** (mengetik, monolog): "Tulis yang ringan aja. Sindir prosedurnya, bukan orangnya."

Pilihan unggahan pemain (pilih 1 dari 2; keduanya aman, satire ke sistem/prosedur):

- **Opsi A:** "Mengurus izin antre saja butuh tiga formulir. Yang sabar bukan warga, tapi kertasnya."
- **Opsi B:** "Katanya serba digital, tapi tetap diminta fotokopi tiga rangkap. Printer ikut lembur."

4. **Heri** (setelah memilih, menguap): "Udah. Posting, tidur. Besok rute pagi nggak bisa diajak nego."

Catatan implementasi: pilihan hanya mengubah teks unggahan yang tampil; tidak mengubah alur. Jangan tampilkan istilah OPEN dari canon, jangan pakai nama/lembaga nyata.

> **Catatan penyelarasan PROPOSED (Masanis, 2026-12-26):** ide unggahan
> Scene 4 animasi kini dirumuskan konkret — satire format status
> pengiriman ("Paket anggaran acara: TERKIRIM. Paket isi kulkas rakyat:
> SEDANG DITINJAU. Estimasi sampai: mohon memahami keadaan.") diikuti
> notifikasi "Konten Anda sedang ditinjau" (SERIES_BIBLE Scene 4,
> DECISIONS A8, menunggu persetujuan pengguna). Dua opsi game di atas
> belum memuat beat notifikasi itu dan teksnya berbeda dari animasi;
> bila pengguna menyetujui ide tersebut, usulan: jadikan teks status
> pengiriman salah satu opsi (atau teks tetap) + tambahkan panel
> notifikasi ditinjau sebelum Heri tidur, agar dugaan penonton soal
> penyebab kematian terbangun sama di dua medium. Belum diterapkan ke
> dialog/build.

---

## Chapter 5 — Pedagang Mencurigakan

- Tipe: gameplay (jalan di lingkungan rumah) dengan panel pembuka + penutup singkat
- Ringkasan skip: Pedagang makanan asing muncul di lingkungan yang biasanya sepi dan tampak mengamati rumah-rumah.

Panel pembuka:

1. **Heri** (melihat gerobak asing): "Tumben ada gerobak di sini. Biasanya yang lewat cuma kucing sama tukang galon."
2. **Pedagang** (tidak menatap dagangan, menatap rumah): "Mas, rumah yang itu penghuninya pulang jam berapa biasanya?"
3. **Heri** (curiga, tetap bercanda): "Ini jualan apa sensus penduduk?"

Panel penutup (setelah gameplay):

4. **Heri** (monolog, berjalan pulang): "Dagangannya nggak laku, tapi matanya keliling terus. Aneh."

---

## Chapter 6 — Titik Merah Mainan

- Tipe: panel
- Ringkasan skip: Titik laser merah ternyata mainan anak tetangga; Heri merasa aman lagi — rasa aman palsu.

1. **Heri** (kaget, melihat titik merah di dada): "Eh? Titik merah... Jangan bercanda deh."
2. **Anak tetangga** (muncul sambil tertawa, pegang mainan laser): "Kena! Om kaget ya? Ini mainan, Om!"
3. **Anak tetangga**: "Om, kalau boleh tanya apa aja, Om mau jadi apa?"
4. **Heri** (tertawa lega): "Orang kaya. Biar ngantar paketnya naik mobil, bukan motor butut."
5. **Ibu anak** (memanggil dari pintu): "Nak, masuk. Udah mau malam." — Heri melambai, merasa aman lagi.

Catatan implementasi: panel 5 staging rasa aman palsu; jangan beri petunjuk apa pun soal tetangga sebagai target.

---

## Chapter 7 — Pengiriman Terakhir

- Tipe: panel minimal (hening, layar hitam, bangun isekai)
- Ringkasan skip: Malam di kamar, titik merah kembali lewat jendela tanpa suara permainan; layar hitam; Heri terbangun di dunia asing sebagai Porter Lv.0.

1. **Heri** (sendiri di kamar, kaos+kolor, menoleh ke jendela): "...Lagi? Dari jendela? Nak, udah malam, mainnya besok—"
2. **(Hening)** Tidak ada anak di luar jendela. Tidak ada suara main. Hanya bunyi mekanis pelan, dan titik merah itu diam di jidatnya.
3. **(Layar hitam)** Suara tembakan offscreen, burung beterbangan dari atap. Tanpa gore, tanpa penembak terlihat.
4. **Heri** (terbangun di tempat asing menyerupai alam): "Ini... di mana? Tadi saya masih di kamar."
5. **(Cahaya samar + papan status melayang, tanpa sosok apa pun)** Teks papan: "Job: Porter — Lv.0". Heri menatapnya, tidak ada siapa pun di sekitar.

Catatan implementasi: TIDAK ada sosok pemindah/penentu skill yang ditampilkan atau disebut — hanya cahaya dan papan status samar (rahasia besar tidak diungkap). Setelah panel 5 masuk Isekai Chapter 1 (gameplay lari Lv.0).

---

## Tabel ringkas

| Chapter | Panel | Ringkasan skip |
|---|---|---|
| 1. Kehidupan Kurir | 4 (gameplay motor) | Heri kurir 27 tahun menjalani rute pengiriman hariannya dengan humor khasnya. |
| 2. Warung dan Berita | 5 | Di warung, berita pembunuhan misterius membuat pengunjung takut bicara. |
| 3. Pulang ke Rumah | 5 | Heri pulang ke rumah kakak, ipar, dan keponakannya; kakak mengingatkan hati-hati. |
| 4. Tengah Malam dan Kulkas | 4 + pilihan 2 opsi | Heri membuat unggahan satire ringan soal prosedur yang berbelit. |
| 5. Pedagang Mencurigakan | 4 (gameplay jalan) | Pedagang asing tampak mengamati rumah-rumah di lingkungan yang biasanya sepi. |
| 6. Titik Merah Mainan | 5 | Di gang sore, titik laser ternyata mainan anak tetangga; Heri merasa aman lagi. |
| 7. Pengiriman Terakhir | 5 (minimal, layar hitam) | Malam di kamar, titik merah kembali lewat jendela; layar hitam; Heri bangun di isekai sebagai Porter Lv.0. |

---

## Isekai Chapter 1 — Gerbang Desa Pertama

- Tipe: gameplay (lari menghindari monster, stage 4 existing) dengan panel pembuka + penutup cutscene di gerbang desa
- Posisi: langsung setelah Prolog Chapter 7 (Heri bangun di isekai, Lv.0)
- Ringkasan skip: Heri lari ke desa terdekat menghindari monster, dihadang penjaga gerbang, lalu ditolong wanita desa yang wajahnya mirip kakaknya di bumi.

Panel pembuka (sebelum gameplay lari):

1. **Heri** (bangun di hutan asing, papan status samar melayang di depannya): "Lv.0? Porter? Ini bukan aplikasi kurir mana pun yang saya kenal."
2. **Heri** (melihat desa di kejauhan, asap dapur dan gerbang kayu): "Ada desa. Asap dapur, gerbang kayu... Orang beneran. Semoga ramah."
3. **Heri** (suara geraman dari semak di belakangnya, langsung lari): "Itu bukan kucing gang. Lari sekarang, mikirnya nanti di desa."

Gameplay: Heri lari menuju desa menghindari monster (stage 4 existing). Sampai di gerbang desa, masuk cutscene panel penutup.

Panel penutup (cutscene di gerbang desa):

1. **Penjaga Gerbang** (menghadang dengan tombak, curiga): "Berhenti. Orang asing tanpa tanda pengenal tidak boleh masuk. Dari mana kau?"
2. **Heri** (angkat tangan, napas ngos-ngosan): "Saya dari jauh. Jauh banget. Identitas saya... ketinggalan. Di dunia lain."
3. **Wanita Desa** (datang membawa keranjang, wajahnya mirip kakak Heri di bumi): "Dia tamuku. Biar dia masuk, urusannya jadi tanggung jawabku."
4. **Anak Desa** (mengintip dari balik ibunya, wajahnya mirip keponakan Heri): "Ibu, bajunya aneh. Dia pengantar dari kota ya? Bawa paket buat aku nggak?"
5. **Heri** (tercekat, monolog; menahan emosi): "Wajahnya mirip Kakak... Tenang, Heri. Nangis di gerbang itu bukan layanan prima."
6. **Wanita Desa** (menyodorkan bungkusan kecil): "Kau pengantar, kan? Antar ini ke rumah ujung desa. Upahnya makan malam."

Catatan implementasi:

- Kemiripan wajah Wanita Desa dengan kakak Heri dan Anak Desa dengan keponakannya ditunjukkan visual (desain wajah/rambut serupa, pakaian dunia isekai) — dialog tidak menyatakan mereka orang yang sama; Heri sendiri sadar mereka bukan keluarganya.
- Panel 4 gema Chapter 3 panel 1 (keponakan menanyakan paket) — disengaja sebagai pemicu ingatan rumah, bukan pengulangan klise.
- Panel 6 membuka paket pertama isekai Heri (jembatan ke gameplay antar paket berikutnya); upah makan malam menegaskan ia diterima sebagai tamu, bukan pahlawan.
- Tidak ada sosok pemindah, raja, atau tokoh berlikeness orang nyata di chapter ini.

### Catatan PROPOSED — nama usulan (BELUM dikunci, jangan dipakai di panel)

Nama proper tokoh isekai belum diputuskan pengguna. Panel di atas memakai label peran. Usulan awal untuk dipilih/diubah pengguna:

- Wanita Desa: Laras / Mira / Sinta (PROPOSED)
- Anak Desa: Bima / Dimas / Raka (PROPOSED)
- Penjaga Gerbang: Bram / Jaka / Darto (PROPOSED)

Status: PROPOSED — tidak menjadi LOCKED tanpa persetujuan pengguna.

---

## Tabel ringkas (lanjutan)

| Chapter | Panel | Ringkasan skip |
|---|---|---|
| Isekai 1. Gerbang Desa Pertama | 3 pembuka + gameplay lari (stage 4) + 6 penutup | Heri lari ke desa menghindari monster, dihadang penjaga, ditolong wanita mirip kakaknya, menerima paket pertama. |
