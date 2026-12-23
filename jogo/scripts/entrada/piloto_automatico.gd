class_name PilotoAutomatico
extends Node
## Piloto simples: usado nos testes e nas capturas. Dirige pelos mesmos comandos do jogador.

var carro: Carro
var dados: DadosPista
## Fração da aderência que ele aceita usar.
var confianca := 0.8

var _indice := -1


func _init(c: Carro, d: DadosPista) -> void:
	carro = c
	dados = d
	process_physics_priority = -10


func _physics_process(_dt: float) -> void:
	_indice = dados.mais_proximo(carro.global_position, _indice)
	var v := maxf(carro.velocidade, 0.0)
	var adiante := dados.pontos[posmod(_indice + roundi((5.0 + v * 0.42) / dados.passo), dados.total())]
	var local := carro.global_transform.affine_inverse() * adiante
	var curva := 2.0 * local.x / maxf(local.x * local.x + local.z * local.z, 1.0)
	var esterco := atan(curva * carro.dados.entre_eixos)
	var limite := absf(carro.assistencias.angulo_direcao(1.0, carro.dados, Vector3(0, 0, -v)))
	carro.entrada.direcao = clampf(esterco * 1.25 / limite, -1.0, 1.0)
	var alvo := _velocidade_alvo(v)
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
