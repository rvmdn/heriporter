extends Control

## Heri Porter: Antar Paket! — MVP Play Store.
## Arc: tutorial dunia nyata (1-3) -> tertembak (non-grafis) -> isekai Lv.0
## (4-19) -> boss Raja Iblis (20). Semua UI dibangun dari kode agar satu
## scene cukup dan mudah diuji otomatis.

const W := 720.0
const H := 1280.0
const LANES := [180.0, 360.0, 540.0]
const PLAYER_Y := 952.0
const ROAD_L := 84.0
const ROAD_R := 636.0

const C_INK := Color(0.13, 0.11, 0.11)
const C_RED := Color(0.77, 0.19, 0.16)
const C_RED_D := Color(0.55, 0.12, 0.12)
const C_CREAM := Color(0.97, 0.93, 0.85)
const C_PAPER := Color(0.99, 0.97, 0.92)
const C_BROWN := Color(0.43, 0.28, 0.17)
const C_GOLD := Color(0.83, 0.63, 0.25)
const C_GREEN := Color(0.20, 0.55, 0.32)
const C_BLUE := Color(0.16, 0.36, 0.62)
const C_PURPLE := Color(0.34, 0.18, 0.46)

var save_path := SaveManager.DEFAULT_PATH
var data: Dictionary = {}
var rng := RandomNumberGenerator.new()

var sprite_layer: Node2D
var fx_layer: Node2D
var ui_layer: Control
var laser_node: Sprite2D
var core_ring: Sprite2D
var bird_nodes: Array = []
var fade_rect: ColorRect
var story_timer := 0.0
var player_node: Node2D
var boss_node: Node2D
var player_rig: Dictionary = {}
var boss_rig: Dictionary = {}
var idle_rigs: Array = []
# animasi prosedural (transformasi bagian sprite, ringan untuk HP kelas bawah)
var anim_phase := 0.0
var lean := 0.0
var hit_react := 0.0
var boss_hit_react := 0.0
var boss_base_y := 468.0
var result_note := ""
# safe-area (notch/gesture): margin dalam koordinat viewport 720x1280
var safe_l := 0.0
var safe_t := 0.0
var safe_r := 0.0
var safe_b := 0.0
var audio_players: Array[AudioStreamPlayer] = []
var engine_player: AudioStreamPlayer
var textures := {}
var sounds := {}

var screen := "menu"  # menu/map/how/shop/game/story/result
var paused := false
var freeze := false  # untuk screenshot QC
var scroll_offset := 0.0
var time_alive := 0.0

# --- state permainan ---
var stage: Dictionary = {}
var is_daily := false
var lane := 1
var player_x := 360.0
var distance_done := 0.0
var time_left := 0.0
var condition := 100.0
var obstacles: Array = []
var pickups: Array = []
var spawn_timer := 0.0
var pickup_timer := 0.0
var invuln := 0.0
var shake := 0.0
var stamina := 100.0
var dash_timer := 0.0
var slow_timer := 0.0
var trail_timer := 0.0
var floaters: Array = []
var ghosts: Array = []
var projectiles: Array = []
var story_button: Button
var prompt_timer := 0.0
var hud_toast_bg: Panel
var last_lane_change := -10.0
var swipe_moved := false
var shield_active := false
var shield_cd := 0.0
var throw_cd := 0.0
var cod_coins := 0
var coins_collected := 0
var near_misses := 0
var event_fired := false
var gate_lane := 1
var finished := false
var toast_text := ""
var toast_timer := 0.0
var prompt_text := ""

# --- boss ---
var boss_hp := 100.0
var boss_phase := 1
var boss_cycle := 0.0
var core_open := false
var carrying_seal := false
var seal_timer := 0.0
var boss_flash := 0.0
var elapsed := 0.0

# --- story ---
var story_id := ""
var story_step := 0

# HUD refs
var hud_top: Label
var hud_mid: Label
var hud_toast: Label
var hud_prompt: Label
var hud_bar_bg: ColorRect
var hud_bar_fg: ColorRect
var boss_bar_fg: ColorRect
var hud_stamina_fg: ColorRect
var skill_buttons := {}
var bar_full_w := 356.0
var boss_bar_full_w := 446.0
var boss_bar_label: Label

var pause_child_start := -1
var swipe_start := Vector2.ZERO
var swipe_active := false


func _ready() -> void:
	rng.randomize()
	_refresh_safe_area()
	_load_assets()
	sprite_layer = Node2D.new()
	add_child(sprite_layer)
	fx_layer = Node2D.new()
	add_child(fx_layer)
	ui_layer = Control.new()
	ui_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_layer)
	var args := OS.get_cmdline_user_args()
	var shot := ""
	var out := ""
	for a in args:
		if a.begins_with("--shot="):
			shot = a.trim_prefix("--shot=")
		elif a.begins_with("--out="):
			out = a.trim_prefix("--out=")
	if shot != "":
		save_path = "user://screenshot_save.json"
		data = SaveManager.default_data()
		data["coins"] = 145
		data["xp"] = 210
		data["unlocked_stage"] = 7
		data["stars"] = {"1": 3, "2": 2, "3": 2, "4": 3, "5": 2, "6": 1}
		data["isekai_started"] = true
		_setup_screenshot(shot, out)
	else:
		data = SaveManager.load_data(save_path)
		show_menu()


