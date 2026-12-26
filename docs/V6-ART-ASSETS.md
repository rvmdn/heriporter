# v0.6 Art Assets — Background & Prop (`assets/bg_v6/`)

Status: **Implemented but Not Verified di engine** — aset + audit visual selesai,
integrasi ke `scripts/main.gd` adalah tugas coding agent berikutnya (dokumen ini
tidak mengubah gameplay). Generate: `media.image_gen` 4 sheet (prop dunia nyata,
prop isekai, boss, menu) dengan referensi screenshot v0.5 + konsep karakter,
lalu chroma-key/potong/tile dengan `tools/make_bg_v6.py` (PIL, reproducible).
Sheet mentah di `assets/bg_v6/_raw/` — **jangan ikut export** (exclude `_raw/`
dan file `_*.png` dari preset export, atau pindahkan sebelum build).

## Temuan sudut pandang gameplay v0.5 (yang diikuti aset ini)

- Portrait 720×1280, **top-down ortografis** (bukan perspektif): jalan
  `ROAD_L=84` s.d. `ROAD_R=636` (lebar 552), 3 lajur di x=180/360/540,
  pembatas lajur x=270/450. Karakter/obstacle bergerak atas→bawah.
- Strip sisi hanya **84 px** per sisi (termasuk trotoar/bahu 26 px), jadi prop
  sisi harus sempit-tinggi atau boleh sedikit overlap tepi jalan. Bangunan
  v0.5 digambar prosedural 60×150 px per segmen 190 px di `_draw_road()`;
  pohon isekai 110×140. Langit/gunung `_draw_real_bg/_draw_isekai_bg` praktis
  hanya terlihat di menu/peta — di gameplay jalan menutup layar penuh.
- Kendaraan searah Heri: **hidung ke atas**, terlihat atap + belakang.
  Obstacle nyata: car/truck/cone/hole; isekai: slime/goblin/trap/cart/hole.
- Boss: lantai arena mulai y≈560, pilar di x≈36 dan 636, boss di tengah atas,
  bola api turun di 3 lajur — latar boss tidak boleh menutup lajur/bola api.
- Menu v0.5: judul di langit atas, Heri tengah (kaki ≈y590), UI mulai ≈y620.

## Cara pakai tile (drop-in)

`real_road_tile.png`, `isekai_path_tile.png`, `boss_arena_floor.png` semuanya
**720×600, seamless vertikal**, sudah termasuk strip sisi (trotoar/rumput/
dinding), garis tepi di x=84/636, dan marka pembatas lajur di x=270/450
(periode 120 px). Gambar 3 salinan bertumpuk dengan offset
`y = -600 + fmod(scroll_px, 600)`, `scroll_px` memakai kecepatan scroll yang
sama dengan obstacle (di v0.5: `scroll_offset * 2.2`) agar marka tidak
meluncur relatif terhadap obstacle. Bukti seam: `_tile_test.png` (tumpuk 2×,
garis merah = seam; tidak ada lompatan pola/terang yang kentara).
Tile tekstur lepas (`real_asphalt_tile`, `isekai_grass_tile`,
`isekai_stone_tile`, `boss_lava_floor_tile`, `boss_wall_tile`) seamless dua
sumbu untuk latar peta/transisi/dinding boss (gelapkan ±0,55× untuk dinding
di belakang boss).

## Anchor & ukuran tampil yang disarankan

Semua prop transparan, trim rapat + padding ±8 px. Anchor umum: **alas tengah**
(titik tengah x, tepi bawah y); di Godot `Sprite2D` centered, pakai
`offset = Vector2(0, -texture_height/2)` lalu posisi = titik alas, atau hitung
dari ukuran tampil di bawah. Obstacle (mobil/truk/cone/lubang/gerobak) anchor
**tengah** seperti sprite v0.5 sekarang.

