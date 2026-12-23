class_name VisualCarro
extends Node3D
## Carro provisório da Fase 1, montado por código. Só lê o estado da simulação.

const PINTURA := Color(0.78, 0.42, 0.02)
const PRETO := Color(0.025, 0.025, 0.028)
const MEIA := 0.81

@export var carro: Carro

var _rodas: Array[Node3D] = []
var _lanterna: StandardMaterial3D


func _ready() -> void:
	var lataria := MontadorMalha.new()
	_carroceria(lataria)
	_adicionar(lataria.fechar(0.38, 0.25, true))
	var cabine := MontadorMalha.new()
	_vidros(cabine)
	_adicionar(cabine.fechar(0.06, 0.3))
	_luzes()
	for r in carro.rodas:
		var no := Node3D.new()
		no.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var malha := MeshInstance3D.new()
		malha.mesh = _roda(signf(r.posicao.x))
		no.add_child(malha)
		add_child(no)
		_rodas.append(no)


func _process(_dt: float) -> void:
	for i in 4:
		var r := carro.rodas[i]
		var no := _rodas[i]
		no.position = r.posicao + Vector3.UP * (minf(r.deflexao, 0.2) - r.dados.curso_retorno + r.dados.raio)
		no.rotation = Vector3(0, -r.esterco, 0)
		(no.get_child(0) as Node3D).rotation.x = -r.giro
	var freando := carro.entrada.freio > 0.05 and carro.transmissao.marcha >= 0
	_lanterna.emission_energy_multiplier = 3.5 if freando else 0.5


func _adicionar(malha: Mesh) -> void:
	var no := MeshInstance3D.new()
	no.mesh = malha
	add_child(no)


func _x(y: float) -> float:
	return MEIA - (y - 0.3) * 0.07


## Perfil lateral (z, y), da frente para trás por cima e de volta por baixo, com os arcos das rodas.
func _carroceria(m: MontadorMalha) -> void:
	var zf := carro.rodas[0].posicao.z
	var zt := carro.rodas[2].posicao.z
	var perfil := PackedVector2Array([
		Vector2(-1.70, 0.30), Vector2(-1.75, 0.50), Vector2(-1.68, 0.69), Vector2(-1.55, 0.75),
		Vector2(-0.70, 0.88), Vector2(1.93, 0.93), Vector2(2.02, 0.80), Vector2(2.06, 0.50), Vector2(1.99, 0.30)])
	var cores: Array[Color] = [PRETO, PINTURA, PINTURA, PRETO, PINTURA, PINTURA, PINTURA, PRETO]
	for z: float in [zt, zf]:
		for k in 11:
			var a := PI * k / 10.0
			perfil.append(Vector2(z + cos(a) * 0.355, 0.285 + sin(a) * 0.355))
			cores.append(PRETO)
	cores.append(PRETO)
	var centro := Vector2(0.1, 0.6)
	for i in perfil.size():
		var a := perfil[i]
		var b := perfil[(i + 1) % perfil.size()]
		var fora2 := Vector2(b.y - a.y, a.x - b.x)
		if i < 8 and fora2.dot((a + b) * 0.5 - centro) < 0.0:
			fora2 = -fora2
		elif i >= 8:
			fora2 = Vector2(0, -1)
		m.poligono(PackedVector3Array([
			Vector3(-_x(a.y), a.y, a.x), Vector3(_x(a.y), a.y, a.x),
			Vector3(_x(b.y), b.y, b.x), Vector3(-_x(b.y), b.y, b.x)]), cores[i], Vector3(0, fora2.y, fora2.x))
	var tri := Geometry2D.triangulate_polygon(perfil)
	for lado: float in [-1.0, 1.0]:
		for t in range(0, tri.size(), 3):
			var v: Array[Vector3] = []
			for k in 3:
				var p := perfil[tri[t + k]]
				v.append(Vector3(lado * _x(p.y), p.y, p.x))
			m.triangulo(v[0], v[1], v[2], PINTURA, Vector3(lado, 0, 0))
		# Friso, soleira e retrovisor.
		m.caixa(Vector3(0.03, 0.07, 1.6), Vector3(lado * 0.81, 0.55, 0.24), PRETO)
		m.caixa(Vector3(0.05, 0.1, 1.62), Vector3(lado * 0.79, 0.27, 0.24), PRETO)
		m.caixa(Vector3(0.17, 0.12, 0.1), Vector3(lado * 0.83, 0.98, -0.42), PRETO)
	m.caixa(Vector3(1.66, 0.17, 0.2), Vector3(0, 0.42, -1.71), PRETO)
	m.caixa(Vector3(1.66, 0.18, 0.18), Vector3(0, 0.44, 2.02), PRETO)
	m.caixa(Vector3(0.52, 0.12, 0.02), Vector3(0, 0.66, 2.045), PRETO)
	m.caixa(Vector3(0.95, 0.12, 0.05), Vector3(0, 0.63, -1.715), PRETO)
	# Teto e colunas pintados, por cima dos vidros.
	m.caixa(Vector3(1.14, 0.045, 1.36), Vector3(0, 1.375, 0.58), PINTURA, Basis(Vector3.RIGHT, -0.02))
	m.caixa(Vector3(1.1, 0.035, 0.26), Vector3(0, 1.375, 1.36), PRETO, Basis(Vector3.RIGHT, 0.12))
	for lado: float in [-1.0, 1.0]:
		_coluna(m, lado, Vector2(-0.72, 0.87), Vector2(-0.62, 0.87), Vector2(0.0, 1.36), Vector2(-0.1, 1.36))
		_coluna(m, lado, Vector2(0.50, 0.89), Vector2(0.60, 0.89), Vector2(0.56, 1.37), Vector2(0.47, 1.37))
		_coluna(m, lado, Vector2(1.30, 0.90), Vector2(1.84, 0.92), Vector2(1.32, 1.37), Vector2(1.12, 1.37))
	m.cilindro(0.035, 0.035, 0.16, Vector3(0.45, 0.31, 2.04), Color(0.3, 0.3, 0.3), 10, Basis(Vector3.RIGHT, PI / 2))


