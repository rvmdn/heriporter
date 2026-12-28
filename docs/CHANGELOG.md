## v0.13.44 — Integrasi audio aganim
- Paket audio aganim (CC0, sintesis original, 889 KB) terintegrasi:
  5 BGM Ogg loop utuh (menu, gameplay isekai, boss, cutscene/dialog,
  Bumi) + 10 SFX (klik UI, dash lajur, blink, koin, antar sukses,
  tabrakan, near-miss, game over, stage clear, panel) di
  `assets/audio_aganim/` beserta LICENSE + manifest.
- State musik baru: dialog/story/intro -> BGM cutscene lembut,
  stage Bumi -> BGM earth, isekai/boss/menu seperti sebelumnya;
  crossfade 1,2 dtk dipertahankan. Volume mengikuti saran manifest
  (target -12 dB, cutscene -14 dB, offset SFX per event).
- SFX lama tanpa padanan (klakson, mesin, tembakan, lempar, batu,
  gunung, boss hit, upgrade) dipertahankan. Dialog story membuka
  dengan SFX panel; hasil stage sukses memakai fanfare stage clear.
- Preview previews/v01344/ (menu, bengkel BGM cutscene, pengaturan
  audio). Kualitas musikal/volume speaker HP belum terverifikasi —
  uji dengar Guren di HP fisik.

## v0.13.43 — Story selaras lore terkunci Panca Loka §1.15
- Audit cutscene vs canon terkunci 2026-12-28: teks playable
  dibersihkan dari canon lama (Jambu Mana -> Biji Savit,
  jenderal Pride/tujuh dosa -> empat jenderal penyakit sosial
  mantan pejabat Savitania-Batuvara bermutasi mana pekat,
  ending tidak lagi menyebut jenderal sebagai bawahan Jacko).
- Lore ditanam di scene existing tanpa CG baru: pengumuman
  istana mengkambinghitamkan Raja Iblis (isekai), parade
  menjelaskan mana napas pohon dipadatkan jadi biji Savit
  hingga udara menipis dan lampu redup, patroli Stage 17/19
  disebut "yang disebut pengawal Raja Iblis", reveal ending
  mempertanyakan siapa untung menyalahkan Benua Kelam.
- Resepsionis Serikat kini bernama Aline (sheet profil) dan
  memperkenalkan diri di VN pendaftaran.
- Codex locale/data, fallback game_data/main/stages, dan
  docs/SEMUA-PERCAKAPAN-CUTSCENE.md diselaraskan. Visual CG
  §7 tetap TODO; reveal Joyo pertengahan cerita belum
  diimplementasikan. Uji HP fisik menunggu Guren.

## v0.13.42 — Background bengkel crop manual center
- Koreksi visual arahan Guren: crop background bengkel v0.13.40/
  v0.13.41 tidak terpusat (rak perkakas di kiri, wajah bocor di
  tepi kanan, hasil shear tetap tidak sesuai). Aset
  `assets/bengkel_v40/bengkel-bg.jpg` diganti crop-copy manual
  terpusat dari panel kiri sheet Fufa (depan bengkel kayu,
  subjek di tengah frame, rasio 9:16, dari atas panel) disimpan sebagai aset
  720x1280, tanpa shear/transform miring. Preview
  previews/v01342/ (720x1280 + 720x1600). Uji HP fisik
  menunggu Guren.

## v0.13.41 — Background bengkel diluruskan
- Koreksi visual arahan Guren: background scene bengkel kayu
  v0.13.40 terlihat miring (rak perkakas menurun ke kanan).
  Aset `assets/bengkel_v40/bengkel-bg.jpg` diluruskan dengan
  shear vertikal 0,05 (sisi kanan naik ±36 px) lalu crop/resize
  kembali ke kanvas 720x1280; garis vertikal perkakas tetap
  vertikal, rak kini horizontal. Smoke 468/468. Preview
  previews/v01341/ (720x1280 + 720x1600). Uji HP fisik
  menunggu Guren.

## v0.13.40 — Canon Joyo-Fufa: jembatan desa -> kota -> Serikat
- Scene bengkel kayu 28 panel ID+EN sebelum Stage 11: Fufa
  pendiam jawaban pendek diperkenalkan duluan, Pak Joyo muncul
  dari aktivitas harian, punchline kemiripan wajah dengan
  pilihan dialog "Loh, Pak Jok..." / "Loh, Pak Mul..." / abaikan,
  lalu titipan ukiran ke pembeli di kota + saran daftar Porter
  di Serikat Pekerja. Alur Stage 11 first-clear kini: bengkel
  (desa) -> transisi gelap T4 perjalanan -> VN pendaftaran
  Serikat Pekerja -> kontrak pertama. Identitas rahasia
  Joyo/Fufa tidak diungkap (reveal pertengahan cerita).
- Dialog kepala ekspresi pertama terintegrasi ke kode (bukan
  mockup): bg bengkel, chatbox krem berbingkai emas 9-slice,
  portrait kepala di bingkai foto, plat nama fleur-de-lis per
  karakter, segitiga lanjut — semua aset Guren. Ekspresi
  Joyo/Fufa di-crop dari panel kanan sheet profil mereka
  (8 ekspresi masing-masing); kepala Heri dari chibi existing
  (sheet ekspresi Heri resolusi besar belum ada).
