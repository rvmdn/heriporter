extends SceneTree
## Preview v0.13.35: audit dialog humanis tahu situasi.
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01335"))
	img.save_png("res://previews/v01335/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v35_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.show_intro("ch3")
	main.intro_panel = 4
	main._show_intro_panel()
	await _shot("story-ch3-ipar-720x1280")
	main.intro_panel = 5
	main._show_intro_panel()
	await _shot("story-ch3-truk-720x1280")
	main.show_intro("ch6")
	main.intro_panel = 2
	main._show_intro_panel()
	await _shot("story-ch6-cita-720x1280")
	main.show_intro("isekai_open")
	main.intro_panel = 1
	main._show_intro_panel()
	await _shot("story-isekai-status-720x1280")
	main.show_intro("isekai_gate")
	main.intro_panel = 10
	main._show_intro_panel()
	await _shot("story-gate-roti-720x1280")
	quit()
