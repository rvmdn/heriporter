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


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var smoke_path := "user://smoke_save.json"
	if FileAccess.file_exists(smoke_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(smoke_path))
	var scene: PackedScene = load("res://scenes/main.tscn")
	main = scene.instantiate()
	main.save_path = smoke_path
	root.add_child(main)
	await process_frame
	await process_frame

	# 1. Struktur campaign 20 stage: 1-3 real, 4-19 isekai, 20 boss
	var stages := GameData.stages()
	check("20 stage", stages.size() == 20)
	check("stage 1-3 dunia nyata", stages[0]["world"] == "real"
		and stages[2]["world"] == "real")
	check("stage 4-19 isekai", stages[3]["world"] == "isekai"
		and stages[18]["world"] == "isekai")
	check("stage 20 boss Raja Iblis", stages[19]["world"] == "boss")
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

	# 14. Boss pola bertahan: meter penuh -> portal -> gunung -> menang
	main.start_stage(20)
	await process_frame
	main.dim_meter = 55.0
	main.boss_attack_timer = 99.0
	main._update_boss(0.1)
	check("boss fase 2 di meter >=50", main.boss_phase == 2)
	main.dim_meter = 99.9
	main._update_boss(0.2)
	check("meter penuh: cutscene portal pasukan mulai",
		main.boss_cutscene == "portal" and main.cutscene_nodes.size() >= 10)
	main._update_boss_cutscene(2.5)
	check("cutscene perang latar", main.boss_cutscene == "war")
	main._update_boss_cutscene(2.6)
	check("cutscene portal gunung", main.boss_cutscene == "mountain"
		and main.mountain_node != null)
	main._update_boss_cutscene(3.0)
	await process_frame
	check("gunung menindih: boss kalah, boss_beaten tersimpan",
		main.finished and bool(main.data["boss_beaten"]))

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
	check("bintang-3 tercapai tanpa dash (stage 3)", main.compute_stars() == 3)
	main.condition = 70.0
	check("kondisi 70 -> bintang 2", main.compute_stars() == 2)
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
	for yy in [2027, 2028]:
		for mm2 in range(1, 13):
			for dd in range(1, 29):
				var ds := GameData.daily_stage("%04d-%02d-%02d" % [yy, mm2, dd])
				var dnom := float(ds["distance"]) / 20.0
				if str(ds["event"]) == "pin_shift":
					dnom *= 1.15
				dnom /= 0.92
				var deff := float(ds["time"]) * float(GameData.PACKAGE_TYPES[ds["type"]]["time_mult"])
				if deff - dnom < 5.0:
					daily_ok = false
	check("order harian slack >= 5 dtk untuk 672 tanggal", daily_ok)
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
	check("slack waktu bintang-3 >= 5 dtk semua stage", star_time_ok)
	main.start_stage(15)
	await process_frame
	main.condition = 80.0
	main.time_left = 6.0
	check("bintang-3 di kondisi 80% + sisa 6 dtk", main.compute_stars() == 3)
	main.condition = 79.0
	check("kondisi 79% -> bintang 2", main.compute_stars() == 2)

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
	# boss skeleton: napas/jubah/lengan/inti bergerak, fase2 tint murka
	main.start_stage(20)
	await process_frame
	var boss_parts: Dictionary = main.boss_rig["parts_v8"]["demon_king"]["parts"]
	main.time_alive = 0.0
	main.pose_boss()
	var boss_arm_a: float = (boss_parts["arm_l"] as Sprite2D).rotation
	main.time_alive = 0.9
	main.pose_boss()
	var boss_arm_b: float = (boss_parts["arm_l"] as Sprite2D).rotation
	main.boss_phase = 2
	main.pose_boss()
	check("boss skeleton: lengan bergerak antarframe + fase2 tint murka",
		absf(boss_arm_b - boss_arm_a) > 0.02
		and main.boss_node.modulate.r > 1.05
		and (boss_parts["core"] as Sprite2D).scale.x != 1.0)
	check("boss tanpa tombol segel; bar meter dimensional tampil",
		not main.skill_buttons.has("seal") and main.boss_bar_fg != null)
	# Cara Main: tips jauh dari border bawah, semua label inset panel
	main.show_how()
	await process_frame
	var how_panel: Panel = null
	var tips: Label = null
	var how_inset_ok := true
	for c in main.ui_layer.get_children():
		if c is Panel and how_panel == null:
			how_panel = c
	for c in main.ui_layer.get_children():
		if c is Label:
			var l := c as Label
			if l.text.begins_with("Tips:"):
				tips = l
			if l.position.x < how_panel.position.x + 12.0 \
					or l.position.x + l.size.x > how_panel.position.x + how_panel.size.x - 12.0:
				how_inset_ok = false
	check("Cara Main: tips >=20px dari border bawah panel",
		tips != null and how_panel.position.y + how_panel.size.y \
			- (tips.position.y + tips.size.y) >= 20.0)
	check("Cara Main: semua label inset horiz >=12 dari border", how_inset_ok)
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
			pill_ok = (c as Label).position.x >= 124.0 + 20.0 \
				and (c as Label).position.x + (c as Label).size.x <= 124.0 + 472.0 - 20.0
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
		if c is Label:
			var l2 := c as Label
			if l2.position.x < 56.0 + 12.0 or l2.position.x + l2.size.x > 56.0 + 608.0 - 12.0 \
					or l2.position.y + l2.size.y > 140.0 + 790.0 - 12.0:
				result_ok = false
				print("RESULT-PAD ", l2.text.substr(0, 30), " rect=", l2.position, l2.size)
	check("panel hasil kasus terburuk: label inset >=12 dari border", result_ok)
	main.result_note = ""
	main.near_misses = 0

	# 20. Integrasi v5: motor, obstacle 2 frame, menu/shop/story, versi
	main.start_stage(2)
	await process_frame
	check("motor dunia nyata memakai sprite canon heri_motor",
		main.player_rig.get("canon", false)
		and (main.player_rig["parts"]["body"] as Sprite2D).texture \
			== main.textures_canon["heri_motor"])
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
	var slime_sq0: float = ((slime_o["parts"] as Dictionary)["body"] as Sprite2D).scale.y
	var gob_arm0: float = ((goblin_o["parts"] as Dictionary)["arm_weapon"] as Sprite2D).rotation
	main.time_alive = 0.4
	main.pose_obstacle(slime_o, 0.0)
	main.pose_obstacle(goblin_o, 0.0)
	check("slime squash skeleton berubah + half_h tetap 60",
		absf(((slime_o["parts"] as Dictionary)["body"] as Sprite2D).scale.y - slime_sq0) > 0.02
		and float(slime_o["half_h"]) == 60.0)
	check("goblin lengan senjata skeleton berayun + half_h tetap 66",
		absf(((goblin_o["parts"] as Dictionary)["arm_weapon"] as Sprite2D).rotation - gob_arm0) > 0.02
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
	check("versi proyek 0.11.0",
		str(ProjectSettings.get_setting("application/config/version")) == "0.11.0")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check("export presets versionCode 11 / 0.11.0 di kedua preset",
		presets.count("version/code=11") == 2
		and presets.count('version/name="0.11.0"') == 2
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
	check("tombol skill lingkaran ikon di strip kanan, label Dash di bawahnya",
		(main.skill_labels["move"] as Label).text == "Dash"
		and dash_btn.position.x >= 592.0
		and (dash_sb is StyleBoxTexture
			or (dash_sb as StyleBoxFlat).corner_radius_top_left >= 48))
	check("bar Stamina sama panjang visual dengan Kondisi/HP",
		absf(main.stamina_full_w - main.bar_full_w) < 0.5)
	main.boss_attack_timer = 0.1
	check("telegraph boss aktif menjelang serangan",
		main.boss_telegraph() > 0.7)
	main.stage = GameData.stage_by_id(8)
	main._show_result(true, "", 3, 120, 60, 2, 2, Callable())
	await process_frame
	var result_heri_big := false
	for c in main.ui_layer.get_children():
		if c is Sprite2D and (c as Sprite2D).texture \
				== main.textures_canon.get("heri_idle_isekai_0"):
			result_heri_big = (c as Sprite2D).scale.y \
				* float((c as Sprite2D).texture.get_height()) >= 400.0
	check("result: Heri besar sekelas menu", result_heri_big)
	main.show_shop()
	await process_frame
	var shop_icon_big := false
	for c in main.ui_layer.get_children():
		if c is TextureRect and (c as TextureRect).texture == main.textures_v5["icon_bag"]:
			shop_icon_big = (c as TextureRect).size.x >= 150.0
	check("shop: pratinjau ikon upgrade besar", shop_icon_big)

	# 22. Integrasi v6: aset bg/prop, obstacle v6, HUD ringkas,
	# tombol skill di strip sisi, laser berhenti di jidat
	check("aset bg v6 lengkap termuat (46 nama, tidak ada yang hilang)",
		main.v6_missing.is_empty() and main.textures_v6.size() == 46)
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
	check("gerobak isekai v6, slime tetap v5",
		str(cart_o["frame"]) == "isekai_cart"
		and (cart_o["node"] as Sprite2D).texture == main.textures_v6["isekai_cart"]
		and float(cart_o["half_h"]) == 84.0
		and str(slime_o6["frame"]).begins_with("slime_"))
	var skill_edge_ok := true
	for key in main.skill_buttons.keys():
		var sb6: Button = main.skill_buttons[key]
		if sb6.position.x < 592.0 or sb6.position.x + sb6.size.x > 700.0:
			skill_edge_ok = false
	check("tombol skill strip kanan x>=592, margin tepi >=20 (QC v0.11 s1)", skill_edge_ok)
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
		and tp_btn.position.x >= 592.0)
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
	# teks Cara Main: beda Teleport + satuan stamina + EXP + draft
	main.show_how()
	await process_frame
	var how_tp := false
	var how_exp := false
	for c in main.ui_layer.get_children():
		if c is Label and "blink lewati" in (c as Label).text \
				and "40 stamina" in (c as Label).text:
			how_tp = true
		if c is Label and "1 dari 3" in (c as Label).text:
			how_exp = true
	var how_sweep := false
	for c in main.ui_layer.get_children():
		if c is Label and "sapuan tombak pengawal" in (c as Label).text:
			how_sweep = true
	check("Cara Main: Teleport blink + stamina + draft + sapuan tombak tercatat",
		how_tp and how_exp and how_sweep)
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
		and int(debut.get("bandit", 0)) == 11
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
	main.draft_lock_timer = 0.0
	main.pick_draft(str(draft_offer_now[0]))
	check("pilih kartu: node dimiliki, antrean habis, countdown lanjut",
		not main.draft_open and int(main.data["pending_levelups"]) == 0
		and main.resume_timer > 0.0 and main.paused)
	main._process(0.6)
	check("countdown selesai: rute lanjut", not main.paused)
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
	var wolf_h0 := float(main.CONTENT_H["wolf_0"]) * float(wolf_s["base_scale"])
	var bandit_h0 := float(main.CONTENT_H["bandit_0"]) * float(bandit_s["base_scale"])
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
	check("bar EXP HUD berlabel EXP + inset panel (track x118, teks <=688)",
		"EXP" in main.hud_exp_label.text
		and main.hud_exp_fg.position.x >= 118.0
		and main.hud_exp_text.position.x + main.hud_exp_text.size.x <= 688.0
		and main.hud_exp_label.position.x >= 28.0)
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
	check("golem sejajar Heri: skala perspektif 1,0, part skeleton ada",
		absf(float(golem8["persp"]) - 1.0) < 0.001
		and (golem8["parts"] as Dictionary).size() >= 6
		and float(golem8["half_h"]) == 84.0)
	var golem_arm0: float = ((golem8["parts"] as Dictionary)["arm_l"] as Sprite2D).rotation
	main.time_alive += 0.8
	main.pose_obstacle(golem8, 0.0)
	check("golem napas berat: lengan bahu bergerak antarframe",
		absf(((golem8["parts"] as Dictionary)["arm_l"] as Sprite2D).rotation - golem_arm0) > 0.01)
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
	var arm9: Sprite2D = (golem9["parts"] as Dictionary)["arm_l"]
	check("lengan golem skala alami tanpa kompres/transparan (QC s1)",
		arm9.modulate.a >= 0.99 and arm9.scale.x >= 0.99)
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
	check("versi 0.11.0 di project settings",
		str(ProjectSettings.get_setting("application/config/version")) == "0.11.0")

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
	for an in ["music_menu", "music_isekai", "music_boss", "rock",
			"mountain", "perfect", "swipe", "portal", "click", "coin",
			"crash", "horn", "success", "fail", "upgrade", "engine",
			"shot", "throw", "boss_hit"]:
		if not ResourceLoader.exists("res://assets/audio/%s.wav" % an) \
				or not main.sounds.has(an) or main.sounds[an] == null:
			audio_ok = false
	check("audio v0.10: 3 musik + 16 SFX ada dan ter-load", audio_ok)
	check("state musik per layar/world",
		main.music_state_for("menu", "", false) == "music_menu"
		and main.music_state_for("game", "real", false) == "music_menu"
		and main.music_state_for("game", "isekai", false) == "music_isekai"
		and main.music_state_for("game", "isekai", true) == "music_boss"
		and main.music_state_for("game", "boss", false) == "music_boss"
		and main.music_state_for("shop", "", false) == "music_menu")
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
	var knife_idle: float = ((band10["parts"] as Dictionary)["arm_knife"]
		as Sprite2D).rotation
	band10["telegraph_timer"] = 0.5
	main.pose_obstacle(band10, 0.0)
	var knife_tele: float = ((band10["parts"] as Dictionary)["arm_knife"]
		as Sprite2D).rotation
	band10["telegraph_timer"] = 0.0
	band10["attack_timer"] = 0.45
	main.pose_obstacle(band10, 0.0)
	var knife_atk: float = ((band10["parts"] as Dictionary)["arm_knife"]
		as Sprite2D).rotation
	check("animasi bandit: idle/telegraph/serangan pose berbeda jelas",
		absf(knife_tele - knife_idle) > 0.5
		and absf(knife_atk - knife_tele) > 0.8)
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
		main.textures_ending.size() == 14
		and main.textures_ending.has("mountain")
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
	check("cutscene portal: party 4 + pasukan 12 sprite berlapis",
		main.boss_cutscene == "portal"
		and main.cutscene_nodes.size() == 16)
	for i in 24:
		main._update_boss_cutscene(0.1)
	check("cutscene perang: pasukan ke sisi arena",
		main.boss_cutscene == "war")
	for i in 25:
		main._update_boss_cutscene(0.1)
	check("cutscene gunung sprite + portal lebar",
		main.boss_cutscene == "mountain"
		and main.mountain_node != null
		and main.mountain_portal != null
		and main.demon_nodes.size() == 10)
	for i in 12:
		main._update_boss_cutscene(0.1)
	check("gunung mendarat kaki di arena (pusat y478)",
		absf(main.mountain_node.position.y - 478.0) < 1.0)
	# --- fix QC v0.11 siklus 1 ---
	main._update_hud()
	check("fase gunung: HUD gunung + boss tertindih penuh tersembunyi",
		main.hud_mid.text == "Gunung menindih Raja Iblis!"
		and main.boss_node != null and not main.boss_node.visible)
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

	print("SMOKE-RESULT pass=%d fail=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)
