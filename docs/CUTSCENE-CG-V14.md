# Cutscene CG Portrait v14 — Intro 7 Chapter + Gerbang Desa

Penulis: Bahlul (visual/cutscene), 2026-12-27.
Arahan Guren: cutscene portrait full animasi/CG visual novel, bukan in-game;
scene laser/jidat malam hari di jendela, CG 3–5 slide.
Status: **Implemented but Not Verified** — 32 CG selesai + terinspeksi sendiri
berdampingan sheet keluarga §1.8; review style Wowo + QC Fufufafa belum masuk.
`scripts/main.gd` **tidak diubah**; integrasi menyusul Ganjar/koordinator.

## Audit reuse intro_v12 / cutscene_v13

BG lama (`ch2_warung…ch8_gerbang_desa`, `bg-ch1-gang…`, `bg-hutan-bangun…`)
semuanya 720×1280 tetapi **scene kosong tanpa karakter** — layak sebagai
acuan lokasi/style dan BG panel dialog lama, **tidak layak** jadi CG VN
full-bleed (karakter harus hidup di dalam scene, bukan bust tempelan).
Karena itu 32 CG dibuat baru; portrait lama dipakai sebagai referensi
identitas generate: `concepts/portrait-keluarga-cek-bumi-isekai.png`,
`intro_v12/portrait-heri-bumi.png`, `portrait-wanita-desa-anak.png`,
`portrait-penjaga-gerbang.png`. Aset lama tidak dihapus/diubah.

## Metode

Generate per chapter sebagai sheet 2×2 panel portrait 1440×2560
(raw di `assets/cutscene_cg_v14/_raw/`), lalu slice tepat per panel
`tools/make_cg_v14.py` → **720×1280 PNG full-bleed** di
`assets/cutscene_cg_v14/`. Seam horizontal hasil generate tidak selalu
1280 (terukur 1232–1298); script memakai seam terukur per sheet lalu
resize panel ke 720×1280 (stretch vertikal ≤4%, tanpa sliver panel
sebelah — terverifikasi preview). Wajah di 2/3 atas, 1/3 bawah lebih
tenang/gelap untuk kotak dialog/text bubble overlay kode.
Tanpa teks terbakar: TV/ponsel/papan status abstrak/kosong, teks dari locale.

## Daftar CG (4 beat/chapter; Ch7 laser 4 slide)

| Chapter | File |
|---|---|
| Ch1 Kehidupan Kurir | `cg-ch1-1-cek-label`, `cg-ch1-2-serah-paket`, `cg-ch1-3-motor-gang`, `cg-ch1-4-rute-panjang` |
| Ch2 Warung & Berita | `cg-ch2-1-warung-tv`, `cg-ch2-2-bisik-pengunjung`, `cg-ch2-3-heri-menatap-tv`, `cg-ch2-4-teh-ibu-warung` |
| Ch3 Pulang ke Rumah | `cg-ch3-1-keponakan-menyambut` (twin-tails pita oranye), `cg-ch3-2-makan-keluarga`, `cg-ch3-3-kakak-mengingatkan`, `cg-ch3-4-sofa-keluarga` |
| Ch4 Tengah Malam & Kulkas | `cg-ch4-1-kulkas-tengah-malam`, `cg-ch4-2-scroll-berita`, `cg-ch4-3-mengetik-sindiran` (tumpukan formulir+printer), `cg-ch4-4-menguap-tidur` |
| Ch5 Pedagang Mencurigakan | `cg-ch5-1-gerobak-asing`, `cg-ch5-2-pedagang-bertanya`, `cg-ch5-3-heri-curiga`, `cg-ch5-4-menoleh-pulang` |
| Ch6 Titik Merah Mainan | `cg-ch6-1-titik-merah-dada`, `cg-ch6-2-laser-mainan` (anak twin-tails + laser mainan), `cg-ch6-3-pertanyaan-anak`, `cg-ch6-4-rasa-aman-palsu` |
| Ch7 Laser Jendela Malam (revisi v0.13.4) | `cg-ch7-1-laser-jendela-malam` (Heri kaos putih + kolor di kamar, titik merah laser di jidat), `cg-ch7-2-laser-jidat-closeup` (dari luar jendela, laser di jidat), `cg-ch7-3-burung-beterbangan` (tanpa gore/penembak/senjata); panel bangun isekai di game = `cg-isekai-kolor-1-bangun-hutan` (kaos+kolor, panel pertama `isekai_open`). `cg-ch7-4-bangun-isekai-papan-status` (hoodie lama) **superseded**: tidak direferensikan code, dikecualikan dari export, hanya arsip komposisi |
| Gerbang Desa (Isekai Ch1) | `cg-gerbang-1-lari-ke-desa` (slime/goblin jauh di semak), `cg-gerbang-2-dihadang-penjaga`, `cg-gerbang-3-wajah-yang-dikenal` (wanita mirip kakak + anak twin-tails), `cg-gerbang-4-paket-pertama` |

