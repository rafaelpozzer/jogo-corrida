extends Node
## Verificação visual. Uso: tools/capturar.sh
## O piloto automático dirige; cada foto mede o desempenho e salva um PNG.

## Com um número no lugar da posição, a câmera fica parada nesse ponto da pista: x = lado, y = altura,
## z = quantos pontos à frente ela olha.
## Nome, segundos de direção antes da foto, posição e alvo em relação ao carro (vazio = câmera do jogo).
const FOTOS := [
	["perseguicao", 4.0, null, null],
	["frente", 2.5, Vector3(-2.7, 1.1, -4.0), Vector3(0, 0.6, 0)],
	["traseira", 0.2, Vector3(2.9, 1.3, 4.6), Vector3(0, 0.6, 0.4)],
	["lado", 1.0, Vector3(-4.6, 0.9, 0.2), Vector3(0, 0.62, 0.2)],
	["detalhe", 1.0, Vector3(-1.5, 0.75, -2.5), Vector3(-0.5, 0.5, -1.1)],
	["interior", 1.0, Vector3(-0.22, 1.12, 0.42), Vector3(-0.3, 0.85, -0.3)],
	["freio", 0.3, Vector3(2.2, 1.2, 4.4), Vector3(0, 0.7, 0.4)],
	["curva", 6.0, null, null],
	["capo", 3.0, null, null],
	["fantasma", 1.5, null, null],
	["portico", 0.6, -22, Vector3(-3.0, 1.6, 22.0)],
	["zebra", 0.6, 118, Vector3(-3.0, 1.1, 12.0)],
	["arquibancada", 0.6, -4, Vector3(6.0, 2.2, 8.0)],
	["largada", 1.5, null, null],
	["pelotao", 5.0, null, null],
	["adversarios", 0.3, Vector3(4.6, 1.8, -1.5), Vector3(-1.5, 0.4, -9.0)],
	["pelotao_curva", 6.0, null, null],
	["batida", 0.35, Vector3(4.4, 1.7, 3.4), Vector3(0, 0.5, -1.6)],
	["batida_camera", 0.08, null, null],
	["inicio", 0.5, null, null],
	["menu", 0.5, null, null],
	["configuracoes", 0.5, null, null],
	["creditos", 0.5, null, null],
]

var ativa := false
## Vazio = todas. Uso: --fotos=frente,curva
var _so: PackedStringArray = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--fotos="):
			_so = argumento.trim_prefix("--fotos=").split(",", false)
		if argumento.begins_with("--captura="):
			ativa = true
			_executar.call_deferred(argumento.trim_prefix("--captura="))


func _executar(pasta: String) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var metodo := RenderingServer.get_current_rendering_method()
	var do_jogo: CameraCarro = get_viewport().get_camera_3d()
	do_jogo.modo = CameraCarro.Modo.PERTO
	var livre := Camera3D.new()
	livre.fov = 42.0
	livre.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	do_jogo.carro.add_child(livre)
	# Aquecimento: a primeira execução compila os shaders e distorceria a medida.
	await _medir(2.0)
	var medidas := {}
	var erros := 0
	for foto: Array in FOTOS:
		if not _so.is_empty() and foto[0] not in _so:
			continue
		if foto[2] == null:
			do_jogo.make_current()
		elif foto[2] is int:
			var dados: DadosPista = get_tree().current_scene.get_node("Pista").dados
			livre.top_level = true
			livre.global_position = dados.posicao_em(foto[2], foto[3].x, foto[3].y).origin
			livre.look_at(dados.posicao_em(foto[2] + int(foto[3].z), 0.0, 1.2).origin)
			livre.make_current()
		else:
			livre.look_at_from_position(do_jogo.carro.to_global(foto[2]), do_jogo.carro.to_global(foto[3]))
			livre.make_current()
		if foto[0] == "freio":
			await _esperar_freada(do_jogo.carro)
		if foto[0].begins_with("batida"):
			get_tree().current_scene.call("trocar_modo", true)
			await _esperar_batida(do_jogo.carro)
		if foto[0] == "capo":
			do_jogo.modo = CameraCarro.Modo.CAPO
		if foto[0] == "fantasma":
			do_jogo.modo = CameraCarro.Modo.PERTO
			(get_tree().current_scene.get("_fantasma") as Fantasma).demonstrar()
		if foto[0] == "largada" or (foto[0] == "pelotao" and "pelotao" in _so):
			do_jogo.modo = CameraCarro.Modo.PERTO
			(get_tree().current_scene.get("_fantasma") as Fantasma).parar_demonstracao()
			get_tree().current_scene.call("trocar_modo", true)
		if foto[0] == "inicio":
			get_tree().current_scene.get("_menu").call("abrir_inicio")
		if foto[0] == "menu":
			get_tree().current_scene.call("_pausar")
		if foto[0] == "configuracoes":
			get_tree().current_scene.get("_menu").call("abrir_configuracoes")
		if foto[0] == "creditos":
			get_tree().current_scene.get("_menu").call("abrir_creditos")
		medidas[foto[0]] = await _medir(foto[1])
		await RenderingServer.frame_post_draw
		if get_viewport().get_texture().get_image().save_png(pasta.path_join("%s_%s.png" % [foto[0], metodo])) != OK:
			erros += 1
	print("CAPTURA ", metodo, " ", JSON.stringify(medidas))
	if not _so.is_empty():
		get_tree().quit(1 if erros > 0 else 0)
		return
	var saida := FileAccess.open(pasta.path_join("medidas_%s.json" % metodo), FileAccess.WRITE)
	if saida == null:
		erros += 1
	else:
		saida.store_string(JSON.stringify({
			"video": RenderingServer.get_video_adapter_name(),
			"resolucao": str(get_viewport().get_visible_rect().size),
			"fotos": medidas,
		}, "\t"))
		saida.close()
	get_tree().quit(1 if erros > 0 else 0)


func _esperar_freada(carro: Carro) -> void:
	var limite := Time.get_ticks_msec() + 15000
	while carro.entrada.freio < 0.3 and Time.get_ticks_msec() < limite:
		await get_tree().process_frame


## Solta o carro a 90 km/h na traseira do que está logo à frente no grid.
func _esperar_batida(carro: Carro) -> void:
	await get_tree().physics_frame
	var da_frente: Carro = (get_tree().current_scene.get("_adversarios") as Adversarios).carros[-1]
	carro.reposicionar(da_frente.global_transform.translated_local(Vector3(0.5, 0, 8)))
	carro.linear_velocity = -carro.global_basis.z * 25.0
	await carro.batida


func _medir(segundos: float) -> Dictionary:
	var inicio := Time.get_ticks_usec()
	var quadros := 0
	while Time.get_ticks_usec() - inicio < segundos * 1e6:
		await get_tree().process_frame
		quadros += 1
	return {
		"fps_sem_vsync": roundi(quadros * 1e6 / (Time.get_ticks_usec() - inicio)),
		"fisica_ms": snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.01),
		"draw_calls": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		"triangulos": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	}
