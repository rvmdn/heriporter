# Mapping CG / Bubble Intro 7 Chapter + Gerbang — untuk Ganjar

Penulis: Masanis (riset/dialog/canon), 2026-12-27.
Status: **Implemented but Not Verified** — dokumen mapping selesai dan
diaudit terhadap locale + aset di disk; integrasi kode dan cek visual
bubble di HP **belum** dilakukan. Revisi gerbang desa 2026-12-27
(Masanis): dialog `gate1–9` ditulis ulang di locale (Heri hanya
berkolor, dibantu wanita mirip kakak + anak twin-tails, lalu diberi
pakaian porter desa); `scripts/main.gd` **tidak diubah**, jadi panel
baru belum tampil sampai Ganjar mengintegrasikan urutan §4 gerbang.

Sumber yang diaudit (bukan dari ingatan):

- Naskah: `docs/INTRO-7-CHAPTER-DIALOG.md`
- Teks tampil: `data/locales/id.json` + `data/locales/en.json`
  (85 kunci `intro.*`, himpunan id=en; `tools/validate_locales.py` = VALID,
  783=783 kunci sesudah revisi gerbang)
- Urutan panel nyata: `INTRO_FLOW` / `INTRO_SEGMENTS` di `scripts/main.gd`
  (dibaca saja). Catatan: naskah menulis Ch7 = 5 panel dan Isekai Ch1 =
  3 pembuka + 6 gerbang, tetapi kode menggabungkan bangun-isekai +
  papan status ke segmen `isekai_open` (5 panel) agar tidak dobel.
  **Mapping ini mengikuti urutan kode**, kecuali segmen gerbang:
  kode masih 6 panel lama, locale/mapping revisi ini 9 panel
  (`gate1–9`) — selisih itu pekerjaan integrasi Ganjar, bukan
  ketidaksesuaian yang boleh dibiarkan diam-diam.
- Aset di disk: `assets/intro_v12/`, `assets/cutscene_v13/`,
  `assets/karakter_hidup/` (bust pembicara bumi).

---

## 1. Definisi format (keputusan mapping ini)

| Kode | Format | Kapan dipakai |
|---|---|---|
| **CG-FULL** | Ilustrasi full-screen, tanpa kotak dialog bawah; teks (kalau ada) hanya 1 bubble/caption kecil yang tidak menutup subjek. Tap untuk lanjut. | Beat pembuka chapter (establishing), reveal, klimaks emosi/ancaman, hening/layar hitam. Maks ±2 per chapter agar tetap terasa spesial dan hemat aset. |
| **CG+BUBBLE** | CG/BG yang sama tetap tampil (boleh crop/zoom ringan), bubble komik berganti per panel dengan ekor ke pembicara. | Percakapan biasa di lokasi yang sama. Ini format mayoritas — 1 CG melayani 3–5 panel. |
| **CAPTION** | Kotak persegi narasi/suara media, tanpa ekor, tanpa bust. | TV warung, hening, layar hitam, narasi papan status. Bukan ucapan tokoh, jadi jangan diberi bubble. |
| **THOUGHT** | Bubble awan (monolog batin), ekor berupa lingkaran kecil. | Monolog Heri yang tidak diucapkan ke siapa pun. |
| **UI-CARD** | Kartu full-width di atas CG yang diredupkan. | Pilihan unggahan Ch4, papan status, ringkasan skip. Teks panjang memang tidak muat di bubble — dan tidak perlu dipaksa. |
| **GAMEPLAY** | Bukan panel; penanda transisi di mapping. | Stage motor/jalan/lari di antara panel pembuka dan penutup. |

Aturan posisi konsisten dengan cutscene existing: Heri/pihaknya **kiri**,
lawan bicara **kanan**; bubble di sisi pembicara, ekor menunjuk tokoh di
CG. Bila CG existing hanya BG kosong (belum ada tokoh di dalam gambar),
tokoh ditampilkan sebagai bust/standing di sisi yang sama — bubble tetap
di atas bust itu. Jangan menampilkan bust Heri saat tokoh lain bicara
(aturan QC v0.12 yang sudah ada di kode).

