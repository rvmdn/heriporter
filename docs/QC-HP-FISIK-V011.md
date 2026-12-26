# QC Visual HP Fisik — Heri Porter: Antar Paket! v0.11.0

- **Auditor:** Fufufafa (QC visual, `vision-agent-03`)
- **Tanggal audit:** 26 Desember 2026
- **Bukti yang diaudit (2 screenshot HP fisik pengguna):**
  1. `~/workspace/user/media_library/image/image-e0151261.png` — gameplay Stage 1, 1600×720 px
  2. `~/workspace/user/media_library/image/image-048be176.png` — dialog Google Play Protect, 720×1600 px
- **Status v0.11.0 di HP fisik: Blocked (visual).** Dua cacat blocker (pillarbox hitam + arah sprite motor) membuat tampilan di HP nyata jauh di bawah hasil render desktop Xvfb. Keduanya dikabarkan sedang diperbaiki di v0.11.1 oleh tim lain; dokumen ini adalah daftar temuan + checklist verifikasi ulangnya, bukan klaim bahwa v0.11.1 sudah lolos.
- **Batas audit (jujur):** hanya 2 gambar diam, bukan video. FPS, stutter, audio, rasa swipe, latensi sentuh, durasi panel pesan, dan animasi antarframe **tidak bisa dinilai** dari bukti ini dan tidak dinilai. Skor rubrik di bawah adalah skor *bukti screenshot saja*, bukan skor build keseluruhan, dan tidak dipakai untuk menyatakan lolos/tidak lolos quality gate ≥85.

## Pengukuran dasar dari screenshot gameplay

Angka berikut diukur langsung dari file PNG, bukan perkiraan:

| Hal | Nilai terukur |
|---|---|
| Framebuffer screenshot gameplay | 1600×720 px (landscape) |
| Area game yang benar-benar tergambar | strip ±405×720 px di tengah (rasio 9:16) |
| Bar hitam kiri / kanan | ±598 px / ±597 px |
| Porsi lebar layar yang dipakai game | **25,3%** — 74,7% layar hitam kosong |
| Framebuffer screenshot Play Protect (HP yang sama) | 720×1600 px (portrait, rasio 9:20) |
| Panel HUD atas | ±384×86 px, ±95% lebar strip, menempel ±8 px dari tepi atas |
| Tombol pause | lingkaran Ø ±36 px di dalam panel HUD kanan atas |
| Panel pesan "Nabrak! Kondisi paket 68%" | ±354×58 px, ±87% lebar strip, di dasar area game |
| Sprite Heri+motor | ±64×64 px, di lajur kanan |
| Obstacle (lubang/portal hitam) | Ø ±64 px, tepat di tengah lajur tengah |

Catatan orientasi: screenshot Play Protect membuktikan layar HP ini portrait 720×1600, sedangkan screenshot gameplay ber-framebuffer landscape 1600×720 dengan konten portrait di tengah. Artinya saat gameplay, activity/display berada dalam orientasi landscape (entah diminta game atau HP diputar dan game tidak mengunci portrait), lalu viewport portrait 9:16 di-pillarbox. Di render desktop Xvfb cacat ini tidak terlihat karena jendela render memang dibuat seukuran viewport game.

## Skor rubrik (bukti screenshot saja)

| Kategori | Skor | Dasar singkat |
|---|---:|---|
| Keterbacaan UI & teks | 55 | Teks HUD mengecil mengikuti strip 25% layar; label "Stamin" terpotong; "0/45" ambigu |
| Art direction & konsistensi visual | 68 | Background golden-hour detail dan motor merah menonjol, tetapi arah sprite, perspektif obstacle, dan skyline fantasi di stage dunia nyata tidak konsisten |
| Gameplay feel & pacing | Tidak Terverifikasi | Gambar diam; yang bisa dinilai hanya keterbacaan posisi lajur/obstacle (jelas). Pacing/FPS/swipe tidak dinilai |
| Kejelasan tutorial & cutscene | Tidak Terverifikasi | Tidak ada tutorial/cutscene di kedua screenshot |
| Feedback & juice | 55 | Pesan tabrakan terbaca, tetapi panelnya kegedean, kosong, dan tanpa penekanan visual bahaya |
| HUD & safe-area | 45 | HUD menempel tepi atas, tombol pause kecil pada skala pillarbox, safe-area notch/gesture belum terbukti |
| Kesiapan store asset | 30 | Screenshot gameplay saat ini 75% hitam — tidak layak listing; icon di dialog Play Protect terbaca cukup baik |

