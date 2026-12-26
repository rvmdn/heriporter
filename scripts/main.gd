extends Control

## Heri Porter: Antar Paket! — MVP Play Store.
## Arc: tutorial dunia nyata (1-3) -> tertembak (non-grafis) -> isekai Lv.0
## (4-19) -> boss Raja Iblis (20). Semua UI dibangun dari kode agar satu
## scene cukup dan mudah diuji otomatis.
## v0.7.0: skill tree hybrid + draft 1-dari-3 + EXP menghindar +
## serigala/bandit (docs/SKILL-TREE.md). Heri hanya skill kabur porter.
## v0.8.0: skala karakter chart relatif Heri=1,0 + perspektif jarak +
## style premium golden-hour (parallax/rune/partikel/UI kayu-emas),
## aset assets/bg_v8 + assets/ui_v8 bila ada, fallback v6/v7 prosedural.
## v0.10.0: bos kecil tiap 5 stage (5 Slime Besar, 15 Penyihir Liar;
## pola dash/menghindar, TIDAK menutup penuh, tanpa wajib teleport),
## bos besar tiap 10 stage (10 Golem 2,6x menghadang 3 track, lewat
## hanya via blink/teleport 3 fase, pinjaman segel gerbang bila node
## belum dimiliki; 20 Raja Iblis pola bertahan + meter Dimensional
## Teleport + ending hybrid portal pasukan -> gunung menindih).
## Stage biasa: Heri AUTO-MAJU (kamera tetap, dunia/lajur berjalan
## secepat pendekatan lawan), lawan diam di tempat tertarik mendekat
## + membesar perspektif; animasi lawan idle/telegraph/serangan saat
## Heri mendekat, bukan lari mengejar. Heri tidak menyerang.

const W := 720.0
const H := 1280.0
const LANES := [180.0, 360.0, 540.0]
const PLAYER_Y := 952.0
const ROAD_L := 84.0
const ROAD_R := 636.0

# --- SKALA KARAKTER v0.8.0 (keputusan pengguna, wajib) ---
# Tinggi tampil = tinggi KONTEN alpha frame acuan (bukan canvas) saat
# sejajar jarak dengan Heri (perspektif faktor 1,0 di PLAYER_Y).
# HERI_H 164px: cukup terbaca di 720x1280 dan membuat golem 2,6x
# (426px) + Raja Iblis 2,2x (361px) muat layar; Heri lama 243px akan
# memaksa golem 632px menutup jalan. Semua tinggi diturunkan dari chart:
# slime 74, goblin 107, serigala 115, bandit/penyihir 156,
# kesatria hitam/pengawal 189, golem 426, Raja Iblis 361.
const HERI_H := 164.0
const SCALE_CHART := {"heri": 1.0, "slime": 0.45, "goblin": 0.65,
	"wolf": 0.7, "bandit": 0.95, "wizard": 0.95, "guard": 1.15,
	"golem": 2.6, "demon_king": 2.2}
# Tinggi konten alpha terukur (PIL getbbox) frame acuan tiap aktor;
# skala sprite = HERI_H * rasio / CONTENT_H, faktor SAMA kedua frame
# agar langkah/squash antarframe tetap terbaca sebagai animasi.
const CONTENT_H := {"boss": 768.0, "slime_0": 340.0,
	"goblin_0": 384.0, "wolf_0": 364.0, "bandit_0": 376.0,
	"golem_0": 344.0, "mage_0": 339.0, "guard_0": 398.0,
	"knife": 398.0}
const ENEMY_FRAME0 := {"slime": "slime_0", "goblin": "goblin_0",
	"wolf": "wolf_0", "bandit": "bandit_0", "wizard": "mage_0",
	"guard": "guard_0", "golem": "golem_0"}


func display_h(kind: String) -> float:
	# Tinggi tampil konten pada faktor perspektif 1,0 (sejajar Heri).
	return HERI_H * float(SCALE_CHART.get(kind, 1.0))


func perspective_factor(y: float) -> float:
	# Musuh/obstacle makin jauh (y kecil) makin kecil halus; lantai
	# 0,68 di titik spawn atas (dinaikkan dari 0,55 pada siklus 2:
	# pengawal/penyihir/bandit terbaca jauh lebih kecil dari chart
	# 1,15/0,95 saat mendekat), 1,0 sejajar Heri, maks 1,12 lewat
	# bawah layar. Monoton naik terhadap y; chart tidak berubah.
	return clampf(0.68 + 0.32 * (y + 180.0) / (PLAYER_Y + 180.0),
		0.62, 1.12)


func hitbox_half_w() -> float:
	# Setengah lebar hitbox lateral: 86px (74 badan_licin), jauh di
	# bawah setengah lebar sprite golem (~246px) dan di bawah jarak
	# antar lajur 180px, jadi lajur sebelah selalu celah hindar nyata.
	return collision_lateral()

# Skill gerak dua tahap dari skill tree: node Dash Porter berevolusi
# menjadi node Teleportasi (Lv. min 5, prasyarat Dash saja). Angka
# teleport: blink dasar 300px, diperpanjang maks 460px agar benar-benar
# mendarat di belakang rintangan terdekat di lajur yang sama. Biaya
# dasar 40 stamina + cooldown 4 dtk (dimodifikasi node portal_hemat);
# kebal dasar 0,35 dtk (jejak_portal: 0,50).
const DASH_STAMINA := 35.0
const DASH_TIME := 0.65
const TELEPORT_STAMINA := 40.0
const TELEPORT_CD := 4.0
const TELEPORT_PX := 300.0
const TELEPORT_MAX_PX := 460.0
const TELEPORT_INVULN := 0.35

const C_INK := Color(0.13, 0.11, 0.11)
# QC v0.9 s1: satu palet teal/amber/ungu/emas tua/krem di semua layar.
# Nama konstanta lama dipertahankan (semantik tombol/status), nilainya
# dipetakan ke palet: "red" = amber-oranye, "green" = teal, "blue" = ungu.
const C_RED := Color(0.80, 0.44, 0.15)
const C_RED_D := Color(0.52, 0.28, 0.09)
const C_CREAM := Color(0.97, 0.93, 0.85)
const C_PAPER := Color(0.99, 0.97, 0.92)
const C_BROWN := Color(0.43, 0.28, 0.17)
const C_GOLD := Color(0.83, 0.63, 0.25)
const C_GREEN := Color(0.08, 0.50, 0.48)
const C_BLUE := Color(0.36, 0.24, 0.58)
const C_PURPLE := Color(0.34, 0.18, 0.46)
const C_TEAL_D := Color(0.05, 0.32, 0.34)
const C_TEAL_L := Color(0.16, 0.74, 0.68)
const C_AMBER := Color(0.88, 0.50, 0.16)
const C_UNGU_L := Color(0.66, 0.50, 0.95)
# Palet premium v0.8: kayu gelap + emas + teal/oranye/ungu golden hour.
const C_WOOD := Color(0.16, 0.10, 0.07)
const C_WOOD_L := Color(0.30, 0.19, 0.11)
const C_GOLD_L := Color(1.0, 0.85, 0.45)
const C_TEAL := Color(0.10, 0.45, 0.45)

var save_path := SaveManager.DEFAULT_PATH
var data: Dictionary = {}
var rng := RandomNumberGenerator.new()

var sprite_layer: Node2D
var cutscene_layer: Node2D  # pasukan/gunung cutscene di atas sprite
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
var music_players: Array[AudioStreamPlayer] = []
var music_state := ""
var music_fade := 1.0  # 0..1 progres crossfade ke player aktif
var music_active := 0
var music_streams := {}  # cache stream loop per track (tanpa duplikasi)
var textures := {}
var textures_v5 := {}
var v5_missing: Array = []
var textures_v6 := {}
var v6_missing: Array = []
var textures_v7 := {}
var v7_missing: Array = []
var textures_v8 := {}  # bg_v8 + ui_v8 (opsional, fallback v6/prosedural)
var textures_parts := {}  # part skeleton v8 musuh/boss
var textures_canon := {}  # Heri canon berkacamata
var textures_ending := {}  # v0.11 gunung/pasukan/portal detail
var demon_nodes: Array = []  # sprite pasukan iblis latar boss
var part_meta := {}  # pivot/origin/center per rig dari parts.json
var particles_on := true  # kunang-kunang/daun; mati ikut mute (hemat)
var font_serif: Font  # Liberation Serif Bold lokal (OFL), judul fantasi
var skill_labels := {}
var sounds := {}

# Sprite v5 (assets/sprites_v5/): frame utuh menggantikan rig prosedural
# per bagian. Fallback per aktor ke rig v0.4.0 bila grupnya tidak lengkap.
const V5_NAMES := [
	"slime_0", "slime_1", "goblin_0", "goblin_1",
	"boss", "boss_p2", "boss_hit",
	"icon_bag", "icon_boot", "icon_cloak", "pigeon", "pigeon_fly"]
const V5_GROUPS := {
	"demon_king": ["boss", "boss_p2", "boss_hit"],
	"slime": ["slime_0", "slime_1"],
	"goblin": ["goblin_0", "goblin_1"],
}
# Sprite musuh v7 (assets/sprites_v7/): serigala + bandit 2 frame.
# Skala faktor SAMA untuk kedua frame (jangan normalisasi per frame:
# canvas frame berbeda ukuran), anchor bottom-center di pose_obstacle.
const V7_NAMES := ["wolf_0", "wolf_1", "bandit_0", "bandit_1"]
# Trio jenjang akhir + pisau: sprite v7 wajib ada (placeholder berlabel
# trio dihapus v0.8 atas temuan QC v0.7; tanpa file, fallback rig
# prosedural polos tanpa label). Skala dari SCALE_CHART/CONTENT_H.
const V7_OPTIONAL := ["golem_0", "golem_1", "mage_0", "mage_1",
	"guard_0", "guard_1", "knife"]
# Aset premium v8 (artis paralel): nama kandidat dimuat bila file ada;
# integrasi di _draw_*/UI memeriksa textures_v8 per nama dan jatuh ke
# aset v6/prosedural bila belum ada. _raw/contact sheet di-exclude.
const V8_BG_NAMES := ["isekai_far", "isekai_path_tile", "isekai_path_texture",
	"isekai_forest_edge_left", "isekai_forest_edge_right",
	"isekai_grass_tile", "real_far", "real_road_tile",
	"real_asphalt_texture", "real_edge_left", "real_edge_right",
	"boss_arena", "boss_arena_floor", "boss_wall_tile", "menu_bg",
	"rune_divider"]
const V8_UI_NAMES := ["hud_panel", "btn_pause", "btn_teleport",
	"btn_perisai", "btn_pengalih", "draft_card_frame", "node_owned",
	"node_available", "node_locked", "ribbon_blue", "ribbon_green",
	"ribbon_brown", "panel_parchment", "draft_card_green",
	"draft_card_brown", "btn_hex_glow", "banner_red"]
# v0.9 corak medieval SATU palet (teal/amber/ungu/emas tua/krem):
# aset ui_v9 nama sama menimpa ui_v8 + tile/panel/tombol bercorak.
const V9_UI_NAMES := ["tile_damask_teal", "tile_damask_ungu",
	"tile_tapestry_amber", "tile_perkamen_watermark", "tile_kayu_ukir",
	"panel_damask_teal", "panel_damask_ungu", "panel_kayu_ukir",
	"panel_perkamen", "btn_primary_teal", "btn_primary_ungu",
	"btn_primary_amber", "medallion_teal", "medallion_ungu",
	"medallion_amber", "divider_filigree", "corner_filigree",
	"frame_layar_kayu", "draft_card_teal", "draft_card_ungu",
	"draft_card_amber", "ribbon_teal", "ribbon_ungu", "ribbon_amber",
	"banner_amber", "btn_dash", "btn_dash_v11", "btn_teleport_loan",
	"icon_node_badan_licin",
	"icon_node_bayangan_paket", "icon_node_tak_terpegang"]
# Inti boss v5 berada di atas pusat sprite (dada), bukan +(0,8) rig lama.
const BOSS_CORE_OFF := Vector2(-13, -19)  # inti fraksi (.465,.45) canvas boss, skala v0.8

# Background/prop v6 (assets/bg_v6/, lihat docs/V6-ART-ASSETS.md).
# Fallback prosedural v0.5 tetap dipakai bila aset hilang.
const V6_NAMES := ["real_road_tile", "real_asphalt_tile", "real_building_0",
	"real_building_1", "real_building_2", "real_building_3", "real_tree_0",
	"real_lamp", "real_planter", "real_car_blue", "real_car_yellow",
	"real_car_white", "real_truck", "real_cone", "real_hole", "real_manhole",
	"isekai_path_tile", "isekai_grass_tile", "isekai_stone_tile", "isekai_far",
	"isekai_tree_0", "isekai_tree_1", "isekai_hut", "isekai_house",
	"isekai_rock", "isekai_mushroom", "isekai_lantern", "isekai_fence",
	"isekai_bush", "isekai_cart", "isekai_well", "isekai_signpost",
	"boss_arena_floor", "boss_gate", "boss_pillar", "boss_banner",
	"boss_brazier", "boss_crystal", "boss_crystal_cyan", "boss_lava_rock",
	"boss_pillar_broken", "boss_magic_ring", "boss_lava_floor_tile",
	"boss_wall_tile", "menu_bg", "golem_rock"]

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
var teleport_cd := 0.0
var teleport_timer := 0.0  # pose blink + efek portal aktif
var teleport_fx: Array = []  # cincin portal + partikel asal/tujuan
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
var perfect_dodges := 0
# --- EXP menghindar + draft (v0.7.0) ---
var route_dodge_exp := 0        # EXP menghindar terbayar rute ini
var route_exp_mult := 1.0       # first-clear 1,0 / replay 0,3 / daily replay 0
var route_first_clear := false
var route_settled := true       # EXP rute sudah dikomit finish_stage
var xp_commit_floor := 0        # xp saat rute mulai / draft terakhir diambil
var dash_through_count := 0
var teleport_refund_ready := false
var slowmo_timer := 0.0
var slowmo_cd := 0.0
var reflex_cd := 0.0
var burst_timer := 0.0          # bayangan_paket: rute x1,25
var perfect_chain: Array = []   # timestamp perfect dodge (tak_terpegang)
var negation_ready := false
var negation_cd := 0.0
var exp_popup_amount := 0
var exp_popup_label := ""
var exp_popup_color := Color(1, 0.9, 0.45)
var exp_popup_timer := 0.0
var exp_display_frac := 0.0
var last_picked_node := ""
# draft overlay
var draft_open := false
var draft_return := "menu"      # game/result/menu/map
var draft_selected := ""
var draft_child_start := -1
var draft_lock_timer := 0.0
var resume_timer := 0.0
var resume_label: Label
var tree_return := "menu"
var tree_selected := ""
var last_result_success := false
var last_result_reason := ""
var last_result_stars := 0
var last_result_reward := 0
var last_result_xp := 0
var last_result_level_before := 0
var last_result_next := Callable()
var event_fired := false
var gate_lane := 1
var finished := false
var toast_text := ""
var toast_timer := 0.0
var prompt_text := ""

# --- boss v0.10: pola bertahan + meter Dimensional Teleport ---
var boss_phase := 1            # 1: meter <50, 2: meter >=50 (rapat)
var dim_meter := 0.0           # 0..100; penuh -> cutscene ending
var boss_flash := 0.0
var boss_attack_timer := 0.0
var boss_attack_pose := 0.0
var boss_attack_kind := ""
var boss_attack_cycle := 0     # pola: api/sapuan/api/hujan berulang
var boss_attacks: Array = []   # sapuan + meteor bertelegraph aktif
var meteor_queue := 0
var meteor_timer := 0.0
var boss_cutscene := ""        # ""/portal/war/mountain
var boss_cutscene_t := 0.0
var cutscene_nodes: Array = [] # {node, from, to, delay}
var mountain_node: Node2D
var mountain_portal: Node2D
var elapsed := 0.0

# --- arena bos v0.10 (kecil 5/15, besar golem 10) ---
var midboss_active := false
var midboss_phase := 1         # fase lemparan 1..3 = teleport ke-1..3
var midboss_teleports := 0
var midboss_loan := false      # teleport pinjaman segel gerbang
var midboss_golem: Dictionary = {}
var midboss_rocks: Array = []  # batu jatuh bertelegraph
var midboss_throw_timer := 0.0
var midboss_double_timer := -1.0
var midboss_escape_t := -1.0   # >=0: animasi kabur teleport final
# arena bos 5/10/15 (sistem midboss digeneralisasi): kind slime/golem/
# wizard, done = lompatan/cast/teleport terlewati, needed = target.
var arena_kind := ""
var arena_done := 0
var arena_needed := 3
var arena_state := ""          # idle/telegraph/hop/charge/exhausted
var arena_state_t := 0.0
var arena_from_x := 360.0
var arena_target_lane := 1
var arena_threatened := false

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
var hud_exp_fg: ColorRect
var hud_exp_label: Label
var hud_exp_text: Label
var skill_buttons := {}
var bar_full_w := 356.0
var stamina_full_w := 356.0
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
	cutscene_layer = Node2D.new()
	cutscene_layer.z_index = 20  # di atas part boss (z lokal), di bawah fx/ui
	add_child(cutscene_layer)
	fx_layer = Node2D.new()
	fx_layer.z_index = 40  # portal/laser di atas part musuh (z 1..6)
	add_child(fx_layer)
	ui_layer = Control.new()
	ui_layer.z_index = 60  # HUD/popup EXP selalu di atas sprite musuh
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
		data["nodes_owned"] = ["dash_porter", "insting_kurir"]
		data["run_seed"] = 1234567
		_setup_screenshot(shot, out)
	else:
		data = SaveManager.load_data(save_path)
		particles_on = not bool(data.get("muted", false))
		if bool(data.get("_migrated", false)):
			data.erase("_migrated")
			save_game()  # kunci hasil migrasi v6->v7 sekali
		show_menu()


func _load_assets() -> void:
	var names := ["car_blue", "car_yellow", "car_white",
		"truck", "cone", "hole", "slime", "goblin", "magic_trap", "cart",
		"demon_king", "fireball", "flag", "tree", "coin", "star",
		"package_reguler", "package_mendesak", "package_rapuh",
		"pigeon", "pigeon_fly", "laser_dot", "boot", "cloak", "core_ring",
		# fallback boss prosedural (rig syal oranye lama dihapus total
		# siklus 2 v0.8: Heri hanya canon, tanpa jalur regresi diam-diam)
		"demon_body", "demon_arm_l", "demon_arm_r",
		"demon_head_p1", "demon_head_p2"]
	for n in names:
		textures[n] = load("res://assets/sprites/%s.png" % n)
	for n in V5_NAMES:
		# Tint golden+rim v8 (siluet identik) menggantikan sumber v5;
		# file v5 yang tergantikan di-exclude dari export (hemat APK).
		var path8s := "res://assets/sprites_v8/%s.png" % n
		var path := "res://assets/sprites_v5/%s.png" % n
		if ResourceLoader.exists(path8s):
			textures_v5[n] = load(path8s)
		elif ResourceLoader.exists(path):
			textures_v5[n] = load(path)
		else:
			v5_missing.append(n)
	if not v5_missing.is_empty():
		push_warning("Sprite v5 hilang, fallback v0.4.0: " + ", ".join(v5_missing))
	for n in V6_NAMES:
		var path6 := "res://assets/bg_v6/%s.png" % n
		if ResourceLoader.exists(path6):
			textures_v6[n] = load(path6)
		else:
			v6_missing.append(n)
	if not v6_missing.is_empty():
		push_warning("Aset bg v6 hilang, fallback prosedural: " + ", ".join(v6_missing))
	for n in V7_NAMES:
		var path7 := "res://assets/sprites_v7/%s.png" % n
		var path7v8 := "res://assets/sprites_v8/%s.png" % n
		if ResourceLoader.exists(path7v8):
			textures_v7[n] = load(path7v8)
		elif ResourceLoader.exists(path7):
			textures_v7[n] = load(path7)
		else:
			v7_missing.append(n)
	if not v7_missing.is_empty():
		push_warning("Sprite v7 hilang, fallback prosedural: " + ", ".join(v7_missing))
	for n in V7_OPTIONAL:  # opsional: tanpa warning bila belum digambar
		var path7o := "res://assets/sprites_v7/%s.png" % n
		var path7ov8 := "res://assets/sprites_v8/%s.png" % n
		if ResourceLoader.exists(path7ov8):
			textures_v7[n] = load(path7ov8)
		elif ResourceLoader.exists(path7o):
			textures_v7[n] = load(path7o)
	for n in V8_BG_NAMES:
		var path8 := "res://assets/bg_v8/%s.png" % n
		if ResourceLoader.exists(path8) and not textures_v8.has(n):
			textures_v8[n] = load(path8)
	for n in V8_UI_NAMES:
		var path8u := "res://assets/ui_v8/%s.png" % n
		if ResourceLoader.exists(path8u) and not textures_v8.has(n):
			textures_v8[n] = load(path8u)
	# v0.9: corak medieval menimpa nama yang sama + aset baru.
	for n in V8_UI_NAMES + V9_UI_NAMES:
		var path9u := "res://assets/ui_v9/%s.png" % n
		if ResourceLoader.exists(path9u):
			textures_v8[n] = load(path9u)
	# Heri CANON v0.8 (kacamata hitam persegi; desain syal oranye lama
	# dihapus total): run/dash/hit/motor + idle depan 6 frame x2.
	for cn in ["heri_run_back", "heri_dash", "heri_hit", "heri_motor",
			"heri_run_straight_0", "heri_run_straight_1",
			"heri_run_straight_2", "heri_run_straight_3",
			"heri_run_straight_4", "heri_run_straight_5",
			"heri_front_isekai", "heri_front_real", "heri_bust_real",
			"heri_idle_isekai_0", "heri_idle_isekai_1", "heri_idle_isekai_2",
			"heri_idle_isekai_3", "heri_idle_isekai_4", "heri_idle_isekai_5",
			"heri_idle_real_0", "heri_idle_real_1", "heri_idle_real_2",
			"heri_idle_real_3", "heri_idle_real_4", "heri_idle_real_5"]:
		var cp := "res://assets/sprites_v8_canon/%s.png" % cn
		if ResourceLoader.exists(cp):
			textures_canon[cn] = load(cp)
	# Part skeleton v8: metadata pivot + tekstur part per rig.
	if FileAccess.file_exists("res://assets/parts_v8/parts.json"):
		var pj: Variant = JSON.parse_string(FileAccess.get_file_as_string(
			"res://assets/parts_v8/parts.json"))
		if pj is Dictionary:
			part_meta = pj
			for rig_name in part_meta.keys():
				for part_name in (part_meta[rig_name]["parts"] as Dictionary).keys():
					var pp := "res://assets/parts_v8/%s_%s.png" % [rig_name, part_name]
					if ResourceLoader.exists(pp):
						textures_parts["%s_%s" % [rig_name, part_name]] = load(pp)
	for en in ["mountain", "portal", "kingdom_0", "kingdom_1",
			"kingdom_2", "kingdom_3", "hero_0", "hero_1", "hero_2",
			"hero_3", "demon_0", "demon_1", "demon_2", "demon_3"]:
		var ep := "res://assets/ending_v11/%s.png" % en
		if ResourceLoader.exists(ep):
			textures_ending[en] = load(ep)
	if ResourceLoader.exists("res://assets/fonts/LiberationSerif-Bold.ttf"):
		font_serif = load("res://assets/fonts/LiberationSerif-Bold.ttf")
	for n in ["click", "coin", "crash", "horn", "success", "fail", "upgrade",
			"swipe", "engine", "shot", "portal", "throw", "boss_hit",
			"rock", "mountain", "perfect",
			"music_menu", "music_isekai", "music_boss"]:
		sounds[n] = load("res://assets/audio/%s.wav" % n)
	for i in 2:
		var mp := AudioStreamPlayer.new()
		mp.volume_db = -60.0
		add_child(mp)
		music_players.append(mp)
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


func music_state_for(scr: String, world: String, midboss: bool) -> String:
	# Peta state musik v0.10 (murni, diuji smoke): menu/dunia nyata
	# ringan, isekai petualangan, mid-boss/boss tegang.
	if scr == "game":
		if midboss or world == "boss":
			return "music_boss"
		if world == "isekai":
			return "music_isekai"
	return "music_menu"


func _refresh_music(delta: float) -> void:
	# Crossfade 1,2 dtk antar state; mute mematikan musik + SFX.
	if music_players.is_empty():
		return
	var want := music_state_for(screen, str(stage.get("world", "")),
		midboss_active)
	if want != music_state:
		music_state = want
		music_active = 1 - music_active
		var next_p := music_players[music_active]
		if not music_streams.has(want):
			var stream: AudioStreamWAV = sounds[want].duplicate()
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
			music_streams[want] = stream
		next_p.stream = music_streams[want]
		next_p.volume_db = -60.0
		if not bool(data.get("muted", false)):
			next_p.play()
		music_fade = 0.0
	music_fade = minf(music_fade + delta / 1.2, 1.0)
	var target_db := -17.0  # volume rendah di bawah SFX
	for i in music_players.size():
		var mp := music_players[i]
		if bool(data.get("muted", false)):
			if mp.playing:
				mp.stop()
			continue
		if i == music_active:
			if not mp.playing and music_fade < 1.0:
				mp.play()
			mp.volume_db = lerpf(-42.0, target_db, music_fade)
		else:
			mp.volume_db = lerpf(target_db, -42.0, music_fade)
			if music_fade >= 1.0 and mp.playing:
				mp.stop()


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


func nodes_owned() -> Array:
	var owned: Variant = data.get("nodes_owned", [])
	return owned if owned is Array else []


func has_skill_node(id: String) -> bool:
	return nodes_owned().has(id)


func has_teleport() -> bool:
	# Evolusi skill gerak: node teleportasi menggantikan Dash biasa.
	return has_skill_node("teleportasi")


func teleport_loan_active() -> bool:
	# Jaminan keadilan arena golem: draft acak bisa melewatkan node
	# Teleportasi, jadi segel gerbang meminjamkan teleport selama
	# arena (narasi jujur di prompt + label tombol bertanda *).
	return midboss_active and arena_kind == "golem" and not has_teleport()


func capacity() -> int:
	return 10 + upgrade_level("tas") * 5 + (5 if has_skill_node("bahu_baja") else 0)


func max_stamina() -> float:
	var filler := int((data.get("filler_counts", {}) as Dictionary) \
		.get("filler_stamina", 0)) if data.get("filler_counts", {}) is Dictionary else 0
	return minf(100.0 + upgrade_level("sepatu") * 15.0 + filler * 5.0, 180.0)


func dash_cost() -> float:
	return 28.0 if has_skill_node("langkah_seribu") else DASH_STAMINA


func teleport_cost() -> float:
	return 32.0 if has_skill_node("portal_hemat") else TELEPORT_STAMINA


func teleport_cooldown() -> float:
	return 3.2 if has_skill_node("portal_hemat") else TELEPORT_CD


func teleport_invuln_time() -> float:
	return 0.50 if has_skill_node("jejak_portal") else TELEPORT_INVULN


func shield_cost() -> float:
	return 30.0 if has_skill_node("perisai_berlapis") else 40.0


func shield_cooldown() -> float:
	return 5.0 if has_skill_node("perisai_berlapis") else 8.0


func collision_lateral() -> float:
	return 74.0 if has_skill_node("badan_licin") else 86.0


func danger_start_px() -> float:
	# Zona bahaya perfect dodge mulai sekian px di depan Heri.
	return 190.0 if has_skill_node("insting_kurir") else 150.0


func overweight_penalty() -> bool:
	# bahu_baja menghapus penalti kelebihan beban sepenuhnya.
	return int(stage.get("weight", 0)) > capacity() \
		and str(stage.get("world", "")) == "isekai" \
		and not has_skill_node("bahu_baja")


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
# Heri canon frame animation (idle depan 6 frame; gameplay lari LURUS
# dari belakang 6 frame + sprite nyamping untuk pindah lajur, mirror
# untuk kiri — koreksi pengguna 2026-12-26) + skeleton part musuh/boss.
# Rig syal oranye lama dihapus total siklus 2 v0.8.

# [nama bagian, tekstur, pivot dalam koordinat desain]
func _rig_specs(kind: String, face_front: bool) -> Array:
	# Hanya fallback boss prosedural. Rig Heri syal oranye lama dihapus
	# total (siklus 2 v0.8): Heri selalu canon, tidak ada jalur regresi.
	return [  # demon_king
		["body", "demon_body", Vector2(210, 300)],
		["arm_l", "demon_arm_l", Vector2(92, 190)],
		["arm_r", "demon_arm_r", Vector2(328, 190)],
		["head", "demon_head_p1", Vector2(210, 150)],
	]


func _v5_ok(group: String) -> bool:
	for n in V5_GROUPS.get(group, []):
		if not textures_v5.has(n):
			return false
	return V5_GROUPS.has(group)


func _v7_scale(kind: String, frame0: String) -> float:
	# Faktor skala dari chart: tinggi konten tampil / konten frame acuan.
	return display_h(kind) / float(CONTENT_H[frame0])


func _enemy_scale(kind: String) -> float:
	# Skala dasar (perspektif 1,0) musuh chart; pose mengalikan faktor y.
	return display_h(kind) / float(CONTENT_H[ENEMY_FRAME0[kind]])


func _set_frame(rig: Dictionary, frame_name: String) -> void:
	if str((rig["tex"] as Dictionary).get("body", "")) == frame_name:
		return
	_part(rig, "body").texture = textures_v5[frame_name]
	(rig["tex"] as Dictionary)["body"] = frame_name


func _part_rig_ok(rig_name: String) -> bool:
	if not part_meta.has(rig_name):
		return false
	for part_name in (part_meta[rig_name]["parts"] as Dictionary).keys():
		if not textures_parts.has("%s_%s" % [rig_name, part_name]):
			return false
	return true


func make_part_group(rig_name: String, parent: Node2D) -> Dictionary:
	# Grup part skeleton: tiap Sprite2D berputar di pivot sendinya
	# (position = pivot-center, offset = origin-pivot).
	var meta: Dictionary = part_meta[rig_name]
	var center := Vector2(float(meta["center"][0]), float(meta["center"][1]))
	var group := Node2D.new()
	parent.add_child(group)
	var parts := {}
	for part_name in (meta["parts"] as Dictionary).keys():
		var pm: Dictionary = meta["parts"][part_name]
		var pivot := Vector2(float(pm["pivot"][0]), float(pm["pivot"][1]))
		var origin := Vector2(float(pm["origin"][0]), float(pm["origin"][1]))
		var spr := Sprite2D.new()
		spr.texture = textures_parts["%s_%s" % [rig_name, part_name]]
		spr.position = pivot - center
		spr.offset = origin - pivot + spr.texture.get_size() / 2.0
		spr.z_index = int(pm["z"])
		spr.set_meta("base_pos", spr.position)
		group.add_child(spr)
		parts[part_name] = spr
	return {"group": group, "parts": parts, "center": center,
		"bottom": float(meta["bottom"])}


func _rot(parts: Dictionary, part_name: String, angle: float) -> void:
	var spr: Sprite2D = parts.get(part_name, null)
	if spr:
		spr.rotation = angle


func _part_scale(parts: Dictionary, part_name: String, sc: Vector2) -> void:
	var spr: Sprite2D = parts.get(part_name, null)
	if spr:
		spr.scale = sc


func make_rig(kind: String, pos: Vector2, scale_v: float,
		face_front: bool = false) -> Dictionary:
	# Heri CANON: gameplay back-3/4 run/dash/hit + idle depan frame
	# animation 6 frame (penyederhanaan pengguna); boss skeleton part.
	if kind in ["heri_porter", "heri_motor"] and textures_canon.has(
			"heri_run_straight_0"):
		var gameplay_c: float = 0.76 if kind == "heri_porter" else 0.74
		var first_c := "heri_idle_real_0" if kind == "heri_motor" \
			and face_front else ("heri_motor" if kind == "heri_motor" \
			else ("heri_idle_isekai_0" if face_front \
			else "heri_run_straight_0"))
		# konten lurus maks 597px (kanvas 460x660, kaki baseline y650
		# semua frame): skala sama 6 frame, kaki tidak melompat.
		var content_c: float = {"heri_run_straight_0": 597.0,
			"heri_motor": 554.0, "heri_idle_isekai_0": 600.0,
			"heri_idle_real_0": 598.0}[first_c]
		var bs_c: float = HERI_H / content_c * (scale_v / gameplay_c)
		var root_c := Node2D.new()
		root_c.position = pos
		root_c.scale = Vector2.ONE * bs_c
		sprite_layer.add_child(root_c)
		var body_c := Sprite2D.new()
		body_c.texture = textures_canon[first_c]
		body_c.set_meta("base_pos", Vector2.ZERO)
		root_c.add_child(body_c)
		return {"root": root_c, "parts": {"body": body_c}, "kind": kind,
			"tex": {"body": first_c}, "base_scale": bs_c, "base_pos": pos,
			"phase_off": randf() * TAU, "canon": true,
			"face_front": face_front,
			"idle_set": "real" if kind == "heri_motor" and face_front \
				else "isekai"}
	var rig_map := {"demon_king": ["demon_king"]}
	if rig_map.has(kind) and _part_rig_ok(rig_map[kind][0]):
		var gameplay8: float = 0.62
		var target8: float = display_h("demon_king") if kind == "demon_king" \
			else HERI_H
		var content8: float = float(CONTENT_H["boss"])
		var root8 := Node2D.new()
		root8.position = pos
		var bs8: float = target8 / content8 * (scale_v / gameplay8)
		root8.scale = Vector2.ONE * bs8
		sprite_layer.add_child(root8)
		var groups := {}
		for rn in rig_map[kind]:
			if _part_rig_ok(rn):
				groups[rn] = make_part_group(rn, root8)
		var rig8 := {"root": root8, "parts": {}, "kind": kind,
			"tex": {}, "base_scale": bs8, "base_pos": pos,
			"phase_off": randf() * TAU, "parts_v8": groups}
		return rig8
	if _v5_ok(kind):
		# Aktor v5 satu sprite (boss fallback bila part hilang);
		# tinggi konten tampil mengikuti chart v0.8.
		var first := "boss"
		var target_h: float = display_h("demon_king")
		var gameplay_scale: float = 0.62
		var tex: Texture2D = textures_v5[first]
		var base_scale: float = target_h / float(CONTENT_H[first]) \
			* (scale_v / gameplay_scale)
		var vroot := Node2D.new()
		vroot.position = pos
		vroot.scale = Vector2.ONE * base_scale
		sprite_layer.add_child(vroot)
		var body := Sprite2D.new()
		body.texture = tex
		body.set_meta("base_pos", Vector2.ZERO)
		vroot.add_child(body)
		return {"root": vroot, "parts": {"body": body}, "kind": kind,
			"tex": {"body": first}, "base_scale": base_scale,
			"base_pos": pos, "phase_off": randf() * TAU, "v5": true}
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


func _pose_canon(rig: Dictionary, mode: String, phase: float,
		lean_v: float, hit: float, burst: bool) -> void:
	# Heri canon: run back-3/4 bob/lean/squash + pose dash/hit frame;
	# idle depan 6 frame (napas/kedip/betulkan kacamata/kibar) loop
	# 0-1-0-2-0-4-5 dengan aksen frame 3 berkala.
	var root := rig["root"] as Node2D
	var base_pos: Vector2 = rig["base_pos"]
	var bs: float = rig["base_scale"]
	var body := _part(rig, "body")
	var t := time_alive + float(rig.get("phase_off", 0.0))
	root.modulate = Color(1.0 + hit * 1.4, 1.0 - hit * 0.35,
		1.0 - hit * 0.35, root.modulate.a) if hit > 0.0 else \
		Color(1, 1, 1, root.modulate.a)
	body.flip_h = false
	if rig["kind"] == "heri_motor" and mode == "idle" \
			and rig.get("face_front", false):
		var seq_r := [0, 1, 0, 2, 0, 4, 5, 0, 1, 0, 3, 0]
		body.texture = textures_canon["heri_idle_real_%d" % \
			seq_r[int(floor(t / 0.42)) % seq_r.size()]]
		root.position = base_pos + Vector2(0, sin(t * 2.1) * 2.0)
		root.rotation = sin(t * 1.05) * 0.010
		root.scale = Vector2(bs, bs * (1.0 + sin(t * 2.1) * 0.012))
	elif rig["kind"] == "heri_motor":
		body.texture = textures_canon["heri_motor"]
		var vib := sin(t * 38.0) * (1.3 if mode == "run" else 0.7)
		var bob2 := sin(phase * 2.0) * 2.2 if mode == "run" \
			else sin(t * 2.0) * 1.5
		root.position = base_pos + Vector2(
			sin(hit * 34.0) * 9.0 * hit + sin(phase - 0.6) * 2.0, vib + bob2)
		root.rotation = lean_v + sin(phase - 0.6) * 0.02
		root.scale = Vector2(bs, bs * (1.0 + sin(phase * 2.0) * 0.01))
	elif mode == "run":
		# State machine lari (koreksi pengguna): LURUS ke depan dari
		# belakang = default (loop mengikuti fase kecepatan); frame
		# lurus 1 & 4 (indeks 0 & 3) ternyata pose nyamping 3/4 yang
		# membuat siklus zigzag (QC v0.9 s1) -> siklus lurus hanya
		# memakai frame belakang murni [1, 2, 4, 5]; pindah lajur
		# KANAN = sprite nyamping
		# heri_run_back apa adanya; KIRI = mirror-nya; kembali lurus
		# begitu lean kecil. Dash = pose dash, hit = pose hit.
		var side := 0
		if hit <= 0.25 and not burst:
			if lean_v > 0.045:
				side = 1
			elif lean_v < -0.045:
				side = -1
		if hit > 0.25:
			body.texture = textures_canon["heri_hit"]
		elif burst:
			body.texture = textures_canon["heri_dash"]
		elif side != 0:
			body.texture = textures_canon["heri_run_back"]
		else:
			var straight_seq := [1, 2, 4, 5]
			body.texture = textures_canon["heri_run_straight_%d" % \
				straight_seq[int(floor(phase / (TAU / 4.0))) % 4]]
		body.flip_h = side < 0
		rig["run_state"] = "hit" if hit > 0.25 else ("dash" if burst \
			else ("right" if side > 0 else ("left" if side < 0 \
			else "straight")))
		var bob := -absf(cos(phase)) * (4.0 if side == 0 else 7.0)
		root.position = base_pos + Vector2(sin(hit * 34.0) * 9.0 * hit, bob)
		root.rotation = lean_v * (1.0 if side != 0 else 0.45) \
			+ (0.06 if burst else 0.0) - hit * 0.10
		root.scale = Vector2(bs * (1.0 - 0.02 * sin(phase * 2.0)),
			bs * (1.0 + 0.025 * sin(phase * 2.0) + (0.05 if burst else 0.0)))
	else:
		var seq := [0, 1, 0, 2, 0, 4, 5, 0, 1, 0, 3, 0]
		var idx := int(floor(t / 0.42)) % seq.size()
		body.texture = textures_canon["heri_idle_isekai_%d" % seq[idx]]
		var br := sin(t * 2.1)
		root.position = base_pos + Vector2(0, br * 2.0)
		root.rotation = sin(t * 1.05) * 0.010
		root.scale = Vector2(bs, bs * (1.0 + br * 0.012))


func pose_rig(rig: Dictionary, mode: String, phase: float,
		lean_v: float = 0.0, hit: float = 0.0, burst: bool = false) -> void:
	# burst = pose skill gerak (Dash Lv.2 / blink Teleportasi Lv.8).
	# Heri selalu canon; rig syal lama + jalur v5 Heri dihapus siklus 2.
	if rig.is_empty():
		return
	if rig.get("canon", false):
		_pose_canon(rig, mode, phase, lean_v, hit, burst)
		return
	# Fallback tanpa canon (seharusnya tidak terjadi di build rilis):
	# diam di tempat, tanpa aset desain lama.
	var root := rig["root"] as Node2D
	root.position = rig["base_pos"]
	root.rotation = lean_v


func update_lean(delta: float) -> float:
	var target := clampf((LANES[lane] - player_x) / 180.0, -1.0, 1.0) * 0.22
	lean = lerpf(lean, target, clampf(delta * 10.0, 0.0, 1.0))
	if absf(lean) < 0.001 and target == 0.0:
		lean = 0.0
	return lean


func boss_telegraph() -> float:
	if screen != "game" or finished or str(stage.get("world", "")) != "boss" \
			or boss_cutscene != "":
		return 0.0
	if boss_attack_timer > 0.55 or boss_attack_timer <= 0.0:
		return 0.0
	return 1.0 - boss_attack_timer / 0.55


func pose_boss() -> void:
	if boss_rig.is_empty() or boss_node == null:
		return
	var root := boss_node
	var tele := boss_telegraph()
	var hit := boss_hit_react
	var breath := sin(time_alive * 1.9)
	root.position = Vector2(360.0 + sin(time_alive * 0.9) * 46.0,
		boss_base_y + sin(time_alive * 1.7) * 19.0 - hit * 26.0)
	var bs: float = boss_rig["base_scale"]
	root.scale = Vector2(bs * (1.0 + breath * 0.045 + hit * 0.10),
		bs * (1.0 + breath * 0.065 - hit * 0.12))
	root.rotation = sin(time_alive * 0.9) * 0.045 + sin(hit * 30.0) * 0.05 * hit
	if boss_rig.has("parts_v8"):
		# Napas + jubah berkibar + lengan telegraph + inti berdenyut;
		# fase 2 = tint murka (frame p2/hit diganti gerak sendi).
		var bp: Dictionary = boss_rig["parts_v8"]["demon_king"]["parts"]
		_part_scale(bp, "torso", Vector2(1.0 + breath * 0.02,
			1.0 + breath * 0.03))
		var batk := clampf(boss_attack_pose / 0.55, 0.0, 1.0)
		var tremble := sin(time_alive * 42.0) * 0.04 * tele
		var arm_l_target := -0.78 + tremble
		var arm_r_target := 0.78 - tremble
		if batk > 0.0:
			match boss_attack_kind:
				"fire":  # kedua lengan menghantam ke depan
					arm_l_target = 0.55
					arm_r_target = -0.55
				"sweep":  # lengan menyapu menyamping searah serangan
					arm_l_target = -1.25
					arm_r_target = 0.30
				"meteor":  # lengan terangkat memanggil hujan api
					arm_l_target = -1.35
					arm_r_target = 1.35
		_rot(bp, "head", sin(time_alive * 0.9) * 0.05 + tele * 0.09
			- hit * 0.14 - batk * 0.08)
		_rot(bp, "arm_l", lerpf(sin(time_alive * 1.7) * 0.12,
			arm_l_target, maxf(tele, batk)) + hit * 0.2)
		_rot(bp, "arm_r", lerpf(-sin(time_alive * 1.7) * 0.12,
			arm_r_target, maxf(tele, batk)) - hit * 0.2)
		_rot(bp, "cloak_l", sin(time_alive * 1.5 - 0.7) * 0.09
			- batk * 0.10)
		_rot(bp, "cloak_r", -sin(time_alive * 1.5 - 0.7) * 0.09
			+ batk * 0.10)
		var core_pulse := 1.0 + sin(time_alive * (4.0 + dim_meter * 0.06)) \
			* (0.045 + dim_meter * 0.0008)
		_part_scale(bp, "core", Vector2.ONE * core_pulse)
		if boss_flash > 0.0 or hit > 0.0:
			root.modulate = Color(2.2, 1.35, 1.35)
		elif boss_phase >= 2:
			root.modulate = Color(1.18, 0.82, 0.88).lerp(
				Color(1.35, 0.75, 0.65), tele)
		else:
			root.modulate = Color.WHITE.lerp(Color(1.25, 0.85, 0.7), tele)
		return
	if boss_rig.get("v5", false):
		# Prioritas tekstur hit > fase 2 > base; telegraph tanpa sprite khusus
		# diperkuat condong + membesar + tint oranye (ring/! tetap penanda utama).
		_set_frame(boss_rig, "boss_hit" if hit > 0.25 else \
			("boss_p2" if boss_phase >= 2 else "boss"))
		root.rotation += tele * 0.05
		root.scale *= 1.0 + tele * 0.04
		if boss_flash > 0.0 or hit > 0.0:
			root.modulate = Color(2.2, 1.35, 1.35)
		else:
			root.modulate = Color.WHITE.lerp(Color(1.25, 0.85, 0.7), tele)
		return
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
	if cutscene_layer:
		for c in cutscene_layer.get_children():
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
	skill_labels.clear()
	toast_queue.clear()
	floaters.clear()
	ghosts.clear()
	teleport_fx.clear()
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
	hud_exp_fg = null
	hud_exp_label = null
	hud_exp_text = null
	draft_open = false
	draft_child_start = -1
	resume_label = null
	paused = false
	midboss_active = false
	arena_kind = ""
	arena_state = ""
	midboss_golem = {}
	midboss_rocks.clear()
	midboss_escape_t = -1.0
	boss_cutscene = ""
	boss_attacks.clear()
	cutscene_nodes.clear()
	mountain_node = null
	mountain_portal = null
	demon_nodes.clear()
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
	if font_size >= 36 and font_serif:
		l.add_theme_font_override("font", font_serif)
		l.add_theme_color_override("font_outline_color",
			Color(0.23, 0.12, 0.04, 0.95))
		l.add_theme_constant_override("outline_size", 10)
		l.add_theme_color_override("font_shadow_color",
			Color(0, 0, 0, 0.55))
		l.add_theme_constant_override("shadow_offset_x", 2)
		l.add_theme_constant_override("shadow_offset_y", 3)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(l)
	return l


func _corak_overlay(rect: Rect2, color: Color, parent: Control = null,
		alpha_scale: float = 1.0) -> void:
	# v0.9: tekstur corak subtil di atas bidang panel agar tidak ada
	# flat plain besar; tile dipilih dari warna panel, alpha rendah
	# supaya teks di atasnya tetap terbaca.
	if rect.size.x < 90.0 or rect.size.y < 44.0:
		return
	var lum := color.get_luminance()
	var tile := "tile_damask_teal"
	var alpha := 0.30
	if lum > 0.62:
		tile = "tile_perkamen_watermark"
		alpha = 0.42
	elif color.b > color.r and color.b > color.g:
		tile = "tile_damask_ungu"
	elif color.r > 0.45 and color.g < 0.45:
		tile = "tile_tapestry_amber"
		alpha = 0.26
	if not textures_v8.has(tile):
		return
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture = textures_v8[tile]
	t.modulate = Color(1, 1, 1, alpha * clampf(color.a, 0.25, 1.0) * (0.45 if rect.size.y < 130.0 else 1.0) * alpha_scale)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent:
		# anak panel: dekorasi ikut hilang saat panel disembunyikan
		# (QC v0.9 s1: frame toast/prompt kosong tertinggal di gameplay)
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.offset_left = 5
		t.offset_top = 5
		t.offset_right = -5
		t.offset_bottom = -5
		parent.add_child(t)
	else:
		_place(t, rect.grow(-5))
		ui_layer.add_child(t)


func _draw_corak(tile: String, alpha: float) -> void:
	# Lapisan damask/tapestry layar penuh di atas background UI.
	if not textures_v8.has(tile):
		return
	var tex: Texture2D = textures_v8[tile]
	for yy in range(0, int(H), 256):
		for xx in range(0, int(W), 256):
			draw_texture_rect(tex, Rect2(xx, yy, 256, 256), false,
				Color(1, 1, 1, alpha))


func panel(rect: Rect2, color: Color, radius: int = 24,
		corak_scale: float = 1.0, decor: bool = true) -> Panel:
	var p := Panel.new()
	_place(p, rect)
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_color = Color(0.72, 0.52, 0.20)
	sb.set_border_width_all(3)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(p)
	if decor:
		_corak_overlay(rect, color, p, corak_scale)
	if decor and rect.size.x >= 120.0 and rect.size.y >= 56.0 and rect.size.y <= 240.0:
		var inner := Panel.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.offset_left = 7
		inner.offset_top = 7
		inner.offset_right = -7
		inner.offset_bottom = -7
		var isb := StyleBoxFlat.new()
		isb.bg_color = Color(1, 1, 1, 0)
		isb.border_color = Color(0.95, 0.78, 0.42, 0.55)
		isb.set_border_width_all(1)
		isb.set_corner_radius_all(maxi(radius - 6, 4))
		inner.add_theme_stylebox_override("panel", isb)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(inner)
	return p


func panel_parchment(rect: Rect2) -> void:
	# Panel perkamen filigree emas ui_v8 (9-slice 110) / fallback kertas.
	if textures_v8.has("panel_parchment"):
		var np := NinePatchRect.new()
		np.texture = textures_v8["panel_parchment"]
		np.patch_margin_left = 110
		np.patch_margin_right = 110
		np.patch_margin_top = 52
		np.patch_margin_bottom = 52
		_place(np, rect)
		np.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(np)
	else:
		panel(rect, C_PAPER, 20)


func ribbon(rect: Rect2, branch: String, text: String) -> void:
	# Header cabang ribbon banner beremblem ui_v8.
	var tex_name: String = {"kabur": "ribbon_blue", "licin": "ribbon_green",
		"tangguh": "ribbon_brown"}.get(branch, "")
	if tex_name != "" and textures_v8.has(tex_name):
		var np := NinePatchRect.new()
		np.texture = textures_v8[tex_name]
		np.patch_margin_left = 90
		np.patch_margin_right = 90
		np.patch_margin_top = 40
		np.patch_margin_bottom = 40
		_place(np, rect.grow_individual(6, 10, 6, 10))
		np.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(np)
	else:
		panel(rect, _branch_color(branch), 14)
	# alas gelap tipis di belakang teks: ribbon amber/teal terang membuat
	# teks putih cabang kontras rendah (QC v0.9 s1)
	var backing := Panel.new()
	_place(backing, Rect2(rect.position + Vector2(34, 7),
		rect.size - Vector2(68, 14)))
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.10, 0.06, 0.08, 0.42)
	bsb.set_corner_radius_all(14)
	backing.add_theme_stylebox_override("panel", bsb)
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(backing)
	var l := label(text, rect.position + Vector2(38, 2),
		rect.size - Vector2(76, 4), 17, Color.WHITE)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = true
	l.add_theme_color_override("font_outline_color",
		Color(0.12, 0.07, 0.03, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)


func medallion(status: String, center: Vector2, diameter: float) -> void:
	var tex_name: String = {"owned": "node_owned", "eligible": "node_available",
		"locked": "node_locked"}.get(status, "node_locked")
	if textures_v8.has(tex_name):
		var t := TextureRect.new()
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.texture = textures_v8[tex_name]
		_place(t, Rect2(center - Vector2.ONE * diameter / 2.0,
			Vector2.ONE * diameter))
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(t)


func pill_label(text: String, rect: Rect2, font_size: int,
		color: Color = C_CREAM,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	# Alas pill semi-transparan untuk teks di atas background ramai
	# (QC v0.6 siklus 1: subjudul/order/footer menu + label peta).
	# Label inset 16px horiz dari tepi pill, padding tetap rapi.
	var p := Panel.new()
	_place(p, rect)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.10, 0.58)
	sb.set_corner_radius_all(int(rect.size.y / 2.0))
	sb.border_color = Color(1, 1, 1, 0.28)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.30)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 3)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(p)
	var l := label(text, rect.position + Vector2(16, 2),
		rect.size - Vector2(32, 4), font_size, color, align)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func panel_wood(rect: Rect2, radius: int = 20) -> Panel:
	# Panel HUD kayu gelap bingkai emas + ornamen ui_v8 hud_panel bila ada.
	var p := panel(rect, Color(0.13, 0.09, 0.06, 0.97), radius)
	var sb := p.get_theme_stylebox("panel") as StyleBoxFlat
	if sb:
		sb.border_color = Color(0.85, 0.64, 0.28)
		sb.set_border_width_all(3)
	if textures_v8.has("hud_panel"):
		var np := NinePatchRect.new()
		np.texture = textures_v8["hud_panel"]
		np.patch_margin_left = 80
		np.patch_margin_right = 80
		np.patch_margin_top = 40
		np.patch_margin_bottom = 40
		_place(np, rect.grow(-3))
		np.modulate = Color(1, 1, 1, 0.55)
		np.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(np)
	return p


func ui_v8_circle(tex_name: String, rect: Rect2,
		modulate: Color = Color.WHITE) -> TextureRect:
	# Ikon tombol lingkaran ui_v8: crop atlas bagian lingkaran atas
	# (canvas 256x381, lingkaran di 256x256 teratas).
	if not textures_v8.has(tex_name):
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = textures_v8[tex_name]
	atlas.region = Rect2(0, 0, 256, 256)
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ZERO
	t.texture = atlas
	t.modulate = modulate
	_place(t, rect)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(t)
	return t


func _ornate_frame(rect: Rect2) -> void:
	# Bingkai ornate tombol menu/peta (QC siklus 1: rounded-rect polos
	# belum selevel tree/draft/HUD): rim emas gelap di luar, garis
	# dalam emas tipis, berlian emas di 4 sudut. Semua mouse-ignore;
	# digambar mengelilingi tombol tanpa mengubah rect sentuh/teks.
	var rim := Panel.new()
	_place(rim, rect.grow(3))
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0, 0, 0, 0)
	rsb.border_color = Color(0.45, 0.30, 0.10, 0.95)
	rsb.set_border_width_all(3)
	rsb.set_corner_radius_all(23)
	rim.add_theme_stylebox_override("panel", rsb)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(rim)
	var inner := Panel.new()
	_place(inner, rect.grow(-6))
	var isb := StyleBoxFlat.new()
	isb.bg_color = Color(0, 0, 0, 0)
	isb.border_color = Color(1.0, 0.85, 0.45, 0.55)
	isb.set_border_width_all(2)
	isb.set_corner_radius_all(15)
	inner.add_theme_stylebox_override("panel", isb)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.z_index = 5
	ui_layer.add_child(inner)
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y),
			Vector2(rect.position.x, rect.end.y), rect.end]:
		var gem := Panel.new()
		_place(gem, Rect2(corner - Vector2(7, 7), Vector2(14, 14)))
		gem.pivot_offset = Vector2(7, 7)
		gem.rotation = PI / 4.0
		var gsb := StyleBoxFlat.new()
		gsb.bg_color = Color(0.92, 0.72, 0.34)
		gsb.border_color = Color(0.45, 0.30, 0.10)
		gsb.set_border_width_all(2)
		gsb.set_corner_radius_all(2)
		gem.add_theme_stylebox_override("panel", gsb)
		gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gem.z_index = 6
		ui_layer.add_child(gem)


func button(text: String, rect: Rect2, cb: Callable, color: Color = C_RED,
		font_size: int = 34, disabled: bool = false,
		ornate: bool = true, plain: bool = false) -> Button:
	# plain: StyleBoxFlat warna palet tanpa tekstur btn_primary (fleur/
	# corak tengahnya mencoret judul node & angka tile, QC v0.9 s1).
	if ornate and rect.size.x >= 100.0 and rect.size.y >= 54.0:
		_ornate_frame(rect)
	var b := Button.new()
	b.text = text
	_place(b, rect)
	b.disabled = disabled
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	b.add_theme_constant_override("shadow_offset_x", 1)
	b.add_theme_constant_override("shadow_offset_y", 2)
	b.add_theme_color_override("font_outline_color",
		Color(0.20, 0.10, 0.03, 0.85))
	b.add_theme_constant_override("outline_size", 5)
	b.add_theme_color_override("font_disabled_color", Color(0.85, 0.85, 0.85))
	var btn_tex := "btn_primary_amber"
	if color.g > color.r and color.g >= color.b:
		btn_tex = "btn_primary_teal"
	elif color.b > color.r:
		btn_tex = "btn_primary_ungu"
	for state in ["normal", "hover", "pressed", "disabled"]:
		if not plain and textures_v8.has(btn_tex):
			var tsb := StyleBoxTexture.new()
			tsb.texture = textures_v8[btn_tex]
			# margin 48: fleur tepi tekstur (x30/480) tampil ~22px dari
			# tepi tombol, di luar zona teks tombol sempit (QC s1)
			tsb.texture_margin_left = 48
			tsb.texture_margin_right = 48
			tsb.texture_margin_top = 34
			tsb.texture_margin_bottom = 34
			tsb.content_margin_left = 34
			tsb.content_margin_right = 34
			tsb.content_margin_top = 10
			tsb.content_margin_bottom = 10
			if state == "disabled":
				tsb.modulate_color = Color(0.55, 0.53, 0.58)
			elif state == "hover":
				tsb.modulate_color = Color(1.12, 1.12, 1.12)
			elif state == "pressed":
				tsb.modulate_color = Color(0.82, 0.82, 0.82)
			b.add_theme_stylebox_override(state, tsb)
			continue
		var sb := StyleBoxFlat.new()
		var c := color
		if state == "hover":
			c = color.lightened(0.12)
		elif state == "pressed":
			c = color.darkened(0.15)
		elif state == "disabled":
			# plain terkunci tetap sehue palet, hanya lebih gelap/pudar
			c = color.lerp(Color(0.32, 0.30, 0.34), 0.55).darkened(0.18) \
				if plain else Color(0.55, 0.53, 0.50)
			c.a = color.a
		sb.bg_color = c
		sb.corner_radius_top_left = 20
		sb.corner_radius_top_right = 20
		sb.corner_radius_bottom_left = 20
		sb.corner_radius_bottom_right = 20
		sb.border_color = Color(0.92, 0.72, 0.34)
		sb.set_border_width_all(4)
		sb.shadow_color = Color(0, 0, 0, 0.45)
		sb.shadow_size = 7
		sb.shadow_offset = Vector2(0, 3)
		# Standar padding siklus 2: label tombol >=10px dari tepi tombol
		# (margin konten 14/10; ukuran tombol & font diaudit terpisah).
		sb.content_margin_left = 34
		sb.content_margin_right = 34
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
	s.texture = textures_v5.get(tex_name, textures.get(tex_name))
	s.position = pos
	s.scale = Vector2.ONE * scale_v
	sprite_layer.add_child(s)
	return s


func sprite_tex(tex: Texture2D, pos: Vector2, scale_v: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = pos
	s.scale = Vector2.ONE * scale_v
	sprite_layer.add_child(s)
	return s


func ui_sprite(tex_name: String, center: Vector2, size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	# expand/min-size diatur sebelum ukuran: tekstur v5 besar tidak boleh
	# memaksa TextureRect membesar melebihi kotak layout v0.4.0.
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ZERO
	t.texture = textures_v5.get(tex_name, textures.get(tex_name))
	_place(t, Rect2(center - size / 2.0, size))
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


func floater(text: String, pos: Vector2, color: Color = Color(1, 0.9, 0.45),
		font_size: int = 30) -> void:
	var l := label(text, pos - Vector2(190, 26), Vector2(380, 52), font_size, color)
	l.z_index = 80  # popup EXP tidak pernah tertutup sprite musuh
	l.add_theme_color_override("font_outline_color",
		Color(0.16, 0.09, 0.03, 0.95))
	l.add_theme_constant_override("outline_size", 8)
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
	# Shadow judul: langit menu_bg terang, teks krem butuh kontras.
	for spec in [["HERI PORTER", Vector2(20, 54), Vector2(680, 84), 54, C_CREAM],
			["ANTAR PAKET!", Vector2(40, 136), Vector2(640, 64), 52,
				Color(1, 0.85, 0.45)]]:
		var tl := label(spec[0], spec[1], spec[2], spec[3], spec[4])
		tl.add_theme_color_override("font_shadow_color", Color(0.16, 0.10, 0.08, 0.85))
		tl.add_theme_constant_override("shadow_offset_x", 3)
		tl.add_theme_constant_override("shadow_offset_y", 3)
	var sub := "Kurir dunia nyata → porter isekai Lv.0 → Raja Iblis" if isekai \
		else "Antar paket, jaga kondisi, kejar waktu!"
	# pill alas: subjudul krem di atas langit peach nyaris menyatu (QC s1)
	pill_label(sub, Rect2(58, 200, 604, 46), 23)
	idle_rigs.append(make_rig("heri_porter" if isekai else "heri_motor",
		Vector2(360, 438), 1.18, true))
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
	pill_label(next_stage["title"], Rect2(110, 802, 500, 42), 26)
	_corak_overlay(Rect2(98, 852, 252, 76), C_BLUE,
		button("Peta Stage", Rect2(98, 852, 252, 76), show_map, C_BLUE, 28, false, true, true), 0.5)
	_corak_overlay(Rect2(370, 852, 252, 76), C_BROWN,
		button("Cara Main", Rect2(370, 852, 252, 76), show_how, C_BROWN, 28, false, true, true), 0.5)
	var y := 948.0
	if isekai:
		_corak_overlay(Rect2(98, y, 252, 76), C_GREEN,
			button("Upgrade Porter", Rect2(98, y, 252, 76), show_shop, C_GREEN, 26, false, true, true), 0.5)
		if bool(data.get("boss_beaten", false)):
			button("Order Harian", Rect2(370, y, 252, 76), start_daily, C_PURPLE, 25)
		else:
			pill_label("Order harian:\nkalahkan Raja Iblis",
				Rect2(370, y, 252, 76), 23)
		y += 92
		_corak_overlay(Rect2(98, y, 252, 72), C_PURPLE,
			button("Skill Tree", Rect2(98, y, 252, 72),
			func() -> void: show_skill_tree("menu"), C_PURPLE, 26, false, true, true), 0.5)
		var pending := int(data.get("pending_levelups", 0))
		_corak_overlay(Rect2(370, y, 252, 72), C_GOLD,
			button("Pilih Skill (%d)" % pending, Rect2(370, y, 252, 72),
			func() -> void: show_draft("menu"), C_GOLD, 26, pending <= 0, true, true), 0.5)
		y += 88
	var mute_text := "Suara: Mati" if bool(data.get("muted", false)) else "Suara: Nyala"
	button(mute_text, Rect2(210, y, 300, 60), func() -> void:
		data["muted"] = not bool(data.get("muted", false))
		particles_on = not bool(data["muted"])
		save_game()
		show_menu(), Color(0.35, 0.33, 0.32), 27)
	pill_label("v0.11.0 • offline • tanpa iklan & IAP",
		Rect2(64, 1214, 592, 44), 21, Color(1, 1, 1, 0.92))


func show_map() -> void:
	screen = "map"
	clear_screen()
	queue_redraw()
	var map_title := label("PETA PERJALANAN HERI", Vector2(20, 36),
		Vector2(680, 56), 38, C_CREAM)
	map_title.add_theme_color_override("font_shadow_color",
		Color(0.10, 0.16, 0.28, 0.85))
	map_title.add_theme_constant_override("shadow_offset_x", 2)
	map_title.add_theme_constant_override("shadow_offset_y", 3)
	var unlocked := int(data.get("unlocked_stage", 1))
	var stars: Dictionary = data.get("stars", {})
	var sections := [
		["DUNIA NYATA — Tutorial", 1, 3, Color(0.48, 0.29, 0.10)],
		["ISEKAI — Mulai dari Lv.0", 4, 19, Color(0.06, 0.34, 0.36)],
		["ISTANA RAJA IBLIS", 20, 20, Color(0.30, 0.17, 0.48)],
	]
	var y := 112.0
	for sec in sections:
		# pill alas agar label seksi terbaca di latar peta yang
		# diterangkan; lebar mengikuti panjang teks seksi
		var pill_w := 44.0 + float(str(sec[0]).length()) * 15.5
		pill_label(sec[0], Rect2(40, y - 2, pill_w, 44), 28, C_CREAM,
			HORIZONTAL_ALIGNMENT_LEFT)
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
			# font 27: "Kunci"/★★★ ~73px di tombol 104 -> pad >=15px;
			# plain: tekstur btn_primary mencoret angka stage (QC s1),
			# corak sangat tipis + bingkai ornate sudut tetap ada
			var tile_btn := button(txt, Rect2(x, y, 104, 94),
				func() -> void: start_stage(sid), sec[3], 27,
				id > unlocked, true, true)
			_corak_overlay(Rect2(x, y, 104, 94), sec[3], tile_btn, 0.50)
			x += 118
		y += 116
	button("Skill Tree", Rect2(52, 886, 300, 58),
		func() -> void: show_skill_tree("map"), C_PURPLE, 27)
	var pending_map := int(data.get("pending_levelups", 0))
	button("Pilih Skill (%d)" % pending_map, Rect2(368, 886, 300, 58),
		func() -> void: show_draft("map"), C_GOLD, 27, pending_map <= 0)
	var next_stage := GameData.stage_by_id(mini(unlocked, 20))
	# panel Berikutnya: label inset 28 horiz, detail muat dgn pad >=12
	panel(Rect2(52, 956, 616, 192), Color(0.08, 0.07, 0.1, 0.85))
	label("Berikutnya: Stage %d" % mini(unlocked, 20),
		Vector2(80, 966), Vector2(560, 36), 27, C_CREAM)
	label(str(next_stage["title"]),
		Vector2(80, 1002), Vector2(560, 36), 27, Color(1, 0.88, 0.55))
	var route := GameData.route_text(next_stage)
	var detail := (route + "\n" if route != "" else "") \
		+ star_requirement_text(next_stage)
	var detail_color := Color(1, 1, 1, 0.88)
	if int(next_stage["weight"]) > capacity() and str(next_stage["world"]) == "isekai" \
			and not has_skill_node("bahu_baja"):
		detail = "Paket %d kg > kapasitas %d kg — upgrade Tas Porter!\n%s" % [
			int(next_stage["weight"]), capacity(), detail]
		detail_color = Color(1, 0.75, 0.4)
	label(detail, Vector2(80, 1040), Vector2(560, 96), 20, detail_color)
	button("← Kembali", Rect2(210, 1160, 300, 72), show_menu, C_RED, 32)


func star_requirement_text(st: Dictionary) -> String:
	if str(st.get("world", "")) == "boss":
		return "Bintang-3: sisa HP Heri ≥70%. Bintang-2: sisa HP ≥40%."
	var base := "Bintang-3: kondisi ≥80% dan sisa waktu ≥5 detik."
	match arena_boss_for_stage(int(st.get("id", 0))):
		"slime":
			base += "\nBos kecil di ujung: Slime Besar, hindari lompatannya."
		"golem":
			base += "\nBos besar di ujung: Golem 3 lajur, blink melewatinya."
		"wizard":
			base += "\nBos kecil di ujung: Penyihir Liar, hindari sihirnya."
	return base


func show_how() -> void:
	screen = "how"
	clear_screen()
	queue_redraw()
	panel_wood(Rect2(36, 22, 648, 1124), 24)
	panel(Rect2(48, 34, 624, 1100), C_PAPER)
	label("CARA MAIN", Vector2(80, 44), Vector2(560, 54), 44, C_RED_D)  # amber gelap
	# Blok teks dengan margin seragam 76..644 dan pemenggalan manual agar
	# tidak ada baris menggantung / teks keluar panel.
	var blocks := [
		["TUJUAN & GERAK", "Antar paket antar desa lewat hutan sebelum
waktu habis, kondisi setinggi mungkin.
Geser/ketuk kiri-kanan: pindah lajur (← →/A/D)."],
		["EXP DARI MENGHINDAR", "EXP utama dari menghindari musuh yang
mengancam lajumu: mengelak +4, nyaris +7,
nyaris sempurna +12 (slow-mo!), dash/
teleport menembus musuh +10 x jenjang musuh."],
		["NAIK LEVEL: PILIH 1 DARI 3", "Tiap naik level pilih 1 dari 3 kartu skill
dari node yang sudah terbuka di skill tree
(Kabur Cepat / Licin / Porter Tangguh)."],
		["SKILL KABUR PORTER", "Heri hanya skill kabur, tanpa serangan.
Dash 35 stamina kebal sesaat; Teleportasi
(evolusi Dash) blink lewati rintangan,
40 stamina cooldown 4 dtk. Perisai 40,
Pengalih 25. Awas sapuan tombak pengawal!"],
		["PAKET, EVENT & BINTANG", "Rapuh: tabrakan 2x lebih merusak. COD:
kumpulkan 3 koin. Hujan licin, pin bergeser,
pos bendera +3 dtk, gerbang lajur ditandai.
Bintang-3: kondisi ≥80% + sisa waktu ≥5 dtk."],
		["BOS 5 / 10 / 15 / 20", "Stage 5 & 15 bos kecil: hindari/dash
serangannya, tidak perlu teleport.
Stage 10 Golem menghadang 3 lajur:
hindari batu, blink melewatinya 3x.
Stage 20 bertahan sampai meter
Dimensional Teleport penuh!"],
	]
	# ritme heading 28 + baris 31 + jeda 4 (fs21); blok sapuan tombak
	# v0.8 muat panel dengan tips >=20px dari border bawah.
	var y := 90.0
	for block in blocks:
		label(block[0], Vector2(80, y), Vector2(560, 28), 23, C_TEAL_D,
			HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		y += 28.0
		var lines := str(block[1]).count("\n") + 1
		label(block[1], Vector2(80, y), Vector2(560, lines * 31), 21, C_INK,
			HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		y += lines * 31.0 + 6.0
	label("Tips: upgrade Tas Porter sebelum paket berat.",
		Vector2(80, y + 4.0), Vector2(560, 34), 22, C_BROWN)
	button("← Kembali", Rect2(210, 1152, 300, 76), show_menu, C_RED, 32)


func show_shop() -> void:
	screen = "shop"
	clear_screen()
	queue_redraw()
	label("UPGRADE PORTER", Vector2(20, 44), Vector2(680, 60), 40, C_CREAM)
	label("Koin: %d    Lv.%d    Kapasitas: %d kg" % [int(data.get("coins", 0)), level(), capacity()],
		Vector2(40, 108), Vector2(640, 44), 30, C_CREAM)
	var icons := {"tas": "icon_bag", "sepatu": "icon_boot", "jubah": "icon_cloak"}
	var icon_fallback := {"tas": "package_reguler", "sepatu": "boot", "jubah": "cloak"}
	var y := 190.0
	for key in ["tas", "sepatu", "jubah"]:
		var info: Dictionary = GameData.UPGRADES[key]
		var lv := upgrade_level(key)
		panel(Rect2(52, y, 616, 216), C_PAPER)
		# pratinjau visual: alas berwarna + ikon besar di kiri kartu;
		# jubah lebih kecil (132) agar ujungnya tidak meluber kotak ikon
		panel(Rect2(66, y + 22, 146, 172), Color(0.94, 0.90, 0.78), 24)
		var icon_size := Vector2(132, 132) if key == "jubah" else Vector2(158, 158)
		ui_sprite(icons[key] if textures_v5.has(icons[key]) else icon_fallback[key],
			Vector2(139, y + 108), icon_size)
		label("%s  Lv.%d/4" % [info["label"], lv], Vector2(224, y + 16), Vector2(416, 46), 35,
			C_INK, HORIZONTAL_ALIGNMENT_LEFT)
		# pips level: lingkaran kontras (teal terisi / abu kosong, border tinta)
		for i in 4:
			panel(Rect2(226 + i * 38, y + 66, 27, 27),
				C_GREEN if i < lv else Color(0.82, 0.80, 0.76), 13)
		# deskripsi berhenti sebelum tombol beli (x224..420, tombol x432)
		var desc_l := label(info["desc"], Vector2(224, y + 100),
			Vector2(196, 100), 20, Color(0.3, 0.28, 0.26),
			HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		desc_l.autowrap_mode = TextServer.AUTOWRAP_OFF
		if lv >= 4:
			label("MAX", Vector2(452, y + 146), Vector2(188, 56), 32, C_GREEN)
		else:
			var cost := int((info["costs"] as Array)[lv])
			var k: String = key
			# "Beli: 100 koin" fs24 ~154px di tombol 212 -> pad >=28,
			# teks tidak lagi menempel/menembus border (QC v0.9 s1)
			button("Beli: %d koin" % cost, Rect2(432, y + 140, 212, 62),
				func() -> void:
					if buy_upgrade(k):
						show_shop()
					else:
						toast("Koin tidak cukup!")
						if hud_toast:
							pass,
				C_GREEN, 24, int(data.get("coins", 0)) < cost)
		y += 244
	hud_toast = label("", Vector2(64, 1084), Vector2(592, 48), 30, Color(1, 0.9, 0.6))
	# panel info nyata mengisi ruang bawah (QC v0.9: kosong bawah shop)
	panel(Rect2(52, 924, 616, 150), C_PAPER)
	label("Kapasitas %d kg  •  Stamina maks %d  •  Lv.%d" \
			% [capacity(), int(max_stamina()), level()],
			Vector2(76, 938), Vector2(568, 38), 25, C_INK)
	label("Skill tree: %d/15 node dimiliki • 3 cabang\nPilih 1 dari 3 kartu tiap naik level" \
			% nodes_owned().size(),
			Vector2(76, 982), Vector2(568, 72), 23, C_BROWN)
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
	teleport_cd = 0.0
	teleport_timer = 0.0
	teleport_fx.clear()
	slow_timer = 0.0
	shield_active = false
	shield_cd = 0.0
	throw_cd = 0.0
	cod_coins = 0
	coins_collected = 0
	near_misses = 0
	perfect_dodges = 0
	route_dodge_exp = 0
	route_settled = false
	xp_commit_floor = int(data.get("xp", 0))
	dash_through_count = 0
	teleport_refund_ready = false
	slowmo_timer = 0.0
	slowmo_cd = 0.0
	reflex_cd = 0.0
	burst_timer = 0.0
	perfect_chain.clear()
	negation_ready = false
	negation_cd = 0.0
	exp_popup_amount = 0
	exp_popup_timer = 0.0
	last_picked_node = ""
	# Pengali EXP menghindar: first-clear penuh, replay 0,3, order
	# harian yang sudah diklaim hari ini 0 (anti-farm v0.6 dipertahankan).
	if daily:
		route_first_clear = str(data.get("daily_done_date", "")) \
			!= Time.get_date_string_from_system()
		route_exp_mult = 1.0 if route_first_clear else 0.0
	else:
		route_first_clear = int((data.get("stars", {}) as Dictionary) \
			.get(str(int(st["id"])), 0)) == 0
		route_exp_mult = 1.0 if route_first_clear else 0.3
	if str(st["world"]) == "real":
		route_exp_mult = 0.0  # tutorial dunia nyata tanpa EXP menghindar
	event_fired = false
	elapsed = 0.0
	spawn_timer = 1.2
	pickup_timer = 3.0
	gate_lane = rng.randi_range(0, 2)
	var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
	time_left = float(stage["time"]) * float(ptype["time_mult"])
	# boss v0.10: meter Dimensional Teleport mulai kosong
	boss_phase = 1
	dim_meter = 0.0
	boss_attack_timer = 1.8
	boss_attack_cycle = 0
	boss_attacks.clear()
	meteor_queue = 0
	boss_cutscene = ""
	boss_cutscene_t = 0.0
	cutscene_nodes.clear()
	midboss_active = false
	arena_kind = ""
	arena_done = 0
	arena_state = ""
	midboss_phase = 1
	midboss_teleports = 0
	midboss_loan = false
	midboss_golem = {}
	midboss_rocks.clear()
	midboss_escape_t = -1.0
	anim_phase = 0.0
	lean = 0.0
	hit_react = 0.0
	boss_hit_react = 0.0
	result_note = ""
	if stage["world"] == "boss":
		boss_rig = make_rig("demon_king", Vector2(360, boss_base_y), 0.62)
		boss_node = boss_rig["root"]
		pose_boss()
	player_rig = make_rig("heri_motor" if stage["world"] == "real" else "heri_porter",
		Vector2(player_x, PLAYER_Y), 0.74 if stage["world"] == "real" else 0.76)
	player_node = player_rig["root"]
	pose_rig(player_rig, "run", anim_phase)
	_build_hud()
	prompt_text = str(stage.get("tutorial", ""))
	# Toast migrasi satu kali: Lempar Paket lama menjadi Lempar Pengalih.
	if stage["world"] != "real" and str(data.get("migration_toast", "")) != "":
		prompt_text = "Lempar Paket kini Lempar Pengalih: mengalihkan musuh, bukan menghancurkan."
		data["migration_toast"] = ""
		save_game()
	# Ajarkan skill aktif tepat saat pertama kali tombolnya muncul.
	# Node pasif diajarkan kartu draft itu sendiri; teleportasi tetap
	# memicu prompt evolusi di rute berikutnya.
	if stage["world"] != "real" and prompt_text == str(stage.get("tutorial", "")):
		var taught: Dictionary = data.get("skill_taught", {}) \
			if data.get("skill_taught", {}) is Dictionary else {}
		var teach := {
			"dash_porter": "Skill baru: DASH! Melaju dan kebal sesaat (35 stamina).",
			"perisai_paket": "Skill baru: PERISAI! Menahan satu tabrakan (40 stamina).",
			"lempar_pengalih": "Skill baru: LEMPAR PENGALIH! Alihkan musuh di lajumu (25 stamina).",
			"teleportasi": "Dash berevolusi menjadi TELEPORTASI! Blink melewati rintangan di lajumu, kebal sesaat (40 stamina).",
		}
		if has_teleport():
			taught["dash_porter"] = true
		for key in ["dash_porter", "perisai_paket", "lempar_pengalih", "teleportasi"]:
			if has_skill_node(key) and not bool(taught.get(key, false)):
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
	if prompt_text == "":
		toast(str(stage["intro"]), 4.2)
	if overweight_penalty():
		toast("! Paket %d kg > kapasitas %d kg: kecepatan -8%%. Upgrade Tas Porter!" %
			[int(stage["weight"]), capacity()], 4.2)
	if stage["world"] == "real" and not bool(data.get("muted", false)):
		engine_player.play()
	queue_redraw()


func _skill_button(key: String, text: String, rect: Rect2,
		cb: Callable, color: Color, icon_v8: String) -> Button:
	# Tombol skill lingkaran ikon glow berlabel (konsep premium):
	# lingkaran ui_v8 bila ada, else StyleBox lingkaran prosedural;
	# label di bawah lingkaran, padding aman, tidak menutup lajur
	# (strip kanan x608..716 / kiri x4..112).
	var glow := panel(Rect2(rect.position + Vector2(6, 2), Vector2(96, 96)),
		Color(1.0, 0.80, 0.35, 0.28), 48, 1.0, false)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# plain: tekstur btn_primary membentuk frame persegi di belakang
	# lingkaran ikon (QC v0.9 s1)
	var b := button("", rect, cb, Color(color, 0.0), 19, false, false, true)
	for st8 in ["normal", "hover", "pressed", "disabled"]:
		var sb8 := b.get_theme_stylebox(st8) as StyleBoxFlat
		if sb8:
			sb8.bg_color = Color(0, 0, 0, 0) if (icon_v8 != "" and \
				textures_v8.has(icon_v8)) or (key == "move" and \
				textures_v8.has("btn_dash_v11")) else color
			sb8.set_corner_radius_all(54)
			sb8.border_color = Color(0.90, 0.68, 0.30, 0.95)
			sb8.set_border_width_all(0 if (icon_v8 != "" and \
				textures_v8.has(icon_v8)) or (key == "move" and \
				textures_v8.has("btn_dash_v11")) else 3)
			sb8.content_margin_left = 6
			sb8.content_margin_right = 6
	if icon_v8 != "":
		b.set_meta("icon_node", ui_v8_circle(icon_v8,
			Rect2(rect.position + Vector2(6, 0), Vector2(96, 96))))
	elif key == "move" and textures_v8.has("btn_dash_v11"):
		# v0.11 Dash: chevron kecepatan teal (bukan pusaran portal,
		# beda jelas dari Teleport ungu & Teleport* ber-badge segel)
		b.set_meta("icon_node", ui_v8_circle("btn_dash_v11",
			Rect2(rect.position + Vector2(6, 0), Vector2(96, 96))))
	# label kanan digeser 8px dari tepi layar (QC s1: mepet tepi kanan)
	var lb := label(text, rect.position + Vector2(-8, 84),
		Vector2(rect.size.x + 8, 28), 19, C_CREAM)
	lb.add_theme_color_override("font_outline_color",
		Color(0.14, 0.08, 0.03, 0.9))
	lb.add_theme_constant_override("outline_size", 6)
	lb.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	lb.add_theme_constant_override("shadow_offset_x", 1)
	lb.add_theme_constant_override("shadow_offset_y", 2)
	skill_labels[key] = lb
	b.set_meta("icon_name", icon_v8 if icon_v8 != "" else
		("btn_dash_v11" if key == "move" else ""))
	b.set_meta("label_node", lb)
	b.set_meta("glow_node", glow)
	return b


func _build_hud() -> void:
	# HUD atas: panel 150px + baris bar EXP di bawah bar kondisi/
	# stamina (bar dipertebal QC v0.9 s1). Padding teks >=12px dijaga.
	panel_wood(Rect2(16, 14, 688, 150), 20)
	hud_top = label("", Vector2(36, 20), Vector2(548, 42), 28, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	hud_mid = label("", Vector2(36, 62), Vector2(548, 38), 23, Color(1, 0.88, 0.55),
		HORIZONTAL_ALIGNMENT_LEFT)
	# pause inset 16 dari tepi panel; rect teks berakhir 28px sebelum pause
	var pause_btn := button("II", Rect2(612, 35, 76, 76), show_pause,
		Color(0.30, 0.19, 0.11, 0.95), 34, false, false, true)
	for st8 in ["normal", "hover", "pressed", "disabled"]:
		var psb := pause_btn.get_theme_stylebox(st8) as StyleBoxFlat
		if psb:
			psb.set_corner_radius_all(38)
	if textures_v8.has("btn_pause"):
		pause_btn.text = ""
		ui_v8_circle("btn_pause", Rect2(610, 33, 80, 80))
	# bar sebaris: Kondisi dan Stamina PANJANG VISUAL SAMA (190px) agar
	# stamina penuh tidak terbaca hampir habis (QC siklus 1: 222 vs 126)
	label("HP Heri" if stage["world"] == "boss" else "Kondisi",
		Vector2(36, 100), Vector2(78, 26), 19, C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	hud_bar_bg = ColorRect.new()
	_place(hud_bar_bg, Rect2(118, 104, 190, 18))
	hud_bar_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(hud_bar_bg)
	hud_bar_fg = ColorRect.new()
	_place(hud_bar_fg, Rect2(120, 106, 186, 14))
	bar_full_w = hud_bar_fg.size.x
	hud_bar_fg.color = C_TEAL_L
	ui_layer.add_child(hud_bar_fg)
	label("Stamina", Vector2(320, 100), Vector2(78, 26), 19, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	var stam_bg := ColorRect.new()
	_place(stam_bg, Rect2(402, 104, 190, 18))
	stam_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(stam_bg)
	hud_stamina_fg = ColorRect.new()
	_place(hud_stamina_fg, Rect2(404, 106, 186, 14))
	stamina_full_w = hud_stamina_fg.size.x
	# stamina ungu muda (QC s1: biru muda luar palet); beda dari
	# Kondisi teal dan EXP emas
	hud_stamina_fg.color = C_UNGU_L
	ui_layer.add_child(hud_stamina_fg)
	# baris EXP: label Lv | track 474px | teks progres rata kanan,
	# semua inset >=12 dari border panel (docs/SKILL-TREE.md 2.6)
	hud_exp_label = label("Lv.0 EXP", Vector2(36, 126), Vector2(82, 28), 19,
		Color(1, 0.88, 0.55), HORIZONTAL_ALIGNMENT_LEFT)
	var exp_bg := ColorRect.new()
	_place(exp_bg, Rect2(118, 132, 474, 16))
	exp_bg.color = Color(0.28, 0.26, 0.24, 0.9)
	ui_layer.add_child(exp_bg)
	hud_exp_fg = ColorRect.new()
	_place(hud_exp_fg, Rect2(120, 134, 470, 12))
	hud_exp_fg.color = Color(0.95, 0.75, 0.25)
	ui_layer.add_child(hud_exp_fg)
	hud_exp_text = label("0/45", Vector2(604, 126), Vector2(84, 28), 18,
		C_CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	var prog0 := GameData.xp_progress(int(data.get("xp", 0)))
	exp_display_frac = float(prog0[1]) / float(prog0[2])
	if stage["world"] == "boss":
		# meter Dimensional Teleport: label | bar | persen (menggantikan
		# bar HP boss; penuh = portal dimensional terbuka)
		panel_wood(Rect2(16, 172, 688, 46), 12)
		label("DIMENSIONAL", Vector2(32, 179), Vector2(150, 32), 20,
			Color(0.75, 0.92, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
		var bg := ColorRect.new()
		_place(bg, Rect2(190, 182, 394, 26))
		bg.color = Color(0, 0, 0, 0.6)
		ui_layer.add_child(bg)
		boss_bar_fg = ColorRect.new()
		_place(boss_bar_fg, Rect2(193, 185, 388, 20))
		boss_bar_full_w = boss_bar_fg.size.x
		boss_bar_fg.color = Color(0.45, 0.80, 1.0)
		ui_layer.add_child(boss_bar_fg)
		boss_bar_label = label("0%", Vector2(596, 179), Vector2(92, 32), 20,
			Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	# toast bawah: panel 1112..1224, label inset 24 horiz / 12 vert
	hud_toast_bg = panel(Rect2(24, 1112, 672, 112), Color(0.08, 0.07, 0.09, 0.95), 18)
	hud_toast_bg.visible = false
	hud_toast = label("", Vector2(48, 1124), Vector2(624, 88), 24, C_PAPER)
	hud_toast.clip_text = true
	hud_toast.visible = false
	var prompt_y := 230.0 if stage["world"] == "boss" else 176.0
	var prompt_bg := panel(Rect2(52, prompt_y, 616, 86),
		Color(0.08, 0.07, 0.1, 0.96), 18)
	prompt_bg.visible = false
	# prompt 2 baris fs23: inset 24 horiz / 13 vert dari border panel
	hud_prompt = label("", Vector2(76, prompt_y + 13), Vector2(568, 60), 23,
		Color(1, 0.95, 0.7))
	hud_prompt.visible = false
	hud_prompt.set_meta("bg", prompt_bg)
	# Tombol skill strip kanan x592..700 (margin tepi 20px, QC v0.11 s1):
	# tepi jalan, jadi lajur kanan + obstacle (tepi maks ~614) bebas.
	# Alpha dinaikkan 0,70->0,88 (QC siklus 1: prop tembus mengganggu
	# kontras label) dan label dipaksa terpusat dengan margin konten
	# simetris kecil agar label tidak mepet border.
	# Slot skill tetap (gerak/perisai/pengalih) agar node yang diambil
	# lewat draft tengah rute langsung muncul di slotnya. Label
	# "Teleport"/"Pengalih" fs19 muat tombol 104px dgn padding >=10.
	skill_labels.clear()
	if stage["world"] != "real":
		var tp := has_teleport()
		skill_buttons["move"] = _skill_button("move",
			"Teleport" if tp else "Dash", Rect2(592, 692, 108, 112),
			use_move_skill, Color(C_PURPLE, 0.92) if tp else Color(C_BLUE, 0.92),
			"btn_teleport" if tp else "")
		skill_buttons["move"].visible = has_skill_node("dash_porter") or tp
		skill_buttons["shield"] = _skill_button("shield", "Perisai",
			Rect2(592, 812, 108, 112), use_shield, Color(C_GREEN, 0.92),
			"btn_perisai")
		skill_buttons["shield"].visible = has_skill_node("perisai_paket")
		skill_buttons["decoy"] = _skill_button("decoy", "Pengalih",
			Rect2(592, 932, 108, 112), use_decoy,
			Color(C_BROWN, 0.92), "btn_pengalih")
		skill_buttons["decoy"].visible = has_skill_node("lempar_pengalih")
		if int(stage.get("id", 0)) in [5, 10, 15]:
			# Dash strip kiri khusus arena golem: menunggu cooldown
			# teleport (asli/pinjaman) Heri tetap bisa dash. Muncul
			# hanya saat arena + punya Dash belum berevolusi.
			skill_buttons["arena_dash"] = _skill_button("arena_dash", "Dash",
				Rect2(20, 692, 108, 112), _use_dash,
				Color(C_BLUE, 0.92), "btn_dash_v11")
			skill_buttons["arena_dash"].visible = false
	for key in skill_buttons.keys():
		var sb_btn: Button = skill_buttons[key]
		sb_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		for state in ["normal", "hover", "pressed", "disabled"]:
			var sbx := sb_btn.get_theme_stylebox(state) as StyleBoxFlat
			if sbx:
				sbx.content_margin_left = 6
				sbx.content_margin_right = 6
	_update_hud()


func _update_hud() -> void:
	if hud_top == null:
		return
	var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
	if stage["world"] == "boss":
		hud_top.text = "Stage 20 — Istana Raja Iblis"
		# teks fase mengikuti cutscene nyata (QC v0.11 s1: fase
		# gunung tidak lagi terbaca "portal terbuka")
		hud_mid.text = "Bertahan! Hindari serangan Raja Iblis" \
			if boss_cutscene == "" else \
			("Portal terbuka — pasukan kerajaan tiba!" \
			if boss_cutscene == "portal" else \
			("Pasukan kerajaan menahan pasukan iblis!" \
			if boss_cutscene == "war" else \
			"Gunung menindih Raja Iblis!"))
		if boss_bar_fg:
			boss_bar_fg.size.x = boss_bar_full_w \
				* clampf(dim_meter, 0.0, 100.0) / 100.0
			boss_bar_fg.color = Color(0.75, 0.55, 1.0) if dim_meter >= 99.5 \
				else Color(0.45, 0.80, 1.0)
		if boss_bar_label:
			boss_bar_label.text = "%d%%" % int(clampf(dim_meter, 0.0, 100.0))
	elif midboss_active:
		hud_top.text = arena_hud_title()
		hud_mid.text = arena_hud_progress() if arena_kind != "golem" else "Teleport lewati golem: %d/3%s" % [midboss_teleports,
			"  •  pinjaman*" if midboss_loan else ""]
	else:
		var remain := maxf(float(stage["distance"]) - distance_done, 0.0)
		hud_top.text = "%s %s" % ["Harian" if is_daily else "Stage %d" % int(stage["id"]),
			stage["title"]]
		if str(stage["event"]) == "cod":
			# label tipe paket diganti COD agar baris tidak wrap
			# menimpa bar Kondisi (terlihat di staging stage 17)
			hud_mid.text = "%d dtk  •  %d m  •  Koin %d  •  COD %d/3" % \
				[int(ceil(time_left)), int(remain), coins_collected, cod_coins]
		else:
			hud_mid.text = "%d dtk  •  %d m  •  %s  •  Koin %d" % \
				[int(ceil(time_left)), int(remain), ptype["label"],
				coins_collected]
	if hud_stamina_fg:
		hud_stamina_fg.size.x = stamina_full_w * clampf(stamina / max_stamina(), 0.0, 1.0)
	if skill_buttons.has("move"):
		var move_vis := has_skill_node("dash_porter") or has_teleport() \
			or (midboss_active and arena_kind == "golem")
		skill_buttons["move"].visible = move_vis
		if skill_labels.has("move"):
			skill_labels["move"].visible = move_vis
			if midboss_active and arena_kind == "golem":
				skill_labels["move"].text = ("Teleport*" if midboss_loan \
						else "Teleport") if teleport_cd <= 0.0 \
					else "Teleport %ds" % int(ceil(teleport_cd))
			else:
				skill_labels["move"].text = ("Teleport" if teleport_cd <= 0.0 \
						else "Teleport %ds" % int(ceil(teleport_cd))) if has_teleport() \
					else ("Dash" if stamina >= dash_cost() \
					else "Dash %d" % int(stamina))
	if skill_buttons.has("move"):
		# ikon mengikuti fungsi nyata tombol: Dash chevron /
		# Teleport pusaran / Teleport* pinjaman ber-badge segel emas
		var want_icon := "btn_teleport_loan" if (midboss_active
			and arena_kind == "golem" and midboss_loan) else \
			("btn_teleport" if (has_teleport() or (midboss_active
				and arena_kind == "golem")) else "btn_dash_v11")
		var move_btn: Button = skill_buttons["move"]
		if str(move_btn.get_meta("icon_name", "")) != want_icon \
				and textures_v8.has(want_icon) \
				and move_btn.has_meta("icon_node") \
				and move_btn.get_meta("icon_node") != null:
			var atlas := AtlasTexture.new()
			atlas.atlas = textures_v8[want_icon]
			atlas.region = Rect2(0, 0, 256, 256)
			(move_btn.get_meta("icon_node") as TextureRect).texture = atlas
			move_btn.set_meta("icon_name", want_icon)
	if skill_buttons.has("arena_dash"):
		var ad_vis := midboss_active and arena_kind == "golem" and has_skill_node("dash_porter") \
			and not has_teleport()
		skill_buttons["arena_dash"].visible = ad_vis
		if skill_labels.has("arena_dash"):
			skill_labels["arena_dash"].visible = ad_vis
	if skill_buttons.has("shield"):
		var shield_vis := has_skill_node("perisai_paket")
		skill_buttons["shield"].visible = shield_vis
		if skill_labels.has("shield"):
			skill_labels["shield"].visible = shield_vis
			skill_labels["shield"].text = "Perisai" if shield_cd <= 0.0 \
				else "Perisai %ds" % int(ceil(shield_cd))
	if skill_buttons.has("decoy"):
		var decoy_vis := has_skill_node("lempar_pengalih")
		skill_buttons["decoy"].visible = decoy_vis
		if skill_labels.has("decoy"):
			skill_labels["decoy"].visible = decoy_vis
			skill_labels["decoy"].text = "Pengalih" if throw_cd <= 0.0 \
				else "Pengalih %ds" % int(ceil(throw_cd))
	if boss_cutscene != "":
		for key in skill_buttons.keys():
			(skill_buttons[key] as Button).visible = false
			if skill_labels.has(key):
				(skill_labels[key] as Label).visible = false
	for key in skill_buttons.keys():
		var sbtn: Button = skill_buttons[key]
		for meta_key in ["icon_node", "glow_node"]:
			if sbtn.has_meta(meta_key) and sbtn.get_meta(meta_key) != null:
				(sbtn.get_meta(meta_key) as Control).visible = sbtn.visible \
					and not draft_open
	if hud_exp_fg:
		var prog := GameData.xp_progress(int(data.get("xp", 0)))
		hud_exp_label.text = "Lv.%d EXP" % int(prog[0])
		hud_exp_text.text = "%d/%d" % [int(prog[1]), int(prog[2])]
		var target_frac := float(prog[1]) / float(prog[2])
		exp_display_frac = lerpf(exp_display_frac, target_frac, 0.35)
		if absf(exp_display_frac - target_frac) < 0.01:
			exp_display_frac = target_frac
		hud_exp_fg.size.x = 470.0 * clampf(exp_display_frac, 0.0, 1.0)
		# berkedip emas saat ada draft menunggu / bar nyaris penuh
		var flash := int(data.get("pending_levelups", 0)) > 0 \
			and int(time_alive * 3.0) % 2 == 0
		hud_exp_fg.color = Color(1.0, 0.9, 0.4) if flash \
			else Color(0.95, 0.75, 0.25)
	if hud_bar_fg:
		hud_bar_fg.size.x = bar_full_w * clampf(condition, 0.0, 100.0) / 100.0
		# Kondisi: teal sehat -> emas waspada -> amber-oranye kritis
		hud_bar_fg.color = C_TEAL_L if condition > 55 else (C_GOLD if condition > 28 else C_AMBER)


func show_pause() -> void:
	if screen != "game" or finished or paused or draft_open:
		return
	paused = true
	if engine_player.playing:
		engine_player.stream_paused = true
	pause_child_start = ui_layer.get_child_count()
	panel(Rect2(104, 372, 512, 452), C_PAPER)
	label("II JEDA", Vector2(128, 396), Vector2(464, 64), 48, C_RED_D)
	button("▶ Lanjut", Rect2(164, 484, 392, 84), resume_game, C_GREEN, 34)
	button("↻ Ulangi Stage", Rect2(164, 588, 392, 84), func() -> void:
		discard_route_exp()
		if is_daily:
			start_daily()
		else:
			start_stage(int(stage["id"])), C_BLUE, 32)
	button("Menu Utama", Rect2(164, 692, 392, 84), func() -> void:
		discard_route_exp()
		show_menu(), C_BROWN, 32)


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


func discard_route_exp() -> void:
	# Quit/restart dari jeda: EXP menghindar rute ini yang belum dikomit
	# finish_stage dibuang, kecuali yang sudah melewati draft tengah
	# rute (node pilihan tetap dimiliki, xp_commit_floor maju saat itu).
	if route_settled or screen != "game":
		return
	if int(data.get("xp", 0)) > xp_commit_floor:
		data["xp"] = xp_commit_floor
		save_game()
	route_dodge_exp = 0


func award_dodge_exp(category: String, o: Dictionary) -> int:
	# Satu pintu pembayaran EXP menghindar: kategori tertinggi per musuh
	# (exp_state claimed), soft/hard cap, pengali pengulangan, cap
	# kumulatif stage belum first-clear, popup, komit xp, cek level up.
	if str(o.get("exp_state", "")) == "claimed":
		return 0
	o["exp_state"] = "claimed"
	var cap := GameData.DODGE_BOSS_CAP if str(stage.get("world", "")) == "boss" \
		else GameData.DODGE_HARD_CAP
	var amount := GameData.dodge_exp(category, str(o.get("kind", "")),
		route_dodge_exp, route_exp_mult, cap)
	if amount > 0 and not is_daily and not route_first_clear:
		pass  # replay: pengali 0,3 sudah diterapkan
	elif amount > 0 and not is_daily and route_first_clear:
		var cum := int((data.get("stage_dodge_exp", {}) as Dictionary) \
			.get(str(int(stage.get("id", 0))), 0))
		amount = mini(amount,
			maxi(GameData.DODGE_STAGE_UNCLEARED_CAP - cum - route_dodge_exp, 0))
	if amount <= 0:
		return 0
	if str(stage.get("world", "")) == "boss" and boss_cutscene == "":
		# Meter aktif: nyaris/sempurna mempercepat jauh di atas pasif.
		var meter_gain: float = {"clean": 1.0, "near": 2.5,
			"perfect": 5.0, "dash": 3.0, "teleport": 3.0}.get(category, 0.0)
		dim_meter = minf(dim_meter + meter_gain, 100.0)
	route_dodge_exp += amount
	var level_before := level()
	data["xp"] = int(data.get("xp", 0)) + amount
	save_game()
	# efek kategori
	if category == "perfect":
		o["react_timer"] = 0.5
		o["react_kind"] = "surprise"
		if str(stage.get("world", "")) == "boss":
			boss_hit_react = maxf(boss_hit_react, 0.45)
		perfect_dodges += 1
		perfect_chain.append(elapsed)
		perfect_chain = perfect_chain.filter(
			func(t: float) -> bool: return elapsed - t <= 10.0)
		if has_skill_node("tak_terpegang") and perfect_chain.size() >= 3 \
				and negation_cd <= 0.0 and not negation_ready:
			negation_ready = true
			floater("TAK TERPEGANG SIAP!", Vector2(player_x, PLAYER_Y - 220.0),
				Color(0.75, 1.0, 0.85), 26)
		if has_skill_node("bayangan_paket"):
			invuln = maxf(invuln, 0.60)
			burst_timer = 1.0
		if slowmo_cd <= 0.0:
			slowmo_timer = 0.60 if has_skill_node("insting_kurir") else 0.45
			slowmo_cd = 3.0
		play_sound("perfect", 0.0)
	elif category == "near":
		play_sound("swipe", 1.0)
		near_misses += 1
	if has_skill_node("refleks_nyaris") and reflex_cd <= 0.0 \
			and category in ["near", "perfect"]:
		stamina = minf(stamina + (14.0 if category == "perfect" else 8.0),
			max_stamina())
		reflex_cd = 2.0
	# popup tergabung: kejadian beruntun dalam 0,35 dtk jadi satu floater
	var labels := {"clean": "", "near": " Nyaris", "perfect": " Nyaris Sempurna!",
		"dash": " Dash!", "teleport": " Teleport!"}
	exp_popup_amount += amount
	if category != "clean" or exp_popup_label == "":
		exp_popup_label = str(labels.get(category, ""))
	exp_popup_color = Color(0.55, 0.98, 0.92) if category == "perfect" \
		else (Color(1, 0.9, 0.45) if category != "clean" \
		else Color(0.85, 0.88, 0.75, 0.85))
	exp_popup_timer = 0.35
	_update_hud()
	var gained := level() - level_before
	if gained > 0:
		queue_levelups(gained)
	return amount


func flush_exp_popup() -> void:
	if exp_popup_amount <= 0:
		return
	var fs := 34 if "Sempurna" in exp_popup_label else 28
	if exp_popup_label == "":
		fs = 24
	# QC v0.9: teks EXP jangan menimpa musuh — geser horizontal
	# menjauhi obstacle terdekat di zona popup, clamp dalam layar.
	var fx := player_x
	var fy := PLAYER_Y - 170.0
	for o in obstacles:
		if bool(o.get("hit", false)) or bool(o.get("passed", false)):
			continue
		var ox := float(o.get("x", LANES[int(o["lane"])]))
		if absf(float(o["y"]) - fy) < 190.0 and absf(ox - fx) < 210.0:
			fx = ox + (230.0 if fx >= ox else -230.0)
	fx = clampf(fx, 200.0, 520.0)
	floater("+%d EXP%s" % [exp_popup_amount, exp_popup_label],
		Vector2(fx, fy), exp_popup_color, fs)
	exp_popup_amount = 0
	exp_popup_label = ""
	exp_popup_timer = 0.0


func queue_levelups(n: int) -> void:
	# Level up tengah rute: draft langsung (pause). Di >=95% jarak atau
	# boss: ditunda ke layar hasil agar klimaks tidak dipotong menu.
	data["pending_levelups"] = int(data.get("pending_levelups", 0)) + n
	save_game()
	if screen != "game" or finished:
		return
	var dist := float(stage.get("distance", 0.0))
	var near_end := dist > 0.0 and distance_done >= dist * 0.95
	if str(stage.get("world", "")) == "boss" or near_end or midboss_active:
		toast("Naik level! Pilih skill sesudah rute selesai.", 3.0, true)
		return
	flush_exp_popup()
	show_draft("game")


func move_lane(dir: int) -> void:
	if screen != "game" or paused or finished or boss_cutscene != "" \
			or midboss_escape_t >= 0.0:
		return
	var target := clampi(lane + dir, 0, 2)
	if target != lane:
		lane = target
		last_lane_change = elapsed
		play_sound("swipe", -8.0)


func use_move_skill() -> void:
	# Satu tombol skill gerak, dua tahap evolusi. Di arena golem
	# tombol ini selalu teleport (asli atau pinjaman segel gerbang);
	# Dash arena ada di strip kiri selama cooldown.
	if boss_cutscene != "" or midboss_escape_t >= 0.0:
		return
	if (midboss_active and arena_kind == "golem") or has_teleport():
		_use_teleport()
	else:
		_use_dash()


func _use_dash() -> void:
	# Tahap awal: melaju kebal sesaat. Setelah node teleportasi
	# diambil jalur ini tidak lagi aktif.
	if not has_skill_node("dash_porter") or has_teleport() \
			or boss_cutscene != "" or midboss_escape_t >= 0.0:
		return
	if dash_timer > 0.0:
		return
	if stamina < dash_cost():
		toast("Stamina kurang untuk Dash (butuh %d)." % int(dash_cost()), 2.2, true)
		return
	stamina -= dash_cost()
	dash_timer = DASH_TIME
	dash_through_count = 0
	trail_timer = 0.0
	invuln = maxf(invuln, DASH_TIME)
	play_sound("swipe")


func _use_teleport() -> void:
	# Tahap evolusi: blink seketika ke depan, TANPA meluncur.
	# Dunia digeser relatif terhadap Heri (kamera mengikuti blink):
	# entitas turun sejauh blink, jarak tempuh maju setara, sehingga
	# Heri mendarat di belakang rintangan terdekat di lajurnya dan
	# tidak pernah keluar area main/boss (posisi layar tetap).
	if finished or boss_cutscene != "" or midboss_escape_t >= 0.0:
		return
	if midboss_active and arena_kind == "golem":
		_use_arena_teleport()
		return
	if not has_teleport():
		return
	if teleport_cd > 0.0:
		toast("Teleportasi cooldown %d detik lagi." % int(ceil(teleport_cd)), 2.2, true)
		return
	if stamina < teleport_cost():
		toast("Stamina kurang untuk Teleportasi (butuh %d)." % int(teleport_cost()), 2.2, true)
		return
	stamina -= teleport_cost()
	teleport_cd = teleport_cooldown()
	teleport_timer = teleport_invuln_time()
	invuln = maxf(invuln, teleport_invuln_time())
	teleport_refund_ready = has_skill_node("jejak_portal")
	var shift := TELEPORT_PX
	var nearest_y := -1.0e9
	for o in obstacles:
		if int(o["lane"]) == lane and not bool(o["hit"]) \
				and not bool(o["passed"]) and float(o["y"]) < PLAYER_Y:
			nearest_y = maxf(nearest_y, float(o["y"]))
	if nearest_y > -1.0e8:
		# Mendarat di belakang rintangan itu (batas passed +110),
		# diperpanjang dari blink dasar sampai maks TELEPORT_MAX_PX.
		shift = clampf(PLAYER_Y + 140.0 - nearest_y, TELEPORT_PX, TELEPORT_MAX_PX)
	# Teleport-through: musuh se-lajur di rentang blink yang ditembus
	# membayar EXP (maks 3); lajur lain yang ikut bergeser tidak.
	var through: Array = []
	for o in obstacles:
		if int(o["lane"]) == lane and not bool(o["hit"]) \
				and not bool(o["passed"]) \
				and float(o["y"]) >= PLAYER_Y - TELEPORT_MAX_PX \
				and float(o["y"]) < PLAYER_Y \
				and float(o.get("decoy_timer", 0.0)) <= 0.0:
			through.append(o)
	through.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["y"]) > float(b["y"]))
	var through_paid := 0
	for o in through:
		if through_paid >= 3:
			break
		if award_dodge_exp("teleport", o) > 0:
			through_paid += 1
	if through_paid > 0 and teleport_refund_ready:
		teleport_refund_ready = false
		stamina = minf(stamina + 20.0, max_stamina())
		floater("+20 stamina", Vector2(player_x, PLAYER_Y - 205.0),
			Color(0.55, 0.9, 1.0), 24)
	for o in obstacles:
		if bool(o.get("static_arena", false)):
			continue  # bos kecil arena tidak ikut bergeser blink
		o["y"] = float(o["y"]) + shift
		if float(o["y"]) > PLAYER_Y + 110.0:
			o["passed"] = true  # dilewati blink, bukan near-miss
		pose_obstacle(o, 0.0)
	for pk in pickups:
		pk["y"] = float(pk["y"]) + shift
		pose_pickup(pk)
	if str(stage.get("world", "")) != "boss" and float(stage.get("distance", 0.0)) > 0.0:
		var meters := shift * float(stage["speed"]) / _entity_speed()
		distance_done = minf(distance_done + meters, float(stage["distance"]))
	# Portal asal dibatasi 225px di bawah Heri agar tetap terbaca di
	# layar; blink penuh 300-460px menaruh titik asal di luar bawah
	# layar. Dua cincin kecil berjarak (QC v0.7 siklus 1: cincin asal/
	# tujuan masih menyatu vertikal + afterimage bertumpuk rintangan).
	_spawn_teleport_fx(Vector2(player_x, PLAYER_Y + 225.0),
		Vector2(player_x, PLAYER_Y))
	play_sound("portal", -2.0)
	_update_hud()


func _spawn_teleport_fx(origin: Vector2, dest: Vector2) -> void:
	# Cincin sihir tegak (elips) + partikel di asal DAN tujuan,
	# afterimage pose heri_dash tertinggal di titik asal.
	for pos in [origin, dest]:
		# alas glow elips agar portal terbaca di atas tanah cokelat
		var glow := Polygon2D.new()
		var pts := PackedVector2Array()
		for gi in 28:
			var ga := TAU * float(gi) / 28.0
			pts.append(Vector2(cos(ga) * 30.0, sin(ga) * 42.0))
		glow.polygon = pts
		glow.color = Color(0.35, 0.80, 1.0, 0.34) if pos == dest \
			else Color(0.70, 0.42, 1.0, 0.34)
		glow.position = pos
		fx_layer.add_child(glow)
		teleport_fx.append({"node": glow, "t": 0.0, "kind": "glow"})
		var ring := Sprite2D.new()
		if textures_v6.has("boss_magic_ring"):
			ring.texture = textures_v6["boss_magic_ring"]
			ring.scale = Vector2(0.12, 0.17)
		else:
			ring.texture = textures["core_ring"]
			ring.scale = Vector2(0.38, 0.53)
		ring.position = pos
		ring.modulate = Color(0.80, 1.20, 1.40, 1.0)
		fx_layer.add_child(ring)
		teleport_fx.append({"node": ring, "t": 0.0, "kind": "ring",
			"base_scale": ring.scale})
		for i in 14:
			var ang := TAU * float(i) / 14.0 + randf_range(-0.15, 0.15)
			var spark := Polygon2D.new()
			var r := randf_range(6.0, 10.0)
			spark.polygon = PackedVector2Array([Vector2(0, -r), Vector2(r * 0.55, 0),
				Vector2(0, r), Vector2(-r * 0.55, 0)])
			spark.color = [Color(0.45, 0.9, 1.0), Color(0.75, 0.55, 1.0),
				Color(1.0, 0.85, 0.4)][i % 3]
			spark.position = pos + Vector2(cos(ang) * 27.0, sin(ang) * 39.0)
			fx_layer.add_child(spark)
			teleport_fx.append({"node": spark, "t": 0.0, "kind": "spark",
				"vel": Vector2(cos(ang), sin(ang)) * randf_range(40.0, 85.0)})
	var ghost := Sprite2D.new()
	ghost.texture = textures_canon.get("heri_dash")
	ghost.scale = Vector2.ONE * float(player_rig.get("base_scale", 0.27)) * 0.82
	# afterimage digeser dari titik asal + pudar cepat: rintangan yang
	# baru dilewati mendarat di PLAYER_Y+140, tidak bertumpuk persis
	ghost.position = origin + Vector2(-46.0, 10.0)
	ghost.modulate = Color(0.70, 1.10, 1.30, 0.50)
	fx_layer.add_child(ghost)
	ghosts.append({"node": ghost, "t": 0.0, "a0": 0.50, "fade": 2.2})


func use_shield() -> void:
	if not has_skill_node("perisai_paket") or shield_active:
		return
	if shield_cd > 0.0:
		toast("Perisai cooldown %d detik lagi." % int(ceil(shield_cd)), 2.2, true)
		return
	if stamina < shield_cost():
		toast("Stamina kurang untuk Perisai (butuh %d)." % int(shield_cost()), 2.2, true)
		return
	stamina -= shield_cost()
	shield_active = true
	shield_cd = shield_cooldown()
	play_sound("upgrade")
	toast("Perisai paket aktif!")


func use_decoy() -> void:
	# Lempar Pengalih: paket kosong mengalihkan musuh terdekat di lajur
	# Heri 2,5 dtk. Tidak menghancurkan, tanpa koin/EXP (skill kabur).
	if not has_skill_node("lempar_pengalih"):
		return
	if throw_cd > 0.0:
		toast("Pengalih cooldown %d detik lagi." % int(ceil(throw_cd)), 2.2, true)
		return
	if stamina < 25.0:
		toast("Stamina kurang untuk Pengalih (butuh 25).", 2.2, true)
		return
	var best: Dictionary = {}
	for o in obstacles:
		if int(o["lane"]) == lane and float(o["y"]) > 200.0 \
				and float(o["y"]) < PLAYER_Y - 60.0 and not bool(o["hit"]) \
				and float(o.get("decoy_timer", 0.0)) <= 0.0:
			if best.is_empty() or float(o["y"]) > float(best["y"]):
				best = o
	if best.is_empty():
		toast("Tidak ada musuh di depan lajumu.", 2.2, true)
		return
	throw_cd = 6.0
	stamina -= 25.0
	play_sound("throw")
	var proj := Sprite2D.new()
	proj.texture = textures["package_mendesak"]
	proj.position = Vector2(player_x, PLAYER_Y - 90.0)
	proj.scale = Vector2.ONE * 0.55
	fx_layer.add_child(proj)
	# Target TIDAK ditandai doomed: musuh tetap bisa menabrak Heri
	# sampai proyektil benar-benar tiba (homing ke posisi target terkini).
	projectiles.append({"node": proj, "kind": "decoy", "target": best})
	toast("Paket pengalih meluncur!")


func _process(delta: float) -> void:
	time_alive += delta
	_refresh_music(delta)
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
	if draft_lock_timer > 0.0:
		draft_lock_timer = maxf(draft_lock_timer - delta, 0.0)
	if resume_timer > 0.0 and not freeze:
		resume_timer -= delta
		if resume_timer <= 0.0:
			paused = false
			if resume_label and is_instance_valid(resume_label):
				resume_label.queue_free()
			resume_label = null
	if exp_popup_timer > 0.0:
		exp_popup_timer -= delta
		if exp_popup_timer <= 0.0:
			flush_exp_popup()
	slowmo_cd = maxf(slowmo_cd - delta, 0.0)
	# Slow-mo perfect dodge: delta gameplay lokal x0,35; UI/floater/
	# toast/audio tetap waktu nyata (bukan Engine.time_scale).
	var game_delta := delta
	if slowmo_timer > 0.0 and screen == "game" and not paused:
		slowmo_timer = maxf(slowmo_timer - delta, 0.0)
		game_delta = delta * 0.35
	if screen == "game" and not paused and not finished and not freeze:
		_update_game(game_delta)
	if screen == "story" and story_id == "shot" and not freeze:
		story_timer += delta
		_update_shot_cutscene()
		var durations := [999.0, 999.0, 1.4, 999.0, 1.7]
		if story_step < durations.size() and story_timer >= durations[story_step]:
			_advance_story()
	# Stage biasa: Heri auto-maju, kamera tetap -> dunia/lajur berjalan
	# SECEPAT pendekatan lawan diam (_entity_speed), bukan lawan mengejar.
	# Arena bos 5/10/15 + boss 20: Heri dodge di tempat, dunia berhenti.
	if screen == "game" and not paused and not finished and not freeze \
			and not midboss_active and boss_cutscene == "" \
			and str(stage.get("world", "")) != "boss":
		scroll_offset += game_delta * _entity_speed()
	if screen in ["menu", "map", "how", "shop", "tree", "game", "story", "result"]:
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
		var a0 := float(g.get("a0", 0.4))
		gn.modulate.a = clampf(a0 - float(g["t"]) * float(g.get("fade", 0.9)), 0.0, a0)
		if gn.modulate.a <= 0.0:
			done.append(g)
	for g in done:
		(g["node"] as Node).queue_free()
		ghosts.erase(g)
	done.clear()
	for fx in teleport_fx:
		fx["t"] = float(fx["t"]) + delta
		var ft := float(fx["t"])
		if str(fx["kind"]) == "glow":
			var gn2 := fx["node"] as Polygon2D
			gn2.scale = Vector2.ONE * (1.0 + ft * 0.9)
			gn2.modulate.a = clampf(1.0 - ft * 2.1, 0.0, 1.0)
		elif str(fx["kind"]) == "ring":
			var rn := fx["node"] as Sprite2D
			var bs: Vector2 = fx["base_scale"]
			rn.scale = bs * (1.0 + ft * 1.1)
			rn.modulate.a = clampf(0.95 - ft * 2.1, 0.0, 0.95)
		else:
			var sn := fx["node"] as Polygon2D
			sn.position += (fx["vel"] as Vector2) * delta
			sn.rotation += delta * 6.0
			sn.modulate.a = clampf(1.0 - ft * 2.2, 0.0, 1.0)
		if ft > 0.5:
			done.append(fx)
	for fx in done:
		(fx["node"] as Node).queue_free()
		teleport_fx.erase(fx)
	done.clear()
	for pr in projectiles:
		var pn := pr["node"] as Sprite2D
		pn.rotation += delta * 14.0
		var dest := Vector2.ZERO
		var valid := true
		var tgt0: Dictionary = pr.get("target", {})
		if tgt0.is_empty() or not obstacles.has(tgt0) or bool(tgt0.get("hit", false)) \
					or float(tgt0["y"]) > PLAYER_Y + 40.0:
			valid = false
		else:
			# homing ringan: kejar posisi target SAAT INI, bukan posisi lama
			dest = Vector2(float(tgt0.get("x", LANES[int(tgt0["lane"])])),
				float(tgt0["y"]))
		if not valid:
			done.append(pr)
			continue
		var speed_px := 920.0
		pn.position = pn.position.move_toward(dest, speed_px * delta)
		var arc := clampf(pn.position.distance_to(dest) / 420.0, 0.0, 1.0)
		pn.scale = Vector2.ONE * (0.55 + 0.35 * sin(arc * PI))
		if pn.position.distance_to(dest) <= 30.0:
			done.append(pr)
	for pr in done:
		(pr["node"] as Node).queue_free()
		projectiles.erase(pr)
		var tgt: Dictionary = pr.get("target", {})
		if not tgt.is_empty() and obstacles.has(tgt) and not bool(tgt.get("hit", false)):
			tgt["decoy_timer"] = 2.5
			tgt["react_timer"] = 0.5
			tgt["react_kind"] = "surprise"
			tgt["exp_state"] = "void"  # teralihkan tidak membayar EXP
			floater("TERALIHKAN!", Vector2(float(tgt.get("x", LANES[int(tgt["lane"])])),
				float(tgt["y"]) - 90.0), Color(1.0, 0.85, 0.4), 26)
			play_sound("coin", -6.0)


func _update_game(delta: float) -> void:
	elapsed += delta
	invuln = maxf(invuln - delta, 0.0)
	shield_cd = maxf(shield_cd - delta, 0.0)
	throw_cd = maxf(throw_cd - delta, 0.0)
	dash_timer = maxf(dash_timer - delta, 0.0)
	teleport_cd = maxf(teleport_cd - delta, 0.0)
	teleport_timer = maxf(teleport_timer - delta, 0.0)
	shake = maxf(shake - delta * 3.0, 0.0)
	stamina = minf(stamina + 9.0 * delta, max_stamina())
	slow_timer = maxf(slow_timer - delta, 0.0)
	reflex_cd = maxf(reflex_cd - delta, 0.0)
	burst_timer = maxf(burst_timer - delta, 0.0)
	negation_cd = maxf(negation_cd - delta, 0.0)
	# gerak lajur (langkah_seribu +15%; badan_licin meringankan hujan)
	var lane_speed := 1150.0 * (1.0 + upgrade_level("sepatu") * 0.12)
	if has_skill_node("langkah_seribu"):
		lane_speed *= 1.15
	if str(stage["event"]) == "rain":
		lane_speed *= 0.80 if has_skill_node("badan_licin") else 0.65
	player_x = move_toward(player_x, LANES[lane], lane_speed * delta)
	hit_react = maxf(hit_react - delta * 2.6, 0.0)
	boss_hit_react = maxf(boss_hit_react - delta * 2.2, 0.0)
	boss_attack_pose = maxf(boss_attack_pose - delta, 0.0)
	# kecepatan siklus animasi mengikuti kecepatan gerak game
	var move_speed := float(stage.get("speed", 18.0))
	if overweight_penalty():
		move_speed *= 0.92
	if slow_timer > 0.0:
		move_speed *= 0.55
	if dash_timer > 0.0:
		move_speed *= 1.55
	if burst_timer > 0.0:
		move_speed *= 1.25
	if stage["world"] == "boss":
		move_speed = 13.0 + absf(LANES[lane] - player_x) * 0.05
	anim_phase += delta * move_speed * 0.55
	update_lean(delta)
	if player_node and not player_rig.is_empty():
		player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
		# burst hanya Dash; kedatangan teleport pose run skala normal
		# (QC v0.7 siklus 1: pose dash berskala besar saat mendarat)
		pose_rig(player_rig, "run", anim_phase, lean, hit_react,
			dash_timer > 0.0)
		var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 10.0
		player_node.position += sh
		# kedip kebal biasa; saat blink portal yang bicara, Heri utuh
		player_node.modulate.a = 0.45 if invuln > 0.0 and teleport_timer <= 0.0 \
			and int(time_alive * 14) % 2 == 0 else 1.0
		if shield_active:
			player_node.modulate = Color(0.75, 0.95, 1.15, player_node.modulate.a)
		elif hit_react <= 0.0:
			player_node.modulate = Color(1, 1, 1, player_node.modulate.a)
	if dash_timer > 0.0 and player_node:
		trail_timer -= delta
		if trail_timer <= 0.0:
			trail_timer = 0.05
			var ghost := Sprite2D.new()
			ghost.texture = textures_canon.get("heri_dash")
			ghost.scale = Vector2.ONE * float(player_rig.get("base_scale", 0.27))
			ghost.position = player_node.position + Vector2(0, 20)
			ghost.modulate = Color(0.55, 0.95, 0.90, 0.4)
			fx_layer.add_child(ghost)
			ghosts.append({"node": ghost, "t": 0.0})
	if stage["world"] == "boss":
		_update_boss(delta)
	elif midboss_active:
		_update_midboss(delta)
	else:
		_update_delivery(delta)
	_update_entities(delta)
	_update_hud()


func _update_delivery(delta: float) -> void:
	var speed := float(stage["speed"])
	if overweight_penalty():
		speed *= 0.92
	if slow_timer > 0.0:
		speed *= 0.55
	if dash_timer > 0.0:
		speed *= 1.55
	if burst_timer > 0.0:
		speed *= 1.25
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
		elif arena_boss_for_stage(int(stage.get("id", 0))) != "" and not midboss_active:
			# Bos kecil 5/15 + bos besar 10 di ujung rute stage itu.
			# Bos kecil tanpa wajib teleport (dash/menghindar cukup);
			# golem 10 blink 3x (pinjaman bila node belum dimiliki).
			# Timer dibekukan selama arena (adil), kondisi tetap jalan.
			_start_midboss()
			return
		else:
			finish_stage(true, "")
			return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = float(stage["spawn"]) * randf_range(0.85, 1.2)
		var before_spawn := obstacles.size()
		spawn_obstacle()
		# Pola berpasangan di stage lanjut: dua lajur terisi, satu selalu
		# bebas. Golem tidak pernah spawn berpasangan (badan lebar).
		var sid := int(stage.get("id", 0))
		var pair_chance := 0.35 if sid >= 16 else (0.25 if sid >= 11 else 0.0)
		if obstacles.size() > before_spawn and pair_chance > 0.0 \
				and rng.randf() < pair_chance \
				and str(obstacles[obstacles.size() - 1]["kind"]) != "golem":
			var used_lane := int(obstacles[obstacles.size() - 1]["lane"])
			var others: Array = []
			for l in 3:
				if l != used_lane:
					others.append(l)
			var free_lane: int = others[rng.randi_range(0, 1)]
			for l in others:
				if l != free_lane:
					spawn_obstacle("", l, true)
	pickup_timer -= delta
	if pickup_timer <= 0.0:
		pickup_timer = randf_range(6.5, 8.5) if str(stage["event"]) == "checkpoint" else randf_range(2.8, 4.2)
		if str(stage["event"]) == "cod" and cod_coins < 6:
			spawn_pickup("coin")
		elif str(stage["event"]) == "checkpoint":
			spawn_pickup("flag")
		elif rng.randf() < 0.45:
			spawn_pickup("coin")


# ------------------------------------------------- mid-boss golem v0.10
# Arena bos di ujung stage 5/10/15: golem menghadang penuh, melempar
# batu bertelegraph bayangan lingkaran membesar, batu pecah jadi
# puing sesaat. Lewat HANYA via teleport 3 fase (lemparan makin
# rapat); teleport final = kabur melewati gerbang. Heri tidak
# menyerang; EXP menghindar tetap jalan (batu + teleport-through).

func arena_boss_for_stage(id: int) -> String:
	# Lineup final: bos kecil tiap 5 (5 slime, 15 penyihir; dash/
	# menghindar, tidak menutup penuh), bos besar tiap 10 (10 golem
	# menghadang 3 track menunggu blink, 20 Raja Iblis).
	match id:
		5:
			return "slime"
		10:
			return "golem"
		15:
			return "wizard"
	return ""


func arena_hud_title() -> String:
	match arena_kind:
		"slime":
			return "Stage 5 — Bos Kecil: Slime Besar"
		"wizard":
			return "Stage 15 — Bos Kecil: Penyihir Liar"
	return "Stage 10 — Bos Besar: Golem Penjaga"


func arena_hud_progress() -> String:
	if arena_kind == "slime":
		return "Hindari lompatannya: %d/%d" % [arena_done, arena_needed]
	return "Hindari proyektil sihir: %d/%d" % [arena_done, arena_needed]


func _start_midboss(kind: String = "") -> void:
	if kind == "":
		kind = arena_boss_for_stage(int(stage.get("id", 0)))
	if kind == "":
		kind = "golem"
	arena_kind = kind
	arena_done = 0
	arena_state = "idle"
	arena_state_t = 1.15
	arena_threatened = false
	midboss_active = true
	midboss_phase = 1
	midboss_teleports = 0
	midboss_loan = kind == "golem" and not has_teleport()
	midboss_rocks.clear()
	midboss_throw_timer = 1.7
	midboss_double_timer = -1.0
	midboss_escape_t = -1.0
	teleport_cd = 0.0
	for o in obstacles:
		(o["node"] as Node).queue_free()
		var tag0: Label = o.get("tag", null)
		if tag0 and is_instance_valid(tag0):
			tag0.queue_free()
	obstacles.clear()
	for pk in pickups:
		(pk["node"] as Node).queue_free()
	pickups.clear()
	spawn_obstacle(kind, 1)
	midboss_golem = obstacles[obstacles.size() - 1]
	midboss_golem["x"] = LANES[1]
	midboss_golem["static_arena"] = true
	midboss_golem["exp_state"] = "void"
	match kind:
		"slime":
			arena_needed = 3
			midboss_golem["y"] = 620.0
			midboss_golem["arena_scale"] = 2.35
			midboss_golem["half_h"] = 88.0
		"wizard":
			arena_needed = 4
			midboss_golem["y"] = 580.0
			midboss_golem["arena_scale"] = 1.5
			midboss_golem["half_h"] = 92.0
		_:
			arena_needed = 3
			midboss_golem["y"] = 600.0
			midboss_golem["arena_scale"] = 1.0
	pose_obstacle(midboss_golem, 0.0)
	shake = 0.7
	play_sound("horn")
	if hud_prompt:
		match kind:
			"slime":
				toast("Bos kecil: Slime Besar menghadang jalan!", 3.2, true)
				prompt_text = "Slime Besar akan melompat ke lajumu!\n" \
					+ "Pindah lajur / Dash sesudah tanda ! — tanpa teleport."
			"wizard":
				toast("Bos kecil: Penyihir Liar menghadang jalan!", 3.2, true)
				prompt_text = "Penyihir mengisi sihir lalu menembak lajumu!\n" \
					+ "Pindah lajur / Dash — selalu ada lajur bebas."
			_:
				toast("Bos besar: Golem menghadang ketiga lajur!", 3.2, true)
				prompt_text = ("Golem menghadang! TELEPORT melewatinya 3x.\n" \
					+ "Teleport* pinjaman segel gerbang, cooldown 4 dtk.") \
					if midboss_loan else \
					("Golem menghadang! TELEPORT melewatinya 3x.\n" \
					+ "Dash/pindah lajur saat cooldown teleport.")
		prompt_timer = 7.0
		hud_prompt.text = prompt_text
		hud_prompt.visible = true
		(hud_prompt.get_meta("bg") as Control).visible = true
	_update_hud()


func _arena_exhausted() -> void:
	arena_state = "exhausted"
	midboss_escape_t = 0.0
	for r in midboss_rocks:
		(r["node"] as Node).queue_free()
	midboss_rocks.clear()
	for o in obstacles:
		if str(o["kind"]) in ["bolt", "rubble"]:
			o["harmless"] = true
	var msg := "Slime Besar kelelahan — Heri lewat!" if arena_kind == "slime" \
		else "Penyihir kelelahan — Heri lewat!"
	toast(msg, 3.0, true)
	if hud_prompt:
		prompt_timer = 0.0
		hud_prompt.visible = false
		(hud_prompt.get_meta("bg") as Control).visible = false
	_update_hud()


func _arena_slime_land() -> void:
	arena_done += 1
	shake = maxf(shake, 0.4)
	play_sound("crash", -10.0)
	var in_lane := lane == arena_target_lane \
		and absf(player_x - LANES[arena_target_lane]) < collision_lateral()
	if in_lane and dash_timer <= 0.0 and teleport_timer <= 0.0 \
			and invuln <= 0.0:
		apply_collision("slime", midboss_golem)
	elif arena_threatened:
		award_dodge_exp("perfect" if dash_timer > 0.0 \
			or teleport_timer > 0.0 else "near",
			{"kind": "slime", "exp_state": "none"})
	arena_threatened = false
	if arena_done >= arena_needed:
		_arena_exhausted()
	else:
		arena_state = "idle"
		arena_state_t = 1.05
		toast("Slime Besar bersiap melompat lagi (%d/%d)!" \
			% [arena_done, arena_needed], 2.2, true)
	_update_hud()


func _arena_wizard_cast() -> void:
	arena_done += 1
	midboss_golem["attack_timer"] = 0.45
	var lanes: Array = [arena_target_lane]
	if arena_done >= 3 and rng.randf() < 0.6:
		var others: Array = []
		for l in 3:
			if l != arena_target_lane:
				others.append(l)
		lanes.append(others[rng.randi_range(0, 1)])  # 1 lajur tetap bebas
	for l in lanes:
		spawn_obstacle("bolt", int(l))
		var bolt: Dictionary = obstacles[obstacles.size() - 1]
		bolt["x"] = float(midboss_golem.get("x", LANES[1]))
		bolt["y"] = float(midboss_golem["y"]) + 30.0
		pose_obstacle(bolt, 0.0)
	play_sound("throw", -6.0)
	if arena_done >= arena_needed:
		arena_state = "wait_bolts"
		arena_state_t = 1.7
	else:
		arena_state = "idle"
		arena_state_t = 1.25
	_update_hud()


func _update_arena_small(delta: float) -> void:
	arena_state_t -= delta
	var boss := midboss_golem
	match arena_kind:
		"slime":
			if arena_state == "idle":
				boss["x"] = move_toward(float(boss.get("x", LANES[1])),
					LANES[int(boss["lane"])], 260.0 * delta)
				if arena_state_t <= 0.0:
					arena_state = "telegraph"
					arena_state_t = 0.65
					arena_target_lane = lane
					arena_threatened = true
					boss["target_lane"] = lane
					play_sound("horn", -12.0)
			elif arena_state == "telegraph":
				boss["telegraph_timer"] = maxf(arena_state_t, 0.01)
				if arena_state_t <= 0.0:
					arena_state = "hop"
					arena_state_t = 0.45
					arena_from_x = float(boss.get("x", LANES[1]))
					boss["attack_timer"] = 0.45
					play_sound("swipe", -8.0)
			elif arena_state == "hop":
				var p := clampf(1.0 - arena_state_t / 0.45, 0.0, 1.0)
				boss["x"] = lerpf(arena_from_x, LANES[arena_target_lane], p)
				boss["hop_h"] = sin(p * PI) * 96.0
				if arena_state_t <= 0.0:
					boss["hop_h"] = 0.0
					boss["lane"] = arena_target_lane
					_arena_slime_land()
		"wizard":
			boss["x"] = LANES[1] + sin(time_alive * 1.1) * 18.0
			if arena_state == "idle" and arena_state_t <= 0.0:
				arena_state = "charge"
				arena_state_t = 0.75
				arena_target_lane = lane
				boss["target_lane"] = lane
				boss["cast_timer"] = 0.75
				boss["telegraph_timer"] = 0.75
			elif arena_state == "charge":
				boss["cast_timer"] = maxf(arena_state_t, 0.01)
				boss["telegraph_timer"] = maxf(arena_state_t, 0.01)
				if arena_state_t <= 0.0:
					boss["cast_timer"] = 0.0
					boss["telegraph_timer"] = 0.0
					_arena_wizard_cast()
			elif arena_state == "wait_bolts" and arena_state_t <= 0.0:
				_arena_exhausted()
	if not boss.is_empty() and obstacles.has(boss) \
			and midboss_escape_t < 0.0:
		pose_obstacle(boss, delta)


func _midboss_throw_params() -> Array:
	# [interval lempar, durasi telegraph] per fase: makin rapat.
	return [[2.0, 1.15], [1.65, 1.0], [1.35, 0.85]][midboss_phase - 1]


func _rock_charging() -> bool:
	for r in midboss_rocks:
		if float(r.get("t", 0.0)) < 0.0:
			return true
	return false


func _throw_rock() -> void:
	# Batu diangkat dulu di tangan golem (charge 0,55 dtk, bayangan
	# target membesar), baru meluncur trajektori ke lingkaran target.
	play_sound("rock", -5.0)
	var busy := {}
	for r in midboss_rocks:
		busy[int(r["lane"])] = true
	for o in obstacles:
		if str(o["kind"]) == "rubble" and float(o.get("static_timer", 0.0)) > 0.4:
			busy[int(o["lane"])] = true
	var free_lanes: Array = []
	for l in 3:
		if not busy.has(l):
			free_lanes.append(l)
	if free_lanes.is_empty():
		return  # selalu ada lajur bebas, tidak pernah 3 tertutup
	var target: int = lane if free_lanes.has(lane) and rng.randf() < 0.62 \
		else int(free_lanes[rng.randi_range(0, free_lanes.size() - 1)])
	var dur := float(_midboss_throw_params()[1])
	var node := Sprite2D.new()
	if textures_v6.has("golem_rock"):
		node.texture = textures_v6["golem_rock"]
		node.scale = Vector2.ONE * (140.0 / 175.0) * 0.55
	node.position = Vector2(float(midboss_golem.get("x", 360.0)) + 168.0, 372.0)
	node.modulate = Color(1.18, 0.92, 0.72)  # hangat terang, kontras dari kaki golem
	node.z_index = 6
	sprite_layer.add_child(node)
	midboss_rocks.append({"lane": target, "t": -0.55, "dur": dur,
		"node": node, "from": node.position,
		"to": Vector2(LANES[target], PLAYER_Y),
		"threatened": lane == target, "left_at": -1.0})
	play_sound("throw", -8.0)


func _land_rock(rock: Dictionary) -> void:
	var target := int(rock["lane"])
	shake = maxf(shake, 0.45)
	play_sound("crash", -8.0)
	for i in 8:
		var ang := TAU * float(i) / 8.0
		var spark := Polygon2D.new()
		spark.polygon = PackedVector2Array([Vector2(0, -9), Vector2(5, 0),
			Vector2(0, 9), Vector2(-5, 0)])
		spark.color = Color(0.85, 0.72, 0.52, 0.9)
		spark.position = Vector2(LANES[target], PLAYER_Y - 10.0)
		fx_layer.add_child(spark)
		teleport_fx.append({"node": spark, "t": 0.0, "kind": "spark",
			"vel": Vector2(cos(ang), sin(ang) * 0.5) * 130.0})
	var in_lane := lane == target \
		and absf(player_x - LANES[target]) < collision_lateral()
	var was_hit := false
	if in_lane and dash_timer <= 0.0 and teleport_timer <= 0.0:
		apply_collision("rock")
		was_hit = true
	elif bool(rock.get("threatened", false)):
		var left_at := float(rock.get("left_at", -1.0))
		var category := "near"
		if dash_timer > 0.0 or teleport_timer > 0.0 \
				or left_at >= float(rock["dur"]) - 0.35:
			category = "perfect"
		award_dodge_exp(category, {"kind": "rock", "exp_state": "none"})
	# batu pecah jadi puing rintangan sesaat di lajur itu
	spawn_obstacle("rubble", target)
	var rubble: Dictionary = obstacles[obstacles.size() - 1]
	rubble["y"] = PLAYER_Y
	rubble["x"] = LANES[target]
	rubble["static_timer"] = 1.7
	rubble["exp_state"] = "void"
	if was_hit or in_lane:
		rubble["hit"] = true  # sudah dinilai saat mendarat, jangan dobel
	pose_obstacle(rubble, 0.0)
	(rubble["node"] as Node2D).scale.y *= 0.55


func _use_arena_teleport() -> void:
	if teleport_cd > 0.0:
		toast("Teleport cooldown %d detik lagi — dash/pindah lajur dulu!" \
			% int(ceil(teleport_cd)), 2.2, true)
		return
	if not midboss_loan and stamina < teleport_cost():
		toast("Stamina kurang untuk Teleportasi (butuh %d)." \
			% int(teleport_cost()), 2.2, true)
		return
	if not midboss_loan:
		stamina -= teleport_cost()
	teleport_cd = 4.0 if midboss_loan else teleport_cooldown()
	teleport_timer = teleport_invuln_time()
	invuln = maxf(invuln, teleport_invuln_time())
	_spawn_teleport_fx(Vector2(player_x, PLAYER_Y + 225.0),
		Vector2(player_x, PLAYER_Y - 260.0))
	play_sound("portal", -2.0)
	midboss_teleports += 1
	award_dodge_exp("teleport", {"kind": "golem", "exp_state": "none"})
	floater("TELEPORT %d/3!" % midboss_teleports,
		Vector2(player_x, PLAYER_Y - 250.0), Color(0.65, 0.90, 1.0), 34)
	for r in midboss_rocks:
		(r["node"] as Node).queue_free()
	midboss_rocks.clear()
	var keep: Array = []
	for o in obstacles:
		if str(o["kind"]) == "rubble":
			(o["node"] as Node).queue_free()
			var tag1: Label = o.get("tag", null)
			if tag1 and is_instance_valid(tag1):
				tag1.queue_free()
		else:
			keep.append(o)
	obstacles = keep
	if midboss_teleports >= 3:
		midboss_escape_t = 0.0
		toast("Teleport terakhir! Heri kabur melewati golem!", 3.0, true)
		if hud_prompt:
			prompt_timer = 0.0
			hud_prompt.visible = false
			(hud_prompt.get_meta("bg") as Control).visible = false
	else:
		midboss_phase = midboss_teleports + 1
		midboss_throw_timer = 1.35
		toast("Golem menghadang lagi! Fase %d: batu lebih rapat." \
			% midboss_phase, 2.8, true)
	_update_hud()


func _update_midboss(delta: float) -> void:
	if arena_kind in ["slime", "wizard"] and midboss_escape_t < 0.0:
		_update_arena_small(delta)
		return
	if not midboss_golem.is_empty() and obstacles.has(midboss_golem):
		if midboss_escape_t >= 0.0:
			midboss_escape_t += delta
			midboss_golem["y"] = float(midboss_golem["y"]) + 640.0 * delta
			pose_obstacle(midboss_golem, delta)
			if midboss_escape_t >= 0.85:
				midboss_active = false
				finish_stage(true, "")
			return
		midboss_golem["x"] = LANES[1] + sin(time_alive * 1.3) * 14.0
		pose_obstacle(midboss_golem, delta)
	midboss_throw_timer -= delta
	if midboss_throw_timer <= 0.0:
		_throw_rock()
		midboss_throw_timer = float(_midboss_throw_params()[0]) \
			* rng.randf_range(0.9, 1.1)
		if midboss_phase >= 3 and rng.randf() < 0.45:
			midboss_double_timer = 0.55
	if midboss_double_timer > 0.0:
		midboss_double_timer -= delta
		if midboss_double_timer <= 0.0:
			_throw_rock()
	var landed: Array = []
	for r in midboss_rocks:
		r["t"] = float(r["t"]) + delta
		var t := clampf(float(r["t"]) / float(r["dur"]), 0.0, 1.0)
		if lane == int(r["lane"]):
			r["threatened"] = true
			r["left_at"] = -1.0
		elif bool(r.get("threatened", false)) \
				and float(r.get("left_at", -1.0)) < 0.0:
			r["left_at"] = float(r["t"])
		var node := r["node"] as Sprite2D
		var from: Vector2 = r["from"]
		var to: Vector2 = r["to"]
		if float(r["t"]) < 0.0:
			# charge: batu terangkat di tangan, membesar perlahan
			var ct := clampf(1.0 + float(r["t"]) / 0.55, 0.0, 1.0)
			node.position = from + Vector2(0, -ct * 46.0) \
				+ Vector2(sin(time_alive * 30.0) * 2.0, 0)
			node.rotation = ct * 0.4
			var cbs := lerpf(0.55, 0.82, ct)
			node.scale = Vector2.ONE * (140.0 / 175.0) * cbs \
					if node.texture else Vector2.ONE * cbs
		else:
			if not bool(r.get("launched", false)):
				r["launched"] = true
				if not midboss_golem.is_empty():
					midboss_golem["attack_timer"] = 0.5
				play_sound("throw", -8.0)
			node.position = from.lerp(to, t) \
					+ Vector2(0, -46.0 - sin(t * PI) * 92.0)
			node.rotation += delta * 5.0
			var bs := lerpf(0.82, 1.08, t)
			node.scale = Vector2.ONE * (140.0 / 175.0) * bs \
					if node.texture else Vector2.ONE * bs
		if float(r["t"]) >= float(r["dur"]):
			landed.append(r)
	for r in landed:
		midboss_rocks.erase(r)
		(r["node"] as Node).queue_free()
		_land_rock(r)



# ------------------------------------------------- final boss v0.10
# Pola bertahan: Raja Iblis menyerang bertelegraph di 3 track (bola
# api, sapuan api, hujan proyektil) sambil mengumpulkan pasukan di
# latar. Meter Dimensional Teleport terisi pasif + bonus hindaran
# nyaris/sempurna. Penuh -> portal di belakang Heri mendatangkan
# party hero + pasukan kerajaan (Heri yang mengantar mereka), pasukan
# menahan pasukan iblis di latar, portal terakhir di atas Raja Iblis
# menjatuhkan gunung menindihnya tanpa gore. Tanpa tombol serangan.

func _boss_launch_attack() -> void:
	var pattern: int = boss_attack_cycle % 4
	boss_attack_cycle += 1
	boss_attack_pose = 0.55
	boss_attack_kind = ["fire", "sweep", "fire", "meteor"][pattern]
	match pattern:
		0, 2:  # bola api 1 lajur (fase 2 sering 2 lajur)
			var first := rng.randi_range(0, 2)
			spawn_obstacle("fireball", first)
			if boss_phase == 2 and rng.randf() < 0.65:
				spawn_obstacle("fireball", (first + rng.randi_range(1, 2)) % 3)
			play_sound("throw", -6.0)
		1:  # sapuan api: telegraph strip lajur, lalu menyapu
			var l0 := rng.randi_range(0, 2)
			var lanes: Array = [l0]
			if boss_phase == 2 and rng.randf() < 0.55:
				var l1 := l0 + 1 if l0 < 2 else l0 - 1
				lanes.append(l1)  # selalu tersisa 1 lajur bebas
			boss_attacks.append({"kind": "sweep", "lanes": lanes,
				"t": 0.0, "tele": 0.95, "active": 0.45,
				"threatened": lanes.has(lane), "left_at": -1.0,
				"resolved": false})
			play_sound("horn", -10.0)
		3:  # hujan proyektil: 3 meteor berurutan bertelegraph lingkaran
			meteor_queue = 3
			meteor_timer = 0.0


func _boss_attack_resolve(a: Dictionary) -> void:
	# Nilai hindaran sapuan/meteor sekali, tepat saat serangan aktif.
	if bool(a.get("resolved", false)):
		return
	a["resolved"] = true
	var lanes: Array = a["lanes"]
	var in_lane := lanes.has(lane)
	if in_lane:
		var cx: float = LANES[lane]
		if absf(player_x - cx) < collision_lateral() \
				and dash_timer <= 0.0 and teleport_timer <= 0.0:
			apply_collision(str(a["kind"]))
			return
	if bool(a.get("threatened", false)):
		var left_at := float(a.get("left_at", -1.0))
		var category := "near"
		if dash_timer > 0.0 or teleport_timer > 0.0 \
				or left_at >= float(a["tele"]) - 0.35:
			category = "perfect"
		award_dodge_exp(category,
			{"kind": str(a["kind"]), "exp_state": "none"})


func _sync_demon_army() -> void:
	# v0.11 pasukan iblis sprite detail di tepi arena, bertambah
	# seiring meter; bob berlawanan pasukan kerajaan saat perang.
	if not textures_ending.has("demon_0"):
		return
	if demon_nodes.is_empty():
		for i in 10:
			var side := -1.0 if i % 2 == 0 else 1.0
			var row := i / 2
			# x78/642 + tinggi <=104: badan utuh dalam frame
			# (QC v0.11 s1: separuh badan terpotong tepi)
			var node := _silhouette(
				Vector2(360.0 + side * 282.0, 664.0 + float(row) * 96.0),
				88.0 + float(row) * 4.0, Color(0.16, 0.10, 0.26),
				"demon", [0, 1, 2, 3, 0][row] if side < 0 else [3, 2, 1, 0, 3][row])
			node.z_index = 40 + row
			if side > 0:
				node.scale.x = -1.0  # menghadap tengah arena
			node.visible = false
			demon_nodes.append(node)
	var count := 10 if boss_cutscene != "" else int(dim_meter / 10.0)
	for i in demon_nodes.size():
		var n := demon_nodes[i] as Node2D
		n.visible = i < count
		if n.visible:
			var row := i / 2
			n.position.y = 664.0 + float(row) * 96.0 \
				+ sin(time_alive * 6.0 + float(i) * 1.7) * 3.0
			n.rotation = sin(time_alive * 4.0 + float(i)) * 0.025


func _update_boss(delta: float) -> void:
	_sync_demon_army()
	if boss_node:
		boss_flash = maxf(boss_flash - delta, 0.0)
		pose_boss()
	if boss_cutscene != "":
		_update_boss_cutscene(delta)
		return
	# meter pasif + fase dari meter
	dim_meter = minf(dim_meter + 1.05 * delta, 100.0)
	var new_phase := 2 if dim_meter >= 50.0 else 1
	if new_phase != boss_phase:
		boss_phase = new_phase
		toast("Raja Iblis mengumpulkan pasukannya! Serangan lebih rapat!",
			3.2, true)
		play_sound("horn")
	if dim_meter >= 100.0:
		_start_boss_cutscene()
		return
	boss_attack_timer -= delta
	if boss_attack_timer <= 0.0:
		_boss_launch_attack()
		boss_attack_timer = 2.3 if boss_phase == 1 else 1.85
	if meteor_queue > 0:
		meteor_timer -= delta
		if meteor_timer <= 0.0:
			meteor_timer = 0.48
			meteor_queue -= 1
			var ml := rng.randi_range(0, 2)
			boss_attacks.append({"kind": "meteor", "lanes": [ml],
				"t": 0.0, "tele": 0.85, "active": 0.30,
				"threatened": ml == lane, "left_at": -1.0,
				"resolved": false})
	var done: Array = []
	for a in boss_attacks:
		a["t"] = float(a["t"]) + delta
		var lanes: Array = a["lanes"]
		if lanes.has(lane):
			a["threatened"] = true
			a["left_at"] = -1.0
		elif bool(a.get("threatened", false)) \
				and float(a.get("left_at", -1.0)) < 0.0:
			a["left_at"] = float(a["t"])
		if float(a["t"]) >= float(a["tele"]):
			_boss_attack_resolve(a)
		if float(a["t"]) >= float(a["tele"]) + float(a["active"]):
			done.append(a)
	for a in done:
		boss_attacks.erase(a)


func _silhouette(pos: Vector2, h: float, color: Color,
		kind: String, variant: int = 0) -> Node2D:
	# v0.11: sprite chibi detail (assets/ending_v11) tampak belakang
	# kerajaan/party, tampak depan iblis; bayangan kontak + skala
	# perspektif dari pemanggil. Fallback poligon lama bila aset hilang.
	var tex_name := "%s_%d" % [kind, variant % 4]
	if textures_ending.has(tex_name):
		var root := Node2D.new()
		root.position = pos
		var shadow := Polygon2D.new()
		var spts := PackedVector2Array()
		for i in 24:
			var ang := TAU * float(i) / 24.0
			spts.append(Vector2(cos(ang) * h * 0.30, sin(ang) * h * 0.075))
		shadow.polygon = spts
		shadow.color = Color(0, 0, 0, 0.38)
		root.add_child(shadow)
		var spr := Sprite2D.new()
		spr.texture = textures_ending[tex_name]
		spr.scale = Vector2.ONE * (h / 448.0)
		spr.position = Vector2(0, -h * 0.5)
		spr.modulate = Color(0.88, 0.94, 0.96) if kind == "kingdom" \
			else (Color(0.92, 0.86, 1.0) if kind == "demon" else Color.WHITE)
		root.add_child(spr)
		cutscene_layer.add_child(root)
		return root
	return _silhouette_poly(pos, h, color, kind, variant)


func _silhouette_poly(pos: Vector2, h: float, color: Color,
		kind: String, variant: int = 0) -> Node2D:
	# Siluet gelap konsisten (pasukan kerajaan = bahasa visual sama
	# dengan pasukan iblis: gelap, terbaca dari bentuk, bukan bidak
	# flat berwarna). Kerajaan: helm/tombak/bendera bervariasi,
	# aksen teal-emas tipis, tampak belakang (menghadap boss).
	# Party hero: lebih besar, jubah berwarna palet + penutup kepala
	# khas agar tetap terbaca sebagai individu.
	var root := Node2D.new()
	root.position = pos
	var w := h * 0.24
	var dark := Color(0.06, 0.17, 0.19) if kind != "demon" \
		else Color(0.13, 0.08, 0.22)
	if kind == "hero":
		dark = color.darkened(0.45)
	var accent := Color(0.92, 0.72, 0.34)
	# kaki terpisah (bukan bidak): dua kaki + sepatu
	for sx in [-1.0, 1.0]:
		var leg := Polygon2D.new()
		leg.polygon = PackedVector2Array([
			Vector2(sx * w * 0.18, -h * 0.34), Vector2(sx * w * 0.62, -h * 0.34),
			Vector2(sx * w * 0.58, -h * 0.03), Vector2(sx * w * 0.78, 0),
			Vector2(sx * w * 0.20, 0)])
		leg.color = dark.darkened(0.25)
		root.add_child(leg)
	# torso/jubah meruncing + bahu
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-w * 0.92, -h * 0.30), Vector2(-w * 0.78, -h * 0.62),
		Vector2(-w * 1.0, -h * 0.74), Vector2(-w * 0.45, -h * 0.84),
		Vector2(w * 0.45, -h * 0.84), Vector2(w * 1.0, -h * 0.74),
		Vector2(w * 0.78, -h * 0.62), Vector2(w * 0.92, -h * 0.30),
		Vector2(w * 0.35, -h * 0.36), Vector2(-w * 0.35, -h * 0.36)])
	body.color = dark
	root.add_child(body)
	# tepi rim teal/ungu tipis di sisi cahaya
	var rim := Polygon2D.new()
	rim.polygon = PackedVector2Array([
		Vector2(w * 0.78, -h * 0.62), Vector2(w * 1.0, -h * 0.74),
		Vector2(w * 0.92, -h * 0.30), Vector2(w * 0.72, -h * 0.34)])
	rim.color = Color(0.16, 0.55, 0.52, 0.85) if kind != "demon" \
		else Color(0.45, 0.25, 0.65, 0.85)
	root.add_child(rim)
	# sabuk/slempang emas tipis
	var sash := Polygon2D.new()
	sash.polygon = PackedVector2Array([
		Vector2(-w * 0.70, -h * 0.50), Vector2(w * 0.70, -h * 0.60),
		Vector2(w * 0.70, -h * 0.53), Vector2(-w * 0.70, -h * 0.43)])
	sash.color = Color(accent, 0.75) if kind != "demon" \
		else Color(0.55, 0.25, 0.70, 0.7)
	root.add_child(sash)
	# kepala + penutup kepala per varian
	var hr := h * 0.125
	var head := Polygon2D.new()
	var hpts := PackedVector2Array()
	for i in 20:
		var ang := TAU * float(i) / 20.0
		hpts.append(Vector2(cos(ang) * hr, -h * 0.90 + sin(ang) * hr))
	head.polygon = hpts
	head.color = dark
	root.add_child(head)
	if kind == "demon":
		for sx in [-1.0, 1.0]:
			var horn := Polygon2D.new()
			horn.polygon = PackedVector2Array([
				Vector2(sx * hr * 0.7, -h * 0.99),
				Vector2(sx * hr * 1.8, -h * 1.18),
				Vector2(sx * hr * 0.2, -h * 0.87)])
			horn.color = dark
			root.add_child(horn)
		for sx in [-0.45, 0.45]:
			var eye := Polygon2D.new()
			var epts := PackedVector2Array()
			for i in 10:
				var ang2 := TAU * float(i) / 10.0
				epts.append(Vector2(sx * hr + cos(ang2) * hr * 0.16,
					-h * 0.90 + sin(ang2) * hr * 0.16))
			eye.polygon = epts
			eye.color = Color(1.0, 0.55, 0.25, 0.95)
			root.add_child(eye)
	else:
		match variant % 4:
			0:  # helm jambul
				var crest := Polygon2D.new()
				crest.polygon = PackedVector2Array([
					Vector2(-hr * 0.25, -h * 1.0), Vector2(0, -h * 1.14),
					Vector2(hr * 0.35, -h * 1.0), Vector2(hr * 0.2, -h * 0.94),
					Vector2(-hr * 0.15, -h * 0.94)])
				crest.color = Color(0.10, 0.42, 0.42) if kind != "hero" else color
				root.add_child(crest)
			1:  # tudung runcing
				var hood := Polygon2D.new()
				hood.polygon = PackedVector2Array([
					Vector2(-hr * 1.15, -h * 0.86), Vector2(0, -h * 1.16),
					Vector2(hr * 1.15, -h * 0.86), Vector2(hr * 0.7, -h * 0.80),
					Vector2(-hr * 0.7, -h * 0.80)])
				hood.color = dark.lightened(0.18)
				root.add_child(hood)
			2:  # helm datar + bulu samping
				var helm := Polygon2D.new()
				helm.polygon = PackedVector2Array([
					Vector2(-hr * 1.2, -h * 0.96), Vector2(hr * 1.2, -h * 0.96),
					Vector2(hr * 0.95, -h * 1.04), Vector2(-hr * 0.95, -h * 1.04)])
				helm.color = Color(0.35, 0.30, 0.22)
				root.add_child(helm)
				var plume := Polygon2D.new()
				plume.polygon = PackedVector2Array([
					Vector2(hr * 0.8, -h * 1.02), Vector2(hr * 1.7, -h * 1.12),
					Vector2(hr * 1.0, -h * 0.92)])
				plume.color = accent
				root.add_child(plume)
			3:  # lingkaran emas (party) / helm polos (pasukan)
				var circ := Polygon2D.new()
				circ.polygon = PackedVector2Array([
					Vector2(-hr * 1.05, -h * 0.97), Vector2(hr * 1.05, -h * 0.97),
					Vector2(hr * 1.05, -h * 0.92), Vector2(-hr * 1.05, -h * 0.92)])
				circ.color = accent
				root.add_child(circ)
		# senjata/bendera per varian
		if variant % 4 == 3 and kind != "hero":
			# pembawa bendera kerajaan teal-emas
			var pole := Polygon2D.new()
			pole.polygon = PackedVector2Array([
				Vector2(w * 0.95, 0), Vector2(w * 1.08, 0),
				Vector2(w * 1.04, -h * 1.22), Vector2(w * 0.97, -h * 1.22)])
			pole.color = Color(0.30, 0.20, 0.12)
			root.add_child(pole)
			var flag := Polygon2D.new()
			flag.polygon = PackedVector2Array([
				Vector2(w * 1.04, -h * 1.22), Vector2(w * 2.15, -h * 1.14),
				Vector2(w * 1.85, -h * 1.02), Vector2(w * 2.15, -h * 0.92),
				Vector2(w * 1.04, -h * 0.96)])
			flag.color = Color(0.08, 0.38, 0.40)
			root.add_child(flag)
			var gem := Polygon2D.new()
			gem.polygon = PackedVector2Array([
				Vector2(w * 1.45, -h * 1.13), Vector2(w * 1.62, -h * 1.06),
				Vector2(w * 1.45, -h * 0.99), Vector2(w * 1.28, -h * 1.06)])
			gem.color = accent
			root.add_child(gem)
		else:
			var spear := Polygon2D.new()
			spear.polygon = PackedVector2Array([
				Vector2(w * 0.95, 0), Vector2(w * 1.08, 0),
				Vector2(w * 1.03, -h * 1.08), Vector2(w * 1.16, -h * 1.20),
				Vector2(w * 0.90, -h * 1.08)])
			spear.color = Color(0.55, 0.48, 0.36)
			root.add_child(spear)
			var tip := Polygon2D.new()
			tip.polygon = PackedVector2Array([
				Vector2(w * 0.90, -h * 1.08), Vector2(w * 1.16, -h * 1.08),
				Vector2(w * 1.03, -h * 1.24)])
			tip.color = accent
			root.add_child(tip)
		if variant % 2 == 0:
			# perisai kite gelap bertepi emas
			var shield := Polygon2D.new()
			shield.polygon = PackedVector2Array([
				Vector2(-w * 1.12, -h * 0.34), Vector2(-w * 0.48, -h * 0.34),
				Vector2(-w * 0.48, -h * 0.66), Vector2(-w * 1.12, -h * 0.66),
				Vector2(-w * 0.80, -h * 0.22)])
			shield.color = dark.lightened(0.22)
			root.add_child(shield)
			var boss_gem := Polygon2D.new()
			boss_gem.polygon = PackedVector2Array([
				Vector2(-w * 0.80, -h * 0.56), Vector2(-w * 0.68, -h * 0.48),
				Vector2(-w * 0.80, -h * 0.40), Vector2(-w * 0.92, -h * 0.48)])
			boss_gem.color = Color(accent, 0.9)
			root.add_child(boss_gem)
	cutscene_layer.add_child(root)
	return root


func _start_boss_cutscene() -> void:
	boss_cutscene = "portal"
	boss_cutscene_t = 0.0
	boss_attacks.clear()
	meteor_queue = 0
	for o in obstacles:
		(o["node"] as Node).queue_free()
		var tag0: Label = o.get("tag", null)
		if tag0 and is_instance_valid(tag0):
			tag0.queue_free()
	obstacles.clear()
	for pk in pickups:
		(pk["node"] as Node).queue_free()
	pickups.clear()
	invuln = 99.0
	play_sound("portal")
	shake = 0.5
	toast("Meter penuh! Portal terbuka di belakang Heri — " \
		+ "Heri mengantar party hero dan pasukan kerajaan!", 4.0, true)
	# v0.11 komposisi berlapis: 3 portal sprite di belakang Heri,
	# baris belakang pasukan (kecil/gelap, parallax) -> party hero
	# besar di tengah -> baris depan pasukan + bendera ritmis.
	for spec in [[138.0, 1108.0, 50.0, 84.0],
			[360.0, 1148.0, 44.0, 64.0],
			[582.0, 1108.0, 50.0, 84.0]]:
		_spawn_big_portal(Vector2(spec[0], spec[1]), spec[2], spec[3])
		_spawn_teleport_fx(Vector2(spec[0], spec[1] + 62.0),
			Vector2(spec[0], spec[1] + 18.0))
	var hero_cols := [Color(0.62, 0.44, 0.16), Color(0.10, 0.42, 0.42),
		Color(0.38, 0.24, 0.58), Color(0.58, 0.30, 0.12)]
	for i in 4:
		var hx := 228.0 + float(i) * 88.0
		var hero := _silhouette(Vector2(hx, 1164.0), 144.0,
			hero_cols[i], "hero", i)
		hero.modulate.a = 0.0
		cutscene_nodes.append({"node": hero, "from": Vector2(hx, 1164.0),
			"to": Vector2(hx, 1096.0), "delay": float(i) * 0.16,
			"war_scale": 0.82,
			"war_to": Vector2(140.0, 768.0 + float(i) * 112.0) if i < 2 else
				Vector2(580.0, 768.0 + float(i - 2) * 112.0)})
	for i in 12:
		var back_row := i >= 6
		var col := i % 6
		var sx := (140.0 + float(col) * 88.0) if back_row \
			else (92.0 + float(col) * 107.0)
		# kaki baris depan 1196 / belakang 1128: utuh dalam frame
		# (QC v0.11 s1: kaki terpotong tepi bawah)
		var sy := 1128.0 if back_row else 1196.0
		var sh := 86.0 if back_row else 104.0
		# bendera tiap 3 prajurit: ritme bendera, bukan karakter unik
		var variant: int = 1 if col % 3 == 1 else [0, 2, 3, 0, 2, 3][col]
		var soldier := _silhouette(Vector2(sx, sy + 44.0), sh,
			Color(0.09, 0.30, 0.32), "kingdom", variant)
		soldier.modulate.a = 0.0
		if back_row:
			soldier.modulate = Color(0.72, 0.80, 0.88, 0.0)
		var left_side := i < 6
		var row := i % 6
		var side_x := (122.0 + float(row % 2) * 54.0) if left_side \
			else (598.0 - float(row % 2) * 54.0)
		cutscene_nodes.append({"node": soldier,
			"from": Vector2(sx, sy + 44.0), "to": Vector2(sx, sy),
			"delay": 0.22 + float(i) * 0.09, "war_scale": 0.78,
			"war_to": Vector2(side_x, 648.0 + float(row) * 76.0)})
	_update_hud()


func _update_boss_cutscene(delta: float) -> void:
	_sync_demon_army()
	boss_cutscene_t += delta
	var t := boss_cutscene_t
	if boss_cutscene == "portal":
		for cn in cutscene_nodes:
			var n := cn["node"] as Node2D
			var lt := clampf((t - float(cn["delay"])) / 0.8, 0.0, 1.0)
			n.position = (cn["from"] as Vector2).lerp(cn["to"], lt)
			n.modulate.a = lt * (0.82 if n.modulate.r < 0.8 else 1.0)
			n.z_index = 80 + int(n.position.y / 8.0)
		if t >= 2.3:
			boss_cutscene = "war"
			boss_cutscene_t = 0.0
			for cn in cutscene_nodes:
				cn["from"] = (cn["node"] as Node2D).position
			toast("Pasukan kerajaan menahan pasukan iblis di latar! " \
				+ "Raja Iblis fokus ke Heri...", 3.6, true)
			play_sound("horn")
			_update_hud()
	elif boss_cutscene == "war":
		for cn in cutscene_nodes:
			var n := cn["node"] as Node2D
			var lt := clampf(t / 1.5, 0.0, 1.0)
			lt = lt * lt * (3.0 - 2.0 * lt)
			n.scale = Vector2.ONE * lerpf(1.0,
				float(cn.get("war_scale", 0.86)), lt)  # perspektif latar
			n.position = (cn["from"] as Vector2).lerp(cn["war_to"], lt) \
				+ Vector2(sin(time_alive * 5.0 + n.position.y) * 2.0,
					sin(time_alive * 7.0 + n.position.x) * 3.0)
			n.rotation = sin(time_alive * 5.0 + n.position.y * 0.1) * 0.03
			n.z_index = int(n.position.y / 8.0)
		if t >= 2.4:
			boss_cutscene = "mountain"
			boss_cutscene_t = 0.0
			_spawn_mountain()
			toast("Portal terakhir terbuka di atas Raja Iblis!", 3.2, true)
			play_sound("portal")
			_update_hud()
	elif boss_cutscene == "mountain":
		var fall := clampf(t / 1.15, 0.0, 1.0)
		var ease := fall * fall
		if mountain_node:
			# sprite gunung: pusat jatuh ke y478 (kaki di 706)
			mountain_node.position.y = lerpf(-240.0, 478.0, ease)
			mountain_node.rotation = (1.0 - ease) * 0.02
		if fall >= 1.0 and boss_node:
			# tertindih penuh tanpa gore: boss disembunyikan total
			# di bawah gunung (QC v0.11 s1: fragmen cakar/jubah
			# pink menyembul di bawah alas terbaca tempelan)
			boss_node.visible = false
			if boss_flash <= 0.0:
				boss_flash = 0.01
				shake = 1.0
				play_sound("crash")
				toast("Gunung menindih Raja Iblis! Heri porter " \
					+ "mengantar kemenangan.", 3.6, true)
		if t >= 2.7:
			boss_cutscene = ""
			finish_stage(true, "")


func _spawn_big_portal(center: Vector2, rx: float, ry: float) -> void:
	# v0.11 portal sprite dimensional (pusaran + bingkai rune emas)
	# di atas glow elips; fallback glow saja bila aset hilang.
	for spec in [[1.3, Color(0.45, 0.75, 1.0, 0.12)],
			[1.05, Color(0.60, 0.45, 1.0, 0.20)]]:
		var glow := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 36:
			var ang := TAU * float(k) / 36.0
			pts.append(Vector2(cos(ang) * rx * float(spec[0]),
				sin(ang) * ry * float(spec[0])))
		glow.polygon = pts
		glow.color = spec[1]
		glow.position = center
		glow.z_index = 1
		cutscene_layer.add_child(glow)
	if textures_ending.has("portal"):
		var spr := Sprite2D.new()
		spr.texture = textures_ending["portal"]
		var target_h := ry * 2.35
		spr.scale = Vector2(target_h / 878.0 * (rx / 62.0),
			target_h / 878.0)
		spr.position = center
		spr.modulate = Color(1, 1, 1, 0.94)
		spr.z_index = 2
		cutscene_layer.add_child(spr)


func _spawn_mountain() -> void:
	play_sound("mountain", -2.0)
	# v0.11: portal lebar di atas boss + sprite gunung detail
	# bertekstur (strata/retakan/salju krem/pinus/puing, palet
	# teal-oranye-ungu-emas) jatuh menindih tanpa gore.
	mountain_portal = Node2D.new()
	mountain_portal.position = Vector2(360, 292)
	mountain_portal.z_index = 3
	cutscene_layer.add_child(mountain_portal)
	if textures_ending.has("portal"):
		var pspr := Sprite2D.new()
		pspr.texture = textures_ending["portal"]
		pspr.scale = Vector2(0.78, 0.30)  # portal horizontal lebar
		pspr.modulate = Color(1, 1, 1, 0.92)
		mountain_portal.add_child(pspr)
	_spawn_teleport_fx(Vector2(360, 250), Vector2(360, 205))
	mountain_node = Node2D.new()
	mountain_node.position = Vector2(360, -240)
	mountain_node.z_index = 60
	cutscene_layer.add_child(mountain_node)
	if textures_ending.has("mountain"):
		var mspr := Sprite2D.new()
		mspr.texture = textures_ending["mountain"]
		mspr.scale = Vector2.ONE * (680.0 / 1100.0)
		mountain_node.add_child(mspr)
	else:
		var poly := Polygon2D.new()
		poly.polygon = PackedVector2Array([Vector2(-318, 228),
			Vector2(-96, -34), Vector2(34, -204), Vector2(172, -58),
			Vector2(318, 228)])
		poly.color = Color(0.20, 0.18, 0.32)
		mountain_node.add_child(poly)
	# alas gunung (QC v0.11 s1): bayangan kontak + puing + debu
	# melintasi garis alas agar tidak terbaca tempelan lurus;
	# anak mountain_node sehingga mendarat bersama gunung.
	# Sprite tampil 680x441, alas lokal y~220.
	var base_shadow := Polygon2D.new()
	var bs_pts := PackedVector2Array()
	for k in 36:
		var bang := TAU * float(k) / 36.0
		bs_pts.append(Vector2(cos(bang) * 336.0,
			222.0 + sin(bang) * 19.0))
	base_shadow.polygon = bs_pts
	base_shadow.color = Color(0.05, 0.03, 0.10, 0.36)
	mountain_node.add_child(base_shadow)
	for k in 26:
		var rx2 := -322.0 + float(k) * 25.0 \
			+ sin(float(k) * 2.7) * 13.0
		var rs2 := 6.0 + fmod(float(k) * 7.0, 11.0)
		var ry2 := 208.0 + fmod(float(k) * 13.0, 30.0)
		var rub2 := Polygon2D.new()
		rub2.polygon = PackedVector2Array([
			Vector2(rx2 - rs2, ry2 + rs2 * 0.55),
			Vector2(rx2 - rs2 * 0.35, ry2 - rs2 * 0.8),
			Vector2(rx2 + rs2 * 0.55, ry2 - rs2 * 0.55),
			Vector2(rx2 + rs2, ry2 + rs2 * 0.5),
			Vector2(rx2 + rs2 * 0.2, ry2 + rs2 * 0.85)])
		rub2.color = [Color(0.36, 0.28, 0.30, 0.96),
			Color(0.48, 0.36, 0.30, 0.96),
			Color(0.28, 0.24, 0.38, 0.96)][k % 3]
		mountain_node.add_child(rub2)
	for k in 9:
		var dust := Polygon2D.new()
		var dpts := PackedVector2Array()
		var dcx := -300.0 + float(k) * 74.0 + sin(float(k) * 3.1) * 18.0
		var dcy := 202.0 + fmod(float(k) * 17.0, 34.0)
		var drx := 40.0 + fmod(float(k) * 23.0, 34.0)
		for j in 20:
			var dang := TAU * float(j) / 20.0
			dpts.append(Vector2(dcx + cos(dang) * drx,
				dcy + sin(dang) * drx * 0.30))
		dust.polygon = dpts
		dust.color = Color(0.88, 0.78, 0.64,
			0.09 + fmod(float(k) * 0.037, 0.08))
		mountain_node.add_child(dust)
	# puing jatuh mengiringi gunung (partikel fx yang sudah ada)
	for k in 10:
		var rub := Polygon2D.new()
		var rs := 7.0 + float(k % 4) * 4.0
		rub.polygon = PackedVector2Array([Vector2(-rs, rs * 0.6),
			Vector2(-rs * 0.3, -rs), Vector2(rs, -rs * 0.4),
			Vector2(rs * 0.6, rs)])
		rub.color = Color(0.45, 0.34, 0.30, 0.95)
		rub.position = Vector2(120.0 + float(k) * 52.0, 180.0)
		rub.z_index = 61
		cutscene_layer.add_child(rub)
		teleport_fx.append({"node": rub, "t": 0.0, "kind": "spark",
			"vel": Vector2(sin(float(k) * 2.1) * 36.0, 300.0)})


func _entity_speed() -> float:
	if stage.get("world", "") == "boss":
		return 350.0 if boss_phase == 1 else 395.0
	var base := 430.0 + float(stage.get("speed", 18)) * 9.0
	if dash_timer > 0.0:
		base *= 1.45
	return base


func _obstacle_tag(text: String, color: Color) -> Label:
	# Label jenjang/telegraph di atas musuh (golem/penyihir/pengawal
	# belum punya sprite khusus: obstacle yang ada + label sesuai
	# dokumen, dicatat sebagai sisa art). Di ui_layer agar terbaca.
	var l := label(text, Vector2.ZERO, Vector2(220, 40), 24, color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.visible = text != ""
	return l


func spawn_obstacle(kind: String = "", at_lane: int = -1,
		in_pair: bool = false) -> void:
	var explicit_kind := kind != ""
	if kind == "":
		var pool: Array = stage.get("enemy_pool", [])
		if stage["world"] == "real" or pool.is_empty():
			var flat := ["car", "car", "cone", "hole", "truck"]
			if int(stage["id"]) == 1:
				flat = ["cone", "cone", "hole"]
			kind = flat[rng.randi_range(0, flat.size() - 1)]
		else:
			var total := 0
			for entry in pool:
				if in_pair and str(entry[0]) == "golem":
					continue
				total += int(entry[1])
			var roll := rng.randi_range(1, maxi(total, 1))
			kind = str(pool[0][0])
			for entry in pool:
				if in_pair and str(entry[0]) == "golem":
					continue
				roll -= int(entry[1])
				if roll <= 0:
					kind = str(entry[0])
					break
	# Golem raksasa tidak boleh bertumpuk musuh lain (QC siklus 1:
	# serigala/bandit bertumpuk di lengannya): golem hanya spawn bila
	# zona atas bersih, dan selama golem masih di zona atas tidak ada
	# musuh acak lain yang spawn menempel badannya. Spawn eksplisit
	# (staging/smoke/pisau bandit) tidak diblokir.
	if not explicit_kind:
		for other in obstacles:
			if bool(other["passed"]) or bool(other["hit"]):
				continue
			if kind == "golem" and float(other["y"]) < 300.0:
				kind = "goblin"
				break
			if kind != "golem" and str(other["kind"]) == "golem" \
					and float(other["y"]) < 300.0:
				return
	var l := at_lane if at_lane >= 0 else rng.randi_range(0, 2)
	var tex := kind
	var scale_v := 0.8
	# Obstacle v6: ukuran tampil mengikuti saran art, half_h tabrakan
	# tidak berubah. Slime/goblin/trap v5; serigala/bandit v7.
	var v6_name := ""
	var v6_h := 0.0
	var tag_text := ""
	var tag_color := Color(1, 0.9, 0.5)
	match kind:
		"car":
			tex = ["car_blue", "car_yellow", "car_white"][rng.randi_range(0, 2)]
			scale_v = 0.60
			v6_name = "real_" + tex
			v6_h = 200.0
		"truck":
			scale_v = 0.56
			v6_name = "real_truck"
			v6_h = 228.0
		"cone":
			scale_v = 0.85
			v6_name = "real_cone"
			v6_h = 86.0
		"hole":
			scale_v = 0.85
			v6_name = "real_hole"
			v6_h = 142.0
		"slime":
			if _v5_ok("slime"):
				tex = "slime_0"
				scale_v = _enemy_scale("slime")
			else:
				scale_v = 0.64
		"goblin":
			if _v5_ok("goblin"):
				tex = "goblin_0"
				scale_v = _enemy_scale("goblin")
			else:
				scale_v = 0.54
		"wolf":
			tex = "wolf_0"
			scale_v = _enemy_scale("wolf")
		"bandit":
			tex = "bandit_0"
			scale_v = _enemy_scale("bandit")
		"trap":
			tex = "magic_trap"
			scale_v = 0.9
		"cart":
			scale_v = 0.60
			v6_name = "isekai_cart"
			v6_h = 185.0
		"golem":
			# Sprite v7 wajib; fallback polos tanpa label placeholder
			# (temuan QC v0.7: label GOLEM/PENYIHIR/PENGAWAL dihapus).
			if textures_v7.has("golem_0"):
				tex = "golem_0"
				scale_v = _enemy_scale("golem")
			else:
				tex = "isekai_rock"
				v6_name = "isekai_rock"
				v6_h = display_h("golem")
		"wizard":
			if textures_v7.has("mage_0"):
				tex = "mage_0"
				scale_v = _enemy_scale("wizard")
			elif _v5_ok("goblin"):
				tex = "goblin_0"
				scale_v = display_h("wizard") / float(CONTENT_H["goblin_0"])
			else:
				tex = "goblin"
				scale_v = 0.78
		"guard":
			if textures_v7.has("guard_0"):
				tex = "guard_0"
				scale_v = _enemy_scale("guard")
			elif textures_v7.has("bandit_0"):
				tex = "bandit_0"
				scale_v = display_h("guard") / float(CONTENT_H["bandit_0"])
			elif _v5_ok("goblin"):
				tex = "goblin_0"
				scale_v = display_h("guard") / float(CONTENT_H["goblin_0"])
			else:
				tex = "goblin"
				scale_v = 0.94
		"knife":
			if textures_v7.has("knife"):
				tex = "knife"
				scale_v = 68.0 / float(CONTENT_H["knife"])
			else:
				tex = "cone"
				scale_v = 0.42
		"fireball":
			scale_v = 0.95
		"bolt":  # proyektil sihir penyihir (charge glow -> tembak)
			tex = "fireball"
			scale_v = 0.72
		"rubble":
			tex = "isekai_rock"
			v6_name = "isekai_rock"
			v6_h = 118.0
	var y := -180.0 if kind in ["car", "truck", "cart", "golem"] else -110.0
	if kind == "fireball":
		y = (boss_node.position.y + 110.0) if boss_node else 520.0
	var node: Node2D
	var enemy_parts := {}
	if kind in SCALE_CHART and _part_rig_ok(kind):
		# Skeleton part v8: container + part berputar di sendi.
		node = Node2D.new()
		node.position = Vector2(LANES[l], y)
		sprite_layer.add_child(node)
		enemy_parts = make_part_group(kind, node)["parts"]
	elif v6_name != "" and textures_v6.has(v6_name):
		tex = v6_name
		scale_v = v6_h / float(textures_v6[v6_name].get_height())
		node = sprite_tex(textures_v6[v6_name], Vector2(LANES[l], y), scale_v)
	elif textures_v7.has(tex):
		node = sprite_tex(textures_v7[tex], Vector2(LANES[l], y), scale_v)
	else:
		node = sprite(tex, Vector2(LANES[l], y), scale_v)
	# Tint golden-hour ringan semua musuh isekai (rim/tint premium);
	# dunia nyata + boss tidak ditint di sini.
	if kind in ["slime", "goblin", "wolf", "bandit", "wizard", "guard",
			"golem"]:
		node.modulate = Color(1.06, 1.0, 0.92)
	var half_h := 60.0
	match kind:
		"car": half_h = 92.0
		"truck": half_h = 116.0
		"cart": half_h = 84.0
		"goblin": half_h = 66.0
		"wolf": half_h = 58.0
		"bandit": half_h = 66.0
		"golem": half_h = 84.0
		"wizard": half_h = 66.0
		"guard": half_h = 72.0
		"knife": half_h = 34.0
		"bolt": half_h = 40.0
		"rubble": half_h = 34.0
	var tag := _obstacle_tag(tag_text, tag_color)
	obstacles.append({"node": node, "lane": l, "y": y, "x": LANES[l],
		"kind": kind, "hit": false, "passed": false, "half_h": half_h,
		"base_scale": scale_v, "phase": randf() * TAU, "frame": tex,
		"exp_state": "none", "threat_lane": l, "left_y": -9999.0,
		"entered_lane": false, "decoy_timer": 0.0, "behavior_done": false,
		"telegraph_timer": 0.0, "telegraph_kind": "", "target_lane": l,
		"cast_timer": 0.0, "harmless": false, "sweep_lane": -1,
		"sweep_timer": 0.0, "sweep_threatened": false, "sweep_paid": false,
		"threw_knife": false, "tag": tag, "tag_text": tag_text,
		"inactive_timer": 0.0, "parts": enemy_parts,
		"static_arena": false, "static_timer": 0.0})
	pose_obstacle(obstacles[obstacles.size() - 1], 0.0)


func spawn_pickup(kind: String) -> void:
	var l := rng.randi_range(0, 2)
	var tex: String = {"coin": "coin", "flag": "flag"}[kind]
	var node := sprite(tex, Vector2(LANES[l], -90), 0.8)
	pickups.append({"node": node, "lane": l, "y": -90.0, "kind": kind, "taken": false,
		"phase": randf() * TAU})


func _set_obstacle_frame(o: Dictionary, frame_name: String) -> void:
	if not (o.get("parts", {}) as Dictionary).is_empty():
		return  # part rig: gerak sendi, bukan ganti frame
	if str(o.get("frame", "")) == frame_name:
		return
	var tex: Texture2D = textures_v7.get(frame_name,
		textures_v5.get(frame_name))
	if tex == null:
		return
	(o["node"] as Sprite2D).texture = tex
	o["frame"] = frame_name


func _pose_enemy_parts(o: Dictionary, parts: Dictionary, ph: float) -> void:
	# Idle/run skeleton musuh v0.10: amplitudo diperbesar agar gerak
	# terbaca antarframe (temuan golem/penyihir subtil v0.8).
	# Telegraph = senjata terangkat + getar; attack = ayunan ekstrem;
	# react = goyang kena/terhindar (node-level di pose_obstacle).
	var kind := str(o["kind"])
	var tele := float(o.get("telegraph_timer", 0.0)) > 0.0
	var atk := clampf(float(o.get("attack_timer", 0.0)) / 0.45, 0.0, 1.0)
	var tremble := sin(time_alive * 42.0 + float(o.get("phase", 0.0))) * 0.045
	var t := time_alive + float(o.get("phase", 0.0))
	match kind:
		"slime":  # squash-stretch besar; siap lompat saat dekat Heri
			var sq := sin(ph * 1.35) * (0.45 if float(o.get("arena_scale", 1.0)) > 1.0 else 1.0)
			var ready := float(o.get("telegraph_timer", 0.0)) > 0.0 \
					or float(o["y"]) > PLAYER_Y - 430.0 \
				and not bool(o.get("passed", false))
			_part_scale(parts, "body", Vector2(
				1.0 + sq * 0.16 + (0.10 if ready else 0.0),
				1.0 - sq * 0.18 - (0.12 if ready else 0.0)))
			_part_scale(parts, "core", Vector2.ONE * (1.0 - sq * 0.10))
			_rot(parts, "face", sq * 0.07 + (tremble if ready else 0.0))
		"goblin":  # ayun senjata lebar + langkah; dekat = senjata naik
			var gready := float(o.get("telegraph_timer", 0.0)) > 0.0 \
					or float(o["y"]) > PLAYER_Y - 460.0 \
				and not bool(o.get("passed", false))
			_rot(parts, "arm_weapon", (-0.95 + tremble) if gready
				else sin(ph * 0.9) * 0.38 - 0.08 + atk * 1.15)
			_rot(parts, "arm_r", -sin(ph) * 0.30)
			_rot(parts, "leg_l", sin(ph) * 0.10)
			_rot(parts, "leg_r", -sin(ph) * 0.10)
			_rot(parts, "head", sin(ph * 0.9 - 0.5) * 0.09)
			_rot(parts, "torso", sin(ph) * 0.07)
		"wolf":  # ekor kibas lebar, kaki trot, kepala menunduk telegraph
			_part_scale(parts, "body", Vector2(1.0,
				1.0 + sin(t * 3.4) * 0.035))
			_rot(parts, "tail", sin(ph * 1.6) * 0.34)
			_rot(parts, "head", (0.27 + tremble) if tele
				else sin(ph * 1.2) * 0.07 - atk * 0.30)
			_rot(parts, "leg_front", sin(ph * 1.2) * 0.08)
			_rot(parts, "leg_side", -sin(ph * 1.2) * 0.08)
		"bandit":  # pisau terangkat tinggi + getar; serangan ayun turun
			_rot(parts, "arm_knife", (-1.18 + tremble) if tele
				else sin(ph * 0.9) * 0.32 + atk * 1.55)
			_rot(parts, "arm_r", -sin(ph) * 0.28)
			_rot(parts, "leg_l", sin(ph) * 0.10)
			_rot(parts, "leg_r", -sin(ph) * 0.10)
			_rot(parts, "scarf_tail", sin(ph * 1.5 - 0.8) * 0.20)
			_rot(parts, "head", sin(ph * 0.7) * 0.07
				+ (0.10 if tele else 0.0))
		"wizard":  # tongkat naik tinggi saat cast, kristal membesar
			var casting := float(o.get("cast_timer", 0.0)) > 0.0
			_rot(parts, "staff", sin(t * 2.2) * 0.12
				- (0.48 + tremble if casting else 0.0))
			var glow := 1.0 + sin(t * (11.0 if casting else 5.0)) \
				* (0.34 if casting else 0.14) + (0.18 if casting else 0.0)
			_part_scale(parts, "crystal", Vector2.ONE * glow)
			_rot(parts, "arm_r", sin(t * 2.2 - 0.6) * 0.14
				- (0.30 if casting else 0.0))
			_rot(parts, "head", sin(t * 1.6) * 0.06
				- (0.08 if casting else 0.0))
			_part_scale(parts, "robe", Vector2(1.0 + sin(t * 2.2) * 0.02,
				1.0 + sin(t * 2.2) * 0.028))
		"guard":  # tombak ditarik + getar, sapuan menyamping lebar
			var sweeping := float(o.get("sweep_timer", 0.0)) > 0.0
			var sweep_dir := signi(int(o.get("sweep_lane", o["lane"]))
				- int(o["lane"]))
			_rot(parts, "spear", float(sweep_dir) * 1.28 if sweeping
				else (float(sweep_dir) * 0.68 + tremble if tele
				else sin(ph * 0.8) * 0.11))
			_rot(parts, "cape", sin(ph * 1.4 - 0.9) * 0.16)
			_rot(parts, "leg_l", sin(ph) * 0.08)
			_rot(parts, "leg_r", -sin(ph) * 0.08)
			_rot(parts, "head", sin(ph * 0.6) * 0.05
				+ float(sweep_dir) * (0.12 if tele or sweeping else 0.0))
		"golem":  # napas berat; arena: lengan lempar batu telegraph/attack
			var breath := sin(ph * 0.45)
			_part_scale(parts, "torso", Vector2(1.0 + breath * 0.032,
				1.0 + breath * 0.045))
			var gtele := bool(o.get("static_arena", false)) \
				and midboss_active and arena_kind == "golem" \
				and (midboss_throw_timer < 0.65 or _rock_charging()) \
				and midboss_escape_t < 0.0
			_rot(parts, "arm_l", breath * 0.13 - atk * 0.35)
			_rot(parts, "arm_r", (-0.62 + tremble) if gtele
				else -breath * 0.13 + atk * 0.55)
			# Lengan skala alami (tanpa kompres/transparan: arena golem
			# memang menghadang 3 track, batu+target yang bicara).
			_rot(parts, "leg_l", breath * 0.09)
			_rot(parts, "leg_r", -breath * 0.09)
			_rot(parts, "head", breath * 0.045
				+ (0.09 if gtele else 0.0) - atk * 0.10)
			_part_scale(parts, "core",
				Vector2.ONE * (1.0 + sin(t * 4.5) * 0.14
				+ (0.12 if gtele else 0.0)))


func pose_obstacle(o: Dictionary, delta: float) -> void:
	if delta > 0.0:
		o["react_timer"] = maxf(0.0, float(o.get("react_timer", 0.0)) - delta)
		o["attack_timer"] = maxf(0.0,
			float(o.get("attack_timer", 0.0)) - delta)
	var node := o["node"] as Node2D
	# Perspektif jarak v0.8: skala tampil = skala chart x faktor y.
	# Hitbox (half_h + collision_lateral) TIDAK ikut perspektif.
	var pf := perspective_factor(float(o["y"]))
	var bs := float(o.get("base_scale", 0.8)) * pf \
			* float(o.get("arena_scale", 1.0))
	o["persp"] = pf
	var ph := time_alive * 9.0 + float(o.get("phase", 0.0))
	var ox := float(o.get("x", LANES[int(o["lane"])]))
	node.position = Vector2(ox, float(o["y"]) - float(o.get("hop_h", 0.0)))
	node.rotation = 0.0
	node.scale = Vector2.ONE * bs
	# Anchor bottom-center musuh chart: kaki menapak garis yang sama
	# (y + half_h + 14) berapa pun ukuran canvas/part.
	var parts_o: Dictionary = o.get("parts", {})
	if not parts_o.is_empty() and part_meta.has(str(o["kind"])):
		var meta_o: Dictionary = part_meta[str(o["kind"])]
		node.position.y = float(o["y"]) + float(o["half_h"]) + 14.0 \
			- (float(meta_o["bottom"]) - float(meta_o["center"][1])) * bs
	elif str(o["kind"]) in SCALE_CHART and node is Sprite2D \
			and (node as Sprite2D).texture:
		node.position.y = float(o["y"]) + float(o["half_h"]) + 14.0 \
			- float((node as Sprite2D).texture.get_height()) * bs * 0.5
	if not parts_o.is_empty():
		_pose_enemy_parts(o, parts_o, ph)
	# label jenjang/telegraph mengikuti musuh
	var tag: Label = o.get("tag", null)
	if tag and is_instance_valid(tag):
		var tag_text := str(o.get("tag_text", ""))
		if float(o.get("decoy_timer", 0.0)) > 0.0:
			tag_text = "✦ ✦ ✦"
		elif float(o.get("telegraph_timer", 0.0)) > 0.0:
			tag_text = ""  # badge telegraph besar digambar di _draw
		tag.text = tag_text
		tag.visible = tag_text != ""
		_place(tag, Rect2(ox - 110.0,
			float(o["y"]) - float(o["half_h"]) - 62.0, 220, 40))
	match str(o["kind"]):
		"slime":  # squash-stretch: frame berganti seirama tanda squash
			var sq := sin(ph * 1.35) * (0.45 if float(o.get("arena_scale", 1.0)) > 1.0 else 1.0)
			if _v5_ok("slime"):
				_set_obstacle_frame(o, "slime_0" if sq >= 0.0 else "slime_1")
				node.scale = Vector2(bs * (1.0 + sq * 0.10), bs * (1.0 - sq * 0.10))
			else:
				node.scale = Vector2(bs * (1.0 + sq * 0.14), bs * (1.0 - sq * 0.14))
			node.position.y -= absf(cos(ph * 1.35)) * 12.0
		"goblin":  # langkah 2 frame + bob + miring bergantian
			if _v5_ok("goblin"):
				_set_obstacle_frame(o, "goblin_0" if sin(ph) >= 0.0 else "goblin_1")
				node.rotation = sin(ph) * 0.05
			else:
				node.rotation = sin(ph) * 0.09
			node.position.y -= absf(sin(ph)) * 13.0
			node.rotation += sin(ph) * 0.03
		"trap":  # jebakan sihir berputar + berdenyut
			node.rotation = fmod(time_alive * 1.4 + float(o.get("phase", 0.0)), TAU)
			var pu := 1.0 + sin(time_alive * 6.0 + float(o.get("phase", 0.0))) * 0.08
			node.scale = Vector2.ONE * bs * pu
		"fireball", "bolt":
			node.rotation = fmod(time_alive * 7.0 + float(o.get("phase", 0.0)), TAU)
			node.scale = Vector2.ONE * bs * (1.0 + sin(time_alive * 16.0 + float(o.get("phase", 0.0))) * 0.10)
		"cart":
			node.rotation = sin(ph * 0.8) * 0.045
			node.position.y += sin(ph * 1.6) * 2.0
		"car", "truck":
			node.position.x += sin(time_alive * 31.0 + float(o.get("phase", 0.0))) * 1.4
		"wolf":  # lari 2 frame; menunduk saat telegraph terjang
			if textures_v7.has("wolf_0"):
				_set_obstacle_frame(o, "wolf_0" if sin(ph * 1.2) >= 0.0 else "wolf_1")
			node.position.y -= absf(sin(ph * 1.2)) * 11.0
			if float(o.get("telegraph_timer", 0.0)) > 0.0:
				node.rotation = 0.14
				node.scale = Vector2(bs * 1.10, bs * 0.86)
			elif float(o.get("attack_timer", 0.0)) > 0.0:
				node.rotation = -0.16
				node.scale = Vector2(bs * 0.94, bs * 1.08)
		"bandit":  # langkah 2 frame; tangan naik saat telegraph
			if textures_v7.has("bandit_0"):
				var tele := float(o.get("telegraph_timer", 0.0)) > 0.0
				_set_obstacle_frame(o, "bandit_1" if tele or sin(ph) < 0.0 else "bandit_0")
			node.position.y -= absf(sin(ph)) * 10.0
			node.rotation = sin(ph) * 0.06
		"guard":  # sprite khusus bila ada, else frame bandit placeholder
			var gtele := float(o.get("telegraph_timer", 0.0)) > 0.0
			if textures_v7.has("guard_0"):
				_set_obstacle_frame(o, "guard_1" if gtele \
					or float(o.get("sweep_timer", 0.0)) > 0.0 else "guard_0")
			elif textures_v7.has("bandit_0"):
				_set_obstacle_frame(o, "bandit_1" if gtele or sin(ph) < 0.0 else "bandit_0")
			node.position.y -= absf(sin(ph)) * 9.0
			node.rotation = sin(ph) * 0.05
		"golem":  # langkah berat lambat, 2 frame bila sprite ada
			if textures_v7.has("golem_0"):
				_set_obstacle_frame(o, "golem_0" if sin(ph * 0.45) >= 0.0 else "golem_1")
			node.rotation = sin(ph * 0.45) * 0.035
			node.position.y -= absf(sin(ph * 0.45)) * 6.0
		"wizard":  # melayang; berdenyut saat memasang jebakan
			if textures_v7.has("mage_0"):
				_set_obstacle_frame(o, "mage_1" \
					if float(o.get("cast_timer", 0.0)) > 0.0 else "mage_0")
			elif _v5_ok("goblin"):
				_set_obstacle_frame(o, "goblin_0" if sin(ph * 0.7) >= 0.0 else "goblin_1")
			node.position.y += sin(time_alive * 3.2 + float(o.get("phase", 0.0))) * 14.0
			if float(o.get("cast_timer", 0.0)) > 0.0:
				var pu2 := 1.0 + sin(time_alive * 10.0) * 0.07
				node.scale = Vector2.ONE * bs * pu2
		"knife":
			# sprite pisau diagonal ujung kanan-atas: putar 2,45 rad agar
			# ujung menghadap Heri di bawah; placeholder cone 2,6 rad
			node.rotation = 2.45 + sin(ph * 2.0) * 0.2 \
				if textures_v7.has("knife") else 2.6 + sin(ph * 2.0) * 0.3
	# Reaksi kena/terhindar: goyang + squash + loncat kaget (perfect)
	# atau tint merah (dash/teleport menembus / tabrakan).
	var react := clampf(float(o.get("react_timer", 0.0)) / 0.5, 0.0, 1.0)
	if react > 0.0:
		node.rotation += (0.16 + sin(react * 26.0) * 0.05) * react
		node.scale.x *= 1.0 + sin(react * PI) * 0.10
		node.scale.y *= 1.0 - sin(react * PI) * 0.12
		if str(o.get("react_kind", "")) == "surprise":
			node.position.y -= sin(react * PI) * 16.0
	if float(o.get("decoy_timer", 0.0)) > 0.0:
		node.modulate = Color(1, 1, 1, 0.75)
		node.rotation = sin(time_alive * 7.0 + float(o.get("phase", 0.0))) * 0.12
	elif react > 0.0 and str(o.get("react_kind", "")) == "hit":
		node.modulate = Color(1.0 + react * 0.9, 1.0 - react * 0.35,
			1.0 - react * 0.35, 1.0)
	elif str(o["kind"]) == "bolt":
		node.modulate = Color(0.42, 0.72, 1.65)  # bolt biru-ungu palet
	else:
		node.modulate = Color(1, 1, 1,
			0.45 if float(o.get("inactive_timer", 0.0)) > 0.0 else 1.0)


func pose_pickup(pk: Dictionary) -> void:
	var node := pk["node"] as Sprite2D
	var ph := time_alive * 5.0 + float(pk.get("phase", 0.0))
	node.position = Vector2(LANES[int(pk["lane"])], float(pk["y"]) + sin(ph) * 5.0)
	node.rotation = 0.0
	node.scale = Vector2.ONE * 0.8 * perspective_factor(float(pk["y"]))
	match str(pk["kind"]):
		"coin":
			# lantai edge-on 0,38: koin tidak hilang jadi garis tipis
			node.scale.x = node.scale.y * maxf(absf(cos(ph * 1.4)), 0.38)
		"flag":
			node.rotation = sin(ph * 1.3) * 0.09


func _lane_move_closes_free(o: Dictionary, target_lane: int) -> bool:
	# Perpindahan lajur musuh dibatalkan bila akan menutup lajur bebas
	# terakhir di antara musuh yang sejajar (aturan 3 lajur v0.6).
	var occupied := {target_lane: true}
	for other in obstacles:
		if other == o or bool(other["hit"]) or bool(other["passed"]):
			continue
		if float(other.get("decoy_timer", 0.0)) > 0.0:
			continue
		if absf(float(other["y"]) - float(o["y"])) < 170.0:
			occupied[int(other["lane"])] = true
	return occupied.size() >= 3


func _update_obstacle_behavior(o: Dictionary, delta: float) -> void:
	var kind := str(o["kind"])
	if bool(o["hit"]) or bool(o["passed"]) or bool(o.get("harmless", false)) \
			or float(o.get("decoy_timer", 0.0)) > 0.0:
		return
	# telegraph berjalan -> komitmen saat timer habis
	if float(o.get("telegraph_timer", 0.0)) > 0.0:
		o["telegraph_timer"] = float(o["telegraph_timer"]) - delta
		if float(o["telegraph_timer"]) <= 0.0:
			match kind:
				"slime", "goblin":
					o["attack_timer"] = 0.45
					o["behavior_done"] = true
				"wolf", "bandit":
					var target := int(o.get("target_lane", o["lane"]))
					if kind == "bandit":
						target = lane  # berkomitmen ke lajur Heri saat ini
					if target != int(o["lane"]) \
							and not _lane_move_closes_free(o, target):
						o["lane"] = target
					o["attack_timer"] = 0.45
					o["behavior_done"] = true
				"guard":
					o["sweep_timer"] = 0.5
					o["behavior_done"] = true
		return
	if bool(o.get("behavior_done", false)):
		# bandit melempar pisau sesudah bergeser (bisa dihindari pindah lajur)
		if kind == "bandit" and not bool(o.get("threw_knife", false)) \
				and float(o["y"]) >= PLAYER_Y - 380.0:
			o["threw_knife"] = true
			o["attack_timer"] = 0.45
			spawn_obstacle("knife", lane)
			var knife: Dictionary = obstacles[obstacles.size() - 1]
			knife["x"] = float(o.get("x", LANES[int(o["lane"])]))
			knife["y"] = float(o["y"]) + 50.0
			pose_obstacle(knife, 0.0)
		return
	match kind:
		"slime", "goblin":  # ancang squash/senjata + ikon ! seragam
			if float(o["y"]) >= PLAYER_Y - 470.0:
				o["target_lane"] = int(o["lane"])
				o["telegraph_timer"] = 0.55
		"wolf":
			if float(o["y"]) >= PLAYER_Y - 640.0:
				var dirs: Array = []
				if int(o["lane"]) > 0:
					dirs.append(int(o["lane"]) - 1)
				if int(o["lane"]) < 2:
					dirs.append(int(o["lane"]) + 1)
				dirs.shuffle()
				for d in dirs:
					if not _lane_move_closes_free(o, d):
						o["target_lane"] = d
						o["telegraph_timer"] = 0.6
						break
				if float(o.get("telegraph_timer", 0.0)) <= 0.0:
					o["behavior_done"] = true
		"bandit":
			if float(o["y"]) >= PLAYER_Y - 700.0:
				o["telegraph_timer"] = 0.7
		"wizard":
			if float(o["y"]) >= PLAYER_Y - 640.0:
				o["cast_timer"] = 0.85
				o["behavior_done"] = true
		"guard":
			if float(o["y"]) >= PLAYER_Y - 660.0:
				var sides: Array = []
				if int(o["lane"]) > 0:
					sides.append(int(o["lane"]) - 1)
				if int(o["lane"]) < 2:
					sides.append(int(o["lane"]) + 1)
				o["sweep_lane"] = sides[rng.randi_range(0, sides.size() - 1)]
				o["sweep_threatened"] = lane == int(o["sweep_lane"])
				o["telegraph_timer"] = 0.6


func _update_entities(delta: float) -> void:
	var vy := _entity_speed() * delta
	var to_remove: Array = []
	# snapshot: perilaku bandit/penyihir bisa spawn obstacle baru
	for o in obstacles.duplicate():
		if not obstacles.has(o):
			continue
		var kind := str(o["kind"])
		if bool(o.get("static_arena", false)):
			pose_obstacle(o, delta)
			continue
		if float(o.get("static_timer", 0.0)) > 0.0:
			o["static_timer"] = float(o["static_timer"]) - delta
			(o["node"] as Node2D).modulate.a = clampf(
				float(o["static_timer"]) / 0.5, 0.0, 1.0)
			if float(o["static_timer"]) <= 0.0:
				to_remove.append(o)
				continue
		# timer status
		if float(o.get("decoy_timer", 0.0)) > 0.0:
			o["decoy_timer"] = maxf(float(o["decoy_timer"]) - delta, 0.0)
		if float(o.get("inactive_timer", 0.0)) > 0.0:
			o["inactive_timer"] = maxf(float(o["inactive_timer"]) - delta, 0.0)
		var casting := float(o.get("cast_timer", 0.0)) > 0.0
		if casting:
			o["cast_timer"] = float(o["cast_timer"]) - delta
			if float(o["cast_timer"]) <= 0.0:
					# charge selesai: proyektil sihir ke lajur Heri saat itu
				# (target ring di tanah, bisa dihindari pindah lajur)
				spawn_obstacle("bolt", lane)
				var bolt_o: Dictionary = obstacles[obstacles.size() - 1]
				bolt_o["x"] = float(o.get("x", LANES[int(o["lane"])]))
				bolt_o["y"] = float(o["y"]) + 30.0
				pose_obstacle(bolt_o, 0.0)
				o["attack_timer"] = 0.45
				play_sound("throw", -8.0)
				o["harmless"] = true
				o["exp_state"] = "void"
		_update_obstacle_behavior(o, delta)
		# sapuan tombak pengawal: lajur sebelah ikut berbahaya 0,5 dtk
		if float(o.get("sweep_timer", 0.0)) > 0.0:
			o["sweep_timer"] = float(o["sweep_timer"]) - delta
			if not bool(o["hit"]) and lane == int(o.get("sweep_lane", -1)) \
					and absf(float(o["y"]) - PLAYER_Y) < float(o["half_h"]) + 62.0 \
					and absf(player_x - LANES[int(o["sweep_lane"])]) \
						< collision_lateral():
				o["hit"] = true
				o["exp_state"] = "void"
				apply_collision("guard", o)
			elif float(o["sweep_timer"]) <= 0.0 and bool(o.get("sweep_threatened", false)) \
					and not bool(o.get("sweep_paid", false)) and not bool(o["hit"]) \
					and lane != int(o.get("sweep_lane", -1)):
				o["sweep_paid"] = true
				award_dodge_exp("near", {"kind": "guard", "exp_state": "none"})
		# gerak vertikal per jenis
		# Lawan DIAM di dunia: tertarik turun secepat scroll (Heri
		# auto-maju mendekat), bukan mengejar. Hanya proyektil
		# (pisau/bolt/bola api) bergerak lebih cepat dari dunia.
		var speed_mult := 1.0
		if kind == "rubble":
			speed_mult = 0.0  # puing batu arena diam sesaat
		elif kind in ["knife", "bolt", "fireball"]:
			speed_mult = 1.5
		o["y"] = float(o["y"]) + vy * speed_mult
		# gerak lateral menuju lajur (terjang/geser terlihat, bukan teleport)
		var lat_speed := 10000.0
		if kind == "wolf":
			lat_speed = 950.0
		elif kind in ["bandit", "guard", "knife", "bolt"]:
			lat_speed = 780.0
		o["x"] = move_toward(float(o.get("x", LANES[int(o["lane"])])),
			LANES[int(o["lane"])], lat_speed * delta)
		pose_obstacle(o, delta)
		var oy := float(o["y"])
		# --- kunci ancaman di PLAYER_Y-420 ---
		if str(o.get("exp_state", "none")) == "none" and oy >= PLAYER_Y - 420.0:
			o["threat_lane"] = int(o["lane"])
			o["exp_state"] = "locked" if int(o["lane"]) == lane else "void"
			if route_exp_mult <= 0.0:
				o["exp_state"] = "void"
		if int(o["lane"]) == lane and oy >= PLAYER_Y - 420.0 \
				and oy <= PLAYER_Y + 60.0:
			o["entered_lane"] = true
			o["left_y"] = -9999.0
		elif bool(o.get("entered_lane", false)) \
				and float(o.get("left_y", -9999.0)) < -9000.0:
			o["left_y"] = oy
		# --- tabrakan / dash-through ---
		var dy := absf(oy - PLAYER_Y)
		var would_hit := not bool(o["hit"]) and not bool(o["passed"]) \
			and not bool(o.get("harmless", false)) \
			and float(o.get("decoy_timer", 0.0)) <= 0.0 \
			and float(o.get("inactive_timer", 0.0)) <= 0.0 \
			and dy < float(o["half_h"]) + 62.0 \
			and absf(player_x - float(o.get("x", LANES[int(o["lane"])]))) \
				< collision_lateral()
		if would_hit:
			if dash_timer > 0.0:
				if dash_through_count < 3 \
						and str(o.get("exp_state", "")) != "claimed":
					dash_through_count += 1
					award_dodge_exp("dash", o)
				o["hit"] = true  # sudah ditembus, jangan dinilai ulang
				o["passed"] = true
				o["react_timer"] = 0.5
				o["react_kind"] = "hit"
			elif invuln > 0.0:
				o["hit"] = true
				if str(o.get("exp_state", "")) != "claimed":
					o["exp_state"] = "void"
			else:
				o["hit"] = true
				o["exp_state"] = "void"
				o["react_timer"] = 0.5
				o["react_kind"] = "hit"
				apply_collision(kind, o)
		elif not bool(o["passed"]) and oy > PLAYER_Y + 110.0:
			o["passed"] = true
			if not bool(o["hit"]) and float(o.get("decoy_timer", 0.0)) <= 0.0 \
					and not bool(o.get("harmless", false)) \
					and str(o.get("exp_state", "")) != "claimed" \
					and route_exp_mult > 0.0:
				var left_y := float(o.get("left_y", -9999.0))
				var danger := PLAYER_Y - danger_start_px()
				var lateral := absf(player_x - float(o.get("x", LANES[int(o["lane"])])))
				var category := ""
				if bool(o.get("entered_lane", false)) and left_y >= danger \
						and left_y <= PLAYER_Y + 60.0:
					category = "perfect"
				elif str(o.get("exp_state", "")) == "locked":
					# Batas bersih/nyaris: keluar lajur >300px sebelum
					# Heri = mengelak bersih (santai sesudah kunci);
					# 300px..zona bahaya = nyaris. (Dokumen tumpang
					# tindih di rentang ini; batas ini resolusinya.)
					if (left_y >= PLAYER_Y - 300.0 and left_y < danger) \
							or (lateral >= collision_lateral() and lateral < 150.0):
						category = "near"
					else:
						category = "clean"
				if category != "":
					award_dodge_exp(category, o)
		if oy > H + 220.0:
			to_remove.append(o)
	for o in to_remove:
		(o["node"] as Node).queue_free()
		var tag: Label = o.get("tag", null)
		if tag and is_instance_valid(tag):
			tag.queue_free()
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
	_update_hud()


func apply_collision(kind: String, _o: Dictionary = {}) -> void:
	if invuln > 0.0 or finished:
		return
	if negation_ready:
		# tak_terpegang dicek sebelum perisai, tanpa biaya stamina
		negation_ready = false
		negation_cd = 25.0
		perfect_chain.clear()
		invuln = 1.2
		hit_react = maxf(hit_react, 0.35)
		toast("Tak Terpegang! Tabrakan dinegasikan.")
		play_sound("upgrade")
		return
	if shield_active:
		shield_active = false
		invuln = 1.6 if has_skill_node("perisai_berlapis") else 1.2
		if has_skill_node("perisai_berlapis"):
			stamina = minf(stamina + 15.0, max_stamina())
		hit_react = maxf(hit_react, 0.35)
		toast("Perisai menahan tabrakan!")
		play_sound("upgrade")
		return
	perfect_chain.clear()  # tabrakan sungguhan mereset rantai
	var dmg := float(GameData.OBSTACLE_DAMAGE.get(kind, 12.0))
	var ptype: Dictionary = GameData.PACKAGE_TYPES[stage["type"]]
	dmg *= float(ptype["damage_mult"])
	var reduction := (1.0 - upgrade_level("tas") * 0.06) \
		* (1.0 - upgrade_level("jubah") * 0.08)
	if has_skill_node("tas_tahan_banting"):
		reduction *= 0.85
	dmg *= maxf(reduction, 0.55)  # total pengurangan maks -45%
	condition -= dmg
	hit_react = 1.0
	invuln = 1.1
	shake = 1.0
	slow_timer = 0.5 if has_skill_node("bahu_baja") else 1.0
	floater("-%d%%" % int(round(dmg)), Vector2(player_x, PLAYER_Y - 170.0),
		Color(1, 0.45, 0.4))
	play_sound("crash")
	if stage["world"] == "boss":
		var boss_hits := {"fireball": "Kena bola api",
			"sweep": "Kena sapuan api", "meteor": "Kena hujan proyektil"}
		toast("%s! HP Heri %d%%" % [boss_hits.get(kind, "Kena serangan"),
			int(maxf(condition, 0.0))], 2.4, true)
	else:
		var hit_names := {"wolf": "Serigala menerjang", "bandit": "Bandit menghadang",
			"knife": "Kena pisau bandit", "golem": "Nabrak golem",
			"rock": "Kena batu golem", "rubble": "Nabrak puing batu",
			"wizard": "Kena penyihir", "guard": "Kena tombak pengawal"}
		toast("%s! Kondisi paket %d%%" % [hit_names.get(kind, "Nabrak"),
			int(maxf(condition, 0.0))], 2.4, true)
	if condition <= 0.0:
		condition = 0.0
		if stage["world"] == "boss":
			finish_stage(false, "Heri tumbang di hadapan Raja Iblis.")
		else:
			finish_stage(false, "Paket rusak parah dan tidak bisa diantar.")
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
		reward += coins_collected  # nyaris tidak lagi membayar koin (v0.7)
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
	# Komit EXP menghindar rute: kumulatif cap stage belum first-clear
	# (gagal pun tetap disimpan dalam batas cap; quit yang membuang).
	route_settled = true
	flush_exp_popup()
	if not is_daily and route_first_clear and route_dodge_exp > 0:
		var cum: Dictionary = data.get("stage_dodge_exp", {}) \
			if data.get("stage_dodge_exp", {}) is Dictionary else {}
		var sid_key := str(int(stage.get("id", 0)))
		cum[sid_key] = int(cum.get(sid_key, 0)) + route_dodge_exp
		data["stage_dodge_exp"] = cum
	save_game()
	var level_after := level()
	if level_after > level_before:
		# EXP penyelesaian menaikkan level: draft antre di layar hasil.
		# (Level up dari EXP menghindar sudah diantre/dibuka saat kejadian;
		# level_before di sini sesudahnya, jadi tidak dobel.)
		data["pending_levelups"] = int(data.get("pending_levelups", 0)) \
			+ (level_after - level_before)
		save_game()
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


func _star_polygon(center: Vector2, radius: float, color: Color) -> Polygon2D:
	# Bintang prosedural: tekstur star.png berlatar kotak (kotak hantu
	# QC v0.9 di belakang bintang result) tidak dipakai lagi di sini.
	var pts := PackedVector2Array()
	for i in 10:
		var ang := -PI / 2.0 + float(i) * PI / 5.0
		var rr := radius if i % 2 == 0 else radius * 0.46
		pts.append(Vector2(cos(ang) * rr, sin(ang) * rr))
	var poly := Polygon2D.new()
	poly.polygon = pts
	poly.color = color
	poly.position = center
	ui_layer.add_child(poly)
	return poly


func _node_icon(id: String, center: Vector2, size: float) -> bool:
	# Ikon final PNG ui_v9 untuk node yang emoji-nya placeholder
	# (Badan Licin/Bayangan Paket/Tak Terpegang, QC v0.9).
	var tex: Texture2D = textures_v8.get("icon_node_" + id)
	if tex == null:
		return false
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ZERO
	t.texture = tex
	_place(t, Rect2(center - Vector2.ONE * size / 2.0, Vector2.ONE * size))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(t)
	return true


func _show_result(success: bool, reason: String, stars: int, reward: int,
		xp_gain: int, level_before: int, level_after: int, next_cb: Callable) -> void:
	last_result_success = success
	last_result_reason = reason
	last_result_stars = stars
	last_result_reward = reward
	last_result_xp = xp_gain
	last_result_level_before = level_before
	last_result_next = next_cb
	screen = "result"
	var world := str(stage["world"])
	clear_screen()
	queue_redraw()
	# Panel hasil: Heri besar di kiri (sekelas menu), bintang/reward di
	# kanan; kartu terisi, semua label inset >=28 dari border kanan dan
	# kasus terburuk (naik level + skill + COD + nyaris + catatan) muat.
	# panel dirapatkan (QC v0.9 s1: ruang kosong besar di bawah isi):
	# 120..880, strip progres di dasar panel, tombol mulai y908
	panel_wood(Rect2(48, 120, 624, 760), 28)
	panel(Rect2(56, 128, 608, 744), C_PAPER)
	# alas pill vertikal di belakang Heri utuh (sebelumnya lingkaran
	# potret yang diluberi jubah/syal — QC siklus 1)
	panel(Rect2(84, 318, 216, 428), Color(0.94, 0.90, 0.78), 108)
	# watermark bintang prosedural mengisi ruang bawah-kanan kartu
	_star_polygon(Vector2(482, 660), 104.0, Color(1, 0.82, 0.35, 0.16))
	var res_heri := Sprite2D.new()
	res_heri.texture = textures_canon.get(
		"heri_motor" if world == "real" else "heri_idle_isekai_0")
	res_heri.position = Vector2(192, 532)
	res_heri.scale = Vector2.ONE * (404.0 /
		float(res_heri.texture.get_height()))
	ui_layer.add_child(res_heri)
	if success:
		# heading sukses teal gelap (QC s1: hijau luar palet)
		label("PAKET SAMPAI!" if world != "boss" else "RAJA IBLIS TERTINDIH!",
			Vector2(84, 150), Vector2(552, 62),
			46 if world != "boss" else 40, C_TEAL_D)
		for i in 3:
			_star_polygon(Vector2(394 + i * 80, 260), 36.0,
				Color(0.75, 0.72, 0.68, 0.40) if i >= stars
				else Color(1.0, 0.80, 0.28))
		label(str(stage["outro"]), Vector2(324, 306), Vector2(312, 118), 25, C_INK)
		# baris pendek eksplisit: bullet tidak pernah menggantung di
		# akhir baris hasil wrap (QC v0.7 siklus 1)
		var lines := "Koin +%d  •  Kondisi %d%%" % [reward, int(condition)]
		if world != "boss":
			lines += "\nSisa %d dtk  •  EXP +%d" % [int(ceil(time_left)), xp_gain]
		elif xp_gain > 0:
			lines += "\nEXP selesai +%d" % xp_gain
		lines += "\n"
		if route_dodge_exp > 0:
			lines += "Menghindar +%d  (Lv.%d)\n" % [route_dodge_exp, level_after]
		elif xp_gain > 0:
			lines += "Level sekarang Lv.%d\n" % level_after
		if perfect_dodges > 0 or near_misses > 0:
			lines += "Sempurna x%d  •  Nyaris x%d\n" % [perfect_dodges, near_misses]
		if level_after > level_before:
			lines += "NAIK LEVEL! Lv.%d → Lv.%d\n" % [level_before, level_after]
		if last_picked_node == "teleportasi":
			lines += "Dash berevolusi: TELEPORTASI!\n"
		elif last_picked_node != "":
			lines += "Skill dipilih: %s\n" % \
				str(GameData.node_info(last_picked_node).get("label", last_picked_node))
		if int(data.get("pending_levelups", 0)) > 0:
			lines += "Pilih 1 dari 3 skill!\n"
		if str(stage["event"]) == "cod":
			lines += "COD %d/3%s\n" % [cod_coins,
				"" if cod_coins >= 3 else " (dipotong)"]
		label(lines, Vector2(324, 436), Vector2(312, 216), 23, C_INK)
		if result_note != "":
			label(result_note, Vector2(324, 652), Vector2(312, 100), 20, C_BROWN)
	else:
		# heading gagal ungu gelap (QC s1: marun luar palet)
		label("GAGAL", Vector2(84, 150), Vector2(552, 66), 48,
			Color(0.30, 0.17, 0.48))
		label(reason, Vector2(324, 290), Vector2(312, 150), 27, C_INK)
		label("Tidak apa-apa. Kurir juga manusia.\nCoba lagi, lajurnya dihafal pelan-pelan.",
			Vector2(324, 464), Vector2(312, 130), 24, Color(0.35, 0.32, 0.3))
	var total_stars := 0
	for k in (data.get("stars", {}) as Dictionary).keys():
		total_stars += int((data["stars"] as Dictionary)[k])
	# strip progres dasar panel: bintang/antar/Lv + bar EXP nyata
	panel(Rect2(84, 762, 552, 92), Color(0.93, 0.88, 0.74), 18)
	label("Bintang %d/60  •  Antar selesai %d  •  Lv.%d" % [total_stars,
		int(data.get("total_deliveries", 0)), level()],
		Vector2(108, 770), Vector2(504, 36), 24, Color(0.35, 0.32, 0.3))
	var prog_r := GameData.xp_progress(int(data.get("xp", 0)))
	var exp_track := ColorRect.new()
	_place(exp_track, Rect2(140, 818, 330, 16))
	exp_track.color = Color(0.55, 0.47, 0.36, 0.55)
	ui_layer.add_child(exp_track)
	var exp_fill := ColorRect.new()
	_place(exp_fill, Rect2(142, 820, 326.0 * clampf(
		float(prog_r[1]) / float(prog_r[2]), 0.0, 1.0), 12))
	exp_fill.color = Color(0.95, 0.72, 0.22)
	ui_layer.add_child(exp_fill)
	var exp_l := label("EXP %d/%d" % [int(prog_r[1]), int(prog_r[2])],
		Vector2(482, 808), Vector2(140, 36), 20, Color(0.42, 0.32, 0.18),
		HORIZONTAL_ALIGNMENT_LEFT)
	exp_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	var y := 908.0
	if int(data.get("pending_levelups", 0)) > 0:
		button("Pilih Skill (%d)" % int(data["pending_levelups"]),
			Rect2(140, y, 440, 84), func() -> void: show_draft("result"),
			C_GOLD, 34)
		y += 96
	if next_cb.is_valid():
		button("▶ Lanjut Cerita", Rect2(140, y, 440, 84), next_cb, C_PURPLE, 36)
		y += 96
	elif success and not is_daily and int(stage["id"]) < 20:
		var nid := int(stage["id"]) + 1
		button("▶ Stage %d" % nid, Rect2(140, y, 440, 84),
			func() -> void: start_stage(nid), C_GREEN, 36)
		y += 96
	button("↻ Ulangi", Rect2(90, y, 250, 76), func() -> void:
		if is_daily:
			start_daily()
		else:
			start_stage(int(stage["id"])), C_BLUE, 32)
	button("Menu", Rect2(380, y, 250, 76), show_menu, C_BROWN, 32)



# ------------------------------------------------- draft & skill tree v0.7
func _branch_color(branch: String) -> Color:
	if branch == "":
		return C_GOLD
	return Color.html(str(GameData.BRANCHES[branch]["color"]))


func _node_unlocks(id: String) -> Array:
	var out: Array = []
	for nid in GameData.SKILL_TREE.keys():
		if (GameData.SKILL_TREE[nid]["prereq"] as Array).has(id):
			out.append(str(GameData.SKILL_TREE[nid]["label"]))
	return out


func _ensure_pending_draft() -> Array:
	# Penawaran dibuat sekali lalu disimpan: menutup aplikasi di tengah
	# draft menampilkan 3 kartu yang sama (anti-reroll).
	var pending: Array = data.get("pending_draft", []) \
		if data.get("pending_draft", []) is Array else []
	if pending.size() == 3:
		return pending
	var owned := nodes_owned()
	var pool := GameData.eligible_nodes(owned, level())
	pending = GameData.draft_offer(owned, level(),
		int(data.get("run_seed", 1)), int(data.get("draft_count", 0)),
		data.get("draft_miss", {}) if data.get("draft_miss", {}) is Dictionary else {},
		data.get("filler_counts", {}) if data.get("filler_counts", {}) is Dictionary else {},
		screen == "game", condition)
	data["draft_miss"] = GameData.update_draft_miss(
		data.get("draft_miss", {}) if data.get("draft_miss", {}) is Dictionary else {},
		pool, pending)
	data["pending_draft"] = pending
	save_game()
	return pending


func show_draft(from: String) -> void:
	if int(data.get("pending_levelups", 0)) <= 0 and from != "game":
		return
	draft_return = from
	draft_open = true
	draft_selected = ""
	draft_lock_timer = 0.4
	if from == "game":
		paused = true
		if engine_player.playing:
			engine_player.stream_paused = true
	_build_draft_overlay()


func _close_draft_overlay() -> void:
	sprite_layer.visible = true
	fx_layer.visible = true
	draft_open = false
	if screen == "game":
		_update_hud()  # pulihkan visibilitas tombol skill + ikon
	if draft_child_start >= 0:
		var children := ui_layer.get_children()
		for i in range(children.size() - 1, draft_child_start - 1, -1):
			children[i].queue_free()
		draft_child_start = -1
	draft_open = false


func _build_draft_overlay() -> void:
	_close_draft_overlay()
	sprite_layer.visible = false
	fx_layer.visible = false
	draft_open = true
	for key in skill_buttons.keys():
		var sbtn2: Button = skill_buttons[key]
		sbtn2.visible = false
		if skill_labels.has(key):
			(skill_labels[key] as Label).visible = false
		for meta_key in ["icon_node", "glow_node"]:
			if sbtn2.has_meta(meta_key) and sbtn2.get_meta(meta_key) != null:
				(sbtn2.get_meta(meta_key) as Control).visible = false
	draft_child_start = ui_layer.get_child_count()
	var offer := _ensure_pending_draft()
	var dim := ColorRect.new()
	_place(dim, Rect2(0, 0, W, H))
	dim.color = Color(0.05, 0.04, 0.09, 0.82)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_layer.add_child(dim)
	var pending := int(data.get("pending_levelups", 0))
	var title := "NAIK LEVEL! Lv.%d — Pilih 1 skill" % level()
	if pending > 1:
		title += "  (sisa %d)" % pending
	# panel latar judul: HUD di belakang overlay tidak menembus judul
	# (QC v0.7 siklus 1: "Lv.1" dan "0/80" terbaca menimpa judul)
	panel_wood(Rect2(16, 56, 688, 116), 20)
	var tl := label(title, Vector2(36, 64), Vector2(648, 52), 36, C_CREAM)
	tl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	tl.add_theme_constant_override("shadow_offset_x", 2)
	tl.add_theme_constant_override("shadow_offset_y", 2)
	label("Ketuk kartu, lalu Ambil Skill. Dua kartu lain kembali ke pool.",
		Vector2(36, 120), Vector2(648, 36), 21, Color(1, 1, 1, 0.85))
	for i in 3:
		var id := str(offer[i])
		var info := GameData.node_info(id)
		var branch := str(info.get("branch", ""))
		var rect := Rect2(16 + i * 236, 188, 216, 628)
		var selected := draft_selected == id
		var outer := C_GOLD if selected else _branch_color(branch)
		# sorot terpilih tegas (QC v0.7 siklus 1: hanya border samar):
		# glow emas + kartu membesar 8/12px + border emas tebal +
		# badge "✓ TERPILIH" menumpang tepi atas kartu
		var btn_rect := rect.grow_individual(8, 12, 8, 4) if selected else rect
		if selected:
			panel(btn_rect.grow(10), Color(1.0, 0.80, 0.30, 0.45), 28)
		var card_btn := button("", btn_rect, func() -> void:
			if draft_lock_timer <= 0.0:
				draft_selected = id
				_build_draft_overlay(), outer, 20, false, false)
		card_btn.disabled = draft_lock_timer > 0.0
		if selected:
			for state in ["normal", "hover", "pressed", "disabled"]:
				var sbx := card_btn.get_theme_stylebox(state) as StyleBoxFlat
				if sbx:
					sbx.border_color = Color(1.0, 0.85, 0.35)
					sbx.set_border_width_all(6)
		var card_tex: String = {"licin": "draft_card_ungu",
			"tangguh": "draft_card_amber",
			"kabur": "draft_card_teal"}.get(branch, "draft_card_frame")
		if textures_v8.has(card_tex):
			var cf := NinePatchRect.new()
			cf.texture = textures_v8[card_tex]
			cf.patch_margin_left = 56
			cf.patch_margin_right = 56
			cf.patch_margin_top = 64
			cf.patch_margin_bottom = 64
			_place(cf, rect)
			cf.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui_layer.add_child(cf)
		# kertas di ATAS frame: ornamen tepi tetap terlihat, teks aman
		panel(Rect2(rect.position + Vector2(20, 30),
			rect.size - Vector2(40, 60)), C_PAPER, 12)
		var x := rect.position.x
		var y := rect.position.y
		medallion("eligible", Vector2(x + 108, y + 58), 72.0)
		if not _node_icon(id, Vector2(x + 108, y + 58), 58.0):
			var dicon := label(str(info.get("icon", "★")),
				Vector2(x + 68, y + 30), Vector2(80, 56), 36, Color.WHITE)
			dicon.add_theme_color_override("font_shadow_color",
				Color(0, 0, 0, 0.65))
			dicon.add_theme_constant_override("shadow_offset_x", 1)
			dicon.add_theme_constant_override("shadow_offset_y", 2)
		label(str(info.get("label", id)), Vector2(x + 26, y + 92),
			Vector2(164, 56), 23, C_INK)
		var branch_label := "Kartu Pengisi" if branch == "" \
			else str(GameData.BRANCHES[branch]["label"])
		label(branch_label, Vector2(x + 26, y + 148), Vector2(164, 28), 18,
			_branch_color(branch).darkened(0.15))
		label(str(info.get("type", "")).to_upper(), Vector2(x + 26, y + 176),
			Vector2(164, 26), 15, Color(0.4, 0.36, 0.32))
		# desc: kotak 164x258 fs16 menampung desc terpanjang semua
		# kartu (Lempar Pengalih 253px) tanpa potong — diaudit smoke
		var desc_l := label(str(info.get("desc", "")), Vector2(x + 26, y + 204),
			Vector2(164, 258), 16, C_INK, HORIZONTAL_ALIGNMENT_CENTER,
			VERTICAL_ALIGNMENT_TOP)
		desc_l.clip_text = false
		var foot := ""
		if GameData.is_filler(id):
			foot = "Pengisi: tidak membuka node"
		else:
			var prereqs: Array = info.get("prereq", [])
			if prereqs.is_empty():
				# satu baris tetap, tidak wrap "Lv. min\n1" (QC v0.9)
				foot = "Akar • Lv. min %d" % int(info["level"])
			else:
				var names: Array = []
				for pre in prereqs:
					names.append(str(GameData.SKILL_TREE[pre]["label"]) + " ✓")
				foot = "Butuh: " + ", ".join(names)
			var unlocks := _node_unlocks(id)
			if not unlocks.is_empty():
				var shown: Array = unlocks.slice(0, 2)
				foot += "\nMembuka: " + ", ".join(shown)
				if unlocks.size() > 2:
					foot += " +%d" % (unlocks.size() - 2)
		var foot_l := label(foot, Vector2(x + 26, y + 468), Vector2(164, 112), 15,
			Color(0.35, 0.3, 0.26), HORIZONTAL_ALIGNMENT_CENTER,
			VERTICAL_ALIGNMENT_TOP)
		foot_l.clip_text = false
		if selected:
			panel(Rect2(x + 44, y - 22, 128, 42), Color(1.0, 0.82, 0.32), 21)
			label("✓ TERPILIH", Vector2(x + 52, y - 20), Vector2(112, 38), 20,
				C_INK)
	if draft_return == "game":
		# strip info cabang mengisi ruang kosong bawah draft (QC v0.9)
		panel(Rect2(36, 932, 648, 76), C_PAPER, 18)
		label("Kabur Cepat  •  Licin / Mengelak  •  Porter Tangguh",
			Vector2(56, 940), Vector2(608, 30), 21, C_TEAL_D)
		label("Node permanen, tanpa respec — pilih untuk gaya kaburmu.",
			Vector2(56, 972), Vector2(608, 26), 17, C_BROWN)
	var take := button("Ambil Skill", Rect2(180, 836, 360, 84),
		func() -> void: pick_draft(draft_selected), C_GREEN, 34,
		draft_selected == "" or draft_lock_timer > 0.0)
	take.disabled = draft_selected == "" or draft_lock_timer > 0.0
	if draft_return != "game":
		button("Nanti", Rect2(260, 936, 200, 64), func() -> void:
			_close_draft_overlay()
			if draft_return == "result":
				_show_result(last_result_success, last_result_reason,
					last_result_stars, last_result_reward, last_result_xp,
					last_result_level_before, level(), last_result_next)
			elif draft_return == "map":
				show_map()
			else:
				show_menu(), Color(0.35, 0.33, 0.32), 28)
	# Panel bawah: Heri idle canon + tips memilih (draft tidak lagi
	# separuh layar kosong hitam — QC siklus 1)
	panel_parchment(Rect2(36, 1024, 648, 216))
	panel(Rect2(92, 1058, 536, 148), C_PAPER, 12)
	if textures_canon.has("heri_idle_isekai_0"):
		var dheri := TextureRect.new()
		dheri.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dheri.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		dheri.custom_minimum_size = Vector2.ZERO
		dheri.texture = textures_canon["heri_idle_isekai_0"]
		_place(dheri, Rect2(104, 1046, 150, 172))
		dheri.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(dheri)
	label("Heri: \"Pilih yang bikin paket selamat, bukan cuma yang kelihatan keren.\"",
		Vector2(262, 1070), Vector2(352, 84), 20, C_INK,
		HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	label("Kabur Cepat • Licin • Porter Tangguh",
		Vector2(262, 1162), Vector2(352, 30), 16, C_BROWN,
		HORIZONTAL_ALIGNMENT_LEFT)
	queue_redraw()


func pick_draft(id: String) -> void:
	if id == "" or not draft_open:
		return
	var offer: Array = data.get("pending_draft", [])
	if not offer.has(id):
		return
	_close_draft_overlay()
	data["pending_draft"] = []
	data["draft_count"] = int(data.get("draft_count", 0)) + 1
	data["pending_levelups"] = maxi(int(data.get("pending_levelups", 0)) - 1, 0)
	last_picked_node = id
	if GameData.is_filler(id):
		var fc: Dictionary = data.get("filler_counts", {}) \
			if data.get("filler_counts", {}) is Dictionary else {}
		fc[id] = int(fc.get(id, 0)) + 1
		data["filler_counts"] = fc
		if id == "filler_koin":
			data["coins"] = int(data.get("coins", 0)) + 60
		elif id == "filler_pulih":
			if draft_return == "game":
				condition = minf(condition + 20.0, 100.0)
			else:
				data["coins"] = int(data.get("coins", 0)) + 40
		elif id == "filler_stamina" and draft_return == "game":
			stamina = minf(stamina + 5.0, max_stamina())
	else:
		var owned := nodes_owned().duplicate()
		if not owned.has(id):
			owned.append(id)
		data["nodes_owned"] = owned
	save_game()
	play_sound("upgrade")
	if draft_return == "game":
		# Node yang sudah dipilih tetap dimiliki walau quit sesudah ini.
		xp_commit_floor = int(data.get("xp", 0))
		_update_hud()
		if int(data.get("pending_levelups", 0)) > 0:
			show_draft("game")
			return
		# hitung mundur lanjut 0,5 dtk agar tidak dihukum keluar menu
		resume_timer = 0.5
		resume_label = label("Siap…", Vector2(210, 520), Vector2(300, 80),
			54, C_CREAM)
		resume_label.add_theme_color_override("font_shadow_color",
			Color(0, 0, 0, 0.8))
		resume_label.add_theme_constant_override("shadow_offset_x", 3)
		resume_label.add_theme_constant_override("shadow_offset_y", 3)
		if engine_player.stream_paused:
			engine_player.stream_paused = false
		return
	if int(data.get("pending_levelups", 0)) > 0:
		show_draft(draft_return)
		return
	if draft_return == "result":
		_show_result(last_result_success, last_result_reason,
			last_result_stars, last_result_reward, last_result_xp,
			last_result_level_before, level(), last_result_next)
	elif draft_return == "map":
		show_map()
	else:
		show_menu()


func show_skill_tree(from: String) -> void:
	tree_return = from
	screen = "tree"
	clear_screen()
	queue_redraw()
	var title := label("SKILL TREE", Vector2(36, 26), Vector2(460, 56), 40,
		C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	label("Lv.%d • %d/15 node • pilih 1 dari 3 tiap naik level" \
		% [level(), nodes_owned().size()],
		Vector2(36, 82), Vector2(640, 34), 21, Color(1, 1, 1, 0.9),
		HORIZONTAL_ALIGNMENT_LEFT)
	button("← Kembali", Rect2(516, 22, 180, 64), func() -> void:
		if tree_return == "map":
			show_map()
		else:
			show_menu(), C_RED, 26)
	var owned := nodes_owned()
	var eligible := GameData.eligible_nodes(owned, level())
	var branch_ids := ["kabur", "licin", "tangguh"]
	var branch_nodes := {
		"kabur": ["dash_porter", "langkah_seribu", "teleportasi",
			"portal_hemat", "jejak_portal"],
		"licin": ["insting_kurir", "badan_licin", "refleks_nyaris",
			"bayangan_paket", "tak_terpegang"],
		"tangguh": ["perisai_paket", "tas_tahan_banting", "lempar_pengalih",
			"bahu_baja", "perisai_berlapis"],
	}
	if tree_selected == "" or not GameData.SKILL_TREE.has(tree_selected):
		tree_selected = "dash_porter"
	for bi in 3:
		var branch: String = branch_ids[bi]
		var x := 16.0 + bi * 236.0
		ribbon(Rect2(x, 118, 216, 46), branch,
			str(GameData.BRANCHES[branch]["label"]))
		# jalur akar bercahaya di belakang medallion kolom ini
		var root_line := Panel.new()
		_place(root_line, Rect2(x + 104, 184, 8, 756))
		var rlsb := StyleBoxFlat.new()
		rlsb.bg_color = Color(1.0, 0.82, 0.38, 0.35)
		rlsb.set_corner_radius_all(4)
		root_line.add_theme_stylebox_override("panel", rlsb)
		root_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(root_line)
		var y := 188.0
		for id in branch_nodes[branch]:
			var info: Dictionary = GameData.SKILL_TREE[id]
			var status := ""
			var st := "locked"
			var bg := Color(0.17, 0.14, 0.21, 0.96)
			var status_col := Color(0.75, 0.72, 0.68)
			if owned.has(id):
				status = "✓ DIMILIKI"
				st = "owned"
				bg = Color(0.06, 0.27, 0.28, 0.97)
				status_col = Color(0.55, 0.95, 0.88)
			elif eligible.has(id):
				status = "TERBUKA — bisa di-draft"
				st = "eligible"
				bg = Color(0.30, 0.19, 0.07, 0.97)
				status_col = Color(1.0, 0.85, 0.45)
			elif level() < int(info["level"]):
				status = "Terkunci • Lv. min %d" % int(info["level"])
			else:
				var missing: Array = []
				for pre in info["prereq"]:
					if not owned.has(pre):
						missing.append(str(GameData.SKILL_TREE[pre]["label"]))
				status = "Butuh: " + ", ".join(missing)
			var nid: String = id
			# plain + corak sangat tipis: fleur tekstur btn_primary
			# mencoret judul 15 node (QC v0.9 s1); ornamen digeser ke
			# gem emas di tepi kiri/kanan kartu
			var node_btn := button("", Rect2(x, y + 34, 216, 112),
				func() -> void:
					tree_selected = nid
					show_skill_tree(tree_return), bg, 18, false, false, true)
			_corak_overlay(Rect2(x, y + 34, 216, 112), bg, node_btn, 0.55)
			for gem_x in [x + 3.0, x + 201.0]:
				var gem := Panel.new()
				_place(gem, Rect2(gem_x, y + 84, 12, 12))
				gem.pivot_offset = Vector2(6, 6)
				gem.rotation = PI / 4.0
				var gsb2 := StyleBoxFlat.new()
				gsb2.bg_color = Color(0.92, 0.72, 0.34)
				gsb2.border_color = Color(0.45, 0.30, 0.10)
				gsb2.set_border_width_all(2)
				gsb2.set_corner_radius_all(2)
				gem.add_theme_stylebox_override("panel", gsb2)
				gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ui_layer.add_child(gem)
			if tree_selected == id:
				for state in ["normal", "hover", "pressed", "disabled"]:
					var nsb := node_btn.get_theme_stylebox(state) \
						as StyleBoxFlat
					if nsb:
						nsb.border_color = Color(1.0, 0.88, 0.40)
						nsb.set_border_width_all(5)
			# medallion lingkaran ikon detail di atas plaque
			medallion(st, Vector2(x + 108, y + 28), 78.0)
			if not _node_icon(id, Vector2(x + 108, y + 28), 62.0):
				var icon_l := label(str(info["icon"]),
					Vector2(x + 68, y - 2), Vector2(80, 60), 38, Color.WHITE)
				icon_l.add_theme_color_override("font_shadow_color",
					Color(0, 0, 0, 0.65))
				icon_l.add_theme_constant_override("shadow_offset_x", 1)
				icon_l.add_theme_constant_override("shadow_offset_y", 2)
			label(str(info["label"]), Vector2(x + 12, y + 62),
				Vector2(192, 28), 19,
				Color(1, 0.95, 0.85) if st != "locked" \
				else Color(0.85, 0.83, 0.80))
			label(status, Vector2(x + 12, y + 90), Vector2(192, 22), 14,
				status_col)
			# short dipendekkan di game_data (maks 30 char) agar muat
			# plaque fs12 tanpa ellipsis (QC siklus 1: ellipsis massal)
			# short berakhir y+134, border bawah kartu y+146: pad 12px
			var short_l := label(str(info["short"]),
				Vector2(x + 12, y + 114), Vector2(192, 20), 12,
				Color(0.92, 0.90, 0.86, 0.92))
			short_l.autowrap_mode = TextServer.AUTOWRAP_OFF
			short_l.clip_text = false
			y += 152.0
	# panel detail node terpilih
	var sel: Dictionary = GameData.SKILL_TREE[tree_selected]
	panel_parchment(Rect2(16, 956, 688, 196))
	panel(Rect2(64, 982, 592, 140), C_PAPER, 10)
	label("%s%s — %s • %s • Lv. min %d" % [
		"" if textures_v8.has("icon_node_" + tree_selected)
		else str(sel["icon"]) + " ", sel["label"],
		GameData.BRANCHES[sel["branch"]]["label"],
		str(sel["type"]).to_upper(), int(sel["level"])],
		Vector2(88, 990), Vector2(544, 28), 20, C_RED_D,
		HORIZONTAL_ALIGNMENT_LEFT)
	var sel_desc := label(str(sel["desc"]), Vector2(88, 1020), Vector2(544, 62), 15, C_INK,
		HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	sel_desc.clip_text = false
	var foot := ""
	var prereqs2: Array = sel["prereq"]
	if prereqs2.is_empty():
		foot = "Akar cabang."
	else:
		var names2: Array = []
		for pre in prereqs2:
			names2.append(str(GameData.SKILL_TREE[pre]["label"]) \
				+ (" ✓" if owned.has(pre) else ""))
		foot = "Butuh: " + ", ".join(names2) + "."
	var unlocks2 := _node_unlocks(tree_selected)
	if not unlocks2.is_empty():
		foot += "  Membuka: " + ", ".join(unlocks2) + "."
	label(foot, Vector2(88, 1088), Vector2(544, 24), 15,
		Color(0.35, 0.3, 0.26), HORIZONTAL_ALIGNMENT_LEFT)
	pill_label("Ketuk node untuk detail • permanen, tanpa respec",
		Rect2(84, 1168, 552, 46), 19)


# --------------------------------------------------------------------- story

const STORY := {
	"shot": [
		"Order terakhir sore itu selesai. Heri berhenti di tepi gang, menutup aplikasi, dan bersiap pulang. Merpati berjejer di kabel, kota berjalan seperti biasa.",
		"Titik merah kecil muncul di paketnya... naik ke punggungnya, bergetar, menyapu tak menentu, lalu berhenti di jidatnya.\n\nHeri menyipit. Silau apa ini?",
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
		"Portal terakhir terbuka di atas Raja Iblis. Sebuah gunung jatuh menindihnya — istana bergetar, lalu sunyi.",
		"Party hero dan pasukan kerajaan yang Heri antar lewat portal menahan pasukan iblis. Upeti desa-desa dikembalikan.",
		"Dari kurir motor di gang sempit, tertembak di sore yang biasa saja, bangun sebagai porter Lv.0...\n\n...sampai mengantar satu gunung ke Raja Iblis.",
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
		# skala diturunkan (0,92->0,74) + posisi diturunkan agar kaki
		# menapak jalan desa (y~667) dengan bayangan kontak terbaca,
		# tidak melayang raksasa vs rumah (QC siklus 1)
		idle_rigs.append(make_rig("heri_porter", Vector2(150, 540), 0.92, true))
		# corak damask ungu dinaikkan (QC s1: panel STATUS terlalu faint)
		panel(Rect2(232, 300, 436, 330), Color(0.17, 0.10, 0.30, 0.95),
			24, 2.0)
		label("STATUS", Vector2(264, 320), Vector2(372, 48), 34,
			Color(1.0, 0.85, 0.45))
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
			bird.texture = textures_v5.get("pigeon_fly", textures["pigeon_fly"])
			bird.position = Vector2(bx, 300.0 - float(i % 3) * 46.0)
			var bird_bs := 108.0 / float(bird.texture.get_height()) \
				if textures_v5.has("pigeon_fly") else 0.98
			bird.scale = Vector2.ONE * bird_bs
			bird.flip_h = bx > 360.0
			fx_layer.add_child(bird)
			bird_nodes.append({"node": bird, "x0": bx,
				"y0": bird.position.y, "dir": -1.0 if bx < 360.0 else 1.0,
				"spd": 90.0 + float(i) * 22.0, "bs": bird_bs})
	elif story_id == "shot" and story_step == 4:
		fade_rect = ColorRect.new()
		fade_rect.position = Vector2.ZERO
		fade_rect.size = Vector2(W, H)
		fade_rect.color = Color(1, 0.98, 0.92, 0.0)
		fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(fade_rect)
	elif story_id == "ending":
		idle_rigs.append(make_rig("heri_porter", Vector2(250, 430), 0.98, true))
		# gunung mini prosedural (pengganti sprite paket segel lama)
		var mini_mtn := Polygon2D.new()
		mini_mtn.polygon = PackedVector2Array([
			Vector2(-150, 90), Vector2(-70, -40), Vector2(-10, -130),
			Vector2(45, -60), Vector2(95, -20), Vector2(150, 90)])
		mini_mtn.color = Color(0.36, 0.34, 0.42)
		mini_mtn.position = Vector2(480, 520)
		sprite_layer.add_child(mini_mtn)
		var mini_snow := Polygon2D.new()
		mini_snow.polygon = PackedVector2Array([
			Vector2(-34, -92), Vector2(-10, -130), Vector2(20, -84),
			Vector2(2, -70), Vector2(-16, -88)])
		mini_snow.color = Color(0.96, 0.97, 1.0)
		mini_snow.position = Vector2(480, 520)
		sprite_layer.add_child(mini_snow)
	elif story_id == "isekai":
		idle_rigs.append(make_rig("heri_porter", Vector2(360, 438), 1.0, true))
	else:
		# shot langkah 0-1: Heri berhenti, merpati di kabel
		idle_rigs.append(make_rig("heri_motor", Vector2(360, 468), 1.08))
		for px in [110.0, 185.0, 545.0, 620.0]:
			var pg_scale := 86.0 / float(textures_v5["pigeon"].get_height()) \
				if textures_v5.has("pigeon") else 0.78
			var pg := sprite("pigeon", Vector2(px, 192.0), pg_scale)
			pg.flip_h = px < 360.0
		if story_id == "shot" and story_step == 1:
			laser_node = Sprite2D.new()
			laser_node.texture = textures["laser_dot"]
			laser_node.position = Vector2(293, 477)
			laser_node.scale = Vector2.ONE * 0.8
			fx_layer.add_child(laser_node)
	# panel teks mengikuti panjang isi (QC siklus 1: panel birds/
	# transition besar dengan ruang kosong di bawah teks): estimasi
	# baris konservatif ~33 karakter/baris fs28 lebar 544, panel
	# berlabuh di y1078, label inset 36 horiz / 28 vert.
	var story_text := str(pages[story_step])
	var est_lines := 0
	for seg in story_text.split("\n"):
		est_lines += maxi(1, int(ceil(float(seg.length()) / 33.0)))
	var panel_h := clampf(float(est_lines) * 40.0 + 62.0, 164.0, 292.0)
	var panel_y := 1078.0 - panel_h
	panel(Rect2(52, panel_y, 616, panel_h), Color(0.08, 0.07, 0.1, 0.9))
	label(story_text, Vector2(88, panel_y + 28), Vector2(544, panel_h - 56),
		28, C_CREAM)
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
		# Sprite motor canon tampak samping menghadap kanan (terukur:
		# kanvas 469x560, rig (360,468) skala tampil 0,432): box paket
		# ~(293,477), ransel ~(341,446), JIDAT profil di depan garis
		# rambut ~(402,398). Titik akhir berhenti tepat di jidat itu
		# (QC siklus 1: titik lama (372,302) jauh di atas kepala),
		# dengan getar kecil tersisa (misteri salah sasaran).
		var ly := lerpf(477.0, 446.0, rise * 2.0) if rise < 0.5 else \
			lerpf(446.0, 398.0, rise * 2.0 - 1.0)
		var lx := lerpf(293.0, 341.0, rise * 2.0) if rise < 0.5 else \
			lerpf(341.0, 402.0, rise * 2.0 - 1.0)
		laser_node.position = Vector2(lx + jitter_x, ly + jitter_y)
		laser_node.scale = Vector2.ONE * (0.52 + 0.08 * sin(t * 31.0))
	elif story_step == 3:
		for b in bird_nodes:
			var n := b["node"] as Sprite2D
			n.position.x = float(b["x0"]) + float(b["dir"]) * float(b["spd"]) * story_timer
			n.position.y = float(b["y0"]) - 150.0 * story_timer \
				+ sin(story_timer * 9.0 + float(b["x0"])) * 9.0
			n.rotation = float(b["dir"]) * -0.18
			var flap := 1.0 + sin(story_timer * 18.0 + float(b["x0"])) * 0.12
			n.scale = Vector2(float(b.get("bs", 0.98)),
				float(b.get("bs", 0.98)) * flap)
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
		# Transisi: reset ke Lv.0 secara eksplisit (tanpa node/skill).
		data["xp"] = 0
		data["nodes_owned"] = []
		data["pending_draft"] = []
		data["pending_levelups"] = 0
		data["draft_count"] = 0
		data["draft_miss"] = {}
		data["filler_counts"] = {"filler_stamina": 0}
		data["stage_dodge_exp"] = {}
		data["skill_taught"] = {}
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
				use_move_skill()
			KEY_S, KEY_DOWN:
				use_shield()
			KEY_E:
				use_decoy()
			KEY_ESCAPE, KEY_P:
				if paused:
					resume_game()
				else:
					show_pause()


# ---------------------------------------------------------------------- draw

# ------------------------------------------------- background/prop v6
# Semua gambar latar digambar di _draw() (di belakang sprite_layer).
# Bila aset v6 hilang, fungsi mengembalikan false dan jalur prosedural
# v0.5 dipakai apa adanya.

func _v6tex(tex_name: String) -> Texture2D:
	return textures_v6.get(tex_name, null)


func _draw_v6(tex_name: String, rect: Rect2, modulate: Color = Color.WHITE,
		flip_h: bool = false) -> bool:
	var tex := _v6tex(tex_name)
	if tex == null:
		return false
	if flip_h:
		draw_set_transform(Vector2(rect.end.x, rect.position.y), 0.0,
			Vector2(-1, 1))
		draw_texture_rect(tex, Rect2(Vector2.ZERO, rect.size), false, modulate)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect(tex, rect, false, modulate)
	return true


func _draw_v6_tile(tex_name: String, scroll_px: float,
		modulate: Color = Color.WHITE) -> bool:
	# Tile jalan 720x600 seamless vertikal (termasuk strip sisi + marka).
	if _v6tex(tex_name) == null:
		return false
	var off := fmod(scroll_px, 600.0)
	if off < 0.0:
		off += 600.0
	var y := -600.0 + off
	while y < H:
		_draw_v6(tex_name, Rect2(0, y, W, 600), modulate)
		y += 600.0
	return true


func _draw_v6_tile_area(tex_name: String, area: Rect2, tile_px: float,
		modulate: Color) -> bool:
	if _v6tex(tex_name) == null:
		return false
	var y := area.position.y
	while y < area.end.y:
		var x := area.position.x
		while x < area.end.x:
			_draw_v6(tex_name, Rect2(x, y, tile_px, tile_px), modulate)
			x += tile_px
		y += tile_px
	return true


func _gradient_band(y0: float, y1: float, alpha0: float, alpha1: float) -> void:
	for i in 48:
		var t := float(i) / 48.0
		draw_rect(Rect2(0, lerpf(y0, y1, t), W, (y1 - y0) / 48.0),
			Color(0.10, 0.08, 0.14, lerpf(alpha0, alpha1, t)))


func _v8tex(tex_name: String) -> Texture2D:
	return textures_v8.get(tex_name, null)


func _draw_v8(tex_name: String, rect: Rect2,
		modulate: Color = Color.WHITE) -> bool:
	var tex := _v8tex(tex_name)
	if tex == null:
		return false
	draw_texture_rect(tex, rect, false, modulate)
	return true


func _draw_v8_tile(tex_name: String, scroll_px: float, y0: float,
		modulate: Color = Color.WHITE) -> bool:
	# Tile 720x600 seamless vertikal mulai y0 (di bawah far layer).
	if _v8tex(tex_name) == null:
		return false
	var off := fmod(scroll_px, 600.0)
	if off < 0.0:
		off += 600.0
	var y := y0 - 600.0 + off
	while y < H:
		if y + 600.0 > y0:
			# klip tile parsial di horizon agar tidak menembus far layer
			var top := maxf(y, y0)
			draw_texture_rect_region(_v8tex(tex_name),
				Rect2(0, top, W, y + 600.0 - top),
				Rect2(0, top - y, W, y + 600.0 - top), modulate)
		y += 600.0
	return true


func _draw_god_rays(color: Color = Color(1.0, 0.82, 0.45)) -> void:
	# Sinar matahari miring ringan dari kiri atas (3 poligon alpha
	# rendah, tanpa shader: aman HP bawah).
	for spec in [[-80.0, 150.0, 0.10], [60.0, 90.0, 0.07],
			[210.0, 60.0, 0.05]]:
		var x0: float = spec[0]
		var wdt: float = spec[1]
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0, 0), Vector2(x0 + wdt, 0),
			Vector2(x0 + wdt + 330.0, H), Vector2(x0 + 330.0, H)]),
			Color(color, float(spec[2])))


func _draw_particles(world: String) -> void:
	# Kunang-kunang (isekai) / daun-daun emas (real) / bara (boss):
	# 24 titik deterministik melayang, jumlah terbatas, mati ikut mute.
	if not particles_on:
		return
	var col := Color(1.0, 0.85, 0.40) if world != "boss" \
		else Color(1.0, 0.55, 0.25)
	for i in 24:
		var seed := float(i * 37 + 11)
		var speed := 14.0 + _hash01(i * 7) * 22.0
		var x := fmod(_hash01(i * 13) * W + time_alive * speed * 0.6
			+ sin(time_alive * 0.9 + seed) * 18.0, W)
		var y := fmod(_hash01(i * 29) * H - time_alive * speed, H)
		if y < 0.0:
			y += H
		var tw := 0.45 + 0.55 * absf(sin(time_alive * 1.7 + seed))
		draw_circle(Vector2(x, y), 5.5, Color(col, 0.13 * tw))
		draw_circle(Vector2(x, y), 2.2, Color(col, 0.75 * tw))


func _draw_vignette() -> void:
	# Vignette + tint golden hour sangat ringan di tepi layar.
	draw_rect(Rect2(0, 0, W, 70), Color(0.25, 0.12, 0.05, 0.16))
	draw_rect(Rect2(0, H - 90, W, 90), Color(0.10, 0.06, 0.10, 0.22))
	draw_rect(Rect2(0, 0, 36, H), Color(0.08, 0.05, 0.08, 0.16))
	draw_rect(Rect2(W - 36, 0, 36, H), Color(0.08, 0.05, 0.08, 0.16))


func _draw_menu_bg(modulate: Color = Color.WHITE) -> bool:
	if _draw_v8("menu_bg", Rect2(0, 0, W, H), modulate):
		return true
	return _draw_v6("menu_bg", Rect2(0, 0, W, H), modulate)


func _draw_map_bg() -> bool:
	if _v8tex("isekai_far") != null:
		# Peta premium: kota tujuan berkabut di atas, rumput emas bawah.
		_draw_v8("isekai_far", Rect2(0, 0, W, 430), Color(0.92, 0.92, 0.95))
		if _v8tex("isekai_grass_tile") != null:
			var gy := 400.0
			while gy < H:
				var gx := 0.0
				while gx < W:
					_draw_v8("isekai_grass_tile", Rect2(gx, gy, 256, 256),
						Color(0.88, 0.92, 0.82))
					gx += 256.0
				gy += 256.0
		_gradient_band(360.0, 520.0, 0.0, 0.28)
		_gradient_band(1020.0, H, 0.0, 0.30)
		_draw_god_rays()
		return true
	if _v6tex("isekai_far") == null or _v6tex("isekai_grass_tile") == null:
		return false
	# Peta diterangkan setara layar lain (QC siklus 1: rumput nyaris
	# hitam + siluet kastil di bawah level menu/isekai). Langit cerah,
	# isekai_far tanpa penggelapan, rumput terang bertekstur, overlay
	# gelap hampir dihilangkan; label diberi pill alas di show_map().
	for i in 24:
		var t := float(i) / 24.0
		draw_rect(Rect2(0, t * 450, W, 20),
			Color(0.36, 0.62, 0.92).lerp(Color(0.74, 0.92, 0.98), t))
	# matahari ber-glow + awan lembut (jauh dari judul agar tidak
	# menabrak teks putih)
	draw_circle(Vector2(648, 76), 44, Color(1, 0.90, 0.62, 0.32))
	draw_circle(Vector2(648, 76), 30, Color(1, 0.94, 0.72, 0.92))
	_cloud(Vector2(64, 238), 0.50, Color(1, 1, 1, 0.50))
	_cloud(Vector2(656, 330), 0.42, Color(1, 1, 1, 0.45))
	# Gunung+kastil jauh terang di belakang daftar stage (bukan gameplay).
	_draw_v6("isekai_far", Rect2(0, 108, W, 377), Color(1.02, 1.02, 1.04, 0.98))
	_draw_v6_tile_area("isekai_grass_tile", Rect2(0, 452, W, H - 452), 256.0,
		Color(0.96, 1.04, 0.90))
	# bayangan horizon lembut di sambungan gunung->rumput
	for i in 16:
		var t2 := float(i) / 16.0
		draw_rect(Rect2(0, 452 + t2 * 64, W, 5),
			Color(0.16, 0.30, 0.16, 0.22 * (1.0 - t2)))
	# vignette bawah sangat ringan agar panel Berikutnya tetap menonjol
	_gradient_band(1020.0, H, 0.0, 0.16)
	return true


func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := float(i) / 24.0 * TAU
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, color)


func _draw_prop(tex_name: String, center_x: float, base_y: float,
		disp_w: float, flip_h: bool = false,
		modulate: Color = Color(0.97, 0.97, 0.97)) -> bool:
	var tex := _v6tex(tex_name)
	if tex == null:
		return false
	var disp_h := disp_w * float(tex.get_height()) / float(tex.get_width())
	_soft_shadow(Vector2(center_x, base_y - 4.0), disp_w * 0.40)
	return _draw_v6(tex_name,
		Rect2(center_x - disp_w / 2.0, base_y - disp_h, disp_w, disp_h),
		modulate, flip_h)


func _draw_prop_h(tex_name: String, center_x: float, base_y: float,
		disp_h: float, flip_h: bool = false) -> bool:
	var tex := _v6tex(tex_name)
	if tex == null:
		return false
	var disp_w := disp_h * float(tex.get_width()) / float(tex.get_height())
	return _draw_prop(tex_name, center_x, base_y, disp_w, flip_h)


func _draw_side_props(world: String, scroll_px: float) -> void:
	# Prop sisi deterministik per segmen 190px, kecepatan scroll jalan.
	# Strip sisi 84px: prop boleh overlap tepi jalan wajar (tepi dalam
	# maks ~x110/x610) tetapi tidak masuk lajur.
	var seg := 190.0
	var base := int(floor(scroll_px / seg))
	var frac := fmod(scroll_px, seg)
	if frac < 0.0:
		frac += seg
	for i in range(-1, 8):
		var idx := base + i
		var seg_top := float(i) * seg - frac
		var base_y := seg_top + seg
		for side in 2:
			var cx := 42.0 if side == 0 else 678.0
			var flip := side == 1
			var r := RandomNumberGenerator.new()
			r.seed = idx * 7919 + side * 104729 + (7 if world == "real" else 13)
			var roll := r.randf()
			if world == "real":
				if roll < 0.52:
					_draw_prop("real_building_%d" % r.randi_range(0, 3),
						cx, base_y, 92.0, flip)
				elif roll < 0.68:
					_draw_prop("real_tree_0", cx, base_y, 104.0, flip)
				elif roll < 0.84:
					_draw_prop_h("real_lamp", cx, base_y, 215.0, flip)
				elif roll < 0.93:
					_draw_prop("real_planter", cx, base_y, 88.0, flip)
				else:
					_draw_prop("real_building_%d" % r.randi_range(0, 3),
						cx, base_y, 92.0, flip)
				# Manhole dekorasi di tepi jalan, TIDAK di tengah lajur.
				if r.randf() < 0.30:
					var mx := 122.0 if side == 0 else 598.0
					var my := seg_top + seg * r.randf_range(0.25, 0.75)
					_draw_v6("real_manhole", Rect2(mx - 34, my - 34, 68, 68),
						Color(1, 1, 1, 0.75))
			else:
				if roll < 0.30:
					if r.randf() < 0.55:
						_draw_prop("isekai_tree_0", cx, base_y, 122.0, flip)
					else:
						_draw_prop("isekai_tree_1", cx, base_y, 104.0, flip)
				elif roll < 0.42:
					_draw_prop("isekai_hut" if r.randf() < 0.5 else "isekai_house",
						cx, base_y, 136.0, flip)
				elif roll < 0.52:
					_draw_prop("isekai_rock" if r.randf() < 0.5 else "isekai_bush",
						cx, base_y, 92.0, flip)
				elif roll < 0.62:
					_draw_prop_h("isekai_lantern" if r.randf() < 0.5
						else "isekai_signpost", cx, base_y, 122.0, flip)
				elif roll < 0.72:
					# Pagar segmen horizontal diputar 90 derajat di strip.
					var fence := _v6tex("isekai_fence")
					if fence:
						var fscale := 150.0 / float(fence.get_width())
						draw_set_transform(Vector2(cx, seg_top + seg / 2.0),
							PI / 2.0, Vector2.ONE * fscale)
						draw_texture(fence, -Vector2(fence.get_size()) / 2.0,
							Color(0.97, 0.97, 0.97))
						draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					else:
						_draw_prop("isekai_bush", cx, base_y, 92.0, flip)
				elif roll < 0.82:
					_draw_prop("isekai_mushroom", cx, base_y, 86.0, flip)
				elif roll < 0.90:
					_draw_prop("isekai_well", cx, base_y, 110.0, flip)
				else:
					_draw_prop("isekai_bush", cx, base_y, 92.0, flip)


func _draw_isekai_lane_marks(scroll_px: float) -> void:
	# Pembatas lajur lembut (QC v0.9: garis penuh + cincin besar
	# terbaca seperti pagar): segmen putus-putus alpha rendah yang
	# bergeser mengikuti scroll + titik rune kecil tiap 240px.
	var pulse := 0.75 + 0.25 * sin(time_alive * 3.0)
	for lx in [270.0, 450.0]:
		var y := fmod(scroll_px, 150.0) - 150.0
		while y < H:
			draw_rect(Rect2(lx - 2.0, y, 4, 62),
				Color(1.0, 0.86, 0.46, 0.34 * pulse))
			y += 150.0
		var ry := fmod(scroll_px, 240.0) - 240.0
		while ry < H:
			_ellipse(Vector2(lx, ry + 105.0), Vector2(11, 6),
				Color(1.0, 0.84, 0.44, 0.30 * pulse))
			ry += 240.0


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
	if screen == "story" and story_id == "shot" and story_step in [0, 1, 3, 4]:
		# Heri berhenti: jalan statis (scroll tetap), bukan meluncur.
		_draw_road("real", 1140.0)
		if story_step != 4:
			# kabel listrik melintang dengan lengkung
			for wy in [196.0, 226.0]:
				var pts := PackedVector2Array()
				for i in 25:
					var x := float(i) / 24.0 * W
					pts.append(Vector2(x, wy + sin(float(i) / 24.0 * PI) * 16.0))
				draw_polyline(pts, Color(0.16, 0.15, 0.18, 0.85), 4.0)
		return
	if draft_open and _draw_menu_bg(Color(0.42, 0.42, 0.50)):
		draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.04, 0.09, 0.45))
		_draw_corak("tile_damask_ungu", 0.20)
		return
	if screen == "menu" and _draw_menu_bg():
		_draw_corak("tile_damask_teal", 0.13)
		_gradient_band(0.0, 270.0, 0.38, 0.0)
		_gradient_band(930.0, H, 0.0, 0.30)
		_draw_god_rays()
		_draw_particles("isekai")
		_soft_shadow(Vector2(360, 572), 80.0, 1.2)
		return
	if screen == "map" and _draw_map_bg():
		_draw_corak("tile_perkamen_watermark", 0.16)
		return
	if screen in ["how", "shop", "tree"] and _draw_menu_bg(Color(0.55, 0.55, 0.62)):
		draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.08, 0.12, 0.30))
		_draw_corak("tile_damask_teal", 0.22)
		return
	if screen == "result" and world != "boss" \
			and _draw_menu_bg(Color(0.62, 0.62, 0.68)):
		draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.08, 0.12, 0.25))
		_draw_corak("tile_tapestry_amber", 0.16)
		return
	if screen == "story" and story_id == "isekai" \
			and _draw_menu_bg(Color(0.92, 0.92, 0.95)):
		draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.08, 0.12, 0.10))
		# bayangan kontak Heri (panel status: kiri; langkah lain: tengah)
		if story_step == 1:
			_soft_shadow(Vector2(150, 652), 64.0, 2.1)
		else:
			_soft_shadow(Vector2(360, 604), 80.0, 1.5)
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
		_draw_particles(world)
		_draw_vignette()
		# bayangan kontak agar sprite menempel di tanah
		for o in obstacles:
			var on := o["node"] as Node2D
			if is_instance_valid(on):
				var feet_y := float(o["y"]) + float(o["half_h"]) + 14.0
				var pf2 := perspective_factor(float(o["y"]))
				_soft_shadow(Vector2(float(o.get("x", LANES[int(o["lane"])])),
					feet_y - 4.0),
					clampf(hitbox_half_w() * pf2, 34.0, 96.0), 1.15)
				# Elips penanda hitbox: lebar = hitbox lateral nyata,
				# bukan lebar sprite (golem raksasa tetap 1 lajur).
				# Golem arena menghadang penuh: tanpa penanda lajur.
				if str(o["kind"]) in SCALE_CHART \
						and not bool(o.get("static_arena", false)):
					_ellipse(Vector2(float(o.get("x", LANES[int(o["lane"])])),
						feet_y - 2.0),
						Vector2(hitbox_half_w() * pf2, 15.0 * pf2),
						Color(1.0, 0.62, 0.25, 0.16))
					draw_arc(Vector2(float(o.get("x", LANES[int(o["lane"])])),
						feet_y - 2.0), hitbox_half_w() * pf2, 0, PI, 24,
						Color(1.0, 0.72, 0.35, 0.35), 2.5)
				if str(o["kind"]) == "golem" and not bool(o["passed"]) \
						and not bool(o.get("static_arena", false)):
					# Penanda lajur bahaya golem (QC siklus 1): strip
					# merah di tanah selebar hitbox nyata (2x86px) dari
					# kaki golem ke arah Heri + chevron berdenyut.
					var gx := float(o.get("x", LANES[int(o["lane"])]))
					var hw := hitbox_half_w()
					var strip_top := feet_y - 10.0
					var strip_bot := minf(feet_y + 330.0, H - 8.0)
					var gpulse := 0.75 + 0.25 * sin(time_alive * 6.0)
					draw_rect(Rect2(gx - hw, strip_top, hw * 2.0,
						strip_bot - strip_top),
						Color(0.85, 0.16, 0.10, 0.20 * gpulse))
					draw_line(Vector2(gx - hw, strip_top),
						Vector2(gx - hw, strip_bot),
						Color(1.0, 0.30, 0.16, 0.85 * gpulse), 5.0)
					draw_line(Vector2(gx + hw, strip_top),
						Vector2(gx + hw, strip_bot),
						Color(1.0, 0.30, 0.16, 0.85 * gpulse), 5.0)
					var cy := strip_top + 46.0
					while cy < strip_bot - 24.0:
						draw_colored_polygon(PackedVector2Array([
							Vector2(gx - 34.0, cy), Vector2(gx + 34.0, cy),
							Vector2(gx, cy + 30.0)]),
							Color(1.0, 0.42, 0.18, 0.55 * gpulse))
						cy += 92.0
		# badge telegraph musuh (lingkaran merah gelap + tanda oranye)
		for o in obstacles:
			if (float(o.get("telegraph_timer", 0.0)) <= 0.0 \
					and float(o.get("cast_timer", 0.0)) <= 0.0) \
					or bool(o.get("hit", false)) or bool(o.get("passed", false)):
				continue
			var head_top := float(o["y"]) + float(o["half_h"]) + 14.0 \
				- display_h(str(o["kind"])) * perspective_factor(float(o["y"])) \
					* float(o.get("arena_scale", 1.0)) \
				if SCALE_CHART.has(str(o["kind"])) else \
				float(o["y"]) - float(o["half_h"])
			var bc := Vector2(float(o.get("x", LANES[int(o["lane"])])),
				head_top - 44.0)
			var pulse := 1.0 + 0.10 * sin(time_alive * 18.0)
			draw_circle(bc, 31.0 * pulse, Color(0.45, 0.05, 0.05, 0.82))
			draw_arc(bc, 31.0 * pulse, 0, TAU, 40, Color(1, 0.45, 0.15), 5.0)
			var glyph := "!"  # satu bahasa ikon telegraph semua lawan
			var gfs := 58
			var gpos := bc + Vector2(-40, 21)
			draw_string_outline(get_theme_default_font(), gpos, glyph,
				HORIZONTAL_ALIGNMENT_CENTER, 80, gfs, 10,
				Color(0.25, 0.05, 0.02))
			draw_string(get_theme_default_font(), gpos, glyph,
				HORIZONTAL_ALIGNMENT_CENTER, 80, gfs, Color(1, 0.72, 0.2))
			var dir_lane := int(o["lane"])
			if str(o["kind"]) == "wolf":
				dir_lane = int(o.get("target_lane", o["lane"]))
			elif str(o["kind"]) == "guard":
				dir_lane = int(o.get("sweep_lane", o["lane"]))
			elif str(o["kind"]) in ["bandit", "wizard"]:
				dir_lane = int(o.get("target_lane", lane))
			var dir_sign := signi(dir_lane - int(o["lane"]))
			if dir_sign != 0:
				var ax := bc.x + float(dir_sign) * 46.0
				draw_colored_polygon(PackedVector2Array([
					Vector2(ax + float(dir_sign) * 14.0, bc.y),
					Vector2(ax - float(dir_sign) * 8.0, bc.y - 13.0),
					Vector2(ax - float(dir_sign) * 8.0, bc.y + 13.0)]),
					Color(1, 0.55, 0.15))
		# charge glow penyihir + ring target proyektil (bahasa sama
		# dengan bayangan batu/meteor: lingkaran oranye membesar)
		for o in obstacles:
			if str(o["kind"]) == "wizard" and float(o.get("cast_timer", 0.0)) > 0.0:
				var gp := Vector2(float(o.get("x", LANES[int(o["lane"])])) - 34.0,
						float(o["y"]) - 26.0)
				var gr := 26.0 + 14.0 * sin(time_alive * 16.0)
				draw_circle(gp, gr, Color(0.62, 0.42, 1.0, 0.30))
				draw_circle(gp, gr * 0.55, Color(0.85, 0.72, 1.0, 0.55))
				draw_arc(gp, gr + 8.0, 0, TAU, 36, Color(1.0, 0.62, 0.20, 0.8), 4.0)
			if str(o["kind"]) == "bolt" and not bool(o.get("harmless", false)):
				var bt := clampf((float(o["y"]) - 300.0) / (PLAYER_Y - 300.0), 0.0, 1.0)
				var bc2 := Vector2(LANES[int(o["lane"])], PLAYER_Y + 26.0)
				_ellipse(bc2, Vector2(80, 29), Color(0.85, 0.20, 0.10, 0.18))
				_ellipse(bc2, Vector2(lerpf(14.0, 76.0, bt), lerpf(5.0, 27.0, bt)),
						Color(0.10, 0.06, 0.04, 0.25 + bt * 0.45))
				draw_set_transform(bc2, 0, Vector2(1, 0.36))
				draw_arc(Vector2.ZERO, 80.0, 0, TAU, 40,
						Color(1.0, 0.45, 0.15, 0.55 + bt * 0.4), 5.0)
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if player_node:
			_soft_shadow(player_node.position + Vector2(0, 84), 58.0, 1.2)
		if boss_node and boss_node.visible:
			_soft_shadow(boss_node.position + Vector2(0, 182), 132.0, 1.2)
		# telegraph batu golem v0.11: badge '!' di atas golem + arc
		# lintasan titik-titik dari tangan ke ring target + bayangan
		# lingkaran membesar; terbaca sebelum batu mendarat.
		for r in midboss_rocks:
			# arc menyambung dari posisi batu NYATA (charge/terbang)
			# ke ring target: garis tebal ber-outline + titik besar
			# (QC v0.11 s1: titik kecil terputus dari batu)
			var rock_node := r.get("node", null) as Node2D
			var arc_from: Vector2 = rock_node.position \
				if rock_node and is_instance_valid(rock_node) \
				else r["from"] + Vector2(0, -46)
			var arc_to := Vector2(LANES[int(r["lane"])], PLAYER_Y + 26.0)
			var flown := clampf(float(r["t"]) / float(r["dur"]), 0.0, 1.0)
			var arc_pts: Array = []
			for k in 17:
				var ft := float(k) / 16.0
				arc_pts.append(arc_from.lerp(arc_to, ft) \
					+ Vector2(0, -sin(ft * PI) * 92.0
						* (1.0 - flown * 0.55)))
			for k in 16:
				var seg_done := float(k) / 16.0 <= flown \
					and float(r["t"]) >= 0.0
				draw_line(arc_pts[k], arc_pts[k + 1],
					Color(0.30, 0.09, 0.02, 0.35 if seg_done else 0.92), 11.0)
				draw_line(arc_pts[k], arc_pts[k + 1],
					Color(1.0, 0.58, 0.16, 0.30 if seg_done else 0.95), 5.5)
			for k in 17:
				var ft2 := float(k) / 16.0
				var ap: Vector2 = arc_pts[k]
				var done_dot := ft2 <= flown and float(r["t"]) >= 0.0
				draw_circle(ap, 12.0 - ft2 * 3.0,
					Color(1.0, 0.55, 0.15, 0.28 if done_dot else 0.95))
				draw_circle(ap, 5.0, Color(1.0, 0.92, 0.70,
					0.35 if done_dot else 1.0))
				draw_arc(ap, 12.0 - ft2 * 3.0, 0, TAU, 16,
					Color(0.35, 0.10, 0.02, 0.95), 2.5)
			# halo charge: batu kontras dari kaki golem saat diangkat
			if float(r["t"]) < 0.0 and rock_node \
					and is_instance_valid(rock_node):
				var halo_r := 52.0 + sin(time_alive * 16.0) * 7.0
				draw_circle(rock_node.position, halo_r,
					Color(1.0, 0.62, 0.18, 0.30))
				draw_arc(rock_node.position, halo_r, 0, TAU, 36,
					Color(1.0, 0.72, 0.25, 0.95), 6.0)
			if not midboss_golem.is_empty():
				var bc3 := Vector2(float(midboss_golem.get("x", 360.0)) - 232.0,  # kiri: tidak tertutup batu charge kanan
					float(midboss_golem.get("y", 600.0)) - 238.0)
				var pulse3 := 1.0 + 0.12 * sin(time_alive * 18.0)
				draw_circle(bc3, 34.0 * pulse3, Color(0.45, 0.05, 0.05, 0.88))
				draw_arc(bc3, 34.0 * pulse3, 0, TAU, 40,
					Color(1, 0.45, 0.15), 6.0)
				draw_string_outline(get_theme_default_font(),
					bc3 + Vector2(-40, 23), "!",
					HORIZONTAL_ALIGNMENT_CENTER, 80, 64, 10,
					Color(0.25, 0.05, 0.02))
				draw_string(get_theme_default_font(),
					bc3 + Vector2(-40, 23), "!",
					HORIZONTAL_ALIGNMENT_CENTER, 80, 64,
					Color(1, 0.72, 0.2))
			var rt := clampf((float(r["t"]) + 0.55) / (float(r["dur"]) + 0.55), 0.0, 1.0)
			var rc := Vector2(LANES[int(r["lane"])], PLAYER_Y + 26.0)
			_ellipse(rc, Vector2(84, 30), Color(0.85, 0.20, 0.10, 0.18))
			_ellipse(rc, Vector2(lerpf(16.0, 80.0, rt),
				lerpf(6.0, 28.0, rt)),
				Color(0.10, 0.06, 0.04, 0.25 + rt * 0.45))
			draw_set_transform(rc, 0, Vector2(1, 0.36))
			draw_arc(Vector2.ZERO, 84.0, 0, TAU, 40,
				Color(1.0, 0.45, 0.15, 0.55 + rt * 0.4), 5.0)
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if world == "boss":
			# telegraph sapuan (strip lajur) + meteor (lingkaran membesar)
			for a in boss_attacks:
				var at := clampf(float(a["t"]) / float(a["tele"]), 0.0, 1.0)
				var active := float(a["t"]) >= float(a["tele"])
				for l in a["lanes"]:
					var lx2: float = LANES[int(l)]
					if str(a["kind"]) == "sweep":
						draw_rect(Rect2(lx2 - 82, 560, 164, H - 560),
							Color(1.0, 0.42, 0.12,
								0.42 if active else 0.10 + at * 0.20))
						draw_line(Vector2(lx2 - 82, 560),
							Vector2(lx2 - 82, H),
							Color(1.0, 0.55, 0.15, 0.35 + at * 0.55), 4.0)
						draw_line(Vector2(lx2 + 82, 560),
							Vector2(lx2 + 82, H),
							Color(1.0, 0.55, 0.15, 0.35 + at * 0.55), 4.0)
						if active:
							for fy in range(600, int(H), 90):
								draw_circle(Vector2(lx2, fy
									+ fmod(time_alive * 320.0, 90.0)),
									17.0, Color(1.0, 0.62, 0.18, 0.55))
					else:
						var mc := Vector2(lx2, PLAYER_Y + 26.0)
						_ellipse(mc, Vector2(80, 29),
							Color(0.85, 0.20, 0.10, 0.20))
						_ellipse(mc, Vector2(lerpf(14.0, 76.0, at),
							lerpf(5.0, 27.0, at)),
							Color(0.10, 0.06, 0.04, 0.25 + at * 0.45))
						draw_set_transform(mc, 0, Vector2(1, 0.36))
						draw_arc(Vector2.ZERO, 80.0, 0, TAU, 40,
							Color(1.0, 0.45, 0.15, 0.55 + at * 0.4), 5.0)
						draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
						if active:
							draw_circle(Vector2(lx2, PLAYER_Y - 30.0),
								30.0, Color(1.0, 0.62, 0.18, 0.75))
			if boss_cutscene == "war":
				# percik bentrokan pasukan di latar tepi (bukan gameplay)
				for sx2 in [118.0, 602.0]:
					for i in 5:
						var sy := 680.0 + float(i) * 104.0 \
							+ sin(time_alive * 9.0 + float(i)) * 8.0
						draw_circle(Vector2(sx2, sy), 5.0,
							Color(1.0, 0.85, 0.40, 0.85))
			if boss_cutscene in ["war", "mountain"]:
				# god rays krem-emas dari portal atas + debu melayang
				var ray_a := 0.10 + 0.05 * sin(time_alive * 2.2)
				for spec in [[360.0, 120.0, 90.0], [300.0, 60.0, 210.0],
						[420.0, 660.0, 150.0], [250.0, 20.0, 330.0],
						[470.0, 700.0, 270.0]]:
					draw_colored_polygon(PackedVector2Array([
						Vector2(spec[0] - 26.0, 250.0),
						Vector2(spec[0] + 26.0, 250.0),
						Vector2(spec[1] + spec[2] * 0.4, 880.0),
						Vector2(spec[1] - spec[2] * 0.4, 880.0)]),
						Color(1.0, 0.88, 0.58, ray_a))
				for i in 14:
					var dx3 := fmod(float(i) * 97.0 + time_alive * 22.0, 720.0)
					var dy3 := 560.0 + fmod(float(i) * 61.0
						+ sin(time_alive + float(i)) * 14.0, 420.0)
					draw_circle(Vector2(dx3, dy3), 2.6,
						Color(1.0, 0.90, 0.66, 0.5))
			if boss_cutscene == "mountain" and boss_cutscene_t >= 1.15:
				# retakan lantai + debu di kaki gunung, tanpa gore
				# retakan jagged bercabang dari bawah alas (QC v0.11
				# s1: garis hitam diagonal lurus terbaca tempelan)
				for spec in [[300.0, 706.0, 150.0, 792.0],
						[430.0, 706.0, 566.0, 786.0],
						[348.0, 710.0, 292.0, 838.0],
						[392.0, 710.0, 448.0, 842.0]]:
					var c_from := Vector2(spec[0], spec[1])
					var c_to := Vector2(spec[2], spec[3])
					var c_dir := (c_to - c_from).normalized()
					var c_perp := Vector2(-c_dir.y, c_dir.x)
					var c_prev := c_from
					for seg in range(1, 7):
						var cf := float(seg) / 6.0
						var c_pt := c_from.lerp(c_to, cf) + c_perp \
							* sin(float(seg) * 2.4 + spec[0]) * 13.0 \
							* (1.0 - cf * 0.5)
						draw_line(c_prev, c_pt,
							Color(0.07, 0.05, 0.09, 0.85 - cf * 0.4),
							6.0 - cf * 3.5)
						if seg in [2, 4]:
							draw_line(c_pt, c_pt + c_perp * 34.0 \
								* (1.0 if seg == 2 else -1.0)
								+ c_dir * 26.0,
								Color(0.07, 0.05, 0.09, 0.55), 3.0)
						c_prev = c_pt
				for layer in 3:
					for i in 7:
						var dust_x := 96.0 + float(i) * 86.0 \
							+ float(layer) * 30.0 \
							+ sin(float(i * 3 + layer)) * 16.0
						_ellipse(Vector2(dust_x, 702.0 + float(layer) * 15.0
							+ sin(time_alive * 2.0 + float(i + layer)) * 6.0),
							Vector2(48 - layer * 9
								+ fmod(float(i) * 11.0, 18.0), 17 - layer * 3),
							Color(0.86, 0.76, 0.62, 0.17 - layer * 0.04))
		if world == "boss" and boss_node and boss_node.visible:
			var core_pos := boss_node.position + BOSS_CORE_OFF
			var tele := boss_telegraph()
			if tele > 0.0:
				draw_arc(core_pos, 58.0 + tele * 34.0, 0, TAU, 48,
					Color(1, 0.45, 0.15, 0.35 + tele * 0.55), 7.0)
				var bang_pos := boss_node.position + Vector2(148, -86)
				var bang_fs := int(92.0 + tele * 30.0)
				draw_circle(bang_pos + Vector2(16, -34), 44.0 + tele * 8.0,
					Color(0.45, 0.05, 0.05, 0.55 + tele * 0.3))
				draw_string_outline(get_theme_default_font(), bang_pos, "!",
					HORIZONTAL_ALIGNMENT_LEFT, -1, bang_fs, 14,
					Color(0.25, 0.05, 0.02))
				draw_string(get_theme_default_font(), bang_pos, "!",
					HORIZONTAL_ALIGNMENT_LEFT, -1, bang_fs,
					Color(1, 0.62, 0.15))
			# ring inti dimensional: membesar/terang seiring meter
			var mr := 40.0 + dim_meter * 0.28 \
				+ sin(time_alive * (4.0 + dim_meter * 0.06)) * 5.0
			draw_arc(core_pos, mr, 0, TAU, 48,
				Color(0.55, 0.80, 1.0, 0.35 + dim_meter * 0.006), 6.0)
			draw_arc(core_pos, mr + 15.0, 0, TAU, 48,
				Color(0.70, 0.50, 1.0, 0.22 + dim_meter * 0.005), 4.0)
		if slowmo_timer > 0.0:
			var va := 0.20 * clampf(slowmo_timer / 0.45, 0.0, 1.0)
			draw_rect(Rect2(0, 0, W, 90), Color(0.25, 0.55, 1.0, va))
			draw_rect(Rect2(0, H - 90, W, 90), Color(0.25, 0.55, 1.0, va))
			draw_rect(Rect2(0, 0, 54, H), Color(0.25, 0.55, 1.0, va))
			draw_rect(Rect2(W - 54, 0, 54, H), Color(0.25, 0.55, 1.0, va))
		if str(stage.get("event", "")) == "rain":
			_draw_rain()
		if str(stage.get("event", "")) == "gate" and not midboss_active:
			var gx: float = LANES[gate_lane]
			draw_rect(Rect2(gx - 74, 0, 148, H), Color(0.3, 0.95, 0.45, 0.13))
			draw_line(Vector2(gx - 74, 0), Vector2(gx - 74, H), Color(0.3, 0.95, 0.45, 0.6), 4)
			draw_line(Vector2(gx + 74, 0), Vector2(gx + 74, H), Color(0.3, 0.95, 0.45, 0.6), 4)


func _soft_shadow(center: Vector2, radius: float, strength: float = 1.0) -> void:
	for layer in [[1.25, 0.10], [1.0, 0.16], [0.72, 0.20]]:
		draw_set_transform(center, 0, Vector2(1, 0.32))
		draw_circle(Vector2.ZERO, radius * float(layer[0]),
			Color(0, 0, 0, minf(float(layer[1]) * strength, 0.62)))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)


func _hash01(n: int) -> float:
	return absf(fmod(sin(float(n)) * 43758.5453, 1.0))


func _cloud(center: Vector2, scale_v: float, color: Color) -> void:
	for spec in [[-38.0, 6.0, 26.0], [0.0, -6.0, 34.0], [38.0, 6.0, 26.0],
			[0.0, 10.0, 30.0]]:
		draw_circle(center + Vector2(spec[0], spec[1]) * scale_v,
			float(spec[2]) * scale_v, color)


func _draw_real_bg() -> void:
	for i in 24:
		var t := float(i) / 24.0
		draw_rect(Rect2(0, t * 430, W, 20),
			Color(0.45, 0.55, 0.85).lerp(Color(0.98, 0.62, 0.38), t))
	draw_circle(Vector2(596, 150), 86, Color(1, 0.85, 0.55, 0.25))
	draw_circle(Vector2(596, 150), 64, Color(1, 0.88, 0.60, 0.45))
	draw_circle(Vector2(596, 150), 50, Color(1, 0.93, 0.72))
	_cloud(Vector2(120, 110), 0.9, Color(1, 0.85, 0.75, 0.75))
	_cloud(Vector2(430, 70), 0.65, Color(1, 0.88, 0.80, 0.6))
	var rngb := RandomNumberGenerator.new()
	rngb.seed = 42
	for i in 9:
		var bw := rngb.randf_range(60, 110)
		var bh := rngb.randf_range(120, 300)
		var x := i * 82.0 - 10
		draw_rect(Rect2(x, 430 - bh, bw, bh + 850), Color(0.32, 0.30, 0.42, 0.55))
		draw_rect(Rect2(x + bw - 12, 430 - bh, 12, bh + 850),
			Color(0.24, 0.22, 0.34, 0.55))
	for i in 12:
		var t2 := float(i) / 12.0
		draw_rect(Rect2(0, 430 + t2 * (H - 430), W, (H - 430) / 12.0 + 1),
			Color(0.46, 0.47, 0.42).lerp(Color(0.34, 0.35, 0.32), t2))


func _draw_isekai_bg() -> void:
	for i in 24:
		var t := float(i) / 24.0
		draw_rect(Rect2(0, t * 430, W, 20),
			Color(0.30, 0.55, 0.85).lerp(Color(0.62, 0.87, 0.95), t))
	draw_circle(Vector2(648, 80), 52, Color(1, 0.95, 0.75, 0.30))
	draw_circle(Vector2(648, 80), 38, Color(1, 0.96, 0.80, 0.55))
	draw_circle(Vector2(648, 80), 29, Color(1, 0.98, 0.88))
	draw_circle(Vector2(56, 62), 19, Color(0.95, 0.96, 1, 0.95))
	draw_circle(Vector2(66, 56), 16, Color(0.36, 0.60, 0.88))
	_cloud(Vector2(122, 88), 0.5, Color(1, 1, 1, 0.85))
	draw_colored_polygon(PackedVector2Array([Vector2(-40, 440), Vector2(180, 210),
		Vector2(400, 440)]), Color(0.36, 0.52, 0.55))
	draw_colored_polygon(PackedVector2Array([Vector2(180, 210), Vector2(400, 440),
		Vector2(180, 440)]), Color(0.29, 0.44, 0.47))
	draw_colored_polygon(PackedVector2Array([Vector2(300, 440), Vector2(540, 240),
		Vector2(780, 440)]), Color(0.30, 0.48, 0.50))
	draw_colored_polygon(PackedVector2Array([Vector2(540, 240), Vector2(780, 440),
		Vector2(540, 440)]), Color(0.24, 0.40, 0.43))
	for i in 12:
		var t2 := float(i) / 12.0
		draw_rect(Rect2(0, 430 + t2 * (H - 430), W, (H - 430) / 12.0 + 1),
			Color(0.42, 0.66, 0.38).lerp(Color(0.30, 0.54, 0.30), t2))


func _draw_boss_bg() -> void:
	if _draw_v8("boss_arena", Rect2(0, 0, W, H), Color(1.04, 0.96, 1.06)):
		draw_circle(Vector2(360, 400), 250, Color(0.62, 0.25, 0.85, 0.12))
		var ring8 := _v6tex("boss_magic_ring")
		if ring8:
			var rs := 430.0 / float(ring8.get_width())
			draw_set_transform(Vector2(360, 880), time_alive * 0.12,
				Vector2.ONE * rs)
			draw_texture(ring8, -Vector2(ring8.get_size()) / 2.0,
				Color(1.0, 0.85, 0.55, 0.30))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if _v6tex("boss_gate") != null and _v6tex("boss_arena_floor") != null:
		draw_rect(Rect2(0, 0, W, H), Color(0.10, 0.06, 0.16))
		_draw_v6_tile_area("boss_wall_tile", Rect2(0, 0, W, 600), 384.0,
			Color(0.55, 0.55, 0.62))
		draw_circle(Vector2(360, 330), 270, Color(0.55, 0.20, 0.65, 0.13))
		_draw_v6("boss_gate", Rect2(80, 64, 560, 527), Color(0.92, 0.92, 0.96))
		_draw_v6("boss_banner", Rect2(-8, 150, 216, 300), Color(0.94, 0.94, 0.97))
		_draw_v6("boss_banner", Rect2(512, 150, 216, 300), Color(0.94, 0.94, 0.97),
			true)
		_draw_prop_h("boss_pillar", 42.0, 575.0, 405.0)
		_draw_prop_h("boss_pillar", 678.0, 575.0, 405.0, true)
		var fy := 560.0
		while fy < H:
			_draw_v6("boss_arena_floor", Rect2(0, fy, W, 600))
			fy += 600.0
		var ring := _v6tex("boss_magic_ring")
		if ring:
			var rscale := 410.0 / float(ring.get_width())
			draw_set_transform(Vector2(360, 845), time_alive * 0.12,
				Vector2.ONE * rscale)
			draw_texture(ring, -Vector2(ring.get_size()) / 2.0,
				Color(1, 1, 1, 0.36))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_prop_h("boss_brazier", 42.0, 762.0, 170.0)
		_draw_prop_h("boss_brazier", 678.0, 762.0, 170.0, true)
		_draw_prop("boss_crystal", 42.0, 1085.0, 104.0)
		_draw_prop("boss_crystal_cyan", 678.0, 1085.0, 96.0, true)
		_draw_prop("boss_lava_rock", 42.0, 1252.0, 116.0)
		_draw_prop("boss_pillar_broken", 672.0, 1252.0, 108.0, true)
		return
	draw_rect(Rect2(0, 0, W, H), Color(0.10, 0.06, 0.16))
	for i in 12:
		var t := float(i) / 12.0
		draw_rect(Rect2(0, t * 520, W, 46),
			Color(0.28, 0.10, 0.34).lerp(Color(0.10, 0.06, 0.16), t))
	draw_circle(Vector2(360, 300), 280, Color(0.55, 0.20, 0.65, 0.14))
	draw_circle(Vector2(360, 300), 210, Color(0.60, 0.24, 0.70, 0.16))
	for x in [36.0, 636.0]:
		draw_rect(Rect2(x, 120, 48, 1000), Color(0.22, 0.17, 0.33))
		draw_rect(Rect2(x + 34, 120, 14, 1000), Color(0.15, 0.11, 0.24))
		draw_rect(Rect2(x, 120, 8, 1000), Color(0.30, 0.24, 0.42))
		draw_rect(Rect2(x - 8, 96, 64, 36), Color(0.83, 0.63, 0.25))
		draw_rect(Rect2(x - 8, 124, 64, 8), Color(0.62, 0.45, 0.16))
		draw_circle(Vector2(x + 24, 210), 34, Color(1, 0.55, 0.20, 0.22))
		draw_circle(Vector2(x + 24, 210), 20, Color(1, 0.62, 0.25, 0.5))
		draw_circle(Vector2(x + 24, 210), 11, Color(1, 0.80, 0.42))
		draw_circle(Vector2(x + 24, 206), 5, Color(1, 0.95, 0.75))
	for i in 6:
		var t3 := float(i) / 6.0
		draw_rect(Rect2(0, 1080 + t3 * 200, W, 35),
			Color(0.19, 0.13, 0.28).lerp(Color(0.11, 0.08, 0.18), t3))


func _draw_road(world: String, scroll_px: float = -1.0) -> void:
	if scroll_px < 0.0:
		scroll_px = scroll_offset
	if world == "boss":
		if _v6tex("boss_arena_floor") != null:
			return
		for i in 10:
			var tb := float(i) / 10.0
			draw_rect(Rect2(ROAD_L, 560 + tb * (H - 560), ROAD_R - ROAD_L,
				(H - 560) / 10.0 + 1),
				Color(0.28, 0.21, 0.40).lerp(Color(0.18, 0.13, 0.28), tb))
		draw_arc(Vector2(360, 700), 210, 0, TAU, 64,
			Color(0.75, 0.45, 0.95, 0.20), 5.0)
		draw_arc(Vector2(360, 700), 178, 0, TAU, 64,
			Color(0.75, 0.45, 0.95, 0.13), 3.0)
		for row in 16:
			var ry := 560.0 + row * 46.0 - fmod(scroll_offset, 46.0)
			for k in 4:
				var sx := ROAD_L + 30.0 + _hash01(row * 31 + k * 7) * (ROAD_R - ROAD_L - 60.0)
				draw_circle(Vector2(sx, ry + _hash01(row * 17 + k) * 30.0),
					3.0 + _hash01(row + k * 13) * 4.0, Color(0.42, 0.34, 0.58, 0.5))
		for lx in [270.0, 450.0]:
			var y := fmod(scroll_offset, 90.0) - 90.0
			while y < H:
				draw_rect(Rect2(lx - 4, y + 560, 8, 48), Color(0.85, 0.65, 0.95, 0.55))
				y += 90.0
		return
	var far_name := "real_far" if world == "real" else "isekai_far"
	var tile8 := "real_road_tile" if world == "real" else "isekai_path_tile"
	if _v8tex(tile8) != null:
		var horizon := 300.0
		if _v8tex(far_name) != null:
			var sway := sin(time_alive * 0.11) * 6.0
			_draw_v8(far_name, Rect2(-12 + sway, 0, W + 24, 377),
				Color(1.03, 1.0, 0.96))
		_draw_v8_tile(tile8, scroll_px, horizon,
			Color(0.89, 0.85, 0.83) if world == "isekai"
			else Color(0.98, 0.92, 0.86))
		for i in 36:
			var t8 := float(i) / 36.0
			var yy8 := horizon - 110.0 + t8 * 250.0
			var soil_a := 0.62 * sin(t8 * PI)
			draw_rect(Rect2(0, yy8, W, 8),
				Color(0.84, 0.62, 0.36, soil_a) if world == "isekai"
				else Color(0.55, 0.52, 0.50, soil_a * 0.8))
			draw_rect(Rect2(0, yy8, W, 8),
				Color(1.0, 0.88, 0.66, 0.30 * sin(t8 * PI)))
		var edge_l := "real_edge_left" if world == "real" \
			else "isekai_forest_edge_left"
		var edge_r := "real_edge_right" if world == "real" \
			else "isekai_forest_edge_right"
		for spec8 in [[edge_l, 0.0], [edge_r, W - 160.0]]:
			if _v8tex(spec8[0]) != null:
				var eoff := fmod(scroll_px + 300.0, 600.0)
				var ey := -600.0 + eoff
				while ey < H:
					_draw_v8(spec8[0], Rect2(float(spec8[1]), ey, 160, 600),
						Color(0.96, 0.98, 0.94, 0.94))
					ey += 600.0
		if world == "isekai":
			_draw_isekai_lane_marks(scroll_px)
		_draw_god_rays()
		return
	var tile_name := "real_road_tile" if world == "real" else "isekai_path_tile"
	if _draw_v6_tile(tile_name, scroll_px):
		if world == "isekai":
			_draw_isekai_lane_marks(scroll_px)
		_draw_side_props(world, scroll_px)
		return
	var road_color := Color(0.23, 0.23, 0.26) if world == "real" else Color(0.55, 0.44, 0.32)
	var edge_color := Color(0.92, 0.90, 0.84) if world == "real" else Color(0.72, 0.62, 0.46)
	draw_rect(Rect2(ROAD_L - 26, 0, 26, H), Color(0.62, 0.60, 0.56) if world == "real"
		else Color(0.44, 0.66, 0.38))
	draw_rect(Rect2(ROAD_R, 0, 26, H), Color(0.62, 0.60, 0.56) if world == "real"
		else Color(0.44, 0.66, 0.38))
	draw_rect(Rect2(ROAD_L, 0, ROAD_R - ROAD_L, H), road_color)
	draw_rect(Rect2(ROAD_L + 120, 0, ROAD_R - ROAD_L - 240, H),
		Color(1, 1, 1, 0.05))
	draw_rect(Rect2(ROAD_L, 0, 34, H), Color(0, 0, 0, 0.13))
	draw_rect(Rect2(ROAD_R - 34, 0, 34, H), Color(0, 0, 0, 0.13))
	for row in 30:
		var ry2 := row * 46.0 - fmod(scroll_px, 46.0)
		var seed_row := int(scroll_px / 46.0) + row
		for k in 5:
			var sx2 := ROAD_L + 24.0 + _hash01(seed_row * 41 + k * 11) * (ROAD_R - ROAD_L - 48.0)
			var sy2 := ry2 + _hash01(seed_row * 19 + k * 3) * 34.0
			if world == "real":
				draw_circle(Vector2(sx2, sy2), 2.5 + _hash01(seed_row + k) * 3.0,
					Color(1, 1, 1, 0.07))
			else:
				draw_set_transform(Vector2(sx2, sy2), 0, Vector2(1, 0.55))
				draw_circle(Vector2.ZERO, 5.0 + _hash01(seed_row + k) * 7.0,
					Color(0.66, 0.54, 0.38, 0.55))
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	draw_rect(Rect2(ROAD_L, 0, 7, H), edge_color)
	draw_rect(Rect2(ROAD_R - 7, 0, 7, H), edge_color)
	for lx in [270.0, 450.0]:
		var y := fmod(scroll_px, 120.0) - 120.0
		while y < H:
			if world == "real":
				draw_rect(Rect2(lx - 5, y, 10, 62), Color(0.95, 0.93, 0.85, 0.9))
			else:
				draw_set_transform(Vector2(lx, y + 30), 0, Vector2(1, 0.55))
				draw_circle(Vector2.ZERO, 17, Color(0.78, 0.68, 0.50, 0.85))
				draw_circle(Vector2(-4, -3), 11, Color(0.86, 0.76, 0.58, 0.85))
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
			y += 120.0
	var seg := 190.0
	var base := int(scroll_px / seg)
	for i in range(-1, 8):
		var idx := base + i
		var y := i * seg - fmod(scroll_px, seg)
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

func _shot_hide_prompt() -> void:
	prompt_timer = 0.0
	if hud_prompt:
		hud_prompt.visible = false
		(hud_prompt.get_meta("bg") as Control).visible = false
	toast_timer = 0.0
	if hud_toast:
		hud_toast.visible = false
		if hud_toast_bg:
			hud_toast_bg.visible = false


func _stage_anim_shot(shot: String) -> void:
	# anim-<kind>-<0..3>: idle/mendekat, telegraph, serangan, reaksi.
	var parts := shot.split("-")
	var kind := parts[1]
	var idx := int(parts[2])
	time_alive = 1.37
	data["xp"] = 900
	data["nodes_owned"] = ["dash_porter", "teleportasi", "insting_kurir"]
	data["skill_taught"] = {"dash_porter": true, "teleportasi": true}
	if kind == "boss":
		start_stage(20)
		dim_meter = 40.0
		boss_attack_timer = 2.0
		if idx == 1:
			boss_attack_timer = 0.28
		elif idx == 2:
			boss_attack_pose = 0.5
			boss_attack_kind = "meteor"
			spawn_obstacle("fireball", 1)
			obstacles[0]["y"] = 700.0
			pose_obstacle(obstacles[0], 0.0)
		elif idx == 3:
			boss_hit_react = 0.75
		pose_boss()
	elif kind == "golem":
		start_stage(10)
		_start_midboss()
		midboss_throw_timer = 2.0
		if idx == 1:
			_throw_rock()
			midboss_rocks[0]["t"] = -0.25  # batu terangkat
			_update_midboss(0.001)
		elif idx == 2:
			_throw_rock()
			midboss_rocks[0]["lane"] = 2
			midboss_rocks[0]["to"] = Vector2(LANES[2], PLAYER_Y)
			midboss_rocks[0]["t"] = float(midboss_rocks[0]["dur"]) * 0.5
			_update_midboss(0.001)
		elif idx == 3:
			midboss_golem["react_timer"] = 0.42
			midboss_golem["react_kind"] = "surprise"
		pose_obstacle(midboss_golem, 0.0)
	else:
		var stage_map := {"slime": 4, "goblin": 7, "wolf": 10,
			"bandit": 13, "wizard": 15, "guard": 17}
		start_stage(int(stage_map[kind]))
		spawn_obstacle(kind, 1)
		var o: Dictionary = obstacles[0]
		o["y"] = 660.0
		o["phase"] = 0.8
		match idx:
			1:
				if kind in ["wolf", "bandit"]:
					o["telegraph_timer"] = 0.5
					o["target_lane"] = 0
				elif kind == "guard":
					o["telegraph_timer"] = 0.5
					o["sweep_lane"] = 0
				elif kind == "wizard":
					o["cast_timer"] = 0.6
					o["telegraph_timer"] = 0.6
					o["target_lane"] = 0
				else:  # slime/goblin: ancang squash/senjata + ikon !
					o["y"] = 740.0
					o["telegraph_timer"] = 0.5
					o["target_lane"] = 1
			2:
				o["attack_timer"] = 0.45
				if kind == "guard":
					o["sweep_timer"] = 0.4
					o["sweep_lane"] = 0
				elif kind == "wizard":
					o["cast_timer"] = 0.0
					spawn_obstacle("bolt", 0)
					obstacles[1]["x"] = 360.0
					obstacles[1]["y"] = 780.0
					pose_obstacle(obstacles[1], 0.0)
				elif kind == "slime":
					o["y"] = 790.0
			3:
				o["react_timer"] = 0.42
				o["react_kind"] = "surprise"
		pose_obstacle(o, 0.0)
	lane = 0
	player_x = LANES[0]
	_shot_hide_prompt()
	if hud_toast:
		hud_toast.visible = false
	if hud_toast_bg:
		hud_toast_bg.visible = false
	_update_hud()
	queue_redraw()


func _setup_screenshot(shot: String, out: String) -> void:
	freeze = true
	if shot.begins_with("anim-"):
		_stage_anim_shot(shot)
		_capture(out)
		return
	var all_taught := {"dash_porter": true, "perisai_paket": true,
		"lempar_pengalih": true, "teleportasi": true}
	match shot:
		"menu":
			data["pending_levelups"] = 1
			show_menu()
		"map":
			data["unlocked_stage"] = 12
			data["pending_levelups"] = 1
			show_map()
		"tree":
			data["xp"] = 800  # Lv.6
			data["nodes_owned"] = ["dash_porter", "langkah_seribu",
				"insting_kurir", "badan_licin", "perisai_paket",
				"tas_tahan_banting"]
			tree_selected = "tak_terpegang"
			show_skill_tree("menu")
		"draft":
			data["xp"] = 45
			data["nodes_owned"] = []
			data["pending_levelups"] = 1
			data["pending_draft"] = []
			data["skill_taught"] = all_taught
			start_stage(4)
			spawn_obstacle("slime", 0)
			obstacles[0]["y"] = 620.0
			pose_obstacle(obstacles[0], 0.0)
			_shot_hide_prompt()
			show_draft("game")
			draft_lock_timer = 0.0
			draft_selected = "insting_kurir"
			_build_draft_overlay()
			draft_lock_timer = 0.0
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
			data["xp"] = 800  # Lv.6
			data["nodes_owned"] = ["dash_porter", "perisai_paket",
				"lempar_pengalih", "insting_kurir"]
			data["skill_taught"] = all_taught
			start_stage(11)
			spawn_obstacle("bandit", 2)
			spawn_obstacle("wolf", 0)
			spawn_obstacle("goblin", 1)
			var ise_ys := [500.0, 660.0, 760.0]
			for i in obstacles.size():
				obstacles[i]["y"] = ise_ys[i]
				obstacles[i]["phase"] = 0.7 + float(i) * 1.3
				pose_obstacle(obstacles[i], 0.0)
			obstacles[0]["telegraph_timer"] = 0.5
			pose_obstacle(obstacles[0], 0.0)
			spawn_pickup("coin")
			pickups[0]["lane"] = 0
			pickups[0]["y"] = 860.0
			pose_pickup(pickups[0])
			route_dodge_exp = 37
			floater("+9 EXP Nyaris", Vector2(player_x, PLAYER_Y - 150.0),
				Color(1, 0.9, 0.45), 28)
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"enemies":
			data["xp"] = 800  # Lv.6
			data["nodes_owned"] = ["dash_porter", "teleportasi",
				"perisai_paket", "lempar_pengalih", "insting_kurir"]
			data["skill_taught"] = all_taught
			start_stage(11)
			scroll_offset = 1234.0
			spawn_obstacle("wolf", 0)
			spawn_obstacle("bandit", 2)
			spawn_obstacle("goblin", 1)
			var ene_ys := [470.0, 470.0, 760.0]
			for i in obstacles.size():
				obstacles[i]["y"] = ene_ys[i]
				obstacles[i]["phase"] = [2.6, 0.9, 2.0][i]
			obstacles[0]["telegraph_timer"] = 0.5
			obstacles[0]["target_lane"] = 1
			obstacles[1]["telegraph_timer"] = 0.5
			for o in obstacles:
				pose_obstacle(o, 0.0)
			lane = 2
			player_x = LANES[2]
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			coins_collected = 17
			time_left = 47.0
			route_dodge_exp = 52
			floater("+12 EXP Nyaris Sempurna!", Vector2(360, 760),
				Color(0.55, 0.98, 0.92), 30)
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"enemieslate":
			data["xp"] = 1400
			data["nodes_owned"] = ["dash_porter", "teleportasi",
				"perisai_paket", "lempar_pengalih", "insting_kurir"]
			data["skill_taught"] = all_taught
			start_stage(17)
			scroll_offset = 2468.0
			spawn_obstacle("wizard", 2)
			spawn_obstacle("guard", 0)
			spawn_obstacle("bandit", 1)
			var late_ys := [560.0, 800.0, 640.0]
			for i in obstacles.size():
				obstacles[i]["y"] = late_ys[i]
				obstacles[i]["phase"] = float(i) * 0.9
			obstacles[0]["cast_timer"] = 0.8
			obstacles[1]["telegraph_timer"] = 0.5
			obstacles[1]["sweep_lane"] = 1
			for o in obstacles:
				pose_obstacle(o, 0.0)
			lane = 2
			player_x = LANES[2]
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			coins_collected = 23
			time_left = 39.0
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"perfect":
			data["xp"] = 300
			data["nodes_owned"] = ["dash_porter", "insting_kurir"]
			data["skill_taught"] = all_taught
			start_stage(9)
			lane = 0
			player_x = LANES[0] + 60.0
			spawn_obstacle("wolf", 1)
			obstacles[0]["y"] = PLAYER_Y + 40.0
			obstacles[0]["phase"] = 0.4
			pose_obstacle(obstacles[0], 0.0)
			slowmo_timer = 0.45
			route_dodge_exp = 41
			floater("+16 EXP Nyaris Sempurna!",
				Vector2(player_x + 90.0, PLAYER_Y - 170.0),
				Color(0.55, 0.98, 0.92), 34)
			anim_phase = TAU / 4.0 + 0.2
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			pose_rig(player_rig, "run", anim_phase, -0.18)
			_shot_hide_prompt()
			_update_hud()
		"boss", "bossmeter":
			data["xp"] = 1700  # Lv.9, node teleportasi di arena boss
			data["nodes_owned"] = ["dash_porter", "teleportasi",
				"perisai_paket", "lempar_pengalih"]
			data["skill_taught"] = all_taught
			data["unlocked_stage"] = 20
			start_stage(20)
			dim_meter = 62.0
			boss_phase = 2
			spawn_obstacle("fireball", 0)
			spawn_obstacle("fireball", 2)
			obstacles[0]["y"] = 660.0
			obstacles[1]["y"] = 810.0
			for o in obstacles:
				pose_obstacle(o, 0.0)
			boss_attacks.append({"kind": "sweep", "lanes": [1],
				"t": 0.55, "tele": 0.95, "active": 0.45,
				"threatened": true, "left_at": -1.0, "resolved": false})
			boss_attack_timer = 0.2
			_shot_hide_prompt()
			anim_phase = 0.8
			pose_rig(player_rig, "run", anim_phase, 0.0)
			pose_boss()
			_update_hud()
		"midboss", "midbossloan":
			data["xp"] = 1700
			data["nodes_owned"] = ["dash_porter", "teleportasi",
				"perisai_paket", "lempar_pengalih"] if shot == "midboss" \
				else ["dash_porter", "perisai_paket", "lempar_pengalih"]
			data["skill_taught"] = all_taught
			data["unlocked_stage"] = 10
			start_stage(10)
			distance_done = float(stage["distance"])
			_start_midboss()
			lane = 0
			player_x = LANES[0]
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			_throw_rock()
			if not midboss_rocks.is_empty():
				var rock0: Dictionary = midboss_rocks[0]
				rock0["lane"] = 1
				rock0["to"] = Vector2(LANES[1], PLAYER_Y)
				rock0["t"] = float(rock0["dur"]) * 0.62
				var rn := rock0["node"] as Sprite2D
				rn.position = Vector2(424, 664)  # titik arc t=0,62, bukan kaki golem
				rn.rotation = 0.7
				if shot == "midbossloan":
					# bukti charge: batu terangkat di samping tangan
					# golem + halo kontras, arc penuh ke ring target
					rock0["t"] = -0.25
					rn.position = Vector2(572, 408)
					rn.rotation = 0.3
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_update_hud()
		"bossportal", "bossmountain", "bosswar":
			data["xp"] = 1700
			data["nodes_owned"] = ["dash_porter", "teleportasi",
				"perisai_paket", "lempar_pengalih"]
			data["skill_taught"] = all_taught
			data["unlocked_stage"] = 20
			start_stage(20)
			dim_meter = 100.0
			boss_phase = 2
			_start_boss_cutscene()
			if shot == "bossportal":
				for i in 17:
					_update_boss_cutscene(0.1)
			elif shot == "bosswar":
				for i in 24:
					_update_boss_cutscene(0.1)
				for i in 16:
					_update_boss_cutscene(0.1)
			else:
				for i in 24:
					_update_boss_cutscene(0.1)
				for i in 25:
					_update_boss_cutscene(0.1)
				for i in 17:
					_update_boss_cutscene(0.1)
			_shot_hide_prompt()
			anim_phase = 0.8
			pose_rig(player_rig, "run", anim_phase, 0.0)
			pose_boss()
			if boss_cutscene == "mountain" and boss_node:
				boss_node.visible = false
			_update_hud()
		"boss5", "boss10", "boss15":
			data["xp"] = 800
			data["nodes_owned"] = ["dash_porter", "perisai_paket",
				"lempar_pengalih", "insting_kurir"]
			data["skill_taught"] = all_taught
			var boss_stage: int = {"boss5": 5, "boss10": 10, "boss15": 15}[shot]
			data["unlocked_stage"] = boss_stage
			start_stage(boss_stage)
			distance_done = float(stage["distance"])
			_start_midboss()
			lane = 0
			player_x = LANES[0]
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			if shot == "boss5":
				arena_state = "telegraph"
				arena_state_t = 0.4
				arena_target_lane = 0
				midboss_golem["telegraph_timer"] = 0.4
				midboss_golem["target_lane"] = 0
				pose_obstacle(midboss_golem, 0.0)
			elif shot == "boss10":
				_throw_rock()
				midboss_rocks[0]["lane"] = 1
				midboss_rocks[0]["to"] = Vector2(LANES[1], PLAYER_Y)
				midboss_rocks[0]["t"] = float(midboss_rocks[0]["dur"]) * 0.45
				_update_midboss(0.001)
			else:
				arena_state = "charge"
				arena_state_t = 0.5
				arena_target_lane = 0
				midboss_golem["cast_timer"] = 0.5
				midboss_golem["telegraph_timer"] = 0.5
				midboss_golem["target_lane"] = 0
				pose_obstacle(midboss_golem, 0.0)
				spawn_obstacle("bolt", 1)
				obstacles[obstacles.size() - 1]["x"] = 360.0
				obstacles[obstacles.size() - 1]["y"] = 760.0
				pose_obstacle(obstacles[obstacles.size() - 1], 0.0)
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"approach0", "approach1", "approach2", "approach3":
			# Bukti stage biasa: Heri auto-maju, dunia/lajur berjalan,
			# lawan diam tertarik mendekat + membesar perspektif.
			data["xp"] = 300
			data["nodes_owned"] = ["dash_porter", "insting_kurir"]
			data["skill_taught"] = all_taught
			start_stage(11)
			var aidx := int(shot.trim_prefix("approach"))
			scroll_offset = float(aidx) * 420.0
			spawn_obstacle("bandit", 1)
			obstacles[0]["y"] = [360.0, 540.0, 720.0, 880.0][aidx]
			obstacles[0]["phase"] = 0.8
			if aidx == 3:
				obstacles[0]["telegraph_timer"] = 0.5
			pose_obstacle(obstacles[0], 0.0)
			lane = 0
			player_x = LANES[0]
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			anim_phase = float(aidx) * 1.4 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"result":
			data["xp"] = 560
			data["nodes_owned"] = ["dash_porter", "insting_kurir",
				"perisai_paket", "badan_licin"]
			stage = GameData.stage_by_id(10)
			is_daily = false
			condition = 86.0
			time_left = 24.0
			coins_collected = 9
			route_dodge_exp = 73
			perfect_dodges = 2
			near_misses = 3
			route_first_clear = true
			finished = false
			finish_stage(true, "")
		"how":
			show_how()
		"shop":
			data["coins"] = 620
			show_shop()
		_:
			if shot.begins_with("teleport"):
				# Strip evolusi: 0 Dash awal, 1 sebelum blink,
				# 2 blink (dua portal terpisah), 3 sesudah.
				var tidx := int(shot.trim_prefix("teleport"))
				data["xp"] = 300 if tidx == 0 else 800
				data["nodes_owned"] = ["dash_porter", "perisai_paket",
					"lempar_pengalih"] if tidx == 0 else \
					["dash_porter", "teleportasi", "perisai_paket",
					"lempar_pengalih"]
				data["skill_taught"] = all_taught
				start_stage(11)
				spawn_obstacle("goblin", 1)
				obstacles[0]["y"] = 790.0
				obstacles[0]["phase"] = 0.7
				pose_obstacle(obstacles[0], 0.0)
				anim_phase = TAU / 4.0 + 0.2
				if tidx == 0:
					use_move_skill()
					for gi in 2:
						var gh := Sprite2D.new()
						gh.texture = textures_canon.get("heri_dash")
						gh.scale = Vector2.ONE * float(player_rig["base_scale"])
						gh.position = Vector2(player_x, PLAYER_Y + 55.0 + gi * 62.0)
						gh.modulate = Color(0.55, 0.95, 0.90, 0.34 - gi * 0.13)
						fx_layer.add_child(gh)
					pose_rig(player_rig, "run", anim_phase, 0.0, 0.0, true)
				elif tidx == 1:
					pose_rig(player_rig, "run", anim_phase, -0.06)
				elif tidx == 2:
					use_move_skill()
					flush_exp_popup()
					pose_rig(player_rig, "run", anim_phase, 0.0)
				else:
					use_move_skill()
					flush_exp_popup()
					_update_fx(0.30)
					teleport_timer = 0.0
					obstacles[0]["y"] = float(obstacles[0]["y"]) + 170.0
					pose_obstacle(obstacles[0], 0.0)
					pose_rig(player_rig, "run", anim_phase + 1.2, -0.06)
				_shot_hide_prompt()
				_update_hud()
			elif shot.begins_with("draft"):
				# Strip draft: 0 penawaran, 1 terpilih, 2 sesudah ambil
				var didx := int(shot.trim_prefix("draft"))
				data["xp"] = 45
				data["nodes_owned"] = []
				data["pending_levelups"] = 1
				data["pending_draft"] = []
				data["skill_taught"] = all_taught
				start_stage(4)
				spawn_obstacle("slime", 0)
				obstacles[0]["y"] = 620.0
				pose_obstacle(obstacles[0], 0.0)
				_shot_hide_prompt()
				show_draft("game")
				draft_lock_timer = 0.0
				if didx >= 1:
					draft_selected = "insting_kurir"
					_build_draft_overlay()
					draft_lock_timer = 0.0
				if didx >= 2:
					pick_draft("dash_porter")
					pose_rig(player_rig, "run", TAU / 4.0 + 0.2, 0.0)
			elif shot.begins_with("perfect"):
				# Strip perfect dodge: 0 mendekat, 1 keluar zona bahaya,
				# 2 slow-mo + popup EXP
				var pidx := int(shot.trim_prefix("perfect"))
				data["xp"] = 300
				data["nodes_owned"] = ["dash_porter", "insting_kurir"]
				data["skill_taught"] = all_taught
				start_stage(9)
				spawn_obstacle("wolf", 1)
				var wolf_y: float = [640.0, 830.0, PLAYER_Y + 40.0][pidx]
				obstacles[0]["y"] = wolf_y
				obstacles[0]["phase"] = 0.4
				pose_obstacle(obstacles[0], 0.0)
				if pidx == 0:
					lane = 1
					player_x = LANES[1]
				elif pidx == 1:
					lane = 0
					player_x = LANES[1] - 80.0
				else:
					lane = 0
					player_x = LANES[0] + 60.0
					slowmo_timer = 0.45
					floater("+16 EXP Nyaris Sempurna!",
						Vector2(player_x + 90.0, PLAYER_Y - 170.0),
						Color(0.55, 0.98, 0.92), 34)
				anim_phase = TAU / 4.0 + 0.2
				player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
				pose_rig(player_rig, "run", anim_phase, -0.15 if pidx > 0 else 0.0)
				_shot_hide_prompt()
				_update_hud()
			elif shot.begins_with("enemy"):
				# Strip musuh baru: frame wolf/bandit + telegraph
				var eidx := int(shot.trim_prefix("enemy"))
				data["xp"] = 800
				data["nodes_owned"] = ["dash_porter", "perisai_paket",
					"lempar_pengalih"]
				data["skill_taught"] = all_taught
				start_stage(11)
				spawn_obstacle("wolf", 0)
				spawn_obstacle("bandit", 2)
				for o in obstacles:
					o["y"] = 660.0
					o["phase"] = 0.0
				time_alive = float(eidx) * 0.30
				if eidx == 2:
					obstacles[0]["telegraph_timer"] = 0.5
				if eidx == 3:
					obstacles[1]["telegraph_timer"] = 0.5
				for o in obstacles:
					pose_obstacle(o, 0.0)
				anim_phase = TAU / 4.0 + 0.2
				pose_rig(player_rig, "run", anim_phase)
				_shot_hide_prompt()
			elif shot.begins_with("runstraight") or shot in ["runright", "runleft"]:
				# Bukti state machine lari: frame lurus 0..5, nyamping
				# kanan, mirror kiri (preview-v08-21-lari-lurus)
				data["xp"] = 800
				data["nodes_owned"] = ["dash_porter", "perisai_paket",
					"lempar_pengalih"]
				data["skill_taught"] = all_taught
				start_stage(11)
				spawn_obstacle("slime", 0)
				obstacles[0]["y"] = 560.0
				pose_obstacle(obstacles[0], 0.0)
				if shot == "runright":
					lane = 2
					player_x = LANES[1] + 60.0
					player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
					pose_rig(player_rig, "run", 1.0, 0.16)
				elif shot == "runleft":
					lane = 0
					player_x = LANES[1] - 60.0
					player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
					pose_rig(player_rig, "run", 1.0, -0.16)
				else:
					var ridx := int(shot.trim_prefix("runstraight"))
					anim_phase = float(ridx) * TAU / 4.0 + 0.05
					pose_rig(player_rig, "run", anim_phase, 0.0)
				_shot_hide_prompt()
				_update_hud()
			elif shot.begins_with("late"):
				# Strip part jenjang akhir: golem/penyihir/pengawal
				# bergerak antarframe + telegraph/cast/sapuan
				var lidx := int(shot.trim_prefix("late"))
				data["xp"] = 1400
				data["nodes_owned"] = ["dash_porter", "teleportasi",
					"perisai_paket", "lempar_pengalih"]
				data["skill_taught"] = all_taught
				start_stage(17)
				spawn_obstacle("golem", 1)
				spawn_obstacle("wizard", 2)
				spawn_obstacle("guard", 0)
				var lys := [620.0, 580.0, 820.0]
				for i in obstacles.size():
					obstacles[i]["y"] = lys[i]
					obstacles[i]["phase"] = float(i) * 0.9
				time_alive = float(lidx) * 0.55
				if lidx == 2:
					obstacles[1]["cast_timer"] = 0.8
					obstacles[2]["telegraph_timer"] = 0.5
					obstacles[2]["sweep_lane"] = 1
				if lidx == 3:
					obstacles[2]["sweep_timer"] = 0.4
					obstacles[2]["sweep_lane"] = 1
				for o in obstacles:
					pose_obstacle(o, 0.0)
				lane = 2
				player_x = LANES[2]
				player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
				anim_phase = TAU / 4.0 + 0.2
				pose_rig(player_rig, "run", anim_phase, 0.0)
				_shot_hide_prompt()
				_update_hud()
			elif shot.begins_with("animheri"):
				var idx := int(shot.trim_prefix("animheri"))
				data["xp"] = 300
				data["nodes_owned"] = ["dash_porter"]
				data["skill_taught"] = all_taught
				start_stage(11)
				spawn_obstacle("slime", 0)
				obstacles[0]["y"] = 620.0
				pose_obstacle(obstacles[0], 0.0)
				anim_phase = float(mini(idx, 3)) * TAU / 4.0 + 0.2
				pose_rig(player_rig, "run", anim_phase,
					sin(anim_phase) * 0.14, 0.9 if idx == 5 else 0.0, idx == 4)
				_shot_hide_prompt()
			elif shot.begins_with("animboss"):
				var idx2 := int(shot.trim_prefix("animboss"))
				data["xp"] = 1400
				data["nodes_owned"] = ["dash_porter", "teleportasi",
					"perisai_paket", "lempar_pengalih"]
				data["skill_taught"] = all_taught
				data["unlocked_stage"] = 20
				start_stage(20)
				time_alive = float(idx2) * 0.45
				if idx2 in [2, 5]:
					boss_attack_timer = 0.12
				if idx2 == 3:
					boss_hit_react = 0.85
					boss_flash = 0.3
				if idx2 >= 4:
					boss_phase = 2
					dim_meter = 62.0
				pose_boss()
				anim_phase = float(idx2) * TAU / 6.0
				pose_rig(player_rig, "run", anim_phase)
				_shot_hide_prompt()
			elif shot.begins_with("animobs"):
				var idx3 := int(shot.trim_prefix("animobs"))
				data["xp"] = 300
				data["nodes_owned"] = ["dash_porter"]
				data["skill_taught"] = all_taught
				start_stage(11)
				spawn_obstacle("slime", 0)
				spawn_obstacle("goblin", 2)
				obstacles[0]["y"] = 640.0
				obstacles[1]["y"] = 640.0
				obstacles[0]["phase"] = 0.0
				obstacles[1]["phase"] = 0.0
				time_alive = float(idx3) * 0.26
				for o in obstacles:
					pose_obstacle(o, 0.0)
				anim_phase = TAU / 4.0 + 0.2
				pose_rig(player_rig, "run", anim_phase)
				_shot_hide_prompt()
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
