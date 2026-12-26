# Draft Title Heri — "Heri Porter: Kang Paket"

Status: DRAFT untuk implementasi Ganjar (metadata-based). Disusun Masanis
(research-agent-01), 2026-12-26. Keputusan pengguna: judul game
**"Heri Porter: Kang Paket" dipakai di semua bahasa, termasuk EN** —
tidak diterjemahkan. Title awal juga "Kang Paket" untuk ID dan EN.
Title **Pahlawan Logistik / Logistics Hero tanpa kualifikasi
digeser ke ekspansi** (keputusan pengguna 2026-12-26 23:31, LOCKED):
stage 20 Season 1 hanya clone Raja Iblis, jadi gelar itu disimpan
untuk kemenangan atas Raja Iblis asli di ekspansi 100 stage/season
berikut dan **tidak** diberikan dari ending Season 1. Gelar antara
ending clone yang terimplementasi di data (Ganjar, 2026-12-26):
tier 8 labelnya dipersempit menjadi **Pahlawan Logistik Kerajaan /
Kingdom Logistics Hero** — kemenangan atas clone menyelamatkan
kerajaan, bukan mengalahkan Raja Iblis asli; id/unlock lama
dipertahankan agar save aman.

## Temuan progres yang benar-benar ada (diperiksa 2026-12-26)

Sumber: `scripts/save_manager.gd` (`default_data`, save_version 7) dan
`scripts/main.gd` (`finish_stage` baris ~5307, `award_dodge_exp` ~2807).

| Field save | Isi | Relevansi title |
|---|---|---|
| `stars` | Dict `"1"`..`"20"` → 1..3, ditulis saat stage sukses (`compute_stars` minimum 1) | `stars["N"] >= 1` = stage N pernah selesai. Ini penanda "stage selesai" yang persis, termasuk bos 5/10/15. |
| `unlocked_stage` | 1..20, naik ke `sid+1` saat stage selesai; mentok 20 | Alternatif kasar; `stars` lebih persis (unlocked 6 bisa berarti stage 5 selesai, tapi stars membuktikannya langsung). |
| `boss_beaten` | bool, `true` saat stage 20 sukses (`finish_stage`, `sid == 20`) | Penanda ending Season 1 (clone Raja Iblis, LOCKED); membuka gelar antara Pahlawan Logistik **Kerajaan**, bukan Pahlawan Logistik tanpa kualifikasi (ekspansi). |
| `total_deliveries` | int kumulatif, +1 tiap `finish_stage` sukses (termasuk replay & order harian) | Tersedia, tidak dipakai di draft ini (milestone stage/bos lebih bermakna). |
| `xp` / level | `GameData.level_from_xp(xp)` | Tersedia, tidak dipakai (level sudah memberi draft skill). |
| `perfect_dodges` | **Bukan field save** — variabel per-run di `main.gd:293`, direset tiap mulai stage (`main.gd:2339`), di-increment di `award_dodge_exp` (`main.gd:2842`) | Perfect dodge kumulatif **belum dilacak**. Butuh 1 field baru ringan (lihat bawah). |

Catatan perilaku yang memengaruhi syarat:

- `compute_stars` minimum 1 untuk stage sukses mana pun, jadi
  `stars["N"] >= 1` aman sebagai syarat "pernah selesai" — tidak ada
  penyelesaian sukses yang meninggalkan stars 0.
- Stage 20 sukses tidak menaikkan `unlocked_stage` (sudah 20);
  penandanya hanya `boss_beaten` dan `stars["20"]`. Karena boss-nya
  clone (LOCKED), penanda ini hanya membuka gelar antara
  Pahlawan Logistik Kerajaan; gelar tanpa kualifikasi menunggu
  ekspansi.
- Perfect dodge hanya terhitung lewat `award_dodge_exp` kategori
  `"perfect"`, yang return lebih dulu bila EXP menghindar 0 — di stage
  dunia nyata 1–3 (`route_exp_mult = 0`) perfect praktis tidak
  terhitung. Counter kumulatif karena itu mulai berarti sejak isekai,
  yang memang sesuai progresi title.