## 2. Audit muat teks bubble (angka nyata dari locale)

46 baris dialog/pilihan intro (`intro.*.line*`, `.gate*`, `.choice*`)
dihitung panjangnya di kedua bahasa; yang menentukan adalah bahasa
terpanjang per baris (sering EN, bukan ID):

- **30 baris ≤70 karakter** di kedua bahasa → bubble standar, nyaman.
- **12 baris 71–85** → bubble lebar (lihat spec di bawah), 3 baris teks.
- **4 baris >85** → tidak muat bubble standar; masing-masing sudah
  diberi perlakuan khusus di tabel per chapter (split / UI-CARD /
  bubble lebar 4 baris untuk panel CG-FULL).

Spec bubble yang diasumsikan mapping ini (portrait 720×1280, untuk
Ganjar verifikasi di perangkat):

- Bubble standar: lebar maks ±62% layar, padding ±16px, font ≥28px,
  maks 3 baris (±24–29 karakter/baris) → budget **≤70 karakter**.
- Bubble lebar: lebar maks ±78% layar, maks 3–4 baris → budget
  **71–90 karakter**. Hanya untuk panel yang ditandai "lebar" di tabel.
- **>90 karakter: jangan dikecilkan font-nya.** Split jadi 2 ketukan
  atau UI-CARD. Font kecil di HP adalah kegagalan QC yang sudah pernah
  terjadi; jangan diulang demi satu baris.
- Label nama pembicara: chip kecil di tepi atas bubble (bukan di dalam
  teks), agar tidak memakan budget karakter.

Baris >85 dan perlakuannya (ringkas; detail di tabel chapter):

| Kunci | ID/EN | Perlakuan |
|---|---|---|
| `intro.ch2.line1` | 105/105 | CAPTION TV, split 2 ketukan di titik pertama |
| `intro.ch1.line1` | 76/102 | CG-FULL pembuka; bubble lebar 4 baris, atau split di kalimat ke-3 untuk kedua bahasa |
| `intro.ch4.choice_a` / `choice_b` | 85/93, 85/102 | UI-CARD postingan, bukan bubble |

Revisi gerbang menghapus ketiga baris gate >85 lama; kini tidak ada
baris gate di atas 80 karakter (terpanjang `gate3` EN 80). Baris
intro lain tidak perlu ditulis ulang demi bubble; selesai dengan format. Split `ch2.line1` bisa dilakukan kode di tanda
titik pertama tanpa kunci locale baru, atau Masanis menambah kunci
`line1a/line1b` bila Ganjar lebih suka data eksplisit — keputusan
integrasi, bukan blocker.

## 3. Ringkasan skip — terverifikasi ada

Setiap segmen punya ringkasan skip satu baris di locale **dan** di
`INTRO_SEGMENTS` kode; teks keduanya sama. Format tampil: **UI-CARD**
full-width (bukan bubble), judul chapter + ringkasan + tombol lanjut.
Panjang 64–93 (ID) / 78–102 (EN) karakter → kartu harus muat 3 baris;
`ch6/ch7.summary` EN (102) dan `summary_gate` ID (93) adalah yang
terpanjang, jadikan patokan ukuran kartu.

| Segmen kode | Kunci ringkasan | ID/EN |
|---|---|---|
| `ch1_open` + `ch1_close` | `intro.ch1.summary` | 77/84 |
| `ch2` | `intro.ch2.summary` | 71/81 |
| `ch3` | `intro.ch3.summary` | 81/94 |
| `ch4` | `intro.ch4.summary` | 64/97 |
| `ch5_open` + `ch5_close` | `intro.ch5.summary` | 77/85 |
| `ch6` | `intro.ch6.summary` | 65/102 |
| `ch7` | `intro.ch7.summary` | 76/102 |
| `isekai_open` | `intro.isekai1.summary_open` | 78/78 |
| `isekai_gate` | `intro.isekai1.summary_gate` | 93/98 |

Catatan: ringkasan Ch1 dan Ch5 dipakai bersama segmen pembuka+penutup
(sudah begitu di kode) — skip di penutup menampilkan ringkasan yang
sama; dapat diterima, tidak menyesatkan. Ringkasan bebas spoiler
target sebenarnya dan sosok pemindah, sesuai guardrail canon.

