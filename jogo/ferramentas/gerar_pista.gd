extends SceneTree
## Gera a pista cinza a partir de pontos de controle. Uso: tools/gerar_pista.sh
## Salva dados, malhas, colisões e um mapa em PNG para conferência.

const PASTA := "res://pistas/cinza/"
const PASSO := 2.0
const LARGURA := 11.0
const ZEBRA := 1.1
const CELULA := 5.0
const DISTANCIA_MURETA := ConstrutorCenario.MURETA
const ARVORES := 1700
## Altura do quadro de cada árvore do atlas, em metros: três pinheiros e uma folhosa.
const ALTURAS: Array[float] = [14.0, 12.5, 12.0, 21.0]
## x, altura, z. Sentido anti-horário visto de cima.
const CONTROLE: Array[Vector3] = [
	# Reta principal e curva 1, média
	Vector3(-60, 0, 120), Vector3(60, 0, 121), Vector3(170, 0, 120), Vector3(226, 0.5, 106),
	# Subida e grampo
	Vector3(246, 2, 58), Vector3(246, 4.5, -20), Vector3(242, 6, -88), Vector3(220, 6.5, -112),
	Vector3(198, 6.5, -88), Vector3(192, 6, -35),
	# Sequência em S
	Vector3(170, 5, 2), Vector3(125, 4.5, 10), Vector3(90, 5, -20), Vector3(95, 6.5, -75),
	# Curva longa no topo e descida
	Vector3(80, 8, -130), Vector3(30, 8.5, -155), Vector3(-20, 8, -130), Vector3(-38, 6.5, -75),
	Vector3(-70, 5, -40), Vector3(-110, 5, -62), Vector3(-125, 6, -115), Vector3(-165, 6.5, -150),
	# Curva rápida e volta para a reta
	Vector3(-212, 5, -125), Vector3(-226, 3, -50), Vector3(-224, 1, 30), Vector3(-205, 0, 88),
	Vector3(-165, 0, 116), Vector3(-110, 0, 120),
]

var dados := DadosPista.new()
var ondas := FastNoiseLite.new()
var cenario: ConstrutorCenario


func _init() -> void:
	ondas.seed = 7
	ondas.frequency = 0.008
	_tracar()
	var estatisticas := _conferir()
	_salvar("asfalto", _faixa(-LARGURA * 0.5, LARGURA * 0.5, 0.0, 0.0, 4))
	_salvar("zebra", _zebras())
	_salvar("acostamento", _acostamento())
	_salvar("terreno", _terreno())
	cenario = ConstrutorCenario.new(dados)
	# A colisão é uma parede lisa; o que se vê é o perfil em W.
	ResourceSaver.save(_muretas().create_trimesh_shape(), PASTA + "mureta_colisao.res", ResourceSaver.FLAG_COMPRESS)
	_salvar_malha("mureta", cenario.guard_rail())
	cenario.montar_estruturas()
	_salvar_malha("estruturas", cenario.solidos())
	_salvar_malha("letreiros", cenario.letreiros())
	_decoracao()
	ResourceSaver.save(dados, PASTA + "dados.tres")
	_ruido()
	_mapa()
	print("PISTA ", JSON.stringify(estatisticas))
	quit(0 if estatisticas.ok else 1)


func _tracar() -> void:
	var curva := Curve3D.new()
	curva.bake_interval = 0.25
	var n := CONTROLE.size()
	for i in n + 1:
		var p := CONTROLE[i % n]
		var t := (CONTROLE[(i + 1) % n] - CONTROLE[(i + n - 1) % n]).normalized()
		var antes := p.distance_to(CONTROLE[(i + n - 1) % n]) * 0.36
		var depois := p.distance_to(CONTROLE[(i + 1) % n]) * 0.36
		curva.add_point(p, -t * antes, t * depois)
	var comprimento := curva.get_baked_length()
	var total := roundi(comprimento / PASSO)
	var pontos := PackedVector3Array()
	for i in total:
		pontos.append(curva.sample_baked(comprimento * i / total, true))
	# Suaviza para tirar mudanças bruscas de curvatura entre os pontos de controle.
	for volta in 60:
		var novo := pontos.duplicate()
		for i in total:
			novo[i] = (pontos[posmod(i - 1, total)] + pontos[i] * 2.0 + pontos[(i + 1) % total]) * 0.25
		pontos = novo
	dados.nome = "Pista cinza"
	dados.passo = PASSO
	dados.largura = LARGURA
	dados.pontos = pontos
	var soma := 0.0
	for i in total:
		soma += pontos[i].distance_to(pontos[(i + 1) % total])
		var a := pontos[i] - pontos[posmod(i - 3, total)]
		var b := pontos[(i + 3) % total] - pontos[i]
		var angulo := Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))
		dados.curvatura.append(angulo / ((a.length() + b.length()) * 0.5))
	dados.comprimento = soma


