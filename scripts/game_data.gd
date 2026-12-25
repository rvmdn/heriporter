class_name GameData
extends RefCounted

## Data campaign MVP. Nama tempat/NPC/Raja Iblis versi game = PROPOSED,
## bukan canon terkunci Series Bible animasi.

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
	"tas": {"label": "Tas Porter", "desc": "+5 kg kapasitas\nper level. Kerusakan\npaket -6% per level.",
		"costs": [80, 160, 300, 500]},
	"sepatu": {"label": "Sepatu Angin", "desc": "Pindah lajur +12%\nper level. Stamina\n+15 per level.",
		"costs": [80, 160, 300, 500]},
	"jubah": {"label": "Jubah Pelindung", "desc": "Kerusakan -8%\nuntuk setiap level.",
		"costs": [100, 200, 360, 560]},
}

const SKILLS := {
	"dash": {"level": 2, "label": "Dash Porter", "desc": "Melaju sebentar dan kebal tabrakan."},
	"shield": {"level": 4, "label": "Perisai Paket", "desc": "Menahan satu tabrakan berikutnya."},
	"throw": {"level": 6, "label": "Lempar Paket", "desc": "Menghancurkan rintangan di depan lajumu."},
}

const OBSTACLE_DAMAGE := {
	"car": 18.0, "truck": 22.0, "cone": 8.0, "hole": 12.0,
	"slime": 10.0, "goblin": 16.0, "trap": 14.0, "cart": 18.0, "fireball": 20.0,
}


static func _s(id: int, title: String, world: String, ptype: String, event: String,
		distance: float, time_limit: float, speed: float, spawn: float,
		reward: int, xp: int, weight: int, intro: String, outro: String,
		tutorial: String = "") -> Dictionary:
	return {
		"id": id, "title": title, "world": world, "type": ptype, "event": event,
		"distance": distance, "time": time_limit, "speed": speed, "spawn": spawn,
		"reward": reward, "xp": xp, "weight": weight, "intro": intro,
		"outro": outro, "tutorial": tutorial,
	}


static func stages() -> Array:
	var list: Array = []
	# --- PROLOG: dunia nyata (tutorial) ---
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
	# --- ISEKAI: mulai dari Lv.0 ---
	list.append(_s(4, "Quest Pertama: Desa Embun", "isekai", "reguler", "none",
		900, 67, 16, 1.7, 50, 60, 4,
		"Kepala Desa: \"Kau porter baru? Antar roti ini ke rumah di ujung desa. Pelan-pelan saja.\"",
		"Kepala Desa: \"Sampai juga. Untuk pemula Lv.0, tidak buruk.\"",
		"Di dunia ini kau mulai dari Lv.0: tanpa motor, tanpa skill."))
	list.append(_s(5, "Slime di Jalan Setapak", "isekai", "reguler", "none",
		950, 67, 17, 1.5, 60, 70, 5,
		"Petani: \"Hati-hati, slime lagi banyak. Mereka tidak galak, cuma lengket.\"",
		"Petani: \"Paketnya bersih. Kerja bagus, Nak.\""))
	list.append(_s(6, "Obat untuk Kota Batu", "isekai", "mendesak", "checkpoint",
		1000, 73, 18, 1.4, 85, 80, 6,
		"Tabib: \"Obat ini ditunggu sebelum gelap. Lewati pos bendera, mereka akan membantumu.\"",
		"Tabib: \"Tepat waktu. Pasienku bisa tidur nyenyak malam ini.\""))
	list.append(_s(7, "Guci dari Hutan Pinus", "isekai", "rapuh", "none",
		1000, 69, 17, 1.4, 90, 85, 7,
		"Pengrajin: \"Isinya guci pesanan orang. Tolong, jalannya yang halus saja.\"",
		"Pengrajin: \"Utuh! Tanganku sampai gemetar membukanya.\""))
	list.append(_s(8, "Hujan di Sungai Jernih", "isekai", "reguler", "rain",
		1050, 69, 18, 1.35, 95, 90, 8,
		"Nelayan: \"Hujan begini jembatan licin. Jangan ngebut, Porter.\"",
		"Nelayan: \"Basah kuyup tapi sampai. Ini ikan kering buatmu.\""))
	list.append(_s(9, "Bayar di Gerbang Pasar", "isekai", "reguler", "cod",
		1100, 72, 18, 1.3, 100, 95, 9,
		"Pedagang: \"Bayarnya di tempat ya. Koinnya jangan sampai kurang.\"",
		"Pedagang: \"Pas. Kau porter yang bisa dipercaya.\""))
	list.append(_s(10, "Peta yang Bergeser", "isekai", "rapuh", "pin_shift",
		950, 71, 18, 1.28, 115, 100, 10,
		"Penjaga Peta: \"Penanda di peta kadang pindah sendiri. Kabut sihir, biasa.\"",
		"Penjaga Peta: \"Kau tetap menemukan rumahnya. Hebat.\""))
	list.append(_s(11, "Goblin Minta Jatah", "isekai", "reguler", "none",
		1150, 72, 19, 1.22, 120, 105, 11,
		"Kurir Senior: \"Goblin di bukit suka menghadang. Jangan berhenti, tetap jalan.\"",
		"Kurir Senior: \"Lewat juga. Mereka memang cuma berani gaya.\""))
	list.append(_s(12, "Surat untuk Menara", "isekai", "mendesak", "checkpoint",
		1200, 78, 20, 1.18, 140, 110, 12,
		"Penyihir Muda: \"Surat ini harus sampai sebelum rapat menara dimulai!\"",
		"Penyihir Muda: \"Pas sekali. Kau menyelamatkan beasiswaku.\""))
	list.append(_s(13, "Jebakan di Hutan Kabut", "isekai", "rapuh", "rain",
		1150, 71, 19, 1.15, 150, 115, 13,
		"Pemburu: \"Lingkaran ungu itu jebakan sihir. Injak sekali, paketmu yang kena.\"",
		"Pemburu: \"Bersih. Kau mulai seperti porter sungguhan.\""))
	list.append(_s(14, "Gerobak Pasar Lampion", "isekai", "reguler", "gate",
		1250, 74, 20, 1.12, 155, 120, 14,
		"Panitia Festival: \"Aku menunggu di gerbang lampion. Masuk dari lajur yang kutandai ya.\"",
		"Panitia Festival: \"Lampionnya bisa dinyalakan tepat waktu!\""))
	list.append(_s(15, "Besi dari Desa Tambang", "isekai", "reguler", "none",
		1250, 74, 20, 1.08, 165, 125, 16,
		"Pandai Besi: \"Besi ini berat. Tasmu kuat? Kalau tidak, jalannya pelan saja.\"",
		"Pandai Besi: \"Kuat juga bahumu. Ini koin tambahannya.\""))
	list.append(_s(16, "Ramuan Danau Cermin", "isekai", "rapuh", "pin_shift",
		1100, 74, 20, 1.05, 180, 130, 15,
		"Alkemis: \"Ramuan ini berubah warna kalau terguncang. Pelan-pelan ya.\"",
		"Alkemis: \"Warnanya tetap jernih. Sempurna.\""))
	list.append(_s(17, "Undangan Kota Pelabuhan", "isekai", "mendesak", "cod",
		1300, 81, 21, 1.0, 200, 140, 16,
		"Kapten Kapal: \"Undangan ini dibayar di tempat. Kapalku berangkat saat pasang.\"",
		"Kapten Kapal: \"Koin pas, surat sampai. Sampai jumpa, Porter.\""))
	list.append(_s(18, "Jembatan Akar Runtuh", "isekai", "reguler", "rain",
		1350, 75, 21, 0.98, 210, 150, 17,
		"Penjaga Jembatan: \"Sebagian papan sudah lapuk. Ikuti lajur yang aman.\"",
		"Penjaga Jembatan: \"Lewat dengan selamat. Desa seberang berutang padamu.\""))
	list.append(_s(19, "Paket Segel Terakhir", "isekai", "rapuh", "gate",
		1400, 74, 22, 0.94, 240, 170, 18,
		"Utusan Kerajaan: \"Paket segel ini satu-satunya yang bisa melukai Raja Iblis. Bawa ke gerbang istana.\"",
		"Utusan Kerajaan: \"Segelnya utuh. Sekarang, hadapi dia, Porter.\""))
	list.append(_s(20, "Istana Raja Iblis", "boss", "reguler", "none",
		0, 0, 20, 1.5, 500, 250, 0,
		"Raja Iblis: \"Porter kecil berani masuk istanaku? Antar paketmu ke neraka!\"",
		"Raja Iblis: \"Tidak mungkin... dikalahkan tukang antar paket...\"",
		"Ambil segel, tunggu inti terbuka, LEMPAR!"))
	return list


