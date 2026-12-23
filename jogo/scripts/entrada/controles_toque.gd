class_name ControlesToque
extends Control
## Pedais e direção na tela. Aceita vários dedos ao mesmo tempo.

enum Zona { NENHUMA, ESQUERDA, DIREITA, VOLANTE, ACELERADOR, FREIO, FREIO_MAO, SUBIR, DESCER }

const COR := Color(1, 1, 1, 0.13)
const COR_ATIVA := Color(1, 1, 1, 0.34)
const TRACO := Color(1, 1, 1, 0.75)

## -1, 0 ou 1 nos botões; contínuo no volante.
var direcao := 0.0
var acelerador := false
var freio := false
var freio_mao := false
var subir := false
var descer := false

var _dedos := {}
var _origem_volante := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Config.mudou.connect(queue_redraw)
	resized.connect(queue_redraw)


func soltar_tudo() -> void:
	_dedos.clear()
	_atualizar()


func _input(evento: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if evento is InputEventScreenTouch:
		if evento.pressed:
			var zona := _zona_em(evento.position)
			if zona == Zona.NENHUMA:
				return
			_dedos[evento.index] = [zona, evento.position]
			if zona == Zona.VOLANTE:
				_origem_volante = evento.position.x
			elif zona == Zona.SUBIR:
				subir = true
			elif zona == Zona.DESCER:
				descer = true
		else:
			_dedos.erase(evento.index)
		_atualizar()
	elif evento is InputEventScreenDrag and _dedos.has(evento.index):
		var dedo: Array = _dedos[evento.index]
		dedo[1] = evento.position
		# Deslizar o dedo entre esquerda e direita, ou entre os pedais, troca o comando.
		if dedo[0] != Zona.VOLANTE:
			var nova := _zona_em(evento.position)
			if nova != Zona.NENHUMA and nova != Zona.SUBIR and nova != Zona.DESCER:
				dedo[0] = nova
		_atualizar()


func _atualizar() -> void:
	acelerador = _tem(Zona.ACELERADOR)
	freio = _tem(Zona.FREIO)
	freio_mao = _tem(Zona.FREIO_MAO)
	direcao = 0.0
	if _tem(Zona.ESQUERDA):
		direcao -= 1.0
	if _tem(Zona.DIREITA):
		direcao += 1.0
	for dedo: Array in _dedos.values():
		if dedo[0] == Zona.VOLANTE:
			direcao = clampf((dedo[1].x - _origem_volante) / (150.0 / Config.sensibilidade), -1.0, 1.0)
	queue_redraw()


func _tem(zona: Zona) -> bool:
	for dedo: Array in _dedos.values():
		if dedo[0] == zona:
			return true
	return false


func _areas() -> Dictionary:
	var l := size.x
	var a := size.y
	var areas := {
		Zona.ACELERADOR: Rect2(l - 206, a - 290, 160, 250),
		Zona.FREIO: Rect2(l - 384, a - 230, 160, 190),
		Zona.FREIO_MAO: Rect2(l - 384, a - 330, 160, 84),
	}
	if Config.controle == Config.Controle.BOTOES:
		areas[Zona.ESQUERDA] = Rect2(46, a - 230, 170, 190)
		areas[Zona.DIREITA] = Rect2(232, a - 230, 170, 190)
	elif Config.controle == Config.Controle.VOLANTE:
		areas[Zona.VOLANTE] = Rect2(0, a * 0.35, l * 0.42, a * 0.65)
	if not Config.automatico:
		areas[Zona.SUBIR] = Rect2(l - 206, a - 400, 160, 92)
		areas[Zona.DESCER] = Rect2(l - 384, a - 440, 160, 92)
	return areas


func _zona_em(p: Vector2) -> Zona:
	var areas := _areas()
	for zona: Zona in areas:
		# Margem extra: no celular o dedo erra o centro do botão.
		if (areas[zona] as Rect2).grow(8.0).has_point(p):
			return zona
	return Zona.NENHUMA


func _draw() -> void:
	var areas := _areas()
	for zona: Zona in areas:
		var r: Rect2 = areas[zona]
		if zona == Zona.VOLANTE:
			_desenhar_volante()
			continue
		var fundo := StyleBoxFlat.new()
		fundo.bg_color = COR_ATIVA if _tem(zona) else COR
		fundo.set_corner_radius_all(26)
		fundo.set_border_width_all(2)
		fundo.border_color = Color(1, 1, 1, 0.28)
		draw_style_box(fundo, r)
		var c := r.get_center()
		match zona:
			Zona.ESQUERDA:
				_seta(c, Vector2.LEFT, 38)
			Zona.DIREITA:
				_seta(c, Vector2.RIGHT, 38)
			Zona.ACELERADOR:
				_seta(c, Vector2.UP, 38)
			Zona.FREIO:
				_texto(c, "FREIO", 30)
			Zona.FREIO_MAO:
				_texto(c, "FREIO DE MÃO", 17)
			Zona.SUBIR:
				_texto(c, "+", 56)
			Zona.DESCER:
				_texto(c, "–", 56)


func _seta(c: Vector2, d: Vector2, t: float) -> void:
	var lado := d.orthogonal() * t
	draw_colored_polygon(PackedVector2Array([c + d * t, c - d * t * 0.7 + lado, c - d * t * 0.7 - lado]), TRACO)


func _texto(c: Vector2, texto: String, tamanho: int) -> void:
	var fonte := get_theme_default_font()
	var t := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho)
	draw_string(fonte, c + Vector2(-t.x * 0.5, tamanho * 0.36), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, TRACO)


func _desenhar_volante() -> void:
	var c := Vector2(210, size.y - 175)
	var giro := direcao * 1.7
	draw_circle(c, 128, Color(0, 0, 0, 0.12))
	draw_arc(c, 122, 0, TAU, 64, Color(1, 1, 1, 0.5), 15, true)
	for a: float in [0.0, PI, PI / 2]:
		draw_line(c, c + Vector2.from_angle(a + giro) * 116, Color(1, 1, 1, 0.4), 12, true)
	draw_circle(c + Vector2.from_angle(giro - PI / 2) * 122, 10, Color(1, 0.55, 0.1))
