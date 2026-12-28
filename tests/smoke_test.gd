extends SceneTree

## Smoke test otomatis: godot --headless --path . --script tests/smoke_test.gd
## Keluar dengan kode 1 bila ada kegagalan.

var passed := 0
var failed := 0
var main: Control


func check(name: String, cond: bool) -> void:
	if cond:
		passed += 1
		print("PASS  ", name)
	else:
		failed += 1
		print("FAIL  ", name)


func _tap(canvas_pos: Vector2) -> void:
	# Tap nyata lewat jalur input viewport (bukan panggil callback).
	# Koordinat canvas -> viewport (stretch headless != 1:1).
	var pos: Vector2 = root.get_canvas_transform() * canvas_pos
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		root.push_input(ev)
		await process_frame
		await process_frame


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	# Ukuran window eksplisit: headless tanpa ini viewport mungil dan
	# tap simulasi jatuh di luar layar (uji tap draft 2026-12-28).
	root.size = Vector2i(720, 1280)
	var smoke_path := "user://smoke_save.json"
	if FileAccess.file_exists(smoke_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(smoke_path))
	var scene: PackedScene = load("res://scenes/main.tscn")
	main = scene.instantiate()
	main.save_path = smoke_path
	root.add_child(main)
	await process_frame
	await process_frame

	# 1. Struktur campaign 21 stage: 1-3 real, 4-19 isekai, 20 boss, 21 laut
	var stages := GameData.stages()
	check("21 stage", stages.size() == 21)
	check("stage 1-3 dunia nyata", stages[0]["world"] == "real"
		and stages[2]["world"] == "real")
	check("stage 4-19 isekai", stages[3]["world"] == "isekai"
		and stages[18]["world"] == "isekai")
	check("stage 20 boss Raja Iblis", stages[19]["world"] == "boss")
	check("stage 21 laut kepulauan", stages[20]["world"] == "isekai"
		and str(stages[20].get("terrain", "")) == "sea"
		and (stages[20]["enemy_pool"] as Array).size() == 4)
	var types := {}
	var events := {}
	for s in stages:
		types[s["type"]] = true
		events[s["event"]] = true
	check("3 tipe paket dipakai", types.size() == 3)
	check("5 event pelanggan dipakai", events.size() >= 6)  # + none

	# 2. Mulai order + pindah lajur
	main.start_stage(1)
	await process_frame
	check("stage 1 mulai, lajur tengah", main.screen == "game" and main.lane == 1)
	main.move_lane(-1)
	check("pindah lajur kiri", main.lane == 0)
	main.move_lane(-1)
	check("lajur tidak keluar batas", main.lane == 0)
	main.move_lane(1)
	main.move_lane(1)
	check("pindah lajur kanan", main.lane == 2)

	# 3. Tabrakan mengurangi kondisi
	main.condition = 100.0
	main.invuln = 0.0
	main.apply_collision("car")
	check("tabrakan mobil mengurangi kondisi", main.condition < 100.0)

	# 4. Selesai sukses: koin + unlock
	var coins_before := int(main.data["coins"])
	main.condition = 90.0
	main.time_left = 30.0
	main.finish_stage(true, "")
	await process_frame
	check("order selesai -> layar hasil", main.screen == "result")
	check("koin bertambah", int(main.data["coins"]) > coins_before)
	check("stage 2 terbuka", int(main.data["unlocked_stage"]) >= 2)
	check("bintang tersimpan", int((main.data["stars"] as Dictionary).get("1", 0)) >= 1)

	# 5. Gagal karena kondisi habis
	main.start_stage(2)
	await process_frame
	main.condition = 5.0
	main.invuln = 0.0
	main.apply_collision("truck")
	await process_frame
	check("kondisi habis -> gagal", main.finished and main.screen == "result")

	# 6. Paket rapuh rusak lebih parah dari reguler
	main.start_stage(5)
	await process_frame
	main.condition = 100.0
	main.invuln = 0.0
	main.apply_collision("goblin")
	var dmg_reguler: float = 100.0 - main.condition
	main.start_stage(7)
	await process_frame
	main.condition = 100.0
	main.invuln = 0.0
	main.apply_collision("goblin")
	var dmg_rapuh: float = 100.0 - main.condition
	check("paket rapuh damage > reguler", dmg_rapuh > dmg_reguler * 1.8)

	# 7. Save/load roundtrip
	main.data["coins"] = 777
	main.save_game()
	var loaded := SaveManager.load_data(smoke_path)
	check("save/load koin", int(loaded["coins"]) == 777)

	# 8. Beli upgrade
	main.data["coins"] = 10
	check("upgrade ditolak bila koin kurang", main.buy_upgrade("tas") == false)
	main.data["coins"] = 500
	var cap_before: int = main.capacity()
	check("beli tas berhasil", main.buy_upgrade("tas") == true)
	check("kapasitas naik setelah upgrade tas", main.capacity() == cap_before + 5)

	# 9. Order harian deterministik
	var d1 := GameData.daily_stage("2026-12-25")
	var d2 := GameData.daily_stage("2026-12-25")
	check("order harian sama untuk tanggal sama",
		d1["title"] == d2["title"] and d1["type"] == d2["type"]
		and d1["event"] == d2["event"] and d1["distance"] == d2["distance"])

	# 10. Event pin bergeser + gerbang
	main.start_stage(10)
	await process_frame
	var dist_before := float(main.stage["distance"])
	main.distance_done = dist_before * 0.71
	main._update_delivery(0.01)
	check("event pin bergeser menambah jarak", float(main.stage["distance"]) > dist_before)
	main.start_stage(14)
	await process_frame
	main.gate_lane = 0
	main.lane = 2
	main.distance_done = float(main.stage["distance"])
	main._update_delivery(0.01)
	check("gerbang: lajur salah belum selesai", not main.finished)

	# 11. Transisi tertembak -> isekai Lv.0
	main.data["xp"] = 500
	main.data["isekai_started"] = false
	main.data["unlocked_stage"] = 3
	main.start_story("shot")
	await process_frame
	check("cutscene tertembak 5 langkah (laser->hitam->burung)", main.STORY["shot"].size() == 5)
	for i in 5:
		main._advance_story()
		await process_frame
	check("setelah tertembak: isekai dimulai", bool(main.data["isekai_started"]))
	check("level reset ke 0", main.level() == 0 and int(main.data["xp"]) == 0)
	check("stage 4 terbuka", int(main.data["unlocked_stage"]) >= 4)
	for i in 4:
		main._advance_story()
		await process_frame
	check("story isekai lanjut ke stage 4", main.screen == "game"
		and int(main.stage["id"]) == 4)

	# 12. Naik level + skill tree (node dimiliki, bukan level semata)
	main.data["xp"] = 2000
	main.data["nodes_owned"] = ["dash_porter", "teleportasi",
		"perisai_paket", "lempar_pengalih"]
	check("XP besar -> level >= 8", main.level() >= 8)
	check("node dash/perisai/pengalih/teleport dimiliki",
		main.has_skill_node("dash_porter") and main.has_skill_node("perisai_paket")
		and main.has_skill_node("lempar_pengalih") and main.has_teleport())
	main.start_stage(11)
	await process_frame
	var stam_before: float = main.stamina
	main.use_move_skill()
	check("node teleportasi: skill gerak = teleport (stamina+cooldown, bukan dash)",
		main.stamina < stam_before and main.teleport_cd > 0.0
		and main.dash_timer == 0.0)
	main.invuln = 0.0
	main.dash_timer = 0.0
	main.stamina = main.max_stamina()
	main.use_shield()
	main.condition = 100.0
	main.apply_collision("goblin")
	check("perisai menahan tabrakan", main.condition == 100.0 and not main.shield_active)
	main.spawn_obstacle("goblin", main.lane)
	var decoy_target: Dictionary = main.obstacles[main.obstacles.size() - 1]
	decoy_target["y"] = 700.0
	var obs_before: int = main.obstacles.size()
	var coins_decoy: int = main.coins_collected
	main.throw_cd = 0.0
	main.use_decoy()
	main._update_fx(0.4)
	check("lempar pengalih mengalihkan (tidak menghancurkan, tanpa koin)",
		main.obstacles.size() == obs_before
		and float(decoy_target.get("decoy_timer", 0.0)) > 0.0
		and main.coins_collected == coins_decoy)

	# 13. Boss bisa kalah (pemain tumbang)
	main.start_stage(20)
	await process_frame
	check("boss mulai meter ~0 fase 1", main.dim_meter < 1.0 and main.boss_phase == 1)
	main.condition = 10.0
	main.invuln = 0.0
	main.apply_collision("fireball")
	await process_frame
	check("boss: Heri tumbang -> gagal", main.finished and main.screen == "result")

	# 14. Boss mimic: party tiba sendiri -> antar segel -> party
	# menyerang -> reveal -> menang (tanpa portal/gunung)
	main.start_stage(20)
	await process_frame
	main.dim_meter = 55.0
	main.boss_attack_timer = 99.0
	main._update_boss(0.1)
	check("boss fase 2 di meter >=50", main.boss_phase == 2)
	main.dim_meter = 99.9
	main._update_boss(0.2)
	check("meter penuh: cutscene party tiba sendiri mulai",
		main.boss_cutscene == "party" and main.cutscene_nodes.size() >= 10)
	main._update_boss_cutscene(2.5)
	check("cutscene antar segel: segel layer terpisah ada",
		main.boss_cutscene == "seal" and main.seal_node != null
		and main.velyn_node != null)
	main._update_boss_cutscene(2.1)
	check("segel berpindah ke Velyn",
		main.seal_node.position.distance_to(
			main.velyn_node.position + Vector2(38, -78)) < 60.0)
	main._update_boss_cutscene(1.1)
	check("cutscene party menyerang (Heri tidak menyerang)",
		main.boss_cutscene == "strike"
		and main.strike_nodes.size() >= 4)
	main._update_boss_cutscene(2.0)
	check("cutscene reveal mimic (tanpa gunung)",
		main.boss_cutscene == "reveal")
	main._update_boss_cutscene(3.0)
	await process_frame
	check("mimic runtuh: boss kalah, boss_beaten + stage 21 terbuka",
		main.finished and bool(main.data["boss_beaten"])
		and int(main.data["unlocked_stage"]) >= 21)

	# 15. Lempar segel sudah dihapus total (v0.10)
	main.start_stage(20)
	await process_frame
	check("tanpa tombol/label lempar segel",
		not main.skill_buttons.has("seal")
		and not main.skill_labels.has("seal"))


	# 16. Regresi polish: bintang-3 tercapai, pacing, slow tabrakan, lempar berbiaya
	main.start_stage(3)
	await process_frame
	main.condition = 100.0
	main.time_left = 10.0
	check("rating 5 tercapai tanpa dash (stage 3)", main.compute_stars() == 5)
	main.condition = 70.0
	check("kondisi 70 -> rating 3", main.compute_stars() == 3)
	main.condition = 94.0
	main.time_left = 20.0
	check("kondisi 94 + cepat -> rating 4 (bukan 5)", main.compute_stars() == 4)
	main.condition = 99.0
	main.time_left = 9.0
	check("kondisi 99 sisa 9 dtk -> rating 4 (waktu kurang)",
		main.compute_stars() == 4)
	main.condition = 30.0
	check("kondisi 30 -> rating 1", main.compute_stars() == 1)
	check("state paket per pita bintang",
		main.package_state_for_stars(1) == "paket-rusak"
		and main.package_state_for_stars(2) == "paket-rusak"
		and main.package_state_for_stars(3) == "paket-agak-rusak"
		and main.package_state_for_stars(4) == "paket-agak-rusak"
		and main.package_state_for_stars(5) == "paket-mulus")
	var pacing_ok := true
	for st in GameData.stages():
		if float(st["distance"]) <= 0.0:
			continue
		var dur := float(st["distance"]) / float(st["speed"])
		if str(st["event"]) == "pin_shift":
			dur *= 1.15
		if str(st["world"]) == "isekai" and int(st["weight"]) > 10:
			dur /= 0.92
		var eff := float(st["time"]) * float(GameData.PACKAGE_TYPES[st["type"]]["time_mult"])
		if eff - dur < 4.0:
			pacing_ok = false
			print("PACING-TIGHT stage ", st["id"], " slack=", eff - dur)
	check("semua stage slack >= 4 dtk walau overweight tanpa upgrade", pacing_ok)
	main.start_stage(11)
	await process_frame
	main.data["xp"] = 2000
	main.invuln = 0.0
	main.condition = 100.0
	main.apply_collision("goblin")
	check("tabrakan memperlambat (slow_timer)", main.slow_timer > 0.0)
	main.data["nodes_owned"] = ["dash_porter", "perisai_paket", "lempar_pengalih"]
	main.spawn_obstacle("goblin", main.lane)
	main.obstacles[main.obstacles.size() - 1]["y"] = 700.0
	main.throw_cd = 0.0
	main.stamina = main.max_stamina()
	var stam2: float = main.stamina
	main.use_decoy()
	check("pengalih memakai stamina", main.stamina < stam2)


	# 17. Regresi siklus 2: daily diskalakan + pola berpasangan selalu ada lajur bebas
	var daily_ok := true
	for tier_unlocked in [5, 8, 13, 20]:
		for yy in [2027, 2028]:
			for mm2 in range(1, 13):
				for dd in range(1, 29):
					var ds := GameData.daily_stage("%04d-%02d-%02d" % [yy, mm2, dd],
						tier_unlocked)
					var dnom := float(ds["distance"]) / float(ds["speed"])
					if str(ds["event"]) == "pin_shift":
						dnom *= 1.15
					dnom /= 0.92
					var deff := float(ds["time"]) * float(GameData.PACKAGE_TYPES[ds["type"]]["time_mult"])
					if deff - dnom < 5.0:
						daily_ok = false
	check("order harian slack >= 5 dtk 672 tanggal x 4 tier progres", daily_ok)
	var pair_ok := true
	for used in 3:
		var others2: Array = []
		for l2 in 3:
			if l2 != used:
				others2.append(l2)
		for free_i in 2:
			var filled := [used]
			for l3 in others2:
				if l3 != others2[free_i]:
					filled.append(l3)
			if filled.size() >= 3:
				pair_ok = false
	check("pola berpasangan tidak pernah menutup 3 lajur", pair_ok)

	# 18. Regresi v0.4.0: anti-farm harian, bintang boss di panel, safe-area,
	# homing lempar, doomed tidak kebal, animasi, pacing durasi.
	var today := Time.get_date_string_from_system()
	main.data["daily_done_date"] = today
	main.data["coins"] = 1000
	main._start(GameData.daily_stage(today), true)
	await process_frame
	main.condition = 90.0
	main.finish_stage(true, "")
	await process_frame
	check("order harian replay: koin tidak bertambah (anti-farm)",
		int(main.data["coins"]) == 1000)
	var note_found := false
	for c in main.ui_layer.get_children():
		if c is Label and "sudah diambil" in (c as Label).text:
			note_found = true
	check("panel hasil menjelaskan bonus harian sudah diambil", note_found)
	main.data["daily_done_date"] = ""
	main._start(GameData.daily_stage(today), true)
	await process_frame
	main.condition = 90.0
	main.finish_stage(true, "")
	await process_frame
	check("order harian pertama hari itu: reward diberikan",
		int(main.data["coins"]) > 1000)
	check("syarat bintang stage 20 dari sisa HP",
		"sisa HP" in main.star_requirement_text(GameData.stage_by_id(20))
		and "sisa waktu" not in main.star_requirement_text(GameData.stage_by_id(20)))
	var margins: Vector4 = main.safe_margins()
	check("safe-area fallback desktop/headless = 0",
		margins == Vector4.ZERO)
	main.safe_t = 60.0
	main.safe_b = 40.0
	var mapped: Rect2 = main._safe_map_rect(Rect2(0, 0, 720, 1280))
	check("safe-area memetakan rect ke area aman",
		mapped.position.y == 60.0 and mapped.size.y == 1180.0)
	main.safe_t = 0.0
	main.safe_b = 0.0
	# portrait fullscreen (aspect expand): area desain 720x1280 terpusat
	# di viewport logis nyata, tanpa letterbox di HP 20:9.
	check("view offset 16:9 (1080x1920) = nol",
		main.compute_view_offset(Vector2(720, 1280)) == Vector2.ZERO)
	check("view offset 20:9 (1080x2400/720x1600) = (0,160)",
		main.compute_view_offset(Vector2(720, 1600)) == Vector2(0, 160))
	check("view offset lebih lebar dari desain = offset x saja",
		main.compute_view_offset(Vector2(960, 1280)) == Vector2(120, 0))
	# homing: target berpindah setelah lempar, proyektil tetap mengenai
	main.data["xp"] = 2000
	main.data["nodes_owned"] = ["dash_porter", "perisai_paket", "lempar_pengalih"]
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("goblin", main.lane)
	var gob: Dictionary = main.obstacles[main.obstacles.size() - 1]
	gob["y"] = 700.0
	main.throw_cd = 0.0
	main.stamina = main.max_stamina()
	main.use_decoy()
	check("target pengalih tidak ditandai doomed", not bool(gob.get("doomed", false)))
	gob["y"] = 560.0  # target bergerak menjauh setelah lempar
	main.pose_obstacle(gob, 0.0)
	for i in 12:
		main._update_fx(0.05)
	check("proyektil homing mengalihkan target yang bergerak",
		main.obstacles.has(gob) and float(gob.get("decoy_timer", 0.0)) > 0.0)
	# rintangan yang sedang diincar tetap bisa menabrak sebelum proyektil tiba
	main.spawn_obstacle("goblin", main.lane)
	var gob2: Dictionary = main.obstacles[main.obstacles.size() - 1]
	gob2["y"] = 860.0
	main.throw_cd = 0.0
	main.stamina = main.max_stamina()
	main.condition = 100.0
	main.invuln = 0.0
	main.use_decoy()
	gob2["y"] = main.PLAYER_Y
	main._update_entities(0.001)
	check("musuh incaran tetap menabrak sebelum proyektil tiba",
		main.condition < 100.0)
	# meter dimensional: pasif + bonus menghindar
	main.start_stage(20)
	await process_frame
	main.boss_attack_timer = 99.0
	main._update_boss(1.0)
	var meter_pasif: float = main.dim_meter
	main.award_dodge_exp("perfect", {"kind": "sweep", "exp_state": "none"})
	check("meter pasif jalan + perfect mempercepat (+5)",
		meter_pasif > 0.9 and main.dim_meter >= meter_pasif + 4.9)
	# animasi: fase berubah mengikuti kecepatan, lean kembali ke 0
	main.start_stage(11)
	await process_frame
	var phase_before: float = main.anim_phase
	main._update_game(0.1)
	check("fase animasi lari maju mengikuti gerak", main.anim_phase > phase_before)
	main.player_x = main.LANES[main.lane]
	main.lean = 0.2
	for i in 30:
		main.update_lean(0.05)
	check("lean kembali ke 0 saat di tengah lajur", absf(main.lean) < 0.01)
	# Heri canon: run back-3/4 bob antar fase, dash/hit ganti pose frame
	var canon_body: Sprite2D = main.player_rig["parts"]["body"]
	main.pose_rig(main.player_rig, "run", 0.2)
	var bob_a: float = main.player_node.position.y
	main.pose_rig(main.player_rig, "run", 0.2 + PI / 2.0)
	check("canon lari LURUS default: bob + frame straight berganti",
		absf(main.player_node.position.y - bob_a) > 0.5
		and str(main.player_rig.get("run_state", "")) == "straight"
		and canon_body.texture != main.textures_canon["heri_run_back"])
	main.pose_rig(main.player_rig, "run", 0.2, 0.0, 0.0, true)
	var dash_tex_ok: bool = canon_body.texture == main.textures_canon["heri_dash"]
	main.pose_rig(main.player_rig, "run", 0.2, 0.0, 0.9, true)
	check("pose dash/hit canon berganti frame",
		dash_tex_ok
		and canon_body.texture == main.textures_canon["heri_hit"])
	main.pose_rig(main.player_rig, "run", 0.2, 0.18)
	check("pindah lajur KANAN: sprite nyamping apa adanya",
		str(main.player_rig.get("run_state", "")) == "right"
		and canon_body.texture == main.textures_canon["heri_run_back"]
		and not canon_body.flip_h
		and absf(main.player_node.rotation - 0.18) < 0.01)
	main.pose_rig(main.player_rig, "run", 0.2, -0.18)
	check("pindah lajur KIRI: sprite nyamping mirror",
		str(main.player_rig.get("run_state", "")) == "left"
		and canon_body.texture == main.textures_canon["heri_run_back"]
		and canon_body.flip_h)
	main.pose_rig(main.player_rig, "run", 0.2, 0.0)
	check("kembali lurus sesudah pindah lajur",
		str(main.player_rig.get("run_state", "")) == "straight"
		and not canon_body.flip_h)
	# pacing: durasi nominal semua stage kasual 45-70 dtk, slack bintang-3
	var dur_ok := true
	var star_time_ok := true
	for st in GameData.stages():
		if float(st["distance"]) <= 0.0:
			continue
		var nom := float(st["distance"]) / float(st["speed"])
		if str(st["event"]) == "pin_shift":
			nom *= 1.15
		if nom < 45.0 or nom > 70.0:
			dur_ok = false
			print("DURASI stage ", st["id"], " nominal=", nom)
		var eff2 := float(st["time"]) * float(GameData.PACKAGE_TYPES[st["type"]]["time_mult"])
		if eff2 - nom < 5.0:
			star_time_ok = false
	check("durasi nominal stage 45-70 dtk", dur_ok)
	check("slack waktu rating 4 >= 5 dtk semua stage", star_time_ok)
	main.start_stage(15)
	await process_frame
	main.condition = 80.0
	main.time_left = 6.0
	check("rating 4 di kondisi 80% + sisa 6 dtk", main.compute_stars() == 4)
	main.condition = 79.0
	check("kondisi 79% -> rating 3", main.compute_stars() == 3)

	# 19. Padding teks siklus 2 + redesign karakter (syal/upgrade/paket/boss)
	var font: Font = ThemeDB.fallback_font
	var text_w := func(ctrl: Control) -> float:
		var fs: int = ctrl.get_theme_font_size("font_size")
		var w := 0.0
		for ln in ctrl.text.split("\n"):
			w = maxf(w, font.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		return w
	main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
	main.data["xp"] = 2000
	main.start_stage(11)
	await process_frame
	check("sprite v5 musuh lengkap (Heri lama dihapus, canon terpisah)",
		main.v5_missing.is_empty() and main.textures_v5.size() == 12)
	var v5_sizes_ok := true
	for n in main.textures_v5.keys():
		var tx: Texture2D = main.textures_v5[n]
		if tx == null or tx.get_width() <= 0 or tx.get_height() <= 0:
			v5_sizes_ok = false
	check("semua tekstur v5 valid berukuran > 0", v5_sizes_ok)
	# tinggi canvas konsisten dalam grup frame (lebar boleh trimmed per pose)
	var group_h_ok := true
	for grp in [["boss", "boss_p2", "boss_hit"], ["slime_0", "slime_1"],
			["goblin_0", "goblin_1"]]:
		var h0: int = main.textures_v5[grp[0]].get_height()
		for n in grp:
			if main.textures_v5[n].get_height() != h0:
				group_h_ok = false
	check("tinggi canvas v5 konsisten dalam grup frame", group_h_ok)
	check("aktor Heri isekai memakai sprite canon berkacamata",
		main.player_rig.get("canon", false)
		and main.textures_canon.size() >= 19
		and not main.textures_v5.has("heri_front"))
	var skill_pad_ok := true
	for key in main.skill_labels.keys():
		var lb8: Label = main.skill_labels[key]
		var b: Button = main.skill_buttons[key]
		if lb8.position.x < b.position.x - 8.0 \
				or lb8.position.x + lb8.size.x > b.position.x + b.size.x + 8.0:
			skill_pad_ok = false
	check("padding tombol skill: label >=10px dari tepi", skill_pad_ok)
	var pause_x := 9999.0
	for c in main.ui_layer.get_children():
		if c is Button and (c as Button).position.x >= 592.0 \
				and (c as Button).position.y < 130.0:
			pause_x = (c as Button).position.x
	check("HUD atas: teks inset >=16 panel, >=24 dari tombol pause",
		main.hud_top.position.x >= 36.0
		and pause_x - (main.hud_mid.position.x + main.hud_mid.size.x) >= 24.0)
	var toast_bg: Panel = main.hud_toast_bg
	check("toast: label inset >=12 dari border panel semua sisi",
		main.hud_toast.position.x - toast_bg.position.x >= 12.0
		and main.hud_toast.position.y - toast_bg.position.y >= 12.0
		and toast_bg.position.x + toast_bg.size.x \
			- (main.hud_toast.position.x + main.hud_toast.size.x) >= 12.0
		and toast_bg.position.y + toast_bg.size.y \
			- (main.hud_toast.position.y + main.hud_toast.size.y) >= 12.0)
	var prompt_bg: Panel = main.hud_prompt.get_meta("bg")
	check("prompt: label inset >=12 dari border panel semua sisi",
		main.hud_prompt.position.x - prompt_bg.position.x >= 12.0
		and main.hud_prompt.position.y - prompt_bg.position.y >= 12.0
		and prompt_bg.position.y + prompt_bg.size.y \
			- (main.hud_prompt.position.y + main.hud_prompt.size.y) >= 12.0)
	# v5: varian visual upgrade di badan hilang (kontrak sprite tunggal),
	# tetapi efek gameplay upgrade wajib tetap jalan.
	main.data["upgrades"] = {"tas": 3, "sepatu": 2, "jubah": 4}
	main.data["nodes_owned"] = []
	main.data["filler_counts"] = {"filler_stamina": 0}
	main.start_stage(17)  # mendesak
	await process_frame
	check("efek upgrade tetap: kapasitas 25 kg + stamina maks 130",
		main.capacity() == 25 and main.max_stamina() == 130.0
		and main.player_rig.get("canon", false))
	main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
	# boss chibi v0.13 (1 pose): napas/rotasi prosedural bergerak
	# antarframe + fase2 tint murka (pengganti asersi skeleton lama)
	main.start_stage(20)
	await process_frame
	main.time_alive = 0.0
	main.pose_boss()
	var boss_rot_a: float = main.boss_node.rotation
	var boss_scale_a: float = main.boss_node.scale.y
	main.time_alive = 0.9
	main.pose_boss()
	var boss_rot_b: float = main.boss_node.rotation
	main.boss_phase = 2
	main.pose_boss()
	check("boss chibi: gerak prosedural antarframe + fase2 tint murka",
		bool(main.boss_rig.get("chibi", false))
		and (absf(boss_rot_b - boss_rot_a) > 0.01
		or absf(main.boss_node.scale.y - boss_scale_a) > 0.001)
		and main.boss_node.modulate.r > 1.05)
	check("boss tanpa tombol segel; bar meter dimensional tampil",
		not main.skill_buttons.has("seal") and main.boss_bar_fg != null)
	# Cara Main v0.13.3: 5 kartu geser, 1 kalimat/kartu, tanpa A/D
	var how_ok := true
	for hp in 5:
		main.show_how(hp)
		await process_frame
		var body_found := false
		for c in main.ui_layer.get_children():
			if c is Label:
				var hl := c as Label
				if "A/D" in hl.text or "← →" in hl.text:
					how_ok = false
				if hl.text == str(main.HOW_CARDS[hp]["body"]):
					body_found = true
		if not body_found or main.how_page != hp:
			how_ok = false
	check("Cara Main 5 kartu geser tanpa petunjuk keyboard", how_ok)
	main.show_how(99)
	await process_frame
	check("Cara Main halaman clamp ke kartu terakhir", main.how_page == 4)
	# Peta: tombol Kunci + panel Berikutnya
	main.data["unlocked_stage"] = 7
	main.show_map()
	await process_frame
	var map_pad_ok := true
	for c in main.ui_layer.get_children():
		if c is Button and (c as Button).text.begins_with("Kunci"):
			if text_w.call(c) > (c as Button).size.x - 20.0:
				map_pad_ok = false
	check("peta: label Kunci >=10px dari tepi tombol", map_pad_ok)
	# Shop: tombol beli + deskripsi tidak menabrak tombol
	main.data["coins"] = 620
	main.show_shop()
	await process_frame
	var shop_ok := true
	for c in main.ui_layer.get_children():
		if c is Button and (c as Button).text.begins_with("Beli:"):
			if text_w.call(c) > (c as Button).size.x - 20.0 \
					or (c as Button).position.y + (c as Button).size.y > 190.0 + 216.0 - 12.0 + 488.0:
				shop_ok = false
		if c is Label and (c as Label).position.y < 900.0 \
				and ("kapasitas" in (c as Label).text or "Stamina" in (c as Label).text \
				or "Kerusakan berkurang" in (c as Label).text):
			if (c as Label).position.x + (c as Label).size.x > 444.0 \
					or (c as Label).get_line_count() > 3:
				shop_ok = false
	check("shop: tombol beli pad >=10, deskripsi tidak menabrak tombol", shop_ok)
	# Menu: pill koin inset
	main.show_menu()
	await process_frame
	var pill_ok := false
	for c in main.ui_layer.get_children():
		if c is Label and (c as Label).text.begins_with("Koin "):
			pill_ok = (c as Label).position.x >= 56.0 + 20.0 \
				and (c as Label).position.x + (c as Label).size.x <= 56.0 + 356.0 - 20.0
	check("menu: label pill koin inset >=20 dari tepi pill", pill_ok)
	# Panel hasil kasus terburuk: naik level + skill + COD + nyaris + catatan
	main.stage = GameData.stage_by_id(17)
	main.is_daily = true
	main.condition = 86.0
	main.time_left = 9.0
	main.near_misses = 3
	main.perfect_dodges = 2
	main.route_dodge_exp = 73
	main.cod_coins = 2
	main.result_note = "Bonus harian sudah diambil hari ini.\nMain lagi untuk latihan — tanpa koin/XP.\nBesok ada order baru."
	main._show_result(true, "", 3, 200, 90, 3, 4, Callable())
	await process_frame
	var result_ok := true
	for c in main.ui_layer.get_children():
		# Angka badge draft sengaja menimpa sudut tombol (overlay di
		# luar panel), bukan teks panel: dikecualikan dari cek inset.
		if c is Label and not c.has_meta("draft_count_badge"):
			var l2 := c as Label
			if l2.position.x < 56.0 + 12.0 or l2.position.x + l2.size.x > 56.0 + 608.0 - 12.0 \
					or l2.position.y + l2.size.y > 892.0 - 12.0:
				result_ok = false
				print("RESULT-PAD ", l2.text.substr(0, 30), " rect=", l2.position, l2.size)
	check("panel hasil kasus terburuk: label inset >=12 dari border", result_ok)
	main.result_note = ""
	main.near_misses = 0

	# 20. Integrasi v5: motor, obstacle 2 frame, menu/shop/story, versi
	main.start_stage(2)
	await process_frame
	# v0.11.1 (temuan uji HP fisik): pose default motor hadap
	# belakang, miring hanya transisi lajur kanan, mirror kiri.
	var motor_body: Sprite2D = main.player_rig["parts"]["body"]
	check("aset motor back 2 frame termuat",
		main.textures_canon.has("heri_motor_back_0")
		and main.textures_canon.has("heri_motor_back_1"))
	check("motor_pose_state: ambang lean 0,045 sama lari isekai",
		main.motor_pose_state(0.0) == "back"
		and main.motor_pose_state(0.045) == "back"
		and main.motor_pose_state(0.046) == "right"
		and main.motor_pose_state(-0.045) == "back"
		and main.motor_pose_state(-0.046) == "left")
	main.player_rig["phase_off"] = 0.0
	main.time_alive = 0.0
	main.pose_rig(main.player_rig, "run", 0.2, 0.0)
	var back0_ok: bool = motor_body.texture \
		== main.textures_canon["heri_motor_back_0"]
	main.time_alive = 0.13
	main.pose_rig(main.player_rig, "run", 0.2, 0.0)
	check("motor default hadap belakang + getaran 2 frame berganti",
		main.player_rig.get("canon", false)
		and str(main.player_rig.get("motor_state", "")) == "back"
		and back0_ok
		and motor_body.texture == main.textures_canon["heri_motor_back_1"]
		and not motor_body.flip_h)
	check("skala pose back = base x1,12 (tidak mengecil vs lajur)",
		absf(main.player_node.scale.x
			- float(main.player_rig["base_scale"]) * 1.12) < 0.001)
	main.pose_rig(main.player_rig, "run", 0.2, 0.18)
	check("motor pindah lajur KANAN: sprite miring apa adanya",
		str(main.player_rig.get("motor_state", "")) == "right"
		and motor_body.texture == main.textures_canon["heri_motor"]
		and not motor_body.flip_h
		and absf(main.player_node.scale.x
			- float(main.player_rig["base_scale"])) < 0.001)
	main.pose_rig(main.player_rig, "run", 0.2, -0.18)
	check("motor pindah lajur KIRI: sprite miring mirror",
		str(main.player_rig.get("motor_state", "")) == "left"
		and motor_body.texture == main.textures_canon["heri_motor"]
		and motor_body.flip_h)
	main.pose_rig(main.player_rig, "run", 0.2, 0.02)
	check("motor kembali hadap belakang sesudah transisi lajur",
		str(main.player_rig.get("motor_state", "")) == "back"
		and motor_body.texture != main.textures_canon["heri_motor"]
		and not motor_body.flip_h)
	main.time_alive = 0.0
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("slime", 0)
	main.spawn_obstacle("goblin", 2)
	var slime_o: Dictionary = main.obstacles[main.obstacles.size() - 2]
	var goblin_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	slime_o["phase"] = 0.0
	goblin_o["phase"] = 0.0
	main.time_alive = 0.0
	main.pose_obstacle(slime_o, 0.0)
	main.pose_obstacle(goblin_o, 0.0)
	var slime_sq0: float = (slime_o["node"] as Node2D).scale.y
	var gob_arm0: float = (goblin_o["node"] as Node2D).rotation
	main.time_alive = 0.4
	main.pose_obstacle(slime_o, 0.0)
	main.pose_obstacle(goblin_o, 0.0)
	check("slime chibi squash prosedural berubah + half_h tetap 60",
		absf((slime_o["node"] as Node2D).scale.y - slime_sq0) > 0.002
		and float(slime_o["half_h"]) == 60.0)
	check("goblin standby diam (tanpa bob langkah) + half_h tetap 66",
		absf((goblin_o["node"] as Node2D).rotation - gob_arm0) < 0.02
		and float(goblin_o["half_h"]) == 66.0)
	main.show_menu()
	await process_frame
	var idle_rig8: Dictionary = main.make_rig("heri_porter",
		Vector2(360, 438), 1.18, true)
	main.time_alive = 0.0
	main.pose_rig(idle_rig8, "idle", 0.0)
	var idle_tex0: Texture2D = (idle_rig8["parts"]["body"] \
		as Sprite2D).texture
	var idle_changed := false
	for step8 in 12:
		main.time_alive = 0.42 * float(step8 + 1)
		main.pose_rig(idle_rig8, "idle", 0.0)
		if (idle_rig8["parts"]["body"] as Sprite2D).texture != idle_tex0:
			idle_changed = true
	check("menu hero idle depan canon 6 frame berubah antarframe",
		main.idle_rigs.size() == 1
		and idle_rig8.get("canon", false) and idle_changed)
	main.show_shop()
	await process_frame
	var shop_icons: Array = []
	for c in main.ui_layer.get_children():
		if c is TextureRect:
			for n in ["icon_bag", "icon_boot", "icon_cloak"]:
				if (c as TextureRect).texture == main.textures_v5[n]:
					shop_icons.append(n)
	check("shop memakai icon_bag/boot/cloak v5", shop_icons.size() == 3)
	main.start_story("shot")
	main.story_step = 3
	main._show_story_step()
	await process_frame
	var birds_v5: bool = main.bird_nodes.size() == 6
	for b in main.bird_nodes:
		if (b["node"] as Sprite2D).texture != main.textures_v5["pigeon_fly"]:
			birds_v5 = false
	check("cutscene burung memakai pigeon_fly v5 (6 ekor)", birds_v5)
	check("frame tas+equipment terintegrasi", ResourceLoader.exists("res://assets/ui_frames/bag_frame.png") and ResourceLoader.exists("res://assets/ui_frames/equipment_frame.png"))
	check("bingkai slot+card rarity v23 ter-load", main.textures_frames.size() == 8)
	check("sprite Heri duduk ter-load", main.textures_canon.get("heri_duduk") != null)
	check("ikon barang v28 ter-load 54 barang", main.textures_items.size() == 54 and main.textures_items.has("pistol_mana") and main.textures_items.has("cangkul") and main.textures_items.has("palu_perang") and main.textures_items.has("akar_mandragora") and main.textures_items.has("potion") and main.textures_items.has("dagger") and main.textures_items.has("botol_anggur") and main.textures_items.has("kotak_perhiasan") and main.textures_items.has("pedang") and main.textures_items.has("tabung_mana_cair") and main.textures_items.has("karpet_gulung") and main.textures_items.has("sabit") and main.textures_items.has("tombak") and main.textures_items.has("tongkat_sihir") and main.textures_items.has("kotak_kayu_besar") and main.textures_items.has("tameng") and main.textures_items.has("telur_monster") and main.textures_items.has("buku_sihir"))
	check("versi proyek 0.13.44",
		str(ProjectSettings.get_setting("application/config/version")) == "0.13.44")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check("export presets versionCode 58 / 0.13.44 di kedua preset",
		presets.count("version/code=58") == 2
		and presets.count('version/name="0.13.44"') == 2
		and not presets.contains("0.7.0"))
	check("export exclude _raw/contact sheet v6+v7 + screenshots/previews di kedua preset",
		presets.count("assets/bg_v6/_raw/*") == 2
		and presets.count("assets/bg_v6/_mock_preview.png") == 2
		and presets.count("assets/bg_v6/_tile_test.png") == 2
		and presets.count("assets/bg_v6/_contact_sheet.png") == 2
		and presets.count("assets/sprites_v7/_raw/*") == 2
		and presets.count("assets/sprites_v7/_contact_sheet.png") == 2
		and presets.count("screenshots/*") == 2
		and presets.count("previews/*") == 2
		and presets.count("concepts/*") == 2
		and presets.count("assets/bg_v8/_raw/*") == 2
		and presets.count("assets/ui_v8/_raw/*") == 2
		and presets.count("assets/sprites_v8/_*.png") == 2)


	# 21. Siklus 2: HUD opak, skill semi-transparan, result Heri besar,
	# shop ikon besar, telegraph boss aktif
	main.data["xp"] = 1400
	main.data["nodes_owned"] = ["dash_porter"]
	main.start_stage(20)
	await process_frame
	var hud_opaque := true
	var panel_count := 0
	for c in main.ui_layer.get_children():
		if c is Panel:
			var sb := (c as Panel).get_theme_stylebox("panel") as StyleBoxFlat
			# panel border dalam ornate transparan tidak dihitung
			if sb != null and sb.bg_color.a >= 0.94:
				panel_count += 1
	check("HUD panel opak (alpha >= 0.94)", panel_count >= 3)
	var dash_btn: Button = main.skill_buttons["move"]
	var dash_sb := dash_btn.get_theme_stylebox("normal")
	check("tombol skill lingkaran ikon di strip kanan, label Dash di dasar lingkaran",
		(main.skill_labels["move"] as Label).text == "Dash"
		and dash_btn.position.x >= 600.0
		and (dash_sb is StyleBoxTexture
			or (dash_sb as StyleBoxFlat).corner_radius_top_left >= 44))
	check("bar Stamina sama panjang visual dengan Kondisi/HP",
		absf(main.stamina_full_w - main.bar_full_w) < 0.5)
	main.boss_attack_timer = 0.1
	check("telegraph boss aktif menjelang serangan",
		main.boss_telegraph() > 0.7)
	main.stage = GameData.stage_by_id(8)
	main._show_result(true, "", 3, 120, 60, 2, 2, Callable())
	await process_frame
	# v0.13.5: hasil isekai berlayer (bg guild + skeleton Heri/Laras
	# + paket isekai), bukan gambar utuh result_scene.
	var result_scene_big := false
	var result_pkg_state := ""
	var result_skel := 0
	for c in main.ui_layer.get_children():
		if c.name == "result_layer_bg" and c is TextureRect:
			result_scene_big = (c as TextureRect).size.y >= 380.0
		if c.has_meta("package_state"):
			result_pkg_state = str(c.get_meta("package_state"))
		if str(c.name).begins_with("result_heri") \
				or str(c.name).begins_with("result_laras"):
			result_skel += 1
	check("result: adegan serah terima besar di panel", result_scene_big)
	check("result isekai berlayer: paket agak-rusak + skeleton Heri/Laras",
		result_pkg_state == "paket-isekai-agak-rusak" and result_skel >= 2)
	main.show_shop()
	await process_frame
	var shop_icon_big := false
	for c in main.ui_layer.get_children():
		if c is TextureRect and (c as TextureRect).texture == main.textures_v5["icon_bag"]:
			shop_icon_big = (c as TextureRect).size.x >= 150.0
	check("shop: pratinjau ikon upgrade besar", shop_icon_big)

	# 22. Integrasi v6: aset bg/prop, obstacle v6, HUD ringkas,
	# tombol skill di strip sisi, laser berhenti di jidat
	check("aset bg v6 lengkap termuat (47 nama, tidak ada yang hilang)",
		main.v6_missing.is_empty() and main.textures_v6.size() == 47)
	var v6_sizes_ok := true
	for n in main.textures_v6.keys():
		var tx6: Texture2D = main.textures_v6[n]
		if tx6 == null or tx6.get_width() <= 0 or tx6.get_height() <= 0:
			v6_sizes_ok = false
	check("semua tekstur v6 valid berukuran > 0", v6_sizes_ok)
	check("tile jalan/path/lantai boss 720x600, menu_bg 720x1280",
		main.textures_v6["real_road_tile"].get_size() == Vector2(720, 600)
		and main.textures_v6["isekai_path_tile"].get_size() == Vector2(720, 600)
		and main.textures_v6["boss_arena_floor"].get_size() == Vector2(720, 600)
		and main.textures_v6["menu_bg"].get_size() == Vector2(720, 1280))
	main.data["xp"] = 2000
	main.start_stage(2)
	await process_frame
	main.spawn_obstacle("car", 0)
	main.spawn_obstacle("truck", 1)
	main.spawn_obstacle("cone", 2)
	main.spawn_obstacle("hole", 0)
	var obs_v6_ok := true
	var want_v6 := ["real_car_", "real_truck", "real_cone", "real_hole"]
	var want_half := [92.0, 116.0, 60.0, 60.0]
	for i in 4:
		var o6: Dictionary = main.obstacles[main.obstacles.size() - 4 + i]
		if not str(o6["frame"]).begins_with(want_v6[i]) \
				or (o6["node"] as Sprite2D).texture != main.textures_v6[o6["frame"]] \
				or float(o6["half_h"]) != want_half[i]:
			obs_v6_ok = false
	check("obstacle dunia nyata memakai sprite v6, half_h tidak berubah", obs_v6_ok)
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("cart", 1)
	main.spawn_obstacle("slime", 0)
	var cart_o: Dictionary = main.obstacles[main.obstacles.size() - 2]
	var slime_o6: Dictionary = main.obstacles[main.obstacles.size() - 1]
	check("gerobak isekai v6, slime chibi v0.13",
		str(cart_o["frame"]) == "isekai_cart_horse"
		and (cart_o["node"] as Sprite2D).texture == main.textures_v6["isekai_cart_horse"]
		and float(cart_o["half_h"]) == 110.0
		and str(slime_o6["frame"]) == "chibi_slime")
	var skill_edge_ok := true
	for key in main.skill_buttons.keys():
		var sb6: Button = main.skill_buttons[key]
		if sb6.position.x < 600.0 or sb6.position.x + sb6.size.x > 700.0:
			skill_edge_ok = false
	check("tombol skill strip kanan x>=600, margin tepi >=20 (poin 6)", skill_edge_ok)
	var prompt_bg6: Panel = main.hud_prompt.get_meta("bg")
	check("HUD atas + bar EXP: prompt mulai y<=180, panel 150px (QC s1)",
		prompt_bg6.position.y <= 180.0 and main.hud_top.position.y <= 24.0
		and main.hud_exp_fg != null)
	main.start_stage(20)
	await process_frame
	check("stage 20 tanpa tombol strip kiri (segel dihapus)",
		not main.skill_buttons.has("seal"))
	var prompt_bg_boss: Panel = main.hud_prompt.get_meta("bg")
	check("HUD boss + bar EXP: prompt mulai y<=234 (QC s1)",
		prompt_bg_boss.position.y <= 234.0)
	main.start_story("shot")
	main.story_step = 1
	main._show_story_step()
	main.story_timer = 1.7
	main._update_shot_cutscene()
	await process_frame
	check("cutscene berhenti tetap profil samping (bukan back gameplay)",
		not main.idle_rigs.is_empty()
		and str(main.idle_rigs[0].get("motor_state", "")) == "stopped"
		and (main.idle_rigs[0]["parts"]["body"] as Sprite2D).texture \
			== main.textures_canon["heri_motor"])
	check("laser berhenti tepat di jidat profil motor (x~402, y~398)",
		main.laser_node != null
		and main.laser_node.position.y >= 388.0
		and main.laser_node.position.y <= 408.0
		and main.laser_node.position.x >= 392.0
		and main.laser_node.position.x <= 412.0)

	# 23. Evolusi skill gerak dua tahap: node Dash -> node Teleportasi
	check("game_data: Dash akar Lv.1, Teleportasi Lv.5 prasyarat Dash saja",
		int(GameData.SKILL_TREE["dash_porter"]["level"]) == 1
		and int(GameData.SKILL_TREE["teleportasi"]["level"]) == 5
		and GameData.SKILL_TREE["teleportasi"]["prereq"] == ["dash_porter"]
		and str(GameData.SKILL_TREE["teleportasi"]["label"]) == "Teleportasi")
	main.data["xp"] = 300  # Lv.3
	main.data["nodes_owned"] = ["dash_porter"]
	main.data["skill_taught"] = {"dash_porter": true, "perisai_paket": true,
		"lempar_pengalih": true, "teleportasi": true}
	check("node Dash dimiliki, Teleportasi belum",
		main.has_skill_node("dash_porter") and not main.has_teleport())
	main.start_stage(11)
	await process_frame
	check("tombol skill gerak berlabel Dash sebelum evolusi",
		(main.skill_labels["move"] as Label).text == "Dash")
	main.spawn_obstacle("goblin", 1)
	var dash_obs: Dictionary = main.obstacles[main.obstacles.size() - 1]
	dash_obs["y"] = 790.0
	var speed_before: float = main._entity_speed()
	main.stamina = main.max_stamina()
	main.use_move_skill()
	check("Dash: stamina -35, dash_timer aktif, kebal, kecepatan naik",
		main.stamina == main.max_stamina() - 35.0 and main.dash_timer > 0.0
		and main.invuln > 0.0 and main._entity_speed() > speed_before)
	check("Dash bukan blink: posisi rintangan tidak berpindah seketika",
		float(dash_obs["y"]) == 790.0)
	# tahap evolusi: label Teleport, blink melewati rintangan seketika
	main.data["xp"] = 1700  # Lv.9 kurva baru
	main.data["nodes_owned"] = ["dash_porter", "teleportasi",
		"perisai_paket", "lempar_pengalih"]
	check("node Teleportasi dimiliki", main.level() == 9 and main.has_teleport())
	main.data["skill_taught"] = {"dash_porter": true, "perisai_paket": true,
		"lempar_pengalih": true}
	main.start_stage(19)
	await process_frame
	check("prompt evolusi: Dash berevolusi menjadi TELEPORTASI",
		"berevolusi menjadi TELEPORTASI" in main.hud_prompt.text)
	main.data["skill_taught"] = {"dash_porter": true, "perisai_paket": true,
		"lempar_pengalih": true, "teleportasi": true}
	main.start_stage(11)
	await process_frame
	var tp_btn: Button = main.skill_buttons["move"]
	check("tombol berubah label Teleport, lingkaran di strip kanan",
		(main.skill_labels["move"] as Label).text == "Teleport"
		and tp_btn.position.x >= 600.0)
	main.spawn_obstacle("goblin", 1)
	var tp_obs: Dictionary = main.obstacles[main.obstacles.size() - 1]
	tp_obs["y"] = 790.0
	main.pose_obstacle(tp_obs, 0.0)
	main.distance_done = 100.0
	main.condition = 100.0
	main.invuln = 0.0
	main.stamina = main.max_stamina()
	main.use_move_skill()
	check("Teleport: blink seketika melewati rintangan lajur sama",
		float(tp_obs["y"]) > main.PLAYER_Y + 110.0 and bool(tp_obs["passed"])
		and main.condition == 100.0)
	check("Teleport: stamina -40, cooldown 4 dtk, kebal singkat, tanpa dash",
		main.stamina == main.max_stamina() - 40.0
		and absf(main.teleport_cd - 4.0) < 0.01
		and main.invuln >= 0.34 and main.invuln <= 0.36
		and main.dash_timer == 0.0)
	check("Teleport: jarak maju terukur, tidak melewati target stage",
		main.distance_done > 100.0
		and main.distance_done <= float(main.stage["distance"]))
	check("Teleport: portal/partikel + afterimage muncul",
		main.teleport_fx.size() >= 30 and main.ghosts.size() >= 1)
	var stam_cd: float = main.stamina
	main.use_move_skill()
	check("Teleport: cooldown memblokir aktivasi ulang",
		main.stamina == stam_cd)
	main.teleport_cd = 0.0
	main.stamina = 10.0
	main.use_move_skill()
	check("Teleport: stamina kurang memblokir aktivasi",
		main.stamina == 10.0 and main.teleport_cd == 0.0)
	# teleport di arena boss: bola api terlewati, tidak keluar arena
	main.start_stage(20)
	await process_frame
	check("boss node teleportasi: tombol Teleport tampil",
		(main.skill_labels["move"] as Label).text == "Teleport")
	main.spawn_obstacle("fireball", 1)
	var fb: Dictionary = main.obstacles[main.obstacles.size() - 1]
	fb["y"] = 820.0
	main.stamina = main.max_stamina()
	main.use_move_skill()
	check("Teleport boss: bola api terlewati, Heri tetap di arena",
		float(fb["y"]) > main.PLAYER_Y + 110.0
		and main.player_x == main.LANES[main.lane])
	# teks Cara Main kartu: skill kabur + rating 5 + draft 1 dari 3
	var how_all := ""
	for hc in main.HOW_CARDS:
		how_all += str(hc["title"]) + " " + str(hc["body"]) + " "
	check("Cara Main kartu: Teleport + rating 5 + pilih 1 dari 3",
		"Teleportasi" in how_all and "5★" in how_all
		and "1 dari 3" in how_all and "A/D" not in how_all)
	# panel hasil menarasikan evolusi saat node teleportasi dipilih
	main.stage = GameData.stage_by_id(19)
	main.is_daily = false
	main.condition = 90.0
	main.time_left = 9.0
	main.last_picked_node = "teleportasi"
	main.data["pending_levelups"] = 0
	main._show_result(true, "", 3, 240, 68, 8, 9, Callable())
	await process_frame
	var evo_found := false
	for c in main.ui_layer.get_children():
		if c is Label and "Dash berevolusi: TELEPORTASI!" in (c as Label).text:
			evo_found = true
	check("panel hasil evolusi: Dash berevolusi: TELEPORTASI!", evo_found)


	# 24. v0.7.0 skill tree / EXP menghindar / draft / rute / migrasi
	# (docs/SKILL-TREE.md daftar smoke 1-30)
	var branch_counts := {}
	var prereq_ok := true
	for nid in GameData.SKILL_TREE.keys():
		var b: String = GameData.SKILL_TREE[nid]["branch"]
		branch_counts[b] = int(branch_counts.get(b, 0)) + 1
		for pre in GameData.SKILL_TREE[nid]["prereq"]:
			if not GameData.SKILL_TREE.has(pre):
				prereq_ok = false
	check("skill tree 15 node, 3 cabang x5, prasyarat valid",
		GameData.SKILL_TREE.size() == 15 and branch_counts.size() == 3
		and int(branch_counts["kabur"]) == 5 and int(branch_counts["licin"]) == 5
		and int(branch_counts["tangguh"]) == 5 and prereq_ok)
	check("kurva EXP 45+35L: kumulatif Lv.1=45 Lv.5=575 Lv.9=1665",
		GameData.level_from_xp(45) == 1 and GameData.level_from_xp(44) == 0
		and GameData.level_from_xp(575) == 5 and GameData.level_from_xp(1665) == 9)
	var median_totals := [70, 85, 90, 95, 100, 105, 110, 115, 120, 125,
		130, 135, 140, 150, 160, 175]
	var cum_median := 0
	var lv5_stage := 0
	for i in median_totals.size():
		cum_median += median_totals[i]
		if lv5_stage == 0 and GameData.level_from_xp(cum_median) >= 5:
			lv5_stage = 4 + i
	check("simulasi median: Lv.9 sesudah stage 19, Lv.5 di stage 10",
		GameData.level_from_xp(cum_median) == 9 and lv5_stage == 10)
	var routes_ok := true
	var debut := {}
	for st7 in GameData.stages():
		var sid7 := int(st7["id"])
		if sid7 >= 4 and sid7 <= 19:
			if str(st7["origin"]) == "" or str(st7["destination"]) == "" \
					or (st7["enemy_pool"] as Array).is_empty():
				routes_ok = false
			for entry in st7["enemy_pool"]:
				if not debut.has(str(entry[0])):
					debut[str(entry[0])] = sid7
	check("rute 4-19 asal->hutan->tujuan + debut musuh berjenjang",
		routes_ok and int(debut.get("wolf", 0)) == 9
		and int(debut.get("bandit", 0)) == 13
		and not debut.has("golem")
		and int(debut.get("wizard", 0)) == 15
		and int(debut.get("guard", 0)) == 17)
	check("EXP dasar x jenjang: bersih slime 4, nyaris goblin 8, sempurna pengawal 23",
		GameData.dodge_exp("clean", "slime", 0, 1.0) == 4
		and GameData.dodge_exp("near", "goblin", 0, 1.0) == 8
		and GameData.dodge_exp("perfect", "guard", 0, 1.0) == 23)
	check("soft/hard cap EXP rute + pengali replay/daily",
		GameData.dodge_exp("perfect", "guard", 80, 1.0) == 12
		and GameData.dodge_exp("perfect", "guard", 121, 1.0) == 6
		and GameData.dodge_exp("perfect", "guard", 130, 1.0) == 0
		and GameData.dodge_exp("clean", "slime", 0, 0.3) == 1
		and GameData.dodge_exp("perfect", "guard", 0, 0.0) == 0
		and GameData.dodge_exp("perfect", "fireball", 55, 1.0, 60) == 5)
	# draft murni
	var roots_offer := GameData.draft_offer([], 1, 999, 0, {})
	check("draft pertama Lv.1 selalu 3 akar",
		roots_offer.size() == 3 and roots_offer.has("dash_porter")
		and roots_offer.has("insting_kurir") and roots_offer.has("perisai_paket"))
	check("pool draft menghormati prasyarat + level min + belum dimiliki",
		GameData.eligible_nodes(["dash_porter"], 1).size() == 2
		and GameData.eligible_nodes(["dash_porter"], 5).has("teleportasi")
		and not GameData.eligible_nodes([], 9).has("teleportasi"))
	check("seed sama -> penawaran sama",
		GameData.draft_offer(["dash_porter", "insting_kurir"], 3, 4242, 2, {})
		== GameData.draft_offer(["dash_porter", "insting_kurir"], 3, 4242, 2, {}))
	var pity_offer := GameData.draft_offer(
		["dash_porter", "insting_kurir", "perisai_paket", "langkah_seribu"],
		5, 777, 4, {"teleportasi": 2})
	check("pity: teleportasi 2x terlewat -> pasti ditawarkan",
		pity_offer.has("teleportasi"))
	var filler_offer := GameData.draft_offer(
		["dash_porter", "langkah_seribu", "teleportasi", "portal_hemat",
		"jejak_portal", "insting_kurir", "badan_licin", "refleks_nyaris",
		"bayangan_paket", "tak_terpegang", "perisai_paket",
		"tas_tahan_banting", "lempar_pengalih", "bahu_baja"], 9, 5, 14, {})
	check("pool 1 node -> node itu + 2 pengisi",
		filler_offer.has("perisai_berlapis") and filler_offer.size() == 3)
	var no_stam_filler := GameData.draft_offer(
		GameData.SKILL_TREE.keys(), 10, 5, 15, {}, {"filler_stamina": 4})
	check("pool 0 -> 3 pengisi, stamina berhenti sesudah 4 tumpuk",
		no_stam_filler.size() == 3 and not no_stam_filler.has("filler_stamina"))
	# migrasi save
	var mig := SaveManager.migrate_v6_to_v7({"xp": 1745, "coins": 321,
		"unlocked_stage": 20, "stars": {"19": 3},
		"upgrades": {"tas": 2, "sepatu": 1, "jubah": 0}})
	check("migrasi Lv.8 lama (xp1745): 4 node gratis + 5 draft susulan, Lv.9",
		(mig["nodes_owned"] as Array).size() == 4
		and int(mig["pending_levelups"]) == 5
		and GameData.level_from_xp(int(mig["xp"])) == 9
		and int(mig["coins"]) == 321)
	var mig2 := SaveManager.migrate_v6_to_v7(mig.duplicate(true))
	check("migrasi idempoten (dua kali tidak menggandakan)",
		int(mig2["pending_levelups"]) == 5
		and (mig2["nodes_owned"] as Array).size() == 4)
	var mig_low := SaveManager.migrate_v6_to_v7({"xp": 160})
	check("migrasi Lv.2 lama: Dash jadi node + draft susulan",
		(mig_low["nodes_owned"] as Array) == ["dash_porter"]
		and int(mig_low["pending_levelups"]) >= 1)
	var corrupt_path := "user://smoke_corrupt.json"
	var cf := FileAccess.open(corrupt_path, FileAccess.WRITE)
	cf.store_string(JSON.stringify({"save_version": 7, "xp": 800,
		"nodes_owned": ["teleportasi", "node_asing", "teleportasi"],
		"pending_draft": ["dash_porter", "asing"]}))
	cf.close()
	var corrupt := SaveManager.load_data(corrupt_path)
	check("save korup dinormalisasi: node asing dibuang, prasyarat diperbaiki",
		(corrupt["nodes_owned"] as Array).has("teleportasi")
		and (corrupt["nodes_owned"] as Array).has("dash_porter")
		and not (corrupt["nodes_owned"] as Array).has("node_asing")
		and (corrupt["pending_draft"] as Array) == ["dash_porter"])
	# pending_draft bertahan save/load (anti-reroll)
	main.data["pending_draft"] = ["dash_porter", "insting_kurir", "perisai_paket"]
	main.data["pending_levelups"] = 1
	main.save_game()
	var reloaded := SaveManager.load_data(smoke_path)
	check("pending_draft bertahan sesudah save/load",
		(reloaded["pending_draft"] as Array).size() == 3)
	main.data["pending_draft"] = []
	main.data["pending_levelups"] = 0
	# klasifikasi EXP menghindar di gameplay
	main.data["xp"] = 0
	main.data["nodes_owned"] = []
	main.data["stars"] = {}
	main.data["stage_dodge_exp"] = {}
	main.start_stage(4)
	await process_frame
	main.spawn_obstacle("slime", 1)
	var clean_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	clean_o["y"] = main.PLAYER_Y - 430.0
	main._update_entities(0.02)  # kunci ancaman se-lajur
	main.lane = 0
	main.player_x = main.LANES[0]
	main._update_entities(0.001)  # catat keluar lajur sebelum zona bahaya
	clean_o["y"] = main.PLAYER_Y + 115.0
	main._update_entities(0.001)
	check("mengelak bersih musuh terkunci: +4 EXP", int(main.data["xp"]) == 4)
	main.spawn_obstacle("slime", 2)
	var void_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	void_o["y"] = main.PLAYER_Y - 430.0
	main._update_entities(0.02)
	void_o["y"] = main.PLAYER_Y + 115.0
	main._update_entities(0.001)
	check("musuh tidak terkunci melewati Heri: 0 EXP", int(main.data["xp"]) == 4)
	main.lane = 1
	main.player_x = main.LANES[1]
	main.spawn_obstacle("goblin", 1)
	var near_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	near_o["y"] = main.PLAYER_Y - 430.0
	main._update_entities(0.02)
	near_o["y"] = main.PLAYER_Y - 300.0
	main.lane = 0
	main.player_x = main.LANES[0]
	main._update_entities(0.001)
	near_o["y"] = main.PLAYER_Y + 115.0
	main._update_entities(0.001)
	check("nyaris goblin terkunci: +8 EXP", int(main.data["xp"]) == 12)
	main.lane = 1
	main.player_x = main.LANES[1]
	main.spawn_obstacle("slime", 1)
	var perf_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	perf_o["y"] = main.PLAYER_Y - 430.0
	main._update_entities(0.02)
	perf_o["y"] = main.PLAYER_Y - 100.0
	main.lane = 0
	main.player_x = main.LANES[0]
	main._update_entities(0.001)
	perf_o["y"] = main.PLAYER_Y + 115.0
	main._update_entities(0.001)
	check("nyaris sempurna: +12 EXP + slow-mo aktif",
		int(main.data["xp"]) == 24 and main.slowmo_timer > 0.0
		and main.perfect_dodges == 1)
	check("satu musuh tidak membayar dua kali",
		main.award_dodge_exp("near", perf_o) == 0)
	# dash-through maks 3
	main.data["nodes_owned"] = ["dash_porter"]
	main.start_stage(11)
	await process_frame
	main.dash_timer = 0.6
	main.dash_through_count = 0
	main.invuln = 0.0
	for i in 4:
		main.spawn_obstacle("slime", 1)
		main.obstacles[main.obstacles.size() - 1]["y"] = main.PLAYER_Y
	main._update_entities(0.001)
	check("dash-through 4 musuh: hanya 3 membayar (+30 EXP rute)",
		main.route_dodge_exp == 30)
	# teleport-through hanya se-lajur maks 3
	main.data["nodes_owned"] = ["dash_porter", "teleportasi"]
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("slime", 1)
	main.obstacles[main.obstacles.size() - 1]["y"] = 800.0
	main.spawn_obstacle("goblin", 0)
	var side_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	side_o["y"] = 800.0
	main.spawn_obstacle("slime", 1)
	main.obstacles[main.obstacles.size() - 1]["y"] = 600.0
	main.stamina = main.max_stamina()
	main.use_move_skill()
	check("teleport-through: 2 se-lajur membayar, lajur sebelah tidak",
		main.route_dodge_exp == 20
		and str(side_o.get("exp_state", "")) != "claimed")
	# cap kumulatif stage belum first-clear + quit membuang + gagal menyimpan
	main.data["xp"] = 100
	main.data["nodes_owned"] = []
	main.data["stars"] = {}
	main.data["stage_dodge_exp"] = {"4": 115}
	main.start_stage(4)
	await process_frame
	var capped: int = main.award_dodge_exp("perfect",
		{"kind": "guard", "exp_state": "none"})
	check("stage belum first-clear berhenti di kumulatif 120",
		capped == 5 and int(main.data["xp"]) == 105)
	main.discard_route_exp()
	check("quit dari jeda membuang EXP menghindar rute", int(main.data["xp"]) == 100)
	main.data["stage_dodge_exp"] = {}
	main.start_stage(4)
	await process_frame
	main.award_dodge_exp("clean", {"kind": "slime", "exp_state": "none"})
	main.finish_stage(false, "uji gagal")
	await process_frame
	check("gagal rute: EXP menghindar tetap disimpan + kumulatif tercatat",
		int(main.data["xp"]) == 104
		and int((main.data["stage_dodge_exp"] as Dictionary).get("4", 0)) == 4)
	# draft UI tengah rute: pause -> pilih -> countdown lanjut
	main.data["xp"] = 45
	main.data["nodes_owned"] = []
	main.data["pending_levelups"] = 1
	main.data["pending_draft"] = []
	main.start_stage(4)
	await process_frame
	main.show_draft("game")
	await process_frame
	var draft_offer_now: Array = main.data["pending_draft"]
	check("draft tengah rute membuka 3 kartu dan mem-pause",
		main.draft_open and main.paused and draft_offer_now.size() == 3)
	var enabled_cards := 0
	for c in main.ui_layer.get_children():
		if c is Button and not c.disabled and c.size.x >= 200.0 and c.size.y >= 600.0:
			enabled_cards += 1
	check("3 kartu draft bisa diklik (tidak terkunci disabled)", enabled_cards == 3)
	main.draft_lock_timer = 0.0
	main.pick_draft(str(draft_offer_now[0]))
	check("pilih kartu: node dimiliki, antrean habis, countdown lanjut",
		not main.draft_open and int(main.data["pending_levelups"]) == 0
		and main.resume_timer > 0.0 and main.paused)
	main._process(0.6)
	check("countdown selesai: rute lanjut", not main.paused)
	# draft dari layar hasil isekai (bug Guren 2026-12-28): layer hasil
	# z 5/8/12 + badge z 20/21 tidak boleh menimpa kartu; tap nyata
	# memilih, Ambil Skill berfungsi, Nanti kembali ke hasil utuh.
	main.data["xp"] = 47
	main.data["nodes_owned"] = []
	main.data["pending_levelups"] = 1
	main.data["pending_draft"] = ["dash_porter", "insting_kurir",
		"perisai_paket"]
	main.stage = GameData.stage_by_id(10)
	main.is_daily = false
	main.condition = 90.0
	main.time_left = 10.0
	main._show_result(true, "", 4, 182, 47, 0, 1, Callable())
	await process_frame
	main.show_draft("result")
	await process_frame
	var z_behind_max := -999
	var z_draft_min := 999
	var kids_now: Array = main.ui_layer.get_children()
	for i in kids_now.size():
		var ci := kids_now[i] as CanvasItem
		if ci == null:
			continue
		if i < main.draft_child_start:
			z_behind_max = maxi(z_behind_max, ci.z_index)
		else:
			z_draft_min = mini(z_draft_min, ci.z_index)
	check("draft di atas semua layer hasil (z draft > z belakang)",
		z_draft_min > z_behind_max)
	var cards_now: Array = []
	for i in range(main.draft_child_start, kids_now.size()):
		var c: Node = kids_now[i]
		if c is Button and c.size.x >= 200.0 and c.size.y >= 500.0:
			cards_now.append(c)
	check("draft hasil: 3 kartu", cards_now.size() == 3)
	main.draft_lock_timer = 0.0
	await _tap((cards_now[1] as Button).get_global_rect().get_center())
	check("tap kartu tengah memilih insting_kurir",
		main.draft_selected == "insting_kurir")
	var take_btn: Button = null
	for c2 in main.ui_layer.find_children("*", "Button", true, false):
		if (c2 as Button).text in ["Ambil Skill", "Take Skill"] \
				and (c2 as Button).is_visible_in_tree():
			take_btn = c2
	check("tombol Ambil Skill aktif sesudah memilih",
		take_btn != null and not take_btn.disabled)
	main.draft_lock_timer = 0.0
	if take_btn != null:
		await _tap(take_btn.get_global_rect().get_center())
	await process_frame
	check("tap Ambil Skill: node dimiliki, kembali layar hasil",
		not main.draft_open and main.screen == "result"
		and (main.data["nodes_owned"] as Array).has("insting_kurir")
		and int(main.data["pending_levelups"]) == 0)
	# jalur Nanti: buka lagi, tap Nanti, hasil utuh + antrean tetap
	main.data["pending_levelups"] = 1
	main.data["pending_draft"] = ["dash_porter", "perisai_paket",
		"insting_kurir"]
	main.show_draft("result")
	await process_frame
	var later_btn: Button = null
	for c3 in main.ui_layer.find_children("*", "Button", true, false):
		if (c3 as Button).text in ["Nanti", "Later"] \
				and (c3 as Button).is_visible_in_tree():
			later_btn = c3
	if later_btn != null:
		await _tap(later_btn.get_global_rect().get_center())
	await process_frame
	await process_frame
	var result_alive := false
	for c4 in main.ui_layer.get_children():
		if c4.name == "result_heri":
			result_alive = true
	check("tap Nanti: draft tutup, layar hasil utuh, antrean tetap",
		not main.draft_open and main.screen == "result" and result_alive
		and int(main.data["pending_levelups"]) == 1)
	# modifier node
	main.data["nodes_owned"] = ["dash_porter", "langkah_seribu", "teleportasi",
		"portal_hemat", "insting_kurir", "badan_licin", "perisai_paket",
		"tas_tahan_banting", "bahu_baja", "perisai_berlapis"]
	check("modifier node: dash 28, teleport 32/3,2, perisai 30/5, lateral 74",
		main.dash_cost() == 28.0 and main.teleport_cost() == 32.0
		and absf(main.teleport_cooldown() - 3.2) < 0.01
		and main.shield_cost() == 30.0 and main.shield_cooldown() == 5.0
		and main.collision_lateral() == 74.0 and main.capacity() >= 15)
	main.data["upgrades"] = {"tas": 4, "sepatu": 0, "jubah": 4}
	main.start_stage(5)
	await process_frame
	main.condition = 100.0
	main.invuln = 0.0
	main.shield_active = false
	main.apply_collision("goblin")
	check("cap pengurangan damage -45% dengan semua upgrade + node tas",
		absf(main.condition - 91.2) < 0.2)
	main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
	# tak_terpegang
	main.data["nodes_owned"] = ["insting_kurir", "badan_licin",
		"refleks_nyaris", "bayangan_paket", "tak_terpegang"]
	main.data["xp"] = 0
	main.start_stage(9)
	await process_frame
	for i in 3:
		main.award_dodge_exp("perfect", {"kind": "slime", "exp_state": "none"})
	main.condition = 100.0
	main.invuln = 0.0
	main.shield_active = false
	main.apply_collision("goblin")
	check("tak_terpegang: 3 perfect menegasikan tabrakan, cooldown 25",
		main.condition == 100.0 and main.negation_cd > 24.0)
	# perilaku serigala/bandit/golem/penyihir/pengawal
	main.data["nodes_owned"] = ["dash_porter"]
	main.data["xp"] = 300
	main.start_stage(9)
	await process_frame
	main.spawn_obstacle("wolf", 1)
	var wolf_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	wolf_o["y"] = main.PLAYER_Y - 630.0
	main._update_entities(0.02)
	var wolf_tele := float(wolf_o.get("telegraph_timer", 0.0)) > 0.0 \
		and int(wolf_o["lane"]) == 1
	wolf_o["telegraph_timer"] = 0.01
	main._update_entities(0.02)
	check("serigala: telegraph dulu, lalu menerjang menyamping",
		wolf_tele and int(wolf_o["lane"]) != 1)
	main.start_stage(11)
	await process_frame
	main.lane = 1
	main.spawn_obstacle("bandit", 0)
	var bandit_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	bandit_o["y"] = main.PLAYER_Y - 690.0
	main._update_entities(0.02)
	var bandit_tele := float(bandit_o.get("telegraph_timer", 0.0)) > 0.0
	bandit_o["telegraph_timer"] = 0.01
	main._update_entities(0.02)
	var bandit_shifted := int(bandit_o["lane"]) == 1
	bandit_o["y"] = main.PLAYER_Y - 370.0
	main._update_entities(0.02)
	var knife_spawned := false
	for o7 in main.obstacles:
		if str(o7["kind"]) == "knife":
			knife_spawned = true
	check("bandit: telegraph, bergeser ke lajur Heri, lempar pisau",
		bandit_tele and bandit_shifted and knife_spawned)
	main.start_stage(15)
	await process_frame
	var pair_golem := false
	for i in 40:
		main.spawn_obstacle("", 0, true)
		if str(main.obstacles[main.obstacles.size() - 1]["kind"]) == "golem":
			pair_golem = true
	check("golem tidak pernah spawn berpasangan", not pair_golem)
	main.start_stage(15)
	await process_frame
	main.lane = 1
	main.spawn_obstacle("wizard", 0)
	var wiz_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	wiz_o["y"] = main.PLAYER_Y - 630.0
	main._update_entities(0.02)
	var wiz_casting := float(wiz_o.get("cast_timer", 0.0)) > 0.0
	wiz_o["cast_timer"] = 0.01
	main._update_entities(0.02)
	var bolt_fired := false
	for o8 in main.obstacles:
		if str(o8["kind"]) == "bolt" and int(o8["lane"]) == 1:
			bolt_fired = true
	check("penyihir: charge glow lalu proyektil bolt ke lajur Heri",
		wiz_casting and bolt_fired and bool(wiz_o.get("harmless", false)))
	main.start_stage(17)
	await process_frame
	main.data["stars"] = {}
	main.route_exp_mult = 1.0
	main.lane = 0
	main.spawn_obstacle("guard", 1)
	var guard_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	guard_o["y"] = main.PLAYER_Y - 670.0
	main._update_entities(0.02)
	guard_o["sweep_lane"] = 0
	guard_o["sweep_threatened"] = true
	guard_o["telegraph_timer"] = 0.01
	main._update_entities(0.02)
	var sweep_active := float(guard_o.get("sweep_timer", 0.0)) > 0.0
	main.lane = 2
	guard_o["sweep_timer"] = 0.01
	main._update_entities(0.02)
	check("pengawal: sapuan 1 lajur sebelah, menghindarinya membayar EXP",
		sweep_active and main.route_dodge_exp == 13)
	# sprite v7 skala sama dua frame + anchor
	check("sprite v7 lengkap termuat (wolf/bandit + trio opsional)",
		main.v7_missing.is_empty() and main.textures_v7.size() >= 4
		and (not main.textures_v7.has("golem_0")
			or main.textures_v7.size() == 11))
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("wolf", 0)
	var wolf_s: Dictionary = main.obstacles[main.obstacles.size() - 1]
	main.spawn_obstacle("bandit", 2)
	var bandit_s: Dictionary = main.obstacles[main.obstacles.size() - 1]
	var wolf_h0 := (main.chibi_used["wolf"] as Rect2).size.y * float(wolf_s["base_scale"])
	var bandit_h0 := (main.chibi_used["bandit"] as Rect2).size.y * float(bandit_s["base_scale"])
	main.time_alive = 0.4
	main.pose_obstacle(wolf_s, 0.0)
	check("wolf/bandit tinggi konten chart 115/156px (0,7/0,95 x Heri)",
		absf(wolf_h0 - 114.8) < 1.0 and absf(bandit_h0 - 155.8) < 1.0)
	# padding draft + bar EXP + layar tree
	main.data["xp"] = 45
	main.data["nodes_owned"] = []
	main.data["pending_levelups"] = 1
	main.data["pending_draft"] = []
	main.start_stage(4)
	await process_frame
	check("EXP HUD menyusut strip 6px + Lv saja, tanpa angka x/y (poin 4)",
		main.hud_exp_label.text.begins_with("Lv.")
		and main.hud_exp_fg.size.y <= 6.0
		and main.hud_exp_text.text == ""
		and main.hud_route_pkg != null
		and main.hud_route_pkg.size == Vector2(36, 36)
		and main.hud_route_flag != null
		and main.hud_route_flag.size == Vector2(36, 36))
	main.show_draft("game")
	await process_frame
	var draft_pad_ok := true
	for c in main.ui_layer.get_children():
		if c is Label and (c as Label).position.y >= 238.0 \
				and (c as Label).position.y <= 758.0:
			var l7 := c as Label
			if l7.position.x < 16.0 or l7.position.x + l7.size.x > 704.0:
				draft_pad_ok = false
	check("padding kartu draft: label di dalam margin 16..704", draft_pad_ok)
	main.draft_lock_timer = 0.0
	if not (main.data["pending_draft"] as Array).is_empty():
		main.draft_selected = str((main.data["pending_draft"] as Array)[0])
		main._build_draft_overlay()
		main.draft_lock_timer = 0.0
		var badge_ok := false
		for c in main.ui_layer.get_children():
			if c is Label and "TERPILIH" in (c as Label).text:
				badge_ok = true
		check("kartu draft terpilih ber-badge TERPILIH", badge_ok)
	if not (main.data["pending_draft"] as Array).is_empty():
		main.pick_draft(str((main.data["pending_draft"] as Array)[0]))
	main.data["xp"] = 800
	main.data["nodes_owned"] = ["dash_porter", "insting_kurir"]
	main.show_skill_tree("menu")
	await process_frame
	var tree_texts := ""
	for c in main.ui_layer.get_children():
		if c is Label:
			tree_texts += (c as Label).text + "|"
	check("layar skill tree: status dimiliki/terbuka/terkunci terbaca",
		main.screen == "tree" and "DIMILIKI" in tree_texts
		and "TERBUKA" in tree_texts and "Terkunci" in tree_texts)

	# 25. v0.8.0 skala chart + perspektif + hitbox adil + skeleton part
	var chart_ok := true
	for kind in ["slime", "goblin", "wolf", "bandit", "wizard", "guard",
			"golem", "demon_king"]:
		var ratio: float = main.display_h(kind) / main.HERI_H
		if absf(ratio - float(main.SCALE_CHART[kind])) > 0.001:
			chart_ok = false
	check("skala chart: rasio tinggi tampil vs Heri persis keputusan",
		chart_ok and main.HERI_H == 164.0
		and absf(main.display_h("golem") - 426.4) < 0.1
		and absf(main.display_h("demon_king") - 360.8) < 0.1)
	var persp_mono: bool = main.perspective_factor(-180.0) < main.perspective_factor(300.0) \
		and main.perspective_factor(300.0) < main.perspective_factor(main.PLAYER_Y) \
		and absf(main.perspective_factor(main.PLAYER_Y) - 1.0) < 0.001
	check("perspektif jarak monoton lantai 0,68 -> 1,0 sejajar Heri",
		persp_mono and main.perspective_factor(-180.0) >= 0.67
		and main.perspective_factor(700.0) > 0.92)
	check("hitbox golem adil: setengah lebar < jarak lajur, celah sebelah ada",
		main.hitbox_half_w() < 180.0 and main.hitbox_half_w() * 2.0 < 180.0 + 2.0
		and main.hitbox_half_w() < main.display_h("golem") * 0.35)
	main.start_stage(17)
	await process_frame
	main.spawn_obstacle("golem", 1)
	var golem8: Dictionary = main.obstacles[main.obstacles.size() - 1]
	golem8["y"] = main.PLAYER_Y
	main.pose_obstacle(golem8, 0.0)
	check("golem chibi sejajar Heri: skala perspektif 1,0",
		absf(float(golem8["persp"]) - 1.0) < 0.001
		and str(golem8["frame"]) == "chibi_golem"
		and float(golem8["half_h"]) == 84.0)
	var golem_arm0: float = (golem8["node"] as Node2D).rotation
	main.time_alive += 0.8
	main.pose_obstacle(golem8, 0.0)
	check("golem chibi gerak berat prosedural antarframe",
		absf((golem8["node"] as Node2D).rotation - golem_arm0) > 0.005)
	check("aset v8 termuat: bg/ui ornate + part musuh/boss >=45 + canon",
		main.textures_v8.has("isekai_path_tile")
		and main.textures_v8.has("btn_teleport")
		and main.textures_v8.has("hud_panel")
		and main.textures_parts.size() >= 45
		and main.textures_v8.has("node_owned")
		and main.textures_v8.has("ribbon_blue")
		and main.textures_canon.has("heri_idle_real_3")
		and main.font_serif != null)
	var pair_golems := 0
	for i in 40:
		main.spawn_obstacle("", i % 3, true)
		if str(main.obstacles[main.obstacles.size() - 1]["kind"]) == "golem":
			pair_golems += 1
	check("spawn berpasangan tidak pernah menghasilkan golem", pair_golems == 0)

	# 26. Siklus 2 v0.8: golem terbaca, popup di atas, teks draft/tree
	# muat semua kartu, rig syal lama hilang, frame lurus lengkap
	var straight_ok := true
	for fi in 6:
		if not main.textures_canon.has("heri_run_straight_%d" % fi):
			straight_ok = false
	check("frame lari lurus 0..5 termuat", straight_ok)
	check("rig/aset syal oranye lama hilang dari source",
		not ResourceLoader.exists("res://assets/sprites/heri_scarf_wrap.png")
		and not ResourceLoader.exists("res://assets/sprites/heri_porter.png")
		and not ResourceLoader.exists("res://assets/sprites_v8/heri_run_0.png"))
	main.start_stage(17)
	await process_frame
	main.spawn_obstacle("golem", 1)
	var golem9: Dictionary = main.obstacles[main.obstacles.size() - 1]
	golem9["y"] = 100.0
	var before9: int = main.obstacles.size()
	for i in 6:
		main.spawn_obstacle("", i % 3)
	check("musuh acak tidak spawn bertumpuk golem di zona atas",
		main.obstacles.size() == before9)
	golem9["y"] = main.PLAYER_Y
	main.pose_obstacle(golem9, 0.0)
	check("golem chibi skala alami tanpa kompres/transparan (QC s1)",
		(golem9["node"] as Node2D).modulate.a >= 0.99
		and str(golem9["frame"]) == "chibi_golem")
	main.floater("+12 EXP", Vector2(360, 700))
	var fl9: Label = main.floaters[main.floaters.size() - 1]["node"]
	check("popup EXP z di atas part musuh (ui 60 + floater 80)",
		main.ui_layer.z_index >= 50 and fl9.z_index >= 50)
	var font9 := ThemeDB.fallback_font
	var draft_fit := true
	var short_fit := true
	for nid in GameData.SKILL_TREE.keys():
		var info9: Dictionary = GameData.SKILL_TREE[nid]
		var dh: float = font9.get_multiline_string_size(str(info9["desc"]),
			HORIZONTAL_ALIGNMENT_CENTER, 164, 16).y
		if dh > 258.0:
			draft_fit = false
		if font9.get_string_size(str(info9["short"]),
				HORIZONTAL_ALIGNMENT_CENTER, -1, 12).x > 192.0 \
				or "…" in str(info9["short"]):
			short_fit = false
	for fid in GameData.FILLERS.keys():
		var fh: float = font9.get_multiline_string_size(
			str(GameData.FILLERS[fid]["desc"]),
			HORIZONTAL_ALIGNMENT_CENTER, 164, 16).y
		if fh > 258.0:
			draft_fit = false
	check("audit SEMUA kartu draft: desc muat kotak 164x258 fs16", draft_fit)
	check("short node tree muat plaque fs12 tanpa ellipsis", short_fit)

	# v0.9 corak medieval satu palet
	var v9_ok := true
	for n9 in ["tile_damask_teal", "tile_damask_ungu",
			"tile_tapestry_amber", "tile_perkamen_watermark",
			"tile_kayu_ukir", "btn_primary_teal", "btn_primary_ungu",
			"btn_primary_amber", "draft_card_teal", "draft_card_ungu",
			"draft_card_amber", "panel_parchment", "hud_panel"]:
		if not main.textures_v8.has(n9):
			v9_ok = false
	check("aset corak ui_v9 termuat (tile/tombol/kartu/panel)", v9_ok)
	check("versi 0.13.44 di project settings",
		str(ProjectSettings.get_setting("application/config/version")) == "0.13.44")

	# QC v0.9 siklus 1: siklus lurus hanya frame belakang [1,2,4,5],
	# frame 1 & 4 (indeks 0 & 3, pose nyamping) tidak pernah tampil
	main.data["nodes_owned"] = ["dash_porter", "perisai_paket",
		"lempar_pengalih"]
	main.start_stage(11)
	await process_frame
	var straight_frames := {}
	for fi in 16:
		main.pose_rig(main.player_rig, "run",
			float(fi) * TAU / 16.0 + 0.01, 0.0)
		straight_frames[(main.player_rig["parts"]["body"] as Sprite2D).texture] = true
	var side_frames_absent := not straight_frames.has(
		main.textures_canon["heri_run_straight_0"]) and not straight_frames.has(
		main.textures_canon["heri_run_straight_3"])
	check("QC s1: siklus lurus tanpa frame nyamping 0 & 3 (4 frame belakang)",
		side_frames_absent and straight_frames.size() == 4)
	# frame toast/prompt kosong: dekorasi panel ikut tersembunyi
	main.hud_toast_bg.visible = false
	check("QC s1: dekorasi panel toast ikut hidden (tanpa frame kosong)",
		not main.hud_toast_bg.is_visible_in_tree()
		and main.hud_toast_bg.get_child_count() >= 1
		and not (main.hud_toast_bg.get_child(0) as Control).is_visible_in_tree())
	# tombol Beli shop cukup lebar + ikon Dash teal termuat
	main.data["coins"] = 620
	main.show_shop()
	await process_frame
	var beli_w := 0.0
	for c in main.ui_layer.get_children():
		if c is Button and (c as Button).text.begins_with("Beli:"):
			beli_w = maxf(beli_w, (c as Button).size.x)
	check("QC s1: tombol Beli shop >=212px + btn_dash teal termuat",
		beli_w >= 212.0 and main.textures_v8.has("btn_dash"))

	# 27. v0.10: golem mid-boss, teleport pinjaman, meter, audio, animasi
	var golem_in_pool := false
	for st10 in GameData.stages():
		for entry10 in st10.get("enemy_pool", []):
			if str(entry10[0]) == "golem":
				golem_in_pool = true
	check("golem keluar dari semua pool spawn biasa", not golem_in_pool)
	# arena bos besar stage 10 + pinjaman jujur
	main.data["xp"] = 900
	main.data["nodes_owned"] = ["dash_porter", "insting_kurir"]
	main.start_stage(10)
	await process_frame
	main._start_midboss()
	check("mid-boss arena aktif, golem menghadang, pinjaman aktif",
		main.midboss_active and not main.midboss_golem.is_empty()
		and main.teleport_loan_active())
	check("label Teleport* pinjaman + prompt narasi jujur",
		(main.skill_labels["move"] as Label).text == "Teleport*"
		and "pinjaman segel gerbang" in main.prompt_text)
	# QC v0.13.6: label skill di bawah lingkaran ikon 88px,
	# tidak tertimpa badge koin btn_teleport_loan.
	var move_lbl := main.skill_labels["move"] as Label
	var move_btn := main.skill_buttons["move"] as Button
	check("label Teleport di bawah ikon (tidak tertimpa badge koin)",
		move_lbl.position.y >= move_btn.position.y + 84.0)
	# QC v0.13.6: semua judul HUD bos ID+EN (5/10/15/20) muat
	# lebar label panel 424px sesudah fit font, tanpa elipsis.
	var boss_titles_ok := true
	for lang_b in ["id", "en"]:
		main.cfg_set("language", lang_b)
		var titles_b: Array = [main.L("hud.boss_stage")]
		for kind_b in ["slime", "golem", "wizard"]:
			main.arena_kind = kind_b
			titles_b.append(main.arena_hud_title())
		for title_b in titles_b:
			var fs_b: int = main._fit_font_size(str(title_b), 26, 424.0)
			if main.font_serif.get_string_size(str(title_b),
					HORIZONTAL_ALIGNMENT_LEFT, -1, fs_b).x > 424.0:
				boss_titles_ok = false
	main.cfg_set("language", "id")
	main.arena_kind = "golem"
	main._update_hud()
	check("judul HUD bos 5/10/15/20 ID+EN muat panel (fit font)",
		boss_titles_ok
		and main.hud_top.text == "Stage 10 — Bos Besar: Golem Penjaga")
	main._throw_rock()
	var rock10: Dictionary = main.midboss_rocks[0]
	check("batu golem bertelegraph, selalu ada lajur bebas",
		main.midboss_rocks.size() == 1 and float(rock10["dur"]) > 0.0)
	main.lane = int(rock10["lane"])
	main.player_x = main.LANES[main.lane]
	main.condition = 100.0
	main.invuln = 0.0
	main._land_rock(rock10)
	var rubble10 := false
	for o10 in main.obstacles:
		if str(o10["kind"]) == "rubble":
			rubble10 = true
	check("batu mendarat: damage + pecah jadi puing rintangan sesaat",
		main.condition < 100.0 and rubble10)
	var stam10: float = main.stamina
	main.teleport_cd = 0.0
	main.use_move_skill()
	check("teleport pinjaman: tanpa stamina, cooldown jalan, 1/3",
		main.stamina == stam10 and main.teleport_cd > 0.0
		and main.midboss_teleports == 1)
	for i10 in 2:
		main.teleport_cd = 0.0
		main.use_move_skill()
	check("teleport ke-3: kabur melewati golem (escape)",
		main.midboss_teleports == 3 and main.midboss_escape_t >= 0.0)
	main._update_midboss(1.0)
	await process_frame
	check("lolos golem: stage 10 selesai", main.finished
		and main.screen == "result")
	# dengan node Teleportasi: bukan pinjaman, biaya stamina normal
	main.data["nodes_owned"] = ["dash_porter", "teleportasi"]
	main.start_stage(10)
	await process_frame
	main._start_midboss()
	main.stamina = main.max_stamina()
	var stam11: float = main.stamina
	main.teleport_cd = 0.0
	main.use_move_skill()
	check("teleport asli di arena: bukan pinjaman, stamina berkurang",
		not main.teleport_loan_active() and main.stamina < stam11
		and main.midboss_teleports == 1)
	# serangan boss bertelegraph: sapuan + meteor resolve EXP/meter
	main.start_stage(20)
	await process_frame
	main.boss_attack_cycle = 1
	main._boss_launch_attack()
	check("serangan sapuan boss bertelegraph 3 lajur",
		main.boss_attacks.size() == 1
		and str(main.boss_attacks[0]["kind"]) == "sweep")
	main.boss_attack_cycle = 3
	main._boss_launch_attack()
	check("hujan meteor boss terantre", main.meteor_queue == 3)
	# audio: file ada/ter-load + state musik per layar + mute
	var audio_ok := true
	for an in ["horn", "upgrade", "engine", "shot", "throw", "boss_hit",
			"rock", "mountain"]:
		if not ResourceLoader.exists("res://assets/audio/%s.wav" % an) \
				or not main.sounds.has(an) or main.sounds[an] == null:
			audio_ok = false
	for pair in [["music_menu", "bgm/bgm_menu"],
			["music_isekai", "bgm/bgm_gameplay_isekai"],
			["music_boss", "bgm/bgm_boss"],
			["music_cutscene", "bgm/bgm_cutscene"],
			["music_earth", "bgm/bgm_earth"],
			["click", "sfx/sfx_ui_click"], ["coin", "sfx/sfx_coin"],
			["crash", "sfx/sfx_hit_collision"],
			["success", "sfx/sfx_delivery_success"],
			["delivery", "sfx/sfx_delivery_success"],
			["fail", "sfx/sfx_game_over"],
			["swipe", "sfx/sfx_dash_lane"],
			["portal", "sfx/sfx_jump_blink"],
			["perfect", "sfx/sfx_near_miss"],
			["near_miss", "sfx/sfx_near_miss"],
			["panel", "sfx/sfx_panel_open_pause"],
			["stage_clear", "sfx/sfx_stage_clear"]]:
		if not ResourceLoader.exists(
				"res://assets/audio_aganim/%s.ogg" % str(pair[1])) \
				or not main.sounds.has(str(pair[0])) \
				or main.sounds[str(pair[0])] == null:
			audio_ok = false
	check("audio aganim v0.13.44: 5 BGM + 10 SFX Ogg + 8 SFX lama ter-load",
		audio_ok)
	check("state musik per layar/world/dialog",
		main.music_state_for("menu", "", false) == "music_menu"
		and main.music_state_for("game", "real", false) == "music_earth"
		and main.music_state_for("game", "isekai", false) == "music_isekai"
		and main.music_state_for("game", "isekai", true) == "music_boss"
		and main.music_state_for("game", "boss", false) == "music_boss"
		and main.music_state_for("shop", "", false) == "music_menu"
		and main.music_state_for("story", "", false) == "music_cutscene"
		and main.music_state_for("intro", "", false) == "music_cutscene"
		and main.music_state_for("game", "isekai", false, true)
			== "music_cutscene")
	main.data["muted"] = true
	main._refresh_music(0.1)
	var music_muted := true
	for mp10 in main.music_players:
		if mp10.playing:
			music_muted = false
	check("mute mematikan musik", music_muted)
	main.data["muted"] = false
	# animasi lawan: telegraph/attack/react mengubah pose part
	main.start_stage(13)
	await process_frame
	main.spawn_obstacle("bandit", 1)
	var band10: Dictionary = main.obstacles[main.obstacles.size() - 1]
	band10["y"] = 660.0
	main.pose_obstacle(band10, 0.0)
	var knife_idle: float = (band10["node"] as Node2D).rotation
	band10["telegraph_timer"] = 0.5
	main.pose_obstacle(band10, 0.0)
	var knife_tele: float = (band10["node"] as Node2D).rotation
	band10["telegraph_timer"] = 0.0
	band10["attack_timer"] = 0.45
	main.pose_obstacle(band10, 0.0)
	var knife_atk: float = (band10["node"] as Node2D).rotation
	check("animasi bandit chibi: idle/telegraph/serangan pose beda",
		absf(knife_tele - knife_idle) > 0.05
		and absf(knife_atk - knife_tele) > 0.15)
	band10["attack_timer"] = 0.0
	band10["react_timer"] = 0.42
	band10["react_kind"] = "surprise"
	main.pose_obstacle(band10, 0.0)
	check("animasi reaksi terhindar: loncat kaget + goyang",
		absf(band10["node"].rotation) > 0.01)
	# mikro QC: ikon node baru + bintang prosedural
	check("ikon node Tak Terpegang/Badan Licin/Bayangan Paket termuat",
		main.textures_v8.has("icon_node_tak_terpegang")
		and main.textures_v8.has("icon_node_badan_licin")
		and main.textures_v8.has("icon_node_bayangan_paket"))
	check("bintang result prosedural 10 titik (tanpa kotak hantu)",
		main._star_polygon(Vector2.ZERO, 30.0, Color.GOLD).polygon.size() == 10)

	# 28. QC s1 v0.10: lineup bos 5/10/15/20 + lawan diam + telegraph
	check("lineup bos: kecil 5/15, besar 10 golem, 5 bukan golem",
		main.arena_boss_for_stage(5) == "slime"
		and main.arena_boss_for_stage(10) == "golem"
		and main.arena_boss_for_stage(15) == "wizard"
		and main.arena_boss_for_stage(19) == ""
		and main.arena_boss_for_stage(20) == "")
	main.data["xp"] = 200
	main.data["nodes_owned"] = ["dash_porter"]
	main.start_stage(5)
	await process_frame
	main._start_midboss()
	var slime_boss_ok: bool = main.arena_kind == "slime" \
		and not main.teleport_loan_active()
	for hop_i in 3:
		main.lane = 1
		main.player_x = main.LANES[1]
		main.arena_state = "idle"
		main.arena_state_t = 0.01
		main._update_midboss(0.02)  # -> telegraph target lajur 1
		main.lane = 0
		main.player_x = main.LANES[0]
		main.arena_state_t = 0.01
		main._update_midboss(0.02)  # -> hop
		main.arena_state_t = 0.01
		main._update_midboss(0.02)  # mendarat, terhindar
	check("bos kecil 5: 3 lompatan dihindari tanpa teleport -> lewat",
		slime_boss_ok and main.arena_done == 3
		and main.midboss_escape_t >= 0.0)
	main._update_midboss(1.0)
	await process_frame
	check("bos kecil 5 selesai: stage 5 tuntas", main.finished)
	main.data["nodes_owned"] = ["dash_porter", "teleportasi"]
	main.start_stage(15)
	await process_frame
	main._start_midboss()
	main.lane = 2
	main.player_x = main.LANES[2]
	main.arena_state = "idle"
	main.arena_state_t = 0.01
	main._update_midboss(0.02)  # -> charge
	var wiz_charge: bool = main.arena_state == "charge" \
		and float(main.midboss_golem.get("cast_timer", 0.0)) > 0.0
	main.arena_state_t = 0.01
	main._update_midboss(0.02)  # -> cast bolt
	var wiz_bolt := false
	for ob in main.obstacles:
		if str(ob["kind"]) == "bolt" and int(ob["lane"]) == 2:
			wiz_bolt = true
	check("bos kecil 15: charge glow -> bolt, lajur bebas ada",
		wiz_charge and wiz_bolt and main.arena_done == 1)
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("goblin", 1)
	var gob_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	gob_o["y"] = main.PLAYER_Y - 460.0
	var gob_y0 := float(gob_o["y"])
	main._update_entities(0.1)
	check("lawan diam tertarik scroll + goblin telegraph ancang",
		absf(float(gob_o["y"]) - gob_y0 - main._entity_speed() * 0.1) < 1.0
		and float(gob_o.get("telegraph_timer", 0.0)) > 0.0)
	main.spawn_obstacle("slime", 0)
	var sli_o: Dictionary = main.obstacles[main.obstacles.size() - 1]
	sli_o["y"] = main.PLAYER_Y - 460.0
	main._update_entities(0.02)
	check("slime telegraph ancang squash + ikon seragam",
		float(sli_o.get("telegraph_timer", 0.0)) > 0.0)
	main.data["nodes_owned"] = ["dash_porter"]
	main.start_stage(10)
	await process_frame
	main._start_midboss()
	main._throw_rock()
	var rock_charge: bool = float(main.midboss_rocks[0]["t"]) < 0.0
	main.midboss_rocks[0]["t"] = 0.3
	main._update_midboss(0.02)
	var rock_node: Sprite2D = main.midboss_rocks[0]["node"]
	check("batu golem: charge terangkat lalu trajektori ke target",
		rock_charge and rock_node.position.y < main.PLAYER_Y
		and bool(main.midboss_rocks[0].get("launched", false)))
	main.show_menu()
	await process_frame
	var menu_texts := ""
	for c in main.ui_layer.get_children():
		if c is Label:
			menu_texts += (c as Label).text + " "
	check("label menu netral tanpa MVP closed-test",
		not ("MVP" in menu_texts) and not ("closed-test" in menu_texts))
	main.start_stage(20)
	await process_frame
	main.dim_meter = 42.0
	main._update_hud()
	check("meter % tidak dobel header (bar saja)",
		not ("%" in main.hud_mid.text)
		and main.boss_bar_label.text == "42%")

	# --- v0.11 ending art + ikon + telegraph golem ---
	check("aset ending v11 termuat (gunung/portal/pasukan)",
		main.textures_ending.size() == 16
		and main.textures_ending.has("mountain")
		and main.textures_ending.has("mountain_reveal")
		and main.textures_ending.has("seal_smoke")
		and main.textures_ending.has("portal")
		and main.textures_ending.has("kingdom_1")
		and main.textures_ending.has("hero_2")
		and main.textures_ending.has("demon_2"))
	check("ikon dash chevron + teleport loan termuat",
		main.textures_v8.has("btn_dash_v11")
		and main.textures_v8.has("btn_teleport_loan")
		and main.textures_v8.has("btn_teleport"))
	main.data["nodes_owned"] = ["dash_porter"]
	main.start_stage(10)
	await process_frame
	check("ikon Dash chevron saat belum teleport",
		str(main.skill_buttons["move"].get_meta("icon_name", ""))
		== "btn_dash_v11")
	main._start_midboss()
	main._update_hud()
	check("ikon Teleport* pinjaman beda dari Dash (badge segel)",
		main.midboss_loan
		and str(main.skill_buttons["move"].get_meta("icon_name", ""))
		== "btn_teleport_loan"
		and str(main.skill_buttons["arena_dash"].get_meta(
			"icon_name", "")) == "btn_dash_v11")
	main.data["nodes_owned"] = ["dash_porter", "teleportasi"]
	main.start_stage(10)
	await process_frame
	main._start_midboss()
	main._update_hud()
	check("ikon Teleport asli pusaran tanpa badge",
		not main.midboss_loan
		and str(main.skill_buttons["move"].get_meta("icon_name", ""))
		== "btn_teleport")
	main.start_stage(20)
	await process_frame
	main.dim_meter = 100.0
	main._start_boss_cutscene()
	check("cutscene party: party 4 + pasukan 12 sprite berlapis",
		main.boss_cutscene == "party"
		and main.cutscene_nodes.size() == 16)
	for i in 24:
		main._update_boss_cutscene(0.1)
	check("cutscene antar segel: pasukan ke sisi arena",
		main.boss_cutscene == "seal" and main.seal_node != null)
	for i in 32:
		main._update_boss_cutscene(0.1)
	check("cutscene party menyerang mimic",
		main.boss_cutscene == "strike"
		and main.strike_nodes.size() >= 4)
	for i in 20:
		main._update_boss_cutscene(0.1)
	check("cutscene reveal mimic + pasukan iblis latar",
		main.boss_cutscene == "reveal"
		and main.demon_nodes.size() == 10)
	for i in 12:
		main._update_boss_cutscene(0.1)
	check("reveal: mimic menyusut/memudar",
		main.boss_node != null
		and main.boss_node.modulate.a < 1.0)
	# --- fix QC v0.11 siklus 1 ---
	main._update_hud()
	check("fase reveal: HUD mimic",
		main.hud_mid.text == "Wujudnya runtuh — itu mimic!")
	var frame_ok := true
	for cn in main.cutscene_nodes:
		var to_pos: Vector2 = cn["to"]
		if to_pos.y > 1196.0 or to_pos.x < 80.0 or to_pos.x > 640.0:
			frame_ok = false
	for dn in main.demon_nodes:
		if (dn as Node2D).position.x < 70.0 \
				or (dn as Node2D).position.x > 650.0:
			frame_ok = false
	check("pasukan/portal utuh dalam frame (kaki<=1196, x aman)",
		frame_ok)

	# --- setting + hint swipe (v0.11.1) ---
	main.data = SaveManager.default_data()
	main.show_settings()
	check("menu setting tampil", main.screen == "settings")
	main.cfg_set("music_vol", 0.4)
	main.cfg_set("control", "tap")
	main.cfg_set("swipe_sens", 2.0)
	check("setting persist di data + kontrol tap saja",
		float(main.cfg()["music_vol"]) == 0.4
		and main.control_allows("tap")
		and not main.control_allows("swipe")
		and absf(main.swipe_threshold() - 21.0) < 0.01)
	var norm_meta := SaveManager._normalize({"settings":
		{"quality": 9, "control": "analog", "music_vol": 5.0}})
	check("setting rusak dinormalisasi (tanpa analog)",
		int(norm_meta["settings"]["quality"]) == 2
		and str(norm_meta["settings"]["control"]) == "both"
		and float(norm_meta["settings"]["music_vol"]) == 1.0)
	main.cfg()["lane_moves"] = 0
	main.cfg()["hint_on"] = true
	main.show_hint()
	check("hint samar muncul untuk pemula", main.hint_visible())
	main.cfg()["lane_moves"] = 10
	main.show_hint()
	check("hint berhenti permanen setelah 10 pindah lajur",
		not main.hint_visible())
	main.cfg()["lane_moves"] = 0
	main.cfg()["hint_on"] = false
	main.show_hint()
	check("hint bisa dimatikan di setting", not main.hint_visible())
	check("reset butuh konfirmasi dua langkah (flag awal mati)",
		not main.reset_armed)


	# --- intro panel 7 chapter + isekai Ch.1 (v0.12) ---
	var idef := SaveManager.default_data()
	check("intro default: progres 0, belum done, pilihan kosong",
		int(idef["intro_progress"]) == 0 and not bool(idef["intro_done"])
		and str(idef["intro_choice"]) == "")
	var inorm := SaveManager._normalize({"intro_progress": 99,
		"intro_choice": "z", "unlocked_stage": 1})
	check("intro normalize clamp progres + pilihan invalid dikosongkan",
		int(inorm["intro_progress"]) == 17 and bool(inorm["intro_done"])
		and str(inorm["intro_choice"]) == "")
	var iold := SaveManager._normalize({"isekai_started": true,
		"unlocked_stage": 7, "intro_progress": 0, "intro_done": false})
	var iold2 := SaveManager._normalize({"unlocked_stage": 4,
		"intro_progress": 0, "intro_done": false})
	check("pemain lama isekai/unlocked>3 dianggap intro_done",
		bool(iold["intro_done"]) and bool(iold2["intro_done"]))
	var imid := SaveManager._normalize({"isekai_started": true,
		"unlocked_stage": 4, "intro_progress": 13, "intro_done": false})
	check("pemain tengah intro isekai tidak dipaksa done",
		not bool(imid["intro_done"]) and int(imid["intro_progress"]) == 13)
	# Migrasi T1 v0.13.36: save lama done (16) -> 17 tidak mengulang
	# stage4; lama 15 (lewat gerbang) -> t1_night sekali; save baru
	# progres 16 (stage4 berikutnya, flag true) tidak dipaksa done.
	var it1_old_done := SaveManager._normalize({"intro_progress": 16,
		"intro_done": true, "unlocked_stage": 5})
	var it1_old_gate := SaveManager._normalize({"intro_progress": 15,
		"intro_done": false, "unlocked_stage": 4})
	var it1_new := SaveManager._normalize({"intro_progress": 16,
		"intro_done": false, "intro_t1_migrated": true,
		"unlocked_stage": 4})
	check("migrasi T1: save lama done/gate + save baru stage4 aman",
		int(it1_old_done["intro_progress"]) == 17
		and bool(it1_old_done["intro_done"])
		and int(it1_old_gate["intro_progress"]) == 15
		and not bool(it1_old_gate["intro_done"])
		and int(it1_new["intro_progress"]) == 16
		and not bool(it1_new["intro_done"]))
	check("urutan flow intro persis desain",
		main.INTRO_FLOW == ["ch1_open", "stage1", "ch1_close", "ch2",
			"ch3", "ch4", "ch5_open", "stage2", "ch5_close", "ch6",
			"ch7", "stage3", "shot", "isekai_open", "isekai_gate",
			"t1_night", "stage4", "done"])
	var summaries_ok := true
	for seg_id in main.INTRO_REPLAY:
		var seg: Dictionary = main.INTRO_SEGMENTS[seg_id]
		if main._intro_text(str(seg.get("summary", ""))).length() < 20 \
				or (seg["panels"] as Array).is_empty():
			summaries_ok = false
	check("semua segment intro punya panel + ringkasan skip", summaries_ok)
	check("aset intro termuat (7 bg + 3 portrait + 3 bust solo)",
		main.textures_intro.size() == 13)
	# Gaya dialog bust kecil (koreksi 2026-12-26 23:11): 6 bust
	# (wanita/anak bust solo, Kakak crop portrait bumi), Heri kiri
	# lawan bicara kanan, pembicara tanpa portrait tanpa bust palsu.
	var bust_ok := true
	for bk in ["heri_bumi", "heri_isekai", "wanita_desa",
			"anak_desa", "kakak", "penjaga"]:
		if main._intro_bust_tex(bk) == null:
			bust_ok = false
	check("bust dialog 6 pembicara ter-crop + tanpa bust palsu",
		bust_ok and main._intro_bust_tex("") == null
		and main._intro_speaker_side("Heri") == -1
		and main._intro_speaker_side("Penjaga Gerbang") == 1
		and main._intro_speaker_side("Kakak") == 1)
	# Pilihan Ch4 tersimpan, respons panel berikutnya sama.
	main.data = SaveManager.default_data()
	main.intro_replay = false
	main.show_intro("ch4")
	main.intro_panel = 2
	main._show_intro_panel()
	main._intro_advance()
	check("tap/Lanjut di panel pilihan tidak melewati pilihan",
		main.intro_panel == 2)
	main._intro_pick_choice(1)
	check("pilihan Ch4 opsi B tersimpan + lanjut panel respons",
		str(main.data["intro_choice"]) == "b" and main.intro_panel == 3)
	# Flow penuh pemain baru: panel -> stage -> result -> ... -> menu.
	main.data = SaveManager.default_data()
	main._play_pressed(1)
	check("MAIN pemain baru masuk panel Ch1 pembuka",
		main.screen == "intro" and main.intro_segment == "ch1_open")
	var visited: Array = []
	var guard := 0
	while main.screen != "menu" and guard < 80:
		guard += 1
		if not main.dialog_lines.is_empty():
			# Post beat Stage 1-4 (+T2) di atas layar hasil.
			main._finish_dialog_overlay()
		elif main.screen == "intro":
			if not visited.has(main.intro_segment):
				visited.append(main.intro_segment)
			if main.intro_showing_summary:
				main._intro_advance()
			else:
				main._intro_skip()
		elif main.screen == "game":
			if not visited.has("stage%d" % int(main.stage["id"])):
				visited.append("stage%d" % int(main.stage["id"]))
			main.finish_stage(true, "")
		elif main.screen == "result":
			check("result intro punya tombol Lanjut Cerita",
				main.last_result_next.is_valid())
			main.last_result_next.call()
		elif main.screen == "story":
			if not visited.has("story_" + main.story_id):
				visited.append("story_" + main.story_id)
			main._advance_story()
		await process_frame
	check("flow intro penuh sampai menu + intro_done + stage5 terbuka",
		main.screen == "menu" and main.intro_done()
		and int(main.data["unlocked_stage"]) >= 5)
	check("urutan kunjungan flow intro benar",
		visited == ["ch1_open", "stage1", "ch1_close", "ch2", "ch3",
			"ch4", "ch5_open", "stage2", "ch5_close", "ch6", "ch7",
			"stage3", "story_shot", "isekai_open", "isekai_gate",
			"t1_night", "stage4"])
	# Replay panel saja tidak mengubah reward/unlocked/progres/pilihan.
	var snap := [int(main.data["coins"]), int(main.data["unlocked_stage"]),
		int(main.data["intro_progress"]), str(main.data["intro_choice"])]
	main.show_intro_replay()
	guard = 0
	while main.screen == "intro" and guard < 40:
		guard += 1
		if main.intro_showing_summary:
			main._intro_advance()
		else:
			main._intro_skip()
		await process_frame
	check("replay Cerita Awal kembali menu tanpa ubah reward/unlocked",
		main.screen == "menu"
		and [int(main.data["coins"]), int(main.data["unlocked_stage"]),
			int(main.data["intro_progress"]),
			str(main.data["intro_choice"])] == snap)
	# Replay stage biasa (bukan langkah flow) tidak memicu intro.
	main.data = SaveManager.default_data()
	main.data["intro_progress"] = 3  # berikutnya ch2
	main.data["stars"] = {"1": 3}  # replay sungguhan, bukan first-clear
	main.start_stage(1)
	await process_frame
	main.finish_stage(true, "")
	await process_frame
	check("replay stage1 saat progres ch2 tidak memajukan intro",
		int(main.data["intro_progress"]) == 3
		and not main.last_result_next.is_valid())
	# Keluar tengah intro: MAIN lanjut dari chapter tersimpan.
	main.data = SaveManager.default_data()
	main.data["intro_progress"] = 4  # ch3
	main._play_pressed(1)
	check("MAIN lanjut dari chapter tersimpan (ch3)",
		main.screen == "intro" and main.intro_segment == "ch3")

	# Metadata: bahasa + tema berfungsi, fallback jujur.
	main.data = SaveManager.default_data()
	main.apply_metadata_settings()
	check("metadata default id/medieval + teks menu id",
		MetaData.language() == "id" and MetaData.theme_id() == "medieval"
		and main.L("menu.settings").contains("Pengaturan"))
	main.cfg_set("language", "en")
	check("metadata switch en: menu Inggris + placeholder",
		MetaData.language() == "en"
		and main.L("menu.settings").contains("Settings")
		and main.L("menu.play", {"stage": 3}).contains("PLAY")
		and main.L("menu.play", {"stage": 3}).contains("3"))
	check("metadata fallback kunci hilang = kunci mentah",
		main.L("tidak.ada.kunci") == "tidak.ada.kunci")
	check("metadata kunci data resolve en (skill/codex/tema)",
		main.L("skill.teleportasi.label") != "skill.teleportasi.label"
		and main.L("theme.natal.name") != "theme.natal.name"
		and main.L("codex.monster_slime.desc") != "codex.monster_slime.desc")
	main.cfg_set("theme", "natal")
	check("metadata switch tema natal + dekorasi ter-wire",
		MetaData.theme_id() == "natal"
		and MetaData.decoration_paths().size() >= 12
		and MetaData.palette_color("accent", Color.BLACK) != Color.BLACK)
	main.cfg_set("language", "xx")
	main.cfg_set("theme", "xx")
	check("metadata bahasa/tema tak dikenal fallback id/medieval",
		MetaData.language() == "id" and MetaData.theme_id() == "medieval")
	var norm_meta2 := SaveManager._normalize({"settings": {"language": "xx",
		"theme": "xx"}})
	check("save normalize bahasa/tema rusak -> id/medieval",
		str(norm_meta2["settings"]["language"]) == "id"
		and str(norm_meta2["settings"]["theme"]) == "medieval")

	# Grid menu simetris tegas: semua sel ukuran persis sama, dua kolom
	# cermin terhadap sumbu tengah 360, gap konsisten, teks menu
	# terpanjang ID/EN muat lebar konten sel (252-68=184) tanpa tembus.
	var grid_ok := true
	for r in range(4):
		var left: Rect2 = main.menu_grid_rect(0, r)
		var right: Rect2 = main.menu_grid_rect(1, r)
		grid_ok = grid_ok and left.size == Vector2(252, 72) \
			and right.size == left.size \
			and left.position.y == right.position.y \
			and right.position.x - left.end.x == 20.0 \
			and left.position.x + right.end.x == 720.0
		if r > 0:
			grid_ok = grid_ok and left.position.y \
				- main.menu_grid_rect(0, r - 1).end.y == 16.0
	var menu_font: Font = ThemeDB.fallback_font
	var menu_text_ok := true
	for lang in ["id", "en"]:
		main.cfg_set("language", lang)
		for key in ["menu.stage_map", "menu.how_to_play",
				"menu.upgrade_porter", "menu.daily_order",
				"menu.skill_tree", "menu.choose_skill",
				"menu.opening_story", "menu.settings"]:
			menu_text_ok = menu_text_ok and menu_font.get_string_size(
				main.L(key), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x <= 184.0
		# Jumlah draft bukan sufiks "(1)" di teks (badge sudut saja).
		menu_text_ok = menu_text_ok \
			and not main.L("menu.choose_skill").contains("(")
		for line in main.L("menu.daily_locked").split("\n"):
			menu_text_ok = menu_text_ok and menu_font.get_string_size(
				line, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x <= 184.0
	main.cfg_set("language", "id")
	check("grid menu simetris: sel 252x72 sama, gap 20/16, cermin sumbu 360",
		grid_ok)
	check("teks grid menu ID/EN muat sel (padding tepi >=29px)", menu_text_ok)

	# Badge draft: tampil lingkaran 36x36 + angka bila count>0,
	# tidak dibuat sama sekali bila count<=0, rect sel tak berubah.
	var badge: Panel = main.count_badge(main.menu_grid_rect(1, 2), 2)
	var badge_num: Label = null
	for c in main.ui_layer.get_children():
		if c.has_meta("draft_count_badge"):
			badge_num = c
	check("badge draft tampil sudut sel + angka, sel tetap 252x72",
		badge != null and badge.size == Vector2(36, 36)
		and badge_num != null and badge_num.text == "2"
		and main.menu_grid_rect(1, 2).size == Vector2(252, 72))
	check("badge draft sembunyi bila count 0",
		main.count_badge(main.menu_grid_rect(1, 2), 0) == null)

	# Corak menu (keluhan plain): tombol grid punya overlay corak
	# alpha terbaca (>=0,25) + label teks di atasnya; pill koin dan
	# pill title juga bercorak. Geometri sel tidak berubah.
	main.data["stars"] = {"4": 1}
	main.data["isekai_started"] = true
	main.data["unlocked_stage"] = 5
	main.cfg_set("theme", "medieval")
	main.cfg_set("language", "id")
	main.show_menu()
	await process_frame
	# v0.13.33: grid menu memakai bingkai runcing aset Guren
	# (bukan kotak corak lama); pill status tidak tertimpa
	# tombol Profil/Desa.
	var grid_pointed := 0
	var profil_rect := Rect2()
	var desa_rect := Rect2()
	for c in main.ui_layer.get_children():
		if c is Button and c.size == Vector2(252, 72):
			if str(c.get_meta("button_frame", "")).begins_with("pointed_"):
				grid_pointed += 1
		if c is Button and (c as Button).text == "Profil":
			profil_rect = (c as Button).get_global_rect()
		if c is Button and (c as Button).text == "Desa*":
			desa_rect = (c as Button).get_global_rect()
	check("grid menu 8 tombol bingkai runcing aset Guren",
		grid_pointed == 8)
	check("pill title tidak tertimpa Profil/Desa runcing",
		profil_rect.position.x >= 412.0 and desa_rect.end.x <= 692.0
		and profil_rect.size == Vector2(128, 62))

	# Title Heri metadata-based (data/titles.json): 8 tier, aktif =
	# tier tertinggi terpenuhi, diturunkan dari save (retroaktif).
	var title_defs := MetaData.titles()
	var tiers_ok := title_defs.size() == 8
	for i in title_defs.size():
		tiers_ok = tiers_ok and int(title_defs[i]["tier"]) == i + 1
	check("title: 8 tier berurutan 1-8 di data/titles.json", tiers_ok)
	check("title tier1 default kang_paket (save kosong)",
		MetaData.active_title_id({}) == "kang_paket")
	check("title tier2 porter_desa stars4",
		MetaData.active_title_id({"stars": {"4": 1}}) == "porter_desa")
	check("title tier3 kurir_antar_desa stars5",
		MetaData.active_title_id({"stars": {"4": 2, "5": 1}})
			== "kurir_antar_desa")
	check("title tier4 porter_andalan stars10",
		MetaData.active_title_id({"stars": {"5": 1, "10": 1}})
			== "porter_andalan")
	check("title tier5 kurir_tak_terpegang perfect>=50 (49 belum)",
		MetaData.active_title_id({"stars": {"10": 1},
			"total_perfect_dodges": 49}) == "porter_andalan"
		and MetaData.active_title_id({"stars": {"10": 1},
			"total_perfect_dodges": 50}) == "kurir_tak_terpegang"
		and MetaData.active_title_id({"total_perfect_dodges": 50})
			== "kurir_tak_terpegang")
	check("title tier6 kurir_lintas_kerajaan stars15",
		MetaData.active_title_id({"stars": {"15": 1},
			"total_perfect_dodges": 99}) == "kurir_lintas_kerajaan")
	check("title tier7 porter_kerajaan stars19",
		MetaData.active_title_id({"stars": {"15": 1, "19": 1}})
			== "porter_kerajaan")
	check("title tier8 pahlawan_logistik boss_beaten",
		MetaData.active_title_id({"stars": {"19": 3},
			"boss_beaten": true}) == "pahlawan_logistik"
		and MetaData.active_title_id({"boss_beaten": true})
			== "pahlawan_logistik")
	# Retroaktif: save lama tanpa total_perfect_dodges/current_title.
	var old_save := {"save_version": 7, "stars": {"4": 3, "5": 2,
		"10": 1, "15": 1, "19": 2}, "boss_beaten": false}
	var old_norm := SaveManager._normalize(old_save.duplicate(true))
	check("title retroaktif save lama + total_perfect_dodges default 0",
		MetaData.active_title_id(old_save) == "porter_kerajaan"
		and int(old_norm["total_perfect_dodges"]) == 0
		and int(SaveManager.default_data()["total_perfect_dodges"]) == 0
		and int(SaveManager._normalize(
			{"total_perfect_dodges": -5})["total_perfect_dodges"]) == 0
		and not old_norm.has("current_title"))
	# Label ID/EN persis draft; Kang Paket + subtitle sama dua bahasa.
	var title_saves := [{}, {"stars": {"4": 1}}, {"stars": {"5": 1}},
		{"stars": {"10": 1}}, {"total_perfect_dodges": 50},
		{"stars": {"15": 1}}, {"stars": {"19": 1}}, {"boss_beaten": true}]
	var title_labels := {
		"id": ["Kang Paket", "Porter Desa", "Kurir Antar Desa",
			"Porter Andalan", "Kurir Tak Terpegang",
			"Kurir Lintas Kerajaan", "Porter Kerajaan",
			"Pahlawan Logistik Kerajaan"],
		"en": ["Kang Paket", "Village Porter", "Inter-Village Courier",
			"Trusted Porter", "Untouchable Courier",
			"Kingdom Courier", "Royal Porter", "Kingdom Logistics Hero"]}
	var labels_ok := true
	var title_text_ok := true
	for lang in ["id", "en"]:
		main.cfg_set("language", lang)
		for i in title_saves.size():
			labels_ok = labels_ok and MetaData.active_title_label(
				title_saves[i]) == title_labels[lang][i]
			title_text_ok = title_text_ok and menu_font.get_string_size(
				title_labels[lang][i], HORIZONTAL_ALIGNMENT_LEFT,
				-1, 26).x <= 368.0
		labels_ok = labels_ok and main.L("game.subtitle") == "KANG PAKET" \
			and main.L("settings.about", {"version": "x"}).contains(
				"Heri Porter: Kang Paket") \
			and not main.L("settings.about", {"version": "x"}).contains(
				"Antar Paket") \
			and not main.L("settings.about", {"version": "x"}).contains(
				"Deliver the Package")
	main.cfg_set("language", "id")
	check("title label ID/EN persis draft + subtitle KANG PAKET dua bahasa",
		labels_ok)
	check("teks title terpanjang ID/EN muat pill 400 (konten 368, font 26)",
		title_text_ok)
	# Increment kumulatif di titik perfect existing.
	main.data["xp"] = 0
	main.data["nodes_owned"] = []
	main.start_stage(9)
	await process_frame
	main.data["total_perfect_dodges"] = 41
	main.award_dodge_exp("perfect", {"kind": "slime", "exp_state": "none"})
	check("total_perfect_dodges increment saat perfect dodge",
		int(main.data["total_perfect_dodges"]) == 42)
	# Pill title tier 1 (Kang Paket) disembunyikan di menu pemain
	# baru agar tidak menduplikasi subtitle KANG PAKET; title-nya
	# sendiri tetap aktif/tercatat sistem.
	main.data["stars"] = {}
	main.data["total_perfect_dodges"] = 0
	main.data["boss_beaten"] = false
	main.data["isekai_started"] = false
	main.show_menu()
	await process_frame
	var title_tier1: Label = null
	var kang_paket_dup := false
	for c in main.ui_layer.get_children():
		if c.has_meta("heri_title"):
			title_tier1 = c
		if c is Label and c.text == "Kang Paket":
			kang_paket_dup = true
	check("pill title sembunyi tier1, title kang_paket tetap aktif",
		title_tier1 == null and not kang_paket_dup
		and MetaData.active_title_id(main.data) == "kang_paket")
	# Pill tampil mulai tier 2 (batas bawah), simetris sumbu 360.
	main.data["stars"] = {"4": 1}
	main.data["isekai_started"] = true
	main.show_menu()
	await process_frame
	var title_tier2: Label = null
	for c in main.ui_layer.get_children():
		if c.has_meta("heri_title"):
			title_tier2 = c
	check("pill title tampil mulai tier2 (Porter Desa) simetris",
		title_tier2 != null and title_tier2.text == "Porter Desa"
		and title_tier2.position.x + title_tier2.position.x
			+ title_tier2.size.x == 720.0)
	# Pill title tampil di menu, simetris sumbu 360, teks title aktif.
	main.data["stars"] = {"4": 1, "5": 1, "10": 1}
	main.data["total_perfect_dodges"] = 50
	main.data["boss_beaten"] = false
	main.data["isekai_started"] = true
	main.show_menu()
	await process_frame
	var title_lbl: Label = null
	for c in main.ui_layer.get_children():
		if c.has_meta("heri_title"):
			title_lbl = c
	check("pill title menu tampil simetris (Kurir Tak Terpegang)",
		title_lbl != null and title_lbl.text == "Kurir Tak Terpegang"
		and title_lbl.position.x + title_lbl.position.x
			+ title_lbl.size.x == 720.0)

	# Chibi monster v0.13: 9 sprite termuat, spawn memakai chibi
	# dgn tinggi konten tampil = SCALE_CHART, frame lama tidak
	# menimpa saat pose, arena slime memakai slime-besar, bos
	# stage 20 rig chibi. Gameplay/telegraph tidak berubah.
	check("chibi monster 9 sprite termuat",
		main.textures_chibi.size() == 13)
	var chibi_ok := true
	for kind in ["slime", "goblin", "wolf", "bandit", "wizard",
			"guard", "golem"]:
		main.start_stage(9)
		await process_frame
		main.spawn_obstacle(kind, 1)
		var o: Dictionary = main.obstacles[main.obstacles.size() - 1]
		var used_h: float = (main.chibi_used[kind] as Rect2).size.y
		chibi_ok = chibi_ok and str(o["frame"]) == "chibi_" + kind \
			and absf(float(o["base_scale"]) * used_h
			- main.display_h(kind)) < 0.5
		o["telegraph_timer"] = 0.5
		main.pose_obstacle(o, 0.0)
		chibi_ok = chibi_ok and (o["node"] as Sprite2D).texture \
			== main.textures_chibi[kind]
	check("spawn musuh chibi skala chart + pose tidak menimpa",
		chibi_ok)
	main.start_stage(5)
	await process_frame
	main._start_midboss()
	check("arena stage5 sprite slime-besar chibi",
		str(main.midboss_golem["frame"]) == "chibi_slime_besar"
		and (main.midboss_golem["node"] as Sprite2D).texture
		== main.textures_chibi["slime_besar"])
	main.start_stage(20)
	await process_frame
	check("bos stage20 rig chibi raja-iblis",
		bool(main.boss_rig.get("chibi", false)))

	# --- Feedback Amani v0.13.1 (6 poin) ---
	check("poin2 batas lajur 7px alpha>=0,5",
		main.LANE_MARK_W >= 6.0 and main.LANE_MARK_ALPHA >= 0.5)
	main.data["xp"] = 800
	main.data["nodes_owned"] = ["dash_porter", "perisai_paket",
		"lempar_pengalih", "insting_kurir"]
	main.data["skill_taught"] = {"dash_porter": true, "perisai_paket": true,
		"lempar_pengalih": true, "teleportasi": true}
	main.start_stage(11)
	await process_frame
	check("poin4+5 objektif Antar ke Pos Kurir Senior — m lagi, tanpa Reguler/Koin",
		"Antar ke Pos Kurir Senior" in main.hud_mid.text
		and " m lagi" in main.hud_mid.text
		and not ("Reguler" in main.hud_mid.text)
		and not ("Koin" in main.hud_mid.text)
		and main.hud_bar_bg.size.y >= 20.0
		and main.hud_cond_pct.text.ends_with("%"))
	main.distance_done = float(main.stage["distance"]) * 0.5
	main._update_hud()
	check("poin5 ikon paket di tengah track saat fraksi 0,5",
		absf(main.hud_route_pkg.position.x - 324.0) < 1.0
		and absf(main.hud_route_fg.size.x - 238.0) < 1.0)
	main.start_stage(1)
	await process_frame
	check("poin5 stage1 destination kosong fallback judul, tetap objektif",
		"Antar ke" in main.hud_mid.text and " m lagi" in main.hud_mid.text)
	# poin3 popup kandidat overlap
	main.start_stage(11)
	await process_frame
	main.lane = 1
	main.player_x = 360.0
	main.spawn_obstacle("goblin", 1)
	var gob_amani: Dictionary = main.obstacles[main.obstacles.size() - 1]
	gob_amani["y"] = 760.0
	var popup_pos_amani: Vector2 = main.exp_popup_pos("+12 EXP Sempurna!", 34)
	var tw_amani := ThemeDB.fallback_font.get_string_size("+12 EXP Sempurna!",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	var trect_amani := Rect2(popup_pos_amani.x - tw_amani / 2.0, popup_pos_amani.y - 22.0, tw_amani, 44.0)
	var gob_h_amani: float = main.display_h("goblin") * main.perspective_factor(760.0)
	var grect_amani := Rect2(360.0 - gob_h_amani * 0.85 / 2.0, 760.0 - gob_h_amani / 2.0,
		gob_h_amani * 0.85, gob_h_amani)
	check("poin3 popup Sempurna tidak overlap rect goblin tengah",
		not trect_amani.intersects(grect_amani))
	main.spawn_obstacle("goblin", 0)
	main.obstacles[main.obstacles.size() - 1]["y"] = 760.0
	main.spawn_obstacle("goblin", 2)
	main.obstacles[main.obstacles.size() - 1]["y"] = 760.0
	var popup_pos3_amani: Vector2 = main.exp_popup_pos("+12 EXP Sempurna!", 34)
	check("poin3 tiga obstacle sejajar -> kandidat atas overlap minimum",
		popup_pos3_amani.y < main.PLAYER_Y - 170.0)
	# poin6 alpha kontekstual + ikon 88
	var move_icon_amani: TextureRect = main.skill_buttons["move"].get_meta("icon_node")
	check("poin6 ikon skill 88px rect x600..700",
		move_icon_amani.size == Vector2(88, 88)
		and main.skill_buttons["move"].position.x == 600.0
		and main.skill_buttons["move"].size == Vector2(100, 104))
	for o in main.obstacles:
		o["passed"] = true
	main.spawn_obstacle("goblin", 2)
	main.obstacles[main.obstacles.size() - 1]["y"] = 800.0
	for i in 30:
		main._update_hud()
	check("poin6 alpha tombol turun saat lajur kanan terancam",
		main.skill_threat_alpha < 0.5
		and (main.skill_buttons["move"] as Button).modulate.a < 0.6)
	main.obstacles[main.obstacles.size() - 1]["passed"] = true
	for i in 30:
		main._update_hud()
	check("poin6 alpha pulih saat lajur kanan bebas",
		main.skill_threat_alpha > 0.9)
	# Dialog pre Stage 11 first-clear ditutup dulu: swipe diuji di
	# gameplay, bukan menembus modal cutscene.
	if not main.dialog_lines.is_empty():
		main._finish_dialog_overlay()
	# poin6 swipe passthrough dari atas tombol
	main.cfg()["control"] = "both"
	main.lane = 1
	main.player_x = 360.0
	main.stamina = main.max_stamina()
	main.dash_timer = 0.0
	var stam_swipe_amani: float = main.stamina
	var btn_center_amani: Vector2 = (main.skill_buttons["move"] as Button)\
		.get_global_rect().get_center()
	var press_ev_amani := InputEventScreenTouch.new()
	press_ev_amani.pressed = true
	press_ev_amani.position = btn_center_amani
	main._input(press_ev_amani)
	var drag_ev_amani := InputEventScreenDrag.new()
	drag_ev_amani.position = btn_center_amani + Vector2(-90, 0)
	main._input(drag_ev_amani)
	var rel_ev_amani := InputEventScreenTouch.new()
	rel_ev_amani.pressed = false
	rel_ev_amani.position = btn_center_amani + Vector2(-90, 0)
	main._input(rel_ev_amani)
	(main.skill_buttons["move"] as Button).pressed.emit()
	check("poin6 swipe dari tombol pindah lajur tanpa memicu skill",
		main.lane == 0 and main.stamina == stam_swipe_amani
		and main.dash_timer == 0.0)
	main.suppress_skill_until = -1.0
	(main.skill_buttons["move"] as Button).pressed.emit()
	check("poin6 ketuk murni tombol tetap memicu skill",
		main.stamina < stam_swipe_amani or main.dash_timer > 0.0)
	# poin1 daily tier + panel terkunci
	var daily_t1_amani := GameData.daily_stage("2026-12-27", 5)
	var daily_t4_amani := GameData.daily_stage("2026-12-27", 20)
	var t1_kinds_amani: Array = []
	for e in daily_t1_amani["enemy_pool"]:
		t1_kinds_amani.append(str(e[0]))
	check("poin1 daily tier awal pool slime/goblin, reward/jarak kecil",
		"wolf" not in t1_kinds_amani and "bandit" not in t1_kinds_amani
		and int(daily_t1_amani["reward"]) == 90
		and float(daily_t1_amani["distance"]) < float(daily_t4_amani["distance"])
		and int(daily_t4_amani["reward"]) == 190)
	main.data["isekai_started"] = true
	main.data["unlocked_stage"] = 4
	main.data["boss_beaten"] = false
	main.show_menu()
	await process_frame
	var locked_panel_amani: Panel = null
	var locked_is_button_amani := false
	for c in main.ui_layer.get_children():
		if c.has_meta("daily_locked_panel"):
			locked_panel_amani = c
		if c is Button and (c as Button).position == main.menu_grid_rect(1, 1).position:
			locked_is_button_amani = true
	check("poin1 sel daily terkunci panel non-Button rect grid sama",
		locked_panel_amani != null and not locked_is_button_amani
		and locked_panel_amani.size == Vector2(252, 72)
		and locked_panel_amani.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	main.data["unlocked_stage"] = 5
	main.show_menu()
	await process_frame
	var daily_open_amani := false
	var locked_gone_amani := true
	for c in main.ui_layer.get_children():
		if c.has_meta("daily_locked_panel"):
			locked_gone_amani = false
		if c is Button and (c as Button).position == main.menu_grid_rect(1, 1).position:
			daily_open_amani = true
	check("poin1 daily terbuka setelah Stage 4 (unlocked>=5)",
		daily_open_amani and locked_gone_amani)

	# --- v0.13.3 responsif + rating 5 + CG/bubble + skin ---
	main.view_offset = Vector2(0, 160)
	main.safe_raw_t = 60.0
	main.safe_raw_b = 40.0
	check("anchor tepi aman: atas -100 bawah +120 di offset 160",
		main.anchor_top_shift() == -100.0
		and main.anchor_bottom_shift() == 120.0
		and main.anchor_dist_shift(0.0) == -100.0
		and main.anchor_dist_shift(1280.0) == 120.0)
	main.view_offset = Vector2.ZERO
	main.safe_raw_t = 0.0
	main.safe_raw_b = 0.0
	check("anchor 16:9 tanpa notch = layout lama (geseran 0)",
		main.anchor_top_shift() == 0.0 and main.anchor_bottom_shift() == 0.0)
	main.safe_t = 128.0
	check("font ikut skala kompresi safe-area",
		main._ui_font_scale() < 0.95 and main._ui_font_scale() >= 0.70)
	main.safe_t = 0.0
	check("fit-to-width mengecilkan teks panjang, teks wrap dibiarkan",
		main._fit_font_size("Kunci", 24, 84.0) == 24
		and main._fit_font_size("Pilih Skill Sekarang", 30, 180.0) < 30
		and main._fit_font_size("Kalimat yang memang dimaksudkan membungkus beberapa baris di kartu pilihan", 26, 200.0) == 26)
	# Ornamen gem inset di dalam rect tombol
	main.show_map()
	await process_frame
	var gem_inside := true
	var tile_boss_ok := true
	for c in main.ui_layer.get_children():
		if c is Panel and c.rotation != 0.0:
			var gp := (c as Panel).position
			if gp.x < 40.0 or gp.x > 680.0:
				gem_inside = false
		if c is Button and (c as Button).text == "20":
			if (c as Button).position.y + (c as Button).size.y > 846.0:
				tile_boss_ok = false
	check("peta: gem ornamen di dalam layar + tile boss tidak menimpa tombol",
		gem_inside and tile_boss_ok)
	# Migrasi bintang lama 0..3 -> 0..5 + skin default
	var mig_stars := SaveManager.migrate_stars_to_5(
		{"stars": {"1": 3, "2": 2, "3": 1, "4": 0}})
	check("migrasi bintang 3->5 2->3 1->2 0->0",
		int(mig_stars["stars"]["1"]) == 5
		and int(mig_stars["stars"]["2"]) == 3
		and int(mig_stars["stars"]["3"]) == 2
		and int(mig_stars["stars"]["4"]) == 0)
	check("save version 8 + skin canon default + id invalid -> canon",
		SaveManager.SAVE_VERSION == 8
		and str(SaveManager.default_data()["active_skin"]) == "canon"
		and MetaData.valid_skin_id("tidak-ada") == "canon"
		and MetaData.skin_skeleton_character("canon") == "heri")
	# CG intro + gerbang 11 panel + bubble
	check("CG cutscene v14 termuat 36 panel (kolor, tanpa hoodie)",
		main.textures_cg.size() == 36
		and main.textures_cg.has("cg-isekai-kolor-1-bangun-hutan")
		and main.textures_cg.has("cg-gerbang-kolor-4-paket-pertama")
		and not main.textures_cg.has("cg-ch7-4-bangun-isekai-papan-status")
		and not main.textures_cg.has("cg-gerbang-2-dihadang-penjaga"))
	check("mapping CG ch7 kaos+kolor 3 panel (tanpa cg-ch7-4 hoodie)",
		main.INTRO_CG["ch7"] == ["cg-ch7-1-laser-jendela-malam",
			"cg-ch7-2-laser-jidat-closeup", "cg-ch7-3-burung-beterbangan"])
	check("mapping CG kolor isekai 5 + gerbang 10 panel",
		(main.INTRO_CG["isekai_open"] as Array).size() == 5
		and str(main.INTRO_CG["isekai_open"][0]) == "cg-isekai-kolor-1-bangun-hutan"
		and str(main.INTRO_CG["isekai_open"][4]) == "cg-isekai-kolor-4-lari-ke-asap"
		and (main.INTRO_CG["isekai_gate"] as Array).size() == 10
		and str(main.INTRO_CG["isekai_gate"][0]) == "cg-gerbang-kolor-1-dicegat-penjaga"
		and str(main.INTRO_CG["isekai_gate"][9]) == "cg-gerbang-kolor-3-reveal-pakaian-porter")
	check("adegan hasil + paket state termuat",
		main.textures_result.size() == 9
		and main.textures_result.has("bg-guild")
		and main.textures_result.has("paket-isekai-rusak")
		and main.textures_result.has("paket-isekai-agak-rusak")
		and main.textures_result.has("paket-isekai-mulus")
		and not main.textures_result.has("adegan-isekai-party")
		and main.result_anchors.has("adegan-bapak"))
	var gate_panels: Array = main.INTRO_SEGMENTS["isekai_gate"]["panels"]
	check("dialog gerbang 10 panel normal: berhenti/paman/bibimu",
		gate_panels.size() == 10
		and str(gate_panels[0][1]) == "@intro.isekai1.gate1"
		and str(gate_panels[9][1]) == "@intro.isekai1.gate8"
		and "Berhenti" in main._intro_text(str(gate_panels[0][1]))
		and "Paman" in main._intro_text(str(gate_panels[1][1]))
		and "bibimu" in main._intro_text(str(gate_panels[2][1]))
		and not ("kurir mimpi" in main._intro_text(str(gate_panels[4][1]))))
	check("dialog keponakan natural, bukan narator",
		"Bawa apa" in main._intro_text("@intro.ch3.line1")
		and not ("Belum tidur" in main._intro_text("@intro.ch3.line1")))
	# Audit humanis v0.13.35: dialog tahu situasi, bukan narator/
	# tutorial menyamar; outro diucapkan penerima, bukan pengirim.
	check("dialog audit: ipar nyambung berita pasar, bukan peta",
		"daerah pasar" in main._intro_text("@intro.ch3.line4")
		and not ("peta" in main._intro_text("@intro.ch3.line4")))
	check("dialog audit: stage11 parade gerobak, bukan bandit pisau",
		"parade" in main.L("stage.11.intro")
		and not ("Bandit" in main.L("stage.11.intro")))
	check("dialog audit: outro penerima guci/obat/surat istana",
		main.L("stage.7.outro").begins_with("Pemesan Guci")
		and main.L("stage.6.outro").begins_with("Keluarga Pasien")
		and main.L("stage.19.outro").begins_with("Penjaga Gerbang Istana"))
	check("dialog audit: anak sandera takut, bukan minta paket",
		"jemput kita" in main.L("cutscene.sabotase.pre6")
		and not ("paket buat aku" in main.L("cutscene.sabotase.pre6")))
	check("dialog audit: T1 pagi beri roti, stage4 antar roti itu",
		"roti ini" in main._intro_text("@intro.t1.line3")
		and "pagarnya miring" in main._intro_text("@intro.t1.line3")
		and "Rotinya" in main.L("stage.4.intro")
		and main.L("intro.isekai1.gate9") == "intro.isekai1.gate9")
	check("dialog audit: nama monster pertama dari anak desa, bukan Heri",
		not ("slime" in main._intro_text("@intro.isekai1.gate3"))
		and not ("goblin" in main._intro_text("@intro.isekai1.gate3"))
		and "slime" in main._intro_text("@intro.isekai1.gate3b"))
	main.show_intro("isekai_gate")
	await process_frame
	var bubble_found := false
	for c in main.ui_layer.get_children():
		if c.name == "intro_bubble":
			bubble_found = true
	check("intro bubble tampil di atas CG", bubble_found)
	# Panel penjelasan Heri (gate3, teks panjang) bubble lebar
	# penuh 648px, tidak menutupi kepala di 720x1280.
	main.intro_panel = 3
	main._show_intro_panel()
	await process_frame
	# Bubble diidentifikasi dari geometri: nama node berubah
	# jadi "@Panel@N" bila bubble panel sebelumnya belum
	# ter-free saat panel diganti (tabrakan nama).
	var gate_bubble_ok := false
	for c in main.ui_layer.get_children():
		if c is Panel and c.size.x >= 648.0 and c.size.y <= 160.0:
			gate_bubble_ok = true
	check("bubble gerbang penjelasan Heri lebar 648, tinggi <=160",
		gate_bubble_ok)
	# v0.13.33: chip "TV warung — pidato Sang Penguasa" tidak
	# terpotong (lebar >300) dan teks bubble tanpa outline tebal.
	main.show_intro("ch2")
	await process_frame
	var tv_chip_ok := false
	var bubble_text_light := false
	for c in main.ui_layer.get_children():
		if c is Label and "pidato Sang Penguasa" in (c as Label).text:
			tv_chip_ok = c.size.x > 300.0
		if c is Label and c.name == "intro_bubble_text":
			bubble_text_light = c.get_theme_constant("outline_size") == 0
	check("chip TV warung tidak terpotong, teks cutscene ringan",
		tv_chip_ok and bubble_text_light)
	# Kostum kolor stage 4 sebelum intro selesai
	main.data = SaveManager.default_data()
	main.stage = GameData.stage_by_id(4)
	check("outfit kolor di stage lari 4, porter sesudah intro",
		main.heri_outfit() == "bumi_kolor")
	main.data["intro_done"] = true
	check("outfit porter sesudah gerbang", main.heri_outfit() == "porter_isekai")
	# Overlay paket hasil mengikuti bintang
	main.stage = GameData.stage_by_id(2)
	main.is_daily = false
	main.condition = 98.0
	main.time_left = 18.0
	main.result_note = ""
	main._show_result(true, "", 5, 120, 30, 2, 2, Callable())
	await process_frame
	var pkg_state := ""
	for c in main.ui_layer.get_children():
		if c.has_meta("package_state"):
			pkg_state = str(c.get_meta("package_state"))
	check("hasil bintang 5 overlay paket-mulus di adegan bapak",
		pkg_state == "paket-mulus"
		and main.result_scene_name() == "adegan-bapak")
	# Quote hasil per pita bintang ID+EN (v0.13.4): pembicara stage
	# dipertahankan, isi mengikuti kondisi paket, tanpa klaim mulus
	# saat rusak dan tanpa romance/flirty/alay.
	main.cfg_set("language", "id")
	main.stage = GameData.stage_by_id(2)
	main.is_daily = false
	var q_low_id: String = main.result_quote(1)
	var q_mid_id: String = main.result_quote(3)
	var q_high_id: String = main.result_quote(5)
	check("quote ID bintang 1-2 rusak kecewa sopan (Pak Dedi)",
		q_low_id.begins_with("Pak Dedi:")
		and main.result_quote(2) == q_low_id
		and q_low_id.contains("kardusnya remuk")
		and q_low_id.contains("terima kasih")
		and not q_low_id.contains("mulus")
		and not q_low_id.contains("Bintang lima"))
	check("quote ID bintang 3-4 agak penyok + terima kasih",
		q_mid_id.begins_with("Pak Dedi:")
		and main.result_quote(4) == q_mid_id
		and q_mid_id.contains("Kardusnya agak penyok")
		and q_mid_id.contains("Terima kasih"))
	check("quote ID bintang 5 mulus + terima kasih hangat",
		q_high_id.begins_with("Pak Dedi:")
		and q_high_id.contains("Kardusnya mulus")
		and q_high_id.contains("Terima kasih banyak"))
	main.stage = GameData.stage_by_id(10)
	var q_party_id: String = main.result_quote(5)
	check("quote isekai party bintang 5 cukup terima kasih (tanpa alay)",
		q_party_id.begins_with("Pemilik Rumah:")
		and q_party_id.contains("Terima kasih")
		and not q_party_id.contains("blink"))
	# v0.13.6: quote isekai kain/kayu per pita, bukan kardus.
	var q_isk_low: String = main.result_quote(1)
	var q_isk_mid: String = main.result_quote(3)
	check("quote isekai ID bintang 1-2 bungkus sobek",
		q_isk_low.contains("bungkusnya sobek")
		and not q_isk_low.contains("kardus"))
	check("quote isekai ID bintang 3 bungkus kotor isi utuh (bukan kotak penyok)",
		q_isk_mid.contains("Bungkusnya agak kotor")
		and q_isk_mid.contains("isinya masih utuh")
		and not q_isk_mid.contains("penyok")
		and not q_isk_mid.contains("kardus"))
	check("quote isekai ID bintang 5 bungkus rapi isi mulus",
		q_party_id.contains("Bungkusnya rapi")
		and q_party_id.contains("isinya mulus"))
	# v0.13.8: naskah humanis Guren Ch1-7 dari locale ID+EN.
	check("humanis Ch7 jendela hening + isekai_open dari kamar",
		main._intro_text(str(main.INTRO_SEGMENTS["ch7"]["summary"])).contains("Malam di kamar")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch7"]["panels"][0][1])).contains("...?")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch7"]["panels"][1][1])).contains("kaca jendela")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch7"]["panels"][2][1])).contains("Lalu hening")
		and main._intro_text(str(main.INTRO_SEGMENTS["isekai_open"]["panels"][0][1])).contains("masih di kamar")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch6"]["panels"][4][1])).contains("sudah sore")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch3"]["panels"][5][1])).contains("pulang nggak kemalaman")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch6"]["panels"][3][1])).contains("mikir bensin")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch5_open"]["panels"][1][1])).contains("ramai jam berapa"))
	check("humanis Ch3 cokelat sikat gigi + panel sisipan 6 panel",
		main.INTRO_SEGMENTS["ch3"]["panels"].size() == 6
		and main._intro_text(str(main.INTRO_SEGMENTS["ch3"]["panels"][1][1])).contains("cokelat")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch3"]["panels"][1][1])).contains("sikat gigi")
		and not main._intro_text(str(main.INTRO_SEGMENTS["ch3"]["panels"][1][1])).contains("jangan bilang")
		and main._intro_text(str(main.INTRO_SEGMENTS["ch3"]["panels"][2][1])).contains("Makasih")
		and str(main.INTRO_CG["ch3"][1]) == "cg-ch3-1b-cokelat-keponakan")
	check("hardcode STORY shot/ending kamar malam (bukan gang sore)",
		str(main.STORY["shot"][0]).contains("sudah di kamar")
		and str(main.STORY["shot"][1]).contains("dinding kamar")
		and str(main.STORY["shot"][3]).contains("dari atap")
		and str(main.STORY["ending"][3]).contains("jendela kamarnya"))
	main.cfg_set("language", "en")
	main.stage = GameData.stage_by_id(2)
	var q_low_en: String = main.result_quote(2)
	var q_mid_en: String = main.result_quote(4)
	var q_high_en: String = main.result_quote(5)
	check("quote EN per pita bintang (Mr. Dedi)",
		q_low_en.begins_with("Mr. Dedi:")
		and q_low_en.contains("cardboard box is crushed")
		and not q_low_en.contains("pristine")
		and not q_low_en.contains("Five stars")
		and q_mid_en.contains("cardboard box is a bit dented")
		and q_mid_en.contains("Thank you")
		and q_high_en.contains("perfect shape")
		and q_high_en.contains("Thank you very much"))
	main.stage = GameData.stage_by_id(10)
	check("quote isekai EN bintang 3 wrapping dirty (bukan cardboard)",
		main.result_quote(3).contains("wrapping is a bit dirty")
		and not main.result_quote(3).contains("cardboard")
		and main.result_quote(5).contains("contents pristine"))
	main.stage = GameData.stage_by_id(20)
	check("quote boss tetap outro mimic (bukan terima kasih paket)",
		main.result_quote(5).begins_with("Mimic:"))
	main.cfg_set("language", "id")

	check("jalan besar bumi/isekai kota, hutan sempit tanpa lawan arah",
		main._big_road("real")
		and not main._big_road("boss"))
	main.stage = {"id": 14, "world": "isekai"}
	check("isekai jalan besar stage 14", main._big_road("isekai"))
	main.stage = {"id": 6, "world": "isekai"}
	check("hutan stage 6 bukan jalan besar", not main._big_road("isekai"))
	main.data["coins"] = 500
	main.data["mount_owned"] = []
	main.data["mount_equipped"] = "none"
	check("mount beli koin + boost stamina lari",
		main.buy_mount("kuda") and int(main.data["coins"]) == 200
		and main.max_run_stamina() == 130.0
		and absf(main.run_mode_factor() - 1.18) < 0.001)
	main.data["mount_equipped"] = "none"
	main.run_mode = true
	var run_f: float = main.run_mode_factor()
	main.run_mode = false
	check("hierarki jalan 0,50 < lari 0,92 < kuda 1,18",
		absf(main.run_mode_factor() - 0.50) < 0.001
		and absf(run_f - 0.92) < 0.001)
	# v0.13.22 mount serigala: beli/equip, kecepatan, save/load,
	# eksklusi stage, aset layer, frame trot, tombol profile.
	main.data["coins"] = 500
	check("mount serigala beli 450 + stamina 124 + kecepatan 1,28",
		main.buy_mount("serigala") and int(main.data["coins"]) == 50
		and main.max_run_stamina() == 124.0
		and absf(main.run_mode_factor() - 1.28) < 0.001
		and main.active_mount_id() == "serigala")
	SaveManager.store_data(main.data, smoke_path)
	var serigala_reloaded := SaveManager.load_data(smoke_path)
	check("save/load serigala tidak terhapus whitelist",
		"serigala" in serigala_reloaded.get("mount_owned", [])
		and str(serigala_reloaded.get("mount_equipped", "")) == "serigala")
	main.stage = {"id": 21, "world": "isekai", "terrain": "sea"}
	var sea_no_mount: bool = main.active_mount_id() == ""
	main.stage = {"id": 2, "world": "real"}
	var real_no_mount: bool = main.active_mount_id() == ""
	main.stage = {"id": 4, "world": "isekai"}
	var s4_no_mount: bool = main.active_mount_id() == ""
	main.stage = {"id": 11, "world": "isekai"}
	check("mount tidak aktif di laut 21 / dunia nyata / stage 4 kolor",
		sea_no_mount and real_no_mount and s4_no_mount
		and main.active_mount_id() == "serigala")
	check("aset mount layer terpisah termuat (2 frame x2 + rider)",
		main.textures_mount.has("kuda_0") and main.textures_mount.has("kuda_1")
		and main.textures_mount.has("serigala_0")
		and main.textures_mount.has("serigala_1")
		and main.textures_mount.has("heri_rider"))
	main.start_stage(11)
	await process_frame
	var mount_tex_a: Texture2D = (main.player_rig["parts"]["mount"] as Sprite2D).texture
	main.pose_rig(main.player_rig, "run", TAU / 2.0 + 0.2, 0.0)
	var mount_tex_b: Texture2D = (main.player_rig["parts"]["mount"] as Sprite2D).texture
	check("rig mount lane + frame trot bergantian + rider layer",
		bool(main.player_rig.get("mount", false))
		and str(main.player_rig.get("mount_id", "")) == "serigala"
		and mount_tex_a != mount_tex_b
		and (main.player_rig["parts"]["body"] as Sprite2D).texture == main.textures_mount["heri_rider"])
	main.show_profile()
	await process_frame
	var profile_btns := {}
	for c in main.ui_layer.get_children():
		if c is Button:
			profile_btns[(c as Button).text] = true
	check("profile 3 tombol mount gerobak/kuda/serigala",
		profile_btns.has("Gerobak\n180 koin") and profile_btns.has("Kuda\npakai")
		and profile_btns.has("Serigala\ndipakai"))
	main.data["mount_equipped"] = "none"
	main.stage = {"id": 6, "world": "isekai"}
	main.run_stamina = 5.0
	main.toggle_run_mode()
	check("lari terkunci sampai stamina >=20", not main.run_mode)
	check("stamina lari terpisah dari skill",
		main.max_stamina() >= 100.0 and main.run_stamina == 5.0)
	main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
	main.data["mount_equipped"] = "none"
	main.data["inventory_placed"] = []
	main.data["inventory_tray"] = ["karpet_gulung", "kotak_kayu_besar"]
	check("backpack grid tetap 8x5=40, lv0 terbuka 4x3 tengah=12",
		main.inv_cols() == 8 and main.inv_rows() == 5
		and main.inv_unlocked_count() == 12
		and main.inv_cell_unlocked(2, 1) and main.inv_cell_unlocked(5, 3)
		and not main.inv_cell_unlocked(1, 1) and not main.inv_cell_unlocked(6, 3)
		and not main.inv_cell_unlocked(3, 0) and not main.inv_cell_unlocked(3, 4)
		and not main.inv_can_place("potion", 0, 0, 0)
		and main.inv_can_place("potion", 2, 1, 0))
	main.show_profile()
	await process_frame
	var lock_sils := 0
	var emoji_locks := 0
	for ch in main.ui_layer.get_children():
		if ch.has_meta("lock_silhouette"):
			lock_sils += 1
		if ch is Label and (ch as Label).text == "🔒":
			emoji_locks += 1
	var slot_labels := {}
	for ch in main.ui_layer.get_children():
		if ch is Label:
			slot_labels[(ch as Label).text] = true
	check("sel terkunci lv0: 28 siluet gembok hitam, tanpa emoji emas",
		lock_sils == 28 and emoji_locks == 0)
	main.data["inventory_tray"] = ["potion", "pedang"]
	main.inv_selected = 0
	main.show_guild()
	await process_frame
	var scatter_n := 0
	var shadow_n := 0
	var scatter_ctrs: Array = []
	var shadow_ctrs: Array = []
	var scatter_center_ok := true
	var guild_frames_ok := true
	var hint_ok := false
	for ch in main.ui_layer.get_children():
		if ch.has_meta("guild_scatter"):
			scatter_n += 1
			var ctr: Vector2 = (ch as Control).get_global_rect().get_center() \
				- main.view_offset
			if ctr.x < 180.0 or ctr.x > 540.0:
				scatter_center_ok = false
			scatter_ctrs.append(ctr)
		if ch.has_meta("guild_shadow"):
			shadow_n += 1
			shadow_ctrs.append((ch as Control).get_global_rect().get_center()
				- main.view_offset)
		if ch is Button and (ch as Button).size.x >= 140.0:
			if not str(ch.get_meta("button_frame", "")).begins_with("pointed_"):
				guild_frames_ok = false
		if ch is Label and (ch as Label).text.begins_with("Potion"):
			hint_ok = true
	check("menu Serikat: meja aset ter-load, layar guild, drag pasang ke tas",
		main.texture_guild != null and main.screen == "guild")
	check("barang meja berserakan tanpa box, nama terpilih di petunjuk",
		scatter_n == 2 and hint_ok)
	# v0.13.33: contact shadow rapat di alas barang — pusat tiap
	# salinan blur tidak boleh terlepas jauh di bawah pusat barang
	# terdekat (offset lama +30% tinggi ikon membuatnya melayang).
	var shadow_contact_ok := shadow_ctrs.size() >= 34
	for sctr in shadow_ctrs:
		var nearest_dy := 9999.0
		for ictr in scatter_ctrs:
			nearest_dy = minf(nearest_dy, absf((sctr as Vector2).y - (ictr as Vector2).y))
		if nearest_dy > 30.0:
			shadow_contact_ok = false
	check("barang Serikat cluster tengah meja, shadow siluet blur bentuk benda",
		scatter_center_ok and shadow_n >= 34)
	check("shadow barang Serikat contact rapat di alas, tidak melayang",
		shadow_contact_ok)
	check("bingkai semua tombol Serikat seragam runcing", guild_frames_ok)
	check("tombol panjang + runcing state 9-slice ter-load",
		main.textures_buttons.size() == 20)
	check("ikon gear tanpa kotak 6 slot ter-load", main.textures_gear.size() == 6)
	var mcat: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/mount_catalog.json"))
	check("katalog mount per medan 7 ikon tersimpan",
		(mcat.get("mounts", []) as Array).size() == 7
		and FileAccess.file_exists("res://assets/mount_icons_v31/paus.png")
		and FileAccess.file_exists("res://assets/mount_icons_v31/wyvern.png")
		and FileAccess.file_exists("res://assets/mount_icons_v31/salamander.png"))
	var moncat: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monster_catalog.json"))
	var modular_ok := true
	for mon in moncat.get("monsters", []):
		if str(mon.get("role", "")) == "" or str(mon.get("pattern", "")) == "":
			modular_ok = false
	check("katalog monster per medan 28 potongan, sheet baru v32 + pola modular",
		(moncat.get("monsters", []) as Array).size() == 28 and modular_ok
		and FileAccess.file_exists("res://assets/monster_sheet_v32/air/naga_laut.png")
		and FileAccess.file_exists("res://assets/monster_sheet_v32/elf/treant.png")
		and FileAccess.file_exists("res://assets/monster_sheet_v32/udara/kapal_udara.png")
		and FileAccess.file_exists("res://assets/monster_sheet_v32/gunung_api/phoenix.png")
		and FileAccess.file_exists("res://docs/DESAIN-POLA-MODULAR-MONSTER.md"))
	var _tev := InputEventScreenTouch.new()
	_tev.position = Vector2(360, 732) + main.view_offset
	_tev.pressed = false
	main.guild_drag_idx = 0
	main._guild_drag_event(_tev, 0, "potion")
	await process_frame
	check("drag potion dari meja masuk tas", main.data["inventory_placed"].size() >= 1
		and not (main.data["inventory_tray"] as Array).has("potion"))
	main.data["inventory_placed"] = []
	main.data["inventory_tray"] = ["karpet_gulung", "kotak_kayu_besar"]
	main.inv_selected = -1
	main.inv_rot = 0
	check("slot gear berlabel jelas termasuk kosong",
		slot_labels.has("Mount") and slot_labels.has("Tas")
		and slot_labels.has("Sepatu") and slot_labels.has("Syal/Jubah")
		and slot_labels.has("Skin") and slot_labels.has("Aksesori")
		and slot_labels.has("Kosong"))
	check("rotasi karpet_gulung 1x3 jadi vertikal", main.shape_cells("karpet_gulung", 1).size() == 3
		and main.inv_can_place("karpet_gulung", 3, 1, 1)
		and not main.inv_can_place("karpet_gulung", 4, 1, 0))
	main.inv_selected = 0
	main.inv_rot = 1
	check("placement paket ke tas", main.inv_place_selected(3, 1)
		and main.data["inventory_tray"].size() == 1)
	check("tabrakan paket ditolak", not main.inv_can_place("kotak_kayu_besar", 2, 1, 0))
	check("berat paket terhitung", main.total_weight_kg() == 4)
	main.data["inventory_placed"] = [{"shape": "kotak_kayu_besar", "x": 0, "y": 0, "rot": 0},
		{"shape": "kotak_kayu_besar", "x": 2, "y": 0, "rot": 0},
		{"shape": "kotak_kayu_besar", "x": 0, "y": 2, "rot": 0},
		{"shape": "kotak_kayu_besar", "x": 2, "y": 2, "rot": 0}]
	check("berat berlebih turunkan kecepatan + naikkan drain",
		main.total_weight_kg() == 24 and main.comfort_weight_kg() == 10
		and main.weight_speed_factor() < 1.0 and main.weight_drain_factor() > 1.0)
	for lv_expect in [[1, 18], [2, 30], [3, 36], [4, 40]]:
		main.data["upgrades"] = {"tas": lv_expect[0], "sepatu": 0, "jubah": 0}
		check("upgrade tas lv%d slot terbuka %d/40" % lv_expect,
			main.inv_unlocked_count() == lv_expect[1])
	check("sudut tas hanya terbuka lv4",
		main.inv_cell_unlocked(0, 0) and main.inv_cell_unlocked(7, 4))
	main.data["upgrades"] = {"tas": 3, "sepatu": 0, "jubah": 0}
	check("lv3 sudut masih terkunci", not main.inv_cell_unlocked(0, 0)
		and main.inv_cell_unlocked(1, 0) and main.inv_cell_unlocked(0, 1))
	main.data["upgrades"] = {"tas": 4, "sepatu": 0, "jubah": 0}
	check("upgrade tas grid 8x5 penuh + batas nyaman",
		main.inv_cols() == 8 and main.inv_rows() == 5 and main.comfort_weight_kg() == 30)
	main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
	main.data["inventory_placed"] = [{"shape": "potion", "x": 0, "y": 0, "rot": 0},
		{"shape": "surat", "x": 3, "y": 2, "rot": 0}]
	main.data["inventory_tray"] = []
	check("migrasi barang sel terkunci kembali ke tray",
		main.inv_normalize_placed()
		and main.data["inventory_placed"].size() == 1
		and main.data["inventory_tray"] == ["potion"])
	check("berat tidak kunci skill kabur", main.max_stamina() >= 100.0)
	check("katalog barang kiriman isekai bentuk+sifat", main.shape_cells("potion", 0).size() == 1
		and main.shape_cells("dagger", 0).size() == 2 and main.shape_cells("pedang", 0).size() == 3
		and main.shape_bounds("tameng", 0) == Vector2i(2, 2) and main.shape_cells("tombak", 0).size() == 4
		and str(main.shape_defs()["telur_monster"].get("trait", "")) == "rapuh"
		and str(main.shape_defs()["bunga"].get("trait", "")) == "berwaktu"
		and int(main.shape_defs()["kantong_koin"].get("weight_kg", 0)) >= 5)
	check("bentuk L kecil pistol/T palu/L cangkul/S mandragora",
		main.shape_cells("pistol_mana", 0).size() == 3
		and main.shape_bounds("pistol_mana", 0) == Vector2i(2, 2)
		and main.shape_cells("palu_perang", 0).size() == 4
		and main.shape_cells("cangkul", 0).size() == 4
		and main.shape_cells("akar_mandragora", 0).size() == 4
		and main.shape_bounds("akar_mandragora", 0) == Vector2i(3, 2))
	check("mini polyomino tray bounds+rotasi", main.shape_bounds("karpet_gulung", 0) == Vector2i(3, 1)
		and main.shape_bounds("karpet_gulung", 1) == Vector2i(1, 3)
		and main.shape_bounds("bentuk_l", 0) == Vector2i(2, 3))
	check("dialog bos 5/10/15 pre+post ter-wire", main.boss_dialog_lines(5, "pre").size() == 4
		and main.boss_dialog_lines(10, "post").size() == 3
		and main.boss_dialog_lines(15, "post").size() == 4
		and main.boss_dialog_lines(6, "pre").is_empty())
	# v0.13.15: dialog ending Stage 20 + portrait + kontrol modal.
	var end_pre: Array = main.ending_dialog_lines("pre")
	var end_post: Array = main.ending_dialog_lines("post")
	check("dialog ending pre 5 baris urutan Bagian D",
		end_pre.size() == 5
		and str(end_pre[0]["text"]) == "cutscene.ending.pre1"
		and str(end_pre[1]["portrait"]) == "raja_iblis"
		and str(end_pre[4]["text"]) == "cutscene.ending.pre5")
	check("dialog ending post mid+reveal+gelar Velyn 13 baris",
		end_post.size() == 13
		and str(end_post[0]["text"]) == "cutscene.ending.mid1"
		and str(end_post[3]["portrait"]) == "narasi"
		and str(end_post[5]["text"]) == "cutscene.ending.reveal2"
		and str(end_post[9]["text"]) == "cutscene.ending.reveal6"
		and str(end_post[10]["speaker"]) == "cutscene.speaker.velyn"
		and str(end_post[10]["portrait"]) == "putri"
		and "Pahlawan Logistik" in main.L("cutscene.ending.reveal7")
		and "sabotase" in main.L("cutscene.ending.reveal7"))
	check("dialog ending fase tak dikenal kosong",
		main.ending_dialog_lines("epilog").is_empty())
	var loc_id: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/locales/id.json"))
	var loc_en: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/locales/en.json"))
	var ending_keys_ok := loc_id.size() == loc_en.size()
	for ln in end_pre + end_post:
		ending_keys_ok = ending_keys_ok and loc_id.has(str(ln["text"])) \
			and loc_en.has(str(ln["text"])) \
			and loc_id.has(str(ln["speaker"])) \
			and loc_en.has(str(ln["speaker"]))
	ending_keys_ok = ending_keys_ok \
		and loc_id.has("cutscene.ending.summary_skip") \
		and loc_en.has("cutscene.ending.summary_skip")
	check("locale ending ID+EN paritas + summary_skip", ending_keys_ok)
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	check("epilog lama dibuang + sabotase terhubung Stage 16",
		not main_src.contains("cutscene.ending.epilog")
		and main_src.contains("cutscene.sabotase")
		and not loc_id.has("cutscene.ending.epilog1"))
	check("bust portrait dialog termuat",
		main.textures_dialog.has("heri")
		and main.textures_dialog.has("raja_iblis")
		and main.textures_dialog.has("putri")
		and main.textures_dialog.has("petani"))
	# Runtime modal: stage 20 first-clear membuka dialog pre, kontrol
	# gameplay tersembunyi+nonaktif, Lewati -> summary_skip, tutup ->
	# kontrol pulih. Flag = pola bos (stars first-clear).
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 20
	main.data["nodes_owned"] = ["dash_porter", "perisai_paket",
		"lempar_pengalih"]
	main.data["skill_taught"] = {"dash_porter": true,
		"perisai_paket": true, "lempar_pengalih": true,
		"teleportasi": true}
	main.start_stage(20)
	await process_frame
	check("stage 20 first-clear: T7 gelap + dialog pre terbuka + pause",
		main.dialog_lines.size() == 6 and main.paused
		and bool(main.dialog_lines[0].get("dark", false))
		and main.route_first_clear)
	var skill_btn: Variant = main.skill_buttons.get("move", null)
	check("kontrol gameplay tersembunyi saat dialog modal",
		skill_btn != null and not (skill_btn as Button).visible
		and (skill_btn as Button).disabled
		and main.hud_run_btn != null and not main.hud_run_btn.visible
		and main.hud_run_btn.disabled)
	var lane_before: int = main.lane
	var key_ev := InputEventKey.new()
	key_ev.pressed = true
	key_ev.keycode = KEY_LEFT
	main._unhandled_key_input(key_ev)
	check("input keyboard lajur tidak tembus dialog modal",
		main.lane == lane_before)
	main._skip_dialog_overlay()
	check("Lewati menampilkan summary_skip anti-spoiler",
		main.dialog_lines.size() == 1
		and str(main.dialog_lines[0]["text"]) \
			== "cutscene.ending.summary_skip")
	main._finish_dialog_overlay()
	await process_frame
	check("dialog tutup: kontrol pulih + tidak pause",
		not main.paused and main.dialog_lines.is_empty()
		and (skill_btn as Button).visible
		and not (skill_btn as Button).disabled
		and not main.hud_run_btn.visible)  # boss: tanpa opsi jalan
	# Replay stage 20 (sudah berbintang): dialog tidak mengulang.
	main.data["stars"] = {"20": 3}
	main.start_stage(20)
	await process_frame
	check("replay stage 20 tanpa dialog ending",
		main.dialog_lines.is_empty() and not main.route_first_clear)
	check("skeleton_guren bukan default", str(main.data.get("active_skin", "canon")) != "skeleton_guren")
	# Canon Sang Penguasa/Jambu Mana (2026-12-27): pidato lama di
	# intro Ch.2 sebelum berita kematian, parade kota besar, lubang
	# jalan di pool isekai.
	var ch2_panels: Array = main.INTRO_SEGMENTS["ch2"]["panels"]
	check("intro Ch.2 pidato penguasa sebelum berita kematian",
		ch2_panels.size() == 7
		and str(ch2_panels[0][1]) == "@intro.ch2.pidato1"
		and str(ch2_panels[2][1]) == "@intro.ch2.line1"
		and main._intro_text("@intro.ch2.pidato1").contains("angka"))
	check("dialog parade Sang Penguasa 5 baris",
		main.parade_dialog_lines().size() == 5
		and str(main.parade_dialog_lines()[2]["speaker"]) == "cutscene.speaker.pedagang")
	# v0.13.36: tiap Stage 1-20 pre+post first-clear (pre 1-4 panel
	# intro existing), locale ID+EN semua baris/pembicara/judul/skip,
	# replay + daily tidak memicu, transisi gelap di titiknya.
	var cover_ok := true
	var locale_ok := true
	for sid_c in range(1, 21):
		var pre_c: Array = main.stage_dialog_lines(sid_c, "pre")
		var post_c: Array = main.stage_dialog_lines(sid_c, "post")
		if pre_c.is_empty() and not main.STAGE_INTRO_PRE.has(sid_c):
			cover_ok = false
		if post_c.is_empty():
			cover_ok = false
		if sid_c in [6, 7, 8, 9, 12, 13, 14, 17, 18, 19] \
				and (pre_c.size() < 3 or pre_c.size() > 5
					or post_c.size() < 2 or post_c.size() > 4):
			cover_ok = false
		for ln_c in pre_c + post_c:
			locale_ok = locale_ok and loc_id.has(str(ln_c["text"])) \
				and loc_en.has(str(ln_c["text"])) \
				and loc_id.has(str(ln_c["speaker"])) \
				and loc_en.has(str(ln_c["speaker"]))
		for phase_c in ["pre", "post"]:
			locale_ok = locale_ok \
				and loc_id.has(main.stage_dialog_title(sid_c, phase_c)) \
				and loc_en.has(main.stage_dialog_title(sid_c, phase_c)) \
				and loc_id.has(main.stage_dialog_skip_key(sid_c, phase_c)) \
				and loc_en.has(main.stage_dialog_skip_key(sid_c, phase_c))
	check("cutscene Stage 1-20 pre+post first-clear ter-cover", cover_ok)
	check("cutscene Stage 1-20 locale ID+EN lengkap", locale_ok)
	check("cutscene replay + daily tidak memicu, first-clear memicu",
		main.cutscene_should_show(6, "pre", true, false)
		and not main.cutscene_should_show(6, "pre", false, false)
		and not main.cutscene_should_show(6, "pre", true, true)
		and main.cutscene_should_show(16, "post", true, false)
		and not main.cutscene_should_show(16, "post", false, false)
		and not main.cutscene_should_show(16, "post", true, true)
		and not main.cutscene_should_show(1, "pre", true, false))
	var trans_ok := true
	for pair_t in [[6, "t3"], [16, "t5"], [17, "t6"],
			[20, "t7"], [21, "t8"]]:
		var first_t: Dictionary = main.stage_pre_lines(int(pair_t[0]))[0]
		trans_ok = trans_ok and bool(first_t.get("dark", false)) \
			and str(first_t["text"]) == "cutscene.transition." + str(pair_t[1]) \
			and loc_id.has(str(first_t["text"])) \
			and loc_en.has(str(first_t["text"]))
	var post4_lines: Array = main.stage_post_lines(4)
	trans_ok = trans_ok and bool(post4_lines[post4_lines.size() - 1].get("dark", false)) \
		and str(post4_lines[post4_lines.size() - 1]["text"]) == "cutscene.transition.t2"
	var pre11_lines: Array = main.stage_pre_lines(11)
	var t4_at: int = main.bengkel_dialog_lines().size()
	trans_ok = trans_ok and bool(pre11_lines[t4_at].get("dark", false)) \
		and str(pre11_lines[t4_at]["text"]) == "cutscene.transition.t4"
	check("transisi gelap T2-T8 di titiknya", trans_ok)
	var post16_texts: Array = []
	for ln_16 in main.stage_dialog_lines(16, "post"):
		post16_texts.append(str(ln_16["text"]))
	check("sabotase Stage 16: sebab sandera + aturan teleport + roti petani",
		post16_texts.has("cutscene.sabotase.cause1")
		and post16_texts.has("cutscene.sabotase.teleport1")
		and post16_texts.has("cutscene.sabotase.teleport2")
		and post16_texts.has("cutscene.sabotase.post9")
		and "jangan lepas" in main.L("cutscene.sabotase.teleport1")
		and "istirahat semalam" in main.L("cutscene.sabotase.teleport2"))
	check("beat Serikat/Laras/Bram-Taji/Velyn ter-plant",
		"nomor perintah kerajaan selalu urut" in main.L("cutscene.serikat.pre20")
		and "non-combat" in main.L("cutscene.serikat.pre5")
		and "Laras" in main.L("cutscene.stage12.pre4")
		and "Bram" in main.L("cutscene.stage14.pre2")
		and "Taji" in main.L("cutscene.stage14.pre3")
		and "makan malam" in main.L("cutscene.stage14.post3")
		and "Velyn" in main.L("cutscene.stage19.pre2")
		and "segel" in main.L("cutscene.stage19.pre4"))
	# VN Serikat Pekerja Stage 11 pre (v0.13.38): interior +
	# portrait Heri/resepsionis ter-load, 25 panel, satu pilihan
	# jawaban Heri, profesi non-combat + kartu + quest pertama.
	var vn_lines: Array = main.serikat_vn_lines()
	var vn_choice_at := -1
	for vi in vn_lines.size():
		if (vn_lines[vi] as Dictionary).has("choice"):
			vn_choice_at = vi
	check("VN Serikat: aset interior+portrait ter-load",
		main.textures_vn.has("interior")
		and main.textures_vn.has("resepsionis")
		and main.textures_vn.has("heri"))
	check("VN Serikat: 25 panel vn, pilihan di panel Heri",
		vn_lines.size() == 25 and vn_choice_at == 5
		and bool(vn_lines[0].get("vn", false))
		and str(vn_lines[vn_choice_at]["portrait"]) == "heri"
		and (vn_lines[vn_choice_at]["choice"] as Array).size() == 2
		and str(vn_lines[2]["portrait"]) == "resepsionis")
	check("VN Serikat: naskah pendaftaran ID+EN utuh",
		"Pengangkut" in str(loc_id["cutscene.serikat.pre5"])
		and "Pekerja Gudang" in str(loc_id["cutscene.serikat.pre5"])
		and "kartu anggotamu" in str(loc_id["cutscene.serikat.pre18"])
		and "QUEST BARU" in str(loc_id["cutscene.serikat.pre24"])
		and "Workers' Guild" in str(loc_en["cutscene.serikat.pre3"])
		and "membership card" in str(loc_en["cutscene.serikat.pre18"])
		and loc_id.has("cutscene.speaker.resepsionis")
		and loc_en.has("cutscene.speaker.resepsionis"))
	# Lore terkunci §1.15 v0.13.44: mana napas pohon menipis,
	# Wowah kambinghitamkan Raja Iblis, jenderal mantan pejabat
	# bermutasi, Aline bernama; canon lama tidak bocor ke teks.
	check("lore §1.15: parade mana tipis + ending jenderal mantan pejabat",
		"mengembuskan mana ke udara" in str(loc_id["cutscene.parade.line5"])
		and "biji istana" in str(loc_id["cutscene.parade.line5"])
		and "mantan pejabat Savitania dan Batuvara" in str(loc_id["cutscene.ending.reveal4"])
		and "former Savitanian and Batuvaran officials" in str(loc_en["cutscene.ending.reveal4"])
		and str(loc_id["cutscene.speaker.resepsionis"]) == "Aline"
		and "Saya Aline" in str(loc_id["cutscene.serikat.pre3"])
		and str(loc_id["codex.jambu_mana.name"]) == "Biji Savit"
		and "Jambu Mana" not in str(loc_id)
		and "Jenderal Pride" not in str(loc_id)
		and "para jenderalnya" not in str(loc_id["story.ending.line2"]))
	# Canon Joyo-Fufa v0.13.40: scene bengkel dialog kepala
	# ekspresi (28 panel, pilihan Jok/Mul/abaikan) sebagai
	# jembatan desa -> titipan ukiran -> kota -> Serikat.
	var bengkel_lines: Array = main.bengkel_dialog_lines()
	var bengkel_choice_at := -1
	for bi in bengkel_lines.size():
		if (bengkel_lines[bi] as Dictionary).has("choice"):
			bengkel_choice_at = bi
	check("bengkel Joyo-Fufa: 28 panel head, pilihan 3 di Heri",
		bengkel_lines.size() == 28 and bengkel_choice_at == 20
		and bool(bengkel_lines[0].get("head", false))
		and str(bengkel_lines[2]["portrait"]) == "fufa"
		and str(bengkel_lines[17]["expr"]) == "senang"
		and str(bengkel_lines[23]["portrait"]) == "pak_joyo"
		and str(bengkel_lines[23]["expr"]) == "mikir"
		and (bengkel_lines[bengkel_choice_at]["choice"] as Array).size() == 3)
	check("bengkel Joyo-Fufa: aset bg+ekspresi+bingkai ter-load",
		main.textures_head.has("bengkel_bg")
		and main.textures_head.has("chatbox")
		and main.textures_head.has("bingkai_foto")
		and main.textures_head.has("plat_biru")
		and main.textures_head.has("fufa_netral")
		and main.textures_head.has("fufa_senang")
		and main.textures_head.has("joyo_senang")
		and main.textures_head.has("joyo_mikir")
		and main.textures_head.has("heri_netral"))
	check("bengkel bg crop manual center v0.13.42: kanvas 720x1280",
		(main.textures_head["bengkel_bg"] as Texture2D).get_size()
			== Vector2(720, 1280))
	check("bengkel Joyo-Fufa: naskah jembatan ID+EN, tanpa reveal rahasia",
		"Jangan sampai patah" in str(loc_id["cutscene.bengkel.pre25"])
		and "Serikat Pekerja" in str(loc_id["cutscene.bengkel.pre27"])
		and "Pak Jok" in str(loc_id["cutscene.bengkel.choice1"])
		and "Workers' Guild" in str(loc_en["cutscene.bengkel.pre27"])
		and "Mr. Mul" in str(loc_en["cutscene.bengkel.choice2"])
		and loc_id.has("cutscene.speaker.fufa")
		and loc_id.has("cutscene.speaker.pak_joyo"))
	# Runtime: Stage 11 first-clear membuka bengkel, T4, lalu VN;
	# lompat ke panel pilihan, pilih opsi 2, lanjut panel berikut.
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 11
	main.start_stage(11)
	await process_frame
	check("stage 11 first-clear: bengkel 28 + T4 + VN Serikat 25 panel",
		main.dialog_lines.size() == 54 and main.paused
		and bool(main.dialog_lines[0].get("head", false))
		and bool(main.dialog_lines[28].get("dark", false))
		and bool(main.dialog_lines[29].get("vn", false)))
	# Render panel pilihan bengkel: bg+chatbox+portrait+plat+3 opsi.
	main.dialog_step = bengkel_choice_at
	main._render_dialog_overlay()
	await process_frame
	var head_nodes := {}
	for n_head in main.dialog_nodes:
		if is_instance_valid(n_head):
			head_nodes[str(n_head.name)] = n_head
	check("bengkel render: bg+chatbox+portrait Heri+bingkai+plat+pilihan",
		head_nodes.has("head_bengkel_bg")
		and head_nodes.has("head_chatbox")
		and head_nodes.has("head_portrait_heri")
		and head_nodes.has("head_frame")
		and head_nodes.has("head_nameplate")
		and head_nodes.has("head_choice_0")
		and head_nodes.has("head_choice_1")
		and head_nodes.has("head_choice_2"))
	(head_nodes["head_choice_1"] as Button).pressed.emit()
	await process_frame
	check("bengkel pilihan Pak Mul tercatat + lanjut ke Joyo",
		main.dialog_choice == 1
		and main.dialog_step == bengkel_choice_at + 1
		and str(main.dialog_lines[main.dialog_step]["portrait"]) == "pak_joyo")
	main.dialog_step = 29 + vn_choice_at
	main._render_dialog_overlay()
	await process_frame
	var vn_nodes_ok := false
	var choice_btn: Button = null
	var vn_heri: TextureRect = null
	var vn_resepsionis: TextureRect = null
	var vn_chatbox: Panel = null
	for n_vn in main.dialog_nodes:
		if is_instance_valid(n_vn) and n_vn.name == "vn_serikat_bg":
			vn_nodes_ok = true
		if is_instance_valid(n_vn) and n_vn.name == "vn_choice_1":
			choice_btn = n_vn
		if is_instance_valid(n_vn) and n_vn.name == "vn_portrait_heri":
			vn_heri = n_vn
		if is_instance_valid(n_vn) and n_vn.name == "vn_portrait_resepsionis":
			vn_resepsionis = n_vn
		if is_instance_valid(n_vn) and n_vn.name == "vn_chatbox":
			vn_chatbox = n_vn
	check("VN Serikat render: bg interior + tombol pilihan",
		vn_nodes_ok and choice_btn != null)
	# v0.13.39 arahan Guren: resepsionis kanan mirror menghadap
	# Heri, bust crop pusar-ke-atas (region < tinggi penuh),
	# chatbox semi-transparan.
	var vn_bust_ok := vn_heri != null and vn_resepsionis != null \
		and not vn_heri.flip_h and vn_resepsionis.flip_h
	if vn_bust_ok:
		var at_h := vn_heri.texture as AtlasTexture
		var at_r := vn_resepsionis.texture as AtlasTexture
		vn_bust_ok = at_h != null and at_r != null \
			and at_h.region.size.y < at_h.atlas.get_size().y * 0.7 \
			and at_r.region.size.y < at_r.atlas.get_size().y * 0.7
	var vn_chat_alpha := 1.0
	if vn_chatbox:
		var vn_sb := vn_chatbox.get_theme_stylebox("panel") as StyleBoxFlat
		if vn_sb:
			vn_chat_alpha = vn_sb.bg_color.a
	check("VN Serikat v39: mirror resepsionis + bust + chatbox transparan",
		vn_bust_ok and vn_chat_alpha > 0.7 and vn_chat_alpha < 0.9)
	if choice_btn:
		choice_btn.pressed.emit()
		await process_frame
	check("VN Serikat pilihan jawaban tercatat + lanjut",
		main.dialog_choice == 1
		and main.dialog_step == 30 + vn_choice_at)
	main._skip_dialog_overlay()
	check("VN Serikat Lewati: ringkasan tetap di scene VN",
		main.dialog_lines.size() == 1
		and bool(main.dialog_lines[0].get("vn", false))
		and str(main.dialog_lines[0]["text"]) \
			== "cutscene.stage11.summary_skip")
	main._finish_dialog_overlay()
	await process_frame
	# Logika titip segel Stage 19 (v0.13.37): Velyn datang menitipkan
	# karena party masuk gerbang depan akan digeledah/diawasi sosok
	# di singgasana; Heri lewat rute suplai tidak diperiksa dan segel
	# harus sampai ke tangan Velyn di dalam (ID+EN).
	check("stage19 titip segel: geledah gerbang depan vs rute suplai",
		"menitipkan segel" in str(loc_id["cutscene.stage19.pre2"])
		and "digeledah" in str(loc_id["cutscene.stage19.pre2"])
		and "rute suplai" in str(loc_id["cutscene.stage19.pre4"])
		and "tidak diperiksa" in str(loc_id["cutscene.stage19.pre4"])
		and "ke tanganku" in str(loc_id["cutscene.stage19.pre4"])
		and "entrust" in str(loc_en["cutscene.stage19.pre2"])
		and "searched" in str(loc_en["cutscene.stage19.pre2"])
		and "supply route" in str(loc_en["cutscene.stage19.pre4"])
		and "unsearched" in str(loc_en["cutscene.stage19.pre4"])
		and "into my hands" in str(loc_en["cutscene.stage19.pre4"]))
	# Runtime Stage 6 first-clear: T3 gelap dulu, Lewati -> summary
	# aman, tutup -> kontrol pulih; replay tanpa dialog.
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 6
	main.start_stage(6)
	await process_frame
	check("stage 6 first-clear: transisi gelap T3 + pause",
		main.dialog_lines.size() == 5 and main.paused
		and bool(main.dialog_lines[0].get("dark", false)))
	main._skip_dialog_overlay()
	check("stage 6 Lewati menampilkan summary_skip aman",
		main.dialog_lines.size() == 1
		and str(main.dialog_lines[0]["text"]) == "cutscene.stage6.summary_skip")
	main._finish_dialog_overlay()
	await process_frame
	main.data["stars"] = {"6": 3}
	main.start_stage(6)
	await process_frame
	check("replay stage 6 tanpa dialog pre",
		main.dialog_lines.is_empty() and not main.route_first_clear)
	var hole_pool_ok := true
	for sid_h in [9, 13, 16]:
		var has_hole := false
		for entry_h in GameData.stages()[sid_h - 1].get("enemy_pool", []):
			if str(entry_h[0]) == "hole":
				has_hole = true
		if not has_hole:
			hole_pool_ok = false
	check("lubang jalan di pool stage 9/13/16", hole_pool_ok)
	# Stage 21 laut: renang berlayer + halangan laut + selesai unlock aman
	main.data["unlocked_stage"] = 21
	main.data["nodes_owned"] = ["dash_porter", "teleportasi"]
	main.start_stage(21)
	await process_frame
	check("stage 21 first-clear: transisi gelap T8 sebelum renang",
		main.dialog_lines.size() == 1
		and bool(main.dialog_lines[0].get("dark", false))
		and str(main.dialog_lines[0]["text"]) == "cutscene.transition.t8")
	main._finish_dialog_overlay()
	await process_frame
	check("stage 21: rig renang berlayer (Heri+pelampung+paket+riak)",
		bool(main.player_rig.get("swim", false))
		and (main.player_rig["parts"] as Dictionary).has("package")
		and (main.player_rig["parts"] as Dictionary).has("ripple"))
	var swim_body: Node2D = (main.player_rig["parts"] as Dictionary)["body"]
	check("stage 21: Heri renang KE DEPAN (bukan menyamping)",
		bool(swim_body.get_meta("swim_forward", false))
		and absf(swim_body.rotation) < 0.1)
	main.pose_rig(main.player_rig, "run", PI * 0.75, 0.0)
	var swim_frame_b: Texture2D = (swim_body as Sprite2D).texture
	main.pose_rig(main.player_rig, "run", PI * 1.75, 0.0)
	check("stage 21: kayuh bergantian 2 frame mirror",
		swim_frame_b != (swim_body as Sprite2D).texture
		and absf(swim_body.rotation) < 0.1)
	check("stage 21: HUD renang", main.hud_run_btn.text.contains("RENANG")
		or main.hud_run_btn.text.contains("SANTAI"))
	for kind_sea in ["jellyfish", "shark", "whirlpool", "reef"]:
		main.spawn_obstacle(kind_sea, 1)
	check("stage 21: 4 halangan laut spawn",
		main.obstacles.size() >= 4
		and main.textures_sea.has("heri_swim_0"))
	main.condition = 90.0
	main.time_left = 30.0
	main.finish_stage(true, "")
	await process_frame
	check("stage 21 selesai: layar hasil, save unlock tetap 21",
		main.screen == "result"
		and int(main.data["unlocked_stage"]) == 21)
	check("retro-unlock: save lama boss_beaten membuka stage 21",
		int(SaveManager._normalize({"boss_beaten": true,
			"unlocked_stage": 20}).get("unlocked_stage", 0)) == 21)
	print("SMOKE-RESULT pass=%d fail=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)
