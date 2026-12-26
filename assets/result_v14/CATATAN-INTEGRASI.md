# result_v14 — Adegan serah terima layar hasil

Status: **Implemented but Not Verified di engine** (aset + preview komposit
selesai; integrasi kode layar hasil belum dikerjakan, `main.gd` tidak diubah).

## Aset

| File | Ukuran | Isi |
|---|---|---|
| `adegan-bapak.png` | 720×900 | Heri (jaket kurir bumi, kacamata canon) di depan rumah menyerahkan paket dua tangan ke bapak penerima di pintu rumah |
| `adegan-ibu.png` | 720×900 | Varian ibu penerima (hijab ungu) di depan rumah |
| `adegan-isekai-party.png` | 720×900 | Heri porter isekai menyerahkan ke ksatria party pahlawan, penyihir rekan di belakang, depan pintu guild/desa |
| `paket-rusak.png` | 512×512 transparan | Paket hancur/robek/kotor — **bintang 1–2** |
| `paket-agak-rusak.png` | 512×512 transparan | Penyok ringan, lecet, label terlipat — **bintang 3–4** |
| `paket-mulus.png` | 512×512 transparan | Mulus + kilau emas — **bintang 5** |
| `manifest.json` | — | Anchor overlay paket per adegan |

Style §1.8 (CODEX): satu bahasa visual teal-oranye-ungu-emas-krem,
golden hour, portrait proporsi dewasa detail, penanda identitas Heri
(kacamata hitam persegi, rambut hitam acak) konsisten dengan
`intro_v12/portrait-heri-bumi|isekai.png`.

## Komposisi panel hasil

- Adegan **portrait 4:5 (720×900)**, bukan full screen 720×1280: muat di
  dalam panel hasil saat ini (`panel_wood` 624×760 di (48,120)) bila
  diskala ke lebar panel, menyisakan ruang heading/bintang/tombol di
  luar adegan — tata letak final keputusan integrator.
- **Bapak/ibu: paket tidak terbakar di adegan** (tangan kosong
  membingkai slot). **Isekai-party final Bahlul (v0.13.4): paket utuh
  terbakar di tangan** Heri–ksatria; overlay state disejajarkan tepat
  di atasnya agar tertutup penuh, tidak dobel (anchor lama 420,652/288
  menghasilkan dua paket — jangan dipakai lagi).
- Anchor (koordinat file adegan 720×900, dari `manifest.json`): gambar
  paket diskala ke `paket_width`, pusatnya di `paket_center`.
  - bapak / ibu: pusat (372, 640), lebar 300
  - isekai-party: pusat (314, 582), lebar 212 (menutupi paket terbakar)
- Ketiga paket ternormalisasi bbox terpusat di kanvas 512×512 yang sama,
  jadi tukar state tidak menggeser posisi.

## Catatan integrator

- Pemetaan bintang di atas mengikuti arahan tugas (skala 1–5). Layar
  hasil saat ini memakai bintang 0–3 (`_show_result`); pemetaan
  0–3 → state paket perlu keputusan integrator/koordinator, tidak
  diasumsikan di sini.
- `_raw/` berisi sheet mentah generate; jangan ikut export.
- Regenerasi: `python3 tools/make_result_v14.py` (potong panel,
  chroma-key + despill paket, preview).
- Preview QC: `previews/preview-result-adeegan.png` (komposit 3 varian
  dengan state berbeda + paket di atas checker transparansi).
