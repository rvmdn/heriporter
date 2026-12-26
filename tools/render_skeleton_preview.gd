extends SceneTree
## Render bukti fondasi skeleton manusia ke PNG:
## baris atas 3 karakter berdampingan (idle), lalu strip 3 baris
## (Heri/Laras/Bram) x frame idle/run/hit — animasi yang sama persis
## untuk ketiganya. Garis cyan = rantai bone anatomis (bahu->siku->
## wrist, hip->knee->ankle, hips->torso->head).
##
## Jalankan (butuh display; headless tidak merender):
##   xvfb-run -a ~/workspace/toolchains/godot-4.8/Godot_v4.8-stable_linux.x86_64 \
##     --path . --script tools/render_skeleton_preview.gd
## Output: previews/skeleton-preview.png
## Karakter tanpa assets/skeleton_v4/<nama>/ memakai PLACEHOLDER slice
## Heri (tint berbeda) dan dilabeli apa adanya di gambar.

const OUT := "res://previews/skeleton-preview.png"
const W := 1800
const H := 1640


class BoneOverlay:
	extends Node2D
	var targets: Array = [] # HumanSkeleton

	func _process(_delta: float) -> void:
		queue_redraw()

	func _pt(h: HumanSkeleton, bone_name: String, local: Vector2) -> Vector2:
		return to_local(h.bone(bone_name).global_transform * local)

	func _chain(h: HumanSkeleton, points: Array) -> void:
		for i in points.size() - 1:
			draw_line(points[i], points[i + 1], Color(0.2, 0.9, 1.0, 0.55), 3.0)
		for p in points:
			draw_circle(p, 5.0, Color(0.2, 0.9, 1.0, 0.85))

	func _draw() -> void:
		for h in targets:
			# Tulang belakang: hips -> belt(torso) -> bahu tengah -> dagu -> puncak
			_chain(h, [
				_pt(h, "hips", Vector2.ZERO),
				_pt(h, "torso", Vector2.ZERO),
				_pt(h, "torso", Vector2(0, -140)), # bahu tengah y212
				_pt(h, "head", Vector2.ZERO),
				_pt(h, "head", Vector2(0, -182)),
			])
			# Lengan mengikuti bahu -> siku -> wrist (bukan diagonal ke hips)
			for side in ["l", "r"]:
				var sx := 1.0 if side == "l" else -1.0
				_chain(h, [
					_pt(h, "torso", Vector2(0, -140)),
					_pt(h, "upper_arm_" + side, Vector2.ZERO),
					_pt(h, "lower_arm_" + side, Vector2.ZERO),
					_pt(h, "lower_arm_" + side, Vector2(-5.0 * sx, 90)),
				])
				_chain(h, [
					_pt(h, "hips", Vector2.ZERO),
					_pt(h, "upper_leg_" + side, Vector2.ZERO),
					_pt(h, "lower_leg_" + side, Vector2.ZERO),
					_pt(h, "lower_leg_" + side, Vector2(4.0 * sx, 100)),
				])


func _init() -> void:
	_run.call_deferred()


func _label(text: String, pos: Vector2, size: int = 30) -> void:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	root.add_child(l)


func _spawn(char_name: String, pos: Vector2, scale_factor: float,
		anim_name: String, t: float, overlay: BoneOverlay) -> HumanSkeleton:
	var h := HumanSkeleton.new()
	h.load_character(char_name)
	h.position = pos
	h.scale = Vector2.ONE * scale_factor
	root.add_child(h)
	h.play(anim_name)
	h.animation_player().seek(t, true)
	h.animation_player().pause()
	overlay.targets.append(h)
	return h


func _run() -> void:
	# Matikan stretch expand proyek agar koordinat preview = piksel PNG.
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(W, H)
	RenderingServer.set_default_clear_color(Color(0.13, 0.12, 0.16))
	var overlay := BoneOverlay.new()
	overlay.z_index = 100
	root.add_child(overlay)

	_label("SKELETON MANUSIA BERSAMA — template 640, animasi sekali untuk semua", Vector2(40, 24), 34)
	var names := ["heri", "laras", "bram"]
	for i in names.size():
		var x := 320.0 + i * 580.0
		var h := _spawn(names[i], Vector2(x, 700), 0.9, "idle", 0.5, overlay)
		var tag := "  [PLACEHOLDER slice Heri]" if h.is_placeholder else ""
		_label(names[i].to_upper() + tag, Vector2(x - 60, 716), 30)

	# Strip 3 baris: animasi identik, part berbeda.
	var strip := [
		["idle", 0.0], ["idle", 1.0],
		["run", 0.0], ["run", 0.15], ["run", 0.3], ["run", 0.45],
		["hit", 0.1], ["hit", 0.28],
	]
	for i in strip.size():
		_label("%s %.2f" % [strip[i][0], strip[i][1]],
				Vector2(215.0 + i * 200.0, 778), 24)
	for row in names.size():
		var ground_y := 1055.0 + row * 265.0
		_label(names[row].to_upper(), Vector2(40, ground_y - 130), 30)
		for i in strip.size():
			_spawn(names[row], Vector2(275.0 + i * 200.0, ground_y),
					0.36, strip[i][0], strip[i][1], overlay)

	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(ProjectSettings.globalize_path(OUT))
	print("preview -> %s (err=%d, %dx%d)" % [OUT, err, img.get_width(), img.get_height()])
	quit(0 if err == OK else 1)
