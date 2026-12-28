class_name SaveManager
extends RefCounted

## Save lokal JSON di user://. Offline, tanpa akun, tanpa data pribadi.
## v0.7.0 (save_version 7): nodes_owned, draft seeded + pending_draft
## anti-reroll, antrean draft susulan, pity, pengisi, cap EXP per stage.
## Migrasi v0.6.0 -> v0.7.0 idempoten: skill lama menjadi node gratis,
## level tidak pernah turun, selisih level menjadi draft susulan.
## v0.13.3 (save_version 8): rating bintang 0..3 -> 0..5 ala kurir.
## Migrasi sekali: 1->2, 2->3, 3->5 (maks lama = sempurna tetap
## sempurna; title unlock gte 1 tidak berubah, progres tidak turun).

const DEFAULT_PATH := "user://save.json"
const SAVE_VERSION := 8


static func _new_seed() -> int:
	var r := RandomNumberGenerator.new()
	r.randomize()
	return int(r.randi_range(1, 2000000000))


static func default_data() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"coins": 0,
		"xp": 0,
		"unlocked_stage": 1,
		"stars": {},  # "1" -> 0..5 (rating kurir)
		"upgrades": {"tas": 0, "sepatu": 0, "jubah": 0},
		"muted": false,
		"settings": {"music_on": true, "music_vol": 0.8, "sfx_on": true,
			"sfx_vol": 1.0, "vibration": true, "quality": 1,
			"swipe_sens": 1.0, "control": "both", "hint_on": true,
			"lane_moves": 0, "language": "id", "theme": "medieval"},
		"isekai_started": false,
		"intro_progress": 0,
		"intro_done": false,
		"intro_t1_migrated": true,
		"intro_choice": "",
		"boss_beaten": false,
		"daily_done_date": "",
		"total_deliveries": 0,
		"total_perfect_dodges": 0,
		"skill_taught": {},
		"nodes_owned": [],
		"draft_count": 0,
		"pending_draft": [],
		"pending_levelups": 0,
		"draft_miss": {},
		"filler_counts": {"filler_stamina": 0},
		"stage_dodge_exp": {},
		"run_seed": _new_seed(),
		"migration_toast": "",
		"active_skin": "canon",  # skin MC terpilih (data/skins.json)
		"mount_owned": [],  # mount dibeli (data/equipment.json)
		"mount_equipped": "none",
		"rest_seen": false,
		"inventory_placed": [],  # [{shape,x,y,rot}] grid tas
		"inventory_tray": ["kecil","karpet_gulung","kotak_kayu_besar","bentuk_l"],
	}


static func _old_level_from_xp(xp: int) -> int:
	# Kurva v0.6.0 (60 + 40L) hanya untuk pemetaan skill lama saat migrasi.
	var level := 0
	var rest := maxi(xp, 0)
	while rest >= 60 + level * 40:
		rest -= 60 + level * 40
		level += 1
	return level


static func migrate_v6_to_v7(data: Dictionary) -> Dictionary:
	# Idempoten: save yang sudah versi 7+ dikembalikan apa adanya.
	if int(data.get("save_version", 0)) >= 7:
		return data
	var xp := maxi(int(data.get("xp", 0)), 0)
	var old_level := _old_level_from_xp(xp)
	var new_level := GameData.level_from_xp(xp)
	# Skill lama yang sudah terbuka menjadi node gratis (prasyarat
	# terpenuhi oleh pemetaan itu sendiri).
	var mapped: Array = []
	if old_level >= 2:
		mapped.append("dash_porter")
	if old_level >= 4:
		mapped.append("perisai_paket")
	if old_level >= 6:
		mapped.append("lempar_pengalih")
	if old_level >= 8:
		mapped.append("teleportasi")
	var owned: Array = []
	for id in data.get("nodes_owned", []):
		if GameData.SKILL_TREE.has(str(id)) and not owned.has(str(id)):
			owned.append(str(id))
	for id in mapped:
		if not owned.has(id):
			owned.append(id)
	data["nodes_owned"] = owned
	# Jatah draft yang belum dipakai = level baru - node hasil pemetaan.
	data["pending_levelups"] = maxi(int(data.get("pending_levelups", 0)), 0) \
		+ maxi(new_level - mapped.size(), 0)
	data["draft_count"] = maxi(int(data.get("draft_count", 0)), mapped.size())
	if int(data.get("run_seed", 0)) == 0:
		data["run_seed"] = _new_seed()
	var taught: Dictionary = data.get("skill_taught", {}) \
		if data.get("skill_taught", {}) is Dictionary else {}
	for id in mapped:
		taught[id] = true
	data["skill_taught"] = taught
	if mapped.has("lempar_pengalih") and str(data.get("migration_toast", "")) == "":
		data["migration_toast"] = "lempar_pengalih"
	data["save_version"] = SAVE_VERSION
	data["_migrated"] = true
	return data


