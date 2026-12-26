# Rilis Closed Test — Heri Porter: Antar Paket!

Dokumen final-draft persiapan closed test Google Play. Disusun 2026-12-26.
Semua langkah Play Console di bawah adalah panduan klik untuk pemilik
akun; **belum ada yang dieksekusi** — pendaftaran aplikasi, pembuatan
upload key, dan upload AAB menunggu keputusan pengguna (ditandai
⛔ KEPUTUSAN).

## 1. Fakta dasar (terverifikasi)

| Item | Nilai |
|---|---|
| Package | `com.guren.heriporter.antarpaket` (permanen setelah upload pertama) |
| Versi kode saat ini | v0.10.0 / versionCode 10; v0.11 sedang berjalan (trek art) |
| Quality gate | v0.9 final 84,6 dan v0.10 84,9 — **belum lolos gate 85** |
| Target / min SDK | API 36 / API 24, arm64, AAB |
| Iklan / IAP / analytics | **Tidak ada** — tanpa SDK iklan/IAP |
| Backend / login / akun | **Tidak ada** — save lokal `user://save.json` saja |
| Akun Play Console | Personal, dibuat setelah Nov 2023, belum pernah rilis production, kontak terverifikasi, status Trader |
| Aplikasi di Play Console | **Belum terdaftar** |
| Kewajiban closed test | **12 tester opt-in terus-menerus selama 14 hari** sebelum bisa mengajukan akses production (akun personal pasca-13 Nov 2023) |
| Target rekrutmen | **15–20 tester** (buffer dropout 3–8 orang) |
| Rating antisipasi | Remaja / 12+ (lihat draf IARC §5) |

Konsekuensi jadwal: 14 hari closed test tidak bisa dipercepat dan
hitungannya hanya berjalan selama minimal 12 tester tetap opt-in.
Tester yang opt-out di tengah tidak dihitung; bila masuk lagi,
hitungannya mulai dari nol untuk tester itu. Karena itu rekrutmen
15–20 orang dilakukan **sebelum** AAB siap, bukan sesudahnya.

## 2. Checklist Play Console langkah demi langkah

Urutan disusun supaya tidak ada langkah yang mengunci keputusan secara
tidak sengaja. Dua keputusan yang **tidak bisa diubah** setelah diambil:
package name (terkunci sejak upload pertama) dan status gratis/berbayar
(aplikasi gratis tidak bisa menjadi berbayar).

### Tahap A — Sebelum membuka Play Console

- [ ] ⛔ KEPUTUSAN: finalkan versi yang masuk closed test (menunggu
      v0.11 lolos gate, atau closed test mulai dari v0.10 dan update di
      tengah periode — update selama closed test justru dianjurkan).
- [ ] ⛔ KEPUTUSAN: package name tetap `com.guren.heriporter.antarpaket`?
- [ ] Uji APK di HP fisik selesai, temuan blocker ditutup.
- [ ] Store asset final: ikon 512×512, feature graphic 1024×500,
      minimal 2 screenshot HP (disarankan 4–8, dari build final).
- [ ] Privacy policy ter-host di URL publik (lihat §3) dan URL-nya
      sudah dites dibuka tanpa login.
- [ ] Daftar 15–20 calon tester + email Google mereka terkumpul
      **di luar repo publik ini** (lihat §6).

### Tahap B — Buat aplikasi (sekali saja)

1. Buka Play Console → **All apps** → **Create app**.
2. App name: `Heri Porter: Antar Paket!`
3. Default language: **Bahasa Indonesia (id-ID)**.
4. App or game: **Game**. Free or paid: **Free**.
5. Centang deklarasi kebijakan program developer dan hukum ekspor AS.
6. Klik **Create app**.

### Tahap C — Upload key & Play App Signing

- [ ] ⛔ KEPUTUSAN + TINDAKAN PENGGUNA: buat **upload keystore** sendiri
      dan simpan password-nya di password manager / secure storage.
      Keystore dan password **tidak boleh** masuk repo ini dan tidak
      dibuatkan oleh agen. AAB debug-signed di `builds/` bukan file
      upload.
- [ ] Saat upload AAB pertama, terima **Play App Signing** (Google
      memegang app signing key; upload key milik pengguna hanya untuk
      menandatangani upload, dan bisa di-reset lewat support bila
      hilang — tetap wajib dibackup).
- [ ] Setiap upload berikutnya wajib menaikkan `versionCode`.

### Tahap D — Isi deklarasi "Set up your app" (Dashboard)

Isi semua tugas di Dashboard sampai tidak ada yang berstatus belum:

1. **App access**: pilih "All functionality is available without special
   access" (game tanpa login).