func _conferir() -> Dictionary:
	var maior := 0.0
	var rampa := 0.0
	var folga := INF
	var n := dados.total()
	for i in n:
		maior = maxf(maior, absf(dados.curvatura[i]))
		rampa = maxf(rampa, absf(dados.direcao(i).y))
		for j in range(i + 40, n):
			if n - (j - i) > 40:
				folga = minf(folga, dados.pontos[i].distance_to(dados.pontos[j]))
	var raio := 1.0 / maior
	return {"comprimento": roundi(dados.comprimento), "raio_minimo": snappedf(raio, 0.1),
		"rampa_maxima": snappedf(rampa, 0.001), "menor_folga": snappedf(folga, 0.1),
		"ok": raio > 14.0 and folga > 30.0 and rampa < 0.09}


## Faixa ao longo da pista. UV: x = metros a partir do centro, y = metros percorridos.
func _faixa(de: float, ate: float, h_de: float, h_ate: float, divisoes: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := dados.total()
	for i in n + 1:
		for k in divisoes + 1:
			var t := float(k) / divisoes
			var lado := lerpf(de, ate, t)
			st.set_uv(Vector2(lado, i * dados.comprimento / n))
			st.add_vertex(dados.posicao_em(i, lado, lerpf(h_de, h_ate, t)).origin)
	for i in n:
		for k in divisoes:
			var a := i * (divisoes + 1) + k
			var b := a + divisoes + 1
			for v: int in [a, b, a + 1, a + 1, b, b + 1]:
				st.add_index(v)
	return _fechar(st)


func _zebras() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := dados.total()
	for i in n:
		for lado: float in [-1.0, 1.0]:
			var x0 := lado * LARGURA * 0.5
			var x1 := lado * (LARGURA * 0.5 + ZEBRA)
			if _tem_zebra(i) and _tem_zebra(i + 1):
				_quadra(st, i, x0, 0.004, lerpf(x0, x1, 0.75), 0.045, lado)
				_quadra(st, i, lerpf(x0, x1, 0.75), 0.045, x1, 0.0, lado)
	return _fechar(st)


func _tem_zebra(i: int) -> bool:
	var n := dados.total()
	for d in range(-5, 6, 5):
		if absf(dados.curvatura[posmod(i + d, n)]) > 1.0 / 85.0:
			return true
	return false


func _acostamento() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in dados.total():
		for lado: float in [-1.0, 1.0]:
			var x := LARGURA * 0.5
			_quadra(st, i, lado * x, -0.004, lado * (x + ZEBRA), -0.02, lado)
			_quadra(st, i, lado * (x + ZEBRA), -0.02, lado * (x + ZEBRA + 3.0), -0.32, lado)
	return _fechar(st)


func _quadra(st: SurfaceTool, i: int, x0: float, h0: float, x1: float, h1: float, lado: float) -> void:
	var a := dados.posicao_em(i, x0, h0).origin
	var b := dados.posicao_em(i, x1, h1).origin
	var c := dados.posicao_em(i + 1, x0, h0).origin
	var d := dados.posicao_em(i + 1, x1, h1).origin
	var v0 := i * PASSO
	var v1 := (i + 1) * PASSO
	var cantos := [[a, x0, v0], [c, x0, v1], [b, x1, v0], [b, x1, v0], [c, x0, v1], [d, x1, v1]]
	if lado < 0.0:
		cantos.reverse()
	for p: Array in cantos:
		st.set_uv(Vector2(p[1], p[2]))
		st.add_vertex(p[0])


## Terreno em grade: acompanha a altura da pista próxima, um pouco abaixo dela.
func _terreno() -> ArrayMesh:
	var caixa := AABB(dados.pontos[0], Vector3.ZERO)
	for p in dados.pontos:
		caixa = caixa.expand(p)
	caixa = caixa.grow(110.0)
	var colunas := ceili(caixa.size.x / CELULA)
	var linhas := ceili(caixa.size.z / CELULA)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in linhas + 1:
		for c in colunas + 1:
			var p := Vector3(caixa.position.x + c * CELULA, 0, caixa.position.z + l * CELULA)
			p.y = _altura_terreno(p)
			st.set_uv(Vector2(p.x, p.z))
			st.add_vertex(p)
	for l in linhas:
		for c in colunas:
			var a := l * (colunas + 1) + c
			var b := a + colunas + 1
			for v: int in [a, a + 1, b, b, a + 1, b + 1]:
				st.add_index(v)
	return _fechar(st)


## Parede de colisão atrás do guard-rail visível.
func _muretas() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for lado: float in [-1.0, 1.0]:
		var x := lado * DISTANCIA_MURETA
		var fora := lado * (DISTANCIA_MURETA + 0.35)
		for i in dados.total():
			if cenario.tem_mureta(i, lado):
				_quadra(st, i, x, -0.6, x, 0.85, lado)
				_quadra(st, i, x, 0.85, fora, 0.85, lado)
				_quadra(st, i, fora, 0.85, fora, -0.6, lado)
	return _fechar(st)


func _fechar(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


func _salvar(nome: String, malha: ArrayMesh) -> void:
	_salvar_malha(nome, malha)
	ResourceSaver.save(malha.create_trimesh_shape(), PASTA + nome + "_colisao.res", ResourceSaver.FLAG_COMPRESS)


func _salvar_malha(nome: String, malha: ArrayMesh) -> void:
	ResourceSaver.save(malha, PASTA + nome + ".res", ResourceSaver.FLAG_COMPRESS)


## Floresta em grupos e postes de beira de pista: dão referência de velocidade.
func _decoracao() -> void:
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 42
	var arvores: Array[Transform3D] = []
	var tipos := PackedByteArray()
	while arvores.size() < ARVORES:
		var i := sorte.randi() % dados.total()
		var lado := signf(sorte.randf() - 0.5) * sorte.randf_range(20.0, 105.0)
		var p := dados.posicao_em(i, lado).origin
		var q := dados.pontos[dados.mais_proximo(p)]
		# Clareiras: o ruído decide onde a mata é fechada.
		var mata := ondas.get_noise_2d(p.x * 1.6 + 300.0, p.z * 1.6) + sorte.randf_range(-0.25, 0.25)
		if Vector2(p.x - q.x, p.z - q.z).length() < 20.0 or mata < -0.12 or not cenario.lugar_vago(p):
			continue
		p.y = _altura_terreno(p) - 0.15
		var folhosa := ondas.get_noise_2d(p.x, p.z * 1.3 - 500.0) + sorte.randf_range(-0.2, 0.2) > 0.12
		var tipo := 3 if folhosa else sorte.randi() % 3
		var altura := ALTURAS[tipo] * sorte.randf_range(0.8, 1.3)
		tipos.append(tipo)
		arvores.append(Transform3D(Basis(Vector3.UP, sorte.randf() * TAU).scaled(Vector3.ONE * altura), p))
	var postes: Array[Transform3D] = []
	for i in range(0, dados.total(), 10):
		for lado: float in [-1.0, 1.0]:
			postes.append(dados.posicao_em(i, lado * (LARGURA * 0.5 + 2.6), -0.15))
	dados.arvores = arvores
	dados.arvores_tipo = tipos
	dados.postes = postes


## Média das alturas da pista, com muito mais peso para o trecho mais próximo.
func _altura_terreno(p: Vector3) -> float:
	var peso := 0.0
	var altura := 0.0
	var perto := INF
	for i in range(0, dados.total(), 2):
		var q := dados.pontos[i]
		var d2 := (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z)
		var w := 1.0 / ((d2 + 4.0) * (d2 + 4.0))
		peso += w
		altura += q.y * w
		perto = minf(perto, d2)
	var longe := smoothstep(22.0, 90.0, sqrt(perto))
	return altura / peso - 0.2 + longe * (ondas.get_noise_2d(p.x, p.z) * 9.0 + 5.0)


func _ruido() -> void:
	var ruido := FastNoiseLite.new()
	ruido.seed = 3
	ruido.frequency = 0.03
	ruido.fractal_octaves = 5
	ruido.fractal_gain = 0.65
	var imagem := ruido.get_seamless_image(256, 256)
	imagem.convert(Image.FORMAT_L8)
	imagem.generate_mipmaps()
	ResourceSaver.save(ImageTexture.create_from_image(imagem), "res://materiais/ruido.res", ResourceSaver.FLAG_COMPRESS)


func _mapa() -> void:
	var imagem := Image.create(560, 400, false, Image.FORMAT_RGB8)
	imagem.fill(Color(0.1, 0.12, 0.1))
	for i in dados.total():
		for k in range(-5, 6):
			var p := dados.posicao_em(i, k).origin
			var cor := Color(0.5, 0.5, 0.5) if i > 5 else Color.RED
			if absi(k) == 5 and _tem_zebra(i):
				cor = Color(1, 0.6, 0.1)
			imagem.set_pixel(clampi(int(p.x + 270), 0, 559), clampi(int(p.z + 210), 0, 399), cor)
	imagem.save_png(ProjectSettings.globalize_path("res://").path_join("../docs/capturas/mapa_cinza.png"))
