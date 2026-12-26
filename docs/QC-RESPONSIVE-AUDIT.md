# QC Audit Visual Responsif v0.13.2 — Fufufafa

Tanggal: 2026-12-27. Auditor: Fufufafa (vision-agent-03). Status: audit saja,
tidak ada kode yang diubah.

## Metode

- Render nyata Godot 4.8 (Xvfb) memakai mekanisme screenshot bawaan proyek:
  `--resolution <rasio> -- --shot=<layar> --out=<file>`
  (`scripts/main.gd:_setup_screenshot`), staging data yang sama dengan
  preview QC sebelumnya.
- 9 layar × 4 rasio = 36 render: menu, settings (Pengaturan), map (Peta),
  isekai (HUD gameplay Stage 11), intro_isekai_gate (dialog intro Panel 3/6),
  tree (skill tree), draft (pilih skill), result (hasil Stage 10),
  how (Cara Main).
- Rasio: 720×1280 (16:9, area desain), 720×1560 (19,5:9), 720×1600 (20:9),
  720×1680 (21:9).
- Bukti: `previews/responsive-audit-v0132/` — 36 PNG render penuh,
  9 contact sheet `sheet-<layar>.png` (4 rasio berdampingan), dan crop
  bukti `crop-*.png` untuk cacat yang butuh zoom.
- Severity: **Kritis** = teks/info tidak terbaca atau tertutup;
  **Tinggi** = cacat jelas terlihat pemain; **Sedang** = mengganggu
  kerapian/konsistensi; **Rendah** = kosmetik minor.

## Arsitektur responsif saat ini (akar pola temuan)

`project.godot`: viewport desain 720×1280, `stretch/aspect="expand"`.
Di HP lebih tinggi dari 16:9, viewport logis membesar (mis. 720×1600 di
20:9) dan area desain 720×1280 **dipusatkan vertikal**
(`compute_view_offset`, offset 140/160/200 px untuk 1560/1600/1680).
Konsekuensi terverifikasi di semua render:

1. **Tidak ada elemen UI yang terpotong tepi layar** di rasio mana pun —
   lebar logis tidak pernah di bawah 720. Keluhan "terpotong kanan" bukan
   clipping layar, melainkan cacat ruang-desain (lihat Peta & Pengaturan).
2. **Strip mati atas+bawah** sebesar offset di tiap sisi (total 280/320/400
   px, yaitu 18%/20%/24% tinggi layar) hanya diisi background. Konten
   tidak memanfaatkan tinggi ekstra: HUD tidak menempel tepi atas, dialog
   intro dan tombol bawah melayang di atas tepi bawah.
3. **Background menu/peta/panel ditarik (stretch) vertikal**
   (`_draw_menu_bg` → `draw_texture_rect` ke `_full_rect()`):
   distorsi +22% (1560), +25% (1600), +31% (1680). Pohon/lentera memanjang.
   Pengecualian: background intro memakai cover-crop (`_draw_cover`),
   tanpa distorsi tetapi sisi kiri-kanan ter-crop makin banyak.
4. Cacat ruang-desain (overlap teks, ornamen, teks keluar bingkai) muncul
   **identik di keempat rasio** — memperbaikinya sekali di koordinat
   desain menyelesaikan semua rasio.

## Verifikasi keluhan screenshot HP Guren

| Keluhan | Hasil audit |
|---|---|
| Pengaturan: ornamen tombol kanan terpotong panel | **Terkonfirmasi sebagian.** Diamond emas sudut kanan tombol nilai hanya berjarak ±10 px (desain) dari border panel dan diamond antarbaris saling tumpang tindih membentuk gugus ganda (`crop-settings-right.png`). Pada render 720 lebar tidak sampai terpotong border, tetapi margin setipis itu terbaca sebagai "terpotong/menempel" di HP, apalagi dengan lengkung tepi layar. Identik di 4 rasio. |
| Peta: teks "Kunci" terpotong kanan | **Terkonfirmasi.** Pada tile terkunci, bingkai dalam (inner rounded rect) lebih sempit dari tile dan teks "Kunci" menembus bingkai dalam di sisi kanan; angka stage juga tidak segaris pusat dengan teksnya (`crop-map-kunci.png`). Bukan terpotong tepi layar — tile terkanan masih di dalam layar. Identik di 4 rasio. |
| Peta: ornamen tumpang tindih | **Terkonfirmasi.** Diamond sudut antar-tile bersebelahan saling menimpa (gugus 4 diamond di tiap pertemuan tile), pola sama di menu, skill tree, dan Pengaturan. |
| Peta: layout berat kiri | **Terkonfirmasi.** Baris Tutorial (3 tile), Stage 19, dan Stage 20 hanya mengisi kolom kiri; ±55% lebar kanan baris-baris itu kosong, sementara grid utama rapat penuh. Di rasio tinggi kekosongan kanan + strip mati atas/bawah membuat kesan makin berat kiri-atas. |