static func stage_by_id(id: int) -> Dictionary:
	for s in stages():
		if int(s["id"]) == id:
			return s
	return stages()[0]


static func xp_needed(level: int) -> int:
	# XP kumulatif untuk naik dari level -> level+1
	return 60 + level * 40


static func level_from_xp(xp: int) -> int:
	var level := 0
	var rest := xp
	while rest >= xp_needed(level):
		rest -= xp_needed(level)
		level += 1
	return level


static func daily_stage(date_str: String) -> Dictionary:
	# Deterministik per tanggal: tanggal sama -> order sama.
	var h := 0
	for i in date_str.length():
		h = (h * 31 + date_str.unicode_at(i)) % 1000003
	var types := ["reguler", "mendesak", "rapuh"]
	var events := ["none", "cod", "rain", "checkpoint", "gate", "pin_shift"]
	var places := ["Desa Embun", "Kota Batu", "Pasar Lampion", "Danau Cermin",
		"Hutan Pinus", "Kota Menara", "Desa Tambang", "Sungai Jernih"]
	var dtype: String = types[h % types.size()]
	var devent: String = events[(h / 7) % events.size()]
	var dist := 1050.0 + float(h % 5) * 60.0
	# Limit diskalakan dari jarak/tipe/event dengan rasio campaign yang sama,
	# termasuk pin bergeser dan overweight tanpa upgrade tas (12kg > 10kg).
	var nominal := dist / 20.0
	if devent == "pin_shift":
		nominal *= 1.15
	nominal /= 0.92
	var ratio := 1.16 if dtype == "mendesak" else (1.26 if dtype == "rapuh" else 1.20)
	var limit := nominal * ratio / float(PACKAGE_TYPES[dtype]["time_mult"])
	return _s(101, "Order Harian: " + places[h % places.size()], "isekai",
		dtype, devent, dist, ceil(limit), 20, 1.08, 190, 90, 12,
		"Guild Porter: \"Order harian hari ini sudah ditempel di papan. Semangat!\"",
		"Guild Porter: \"Order harian selesai. Besok ada lagi.\"")
