class_name Assistencias
extends RefCounted
## Ajudas de pilotagem. Só alteram os comandos; não criam aderência extra.

var abs_ligado := true
var tracao := true
var estabilidade := true
## 0 = direção crua, 1 = limita o esterço ao útil e ajuda no contraesterço.
var direcao := 1.0

var abs_atuando := false
var tracao_atuando := false
var estabilidade_atuando := false


func fator_freio(roda: Roda) -> float:
	if not abs_ligado or roda.velocidade_x < 2.0:
		return 1.0
	var excesso := -roda.escorregamento_x - 0.85
	if excesso <= 0.0:
		return 1.0
	abs_atuando = true
	return clampf(1.0 - excesso * 2.5, 0.05, 1.0)


func limitar_acelerador(pedido: float, rodas: Array[Roda], dados: DadosCarro) -> float:
	if not tracao or pedido <= 0.0:
		return pedido
	var maior := 0.0
	for r in rodas:
		if (dados.tracao_dianteira if r.dianteira else 1.0 - dados.tracao_dianteira) > 0.0:
			maior = maxf(maior, absf(r.escorregamento_x))
	if maior <= 0.9:
		return pedido
	tracao_atuando = true
	return pedido * clampf(1.0 - (maior - 0.9) * 1.6, 0.1, 1.0)


## Ângulo das rodas dianteiras, em radianos.
func angulo_direcao(comando: float, dados: DadosCarro, velocidade_local: Vector3) -> float:
	var maximo := deg_to_rad(dados.esterco_maximo_graus)
	var v := -velocidade_local.z
	if v < 2.0 or direcao <= 0.0:
		return comando * maximo
	# Curva mais fechada que o pneu aguenta nesta velocidade, mais o ângulo de pico do pneu.
	var util := atan(dados.entre_eixos * dados.aderencia.x * 9.8 / (v * v)) \
			+ deg_to_rad(dados.pico_lateral_graus) * 1.05
	var limite := lerpf(maximo, minf(util, maximo), direcao)
	var deriva := atan2(velocidade_local.x, v)
	var correcao := 0.0
	if absf(deriva) > deg_to_rad(3.0):
		correcao = (deriva - signf(deriva) * deg_to_rad(3.0)) * 0.9 * direcao
	return clampf(comando * limite + correcao, -maximo, maximo)


## Torque de freio extra por roda para segurar a rodada. Ordem: DE, DD, TE, TD.
func corrigir_guinada(dados: DadosCarro, velocidade: float, esterco: float, guinada: float) -> PackedFloat32Array:
	var freios := PackedFloat32Array([0, 0, 0, 0])
	if not estabilidade or velocidade < 8.0:
		return freios
	var maxima := dados.aderencia.x * 9.8 / velocidade
	var desejada := clampf(velocidade * tan(esterco) / dados.entre_eixos, -maxima, maxima)
	var erro := guinada - desejada
	# Só age quando o carro gira mais do que o pedido (sobre-esterço).
	if absf(erro) < 0.14 or signf(erro) != signf(guinada):
		return freios
	estabilidade_atuando = true
	var torque := minf((absf(erro) - 0.14) * 3500.0, dados.torque_freio * 0.4)
	# Guinada positiva = girando para a direita: freia a dianteira de fora (esquerda).
	freios[0 if guinada > 0.0 else 1] = torque
	return freios
