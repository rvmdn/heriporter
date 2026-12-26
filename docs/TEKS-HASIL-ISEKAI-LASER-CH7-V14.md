# Teks Hasil Isekai + Penyelarasan Laser Ch7 — v0.14 (Masanis)

Penulis: Masanis (research-agent-01), 2026-12-27.
Arahan Guren: quote hasil bintang 3 "Kotaknya agak penyok" tidak cocok untuk
isekai — ganti bungkusan kain/kayu; audit quote bintang 1–5 dunia nyata vs
isekai agar sesuai paket; selaraskan dialog gang/laser mainan dengan CG kamar
Ch7. Scope: **docs + locale saja**. Code, version, build tidak disentuh
(integrasi Ganjar). Dialog hub/transisi v0.14 **ditunda** atas koreksi Guren
(skeleton Muzan masih proses) — dokumen itu tidak ditulis.

Status: **Implemented & Verified (integrasi v0.13.6, Ganjar 2026-12-27)** —
locale ID/EN + 3 dokumen dialog diubah, wiring `result_quote()` per dunia
stage + sinkron hardcode INTRO_SEGMENTS ch6/ch7/isekai_open + STORY
shot/ending selesai; validator locale 799=799 VALID, smoke 347/347
(termasuk cek quote isekai ID/EN + hardcode kamar), preview render nyata
`previews/v0136/result-isekai-bintang3-720x1280.png` +
`intro-ch7-kamar-720x1280.png` ter-QC visual mandiri. Font kolom hasil
adaptif (quote isekai lebih panjang) agar tidak menembus border panel.
QC gate independen belum dijalankan untuk v0.13.6.

## 1. Audit quote hasil bintang 1–5

Pemetaan existing di code (dibaca, tidak diubah): bintang 1–2 = `quote_low`
(visual paket rusak), 3–4 = `quote_mid` (agak rusak), 5 = `quote_high`
(mulus). Visual paket sudah dibedakan per dunia
(`paket-*.png` kardus modern vs `layer-isekai/paket-isekai-*.png`
kain/kayu/tali/segel), tetapi quote sebelumnya satu set untuk dua dunia —
itu sumber "kotaknya penyok" di isekai.

Perbaikan: key existing `result.quote_low/mid/high` ditegaskan sebagai
**dunia nyata (kardus)**, dan ditambah 3 key baru
`result.quote_isekai_low/mid/high` (**isekai: peti kayu + bungkus kain +
tali + segel**). Placeholder `{speaker}` dipertahankan persis.

| Bintang | Key | ID | EN |
|---|---|---|---|
| 1–2 nyata | `result.quote_low` | {speaker}: "Sudah sampai, terima kasih. Tapi kardusnya remuk begini... lain kali tolong lebih hati-hati ya." | {speaker}: "It's here, thank you. But the cardboard box is crushed like this... please be more careful next time." |
| 3–4 nyata | `result.quote_mid` | {speaker}: "Terima kasih, sudah sampai. Kardusnya agak penyok, tapi isinya sepertinya aman." | {speaker}: "Thank you, it arrived. The cardboard box is a bit dented, but the contents seem fine." |
| 5 nyata | `result.quote_high` | {speaker}: "Terima kasih banyak. Kardusnya mulus, paketnya rapi sekali." | {speaker}: "Thank you very much. The box is spotless — the package arrived in perfect shape." |
| 1–2 isekai | `result.quote_isekai_low` | {speaker}: "Sudah sampai, terima kasih. Tapi bungkus kainnya sobek, talinya putus begini... lain kali tolong lebih hati-hati ya." | {speaker}: "It's here, thank you. But the cloth wrapping is torn and the cord snapped... please be more careful next time." |
| 3–4 isekai | `result.quote_isekai_mid` | {speaker}: "Terima kasih, sudah sampai. Peti kayunya lecet, bungkus kainnya agak kotor, tapi isinya masih utuh." | {speaker}: "Thank you, it arrived. The wooden crate is scuffed and the cloth wrapping is a bit dirty, but the contents are still intact." |
| 5 isekai | `result.quote_isekai_high` | {speaker}: "Terima kasih banyak. Peti kayu dan bungkus kainnya mulus, segelnya masih rapi." | {speaker}: "Thank you very much. The wooden crate and cloth wrapping are spotless, and the seal is still intact." |

Catatan audit:

- Nada tetap sopan di semua pita (kecewa sopan 1–2, lega 3–4, hangat 5),
  tanpa romance/flirty/alay — sesuai komentar existing di code.
- Isi paket tidak disebut spesifik (roti/obat/guci/surat beda-beda per
  stage), jadi quote aman untuk semua stage isekai 4–19 + order harian.
  Boss (stage 20) tetap pengecualian existing: outro Raja Iblis, bukan quote.
- Bintang 3 dan 4 berbagi `quote_mid` (pita agak rusak yang sama dengan
  visualnya); tidak dibuat quote terpisah per bintang agar tidak menambah
  key tanpa beda visual.

### ⚠️ Wiring wajib Ganjar (code, di luar scope Masanis)

`result_quote()` di `scripts/main.gd` saat ini selalu memakai
`result.quote_low/mid/high` untuk semua dunia. Sebelum build berikutnya,
Ganjar perlu memilih key berdasarkan dunia stage, sejajar logika visual
`package_state_for_stars(stars, isekai)` yang sudah ada:

- stage dunia nyata → `result.quote_low/mid/high`
- stage isekai (termasuk order harian) → `result.quote_isekai_low/mid/high`
- boss → tetap outro (tidak berubah)

Tanpa wiring ini, quote isekai baru tidak akan tampil dan isekai justru
menampilkan kata "kardusnya" — jadi jangan rilis locale ini tanpa wiring.

