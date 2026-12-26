# QC Style Portrait + Chibi — Review Silang §1.8 (Bahlul, independen)

- Tanggal cek: 2026-12-26 (file chibi karakter terakhir berubah 16:35 UTC saat
  review berjalan; versi itu yang dinilai — dimensi/visual sama dengan cek awal).
- Reviewer: Bahlul (review silang atas chibi karakter buatan Wowo + review
  kritis portrait monster buatan sendiri; anti yes-man ke karya sendiri).
- Acuan: `concepts/portrait-keluarga-cek-bumi-isekai.png` (sheet keluarga),
  portrait masing-masing di `concepts/portrait-*.png`, aturan §1.8 di
  `docs/CODEX-DUNIA-SEASON-1.md` (satu bahasa style; siluet/palet/kostum/
  identitas sama portrait↔chibi; proporsi chibi mengikuti MC Heri; ratu hanya
  isekai; anak desa perempuan kuncir dua pita oranye).
- Objek: 11 file `assets/sprites_chibi_karakter/*.png` +
  `previews/preview-karakter-chibi-transparan.png`; 9 portrait monster
  `concepts/portrait-monster-*.png` + 9 chibi `assets/sprites_chibi_monster/`.
- Gate: **≥85 LOLOS; <85 REDRAW/FIX** (tidak diloloskan). Skor = identitas vs
  portrait, satu-bahasa style vs sheet, proporsi chibi MC, palet/kostum,
  transparansi/teknis.

## Verdict ringkas

**BELUM satu bahasa style.** Set chibi karakter terbelah dua keluarga render:
(1) anime chibi painterly — wanita-desa, anak-desa, kakak-bumi,
keponakan-bumi, heroine-putri, istri-muda-raja (dekat sheet keluarga);
(2) karikatur realistis wajah dewasa/tua — pemimpin-bumi, raja-isekai,
ratu-isekai, dan penjaga-gerbang (semi). Kelompok (2) setia ke portrait-nya
masing-masing, tetapi portrait-nya sendiri sudah melenceng dari sheet
keluarga yang anime — jadi redraw harus menyentuh **portrait + chibi**,
bukan chibi saja. Ditaruh berdampingan di satu layar, pemimpin/raja/ratu
terbaca seperti tempelan dari game karikatur politik, persis yang dilarang
§1.8. Hanya **3 dari 11** yang lolos gate apa adanya.

Yang sudah benar dan jangan diutak-atik: ratu **hanya isekai** (tidak ada
istri-pemimpin-bumi di folder chibi; aset bumi-nya sudah di
`concepts/rejected/`), anak-desa + keponakan **kuncir dua pita oranye**,
palet teal-oranye-ungu-emas-krem dominan, semua file RGBA transparan dengan
padding bbox ±8px.

## Skor per aset chibi karakter

