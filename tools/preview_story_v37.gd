extends SceneTree
## Preview v0.13.37: Stage 19 pre2-pre4 logika titip segel Velyn.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01337"))
	img.save_png("res://previews/v01337/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v37_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	# Stage 19 pre ID: pre2 Velyn menitipkan, pre3 Heri bertanya,
	# pre4 alasan rute suplai + antar ke tangan Velyn di dalam.
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 20
	main.start_stage(19)
	await process_frame
	for step in [1, 2, 3]:
		main.dialog_step = step
		main._render_dialog_overlay()
		await _shot("stage19-pre%d-velyn-segel-720x1280" % (step + 1))
	main._finish_dialog_overlay()
	# EN pre4 (teks terpanjang) untuk QC teks utuh tidak terpotong.
	main.cfg_set("language", "en")
	main.data["stars"] = {}
	main.start_stage(19)
	await process_frame
	main.dialog_step = 3
	main._render_dialog_overlay()
	await _shot("stage19-pre4-velyn-seal-en-720x1280")
	main._finish_dialog_overlay()
	quit()