static func migrate_stars_to_5(data: Dictionary) -> Dictionary:
	# Skala bintang lama 0..3 -> rating kurir 0..5, sekali saja
	# (dipanggil load_data hanya untuk save_version < 8).
	var stars: Dictionary = data.get("stars", {}) \
		if data.get("stars", {}) is Dictionary else {}
	var scale := {0: 0, 1: 2, 2: 3, 3: 5}
	for k in stars.keys():
		stars[k] = int(scale.get(clampi(int(stars[k]), 0, 3), 0))
	data["stars"] = stars
	return data


static func _normalize(data: Dictionary) -> Dictionary:
	data["coins"] = maxi(int(data.get("coins", 0)), 0)
	data["xp"] = maxi(int(data.get("xp", 0)), 0)
	data["unlocked_stage"] = clampi(int(data.get("unlocked_stage", 1)), 1, 21)
	# Retro-unlock Stage 21 (v0.13.20): save lama yang sudah
	# menamatkan boss sebelum Stage 21 ada langsung terbuka.
	if bool(data.get("boss_beaten", false)) \
			and int(data["unlocked_stage"]) < 21:
		data["unlocked_stage"] = 21
	data["total_deliveries"] = maxi(int(data.get("total_deliveries", 0)), 0)
	# Title kurir_tak_terpegang (data/titles.json): save lama tanpa
	# field ini mulai 0; title lain retroaktif dari stars/boss_beaten.
	data["total_perfect_dodges"] = maxi(int(data.get("total_perfect_dodges", 0)), 0)
	data["muted"] = bool(data.get("muted", false))
	data["isekai_started"] = bool(data.get("isekai_started", false))
	# Intro v0.12: progres = indeks langkah berikutnya di INTRO_FLOW
	# main.gd (0..17, 17=done sejak T1 v0.13.36 disisipkan sebelum
	# stage4). Pemain lama yang sudah isekai / unlocked>3 tanpa
	# progres intro dianggap sudah selesai agar tidak dipaksa
	# mengulang prolog.
	data["intro_progress"] = clampi(int(data.get("intro_progress", 0)), 0, 17)
	data["intro_done"] = bool(data.get("intro_done", false))
	if str(data.get("intro_choice", "")) not in ["", "a", "b"]:
		data["intro_choice"] = ""
	# Migrasi T1 sekali: save lama (tanpa flag) progres 16 = done
	# lama -> 17, tidak mengulang stage4. Progres 15 lama (sudah
	# lewat gerbang, belum stage4) kini menunjuk t1_night: scene
	# baru itu ditampilkan sekali lalu stage4, tidak terjebak.
	if not bool(data.get("intro_t1_migrated", false)):
		if int(data["intro_progress"]) >= 16:
			data["intro_progress"] = 17
			data["intro_done"] = true
		data["intro_t1_migrated"] = true
	if data["intro_progress"] >= 17:
		data["intro_done"] = true
	elif not data["intro_done"] and data["intro_progress"] == 0 \
			and (data["isekai_started"]
				or int(data.get("unlocked_stage", 1)) > 3):
		data["intro_done"] = true
		data["intro_progress"] = 17
	data["boss_beaten"] = bool(data.get("boss_beaten", false))
	data["daily_done_date"] = str(data.get("daily_done_date", ""))
	var up: Dictionary = data.get("upgrades", {}) \
		if data.get("upgrades", {}) is Dictionary else {}
	for k in ["tas", "sepatu", "jubah"]:
		up[k] = clampi(int(up.get(k, 0)), 0, 4)
	data["upgrades"] = up
	var stars: Dictionary = data.get("stars", {}) \
		if data.get("stars", {}) is Dictionary else {}
	for k in stars.keys():
		stars[k] = clampi(int(stars[k]), 0, 5)
	data["stars"] = stars
	var taught: Dictionary = data.get("skill_taught", {}) \
		if data.get("skill_taught", {}) is Dictionary else {}
	data["skill_taught"] = taught
	# Node dimiliki: saring id dikenal, buang duplikat, perbaiki prasyarat
	# yang hilang (save hasil edit) agar invarian tree tidak rusak.
	var owned: Array = []
	var raw_owned: Variant = data.get("nodes_owned", [])
	if raw_owned is Array:
		for id in raw_owned:
			if GameData.SKILL_TREE.has(str(id)) and not owned.has(str(id)):
				owned.append(str(id))
	var changed := true
	while changed:
		changed = false
		for id in owned.duplicate():
			for pre in GameData.SKILL_TREE[id]["prereq"]:
				if not owned.has(pre):
					owned.append(pre)
					changed = true
	data["nodes_owned"] = owned
	data["draft_count"] = maxi(int(data.get("draft_count", 0)), 0)
	data["pending_levelups"] = maxi(int(data.get("pending_levelups", 0)), 0)
	var pending: Array = []
	var raw_pending: Variant = data.get("pending_draft", [])
	if raw_pending is Array:
		for id in raw_pending:
			if GameData.node_info(str(id)).size() > 0 and pending.size() < 3:
				pending.append(str(id))
	data["pending_draft"] = pending
	for field in ["draft_miss", "filler_counts", "stage_dodge_exp"]:
		var d: Dictionary = data.get(field, {}) \
			if data.get(field, {}) is Dictionary else {}
		for k in d.keys():
			d[k] = maxi(int(d[k]), 0)
		data[field] = d
	var fc: Dictionary = data["filler_counts"]
	fc["filler_stamina"] = clampi(int(fc.get("filler_stamina", 0)), 0, 4)
	if int(data.get("run_seed", 0)) == 0:
		data["run_seed"] = _new_seed()
	data["migration_toast"] = str(data.get("migration_toast", ""))
	# Skin MC: id tak dikenal (save lama/edit) kembali ke canon.
	data["active_skin"] = MetaData.valid_skin_id(
		str(data.get("active_skin", "canon")))
	var mount_owned_arr: Array = []
	if data.get("mount_owned", []) is Array:
		for m in data.get("mount_owned", []):
			if str(m) in ["gerobak", "kuda", "serigala"] and str(m) not in mount_owned_arr:
				mount_owned_arr.append(str(m))
	data["mount_owned"] = mount_owned_arr
	if str(data.get("mount_equipped", "none")) not in mount_owned_arr:
		data["mount_equipped"] = "none"
	# v0.13.26: domino->kotak_perhiasan, daging_asap->botol_anggur,
	# panjang->karpet_gulung, ramuan_besar->tabung_mana_cair.
	# v0.13.27: perkakas->cangkul, bentuk_t->palu_perang.
	var shape_alias := {"domino": "kotak_perhiasan", "daging_asap": "botol_anggur", "panjang": "karpet_gulung", "ramuan_besar": "tabung_mana_cair", "kotak": "kotak_kayu_besar", "perkakas": "cangkul", "bentuk_t": "palu_perang"}
	var inv_placed: Array = []
	if data.get("inventory_placed", []) is Array:
		for it in data.get("inventory_placed", []):
			if it is Dictionary:
				var sid := str(shape_alias.get(str(it.get("shape", "")), str(it.get("shape", ""))))
				if sid in ["kecil","karpet_gulung","kotak_kayu_besar","bentuk_l","palu_perang","kotak_perhiasan","potion","surat","kristal","bunga","kantong_koin","roti","dagger","scroll","pedang","tombak","tameng","zirah","telur_monster","busur","tongkat_sihir","tabung_mana_cair","cangkul","buku_sihir","kain_sutra","botol_anggur","sabit","pistol_mana","akar_mandragora"]:
					inv_placed.append({"shape":sid,"x":clampi(int(it.get("x",0)),0,7),"y":clampi(int(it.get("y",0)),0,4),"rot":clampi(int(it.get("rot",0)),0,3)})
	var shapes_cells := {"kecil":[[0, 0]],"karpet_gulung":[[0, 0], [1, 0], [2, 0]],"kotak_kayu_besar":[[0, 0], [1, 0], [0, 1], [1, 1]],"bentuk_l":[[0, 0], [0, 1], [0, 2], [1, 2]],"palu_perang":[[0, 0], [1, 0], [2, 0], [1, 1]],"kotak_perhiasan":[[0, 0], [1, 0]],"potion":[[0, 0]],"surat":[[0, 0]],"kristal":[[0, 0]],"bunga":[[0, 0]],"kantong_koin":[[0, 0]],"roti":[[0, 0]],"dagger":[[0, 0], [1, 0]],"scroll":[[0, 0], [1, 0]],"pedang":[[0, 0], [1, 0], [2, 0]],"tombak":[[0, 0], [1, 0], [2, 0], [3, 0]],"tameng":[[0, 0], [1, 0], [0, 1], [1, 1]],"zirah":[[0, 0], [1, 0], [0, 1], [1, 1]],"telur_monster":[[0, 0], [1, 0], [0, 1], [1, 1]],"busur":[[0, 0], [0, 1], [0, 2], [1, 2]],"tongkat_sihir":[[0, 0], [1, 0], [2, 0], [3, 0]],"tabung_mana_cair":[[0, 0], [1, 0], [2, 0]],"cangkul":[[0, 0], [1, 0], [2, 0], [0, 1]],"buku_sihir":[[0, 0], [1, 0], [0, 1], [1, 1]],"kain_sutra":[[0, 0], [1, 0], [2, 0]],"botol_anggur":[[0, 0], [1, 0]],"sabit":[[0, 0], [1, 0], [1, 1]],"pistol_mana":[[0, 0], [1, 0], [0, 1]],"akar_mandragora":[[1, 0], [2, 0], [0, 1], [1, 1]]}
	# Grid backpack tetap 8x5=40 (v0.13.27); sel terkunci
	# dikembalikan ke tray oleh inv_normalize_placed di main.
	var cols := 8; var rows := 5
	var occ := {}; var clean: Array = []; var back: Array = []
	for it in inv_placed:
		var cells: Array = []
		for c in shapes_cells[it["shape"]]:
			var cx := int(c[0]); var cy := int(c[1])
			for r in int(it["rot"]) % 4:
				var t := cx; cx = -cy; cy = t
			cells.append(Vector2i(cx, cy))
		var mnx := 99; var mny := 99
		for c in cells: mnx = mini(mnx, c.x); mny = mini(mny, c.y)
		var ok := true
		for c in cells:
			var cell := Vector2i(int(it["x"]) + c.x - mnx, int(it["y"]) + c.y - mny)
			if cell.x < 0 or cell.y < 0 or cell.x >= cols or cell.y >= rows or occ.has(cell): ok = false
		if ok:
			for c in cells: occ[Vector2i(int(it["x"]) + c.x - mnx, int(it["y"]) + c.y - mny)] = true
			clean.append(it)
		else:
			back.append(str(it["shape"]))
	data["inventory_placed"] = clean
	data["_inv_back"] = back
	var inv_tray: Array = []
	if data.get("inventory_tray", []) is Array:
		for sh in data.get("inventory_tray", []):
			var sid2 := str(shape_alias.get(str(sh), str(sh)))
			if sid2 in ["kecil","karpet_gulung","kotak_kayu_besar","bentuk_l","palu_perang","kotak_perhiasan","potion","surat","kristal","bunga","kantong_koin","roti","dagger","scroll","pedang","tombak","tameng","zirah","telur_monster","busur","tongkat_sihir","tabung_mana_cair","cangkul","buku_sihir","kain_sutra","botol_anggur","sabit","pistol_mana","akar_mandragora"] and inv_tray.size() < 24:
				inv_tray.append(sid2)
	for b in data.get("_inv_back", []): inv_tray.append(b)
	data.erase("_inv_back")
	data["inventory_tray"] = inv_tray
	var st: Dictionary = data.get("settings", {}) \
		if data.get("settings", {}) is Dictionary else {}
	st["music_on"] = bool(st.get("music_on", true))
	st["music_vol"] = clampf(float(st.get("music_vol", 0.8)), 0.0, 1.0)
	st["sfx_on"] = bool(st.get("sfx_on", true))
	st["sfx_vol"] = clampf(float(st.get("sfx_vol", 1.0)), 0.0, 1.0)
	st["vibration"] = bool(st.get("vibration", true))
	st["quality"] = clampi(int(st.get("quality", 1)), 0, 2)
	st["swipe_sens"] = clampf(float(st.get("swipe_sens", 1.0)), 0.5, 2.0)
	if str(st.get("control", "both")) not in ["swipe", "tap", "both"]:
		st["control"] = "both"
	st["hint_on"] = bool(st.get("hint_on", true))
	st["lane_moves"] = maxi(int(st.get("lane_moves", 0)), 0)
	if str(st.get("language", "id")) not in ["id", "en"]:
		st["language"] = "id"
	if str(st.get("theme", "medieval")) not in ["medieval", "natal"]:
		st["theme"] = "medieval"
	data["settings"] = st
	data["save_version"] = SAVE_VERSION
	return data