2. **Ads**: **No**, aplikasi tidak mengandung iklan.
3. **Content rating**: isi kuesioner IARC sesuai draf §5, simpan, lalu
   terapkan rating yang keluar.
4. **Target audience and content**: ⛔ KEPUTUSAN — rekomendasi pilih
   kelompok usia **13–15, 16–17, 18+** (konsisten rating remaja/12+)
   dan jawab "tidak dirancang untuk anak" pada pertanyaan daya tarik
   anak. Jangan memilih kelompok di bawah 13 tahun kecuali siap
   mengikuti kebijakan Families secara penuh.
5. **News app**: No. **COVID-19 contact tracing**: No.
   **Government app**: No. **Financial features**: No.
   **Health app**: No.
6. **Data safety**: isi sesuai draf §4.
7. **Privacy policy**: tempel URL publik dari §3.

### Tahap E — Store listing

1. **Grow → Store presence → Main store listing**.
2. Nama, deskripsi singkat (≤80 karakter), deskripsi lengkap — draf
   ID + EN sudah ada di `docs/PLAY-STORE-CHECKLIST.md`; sesuaikan klaim
   fitur dengan build final (jangan klaim fitur yang belum ada).
3. Upload ikon 512×512, feature graphic 1024×500, screenshot HP.
4. Kategori: **Game → Casual**. Tag seperlunya (isekai, kurir, offline).
5. Contact details: email developer yang aktif (wajib; tampil publik).
   ⛔ KEPUTUSAN: email mana yang dipakai tampil publik.
6. Simpan. Listing belum tampil publik selama masih closed testing.

### Tahap F — Closed testing track

1. **Release → Testing → Closed testing** → **Create track**
   (nama bebas, mis. `Closed test pertama`), atau pakai track bawaan
   bila tersedia.
2. Tab **Testers**: buat email list baru (mis. `Tester Heri Porter`),
   masukkan email Google 15–20 tester, simpan, lalu pilih list itu
   untuk track ini.
3. Tab **Releases** → **Create new release** → upload AAB
   release-signed (upload key Tahap C).
4. Isi release name (mis. `0.11.0 closed test 1`) dan release notes
   singkat bahasa Indonesia.
5. **Save** → **Review release** → perbaiki error/warning yang muncul
   → **Start rollout to Closed testing**.
6. Tunggu review Google untuk rilis pertama (bisa beberapa hari;
   tidak ada jaminan waktu dari kami).
7. Setelah rilis aktif, salin **opt-in link** dari tab Testers
   ("Join on the web") dan kirim ke semua tester.

### Tahap G — 14 hari closed test

1. **Hari 0**: pastikan minimal 12 tester benar-benar klik opt-in dari
   link **dan** install dari Play Store dengan akun Google yang sama
   dengan email yang didaftarkan. Diundang saja tidak dihitung.
2. Hitungan 14 hari berjalan selama ≥12 tester tetap opt-in terus.
   Pantau jumlah opt-in di Play Console; bila turun di bawah 12,
   segera aktifkan tester cadangan dari daftar 15–20.
3. Kirim pengingat + pertanyaan feedback sesuai kit §6
   (hari ke-3, ke-7, ke-12).
4. Rilis minimal **1 update** selama periode ini dari feedback nyata
   (naikkan versionCode, upload ke track yang sama). Ini bukti
   pengujian nyata saat mengajukan production.
5. Catat feedback + perubahan yang dibuat — bahan jawaban kuesioner
   pengajuan production. Simpan catatan di luar repo publik bila
   memuat email/nama tester.

### Tahap H — Ajukan akses production

1. Setelah 12+ tester opt-in terus selama 14 hari, tombol pengajuan
   muncul di **Dashboard** → **Apply for production access**.
2. Jawab kuesioner pengujian dengan jujur: bagaimana tester direkrut,
   feedback utama yang masuk, perubahan yang dilakukan selama test,
   dan kenapa aplikasi siap production.
3. Tunggu review Google (estimasi kasar: beberapa hari, bisa lebih
   lama). Bila ditolak, perbaiki sesuai alasan dan ajukan lagi —
   closed test biasanya perlu dilanjutkan.
4. Setelah disetujui: **Release → Production → Create new release**,
   upload AAB final (versionCode baru), isi release notes, rollout
   bertahap (mis. mulai 20%) sambil memantau crash/ANR di Android
   vitals.

## 3. Privacy policy — siap host

Teks final-draft ada di [`docs/PRIVACY-POLICY.md`](PRIVACY-POLICY.md)
(bilingual ID/EN, jujur: tanpa pengumpulan data, tanpa iklan/IAP,
save lokal saja). Sebelum publish, isi tiga placeholder:
tanggal publikasi, nama developer, email kontak.

Opsi hosting (⛔ KEPUTUSAN pengguna):

