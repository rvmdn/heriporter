# Riset Play Protect + Langkah Closed Test — Heri Porter: Antar Paket!

Disusun Masanis (riset) 2026-12-26. Melengkapi
[`RELEASE-CLOSED-TEST.md`](RELEASE-CLOSED-TEST.md) dengan sumber resmi
Google; draf jawaban Data Safety/IARC, kit rekrutmen, dan teks privacy
policy tetap di dokumen lama, tidak diduplikasi di sini.

Konteks dari tugas (bukan hasil verifikasi konsol oleh riset ini):
aplikasi sudah terdaftar draft di Play Console, package
`com.guren.heriporter.antarpaket`, Game, Free, bahasa Indonesia; akun
personal dibuat setelah 13 Nov 2023 dan belum pernah rilis production.

## Perbedaan/koreksi terhadap RELEASE-CLOSED-TEST.md

1. **Status aplikasi berubah**: dokumen lama §1/§8 menyebut "belum
   terdaftar" dan Tahap B "Create app" masih menunggu. Sekarang aplikasi
   sudah terdaftar draft, jadi Tahap B selesai; checklist di bawah mulai
   setelah pendaftaran.
2. **Nama menu Play Console diperbarui** sesuai halaman bantuan resmi
   saat ini: **Test and release > Testing > Closed testing** (bukan
   Release > Testing), dan deklarasi di **Monitor and improve > Policy
   and programs > App content**. Sumber:
   https://support.google.com/googleplay/android-developer/answer/9845334
   dan https://support.google.com/googleplay/android-developer/answer/9859455
3. **Privacy policy juga wajib ditautkan di dalam aplikasi**, bukan hanya
   URL di Play Console/store listing — berlaku walau aplikasi tidak
   mengakses data pribadi/sensitif. Dokumen lama hanya menyebut URL
   publik. Sumber:
   https://support.google.com/googleplay/android-developer/answer/9859455
4. **Urutan prasyarat target audience**: sebelum mengisi Target audience
   and content, deklarasi Ads, instruksi App access, dan privacy policy
   harus sudah ada. Dokumen lama menaruh target audience sebelum privacy
   policy. Sumber:
   https://support.google.com/googleplay/android-developer/answer/9859655
5. **Data safety wajib untuk closed testing** (pengecualian hanya
   internal testing). Bahkan aplikasi tanpa pengumpulan data tetap wajib
   mengisi form + privacy policy. Sumber:
   https://support.google.com/googleplay/android-developer/answer/10787469
6. **Opt-in link hanya tampil bila status aplikasi "Published"**; status
   Draft/Pending publication tidak menampilkan opt-in link. Setelah
   publish test pertama, link bisa butuh beberapa jam sampai tersedia.
   Dokumen lama tidak menyebut syarat ini. Sumber:
   https://support.google.com/googleplay/android-developer/answer/9845334
7. **Internal testing bisa dimulai sebelum app setup selesai** dan
   direkomendasikan Google sebagai langkah awal; closed testing baru
   bisa dimulai setelah app setup lengkap. Ini opsi tambahan yang tidak
   ada di dokumen lama — berguna untuk uji HP fisik tanpa sideload
   sambil deklarasi dilengkapi, tetapi internal test **tidak** menghitung
   syarat 12 tester/14 hari. Sumber:
   https://support.google.com/googleplay/android-developer/answer/14151465?hl=en
8. **Review pengajuan production**: Google menyatakan biasanya ≤7 hari,
   bisa lebih lama (dokumen lama: "beberapa hari" tanpa angka resmi).
   Sumber:
   https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

Selebihnya isi dokumen lama (12 tester/14 hari, rekrut 15–20, upload key
milik pengguna, draf IARC/Data Safety) konsisten dengan sumber resmi di
bawah.

---

## (a) Play Protect dan APK sideload debug-signed

### Kenapa muncul peringatan/blokir — fakta terverifikasi

Play Protect adalah perlindungan bawaan terhadap malware/unwanted
software di perangkat Android dengan Google Play services, dan melakukan
pemeriksaan keamanan saat instalasi, termasuk aplikasi dari luar Google
Play. Jenis prompt resminya berbeda-beda, dan penyebabnya menentukan
apakah bisa dilanjutkan:

| Prompt | Penyebab resmi | Bisa lanjut? |
|---|---|---|
| **App scan recommended** — "Play Protect hasn't seen this app before…" | Aplikasi belum pernah dilihat Play Protect; pemeriksaan saat instalasi atas aplikasi tak dikenal untuk malware/permission sensitif | Ya: ketuk **Scan app** untuk mengirim info aplikasi ke Google untuk dipindai sebelum instal; alternatifnya **Don't install app** |
| **Send app for security check** — "This app is unknown to Play Protect…" | Aplikasi tidak dikenal Play Protect | Ya: **Send this time** / **Always send unknown apps** membuat notifikasi hilang; **Don't send** juga pilihan |
| **App blocked to protect your device** | Aplikasi dari sumber sideload internet (browser, aplikasi pesan, file manager) yang mendeklarasikan permission sensitif `RECEIVE_SMS`, `READ_SMS`, `NOTIFICATION_LISTENER`, atau `ACCESSIBILITY` — otomatis diblokir karena sering disalahgunakan untuk penipuan finansial | Tidak ada tombol lanjut pada prompt ini; solusinya di sisi developer (permission minimum) atau banding |
| **Harmful app blocked** | Aplikasi teridentifikasi sebagai Potentially Harmful Application (kategori malware/mobile unwanted software) | Prompt hanya berisi **Got it**; tidak ada jalur "tetap instal" resmi — developer dapat mengajukan banding bila merasa keliru |
| **Built for older Android** | `targetSdkVersion` lebih dari 2 versi di bawah API perangkat | Peringatan saja |

Sumber tabel:
https://developers.google.com/android/play-protect/warning-dev-guidance

Catatan jujur soal "debug-signed": halaman resmi di atas **tidak**
menyebut tanda tangan debug sebagai penyebab blokir tersendiri.
Penyebab yang terdokumentasi adalah sumber sideload + aplikasi belum
dikenal Play Protect (belum pernah dipindai/dilihat), permission
sensitif, atau deteksi harmful. **Asumsi** (masuk akal, bukan klaim
Google): APK debug-signed Heri Porter yang dibagikan sebagai file akan
selalu masuk kategori "unknown app" karena sertifikat debug tidak
terdaftar ke developer terverifikasi dan build-nya belum pernah dilihat
Play Protect, sehingga prompt scan/unknown hampir pasti muncul di HP
tester. Game ini menurut dokumen lama tidak meminta permission sensitif
bahkan tidak INTERNET, jadi kategori blokir permission sensitif
seharusnya tidak terpicu — bila prompt yang muncul adalah "Harmful app
blocked", itu false positive yang jalurnya banding, bukan bypass.

### Cara melewati secara sah (untuk tester yang percaya sumbernya)

1. Pastikan file APK benar-benar dari Guren (kanal yang dikenal), bukan
   tautan acak — pola penipuan APK lewat chat adalah alasan utama
   proteksi ini ada.
2. Izinkan instal dari sumber tersebut di perangkat (pengaturan
   "Install unknown apps" per aplikasi penginstal, mis. Files/Chrome).
   *Catatan: langkah menu persisnya bervariasi per merek Android dan
   tidak diverifikasi dari halaman resmi dalam riset ini.*
3. Saat prompt Play Protect muncul:
   - "App scan recommended" → ketuk **Scan app**, tunggu hasil pindai,
     lalu lanjutkan instal bila lolos.
   - "Unknown app / send for security check" → **Send this time**.
   - Bila ada opsi **More details → Install anyway** ("Tetap instal")
     pada peringatan yang sifatnya caution, tester yang memahami risiko
     dapat memilihnya. Google mendokumentasikan tombol **Install
     anyway** untuk instal dari developer belum terverifikasi setelah
     alur lanjutan diaktifkan (lihat poin 4). Sumber:
     https://support.google.com/android/answer/17588095
   - "Harmful app blocked" / blokir permission sensitif → **jangan**
     dipaksa; laporkan teks prompt persisnya ke Guren untuk banding
     Play Protect. Sumber:
     https://developers.google.com/android/play-protect/warning-dev-guidance
4. Kebijakan baru yang perlu diwaspadai: Android developer verification
   mensyaratkan aplikasi didaftarkan developer terverifikasi sebelum
   bisa diinstal di perangkat Android bersertifikat; pengguna yang tetap
   ingin instal dari developer belum terverifikasi harus mengaktifkan
   **Settings > System > Developer options > Allow apps from unverified
   developers**, dengan jeda keamanan 24 jam, lalu tetap mengetuk
   **Install anyway**. Sumber:
   https://support.google.com/android/answer/17588095
   **Belum terverifikasi** kapan kebijakan ini berlaku penuh untuk
   perangkat/region tester di Indonesia; perlakukan sebagai risiko
   jadwal sideload, bukan kepastian hari ini.
