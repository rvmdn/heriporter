# Skill Tree, EXP Menghindar & Rute — Desain v0.7.0

Status dokumen: **PROPOSED** (desain untuk implementasi v0.7.0, belum
diimplementasikan; tidak ada kode game yang diubah oleh dokumen ini).
Basis: v0.6.0 (gate QC 87,3), Godot portrait 720×1280, 3 lajur
(x 180/360/540), `PLAYER_Y = 952`.

Keputusan pengguna yang menjadi fondasi (2026-12-26):

1. Inti game: antar paket antar desa/kerajaan melewati hutan.
2. Penghalang berjenjang: slime → goblin → serigala → bandit → golem →
   penyihir → pengawal Raja Iblis → boss (stage 20).
3. Heri **hanya** punya skill kabur porter. Tidak ada serangan baru.
   Pengecualian lama (lempar paket segel ke boss) **dihapus di
   v0.10**: final boss pola bertahan + meter Dimensional Teleport,
   mid-boss golem akhir stage 19 dilewati via teleport.
4. EXP terutama dari **menghindari serangan musuh**, bukan membunuh.
5. Skill **hybrid**: skill tree sebagai tulang punggung; tiap naik level,
   pemain memilih 1 dari 3 kartu acak dari node yang sudah terbuka
   (prasyarat + level minimum terpenuhi, belum dimiliki).

Nama desa/kerajaan/rute di dokumen ini adalah **usulan game (PROPOSED)**,
bukan canon Series Bible animasi, konsisten dengan catatan yang sudah ada
di `scripts/game_data.gd`.

---

## 0. Kondisi v0.6.0 yang menjadi titik berangkat (fakta dari kode)

| Hal | v0.6.0 |
|---|---|
| Skill | Dash Lv.2 (35 stamina, kebal 0,65 dtk, kecepatan ×1,55), Perisai Lv.4 (40 stamina, cooldown 8 dtk, tahan 1 tabrakan), Lempar Lv.6 (25 stamina, cooldown 6 dtk, menghancurkan rintangan di lajur), Teleportasi Lv.8 (evolusi Dash; blink 300–460px, 40 stamina, cooldown 4 dtk, kebal 0,35 dtk) |
| Kurva XP | `xp_needed(L) = 60 + 40L`; kumulatif Lv.2=160, Lv.4=480, Lv.6=960, Lv.8=1600 |
| XP stage 4–19 | 60…170 per first-clear (total 1745), replay 30%, daily 90 (replay hari sama 0) |
| Akibatnya | Dash debut stage 7, Perisai stage 10, Lempar stage 14, Teleportasi baru setelah stage 19 (debut praktis di boss) |
| Near-miss | Sudah ada: musuh lewat di lajur sebelah + pindah lajur < 1,0 dtk sebelumnya → `near_misses += 1`, floater "+1 Nyaris!", +1 koin di hasil. Belum memberi EXP |
| Tabrakan | Sama lajur, `|y − 952| < half_h + 62`, `|player_x − LANES[lane]| < 86`. `half_h`: umum 60, goblin 66, gerobak 84, mobil 92, truk 116 |
| Spawn isekai | Interval stage 4→19: 1,7→0,94 dtk (acak ×0,85–1,2); pola berpasangan (2 lajur terisi, 1 bebas) mulai stage 11 (25%) dan 16 (35%). Durasi nominal rute ±55–65 dtk → ±33 rintangan di stage 4, ±68 + pasangan di stage 19 |
| Kecepatan entitas | `430 + speed×9` px/dtk ≈ 574 (stage 4) … 628 (stage 19); dash ×1,45; boss 350/395 |
| Stamina | Maks 100 + 15/level Sepatu Angin (maks 160), regen 9/dtk |
| Save | `user://save.json` via `SaveManager`: coins, xp, unlocked_stage, stars, upgrades (tas/sepatu/jubah 0–4), muted, isekai_started, boss_beaten, daily_done_date, total_deliveries (+ `skill_taught` yang ditulis main.gd). Level diturunkan dari xp, skill diturunkan dari level — belum ada daftar skill dimiliki |
| Tombol skill | Maks 3 slot di tepi kanan x612..716 (gerak/perisai/lempar) + tombol segel di kiri saat boss. Lajur kanan harus tetap bebas |

Tiga masalah yang diselesaikan v0.7.0: (a) teleportasi datang terlalu
akhir untuk dirasakan; (b) EXP pasif dari menyelesaikan stage, tidak
menghargai aksi inti (menghindar); (c) skill terbuka otomatis tanpa
pilihan/build.

---

## 1. Skill tree: 3 cabang, 15 node

### 1.1 Aturan umum

- **Tidak ada tombol aktif baru.** Layar portrait + lajur kanan hanya muat
  3 slot aktif yang sudah ada (gerak, perisai, lempar/pengalih). Semua
  node baru adalah pasif atau evolusi/modifikasi aktif yang sudah ada.
  Ini keputusan sadar (KISS + keterbacaan mobile), bukan keterbatasan
  imajinasi.
- Node dimiliki permanen (tidak ada respec di v0.7.0; lihat kritik §7).
- Prasyarat = node lain yang sudah dimiliki. Level minimum = level Heri
  saat draft ditawarkan. Keduanya harus terpenuhi agar node masuk pool
  draft (§3).
- Tiga node akar (satu per cabang) berlevel minimum 1, sehingga draft
  pertama (naik ke Lv.1, diperkirakan di tengah stage 4) selalu berisi
  tepat 3 akar: pemain memilih identitas build pertamanya secara sadar.
- Ikon: emoji/teks untuk kartu draft v0.7.0. Aset ikon khusus adalah
  pekerjaan art terpisah; jangan memblokir mekanik karenanya. Di mana
  aset v5 sudah ada (`icon_boot`, `icon_bag`, `icon_cloak`), itu boleh
  dipakai ulang.

### 1.2 Cabang A — Kabur Cepat (biru/ungu, ikon cabang 💨)

Fokus: kecepatan, dash, dan evolusi teleportasi.

| id | Nama | Prasyarat | Lv min | Tipe | Ikon | Efek mekanik persis |
|---|---|---|---|---|---|---|
| `dash_porter` | Dash Porter | — (akar) | 1 | aktif | 💨 | Sama seperti Dash v0.6.0: 35 stamina, kebal 0,65 dtk, kecepatan rute ×1,55 dan entitas ×1,45 selama dash. Tanpa cooldown terpisah (dibatasi stamina). Tombol slot gerak label "Dash" |
| `langkah_seribu` | Langkah Seribu | `dash_porter` | 2 | pasif | 👟 (`icon_boot`) | Pindah lajur +15% (1150 → 1322 px/dtk sebelum modifier hujan/sepatu); biaya Dash 35 → 28 stamina. Tidak mengubah Teleportasi |
| `teleportasi` | Teleportasi | `dash_porter` | 5 | evolusi | 🌀 | Dash **berevolusi** (tombol yang sama, label "Teleport"): blink 300–460px melewati rintangan terdekat di lajur yang sama, 40 stamina, cooldown 4 dtk, kebal 0,35 dtk, portal + afterimage + SFX seperti v0.6.0. Dash biasa tidak lagi tersedia. Node `langkah_seribu` tetap berguna (pindah lajur), potongan biaya dash-nya hangus — kartu draft harus menyatakan ini |
| `portal_hemat` | Portal Hemat | `teleportasi` | 7 | pasif | 🔮 | Teleportasi: 40 → 32 stamina, cooldown 4,0 → 3,2 dtk |
| `jejak_portal` | Jejak Portal | `portal_hemat` | 9 | pasif | ✨ | Teleport-through musuh (§2) mengembalikan 20 stamina (maks 1× per cooldown teleport); kebal setelah blink 0,35 → 0,50 dtk |

### 1.3 Cabang B — Licin / Mengelak (hijau tosca, ikon cabang 🍃)

Fokus: near-miss, perfect dodge, slow-mo. Cabang ini memperkuat sumber
EXP utama, jadi angkanya sengaja tidak menaikkan EXP (lihat kritik §7).

