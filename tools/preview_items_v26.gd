extends SceneTree
## Preview v0.13.26: ikon 2+3 kotak di grid tas + tray, 3 rasio.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01326"))
	img.save_png("res://previews/v01326/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for h in [1280, 1440, 1600]:
		root.size = Vector2i(720, h)
		var scene: PackedScene = load("res://scenes/main.tscn")
		var main = scene.instantiate()
		main.save_path = "user://preview_v26_save.json"
		root.add_child(main)
		await process_frame
		await process_frame
		main.data["upgrades"] = {"tas": 2, "sepatu": 0, "jubah": 0}
		main.data["inventory_placed"] = [
			{"shape": "pedang", "x": 0, "y": 0, "rot": 0},
			{"shape": "tabung_mana_cair", "x": 3, "y": 0, "rot": 0},
			{"shape": "kain_sutra", "x": 0, "y": 1, "rot": 0},
			{"shape": "dagger", "x": 3, "y": 1, "rot": 0},
			{"shape": "potion", "x": 5, "y": 1, "rot": 0},
			{"shape": "karpet_gulung", "x": 0, "y": 2, "rot": 0},
			{"shape": "botol_anggur", "x": 3, "y": 2, "rot": 0},
			{"shape": "kecil", "x": 5, "y": 2, "rot": 0},
			{"shape": "kotak_perhiasan", "x": 0, "y": 3, "rot": 0},
			{"shape": "sabit", "x": 3, "y": 3, "rot": 0},
			{"shape": "roti", "x": 5, "y": 3, "rot": 0},
			{"shape": "tombak", "x": 0, "y": 4, "rot": 0},
		]
		main.data["inventory_tray"] = ["kotak_kayu_besar", "tameng", "telur_monster", "buku_sihir"]
		main.inv_selected = 2
		main.inv_rot = 0
		main.show_profile()
		await process_frame
		await _shot("backpack-720x%d" % h)
		main.queue_free()
		await process_frame
	quit(0)
