class_name GameData
extends RefCounted

## Data campaign. Nama tempat/NPC/Raja Iblis versi game = PROPOSED,
## bukan canon terkunci Series Bible animasi.
## v0.7.0: skill tree hybrid (15 node, 3 cabang) + draft 1-dari-3 tiap
## naik level + EXP menghindar. Spesifikasi: docs/SKILL-TREE.md.
## Heri HANYA punya skill kabur porter, tanpa serangan sama sekali
## (v0.10: lempar segel boss dihapus; final boss pola bertahan +
## meter Dimensional Teleport). Lempar Paket lama menjadi Lempar
## Pengalih (mengalihkan musuh, tidak menghancurkan).

const PACKAGE_TYPES := {
	"reguler": {"label": "Reguler", "reward_mult": 1.0, "time_mult": 1.0, "damage_mult": 1.0,
		"desc": "Paket biasa. Antar sampai, kondisi dijaga."},
	"mendesak": {"label": "Mendesak", "reward_mult": 1.8, "time_mult": 0.90, "damage_mult": 1.0,
		"desc": "Timer ketat, bayaran besar."},
	"rapuh": {"label": "Rapuh", "reward_mult": 1.5, "time_mult": 1.05, "damage_mult": 2.2,
		"desc": "Tabrakan merusak kondisi jauh lebih besar."},
}

const EVENTS := {
	"none": {"label": "-", "desc": ""},
	"pin_shift": {"label": "Pin Bergeser", "desc": "Penanda tujuan bergeser di tengah jalan: jarak bertambah."},
	"cod": {"label": "COD / Bayar di Tempat", "desc": "Kumpulkan minimal 3 koin di jalan untuk uang pas."},
	"rain": {"label": "Hujan", "desc": "Jalan licin: pindah lajur lebih lambat."},
	"checkpoint": {"label": "Paket Mendesak", "desc": "Lewati bendera pos untuk +3 detik."},
	"gate": {"label": "Menunggu di Gerbang", "desc": "Selesaikan di lajur gerbang yang ditandai."},
}

const UPGRADES := {
	"tas": {"label": "Tas Porter", "desc": "+5 kg kapasitas, slot\ntas terbuka 12→40.\nKerusakan -6%/level.",
		"costs": [80, 160, 300, 500]},
	"sepatu": {"label": "Sepatu Angin", "desc": "Pindah lajur +12%\nper level. Stamina\n+15 per level.",
		"costs": [80, 160, 300, 500]},
	"jubah": {"label": "Jubah Pelindung", "desc": "Kerusakan -8%\nuntuk setiap level.",
		"costs": [100, 200, 360, 560]},
}

# ---------------------------------------------------------------- skill tree
# 3 cabang x 5 node. Tidak ada tombol aktif baru: node baru adalah pasif
# atau evolusi/modifikasi 3 slot aktif yang sudah ada (gerak/perisai/
# pengalih). "desc" = teks kartu draft untuk pemain (angka persis),
# "short" = ringkasan layar skill tree.
const BRANCHES := {
	"kabur": {"label": "Kabur Cepat", "icon": "💨", "color": "14707a",
		"desc": "Kecepatan, Dash, dan evolusi Teleportasi."},
	"licin": {"label": "Licin / Mengelak", "icon": "🍃", "color": "6e3e96",
		"desc": "Nyaris, nyaris sempurna, dan slow-mo."},
	"tangguh": {"label": "Porter Tangguh", "icon": "🎒", "color": "8a5a24",
		"desc": "Perisai, daya tahan paket, pengalih perhatian."},
}

