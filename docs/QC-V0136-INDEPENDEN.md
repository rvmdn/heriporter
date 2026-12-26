# QC Independen v0.13.6 — Fufufafa (QC visual)

Tanggal: 2026-12-27. Metode: inspeksi visual mandiri atas render yang ada —
`previews/v0136/` (2 render v0.13.6: hasil isekai bintang 3, intro Ch7 kamar),
`previews/preview-cg-ch1..ch7.png`, `preview-cg-gerbang-kolor.png`,
`preview-cg-isekai-kolor.png`, `preview-cg-outfit-kaos-kolor.png`,
`preview-result-adeegan.png`, sheet `previews/responsive-v0133/`
(menu/isekai/draft/tree/map/settings/how-cards/result-stars/intro-gate,
4 rasio 720×1280/1560/1600/1680) + `map-720x1280.png` individual,
`previews/result-isekai-layer/sheet-gabungan-135.png`,
`previews/store-v0135/` (menu/isekai/boss10). Konteks dokumen:
`docs/QC-V0133-FINAL.md`, `docs/TEKS-HASIL-ISEKAI-LASER-CH7-V14.md`,
`docs/PLAY-STORE-CHECKLIST.md`, `store-assets/QC-V0135.md`.
Skor lama tidak disalin; penilaian dari yang terlihat di render di atas.
Tidak ada kode/aset diubah. Gerak/rasa main (juice, swipe, FPS) tidak bisa
dinilai dari still — kategori gameplay dibatasi bukti statis + dokumen.

Gate: rata-rata ≥85, tidak ada kategori <75.

## Skor

| Kategori | Skor | Bukti & catatan |
|---|---|---|
| UI / responsif | 86 | 4 rasio: tidak ada UI terpotong tepi layar; anchor atas/bawah bekerja, rasio tinggi menambah ruang background. Teks hasil isekai bintang 3 v0.13.6 (quote panjang peti kayu/bungkus kain) muat penuh di panel, tidak tembus border — perbaikan font adaptif terbukti di render. Sisa: bukti responsif masih render v0.13.3 (v0.13.6 hanya 2 render 720×1280), jadi regresi rasio lain di v0.13.6 belum terverifikasi visual. Sheet map lama masih menunjukkan "dtk." terpotong di tepi panel, tetapi render individual `map-720x1280.png` yang lebih baru sudah rapi satu baris — sheet usang, bukan cacat aktif, tapi membingungkan sebagai bukti. Draft/tree di rasio tinggi menyisakan ruang kosong besar di bawah; teks kartu draft & node tree kecil-padat. |
| Art / cutscene CG | 89 | Kontinuitas kostum kuat: hoodie merah dunia nyata (Ch1–3, Ch5–6) → kaos+kolor Ch4/Ch7 → kolor bangun hutan → papan Lv.0 → asap desa → lari → gerbang → selendang → reveal porter → paket pertama. Laser Ch6 di dada (mainan anak) vs Ch7 titik merah di jidat lewat jendela kamar: staging sesuai teks baru, tanpa penembak/gore. Mulut-suara: cutscene teks/bubble, bukan lip-sync — tidak ada klaim suara yang dilanggar; ekspresi mulut sesuai emosi panel. Sisa: desain anak twin-tails gaun teal yang sama dipakai keponakan (Ch3), anak tetangga (Ch6), dan anak desa gerbang — risiko baca sebagai orang yang sama lintas dunia; kakak Ch3 mirip wanita desa gerbang. Batang tombak penjaga melintang setinggi wajah Heri (gerbang panel 1). Di 720×1280 bubble dialog menutupi hampir seluruh kepala anak desa (hanya mata di atas bubble); crop cover rasio tinggi memotong sisi CG (wajah Heri utuh, karakter tepi terpotong). |
| Gameplay / feedback (statis+docs) | 84 | Telegraph "!" merah jelas, "+9 EXP Nyaris" terbaca, ring target + trayektori titik bos golem jelas, skala golem vs Heri meyakinkan, bintang 1/3/5 + paket rusak/agak/mulus (kardus nyata & kain hijau isekai) terbedakan. Sisa: feedback gerak/juice tidak terverifikasi dari still (perlu main/HP fisik); panah hint swipe besar semi-transparan masih tampil di staging gameplay dan menutupi lajur tepi; label "Teleport" di bos10 tertimpa ikon koin kecil; kolom hasil kanan padat dan "Sempurna x2 • Nyaris x3" patah baris janggal, ruang kosong di bawah ilustrasi hasil. Ilustrasi hasil isekai chibi sedangkan adegan hasil dunia nyata proporsi normal — beda gaya antar dunia terasa, walau konsisten dengan sprite gameplay. |
| Tutorial | 87 | Cara Main 5 kartu: urutan antar paket → EXP menghindar → skill kabur → draft 1 dari 3 → rating & bos; teks di dalam kartu, ikon konsisten, dot navigasi benar. Sisa: glyph panah nav nyaris tak terlihat di atas ornamen (affordance ditolong teks "Geser untuk kartu berikutnya"); kartu draft memakai ikon bintang generik, bukan ikon skill asli; kartu rating menampilkan paket kardus modern untuk konteks bos/isekai; angka EXP kartu (+4/+7/+12) tidak saya verifikasi terhadap code dalam QC visual ini. |
| HUD | 83 | Bar atas informatif: stage/tujuan/jarak/waktu, Kondisi %, Stamina, Lv., koin, pause — semua di dalam panel. Sisa terberat: judul HUD bos terpotong nyata "Stage 10 — Bos Besar: Golem Penj…" (juga diakui QC store v0.13.5, masih ada di render); bar atas padat dengan teks kecil untuk dibaca sambil main satu tangan; tombol skill menempel tepi kanan di atas lajur (Dash pindah kiri khusus bos — inkonsistensi posisi yang harus dipelajari ulang); label skill kecil; garis lajur samar di atas tanah cokelat. |
| Store-readiness | 79 | Ada: ikon 512, feature graphic 1024×500, 8 screenshot 720×1280 lolos dimensi, set v0.13.5 tanpa spoiler ending. Belum siap: screenshot masih render desktop v0.13.5 (footer menu "v0.13.5", bukan v0.13.6) dan belum validasi HP fisik; feature graphic masih berlatar gunung ending (spoiler, diakui checklist); AAB debug-signed bukan file upload; blocker proses tetap: uji HP fisik, production upload key, privacy policy URL publik, pendaftaran aplikasi, closed test 12 tester/14 hari. Judul HUD terpotong ikut tampil di screenshot bos store. |

