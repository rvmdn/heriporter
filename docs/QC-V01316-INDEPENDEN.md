# QC Independen v0.13.16 — Tas Kulit Inventory + Katalog Barang Kiriman

Reviewer independen, terpisah dari implementer. Bukti yang dinilai
full-size: `previews/v01316/profile.png` (720×1280) dan
`data/package_shapes.json` (+ `docs/KATALOG-BARANG-KIRIMAN.md` sebagai
konteks). Kode tidak diubah dalam QC ini. Sprite barang final
Guren/Claude: glyph+label placeholder **tidak** dihitung gagal final,
sesuai instruksi; yang dinilai adalah keterbacaan sistemnya sekarang.

Catatan bukti: `previews/v01316/inventory.png` identik byte-per-byte
dengan `profile.png` (md5 sama `53da698e…`), jadi bukan bukti kedua —
hanya satu layar yang terverifikasi. Interaksi tap/rotasi/penempatan
tidak bisa diverifikasi dari gambar statis.

## Skor gate 85

| Kategori | Skor | Alasan ringkas |
|---|---:|---|
| UI | 84 | Hierarki jelas, tapi layar sangat padat dan label tray wrap keluar kartu |
| Art | 86 | Frame tas kulit cokelat-emas + gesper samping meyakinkan; Heri canon focal point; sel grid masih blok flat (placeholder, tidak digagalkan) |
| Gameplay | 86 | Polyomino + rotasi + berat/kapasitas + bonus koin + katalog 20 barang isekai; sifat barang masih metadata, belum berefek |
| Tutorial | 84 | Satu baris instruksi tap/rotasi/tap sel ada; sifat, bonus +14%, dan Tray 1/2 tidak dijelaskan |
| HUD | 86 | Koin/Lv/gelar + berat/nyaman/kecepatan terbaca; berat tampil dobel (bar + header tas) |
| Store | 84 | Portrait Heri kuat untuk thumbnail; teks kecil padat dan cacat wrap terlihat, tanpa headline |

**Rata-rata 85,0 — LOLOS gate 85 tepat di garis (margin 0).**
Status: **Implemented but Not Verified** untuk interaksi (gambar +
data terverifikasi; tap/rotasi/validasi penempatan belum diuji di
perangkat). Margin nol berarti satu regresi kecil saja menjatuhkan
versi ini di bawah gate; temuan di bawah bukan kosmetik opsional.

## Yang bekerja (terlihat di preview)

- Tas terbaca sebagai tas kulit: frame cokelat tua berbingkai emas,
  gesper/strap di kedua sisi grid, header `TAS PORTER 6x5 • 20/24 kg`.
  Grid 6×5 sel kosong hitam kontras jelas terhadap sel terisi.
- Heri canon (kacamata, syal merah, ransel porter) terang di tengah,
  tidak tertutup panel; slot equipment mengelilingi simetris
  (Mount/Sepatu/Skin kiri, Tas/Syal-Jubah/kosong kanan).
- Info beban lengkap dalam satu bar: `Berat 20 kg • nyaman ≤24 •
  Kec 100%` — pemain langsung tahu ambang nyaman dan dampak kecepatan.
- Tray barang menampilkan bentuk mini polyomino + glyph + nama +
  berat (Telur Monster 4kg, Bunga 0kg, Dagger 1kg), tombol rotasi
  `90°` dengan bentuk terotasi, dan paginasi `Tray 1/2`.
- Insentif ekonomi eksplisit di instruksi: barang terpasang
  `+14% koin` — alasan menata tas, bukan sekadar muat.

## Data `package_shapes.json` (terverifikasi programatik)

- 26 entri: 20 barang isekai baru + 6 legacy (kecil/panjang/kotak/
  L/T/domino) yang dipertahankan untuk save lama — keputusan benar,
  didokumentasikan di katalog.
- Distribusi sel: 1 sel ×7, 2 sel ×4, 3 sel ×4, 4 sel ×11. Dimensi
  maks 4×3, semua muat grid 6×5 termasuk rotasi. Variasi bentuk nyata:
  domino, garis 3–4, L, T, 2×2, tromino siku (ramuan besar).
- Sifat: rapuh ×6, berat ×4, berwaktu ×3, tajam ×2, panjang ×2,
  mahal ×2, ringan ×1. Slot sprite konsisten `assets/items/<id>.png`
  dengan `sprite_status: placeholder` untuk 20 barang baru — siap
  diganti aset Guren/Claude tanpa ubah data.
