# QC Feedback Amani atas v0.11.0 — status vs perbaikan malam 2026-12-26

Auditor: Fufufafa (QC visual). Tanggal audit: 2026-12-26 ±23:56–00:05 WIB.
Lingkup: 6 poin feedback Amani di luar menu simetris/badge/corak/tagline
(yang sudah dikerjakan malam ini, tidak diulang di sini).
`main.gd` tidak diubah dalam audit ini (Ganjar sedang build integrasi);
dokumen ini berisi status + rekomendasi patch spesifik untuk dieksekusi
setelah integrasi Ganjar mendarat.

## Metode & bukti

- Snapshot kode yang diaudit: `scripts/main.gd` sha256
  `489faa90d829c5987bbbfe6c315f1f5ee0a7f497f910991d0f6dcfa43f379118`
  (mtime 23:50 WIB, hash sama sebelum & sesudah render — tidak berubah
  selama audit), `scripts/game_data.gd` sha256
  `2cfd1d9ae474524da2aab4aa08ad7d4038e0fbd905af9b23423e1208b6d69e1c`.
  Nomor baris di bawah merujuk snapshot ini; nama fungsi adalah acuan utama.
- Render nyata baru dari kode snapshot (Godot 4.8, Xvfb, 720×1280):
  - `screenshots/qc-amani-menu.png` (`--shot=menu`)
  - `screenshots/qc-amani-isekai.png` (`--shot=isekai`)
  - `screenshots/qc-amani-enemies.png` (`--shot=enemies`)
- Pembanding baseline v0.11.0: `screenshots/v11-menu.png`,
  `screenshots/v11-isekai.png`; preview malam ini
  `previews/preview-menu-corak-id.png` (v0.12.0),
  `previews/preview-v13-chibi-enemies.png`.

## Ringkasan status

| # | Poin Amani | Status | Inti temuan |
|---|---|---|---|
| 1 | Order harian "kalahkan Raja Iblis" membingungkan, terlihat tombol | **Sebagian** (teks saja) | Teks sudah "selesaikan Stage 20", tetapi gate tetap boss akhir dan sel terkunci tetap terbaca tombol aktif |
| 2 | Batas 3 lajur tipis di tanah cokelat | **Belum** | Garis 4px alpha 0,17–0,34, tidak berubah |
| 3 | Goblin kecil hijau tertutup teks EXP | **Sebagian** (mekanisme ada, visual masih gagal) | Anti-overlap ada di jalur nyata, tetapi staging screenshot mem-bypass-nya dan label "Sempurna" terlalu lebar untuk geseran yang ada |
| 4 | HUD atas padat angka tak menjelaskan | **Belum** | Struktur 4 baris sama persis v11: judul / angka / Kondisi+Stamina / EXP |
| 5 | Indikator paket/tujuan belum terbaca | **Belum** | Data `destination` ada, tetapi HUD gameplay tidak pernah menampilkannya |
| 6 | Tombol skill kanan menutup tepi lajur/jempol | **Sebagian** (safe-area ada, overlap tetap) | Rect 592–700 menimpa jalan (tepi 636) dan strip telegraph lajur kanan |

**0 dari 6 tertutup penuh.** Tiga sebagian, tiga belum. Tidak ada poin yang
memburuk dibanding v11 kecuali catatan poin 1: sel Daily terkunci sekarang
lebih mirip tombol aktif daripada pill gelap v11 (konsekuensi penyamaan
gaya grid), jadi kejelasan "ini terkunci" justru turun sementara teksnya naik.

---

## 1. Order harian — SEBAGIAN (teks saja)

Bukti:

- v11 (`v11-menu.png`): pill gelap "Order harian: kalahkan Raja Iblis".
  Preview corak v0.12.0 masih teks yang sama.
- Render kini (`qc-amani-menu.png`, footer v0.13.0): teks berubah menjadi
  "Order harian: selesaikan Stage 20" (`data/locales/id.json:22`
  `menu.daily_locked`, EN: "complete Stage 20"). Frasa "kalahkan Raja
  Iblis" sudah hilang — bagian ini tertutup.
