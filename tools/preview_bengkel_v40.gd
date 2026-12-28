extends SceneTree
## Preview v0.13.40: scene bengkel Joyo-Fufa dialog kepala
## ekspresi + bingkai chatbox, jembatan desa->kota->Serikat.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01340"))
	img.save_png("res://previews/v01340/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v40_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 11
	main.start_stage(11)
	await process_frame
	# Indeks: 0 narasi, 3 Fufa, 17 Fufa senang, 20 pilihan
	# Jok/Mul, 23 Joyo mikir titip ukiran, 27 Heri berangkat,
	# 28 T4 gelap, 31 VN Serikat resepsionis.
	for pair in [[0, "bengkel-narasi-720x1280"],
			[3, "bengkel-fufa-720x1280"],
			[17, "bengkel-fufa-senang-720x1280"],
			[20, "bengkel-pilihan-720x1280"],
			[23, "bengkel-joyo-titip-720x1280"],
			[27, "bengkel-berangkat-720x1280"],
			[28, "transisi-kota-720x1280"],
			[31, "serikat-sampai-720x1280"]]:
		main.dialog_step = int(pair[0])
		main._render_dialog_overlay()
		await _shot(str(pair[1]))
	main._finish_dialog_overlay()
	main.cfg_set("language", "en")
	main.data["stars"] = {}
	main.start_stage(11)
	await process_frame
	main.dialog_step = 23
	main._render_dialog_overlay()
	await _shot("bengkel-joyo-en-720x1280")
	main._finish_dialog_overlay()
	root.size = Vector2i(720, 1600)
	await process_frame
	main.cfg_set("language", "id")
	main.data["stars"] = {}
	main.start_stage(11)
	await process_frame
	main.dialog_step = 3
	main._render_dialog_overlay()
	await _shot("bengkel-fufa-720x1600")
	main._finish_dialog_overlay()
	quit()
