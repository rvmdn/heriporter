# Referensi Responsive UI Portrait — Heri Porter

Status: **riset/referensi, bukan implementasi.** Dokumen ini tidak mengubah
kode game. Rekomendasi di bawah adalah usulan untuk diterapkan terpisah dan
diverifikasi di HP fisik; jangan dibaca sebagai klaim bahwa semuanya sudah
dikerjakan.

Tanggal riset: 2026-12-27. Bahasa: Indonesia.

## 1. Kesimpulan singkat

1. **Pertahankan** konfigurasi sekarang: base `720x1280`,
   `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"`,
   orientasi portrait. Ini persis resep resmi Godot untuk *mobile game in
   portrait mode* (720x1280 + portrait + `canvas_items` + `expand`), dengan
   catatan Godot menyarankan anchor Control menempel ke sudut yang benar
   saat memakai `expand` [1].
2. Pendekatan `main.gd` sekarang — area desain 720x1280 **dipusatkan** di
   viewport logis yang membesar (`view_offset`), background diperpanjang
   mengisi strip ekstra (`_full_rect()`) — adalah alternatif yang sah
   terhadap anchor-ke-tepi-fisik. Konsekuensinya disadari: HUD/menu tidak
   memakai tambahan tinggi HP 20:9, tetapi layout, lajur, dan jarak
   jempol identik di semua rasio. Untuk game lajur dengan `PLAYER_Y` dan
   tombol skill tetap, konsistensi itu lebih berharga daripada HUD yang
   merenggang mengikuti tepi. Jangan migrasi ke anchor fisik hanya karena
   docs menyarankannya untuk GUI umum.
3. Risiko responsive terbesar saat ini **bukan** stretch, melainkan:
   (a) touch target beberapa tombol di bawah minimum Android 48dp setelah
   dikonversi dari piksel desain, (b) `_safe_map_rect()` mengompresi rect
   tanpa mengecilkan font, dan (c) UI yang sudah terpasang tidak di-layout
   ulang saat `size_changed` (hanya layer digeser + margin dihitung ulang).
4. Standar internal yang diusulkan: **target sentuh minimum 96x96 piksel
   desain** untuk kontrol utama, celah antar-target **>= 16 piksel desain**,
   teks esensial **>= 28 piksel desain** (caption >= 24). Turunan angkanya
   di §6.

## 2. Keadaan saat ini (terverifikasi dari file, 2026-12-27)

Fakta dari repo, bukan asumsi:

- `project.godot`: `viewport_width=720`, `viewport_height=1280`,
  `stretch/mode="canvas_items"`, `stretch/aspect="expand"`,
  `handheld/orientation=1` (portrait), `config/features` menyebut Godot
  4.8. Komentar di file sudah menjelaskan alasan `expand` vs `keep`.
- `scenes/main.tscn`: satu root `Control` full-rect (anchors preset 15)
  dengan script `main.gd`. Tidak ada scene UI terpisah; semua UI dibangun
  dari kode (`label()`, `button()`, `panel()`, dst. di `main.gd`).
- `scripts/main.gd`:
  - Konstanta desain `W=720`, `H=1280`, `LANES=[180,360,540]`,
    `PLAYER_Y=952`.
  - `view_size`/`view_offset` + `compute_view_offset()` memusatkan area
    desain; `_full_rect()` untuk background/dim yang harus menutup strip
    ekstra; `_draw()` memakai `draw_set_transform(view_offset, ...)`.
  - `ui_layer` adalah `Control` sebesar area desain (720x1280), anchor
    top-left, digeser `view_offset`; anak-anaknya diposisikan absolut
    dalam koordinat desain lewat `_place()` (41 pemanggilan).
  - Safe-area: `safe_margins()` membaca
    `DisplayServer.get_display_safe_area()`, diskala ke viewport logis,
    dikurangi `view_offset`, di-clamp maks 64 (kiri/kanan) dan 96
    (atas/bawah); `_safe_map_rect()` memetakan rect desain ke area aman
    secara proporsional; `_place()` menerapkannya ke semua Control UI.
  - Input sentuh dikoreksi `- view_offset` agar zona tap/swipe tetap
    koordinat desain.
  - `get_viewport().size_changed` terhubung ke `_on_viewport_size_changed()`
    yang menggeser layer dan menghitung ulang margin, tetapi **tidak**
    me-rebuild UI yang sudah tampil (komentar kode mengakui ini).
