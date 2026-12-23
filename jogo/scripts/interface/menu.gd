class_name Menu
extends Control
## Menu de início e pausa, com as telas de configurações e de créditos. Cada mudança é gravada na hora.

## Continua de onde parou.
signal dirigir
signal correr
signal contrarrelogio
signal recomecar

const LARANJA := Color(0.95, 0.45, 0.05)

const MODOS := [
	[Config.Controle.VOLANTE, "Volante", "Apoie o dedão esquerdo em qualquer ponto da esquerda e arraste para os lados."],
	[Config.Controle.INCLINACAO, "Inclinar o celular",
		"Gire o celular como um volante. Funciona no aplicativo; no navegador pode não funcionar."],
	[Config.Controle.BOTOES, "Botões", "Setas à esquerda, pedais à direita. No computador: WASD ou setas, espaço, R e C."],
]

## Exigido pelas licenças: manter igual ao docs/ASSETS.md.
const CREDITOS := [
	["Carro", "Baseado em \"Milano '95 - Low poly model\", de Daniel Zhabotinsky, licença CC BY 4.0. "
		+ "Modificado: sem placas e emblemas, com nova pintura.\n"
		+ "sketchfab.com/3d-models/122a22d210234596ad23623588d0d166\ncreativecommons.org/licenses/by/4.0"],
	["Asfalto, grama e árvores", "Poly Haven, licença CC0: Dimitrios Savva, Charlotte Baglioni, Rob Tuytel e Rico Cilliers. "
		+ "Modificados. polyhaven.com"],
	["Motor do jogo", "Godot Engine, licença MIT. godotengine.org/license"],
]

var _inicio := VBoxContainer.new()
var _ajustes := VBoxContainer.new()
var _creditos := VBoxContainer.new()
var _titulo: Label
var _resumo: Label
var _so_inicio: Array[Button] = []
var _so_pausa: Array[Button] = []
var _modos: Array[Button] = []
var _dica: Label
## Funções que copiam o valor de Config para cada controle da tela.
var _atualizar: Array[Callable] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = _tema()
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.035, 0.045, 0.86)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	for coluna: VBoxContainer in [_inicio, _ajustes, _creditos]:
		coluna.add_theme_constant_override("separation", 16)
		centro.add_child(coluna)
	_inicio.custom_minimum_size.x = 620
	_ajustes.custom_minimum_size.x = 1080
	_creditos.custom_minimum_size.x = 900
	_montar_inicio()
	_montar_ajustes()
	_montar_creditos()
	abrir_inicio()


func abrir_inicio() -> void:
	_titulo.text = "Como você quer dirigir?"
	_mostrar_botoes(false)


func abrir_pausa() -> void:
	_titulo.text = "Pausa"
	_mostrar_botoes(true)


func _mostrar_botoes(pausa: bool) -> void:
	for b in _so_inicio:
		b.visible = not pausa
	for b in _so_pausa:
		b.visible = pausa
	fechar_configuracoes()
	show()


func abrir_configuracoes() -> void:
	for f in _atualizar:
		f.call()
	_inicio.hide()
	_ajustes.show()


func abrir_creditos() -> void:
	_inicio.hide()
	_ajustes.hide()
	_creditos.show()


func fechar_configuracoes() -> void:
	_ajustes.hide()
	_creditos.hide()
	_inicio.show()
	_resumo.text = "Direção: %s. %s" % [_modo_atual()[1], _modo_atual()[2]]
	if Config.recorde > 0.0:
		_resumo.text = "Sua melhor volta: %s\n%s" % [Cronometro.formatar(Config.recorde), _resumo.text]


func _montar_inicio() -> void:
	_titulo = _rotulo(_inicio, "", 46)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_so_inicio = [
		_criar_botao(_inicio, "Corrida com 7 adversários", true, func() -> void: correr.emit()),
		_criar_botao(_inicio, "Contrarrelógio", false, func() -> void: contrarrelogio.emit()),
	]
	_so_pausa = [
		_criar_botao(_inicio, "Continuar", true, func() -> void: dirigir.emit()),
		_criar_botao(_inicio, "Recomeçar da largada", false, func() -> void: recomecar.emit()),
		_criar_botao(_inicio, "Trocar de modo", false, abrir_inicio),
	]
	_criar_botao(_inicio, "Configurações", false, abrir_configuracoes)
	_criar_botao(_inicio, "Créditos", false, abrir_creditos)
	_resumo = _rotulo(_inicio, "", 21)
	_resumo.modulate.a = 0.7
	_resumo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_resumo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_resumo.custom_minimum_size.y = 64


