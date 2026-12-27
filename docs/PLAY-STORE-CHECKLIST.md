# Checklist Google Play — Heri Porter: Kang Paket

Status (diperbarui 2026-12-27): **MVP closed-test. BELUM siap upload.**
Akun Play Console personal pasca-Nov 2023, belum pernah rilis production
(terkonfirmasi di konsol 2026-12-25), jadi closed test 12 tester/14 hari
wajib. Aplikasi **sudah terdaftar** di Play Console sebagai draft/setup
pada 2026-12-26 (package `com.guren.heriporter.antarpaket`, bahasa
default Indonesia, tipe Game, Free); belum ada upload, pengisian store
listing, publikasi, atau submit review, dan closed test belum dimulai.
Build terverifikasi terkini v0.13.7 (QC independen 87,0, smoke 350/350,
naik GitHub). Export preset Android tidak mengaktifkan permission apa
pun (dicek 2026-12-27: tidak ada `permissions/*=true`), konsisten
dengan jawaban Data Safety "tidak mengumpulkan data".
Blocker tersisa: uji ulang perangkat fisik versi terkini, production
upload key (AAB saat ini debug-signed, bukan file upload), privacy
policy URL publik, pengisian IARC/Data Safety/store listing,
rekrutmen 12+ tester, lalu closed test 14 hari.

## Yang sudah ada di repo ini

- [x] Proyek Godot 4.8, target SDK 36, min SDK 24, arm64, AAB via Gradle.
- [x] Ikon 512×512, feature graphic 1024×500, 8 phone screenshot
      720×1280 di `store-assets/` — diregenerasi v0.13.7
      2026-12-27 Wowo (menu footer v0.13.7, motor, gameplay
      isekai, hasil layer isekai 5★, CG kolor, skill tree, bos
      golem, cara main; feature graphic latar gerbang desa —
      gunung/portal ending keluar dari semua aset store karena
      spoiler). QC di `store-assets/QC-V0137.md`. Render desktop —
      validasi/ganti screenshot perangkat fisik sebelum listing
      publik. Finishing v0.13.7: 8 shot dirender ulang dari
      build v0.13.7 nyata (footer menu native, judul HUD bos
      phone-07 utuh); re-QC independen `docs/QC-V0137-INDEPENDEN.md`.
- [x] Draft store listing ID + EN (di bawah).
- [x] Draft privacy policy + jawaban Data Safety (di bawah).
- [x] Game offline, tanpa iklan/IAP/analytics di build ini.
- [x] Terverifikasi 2026-12-26 dari APK v0.5.0: manifest tidak meminta
      INTERNET (hanya DUMP khas debug), jadi jawaban Data Safety "tidak
      mengumpulkan data" sesuai build nyata. Aset store sesuai spek Play:
      ikon 512×512, feature graphic 1024×500, screenshot 720×1280
      (render desktop v0.5.0; ganti screenshot HP fisik sebelum listing
      publik).

## Yang HARUS dilakukan pengguna (tidak bisa didelegasikan)

1. **Akun Play Console** — SUDAH dimiliki pengguna: akun **personal**,
   dibuat **setelah November 2023**, **belum pernah rilis ke production**
   (dikonfirmasi pengguna 2026-12-25). Biaya pembuatan akun US$25 bukan
   blocker. Konsekuensinya kewajiban closed test di poin 4 **berlaku**.
2. **Production upload key** — buat keystore sendiri, simpan password di
   password manager, JANGAN commit ke repo:
   ```bash
   keytool -genkeypair -v -keystore heri-porter-upload.keystore \
     -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```
   Lalu isi di export preset AAB (Release keystore/alias/password) atau
   lewat Play App Signing. AAB debug-signed di `builds/` hanya bukti jalur
   build, **bukan** file upload.
3. **Uji perangkat fisik** — install `builds/heri-porter-debug.apk` di HP
   Android arm64, mainkan stage 1, 4, dan 20; catat FPS/kenyamanan swipe.