- `tests/smoke_test.gd` sudah menguji `compute_view_offset()` untuk
  720x1280 -> (0,0), 720x1600 -> (0,160), 960x1280 -> (120,0), fallback
  safe-area desktop = 0, dan `_safe_map_rect()` dengan margin suntikan.

## 3. Stretch: `expand` vs `keep` (dan `keep_width`)

Definisi resmi Godot [1][2]:

| Aspect | Perilaku | Akibat untuk Heri Porter |
|---|---|---|
| `keep` | Rasio base dipertahankan, viewport tetap 720x1280, bar hitam letterbox/pillarbox ditambah engine dan tidak bisa digambari. | Layout 100% persis, tetapi HP 20:9 (mayoritas Android modern) menampilkan bar hitam atas/bawah. Ditolak dengan benar oleh keputusan sekarang. |
| `expand` | Rasio dipertahankan, viewport logis membesar di sumbu yang lebih panjang; area ekstra bisa digambari. Konten secara default menempel kiri-atas, jadi penempatan harus diatur sendiri (anchor/offset). | Dipakai sekarang + pemusatan manual `view_offset`. Tidak ada bar hitam; strip ekstra diisi background. |
| `keep_width` | Lebar dikunci; layar lebih tinggi -> viewport tumbuh vertikal; layar lebih lebar -> pillarbox. Docs menyebut ini "biasanya pilihan terbaik untuk GUI/HUD yang diskala, agar kontrol bisa di-anchor ke bawah" [1]. | Untuk HP portrait sempit hasilnya identik dengan `expand` (720 x lebih-tinggi). Bedanya hanya di layar lebih lebar dari 9:16 (tablet/foldable): `keep_width` memberi bar hitam samping, `expand` memberi ruang gambar ekstra. Karena background sudah bisa diperpanjang ke samping (`_full_rect`, tile, vignette), `expand` tetap lebih baik di sini. |
| `ignore` | Peregangan non-uniform memenuhi layar. | Jangan pernah: sprite/teks terdistorsi. |

`canvas_items` vs `viewport`: `canvas_items` me-render langsung di
resolusi target sehingga teks/vektor tajam; `viewport` me-render di base
size lalu meng-upscale (untuk pixel art, idealnya + integer scaling) [1].
Heri Porter bukan pixel art dan UI-nya teks-berat, jadi `canvas_items`
benar. `stretch/scale_mode="integer"` juga tidak relevan (itu untuk pixel
art) dan akan mengembalikan bar hitam.

Catatan versi: halaman docs yang dikutip adalah 4.7/stable; proyek
menyatakan Godot 4.8 di `project.godot`. Semantik stretch/anchor/safe-area
yang dikutip stabil sejak 4.0, tetapi verifikasi ulang perilaku di build
4.8 yang benar-benar dipakai sebelum mengklaim apa pun ke pengguna.

## 4. Tabel rasio HP umum -> viewport logis Heri Porter

Dengan base 720x1280 + `expand`, faktor skala = min(lebar/720, tinggi/1280)
dan viewport logis = ukuran fisik / faktor. Untuk HP portrait yang lebih
tinggi dari 9:16, lebar logis tetap 720 dan tinggi membesar:

| Rasio layar (portrait) | Contoh resolusi fisik | Viewport logis | `view_offset` | Strip ekstra |
|---|---|---|---|---|
| 16:9 (9:16) | 720x1280, 1080x1920 | 720x1280 | (0, 0) | tidak ada |
| 18:9 (9:18) | 1080x2160 | 720x1440 | (0, 80) | 80 atas + 80 bawah |
| 19.5:9 | 1080x2340, 1170x2532, 1290x2796 | 720x1560 | (0, 140) | 140 + 140 |
| 20:9 | 720x1600, 1080x2400, 1440x3200 | 720x1600 | (0, 160) | 160 + 160 |
| 21:9 | 1080x2520 | 720x1680 | (0, 200) | 200 + 200 |
| 16:10 portrait (tablet) | 1600x2560 | 800x1280 | (40, 0) | 40 kiri + 40 kanan |
| 3:4 portrait (tablet/foldable) | 1536x2048 | 960x1280 | (120, 0) | 120 + 120 |

