class_name ConstrutorCenario
extends RefCounted
## Guard-rail, arquibancadas, pórtico e placas em volta da pista. Chamado por gerar_pista.gd.

const MURETA := 15.0
## Perfil do guard-rail em W: afastamento para fora e altura.
const PERFIL: Array[Vector2] = [
	Vector2(0.09, 0.42), Vector2(0.0, 0.5), Vector2(0.0, 0.56), Vector2(0.08, 0.62), Vector2(0.08, 0.67),
	Vector2(0.0, 0.73), Vector2(0.0, 0.79), Vector2(0.09, 0.87),
]
const FILAS := 8
const COMPRIMENTO := 26.0
## Pontos da reta principal onde ficam as arquibancadas.
const ARQUIBANCADAS: Array[int] = [-14, 0, 14, 28]
const CONCRETO := Color(0.36, 0.35, 0.33)
const ACO := Color(0.2, 0.21, 0.23)
const CORES_ROUPA: Array[Color] = [
	Color(0.5, 0.04, 0.03), Color(0.6, 0.6, 0.58), Color(0.03, 0.09, 0.35), Color(0.65, 0.42, 0.03),
	Color(0.03, 0.03, 0.035), Color(0.04, 0.24, 0.08), Color(0.2, 0.32, 0.5), Color(0.28, 0.26, 0.25),
]

var dados: DadosPista
var livre := {-1.0: [] as Array[bool], 1.0: [] as Array[bool]}
var _solidos := MontadorMalha.new()
var _letras := SurfaceTool.new()
var _sorte := RandomNumberGenerator.new()


func _init(pista: DadosPista) -> void:
	dados = pista
	_sorte.seed = 11
	_letras.begin(Mesh.PRIMITIVE_TRIANGLES)
	# O guard-rail some onde bateria em outro trecho da pista.
	for lado: float in [-1.0, 1.0]:
		for i in dados.total():
			var p := dados.posicao_em(i, lado * MURETA).origin
			var q := dados.pontos[dados.mais_proximo(p)]
			livre[lado].append(Vector2(p.x - q.x, p.z - q.z).length() > MURETA - 0.25)


func tem_mureta(i: int, lado: float) -> bool:
	return livre[lado][posmod(i, dados.total())] and livre[lado][posmod(i + 1, dados.total())]


func guard_rail() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var estacas: Array[Transform3D] = []
	for lado: float in [-1.0, 1.0]:
		for i in dados.total():
			if not tem_mureta(i, lado):
				continue
			if i % 2 == 0:
				estacas.append(dados.posicao_em(i, lado * (MURETA + 0.17), 0.0))
			for k in PERFIL.size() - 1:
				_tira(st, i, lado, PERFIL[k], PERFIL[k + 1])
	dados.estacas = estacas
	st.generate_normals()
	return st.commit()


func _tira(st: SurfaceTool, i: int, lado: float, de: Vector2, ate: Vector2) -> void:
	var cantos: Array[Vector3] = []
	for j: int in [i, i + 1]:
		for p: Vector2 in [de, ate]:
			cantos.append(dados.posicao_em(j, lado * (MURETA + p.x), p.y).origin)
	var ordem := [0, 1, 2, 2, 1, 3]
	if lado > 0.0:
		ordem.reverse()
	for k: int in ordem:
		st.set_uv(Vector2((i + k / 2) * dados.passo, PERFIL[0].y))
		st.add_vertex(cantos[k])


func montar_estruturas() -> void:
	for i in ARQUIBANCADAS:
		_arquibancada(dados.posicao_em(i, MURETA + 4.0, 0.9))
	_portico()
	_propagandas()
	_placas_de_distancia()


func solidos() -> ArrayMesh:
	return _solidos.fechar(0.75)


func letreiros() -> ArrayMesh:
	return _letras.commit()


## Longe das arquibancadas, para as árvores não atravessarem a cobertura.
func lugar_vago(p: Vector3) -> bool:
	for i in ARQUIBANCADAS:
		if p.distance_to(dados.posicao_em(i, MURETA + 9.0).origin) < 19.0:
			return false
	return true