static func load_data(path: String = DEFAULT_PATH) -> Dictionary:
	var data := default_data()
	if not FileAccess.file_exists(path):
		return data
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return data
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		# Mulai dari kosong agar field hilang terdeteksi migrasi/normalisasi,
		# bukan tertutup default (save_version lama harus terlihat).
		data = {}
		for key in parsed.keys():
			data[key] = parsed[key]
		var defaults := default_data()
		var is_old := int(data.get("save_version", 0)) < SAVE_VERSION
		for key in defaults.keys():
			if not data.has(key):
				data[key] = defaults[key]
		if is_old:
			# Default run_seed dari defaults tidak boleh menimpa aturan
			# migrasi "acak sekali": kosongkan bila save lama tidak punya.
			if not parsed.has("run_seed"):
				data["run_seed"] = 0
		# Save sebelum v0.13.36 tidak punya flag migrasi T1; default
		# true dari defaults tidak boleh menutupi deteksi save lama.
		if not parsed.has("intro_t1_migrated"):
			data["intro_t1_migrated"] = false
			data = migrate_v6_to_v7(data)
			if int(parsed.get("save_version", 0)) < 8:
				data = migrate_stars_to_5(data)
	return _normalize(data)


static func store_data(data: Dictionary, path: String = DEFAULT_PATH) -> bool:
	var out := data.duplicate()
	out.erase("_migrated")
	out["save_version"] = SAVE_VERSION
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Gagal menulis save ke " + path)
		return false
	f.store_string(JSON.stringify(out))
	f.close()
	return true
