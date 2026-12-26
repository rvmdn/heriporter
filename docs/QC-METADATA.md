# QC Metadata — locale, tema, characters, codex, skills, stages, enemies, events, packages

Reviewer: Fufufafa (QC visual/teks). Tanggal: 2026-12-26.
Objek: `data/locales/id.json` + `en.json`, `data/themes/medieval.json` +
`natal.json`, `data/characters.json`, `data/codex.json`, `data/skills.json`,
`data/stages.json`, `data/enemies.json`, `data/events.json`,
`data/packages.json`, `assets/themes/natal/`, `tools/validate_*.py`.

**Status: Partially Implemented. Gate lapisan data: TIDAK LOLOS.**
Alasan satu kalimat: file-file datanya sendiri rapi dan validator hijau, tetapi
**186 dari 201 kunci `name_key`/`desc_key` yang dirujuk data tidak ada di
locale id maupun en** — tiga konvensi penamaan kunci dipakai bersamaan oleh
pekerja paralel dan tidak ada validator yang mengecek keberadaan kunci di
locale. Loader/integrasi ke `scripts/*.gd` juga belum ada (grep
`data/`, `locales`, nama-nama file JSON di `scripts/`, `scenes/`,
`project.godot`: nol hasil), jadi **belum ada pengaruh apa pun ke tampilan
game**; ini murni kesiapan lapisan data.

## Skor kesiapan metadata: 62/100 (gate ≥85, tidak ada kategori <75 → gagal)

| Aspek | Skor | Dasar |
|---|---|---|
| Konsistensi internal locale id↔en | 95 | 541 kunci = 541 kunci, nol kunci yatim di salah satu bahasa, nol duplikat, placeholder `{...}` cocok semua, satu-satunya nilai kosong `event.none.desc` memang disengaja |
| Cek silang kunci data → locale | 10 | hanya 15/201 kunci rujukan yang resolve (7,5%); 53 bisa sembuh dengan rename konvensi, 133 memang belum ada isinya |
| Skema & validator | 60 | 3 validator lulus, tetapi tidak satu pun memvalidasi locale/tema atau keberadaan kunci locale; hijau palsu untuk integrasi |
| Data tema (medieval+natal) | 85 | skema identik persis antar-tema, 18 hex palet valid, prop yang dirujuk ada; minus `name_key` hilang, `overrides` kosong, aset natal yatim |
| Aset tema natal (visual) | 86 | 12 PNG transparan kohesif, preview bersih; minus belum ter-wire dan palet README ≠ palet JSON |
| Characters + codex | 75 | validator lulus, status canon jujur (PROPOSED tidak diklaim LOCKED); minus 8/12 portrait & chibi null, seluruh teks tampil belum ada di locale |
| Stages/enemies/events/packages/skills | 85 | hitungan & referensi internal konsisten (20 stage, 11 intro, 25 enemy, 6 event, 3 package, 15 skill); minus konvensi kunci dan 13 WARN skala |

Rata-rata aspek di atas ≈ 71; skor akhir diturunkan ke **62** karena cek
silang kunci adalah syarat integrasi, bukan aspek kosmetik: loader yang
dibangun hari ini akan menampilkan kunci mentah/kosong untuk 92,5% nama dan
deskripsi dari lapisan data. Angka ini skor kesiapan metadata, bukan skor
game.

## 1. Validator (dijalankan semua, 2026-12-26)

```
tools/validate_metadata.py → OK: 12 karakter, 47 entri codex; semua aset
  non-null ada, skala/canon/referensi valid. (exit 0)
tools/validate_skills.py   → VALID: 15 node (3 cabang × 5), 3 ikon PNG,
  12 ikon null (emoji), prasyarat & evolusi tanpa siklus. (exit 0)
tools/validate_stages.py   → stages=20 intro=11 enemies=25 events=6
  packages=3, boss di 5/10/15/20, VALID (exit 0) dengan 13 WARN:
  scale null untuk car, truck, cone, hole, cart, trap, knife, bolt,
  fireball, rock, rubble, sweep, meteor (di luar SCALE_CHART).
```

