# Rencana Integrasi Sprite v5 — Heri Porter v0.5.0

Status dokumen: **rencana yang sudah dieksekusi** (2026-12-25 WIB).
Rencana ditulis saat `assets/sprites_v5/` belum ada; sprite ternyata
lengkap (20 file kontrak) pada hari yang sama, lalu integrasi penuh
dilakukan mengikuti rencana ini. Hasil terverifikasi: smoke test
**92/92**, screenshot 11 layar + strip Heri/boss/obstacle dari render
Xvfb nyata, fallback per aktor teruji manual (satu frame dihilangkan →
Heri kembali ke rig lama, aktor lain tetap v5), ikon 512 + feature
graphic diperbarui dari sprite v5. APK/AAB v0.5.0 **belum dibangun**
(menunggu QC/koordinator).

Deviasi dari rencana saat eksekusi:
- Canvas v5 tingginya konsisten per grup (Heri 528, boss 784,
  obstacle/merpati 400, ikon 272) tetapi lebarnya trimmed per pose;
  normalisasi tinggi tampil (§3) terbukti cukup, anchor tidak melompat
  berarti pada strip.
- `heri_motor.png` tampak samping (bukan belakang 3/4): terintegrasi
  apa adanya, laser dikalibrasi box→jidat; keputusan art untuk QC.
- Slime target tinggi 120 px (bukan 142) agar frame squash lebar tidak
  menelan lajur sebelah; `half_h` tabrakan tidak berubah.
- `ui_sprite()` harus mengatur `expand_mode`/`custom_minimum_size`
  sebelum ukuran, kalau tidak ikon v5 besar memaksa TextureRect
  membesar dan menimpa teks shop (ditemukan dari screenshot, diperbaiki).
- Arah flip merpati dibalik (sprite v5 menghadap kiri).
- Filter ekspor §10 **tidak** diterapkan (keputusan koordinator);
  `_contact_sheet.png`/`_report.json` art agent masih di
  `assets/sprites_v5/` dan akan ikut terpaket bila tidak dikeluarkan.

Prinsip yang dijaga dari v0.4.0 (gate 85,9):

- Gameplay, pacing, damage, spawn, stamina, bintang, dan ekonomi tidak berubah.
  Yang berubah hanya sumber tekstur + cara pose dihitung.
- Padding teks siklus 2 tidak disentuh: tidak ada rect label/panel/tombol yang
  digeser. Sprite baru menyesuaikan diri ke kotak lama, bukan sebaliknya.
- Satu scene, satu script. Tidak ada node `AnimatedSprite2D`/`AnimationPlayer`
  baru; frame diganti manual pada `Sprite2D` yang sudah ada polanya, supaya
  timing tetap mengikuti `anim_phase` yang sudah terikat kecepatan game.

---

## 1. Keputusan arsitektur: pertahankan antarmuka "rig dict"

Seluruh pemanggil saat ini berbicara lewat dictionary rig:
`{root, parts, kind, tex, base_scale, base_pos, phase_off}` yang dibuat
`make_rig()` (`main.gd:349-382`) dan di-pose `pose_rig()` (`main.gd:415-508`)
/ `pose_boss()` (`main.gd:527-558`). Pemanggilnya tersebar:

| Pemanggil | Baris |
|---|---|
| `_start()` — boss + player | 984-997 |
| `show_menu()` — idle rig | 739-740 |
| `_show_story_step()` — status/ending/isekai/shot | 1957, 1987, 1990, 1993 |
| `_process()` — pose idle tiap frame | 1256-1257 |
| `_update_game()` — pose run tiap frame | 1385-1394 |
| `_setup_screenshot()` — pose staging | 2360, 2396, 2423-2424, 2450-2451, 2469-2471 |
| `clear_screen()` — reset `player_rig`/`boss_rig`/`idle_rigs` | 575-579 |

Keputusan: **jangan ubah pemanggil**. `make_rig()` tetap menerima
`kind ∈ {heri_porter, heri_motor, demon_king}`, `pos`, `scale_v`, `face_front`,
tetapi bila sprite v5 untuk kind itu lengkap, ia membangun aktor satu sprite:

```gdscript
{"root": root, "parts": {"body": spr}, "kind": kind,
 "tex": {"body": "<nama frame aktif>"}, "base_scale": <skala ternormalisasi>,
 "base_pos": pos, "phase_off": randf() * TAU, "v5": true}
```

`pose_rig()` dan `pose_boss()` mendapat cabang `if rig.get("v5", false)` di
awal yang menghitung frame + transformasi, lalu `return`. Jalur rig prosedural
lama tetap utuh di bawahnya sebagai fallback (§4). Dengan cara ini diff
terkonsentrasi di 4 fungsi (`_load_assets`, `make_rig`, `pose_rig`,
`pose_boss`) + titik-titik tekstur tunggal (§6–§8), dan risiko regresi
gameplay/padding mendekati nol.

Konsekuensi yang harus disadari (trade-off nyata, bukan detail):

1. **Varian visual upgrade hilang.** Rig lama memilih
   `heri_pack_lv0..4`, `heri_cloak_lv0..4`, `heri_leg_*_lv0..4`, dan paket atas
   per tipe (`_rig_specs`, `main.gd:307-346`). Kontrak v5 tidak punya varian
   itu, jadi tas/sepatu/jubah tidak lagi berubah tampilan di badan Heri.
   Efek gameplay-nya (kapasitas, stamina, reduksi damage) tidak berubah, dan
   level tetap terbaca di shop (pips `●○`, `main.gd:889-890`). Jangan menempel
   overlay bagian lama di atas sprite v5 — gaya gambarnya akan bertabrakan.
   Bila varian visual mau dipertahankan, itu permintaan aset baru ke art agent,
   bukan pekerjaan kode.
