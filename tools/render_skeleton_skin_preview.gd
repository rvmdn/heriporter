extends SceneTree
## Render bukti skin metadata-based + 4 karakter utama.
##   xvfb-run -a <godot> --path . --script tools/render_skeleton_skin_preview.gd -- skin
##     -> previews/skeleton-skin-preview.png
##        baris atas 3 skin Heri (porter_isekai/kurir_bumi/kolor),
##        strip 3 baris skin x idle/run/hit, animasi sama persis.
##        kolor = kaos+celana pendek sopan, part nyata.
##   ... -- utama
##     -> previews/skeleton-utama-preview.png
##        baris atas Heri/penjaga/wanita_desa/anak_desa (anak skala
##        metadata 0.65), strip 4 baris x idle/run/hit animasi sama.
## Skin dimuat lewat HumanSkeleton.load_skin (data/skins.json); hanya
## part yang berganti, bone+animasi identik (garis cyan = rantai bone).

const W := 1800


class BoneOverlay:
	extends Node2D
	var targets: Array = []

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
			_chain(h, [
				_pt(h, "hips", Vector2.ZERO),
				_pt(h, "torso", Vector2.ZERO),
				_pt(h, "torso", Vector2(0, -140)),
				_pt(h, "head", Vector2.ZERO),
				_pt(h, "head", Vector2(0, -182)),
			])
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


func _spawn(skin_id: String, pos: Vector2, base_scale: float,
		anim_name: String, t: float, overlay: BoneOverlay) -> HumanSkeleton:
	var h := HumanSkeleton.new()
	if not h.load_skin(skin_id):
		push_error("skin tidak dikenal: " + skin_id)
	h.position = pos
	h.scale = Vector2.ONE * base_scale * h.skin_scale
	root.add_child(h)
	h.play(anim_name)
	h.animation_player().seek(t, true)
	h.animation_player().pause()
	overlay.targets.append(h)
	return h


func _tag(h: HumanSkeleton) -> String:
	if str(h.skin_metadata.get("status", "")) == "blocked":
		return "  [BLOCKED - placeholder]"
	if h.is_placeholder:
		return "  [PLACEHOLDER]"
	return ""


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[0] if args.size() > 0 else "skin"
	var skin_ids: Array[String]
	var title: String
	var out_path: String
	if mode == "utama":
		skin_ids = ["porter_isekai", "penjaga", "wanita_desa", "anak_desa"]
		title = "4 KARAKTER UTAMA - satu skeleton, animasi sama (anak skala 0,65)"
		out_path = "res://previews/skeleton-utama-preview.png"
	else:
		skin_ids = ["porter_isekai", "kurir_bumi", "kolor"]
		title = "SKIN HERI metadata-based - ganti part saja, bone+animasi identik"
		out_path = "res://previews/skeleton-skin-preview.png"
	var n := skin_ids.size()
	var top_scale := 0.9 if n <= 3 else 0.68
	var top_ground := 700.0 if n <= 3 else 560.0
	var strip_top := top_ground + 78.0
	var height := int(strip_top + 40.0 + n * 265.0 + 30.0)

	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(W, height)
	RenderingServer.set_default_clear_color(Color(0.13, 0.12, 0.16))
	var overlay := BoneOverlay.new()
	overlay.z_index = 100
	root.add_child(overlay)

	_label(title, Vector2(40, 24), 34)
	for i in n:
		var x := W * (float(i) + 0.5) / float(n)
		var h := _spawn(skin_ids[i], Vector2(x, top_ground), top_scale,
				"idle", 0.5, overlay)
		var label := str(h.skin_metadata.get("label_id", skin_ids[i]))
		_label("%s (%s)%s" % [label, skin_ids[i], _tag(h)],
				Vector2(clampf(x - 230, 16, W - 500), top_ground + 16), 24)

	var strip := [
		["idle", 0.0], ["idle", 1.0],
		["run", 0.0], ["run", 0.15], ["run", 0.3], ["run", 0.45],
		["hit", 0.1], ["hit", 0.28],
	]
	for i in strip.size():
		_label("%s %.2f" % [strip[i][0], strip[i][1]],
				Vector2(215.0 + i * 200.0, strip_top), 24)
	for row in n:
		var ground_y := strip_top + 40.0 + 235.0 + row * 265.0
		var entry := HumanSkeleton.skin_entry(skin_ids[row])
		var row_label := str(entry.get("label_id", skin_ids[row])).to_upper()
		if row_label.length() > 12:
			row_label = skin_ids[row].to_upper()
		_label(row_label, Vector2(24, ground_y - 130), 22)
		for i in strip.size():
			_spawn(skin_ids[row], Vector2(275.0 + i * 200.0, ground_y),
					0.36, strip[i][0], strip[i][1], overlay)

	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(ProjectSettings.globalize_path(out_path))
	print("preview -> %s (err=%d, %dx%d)" % [out_path, err,
			img.get_width(), img.get_height()])
	quit(0 if err == OK else 1)
