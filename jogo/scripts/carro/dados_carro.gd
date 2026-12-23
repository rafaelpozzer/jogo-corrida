class_name DadosCarro
extends Resource
## Todos os números de um carro. Nada disto deve aparecer fixo no código.
## Unidades: kg, m, s, N, Nm, rpm, graus. Eixo dianteiro em -Z.

@export var nome := ""

@export_group("Corpo")
@export var massa := 900.0
@export var inercia := Vector3(1150, 1300, 380)
@export var altura_cg := 0.48
@export_range(0.3, 0.7) var peso_dianteiro := 0.6
@export var entre_eixos := 2.4
@export var bitola := 1.42

@export_group("Suspensão (dianteira, traseira)")
@export var mola := Vector2(24000, 19000)
@export var amortecedor_compressao := Vector2(1700, 1300)
@export var amortecedor_retorno := Vector2(2600, 2000)
@export var barra := Vector2(6000, 11000)
@export var curso_retorno := 0.08
@export var curso_compressao := 0.09
@export var batente := 110000.0

@export_group("Rodas e pneus")
@export var raio := 0.285
@export var inercia_roda := 0.8
@export var aderencia := Vector2(0.95, 0.95)
## Escorregamento em que o pneu dá a força máxima.
@export var pico_longitudinal := 0.11
@export var pico_lateral_graus := 8.0
## 1,0 não perde força ao escorregar; quanto maior, mais brusca é a perda.
@export_range(1.05, 1.9) var queda_apos_pico := 1.35
@export var sensibilidade_carga := 0.12
@export var temperatura_ideal := 75.0
@export var perda_temperatura := 0.10
@export var resistencia_rolamento := 0.013

@export_group("Motor")
## x = rpm, y = torque com acelerador no fundo.
@export var curva_torque: PackedVector2Array
@export var rpm_marcha_lenta := 900.0
@export var rpm_corte := 6500.0
@export var rpm_arrancada := 2800.0
@export var freio_motor := 28.0
@export var inercia_motor := 0.12

@export_group("Transmissão")
@export var marchas: PackedFloat32Array
@export var marcha_re := 3.4
@export var diferencial_final := 4.1
@export var eficiencia := 0.9
@export var tempo_troca := 0.22
## 1 = dianteira, 0 = traseira, valores entre os dois = integral.
@export_range(0, 1) var tracao_dianteira := 1.0
@export var bloqueio_diferencial := 0.1
@export var precarga_diferencial := 20.0

@export_group("Freios e direção")
@export var torque_freio := 1900.0
@export_range(0, 1) var freio_dianteiro := 0.7
@export var torque_freio_mao := 1400.0
@export var esterco_maximo_graus := 34.0

@export_group("Aerodinâmica")
@export var area_arrasto := 0.68
@export var area_downforce := Vector2(0.0, 0.0)


func torque_em(rpm: float) -> float:
	if curva_torque.is_empty():
		return 0.0
	if rpm <= curva_torque[0].x:
		return curva_torque[0].y
	for i in range(1, curva_torque.size()):
		var b := curva_torque[i]
		if rpm <= b.x:
			var a := curva_torque[i - 1]
			return lerpf(a.y, b.y, (rpm - a.x) / (b.x - a.x))
	return curva_torque[-1].y


func rpm_potencia_maxima() -> float:
	var melhor := 0.0
	var rpm_melhor := rpm_corte
	for p in curva_torque:
		if p.x * p.y > melhor:
			melhor = p.x * p.y
			rpm_melhor = p.x
	return rpm_melhor