4. **Closed test (WAJIB)** — karena akun personal dibuat setelah Nov 2023
   dan belum pernah rilis production, Google mewajibkan minimal **12 tester
   opt-in terus selama 14 hari** di closed testing sebelum bisa mengajukan
   akses production. Siapkan 15–18 tester (buffer dropout) memakai kit
   rekrutmen yang sudah ada di
   `~/workspace/proactivity/kit-closed-test-heri-porter.md`, minta mereka
   benar-benar main dan memberi feedback, dan perbarui build selama masa
   test.
5. **Privacy policy URL publik** — host draft di bawah di URL yang bisa
   dibuka publik (mis. GitHub Pages / situs sendiri), masukkan ke Play
   Console.
6. **Kuesioner rating IARC + Data Safety + target audience** di Play
   Console (jawaban disiapkan di bawah; pengisian final oleh pemilik akun).

## Store listing draft

> **USANG (ditandai 2026-12-26):** deskripsi di bawah ini sudah
> digantikan `docs/STORE-LISTING-DRAFT.md` dan **tidak boleh dipakai**
> untuk pengisian Play Console — masih menyebut "kalahkan Raja
> Iblis"/"beat the Demon King" dan "paket segel terakhir", padahal
> Heri tidak menyerang dan yang tertindih gunung hanya klon Raja
> Iblis (aturan spoiler LOCKED pengguna 2026-12-26 23:31: teks
> publik hanya "menghadapi", tanpa klaim mengalahkan Raja Iblis
> asli, tanpa spoiler klon). Dipertahankan hanya sebagai arsip.

**Nama aplikasi:** Heri Porter: Kang Paket (keputusan pengguna
2026-12-26, menggantikan "Heri Porter: Antar Paket!"; judul sama
di semua bahasa termasuk EN). Nama listing di Play Console masih
judul lama — **diganti saat pengisian listing nanti**, jangan
diubah sekarang di luar langkah itu.
**Package:** `com.guren.heriporter.antarpaket` (ganti sebelum upload pertama
bila ingin domain lain — package tidak bisa diubah setelah publish).

### Bahasa Indonesia

Deskripsi singkat (≤80 karakter):
> Kurir dunia nyata, porter isekai Lv.0. Antar paket, kalahkan Raja Iblis!

Deskripsi lengkap:
> Heri cuma kurir motor biasa — sampai satu order terakhir mengubah
> segalanya. Terbangun di dunia lain sebagai porter level 0, dia harus
> mengantar paket antar desa, naik level dari nol, dan akhirnya menghadapi
> Raja Iblis — bertahan menghindar sampai portal dimensional terbuka.
>
> • 20 stage cerita lengkap: tutorial kota Indonesia → isekai → boss final
> • Kontrol satu tangan: geser untuk pindah lajur
> • 3 tipe paket: reguler, mendesak, rapuh
> • Event pelanggan yang relate: COD, pin alamat bergeser, hujan, gerbang
> • Naik level & skill: Dash berevolusi jadi Teleportasi, Perisai Paket, Lempar Paket
> • Upgrade tas, sepatu, dan jubah porter
> • Order harian setelah tamat
> • Offline, ringan, tanpa iklan di versi ini

### English

Short description:
> Real-world courier, isekai porter Lv.0. Deliver packages, beat the Demon King!

Full description:
> Heri was an ordinary motorcycle courier — until one last delivery changed
> everything. Waking up in another world as a level-0 porter, he must
> deliver packages between villages, level up from nothing, and face the
> Demon King with one final sealed package.
>
> • 20-stage story arc: Indonesian city tutorial → isekai → final boss
> • One-thumb controls: swipe to change lanes
> • 3 package types: regular, urgent, fragile
> • Relatable customer events: COD, shifting address pins, rain, gates
> • Level up & skills: Dash evolving into Teleport, Package Shield, Package Throw
> • Upgrade your porter bag, shoes, and cloak
> • Daily orders after the ending
> • Offline and lightweight