Tidak ada rata-rata: dua kategori tidak terverifikasi dari bukti ini, jadi rata-rata apa pun akan mengarang.

## 1. Temuan terprioritas untuk v0.11.1

### Blocker

**B1. Pillarbox hitam memakan 74,7% layar (orientasi/stretch salah di HP nyata).**
Bukti: strip game 405 px di tengah framebuffer 1600 px; bar hitam ±598 px di tiap sisi. Ini cacat yang *hanya* muncul di HP fisik — render Xvfb sebelumnya selalu seukuran viewport sehingga QC desktop tidak pernah menangkapnya. Dampak berantai: semua teks HUD, tombol pause, sprite, dan obstacle tampil pada ±25% lebar layar; keterbacaan dan target sentuh yang di desktop terlihat cukup menjadi kecil di HP. Perbaikan "portrait penuh tanpa bar hitam" di v0.11.1 harus mencakup penguncian orientasi portrait (memutar HP tidak boleh mengembalikan pillarbox), bukan hanya stretch. Perhatian rasio: desain strip 9:16 vs layar 9:20 — portrait penuh harus memilih memperluas area pandang vertikal atau crop, **bukan** stretch non-uniform yang membuat motor/lubang menjadi oval.

**B2. Sprite motor menghadap samping (ke kanan) sebagai pose berjalan/default.**
Bukti: Heri+motor di lajur kanan tampil profil samping penuh — roda depan di kanan, box paket di kiri — sementara jalan membentang vertikal ke atas. Secara visual motor terbaca sedang melaju *menyamping keluar jalan*, bukan maju mengikuti lajur. Ini juga mengaburkan pembacaan pindah lajur: pose miring/samping yang seharusnya menjadi sinyal "sedang pindah lajur" sudah dipakai saat diam di lajur. Arah perbaikan yang sedang dikerjakan (default hadap belakang-atas, miring hanya saat pindah lajur kanan, mirror untuk kiri) tepat; verifikasinya ada di checklist §2.

**B3. Play Protect memblokir install APK — blocker distribusi ke tester, bukan bug visual game.**
Bukti: dialog "Aplikasi diblokir untuk melindungi perangkat Anda", alasan eksplisit *"Play Protect belum pernah melihat aplikasi dari developer ini sebelumnya"*, dengan tombol primer besar **"Oke"** (yang membatalkan) dan opsi **"Tetap instal"** hanya berupa teks kecil di kiri. Tester awam hampir pasti menekan "Oke" dan gagal install. Ini perilaku wajar untuk APK sideload dari developer yang belum dikenal Play Protect — bukan bukti aplikasi berbahaya, dan solusinya **bukan** menyuruh tester mematikan Play Protect. Jalur yang benar: (a) untuk closed test 12 tester, distribusikan lewat track Play Console (internal/closed testing) agar dialog ini tidak muncul; (b) bila APK langsung tetap dipakai untuk uji internal, sertakan instruksi bergambar "tekan **Tetap instal**, jangan tekan Oke"; (c) jaga konsistensi signing key rilis agar reputasi developer terbentuk. Nama aplikasi dan icon tampil benar di dialog (lihat hal positif), jadi tidak ada masalah identitas aplikasi.

### Major

