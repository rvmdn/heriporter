class_name SaveManager
extends RefCounted

## Save lokal JSON di user://. Offline, tanpa akun, tanpa data pribadi.

const DEFAULT_PATH := "user://save.json"


static func default_data() -> Dictionary:
	return {
		"coins": 0,
		"xp": 0,
		"unlocked_stage": 1,
		"stars": {},  # "1" -> 0..3
		"upgrades": {"tas": 0, "sepatu": 0, "jubah": 0},
		"muted": false,
		"isekai_started": false,
		"boss_beaten": false,
		"daily_done_date": "",
		"total_deliveries": 0,
	}


static func load_data(path: String = DEFAULT_PATH) -> Dictionary:
	var data := default_data()
	if not FileAccess.file_exists(path):
		return data
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return data
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for key in parsed.keys():
			data[key] = parsed[key]
	# Normalisasi tipe setelah JSON (angka jadi float).
	data["coins"] = int(data.get("coins", 0))
	data["xp"] = int(data.get("xp", 0))
	data["unlocked_stage"] = clampi(int(data.get("unlocked_stage", 1)), 1, 20)
	data["total_deliveries"] = int(data.get("total_deliveries", 0))
	var up: Dictionary = data.get("upgrades", {})
	for k in ["tas", "sepatu", "jubah"]:
		up[k] = clampi(int(up.get(k, 0)), 0, 4)
	data["upgrades"] = up
	var stars: Dictionary = data.get("stars", {})
	for k in stars.keys():
		stars[k] = clampi(int(stars[k]), 0, 3)
	data["stars"] = stars
	return data


static func store_data(data: Dictionary, path: String = DEFAULT_PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Gagal menulis save ke " + path)
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true