| id | Nama | Prasyarat | Lv min | Tipe | Ikon | Efek mekanik persis |
|---|---|---|---|---|---|---|
| `insting_kurir` | Insting Kurir | — (akar) | 1 | pasif | 👁️ | Jendela perfect dodge (§2.2) melebar: batas awal zona bahaya 150 → 190px di depan Heri (±0,24 → ±0,31 dtk pada kecepatan stage 19); durasi slow-mo perfect dodge 0,45 → 0,60 dtk (waktu nyata) |
| `badan_licin` | Badan Licin | `insting_kurir` | 3 | pasif | 🧼 | Ambang tabrakan lateral 86 → 74px (Heri "menyusut" di mata tabrakan); penalti hujan pada pindah lajur ×0,65 → ×0,80 |
| `refleks_nyaris` | Refleks Nyaris | `insting_kurir` | 4 | pasif | ⚡ | Near-miss mengembalikan 8 stamina, perfect dodge 14 stamina; cooldown internal gabungan 2,0 dtk (tidak bisa dirantai dari dua musuh berurutan) |
| `bayangan_paket` | Bayangan Paket | `badan_licin` + `refleks_nyaris` | 6 | pasif | 👤 | Perfect dodge memberi kebal 0,60 dtk dan kecepatan rute ×1,25 selama 1,0 dtk (bukan dash: tidak menembus musuh berikutnya secara gratis karena kebal hanya 0,60 dtk dan tidak ada bonus jarak blink) |
| `tak_terpegang` | Tak Terpegang | `bayangan_paket` | 8 | pasif | 🌫️ | 3 perfect dodge dalam jendela 10 dtk → tabrakan berikutnya dinegasikan (seperti perisai, tanpa biaya stamina), lalu efek ini cooldown 25 dtk. Penghitung rantai reset bila kena tabrakan sungguhan |

### 1.4 Cabang C — Porter Tangguh (cokelat/emas, ikon cabang 🎒)

Fokus: perisai, daya tahan paket, kapasitas, pengalih perhatian.
Catatan keputusan: **Lempar Paket v0.6.0 yang menghancurkan rintangan
diubah menjadi pengalih** agar konsisten dengan "Heri hanya skill
kabur". Lempar segel boss tidak berubah (pengecualian lama).

| id | Nama | Prasyarat | Lv min | Tipe | Ikon | Efek mekanik persis |
|---|---|---|---|---|---|---|
| `perisai_paket` | Perisai Paket | — (akar) | 1 | aktif | 🛡️ | Sama seperti v0.6.0: 40 stamina, cooldown 8 dtk, menahan 1 tabrakan berikutnya, kebal 1,2 dtk setelah pecah |
| `tas_tahan_banting` | Tas Tahan Banting | `perisai_paket` | 3 | pasif | 🎒 (`icon_bag`) | Kerusakan kondisi paket −15% (multiplikatif dengan upgrade tas/jubah; total pengurangan dari semua sumber dibatasi maks −45%, lihat §7) |
| `lempar_pengalih` | Lempar Pengalih | `perisai_paket` | 5 | aktif | 📦 | Evolusi peran Lempar lama: 25 stamina, cooldown 6 dtk, melempar paket kosong ke musuh/rintangan terdekat di lajur yang sama (jendela target sama seperti v0.6.0: y 200…892). Target **teralihkan 2,5 dtk**: berhenti mengejar (y-nya membeku relatif dunia sehingga tertinggal ke bawah layar), tidak bisa menabrak, ikon bintang pusing di atasnya. Tidak menghancurkan, tidak memberi koin, tidak memberi EXP menghindar. Tidak bekerja pada bola api boss (tombol memang disembunyikan di boss, seperti v0.6.0) |
| `bahu_baja` | Bahu Baja | `tas_tahan_banting` | 6 | pasif | 💪 | Kapasitas +5 kg; penalti overweight (kecepatan ×0,92) dihapus; perlambatan setelah tabrakan (`slow_timer`) 1,0 → 0,5 dtk |
| `perisai_berlapis` | Perisai Berlapis | `perisai_paket` + `bahu_baja` | 8 | evolusi | 🧥 (`icon_cloak`) | Perisai Paket: 40 → 30 stamina, cooldown 8 → 5 dtk; saat perisai pecah mengembalikan 15 stamina dan kebal 1,2 → 1,6 dtk. Tetap menahan tepat 1 tabrakan (bukan 2 lapis — disengaja, lihat §7) |

Total: **15 node** (5 per cabang), 3 aktif/evolusi tombol
(`dash_porter`→`teleportasi`, `perisai_paket`, `lempar_pengalih`),
sisanya pasif. Perkiraan pemain mencapai Lv.9–10 sebelum boss (§2.5),
jadi 9–10 dari 15 node dimiliki: build terasa berbeda antar pemain,
tidak semua bisa diambil dalam satu campaign. Sisa node dikejar lewat
order harian/replay setelah boss.

### 1.5 Keputusan teleportasi: dari "setelah stage 19" ke "stage 9–13"

Masalah v0.6.0 bukan angka teleportnya, tapi gerbangnya: Lv.8 dengan
kurva lama baru tercapai setelah stage 19. Tiga tuas digerakkan
sekaligus di v0.7.0:

1. **Level minimum node `teleportasi` = 5** (bukan 8), prasyarat hanya
   `dash_porter` (bukan rantai panjang). `langkah_seribu` adalah cabang
   samping opsional, bukan gerbang.
2. **Kurva EXP baru + EXP menghindar** (§2.5) membuat Lv.5 tercapai
   sekitar selama stage 10 untuk pemain median yang
   mengambil Dash di draft pertama.
3. **Draft tidak boleh mengubur evolusi**: node aktif/evolusi berbobot
   lebih tinggi dan ada aturan pity (§3.3) — bila `teleportasi` sudah
   terbuka tapi belum pernah ditawarkan dalam 2 draft berturut-turut,
   draft berikutnya menjamin satu slot untuknya.

Estimasi tercapai (pemain mengambil `dash_porter` di draft Lv.1):

| Skenario | Teleportasi dimiliki | Terasa di |
|---|---|---|
| Beruntung (ditawarkan & diambil di draft Lv.5) | tengah stage 10 | stage 10–19 + boss (±10 rute) |
| Median (ditawarkan di draft Lv.5–6) | stage 10–12 | ±8 rute sebelum boss |
| Paling sial (pity memaksa di draft Lv.7) | stage 13–14 | ±6 rute sebelum boss |
| Pemain tidak pernah mengambil Dash | tidak pernah (pilihan build) | — kartu akar lain harus menjelaskan konsekuensi ini secara jujur di deskripsi cabang |

Bandingkan v0.6.0: 0 rute isekai. Ini perbaikan pacing terbesar v0.7.0
dan alasan level minimum diturunkan, bukan sekadar "lebih cepat".


---

## 2. EXP menghindar

Prinsip: EXP dibayar untuk **keputusan menghindar yang berisiko dan
terbaca**, bukan untuk berada jauh dari musuh dan bukan untuk membunuh.
Satu musuh membayar paling banyak satu kali, kategori tertinggi yang
tercapai.

### 2.1 Kunci ancaman (threat lock) — fondasi anti-farm

Setiap rintangan/musuh mendapat field baru: `exp_state`
(`"none"|"locked"|"claimed"|"void"`), `threat_lane`, `danger_entered_at`.

- Saat musuh mencapai `y = PLAYER_Y − 420` (±0,67–0,73 dtk sebelum
  sampai di Heri pada kecepatan entitas isekai), ancaman **dikunci**:
  bila lajur musuh sama dengan lajur target Heri saat itu
  (`lane`, bukan posisi pixel), musuh menjadi *mengancam*
  (`exp_state = "locked"`). Bila tidak sama, `exp_state = "void"`:
  musuh ini tidak akan pernah membayar EXP menghindar biasa/near-miss,
  berapa pun manuver pemain sesudahnya.
