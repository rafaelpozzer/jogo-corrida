class_name Transmissao
extends RefCounted
## Motor, embreagem simplificada, câmbio e diferencial.

const RPM_POR_RADS := 60.0 / TAU

var dados: DadosCarro
## -1 = ré, 0 = neutro, 1 em diante = marchas.
var marcha := 1
var rpm := 900.0
var automatico := true
var trocando := 0.0
var trocou := false

var _espera := 0.0


func _init(d: DadosCarro) -> void:
	dados = d
	rpm = d.rpm_marcha_lenta


func relacao(m := marcha) -> float:
	if m == 0:
		return 0.0
	return (-dados.marcha_re if m < 0 else dados.marchas[m - 1]) * dados.diferencial_final


func pedir(nova: int) -> void:
	nova = clampi(nova, -1, dados.marchas.size())
	if nova == marcha or trocando > 0.0:
		return
	marcha = nova
	trocando = dados.tempo_troca
	trocou = true
	_espera = 0.5


## Devolve o torque total no eixo das rodas motrizes.
func atualizar(acelerador: float, rotacao_rodas: float, velocidade: float, dt: float) -> float:
	trocando = maxf(trocando - dt, 0.0)
	_espera = maxf(_espera - dt, 0.0)
	if automatico:
		_trocar_sozinho(acelerador, absf(velocidade))
	var r := relacao()
	var rpm_rodas := rotacao_rodas * r * RPM_POR_RADS
	if trocando > 0.0 or marcha == 0:
		var alvo := lerpf(dados.rpm_marcha_lenta, dados.rpm_corte, acelerador) if marcha == 0 else rpm_rodas
		rpm = lerpf(rpm, maxf(alvo, dados.rpm_marcha_lenta), 1.0 - exp(-10.0 * dt))
		return 0.0
	# Embreagem patina até as rodas alcançarem a rotação de arrancada.
	var minimo := lerpf(dados.rpm_marcha_lenta, dados.rpm_arrancada, acelerador)
	var patinando := rpm_rodas < minimo
	rpm = lerpf(rpm, maxf(rpm_rodas, minimo), 1.0 - exp(-(12.0 if patinando else 45.0) * dt))
	var torque: float
	if patinando:
		torque = dados.torque_em(minimo) * acelerador
	elif rpm_rodas > dados.rpm_corte:
		torque = -dados.freio_motor
	else:
		var arrasto := -dados.freio_motor * rpm_rodas / dados.rpm_corte
		torque = lerpf(arrasto, dados.torque_em(rpm_rodas), acelerador)
	return torque * r * (dados.eficiencia if torque > 0.0 else 1.0)


## Inércia do motor vista pelo conjunto das rodas motrizes.
func inercia_refletida() -> float:
	if trocando > 0.0 or marcha == 0:
		return 0.0
	return dados.inercia_motor * relacao() * relacao()


func _trocar_sozinho(acelerador: float, velocidade: float) -> void:
	if marcha < 1 or trocando > 0.0 or _espera > 0.0:
		return
	# Usa a velocidade do carro, e não a da roda, para não trocar por causa de patinação.
	var base := velocidade / dados.raio * RPM_POR_RADS
	var potencia := dados.rpm_potencia_maxima()
	var subir := lerpf(potencia * 0.5, minf(potencia * 1.04, dados.rpm_corte * 0.97), acelerador)
	if marcha < dados.marchas.size() and base * relacao() > subir:
		pedir(marcha + 1)
	elif marcha > 1:
		var descer := lerpf(potencia * 0.25, potencia * 0.6, acelerador)
		if base * relacao() < descer and base * relacao(marcha - 1) < subir * 0.92:
			pedir(marcha - 1)
