# v0.13.15 — Catatan Implementasi (Ganjar, BUKAN QC independen)

Status: **Implemented but Not Verified** — menunggu QC independen Fufufafa.
Dokumen ini catatan implementer, bukan skor gate.

## Audit awal (temuan)

- HEAD 745addd v0.13.14. Dialog bos 5/10/15 sudah ter-wire
  (`show_dialog_overlay`, baris dict `{speaker, text}`), locale
  `cutscene.ending.*` ada ID+EN tetapi 0 rujukan di `scripts/`.
- Alur Stage 20 lama: `start_stage(20)` (toast `stage.20.intro` hanya
  bila prompt kosong) → gameplay bertahan, `dim_meter` penuh →
  cutscene visual portal/perang/gunung v11 → `finish_stage` → layar
  hasil → `start_story("ending")` memainkan `story.ending.line1-5`.
- `stage.20.intro` = duplikat persis `cutscene.ending.pre2` (+label
  pembicara). `story.ending.line1-3` menduplikasi isi mid4/reveal
  (gunung, clone, party/pasukan).
- Kontrol gameplay (Dash/skill, LARI, Istirahat, pause, stamina lari)
  terlihat saat dialog modal bos (preview v0.13.14). Input swipe/tap
  sudah terblokir `paused`, tetapi `_unhandled_key_input` tidak
  memeriksa dialog: tombol lajur/skill keyboard tembus modal.
- Bust pembicara ada di `assets/cutscene_v13/bust-*.png` (640×640 RGB
  berbingkai damask), TETAPI `assets/cutscene_v13/*` masuk
  `exclude_filter` export — portrait dari folder itu hilang di APK.

## Keputusan jalur teks ending (satu jalur)

Dialog cutscene Bagian D adalah jalur teks ending:

1. `pre1-5` sebelum gameplay Stage 20 (first-clear saja, pause).
   Toast `stage.20.intro` ditekan saat dialog pre tampil agar pre2
   tidak tampil ganda.
2. `mid1-4` + `reveal1-6` sesudah layar hasil Stage 20 first-clear,
   urutan persis Bagian D.
3. `story.ending.line1-3` TIDAK dimainkan lagi (duplikasi
   gunung/clone/party). Penutup `line4-5` (recap perjalanan + TAMAT)
   tetap dimainkan sesudah dialog karena tidak diduplikasi dialog
   dan dialog tidak punya penutup TAMAT.
4. Epilog `epilog1-4` (PROPOSED TL-06) tidak ditampilkan sama
   sekali; smoke memeriksa `cutscene.ending.epilog` tidak dirujuk
   `scripts/main.gd`. Sabotase tetap Blocked, tidak di-wire
   (`cutscene.sabotase` juga diperiksa smoke).
5. Lewati menampilkan `summary_skip` (ringkasan aman anti-spoiler
   TL-11), bukan `summary`. Berlaku dialog ending pre/post dan
   dialog bos 5/10/15 pre/post (`cutscene.bossN.summary_skip`).
   Tekan Lewati/Lanjut sekali lagi menutup dialog.

## Flag first-clear / save

Mengikuti pola bos existing: tidak ada flag save baru; gerbangnya
`stars["20"] == 0` (`route_first_clear` saat masuk,
`first_clear` saat selesai). Save lama aman tanpa migrasi; pemain
yang sudah menamatkan Stage 20 sebelum versi ini tidak melihat
dialog (pola sama bos 5/10/15), replay tidak mengulang dialog.
Gagal di tengah Stage 20 lalu coba lagi: dialog pre tampil lagi
(stars masih 0), sama seperti bos.

## Pembicara + portrait per baris

Struktur baris diperluas minimal: `{speaker, portrait, text}`
(pemanggil bos existing kompatibel). Portrait bust 168×168 crop
tengah (menghindari bingkai damask tepi) di kiri panel; teks bergeser
kanan. Narasi tanpa portrait, teks selebar panel.

| Pembicara | Portrait | Sumber aset |
|---|---|---|
| Heri | ada | `assets/dialog_bust/heri.png` ← `cutscene_v13/bust-heri-isekai.png` |
| Raja Iblis (pre2, pre4) | ada | `assets/dialog_bust/raja_iblis.png` ← `bust-clone-raja-iblis-retak.png` (inti segel retak = seed wajib §1.8; label tetap "Raja Iblis", tidak men-spoiler clone) |
| Putri (mid2, reveal2/4/6) | ada | `assets/dialog_bust/putri.png` ← `bust-putri.png` |
| Narasi (mid4, reveal1, summary_skip) | tidak (disengaja) | — |
| Petani / Penjaga Peta / Pandai Besi (dialog bos) | ada | `assets/dialog_bust/{petani,penjaga_peta,pandai_besi}.png` ← bust cutscene_v13 masing-masing |

