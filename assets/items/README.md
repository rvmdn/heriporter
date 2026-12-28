# Sprite barang kiriman
Slot sprite: `assets/items/<id>.png`, transparan, satu barang utuh
mengikuti footprint polyomino di `data/package_shapes.json`.
Terpasang v0.13.25 (aset Guren, 1 kotak): kecil, potion, surat,
kristal, bunga, kantong_koin, roti — dipotong dari sheet oleh
`tools/make_item_icons_v25.py`. Barang multi-kotak (dagger 2,
pedang 3, tameng/zirah/telur 2x2, tombak 4, busur L, dst) masih
glyph + label placeholder sampai sprite-nya tiba; file baru di
folder ini otomatis ter-load dan tampil di tray + grid tas.
