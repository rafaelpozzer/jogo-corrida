extends Node
## Verificação visual. Uso: godot --path jogo -- --captura=PASTA
## Passa por cada Marker3D do grupo "camera_captura", salva um PNG e mede o desempenho.

const QUADROS_AQUECIMENTO := 60
const SEGUNDOS_MEDICAO := 2.0


func _ready() -> void:
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--captura="):
			_executar.call_deferred(argumento.trim_prefix("--captura="))


func _executar(pasta: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var metodo := RenderingServer.get_current_rendering_method()
	var camera := Camera3D.new()
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)
	var medidas := {}
	var erros := 0
	for marcador: Marker3D in get_tree().get_nodes_in_group("camera_captura"):
		camera.global_transform = marcador.global_transform
		camera.make_current()
		for i in QUADROS_AQUECIMENTO:
			await get_tree().process_frame
		medidas[marcador.name] = await _medir()
		await RenderingServer.frame_post_draw
		var arquivo := pasta.path_join("%s_%s.png" % [marcador.name, metodo])
		if get_viewport().get_texture().get_image().save_png(arquivo) != OK:
			push_error("Falha ao salvar " + arquivo)
			erros += 1
	if medidas.is_empty():
		push_error("Nenhuma camera no grupo camera_captura")
		erros += 1
	var saida := FileAccess.open(pasta.path_join("medidas_%s.json" % metodo), FileAccess.WRITE)
	if saida == null:
		erros += 1
	else:
		saida.store_string(JSON.stringify({
			"video": RenderingServer.get_video_adapter_name(),
			"resolucao": str(get_viewport().get_visible_rect().size),
			"cameras": medidas,
		}, "\t"))
		saida.close()
	print("CAPTURA ", metodo, " ", JSON.stringify(medidas))
	get_tree().quit(1 if erros > 0 else 0)


func _medir() -> Dictionary:
	var inicio := Time.get_ticks_usec()
	var quadros := 0
	while Time.get_ticks_usec() - inicio < SEGUNDOS_MEDICAO * 1e6:
		await get_tree().process_frame
		quadros += 1
	return {
		"fps_sem_vsync": roundi(quadros * 1e6 / (Time.get_ticks_usec() - inicio)),
		"draw_calls": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		"triangulos": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	}
