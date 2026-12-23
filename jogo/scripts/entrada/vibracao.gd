class_name Vibracao
extends Node
## Vibra ao pisar na zebra ou na grama, ao travar roda e ao trocar de marcha.

var carro: Carro
var _espera := 0.0


func iniciar(c: Carro) -> void:
	carro = c
	carro.marcha_trocada.connect(func() -> void: _vibrar(22, 0.45))


func _physics_process(dt: float) -> void:
	_espera -= dt
	if carro == null or _espera > 0.0 or carro.velocidade < 3.0:
		return
	for r in carro.rodas:
		if not r.no_chao:
			continue
		if r.superficie == Superficie.Tipo.ZEBRA:
			_vibrar(35, 0.8)
			return
		if r.superficie == Superficie.Tipo.GRAMA:
			_vibrar(30, 0.4)
			return
		if carro.entrada.freio > 0.3 and r.escorregamento_x < -2.5:
			_vibrar(30, 0.6)
			return


func _vibrar(ms: int, forca: float) -> void:
	if Config.vibracao and not get_tree().paused:
		_espera = 0.09
		Input.vibrate_handheld(ms, forca)