---

## 4. Mapping per chapter

Kolom "Aset CG/BG" hanya menyebut file yang **terverifikasi ada di
disk** saat audit; "CG baru" berarti ilustrasi tokoh-di-dalam-scene
yang belum ada dan perlu dibuat Bahlul/Wowo bila format CG-FULL mau
penuh — sampai itu ada, fallback-nya BG existing + bust pembicara,
format bubble-nya tidak berubah. Kolom karakter = panjang ID/EN.

### Chapter 1 — Kehidupan Kurir (`ch1_open` → stage1 motor → `ch1_close`)

CG/BG: `assets/cutscene_v13/bg-ch1-gang-perumahan-siang.png` (ada).
Bust: Heri bumi `assets/intro_v12/portrait-heri-bumi.png`, pelanggan
`assets/karakter_hidup/bust-pelanggan.png`.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan bubble/CG |
|---|---|---|---|---|---|
| 1 | `intro.ch1.line1` | Heri (kiri) | 76/102 | **CG-FULL** + bubble lebar | Establishing: Heri di depan rumah pelanggan cek label. EN 102 → bubble lebar 4 baris atau split 2 bubble Heri berurutan. CG baru ideal (Heri+pelanggan+paket); fallback BG gang + 2 bust. |
| 2 | `intro.ch1.line2` | Pelanggan (kanan) | 60/63 | CG+BUBBLE | CG sama, bubble kanan. |
| 3 | `intro.ch1.line3` | Heri (kiri) | 62/62 | CG+BUBBLE | Punchline chapter; boleh zoom ringan ke Heri. |
| — | — | — | — | GAMEPLAY | Stage 1 motor. |
| 4 | `intro.ch1.line4` | Heri | 45/79 | CG+BUBBLE (THOUGHT) | Penutup sesudah gameplay; monolog lihat rute → bubble awan. BG gang sore/malam bila ada varian; BG siang yang sama dapat diterima. |

### Chapter 2 — Warung dan Berita (`ch2`)

CG/BG: `assets/intro_v12/ch2_warung_malam_tv.png` (ada). Bust:
pengunjung 1/2, ibu warung di `assets/karakter_hidup/`.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.ch2.line1` | TV warung | 105/105 | **CG-FULL** + CAPTION split | Wide warung malam, TV menyala. Caption di dekat TV, split: "…kasus serupa kembali terjadi." → sisanya. Tanpa angka korban (canon) — teks sudah patuh. |
| 2 | `intro.ch2.line2` | Pengunjung 1 (kanan) | 61/61 | CG+BUBBLE | Bubble kecil/bisik: font boleh sedikit lebih kecil dari standar, jangan lebih besar. |
| 3 | `intro.ch2.line3` | Pengunjung 2 (kanan) | 49/53 | CG+BUBBLE | Potong cepat; bubble muncul tanpa animasi lambat. |
| 4 | `intro.ch2.line4` | Heri (kiri) | 69/65 | CG+BUBBLE (THOUGHT) | Heri menatap TV, pelan → awan atau bubble biasa volume rendah; pilih awan agar beda dari bisik pengunjung. |
| 5 | `intro.ch2.line5` | Ibu warung (kanan) | 60/59 | CG+BUBBLE | Pengalihan gugup; CG sama. |

### Chapter 3 — Pulang ke Rumah (`ch3`)

CG/BG: `assets/intro_v12/ch3_ruang_keluarga.png` (ada). Bust: kakak
`assets/intro_v12/bust-kakak-bumi.png`; keponakan + kakak ipar di
`assets/karakter_hidup/`.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.ch3.line1` | Keponakan (kanan) | 42/46 | **CG-FULL** + bubble | Sambutan pulang: kehangatan keluarga harus terlihat, bukan diceritakan. CG baru ideal (keluarga di ruang makan); fallback BG + bust keponakan. Panel ini digemakan `gate3` — komposisi mirip disengaja. |
| 2 | `intro.ch3.line2` | Heri (kiri) | 61/85 | CG+BUBBLE lebar | EN 85 menentukan lebar. |
| 3 | `intro.ch3.line3` | Kakak (kanan) | 84/81 | CG+BUBBLE lebar | Satu-satunya peringatan hati-hati; jangan dipotong. |
| 4 | `intro.ch3.line4` | Kakak ipar (kanan) | 61/70 | CG+BUBBLE | |
| 5 | `intro.ch3.line5` | Heri (kiri) | 66/70 | CG+BUBBLE | Punchline; zoom ringan opsional. |