13 WARN itu masuk akal (rintangan/proyektil/serangan, bukan karakter), tetapi
sebaiknya dinyatakan eksplisit di data (`scale: null` + alasan) supaya WARN
tidak jadi kebisingan permanen yang menutupi WARN baru.

**Celah validator (temuan utama):** tidak ada validator untuk
`data/locales/*.json` dan `data/themes/*.json`, dan ketiga validator yang ada
hanya mengecek *pola* kunci (mis. `validate_metadata.py` memaksa
`char.<id>.name`, `validate_skills.py` memaksa `skill.<id>.name`), bukan
*keberadaannya* di locale. Akibatnya semua hijau sementara integrasinya
putus. Perbaikan termurah: satu `tools/validate_locales.py` (atau perluasan
validator yang ada) yang (a) membandingkan himpunan kunci id vs en,
(b) mengumpulkan semua `*_key` dari `data/**/*.json` dan gagal bila ada yang
tidak resolve di kedua locale, (c) mengecek placeholder id=en.

## 2. Locale id/en — internal sehat

- 541 kunci di masing-masing file, himpunan kunci identik, nol duplikat.
- Placeholder `{level}`, `{stage}`, dst. cocok di semua pasangan.
- 45 nilai identik id=en; semuanya sah (judul `HERI PORTER`, format
  `Lv.{level}`, istilah yang memang sama: `Menu`, `Dash`, `Teleport`,
  `Skill Tree`, nama `Heri`, dsb.). Bukan sisa belum-diterjemahkan.
- Regex kata Indonesia umum (`yang|dan|untuk|paket|antar|...`) di `en.json`:
  nol temuan. Sampel manual (`menu.play`, `intro.ch1.line1`,
  `stage.20.intro`, `skill.teleportasi.desc`) terjemahannya natural, bukan
  harfiah kaku.
- Distribusi kunci masuk akal untuk teks game saat ini: intro 82, stage 68,
  skill 58, place 37, settings 23, result 21, menu 18, hud 17, dst.
- Konvensi locale: bertitik dengan sufiks `.label`/`.desc`/`.title`
  (mis. `skill.teleportasi.label`, `stage.20.title`, `event.rain.label`,
  `package.rapuh.desc`). Konvensi inilah yang harus menang, karena 541 kunci
  sudah memakainya.

Catatan jujur: kualitas terjemahan dinilai dari konsistensi mekanis + sampel,
bukan baca penuh 541×2 baris. Klaim "en lengkap secara kunci" terverifikasi;
klaim "en sempurna secara bahasa" tidak dibuat.

## 3. Cek silang kunci — 186/201 belum ada di id maupun en

Hanya 15 kunci yang resolve: `desc_key` kelima belas skill
(`skill.<id>.desc`). Sisanya terbagi dua kelompok.

### 3a. Sembuh dengan rename konvensi saja (53 kunci) — isinya sudah ada

| Sumber | Kunci dirujuk | Padanan yang sudah ada di locale |
|---|---|---|
| skills (15) | `skill.<id>.name` | `skill.<id>.label` |
| stages (20) | `stage_01_title` … `stage_20_title` | `stage.1.title` … `stage.20.title` (isi terbukti sama persis dengan `title_id` di stages.json) |
| events (12) | `event_<id>_name` / `event_<id>_desc` | `event.<id>.label` / `event.<id>.desc` |
| packages (6) | `package_<id>_name` / `package_<id>_desc` | `package.<id>.label` / `package.<id>.desc` |

