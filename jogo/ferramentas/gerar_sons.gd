extends SceneTree
## Sintetiza os sons provisórios da Fase 1. Tudo criado aqui, sem gravações de terceiros.
## Uso: godot --headless --path jogo --script res://ferramentas/gerar_sons.gd

const TAXA := 32000


func _init() -> void:
	seed(11)
	for rpm: float in [1200.0, 2600.0, 4400.0, 6200.0]:
		_salvar("motor_%d" % rpm, _motor(rpm), 0.8)
	_salvar("pneu", _ruido(1.5, 750.0, 1500.0, 0.55), 0.6)
	_salvar("vento", _ruido(3.0, 120.0, 700.0, 0.2), 0.6)
	_salvar("terra", _ruido(1.5, 40.0, 260.0, 0.35), 0.8)
	quit()


## Motor de 4 cilindros e 4 tempos: um pulso de escape a cada meia volta, com ressonâncias.
func _motor(rpm: float) -> PackedFloat32Array:
	var ciclo := 120.0 / rpm
	var ciclos := maxi(roundi(1.2 / ciclo), 1)
	var total := roundi(ciclos * ciclo * TAXA)
	var som := PackedFloat32Array()
	som.resize(total)
	var forcas := [1.0, 0.86, 0.95, 0.8]
	var ressonancias := [[85.0, 24.0, 1.0], [172.0, 34.0, 0.75], [330.0, 60.0, 0.42], [610.0, 110.0, 0.2], [1250.0, 220.0, 0.08]]
	for k in ciclos * 4:
		var inicio := roundi(float(k) * total / (ciclos * 4))
		var forca: float = forcas[k % 4] * randf_range(0.93, 1.07)
		for j in roundi(0.09 * TAXA):
			var t := float(j) / TAXA
			var v := 0.0
			for r: Array in ressonancias:
				v += r[2] * sin(TAU * r[0] * t) * exp(-r[1] * t)
			# Sopro curto do escape junto com o pulso.
			v += randf_range(-0.16, 0.16) * exp(-t * 170.0)
			som[(inicio + j) % total] += v * forca
	return som


## Ruído filtrado em faixa; a segunda passada torna a emenda do laço contínua.
func _ruido(segundos: float, grave: float, agudo: float, ondulacao: float) -> PackedFloat32Array:
	var total := roundi(segundos * TAXA)
	var bruto := PackedFloat32Array()
	for i in total:
		bruto.append(randf_range(-1.0, 1.0))
	var a := 1.0 - exp(-TAU * agudo / TAXA)
	var b := 1.0 - exp(-TAU * grave / TAXA)
	var p := [0.0, 0.0, 0.0]
	var som := PackedFloat32Array()
	som.resize(total)
	for i in total * 2:
		p[0] += a * (bruto[i % total] - p[0])
		p[1] += a * (p[0] - p[1])
		p[2] += b * (p[1] - p[2])
		som[i % total] = (p[1] - p[2]) * (1.0 + ondulacao * sin(TAU * roundf(7.0 * segundos) * i / total))
	return som


func _salvar(nome: String, som: PackedFloat32Array, pico: float) -> void:
	var maior := 0.0
	for v in som:
		maior = maxf(maior, absf(v))
	var bytes := PackedByteArray()
	bytes.resize(som.size() * 2)
	for i in som.size():
		bytes.encode_s16(i * 2, roundi(som[i] / maior * pico * 32767.0))
	var onda := AudioStreamWAV.new()
	onda.format = AudioStreamWAV.FORMAT_16_BITS
	onda.mix_rate = TAXA
	onda.data = bytes
	onda.loop_mode = AudioStreamWAV.LOOP_FORWARD
	onda.loop_end = som.size()
	print(nome, " ", som.size(), " amostras, erro ",
		ResourceSaver.save(onda, "res://sons/%s.res" % nome, ResourceSaver.FLAG_COMPRESS))