## x para fora da pista, y para cima, z ao longo dela.
func _bloco(t: Transform3D, tamanho: Vector3, centro: Vector3, cor: Color, giro := Basis.IDENTITY) -> void:
	_solidos.caixa(tamanho, t * centro, cor, t.basis * giro)


func _arquibancada(t: Transform3D) -> void:
	for k in FILAS:
		var altura := 0.9 + k * 0.42
		_bloco(t, Vector3(0.8, altura + 2.2, COMPRIMENTO), Vector3(0.4 + k * 0.8, (altura - 2.2) * 0.5, 0),
				CONCRETO * (0.9 + 0.1 * (k % 2)))
		var assento := Color(0.05, 0.13, 0.36) if k % 4 < 2 else Color(0.5, 0.5, 0.48)
		_bloco(t, Vector3(0.36, 0.1, COMPRIMENTO - 1.0), Vector3(0.55 + k * 0.8, altura + 0.36, 0), assento)
		_fila_de_publico(t, Vector3(0.5 + k * 0.8, altura + 0.38, 0))
	var fundo := FILAS * 0.8
	_bloco(t, Vector3(0.15, 7.6, COMPRIMENTO), Vector3(fundo + 0.1, 2.2, 0), Color(0.42, 0.43, 0.44))
	for z in range(-2, 3):
		_bloco(t, Vector3(0.22, 1.9, 0.22), Vector3(fundo - 0.1, 6.6, z * 6.2), ACO)
		_bloco(t, Vector3(8.2, 0.28, 0.16), Vector3(3.3, 7.35, z * 6.2), ACO, Basis(Vector3.BACK, -0.09))
	_bloco(t, Vector3(8.6, 0.12, COMPRIMENTO + 1.0), Vector3(3.2, 7.6, 0), Color(0.5, 0.51, 0.52), Basis(Vector3.BACK, -0.09))
	_bloco(t, Vector3(0.12, 0.55, COMPRIMENTO + 1.0), Vector3(-1.08, 7.88, 0), Color(0.5, 0.04, 0.03))
	for lado: float in [-1.0, 1.0]:
		_bloco(t, Vector3(0.06, 0.06, COMPRIMENTO), Vector3(0.05, 1.5 + lado * 0.25, 0), Color(0.6, 0.6, 0.6))
	var n := int(COMPRIMENTO / 6.5)
	for k in n:
		_letreiro(t * Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-0.02, 0.2, (k - (n - 1) * 0.5) * 6.5)),
				Vector2(4.8, 1.2), _marca(k + 2))


func _fila_de_publico(t: Transform3D, inicio: Vector3) -> void:
	var z := -COMPRIMENTO * 0.5 + 0.9
	while z < COMPRIMENTO * 0.5 - 0.9:
		z += 0.55
		if _sorte.randf() > 0.68:
			continue
		var giro := t.basis * Basis(Vector3.UP, _sorte.randf_range(-0.4, 0.4))
		var pessoa := Transform3D(giro.scaled(Vector3.ONE * _sorte.randf_range(0.9, 1.1)), t * (inicio + Vector3(0, 0, z)))
		dados.publico.append(pessoa)
		var cor: Color = CORES_ROUPA[_sorte.randi() % CORES_ROUPA.size()]
		dados.publico_cor.append(Color(cor.r, cor.g, cor.b, _sorte.randf()))