Konteks pasar: HP modern umumnya 19.5:9 sampai 20:9; 16:9 adalah standar
lama (pra-2017, sebagian HP budget dan iPhone SE), 18:9 transisi 2017-2018,
21:9 niche [9][10]. Artinya kasus desain yang paling sering ditemui pemain
adalah offset vertikal 140-160, bukan 0. Screenshot/QC yang hanya diambil
di 720x1280 menguji kasus yang justru minoritas; matriks uji di §8
memperbaiki itu.

Implikasi konkret:

- Background, jalan, dan tile **wajib** digambar sampai
  `-view_offset .. H+view_offset.y` (dan sumbu x untuk tablet). Kode
  sekarang sudah melakukannya di jalur utama (`_full_rect`, tile loop
  `while y < H + view_offset.y`, vignette, god rays). Setiap elemen
  `_draw` baru harus mengikuti aturan yang sama; elemen yang berhenti di
  `H` akan meninggalkan strip kosong di HP 20:9.
- Elemen gameplay (lajur, `PLAYER_Y`, spawn) tetap di koordinat desain;
  jangan diskala mengikuti `view_size`, kalau tidak kesulitan/jarak reaksi
  berubah per rasio.
- Layar lebih lebar dari 9:16 adalah kasus tablet/foldable. Godot sendiri
  menyarankan base 3:4 bila tablet/foldable jadi target serius [1]; untuk
  Heri Porter itu berarti redesign, bukan tweak. Keputusan yang masuk akal
  sekarang: terima area desain terpusat + background diperpanjang di
  tablet (sudah terjadi), jangan menjanjikan layout tablet khusus.

## 5. Anchors & containers, diterjemahkan ke layout code-drawn

Fakta resmi [3][4][5]:

- Setiap `Control` punya empat anchor (fraksi 0..1 dari rect parent) dan
  empat offset (piksel dari titik anchor). Anchor kiri != kanan (atau
  atas != bawah) membuat kontrol berubah ukuran mengikuti parent.
  Preset: top-left (0,0,0,0), top-right (1,0,1,0), center (0.5 semua),
  full-rect (0,0,1,1), dst.
- Anak `Container` menyerahkan posisi/ukurannya ke container; anchor anak
  diabaikan dan penempatan manual akan ditimpa saat parent berubah ukuran.
  Perilaku anak diatur `size_flags` (Fill/Expand/Shrink Begin/Center/End +
  stretch ratio) dan `custom_minimum_size`. Container bisa bersarang
  (VBox/HBox/Grid/Margin/Center/AspectRatio/Scroll/PanelContainer).
- Docs multiple-resolutions menyarankan, saat memakai `expand`, anchor
  Control menempel ke sudut yang benar agar UI mengikuti tepi fisik [1],
  dan halaman penutupnya: UI diskala untuk rasio berbeda memakai anchor
  dan/atau container [1].

Penerapan ke `main.gd` **tanpa** mengubahnya menjadi scene Control:

1. **Jangan refactor massal ke Container.** Layout sekarang absolut dan
   teruji; memindahkan 9.000+ baris UI code-drawn ke VBox/HBox adalah
   risiko regresi besar untuk manfaat kecil, karena area desain memang
   sengaja tetap 720x1280. Container baru masuk akal untuk layar baru yang
   isinya daftar dinamis (mis. daftar misi/order harian yang jumlah
   barisnya berubah): di situ `VBoxContainer` + `ScrollContainer` di dalam
   rect desain yang di-`_place()` mengalahkan hitung-y manual.