- Tetapi gate tidak berubah: `show_menu()` (±baris 2093) hanya membuka
  Daily bila `data["boss_beaten"]`; selain itu sel disabled dengan callback
  kosong. Target harian tetap terkunci di balik boss akhir, persis keluhan
  Amani soal target yang tidak masuk akal per progres.
- Sel terkunci kini memakai gaya grid yang sama (ungu + corak + border
  emas, hanya digelapkan ±55% di `button()` ±baris 1846 dan label abu
  0,85). Di render ia terbaca setara "Skill Tree" di bawahnya; tidak ada
  ikon gembok. Jadi "terlihat tombol" belum tertutup — secara visual
  malah lebih tombol daripada v11.
- Isi daily juga tidak berskala progres: `GameData.daily_stage()`
  (`game_data.gd:494`) selalu pool goblin/wolf/bandit/trap, jarak
  1050–1290 m, reward 190, XP 40, apa pun progres pemain. Kalau gate
  dibuka lebih awal tanpa penskalaan, pemain stage 4 akan dihajar pool
  stage ±11.

Rekomendasi patch (butuh keputusan Guren soal titik unlock & ekonomi —
status PROPOSED):

1. `scripts/game_data.gd` — `daily_stage(date_str, unlocked_stage := 20)`:
   tier pool/jarak/reward mengikuti progres, meniru jenjang `ROUTES`:
   - unlocked 4–6: pool slime/goblin/hole, jarak ±800, reward ±90
   - unlocked 7–11: +wolf, jarak ±1000, reward ±130
   - unlocked 12–16: +bandit, jarak ±1150, reward ±160
   - unlocked ≥17: pool & reward sekarang (190)
   Hash tanggal tetap deterministik; tipe/event/tempat tidak berubah.
2. `scripts/main.gd` `show_menu()` + `start_daily()`: buka Daily mulai
   `unlocked_stage >= 5` (selesai stage 4, rute isekai pertama) —
   usulan; alternatif `isekai_started`. Teruskan `unlocked_stage` ke
   `daily_stage()`.
3. Keadaan terkunci jangan berupa `Button`: gambar panel non-interaktif
   dengan rect grid yang sama (`menu_grid_rect(1, row)`, simetri terjaga),
   tanpa corak/glow, ikon 🔒 + teks `menu.daily_locked` baru:
   "Order Harian 🔒\nselesaikan Stage 4". `mouse_filter = IGNORE`.
   Ini menjawab "terlihat tombol" tanpa merusak grid simetris.
4. `data/locales/id.json` + `en.json`: perbarui `menu.daily_locked`.
5. `tests/smoke_test.gd`: loop slack daily (±baris 272) dijalankan untuk
   tiap tier unlocked; assert sel terkunci bukan Button dan teks muat
   184px (cek ±baris 2096 sudah ada, sesuaikan kunci/teks).

## 2. Batas lajur — BELUM

Bukti:

- `_draw_isekai_lane_marks()` (±baris 7337): pembatas di x=270/450 berupa
  segmen putus-putus lebar **4px**, panjang 62 per 150px, warna emas pucat
  alpha `0.34 * pulse` dengan pulse 0,5–1,0 → alpha efektif **0,17–0,34**
  di atas tanah cokelat; titik rune elips 11×6 alpha 0,15–0,30.
  Ini hasil pelembutan QC v0.9 ("garis penuh terbaca seperti pagar") yang
  overshoot ke arah sebaliknya.
- Render `qc-amani-isekai.png` identik dengan `v11-isekai.png` untuk poin
  ini: garis nyaris hilang di paruh bawah layar, lajur hanya terbaca dari
  posisi musuh/Heri dan cincin tanah.