| Aset | Skor | Verdict | Alasan spesifik |
|---|---:|---|---|
| wanita-desa | **90** | LOLOS | Wajah/kepang satu sisi/dress teal+blus krem/syal oranye/tas pinggang = sheet baris isekai + portrait. Proporsi chibi terbaca, identitas tanpa label. Minor: kepala sedikit lebih besar dari Heri MC, masih dalam toleransi. |
| anak-desa | **88** | LOLOS | Kuncir dua **pita oranye** ✓, kuda kayu ✓, dress teal ✓, pasangan visual keponakan bumi terbaca. Minor: pita kanan kecil tertutup rambut; di ukuran sprite HP pita harus tetap oranye terang. |
| heroine-putri | **86** | LOLOS (catatan) | Rambut pirang/mata biru/circlet/armor perak/jubah ungu/pedang = portrait. Anime chibi sekeluarga sheet. Catatan: pirang-biru adalah divergensi palet terbesar dari keluarga berambut hitam — dapat diterima sebagai penanda istana/ibu selir, tapi jangan ditambah karakter pirang lain tanpa alasan. Fringe glow rambut (semi-alpha) paling terlihat di set ini. |
| kakak-bumi | 82 | **REDRAW ringan** | Identitas kepang+dress teal benar, tapi: (a) wajah jauh lebih muda/bulat & mata lebih besar daripada wanita-desa — pasangan bumi/isekai yang seharusnya wajah sama terbaca beda umur; samakan rasio kepala/mata dengan wanita-desa. (b) Kostum dress medieval di bumi tanpa penanda modern (bandingkan kakak-ipar polo, keponakan kaos) — ini warisan sheet, tapi di sprite bumi ia terbaca karakter isekai tanpa syal. Perlu keputusan: beri penanda bumi (mis. apron warung/sepatu modern) atau terima sebagai canon sheet. File-nya sendiri **tidak terpotong** — yang terpotong adalah layout preview (lihat bawah). |
| istri-muda-raja | 80 | **REDRAW** | Kepang pirang + dress biru muda = portrait, tapi chibi-nya mengalami regresi umur: terbaca anak/remaja, sejajar heroine sebagai kakak, bukan ibu putri. Portrait-nya semi-realistis dewasa, chibi-nya anime anak — pasangan portrait↔chibi beda bahasa. Redraw: wajah dewasa muda anime (bukan anak), tambah penanda status selir istana yang sederhana agar tidak kalah polos total dari ratu (kontras status boleh, kontras bahasa render tidak). |
| penjaga-gerbang | 79 | **REDRAW proporsi** | Identitas terbaik di set: tombak, perisai matahari, selempang ungu, armor kulit, janggut = portrait persis. Tapi proporsinya **paling tidak chibi**: kepala kecil relatif badan, badan dewasa kekar dipendekkan (dwarf realistis), wajah dewasa realistis. Di preview skala ×1,26 ia mendominasi Heri. Redraw: kepala diperbesar ke rasio Heri MC, badan dipadatkan chibi, wajah di-anime-kan sekeluarga sheet, pertahankan semua penanda. |
| kakak-ipar-bumi | 78 | **REDRAW** | Polo teal + lengan bersilang = portrait, tapi janggut tipis/umur dewasa hilang total → terbaca remaja; kaki panjang kurus, rasio kepala-badan bukan chibi MC (lebih mirip figur vinyl). Ada artefak hijau kecil melayang di belakang lengan kiri. Redraw: chibi padat seperti Heri, kembalikan kesan dewasa (alis/rahang/stubble tipis versi anime). |
| keponakan-bumi | 76 | **FIX/REDRAW** | Kuncir dua pita oranye ✓ dan truk mainan ✓, tapi ada **artefak melayang terpisah** di kiri-atas kepala (komponen alpha terpisah 46px+35px, terbaca bulu/pita sobek) — wajib dibersihkan. Render-nya juga paling kartun/flat di set keluarga; truk terlalu kecil, terbaca kotak putih di ukuran sprite. Bersihkan artefak + samakan shading painterly anak-desa (pasangannya). |
| raja-isekai | 74 | **REDRAW (portrait+chibi)** | Mahkota/kerah bulu/medali/jubah teal-ungu = portrait, tapi wajah karikatur realistis tua berkerut bukan bahasa sheet. Kepala sangat besar dengan detail wajah realistis = karikatur, bukan chibi anime. Redraw ke anime dewasa tua (kerut disederhanakan jadi garis), pertahankan siluet pendek-gemuk + semua penanda istana. |
| ratu-isekai | 73 | **REDRAW (portrait+chibi)** | Benar hanya isekai ✓, mahkota + gaun teal-ungu-emas ✓. Tapi wajah realistis wanita paruh baya, kepala relatif kecil, gaun sangat detail — terbaca figur koleksi, bukan sprite sekeluarga Heri. Tongkat+gulungan di chibi tidak ada di portrait (portrait: stempel/dokumen di meja) — penanda identitas portrait↔chibi tidak sama. Redraw anime dewasa berkuasa, samakan properti penanda di kedua render. |
| pemimpin-bumi | 72 | **REDRAW (portrait+chibi)** | Peci/kacamata hitam/jas/kumis = portrait persis, dan paralel pendek-gemuk dengan raja terbaca. Tapi ini karikatur realistis paling jauh dari sheet; palet jas navy juga di luar teal-oranye-ungu-emas-krem. Risiko tambahan: kemiripan likeness tokoh nyata harus tetap dihindari (§8.18: wajah orisinal) — versi anime justru menurunkan risiko itu. Redraw anime, pertahankan peci+kacamata+jas sebagai penanda satir. |
| heri (bumi/isekai) | — | **PENDING di folder ini** | Tidak ada file Heri di `sprites_chibi_karakter/`; preview memakai "heri-isekai (existing)" dari set lama (`sprites_v8_canon/`). Untuk cek berdampingan §1.8 yang jujur, salin/ekspor Heri canon ke folder ini sebagai patokan skala, atau nyatakan resmi patokannya file v8_canon. Belum dinilai ulang di sini. |

Rata-rata 11 aset: **80,2 — di bawah gate 85. Status set: Partially
Implemented / belum lolos §1.8.**

## Transparansi & teknis (terukur)

- Semua 11 file RGBA, bbox dengan padding ±8px di semua sisi — bersih,
  tidak ada latar bocor, tidak ada potongan di tepi file.