2. **Syal oranye tidak lagi berkibar prosedural** (`_pose_scarf`, 396-412);
   geraknya harus sudah terbakar di frame run/dash. Kode hanya menambah lean
   dan squash badan.
3. **Boss tidak punya sprite telegraph** dan **motor tidak punya box terpisah**;
   keduanya disimulasikan transformasi (§5.3, §5.5).

## 2. Kontrak aset & syarat penerimaan

20 file di `assets/sprites_v5/`:

```
heri_front.png  heri_run_0.png  heri_run_1.png  heri_run_2.png  heri_run_3.png
heri_dash.png   heri_hit.png    heri_motor.png
slime_0.png     slime_1.png     goblin_0.png    goblin_1.png
boss.png        boss_p2.png     boss_hit.png
icon_bag.png    icon_boot.png   icon_cloak.png
pigeon.png      pigeon_fly.png
```

Syarat yang harus diverifikasi sebelum integrasi (bila tidak terpenuhi,
kembalikan ke art agent — jangan diakali di kode):

- **Canvas sama dalam satu grup frame**: `heri_run_0..3` identik ukuran;
  `heri_front/dash/hit` sebaiknya canvas yang sama dengan run;
  `slime_0/1`, `goblin_0/1`, `boss/boss_p2/boss_hit` masing-masing identik.
  Anchor (posisi kaki/baseline terhadap canvas) konsisten antar-frame.
  Canvas yang berbeda antar-frame = karakter melompat tiap pergantian frame;
  normalisasi skala per frame hanya menambal sebagian dan terlihat murah.
- **Alpha transparan bersih**, tanpa latar, tanpa watermark, tepi tidak
  terpotong (syal/tas/box tidak menyentuh tepi canvas kecuali memang desain).
- **Ukuran sumber masuk akal**: target tampil Heri ±243 px tinggi (§3),
  jadi sumber 480–720 px tinggi sudah 2–3× untuk layar padat. Sumber
  1024×1024 per frame × 20 file akan menggelembungkan APK tanpa manfaat
  visual (lihat §10). Bila art agent mengirim lebih besar, downscale saat
  penerimaan, bukan di runtime.
- Arah hadap: run = belakang 3/4 (menghadap menjauhi kamera, sesuai gameplay
  lajur), `heri_front` = depan untuk menu/result/cutscene, motor = belakang
  3/4 searah run, boss/slime/goblin menghadap kamera (turun ke arah pemain).

Setelah file masuk: jalankan import dulu agar `.import` terbentuk,

```bash
GODOT=~/workspace/toolchains/godot-4.8/Godot_v4.8-stable_linux.x86_64
$GODOT --headless --path . --import
```

lalu periksa `assets/sprites_v5/*.png.import` memakai pola yang sama dengan
sprite lama (`compress/mode=0` lossless, `mipmaps/generate=false`; contoh
`assets/sprites/slime.png.import`). Jangan mengubah mode kompresi ke
ETC2/ASTC tanpa QC visual terpisah — itu perubahan kualitas, bukan optimasi
gratis.

## 3. Normalisasi skala: target tinggi, bukan skala buta

Skala lama mengasumsikan canvas lama: Heri 240×320 pada skala 0,76 → tinggi
tampil ±243 px di `PLAYER_Y=952` (`main.gd:11`, `_start` 994-995), bayangan
kontak di `player_node.position + (0,108)` (`_draw` 2183-2186). Boss 420×520
pada 0,62 → ±322 px, `boss_base_y=468` (baris 48), bayangan di +168
(2187-2190), inti di +(0,8) (2192, juga 987-992 dan 1487-1492).

Karena canvas v5 belum diketahui, skala tidak boleh di-hardcode dari asumsi.
`make_rig()` v5 menghitung:

```gdscript
# target_h = tinggi tampil lama: porter 320*0.76=243, motor 320*0.74=237,
# boss 520*0.62=322; menu/story memakai scale_v relatif terhadap itu.
var tex: Texture2D = textures_v5[frame_awal]
var base_scale := (target_h[kind] / float(tex.get_height())) * (scale_v / skala_gameplay[kind])
```

dengan `skala_gameplay = {heri_porter: 0.76, heri_motor: 0.74, demon_king: 0.62}`
sehingga pemanggil menu (1,02), story (0,92–1,08), dan game tetap menghasilkan
proporsi relatif yang sama seperti v0.4.0 tanpa mengubah satu pun call site.

Dua titik kalibrasi yang **wajib** dicek ulang terhadap art final (tidak bisa
diputuskan dari rencana ini):

- **Laser cutscene**: titik laser bergerak (360,545) → (360,364)
  (`_update_shot_cutscene` 2013-2024, awal di 1997-2002) mengasumsikan posisi
  paket/dada/jidat rig motor lama di (360,468) skala 1,08. Ukur fraksi
  dada/jidat pada `heri_motor.png` final, simpan sebagai konstanta, dan
  verifikasi di screenshot `laser`.