Daftar persisnya: `skill.badan_licin.name`, `skill.bahu_baja.name`,
`skill.bayangan_paket.name`, `skill.dash_porter.name`,
`skill.insting_kurir.name`, `skill.jejak_portal.name`,
`skill.langkah_seribu.name`, `skill.lempar_pengalih.name`,
`skill.perisai_berlapis.name`, `skill.perisai_paket.name`,
`skill.portal_hemat.name`, `skill.refleks_nyaris.name`,
`skill.tak_terpegang.name`, `skill.tas_tahan_banting.name`,
`skill.teleportasi.name`; `stage_01_title`–`stage_20_title`;
`event_checkpoint_desc`, `event_checkpoint_name`, `event_cod_desc`,
`event_cod_name`, `event_gate_desc`, `event_gate_name`, `event_none_desc`,
`event_none_name`, `event_pin_shift_desc`, `event_pin_shift_name`,
`event_rain_desc`, `event_rain_name`; `package_mendesak_desc`,
`package_mendesak_name`, `package_rapuh_desc`, `package_rapuh_name`,
`package_reguler_desc`, `package_reguler_name`.

Rekomendasi: ubah sisi data + validatornya (bukan locale), karena locale
sudah konsisten 541 kunci. `events.json`/`packages.json` bahkan mengaku di
`_meta` bahwa kuncinya "usulan baru (data/locales masih kosong saat
ekstraksi)" — locale sekarang sudah terisi dengan konvensi lain, jadi usulan
itu kedaluwarsa.

### 3b. Memang belum ada isinya (133 kunci) — perlu ditulis id+en

- **characters (12):** `char.anak_desa.name`, `char.bandit.name`,
  `char.goblin.name`, `char.golem.name`, `char.heri.name`,
  `char.kesatria_hitam.name`, `char.penjaga_gerbang.name`,
  `char.penyihir.name`, `char.raja_iblis.name`, `char.serigala.name`,
  `char.slime.name`, `char.wanita_desa.name`. Sebagian nama memang belum
  ditentukan (PROPOSED), jadi ini pekerjaan konten, bukan sekadar kunci.
- **codex (94 = 47 entri × name+desc):** seluruh entri —
  `codex.bos_bandit_lord_rovan.*`, `codex.bos_goblin_king_grubnak.*`,
  `codex.bos_king_slime.*`, `codex.bos_raja_iblis.*`, `codex.elite_brakka.*`,
  `codex.elite_molo.*`, `codex.elite_serath.*`,
  `codex.istana_pasukan_kerajaan.*`, `codex.istana_raja.*`,
  `codex.istana_ratu_pertama.*`, `codex.istana_selir.*`,
  `codex.jenderal_envy.*`, `codex.jenderal_gluttony.*`,
  `codex.jenderal_greed.*`, `codex.jenderal_lust.*`, `codex.jenderal_pride.*`,
  `codex.jenderal_sloth.*`, `codex.jenderal_wrath.*`, `codex.monster_bandit.*`,
  `codex.monster_goblin.*`, `codex.monster_golem.*`,
  `codex.monster_kesatria_hitam.*`, `codex.monster_makhluk_api.*`,
  `codex.monster_penyihir.*`, `codex.monster_serigala.*`,
  `codex.monster_slime.*`, `codex.monster_undead.*`, `codex.monster_wyvern.*`,
  `codex.party_kelas_a.*` s.d. `codex.party_kelas_f.*`,
  `codex.party_kelas_s.*`, `codex.party_putri.*`, `codex.ras_fairy.*`,
  `codex.region_benua_kelam.*`, `codex.region_danau_cermin.*`,
  `codex.region_hutan_pinus_tua.*`, `codex.region_kota_pasar_lampion.*`,
  `codex.region_kota_pelabuhan.*`, `codex.region_lembah_bara.*`,
  `codex.region_lembah_embun.*`, `codex.region_pegunungan_batu_langit.*`,
  `codex.region_perbatasan_kelam.*`, `codex.region_rawa_kabut.*`
  (masing-masing `.name` dan `.desc`). Ini wajar belum ada: codex sumbernya
  dokumen PROPOSED dan belum ada layar codex di game. Yang tidak wajar adalah
  tidak ada penanda di data bahwa teksnya memang belum ditulis selain
  ketiadaan kunci itu sendiri.
