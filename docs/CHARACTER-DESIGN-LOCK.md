# Character Design Lock — Heri Porter: Kang Paket

Arahan Guren 2026-12-27: desain tiap karakter di-lock agar tiap scene sama orangnya.

## Aturan wajib

1. Setiap generate/edit CG, portrait, chibi, atau sprite WAJIB melampirkan file `design_lock.reference` karakter itu sebagai referensi gambar, bukan prompt teks saja.
2. Wajah, rambut, kostum, palet, dan ciri `must_have` di `data/characters.json` tidak boleh berubah antar scene. Kostum konteks (bumi/rumah/isekai) hanya yang tercatat.
3. QC wajib membandingkan hasil berdampingan dengan reference sheet sebelum lolos: wajah sama orangnya, rambut/kostum/palet sesuai, kedua tangan utuh lima jari, satu style painterly anime keluarga Heri. Menyimpang = redraw, bukan lolos.
4. Mengubah desain terkunci hanya atas keputusan Guren; perubahan dicatat di sini + metadata.
5. `tools/validate_metadata.py` menegakkan: tiap karakter punya design_lock LOCKED, reference ada di disk, must_have non-kosong.

Reference sheet: `concepts/character-design-lock-sheet.png`

## Karakter terkunci

### Heri (`heri`)
- Reference: `concepts/portrait-heri-isekai.png`
- rambut hitam berantakan
- kacamata persegi hitam selalu
- wajah muda 27 ekspresif
- tanpa tahi lalat jidat
- bumi: hoodie kurir merah-hitam logo kubus putih, sarung tangan fingerless hitam
- rumah/isekai awal: kaos krem polos + kolor teal motif bintang/kubus
- isekai porter: kemeja krem, rompi kulit cokelat tua, syal merah gelap (canon) — jubah marun game = evolusi, jangan dicampur acak

### Wanita desa (mirip kakak Heri) (`wanita_desa`)
- Reference: `concepts/portrait-wanita-desa.png`
- wajah mirip kakak bumi (orang berbeda)
- rambut hitam kepang samping pita oranye
- blus krem + gaun apron teal bordir emas + selendang oranye

### Anak wanita desa (mirip keponakan Heri) (`anak_desa`)
- Reference: `concepts/portrait-anak-desa.png`
- wajah mirip keponakan bumi (orang berbeda)
- twin-tail pita oranye dua sisi
- gaun pinafore teal blus krem

### Penjaga gerbang desa (`penjaga_gerbang`)
- Reference: `concepts/portrait-penjaga-gerbang.png`
- pria 40-an, janggut
- tunik teal + armor kulit cokelat trim emas + selempang ungu
- tombak + perisai kayu emblem matahari emas

### Slime (`slime`)
- Reference: `concepts/portrait-monster-slime.png`
- desain mengikuti reference concepts/portrait-monster-slime.png persis: wajah/bentuk, kostum, palet hijau_toska, mint
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Goblin (`goblin`)
- Reference: `concepts/portrait-monster-goblin.png`
- desain mengikuti reference concepts/portrait-monster-goblin.png persis: wajah/bentuk, kostum, palet hijau_zaitun, cokelat
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Serigala (`serigala`)
- Reference: `concepts/portrait-monster-serigala.png`
- desain mengikuti reference concepts/portrait-monster-serigala.png persis: wajah/bentuk, kostum, palet cokelat, abu_cokelat
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Bandit (`bandit`)
- Reference: `concepts/portrait-monster-bandit.png`
- desain mengikuti reference concepts/portrait-monster-bandit.png persis: wajah/bentuk, kostum, palet cokelat_gelap, hitam
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Penyihir liar (`penyihir`)
- Reference: `concepts/portrait-monster-penyihir-liar.png`
- desain mengikuti reference concepts/portrait-monster-penyihir-liar.png persis: wajah/bentuk, kostum, jubah+topi biru, janggut putih, tongkat
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Kesatria hitam (pengawal Raja Iblis) (`kesatria_hitam`)
- Reference: `concepts/portrait-monster-kesatria-hitam.png`
- desain mengikuti reference concepts/portrait-monster-kesatria-hitam.png persis: wajah/bentuk, kostum, palet hitam, merah_gelap, abu
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Golem (`golem`)
- Reference: `concepts/portrait-monster-golem.png`
- desain mengikuti reference concepts/portrait-monster-golem.png persis: wajah/bentuk, kostum, palet cokelat_batu, abu, oranye_bara
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Raja Iblis (`raja_iblis`)
- Reference: `concepts/portrait-monster-raja-iblis.png`
- desain mengikuti reference concepts/portrait-monster-raja-iblis.png persis: wajah/bentuk, kostum, palet ungu_gelap, hitam, merah_gelap
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Kakak Heri (bumi) (`kakak_bumi`)
- Reference: `concepts/portrait-kakak-bumi.png`
- wajah sama wanita desa
- rambut hitam kepang samping ikat oranye
- pakaian rumah krem-teal, apron oranye saat di dapur/ruang makan

