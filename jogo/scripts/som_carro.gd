class_name SomCarro
extends Node
## Mistura as camadas do motor por giro e carga, mais pneu, vento, terra, zebra, troca de marcha e batida.
##
## Sem efeitos de barramento de propósito: na web o navegador toca os sons direto e os ignoraria.

## As mesmas de ferramentas/gerar_sons.gd.
const GIROS: Array[float] = [900.0, 1400.0, 2100.0, 3000.0, 4100.0, 5300.0, 6600.0]
## Aceleração (m/s²) que só uma pancada produz.
const PANCADA := 55.0

var carro: Carro

var _leve: Array[AudioStreamPlayer] = []
var _forte: Array[AudioStreamPlayer] = []
var _pneu: AudioStreamPlayer
var _vento: AudioStreamPlayer
var _terra: AudioStreamPlayer
var _zebra: AudioStreamPlayer
var _troca: AudioStreamPlayer
var _batida: AudioStreamPlayer
var _carga := 0.0
var _guincho := 0.0
var _na_zebra := 0.0
var _na_terra := 0.0
var _tempo := 0.0
var _espera_batida := 0.0
var _pancada := 0.0


func iniciar(c: Carro) -> void:
	carro = c
	for giro in GIROS:
		_leve.append(_tocador("motor_%d_leve" % giro))
		_forte.append(_tocador("motor_%d_forte" % giro))
	_pneu = _tocador("pneu")
	_vento = _tocador("vento")
	_terra = _tocador("terra")
	_zebra = _tocador("zebra")
	_troca = _tocador("troca", false)
	_batida = _tocador("batida", false)
	carro.marcha_trocada.connect(func() -> void:
		_volume(_troca, 0.5)
		_troca.play())


func _tocador(nome: String, continuo := true) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://sons/%s.res" % nome)
	p.volume_db = -80.0
	add_child(p)
	if continuo:
		p.play()
	return p


func _physics_process(_dt: float) -> void:
	# Lida a cada passo da física: a pancada dura menos que um quadro.
	if carro:
		_pancada = maxf(_pancada, carro.aceleracao_local.length())


func _process(dt: float) -> void:
	if carro == null:
		return
	_tempo += dt
	_motor(dt)
	_rolagem(dt)
	_espera_batida -= dt
	if _pancada > PANCADA and _espera_batida <= 0.0:
		_espera_batida = 0.25
		_volume(_batida, clampf(_pancada / 400.0, 0.2, 1.0))
		_batida.pitch_scale = randf_range(0.88, 1.12)
		_batida.play()
	_pancada = 0.0


func _motor(dt: float) -> void:
	var rpm := carro.transmissao.rpm
	var gas := carro.entrada.acelerador if carro.transmissao.trocando <= 0.0 else 0.0
	# Abrir o acelerador soa na hora; fechar demora um pouco mais.
	_carga = lerpf(_carga, gas, 1.0 - exp(-(20.0 if gas > _carga else 11.0) * dt))
	# Marcha lenta nunca é perfeitamente regular.
	var lento := 1.0 - clampf((rpm - 900.0) / 900.0, 0.0, 1.0)
	rpm *= 1.0 + lento * (0.012 * sin(_tempo * 5.3) + 0.008 * sin(_tempo * 13.1))
	var volume := lerpf(0.55, 0.95, clampf(rpm / carro.dados.rpm_corte, 0.0, 1.0))
	# Limitador: o corte de giro engasga o motor.
	if rpm > carro.dados.rpm_corte * 0.995 and gas > 0.5:
		volume *= 0.55 + 0.45 * float(sin(_tempo * TAU * 16.0) > 0.0)
	for i in GIROS.size():
		var peso := volume * sqrt(_peso(i, rpm))
		var tom := clampf(rpm / GIROS[i], 0.4, 2.5)
		_leve[i].pitch_scale = tom
		_forte[i].pitch_scale = tom
		_volume(_leve[i], peso * 0.6 * (1.0 - _carga))
		_volume(_forte[i], peso * _carga)


func _rolagem(dt: float) -> void:
	var rapidez := carro.linear_velocity.length()
	var andamento := clampf(rapidez / 48.0, 0.0, 1.0)
	var maior := 0.0
	var terra := 0.0
	var zebra := 0.0
	for r in carro.rodas:
		if not r.no_chao:
			continue
		match r.superficie:
			Superficie.Tipo.GRAMA:
				terra += 0.25
			Superficie.Tipo.ZEBRA:
				zebra += 0.5
		if r.superficie != Superficie.Tipo.GRAMA:
			maior = maxf(maior, r.intensidade() * minf(r.carga / r.carga_estatica, 1.3))
	var suave := 1.0 - exp(-12.0 * dt)
	_guincho = lerpf(_guincho, smoothstep(0.85, 2.2, maior) * smoothstep(1.5, 7.0, rapidez), suave)
	_na_terra = lerpf(_na_terra, terra, suave)
	_na_zebra = lerpf(_na_zebra, minf(zebra, 1.0), 1.0 - exp(-30.0 * dt))
	_pneu.pitch_scale = lerpf(0.88, 1.12, andamento) + 0.05 * _guincho
	_volume(_pneu, _guincho * 0.6)
	_vento.pitch_scale = lerpf(0.7, 1.4, andamento)
	_volume(_vento, 0.6 * pow(andamento, 1.7))
	_terra.pitch_scale = lerpf(0.6, 1.5, clampf(rapidez / 30.0, 0.0, 1.0))
	_volume(_terra, _na_terra * clampf(rapidez / 12.0, 0.0, 1.0))
	_zebra.pitch_scale = clampf(rapidez / 25.0, 0.3, 1.8)
	_volume(_zebra, _na_zebra * 0.8 * clampf(rapidez / 10.0, 0.0, 1.0))


## Peso triangular entre faixas vizinhas: a soma é sempre 1.
func _peso(i: int, rpm: float) -> float:
	rpm = clampf(rpm, GIROS[0], GIROS[-1])
	if i > 0 and rpm < GIROS[i]:
		return maxf((rpm - GIROS[i - 1]) / (GIROS[i] - GIROS[i - 1]), 0.0)
	if i < GIROS.size() - 1 and rpm > GIROS[i]:
		return maxf((GIROS[i + 1] - rpm) / (GIROS[i + 1] - GIROS[i]), 0.0)
	return 1.0 if rpm == GIROS[i] else 0.0


func _volume(p: AudioStreamPlayer, v: float) -> void:
	p.volume_db = linear_to_db(maxf(v, 0.0001))
