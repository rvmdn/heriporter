class_name HumanSkeleton
extends Node2D
## Fondasi skeleton manusia bersama (keputusan user 2026-12-27).
##
## Satu template proporsi (acuan Heri) dipakai SEMUA karakter manusia:
## part PNG digambar di atas template yang sama, animasi idle/run/hit
## dibuat sekali di sini, karakter dibedakan hanya lewat set_character().
## Monster TIDAK memakai skeleton ini (rig sendiri).
##
## Koordinat template kanonis: tinggi 640, x=0 di tengah badan,
## y=0 di puncak kepala, y=640 di telapak kaki.
##   kepala top 0, mata 122, dagu 182, bahu 212, belt 352, hip 370,
##   knee 500, ankle 600, feet 640
##   bahu x ±88, elbow (±105, 315), wrist (±100, 405)
##   hip x ±42, knee x ±48, ankle x ±52
## Origin node ini = titik tanah di tengah kaki (0,0), kepala di y=-640.
##
## Kontrak part PNG: assets/skeleton_v4/<karakter>/{head,torso,arm_l,
## arm_r,leg_l,leg_r}.png (full.png = referensi utuh, tidak dipakai rig).
## Sisi anatomis: arm_r/leg_r di viewer kiri, arm_l/leg_l di viewer kanan.
## Dua bentuk diterima:
##   1. Kanvas penuh template 512x640 transparan, center x=256 = tengah
##      badan, bbox karakter y 3..637. Sprite offset = pusat rect segmen
##      dikurang pivot bone (koordinat kanonis yang sama).
##      Part dipotong otomatis per segmen bone (upper/lower).
##   2. Crop pas kotak part (PART_RECTS): diskalakan ke kotak kanonis.
## Bila file belum ada, fallback PLACEHOLDER = slice heri_front_isekai
## (ditandai is_placeholder=true + tint per karakter), BUKAN art final.

const TEMPLATE_HEIGHT := 640.0
const PART_NAMES: Array[String] = ["head", "torso", "arm_l", "arm_r", "leg_l", "leg_r"]
const PLACEHOLDER_PATH := "res://assets/sprites_v8_canon/heri_front_isekai.png"
const PARTS_ROOT := "res://assets/skeleton_v4"
const SKINS_PATH := "res://data/skins.json"
## Tint hanya untuk placeholder agar 3 karakter bisa dibedakan di preview.
const PLACEHOLDER_TINTS := {
	"heri": Color(1, 1, 1),
	"laras": Color(0.75, 1.0, 0.8),
	"bram": Color(0.8, 0.85, 1.0),
}

# Bone: nama -> [parent, posisi kanonis (x, y dari puncak kepala), panjang]
const BONES := {
	"hips": ["", Vector2(0, 370), 20.0],
	"torso": ["hips", Vector2(0, 352), 170.0],
	"head": ["torso", Vector2(0, 182), 182.0],
	"upper_arm_l": ["torso", Vector2(88, 212), 110.0],
	"lower_arm_l": ["upper_arm_l", Vector2(105, 315), 92.0],
	"upper_arm_r": ["torso", Vector2(-88, 212), 110.0],
	"lower_arm_r": ["upper_arm_r", Vector2(-105, 315), 92.0],
	"upper_leg_l": ["hips", Vector2(42, 370), 130.0],
	"lower_leg_l": ["upper_leg_l", Vector2(48, 500), 140.0],
	"upper_leg_r": ["hips", Vector2(-42, 370), 130.0],
	"lower_leg_r": ["upper_leg_r", Vector2(-48, 500), 140.0],
}
const BONE_ORDER: Array[String] = [
	"hips", "torso", "head",
	"upper_arm_l", "lower_arm_l", "upper_arm_r", "lower_arm_r",
	"upper_leg_l", "lower_leg_l", "upper_leg_r", "lower_leg_r",
]

