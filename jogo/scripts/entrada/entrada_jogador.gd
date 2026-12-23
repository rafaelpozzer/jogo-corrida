class_name EntradaJogador
extends Node
## Lê toque, inclinação, teclado e controle, e preenche os comandos do carro.

var carro: Carro
var toque: ControlesToque
var ativa := true

var _direcao := 0.0
var _subir_antes := false
var _descer_antes := false


func _ready() -> void:
	process_physics_priority = -10


func _physics_process(dt: float) -> void:
	if not ativa or carro == null:
		return
	var e := carro.entrada
	var gas := _tecla(KEY_W, KEY_UP) or toque.acelerador
	var freio := _tecla(KEY_S, KEY_DOWN) or toque.freio
	var gas_alvo := maxf(float(gas), _eixo(JOY_AXIS_TRIGGER_RIGHT))
	var freio_alvo := maxf(float(freio), _eixo(JOY_AXIS_TRIGGER_LEFT))
	# Pedal digital sobe rápido, mas não de uma vez: evita tranco no toque.
	e.acelerador = move_toward(e.acelerador, gas_alvo, (5.0 if gas_alvo > e.acelerador else 10.0) * dt)
	e.freio = move_toward(e.freio, freio_alvo, (5.5 if freio_alvo > e.freio else 12.0) * dt)
	e.freio_mao = Input.is_physical_key_pressed(KEY_SPACE) or toque.freio_mao or Input.is_joy_button_pressed(0, JOY_BUTTON_A)
	e.direcao = _ler_direcao(dt)
	var subir := toque.subir or Input.is_physical_key_pressed(KEY_E) or Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER)
	var descer := toque.descer or Input.is_physical_key_pressed(KEY_Q) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_SHOULDER)
	if subir and not _subir_antes:
		e.subir_marcha = true
	if descer and not _descer_antes:
		e.descer_marcha = true
	_subir_antes = subir
	_descer_antes = descer
	toque.subir = false
	toque.descer = false


func _ler_direcao(dt: float) -> float:
	var digital := float(_tecla(KEY_D, KEY_RIGHT)) - float(_tecla(KEY_A, KEY_LEFT))
	var controle := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	if absf(controle) > 0.12:
		return _suavizar(_curvar(controle, 0.12), 14.0, dt)
	if toque.visible and digital == 0.0:
		match Config.controle:
			Config.Controle.VOLANTE:
				return _suavizar(_curvar(toque.direcao, Config.zona_morta), 16.0, dt)
			Config.Controle.INCLINACAO:
				return _suavizar(_curvar(_inclinacao(), Config.zona_morta), 12.0, dt)
		digital = toque.direcao
	# Botões: vira mais devagar em alta velocidade e volta ao centro mais rápido do que vira.
	var rapidez := clampf(carro.velocidade / 45.0, 0.0, 1.0)
	var taxa := lerpf(4.2, 2.4, rapidez) * Config.sensibilidade
	if digital == 0.0 or signf(digital) != signf(_direcao):
		taxa = 6.5
	_direcao = move_toward(_direcao, digital, taxa * dt)
	return _direcao


func _suavizar(alvo: float, taxa: float, dt: float) -> float:
	_direcao = lerpf(_direcao, alvo, 1.0 - exp(-taxa * dt))
	return _direcao


func _curvar(x: float, zona_morta: float) -> float:
	var m := maxf(absf(x) - zona_morta, 0.0) / (1.0 - zona_morta)
	return signf(x) * pow(minf(m, 1.0), Config.curva)


## Celular deitado, girado como um volante: 28° dão o máximo na sensibilidade 1.
func _inclinacao() -> float:
	var g := Input.get_gravity()
	if g.length() < 1.0:
		g = Input.get_accelerometer()
	if g.length() < 1.0:
		return 0.0
	return clampf(rad_to_deg(asin(clampf(g.x / g.length(), -1.0, 1.0))) / 28.0 * Config.sensibilidade, -1.0, 1.0)


func _tecla(a: Key, b: Key) -> bool:
	return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)


func _eixo(eixo: JoyAxis) -> float:
	var v := Input.get_joy_axis(0, eixo)
	return v if v > 0.05 else 0.0