- **Sifat belum berefek gameplay** (diakui katalog: efek pecah/layu
  menunggu keputusan Guren). Benar untuk tidak mengarang aturan,
  tetapi skor Gameplay dibatasi di sini: saat ini rapuh/berwaktu/
  tajam hanya label, belum keputusan menata tas.
- Schema tidak seragam: 6 legacy tanpa `glyph`/`trait`/`sprite`.
  Bila barang legacy muncul di tray/grid, ia tampil tanpa glyph —
  inkonsistensi visual yang perlu diputuskan (tambah glyph legacy
  atau pastikan legacy tidak pernah ditawarkan lagi).
- Warna duplikat: kristal = kotak (`#8a6fc9`), ramuan besar =
  bentuk T (`#5f9e5a`). Di grid yang identitasnya hanya warna+glyph
  sel asal, duplikasi warna melemahkan pembacaan bentuk.
- Balance berat perlu ditinjau sebelum sifat diaktifkan: kantong
  koin 1 sel/5kg (5kg per sel, jauh di atas zirah 2kg/sel) dan
  zirah 8kg = 1/3 kapasitas 24kg; surat & bunga 0kg adalah filler
  gratis tanpa downside selama sifat berwaktu belum berefek. Dagger
  2 sel/1kg vs domino legacy 2 sel/3kg juga tidak sebanding.
- Tidak ada field nilai/koin per barang di file ini, padahal UI
  menjanjikan `+14% koin` terpasang — sumber angka bonus tidak
  terverifikasi dari bukti yang diberikan.

## Temuan (urut prioritas)

1. **[Mayor] Label tray wrap keluar kartu**: `Telur Monster` membuat
   `4kg` turun ke luar tombol, menimpa background hutan dengan
   kontras rendah. Ini regresi dari perbaikan v0.13.14 ("label berat
   tidak wrap") untuk nama panjang. Perbaiki: font label tray
   mengecil otomatis / berat dipindah ke baris nama / kartu lebih
   lebar — dan uji nama terpanjang katalog (Tongkat Sihir,
   Kantong Koin, Telur Monster).
2. **[Mayor] Identitas barang di grid lemah**: sel terisi hanya blok
   warna flat, glyph kecil hanya di sel asal, tanpa label. Blok
   cokelat/abu bersebelahan (zirah/tameng/pedang/busur) sulit
   diparse sebagai bentuk terpisah. Placeholder glyph tidak
   digagalkan, tetapi outline per barang (bukan per sel) akan
   menolong sekarang dan tetap berguna sesudah sprite final masuk.
3. **[Minor] Kepadatan satu layar**: profil + equipment + tas + tray
   + mount/upgrade + kembali dalam satu portrait; background hutan
   ramai bersaing dengan teks instruksi kecil. Untuk Store,
   screenshot ini butuh headline dan versi lebih lega, bukan layar
   mentah.
4. **[Minor] Kartu equipment teks polos** dengan ruang kosong besar;
   slot `— Kosong` terbaca sebagai tombol mati. Ikon slot (placeholder
   sekalipun) atau label jenis slot akan menghilangkan kesan dead UI.
5. **[Minor] Teks tombol bawah menyentuh ornamen bingkai**
   (`Gerobak dipakai`, `Upgrade tas →`, `Tray 1/2` sempit) — padding
   teks perlu ditambah, terutama untuk lokalisasi EN yang lebih panjang.
6. **[Minor] Warna kartu tray tidak konsisten**: Telur Monster teal,
   Bunga/Dagger ungu (bukan warna barangnya di data). Samakan makna
   warna kartu: warna barang, atau status terpilih — jangan campuran.

## Kesimpulan

Tas kulit + katalog barang isekai adalah kemajuan nyata dari blok
paket generik: tema porter terasa, keputusan menata tas punya
insentif koin, dan data siap menerima sprite final. Gate lolos
tepat 85,0 tanpa margin. Sebelum versi ini dijadikan screenshot
store atau fondasi sifat barang, perbaiki wrap label tray (temuan 1)
dan putuskan glyph legacy + warna duplikat; aktifkan sifat hanya
setelah keputusan aturan Guren, bukan diam-diam.
