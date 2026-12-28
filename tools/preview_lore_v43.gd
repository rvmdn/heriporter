extends SceneTree
## Preview v0.13.43: parade lore mana tipis + VN Aline bernama.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01343"))
	img.save_png("res://previews/v01343/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v43_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.cfg_set("language", "id")
	root.size = Vector2i(720, 1280)
	# Parade post Stage 11: panel terakhir lore mana tipis.
	main.data["stars"] = {"11": 3}
	main.data["unlocked_stage"] = 11
	main.dialog_lines = main.parade_dialog_lines()
	main.dialog_step = main.dialog_lines.size() - 1
	main.paused = true
	main._render_dialog_overlay()
	await _shot("parade-mana-tipis-720x1280")
	main._finish_dialog_overlay()
	# VN Serikat: Aline memperkenalkan diri (panel pre3).
	main.data["stars"] = {}
	main.start_stage(11)
	await process_frame
	main.dialog_step = 28 + 1 + 2
	main._render_dialog_overlay()
	await _shot("serikat-aline-720x1280")
	main._finish_dialog_overlay()
	quit()