### Chapter 4 — Tengah Malam dan Kulkas (`ch4`, + pilihan unggahan)

CG/BG: `assets/intro_v12/ch4_dapur_tengah_malam_kulkas.png` (ada).

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.ch4.line1` | Heri (kiri) | 55/59 | **CG-FULL** + bubble | Beat ikonik: Heri depan kulkas terbuka tengah malam, cahaya kulkas menerangi wajah. CG baru paling bernilai di chapter ini; fallback BG dapur + bust. |
| 2 | `intro.ch4.line2` | Heri | 73/57 | CG+BUBBLE lebar (THOUGHT) | Scroll ponsel; inset layar ponsel opsional, teks berita tidak perlu terbaca (hindari nama/lembaga nyata). |
| 3 | `intro.ch4.line3` | Heri | 77/65 | CG+BUBBLE lebar (THOUGHT) | Diakhiri "Pilih unggahannya:" → langsung membuka UI-CARD pilihan. |
| 3a | `intro.ch4.choice_a` | — | 85/93 | **UI-CARD** | Kartu postingan full-width, 2 opsi bertumpuk; bukan bubble. |
| 3b | `intro.ch4.choice_b` | — | 85/102 | **UI-CARD** | Sama. Pilihan hanya mengubah teks tampil, tidak mengubah alur. |
| 4 | `intro.ch4.line4` | Heri | 61/65 | CG+BUBBLE | Menguap; CG diredupkan lebih gelap dari panel 1–3 (siap tidur). |

Catatan canon: istilah unggahan yang masih OPEN tidak dipakai teks
ini; beat notifikasi "sedang ditinjau" dari animasi masih PROPOSED
(lihat catatan di `INTRO-7-CHAPTER-DIALOG.md`) — bila disetujui
pengguna, tempatnya UI-CARD notifikasi sesudah panel 4, bukan bubble.

### Chapter 5 — Pedagang Mencurigakan (`ch5_open` → stage2 jalan → `ch5_close`)

CG/BG: `assets/intro_v12/ch5_gang_pedagang_mencurigakan.png` (ada).
Bust pedagang: `assets/karakter_hidup/bust-pedagang-mencurigakan.png`.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.ch5.line1` | Heri (kiri) | 78/82 | CG+BUBBLE lebar (THOUGHT) | Gerobak asing terlihat di CG; Heri mengamati. |
| 2 | `intro.ch5.line2` | Pedagang (kanan) | 59/64 | **CG-FULL** + bubble | Beat ancaman chapter: pedagang tidak menatap dagangan, menatap rumah. Komposisi harus menunjukkan arah tatapan itu — ini informasi visual, dialog saja tidak cukup. CG baru disarankan; fallback BG + bust dengan bubble kanan. |
| 3 | `intro.ch5.line3` | Heri (kiri) | 31/41 | CG+BUBBLE | Bubble pendek = timing komedi; jangan diberi jeda animasi panjang. |
| — | — | — | — | GAMEPLAY | Stage 2 jalan di lingkungan rumah. |
| 4 | `intro.ch5.line4` | Heri | 58/58 | CG+BUBBLE (THOUGHT) | Penutup; gang lebih sepi/gelap dari pembuka bila memungkinkan. |

Guardrail: tidak ada petunjuk siapa target sebenarnya; CG panel 2
menunjukkan pedagang mengamati rumah-rumah secara umum, bukan satu
rumah tertentu yang ditandai.

### Chapter 6 — Titik Merah Mainan (`ch6`)

