extends SceneTree
## Preview v0.13.32: backpack 8x5=40, lv0 terbuka 4x3 tengah
## (pinggir abu-abu gembok) 3 rasio + lv4 terbuka penuh 1280.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01332"))
	img.save_png("res://previews/v01332/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for h in [1280, 1440, 1600]:
		root.size = Vector2i(720, h)
		var scene: PackedScene = load("res://scenes/main.tscn")
		var main = scene.instantiate()
		main.save_path = "user://preview_v32_save.json"
		root.add_child(main)
		await process_frame
		await process_frame
		main.data["upgrades"] = {"tas": 0, "sepatu": 0, "jubah": 0}
		main.data["inventory_placed"] = [
			{"shape": "pedang", "x": 2, "y": 1, "rot": 0},
			{"shape": "potion", "x": 5, "y": 1, "rot": 0},
			{"shape": "dagger", "x": 2, "y": 2, "rot": 0},
			{"shape": "surat", "x": 4, "y": 2, "rot": 0},
			{"shape": "roti", "x": 5, "y": 2, "rot": 0},
			{"shape": "karpet_gulung", "x": 2, "y": 3, "rot": 0},
			{"shape": "kecil", "x": 5, "y": 3, "rot": 0},
		]
		main.data["inventory_tray"] = ["kotak_kayu_besar", "tameng", "telur_monster", "buku_sihir"]
		main.inv_selected = 0
		main.inv_rot = 0
		main.show_profile()
		await process_frame
		await _shot("backpack-lv0-720x%d" % h)
		main.data["inventory_tray"] = ["kotak_kayu_besar", "tameng", "telur_monster", "buku_sihir", "potion", "pedang", "tabung_mana_cair", "sabit", "kristal"]
		main.inv_selected = 1
		main.show_guild()
		await process_frame
		await _shot("serikat-720x%d" % h)
		if h == 1280:
			main.data["upgrades"] = {"tas": 4, "sepatu": 0, "jubah": 0}
			main.data["inventory_placed"] = [
				{"shape": "tombak", "x": 0, "y": 0, "rot": 0},
				{"shape": "tabung_mana_cair", "x": 4, "y": 0, "rot": 0},
				{"shape": "potion", "x": 7, "y": 0, "rot": 0},
				{"shape": "cangkul", "x": 0, "y": 1, "rot": 0},
				{"shape": "pedang", "x": 3, "y": 1, "rot": 0},
				{"shape": "pistol_mana", "x": 6, "y": 1, "rot": 0},
				{"shape": "kecil", "x": 1, "y": 2, "rot": 0},
				{"shape": "surat", "x": 2, "y": 2, "rot": 0},
				{"shape": "dagger", "x": 3, "y": 2, "rot": 0},
				{"shape": "roti", "x": 5, "y": 2, "rot": 0},
				{"shape": "bunga", "x": 7, "y": 2, "rot": 0},
				{"shape": "akar_mandragora", "x": 0, "y": 3, "rot": 0},
				{"shape": "palu_perang", "x": 3, "y": 3, "rot": 0},
				{"shape": "sabit", "x": 6, "y": 3, "rot": 0},
				{"shape": "kristal", "x": 2, "y": 4, "rot": 0},
				{"shape": "botol_anggur", "x": 5, "y": 4, "rot": 0},
			]
			main.data["inventory_tray"] = ["telur_naga", "peti_kerajaan", "tong_anggur", "patung"]
			main.show_profile()
			await process_frame
			await _shot("backpack-lv4-720x1280")
		main.queue_free()
		await process_frame
	quit(0)