- **Inti boss**: offset (0,8) dari pusat boss dipakai ring, arc telegraph,
  dan tujuan proyektil segel (`_update_fx` 1324). Ukur fraksi inti pada
  `boss.png` final; bila bergeser, ubah satu konstanta `BOSS_CORE_OFF` dan
  pakai di keempat titik (989, 1324, 1489, 2192) — sekalian menghilangkan
  duplikasi angka ajaib yang sekarang tersebar.

Bayangan kontak (2180-2190) dan `half_h` tabrakan (§5.4) tidak berubah:
keduanya gameplay/keterbacaan, bukan milik sprite.

## 4. Pemuatan & fallback bila file hilang

Titik ubah: `_load_assets()` (`main.gd:172-208`). Tambahkan setelah loop
sprite lama (192-193):

```gdscript
var textures_v5 := {}        # deklarasi di dekat textures, baris 57
var v5_missing: Array = []   # untuk smoke test + laporan QC

const V5_NAMES := ["heri_front", "heri_run_0", "heri_run_1", "heri_run_2",
    "heri_run_3", "heri_dash", "heri_hit", "heri_motor",
    "slime_0", "slime_1", "goblin_0", "goblin_1",
    "boss", "boss_p2", "boss_hit",
    "icon_bag", "icon_boot", "icon_cloak", "pigeon", "pigeon_fly"]

for n in V5_NAMES:
    var path := "res://assets/sprites_v5/%s.png" % n
    if ResourceLoader.exists(path):
        textures_v5[n] = load(path)
    else:
        v5_missing.append(n)
if not v5_missing.is_empty():
    push_warning("Sprite v5 hilang, fallback v0.4.0: " + ", ".join(v5_missing))
```

`ResourceLoader.exists()` dipakai agar file hilang tidak memuntahkan error
`load()` dan tidak menghasilkan tekstur null yang meledak belakangan di
`sprite()`/`ui_sprite()` (679-696, yang mengindeks `textures[...]` langsung).

Granularitas fallback: **per aktor, semua-atau-tidak sama sekali.** Mencampur
frame v5 dengan bagian rig lama dalam satu karakter terlihat rusak; fallback
sebagian hanya masuk akal untuk ikon shop.

| Grup | Syarat v5 aktif | Fallback v0.4.0 |
|---|---|---|
| Heri isekai | `heri_run_0..3` + `heri_dash` + `heri_hit` + `heri_front` | rig `heri_porter` (`_rig_specs` 312-329) |
| Motor | `heri_motor` (+ `heri_front` untuk menu pra-isekai tidak wajib) | rig `heri_motor` (330-340) |
| Boss | `boss` + `boss_p2` + `boss_hit` | rig `demon_king` (341-346) + kepala p1/p2 |
| Slime | `slime_0` + `slime_1` | `slime.png` + squash lama |
| Goblin | `goblin_0` + `goblin_1` | `goblin.png` + bob lama |
| Ikon shop | per ikon | `package_reguler` / `boot` / `cloak` |
| Merpati | per sprite | `pigeon` / `pigeon_fly` lama |

Helper kecil `func _v5_ok(names: Array) -> bool` memeriksa grup; `make_rig()`,
`spawn_obstacle()`, `show_shop()`, dan `_show_story_step()` memakainya.
Helper tekstur untuk titik tunggal: `func _tex_v5_or(name, fallback_name)`
mengembalikan `textures_v5[name]` atau `textures[fallback_name]`, dipakai
`sprite()`/`ui_sprite()` varian baru atau langsung di call site (§6–§8).
Jangan mengubah tanda tangan `sprite()`/`ui_sprite()` yang dipakai di mana-mana;
tambah parameter opsional atau fungsi saudara `sprite_v5()`/`ui_sprite_v5()`.

Catatan jujur: fallback mempertahankan seluruh aset rig lama di dalam build
(±705 KB PNG sumber untuk bagian Heri/demon/slime/goblin/merpati/ikon lama).
Itu harga asuransi selama masa transisi; keputusan membuangnya dari ekspor
ada di §10, setelah v5 lolos QC.

## 5. Pose per aktor

`anim_phase` sudah benar dan tidak diubah: maju sebesar
`delta * move_speed * 0.55` (`_update_game` 1373-1383), dengan `move_speed`
dari `stage.speed` (16–22), ×0,92 bila overweight, ×0,55 saat `slow_timer`,
×1,55 saat dash, dan khusus boss `13 + |jarak lajur|*0,05`. Jadi frame run
otomatis mengikuti kecepatan game termasuk dash/slow — tidak perlu timer
frame terpisah, dan tidak boleh ada (timer terpisah akan drift dari gerak
dunia). Satu siklus penuh `anim_phase` = 2π ≈ 0,52–0,71 dtk pada kecepatan
normal; 4 frame per siklus = tiap frame tampil 0,13–0,18 dtk (±6–8 fps),
wajar untuk run cycle 4 frame gaya kartun.

### 5.1 Heri isekai — run 4 frame + lean + dash + hit

Titik ubah: cabang v5 di `pose_rig()` menggantikan blok `heri_porter`
425-481 untuk aktor v5. Pemanggil tetap `_update_game` 1387:
`pose_rig(player_rig, "run", anim_phase, lean, hit_react, dash_timer > 0)`,
dengan `lean` dari `update_lean()` (511-516, target ±0,22 rad) dan
`hit_react` diset 1,0 di `apply_collision` (1697), meluruh 2,6/dtk (1371).

