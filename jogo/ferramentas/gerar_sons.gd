extends SceneTree
## Sintetiza todos os sons do jogo. Tudo criado aqui, sem gravações de terceiros.
## Uso: bash tools/gerar_sons.sh
##
## Motor: um pulso de pressão por explosão passa pelo cano (eco com retorno), pelo abafador (ressonâncias) e
## ganha o sopro da admissão. Cada giro tem duas versões com os mesmos pulsos: com e sem acelerador.

const TAXA := 32000
## As faixas precisam ser as mesmas de scripts/som_carro.gd.
const GIROS: Array[float] = [900.0, 1400.0, 2100.0, 3000.0, 4100.0, 5300.0, 6600.0]


func _init() -> void:
	for giro in GIROS:
		for carga: float in [0.0, 1.0]:
			seed(int(giro))
			_salvar("motor_%d_%s" % [giro, "forte" if carga > 0.5 else "leve"], _motor(giro, carga), 0.2, true)
	seed(11)
	_salvar("pneu", _pneu(), 0.2, true)
	_salvar("vento", _ruido(3.0, 120.0, 700.0, 0.2), 0.2, true)
	_salvar("terra", _ruido(1.5, 40.0, 420.0, 0.35), 0.2, true)
	_salvar("zebra", _zebra(), 0.2, true)
	_salvar("troca", _troca(), 0.16, false)
	_salvar("batida", _batida(), 0.22, false)
	quit()


## 4 cilindros, 4 tempos: 4 explosões a cada duas voltas.
func _motor(giro: float, carga: float) -> PackedFloat32Array:
	var ciclos := roundi(1.7 * giro / 120.0)
	var total := roundi(ciclos * 120.0 / giro * TAXA)
	var fogo := float(total) / (ciclos * 4)
	var pulso := PackedFloat32Array()
	var sopro := PackedFloat32Array()
	pulso.resize(total)
	sopro.resize(total)
	# Cilindros um pouco desiguais dão o ronco; em marcha lenta a irregularidade é maior.
	var forcas := [1.0, 0.84, 0.95, 0.78]
	var atrasos := [0.0, 0.035, -0.02, 0.045]
	var solto := lerpf(0.10, 0.035, clampf((giro - 900.0) / 2500.0, 0.0, 1.0))
	var subida := (0.00035 + 0.02 / giro * 60.0 * 0.25) * lerpf(1.7, 1.0, carga) * TAXA
	for k in ciclos * 4:
		var inicio := roundi((k + atrasos[k % 4] + randf_range(-solto, solto) * 0.3) * fogo)
		var forca: float = forcas[k % 4] * randf_range(1.0 - solto * 1.6, 1.0 + solto * 1.6)
		for j in roundi(minf(subida * 9.0, fogo * 3.0)):
			var x := j / subida
			var v := x * exp(1.0 - x) * forca
			var n := posmod(inicio + j, total)
			pulso[n] += v
			sopro[n] += v * randf_range(-1.0, 1.0)
	# Cano: o eco volta invertido e mais abafado, o que reforça as notas graves ímpares.
	var tubo := _eco(pulso, roundi(0.0083 * TAXA), -0.52, 1500.0)
	tubo = _eco(tubo, roundi(0.0031 * TAXA), -0.36, 2600.0)
	var corpo := PackedFloat32Array()
	corpo.resize(total)
	for r: Array in [[95.0, 1.6, 0.8], [190.0, 1.4, 0.55], [410.0, 2.0, 1.0], [780.0, 2.2, 1.2], [1350.0, 2.4, lerpf(0.25, 0.7, carga)]]:
		_somar(corpo, _faixa(tubo, r[0], r[1]), r[2])
	_normalizar(corpo, 0.25)
	var ar := _faixa(sopro, lerpf(500.0, 950.0, giro / 6600.0), 0.9)
	_normalizar(ar, 0.25)
	var mecanico := _faixa(sopro, 3100.0, 1.4)
	_normalizar(mecanico, 0.25)
	_somar(corpo, ar, lerpf(0.10, 0.34, carga))
	_somar(corpo, mecanico, lerpf(0.05, 0.12, giro / 6600.0))
	# Saturar cria harmônicos: é o que faz o motor ser ouvido no alto-falante pequeno do celular.
	var ganho := lerpf(1.6, 4.2, carga)
	for i in total:
		corpo[i] = tanh(corpo[i] * ganho + 0.12) - tanh(0.12)
	# Alto-falante de celular quase não toca abaixo de 300 Hz: o corpo do som precisa estar acima disso.
	var claro := _passa_alta(corpo, 750.0)
	_somar(corpo, claro, lerpf(1.2, 2.8, carga))
	return _passa_baixa(_passa_alta(corpo, 45.0), lerpf(1900.0, 5200.0, carga))