## Daftar cacat per layar

### Menu (`sheet-menu.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| M1 | Background stretch vertikal +22–31%, pohon/lentera memanjang | 1560/1600/1680 | Sedang |
| M2 | Strip mati atas+bawah 140–200 px/sisi; judul jauh dari tepi atas, footer melayang | 1560/1600/1680 | Sedang |
| M3 | Diamond ornamen antar-tombol grid saling tumpang tindih (gugus ganda di sela tombol) | semua | Rendah |
| M4 | Badge merah "1" menimpa sudut tombol Pilih Skill (tampak disengaja, tapi menutup ornamen sudut) | semua | Rendah |

### Pengaturan (`sheet-settings.png`, `crop-settings-right.png`, `crop-settings-bottom.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| S1 | Diamond kanan tombol nilai ±10 px dari border panel — terbaca terpotong/menempel panel (keluhan Guren) | semua | Tinggi |
| S2 | Diamond antarbaris tombol saling tumpang tindih vertikal | semua | Sedang |
| S3 | Panel jauh lebih tinggi dari isi: ±180 px kosong di dalam panel di bawah tombol Kembali | semua | Sedang |
| S4 | Strip mati bg atas+bawah; panel melayang di tengah | 1560/1600/1680 | Sedang |

### Peta (`sheet-map.png`, `crop-map-kunci.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| P1 | Teks "Kunci" menembus bingkai dalam tile di kanan; pusat teks ≠ pusat angka stage (keluhan Guren) | semua | Tinggi |
| P2 | Layout berat kiri: baris Tutorial/19/20 kosong di kanan | semua | Sedang |
| P3 | Diamond antar-tile tumpang tindih (gugus 4) di seluruh grid | semua | Sedang |
| P4 | Badge "1" menimpa ornamen tombol Pilih Skill; panel info bawah teks kecil rapat ke ornamen | semua | Rendah |
| P5 | Strip mati atas+bawah + bg stretch; tombol Kembali melayang ±200 px dari tepi bawah di 1680 | 1560/1600/1680 | Sedang |

### HUD gameplay — isekai Stage 11 (`sheet-isekai.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| H1 | HUD atas tidak menempel tepi layar: 140–200 px pemandangan di atas panel HUD | 1560/1600/1680 | Sedang |
| H2 | Area bawah pemain memanjang kosong (track tile berlanjut, tapi posisi pemain/tombol skill tetap di koordinat desain) — tinggi ekstra tidak jadi jarak pandang gameplay | 1560/1600/1680 | Sedang |
| H3 | Tombol skill kanan (Dash/Perisai/Pengalih) menimpa tepi track/lentera sisi; label kecil di bawah ikon rapat | semua | Rendah |
| — | Tidak ada teks HUD terpotong; panel atas, pause, koin, bar Kondisi/Stamina/EXP utuh | semua | — |

### Dialog intro (`sheet-intro_isekai_gate.png`, `crop-intro-frame.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| I1 | Kotak dialog melayang: 140–200 px background di bawah dialog, bar judul melayang di bawah tepi atas | 1560/1600/1680 | Sedang |
| I2 | Background cover-crop: makin tinggi rasio, makin banyak sisi kiri-kanan ilustrasi ter-crop (gerbang makin sempit terpotong) | 1560/1600/1680 | Rendah |
| I3 | Garis bingkai emas ganda di tepi bawah layar terpisah jauh dari kotak dialog — terbaca sebagai garis liar | 1560/1600/1680 | Rendah |
| — | Teks dialog, portrait, nama, tombol Lewati/Lanjut tidak terpotong | semua | — |

### Skill tree (`sheet-tree.png`, `crop-tree-right.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| T1 | Medali ikon + badge centang menimpa tepi atas kartu (konsisten, tampak disengaja) | semua | Rendah |
| T2 | Teks kartu terpanjang "TERBUKA — bisa di-draft" muat, tapi margin kanan-kiri sangat tipis | semua | Rendah |
| T3 | Strip mati atas+bawah + bg stretch | 1560/1600/1680 | Sedang |
| — | Kolom kanan tidak terpotong; panel detail bawah utuh | semua | — |

