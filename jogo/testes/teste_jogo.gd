extends Node
## Testa o jogo inteiro como o jogador usa: menu, dedos na tela, modos de controle, muro e volta à pista.

var _falhas := 0
var _jogo: Node
var _carro: Carro
var _toque: ControlesToque


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_executar.call_deferred()


func _executar() -> void:
	print("== jogo completo")
	# Grava em arquivo próprio, sem mexer nas preferências do usuário.
	Config.caminho = "user://teste_config.cfg"
	Config.restaurar_padrao()
	_checar(Config.controle == Config.Controle.VOLANTE, "volante é o padrão")
	_preferencias()
	Config.controle = Config.Controle.BOTOES
	Config.sensibilidade = 1.0
	Config.automatico = true
	_jogo = load("res://cenas/principal.tscn").instantiate()
	add_child(_jogo)
	_carro = _jogo.carro
	_toque = _jogo._toque
	_toque.show()
	_checar(get_tree().paused, "abre no menu, pausado")
	_checar(_jogo.camera.global_position.distance_to(_carro.global_position) < 9.0, "câmera já está atrás do carro no menu")
	_telas()
	_jogo._menu.dirigir.emit()
	_checar(not get_tree().paused, "botão Dirigir começa")
	await _passos(60)

	_dedo(0, ControlesToque.Zona.ACELERADOR, true)
	await _passos(480)
	_checar(_carro.velocidade > 12.0, "acelerador na tela: %.0f km/h" % (_carro.velocidade * 3.6))
	_dedo(1, ControlesToque.Zona.DIREITA, true)
	await _passos(40)
	_checar(_carro.entrada.direcao > 0.5 and _carro.entrada.acelerador > 0.9, "dois dedos: acelera e vira")
	_checar(_carro.angular_velocity.y < -0.05, "botão direito vira para a direita")
	_dedo(1, ControlesToque.Zona.ESQUERDA, true, true)
	await _passos(60)
	_checar(_carro.entrada.direcao < -0.5, "deslizar o dedo troca de lado")
	_dedo(1, ControlesToque.Zona.ESQUERDA, false)
	await _passos(60)
	_checar(is_zero_approx(_carro.entrada.direcao), "soltar volta ao centro")
	_jogo._pausar()
	_checar(get_tree().paused and not _toque.acelerador, "pausa solta os pedais")
	_jogo._continuar()

	Config.controle = Config.Controle.VOLANTE
	_dedo(2, ControlesToque.Zona.VOLANTE, true)
	var meio: Vector2 = _toque._areas()[ControlesToque.Zona.VOLANTE].get_center()
	_arrastar(2, meio + Vector2(-90, 0))
	await _passos(60)
	_checar(_carro.entrada.direcao < -0.3 and _carro.entrada.direcao > -0.8,
		"volante é proporcional (%.2f)" % _carro.entrada.direcao)
	_dedo(2, ControlesToque.Zona.VOLANTE, false)
	Config.controle = Config.Controle.BOTOES

	_jogo._voltar_a_largada()
	await _passos(30)
	_checar(_carro.linear_velocity.length() < 0.5, "Largada para e reposiciona o carro")
	await _muro()
	print("FALHAS: ", _falhas)
	get_tree().quit(1 if _falhas else 0)


## Fechar e abrir o jogo precisa manter o que o jogador escolheu.
func _preferencias() -> void:
	Config.controle = Config.Controle.INCLINACAO
	Config.sensibilidade = 1.25
	Config.recorde = 99.0
	Config.salvar()
	Config.controle = Config.Controle.VOLANTE
	Config.sensibilidade = 1.0
	Config.carregar()
	_checar(Config.controle == Config.Controle.INCLINACAO and is_equal_approx(Config.sensibilidade, 1.25),
		"configuração salva volta ao reabrir")
	Config.controle = Config.Controle.BOTOES
	Config.salvar()
	Config.carregar()
	_checar(Config.controle == Config.Controle.BOTOES, "botões escolhidos continuam botões")
	var antigo := ConfigFile.new()
	antigo.set_value("arquivo", "versao", 1)
	antigo.set_value("jogo", "controle", Config.Controle.BOTOES)
	antigo.save(Config.caminho)
	Config.carregar()
	_checar(Config.controle == Config.Controle.VOLANTE, "versão antiga passa para o volante")
	Config.sensibilidade = 0.6
	Config.restaurar_padrao()
	_checar(is_equal_approx(Config.sensibilidade, 1.0) and Config.recorde == 99.0, "restaurar padrão mantém o recorde")
	Config.recorde = 0.0


func _telas() -> void:
	var menu: Menu = _jogo._menu
	menu.abrir_configuracoes()
	menu._modos[1].pressed.emit()
	_checar(menu._ajustes.visible and Config.controle == Config.Controle.INCLINACAO, "configurações trocam o controle")
	menu._restaurar()
	_checar(menu._modos[0].button_pressed and not menu._modos[1].button_pressed, "restaurar marca o volante na tela")
	menu._salvar_e_voltar()
	_checar(menu._inicio.visible and not menu._ajustes.visible, "Salvar e voltar retorna ao início")
	Config.controle = Config.Controle.BOTOES


## Joga o carro contra o guard-rail a 120 km/h: não pode atravessar nem sair voando.
func _muro() -> void:
	var t: Transform3D = _jogo.pista.largada()
	t.basis = t.basis.rotated(Vector3.UP, deg_to_rad(-50))
	_carro.reposicionar(t)
	_carro.linear_velocity = -t.basis.z * 33.0
	var longe := 0.0
	var alto := 0.0
	for i in 480:
		await get_tree().physics_frame
		var p: Vector3 = _jogo.pista.dados.pontos[_jogo._relogio.indice]
		longe = maxf(longe, Vector2(p.x - _carro.global_position.x, p.z - _carro.global_position.z).length())
		alto = maxf(alto, _carro.global_position.y - p.y)
	_checar(longe < 15.5 and alto < 1.5, "muro segura a 120 km/h (distância %.1f m, altura %.1f m)" % [longe, alto])
	_jogo._voltar_a_pista()
	await _passos(60)
	_checar(_carro.global_basis.y.y > 0.95, "Voltar à pista desvira o carro")


func _dedo(indice: int, zona: ControlesToque.Zona, apertar: bool, arrastando := false) -> void:
	var p: Vector2 = (_toque._areas()[zona] as Rect2).get_center()
	if arrastando:
		_arrastar(indice, p)
		return
	var e := InputEventScreenTouch.new()
	e.index = indice
	e.position = p
	e.pressed = apertar
	get_viewport().push_input(e, true)


func _arrastar(indice: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = indice
	e.position = p
	get_viewport().push_input(e, true)


func _passos(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _checar(ok: bool, texto: String) -> void:
	print("  ", "OK    " if ok else "FALHA ", texto)
	if not ok:
		_falhas += 1