- Pengecualian: dash-through dan teleport-through (§2.2) tetap membayar
  walau ancaman tidak terkunci, karena pemain mengeluarkan stamina dan
  benar-benar menembus musuh di lajurnya. Perfect dodge juga tetap
  membayar walau tidak terkunci (pemain sengaja masuk lalu keluar di
  jendela bahaya — itu risiko nyata), tetapi dibatasi diminishing §2.4.
- Musuh yang diam/jauh tidak membayar: rintangan non-musuh statis
  (lubang, gerobak) membayar dengan pengali rendah (§2.3) dan hanya bila
  terkunci; musuh yang tidak pernah se-lajur pada saat kunci = 0 EXP.
  Berdiri diam di lajur aman sepanjang rute menghasilkan EXP menghindar
  mendekati nol. Ini disengaja.

Kenapa kunci di 420px: cukup awal sehingga pindah lajur santai sesudahnya
terhitung "mengelak bersih", cukup akhir sehingga pemain tidak bisa
mengarang ancaman dengan bolak-balik lajur jauh sebelum musuh tiba
(ancaman ditentukan oleh posisi saat kunci, bukan riwayat).

### 2.2 Kategori menghindar (saling eksklusif, ambil tertinggi)

Penilaian dilakukan saat musuh melewati garis Heri
(`y > PLAYER_Y + 110`, titik `passed` yang sudah ada di v0.6.0), kecuali
dash/teleport-through yang dinilai saat kejadian.

| Kategori | Definisi persis | EXP dasar |
|---|---|---|
| Mengelak bersih (*clean dodge*) | Ancaman terkunci; Heri sudah tidak di lajur musuh sebelum musuh masuk zona bahaya (`y < PLAYER_Y − 150`), dan tidak tabrakan | 4 |
| Nyaris (*near-miss*) | Ancaman terkunci; Heri meninggalkan lajur musuh saat musuh di `y ∈ [PLAYER_Y − 420, PLAYER_Y − 150)`, **atau** saat musuh melewati garis Heri jarak lateral `|player_x − LANES[lane_musuh]| ∈ [86, 150)` px tanpa tabrakan | 7 |
| Nyaris sempurna (*perfect dodge*) | Heri meninggalkan lajur musuh saat musuh di zona bahaya `y ∈ [PLAYER_Y − 150, PLAYER_Y − 40]` (dengan `insting_kurir`: mulai −190), dan musuh kemudian melewati garis Heri tanpa tabrakan. Setara ±0,06–0,24 dtk sebelum tabrakan pada kecepatan stage 19 | 12 |
| Dash-through | Selama `dash_timer > 0` (kebal dash), musuh di lajur yang sama yang seharusnya bertabrakan (`|y − PLAYER_Y| < half_h + 62` dan lateral < 86) dilewati tanpa kerusakan. Dinilai per musuh, maks 3 musuh per satu dash | 10 |
| Teleport-through | Blink melewati musuh di lajur yang sama yang berada di rentang blink dan di depan Heri (`y ∈ [PLAYER_Y − 460, PLAYER_Y)`), musuh itu ditandai `passed` oleh blink. Maks 3 musuh per blink; musuh di lajur lain yang ikut bergeser tidak dihitung | 10 |

Aturan tumpuk: satu musuh = satu pembayaran kategori tertinggi.
Perfect dodge yang sekaligus dash-through membayar 12 (bukan 22).
Near-miss lama v0.6.0 (`near_misses`, +1 koin) diganti definisi di atas;
bonus koin nyaris di layar hasil **dihapus** agar satu aksi tidak dibayar
dua mata uang (koin tetap dari pickup/reward).

Tabrakan membatalkan EXP musuh itu (`exp_state = "void"`), termasuk bila
perisai yang menahan — perisai adalah alat selamat, bukan alat farming.
Musuh yang teralihkan `lempar_pengalih` juga tidak membayar EXP.

### 2.3 Pengali jenjang musuh

EXP akhir = `round(EXP dasar × pengali)`, minimal 1 bila kategori tercapai.

| Musuh/rintangan | Pengali | Damage tabrakan (usulan) |
|---|---|---|
| Slime | 1,0 | 10 (tetap) |
| Goblin | 1,2 | 16 (tetap) |
| Serigala | 1,35 | 14 |
| Bandit | 1,5 | 18 |
| Jebakan sihir / proyektil penyihir | 1,6 | 14 (tetap) / 16 |
| Golem | 1,7 | 24 |
| Pengawal Raja Iblis | 1,9 | 22 |
| Bola api boss | 1,5 | 20 (tetap) |
| Gerobak / lubang (non-musuh) | 0,6 | 18 / 12 (tetap) |

Contoh: perfect dodge pengawal = round(12 × 1,9) = 23 EXP — terasa,
tetapi satu musuh tidak bisa menaikkan level sendirian.

### 2.4 Slow-mo perfect dodge & anti-farm

**Slow-mo.** Perfect dodge memicu slow-mo lokal: skala waktu gameplay
0,35 selama 0,45 dtk waktu nyata (0,60 dtk dengan `insting_kurir`),
cooldown pemicu 3,0 dtk agar tidak berantai menjadi mode lambat permanen.
Implementasi: pengali delta lokal di `_update_game`, **bukan**
`Engine.time_scale` (UI, floater, toast, dan audio tidak boleh ikut
melambat; timer rute ikut melambat karena ia bagian dari gameplay —
itu hadiah kecil yang disengaja, maks ±0,3 dtk per perfect dodge dan
dibatasi cooldown). Efek visual: vignette biru tipis + floater
"NYARIS SEMPURNA! +12 EXP". Suara: `swipe` pitch naik (aset ada).

**Anti-farm berlapis:**

1. Per musuh satu kali bayar (`exp_state`), tidak bisa di-reset.
2. Threat lock (§2.1): musuh tak mengancam = 0 untuk kategori biasa.
3. *Soft cap* per rute: EXP menghindar 80 pertama dibayar penuh,
   80–120 dibayar 50%, di atas 120 dibayar 25%, **hard cap 130 EXP
   menghindar per rute** (boss: cap 60, lihat §3.4). Rute akhir
   men-spawn jauh lebih banyak musuh daripada yang perlu dibayar.
4. Pengali pengulangan: first-clear ×1,0; replay stage yang sudah
   pernah selesai ×0,3 (mengikuti pola XP completion v0.6.0); order
   harian replay di hari yang sama ×0 (aturan lama dipertahankan).
5. Gagal di tengah rute: EXP menghindar yang sudah terkumpul **tetap
   disimpan** (genre casual; menghukum kegagalan dengan menghapus
   progres membuat pemain berhenti mencoba stage sulit), tetapi total
   EXP menghindar kumulatif dari satu stage yang **belum pernah
   first-clear** dibatasi 120 — mengulang-gagal stage yang sama tidak
   bisa menaikkan level tanpa batas. Batas ini per stage, dicatat di
   save (`stage_dodge_exp`), dan gugur setelah first-clear (sesudah itu
   berlaku pengali replay 0,3).
6. Keluar/quit di tengah rute dari menu jeda: EXP menghindar rute itu
   dibuang (belum dikomit), kecuali level up + draft yang sudah terjadi
   di tengah rute itu sudah terlanjur disimpan — lihat §3.4 untuk
   aturan komit persisnya. Aturan ini menutup loop "masuk rute, farm
   30 dtk, keluar".
7. Perfect dodge hasil rekayasa (sengaja masuk lajur musuh lalu keluar
   di zona bahaya) tidak dilarang — itu keterampilan berisiko — tetapi
   soft cap + cooldown slow-mo membuat hasilnya tidak lebih baik
   daripada bermain normal dengan baik.

### 2.5 Kurva EXP dan estimasi per rute

Dua sumber EXP:

- **EXP menghindar** (baru, mayoritas): dibayar langsung saat kejadian
  (popup + bar bergerak), tunduk pada §2.4.
- **EXP penyelesaian rute**: diturunkan menjadi ±40% nilai v0.6.0 agar
  menghindar menjadi sumber utama, tetapi menyelesaikan rute tetap
  terasa. Nilai `xp` stage 4–19 menjadi:
  24, 28, 32, 34, 36, 38, 40, 42, 44, 46, 48, 50, 52, 56, 60, 68.
  Boss 250 → 100. Daily 90 → 40. Replay tetap 30% dari nilai baru.