func _x_vidro(y: float) -> float:
	return 0.755 - (y - 0.88) * 0.38


func _coluna(m: MontadorMalha, lado: float, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	var v := PackedVector3Array()
	for p: Vector2 in [a, b, c, d]:
		v.append(Vector3(lado * (_x_vidro(p.y) + 0.008), p.y, p.x))
	m.poligono(v, PINTURA, Vector3(lado, 0, 0))


func _vidros(m: MontadorMalha) -> void:
	var cor := Color(0.02, 0.025, 0.03)
	var p := [Vector2(-0.72, 0.87), Vector2(-0.08, 1.36), Vector2(1.26, 1.37), Vector2(1.84, 0.92)]
	var fora := [Vector3(0, 1, -1), Vector3(0, 1, 0), Vector3(0, 1, 1)]
	for i in 3:
		var a: Vector2 = p[i]
		var b: Vector2 = p[i + 1]
		m.poligono(PackedVector3Array([
			Vector3(-_x_vidro(a.y), a.y, a.x), Vector3(_x_vidro(a.y), a.y, a.x),
			Vector3(_x_vidro(b.y), b.y, b.x), Vector3(-_x_vidro(b.y), b.y, b.x)]), cor, fora[i])
	for lado: float in [-1.0, 1.0]:
		var v := PackedVector3Array()
		for q: Vector2 in p:
			v.append(Vector3(lado * _x_vidro(q.y), q.y, q.x))
		m.poligono(v, cor, Vector3(lado, 0, 0))


func _luzes() -> void:
	_lanterna = StandardMaterial3D.new()
	_lanterna.albedo_color = Color(0.4, 0.01, 0.01)
	_lanterna.emission_enabled = true
	_lanterna.emission = Color(1, 0.04, 0.02)
	var farol := StandardMaterial3D.new()
	farol.albedo_color = Color(0.8, 0.82, 0.85)
	farol.roughness = 0.1
	farol.emission_enabled = true
	farol.emission = Color(1, 0.95, 0.85)
	farol.emission_energy_multiplier = 0.4
	var frente := MontadorMalha.new()
	var tras := MontadorMalha.new()
	for lado: float in [-1.0, 1.0]:
		frente.caixa(Vector3(0.27, 0.13, 0.06), Vector3(lado * 0.61, 0.625, -1.715), Color.WHITE)
		tras.caixa(Vector3(0.15, 0.24, 0.05), Vector3(lado * 0.68, 0.72, 2.03), Color.WHITE)
	for par: Array in [[frente, farol], [tras, _lanterna]]:
		var no := MeshInstance3D.new()
		no.mesh = (par[0] as MontadorMalha).fechar(0.5)
		no.material_override = par[1]
		add_child(no)


func _roda(lado: float) -> Mesh:
	var m := MontadorMalha.new()
	var deitado := Basis(Vector3.BACK, PI / 2)
	var raio := carro.dados.raio
	m.cilindro(raio, raio, 0.17, Vector3.ZERO, Color(0.018, 0.018, 0.02), 28, deitado)
	m.cilindro(raio * 0.7, raio * 0.7, 0.175, Vector3.ZERO, Color(0.05, 0.05, 0.055), 24, deitado)
	for k in 6:
		var giro := Basis(Vector3.RIGHT, TAU * k / 6.0)
		m.caixa(Vector3(0.02, raio * 0.66, 0.05), giro * Vector3(0, raio * 0.35, 0) + Vector3(lado * 0.085, 0, 0),
			Color(0.55, 0.56, 0.58), giro)
	m.cilindro(0.045, 0.045, 0.2, Vector3.ZERO, Color(0.5, 0.5, 0.52), 10, deitado)
	return m.fechar(0.6)
