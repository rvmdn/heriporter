extends SceneTree
## Preview v0.13.42: background bengkel crop manual center (Fufa depan bengkel
## terpusat), panel Fufa 720x1280 + rasio 720x1600.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01342"))
	img.save_png("res://previews/v01342/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v42_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.cfg_set("language", "id")
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 11
	root.size = Vector2i(720, 1280)
	main.start_stage(11)
	await process_frame
	main.dialog_step = 3
	main._render_dialog_overlay()
	await _shot("bengkel-fufa-720x1280")
	main._finish_dialog_overlay()
	root.size = Vector2i(720, 1600)
	await process_frame
	main.data["stars"] = {}
	main.start_stage(11)
	await process_frame
	main.dialog_step = 3
	main._render_dialog_overlay()
	await _shot("bengkel-fufa-720x1600")
	main._finish_dialog_overlay()
	quit()
