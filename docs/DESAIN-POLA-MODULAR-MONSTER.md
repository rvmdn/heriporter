# Desain Pola Modular Monster — PROPOSED

Status: **PROPOSED** (2026-12-28). Belum dikunci Guren; penempatan
stage, stat, dan harga belum final. Katalog mesin:
`data/monster_catalog.json` (field `role` + `pattern` per monster).
Ikon: darat `assets/monster_sheet_v31/`, air/elf/udara/gunung api
`assets/monster_sheet_v32/` dari sheet Guren
image-7ea28559/e0989bc5/fa614986/f4da81f7.

## Prinsip modular

Satu medan = satu modul roster 5–7 monster dengan role yang sama
di semua medan, supaya 20 stage per medan (total 100) bisa disusun
dari pola yang sama tanpa menulis perilaku baru per monster:

| Role | Fungsi roster | Pattern dasar |
|---|---|---|
| dasar | penghalang awal stage | `blok_lajur` |
| cepat | tekanan tempo, muncul lebih sering di stage lanjut | `kejar_lajur` |
| tank | blok berat, hitbox besar, lambat | `blok_berat` |
| ranged | proyektil bertelegraph dari jauh | `proyektil` / `proyektil_sihir` / `proyektil_tinta` |
| boss | penutup medan (stage 10/20) | `blok_area` / `proyektil_area` |

Pattern adalah modul serangan yang dipakai ulang antarmedan;
yang berubah per medan hanya skin, kecepatan, dan kombinasi.
Heri tetap tidak menyerang: semua pattern dihindari, EXP dari
menghindari serangan (canon gameplay).

## Roster per medan

| Medan | dasar | cepat | tank | ranged | boss |
|---|---|---|---|---|---|
| Darat (Savitania) | slime, goblin | serigala | kesatria | bandit, penyihir | golem |
| Air (Artanusa) | ubur-ubur | hiu | kepiting | gurita, putri duyung | naga laut |
| Elf (Kalpatara) | laba-laba | rusa roh, serigala bayangan | treant | peri gelap | — (belum ada) |
| Udara (Dirgantara) | harpy | wyvern | griffin | putri angin | kapal udara |
| Gunung api (Batuvara) | salamander | phoenix | golem lava | imp | naga api |

Catatan jujur: elf belum punya boss khusus di sheet; kandidat
treant naik kelas boss atau sheet tambahan, keputusan Guren.

## Susunan 20 stage per medan (kerangka PROPOSED)

- Stage 1–4: dasar saja, satu pattern, telegraph panjang.
- Stage 5: mini-boss (tank diperbesar) + dasar.
- Stage 6–9: dasar + cepat, pattern kedua masuk.
- Stage 10: boss medan fase 1.
- Stage 11–14: ranged masuk, kombinasi dua pattern.
- Stage 15: mini-boss + ranged.
- Stage 16–19: semua role, telegraph lebih pendek, tempo naik.
- Stage 20: boss medan fase penuh (pattern boss + summon dasar).

Mount mengikuti medan yang sama (katalog `data/mount_catalog.json`):
darat kuda/serigala, air kura-kura/paus, udara griffin/wyvern,
gunung api golem/salamander. Harga/stat mount baru belum dikunci.

## Yang belum diputuskan

- Boss elf, stat/kecepatan tiap monster, skala relatif per monster.
- Apakah sprite lane existing diganti ikon katalog ini atau
  katalog hanya untuk codex/menu.
- Urutan medan setelah darat (air Stage 21 sudah ada sebagai
  epilog renang; kelanjutan 100 stage belum dikunci).