Kategori: Game → Casual (alternatif: Arcade). Tag: isekai, kurir, porter,
casual, offline.

## Privacy policy draft (offline / no-data)

> **Kebijakan Privasi — Heri Porter: Antar Paket!**
> Terakhir diperbarui: [tanggal publish]
>
> Game ini berjalan sepenuhnya offline. Kami tidak mengumpulkan, menyimpan
> di server, atau membagikan data pribadi apa pun. Progres permainan
> (koin, level, stage, pengaturan suara) hanya tersimpan lokal di perangkat
> Anda dan terhapus bila aplikasi di-uninstall atau data aplikasi
> dibersihkan. Game ini tidak menampilkan iklan, tidak memiliki pembelian
> dalam aplikasi, dan tidak menggunakan analytics atau SDK pihak ketiga
> pada versi ini. Bila versi mendatang menambahkan layanan semacam itu,
> kebijakan ini akan diperbarui sebelum versi tersebut dirilis.
>
> Kontak: [email developer]

## Jawaban Data Safety (Play Console)

- Apakah aplikasi mengumpulkan/membagikan data pengguna? **Tidak.**
- Data yang dikumpulkan: tidak ada. Data yang dibagikan: tidak ada.
- Enkripsi saat transit: tidak relevan (tidak ada transmisi data).
- Penghapusan data: data lokal terhapus saat uninstall; tidak ada akun.
- Permission Android: tidak ada permission berbahaya; internet tidak
  diminta di build ini.

## Persiapan rating IARC

Jawab jujur di kuesioner; antisipasi rating **remaja/12+**, jangan klaim
Everyone:

- Kekerasan fantasi ringan kartun: slime/goblin menghadang, bola api boss,
  lempar paket; tanpa darah/gore, musuh tidak mati secara grafis.
- Adegan cerita: karakter utama tertembak di akhir tutorial — disajikan
  non-grafis (titik laser bergetar di jidat, cut to black, satu suara
  tembakan offscreen, burung beterbangan, paket di aspal; tanpa darah,
  tanpa senjata/penembak terlihat, tanpa tubuh terluka). Titik laser +
  suara tembakan tetap kekerasan senjata tersirat, jadi rating remaja
  tetap diantisipasi meski tanpa gore.
- Tidak ada: judi, loot box, konten seksual, bahasa kasar, alkohol/narkoba,
  pembelian dalam aplikasi, iklan, interaksi pengguna/UGC, berbagi lokasi.

## Rencana monetisasi (BELUM diimplementasikan — sengaja)

Build closed-test ini tanpa SDK iklan/IAP agar Data Safety bersih dan
retensi terukur dulu. Setelah soft launch dan retensi terbukti:

1. Rewarded ads (AdMob): lanjut setelah gagal, koin ×2 — selalu opt-in.
2. IAP kecil: hapus iklan, skin motor/jubah kosmetik.
3. Jangan interstitial agresif; jangan pay-to-win; jangan loot box.
Menambah SDK berarti memperbarui privacy policy + Data Safety + rating.

## Urutan rilis yang disarankan

1. Uji APK debug di perangkat fisik → perbaiki temuan.
2. Pastikan tipe/tanggal/akses production akun Play Console yang sudah ada + buat upload key (pengguna).
3. Upload AAB release-signed ke **closed testing**, undang 15–18 tester.
4. Jalankan closed test wajib 14 hari (12+ tester opt-in terus) + minimal satu update dari feedback.
5. Setelah 14 hari: ajukan production access, jawab pertanyaan closed test dengan jujur.
6. Soft launch Indonesia; ukur retensi D1/D7, crash, rating sebelum
   mempertimbangkan iklan berbayar untuk akuisisi.