1. **GitHub Pages dari repo ini** — Settings → Pages → deploy dari
   branch `main` folder `/docs`. URL menjadi
   `https://rvmdn.github.io/heriporter/PRIVACY-POLICY.html`
   (Markdown dirender Jekyll). Konsekuensi: seluruh folder `docs/`
   ikut terpublikasi sebagai halaman web.
2. **Situs/statis milik sendiri** — salin isi file ke halaman mana pun
   yang bisa dibuka publik tanpa login.
3. Hindari URL yang butuh login, ter-geofence, atau berupa PDF —
   Google mensyaratkan URL privacy policy aktif dan bisa dibuka publik.

Setelah URL hidup, tempel ke Play Console (Tahap D.7) dan tes buka dari
browser tanpa login.

## 4. Draf jawaban Data Safety

Sesuai build nyata: offline, tanpa SDK iklan/IAP/analytics, tanpa
backend/login, save lokal saja.

| Pertanyaan formulir | Jawaban |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| Data collected | Tidak ada |
| Data shared | Tidak ada |
| Is all user data encrypted in transit? | Tidak relevan — tidak ada transmisi data (bila formulir memaksa, jawab sesuai konteks "tidak ada data yang dikirim") |
| Can users request data deletion? | Tidak ada akun/data server; data lokal terhapus lewat clear data / uninstall (jelaskan di privacy policy) |
| Account creation | Tidak ada akun |
| Permission sensitif | Tidak ada; build tidak meminta INTERNET |

Catatan jujur: jawaban "tidak mengumpulkan data" hanya berlaku selama
build tetap tanpa SDK pihak ketiga. Menambah AdMob/IAP/analytics di
versi mendatang **wajib** memperbarui Data Safety + privacy policy
sebelum rilis versi itu.

## 5. Draf jawaban rating IARC

Kategori kuesioner: **Game**. Antisipasi hasil: **remaja / 12+**
(ESRB Teen, PEGI 12, dan padanannya). Jangan mengklaim Everyone.
Rating final ditentukan jawaban kuesioner + review, bukan oleh kami.

| Topik | Jawaban jujur | Dasar |
|---|---|---|
| Kekerasan | **Ya — kekerasan fantasi/kartun ringan** | Slime/goblin/serigala/bandit/penyihir menghadang, bola api & meteor boss, lempar paket pengalih; Heri hanya menghindar, tidak menyerang |
| Kekerasan realistis / darah / gore | **Tidak** | Tanpa darah; musuh tidak mati grafis; gunung menindih tanpa gore |
| Senjata / penembakan | **Kekerasan senjata tersirat — jawab ya bila ditanya depictions of violence** | Akhir tutorial: titik laser bergetar di jidat Heri, cut to black, satu suara tembakan offscreen, burung beterbangan. Tanpa senjata/penembak terlihat, tanpa tubuh terluka, tanpa darah — tetapi tetap adegan tertembak, jadi tidak disembunyikan dari kuesioner |
| Konten seksual / ketelanjangan | Tidak | — |
| Bahasa kasar | Tidak | Dialog bahasa Indonesia tanpa umpatan |
| Alkohol / narkoba / tembakau | Tidak | — |
| Judi / loot box / hadiah acak berbayar | Tidak | Draft skill 1-dari-3 adalah progres gameplay gratis, bukan pembelian acak |
| Pembelian dalam aplikasi | Tidak | Build ini tanpa IAP |
| Iklan | Tidak | Build ini tanpa SDK iklan |
| Interaksi antar-pengguna / UGC / berbagi lokasi | Tidak | Offline, tanpa fitur sosial |
| Akses internet tanpa batas | Tidak | Game offline |

Bila kuesioner menyediakan kolom deskripsi bebas, tulis apa adanya:
"Cartoon fantasy violence; protagonist only dodges. One non-graphic
implied shooting scene (laser dot on forehead, offscreen gunshot sound,
cut to black, no blood, no weapon or shooter shown)."

## 6. Kit rekrutmen 15–20 tester

Diperbarui dari `~/workspace/proactivity/kit-closed-test-heri-porter.md`
(target dinaikkan 15–18 → **15–20**, pertanyaan feedback disesuaikan
build tanpa iklan/IAP). Aturan privasi: **jangan kumpulkan/commit email
tester ke repo publik ini** — tabel pelacakan di bawah hanya template
kosong; salinan terisi disimpan di tempat privat milik pengguna.

### Pesan ajakan personal (siap salin)

