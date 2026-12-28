extends SceneTree
## Preview v0.13.33: title menu + story chapter lanjutan.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01333"))
	img.save_png("res://previews/v01333/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v33_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.show_menu()
	await _shot("title-menu-720x1280")
	for seg in ["ch2", "ch3", "ch4", "ch5_open", "ch6", "ch7",
			"isekai_open", "isekai_gate"]:
		main.show_intro(seg)
		await _shot("story-%s-720x1280" % seg)
		if seg == "isekai_gate":
			main.intro_panel = 1
			main._show_intro_panel()
			await _shot("story-isekai_gate-heri-720x1280")
	main.data["inventory_tray"] = ["kotak_kayu_besar", "tameng",
		"telur_monster", "buku_sihir", "potion", "pedang",
		"tabung_mana_cair", "sabit", "kristal"]
	main.inv_selected = 1
	main.show_guild()
	await _shot("serikat-720x1280")
	quit()