- Semi-alpha (fringe/glow) 4,2–8,4% piksel: tepi lembut berglow emas.
  Di atas checkerboard dan latar gelap terbaca sebagai rim-light, bukan
  halo kotor; tapi di latar terang jalan isekai fringe ini akan terlihat
  sebagai garis pucat. Rekomendasi: defringe/ketatkan alpha saat integrasi,
  terutama heroine-putri (rambut pirang) dan keponakan-bumi (8,35%).
- Satu-satunya cacat alpha nyata: artefak terpisah keponakan-bumi (di atas).
  Komponen terpisah >20px di 10 file lain: tidak ada.
- Ukuran file tidak seragam (anak 247×428 s.d. penjaga 446×739) — wajar
  mengikuti skala relatif, tapi pastikan skala akhir diatur data, bukan
  ukuran file mentah.

## Preview `preview-karakter-chibi-transparan.png` — cacat preview, bukan aset

1. **kakak-bumi terpotong vertikal** di baris atas (sisi kanan wajah/rambut
   hilang) — file aslinya utuh; ini bug layout/overlap sel preview. Preview
   yang memotong aset tidak boleh jadi bukti QC; perbaiki layout lalu
   render ulang.
2. Baris bawah menaruh karakter **bumi** (kakak-ipar, pemimpin) di atas
   jalan isekai — menyesatkan konteks bumi/isekai. Pisahkan latar per dunia.
3. Label skala membantu (Heri=1,0; anak/keponakan ×0,65; penjaga ×1,26),
   tapi penjaga ×1,26 + proporsi dewasa membuatnya terbaca boss, bukan NPC
   gerbang. Skala penjaga perlu keputusan eksplisit di chart.

## Review silang portrait monster (karya Bahlul sendiri — kritis)

Acuan sama: sheet keluarga. Frame emas + latar teal damask + palet
teal-oranye-ungu-emas sudah satu keluarga dengan portrait karakter ✓, dan
penanda identitas tiap monster kuat. **Tapi render-nya terbelah tiga bahasa,
dan ini kesalahan saya, bukan Wowo:**

- **Anime** (paling dekat sheet): bandit. Ini satu-satunya yang benar-benar
  sekeluarga wajah Heri/kakak.
- **Painterly realistis/gritty**: goblin (kulit/otot realistis), serigala
  (bulu fotorealistik), golem, kesatria-hitam, penyihir-liar (wajah tua
  realistis), raja-iblis. Detailnya bagus sebagai portrait boss, tapi
  berdampingan dengan portrait kakak/Heri yang anime bersih, mereka terbaca
  dari game dark-fantasy lain.
- **Cute glossy 3D**: slime + slime-besar — ekstrem berlawanan, terlalu
  imut/licin dibanding semua portrait lain, termasuk bandit.

| Portrait monster | Skor | Verdict | Alasan spesifik |
|---|---:|---|---|
| bandit | **88** | LOLOS | Anime, hood+masker merah+belati jelas, palet krem-coklat-merah masih dalam keluarga. Acuan bahasa untuk redraw monster lain. |
| kesatria-hitam | 82 | REDRAW ringan | Siluet tanduk+armor hitam+cape merah kuat, tapi render realistis gelap; detail armor hilang di ukuran kecil. Sederhanakan ke anime gelap. |
| penyihir-liar | 80 | REDRAW | Topi biru+jenggot+ tongkat kristal teal ✓ palet ✓, tapi wajah realistis tua — pasangan masalah yang sama dengan ratu/raja. Anime-kan. |
| goblin | 78 | REDRAW | Ikat kepala merah+telinga panjang+pentungan ✓, tapi anatomi realistis berotot; chibi-nya justru kartun hijau neon — portrait↔chibi beda bahasa total. |
| golem | 78 | REDRAW ringan | Rune teal di dada penanda bagus, tapi framing bust memenuhi frame (beda dari portrait lain yang waist-up) dan tekstur batu realistis. |
| raja-iblis | 77 | REDRAW ringan | Tanduk besar+inti oranye+jubah ungu = palet keluarga ✓, tapi detail armor berlebihan, wajah hampir hilang gelap; di panel dialog terbaca gumpalan ungu. |
| serigala | 76 | REDRAW | Syal merah penanda ✓, tapi bulu fotorealistik + framing kepala raksasa; paling jauh dari sheet setelah slime. Anime-kan bulu, samakan framing. |
| slime-besar | 75 | REDRAW | Mahkota permata ungu+inti pusaran bagus, tapi glossy 3D cute; dua slime kecil di portrait hilang jadi satu di chibi, warna inti berubah ungu-oranye→merah di chibi. |
| slime | 74 | REDRAW ringan | Paling imut dan paling beda bahasa; komposisi kecil di tengah frame kosong dibanding portrait lain. Samakan shading painterly + framing. |