### Draft pilih skill (`sheet-draft.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| D1 | ±25% bawah layar (1680) kosong gelap di bawah panel kutipan Heri; konten menumpuk di tengah-atas | 1560/1600/1680 | Sedang |
| D2 | HUD stage di belakang overlay masih terlihat di strip atas (redup) — di rasio tinggi strip ini makin lebar dan terbaca sebagai sisa layar lain | 1560/1600/1680 | Rendah |
| D3 | Pita "TERPILIH" menimpa tepi atas kartu tengah (tampak disengaja) | semua | Rendah |
| — | Teks ketiga kartu muat tanpa terpotong; ini satu-satunya layar yang area desainnya identik piksel di semua rasio | semua | — |

### Hasil (`sheet-result.png`, `crop-result-overlap.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| R1 | **Teks kutipan menimpa teks statistik**: baris "rumahnya. Hebat."" bertabrakan dengan "Koin +182 • Kondisi 86%" — dua-duanya tidak terbaca bersih. Terjadi saat kutipan membungkus 4 baris; posisi statistik tampaknya tetap | semua | **Kritis** |
| R2 | Strip mati atas+bawah + bg stretch; tombol Ulangi/Menu melayang | 1560/1600/1680 | Sedang |
| R3 | Badge "1" menimpa ornamen tombol Pilih Skill | semua | Rendah |

### Cara Main (`sheet-how.png`)
| # | Cacat | Rasio | Severity |
|---|---|---|---|
| C1 | Tombol Kembali straddle tepi bawah panel (separuh di luar panel, ornamen menimpa border panel) — tidak konsisten dengan Pengaturan yang tombolnya di dalam panel | semua | Rendah |
| C2 | Strip mati atas+bawah + bg stretch | 1560/1600/1680 | Sedang |
| — | Seluruh teks muat di panel, tidak ada yang terpotong | semua | — |

## Ringkasan prioritas perbaikan (rekomendasi, belum dikerjakan)

1. **R1 (Kritis)** — layout hasil: beri ruang dinamis untuk kutipan
   (statistik mulai di bawah kutipan, bukan y tetap), atau batasi kutipan
   3 baris. Ini cacat terburuk audit dan muncul di semua rasio/HP.
2. **P1 + S1 (Tinggi, keluhan Guren)** — samakan lebar bingkai dalam tile
   terkunci dengan tile-nya dan pusatkan "Kunci"+angka; geser kolom tombol
   nilai Pengaturan ke kiri / kecilkan ornamen agar margin ke border panel
   ≥24 px desain.
3. **Pola ornamen (S2/P3/M3)** — diamond sudut digambar di luar rect tombol
   sehingga tombol rapat selalu saling menimpa. Kecilkan diamond atau
   gambar di dalam rect; satu perbaikan di helper tombol menyembuhkan
   menu, peta, pengaturan sekaligus.
4. **Strip mati rasio tinggi (M2/S4/P5/H1/H2/I1/D1/R2/C2/T3)** — keputusan
   desain: (a) terima pemusatan apa adanya, (b) anchor HUD/dialog/tombol
   bawah ke tepi viewport nyata (`view_offset` sudah tersedia), atau
   (c) skala area desain mengikuti tinggi. Opsi (b) paling kecil
   perubahannya dan menghilangkan kesan melayang tanpa mengubah layout
   16:9.
5. **Background stretch (M1 dkk)** — ganti `_draw_menu_bg` ke cover-crop
   seperti intro (`_draw_cover` sudah ada) agar tidak distorsi di 20:9/21:9.
6. **P2** — pusatkan baris tile yang tidak penuh (Tutorial, 19, 20) atau
   isi ruang kanan dengan dekorasi rute agar tidak berat kiri.

## Keterbatasan audit

- Render Xvfb tanpa notch/cutout/gesture bar: safe-area Android nyata
  (`safe_margins()`) tidak teruji di sini; di HP Guren margin efektif bisa
  lebih tipis dari render ini — relevan untuk S1.
- Staging mengikuti shot bawaan (mis. peta unlocked 12, hasil Stage 10
  dengan kutipan Penjaga Peta). Varian staging lain (kutipan lebih
  panjang, bahasa Inggris, tema Natal) tidak diaudit; R1 berpotensi lebih
  parah pada kutipan yang lebih panjang.
- Rasio lebih lebar dari 16:9 (tablet/foldable) di luar cakupan tugas.