## Vão de um guard-rail ao outro: nada para bater dentro da pista.
func _portico() -> void:
	var t := dados.posicao_em(0)
	for lado: float in [-1.0, 1.0]:
		for z: float in [-0.35, 0.35]:
			_bloco(t, Vector3(0.22, 7.6, 0.22), Vector3(lado * (MURETA + 0.9), 3.4, z), ACO)
	for y: float in [5.7, 7.1]:
		for z: float in [-0.35, 0.35]:
			_bloco(t, Vector3(MURETA * 2 + 2.0, 0.14, 0.14), Vector3(0, y, z), ACO)
	for k in 21:
		_bloco(t, Vector3(0.07, 1.85, 0.07), Vector3((k - 10) * 1.55, 6.4, 0.35), ACO, Basis(Vector3.BACK, 0.85 * (1 - 2 * (k % 2))))
	_bloco(t, Vector3(12.4, 1.6, 0.2), Vector3(0, 6.4, 0.45), Color(0.03, 0.03, 0.035))
	_letreiro(t * Transform3D(Basis.IDENTITY, Vector3(0, 6.4, 0.57)), Vector2(12, 1.5), Rect2(0, 0.5, 1, 0.125))
	_letreiro(t * Transform3D(Basis(Vector3.UP, PI), Vector3(0, 6.4, 0.33)), Vector2(12, 1.5), Rect2(0, 0.5, 1, 0.125))


## Atrás do guard-rail, do lado de fora das curvas e em trechos da reta.
func _propagandas() -> void:
	var qual := 0
	for i in range(4, dados.total() - 4, 3):
		var curva := dados.curvatura[i]
		var lado := -signf(curva)
		if absf(curva) < 1.0 / 90.0:
			if i % 60 > 26:
				continue
			lado = -1.0
		if not (tem_mureta(i, lado) and tem_mureta(i + 2, lado)):
			continue
		var a := dados.posicao_em(i, lado * (MURETA + 0.55), 1.35).origin
		var b := dados.posicao_em(i + 2, lado * (MURETA + 0.55), 1.35).origin
		var para_pista := (dados.pontos[(i + 1) % dados.total()] - (a + b) * 0.5) * Vector3(1, 0, 1)
		var t := Transform3D(Basis.looking_at(-para_pista.normalized(), Vector3.UP), (a + b) * 0.5)
		_bloco(t, Vector3(4.1, 1.08, 0.06), Vector3(0, 0, -0.05), Color(0.3, 0.3, 0.3))
		for x: float in [-1.6, 1.6]:
			_bloco(t, Vector3(0.08, 1.9, 0.08), Vector3(x, -0.7, -0.12), ACO)
		_letreiro(t, Vector2(4, 1), _marca(qual / 3))
		qual += 1


func _marca(k: int) -> Rect2:
	return Rect2((k % 2) * 0.5, (k / 2 % 4) * 0.125, 0.5, 0.125)


## 150, 100 e 50 m antes de cada curva forte que vem depois de um trecho reto.
func _placas_de_distancia() -> void:
	var n := dados.total()
	for i in n:
		if absf(dados.curvatura[i]) < 1.0 / 60.0:
			continue
		var reto := true
		for d in range(1, 45):
			reto = reto and absf(dados.curvatura[posmod(i - d, n)]) < 1.0 / 60.0
		if not reto:
			continue
		var lado := -signf(dados.curvatura[i])
		for k in 3:
			var t := dados.posicao_em(i - [75, 50, 25][k], lado * 9.4, 1.0)
			_bloco(t, Vector3(1.06, 1.06, 0.05), Vector3(0, 0.1, -0.04), Color(0.3, 0.3, 0.3))
			_bloco(t, Vector3(0.07, 1.3, 0.05), Vector3(0, -0.9, -0.04), ACO)
			_letreiro(t * Transform3D(Basis.IDENTITY, Vector3(0, 0.1, 0)), Vector2(1, 1), Rect2(k * 0.25, 0.625, 0.25, 0.25))


## Retângulo de frente para +z, com um recorte do atlas de letreiros.
func _letreiro(t: Transform3D, tamanho: Vector2, recorte: Rect2) -> void:
	for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1)]:
		_letras.set_uv(recorte.position + recorte.size * (c * 0.98 + Vector2.ONE * 0.01))
		_letras.set_normal(t.basis.z)
		_letras.add_vertex(t * Vector3((c.x - 0.5) * tamanho.x, (0.5 - c.y) * tamanho.y, 0))
