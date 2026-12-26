extends SceneTree
## Smoke test fondasi skeleton manusia bersama.
##   godot --headless --path . --script tests/skeleton_smoke_test.gd
## Keluar kode 1 bila ada kegagalan. Tidak menyentuh gameplay main.gd.

var passed := 0
var failed := 0


func check(name: String, cond: bool) -> void:
	if cond:
		passed += 1
		print("PASS  ", name)
	else:
		failed += 1
		print("FAIL  ", name)


func _init() -> void:
	_run.call_deferred()


func _make(char_name: String) -> HumanSkeleton:
	var h := HumanSkeleton.new()
	h.load_character(char_name)
	root.add_child(h)
	return h


func _run() -> void:
	var chars := {}
	for char_name in ["heri", "laras", "bram"]:
		chars[char_name] = _make(char_name)
	await process_frame
	await process_frame

	# 1. Skeleton sama persis untuk 3 karakter: nama + posisi kanonis bone.
	var ref_names: Array = chars["heri"].bone_names()
	var ref_pos: Dictionary = chars["heri"].bone_canon_positions()
	check("11 bone (hips/torso/head/arm x4/leg x4)", ref_names.size() == 11)
	for char_name in ["laras", "bram"]:
		check("bone names identik: %s" % char_name,
				chars[char_name].bone_names() == ref_names)
		var pos: Dictionary = chars[char_name].bone_canon_positions()
		var same := true
		for bone_name in ref_pos:
			if (pos[bone_name] as Vector2).distance_to(ref_pos[bone_name]) > 0.01:
				same = false
		check("posisi bone kanonis identik: %s" % char_name, same)

	# 2. Posisi bone sesuai template kanonis yang dikunci user.
	var expect := {
		"hips": Vector2(0, 370), "torso": Vector2(0, 352),
		"head": Vector2(0, 182),
		"upper_arm_l": Vector2(88, 212), "lower_arm_l": Vector2(105, 315),
		"upper_arm_r": Vector2(-88, 212), "lower_arm_r": Vector2(-105, 315),
		"upper_leg_l": Vector2(42, 370), "lower_leg_l": Vector2(48, 500),
		"upper_leg_r": Vector2(-42, 370), "lower_leg_r": Vector2(-48, 500),
	}
	var template_ok := true
	for bone_name in expect:
		if (ref_pos[bone_name] as Vector2).distance_to(expect[bone_name]) > 0.01:
			template_ok = false
			print("  bone %s di %s, harap %s" % [bone_name, ref_pos[bone_name], expect[bone_name]])
	check("posisi bone = template kanonis 640", template_ok)

	# 3. Animasi idle/run/hit ada dan punya track.
	var anim: AnimationPlayer = chars["heri"].animation_player()
	for anim_name in ["idle", "run", "hit"]:
		check("animasi '%s' ada" % anim_name, anim.has_animation(anim_name))
		if anim.has_animation(anim_name):
			check("animasi '%s' punya track" % anim_name,
					anim.get_animation(anim_name).get_track_count() >= 5)

	# 4. Ganti part tidak mengubah bone (nama, posisi, rotasi).
	var before_pos: Dictionary = chars["heri"].bone_canon_positions()
	var img := Image.create(190, 205, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 0, 1, 1))
	var dummy := ImageTexture.create_from_image(img)
	chars["heri"].set_character({"head": dummy, "torso": dummy})
	await process_frame
	var after_pos: Dictionary = chars["heri"].bone_canon_positions()
	var untouched := true
	for bone_name in before_pos:
		if (after_pos[bone_name] as Vector2).distance_to(before_pos[bone_name]) > 0.01:
			untouched = false
		if absf(chars["heri"].bone(bone_name).rotation) > 0.0001:
			untouched = false
	check("set_character tidak mengubah bone", untouched)

	# 5. Placeholder ditandai jujur selama assets/skeleton_v4 belum ada.
	for char_name in ["heri", "laras", "bram"]:
		var h: HumanSkeleton = chars[char_name]
		var dir_exists := DirAccess.dir_exists_absolute(
				ProjectSettings.globalize_path("res://assets/skeleton_v4/" + char_name))
		if dir_exists:
			check("%s: part asli terpasang (bukan placeholder)" % char_name,
					not h.is_placeholder)
		else:
			check("%s: placeholder slice Heri ditandai" % char_name,
					h.is_placeholder and h.missing_parts.size() == 6)

	# 6. Run: kaki berlawanan fase; hit: torso miring mundur.
	var runner: HumanSkeleton = chars["laras"]
	runner.play("run")
	runner.animation_player().seek(0.0, true)
	check("run t=0 kaki berlawanan fase",
			runner.bone("upper_leg_l").rotation > 0.15
			and runner.bone("upper_leg_r").rotation < -0.15)
	check("run t=0 lengan berlawanan kaki sesisi",
			runner.bone("upper_arm_l").rotation < -0.2)
	runner.animation_player().seek(0.3, true)
	check("run t=0.3 fase kaki bertukar",
			runner.bone("upper_leg_l").rotation < -0.15
			and runner.bone("upper_leg_r").rotation > 0.15)
	runner.play("hit")
	runner.animation_player().seek(0.1, true)
	check("hit t=0.1 torso miring mundur", runner.bone("torso").rotation < -0.15)
	runner.play("idle")
	runner.animation_player().seek(1.0, true)
	check("idle t=1 hips bob naik", runner.bone("hips").position.y < -270.0)

	# 7. Scene .tscn bisa diinstansiasi dan membangun skeleton yang sama.
	var scene: PackedScene = load("res://scenes/human_skeleton.tscn")
	check("scenes/human_skeleton.tscn termuat", scene != null)
	if scene:
		var inst: Node = scene.instantiate()
		root.add_child(inst)
		await process_frame
		check("scene membangun 11 bone",
				inst is HumanSkeleton and inst.bone_names().size() == 11)

	# 8. Metadata skin (data/skins.json) valid + load_skin hanya ganti part.
	var skins := HumanSkeleton.skins_metadata()
	check("skins.json terbaca, >=8 entri", skins.size() >= 8)
	var ids := {}
	var meta_ok := true
	for entry in skins:
		if not (entry is Dictionary) or ids.has(str(entry.get("id", ""))):
			meta_ok = false
			continue
		ids[str(entry["id"])] = entry
		if str(entry["id"]) == "canon":
			continue # entri canon lama: outfits/overrides, tanpa parts
		for field in ["label_id", "label_en", "character", "palette",
				"hair", "costume", "accessory", "parts", "status"]:
			if not entry.has(field):
				meta_ok = false
				print("  skin %s tanpa field %s" % [entry["id"], field])
		var parts: Variant = entry.get("parts", {})
		if parts is Dictionary:
			for part in HumanSkeleton.PART_NAMES:
				if not parts.has(part):
					meta_ok = false
					print("  skin %s tanpa part %s" % [entry["id"], part])
				elif str(entry.get("status", "")) == "ready" \
						and not ResourceLoader.exists(str(parts[part])):
					meta_ok = false
					print("  skin ready %s part hilang: %s"
							% [entry["id"], parts[part]])
	check("metadata skin valid (field+6 part, ready=ada di disk)", meta_ok)
	for skin_id in ["porter_isekai", "porter_desa", "kurir_bumi", "kolor", "penjaga",
			"wanita_desa", "anak_desa", "laras_default", "bram_default"]:
		check("skin '%s' ada di metadata" % skin_id, ids.has(skin_id))
	check("kolor ready (kaos+celana pendek, part nyata)",
			str(ids.get("kolor", {}).get("status", "")) == "ready")
	check("anak_desa scale metadata 0.65",
			absf(float(ids.get("anak_desa", {}).get("scale", 0.0)) - 0.65) < 0.001)

	# load_skin berurutan pada instance yang sama: bone+animasi identik.
	var skinned := HumanSkeleton.new()
	root.add_child(skinned)
	await process_frame
	var bone_ref: Array = skinned.bone_names()
	var pos_ref: Dictionary = skinned.bone_canon_positions()
	var anim_ref := {}
	for anim_name in ["idle", "run", "hit"]:
		anim_ref[anim_name] = skinned.animation_player() \
				.get_animation(anim_name).get_track_count()
	for skin_id in ["porter_isekai", "porter_desa", "kurir_bumi", "kolor", "penjaga",
			"wanita_desa", "anak_desa"]:
		check("load_skin '%s' berhasil" % skin_id, skinned.load_skin(skin_id))
		check("skin_id tercatat: %s" % skin_id, skinned.skin_id == skin_id)
		var pos: Dictionary = skinned.bone_canon_positions()
		var same := skinned.bone_names() == bone_ref
		for bone_name in pos_ref:
			if (pos[bone_name] as Vector2).distance_to(pos_ref[bone_name]) > 0.01:
				same = false
		check("bone identik setelah load_skin %s" % skin_id, same)
		var anim_same := true
		for anim_name in anim_ref:
			if not skinned.animation_player().has_animation(anim_name) \
					or skinned.animation_player().get_animation(anim_name) \
							.get_track_count() != anim_ref[anim_name]:
				anim_same = false
		check("animasi identik setelah load_skin %s" % skin_id, anim_same)
		if str(ids[skin_id].get("status", "")) == "ready":
			check("%s: part asli (bukan placeholder)" % skin_id,
					not skinned.is_placeholder)
		else:
			check("%s: fallback placeholder jujur" % skin_id,
					skinned.is_placeholder and skinned.missing_parts.size() == 6)
	check("skin_scale anak_desa 0.65 dari metadata",
			absf(skinned.skin_scale - 0.65) < 0.001)
	check("load_skin tak dikenal -> false, skin lama dipertahankan",
			not skinned.load_skin("tidak_ada") and skinned.skin_id == "anak_desa")

	print("SKELETON SMOKE: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
