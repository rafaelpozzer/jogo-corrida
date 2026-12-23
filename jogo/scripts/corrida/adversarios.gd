class_name Adversarios
extends Node3D
## Os carros do computador: cria, alinha no grid, solta e recolhe. Cada um tem a física completa do jogador.

const CARRO := preload("res://cenas/carro.tscn")
const CORES: Array[Color] = [
	Color(0.55, 0.02, 0.02), Color(0.02, 0.1, 0.42), Color(0.8, 0.8, 0.78), Color(0.02, 0.22, 0.1),
	Color(0.03, 0.03, 0.035), Color(0.75, 0.22, 0.02), Color(0.3, 0.33, 0.36),
]
## Amostras da pista entre uma vaga e outra do grid, e o quanto cada uma fica fora do centro.
const ESPACO_GRID := 4
const LADO_GRID := 2.4
## Segundos quase parado antes de ser recolocado na pista.
const PRESO := 4.0

var carros: Array[Carro] = []
var ativo := false
## Quantas vezes alguém precisou voltar à pista, desde o último grid.
var recolocados := 0

var _dados: DadosPista
var _jogador: Carro
var _pilotos: Array[PilotoAutomatico] = []
var _parado: PackedFloat32Array = []


func iniciar(dados: DadosPista, jogador: Carro) -> void:
	_dados = dados
	_jogador = jogador


## Vaga 0 é a primeira do grid.
func vaga(i: int) -> Transform3D:
	return _dados.posicao_em(_dados.total() - 6 - i * ESPACO_GRID, LADO_GRID * (1.0 if i % 2 else -1.0), 0.05)


func vaga_do_jogador() -> Transform3D:
	return vaga(CORES.size())


func alinhar() -> void:
	if carros.is_empty():
		_criar()
	ativo = true
	recolocados = 0
	for i in carros.size():
		carros[i].reposicionar(vaga(i))
		carros[i].entrada.limpar()
		_pilotos[i].recomecar()
		_parado[i] = 0.0


func recolher() -> void:
	ativo = false
	for c in carros:
		c.queue_free()
	carros.clear()
	_pilotos.clear()
	_parado.clear()


func _physics_process(dt: float) -> void:
	for i in carros.size():
		var c := carros[i]
		_parado[i] = _parado[i] + dt if absf(c.velocidade) < 1.5 or c.global_basis.y.y < 0.3 else 0.0
		if _parado[i] > PRESO or c.global_position.y < -30.0:
			_devolver(i)


## Recoloca na pista só se houver espaço livre; senão tenta de novo no próximo passo.
func _devolver(i: int) -> void:
	var c := carros[i]
	var destino := _dados.posicao_em(_dados.mais_proximo(c.global_position), 0.0, 0.1)
	for outro in carros + [_jogador]:
		if outro != c and outro.global_position.distance_to(destino.origin) < 9.0:
			return
	c.reposicionar(destino)
	recolocados += 1
	_pilotos[i].recomecar()
	_parado[i] = 0.0


func _criar() -> void:
	for i in CORES.size():
		var c := CARRO.instantiate() as Carro
		c.name = "Adversario%d" % (i + 1)
		var visual := c.get_node("Visual")
		visual.set_script(preload("res://scripts/carro/visual_adversario.gd"))
		visual.set("carro", c)
		visual.set("modelo", preload("res://carros/milano95/milano95.glb"))
		visual.set("cor", CORES[i])
		add_child(c)
		carros.append(c)
		# O da frente é um pouco mais rápido: o pelotão se espalha em vez de travar na primeira curva.
		var p := PilotoAutomatico.new(c, _dados)
		p.confianca = 0.8 - 0.018 * i
		p.faixa = LADO_GRID * 0.6 * (1.0 if i % 2 else -1.0)
		p.a_cada = 4
		p.vez = i
		c.add_child(p)
		_pilotos.append(p)
		_parado.append(0.0)
	var todos: Array[Carro] = carros.duplicate()
	todos.append(_jogador)
	for p in _pilotos:
		p.outros = todos