Preview per chapter: `previews/preview-cg-ch1.png` … `preview-cg-ch7.png`,
`previews/preview-cg-ch8-gerbang.png` (4 panel berlabel berdampingan).
Beat layar hitam Ch7 di antara slide 3→4 cukup fade-to-black di kode
(slide CG ke-5 tidak perlu aset). Kontinuitas kostum revisi: Heri
kaos putih + kolor sejak kamar Ch7, kontinu bangun isekai
(`cg-isekai-kolor-*`) dan gerbang kolor sampai reveal outfit porter
sesudah diterima desa. Preview `preview-cg-ch7.png` diregenerasi
v0.13.4 dari panel jadi (urutan: ch7-1, ch7-2, ch7-3,
cg-isekai-kolor-1) via `python3 tools/make_cg_v14.py ch7` — script
tidak lagi men-slice Ch7/gerbang hoodie dari sheet raw lama agar revisi
Bahlul tidak tertimpa.

## Review style §1.8 — catatan Bahlul untuk Wowo (saling review)

Yang sudah dicek sendiri vs sheet keluarga: satu bahasa painterly anime,
palet teal-oranye-ungu-emas-krem, proporsi normal (bukan chibi), Heri
kacamata hitam persegi + hoodie merah-hitam konsisten 32/32 panel,
kakak/wanita desa kepang samping + dress teal + selempang oranye,
anak perempuan twin-tails pita oranye (keponakan Ch3, anak tetangga Ch6,
anak desa gerbang), penjaga tombak+perisai matahari+selempang ungu.
Tidak ada teks terbaca, tidak ada gore/penembak/sosok pemindah.

Minta cek Wowo khususnya:
1. `cg-ch6-2` Heri terpotong separuh di tepi kiri (komposisi over-shoulder
   disengaja agar beam laser mainan terbaca) — terima atau redraw?
2. `cg-gerbang-2` batang tombak penjaga dekat wajah Heri — terbaca
   menghadang atau terlalu mengancam untuk tone?
3. Keponakan Ch3 memakai dress teal (warisan sheet) di bumi — penanda
   modern perlu ditambah, atau terima sebagai canon sheet? (temuan lama
   QC style kakak-bumi yang sama.)
4. Wajah pelanggan/pengunjung/pedagang/ibu warung: cukup beda orang dan
   sekeluarga style, tidak tempelan?

Belum ada skor gate yang diklaim; putusan lolos menunggu Wowo/Fufufafa.

## Catatan integrasi

- Total folder ±52 MB (PNG ±1–1,7 MB/file + raw webp); konversi WebP/JPG
  saat import agar APK tidak membengkak, `_raw/` exclude dari export.
- Urutan tampil mengikuti `docs/INTRO-7-CHAPTER-DIALOG.md`; CG beat
  memetakan panel dialog berurutan, gameplay Ch1/Ch5/gerbang di antara
  beat pembuka–penutup sesuai naskah.

## Addendum 2026-12-27 — CG gerbang revisi kolor (Bahlul)

Pengganti beat gerbang hoodie untuk dialog revisi kolor
(`CUTSCENE-CG-MAPPING.md` Isekai Ch1b panel 1–9). 4 CG baru 720×1280
full-bleed di `assets/cutscene_cg_v14/`, preview
`previews/preview-cg-gerbang-kolor.png`. Metode sama: sheet 2×2
1440×2560 (raw `_raw/media-generation-edit-this-exact-2x2-panel-imag-0-f03738f0-*.webp`,
seam terukur 1261), slice per panel. Status: **Implemented but Not
Verified** (review Wowo/Fufufafa belum masuk); `main.gd` tidak diubah.

| File | Beat |
|---|---|
| `cg-gerbang-kolor-1-dicegat-penjaga` | Heri kaos piyama krem + kolor teal motif bintang oranye selutut (kontinu `cg-isekai-kolor-*`; jubah daun dihapus total 2026-12-27, lihat addendum outfit), tangan terangkat, keranjang sayur latar depan menutup sebagian kaki; penjaga menghadang tombak menyamping |
| `cg-gerbang-kolor-2-selendang-wanita-desa` | Wanita mirip kakak (kepang samping, dress teal, selempang oranye) menyodorkan selendang merah bertrim emas; anak twin-tails pita oranye mengintip bawa keranjang; Heri tertegun hampir memanggil |
| `cg-gerbang-kolor-3-reveal-pakaian-porter` | Reveal outfit porter canon (kemeja krem, harness kulit silang, ransel+gulungan tikar), selendang merah kini syal porter; penjaga melunak, tombak tegak istirahat |
| `cg-gerbang-kolor-4-paket-pertama` | Serah bungkusan pertama di jalan desa, anak melambai, penjaga latar tanpa kacamata (hasil edit lokal; versi awal penjaga ikut berkacamata) |

