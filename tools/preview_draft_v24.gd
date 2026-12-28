extends SceneTree
## Preview v0.13.24: bingkai kartu skill utuh, 3 rasio.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01324"))
	img.save_png("res://previews/v01324/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for h in [1280, 1440, 1600]:
		root.size = Vector2i(720, h)
		var scene: PackedScene = load("res://scenes/main.tscn")
		var main = scene.instantiate()
		main.save_path = "user://preview_v24_save.json"
		root.add_child(main)
		await process_frame
		await process_frame
		main.data["pending_levelups"] = 1
		main.show_draft("menu")
		await process_frame
		await _shot("draft-720x%d" % h)
		main._close_draft_overlay()
		main.show_profile()
		await process_frame
		await _shot("profile-720x%d" % h)
		main.queue_free()
		await process_frame
	quit(0)