## Guincho: três notas próximas que tremem, com um pouco de chiado.
func _pneu() -> PackedFloat32Array:
	var total := roundi(2.0 * TAXA)
	var bruto := PackedFloat32Array()
	for i in total:
		bruto.append(randf_range(-1.0, 1.0))
	var som := _faixa(bruto, 1500.0, 0.8)
	_normalizar(som, 0.25)
	for nota: Array in [[690.0, 1.0], [905.0, 0.8], [1240.0, 0.5]]:
		var fina := _faixa(_faixa(bruto, nota[0], 22.0), nota[0], 22.0)
		_normalizar(fina, 0.25)
		_somar(som, fina, 2.0 * nota[1])
	return som


## Ruído em faixa com ondulação. O laço emenda porque os filtros rodam em círculo.
func _ruido(segundos: float, grave: float, agudo: float, ondulacao: float) -> PackedFloat32Array:
	var total := roundi(segundos * TAXA)
	var som := PackedFloat32Array()
	for i in total:
		som.append(randf_range(-1.0, 1.0))
	som = _passa_alta(_passa_baixa(_passa_baixa(som, agudo), agudo), grave)
	for i in total:
		som[i] *= 1.0 + ondulacao * sin(TAU * roundf(7.0 * segundos) * i / total)
	return som


## Batidas da roda nos dentes da zebra: 24 por segundo na velocidade normal do som.
func _zebra() -> PackedFloat32Array:
	var total := TAXA
	var som := PackedFloat32Array()
	som.resize(total)
	for k in 24:
		var forca := randf_range(0.8, 1.1)
		for j in 2600:
			var t := float(j) / TAXA
			var v := sin(TAU * 88.0 * t) * exp(-t * 45.0) + 0.6 * sin(TAU * 236.0 * t) * exp(-t * 70.0)
			v += randf_range(-0.5, 0.5) * exp(-t * 160.0)
			som[(k * total / 24 + j) % total] += v * forca
	return _passa_alta(som, 40.0)


func _troca() -> PackedFloat32Array:
	var som := PackedFloat32Array()
	for i in roundi(0.16 * TAXA):
		var t := float(i) / TAXA
		var v := sin(TAU * 175.0 * t) * exp(-t * 60.0) + 0.5 * sin(TAU * 620.0 * t) * exp(-t * 110.0)
		var t2 := t - 0.055
		if t2 > 0.0:
			v += 0.7 * sin(TAU * 240.0 * t2) * exp(-t2 * 75.0) + randf_range(-0.3, 0.3) * exp(-t2 * 160.0)
		som.append(v)
	return som