**Rata-rata 84,7 — TIDAK lolos gate 85 (tipis).** Tidak ada kategori <75.
Terlemah: store-readiness (79), lalu HUD (83).

## Cacat dasar yang diperiksa

- Teks tembus panel: tidak ditemukan di render v0.13.6 maupun sheet
  responsif; pengecualian historis sheet map usang (sudah rapi di render
  individual lebih baru) dan judul HUD bos yang terpotong elipsis di panel.
- Mulut-suara/staging: aman — dialog bubble/teks, laser jidat Ch7 sesuai
  CG kamar, tidak ada penembak terlihat/gore.
- Proporsi/skala: chibi gameplay konsisten (goblin < Heri < bandit,
  golem jauh lebih besar); CG proporsi normal konsisten; beda gaya
  hasil isekai chibi vs hasil nyata normal dicatat di atas.
- Keterbacaan: umumnya baik; titik lemah teks kecil HUD/draft/tree,
  label skill, dan "+EXP" kuning di atas tanah terang (masih terbaca).

## Temuan sisa terberat (urutan)

1. Store belum siap upload: screenshot v0.13.5 desktop + footer versi lama,
   feature graphic spoiler gunung, AAB debug-signed, uji HP fisik belum,
   closed test/privacy URL/upload key belum (blocker proses, bukan visual).
2. Judul HUD bos terpotong "Golem Penj…" — tampil juga di aset store.
3. Bukti visual v0.13.6 tipis: hanya 2 render 720×1280; responsif 4 rasio
   dan store masih bukti v0.13.3/v0.13.5.
4. Reuse desain anak/kakak lintas dunia berisiko membingungkan identitas.
5. Bubble dialog menutupi kepala anak desa di 720×1280; label Teleport
   tertimpa ikon; panah nav Cara Main tak terlihat.

Status: **Partially Implemented** terhadap gate — visual inti kuat (CG 89,
tutorial 87, UI 86), gate gagal tipis karena store-readiness + HUD.
Perbaikan terkecil untuk lolos: regenerasi screenshot store dari v0.13.6
(+ feature graphic tanpa gunung) dan perbaiki truncasi judul HUD bos;
itu saja menaikkan dua kategori terlemah tanpa menyentuh gameplay.
