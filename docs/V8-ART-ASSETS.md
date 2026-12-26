# v0.8 Art Assets — Premium Style Pass (`bg_v8/`, `ui_v8/`, `sprites_v8/`)

Status: **Implemented but Not Verified di engine** — aset + audit visual selesai,
integrasi kode adalah tugas berikutnya (dokumen ini tidak mengubah gameplay).
Acuan: `concepts/media-generation-edit-this-premium-fantasy-mobi-0-*.webp`
(golden hour god rays, kota berkabut di ujung rute, rune lajur bercahaya,
kunang-kunang/lentera, palet teal-oranye-ungu, HUD kayu-emas, tombol lingkaran).

> **Aturan konsistensi style karakter (pengguna, 2026-12-26)** — detail di
> `CODEX-DUNIA-SEASON-1.md` §1.8: satu bahasa style untuk semua karakter
> (party, istana, musuh, NPC) agar tidak terasa tempelan; portrait boleh
> detail/keren, sprite in-game chibi mengikuti proporsi Heri canon;
> portrait dan sprite adalah dua render desain yang sama (siluet, palet,
> kostum, penanda identitas konsisten); skala relatif tetap chart yang ada;
> karakter baru wajib lolos cek konsistensi berdampingan dengan Heri
> sebelum masuk game.
Generate: `media.image_gen` 4 plate kosong (isekai, dunia nyata, boss, UI kit
green-screen) → potong/tile/chroma-key/tint lokal `tools/make_v8_assets.py`
(PIL, reproducible), audit `tools/make_v8_preview.py`.
Sheet mentah di `assets/bg_v8/_raw/` + `assets/ui_v8/_raw/` dan file `_*.png`
**jangan ikut export**.

Geometri dipertahankan dari v0.6/v0.7: portrait 720×1280, jalan x=84..636,
lajur 180/360/540, pembatas x=270/450. Semua tile utama 720×600 seamless
vertikal (bukti `_tile_test.png`, garis merah = seam), gambar 3 salinan
bertumpuk offset `y = -600 + fmod(scroll_px, 600)`.

## Background (`assets/bg_v8/`, 16 file, ±2,9 MB)

| Aset | Ukuran | Pakai / parallax |
|---|---|---|
| `isekai_far.png` | 720×377, alpha fade bawah 80px | Kota kerajaan berkabut + god rays; menu/peta/transisi, statis atau parallax ≤0,15×. Drop-in ukuran `bg_v6/isekai_far` |
| `isekai_path_tile.png` | 720×600 seamless | Tile gameplay isekai: strip hutan 84px + jalan tanah emas + rune divider bercahaya di x=270/450 periode 120. Scroll 1,0× |
| `isekai_path_texture.png` | 552×600 seamless | Jalan polos tanpa rune (bila rune digambar kode/`rune_divider`) |
| `isekai_forest_edge_left/right.png` | 160×600 transparan, fade tepi dalam 75px, seamless | Overlay tepi hutan+lentera di x=0 / x=560, scroll 1,0× (tanah), di atas tile, di bawah karakter. Boleh offset fase dari tile agar lentera tidak selalu sejajar |
| `rune_divider.png` | 72×120 transparan | Satu rune + garis; tile vertikal periode 120 di x=270/450 (pusat 36) |
| `isekai_grass_tile.png` | 256×256 seamless 2 sumbu | Lantai hutan peta/transisi |
| `real_far.png` | 720×377, alpha fade bawah | Skyline kota golden hour; menu/peta dunia nyata, parallax ≤0,15× |
| `real_road_tile.png` | 720×600 seamless | Tile dunia nyata: strip ruko/trotoar + aspal senja + marka putus-putus x=270/450 periode 120, garis tepi x=92/628 |
| `real_asphalt_texture.png` | 552×600 seamless | Aspal polos |
| `real_edge_left/right.png` | 160×600 transparan fade dalam | Overlay ruko/lampu x=0 / x=560, scroll 1,0× |
| `boss_arena.png` | 720×1280 | Arena penuh ungu-emas (gerbang, banner, brazier, kristal, lantai rune); statis. Alternatif: pakai sebagai latar utuh menggantikan komposit gate/pillar v6 |
| `boss_arena_floor.png` | 720×600 seamless | Lantai arena + rune violet x=270/450; statis dari y≈560 atau scroll lambat |
| `boss_wall_tile.png` | 384×384 seamless | Dinding belakang boss, gelapkan ±0,55× |
| `menu_bg.png` | 720×1280 | Jalan rune menuju kota berkabut, gradasi gelap atas (judul) & bawah (UI), kunang-kunang. Heri disarankan kaki ≈y650–680 |