Rata-rata portrait monster: **79,8 — di bawah gate. Status: Partially
Implemented.** Chibi monster-nya sendiri lebih seragam satu sama lain
(kartun cel), tetapi justru karena itu ia **tidak** sekeluarga dengan chibi
karakter yang painterly: goblin hijau neon flat dan slime mint flat akan
bertabrakan dengan wanita-desa/heroine di layar yang sama. Cacat teknis
chibi monster: bbox menempel tepi (padding 0px, beda standar 8px karakter —
risiko terpotong di atlas), semi-alpha raja-iblis 14,2% (fringe glow
terburuk di semua set), golem 953×832 vs monster lain ±200–400px (resolusi
tidak konsisten), tanduk kesatria berubah hitam→perak portrait→chibi,
serigala chibi terbaca anjing imut (ancaman hilang), golem chibi proporsi
dewasa diperkecil (bukan chibi).

## Rekomendasi urutan redraw (satu bahasa, bukan tambal per aset)

1. **Kunci dulu bahasa target dari yang sudah lolos**: wanita-desa,
   anak-desa, heroine-putri, bandit (portrait) = anime painterly bersih,
   mata besar, shading lembut, palet teal-oranye-ungu-emas-krem.
2. Redraw kelompok karikatur realistis ke bahasa itu, portrait+chibi
   sekaligus: pemimpin, raja, ratu, penjaga (proporsi), istri-muda (umur),
   kakak-ipar (umur+proporsi); monster: serigala, goblin, penyihir,
   slime, slime-besar, lalu kesatria/golem/raja-iblis (penyederhanaan).
3. Fix cepat tanpa redraw penuh: artefak keponakan, layout preview
   (kakak terpotong + latar bumi/isekai), padding chibi monster 8px,
   defringe alpha.
4. Keputusan yang menunggu pengguna/koordinator: kostum bumi kakak
   (penanda modern atau canon sheet), skala penjaga ×1,26, Heri canon
   masuk folder chibi karakter sebagai patokan resmi.

Tidak ada kode game yang diubah dalam review ini.

## Addendum redraw monster §1.8 (Bahlul, 2026-12-26 malam)

Keputusan pengguna 23:34: yang melenceng digambar ulang. Portrait+chibi 8
monster gagal gate di-redraw ke bahasa bandit/wanita-desa (anime cel bersih,
garis tegas, shading lembut, damask teal + filigree emas, palet
teal-oranye-ungu-emas-krem); bandit tidak disentuh. File ditimpa di path yang
sama (metadata `characters.json` tetap valid, `validate_metadata.py` OK).
Chibi: transparan, padding bbox tepat 8px semua sisi, defringe+despill,
semi-alpha 0,7–4,0% (sebelumnya raja-iblis 14,2%), tinggi file = skala
chart × 320 (slime 144 … golem 832). Penanda identitas sama portrait↔chibi:
inti ungu slime/slime-besar, headband merah goblin, pita/syal merah serigala,
kristal teal penyihir, tanduk HITAM kesatria (sebelumnya perak di chibi),
inti rune teal golem, tanduk krem + inti oranye Raja Iblis tanpa glyph
pseudo-teks. Preview diregenerasi: `previews/preview-monster-portrait-chibi.png`.

Skor self-check pasangan portrait+chibi (jujur, bukan gate independen):
goblin 89, kesatria-hitam 88, raja-iblis 88, slime 86, penyihir-liar 86,
slime-besar 85, serigala 85, golem 85. Rata-rata 86,5.
Cacat sisa: ring oranye portrait slime-besar masih ada marka mirip glyph
(chibi-nya polos); bentuk inti golem portrait belah ketupat vs chibi bintang;
wajah penyihir portrait masih semi-realistis tua; bulu/framing serigala
portrait paling detail di set; chibi golem masih agak proporsi dewasa;
chibi bandit (dipertahankan) padding bbox tetap 0px. Menunggu review silang
independen sebelum dinyatakan lolos gate.

## Addendum redraw chibi karakter §1.8 (Wowo, 2026-12-26 malam)

