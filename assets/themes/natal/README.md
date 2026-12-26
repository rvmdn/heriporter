# Aset dekorasi tema Natal (contoh)

Dibuat Bahlul (menyambi video/aset) 2026-12-26. Programatis PIL
(`tools/make_tema_natal.py`, supersample 4x, kuantisasi palet 192 warna),
transparan, satu palet merah `#C0392B` – hijau `#1E6B45` – emas
`#D4A140` + krem salju/bulu `#FFF6E8` (selaras `data/themes/natal.json`).
Total 12 PNG = 93.624 B (91,4 KiB).

| File | Ukuran | Pakai |
|---|---|---|
| `kepingan_salju.png` | 128x128 | partikel salju / dekor sudut |
| `kepingan_salju_kecil.png` | 64x64 | partikel salju ringan |
| `untaian_lampu.png` | 512x128 | lampu gantung tepi atas, tileable horizontal |
| `salju_tepi.png` | 512x96 | salju + es di tepi atas panel, tileable horizontal |
| `topi_santa.png` | 128x128 | overlay ikon/portrait |
| `pohon_natal.png` | 128x128 | dekor menu/panel |
| `bintang_emas.png` | 128x128 | puncak pohon / partikel kilau |
| `lonceng_emas.png` | 128x128 | dekor panel |
| `karangan_daun.png` | 128x128 | dekor pintu/panel |
| `kado_natal.png` | 128x128 | ikon hadiah/event |
| `kaus_kaki_natal.png` | 128x128 | dekor panel |
| `permen_tongkat.png` | 128x128 | dekor panel |

Status: **Implemented but Not Verified di dalam game** — aset + preview
(`previews/preview-tema-natal-aset.png`) terverifikasi visual, dan
ke-12 PNG sudah ter-wire ke `data/themes/natal.json`
`assets.overrides` (path `res://assets/themes/natal/*.png`, dicek
`tools/validate_locales.py`), tetapi belum dibaca `scripts/*.gd`
(loader tema = tugas terpisah, lihat `docs/THEMES.md`). Karena sudah
ter-wire, `assets/themes/` sengaja ikut terkemas ke APK (~91 KiB);
jangan tambahkan ke `exclude_filter` di `export_presets.cfg` selama
tema natal direncanakan rilis. Catatan palet: hex di atas disamakan
dengan `natal.json` (accent/primary/gold/cream); piksel PNG yang ada
digenerate dengan palet lama yang sekeluarga dan belum diregenerasi.
Regenerasi: `python3 tools/make_tema_natal.py` (menulis ulang PNG +
preview; file `.import` tidak ditimpa).