# Segmen visual per part: [bone, rect kanonis (x dari tengah, y dari atas), z]
# Arm/leg satu PNG dipecah upper/lower di elbow/knee agar bisa menekuk.
# Sisi anatomis karakter menghadap viewer: _r di viewer kiri (x negatif),
# _l di viewer kanan (x positif) — sama dengan penamaan part asli
# assets/skeleton_v4 (canvas 512x640, center x=256). Rect dilebarkan
# mengikuti bbox part asli (rambut/cape/tangan sampai x ±185).
# Rect torso/arm sengaja luas: rok gaun + cape sisi ada di part torso
# sampai y575, prop tangan (tombak/shield/lentera) di part arm bisa
# menjulur ke y0 (ujung tombak) dan y640 (shield bawah). Area di luar
# mask part transparan, jadi rect luas tidak menggambar duplikat.
const SEGMENTS := {
	"head": [["head", Rect2(-150, 0, 300, 212), 2]],
	"torso": [["torso", Rect2(-185, 160, 370, 415), 0]],
	"arm_l": [
		["upper_arm_l", Rect2(70, 0, 150, 315), 1],
		["lower_arm_l", Rect2(70, 315, 150, 325), 1],
	],
	"arm_r": [
		["upper_arm_r", Rect2(-220, 0, 150, 315), -1],
		["lower_arm_r", Rect2(-220, 315, 150, 325), -1],
	],
	"leg_l": [
		["upper_leg_l", Rect2(-10, 335, 180, 165), -2],
		["lower_leg_l", Rect2(-10, 500, 180, 140), -2],
	],
	"leg_r": [
		["upper_leg_r", Rect2(-170, 335, 180, 165), -3],
		["lower_leg_r", Rect2(-170, 500, 180, 140), -3],
	],
}

@export var character_name: String = "heri"

var is_placeholder: bool = false
var missing_parts: Array[String] = []
var skin_id: String = ""
var skin_metadata: Dictionary = {}
## Skala relatif dari metadata skin (anak_desa 0.65); pemanggil mengalikan
## ke scale node-nya sendiri, load_skin tidak mengubah transform node.
var skin_scale: float = 1.0

var _bones: Dictionary = {} # nama -> Bone2D
var _segment_sprites: Dictionary = {} # part -> Array[Sprite2D]
var _skeleton: Skeleton2D
var _anim: AnimationPlayer
var _built := false


func _init() -> void:
	build()


func _ready() -> void:
	if _segment_sprites.is_empty() or _segment_sprites["head"][0].texture == null:
		load_character(character_name)


## Bangun Skeleton2D + bone + sprite segmen + AnimationPlayer.
## Idempoten; dipanggil dari _init agar bisa diinspeksi sebelum _ready.
func build() -> void:
	if _built:
		return
	_built = true
	_skeleton = Skeleton2D.new()
	_skeleton.name = "Skeleton2D"
	add_child(_skeleton)
	for bone_name in BONE_ORDER:
		var spec: Array = BONES[bone_name]
		var parent_name: String = spec[0]
		var canon: Vector2 = spec[1]
		var bone := Bone2D.new()
		bone.name = bone_name
		bone.set_autocalculate_length_and_angle(false)
		bone.set_length(float(spec[2]))
		if parent_name == "":
			bone.position = _canon_to_local(canon)
			_skeleton.add_child(bone)
		else:
			var parent_canon: Vector2 = BONES[parent_name][1]
			bone.position = canon - parent_canon
			_bones[parent_name].add_child(bone)
		bone.rest = Transform2D(0.0, bone.position)
		_bones[bone_name] = bone
	for part in PART_NAMES:
		var sprites: Array = []
		for seg in SEGMENTS[part]:
			var bone_name: String = seg[0]
			var rect: Rect2 = seg[1]
			var sprite := Sprite2D.new()
			sprite.name = "part_%s_%s" % [part, bone_name]
			sprite.z_index = int(seg[2])
			# Pusat rect relatif origin bone (ruang kanonis yang sama).
			sprite.position = rect.get_center() - (BONES[bone_name][1] as Vector2)
			_bones[bone_name].add_child(sprite)
			sprites.append(sprite)
		_segment_sprites[part] = sprites
	_build_animations()


static func _canon_to_local(canon: Vector2) -> Vector2:
	return Vector2(canon.x, canon.y - TEMPLATE_HEIGHT)


func bone(bone_name: String) -> Bone2D:
	return _bones.get(bone_name)


func bone_names() -> Array:
	return _bones.keys()