Catatan jujur untuk reviewer: batang tombak panel 1 lewat setinggi
wajah Heri (menyamping, bukan ditodongkan — terima atau redraw?);
twin-tails anak terbaca dari satu pita oranye + ekor kedua di belakang
bahu, bukan dua pita simetris; tatapan penjaga panel 1 tegas ke Heri,
bukan menoleh sopan seperti catatan mapping. Humor sopan terjaga:
kolor selutut longgar, tidak ada tokoh menatap/menertawakan tubuh Heri,
tanpa teks terbakar. CG gerbang hoodie lama tidak dihapus (acuan
komposisi), jangan diintegrasikan dengan dialog kolor.

## Addendum 2026-12-27 — Samakan outfit kaos+kolor (Bahlul, review Guren)

Review Guren: kaos+kolor Heri tidak sama antar gambar. Acuan sheet
isekai/gerbang kiriman Guren: **kaos krem polos longgar + kolor teal
selutut motif bintang/kubus kecil oranye-krem, tanpa jubah daun**.
Status: **Implemented but Not Verified** (QC mandiri berdampingan selesai;
review Wowo/Fufufafa + persetujuan Guren belum masuk). Dialog tidak
diubah; `scripts/main.gd`, data/skins, skeleton, version, build tidak
disentuh.

Audit panel kaos/kolor yang dipakai game:

| Panel | Temuan audit | Tindakan |
|---|---|---|
| `cg-ch4-1..4` tengah malam | Hoodie merah-hitam + celana panjang, bukan kaos/kolor — tidak kontinu dengan piyama Ch7 | **Diganti**: sheet 2×2 edit ke kaos krem + kolor teal motif bintang/kubus (raw `_raw/media-generation-edit-the-first-image-which-is-0-711fa5b8-*.webp`, seam 1279), slice 720×1280. Beat sama; komposisi bergeser ringan: panel 2 sofa→meja dapur, panel 4 close-up→full-body menguap di pintu kamar |
| `cg-ch7-1` kamar, `cg-ch7-2` luar jendela | Sudah acuan: kaos krem longgar + kolor teal motif bintang/kubus, titik laser merah di jidat, tanpa gore/penembak | Tidak diubah |
| `cg-isekai-kolor-1..4` bangun/status/asap/lari | Kaos/kolor benar tetapi **jubah daun hijau** muncul di keempat panel lalu hilang di gerbang | **Diganti**: sheet 2×2 edit menghapus jubah daun total, lengan + kaos krem terbuka, latar hutan terisi seamless (raw `_raw/media-generation-edit-the-first-image-which-is-0-06972d86-*.webp`, seam 1282), slice 720×1280 |
| `cg-gerbang-kolor-1..2` dicegat/selendang | Sudah acuan, tanpa jubah daun | Tidak diubah |
| `cg-gerbang-kolor-3..4` | Outfit porter pasca-reveal, di luar scope kaos/kolor | Tidak diubah |

Panel lama (hoodie Ch4 + jubah daun isekai) dibackup di
`assets/cutscene_cg_v14/_raw/backup-outfit-20261227/`.
`tools/make_cg_v14.py` diperbarui: sheet `ch4` kini sheet kaos/kolor
(seam 1279) dan preview `isekai-kolor`/`gerbang-kolor` bisa diregenerasi
dari panel jadi — regenerasi tidak mengembalikan outfit lama.
Preview diregenerasi: `previews/preview-cg-ch4.png`,
`preview-cg-ch7.png` (ch7-1, ch7-2, ch7-3 burung, isekai-kolor-1),
`preview-cg-isekai-kolor.png`, `preview-cg-gerbang-kolor.png`, plus QC
berdampingan 12 panel kaos/kolor `previews/preview-cg-outfit-kaos-kolor.png`.

QC mandiri berdampingan: outfit seragam 12/12 panel (kaos krem polos
longgar, kolor teal selutut motif bintang/kubus oranye-krem), jubah daun
0 panel, wajah + kacamata hitam persegi + style painterly §1.8 konsisten,
laser jidat Ch7-1/2 tetap, tanpa gore/penembak.
Cacat sisa jujur: kepadatan/ukuran motif kolor tidak identik piksel antar
panel (Ch7 motif lebih kecil-rapat, gerbang-1/2 kubus lebih jarang) —
jenis motif, warna, dan panjang sama; teks "Lv. 0" terbakar di papan
status isekai-2 warisan panel lama dipertahankan; Heri gerbang-1 terbaca
lebih muda/kecil dibanding penjaga (warisan panel lama, tidak diubah);
kolor ch7-2 hanya terlihat sebagian di bawah frame close-up.