Catatan aset: 6 bust disalin + diperkecil 640→384px ke
`assets/dialog_bust/` (total ±1,8 MB) karena folder asal di-exclude
export; pola sama turunan intro di `assets/intro_v12/`. Tidak ada
aset generate baru. Bust bos lineup codex (King Slime/Grubnak/Rovan/
golem/penyihir fallback) TIDAK dipasang — konflik lineup audit §1
tidak diputuskan diam-diam; pembicara dialog bos adalah NPC
(petani/penjaga/pandai) + Heri, bukan bosnya.

Urutan pembicara ending persis Bagian D:
pre Heri→Raja Iblis→Heri→Raja Iblis→Heri; post Heri→Putri→Heri→
Narasi→Narasi→Putri→Heri→Putri→Heri→Putri.

## Kontrol gameplay saat dialog modal

`_set_gameplay_controls_visible(false)` saat overlay dibuka:
tombol skill + ikon/glow/label, pause + ikon, LARI, Istirahat,
bar/label stamina lari, prompt, toast, dan bingkai ornate tombol
(`button()` kini menyimpan `ornate_nodes` di meta; `_ornate_frame`
mengembalikan node-nya) disembunyikan DAN tombol di-`disabled`.
State visible di-snapshot dan dipulihkan persis saat dialog tutup
(tombol skill yang memang belum dimiliki tetap tersembunyi).
Panel info HUD atas tetap terlihat (bukan kontrol).
Input: swipe/tap terblokir `paused` (existing); keyboard kini
dijaga eksplisit di `_unhandled_key_input` selama dialog terbuka.

## Locale

Tidak ada kunci baru/diubah. Paritas tetap 805=805
(`python3 tools/validate_locales.py` → VALID).

## Smoke

Perintah: `~/workspace/toolchains/godot-4.8/Godot_v4.8-stable_linux.x86_64 --headless --path . --script tests/smoke_test.gd`
Hasil: **SMOKE-RESULT pass=381 fail=0** (369 lama + 12 baru:
urutan/speaker ending pre+post, fase epilog kosong, paritas locale
ending ID+EN + summary_skip, epilog/sabotase tidak dirujuk scripts,
bust termuat, runtime Stage 20 first-clear dialog+pause, kontrol
tersembunyi+disabled, keyboard tidak tembus, Lewati→summary_skip,
tutup→kontrol pulih, replay tanpa dialog).

## Preview (720×1280, diperiksa sendiri)

- `previews/v01315/ending-pre.png` — pre2 Raja Iblis + portrait inti
  retak, kontrol tidak terlihat, teks utuh.
- `previews/v01315/ending-reveal.png` — reveal2 Putri + portrait.
- `previews/v01315/boss-dialog.png` — dialog bos Stage 5 Petani +
  portrait, Dash/LARI/Istirahat/pause tidak terlihat.
Render: `xvfb-run -a $GODOT --path . --resolution 720x1280 -- --shot=endingpre|endingreveal|bossdialog --out=...`
(shot baru `endingpre`/`endingreveal` di `_setup_screenshot`).
Cacat yang ditemukan+diperbaiki saat cek sendiri: bingkai ornate
LARI/Istirahat tertinggal kosong → kini ikut disembunyikan.

## Keterbatasan jujur

- Dialog post tampil sesudah layar hasil, bukan disela di tengah
  cutscene visual portal/gunung; mid1-4 menceritakan ulang momen
  yang baru saja terlihat visual (sesuai mandat "sesudah stage 20
  selesai"). Menyela cutscene visual = perubahan lebih besar.
- `summary_skip` sesudah Lewati di dialog post berbunyi ringkasan
  pra-stage ("harus bertahan sampai antarannya tiba") — aman
  anti-spoiler sesuai mandat, tetapi konteksnya mundur; bila QC/
  koordinator ingin ringkasan post yang aman, perlu kunci locale
  baru ID+EN (keputusan di luar scope implementer).
- Portrait Putri memakai bust existing; nama "Putri" masih PROPOSED
  (label dari locale existing `cutscene.speaker.putri`).
- Belum uji HP fisik; belum export APK untuk membuktikan
  `assets/dialog_bust/` ikut terpaket (folder tidak ada di
  exclude_filter, `.import` ter-generate).
- Tidak commit/bump/push/release — koordinator sesudah QC Fufufafa.