**M1. Teks HUD terlalu kecil pada skala HP + label "Stamin" terpotong.**
Pada strip 405 px, judul "Stage 1 Order Pertama: Gang Melati" masih terbaca, tetapi baris "49 dtk • 793 m • Reguler • Koin 0" dan label "Kondisi"/"Stamin"/"Lv.0 EXP" berada di kisaran tinggi huruf ±9–12 px pada screenshot — di HP nyata ini teks ±1% tinggi layar, harus menyipitkan mata sambil bermain. Label terbaca **"Stamin"**, bukan "Stamina": teks terpotong/tertutup bar ungu di sebelahnya. Angka "0/45" di pojok kanan bawah panel terlepas dari label EXP sehingga maknanya harus ditebak. Track bar EXP abu-abu gelap di atas panel gelap nyaris tidak terlihat kontrasnya. Sebagian masalah ukuran akan membaik sendiri setelah B1 diperbaiki (skala naik ±1,8×), tetapi pemotongan "Stamin", ambiguitas "0/45", dan kontras track EXP adalah cacat layout yang harus diverifikasi ulang setelah fix, bukan diasumsikan sembuh.

**M2. Panel "Nabrak!" kegedean, kosong, dan menutupi jalan.**
Panel ±87% lebar strip × 58 px dengan satu baris teks kecil di tengah: padding vertikalnya berlebihan sehingga terbaca seperti kotak dialog, bukan toast feedback. Posisinya di dasar area game menutupi marka lajur dan ruas jalan di belakang Heri, dan berpotensi menutupi area swipe bawah. Teksnya sendiri kontras baik (putih di atas navy gelap) dan informatif ("Kondisi paket 68%"), tetapi tidak ada penekanan bahaya (ikon/warna aksen) untuk kejadian tabrakan, dan bar "Kondisi" di HUD tetap teal tanpa perubahan warna pada 68% serta tanpa angka persen — pemain harus membaca panel untuk tahu sisa kondisi. Durasi tampil panel tidak bisa dinilai dari screenshot; masuk checklist.

**M3. Bagian atas jalan washed-out + garis horizontal; risiko keterbacaan spawn.**
Sepertiga atas area jalan tertutup kabut cahaya golden-hour dengan garis-garis horizontal halus (terbaca seperti banding overlay) dan skyline kota berkastel. Akibatnya marka lajur memudar di zona atas — persis zona tempat obstacle/musuh pertama muncul dan harus dibaca pemain. Obstacle gelap seperti lubang pada screenshot ini kontrasnya kuat, tetapi musuh/obstacle berwarna terang di zona washed-out berisiko tenggelam. Skyline berkastel juga janggal untuk Stage 1 dunia nyata "Gang Melati" (kota tujuan fantasi bocor ke stage real-world) — inkonsistensi art direction yang di render desktop mungkin terbaca sebagai "kota jauh", di HP terbaca sebagai kastel.

**M4. Identitas & perspektif obstacle ambigu: lubang atau portal?**
Obstacle di lajur tengah berupa lingkaran hitam pekat berbingkai batu, dilihat dari atas (top-down), sementara motor dilihat dari samping dan jalan dari belakang-atas. Di "Gang Melati" dunia nyata, benda ini terbaca sebagai portal fantasi, bukan lubang jalan/got/rintangan jalanan. Posisinya sendiri bagus: tepat di tengah lajur tengah, marka lajur tidak tertutup membingungkan, bayangan di bawahnya membantu membaca ketinggian. Yang perlu diputuskan tim: samakan bahasa visual obstacle stage dunia nyata dengan dunia nyata (lubang aspal, genangan, cone, dsb.) atau terima sebagai bahasa visual game — tetapi jangan biarkan pemain menebak apakah benda hitam itu harus dihindari atau dimasuki.