Kurva baru: **`xp_needed(L) = 45 + 35L`** (naik dari L ke L+1).
Kumulatif: Lv.1=45, 2=125, 3=240, 4=390, 5=575, 6=795, 7=1050,
8=1340, 9=1665, 10=2025, 11=2420. Konstanta 45 (bukan 60) dipilih
agar EXP menghindar stage 4 saja (±46 median) sudah melewati Lv.1 di
tengah rute, sebelum EXP penyelesaian dibayar.

Estimasi pemain median (mengelak sebagian besar ancaman terkunci,
1–3 near/perfect per rute, dash/teleport-through sesekali; EXP
menghindar sesudah soft cap):

| Stage | EXP selesai | EXP menghindar (median) | Total rute | Kumulatif | Level sesudah |
|---|---|---|---|---|---|
| 4 | 24 | 46 | 70 | 70 | **1** (naik di tengah rute) |
| 5 | 28 | 57 | 85 | 155 | **2** (naik di tengah rute) |
| 6 | 32 | 58 | 90 | 245 | **3** |
| 7 | 34 | 61 | 95 | 340 | 3 |
| 8 | 36 | 64 | 100 | 440 | **4** |
| 9 | 38 | 67 | 105 | 545 | 4 |
| 10 | 40 | 70 | 110 | 655 | **5** ← teleportasi terbuka (naik di tengah rute) |
| 11 | 42 | 73 | 115 | 770 | 5 |
| 12 | 44 | 76 | 120 | 890 | **6** |
| 13 | 46 | 79 | 125 | 1015 | 6 |
| 14 | 48 | 82 | 130 | 1145 | **7** |
| 15 | 50 | 85 | 135 | 1280 | 7 |
| 16 | 52 | 88 | 140 | 1420 | **8** |
| 17 | 56 | 94 | 150 | 1570 | 8 |
| 18 | 60 | 100 | 160 | 1730 | **9** |
| 19 | 68 | 107 | 175 | 1905 | 9 |
| 20 boss | 100 | ≤60 (cap) | ≤160 | ≤2065 | 9 (Lv.10 dari daily/replay) |

Target yang dipenuhi tabel ini:

- **Naik level terasa dalam satu rute**: draft pertama terjadi di
  tengah stage 4; sesudah itu rata-rata 1 level per 1–2 rute, tidak ada
  rute yang terasa "tidak memberi apa-apa" (bar selalu bergerak).
- **Tidak perlu farming**: campaign first-clear saja membawa ke Lv.9
  (9 pilihan draft) sebelum boss. Replay/daily hanya untuk node sisa.
- Pemain kasual (−30% EXP menghindar): Lv.7–8 sebelum boss, teleportasi
  tetap terbuka (Lv.5) sekitar stage 11–12. Pemain mahir (+20%, kena
  soft cap): Lv.10 sebelum boss. Rentang ini sehat; tidak ada yang
  terkunci dari konten karena kurang mahir.

Angka median di atas adalah **estimasi desain**, bukan hasil playtest.
Implementer wajib memverifikasi dengan simulasi spawn (§6) dan
menyesuaikan EXP dasar/soft cap bila deviasi >20%, bukan mengubah kurva
secara membabi buta.

### 2.6 Popup +EXP dan bar HUD

- Popup memakai sistem `floater()` yang ada: teks `+7 EXP Nyaris`,
  `+12 EXP Nyaris Sempurna!`, `+10 EXP Dash!`, `+10 EXP Teleport!`,
  mengelak bersih cukup `+4 EXP` kecil (warna lebih redup) agar layar
  tidak banjir. Posisi di atas Heri (`PLAYER_Y − 150`), naik dan memudar
  seperti floater lain. Bila ≥3 popup EXP muncul dalam 0,5 dtk, gabungkan
  menjadi satu `+N EXP` agar tidak menutupi lajur.
- Bar EXP di HUD: panel atas v0.6.0 (118px) diperpanjang menjadi 142px;
  baris baru di y≈124: label `Lv.5` (x36, fs17), track EXP
  `Rect2(118, 126, 474, 12)`, teks `123/170` rata kanan di x604..688.
  Panel boss digeser 140 → 164, prompt 198 → 222. Padding ≥12px dari
  border dipertahankan; wajib screenshot QC ulang (panel atas adalah
  area yang pernah dikoreksi pengguna).
- Bar beranimasi mengisi (lerp 0,25 dtk) dan berkedip emas saat penuh
  sebelum draft dibuka. Di menu/peta/shop, level ditampilkan seperti
  sekarang ditambah bar EXP mini bila ruang muat (opsional, bukan
  syarat v0.7.0).


---

## 3. Draft level up (1 dari 3 kartu)

### 3.1 Pool dan aturan penawaran

Pool draft = semua node yang: prasyarat dimiliki, level minimum ≤ level
baru, dan belum dimiliki. Dari pool dipilih 3 node berbeda secara acak
berbobot (§3.3). Pemain memilih tepat 1; dua lainnya kembali ke pool
untuk draft berikutnya (tidak hangus).

### 3.2 Seeded RNG dan anti save-scum

- Setiap save punya `run_seed` (acak saat save dibuat/migrasi) dan
  `draft_count` (jumlah draft yang sudah dipilih).
- Seed penawaran draft ke-n: `hash(run_seed, draft_count, level_baru)`
  memakai `RandomNumberGenerator.seed`. Penawaran yang sama selalu
  muncul untuk draft yang sama.
- Penawaran yang sedang terbuka disimpan di save sebagai
  `pending_draft: [id, id, id]`. Menutup aplikasi di tengah draft lalu
  membuka lagi menampilkan 3 kartu yang sama — tidak bisa reroll dengan
  kill-app. `pending_draft` dikosongkan hanya saat pemain memilih.
- Tidak ada tombol reroll di v0.7.0 (YAGNI; reroll berbayar koin adalah
  kandidat v0.8 bila playtest menunjukkan frustrasi).

### 3.3 Bobot dan pity

Bobot dasar per node di pool: akar belum dimiliki 4; aktif/evolusi
(`teleportasi`, `lempar_pengalih`, `perisai_berlapis`) 3; pasif 2.
Pengambilan 3 kartu = sampling berbobot tanpa pengembalian.

Pity evolusi: bila `teleportasi` ada di pool tetapi tidak ditawarkan
dalam 2 draft berturut-turut, draft berikutnya memasukkan
`teleportasi` sebagai satu slot pasti (2 slot lain tetap acak
berbobot). Aturan yang sama berlaku umum untuk node aktif/evolusi lain
dengan ambang 3 draft, agar build tidak kelaparan tombol. Pity dihitung
dari riwayat penawaran per node yang disimpan ringkas di save
(`draft_miss: {node_id: jumlah}`), direset saat node ditawarkan/diambil.

### 3.4 Kapan draft dibuka; pause

- EXP menghindar dikomit langsung ke `data["xp"]` saat kejadian.
  Bila komit itu menaikkan level di tengah rute: permainan **pause
  penuh** (timer rute, spawn, entitas, stamina semua berhenti; flag
  `paused` yang ada dipakai ulang + flag `draft_open` agar tombol jeda
  tidak bisa menembus), overlay draft dibuka, pemain memilih, lalu rute
  lanjut dengan hitung mundur visual 0,5 dtk ("Siap…") sebelum entitas
  bergerak lagi agar pemain tidak dihukum karena baru keluar menu.
- Pengecualian penundaan: bila level up terjadi saat jarak rute ≥95%
  atau di stage boss, draft **ditunda** sampai layar hasil (antre
  `pending_levelups`), agar klimaks rute/boss tidak dipotong menu.
  EXP bola api boss tetap dikomit, cap menghindar boss 60.
- Naik >1 level sekaligus (mis. EXP penyelesaian besar): draft dibuka
  berurutan satu per satu di layar hasil/peta, masing-masing dengan
  penawaran seeded sendiri (`draft_count` bertambah tiap pilihan).