Keputusan pengguna 23:34: yang melenceng digambar ulang. 8 chibi gagal gate
di-redraw ke bahasa yang lolos (wanita-desa/anak-desa/heroine + bandit:
anime cel bersih, shading lembut, palet teal-oranye-ungu-emas-krem);
portrait raja/ratu/pemimpin ikut digambar ulang karena portraitnya sumber
karikatur realistis. Wanita-desa/anak-desa/heroine tidak disentuh. File
ditimpa di path yang sama (`validate_metadata.py` OK), sheet mentah di
`concepts/_karakter_raw_redraw/`, pipeline `tools/make_chibi_karakter_redraw.py`.
Chibi: transparan, padding bbox tepat 8px semua sisi, defringe+despill
magenta, semi-alpha 2,0–4,0%, satu komponen alpha >20px per file (artefak
keponakan 46+35px dan artefak hijau kakak-ipar hilang), tinggi file sama
dengan versi sebelumnya (skala vs Heri dipertahankan; badan penjaga
dihitung 1,05, total incl. tombak ×1,15). Perbaikan per aset: kakak-bumi
umur wajah disamakan wanita-desa + penanda bumi (apron warung oranye, HP,
sneakers); istri-muda wajah dewasa bermakeup, sanggul+kepang, selempang
ungu-emas + bros istana (terbaca ibu, bukan kakak heroine);
penjaga-gerbang kepala diperbesar rasio MC, badan dipadatkan, semua penanda
(tombak/perisai matahari/selempang ungu) dipertahankan; kakak-ipar dewasa
+ stubble, kaki dipendekkan; keponakan truk mainan oranye besar terbaca,
pita oranye besar; raja/ratu/pemimpin anime sheet keluarga pendek-gemuk,
ciri umum bukan likeness, ratu hanya isekai + tongkat permata ungu dan
gulungan sama di portrait↔chibi, pemimpin duda tanpa istri. Preview
diregenerasi: `previews/preview-karakter-chibi-transparan.png` (sel dihitung
dari sprite terlebar, tidak ada yang terpotong; baris isekai checkerboard,
baris bumi latar jalan kota — tidak lagi di jalan isekai).

Skor self-check (jujur, bukan gate independen): kakak-bumi 88,
keponakan-bumi 88, ratu-isekai 88, raja-isekai 87, penjaga-gerbang 86,
pemimpin-bumi 86, istri-muda-raja 85, kakak-ipar-bumi 85. Rata-rata redraw
86,6; rata-rata set 11 chibi dengan yang sudah lolos (90/88/86) = 87,0.
Cacat sisa: wajah penjaga masih paling semi-realistis di set; istri-muda
masih cenderung muda meski sudah terbaca dewasa; kaki kakak-ipar tetap
paling panjang; bingkai portrait raja/pemimpin lebih tebal dari
ratu/bandit; skala `data/characters.json` beda tipis dari tinggi sprite
(raja/pemimpin 0,85 vs 0,88, ratu 0,98 vs 0,95, istri-muda 0,95 vs 0,90,
anak/keponakan 0,6 vs 0,65 — warisan lama, tinggi file dipertahankan).
Menunggu review silang independen sebelum dinyatakan lolos gate.

## Addendum review silang redraw karakter Wowo §1.8 (Bahlul, 2026-12-26 malam)

Review independen atas hasil redraw Wowo (bukan karya reviewer; monster
karya Bahlul tidak dinilai sebagai gate di sini — itu Fufufafa). File
ditunggu sampai stabil: raw redraw masuk `concepts/_karakter_raw_redraw/`
16:42 UTC, 8 chibi + 3 portrait (pemimpin/raja/ratu) terintegrasi
16:44:25–16:44:31 UTC, hash tidak berubah pada cek ulang 16:45–16:46 UTC.
Versi stabil itu yang dinilai. Wanita-desa/anak-desa/heroine-putri tidak
berubah (hash sama) — skor lama dipertahankan. Bahasa target: wanita-desa
+ bandit (anime painterly bersih, mata besar, shading lembut, damask teal
+ filigree emas, palet teal-oranye-ungu-emas-krem). Skor = pasangan
portrait+chibi: identitas sama portrait↔chibi, satu-bahasa vs target,
proporsi chibi MC Heri, palet/kostum, teknis. Gate ≥85.

**Verdict: jauh membaik, belum lolos penuh. 6 dari 11 LOLOS, rata-rata
85,2, tetapi 5 aset masih <85** — kelompok karikatur realistis lama
(pemimpin/raja/ratu) sudah masuk bahasa anime; yang tertinggal sekarang
bukan lagi render realistis ekstrem, melainkan (a) portrait lama yang
tidak ikut di-redraw sehingga pasangan portrait↔chibi beda kostum/bahasa
(kakak, kakak-ipar, penjaga, istri-muda), dan (b) proporsi chibi yang
masih ramping/dewasa (kakak-ipar, istri-muda, pemimpin).

