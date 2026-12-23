class_name Carro
extends RigidBody3D
## Junta rodas, transmissão e assistências. Só simulação: visual, som e câmera leem daqui.

signal marcha_trocada
## Pancada em carro ou parede. `tranco` é a mudança de velocidade em um passo (m/s, no mundo).
signal batida(tranco: Vector3)

## Mudança de velocidade em um passo que só uma pancada produz: pneu e freio ficam 5 vezes abaixo.
const TRANCO_MINIMO := 0.45

@export var dados: DadosCarro

var entrada := EntradaCarro.new()
var assistencias := Assistencias.new()
var transmissao: Transmissao
## Ordem: dianteira esquerda, dianteira direita, traseira esquerda, traseira direita.
var rodas: Array[Roda] = []
var velocidade := 0.0
var velocidade_local := Vector3.ZERO
var aceleracao_local := Vector3.ZERO
## Enquanto travado (largada, menu), o carro fica freado.
var travado := false

var _velocidade_anterior := Vector3.ZERO
var _excluir: Array[RID] = []


## Antes de _ready, porque os nós filhos (visual, som) já precisam das rodas.
func _enter_tree() -> void:
	if transmissao:
		return
	transmissao = Transmissao.new(dados)
	for frente: bool in [true, false]:
		for lado: float in [-1.0, 1.0]:
			rodas.append(Roda.new(dados, frente, lado))


func _ready() -> void:
	mass = dados.massa
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, dados.altura_cg, 0)
	inertia = dados.inercia
	can_sleep = false
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp = 0.05
	_excluir = [get_rid()]


func reposicionar(destino: Transform3D) -> void:
	global_transform = destino
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	_velocidade_anterior = Vector3.ZERO
	transmissao.marcha = 1
	transmissao.trocando = 0.0
	transmissao.rpm = dados.rpm_marcha_lenta
	for r in rodas:
		r.velocidade_angular = 0.0
	reset_physics_interpolation()


func _physics_process(dt: float) -> void:
	var corpo := global_transform
	var base := corpo.basis
	velocidade_local = linear_velocity * base
	velocidade = -velocidade_local.z
	var tranco := linear_velocity - _velocidade_anterior
	aceleracao_local = (tranco / dt) * base
	_velocidade_anterior = linear_velocity
	if tranco.length() > TRANCO_MINIMO:
		batida.emit(tranco)
	assistencias.abs_atuando = false
	assistencias.tracao_atuando = false
	assistencias.estabilidade_atuando = false

	var pedais := _pedais()
	var esterco := assistencias.angulo_direcao(entrada.direcao, dados, velocidade_local)
	rodas[0].esterco = esterco
	rodas[1].esterco = esterco

	var centro := corpo * center_of_mass
	var velocidades: Array[Vector3] = []
	var espaco := get_world_3d().direct_space_state
	for r in rodas:
		r.detectar(espaco, corpo, _excluir)
		velocidades.append(linear_velocity + angular_velocity.cross(r.ponto - centro))
	for i in 4:
		rodas[i].calcular_carga(velocidades[i], rodas[i ^ 1].deflexao)

	var torques := _torques_motrizes(pedais.x, dt)
	var extra := assistencias.corrigir_guinada(dados, velocidade, esterco, -angular_velocity.dot(base.y))
	for i in 4:
		var r := rodas[i]
		var parte := dados.freio_dianteiro if r.dianteira else 1.0 - dados.freio_dianteiro
		var freio := pedais.y * dados.torque_freio * parte * assistencias.fator_freio(r) + extra[i]
		if entrada.freio_mao and not r.dianteira:
			freio += dados.torque_freio_mao
		var f := r.calcular_pneu(base, velocidades[i], torques[i], freio, _inercia(r), dt)
		if r.no_chao:
			apply_force(f + r.normal * r.carga, r.ponto - corpo.origin)
	_aplicar_aerodinamica(base)


## x = acelerador, y = freio. Cuida também da ré no câmbio automático.
func _pedais() -> Vector2:
	if travado:
		return Vector2(0, 1)
	if transmissao.automatico:
		if transmissao.marcha > 0 and entrada.freio > 0.5 and entrada.acelerador < 0.1 and velocidade < 0.6:
			transmissao.pedir(-1)
		elif transmissao.marcha < 0 and entrada.acelerador > 0.1 and velocidade > -0.6:
			transmissao.pedir(1)
	else:
		if entrada.subir_marcha:
			transmissao.pedir(transmissao.marcha + 1)
		if entrada.descer_marcha and _pode_reduzir():
			transmissao.pedir(transmissao.marcha - 1)
	entrada.subir_marcha = false
	entrada.descer_marcha = false
	if transmissao.trocou:
		transmissao.trocou = false
		marcha_trocada.emit()
	# No automático, em ré, os pedais trocam de função.
	if transmissao.automatico and transmissao.marcha < 0:
		return Vector2(entrada.freio * 0.6, entrada.acelerador)
	return Vector2(entrada.acelerador, entrada.freio)


func _pode_reduzir() -> bool:
	var nova := transmissao.marcha - 1
	if nova < 1:
		return velocidade < 2.0
	return velocidade / dados.raio * transmissao.relacao(nova) * Transmissao.RPM_POR_RADS < dados.rpm_corte * 1.03


func _torques_motrizes(acelerador: float, dt: float) -> PackedFloat32Array:
	acelerador = assistencias.limitar_acelerador(acelerador, rodas, dados)
	if assistencias.estabilidade_atuando:
		acelerador *= 0.4
	var tracao := dados.tracao_dianteira
	var rotacao := 0.5 * (tracao * (rodas[0].velocidade_angular + rodas[1].velocidade_angular)
			+ (1.0 - tracao) * (rodas[2].velocidade_angular + rodas[3].velocidade_angular))
	var total := transmissao.atualizar(acelerador, rotacao, velocidade, dt)
	var saida := PackedFloat32Array([0, 0, 0, 0])
	for e in 2:
		var parte := tracao if e == 0 else 1.0 - tracao
		if parte <= 0.0:
			continue
		var a := rodas[e * 2]
		var b := rodas[e * 2 + 1]
		var torque := total * parte
		# Bloqueio parcial: passa torque da roda mais rápida para a mais lenta, sem inverter as duas.
		var diferenca := a.velocidade_angular - b.velocidade_angular
		var limite := dados.precarga_diferencial + dados.bloqueio_diferencial * absf(torque)
		var passa := clampf(diferenca * _inercia(a) * 0.25 / dt, -limite, limite)
		saida[e * 2] = torque * 0.5 - passa
		saida[e * 2 + 1] = torque * 0.5 + passa
	return saida


func _inercia(r: Roda) -> float:
	var parte := dados.tracao_dianteira if r.dianteira else 1.0 - dados.tracao_dianteira
	return dados.inercia_roda + transmissao.inercia_refletida() * parte * 0.5


func _aplicar_aerodinamica(base: Basis) -> void:
	var v := linear_velocity.length()
	apply_central_force(-linear_velocity * v * 0.6125 * dados.area_arrasto)
	for e in 2:
		if dados.area_downforce[e] > 0.0:
			var onde := base * Vector3(0, 0, rodas[e * 2].posicao.z)
			apply_force(-base.y * v * v * 0.6125 * dados.area_downforce[e], onde)