**M5. Safe-area belum terbukti; HUD menempel tepi, pause kecil.**
Panel HUD hanya ±8 px dari tepi atas strip dan tombol pause Ø ±36 px pada skala pillarbox — target sentuh jempol yang sempit dan rawan salah tekan/meleset saat bermain. Setelah portrait penuh, skala membesar, tetapi risiko baru muncul: kamera punch-hole/status bar di atas dan gesture bar di bawah pada layar 9:20. Screenshot gameplay tidak menunjukkan status bar maupun tombol navigasi (fullscreen), jadi perilaku safe-area di HP ini **belum terverifikasi sama sekali**. Ini kategori yang di QC desktop berulang kali ditandai "belum teruji di HP fisik" — sekarang HP fisik sudah ada, jadi wajib ditutup di v0.11.1.

### Minor

- **m1. Marka lajur sangat terang dan panjang.** Garis putus-putus krem nyaris putih mendominasi jalan gelap; keterbacaan lajur memang sangat jelas (positif), tetapi secara visual marka lebih menonjol daripada obstacle/Heri di beberapa titik dan ukurannya nyaris seragam dari atas ke bawah padahal jalan menyempit ke horizon.
- **m2. Kepadatan info HUD.** Judul stage + waktu + jarak + tipe order + koin + 3 bar dalam satu panel adalah banyak untuk dibaca sekilas saat menghindari obstacle; pertimbangkan mana yang harus selalu tampil di Stage 1 (mis. "Reguler" dan "Koin 0" kandidat disembunyikan/diperkecil), terutama setelah panel membesar di portrait penuh.
- **m3. "Koin 0" setelah 793 m.** Dari satu screenshot tidak bisa disimpulkan apakah koin memang belum spawn, terlewat, atau tidak ada di Stage 1 — dicatat sebagai pertanyaan verifikasi, bukan temuan pasti.
- **m4. Icon aplikasi di dialog Play Protect.** Wajah Heri berkacamata terbaca pada ukuran kecil (positif, sesuai arah icon close-up), tetapi badge "!" kuning menutupi sudut kanan bawah icon dan elemen portal di sisi kanan icon menyatu dengan latar gelap dialog. Cek icon di launcher HP (tanpa badge) masuk checklist.
- **m5. Sprite Heri dekat tepi vegetasi kanan.** Di lajur kanan, roda depan motor nyaris menyentuh semak tepi jalan; setelah sprite diganti hadap belakang-atas, pastikan lebar sprite + box paket tetap memberi margin visual dari tepi lajur kanan/kiri.

### Yang sudah benar (pertahankan)

- Posisi lajur terbaca tegas: Heri tepat di lajur kanan, obstacle tepat di lajur tengah, marka tidak ambigu.
- Motor merah + box paket menonjol dari jalan cokelat gelap; Heri mudah ditemukan mata.
- Obstacle hitam kontras kuat terhadap aspal dan punya bayangan penanda posisi.
- Teks pesan tabrakan kontras dan menyebut angka kondisi paket secara eksplisit.
- HUD tergrup dalam satu panel berbingkai emas yang konsisten dengan bahasa UI kayu-emas; ikon pause jelas.
- Background samping (vegetasi, rumah, cahaya sore) detail dan atmosferik — masalahnya hanya skala tampil (B1) dan zona atas (M3), bukan kualitas asetnya.
- Nama aplikasi dan icon tampil benar di dialog Play Protect.

## 2. Checklist verifikasi ulang di HP setelah fix v0.11.1 (±10 menit)

Jalankan di HP yang sama, catat Pass/Fail per item. Ambil screenshot baru pada item bertanda 📸 untuk dibandingkan dengan audit ini.

### Menit 0–2 — Install

- [ ] Install APK v0.11.1. **Pass:** terinstall sampai selesai. Bila dialog Play Protect muncul lagi, tekan **"Tetap instal"** (bukan "Oke") dan catat bahwa dialog masih muncul — itu temuan distribusi B3, bukan kegagalan fix visual.
- [ ] Cek icon di launcher/app drawer. **Pass:** wajah Heri terbaca pada ukuran icon, tidak terpotong, tidak buram.

### Menit 2–3 — Orientasi & portrait penuh (B1)