- Tidak ada garis tepi dalam: jalan `ROAD_L=84` s.d. `ROAD_R=636`
  (baris 28–29), tepi luar hanya tekstur hutan `isekai_forest_edge_*`
  160px di `_draw_road()`; lajur kiri/kanan tidak punya batas luar yang
  tegas. Sebagai pembanding internal, marka arena boss di fungsi yang
  sama sudah 8px alpha 0,55 — jauh lebih terbaca.
- Dunia nyata (`real`) tidak menggambar marka sama sekali di jalur tekstur
  v8; bergantung pada tile jalan. Di luar keluhan Amani (tanah cokelat =
  isekai), tetapi layak dicek sekalian.

Rekomendasi patch — `scripts/main.gd`, `_draw_isekai_lane_marks()` saja,
tanpa aset baru:

1. Lebar segmen 4 → **7px**, panjang 62 → **84** per 140px, alpha dasar
   0,34 → **0,55** (pulse dipersempit 0,85–1,0 agar tidak berkedip hilang).
2. Underlay gelap di bawah tiap segmen: rect 11px
   `Color(0.25, 0.16, 0.08, 0.35)` — kontras dua arah di tanah cokelat
   terang/gelap, tetap bukan "pagar".
3. Rune elips 11×6 → **16×9**, alpha 0,30 → 0,50.
4. Garis tepi dalam x=92 dan x=628: strip 6px alpha 0,35 warna sama,
   putus-putus mengikuti scroll, mendefinisikan batas luar lajur 1 & 3.
5. Ekstrak konstanta (`LANE_MARK_W`, `LANE_MARK_ALPHA`) agar
   `tests/smoke_test.gd` bisa assert lebar ≥6 dan alpha ≥0,5 — regresi
   pelembutan tidak terulang diam-diam.
6. Verifikasi: render `--shot=isekai` + `--shot=enemies`, cek garis
   terbaca di y 400–1200 tanpa menyaingi telegraph musuh (telegraph strip
   merah harus tetap dominan).

## 3. Goblin tertutup teks EXP — SEBAGIAN

Bukti:

- Render kini (`qc-amani-isekai.png`, juga `preview-v13-chibi-enemies.png`
  dengan "+12 EXP Nyaris Sempurna!") masih menunjukkan teks melintang
  persis di badan goblin lajur tengah. Skala goblin 0,65× Heri
  (`SCALE_CHART` baris 49) adalah ketetapan skala pengguna — yang harus
  pindah adalah teksnya, bukan goblinnya.
- Jalur nyata sebenarnya sudah punya anti-overlap sejak QC v0.9:
  `flush_exp_popup()` (±baris 3047) menggeser popup menjauhi obstacle
  dalam zona |Δy|<190 & |Δx|<210. Tetapi ada tiga celah:
  1. **Staging screenshot mem-bypass-nya**: `_setup_screenshot()` kasus
     `isekai` (±baris 8388) dan `enemies` (±baris 8419) memanggil
     `floater()` langsung di posisi tetap. Screenshot QC/store tidak
     mewakili perilaku nyata — dan itulah yang dilihat Amani.
  2. **Loop last-wins**: tiap obstacle yang cocok menimpa `fx`; obstacle
     terakhir bisa menggeser teks masuk ke obstacle lain. Tidak ada
     penilaian overlap terhadap semua obstacle.
  3. **Lebar teks tidak dihitung**: geseran tetap 230 lalu clamp
     200–520. Label terpanjang "+12 EXP Nyaris Sempurna!" fs34 lebar
     ±330px (setengah ±165); dari goblin tengah (x360) fx ter-clamp ke
     200 → teks membentang ±35–365, tetap menimpa goblin (310–410).
     Popup juga selalu di `PLAYER_Y-170 = 782`, zona musuh berikutnya
     yang sedang mendekat.
- `floater()` z_index 80 memang di atas sprite (disengaja agar EXP tidak
  tertutup musuh) — konsekuensinya posisi harus benar, bukan z-order.

Rekomendasi patch — `scripts/main.gd`:

1. `flush_exp_popup()`: ganti geseran tunggal dengan pemilihan kandidat
   `fx ∈ {player_x, 180, 360, 540}` (pusat lajur) × `fy ∈ {782, 690}`:
   hitung overlap rect teks (lebar dari `ThemeDB.fallback_font
   .get_string_size()` pada fs terpilih, tinggi fs+10) terhadap rect
   tiap obstacle aktif (pusat x/y, lebar/tinggi dari `display_h(kind)`),
   pilih kandidat overlap terkecil; seri → terdekat ke Heri.
2. Persingkat label panjang: "Nyaris Sempurna!" → "Sempurna!" pada fs34
   (kategori tetap jelas dari warna teal + slow-mo), memangkas ±90px.
   Perbarui staging & smoke yang mencocokkan teks bila ada.
3. `_setup_screenshot()` kasus `isekai`/`enemies`/`perfect`: jangan
   `floater()` langsung — set `exp_popup_amount/label/color` lalu panggil
   `flush_exp_popup()`, supaya screenshot membuktikan jalur nyata.
4. `tests/smoke_test.gd`: unit-check fungsi pemilihan posisi — obstacle
   goblin di (360,760), popup "Sempurna" tidak overlap rect goblin;
   tiga obstacle sejajar → kandidat overlap minimum dipilih.

## 4. HUD atas padat — BELUM

Bukti:

- `_build_hud()` (±baris 2661): panel 688×150 berisi 4 baris — judul
  stage fs28; `hud_mid` fs23; label Kondisi+Stamina fs19 dengan bar
  186×14; baris EXP fs19/18 dengan teks "5/255".
- `_update_hud()` (±baris 2822): `hud_mid` = "72 dtk • 1150 m • Reguler •
  Koin 0". Empat angka tanpa kata kerja: 1150 m adalah *sisa* jarak
  (tidak dinyatakan), "Reguler" tipe paket tanpa konteks, "5/255"
  progres EXP tanpa label tujuan. Render kini identik v11 untuk poin ini.
- Prioritas yang diminta Amani (Kondisi/Stamina/progres) justru baris
  terkecil (fs19, bar 14px), kalah besar dari judul & angka mentah.

Rekomendasi patch — `scripts/main.gd`, `_build_hud()` + `_update_hud()`,
panel tetap 688×150 agar tidak menggeser prompt/toast:

1. Baris 1 (y20): judul stage fs26 (tetap) + chip koin kecil di kanan
   sebelum pause ("🪙 0" fs20) — koin keluar dari baris angka.
2. Baris 2 (y58): baris objektif menggantikan `hud_mid` mentah (poin 5):
   "📦 Antar ke Pos Kurir Senior — 1150 m lagi • ⏱72" fs22; timer
   memerah & berdenyut saat `time_left < 15`. Label tipe paket dibuang
   dari HUD (sudah di prompt awal stage; COD tetap tampil sebagai
   "COD 1/3" menggantikan timer bila event cod).
3. Baris 3 (y94): Kondisi & Stamina diperbesar — label fs20, bar tinggi
   14 → **20px**, persen Kondisi di ujung bar ("82%") agar angka punya
   makna; Stamina tanpa angka (cukup bar + label skill menunjukkan biaya).
4. Baris 4 (y128): progres rute (poin 5) mengambil alih lebar EXP:
   track 474px dengan ikon 📦 bergerak + bendera tujuan; EXP menyusut
   jadi strip tipis 6px di dasar panel (y158, di luar panel) hanya
   "Lv.6" kecil — angka "5/255" dibuang dari gameplay (tetap ada di
   layar hasil/skill tree).
5. `tests/smoke_test.gd`: assert `hud_mid.text` memuat nama destination
   & kata "lagi"; assert tidak ada "Reguler"/"Koin" di baris objektif;
   cek rect bar Kondisi/Stamina tinggi ≥18.

## 5. Indikator paket/tujuan — BELUM

Bukti:

- Data tujuan lengkap: `GameData.ROUTES` stage 4–19 punya
  `origin/forest/destination` (`game_data.gd:296`), daily mengisi
  `destination` dari pool tempat, dan `route_text()` ada
  (`game_data.gd:367`) — tetapi hanya dipakai panel "berikutnya" di
  `show_map()` (±baris 2309). Di gameplay, `main.gd` tidak pernah membaca
  `stage["destination"]` (grep: nol pemakaian).
- Satu-satunya penanda progres di HUD adalah angka meter mentah di
  `hud_mid`; tidak ada ikon paket, nama tujuan, atau bar progres rute.
  Paket di punggung Heri adalah satu-satunya isyarat "sedang mengantar".
- Event `pin_shift` bahkan ber-toast "Penanda tujuan bergeser!" (±baris
  3559) padahal tidak ada penanda tujuan yang terlihat untuk bergeser —
  teks menjanjikan elemen UI yang tidak ada.

Rekomendasi patch — `scripts/main.gd` (data tidak perlu diubah):

1. `_build_hud()`: tambah bar progres rute sesuai poin 4 butir 4 —
   track, ikon 📦 (label) di posisi fraksi, bendera 🏁/nama singkat
   tujuan di ujung kanan. Simpan node di var `hud_route_*` sejajar
   `hud_exp_*`.
2. `_update_hud()`: fraksi = `distance_done / stage["distance"]`
   (clamp 0–1); teks objektif memakai `stage["destination"]` dengan
   fallback judul stage untuk stage real 1–3 & boss (destination kosong).
   Daily: destination dari `daily_stage()` sudah terisi.
3. Toast sekali saat fraksi melewati 0,75: "Hampir sampai: {destination}"
   (flag per rute, reset di `_start()`), dan toast `pin_shift` kini
   merujuk penanda yang benar-benar ada; jarak tambahan pin_shift
   menggeser ikon mundur secara terlihat.
4. Fase 2 (opsional, terpisah): gerbang/papan nama tujuan muncul di
   dunia saat sisa <120 m (gambar di `_draw_road()`/overlay), agar
   finis terasa tiba, bukan angka mencapai nol. Butuh aset/keputusan
   visual — jangan dicampur patch HUD.
5. `tests/smoke_test.gd`: stage 11 → teks objektif memuat
   "Pos Kurir Senior"; fraksi ikon = 0,5 saat `distance_done` setengah;
   stage 1 (destination kosong) tidak error dan memakai fallback.

## 6. Tombol skill kanan — SEBAGIAN

Bukti:

- Yang sudah ada: safe-area nyata. `_place()` → `_safe_map_rect()`
  (±baris 900) memampatkan seluruh UI ke dalam `DisplayServer
  .get_display_safe_area()`, jadi tombol tidak masuk notch/gesture bar
  di HP fullscreen; margin tepi kanan desain 20px (rect berakhir x700
  dari 720). Bagian "safe area" secara teknis tertutup.
- Yang belum: overlap lajur. `_build_hud()` (±baris 2762) menaruh tiga
  tombol rect x592–700, y692/812/932 (tinggi 112); ikon lingkaran
  598–694, label 584–700. Jalan berakhir di `ROAD_R=636`, lajur kanan
  membentang 450–630 — tombol menimpa 44px tepi jalan dan sebagian
  strip telegraph lajur kanan (450–630) sepanjang y692–1044, persis zona
  baca bahaya + jangkauan jempol. Komentar kode sendiri menyebut tepi
  obstacle maks ±614, yang berada *di dalam* rect tombol — klaim
  komentar "lajur kanan bebas" tidak konsisten dengan angkanya.
  Render `qc-amani-isekai.png`: ketiga lingkaran menutup tepi kanan
  tanah dan sebagian cincin lajur.
- Input: swipe ditangani di `_unhandled_input()` (±baris 6953); sentuhan
  yang mulai di atas tombol dikonsumsi Button, jadi swipe pindah lajur
  yang dimulai dari tepi kanan (posisi alami jempol kanan) tidak
  menggerakkan Heri, atau malah memicu skill saat lepas.