CG/BG: `assets/intro_v12/ch6_gang_sore_anak_tetangga.png` (ada).
Bust anak tetangga + ibu anak di `assets/karakter_hidup/`.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.ch6.line1` | Heri (kiri) | 39/46 | **CG-FULL** + bubble | Close titik merah di dada Heri. CG baru/inset dada disarankan; titik merah harus terbaca di HP. Ini setup visual untuk Ch7 — komposisi diulang di sana. |
| 2 | `intro.ch6.line2` | Anak tetangga (kanan) | 34/41 | CG+BUBBLE | Anak muncul tertawa pegang mainan laser; reveal mainan harus terlihat di CG/bust, bukan hanya teks. |
| 3 | `intro.ch6.line3` | Anak tetangga (kanan) | 47/44 | CG+BUBBLE | |
| 4 | `intro.ch6.line4` | Heri (kiri) | 64/70 | CG+BUBBLE | Jawaban "orang kaya" — foreshadowing keinginan; beri napas, jangan ditimpa panel 5 cepat-cepat. |
| 5 | `intro.ch6.line5` | Ibu anak (kanan, dari pintu) | 23/32 | CG+BUBBLE kecil | Suara dari kejauhan: bubble kecil di arah pintu, ekor panjang. Rasa aman palsu: CG tetap hangat/tenang, tanpa petunjuk bahaya. |

### Chapter 7 — Pengiriman Terakhir (`ch7` → stage3 → shot)

CG/BG: `assets/cutscene_cg_v14/cg-ch7-1-laser-jendela-malam.png` dkk. (ada; BG gang senja lama superseded untuk chapter ini). Chapter ini
sengaja minimal: **tidak ada bubble percakapan sesudah panel 1.**

Mapping CG terimplementasi (v0.13.4, `INTRO_CG["ch7"]` di
`scripts/main.gd`): panel 1 `cg-ch7-1-laser-jendela-malam` (Heri kaos
putih + kolor di kamar, titik merah laser di jidat), panel 2
`cg-ch7-2-laser-jidat-closeup` (dari luar jendela), panel 3
`cg-ch7-3-burung-beterbangan`; bangun isekai panel pertama
`isekai_open` = `cg-isekai-kolor-1-bangun-hutan` (kaos+kolor).
`cg-ch7-4-bangun-isekai-papan-status` (hoodie lama) superseded: tidak
direferensikan code dan dikecualikan dari export. Sheet preview
`previews/preview-cg-ch7.png` mengikuti urutan empat panel itu.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.ch7.line1` | Heri (kiri) | 54/61 | **CG-FULL** + bubble terpotong | `cg-ch7-1-laser-jendela-malam`: Heri kaos+kolor di kamar menoleh ke jendela, titik merah di jidat (bukan gang — gang hanya Ch6 sore). Bubble berakhir "—" terpotong; tidak ada bubble balasan. |
| 2 | `intro.ch7.line2` | (Hening) | 118/119 | **CG-FULL** + CAPTION | `cg-ch7-2-laser-jidat-closeup` dari luar jendela; tidak ada anak di luar jendela. Caption narasi lebar di bawah, bukan bubble. Beri jeda tap minimum (±1,5 dtk) agar hening terasa — jangan bisa di-skip-tap secepat panel biasa, tapi tombol skip chapter tetap ada. |
| 3 | `intro.ch7.line3` | (Layar hitam) | 78/64 | **CG-FULL hitam** + CAPTION | `cg-ch7-3-burung-beterbangan` (burung dari atap) lalu fade hitam; caption putih kecil. Suara tembakan offscreen + burung (audio existing `shot.wav`); tanpa gore, tanpa penembak terlihat, tanpa bubble. |
| — | — | — | — | GAMEPLAY | Stage 3 + story shot existing, lalu `isekai_open`. |

### Isekai Chapter 1a — Bangun di Hutan (`isekai_open` → stage4 lari)

CG/BG: `assets/cutscene_v13/bg-hutan-bangun-isekai-pagi.png` (ada),
UI papan status `assets/cutscene_v13/ui-papan-status.png` (ada, frame
saja — teks dirender dari locale). Bust Heri isekai:
`assets/cutscene_v13/bust-heri-isekai.png`.

