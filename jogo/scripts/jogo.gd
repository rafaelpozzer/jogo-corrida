extends Node3D
## Liga as peças do jogo (carro, pista, entrada, câmera, painel, fantasma, menu) e troca entre corrida e contrarrelógio.

@export var carro: Carro
@export var pista: Pista
@export var camera: CameraCarro
@export var ambiente: Ambiente

var _entrada := EntradaJogador.new()
var _toque := ControlesToque.new()
var _painel := Painel.new()
var _menu := Menu.new()
var _relogio := Cronometro.new()
## Entra na cena depois do cronômetro: no mesmo passo da física, lê o tempo já atualizado.
var _fantasma := Fantasma.new()
var _adversarios := Adversarios.new()
var _botoes := HBoxContainer.new()
var _capotado := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	for no: Node in [_entrada, _relogio, _fantasma, _adversarios]:
		add_child(no)
	var som := SomCarro.new()
	add_child(som)
	som.iniciar(carro)
	var vibracao := Vibracao.new()
	add_child(vibracao)
	vibracao.iniciar(carro)
	var tela := CanvasLayer.new()
	add_child(tela)
	for no: Node in [_painel, _toque, _botoes, _menu]:
		tela.add_child(no)
	_criar_botoes()
	ambiente.criar_reflexos(pista.dados)
	_entrada.carro = carro
	_entrada.toque = _toque
	_toque.visible = DisplayServer.is_touchscreen_available()
	_painel.carro = carro
	_painel.relogio = _relogio
	_painel.fantasma = _fantasma
	_painel.adversarios = _adversarios
	_adversarios.iniciar(pista.dados, carro)
	_relogio.iniciar(carro, pista.dados, Config.recorde)
	_fantasma.iniciar(carro, _relogio, pista.dados)
	_painel.criar_mapa(pista.dados)
	_relogio.volta_fechada.connect(_ao_fechar_volta)
	camera.modo = Config.camera as CameraCarro.Modo
	Config.mudou.connect(func() -> void: Config.aplicar(carro))
	Config.aplicar(carro)
	_menu.dirigir.connect(_continuar)
	_menu.correr.connect(func() -> void:
		trocar_modo(true)
		_continuar())
	_menu.contrarrelogio.connect(func() -> void:
		trocar_modo(false)
		_continuar())
	_menu.recomecar.connect(func() -> void:
		_voltar_a_largada()
		_continuar())
	_voltar_a_largada()
	if Captura.ativa:
		_preparar_captura()
	else:
		get_tree().paused = true


func _preparar_captura() -> void:
	_menu.hide()
	_toque.show()
	_entrada.ativa = false
	var piloto := PilotoAutomatico.new(carro, pista.dados)
	piloto.outros = _adversarios.carros
	add_child(piloto)


func trocar_modo(corrida: bool) -> void:
	if not corrida:
		_adversarios.recolher()
	_adversarios.ativo = corrida
	_relogio.vale_recorde = not corrida
	_fantasma.ativo = not corrida
	_voltar_a_largada()


func _continuar() -> void:
	_menu.hide()
	_toque.soltar_tudo()
	get_tree().paused = false


func _pausar() -> void:
	if get_tree().paused:
		return
	_toque.soltar_tudo()
	_menu.abrir_pausa()
	get_tree().paused = true


func _notification(o_que: int) -> void:
	# No Android, o botão voltar e a troca de aplicativo pausam o jogo.
	if o_que == NOTIFICATION_WM_GO_BACK_REQUEST and get_tree().paused:
		_menu.fechar_configuracoes()
	elif o_que == NOTIFICATION_APPLICATION_PAUSED or o_que == NOTIFICATION_WM_GO_BACK_REQUEST:
		_pausar()


func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento.is_pressed() or evento.is_echo():
		return
	match (evento as InputEventKey).physical_keycode:
		KEY_ESCAPE:
			_pausar()
		KEY_R:
			_voltar_a_pista()
		KEY_C:
			_trocar_camera()


func _physics_process(dt: float) -> void:
	_capotado = _capotado + dt if carro.global_basis.y.y < 0.3 else 0.0
	if _capotado > 2.0 or carro.global_position.y < -30.0:
		_voltar_a_pista()


func _voltar_a_largada() -> void:
	if _adversarios.ativo:
		_adversarios.alinhar()
		carro.reposicionar(_adversarios.vaga_do_jogador())
	else:
		carro.reposicionar(pista.largada())
	_depois_de_mover()


func _voltar_a_pista() -> void:
	_capotado = 0.0
	carro.reposicionar(pista.dados.posicao_em(pista.dados.mais_proximo(carro.global_position), 0.0, 0.1))
	_depois_de_mover()


func _depois_de_mover() -> void:
	carro.entrada.limpar()
	_relogio.reiniciar()
	camera.recolocar()


func _trocar_camera() -> void:
	camera.modo = ((camera.modo + 1) % 3) as CameraCarro.Modo
	Config.camera = camera.modo
	Config.salvar()
	camera.recolocar()


func _ao_fechar_volta(tempo: float, valida: bool, recorde: bool) -> void:
	var texto := Cronometro.formatar(tempo)
	if recorde:
		_painel.avisar("Novo recorde!  " + texto)
		Config.recorde = tempo
		Config.salvar()
	else:
		_painel.avisar(texto if valida else texto + "  (não conta)")


func _criar_botoes() -> void:
	_botoes.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_botoes.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_botoes.position.y = 18
	_botoes.add_theme_constant_override("separation", 12)
	for item: Array in [[BotaoIcone.Icone.PAUSA, _pausar], [BotaoIcone.Icone.CAMERA, _trocar_camera],
			[BotaoIcone.Icone.VOLTAR, _voltar_a_pista]]:
		var b := BotaoIcone.new(item[0])
		b.pressed.connect(item[1])
		_botoes.add_child(b)