## 2. Penyelarasan gang/laser mainan (Ch6) vs kamar malam (Ch7)

Kanon visual existing: Ch6 = gang sore, anak tetangga + laser mainan
(`cg-ch6-1..4`); Ch7 = malam di kamar, Heri kaos+kolor, titik merah lewat
jendela ke jidat (`cg-ch7-1-laser-jendela-malam`,
`cg-ch7-2-laser-jidat-closeup`, `cg-ch7-3-burung-beterbangan`).
Teks lama masih menempatkan kejadian Ch7 di gang sore (warisan staging
sebelum CG kamar), sehingga dialog dan gambar bertabrakan.

Yang diubah (locale ID+EN, key sama, tanpa key baru):

| Key | Sebelum (ID) | Sesudah (ID) | Alasan |
|---|---|---|---|
| `intro.ch6.summary` | Titik laser ternyata mainan anak tetangga… | Di gang sore, titik laser ternyata mainan anak tetangga… | Tegaskan gang = Ch6 saja |
| `intro.ch6.line5` | Nak, masuk. Udah malam. | Nak, masuk. Udah mau malam. | CG Ch6 sore/senja, belum malam |
| `intro.ch7.summary` | Titik merah kembali; layar hitam… | Malam di kamar, titik merah kembali lewat jendela; layar hitam… | Sesuai CG kamar |
| `intro.ch7.line1` | ...Lagi? Nak, udah malam, mainnya besok— | ...Lagi? Dari jendela? Nak, udah malam, mainnya besok— | Heri mengira anak tetangga lagi, menoleh ke jendela kamar; callback Ch6 terjaga |
| `intro.ch7.line2` | Tidak ada anak. Tidak ada suara permainan. Hanya bunyi mekanis pelan dari kejauhan. | Tidak ada anak di luar jendela. Tidak ada suara main. Hanya bunyi mekanis pelan, dan titik merah itu diam di jidatnya. | CG close-up dari luar jendela, titik di jidat |
| `intro.ch7.line3` | Suara tembakan dari kejauhan. Burung-burung beterbangan. Lalu gelap. | Suara tembakan dari kejauhan. Burung-burung beterbangan dari atap. Lalu gelap. | CG burung di atas atap rumah |
| `intro.isekai1.line1` | Ini... di mana? Tadi saya masih di gang rumah. | Ini... di mana? Tadi saya masih di kamar. | Kontinuitas bangun isekai kaos+kolor |
| `story.shot.line1` | Order terakhir sore itu selesai. Heri berhenti di tepi gang… Merpati berjejer di kabel… | Order terakhir hari itu selesai. Malamnya Heri sudah di kamar, kaos dan kolor, siap tidur. Di luar jendela kota pelan-pelan sepi. | Kejadian yang sama dengan Ch7, bukan gang sore |
| `story.shot.line2` | Titik merah kecil muncul di paketnya... naik ke punggungnya… | Titik merah kecil muncul di dinding kamar... bergerak pelan, bergetar, lalu berhenti di jidatnya. Heri menyipit ke arah jendela. | Tanpa paket/punggung; sumber arah jendela |
| `story.shot.line4` | Burung-burung beterbangan dari kabel. Sebuah paket berguling di aspal… | Burung-burung beterbangan dari atap. Kamar jadi gelap, suara kota terdengar makin jauh... | Tanpa aspal/paket berguling |
| `story.ending.line4` | …tertembak di sore yang biasa saja… | …tertembak lewat jendela kamarnya di malam yang biasa saja… | Rekap ending konsisten |

EN diterjemahkan sejajar untuk semua key di atas (lihat `data/locales/en.json`).
Yang sengaja **tidak** diubah: dialog Ch6 line1–4 (gang sore memang benar),
judul Ch7 "Pengiriman Terakhir" (tematik, bukan lokasi), `story.shot.line3`
"DOR!"/"BANG!" dan `line5` (gelap → cahaya asing), guardrail tanpa
penembak terlihat/tanpa gore/tanpa sosok pemindah.

Dokumen yang diselaraskan mengikuti teks baru:
`docs/INTRO-7-CHAPTER-DIALOG.md` (Ch6–Ch7 + tabel ringkas),
`docs/CUTSCENE-DIALOG-CHAPTER.md` (tabel Ch6/Ch7/isekai),
`docs/CUTSCENE-CG-MAPPING.md` (panel Ch7: staging kamar/jendela + hitungan
karakter ID/EN diperbarui, BG gang senja ditandai superseded untuk Ch7).
Dokumen historis (mis. `QC-REPORT.md`) tidak ditulis ulang.

### ⚠️ Duplikasi hardcode yang harus disinkronkan Ganjar (code)

Teks ID yang sama masih ter-hardcode di `scripts/main.gd` dan tidak otomatis
mengikuti locale: panel `INTRO_SEGMENTS["ch6"/"ch7"/"isekai_open"]` dan
`STORY["shot"]`/`STORY["ending"]`. Ganjar perlu menyamakan string hardcode
itu dengan teks baru di dokumen ini (atau memindahkannya ke locale), kalau
tidak pemain bahasa Indonesia tetap melihat versi gang lama. Ini juga di
luar scope Masanis (code tidak disentuh).

## 3. Verifikasi yang sudah dilakukan

- `data/locales/id.json` dan `en.json` valid JSON; 799 key masing-masing,
  selisih key kosong (3 key isekai baru ada di kedua bahasa).
- Placeholder `{speaker}` utuh di 6 quote hasil.
- Grep: "Kotaknya agak penyok", "gang rumah", "tepi gang" sudah tidak ada
  di locale dan 3 dokumen dialog yang diselaraskan.
- Tidak ada perubahan code/version/build/aset; dialog hub/transisi v0.14
  tidak ditulis (ditunda atas koreksi Guren).