| Panel | Kunci | Pembicara | Kar. | Format | Catatan |
|---|---|---|---|---|---|
| 1 | `intro.isekai1.line1` | Heri (kiri) | 46/51 | **CG-FULL** + bubble | Bangun di hutan asing; kontras terang sesudah layar hitam Ch7 adalah beat-nya. |
| 2 | `intro.isekai1.line2` + `intro.ch7.status_board` + `intro.status_title`/`status_body` | Papan Status | 66/55 | **CG-FULL** + UI-CARD | Papan status melayang di CG; teks status di kartu `ui-papan-status`, caption narasi kecil di bawah. **Tanpa sosok pemindah apa pun** — hanya cahaya + papan (rahasia besar). |
| 3 | `intro.isekai1.line3` | Heri (kiri) | 64/48 | CG+BUBBLE | Reaksi ke papan; CG hutan sama, papan boleh tetap melayang kecil. |
| 4 | `intro.isekai1.line4` | Heri (kiri) | 66/80 | CG+BUBBLE lebar | Desa di kejauhan harus terlihat di CG (asap dapur, gerbang kayu) atau pan ke arah desa. |
| 5 | `intro.isekai1.line5` | Heri (kiri) | 61/59 | CG+BUBBLE | Geraman dari semak (audio), Heri langsung lari → transisi ke gameplay tanpa panel tambahan. |
| — | — | — | — | GAMEPLAY | Stage 4 lari menghindari monster menuju desa. |

### Isekai Chapter 1b — Gerbang Desa (`isekai_gate`, revisi kolor 2026-12-27)

Beat: Heri sampai di gerbang **hanya memakai kolor** (celana tidur
selutut bermotif), dicegat penjaga, dibantu wanita desa yang wajahnya
mirip kakak Heri bersama anak perempuannya yang **twin-tails pita
oranye**, Heri hampir memanggilnya "Kakak", lalu diberi **pakaian
porter desa** sebelum menerima paket pertama. Humor kolor dijaga
sopan: leluconnya soal situasi/administrasi gerbang ("celana tidur",
"kurir mimpi", "rahasia gerbang"), bukan tubuh Heri; tidak ada
komentar vulgar, tidak ada tokoh yang menatap/menertawakan tubuhnya —
wanita desa justru menghentikan tontonan dan memberi selendang.

CG/BG: `assets/intro_v12/ch8_gerbang_desa.png` (ada). Bust: penjaga
`assets/intro_v12/portrait-penjaga-gerbang.png`, wanita desa
`assets/intro_v12/bust-wanita-desa.png`, anak desa
`assets/intro_v12/bust-anak-desa.png`.
**Mismatch aset terverifikasi:** CG v14 existing
`assets/cutscene_cg_v14/cg-gerbang-1..4` menampilkan Heri ber-hoodie
bumi dan anak desa tanpa twin-tails yang terbaca jelas, jadi CG itu
**tidak lagi cocok** untuk panel 1–9 di bawah (kecuali sebagai acuan
komposisi/lokasi). Kebutuhan redraw untuk Bahlul/Wowo dirinci sesudah
tabel; jangan integrasikan CG hoodie dengan dialog kolor.

