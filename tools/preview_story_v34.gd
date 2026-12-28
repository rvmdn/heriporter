extends SceneTree
## Preview v0.13.34: dialog keponakan natural + gerbang normal.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01334"))
	img.save_png("res://previews/v01334/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v34_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.show_intro("ch3")
	await _shot("story-ch3-720x1280")
	main.show_intro("isekai_gate")
	await _shot("story-isekai_gate-720x1280")
	for i in [1, 2, 4]:
		main.intro_panel = i
		main._show_intro_panel()
		await _shot("story-isekai_gate-p%d-720x1280" % (i + 1))
	quit()
