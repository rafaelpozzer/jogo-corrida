class_name Cronometro
extends Node
## Progresso na pista, tempo de volta e cortes.

signal volta_fechada(tempo: float, valida: bool, recorde: bool)

var carro: Carro
var dados: DadosPista
var indice := 0
var em_volta := false
var tempo := 0.0
var ultima := 0.0
var melhor := 0.0
var voltas := 0
var valida := true
## Falso na corrida: com outros carros na pista, a volta não vira recorde.
var vale_recorde := true

var _setor := 0


func iniciar(c: Carro, d: DadosPista, recorde: float) -> void:
	carro = c
	dados = d
	melhor = recorde
	reiniciar()


func reiniciar() -> void:
	indice = dados.mais_proximo(carro.global_position)
	em_volta = false
	tempo = 0.0
	valida = true
	_setor = 0


func _physics_process(dt: float) -> void:
	if carro == null:
		return
	var anterior := indice
	indice = dados.mais_proximo(carro.global_position, indice, 6)
	var n := dados.total()
	if em_volta:
		tempo += dt
		if valida and _tudo_fora():
			valida = false
		# Os dois pontos de controle impedem contar volta quem dá meia-volta na linha.
		if _setor < 2 and indice >= n * (_setor + 1) / 3 and indice < n * (_setor + 1) / 3 + 30:
			_setor += 1
	if anterior > n * 0.9 and indice < n * 0.1:
		if em_volta and _setor == 2:
			_fechar()
		if not em_volta or _setor == 2:
			em_volta = true
			tempo = 0.0
			valida = true
			_setor = 0


func _fechar() -> void:
	voltas += 1
	ultima = tempo
	var recorde := vale_recorde and valida and (melhor <= 0.0 or tempo < melhor)
	if recorde:
		melhor = tempo
	volta_fechada.emit(tempo, valida, recorde)


func _tudo_fora() -> bool:
	for r in carro.rodas:
		if not r.no_chao or r.superficie == Superficie.Tipo.ASFALTO or r.superficie == Superficie.Tipo.ZEBRA:
			return false
	return true


static func formatar(t: float) -> String:
	if t <= 0.0:
		return "--:--.---"
	return "%d:%06.3f" % [int(t / 60.0), fmod(t, 60.0)]
