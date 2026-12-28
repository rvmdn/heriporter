extends SceneTree
## Preview v0.13.38: VN Serikat Pekerja Stage 11 pre
## (interior + portrait Heri/resepsionis + pilihan jawaban).
func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://previews/v01338"))
	img.save_png("res://previews/v01338/%s.png" % name)
	print("SHOT ", name, " ", img.get_size())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	root.size = Vector2i(720, 1280)
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main = scene.instantiate()
	main.save_path = "user://preview_v38_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	main.data["stars"] = {}
	main.data["unlocked_stage"] = 11
	main.start_stage(11)
	await process_frame
	# dialog_lines[0]=T4 gelap; VN mulai indeks 1.
	# pre3 resepsionis menyambut, choice Heri, pre18 kartu,
	# pre20 resi (teks terpanjang), pre24 quest baru.
	for pair in [[3, "serikat-resepsionis-720x1280"],
			[6, "serikat-pilihan-720x1280"],
			[19, "serikat-kartu-720x1280"],
			[21, "serikat-resi-720x1280"],
			[25, "serikat-quest-720x1280"]]:
		main.dialog_step = int(pair[0])
		main._render_dialog_overlay()
		await _shot(str(pair[1]))
	main._finish_dialog_overlay()
	# EN teks terpanjang (pre20) untuk QC tidak terpotong.
	main.cfg_set("language", "en")
	main.data["stars"] = {}
	main.start_stage(11)
	await process_frame
	main.dialog_step = 21
	main._render_dialog_overlay()
	await _shot("serikat-resi-en-720x1280")
	main._finish_dialog_overlay()
	# Rasio tinggi 720x1600: dialog menempel tepi bawah.
	root.size = Vector2i(720, 1600)
	await process_frame
	main.cfg_set("language", "id")
	main.data["stars"] = {}
	main.start_stage(11)
	await process_frame
	main.dialog_step = 3
	main._render_dialog_overlay()
	await _shot("serikat-resepsionis-720x1600")
	main._finish_dialog_overlay()
	quit()