- Quit dari jeda sesudah draft tengah rute: node yang sudah dipilih
  tetap dimiliki (sudah disimpan), EXP menghindar sesudah draft terakhir
  di rute itu dibuang. Ini kompromi yang dinyatakan terbuka: pemain
  tidak kehilangan pilihan build, tetapi tidak bisa farm EXP tanpa
  menyelesaikan/gagal secara sah.
- Gagal rute: draft yang sudah diambil di tengah rute tetap dimiliki.

### 3.5 Isi kartu dan tata letak

Overlay gelap transparan di atas rute yang membeku. Judul
"NAIK LEVEL! Lv.4 → Lv.5 — Pilih 1 skill". Tiga kartu horizontal,
masing-masing ±216×520px (total 688px + celah, muat di 720 dengan
margin 16): ikon besar (emoji fs64), nama node, label cabang berwarna
(Kabur Cepat biru/ungu, Licin tosca, Porter Tangguh cokelat/emas),
label tipe (AKTIF/PASIF/EVOLUSI), deskripsi efek dengan angka persis
(sama seperti tabel §1, ditulis untuk pemain), dan baris prasyarat
("Butuh: Dash Porter ✓"). Ketuk kartu = sorot; tombol "Ambil Skill"
di bawah mengonfirmasi (mencegah salah ketuk saat swipe). Input draft
dikunci 0,4 dtk pertama agar ketukan swipe terakhir tidak menembus.
Semua teks inset ≥12px dari border kartu; deskripsi terpanjang
(`teleportasi`, `lempar_pengalih`) adalah kasus uji padding wajib.

### 3.6 Bila node terbuka < 3: kartu pengisi

Pool bisa menyusut di akhir (semua node dimiliki / prasyarat belum
terbuka). Slot kosong diisi kartu pengisi yang selalu tersedia dan
boleh berulang antar-draft:

| id pengisi | Nama | Efek | Batas |
|---|---|---|---|
| `filler_koin` | Upah Lembur | +60 koin | tanpa batas |
| `filler_stamina` | Napas Cadangan | Stamina maks +5 permanen | maks 4 tumpuk (+20); total stamina maks dari semua sumber dibatasi 180 |
| `filler_pulih` | Istirahat Sebentar | Kondisi paket/HP +20% saat itu juga (di luar rute: +40 koin sebagai gantinya) | hanya ditawarkan bila kondisi < 100% atau di luar rute |

Tidak ada pengisi EXP (mencegah loop level dari kartu pengisi).
Pengisi tidak dihitung sebagai node dan tidak membuka prasyarat.
Bila pool berisi 1–2 node, node itu **selalu** ditawarkan (tidak
diacak hilang) dan sisa slot diisi pengisi — pemain tidak pernah
dipaksa mengambil pengisi padahal ada node terbuka.

---

## 4. Pemetaan rute stage 4–19

Setiap rute: desa/kota asal → melewati hutan/jalan antar-desa → tujuan.
Nama tempat memakai ulang nama yang sudah ada di v0.6.0 bila mungkin
(Desa Embun, Kota Batu, Hutan Pinus, Sungai Jernih, Pasar Lampion,
Danau Cermin, Desa Tambang, Kota Menara) dan menambah nama baru
seperlunya. **Semua nama PROPOSED versi game, bukan canon animasi.**
Judul stage dan event/tipe paket v0.6.0 dipertahankan agar pacing dan
smoke test lama tetap berlaku; yang ditambah adalah asal→tujuan dan
komposisi musuh. Stage 1–3 (tutorial dunia nyata) dan 20 (boss) tidak
berubah.

| Stage | Rute (asal → hutan → tujuan) | Jenjang musuh di rute (pool spawn) | Debut |
|---|---|---|---|
| 4 | Desa Embun → Jalan Setapak Embun → Rumah Ujung Desa Embun | Slime, lubang | **Slime** |
| 5 | Desa Embun → Hutan Pinus Muda → Ladang Petani | Slime (dominan), lubang | — |
| 6 | Ladang Petani → Hutan Pinus → Kota Batu | Slime, goblin (jarang), lubang | **Goblin** (sesekali) |
| 7 | Kota Batu → Hutan Pinus Tua → Bengkel Pengrajin | Slime, goblin, gerobak | — |
| 8 | Bengkel Pengrajin → Tepi Sungai Jernih → Dermaga Nelayan | Slime, goblin, lubang (hujan) | — |
| 9 | Dermaga Nelayan → Hutan Sungai → Gerbang Pasar Lampion | Goblin, slime, serigala (jarang) | **Serigala** |
| 10 | Pasar Lampion → Hutan Kabut Tipis → Rumah Penjaga Peta | Goblin, serigala, jebakan liar* | — |
| 11 | Rumah Penjaga Peta → Bukit Goblin → Pos Kurir Senior | Goblin (dominan), serigala, bandit (jarang) | **Bandit** |
| 12 | Pos Kurir Senior → Hutan Menara → Kota Menara | Goblin, bandit, serigala | — |
| 13 | Kota Menara → Hutan Kabut → Pondok Pemburu | Bandit, serigala, jebakan liar*, golem (jarang) | **Golem** |
| 14 | Pondok Pemburu → Jalan Lampion → Gerbang Festival Pasar Lampion | Bandit, goblin, gerobak, golem | — |
| 15 | Pasar Lampion → Hutan Tambang → Desa Tambang | Golem, bandit, penyihir (jarang) | **Penyihir** |
| 16 | Desa Tambang → Hutan Danau → Danau Cermin | Penyihir, golem, bandit | — |
| 17 | Danau Cermin → Hutan Pelabuhan → Kota Pelabuhan | Penyihir, bandit, pengawal Raja Iblis (jarang) | **Pengawal** |
| 18 | Kota Pelabuhan → Jembatan Akar → Desa Seberang Akar | Pengawal, golem, penyihir (hujan) | — |
| 19 | Desa Seberang Akar → Hutan Gerbang Istana → Gerbang Istana Kerajaan | Pengawal (dominan), penyihir, golem | — |
| 20 | Istana Raja Iblis (boss, tetap) | Bola api boss 2 fase (tetap) | **Raja Iblis** |

\* "Jebakan liar" = lingkaran jebakan sihir yang sudah ada di v0.6.0
(`trap`), di stage 10/13 dijelaskan sebagai sisa sihir liar di hutan.
Penyihir sebagai musuh yang **aktif memasang** jebakan/proyektil baru
debut stage 15, agar jenjang pengguna tidak dilanggar oleh aset lama.
Intro stage 13 v0.6.0 ("lingkaran ungu itu jebakan sihir") tetap masuk
akal dengan penjelasan ini; intro stage 10/13 disesuaikan satu kalimat.

### 4.1 Perilaku musuh baru (satu mekanik per musuh, semua bisa dihindari)

Semua musuh bergerak turun layar seperti rintangan sekarang; tidak ada
musuh yang menyerang dari luar pola 3 lajur. Telegraph wajib ≥0,6 dtk
sebelum perubahan lajur/serangan, dan pola berpasangan tidak pernah
menutup 3 lajur (aturan v0.6.0 dipertahankan, termasuk sesudah musuh
berpindah lajur — perpindahan dibatalkan bila akan menutup lajur bebas
terakhir).

