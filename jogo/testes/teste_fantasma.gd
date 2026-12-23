extends Node3D
## O piloto automático dá duas voltas: a primeira vira fantasma, a segunda é comparada com ela.

var _falhas := 0
var _voltas: Array[float] = []


func _ready() -> void:
	print("== fantasma")
	Config.caminho = "user://teste_fantasma.cfg"
	Config.fantasma = true
	var pista := Pista.new()
	add_child(pista)
	var carro: Carro = load("res://cenas/carro.tscn").instantiate()
	add_child(carro)
	carro.reposicionar(pista.largada())
	add_child(PilotoAutomatico.new(carro, pista.dados))
	var relogio := Cronometro.new()
	add_child(relogio)
	relogio.iniciar(carro, pista.dados, 0.0)
	var fantasma := Fantasma.new()
	add_child(fantasma)
	fantasma.carro = carro
	fantasma.dados = pista.dados
	DirAccess.remove_absolute(fantasma._caminho())
	fantasma.iniciar(carro, relogio, pista.dados)
	_checar(fantasma.melhor == null and not fantasma.tem_diferenca(), "sem volta guardada não há fantasma")
	relogio.volta_fechada.connect(func(t: float, _v: bool, _r: bool) -> void: _voltas.append(t))

	# Guarda o caminho real da primeira volta para conferir a gravação.
	var reais: Array[Transform3D] = []
	var instantes: Array[float] = []
	while _voltas.is_empty():
		await get_tree().physics_frame
		if relogio.em_volta and _voltas.is_empty():
			reais.append(carro.global_transform)
			instantes.append(relogio.tempo)
	var volta := fantasma.melhor
	_checar(volta != null and is_equal_approx(volta.tempo, _voltas[0]), "a primeira volta vira fantasma")
	var pior := 0.0
	var pior_giro := 0.0
	for i in reais.size():
		var t := volta.em(instantes[i])
		pior = maxf(pior, t.origin.distance_to(reais[i].origin))
		pior_giro = maxf(pior_giro, t.basis.get_rotation_quaternion().angle_to(reais[i].basis.get_rotation_quaternion()))
	_checar(pior < 0.45 and rad_to_deg(pior_giro) < 2.0,
		"repete o caminho (erro de até %.2f m e %.1f graus)" % [pior, rad_to_deg(pior_giro)])
	var crescente := true
	for i in range(1, volta.tempos.size()):
		crescente = crescente and volta.tempos[i] >= volta.tempos[i - 1]
	_checar(crescente, "tempos de passagem só aumentam")
	var lida := VoltaGravada.ler(fantasma._caminho(), pista.dados.total())
	_checar(lida != null and lida.posicoes == volta.posicoes and lida.tempos == volta.tempos and lida.giros == volta.giros,
		"arquivo salvo volta igual")
	_checar(VoltaGravada.ler(fantasma._caminho(), pista.dados.total() + 1) == null, "recusa volta de outra pista")

	var ultima_diferenca := 0.0
	while _voltas.size() < 2:
		await get_tree().physics_frame
		if _voltas.size() < 2 and relogio.indice > pista.dados.total() - 10:
			ultima_diferenca = fantasma.diferenca
	var esperada := _voltas[1] - _voltas[0]
	_checar(absf(ultima_diferenca - esperada) < 0.05,
		"diferença ao vivo confere: %.2f s, esperado %.2f s" % [ultima_diferenca, esperada])
	_checar(is_equal_approx(fantasma.melhor.tempo, minf(_voltas[0], _voltas[1])), "fica a volta mais rápida")

	carro.reposicionar(pista.largada())
	relogio.reiniciar()
	await get_tree().physics_frame
	await get_tree().process_frame
	_checar(not fantasma.visible and fantasma._atual == null, "voltar à largada esconde e recomeça a gravação")
	var caminho := fantasma._caminho()
	var estragado := FileAccess.open(caminho, FileAccess.WRITE)
	estragado.store_string("isto não é uma volta guardada, só texto")
	estragado.close()
	_checar(VoltaGravada.ler(caminho, pista.dados.total()) == null, "arquivo estragado é ignorado")
	DirAccess.remove_absolute(caminho)
	print("FALHAS: ", _falhas)
	get_tree().quit(1 if _falhas else 0)


func _checar(ok: bool, texto: String) -> void:
	print("  ", "OK    " if ok else "FALHA ", texto)
	if not ok:
		_falhas += 1