2. **Padanan anchor dalam kode** adalah fungsi rect bernama, bukan angka
   ajaib tersebar. Bila suatu saat HUD ingin menempel tepi fisik (bukan
   tepi area desain), rumusnya dalam koordinat desain:
   - tepi atas fisik: `y = -view_offset.y + safe_t_physical`
   - tepi bawah fisik: `y = H + view_offset.y - safe_b_physical - tinggi`
   - tengah horizontal: `x = (W - lebar) / 2` (tidak berubah; pemusatan
     sudah menjamin ini)
   - full-bleed: `Rect2(-view_offset, view_size)` (= `_full_rect()`)
   Rekomendasi: jangan lakukan ini untuk HUD gameplay sekarang (jarak
   jempol dan keterbacaan berubah per rasio, dan tombol skill yang naik
   ke strip ekstra bisa bertabrakan dengan gesture bar). Satu-satunya
   kandidat aman adalah dekorasi non-interaktif yang memang full-bleed.
3. **Padanan `custom_minimum_size`** dalam kode adalah konstanta minimum
   yang ditegakkan helper pembuat tombol (§6), bukan disiplin manual per
   pemanggilan.
4. **Padanan MarginContainer** adalah `_safe_map_rect()` yang sudah ada,
   dengan perbaikan di §7.
5. Bila menambah layar baru: buat rect-nya dari konstanta `W/H` dan margin
   bernama (mis. `MARGIN_X := 36`), tumpuk elemen dengan variabel `y`
   berjalan + celah tetap (padanan VBox manual), dan hindari koordinat
   absolut baru yang tidak diturunkan dari apa pun.

## 6. Touch target minimum: konversi dp/pt -> piksel desain

Standar resmi:

- Android/Material: target sentuh **>= 48x48dp**, terpisah **>= 8dp**;
  48dp kira-kira 9mm fisik [6][7]. Area sentuh boleh lebih besar dari
  visualnya (ikon 24dp di dalam target 48dp sah) [6].
- iOS HIG: hit region tombol **>= 44x44pt**; ukuran kontrol default
  44x44pt, minimum 28x28pt [8]. Untuk game, kontrol yang sering dipakai
  minimum 44x44pt dan kontrol sekunder seperti menu minimum 28x28pt [8].
  Heri Porter target utamanya Android/Play Store, jadi 48dp yang mengikat;
  angka iOS dicantumkan karena tugas riset memintanya dan karena 44pt
  hampir sama besarnya secara fisik.
- dp adalah satuan density-independent relatif ke 160dpi (`px = dp *
  dpi/160`) [11]. Piksel desain Godot **bukan** dp: 720 piksel desain
  dipetakan ke lebar fisik HP, yang dalam dp umumnya sekitar 360-430dp
  untuk HP portrait (kelas compact Android adalah lebar < 600dp, mencakup
  99,96% HP portrait [12]).

Konversi (piksel desain per dp = 720 / lebar-dp):

| Lebar layar | 1 dp/pt = | 48dp Android = | 44pt iOS = | Celah 8dp = |
|---|---|---|---|---|
| 360dp (HP Android sempit/umum) | 2,00 px | **96 px** | 88 px | 16 px |
| 393pt (iPhone umum) | 1,83 px | 88 px | 81 px | 15 px |
| 412dp (Android umum) | 1,75 px | 84 px | 77 px | 14 px |
| 430dp/pt (HP besar) | 1,67 px | 80 px | 74 px | 13 px |

Kesimpulan: agar lolos 48dp juga di HP 360dp, target sentuh harus
**>= 96 piksel desain** di kedua sumbu, celah antar-target **>= 16 piksel
desain**. Angka 84-88px hanya lolos di HP yang lebih lebar; menjadikannya
standar berarti mengorbankan HP sempit.

Audit ukuran sekarang (dari literal `Rect2` di `main.gd`, 2026-12-27):