| Musuh | `half_h` | Perilaku khas | Cara menghindar yang diajarkan |
|---|---|---|---|
| Slime | 60 (tetap) | Lambat, squash-stretch (tetap) | Pindah lajur dasar |
| Goblin | 66 (tetap) | Langkah 2 frame (tetap) | Timing near-miss |
| Serigala | 58 | Sekali per kemunculan, saat y≈PLAYER_Y−520 ia **menerjang menyamping** ke lajur sebelah (telegraph: menunduk + garis debu 0,6 dtk, arah acak yang tidak menutup lajur bebas) | Jangan pindah terlalu awal; baca telegraph |
| Bandit | 66 | Sekali, saat y≈PLAYER_Y−560, **bergeser ke lajur Heri** bila belum se-lajur (telegraph: angkat tangan + "!" 0,7 dtk). Tidak mengulang | Pindah sesudah ia berkomitmen; perfect dodge bernilai tinggi |
| Golem | 84 | Sangat lambat relatif (kecepatan entitasnya ×0,8), badan lebar; spawn jarang, tidak pernah dalam pola berpasangan | Dash/teleport-through atau pindah jauh-jauh hari; jangan near-miss mepet |
| Penyihir | 66 | Berhenti relatif di y≈PLAYER_Y−640 selama 1,2 dtk (melayang mundur mengikuti scroll), lalu memasang jebakan sihir di lajur Heri saat itu (telegraph lingkaran memudar 0,8 dtk sebelum jebakan aktif), lalu pergi ke bawah layar tanpa bisa menabrak | Pindah lajur sesudah lingkaran muncul; jebakannya yang dihindari, bukan badannya |
| Pengawal Raja Iblis | 72 | Membawa tombak: saat y≈PLAYER_Y−300 menyapu tombak ke **satu lajur sebelah** (telegraph kilau 0,6 dtk, sisi acak) — lajur sapuan ikut berbahaya selama 0,5 dtk (diperlakukan sebagai musuh bayangan di lajur itu untuk tabrakan & EXP) | Jangan berlindung di lajur sebelah yang salah; teleport-through paling aman |

Biaya yang harus diakui: 5 musuh baru butuh sprite 2 frame bergaya v5
(serigala, bandit, golem, penyihir, pengawal) + telegraph. Itu pekerjaan
art terpisah dari mekanik; mekanik boleh diimplementasikan lebih dulu
dengan fallback prosedural, tetapi **jangan rilis ke pemain dengan
placeholder** yang gayanya jurang dari sprite v5 (pelajaran v0.5→v0.6).

---

## 5. Migrasi save v0.6.0 → v0.7.0

Prinsip: tidak ada pemain yang kehilangan progres, skill, atau mata
uang. Migrasi berjalan sekali, idempoten, saat `SaveManager.load_data`
membaca save tanpa `save_version` (atau < 7).

Field baru di save (default untuk pemain baru):

```json
{
  "save_version": 7,
  "nodes_owned": [],
  "draft_count": 0,
  "pending_draft": [],
  "pending_levelups": 0,
  "draft_miss": {},
  "filler_counts": {"filler_stamina": 0},
  "stage_dodge_exp": {},
  "run_seed": 0
}
```

Aturan migrasi pemain lama:

1. `xp`, `coins`, `unlocked_stage`, `stars`, `upgrades`, `muted`,
   `isekai_started`, `boss_beaten`, `daily_done_date`,
   `total_deliveries`, `skill_taught` dipertahankan apa adanya.
2. Level dihitung ulang dengan kurva baru dari `xp` yang sama. Karena
   kurva baru lebih landai di level tinggi, level lama tidak pernah
   turun: contoh xp 480 (Lv.4 lama) → Lv.4 baru; xp 960 (Lv.6) → Lv.6;
   xp 1600 (Lv.8) → Lv.8; xp 1745 (tamat stage 19) → Lv.9, dan
   xp 1995 (termasuk boss lama 250) → Lv.9 mendekati 10.