5. **Jangan** menyuruh tester mematikan Play Protect sebagai prosedur
   standar. Itu menghilangkan perlindungan utama perangkat dan pola yang
   sama dipakai penipu; jalur sahnya adalah scan/install anyway di atas,
   atau distribusi lewat Play (di bawah).

### Apakah closed testing Play Store bebas blokir/warning itu?

**Fakta**: aplikasi yang diinstal dari Google Play (termasuk closed
testing) tidak melewati jalur sideload "unknown app": tester opt-in
lalu instal dari Play Store, dan APK final ditandatangani Google dengan
app signing key lewat Play App Signing. Play Protect tetap menjalankan
pemeriksaan keamanan atas aplikasi Play Store sebelum diunduh dan
memindai perangkat secara berkala; aplikasi yang terdeteksi harmful
tetap bisa diperingatkan/dinonaktifkan/dihapus. Sumber:
https://support.google.com/googleplay/android-developer/answer/9842756
dan https://developers.google.com/android/play-protect/warning-dev-guidance

**Kesimpulan (inferensi dari fakta di atas)**: untuk Heri Porter,
distribusi closed testing praktis bebas dari prompt sideload
unknown-app/scan-recommended dan kebutuhan "Tetap instal" — tester
cukup klik opt-in link dan instal seperti aplikasi Play biasa. Ini
bukan jaminan mutlak bebas semua peringatan: bila build terdeteksi
harmful (false positive), Play Protect tetap bisa bertindak, tetapi
jalur penyelesaiannya review/banding di Play Console, bukan membebani
tester. Syaratnya tester memakai akun Google yang sama dengan email
yang didaftarkan dan benar-benar opt-in (lihat checklist).

---

## (b) Checklist dari aplikasi terdaftar draft menuju closed test

Prasyarat umum: aplikasi sudah terdaftar (selesai). Dashboard memandu
tugas wajib; tugas yang belum selesai bisa membuat tombol **Create new
release** nonaktif. Sumber:
https://support.google.com/googleplay/android-developer/answer/9859454
dan https://support.google.com/googleplay/android-developer/answer/9859348?hl=iw

### 1. Complete setup — deklarasi App content

Lokasi: **Monitor and improve > Policy and programs > App content**.
Sumber:
https://support.google.com/googleplay/android-developer/answer/9859455

- [ ] **Privacy policy URL** — prasyarat: halaman privacy policy sudah
      ter-host publik. Syarat resmi: URL aktif http/https dengan SSL
      valid, bisa dibuka worldwide tanpa geofence/login, halaman web
      standar non-editable (bukan PDF), spesifik untuk aplikasi ini.
      Wajib walau tidak ada data yang diakses, dan juga ditautkan di
      dalam aplikasi. ⛔ KEPUTUSAN PENGGUNA: hosting di mana (opsi di
      dokumen lama §3), nama developer + email kontak di teksnya.
- [ ] **Ads declaration** — jawab No (tanpa SDK iklan). Deklarasi wajib;
      aplikasi beriklan mendapat label "Contains ads".
- [ ] **App access / Sign-in details** — game tanpa login: nyatakan
      seluruh fungsi bisa diakses tanpa akses khusus (bila ada bagian
      terkunci login, wajib beri kredensial reviewer).