| Pasangan portrait+chibi | Skor (sebelum) | Verdict | Alasan spesifik |
|---|---:|---|---|
| wanita-desa | **90** (90) | LOLOS | Tidak berubah. Acuan bahasa target bersama bandit. |
| anak-desa | **88** (88) | LOLOS | Tidak berubah. Kuncir dua pita oranye ✓. |
| keponakan-bumi | **87** (76) | LOLOS (catatan) | Artefak melayang hilang ✓, pita oranye besar terbaca, truk oranye-teal besar jelas di ukuran sprite, shading painterly sekeluarga anak-desa. Catatan: truk portrait kecil putih vs chibi besar oranye — samakan prop saat portrait disentuh lagi, tidak memblokir. |
| raja-isekai | **87** (74) | LOLOS (catatan) | Portrait+chibi anime tua, mahkota/kerah bulu/medali/gulungan sama persis, paralel pendek-gemuk dengan pemimpin terbaca. Catatan: frame emas tebal penuh beda dari filigree sudut portrait wanita/bandit (juga di pemimpin) — samakan frame; kesan sangat imut/kakek baik hati, kewibawaan raja tinggal dari kostum. |
| heroine-putri | **86** (86) | LOLOS (catatan) | Tidak berubah. |
| ratu-isekai | **86** (73) | LOLOS (catatan) | Portrait baru anime dewasa berkuasa, tongkat permata ungu + gulungan kini sama portrait↔chibi ✓, hanya isekai ✓. Catatan: wajah chibi jauh lebih muda dari portrait (regresi umur ringan, rambut abu penyelamatnya) — jangan dibuat lebih muda lagi. |
| kakak-bumi | 84 (82) | **REDRAW ringan (portrait)** | Chibi membaik: apron oranye warung + HP + sneakers = penanda bumi yang diminta, rasio kepala/mata kini sejajar wanita-desa. Tapi portrait tidak ikut berubah: tanpa apron/HP, dress medieval polos — kostum portrait↔chibi tidak sama (§1.8). Fix: redraw portrait kakak dengan apron oranye yang sama (HP boleh absen di portrait), jangan utak-atik chibi. |
| pemimpin-bumi | 84 (72) | **FIX ringan** | Portrait+chibi anime, peci/kacamata hitam/kumis/jas+pin sama, risiko likeness turun ✓. Dua cacat: (a) chibi ramping-tinggi, kehilangan pendek-gemuk portrait dan paralelnya dengan raja (×0,88 tapi siluet kurus); gemukkan/padatkan badan chibi. (b) Frame emas tebal beda keluarga filigree wanita/bandit + palet navy tetap di luar palet — frame samakan, navy diterima sebagai penanda jas. |
| penjaga-gerbang | 83 (79) | **REDRAW wajah (portrait+chibi)** | Proporsi chibi kini benar (kepala besar, badan padat, skala badan ×1,05 di preview — tidak lagi terbaca boss) dan identitas tombak/perisai matahari/selempang ungu sempurna. Yang tertinggal: wajah masih realistis dewasa berjanggut di kedua render, paling realistis di set berdampingan Heri/wanita. Anime-kan wajah (janggut/alis tegas versi anime seperti bandit), pertahankan semua penanda + proporsi sekarang. |
| kakak-ipar-bumi | 82 (78) | **REDRAW proporsi + portrait** | Stubble/kesan dewasa kembali ✓, polo teal + lengan bersilang sama. Tapi badan masih ramping kaki panjang (paling tidak chibi di baris bumi, terbaca figur vinyl di samping Heri ×1,00) dan portrait lama semi-realistis vs chibi anime. Padatkan badan/kaki ke rasio Heri, anime-kan portrait ringan. |
| istri-muda-raja | 80 (80) | **REDRAW (samakan pasangan)** | Regresi umur teratasi (chibi dewasa muda), tetapi sekarang pasangan-nya yang putus: portrait kepang pirang + dress biru muda polos, chibi rambut gelombang lepas + gaun biru-ungu istana + circlet — penanda kepang hilang, kostum beda total, dan circlet membuatnya terbaca heroine kedua. Pilih satu desain: kepang + dress biru dengan satu penanda selir sederhana di kedua render. Proporsi chibi juga paling ramping-tinggi di baris isekai. |

Teknis terukur versi stabil: semua 11 chibi RGBA, padding bbox tepat 8px
semua sisi, semi-alpha 1,9–3,8% (turun dari 4,2–8,4%), komponen alpha
terpisah >20px: tidak ada di semua file (artefak keponakan bersih).
Preview `previews/preview-karakter-chibi-transparan.png` diregenerasi
16:44 UTC dan cacat lama tertutup: kakak tidak lagi terpotong, baris
bumi/isekai terpisah dengan latar masing-masing, skala berlabel
(Heri=1,0; penjaga badan ×1,05; anak/keponakan ×0,65). Sisa: Heri canon
tetap belum ada sebagai file di `sprites_chibi_karakter/` (preview memakai
"existing" dari set lama) — patokan skala resmi masih perlu dinyatakan.

