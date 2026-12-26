# Desain v0.10 — Mid-boss Golem + Ending Gunung (keputusan pengguna 2026-12-26)

Status: DESAIN TERSETUJUI, belum diimplementasikan di v0.9 (v0.9 = corak
medieval satu palet). Alasan penundaan jujur: tiga perubahan besar
(corak semua UI + mid-boss + redesign final boss) dalam satu iterasi
berisiko regresi dan QC setengah jadi; urutan prioritas pengguna:
corak v0.9 → golem mid-boss → ending gunung v0.10 langsung menyusul.

## Mid-boss Golem (latihan final boss)
- Golem keluar dari pool spawn biasa (stage 13-19); menjadi mid-boss
  menghadang penuh di ujung rute gerbang kota/kerajaan (kandidat:
  akhir stage 19 Gerbang Istana, atau stage khusus 16-17 — putuskan
  saat implementasi berdasarkan pacing EXP/teleport).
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