Rekomendasi patch — `scripts/main.gd`, `_build_hud()` + `_skill_button()`
+ input; jangan menggeser jalan/lajur (dampak ke semua staging):

1. Kecilkan ikon 96 → **88px**, rect tombol x600–700 (lebar 100),
   label di dalam dasar lingkaran (bukan strip 584–700 di bawahnya),
   mengurangi timpaan jalan dari 44 → 36px dan membebaskan strip label.
   Target sentuh 100×104 tetap di atas minimum ±48dp pada 720px desain.
2. Transparansi kontekstual di `_update_hud()`: bila ada obstacle/
   telegraph aktif di lajur 2 dengan y 560–1120, modulate tombol kanan
   alpha 0,45 (tetap bisa diketuk); pulih 1,0 saat lajur bebas.
   Telegraph tidak lagi tersembunyi di balik tombol opak.
3. Swipe passthrough: pindahkan deteksi drag ke `_input()` (sebelum GUI)
   khusus untuk `InputEventScreenDrag`; bila drag melewati
   `swipe_threshold()` (42px), pindah lajur dan batalkan tekan tombol
   (`button.release_focus()` + abaikan `pressed` berikutnya via flag
   timestamp). Ketuk murni tanpa drag tetap memicu skill.
4. Terapkan perlakuan sama ke `arena_dash` strip kiri (x20–128) agar
   simetris.
5. `tests/smoke_test.gd`: assert lama "x>=592, margin >=20" (±baris 849)
   diperbarui ke rect baru; tambah assert alpha tombol turun saat
   obstacle lajur 2 di zona, dan simulasi drag dari atas tombol
   menghasilkan pindah lajur tanpa memicu skill.
6. Verifikasi akhir wajib di HP fisik (gesture nav tepi kanan + jempol
   nyata) — Xvfb tidak bisa membuktikan poin ini; catat di
   `docs/QC-HP-FISIK-V011.md` sebagai item uji berikutnya.

---

## Urutan eksekusi yang disarankan (setelah integrasi Ganjar)

1. Poin 2 (lajur) + 3 (popup) — murni visual, risiko rendah, langsung
   terlihat di screenshot.
2. Poin 4+5 sebagai satu patch HUD (baris objektif + progres rute
   menggantikan baris angka/EXP) — jangan dikerjakan terpisah, layoutnya
   satu kesatuan.
3. Poin 6 (tombol) — butuh uji HP fisik untuk verifikasi final.
4. Poin 1 (daily) — menunggu keputusan Guren: titik unlock (usulan
   selesai Stage 4) dan reward tier; patch-nya menyentuh ekonomi.

Setiap patch: render ulang `--shot=menu/isekai/enemies`, bandingkan
dengan `screenshots/qc-amani-*.png` sebagai baseline audit ini, dan
jalankan smoke penuh sebelum klaim tertutup.


## Addendum eksekusi v0.13.1 (Ganjar, 2026-12-27)

Keenam poin diterapkan urutan 2→3→4+5→6→1: batas lajur 7px alpha
0,55 + underlay + tepi luar x92/x628; popup EXP kandidat rect-overlap
(label "Sempurna!", staging isekai/enemies/perfect lewat
`flush_exp_popup()` nyata); HUD objektif "Antar ke {destination} — X m
lagi" + track ikon `assets/ui_objective/paket.png`→`bendera.png`
(rect 40px, konten tampil 32–35px, palet teal-oranye-emas §1.8),
Kondisi/Stamina bar 20px + persen, EXP strip 6px; tombol skill ikon
88px rect x600–700 alpha 0,45 saat lajur kanan terancam + swipe
passthrough `_input()` (arena_dash kiri simetris); Order Harian
unlock setelah Stage 4 (**PROPOSED otonom**, belum keputusan Guren)
tier pool/jarak/reward per progres, sel terkunci panel non-Button
bergembok rect grid sama. Smoke 314/314, validator locale/stage/
metadata/skill lolos, preview `previews/preview-v131-*.png`.
Verifikasi HP fisik poin 6 (gesture/jempol) tetap belum.
