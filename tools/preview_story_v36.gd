extends SceneTree
## Preview v0.13.36: cutscene teks Stage 1-20 + transisi gelap T1-T8.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01336"))
	img.save_png("res://previews/v01336/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v36_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	# T1 malam pertama (panel terpanjang)
	main.show_intro("t1_night")
	main.intro_panel = 1
	main._show_intro_panel()
	await _shot("t1-malam-pertama-720x1280")
	# Stage 6 pre (lewati T3 gelap -> dialog tabib)
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 20
	main.start_stage(6)
	await process_frame
	main.dialog_step = 1
	main._render_dialog_overlay()
	await _shot("stage6-pre-tabib-720x1280")
	# Stage 11 Serikat: kurir senior ajarkan baca resi (T4+pre4)
	main.start_stage(11)
	await process_frame
	main.dialog_step = 4
	main._render_dialog_overlay()
	await _shot("stage11-serikat-resi-720x1280")
	# Stage 14 post: surat wanita desa (festival/party)
	main.data["stars"] = {"14": 3}
	main.start_stage(14)
	await process_frame
	main.show_dialog_overlay(main.stage_dialog_title(14, "post"),
		main.stage_post_lines(14), Callable(),
		main.stage_dialog_skip_key(14, "post"))
	main.dialog_step = 2
	main._render_dialog_overlay()
	await _shot("stage14-surat-desa-720x1280")
	# Stage 16 sabotase: Heri bongkar cap ganda
	main.data["stars"] = {"16": 3}
	main.start_stage(16)
	await process_frame
	main.show_dialog_overlay(main.stage_dialog_title(16, "post"),
		main.stage_post_lines(16), Callable(),
		main.stage_dialog_skip_key(16, "post"))
	main.dialog_step = 13
	main._render_dialog_overlay()
	await _shot("stage16-sabotase-cap-720x1280")
	# Stage 19 Velyn memberi segel
	main.data["stars"] = {}
	main.start_stage(19)
	await process_frame
	main.dialog_step = 1
	main._render_dialog_overlay()
	await _shot("stage19-velyn-segel-720x1280")
	main._finish_dialog_overlay()
	# T1 di rasio lebih tinggi
	for h in [1440, 1600]:
		root.size = Vector2i(720, h)
		await process_frame
		await process_frame
		main.show_intro("t1_night")
		main.intro_panel = 1
		main._show_intro_panel()
		await _shot("t1-malam-pertama-720x%d" % h)
	quit()
