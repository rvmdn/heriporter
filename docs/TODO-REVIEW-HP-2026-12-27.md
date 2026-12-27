# TODO Review HP Guren — 2026-12-27

- [x] Responsive UI: riset referensi, audit semua layar 4 rasio, perbaiki terpotong/padding/safe area
- [x] Cutscene visual novel CG portrait 3-5 slide/komik bubble, bukan background gameplay
- [x] Scene laser malam di jendela sebagai CG
- [x] Rating hasil 5 bintang konsisten + total/syarat/save migrasi
- [x] 3 visual paket rusak/agak rusak/mulus sesuai bintang
- [x] Adegan hasil serah terima paket ke penerima (bapak; isekai petualang/party)
- [x] Tutorial panel visual catchy singkat, hapus A/D
- [x] Cutscene isekai MC kolor, lihat asap desa, lari 1 stage ke desa (Fufufafa)
- [x] Cutscene gerbang dicegat penjaga, dibantu wanita mirip kakak (Masanis)
- [x] Skeleton manusia bersama terverifikasi: sheet + strip + QC
- [x] MC bebas ganti skin metadata: kolor/kurir bumi/porter isekai
- [x] Skeleton prioritas Heri, penjaga desa, wanita mirip kakak, anak perempuan
- [x] Rebuild v0.13.3, QC gate 85, preview tiap perubahan, APK
- [x] Setiap versi selesai terverifikasi: push GitHub + Release APK (aturan tetap pengguna 2026-12-27)
- [ ] **PRIORITAS TERAKHIR** (hanya setelah semua item di atas selesai terverifikasi, atau perintah eksplisit Guren): Dummy World — riset + prototype dummy guild/plaza NPC jalan sendiri + drag interaksi ambil misi, lalu guild asli, plaza/desa, stage jalan kerajaan (pejalan/kereta kuda). Rincian: `docs/TODO-DUMMY-WORLD-GUILD.md`
- [x] Mount kuda bisa dibeli Heri kalau uang cukup (arahan Guren 2026-12-28): integrasi profile mount yang sudah ada (slot mount, `data/equipment.json` kuda 300 koin +30 stamina +12% jalan, save mount_owned/equipped) ke gameplay lane — perlu sprite Heri naik kuda tampilan atas 3/4 untuk lane (layer terpisah: kuda + Heri + paket, bukan satu gambar utuh), animasi jalan/lari kuda, efek kecepatan/stamina saat mount dipakai, dan tampilan profile saat kuda terpasang. Selesai v0.13.22 (QC 87,0 gate 85, smoke 410/410, `docs/QC-V01322-MOUNT.md`).
- [x] Mount serigala selain kuda (arahan Guren 2026-12-28): Heri juga bisa naik serigala sebagai mount alternatif — perlu sprite Heri naik serigala tampilan atas 3/4 untuk lane (layer terpisah: serigala + Heri + paket, bukan satu gambar utuh), animasi jalan/lari serigala, entri mount serigala di profile/`data/equipment.json` (harga/stat belum dikunci Guren), save mount_owned/equipped, efek kecepatan/stamina saat dipakai, dan tampilan profile saat serigala terpasang. Selesai v0.13.22 memakai harga/stat data lama equipment.json (450 koin, belum dikunci Guren, bisa diubah). QC `docs/QC-V01322-MOUNT.md`.
- [ ] v0.14 DITUNDA — gate ulang MC Heri revisi Muzan 2026-12-27 BELUM LOLOS (QC independen 82,5; run rombak terbaca lari di lane kecil + pivot.json terbukti rig Godot part lama, tapi mulut run masih "o", arm pump lemah, dan `parts-clean/` 102 PNG + `clean-report.json` yang diklaim TIDAK terkirim sehingga integrasi Blocked; rincian `docs/QC-MC-HERI-REVISI-GATE.md`, gate lama `docs/QC-MC-HERI-V4-RESMI.md`), menunggu kiriman parts-clean + perbaikan ekspresi/arm pump/definisi pivot Muzan + kunci kamera lane front Guren: skeleton ke gameplay Heri (skin bumi/kolor/porter, idle/run/hit, lane mirror) + menu/map hub gerak bebas tap/drag (parkiran bumi / rumah wanita desa / guild kota), NPC prioritas idle, interaksi titik misi, stage transisi desa->kota cari kerja; jaga save lama, QC gate85, preview tiap map, smoke, APK, GitHub+Release