- Locale 1059 kunci berpasangan, smoke 467/467, preview
  previews/v01340/ (720x1280 + 720x1600 + EN). Uji HP fisik
  menunggu Guren.

  di-mirror (flip_h) menghadap kiri ke Heri — tangan terbuka
  mengarah ke lawan bicara/tengah, clipboard di sisi luar;
  sebelumnya tangan mengarah keluar layar kanan.
- Portrait VN bukan full-body lagi: bust crop pusar-ke-atas
  (AtlasTexture region atas aset) diperbesar, dasar bust
  tenggelam di belakang chatbox; tombol pilihan jawaban turun
  ke area torso agar tidak menimpa wajah.
- Chatbox VN semi-transparan (alpha kertas 0,80): dasar bust
  dan interior samar terlihat menembus, teks tetap terbaca
  (QC preview ID + EN teks terpanjang).
- Smoke 462/462 (check baru mirror+bust+alpha chatbox),
  preview previews/v01339/ (720x1280 + 720x1600 + EN).
  Uji HP fisik menunggu Guren.


## v0.13.39 — VN Serikat: mirror resepsionis + bust + chatbox transparan


## v0.13.38 — VN Serikat Pekerja: pendaftaran Porter Stage 11
- Stage 11 pre menjadi scene visual novel full-screen: interior
  Serikat Pekerja aset Guren (image-ceb633e4), portrait Heri kiri
  + resepsionis kanan (image-34b48bc8, full-body transparan),
  pembicara terang/lawan redup, kotak dialog + plat nama di
  bawah, tap/Lanjut, Lewati = ringkasan tetap di scene.
- Naskah pendaftaran 25 panel ID+EN: Serikat menaungi pekerjaan
  non-combat (Porter/Pengangkut/Pengrajin/Pengumpul/Pekerja
  Gudang), Heri fokus Porter, satu pilihan jawaban Heri, kartu
  anggota, quest Pengiriman Pertama. Pelajaran baca resi
  (nomor urut, cap satu kiri bawah) dipertahankan dari beat lama
  sebagai fondasi bukti sabotase Stage 15-16; nada diremehkan
  kurir senior diganti sambutan hangat resepsionis.
- Layer gameplay disembunyikan selama VN (sprite lane tidak
  bocor), font panel panjang adaptif, aset assets/serikat_v38/
  masuk include export kedua preset.
- Locale valid 1025 kunci berpasangan, smoke 461/461, preview
  previews/v01338/ (720x1280 + 720x1600 + EN). Uji HP fisik
  menunggu Guren.


## v0.13.37 — Logika titip segel Velyn Stage 19
- Perbaiki ambiguitas pre2-pre4 (ID+EN, tanpa panel baru): Velyn
  datang sendiri menitipkan segel karena party-nya masuk gerbang
  depan dan pasti digeledah di bawah pengawasan sosok di
  singgasana; Heri lewat rute suplai sebagai porter tidak
  diperiksa, segel disimpan lalu diantar ke tangan Velyn di dalam.
- docs/SEMUA-PERCAKAPAN-CUTSCENE.md diregenerasi, locale valid,
  smoke 454/454, preview previews/v01337/.


## v0.13.36 — Cutscene teks Stage 1-20 + transisi gelap T1-T8
- Dialog pre/post first-clear data-driven semua Stage 1-20
  (`stage_dialog_lines`), boss/parade/ending existing dipertahankan;
  replay + Order Harian tidak diganggu, Lewati = summary anti-spoiler.
- T1 malam pertama rumah wanita desa (gate9 lama dibuang), T2-T8
  screen gelap teks saja; migrasi save lama intro_progress aman.
- Beat Serikat Stage 11 + tanam baca resi, Laras 12, Bram/Taji +
  surat wanita desa 14, interlude sabotase 16 (sebab sandera +
  aturan/biaya teleport PROPOSED), Velyn memberi segel 19, ending
  menyebut sabotase/bukti + gelar dari Velyn (spine mimic tetap).
- Locale ID+EN berpasangan, smoke 453/453, preview previews/v01336/.
- Visual CG/bust pembicara baru menyusul; uji HP fisik menunggu Guren.


## v0.13.11 — Stamina lari/jalan, profil mount, istirahat, desa prototype
- Mode LARI (1,22x, stamina lari drain 6/dtk) / JALAN (0,62x+bonus mount,
  regen 14/dtk sambil main); stamina lari TERPISAH dari stamina skill
  Dash/Teleport; habis -> auto-jalan, lari terkunci sampai >=20.
- Profil: slot mount/tas/sepatu/syal-jubah/skin; mount metadata
  data/equipment.json (gerobak 180 koin +18 stamina +7% jalan; kuda
  300 +30 +12%), beli/pakai koin, save mount_owned/equipped aman.
- Istirahat 🌳: scene duduk bawah pohon, stamina lari pulih penuh,
  biaya 8 detik jadwal in-game, pertama ditonton 2,5 dtk lalu skippable.
- Desa Embun prototype (Implemented but Not Verified final): satu map,
  tap/drag jalan, idle napas, NPC wanita+anak+penjaga idle skeleton
  LOKAL existing (bukan skeleton Muzan — belum gate), interaksi
  Rumah Wanita/Gerbang.
- QC independen siklus 9: 85,2 lolos gate 85 (intro 89, jalan 85,
  stamina-profil 85, istirahat 86, desa prototype 81). Desa tetap
  prototype teknis skeleton lokal, bukan visual final/Muzan.