const SKILL_TREE := {
	"dash_porter": {"label": "Dash Porter", "branch": "kabur", "prereq": [],
		"level": 1, "type": "aktif", "icon": "💨",
		"desc": "Melaju kebal tabrakan 0,65 detik. Biaya 35 stamina. Nanti bisa berevolusi jadi Teleportasi.",
		"short": "Melaju kebal 0,65 dtk"},
	"langkah_seribu": {"label": "Langkah Seribu", "branch": "kabur",
		"prereq": ["dash_porter"], "level": 2, "type": "pasif", "icon": "👟",
		"desc": "Pindah lajur 15% lebih cepat. Biaya Dash turun 35 → 28 stamina. (Potongan biaya Dash hangus bila Dash berevolusi jadi Teleportasi.)",
		"short": "Lajur +15%, Dash 28 stamina"},
	"teleportasi": {"label": "Teleportasi", "branch": "kabur",
		"prereq": ["dash_porter"], "level": 5, "type": "evolusi", "icon": "🌀",
		"desc": "Dash berevolusi: blink seketika melewati rintangan di lajumu, kebal 0,35 detik. Biaya 40 stamina, cooldown 4 detik. Dash biasa tidak lagi tersedia.",
		"short": "Blink lewati rintangan"},
	"portal_hemat": {"label": "Portal Hemat", "branch": "kabur",
		"prereq": ["teleportasi"], "level": 7, "type": "pasif", "icon": "🔮",
		"desc": "Teleportasi lebih hemat: biaya 40 → 32 stamina, cooldown 4,0 → 3,2 detik.",
		"short": "Teleport hemat 32 stamina"},
	"jejak_portal": {"label": "Jejak Portal", "branch": "kabur",
		"prereq": ["portal_hemat"], "level": 9, "type": "pasif", "icon": "✨",
		"desc": "Blink menembus musuh mengembalikan 20 stamina (1x per cooldown). Kebal sesudah blink 0,35 → 0,50 detik.",
		"short": "Blink tembus: +20 stamina"},
	"insting_kurir": {"label": "Insting Kurir", "branch": "licin", "prereq": [],
		"level": 1, "type": "pasif", "icon": "👁️",
		"desc": "Nyaris sempurna lebih lebar dan slow-mo-nya lebih lama (0,45 → 0,60 detik). Lebih mudah memicu EXP terbesar.",
		"short": "Nyaris sempurna lebih lebar"},
	"badan_licin": {"label": "Badan Licin", "branch": "licin",
		"prereq": ["insting_kurir"], "level": 3, "type": "pasif", "icon": "💧",
		"desc": "Tabrakan lebih sulit mengenai Heri (ambang 86 → 74 px). Hujan tidak selicin biasanya saat pindah lajur.",
		"short": "Sulit ditabrak, hujan ringan"},
	"refleks_nyaris": {"label": "Refleks Nyaris", "branch": "licin",
		"prereq": ["insting_kurir"], "level": 4, "type": "pasif", "icon": "⚡",
		"desc": "Menghindar nyaris mengembalikan 8 stamina; nyaris sempurna 14 stamina. Cooldown gabungan 2 detik.",
		"short": "Nyaris +8, sempurna +14"},
	"bayangan_paket": {"label": "Bayangan Paket", "branch": "licin",
		"prereq": ["badan_licin", "refleks_nyaris"], "level": 6,
		"type": "pasif", "icon": "◐",
		"desc": "Nyaris sempurna memberi kebal 0,60 detik dan kecepatan rute +25% selama 1 detik.",
		"short": "Sempurna: kebal + ngebut"},
	"tak_terpegang": {"label": "Tak Terpegang", "branch": "licin",
		"prereq": ["bayangan_paket"], "level": 8, "type": "pasif", "icon": "✦",
		"desc": "3x nyaris sempurna dalam 10 detik: tabrakan berikutnya dinegasikan gratis. Cooldown 25 detik.",
		"short": "3 sempurna = 1 tabrakan gratis"},
	"perisai_paket": {"label": "Perisai Paket", "branch": "tangguh", "prereq": [],
		"level": 1, "type": "aktif", "icon": "🛡️",
		"desc": "Menahan 1 tabrakan berikutnya, lalu kebal 1,2 detik. Biaya 40 stamina, cooldown 8 detik.",
		"short": "Tahan 1 tabrakan"},
	"tas_tahan_banting": {"label": "Tas Tahan Banting", "branch": "tangguh",
		"prereq": ["perisai_paket"], "level": 3, "type": "pasif", "icon": "🎒",
		"desc": "Kerusakan kondisi paket -15% (total pengurangan dari semua sumber maks -45%).",
		"short": "Kerusakan paket -15%"},
	"lempar_pengalih": {"label": "Lempar Pengalih", "branch": "tangguh",
		"prereq": ["perisai_paket"], "level": 5, "type": "aktif", "icon": "📦",
		"desc": "Lempar paket kosong: musuh/rintangan terdekat di lajumu teralihkan 2,5 detik dan tidak bisa menabrak. Tidak menghancurkan, tanpa koin/EXP. Biaya 25 stamina, cooldown 6 detik.",
		"short": "Alihkan musuh 2,5 dtk"},
	"bahu_baja": {"label": "Bahu Baja", "branch": "tangguh",
		"prereq": ["tas_tahan_banting"], "level": 6, "type": "pasif", "icon": "💪",
		"desc": "Kapasitas +5 kg, penalti kelebihan beban hilang, dan perlambatan sesudah tabrakan separuhnya (1,0 → 0,5 detik).",
		"short": "Kapasitas +5 kg, bebas penalti"},
	"perisai_berlapis": {"label": "Perisai Berlapis", "branch": "tangguh",
		"prereq": ["perisai_paket", "bahu_baja"], "level": 8,
		"type": "evolusi", "icon": "🧥",
		"desc": "Perisai Paket lebih hemat: 40 → 30 stamina, cooldown 8 → 5 detik. Saat pecah mengembalikan 15 stamina dan kebal 1,6 detik. Tetap menahan tepat 1 tabrakan.",
		"short": "Perisai hemat 30 stamina"},
}

