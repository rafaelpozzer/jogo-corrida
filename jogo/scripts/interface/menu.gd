class_name Menu
extends Control
## Menu de início e pausa: forma de dirigir, sensibilidade e ajudas.

signal dirigir

const LARANJA := Color(0.95, 0.45, 0.05)

var _titulo: Label
var _botao: Button
var _modos: Array[Button] = []
var _dica: Label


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
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 1080
	coluna.add_theme_constant_override("separation", 16)
	centro.add_child(coluna)
	_titulo = _rotulo(coluna, "Como você quer dirigir?", 38)
	_criar_modos(coluna)
	_dica = _rotulo(coluna, "", 21)
	_dica.modulate.a = 0.7
	_criar_deslizante(coluna, "Sensibilidade da direção", 0.5, 1.5, "sensibilidade")
	_criar_deslizante(coluna, "Volume", 0.0, 1.0, "volume")
	var grade := GridContainer.new()
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 14)
	grade.add_theme_constant_override("v_separation", 12)
	coluna.add_child(grade)
	for item: Array in [["Freio ABS", "abs_ligado"], ["Controle de tração", "tracao"], ["Estabilidade", "estabilidade"],
			["Ajuda na direção", "ajuda_direcao"], ["Câmbio automático", "automatico"], ["Vibração", "vibracao"]]:
		_criar_chave(grade, item[0], item[1])
	_botao = Button.new()
	_botao.text = "Dirigir"
	_botao.custom_minimum_size.y = 84
	_botao.add_theme_font_size_override("font_size", 34)
	_botao.add_theme_stylebox_override("normal", _caixa(LARANJA))
	_botao.add_theme_stylebox_override("hover", _caixa(LARANJA.lightened(0.1)))
	_botao.add_theme_stylebox_override("pressed", _caixa(LARANJA.darkened(0.2)))
	_botao.pressed.connect(func() -> void: dirigir.emit())
	coluna.add_child(_botao)
	_marcar_modo()


func abrir_pausa() -> void:
	_titulo.text = "Pausa"
	_botao.text = "Continuar"
	show()


func _criar_modos(pai: Node) -> void:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	pai.add_child(linha)
	for i in 3:
		var b := Button.new()
		b.text = ["Botões", "Volante", "Inclinar o celular"][i]
		b.toggle_mode = true
		b.custom_minimum_size.y = 84
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(func() -> void:
			Config.controle = i
			Config.salvar()
			_marcar_modo())
		linha.add_child(b)
		_modos.append(b)


func _marcar_modo() -> void:
	for i in 3:
		_modos[i].set_pressed_no_signal(i == Config.controle)
	_dica.text = ["Setas à esquerda, pedais à direita. No computador: WASD ou setas, espaço, R e C.",
		"Apoie o dedão esquerdo em qualquer ponto da esquerda e arraste para os lados.",
		"Gire o celular como um volante. Funciona no aplicativo; no navegador pode não funcionar."][Config.controle]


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
