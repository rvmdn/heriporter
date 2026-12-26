# TODO Dummy World — Guild / Plaza / Jalan Kerajaan

Dibuat: 2026-12-27 (instruksi Guren)
Status: **PRIORITAS TERAKHIR** — belum dikerjakan.

## Gate mulai (wajib)

- [ ] 14 item utama di `docs/TODO-REVIEW-HP-2026-12-27.md` selesai dan
      terverifikasi (termasuk rebuild + push GitHub), **atau** Guren secara
      eksplisit memerintahkan mulai lebih awal.
- [ ] Skeleton manusia bersama sudah terverifikasi (sheet + strip + QC),
      karena NPC guild/plaza memakai skeleton dan part yang sama.
- Selama gate belum terpenuhi: jangan mulai riset/prototype, jangan alihkan
  agent dari tugas utama. Scheduler 2 jam wajib menghormati urutan ini.

## Tujuan

Hub idle kecil yang hidup ala simulasi WorldBox dalam lingkup sempit:

1. **Guild** — tempat ambil misi. NPC berjalan-jalan sendiri berdasarkan
   parameter sederhana; pemain men-drag Heri mendekati NPC lalu interaksi,
   menggantikan menu misi statis.
2. **Plaza / desa** — perluasan pola yang sama, NPC lebih banyak.
3. **Stage jalan kerajaan** — menghindari pejalan kaki, kereta kuda, dan
   halangan sejenis di jalan dalam kerajaan.

Loop akhir: ambil misi di guild → antar paket (stage jalan kerajaan/hutan)
→ kembali ke guild.

## Bukan tujuan

- Bukan duplikasi WorldBox penuh (ribuan agent, peradaban, diplomasi).
- Bukan AI generatif/ML di dalam game. NPC memakai agent-based simulation
  sederhana: state machine + skor kebutuhan/trait (utility AI ringan).
- Bukan mengganti gameplay lane utama; ini hub + variasi stage.

## Prinsip desain

- NPC jalan ke waypoint **bermakna** (rak paket, meja resepsionis, papan
  misi, meja minum, sumur, gerbang), bukan acak tanpa tujuan.
- NPC pemberi misi radius geraknya kecil, berpenanda, berhenti dan menghadap
  Heri saat Heri dekat. Pemain tidak boleh mengejar NPC misi keliling ruangan.
- Parameter NPC data-driven (resource/JSON): peran, titik jangkar, radius,
  kecepatan, sifat (rajin/santai/sosial), jadwal state. Tuning tanpa ubah kode.
- Keputusan NPC di-tick 2–4x/detik bergiliran, bukan tiap frame.
- Semua klaim selesai memakai status jujur: Implemented & Verified /
  Implemented but Not Verified / Partially Implemented / Blocked.
- Preview visual ditampilkan ke Guren tiap ada perubahan tampilan.
- QC independen gate ≥85, tidak ada kategori <75, maksimal 2 siklus revisi
  per unit lalu eskalasi ke Guren.

---

## Fase 1 — Riset & keputusan arsitektur

Peran usulan: Masanis (riset), Ganjar (arsitektur Godot), Fufufafa (QC
rancangan), Wowo (review kritis/koordinasi). Peran fleksibel mengikuti
ketersediaan; catat aktivitas nyata di Mission Control per peran.

- [ ] Riset pola agent simulation skala kecil: utility AI, state machine,
      kebutuhan/trait, waypoint graph vs NavigationAgent2D di Godot.
      Output: ringkasan sumber + rekomendasi, bukan salinan mentah.
- [ ] Riset kontrol drag mobile portrait: joystick relatif vs drag-follow
      vs tap-to-move; pastikan jari tidak menutupi Heri dan prompt interaksi
      tidak terpicu tidak sengaja.
- [ ] Keputusan sudut pandang guild/plaza: 3/4 dari atas (butuh animasi
      jalan/idle 4 arah: depan, belakang, kanan, kiri mirror) vs side-view
      interior (reuse animasi lane lebih banyak, plaza kurang natural).
      Usulan default: 3/4. Keputusan final Guren sebelum art final.
- [ ] Audit skeleton bersama untuk kebutuhan 4 arah: part mana bisa dipakai
      ulang, animasi apa yang harus ditambah per karakter manusia.
- [ ] Rancangan data NPC: skema parameter, contoh 3 NPC (resepsionis,
      porter rajin, petualang santai), dan aturan state-nya.
- [ ] Rancangan performa: target NPC guild 8–15, plaza 20–40; tick
      bergiliran, spatial check sederhana, Y-sort, culling di luar layar.
- [ ] Dokumen hasil riset + keputusan arsitektur di `docs/`, cross-review
      tim sampai gate, lalu ringkasan keputusan untuk Guren.

