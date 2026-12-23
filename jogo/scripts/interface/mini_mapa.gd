class_name MiniMapa
extends Control
## Desenho da pista visto de cima. O traçado é desenhado uma vez; só os pontos mudam a cada quadro.

const TRACO := Color(1, 1, 1, 0.85)

var _linha: PackedVector2Array = []
var _escala := 1.0
var _origem := Vector2.ZERO
var _pontos := Control.new()
var _carro: Carro
var _fantasma: Fantasma
var _adversarios: Adversarios


func iniciar(dados: DadosPista, carro: Carro, fantasma: Fantasma, adversarios: Adversarios) -> void:
	_carro = carro
	_fantasma = fantasma
	_adversarios = adversarios
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pontos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pontos)
	_pontos.draw.connect(_desenhar_pontos)
	var area := Rect2(_plano(dados.pontos[0]), Vector2.ZERO)
	for p in dados.pontos:
		area = area.expand(_plano(p))
	_escala = minf(size.x / area.size.x, size.y / area.size.y)
	_origem = size * 0.5 - area.get_center() * _escala
	for i in range(0, dados.total(), 4):
		_linha.append(_na_tela(dados.pontos[i]))
	_linha.append(_linha[0])


func _process(_dt: float) -> void:
	_pontos.queue_redraw()


func _draw() -> void:
	draw_polyline(_linha, Color(0, 0, 0, 0.5), 7.0, true)
	draw_polyline(_linha, TRACO, 3.0, true)
	# Linha de chegada, atravessada no traçado.
	var lado := (_linha[1] - _linha[0]).normalized().orthogonal() * 7.0
	draw_line(_linha[0] - lado, _linha[0] + lado, Painel.LARANJA, 3.0, true)


func _desenhar_pontos() -> void:
	if _fantasma.visible or _fantasma.tem_diferenca():
		_pontos.draw_circle(_na_tela(_fantasma.global_position), 5.0, Color(0.45, 0.85, 1.0), true, -1.0, true)
	for c in _adversarios.carros:
		_pontos.draw_circle(_na_tela(c.global_position), 4.5, Color(1, 1, 1), true, -1.0, true)
	var p := _na_tela(_carro.global_position)
	_pontos.draw_circle(p, 7.5, Color(0, 0, 0, 0.6), true, -1.0, true)
	_pontos.draw_circle(p, 5.5, Painel.LARANJA, true, -1.0, true)


func _plano(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _na_tela(p: Vector3) -> Vector2:
	return _origem + _plano(p) * _escala
