# Heri Canon + UI Ornate v0.8 — catatan integrasi (artis, 2026-12-26)

## Identitas canon (WAJIB, ganti desain lama syal oranye/jaket teal/tanpa kacamata)
Rambut hitam berantakan, kacamata hitam persegi signature selalu terlihat (termasuk gagang dari belakang-3/4), kepala besar agar terbaca di HP.
- Isekai: kemeja krem, harness+sabuk utilitas kulit cokelat berpouch, jubah marun trim+emblem emas, celana gelap, boots cokelat, ransel porter kulit+bedroll.
- Dunia nyata: hoodie zip merah-hitam logo kubus putih, cargo hitam, fingerless gloves, sneakers, ransel cokelat logo kubus putih.

## Aset `assets/sprites_v8_canon/` (transparan, despill magenta)
Gameplay back-3/4: `heri_run_back.png` (430x640, dasar run/idle lajur), `heri_dash.png`, `heri_hit.png`, `heri_motor.png` (dunia nyata naik matic belakang-atas).
Depan: `heri_front_isekai.png`, `heri_front_real.png`, `heri_bust_real.png` (ikon menu).
**Idle front-view frame animation (prioritas penyederhanaan pengguna):**
- `heri_idle_isekai_0..5.png` + `heri_idle_isekai_strip.png` (2574x617, 6 frame 428x617, kaki sejajar): 0 netral, 1 napas masuk, 2 kedip, 3 betulkan kacamata, 4 jubah berkibar, 5 netral kepala miring. Loop saran: 0-1-0-2(kedip singkat)-0-4-5, frame 3 sesekali (tiap ~6-8 dtk) sebagai aksen.
- `heri_idle_real_0..5.png` + strip (2148x624, frame 358x624): 0 netral, 1 napas, 2 kedip, 3 betulkan kacamata, 4 jempol, 5 melambai. Untuk menu/result/draft/shop/cutscene depan.
- Pakai AnimatedSprite2D/SpriteFrames dari frame satuan atau AtlasTexture dari strip; pivot bawah-tengah (kaki) agar tidak melompat.
Audit: contact sheet `_contact_sheet.png` termasuk baris ukuran lajur ~150px — gagang kacamata terbaca di run/dash, kacamata penuh terbaca di idle depan.
Catatan: pose run_back ransel tertutup jubah (emblem emas dominan) — konsisten konsep konversi; ransel+bedroll jelas di front/idle/dash.
**Parts skeleton: TIDAK dibuat** — sesuai penyederhanaan pengguna (frame animation lebih cepat); potongan parts dari pose utuh tidak bersih karena jubah/ransel/harness saling menutup. Parts lama `assets/parts_v8/heri_*` adalah desain SALAH (syal) dan harus dihapus implementer dari game.

## UI ornate `assets/ui_v8/` (tambahan, transparan, tanpa teks terbakar)
- Node medallion 3 status (pusat kosong untuk ikon skill): `node_owned.png` (hijau segel centang), `node_available.png` (emas glow), `node_locked.png` (batu abu gembok). ~420px, tampil ~110-140px.
- Header ribbon cabang: `ribbon_blue.png` (Kabur Cepat), `ribbon_green.png` (Licin/Mengelak), `ribbon_brown.png` (Porter Tangguh) 671x256, teks di atasnya; 9-slice margin saran kiri/kanan 90, atas/bawah 40 (ekor ribbon jangan ikut stretch).
- `panel_parchment.png` 1024x445 kayu ukir+perkamen filigree emas sudut, gem merah atas-tengah; 9-slice margin saran 110 semua sisi (sudut filigree utuh, tengah perkamen stretch).
- Kartu draft ornate: `draft_card_green.png`, `draft_card_brown.png` 560x891, gem berlian atas; jangan stretch vertikal berlebihan (ornamen bawah), skala uniform.
- `btn_hex_glow.png` 412x420 tombol heksagonal/octagon gem teal glow emas, pusat kosong untuk ikon; `banner_red.png` 831x260 tombol banner merah filigree (Kembali/CTA), 9-slice kiri/kanan 120.
- Glow medallion/tombol menyatu di aset; tepi alpha hasil despill, audit di contact sheet di atas latar teal.

## Run lurus dari belakang (koreksi pengguna 2026-12-26)
- `heri_run_straight_0..5.png` (460x660/frame, kaki baseline y=650, pivot bawah-tengah) + `heri_run_straight_strip.png` (2760x660): lari LURUS menjauhi kamera dari belakang-atas untuk gameplay utama lajur. Ransel porter+bedroll di tengah punggung, jubah marun trim emas berkibar dua sisi, gagang kacamata terlihat di sisi telinga.
- Loop 0-1-2-3-4-5 pada 9-11 fps (saran 10 fps; naikkan mengikuti kecepatan lajur). Frame 3-5 mirror 0-2 agar kaki bergantian antar-stride; emblem emas terbaca di frame 0/3/5, tertutup lipatan jubah di 1/2/4.
- Sprite nyamping lama `heri_run_back.png` dipakai pindah lajur kanan, mirror untuk kiri (urusan kode).