- **enemies (25):** `attack_meteor`, `attack_sweep`, `boss_golem_penjaga`,
  `boss_penyihir_liar`, `boss_raja_iblis`, `boss_slime_besar`,
  `enemy_bandit`, `enemy_demon_king`, `enemy_goblin`, `enemy_golem`,
  `enemy_guard`, `enemy_slime`, `enemy_wizard`, `enemy_wolf`,
  `obstacle_car`, `obstacle_cart`, `obstacle_cone`, `obstacle_hole`,
  `obstacle_rubble`, `obstacle_trap`, `obstacle_truck`, `projectile_bolt`,
  `projectile_fireball`, `projectile_knife`, `projectile_rock`.
  `name_id` sudah ada di data, jadi versi id tinggal dipindah; en perlu
  ditulis. Perhatikan juga inkonsistensi id internal: `wolf`/`wizard`/
  `guard`/`demon_king` (Inggris) vs `serigala`/`penyihir`/`kesatria_hitam`
  di characters — loader/codex yang menyilangkan keduanya akan tersandung.
- **themes (2):** `theme_medieval`, `theme_natal`. `docs/THEMES.md` sudah
  jujur soal ini (fallback dari `id`), tetapi tetap tercatat sebagai kunci
  belum ada; usulan konvensi: `theme.medieval.name` / `theme.natal.name`.

## 4. Tema + aset natal (visual)

`previews/preview-tema-natal-aset.png` diperiksa visual: 12 aset (kepingan
salju besar/kecil, topi Santa, pohon Natal, bintang emas, lonceng, karangan
daun, kado, kaus kaki, permen tongkat, untaian lampu 512×128, salju tepi
512×96) semuanya RGBA transparan, satu bahasa bentuk flat-vector
merah-hijau-emas-krem, terbaca jelas di latar gelap maupun panel krem, teks
preview tidak tembus panel. Contoh pakai (lampu + salju tepi + pohon/topi di
panel krem) terlihat seperti dekorasi UI sungguhan, bukan tempelan acak.
Kekurangan minor: `kepingan_salju_kecil` sangat polos (asterisk 6 lengan,
jauh lebih sederhana dari saudaranya); untaian lampu di baris latar gelap
terlihat redup (halo glow-nya yang dominan) walau di panel krem bagus;
ujung es `salju_tepi` cukup tajam untuk panel ramah-anak, masih dalam batas
wajar. Total 91,4 KiB — ringan.

Temuan integrasi tema:

1. `data/themes/natal.json` `assets.overrides` kosong dan tidak merujuk
   `assets/themes/natal/` sama sekali — 12 aset natal yatim dari data tema
   yang seharusnya memakainya. Loader nanti tidak akan menemukan mereka.
2. Palet aset di `assets/themes/natal/README.md` (`#C02028`, `#1B6B3A`,
   `#E8B23A`) tidak sama dengan palet `natal.json` (`#C0392B`, `#1E6B45`,
   `#D4A140`) walau README mengklaim "selaras". Secara visual memang
   sekeluarga, tetapi klaim keselarasan hex-nya tidak akurat; samakan salah
   satu sebelum loader mencampur aset prosedural (dari JSON) dengan PNG ini.
3. `music_variant: "natal"` belum ada file-nya; fallback ke musik default
   sudah didokumentasikan di `docs/THEMES.md` — jujur dan aman.
4. Prop yang dirujuk tema (`isekai_lantern`, `boss_banner`,
   `isekai_signpost`, `isekai_fence`) benar-benar ada di `assets/bg_v6/`.
5. `assets/themes/` belum masuk `exclude_filter` export (README aset sudah
   mencatat ini): ~91 KiB ikut ke APK walau belum dipakai. Kecil, tetapi
   keputusan sadar perlu diambil: wire sekalian atau exclude.

