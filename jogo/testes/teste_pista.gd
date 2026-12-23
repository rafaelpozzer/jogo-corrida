extends Node3D
## O piloto automático precisa completar duas voltas sem sair da pista.

func _ready() -> void:
	_executar.call_deferred()


func _executar() -> void:
	var pista := Pista.new()
	add_child(pista)
	var carro: Carro = load("res://cenas/carro.tscn").instantiate()
	add_child(carro)
	carro.reposicionar(pista.largada())
	add_child(PilotoAutomatico.new(carro, pista.dados))
	var relogio := Cronometro.new()
	add_child(relogio)
	relogio.iniciar(carro, pista.dados, 0.0)
	var tempos: Array[String] = []
	var falhas := 0
	relogio.volta_fechada.connect(func(t: float, valida: bool, _r: bool) -> void:
		tempos.append(Cronometro.formatar(t) + ("" if valida else " (cortou)")))
	# Sozinho e sem encostar em nada, zebra e troca de marcha não podem passar por batida.
	var pancadas := [0]
	carro.batida.connect(func(_t: Vector3) -> void: pancadas[0] += 1)
	var maior_desvio := 0.0
	var maior_velocidade := 0.0
	var passos := 0
	while relogio.voltas < 2 and passos < 120 * 260:
		await get_tree().physics_frame
		passos += 1
		var p := pista.dados.pontos[relogio.indice]
		maior_desvio = maxf(maior_desvio, Vector2(p.x - carro.global_position.x, p.z - carro.global_position.z).length())
		maior_velocidade = maxf(maior_velocidade, carro.velocidade * 3.6)
	if relogio.voltas < 2 or not relogio.valida or maior_desvio > 5.5 or pancadas[0] > 0:
		falhas += 1
	print("== pista cinza\n  %s voltas %s, desvio máximo %.1f m, máxima %.0f km/h, batidas %d" % [
		"FALHA " if falhas else "OK    ", tempos, maior_desvio, maior_velocidade, pancadas[0]])
	get_tree().quit(falhas)