- [ ] 📸 Buka game, masuk gameplay Stage 1, ambil screenshot. **Pass:** screenshot portrait (720×1600), area game mengisi ≥95% lebar layar, **tidak ada bar hitam kiri/kanan** (bar tipis atas/bawah untuk rasio hanya boleh bila memang disengaja dan dicatat).
- [ ] Putar HP ke landscape saat gameplay, lalu kembalikan portrait. **Pass:** game tetap portrait (terkunci) atau kembali portrait penuh tanpa pillarbox; tidak macet di tampilan strip tengah.
- [ ] Perhatikan bentuk motor dan obstacle lubang. **Pass:** tidak gepeng/oval memanjang — portrait penuh bukan hasil stretch paksa.

### Menit 3–5 — HUD, teks, safe-area (M1, M5)

- [ ] Baca HUD dari jarak main normal tanpa mendekatkan HP. **Pass:** judul stage, waktu/jarak/koin, dan label bar terbaca sekilas.
- [ ] Cek label stamina. **Pass:** terbaca utuh "Stamina" (atau label pendek yang disengaja), tidak terpotong bar.
- [ ] Cek "0/45" dan bar EXP. **Pass:** jelas angka itu milik EXP dan track bar terlihat kontrasnya.
- [ ] Cek tepi atas/bawah. **Pass:** panel HUD tidak tertutup kamera/status bar; panel pesan dan tombol tidak tertutup gesture bar/tombol navigasi.
- [ ] Tekan tombol pause dengan jempol saat gameplay berjalan, lalu resume. **Pass:** sekali tekan langsung pause, sekali tekan lanjut; tidak perlu menekan dua kali/mengincar.

### Menit 5–8 — Sprite motor & keterbacaan jalan (B2, M3, M4)

- [ ] 📸 Diam di satu lajur ±5 detik, ambil screenshot. **Pass:** motor menghadap belakang-atas (searah jalan ke atas), bukan profil samping.
- [ ] Pindah lajur ke kanan, lalu ke kiri, masing-masing beberapa kali. **Pass:** pose miring hanya muncul *selama* pindah lajur (mirror benar untuk kiri), dan motor kembali hadap belakang-atas begitu sampai di lajur tujuan.
- [ ] Amati obstacle/musuh yang baru muncul di bagian atas jalan. **Pass:** terlihat jelas sejak muncul di zona terang atas, tidak tenggelam dalam kabut cahaya.
- [ ] Cek margin lajur tepi: berdiam di lajur paling kanan dan paling kiri. **Pass:** sprite + box paket tidak menempel/menembus vegetasi tepi jalan.

### Menit 8–9 — Feedback tabrakan (M2)

- [ ] Sengaja tabrak obstacle sekali. **Pass:** pesan "Nabrak! Kondisi paket …%" muncul terbaca, tidak menutupi Heri, dan hilang sendiri dalam beberapa detik (catat kira-kira berapa detik).
- [ ] Selama panel pesan tampil, coba swipe pindah lajur. **Pass:** swipe tetap responsif, panel tidak memblokir input.
- [ ] Cek bar Kondisi setelah tabrakan. **Pass:** penurunan bar terlihat jelas dibanding sebelum tabrakan.

### Menit 9–10 — Bukti & catatan akhir

- [ ] 📸 Ambil 1 screenshot gameplay bersih (tanpa panel pesan) untuk kandidat store asset. **Pass:** portrait penuh, Heri + obstacle + HUD terlihat, tidak ada bar hitam.
- [ ] Catat hal di luar jangkauan audit screenshot ini bila terasa: stutter/FPS drop, audio, rasa swipe. Tulis apa adanya (mis. "swipe kiri kadang telat") — ini data baru yang tidak bisa dinilai dari gambar.
- [ ] Laporkan hasil per item Pass/Fail + screenshot baru. **Kriteria v0.11.1 dinyatakan menutup temuan audit ini:** B1 dan B2 Pass, dan tidak ada Fail baru pada M1/M5. B3 hanya tertutup bila distribusi pindah ke track Play Console, bukan oleh perubahan APK semata.