## Satu-satunya field baru yang dibutuhkan (ringan)

`total_perfect_dodges: int = 0` di `SaveManager.default_data()` +
normalisasi `maxi(..., 0)` seperti `total_deliveries`, di-increment di
titik yang sama dengan `perfect_dodges += 1` (`main.gd:2842`, di dalam
`award_dodge_exp`). Tidak perlu `save_game()` tambahan di titik itu:
`finish_stage` selalu menyimpan, jadi counter ter-commit saat stage
berakhir; quit di tengah run membuangnya — konsisten dengan perlakuan
EXP rute yang belum settle. Save lama mulai dari 0 untuk counter ini
(title lain retroaktif karena diturunkan dari `stars`/`boss_beaten`
yang sudah ada). Tanpa field ini, title tier 5 tidak bisa
diimplementasikan; 7 title lain murni dari data yang sudah ada.

## Daftar title (8 tier Season 1; gelar tanpa kualifikasi = ekspansi)

Title aktif = tier tertinggi yang syaratnya terpenuhi, diturunkan dari
save setiap kali ditampilkan — tidak perlu field `current_title` di
save. Urutan tier adalah urutan tampilan/progresi; syarat tiap tier
independen (tier 5 bisa terbuka sebelum/sesudah tier 4 tergantung gaya
main, itu wajar).

| Tier | id | Label ID | Label EN | Syarat unlock persis |
|---|---|---|---|---|
| 1 | `kang_paket` | Kang Paket | Kang Paket | Default — selalu terbuka (title awal, sama di semua bahasa) |
| 2 | `porter_desa` | Porter Desa | Village Porter | `stars["4"] >= 1` (quest pertama isekai, Desa Embun, selesai) |
| 3 | `kurir_antar_desa` | Kurir Antar Desa | Inter-Village Courier | `stars["5"] >= 1` (bos kecil Stage 5, Slime Besar, dilewati) |
| 4 | `porter_andalan` | Porter Andalan | Trusted Porter | `stars["10"] >= 1` (bos besar Stage 10, Golem Penjaga, dilewati) |
| 5 | `kurir_tak_terpegang` | Kurir Tak Terpegang | Untouchable Courier | `total_perfect_dodges >= 50` (field baru ringan di atas) |
| 6 | `kurir_lintas_kerajaan` | Kurir Lintas Kerajaan | Kingdom Courier | `stars["15"] >= 1` (bos kecil Stage 15, Penyihir Liar, dilewati) |
| 7 | `porter_kerajaan` | Porter Kerajaan | Royal Porter | `stars["19"] >= 1` (surat peringatan sampai Gerbang Istana) |
| 8 | `pahlawan_logistik` | Pahlawan Logistik Kerajaan | Kingdom Logistics Hero | `boss_beaten == true` (ending clone stage 20); label dipersempit agar jujur — **Pahlawan Logistik tanpa kualifikasi disimpan ekspansi** untuk Raja Iblis asli (LOCKED 2026-12-26 23:31) |

Alasan penamaan singkat: progresi mengikuti skala perjalanan Heri yang
sudah ada di game — kurir gang (Kang Paket) → porter desa pertama →
antar desa setelah bos pertama → andalan setelah golem → reputasi
menghindar (inti gameplay: kabur, bukan menyerang) → lintas kerajaan
setelah penyihir → dipercaya kerajaan menjelang istana → pahlawan
kerajaan menjelang final, lalu Pahlawan Logistik **Kerajaan** dari
ending clone. Gelar tanpa kualifikasi sengaja **tidak** diberikan
dari ending clone Season 1 (LOCKED): gelar sebesar itu menunggu
Raja Iblis asli di ekspansi, agar progresi title tidak mengklaim
kemenangan yang belum terjadi; kualifikasi "Kerajaan" menandai
skala kemenangan yang benar-benar dicapai (menyelamatkan kerajaan
dari clone). Tidak ada title yang menyinggung rahasia
pemindah/multiverse; "Tak Terpegang" merujuk murni ke perfect dodge
(sejalan nama node skill `tak_terpegang` yang sudah ada).