## 5. Characters & codex

- 12 karakter: 1 LOCKED (Heri), 10 PROPOSED, 1 OPEN. Portrait null 8/12,
  chibi null 8/12, sprite null 3/12. Validator memastikan path non-null
  benar-benar ada — tidak ada path karangan. Kejujuran status ini bagus dan
  sesuai aturan PROPOSED ≠ LOCKED.
- 47 entri codex: monster 11, region 10, party 8, bos 7, jenderal 7,
  istana 4; 46 PROPOSED + 1 OPEN; 38/47 tanpa `character_id`. Sebagai
  indeks metadata ini berguna; sebagai konten tampil ini belum ada (lihat
  3b). Jangan tampilkan ke pemain sebelum nama/desc ditulis dan statusnya
  diputuskan pengguna.

## 6. Tujuh kategori gate biasa — relevansi perubahan ini

Loader belum ada, jadi tidak ada kategori yang berubah di layar. Skor game
sebelumnya tidak diulang/dikarang di sini.

| Kategori | Dampak perubahan data ini |
|---|---|
| UI teks | Belum ada di layar. Potensi: locale id/en 541 kunci siap jadi sumber teks UI, tetapi 186 kunci rujukan data belum resolve (Bagian 3) |
| Art | Aset natal baru dinilai 86 sebagai set dekorasi (Bagian 4); belum tampil di game |
| Gameplay | Tidak berubah; stages/enemies/skills/events/packages adalah ekstraksi metadata dari angka yang sudah berjalan, balance tidak disentuh |
| Tutorial/cutscene | Tidak berubah; kunci intro (82) dan stage intro/outro/tutorial sudah ada di locale untuk dipakai loader nanti |
| Feedback & juice | Tidak berubah |
| HUD | Tidak berubah; kunci `hud.*` (17) sudah tersedia di locale |
| Store | Tidak berubah; aset natal belum masuk store asset, dan ~91 KiB-nya ikut terkemas ke APK (Bagian 4.5) |

## 7. Syarat lolos gate lapisan data (urutan termurah dulu)

1. Samakan konvensi kunci: rename 53 kunci sisi data ke konvensi locale
   (`.label`, `stage.N.title`, bertitik) + perbarui pola di validator.
2. Tambah validator locale/tema + cek keberadaan semua `*_key` di id dan en;
   gate tidak boleh hijau selama ada kunci tak resolve yang tidak ditandai
   eksplisit sebagai belum-ditulis.
3. Tulis 25 nama enemy + 2 nama tema ke locale id/en (murah, `name_id` sudah
   ada). Characters/codex (106 kunci) boleh menyusul sebagai pekerjaan
   konten PROPOSED, dengan penanda eksplisit.
4. Hubungkan `assets/themes/natal/` ke `natal.json` (`overrides` atau field
   dekorasi), samakan palet README↔JSON, putuskan exclude vs wire untuk APK.
5. Baru setelah 1–4: loader di `scripts/*.gd` (di luar cakupan QC ini) dan
   QC visual ulang di layar sungguhan — skor kategori UI teks/Art/HUD baru
   boleh dinilai dari tampilan, bukan dari file.

Verifikasi QC ini: ketiga validator dijalankan langsung; cek silang kunci,
placeholder, duplikat, skema tema, dan dimensi/alpha PNG dihitung dengan
skrip Python ad-hoc dari file aslinya; preview natal dilihat visual. Tidak
ada `scripts/*.gd` yang diubah.

---

## 8. QC ulang setelah perbaikan §7 (2026-12-26, Fufufafa)

Urutan §7 dikerjakan semua: rename 53 kunci sisi data, validator locale
baru, 133 kunci hilang ditulis id+en, aset natal ter-wire, loader
`scripts/metadata.gd` terintegrasi ke menu + Pengaturan. QC ulang ini
memverifikasi sendiri, bukan mengulang klaim.