3. Skill lama yang sudah terbuka dipetakan menjadi node dimiliki
   **gratis** (tidak memakan jatah draft):
   level lama ≥2 → `dash_porter`; ≥4 → +`perisai_paket`;
   ≥6 → +`lempar_pengalih` (pengganti Lempar lama; beri toast satu kali
   "Lempar Paket kini Lempar Pengalih: mengalihkan musuh, bukan
   menghancurkan"); ≥8 → +`teleportasi`.
   Prasyarat node-node ini terpenuhi oleh pemetaan itu sendiri
   (`lempar_pengalih` butuh `perisai_paket` ✓, `teleportasi` butuh
   `dash_porter` ✓).
4. Jatah draft yang belum dipakai = `level_baru − jumlah node hasil
   pemetaan`, dibatasi minimal 0, dimasukkan ke `pending_levelups`.
   Contoh: pemain tamat stage 19 (xp 1745, Lv.9 baru, 4 node pemetaan)
   mendapat 5 draft susulan; pemain Lv.2 lama (xp 160–299, Lv.2–3 baru,
   1 node) mendapat 1–2 draft. Ini adil: pemain lama tidak dihukum
   karena dulu tidak ada pilihan.
5. Draft susulan ditawarkan di peta/menu (tombol "Pilih Skill (n)"),
   **tidak dipaksakan** berurutan saat pertama membuka game; pemain
   boleh menunda ("Nanti" hanya untuk antrean migrasi, bukan draft
   tengah rute). Selama `pending_levelups > 0`, memulai stage tetap
   boleh.
6. `run_seed` diacak sekali saat migrasi; `draft_count` mulai dari
   jumlah node pemetaan agar seed penawaran tidak bertabrakan dengan
   riwayat yang tidak ada.
7. `skill_taught` dipertahankan; node hasil pemetaan ditandai sudah
   diajarkan agar toast tutorial tidak muncul ulang. Node baru yang
   diambil lewat draft diajarkan lewat kartu draft itu sendiri (tidak
   perlu toast tambahan), kecuali `teleportasi` yang tetap memicu toast
   evolusi saat rute berikutnya dimulai.
8. Save korup/field hilang: pola `load_data` sekarang (default +
   normalisasi tipe) diperluas ke field baru; `nodes_owned` disaring ke
   id yang dikenal, duplikat dibuang, dan bila `teleportasi` dimiliki
   tanpa `dash_porter` (save hasil edit), `dash_porter` ditambahkan
   otomatis agar invarian prasyarat tidak rusak.

Pemain baru v0.7.0: mulai Lv.0 tanpa node, persis seperti sekarang;
draft pertama di tengah stage 4.

---

## 6. Daftar perubahan kode untuk implementer

Tidak ada file baru yang wajib; perubahan terkonsentrasi di 3 file +
test. Urutan pengerjaan yang disarankan: data murni → save/migrasi →
EXP menghindar → draft UI → musuh baru → HUD/poles.

### `scripts/game_data.gd`

- Ganti `SKILLS` menjadi `SKILL_TREE`: 15 node §1 (id, nama, cabang,
  prasyarat, level min, tipe, ikon, deskripsi pemain, bobot draft).
  `SKILLS` lama dihapus; semua pemanggil diperbarui (jangan tinggalkan
  dua sumber kebenaran).
- `xp_needed(L) = 45 + 35L`. Nilai `xp` stage 4–20 & daily diturunkan
  sesuai §2.5. Tambah field rute `origin`, `destination`, `enemy_pool`
  (daftar berbobot `[["slime",3],["goblin",1],...]`) per §4 ke `_s()`
  atau tabel terpisah `ROUTES` agar `_s()` tidak makin gemuk.
- `OBSTACLE_DAMAGE` + serigala 14, bandit 18, golem 24, penyihir 16,
  pengawal 22. Tabel baru `DODGE_EXP` (dasar per kategori) dan
  `ENEMY_EXP_MULT` (§2.3).
- Fungsi murni (bisa diuji tanpa scene): `eligible_nodes(owned, level)`,
  `draft_offer(owned, level, run_seed, draft_count, draft_miss)` →
  3 id (termasuk pengisi & pity), `dodge_exp(category, kind, route_exp_so_far, multiplier)`
  menerapkan pengali jenjang + soft cap + hard cap.

### `scripts/save_manager.gd`

- `default_data()` + field §5; `load_data()` normalisasi field baru +
  migrasi v6→v7 idempoten (§5) sebagai fungsi terpisah
  `migrate_v6_to_v7(data)` agar bisa diuji dengan fixture save lama.

### `scripts/main.gd` (per fungsi yang disentuh)

- `has_skill(key)` → `has_node(id)` membaca `data["nodes_owned"]`;
  `has_teleport()` = `has_node("teleportasi")`. Semua pemanggil lama
  (`_build_hud`, `use_shield`, `use_throw`, `_start` tutorial skill,
  `show_how`, `show_shop`, `_show_result`) diperbarui; teks Cara Main &
  shop ditulis ulang untuk tree/draft/EXP menghindar.
- `max_stamina()`: + `filler_stamina` tumpukan ×5, dibatasi total 180.
  `capacity()`: +5 bila `bahu_baja`. Pengurangan damage di
  `apply_collision()`: faktor `tas_tahan_banting` ×0,85 dengan cap
  total −45%; `slow_timer` 0,5 bila `bahu_baja`; negasi
  `tak_terpegang` dicek sebelum perisai.
- `_start()`: reset state rute baru (`route_dodge_exp`, pengali
  pengulangan rute, rantai perfect dodge, cooldown slow-mo/refleks);
  tutorial toast hanya untuk node yang baru dimiliki sejak rute lalu.
- `_build_hud()` / `_update_hud()`: panel atas 142px + bar EXP + label
  Lv (§2.6); tombol skill dibangun dari node dimiliki (slot gerak:
  dash/teleport; perisai; pengalih), label & cooldown sesuai modifier
  node (`portal_hemat`, `perisai_berlapis`, `langkah_seribu`).
- `move_lane()`: catat waktu + posisi musuh terdekat se-lajur untuk
  klasifikasi perfect/near (atau hitung klasifikasi di
  `_update_entities` dari `last_lane_change` + riwayat y musuh —
  pilih satu, jangan dua-duanya).
- `_use_dash()` / `_use_teleport()`: biaya stamina dari node;
  teleport menandai musuh teleport-through (maks 3) dan membayar EXP +
  refund `jejak_portal`. `use_shield()`: biaya/cooldown dari node.
  `use_throw()` → `use_decoy()`: proyektil yang sama, dampak diganti
  status teralihkan 2,5 dtk pada target (field `decoy_timer` di dict
  obstacle), tanpa koin/EXP; `_update_fx()` cabang proyektil "throw"
  disesuaikan.
- `spawn_obstacle()`: pool dari `enemy_pool` stage (bukan lagi
  if-bertingkat berdasarkan id); `half_h`/skala musuh baru; field baru
  per obstacle (`exp_state`, `decoy_timer`, `behavior_done`,
  `telegraph_timer`, kecepatan relatif golem). Pola berpasangan di
  `_update_delivery()` menghormati larangan golem berpasangan dan
  lajur bebas terakhir.
- `pose_obstacle()`: animasi/telegraph musuh baru (serigala menunduk,
  bandit "!", penyihir lingkaran, pengawal kilau tombak, bintang
  pusing teralihkan). Sprite baru masuk `V5_NAMES`/`V5_GROUPS` dengan
  fallback prosedural per aktor seperti pola sekarang.
- `_update_entities()`: threat lock di `PLAYER_Y−420`; klasifikasi
  clean/near/perfect saat `passed`; dash-through saat tabrakan
  seharusnya terjadi selama dash; perilaku serigala/bandit/penyihir/
  pengawal (pindah lajur/sapuan/jebakan) dengan telegraph; musuh
  teralihkan membeku & tidak menabrak; pembayaran EXP lewat
  `award_dodge_exp(category, obstacle)` (satu pintu: popup, soft cap,
  komit xp, cek level up).
- `_update_game()`: skala waktu slow-mo lokal; cooldown slow-mo/
  refleks/rantai perfect; kecepatan lajur dari `langkah_seribu` +
  hujan yang dimodifikasi `badan_licin`; burst `bayangan_paket`.
- `finish_stage()`: EXP penyelesaian nilai baru; near-miss tidak lagi
  menambah koin; draft tertunda dibuka sesudah layar hasil; EXP
  menghindar rute yang belum dikomit dibuang bila quit (jalur
  `show_pause` → menu juga harus membuangnya).
- Fungsi baru: `show_draft()` / `pick_draft(id)` (overlay §3.5, pause,
  hitung mundur lanjut), `queue_levelups(n)`, tombol "Pilih Skill (n)"
  di `show_map()`/`show_menu()` untuk antrean migrasi.
- `_show_result()`: baris "Nyaris xN" diganti ringkasan EXP menghindar
  rute ("Menghindar: +73 EXP • Nyaris sempurna x2"); baris skill baru
  dari node yang diambil, bukan dari level.

### Smoke test baru (`tests/smoke_test.gd`, target ±30 pemeriksaan baru)

Data & kurva:
1. `SKILL_TREE` berisi 15 node, 3 cabang × 5, semua prasyarat menunjuk
   id yang ada, tidak ada siklus prasyarat.
2. Tiga akar berlevel min 1; `teleportasi` prasyarat hanya
   `dash_porter`, level min 5.
3. `xp_needed` kurva baru: kumulatif Lv.1=45, Lv.5=575, Lv.9=1665.
4. Simulasi campaign median (EXP tabel §2.5) mencapai Lv.9 sesudah
   stage 19 dan Lv.5 tidak lebih lambat dari stage 10.
5. Setiap stage 4–19 punya origin/destination/enemy_pool; debut musuh
   sesuai §4 (serigala pertama stage 9, bandit 11, golem 13, penyihir
   15, pengawal 17); boss tetap stage 20.

EXP menghindar:
6. Musuh tidak terkunci (beda lajur saat kunci) melewati Heri → 0 EXP.
7. Mengelak bersih slime terkunci → +4 EXP; near-miss goblin → +8
   (round 7×1,2); perfect dodge pengawal → +23.
8. Satu musuh tidak membayar dua kali (near lalu perfect = hanya
   kategori tertinggi sekali).
9. Tabrakan dan perisai menahan → musuh itu 0 EXP.
10. Dash-through 4 musuh dalam satu dash → hanya 3 yang membayar.
11. Teleport-through hanya musuh se-lajur di rentang blink, maks 3.
12. Soft cap: EXP menghindar rute 80→120 dibayar 50%, hard cap 130
    tidak terlampaui walau 50 perfect dodge dipaksakan.
13. Replay stage selesai membayar ×0,3; daily replay hari sama ×0;
    stage belum first-clear berhenti membayar sesudah kumulatif 120.
14. Perfect dodge memicu slow-mo 0,35 dan tidak bisa terpicu lagi
    dalam 3 dtk; timer rute ikut melambat, floater tidak.
15. Quit dari jeda membuang EXP menghindar rute yang belum dikomit;
    gagal rute menyimpannya (dalam batas 120).

Draft:
16. Pool draft menghormati prasyarat + level min + belum dimiliki.
17. Draft pertama (Lv.1, belum punya node) selalu 3 akar.
18. Seed sama → penawaran sama; `pending_draft` bertahan sesudah
    save/load (anti reroll).
19. Pity: `teleportasi` terbuka dan 2× tidak ditawarkan → draft
    berikutnya pasti memuatnya.
20. Pool 1 node → node itu ditawarkan + 2 pengisi; pool 0 → 3 pengisi;
    pengisi stamina berhenti ditawarkan sesudah 4 tumpuk.
21. Level up tengah rute membuka draft dan mem-pause timer/spawn;
    memilih kartu melanjutkan rute; level up di ≥95% jarak dan di boss
    ditunda ke layar hasil.
22. Naik 2 level sekaligus → 2 draft berurutan, node pilihan pertama
    membuka prasyarat untuk penawaran kedua.

Node & migrasi:
23. Modifier node: dash 28 stamina dengan `langkah_seribu`; teleport
    32 stamina/cooldown 3,2 dengan `portal_hemat`; perisai 30/5 dtk
    dengan `perisai_berlapis`; ambang tabrakan 74px dengan
    `badan_licin`; cap pengurangan damage −45% dengan semua upgrade +
    `tas_tahan_banting`.
24. `lempar_pengalih` mengalihkan target 2,5 dtk (tidak menabrak,
    tidak memberi koin/EXP) dan tidak menghancurkannya.
25. `tak_terpegang`: 3 perfect dodge/10 dtk menegasikan tabrakan
    berikutnya, lalu cooldown 25 dtk.
26. Migrasi fixture save v0.6 Lv.8 (xp 1745): node pemetaan 4,
    `pending_levelups` 5 (Lv.9 baru), koin/bintang/upgrade utuh; migrasi dijalankan
    dua kali tidak menggandakan apa pun.
27. Migrasi save Lv.0/Lv.2 dan save korup (field hilang, node asing,
    teleport tanpa dash) menghasilkan save valid.
28. Musuh baru: serigala/bandit berpindah lajur hanya sesudah telegraph
    dan tidak pernah menutup lajur bebas terakhir; golem tidak pernah
    spawn berpasangan; sapuan pengawal hanya 1 lajur sebelah.
29. Padding kartu draft & bar EXP HUD ≥12px (mengikuti pola pemeriksaan
    padding yang sudah ada), termasuk deskripsi terpanjang.
30. Versi proyek 0.7.0 / versionCode 7 di kedua preset (mengikuti pola
    pemeriksaan versi yang ada).

---

## 7. Kritik desain sendiri (risiko & mitigasi)

1. **Node terkuat: `badan_licin` + `bayangan_paket` + `tak_terpegang`
   (cabang B penuh).** Ambang tabrakan 74px + kebal perfect dodge +
   negasi tabrakan membuat pemain mahir nyaris tidak bisa kena di rute
   akhir. Mitigasi yang sudah dipasang: rantai perfect harus 3×/10 dtk,
   negasi cooldown 25 dtk, kebal bayangan hanya 0,60 dtk. Risiko sisa:
   bintang-3 menjadi terlalu mudah bagi pemain cabang B. Bila playtest
   menunjukkan itu, tuas pertama adalah menaikkan syarat rantai menjadi
   4×, bukan melemahkan perfect dodge untuk semua orang.
2. **`jejak_portal` bisa menjadi mesin stamina**: teleport-through
   mengembalikan 20 dari 32 stamina (dengan `portal_hemat`) sehingga
   teleport efektif 12 stamina tiap 3,2 dtk. Dibatasi 1 refund per
   cooldown dan harus benar-benar menembus musuh, tetapi di rute padat
   (stage 17–19) syarat itu mudah. Tuas penyeimbang: refund 20 → 12.
   Jangan menaikkan cooldown teleport sebagai respons pertama —
   teleport yang jarang dipakai mengkhianati tujuan v0.7.0.
3. **Pengurangan damage menumpuk**: tas Lv.4 (−24%) × jubah Lv.4
   (−32%) × `tas_tahan_banting` (−15%) = −56% tanpa cap; paket rapuh
   (×2,2) pun jadi jinak. Cap total −45% dipasang di §1.4/§6, tetapi
   cap itu harus terlihat di UI shop agar pemain tidak membeli upgrade
   yang tidak berpengaruh — pekerjaan UI tambahan yang mudah dilupakan.
4. **EXP menghindar mendorong bermain mepet.** Perfect dodge membayar
   3× mengelak bersih; pemain bisa mengorbankan kondisi paket (dan
   bintang) demi level. Ini ketegangan yang disengaja sebagian (inti
   game memang menghindar), tetapi untuk paket rapuh insentifnya
   berlawanan dengan cerita. Mitigasi: mengelak bersih tetap membayar
   layak (4), soft cap membuat mepet terus-menerus tidak efisien.
   Yang tidak dimitigasi: pemain yang sengaja gagal berulang untuk
   farm dibatasi 120/stage, tetapi 16 stage × 120 tetap besar di atas
   kertas — dalam praktiknya pemain harus membuka stage itu dulu dan
   bermain ±1 menit per percobaan, jadi ini risiko rendah.
5. **Threat lock bisa terasa tidak adil** bila pemain pindah lajur
   tepat sebelum kunci lalu musuh "tidak membayar". Aturan ini tidak
   terlihat oleh pemain. Mitigasi komunikasi: floater kecil hanya untuk
   yang membayar; Cara Main menjelaskan "EXP dari musuh yang
   mengancam lajumu". Bila playtest bingung, alternatifnya membayar
   mengelak bersih 2 EXP untuk musuh tak terkunci di lajur sebelah —
   tetapi itu membuka farm berdiri diam, jadi jangan dilakukan tanpa
   bukti kebingungan nyata.
6. **Draft acak vs build yang diinginkan.** Pity hanya menjamin
   evolusi/aktif; pemain yang mengincar `tak_terpegang` bisa tidak
   pernah ditawari `badan_licin` tepat waktu. Bobot pasif 2 vs aktif 3
   memperparah ini untuk cabang B/C. Ini harga dari format hybrid yang
   dipilih pengguna; pity umum 3 draft untuk semua node (bukan hanya
   aktif) adalah tuas bila frustrasi terbukti. Tanpa respec, pilihan
   awal yang menyesal bersifat permanen — pertimbangkan respec berbayar
   koin di shop pada v0.8, jangan di v0.7.0 (scope).
7. **Pause draft di tengah rute memotong flow** rute 55–65 dtk, bisa
   2× dalam satu rute awal. Hitung mundur lanjut 0,5 dtk membantu,
   tetapi sebagian pemain casual akan merasa terganggu. Alternatif
   "draft selalu di akhir rute" ditolak karena mengorbankan momen
   "naik level terasa dalam satu rute" dan membuat skill baru tidak
   langsung dicoba di rute yang sama. Ini keputusan yang paling layak
   diuji A/B secara manual oleh pengguna.
8. **Scope musuh baru adalah risiko jadwal terbesar**, bukan skill
   tree-nya: 5 perilaku + 5 sprite 2 frame + telegraph + keseimbangan
   spawn. Bila waktu sempit, urutan potong yang aman: tunda pengawal
   (stage 17–19 memakai bandit+golem+penyihir lebih padat) sebelum
   menunda serigala/bandit (debut jenjang awal lebih penting untuk
   rasa progres). Jangan memotong pity teleport atau anti-farm —
   keduanya murah dan melindungi tujuan utama versi ini.
9. **Angka median §2.5 belum terverifikasi playtest.** Estimasi EXP
   menghindar mengasumsikan ±1/3 spawn menjadi ancaman terkunci;
   pola berpasangan dan perilaku bandit (bergeser ke lajur Heri)
   menaikkan angka itu di rute akhir, soft cap menahannya. Smoke test
   simulasi (§6 butir 4) hanya memeriksa aritmetika tabel, bukan
   perilaku pemain nyata. Kalibrasi pertama sesudah implementasi
   harus dari sesi main nyata, dan tuasnya EXP dasar/soft cap.
10. **`lempar_pengalih` mengubah rasa skill lama.** Pemain v0.6.0 yang
    menyukai menghancurkan rintangan kehilangan alat itu. Ini
    konsekuensi langsung keputusan "hanya skill kabur"; toast migrasi
    (§5) wajib ada agar perubahan tidak terasa seperti bug.

---

## 8. Ringkasan keputusan untuk persetujuan pengguna

1. 15 node, 3 cabang; tidak ada tombol aktif baru.
2. Teleportasi: prasyarat Dash saja, level min 5, pity draft —
   diperkirakan dimiliki stage 10–12 (paling sial 13–14), bukan
   sesudah stage 19.
3. EXP utama dari menghindar (bersih 4 / nyaris 7 / sempurna 12 /
   dash-through 10 / teleport-through 10, dikali jenjang musuh),
   EXP penyelesaian dipotong ±60%, kurva `45 + 35L`, Lv.9 sebelum boss
   tanpa farming.
4. Draft 1-dari-3 seeded + anti-reroll + pengisi bila pool < 3;
   pause di tengah rute kecuali ≥95% jarak/boss.
5. Rute 4–19 berantai antar desa lewat hutan; debut serigala stage 9,
   bandit 11, golem 13, penyihir 15, pengawal 17, boss tetap 20.
   Nama tempat PROPOSED.
6. Lempar Paket lama menjadi Lempar Pengalih (non-serangan).
7. Migrasi save: skill lama menjadi node gratis + draft susulan
   sejumlah selisih level, tanpa kehilangan progres apa pun.
