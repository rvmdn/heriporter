extends Control

## Heri Porter: Kang Paket — MVP Play Store. Judul sama di semua
## bahasa (keputusan pengguna 2026-12-26, tidak diterjemahkan).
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
# Feedback Amani v0.13.1 poin 2: batas lajur terbaca di tanah cokelat
# (7px alpha 0,55 + underlay gelap + tepi luar), bukan pagar penuh.
const LANE_MARK_W := 7.0
const LANE_MARK_ALPHA := 0.55
const LANE_EDGE_ALPHA := 0.35
# Poin 6: ikon skill 88px (dari 96), rect x600..700.
const SKILL_ICON := 88.0
# Poin 1 PROPOSED otonom: Order Harian terbuka setelah Stage 4
# selesai (unlocked_stage>=5), bukan menunggu boss akhir.
const DAILY_UNLOCK_STAGE := 5
# Backpack v0.13.27 (keputusan Guren): grid tetap 8x5=40 kotak
# memenuhi interior tas, pusat tengah. Awal (tas Lv.0) terbuka
# 4 kolom x 3 baris di tengah (12 sel); pinggir abu-abu bergembok.
# Upgrade tas membuka bertahap Lv.1=18, Lv.2=30, Lv.3=36 (semua
# kecuali 4 sudut), Lv.4=40 penuh. Barang hanya di sel terbuka.
const INV_COLS := 8
const INV_ROWS := 5

# --- SKALA KARAKTER v0.8.0 (keputusan pengguna, wajib) ---
# Tinggi tampil = tinggi KONTEN alpha frame acuan (bukan canvas) saat
# sejajar jarak dengan Heri (perspektif faktor 1,0 di PLAYER_Y).
# HERI_H 164px: cukup terbaca di 720x1280 dan membuat golem 2,6x
# (426px) + Raja Iblis 2,2x (361px) muat layar; Heri lama 243px akan
# memaksa golem 632px menutup jalan. Semua tinggi diturunkan dari chart:
# slime 74, goblin 107, serigala 115, bandit/penyihir 156,
# kesatria hitam/pengawal 189, golem 426, Raja Iblis 361.
const HERI_H := 164.0
# Pose motor hadap belakang (v0.11.1, temuan uji HP fisik: sprite
# miring sebagai pose default terbaca melaju menyamping). Konten
# terukur PIL: back 273x554 vs miring 463x554 (kanvas sama 469x560).
# Skala sama persis membuat lebar tampil hanya 81px vs lajur 180px
# (45%) dan terasa mengecil; faktor 1,12 khusus pose back memberi
# tinggi 184px/lebar 91px (~51% lajur, sebanding lebar lari lurus
# isekai 93px) tanpa mengubah skala pose miring/cutscene. Selisih
# tinggi 12% saat ganti pose tertutup rotasi lean transisi lajur.
const MOTOR_BACK_SCALE := 1.12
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
# Sprite chibi monster v0.13 (assets/sprites_chibi_monster/, 1 pose
# transparan): pose dasar musuh/bos menggantikan part-rig/frame lama.
# Gerak tetap prosedural node-level pose_obstacle/pose_boss (squash,
# bob, rotasi, reaksi) + badge telegraph ! di _draw; gameplay,
# balance, telegraph, EXP, dan SCALE_CHART tidak berubah. Skala dari
# tinggi KONTEN alpha terukur saat load (get_used_rect), jadi redraw
# style yang menimpa path sama dengan kanvas berbeda tetap pas chart.
# File hilang -> fallback rig/frame lama per kind. "slime_besar"
# khusus arena stage 5; portrait concepts/portrait-monster-*.png
# TIDAK diintegrasikan: tidak ada slot dialog/codex/boss-intro di
# game (arena hanya toast+prompt HUD) dan concepts/* di-exclude
# export, jadi memasukkannya = layar baru (YAGNI, dicatat laporan).
const CHIBI_MONSTER := {"slime": "slime", "slime_besar": "slime-besar",
	"goblin": "goblin", "wolf": "serigala", "bandit": "bandit",
	"wizard": "penyihir-liar", "guard": "kesatria-hitam",
	"golem": "golem", "demon_king": "raja-iblis"}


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
# Portrait fullscreen (aspect expand): viewport logis nyata bisa lebih
# tinggi dari desain 720x1280 (HP 20:9 -> 720x1600) atau lebih lebar
# (tablet). Area desain dipusatkan sebesar view_offset; semua layer
# digeser offset ini dan background diperpanjang mengisi sisa layar,
# jadi layout/lajur/teks tidak berubah dan tidak ada bar hitam.
var view_size := Vector2(W, H)
var view_offset := Vector2.ZERO
# safe-area (notch/gesture): margin dalam koordinat desain 720x1280
var safe_l := 0.0
var safe_t := 0.0
var safe_r := 0.0
var safe_b := 0.0
# Margin mentah dari tepi fisik viewport (sebelum dikurangi strip
# pemusatan view_offset): dipakai anchor tepi agar HUD/dialog/tombol
# bawah menempel tepi aman nyata di rasio tinggi, bukan melayang.
var safe_raw_l := 0.0
var safe_raw_t := 0.0
var safe_raw_r := 0.0
var safe_raw_b := 0.0
# Mode anchor sesaat saat membangun grup UI tepi: _place menggeser
# rect sebesar ui_anchor_shift_y tanpa kompresi safe-area (anchor
# sudah memperhitungkan margin mentah, kompresi akan dobel).
var ui_anchored := false
var ui_anchor_shift_y := 0.0
var how_page := 0  # kartu Cara Main aktif (geser/ketuk panah)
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
var textures_intro := {}  # v0.12 bg panel + portrait intro
var textures_dialog := {}  # v0.13.15 bust pembicara dialog bos/ending
var textures_vn := {}  # v0.13.38 VN Serikat: interior + portrait Heri/resepsionis
var textures_head := {}  # v0.13.40 dialog kepala ekspresi + bingkai chatbox
var textures_chibi := {}  # v0.13 chibi monster per kind
var textures_sea := {}  # Stage 21 laut: Heri renang + halangan laut
var textures_mount := {}  # v0.13.22 mount kuda/serigala + Heri rider (layer terpisah)
var textures_frames := {}  # v0.13.23 bingkai slot + kartu rarity aset Guren
var textures_buttons := {}  # v0.13.30 tombol panjang 9-slice ungu/hijau/cokelat aset Guren
var textures_gear := {}  # v0.13.31 ikon gear tanpa kotak aset Guren per slot profil
var texture_guild: Texture2D = null  # v0.13.29 meja Serikat aset Guren
var guild_drag_idx := -1
var guild_ghost: TextureRect = null
var guild_grid_origin := Vector2(104, 668)
var textures_items := {}  # v0.13.25 ikon barang kiriman assets/items/<id>.png
var textures_objective := {}  # v0.13.1 ikon paket/bendera HUD objektif
var textures_result := {}  # v0.13.3 adegan serah terima + paket state
var result_anchors := {}  # anchor overlay paket dari manifest result_v14
var textures_cg := {}  # v0.13.3 CG cutscene intro full-bleed
var chibi_used := {}  # Rect2 konten alpha per kind (skala+anchor)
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
	"isekai_bush", "isekai_cart", "isekai_cart_horse", "isekai_well", "isekai_signpost",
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
var stamina := 100.0  # stamina SKILL Dash/Teleport saja
var run_stamina := 100.0  # stamina LARI terpisah (prototype Guren)
var run_mode := true  # true=lati cepat drain, false=jalan lambat regen
var inv_selected := -1
var inv_rot := 0
var inv_page := 0
var dialog_nodes: Array = []
var dialog_lines: Array = []
var dialog_step := 0
var dialog_title := ""
var dialog_on_done := Callable()
var dialog_skip_key := ""  # ringkasan aman saat Lewati (anti-spoiler)
var dialog_choice := -1  # pilihan jawaban VN terakhir (0/1, -1 belum)
var _vn_hidden_layers: Array = []  # layer gameplay disembunyikan selama VN
var hud_controls: Array = []  # kontrol gameplay (pause/lari/istirahat)
var _dialog_hidden: Array = []  # [node, visible] snapshot saat modal
var _shape_cache: Dictionary = {}
var hud_run_fg: ColorRect
var hud_run_btn: Button
var hud_rest_btn: Button
var hud_run_label: Label
var hud_run_bg: ColorRect
var village_heri: HumanSkeleton
var village_target := Vector2(360, 900)
var village_npcs: Array = []
var village_pending := ""
var village_talk_cooldown := 0.0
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
var hint_timer := 0.0  # panah ghost swipe samar (awal stage/tabrak)
var settings_return := "menu"
var reset_armed := false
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
var boss_cutscene := ""        # ""/party/seal/strike/reveal
var seal_node: Node2D = null   # segel layer terpisah ending Stage 20
var velyn_node: Node2D = null  # penerima segel (party hero)
var strike_nodes: Array = []   # berkas serangan party (layer terpisah)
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
# --- intro panel v0.12 (7 chapter bumi + isekai Ch.1) ---
var intro_segment := ""
var intro_panel := 0
var intro_replay := false
var intro_showing_summary := false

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
var hud_coin: Label
var hud_cond_pct: Label
var hud_route_fg: ColorRect
var hud_route_pkg: TextureRect
var hud_route_flag: TextureRect
var route_near_toast_done := false
var skill_threat_alpha := 1.0
var arena_dash_alpha := 1.0
var swipe_from_skill := false
var suppress_skill_until := -1.0
var skill_buttons := {}
var bar_full_w := 356.0
var stamina_full_w := 356.0
var boss_bar_full_w := 446.0
var boss_bar_label: Label

var pause_child_start := -1
var theme_textures := {}
var swipe_start := Vector2.ZERO
var swipe_active := false


func cfg() -> Dictionary:
	if not (data.get("settings") is Dictionary):
		data["settings"] = SaveManager.default_data()["settings"]
	return data["settings"]


func cfg_set(key: String, value: Variant) -> void:
	cfg()[key] = value
	if key in ["language", "theme"]:
		apply_metadata_settings()
	particles_on = int(cfg().get("quality", 1)) > 0
	save_game()


func L(key: String, params: Dictionary = {}) -> String:
	return MetaData.t(key, params)


func apply_metadata_settings() -> void:
	MetaData.set_language(str(cfg().get("language", "id")))
	MetaData.set_theme(str(cfg().get("theme", "medieval")))


func swipe_threshold() -> float:
	return 42.0 / clampf(float(cfg().get("swipe_sens", 1.0)), 0.5, 2.0)


func control_allows(kind: String) -> bool:
	var c := str(cfg().get("control", "both"))
	return c == "both" or c == kind


func hint_visible() -> bool:
	return hint_timer > 0.0 and bool(cfg().get("hint_on", true)) \
		and int(cfg().get("lane_moves", 0)) < 10


func show_hint() -> void:
	if bool(cfg().get("hint_on", true)) \
			and int(cfg().get("lane_moves", 0)) < 10:
		hint_timer = 2.6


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
	# Anak ui_layer diposisikan absolut koordinat desain; layer-nya
	# sendiri sebesar area desain dan digeser view_offset (bukan
	# full-rect, agar offset tidak mengecilkan area anak).
	ui_layer.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ui_layer.size = Vector2(W, H)
	ui_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_layer)
	_refresh_view()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_refresh_safe_area()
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
		data["stars"] = {"1": 5, "2": 3, "3": 4, "4": 5, "5": 3, "6": 2}
		data["isekai_started"] = true
		data["nodes_owned"] = ["dash_porter", "insting_kurir"]
		data["run_seed"] = 1234567
		apply_metadata_settings()
		_setup_screenshot(shot, out)
	else:
		data = SaveManager.load_data(save_path)
		if inv_normalize_placed():
			save_game()
		apply_metadata_settings()
		particles_on = int(cfg().get("quality", 1)) > 0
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
			"heri_motor_back_0", "heri_motor_back_1",
			"heri_run_straight_0", "heri_run_straight_1",
			"heri_run_straight_2", "heri_run_straight_3",
			"heri_run_straight_4", "heri_run_straight_5",
			"heri_front_isekai", "heri_front_real", "heri_bust_real", "heri_duduk",
			"heri_idle_isekai_0", "heri_idle_isekai_1", "heri_idle_isekai_2",
			"heri_idle_isekai_3", "heri_idle_isekai_4", "heri_idle_isekai_5",
			"heri_idle_real_0", "heri_idle_real_1", "heri_idle_real_2",
			"heri_idle_real_3", "heri_idle_real_4", "heri_idle_real_5"]:
		var cp := "res://assets/sprites_v8_canon/%s.png" % cn
		if ResourceLoader.exists(cp):
			textures_canon[cn] = load(cp)
	# Intro v0.12: bg chapter 720x1280 + portrait 720x900.
	for n in ["ch2_warung_malam_tv", "ch3_ruang_keluarga",
			"ch4_dapur_tengah_malam_kulkas",
			"ch5_gang_pedagang_mencurigakan",
			"ch6_gang_sore_anak_tetangga", "ch7_gang_senja_sepi",
			"ch8_gerbang_desa",
			"portrait-heri-bumi", "portrait-heri-isekai",
			"bust-wanita-desa", "bust-anak-desa", "bust-kakak-bumi",
			"portrait-penjaga-gerbang"]:
		var ip := "res://assets/intro_v12/%s.png" % n
		if ResourceLoader.exists(ip):
			textures_intro[n] = load(ip)
	# Bust dialog v0.13.15: subset cutscene_v13 disalin+diperkecil ke
	# assets/dialog_bust/ karena cutscene_v13/* di-exclude export;
	# tanpa salinan ini portrait hilang di APK (pola intro_v12).
	for bn in ["heri", "raja_iblis", "putri", "petani", "penjaga_peta",
			"pandai_besi"]:
		var bp := "res://assets/dialog_bust/%s.png" % bn
		if ResourceLoader.exists(bp):
			textures_dialog[bn] = load(bp)
	# VN Serikat v0.13.38 (aset Guren): interior Serikat Pekerja
	# (image-ceb633e4) + resepsionis transparan (di-render
	# bust pusar-ke-atas + mirror, lihat _vn_portrait)
	# (image-34b48bc8) + salinan Heri chibi (asli sprites_v8_canon/
	# heri_front_isekai ter-exclude export). Fallback raw file
	# untuk preview sebelum editor selesai import, pola mount.
	for vn_pair in [["interior", "interior.jpg"],
			["resepsionis", "resepsionis.png"], ["heri", "heri.png"]]:
		var vp := "res://assets/serikat_v38/" + str(vn_pair[1])
		var vtex: Texture2D = load(vp) if ResourceLoader.exists(vp) else null
		if vtex == null and FileAccess.file_exists(vp):
			var vimg := Image.load_from_file(
				ProjectSettings.globalize_path(vp))
			if vimg:
				vtex = ImageTexture.create_from_image(vimg)
		if vtex:
			textures_vn[str(vn_pair[0])] = vtex
	# Dialog kepala v0.13.40 (canon Joyo-Fufa, arahan Guren):
	# bg bengkel + crop ekspresi panel kanan sheet Joyo/Fufa +
	# kepala Heri + bingkai chatbox/foto/plat nama aset Guren.
	# Fallback raw file pola VN (preview sebelum import selesai).
	for head_pair in [["bengkel_bg", "assets/bengkel_v40/bengkel-bg.jpg"],
			["chatbox", "assets/dialog_frame_v40/chatbox-krem.png"],
			["bingkai_foto", "assets/dialog_frame_v40/bingkai-foto.png"],
			["plat_ungu", "assets/dialog_frame_v40/plat-nama-ungu.png"],
			["plat_hijau", "assets/dialog_frame_v40/plat-nama-hijau.png"],
			["plat_biru", "assets/dialog_frame_v40/plat-nama-biru.png"],
			["plat_cokelat", "assets/dialog_frame_v40/plat-nama-cokelat.png"],
			["segitiga", "assets/dialog_frame_v40/segitiga-lanjut.png"],
			["heri_netral", "assets/bengkel_v40/heri-netral.png"]]:
		var hp := "res://" + str(head_pair[1])
		var htex: Texture2D = load(hp) if ResourceLoader.exists(hp) else null
		if htex == null and FileAccess.file_exists(hp):
			var himg := Image.load_from_file(
				ProjectSettings.globalize_path(hp))
			if himg:
				htex = ImageTexture.create_from_image(himg)
		if htex:
			textures_head[str(head_pair[0])] = htex
	for who_expr in ["joyo", "fufa"]:
		for expr_name in ["netral", "senang", "kaget", "kesal",
				"panik", "mikir", "pede", "lemas"]:
			var ep := "res://assets/bengkel_v40/%s-%s.png" \
				% [who_expr, expr_name]
			var etex: Texture2D = load(ep) \
				if ResourceLoader.exists(ep) else null
			if etex == null and FileAccess.file_exists(ep):
				var eimg := Image.load_from_file(
					ProjectSettings.globalize_path(ep))
				if eimg:
					etex = ImageTexture.create_from_image(eimg)
			if etex:
				textures_head["%s_%s" % [who_expr, expr_name]] = etex
	# Chibi monster v0.13: muat per kind + ukur konten alpha.
	for kind in CHIBI_MONSTER:
		var chp := "res://assets/sprites_chibi_monster/%s.png" \
				% CHIBI_MONSTER[kind]
		if ResourceLoader.exists(chp):
			var cht: Texture2D = load(chp)
			textures_chibi[kind] = cht
			var used := Rect2(Vector2.ZERO, cht.get_size())
			var chimg := cht.get_image()
			if chimg:
				var ur := chimg.get_used_rect()
				if ur.size.y > 0:
					used = Rect2(ur)
			chibi_used[kind] = used
	if ResourceLoader.exists("res://assets/sprites_chibi_karakter/wanita-desa.png"):
		textures_chibi["walker"] = load("res://assets/sprites_chibi_karakter/wanita-desa.png")
		chibi_used["walker"] = Rect2(Vector2.ZERO, textures_chibi["walker"].get_size())
	for pn in ["laras", "bram", "taji"]:
		var pp := "res://assets/karakter_hidup/chibi-party-%s-%s.png" % [{"laras":"healer","bram":"heavy","taji":"scout"}[pn], pn]
		if ResourceLoader.exists(pp):
			textures_chibi["party_" + pn] = load(pp)
	# Stage 21 laut kepulauan (2026-12-28): sprite renang + halangan.
	for n in ["heri_swim_0", "heri_swim_1", "jellyfish", "shark",
			"whirlpool", "reef"]:
		var sp := "res://assets/sea_v21/%s.png" % n
		if ResourceLoader.exists(sp):
			textures_sea[n] = load(sp)
	# Mount v0.13.22: badan mount 2 frame + Heri rider, layer terpisah.
	for n in ["kuda_0", "kuda_1", "serigala_0", "serigala_1", "heri_rider"]:
		var mp := "res://assets/mount_v22/%s.png" % n
		var mtex: Texture2D = load(mp) if ResourceLoader.exists(mp) else null
		if mtex == null and FileAccess.file_exists(mp):
			# Fallback preview/dev sebelum editor selesai import ctex;
			# di APK load() resmi yang dipakai.
			var mimg := Image.load_from_file(
				ProjectSettings.globalize_path(mp))
			if mimg:
				mtex = ImageTexture.create_from_image(mimg)
		if mtex:
			textures_mount[n] = mtex
	# Bingkai v0.13.23 aset Guren: slot persegi + kartu rarity.
	for n in ["slot_biasa", "slot_legend", "slot_besi", "slot_terkunci",
			"card_biasa", "card_langka", "card_legend", "istirahat_pohon"]:
		var fp := ("res://assets/rest_v23/%s.png" % n) if n == "istirahat_pohon" else ("res://assets/ui_frames_v23/%s.png" % n)
		var ftex: Texture2D = load(fp) if ResourceLoader.exists(fp) else null
		if ftex == null and FileAccess.file_exists(fp):
			var fimg := Image.load_from_file(ProjectSettings.globalize_path(fp))
			if fimg:
				ftex = ImageTexture.create_from_image(fimg)
		if ftex:
			textures_frames[n] = ftex
	# Tombol panjang v0.13.30 aset Guren: ungu/hijau/cokelat
	# 9-slice, teks tetap render game di atasnya.
	for n in ["btn_ungu", "btn_hijau", "btn_cokelat", "btn_point_ungu",
			"btn_point_cokelat", "btn_point_hijau", "btn_point_normal",
			"btn_point_hover", "btn_point_pressed", "btn_point_disabled",
			"btn_ungu_s", "btn_hijau_s", "btn_cokelat_s",
			"btn_point_ungu_s", "btn_point_cokelat_s", "btn_point_hijau_s",
			"btn_point_normal_s", "btn_point_hover_s",
			"btn_point_pressed_s", "btn_point_disabled_s"]:
		var bp := "res://assets/ui_buttons_v30/%s.png" % n
		var btex: Texture2D = load(bp) if ResourceLoader.exists(bp) else null
		if btex == null and FileAccess.file_exists(bp):
			var bimg := Image.load_from_file(ProjectSettings.globalize_path(bp))
			if bimg:
				btex = ImageTexture.create_from_image(bimg)
		if btex:
			textures_buttons[n] = btex
	# Ikon gear v0.13.31 aset Guren: mount/tas/sepatu/syal/skin/
	# aksesori tanpa kotak, dipasang di dalam bingkai slot kita.
	for n in ["mount", "tas", "sepatu", "syal", "skin", "aksesori"]:
		var gp2 := "res://assets/gear_icons_v31/%s.png" % n
		var gtex: Texture2D = load(gp2) if ResourceLoader.exists(gp2) else null
		if gtex == null and FileAccess.file_exists(gp2):
			var gimg := Image.load_from_file(ProjectSettings.globalize_path(gp2))
			if gimg:
				gtex = ImageTexture.create_from_image(gimg)
		if gtex:
			textures_gear[n] = gtex
	# Meja Serikat v0.13.29 aset Guren (barang di meja atas,
	# tas Heri di bawah; menggantikan tray ungu di profil).
	var gp := "res://assets/guild_v29/serikat_meja.jpg"
	texture_guild = load(gp) if ResourceLoader.exists(gp) else null
	if texture_guild == null and FileAccess.file_exists(gp):
		var gimg := Image.load_from_file(ProjectSettings.globalize_path(gp))
		if gimg:
			texture_guild = ImageTexture.create_from_image(gimg)
	# Ikon barang kiriman aset Guren: 1 kotak v0.13.25, 2 kotak
	# v0.13.26 (2+3 kotak); id lain otomatis ikut bila file tiba.
	for iid in shape_defs().keys():
		var ip := "res://assets/items/%s.png" % str(iid)
		var itex: Texture2D = load(ip) if ResourceLoader.exists(ip) else null
		if itex == null and FileAccess.file_exists(ip):
			var iimg := Image.load_from_file(ProjectSettings.globalize_path(ip))
			if iimg:
				itex = ImageTexture.create_from_image(iimg)
		if itex:
			textures_items[str(iid)] = itex
	# Sprite duduk istirahat: fallback sama sebelum import ctex.
	if textures_canon.get("heri_duduk") == null:
		var dp := "res://assets/sprites_v8_canon/heri_duduk.png"
		if FileAccess.file_exists(dp):
			var dimg := Image.load_from_file(ProjectSettings.globalize_path(dp))
			if dimg:
				textures_canon["heri_duduk"] = ImageTexture.create_from_image(dimg)
	# Ikon objektif HUD (paket -> bendera, palet teal-oranye-emas §1.8).
	for n in ["paket", "bendera"]:
		var op := "res://assets/ui_objective/%s.png" % n
		if ResourceLoader.exists(op):
			textures_objective[n] = load(op)
	# Adegan hasil v14: dunia nyata = adegan bapak/ibu + overlay paket
	# kardus; isekai = LAYER terpisah (koreksi Guren 2026-12-27, bukan
	# gambar utuh): bg guild + skeleton Heri/penerima + paket kain/kayu.
	for n in ["adegan-bapak", "adegan-ibu",
			"paket-rusak", "paket-agak-rusak", "paket-mulus"]:
		var rp := "res://assets/result_v14/%s.png" % n
		if ResourceLoader.exists(rp):
			textures_result[n] = load(rp)
	for n in ["bg-guild", "paket-isekai-rusak",
			"paket-isekai-agak-rusak", "paket-isekai-mulus"]:
		var lp := "res://assets/result_v14/layer-isekai/%s.png" % n
		if ResourceLoader.exists(lp):
			textures_result[n] = load(lp)
	if FileAccess.file_exists("res://assets/result_v14/manifest.json"):
		var mj: Variant = JSON.parse_string(FileAccess.get_file_as_string(
			"res://assets/result_v14/manifest.json"))
		if mj is Dictionary and mj.get("anchors", {}) is Dictionary:
			result_anchors = mj["anchors"]
	# CG cutscene intro v14 (36 panel full-bleed 720x1280; bangun/gerbang
	# versi kolor, CG hoodie lama tidak dimuat/diekspor).
	for n in ["cg-ch1-1-cek-label", "cg-ch1-2-serah-paket",
			"cg-ch1-3-motor-gang", "cg-ch1-4-rute-panjang",
			"cg-ch2-1-warung-tv", "cg-ch2-2-bisik-pengunjung",
			"cg-ch2-3-heri-menatap-tv", "cg-ch2-4-teh-ibu-warung",
			"cg-ch3-1-keponakan-menyambut", "cg-ch3-1b-cokelat-keponakan",
			"cg-ch3-2-makan-keluarga",
			"cg-ch3-3-kakak-mengingatkan", "cg-ch3-4-sofa-keluarga",
			"cg-ch4-1-kulkas-tengah-malam", "cg-ch4-2-scroll-berita",
			"cg-ch4-3-mengetik-sindiran", "cg-ch4-4-menguap-tidur",
			"cg-ch5-1-gerobak-asing", "cg-ch5-2-pedagang-bertanya",
			"cg-ch5-3-heri-curiga", "cg-ch5-4-menoleh-pulang",
			"cg-ch6-1-titik-merah-dada", "cg-ch6-2-laser-mainan",
			"cg-ch6-3-pertanyaan-anak", "cg-ch6-4-rasa-aman-palsu",
			"cg-ch7-1-laser-jendela-malam", "cg-ch7-2-laser-jidat-closeup",
			"cg-ch7-3-burung-beterbangan",
			"cg-isekai-kolor-1-bangun-hutan",
			"cg-isekai-kolor-2-papan-status-lv0",
			"cg-isekai-kolor-3-asap-desa-kejauhan",
			"cg-isekai-kolor-4-lari-ke-asap",
			"cg-gerbang-kolor-1-dicegat-penjaga",
			"cg-gerbang-kolor-2-selendang-wanita-desa",
			"cg-gerbang-kolor-3-reveal-pakaian-porter",
			"cg-gerbang-kolor-4-paket-pertama"]:
		var cgp := "res://assets/cutscene_cg_v14/%s.png" % n
		if ResourceLoader.exists(cgp):
			textures_cg[n] = load(cgp)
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
	for en in ["mountain", "mountain_reveal", "seal_smoke",
			"portal", "kingdom_0", "kingdom_1",
			"kingdom_2", "kingdom_3", "hero_0", "hero_1", "hero_2",
			"hero_3", "demon_0", "demon_1", "demon_2", "demon_3"]:
		var ep := "res://assets/ending_v11/%s.png" % en
		if ResourceLoader.exists(ep):
			textures_ending[en] = load(ep)
	if ResourceLoader.exists("res://assets/fonts/LiberationSerif-Bold.ttf"):
		font_serif = load("res://assets/fonts/LiberationSerif-Bold.ttf")
	# SFX lama yang belum ada padanannya di paket aganim.
	for n in ["horn", "upgrade", "engine", "shot", "throw", "boss_hit",
			"rock", "mountain"]:
		sounds[n] = load("res://assets/audio/%s.wav" % n)
	# Paket audio aganim v0.13.44 (CC0, sintesis original): 5 BGM +
	# 10 SFX Ogg. Nama event lama dipertahankan agar call site tidak
	# berubah; event baru: panel, stage_clear, delivery, near_miss.
	for pair in [["music_menu", "bgm/bgm_menu"],
			["music_isekai", "bgm/bgm_gameplay_isekai"],
			["music_boss", "bgm/bgm_boss"],
			["music_cutscene", "bgm/bgm_cutscene"],
			["music_earth", "bgm/bgm_earth"],
			["click", "sfx/sfx_ui_click"],
			["coin", "sfx/sfx_coin"],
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
		sounds[str(pair[0])] = load(
			"res://assets/audio_aganim/%s.ogg" % str(pair[1]))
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


func music_state_for(scr: String, world: String, midboss: bool,
		dialog: bool = false) -> String:
	# Peta state musik aganim v0.13.44 (murni, diuji smoke): dialog/
	# story/intro memakai BGM cutscene lembut, Bumi BGM earth,
	# isekai gameplay, mid-boss/boss tegang, sisanya menu.
	if dialog or scr in ["story", "intro"]:
		return "music_cutscene"
	if scr == "game":
		if midboss or world == "boss":
			return "music_boss"
		if world == "isekai":
			return "music_isekai"
		return "music_earth"
	return "music_menu"


func _refresh_music(delta: float) -> void:
	# Crossfade 1,2 dtk antar state; mute mematikan musik + SFX.
	if music_players.is_empty():
		return
	var want := music_state_for(screen, str(stage.get("world", "")),
		midboss_active, not dialog_lines.is_empty())
	if want != music_state:
		music_state = want
		music_active = 1 - music_active
		var next_p := music_players[music_active]
		if not music_streams.has(want):
			# BGM aganim Ogg loop utuh satu file (ekor membungkus
			# batas loop); cukup loop=true tanpa loop point.
			var stream: AudioStreamOggVorbis = sounds[want].duplicate()
			stream.loop = true
			music_streams[want] = stream
		next_p.stream = music_streams[want]
		next_p.volume_db = -60.0
		if not bool(data.get("muted", false)) and bool(cfg().get("music_on", true)):
			next_p.play()
		music_fade = 0.0
	music_fade = minf(music_fade + delta / 1.2, 1.0)
	# Saran paket aganim: bus Music -6 dB + per-track -6 (cutscene
	# -8) relatif RMS -17 dBFS; target dasar -12, cutscene -14.
	var target_db := (-14.0 if music_state == "music_cutscene" else -12.0) \
			+ linear_to_db(maxf(float(cfg().get("music_vol", 0.8)), 0.001))
	for i in music_players.size():
		var mp := music_players[i]
		if bool(data.get("muted", false)) \
				or not bool(cfg().get("music_on", true)):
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
	if bool(data.get("muted", false)) \
			or not bool(cfg().get("sfx_on", true)):
		return
	# Offset per-event saran manifest aganim (peak SFX dekat 0 dBFS).
	vol_db += float({"click": -4.0, "coin": -5.0, "crash": -1.0,
			"success": -2.0, "delivery": -2.0, "fail": -3.0,
			"swipe": -3.0, "portal": -3.0, "perfect": -4.0,
			"near_miss": -4.0, "panel": -6.0,
			"stage_clear": -2.0}.get(name, 0.0))
	vol_db += linear_to_db(maxf(float(cfg().get("sfx_vol", 1.0)), 0.001))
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


func mount_equipped() -> Dictionary:
	return MetaData.mount_by_id(str(data.get("mount_equipped", "none")))


func active_mount_id() -> String:
	# Mount tunggangan hanya di stage darat isekai/boss: tidak di
	# dunia nyata (motor), renang Stage 21, atau Stage 4 (Heri baru
	# bangun kolor, belum punya mount secara cerita).
	var mid := str(data.get("mount_equipped", "none"))
	if mid not in ["kuda", "serigala"]:
		return ""
	if str(stage.get("world", "")) not in ["isekai", "boss"]:
		return ""
	if _is_sea() or int(stage.get("id", 0)) == 4:
		return ""
	return mid


func shape_defs() -> Dictionary:
	if not _shape_cache.is_empty():
		return _shape_cache
	var f := FileAccess.open("res://data/package_shapes.json", FileAccess.READ)
	if f != null:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			for sh in parsed.get("shapes", []):
				_shape_cache[str(sh["id"])] = sh
	return _shape_cache


func shape_cells(shape_id: String, rot: int) -> Array:
	var out: Array = []
	var def: Dictionary = shape_defs().get(shape_id, {})
	for c in def.get("cells", []):
		var x := int(c[0]); var y := int(c[1])
		for i in rot % 4:
			var t := x; x = -y; y = t
		out.append(Vector2i(x, y))
	if out.is_empty():
		return out
	var minx := 99; var miny := 99
	for c in out:
		minx = mini(minx, c.x); miny = mini(miny, c.y)
	for i in out.size():
		out[i] = Vector2i(out[i].x - minx, out[i].y - miny)
	return out


func shape_bounds(shape_id: String, rot: int) -> Vector2i:
	var b := Vector2i(1, 1)
	for c in shape_cells(shape_id, rot):
		b.x = maxi(b.x, c.x + 1)
		b.y = maxi(b.y, c.y + 1)
	return b


func draw_shape_mini(shape_id: String, rot: int, rect: Rect2) -> int:
	# Mini polyomino tray/rotasi: bentuk terbaca sebelum dipilih,
	# warna sama dengan sel tas. Mengembalikan jumlah sel (smoke).
	var cells := shape_cells(shape_id, rot)
	if cells.is_empty():
		return 0
	var b := shape_bounds(shape_id, rot)
	var cs := minf(rect.size.x / float(b.x), rect.size.y / float(b.y))
	var ox := rect.position.x + (rect.size.x - cs * b.x) / 2.0
	var oy := rect.position.y + (rect.size.y - cs * b.y) / 2.0
	var col := Color.html(str(shape_defs().get(shape_id, {}).get("color", "#e8a33d")))
	for c in cells:
		var cell_panel := panel(Rect2(ox + c.x * cs + 1, oy + c.y * cs + 1,
			cs - 2, cs - 2), col, 4, 1.0, false)
		cell_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return cells.size()


func boss_dialog_lines(stage_id: int, phase: String) -> Array:
	# Wiring dialog locale boss5/10/15 (pre sebelum rute, post sesudah
	# first-clear). Pembicara bergantian NPC/Heri sesuai naskah.
	var npc: String = {5: "petani", 10: "penjaga_peta", 15: "pandai_besi"}.get(stage_id, "")
	if npc == "" or phase not in ["pre", "post"]:
		return []
	var count := 4 if phase == "pre" or stage_id == 15 else 3
	var out: Array = []
	for i in count:
		var who: String = npc if i % 2 == 0 else "heri"
		out.append({"speaker": "cutscene.speaker." + who, "portrait": who,
			"text": "cutscene.boss%d.%s%d" % [stage_id, phase, i + 1]})
	return out


func parade_dialog_lines() -> Array:
	# Beat VN parade Sang Penguasa (canon 2026-12-27): parade hanya
	# di kota besar, rakyat miskin tidak dilihat; jalan mulus + lampu
	# mana menyala di kota vs lubang + lampu rusak di desa.
	var spec := [["narasi", "line1"], ["heri", "line2"],
		["pedagang", "line3"], ["heri", "line4"], ["pedagang", "line5"]]
	var out: Array = []
	for pair in spec:
		out.append({"speaker": "cutscene.speaker." + str(pair[0]),
			"portrait": str(pair[0]),
			"text": "cutscene.parade." + str(pair[1])})
	return out


func ending_dialog_lines(phase: String) -> Array:
	# Dialog ending Stage 20 (Bagian D CUTSCENE-DIALOG-CHAPTER, LOCKED
	# TL-11): pre tiba di kastil, post = antar segel ke Velyn + reveal mimic.
	# Epilog PROPOSED TL-06 TIDAK dimainkan. Pembicara persis tabel D;
	# narasi tanpa portrait. Label "Raja Iblis" (bukan mimic) menjaga
	# anti-spoiler sampai reveal.
	var spec: Array = []
	if phase == "pre":
		spec = [["heri", "pre1"], ["raja_iblis", "pre2"], ["heri", "pre3"],
			["raja_iblis", "pre4"], ["heri", "pre5"]]
	elif phase == "post":
		spec = [["heri", "mid1"], ["putri", "mid2"], ["heri", "mid3"],
			["narasi", "mid4"], ["narasi", "reveal1"], ["putri", "reveal2"],
			["heri", "reveal3"], ["putri", "reveal4"], ["heri", "reveal5"],
			["putri", "reveal6"],
			["velyn", "reveal7"], ["heri", "reveal8"],
			["velyn", "reveal9"]]
	var out: Array = []
	for pair in spec:
		out.append({"speaker": "cutscene.speaker." + str(pair[0]),
			"portrait": "putri" if str(pair[0]) == "velyn" else str(pair[0]),
			"text": "cutscene.ending." + str(pair[1])})
	return out


# v0.13.36: cutscene teks Stage 1-20 data-driven. Pre Stage 1-4
# adalah panel intro existing (STAGE_INTRO_PRE) + T1; post-nya
# dialog overlay. Boss 5/10/15, parade 11 (post), ending 20
# mempertahankan kunci existing. Stage lain: kunci
# cutscene.stage<N>.pre<i>/post<i> di locale ID+EN.
const STAGE_INTRO_PRE := {1: "ch1_open", 2: "ch5_open", 3: "ch7",
	4: "isekai_gate"}
const STAGE_PRE_TRANSITION := {6: "t3", 11: "t4", 16: "t5", 17: "t6",
	20: "t7", 21: "t8"}
const STAGE_DIALOG_SPEC := {
	1: {"post": [["bu_sari", "post1"], ["heri", "post2"],
		["narasi", "post3"]]},
	2: {"post": [["pak_dedi", "post1"], ["narasi", "post2"],
		["heri", "post3"]]},
	3: {"post": [["mbak_rina", "post1"], ["heri", "post2"],
		["narasi", "post3"]]},
	4: {"post": [["kepala_desa", "post1"], ["heri", "post2"],
		["kepala_desa", "post3"]]},
	6: {"pre": [["tabib", "pre1"], ["heri", "pre2"], ["tabib", "pre3"],
			["heri", "pre4"]],
		"post": [["keluarga_pasien", "post1"], ["heri", "post2"],
			["keluarga_pasien", "post3"]]},
	7: {"pre": [["pengrajin", "pre1"], ["heri", "pre2"],
			["pengrajin", "pre3"], ["heri", "pre4"]],
		"post": [["pemesan", "post1"], ["heri", "post2"],
			["pemesan", "post3"]]},
	8: {"pre": [["nelayan", "pre1"], ["heri", "pre2"], ["nelayan", "pre3"],
			["heri", "pre4"]],
		"post": [["nelayan", "post1"], ["heri", "post2"],
			["nelayan", "post3"]]},
	9: {"pre": [["pedagang", "pre1"], ["heri", "pre2"],
			["pedagang", "pre3"], ["heri", "pre4"]],
		"post": [["pedagang", "post1"], ["heri", "post2"],
			["pedagang", "post3"]]},
	12: {"pre": [["penyihir_muda", "pre1"], ["heri", "pre2"],
			["penyihir_muda", "pre3"], ["laras", "pre4"]],
		"post": [["guru_menara", "post1"], ["laras", "post2"],
			["heri", "post3"]]},
	13: {"pre": [["pemburu", "pre1"], ["heri", "pre2"], ["pemburu", "pre3"],
			["heri", "pre4"]],
		"post": [["pemburu", "post1"], ["heri", "post2"],
			["pemburu", "post3"]]},
	14: {"pre": [["panitia_festival", "pre1"], ["bram", "pre2"],
			["taji", "pre3"], ["heri", "pre4"]],
		"post": [["panitia_festival", "post1"], ["pedagang", "post2"],
			["narasi", "post3"], ["heri", "post4"]]},
	16: {"pre": [["alkemis", "pre1"], ["heri", "pre2"], ["alkemis", "pre3"],
			["heri", "pre4"]],
		"post": [["perawat_danau", "post1"], ["heri", "post2"]]},
	17: {"pre": [["kapten_kapal", "pre1"], ["heri", "pre2"],
			["kapten_kapal", "pre3"], ["heri", "pre4"]],
		"post": [["kapten_kapal", "post1"], ["heri", "post2"],
			["kapten_kapal", "post3"]]},
	18: {"pre": [["penjaga_jembatan", "pre1"], ["heri", "pre2"],
			["penjaga_jembatan", "pre3"], ["heri", "pre4"]],
		"post": [["kepala_desa_seberang", "post1"], ["heri", "post2"],
			["kepala_desa_seberang", "post3"]]},
	19: {"pre": [["utusan", "pre1"], ["velyn", "pre2"], ["heri", "pre3"],
			["velyn", "pre4"]],
		"post": [["penjaga_gerbang_istana", "post1"], ["heri", "post2"],
			["penjaga_gerbang_istana", "post3"]]},
}


func _spec_lines(prefix: String, spec: Array) -> Array:
	var out: Array = []
	for pair in spec:
		var who := str(pair[0])
		out.append({"speaker": "cutscene.speaker." + who,
			"portrait": "putri" if who == "velyn" else who,
			"text": prefix + str(pair[1])})
	return out


# VN pendaftaran Serikat Pekerja (Stage 11 pre, v0.13.38):
# naskah Guren — Serikat menaungi pekerjaan non-combat (Porter,
# Pengangkut, Pengrajin, Pengumpul, Pekerja Gudang), Heri fokus
# Porter. Portrait Heri kiri / resepsionis kanan, pembicara
# terang lawan redup, satu pilihan jawaban Heri yang menyatu
# kembali. Pelajaran baca resi dipertahankan di sini (dulu
# kurir senior) karena jadi fondasi bukti sabotase Stage 15-16.
const SERIKAT_VN_SPEC := [
	["narasi", "pre1"], ["heri", "pre2"], ["resepsionis", "pre3"],
	["heri", "pre4"], ["resepsionis", "pre5"], ["heri", "choice"],
	["resepsionis", "pre6"], ["resepsionis", "pre7"],
	["heri", "pre8"], ["resepsionis", "pre9"], ["heri", "pre10"],
	["resepsionis", "pre11"], ["heri", "pre12"],
	["resepsionis", "pre13"], ["heri", "pre14"],
	["resepsionis", "pre15"], ["resepsionis", "pre16"],
	["heri", "pre17"], ["resepsionis", "pre18"], ["heri", "pre19"],
	["resepsionis", "pre20"], ["heri", "pre21"],
	["resepsionis", "pre22"], ["heri", "pre23"], ["narasi", "pre24"]]


# Scene bengkel kayu (canon Joyo-Fufa, v0.13.40): jembatan
# desa -> kota -> Serikat Pekerja. Fufa pendiam jawaban pendek,
# Pak Joyo muncul dari aktivitas harian, punchline kemiripan
# wajah (pilihan Jok/Mul/abaikan), lalu titipan ukiran ke
# pembeli kota + saran daftar Porter. Identitas rahasia Joyo/
# Fufa TIDAK diungkap di sini (reveal pertengahan cerita).
# Dialog kepala: portrait ekspresi crop panel kanan sheet di
# bingkai foto + chatbox/plat nama aset Guren.
const BENGKEL_SPEC := [
	["narasi", "netral", "pre1"], ["heri", "netral", "pre2"],
	["fufa", "netral", "pre3"], ["fufa", "netral", "pre4"],
	["heri", "netral", "pre5"], ["fufa", "netral", "pre6"],
	["heri", "netral", "pre7"], ["fufa", "netral", "pre8"],
	["heri", "netral", "pre9"], ["fufa", "netral", "pre10"],
	["heri", "netral", "pre11"], ["fufa", "netral", "pre12"],
	["heri", "netral", "pre13"], ["fufa", "netral", "pre14"],
	["heri", "netral", "pre15"], ["fufa", "netral", "pre16"],
	["pak_joyo", "senang", "pre17"], ["fufa", "senang", "pre18"],
	["pak_joyo", "senang", "pre19"], ["heri", "netral", "pre20"],
	["heri", "netral", "choice"], ["pak_joyo", "senang", "pre22"],
	["heri", "netral", "pre23"], ["pak_joyo", "mikir", "pre24"],
	["fufa", "netral", "pre25"], ["heri", "netral", "pre26"],
	["pak_joyo", "senang", "pre27"], ["heri", "netral", "pre28"]]


func bengkel_dialog_lines() -> Array:
	var out: Array = []
	for trio in BENGKEL_SPEC:
		var who := str(trio[0])
		var line := {"speaker": "cutscene.speaker." + who,
			"portrait": who, "expr": str(trio[1]), "head": true,
			"title": "cutscene.bengkel.title",
			"text": "cutscene.bengkel." + str(trio[2])}
		if str(trio[2]) == "choice":
			line["text"] = "cutscene.bengkel.pre21"
			line["choice"] = ["cutscene.bengkel.choice1",
				"cutscene.bengkel.choice2",
				"cutscene.bengkel.choice3"]
		out.append(line)
	return out


func serikat_vn_lines() -> Array:
	var out: Array = []
	for pair in SERIKAT_VN_SPEC:
		var who := str(pair[0])
		var line := {"speaker": "cutscene.speaker." + who,
			"portrait": who, "vn": true,
			"text": "cutscene.serikat." + str(pair[1])}
		if str(pair[1]) == "choice":
			line["choice"] = ["cutscene.serikat.choice1",
				"cutscene.serikat.choice2"]
		out.append(line)
	return out


func sabotage_dialog_lines() -> Array:
	# Interlude sabotase Stage 16 (post ramuan): sebab sandera
	# ditampilkan dulu (cause1-3), bukti kantong cap dibawa terus
	# sejak Stage 15, aturan+biaya teleport membawa orang eksplisit
	# (PROPOSED, belum dikunci canon besar — lihat TODO cutscene).
	var spec := [["narasi", "cause1"], ["wanita_desa", "cause2"],
		["narasi", "cause3"], ["heri", "pre1"],
		["kapten_pasukan", "pre2"], ["heri", "pre3"],
		["kapten_pasukan", "pre4"], ["wanita_desa", "pre5"],
		["anak_desa", "pre6"], ["heri", "pre7"],
		["kapten_pasukan", "pre8"], ["heri", "pre9"],
		["prajurit", "post1"], ["kapten_pasukan", "post2"],
		["heri", "post3"], ["heri", "post4"], ["heri", "teleport1"],
		["narasi", "post5"], ["narasi", "teleport2"],
		["wanita_desa", "post6"], ["heri", "post7"],
		["anak_desa", "post8"], ["heri", "post9"]]
	return _spec_lines("cutscene.sabotase.", spec)


func stage_dialog_lines(stage_id: int, phase: String) -> Array:
	if phase not in ["pre", "post"]:
		return []
	if stage_id in [5, 10, 15]:
		return boss_dialog_lines(stage_id, phase)
	if stage_id == 20:
		return ending_dialog_lines(phase)
	if stage_id == 11 and phase == "pre":
		return serikat_vn_lines()
	if stage_id == 11 and phase == "post":
		return parade_dialog_lines()
	var spec: Dictionary = STAGE_DIALOG_SPEC.get(stage_id, {})
	if not spec.has(phase):
		return []
	var out := _spec_lines("cutscene.stage%d." % stage_id, spec[phase])
	if stage_id == 16 and phase == "post":
		out.append_array(sabotage_dialog_lines())
	return out


func transition_dialog_lines(tid: String) -> Array:
	# Screen gelap teks saja (T2-T8; T1 segmen intro dark).
	return [{"speaker": "cutscene.speaker.narasi", "portrait": "narasi",
		"text": "cutscene.transition." + tid, "dark": true}]


func stage_pre_lines(stage_id: int) -> Array:
	var out: Array = []
	if stage_id == 11:
		# Jembatan canon: bengkel Joyo/Fufa (desa) -> T4 perjalanan
		# ke kota -> VN pendaftaran Serikat Pekerja.
		out.append_array(bengkel_dialog_lines())
		out.append_array(transition_dialog_lines("t4"))
		out.append_array(serikat_vn_lines())
		return out
	if STAGE_PRE_TRANSITION.has(stage_id):
		out.append_array(transition_dialog_lines(
			str(STAGE_PRE_TRANSITION[stage_id])))
	out.append_array(stage_dialog_lines(stage_id, "pre"))
	return out


func stage_post_lines(stage_id: int) -> Array:
	var out := stage_dialog_lines(stage_id, "post")
	if stage_id == 4:
		out.append_array(transition_dialog_lines("t2"))
	return out


func stage_dialog_title(stage_id: int, phase: String) -> String:
	if stage_id in [5, 10, 15]:
		return "cutscene.boss%d.title" % stage_id
	if stage_id == 20:
		return "cutscene.ending.title"
	if stage_id == 11:
		return "cutscene.stage11.title" if phase == "pre" \
			else "cutscene.parade.title"
	return "stage.%d.title" % stage_id


func stage_dialog_skip_key(stage_id: int, phase: String) -> String:
	if stage_id in [5, 10, 15]:
		return "cutscene.boss%d.summary_skip" % stage_id
	if stage_id == 20:
		return "cutscene.ending.summary_skip"
	if stage_id == 11 and phase == "post":
		return "cutscene.parade.summary_skip"
	if stage_id == 21:
		return "cutscene.transition.t8_summary"
	return "cutscene.stage%d.summary_skip" % stage_id


func cutscene_should_show(stage_id: int, phase: String,
		first_clear: bool, daily: bool) -> bool:
	# First-clear saja; replay + Order Harian tidak diganggu.
	if daily or not first_clear:
		return false
	var lines := stage_pre_lines(stage_id) if phase == "pre" \
		else stage_post_lines(stage_id)
	return not lines.is_empty()


func show_dialog_overlay(title_key: String, lines: Array, on_done: Callable,
		skip_key: String = "") -> void:
	if lines.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	dialog_title = title_key
	dialog_lines = lines
	dialog_step = 0
	dialog_on_done = on_done
	dialog_skip_key = skip_key
	dialog_choice = -1
	play_sound("panel")
	# VN full-screen: sprite gameplay (Heri lari di lane) tidak
	# boleh bocor di atas interior/kotak dialog (QC v0.13.38).
	_vn_hidden_layers.clear()
	for ln in lines:
		if bool((ln as Dictionary).get("vn", false)) \
				or bool((ln as Dictionary).get("head", false)):
			for layer in [sprite_layer, cutscene_layer, fx_layer]:
				if layer and layer.visible:
					_vn_hidden_layers.append(layer)
					layer.visible = false
			break
	paused = true
	_set_gameplay_controls_visible(false)
	_render_dialog_overlay()


func _set_gameplay_controls_visible(show: bool) -> void:
	# Modal dialog: kontrol gameplay disembunyikan + tombol dinonaktifkan
	# (bukan cuma visual), lalu dipulihkan persis state sebelumnya.
	# Input lajur/swipe sudah terblokir paused; tombol keyboard dijaga
	# di _unhandled_key_input. Node basi (dari layar hasil) dilewati.
	if show:
		for pair in _dialog_hidden:
			var n: Variant = pair[0]
			if is_instance_valid(n):
				(n as CanvasItem).visible = bool(pair[1])
				if n is BaseButton:
					(n as BaseButton).disabled = false
		_dialog_hidden.clear()
		return
	_dialog_hidden.clear()
	var nodes: Array = []
	nodes.append_array(hud_controls)
	for key in skill_buttons.keys():
		var b: Variant = skill_buttons[key]
		nodes.append(b)
		if is_instance_valid(b):
			for meta_key in ["icon_node", "glow_node"]:
				if (b as Control).has_meta(meta_key) \
						and (b as Control).get_meta(meta_key) != null:
					nodes.append((b as Control).get_meta(meta_key))
	for key in skill_labels.keys():
		nodes.append(skill_labels[key])
	if hud_prompt:
		nodes.append(hud_prompt)
		if hud_prompt.has_meta("bg"):
			nodes.append(hud_prompt.get_meta("bg"))
	if hud_toast:
		nodes.append(hud_toast)
	if hud_toast_bg:
		nodes.append(hud_toast_bg)
	var extra: Array = []
	for n in nodes:
		if is_instance_valid(n) and n is Control \
				and (n as Control).has_meta("ornate_nodes"):
			extra.append_array((n as Control).get_meta("ornate_nodes"))
	nodes.append_array(extra)
	for n in nodes:
		if is_instance_valid(n) and n is CanvasItem:
			_dialog_hidden.append([n, (n as CanvasItem).visible])
			(n as CanvasItem).visible = false
			if n is BaseButton:
				(n as BaseButton).disabled = true


func _render_dialog_overlay() -> void:
	for n in dialog_nodes:
		if is_instance_valid(n):
			# Lepas dulu agar nama node panel baru tidak bentrok
			# dengan node lama yang menunggu queue_free.
			if n.get_parent():
				n.get_parent().remove_child(n)
			n.queue_free()
	dialog_nodes.clear()
	var before := ui_layer.get_child_count()
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.03, 0.65)
	_place(dim, Rect2(-40, -40, W + 80, H + 80))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_layer.add_child(dim)
	var cur_line: Dictionary = dialog_lines[dialog_step]
	if bool(cur_line.get("dark", false)):
		# Transisi gelap: layar hitam penuh, teks krem di tengah,
		# tombol di tepi bawah (tidak menimpa teks).
		var black := ColorRect.new()
		black.name = "dark_transition_bg"
		black.color = Color(0.01, 0.01, 0.02, 1.0)
		black.position = -view_offset
		black.size = view_size
		black.mouse_filter = Control.MOUSE_FILTER_STOP
		ui_layer.add_child(black)
		label(L(dialog_title), Vector2(60, 120), Vector2(600, 44), 25,
			Color(0.85, 0.74, 0.52))
		var dark_lbl := label(L(str(cur_line["text"])),
			Vector2(64, 300), Vector2(592, 560), 30, C_CREAM,
			HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		dark_lbl.name = "dark_transition_text"
		_readable_text(dark_lbl, Color(0.96, 0.92, 0.82))
		label("%d/%d" % [dialog_step + 1, dialog_lines.size()],
			Vector2(540, 120), Vector2(120, 36), 22,
			Color(0.85, 0.74, 0.52))
		_anchor_begin(anchor_bottom_shift())
		button("Lewati", Rect2(64, 1130, 170, 62),
			_skip_dialog_overlay, C_BROWN, 24)
		button("Lanjut ▶", Rect2(430, 1130, 226, 62), _dialog_next,
			C_GREEN, 26)
		_anchor_end()
		_raise_overlay_children(before)
		for i in range(before, ui_layer.get_child_count()):
			dialog_nodes.append(ui_layer.get_child(i))
		return
	if bool(cur_line.get("vn", false)):
		_render_vn_overlay(cur_line, before)
		return
	if bool(cur_line.get("head", false)):
		_render_head_overlay(cur_line, before)
		return
	panel(Rect2(36, 170, 648, 400), C_PAPER, 22)
	label(L(dialog_title), Vector2(60, 190), Vector2(600, 40), 27, C_INK)
	var line: Dictionary = dialog_lines[dialog_step]
	# Portrait bust pembicara (crop tengah menghindari bingkai damask
	# tepi); narasi/pembicara tanpa aset tampil tanpa portrait.
	var bust: Texture2D = textures_dialog.get(str(line.get("portrait", "")), null)
	var text_x := 64.0
	var text_w := 592.0
	if bust:
		var at := AtlasTexture.new()
		at.atlas = bust
		var bs := bust.get_size()
		at.region = Rect2(bs.x * 0.14, bs.y * 0.05, bs.x * 0.72, bs.y * 0.72)
		var tr := TextureRect.new()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2.ZERO
		tr.texture = at
		_place(tr, Rect2(64, 246, 168, 168))
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(tr)
		text_x = 252.0
		text_w = 404.0
	label(L(str(line["speaker"])), Vector2(text_x, 246), Vector2(300, 36), 25, C_BROWN,
		HORIZONTAL_ALIGNMENT_LEFT)
	_readable_text(label(L(str(line["text"])), Vector2(text_x, 288),
		Vector2(text_w, 176), 27, C_INK,
		HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP),
		Color(0.34, 0.23, 0.14))
	label("%d/%d" % [dialog_step + 1, dialog_lines.size()],
		Vector2(540, 246), Vector2(120, 36), 22, C_BROWN)
	button("Lewati", Rect2(64, 484, 170, 62), _skip_dialog_overlay, C_BROWN, 24)
	button("Lanjut ▶", Rect2(430, 484, 226, 62), _dialog_next,
		C_GREEN, 26)
	_raise_overlay_children(before)
	for i in range(before, ui_layer.get_child_count()):
		dialog_nodes.append(ui_layer.get_child(i))


func _vn_portrait(name: String, rect: Rect2, active: bool,
		flip: bool = false, crop: Rect2 = Rect2(0, 0, 1, 1)) -> void:
	var tex: Texture2D = textures_vn.get(name, null)
	if tex == null:
		return
	var tr := TextureRect.new()
	tr.name = "vn_portrait_" + name
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Bust pusar-ke-atas (arahan Guren): crop region atas aset
	# full-body, bukan menampilkan kaki; bagian bawah bust
	# masuk ke belakang chatbox semi-transparan.
	var at := AtlasTexture.new()
	at.atlas = tex
	var ts := tex.get_size()
	at.region = Rect2(crop.position.x * ts.x, crop.position.y * ts.y,
		crop.size.x * ts.x, crop.size.y * ts.y)
	tr.texture = at
	# Resepsionis di sisi kanan di-mirror menghadap kiri ke Heri
	# (tangan terbuka + arah badan ke lawan bicara, bukan keluar
	# layar); Heri di kiri tidak di-mirror.
	tr.flip_h = flip
	# Pembicara terang penuh; lawan bicara redup keabu-abuan
	# agar mata pemain langsung tahu siapa yang bicara.
	tr.modulate = Color.WHITE if active \
		else Color(0.52, 0.52, 0.58, 0.92)
	_place(tr, rect)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(tr)


func _render_vn_overlay(line: Dictionary, before: int) -> void:
	# Visual novel Serikat: interior full-bleed, bust Heri kiri
	# + resepsionis kanan (mirror menghadap Heri) di belakang
	# chatbox semi-transparan bawah, nama pembicara di plat
	# atas kotak, pilihan jawaban sebagai kartu di tengah.
	var who := str(line.get("portrait", ""))
	var bg_tex: Texture2D = textures_vn.get("interior", null)
	if bg_tex:
		var bg := TextureRect.new()
		bg.name = "vn_serikat_bg"
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = bg_tex
		bg.position = -view_offset
		bg.size = view_size
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(bg)
	_anchor_begin(anchor_top_shift())
	pill_label(L(dialog_title), Rect2(36, 36, 500, 54), 21,
		C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	label("%d/%d" % [dialog_step + 1, dialog_lines.size()],
		Vector2(556, 44), Vector2(128, 40), 22, C_CREAM)
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	# Tap area = lanjut (kecuali panel pilihan: wajib memilih).
	var choices: Array = line.get("choice", [])
	if choices.is_empty():
		var tap := Button.new()
		_place(tap, Rect2(0, 110, W, 760))
		tap.mouse_filter = Control.MOUSE_FILTER_STOP
		for st in ["normal", "hover", "pressed", "focus"]:
			var tsb := StyleBoxFlat.new()
			tsb.bg_color = Color(0, 0, 0, 0)
			tap.add_theme_stylebox_override(st, tsb)
		tap.pressed.connect(_dialog_next)
		ui_layer.add_child(tap)
	# Bust besar pusar-ke-atas: dasar bust tenggelam di belakang
	# chatbox (y884), jadi yang terbaca di atas kotak hanya
	# kepala-dada-pinggang, bukan full-body berkaki.
	_vn_portrait("heri", Rect2(-12, 338, 388, 582), who == "heri",
		false, Rect2(0.10, 0.0, 0.84, 0.62))
	_vn_portrait("resepsionis", Rect2(244, 378, 466, 544),
		who == "resepsionis", true, Rect2(0.28, 0.0, 0.72, 0.58))
	if not choices.is_empty():
		for i in choices.size():
			var opt := i
			var ob := button(L(str(choices[i])),
				Rect2(80, 692 + i * 92, 560, 80),
				func() -> void: _dialog_pick_choice(opt),
				C_PURPLE if i == 0 else C_GREEN, 25)
			ob.name = "vn_choice_%d" % i
	# Kotak dialog bawah semi-transparan (arahan Guren) + plat
	# nama: dasar bust samar terlihat menembus kertas, teks
	# tetap di atasnya dan terbaca (alpha 0,80).
	var chatbox := panel(Rect2(28, 884, 664, 272),
		Color(C_PAPER.r, C_PAPER.g, C_PAPER.b, 0.80), 22)
	chatbox.name = "vn_chatbox"
	var speaker := L(str(line["speaker"]))
	var chip_w := clampf(speaker.length() * 15.0 + 56.0, 140.0, 360.0)
	pill_label(speaker, Rect2(52, 862, chip_w, 44), 22,
		Color(1.0, 0.82, 0.30))
	# Panel panjang (pelajaran resi ID/EN) font mengecil agar
	# 5 baris tidak menimpa tombol Lewati/Lanjut (QC v0.13.38).
	var vn_text := L(str(line["text"]))
	_readable_text(label(vn_text, Vector2(56, 918),
		Vector2(608, 162), 25 if vn_text.length() > 170 else 28, C_INK,
		HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP),
		Color(0.34, 0.23, 0.14))
	button("Lewati", Rect2(52, 1092, 150, 56),
		_skip_dialog_overlay, C_BROWN, 23)
	if choices.is_empty():
		button("Lanjut ▶", Rect2(478, 1092, 190, 56), _dialog_next,
			C_GREEN, 25)
	_anchor_end()
	_raise_overlay_children(before)
	for i in range(before, ui_layer.get_child_count()):
		dialog_nodes.append(ui_layer.get_child(i))



func _render_head_overlay(line: Dictionary, before: int) -> void:
	# Dialog kepala ekspresi (arahan Guren): bg scene tetap,
	# chatbox krem berbingkai emas semi-transparan di bawah,
	# portrait kepala pembicara (ekspresi per panel) di bingkai
	# foto kiri chatbox, plat nama fleur-de-lis per karakter,
	# segitiga lanjut. Narasi tanpa portrait, teks melebar.
	var who := str(line.get("portrait", ""))
	var bg_tex: Texture2D = textures_head.get("bengkel_bg", null)
	if bg_tex:
		var bg := TextureRect.new()
		bg.name = "head_bengkel_bg"
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture = bg_tex
		bg.position = -view_offset
		bg.size = view_size
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(bg)
	_anchor_begin(anchor_top_shift())
	var title_key := str(line.get("title", ""))
	pill_label(L(title_key) if title_key != "" else L(dialog_title),
		Rect2(36, 36, 500, 54), 21, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	label("%d/%d" % [dialog_step + 1, dialog_lines.size()],
		Vector2(556, 44), Vector2(128, 40), 22, C_CREAM)
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	var choices: Array = line.get("choice", [])
	if choices.is_empty():
		var tap := Button.new()
		_place(tap, Rect2(0, 110, W, 760))
		tap.mouse_filter = Control.MOUSE_FILTER_STOP
		for st in ["normal", "hover", "pressed", "focus"]:
			var tsb := StyleBoxFlat.new()
			tsb.bg_color = Color(0, 0, 0, 0)
			tap.add_theme_stylebox_override(st, tsb)
		tap.pressed.connect(_dialog_next)
		ui_layer.add_child(tap)
	if not choices.is_empty():
		for i in choices.size():
			var opt := i
			var ob := button(L(str(choices[i])),
				Rect2(110, 612 + i * 88, 500, 76),
				func() -> void: _dialog_pick_choice(opt),
				[C_PURPLE, C_GREEN, C_BROWN][i % 3], 25)
			ob.name = "head_choice_%d" % i
	# Chatbox aset Guren 9-slice agar ornamen sudut tidak gepeng.
	var chat_tex: Texture2D = textures_head.get("chatbox", null)
	if chat_tex:
		var chatbox := NinePatchRect.new()
		chatbox.name = "head_chatbox"
		chatbox.texture = chat_tex
		chatbox.patch_margin_left = 48
		chatbox.patch_margin_right = 48
		chatbox.patch_margin_top = 36
		chatbox.patch_margin_bottom = 36
		chatbox.modulate = Color(1, 1, 1, 0.94)
		_place(chatbox, Rect2(28, 884, 664, 272))
		chatbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(chatbox)
	else:
		panel(Rect2(28, 884, 664, 272),
			Color(C_PAPER.r, C_PAPER.g, C_PAPER.b, 0.94), 22)
	# Portrait kepala ekspresi + bingkai foto emas.
	var expr := str(line.get("expr", "netral"))
	var face_key := ""
	if who == "heri":
		face_key = "heri_netral"
	elif who == "fufa":
		face_key = "fufa_" + expr
	elif who == "pak_joyo":
		face_key = "joyo_" + expr
	var face_tex: Texture2D = textures_head.get(face_key, null)
	var text_x := 64.0
	var text_w := 592.0
	if face_tex:
		var face := TextureRect.new()
		face.name = "head_portrait_" + who
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		face.texture = face_tex
		_place(face, Rect2(62, 936, 140, 140))
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(face)
		var frame_tex: Texture2D = textures_head.get("bingkai_foto", null)
		if frame_tex:
			var frame := TextureRect.new()
			frame.name = "head_frame"
			frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			frame.stretch_mode = TextureRect.STRETCH_SCALE
			frame.texture = frame_tex
			_place(frame, Rect2(52, 926, 160, 160))
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui_layer.add_child(frame)
		text_x = 240.0
		text_w = 416.0
	# Plat nama per karakter (ungu narasi, hijau Heri, biru Fufa,
	# cokelat Pak Joyo); teks nama digeser melewati fleur-de-lis.
	var plat_key: String = {"heri": "plat_hijau", "fufa": "plat_biru",
		"pak_joyo": "plat_cokelat"}.get(who, "plat_ungu")
	var plat_tex: Texture2D = textures_head.get(plat_key, null)
	var speaker := L(str(line["speaker"]))
	var plat_w := clampf(speaker.length() * 15.0 + 110.0, 220.0, 380.0)
	if plat_tex:
		var plat := TextureRect.new()
		plat.name = "head_nameplate"
		plat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		plat.stretch_mode = TextureRect.STRETCH_SCALE
		plat.texture = plat_tex
		_place(plat, Rect2(text_x - 8, 896, plat_w, 52))
		plat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(plat)
		label(speaker, Vector2(text_x + 52, 906),
			Vector2(plat_w - 64, 34), 23, C_CREAM,
			HORIZONTAL_ALIGNMENT_LEFT)
	else:
		pill_label(speaker, Rect2(text_x, 896, plat_w, 44), 22,
			Color(1.0, 0.82, 0.30))
	var head_text := L(str(line["text"]))
	_readable_text(label(head_text, Vector2(text_x, 958),
		Vector2(text_w, 126), 24 if head_text.length() > 120 else 27,
		C_INK, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP),
		Color(0.34, 0.23, 0.14))
	var tri_tex: Texture2D = textures_head.get("segitiga", null)
	if tri_tex and choices.is_empty():
		var tri := TextureRect.new()
		tri.name = "head_next_triangle"
		tri.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tri.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tri.texture = tri_tex
		_place(tri, Rect2(640, 1046, 34, 26))
		tri.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(tri)
	button("Lewati", Rect2(240, 1092, 150, 56),
		_skip_dialog_overlay, C_BROWN, 23)
	if choices.is_empty():
		button("Lanjut ▶", Rect2(478, 1092, 190, 56), _dialog_next,
			C_GREEN, 25)
	_anchor_end()
	_raise_overlay_children(before)
	for i in range(before, ui_layer.get_child_count()):
		dialog_nodes.append(ui_layer.get_child(i))


func _dialog_pick_choice(opt: int) -> void:
	dialog_choice = opt
	_dialog_next()


func _dialog_next() -> void:
	dialog_step += 1
	if dialog_step >= dialog_lines.size():
		_finish_dialog_overlay()
	else:
		_render_dialog_overlay()


func _skip_dialog_overlay() -> void:
	# Lewati menampilkan ringkasan aman summary_skip (anti-spoiler
	# TL-11), bukan summary; tekan Lewati/Lanjut lagi untuk menutup.
	if dialog_skip_key != "":
		var key := dialog_skip_key
		dialog_skip_key = ""
		var cur_skip: Dictionary = dialog_lines[dialog_step] \
			if dialog_step < dialog_lines.size() else {}
		dialog_lines = [{"speaker": "cutscene.speaker.narasi",
			"portrait": "narasi", "expr": "netral", "text": key,
			"vn": bool(cur_skip.get("vn", false)),
			"head": bool(cur_skip.get("head", false)),
			"title": str(cur_skip.get("title", ""))}]
		dialog_step = 0
		_render_dialog_overlay()
		return
	_finish_dialog_overlay()


func _finish_dialog_overlay() -> void:
	for n in dialog_nodes:
		if is_instance_valid(n):
			n.queue_free()
	dialog_nodes.clear()
	dialog_lines = []
	dialog_skip_key = ""
	for layer in _vn_hidden_layers:
		if is_instance_valid(layer):
			layer.visible = true
	_vn_hidden_layers.clear()
	paused = false
	_set_gameplay_controls_visible(true)
	var cb := dialog_on_done
	dialog_on_done = Callable()
	if cb.is_valid():
		cb.call()


func inv_cols() -> int:
	return INV_COLS


func inv_rows() -> int:
	return INV_ROWS


func inv_cell_unlocked(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= INV_COLS or y >= INV_ROWS:
		return false
	var lv := clampi(upgrade_level("tas"), 0, 4)
	if lv >= 4:
		return true
	# Rect terbuka per level [x0,y0,x1,y1], selalu berpusat tengah.
	var rects := [[2, 1, 5, 3], [1, 1, 6, 3], [1, 0, 6, 4], [0, 0, 7, 4]]
	var r: Array = rects[lv]
	if x < int(r[0]) or y < int(r[1]) or x > int(r[2]) or y > int(r[3]):
		return false
	# Lv.3: semua terbuka kecuali 4 sudut, sudut dibuka Lv.4.
	if lv == 3 and (x == 0 or x == INV_COLS - 1) and (y == 0 or y == INV_ROWS - 1):
		return false
	return true


func inv_unlocked_count() -> int:
	var n := 0
	for yy in INV_ROWS:
		for xx in INV_COLS:
			if inv_cell_unlocked(xx, yy):
				n += 1
	return n


# Migrasi save lama: barang yang kini di sel terkunci / di luar
# grid 8x5 / tumpang tindih dikembalikan ke tray, tidak hilang.
func inv_normalize_placed() -> bool:
	var placed: Array = data.get("inventory_placed", [])
	var tray: Array = data.get("inventory_tray", [])
	var kept: Array = []
	var occ := {}
	var changed := false
	for it in placed:
		var sid := str(it.get("shape", ""))
		var cells := shape_cells(sid, int(it.get("rot", 0)))
		var ok := not cells.is_empty()
		for c in cells:
			var cell := Vector2i(int(it.get("x", 0)) + c.x, int(it.get("y", 0)) + c.y)
			if not inv_cell_unlocked(cell.x, cell.y) or occ.has(cell):
				ok = false
		if ok:
			for c in cells:
				occ[Vector2i(int(it.get("x", 0)) + c.x, int(it.get("y", 0)) + c.y)] = sid
			kept.append(it)
		else:
			tray.append(sid)
			changed = true
	if changed:
		data["inventory_placed"] = kept
		data["inventory_tray"] = tray
	return changed


func inv_occupied() -> Dictionary:
	var occ := {}
	for it in data.get("inventory_placed", []):
		for c in shape_cells(str(it["shape"]), int(it["rot"])):
			occ[Vector2i(int(it["x"]) + c.x, int(it["y"]) + c.y)] = str(it["shape"])
	return occ


func inv_can_place(shape_id: String, x: int, y: int, rot: int) -> bool:
	var cells := shape_cells(shape_id, rot)
	if cells.is_empty():
		return false
	var occ := inv_occupied()
	for c in cells:
		var cell := Vector2i(x + c.x, y + c.y)
		if not inv_cell_unlocked(cell.x, cell.y):
			return false
		if occ.has(cell):
			return false
	return true


func inv_place_selected(x: int, y: int) -> bool:
	var tray: Array = data.get("inventory_tray", [])
	if inv_selected < 0 or inv_selected >= tray.size():
		return false
	var shape_id := str(tray[inv_selected])
	if not inv_can_place(shape_id, x, y, inv_rot):
		return false
	var placed: Array = data.get("inventory_placed", [])
	placed.append({"shape": shape_id, "x": x, "y": y, "rot": inv_rot})
	data["inventory_placed"] = placed
	tray.remove_at(inv_selected)
	data["inventory_tray"] = tray
	inv_selected = -1
	save_game()
	return true


func inv_remove_at(x: int, y: int) -> bool:
	var placed: Array = data.get("inventory_placed", [])
	for i in placed.size():
		var it: Dictionary = placed[i]
		for c in shape_cells(str(it["shape"]), int(it["rot"])):
			if int(it["x"]) + c.x == x and int(it["y"]) + c.y == y:
				var tray: Array = data.get("inventory_tray", [])
				tray.append(str(it["shape"]))
				data["inventory_tray"] = tray
				placed.remove_at(i)
				data["inventory_placed"] = placed
				save_game()
				return true
	return false


func inv_coin_bonus_pct() -> int:
	# +2% per barang terpasang, barang premium (telur naga 3x3)
	# +10% ekstra bayaran tinggi; total cap 30%.
	var pct := float(data.get("inventory_placed", []).size()) * 2.0
	for it in data.get("inventory_placed", []):
		if bool(shape_defs().get(str(it.get("shape", "")), {}).get("premium", false)):
			pct += 10.0
	return int(minf(pct, 30.0))


func total_weight_kg() -> int:
	var total := 0
	for it in data.get("inventory_placed", []):
		total += int(shape_defs().get(str(it["shape"]), {}).get("weight_kg", 0))
	return total


func comfort_weight_kg() -> int:
	return 10 + upgrade_level("tas") * 5 + int(float(mount_equipped().get("run_stamina_bonus", 0)) / 4.0)


func weight_speed_factor() -> float:
	var over := maxi(total_weight_kg() - comfort_weight_kg(), 0)
	return clampf(1.0 - float(over) * 0.015, 0.75, 1.0)


func weight_drain_factor() -> float:
	var over := maxi(total_weight_kg() - comfort_weight_kg(), 0)
	return clampf(1.0 + float(over) * 0.06, 1.0, 1.8)


func max_run_stamina() -> float:
	return 100.0 + float(mount_equipped().get("run_stamina_bonus", 0))


func run_mode_factor() -> float:
	# Hierarki kecepatan (balance Guren): jalan 0,50x < lari 0,92x
	# < kuda 1,18x < serigala 1,28x. Tunggangan terasa lebih cepat
	# dari lari kaki; gerobak hanya membantu mode jalan.
	if str(stage.get("world", "")) == "real":
		return 1.15 * weight_speed_factor()  # motor kota
	var mount_factor := float(mount_equipped().get("speed_factor", 0.0)) \
		if active_mount_id() != "" else 0.0
	if mount_factor > 0.0:
		return mount_factor * weight_speed_factor()
	if run_mode:
		return 0.92 * weight_speed_factor()
	return (0.50 + float(mount_equipped().get("walk_speed_bonus", 0.0))) * weight_speed_factor()


func show_rest() -> void:
	# Cutscene istirahat v0.13.23 (feedback Guren): pohon besar
	# tinggi menaungi, Heri benar-benar duduk bersandar batang
	# (sprite heri_duduk), paket di tanah sampingnya, satu tombol
	# rapi di tengah; kontrol gameplay disembunyikan selama modal.
	if screen != "game" or finished or str(stage.get("world", "")) != "isekai" \
			or float(mount_equipped().get("speed_factor", 0.0)) > 0.0:
		return
	paused = true
	var was_full := run_stamina >= max_run_stamina() - 0.5
	if not was_full:
		time_left = maxf(time_left - 8.0, 1.0)
	run_stamina = max_run_stamina()
	run_mode = true
	data["rest_seen"] = true
	save_game()
	_set_gameplay_controls_visible(false)
	if player_node and is_instance_valid(player_node):
		player_node.visible = false
	var rest_nodes: Array = []
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.08, 0.05, 0.97)
	dim.position = -view_offset
	dim.size = view_size
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_layer.add_child(dim)
	rest_nodes.append(dim)
	rest_nodes.append(label(L("rest.title"), Vector2(60, 64), Vector2(600, 60), 42, C_CREAM))
	# Aset Guren: Heri duduk bawah pohon tinggi minum (green screen
	# dihapus). Satu gambar cutscene, button di bawah tidak menutupi.
	if textures_frames.has("istirahat_pohon"):
		var scene_tex := TextureRect.new()
		scene_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		scene_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		scene_tex.custom_minimum_size = Vector2.ZERO
		scene_tex.texture = textures_frames["istirahat_pohon"]
		_place(scene_tex, Rect2(30, 132, 660, 640))
		scene_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(scene_tex)
		rest_nodes.append(scene_tex)
	rest_nodes.append(label("Z z z", Vector2(540, 360), Vector2(150, 50), 36, C_CREAM))
	rest_nodes.append(label("Heri duduk, minum, napas dulu.\nStamina lari pulih penuh." +
		("" if was_full else "\nBiaya: 8 detik jadwal antar."),
		Vector2(60, 792), Vector2(600, 104), 27, C_CREAM))
	var close_rest := func() -> void:
		paused = false
		for n in rest_nodes:
			if is_instance_valid(n):
				n.queue_free()
		if player_node and is_instance_valid(player_node):
			player_node.visible = true
		_set_gameplay_controls_visible(true)
		_update_hud()
	# Satu tombol tengah, tanpa frame ornate ganda.
	var btn := button(L("rest.continue"), Rect2(180, 916, 360, 84),
		close_rest, C_GREEN, 32, false, false)
	rest_nodes.append(btn)
	rest_nodes.append(label("(ketuk tombol untuk skip)", Vector2(160, 1014), Vector2(400, 34), 19, Color(1, 1, 1, 0.75)))

func toggle_run_mode() -> void:
	if str(stage.get("world", "")) != "isekai" \
			or float(mount_equipped().get("speed_factor", 0.0)) > 0.0:
		return
	if not run_mode and run_stamina < 20.0:
		toast("Stamina lari belum cukup — jalan dulu sebentar.")
		return
	run_mode = not run_mode
	_update_hud()


func buy_mount(id: String) -> bool:
	var m := MetaData.mount_by_id(id)
	var owned: Array = data.get("mount_owned", [])
	if id in owned:
		data["mount_equipped"] = id
		save_game()
		return true
	if int(data.get("coins", 0)) < int(m.get("cost", 0)):
		return false
	data["coins"] = int(data["coins"]) - int(m["cost"])
	owned.append(id)
	data["mount_owned"] = owned
	data["mount_equipped"] = id
	save_game()
	play_sound("upgrade")
	return true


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
	# Naik mount: sprite dikecilkan, hitbox ikut lebih ramping agar
	# adil di lane (feedback Guren mount kuda terlalu besar).
	if active_mount_id() != "":
		return 56.0 if has_skill_node("badan_licin") else 64.0
	return 74.0 if has_skill_node("badan_licin") else 86.0


func danger_start_px() -> float:
	# Zona bahaya perfect dodge mulai sekian px di depan Heri.
	return 190.0 if has_skill_node("insting_kurir") else 150.0


func overweight_penalty() -> bool:
	# bahu_baja menghapus penalti kelebihan beban sepenuhnya.
	return int(stage.get("weight", 0)) > capacity() \
		and str(stage.get("world", "")) == "isekai" \
		and not has_skill_node("bahu_baja")


# ------------------------------------------------- viewport / safe-area

static func compute_view_offset(vs: Vector2) -> Vector2:
	# Geser area desain 720x1280 ke tengah viewport logis nyata.
	# 720x1280 (16:9) -> (0,0); 720x1600 (20:9) -> (0,160);
	# lebih lebar dari desain -> offset x saja. Tidak pernah negatif
	# (expand tidak pernah mengecilkan viewport di bawah desain).
	return Vector2(maxf((vs.x - W) * 0.5, 0.0),
		maxf((vs.y - H) * 0.5, 0.0))


func _full_rect() -> Rect2:
	# Rect layar penuh dalam koordinat desain (untuk background/dim
	# yang harus menutup strip ekstra di luar area 720x1280).
	return Rect2(-view_offset, view_size)


func _refresh_view() -> void:
	view_size = get_viewport_rect().size
	view_offset = compute_view_offset(view_size)
	for layer in [sprite_layer, cutscene_layer, fx_layer]:
		if layer:
			layer.position = view_offset
	if ui_layer:
		ui_layer.position = view_offset
	queue_redraw()


func _on_viewport_size_changed() -> void:
	# Layer digeser seketika; posisi anak (koordinat desain) tidak
	# berubah. Margin safe-area dihitung ulang untuk layar berikut
	# (clear_screen juga me-refresh); HUD yang sudah terpasang tetap
	# di dalam layar karena area desain selalu terpusat utuh.
	_refresh_view()
	_refresh_safe_area()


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
	# Safe area dalam koordinat layar; margin = selisih terhadap jendela,
	# diskala ke viewport logis nyata (expand: bisa 720x1600).
	# Desktop/Xvfb: safe area >= jendela -> semua margin 0 (fallback aman).
	# Android fullscreen: posisi jendela (0,0), margin notch/gesture nyata.
	var sx := view_size.x / float(win.x)
	var sy := view_size.y / float(win.y)
	# Cap mentah 160 (bukan 96): notch+status bar HP 16:9 bisa
	# melewati 96px desain; cap hanya menolak nilai mustahil.
	var raw := Vector4(
		clampf(float(safe.position.x - win_pos.x) * sx, 0.0, 96.0),
		clampf(float(safe.position.y - win_pos.y) * sy, 0.0, 160.0),
		clampf(float(win_pos.x + win.x - safe.position.x - safe.size.x) * sx, 0.0, 96.0),
		clampf(float(win_pos.y + win.y - safe.position.y - safe.size.y) * sy, 0.0, 160.0))
	safe_raw_l = raw.x
	safe_raw_t = raw.y
	safe_raw_r = raw.z
	safe_raw_b = raw.w
	# Strip ekstra hasil pemusatan area desain sudah memberi jarak dari
	# tepi fisik; margin yang masih dibutuhkan tinggal sisanya, supaya
	# HUD tidak terkompresi dua kali di HP 20:9 (offset 160 > notch).
	return Vector4(
		clampf(raw.x - view_offset.x, 0.0, 96.0),
		clampf(raw.y - view_offset.y, 0.0, 160.0),
		clampf(raw.z - view_offset.x, 0.0, 96.0),
		clampf(raw.w - view_offset.y, 0.0, 160.0))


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
	ctrl.custom_minimum_size = Vector2.ZERO
	if ui_anchored:
		# Grup anchor tepi: geser utuh ke tepi viewport aman, ukuran
		# desain dipertahankan (tanpa kompresi safe-area dobel).
		ctrl.position = rect.position + Vector2(0.0, ui_anchor_shift_y)
		ctrl.size = rect.size
		return
	var r := _safe_map_rect(rect)
	ctrl.position = r.position
	ctrl.size = r.size


# --- anchor tepi viewport aman (v0.13.3) ---
# Elemen didesain di koordinat 720x1280; di viewport lebih tinggi
# strip ekstra view_offset.y membuat elemen tepi melayang. Grup atas
# digeser -offset+margin mentah (menempel tepi atas aman), grup
# bawah +offset-margin mentah. Di 16:9 tanpa notch geseran 0 =
# layout lama persis. Pemakaian: _anchor_begin(shift) ... bangun
# grup ... _anchor_end(). Sprite2D/Polygon2D di grup yang sama
# harus menambah shift manual (bukan Control, tidak lewat _place).
func anchor_top_shift() -> float:
	return -view_offset.y + safe_raw_t


func anchor_bottom_shift() -> float:
	return view_offset.y - safe_raw_b


func anchor_mid_shift(frac: float) -> float:
	# Distribusi vertikal parsial: frac -1 = tepi atas, +1 = bawah,
	# 0 = tetap terpusat desain. Untuk grup tengah layar konten.
	return view_offset.y * clampf(frac, -1.0, 1.0)


func anchor_dist_shift(center_y: float) -> float:
	# Distribusi proporsional posisi desain: elemen atas naik ke
	# tepi atas aman, elemen bawah turun ke tepi bawah aman, tengah
	# tetap. Menghilangkan strip mati tanpa mengubah layout 16:9.
	var frac := clampf(center_y / H * 2.0 - 1.0, -1.0, 1.0)
	var shift := view_offset.y * frac
	if center_y < 220.0:
		shift += safe_raw_t
	elif center_y > H - 220.0:
		shift -= safe_raw_b
	return shift


func _anchor_begin(shift: float) -> void:
	ui_anchored = true
	ui_anchor_shift_y = shift


func _anchor_end() -> void:
	ui_anchored = false
	ui_anchor_shift_y = 0.0


func _ui_font_scale() -> float:
	# Font ikut skala kompresi safe-area: rect menyusut proporsional
	# tetapi font lama tetap -> teks tembus panel di notch besar.
	if ui_anchored:
		return 1.0
	var kx := (W - safe_l - safe_r) / W
	var ky := (H - safe_t - safe_b) / H
	return clampf(minf(kx, ky), 0.70, 1.0)


func _fit_font_size(text: String, font_size: int, avail_w: float,
		avail_h: float = 0.0) -> int:
	# Fit-to-width: kecilkan font secukupnya agar baris terpanjang
	# muat lebar tersedia (teks EN/nama panjang tidak tembus tombol).
	# Teks yang memang dimaksudkan wrap (baris >> lebar) dibiarkan.
	if text == "" or avail_w <= 0.0:
		return font_size
	var font: Font = font_serif if _medieval_font_ok(text, font_size) \
		else get_theme_default_font()
	var widest := 0.0
	for line in text.split("\n"):
		widest = maxf(widest, font.get_string_size(line,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	if widest <= avail_w or widest > avail_w * 1.7:
		return font_size
	var fitted := int(floor(float(font_size) * avail_w / widest))
	if avail_h > 0.0:
		var lines := text.count("\n") + 1
		fitted = mini(fitted,
			int(floor(avail_h / (float(lines) * 1.25))))
	return maxi(fitted, 12)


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


func _chibi_ok(kind: String) -> bool:
	return textures_chibi.has(kind) and chibi_used.has(kind)


func _chibi_scale(kind: String, chart_kind: String = "") -> float:
	# Skala agar tinggi konten alpha tampil = display_h chart_kind
	# (default kind sendiri; arena slime memakai chart "slime").
	var ck := chart_kind if chart_kind != "" else kind
	return display_h(ck) / maxf((chibi_used[kind] as Rect2).size.y, 1.0)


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


func _is_sea() -> bool:
	return str(stage.get("terrain", "")) == "sea"


func make_rig(kind: String, pos: Vector2, scale_v: float,
		face_front: bool = false) -> Dictionary:
	if kind == "heri_mount" and textures_mount.has("heri_rider"):
		# Layer terpisah digabung runtime (aturan Guren): bayangan +
		# badan mount 2 frame trot + Heri rider + paket di saddlebag.
		# Bukan satu gambar utuh Heri+kuda.
		var mid := active_mount_id()
		if mid == "":
			mid = "kuda"
		var root_m := Node2D.new()
		root_m.position = pos
		sprite_layer.add_child(root_m)
		var shadow := Polygon2D.new()
		var spts := PackedVector2Array()
		for i in 28:
			var ang := TAU * float(i) / 28.0
			spts.append(Vector2(cos(ang) * 50.0, sin(ang) * 14.0))
		shadow.polygon = spts
		shadow.color = Color(0, 0, 0, 0.28)
		shadow.position = Vector2(0, 118)
		root_m.add_child(shadow)
		var mount_h := 248.0 if mid == "kuda" else 232.0  # dikecilkan: hitbox adil di lane (Guren)
		var mount_s := Sprite2D.new()
		mount_s.texture = textures_mount["%s_0" % mid]
		mount_s.scale = Vector2.ONE * (mount_h
			/ float(mount_s.texture.get_height()))
		mount_s.position = Vector2(0, -mount_h / 2.0 + 118.0)
		root_m.add_child(mount_s)
		var rider := Sprite2D.new()
		rider.texture = textures_mount["heri_rider"]
		var rider_h := 142.0
		rider.scale = Vector2.ONE * (rider_h
			/ float(rider.texture.get_height()))
		# Pelana di ~42% tinggi mount dari atas; pantat rider ~62%
		# tinggi rider: rider_top = mount_top + 0,42*mount_h - 0,62*rider_h.
		var rider_y := (118.0 - mount_h) + mount_h * 0.42 \
			- rider_h * 0.62 + rider_h / 2.0
		rider.position = Vector2(0, rider_y)
		rider.set_meta("base_y", rider_y)
		root_m.add_child(rider)
		var pkg_m := Sprite2D.new()
		pkg_m.texture = textures_result.get("paket-isekai-mulus", null)
		if pkg_m.texture:
			pkg_m.scale = Vector2.ONE * (46.0
				/ float(pkg_m.texture.get_height()))
		pkg_m.position = Vector2(36, -14)
		pkg_m.set_meta("base_y", -14.0)
		root_m.add_child(pkg_m)
		return {"root": root_m,
			"parts": {"body": rider, "mount": mount_s,
				"package": pkg_m, "shadow": shadow},
			"kind": kind, "tex": {"body": "heri_rider"},
			"base_scale": 1.0, "base_pos": pos,
			"phase_off": randf() * TAU, "mount": true,
			"mount_id": mid}
	if kind == "heri_swim" and textures_sea.has("heri_swim_0"):
		# Renang Stage 21, layer terpisah: riak air (bawah) + Heri
		# kayuh 2 frame mirror + paket di pelampung (atas, tidak
		# tenggelam). Bukan satu gambar utuh.
		var root_s := Node2D.new()
		root_s.position = pos
		sprite_layer.add_child(root_s)
		# Riak/wake memanjang vertikal di belakang badan (bawah),
		# mengikuti arah renang ke atas layar.
		var ripple := Polygon2D.new()
		var rpts := PackedVector2Array()
		for i in 36:
			var ang := TAU * float(i) / 36.0
			rpts.append(Vector2(cos(ang) * 72.0, sin(ang) * 108.0))
		ripple.polygon = rpts
		ripple.color = Color(0.75, 0.97, 1.0, 0.26)
		ripple.position = Vector2(0, 92)
		root_s.add_child(ripple)
		var body_s := Sprite2D.new()
		body_s.texture = textures_sea["heri_swim_0"]
		var swim_sc := 330.0 \
			/ float(textures_sea["heri_swim_0"].get_height())
		# Squash vertikal: badan terbaca mengapung horizontal di
		# permukaan, bukan berdiri tegak di air dangkal.
		body_s.scale = Vector2(swim_sc, swim_sc * 0.72)
		body_s.modulate = Color(0.82, 0.87, 0.96)  # basah, jubah gelap menempel
		# Renang KE DEPAN searah gerak/halangan (feedback Guren
		# 2026-12-28): tampak belakang-atas, kepala di atas,
		# badan vertikal, jubah basah menempel. Bukan menyamping.
		body_s.position = Vector2(0, 30)
		body_s.rotation = -0.06
		body_s.set_meta("swim_forward", true)
		body_s.set_meta("base_pos", Vector2.ZERO)
		root_s.add_child(body_s)
		# Garis air: lapisan laut tembus pandang menutup kaki/boot
		# + buih di tepinya, agar badan terbaca terendam.
		var waterline := Polygon2D.new()
		waterline.polygon = PackedVector2Array([
			Vector2(-84, 62), Vector2(-44, 50), Vector2(0, 64),
			Vector2(44, 52), Vector2(84, 66), Vector2(90, 150),
			Vector2(-90, 150)])
		waterline.color = Color(0.10, 0.52, 0.66, 0.55)
		root_s.add_child(waterline)
		var foam := Line2D.new()
		foam.points = PackedVector2Array([
			Vector2(-84, 62), Vector2(-44, 50), Vector2(0, 64),
			Vector2(44, 52), Vector2(84, 66)])
		foam.width = 7.0
		foam.default_color = Color(0.92, 1.0, 1.0, 0.85)
		root_s.add_child(foam)
		# Cipratan kayuh di sekitar tangan/kaki.
		var splash := Node2D.new()
		for sp in [[52, -158, 8], [-58, -6, 8], [66, -120, 5],
				[-70, 28, 5], [-34, 128, 7], [36, 138, 6]]:
			var drop := Polygon2D.new()
			var dpts := PackedVector2Array()
			for i in 12:
				var da := TAU * float(i) / 12.0
				dpts.append(Vector2(cos(da) * float(sp[2]),
					sin(da) * float(sp[2]) * 0.72))
			drop.polygon = dpts
			drop.color = Color(0.90, 1.0, 1.0, 0.80)
			drop.position = Vector2(float(sp[0]), float(sp[1]))
			splash.add_child(drop)
		root_s.add_child(splash)
		# Tali derek paket: tangan Heri -> pelampung paket.
		var rope := Line2D.new()
		rope.points = PackedVector2Array([
			Vector2(14, 58), Vector2(34, 96), Vector2(44, 122)])
		rope.width = 6.0
		rope.default_color = Color(0.55, 0.40, 0.24, 0.95)
		root_s.add_child(rope)
		var float_ring := Polygon2D.new()
		var fpts := PackedVector2Array()
		for i in 28:
			var fang := TAU * float(i) / 28.0
			fpts.append(Vector2(cos(fang) * 62.0, sin(fang) * 20.0))
		float_ring.polygon = fpts
		float_ring.color = Color(0.92, 0.97, 1.0, 0.85)
		float_ring.position = Vector2(56, 140)
		root_s.add_child(float_ring)
		var pkg_s := Sprite2D.new()
		pkg_s.texture = textures_result.get("paket-isekai-mulus", null)
		if pkg_s.texture:
			pkg_s.scale = Vector2.ONE * (104.0
				/ float(pkg_s.texture.get_height()))
		pkg_s.position = Vector2(56, 106)
		root_s.add_child(pkg_s)
		return {"root": root_s,
			"parts": {"body": body_s, "ripple": ripple,
				"float": float_ring, "package": pkg_s,
				"splash": splash, "waterline": waterline},
			"kind": kind, "tex": {"body": "heri_swim_0"},
			"base_scale": 1.0, "base_pos": pos,
			"phase_off": randf() * TAU, "swim": true}
	# Heri CANON: gameplay back-3/4 run/dash/hit + idle depan frame
	# animation 6 frame (penyederhanaan pengguna); boss skeleton part.
	if kind in ["heri_porter", "heri_motor"] and textures_canon.has(
			"heri_run_straight_0"):
		var gameplay_c: float = 0.76 if kind == "heri_porter" else 0.74
		var first_c := "heri_idle_real_0" if kind == "heri_motor" \
			and face_front else ("heri_motor_back_0" \
			if kind == "heri_motor" \
			else ("heri_idle_isekai_0" if face_front \
			else "heri_run_straight_0"))
		# konten lurus maks 597px (kanvas 460x660, kaki baseline y650
		# semua frame): skala sama 6 frame, kaki tidak melompat.
		# Motor back/miring konten tinggi sama 554px (kanvas 469x560),
		# jadi base_scale rig motor tidak berubah dari v0.11.0 dan
		# staging laser cutscene (pose berhenti profil) tetap persis.
		var content_c: float = {"heri_run_straight_0": 597.0,
			"heri_motor_back_0": 554.0, "heri_idle_isekai_0": 600.0,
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
	if kind == "demon_king" and _chibi_ok("demon_king"):
		# Raja Iblis chibi 1 pose: gerak prosedural pose_boss
		# (napas/condong telegraph/tint fase2+hit), skala chart 2,2x.
		var bs_ch: float = _chibi_scale("demon_king") * (scale_v / 0.62)
		var root_ch := Node2D.new()
		root_ch.position = pos
		root_ch.scale = Vector2.ONE * bs_ch
		sprite_layer.add_child(root_ch)
		var body_ch := Sprite2D.new()
		body_ch.texture = textures_chibi["demon_king"]
		body_ch.set_meta("base_pos", Vector2.ZERO)
		root_ch.add_child(body_ch)
		return {"root": root_ch, "parts": {"body": body_ch},
			"kind": kind, "tex": {"body": "chibi_demon_king"},
			"base_scale": bs_ch, "base_pos": pos,
			"phase_off": randf() * TAU, "chibi": true}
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


static func motor_pose_state(lean_v: float) -> String:
	# State machine pose motor gameplay (v0.11.1, pola sama lari
	# isekai v0.8): default hadap belakang; sprite miring HANYA
	# selama transisi pindah lajur (kanan apa adanya, kiri mirror).
	# Ambang lean sama persis state lari isekai (0,045).
	if lean_v > 0.045:
		return "right"
	if lean_v < -0.045:
		return "left"
	return "back"


func heri_outfit() -> String:
	# Kostum canon mengikuti cerita: kolor sopan sejak bangun isekai
	# (stage lari 4) sampai diberi pakaian porter di gerbang desa;
	# dunia nyata jaket kurir; sesudah gerbang pakaian porter.
	if str(stage.get("world", "")) == "real":
		return "bumi_kurir"
	if int(stage.get("id", 0)) == 4 and not intro_done():
		return "bumi_kolor"
	return "porter_isekai"


func _heri_frame_tex(frame_name: String) -> Texture2D:
	# Frame Heri lewat slot skin outfit: override skin
	# "outfit.<kostum>.<frame>" menang, fallback frame canon.
	# Aset kolor belum ada -> canon porter (jujur, bukan tint palsu).
	return MetaData.skin_texture(str(data.get("active_skin", "canon")),
		"outfit.%s.%s" % [heri_outfit(), frame_name],
		textures_canon.get(frame_name, null))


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
		rig["motor_state"] = "front"
		var seq_r := [0, 1, 0, 2, 0, 4, 5, 0, 1, 0, 3, 0]
		body.texture = textures_canon["heri_idle_real_%d" % \
			seq_r[int(floor(t / 0.42)) % seq_r.size()]]
		root.position = base_pos + Vector2(0, sin(t * 2.1) * 2.0)
		root.rotation = sin(t * 1.05) * 0.010
		root.scale = Vector2(bs, bs * (1.0 + sin(t * 2.1) * 0.012))
	elif rig["kind"] == "heri_motor":
		# Gameplay (mode run, Stage 1-3): default hadap belakang
		# 2 frame getaran halus; miring hanya transisi lajur.
		# Berhenti (mode idle non-front = cutscene tertembak):
		# profil samping diam, staging laser jidat tidak berubah.
		var mstate := motor_pose_state(lean_v) if mode == "run" \
			else "stopped"
		rig["motor_state"] = mstate
		var vib := sin(t * 38.0) * (1.3 if mode == "run" else 0.7)
		var bob2 := sin(phase * 2.0) * 2.2 if mode == "run" \
			else sin(t * 2.0) * 1.5
		var pose_scale := bs
		if mstate == "back":
			# frame _1 bergeser naik ~3px dari _0 di sumbernya:
			# alternasi 0,13 dtk = getaran mesin halus, ditambah
			# vib/bob prosedural yang sudah ada.
			body.texture = textures_canon["heri_motor_back_%d" % \
				(int(floor(t / 0.13)) % 2)]
			pose_scale = bs * MOTOR_BACK_SCALE
		else:
			body.texture = textures_canon["heri_motor"]
			body.flip_h = mstate == "left"
		root.position = base_pos + Vector2(
			sin(hit * 34.0) * 9.0 * hit + sin(phase - 0.6) * 2.0, vib + bob2)
		root.rotation = lean_v + sin(phase - 0.6) * 0.02
		root.scale = Vector2(pose_scale,
			pose_scale * (1.0 + sin(phase * 2.0) * 0.01))
	elif mode in ["run", "walk"]:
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
			body.texture = _heri_frame_tex("heri_hit")
		elif burst:
			body.texture = _heri_frame_tex("heri_dash")
		elif side != 0:
			body.texture = _heri_frame_tex("heri_run_back")
		else:
			var straight_seq := [1, 2, 4, 5]
			body.texture = _heri_frame_tex("heri_run_straight_%d" % \
				straight_seq[int(floor(phase / (TAU / 4.0))) % 4])
		body.flip_h = side < 0
		rig["run_state"] = "hit" if hit > 0.25 else ("dash" if burst \
			else ("right" if side > 0 else ("left" if side < 0 \
			else "straight")))
		# Jalan: bob kecil, badan tegak, squash minim — beda tegas
		# dari lari yang condong dan memantul.
		var walking := mode == "walk" and not burst and hit <= 0.25
		var bob := -absf(cos(phase)) * (1.5 if walking else (4.0 if side == 0 else 7.0))
		root.position = base_pos + Vector2(sin(hit * 34.0) * 9.0 * hit, bob)
		root.rotation = lean_v * (0.6 if walking else (1.0 if side != 0 else 0.45)) \
			+ (0.06 if burst else 0.0) - hit * 0.10
		var squash := 0.008 if walking else 0.025
		root.scale = Vector2(bs * (1.0 - squash * 0.8 * sin(phase * 2.0)),
			bs * (1.0 + squash * sin(phase * 2.0) + (0.05 if burst else 0.0)))
	else:
		var seq := [0, 1, 0, 2, 0, 4, 5, 0, 1, 0, 3, 0]
		var idx := int(floor(t / 0.42)) % seq.size()
		body.texture = _heri_frame_tex("heri_idle_isekai_%d" % seq[idx])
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
	if rig.get("mount", false):
		# Trot 2 frame kaki bergantian mengikuti fase gerak, bob
		# mount+rider (rider lag sedikit), paket ikut bob saddlebag.
		var root_m2 := rig["root"] as Node2D
		var mount_p := (rig["parts"] as Dictionary)["mount"] as Sprite2D
		var rider_p := _part(rig, "body")
		var frame_m := int(floor(phase / (TAU / 2.0))) % 2
		mount_p.texture = textures_mount["%s_%d" % [str(rig["mount_id"]), frame_m]]
		var tint := Color(1.0 + hit * 1.4, 1.0 - hit * 0.35,
			1.0 - hit * 0.35) if hit > 0.0 else Color.WHITE
		mount_p.modulate = tint
		rider_p.modulate = tint
		root_m2.position = (rig["base_pos"] as Vector2) + Vector2(
			sin(hit * 34.0) * 9.0 * hit, -absf(sin(phase)) * 6.0)
		root_m2.rotation = lean_v * 0.55 + sin(phase) * 0.015 \
			+ (0.05 if burst else 0.0) - hit * 0.08
		var bs_m := 1.0 + (0.05 if burst else 0.0)
		root_m2.scale = Vector2(bs_m, bs_m)
		rider_p.position.y = float(rider_p.get_meta("base_y")) \
			- absf(sin(phase - 0.5)) * 5.0
		rider_p.rotation = sin(phase - 0.5) * 0.02
		var pkg_p := (rig["parts"] as Dictionary)["package"] as Sprite2D
		pkg_p.position.y = float(pkg_p.get_meta("base_y")) \
			- absf(sin(phase - 0.3)) * 4.0
		pkg_p.rotation = sin(phase - 0.3) * 0.05
		rig["run_state"] = "mount_%s_%d" % [str(rig["mount_id"]), frame_m]
		return
	if rig.get("swim", false):
		# Kayuh bergantian frame mirror mengikuti fase gerak;
		# bob + miring badan, riak membesar-mengecil, pelampung
		# paket ikut bob terpisah dari badan.
		var root_w := rig["root"] as Node2D
		var body_w := _part(rig, "body")
		var frame_w := int(floor(phase / (TAU / 2.0))) % 2
		body_w.texture = textures_sea["heri_swim_%d" % frame_w]
		body_w.modulate = Color(1.0 + hit * 1.4, 1.0 - hit * 0.35,
			1.0 - hit * 0.35) if hit > 0.0 else Color.WHITE
		root_w.position = (rig["base_pos"] as Vector2) + Vector2(
			sin(hit * 34.0) * 9.0 * hit, sin(phase * 2.0) * 5.0)
		root_w.rotation = lean_v * 0.5 + sin(phase) * 0.03 \
			+ (0.04 if burst else 0.0)
		# Roll badan kecil bergantian mengikuti kayuh, tetap
		# menghadap depan (tidak pernah menyamping).
		body_w.rotation = sin(phase) * 0.045
		var ripple_w := (rig["parts"] as Dictionary)["ripple"] as Polygon2D
		var rp := 1.0 + sin(phase * 2.0) * 0.14
		ripple_w.scale = Vector2(rp, 1.0 + sin(phase * 2.0) * 0.22)
		var pkg_w := (rig["parts"] as Dictionary)["package"] as Sprite2D
		var ring_w := (rig["parts"] as Dictionary)["float"] as Polygon2D
		var bob_w := sin(phase * 2.0 - 0.7) * 5.0
		pkg_w.position = Vector2(56, 106 + bob_w)
		pkg_w.rotation = sin(phase - 0.7) * 0.06
		ring_w.position = Vector2(56, 140 + bob_w)
		var splash_w := (rig["parts"] as Dictionary).get(
			"splash", null) as Node2D
		if splash_w:
			var sp_p := 1.0 + sin(phase * 2.0 + 0.6) * 0.16
			splash_w.scale = Vector2(sp_p, sp_p)
			splash_w.modulate.a = 0.75 + sin(phase * 2.0) * 0.25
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
	if boss_rig.get("chibi", false):
		# 1 pose: telegraph = condong + membesar + tint oranye;
		# fase 2 tint murka; hit flash. Ring inti + badge ! di _draw.
		root.rotation += tele * 0.05
		root.scale *= 1.0 + tele * 0.04
		if boss_flash > 0.0 or hit > 0.0:
			root.modulate = Color(2.2, 1.35, 1.35)
		elif boss_phase >= 2:
			root.modulate = Color(1.18, 0.82, 0.88).lerp(
				Color(1.35, 0.75, 0.65), tele)
		else:
			root.modulate = Color.WHITE.lerp(Color(1.25, 0.85, 0.7), tele)
		return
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
	hud_controls.clear()
	_dialog_hidden.clear()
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
	hud_coin = null
	hud_cond_pct = null
	hud_route_fg = null
	hud_route_pkg = null
	hud_route_flag = null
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


# Overlay modal (draft skill, dialog, jeda, pengaturan dari jeda)
# dibangun di atas layar yang masih hidup. Anak ui_layer layar asal
# bisa punya z_index > 0 (layer hasil isekai z 5/8/12, badge draft
# z 20/21, rig profil z 65, ornamen tombol z 5/6) sehingga tanpa
# raise mereka menimpa overlay walau overlay ditambah belakangan
# (bug Guren 2026-12-28: Heri+Laras+paket hasil menutupi kartu
# draft). Naikkan semua anak overlay sekaligus; urutan internal
# overlay dipertahankan karena selisih z antar-anaknya tetap.
const OVERLAY_Z := 100


func _raise_overlay_children(from_idx: int) -> void:
	if from_idx < 0:
		return
	var children := ui_layer.get_children()
	for i in range(from_idx, children.size()):
		var c := children[i] as CanvasItem
		if c:
			c.z_index += OVERLAY_Z


func _medieval_font_ok(text: String, font_size: int) -> bool:
	# v0.13.28 (keluhan Guren: teks label terasa tempelan Word):
	# font serif medieval dipakai semua label UI >=18px, bukan
	# hanya judul >=36px. Teks emoji/simbol (gembok, bintang)
	# tetap font bawaan agar glyph-nya tidak hilang.
	if font_size < 18 or not font_serif:
		return false
	for ch in text:
		if ch.unicode_at(0) > 0x2500:
			return false
	return true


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
	l.add_theme_font_size_override("font_size",
		maxi(int(round(float(font_size) * _ui_font_scale())), 10))
	if _medieval_font_ok(text, font_size):
		# Ukiran menyatu panel: serif emas-krem, outline cokelat
		# tua tipis + bayangan lembut, bukan teks polos tempelan.
		l.add_theme_font_override("font", font_serif)
		l.add_theme_color_override("font_outline_color",
			Color(0.23, 0.12, 0.04, 0.95))
		l.add_theme_constant_override("outline_size",
			10 if font_size >= 36 else (6 if font_size >= 24 else 4))
		l.add_theme_color_override("font_shadow_color",
			Color(0, 0, 0, 0.55))
		l.add_theme_constant_override("shadow_offset_x",
			2 if font_size >= 36 else 1)
		l.add_theme_constant_override("shadow_offset_y",
			3 if font_size >= 36 else 2)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(l)
	return l


func _readable_text(l: Label, color: Color) -> Label:
	# v0.13.33 (keluhan Guren): teks cutscene serif Bold +
	# outline 6 + shadow terasa terlalu tebal/gelap, tidak
	# nyaman dibaca. Teks narasi: tanpa outline/shadow,
	# warna cokelat lembut di atas krem (kontras tetap aman).
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_constant_override("line_spacing", 5)
	return l


func _corak_overlay(rect: Rect2, color: Color, parent: Control = null,
		alpha_scale: float = 1.0, menu_corak: bool = false) -> TextureRect:
	# v0.9: tekstur corak subtil di atas bidang panel agar tidak ada
	# flat plain besar; tile dipilih dari warna panel, alpha rendah
	# supaya teks di atasnya tetap terbaca.
	# menu_corak (keluhan pengguna 2026-12-26 menu terlihat plain):
	# alpha efektif lama di tombol 72px hanya ~0,07 (0,30 x 0,45
	# faktor tinggi x 0,5) dan tile 256px hanya tampil seiris, jadi
	# corak tak terlihat. Mode menu: alpha ~0,34 dan tile diskala
	# 0,375 (motif berulang tiap 96px) agar damask terbaca halus;
	# tema natal memakai kepingan salju kecil sebagai corak.
	if rect.size.x < 90.0 or rect.size.y < 44.0:
		return null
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
	var tex: Texture2D = textures_v8.get(tile)
	var tile_scale := 1.0
	if menu_corak:
		tile_scale = 0.375
		alpha = 0.34
		if MetaData.theme_id() == "natal":
			var salju := _theme_tex("kepingan_salju_kecil.png")
			if salju:
				tex = salju
				tile_scale = 0.5
				alpha = 0.16
	if tex == null:
		return null
	var t := TextureRect.new()
	t.name = "corak_overlay"
	t.set_meta("corak_overlay", true)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_TILE
	t.texture = tex
	if menu_corak:
		# Panel terang (pill koin krem): tile watermark terlalu pucat
		# bila putih, beri tint emas tua agar motifnya terbaca.
		var tint := Color(0.72, 0.52, 0.20) if lum > 0.62 else Color.WHITE
		t.modulate = Color(tint.r, tint.g, tint.b, alpha * alpha_scale)
	else:
		t.modulate = Color(1, 1, 1, alpha * clampf(color.a, 0.25, 1.0) * (0.45 if rect.size.y < 130.0 else 1.0) * alpha_scale)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent:
		# anak panel: dekorasi ikut hilang saat panel disembunyikan
		# (QC v0.9 s1: frame toast/prompt kosong tertinggal di gameplay)
		parent.add_child(t)
		if tile_scale < 1.0:
			# Tile diskala: ukuran node diperbesar kebalikannya agar
			# hasil akhir persis mengisi inset 5px parent. Ukuran dari
			# parent nyata (sudah safe-map/anchor), bukan rect desain:
			# corak menu dulu meleset dari tombol saat safe-area aktif.
			var base_size := parent.size if parent.size.x > 0.0 \
				else rect.size
			var inner := base_size - Vector2(10, 10)
			t.position = Vector2(5, 5)
			t.size = inner / tile_scale
			t.scale = Vector2(tile_scale, tile_scale)
		else:
			t.set_anchors_preset(Control.PRESET_FULL_RECT)
			t.offset_left = 5
			t.offset_top = 5
			t.offset_right = -5
			t.offset_bottom = -5
	else:
		_place(t, rect.grow(-5))
		ui_layer.add_child(t)
	return t


func _draw_corak(tile: String, alpha: float) -> void:
	# Lapisan damask/tapestry layar penuh di atas background UI.
	if not textures_v8.has(tile):
		return
	var tex: Texture2D = textures_v8[tile]
	for yy in range(-512, int(H + view_offset.y) + 256, 256):
		for xx in range(-512, int(W + view_offset.x) + 256, 256):
			draw_texture_rect(tex, Rect2(xx, yy, 256, 256), false,
				Color(1, 1, 1, alpha))


func panel(rect: Rect2, color: Color, radius: int = 24,
		corak_scale: float = 1.0, decor: bool = true,
		menu_corak: bool = false) -> Panel:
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
		_corak_overlay(rect, color, p, corak_scale, menu_corak)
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
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER,
		menu_corak: bool = false, asset_bg: bool = false) -> Label:
	# Alas pill semi-transparan untuk teks di atas background ramai
	# (QC v0.6 siklus 1: subjudul/order/footer menu + label peta).
	# Label inset 16px horiz dari tepi pill, padding tetap rapi.
	if asset_bg and textures_buttons.has("btn_point_cokelat_s"):
		# Alas runcing cokelat yang sama dengan semua tombol
		# (v0.13.32) agar pill judul Serikat/tas seragam.
		var np := NinePatchRect.new()
		np.texture = textures_buttons["btn_point_cokelat_s"]
		np.patch_margin_left = 21
		np.patch_margin_right = 21
		np.patch_margin_top = 7
		np.patch_margin_bottom = 7
		_place(np, rect)
		np.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(np)
		var al := label(text, rect.position + Vector2(40, 2),
			rect.size - Vector2(80, 4),
			_fit_font_size(text, font_size, rect.size.x - 84.0), color, align)
		al.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
		al.add_theme_constant_override("shadow_offset_x", 1)
		al.add_theme_constant_override("shadow_offset_y", 2)
		return al
	var p := Panel.new()
	_place(p, rect)
	var sb := StyleBoxFlat.new()
	# Plakat kayu gelap bingkai emas (satu bahasa visual panel
	# game), bukan pill abu-abu generik.
	sb.bg_color = Color(0.13, 0.08, 0.04, 0.92)
	sb.set_corner_radius_all(int(rect.size.y / 2.0))
	sb.border_color = Color(0.85, 0.64, 0.28, 0.95)
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 3)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(p)
	# Corak damask di dalam plakat; label dibuat sesudahnya
	# sehingga teks selalu di atas corak, bukan tertembus motif.
	_corak_overlay(rect, Color(0.42, 0.27, 0.12), p, 1.0, true)
	var l := label(text, rect.position + Vector2(16, 2),
		rect.size - Vector2(32, 4),
		_fit_font_size(text, font_size, rect.size.x - 36.0), color, align)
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


func _ornate_frame(rect: Rect2) -> Array:
	# Bingkai ornate tombol menu/peta (QC siklus 1: rounded-rect polos
	# belum selevel tree/draft/HUD): rim emas gelap, garis dalam emas
	# tipis, berlian emas di 4 sudut. Semua mouse-ignore.
	# v0.13.3: seluruh ornamen DI DALAM rect tombol. Dulu rim grow(3)
	# + gem berpusat tepat di sudut (setengah diagonal 9,9px menjorok
	# keluar) membuat gem antar-tombol rapat saling tumpang tindih
	# dan gem kanan Pengaturan terbaca terpotong panel.
	var rim := Panel.new()
	_place(rim, rect)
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
	# Gem 12px diputar 45 derajat: setengah diagonal 8,5px; pusat
	# inset 13px dari sudut -> tepi gem 4,5px di dalam rect.
	for corner in [rect.position + Vector2(13, 13),
			Vector2(rect.end.x - 13, rect.position.y + 13),
			Vector2(rect.position.x + 13, rect.end.y - 13),
			rect.end - Vector2(13, 13)]:
		var gem := Panel.new()
		_place(gem, Rect2(corner - Vector2(6, 6), Vector2(12, 12)))
		gem.pivot_offset = Vector2(6, 6)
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
	# Node bingkai dikembalikan agar pemilik tombol bisa
	# menyembunyikannya bersama tombol (dialog modal v0.13.15).
	var nodes: Array = []
	for i in range(ui_layer.get_child_count() - 6, ui_layer.get_child_count()):
		nodes.append(ui_layer.get_child(i))
	return nodes


func button(text: String, rect: Rect2, cb: Callable, color: Color = C_RED,
		font_size: int = 34, disabled: bool = false,
		ornate: bool = true, plain: bool = false,
		pointed: String = "") -> Button:
	# pointed "ungu"/"cokelat": tombol kosong runcing aset Guren
	# (Rotasi/Meja/Profil Serikat) 9-slice dengan tekstur state
	# Normal/Hover/Pressed/Disabled, teks render game.
	# plain: StyleBoxFlat warna palet tanpa tekstur btn_primary (fleur/
	# corak tengahnya mencoret judul node & angka tile, QC v0.9 s1).
	# v0.13.32 (keluhan Guren): SEMUA tombol memakai satu
	# keluarga bingkai runcing aset Guren, warna per fungsi
	# (ungu utama, hijau aksi/mount, cokelat kembali/batal).
	# Sebelumnya Serikat/Kembali runcing tetapi Gerobak/Kuda/
	# Serigala/Upgrade kotak membulat, tidak seragam.
	var long_tex := ""
	if pointed != "" and textures_buttons.has("btn_point_" + pointed):
		long_tex = "pointed_" + pointed
	elif not plain and rect.size.x >= 110.0 and rect.size.y >= 50.0:
		if color.g > color.r and color.g >= color.b:
			long_tex = "pointed_hijau"
		elif color.b > color.r:
			long_tex = "pointed_ungu"
		else:
			long_tex = "pointed_cokelat"
		if not textures_buttons.has("btn_point_" + long_tex.trim_prefix("pointed_")):
			long_tex = ""
	var ornate_nodes: Array = []
	if ornate and long_tex == "" and rect.size.x >= 100.0 and rect.size.y >= 54.0:
		ornate_nodes = _ornate_frame(rect)
	var b := Button.new()
	b.set_meta("button_frame", long_tex)
	if not ornate_nodes.is_empty():
		b.set_meta("ornate_nodes", ornate_nodes)
	b.text = text
	_place(b, rect)
	b.disabled = disabled
	# Margin konten adaptif (v0.13.3): tetap 34 memotong teks tile
	# sempit (tile peta 104px -> area teks 36px, "Kunci" tembus).
	# 10% lebar, lantai 10, langit 34 untuk tombol lebar.
	var margin_x := clampf(rect.size.x * 0.10, 10.0, 34.0)
	if long_tex != "":
		# Teks render game di tengah, bebas ornamen ujung aset:
		# margin = cap ornamen + 6, bukan persen lebar (margin
		# lama 42-88 menjepit teks tombol kecil/Serikat).
		if long_tex.begins_with("pointed_"):
			margin_x = (24.0 if rect.size.x < 160.0 else 30.0) if rect.size.x < 240.0 else 48.0
		elif long_tex.ends_with("_s"):
			margin_x = 38.0
		else:
			margin_x = 70.0
	var margin_y := clampf(rect.size.y * 0.14, 6.0, 10.0)
	var fitted := _fit_font_size(text, font_size,
		rect.size.x - margin_x * 2.0, rect.size.y - margin_y * 2.0)
	b.add_theme_font_size_override("font_size",
		maxi(int(round(float(fitted) * _ui_font_scale())), 10))
	if _medieval_font_ok(text, font_size):
		b.add_theme_font_override("font", font_serif)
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
		if long_tex != "":
			var lsb := StyleBoxTexture.new()
			if long_tex.begins_with("pointed_"):
				# State aset: ungu punya tekstur Normal/Hover/
				# Pressed/Disabled; cokelat normal dari baris
				# kosong, hover/pressed modulate, disabled abu.
				var psuf := "_s" if rect.size.x < 240.0 else ""
				if state == "disabled":
					lsb.texture = textures_buttons["btn_point_disabled" + psuf]
				elif long_tex == "pointed_ungu":
					lsb.texture = textures_buttons["btn_point_" + state + psuf]
				else:
					lsb.texture = textures_buttons[
						"btn_point_" + long_tex.trim_prefix("pointed_") + psuf]
					if state == "hover":
						lsb.modulate_color = Color(1.14, 1.14, 1.14)
					elif state == "pressed":
						lsb.modulate_color = Color(0.80, 0.80, 0.80)
				var pcap := 21 if rect.size.x < 240.0 else 42
				lsb.texture_margin_left = pcap
				lsb.texture_margin_right = pcap
				lsb.texture_margin_top = 7 if rect.size.x < 240.0 else 14
				lsb.texture_margin_bottom = 7 if rect.size.x < 240.0 else 14
			else:
				lsb.texture = textures_buttons[long_tex]
				# 9-slice: cap ornamen 64px tujuan tidak meregang,
				# tengah damask yang memanjang (tekstur 418x60).
				var lcap := 32 if long_tex.ends_with("_s") else 64
				lsb.texture_margin_left = lcap
				lsb.texture_margin_right = lcap
				lsb.texture_margin_top = 9 if long_tex.ends_with("_s") else 18
				lsb.texture_margin_bottom = 9 if long_tex.ends_with("_s") else 18
			lsb.content_margin_left = margin_x
			lsb.content_margin_right = margin_x
			lsb.content_margin_top = margin_y
			lsb.content_margin_bottom = margin_y
			if not long_tex.begins_with("pointed_"):
				if state == "disabled":
					lsb.modulate_color = Color(0.55, 0.53, 0.58)
				elif state == "hover":
					lsb.modulate_color = Color(1.12, 1.12, 1.12)
				elif state == "pressed":
					lsb.modulate_color = Color(0.82, 0.82, 0.82)
			b.add_theme_stylebox_override(state, lsb)
			continue
		if not plain and textures_v8.has(btn_tex):
			var tsb := StyleBoxTexture.new()
			tsb.texture = textures_v8[btn_tex]
			# margin 48: fleur tepi tekstur (x30/480) tampil ~22px dari
			# tepi tombol, di luar zona teks tombol sempit (QC s1)
			tsb.texture_margin_left = 48
			tsb.texture_margin_right = 48
			tsb.texture_margin_top = 34
			tsb.texture_margin_bottom = 34
			tsb.content_margin_left = margin_x
			tsb.content_margin_right = margin_x
			tsb.content_margin_top = margin_y
			tsb.content_margin_bottom = margin_y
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
		# Padding adaptif di atas: label >=10px dari tepi tombol.
		sb.content_margin_left = margin_x
		sb.content_margin_right = margin_x
		sb.content_margin_top = margin_y
		sb.content_margin_bottom = margin_y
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

# Grid menu simetris tegas (keluhan pengguna 2026-12-26: kolom/baris
# terbaca tidak simetris). Satu-satunya sumber geometri sel menu:
# dua kolom lebar persis sama, gap konsisten, tinggi semua baris sama.
# Semua sel memakai gaya tombol yang sama (plain + ornate + corak) —
# sebelumnya Daily Order pill transparan dan Settings tekstur tanpa
# corak membuat sel yang rect-nya sama terbaca beda ukuran.
const MENU_GRID_X := 98.0
const MENU_GRID_Y := 852.0
const MENU_CELL_W := 252.0
const MENU_CELL_H := 72.0
const MENU_GAP_X := 20.0
const MENU_GAP_Y := 16.0


func menu_grid_rect(col: int, row: int) -> Rect2:
	return Rect2(MENU_GRID_X + col * (MENU_CELL_W + MENU_GAP_X),
		MENU_GRID_Y + row * (MENU_CELL_H + MENU_GAP_Y),
		MENU_CELL_W, MENU_CELL_H)


func menu_grid_button(text: String, col: int, row: int, cb: Callable,
		color: Color, font_size: int = 24, disabled: bool = false) -> Button:
	var rect := menu_grid_rect(col, row)
	# v0.13.33 (keluhan Guren): grid menu masih aset lama kotak
	# membulat + corak, tidak menyatu dengan tombol runcing aset
	# Guren di layar lain. Kini plain=false -> keluarga runcing
	# 9-slice yang sama, warna per fungsi, teks render game.
	var b := button(text, rect, cb, color, font_size, disabled)
	# clip_text: teks dua baris Daily tidak boleh membesarkan sel
	# melewati rect grid (72->74px, simetri baris rusak).
	b.clip_text = true
	return b


# Badge jumlah draft menunggu: lingkaran kecil di sudut kanan-atas
# tombol, angka di dalam. Menggantikan sufiks "(1)" pada teks tombol
# (keluhan pengguna 2026-12-26: teks melebar, sel terbaca tidak
# simetris). Badge overlay murni: rect sel grid tidak berubah.
# Hanya tampil bila count > 0; return null bila tidak.
func count_badge(cell: Rect2, count: int) -> Panel:
	if count <= 0:
		return null
	var d := 36.0
	var rect := Rect2(Vector2(cell.end.x - d + 10.0, cell.position.y - 10.0),
		Vector2(d, d))
	var badge := Panel.new()
	badge.name = "draft_count_badge"
	_place(badge, rect)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.78, 0.16, 0.14)
	sb.set_corner_radius_all(int(d / 2.0))
	sb.border_color = C_CREAM
	sb.set_border_width_all(3)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 2)
	badge.add_theme_stylebox_override("panel", sb)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.z_index = 20
	ui_layer.add_child(badge)
	var num := label(str(count), rect.position, rect.size, 21, Color.WHITE)
	num.name = "draft_count_badge_num"
	# meta: nama bisa ter-rename otomatis bila badge lama belum ter-free
	num.set_meta("draft_count_badge", true)
	num.z_index = 21
	num.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	num.add_theme_constant_override("shadow_offset_x", 1)
	num.add_theme_constant_override("shadow_offset_y", 1)
	return badge


func menu_locked_cell(text: String, col: int, row: int) -> Panel:
	# Sel terkunci BUKAN Button (poin 1 Amani): panel non-interaktif
	# rect grid sama (simetri terjaga), tanpa corak/ornate/glow,
	# warna pudar + gembok di teks agar tidak terbaca tombol aktif.
	var rect := menu_grid_rect(col, row)
	var p := Panel.new()
	p.name = "daily_locked_panel"
	p.set_meta("daily_locked_panel", true)
	_place(p, rect)
	# Alas runcing disabled yang sama dengan tombol menu aktif
	# (v0.13.33), bukan panel kotak membulat lama.
	var sb := StyleBoxTexture.new()
	if textures_buttons.has("btn_point_disabled"):
		sb.texture = textures_buttons["btn_point_disabled"]
		sb.texture_margin_left = 42
		sb.texture_margin_right = 42
		sb.texture_margin_top = 14
		sb.texture_margin_bottom = 14
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(p)
	var l := label(text, rect.position + Vector2(16, 6),
		rect.size - Vector2(32, 12), 19, Color(0.72, 0.70, 0.75))
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.clip_text = true
	return p


func show_menu() -> void:
	screen = "menu"
	clear_screen()
	queue_redraw()
	var unlocked := int(data.get("unlocked_stage", 1))
	var isekai := bool(data.get("isekai_started", false))
	# Anchor distribusi v0.13.3: judul ke tepi atas aman, grid/footer
	# ke tepi bawah aman di rasio tinggi; 16:9 identik layout lama.
	_anchor_begin(anchor_dist_shift(140.0))
	# Shadow judul: langit menu_bg terang, teks krem butuh kontras.
	for spec in [["HERI PORTER", Vector2(20, 64), Vector2(680, 84), 54, C_CREAM],
			[L("game.subtitle"), Vector2(40, 146), Vector2(640, 64), 52,
				Color(1, 0.85, 0.45)]]:
		var tl := label(spec[0], spec[1], spec[2], spec[3], spec[4])
		tl.add_theme_color_override("font_shadow_color", Color(0.16, 0.10, 0.08, 0.85))
		tl.add_theme_constant_override("shadow_offset_x", 3)
		tl.add_theme_constant_override("shadow_offset_y", 3)
	# Title aktif Heri (data/titles.json, diturunkan dari save,
	# retroaktif): pill simetris sumbu 360 di bawah judul, di atas
	# Heri. Lebar 400 font 26 memuat label terpanjang ID/EN
	# ("Kurir Tak Terpegang"/"Untouchable Courier") tanpa tembus.
	# Tier 1 "Kang Paket" pill-nya disembunyikan: subtitle judul
	# sudah berbunyi KANG PAKET, pill akan menduplikasinya untuk
	# pemain baru (QC Fufufafa). Title tetap ter-unlock/tercatat
	# sistem; pill tampil mulai tier 2.
	if int(MetaData.active_title(data).get("tier", 1)) >= 2:
		var title_pill := pill_label(MetaData.active_title_label(data),
			Rect2(160, 222, 400, 46), 26, Color(1, 0.88, 0.55),
			HORIZONTAL_ALIGNMENT_CENTER, true)
		title_pill.name = "heri_title"
		# meta: nama bisa ter-rename bila pill menu sebelumnya
		# belum ter-free (queue_free), seperti badge draft.
		title_pill.set_meta("heri_title", true)
	_anchor_end()
	# Pill tagline dihapus atas permintaan pengguna 2026-12-26;
	# judul turun sedikit + Heri naik & membesar mengisi ruangnya.
	idle_rigs.append(make_rig("heri_porter" if isekai else "heri_motor",
		Vector2(360, 402 + anchor_dist_shift(402.0)), 1.28, true))
	_anchor_begin(anchor_dist_shift(640.0))
	# v0.13.33 (bug Guren): pill lama 472px tertimpa tombol
	# Profil/Desa 82px oval di kanannya, teks "Stage" terpotong.
	# Pill kini 356px di kiri, dua tombol runcing 128px di kanan,
	# tanpa tumpang tindih (56+356=412 < 424; 564+128=692).
	panel(Rect2(56, 606, 356, 70), C_PAPER, 32, 1.5, true, true)
	var lv_text := L("menu.level", {"level": level()}) if isekai else L("menu.role_courier")
	var stats_text := L("menu.stats", {"coins": int(data.get("coins", 0)), "level_label": lv_text, "stage": unlocked})
	var stats_lbl := label(stats_text, Vector2(76, 606), Vector2(308, 70),
		_fit_font_size(stats_text, 27, 300.0))
	stats_lbl.add_theme_constant_override("outline_size", 2)
	button("Profil", Rect2(424, 610, 128, 62), show_profile, C_BLUE, 21)
	button("Desa*", Rect2(564, 610, 128, 62), show_village, C_GREEN, 21)
	_anchor_end()
	var next_id := mini(unlocked, 21)
	var next_stage := GameData.stage_by_id(next_id)
	var play_text := L("menu.play", {"stage": next_id})
	if bool(data.get("boss_beaten", false)) and unlocked < 21:
		play_text = L("menu.play_again")
	elif not intro_done() and intro_progress() > 0:
		play_text = L("menu.continue_story")
	_anchor_begin(anchor_dist_shift(770.0))
	button(play_text, Rect2(110, 706, 500, 92),
		func() -> void: _play_pressed(next_id), MetaData.palette_color("accent", C_RED), 38)
	pill_label(L("stage.%d.title" % next_id), Rect2(110, 802, 500, 42), 26)
	_anchor_end()
	_anchor_begin(anchor_dist_shift(1020.0))
	# Semua sel grid: ukuran persis sama (menu_grid_rect) + gaya sama.
	# Font satu baris seragam 24; jumlah draft menunggu tampil sebagai
	# badge lingkaran sudut (count_badge), bukan sufiks "(1)" di teks.
	# Daily terkunci dua baris font 19 (terpanjang 176px).
	menu_grid_button(L("menu.stage_map"), 0, 0, show_map, C_BLUE)
	menu_grid_button(L("menu.how_to_play"), 1, 0, show_how, C_BROWN)
	var row := 1
	if isekai:
		menu_grid_button(L("menu.upgrade_porter"), 0, row, show_shop, C_GREEN)
		if unlocked >= DAILY_UNLOCK_STAGE:
			menu_grid_button(L("menu.daily_order"), 1, row, start_daily, C_PURPLE)
		else:
			menu_locked_cell(L("menu.daily_locked"), 1, row)
		row += 1
		menu_grid_button(L("menu.skill_tree"), 0, row,
			func() -> void: show_skill_tree("menu"), C_PURPLE)
		var pending := int(data.get("pending_levelups", 0))
		menu_grid_button(L("menu.choose_skill"), 1, row,
			func() -> void: show_draft("menu"), C_GOLD, 24, pending <= 0)
		count_badge(menu_grid_rect(1, row), pending)
		row += 1
	menu_grid_button(L("menu.opening_story"), 0, row,
		func() -> void: show_intro_replay(), C_PURPLE)
	menu_grid_button(L("menu.settings"), 1, row, func() -> void:
		settings_return = "menu"
		reset_armed = false
		show_settings(), Color(0.35, 0.33, 0.32))
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	pill_label(L("menu.footer", {"version": str(ProjectSettings.get_setting("application/config/version"))}),
		Rect2(64, 1214, 592, 44), 21, Color(1, 1, 1, 0.92))
	_anchor_end()


func _setting_row(y: float, text: String, value: String,
		cb: Callable) -> void:
	label(text, Vector2(84, y), Vector2(330, 54), 26, C_INK,
		HORIZONTAL_ALIGNMENT_LEFT)
	button(value, Rect2(424, y, 212, 54), cb,
		MetaData.palette_color("secondary_blue", C_BLUE), 24)


func _vol_step(key: String) -> void:
	var v := float(cfg().get(key, 0.8)) + 0.2
	if v > 1.01:
		v = 0.0
	cfg_set(key, snappedf(v, 0.1))
	show_settings()


func apply_unlock_code(code: String) -> bool:
	if code.strip_edges().to_lower() != "sawit":
		return false
	data["unlocked_stage"] = 21
	data["isekai_started"] = true
	save_game()
	return true


func show_settings() -> void:
	screen = "settings"
	if settings_return != "pause":
		clear_screen()
	else:
		# Dari jeda: overlay di atas game, anak pause dibuang dulu.
		if pause_child_start >= 0:
			var children := ui_layer.get_children()
			for i in range(children.size() - 1, pause_child_start - 1, -1):
				children[i].queue_free()
			pause_child_start = ui_layer.get_child_count()
	queue_redraw()
	# Panel memanjang ke tepi aman atas+bawah di rasio tinggi
	# (anchor top + tinggi += 2*offset); pitch baris ikut membesar
	# agar tidak ada ruang kosong 116px di dasar panel (audit S3).
	var extra := view_offset.y * 2.0
	_anchor_begin(anchor_top_shift())
	panel(Rect2(52, 92, 616, 1096 + extra), C_PAPER)
	label(L("settings.title"), Vector2(76, 104), Vector2(568, 56), 42,
		MetaData.palette_color("accent_dark", C_RED_D))
	var onoff := func(v: bool) -> String:
		return L("settings.on") if v else L("settings.off")
	var y := 172.0
	var rows: Array = []
	rows.append([L("settings.music"), onoff.call(bool(cfg()["music_on"])),
		func() -> void:
			cfg_set("music_on", not bool(cfg()["music_on"]))
			show_settings()])
	rows.append([L("settings.music_volume"),
		"%d%%" % int(float(cfg()["music_vol"]) * 100),
		func() -> void: _vol_step("music_vol")])
	rows.append([L("settings.sfx"), onoff.call(bool(cfg()["sfx_on"])),
		func() -> void:
			cfg_set("sfx_on", not bool(cfg()["sfx_on"]))
			show_settings()])
	rows.append([L("settings.sfx_volume"),
		"%d%%" % int(float(cfg()["sfx_vol"]) * 100),
		func() -> void: _vol_step("sfx_vol")])
	rows.append([L("settings.vibration"), onoff.call(bool(cfg()["vibration"])),
		func() -> void:
			cfg_set("vibration", not bool(cfg()["vibration"]))
			if bool(cfg()["vibration"]):
				Input.vibrate_handheld(60)
			show_settings()])
	rows.append([L("settings.quality"),
		[L("settings.quality_low"), L("settings.quality_medium"),
			L("settings.quality_high")][int(cfg()["quality"])],
		func() -> void:
			cfg_set("quality", (int(cfg()["quality"]) + 1) % 3)
			show_settings()])
	rows.append([L("settings.swipe_sensitivity"),
		"%.1fx" % float(cfg()["swipe_sens"]),
		func() -> void:
			var v := float(cfg()["swipe_sens"]) + 0.25
			cfg_set("swipe_sens", 0.5 if v > 2.01 else v)
			show_settings()])
	rows.append([L("settings.one_hand_control"),
		{"swipe": L("settings.control_swipe"),
			"tap": L("settings.control_tap"),
			"both": L("settings.control_both")}[str(cfg()["control"])],
		func() -> void:
			var order := ["both", "swipe", "tap"]
			cfg_set("control", order[(order.find(str(cfg()["control"])) + 1) % 3])
			show_settings()])
	rows.append([L("settings.arrow_hint"), onoff.call(bool(cfg()["hint_on"])),
		func() -> void:
			cfg_set("hint_on", not bool(cfg()["hint_on"]))
			show_settings()])
	rows.append([L("settings.language"),
		"Indonesia" if str(cfg().get("language", "id")) == "id" else "English",
		func() -> void:
			cfg_set("language",
				"en" if str(cfg().get("language", "id")) == "id" else "id")
			show_settings()])
	rows.append([L("settings.theme"),
		L("theme.%s.name" % str(cfg().get("theme", "medieval"))),
		func() -> void:
			cfg_set("theme",
				"natal" if str(cfg().get("theme", "medieval")) == "medieval"
				else "medieval")
			show_settings()])
	# Pitch sehat 68 di 16:9 (tombol 54 + celah 14; dulu 60 dan
	# panel menyisakan 116px kosong), membesar mengikuti extra.
	var pitch := 68.0 + extra / 12.0
	for row in rows:
		_setting_row(y, row[0], row[1], row[2])
		y += pitch
	y += 8
	label(L("settings.about", {"version": str(ProjectSettings.get_setting("application/config/version"))}),
		Vector2(84, y), Vector2(552, 84), 21, C_INK,
		HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	y += 92
	# Kode unlock stage (Guren): ketik "sawit" -> semua 20 stage
	# terbuka, tersimpan di save.
	var code_edit := LineEdit.new()
	code_edit.placeholder_text = L("settings.unlock_code_hint")
	code_edit.max_length = 24
	_place(code_edit, Rect2(124, y, 300, 58))
	code_edit.add_theme_font_size_override("font_size", 26)
	ui_layer.add_child(code_edit)
	button(L("settings.unlock_code_apply"), Rect2(440, y, 156, 58), func() -> void:
		if apply_unlock_code(code_edit.text):
			toast(L("settings.unlock_code_ok"))
			show_settings()
		else:
			toast(L("settings.unlock_code_wrong")), C_GREEN, 24)
	y += 72
	button(L("settings.reset_progress") if not reset_armed \
			else L("settings.reset_confirm"), Rect2(124, y, 472, 60),
		func() -> void:
			if not reset_armed:
				reset_armed = true
				show_settings()
				return
			var keep: Dictionary = cfg().duplicate()
			data = SaveManager.default_data()
			data["settings"] = keep
			apply_metadata_settings()
			particles_on = int(cfg().get("quality", 1)) > 0
			save_game()
			settings_return = "menu"
			paused = false
			show_menu()
			toast(L("settings.reset_done")),
		C_RED, 25)
	y += 72
	button(L("common.back"), Rect2(210, y, 300, 60), func() -> void:
		reset_armed = false
		if settings_return == "pause":
			screen = "game"
			paused = false
			if pause_child_start >= 0:
				var children := ui_layer.get_children()
				for i in range(children.size() - 1, pause_child_start - 1, -1):
					children[i].queue_free()
				pause_child_start = -1
			show_pause()
		else:
			show_menu(), C_BROWN, 28)
	_anchor_end()
	if settings_return == "pause":
		_raise_overlay_children(pause_child_start)


func show_map() -> void:
	screen = "map"
	clear_screen()
	queue_redraw()
	_anchor_begin(anchor_top_shift())
	var map_title := label("PETA PERJALANAN HERI", Vector2(20, 36),
		Vector2(680, 56), 38, C_CREAM)
	map_title.add_theme_color_override("font_shadow_color",
		Color(0.10, 0.16, 0.28, 0.85))
	map_title.add_theme_constant_override("shadow_offset_x", 2)
	map_title.add_theme_constant_override("shadow_offset_y", 3)
	_anchor_end()
	var unlocked := int(data.get("unlocked_stage", 1))
	var stars: Dictionary = data.get("stars", {})
	var sections := [
		["DUNIA NYATA — Tutorial", 1, 3, Color(0.48, 0.29, 0.10)],
		["ISEKAI — Mulai dari Lv.0", 4, 19, Color(0.06, 0.34, 0.36)],
		["ISTANA RAJA IBLIS", 20, 20, Color(0.30, 0.17, 0.48)],
		[L("map.section_sea"), 21, 21, Color(0.05, 0.38, 0.52)],
	]
	# Geometri v0.13.3: tile 104x88 pitch 118x98, seksi rapat agar
	# tile boss (berakhir y828) tidak menimpa tombol Skill Tree
	# (dulu tile boss 794..888 vs tombol y886). Baris tak penuh
	# (Tutorial 3, Stage 19, Stage 20) dipusatkan, tidak berat kiri.
	# Extra tinggi didistribusikan antar-seksi via anchor_dist_shift.
	var y := 104.0
	for sec in sections:
		_anchor_begin(anchor_dist_shift(y))
		var pill_w := 44.0 + float(str(sec[0]).length()) * 15.5
		pill_label(sec[0], Rect2(40, y - 2, pill_w, 36), 25, C_CREAM,
			HORIZONTAL_ALIGNMENT_LEFT)
		y += 38.0
		var ids: Array = range(int(sec[1]), int(sec[2]) + 1)
		var row_start := 0
		while row_start < ids.size():
			var row_ids: Array = ids.slice(row_start,
				mini(row_start + 5, ids.size()))
			var row_w := float(row_ids.size()) * 118.0 - 14.0
			var x := (W - row_w) / 2.0
			for id in row_ids:
				var st := clampi(int(stars.get(str(id), 0)), 0, MAX_STARS)
				var sid := int(id)
				if sid <= unlocked:
					var tile_btn := button(str(sid),
						Rect2(x, y, 104, 72),
						func() -> void: start_stage(sid), sec[3], 30,
						false, true, true)
					_corak_overlay(Rect2(x, y, 104, 72), sec[3],
						tile_btn, 0.50)
					if st > 0:
						# Rating kurir 5 bintang di dasar tile.
						var sl := label("★".repeat(st)
							+ "☆".repeat(MAX_STARS - st),
							Vector2(x + 4, y + 40), Vector2(96, 28),
							17, Color(1.0, 0.82, 0.32))
						sl.autowrap_mode = TextServer.AUTOWRAP_OFF
						sl.add_theme_color_override(
							"font_shadow_color", Color(0, 0, 0, 0.6))
						sl.add_theme_constant_override(
							"shadow_offset_x", 1)
						sl.add_theme_constant_override(
							"shadow_offset_y", 1)
				else:
					var lock_btn := button("Kunci\n%d" % sid,
						Rect2(x, y, 104, 72),
						func() -> void: start_stage(sid), sec[3], 24,
						true, true, true)
					_corak_overlay(Rect2(x, y, 104, 72), sec[3],
						lock_btn, 0.50)
				x += 118.0
			row_start += 5
			y += 80.0
		y += 6.0
		_anchor_end()
	_anchor_begin(anchor_dist_shift(980.0))
	button("Skill Tree", Rect2(52, 852, 300, 58),
		func() -> void: show_skill_tree("map"), C_PURPLE, 27)
	var pending_map := int(data.get("pending_levelups", 0))
	button(L("menu.choose_skill"), Rect2(368, 852, 300, 58),
		func() -> void: show_draft("map"), C_GOLD, 27, pending_map <= 0)
	count_badge(Rect2(368, 852, 300, 58), pending_map)
	var next_stage := GameData.stage_by_id(mini(unlocked, 21))
	panel(Rect2(52, 920, 616, 192), Color(0.08, 0.07, 0.1, 0.85))
	label("Berikutnya: Stage %d" % mini(unlocked, 21),
		Vector2(80, 930), Vector2(560, 36), 27, C_CREAM)
	label(str(next_stage["title"]),
		Vector2(80, 966), Vector2(560, 36), 27, Color(1, 0.88, 0.55))
	var route := GameData.route_text(next_stage)
	var detail := (route + "\n" if route != "" else "") \
		+ star_requirement_text(next_stage)
	var detail_color := Color(1, 1, 1, 0.88)
	if int(next_stage["weight"]) > capacity() and str(next_stage["world"]) == "isekai" \
			and not has_skill_node("bahu_baja"):
		detail = "Paket %d kg > kapasitas %d kg — upgrade Tas Porter!\n%s" % [
			int(next_stage["weight"]), capacity(), detail]
		detail_color = Color(1, 0.75, 0.4)
	label(detail, Vector2(80, 998), Vector2(560, 108), 17, detail_color)
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	button("← Kembali", Rect2(210, 1160, 300, 72), show_menu, C_RED, 32)
	_anchor_end()


func star_requirement_text(st: Dictionary) -> String:
	if str(st.get("world", "")) == "boss":
		return "Rating 5★: sisa HP Heri ≥90%. 4★: ≥70%. 3★: ≥50%."
	var base := "5★ kondisi ≥95% + sisa ≥10 dtk • 4★ ≥80% + ≥5 dtk"
	match arena_boss_for_stage(int(st.get("id", 0))):
		"slime":
			base += "\nBos kecil di ujung: Slime Besar, hindari lompatannya."
		"golem":
			base += "\nBos besar di ujung: Golem 3 lajur, blink melewatinya."
		"wizard":
			base += "\nBos kecil di ujung: Penyihir Liar, hindari sihirnya."
	return base


# Cara Main v0.13.3: 5 kartu geser catchy (ikon + ilustrasi kecil +
# 1 kalimat), bukan dinding teks. Tanpa petunjuk keyboard A/D di HP.
const HOW_CARDS := [
	{"title": "ANTAR PAKETNYA", "color": Color(0.06, 0.34, 0.36),
		"body": "Antar paket antar desa sebelum waktu habis. Geser atau ketuk kiri-kanan layar untuk pindah lajur."},
	{"title": "EXP DARI MENGHINDAR", "color": Color(0.30, 0.17, 0.48),
		"body": "Heri tidak menyerang — ia menghindar. Mengelak +4, nyaris +7, nyaris sempurna +12 EXP!"},
	{"title": "SKILL KABUR PORTER", "color": Color(0.48, 0.29, 0.10),
		"body": "Dash, Teleportasi, Perisai, dan Pengalih: semua skill untuk kabur dan menyelamatkan paket."},
	{"title": "NAIK LEVEL: PILIH 1 DARI 3", "color": Color(0.55, 0.38, 0.08),
		"body": "Tiap naik level, pilih 1 dari 3 kartu skill dari node yang sudah terbuka di skill tree."},
	{"title": "RATING 5★ & BOS", "color": Color(0.45, 0.16, 0.14),
		"body": "Rating penerima 5★: kondisi ≥95% + sisa ≥10 detik. Bos cukup dihindari; di stage 20 bertahan sampai meter Dimensional penuh!"},
]


func show_how(page: int = -1) -> void:
	screen = "how"
	if page >= 0:
		how_page = clampi(page, 0, HOW_CARDS.size() - 1)
	clear_screen()
	queue_redraw()
	var card: Dictionary = HOW_CARDS[how_page]
	var accent: Color = card["color"]
	_anchor_begin(anchor_top_shift())
	label("CARA MAIN", Vector2(80, 44), Vector2(560, 60), 46, C_CREAM)
	_anchor_end()
	_anchor_begin(anchor_dist_shift(620.0))
	# Kartu besar tengah: panel kayu + kertas + pita judul cabang.
	panel_wood(Rect2(52, 150, 616, 780), 28)
	panel(Rect2(64, 162, 592, 756), C_PAPER)
	panel(Rect2(64, 162, 592, 108), accent, 24, 1.0, true, true)
	label(str(card["title"]), Vector2(88, 186), Vector2(544, 60), 34,
		C_CREAM)
	# Ilustrasi kecil per kartu dari aset existing.
	var illus_rect := Rect2(170, 300, 380, 360)
	match how_page:
		0:
			if textures_canon.has("heri_idle_isekai_0"):
				var t0 := TextureRect.new()
				t0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				t0.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				t0.custom_minimum_size = Vector2.ZERO
				t0.texture = textures_canon["heri_idle_isekai_0"]
				_place(t0, illus_rect)
				t0.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ui_layer.add_child(t0)
			if textures_objective.has("paket"):
				ui_sprite_tex(textures_objective["paket"],
					Vector2(520, 560), Vector2(120, 120))
			if textures_objective.has("bendera"):
				ui_sprite_tex(textures_objective["bendera"],
					Vector2(200, 560), Vector2(120, 120))
		1:
			if textures_chibi.has("slime"):
				ui_sprite_tex(textures_chibi["slime"],
					Vector2(250, 480), Vector2(240, 240))
			if textures_canon.has("heri_dash"):
				ui_sprite_tex(textures_canon["heri_dash"],
					Vector2(480, 470), Vector2(260, 260))
			label("+12", Vector2(430, 320), Vector2(160, 60), 44,
				Color(0.10, 0.55, 0.50))
		2:
			var icons := ["btn_dash_v11", "btn_teleport",
				"btn_perisai", "btn_pengalih"]
			var names := ["Dash", "Teleport", "Perisai", "Pengalih"]
			for i in 4:
				var cx := 150.0 + float(i) * 140.0
				if textures_v8.has(icons[i]):
					ui_v8_circle(icons[i],
						Rect2(cx - 58, 380, 116, 116))
				label(names[i], Vector2(cx - 66, 508),
					Vector2(132, 34), 21, C_INK)
			label("35 • 40 • 40 • 25 stamina",
				Vector2(110, 580), Vector2(500, 40), 24, C_BROWN)
		3:
			for i in 3:
				var cx2 := 190.0 + float(i) * 170.0
				var lift := -26.0 if i == 1 else 0.0
				panel(Rect2(cx2 - 74, 330 + lift, 148, 240),
					Color(1.0, 0.82, 0.32) if i == 1 else accent, 18)
				panel(Rect2(cx2 - 62, 342 + lift, 124, 216),
					C_PAPER, 12)
				label("★", Vector2(cx2 - 40, 400 + lift),
					Vector2(80, 70), 52, Color(0.85, 0.62, 0.15))
			label("Pilih 1", Vector2(260, 610), Vector2(200, 44), 28,
				C_TEAL_D)
		4:
			for i in MAX_STARS:
				_star_polygon(Vector2(196 + i * 82,
					380 + ui_anchor_shift_y), 36.0,
					Color(1.0, 0.80, 0.28))
			if textures_result.has("paket-mulus"):
				ui_sprite_tex(textures_result["paket-mulus"],
					Vector2(360, 560), Vector2(220, 220))
	# Satu kalimat penjelasan, besar dan terbaca.
	label(str(card["body"]), Vector2(104, 700), Vector2(512, 150), 29,
		C_INK, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_TOP)
	_anchor_end()
	# Navigasi: panah + titik halaman, anchor tepi bawah aman.
	_anchor_begin(anchor_bottom_shift())
	button("‹", Rect2(64, 1020, 92, 92), func() -> void:
		show_how(how_page - 1), accent, 44, how_page <= 0)
	button("›", Rect2(564, 1020, 92, 92), func() -> void:
		show_how(how_page + 1), accent, 44,
		how_page >= HOW_CARDS.size() - 1)
	label("‹", Vector2(64, 1032), Vector2(92, 68), 52,
		Color(1, 1, 1, 0.35) if how_page <= 0 else C_CREAM)
	label("›", Vector2(564, 1032), Vector2(92, 68), 52,
		Color(1, 1, 1, 0.35) if how_page >= HOW_CARDS.size() - 1
		else C_CREAM)
	for i in HOW_CARDS.size():
		var dot := Panel.new()
		var d := 20.0 if i == how_page else 13.0
		_place(dot, Rect2(360 + (float(i) - 2.0) * 44.0 - d / 2.0,
			1066 - d / 2.0, d, d))
		var dsb := StyleBoxFlat.new()
		dsb.bg_color = Color(1.0, 0.82, 0.32) if i == how_page \
			else Color(1, 1, 1, 0.45)
		dsb.set_corner_radius_all(int(d / 2.0))
		dot.add_theme_stylebox_override("panel", dsb)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(dot)
	label("Geser untuk kartu berikutnya", Vector2(160, 1124),
		Vector2(400, 34), 20, Color(1, 1, 1, 0.85))
	button("← Kembali", Rect2(210, 1168, 300, 72), show_menu, C_RED, 32)
	_anchor_end()


func ui_sprite_tex(tex: Texture2D, center: Vector2, size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2.ZERO
	t.texture = tex
	_place(t, Rect2(center - size / 2.0, size))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(t)
	return t


func show_village() -> void:
	# PROTOTYPE desa (Implemented but Not Verified final): skeleton
	# LOKAL existing, BUKAN skeleton Muzan (belum lolos gate).
	screen = "village"
	clear_screen()
	queue_redraw()
	panel(Rect2(24, 24, 672, 116), Color(0.06, 0.10, 0.08, 0.82), 20)
	label("DESA EMBUN — prototype", Vector2(20, 36), Vector2(680, 56), 36, C_CREAM)
	label("Ketuk/seret jalan • placeholder, tunggu sprite Claude",
		Vector2(40, 92), Vector2(640, 40), 22, C_CREAM)
	var defs := [
		["wanita_desa", Vector2(170, 620), 0.19],
		["anak_desa", Vector2(250, 660), 0.17],
		["penjaga", Vector2(455, 470), 0.19],
		["laras", Vector2(120, 820), 0.19],
		["bram", Vector2(560, 700), 0.20],
		["wanita_desa", Vector2(600, 880), 0.19],
		["anak_desa", Vector2(520, 940), 0.17],
		["penjaga", Vector2(150, 520), 0.19],
		["laras", Vector2(620, 540), 0.19],
		["bram", Vector2(110, 960), 0.20],
	]
	village_npcs.clear()
	for d in defs:
		var npc := HumanSkeleton.new()
		npc.load_skin(str(d[0]))
		npc.position = (d[1] as Vector2) + view_offset
		npc.z_index = 5
		npc.scale = Vector2.ONE * float(d[2]) * npc.skin_scale
		sprite_layer.add_child(npc)
		npc.set_meta("base_y", npc.position.y)
		npc.play("idle")
		village_npcs.append(npc)
	village_heri = HumanSkeleton.new()
	village_heri.load_skin("porter_desa")
	village_target = Vector2(360, 900)
	village_heri.position = village_target + view_offset
	village_heri.z_index = 6
	village_heri.scale = Vector2.ONE * 0.19
	sprite_layer.add_child(village_heri)
	village_heri.play("idle")
	button("🏠 Rumah Wanita", Rect2(36, 1060, 210, 64), func() -> void:
		village_target = Vector2(190, 700)
		village_pending = "rumah", C_BROWN, 22)
	button("🚪 Gerbang", Rect2(474, 1060, 210, 64), func() -> void:
		village_target = Vector2(455, 540)
		village_pending = "gerbang", C_BLUE, 22)
	button("← Menu", Rect2(260, 1150, 200, 64), show_menu, C_RED, 26)


func add_ui_frame(path: String, rect: Rect2) -> void:
	if not ResourceLoader.exists(path):
		return
	var tr := TextureRect.new()
	tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(tr, rect)
	ui_layer.add_child(tr)

func add_frame_tex(name: String, rect: Rect2) -> bool:
	if not textures_frames.has(name):
		return false
	var tr := TextureRect.new()
	tr.texture = textures_frames[name]
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(tr, rect)
	ui_layer.add_child(tr)
	return true


func add_item_icon(shape_id: String, rect: Rect2, rot: int = 0, tilt_deg: float = 0.0) -> bool:
	if not textures_items.has(shape_id):
		return false
	var tr := TextureRect.new()
	tr.texture = textures_items[shape_id]
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Rotasi ganjil: gambar di rect tertukar lalu diputar di tengah
	# footprint agar ikon multi-kotak tidak menyusut.
	var draw_rect := rect
	if rot % 2 == 1:
		draw_rect = Rect2(rect.get_center() - Vector2(rect.size.y, rect.size.x) / 2.0,
			Vector2(rect.size.y, rect.size.x))
	_place(tr, draw_rect)
	tr.pivot_offset = draw_rect.size / 2.0
	tr.rotation = float(rot % 4) * PI / 2.0 + deg_to_rad(tilt_deg)
	ui_layer.add_child(tr)
	return true


func add_lock_silhouette(rect: Rect2) -> void:
	# v0.13.29 (keluhan Guren): gembok sel terkunci hanya siluet
	# hitam kecil transparan, bukan emoji emas mencolok, agar
	# fokus mata tetap ke barang di sel terbuka tengah.
	# v0.13.30: lebih kecil + pudar lagi (alpha 0.34) supaya
	# area terkunci terbaca satu bidang redup, bukan 28 ikon.
	var c := Control.new()
	c.name = "lock_silhouette"
	c.set_meta("lock_silhouette", true)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(c, rect)
	c.draw.connect(func() -> void:
		var col := Color(0.05, 0.03, 0.02, 0.34)
		var ctr := c.size / 2.0
		c.draw_arc(ctr + Vector2(0, -2), 5.5, PI, TAU, 24, col, 3.5, true)
		var body := StyleBoxFlat.new()
		body.bg_color = col
		body.set_corner_radius_all(4)
		c.draw_style_box(body, Rect2(ctr + Vector2(-8, -3), Vector2(16, 13))))
	ui_layer.add_child(c)
	c.queue_redraw()


func _bag_grid(gx0: float, gy0: float, cell: float, refresh: Callable) -> void:
	# Grid tas 8x5 bersama profil + Serikat: sel terbuka cokelat,
	# terkunci abu gelap transparan + siluet gembok hitam.
	var occ := inv_occupied()
	var origins := {}
	for it in data.get("inventory_placed", []):
		origins[Vector2i(int(it["x"]), int(it["y"]))] = true
	for yy in inv_rows():
		for xx in inv_cols():
			var shape_here := str(occ.get(Vector2i(xx, yy), ""))
			var unlocked := inv_cell_unlocked(xx, yy)
			# Sel terkunci inset 1px (hampir menyatu) vs terbuka 2px:
			# area terkunci terbaca satu bidang redup, bukan kotak-
			# kotak beroutline hitam (keluhan Guren v0.13.30).
			var inset := 2.0 if unlocked else 1.0
			var rect := Rect2(gx0 + xx * cell + inset, gy0 + yy * cell + inset,
				cell - inset * 2.0, cell - inset * 2.0)
			# Terbuka kosong: cokelat hangat interior tas. Terkunci:
			# taupe hangat transparan menyatu kulit tas, sedikit
			# lebih gelap dari sel terbuka, tanpa kesan hitam.
			var col := Color(0.23, 0.16, 0.09, 0.98) if unlocked else Color(0.19, 0.155, 0.115, 0.66)
			if shape_here != "":
				col = Color.html(str(shape_defs()[shape_here].get("color", "#e8a33d"))).darkened(0.45 if textures_items.has(shape_here) else 0.25)
			# Sel tas tetap kotak-kotak lama tanpa bingkai persegi
			# (koreksi Guren: bingkai itu hanya untuk gear/mount,
			# bagian luar tas sudah sesuai).
			var slot_panel := panel(rect, col, 8 if unlocked else 5, 1.0, false)
			var ssb := slot_panel.get_theme_stylebox("panel") as StyleBoxFlat
			if ssb:
				# Terkunci: garis pisah nyaris tak terlihat (krem
				# 5% alpha), BUKAN outline hitam yang aneh/menyaingi
				# barang. Terbuka tetap bingkai emas tipis.
				ssb.border_color = Color(0.85, 0.64, 0.28) if unlocked else Color(0.95, 0.82, 0.58, 0.05)
				ssb.set_border_width_all(2 if unlocked else 1)
				ssb.shadow_size = 0
			if shape_here != "" and origins.has(Vector2i(xx, yy)) and not textures_items.has(shape_here):
				var sdef: Dictionary = shape_defs()[shape_here]
				label(str(sdef.get("glyph", "📦")), rect.position, rect.size, 26, C_CREAM)
			if not unlocked:
				add_lock_silhouette(rect)
			var cell_btn := Button.new()
			_place(cell_btn, rect)
			var empty_sb := StyleBoxEmpty.new()
			for st_name in ["normal", "hover", "pressed", "focus"]:
				cell_btn.add_theme_stylebox_override(st_name, empty_sb)
			cell_btn.pressed.connect(func() -> void:
				if not inv_cell_unlocked(xx, yy):
					toast("Slot terkunci — upgrade Tas Porter untuk membuka.")
				elif inv_selected >= 0:
					if inv_place_selected(xx, yy):
						refresh.call()
					else:
						toast("Tidak muat / tabrakan / slot terkunci — coba rotasi.")
				elif inv_remove_at(xx, yy):
					refresh.call())
			ui_layer.add_child(cell_btn)
	# Ikon barang utuh mengikuti footprint sel yang ditempati
	# (1 kotak sekarang; multi-kotak otomatis membentang bounds).
	for it in data.get("inventory_placed", []):
		var isid := str(it["shape"])
		if textures_items.has(isid):
			var ib := shape_bounds(isid, int(it["rot"]))
			add_item_icon(isid, Rect2(gx0 + int(it["x"]) * cell + 4,
				gy0 + int(it["y"]) * cell + 4,
				ib.x * cell - 8, ib.y * cell - 8), int(it["rot"]))


func show_profile() -> void:
	if inv_normalize_placed():
		save_game()
	screen = "profile"
	clear_screen()
	queue_redraw()
	# Split portrait ala RPG: atas karakter + slot gear kiri/kanan, bawah inventory.
	# Anchor distribusi: layout mengisi rasio tinggi (20:9) tanpa
	# strip kosong besar atas-bawah; 16:9 tetap persis.
	_anchor_begin(anchor_top_shift())
	label("PROFIL HERI", Vector2(20, 12), Vector2(680, 50), 42, C_CREAM)
	label("Koin: %d   Lv.%d   %s" % [int(data.get("coins", 0)), level(),
		MetaData.active_title_label(data)], Vector2(40, 62), Vector2(640, 38), 27, C_CREAM)
	_anchor_end()
	_anchor_begin(anchor_dist_shift(340.0))
	panel(Rect2(44, 138, 632, 404), Color(0.08, 0.10, 0.08, 0.88), 10, 1.0, false)
	add_ui_frame("res://assets/ui_frames/equipment_frame.png", Rect2(8, 104, 704, 452))
	var profile_rig := make_rig("heri_porter" if bool(data.get("isekai_started", false)) else "heri_motor",
		Vector2(360, 348 + anchor_dist_shift(340.0)), 1.62, true)
	# Panel profil ada di ui_layer (z60) di atas sprite_layer; tanpa ini
	# Heri tertutup panel alpha dan terbaca gelap (QC v0.13.13).
	(profile_rig["root"] as Node2D).z_index = 65
	idle_rigs.append(profile_rig)
	# Indikator mount terpasang di samping Heri (sprite mount nyata,
	# bukan hanya label slot): kuda/serigala saja, gerobak tanpa sprite.
	var prof_mid := str(data.get("mount_equipped", "none"))
	if prof_mid in ["kuda", "serigala"] and textures_mount.has(prof_mid + "_0"):
		var mtex: Texture2D = textures_mount[prof_mid + "_0"]
		var m_h := 196.0
		var m_w := m_h * float(mtex.get_width()) / float(mtex.get_height())
		var mrect := ui_sprite_tex(mtex,
			Vector2(468, 428 + anchor_dist_shift(340.0)), Vector2(m_w, m_h))
		mrect.z_index = 64
	# v0.13.29 (bug Guren): tiap slot berlabel jelas termasuk
	# yang kosong (Aksesori). v0.13.30: kotak gear/mount
	# PERSEGI 124x124 simetris (margin kiri=kanan 46, pitch
	# baris sama), tekstur slot sudah dipad persegi.
	var mount_label := str(mount_equipped().get("label_id", "Kosong"))
	if prof_mid == "none" or mount_label == "":
		mount_label = "Kosong"
	var slots := [
		["Mount", mount_label],
		["Tas", "Lv.%d/4" % upgrade_level("tas")],
		["Sepatu", "Lv.%d/4" % upgrade_level("sepatu")],
		["Syal/Jubah", "Lv.%d/4" % upgrade_level("jubah")],
		["Skin", str(data.get("active_skin", "canon")).capitalize()],
		["Aksesori", "Kosong"],
	]
	for i in slots.size():
		var col := i % 2
		var row := i / 2
		var x := 46.0 if col == 0 else 720.0 - 46.0 - 124.0
		var y := 146.0 + row * 132.0
		var slot_frame := "slot_legend" if i == 0 and prof_mid in ["kuda", "serigala"] else "slot_biasa"
		if not add_frame_tex(slot_frame, Rect2(x, y, 124, 124)):
			panel(Rect2(x, y, 124, 124), C_PAPER, 14)
		# Ikon gear tanpa kotak aset Guren di dalam bingkai kita:
		# judul atas, ikon tengah, nilai bawah. Mount kosong dan
		# aksesori kosong ikonnya diredupkan, bukan disembunyikan.
		var gear_id: String = ["mount", "tas", "sepatu", "syal", "skin", "aksesori"][i]
		if textures_gear.has(gear_id):
			var gicon := ui_sprite_tex(textures_gear[gear_id],
				Vector2(x + 62, y + 63), Vector2(60, 60))
			gicon.set_meta("gear_icon", gear_id)
			if (gear_id == "mount" and prof_mid == "none") or gear_id == "aksesori":
				gicon.modulate = Color(0.55, 0.55, 0.60, 0.75)
		label(slots[i][0], Vector2(x, y + 13), Vector2(124, 24), _fit_font_size(str(slots[i][0]), 17, 84.0), C_CREAM)
		label(slots[i][1], Vector2(x, y + 90), Vector2(124, 24), _fit_font_size(str(slots[i][1]), 16, 96.0), Color(0.95, 0.88, 0.70))
	_anchor_end()
	_anchor_begin(anchor_dist_shift(820.0))
	pill_label("Berat %d kg • nyaman ≤%d • Kec %d%%" % [total_weight_kg(), comfort_weight_kg(), int(weight_speed_factor()*100)], Rect2(130, 560, 460, 44), 23, Color(0.98, 0.90, 0.72), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	# Tas kulit: bingkai cokelat, tali+gesper emas, grid seolah di dalam tas.
	# Grid 8x5 memenuhi interior tas (x104..616) tanpa space hitam
	# kiri-kanan; cell 64px, pusat grid = pusat layar/tas.
	var cell := 64.0
	var bag_w := 704.0
	var bag_h := 412.0
	var bag_x := 8.0
	panel(Rect2(96, 648, 528, 336), Color(0.145, 0.10, 0.06, 0.98), 10, 1.0, false)
	var gx0 := (720.0 - cell * inv_cols()) / 2.0
	var gy0 := 656.0
	_bag_grid(gx0, gy0, cell, show_profile)
	add_ui_frame("res://assets/ui_frames/bag_frame.png", Rect2(bag_x, 608, bag_w, bag_h))
	# Label tas digambar sesudah frame agar tidak tertutup ornamen atas.
	pill_label("TAS PORTER 8x5 • terbuka %d/40 • %d/%d kg" % [inv_unlocked_count(), total_weight_kg(), comfort_weight_kg()],
		Rect2(110, 618, 500, 42), 23, Color(0.98, 0.88, 0.62), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	var tray_y := 1026.0
	# Tray ungu diganti menu Serikat (v0.13.29): barang berserakan
	# di meja atas, di-drag ke tas Heri di bawah.
	var tray_count := (data.get("inventory_tray", []) as Array).size()
	button("Serikat Kurir — susun %d barang di meja ›" % tray_count,
		Rect2(70, tray_y, 580, 72), show_guild, C_BLUE, 24)
	label("Terpasang di tas: +%d%% koin • berat %d/%d kg" % [inv_coin_bonus_pct(), total_weight_kg(), comfort_weight_kg()],
		Vector2(40, tray_y + 76), Vector2(640, 30), 20, C_CREAM)
	var mount_btns := [["gerobak", "Gerobak", 24.0, 150.0],
		["kuda", "Kuda", 182.0, 150.0],
		["serigala", "Serigala", 340.0, 170.0]]
	for mb in mount_btns:
		var mid2 := str(mb[0])
		var mdef := MetaData.mount_by_id(mid2)
		var mlabel := "%s\n%s" % [str(mb[1]),
			"dipakai" if str(data.get("mount_equipped", "")) == mid2 else ("pakai" if mid2 in data.get("mount_owned", []) else "%d koin" % int(mdef.get("cost", 0)))]
		button(mlabel, Rect2(float(mb[2]), 1140, float(mb[3]), 58),
			func() -> void:
				if buy_mount(mid2):
					show_profile()
				else:
					toast("Koin tidak cukup!"), C_GREEN, 19)
	button("Upgrade\ntas →", Rect2(518, 1140, 178, 58), show_shop, C_BLUE, 20)
	button("← Kembali", Rect2(210, 1206, 300, 58), show_menu, C_RED, 26)
	_anchor_end()


func _guild_drag_event(event: InputEvent, idx: int, sid: String) -> void:
	# Drag barang dari meja Serikat ke tas: tekan = ambil (ghost
	# mengikuti jari), lepas di grid = pasang; lepas di meja =
	# tetap terpilih (tap sel tas juga bisa, fallback tap-tap).
	var pos := Vector2.ZERO
	var pressed := false
	var released := false
	var motion := false
	if event is InputEventScreenTouch:
		pos = (event as InputEventScreenTouch).position
		pressed = (event as InputEventScreenTouch).pressed
		released = not pressed
	elif event is InputEventScreenDrag:
		pos = (event as InputEventScreenDrag).position
		motion = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pos = (event as InputEventMouseButton).position
		pressed = (event as InputEventMouseButton).pressed
		released = not pressed
	elif event is InputEventMouseMotion and guild_drag_idx == idx:
		pos = (event as InputEventMouseMotion).position
		motion = true
	else:
		return
	var design := pos - view_offset
	if pressed:
		if inv_selected != idx:
			inv_rot = 0
		inv_selected = idx
		guild_drag_idx = idx
		if guild_ghost:
			guild_ghost.queue_free()
		guild_ghost = TextureRect.new()
		guild_ghost.texture = textures_items.get(sid)
		guild_ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		guild_ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		guild_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		guild_ghost.modulate = Color(1, 1, 1, 0.88)
		guild_ghost.z_index = 200
		var b := shape_bounds(sid, inv_rot)
		guild_ghost.size = Vector2(b.x * 60.0, b.y * 60.0)
		guild_ghost.position = design - guild_ghost.size / 2.0
		ui_layer.add_child(guild_ghost)
	elif motion and guild_drag_idx == idx and guild_ghost:
		guild_ghost.position = design - guild_ghost.size / 2.0
	elif released and guild_drag_idx == idx:
		guild_drag_idx = -1
		if guild_ghost:
			guild_ghost.queue_free()
			guild_ghost = null
		var cell := 64.0
		var b2 := shape_bounds(sid, inv_rot)
		var gx := int(floor((design.x - guild_grid_origin.x) / cell)) - b2.x / 2
		var gy := int(floor((design.y - guild_grid_origin.y) / cell)) - b2.y / 2
		if design.y >= guild_grid_origin.y - 20.0:
			if inv_place_selected(gx, gy):
				show_guild()
				return
			toast("Tidak muat / tabrakan / slot terkunci — coba rotasi.")
		show_guild()


func _table_item_shadow(sid: String, rect: Rect2, tilt_deg: float,
		color: Color, grow_px: float = 0.0) -> void:
	# v0.13.32 (keluhan Guren): bayangan barang di meja bukan
	# elips datar generik. Siluet ikon itu sendiri digambar
	# hitam transparan, dipipihkan vertikal seperti benda
	# tidur di permukaan meja, lalu di-blur dengan beberapa
	# salinan offset kecil beralpha rendah mengikuti bentuk.
	# v0.13.33 (keluhan Guren): bayangan sebelumnya terlalu
	# jauh dari meja/barang terkesan melayang. Contact shadow
	# kini rapat di alas benda: pusat hanya +16% tinggi ikon
	# (sebelumnya +30%), geser x 3px, blur diperkecil 2,5/5px
	# (sebelumnya 4/8px) agar menempel, bukan terlepas di bawah.
	if not textures_items.has(sid):
		return
	var base := Rect2(
		rect.get_center() + Vector2(2.0, rect.size.y * 0.08)
			- Vector2(rect.size.x * 1.04 + grow_px * 2.0,
				rect.size.y * 0.58 + grow_px) / 2.0,
		Vector2(rect.size.x * 1.04 + grow_px * 2.0,
			rect.size.y * 0.58 + grow_px))
	var offsets := [Vector2.ZERO]
	for k in 8:
		var ang := TAU * float(k) / 8.0
		offsets.append(Vector2(cos(ang), sin(ang)) * 2.0)
	for k in 8:
		var ang2 := TAU * float(k) / 8.0 + PI / 8.0
		offsets.append(Vector2(cos(ang2), sin(ang2)) * 4.0)
	for oi in offsets.size():
		var tr := TextureRect.new()
		tr.name = "guild_item_shadow"
		tr.set_meta("guild_shadow", true)
		tr.texture = textures_items[sid]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		# SCALE (bukan keep-aspect): siluet dipipihkan jadi
		# proyeksi benda tidur di meja.
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var a := color.a
		if oi > 8:
			a *= 0.35
		elif oi > 0:
			a *= 0.55
		tr.modulate = Color(color.r, color.g, color.b, a)
		_place(tr, Rect2(base.position + offsets[oi], base.size))
		tr.pivot_offset = base.size / 2.0
		tr.rotation = deg_to_rad(tilt_deg)
		ui_layer.add_child(tr)


func show_guild() -> void:
	# Menu Serikat Kurir (v0.13.29, aset Guren): barang kiriman
	# berserakan di meja atas, drag ke tas Heri di bawah.
	if inv_normalize_placed():
		save_game()
	screen = "guild"
	guild_drag_idx = -1
	guild_ghost = null
	clear_screen()
	queue_redraw()
	pill_label("SERIKAT KURIR", Rect2(190, 12, 340, 48), 28, Color(0.98, 0.90, 0.72), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	var tray: Array = data.get("inventory_tray", [])
	var pages := maxi(int(ceil(float(tray.size()) / 8.0)), 1)
	inv_page = clampi(inv_page, 0, pages - 1)
	if tray.is_empty():
		label("Meja kosong — semua barang sudah di tas.", Vector2(60, 300), Vector2(600, 40), 24, C_CREAM)
	# v0.13.32 (keluhan Guren): barang berserakan acak di
	# TENGAH meja (bukan di pinggir dekat prop buku/lentera),
	# boleh saling tindih seperti tumpukan barang nyata, tanpa
	# relaksasi anti-tumpang-tindih. Bayangan = siluet blur
	# mengikuti bentuk benda tidur, bukan elips. Posisi
	# deterministik per barang (hash id+kemunculan) agar stabil
	# saat refresh dan barang lain tidak melompat saat satu
	# diambil. Terpilih = glow emas siluet blur yang sama;
	# nama+berat tampil di baris petunjuk bawah meja.
	var anchors := [Vector2(252, 262), Vector2(362, 240), Vector2(472, 264),
		Vector2(288, 342), Vector2(408, 326), Vector2(502, 352),
		Vector2(332, 422), Vector2(458, 426)]
	var used_anchor := {}
	var entries: Array = []
	for pi in 8:
		var i := inv_page * 8 + pi
		if i >= tray.size():
			break
		var sid := str(tray[i])
		var occ_n := 0
		for j in i:
			if str(tray[j]) == sid:
				occ_n += 1
		var h := absi(hash(sid + "#" + str(occ_n)))
		var ai := h % anchors.size()
		while used_anchor.has(ai):
			ai = (ai + 1) % anchors.size()
		used_anchor[ai] = true
		var bnd := shape_bounds(sid, 0)
		var iw := clampf(float(bnd.x) * 48.0, 70.0, 152.0)
		var ih := clampf(float(bnd.y) * 48.0, 60.0, 138.0)
		var ctr: Vector2 = anchors[ai] + Vector2(float((h >> 3) % 53) - 26.0,
			float((h >> 9) % 37) - 18.0)
		# Cluster tengah meja saja: pusat barang tetap jauh dari
		# pinggir/prop sudut; tindih antarbarang dibiarkan.
		ctr.x = clampf(ctr.x, 205.0, 515.0)
		ctr.y = clampf(ctr.y, 222.0, 442.0)
		entries.append({"i": i, "sid": sid, "ctr": ctr, "w": iw, "h": ih,
			"tilt": float((h >> 15) % 29) - 14.0})
	# Barang lebih dekat (y besar) digambar & menerima sentuhan
	# di depan barang belakang, seperti tumpukan di meja nyata.
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a["ctr"] as Vector2).y < (b["ctr"] as Vector2).y)
	for e in entries:
		var i := int(e["i"])
		var sid := str(e["sid"])
		var ctr := e["ctr"] as Vector2
		var iw := float(e["w"])
		var ih := float(e["h"])
		var icon_rect := Rect2(ctr - Vector2(iw, ih) / 2.0, Vector2(iw, ih))
		if i == inv_selected:
			_table_item_shadow(sid, icon_rect, float(e["tilt"]),
				Color(1.0, 0.78, 0.25, 0.55), 14.0)
		_table_item_shadow(sid, icon_rect, float(e["tilt"]),
			Color(0.08, 0.03, 0.01, 0.40))
		if not add_item_icon(sid, icon_rect, 0, float(e["tilt"])):
			draw_shape_mini(sid, 0, icon_rect.grow(-8.0))
		var hit := Control.new()
		hit.name = "guild_item_%d" % i
		hit.set_meta("guild_scatter", true)
		hit.mouse_filter = Control.MOUSE_FILTER_STOP
		_place(hit, icon_rect.grow(4.0))
		var idx := i
		var shape_id := sid
		hit.gui_input.connect(func(event: InputEvent) -> void:
			_guild_drag_event(event, idx, shape_id))
		ui_layer.add_child(hit)
	var hint := "Drag barang di meja ke tas di bawah"
	if inv_selected >= 0 and inv_selected < tray.size():
		var sdef: Dictionary = shape_defs().get(str(tray[inv_selected]), {})
		hint = "%s %dkg — drag ke tas di bawah" % [
			str(sdef.get("label_id", tray[inv_selected])),
			int(sdef.get("weight_kg", 0))]
	label(hint, Vector2(40, 492), Vector2(640, 34), 21, C_CREAM)
	# Tas Heri di bawah, di atas panel ungu gambar Serikat.
	panel(Rect2(96, 660, 528, 336), Color(0.145, 0.10, 0.06, 0.98), 10, 1.0, false)
	guild_grid_origin = Vector2(104, 668)
	_bag_grid(guild_grid_origin.x, guild_grid_origin.y, 64.0, show_guild)
	add_ui_frame("res://assets/ui_frames/bag_frame.png", Rect2(8, 620, 704, 412))
	pill_label("TAS HERI 8x5 • terbuka %d/40 • %d/%d kg" % [inv_unlocked_count(), total_weight_kg(), comfort_weight_kg()],
		Rect2(110, 630, 500, 42), 23, Color(0.98, 0.88, 0.62), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	button("⟳ Rotasi %d°" % (inv_rot * 90), Rect2(36, 1048, 200, 68), func() -> void:
		inv_rot = (inv_rot + 1) % 4
		show_guild(), C_BLUE, 23, false, true, false, "ungu")
	button("Meja %d/%d ›" % [inv_page + 1, pages], Rect2(260, 1048, 200, 68), func() -> void:
		inv_page = (inv_page + 1) % pages
		show_guild(), C_BLUE, 23, false, true, false, "ungu")
	button("← Profil", Rect2(484, 1048, 200, 68), show_profile, C_RED, 24,
		false, true, false, "cokelat")
	label("Terpasang di tas: +%d%% koin" % inv_coin_bonus_pct(), Vector2(40, 1126), Vector2(640, 34), 21, C_CREAM)


func show_shop() -> void:
	screen = "shop"
	clear_screen()
	queue_redraw()
	_anchor_begin(anchor_top_shift())
	label("UPGRADE PORTER", Vector2(20, 44), Vector2(680, 60), 40, C_CREAM)
	label("Koin: %d    Lv.%d    Kapasitas: %d kg" % [int(data.get("coins", 0)), level(), capacity()],
		Vector2(40, 108), Vector2(640, 44), 30, C_CREAM)
	var icons := {"tas": "icon_bag", "sepatu": "icon_boot", "jubah": "icon_cloak"}
	var icon_fallback := {"tas": "package_reguler", "sepatu": "boot", "jubah": "cloak"}
	_anchor_end()
	var y := 190.0
	for key in ["tas", "sepatu", "jubah"]:
		_anchor_begin(anchor_dist_shift(y + 108.0))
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
		_anchor_end()
		y += 244
	_anchor_begin(anchor_dist_shift(1000.0))
	hud_toast = label("", Vector2(64, 1084), Vector2(592, 48), 30, Color(1, 0.9, 0.6))
	# panel info nyata mengisi ruang bawah (QC v0.9: kosong bawah shop)
	panel(Rect2(52, 924, 616, 150), C_PAPER)
	label("Kapasitas %d kg  •  Stamina maks %d  •  Lv.%d" \
			% [capacity(), int(max_stamina()), level()],
			Vector2(76, 938), Vector2(568, 38), 25, C_INK)
	label("Skill tree: %d/15 node dimiliki • 3 cabang\nPilih 1 dari 3 kartu tiap naik level" \
			% nodes_owned().size(),
			Vector2(76, 982), Vector2(568, 72), 23, C_BROWN)
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	button("← Kembali", Rect2(210, 1150, 300, 76), show_menu, C_RED, 32)
	_anchor_end()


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
	_start(GameData.daily_stage(today,
		int(data.get("unlocked_stage", 1))), true)


func start_stage(id: int) -> void:
	_start(GameData.stage_by_id(id), false)


func _start(st: Dictionary, daily: bool) -> void:
	stage = st
	is_daily = daily
	screen = "game"
	show_hint()
	clear_screen()
	paused = false
	finished = false
	lane = 1
	player_x = LANES[1]
	distance_done = 0.0
	condition = 100.0
	stamina = max_stamina()
	run_stamina = max_run_stamina()
	run_mode = true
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
	route_near_toast_done = false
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
	player_rig = make_rig("heri_swim" if _is_sea() else (
		"heri_motor" if stage["world"] == "real" else (
		"heri_mount" if active_mount_id() != "" else "heri_porter")),
		Vector2(player_x, PLAYER_Y), 0.74 if stage["world"] == "real" else 0.76)
	player_node = player_rig["root"]
	player_node.z_index = int((PLAYER_Y + 240.0) / 4.0) + 40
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
	var pre_sid := int(stage.get("id", 0))
	var show_pre := cutscene_should_show(pre_sid, "pre",
		route_first_clear, daily)
	if prompt_text == "" and not show_pre:
		# Dialog pre first-clear menggantikan toast intro (tidak
		# duplikasi teks); replay/daily toast seperti biasa.
		toast(str(stage["intro"]), 4.2)
	if overweight_penalty():
		toast("! Paket %d kg > kapasitas %d kg: kecepatan -8%%. Upgrade Tas Porter!" %
			[int(stage["weight"]), capacity()], 4.2)
	if stage["world"] == "real" and not bool(data.get("muted", false)):
		engine_player.play()
	queue_redraw()
	# Dialog pre Stage 5-21 hanya first-clear (belum ada bintang),
	# rute pause di belakang overlay; replay/daily tidak diganggu.
	# Termasuk transisi gelap T3-T8 di depan dialognya.
	if show_pre:
		show_dialog_overlay(stage_dialog_title(pre_sid, "pre"),
			stage_pre_lines(pre_sid), Callable(),
			stage_dialog_skip_key(pre_sid, "pre"))


func _skill_button(key: String, text: String, rect: Rect2,
		cb: Callable, color: Color, icon_v8: String) -> Button:
	# Tombol skill lingkaran ikon 88px (poin 6 Amani): rect 100x104
	# strip kanan x600..700 / kiri x20..120 (margin tepi 20, safe-area
	# via _place), label di dalam dasar lingkaran, bukan strip bawah.
	# Callback dibungkus guard suppress: swipe yang mulai di atas
	# tombol tidak boleh memicu skill saat lepas.
	var glow := panel(Rect2(rect.position + Vector2(6, 0),
		Vector2(SKILL_ICON, SKILL_ICON)),
		Color(1.0, 0.80, 0.35, 0.28), 44, 1.0, false)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var guarded := func() -> void:
		if time_alive < suppress_skill_until:
			return
		cb.call()
	var b := button("", rect, guarded, Color(color, 0.0), 19, false,
		false, true)
	for st8 in ["normal", "hover", "pressed", "disabled"]:
		var sb8 := b.get_theme_stylebox(st8) as StyleBoxFlat
		if sb8:
			sb8.bg_color = Color(0, 0, 0, 0) if (icon_v8 != "" and \
				textures_v8.has(icon_v8)) or (key == "move" and \
				textures_v8.has("btn_dash_v11")) else color
			sb8.set_corner_radius_all(44)
			sb8.border_color = Color(0.90, 0.68, 0.30, 0.95)
			sb8.set_border_width_all(0 if (icon_v8 != "" and \
				textures_v8.has(icon_v8)) or (key == "move" and \
				textures_v8.has("btn_dash_v11")) else 3)
			sb8.content_margin_left = 6
			sb8.content_margin_right = 6
	if icon_v8 != "":
		b.set_meta("icon_node", ui_v8_circle(icon_v8,
			Rect2(rect.position + Vector2(6, 0),
				Vector2(SKILL_ICON, SKILL_ICON))))
	elif key == "move" and textures_v8.has("btn_dash_v11"):
		# v0.11 Dash: chevron kecepatan teal (bukan pusaran portal,
		# beda jelas dari Teleport ungu & Teleport* ber-badge segel)
		b.set_meta("icon_node", ui_v8_circle("btn_dash_v11",
			Rect2(rect.position + Vector2(6, 0),
				Vector2(SKILL_ICON, SKILL_ICON))))
	# Label di BAWAH lingkaran ikon (ikon 88px, label mulai +84):
	# label di dasar lingkaran (+64) tertimpa badge koin ikon
	# btn_teleport_loan di bos10 (QC v0.13.6). Outline/shadow
	# menjaga keterbacaan di atas background jalan.
	var lb := label(text, rect.position + Vector2(0, 84),
		Vector2(rect.size.x, 26), 18, C_CREAM)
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
	hud_controls.clear()
	# HUD poin 4+5 Amani (v0.13.1), panel tetap 688x150: judul+koin /
	# baris objektif tujuan / Kondisi+Stamina bar 20px+persen /
	# track progres paket->bendera; EXP strip tipis 6px di dasar.
	# v0.13.3: panel HUD anchor tepi atas aman (tidak melayang di
	# rasio tinggi), toast anchor bawah, tombol skill distribusi
	# bawah parsial (jarak jempol tidak berubah drastis).
	_anchor_begin(anchor_top_shift())
	panel_wood(Rect2(16, 14, 688, 150), 20)
	hud_top = label("", Vector2(36, 18), Vector2(424, 36), 26, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	hud_top.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_top.clip_text = true
	hud_coin = label("🪙 0", Vector2(468, 20), Vector2(120, 32), 20,
		Color(1, 0.88, 0.55), HORIZONTAL_ALIGNMENT_RIGHT)
	hud_coin.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_mid = label("", Vector2(36, 54), Vector2(552, 34), 22,
		Color(1, 0.88, 0.55), HORIZONTAL_ALIGNMENT_LEFT)
	hud_mid.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_mid.clip_text = true
	# pause inset 16 dari tepi panel; rect teks berakhir 24px sebelum pause
	var pause_btn := button("II", Rect2(612, 35, 76, 76), show_pause,
		Color(0.30, 0.19, 0.11, 0.95), 34, false, false, true)
	for st8 in ["normal", "hover", "pressed", "disabled"]:
		var psb := pause_btn.get_theme_stylebox(st8) as StyleBoxFlat
		if psb:
			psb.set_corner_radius_all(38)
	hud_controls.append(pause_btn)
	if textures_v8.has("btn_pause"):
		pause_btn.text = ""
		var pause_icon := ui_v8_circle("btn_pause", Rect2(610, 33, 80, 80))
		if pause_icon:
			hud_controls.append(pause_icon)
	# Kondisi/Stamina diprioritaskan: label fs20, bar 20px, persen
	# Kondisi di ujung bar. Panjang visual kedua bar sama (150px).
	label("HP Heri" if stage["world"] == "boss" else "Kondisi",
		Vector2(36, 88), Vector2(82, 28), 20, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	hud_bar_bg = ColorRect.new()
	_place(hud_bar_bg, Rect2(120, 92, 154, 20))
	hud_bar_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(hud_bar_bg)
	hud_bar_fg = ColorRect.new()
	_place(hud_bar_fg, Rect2(122, 94, 150, 16))
	bar_full_w = hud_bar_fg.size.x
	hud_bar_fg.color = C_TEAL_L
	ui_layer.add_child(hud_bar_fg)
	hud_cond_pct = label("100%", Vector2(278, 88), Vector2(56, 28), 19,
		C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	label("Skill", Vector2(342, 88), Vector2(82, 28), 20, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	var stam_bg := ColorRect.new()
	_place(stam_bg, Rect2(428, 92, 154, 20))
	stam_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(stam_bg)
	hud_stamina_fg = ColorRect.new()
	_place(hud_stamina_fg, Rect2(430, 94, 150, 16))
	stamina_full_w = hud_stamina_fg.size.x
	hud_stamina_fg.color = C_UNGU_L
	ui_layer.add_child(hud_stamina_fg)
	# Mode lari/jalan + bar stamina lari (terpisah dari skill)
	hud_run_bg = ColorRect.new()
	var run_bg := hud_run_bg
	_place(run_bg, Rect2(20, 1006, 154, 18))
	run_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(run_bg)
	hud_run_fg = ColorRect.new()
	_place(hud_run_fg, Rect2(22, 1008, 150, 14))
	hud_run_fg.color = Color(0.45, 0.95, 0.55)
	ui_layer.add_child(hud_run_fg)
	hud_run_label = label("Stamina lari", Vector2(20, 978), Vector2(154, 26), 18, C_CREAM,
		HORIZONTAL_ALIGNMENT_LEFT)
	hud_run_btn = button("🏃 LARI", Rect2(20, 1030, 154, 62), toggle_run_mode, C_GREEN, 24)
	hud_rest_btn = button("🌳 Istirahat", Rect2(186, 1030, 124, 62), show_rest, C_BROWN, 19)
	hud_controls.append_array([run_bg, hud_run_fg, hud_run_label, hud_run_btn,
		hud_rest_btn])
	# Track progres rute: ikon paket -> bendera rect 40px (konten
	# tampil 32-35px, aset ui_objective Wowo) di ujung kanan. Boss:
	# track disembunyikan di _update_hud (meter Dimensional di bawah).
	var route_bg := ColorRect.new()
	route_bg.name = "hud_route_track"
	_place(route_bg, Rect2(104, 132, 476, 8))
	route_bg.color = Color(0, 0, 0, 0.55)
	ui_layer.add_child(route_bg)
	hud_route_fg = ColorRect.new()
	_place(hud_route_fg, Rect2(104, 132, 0, 8))
	hud_route_fg.color = Color(0.20, 0.75, 0.70)
	ui_layer.add_child(hud_route_fg)
	if textures_objective.has("paket"):
		hud_route_pkg = TextureRect.new()
		hud_route_pkg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hud_route_pkg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hud_route_pkg.custom_minimum_size = Vector2.ZERO
		hud_route_pkg.texture = textures_objective["paket"]
		_place(hud_route_pkg, Rect2(86, 118, 36, 36))
		hud_route_pkg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(hud_route_pkg)
	if textures_objective.has("bendera"):
		hud_route_flag = TextureRect.new()
		hud_route_flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hud_route_flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hud_route_flag.custom_minimum_size = Vector2.ZERO
		hud_route_flag.texture = textures_objective["bendera"]
		_place(hud_route_flag, Rect2(584, 118, 36, 36))
		hud_route_flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(hud_route_flag)
	# EXP menyusut: strip tipis 6px di dasar panel + "Lv.X" kecil;
	# angka x/y dibuang dari gameplay (tetap di hasil/skill tree).
	hud_exp_label = label("Lv.0", Vector2(36, 122), Vector2(52, 24), 17,
		Color(1, 0.88, 0.55), HORIZONTAL_ALIGNMENT_LEFT)
	var exp_bg := ColorRect.new()
	_place(exp_bg, Rect2(36, 154, 648, 6))
	exp_bg.color = Color(0.28, 0.26, 0.24, 0.9)
	ui_layer.add_child(exp_bg)
	hud_exp_fg = ColorRect.new()
	_place(hud_exp_fg, Rect2(36, 154, 648, 6))
	hud_exp_fg.color = Color(0.95, 0.75, 0.25)
	ui_layer.add_child(hud_exp_fg)
	hud_exp_text = label("", Vector2(604, 122), Vector2(84, 24), 17,
		C_CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	hud_exp_text.visible = false
	var prog0 := GameData.xp_progress(int(data.get("xp", 0)))
	exp_display_frac = float(prog0[1]) / float(prog0[2])
	if stage["world"] == "boss":
		# meter bantuan party: label | bar | persen (penuh = party
		# hero tiba sendiri, Heri antar segel; tanpa portal)
		panel_wood(Rect2(16, 172, 688, 46), 12)
		label(L("hud.boss_meter"), Vector2(28, 182), Vector2(156, 32), 16,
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
	_anchor_end()
	# toast bawah: panel 1112..1224, label inset 24 horiz / 12 vert
	_anchor_begin(anchor_bottom_shift())
	hud_toast_bg = panel(Rect2(24, 1112, 672, 112), Color(0.08, 0.07, 0.09, 0.95), 18)
	hud_toast_bg.visible = false
	hud_toast = label("", Vector2(48, 1124), Vector2(624, 88), 24, C_PAPER)
	hud_toast.clip_text = true
	hud_toast.visible = false
	_anchor_end()
	_anchor_begin(anchor_dist_shift(220.0))
	var prompt_y := 230.0 if stage["world"] == "boss" else 176.0
	var prompt_bg := panel(Rect2(52, prompt_y, 616, 86),
		Color(0.08, 0.07, 0.1, 0.96), 18)
	prompt_bg.visible = false
	# prompt 2 baris fs23: inset 24 horiz / 13 vert dari border panel
	hud_prompt = label("", Vector2(76, prompt_y + 13), Vector2(568, 60), 23,
		Color(1, 0.95, 0.7))
	hud_prompt.visible = false
	hud_prompt.set_meta("bg", prompt_bg)
	_anchor_end()
	_anchor_begin(anchor_dist_shift(880.0))
	# Tombol skill strip kanan x600..700 ikon 88px (poin 6): timpaan
	# jalan turun 44->36px; alpha kontekstual 0,45 saat lajur kanan
	# terancam (lihat _update_hud) agar telegraph tidak tertutup.
	# Slot skill tetap agar node draft tengah rute muncul di slotnya.
	skill_labels.clear()
	if stage["world"] != "real":
		var tp := has_teleport()
		skill_buttons["move"] = _skill_button("move",
			"Teleport" if tp else "Dash", Rect2(600, 692, 100, 104),
			use_move_skill, Color(C_PURPLE, 0.92) if tp else Color(C_BLUE, 0.92),
			"btn_teleport" if tp else "")
		skill_buttons["move"].visible = has_skill_node("dash_porter") or tp
		skill_buttons["shield"] = _skill_button("shield", "Perisai",
			Rect2(600, 812, 100, 104), use_shield, Color(C_GREEN, 0.92),
			"btn_perisai")
		skill_buttons["shield"].visible = has_skill_node("perisai_paket")
		skill_buttons["decoy"] = _skill_button("decoy", "Pengalih",
			Rect2(600, 932, 100, 104), use_decoy,
			Color(C_BROWN, 0.92), "btn_pengalih")
		skill_buttons["decoy"].visible = has_skill_node("lempar_pengalih")
		if int(stage.get("id", 0)) in [5, 10, 15]:
			# Dash strip kiri khusus arena golem: menunggu cooldown
			# teleport (asli/pinjaman) Heri tetap bisa dash. Muncul
			# hanya saat arena + punya Dash belum berevolusi.
			skill_buttons["arena_dash"] = _skill_button("arena_dash", "Dash",
				Rect2(20, 692, 100, 104), _use_dash,
				Color(C_BLUE, 0.92), "btn_dash_v11")
			skill_buttons["arena_dash"].visible = false
	_anchor_end()
	for key in skill_buttons.keys():
		var sb_btn: Button = skill_buttons[key]
		sb_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		for state in ["normal", "hover", "pressed", "disabled"]:
			var sbx := sb_btn.get_theme_stylebox(state) as StyleBoxFlat
			if sbx:
				sbx.content_margin_left = 6
				sbx.content_margin_right = 6
	_update_hud()


func _lane_threatened(lane_i: int) -> bool:
	for o in obstacles:
		if bool(o.get("hit", false)) or bool(o.get("passed", false)):
			continue
		var oy := float(o["y"])
		if oy < 560.0 or oy > 1120.0:
			continue
		if int(o["lane"]) == lane_i \
				or (float(o.get("telegraph_timer", 0.0)) > 0.0
					and int(o.get("target_lane", -1)) == lane_i) \
				or int(o.get("sweep_lane", -1)) == lane_i:
			return true
	for a in boss_attacks:
		if lane_i in (a.get("lanes", []) as Array):
			return true
	return false


func _apply_skill_alpha(key: String, alpha: float) -> void:
	if not skill_buttons.has(key):
		return
	var b: Button = skill_buttons[key]
	b.modulate.a = alpha
	if skill_labels.has(key):
		(skill_labels[key] as Label).modulate.a = alpha
	for meta_key in ["icon_node", "glow_node"]:
		if b.has_meta(meta_key) and b.get_meta(meta_key) != null:
			(b.get_meta(meta_key) as Control).modulate.a = alpha


func _update_hud() -> void:
	if hud_top == null:
		return
	if stage["world"] == "boss":
		hud_mid.add_theme_color_override("font_color", Color(1, 0.88, 0.55))
		hud_top.text = L("hud.boss_stage")
		# teks fase mengikuti cutscene nyata (QC v0.11 s1: fase
		# gunung tidak lagi terbaca "portal terbuka")
		hud_mid.text = L("hud.boss_survive") \
			if boss_cutscene == "" else \
			(L("hud.boss_party") \
			if boss_cutscene == "party" else \
			(L("hud.boss_seal") \
			if boss_cutscene == "seal" else \
			(L("hud.boss_strike") \
			if boss_cutscene == "strike" else \
			L("hud.boss_reveal"))))
		if boss_bar_fg:
			boss_bar_fg.size.x = boss_bar_full_w \
				* clampf(dim_meter, 0.0, 100.0) / 100.0
			boss_bar_fg.color = Color(0.75, 0.55, 1.0) if dim_meter >= 99.5 \
				else Color(0.45, 0.80, 1.0)
		if boss_bar_label:
			boss_bar_label.text = "%d%%" % int(clampf(dim_meter, 0.0, 100.0))
	elif midboss_active:
		hud_mid.add_theme_color_override("font_color", Color(1, 0.88, 0.55))
		hud_top.text = arena_hud_title()
		hud_mid.text = arena_hud_progress() if arena_kind != "golem" \
			else L("hud.golem_progress", {"done": midboss_teleports,
				"loan": L("hud.golem_loan_suffix") if midboss_loan else ""})
	else:
		var remain := maxf(float(stage["distance"]) - distance_done, 0.0)
		hud_top.text = "%s %s" % ["Harian" if is_daily else "Stage %d" % int(stage["id"]),
			stage["title"]]
		# Baris objektif (poin 5): tujuan nyata dari data rute; stage
		# real 1-3 destination kosong -> fallback judul stage.
		var dest := str(stage.get("destination", ""))
		if dest == "":
			dest = str(stage["title"])
		if str(stage["event"]) == "cod":
			hud_mid.text = "Antar ke %s — %d m lagi • COD %d/3" % \
				[dest, int(ceil(remain)), cod_coins]
		else:
			hud_mid.text = "Antar ke %s — %d m lagi • ⏱%d" % \
				[dest, int(ceil(remain)), int(ceil(time_left))]
		# Timer kritis: baris objektif memerah berdenyut (<15 dtk).
		var urgent := time_left < 15.0 and not finished
		hud_mid.add_theme_color_override("font_color",
			Color(1.0, 0.42, 0.32) if urgent and int(time_alive * 3.0) % 2 == 0
			else (Color(1.0, 0.62, 0.45) if urgent
				else Color(1, 0.88, 0.55)))
	# Judul + baris objektif di-fit terukur ke lebar label di
	# dalam panel (424/552px): judul bos ID+EN terpanjang
	# ("Stage 10 — Bos Besar: Golem Penjaga" /
	# "Stage 10 — Big Boss: Guardian Golem") tidak terpotong
	# elipsis lagi (QC v0.13.6). Cache per teks agar _update_hud
	# per-frame tidak mengukur ulang string yang sama.
	for fit_pair in [[hud_top, 26], [hud_mid, 22]]:
		var fit_lbl: Label = fit_pair[0]
		if str(fit_lbl.get_meta("fit_text", "")) != fit_lbl.text:
			fit_lbl.set_meta("fit_text", fit_lbl.text)
			fit_lbl.add_theme_font_size_override("font_size",
				_fit_font_size(fit_lbl.text, int(fit_pair[1]),
					fit_lbl.size.x))
	if hud_coin:
		hud_coin.text = "🪙 %d" % coins_collected
	if hud_cond_pct:
		hud_cond_pct.text = "%d%%" % int(round(clampf(condition, 0.0, 100.0)))
	# Progres rute paket->bendera; boss tanpa rute (track sembunyi).
	var route_frac := 0.0
	if float(stage.get("distance", 0.0)) > 0.0:
		route_frac = clampf(distance_done / float(stage["distance"]), 0.0, 1.0)
	var route_vis := str(stage.get("world", "")) != "boss"
	if hud_route_fg:
		hud_route_fg.visible = route_vis
		hud_route_fg.size.x = 476.0 * route_frac
	if hud_route_pkg:
		hud_route_pkg.visible = route_vis
		_place(hud_route_pkg, Rect2(104.0 + 476.0 * route_frac - 18.0,
			118, 36, 36))
	if hud_route_flag:
		hud_route_flag.visible = route_vis
	if route_vis and not route_near_toast_done and route_frac >= 0.75 \
			and not finished and screen == "game":
		route_near_toast_done = true
		var dest2 := str(stage.get("destination", ""))
		if dest2 != "":
			toast("Hampir sampai: %s" % dest2, 2.6)
	if hud_stamina_fg:
		hud_stamina_fg.size.x = stamina_full_w * clampf(stamina / max_stamina(), 0.0, 1.0)
	if hud_run_fg:
		hud_run_fg.size.x = 150.0 * clampf(run_stamina / max_run_stamina(), 0.0, 1.0)
		hud_run_fg.color = Color(0.45, 0.95, 0.55) if run_mode else Color(0.95, 0.80, 0.40)
	# Opsi jalan/istirahat hanya saat Heri lari kaki di isekai.
	# Naik motor (bumi) / tunggangan: tidak ada opsi jalan.
	var on_foot := str(stage.get("world", "")) == "isekai" \
		and (_is_sea()
			or float(mount_equipped().get("speed_factor", 0.0)) <= 0.0)
	for n in [hud_run_bg, hud_run_fg, hud_run_label, hud_run_btn, hud_rest_btn]:
		if n and is_instance_valid(n):
			n.visible = on_foot
			if n is Button and n.has_meta("ornate_nodes"):
				for on in n.get_meta("ornate_nodes"):
					if is_instance_valid(on):
						on.visible = on_foot
	if hud_run_btn:
		hud_run_btn.text = ("🏊 " + L("hud.sea_run") if run_mode \
			else "🛟 " + L("hud.sea_santai")) if _is_sea() \
			else ("🏃 LARI" if run_mode else "🚶 JALAN")
	if hud_run_label:
		hud_run_label.text = L("hud.sea_stamina") if _is_sea() \
			else "Stamina lari"
	if hud_rest_btn:
		hud_rest_btn.text = "🪨 " + L("hud.sea_rest") if _is_sea() \
			else "🌳 " + L("hud.rest")
	if player_node and is_instance_valid(player_node):
		player_node.rotation = 0.0 if run_mode else -0.06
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
	# Alpha kontekstual poin 6: lajur tepi terancam (obstacle/
	# telegraph y560-1120) -> tombol sisi itu alpha 0,45, tetap bisa
	# diketuk; pulih 1,0 saat bebas. Freeze screenshot = steady-state.
	var right_threat := _lane_threatened(2)
	var left_threat := _lane_threatened(0)
	var r_target := 0.45 if right_threat else 1.0
	var l_target := 0.45 if left_threat else 1.0
	skill_threat_alpha = r_target if freeze else lerpf(
		skill_threat_alpha, r_target, 0.25)
	arena_dash_alpha = l_target if freeze else lerpf(
		arena_dash_alpha, l_target, 0.25)
	for key in ["move", "shield", "decoy"]:
		_apply_skill_alpha(key, skill_threat_alpha)
	_apply_skill_alpha("arena_dash", arena_dash_alpha)
	if hud_exp_fg:
		var prog := GameData.xp_progress(int(data.get("xp", 0)))
		hud_exp_label.text = "Lv.%d" % int(prog[0])
		hud_exp_text.text = ""
		var target_frac := float(prog[1]) / float(prog[2])
		exp_display_frac = lerpf(exp_display_frac, target_frac, 0.35)
		if absf(exp_display_frac - target_frac) < 0.01:
			exp_display_frac = target_frac
		hud_exp_fg.size.x = 648.0 * clampf(exp_display_frac, 0.0, 1.0)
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
	panel(Rect2(104, 300, 512, 556), C_PAPER)
	label(L("pause.title"), Vector2(128, 324), Vector2(464, 64), 48, C_RED_D)
	button(L("pause.resume"), Rect2(164, 412, 392, 84), resume_game, C_GREEN, 34)
	button(L("pause.restart_stage"), Rect2(164, 512, 392, 84), func() -> void:
		discard_route_exp()
		if is_daily:
			start_daily()
		else:
			start_stage(int(stage["id"])), C_BLUE, 32)
	button(L("menu.settings"), Rect2(164, 612, 392, 84), func() -> void:
		settings_return = "pause"
		reset_armed = false
		show_settings(), Color(0.35, 0.33, 0.32), 32)
	button(L("common.main_menu"), Rect2(164, 712, 392, 84), func() -> void:
		discard_route_exp()
		show_menu(), C_BROWN, 32)
	_raise_overlay_children(pause_child_start)


func resume_game() -> void:
	paused = false
	if engine_player.stream_paused:
		engine_player.stream_paused = false
	if pause_child_start >= 0:
		var children := ui_layer.get_children()
		for i in range(children.size() - 1, pause_child_start - 1, -1):
			children[i].queue_free()
		pause_child_start = -1
	toast(L("pause.resumed"))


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
		# Kumulatif persisten untuk title kurir_tak_terpegang;
		# ter-commit saat save berikutnya (finish_stage selalu save).
		data["total_perfect_dodges"] = int(data.get("total_perfect_dodges", 0)) + 1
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
	var labels := {"clean": "", "near": " Nyaris", "perfect": " Sempurna!",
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


func exp_popup_pos(text: String, fs: int) -> Vector2:
	# Feedback Amani poin 3: pilih kandidat pusat lajur x ketinggian
	# dengan overlap rect teks vs rect obstacle aktif terkecil
	# (bukan geseran last-wins). Seri -> terdekat ke Heri.
	var tw := ThemeDB.fallback_font.get_string_size(text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var th := float(fs) + 10.0
	var best := Vector2(player_x, PLAYER_Y - 170.0)
	var best_score := INF
	for fy in [PLAYER_Y - 170.0, PLAYER_Y - 262.0, PLAYER_Y - 354.0]:
		for fx in [player_x, LANES[0], LANES[1], LANES[2]]:
			var trect := Rect2(fx - tw / 2.0, fy - th / 2.0, tw, th)
			var overlap := 0.0
			for o in obstacles:
				if bool(o.get("hit", false)) or bool(o.get("passed", false)):
					continue
				var kind := str(o.get("kind", ""))
				var oh := display_h(kind) * perspective_factor(float(o["y"])) \
					if kind in SCALE_CHART else float(o.get("half_h", 60.0)) * 2.0
				var ow := oh * 0.85
				var ox := float(o.get("x", LANES[int(o["lane"])]))
				var orect := Rect2(ox - ow / 2.0, float(o["y"]) - oh / 2.0,
					ow, oh)
				var inter := trect.intersection(orect)
				if inter.size.x > 0.0 and inter.size.y > 0.0:
					overlap += inter.size.x * inter.size.y
			# penalti jarak kecil: seri overlap -> kandidat dekat Heri,
			# dan ketinggian bawah (dekat Heri) diutamakan.
			var score := overlap + absf(fx - player_x) * 0.5 \
				+ absf(fy - (PLAYER_Y - 170.0)) * 0.25
			if score < best_score:
				best_score = score
				best = Vector2(fx, fy)
	return best


func flush_exp_popup() -> void:
	if exp_popup_amount <= 0:
		return
	var fs := 34 if "Sempurna" in exp_popup_label else 28
	if exp_popup_label == "":
		fs = 24
	var text := "+%d EXP%s" % [exp_popup_amount, exp_popup_label]
	var pos := exp_popup_pos(text, fs)
	floater(text, pos, exp_popup_color, fs)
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
		cfg()["lane_moves"] = int(cfg().get("lane_moves", 0)) + 1
		if int(cfg()["lane_moves"]) % 5 == 0:
			save_game()
		hint_timer = minf(hint_timer, 0.45)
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
	# Paket berangkat dari tangan Heri di tengah lajurnya, bukan
	# melayang terpisah di bawah/samping lane.
	proj.position = Vector2(LANES[lane], PLAYER_Y - 110.0)
	proj.scale = Vector2.ONE * 0.55
	fx_layer.add_child(proj)
	# Target TIDAK ditandai doomed: musuh tetap bisa menabrak Heri
	# sampai proyektil benar-benar tiba (homing ke posisi target terkini).
	projectiles.append({"node": proj, "kind": "decoy", "target": best})
	toast("Paket pengalih meluncur!")


func _process(delta: float) -> void:
	time_alive += delta
	if hint_timer > 0.0 and not paused:
		hint_timer = maxf(hint_timer - delta, 0.0)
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
	if screen == "village" and village_heri and is_instance_valid(village_heri):
		var dest := village_target + view_offset
		var dist := village_heri.position.distance_to(dest)
		if dist > 6.0:
			village_heri.position = village_heri.position.move_toward(dest, 260.0 * delta)
			village_heri.scale.x = (0.19 if dest.x >= village_heri.position.x else -0.19)
			village_heri.play("run")
		else:
			if village_pending == "rumah":
				toast("Wanita Desa: Istirahat dulu, Heri. Paket pertamamu besok.")
				village_pending = ""
				village_talk_cooldown = 6.0
			elif village_pending == "gerbang":
				toast("Penjaga: Mau ke kota cari kerja? Jalan besar ke utara.")
				village_pending = ""
				village_talk_cooldown = 6.0
			village_heri.play("idle")
			var br := 1.0 + sin(time_alive * 2.2) * 0.012
			village_heri.scale.y = 0.19 * br
		village_talk_cooldown = maxf(village_talk_cooldown - delta, 0.0)
		if village_talk_cooldown <= 0.0 and village_npcs.size() >= 3:
			var talks := ["Wanita Desa: Istirahat dulu, Heri. Paket pertamamu besok.",
				"Anak Desa: Kak Heri, nanti ajarin naik gerobak ya!",
				"Penjaga: Mau ke kota cari kerja? Jalan besar ke utara."]
			for i in 3:
				if is_instance_valid(village_npcs[i]) and village_heri.position.distance_to(village_npcs[i].position) < 95.0:
					toast(talks[i])
					village_talk_cooldown = 6.0
					break
		for i in village_npcs.size():
			var npc: HumanSkeleton = village_npcs[i]
			if is_instance_valid(npc):
				npc.position.y = float(npc.get_meta("base_y", npc.position.y)) + sin(time_alive * 2.0 + float(i) * 1.7) * 3.0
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
	if screen in ["menu", "map", "how", "shop", "tree", "game", "story", "result", "settings", "intro", "village", "profile"]:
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
	if str(stage.get("world", "")) != "boss" and not midboss_active:
		if run_mode:
			run_stamina = maxf(run_stamina - 6.0 * weight_drain_factor() * delta, 0.0)
			if run_stamina <= 0.0:
				run_mode = false
				toast("Stamina lari habis — mode jalan, pulih sambil main.")
		else:
			run_stamina = minf(run_stamina + 14.0 * delta, max_run_stamina())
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
	# Siklus langkah jalan jauh lebih pelan dari lari.
	anim_phase += delta * move_speed * (0.55 if run_mode else 0.30)
	update_lean(delta)
	if player_node and not player_rig.is_empty():
		player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
		# burst hanya Dash; kedatangan teleport pose run skala normal
		# (QC v0.7 siklus 1: pose dash berskala besar saat mendarat)
		pose_rig(player_rig, "run" if run_mode else "walk", anim_phase,
			lean, hit_react, dash_timer > 0.0)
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
	var speed := float(stage["speed"]) * run_mode_factor()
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
		spawn_timer = float(stage["spawn"]) * randf_range(0.85, 1.2) / maxf(run_mode_factor(), 0.4)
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
	# Judul bos dari locale ID+EN (kunci arena.title_*); font
	# di-fit ke lebar panel di _update_hud agar tidak terpotong
	# ("Golem Penj…" QC v0.13.6).
	match arena_kind:
		"slime":
			return L("arena.title_slime")
		"wizard":
			return L("arena.title_wizard")
	return L("arena.title_golem")


func arena_hud_progress() -> String:
	if arena_kind == "slime":
		return L("arena.progress_leaps",
			{"done": arena_done, "needed": arena_needed})
	return L("arena.progress_bolts",
		{"done": arena_done, "needed": arena_needed})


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
	if kind == "slime" and _chibi_ok("slime_besar"):
		# Bos stage 5 memakai sprite slime-besar khusus; base_scale
		# chart slime x arena_scale 2,35 = tinggi tampil 173px sama.
		(midboss_golem["node"] as Sprite2D).texture = \
			textures_chibi["slime_besar"]
		midboss_golem["base_scale"] = _chibi_scale("slime_besar", "slime")
		midboss_golem["frame"] = "chibi_slime_besar"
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
	# Ending final Stage 20 (keputusan Guren 2026-12-28): party
	# hero tiba SENDIRI lewat gerbang suplai (bukan portal Heri,
	# bukan portal gunung); Heri mengantar segel ke Velyn, party
	# yang menumbangkan mimic. Heri menang sebagai logistik.
	boss_cutscene = "party"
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
	play_sound("horn")
	shake = 0.5
	toast(L("toast.ending.party"), 4.0, true)
	# Komposisi berlapis: baris belakang pasukan (kecil/gelap,
	# parallax) -> party hero besar di tengah -> baris depan
	# pasukan + bendera ritmis. Semua masuk berlari dari bawah
	# layar (gerbang suplai), tanpa portal.
	var hero_cols := [Color(0.62, 0.44, 0.16), Color(0.10, 0.42, 0.42),
		Color(0.38, 0.24, 0.58), Color(0.58, 0.30, 0.12)]
	for i in 4:
		var hx := 228.0 + float(i) * 88.0
		var hero := _silhouette(Vector2(hx, 1164.0), 144.0,
			hero_cols[i], "hero", i)
		hero.modulate.a = 0.0
		hero.set_meta("party_hero", true)
		if i == 2:
			velyn_node = hero  # Velyn (rambut ungu) penerima segel
		# Penanda cincin emas di kaki party agar terbedakan dari
		# pasukan latar.
		var ring := Polygon2D.new()
		var rpts2 := PackedVector2Array()
		for k in 24:
			var ang3 := TAU * float(k) / 24.0
			rpts2.append(Vector2(cos(ang3) * 46.0, sin(ang3) * 13.0))
		ring.polygon = rpts2
		ring.color = Color(0.98, 0.80, 0.32, 0.55)
		ring.position = Vector2(0, 4)
		hero.add_child(ring)
		cutscene_nodes.append({"node": hero, "from": Vector2(hx, 1164.0),
			"to": Vector2(hx, 1096.0), "delay": float(i) * 0.16,
			"war_scale": 0.82,
			"war_to": Vector2(150.0 + float(i) * 140.0, 872.0)})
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
	if boss_cutscene == "party":
		for cn in cutscene_nodes:
			var n := cn["node"] as Node2D
			var lt := clampf((t - float(cn["delay"])) / 0.8, 0.0, 1.0)
			n.position = (cn["from"] as Vector2).lerp(cn["to"], lt)
			n.modulate.a = lt * (0.82 if n.modulate.r < 0.8 else 1.0)
			n.z_index = 80 + int(n.position.y / 8.0)
		if t >= 2.3:
			boss_cutscene = "seal"
			boss_cutscene_t = 0.0
			for cn in cutscene_nodes:
				cn["from"] = (cn["node"] as Node2D).position
			_spawn_seal_layer()
			toast(L("toast.ending.seal"), 3.6, true)
			play_sound("swipe")
			_update_hud()
	elif boss_cutscene == "seal":
		# Pasukan menyebar ke tepi menahan iblis di latar; Heri
		# berlari membawa segel (layer terpisah di tangannya)
		# menembus serangan mimic ke Velyn, lalu kembali. Heri
		# tidak menyerang boss sama sekali.
		for cn in cutscene_nodes:
			var n := cn["node"] as Node2D
			var lt := clampf(t / 1.5, 0.0, 1.0)
			lt = lt * lt * (3.0 - 2.0 * lt)
			n.scale = Vector2.ONE * lerpf(1.0,
				float(cn.get("war_scale", 0.86)), lt)
			n.position = (cn["from"] as Vector2).lerp(cn["war_to"], lt) \
				+ Vector2(sin(time_alive * 5.0 + n.position.y) * 2.0,
					sin(time_alive * 7.0 + n.position.x) * 3.0)
			n.rotation = sin(time_alive * 5.0 + n.position.y * 0.1) * 0.03
			n.z_index = int(n.position.y / 8.0)
		var velyn_pos := velyn_node.position if velyn_node \
			else Vector2(316, 880)
		var heri_home := Vector2(player_x, PLAYER_Y)
		var go := clampf(t / 1.6, 0.0, 1.0)
		go = go * go * (3.0 - 2.0 * go)
		var back := clampf((t - 1.9) / 1.1, 0.0, 1.0)
		var heri_pos := heri_home.lerp(
			Vector2(velyn_pos.x + 86.0, velyn_pos.y + 26.0), go)
		heri_pos = heri_pos.lerp(heri_home, back)
		if player_node:
			player_node.position = heri_pos
			player_node.z_index = int((heri_pos.y + 240.0) / 4.0) + 40
		if seal_node:
			# Segel di tangan Heri, berpindah ke Velyn saat sampai.
			var hand := heri_pos + Vector2(38, -150)
			var give := clampf((t - 1.6) / 0.35, 0.0, 1.0)
			seal_node.position = hand.lerp(
				velyn_pos + Vector2(38, -78), give)
			seal_node.rotation = sin(time_alive * 3.0) * 0.08
			seal_node.z_index = 220
		if boss_node and t < 1.9:
			# Mimic menggetarkan wujud pola berulang saat Heri
			# menembus serangannya; Heri tetap tidak menyerang.
			boss_node.rotation = sin(t * 18.0) * 0.02
		if t >= 3.1:
			boss_cutscene = "strike"
			boss_cutscene_t = 0.0
			_spawn_party_strike()
			toast(L("toast.ending.strike"), 3.6, true)
			play_sound("horn")
			_update_hud()
	elif boss_cutscene == "strike":
		# Party hero menyerang bersama (berkas layer terpisah dari
		# tiap hero ke mimic); Heri sudah kembali, tidak ikut
		# menyerang. Segel bersinar di tangan Velyn.
		var lt2 := clampf(t / 0.55, 0.0, 1.0)
		for sn in strike_nodes:
			var beam := sn["node"] as Line2D
			var a2: Vector2 = sn["from"]
			var b2: Vector2 = sn["to"]
			beam.points = PackedVector2Array([a2, a2.lerp(b2, lt2)])
			beam.modulate.a = 1.0 - clampf((t - 1.2) / 0.6, 0.0, 1.0)
		if boss_node:
			boss_node.rotation = sin(t * 26.0) * 0.035
			boss_node.modulate = Color(1.0 + lt2 * 0.5,
				1.0 - lt2 * 0.25, 1.0 - lt2 * 0.25)
		if seal_node:
			var sp := 1.0 + sin(t * 9.0) * 0.12
			seal_node.scale = Vector2.ONE * sp
		if t >= 1.9:
			boss_cutscene = "reveal"
			boss_cutscene_t = 0.0
			for sn in strike_nodes:
				(sn["node"] as Node).queue_free()
			strike_nodes.clear()
			if seal_node:
				seal_node.queue_free()
				seal_node = null
			_spawn_mimic_reveal()
			toast(L("toast.ending.reveal"), 3.2, true)
			_update_hud()
	elif boss_cutscene == "reveal":
		# Reveal final: sesudah ditumbangkan party, mimic runtuh
		# ke wujud asli — menyusut + memudar jadi asap segel.
		# Seed tanduk kiri pendek + pola berulang dibayar di sini.
		var fall := clampf(t / 1.6, 0.0, 1.0)
		if boss_node:
			var bs0: float = boss_rig.get("base_scale", 1.0)
			boss_node.scale = Vector2.ONE * bs0 \
				* lerpf(1.0, 0.30, fall)
			boss_node.rotation = sin(t * 22.0) * 0.05 * (1.0 - fall)
			boss_node.modulate.a = 1.0 - fall
			if fall >= 1.0:
				boss_node.visible = false
		if mountain_node:
			mountain_node.modulate.a = sin(fall * PI) * 0.95
			mountain_node.rotation = t * 0.35
		if fall >= 1.0 and boss_flash <= 0.0:
			boss_flash = 0.01
			shake = 0.6
			toast(L("toast.ending.mimic"),
				3.6, true)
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


func _spawn_seal_layer() -> void:
	# Segel sebagai layer terpisah: cakram rune emas + inti
	# bercahaya + paket kecil di bawahnya, digabung di tangan
	# Heri lalu berpindah ke Velyn. Bukan gambar utuh.
	var root := Node2D.new()
	root.name = "ending_seal"
	var disc := Polygon2D.new()
	var dpts := PackedVector2Array()
	for i in 28:
		var ang := TAU * float(i) / 28.0
		dpts.append(Vector2(cos(ang) * 34.0, sin(ang) * 34.0))
	disc.polygon = dpts
	disc.color = Color(0.98, 0.80, 0.32, 0.95)
	root.add_child(disc)
	var inner := Polygon2D.new()
	var ipts := PackedVector2Array()
	for i in 20:
		var ang2 := TAU * float(i) / 20.0
		ipts.append(Vector2(cos(ang2) * 19.0, sin(ang2) * 19.0))
	inner.polygon = ipts
	inner.color = Color(1.0, 0.95, 0.70, 1.0)
	root.add_child(inner)
	for i in 6:
		var rune := Polygon2D.new()
		var ra := TAU * float(i) / 6.0
		var rc := Vector2(cos(ra) * 27.0, sin(ra) * 27.0)
		rune.polygon = PackedVector2Array([rc + Vector2(0, -6),
			rc + Vector2(5, 4), rc + Vector2(-5, 4)])
		rune.color = Color(0.55, 0.32, 0.10, 1.0)
		root.add_child(rune)
	var pkg := Sprite2D.new()
	pkg.texture = textures_result.get("paket-isekai-mulus", null)
	if pkg.texture:
		pkg.scale = Vector2.ONE * (56.0
			/ float(pkg.texture.get_height()))
	pkg.position = Vector2(0, 44)
	root.add_child(pkg)
	root.position = Vector2(player_x + 38.0, PLAYER_Y - 150.0)
	root.z_index = 220
	cutscene_layer.add_child(root)
	seal_node = root


func _spawn_party_strike() -> void:
	# Berkas serangan party hero: layer terpisah dari tiap hero
	# ke mimic. Warna per hero, Heri tidak ikut menyerang.
	var cols := [Color(1.0, 0.85, 0.40), Color(0.55, 0.95, 1.0),
		Color(0.80, 0.60, 1.0), Color(1.0, 0.60, 0.40)]
	var heroes: Array = []
	for cn in cutscene_nodes:
		var n := cn["node"] as Node2D
		if not n.get_meta("party_hero", false):
			continue
		heroes.append(n)
	heroes.sort_custom(func(a, b): return a.position.y < b.position.y)
	var boss_pos := boss_node.position + Vector2(0, -38) \
		if boss_node else Vector2(360, 460)
	for i in mini(heroes.size(), 4):
		var from_p := (heroes[i] as Node2D).position + Vector2(18, -72)
		var to_p := boss_pos + Vector2(float(i - 1) * 12.0,
			float(i) * 8.0)
		# Glow lebar transparan di bawah berkas inti bertaper.
		for spec in [[34.0, 0.35], [15.0, 0.95]]:
			var beam := Line2D.new()
			beam.width = spec[0]
			beam.default_color = Color(cols[i], spec[1])
			var curve := Curve.new()
			curve.add_point(Vector2(0, 0.35))
			curve.add_point(Vector2(0.7, 1.0))
			curve.add_point(Vector2(1, 0.15))
			beam.width_curve = curve
			beam.z_index = 209 if spec[0] > 20.0 else 210
			cutscene_layer.add_child(beam)
			strike_nodes.append({"node": beam,
				"from": from_p, "to": to_p})


func _spawn_mimic_reveal() -> void:
	# Reveal mimic final (ending antar segel, keputusan Guren
	# 2026-12-28): asap segel di posisi boss, wujud runtuh di
	# _update_boss_cutscene fase "reveal".
	play_sound("portal")
	if textures_ending.has("seal_smoke"):
		var spr := Sprite2D.new()
		spr.texture = textures_ending["seal_smoke"]
		spr.scale = Vector2.ONE * (420.0
			/ float(spr.texture.get_height()))
		spr.position = Vector2(360, 560)
		spr.modulate = Color(1, 1, 1, 0.0)
		spr.z_index = 60
		spr.name = "mimic_smoke"
		cutscene_layer.add_child(spr)
		mountain_node = spr



func _entity_speed() -> float:
	if stage.get("world", "") == "boss":
		return 350.0 if boss_phase == 1 else 395.0
	var base := (430.0 + float(stage.get("speed", 18)) * 9.0) * run_mode_factor()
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
			v6_name = "isekai_cart_horse"
			v6_h = 250.0
		"walker":
			tex = "chibi_walker"
			scale_v = 150.0 / float(textures_chibi["walker"].get_height()) if textures_chibi.has("walker") else 0.5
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
		"jellyfish", "shark", "whirlpool", "reef":
			tex = kind
			scale_v = {"jellyfish": 150.0, "shark": 190.0,
				"whirlpool": 170.0, "reef": 165.0}[kind] \
				/ float(textures_sea[kind].get_height()) \
				if textures_sea.has(kind) else 0.4
	# Chibi monster v0.13 menimpa pilihan sprite lama per kind
	# (skala chart sama; half_h/tabrakkan di bawah tidak berubah).
	var chibi_kind := kind if (_chibi_ok(kind) or kind == "walker") else ""
	if chibi_kind != "":
		tex = "chibi_" + kind
		scale_v = _chibi_scale(kind)
		v6_name = ""
	var y := -180.0 if kind in ["car", "truck", "cart", "golem"] else -110.0
	if kind == "fireball":
		y = (boss_node.position.y + 110.0) if boss_node else 520.0
	var node: Node2D
	var enemy_parts := {}
	if chibi_kind != "":
		node = sprite_tex(textures_chibi[kind], Vector2(LANES[l], y),
			scale_v)
	elif kind in SCALE_CHART and _part_rig_ok(kind):
		# Skeleton part v8: container + part berputar di sendi.
		node = Node2D.new()
		node.position = Vector2(LANES[l], y)
		sprite_layer.add_child(node)
		enemy_parts = make_part_group(kind, node)["parts"]
	elif v6_name != "" and textures_v6.has(v6_name):
		tex = v6_name
		scale_v = v6_h / float(textures_v6[v6_name].get_height())
		node = sprite_tex(textures_v6[v6_name], Vector2(LANES[l], y), scale_v)
	elif textures_sea.has(tex):
		node = sprite_tex(textures_sea[tex], Vector2(LANES[l], y), scale_v)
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
		"cart": half_h = 110.0
		"walker": half_h = 60.0
		"goblin": half_h = 66.0
		"wolf": half_h = 58.0
		"bandit": half_h = 66.0
		"golem": half_h = 84.0
		"wizard": half_h = 66.0
		"guard": half_h = 72.0
		"knife": half_h = 34.0
		"bolt": half_h = 40.0
		"rubble": half_h = 34.0
		"jellyfish": half_h = 62.0
		"shark": half_h = 54.0
		"whirlpool": half_h = 70.0
		"reef": half_h = 66.0
	# Zona lampu mana rusak (canon 2026-12-27): sebagian slime/goblin
	# menghadang di celah lampu batu mana yang rusak dikorupsi.
	if not explicit_kind and kind in ["slime", "goblin"] \
			and str(stage.get("world", "")) == "isekai" \
			and rng.randf() < 0.35:
		tag_text = "Lampu mana rusak!"
		tag_color = Color(0.55, 0.95, 0.9)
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
	if str(o.get("frame", "")).begins_with("chibi_"):
		return  # chibi 1 pose: jangan timpa dgn frame lama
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
				else sin(ph * 0.45) * 0.10 - 0.08 + atk * 1.15)
			_rot(parts, "arm_r", sin(ph * 0.45) * 0.06)
			# Standby menghadang: kaki diam, bukan siklus langkah maju.
			_rot(parts, "leg_l", 0.04)
			_rot(parts, "leg_r", -0.04)
			_rot(parts, "head", sin(ph * 0.45 - 0.5) * 0.05)
			_rot(parts, "torso", sin(ph * 0.45) * 0.03)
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
	# Layer Y-sort: yang lebih bawah (dekat kamera) di atas.
	# Lubang/jebakan = permukaan jalan, selalu di bawah kendaraan/
	# monster yang melewatinya (bug Guren: mobil di bawah lubang).
	var ground := str(o["kind"]) in ["hole", "trap", "rubble"]
	node.z_index = int((float(o["y"]) + 240.0) / 4.0) + (0 if ground else 40)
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
	elif str(o.get("frame", "")).begins_with("chibi_") \
			and node is Sprite2D and (node as Sprite2D).texture:
		# Anchor kaki = dasar konten alpha chibi (bukan dasar kanvas,
		# margin redraw bisa beda): konten bawah di y+half_h+14.
		var ck2 := str(o["frame"]).trim_prefix("chibi_")
		var used2: Rect2 = chibi_used.get(ck2,
			Rect2(Vector2.ZERO, (node as Sprite2D).texture.get_size()))
		node.position.y = float(o["y"]) + float(o["half_h"]) + 14.0 \
			- (used2.end.y
			- float((node as Sprite2D).texture.get_height()) * 0.5) * bs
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
		"goblin":  # standby menghadang + telegraph, bukan berjalan maju
			if _v5_ok("goblin"):
				_set_obstacle_frame(o, "goblin_0")
			node.rotation = sin(ph * 0.45) * 0.02
		"trap":  # jebakan sihir berputar + berdenyut
			node.rotation = fmod(time_alive * 1.4 + float(o.get("phase", 0.0)), TAU)
			var pu := 1.0 + sin(time_alive * 6.0 + float(o.get("phase", 0.0))) * 0.08
			node.scale = Vector2.ONE * bs * pu
		"fireball", "bolt":
			node.rotation = fmod(time_alive * 7.0 + float(o.get("phase", 0.0)), TAU)
			node.scale = Vector2.ONE * bs * (1.0 + sin(time_alive * 16.0 + float(o.get("phase", 0.0))) * 0.10)
		"cart":
			# cue roda/kaki kuda bergerak: goyang + bob ritmis
			node.rotation = sin(ph * 0.8) * 0.045
			node.position.y += sin(ph * 1.6) * 3.5
		"car", "truck":
			# cue roda jalan: getar halus + bob kecil searah maju
			node.position.x += sin(time_alive * 31.0 + float(o.get("phase", 0.0))) * 1.4
			node.position.y += sin(ph * 2.2) * 2.0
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
		"jellyfish":  # berdenyut + tentakel goyang, melayang naik-turun
			var pu3 := 1.0 + sin(time_alive * 3.4
				+ float(o.get("phase", 0.0))) * 0.09
			node.scale = Vector2(bs * pu3, bs * (2.0 - pu3))
			node.rotation = sin(ph * 0.8) * 0.07
			node.position.y += sin(time_alive * 2.2
				+ float(o.get("phase", 0.0))) * 8.0
		"shark":  # kepala menghadap Heri (bawah), goyang ekor
			node.rotation = -PI / 2.0 + sin(ph * 1.6) * 0.13
		"whirlpool":  # berputar terus, denyut pelan
			node.rotation = fmod(time_alive * 2.6
				+ float(o.get("phase", 0.0)), TAU)
			node.scale = Vector2.ONE * bs * (1.0
				+ sin(time_alive * 2.4 + float(o.get("phase", 0.0))) * 0.05)
		"reef":  # karang diam; buih di dasar dari sprite
			node.rotation = 0.0
		"knife":
			# sprite pisau diagonal ujung kanan-atas: putar 2,45 rad agar
			# ujung menghadap Heri di bawah; placeholder cone 2,6 rad
			node.rotation = 2.45 + sin(ph * 2.0) * 0.2 \
				if textures_v7.has("knife") else 2.6 + sin(ph * 2.0) * 0.3
	# Chibi 1 pose: feedback telegraph/serangan prosedural node
	# (pengganti pose senjata part-rig): ancang condong+squash+getar
	# saat telegraph/cast, lunge membesar ke arah Heri saat serangan.
	# Badge ! + strip/panah target di _draw tetap penanda utama.
	if str(o.get("frame", "")).begins_with("chibi_"):
		if float(o.get("telegraph_timer", 0.0)) > 0.0 \
				or float(o.get("cast_timer", 0.0)) > 0.0:
			node.rotation += -0.10 + sin(time_alive * 42.0
				+ float(o.get("phase", 0.0))) * 0.02
			node.scale.x *= 1.06
			node.scale.y *= 0.94
		var atk_c := clampf(float(o.get("attack_timer", 0.0)) / 0.45,
			0.0, 1.0)
		if atk_c > 0.0:
			node.rotation += 0.22 * atk_c
			node.scale *= 1.0 + 0.08 * atk_c
			node.position.y += 12.0 * atk_c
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
		elif kind in ["car", "truck", "cart", "walker"]:
			# Kendaraan SEARAH bergerak maju lebih lambat dari Heri:
			# relatif tertarik turun 0,55x scroll, Heri menyalip.
			# Tanpa telegraph !/serangan (beda tegas dari monster
			# standby + telegraph). Tabrakan/EXP tetap jalur biasa.
			speed_mult = 0.55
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
	if bool(cfg().get("vibration", true)):
		Input.vibrate_handheld(90)
	show_hint()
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


const MAX_STARS := 5  # rating kurir 1..5, total 21 stage = 105


func compute_stars() -> int:
	# Rating kurir dari kondisi paket + sisa waktu. Visual paket di
	# layar hasil mengikuti pita ini: 1-2 rusak, 3-4 agak rusak,
	# 5 mulus. Bintang 5 = nyaris tanpa cela DAN cepat; bintang 4 =
	# ambang bintang-3 lama (80% + sisa 5 dtk: satu tabrakan ringan
	# goblin 16 masih lolos, dua tabrakan/rapuh kena sekali gagal).
	if stage["world"] == "boss":
		# Boss tanpa timer rute: sisa HP Heri saja.
		if condition >= 90.0:
			return 5
		if condition >= 70.0:
			return 4
		if condition >= 50.0:
			return 3
		return 2 if condition >= 30.0 else 1
	if condition >= 95.0 and time_left >= 10.0:
		return 5
	if condition >= 80.0 and time_left >= 5.0:
		return 4
	if condition >= 60.0:
		return 3
	return 2 if condition >= 35.0 else 1


func package_state_for_stars(stars: int, isekai: bool = false) -> String:
	# State visual paket result_v14 per pita rating. Isekai memakai
	# varian kain/kayu/tali/segel, dunia nyata kardus modern.
	var prefix := "paket-isekai-" if isekai else "paket-"
	if stars >= 5:
		return prefix + "mulus"
	if stars >= 3:
		return prefix + "agak-rusak"
	return prefix + "rusak"


func result_quote(stars: int) -> String:
	# Quote penerima per pita bintang (review Guren v0.13.4): outro
	# stage tetap salah konteks saat paket rusak (mis. bintang 1 tapi
	# "masih mulus, bintang lima"). Nama pembicara dipertahankan dari
	# outro terlokalisasi; isi mengikuti kondisi: 1-2 rusak (kecewa
	# sopan), 3-4 agak penyok, 5 mulus + terima kasih hangat
	# profesional. Tanpa romance/flirty/alay ke NPC mana pun.
	# Boss pengecualian: Raja Iblis bukan penerima paket, outro-nya
	# (tertindih gunung) tetap dipakai.
	var sid := int(stage.get("id", 0))
	var key := "stage.daily.outro" if is_daily or sid == 101 \
		else "stage.%d.outro" % sid
	var outro := L(key)
	if outro == key:
		outro = str(stage.get("outro", ""))
	if str(stage.get("world", "")) == "boss":
		return outro
	var speaker := outro.split(":")[0].strip_edges() \
		if outro.contains(":") else outro
	# Dunia nyata = kardus, isekai (termasuk Order Harian) = peti
	# kayu + bungkus kain/tali/segel (Masanis v0.14, locale baru).
	var prefix := "result.quote_isekai_" \
		if str(stage.get("world", "")) == "isekai" else "result.quote_"
	if stars >= 5:
		return L(prefix + "high", {"speaker": speaker})
	if stars >= 3:
		return L(prefix + "mid", {"speaker": speaker})
	return L(prefix + "low", {"speaker": speaker})


func _post_dialog_callback(stage_id: int, next_cb: Callable) -> Callable:
	return func() -> void: show_dialog_overlay(
		stage_dialog_title(stage_id, "post"), stage_post_lines(stage_id),
		next_cb, stage_dialog_skip_key(stage_id, "post"))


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
		reward = int(round(float(reward) * (1.0 + float(inv_coin_bonus_pct()) / 100.0)))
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
			if sid >= int(data.get("unlocked_stage", 1)) and sid < 21:
				data["unlocked_stage"] = sid + 1
			xp_gain = int(stage["xp"]) if first_clear else int(int(stage["xp"]) * 0.3)
			if sid == 20:
				data["boss_beaten"] = true
		data["coins"] = int(data.get("coins", 0)) + reward
		data["xp"] = int(data.get("xp", 0)) + xp_gain
		data["total_deliveries"] = int(data.get("total_deliveries", 0)) + 1
		var tray0: Array = data.get("inventory_tray", [])
		if tray0.size() < 24:
			var shape_ids := ["kecil", "kotak_perhiasan", "karpet_gulung", "kotak_kayu_besar", "bentuk_l", "palu_perang", "pistol_mana", "cangkul", "akar_mandragora", "keju", "apel", "jamur", "rempah", "emas_batangan", "madu", "peta", "peti_buah", "karung_gandum", "guci", "ransel_petualang", "kristal_ungu", "lentera", "tabung_panah", "timbangan", "crossbow", "pancingan", "teropong", "kuali_ramuan", "kecapi", "beliung", "tong_anggur", "patung", "peti_kerajaan", "mesin_mana", "telur_naga"]
			tray0.append(shape_ids[int(stage.get("id", 1)) % shape_ids.size()])
			data["inventory_tray"] = tray0
		play_sound("stage_clear")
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
	# Intro v0.12: stage 1/2/3/4 yang memang langkah flow berikutnya
	# memajukan progres; replay stage biasa tidak memicu intro.
	if success and not is_daily and not intro_done() \
			and intro_flow_step(intro_progress()) \
				== "stage%d" % int(stage["id"]):
		data["intro_progress"] = intro_progress() + 1
		save_game()
		var nxt := intro_flow_step(intro_progress())
		var intro_cb := Callable()
		if nxt == "shot":
			intro_cb = func() -> void: start_story("shot")
		elif INTRO_SEGMENTS.has(nxt):
			intro_cb = func() -> void: show_intro(nxt)
		elif nxt == "done":
			# Stage4 terakhir flow: hasil -> menu, intro selesai.
			intro_cb = func() -> void: show_menu()
		# Post beat Stage 1-4 sesudah hasil, sebelum langkah flow
		# berikutnya (Stage 4 + transisi gelap T2).
		if first_clear:
			intro_cb = _post_dialog_callback(int(stage["id"]), intro_cb)
		_show_result(success, reason, stars, reward, xp_gain,
			level_before, level_after, intro_cb)
		return
	# Beat cerita: selesai stage 3 pertama kali -> tertembak -> isekai Lv.0
	if success and not is_daily and int(stage["id"]) == 3 \
			and not bool(data.get("isekai_started", false)):
		var shot_cb: Callable = func() -> void: start_story("shot")
		if first_clear:
			shot_cb = _post_dialog_callback(3, shot_cb)
		_show_result(success, reason, stars, reward, xp_gain, level_before, level_after,
			shot_cb)
		return
	if success and cutscene_should_show(int(stage["id"]), "post",
			first_clear, is_daily):
		# Post first-clear Stage 1-20 umum (boss/parade/ending
		# mempertahankan teks existing; Stage 16 + interlude
		# sabotase). Ending lanjut recap+TAMAT story line4-5.
		var post_sid := int(stage["id"])
		var after_post: Callable = show_map
		if post_sid == 20:
			after_post = func() -> void:
				start_story("ending")
				story_step = 3
				_show_story_step()
		_show_result(success, reason, stars, reward, xp_gain, level_before, level_after,
			_post_dialog_callback(post_sid, after_post))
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



# --- Adegan hasil isekai berlayer (koreksi Guren 2026-12-27) ---
# BUKAN satu gambar utuh: bg guild terpisah + karakter skeleton/skin
# terpisah (Heri skin aktif porter + Laras penerima, HumanSkeleton)
# + paket kain/kayu/tali/segel terpisah di anchor tangan + UI Godot.
# Frame desain 720x900 dipetakan ke scene_rect. Pose: lengan dekat
# (arm_l) diangkat ke tengah, segmen lengan bawah digambar ulang di
# ATAS paket agar glove menekan sisi depan-bawah paket (kontak nyata,
# tidak melayang/dobel). Anchor paket y=530 + lower_arm_l -14deg
# (2026-12-27): ujung jari glove tepat mencapai tepi bawah paket,
# tidak lagi menggantung melewatinya. Nilai pose/anchor sama dengan manifest.json
# "layer_isekai" dan preview tools/make_result_isekai_preview.py.
const RESULT_ISEKAI_FEET := 852.0
const RESULT_ISEKAI_CHAR_SCALE := 0.98
const RESULT_ISEKAI_HERI_X := 190.0
const RESULT_ISEKAI_LARAS_X := 530.0
const RESULT_ISEKAI_PAKET_CENTER := Vector2(360, 530)
const RESULT_ISEKAI_PAKET_WIDTH := 245.0


func _result_isekai_skeleton(is_heri: bool, scene_rect: Rect2,
		lower_arm_only: bool, dim: bool) -> HumanSkeleton:
	var skel := HumanSkeleton.new()
	skel.name = ("result_heri" if is_heri else "result_laras") \
		+ ("_arm_over" if lower_arm_only else "")
	# z segmen skeleton -3..2 relatif node: tanpa z node, kaki (z -2/-3)
	# tenggelam di bawah bg. Urutan: bg 0 < bayangan 2 < karakter 5
	# < paket 8 < lengan-overlay 12.
	skel.z_index = 12 if lower_arm_only else 5
	if is_heri:
		var skin := str(data.get("active_skin", "canon"))
		# Skin bumi/kolor tidak masuk akal di isekai: pakai porter.
		if skin in ["kurir_bumi", "kolor"]:
			skin = "porter_isekai"
		if not skel.load_skin(skin):
			skel.load_character("heri")
	else:
		skel.load_character("laras")
	# Pose serah terima: torso condong ke tengah, lengan dekat naik.
	# Rotasi bone positif = searah jarum jam; arm_l (sisi viewer kanan)
	# perlu rotasi negatif agar glove bergerak ke tengah/atas. Laras
	# dimirror (scale.x negatif) sehingga pose sama terbaca berhadapan.
	skel.bone("torso").rotation = deg_to_rad(3.0)
	skel.bone("upper_arm_l").rotation = deg_to_rad(-16.0)
	skel.bone("lower_arm_l").rotation = deg_to_rad(-14.0)
	if lower_arm_only:
		for bone_name in skel.bone_names():
			if bone_name == "lower_arm_l":
				continue
			for child in skel.bone(bone_name).get_children():
				if child is Sprite2D:
					(child as Sprite2D).visible = false
	var sc := scene_rect.size.x / 720.0
	var cx := RESULT_ISEKAI_HERI_X if is_heri else RESULT_ISEKAI_LARAS_X
	skel.position = scene_rect.position \
		+ Vector2(cx, RESULT_ISEKAI_FEET) * sc \
		+ Vector2(0, ui_anchor_shift_y)
	var cs := RESULT_ISEKAI_CHAR_SCALE * sc
	skel.scale = Vector2(cs if is_heri else -cs, cs)
	if dim:
		skel.modulate = Color(0.72, 0.70, 0.74)
	ui_layer.add_child(skel)
	return skel


func _build_result_isekai_layers(scene_rect: Rect2, stars: int,
		success: bool) -> bool:
	var bg_tex: Texture2D = textures_result.get("bg-guild", null)
	var pkg_name := package_state_for_stars(stars if success else 1, true)
	var pkg_tex: Texture2D = textures_result.get(pkg_name, null)
	if bg_tex == null or pkg_tex == null:
		return false
	var sc := scene_rect.size.x / 720.0
	var dim := not success
	# Layer 1: background guild kosong.
	var bg := TextureRect.new()
	bg.name = "result_layer_bg"
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.custom_minimum_size = Vector2.ZERO
	bg.texture = bg_tex
	bg.clip_contents = true
	if dim:
		bg.modulate = Color(0.72, 0.70, 0.74)
	_place(bg, scene_rect)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(bg)
	# Bayangan tanah di bawah kaki (kontak tanah, bukan melayang).
	for cx in [RESULT_ISEKAI_HERI_X, RESULT_ISEKAI_LARAS_X]:
		var shadow := Polygon2D.new()
		shadow.name = "result_layer_shadow"
		var pts := PackedVector2Array()
		for i in 24:
			var ang := TAU * float(i) / 24.0
			pts.append(Vector2(cos(ang) * 105.0, sin(ang) * 21.0) * sc)
		shadow.polygon = pts
		shadow.z_index = 2
		shadow.color = Color(0.12, 0.07, 0.03, 0.43)
		shadow.position = scene_rect.position \
			+ Vector2(cx, RESULT_ISEKAI_FEET - 5.0) * sc \
			+ Vector2(0, ui_anchor_shift_y)
		ui_layer.add_child(shadow)
	# Layer 2: karakter skeleton/skin terpisah.
	_result_isekai_skeleton(true, scene_rect, false, dim)
	_result_isekai_skeleton(false, scene_rect, false, dim)
	# Layer 3: paket isekai di anchor tangan (pusat 360,530 frame).
	var pw := RESULT_ISEKAI_PAKET_WIDTH * sc
	var pt := TextureRect.new()
	pt.name = "result_package"
	pt.set_meta("package_state", pkg_name)
	pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pt.custom_minimum_size = Vector2.ZERO
	pt.texture = pkg_tex
	pt.z_index = 8
	if dim:
		pt.modulate = Color(0.72, 0.70, 0.74)
	_place(pt, Rect2(scene_rect.position
		+ RESULT_ISEKAI_PAKET_CENTER * sc - Vector2(pw, pw) / 2.0,
		Vector2(pw, pw)))
	pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(pt)
	# Layer 4: lengan bawah+glove di atas paket = kontak tangan-paket.
	_result_isekai_skeleton(true, scene_rect, true, dim)
	_result_isekai_skeleton(false, scene_rect, true, dim)
	return true

func result_scene_name() -> String:
	# Penerima mengikuti stage: dunia nyata bapak/ibu di depan rumah
	# (bukan naik motor), isekai/boss party pahlawan di guild.
	if str(stage.get("world", "")) == "real":
		return "adegan-ibu" if int(stage.get("id", 0)) in [1, 3] \
			else "adegan-bapak"
	return "adegan-isekai-party"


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
	# Panel hasil v0.13.3: adegan serah terima portrait kiri (Heri di
	# depan rumah/guild menyerahkan paket, overlay paket mengikuti
	# pita bintang), rating 5 + kutipan + statistik kanan dengan
	# layout dinamis terukur (kutipan tidak lagi menimpa statistik).
	# Panel memanjang di rasio tinggi, tombol anchor tepi bawah aman.
	var extra := view_offset.y * 2.0
	_anchor_begin(anchor_top_shift())
	panel_wood(Rect2(48, 104, 624, 788 + extra * 0.72), 28)
	panel(Rect2(56, 112, 608, 772 + extra * 0.72), C_PAPER)
	if success:
		label("PAKET SAMPAI!" if world != "boss" else L("result.boss_title"),
			Vector2(84, 126), Vector2(552, 58),
			44 if world != "boss" else 38, C_TEAL_D)
	else:
		label("GAGAL", Vector2(84, 126), Vector2(552, 58), 46,
			Color(0.30, 0.17, 0.48))
	_anchor_end()
	_anchor_begin(anchor_dist_shift(480.0))
	# --- adegan + overlay paket ---
	var scene_name := result_scene_name()
	var scene_tex: Texture2D = MetaData.skin_texture(
		str(data.get("active_skin", "canon")),
		"result_scene." + scene_name.trim_prefix("adegan-"),
		textures_result.get(scene_name, null))
	var scene_rect := Rect2(80, 196, 308, 385)
	panel(scene_rect.grow(5), Color(0.45, 0.30, 0.10), 18, 1.0, false)
	# Isekai: layer terpisah (bg+skeleton+paket), bukan gambar utuh.
	var layered := scene_name == "adegan-isekai-party" \
		and _build_result_isekai_layers(scene_rect, stars, success)
	if layered:
		pass
	elif scene_tex:
		var st := TextureRect.new()
		st.name = "result_scene"
		st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		st.custom_minimum_size = Vector2.ZERO
		st.texture = scene_tex
		st.clip_contents = true
		if not success:
			st.modulate = Color(0.72, 0.70, 0.74)
		_place(st, scene_rect)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(st)
		# Overlay paket di anchor manifest (koordinat adegan 720x900).
		var pkg_name := package_state_for_stars(stars if success else 1)
		var pkg_tex: Texture2D = textures_result.get(pkg_name, null)
		var anchor: Dictionary = result_anchors.get(scene_name, {})
		if pkg_tex and not anchor.is_empty():
			var sc := scene_rect.size.x / 720.0
			var center: Array = anchor.get("paket_center", [372, 640])
			var pw := float(anchor.get("paket_width", 300)) * sc
			var pt := TextureRect.new()
			pt.name = "result_package"
			pt.set_meta("package_state", pkg_name)
			pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pt.custom_minimum_size = Vector2.ZERO
			pt.texture = pkg_tex
			_place(pt, Rect2(scene_rect.position
				+ Vector2(float(center[0]), float(center[1])) * sc
				- Vector2(pw, pw) / 2.0, Vector2(pw, pw)))
			pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui_layer.add_child(pt)
	else:
		# Fallback aset belum ada: bust Heri + paket state besar.
		var fb := Sprite2D.new()
		fb.texture = textures_canon.get("heri_front_real"
			if world == "real" else "heri_idle_isekai_0")
		if fb.texture:
			fb.position = scene_rect.get_center() \
				+ Vector2(0, ui_anchor_shift_y)
			fb.scale = Vector2.ONE * (360.0 / float(fb.texture.get_height()))
			ui_layer.add_child(fb)
	# --- kolom kanan: rating, kutipan, statistik (dinamis) ---
	var col_x := 412.0
	var col_w := 224.0
	var cy := 200.0
	if success:
		for i in MAX_STARS:
			_star_polygon(Vector2(col_x + 24 + i * 44, cy + 22
				+ ui_anchor_shift_y), 21.0,
				Color(0.75, 0.72, 0.68, 0.40) if i >= stars
				else Color(1.0, 0.80, 0.28))
		cy += 52.0
		label("Rating penerima %d/5" % stars, Vector2(col_x, cy),
			Vector2(col_w, 30), 20, C_BROWN)
		cy += 38.0
	var font := get_theme_default_font()
	var quote := result_quote(stars) if success else reason
	# Quote isekai kain/kayu lebih panjang dari kardus: font turun
	# adaptif agar kolom kanan tidak menembus strip progres/border.
	var quote_fs := 22
	var quote_h := ceilf(font.get_multiline_string_size(quote,
		HORIZONTAL_ALIGNMENT_LEFT, col_w, quote_fs).y)
	while quote_h > 140.0 and quote_fs > 18:
		quote_fs -= 1
		quote_h = ceilf(font.get_multiline_string_size(quote,
			HORIZONTAL_ALIGNMENT_LEFT, col_w, quote_fs).y)
	label(quote, Vector2(col_x, cy), Vector2(col_w, quote_h), quote_fs,
		C_INK, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	cy += quote_h + 12.0
	if success:
		var lines := "Koin +%d\nKondisi %d%%" % [reward, int(condition)]
		if world != "boss":
			lines += "\nSisa %d dtk\nEXP +%d" % [int(ceil(time_left)), xp_gain]
		elif xp_gain > 0:
			lines += "\nEXP selesai +%d" % xp_gain
		if route_dodge_exp > 0:
			lines += "\nMenghindar +%d (Lv.%d)" % [route_dodge_exp, level_after]
		elif xp_gain > 0:
			lines += "\nLevel sekarang Lv.%d" % level_after
		if perfect_dodges > 0 or near_misses > 0:
			lines += "\nSempurna x%d • Nyaris x%d" % [perfect_dodges, near_misses]
		if level_after > level_before:
			lines += "\nNAIK LEVEL! Lv.%d → Lv.%d" % [level_before, level_after]
		if last_picked_node == "teleportasi":
			lines += "\nDash berevolusi: TELEPORTASI!"
		elif last_picked_node != "":
			lines += "\nSkill dipilih: %s" % \
				str(GameData.node_info(last_picked_node).get("label", last_picked_node))
		if int(data.get("pending_levelups", 0)) > 0:
			lines += "\nPilih 1 dari 3 skill!"
		if str(stage["event"]) == "cod":
			lines += "\nCOD %d/3%s" % [cod_coins,
				"" if cod_coins >= 3 else " (dipotong)"]
		var lines_fs := 21
		var lines_h := ceilf(font.get_multiline_string_size(lines,
			HORIZONTAL_ALIGNMENT_LEFT, col_w, lines_fs).y)
		while cy + lines_h > 735.0 and lines_fs > 18:
			lines_fs -= 1
			lines_h = ceilf(font.get_multiline_string_size(lines,
				HORIZONTAL_ALIGNMENT_LEFT, col_w, lines_fs).y)
		label(lines, Vector2(col_x, cy), Vector2(col_w, lines_h), lines_fs,
			C_INK, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		cy += lines_h + 10.0
		if result_note != "":
			# Catatan panjang (kasus terburuk) pindah ke bawah adegan
			# selebar panel agar tidak menembus strip progres.
			var note_h := ceilf(font.get_multiline_string_size(result_note,
				HORIZONTAL_ALIGNMENT_LEFT, col_w, 18).y)
			if cy + note_h <= 740.0:
				label(result_note, Vector2(col_x, cy),
					Vector2(col_w, note_h), 18, C_BROWN,
					HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
			else:
				var wide_h := ceilf(font.get_multiline_string_size(
					result_note, HORIZONTAL_ALIGNMENT_LEFT, 552.0, 19).y)
				label(result_note, Vector2(84, 604),
					Vector2(552, wide_h), 19, C_BROWN,
					HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	else:
		label("Tidak apa-apa. Kurir juga manusia. Coba lagi, lajurnya dihafal pelan-pelan.",
			Vector2(col_x, cy), Vector2(col_w, 120), 21,
			Color(0.35, 0.32, 0.3), HORIZONTAL_ALIGNMENT_LEFT,
			VERTICAL_ALIGNMENT_TOP)
	_anchor_end()
	# --- strip progres dasar panel ---
	_anchor_begin(anchor_dist_shift(820.0))
	var total_stars := 0
	for k in (data.get("stars", {}) as Dictionary).keys():
		total_stars += clampi(int((data["stars"] as Dictionary)[k]),
			0, MAX_STARS)
	panel(Rect2(84, 756, 552, 92), Color(0.93, 0.88, 0.74), 18)
	label("Bintang %d/%d  •  Antar selesai %d  •  Lv.%d" % [total_stars,
		MAX_STARS * 21, int(data.get("total_deliveries", 0)), level()],
		Vector2(108, 764), Vector2(504, 36), 24, Color(0.35, 0.32, 0.3))
	var prog_r := GameData.xp_progress(int(data.get("xp", 0)))
	var exp_track := ColorRect.new()
	_place(exp_track, Rect2(140, 812, 330, 16))
	exp_track.color = Color(0.55, 0.47, 0.36, 0.55)
	ui_layer.add_child(exp_track)
	var exp_fill := ColorRect.new()
	_place(exp_fill, Rect2(142, 814, 326.0 * clampf(
		float(prog_r[1]) / float(prog_r[2]), 0.0, 1.0), 12))
	exp_fill.color = Color(0.95, 0.72, 0.22)
	ui_layer.add_child(exp_fill)
	var exp_l := label("EXP %d/%d" % [int(prog_r[1]), int(prog_r[2])],
		Vector2(482, 802), Vector2(140, 36), 20, Color(0.42, 0.32, 0.18),
		HORIZONTAL_ALIGNMENT_LEFT)
	exp_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	_anchor_end()
	# --- tombol anchor tepi bawah aman ---
	_anchor_begin(anchor_bottom_shift())
	var y := 908.0
	if int(data.get("pending_levelups", 0)) > 0:
		button(L("menu.choose_skill"),
			Rect2(140, y, 440, 84), func() -> void: show_draft("result"),
			C_GOLD, 34)
		count_badge(Rect2(140, y, 440, 84), int(data["pending_levelups"]))
		y += 96
	if next_cb.is_valid():
		button("▶ Lanjut Cerita", Rect2(140, y, 440, 84), next_cb, C_PURPLE, 36)
		y += 96
	elif success and not is_daily and int(stage["id"]) < 21:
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
	_anchor_end()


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
	# Dim menutup layar penuh termasuk strip ekstra (bukan _place:
	# kompresi safe-area akan menyisakan strip tak teredup).
	dim.position = -view_offset
	dim.size = view_size
	dim.color = Color(0.05, 0.04, 0.09, 0.92)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_layer.add_child(dim)
	var pending := int(data.get("pending_levelups", 0))
	var title := L("draft.title", {"level": level()})
	if pending > 1:
		title += L("draft.remaining", {"count": pending})
	# panel latar judul: HUD di belakang overlay tidak menembus judul
	# (QC v0.7 siklus 1: "Lv.1" dan "0/80" terbaca menimpa judul)
	_anchor_begin(anchor_top_shift())
	panel_wood(Rect2(16, 56, 688, 116), 20)
	var tl := label(title, Vector2(36, 64), Vector2(648, 52), 36, C_CREAM)
	tl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	tl.add_theme_constant_override("shadow_offset_x", 2)
	tl.add_theme_constant_override("shadow_offset_y", 2)
	label(L("draft.hint"),
		Vector2(36, 120), Vector2(648, 36), 21, Color(1, 1, 1, 0.85))
	_anchor_end()
	_anchor_begin(anchor_dist_shift(500.0))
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
		# Jangan disable kartu: lock 0,4 dtk hanya guard di callback.
		# Disabled saat build tidak pernah di-enable lagi (bug Guren).
		if selected:
			for state in ["normal", "hover", "pressed", "disabled"]:
				var sbx := card_btn.get_theme_stylebox(state) as StyleBoxFlat
				if sbx:
					sbx.border_color = Color(1.0, 0.85, 0.35)
					sbx.set_border_width_all(6)
		# Rarity dari level node: >=7 legend permata biru, >=4 langka,
		# selain itu besi biasa (bingkai aset Guren v0.13.23).
		var node_level := int(info.get("level", 1))
		var rarity := "LEGEND" if node_level >= 7 else ("LANGKA" if node_level >= 4 else "BIASA")
		var card_name := "card_legend" if rarity == "LEGEND" else ("card_langka" if rarity == "LANGKA" else "card_biasa")
		if not add_frame_tex(card_name, rect):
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
			Vector2(164, 56), 23, C_CREAM)
		var branch_label := "Kartu Pengisi" if branch == "" \
			else str(GameData.BRANCHES[branch]["label"])
		label(branch_label, Vector2(x + 26, y + 148), Vector2(164, 28), 18, Color(0.95, 0.82, 0.50))
		label(("%s • " % rarity) + str(info.get("type", "")).to_upper(), Vector2(x + 26, y + 176),
			Vector2(164, 26), 15, Color(0.85, 0.88, 0.92))
		# desc: kotak 164x258 fs16 menampung desc terpanjang semua
		# kartu (Lempar Pengalih 253px) tanpa potong — diaudit smoke
		var desc_l := label(str(info.get("desc", "")), Vector2(x + 26, y + 204),
			Vector2(164, 258), 16, C_CREAM, HORIZONTAL_ALIGNMENT_CENTER,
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
			Color(0.88, 0.84, 0.74), HORIZONTAL_ALIGNMENT_CENTER,
			VERTICAL_ALIGNMENT_TOP)
		foot_l.clip_text = false
		if selected:
			panel(Rect2(x + 44, y - 22, 128, 42), Color(1.0, 0.82, 0.32), 21)
			label("✓ TERPILIH", Vector2(x + 52, y - 20), Vector2(112, 38), 20,
				C_INK)
	_anchor_end()
	_anchor_begin(anchor_dist_shift(920.0))
	if draft_return == "game":
		# strip info cabang mengisi ruang kosong bawah draft (QC v0.9)
		panel(Rect2(36, 932, 648, 76), C_PAPER, 18)
		label("Kabur Cepat  •  Licin / Mengelak  •  Porter Tangguh",
			Vector2(56, 940), Vector2(608, 30), 21, C_TEAL_D)
		label("Node permanen, tanpa respec — pilih untuk gaya kaburmu.",
			Vector2(56, 972), Vector2(608, 26), 17, C_BROWN)
	var take := button(L("draft.take"), Rect2(180, 836, 360, 84),
		func() -> void: pick_draft(draft_selected), C_GREEN, 34,
		draft_selected == "")
	take.disabled = draft_selected == "" 
	if draft_return != "game":
		button(L("draft.later"), Rect2(260, 936, 200, 64), func() -> void:
			_close_draft_overlay()
			if draft_return == "result":
				_show_result(last_result_success, last_result_reason,
					last_result_stars, last_result_reward, last_result_xp,
					last_result_level_before, level(), last_result_next)
			elif draft_return == "map":
				show_map()
			else:
				show_menu(), Color(0.35, 0.33, 0.32), 28)
	_anchor_end()
	# Panel bawah anchor tepi bawah aman: Heri idle + tips memilih.
	_anchor_begin(anchor_bottom_shift())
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
	_anchor_end()
	_raise_overlay_children(draft_child_start)
	queue_redraw()


func pick_draft(id: String) -> void:
	if id == "" or not draft_open or draft_lock_timer > 0.0:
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
		resume_label = label(L("pause.ready"), Vector2(210, 520), Vector2(300, 80),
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
	_anchor_begin(anchor_top_shift())
	var title := label("SKILL TREE", Vector2(36, 26), Vector2(460, 56), 40,
		C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	label("Lv.%d • %d/15 node • pilih 1 dari 3 tiap naik level" \
		% [level(), nodes_owned().size()],
		Vector2(36, 82), Vector2(640, 34), 21, Color(1, 1, 1, 0.9),
		HORIZONTAL_ALIGNMENT_LEFT)
	button("← Kembali", Rect2(492, 22, 204, 64), func() -> void:
		if tree_return == "map":
			show_map()
		else:
			show_menu(), C_RED, 24)
	_anchor_end()
	_anchor_begin(anchor_dist_shift(560.0))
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
	_anchor_end()
	# panel detail node terpilih
	_anchor_begin(anchor_dist_shift(1050.0))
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
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	pill_label("Ketuk node untuk detail • permanen, tanpa respec",
		Rect2(84, 1168, 552, 46), 19)
	_anchor_end()


# --------------------------------------------------------------------- intro
# v0.12: panel dialog prolog 7 chapter bumi + Isekai Chapter 1
# (naskah docs/INTRO-7-CHAPTER-DIALOG.md). Tanpa sosok pemindah,
# tanpa nama proper baru (label peran), tanpa gore. Ch7 panel
# bangun/papan status digabung ke pembuka isekai agar tidak dobel
# dengan story shot existing; Ch7 pra-stage3 = titik merah,
# hening, layar hitam.
const INTRO_FLOW := ["ch1_open", "stage1", "ch1_close", "ch2", "ch3",
	"ch4", "ch5_open", "stage2", "ch5_close", "ch6", "ch7", "stage3",
	"shot", "isekai_open", "isekai_gate", "t1_night", "stage4", "done"]
const INTRO_REPLAY := ["ch1_open", "ch1_close", "ch2", "ch3", "ch4",
	"ch5_open", "ch5_close", "ch6", "ch7", "isekai_open", "isekai_gate",
	"t1_night"]
const INTRO_CHOICES := [
	"Mengurus izin antre saja butuh tiga formulir. Yang sabar bukan warga, tapi kertasnya.",
	"Katanya serba digital, tapi tetap diminta fotokopi tiga rangkap. Printer ikut lembur."]
# panel: [pembicara, teks, portrait, opsi khusus]
# portrait: heri_bumi/heri_isekai/wanita_desa/anak_desa/kakak/penjaga/"".
# QC v0.12 s1: portrait HANYA pembicara yang punya portrait
# (Heri/wanita/anak/kakak/penjaga); pembicara lain "" -> chip peran,
# TIDAK menampilkan portrait Heri tersenyum.
const INTRO_SEGMENTS := {
	"ch1_open": {"label": "@intro.ch1.title", "bg": "",
		"world": "real",
		"summary": "@intro.ch1.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch1.line1", "heri_bumi", ""],
			["@intro.speaker.customer", "@intro.ch1.line2", "", ""],
			["@intro.speaker.heri", "@intro.ch1.line3", "heri_bumi", ""]]},
	"ch1_close": {"label": "@intro.ch1.title", "bg": "",
		"world": "real",
		"summary": "@intro.ch1.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch1.line4", "heri_bumi", "thought"]]},
	"ch2": {"label": "@intro.ch2.title",
		"bg": "ch2_warung_malam_tv", "world": "real",
		"summary": "@intro.ch2.summary",
		"panels": [
			["@intro.speaker.ruler_tv", "@intro.ch2.pidato1", "", ""],
			["@intro.speaker.guest1", "@intro.ch2.pidato2", "", ""],
			["@intro.speaker.warung_tv", "@intro.ch2.line1", "", ""],
			["@intro.speaker.heri", "@intro.ch2.line2", "heri_bumi", ""],
			["@intro.speaker.guest1", "@intro.ch2.line3", "", ""],
			["@intro.speaker.guest2", "@intro.ch2.line4", "", ""],
			["@intro.speaker.stall_owner", "@intro.ch2.line5", "", ""]]},
	"ch3": {"label": "@intro.ch3.title",
		"bg": "ch3_ruang_keluarga", "world": "real",
		"summary": "@intro.ch3.summary",
		"panels": [
			["@intro.speaker.nephew", "@intro.ch3.line1", "", ""],
			["@intro.speaker.heri", "@intro.ch3.line2", "heri_bumi", ""],
			["@intro.speaker.nephew", "@intro.ch3.line2b", "", ""],
			["@intro.speaker.sister", "@intro.ch3.line3", "kakak", ""],
			["@intro.speaker.brother_in_law", "@intro.ch3.line4", "", ""],
			["@intro.speaker.heri", "@intro.ch3.line5", "heri_bumi", ""]]},
	"ch4": {"label": "@intro.ch4.title",
		"bg": "ch4_dapur_tengah_malam_kulkas", "world": "real",
		"summary": "@intro.ch4.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch4.line1", "heri_bumi", "thought"],
			["@intro.speaker.heri", "@intro.ch4.line2", "heri_bumi", "thought"],
			["@intro.speaker.heri", "@intro.ch4.line3", "heri_bumi", "choice"],
			["@intro.speaker.heri", "@intro.ch4.line4", "heri_bumi", "thought"]]},
	"ch5_open": {"label": "@intro.ch5.title",
		"bg": "ch5_gang_pedagang_mencurigakan", "world": "real",
		"summary": "@intro.ch5.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch5.line1", "heri_bumi", "thought"],
			["@intro.speaker.vendor", "@intro.ch5.line2", "", ""],
			["@intro.speaker.heri", "@intro.ch5.line3", "heri_bumi", ""]]},
	"ch5_close": {"label": "@intro.ch5.title",
		"bg": "ch5_gang_pedagang_mencurigakan", "world": "real",
		"summary": "@intro.ch5.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch5.line4", "heri_bumi", "thought"]]},
	"ch6": {"label": "@intro.ch6.title",
		"bg": "ch6_gang_sore_anak_tetangga", "world": "real",
		"summary": "@intro.ch6.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch6.line1", "heri_bumi", ""],
			["@intro.speaker.neighbor_kid", "@intro.ch6.line2", "", ""],
			["@intro.speaker.neighbor_kid", "@intro.ch6.line3", "", ""],
			["@intro.speaker.heri", "@intro.ch6.line4", "heri_bumi", "thought"],
			["@intro.speaker.kid_mother", "@intro.ch6.line5", "", ""]]},
	"ch7": {"label": "@intro.ch7.title",
		"bg": "ch7_gang_senja_sepi", "world": "real",
		"summary": "@intro.ch7.summary",
		"panels": [
			["@intro.speaker.heri", "@intro.ch7.line1", "heri_bumi", "dark1"],
			["@intro.speaker.silence", "@intro.ch7.line2", "", "dark2"],
			["@intro.speaker.black_screen", "@intro.ch7.line3", "", "dark3"]]},
	"isekai_open": {"label": "@intro.isekai1.title",
		"bg": "menu", "world": "isekai",
		"summary": "@intro.isekai1.summary_open",
		"panels": [
			["@intro.speaker.heri", "@intro.isekai1.line1", "heri_isekai", ""],
			["@intro.speaker.status_board", "@intro.isekai1.line2", "", "status"],
			["@intro.speaker.heri", "@intro.isekai1.line3", "heri_isekai", ""],
			["@intro.speaker.heri", "@intro.isekai1.line4", "heri_isekai", ""],
			["@intro.speaker.heri", "@intro.isekai1.line5", "heri_isekai", ""]]},
	"isekai_gate": {"label": "@intro.isekai1.title",
		"bg": "ch8_gerbang_desa", "world": "isekai",
		"summary": "@intro.isekai1.summary_gate",
		"panels": [
			["Penjaga Gerbang", "@intro.isekai1.gate1", "penjaga", ""],
			["Heri", "@intro.isekai1.gate2", "heri_isekai", ""],
			["Penjaga Gerbang", "@intro.isekai1.gate2b", "penjaga", ""],
			["Heri", "@intro.isekai1.gate3", "heri_isekai", ""],
			["Anak Desa", "@intro.isekai1.gate3b", "anak_desa", ""],
			["Wanita Desa", "@intro.isekai1.gate4", "wanita_desa", ""],
			["Heri", "@intro.isekai1.gate5", "heri_isekai", ""],
			["Heri", "@intro.isekai1.gate6", "heri_isekai", "thought"],
			["Wanita Desa", "@intro.isekai1.gate7", "wanita_desa", ""],
			["Penjaga Gerbang", "@intro.isekai1.gate8", "penjaga", ""]]},
	# T1 malam pertama: screen gelap teks saja antara gerbang dan
	# Stage 4; permintaan antar roti keesokan pagi ada di sini,
	# bukan gate9 lama yang melompat tanpa transisi malam.
	"t1_night": {"label": "@intro.t1.title", "bg": "",
		"world": "isekai", "dark": true,
		"summary": "@intro.t1.summary",
		"panels": [
			["@cutscene.speaker.narasi", "@intro.t1.line1", "", "dark"],
			["@cutscene.speaker.narasi", "@intro.t1.line2", "", "dark"],
			["@cutscene.speaker.narasi", "@intro.t1.line3", "", "dark"]]},
}


# CG full-bleed per panel intro (assets/cutscene_cg_v14). Urutan
# mengikuti INTRO_SEGMENTS; panel tanpa CG jatuh ke BG intro_v12.
# Kostum: Heri kolor sejak bangun isekai (cg-isekai-kolor-*) sampai
# reveal pakaian porter di panel gerbang 10 (cg-gerbang-kolor-3),
# paket pertama panel 11 (cg-gerbang-kolor-4). CG hoodie lama
# (cg-ch7-4/cg-gerbang-1..4) tidak dipakai + dikecualikan dari export.
# Slot skin "cg.<nama>" bisa menimpa CG.
const INTRO_CG := {
	"ch1_open": ["cg-ch1-1-cek-label", "cg-ch1-2-serah-paket",
		"cg-ch1-3-motor-gang"],
	"ch1_close": ["cg-ch1-4-rute-panjang"],
	"ch2": ["cg-ch2-1-warung-tv", "cg-ch2-1-warung-tv",
		"cg-ch2-1-warung-tv", "cg-ch2-2-bisik-pengunjung",
		"cg-ch2-2-bisik-pengunjung", "cg-ch2-3-heri-menatap-tv",
		"cg-ch2-4-teh-ibu-warung"],
	"ch3": ["cg-ch3-1-keponakan-menyambut", "cg-ch3-1b-cokelat-keponakan",
		"cg-ch3-1b-cokelat-keponakan", "cg-ch3-2-makan-keluarga",
		"cg-ch3-4-sofa-keluarga", "cg-ch3-4-sofa-keluarga"],
	"ch4": ["cg-ch4-1-kulkas-tengah-malam", "cg-ch4-2-scroll-berita",
		"cg-ch4-3-mengetik-sindiran", "cg-ch4-4-menguap-tidur"],
	"ch5_open": ["cg-ch5-1-gerobak-asing", "cg-ch5-2-pedagang-bertanya",
		"cg-ch5-3-heri-curiga"],
	"ch5_close": ["cg-ch5-4-menoleh-pulang"],
	"ch6": ["cg-ch6-1-titik-merah-dada", "cg-ch6-2-laser-mainan",
		"cg-ch6-3-pertanyaan-anak", "cg-ch6-4-rasa-aman-palsu",
		"cg-ch6-4-rasa-aman-palsu"],
	"ch7": ["cg-ch7-1-laser-jendela-malam",
		"cg-ch7-2-laser-jidat-closeup", "cg-ch7-3-burung-beterbangan"],
	"isekai_open": ["cg-isekai-kolor-1-bangun-hutan",
		"cg-isekai-kolor-2-papan-status-lv0",
		"cg-isekai-kolor-2-papan-status-lv0",
		"cg-isekai-kolor-3-asap-desa-kejauhan",
		"cg-isekai-kolor-4-lari-ke-asap"],
	"isekai_gate": ["cg-gerbang-kolor-1-dicegat-penjaga",
		"cg-gerbang-kolor-1-dicegat-penjaga",
		"cg-gerbang-kolor-1-dicegat-penjaga",
		"cg-gerbang-kolor-1-dicegat-penjaga",
		"cg-gerbang-kolor-2-selendang-wanita-desa",
		"cg-gerbang-kolor-2-selendang-wanita-desa",
		"cg-gerbang-kolor-2-selendang-wanita-desa",
		"cg-gerbang-kolor-2-selendang-wanita-desa",
		"cg-gerbang-kolor-2-selendang-wanita-desa",
		"cg-gerbang-kolor-3-reveal-pakaian-porter"],
}


func intro_cg_name() -> String:
	var arr: Array = INTRO_CG.get(intro_segment, [])
	if arr.is_empty():
		return ""
	return str(arr[mini(intro_panel, arr.size() - 1)])


func intro_done() -> bool:
	return bool(data.get("intro_done", false)) \
		or int(data.get("intro_progress", 0)) >= INTRO_FLOW.size() - 1


func intro_progress() -> int:
	return clampi(int(data.get("intro_progress", 0)), 0,
		INTRO_FLOW.size() - 1)


func intro_flow_step(pos: int) -> String:
	return str(INTRO_FLOW[clampi(pos, 0, INTRO_FLOW.size() - 1)])


func _play_pressed(next_id: int) -> void:
	# MAIN pemain baru/belum selesai intro: lanjut langkah tersimpan.
	# Pemain lama/selesai: perilaku lama persis.
	if intro_done():
		start_stage(next_id)
		return
	_intro_resume()


func _intro_resume() -> void:
	var step := intro_flow_step(intro_progress())
	if INTRO_SEGMENTS.has(step):
		show_intro(step)
	elif step.begins_with("stage"):
		start_stage(int(step.trim_prefix("stage")))
	elif step == "shot":
		start_story("shot")
	else:
		show_menu()


func show_intro_replay() -> void:
	# Replay panel saja: tanpa gameplay/reward/progres berubah.
	intro_replay = true
	show_intro(str(INTRO_REPLAY[0]))


func show_intro(seg_id: String) -> void:
	intro_segment = seg_id
	intro_panel = 0
	intro_showing_summary = false
	screen = "intro"
	_show_intro_panel()


func _intro_portrait_tex(key: String) -> Texture2D:
	var name: String = {"heri_bumi": "portrait-heri-bumi",
		"heri_isekai": "portrait-heri-isekai",
		"wanita_desa": "bust-wanita-desa",
		"anak_desa": "bust-anak-desa",
		"kakak": "bust-kakak-bumi",
		"penjaga": "portrait-penjaga-gerbang"}.get(key, "")
	return textures_intro.get(name, null)


# Koreksi pengguna 2026-12-26 23:11: bercakap-cakap TIDAK memakai
# portrait besar berbingkai emas; cukup bust kecil di sudut kotak
# dialog. Crop wajah/bahu menghindari ornamen bingkai emas di tepi.
# QC gate 84: wanita & anak desa memakai bust solo 1024x1024
# masing-masing (bukan crop portrait duo); Kakak Heri memakai
# bust-kakak-bumi 620x620 hasil crop concepts/portrait-kakak-bumi
# (concepts/ ter-exclude dari export, jadi turunan disimpan di
# assets/intro_v12/). Wajah Kakak = wajah wanita desa, pakaian bumi.
const INTRO_BUST_CROP := {
	"heri_bumi": Rect2(150, 40, 420, 420),
	"heri_isekai": Rect2(130, 45, 420, 420),
	"wanita_desa": Rect2(260, 55, 540, 540),
	"anak_desa": Rect2(195, 65, 640, 640),
	"kakak": Rect2(0, 0, 620, 620),
	"penjaga": Rect2(180, 40, 420, 420),
}


func _intro_bust_tex(key: String) -> Texture2D:
	var base := _intro_portrait_tex(key)
	if base == null or not INTRO_BUST_CROP.has(key):
		return null
	var at := AtlasTexture.new()
	at.atlas = base
	at.region = INTRO_BUST_CROP[key]
	return at


func _intro_speaker_side(speaker: String) -> int:
	# Konsisten per karakter: Heri selalu kiri, lawan bicara kanan.
	return -1 if speaker in ["Heri", "Ringkasan", "@intro.speaker.heri"] else 1


# Crop aman per CG intro: [zoom, focal_y] — focal_y 1,0 =
# crop bawah maksimal (gambar naik). CG gerbang selendang:
# kepala anak desa y855-1035 di 720x1280 tertutup bubble
# dialog (QC v0.13.6); zoom 1,12 + focal bawah mengangkat
# wajah utuh di atas tepi bubble 2 baris (y~1006).
# Hanya untuk rasio dekat 9:16: di rasio lebih tinggi cover
# crop sisi sudah mengangkat subjek relatif bubble, zoom
# tambahan justru memotong wajah tepi.
const INTRO_CG_CROP := {
	"cg-gerbang-kolor-2-selendang-wanita-desa": [1.12, 1.0],
}


func _draw_cover(tex: Texture2D, rect: Rect2,
		modulate: Color = Color.WHITE, zoom: float = 1.0,
		focal_y: float = 0.5) -> void:
	# Cover-crop: bg 720x1280 mengisi viewport expand (lebih
	# tinggi/lebar) tanpa distorsi dan tanpa bar hitam.
	var ts := Vector2(tex.get_size())
	var scale_v := maxf(rect.size.x / ts.x, rect.size.y / ts.y) * zoom
	var src := rect.size / scale_v
	var src_pos := Vector2((ts.x - src.x) / 2.0,
		(ts.y - src.y) * focal_y)
	draw_texture_rect_region(tex, rect, Rect2(src_pos, src), modulate)


func _draw_intro_bg() -> void:
	var seg: Dictionary = INTRO_SEGMENTS.get(intro_segment, {})
	var bg := str(seg.get("bg", ""))
	var dark := 0.0
	if not intro_showing_summary and seg.size() > 0:
		var panels: Array = seg["panels"]
		if intro_panel < panels.size():
			match str(panels[intro_panel][3]):
				"dark1": dark = 0.45
				"dark2": dark = 0.75
				"dark3": dark = 0.96
	if bool(seg.get("dark", false)):
		dark = 0.97
	var tex: Texture2D = null
	var cg_name := intro_cg_name()
	if cg_name != "":
		# CG full-bleed cover-crop; slot skin bisa menimpa per CG.
		tex = MetaData.skin_texture(str(data.get("active_skin", "canon")),
			"cg." + cg_name, textures_cg.get(cg_name, null))
	if tex == null and bg == "menu":
		tex = textures_v8.get("menu_bg", null)
	elif tex == null and bg != "":
		tex = textures_intro.get(bg, null)
		if tex == null and bg == "ch8_gerbang_desa":
			# Fallback bila bg gerbang desa belum ada/ter-import.
			tex = textures_v8.get("menu_bg", null)
	if tex:
		var full := _full_rect()
		var crop: Array = INTRO_CG_CROP.get(cg_name, [])
		if not crop.is_empty() \
				and full.size.y / full.size.x < 1.9:
			_draw_cover(tex, full, Color.WHITE,
				float(crop[0]), float(crop[1]))
		else:
			_draw_cover(tex, full)
	elif str(seg.get("world", "real")) == "isekai":
		_draw_isekai_bg()
	else:
		_draw_real_bg()
		_draw_road("real", 1140.0)
	if dark > 0.0:
		draw_rect(_full_rect(), Color(0.01, 0.01, 0.03, dark))


func _intro_text(raw: String) -> String:
	# Teks panel "@kunci.locale" diambil dari locale aktif.
	return L(raw.trim_prefix("@")) if raw.begins_with("@") else raw


func _show_intro_panel() -> void:
	clear_screen()
	queue_redraw()
	var seg: Dictionary = INTRO_SEGMENTS[intro_segment]
	if bool(seg.get("dark", false)):
		_show_dark_intro_panel(seg)
		return
	var panels: Array = seg["panels"]
	var panel_data: Array = panels[mini(intro_panel, panels.size() - 1)]
	var speaker_raw := "Ringkasan" if intro_showing_summary \
		else str(panel_data[0])
	var speaker := _intro_text(speaker_raw)
	var text := _intro_text(str(seg["summary"])) if intro_showing_summary \
		else _intro_text(str(panel_data[1]))
	var special := "" if intro_showing_summary else str(panel_data[3])
	var is_choice := special == "choice"
	var is_caption := intro_showing_summary or speaker_raw in \
		["(Hening)", "(Layar hitam)", "Papan Status", "TV warung",
		"@intro.speaker.silence", "@intro.speaker.black_screen",
		"@intro.speaker.warung_tv", "@intro.speaker.status_board"]
	var is_thought := special == "thought"
	var side := _intro_speaker_side(speaker_raw)
	if str(panel_data[1]).contains("ch3.line2"):
		side = 1  # CG cokelat: Heri di kanan frame
	var font := get_theme_default_font()
	# Bar atas anchor tepi aman; footer + bubble anchor tepi bawah.
	_anchor_begin(anchor_top_shift())
	button("✕ Menu", Rect2(548, 36, 136, 54), func() -> void:
		intro_replay = false
		show_menu(), Color(0.16, 0.13, 0.20, 0.92), 24)
	pill_label(_intro_text(str(seg["label"])), Rect2(36, 36, 500, 54), 21,
		C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_anchor_end()
	_anchor_begin(anchor_bottom_shift())
	var footer_y := 1182.0
	# Tap area layar (di bawah bar atas, di atas footer) = lanjut.
	if not is_choice:
		var tap := Button.new()
		_place(tap, Rect2(0, 110, W, footer_y - 110.0))
		tap.mouse_filter = Control.MOUSE_FILTER_STOP
		for st in ["normal", "hover", "pressed", "focus"]:
			var tsb := StyleBoxFlat.new()
			tsb.bg_color = Color(0, 0, 0, 0)
			tap.add_theme_stylebox_override(st, tsb)
		tap.pressed.connect(_intro_advance)
		ui_layer.add_child(tap)
	if special == "status":
		# Papan status Lv.0 melayang di atas bubble narasi.
		var sy := 560.0
		panel(Rect2(162, sy, 396, 300), Color(0.17, 0.10, 0.30, 0.96),
			24, 2.0)
		label("STATUS", Vector2(194, sy + 22), Vector2(332, 48), 34,
			Color(1.0, 0.85, 0.45))
		label("HERI — PORTER\nLevel: 0\nSkill: -\nKapasitas: 10 kg\nStamina: 100",
			Vector2(194, sy + 80), Vector2(332, 196), 30, C_CREAM)
	# --- bubble komik / caption / kartu ringkasan ---
	# Lebar mengikuti panjang teks (mapping: <=70 standar 446px,
	# >70 lebar penuh 648px), font tetap 27 tidak dikecilkan.
	# Bubble panjang 560px = 3 baris dan tepi atasnya menutupi
	# kepala anak desa di gerbang 720x1280 (QC v0.13.6); 648px
	# = 2 baris, tepi atas turun ~34px sehingga wajah bebas.
	var bubble_w := 648.0 if is_caption or text.length() > 70 \
		else 446.0
	var pad := 22.0
	var text_w := bubble_w - pad * 2.0
	var text_h := ceilf(font.get_multiline_string_size(text,
		HORIZONTAL_ALIGNMENT_LEFT, text_w, 27).y)
	var bubble_h := text_h + pad * 2.0 + (34.0 if not is_caption else 0.0)
	var bubble_x := 36.0 if is_caption or side < 0 \
		else W - 36.0 - bubble_w
	var bubble_y := footer_y - 24.0 - bubble_h
	var bubble := Panel.new()
	bubble.name = "intro_bubble"
	_place(bubble, Rect2(bubble_x, bubble_y, bubble_w, bubble_h))
	var bsb := StyleBoxFlat.new()
	if is_caption:
		bsb.bg_color = Color(0.06, 0.09, 0.16, 0.92)
		bsb.border_color = Color(0.85, 0.64, 0.28)
		bsb.set_corner_radius_all(16)
	else:
		bsb.bg_color = Color(0.99, 0.96, 0.88, 0.97)
		bsb.border_color = Color(0.45, 0.30, 0.10)
		bsb.set_corner_radius_all(42 if is_thought else 26)
	bsb.set_border_width_all(3)
	bsb.shadow_color = Color(0, 0, 0, 0.40)
	bsb.shadow_size = 8
	bsb.shadow_offset = Vector2(0, 4)
	bubble.add_theme_stylebox_override("panel", bsb)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(bubble)
	if not is_caption:
		# Ekor bubble menunjuk sisi pembicara di CG (Heri kiri,
		# lawan bicara kanan); thought = lingkaran kecil berurutan.
		var tail_x := bubble_x + 84.0 if side < 0 \
			else bubble_x + bubble_w - 84.0
		if is_thought:
			for i in 0:
				var r := 14.0 - float(i) * 2.4
				var c := Panel.new()
				_place(c, Rect2(tail_x - r - float(side) * float(i) * 22.0,
					bubble_y - 34.0 - float(i) * 52.0, r * 2, r * 2))
				var csb := StyleBoxFlat.new()
				csb.bg_color = Color(0.99, 0.96, 0.88, 0.97)
				csb.border_color = Color(0.45, 0.30, 0.10)
				csb.set_border_width_all(2)
				csb.set_corner_radius_all(int(r))
				c.add_theme_stylebox_override("panel", csb)
				c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ui_layer.add_child(c)
		else:
			var tail := Polygon2D.new()
			tail.polygon = PackedVector2Array([
				Vector2(-20, 0), Vector2(20, 0),
				Vector2(float(side) * 26.0, 34)])
			tail.color = Color(0.99, 0.96, 0.88, 0.97)
			tail.position = Vector2(tail_x,
				bubble_y + bubble_h - 4.0 + ui_anchor_shift_y)
			ui_layer.add_child(tail)
		# Chip nama pembicara di tepi atas bubble.
		var disp: String = {"Penjaga Gerbang": "Penjaga",
			"Kakak": "Kakak Heri"}.get(speaker, speaker)
		if is_thought:
			disp = "💭 " + disp + " (pikiran)"
		# Lebar chip diukur font serif nyata, batas 440: label
		# "TV warung — pidato Sang Penguasa" sebelumnya terpotong
		# di batas lama 300px (QC v0.13.33).
		var chip_font: Font = font_serif if _medieval_font_ok(disp, 20) else font
		var chip_w := clampf(chip_font.get_string_size(disp,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 44.0, 110.0, 440.0)
		var chip_x := bubble_x + 18.0 if side < 0 \
			else bubble_x + bubble_w - 18.0 - chip_w
		var chip := pill_label(disp,
			Rect2(chip_x, bubble_y - 18.0, chip_w, 38), 20,
			Color(1.0, 0.82, 0.30))
		chip.autowrap_mode = TextServer.AUTOWRAP_OFF
		chip.clip_text = true
	var bubble_lbl := label(text, Vector2(bubble_x + pad,
		bubble_y + pad + (16.0 if not is_caption else 0.0)),
		Vector2(text_w, text_h + 20.0), 27,
		C_CREAM if is_caption else C_INK,
		HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	bubble_lbl.name = "intro_bubble_text"
	_readable_text(bubble_lbl,
		Color(0.96, 0.92, 0.82) if is_caption else Color(0.34, 0.23, 0.14))
	# --- footer: indikator panel + Lewati/Lanjut ---
	if not is_choice:
		label("▼", Vector2(252, footer_y + 14), Vector2(34, 36), 22,
			Color(1.0, 0.82, 0.30))
	var ind := label("Panel %d/%d" % [mini(intro_panel + 1,
			panels.size()), panels.size()]
			+ (" • Ulang" if intro_replay else ""),
		Vector2(60, footer_y + 12), Vector2(190, 40), 21,
		Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	ind.autowrap_mode = TextServer.AUTOWRAP_OFF
	ind.clip_text = true
	if is_choice:
		# Opsi = kartu tombol terpisah bertumpuk di atas bubble.
		var card_h: Array = []
		var total_h := 0.0
		for i in 2:
			var oh := ceilf(font.get_multiline_string_size(
				INTRO_CHOICES[i], HORIZONTAL_ALIGNMENT_LEFT,
				648.0 - 104.0, 26).y)
			var ch := maxf(72.0, oh + 30.0)
			card_h.append(ch)
			total_h += ch
		var card_y := bubble_y - 18.0 - total_h - 14.0
		for i in 2:
			var opt := i
			var ob := button(INTRO_CHOICES[i],
				Rect2(36, card_y, 648, card_h[i]),
				func() -> void: _intro_pick_choice(opt),
				Color(0.16, 0.10, 0.28, 0.96) if i == 0 \
					else Color(0.05, 0.20, 0.22, 0.96),
				26, false, false, true)
			ob.alignment = HORIZONTAL_ALIGNMENT_LEFT
			ob.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ob.clip_text = true
			for st in ["normal", "hover", "pressed", "disabled"]:
				var sb: StyleBox = ob.get_theme_stylebox(st).duplicate()
				sb.content_margin_right = 70.0
				ob.add_theme_stylebox_override(st, sb)
			label("›", Vector2(36 + 648 - 56,
				card_y + card_h[i] / 2.0 - 34),
				Vector2(40, 68), 62, Color(1.0, 0.82, 0.30))
			card_y += card_h[i] + 14.0
		button("Lewati", Rect2(516, footer_y, 132, 52), _intro_skip,
			Color(0.30, 0.27, 0.34), 23)
	elif intro_showing_summary:
		button("Lanjut ▶", Rect2(492, footer_y, 156, 52),
			_intro_finish_segment, C_PURPLE, 25)
	else:
		button("Lewati", Rect2(372, footer_y, 132, 52), _intro_skip,
			Color(0.30, 0.27, 0.34), 23)
		button("Lanjut ▶", Rect2(516, footer_y, 132, 52), _intro_advance, C_PURPLE, 24)
	_anchor_end()


func _show_dark_intro_panel(seg: Dictionary) -> void:
	# Screen gelap T1: teks krem di tengah, tanpa CG/bust/bubble.
	# Tap/Lanjut lanjut, Lewati -> ringkasan satu baris (summary).
	var panels: Array = seg["panels"]
	var text := _intro_text(str(seg["summary"])) if intro_showing_summary \
		else _intro_text(str(panels[mini(intro_panel, panels.size() - 1)][1]))
	_anchor_begin(anchor_top_shift())
	button("✕ Menu", Rect2(548, 36, 136, 54), func() -> void:
		intro_replay = false
		show_menu(), Color(0.16, 0.13, 0.20, 0.92), 24)
	pill_label(_intro_text(str(seg["label"])), Rect2(36, 36, 500, 54), 21,
		C_CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	_anchor_end()
	var tap := Button.new()
	_place(tap, Rect2(0, 110, W, 1040))
	tap.mouse_filter = Control.MOUSE_FILTER_STOP
	for st in ["normal", "hover", "pressed", "focus"]:
		var tsb := StyleBoxFlat.new()
		tsb.bg_color = Color(0, 0, 0, 0)
		tap.add_theme_stylebox_override(st, tsb)
	tap.pressed.connect(_intro_advance)
	ui_layer.add_child(tap)
	var dark_lbl := label(text, Vector2(64, 320), Vector2(592, 500), 30,
		C_CREAM, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	dark_lbl.name = "dark_transition_text"
	_readable_text(dark_lbl, Color(0.96, 0.92, 0.82))
	_anchor_begin(anchor_bottom_shift())
	var ind := label("Panel %d/%d" % [mini(intro_panel + 1, panels.size()),
			panels.size()] + (" • Ulang" if intro_replay else ""),
		Vector2(60, 1194), Vector2(190, 40), 21,
		Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_LEFT)
	ind.autowrap_mode = TextServer.AUTOWRAP_OFF
	ind.clip_text = true
	if intro_showing_summary:
		button("Lanjut ▶", Rect2(492, 1182, 156, 52),
			_intro_finish_segment, C_PURPLE, 25)
	else:
		button("Lewati", Rect2(372, 1182, 132, 52), _intro_skip,
			Color(0.30, 0.27, 0.34), 23)
		button("Lanjut ▶", Rect2(516, 1182, 132, 52), _intro_advance,
			C_PURPLE, 24)
	_anchor_end()


func _intro_advance() -> void:
	if screen != "intro":
		return
	if intro_showing_summary:
		_intro_finish_segment()
		return
	var panels: Array = INTRO_SEGMENTS[intro_segment]["panels"]
	if str(panels[intro_panel][3]) == "choice":
		return  # wajib pilih opsi (atau Lewati)
	intro_panel += 1
	if intro_panel >= panels.size():
		_intro_finish_segment()
	else:
		_show_intro_panel()


func _intro_skip() -> void:
	# Skip chapter: ringkasan satu baris dulu, lalu lanjut flow.
	if intro_showing_summary:
		return
	intro_showing_summary = true
	_show_intro_panel()


func _intro_pick_choice(opt: int) -> void:
	if not intro_replay:
		data["intro_choice"] = "a" if opt == 0 else "b"
		save_game()
	intro_panel += 1
	_show_intro_panel()


func _intro_finish_segment() -> void:
	intro_showing_summary = false
	if intro_replay:
		var idx := INTRO_REPLAY.find(intro_segment)
		if idx >= 0 and idx + 1 < INTRO_REPLAY.size():
			show_intro(str(INTRO_REPLAY[idx + 1]))
		else:
			intro_replay = false
			show_menu()
		return
	var pos := INTRO_FLOW.find(intro_segment)
	if pos >= 0:
		data["intro_progress"] = pos + 1
	# isekai_gate -> T1 malam pertama -> stage4 antar roti ke rumah
	# ujung desa keesokan pagi (v0.13.36; gate9 lama dibuang).
	save_game()
	_intro_resume()


# --------------------------------------------------------------------- story

const STORY := {
	"shot": [
		"Order terakhir hari itu selesai. Malamnya Heri sudah di kamar, kaos dan kolor, siap tidur. Di luar jendela kota pelan-pelan sepi.",
		"Titik merah kecil muncul di dinding kamar... bergerak pelan, bergetar, lalu berhenti di jidatnya.\n\nHeri menyipit ke arah jendela. Silau apa ini?",
		"DOR!",
		"Burung-burung beterbangan dari atap. Kamar jadi gelap, suara kota terdengar makin jauh...",
		"Lalu gelap berubah jadi cahaya asing yang hangat.",
	],
	"isekai": [
		"Heri terbangun di padang rumput. Langitnya punya dua bulan. Motornya tidak ada. HP-nya tidak ada.",
		"Sebuah papan status melayang di depannya. Heri membacanya dua kali, berharap salah baca.",
		"\"Lv.0? Serius? Di dunia nyata aku kurir berpengalaman...\"\n\nTapi di dunia ini, dia mulai lagi dari nol.",
		"Di kejauhan ada asap dapur. Desa terdekat — dan dia cuma pakai kolor.\n\nPerjalanan porter Lv.0 dimulai.",
	],
	# Keputusan Guren 2026-12-28: boss Stage 20 = mimic peniru
	# Raja Iblis (bukan clone), tanpa portal gunung; ending
	# pengganti masih OPEN. Label boss tetap "Raja Iblis"
	# sampai reveal halaman ke-2 ini.
	"ending": [
		"Party hero menahan pasukan iblis di gerbang suplai. Heri mengantar segel menembus serangan sosok di singgasana — lalu wujudnya bergetar, tanduknya tidak sama panjang.",
		"Sosok itu runtuh jadi asap segel — bukan daging. Party hero sadar: itu mimic yang meniru rupa Raja Iblis. Yang asli diduga masih di Benua Kelam; empat jenderal penyakit sosial adalah mantan pejabat Savitania-Batuvara yang bermutasi mana pekat.",
		"Desa-desa bernapas lagi — untuk sekarang. Tapi mana di udara tetap menipis dan kebun Savit tetap meluas. Order berikutnya sudah menunggu: menyeberang ke kepulauan.",
		"Dari kurir motor di gang sempit, tertembak lewat jendela kamarnya di malam yang biasa saja, bangun sebagai porter Lv.0...\n\n...sampai mengantar segel menembus istana mimic.",
		"TAMAT — terima kasih sudah mengantar bersama Heri!\n\nBenua Kelam masih menunggu di cakrawala. Stage 21 kepulauan, mode bebas, dan Order Harian terbuka.",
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
		# burung beterbangan dari atap; tubuh tidak ditampilkan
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
		fade_rect.position = -view_offset
		fade_rect.size = view_size
		fade_rect.color = Color(1, 0.98, 0.92, 0.0)
		fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_layer.add_child(fade_rect)
	elif story_id == "ending":
		idle_rigs.append(make_rig("heri_porter", Vector2(250, 430), 0.98, true))
		# Reveal mimic: halaman 0 sosok "Raja Iblis", halaman
		# reveal (step>=1) tinggal asap segel yang menyusut.
		if story_step == 0:
			idle_rigs.append(make_rig("demon_king",
				Vector2(492, 452), 0.46))
		elif textures_ending.has("seal_smoke"):
			var smoke := Sprite2D.new()
			smoke.texture = textures_ending["seal_smoke"]
			smoke.position = Vector2(492, 520)
			var smk_s := 380.0 / float(smoke.texture.get_width())
			smoke.scale = Vector2(smk_s, smk_s * 0.72)
			sprite_layer.add_child(smoke)
	elif story_id == "isekai":
		idle_rigs.append(make_rig("heri_porter", Vector2(360, 438), 1.0, true))
	else:
		# shot langkah 0-1: Heri berhenti, merpati di kabel.
		# Pose berhenti = profil samping (bukan back gameplay):
		# laser menyapu paket->punggung->jidat profil, staging
		# v0.11.0 dipertahankan persis. Pose diterapkan seketika
		# agar frame pertama tidak menampilkan back.
		idle_rigs.append(make_rig("heri_motor", Vector2(360, 468), 1.08))
		pose_rig(idle_rigs[idle_rigs.size() - 1], "idle", 0.0)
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
	if story_id == "ending":
		# Teks ending dari locale (ID/EN); STORY tetap fallback ID.
		story_text = L("story.ending.line%d" % (story_step + 1))
	var est_lines := 0
	for seg in story_text.split("\n"):
		est_lines += maxi(1, int(ceil(float(seg.length()) / 33.0)))
	var panel_h := clampf(float(est_lines) * 40.0 + 62.0, 164.0, 292.0)
	var panel_y := 1078.0 - panel_h
	panel(Rect2(52, panel_y, 616, panel_h), Color(0.08, 0.07, 0.1, 0.9))
	label(story_text, Vector2(88, panel_y + 28), Vector2(544, panel_h - 56),
		28, C_CREAM)
	var last := story_step >= pages.size() - 1
	story_button = button(L("common.done") if last else L("common.continue"),
		Rect2(210, 1130, 300, 80),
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
		# Intro v0.12: panel pembuka isekai Ch.1 menggantikan story
		# isekai lama (papan status Lv.0 tetap di panelnya); jalur
		# lama dipertahankan bila intro tidak sedang di langkah ini.
		if not intro_done() and intro_flow_step(intro_progress()) == "shot":
			data["intro_progress"] = intro_progress() + 1
			save_game()
			show_intro("isekai_open")
		else:
			start_story("isekai")
	elif story_id == "isekai":
		start_stage(4)
	else:
		show_menu()


# --------------------------------------------------------------------- input

func _over_skill_button(viewport_pos: Vector2) -> bool:
	for key in skill_buttons.keys():
		var b: Button = skill_buttons[key]
		if b.visible and b.get_global_rect().has_point(viewport_pos):
			return true
	return false


func _input(event: InputEvent) -> void:
	# Swipe passthrough poin 6: deteksi drag SEBELUM GUI agar swipe
	# pindah lajur yang mulai di atas tombol skill (jempol kanan)
	# tetap menggerakkan Heri dan tidak memicu skill saat lepas.
	# Ketuk murni tanpa drag tetap memicu skill (press tidak ditahan).
	if screen == "village":
		var vp := Vector2.ZERO
		var vok := false
		if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
			vp = (event as InputEventScreenTouch).position; vok = true
		elif event is InputEventScreenDrag:
			vp = (event as InputEventScreenDrag).position; vok = true
		elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			vp = (event as InputEventMouseButton).position; vok = true
		elif event is InputEventMouseMotion and ((event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT):
			vp = (event as InputEventMouseMotion).position; vok = true
		if vok:
			var dp := vp - view_offset
			if dp.y > 150.0 and dp.y < 1040.0:
				village_target = Vector2(clampf(dp.x, 60, 660), clampf(dp.y, 420, 1020))
				village_pending = ""
		return
	if screen == "how":
		# Geser horizontal = ganti kartu Cara Main.
		if event is InputEventScreenTouch:
			var ht := event as InputEventScreenTouch
			if ht.pressed:
				swipe_start = ht.position - view_offset
				swipe_active = true
			elif swipe_active:
				var hdx := (ht.position - view_offset).x - swipe_start.x
				swipe_active = false
				if absf(hdx) > 70.0:
					show_how(how_page + (-1 if hdx > 0 else 1))
		elif event is InputEventMouseButton:
			var hm := event as InputEventMouseButton
			if hm.button_index == MOUSE_BUTTON_LEFT:
				if hm.pressed:
					swipe_start = hm.position - view_offset
					swipe_active = true
				elif swipe_active:
					var hdx2 := (hm.position - view_offset).x - swipe_start.x
					swipe_active = false
					if absf(hdx2) > 70.0:
						show_how(how_page + (-1 if hdx2 > 0 else 1))
		return
	if screen != "game" or paused or finished:
		return
	var pos := Vector2.ZERO
	var pressed := false
	var released := false
	var dragging := false
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		pos = t.position
		pressed = t.pressed
		released = not t.pressed
	elif event is InputEventScreenDrag:
		pos = (event as InputEventScreenDrag).position
		dragging = true
	elif event is InputEventMouseButton:
		var m := event as InputEventMouseButton
		if m.button_index != MOUSE_BUTTON_LEFT:
			return
		pos = m.position
		pressed = m.pressed
		released = not m.pressed
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if not (mm.button_mask & MOUSE_BUTTON_MASK_LEFT):
			return
		pos = mm.position
		dragging = true
	else:
		return
	var design_pos := pos - view_offset
	if pressed:
		swipe_start = design_pos
		swipe_active = true
		swipe_moved = false
		swipe_from_skill = _over_skill_button(pos)
	elif dragging and swipe_active:
		var ddx := design_pos.x - swipe_start.x
		if control_allows("swipe") and absf(ddx) > swipe_threshold():
			move_lane(1 if ddx > 0 else -1)
			swipe_start = design_pos
			swipe_moved = true
			if swipe_from_skill:
				suppress_skill_until = time_alive + 0.6
				for key in skill_buttons.keys():
					(skill_buttons[key] as Button).release_focus()
			get_viewport().set_input_as_handled()
	elif released:
		if swipe_from_skill and swipe_moved:
			# Batalkan tekan tombol: GUI tidak melihat release ini.
			suppress_skill_until = time_alive + 0.6
			get_viewport().set_input_as_handled()
			swipe_active = false
			swipe_from_skill = false
		elif swipe_from_skill:
			# Ketuk skill murni: reset state, release diteruskan ke GUI.
			swipe_active = false
			swipe_from_skill = false


func _unhandled_input(event: InputEvent) -> void:
	# Posisi event = viewport logis; kurangi view_offset agar zona
	# tap (y<880, fraksi W) tetap koordinat desain 720x1280.
	if screen != "game" or paused or finished:
		return
	if event is InputEventScreenDrag and swipe_active:
		var drag := event as InputEventScreenDrag
		var ddx := (drag.position - view_offset).x - swipe_start.x
		if control_allows("swipe") and absf(ddx) > swipe_threshold():
			move_lane(1 if ddx > 0 else -1)
			swipe_start = (drag.position - view_offset)
			swipe_moved = true
	elif event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			swipe_start = (t.position - view_offset)
			swipe_active = true
			swipe_moved = false
		elif swipe_active:
			swipe_active = false
			var dx := (t.position - view_offset).x - swipe_start.x
			if swipe_moved:
				pass
			elif control_allows("swipe") and absf(dx) > swipe_threshold():
				move_lane(1 if dx > 0 else -1)
			elif control_allows("tap") and (t.position - view_offset).y < 880.0:
				if (t.position - view_offset).x < W * 0.4:
					move_lane(-1)
				elif (t.position - view_offset).x > W * 0.6:
					move_lane(1)
	elif event is InputEventMouseMotion and swipe_active and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var mm := event as InputEventMouseMotion
		var mdx := (mm.position - view_offset).x - swipe_start.x
		if control_allows("swipe") and absf(mdx) > swipe_threshold():
			move_lane(1 if mdx > 0 else -1)
			swipe_start = (mm.position - view_offset)
			swipe_moved = true
	elif event is InputEventMouseButton:
		var m := event as InputEventMouseButton
		if m.button_index == MOUSE_BUTTON_LEFT:
			if m.pressed:
				swipe_start = (m.position - view_offset)
				swipe_active = true
				swipe_moved = false
			elif swipe_active:
				swipe_active = false
				var dx := (m.position - view_offset).x - swipe_start.x
				if swipe_moved:
					pass
				elif control_allows("swipe") and absf(dx) > swipe_threshold():
					move_lane(1 if dx > 0 else -1)
				elif control_allows("tap") and (m.position - view_offset).y < 880.0:
					if (m.position - view_offset).x < W * 0.4:
						move_lane(-1)
					elif (m.position - view_offset).x > W * 0.6:
						move_lane(1)


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k := (event as InputEventKey).keycode
	if screen == "game" and not dialog_lines.is_empty():
		return  # dialog modal: tombol lajur/skill/pause tidak tembus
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
		draw_set_transform(Vector2(rect.end.x, rect.position.y) + view_offset, 0.0,
			Vector2(-1, 1))
		draw_texture_rect(tex, Rect2(Vector2.ZERO, rect.size), false, modulate)
		draw_set_transform(view_offset, 0.0, Vector2.ONE)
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
	while y < H + view_offset.y:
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
		draw_rect(Rect2(-view_offset.x, lerpf(y0, y1, t), view_size.x,
			(y1 - y0) / 48.0),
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
	while y < H + view_offset.y:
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
	var ray_dx := 330.0 * view_size.y / H
	for spec in [[-80.0, 150.0, 0.10], [60.0, 90.0, 0.07],
			[210.0, 60.0, 0.05]]:
		var x0: float = spec[0]
		var wdt: float = spec[1]
		draw_colored_polygon(PackedVector2Array([
			Vector2(x0, -view_offset.y), Vector2(x0 + wdt, -view_offset.y),
			Vector2(x0 + wdt + ray_dx, H + view_offset.y),
			Vector2(x0 + ray_dx, H + view_offset.y)]),
			Color(color, float(spec[2])))


func _draw_particles(world: String) -> void:
	# Kunang-kunang (isekai) / daun-daun emas (real) / bara (boss):
	# 24 titik deterministik melayang, jumlah terbatas, mati ikut mute.
	if not particles_on or int(cfg().get("quality", 1)) == 0:
		return
	var col := Color(1.0, 0.85, 0.40) if world != "boss" \
		else Color(1.0, 0.55, 0.25)
	for i in (12 if int(cfg().get("quality", 1)) == 1 else 24):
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
	draw_rect(Rect2(-view_offset.x, -view_offset.y, view_size.x, 70),
		Color(0.25, 0.12, 0.05, 0.16))
	draw_rect(Rect2(-view_offset.x, H + view_offset.y - 90, view_size.x, 90),
		Color(0.10, 0.06, 0.10, 0.22))
	draw_rect(Rect2(-view_offset.x, -view_offset.y, 36, view_size.y),
		Color(0.08, 0.05, 0.08, 0.16))
	draw_rect(Rect2(W + view_offset.x - 36, -view_offset.y, 36, view_size.y),
		Color(0.08, 0.05, 0.08, 0.16))


func _draw_menu_bg(modulate: Color = Color.WHITE) -> bool:
	# Cover-crop (v0.13.3), bukan stretch: draw_texture_rect ke
	# _full_rect mendistorsi +22..31% vertikal di rasio 19,5:9..21:9.
	var tex: Texture2D = textures_v8.get("menu_bg",
		textures_v6.get("menu_bg", null))
	if tex == null:
		return false
	_draw_cover(tex, _full_rect(), modulate)
	return true


func _draw_map_bg() -> bool:
	if _v8tex("isekai_far") != null:
		# Peta premium: kota tujuan berkabut di atas, rumput emas bawah.
		# Cover-crop ke pita atas agar tidak stretch vertikal.
		_draw_cover(_v8tex("isekai_far"),
			Rect2(-view_offset.x, -view_offset.y,
				view_size.x, 430.0 + view_offset.y),
			Color(0.92, 0.92, 0.95))
		if _v8tex("isekai_grass_tile") != null:
			var gy := 400.0
			while gy < H + view_offset.y:
				var gx := -256.0
				while gx < W + view_offset.x:
					_draw_v8("isekai_grass_tile", Rect2(gx, gy, 256, 256),
						Color(0.88, 0.92, 0.82))
					gx += 256.0
				gy += 256.0
		_gradient_band(360.0, 520.0, 0.0, 0.28)
		_gradient_band(1020.0, H + view_offset.y, 0.0, 0.30)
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
		draw_rect(Rect2(-view_offset.x,
			-view_offset.y + t * (450.0 + view_offset.y), view_size.x,
			(450.0 + view_offset.y) / 24.0 + 1.0),
			Color(0.36, 0.62, 0.92).lerp(Color(0.74, 0.92, 0.98), t))
	# matahari ber-glow + awan lembut (jauh dari judul agar tidak
	# menabrak teks putih)
	draw_circle(Vector2(648, 76), 44, Color(1, 0.90, 0.62, 0.32))
	draw_circle(Vector2(648, 76), 30, Color(1, 0.94, 0.72, 0.92))
	_cloud(Vector2(64, 238), 0.50, Color(1, 1, 1, 0.50))
	_cloud(Vector2(656, 330), 0.42, Color(1, 1, 1, 0.45))
	# Gunung+kastil jauh terang di belakang daftar stage (bukan gameplay).
	_draw_v6("isekai_far", Rect2(0, 108, W, 377), Color(1.02, 1.02, 1.04, 0.98))
	_draw_v6_tile_area("isekai_grass_tile",
		Rect2(-view_offset.x, 452, view_size.x, H + view_offset.y - 452), 256.0,
		Color(0.96, 1.04, 0.90))
	# bayangan horizon lembut di sambungan gunung->rumput
	for i in 16:
		var t2 := float(i) / 16.0
		draw_rect(Rect2(-view_offset.x, 452 + t2 * 64, view_size.x, 5),
			Color(0.16, 0.30, 0.16, 0.22 * (1.0 - t2)))
	# vignette bawah sangat ringan agar panel Berikutnya tetap menonjol
	_gradient_band(1020.0, H + view_offset.y, 0.0, 0.16)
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
	for i in range(-2, 9):
		# Prop diam di dunia: layar bergerak turun secepat scroll jalan
		# (sama arah tile jalan), bukan naik melawan scroll.
		var idx := base - i
		var seg_top := float(i - 1) * seg + frac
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
						draw_set_transform(Vector2(cx, seg_top + seg / 2.0) + view_offset,
							PI / 2.0, Vector2.ONE * fscale)
						draw_texture(fence, -Vector2(fence.get_size()) / 2.0,
							Color(0.97, 0.97, 0.97))
						draw_set_transform(view_offset, 0.0, Vector2.ONE)
					else:
						_draw_prop("isekai_bush", cx, base_y, 92.0, flip)
				elif roll < 0.82:
					_draw_prop("isekai_mushroom", cx, base_y, 86.0, flip)
				elif roll < 0.90:
					_draw_prop("isekai_well", cx, base_y, 110.0, flip)
				else:
					_draw_prop("isekai_bush", cx, base_y, 92.0, flip)


func _draw_isekai_lane_marks(scroll_px: float) -> void:
	# Feedback Amani poin 2 (v0.13.1): segmen 7px alpha 0,55 (pulse
	# sempit 0,85-1,0 agar tidak berkedip hilang) + underlay gelap
	# 11px kontras dua arah di tanah cokelat + rune 16x9 alpha 0,50
	# + garis tepi dalam x92/x628 alpha 0,35 mendefinisikan batas
	# luar lajur 1 & 3. Tetap putus-putus, bukan pagar (QC v0.9).
	var pulse := 0.925 + 0.075 * sin(time_alive * 3.0)
	var mark_col := Color(1.0, 0.86, 0.46, LANE_MARK_ALPHA * pulse)
	var under_col := Color(0.25, 0.16, 0.08, 0.35)
	for lx in [270.0, 450.0]:
		var y := fmod(scroll_px, 140.0) - 140.0
		while y < H + view_offset.y:
			draw_rect(Rect2(lx - 5.5, y, 11, 84), under_col)
			draw_rect(Rect2(lx - LANE_MARK_W / 2.0, y, LANE_MARK_W, 84),
				mark_col)
			y += 140.0
		var ry := fmod(scroll_px, 240.0) - 240.0
		while ry < H + view_offset.y:
			_ellipse(Vector2(lx, ry + 105.0), Vector2(16, 9),
				Color(1.0, 0.84, 0.44, 0.50 * pulse))
			ry += 240.0
	for ex in [92.0, 628.0]:
		var ey := fmod(scroll_px, 140.0) - 140.0
		while ey < H + view_offset.y:
			draw_rect(Rect2(ex - 5.0, ey, 10, 84), under_col)
			draw_rect(Rect2(ex - 3.0, ey, 6, 84),
				Color(1.0, 0.86, 0.46, LANE_EDGE_ALPHA * pulse))
			ey += 140.0


func _theme_tex(file_name: String) -> Texture2D:
	# Aset dekorasi tema aktif dari metadata (assets.overrides/decorations).
	for path in MetaData.decoration_paths():
		if str(path).ends_with("/" + file_name):
			if not theme_textures.has(path):
				theme_textures[path] = load(path)
			return theme_textures[path]
	return null


func _draw_theme_decor() -> void:
	# Tema berpengaruh tampilan: palet tombol (menu/settings) +
	# dekorasi PNG tema. Medieval tanpa dekorasi PNG -> no-op jujur.
	if MetaData.theme_id() != "natal":
		return
	var lampu := _theme_tex("untaian_lampu.png")
	if lampu:
		draw_texture_rect(lampu, Rect2(60, -view_offset.y, 600, 150), false)
	var salju := _theme_tex("salju_tepi.png")
	if salju:
		draw_texture_rect(salju, Rect2(0, H + view_offset.y - 96, W, 96), false)
	var pohon := _theme_tex("pohon_natal.png")
	if pohon:
		draw_texture_rect(pohon, Rect2(8, H - 300, 150, 300), false)
	var topi := _theme_tex("topi_santa.png")
	if topi:
		draw_texture_rect(topi, Rect2(560, 36, 120, 120), false)

func _draw() -> void:
	# Semua koordinat gambar di bawah = area desain 720x1280;
	# transform ini memusatkannya di viewport nyata (expand).
	# Background yang harus menutup strip ekstra memakai _full_rect()
	# / batas -view_offset..H+view_offset.y. Reset transform di
	# helper gambar harus kembali ke view_offset, BUKAN Vector2.ZERO.
	draw_set_transform(view_offset, 0, Vector2.ONE)
	var world := "real"
	if screen == "game" or screen == "result":
		world = str(stage.get("world", "real"))
	elif screen == "story":
		world = "boss" if story_id == "ending" else ("isekai" if story_id == "isekai" else "real")
	elif bool(data.get("isekai_started", false)):
		world = "isekai"
	if screen == "intro":
		_draw_intro_bg()
		return
	if screen == "story" and story_id == "shot" and story_step == 2:
		draw_rect(_full_rect(), Color(0.02, 0.02, 0.04))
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
		draw_rect(_full_rect(), Color(0.05, 0.04, 0.09, 0.45))
		_draw_corak("tile_damask_ungu", 0.20)
		return
	if screen == "guild" and texture_guild:
		draw_rect(_full_rect(), Color(0.13, 0.08, 0.20))
		draw_texture_rect(texture_guild, Rect2(0, 0, W, H), false)
		return
	if screen in ["menu", "profile"] and _draw_menu_bg():
		_draw_theme_decor()
		_draw_corak("tile_damask_teal", 0.13)
		_gradient_band(-view_offset.y, 270.0, 0.38, 0.0)
		_gradient_band(930.0, H + view_offset.y, 0.0, 0.30)
		_draw_god_rays()
		_draw_particles("isekai")
		_soft_shadow(Vector2(360, 572), 80.0, 1.2)
		return
	if screen == "map" and _draw_map_bg():
		_draw_corak("tile_perkamen_watermark", 0.16)
		return
	if screen in ["how", "shop", "tree", "settings"] and _draw_menu_bg(Color(0.55, 0.55, 0.62)):
		draw_rect(_full_rect(), Color(0.06, 0.08, 0.12, 0.30))
		_draw_theme_decor()
		_draw_corak("tile_damask_teal", 0.22)
		return
	if screen == "result" and world != "boss" \
			and _draw_menu_bg(Color(0.62, 0.62, 0.68)):
		draw_rect(_full_rect(), Color(0.06, 0.08, 0.12, 0.25))
		_draw_corak("tile_tapestry_amber", 0.16)
		return
	if screen == "story" and story_id == "isekai" \
			and _draw_menu_bg(Color(0.92, 0.92, 0.95)):
		draw_rect(_full_rect(), Color(0.06, 0.08, 0.12, 0.10))
		# bayangan kontak Heri (panel status: kiri; langkah lain: tengah)
		if story_step == 1:
			_soft_shadow(Vector2(150, 652), 64.0, 2.1)
		else:
			_soft_shadow(Vector2(360, 604), 80.0, 1.5)
		return
	if screen == "village":
		draw_rect(_full_rect(), Color(0.55, 0.72, 0.45))
		if _v8tex("isekai_grass_tile") != null:
			var gy2 := 120.0
			while gy2 < H:
				var gx2 := 0.0
				while gx2 < W:
					_draw_v8("isekai_grass_tile", Rect2(gx2, gy2, 256, 256), Color(0.9, 0.95, 0.85))
					gx2 += 256.0
				gy2 += 256.0
		if _v8tex("isekai_path_tile") != null:
			var py2 := 140.0
			while py2 < H:
				_draw_v8("isekai_path_tile", Rect2(288, py2, 144, 256), Color(1, 1, 1, 0.95))
				py2 += 256.0
		for hx in [40.0, 500.0]:
			draw_rect(Rect2(hx, 300, 180, 170), Color(0.94, 0.86, 0.70))
			draw_colored_polygon(PackedVector2Array([Vector2(hx - 14, 302),
				Vector2(hx + 90, 216), Vector2(hx + 194, 302)]), Color(0.62, 0.36, 0.24))
			draw_rect(Rect2(hx + 66, 380, 48, 90), Color(0.42, 0.30, 0.18))
			draw_rect(Rect2(hx + 18, 340, 36, 36), Color(1.0, 0.85, 0.45))
			draw_rect(Rect2(hx + 126, 340, 36, 36), Color(1.0, 0.85, 0.45))
		draw_rect(Rect2(292, 210, 16, 260), Color(0.42, 0.30, 0.18))
		draw_rect(Rect2(412, 210, 16, 260), Color(0.42, 0.30, 0.18))
		draw_rect(Rect2(284, 192, 152, 24), Color(0.55, 0.40, 0.24))
		draw_rect(Rect2(284, 216, 152, 10), Color(0.62, 0.36, 0.24))
		for mp in [Vector2(190, 700), Vector2(500, 800)]:
			draw_circle(mp, 16, Color(1.0, 0.85, 0.30, 0.9))
			draw_circle(mp, 9, Color(1.0, 0.55, 0.20, 0.95))
		for npc_pos in [Vector2(170, 620), Vector2(250, 660), Vector2(455, 470)]:
			draw_set_transform(npc_pos + view_offset, 0, Vector2(1, 0.3))
			draw_circle(Vector2.ZERO, 42, Color(0, 0, 0, 0.25))
			draw_set_transform(view_offset, 0, Vector2.ONE)
		draw_line(Vector2(292, 300), Vector2(120, 300), Color(0.50, 0.38, 0.22), 8)
		draw_line(Vector2(428, 300), Vector2(600, 300), Color(0.50, 0.38, 0.22), 8)
		if village_heri and is_instance_valid(village_heri):
			draw_set_transform(village_heri.position, 0, Vector2(1, 0.3))
			draw_circle(Vector2.ZERO, 26, Color(0, 0, 0, 0.28))
			draw_set_transform(view_offset, 0, Vector2.ONE)
		for tp in [Vector2(70, 760), Vector2(650, 800), Vector2(90, 940), Vector2(640, 960)]:
			draw_rect(Rect2(tp.x - 6, tp.y, 12, 44), Color(0.42, 0.30, 0.18))
			draw_circle(tp + Vector2(0, -26), 40, Color(0.24, 0.48, 0.26))
			draw_circle(tp + Vector2(-24, -6), 28, Color(0.30, 0.55, 0.30))
			draw_circle(tp + Vector2(24, -6), 28, Color(0.34, 0.60, 0.32))
		return
	if _is_sea() and screen == "game":
		pass  # laut penuh digambar _draw_sea di _draw_road
	else:
		match world:
			"real":
				_draw_real_bg()
			"isekai":
				_draw_isekai_bg()
			"boss":
				_draw_boss_bg()
	if screen == "game":
		_draw_road(world)
		if hint_visible() and not paused:
			var ha := clampf(hint_timer / 0.6, 0.0, 1.0) * 0.42 \
				* (0.75 + 0.25 * sin(time_alive * 5.0))
			for dir in [-1, 1]:
				var cx: float = 360.0 + float(dir) * 235.0
				var cy := PLAYER_Y - 40.0
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx + float(dir) * 44, cy), Vector2(cx - float(dir) * 30, cy - 52),
					Vector2(cx - float(dir) * 30, cy + 52)]),
					Color(1, 0.92, 0.65, ha))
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
				draw_set_transform(bc2 + view_offset, 0, Vector2(1, 0.36))
				draw_arc(Vector2.ZERO, 80.0, 0, TAU, 40,
						Color(1.0, 0.45, 0.15, 0.55 + bt * 0.4), 5.0)
				draw_set_transform(view_offset, 0, Vector2.ONE)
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
			draw_set_transform(rc + view_offset, 0, Vector2(1, 0.36))
			draw_arc(Vector2.ZERO, 84.0, 0, TAU, 40,
				Color(1.0, 0.45, 0.15, 0.55 + rt * 0.4), 5.0)
			draw_set_transform(view_offset, 0, Vector2.ONE)
		if world == "boss":
			# telegraph sapuan (strip lajur) + meteor (lingkaran membesar)
			for a in boss_attacks:
				var at := clampf(float(a["t"]) / float(a["tele"]), 0.0, 1.0)
				var active := float(a["t"]) >= float(a["tele"])
				for l in a["lanes"]:
					var lx2: float = LANES[int(l)]
					if str(a["kind"]) == "sweep":
						draw_rect(Rect2(lx2 - 82, 560, 164, H + view_offset.y - 560),
							Color(1.0, 0.42, 0.12,
								0.42 if active else 0.10 + at * 0.20))
						draw_line(Vector2(lx2 - 82, 560),
							Vector2(lx2 - 82, H + view_offset.y),
							Color(1.0, 0.55, 0.15, 0.35 + at * 0.55), 4.0)
						draw_line(Vector2(lx2 + 82, 560),
							Vector2(lx2 + 82, H + view_offset.y),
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
						draw_set_transform(mc + view_offset, 0, Vector2(1, 0.36))
						draw_arc(Vector2.ZERO, 80.0, 0, TAU, 40,
							Color(1.0, 0.45, 0.15, 0.55 + at * 0.4), 5.0)
						draw_set_transform(view_offset, 0, Vector2.ONE)
						if active:
							draw_circle(Vector2(lx2, PLAYER_Y - 30.0),
								30.0, Color(1.0, 0.62, 0.18, 0.75))
			if boss_cutscene in ["seal", "strike"]:
				# percik bentrokan pasukan di latar tepi (bukan gameplay)
				for sx2 in [118.0, 602.0]:
					for i in 5:
						var sy := 680.0 + float(i) * 104.0 \
							+ sin(time_alive * 9.0 + float(i)) * 8.0
						draw_circle(Vector2(sx2, sy), 5.0,
							Color(1.0, 0.85, 0.40, 0.85))
			if boss_cutscene in ["seal", "strike", "reveal"]:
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
			if boss_cutscene == "reveal" and boss_cutscene_t >= 1.15:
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
			draw_rect(Rect2(-view_offset.x, -view_offset.y, view_size.x, 90),
				Color(0.25, 0.55, 1.0, va))
			draw_rect(Rect2(-view_offset.x, H + view_offset.y - 90,
				view_size.x, 90), Color(0.25, 0.55, 1.0, va))
			draw_rect(Rect2(-view_offset.x, -view_offset.y, 54, view_size.y),
				Color(0.25, 0.55, 1.0, va))
			draw_rect(Rect2(W + view_offset.x - 54, -view_offset.y, 54,
				view_size.y), Color(0.25, 0.55, 1.0, va))
		if str(stage.get("event", "")) == "rain":
			_draw_rain()
		if str(stage.get("event", "")) == "gate" and not midboss_active:
			var gx: float = LANES[gate_lane]
			var gh: float = (LANES[1] - LANES[0]) * 0.5
			draw_rect(Rect2(gx - gh, -view_offset.y, gh * 2.0, view_size.y),
				Color(0.3, 0.95, 0.45, 0.10))
			draw_line(Vector2(gx - gh, -view_offset.y), Vector2(gx - gh, H + view_offset.y),
				Color(0.55, 1.0, 0.65, 0.20), 3)
			draw_line(Vector2(minf(gx + gh, 606.0), -view_offset.y), Vector2(minf(gx + gh, 606.0), H + view_offset.y),
				Color(0.55, 1.0, 0.65, 0.20), 3)


func _soft_shadow(center: Vector2, radius: float, strength: float = 1.0) -> void:
	for layer in [[1.25, 0.10], [1.0, 0.16], [0.72, 0.20]]:
		draw_set_transform(center + view_offset, 0, Vector2(1, 0.32))
		draw_circle(Vector2.ZERO, radius * float(layer[0]),
			Color(0, 0, 0, minf(float(layer[1]) * strength, 0.62)))
		draw_set_transform(view_offset, 0, Vector2.ONE)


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
		draw_rect(Rect2(-view_offset.x,
			-view_offset.y + t * (430.0 + view_offset.y), view_size.x,
			(430.0 + view_offset.y) / 24.0 + 1.0),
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
		draw_rect(Rect2(x, 430 - bh, bw, bh + 850 + view_offset.y),
			Color(0.32, 0.30, 0.42, 0.55))
		draw_rect(Rect2(x + bw - 12, 430 - bh, 12, bh + 850 + view_offset.y),
			Color(0.24, 0.22, 0.34, 0.55))
	for i in 12:
		var t2 := float(i) / 12.0
		draw_rect(Rect2(-view_offset.x,
			430 + t2 * (H + view_offset.y - 430), view_size.x,
			(H + view_offset.y - 430) / 12.0 + 1),
			Color(0.46, 0.47, 0.42).lerp(Color(0.34, 0.35, 0.32), t2))


func _draw_isekai_bg() -> void:
	for i in 24:
		var t := float(i) / 24.0
		draw_rect(Rect2(-view_offset.x,
			-view_offset.y + t * (430.0 + view_offset.y), view_size.x,
			(430.0 + view_offset.y) / 24.0 + 1.0),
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
		draw_rect(Rect2(-view_offset.x,
			430 + t2 * (H + view_offset.y - 430), view_size.x,
			(H + view_offset.y - 430) / 12.0 + 1),
			Color(0.42, 0.66, 0.38).lerp(Color(0.30, 0.54, 0.30), t2))


func _draw_boss_bg() -> void:
	if _v8tex("boss_arena") != null:
		_draw_cover(_v8tex("boss_arena"), _full_rect(),
			Color(1.04, 0.96, 1.06))
		draw_circle(Vector2(360, 400), 250, Color(0.62, 0.25, 0.85, 0.12))
		var ring8 := _v6tex("boss_magic_ring")
		if ring8:
			var rs := 430.0 / float(ring8.get_width())
			draw_set_transform(Vector2(360, 880) + view_offset, time_alive * 0.12,
				Vector2.ONE * rs)
			draw_texture(ring8, -Vector2(ring8.get_size()) / 2.0,
				Color(1.0, 0.85, 0.55, 0.30))
			draw_set_transform(view_offset, 0.0, Vector2.ONE)
		return
	if _v6tex("boss_gate") != null and _v6tex("boss_arena_floor") != null:
		draw_rect(_full_rect(), Color(0.10, 0.06, 0.16))
		_draw_v6_tile_area("boss_wall_tile",
			Rect2(-view_offset.x, -view_offset.y, view_size.x,
				600.0 + view_offset.y), 384.0,
			Color(0.55, 0.55, 0.62))
		draw_circle(Vector2(360, 330), 270, Color(0.55, 0.20, 0.65, 0.13))
		_draw_v6("boss_gate", Rect2(80, 64, 560, 527), Color(0.92, 0.92, 0.96))
		_draw_v6("boss_banner", Rect2(-8, 150, 216, 300), Color(0.94, 0.94, 0.97))
		_draw_v6("boss_banner", Rect2(512, 150, 216, 300), Color(0.94, 0.94, 0.97),
			true)
		_draw_prop_h("boss_pillar", 42.0, 575.0, 405.0)
		_draw_prop_h("boss_pillar", 678.0, 575.0, 405.0, true)
		var fy := 560.0
		while fy < H + view_offset.y:
			_draw_v6("boss_arena_floor",
				Rect2(-view_offset.x, fy, view_size.x, 600))
			fy += 600.0
		var ring := _v6tex("boss_magic_ring")
		if ring:
			var rscale := 410.0 / float(ring.get_width())
			draw_set_transform(Vector2(360, 845) + view_offset, time_alive * 0.12,
				Vector2.ONE * rscale)
			draw_texture(ring, -Vector2(ring.get_size()) / 2.0,
				Color(1, 1, 1, 0.36))
			draw_set_transform(view_offset, 0.0, Vector2.ONE)
		_draw_prop_h("boss_brazier", 42.0, 762.0, 170.0)
		_draw_prop_h("boss_brazier", 678.0, 762.0, 170.0, true)
		_draw_prop("boss_crystal", 42.0, 1085.0, 104.0)
		_draw_prop("boss_crystal_cyan", 678.0, 1085.0, 96.0, true)
		_draw_prop("boss_lava_rock", 42.0, 1252.0, 116.0)
		_draw_prop("boss_pillar_broken", 672.0, 1252.0, 108.0, true)
		return
	draw_rect(_full_rect(), Color(0.10, 0.06, 0.16))
	for i in 12:
		var t := float(i) / 12.0
		draw_rect(Rect2(-view_offset.x,
			-view_offset.y + t * (520.0 + view_offset.y), view_size.x,
			(520.0 + view_offset.y) / 12.0 + 1.0),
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
		draw_rect(Rect2(-view_offset.x,
			1080 + t3 * (200.0 + view_offset.y), view_size.x,
			(200.0 + view_offset.y) / 6.0 + 1.0),
			Color(0.19, 0.13, 0.28).lerp(Color(0.11, 0.08, 0.18), t3))


func _draw_sea(scroll_px: float) -> void:
	# Stage 21: laut semua. Gradasi teal golden-hour, pulau tujuan
	# di kejauhan atas, 3 jalur arus berbuih (bukan garis jalan),
	# karang/ombak tepi, buih partikel ringan mengikuti scroll.
	var top_c := Color(0.10, 0.45, 0.55)
	var bot_c := Color(0.05, 0.28, 0.42)
	for i in 24:
		var tb := float(i) / 24.0
		draw_rect(Rect2(-view_offset.x,
			-view_offset.y + tb * view_size.y,
			view_size.x, view_size.y / 24.0 + 1),
			top_c.lerp(bot_c, tb))
	# kilau matahari di permukaan (parallax lambat)
	for row in 18:
		var ry := row * 84.0 - fmod(scroll_px * 0.55, 84.0)
		for k in 4:
			var sx := 40.0 + _hash01(row * 41 + k * 13) * 640.0
			draw_arc(Vector2(sx, ry + _hash01(row + k) * 40.0),
				16.0 + _hash01(row * 7 + k) * 22.0, PI * 1.08,
				PI * 1.92, 20, Color(1.0, 0.88, 0.60, 0.20), 3.0)
	# pulau tujuan jauh di atas (siluet + mercusuar kecil)
	var isl_y := 262.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(150, isl_y + 62), Vector2(250, isl_y + 6),
		Vector2(360, isl_y - 26), Vector2(480, isl_y + 8),
		Vector2(575, isl_y + 62)]), Color(0.16, 0.42, 0.38, 0.92))
	draw_colored_polygon(PackedVector2Array([
		Vector2(150, isl_y + 62), Vector2(575, isl_y + 62),
		Vector2(545, isl_y + 80), Vector2(185, isl_y + 80)]),
		Color(0.92, 0.80, 0.58, 0.95))
	draw_colored_polygon(PackedVector2Array([
		Vector2(250, isl_y + 62), Vector2(360, isl_y - 26),
		Vector2(480, isl_y + 8), Vector2(430, isl_y + 62)]),
		Color(0.22, 0.52, 0.40, 0.85))
	for hx in [300.0, 392.0]:
		draw_rect(Rect2(hx, isl_y + 22, 44, 34),
			Color(0.94, 0.86, 0.70, 0.97))
		draw_colored_polygon(PackedVector2Array([
			Vector2(hx - 6, isl_y + 24), Vector2(hx + 22, isl_y + 2),
			Vector2(hx + 50, isl_y + 24)]),
			Color(0.72, 0.36, 0.24, 0.97))
		draw_rect(Rect2(hx + 16, isl_y + 36, 12, 20),
			Color(0.42, 0.30, 0.18))
	for px in [262.0, 345.0, 452.0]:
		draw_rect(Rect2(px - 3, isl_y - 6, 6, 40),
			Color(0.36, 0.26, 0.16))
		draw_circle(Vector2(px, isl_y - 16), 24.0,
			Color(0.18, 0.58, 0.34, 0.95))
		draw_circle(Vector2(px - 18, isl_y - 4), 16.0,
			Color(0.22, 0.64, 0.38, 0.95))
		draw_circle(Vector2(px + 18, isl_y - 4), 16.0,
			Color(0.15, 0.50, 0.30, 0.95))
	# buih garis pantai + dermaga kecil + jendela menyala
	draw_line(Vector2(185, isl_y + 84), Vector2(545, isl_y + 84),
		Color(0.92, 1.0, 1.0, 0.45), 4.0)
	for wx in [312.0, 404.0]:
		draw_rect(Rect2(wx, isl_y + 30, 9, 9),
			Color(1.0, 0.84, 0.42, 0.95))
	draw_rect(Rect2(338, isl_y + 78, 44, 8), Color(0.48, 0.34, 0.20))
	for dx in [344.0, 360.0, 376.0]:
		draw_rect(Rect2(dx, isl_y + 78, 5, 18),
			Color(0.40, 0.28, 0.17))
	draw_rect(Rect2(492, isl_y - 58, 18, 66), Color(0.94, 0.90, 0.84))
	draw_rect(Rect2(492, isl_y - 40, 18, 12), Color(0.85, 0.35, 0.28))
	draw_circle(Vector2(501, isl_y - 66), 13.0,
		Color(1.0, 0.88, 0.50, 0.55 + sin(time_alive * 2.4) * 0.25))
	# jalur arus: pita buih putus-putus di batas lajur 270/450
	for lx in [270.0, 450.0]:
		var y := fmod(scroll_px, 110.0) - 110.0
		while y < H + view_offset.y:
			for b in 5:
				draw_circle(Vector2(lx + sin(y * 0.05 + float(b)) * 7.0,
					y + float(b) * 13.0), 4.5 - float(b) * 0.5,
					Color(0.90, 0.99, 1.0, 0.55 - float(b) * 0.08))
			y += 110.0
	# arus tengah tiap lajur (panah buih samar searah renang)
	for cx in LANES:
		var y2 := fmod(scroll_px * 1.15, 170.0) - 170.0
		while y2 < H + view_offset.y:
			draw_arc(Vector2(cx, y2), 34.0, PI * 1.15, PI * 1.85, 18,
				Color(0.85, 0.98, 1.0, 0.20), 4.0)
			y2 += 170.0
	# karang tepi kiri/kanan bergulir (sprite reef diperkecil)
	if textures_sea.has("reef"):
		var reef_tex: Texture2D = textures_sea["reef"]
		var spacing := 430.0
		var base := int(scroll_px / spacing)
		for i in range(-1, 5):
			var yy := (i - 1) * spacing + fmod(scroll_px, spacing) + 300.0
			var left := (base - i) % 2 == 0
			var ex := -114.0 if left else W - 82.0
			draw_texture_rect(reef_tex, Rect2(ex, yy, 170, 162), false,
				Color(0.92, 0.96, 1.0, 0.96))
	_draw_god_rays()


func _draw_road(world: String, scroll_px: float = -1.0) -> void:
	if scroll_px < 0.0:
		scroll_px = scroll_offset
	if _is_sea():
		_draw_sea(scroll_px)
		return
	if world == "boss":
		if _v6tex("boss_arena_floor") != null:
			return
		for i in 10:
			var tb := float(i) / 10.0
			draw_rect(Rect2(ROAD_L, 560 + tb * (H + view_offset.y - 560),
				ROAD_R - ROAD_L, (H + view_offset.y - 560) / 10.0 + 1),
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
	if world == "real":
		# Jalan bumi v0.13.23 (feedback Guren): aspal abu-abu polos,
		# sisi kiri trotoar saja, tanpa strip tepi/gambar orang samar
		# dan tanpa prop gedung di sisi jalan.
		if _v8tex("real_far") != null:
			var sway_r := sin(time_alive * 0.11) * 6.0
			_draw_v8("real_far", Rect2(-12 + sway_r - view_offset.x,
				-view_offset.y, view_size.x + 24, 377.0 + view_offset.y),
				Color(1.03, 1.0, 0.96))
		var top_y := 250.0 - view_offset.y
		var bot_y := H + view_offset.y
		# Trotoar kiri: paving abu terang + garis slab scroll + curb.
		draw_rect(Rect2(-view_offset.x, top_y, ROAD_L + view_offset.x, bot_y - top_y),
			Color(0.62, 0.63, 0.64))
		var slab_y := top_y - fmod(scroll_px, 92.0)
		while slab_y < bot_y:
			draw_rect(Rect2(-view_offset.x, slab_y, ROAD_L + view_offset.x, 4),
				Color(0.48, 0.49, 0.50))
			slab_y += 92.0
		draw_rect(Rect2(ROAD_L - 10, top_y, 10, bot_y - top_y), Color(0.42, 0.43, 0.44))
		# Aspal abu-abu.
		draw_rect(Rect2(ROAD_L, top_y, W - ROAD_L + view_offset.x, bot_y - top_y),
			Color(0.23, 0.24, 0.26))
		for row in 34:
			var ry := top_y + row * 34.0 - fmod(scroll_px, 34.0)
			var seed_row := int(scroll_px / 34.0) + row
			for k in 6:
				var sx := ROAD_L + 18.0 + _hash01(seed_row * 41 + k * 11) * (W - ROAD_L - 36.0)
				draw_circle(Vector2(sx, ry + _hash01(seed_row * 19 + k * 3) * 26.0),
					1.6 + _hash01(seed_row + k) * 2.2, Color(1, 1, 1, 0.06))
		# Garis tepi + marka lajur putih scroll.
		draw_rect(Rect2(ROAD_L + 4, top_y, 6, bot_y - top_y), Color(0.92, 0.92, 0.90, 0.9))
		for lx in [270.0, 450.0]:
			var dy := top_y - fmod(scroll_px, 120.0)
			while dy < bot_y:
				draw_rect(Rect2(lx - 5, dy, 10, 62), Color(0.95, 0.95, 0.93, 0.92))
				dy += 120.0
		_draw_opposite_lane(world, scroll_px)
		return
	var far_name := "real_far" if world == "real" else "isekai_far"
	var tile8 := "real_road_tile" if world == "real" else "isekai_path_tile"
	if _v8tex(tile8) != null:
		var horizon := 300.0
		if _v8tex(far_name) != null:
			var sway := sin(time_alive * 0.11) * 6.0
			_draw_v8(far_name, Rect2(-12 + sway - view_offset.x,
				-view_offset.y, view_size.x + 24, 377.0 + view_offset.y),
				Color(1.03, 1.0, 0.96))
		_draw_v8_tile(tile8, scroll_px, horizon,
			Color(0.89, 0.85, 0.83) if world == "isekai"
			else Color(0.78, 0.84, 0.94))  # aspal kota dingin, bukan oren hutan
		for i in 36:
			var t8 := float(i) / 36.0
			var yy8 := horizon - 110.0 + t8 * 250.0
			var soil_a := 0.62 * sin(t8 * PI)
			if world == "isekai":
				draw_rect(Rect2(-view_offset.x, yy8, view_size.x, 8),
					Color(0.84, 0.62, 0.36, soil_a))
				draw_rect(Rect2(-view_offset.x, yy8, view_size.x, 8),
					Color(1.0, 0.88, 0.66, 0.30 * sin(t8 * PI)))
		var edge_l := "real_edge_left" if world == "real" \
			else "isekai_forest_edge_left"
		var edge_r := "real_edge_right" if world == "real" \
			else "isekai_forest_edge_right"
		for spec8 in [[edge_l, 0.0], [edge_r, W - 160.0]]:
			if _v8tex(spec8[0]) != null:
				var eoff := fmod(scroll_px + 300.0, 600.0)
				var ey := -600.0 + eoff
				while ey < H + view_offset.y:
					_draw_v8(spec8[0], Rect2(float(spec8[1]), ey, 160, 600),
						Color(0.96, 0.98, 0.94, 0.94))
					ey += 600.0
		if world == "real":
			# Jalan raya kota: gedung + lampu taman di tepi aspal.
			_draw_side_props("real", scroll_px)
		if world == "isekai":
			if _big_road(world):
				_draw_paving(scroll_px)
			else:
				_draw_forest_party(scroll_px)
			_draw_isekai_lane_marks(scroll_px)
			_draw_mana_lamps(scroll_px)
		_draw_opposite_lane(world, scroll_px)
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
	draw_rect(Rect2(ROAD_L - 26, -view_offset.y, 26, view_size.y), Color(0.62, 0.60, 0.56) if world == "real"
		else Color(0.44, 0.66, 0.38))
	draw_rect(Rect2(ROAD_R, -view_offset.y, 26, view_size.y), Color(0.62, 0.60, 0.56) if world == "real"
		else Color(0.44, 0.66, 0.38))
	draw_rect(Rect2(ROAD_L, -view_offset.y, ROAD_R - ROAD_L, view_size.y),
		road_color)
	draw_rect(Rect2(ROAD_L + 120, -view_offset.y, ROAD_R - ROAD_L - 240,
		view_size.y),
		Color(1, 1, 1, 0.05))
	draw_rect(Rect2(ROAD_L, -view_offset.y, 34, view_size.y), Color(0, 0, 0, 0.13))
	draw_rect(Rect2(ROAD_R - 34, -view_offset.y, 34, view_size.y),
		Color(0, 0, 0, 0.13))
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
				draw_set_transform(Vector2(sx2, sy2) + view_offset, 0, Vector2(1, 0.55))
				draw_circle(Vector2.ZERO, 5.0 + _hash01(seed_row + k) * 7.0,
					Color(0.66, 0.54, 0.38, 0.55))
				draw_set_transform(view_offset, 0, Vector2.ONE)
	draw_rect(Rect2(ROAD_L, -view_offset.y, 7, view_size.y), edge_color)
	draw_rect(Rect2(ROAD_R - 7, -view_offset.y, 7, view_size.y), edge_color)
	for lx in [270.0, 450.0]:
		var y := fmod(scroll_px, 120.0) - 120.0
		while y < H + view_offset.y:
			if world == "real":
				draw_rect(Rect2(lx - 5, y, 10, 62), Color(0.95, 0.93, 0.85, 0.9))
			else:
				draw_set_transform(Vector2(lx, y + 30) + view_offset, 0, Vector2(1, 0.55))
				draw_circle(Vector2.ZERO, 17, Color(0.78, 0.68, 0.50, 0.85))
				draw_circle(Vector2(-4, -3), 11, Color(0.86, 0.76, 0.58, 0.85))
				draw_set_transform(view_offset, 0, Vector2.ONE)
			y += 120.0
	var seg := 190.0
	var base := int(scroll_px / seg)
	for i in range(-2, 9):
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


func _draw_mana_lamps(scroll_px: float) -> void:
	# Lampu batu mana tepi jalan isekai (canon 2026-12-27): yang
	# aktif menyala teal menjauhkan monster; yang rusak gelap retak
	# karena proyek dikorupsi — celah tempat goblin/slime menghadang.
	var spacing := 640.0
	var base := int(scroll_px / spacing)
	for i in range(-1, 4):
		var idx := base + i
		var y := (i - 1) * spacing + fmod(scroll_px, spacing) + 360.0
		var left := (base - i) % 2 == 0
		var x := 74.0 if left else W - 74.0
		var broken := _hash01(idx * 37 + 11) < 0.4
		# tiang + rangka lentera
		draw_rect(Rect2(x - 3, y, 6, 84), Color(0.30, 0.22, 0.16))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 24, y - 44),
			Vector2(x, y - 62), Vector2(x + 24, y - 44)]),
			Color(0.36, 0.26, 0.15))
		draw_rect(Rect2(x - 17, y - 44, 34, 46), Color(0.24, 0.18, 0.13))
		if broken:
			draw_rect(Rect2(x - 12, y - 39, 24, 36), Color(0.16, 0.20, 0.22))
			draw_line(Vector2(x - 12, y - 38), Vector2(x + 2, y - 20), Color(0.75, 0.85, 0.85, 0.8), 2.0)
			draw_line(Vector2(x + 2, y - 20), Vector2(x + 12, y - 8), Color(0.75, 0.85, 0.85, 0.8), 2.0)
		else:
			var glow := 0.75 + sin(time_alive * 3.0 + float(idx)) * 0.15
			draw_circle(Vector2(x, y - 22), 44.0, Color(0.35, 0.95, 0.85, 0.13 * glow))
			draw_rect(Rect2(x - 12, y - 39, 24, 36), Color(0.45, 0.98, 0.88, glow))
			draw_circle(Vector2(x, y - 22), 9.0, Color(0.9, 1.0, 0.95, glow))


func _draw_paving(scroll_px: float) -> void:
	# Jalan aman paving: slab batu terang teratur, beda tegas dari
	# jalur tanah hutan. Rintangan = gerobak kuda/pejalan lambat disalip.
	var y := -120.0 + fmod(scroll_px, 120.0)
	while y < H + view_offset.y:
		for cx in [110.0, 290.0, 470.0]:
			draw_rect(Rect2(cx + (90.0 if int(y / 120.0) % 2 == 0 else 0.0), y, 170, 112), Color(0.72, 0.68, 0.60, 0.34))
			draw_rect(Rect2(cx, y, 170, 6), Color(0.45, 0.42, 0.38, 0.7))
			draw_rect(Rect2(cx, y, 6, 112), Color(0.45, 0.42, 0.38, 0.7))
		y += 120.0


func _draw_forest_party(scroll_px: float) -> void:
	# Hutan hidup: party petualang melawan monster di SISI jalur
	# (non-kolisi, serangan monster ke party). Heri porter lewat
	# menghindar saja, goal antar barang.
	var spacing := 980.0
	var base := int(scroll_px / spacing)
	for i in range(-1, 3):
		var idx := base + i
		var y := (i - 1) * spacing + fmod(scroll_px, spacing) + 420.0
		var left := (base - i) % 2 == 0
		var cx := 66.0 if left else W - 66.0
		var dir := 1.0 if left else -1.0
		var bob := sin(time_alive * 6.0 + float(idx)) * 4.0
		for j in 3:
			var pn: String = ["laras", "bram", "taji"][j]
			var tex: Texture2D = textures_chibi.get("party_" + pn)
			if tex:
				var h := 104.0
				var w := h * float(tex.get_width()) / float(tex.get_height())
				draw_texture_rect(tex, Rect2(cx - w * 0.5 + dir * float(j - 1) * 14.0, y + float(j) * 46.0 + bob, w, h), false, Color(0.92, 0.92, 0.95, 0.96))
		var mtex: Texture2D = textures_chibi.get("goblin")
		if mtex:
			var mh := 84.0
			var mw := mh * float(mtex.get_width()) / float(mtex.get_height())
			var mx := cx + dir * 58.0
			var lunge := sin(time_alive * 3.2 + float(idx) * 2.0) * 10.0
			draw_texture_rect(mtex, Rect2(mx - mw * 0.5 - dir * lunge, y + 52.0, mw, mh), false, Color(1, 1, 1, 0.97))
			# tebasan party ke monster + tanda seru monster ke party
			draw_line(Vector2(cx + dir * 18.0, y + 70.0), Vector2(mx - dir * 16.0, y + 96.0), Color(1, 0.9, 0.5, 0.85), 4.0)
			draw_circle(Vector2(mx, y + 34.0), 13, Color(0.85, 0.25, 0.15, 0.95))
			draw_rect(Rect2(mx - 2, y + 25.0, 4, 12), Color.WHITE)
			draw_circle(Vector2(mx, y + 41.0), 2.5, Color.WHITE)


func _big_road(world: String) -> bool:
	# Jalan besar: bumi selalu; isekai hanya rute kota/pasar/
	# pelabuhan/istana. Hutan sempit = 3 jalur saja, tanpa lawan arah.
	if world == "real":
		return true
	if world != "isekai":
		return false
	return int(stage.get("id", 0)) in [11, 12, 14]


func _draw_opposite_lane(world: String, scroll_px: float) -> void:
	# Visual lawan arah NON-KOLISI di kanan pembatas jelas:
	# lebih redup/kecil, tanpa telegraph, tidak pernah jadi rintangan.
	if not _big_road(world) or screen != "game":
		return
	var div_x := 608.0
	# strip lajur lawan arah redup
	draw_rect(Rect2(div_x + 14, -view_offset.y, W - div_x - 14 + view_offset.x, view_size.y),
		Color(0.23, 0.23, 0.27, 0.96) if world == "real" else Color(0.48, 0.36, 0.22, 0.96))
	draw_rect(Rect2(div_x, -view_offset.y, 14, view_size.y),
		Color(0.62, 0.60, 0.56, 0.98) if world == "real" else Color(0.36, 0.25, 0.15, 0.98))
	# pembatas: beton bumi / pagar kayu isekai, segmen scroll
	var seg := 92.0
	var off := fmod(scroll_px, seg)
	var y := -seg + off
	while y < H + view_offset.y:
		if world == "real":
			draw_rect(Rect2(div_x, y, 14, seg - 10), Color(0.78, 0.76, 0.72, 0.95))
			draw_rect(Rect2(div_x, y, 14, 12), Color(0.92, 0.45, 0.30, 0.95))
		else:
			draw_rect(Rect2(div_x + 2, y, 10, seg - 14), Color(0.42, 0.30, 0.18, 0.95))
			draw_rect(Rect2(div_x - 2, y + 18, 18, 8), Color(0.55, 0.40, 0.24, 0.95))
		y += seg
	# kendaraan lawan arah: datang mendekat (scroll 1,8x), kecil+redup
	var names := ["real_car_blue", "real_car_yellow", "real_car_white"] if world == "real" \
		else ["isekai_cart_horse"]
	var spacing := 560.0
	var travel := fmod(scroll_px * 1.8, spacing)
	for i in 4:
		var vy := -240.0 + float(i) * spacing + travel
		if vy > H + 200.0:
			continue
		var pf := clampf(0.45 + vy / H * 0.55, 0.45, 1.0)
		var vw := (88.0 if world == "isekai" else 84.0) * pf
		var vh := (190.0 if world == "isekai" else 138.0) * pf
		var cx := div_x + 14.0 + (W - div_x - 14.0) * 0.5
		# hadap kamera (lawan arah): flip vertikal tekstur searah
		var tex := _v6tex(names[i % names.size()])
		if tex != null:
			draw_set_transform(Vector2(cx - vw * 0.5, vy + vh) + view_offset, 0, Vector2(1, -1))
			draw_texture_rect(tex, Rect2(Vector2.ZERO, Vector2(vw, vh)), false,
				Color(0.62, 0.62, 0.70, 0.55))
			draw_set_transform(view_offset, 0, Vector2.ONE)


func _draw_rain() -> void:
	draw_rect(_full_rect(), Color(0.15, 0.22, 0.38, 0.20))
	var r := RandomNumberGenerator.new()
	r.seed = int(time_alive * 24.0)
	for i in 90:
		var x := r.randf_range(-view_offset.x, W + view_offset.x)
		var y := r.randf_range(-view_offset.y, H + view_offset.y)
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
		"menu_locked":
			# Daily terkunci: isekai, Stage 4 belum selesai (unlocked 4).
			data["unlocked_stage"] = 4
			data["pending_levelups"] = 0
			show_menu()
		"menu_baru":
			# Pemain baru persis: save default (tier 1, bahasa ID,
			# tema medieval, belum isekai) tanpa staging shot menu.
			data = SaveManager.default_data()
			apply_metadata_settings()
			show_menu()
		"settings":
			settings_return = "menu"
			show_settings()
		"menu_en":
			cfg_set("language", "en")
			data["pending_levelups"] = 1
			show_menu()
		"menu_natal":
			cfg_set("theme", "natal")
			data["pending_levelups"] = 1
			show_menu()
		"settings_en":
			cfg_set("language", "en")
			settings_return = "menu"
			show_settings()
		"intro_ch2":
			show_intro("ch2")
		"intro_ch3":
			show_intro("ch3")
			intro_panel = 2
			_show_intro_panel()
		"intro_ch6":
			show_intro("ch6")
			intro_panel = 1
			_show_intro_panel()
		"intro_ch3_cokelat":
			show_intro("ch3")
			intro_panel = 1
			_show_intro_panel()
		"intro_ch6_mimpi":
			show_intro("ch6")
			intro_panel = 3
			_show_intro_panel()
		"intro_ch4choice":
			show_intro("ch4")
			intro_panel = 2
			_show_intro_panel()
		"intro_ch7":
			show_intro("ch7")
			intro_panel = 1
			_show_intro_panel()
		"intro_isekai_gate":
			show_intro("isekai_gate")
			intro_panel = 2
			_show_intro_panel()
		"intro_gate_penjaga":
			show_intro("isekai_gate")
		"intro_gate_heri":
			show_intro("isekai_gate")
			intro_panel = 1
			_show_intro_panel()
		"intro_gate_anak":
			show_intro("isekai_gate")
			intro_panel = 3
			_show_intro_panel()
		"intro_isekai_open":
			show_intro("isekai_open")
		"intro_isekai_status":
			show_intro("isekai_open")
			intro_panel = 1
			_show_intro_panel()
		"intro_isekai_asap":
			show_intro("isekai_open")
			intro_panel = 3
			_show_intro_panel()
		"intro_isekai_lari":
			show_intro("isekai_open")
			intro_panel = 4
			_show_intro_panel()
		"intro_gate_selendang":
			show_intro("isekai_gate")
			intro_panel = 3
			_show_intro_panel()
		"intro_gate_reveal":
			show_intro("isekai_gate")
			intro_panel = 7
			_show_intro_panel()
		"intro_gate_paket":
			show_intro("isekai_gate")
			intro_panel = 8
			_show_intro_panel()
		"intro_ch3_heri":
			show_intro("ch3")
			intro_panel = 1
			_show_intro_panel()
		"hint":
			start_stage(1)
			hint_timer = 2.6
			_shot_hide_prompt()
			_update_hud()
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
			# pose default hadap belakang (v0.11.1), bukan miring
			pose_rig(player_rig, "run", anim_phase, 0.0)
		"motorback", "motorright", "motorleft":
			# Bukti state machine motor Stage 1: default belakang,
			# transisi kanan miring, transisi kiri mirror.
			start_stage(1)
			spawn_obstacle("cone", 2)
			obstacles[0]["y"] = 700.0
			pose_obstacle(obstacles[0], 0.0)
			anim_phase = 1.1
			if shot == "motorright":
				lane = 2
				player_x = LANES[1] + 60.0
				player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
				pose_rig(player_rig, "run", anim_phase, 0.16)
			elif shot == "motorleft":
				lane = 0
				player_x = LANES[1] - 60.0
				player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
				pose_rig(player_rig, "run", anim_phase, -0.16)
			else:
				pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"road_real", "road_isekai", "road_forest":
			data["xp"] = 800
			data["nodes_owned"] = ["dash_porter", "insting_kurir"]
			data["skill_taught"] = all_taught
			if shot == "road_real":
				start_stage(2)
				spawn_obstacle("car", 0)
				spawn_obstacle("cone", 2)
			elif shot == "road_isekai":
				start_stage(14)
				spawn_obstacle("cart", 0)
				spawn_obstacle("walker", 2)
			else:
				start_stage(6)
				spawn_obstacle("slime", 0)
				spawn_obstacle("goblin", 2)
				obstacles[1]["telegraph_timer"] = 0.5
			scroll_offset = 900.0
			var road_ys := [640.0, 760.0]
			for i in obstacles.size():
				obstacles[i]["y"] = road_ys[i]
				obstacles[i]["phase"] = 0.7 + float(i)
				pose_obstacle(obstacles[i], 0.0)
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"village":
			data["isekai_started"] = true
			show_village()
			village_target = Vector2(470, 820)
			if village_heri:
				village_heri.position = village_target + view_offset
		"bossdialog":
			data["stars"] = {}
			start_stage(5)
			_shot_hide_prompt()
		"endingpre":
			data["stars"] = {}
			data["unlocked_stage"] = 20
			start_stage(20)
			dialog_step = 1  # Raja Iblis pre2 + portrait inti retak
			_render_dialog_overlay()
		"endingreveal":
			data["stars"] = {}
			data["unlocked_stage"] = 20
			start_stage(20)
			show_dialog_overlay("cutscene.ending.title",
				ending_dialog_lines("post"), Callable(),
				"cutscene.ending.summary_skip")
			dialog_step = 5  # reveal2 Putri
			_render_dialog_overlay()
		"profile", "mode_run", "mode_walk", "rest":
			data["coins"] = 620
			data["isekai_started"] = true
			data["mount_owned"] = ["gerobak"]
			data["mount_equipped"] = "gerobak"
			data["upgrades"] = {"tas": 2, "sepatu": 1, "jubah": 1}
			data["inventory_placed"] = [{"shape":"tameng","x":1,"y":0,"rot":0},{"shape":"pedang","x":3,"y":0,"rot":1},{"shape":"busur","x":4,"y":0,"rot":0},{"shape":"potion","x":1,"y":2,"rot":0},{"shape":"kantong_koin","x":2,"y":2,"rot":0},{"shape":"scroll","x":4,"y":3,"rot":0},{"shape":"kristal","x":6,"y":4,"rot":0}]
			data["inventory_tray"] = ["telur_monster","bunga","dagger","surat","zirah"]
			inv_selected = 0
			inv_rot = 1
			if shot == "profile":
				show_profile()
			else:
				start_stage(14)
				spawn_obstacle("cart", 0)
				spawn_obstacle("goblin", 2)
				obstacles[0]["y"] = 640.0
				obstacles[1]["y"] = 760.0
				obstacles[1]["telegraph_timer"] = 0.5
				for o in obstacles:
					pose_obstacle(o, 0.0)
				if shot == "mode_walk":
					run_mode = false
					run_stamina = 42.0
				elif shot == "rest":
					run_stamina = 10.0
					data["rest_seen"] = true
					show_rest()
				_shot_hide_prompt()
				_update_hud()
		"ending_seal", "ending_strike":
			data["stars"] = {}
			data["unlocked_stage"] = 20
			start_stage(20)
			for dn in dialog_nodes:
				if is_instance_valid(dn):
					(dn as CanvasItem).visible = false
			dim_meter = 100.0
			_start_boss_cutscene()
			_update_boss_cutscene(2.5)  # party -> seal
			_update_boss_cutscene(2.15)  # segel sampai di tangan Velyn
			if shot == "ending_strike":
				_update_boss_cutscene(1.1)  # seal -> strike
				_update_boss_cutscene(0.7)  # berkas party ke mimic
			_shot_hide_prompt()
			_update_hud()
		"ending_reveal", "ending_reveal_en":
			if shot == "ending_reveal_en":
				cfg_set("language", "en")
			data["boss_beaten"] = true
			start_story("ending")
			story_step = 1
			_show_story_step()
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
			distance_done = 460.0
			condition = 82.0
			coins_collected = 12
			exp_popup_amount = 9
			exp_popup_label = " Nyaris"
			exp_popup_color = Color(1, 0.9, 0.45)
			flush_exp_popup()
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
			distance_done = 575.0
			exp_popup_amount = 12
			exp_popup_label = " Sempurna!"
			exp_popup_color = Color(0.55, 0.98, 0.92)
			flush_exp_popup()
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
			exp_popup_amount = 16
			exp_popup_label = " Sempurna!"
			exp_popup_color = Color(0.55, 0.98, 0.92)
			flush_exp_popup()
			anim_phase = TAU / 4.0 + 0.2
			player_rig["base_pos"] = Vector2(player_x, PLAYER_Y)
			pose_rig(player_rig, "run", anim_phase, -0.18)
			_shot_hide_prompt()
			_update_hud()
		"boss", "bossmeter", "boss_en":
			if shot == "boss_en":
				cfg_set("language", "en")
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
			if boss_cutscene == "reveal" and boss_node:
				boss_node.visible = false
			_update_hud()
		"boss5", "boss10", "boss15", \
				"boss5_en", "boss10_en", "boss15_en":
			# Varian _en: bukti judul HUD bos EN muat panel.
			if shot.ends_with("_en"):
				cfg_set("language", "en")
			data["xp"] = 800
			data["nodes_owned"] = ["dash_porter", "perisai_paket",
				"lempar_pengalih", "insting_kurir"]
			data["skill_taught"] = all_taught
			var boss_stage: int = {"boss5": 5, "boss10": 10,
				"boss15": 15}[shot.trim_suffix("_en")]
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
		"how", "how0", "how1", "how2", "how3", "how4":
			show_how(0 if shot == "how" else int(shot.trim_prefix("how")))
		"result1", "result3", "result5":
			# Preview rating kurir: 1 rusak, 3 agak rusak, 5 mulus.
			var rstars := int(shot.trim_prefix("result"))
			data["xp"] = 560
			stage = GameData.stage_by_id(2)
			is_daily = false
			condition = {1: 28.0, 3: 68.0, 5: 98.0}[rstars]
			time_left = {1: 3.0, 3: 8.0, 5: 18.0}[rstars]
			route_dodge_exp = 40
			perfect_dodges = 1
			near_misses = 2
			result_note = ""
			_show_result(true, "", rstars, 120, 30, 2, 2, Callable())
		"mount_kuda", "mount_serigala", "lane_none":
			data["xp"] = 800
			data["nodes_owned"] = ["dash_porter", "insting_kurir"]
			data["skill_taught"] = all_taught
			data["coins"] = 900
			if shot == "lane_none":
				data["mount_owned"] = []
				data["mount_equipped"] = "none"
			else:
				var smid := "kuda" if shot == "mount_kuda" else "serigala"
				data["mount_owned"] = [smid]
				data["mount_equipped"] = smid
			start_stage(11)
			spawn_obstacle("goblin", 0)
			spawn_obstacle("slime", 2)
			obstacles[0]["y"] = 640.0
			obstacles[1]["y"] = 740.0
			for o in obstacles:
				pose_obstacle(o, 0.0)
			anim_phase = TAU / 4.0 + 0.2
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"profile_mount":
			data["coins"] = 900
			data["isekai_started"] = true
			data["mount_owned"] = ["gerobak", "kuda", "serigala"]
			data["mount_equipped"] = "serigala"
			data["upgrades"] = {"tas": 2, "sepatu": 1, "jubah": 1}
			show_profile()
		"sea21", "sea21b":
			data["xp"] = 1700
			data["nodes_owned"] = ["dash_porter", "teleportasi",
				"perisai_paket", "insting_kurir"]
			data["unlocked_stage"] = 21
			data["skill_taught"] = all_taught
			start_stage(21)
			spawn_obstacle("jellyfish", 0)
			spawn_obstacle("shark", 2)
			spawn_obstacle("whirlpool", 1)
			spawn_obstacle("reef", 0)
			obstacles[0]["y"] = 520.0
			obstacles[1]["y"] = 560.0
			obstacles[2]["y"] = 400.0
			obstacles[3]["y"] = 720.0
			for o in obstacles:
				pose_obstacle(o, 0.0)
			anim_phase = TAU / 4.0
			pose_rig(player_rig, "run", anim_phase, 0.0)
			_shot_hide_prompt()
			_update_hud()
		"map21":
			data["unlocked_stage"] = 21
			data["stars"] = {"20": 4}
			show_map()
		"draft_result", "draft_result1":
			# Draft dari layar hasil isekai (bug Guren 2026-12-28:
			# layer hasil menimpa kartu). 1 = kartu tengah terpilih.
			data["xp"] = 47
			data["nodes_owned"] = []
			data["pending_levelups"] = 1
			data["pending_draft"] = ["dash_porter", "insting_kurir",
				"perisai_paket"]
			stage = GameData.stage_by_id(10)
			is_daily = false
			condition = 90.0
			time_left = 10.0
			route_dodge_exp = 20
			result_note = ""
			_show_result(true, "", 4, 182, 47, 0, 1, Callable())
			show_draft("result")
			draft_lock_timer = 0.0
			if shot == "draft_result1":
				draft_selected = "insting_kurir"
				_build_draft_overlay()
				draft_lock_timer = 0.0
		"result_isekai1", "result_isekai3", "result_isekai5":
			# Preview layer isekai per pita: 1 rusak, 3 agak, 5 mulus.
			var istars := int(shot.trim_prefix("result_isekai"))
			data["xp"] = 560
			stage = GameData.stage_by_id(10)
			is_daily = false
			condition = {1: 28.0, 3: 68.0, 5: 97.0}[istars]
			time_left = {1: 3.0, 3: 8.0, 5: 16.0}[istars]
			route_dodge_exp = 73
			perfect_dodges = 2
			near_misses = 3
			result_note = ""
			_show_result(true, "", istars, 182, 60, 3, 3, Callable())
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
					exp_popup_amount = 16
					exp_popup_label = " Sempurna!"
					exp_popup_color = Color(0.55, 0.98, 0.92)
					flush_exp_popup()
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