> Halo [nama], aku lagi bikin game Android pertamaku: **Heri Porter:
> Antar Paket!** — kurir paket yang terlempar ke dunia isekai, mulai
> dari level 0, ujungnya lawan Raja Iblis.
>
> Aku butuh tester untuk closed test Google Play. Syarat dari Google:
> minimal 12 orang harus terdaftar terus selama 14 hari, jadi aku cari
> yang bersedia commit dua minggu.
>
> Yang perlu kamu lakukan cuma: klik link undangan, install dari Play
> Store, main sesekali (satu sesi 1–2 menit), dan jangan keluar dari
> program tester sebelum 14 hari selesai. Feedback jujur soal bagian
> yang membingungkan atau membosankan justru yang paling kubutuhkan.
>
> Boleh minta email Google yang kamu pakai di HP Android-mu? Nanti link
> undangannya kukirim ke situ. Makasih banyak!

### Pesan ajakan grup / broadcast (siap salin)

> Teman-teman, aku sedang menyiapkan game Android **Heri Porter: Antar
> Paket!** untuk Google Play dan butuh 15–20 tester closed test.
>
> Komitmennya ringan: install dari Play Store lewat link undangan, main
> sesekali selama 14 hari, dan tetap terdaftar sebagai tester sampai
> periode selesai (syarat Google untuk akun developer baru). Sesi
> mainnya pendek, 1–2 menit.
>
> Yang bersedia, balas pesan ini dengan email Google di HP Android
> kalian ya. Feedback paling jujur yang menang — bagian mana yang bikin
> kalian berhenti main, itu yang mau kudengar.

### Pengingat hari ke-0 (setelah link opt-in dikirim)

> Link closed test Heri Porter sudah aktif: [link opt-in]. Tolong klik
> "Become a tester", lalu install gamenya dari Play Store pakai akun
> Google yang sama dengan email yang kamu daftarkan ya — hitungan 14
> harinya baru jalan setelah minimal 12 orang opt-in. Makasih!

### Pengingat hari ke-7

> Halo, pengingat kecil: closed test Heri Porter sudah jalan seminggu.
> Tolong tetap terdaftar sampai [tanggal hari ke-14] ya, karena keluar
> di tengah membuat hitungan 14 harinya hangus. Kalau sempat, buka
> gamenya sekali lagi minggu ini dan kabari aku satu hal yang paling
> mengganggu. Makasih!

### Pertanyaan feedback (hari ke-3 dan ke-12)

1. Di menit pertama, apakah kamu langsung paham harus ngapain? Bagian
   mana yang membingungkan?
2. Adegan transisi ke isekai (laser di jidat, suara tembakan, burung
   beterbangan) — terasa jelas atau membingungkan?
3. Stage mana yang paling seru, stage mana yang bikin ingin berhenti?
   Kenapa?
4. Ada bug, lag, atau tampilan rusak di HP-mu? Sebutkan tipe HP-nya.
5. Game ini sekarang gratis tanpa iklan dan tanpa pembelian. Kalau
   nanti ada iklan rewarded opsional (mis. lanjut setelah gagal), kamu
   masih mau main lagi minggu depan atau tidak? Kenapa?

### Template tabel pelacakan (isi di salinan privat, BUKAN di repo ini)

| # | Nama | Email Google | Diundang | Opt-in | Hari ke-14 tercapai | Feedback masuk | Catatan |
|---|------|--------------|----------|--------|---------------------|----------------|---------|
| 1–20 | | | | | | | |

## 7. Titik keputusan pengguna yang tersisa

1. ⛔ Versi masuk closed test: tunggu v0.11 lolos gate 85, atau mulai
   dari v0.10 (84,9) lalu update di tengah 14 hari.
2. ⛔ Package name final `com.guren.heriporter.antarpaket` (permanen).
3. ⛔ Buat upload keystore + simpan password di secure storage sendiri.
4. ⛔ Host privacy policy di mana (GitHub Pages / situs sendiri) +
   isi nama developer & email kontak publik.
5. ⛔ Email kontak publik di store listing.
6. ⛔ Target audience: rekomendasi 13+ (13–15, 16–17, 18+).
7. ⛔ Siapa 15–20 testernya (daftar nama + email, disimpan privat).
8. ⛔ Klik final: Create app, upload AAB, rollout closed testing, dan
   Apply for production access — semua oleh pemilik akun.

## 8. Status jujur dokumen ini

- **Implemented but Not Verified**: seluruh checklist, draf Data Safety,
  draf IARC, privacy policy, dan kit rekrutmen — disiapkan dari fakta
  build/akun yang terverifikasi, tetapi belum ada satu pun langkah
  Play Console yang dieksekusi atau terverifikasi di konsol.
- **Blocked** (menunggu pengguna): upload key, hosting privacy policy,
  pendaftaran aplikasi, daftar tester.
- Rating 12+/remaja adalah antisipasi, bukan jaminan hasil IARC.