## Posisi global bone dalam koordinat kanonis template (untuk verifikasi).
func bone_canon_positions() -> Dictionary:
	var out := {}
	for bone_name in BONE_ORDER:
		var g: Vector2 = (_bones[bone_name] as Bone2D).global_position
		out[bone_name] = Vector2(g.x - global_position.x,
				g.y - global_position.y + TEMPLATE_HEIGHT)
	return out


func animation_player() -> AnimationPlayer:
	return _anim


func play(anim_name: String) -> void:
	_anim.play(anim_name)


## Ganti tekstur part SAJA. Bone, posisi, dan animasi tidak disentuh.
## parts: {head|torso|arm_l|arm_r|leg_l|leg_r: Texture2D | String path}
func set_character(parts: Dictionary) -> void:
	for part in parts:
		if not PART_NAMES.has(part):
			push_warning("HumanSkeleton: part tidak dikenal '%s'" % part)
			continue
		var value: Variant = parts[part]
		var tex: Texture2D = null
		if value is Texture2D:
			tex = value
		elif value is String and ResourceLoader.exists(value):
			tex = load(value)
		if tex == null:
			push_warning("HumanSkeleton: tekstur part '%s' tidak valid" % part)
			continue
		_apply_part_texture(part, tex)


## Muat assets/skeleton_v4/<nama>/*.png; yang belum ada memakai
## placeholder slice Heri dan ditandai is_placeholder.
func load_character(char_name: String) -> void:
	character_name = char_name
	skin_id = ""
	skin_metadata = {}
	skin_scale = 1.0
	var paths := {}
	for part in PART_NAMES:
		paths[part] = "%s/%s/%s.png" % [PARTS_ROOT, char_name, part]
	_apply_part_paths(paths, char_name)


## Semua entri skin dari data/skins.json (array Dictionary).
static func skins_metadata() -> Array:
	if not FileAccess.file_exists(SKINS_PATH):
		push_warning("HumanSkeleton: metadata skin hilang: " + SKINS_PATH)
		return []
	var f := FileAccess.open(SKINS_PATH, FileAccess.READ)
	if f == null:
		push_warning("HumanSkeleton: metadata skin tak terbaca: " + SKINS_PATH)
		return []
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary and parsed.get("skins") is Array:
		return parsed["skins"]
	push_warning("HumanSkeleton: format skins.json tidak valid")
	return []


static func skin_entry(p_skin_id: String) -> Dictionary:
	for entry in skins_metadata():
		if entry is Dictionary and str(entry.get("id", "")) == p_skin_id:
			return entry
	return {}


## Ganti skin dari metadata data/skins.json: HANYA tekstur part yang
## diganti (parts per part), bone/animasi/transform tidak disentuh.
## Entri tanpa parts (mis. canon) diturunkan dari skeleton_character.
## Part yang belum ada -> fallback placeholder slice Heri, ditandai
## is_placeholder + missing_parts. Skin tak dikenal -> false, tampilan
## sebelumnya dipertahankan.
func load_skin(p_skin_id: String) -> bool:
	var entry := skin_entry(p_skin_id)
	if entry.is_empty():
		push_warning("HumanSkeleton: skin tidak dikenal '%s'" % p_skin_id)
		return false
	skin_id = p_skin_id
	skin_metadata = entry
	character_name = str(entry.get("character",
			entry.get("skeleton_character", "heri")))
	skin_scale = float(entry.get("scale", 1.0))
	var paths := {}
	var parts_meta: Variant = entry.get("parts", {})
	for part in PART_NAMES:
		if parts_meta is Dictionary and parts_meta.has(part):
			paths[part] = str(parts_meta[part])
		else:
			paths[part] = "%s/%s/%s.png" % [PARTS_ROOT,
					str(entry.get("skeleton_character", character_name)), part]
	_apply_part_paths(paths, character_name)
	return true