func _batida() -> PackedFloat32Array:
	var som := PackedFloat32Array()
	for i in roundi(0.7 * TAXA):
		var t := float(i) / TAXA
		var v := 1.3 * sin(TAU * 72.0 * t) * exp(-t * 16.0) + randf_range(-0.9, 0.9) * exp(-t * 26.0)
		for nota: Array in [[318.0, 13.0], [547.0, 17.0], [893.0, 20.0], [1460.0, 26.0]]:
			v += 0.28 * sin(TAU * nota[0] * t) * exp(-t * nota[1])
		som.append(tanh(v * 1.4))
	# A sucata termina em silêncio, sem estalo no corte.
	for i in 800:
		som[som.size() - 1 - i] *= i / 800.0
	return som


# Filtros em círculo: a primeira volta só enche a memória, a segunda é a que vale.

func _eco(x: PackedFloat32Array, atraso: int, retorno: float, corte: float) -> PackedFloat32Array:
	var n := x.size()
	var y := x.duplicate()
	var a := 1.0 - exp(-TAU * corte / TAXA)
	var suave := 0.0
	for i in n * 3:
		suave += a * (y[posmod(i - atraso, n)] - suave)
		y[i % n] = x[i % n] + retorno * suave
	return y


func _faixa(x: PackedFloat32Array, freq: float, q: float) -> PackedFloat32Array:
	var n := x.size()
	var w := TAU * freq / TAXA
	var alfa := sin(w) / (2.0 * q)
	var b := alfa / (1.0 + alfa)
	var a1 := -2.0 * cos(w) / (1.0 + alfa)
	var a2 := (1.0 - alfa) / (1.0 + alfa)
	var y := PackedFloat32Array()
	y.resize(n)
	var y1 := 0.0
	var y2 := 0.0
	for i in n * 2:
		var v := b * (x[i % n] - x[posmod(i - 2, n)]) - a1 * y1 - a2 * y2
		y2 = y1
		y1 = v
		y[i % n] = v
	return y


func _passa_baixa(x: PackedFloat32Array, corte: float) -> PackedFloat32Array:
	var n := x.size()
	var a := 1.0 - exp(-TAU * corte / TAXA)
	var y := PackedFloat32Array()
	y.resize(n)
	var v := 0.0
	for i in n * 2:
		v += a * (x[i % n] - v)
		y[i % n] = v
	return y


func _passa_alta(x: PackedFloat32Array, corte: float) -> PackedFloat32Array:
	var y := _passa_baixa(x, corte)
	for i in x.size():
		y[i] = x[i] - y[i]
	return y


func _somar(destino: PackedFloat32Array, x: PackedFloat32Array, ganho: float) -> void:
	for i in x.size():
		destino[i] += x[i] * ganho


## Iguala o volume percebido (média quadrática) e não deixa o pico estourar.
func _normalizar(x: PackedFloat32Array, media: float) -> void:
	var soma := 0.0
	var maior := 0.0
	for v in x:
		soma += v * v
		maior = maxf(maior, absf(v))
	var ganho := media / sqrt(maxf(soma / x.size(), 1e-12))
	for i in x.size():
		x[i] *= ganho


func _salvar(nome: String, som: PackedFloat32Array, media: float, laco: bool) -> void:
	_normalizar(som, media)
	var bytes := PackedByteArray()
	bytes.resize(som.size() * 2)
	var maior := 0.0
	for v in som:
		maior = maxf(maior, absf(v))
	# Som com picos altos demais fica um pouco mais baixo, em vez de estourar.
	var ganho := minf(1.0, 0.95 / maior)
	for i in som.size():
		bytes.encode_s16(i * 2, roundi(som[i] * ganho * 32767.0))
	var onda := AudioStreamWAV.new()
	onda.format = AudioStreamWAV.FORMAT_16_BITS
	onda.mix_rate = TAXA
	onda.data = bytes
	if laco:
		onda.loop_mode = AudioStreamWAV.LOOP_FORWARD
		onda.loop_end = som.size()
	print(nome, " ", som.size(), " amostras, pico %.2f, erro " % maior,
		ResourceSaver.save(onda, "res://sons/%s.res" % nome, ResourceSaver.FLAG_COMPRESS))