func _load_assets() -> void:
	var names := ["heri_motor", "heri_porter", "car_blue", "car_yellow", "car_white",
		"truck", "cone", "hole", "slime", "goblin", "magic_trap", "cart",
		"demon_king", "fireball", "seal_package", "flag", "tree", "coin", "star",
		"package_reguler", "package_mendesak", "package_rapuh",
		"pigeon", "pigeon_fly", "laser_dot", "boot", "cloak", "core_ring",
		# redesign v0.4.0: bagian rig Heri (syal oranye signature)
		"heri_head_front", "heri_head_back", "heri_scarf_wrap",
		"heri_scarf_tail", "heri_scarf_tip", "heri_torso",
		"heri_arm_upper_l", "heri_arm_upper_r",
		"heri_arm_fore_l", "heri_arm_fore_r",
		"heri_motor_base", "heri_motor_torso", "heri_motor_box",
		"heri_pkg_reguler", "heri_pkg_mendesak", "heri_pkg_rapuh",
		"demon_body", "demon_arm_l", "demon_arm_r",
		"demon_head_p1", "demon_head_p2"]
	for lv in 5:  # varian visual upgrade tas/sepatu/jubah bertingkat
		names.append("heri_pack_lv%d" % lv)
		names.append("heri_cloak_lv%d" % lv)
		names.append("heri_leg_l_lv%d" % lv)
		names.append("heri_leg_r_lv%d" % lv)
	for n in names:
		textures[n] = load("res://assets/sprites/%s.png" % n)
	for n in ["click", "coin", "crash", "horn", "success", "fail", "upgrade",
			"swipe", "engine", "shot", "portal", "throw", "boss_hit"]:
		sounds[n] = load("res://assets/audio/%s.wav" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio_players.append(p)
	engine_player = AudioStreamPlayer.new()
	var eng: AudioStreamWAV = sounds["engine"].duplicate()
	eng.loop_mode = AudioStreamWAV.LOOP_FORWARD
	eng.loop_begin = 0
	eng.loop_end = 22050
	engine_player.stream = eng
	engine_player.volume_db = -14.0
	add_child(engine_player)


func play_sound(name: String, vol_db: float = 0.0) -> void:
	if bool(data.get("muted", false)):
		return
	for p in audio_players:
		if not p.playing:
			p.stream = sounds[name]
			p.volume_db = vol_db
			p.play()
			return


func save_game() -> void:
	SaveManager.store_data(data, save_path)


func level() -> int:
	return GameData.level_from_xp(int(data.get("xp", 0)))


func upgrade_level(key: String) -> int:
	return int((data.get("upgrades", {}) as Dictionary).get(key, 0))


func capacity() -> int:
	return 10 + upgrade_level("tas") * 5


func max_stamina() -> float:
	return 100.0 + upgrade_level("sepatu") * 15.0


func has_skill(key: String) -> bool:
	return level() >= int(GameData.SKILLS[key]["level"])


# ---------------------------------------------------------------- safe-area

func safe_margins() -> Vector4:
	# Margin aman dalam piksel viewport. Desktop/headless: rect penuh -> 0.
	var safe := DisplayServer.get_display_safe_area()
	var win := DisplayServer.window_get_size()
	var win_pos := DisplayServer.window_get_position()
	if safe.size.x <= 0 or safe.size.y <= 0 or win.x <= 0 or win.y <= 0:
		return Vector4.ZERO
	var screen := DisplayServer.screen_get_size()
	if absi(win.x - screen.x) > 2 or absi(win.y - screen.y) > 2:
		# Jendela tidak fullscreen (desktop/Xvfb): safe area layar bukan
		# notch untuk jendela ini -> fallback margin 0.
		return Vector4.ZERO
	# Safe area dalam koordinat layar; margin = selisih terhadap jendela.
	# Desktop/Xvfb: safe area >= jendela -> semua margin 0 (fallback aman).
	# Android fullscreen: posisi jendela (0,0), margin notch/gesture nyata.
	var sx := W / float(win.x)
	var sy := H / float(win.y)
	var m := Vector4(
		clampf(float(safe.position.x - win_pos.x) * sx, 0.0, 64.0),
		clampf(float(safe.position.y - win_pos.y) * sy, 0.0, 96.0),
		clampf(float(win_pos.x + win.x - safe.position.x - safe.size.x) * sx, 0.0, 64.0),
		clampf(float(win_pos.y + win.y - safe.position.y - safe.size.y) * sy, 0.0, 96.0))
	return m


func _refresh_safe_area() -> void:
	var m := safe_margins()
	safe_l = m.x
	safe_t = m.y
	safe_r = m.z
	safe_b = m.w


func _safe_map_rect(rect: Rect2) -> Rect2:
	# Petakan rect desain 720x1280 ke dalam area aman (kompresi proporsional).
	# Margin 0 (desktop/Xvfb) -> rect tidak berubah.
	if safe_l + safe_r <= 0.0 and safe_t + safe_b <= 0.0:
		return rect
	var kx := (W - safe_l - safe_r) / W
	var ky := (H - safe_t - safe_b) / H
	return Rect2(safe_l + rect.position.x * kx, safe_t + rect.position.y * ky,
		rect.size.x * kx, rect.size.y * ky)


func _place(ctrl: Control, rect: Rect2) -> void:
	var r := _safe_map_rect(rect)
	ctrl.position = r.position
	ctrl.size = r.size


# ------------------------------------------------------- rig animasi karakter
# Redesign v0.4.0: sprite BAGIAN terpisah (canvas penuh per bagian, pivot
# sendi) dari tools/make_assets_redesign.py. Kepala, syal oranye 2 segmen
# (signature Heri, berkibar mengikuti kecepatan/lean/dash), lengan
# atas/bawah, kaki terpisah, jubah asimetris, tas rangka kayu. Varian
# visual upgrade tas/sepatu/jubah + paket atas per tipe dipilih saat rig
# dibuat. Transformasi sprite ringan, tanpa partikel baru.

# [nama bagian, tekstur, pivot dalam koordinat desain]
func _rig_specs(kind: String, face_front: bool) -> Array:
	var tas_lv := clampi(upgrade_level("tas"), 0, 4)
	var sepatu_lv := clampi(upgrade_level("sepatu"), 0, 4)
	var jubah_lv := clampi(upgrade_level("jubah"), 0, 4)
	var pkg_type := str(stage.get("type", "reguler")) if screen in ["game", "result"] else "reguler"
	if kind == "heri_porter":
		return [
			["leg_l", "heri_leg_l_lv%d" % sepatu_lv, Vector2(98, 238)],
			["leg_r", "heri_leg_r_lv%d" % sepatu_lv, Vector2(142, 238)],
			["torso", "heri_torso", Vector2(120, 175)],
			["arm_upper_l", "heri_arm_upper_l", Vector2(58, 132)],
			["arm_upper_r", "heri_arm_upper_r", Vector2(182, 132)],
			["arm_fore_l", "heri_arm_fore_l", Vector2(42, 186)],
			["arm_fore_r", "heri_arm_fore_r", Vector2(198, 186)],
			["pack", "heri_pack_lv%d" % tas_lv, Vector2(120, 160)],
			["cloak", "heri_cloak_lv%d" % jubah_lv, Vector2(82, 120)],
			["pkg", "heri_pkg_%s" % pkg_type, Vector2(68, 70)],
			["scarf_tail", "heri_scarf_tail", Vector2(150, 122)],
			["scarf_tip", "heri_scarf_tip", Vector2(204, 150)],
			["head", "heri_head_front" if face_front else "heri_head_back",
				Vector2(120, 96)],
			["scarf_wrap", "heri_scarf_wrap", Vector2(120, 122)],
		]
	if kind == "heri_motor":
		return [
			["base", "heri_motor_base", Vector2(120, 180)],
			["torso", "heri_motor_torso", Vector2(120, 175)],
			["scarf_tail", "heri_scarf_tail", Vector2(150, 122)],
			["scarf_tip", "heri_scarf_tip", Vector2(204, 150)],
			["head", "heri_head_front" if face_front else "heri_head_back",
				Vector2(120, 96)],
			["scarf_wrap", "heri_scarf_wrap", Vector2(120, 122)],
			["box", "heri_motor_box", Vector2(120, 240)],
		]
	return [  # demon_king
		["body", "demon_body", Vector2(210, 300)],
		["arm_l", "demon_arm_l", Vector2(92, 190)],
		["arm_r", "demon_arm_r", Vector2(328, 190)],
		["head", "demon_head_p1", Vector2(210, 150)],
	]


func make_rig(kind: String, pos: Vector2, scale_v: float,
		face_front: bool = false) -> Dictionary:
	var root := Node2D.new()
	root.position = pos
	root.scale = Vector2.ONE * scale_v
	sprite_layer.add_child(root)
	var center := Vector2(210, 260) if kind == "demon_king" else Vector2(120, 160)
	var parts := {}
	var tex_names := {}
	for spec in _rig_specs(kind, face_front):
		var pivot: Vector2 = spec[2]
		var spr := Sprite2D.new()
		spr.texture = textures[spec[1]]
		spr.position = pivot - center
		spr.offset = center - pivot
		spr.set_meta("base_pos", spr.position)
		root.add_child(spr)
		parts[spec[0]] = spr
		tex_names[spec[0]] = spec[1]
	var rig := {"root": root, "parts": parts, "kind": kind, "tex": tex_names,
		"base_scale": scale_v, "base_pos": pos, "phase_off": randf() * TAU}
	if kind == "heri_motor":
		# tanda tapak roda depan: strip terang bergeser di dalam roda
		var treads: Array = []
		for i in 3:
			var t := Polygon2D.new()
			t.polygon = PackedVector2Array([Vector2(-8, -3), Vector2(8, -3),
				Vector2(8, 3), Vector2(-8, 3)])
			t.color = Color(0.60, 0.64, 0.70, 0.75)
			t.position = Vector2(0, -140 + i * 16)
			root.add_child(t)
			treads.append(t)
		rig["treads"] = treads
	return rig


func _part(rig: Dictionary, part_name: String) -> Sprite2D:
	return (rig["parts"] as Dictionary).get(part_name, null)


func _reset_part(spr: Sprite2D) -> void:
	if spr:
		spr.position = spr.get_meta("base_pos")
		spr.rotation = 0.0
		spr.scale = Vector2.ONE


func _pose_scarf(rig: Dictionary, phase: float, lean_v: float,
		dash: bool, speed_norm: float) -> void:
	# Syal oranye berkibar: amplitudo & rentang mengikuti kecepatan/dash,
	# arah melawan lean; segmen ujung tertinggal fase (gelombang).
	var tail := _part(rig, "scarf_tail")
	var tip := _part(rig, "scarf_tip")
	if tail == null:
		return
	var amp := 0.10 + 0.14 * speed_norm + (0.16 if dash else 0.0)
	tail.rotation = -0.08 - 0.30 * speed_norm - (0.34 if dash else 0.0) \
		+ sin(phase * 1.7) * amp - lean_v * 0.9
	tail.scale.x = 1.0 + 0.16 * speed_norm + (0.20 if dash else 0.0) \
		+ 0.05 * sin(phase * 1.7 - 0.5)
	if tip:
		tip.rotation = -0.16 * speed_norm - (0.28 if dash else 0.0) \
			+ sin(phase * 1.7 - 1.0) * amp * 1.7 - lean_v * 0.7
		tip.scale.x = 1.0 + 0.10 * speed_norm + (0.14 if dash else 0.0)


func pose_rig(rig: Dictionary, mode: String, phase: float,
		lean_v: float = 0.0, hit: float = 0.0, dash: bool = false) -> void:
	if rig.is_empty():
		return
	var root := rig["root"] as Node2D
	var base_pos: Vector2 = rig["base_pos"]
	var base_scale: float = rig["base_scale"]
	for key in (rig["parts"] as Dictionary).keys():
		_reset_part(_part(rig, key))
	var t := time_alive + float(rig.get("phase_off", 0.0))
	if rig["kind"] == "heri_porter":
		var swing := sin(phase)
		if mode == "run":
			var bob := -absf(cos(phase)) * 7.0
			root.position = base_pos + Vector2(sin(hit * 34.0) * 9.0 * hit, bob)
			root.rotation = lean_v
			root.scale = Vector2(base_scale * (1.0 - 0.02 * sin(phase * 2.0)),
				base_scale * (1.0 + 0.025 * sin(phase * 2.0) + (0.05 if dash else 0.0)))
			# kaki terpisah berayun dari pinggul
			var ll := _part(rig, "leg_l")
			var lr := _part(rig, "leg_r")
			ll.rotation = swing * 0.40
			lr.rotation = -swing * 0.40
			ll.position.y -= maxf(swing, 0.0) * 5.0
			lr.position.y -= maxf(-swing, 0.0) * 5.0
			# lengan atas berlawanan kaki, lengan bawah tertinggal + menekuk
			_part(rig, "arm_upper_l").rotation = -swing * 0.45
			_part(rig, "arm_upper_r").rotation = swing * 0.45
			_part(rig, "arm_fore_l").rotation = -sin(phase - 0.5) * 0.32 - 0.14
			_part(rig, "arm_fore_r").rotation = sin(phase - 0.5) * 0.32 - 0.14
			if dash:
				_part(rig, "arm_upper_l").rotation = -0.55
				_part(rig, "arm_upper_r").rotation = 0.55
			var torso := _part(rig, "torso")
			torso.position.y += bob * 0.35
			torso.rotation = lean_v * 0.5 + swing * 0.03
			var pack := _part(rig, "pack")
			pack.position.y += bob * 0.55 + sin(phase - 0.6) * 2.0
			pack.rotation = lean_v * 0.35 - swing * 0.02
			var cloak := _part(rig, "cloak")
			cloak.rotation = sin(phase - 0.8) * 0.10 - lean_v * 0.6
			cloak.scale.x = 1.0 + 0.06 * sin(phase * 2.0 - 0.8) + (0.12 if dash else 0.0)
			var pkg := _part(rig, "pkg")
			pkg.position.y += sin(phase - 1.0) * 3.5
			pkg.rotation = sin(phase - 1.0) * 0.06 - lean_v * 0.4
			var head := _part(rig, "head")
			head.position.y += bob * 0.5 + sin(phase - 0.85) * 2.0
			head.rotation = -lean_v * 0.35 + sin(phase - 0.85) * 0.03
			var wrap := _part(rig, "scarf_wrap")
			wrap.position.y += bob * 0.5
			wrap.rotation = head.rotation * 0.7
			_pose_scarf(rig, phase, lean_v, dash, 1.0 if dash else 0.55)
		else:  # idle bernapas, syal bergoyang pelan
			var br := sin(t * 2.1)
			root.position = base_pos + Vector2(0, br * 2.0)
			root.rotation = sin(t * 1.05) * 0.012
			root.scale = Vector2.ONE * base_scale
			_part(rig, "torso").position.y += br * 2.0
			_part(rig, "pack").position.y += br * 2.4
			_part(rig, "head").position.y += sin(t * 2.1 - 0.6) * 2.5
			_part(rig, "scarf_wrap").position.y += sin(t * 2.1 - 0.6) * 2.0
			_part(rig, "arm_upper_l").rotation = 0.05 * sin(t * 2.1 - 0.4)
			_part(rig, "arm_upper_r").rotation = -0.05 * sin(t * 2.1 - 0.4)
			_part(rig, "arm_fore_l").rotation = -0.10 + 0.04 * sin(t * 2.1 - 0.9)
			_part(rig, "arm_fore_r").rotation = -0.10 - 0.04 * sin(t * 2.1 - 0.9)
			_part(rig, "cloak").rotation = 0.035 * sin(t * 1.6 - 0.8)
			_pose_scarf(rig, t * 1.4, 0.0, false, 0.12)
	elif rig["kind"] == "heri_motor":
		var vib := sin(t * 38.0) * (1.3 if mode == "run" else 0.7)
		var bob2 := sin(phase * 2.0) * 2.2 if mode == "run" else sin(t * 2.0) * 1.5
		root.position = base_pos + Vector2(sin(hit * 34.0) * 9.0 * hit, vib + bob2)
		root.rotation = lean_v
		root.scale = Vector2.ONE * base_scale
		var box := _part(rig, "box")
		box.rotation = sin(phase - 0.6) * 0.065 - lean_v * 0.55
		box.position.y += sin(phase - 0.9) * 3.0
		_part(rig, "torso").rotation = lean_v * 0.4
		_part(rig, "torso").position.y += vib * 0.6
		var head2 := _part(rig, "head")
		head2.rotation = -lean_v * 0.3 + sin(phase - 0.7) * 0.02
		head2.position.y += vib * 0.8
		_part(rig, "scarf_wrap").position.y += vib * 0.8
		_pose_scarf(rig, phase if mode == "run" else t * 1.6, lean_v, false,
			0.85 if mode == "run" else 0.15)
		if rig.has("treads"):
			var treads: Array = rig["treads"]
			for i in treads.size():
				var tread := treads[i] as Polygon2D
				var cyc := fmod(phase * 9.0 + float(i) * 16.0, 48.0)
				tread.position = Vector2(0, -154.0 + cyc * 0.55)
				tread.modulate.a = 0.9 if mode == "run" else 0.35
	if hit > 0.0:
		root.modulate = Color(1.0 + hit * 1.4, 1.0 - hit * 0.35, 1.0 - hit * 0.35,
			root.modulate.a)


func update_lean(delta: float) -> float:
	var target := clampf((LANES[lane] - player_x) / 180.0, -1.0, 1.0) * 0.22
	lean = lerpf(lean, target, clampf(delta * 10.0, 0.0, 1.0))
	if absf(lean) < 0.001 and target == 0.0:
		lean = 0.0
	return lean


func boss_telegraph() -> float:
	if screen != "game" or finished or str(stage.get("world", "")) != "boss":
		return 0.0
	if spawn_timer > 0.5 or spawn_timer <= 0.0:
		return 0.0
	return 1.0 - spawn_timer / 0.5


func pose_boss() -> void:
	if boss_rig.is_empty() or boss_node == null:
		return
	var root := boss_node
	var tele := boss_telegraph()
	var hit := boss_hit_react
	var breath := sin(time_alive * 1.9)
	root.position = Vector2(360.0 + sin(time_alive * 0.9) * 46.0,
		boss_base_y + sin(time_alive * 1.7) * 11.0 - hit * 26.0)
	var bs: float = boss_rig["base_scale"]
	root.scale = Vector2(bs * (1.0 + breath * 0.018 + hit * 0.10),
		bs * (1.0 + breath * 0.028 - hit * 0.12))
	root.rotation = sin(time_alive * 0.9) * 0.02 + sin(hit * 30.0) * 0.05 * hit
	for key in (boss_rig["parts"] as Dictionary).keys():
		_reset_part(_part(boss_rig, key))
	var arm_swing := sin(time_alive * 1.7) * 0.06
	_part(boss_rig, "arm_l").rotation = lerpf(arm_swing, -0.52, tele)
	_part(boss_rig, "arm_r").rotation = lerpf(-arm_swing, 0.52, tele)
	_part(boss_rig, "body").position.y += breath * 3.0
	# kepala: napas + miring telegraph; fase 2 mata merah membara (tekstur p2)
	var head := _part(boss_rig, "head")
	var want_head := "demon_head_p2" if boss_phase >= 2 else "demon_head_p1"
	if str((boss_rig["tex"] as Dictionary).get("head", "")) != want_head:
		head.texture = textures[want_head]
		(boss_rig["tex"] as Dictionary)["head"] = want_head
	head.position.y += breath * 4.0 - tele * 10.0
	head.rotation = sin(time_alive * 0.9) * 0.025 + tele * 0.06
	head.scale = Vector2.ONE * 1.10
	if boss_flash > 0.0 or hit > 0.0:
		root.modulate = Color(2.2, 1.35, 1.35)
	else:
		root.modulate = Color.WHITE


# ---------------------------------------------------------------- UI helpers

func clear_screen() -> void:
	_refresh_safe_area()
	for c in ui_layer.get_children():
		c.queue_free()
	for c in sprite_layer.get_children():
		c.queue_free()
	for c in fx_layer.get_children():
		c.queue_free()
	laser_node = null
	core_ring = null
	bird_nodes.clear()
	fade_rect = null
	player_node = null
	boss_node = null
	player_rig = {}
	boss_rig = {}
	idle_rigs.clear()
	obstacles.clear()
	pickups.clear()
	skill_buttons.clear()
	toast_queue.clear()
	floaters.clear()
	ghosts.clear()
	projectiles.clear()
	story_button = null
	hud_toast_bg = null
	prompt_timer = 0.0
	toast_timer = 0.0
	hud_top = null
	hud_mid = null
	hud_toast = null
	hud_prompt = null
	hud_bar_fg = null
	boss_bar_fg = null
	hud_stamina_fg = null
	paused = false
	if engine_player and engine_player.playing:
		engine_player.stop()


func label(text: String, pos: Vector2, size: Vector2, font_size: int,
		color: Color = C_INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER,
		valign: VerticalAlignment = VERTICAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = false
	l.text = text
	_place(l, Rect2(pos, size))
	l.horizontal_alignment = align
	l.vertical_alignment = valign
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(l)
	return l


func panel(rect: Rect2, color: Color, radius: int = 24) -> Panel:
	var p := Panel.new()
	_place(p, rect)
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_color = C_INK
	sb.set_border_width_all(3)
	sb.shadow_color = Color(0, 0, 0, 0.25)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(p)
	return p


func button(text: String, rect: Rect2, cb: Callable, color: Color = C_RED,
		font_size: int = 34, disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	_place(b, rect)
	b.disabled = disabled
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(0.85, 0.85, 0.85))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		var c := color
		if state == "hover":
			c = color.lightened(0.12)
		elif state == "pressed":
			c = color.darkened(0.15)
		elif state == "disabled":
			c = Color(0.55, 0.53, 0.50)
		sb.bg_color = c
		sb.corner_radius_top_left = 20
		sb.corner_radius_top_right = 20
		sb.corner_radius_bottom_left = 20
		sb.corner_radius_bottom_right = 20
		sb.border_color = C_INK
		sb.set_border_width_all(3)
		# Standar padding siklus 2: label tombol >=10px dari tepi tombol
		# (margin konten 14/10; ukuran tombol & font diaudit terpisah).
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 10
		sb.content_margin_bottom = 10
		b.add_theme_stylebox_override(state, sb)
	b.pressed.connect(func() -> void:
		play_sound("click")
		cb.call())
	ui_layer.add_child(b)
	return b


func sprite(tex_name: String, pos: Vector2, scale_v: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = textures[tex_name]
	s.position = pos
	s.scale = Vector2.ONE * scale_v
	sprite_layer.add_child(s)
	return s


func ui_sprite(tex_name: String, center: Vector2, size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = textures[tex_name]
	_place(t, Rect2(center - size / 2.0, size))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(t)
	return t


var toast_queue: Array = []


func toast(text: String, dur: float = 2.6, priority: bool = false) -> void:
	if priority:
		toast_queue.clear()
		toast_timer = 0.0
	elif toast_timer > 0.4 and hud_toast and hud_toast.visible:
		toast_queue.append([text, dur])
		return
	toast_text = text
	toast_timer = dur
	if hud_toast:
		hud_toast.text = text
		hud_toast.visible = true
		if hud_toast_bg:
			hud_toast_bg.visible = true


func floater(text: String, pos: Vector2, color: Color = Color(1, 0.9, 0.45)) -> void:
	var l := label(text, pos - Vector2(150, 26), Vector2(300, 52), 30, color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	floaters.append({"node": l, "t": 0.0})


# ------------------------------------------------------------------- screens

func show_menu() -> void:
	screen = "menu"
	clear_screen()
	queue_redraw()
	var unlocked := int(data.get("unlocked_stage", 1))
	var isekai := bool(data.get("isekai_started", false))
	label("HERI PORTER", Vector2(20, 54), Vector2(680, 84), 54, C_CREAM)
	label("ANTAR PAKET!", Vector2(40, 136), Vector2(640, 64), 52, Color(1, 0.85, 0.45))
	var sub := "Kurir dunia nyata → porter isekai Lv.0 → Raja Iblis" if isekai \
		else "Antar paket, jaga kondisi, kejar waktu!"
	label(sub, Vector2(36, 202), Vector2(648, 40), 23, C_CREAM)
	idle_rigs.append(make_rig("heri_porter" if isekai else "heri_motor",
		Vector2(360, 428), 1.02, true))
	panel(Rect2(124, 606, 472, 70), C_PAPER, 32)
	var lv_text := "Lv.%d" % level() if isekai else "Kurir"
	# label inset 24px dari tepi pill (sebelumnya teks ~12px dari border)
	label("Koin %d    %s    Stage %d/20" % [int(data.get("coins", 0)), lv_text, unlocked],
		Vector2(148, 606), Vector2(424, 70), 29)
	var next_id := mini(unlocked, 20)
	var next_stage := GameData.stage_by_id(next_id)
	var play_text := "▶  MAIN — Stage %d" % next_id
	if bool(data.get("boss_beaten", false)):
		play_text = "▶  MAIN LAGI — Stage 20"
	button(play_text, Rect2(110, 706, 500, 92), func() -> void: start_stage(next_id), C_RED, 38)
	label(next_stage["title"], Vector2(60, 800), Vector2(600, 36), 26, C_CREAM)
	button("Peta Stage", Rect2(110, 852, 240, 76), show_map, C_BLUE, 30)
	button("Cara Main", Rect2(370, 852, 240, 76), show_how, C_BROWN, 30)
	var y := 948.0
	if isekai:
		button("Upgrade Porter", Rect2(110, y, 240, 76), show_shop, C_GREEN, 27)
		if bool(data.get("boss_beaten", false)):
			button("Order Harian", Rect2(370, y, 240, 76), start_daily, C_PURPLE, 27)
		else:
			label("Order harian:\nkalahkan Raja Iblis", Vector2(382, y), Vector2(220, 76), 23, C_CREAM)
		y += 96
	var mute_text := "Suara: Mati" if bool(data.get("muted", false)) else "Suara: Nyala"
	button(mute_text, Rect2(210, y, 300, 64), func() -> void:
		data["muted"] = not bool(data.get("muted", false))
		save_game()
		show_menu(), Color(0.35, 0.33, 0.32), 28)
	label("v0.4.0 • MVP closed-test • offline • tanpa iklan & IAP",
		Vector2(48, 1208), Vector2(624, 40), 21, Color(1, 1, 1, 0.75))


func show_map() -> void:
	screen = "map"
	clear_screen()
	queue_redraw()
	label("PETA PERJALANAN HERI", Vector2(20, 36), Vector2(680, 56), 38, C_CREAM)
	var unlocked := int(data.get("unlocked_stage", 1))
	var stars: Dictionary = data.get("stars", {})
	var sections := [
		["DUNIA NYATA — Tutorial", 1, 3, C_BLUE],
		["ISEKAI — Mulai dari Lv.0", 4, 19, C_GREEN],
		["ISTANA RAJA IBLIS", 20, 20, C_PURPLE],
	]
	var y := 112.0
	for sec in sections:
		label(sec[0], Vector2(48, y), Vector2(624, 40), 28, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
		y += 46
		var x := 48.0
		for id in range(int(sec[1]), int(sec[2]) + 1):
			if x > 600:
				x = 48.0
				y += 104
			var st := int(stars.get(str(id), 0))
			var star_text := "★".repeat(st) + "☆".repeat(3 - st) if st > 0 else ""
			var txt := "%d\n%s" % [id, star_text] if id <= unlocked else "Kunci\n%d" % id
			var sid := id
			# font 27: "Kunci"/★★★ ~73px di tombol 104 -> pad >=15px
			button(txt, Rect2(x, y, 104, 94), func() -> void: start_stage(sid),
				sec[3], 27, id > unlocked)
			x += 118
		y += 116
	label("Bintang Raja Iblis dari sisa HP Heri.",
		Vector2(64, 898), Vector2(592, 40), 24, Color(1, 0.88, 0.55))
	var next_stage := GameData.stage_by_id(mini(unlocked, 20))
	# panel Berikutnya: label inset 28 horiz, detail 3 baris muat dgn pad >=12
	panel(Rect2(52, 944, 616, 204), Color(0.08, 0.07, 0.1, 0.85))
	label("Berikutnya: Stage %d" % mini(unlocked, 20),
		Vector2(80, 958), Vector2(560, 38), 27, C_CREAM)
	label(str(next_stage["title"]),
		Vector2(80, 998), Vector2(560, 38), 27, Color(1, 0.88, 0.55))
	var detail := star_requirement_text(next_stage)
	var detail_color := Color(1, 1, 1, 0.88)
	if int(next_stage["weight"]) > capacity() and str(next_stage["world"]) == "isekai":
		detail = "Paket %d kg > kapasitas %d kg — upgrade Tas Porter!\n%s" % [
			int(next_stage["weight"]), capacity(), detail]
		detail_color = Color(1, 0.75, 0.4)
	label(detail, Vector2(80, 1042), Vector2(560, 94), 21, detail_color)
	button("← Kembali", Rect2(210, 1160, 300, 72), show_menu, C_RED, 32)


func star_requirement_text(st: Dictionary) -> String:
	if str(st.get("world", "")) == "boss":
		return "Bintang-3: sisa HP Heri ≥70%. Bintang-2: sisa HP ≥40%."
	return "Bintang-3: kondisi ≥80% dan sisa waktu ≥5 detik."


func show_how() -> void:
	screen = "how"
	clear_screen()
	queue_redraw()
	panel(Rect2(44, 30, 632, 1108), C_PAPER)
	label("CARA MAIN", Vector2(80, 44), Vector2(560, 54), 44, C_RED_D)
	# Blok teks dengan margin seragam 76..644 dan pemenggalan manual agar
	# tidak ada baris menggantung / teks keluar panel.
	var blocks := [
		["TUJUAN & GERAK", "Antar paket sebelum waktu habis,
dengan kondisi setinggi mungkin.
Geser / ketuk kiri-kanan untuk pindah lajur.
Keyboard: ← → atau A/D."],
		["TIPE PAKET", "Reguler: biasa saja.  Mendesak: waktu
ketat, bayaran besar.  Rapuh: tabrakan
merusak kondisi 2x lebih parah."],
		["KONDISI & BINTANG", "Tabrakan menurunkan kondisi; 0 = gagal.
Bintang-3: kondisi ≥80% dan sisa
waktu ≥5 detik. Koin untuk upgrade."],
		["SKILL & TAS (ISEKAI LV.0)", "Dash Lv.2 (35 stamina), Perisai Lv.4 (40),
Lempar Lv.6 (25). Paket melebihi kapasitas
tas membuat jalan 8% lebih pelan."],
		["EVENT PELANGGAN", "COD: kumpulkan 3 koin.  Hujan: licin.
Pin bergeser: jarak bertambah.
Pos bendera: +3 detik.  Gerbang: selesai
di lajur yang ditandai."],
		["RAJA IBLIS (STAGE 20)", "Ambil paket segel, tunggu intinya
terbuka, lalu lempar segelnya!
Bintang boss dari sisa HP Heri."],
	]
	# ritme heading 32 + baris 35 + jeda 10: tips >=24px dari border bawah
	var y := 112.0
	for block in blocks:
		label(block[0], Vector2(80, y), Vector2(560, 32), 24, C_RED_D,
			HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		y += 32.0
		var lines := str(block[1]).count("
") + 1
		label(block[1], Vector2(80, y), Vector2(560, lines * 35), 24, C_INK,
			HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		y += lines * 35.0 + 10.0
	label("Tips: upgrade Tas Porter sebelum paket berat.",
		Vector2(80, y + 6.0), Vector2(560, 36), 23, C_BROWN)
	button("← Kembali", Rect2(210, 1152, 300, 76), show_menu, C_RED, 32)


func show_shop() -> void:
	screen = "shop"
	clear_screen()
	queue_redraw()
	label("UPGRADE PORTER", Vector2(40, 44), Vector2(640, 60), 46, C_CREAM)
	label("Koin: %d    Lv.%d    Kapasitas: %d kg" % [int(data.get("coins", 0)), level(), capacity()],
		Vector2(40, 108), Vector2(640, 44), 30, C_CREAM)
	var icons := {"tas": "package_reguler", "sepatu": "boot", "jubah": "cloak"}
	var y := 190.0
	for key in ["tas", "sepatu", "jubah"]:
		var info: Dictionary = GameData.UPGRADES[key]
		var lv := upgrade_level(key)
		panel(Rect2(52, y, 616, 216), C_PAPER)
		ui_sprite(icons[key], Vector2(140, y + 108), Vector2(130, 130))
		label("%s  Lv.%d/4" % [info["label"], lv], Vector2(224, y + 16), Vector2(416, 46), 35,
			C_INK, HORIZONTAL_ALIGNMENT_LEFT)
		label("●".repeat(lv) + "○".repeat(4 - lv), Vector2(224, y + 64), Vector2(416, 34), 28,
			C_GOLD, HORIZONTAL_ALIGNMENT_LEFT)
		# deskripsi berhenti sebelum tombol beli (x224..436, tombol x448)
		label(info["desc"], Vector2(224, y + 100), Vector2(216, 100), 21,
			Color(0.3, 0.28, 0.26), HORIZONTAL_ALIGNMENT_LEFT,
			VERTICAL_ALIGNMENT_TOP)
		if lv >= 4:
			label("MAX", Vector2(452, y + 146), Vector2(188, 56), 32, C_GREEN)
		else:
			var cost := int((info["costs"] as Array)[lv])
			var k: String = key
			# "Beli: 100 koin" fs26 ~166px di tombol 196 -> pad >=15
			button("Beli: %d koin" % cost, Rect2(448, y + 142, 196, 60),
				func() -> void:
					if buy_upgrade(k):
						show_shop()
					else:
						toast("Koin tidak cukup!")
						if hud_toast:
							pass,
				C_GREEN, 26, int(data.get("coins", 0)) < cost)
		y += 244
	hud_toast = label("", Vector2(64, 944), Vector2(592, 48), 30, Color(1, 0.9, 0.6))
	label("Dash Lv.2 • Perisai Lv.4 • Lempar Lv.6\nterbuka otomatis dari level porter",
		Vector2(40, 1006), Vector2(640, 76), 25, C_CREAM)
	button("← Kembali", Rect2(210, 1150, 300, 76), show_menu, C_RED, 32)


func buy_upgrade(key: String) -> bool:
	var lv := upgrade_level(key)
	if lv >= 4:
		return false
	var cost := int((GameData.UPGRADES[key]["costs"] as Array)[lv])
	if int(data.get("coins", 0)) < cost:
		return false
	data["coins"] = int(data["coins"]) - cost
	var up: Dictionary = data["upgrades"]
	up[key] = lv + 1
	data["upgrades"] = up
	save_game()
	play_sound("upgrade")
	return true


# -------------------------------------------------------------------- game

func start_daily() -> void:
	var today := Time.get_date_string_from_system()
	_start(GameData.daily_stage(today), true)


func start_stage(id: int) -> void:
	_start(GameData.stage_by_id(id), false)


func _start(st: Dictionary, daily: bool) -> void:
	stage = st
	is_daily = daily
	screen = "game"
	clear_screen()
	paused = false
	finished = false
	lane = 1
	player_x = LANES[1]
	distance_done = 0.0
	condition = 100.0
	stamina = max_stamina()
	invuln = 0.0
	dash_timer = 0.0
	slow_timer = 0.0
	shield_active = false
	shield_cd = 0.0
	throw_cd = 0.0
	cod_coins = 0
	coins_collected = 0
	near_misses = 0
	event_fired = false
	elapsed = 0.0
	spawn_timer = 1.2
	pickup_timer = 3.0
	gate_lane = rng.randi_range(0, 2)
	var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
	time_left = float(stage["time"]) * float(ptype["time_mult"])
	# boss
	boss_hp = 100.0
	boss_phase = 1
	anim_phase = 0.0
	lean = 0.0
	hit_react = 0.0
	boss_hit_react = 0.0
	result_note = ""
	boss_cycle = 0.0
	core_open = false
	carrying_seal = false
	seal_timer = 2.0
	if stage["world"] == "boss":
		boss_rig = make_rig("demon_king", Vector2(360, boss_base_y), 0.62)
		boss_node = boss_rig["root"]
		core_ring = Sprite2D.new()
		core_ring.texture = textures["core_ring"]
		core_ring.position = Vector2(360, boss_base_y + 8)
		core_ring.scale = Vector2.ONE * 0.62
		core_ring.visible = false
		fx_layer.add_child(core_ring)
		pose_boss()
	player_rig = make_rig("heri_motor" if stage["world"] == "real" else "heri_porter",
		Vector2(player_x, PLAYER_Y), 0.74 if stage["world"] == "real" else 0.76)
	player_node = player_rig["root"]
	pose_rig(player_rig, "run", anim_phase)
	_build_hud()
	prompt_text = str(stage.get("tutorial", ""))
	# Ajarkan skill tepat saat pertama kali tombolnya muncul.
	if stage["world"] != "real":
		var taught: Dictionary = data.get("skill_taught", {})
		var teach := {
			"dash": "Skill baru: DASH! Melaju dan kebal sesaat (35 stamina).",
			"shield": "Skill baru: PERISAI! Menahan satu tabrakan (40 stamina).",
			"throw": "Skill baru: LEMPAR! Hancurkan rintangan di lajumu (25 stamina).",
		}
		for key in ["dash", "shield", "throw"]:
			if has_skill(key) and not bool(taught.get(key, false)):
				prompt_text = teach[key]
				taught[key] = true
				data["skill_taught"] = taught
				save_game()
				break
	if prompt_text != "" and hud_prompt:
		prompt_timer = 6.0
		hud_prompt.text = prompt_text
		hud_prompt.visible = true
		(hud_prompt.get_meta("bg") as Control).visible = true
	toast(str(stage["intro"]), 4.2)
	if int(stage.get("weight", 0)) > capacity() and stage["world"] == "isekai":
		toast("! Paket %d kg > kapasitas %d kg: kecepatan -8%%. Upgrade Tas Porter!" %
			[int(stage["weight"]), capacity()], 4.2)
	if stage["world"] == "real" and not bool(data.get("muted", false)):
		engine_player.play()
	queue_redraw()


func _build_hud() -> void:
	# Standar padding HUD siklus 2: teks inset >=16px dari border panel,
	# label bar inset vertikal >=12px (glyph), tombol skill pad >=15px.
	panel(Rect2(16, 14, 688, 126), Color(0.08, 0.07, 0.09, 0.82), 20)
	hud_top = label("", Vector2(36, 24), Vector2(548, 50), 29, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	hud_mid = label("", Vector2(36, 78), Vector2(548, 48), 24, Color(1, 0.88, 0.55),
		HORIZONTAL_ALIGNMENT_LEFT)
	# pause inset 16 dari tepi panel; rect teks berakhir 28px sebelum pause
	button("II", Rect2(612, 39, 76, 76), show_pause, Color(0.3, 0.28, 0.3), 34)
	# panel bar kondisi/stamina: label tidak lagi menempel border atas/bawah
	panel(Rect2(16, 148, 576, 78), Color(0.08, 0.07, 0.09, 0.72), 14)
	hud_bar_bg = ColorRect.new()
	_place(hud_bar_bg, Rect2(36, 164, 336, 20))
	hud_bar_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(hud_bar_bg)
	hud_bar_fg = ColorRect.new()
	_place(hud_bar_fg, Rect2(38, 166, 332, 16))
	bar_full_w = hud_bar_fg.size.x
	hud_bar_fg.color = C_GREEN
	ui_layer.add_child(hud_bar_fg)
	var stam_bg := ColorRect.new()
	_place(stam_bg, Rect2(36, 198, 336, 14))
	stam_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(stam_bg)
	hud_stamina_fg = ColorRect.new()
	_place(hud_stamina_fg, Rect2(38, 200, 332, 10))
	hud_stamina_fg.color = Color(0.35, 0.75, 0.95)
	ui_layer.add_child(hud_stamina_fg)
	label("HP Heri" if stage["world"] == "boss" else "Kondisi",
		Vector2(388, 156), Vector2(184, 32), 24, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	label("Stamina", Vector2(388, 188), Vector2(184, 32), 24, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	if stage["world"] == "boss":
		# bar boss: label | bar | persen, semua inset >=12 dari border
		panel(Rect2(16, 234, 688, 50), Color(0.08, 0.07, 0.09, 0.78), 12)
		label("RAJA IBLIS", Vector2(32, 242), Vector2(132, 34), 20, C_CREAM,
			HORIZONTAL_ALIGNMENT_LEFT)
		var bg := ColorRect.new()
		_place(bg, Rect2(176, 246, 408, 26))
		bg.color = Color(0, 0, 0, 0.6)
		ui_layer.add_child(bg)
		boss_bar_fg = ColorRect.new()
		_place(boss_bar_fg, Rect2(179, 249, 402, 20))
		boss_bar_full_w = boss_bar_fg.size.x
		boss_bar_fg.color = Color(0.85, 0.2, 0.25)
		ui_layer.add_child(boss_bar_fg)
		boss_bar_label = label("100%", Vector2(596, 242), Vector2(92, 34), 20,
			Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	# toast bawah: panel 1088..1224, label inset 24 horiz / 14 vert,
	# 3 baris fs25 muat dengan pad glyph >=12
	hud_toast_bg = panel(Rect2(24, 1088, 672, 136), Color(0.08, 0.07, 0.09, 0.78), 18)
	hud_toast_bg.visible = false
	hud_toast = label("", Vector2(48, 1102), Vector2(624, 108), 25, C_PAPER)
	hud_toast.visible = false
	var prompt_y := 296.0 if stage["world"] == "boss" else 238.0
	var prompt_bg := panel(Rect2(52, prompt_y, 616, 94),
		Color(0.08, 0.07, 0.1, 0.82), 18)
	prompt_bg.visible = false
	# prompt 2 baris fs23: inset 24 horiz / 13 vert dari border panel
	hud_prompt = label("", Vector2(76, prompt_y + 13), Vector2(568, 68), 23,
		Color(1, 0.95, 0.7))
	hud_prompt.visible = false
	hud_prompt.set_meta("bg", prompt_bg)
	# tombol skill lebih lebar + font 21: "Lempar" ~78px di 108 -> pad >=15
	var y := 692.0
	if stage["world"] != "real":
		if has_skill("dash"):
			skill_buttons["dash"] = button("Dash", Rect2(588, y, 108, 96),
				use_dash, C_BLUE, 21)
			y += 118
		if has_skill("shield"):
			skill_buttons["shield"] = button("Perisai", Rect2(588, y, 108, 96),
				use_shield, C_GREEN, 21)
			y += 118
		if has_skill("throw") and stage["world"] != "boss":
			skill_buttons["throw"] = button("Lempar", Rect2(588, y, 108, 96),
				use_throw, C_BROWN, 21)
			y += 118
	if stage["world"] == "boss":
		# "LEMPAR" fs23 ~91px di tombol 124 -> pad >=16
		skill_buttons["seal"] = button("LEMPAR\nSEGEL!", Rect2(16, 692, 124, 122),
			throw_seal, C_PURPLE, 23)
		skill_buttons["seal"].visible = false
	_update_hud()


func _update_hud() -> void:
	if hud_top == null:
		return
	var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
	if stage["world"] == "boss":
		hud_top.text = "Stage 20 — Istana Raja Iblis"
		var cycle_len := 13.0 if boss_phase == 1 else 11.0
		# format ringkas agar muat 548px fs24 tanpa wrap/menempel pause
		var core_text := "INTI TERBUKA!" if core_open else \
			"Inti tertutup (%d dtk)" % int(ceil(cycle_len - 5.0 - boss_cycle))
		hud_mid.text = "%s  •  %s" % [core_text,
			"Lempar segelnya!" if carrying_seal else "Ambil paket segel"]
		if boss_bar_fg:
			boss_bar_fg.size.x = boss_bar_full_w * maxf(boss_hp, 0.0) / 100.0
		if boss_bar_label:
			boss_bar_label.text = "%d%%" % int(maxf(boss_hp, 0.0))
	else:
		var remain := maxf(float(stage["distance"]) - distance_done, 0.0)
		hud_top.text = "%s %s" % ["Harian" if is_daily else "Stage %d" % int(stage["id"]),
			stage["title"]]
		hud_mid.text = "%d dtk  •  %d m  •  %s  •  Koin %d" % [int(ceil(time_left)),
			int(remain), ptype["label"], coins_collected]
		if str(stage["event"]) == "cod":
			hud_mid.text += "  •  COD %d/3" % cod_coins
	if hud_stamina_fg:
		hud_stamina_fg.size.x = bar_full_w * clampf(stamina / max_stamina(), 0.0, 1.0)
	if skill_buttons.has("dash"):
		skill_buttons["dash"].text = "Dash" if stamina >= 35.0 else "Dash\n%d" % int(stamina)
	if skill_buttons.has("shield"):
		skill_buttons["shield"].text = "Perisai" if shield_cd <= 0.0 else "Perisai\n%ds" % int(ceil(shield_cd))
	if skill_buttons.has("throw"):
		skill_buttons["throw"].text = "Lempar" if throw_cd <= 0.0 else "Lempar\n%ds" % int(ceil(throw_cd))
	if hud_bar_fg:
		hud_bar_fg.size.x = bar_full_w * clampf(condition, 0.0, 100.0) / 100.0
		hud_bar_fg.color = C_GREEN if condition > 55 else (C_GOLD if condition > 28 else C_RED)


func show_pause() -> void:
	if screen != "game" or finished or paused:
		return
	paused = true
	if engine_player.playing:
		engine_player.stream_paused = true
	pause_child_start = ui_layer.get_child_count()
	panel(Rect2(104, 372, 512, 452), C_PAPER)
	label("II JEDA", Vector2(128, 396), Vector2(464, 64), 48, C_RED_D)
	button("▶ Lanjut", Rect2(164, 484, 392, 84), resume_game, C_GREEN, 34)
	button("↻ Ulangi Stage", Rect2(164, 588, 392, 84), func() -> void:
		if is_daily:
			start_daily()
		else:
			start_stage(int(stage["id"])), C_BLUE, 32)
	button("Menu Utama", Rect2(164, 692, 392, 84), show_menu, C_BROWN, 32)


func resume_game() -> void:
	paused = false
	if engine_player.stream_paused:
		engine_player.stream_paused = false
	if pause_child_start >= 0:
		var children := ui_layer.get_children()
		for i in range(children.size() - 1, pause_child_start - 1, -1):
			children[i].queue_free()
		pause_child_start = -1
	toast("Lanjut!")


func move_lane(dir: int) -> void:
	if screen != "game" or paused or finished:
		return
	var target := clampi(lane + dir, 0, 2)
	if target != lane:
		lane = target
		last_lane_change = elapsed
		play_sound("swipe", -8.0)


func use_dash() -> void:
	if not has_skill("dash"):
		return
	if dash_timer > 0.0:
		return
	if stamina < 35.0:
		toast("Stamina kurang untuk Dash (butuh 35).", 2.2, true)
		return
	stamina -= 35.0
	dash_timer = 0.65
	trail_timer = 0.0
	invuln = maxf(invuln, 0.65)
	play_sound("swipe")


func use_shield() -> void:
	if not has_skill("shield") or shield_active:
		return
	if shield_cd > 0.0:
		toast("Perisai cooldown %d detik lagi." % int(ceil(shield_cd)), 2.2, true)
		return
	if stamina < 40.0:
		toast("Stamina kurang untuk Perisai (butuh 40).", 2.2, true)
		return
	stamina -= 40.0
	shield_active = true
	shield_cd = 8.0
	play_sound("upgrade")
	toast("Perisai paket aktif!")


func use_throw() -> void:
	if not has_skill("throw"):
		return
	if throw_cd > 0.0:
		toast("Lempar cooldown %d detik lagi." % int(ceil(throw_cd)), 2.2, true)
		return
	if stamina < 25.0:
		toast("Stamina kurang untuk Lempar (butuh 25).", 2.2, true)
		return
	var best: Dictionary = {}
	for o in obstacles:
		if int(o["lane"]) == lane and float(o["y"]) > 200.0 and float(o["y"]) < PLAYER_Y - 60.0 and not bool(o["hit"]):
			if best.is_empty() or float(o["y"]) > float(best["y"]):
				best = o
	if best.is_empty():
		toast("Tidak ada rintangan di depan lajumu.", 2.2, true)
		return
	throw_cd = 6.0
	stamina -= 25.0
	play_sound("throw")
	var proj := Sprite2D.new()
	proj.texture = textures["package_mendesak"]
	proj.position = Vector2(player_x, PLAYER_Y - 90.0)
	proj.scale = Vector2.ONE * 0.55
	fx_layer.add_child(proj)
	# Target TIDAK ditandai doomed: rintangan tetap bisa menabrak Heri
	# sampai proyektil benar-benar tiba (homing ke posisi target terkini).
	projectiles.append({"node": proj, "kind": "throw", "target": best})
	toast("Paket lempar meluncur!")


func _process(delta: float) -> void:
	time_alive += delta
	for rig in idle_rigs:
		pose_rig(rig, "idle", 0.0)
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0 and hud_toast:
			if not toast_queue.is_empty():
				var nxt: Array = toast_queue.pop_front()
				toast_text = str(nxt[0])
				toast_timer = float(nxt[1])
				hud_toast.text = toast_text
				hud_toast.visible = true
			else:
				hud_toast.visible = false
				if hud_toast_bg:
					hud_toast_bg.visible = false
	_update_fx(delta)
	if prompt_timer > 0.0:
		prompt_timer -= delta
		if prompt_timer <= 0.0 and hud_prompt:
			hud_prompt.visible = false
			if hud_prompt.has_meta("bg"):
				(hud_prompt.get_meta("bg") as Control).visible = false
	if screen == "story" and story_id == "shot" and story_step == 1 and story_button:
		var ready := story_timer >= 1.35
		story_button.disabled = not ready
		story_button.text = "Lanjut ▶" if ready else "Tunggu…"
	if screen == "game" and not paused and not finished and not freeze:
		_update_game(delta)
	if screen == "story" and story_id == "shot" and not freeze:
		story_timer += delta
		_update_shot_cutscene()
		var durations := [999.0, 999.0, 1.4, 999.0, 1.7]
		if story_step < durations.size() and story_timer >= durations[story_step]:
			_advance_story()
	if screen in ["menu", "map", "how", "shop", "game", "story", "result"]:
		scroll_offset += delta * (260.0 if screen == "game" and not paused else 40.0)
		queue_redraw()


func _update_fx(delta: float) -> void:
	var done: Array = []
	for f in floaters:
		f["t"] = float(f["t"]) + delta
		var n := f["node"] as Label
		n.position.y -= 62.0 * delta
		n.modulate.a = clampf(1.15 - float(f["t"]) / 1.1, 0.0, 1.0)
		if float(f["t"]) > 1.15:
			done.append(f)
	for f in done:
		(f["node"] as Node).queue_free()
		floaters.erase(f)
	done.clear()
	for g in ghosts:
		g["t"] = float(g["t"]) + delta
		var gn := g["node"] as Sprite2D
		gn.modulate.a = clampf(0.4 - float(g["t"]) * 0.9, 0.0, 0.4)
		if float(g["t"]) > 0.45:
			done.append(g)
	for g in done:
		(g["node"] as Node).queue_free()
		ghosts.erase(g)
	done.clear()
	for pr in projectiles:
		var pn := pr["node"] as Sprite2D
		pn.rotation += delta * 14.0
		var dest := Vector2.ZERO
		var valid := true
		if str(pr.get("kind", "throw")) == "seal":
			dest = (boss_node.position + Vector2(0, 8)) if boss_node else pn.position
		else:
			var tgt0: Dictionary = pr.get("target", {})
			if tgt0.is_empty() or not obstacles.has(tgt0) or bool(tgt0.get("hit", false)) \
					or float(tgt0["y"]) > PLAYER_Y + 40.0:
				valid = false
			else:
				# homing ringan: kejar posisi target SAAT INI, bukan posisi lama
				dest = Vector2(LANES[int(tgt0["lane"])], float(tgt0["y"]))
		if not valid:
			done.append(pr)
			continue
		var speed_px := 980.0 if str(pr.get("kind", "throw")) == "seal" else 920.0
		pn.position = pn.position.move_toward(dest, speed_px * delta)
		var arc := clampf(pn.position.distance_to(dest) / 420.0, 0.0, 1.0)
		pn.scale = Vector2.ONE * (0.55 + 0.35 * sin(arc * PI))
		if pn.position.distance_to(dest) <= 30.0:
			done.append(pr)
	for pr in done:
		(pr["node"] as Node).queue_free()
		projectiles.erase(pr)
		if str(pr.get("kind", "throw")) == "seal":
			_seal_impact()
			continue
		var tgt: Dictionary = pr.get("target", {})
		if not tgt.is_empty() and obstacles.has(tgt) and not bool(tgt.get("hit", false)):
			floater("KENA! +2 koin", Vector2(LANES[int(tgt["lane"])], float(tgt["y"]) - 80.0))
			(tgt["node"] as Node).queue_free()
			obstacles.erase(tgt)
			coins_collected += 2
			play_sound("coin", -6.0)


func _update_game(delta: float) -> void:
	elapsed += delta
	invuln = maxf(invuln - delta, 0.0)
	shield_cd = maxf(shield_cd - delta, 0.0)
	throw_cd = maxf(throw_cd - delta, 0.0)
	dash_timer = maxf(dash_timer - delta, 0.0)
	shake = maxf(shake - delta * 3.0, 0.0)
	stamina = minf(stamina + 9.0 * delta, max_stamina())
	slow_timer = maxf(slow_timer - delta, 0.0)
	# gerak lajur
	var lane_speed := 1150.0 * (1.0 + upgrade_level("sepatu") * 0.12)
	if str(stage["event"]) == "rain":
		lane_speed *= 0.65
	player_x = move_toward(player_x, LANES[lane], lane_speed * delta)
	hit_react = maxf(hit_react - delta * 2.6, 0.0)
	boss_hit_react = maxf(boss_hit_react - delta * 2.2, 0.0)
	# kecepatan siklus animasi mengikuti kecepatan gerak game
	var move_speed := float(stage.get("speed", 18.0))
	if int(stage.get("weight", 0)) > capacity() and stage["world"] == "isekai":
		move_speed *= 0.92
	if slow_timer > 0.0:
		move_speed *= 0.55
	if dash_timer > 0.0:
		move_speed *= 1.55
	if stage["world"] == "boss":
		move_speed = 13.0 + absf(LANES[lane] - player_x) * 0.05
	anim_phase += delta * move_speed * 0.55
	update_lean(delta)
	if player_node and not player_rig.is_empty():
		player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
		pose_rig(player_rig, "run", anim_phase, lean, hit_react, dash_timer > 0.0)
		var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 10.0
		player_node.position += sh
		player_node.modulate.a = 0.45 if invuln > 0.0 and int(time_alive * 14) % 2 == 0 else 1.0
		if shield_active:
			player_node.modulate = Color(0.75, 0.95, 1.15, player_node.modulate.a)
		elif hit_react <= 0.0:
			player_node.modulate = Color(1, 1, 1, player_node.modulate.a)
	if dash_timer > 0.0 and player_node:
		trail_timer -= delta
		if trail_timer <= 0.0:
			trail_timer = 0.05
			var ghost := Sprite2D.new()
			ghost.texture = textures["heri_porter"]
			ghost.position = player_node.position + Vector2(0, 20)
			ghost.scale = Vector2.ONE * 0.76
			ghost.modulate = Color(0.55, 0.85, 1.0, 0.4)
			fx_layer.add_child(ghost)
			ghosts.append({"node": ghost, "t": 0.0})
	if stage["world"] == "boss":
		_update_boss(delta)
	else:
		_update_delivery(delta)
	_update_entities(delta)
	_update_hud()


func _update_delivery(delta: float) -> void:
	var speed := float(stage["speed"])
	if int(stage.get("weight", 0)) > capacity() and stage["world"] == "isekai":
		speed *= 0.92
	if slow_timer > 0.0:
		speed *= 0.55
	if dash_timer > 0.0:
		speed *= 1.55
	distance_done += speed * delta
	time_left -= delta
	# event pin bergeser di 70% perjalanan
	if str(stage["event"]) == "pin_shift" and not event_fired \
			and distance_done >= float(stage["distance"]) * 0.7:
		event_fired = true
		stage["distance"] = float(stage["distance"]) * 1.15
		toast("Penanda tujuan bergeser! Alamatnya pindah ke gang sebelah.", 3.2)
		play_sound("horn", -6.0)
	if time_left <= 0.0:
		time_left = 0.0
		finish_stage(false, "Waktu habis sebelum paket sampai.")
		return
	if distance_done >= float(stage["distance"]):
		if str(stage["event"]) == "gate" and lane != gate_lane:
			stage["distance"] = float(stage["distance"]) + 120.0
			toast("Penerima menunggu di gerbang lajur %s!" %
				["kiri", "tengah", "kanan"][gate_lane], 3.0)
		else:
			finish_stage(true, "")
			return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = float(stage["spawn"]) * randf_range(0.85, 1.2)
		spawn_obstacle()
		# Pola berpasangan di stage lanjut: dua lajur terisi, satu selalu bebas.
		var sid := int(stage.get("id", 0))
		var pair_chance := 0.35 if sid >= 16 else (0.25 if sid >= 11 else 0.0)
		if pair_chance > 0.0 and rng.randf() < pair_chance:
			var used_lane := int(obstacles[obstacles.size() - 1]["lane"])
			var others: Array = []
			for l in 3:
				if l != used_lane:
					others.append(l)
			var free_lane: int = others[rng.randi_range(0, 1)]
			for l in others:
				if l != free_lane:
					spawn_obstacle("", l)
	pickup_timer -= delta
	if pickup_timer <= 0.0:
		pickup_timer = randf_range(6.5, 8.5) if str(stage["event"]) == "checkpoint" else randf_range(2.8, 4.2)
		if str(stage["event"]) == "cod" and cod_coins < 6:
			spawn_pickup("coin")
		elif str(stage["event"]) == "checkpoint":
			spawn_pickup("flag")
		elif rng.randf() < 0.45:
			spawn_pickup("coin")


func _update_boss(delta: float) -> void:
	if boss_node:
		boss_flash = maxf(boss_flash - delta, 0.0)
		pose_boss()
	# siklus inti: terbuka 5 detik tiap 13 detik (fase 2 lebih singkat)
	boss_cycle += delta
	var cycle_len := 13.0 if boss_phase == 1 else 11.0
	var was_open := core_open
	core_open = boss_cycle >= cycle_len - 5.0
	if boss_cycle >= cycle_len:
		boss_cycle = 0.0
	if core_open and not was_open:
		toast("Inti Raja Iblis terbuka! Lempar paket segel sekarang!", 3.0)
		play_sound("portal", -6.0)
	if skill_buttons.has("seal"):
		skill_buttons["seal"].visible = carrying_seal and core_open
	if core_ring:
		core_ring.visible = core_open
		core_ring.position = boss_node.position + Vector2(0, 8)
		var pulse := 0.62 + sin(time_alive * 10.0) * 0.07
		core_ring.scale = Vector2.ONE * pulse
		core_ring.rotation += delta * 1.6
	# bola api
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = 1.7 if boss_phase == 1 else 1.3
		var first := rng.randi_range(0, 2)
		spawn_obstacle("fireball", first)
		if boss_phase == 2 and rng.randf() < 0.65:
			var second := (first + rng.randi_range(1, 2)) % 3
			spawn_obstacle("fireball", second)
	# paket segel muncul berkala
	seal_timer -= delta
	if seal_timer <= 0.0:
		seal_timer = 9.0
		if not carrying_seal:
			spawn_pickup("seal")


func _entity_speed() -> float:
	if stage.get("world", "") == "boss":
		return 350.0 if boss_phase == 1 else 395.0
	var base := 430.0 + float(stage.get("speed", 18)) * 9.0
	if dash_timer > 0.0:
		base *= 1.45
	return base


func spawn_obstacle(kind: String = "", at_lane: int = -1) -> void:
	if kind == "":
		var pool: Array = []
		if stage["world"] == "real":
			pool = ["car", "car", "cone", "hole", "truck"]
			if int(stage["id"]) == 1:
				pool = ["cone", "cone", "hole"]
		else:
			pool = ["slime", "goblin", "trap", "cart", "hole", "slime"]
			if int(stage["id"]) <= 5:
				pool = ["slime", "slime", "hole"]
		kind = pool[rng.randi_range(0, pool.size() - 1)]
	var l := at_lane if at_lane >= 0 else rng.randi_range(0, 2)
	var tex := kind
	var scale_v := 0.8
	match kind:
		"car":
			tex = ["car_blue", "car_yellow", "car_white"][rng.randi_range(0, 2)]
			scale_v = 0.60
		"truck":
			scale_v = 0.56
		"cone":
			scale_v = 0.85
		"hole":
			scale_v = 0.85
		"slime":
			scale_v = 0.95
		"goblin":
			scale_v = 0.80
		"trap":
			tex = "magic_trap"
			scale_v = 0.9
		"cart":
			scale_v = 0.60
		"fireball":
			scale_v = 0.95
	var y := -180.0 if kind in ["car", "truck", "cart"] else -110.0
	if kind == "fireball":
		y = (boss_node.position.y + 110.0) if boss_node else 520.0
	var node := sprite(tex, Vector2(LANES[l], y), scale_v)
	var half_h := 60.0
	match kind:
		"car": half_h = 92.0
		"truck": half_h = 116.0
		"cart": half_h = 84.0
		"goblin": half_h = 66.0
	obstacles.append({"node": node, "lane": l, "y": y, "kind": kind,
		"hit": false, "passed": false, "half_h": half_h,
		"base_scale": scale_v, "phase": randf() * TAU})


func spawn_pickup(kind: String) -> void:
	var l := rng.randi_range(0, 2)
	var tex: String = {"coin": "coin", "flag": "flag", "seal": "seal_package"}[kind]
	var node := sprite(tex, Vector2(LANES[l], -90), 0.8)
	pickups.append({"node": node, "lane": l, "y": -90.0, "kind": kind, "taken": false,
		"phase": randf() * TAU})


func pose_obstacle(o: Dictionary, delta: float) -> void:
	var node := o["node"] as Sprite2D
	var bs := float(o.get("base_scale", 0.8))
	var ph := time_alive * 9.0 + float(o.get("phase", 0.0))
	node.position = Vector2(LANES[int(o["lane"])], float(o["y"]))
	node.rotation = 0.0
	node.scale = Vector2.ONE * bs
	match str(o["kind"]):
		"slime":  # squash-stretch
			var sq := sin(ph * 1.35)
			node.scale = Vector2(bs * (1.0 + sq * 0.14), bs * (1.0 - sq * 0.14))
			node.position.y -= absf(cos(ph * 1.35)) * 7.0
		"goblin":  # langkah: bob + miring bergantian
			node.position.y -= absf(sin(ph)) * 9.0
			node.rotation = sin(ph) * 0.09
		"trap":  # jebakan sihir berputar + berdenyut
			node.rotation = fmod(time_alive * 1.4 + float(o.get("phase", 0.0)), TAU)
			var pu := 1.0 + sin(time_alive * 6.0 + float(o.get("phase", 0.0))) * 0.08
			node.scale = Vector2.ONE * bs * pu
		"fireball":
			node.rotation = fmod(time_alive * 7.0 + float(o.get("phase", 0.0)), TAU)
			node.scale = Vector2.ONE * bs * (1.0 + sin(time_alive * 16.0 + float(o.get("phase", 0.0))) * 0.10)
		"cart":
			node.rotation = sin(ph * 0.8) * 0.045
			node.position.y += sin(ph * 1.6) * 2.0
		"car", "truck":
			node.position.x += sin(time_alive * 31.0 + float(o.get("phase", 0.0))) * 1.4


func pose_pickup(pk: Dictionary) -> void:
	var node := pk["node"] as Sprite2D
	var ph := time_alive * 5.0 + float(pk.get("phase", 0.0))
	node.position = Vector2(LANES[int(pk["lane"])], float(pk["y"]) + sin(ph) * 5.0)
	node.rotation = 0.0
	node.scale = Vector2.ONE * 0.8
	match str(pk["kind"]):
		"coin":
			node.scale.x = 0.8 * maxf(absf(cos(ph * 1.4)), 0.18)
		"seal":
			node.scale = Vector2.ONE * 0.8 * (1.0 + sin(ph * 1.6) * 0.10)
			node.rotation = sin(ph) * 0.10
		"flag":
			node.rotation = sin(ph * 1.3) * 0.09


func _update_entities(delta: float) -> void:
	var vy := _entity_speed() * delta
	var to_remove: Array = []
	for o in obstacles:
		o["y"] = float(o["y"]) + vy
		pose_obstacle(o, delta)
		var dy := absf(float(o["y"]) - PLAYER_Y)
		if not bool(o["hit"]) and not bool(o["passed"]) and int(o["lane"]) == lane \
				and dy < float(o["half_h"]) + 62.0 and absf(player_x - LANES[lane]) < 86.0:
			o["hit"] = true
			apply_collision(str(o["kind"]))
		elif not bool(o["passed"]) and float(o["y"]) > PLAYER_Y + 110.0:
			o["passed"] = true
			if not bool(o["hit"]) and absi(int(o["lane"]) - lane) == 1 and elapsed - last_lane_change < 1.0:
				near_misses += 1
				floater("+1 Nyaris!", Vector2(player_x, PLAYER_Y - 150.0),
					Color(0.65, 0.95, 1.0))
				play_sound("swipe", -14.0)
		if float(o["y"]) > H + 220.0:
			to_remove.append(o)
	for o in to_remove:
		(o["node"] as Node).queue_free()
		obstacles.erase(o)
	var p_remove: Array = []
	for p in pickups:
		p["y"] = float(p["y"]) + vy
		pose_pickup(p)
		if not bool(p["taken"]) and int(p["lane"]) == lane \
				and absf(float(p["y"]) - PLAYER_Y) < 96.0:
			p["taken"] = true
			collect_pickup(str(p["kind"]))
			p_remove.append(p)
		elif float(p["y"]) > H + 140.0:
			p_remove.append(p)
	for p in p_remove:
		(p["node"] as Node).queue_free()
		pickups.erase(p)


func collect_pickup(kind: String) -> void:
	match kind:
		"coin":
			coins_collected += 3
			floater("+3 koin", Vector2(player_x, PLAYER_Y - 140.0))
			if str(stage["event"]) == "cod":
				cod_coins += 1
			play_sound("coin", -4.0)
		"flag":
			time_left += 3.0
			toast("Pos bendera: +3 detik!")
			play_sound("coin")
		"seal":
			carrying_seal = true
			toast("Paket segel di tangan! Tunggu inti terbuka, lalu LEMPAR!")
			play_sound("portal", -4.0)
	_update_hud()


func apply_collision(kind: String) -> void:
	if invuln > 0.0 or finished:
		return
	if shield_active:
		shield_active = false
		invuln = 1.2
		hit_react = maxf(hit_react, 0.35)
		toast("Perisai menahan tabrakan!")
		play_sound("upgrade")
		return
	var dmg := float(GameData.OBSTACLE_DAMAGE.get(kind, 12.0))
	var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
	dmg *= float(ptype["damage_mult"])
	dmg *= 1.0 - upgrade_level("tas") * 0.06
	dmg *= 1.0 - upgrade_level("jubah") * 0.08
	condition -= dmg
	hit_react = 1.0
	invuln = 1.1
	shake = 1.0
	slow_timer = 1.0
	floater("-%d%%" % int(round(dmg)), Vector2(player_x, PLAYER_Y - 170.0),
		Color(1, 0.45, 0.4))
	play_sound("crash")
	if stage["world"] == "boss":
		toast("Kena bola api! HP Heri %d%%" % int(maxf(condition, 0.0)), 2.4, true)
	else:
		toast("Nabrak! Kondisi paket %d%%" % int(maxf(condition, 0.0)), 2.4, true)
	if condition <= 0.0:
		condition = 0.0
		if stage["world"] == "boss":
			finish_stage(false, "Heri tumbang di hadapan Raja Iblis.")
		else:
			finish_stage(false, "Paket rusak parah dan tidak bisa diantar.")
	_update_hud()


func throw_seal() -> void:
	if stage["world"] != "boss" or not carrying_seal or finished:
		return
	if not core_open:
		toast("Inti masih tertutup. Tunggu jendelanya terbuka!")
		return
	carrying_seal = false
	seal_timer = 6.0
	play_sound("throw")
	# Proyektil segel terlihat meluncur dari Heri ke inti boss;
	# damage diterapkan saat tiba di _seal_impact().
	var proj := Sprite2D.new()
	proj.texture = textures["seal_package"]
	proj.position = Vector2(player_x, PLAYER_Y - 100.0)
	proj.scale = Vector2.ONE * 0.8
	fx_layer.add_child(proj)
	projectiles.append({"node": proj, "kind": "seal"})
	if skill_buttons.has("seal"):
		skill_buttons["seal"].visible = false
	_update_hud()


func _seal_impact() -> void:
	if finished or str(stage.get("world", "")) != "boss":
		return
	if not core_open:
		toast("Segel tiba terlambat — inti keburu tertutup!", 3.0, true)
		play_sound("crash", -8.0)
		return
	boss_hp -= 25.0
	boss_flash = 0.35
	boss_hit_react = 1.0
	shake = 0.8
	play_sound("boss_hit")
	floater("SEGEL KENA! -25", Vector2(360, boss_base_y - 150.0),
		Color(1, 0.85, 0.4))
	if boss_hp <= 0.0:
		boss_hp = 0.0
		pose_boss()
		finish_stage(true, "")
		return
	if boss_hp <= 50.0 and boss_phase == 1:
		boss_phase = 2
		toast("Raja Iblis murka! Fase 2: bola api lebih rapat!", 3.4)
		play_sound("horn")
	else:
		toast("Segel mengenai inti! HP Raja Iblis %d%%" % int(boss_hp), 3.0)
	pose_boss()
	_update_hud()


func compute_stars() -> int:
	if stage["world"] == "boss":
		return 3 if condition >= 70 else (2 if condition >= 40 else 1)
	# Bintang-3 feasible tapi menantang: satu tabrakan ringan (goblin 16)
	# masih lolos di 80%; dua tabrakan / paket rapuh kena sekali = gagal.
	if condition >= 80.0 and time_left >= 5.0:
		return 3
	if condition >= 55.0:
		return 2
	return 1


func finish_stage(success: bool, reason: String) -> void:
	if finished:
		return
	finished = true
	if engine_player.playing:
		engine_player.stop()
	var reward := 0
	var xp_gain := 0
	var stars := 0
	var level_before := level()
	var first_clear := false
	if success:
		stars = compute_stars()
		var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
		reward = int(round(float(stage["reward"]) * float(ptype["reward_mult"])))
		reward += coins_collected + near_misses
		if str(stage["event"]) == "cod" and cod_coins < 3:
			reward = int(reward * 0.7)
		if is_daily:
			var today := Time.get_date_string_from_system()
			if str(data.get("daily_done_date", "")) != today:
				reward += 100
				xp_gain = int(stage["xp"])
				data["daily_done_date"] = today
				result_note = "Bonus order harian hari ini sudah diklaim."
			else:
				# Anti-farm: replay hari yang sama tanpa koin/reward/XP.
				reward = 0
				xp_gain = 0
				result_note = "Bonus harian sudah diambil hari ini.\nMain lagi untuk latihan — tanpa koin/XP.\nBesok ada order baru."
		else:
			var sid := int(stage["id"])
			var prev_stars: Dictionary = data.get("stars", {})
			first_clear = int(prev_stars.get(str(sid), 0)) == 0
			if stars > int(prev_stars.get(str(sid), 0)):
				prev_stars[str(sid)] = stars
				data["stars"] = prev_stars
			if sid >= int(data.get("unlocked_stage", 1)) and sid < 20:
				data["unlocked_stage"] = sid + 1
			xp_gain = int(stage["xp"]) if first_clear else int(int(stage["xp"]) * 0.3)
			if sid == 20:
				data["boss_beaten"] = true
		data["coins"] = int(data.get("coins", 0)) + reward
		data["xp"] = int(data.get("xp", 0)) + xp_gain
		data["total_deliveries"] = int(data.get("total_deliveries", 0)) + 1
		play_sound("success")
	else:
		play_sound("fail")
	save_game()
	var level_after := level()
	# Beat cerita: selesai stage 3 pertama kali -> tertembak -> isekai Lv.0
	if success and not is_daily and int(stage["id"]) == 3 \
			and not bool(data.get("isekai_started", false)):
		_show_result(success, reason, stars, reward, xp_gain, level_before, level_after,
			func() -> void: start_story("shot"))
		return
	if success and not is_daily and int(stage["id"]) == 20 and first_clear:
		_show_result(success, reason, stars, reward, xp_gain, level_before, level_after,
			func() -> void: start_story("ending"))
		return
	_show_result(success, reason, stars, reward, xp_gain, level_before, level_after, Callable())


func _show_result(success: bool, reason: String, stars: int, reward: int,
		xp_gain: int, level_before: int, level_after: int, next_cb: Callable) -> void:
	screen = "result"
	var world := str(stage["world"])
	clear_screen()
	queue_redraw()
	# Panel hasil padding siklus 2: semua label inset >=28 horiz dari
	# border; baris ringkasan dipadatkan agar kasus terburuk (naik level
	# + skill baru + COD + nyaris + catatan bonus) tidak menempel border.
	panel(Rect2(56, 168, 608, 756), C_PAPER)
	if success:
		label("PAKET SAMPAI!" if world != "boss" else "RAJA IBLIS KALAH!",
			Vector2(84, 198), Vector2(552, 64), 44, C_GREEN)
		for i in 3:
			var st := ui_sprite("star", Vector2(270 + i * 90, 330), Vector2(76, 76))
			if i >= stars:
				st.modulate = Color(0.75, 0.72, 0.68, 0.45)
		label(str(stage["outro"]), Vector2(96, 386), Vector2(528, 100), 26, C_INK)
		var lines := "Koin +%d  •  Kondisi %d%%" % [reward, int(condition)]
		if world != "boss":
			lines += "  •  Sisa %d dtk" % int(ceil(time_left))
		lines += "\n"
		if xp_gain > 0:
			lines += "XP +%d  (Lv.%d)\n" % [xp_gain, level_after]
		if level_after > level_before:
			lines += "NAIK LEVEL! Lv.%d → Lv.%d\n" % [level_before, level_after]
			for key in GameData.SKILLS.keys():
				if int(GameData.SKILLS[key]["level"]) == level_after:
					# desc skill diajarkan prompt saat tombol pertama muncul;
					# di panel hasil cukup nama agar blok teks tidak overflow
					lines += "Skill baru: %s\n" % GameData.SKILLS[key]["label"]
		var extras: Array = []
		if near_misses > 0:
			extras.append("Nyaris x%d (+%d koin)" % [near_misses, near_misses])
		if str(stage["event"]) == "cod":
			extras.append("COD %d/3%s" % [cod_coins,
				"" if cod_coins >= 3 else " (dipotong)"])
		if not extras.is_empty():
			lines += "  •  ".join(extras) + "\n"
		label(lines, Vector2(96, 494), Vector2(528, 184), 25, C_INK)
		if result_note != "":
			label(result_note, Vector2(96, 684), Vector2(528, 92), 21, C_BROWN)
	else:
		label("GAGAL", Vector2(84, 210), Vector2(552, 66), 48, C_RED_D)
		label(reason, Vector2(96, 330), Vector2(528, 120), 29, C_INK)
		label("Tidak apa-apa. Kurir juga manusia.\nCoba lagi, lajurnya dihafal pelan-pelan.",
			Vector2(96, 486), Vector2(528, 110), 26, Color(0.35, 0.32, 0.3))
	var total_stars := 0
	for k in (data.get("stars", {}) as Dictionary).keys():
		total_stars += int((data["stars"] as Dictionary)[k])
	label("Bintang %d/60  •  Antar selesai %d  •  Lv.%d" % [total_stars,
		int(data.get("total_deliveries", 0)), level()],
		Vector2(96, 790), Vector2(528, 40), 24, Color(0.35, 0.32, 0.3))
	ui_sprite("heri_motor" if world == "real" else "heri_porter",
		Vector2(360, 864), Vector2(56, 75))
	var y := 952.0
	if next_cb.is_valid():
		button("▶ Lanjut Cerita", Rect2(140, y, 440, 84), next_cb, C_PURPLE, 36)
		y += 100
	elif success and not is_daily and int(stage["id"]) < 20:
		var nid := int(stage["id"]) + 1
		button("▶ Stage %d" % nid, Rect2(140, y, 440, 84),
			func() -> void: start_stage(nid), C_GREEN, 36)
		y += 100
	button("↻ Ulangi", Rect2(90, y, 250, 76), func() -> void:
		if is_daily:
			start_daily()
		else:
			start_stage(int(stage["id"])), C_BLUE, 32)
	button("Menu", Rect2(380, y, 250, 76), show_menu, C_BROWN, 32)


# --------------------------------------------------------------------- story

const STORY := {
	"shot": [
		"Order terakhir sore itu selesai. Heri berhenti di tepi gang, menutup aplikasi, dan bersiap pulang. Merpati berjejer di kabel, kota berjalan seperti biasa.",
		"Titik merah kecil muncul di paketnya... naik ke dada, bergetar, menyapu tak menentu, lalu berhenti di jidatnya.\n\nHeri menyipit. Silau apa ini?",
		"DOR!",
		"Burung-burung beterbangan dari kabel. Sebuah paket berguling di aspal. Suara kota terdengar makin jauh...",
		"Lalu gelap berubah jadi cahaya asing yang hangat.",
	],
	"isekai": [
		"Heri terbangun di padang rumput. Langitnya punya dua bulan. Motornya tidak ada. HP-nya tidak ada.",
		"Sebuah papan status melayang di depannya. Heri membacanya dua kali, berharap salah baca.",
		"\"Lv.0? Serius? Di dunia nyata aku kurir berpengalaman...\"\n\nTapi di dunia ini, dia mulai lagi dari nol.",
		"Dari kejauhan terdengar gosip desa: Raja Iblis sedang mengumpulkan upeti dari semua desa.\n\nPerjalanan porter Lv.0 dimulai.",
	],
	"ending": [
		"Segel terakhir meledak di inti Raja Iblis. Istana bergetar, lalu sunyi.",
		"Upeti desa-desa dikembalikan. Jalan antar desa aman lagi, dan paket bisa lewat tanpa pungutan.",
		"Dari kurir motor di gang sempit, tertembak di sore yang biasa saja, bangun sebagai porter Lv.0...\n\n...sampai mengantar paket terakhir ke Raja Iblis.",
		"TAMAT — terima kasih sudah mengantar bersama Heri!\n\nOrder Harian dan mode bebas (ulang stage) sekarang terbuka.",
	],
}


func start_story(id: String) -> void:
	story_id = id
	story_step = 0
	screen = "story"
	_show_story_step()
	if id == "isekai":
		play_sound("portal")
	elif id == "ending":
		play_sound("success")


func _show_story_step() -> void:
	story_timer = 0.0
	clear_screen()
	queue_redraw()
	var pages: Array = STORY[story_id]
	if story_id == "isekai" and story_step == 1:
		idle_rigs.append(make_rig("heri_porter", Vector2(118, 470), 0.92, true))
		panel(Rect2(232, 300, 436, 330), Color(0.08, 0.1, 0.2, 0.92))
		label("STATUS", Vector2(264, 320), Vector2(372, 48), 34, Color(0.7, 0.9, 1))
		label("HERI — PORTER\nLevel: 0\nSkill: -\nKapasitas: 10 kg\nStamina: 100",
			Vector2(260, 380), Vector2(380, 218), 32, C_CREAM)
	elif story_id == "shot" and story_step == 2:
		pass  # CUT TO BLACK: hanya suara tembakan offscreen
	elif story_id == "shot" and story_step == 3:
		# burung beterbangan + paket di aspal; tubuh tidak ditampilkan
		var pkg := sprite("package_reguler", Vector2(360, 700), 1.15)
		pkg.rotation = 0.5
		for i in 6:
			var bx := 90.0 + i * 105.0
			var bird := Sprite2D.new()
			bird.texture = textures["pigeon_fly"]
			bird.position = Vector2(bx, 300.0 - float(i % 3) * 46.0)
			bird.scale = Vector2.ONE * 0.98
			bird.flip_h = bx < 360.0
			fx_layer.add_child(bird)
			bird_nodes.append({"node": bird, "x0": bx,
				"y0": bird.position.y, "dir": -1.0 if bx < 360.0 else 1.0,
				"spd": 90.0 + float(i) * 22.0})
	elif story_id == "shot" and story_step == 4:
		fade_rect = ColorRect.new()
		fade_rect.position = Vector2.ZERO
		fade_rect.size = Vector2(W, H)
		fade_rect.color = Color(1, 0.98, 0.92, 0.0)
		fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(fade_rect)
	elif story_id == "ending":
		idle_rigs.append(make_rig("heri_porter", Vector2(250, 430), 0.98, true))
		sprite("seal_package", Vector2(470, 470), 1.1)
	elif story_id == "isekai":
		idle_rigs.append(make_rig("heri_porter", Vector2(360, 438), 1.0, true))
	else:
		# shot langkah 0-1: Heri berhenti, merpati di kabel
		idle_rigs.append(make_rig("heri_motor", Vector2(360, 468), 1.08))
		for px in [110.0, 185.0, 545.0, 620.0]:
			var pg := sprite("pigeon", Vector2(px, 192.0), 0.78)
			pg.flip_h = px > 360.0
		if story_id == "shot" and story_step == 1:
			laser_node = Sprite2D.new()
			laser_node.texture = textures["laser_dot"]
			laser_node.position = Vector2(360, 545)
			laser_node.scale = Vector2.ONE * 0.8
			fx_layer.add_child(laser_node)
	panel(Rect2(52, 786, 616, 292), Color(0.08, 0.07, 0.1, 0.9))
	label(str(pages[story_step]), Vector2(88, 814), Vector2(544, 236), 28, C_CREAM)
	var last := story_step >= pages.size() - 1
	story_button = button("Selesai ▶" if last else "Lanjut ▶", Rect2(210, 1130, 300, 80),
		_advance_story, C_PURPLE if story_id != "shot" else C_RED_D, 34)
	if story_id == "shot" and story_step == 1:
		story_button.disabled = true
		story_button.text = "Tunggu…"


func _update_shot_cutscene() -> void:
	if story_step == 1 and laser_node:
		# Laser TIDAK stabil: menyapu dari paket/dada naik ke jidat sambil
		# bergetar — menjaga misteri salah sasaran, bukan bidikan mantap.
		var t := story_timer
		var rise := clampf(t / 1.25, 0.0, 1.0)
		rise = rise * rise * (3.0 - 2.0 * rise)
		var jitter_x := (sin(t * 23.0) * 4.0 + sin(t * 7.3) * 6.0) * (1.0 - rise * 0.75)
		var jitter_y := sin(t * 19.0) * 4.0 * (1.0 - rise * 0.7)
		laser_node.position = Vector2(360.0 + jitter_x,
			lerpf(545.0, 364.0, rise) + jitter_y)
		laser_node.scale = Vector2.ONE * (0.58 + 0.10 * sin(t * 31.0))
	elif story_step == 3:
		for b in bird_nodes:
			var n := b["node"] as Sprite2D
			n.position.x = float(b["x0"]) + float(b["dir"]) * float(b["spd"]) * story_timer
			n.position.y = float(b["y0"]) - 150.0 * story_timer \
				+ sin(story_timer * 9.0 + float(b["x0"])) * 9.0
			n.rotation = float(b["dir"]) * -0.18
	elif story_step == 4 and fade_rect:
		fade_rect.color.a = clampf(story_timer / 1.25, 0.0, 1.0) * 0.96


func _advance_story() -> void:
	var pages: Array = STORY[story_id]
	story_step += 1
	if story_step < pages.size():
		if story_id == "shot" and story_step == 2:
			play_sound("shot")
		_show_story_step()
		return
	if story_id == "shot":
		# Transisi: reset ke Lv.0 secara eksplisit.
		data["xp"] = 0
		data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
		data["isekai_started"] = true
		if int(data.get("unlocked_stage", 1)) < 4:
			data["unlocked_stage"] = 4
		save_game()
		start_story("isekai")
	elif story_id == "isekai":
		start_stage(4)
	else:
		show_menu()


# --------------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	if screen != "game" or paused or finished:
		return
	if event is InputEventScreenDrag and swipe_active:
		var drag := event as InputEventScreenDrag
		var ddx := drag.position.x - swipe_start.x
		if absf(ddx) > 42.0:
			move_lane(1 if ddx > 0 else -1)
			swipe_start = drag.position
			swipe_moved = true
	elif event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			swipe_start = t.position
			swipe_active = true
			swipe_moved = false
		elif swipe_active:
			swipe_active = false
			var dx := t.position.x - swipe_start.x
			if swipe_moved:
				pass
			elif absf(dx) > 42.0:
				move_lane(1 if dx > 0 else -1)
			elif t.position.y < 880.0:
				if t.position.x < W * 0.4:
					move_lane(-1)
				elif t.position.x > W * 0.6:
					move_lane(1)
	elif event is InputEventMouseMotion and swipe_active and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var mm := event as InputEventMouseMotion
		var mdx := mm.position.x - swipe_start.x
		if absf(mdx) > 42.0:
			move_lane(1 if mdx > 0 else -1)
			swipe_start = mm.position
			swipe_moved = true
	elif event is InputEventMouseButton:
		var m := event as InputEventMouseButton
		if m.button_index == MOUSE_BUTTON_LEFT:
			if m.pressed:
				swipe_start = m.position
				swipe_active = true
				swipe_moved = false
			elif swipe_active:
				swipe_active = false
				var dx := m.position.x - swipe_start.x
				if swipe_moved:
					pass
				elif absf(dx) > 42.0:
					move_lane(1 if dx > 0 else -1)
				elif m.position.y < 880.0:
					if m.position.x < W * 0.4:
						move_lane(-1)
					elif m.position.x > W * 0.6:
						move_lane(1)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k := (event as InputEventKey).keycode
	if screen == "game":
		match k:
			KEY_LEFT, KEY_A:
				move_lane(-1)
			KEY_RIGHT, KEY_D:
				move_lane(1)
			KEY_SPACE, KEY_W, KEY_UP:
				if stage["world"] == "boss":
					throw_seal()
				else:
					use_dash()
			KEY_S, KEY_DOWN:
				use_shield()
			KEY_E:
				use_throw()
			KEY_ESCAPE, KEY_P:
				if paused:
					resume_game()
				else:
					show_pause()


# ---------------------------------------------------------------------- draw

func _draw() -> void:
	var world := "real"
	if screen == "game" or screen == "result":
		world = str(stage.get("world", "real"))
	elif screen == "story":
		world = "boss" if story_id == "ending" else ("isekai" if story_id == "isekai" else "real")
	elif bool(data.get("isekai_started", false)):
		world = "isekai"
	if screen == "story" and story_id == "shot" and story_step == 2:
		draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.02, 0.04))
		return
	if screen == "story" and story_id == "shot" and story_step in [0, 1, 3]:
		_draw_real_bg()
		_draw_road("real")
		# kabel listrik melintang dengan lengkung
		for wy in [196.0, 226.0]:
			var pts := PackedVector2Array()
			for i in 25:
				var x := float(i) / 24.0 * W
				pts.append(Vector2(x, wy + sin(float(i) / 24.0 * PI) * 16.0))
			draw_polyline(pts, Color(0.16, 0.15, 0.18, 0.85), 4.0)
		return
	match world:
		"real":
			_draw_real_bg()
		"isekai":
			_draw_isekai_bg()
		"boss":
			_draw_boss_bg()
	if screen == "game":
		_draw_road(world)
		# bayangan kontak agar sprite menempel di tanah
		for o in obstacles:
			var on := o["node"] as Sprite2D
			if is_instance_valid(on):
				draw_set_transform(on.position + Vector2(0, float(o["half_h"]) * 0.82), 0, Vector2(1, 0.32))
				draw_circle(Vector2.ZERO, 62, Color(0, 0, 0, 0.22))
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if player_node:
			draw_set_transform(player_node.position + Vector2(0, 108), 0, Vector2(1, 0.32))
			draw_circle(Vector2.ZERO, 66, Color(0, 0, 0, 0.28))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if boss_node:
			draw_set_transform(boss_node.position + Vector2(0, 168), 0, Vector2(1, 0.30))
			draw_circle(Vector2.ZERO, 120, Color(0, 0, 0, 0.35))
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if world == "boss" and boss_node:
			var core_pos := boss_node.position + Vector2(0, 8)
			var tele := boss_telegraph()
			if tele > 0.0:
				# telegraph serangan: ring oranye membesar + tanda seru
				draw_arc(core_pos, 58.0 + tele * 34.0, 0, TAU, 48,
					Color(1, 0.45, 0.15, 0.35 + tele * 0.55), 7.0)
				draw_string(get_theme_default_font(),
					boss_node.position + Vector2(138, -118), "!",
					HORIZONTAL_ALIGNMENT_LEFT, -1, 64, Color(1, 0.55, 0.2))
			if core_open:
				var r := 52.0 + sin(time_alive * 10.0) * 9.0
				draw_arc(core_pos, r, 0, TAU, 48, Color(1, 0.85, 0.3), 8.0)
				draw_arc(core_pos, r + 16.0, 0, TAU, 48, Color(1, 0.6, 0.2, 0.65), 5.0)
			else:
				draw_arc(core_pos, 44.0, 0, TAU, 48, Color(0.65, 0.6, 0.7, 0.8), 5.0)
		if str(stage.get("event", "")) == "rain":
			_draw_rain()
		if str(stage.get("event", "")) == "gate":
			var gx: float = LANES[gate_lane]
			draw_rect(Rect2(gx - 74, 0, 148, H), Color(0.3, 0.95, 0.45, 0.13))
			draw_line(Vector2(gx - 74, 0), Vector2(gx - 74, H), Color(0.3, 0.95, 0.45, 0.6), 4)
			draw_line(Vector2(gx + 74, 0), Vector2(gx + 74, H), Color(0.3, 0.95, 0.45, 0.6), 4)


func _draw_real_bg() -> void:
	# langit sore + siluet kota
	for i in 16:
		var t := float(i) / 16.0
		draw_rect(Rect2(0, t * 420, W, 28),
			Color(0.98, 0.62, 0.38).lerp(Color(0.45, 0.55, 0.85), t))
	draw_circle(Vector2(596, 150), 54, Color(1, 0.9, 0.65))
	var rngb := RandomNumberGenerator.new()
	rngb.seed = 42
	for i in 9:
		var bw := rngb.randf_range(60, 110)
		var bh := rngb.randf_range(120, 300)
		var x := i * 82.0 - 10
		draw_rect(Rect2(x, 430 - bh, bw, bh + 850), Color(0.32, 0.30, 0.42, 0.55))
	draw_rect(Rect2(0, 430, W, H - 430), Color(0.42, 0.44, 0.40))


func _draw_isekai_bg() -> void:
	for i in 16:
		var t := float(i) / 16.0
		draw_rect(Rect2(0, t * 420, W, 28),
			Color(0.55, 0.85, 0.95).lerp(Color(0.30, 0.55, 0.85), t))
	draw_circle(Vector2(650, 84), 27, Color(1, 0.97, 0.85))
	draw_circle(Vector2(62, 58), 15, Color(0.95, 0.95, 1, 0.9))  # bulan kedua
	# gunung + padang
	draw_colored_polygon(PackedVector2Array([Vector2(-40, 440), Vector2(180, 210),
		Vector2(400, 440)]), Color(0.36, 0.52, 0.55))
	draw_colored_polygon(PackedVector2Array([Vector2(300, 440), Vector2(540, 240),
		Vector2(780, 440)]), Color(0.30, 0.48, 0.50))
	draw_rect(Rect2(0, 430, W, H - 430), Color(0.38, 0.62, 0.36))


func _draw_boss_bg() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.10, 0.06, 0.16))
	for i in 12:
		var t := float(i) / 12.0
		draw_rect(Rect2(0, t * 520, W, 46),
			Color(0.28, 0.10, 0.34).lerp(Color(0.10, 0.06, 0.16), t))
	draw_circle(Vector2(360, 300), 250, Color(0.55, 0.20, 0.65, 0.20))
	# pilar istana
	for x in [36.0, 636.0]:
		draw_rect(Rect2(x, 120, 48, 1000), Color(0.20, 0.16, 0.30))
		draw_rect(Rect2(x - 8, 96, 64, 36), Color(0.83, 0.63, 0.25))
		draw_circle(Vector2(x + 24, 210), 15, Color(1, 0.62, 0.25))
		draw_circle(Vector2(x + 24, 210), 8, Color(1, 0.88, 0.5))
	draw_rect(Rect2(0, 1080, W, 200), Color(0.16, 0.11, 0.24))


func _draw_road(world: String) -> void:
	if world == "boss":
		# lantai arena 3 lajur
		draw_rect(Rect2(ROAD_L, 560, ROAD_R - ROAD_L, H - 560), Color(0.24, 0.18, 0.34))
		for lx in [270.0, 450.0]:
			var y := fmod(scroll_offset, 90.0) - 90.0
			while y < H:
				draw_rect(Rect2(lx - 4, y + 560, 8, 48), Color(0.85, 0.65, 0.95, 0.55))
				y += 90.0
		return
	var road_color := Color(0.23, 0.23, 0.26) if world == "real" else Color(0.55, 0.44, 0.32)
	var edge_color := Color(0.92, 0.90, 0.84) if world == "real" else Color(0.72, 0.62, 0.46)
	# trotoar / bahu jalan
	draw_rect(Rect2(ROAD_L - 26, 0, 26, H), Color(0.62, 0.60, 0.56) if world == "real"
		else Color(0.44, 0.66, 0.38))
	draw_rect(Rect2(ROAD_R, 0, 26, H), Color(0.62, 0.60, 0.56) if world == "real"
		else Color(0.44, 0.66, 0.38))
	draw_rect(Rect2(ROAD_L, 0, ROAD_R - ROAD_L, H), road_color)
	draw_rect(Rect2(ROAD_L, 0, 7, H), edge_color)
	draw_rect(Rect2(ROAD_R - 7, 0, 7, H), edge_color)
	# marka lajur bergerak
	for lx in [270.0, 450.0]:
		var y := fmod(scroll_offset * 2.2, 120.0) - 120.0
		while y < H:
			if world == "real":
				draw_rect(Rect2(lx - 5, y, 10, 62), Color(0.95, 0.93, 0.85, 0.9))
			else:
				draw_set_transform(Vector2(lx, y + 30), 0, Vector2(1, 0.55))
				draw_circle(Vector2.ZERO, 17, Color(0.78, 0.68, 0.50, 0.85))
				draw_circle(Vector2(-4, -3), 11, Color(0.86, 0.76, 0.58, 0.85))
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			y += 120.0
	# bangunan / pohon di sisi jalan (deterministik per segmen)
	var seg := 190.0
	var base := int(scroll_offset * 2.2 / seg)
	for i in range(-1, 8):
		var idx := base + i
		var y := i * seg - fmod(scroll_offset * 2.2, seg)
		var r := RandomNumberGenerator.new()
		r.seed = idx * 7919 + (7 if world == "real" else 13)
		for side_x in [8.0, 652.0]:
			if world == "real":
				var cols := [Color(0.85, 0.62, 0.48), Color(0.62, 0.72, 0.85),
					Color(0.88, 0.80, 0.58), Color(0.72, 0.58, 0.72)]
				var c: Color = cols[r.randi_range(0, 3)]
				draw_rect(Rect2(side_x, y + 14, 60, 150), c)
				draw_colored_polygon(PackedVector2Array([
					Vector2(side_x - 4, y + 16), Vector2(side_x + 30, y - 16),
					Vector2(side_x + 64, y + 16)]), Color(0.45, 0.28, 0.22))
				for wy in [44.0, 84.0, 124.0]:
					draw_rect(Rect2(side_x + 10, y + wy, 16, 20), Color(1, 0.92, 0.66))
					draw_rect(Rect2(side_x + 36, y + wy, 16, 20), Color(0.75, 0.85, 0.95))
			else:
				if r.randf() < 0.62:
					draw_texture_rect(textures["tree"],
						Rect2(side_x - 26, y, 110, 140), false)
				else:
					draw_rect(Rect2(side_x, y + 60, 60, 90), Color(0.92, 0.86, 0.72))
					draw_colored_polygon(PackedVector2Array([
						Vector2(side_x - 6, y + 62), Vector2(side_x + 30, y + 22),
						Vector2(side_x + 66, y + 62)]), Color(0.62, 0.36, 0.24))


func _draw_rain() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.15, 0.22, 0.38, 0.20))
	var r := RandomNumberGenerator.new()
	r.seed = int(time_alive * 24.0)
	for i in 90:
		var x := r.randf_range(0, W)
		var y := r.randf_range(0, H)
		draw_line(Vector2(x, y), Vector2(x - 7, y + 30), Color(0.75, 0.88, 1, 0.55), 3)


# ---------------------------------------------------------------- screenshot

func _setup_screenshot(shot: String, out: String) -> void:
	freeze = true
	match shot:
		"menu":
			show_menu()
		"map":
			show_map()
		"real":
			start_stage(2)
			spawn_obstacle("car", 0)
			spawn_obstacle("hole", 1)
			spawn_obstacle("cone", 2)
			var real_ys := [520.0, 660.0, 800.0]
			for i in obstacles.size():
				obstacles[i]["y"] = real_ys[i]
				pose_obstacle(obstacles[i], 0.0)
			spawn_pickup("coin")
			pickups[0]["lane"] = 2
			pickups[0]["y"] = 620.0
			pose_pickup(pickups[0])
			anim_phase = 1.1
			pose_rig(player_rig, "run", anim_phase, 0.10)
		"transition":
			data["isekai_started"] = true
			start_story("isekai")
			story_step = 1
			_show_story_step()
		"laser":
			start_story("shot")
			story_step = 1
			_show_story_step()
			story_timer = 1.7
			_update_shot_cutscene()
		"birds":
			start_story("shot")
			story_step = 3
			_show_story_step()
			story_timer = 0.85
			_update_shot_cutscene()
		"isekai":
			data["xp"] = 900
			data["skill_taught"] = {"dash": true, "shield": true, "throw": true}
			start_stage(11)
			# Staging jujur: rintangan zigzag, selalu ada jalur bebas terbaca.
			spawn_obstacle("goblin", 2)
			spawn_obstacle("slime", 0)
			spawn_obstacle("trap", 1)
			var ise_ys := [500.0, 650.0, 790.0]
			for i in obstacles.size():
				obstacles[i]["y"] = ise_ys[i]
				obstacles[i]["phase"] = 0.7 + float(i) * 1.3
				pose_obstacle(obstacles[i], 0.0)
			spawn_pickup("coin")
			pickups[0]["lane"] = 0
			pickups[0]["y"] = 830.0
			pose_pickup(pickups[0])
			anim_phase = 2.2
			pose_rig(player_rig, "run", anim_phase, -0.12)
		"boss":
			data["xp"] = 1400
			data["skill_taught"] = {"dash": true, "shield": true, "throw": true}
			data["unlocked_stage"] = 20
			start_stage(20)
			carrying_seal = true
			core_open = true
			boss_cycle = 12.0
			boss_hp = 75.0
			spawn_obstacle("fireball", 0)
			spawn_obstacle("fireball", 2)
			obstacles[0]["y"] = 660.0
			obstacles[1]["y"] = 810.0
			for o in obstacles:
				pose_obstacle(o, 0.0)
			if skill_buttons.has("seal"):
				skill_buttons["seal"].visible = true
			if core_ring:
				core_ring.visible = true
				core_ring.position = boss_node.position + Vector2(0, 8)
			prompt_timer = 0.0
			if hud_prompt:
				hud_prompt.visible = false
				(hud_prompt.get_meta("bg") as Control).visible = false
			toast("Inti terbuka! Lempar paket segel sekarang!", 4.0, true)
			anim_phase = 0.8
			pose_rig(player_rig, "run", anim_phase, 0.08)
			pose_boss()
			_update_hud()
		"result":
			data["xp"] = 480
			stage = GameData.stage_by_id(8)
			is_daily = false
			condition = 86.0
			time_left = 24.0
			coins_collected = 9
			finished = false
			finish_stage(true, "")
		"how":
			show_how()
		"shop":
			data["coins"] = 620
			show_shop()
		_:
			if shot.begins_with("animheri"):
				var idx := int(shot.trim_prefix("animheri"))
				data["xp"] = 900
				data["skill_taught"] = {"dash": true, "shield": true, "throw": true}
				start_stage(11)
				spawn_obstacle("slime", 0)
				obstacles[0]["y"] = 620.0
				pose_obstacle(obstacles[0], 0.0)
				anim_phase = float(idx) * TAU / 6.0
				pose_rig(player_rig, "run", anim_phase,
					sin(anim_phase) * 0.14)
				toast_timer = 0.0
				if hud_toast:
					hud_toast.visible = false
				if hud_toast_bg:
					hud_toast_bg.visible = false
			elif shot.begins_with("animboss"):
				var idx2 := int(shot.trim_prefix("animboss"))
				data["xp"] = 1400
				data["skill_taught"] = {"dash": true, "shield": true, "throw": true}
				data["unlocked_stage"] = 20
				start_stage(20)
				time_alive = float(idx2) * 0.45
				if idx2 == 4:
					spawn_timer = 0.12  # telegraph serangan
				elif idx2 == 5:
					boss_hit_react = 0.85  # reaksi kena segel
					boss_flash = 0.3
				pose_boss()
				anim_phase = float(idx2) * TAU / 6.0
				pose_rig(player_rig, "run", anim_phase)
				prompt_timer = 0.0
				if hud_prompt:
					hud_prompt.visible = false
					(hud_prompt.get_meta("bg") as Control).visible = false
				toast_timer = 0.0
				if hud_toast:
					hud_toast.visible = false
				if hud_toast_bg:
					hud_toast_bg.visible = false
			else:
				show_menu()
	_capture(out)


func _capture(out: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if out != "":
		img.save_png(out)
		print("SCREENSHOT-SAVED ", out, " ", img.get_size())
	get_tree().quit()