### Kakak ipar Heri (bumi) (`kakak_ipar_bumi`)
- Reference: `concepts/portrait-kakak-ipar-bumi.png`
- pria awal 30-an rambut pendek rapi
- jenggot tipis
- polo teal

### Keponakan Heri (bumi) (`keponakan_bumi`)
- Reference: `concepts/portrait-keponakan-bumi.png`
- wajah sama anak desa
- twin-tail DUA pita oranye
- gaun pinafore teal blus krem

### Pemimpin bumi (duda, tanpa istri versi bumi) (`pemimpin_bumi`)
- Reference: `concepts/portrait-pemimpin-bumi.png`
- pendek gemuk, wajah original tidak mirip tokoh nyata
- jas arang, peci hitam, kacamata aviator
- duda: tidak ada istri versi bumi

### Raja isekai (`raja_isekai`)
- Reference: `concepts/portrait-raja-isekai.png`
- pendek gemuk, wajah original
- mahkota, jubah teal-ungu
- tangan di atas gulungan laporan

### Ratu Pertama (isekai saja) (`ratu_isekai`)
- Reference: `concepts/portrait-ratu-isekai.png`
- permaisuri, hanya isekai, wajah mengikuti portrait resmi
- gaun ungu-teal trim emas, mahkota
- stempel segel kerajaan

### Heroine / sang putri (`heroine_putri`)
- Reference: `concepts/portrait-heroine-putri.png`
- rambut pirang platinum kepang samping kecil
- mata biru, circlet emas tipis
- armor perak-teal ringan, jubah perjalanan ungu trim emas, pedang tersarung

### Istri muda raja / selir (ibu sang putri) (`istri_muda_raja`)
- Reference: `concepts/portrait-istri-muda-raja.png`
- akhir 30-an, pirang kepang rendah pita teal
- gaun krem-teal sederhana bordir emas tipis, tanpa mahkota

### Slime Besar (bos kecil stage 5) (`slime_besar`)
- Reference: `concepts/portrait-monster-slime-besar.png`
- desain mengikuti reference concepts/portrait-monster-slime-besar.png persis: wajah/bentuk, kostum, palet hijau_toska, mint
- satu style painterly anime cel keluarga Heri, bukan semi-realis tempelan

### Ibu anak tetangga (`ibu_anak`)
- Reference: `assets/karakter_hidup/bust-ibu-anak.png`
- rambut hitam ponytail rendah
- gaun teal leher-V bordir emas halus
- wajah anime sama style keluarga Heri, bukan semi-realis

### Anak tetangga (`anak_tetangga`)
- Reference: `assets/karakter_hidup/bust-anak-tetangga.png`
- twin-tail pita oranye
- gaun teal blus krem
- mainan laser pointer

### Ibu warung (`ibu_warung`)
- Reference: `assets/karakter_hidup/bust-ibu-warung.png`
- wanita paruh baya rambut disanggul
- blus krem + apron teal

### Pedagang mencurigakan (`pedagang_mencurigakan`)
- Reference: `assets/karakter_hidup/bust-pedagang-mencurigakan.png`
- pria kemeja abu tanpa topi di bust resmi; di gerobak boleh cap+apron konteks kerja
- wajah mengikuti bust resmi

### Pelanggan (`pelanggan`)
- Reference: `assets/karakter_hidup/bust-pelanggan.png`
- pria kaos krem memegang kardus paket
- rambut hitam pendek rapi

## Audit panel intro 2026-12-27 (v0.13.9)

Diperiksa 36 CG intro aktif + zoom panel mencurigakan. QC independen siklus 1: 80/100 TIDAK lolos; perbaikan siklus 2 di bawah.

- DIPERBAIKI cg-ch6-4: tangan kanan Heri buntung -> utuh fingerless; ibu anak tetangga semi-realis -> ponytail rendah + gaun teal sesuai bust resmi; dialog mimpi jadi thought bubble.
- DIPERBAIKI Ch3: panel cokelat tersegel baru di pintu, ibu tidak di frame, keponakan twin-tail dua pita, dialog sikat gigi.
- DIPERBAIKI bust-anak-tetangga: referensi lama anak laki-laki kaos oranye bertentangan canon anak perempuan; diganti bust twin-tail pita oranye gaun teal + laser pointer.
- DISELARASKAN must_have pelanggan/pedagang/kakak/ratu mengikuti reference resmi (lock mengikuti gambar acuan, bukan sebaliknya).
- Lolos audit tangan: cg-ch1-2, cg-ch2-4, cg-ch5-2, cg-ch6-1, cg-ch6-2, cg-gerbang-kolor-2.
- Sisa jujur: cg-ch6-2 Heri terpotong tepi frame (komposisi); motif kolor tidak identik piksel; jubah marun game vs syal+rompi canon belum diputuskan Guren; tiga anak perempuan (keponakan/anak tetangga/anak desa) sengaja mirip sebagai benang merah wajah, dibedakan konteks kostum/tempat.