```gdscript
var body := _part(rig, "body")
var frame_name: String
if hit > 0.25:
    frame_name = "heri_hit"
elif dash:
    frame_name = "heri_dash"
else:
    frame_name = "heri_run_%d" % (int(floor(phase / (TAU / 4.0))) % 4)
_set_frame(rig, frame_name)   # ganti tekstur hanya bila berubah; catat di rig["tex"]["body"]
var bob := -absf(cos(phase)) * 7.0            # sama seperti rig lama, 428
root.position = base_pos + Vector2(sin(hit * 34.0) * 9.0 * hit, bob)
root.rotation = lean_v + (0.06 if dash else 0.0)   # condong ke depan saat dash
root.scale = Vector2(base_scale * (1.0 - 0.02 * sin(phase * 2.0)),
    base_scale * (1.0 + 0.025 * sin(phase * 2.0) + (0.05 if dash else 0.0)))
```

- Prioritas frame: **hit > dash > run**. Ambang `hit > 0.25` membuat pose
  hit tampil ±0,29 dtk (dari 1,0 meluruh 2,6/dtk) lalu kembali ke run
  sementara flash masih berjalan — pose tidak menempel terlalu lama.
  Perisai menahan tabrakan menyet `hit_react = 0,35` (1687): pose hit akan
  berkedip sangat singkat; itu disengaja (umpan balik tetap ada) — bila QC
  merasa mengganggu, naikkan ambang ke 0,4, satu angka.
- Flash hit dipertahankan persis: blok `root.modulate` 506-508 tetap jalan
  untuk aktor v5 (jangan di-`return` sebelum blok itu; strukturkan cabang v5
  agar jatuh ke blok flash yang sama). Interaksi dengan invuln-blink dan
  tint perisai di `_update_game` 1390-1394 tidak berubah.
- Lean lane: rotasi root = `lean_v` persis seperti rig lama (430). Frame
  belakang 3/4 tidak di-flip per arah lajur — flip akan membalik tas/syal
  dan terlihat seperti karakter berputar; lean ±0,22 rad sudah cukup terbaca.
- Ghost trail dash (`_update_game` 1395-1405) sekarang memakai komposit lama
  `heri_porter` skala 0,76 offset y+20. Ganti teksturnya ke frame aktif aktor
  (`textures_v5[rig["tex"]["body"]]`, praktisnya `heri_dash`) dan skalanya ke
  `base_scale` aktor, offset disesuaikan anchor final. Fallback: perilaku lama.
- Idle (menu/story, mode selain `"run"`): `heri_front` dengan napas
  `root.position.y += sin(t*2.1)*2`, `scale.y *= 1 + sin(t*2.1)*0.015`,
  rotasi ±0,012 — meniru idle lama 467-481 tanpa bagian tubuh. Dipanggil
  `_process` 1256-1257 untuk semua `idle_rigs`.

### 5.2 Motor dunia nyata — sprite tunggal + transformasi

Titik ubah: cabang v5 menggantikan blok `heri_motor` 482-505. Pertahankan
getaran dan bob lama, simulasikan box sway pada seluruh sprite:

```gdscript
var vib := sin(t * 38.0) * (1.3 if mode == "run" else 0.7)     # 483, tetap
var bob2 := sin(phase * 2.0) * 2.2 if mode == "run" else sin(t * 2.0) * 1.5
root.position = base_pos + Vector2(
    sin(hit * 34.0) * 9.0 * hit + sin(phase - 0.6) * 2.0,      # sway lateral pengganti box
    vib + bob2)
root.rotation = lean_v + sin(phase - 0.6) * 0.02               # lag rotasi pengganti box sway
root.scale = Vector2(base_scale, base_scale * (1.0 + sin(phase * 2.0) * 0.01))
```

- Box tidak bisa bergoyang sendiri pada sprite tunggal; kombinasi sway
  lateral 2 px + lag rotasi 0,02 rad memberi kesan massa di belakang tanpa
  memutar seluruh motor secara kasar. Jangan memakai skew basis transform —
  di `Node2D` itu mungkin, tetapi menggeser anchor dan berinteraksi buruk
  dengan lean; tidak sepadan.
- Polygon tread roda (dibuat 370-381, dianimasikan 499-505) **tidak dibuat**
  untuk aktor v5: posisinya mengasumsikan geometri roda lama dan akan
  melayang di atas art baru. Tetap dibuat untuk fallback rig.
- Flash hit sama seperti §5.1 (506-508). Suara engine tidak berubah.

### 5.3 Boss — breathe/float + telegraph + hit + fase 2

Titik ubah: `pose_boss()` (527-558) cabang v5. Gerak root dipertahankan
persis (534-539): melayang x ±46, y ±11, breathe scale ±1,8%/±2,8%,
tersentak naik `hit*26` dan squash saat kena. Yang berubah hanya pemilihan
tekstur dan pengganti ayunan lengan (542-544) yang tidak ada lagi:

```gdscript
var want := "boss_hit" if hit > 0.25 else ("boss_p2" if boss_phase >= 2 else "boss")
_set_frame(boss_rig, want)
# telegraph tanpa sprite khusus: condong + membesar + tint oranye
root.rotation += tele * 0.05
root.scale *= 1.0 + tele * 0.04
root.modulate = Color(2.2, 1.35, 1.35) if (boss_flash > 0.0 or hit > 0.0) \
    else Color.WHITE.lerp(Color(1.25, 0.85, 0.7), tele)
```

