# Sprite barang kiriman
Slot sprite: `assets/items/<id>.png`, transparan, satu barang utuh
mengikuti footprint polyomino di `data/package_shapes.json`.
Terpasang aset Guren: 1 kotak v0.13.25 (kecil, potion, surat,
kristal, bunga, kantong_koin, roti; `tools/make_item_icons_v25.py`)
dan 2+3 kotak v0.13.26 (dagger, scroll, botol_anggur,
kotak_perhiasan, pedang, tabung_mana_cair, kain_sutra,
karpet_gulung, sabit L kecil, tombak/tongkat_sihir 1x4;
`tools/make_item_icons_v26.py`). Sisa barang 4 kotak
masih glyph + label placeholder sampai sprite-nya tiba; file baru
di folder ini otomatis ter-load dan tampil di tray + grid tas.