| Elemen | Ukuran desain | Penilaian |
|---|---|---|
| Tombol skill (Dash/Teleport/Perisai/Pengalih) | 100x104 | Lolos 48dp di semua lebar tabel. Pertahankan. |
| `SKILL_ICON` | 88 | Ikon visual; yang dinilai rect tombolnya (100x104), jadi aman. |
| Tombol pause | 76x76 | Di bawah 96; setara ~38dp di HP 360dp, ~43dp di 412dp. Borderline-gagal. |
| Tombol menu utama (literal tersering) | tinggi 84, sebagian 76 | 84px = 42dp di 360dp (gagal), 48dp di 412dp (pas). |
| Tombol sekunder menu ("Skill Tree"/"Pilih Skill") | 300x58 | Tinggi 58px = 29dp di 360dp. Gagal jelas. |
| "Nanti" / "← Kembali" | 200x64 / 180x64 | 32dp di 360dp. Gagal. |
| "✕ Menu" | 136x54 | 27dp di 360dp. Gagal paling jauh. |

Rekomendasi konkret (usulan, belum diterapkan):

1. Tegakkan di helper `button()`: bila `rect.size.y < 96` untuk tombol
   yang berdiri sendiri, naikkan tinggi rect sentuh ke 96 (visual boleh
   tetap lebih ramping bila panel visual digambar terpisah dan tombolnya
   transparan di atasnya — pola yang sama dengan ikon-dalam-target di
   panduan Android [6]). Jangan mengecilkan font untuk memuatkan teks ke
   tombol pendek; perbesar targetnya.
2. Prioritas perbaikan: tombol sekunder 54-64px dulu (paling jauh dari
   standar dan sering ditekan), lalu pause 76px, lalu menu 76-84px.
3. Celah vertikal antar-tombol bertumpuk >= 16px desain; periksa pasangan
   tombol berdampingan (mis. dua tombol 300px di menu) celah horizontalnya
   juga >= 16px.
4. Zona tap gameplay (kiri/kanan layar, `y < 880`, fraksi 0,4/0,6 lebar)
   jauh di atas minimum dan tidak perlu diubah; yang perlu dijaga adalah
   tombol skill/pause tidak ikut tertelan zona tap itu (urutan input
   Control vs `_input`).
5. Teks: 28px desain = 14dp di HP 360dp, 32px = 16dp, 24px = 12dp.
   Usulan lantai: teks esensial >= 28px, caption/label kecil >= 24px,
   dan audit pemanggilan `label()` berukuran < 24px yang ada sekarang
   (ada literal 15-22px) — pastikan itu dekoratif, bukan informasi yang
   harus dibaca untuk bermain. Sebagai pembanding, HIG iOS: teks default
   17pt, minimum 11pt [8]; 17pt setara ~31px desain di lebar 393pt.

## 7. Safe area: API resmi dan audit implementasi sekarang

Fakta resmi [13][14][15]:

- `DisplayServer.get_display_safe_area()` mengembalikan `Rect2i` area
  display yang tidak terhalang, tempat kontrol interaktif seharusnya
  dirender. Hanya terimplementasi di **Android dan iOS**; platform lain
  mengembalikan `screen_get_usable_rect(SCREEN_OF_MAIN_WINDOW)` sebagai
  fallback. Di headless, fungsi DisplayServer mengembalikan nilai dummy.
- `DisplayServer.get_display_cutouts()` mengembalikan rect tiap
  cutout/notch, hanya Android; platform lain array kosong.
- Satuan keduanya adalah **piksel window/layar fisik**, bukan piksel
  desain/viewport logis; konversi skala adalah tanggung jawab game.
- Android: cutout adalah area sensor di permukaan display untuk
  pengalaman edge-to-edge; aplikasi yang menggambar ke area cutout harus
  memastikan teks/kontrol penting tidak terhalang dan tidak meng-hardcode
  tinggi status bar [14][15]. Aplikasi target SDK 35+ di Android 15
  dipaksa edge-to-edge, jadi safe-area bukan lagi opsional untuk rilis
  Play Store modern [14].

Audit `safe_margins()`/`_safe_map_rect()` sekarang:

Yang sudah benar:
- Skala dari piksel window ke viewport logis memakai rasio
  `view_size / window_size` (benar untuk `expand`, termasuk 720x1600).
- Mengurangi `view_offset` sehingga strip pemusatan tidak dihitung dua
  kali; di HP 20:9 offset 160 biasanya sudah menelan notch/gesture,
  sehingga margin sisa sering 0 dan HUD tidak terkompresi percuma.
- Fallback desktop/headless/non-fullscreen = margin 0, dan itu teruji di
  smoke test.