| Aset | Ukuran file | Tampil disarankan | Catatan |
|---|---|---|---|
| `real_building_0..3.png` | 244–245×512 | lebar 84–96 (tinggi 176–201), pusat x=42/678, segmen 190 | ruko sempit atap genteng; boleh overlap trotoar |
| `real_tree_0.png` | 348×384 | lebar 100–110 | selang-seling dengan bangunan |
| `real_lamp.png` | 224×448 | tinggi 200–230 | flip horizontal di sisi kanan agar lengan ke jalan |
| `real_planter.png` | 384×356 | lebar ±90 | sumbu diagonal isometrik — opsional, paling lemah di strip |
| `real_car_blue/yellow/white.png` | 275–276×448 | tinggi 195–205 | obstacle, hidung ke atas, `half_h` ±92 tetap cocok |
| `real_truck.png` | 290×448 | tinggi 220–235 | obstacle, `half_h` ±116 |
| `real_cone.png` | 215×256 | tinggi 80–90 | obstacle; tampak depan (seperti v0.5) |
| `real_hole.png` | 320×302 | lebar ±150 | obstacle top-down |
| `real_manhole.png` | 254×256 | lebar 70–90, alpha ±0,8 | dekorasi saja; jangan di tengah lajur (mirip lubang) |
| `real_road_tile.png` | 720×600 | 1:1 | tile utama dunia nyata |
| `real_asphalt_tile.png` | 552×552 | bebas | tekstur lepas |
| `isekai_tree_0.png` / `isekai_tree_1.png` | 441×448 / 332×448 | lebar 115–130 / 95–110 | pohon fantasi / pinus |
| `isekai_hut.png` / `isekai_house.png` | 448×448 / 448×442 | lebar 125–145, alas tengah | 3/4 isometrik, overlap rumput tepi jalan |
| `isekai_rock.png` | 384×308 | lebar ±90 | |
| `isekai_mushroom.png` | 384×362 | lebar ±85 | glow sudah diredupkan |
| `isekai_lantern.png` | 277×384 | tinggi ±120 | |
| `isekai_fence.png` | 448×203 | panjang ±150, **rotasi 90°** di strip sisi | segmen horizontal |
| `isekai_bush.png` | 384×329 | lebar ±90 | |
| `isekai_cart.png` | 352×448 | tinggi ±185 | obstacle, gagang ke atas, `half_h` ±84 |
| `isekai_well.png` | 328×448 | lebar ±115 | |
| `isekai_signpost.png` | 297×384 | tinggi ±120 | papan kosong tanpa teks |
| `isekai_path_tile.png` | 720×600 | 1:1 | tile utama isekai, marka batu redup |
| `isekai_grass_tile.png` / `isekai_stone_tile.png` | 256×256 / 384×384 | bebas | tekstur lepas |
| `isekai_far.png` | 720×377 | lebar 720 | gunung+kastil; **menu/peta/transisi saja**, bukan gameplay (jalan menutup layar) |
| `boss_arena_floor.png` | 720×600 | 1:1 dari y≈560 | lantai + marka lajur violet redup |
| `boss_gate.png` | 512×482 | lebar 520–580, tengah atas di belakang boss | gerbang tanduk |
| `boss_pillar.png` | 226×512 | tinggi 340–420, x≈42/678 | |
| `boss_banner.png` | 324×448 | tinggi ±300, x≈100/620 | di belakang boss, jangan tutup bola api |
| `boss_brazier.png` | 234×448 | tinggi ±170 | sisi arena |
| `boss_crystal.png` / `boss_crystal_cyan.png` | 395×448 / 384×372 | lebar ±110 / ±95 | sisi arena |
| `boss_lava_rock.png` | 448×317 | lebar ±120 | |
| `boss_pillar_broken.png` | 433×448 | tinggi ±220 | |
| `boss_magic_ring.png` | 512×510 | lebar 380–430, **alpha 0,3–0,45**, rotasi lambat | decal lantai; tanpa alpha terlalu terang |
| `boss_lava_floor_tile.png` / `boss_wall_tile.png` | 384×384 | bebas | dinding gelapkan 0,55× |
| `menu_bg.png` | 720×1280 | 1:1 | kota kiri + desa isekai kanan + portal jauh; langit atas tenang untuk judul, padang bawah tenang untuk UI; Heri disarankan kaki ≈y650–680 + bayangan kontak |

Parallax: prop sisi = kecepatan scroll jalan (mereka di tanah, bukan latar
jauh); `isekai_far`/`menu_bg` statis atau ≤0,2×; gerbang/banner/pilar boss
statis. Awan terpisah tidak dibuat: gameplay top-down tidak menampilkan langit,
dan `menu_bg` sudah punya awan.

## Gaya & kontras

Cel shading dua level, outline gelap, rim light tipis mengikuti sprite v5.
Saturasi prop diturunkan saat pemrosesan (0,92–0,94; obstacle 0,97–0,98 agar
tetap terbaca) supaya background tidak lebih ramai/kontras dari karakter.
Audit di `_contact_sheet.png` (checker) dan `_contact_sheet_dark.png`:
tidak ada fringe magenta/hijau yang terlihat, tepi transparansi bersih
(chroma-key + despill + erosi alpha 1 px). `_mock_preview.png` = komposit
kasar pada geometri game asli (real/isekai/boss/menu) untuk cek skala/kontras
sebelum integrasi — bukan screenshot gameplay.

## Keterbatasan jujur

- Gubuk/rumah isekai dan planter tampak 3/4 isometrik, bukan top-down murni;
  di strip 84 px mereka harus overlap tepi atau tampil kecil. Bangunan kota
  pada lebar 84 terlihat miniatur dibanding mobil — batas geometri strip,
  bukan aset; melebarkan strip berarti mengubah `ROAD_L/R` + lajur.
- Cone tampak depan dan lampu tampak samping (konsisten dengan v0.5, bukan
  top-down). Pagar harus dirotasi untuk strip vertikal.
- Tile tanah: pengulangan pola kerikil tiap 600 px dan pita blend samar di
  tengah tile masih bisa terlihat saat diam; saat scroll jauh kurang kentara.
  `isekai_grass_tile` punya bekas blend silang samar — aman untuk strip sempit.
- `menu_bg`: bagian padang bawah diperpanjang dengan crossfade (seam tidak
  terlihat di audit, tetapi detail bunga di pojok bawah hasil peregangan).
- Total aset final ±8,1 MB PNG (45 file) + sheet mentah di `_raw/`; ukuran
  APK akan naik bila semua dipakai — pertimbangkan hanya memuat yang dipakai
  per dunia dan exclude `_raw/` + `_*.png` dari export.
- Belum terintegrasi dan belum terverifikasi di Godot/HP fisik; skor QC v0.6
  belum ada. Integrasi + screenshot ulang + smoke test = langkah berikutnya.
