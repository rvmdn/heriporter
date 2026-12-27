# Paket Aset untuk Claude — Heri Porter: Kang Paket

Keputusan Guren 2026-12-27: Claude menangani aset, Wowo/tim menangani gameplay.

## Isi repo
- `assets/` sprite game, CG cutscene, background, UI, skeleton part, chibi karakter/monster.
- `concepts/` portrait, chibi, peta, sheet desain, referensi karakter.
- `references/` referensi sprite.
- `previews/` bukti render versi (terbaru `previews/v01312/`).
- `store-assets/` ikon, feature graphic, screenshot Play.
- `docs/CHARACTER-DESIGN-LOCK.md` acuan wajib wajah/rambut/kostum/palet per karakter.
- `data/characters.json`, `data/skins.json`, `data/equipment.json` metadata aset.

## Yang perlu diperbaiki/didesain Claude
1. Desa Embun: rumput, semak, pohon, rumah, gerbang masih placeholder prosedural — perlu sprite tile/prop final skala kecil (karakter desa kini ~0,19, muat banyak NPC).
2. Sprite NPC desa variasi (pedagang, petani, anak, penjaga) satu style dengan MC, skala kecil terbaca, idle/jalan.
3. Party petualang sisi hutan + monster lawan party (visual hidup, bukan rintangan Heri).
4. Gerobak kuda pedagang + pejalan kaki jalan paving aman (aset awal `assets/bg_v6/isekai_cart_horse.png`).
5. Profil RPG: ikon gear/inventory mount/tas/sepatu/syal/skin.
6. Audit tangan/wajah/kostum CG terhadap design lock.

## Aturan
- Satu style §1.8, portrait normal + chibi sprite transparan, komponen layer terpisah.
- `_raw/` hasil generate mentah dan `work/` scratch tidak di-push (duplikat/besar); aset final saja.
- Jangan commit APK/AAB/keystore/secret.
