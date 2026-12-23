class_name SomCarro
extends Node
## Mistura camadas do motor por giro e carga, mais pneu, vento e terra.

const CAMADAS: Array[float] = [1200.0, 2600.0, 4400.0, 6200.0]

var carro: Carro

var _motor: Array[AudioStreamPlayer] = []
var _pneu: AudioStreamPlayer
var _vento: AudioStreamPlayer
var _terra: AudioStreamPlayer
var _carga := 0.0
var _guincho := 0.0


func iniciar(c: Carro) -> void:
	carro = c
	for rpm in CAMADAS:
		_motor.append(_tocador("motor_%d" % rpm))
	_pneu = _tocador("pneu")
	_vento = _tocador("vento")
	_terra = _tocador("terra")


func _tocador(nome: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://sons/%s.res" % nome)
	p.volume_db = -80.0
	add_child(p)
	p.play()
	return p


func _process(dt: float) -> void:
	if carro == null:
		return
	var rpm := carro.transmissao.rpm
	var gas := carro.entrada.acelerador if carro.transmissao.trocando <= 0.0 else 0.15
	_carga = lerpf(_carga, gas, 1.0 - exp(-14.0 * dt))
	var volume := lerpf(0.26, 0.62, _carga) * lerpf(0.75, 1.0, rpm / carro.dados.rpm_corte)
	for i in _motor.size():
		_motor[i].pitch_scale = clampf(rpm / CAMADAS[i], 0.3, 3.0)
		_volume(_motor[i], volume * sqrt(_peso(i, rpm)))
	var rapidez := carro.linear_velocity.length()
	var maior := 0.0
	var fora := 0.0
	for r in carro.rodas:
		if not r.no_chao:
			continue
		if r.superficie == Superficie.Tipo.ASFALTO:
			maior = maxf(maior, r.intensidade() * minf(r.carga / r.carga_estatica, 1.3))
		else:
			fora += 0.25
	var alvo := smoothstep(0.85, 2.2, maior) * smoothstep(1.5, 7.0, rapidez)
	_guincho = lerpf(_guincho, alvo, 1.0 - exp(-12.0 * dt))
	_pneu.pitch_scale = lerpf(0.85, 1.15, clampf(rapidez / 40.0, 0.0, 1.0))
	_volume(_pneu, _guincho * 0.4)
	_vento.pitch_scale = lerpf(0.7, 1.4, clampf(rapidez / 48.0, 0.0, 1.0))
	_volume(_vento, 0.4 * pow(clampf(rapidez / 48.0, 0.0, 1.0), 1.7))
	_terra.pitch_scale = lerpf(0.6, 1.5, clampf(rapidez / 30.0, 0.0, 1.0))
	_volume(_terra, fora * 0.6 * clampf(rapidez / 12.0, 0.0, 1.0))


## Peso triangular entre camadas vizinhas: a soma é sempre 1.
func _peso(i: int, rpm: float) -> float:
	if (i == 0 and rpm <= CAMADAS[0]) or (i == CAMADAS.size() - 1 and rpm >= CAMADAS[i]):
		return 1.0
	if i > 0 and rpm >= CAMADAS[i - 1] and rpm <= CAMADAS[i]:
		return (rpm - CAMADAS[i - 1]) / (CAMADAS[i] - CAMADAS[i - 1])
	if i < CAMADAS.size() - 1 and rpm >= CAMADAS[i] and rpm <= CAMADAS[i + 1]:
		return (CAMADAS[i + 1] - rpm) / (CAMADAS[i + 1] - CAMADAS[i])
	return 0.0


func _volume(p: AudioStreamPlayer, v: float) -> void:
	p.volume_db = linear_to_db(maxf(v, 0.0001))