## Fase 2 — Dummy World (prototype pengetesan, sebelum art final)

Dummy dibuat terpisah dari gameplay utama agar kegagalan tidak merusak build
yang sudah jalan. Visual dummy boleh kotak/kapsul/warna polos berlabel;
yang diuji adalah perilaku, bukan keindahan.

- [ ] Scene dummy terpisah (mis. `scenes/dummy_world/`) + cara membuka dari
      menu debug; tidak mengubah alur stage utama.
- [ ] Ruangan guild dummy: lantai, dinding, furnitur kotak berlabel
      (meja resepsionis, papan misi, rak paket, meja minum) + collision.
- [ ] 8–12 NPC dummy memakai skeleton bersama bila sudah siap, jika belum
      kapsul berlabel peran. Parameter dari data Fase 1.
- [ ] State NPC minimal: idle, jalan ke waypoint, kerja di titik jangkar,
      ngobrol berpasangan, duduk/istirahat. Transisi dari skor
      kebutuhan × trait + sedikit acak.
- [ ] Heri bisa di-drag bergerak bebas di ruangan, collision furnitur/dinding,
      animasi jalan/idle mengikuti arah gerak.
- [ ] Proximity interaction: masuk radius NPC → prompt muncul; tap prompt →
      dialog dummy; NPC berhenti dan menghadap Heri selama dialog.
- [ ] Misi dummy: ambil misi dari resepsionis → objective berubah → kembali
      lapor → misi selesai. Membuktikan loop guild tanpa menu statis.
- [ ] Debug overlay jujur: state + parameter NPC terpilih, jumlah NPC aktif,
      FPS nyata. Seed acak deterministik agar bug perilaku bisa direproduksi.
- [ ] Uji perilaku otomatis/manual tercatat: NPC tidak stuck >10 detik,
      tidak tembus furnitur, tidak berkerumun di satu titik permanen,
      prompt hanya untuk NPC terdekat, dialog tidak bisa dipicu dari jauh.
- [ ] Uji performa di resolusi/rasio HP umum (portrait fleksibel, safe area)
      dan catat FPS nyata; jangan klaim lancar tanpa angka.
- [ ] **Gate evaluasi dummy:** kirim preview video/screenshot + laporan
      hasil uji ke Guren. Lanjut ke art guild asli hanya setelah Guren
      menyetujui perilaku dummy-nya; bila ditolak, revisi perilaku di dummy,
      bukan menambal di art final.

## Fase 3 — Guild asli

- [ ] Art guild final selevel style game terkini: ruangan, furnitur, papan
      misi, pencahayaan; NPC manusia dari skeleton bersama + part kostum
      per peran, proporsi konsisten dengan Heri.
- [ ] Animasi NPC 4 arah (atau sesuai keputusan Fase 1): idle, jalan,
      kerja, ngobrol, duduk; strip animasi ditunjukkan untuk QC.
- [ ] NPC peran nyata: resepsionis guild (pemberi misi), porter lain,
      petualang, penjaga; dialog humanis anti-klise (skill dialog yang ada),
      locale ID/EN lengkap.
- [ ] Misi guild terhubung data stage nyata: ambil misi → stage tujuan
      terbuka/terpilih → selesai → lapor dan terima reward; state tersimpan
      di save (termasuk migrasi save lama).
- [ ] Tutorial singkat interaksi drag + prompt (panel visual catchy,
      konsisten dengan tutorial utama), bisa dilewati.
- [ ] Responsive portrait semua rasio target, tidak ada UI terpotong.
- [ ] Smoke test: ambil misi, batalkan, lapor, save/load di tengah misi,
      keluar-masuk guild berulang tanpa NPC hilang/dobel.
- [ ] QC independen gate ≥85 + preview ke Guren sebelum klaim selesai.

## Fase 4 — Plaza / desa

- [ ] Peta plaza/desa: gerbang, sumur, toko, papan pengumuman, rumah;
      waypoint bermakna per peran (pedagang di toko, penjaga patroli
      gerbang, warga ke sumur, anak bermain di area aman).
- [ ] 20–40 NPC dengan tick bergiliran + culling; ukur FPS nyata di target
      HP menengah, turunkan jumlah/tick bila perlu berdasarkan data.
- [ ] Variasi sifat terlihat: yang sosial sering ngobrol, yang rajin sering
      bolak-balik kerja, yang santai sering duduk. Bukan sekadar beda warna.
- [ ] Jadwal sederhana (opsional, hanya bila dummy membuktikan perlu):
      pagi ramai di pasar, malam sepi/lampu menyala. Jangan tambah sistem
      siang-malam penuh tanpa kebutuhan gameplay.