Catatan jujur: plate boss mentah membawa HUD konsep terbakar di atas; area itu
dipotong (y<172) lalu stretch vertikal ringan ke 1280 — tidak ada teks tersisa,
halo ring atas sedikit terpotong bingkai. `menu_bg` turunan plate isekai yang
sama (grade + gradasi + kunang-kunang), bukan plate terpisah. Tekstur jalan/
aspal hasil mirror-tile lajur tengah: simetri kolam cahaya aspal masih samar
terlihat saat diam, jauh kurang kentara saat scroll. Lentera tepi hutan kiri
berulang tiap 600px.

## UI kit (`assets/ui_v8/`, 6 file, ±130 KB, semua transparan)

| Aset | Ukuran | Pakai |
|---|---|---|
| `hud_panel.png` | 720×165 | Panel HUD kayu gelap bingkai emas kosong. 1:1 di atas layar, atau 9-slice margin L/R 80, T/B 40 (ornamen sudut di dalam margin itu). Teks/bar digambar kode di atasnya |
| `btn_teleport.png` | 256×269 | Lingkaran ungu portal glow; tampil ±110–124px, anchor tengah |
| `btn_perisai.png` | 256×271 | Lingkaran hijau perisai glow |
| `btn_pengalih.png` | 256×272 | Lingkaran cokelat-emas panah tukar glow |
| `btn_pause.png` | 256×256 | Turunan tombol pengalih (interior digelapkan + bar emas); tampil ±64–80px |
| `draft_card_frame.png` | 360×574 | Bingkai kartu draft kayu-emas, tengah transparan. 9-slice margin L/R 56, T/B 64; isi kartu digambar di bawah/di dalam |

Label skill (Teleport/Perisai/Pengalih) tidak dibakar ke tombol — gambar teks
kode di bawah/di dalam tombol agar bisa berubah. Tepi transparansi bersih
(chroma-key komponen + despill + erosi 1px); bintik hijau sangat kecil di ujung
ornamen bawah tombol masih ada, tidak terlihat pada ukuran tampil.

## Sprite tint (`assets/sprites_v8/`, 28 file, ±6,7 MB)

Varian golden-hour dari sprite v5/v7: grade hangat (R+7%, B−10%, saturasi
+9%) + rim light emas tipis tepi atas-kiri mengikuti arah god rays. Siluet,
alpha, dan ukuran file identik sumber — skala chart tetap diatur kode
(Heri 1,0; slime 0,45; goblin 0,65; serigala 0,7; bandit/penyihir 0,95;
kesatria hitam 1,15; golem 2,6; Raja Iblis 2,2). Nama file sama dengan sumber
(`heri_run_0..3`, `heri_dash/front/hit/motor`, `slime_0/1`, `goblin_0/1`,
`wolf_0/1`, `bandit_0/1`, `mage_0/1`, `guard_0/1`, `golem_0/1`, `knife`,
`boss/boss_p2/boss_hit`, `pigeon/pigeon_fly`) sehingga loader cukup diarahkan
ke folder ini. Ukuran besar boss (±740–790 KB) warisan sumber, tidak dikuantisasi
agar alpha tidak halo.

## Audit

`_mock_preview.png` (komposit geometri asli + skala chart, golem 2,6× Heri),
`_tile_test.png` (seam), `_contact_sheet.png` per folder (checker).
Tidak ada teks/UI/karakter terbakar di aset final. Belum terintegrasi dan
belum terverifikasi di Godot/HP fisik; integrasi + screenshot + smoke = langkah
berikutnya. Total aset final ±9,7 MB PNG; pertimbangkan hanya memuat yang
dipakai dan exclude `_raw/` + `_*.png` dari export.