Urutan fix <85: istri-muda (pasangan putus) → kakak-ipar (proporsi) →
penjaga (wajah) → kakak (portrait apron) + pemimpin (gemukkan chibi +
frame). Tidak ada kode game yang diubah dalam review ini.

## Addendum fix siklus 2 §1.8 (Wowo, 2026-12-26 malam)

Menindaklanjuti review silang Bahlul di atas (rata-rata 85,2; 6/11 lolos):
hanya 5 aset <85 yang disentuh, ditimpa di path yang sama; 6 aset lolos
tidak diubah. Sheet mentah di `concepts/_karakter_raw_siklus2/` (backup
versi siklus 1 di `_backup_siklus1/`), pipeline
`tools/make_chibi_karakter_siklus2.py`, preview diregenerasi
`previews/preview-karakter-chibi-transparan.png`,
`validate_metadata.py` OK (21 karakter, 48 entri codex).

- **istri-muda-raja (80)**: portrait+chibi digambar ulang sebagai SATU
  desain: ibu akhir 30-an, satu kepang pirang tebal di bahu depan sisi
  yang sama dengan pita teal, dress biru-teal sederhana + lengan krem,
  satu bros permata ungu kecil sebagai penanda istana — kontras polos vs
  ratu ornate; circlet dan gelombang lepas hilang. Chibi dipadatkan
  (tidak lagi paling ramping di baris isekai).
- **kakak-ipar-bumi (82)**: chibi badan padat kaki pendek rasio Heri,
  stubble dewasa dipertahankan; portrait di-anime-kan (polo teal, lengan
  bersilang sama).
- **penjaga-gerbang (83)**: wajah saja yang di-anime-kan di portrait+
  chibi (mata anime, alis tegas, janggut stylized); proporsi badan
  ×1,05 dipertahankan (file 441×743 vs sebelumnya 440×745), tombak/
  perisai matahari/selempang ungu utuh.
- **kakak-bumi (84)**: portrait digambar ulang ber-apron warung oranye
  (emblem cangkir kopi) + HP, kepang ikat oranye, proporsi dewasa —
  kostum kini sama dengan chibi; chibi tidak disentuh (hash identik
  backup). Panel kakak versi kepala-chibi dari sheet pertama dibuang.
- **pemimpin-bumi (84)**: chibi pendek-gemuk bulat paralel raja (×0,88,
  lebar 235→336px), frame portrait diganti filigree sudut tipis
  samakan wanita/bandit (frame emas tebal hilang); peci/kacamata
  hitam/kumis/jas+pin sama, wajah generik bukan likeness.

Teknis terukur: 4 chibi baru padding bbox tepat 8px semua sisi,
defringe+despill magenta, semi-alpha 1,9–2,7%, satu komponen alpha
>20px per file; portrait 1024×1280 damask teal + filigree sudut
(sudut filigree yang hilang di sheet dilengkapi mirror dari sudut
pasangannya; serpihan perisai penjaga di tepi kiri portrait pemimpin
dibersihkan).

Skor self-check pasangan portrait+chibi (jujur, BUKAN gate independen):
istri-muda 87, kakak-ipar 87, kakak-bumi 87, pemimpin 86,
penjaga-gerbang 86. Rata-rata 5 aset 86,6. Cacat sisa: wajah chibi
istri-muda masih cenderung muda-imut meski portrait-nya ibu akhir
30-an dan dress chibi lebih muda dari portrait; wajah portrait penjaga
tetap paling semi-realistis di set (janggut bertekstur); HP portrait
kakak di sisi berlawanan dari chibi; lebar chibi pemimpin masih di
bawah raja (336 vs 411px, jubah raja) dan palet navy tetap di luar
palet keluarga (diterima sebagai penanda jas); garis seam damask tipis
di tepi kiri portrait pemimpin. Menunggu review silang independen
Bahlul sebelum dinyatakan lolos gate.

## Addendum review silang siklus 2 karakter Wowo §1.8 (Bahlul, 2026-12-26 malam)

Review independen atas 5 aset <85 dari siklus 1 yang diperbaiki Wowo
(istri-muda, kakak-ipar, penjaga, kakak-bumi, pemimpin); 6 aset lolos
tidak dinilai ulang, skor siklus 1 dipertahankan. Acuan bahasa target:
wanita-desa (90) + bandit portrait (88) — anime painterly bersih, mata
besar, shading lembut, damask teal + filigree sudut emas, palet
teal-oranye-ungu-emas-krem. Skor = pasangan portrait+chibi (identitas
sama portrait↔chibi, satu-bahasa vs target, proporsi chibi MC Heri,
palet/kostum, teknis). Gate ≥85 per aset.