const FILLERS := {
	"filler_koin": {"label": "Upah Lembur", "branch": "", "type": "pengisi",
		"icon": "🪙", "desc": "+60 koin langsung. Guild menghargai kerja lemburmu.",
		"short": "+60 koin"},
	"filler_stamina": {"label": "Napas Cadangan", "branch": "", "type": "pengisi",
		"icon": "🫁", "desc": "Stamina maksimum +5 permanen (maks 4 tumpuk, total stamina maks dibatasi 180).",
		"short": "Stamina maks +5 permanen"},
	"filler_pulih": {"label": "Istirahat Sebentar", "branch": "", "type": "pengisi",
		"icon": "🍵", "desc": "Kondisi paket/HP pulih +20% saat itu juga. Di luar rute diganti +40 koin.",
		"short": "Pulihkan kondisi +20%"},
}

const OBSTACLE_DAMAGE := {
	"car": 18.0, "truck": 22.0, "cone": 8.0, "hole": 12.0,
	"slime": 10.0, "goblin": 16.0, "wolf": 14.0, "bandit": 18.0,
	"knife": 12.0, "trap": 14.0, "cart": 18.0, "golem": 24.0,
	"wizard": 16.0, "guard": 22.0, "fireball": 20.0,
	"rock": 18.0, "rubble": 12.0, "bolt": 16.0, "sweep": 18.0, "meteor": 16.0,
	"jellyfish": 14.0, "shark": 20.0, "whirlpool": 16.0, "reef": 18.0,
}

const DODGE_EXP := {
	"clean": 4, "near": 7, "perfect": 12, "dash": 10, "teleport": 10,
}
const ENEMY_EXP_MULT := {
	"slime": 1.0, "goblin": 1.2, "wolf": 1.35, "bandit": 1.5, "knife": 1.5,
	"trap": 1.6, "wizard": 1.6, "golem": 1.7, "guard": 1.9,
	"fireball": 1.5, "rock": 1.7, "sweep": 1.6, "meteor": 1.5,
	"cart": 0.6, "hole": 0.6,
	"car": 0.6, "truck": 0.6, "cone": 0.6,
}
const DODGE_SOFT_1 := 80
const DODGE_SOFT_2 := 120
const DODGE_HARD_CAP := 130
const DODGE_BOSS_CAP := 60
const DODGE_STAGE_UNCLEARED_CAP := 120


static func node_info(id: String) -> Dictionary:
	if SKILL_TREE.has(id):
		return SKILL_TREE[id]
	return FILLERS.get(id, {})


static func is_filler(id: String) -> bool:
	return FILLERS.has(id)


static func eligible_nodes(owned: Array, level: int) -> Array:
	var out: Array = []
	for id in SKILL_TREE.keys():
		if owned.has(id):
			continue
		var info: Dictionary = SKILL_TREE[id]
		if level < int(info["level"]):
			continue
		var ok := true
		for pre in info["prereq"]:
			if not owned.has(pre):
				ok = false
				break
		if ok:
			out.append(id)
	return out


static func node_weight(id: String) -> int:
	var info: Dictionary = SKILL_TREE[id]
	if (info["prereq"] as Array).is_empty():
		return 4
	if str(info["type"]) in ["aktif", "evolusi"]:
		return 3
	return 2


static func _available_fillers(filler_counts: Dictionary, in_route: bool,
		condition: float) -> Array:
	var out: Array = ["filler_koin"]
	if int(filler_counts.get("filler_stamina", 0)) < 4:
		out.append("filler_stamina")
	if not in_route or condition < 100.0:
		out.append("filler_pulih")
	return out