func _apply_part_paths(paths: Dictionary, tint_key: String) -> void:
	missing_parts.clear()
	var parts := {}
	var placeholder: Texture2D = null
	for part in PART_NAMES:
		var path := str(paths.get(part, ""))
		if path != "" and ResourceLoader.exists(path):
			parts[part] = load(path)
		else:
			missing_parts.append(part)
			if placeholder == null and ResourceLoader.exists(PLACEHOLDER_PATH):
				placeholder = load(PLACEHOLDER_PATH)
			parts[part] = placeholder
	is_placeholder = not missing_parts.is_empty()
	set_character(parts)
	var tint: Color = PLACEHOLDER_TINTS.get(tint_key, Color.WHITE) \
			if is_placeholder else Color.WHITE
	for part in PART_NAMES:
		for sprite in _segment_sprites[part]:
			(sprite as Sprite2D).modulate = tint
	if is_placeholder:
		print("HumanSkeleton[%s]: PLACEHOLDER (slice Heri) untuk part %s"
				% [tint_key, ", ".join(missing_parts)])


func _apply_part_texture(part: String, tex: Texture2D) -> void:
	var segments: Array = SEGMENTS[part]
	var union := Rect2()
	for i in segments.size():
		var rect: Rect2 = segments[i][1]
		union = rect if i == 0 else union.merge(rect)
	var tex_size := Vector2(tex.get_width(), tex.get_height())
	var full_canvas := tex_size.y >= 600.0
	for i in segments.size():
		var rect: Rect2 = segments[i][1]
		var region: Rect2
		if full_canvas:
			# Kanvas template: x tengah tekstur = x 0 kanonis.
			var sy := tex_size.y / TEMPLATE_HEIGHT
			var sx := sy # skala seragam; 1 unit kanonis = 1px pada tinggi 640
			region = Rect2(tex_size.x * 0.5 + rect.position.x * sx,
					rect.position.y * sy, rect.size.x * sx, rect.size.y * sy)
		else:
			# Crop pas kotak part: petakan proporsional.
			var rel := (rect.position - union.position) / union.size
			var rel_size := rect.size / union.size
			region = Rect2(rel * tex_size, rel_size * tex_size)
		# Clamp ke batas tekstur (placeholder slice lebih sempit dari rect).
		var clamped := region.intersection(Rect2(Vector2.ZERO, tex_size))
		if clamped.size.x <= 0.0 or clamped.size.y <= 0.0:
			continue
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = clamped
		var sprite: Sprite2D = _segment_sprites[part][i]
		sprite.texture = atlas
		sprite.scale = rect.size / region.size
		var shift := (clamped.get_center() - region.get_center()) \
				* (rect.size / region.size)
		sprite.position = rect.get_center() \
				- (BONES[segments[i][0]][1] as Vector2) + shift


# ---------------------------------------------------------------- animasi
func _build_animations() -> void:
	_anim = AnimationPlayer.new()
	_anim.name = "AnimationPlayer"
	add_child(_anim)
	var lib := AnimationLibrary.new()
	lib.add_animation("idle", _make_idle())
	lib.add_animation("run", _make_run())
	lib.add_animation("hit", _make_hit())
	_anim.add_animation_library("", lib)


func _track(anim: Animation, path: String, keys: Array) -> void:
	var idx := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(idx, NodePath(path))
	anim.track_set_interpolation_type(idx, Animation.INTERPOLATION_LINEAR)
	for key in keys:
		anim.track_insert_key(idx, float(key[0]), key[1])


func _bone_path(bone_name: String, prop: String) -> String:
	var chain: Array[String] = []
	var cur := bone_name
	while cur != "":
		chain.push_front(cur)
		cur = BONES[cur][0]
	return "Skeleton2D/%s:%s" % ["/".join(chain), prop]


func _rot(anim: Animation, bone_name: String, keys: Array) -> void:
	_track(anim, _bone_path(bone_name, "rotation"), keys)


func _hips_pos(anim: Animation, keys: Array) -> void:
	var base := _canon_to_local(BONES["hips"][1])
	var full: Array = []
	for key in keys:
		full.append([key[0], base + (key[1] as Vector2)])
	_track(anim, _bone_path("hips", "position"), full)


