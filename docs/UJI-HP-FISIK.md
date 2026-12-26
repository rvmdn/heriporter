# Uji HP Fisik — Heri Porter: Antar Paket!

Paket uji untuk Guren. Isi cepat: centang **Lulus** atau **Gagal**, tulis catatan
seperlunya. Kolom kosong = belum diuji. Jangan perlu menyelesaikan semua dalam
sekali duduk — **10 menit pertama (tanda ★)** yang paling penting.

## APK yang diuji (paket ini)

| | |
|---|---|
| File | `builds/heri-porter-debug.apk` |
| Versi paket | v0.11.0 (versionCode 11) |
| Ukuran | 55.396.674 byte (±52,8 MiB) |
| SHA256 | `c375f4e7ba3acd616aa7301a4d798cedc4956dcf5f4db7fb39c60327a263f030` |
| Jenis | APK **debug** untuk uji langsung di HP — bukan file upload Play Store |

## Cara install

1. Kirim/unduh file `heri-porter-debug.apk` ke HP (chat, Drive, atau kabel USB),
   lalu buka file-nya dari notifikasi unduhan atau aplikasi Files.
2. Jika muncul peringatan install dari sumber tidak dikenal: ketuk
   **Setelan / Settings** pada dialog itu → aktifkan **Izinkan dari sumber ini**
   (Allow from this source) untuk aplikasi yang membuka file (browser/Files) →
   kembali → **Install**.
   - Jalur manual: Pengaturan → Aplikasi → Akses khusus → Install aplikasi
     tidak dikenal → pilih aplikasi pembuka file → izinkan.
   - Peringatan Play Protect "aplikasi tidak dikenal" itu wajar untuk APK debug
     di luar Play Store: ketuk **Tetap install / Install anyway** bila muncul
     (detail lengkap di bagian Play Protect di bawah).
3. **Bila install gagal** dengan pesan konflik tanda tangan / "App not installed"
   dan versi lama Heri Porter sudah terpasang: uninstall versi lama dulu
   (Pengaturan → Aplikasi → Heri Porter → Uninstall), lalu install lagi.
   ⚠️ Uninstall menghapus save lama di HP itu.
4. Buka game dari ikon **Heri Porter** di layar utama.

## Play Protect memblokir install — ini normal, begini melewatinya

Saat APK ini diinstall langsung (sideload, di luar Play Store), Google Play
Protect hampir pasti menampilkan peringatan seperti **"Aplikasi diblokir" /
"Blocked by Play Protect"** atau **"Play Protect tidak mengenali developer
aplikasi ini"**. Itu **bukan** tanda game ini berbahaya. Penyebabnya:

- APK uji ini ditandatangani *debug key* dan developer-nya belum dikenal
  Play Protect (belum pernah merilis aplikasi lewat Play Store), jadi
  Play Protect memperlakukannya sebagai aplikasi dari sumber tak dikenal.
- Play Protect memang memblokir/memperingatkan install sideload dari
  developer tak dikenal secara default, apa pun isi aplikasinya.

Kenapa aman diteruskan untuk paket uji ini: file-nya datang langsung dari
developer-nya sendiri, SHA256-nya bisa dicocokkan dengan tabel di atas, dan
APK ini tidak meminta izin apa pun (tanpa internet, kontak, lokasi, dll —
game-nya offline).

Cara melewati peringatan itu:

1. Pada dialog Play Protect, ketuk **Detail selengkapnya / More details**
   (di sebagian HP tombolnya langsung terlihat).
2. Ketuk **Tetap instal / Install anyway**, lalu lanjutkan install seperti
   biasa.
3. Bila dialognya hanya memberi pilihan **OK/Batal** tanpa "Tetap instal"
   (tergantung versi Android/HP): buka Play Store → foto profil →
   **Play Protect** → ikon roda gigi (Setelan) → matikan sementara
   **Pindai aplikasi dengan Play Protect**, install APK-nya, lalu
   **nyalakan lagi** pemindaian itu setelah install selesai. Jangan
   membiarkannya mati.

Catatan distribusi: blokir ini hanya kena install sideload APK debug.
Nanti tester yang menginstall lewat **closed test Google Play Store**
tidak akan kena peringatan ini, karena aplikasi di sana sudah melewati
peninjauan Play dan ditandatangani kunci rilis yang dikenal Play Protect.

## Info HP (isi sekali)

| | Isi |
|---|---|
| Merek & model HP | |
| Versi Android | |
| RAM / refresh rate layar (bila tahu) | |
| Baterai awal uji (%) | |
| Tanggal & lama main total | |

## A. 10 menit pertama — item kritis ★

Main dari awal: stage 1–3 tutorial motor dunia nyata → tertembak (laser di
jidat, offscreen) → masuk isekai Lv.0. Sambil jalan, nilai item ini:

| # | Item | Cara cek singkat | Hasil | Catatan |
|---|---|---|---|---|
| 1 ★ | Install & buka pertama | Install seperti di atas, buka game sampai menu utama | ☐ Lulus ☐ Gagal | |
| 2 ★ | Swipe kiri/kanan | Swipe pindah lajur beberapa kali, termasuk 2 lajur berturut-turut; terasa langsung atau telat? Salah arah? | ☐ Lulus ☐ Gagal | |
| 3 ★ | Tap skill Dash | Tap tombol skill saat Dash siap; Heri melesat & cooldown terlihat? Tombol mudah dijangkau jempol? | ☐ Lulus ☐ Gagal | |
| 4 ★ | Notch / safe-area | HUD atas (HP/EXP/skor) & tombol bawah tidak tertutup notch, punch-hole kamera, atau gesture bar | ☐ Lulus ☐ Gagal | |
| 5 ★ | Teks terbaca | Teks menu, HUD, dialog, dan Cara Main terbaca tanpa menyipit di jarak normal | ☐ Lulus ☐ Gagal | |
| 6 ★ | Audio speaker | Musik terdengar jelas dari speaker; SFX (geser, kena, ambil paket, level up) terdengar & tidak pecah | ☐ Lulus ☐ Gagal | |
| 7 ★ | Mute | Tekan mute → musik+SFX senyap; tekan lagi → suara kembali | ☐ Lulus ☐ Gagal | |
| 8 ★ | Kelancaran awal | Gerakan mulus tanpa patah-patah (stutter) di stage tutorial & isekai awal | ☐ Lulus ☐ Gagal | |
| 9 ★ | Rotasi terkunci portrait | Putar HP miring saat main → layar tetap portrait, tidak ikut berputar | ☐ Lulus ☐ Gagal | |
| 10 ★ | Crash / freeze awal | Tidak ada crash, freeze, layar hitam, atau keluar sendiri selama 10 menit pertama | ☐ Lulus ☐ Gagal | |

## B. Lanjutan — bila sempat (sesi lebih panjang)

| # | Item | Cara cek singkat | Hasil | Catatan |
|---|---|---|---|---|
| 11 | FPS stage ramai | Stage isekai yang musuh/rintangannya padat: tetap mulus atau mulai patah? (Bila HP punya overlay FPS Game Mode, catat angkanya) | ☐ Lulus ☐ Gagal | |
| 12 | Boss stage 10 | Lawan boss stage 10: kelancaran, swipe & skill tetap responsif saat serangan ramai | ☐ Lulus ☐ Gagal ☐ Belum sampai | |
| 13 | Boss stage 20 (final) | Sama seperti di atas di pertarungan terakhir | ☐ Lulus ☐ Gagal ☐ Belum sampai | |
| 14 | Tap skill Teleport | Setelah Dash berevolusi jadi Teleportasi (Lv.5): tap skill → Heri blink melewati rintangan, efek & cooldown jelas | ☐ Lulus ☐ Gagal ☐ Belum sampai | |
| 15 | Panas & baterai 10–15 menit | Main terus 10–15 menit: HP terasa hangat/panas? Di bagian mana? Baterai turun berapa %? (catat % awal–akhir) | ☐ Lulus ☐ Gagal | |
| 16 | Pause/resume | Saat main tekan Home → buka aplikasi lain sebentar → kembali ke game: lanjut dari posisi semula, tidak restart/crash, suara normal | ☐ Lulus ☐ Gagal | |
| 17 | Save setelah app di-kill | Catat stage/level/EXP sekarang → tutup paksa (recent apps → geser buang, atau Pengaturan → Paksa berhenti) → buka lagi: progres sama seperti sebelum di-kill | ☐ Lulus ☐ Gagal | |
| 18 | Crash/freeze sesi panjang | Selama sesi lanjutan tidak ada crash/freeze; bila ada, catat di stage apa & sedang apa | ☐ Lulus ☐ Gagal | |
| 19 | Audio headphone (opsional) | Musik+SFX normal di headphone/TWS, tidak delay mengganggu | ☐ Lulus ☐ Gagal ☐ Dilewati | |

## Cara lapor balik (copy, isi, kirim)

Salin blok ini ke chat, ganti yang di dalam kurung. Item yang lulus semua cukup
tulis "sisanya lulus" — fokus ke yang gagal/aneh.

```text
UJI HP HERI PORTER v0.11.0
HP: [merek model, Android berapa]
Main: [berapa menit, sampai stage berapa]
Baterai: [awal]% -> [akhir]%, HP [tidak panas / hangat / panas]

★ 10 menit pertama: [semua lulus / yang gagal: nomor + gejala singkat]
Lanjutan yang sempat dicoba: [nomor item: lulus/gagal]
Belum dicoba: [nomor item]

Masalah ditemukan:
- [stage berapa, sedang apa, yang terjadi — mis. "stage 6 swipe telat ±seperdetik"]
- [tambah baris bila perlu; tulis "tidak ada" bila bersih]

Kesan singkat: [1-2 kalimat: paling mengganggu apa, paling enak apa]
```

Bila ada crash: sebutkan stage + aksi terakhir sebelum crash, dan apakah bisa
diulang. Screenshot/video layar sangat membantu untuk masalah tampilan
(notch menutup HUD, teks kepotong).