- Semua Control UI melewati `_place()`, jadi tidak ada jalur UI yang lupa
  safe-area.

Risiko/celah (untuk diperbaiki terpisah, bukan di dokumen ini):
1. **Clamp 64/96 bisa memotong margin nyata.** Notch + status bar atau
   gesture bar di sebagian HP bisa melebihi 96px desain setelah diskala
   (terutama di rasio 16:9 tanpa strip pemusatan). Clamp melindungi dari
   nilai sampah, tetapi juga membatasi perlindungan. Usulan: naikkan cap
   atas/bawah (mis. 160) atau clamp hanya terhadap nilai mustahil
   (> 25% viewport), lalu uji dengan margin suntikan besar.
2. **Kompresi rect tanpa kompresi font.** `_safe_map_rect()` mengecilkan
   rect label/tombol secara proporsional, tetapi `font_size` tetap.
   Di margin besar, teks bisa overflow/clip di rect yang menyusut —
   persis kelas cacat "teks tembus panel" yang pernah dikeluhkan.
   Usulan: terapkan safe-area sebagai **geser + inset tepi** untuk elemen
   yang menempel tepi (atas/bawah), bukan kompresi proporsional seluruh
   layar; atau skala font dengan faktor yang sama `kx/ky`.
3. **UI terpasang tidak di-layout ulang saat `size_changed`.** Rotasi
   dikunci portrait, jadi pemicunya sempit (foldable dibuka, split-screen,
   resize desktop), tetapi margin yang berubah setelah layar tampil tidak
   diterapkan ke anak yang sudah ada. Usulan termurah: pada
   `size_changed`, rebuild layar aktif yang sama (panggil ulang fungsi
   `show_*` aktif) bila margin berubah material; jangan membangun sistem
   re-layout generik (YAGNI).
4. **Elemen `_draw` tidak melewati safe-area.** Badge telegraph, toast
   yang digambar manual, dan teks di `_draw` berada di koordinat desain
   mentah. Karena area desain terpusat, ini biasanya aman di HP tinggi;
   kasus rawan adalah 16:9 + notch besar. Periksa elemen `_draw` yang
   dekat tepi atas/bawah desain (y < 96 atau y > H-96).
5. `get_display_cutouts()` belum dipakai. Itu tidak wajib: safe-area rect
   cukup untuk layout. Cutout rect hanya berguna bila ingin menggambar
   dekorasi mengelilingi punch-hole secara presisi — tidak dibutuhkan
   sekarang.

## 8. Matriks uji yang diusulkan

Uji tiap layar utama (menu, peta, HUD gameplay, pause, draft skill, tree,
shop, settings, dialog intro, ending) pada viewport logis berikut, bukan
hanya 720x1280:

| Kasus | Viewport logis | Yang diperiksa |
|---|---|---|
| 16:9 | 720x1280 | Baseline; safe-area suntikan atas 60 / bawah 40 tidak memotong teks/tombol. |
| 19.5:9 | 720x1560 | Strip 140 atas/bawah terisi background, tidak ada elemen berhenti di tepi desain. |
| 20:9 | 720x1600 | Sama, strip 160; tombol skill tetap terjangkau jempol, tidak naik ke gesture bar. |
| 21:9 | 720x1680 | Strip 200; tidak ada tile/gradient yang habis sebelum tepi. |
| Tablet 3:4 | 960x1280 | Strip samping 120 terisi; lajur/HUD tetap terpusat, tidak melebar. |
| Safe-area ekstrem | 720x1280 + margin suntikan atas 120 / bawah 80 | Tidak ada teks overflow akibat kompresi rect; tombol tetap >= target minimum efektif. |

Cara menguji tanpa HP: jalankan dengan ukuran window yang menghasilkan
viewport logis di atas (window override / resize), atau suntikkan
`view_size`/`safe_*` seperti yang sudah dilakukan smoke test untuk
`compute_view_offset` dan `_safe_map_rect`. Screenshot hasil uji harus
benar-benar dilihat (QC visual), bukan hanya assert angka — cacat strip
kosong dan teks tembus panel hanya terlihat di gambar.