- `tele` dari `boss_telegraph()` (519-524): 0→1 dalam 0,5 dtk sebelum
  fireball spawn. Ring oranye + tanda "!" di `_draw` 2194-2200 tetap menjadi
  penanda utama; tint/scale di atas hanya memperkuat. Jangan menaikkan tint
  lebih jauh — boss harus tetap terbaca sebagai boss, bukan siluet oranye.
- Prioritas tekstur: **hit > fase 2 > base**. `boss_hit_react` diset 1,0 di
  `_seal_impact` (1748), meluruh 2,2/dtk (1372): pose hit tampil ±0,34 dtk.
  Flash `boss_flash=0,35` (1747) dipertahankan; bila sprite `boss_hit` sudah
  sangat ekspresif, QC boleh menurunkan flash ke `Color(1.6,1.15,1.15)` —
  keputusan visual saat screenshot, bukan sekarang.
- Pergantian fase 2 terjadi di `_seal_impact` 1758-1761 (`boss_phase = 2`
  pada HP ≤50); `pose_boss()` dipanggil sesudahnya (1764) sehingga tekstur
  berganti pada frame yang sama. Tidak ada perubahan logika.
- Kepala p1/p2 lama (546-554) hanya untuk fallback.

### 5.4 Slime & goblin — 2 frame + squash/langkah

Titik ubah: `spawn_obstacle()` (1519-1567) memilih tekstur awal dan
`pose_obstacle()` (1578-1605) mengganti frame. Skala dinormalisasi ke tinggi
tampil lama: slime 150×0,95 ≈ 142 px, goblin 200×0,80 = 160 px. Simpan
`base_scale` hasil normalisasi di dict obstacle seperti sekarang (1565-1567)
agar `pose_obstacle` tidak menghitung ulang. `half_h` (1559-1564: goblin 66,
slime default 60) dan logika tabrakan (1629-1633) **tidak diubah** — visual
menyesuaikan hitbox lama, bukan sebaliknya.

```gdscript
"slime":
    var sq := sin(ph * 1.35)                       # ph = time_alive*9 + phase, 1581
    _set_obstacle_frame(o, "slime_0" if sq >= 0.0 else "slime_1")
    node.scale = Vector2(bs * (1.0 + sq * 0.10), bs * (1.0 - sq * 0.10))
    node.position.y -= absf(cos(ph * 1.35)) * 7.0
"goblin":
    _set_obstacle_frame(o, "goblin_0" if sin(ph) >= 0.0 else "goblin_1")
    node.position.y -= absf(sin(ph)) * 9.0
    node.rotation = sin(ph) * 0.05
```

- Frame slime berganti mengikuti tanda squash yang sama, jadi frame
  "gepeng" tampil saat badan memang sedang gepeng — bukan dua ritme yang
  bertengkar. Amplitudo squash diturunkan 0,14 → 0,10 karena frame v5
  diasumsikan sudah membawa squash-nya sendiri; bila ternyata frame netral,
  kembalikan ke 0,14. Ini satu-satunya angka yang menunggu lihat art.
- Goblin: frame berganti tiap setengah siklus langkah, bob dan miring
  dipertahankan (rotasi 0,09 → 0,05 agar tidak dobel dengan pose frame).
- Fase per obstacle sudah acak (`phase: randf()*TAU`, 1567) sehingga kawanan
  slime/goblin tidak bergerak serempak. Pertahankan.
- `_set_obstacle_frame` hanya mengganti `node.texture` bila nama berubah
  (simpan `o["frame"]`), sama seperti `_set_frame` untuk rig — menghindari
  assignment tekstur sia-sia tiap frame di HP kelas bawah.

### 5.5 Yang tidak disentuh di gameplay

`_entity_speed` (1510-1516), spawn pool/pola berpasangan (1520-1530,
1443-1459), `apply_collision` (1681-1714), dash/shield/throw (1192-1251),
boss cycle/fireball/seal (1471-1507, 1717-1765), HUD (1029-1150), input
(2059-2141), background/road/rain (2143-2335) kecuali kalibrasi inti §3.
Bila diff integrasi menyentuh fungsi-fungsi ini, itu tanda rencana dilanggar.

## 6. Menu, result, cutscene

