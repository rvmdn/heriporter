extends SceneTree
## Preview v0.13.25: ikon 1 kotak di grid tas + tray, 3 rasio.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01325"))
	img.save_png("res://previews/v01325/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for h in [1280, 1440, 1600]:
		root.size = Vector2i(720, h)
		var scene: PackedScene = load("res://scenes/main.tscn")
		var main = scene.instantiate()
		main.save_path = "user://preview_v25_save.json"
		root.add_child(main)
		await process_frame
		await process_frame
		main.data["upgrades"] = {"tas": 2, "sepatu": 0, "jubah": 0}
		main.data["inventory_placed"] = [
			{"shape": "kecil", "x": 0, "y": 0, "rot": 0},
			{"shape": "potion", "x": 1, "y": 0, "rot": 0},
			{"shape": "surat", "x": 2, "y": 0, "rot": 0},
			{"shape": "kristal", "x": 3, "y": 0, "rot": 0},
			{"shape": "bunga", "x": 0, "y": 1, "rot": 0},
			{"shape": "kantong_koin", "x": 1, "y": 1, "rot": 0},
			{"shape": "roti", "x": 2, "y": 1, "rot": 0},
			{"shape": "pedang", "x": 4, "y": 0, "rot": 1},
		]
		main.data["inventory_tray"] = ["potion", "surat", "roti", "dagger"]
		main.inv_selected = 0
		main.show_profile()
		await process_frame
		await _shot("backpack-720x%d" % h)
		main.queue_free()
		await process_frame
	quit(0)
