class_name PilotoAutomatico
extends Node
## Piloto simples: usado nos testes e nas capturas. Dirige pelos mesmos comandos do jogador.

var carro: Carro
var dados: DadosPista
## Fração da aderência que ele aceita usar.
var confianca := 0.8
## Metros para o lado do centro da pista.
var faixa := 0.0
## Decide uma vez a cada tantos passos da física; `vez` espalha os pilotos entre os passos.
var a_cada := 1
var vez := 0
## Carros que ele enxerga, para não bater em quem vai à frente.
var outros: Array[Carro] = []

var _indice := -1
var _passo := 0


func _init(c: Carro, d: DadosPista) -> void:
	carro = c
	dados = d
	process_physics_priority = -10


## Depois de mudar o carro de lugar: procura a posição na pista inteira.
func recomecar() -> void:
	_indice = -1


func _physics_process(_dt: float) -> void:
	_passo += 1
	if (_passo + vez) % a_cada != 0:
		return
	# Longe de onde deveria estar: foi mudado de lugar.
	if _indice >= 0 and carro.global_position.distance_squared_to(dados.pontos[_indice]) > 900.0:
		recomecar()
	_indice = dados.mais_proximo(carro.global_position, _indice, 6)
	var v := maxf(carro.velocidade, 0.0)
	var adiante := dados.posicao_em(_indice + roundi((5.0 + v * 0.42) / dados.passo), faixa).origin
	var local := carro.global_transform.affine_inverse() * adiante
	var curva := 2.0 * local.x / maxf(local.x * local.x + local.z * local.z, 1.0)
	var esterco := atan(curva * carro.dados.entre_eixos)
	var limite := absf(carro.assistencias.angulo_direcao(1.0, carro.dados, Vector3(0, 0, -v)))
	carro.entrada.direcao = clampf(esterco * 1.25 / limite, -1.0, 1.0)
	var alvo := minf(_velocidade_alvo(v), _limite_do_transito(v))
	carro.entrada.acelerador = clampf((alvo - v) * 0.6, 0.0, 1.0)
	carro.entrada.freio = clampf((v - alvo - 0.5) * 0.35, 0.0, 1.0)


## Maior velocidade que ainda permite frear para todas as curvas à frente.
func _velocidade_alvo(v: float) -> float:
	var g := 9.8 * carro.dados.aderencia.x * confianca
	var alvo := 90.0
	for k in range(0, roundi((v * v / (2.0 * g) + 25.0) / dados.passo)):
		var c := absf(dados.curvatura[posmod(_indice + k, dados.total())])
		var na_curva := g / maxf(c, 0.0005)
		alvo = minf(alvo, sqrt(na_curva + 2.0 * g * 0.75 * k * dados.passo))
	return alvo


## Velocidade que mantém distância de quem está à frente no mesmo caminho.
func _limite_do_transito(v: float) -> float:
	var limite := INF
	for outro in outros:
		if outro == carro:
			continue
		var onde := outro.global_position * carro.global_transform
		var distancia := -onde.z - 4.2
		if distancia < -2.0 or distancia > 12.0 + v or absf(onde.x) > 1.9:
			continue
		var dele := maxf(outro.linear_velocity.dot(-carro.global_basis.z), 0.0)
		limite = minf(limite, dele + maxf(distancia - 1.5 - v * 0.12, -4.0) * 0.8)
	return maxf(limite, 0.0)