**Status: Implemented & Verified untuk lapisan data + menu/Pengaturan.
Gate lapisan data: LOLOS — 88/100 (≥85, tidak ada kategori <75).**
Integrasi teks menyeluruh ke seluruh layar: Partially Implemented
(lihat sisa di bawah); skor ini bukan skor game dan bukan klaim
"game sudah dwibahasa penuh".

| Aspek (sama seperti QC awal) | Dulu | Sekarang | Dasar |
|---|---|---|---|
| Konsistensi internal locale id↔en | 95 | 95 | 675 = 675 kunci, himpunan identik, placeholder cocok semua, satu-satunya nilai kosong tetap `event.none.desc` (disengaja) |
| Cek silang kunci data → locale | 10 | 92 | 201/201 `*_key` resolve di id DAN en; nol kunci konvensi lama tersisa. Minus: 25 kunci enemy tetap underscore (`enemy_slime`, dst.) di tengah konvensi bertitik, dan `event.none.desc` kosong akan dikembalikan loader sebagai kunci mentah bila dipanggil |
| Skema & validator | 60 | 90 | 4 validator hijau; `validate_locales.py` mengecek duplikat, himpunan kunci, placeholder, keberadaan semua `*_key`, skema tema identik, hex, aset dirujuk ada. Uji negatif QC: kunci dihapus + placeholder dirusak di salinan /tmp → exit 1 dengan pesan tepat. Minus: kunci `L("...")` di kode belum dicek validator (QC cek manual: 45 call site, semua resolve) |
| Data tema (medieval+natal) | 85 | 87 | `name_key` resolve (`theme.medieval.name`/`theme.natal.name`), `natal.json` overrides memuat 12/12 aset natal, hex palet README kini sama dengan JSON. Minus: `music_variant: "natal"` tetap tanpa file (fallback terdokumentasi), palet tema baru dipakai 3 warna tombol, dekorasi yang benar-benar digambar 4 dari 12 aset |
| Aset tema natal (visual) | 86 | 86 | Kini tampil nyata di menu (preview di bawah). Minus: pohon Natal menimpa tepi tombol kiri bawah, dan PNG belum diregenerasi ke palet JSON — yang disamakan baru teks README, pikselnya masih palet lama yang sekeluarga |
| Characters + codex | 75 | 82 | 12 nama char + 94 kunci codex kini ada id+en; nama char generik (Wanita Desa/Village Woman, dst.) menghormati status PROPOSED, tidak mengarang nama proper; desc codex 124–226 karakter, sampel en natural, nol kata Indonesia bocor di en kunci baru. Minus: portrait/chibi null 8/12 tidak berubah, layar codex belum ada, status tetap PROPOSED |
| Stages/enemies/events/packages/skills | 85 | 89 | Rename konvensi tuntas, 25 nama enemy ditulis id+en. Minus: 13 WARN scale null tetap, id internal `wolf/wizard/guard` vs `serigala/penyihir/kesatria_hitam` tetap tidak seragam |

Rata-rata aspek ≈ 88,7; skor akhir **88** (dibulatkan ke bawah karena
cakupan runtime masih sempit, lihat sisa). Kenaikan dari 62 terutama
karena syarat integrasi yang dulu gagal total (cek silang 10 → 92)
sekarang terpenuhi dan terbukti di layar.

### Bukti yang dijalankan QC sendiri

```
tools/validate_locales.py  → locale id=675 en=675; *_key dirujuk=201,
  resolve=201, hilang id=0 en=0; tema=2; VALID (exit 0)
tools/validate_metadata.py → OK: 12 karakter, 47 codex (exit 0)
tools/validate_skills.py   → VALID 15 node (exit 0)
tools/validate_stages.py   → VALID, 13 WARN scale null (exit 0)
smoke headless             → pass=273 fail=1 dari 274 (exit 1)
```