- [ ] Interaksi NPC plaza: dialog ambient, petunjuk misi, toko bila ada
      keputusan desainnya; NPC penting tetap mudah ditemukan (penanda).
- [ ] QC gate ≥85, preview, uji HP fisik bila tersedia.

## Fase 5 — Stage jalan dalam kerajaan

Memakai sistem lane stage yang sudah ada; yang baru perilaku halangannya.

- [ ] Halangan pejalan kaki: searah lambat (disalip), lawan arah (mendekat
      cepat), penyeberang dengan telegraph berhenti + menoleh sebelum
      menyeberang. Parameter: kecepatan, ragu-ragu, kesadaran (minggir
      kaget bila Heri dash terlalu dekat).
- [ ] Kereta kuda: lebar 2 lajur, panjang, lambat; telegraph suara lonceng/
      debu; rig kuda sederhana + roda berputar; celah lolos selalu ada.
- [ ] Halangan lain: lapak pasar/gerobak statis 1 lajur, barisan prajurit
      patroli berpola ritmis, porter lain searah sebagai balapan kecil.
- [ ] Aturan konsekuensi: orang kota bukan musuh. Tabrakan = tersandung,
      kondisi paket turun, combo putus, reputasi turun — bukan mati.
      Near-miss memberi EXP/combo, konsisten inti Heri naik level dari
      menghindar.
- [ ] Aturan keadilan spawn: tidak menutup semua lajur bersamaan tanpa
      telegraph; hitbox lebih kecil dari visual; kepadatan naik bertahap
      per segmen stage; pola spawn bisa diuji dengan seed.
- [ ] Balancing: kepadatan, kecepatan, dan reward near-miss diuji lewat
      playtest tercatat, bukan perasaan; sesuaikan dari data tabrakan/
      penyelesaian.
- [ ] Art jalan kerajaan: bangunan, lapak, bendera, warga; skala karakter
      mengikuti chart skala yang sudah disetujui.
- [ ] Smoke test + QC gate ≥85 + preview tiap perubahan tampilan.

## Fase 6 — Integrasi & rilis

- [ ] Loop penuh guild → stage jalan kerajaan/hutan → guild terhubung
      tanpa menu misi statis sebagai jalur utama (menu boleh jadi fallback
      aksesibilitas bila Guren menyetujui).
- [ ] Save/load, locale ID/EN, responsive UI, dan tutorial konsisten di
      semua layar baru.
- [ ] Regresi stage lama: gameplay lane, boss, rating 5 bintang, dan save
      lama tidak rusak oleh sistem baru.
- [ ] Rebuild APK/AAB, hash terverifikasi, QC independen gate ≥85,
      uji HP fisik dicatat jujur (belum uji = Implemented but Not Verified).
- [ ] Push GitHub + Release hanya setelah build terverifikasi.
- [ ] Update dokumentasi proyek + memory: status akhir, keputusan yang
      dikunci Guren, dan sisa pekerjaan yang belum selesai.

## Risiko utama & mitigasi

- **Art 4 arah membengkak** → dummy dulu, keputusan sudut pandang di Fase 1,
  skeleton + part bersama, animasi dipakai ulang semua manusia.
- **NPC terlihat bodoh/acak** → waypoint bermakna, state berbasis peran,
  gate evaluasi dummy oleh Guren sebelum art final.
- **Pemain frustrasi mengejar NPC misi** → radius kecil, penanda, NPC
  berhenti saat Heri dekat.
- **Performa plaza di HP menengah** → tick bergiliran, culling, target NPC
  berdasarkan pengukuran FPS nyata, bukan asumsi.
- **Stage kerajaan tidak adil** → aturan spawn + telegraph + hitbox kecil,
  balancing dari data playtest.
- **Scope creep jadi WorldBox penuh** → batas lingkup di dokumen ini;
  fitur simulasi baru butuh keputusan Guren tersendiri.

## Keputusan menunggu Guren (tidak menghalangi Fase 1–2)

- Sudut pandang guild/plaza final: **3/4 dari atas** (diputuskan Guren
  2026-12-27). Konsekuensi: 3 set part terarah per karakter
  (depan/selatan, belakang/utara, samping mirror); dummy Fase 2 tidak
  menunggu art 3 arah lengkap. Karakter tidak harus sejajar/sama tinggi
  dengan Heri; beda tinggi alami, yang penting proporsional (aturan
  Guren 2026-12-27).
- Kontrol gerak final: usulan drag joystick relatif.
- NPC pemberi misi: usulan radius gerak kecil (bukan diam total).
- Plaza/desa masuk versi yang sama dengan guild, atau menyusul setelah
  guild terbukti enak.