| Panel | Kunci | Pembicara | Kar. ID/EN | Format | Catatan bubble/CG |
|---|---|---|---|---|---|
| 1 | `intro.isekai1.gate1` | Penjaga Gerbang (kanan) | 69/71 | **CG-FULL** + bubble lebar | Wide gerbang: tombak menyamping menghadang (bukan ditodongkan), penjaga menoleh sopan ke samping. Heri kolor selutut + tangan terangkat; framing pinggang ke atas / kolor tertutup sebagian keranjang/daun besar di latar depan — kolor terbaca dari dialog + motif celana, bukan fokus kamera. |
| 2 | `intro.isekai1.gate2` | Heri (kiri) | 74/68 | CG+BUBBLE lebar | Ngos-ngosan, satu tangan menahan kolor agar tetap sopan (gag visual kecil, tanpa close-up). Ia sendiri bingung — bukan pamer, bukan malu berlebihan. |
| 3 | `intro.isekai1.gate3` | Anak Desa (kanan) | 77/80 | CG+BUBBLE lebar | Anak **twin-tails pita oranye** mengintip dari balik ibunya; gema Ch3 panel 1 (keponakan menanyakan paket). "Celana tidur/kurir mimpi" = jokes anak yang polos, bukan ejekan. |
| 4 | `intro.isekai1.gate4` | Wanita Desa (kanan) | 73/75 | **CG-FULL** + bubble lebar | Wanita masuk frame membawa keranjang + selendang, menyodorkannya ke Heri. Kemiripan wajah/rambut kepang samping dengan kakak Ch3 harus terbaca; pakaian isekai. Dialog tidak menyatakan mereka orang yang sama. |
| 5 | `intro.isekai1.gate5` | Heri (kiri) | 70/70 | CG+BUBBLE | Beat emosi terucap: "Ka—" terpotong, lalu ia mengoreksi jadi "Bu". Crop dekat wajah Heri (selendang di bahu), wanita blur di latar. Ini bubble ucapan, bukan THOUGHT — hampir-panggilnya harus terdengar. |
| 6 | `intro.isekai1.gate6` | Heri (kiri) | 67/65 | CG+BUBBLE (THOUGHT) | Bubble awan; punchline menahan tangis versi selendang. Beri jeda tap wajar, jangan ditimpa panel 7 cepat-cepat. |
| 7 | `intro.isekai1.gate7` | Wanita Desa (kanan) | 64/66 | CG+BUBBLE | Wanita menunjuk pos penjaga / menyerahkan lipatan baju porter cadangan. Ganti baju terjadi **di luar layar** (fade singkat / Heri masuk pos), tidak pernah ditampilkan. |
| 8 | `intro.isekai1.gate8` | Penjaga Gerbang (kanan) | 66/61 | **CG-FULL** + bubble | Reveal Heri sudah berpakaian porter desa (outfit porter isekai canon, bukan hoodie bumi), penjaga melunak. "Rahasia gerbang" menutup jokes kolor dengan hangat. CG ini juga penanda visual transisi kostum untuk gameplay sesudahnya. |
| 9 | `intro.isekai1.gate9` | Wanita Desa (kanan) | 65/64 | CG+BUBBLE | Serah bungkusan kecil; upah makan malam = diterima sebagai tamu/pekerja, bukan pahlawan. Heri tetap pakaian porter panel 8. |
| 10 | `intro.first_package_done` | — | 64/61 | CAPTION/toast | Penutup segmen sesudah gate9: caption bawah layar, bukan bubble tokoh. Jembatan ke gameplay antar paket. |

Nama proper wanita/anak/penjaga masih PROPOSED (belum dikunci) —
label peran di chip nama bubble, jangan pakai nama usulan.

Kebutuhan CG revisi (prioritas untuk Bahlul/Wowo, belum ada di disk):

1. `cg-gerbang-2` redraw: Heri kolor sopan dihadang penjaga (panel 1–2).
2. `cg-gerbang-3` redraw: wanita mirip kakak + anak twin-tails pita
   oranye + selendang disodorkan (panel 3–6).
3. CG baru reveal pakaian porter desa (panel 7–8) — beat kostum yang
   belum punya aset sama sekali.
4. `cg-gerbang-4` redraw: paket pertama dengan Heri pakaian porter,
   bukan hoodie (panel 9).
5. Kontinuitas kostum **selesai diputuskan & terimplementasi**
   (v0.13.3–v0.13.4): Heri kaos putih + kolor sejak kamar Ch7
   (`cg-ch7-1/2`), bangun isekai (`cg-isekai-kolor-*`), lari ke desa,
   dan gerbang kolor (`cg-gerbang-kolor-*`) sampai reveal porter.
   `cg-ch7-4` + `cg-gerbang-1..4` (hoodie lama) superseded, tidak
   direferensikan code, dikecualikan dari export.

---

## 5. Rekap format & kebutuhan aset

