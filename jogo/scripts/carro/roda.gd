class_name Roda
extends RefCounted
## Uma roda: contato por raycast, suspensão e pneu com forças combinadas.

const ALTURA_RAIO := 0.55
## Abaixo desta velocidade o escorregamento usa este divisor, para não dividir por zero.
const VELOCIDADE_MINIMA := 3.0
const SUBPASSOS := 3
const TEMPERATURA_AR := 28.0

var dados: DadosCarro
var dianteira: bool
var eixo: int
var posicao: Vector3
var carga_estatica: float

var esterco := 0.0
var velocidade_angular := 0.0
var giro := 0.0
var no_chao := false
var ponto := Vector3.ZERO
var normal := Vector3.UP
var superficie := Superficie.Tipo.ASFALTO
var deflexao := 0.0
var carga := 0.0
var temperatura := 60.0
## Escorregamento dividido pelo valor de pico: acima de 1 o pneu está escorregando.
var escorregamento_x := 0.0
var escorregamento_y := 0.0
var velocidade_x := 0.0
var velocidade_y := 0.0
var forca := Vector2.ZERO

var _pico_y: float
var _b: float
var _limite := 0.0


func _init(d: DadosCarro, frente: bool, lado: float) -> void:
	dados = d
	dianteira = frente
	eixo = 0 if frente else 1
	var fracao := d.peso_dianteiro if frente else 1.0 - d.peso_dianteiro
	# O CG fica na origem em Z; cada eixo se afasta dele conforme a distribuição de peso.
	var z := -d.entre_eixos * (1.0 - d.peso_dianteiro) if frente else d.entre_eixos * d.peso_dianteiro
	posicao = Vector3(lado * d.bitola * 0.5, 0.0, z)
	carga_estatica = d.massa * 9.8 * fracao * 0.5
	deflexao = d.curso_retorno
	_pico_y = tan(deg_to_rad(d.pico_lateral_graus))
	_b = tan(PI / (2.0 * d.queda_apos_pico))


func detectar(espaco: PhysicsDirectSpaceState3D, corpo: Transform3D, excluir: Array[RID]) -> void:
	var de := corpo * (posicao + Vector3.UP * ALTURA_RAIO)
	var ate := corpo * (posicao + Vector3.DOWN * dados.curso_retorno)
	var consulta := PhysicsRayQueryParameters3D.create(de, ate, 1, excluir)
	var toque := espaco.intersect_ray(consulta)
	no_chao = not toque.is_empty()
	if not no_chao:
		deflexao = 0.0
		return
	ponto = toque.position
	normal = toque.normal
	superficie = Superficie.de(toque.collider)
	deflexao = dados.curso_retorno + ALTURA_RAIO - de.distance_to(ponto)


## Força vertical. `deflexao_oposta` é a da outra roda do eixo (barra estabilizadora).
func calcular_carga(velocidade_ponto: Vector3, deflexao_oposta: float) -> void:
	if not no_chao:
		carga = 0.0
		return
	var v := -velocidade_ponto.dot(normal)
	var c := dados.amortecedor_compressao[eixo] if v > 0.0 else dados.amortecedor_retorno[eixo]
	carga = carga_estatica + dados.mola[eixo] * (deflexao - dados.curso_retorno) + c * v
	carga += dados.barra[eixo] * (deflexao - deflexao_oposta)
	var excesso := deflexao - dados.curso_retorno - dados.curso_compressao
	if excesso > 0.0:
		carga += dados.batente * excesso
	carga = clampf(carga, 0.0, carga_estatica * 6.0)


## Resolve rotação da roda e força do pneu. Devolve a força no mundo, no ponto de contato.
func calcular_pneu(corpo: Basis, velocidade_ponto: Vector3, torque: float, torque_freio: float,
		inercia: float, dt: float) -> Vector3:
	if not no_chao:
		forca = Vector2.ZERO
		escorregamento_x = 0.0
		escorregamento_y = 0.0
		velocidade_angular += torque / inercia * dt
		velocidade_angular = move_toward(velocidade_angular, 0.0, torque_freio / inercia * dt)
		_atualizar(0.0, dt)
		return Vector3.ZERO
	var frente := -corpo.z * cos(esterco) + corpo.x * sin(esterco)
	frente = (frente - normal * frente.dot(normal)).normalized()
	var direita := frente.cross(normal)
	velocidade_x = velocidade_ponto.dot(frente)
	velocidade_y = velocidade_ponto.dot(direita)
	_limite = carga * _aderencia()
	var raio := dados.raio
	var rolamento := dados.resistencia_rolamento * Superficie.ROLAMENTO[superficie] * carga * raio
	var passo := dt / SUBPASSOS
	var delta := 0.01 * maxf(absf(velocidade_x), VELOCIDADE_MINIMA) / raio
	var soma := Vector2.ZERO
	for i in SUBPASSOS:
		# Passo implícito: a rigidez do pneu é grande demais para integrar de forma direta.
		var f := _forca_pneu(velocidade_angular)
		var rigidez := maxf((_forca_pneu(velocidade_angular + delta).x - f.x) / delta, 0.0)
		var divisor := inercia / passo + raio * rigidez
		velocidade_angular += (torque - f.x * raio) / divisor
		velocidade_angular = move_toward(velocidade_angular, 0.0, (torque_freio + rolamento) / divisor)
		soma += _forca_pneu(velocidade_angular)
	forca = soma / SUBPASSOS
	var ref := maxf(absf(velocidade_x), VELOCIDADE_MINIMA)
	escorregamento_x = (velocidade_angular * raio - velocidade_x) / ref / dados.pico_longitudinal
	escorregamento_y = velocidade_y / ref / _pico_y
	var potencia := absf(forca.x * (velocidade_angular * raio - velocidade_x)) + absf(forca.y * velocidade_y)
	_atualizar(potencia, dt)
	return frente * forca.x + direita * forca.y


func intensidade() -> float:
	return Vector2(escorregamento_x, escorregamento_y).length() if no_chao else 0.0


func _forca_pneu(rotacao: float) -> Vector2:
	var ref := maxf(absf(velocidade_x), VELOCIDADE_MINIMA)
	var sx := (rotacao * dados.raio - velocidade_x) / ref / dados.pico_longitudinal
	var sy := velocidade_y / ref / _pico_y
	var s := sqrt(sx * sx + sy * sy)
	if s < 1e-5:
		return Vector2.ZERO
	# Curva do tipo Pacejka, normalizada para ter o máximo em s = 1.
	var f := _limite * sin(dados.queda_apos_pico * atan(_b * s)) / s
	return Vector2(f * sx, -f * sy)


func _aderencia() -> float:
	var mu := dados.aderencia[eixo] * Superficie.ADERENCIA[superficie]
	mu *= clampf(1.0 - dados.sensibilidade_carga * (carga / carga_estatica - 1.0), 0.6, 1.15)
	var desvio := (temperatura - dados.temperatura_ideal) / 60.0
	return mu * (1.0 - dados.perda_temperatura * minf(desvio * desvio, 1.0))


func _atualizar(potencia: float, dt: float) -> void:
	giro = fmod(giro + velocidade_angular * dt, TAU)
	var troca := 0.02 + 0.0008 * absf(velocidade_angular)
	temperatura += (potencia * 0.00016 - (temperatura - TEMPERATURA_AR - 25.0) * troca) * dt
	temperatura = clampf(temperatura, TEMPERATURA_AR, 160.0)