Ambang 50 perfect dodge: estimasi, belum terukur dari telemetri
(tidak ada). Perfect dodge menuntut pindah lajur di zona bahaya sempit;
dengan 20 stage campaign, 50 berarti rata-rata ~2–3 per stage isekai —
target pertengahan-akhir campaign untuk pemain yang aktif menghindar
rapat, bukan grind replay. Bila QC/playtest menunjukkan angka per run
jauh berbeda, ambang ini yang pertama disesuaikan (satu angka di
metadata).

## Catatan implementasi untuk Ganjar (metadata-based)

Mengikuti pola yang sudah ada (`scripts/metadata.gd`: `data/*.json`,
locale `data/locales/id.json` + `en.json`, fallback bahasa aktif → id →
kunci mentah):

- **Penyelarasan data (Ganjar, 2026-12-26, di luar tugas dokumen
  ini):** `data/titles.json` + locale sudah memakai label
  "Pahlawan Logistik Kerajaan / Kingdom Logistics Hero" untuk tier
  8 dengan id/unlock `boss_beaten` lama (save aman); gelar tanpa
  kualifikasi dicadangkan ekspansi. Dokumen ini sendiri tidak
  menyentuh `data/*.json`/locale/`scripts/main.gd`.
- Definisi title di `data/titles.json`: array berisi
  `{id, tier, unlock: {field, key?, gte}}` — mis.
  `{"field": "stars", "key": "5", "gte": 1}`,
  `{"field": "total_perfect_dodges", "gte": 50}`,
  `{"field": "boss_beaten", "gte": 1}` (bool dibaca sebagai 0/1),
  tier 1 tanpa unlock. Evaluasi generik dari definisi ini, tanpa
  if-chain per title di `main.gd`. Untuk Season 1 `boss_beaten`
  membuka gelar antara Pahlawan Logistik Kerajaan saja (clone,
  LOCKED), bukan gelar tanpa kualifikasi.
- Label di locale dengan kunci `title.<id>` di kedua file;
  `title.kang_paket` = "Kang Paket" di `id.json` **dan** `en.json`.
- Judul game di locale (`game.title`/`game.subtitle` saat ini
  "HERI PORTER"/"ANTAR PAKET!") menjadi "Heri Porter: Kang Paket" di
  kedua bahasa — keputusan pengguna, bukan terjemahan.
- Field baru `total_perfect_dodges` seperti di atas; save_version
  tidak wajib naik karena field hilang diisi default oleh
  `load_data`/`_normalize` (pola yang sama seperti field lain), tapi
  keputusan itu milik Ganjar saat implementasi.
- Toast/pemberitahuan saat title naik: di luar cakupan draft ini;
  bila dibuat, titik deteksinya sesudah `finish_stage` menyimpan
  (bandingkan tier sebelum/sesudah), bukan di tengah run.

## Update keputusan pengguna 2026-12-26 23:31 (Ganjar)

LOCKED: 20 stage, stage 20 hanya **klon** Raja Iblis; yang asli + 7
jenderal untuk ekspansi 100 stage. Tier 8 disesuaikan jujur tanpa
merusak save/smoke: id `pahlawan_logistik` dan unlock `boss_beaten`
tetap, label dipersempit menjadi **Pahlawan Logistik Kerajaan /
Kingdom Logistics Hero** (kemenangan atas klon menyelamatkan kerajaan,
bukan mengalahkan Raja Iblis asli). Gelar tanpa kualifikasi
dicadangkan sebagai tier ekspansi. Label boss tetap "Raja Iblis"
sampai reveal ending; seed halus di outro stage 19 (inti segel retak,
pola berulang) dan intro stage 20 (kalimat boss terulang persis).