func _montar_ajustes() -> void:
	_rotulo(_ajustes, "Configurações", 38)
	_criar_modos(_ajustes)
	_dica = _rotulo(_ajustes, "", 21)
	_dica.modulate.a = 0.7
	_criar_deslizante(_ajustes, "Sensibilidade da direção", 0.5, 1.5, "sensibilidade")
	_criar_deslizante(_ajustes, "Volume", 0.0, 1.0, "volume")
	var grade := GridContainer.new()
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 14)
	grade.add_theme_constant_override("v_separation", 12)
	_ajustes.add_child(grade)
	for item: Array in [["Freio ABS", "abs_ligado"], ["Controle de tração", "tracao"], ["Estabilidade", "estabilidade"],
			["Ajuda na direção", "ajuda_direcao"], ["Câmbio automático", "automatico"], ["Vibração", "vibracao"],
			["Fantasma", "fantasma"]]:
		_criar_chave(grade, item[0], item[1])
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	_ajustes.add_child(linha)
	_criar_botao(linha, "Restaurar padrão", false, _restaurar)
	_criar_botao(linha, "Salvar e voltar", true, _salvar_e_voltar)


func _montar_creditos() -> void:
	_rotulo(_creditos, "Créditos", 38)
	for c: Array in CREDITOS:
		_rotulo(_creditos, c[0], 26)
		var texto := _rotulo(_creditos, c[1], 21)
		texto.modulate.a = 0.75
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_criar_botao(_creditos, "Voltar", true, fechar_configuracoes)


func _salvar_e_voltar() -> void:
	Config.salvar()
	fechar_configuracoes()


func _restaurar() -> void:
	Config.restaurar_padrao()
	for f in _atualizar:
		f.call()


func _criar_botao(pai: Node, texto: String, destaque: bool, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size.y = 84
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 32)
	if destaque:
		b.add_theme_stylebox_override("normal", _caixa(LARANJA))
		b.add_theme_stylebox_override("hover", _caixa(LARANJA.lightened(0.1)))
		b.add_theme_stylebox_override("pressed", _caixa(LARANJA.darkened(0.2)))
	b.pressed.connect(acao)
	pai.add_child(b)
	return b


func _criar_modos(pai: Node) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	pai.add_child(linha)
	for modo: Array in MODOS:
		var b := Button.new()
		b.text = modo[1]
		b.toggle_mode = true
		b.custom_minimum_size.y = 84
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(func() -> void:
			Config.controle = modo[0]
			Config.salvar()
			_marcar_modo())
		linha.add_child(b)
		_modos.append(b)
	_atualizar.append(_marcar_modo)


func _marcar_modo() -> void:
	for i in MODOS.size():
		_modos[i].set_pressed_no_signal(MODOS[i][0] == Config.controle)
	_dica.text = _modo_atual()[2]


func _modo_atual() -> Array:
	for modo: Array in MODOS:
		if modo[0] == Config.controle:
			return modo
	return MODOS[0]


func _criar_deslizante(pai: Node, texto: String, de: float, ate: float, campo: String) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 20)
	pai.add_child(linha)
	_rotulo(linha, texto, 25).custom_minimum_size.x = 340
	var s := HSlider.new()
	s.min_value = de
	s.max_value = ate
	s.step = 0.05
	s.value = Config.get(campo)
	s.custom_minimum_size.y = 52
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(s)
	var valor := _rotulo(linha, "%d%%" % roundi(s.value * 100), 25)
	valor.custom_minimum_size.x = 90
	s.value_changed.connect(func(v: float) -> void:
		Config.set(campo, v)
		valor.text = "%d%%" % roundi(v * 100)
		Config.salvar())
	_atualizar.append(func() -> void:
		s.set_value_no_signal(Config.get(campo))
		valor.text = "%d%%" % roundi(s.value * 100))


func _criar_chave(pai: Node, texto: String, campo: String) -> void:
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = Config.get(campo)
	b.custom_minimum_size = Vector2(350, 66)
	b.add_theme_font_size_override("font_size", 24)
	var escrever := func(ligado: bool) -> void: b.text = "%s: %s" % [texto, "sim" if ligado else "não"]
	escrever.call(b.button_pressed)
	b.toggled.connect(func(ligado: bool) -> void:
		Config.set(campo, ligado)
		escrever.call(ligado)
		Config.salvar())
	pai.add_child(b)
	_atualizar.append(func() -> void:
		b.set_pressed_no_signal(Config.get(campo))
		escrever.call(b.button_pressed))


func _rotulo(pai: Node, texto: String, tamanho: int) -> Label:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", tamanho)
	pai.add_child(r)
	return r


func _tema() -> Theme:
	var t := Theme.new()
	t.set_stylebox("normal", "Button", _caixa(Color(1, 1, 1, 0.07)))
	t.set_stylebox("hover", "Button", _caixa(Color(1, 1, 1, 0.12)))
	var ligado := _caixa(Color(LARANJA, 0.22))
	ligado.set_border_width_all(2)
	ligado.border_color = LARANJA
	t.set_stylebox("pressed", "Button", ligado)
	t.set_stylebox("hover_pressed", "Button", ligado)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	return t


func _caixa(cor: Color) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = cor
	c.set_corner_radius_all(14)
	return c
