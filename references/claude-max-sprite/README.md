# Paket Referensi Sprite untuk Claude Max — Heri Porter

Paket ini untuk meminta Claude Max membuat sprite karakter NPC game
"Heri Porter: Antar Paket!" (Godot, Android portrait).

## Isi paket

- `SHEET-PROGRESI-V4.png` — MC Heri 5 tahap, acuan style dan proporsi utama.
- `SHEET-POSE-MC-IDLE-RUN-HIT.png` — pose idle/run/hit MC.
- `heri-parts/` — full + part transparan Heri, canvas 512×640.
- `contoh-bagus/` — lansia dan tukang kayu yang sudah dinilai bagus oleh
  pemilik proyek, lengkap idle.gif dan rig zip.
- `skill/sprite-rig-skill.zip` — skill sprite-rig: potong gambar karakter
  utuh menjadi part, skeleton.json, dan idle.gif.

## Prompt siap pakai

Buatkan sprite karakter untuk game Heri Porter memakai referensi di folder
ini. Karakter pertama: kakak Heri versi isekai — wanita dewasa mirip kakak
Heri, pakaian dunia fantasi medieval sederhana, satu style visual dengan MC
Heri (lihat SHEET-PROGRESI-V4.png dan contoh-bagus).

Aturan wajib:
1. Canvas 512×640, PNG transparan, karakter utuh dulu baru dipotong part.
2. Proporsional alami terhadap tinggi karakternya sendiri. Karakter TIDAK
   harus sejajar/sama tinggi dengan Heri; beda tinggi itu wajar. Jangan
   memaksa landmark Heri sampai karakter gepeng atau lonjong.
3. Satu keluarga style dengan MC: shading painted, mata anime/donghua,
   outline dan palet sekeluarga. Bukan 3D Pixar, bukan flat vector.
4. Pakai skill sprite-rig di folder skill/ untuk memotong part per segmen
   sendi, menghasilkan skeleton.json dan idle.gif.
5. QC sebelum klaim selesai: scan proporsi (kepala/torso/shin-thigh sebagai
   persen tinggi karakter), zoom wajah di samping MC, zoom tangan/prop,
   zoom sambungan kaki. Kalau ada jari creepy, tangan putus, kaki patah,
   stump, atau fragmen, perbaiki dulu.
6. Laporkan cacat yang tersisa dengan jujur. Jangan mengarang skor.

Deliverable per karakter:
- gambar karakter utuh PNG transparan 512×640
- folder parts/ berisi part terpisah per segmen sendi
- skeleton.json dengan pivot tiap part
- idle.gif
- sheet perbandingan karakter vs Heri skala sama + tabel scan proporsi
- zoom wajah vs MC, zoom tangan, zoom kaki
- catatan QC jujur

## Catatan canon

Sebutan "kakak Heri versi isekai" adalah percobaan karakter wanita mirip
kakak; canon final diputuskan pemilik proyek.