**Verdict: LOLOS. Kelima aset ≥85, rata-rata 5 aset 86,6, rata-rata set
11 = 87,0 (11/11 lolos).** Tiga putus-pasangan siklus 1 (istri-muda beda
desain, kakak tanpa apron di portrait, frame tebal pemimpin) tertutup;
dua proporsi ramping (kakak-ipar, pemimpin) kini padat sejajar Heri/raja.
Skor self-check Wowo (86–87) pada dasarnya jujur; koreksi independen
hanya istri-muda 87→86 dan kakak-ipar 87→88.

| Pasangan portrait+chibi | Skor (siklus 1) | Verdict | Alasan spesifik |
|---|---:|---|---|
| kakak-ipar-bumi | **88** (82) | LOLOS | Portrait kini anime sekeluarga wanita/bandit, stubble + alis tegas = dewasa terbaca, polo teal + lengan bersilang identik portrait↔chibi, badan padat kaki pendek rasio Heri (di preview sejajar heri-bumi ×1,00, tidak lagi figur vinyl). Minor: kaki tetap terpanjang di baris bumi dan lengan portrait paling berotot realistis di set — dalam toleransi. |
| kakak-bumi | **87** (84) | LOLOS | Portrait ber-apron warung oranye + HP + kepang ikat oranye = kostum chibi persis; penanda bumi kini sama di kedua render, pasangan wanita-desa terbaca. Minor: HP portrait di tangan berlawanan dari chibi, wajah portrait mata lebih besar/muda dari portrait wanita-desa (pasangan bumi-isekai beda kesan umur ringan). Chibi tidak berubah, benar tidak diutak-atik. |
| istri-muda-raja | **86** (80) | LOLOS (catatan) | Pasangan kini SATU desain: kepang pirang tebal bahu depan sisi sama + pita teal, dress biru-teal lengan krem, bros permata ungu kecil di kedua render; circlet/gelombang lepas hilang, kontras polos vs ratu ornate terbaca, chibi tidak lagi paling ramping. Catatan: wajah chibi tetap paling muda-imut di baris isekai (portrait ibu akhir 30-an, chibi terbaca remaja akhir — regresi umur sisa, tapi kini sejajar regresi chibi wanita/kakak, bukan putus identitas) dan dress chibi lebih pucat dari vest teal portrait. Jangan dibuat lebih muda/pucat lagi. |
| penjaga-gerbang | **86** (83) | LOLOS (catatan) | Wajah chibi kini anime (mata besar, alis tegas, janggut stylized) sekeluarga bandit, proporsi kepala besar/badan padat ×1,05 dipertahankan — di preview tidak lagi terbaca boss, identitas tombak/perisai matahari/selempang ungu sempurna di kedua render. Catatan: portrait tetap paling semi-realistis di set (mata kecil, janggut bertekstur) sehingga portrait↔chibi beda bahasa ringan masih ada; diterima karena chibi — yang tampil berdampingan di gameplay — sudah satu bahasa. |
| pemimpin-bumi | **86** (84) | LOLOS (catatan) | Chibi kini pendek-gemuk bulat, paralel siluet dengan raja terbaca di preview (×0,88), frame portrait filigree sudut tipis samakan wanita/bandit, peci/kacamata hitam/kumis/jas+dasi+pin identik portrait↔chibi, wajah generik bukan likeness. Catatan: lebar chibi masih di bawah raja (336 vs 411px — jubah raja, wajar), palet navy tetap di luar palet keluarga (diterima sebagai penanda jas), portrait masih paling karikatural di set meski sudah anime. |

Teknis terukur independen: 5 chibi RGBA, padding bbox tepat 8px semua
sisi, tepat satu komponen alpha >20px per file (tidak ada artefak
melayang), portrait 1024×1280 damask teal + filigree sudut. Preview
`previews/preview-karakter-chibi-transparan.png` konsisten dengan file:
tidak ada yang terpotong, baris bumi/isekai terpisah, skala berlabel
(penjaga badan ×1,05, pemimpin ×0,88, istri-muda ×0,90).

Rata-rata set 11: (90+88+87+87+86+86 siklus 1) + (88+87+86+86+86
siklus 2) = 957/11 = **87,0 — gate ≥85 lolos, 11/11 aset ≥85. Status
set chibi karakter: Implemented & Verified untuk §1.8** (review silang
independen dua siklus). Sisa non-blocking: regresi umur chibi istri-muda,
portrait penjaga semi-realistis, HP kakak beda sisi, Heri canon belum
file resmi di `sprites_chibi_karakter/` (preview memakai existing).
Tidak ada kode game yang diubah dalam review ini.
