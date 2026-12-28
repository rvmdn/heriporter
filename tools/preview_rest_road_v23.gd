extends SceneTree
## Preview v0.13.23: cutscene istirahat + jalan bumi, 3 rasio.
## xvfb-run godot --path . --script tools/preview_rest_road_v23.gd

func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01323"))
	img.save_png("res://previews/v01323/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	for h in [1280, 1440, 1600]:
		root.size = Vector2i(720, h)
		var scene: PackedScene = load("res://scenes/main.tscn")
		var main = scene.instantiate()
		main.save_path = "user://preview_v23_save.json"
		root.add_child(main)
		await process_frame
		await process_frame
		main.start_stage(14)
		await process_frame
		await process_frame
		main.run_stamina = 30.0
		main.show_rest()
		await process_frame
		await _shot("rest-720x%d" % h)
		# tutup rest lewat tombol Lanjut antar (tap nyata tengah tombol)
		var pos: Vector2 = root.get_canvas_transform() * Vector2(360, 958)
		for pressed in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pressed
			ev.position = pos
			ev.global_position = pos
			root.push_input(ev)
			await process_frame
		print("REST_CLOSED paused=", main.paused)
		main.data["pending_levelups"] = 1
		main.show_draft("menu")
		await process_frame
		await _shot("draft-720x%d" % h)
		main._close_draft_overlay()
		main.show_profile()
		await process_frame
		await _shot("profile-720x%d" % h)
		main.data["mount_owned"] = ["kuda"]
		main.data["mount_equipped"] = "kuda"
		main.start_stage(11)
		await process_frame
		await process_frame
		print("MOUNT_HITBOX ", main.collision_lateral())
		await _shot("mount_kuda-720x%d" % h)
		main.data["mount_equipped"] = "none"
		main.start_stage(2)
		await process_frame
		await process_frame
		await _shot("road_real-720x%d" % h)
		main.queue_free()
		await process_frame
	quit(0)