Smoke **bukan** 274/274 pada saat QC ini: satu FAIL
`aset intro termuat (6 bg + 4 portrait)` karena loader intro konkuren
kini memuat 11 aset (7 bg termasuk `ch8_gerbang_desa` + 4 portrait)
sementara tes masih mengharap 10 — basi terhadap kerja intro, bukan
regresi metadata. Ketujuh cek metadata di smoke PASS semua (default
id/medieval, switch en + placeholder, fallback kunci mentah, kunci
skill/codex/tema resolve en, switch natal + dekorasi ≥12, bahasa/tema
tak dikenal fallback, normalisasi save rusak). Angka 274/274 hanya
boleh diklaim lagi setelah ekspektasi tes intro diperbarui dan smoke
dijalankan ulang hijau.

### Preview visual (diperiksa full-size)

- `previews/preview-metadata-menu_en.png`: menu Inggris utuh — tagline,
  Coins/Lv/Stage, PLAY — Stage 7, judul stage "The Jar from the Pine
  Forest", semua tombol, Daily Order, footer. Nol kunci mentah, nol
  teks tembus panel. **Satu sisa terlihat: subjudul tetap
  "ANTAR PAKET!"** karena hardcoded di `main.gd` padahal
  `game.subtitle` en = "DELIVER THE PACKAGE!" sudah ada dan belum
  dipakai.
- `previews/preview-metadata-menu_natal.png`: dekorasi natal tampil —
  untaian lampu di atas, topi Santa kanan atas, pohon Natal kiri bawah,
  salju tepi di bawah; teks menu Indonesia utuh. Pohon menimpa tepi
  tombol "Cerita Awal" (teks tetap terbaca); tombol tetap ungu/teal
  medieval, jadi tema natal saat ini dekorasi + sedikit palet, bukan
  reskin penuh.
- `previews/preview-metadata-settings_en.png`: Pengaturan Inggris utuh
  termasuk baris Language = English dan Theme = Medieval; label dan
  tombol tidak bertabrakan, about + Delete + Back rapi.

### Sisa jujur (tidak menghalangi gate data, menghalangi klaim dwibahasa penuh)

1. Teks di luar menu/Pengaturan belum lewat locale: hanya 45 call site
   `L()` (~65 dari 675 kunci terpakai runtime). Gameplay/HUD, intro,
   Cara Main, shop, skill tree, result, draft masih string Indonesia
   hardcoded walau kunci locale-nya sudah tersedia. Pemain memilih
   English akan tetap bertemu teks Indonesia di layar-layar itu.
2. Subjudul menu hardcoded (di atas) — perbaikan satu baris.
3. Codex: teks lengkap, tetapi belum ada layar codex; jangan tampilkan
   sebelum status PROPOSED diputuskan pengguna.
4. Palet PNG natal belum diregenerasi; keselarasan hex saat ini hanya
   di dokumen. Secara visual sekeluarga, bukan identik.
5. Dekorasi natal baru digambar di menu + layar panel (how/shop/tree/
   settings), 4 dari 12 aset; gameplay belum bertema natal.
6. APK di `builds/` dibangun sebelum edit final metadata hari ini
   (isi JSON + aset natal terbukti ikut terkemas, tetapi loader final
   belum) — rebuild sebelum mengklaim APK memuat integrasi ini.
7. `MetaData.t()` memperlakukan nilai kosong sah (`event.none.desc`)
   sebagai kunci hilang dan mengembalikan kunci mentah; perbaiki
   sebelum event itu ditampilkan lewat loader.

Verifikasi QC ulang: 4 validator + uji negatif validator + smoke
dijalankan langsung; cek silang kunci, konvensi lama, kunci `L()`,
sampel terjemahan baru, dan isi APK dihitung dari file asli; 3 preview
dilihat visual full-size. Tidak ada kode game yang diubah QC.