## 9. Yang sengaja tidak direkomendasikan

- **Migrasi ke `keep`**: mengembalikan bar hitam di mayoritas HP modern.
- **Migrasi ke `keep_width`**: identik di HP, lebih buruk di tablet
  (pillarbox), dan memaksa audit ulang semua asumsi `view_offset.x`.
- **Base resolution 1080x1920**: docs menawarkannya untuk target high-end
  dengan theme scale 1,5-2,0 [1], tetapi seluruh layout/aset Heri Porter
  sudah di 720x1280; menaikkan base tidak menambah ketajaman aset yang ada
  dan menggeser semua konstanta. Ketajaman teks sudah ditangani
  `canvas_items` + font oversampling bawaan [1].
- **Refactor UI menjadi scene Control + Container**: risiko regresi jauh
  melebihi manfaat selama area desain tetap; lihat §5.
- **Anchor HUD ke tepi fisik**: mengubah jarak jempol per rasio; lihat §5.
- **Integer stretch scale**: untuk pixel art; akan memberi bar hitam.

## 10. Sumber

Sumber resmi (Godot/Android/Apple) kecuali [9][10] yang dipakai hanya
untuk konteks sebaran rasio pasar, bukan untuk aturan teknis.

1. Godot Docs — Multiple resolutions (stretch mode/aspect, resep portrait
   720x1280 + `canvas_items` + `expand`, anchor saat `expand`):
   https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html
2. Godot Docs — Window, enum `ContentScaleAspect` (`KEEP` bar hitam,
   `EXPAND` area ekstra, `KEEP_WIDTH`/`KEEP_HEIGHT`):
   https://docs.godotengine.org/en/4.6/classes/class_window.html
3. Godot Docs — Size and anchors (anchor 0..1, offset, preset):
   https://docs.godotengine.org/en/stable/tutorials/ui/size_and_anchors.html
4. Godot Docs — Using Containers (anak menyerahkan posisi, size flags,
   jenis container):
   https://docs.godotengine.org/en/stable/tutorials/ui/gui_containers.html
5. Godot Docs — Control (anchor/offset/`custom_minimum_size`/size flags):
   https://docs.godotengine.org/en/4.2/classes/class_control.html
6. Android Accessibility Help — Touch target size (>= 48dp, celah >= 8dp,
   target boleh melebihi visual):
   https://support.google.com/accessibility/android/answer/7101858
7. Android Developers — Make apps more accessible (touch target
   >= 48x48dp):
   https://developer.android.com/guide/topics/ui/accessibility/views/apps-views
8. Apple HIG — Accessibility (kontrol default 44x44pt, minimum 28x28pt,
   teks 17pt/11pt) dan Buttons (hit region >= 44x44pt):
   https://developer.apple.com/design/human-interface-guidelines/accessibility
   https://developer.apple.com/design/human-interface-guidelines/buttons
9. Konteks rasio pasar (non-resmi): 20:9 dominan Android modern, 19.5:9
   flagship, 16:9 standar lama:
   https://droid10.com/tools/aspect-ratio/
10. Konteks rasio pasar (non-resmi): sebaran bentuk layar perangkat nyata:
    https://jerbolt.com/guides/screen-aspect-ratios/
11. Android Developers — Grids and units (dp relatif 160dpi,
    `dp = px * 160 / density`):
    https://developer.android.com/design/ui/mobile/guides/layout-and-content/grids-and-units
12. Android Developers — Use window size classes (compact width < 600dp =
    99,96% HP portrait):
    https://developer.android.com/develop/ui/views/layout/use-window-size-classes
13. Godot Docs — DisplayServer (`get_display_safe_area()` Android/iOS +
    fallback, `get_display_cutouts()` Android saja):
    https://docs.godotengine.org/en/4.4/classes/class_displayserver.html
14. Android Developers — Support display cutouts (edge-to-edge, SDK 35):
    https://developer.android.com/develop/ui/views/layout/display-cutout
15. Android Developers — About cutouts (jangan hardcode status bar,
    lindungi teks/kontrol dari cutout):
    https://developer.android.com/develop/ui/compose/system/cutouts