| Layar | Titik sekarang | Perubahan v5 |
|---|---|---|
| Menu hero | `show_menu` 739-740: rig porter/motor `face_front`, (360,428), skala 1,02 | Tanpa ubah call site: `make_rig` v5 memilih `heri_front` (isekai) / `heri_motor` (pra-isekai), idle napas §5.1. Cek dasar sprite tidak menabrak pill di y=606 (741): tinggi tampil ±326 px → dasar ±591, sama seperti lama. |
| Menu versi | label 768: `"v0.4.0 • …"` | `"v0.5.0 • …"` (§9). Satu-satunya teks yang berubah. |
| Result ikon kecil | `_show_result` 1896-1897: `ui_sprite(heri_motor/heri_porter, (360,864), 56×75)` | `ui_sprite_v5("heri_motor" if world=="real" else "heri_front", …, fallback lama)`. Kotak 56×75 tidak berubah (panel 168..924, dasar sprite 901,5 — padding aman). `STRETCH_KEEP_ASPECT_CENTERED` (693) menjaga proporsi. |
| Story status | 1957: rig porter (118,470) 0,92 di samping panel STATUS | `heri_front` idle via `make_rig` yang sama. Pastikan lebar sprite tidak masuk panel x≥232: lebar tampil lama 240×0,92=221 → tepi kanan ±228. Bila canvas v5 lebih lebar relatif terhadap tinggi, kecilkan target lebar di normalisasi untuk pemanggil ini — verifikasi screenshot `transition`. |
| Story ending | 1987-1988: rig porter (250,430) + `seal_package` | `heri_front` idle; segel tidak berubah. |
| Story isekai | 1990: rig porter (360,438) | `heri_front` idle. |
| Story shot 0–1 | 1993: rig motor (360,468) 1,08; merpati di kabel 1994-1996 (`pigeon` skala 0,78 di y=192, flip per sisi) | `heri_motor` idle getar halus; merpati `pigeon` v5 dinormalisasi ke tinggi tampil lama 110×0,78 ≈ 86 px, posisi/flip sama. Kalibrasi laser §3. |
| Story shot 1 laser | 1997-2002 + `_update_shot_cutscene` 2014-2024 | Hanya konstanta titik awal/akhir laser yang mungkin bergeser (§3). Ritme 1,25 dtk, jitter, dan gating tombol 1,35 dtk (`_process` 1278-1281) tidak berubah. |
| Story shot 3 burung | 1964-1978: 6× `pigeon_fly` skala 0,98, flip, `bird_nodes`; gerak 2025-2031 | Tekstur `pigeon_fly` v5, tinggi tampil lama 110×0,98 ≈ 108 px. Tambah kepak semu: `n.scale.y = base * (1 + sin(story_timer*18 + x0)*0.12)` dan bob kecil yang sudah ada. **Jangan** bergantian `pigeon`/`pigeon_fly` sebagai frame kepak — pose bertengger vs terbang akan berkedip aneh. |
| Story shot 4 transisi | 1979-1985 fade + 2032-2033 | Tidak berubah. |

Timing cutscene keseluruhan (`durations` 1287, `_advance_story` 2036-2056,
reset Lv.0) tidak disentuh.

## 7. Shop icons

Titik ubah: `show_shop()` baris 880 dan 886 saja.

```gdscript
var icons := {"tas": "icon_bag", "sepatu": "icon_boot", "jubah": "icon_cloak"}
var icon_fallback := {"tas": "package_reguler", "sepatu": "boot", "jubah": "cloak"}
...
ui_sprite_v5(icons[key], icon_fallback[key], Vector2(140, y + 108), Vector2(130, 130))
```

Kotak 130×130 dan seluruh layout panel (885-910) tetap; ikon v5 yang tidak
persegi akan letterbox oleh `KEEP_ASPECT_CENTERED`, bukan meregang. Karena
varian visual upgrade di badan hilang (§1), ikon shop + pips level adalah
satu-satunya penanda progres visual — pastikan ikon terbaca pada 130 px di
screenshot `shop`, dan tidak tertukar tas/sepatu/jubah.

## 8. Ikon aplikasi & feature graphic

- **Ikon**: generator sekarang `tools/make_assets_redesign.py:804-825`
  (`icon(porter_front)`, komposit rig lama 360×480 di (52,18), paket di
  (336,330), latar teal/merah/aspal) menghasilkan `store/icon-512.png` dan
  `icon.png` 128×128 (dipakai `project.godot` `config/icon`). Buat skrip
  kecil baru `tools/make_icon_v5.py` (jangan ubah generator redesign — ia
  masih sumber fallback) yang memakai komposisi/latar yang sama tetapi
  menempel `assets/sprites_v5/heri_front.png` diskalakan proporsional ke
  tinggi ±460 px, berlabuh dasar di y≈498, dan paket lama tetap (kontrak v5
  tidak punya sprite paket). Ukur bbox alpha `heri_front` agar wajah/syal
  tidak terpotong tepi; verifikasi terbaca pada 128 dan 48 px.
- **Feature graphic**: `tools/make_feature_graphic.py` — fungsi `sprite()`
  membaca `assets/sprites/`; tambah varian path v5 dan ganti dua tempelan:
  boss `demon_king` (400×495 di (612,2)) → `boss.png` diskalakan ke tinggi
  yang sama, Heri `heri_porter` (240×320 di (392,152)) → `heri_front.png`
  proporsional tinggi 320. Ring inti (717,166), segel, fireball, judul, dan
  pill tidak berubah; assert lebar teks yang sudah ada tetap jalan.
  Posisi ring mungkin perlu digeser mengikuti inti boss v5 (§3) — cek visual.
- Keduanya aset store, bukan runtime: tidak masuk APK bila filter ekspor
  §10 diterapkan, dan tidak memblokir smoke test.

## 9. Bump versi 0.5.0 / versionCode 5

Empat titik, tidak lebih:

| File | Titik | Dari → ke |
|---|---|---|
| `project.godot` | `config/version` | `"0.4.0"` → `"0.5.0"` |
| `export_presets.cfg` | preset APK baris 32-33 | `version/code=4`, `version/name="0.4.0"` → `5` / `"0.5.0"` |
| `export_presets.cfg` | preset AAB baris 272-273 | sama |
| `scripts/main.gd` | label menu 768 | `v0.4.0` → `v0.5.0` |

Plus dokumentasi: `README.md` baris 27 (build terakhir) dan 109 (jumlah smoke
check) diperbarui **setelah** smoke hijau, dengan angka hasil nyata.
Jangan build APK/AAB pada tahap integrasi — itu keputusan koordinator/QC
setelah screenshot lolos.

