extends Node3D
## Testes de desempenho, em pista plana. Uso: tools/testar.sh
## Cada carro é comparado com a faixa realista da sua categoria.

const FAIXAS := {
	"res://dados/carros/hatch_iniciante.tres": {
		"0-100 km/h (s)": Vector2(11.0, 14.5),
		"frenagem 100-0 (m)": Vector2(39.0, 50.0),
		"velocidade máxima (km/h)": Vector2(155.0, 172.0),
		"aceleração lateral (g)": Vector2(0.76, 0.95),
	},
}

var _falhas := 0
var _carro: Carro


func _ready() -> void:
	var chao := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = WorldBoundaryShape3D.new()
	chao.add_child(forma)
	add_child(chao)
	_executar.call_deferred()


func _executar() -> void:
	for caminho: String in FAIXAS:
		print("== ", caminho.get_file())
		var medidas := {}
		await _novo(caminho)
		medidas["0-100 km/h (s)"] = await _zero_a_cem()
		medidas["frenagem 100-0 (m)"] = await _frenagem()
		medidas["velocidade máxima (km/h)"] = await _velocidade_maxima()
		await _novo(caminho)
		medidas["aceleração lateral (g)"] = await _lateral()
		for nome: String in medidas:
			var faixa: Vector2 = FAIXAS[caminho][nome]
			_checar(medidas[nome] >= faixa.x and medidas[nome] <= faixa.y,
				"%s = %.2f (faixa %.1f a %.1f)" % [nome, medidas[nome], faixa.x, faixa.y])
		await _parado(caminho)
		await _desvio(caminho, true)
		await _desvio(caminho, false)
		await _re(caminho)
		await _sem_abs(caminho)
	print("FALHAS: ", _falhas)
	get_tree().quit(1 if _falhas else 0)


func _novo(caminho: String) -> void:
	if _carro:
		_carro.queue_free()
	_carro = Carro.new()
	_carro.dados = load(caminho)
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(1.5, 0.9, 3.4)
	forma.shape = caixa
	forma.position.y = 0.75
	_carro.add_child(forma)
	add_child(_carro)
	await _passos(120)


func _passos(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _zero_a_cem() -> float:
	_carro.entrada.acelerador = 1.0
	var t := 0
	while _carro.velocidade < 100.0 / 3.6 and t < 120 * 40:
		await get_tree().physics_frame
		t += 1
	return t / 120.0


func _frenagem() -> float:
	_carro.entrada.acelerador = 0.0
	_carro.entrada.freio = 1.0
	var inicio := _carro.global_position
	var t := 0
	while _carro.velocidade > 0.3 and t < 1200:
		await get_tree().physics_frame
		t += 1
	_carro.entrada.freio = 0.0
	return inicio.distance_to(_carro.global_position)


func _velocidade_maxima() -> float:
	_carro.entrada.acelerador = 1.0
	for i in 120 * 75:
		# O piso plano do Jolt acaba a 1 km do centro: volta o carro antes da borda.
		if _carro.global_position.z < -800.0:
			_carro.global_position.z += 1600.0
		await get_tree().physics_frame
	return _carro.velocidade * 3.6


## Curva a 60 km/h aumentando o volante devagar; guarda a maior média de meio segundo.
func _lateral() -> float:
	var melhor := 0.0
	var media := 0.0
	for i in 120 * 16:
		_carro.entrada.acelerador = clampf((60.0 / 3.6 - _carro.velocidade) * 0.5, 0.0, 1.0)
		if i > 120 * 7:
			_carro.entrada.direcao = minf((i - 840) / 720.0, 1.0)
			media = lerpf(media, absf(_carro.aceleracao_local.x) / 9.8, 1.0 / 60.0)
			melhor = maxf(melhor, media)
		await get_tree().physics_frame
	return melhor


func _parado(caminho: String) -> void:
	await _novo(caminho)
	await _passos(240)
	var inicio := _carro.global_position
	await _passos(240)
	var andou := inicio.distance_to(_carro.global_position)
	_checar(andou < 0.01, "parado não anda sozinho (%.4f m), altura %.3f m" % [andou, _carro.global_position.y])


## Desvio brusco a 100 km/h: com assistências, não pode rodar.
func _desvio(caminho: String, com_ajuda: bool) -> void:
	await _novo(caminho)
	if not com_ajuda:
		_carro.assistencias.estabilidade = false
		_carro.assistencias.tracao = false
		_carro.assistencias.abs_ligado = false
	await _zero_a_cem()
	var pior := 0.0
	var inclinacao := 1.0
	for i in 420:
		_carro.entrada.direcao = 1.0 if i < 60 else (-1.0 if i < 150 else (1.0 if i < 200 else 0.0))
		_carro.entrada.acelerador = 0.3
		await get_tree().physics_frame
		pior = maxf(pior, absf(rad_to_deg(atan2(_carro.velocidade_local.x, maxf(_carro.velocidade, 0.1)))))
		inclinacao = minf(inclinacao, _carro.global_basis.y.y)
	var nome := "desvio a 100 km/h %s ajudas: deriva máxima %.1f°, inclinação %.1f°" % [
		"com" if com_ajuda else "sem", pior, rad_to_deg(acos(clampf(inclinacao, -1, 1)))]
	_checar(inclinacao > 0.9 and (pior < 18.0 or not com_ajuda), nome)


func _re(caminho: String) -> void:
	await _novo(caminho)
	_carro.entrada.freio = 1.0
	await _passos(360)
	_checar(_carro.velocidade < -2.0, "freio parado engata a ré (%.1f km/h)" % (_carro.velocidade * 3.6))
	_carro.entrada.freio = 0.0
	_carro.entrada.acelerador = 1.0
	await _passos(480)
	_checar(_carro.velocidade > 3.0, "acelerar sai da ré (%.1f km/h)" % (_carro.velocidade * 3.6))


func _sem_abs(caminho: String) -> void:
	await _novo(caminho)
	_carro.assistencias.abs_ligado = false
	await _zero_a_cem()
	_carro.entrada.acelerador = 0.0
	_carro.entrada.freio = 1.0
	await _passos(60)
	var travou := absf(_carro.rodas[0].velocidade_angular) < 1.0
	_checar(travou, "sem ABS, freio no fundo trava a roda dianteira")


func _checar(ok: bool, texto: String) -> void:
	print("  ", "OK    " if ok else "FALHA ", texto)
	if not ok:
		_falhas += 1
