extends SceneTree
## Preview v0.13.44: integrasi audio aganim. Screenshot menu
## (footer versi), dialog bengkel (state BGM cutscene + panel SFX),
## dan pengaturan audio. State musik dicetak untuk bukti log.
func _shot(name: String) -> void:
	for i in 5:
		await process_frame
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01344"))
	img.save_png("res://previews/v01344/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v44_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.cfg_set("language", "id")
	main.show_menu()
	main._refresh_music(1.2)
	print("MUSIC menu=", main.music_state)
	await _shot("menu-audio-aganim-720x1280")
	# Dialog bengkel Stage 11: BGM harus pindah ke cutscene.
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 11
	main.start_stage(11)
	await process_frame
	main._refresh_music(1.2)
	print("MUSIC dialog=", main.music_state,
		" lines=", main.dialog_lines.size())
	await _shot("bengkel-bgm-cutscene-720x1280")
	main._finish_dialog_overlay()
	main.show_settings()
	main._refresh_music(1.2)
	print("MUSIC settings=", main.music_state)
	await _shot("pengaturan-audio-720x1280")
	quit()