## 10. Dampak ukuran APK

Fakta v0.4.0: APK debug dan AAB debug-signed masing-masing ±30 MB
(`builds/`), `assets/` total 1,7 MB. Jadi ukuran didominasi engine/template
Godot, bukan sprite. Sprite v5 tidak akan mengubah orde besaran, tetapi
tetap harus dikendalikan:

- Tambahan = ukuran terimpor 20 PNG v5. Dengan sumber sesuai §2
  (Heri ±480–720 px tinggi, boss ±700, ikon/merpati ±256), perkiraan kasar
  1,5–4 MB PNG lossless. Bila art mengirim 1024² semua, bisa 6 MB+ —
  downscale saat penerimaan adalah mitigasi utamanya, bukan kompresi runtime.
- Fallback mempertahankan ±705 KB aset lama (§4). Setelah v5 lolos QC dan
  koordinator setuju, aset rig lama yang tidak terpakai bisa dikeluarkan dari
  ekspor; kode fallback tetap ada untuk pengembangan. Urutan ini penting:
  jangan buang fallback sebelum ada bukti v5 lengkap di build.
- Temuan sampingan yang layak diputuskan sekalian: kedua preset ekspor
  memakai `export_filter="all_resources"` dengan `exclude_filter=""`
  (`export_presets.cfg:9-10` dan 249-250), sehingga `screenshots/` +
  `store/` (±2,4 MB PNG) ikut masuk paket — terlihat di salinan
  `android/build/.../assets/screenshots|store`. Menambah
  `exclude_filter="screenshots/*,store/*,tests/*"` pada kedua preset
  menghemat ±2,4 MB dan menutup tambahan sprite v5. Ini perubahan preset di
  luar bump versi: perlu persetujuan koordinator dan verifikasi pola filter
  pada ekspor berikutnya (belum terverifikasi di rencana ini; smoke test dan
  screenshot berjalan dari proyek, bukan dari paket, jadi tidak terdampak).
- Verifikasi akhir ukuran hanya bisa dari build nyata; rencana ini tidak
  mengklaim angka APK v0.5.0.

## 11. Perubahan smoke test

Jalankan seperti sekarang: `$GODOT --headless --path . --script tests/smoke_test.gd`
(81 check v0.4.0). Check gameplay/pacing/padding **tidak diubah**. Yang
diganti hanya check yang mengasumsikan rig prosedural:

| Check lama | Baris | Pengganti v5 |
|---|---|---|
| "siklus lari: kaki terpisah bergantian berayun" (`_part leg_l/leg_r`) | 373-380 | Frame run berganti mengikuti fase: pose pada fase 0, π/2, π, 3π/2 menghasilkan `heri_run_0..3` berurutan di `player_rig["tex"]["body"]`; pose ulang fase sama tidak mengganti tekstur. |
| "redesign: tas/jubah/kaki lv0 + paket reguler di rig" | 418-422 | Aktor v5 aktif: `player_rig["v5"] == true` dan `v5_missing` kosong. |
| "syal oranye berkibar mengikuti fase lari + dash" | 423-430 | Dash memakai `heri_dash`, hit memakai `heri_hit`, prioritas hit > dash; lean rotasi root mengikuti `lean_v`. |
| "upgrade visual bertingkat tampil…" + "paket atas rapuh…" | 464-470 | Dihapus sebagai check visual (fitur memang hilang, §1); ganti check efek gameplay upgrade tetap jalan (kapasitas/stamina/reduksi — sebagian sudah ada di check 112-116) agar penghapusan visual tidak menyembunyikan regresi mekanik. |
| "boss fase 2 memakai kepala mata merah (demon_head_p2)" | 472-478 | `boss_rig["tex"]["body"]`: base `boss` → fase 2 `boss_p2` → `boss_hit_react=1` + `pose_boss()` → `boss_hit` → react 0 kembali `boss_p2`. |

Check baru yang ditambah:

1. **Semua sprite v5 termuat**: `v5_missing.is_empty()` dan
   `textures_v5.size() == 20`; tiap tekstur non-null dan ukuran > 0.
2. **Canvas grup konsisten**: ukuran `heri_run_0..3` identik; begitu pula
   `slime_0/1`, `goblin_0/1`, `boss/boss_p2/boss_hit` (§2 ditegakkan test,
   bukan harapan).
3. **Frame obstacle berganti**: spawn slime+goblin, pose pada dua
   `time_alive` berjarak setengah siklus menghasilkan frame berbeda;
   `half_h` tetap 60/66.
4. **Motor v5**: `start_stage(2)` → `player_rig["tex"]["body"] == "heri_motor"`,
   pose run menggeser posisi y (getaran) tanpa mengubah `base_pos`.
5. **Menu/result/shop/cutscene memakai v5**: `show_menu()` idle rig bertekstur
   `heri_front`; result dunia nyata bertekstur `heri_motor`, isekai
   `heri_front` (periksa `TextureRect.texture` di `ui_layer`); shop tiga ikon
   `icon_bag/boot/cloak`; story shot langkah 3 enam burung bertekstur
   `pigeon_fly`. (Pola inspeksi node mengikuti check padding yang sudah ada,
   mis. 482-556.)
