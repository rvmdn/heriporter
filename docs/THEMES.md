# Tema Musiman (metadata)

Tema adalah **data, bukan kode**: menambah tema musiman = menambah satu
file JSON di `data/themes/`. Gameplay tidak berubah; tema hanya mengganti
palet, dekorasi prosedural, varian musik, dan (opsional) direktori aset.

Status: file tema **Implemented & Verified** (JSON valid, skema konsisten).
Loader di `scripts/*.gd` **belum terintegrasi** — itu tugas Ganjar; sampai
loader ada, file ini belum berpengaruh ke tampilan game.

## File yang ada

| File | Isi |
|---|---|
| `data/themes/medieval.json` | Tema default sekarang. Palet disalin persis dari konstanta `C_*` di `scripts/main.gd` (teal `#14807A`, amber-oranye `#E08029`, ungu `#572E75`, emas `#D4A140`/`#FFD973`, krem `#F7EDD9`, kayu `#291A12`), dekorasi yang sudah berjalan (kunang-kunang/daun emas, bara di boss, god rays, vignette, rune lajur), musik `default`, aset `ui_v9` + `bg_v8`. |
| `data/themes/natal.json` | Contoh tema musiman ringan: merah `#C0392B`–hijau `#1E6B45`–emas–salju `#FFFFFF`. Tanpa aset baru besar: partikel salju prosedural, lampu string warna-warni, snow caps (overlay putih alpha 0,20), tint dingin `#EAF2FF` di atas aset yang sama, prop lampion yang sudah ada. |

## Skema (semua tema wajib kunci yang sama persis)

```json
{
  "id": "natal",
  "name_key": "theme_natal",
  "palette": { "ink": "#1E2420", "paper": "#FFFFFF", "cream": "#FFF6E8",
    "primary": "#…", "primary_mid": "#…", "primary_dark": "#…", "primary_light": "#…",
    "accent": "#…", "accent_strong": "#…", "accent_dark": "#…",
    "secondary": "#…", "secondary_blue": "#…", "secondary_light": "#…",
    "gold": "#…", "gold_light": "#…",
    "wood": "#…", "wood_light": "#…", "brown": "#…" },
  "decoration": {
    "particles": { "type": "snow", "motion": "fall_down", "color": "#FFFFFF",
      "boss_color": "#FFE9C9", "count_quality_low": 16, "count_quality_high": 32 },
    "god_rays": { "enabled": false, "color": "#EAF2FF", "alphas": [0.05, 0.04, 0.03] },
    "vignette": { "enabled": true, "top_color": "#10233B", "top_alpha": 0.18,
      "bottom_color": "#0E1E33", "bottom_alpha": 0.24 },
    "lane_rune": { "enabled": true, "color": "#FFD973" },
    "string_lights": { "enabled": true, "colors": ["#C0392B", "#FFD973", "#2E7D52", "#7FB3E0"] },
    "ground_overlay": { "type": "snow_caps", "color": "#FFFFFF", "alpha": 0.20 },
    "props": ["isekai_lantern"]
  },
  "music_variant": "natal",
  "assets": { "ui_dir": "res://assets/ui_v9", "bg_dir": "res://assets/bg_v8",
    "tint": "#EAF2FF", "overrides": {} }
}
```

Aturan skema:

- Semua warna hex `#RRGGBB`. Peran palet semantik (`primary`/`accent`/
  `secondary`), bukan nama warna — tema baru mengisi peran yang sama.
  Pemetaan ke konstanta lama: `primary`=`C_GREEN`, `accent`=`C_AMBER`,
  `accent_strong`=`C_RED`, `secondary`=`C_PURPLE`, `secondary_blue`=`C_BLUE`.
- `name_key` adalah kunci lokalisasi masa depan; game belum punya sistem
  lokalisasi, jadi loader menampilkan fallback dari `id` sampai ada.
- `music_variant`: loader mencoba `music_<state>_<variant>.wav`
  (`menu`/`isekai`/`boss`), lalu **fallback** ke `music_<state>.wav`.
  `medieval` memakai `"default"` (file yang sudah ada). `natal` memakai
  `"natal"` dan file-nya belum ada, jadi otomatis fallback — tema tetap
  jalan tanpa aset musik baru; tambahkan file-nya kapan pun untuk
  mengaktifkan varian.
- `assets` opsional secara isi: `ui_dir`/`bg_dir` boleh menunjuk direktori
  yang sama dengan default, `tint` adalah modulate di atasnya, dan
  `overrides` memetakan nama aset → path pengganti per aset. Tema ringan
  cukup tint + dekorasi prosedural, tanpa aset baru.
- `decoration.particles.type`/`motion` dan `ground_overlay.type` adalah
  enum string untuk loader (`fireflies_gold_leaves`/`float_up`,
  `snow`/`fall_down`, `none`, `snow_caps`). Nilai baru butuh dukungan
  loader; nilai yang sudah ada cukup file JSON.
- Jumlah partikel tetap mengikuti setting quality yang ada
  (`count_quality_low`/`high`), bukan memaksa beban baru di HP bawah.

## Cara menambah tema baru

1. Salin `data/themes/medieval.json` menjadi `data/themes/<id>.json`.
2. Ganti `id`, `name_key`, palet, dan dekorasi. Jangan menambah/menghapus
   kunci — skema harus identik antar-tema.
3. Musik: isi `music_variant`, atau biarkan `"default"`. File varian
   opsional (fallback otomatis, lihat di atas).
4. Aset: biarkan menunjuk direktori default + `tint`, kecuali memang ada
   aset pengganti; isi `overrides` hanya untuk aset yang diganti.
5. Validasi: `python3 -m json.tool data/themes/<id>.json` harus bersih,
   lalu bandingkan kunci terhadap `medieval.json` (harus sama persis).
6. Selesai — tidak ada perubahan gameplay dan tidak perlu menyentuh
   `scripts/*.gd` selama loader sudah mendukung nilai enum yang dipakai.
