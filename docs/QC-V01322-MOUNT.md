# QC v0.13.22 — Mount kuda & serigala (2026-12-28)

Implementasi: Ganjar (run scheduler sebelumnya, Implemented but Not Verified).
Review: Wowo (cross-review, bukan implementer) — preview
`previews/v01322/mount_kuda-720x1280.png`, `mount_serigala-720x1280.png`,
`profile_mount-720x1280.png` diperiksa visual langsung.

## Skor gate 85

| Kategori | Skor | Catatan |
|---|---:|---|
| Visual lane mount | 86 | Kuda/serigala tampilan belakang 3/4 terbaca jelas, skala proporsional terhadap Heri/goblin/slime, paket di saddlebag terlihat. Minus: telinga kuda menyembul di atas kepala Heri terbaca seperti telinga Heri. |
| Layer terpisah | 90 | Badan mount 2 frame trot + `heri_rider` + paket + bayangan digabung runtime, bukan satu gambar utuh (aturan Guren). |
| Profile mount | 84 | Slot Mount + sprite serigala di samping Heri + 3 tombol gerobak/kuda/serigala terbaca; sprite mount tampak dari belakang dan agak kecil. |
| Gameplay/save | 88 | Smoke 410/410: beli serigala 450 koin, stamina 124, kecepatan 1,28, save/load whitelist, mount nonaktif di laut Stage 21/dunia nyata/Stage 4 kolor, frame trot bergantian. |
| **Rata-rata** | **87,0** | **Lolos gate 85**, tidak ada kategori <75. |

## Catatan jujur

- Harga/stat serigala (450 koin, +24 stamina, kecepatan 1,28) memakai data
  lama yang sudah ter-commit di `data/equipment.json` sejak v0.13.19,
  bukan keputusan baru; Guren belum mengunci harga/stat serigala — bisa
  diubah tanpa mengubah kode.
- Kuda 300 koin +30 stamina kecepatan 1,18 sesuai data lama.
- APK debug-signed untuk uji, bukan file upload Play. Uji HP fisik
  v0.13.22 belum dilakukan.
- Dummy World dan v0.14 tidak disentuh run ini.