Total panel terpetakan: **46 baris teks** (termasuk 2 opsi pilihan)
+ 1 caption penutup `first_package_done` + 3 penanda gameplay
(stage1/2/4; stage3+shot di antara Ch7 dan isekai).

- **CG-FULL: 14 panel** — Ch1.1, Ch2.1, Ch3.1, Ch4.1, Ch5.2, Ch6.1,
  Ch7.1, Ch7.2, Ch7.3 (hitam), Isekai.1, Isekai.2 (papan status),
  Gate.1, Gate.4, Gate.8 (reveal pakaian porter). (Sisanya CG+BUBBLE memakai
  CG yang sama.)
- **CG+BUBBLE/THOUGHT: mayoritas panel percakapan**, bubble standar
  untuk ≤70 karakter, lebar untuk yang ditandai.
- **CAPTION: 4** (TV, hening, layar hitam, penutup paket pertama).
- **UI-CARD: pilihan Ch4 (2 opsi), papan status, semua ringkasan skip.**

Aset BG/CG dasar semua chapter **sudah ada** (intro_v12 +
cutscene_v13, terverifikasi di disk). Yang belum ada dan bernilai
paling tinggi bila dibuat sebagai CG tokoh-di-dalam-scene, urutan
prioritas usulan Masanis untuk Bahlul/Wowo:

1. Ch4.1 kulkas tengah malam (beat ikonik, cahaya kulkas).
2. Ch6.1/Ch7.1 titik merah di dada (satu komposisi, dua varian
   sore kosong vs senja sepi) — setup-payoff visual terpenting intro.
3. Ch5.2 pedagang menatap rumah (informasi ancaman).
4. Gate.1–2 Heri kolor sopan dihadang + Gate.4 wanita mirip kakak
   dan anak twin-tails masuk frame (redraw CG v14 hoodie).
5. Gate.8 reveal pakaian porter desa (aset baru) + Gate.9 paket
   pertama berkostum porter.
6. Ch3.1 sambutan keluarga (digemakan Gate.3).
7. Ch1.1 Heri+pelanggan di depan rumah.

Tanpa CG baru pun mapping ini jalan dengan fallback BG + bust;
bubble/caption/card tidak berubah. Jangan menunda integrasi bubble
menunggu CG baru.

## 6. Catatan integrasi untuk Ganjar (tanpa mengubah naskah)

1. Tambahkan field per panel di data intro, mis.
   `format` (`cg_full`/`bubble`/`thought`/`caption`/`card`),
   `bubble_side` (`left`/`right`/`none`), `bubble_wide` (bool),
   `split_at` (khusus `ch2.line1`). Teks tetap dari locale; jangan
   hardcode ulang teks Indonesia di kode (locale sudah lengkap
   id=en dan terverifikasi).
2. Satu CG per chapter dimuat sekali; panel CG+BUBBLE hanya mengganti
   bubble + crop/zoom ringan. Transisi CG-FULL → bubble di chapter
   sama tanpa fade hitam (kecuali Ch7 yang memang gelap bertahap:
   `dark1/dark2/dark3` existing di kode selaras dengan mapping ini).
3. Tap lanjut: panel biasa bebas; Ch7 panel hening beri jeda minimum;
   tombol skip chapter selalu tersedia dan menampilkan UI-CARD
   ringkasan §3 (perilaku `intro_showing_summary` existing).
4. Verifikasi wajib sebelum klaim selesai: screenshot tiap format
   (CG-FULL, bubble standar, bubble lebar EN terpanjang gerbang
   `gate3` 80 karakter, THOUGHT `gate6`, CAPTION TV split, UI-CARD
   pilihan + ringkasan skip EN 102 karakter) di resolusi HP portrait, teks tidak tembus
   bubble, ekor bubble menunjuk pembicara yang benar, bust tokoh
   lain tidak tampil saat bukan gilirannya.
5. Guardrail yang tidak boleh dilanggar format apa pun: tanpa sosok
   pemindah, tanpa penembak/gore, target sebenarnya tidak diungkap,
   frasa klise terlarang pengguna tidak dipakai, nama proper isekai
   tetap label peran sampai dikunci pengguna.
