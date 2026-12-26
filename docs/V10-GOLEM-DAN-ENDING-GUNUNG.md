# Desain v0.10 — Mid-boss Golem + Ending Gunung (keputusan pengguna 2026-12-26)

Status: **TERIMPLEMENTASI di v0.10.0/versionCode 10** (2026-12-26),
di atas corak medieval satu palet v0.9. **REVISI FINAL pengguna
20:40 WIB menggantikan penempatan akhir stage 19: bos kecil tiap
5 stage (5 Slime Besar tanpa wajib teleport, 15 Penyihir Liar),
bos besar tiap 10 stage (10 Golem menghadang 3 track menunggu
blink, 20 Raja Iblis ending hybrid).** Stage biasa: Heri auto-maju,
kamera tetap, dunia berjalan, lawan diam tertarik mendekat +
membesar perspektif (idle/telegraph/serangan, bukan mengejar).
Timer stage dibekukan selama arena bos, kondisi paket tetap jalan.
Detail perbaikan QC siklus 1: `docs/QC-REPORT.md`. Tambahan
scope pengguna 20:08–20:09 WIB: musik loop prosedural 3 track
(menu/dunia nyata, isekai, boss/mid-boss) + poles 16 SFX
(`tools/make_audio_v10.py`, buatan sendiri tanpa aset pihak ketiga;
kualitas audio HP fisik **Implemented but Not Verified**) dan poles
animasi semua lawan (idle/mendekat, telegraph, serangan, reaksi
kena/terhindar) dengan strip frame per lawan di `previews/`.
Detail hasil + temuan sisa: seksi v0.10.0 di `docs/QC-REPORT.md`.

## Mid-boss Golem (latihan final boss)
- Golem keluar dari pool spawn biasa; menjadi bos besar stage 10
  menghadang penuh di ujung rute Hutan Kabut Tipis. Bos kecil
  stage 5 (Slime Besar, lompatan bertelegraph 3x, dash/menghindar,
  tidak menutup penuh) dan stage 15 (Penyihir Liar, charge glow +
  proyektil bolt 4 cast, selalu ada lajur bebas).
- Arena 3 track; golem melempar batu ke track tertentu, telegraph
  bayangan lingkaran membesar, batu pecah jadi rintangan sesaat.
- Heri hanya dash/pindah track/teleport pendek; EXP menghindar jalan.
- Lewat hanya via TELEPORT: 3 kali teleport melewati (fase lemparan
  makin rapat), teleport final = berhasil kabur, rute lanjut.
- Jaminan keadilan: bila pemain belum memiliki node Teleportasi
  (draft acak bisa melewatkannya), arena memberi teleport pinjaman
  dengan narasi jujur, atau node dijamin tersedia sebelum stage ini.
- Menang = kabur melewati. Heri tidak menyerang.

## Final boss Stage 20 — Ending Gunung (menggantikan lempar segel)
- Fase bertahan: Raja Iblis menyerang bertelegraph di 3 track
  (bola api, sapuan, hujan proyektil); Heri dash/pindah/teleport pendek.
- Meter Dimensional Teleport terisi bertahap; near-miss/perfect dodge
  mempercepat pengisian (aktif, bukan menunggu pasif).
- Tombol Lempar Segel dihapus dari boss.
- HYBRID ala momen kedatangan pasukan (keputusan pengguna 18:24,
  menggantikan urutan sebelumnya): (1) Heri sendirian babak belur
  menghindar sementara Raja Iblis mengumpulkan pasukannya — Heri tetap
  porter, bukan prajurit/jenderal; (2) meter penuh → portal-portal
  terbuka DI BELAKANG Heri, party hero + pasukan kerajaan tiba karena
  Heri yang mengantar/memindahkan mereka (bukan summoner);
  (3) pasukan kerajaan menahan pasukan iblis di LATAR cutscene,
  Raja Iblis fokus ke Heri; (4) portal terakhir di atas Raja Iblis →
  gunung jatuh menindihnya tanpa gore (debu, retakan, tertindih/
  terperangkap). Pasukan tiba DULU, gunung TERAKHIR.
- Total war bukan gameplay: staging latar cutscene saja; gameplay
  tetap 3 track menghindar sampai akhir. Party hero siluet/sederhana,
  tanpa nama proper baru.
- Ending screen menyesuaikan; Cara Main menyebut pola bertahan
  secukupnya tanpa spoiler berlebihan di awal game.
- QC wajib: telegraph terbaca, meter terasa adil, cutscene terbaca
  tanpa gore, preview strip final boss + cutscene gunung.