6. **Versi**: `ProjectSettings.get_setting("application/config/version") == "0.5.0"`;
   baca `res://export_presets.cfg` sebagai teks, pastikan tepat dua
   `version/code=5` dan dua `version/name="0.5.0"`, dan tidak ada sisa
   `0.4.0`/`version/code=4`. (File ini terbaca saat menjalankan dari proyek;
   check ini memang untuk CI/dev, bukan runtime build.)
7. **Fallback tidak meledak**: sulit menguji file hilang tanpa memindahkan
   aset; minimal uji unit `_v5_ok()` dengan grup fiktif mengembalikan false
   dan `make_rig` jalur lama tetap menghasilkan bagian-bagian rig. Uji
   pemindahan file sungguhan dilakukan manual sekali saat integrasi
   (rename satu frame → game tetap jalan dengan rig lama + warning), dicatat
   di laporan QC, bukan di smoke permanen.

Target jumlah check sesudah perubahan: 81 − 5 diganti/dihapus + pengganti dan
baru ≈ 88–92. Angka pastinya dilaporkan dari hasil run nyata, bukan dijanjikan
di sini.

## 12. Screenshot & strip animasi

Mekanisme yang ada dipakai ulang penuh: `_setup_screenshot()` (2339-2483) +
`_capture()` (2486-2494), dijalankan per layar:

```bash
for s in menu map real laser birds transition isekai boss result how shop; do
  xvfb-run -a $GODOT --path . --resolution 720x1280 -- \
    --shot=$s --out=$PWD/screenshots/$s.png
done
```

Penyesuaian staging yang diperlukan (di dalam `_setup_screenshot`, bukan
gameplay):

- `real` (2346-2360): `anim_phase=1.1`, lean 0,10 — motor v5 + getaran;
  pastikan tidak ada tread polygon melayang.
- `isekai` (2378-2396): pilih `anim_phase` yang mendarat di frame run paling
  terbaca (mis. awal frame 1: `phase = TAU/4 + 0.2`), lean −0,12; slime/goblin
  staging sudah zigzag — pastikan frame keduanya bukan pose transisi aneh
  (atur `phase` obstacle 2389 bila perlu).
- `boss` (2397-2425): tetap inti terbuka; boss v5 + ring harus sejajar (§3).
- `laser`/`birds`/`transition` (2361-2377): verifikasi kalibrasi laser,
  merpati v5 di kabel/beterbangan, `heri_front` tidak masuk panel STATUS.
- `menu`/`result`/`shop`: hero front, ikon result, ikon shop terbaca;
  label versi v0.5.0 di menu.

Strip animasi: `tools/make_anim_strips.py` sudah merender frame Godot nyata
via mode `animheri<i>`/`animboss<i>` (2441-2480) lalu memotong/menyusun.
Perubahan:

- Heri: 6 panel = `heri_run_0..3` + dash + hit. Mode `animheri0..3` menyet
  `anim_phase = i * TAU/4 + 0.2`; `animheri4` pose dengan `dash=true`,
  `animheri5` pose dengan `hit=0.9`. Label strip diperbarui
  ("run 0–3 / dash / hit"), crop (160,800)-(560,1095) dicek ulang terhadap
  tinggi sprite final. Judul tidak lagi menyebut syal prosedural.
- Boss: 6 panel = idle fase 1, idle (fase gerak lain), telegraph
  (`spawn_timer=0.12`, pola 2464-2465), hit (`boss_hit_react=0.85`, 2466-2468),
  fase 2 idle, fase 2 telegraph. Perlu cabang `boss_phase=2` untuk idx 4–5
  di staging `animboss`. Label diperbarui.
- Baru (opsional tapi dianjurkan): strip obstacle 4 panel slime+goblin dua
  frame, mode `animobs<i>` meniru staging `isekai` dengan `time_alive`
  berjarak setengah siklus. Tanpa ini, pergantian frame obstacle hanya
  terbukti dari smoke test, tidak terlihat mata QC.

Semua screenshot/strip adalah render nyata Xvfb, bukan mockup — standar yang
sama dengan v0.4.0. File `.import` screenshot yang ikut ter-generate tidak
masalah; yang penting PNG-nya hasil run sesudah integrasi.

## 13. Urutan eksekusi saat sprite lengkap

1. Verifikasi kontrak §2 (daftar file, canvas grup, alpha, ukuran sumber).
   Kurang/tidak konsisten → berhenti, laporkan ke art agent/koordinator.
2. `$GODOT --headless --path . --import`; periksa `.import` v5.
3. Implementasi §4–§7 (loader/fallback, cabang pose, titik tunggal).
4. Bump versi §9.
5. Perbarui smoke test §11; jalankan sampai hijau. Uji fallback manual sekali.
6. Screenshot 11 layar + strip §12; inspeksi visual tiap file (anchor, laser,
   inti boss, panel STATUS, pill menu, ikon shop).
7. Ikon + feature graphic §8; inspeksi 512/128/48 px dan 1024×500.
8. Perbarui README (versi, jumlah check nyata) dan laporan QC.
9. Berhenti. **Tidak build APK/AAB** sebelum koordinator/QC menyetujui
   screenshot dan memutuskan soal filter ekspor §10.

Risiko terbesar bukan kode, melainkan anchor/canvas art yang tidak konsisten
antar-frame dan posisi inti boss/jidat motor yang bergeser dari asumsi lama.
Keduanya terdeteksi di langkah 1 dan 6 — sebelum ada build yang terlanjur
dibuat.