- [ ] **Target audience and content** — prasyarat: Ads, App access, dan
      privacy policy sudah diisi (lihat koreksi #4). ⛔ KEPUTUSAN
      PENGGUNA: kelompok usia (rekomendasi dokumen lama 13–15, 16–17,
      18+). Memasukkan anak <13 memicu kewajiban Families policy penuh.
      Sumber:
      https://support.google.com/googleplay/android-developer/answer/9859655
- [ ] **Content rating (IARC)** — isi kuesioner kategori Game dengan
      email korespondensi IARC, jawab akurat (draf jawaban dokumen lama
      §5), submit; rating dari otoritas rating muncul dan ditampilkan
      Google Play. Aplikasi tanpa rating ("Unrated") bisa dihapus dari
      Google Play. Sumber:
      https://support.google.com/googleplay/android-developer/answer/9859655
- [ ] **Data safety** — prasyarat: privacy policy sudah ditambahkan.
      Wajib untuk closed testing, termasuk aplikasi yang tidak
      mengumpulkan data (form + privacy policy menyatakan tidak ada data
      dikumpulkan/dibagikan; draf dokumen lama §4). Data yang hanya
      diproses lokal di perangkat tidak perlu dideklarasikan sebagai
      collected. Sumber:
      https://support.google.com/googleplay/android-developer/answer/10787469
- [ ] Deklarasi lain yang muncul di Dashboard/App content (mis. News,
      Government, Financial, Health — jawab No sesuai fakta game) —
      selesaikan semua tugas wajib sampai Dashboard bersih. *Daftar
      persisnya mengikuti yang ditampilkan konsol untuk aplikasi ini;
      tidak diverifikasi langsung dalam riset ini.*

### 2. Store listing

Lokasi: **Grow users > Store presence > Store listings / Main store
listing**. Listing dipakai bersama semua track termasuk testing.
Sumber:
https://support.google.com/googleplay/android-developer/answer/9859152?hl=en-GB

- [ ] Nama aplikasi (≤30 karakter), deskripsi singkat (≤80), deskripsi
      lengkap (≤4.000) bahasa Indonesia.
- [ ] Ikon, feature graphic, dan 2–8 screenshot HP (prasyarat: aset
      final dari build yang akan diuji).
- [ ] Kategori Game → Casual + tag seperlunya.
- [ ] Contact details: email kontak wajib dan tampil publik.
      ⛔ KEPUTUSAN PENGGUNA: email mana yang tampil publik.

### 3. Upload key + Play App Signing + AAB release-signed

- [ ] ⛔ KEPUTUSAN + TINDAKAN PENGGUNA: buat **upload keystore** sendiri
      (RSA ≥2048 bit, format .jks/.keystore), simpan file + password di
      secure storage/password manager, jangan masuk repo. Upload key
      yang hilang/terkompromi bisa di-reset lewat Play Console, tetapi
      tetap wajib dibackup. AAB debug-signed bukan file upload.
- [ ] Tandatangani AAB rilis dengan upload key itu. Saat rilis pertama
      dibuat, ikuti instruksi konfigurasi **Play App Signing**: Google
      memegang app signing key dan menandatangani APK final ke
      perangkat; aplikasi baru otomatis terdaftar Play App Signing
      dengan kunci buatan Google menurut halaman resmi saat ini.
      Sumber:
      https://support.google.com/googleplay/android-developer/answer/9842756
- [ ] Prasyarat build: package `com.guren.heriporter.antarpaket`
      (permanen sejak upload pertama; package tidak bisa dihapus/dipakai
      ulang), `versionCode` naik setiap upload, target API memenuhi
      syarat Google Play. Sumber:
      https://support.google.com/googleplay/android-developer/answer/9859152?hl=en-GB

Opsi percepatan (tidak menggantikan closed test): **internal testing**
bisa dimulai sebelum app setup lengkap, maksimal 100 tester, build
biasanya tersedia dalam hitungan menit/detik — cocok untuk uji HP fisik
tanpa sideload Play Protect sambil deklarasi dilengkapi. Tester yang
opt-in internal tidak eligible menerima closed/open test sampai opt-out
dari internal. Sumber:
https://support.google.com/googleplay/android-developer/answer/9845334
dan https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

### 4. Closed testing track + tester

Prasyarat: app setup lengkap (closed testing baru bisa dimulai setelah
itu). Sumber:
https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

- [ ] **Test and release > Testing > Closed testing** — track closed
      test awal sudah tersedia; buat track tambahan hanya bila perlu
      (**Create track**).
- [ ] Tab **Testers** (**Manage track**): pilih metode **Email** (buat
      email list, maks 2.000 alamat per list; CSV menimpa isi lama dan
      tidak boleh UTF-8 BOM) atau **Google Groups** (anggota grup saja
      yang bisa bergabung, tanpa batas ukuran; anggota harus join grup
      sebelum opt-in). Isi juga feedback URL/email yang tampil di
      halaman opt-in tester, lalu **Save changes**. ⛔ KEPUTUSAN
      PENGGUNA: daftar 15–20 tester (email Google mereka, disimpan
      privat di luar repo publik) dan metode email list vs Google Group.
      Sumber:
      https://support.google.com/googleplay/android-developer/answer/9845334
- [ ] Buat rilis: **Create new release** di track closed testing →
      upload AAB (langkah 3) → nama rilis + release notes (≤500
      karakter per bahasa) → **Save as draft**/**Next** → perbaiki
      error (warning boleh lanjut) → **Start rollout** ke closed
      testing. Prasyarat: store listing + deklarasi review sudah siap;
      tidak ada rilis menggantung lain. Sumber:
      https://support.google.com/googleplay/android-developer/answer/9859348?hl=iw
- [ ] Tunggu review/publish: opt-in link hanya tampil saat status
      aplikasi **Published**, dan setelah publish test pertama link bisa
      butuh beberapa jam tersedia untuk tester. Sumber:
      https://support.google.com/googleplay/android-developer/answer/9845334
- [ ] Kirim **opt-in link** (shareable link di tab Testers) ke tester.
      Setiap tester wajib klik link dan opt-in dengan akun Google yang
      terdaftar, lalu instal dari Play Store; aplikasi closed test tidak
      bisa ditemukan lewat pencarian Play sebelum production, jadi link
      ini satu-satunya pintu masuk. Sumber:
      https://support.google.com/googleplay/android-developer/answer/9845334

### 5. 14 hari closed test

- [ ] Minimal **12 tester opt-in terus-menerus selama 14 hari**
      sebelum apply production; saat apply pun minimal 12 tester harus
      masih opt-in dan sudah opt-in terus 14 hari sebelumnya. Tester
      yang opt-out sebelum 14 hari tidak dihitung; opt-in lagi berarti
      hitungan 14 hari berurutan mulai ulang untuk tester itu.
- [ ] Ingatkan tester untuk tetap opt-in ≥14 hari, beri instruksi
      pengujian + kanal feedback yang jelas, catat feedback (wajib
      diringkas saat apply production), dan tindak lanjuti dengan update
      selama periode test. Sumber:
      https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

### 6. Apply for production access

Prasyarat: syarat 12 tester/14 hari terpenuhi; Production dan
pre-registration nonaktif sampai syarat terpenuhi.

- [ ] **Dashboard > Apply for production**, jawab tiga bagian:
      "About your closed test" (rekrutmen, engagement, ringkasan
      feedback + cara mengumpulkannya), "About your app/game" (target
      audience, keunikan game, estimasi instal tahun pertama), "About
      your production readiness" (perubahan dari hasil test, alasan
      siap production). Perubahan tidak tersimpan bila keluar tanpa
      **Next**/**Apply**.
- [ ] Review Google biasanya ≤7 hari, bisa lebih lama; hasil dikirim
      via email ke pemilik akun. Bila diminta testing tambahan (tester
      <12 atau engagement kurang), lanjutkan closed test lalu apply lagi.
- [ ] Setelah disetujui: akses **Test and release > Production** (dan
      open testing) terbuka; buat rilis production dengan AAB
      versionCode baru. Sumber:
      https://support.google.com/googleplay/android-developer/answer/14151465?hl=en

### Ringkasan keputusan pengguna yang menghalangi jalan

1. ⛔ Upload keystore: buat + simpan password sendiri (langkah 3).
2. ⛔ Privacy policy: hosting URL publik + nama developer/email di teks,
   plus tautan di dalam aplikasi (langkah 1).
3. ⛔ Daftar tester 15–20 orang + metode email list/Google Group
   (langkah 4).
4. ⛔ Target audience (rekomendasi 13+) dan email kontak publik store
   listing (langkah 1–2).
5. ⛔ Klik final pemilik akun: submit deklarasi, rollout closed testing,
   Apply for production.

## Status kejujuran

- **Implemented & Verified** (dari halaman resmi Google yang dibuka
  2026-12-26): jenis prompt Play Protect + penyebabnya, syarat
  12 tester/14 hari, prasyarat urutan deklarasi, syarat privacy
  policy/Data safety, mekanisme email list/Google Group/opt-in link,
  Play App Signing, dan alur apply production.
- **Implemented but Not Verified**: penerapan ke akun/konsol Guren
  (riset ini tidak membuka Play Console), menu "Install unknown apps"
  per merek HP, dan kapan Android developer verification berlaku penuh
  di Indonesia.
- **Asumsi ditandai eksplisit** di teks: kaitan debug-signed dengan
  status unknown app, dan kesimpulan praktis bebas prompt sideload di
  closed testing.
