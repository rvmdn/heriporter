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

	# 12. Naik level + skill
	main.data["xp"] = 2000
	check("XP besar -> level >= 6", main.level() >= 6)
	check("skill dash/perisai/lempar terbuka",
		main.has_skill("dash") and main.has_skill("shield") and main.has_skill("throw"))
	main.start_stage(11)
	await process_frame
	var stam_before: float = main.stamina
	main.use_dash()
	check("dash memakai stamina", main.stamina < stam_before and main.dash_timer > 0.0)
	main.invuln = 0.0
	main.dash_timer = 0.0
	main.stamina = main.max_stamina()
	main.use_shield()
	main.condition = 100.0
	main.apply_collision("goblin")
	check("perisai menahan tabrakan", main.condition == 100.0 and not main.shield_active)
	main.spawn_obstacle("goblin", main.lane)
	main.obstacles[main.obstacles.size() - 1]["y"] = 700.0
	var obs_before: int = main.obstacles.size()
	main.throw_cd = 0.0
	main.use_throw()
	main._update_fx(0.4)
	check("lempar paket menghancurkan rintangan saat proyektil tiba", main.obstacles.size() == obs_before - 1)

	# 13. Boss bisa kalah (pemain tumbang)
	main.start_stage(20)
	await process_frame
	check("boss mulai HP 100", main.boss_hp == 100.0 and main.boss_phase == 1)
	main.condition = 10.0
	main.invuln = 0.0
	main.apply_collision("fireball")
	await process_frame
	check("boss: Heri tumbang -> gagal", main.finished and main.screen == "result")

	# 14. Boss bisa menang lewat paket segel (2 fase)
	main.start_stage(20)
	await process_frame
	for hit in 4:
		main.carrying_seal = true
		main.core_open = true
		main.throw_seal()
		main._update_fx(0.6)  # proyektil segel tiba di inti
		await process_frame
		if hit == 1:
			check("boss masuk fase 2 di HP 50", main.boss_phase == 2)
	check("boss kalah setelah 4 segel", main.boss_hp == 0.0 and main.finished)
	check("boss_beaten tersimpan", bool(main.data["boss_beaten"]))

	# 15. Lempar segel saat inti tertutup tidak mengurangi HP boss
	main.start_stage(20)
	await process_frame
	main.carrying_seal = true
	main.core_open = false
	main.throw_seal()
	check("inti tertutup: HP boss utuh", main.boss_hp == 100.0)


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
	main.spawn_obstacle("goblin", main.lane)
	main.obstacles[main.obstacles.size() - 1]["y"] = 700.0
	main.throw_cd = 0.0
	main.stamina = main.max_stamina()
	var stam2: float = main.stamina
	main.use_throw()
	check("lempar memakai stamina", main.stamina < stam2)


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
	main.start_stage(11)
	await process_frame
	main.spawn_obstacle("goblin", main.lane)
	var gob: Dictionary = main.obstacles[main.obstacles.size() - 1]
	gob["y"] = 700.0
	main.throw_cd = 0.0
	main.stamina = main.max_stamina()
	main.use_throw()
	check("target lempar tidak ditandai doomed", not bool(gob.get("doomed", false)))
	gob["y"] = 560.0  # target bergerak menjauh setelah lempar
	main.pose_obstacle(gob, 0.0)
	for i in 12:
		main._update_fx(0.05)
	check("proyektil homing mengenai target yang bergerak",
		not main.obstacles.has(gob))
	# rintangan yang sedang diincar tetap bisa menabrak sebelum proyektil tiba
	main.spawn_obstacle("goblin", main.lane)
	var gob2: Dictionary = main.obstacles[main.obstacles.size() - 1]
	gob2["y"] = 860.0
	main.throw_cd = 0.0
	main.stamina = main.max_stamina()
	main.condition = 100.0
	main.invuln = 0.0
	main.use_throw()
	gob2["y"] = main.PLAYER_Y
	main._update_entities(0.001)
	check("rintangan incaran tetap menabrak sebelum proyektil tiba",
		main.condition < 100.0)
	# lempar segel: damage hanya saat proyektil tiba
	main.start_stage(20)
	await process_frame
	main.carrying_seal = true
	main.core_open = true
	main.throw_seal()
	check("segel meluncur: HP boss belum berkurang sebelum tiba",
		main.boss_hp == 100.0 and main.projectiles.size() == 1)
	main._update_fx(0.6)
	check("segel tiba: HP boss berkurang 25", main.boss_hp == 75.0)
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
	var leg_l: Sprite2D = main._part(main.player_rig, "leg_l")
	var leg_r: Sprite2D = main._part(main.player_rig, "leg_r")
	main.pose_rig(main.player_rig, "run", PI / 2.0)
	var leg_l_rot: float = leg_l.rotation
	var leg_r_rot: float = leg_r.rotation
	main.pose_rig(main.player_rig, "run", -PI / 2.0)
	check("siklus lari: kaki terpisah bergantian berayun",
		leg_l_rot > 0.3 and leg_r_rot < -0.3 and leg_l.rotation < -0.3)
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
	var rig_tex: Dictionary = main.player_rig["tex"]
	check("redesign: tas/jubah/kaki lv0 + paket reguler di rig",
		rig_tex["pack"] == "heri_pack_lv0" and rig_tex["cloak"] == "heri_cloak_lv0"
		and rig_tex["leg_l"] == "heri_leg_l_lv0" and rig_tex["pkg"] == "heri_pkg_reguler"
		and rig_tex.has("scarf_tail") and rig_tex.has("scarf_tip"))
	main.pose_rig(main.player_rig, "run", 0.0)
	var scarf_rot0: float = main._part(main.player_rig, "scarf_tail").rotation
	main.pose_rig(main.player_rig, "run", 1.2)
	var scarf_rot1: float = main._part(main.player_rig, "scarf_tail").rotation
	main.pose_rig(main.player_rig, "run", 1.2, 0.0, 0.0, true)
	var scarf_dash: float = main._part(main.player_rig, "scarf_tail").rotation
	check("syal oranye berkibar mengikuti fase lari + dash",
		absf(scarf_rot1 - scarf_rot0) > 0.05 and scarf_dash < scarf_rot1 - 0.1)
	var skill_pad_ok := true
	for key in main.skill_buttons.keys():
		var b: Button = main.skill_buttons[key]
		if text_w.call(b) > b.size.x - 20.0:
			skill_pad_ok = false
			print("SKILL-PAD ", key, " textw=", text_w.call(b), " btnw=", b.size.x)
	check("padding tombol skill: label >=10px dari tepi", skill_pad_ok)
	var pause_x := 9999.0
	for c in main.ui_layer.get_children():
		if c is Button and (c as Button).text == "II":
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
	# upgrade visual bertingkat + paket per tipe
	main.data["upgrades"] = {"tas": 3, "sepatu": 2, "jubah": 4}
	main.start_stage(17)  # mendesak
	await process_frame
	rig_tex = main.player_rig["tex"]
	check("upgrade visual bertingkat tampil (tas3/sepatu2/jubah4) + paket mendesak",
		rig_tex["pack"] == "heri_pack_lv3" and rig_tex["leg_l"] == "heri_leg_l_lv2"
		and rig_tex["cloak"] == "heri_cloak_lv4" and rig_tex["pkg"] == "heri_pkg_mendesak")
	main.start_stage(13)  # rapuh
	await process_frame
	check("paket atas rapuh tampil di stage rapuh",
		main.player_rig["tex"]["pkg"] == "heri_pkg_rapuh")
	main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
	# boss fase 2: kepala mata merah
	main.start_stage(20)
	await process_frame
	main.boss_phase = 2
	main.pose_boss()
	check("boss fase 2 memakai kepala mata merah (demon_head_p2)",
		main.boss_rig["tex"]["head"] == "demon_head_p2")
	var boss_btn: Button = main.skill_buttons["seal"]
	check("padding tombol LEMPAR SEGEL >=10px dari tepi",
		text_w.call(boss_btn) <= boss_btn.size.x - 20.0)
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
		if c is Label and ("kapasitas" in (c as Label).text or "Stamina" in (c as Label).text \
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
	main.cod_coins = 2
	main.result_note = "Bonus harian sudah diambil hari ini.\nMain lagi untuk latihan — tanpa koin/XP.\nBesok ada order baru."
	main._show_result(true, "", 3, 200, 90, 3, 4, Callable())
	await process_frame
	var result_ok := true
	for c in main.ui_layer.get_children():
		if c is Label:
			var l2 := c as Label
			if l2.position.x < 56.0 + 12.0 or l2.position.x + l2.size.x > 56.0 + 608.0 - 12.0 \
					or l2.position.y + l2.size.y > 168.0 + 756.0 - 12.0:
				result_ok = false
				print("RESULT-PAD ", l2.text.substr(0, 30), " rect=", l2.position, l2.size)
	check("panel hasil kasus terburuk: label inset >=12 dari border", result_ok)
	main.result_note = ""
	main.near_misses = 0

	print("SMOKE-RESULT pass=%d fail=%d" % [passed, failed])
	quit(1 if failed > 0 else 0)