static func draft_offer(owned: Array, level: int, run_seed: int,
		draft_count: int, draft_miss: Dictionary,
		filler_counts: Dictionary = {}, in_route: bool = false,
		condition: float = 100.0) -> Array:
	# Penawaran 3 kartu seeded: draft yang sama selalu menawarkan kartu
	# yang sama (anti save-scum, digabung pending_draft di save).
	# Pool 1-2 node: node itu SELALU ditawarkan, sisa slot kartu pengisi.
	var pool := eligible_nodes(owned, level)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs(run_seed * 1000003 + draft_count * 9176 + level * 131 + 7))
	var offer: Array = []
	if pool.size() <= 3:
		offer = pool.duplicate()
	else:
		var pity := ""
		var pity_miss := -1
		for id in pool:
			var miss := int(draft_miss.get(id, 0))
			var threshold := 2 if id == "teleportasi" else 3
			if str(SKILL_TREE[id]["type"]) in ["aktif", "evolusi"] \
					and miss >= threshold and miss > pity_miss:
				pity = id
				pity_miss = miss
		var rest := pool.duplicate()
		if pity != "":
			offer.append(pity)
			rest.erase(pity)
		while offer.size() < 3 and not rest.is_empty():
			var total := 0
			for id in rest:
				total += node_weight(id)
			var roll := rng.randi_range(1, total)
			var picked: String = rest[rest.size() - 1]
			for id in rest:
				roll -= node_weight(id)
				if roll <= 0:
					picked = id
					break
			offer.append(picked)
			rest.erase(picked)
	if offer.size() < 3:
		var fillers := _available_fillers(filler_counts, in_route, condition)
		for i in range(fillers.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp: Variant = fillers[i]
			fillers[i] = fillers[j]
			fillers[j] = tmp
		for f in fillers:
			if offer.size() >= 3:
				break
			offer.append(f)
	while offer.size() < 3:
		offer.append("filler_koin")
	return offer


static func update_draft_miss(draft_miss: Dictionary, pool: Array,
		offer: Array) -> Dictionary:
	var out := draft_miss.duplicate()
	for id in pool:
		if offer.has(id):
			out.erase(id)
		else:
			out[id] = int(out.get(id, 0)) + 1
	return out


static func dodge_exp(category: String, kind: String, route_so_far: int,
		multiplier: float, hard_cap: int = DODGE_HARD_CAP) -> int:
	if multiplier <= 0.0 or route_so_far >= hard_cap:
		return 0
	var base := float(DODGE_EXP.get(category, 0)) \
		* float(ENEMY_EXP_MULT.get(kind, 1.0))
	var amount := int(floor(base + 0.5))
	if amount < 1:
		amount = 1
	var tier := 1.0
	if route_so_far >= DODGE_SOFT_2:
		tier = 0.25
	elif route_so_far >= DODGE_SOFT_1:
		tier = 0.5
	amount = int(floor(float(amount) * tier * multiplier + 0.5))
	if amount < 1 and multiplier >= 1.0:
		amount = 1
	return mini(amount, hard_cap - route_so_far)


# Rute stage 4-19 (PROPOSED versi game) + pool spawn berbobot.
# Jenjang: slime -> goblin -> serigala (9) -> bandit (11)
# -> penyihir (15) -> pengawal Raja Iblis (17) -> boss (20).
# v0.10: golem KELUAR dari pool spawn biasa; ia bos besar menghadang
# bos besar stage 10 (arena 3 track, lewat hanya via blink).
const ROUTES := {
	4: {"origin": "Desa Embun", "forest": "Jalan Setapak Embun",
		"destination": "Rumah Ujung Desa Embun",
		"enemy_pool": [["slime", 3], ["hole", 1]]},
	5: {"origin": "Desa Embun", "forest": "Hutan Pinus Muda",
		"destination": "Ladang Petani",
		"enemy_pool": [["slime", 4], ["hole", 1]]},
	6: {"origin": "Ladang Petani", "forest": "Hutan Pinus",
		"destination": "Kota Batu",
		"enemy_pool": [["slime", 3], ["goblin", 1], ["hole", 1]]},
	7: {"origin": "Kota Batu", "forest": "Hutan Pinus Tua",
		"destination": "Bengkel Pengrajin",
		"enemy_pool": [["slime", 2], ["goblin", 2], ["hole", 1]]},
	8: {"origin": "Bengkel Pengrajin", "forest": "Tepi Sungai Jernih",
		"destination": "Dermaga Nelayan",
		"enemy_pool": [["slime", 2], ["goblin", 2], ["hole", 1]]},
	9: {"origin": "Dermaga Nelayan", "forest": "Hutan Sungai",
		"destination": "Gerbang Pasar Lampion",
		"enemy_pool": [["goblin", 3], ["slime", 2], ["wolf", 1], ["hole", 1]]},
	10: {"origin": "Pasar Lampion", "forest": "Hutan Kabut Tipis",
		"destination": "Rumah Penjaga Peta",
		"enemy_pool": [["goblin", 3], ["wolf", 2], ["trap", 1]]},
	11: {"origin": "Rumah Penjaga Peta", "forest": "Jalan Paving Pasar",
		"destination": "Pos Kurir Senior",
		"enemy_pool": [["cart", 3], ["walker", 2], ["hole", 1]]},
	12: {"origin": "Pos Kurir Senior", "forest": "Jalan Paving Menara",
		"destination": "Kota Menara",
		"enemy_pool": [["cart", 3], ["walker", 2], ["hole", 1]]},
	13: {"origin": "Kota Menara", "forest": "Hutan Kabut",
		"destination": "Pondok Pemburu",
		"enemy_pool": [["bandit", 3], ["wolf", 2], ["trap", 2], ["hole", 1]]},
	14: {"origin": "Pondok Pemburu", "forest": "Jalan Paving Lampion",
		"destination": "Gerbang Festival Pasar Lampion",
		"enemy_pool": [["cart", 4], ["walker", 2], ["hole", 1]]},
	15: {"origin": "Pasar Lampion", "forest": "Hutan Tambang",
		"destination": "Desa Tambang",
		"enemy_pool": [["wizard", 2], ["bandit", 3], ["trap", 1]]},
	16: {"origin": "Desa Tambang", "forest": "Hutan Danau",
		"destination": "Danau Cermin",
		"enemy_pool": [["wizard", 3], ["bandit", 2], ["trap", 1], ["hole", 1]]},
	17: {"origin": "Danau Cermin", "forest": "Hutan Pelabuhan",
		"destination": "Kota Pelabuhan",
		"enemy_pool": [["wizard", 2], ["bandit", 2], ["guard", 1]]},
	18: {"origin": "Kota Pelabuhan", "forest": "Jembatan Akar",
		"destination": "Desa Seberang Akar",
		"enemy_pool": [["guard", 3], ["wizard", 2], ["bandit", 1]]},
	19: {"origin": "Desa Seberang Akar", "forest": "Hutan Gerbang Istana",
		"destination": "Gerbang Istana Kerajaan",
		"enemy_pool": [["guard", 4], ["wizard", 3], ["bandit", 1]]},
	# Stage 21 pasca Stage 20 (keputusan Guren 2026-12-28): laut
	# kepulauan Artanusa, Heri renang. Nama desa tujuan PROPOSED.
	21: {"origin": "Dermaga Kota Pelabuhan", "forest": "Laut Artanusa",
		"destination": "Desa Karang Sari",  # nama PROPOSED (codex)
		"enemy_pool": [["jellyfish", 3], ["reef", 2],
			["whirlpool", 2], ["shark", 1]]},
}


static func _s(id: int, title: String, world: String, ptype: String, event: String,
		distance: float, time_limit: float, speed: float, spawn: float,
		reward: int, xp: int, weight: int, intro: String, outro: String,
		tutorial: String = "", terrain: String = "") -> Dictionary:
	var st := {
		"id": id, "title": title, "world": world, "type": ptype, "event": event,
		"terrain": terrain,
		"distance": distance, "time": time_limit, "speed": speed, "spawn": spawn,
		"reward": reward, "xp": xp, "weight": weight, "intro": intro,
		"outro": outro, "tutorial": tutorial,
		"origin": "", "forest": "", "destination": "", "enemy_pool": [],
	}
	if ROUTES.has(id):
		var r: Dictionary = ROUTES[id]
		st["origin"] = r["origin"]
		st["forest"] = r["forest"]
		st["destination"] = r["destination"]
		st["enemy_pool"] = r["enemy_pool"]
	return st


static func route_text(st: Dictionary) -> String:
	if str(st.get("origin", "")) == "":
		return ""
	return "%s → %s → %s" % [st["origin"], st["forest"], st["destination"]]


static func stages() -> Array:
	var list: Array = []
	list.append(_s(1, "Order Pertama: Gang Melati", "real", "reguler", "none",
		1000, 61, 20, 1.9, 40, 0, 3,
		"Bu Sari: \"Mas Heri, paketnya titip di pos satpam aja ya, saya lagi di jalan.\"",
		"Bu Sari: \"Makasih ya, Mas. Fotonya sudah masuk.\"",
		"Geser / ketuk kiri-kanan layar untuk pindah lajur."))
	list.append(_s(2, "Macet di Perempatan", "real", "reguler", "none",
		1150, 66, 21, 1.55, 55, 0, 4,
		"Pak Dedi: \"Santai aja, Mas, yang penting paketnya utuh.\"",
		"Pak Dedi: \"Nah, masih mulus. Bintang lima buat Mas.\"",
		"Tabrakan menurunkan kondisi paket!"))
	list.append(_s(3, "Paket Terakhir Sore Ini", "real", "mendesak", "cod",
		1250, 75, 22, 1.35, 80, 0, 5,
		"Mbak Rina: \"COD ya, Mas. Saya tunggu di depan gang, uangnya sudah saya siapin.\"",
		"Mbak Rina: \"Pas banget. Makasih, Mas Heri.\"",
		"Order COD: kumpulkan 3 koin di jalan supaya uangnya pas."))
	# ISEKAI Lv.0. EXP penyelesaian dipotong +-60% dari v0.6.0;
	# sumber EXP utama sekarang menghindar (docs/SKILL-TREE.md).
	list.append(_s(4, "Quest Pertama: Desa Embun", "isekai", "reguler", "none",
		900, 67, 16, 1.7, 50, 24, 4,
		"Wanita Desa: \"Rumah ujung desa, yang pagarnya miring. Rotinya jangan sampai remuk ya.\"",
		"Kepala Desa: \"Roti dari rumah seberang? Sampai juga. Untuk pemula, tidak buruk.\"",
		"Di dunia ini kau mulai dari Lv.0: tanpa motor, tanpa skill. Menghindar memberi EXP!"))
	list.append(_s(5, "Slime di Jalan Setapak", "isekai", "reguler", "none",
		950, 67, 17, 1.5, 60, 28, 5,
		"Petani: \"Hati-hati, di ujung jalan ada Slime Besar. Dia melompat ke arah yang bergerak — menghindar saja, jangan dilawan.\"",
		"Petani: \"Kau melewati Slime Besar itu?! Paketnya bersih. Kerja bagus, Nak.\""))
	list.append(_s(6, "Obat untuk Kota Batu", "isekai", "mendesak", "checkpoint",
		1000, 73, 18, 1.4, 85, 32, 6,
		"Tabib: \"Obat ini ditunggu sebelum gelap. Lewati pos bendera, mereka akan membantumu.\"",
		"Keluarga Pasien: \"Obatnya sampai sebelum gelap. Terima kasih, Porter. Malam ini dia bisa tidur nyenyak.\""))
	list.append(_s(7, "Guci dari Hutan Pinus", "isekai", "rapuh", "none",
		1000, 69, 17, 1.4, 90, 34, 7,
		"Pengrajin: \"Isinya guci pesanan orang. Tolong jangan sampai terguncang di jalan.\"",
		"Pemesan Guci: \"Utuhnya... tanganku sampai gemetar membukanya. Terima kasih.\""))
	list.append(_s(8, "Hujan di Sungai Jernih", "isekai", "reguler", "rain",
		1050, 69, 18, 1.35, 95, 36, 8,
		"Nelayan: \"Hujan begini jembatan licin. Jangan ngebut, Porter.\"",
		"Nelayan: \"Basah kuyup tapi sampai. Ini ikan kering buatmu.\""))
	list.append(_s(9, "Bayar di Gerbang Pasar", "isekai", "reguler", "cod",
		1100, 72, 18, 1.3, 100, 38, 9,
		"Pedagang: \"Bayarnya di tempat ya. Oh iya — serigala di hutan itu suka menerjang menyamping. Tunggu aba-abanya dulu.\"",
		"Pedagang: \"Pas. Kau porter yang bisa dipercaya.\""))
	list.append(_s(10, "Peta yang Bergeser", "isekai", "rapuh", "pin_shift",
		950, 71, 18, 1.28, 115, 40, 10,
		"Penjaga Peta: \"Penanda di peta kadang pindah sendiri. Dan hati-hati: Golem raksasa menghadang ujung hutan kabut, menutup semua lajur.\"",
		"Pemilik Rumah: \"Penandanya pindah-pindah, tapi kau tetap sampai. Hebat juga hidungmu, Porter.\""))
	list.append(_s(11, "Jalan Paving Pasar", "isekai", "reguler", "none",
		1150, 72, 19, 1.22, 120, 42, 11,
		"Kurir Senior: \"Jalan paving lagi ditutup parade. Gerobak sama pejalan kaki di mana-mana — jangan sampai nabrak orang.\"",
		"Pedagang Pasar: \"Lewat juga di tengah parade begini. Paketnya aman. Makasih, Porter.\""))
	list.append(_s(12, "Surat untuk Menara", "isekai", "mendesak", "checkpoint",
		1200, 78, 20, 1.18, 140, 44, 12,
		"Penyihir Muda: \"Surat ini harus sampai sebelum rapat menara dimulai. Kalau telat, beasiswaku hangus!\"",
		"Guru Menara: \"Suratnya masuk sebelum rapat. Beasiswa anak itu aman. Terima kasih, Porter.\""))
	list.append(_s(13, "Jebakan di Hutan Kabut", "isekai", "rapuh", "rain",
		1150, 71, 19, 1.15, 150, 46, 13,
		"Pemburu: \"Lingkaran ungu itu sisa jebakan sihir liar. Bandit di kabut makin berani, jangan lengah.\"",
		"Pemburu: \"Bersih. Jebakan ungu itu biasanya nyangkut di kaki porter yang baru pertama lewat.\""))
	list.append(_s(14, "Gerobak Pasar Lampion", "isekai", "reguler", "gate",
		1250, 74, 20, 1.12, 155, 48, 14,
		"Panitia Festival: \"Lampionnya jangan sampai penyok. Aku nunggu di gerbang — masuk dari lajur yang kutandai ya.\"",
		"Panitia Festival: \"Lampionnya bisa dinyalakan tepat waktu!\""))
	list.append(_s(15, "Besi dari Desa Tambang", "isekai", "reguler", "none",
		1250, 74, 20, 1.08, 165, 50, 16,
		"Pandai Besi: \"Penyihir Liar menghadang ujung hutan tambang. Ia mengisi sihir lalu menembak lajumu — pindah sesudah tanda serunya muncul.\"",
		"Kepala Bengkel Seberang: \"Besinya sampai. Akhir-akhir ini penyihir itu memang cuma menghadang kiriman besi kami.\""))
	list.append(_s(16, "Ramuan Danau Cermin", "isekai", "rapuh", "pin_shift",
		1100, 74, 20, 1.05, 180, 52, 15,
		"Alkemis: \"Ramuan ini berubah warna kalau terguncang. Pelan-pelan ya.\"",
		"Perawat Danau: \"Warnanya tetap jernih. Bagus, nggak terguncang di jalan.\""))
	list.append(_s(17, "Undangan Kota Pelabuhan", "isekai", "mendesak", "cod",
		1300, 81, 21, 1.0, 200, 56, 16,
		"Kapten Kapal: \"Undangan ini bayar di tempat. Di jalan ada patroli yang disebut pengawal Raja Iblis — tombaknya menyapu lajur sebelah, jangan salah menghindar.\"",
		"Kapten Kapal: \"Koin pas, surat sampai. Sampai jumpa, Porter.\""))
	list.append(_s(18, "Jembatan Akar Runtuh", "isekai", "reguler", "rain",
		1350, 75, 21, 0.98, 210, 60, 17,
		"Penjaga Jembatan: \"Sebagian papan sudah lapuk. Ikuti lajur yang aman.\"",
		"Kepala Desa Seberang: \"Lewat juga. Jembatannya memang sudah waktunya diganti — untung kau nggak ikut nyemplung.\""))
	list.append(_s(19, "Gerbang Istana", "isekai", "rapuh", "gate",
		1400, 74, 22, 0.94, 240, 68, 18,
		"Utusan Kerajaan: \"Bawa surat peringatan ini ke gerbang istana. Yang disebut pengawal Raja Iblis berpatroli di hutan gerbang, hati-hati.\"",
		"Penjaga Gerbang Istana: \"Suratnya kuterima. Dengar, Porter — sosok di dalam itu ucapannya berulang persis sama, tanduk kirinya lebih pendek. Hati-hati.\""))
	# Boss Stage 20 = mimic peniru Raja Iblis (keputusan Guren
	# 2026-12-28, menggantikan clone). Label sebelum reveal tetap
	# Raja Iblis (anti-spoiler). Ending pengganti portal gunung
	# masih OPEN — jangan kunci staging baru di sini.
	list.append(_s(20, "Istana Raja Iblis", "boss", "reguler", "none",
		0, 0, 20, 1.5, 500, 100, 0,
		"Raja Iblis: \"Porter kecil berani masuk istanaku? Antar paketmu ke neraka! Antar paketmu ke neraka!\"",
		"Mimic: \"Tidak... mungkin... antar paketmu... ke...\"",
		"Bertahan! Hindari serangan bertelegraph, isi meter Dimensional Teleport. Nyaris = meter lebih cepat!"))
	list.append(_s(21, "Renang ke Kepulauan", "isekai", "rapuh", "none",
		1400, 82, 20, 1.05, 300, 80, 12,
		"Nelayan Artanusa: \"Perahu kami kandas, Porter. Paket obat ini harus menyeberang hari ini juga. Kau... bisa renang, kan?\"",
		"Penjaga Desa Karang Sari: \"Kau renang menyeberangi laut demi paket ini? Duduk dulu. Tehnya kami yang antar.\"",
		"Laut semua: renang di jalur arus, hindari ubur-ubur, hiu, pusaran, dan karang. Paket di pelampung — jangan sampai tenggelam!",
		"sea"))
	return list


static func stage_by_id(id: int) -> Dictionary:
	for s in stages():
		if int(s["id"]) == id:
			return s
	return stages()[0]


static func xp_needed(level: int) -> int:
	# Kurva v0.7.0: 45 + 35L. Kumulatif Lv.1=45, Lv.5=575, Lv.9=1665.
	return 45 + level * 35


static func level_from_xp(xp: int) -> int:
	var level := 0
	var rest := maxi(xp, 0)
	while rest >= xp_needed(level):
		rest -= xp_needed(level)
		level += 1
	return level


static func xp_progress(xp: int) -> Array:
	var level := level_from_xp(xp)
	var base := 0
	for l in level:
		base += xp_needed(l)
	return [level, maxi(xp, 0) - base, xp_needed(level)]


static func daily_stage(date_str: String,
		unlocked_stage: int = 20) -> Dictionary:
	# Order Harian berskala progres (poin 1 Amani, PROPOSED otonom
	# v0.13.1): terbuka setelah Stage 4, tier pool/jarak/reward
	# mengikuti jenjang ROUTES, bukan pool boss-akhir untuk semua.
	# Hash tanggal tetap deterministik per tier.
	var h := 0
	for i in date_str.length():
		h = (h * 31 + date_str.unicode_at(i)) % 1000003
	var types := ["reguler", "mendesak", "rapuh"]
	var events := ["none", "cod", "rain", "checkpoint", "gate", "pin_shift"]
	var places := ["Desa Embun", "Kota Batu", "Pasar Lampion", "Danau Cermin",
		"Hutan Pinus", "Kota Menara", "Desa Tambang", "Sungai Jernih"]
	var dtype: String = types[h % types.size()]
	var devent: String = events[(h / 7) % events.size()]
	var pool: Array
	var dist: float
	var speed := 20.0
	var spawn := 1.08
	var reward := 190
	var xp := 40
	var weight := 12
	if unlocked_stage <= 6:
		pool = [["slime", 3], ["goblin", 2], ["hole", 1]]
		dist = 760.0 + float(h % 5) * 40.0
		speed = 17.0
		spawn = 1.45
		reward = 90
		xp = 24
		weight = 6
	elif unlocked_stage <= 11:
		pool = [["slime", 2], ["goblin", 3], ["wolf", 2], ["hole", 1]]
		dist = 920.0 + float(h % 5) * 40.0
		speed = 19.0
		spawn = 1.25
		reward = 130
		xp = 30
		weight = 10
	elif unlocked_stage <= 16:
		pool = [["goblin", 3], ["wolf", 2], ["bandit", 2], ["trap", 1]]
		dist = 1070.0 + float(h % 5) * 40.0
		speed = 20.0
		spawn = 1.15
		reward = 160
		xp = 36
		weight = 12
	else:
		pool = [["goblin", 3], ["wolf", 2], ["bandit", 2], ["trap", 1]]
		dist = 1050.0 + float(h % 5) * 60.0
	var nominal := dist / speed
	if devent == "pin_shift":
		nominal *= 1.15
	nominal /= 0.92
	var ratio := 1.16 if dtype == "mendesak" else (1.26 if dtype == "rapuh" else 1.20)
	var limit := nominal * ratio / float(PACKAGE_TYPES[dtype]["time_mult"])
	var st := _s(101, "Order Harian: " + places[h % places.size()], "isekai",
		dtype, devent, dist, ceil(limit), speed, spawn, reward, xp, weight,
		"Guild Porter: \"Order hari ini sudah ditempel di papan. Ambil yang sanggup saja, jangan dipaksa.\"",
		"Guild Porter: \"Selesai juga. Besok papan diisi lagi. Istirahat sana.\"")
	st["origin"] = "Guild Porter"
	st["forest"] = "Hutan Antar Desa"
	st["destination"] = places[h % places.size()]
	st["enemy_pool"] = pool
	return st