func _make_idle() -> Animation:
	var a := Animation.new()
	a.length = 2.0
	a.loop_mode = Animation.LOOP_LINEAR
	_hips_pos(a, [[0.0, Vector2(0, 0)], [1.0, Vector2(0, -5)], [2.0, Vector2(0, 0)]])
	_rot(a, "torso", [[0.0, 0.0], [1.0, 0.025], [2.0, 0.0]])
	_rot(a, "head", [[0.0, 0.0], [1.0, -0.03], [2.0, 0.0]])
	_rot(a, "upper_arm_l", [[0.0, 0.0], [1.0, 0.05], [2.0, 0.0]])
	_rot(a, "upper_arm_r", [[0.0, 0.0], [1.0, -0.05], [2.0, 0.0]])
	_rot(a, "lower_arm_l", [[0.0, 0.0], [1.0, 0.04], [2.0, 0.0]])
	_rot(a, "lower_arm_r", [[0.0, 0.0], [1.0, -0.04], [2.0, 0.0]])
	return a


func _make_run() -> Animation:
	var a := Animation.new()
	a.length = 0.6
	a.loop_mode = Animation.LOOP_LINEAR
	# Kaki berlawanan fase; lengan berlawanan dengan kaki sisi yang sama.
	# Rotasi paha kecil (0.20) agar kaki tidak crossing/split scissor
	# (QC 2026-12-27); langkah dibaca dari knee bend lower_leg.
	_rot(a, "upper_leg_l", [[0.0, 0.20], [0.3, -0.20], [0.6, 0.20]])
	_rot(a, "upper_leg_r", [[0.0, -0.20], [0.3, 0.20], [0.6, -0.20]])
	_rot(a, "lower_leg_l", [[0.0, -0.12], [0.15, -0.55], [0.3, -0.10], [0.45, -0.22], [0.6, -0.12]])
	_rot(a, "lower_leg_r", [[0.0, -0.10], [0.15, -0.22], [0.3, -0.12], [0.45, -0.55], [0.6, -0.10]])
	_rot(a, "upper_arm_l", [[0.0, -0.26], [0.3, 0.26], [0.6, -0.26]])
	_rot(a, "upper_arm_r", [[0.0, 0.26], [0.3, -0.26], [0.6, 0.26]])
	_rot(a, "lower_arm_l", [[0.0, -0.25], [0.3, -0.42], [0.6, -0.25]])
	_rot(a, "lower_arm_r", [[0.0, -0.42], [0.3, -0.25], [0.6, -0.42]])
	_rot(a, "torso", [[0.0, 0.09], [0.3, 0.12], [0.6, 0.09]])
	_rot(a, "head", [[0.0, -0.06], [0.3, -0.09], [0.6, -0.06]])
	_hips_pos(a, [[0.0, Vector2(0, 0)], [0.15, Vector2(0, -10)],
			[0.3, Vector2(0, 0)], [0.45, Vector2(0, -10)], [0.6, Vector2(0, 0)]])
	return a


func _make_hit() -> Animation:
	var a := Animation.new()
	a.length = 0.45
	a.loop_mode = Animation.LOOP_NONE
	_hips_pos(a, [[0.0, Vector2(0, 0)], [0.1, Vector2(-22, 5)],
			[0.28, Vector2(-12, 2)], [0.45, Vector2(0, 0)]])
	_rot(a, "torso", [[0.0, 0.0], [0.1, -0.22], [0.28, 0.05], [0.45, 0.0]])
	_rot(a, "head", [[0.0, 0.0], [0.1, -0.28], [0.28, 0.06], [0.45, 0.0]])
	# Lengan hanya terangkat sedang (QC: 0.45 terlalu lebar/kaku).
	_rot(a, "upper_arm_l", [[0.0, 0.0], [0.1, -0.28], [0.28, -0.10], [0.45, 0.0]])
	_rot(a, "upper_arm_r", [[0.0, 0.0], [0.1, 0.28], [0.28, 0.10], [0.45, 0.0]])
	_rot(a, "lower_arm_l", [[0.0, 0.0], [0.1, -0.15], [0.28, -0.05], [0.45, 0.0]])
	_rot(a, "lower_arm_r", [[0.0, 0.0], [0.1, 0.15], [0.28, 0.05], [0.45, 0.0]])
	_rot(a, "upper_leg_l", [[0.0, 0.0], [0.1, 0.18], [0.45, 0.0]])
	_rot(a, "upper_leg_r", [[0.0, 0.0], [0.1, -0.12], [0.45, 0.0]])
	return a
