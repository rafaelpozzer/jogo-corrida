class_name CameraCarro
extends Camera3D
## Câmeras de perseguição (perto e longe) e de capô.

enum Modo { PERTO, LONGE, CAPO }

const DISTANCIA: Array[float] = [5.3, 7.4, 0.0]
const ALTURA: Array[float] = [2.05, 2.75, 0.0]

## Na batida a câmera segue por inércia e volta: quanto do tranco ela sente e a rapidez da volta.
const GOLPE := 0.6
const VOLTA := 12.0

@export var carro: Carro

var modo := Modo.PERTO

var _guinada := 0.0
var _recuo := 0.0
var _altura := 0.0
var _tempo := 0.0
var _tremor := 0.0
var _golpe := Vector3.ZERO
var _golpe_velocidade := Vector3.ZERO


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = 10
	near = 0.12
	far = 900.0
	carro.batida.connect(_bater)


func recolocar() -> void:
	var t := carro.global_transform
	_guinada = _angulo(-t.basis.z)
	_altura = t.origin.y
	_recuo = 0.0
	_golpe = Vector3.ZERO
	_golpe_velocidade = Vector3.ZERO
	# Posiciona já: no menu o jogo está pausado e _process não roda.
	_process(0.0)


func _process(dt: float) -> void:
	var t := carro.get_global_transform_interpolated()
	var v := carro.linear_velocity
	var rapidez := v.length()
	_tempo += dt
	fov = lerpf(fov, lerpf(50.0, 69.0, smoothstep(0.0, 48.0, rapidez)), 1.0 - exp(-4.0 * dt))
	_tremor = lerpf(_tremor, _tremor_alvo(rapidez), 1.0 - exp(-10.0 * dt))
	var tremida := Vector3(sin(_tempo * 71.0) + sin(_tempo * 43.0), sin(_tempo * 83.0) + sin(_tempo * 57.0), 0) * _tremor
	_golpe_velocidade -= (_golpe * VOLTA * VOLTA + _golpe_velocidade * 2.0 * VOLTA) * minf(dt, 0.03)
	_golpe += _golpe_velocidade * minf(dt, 0.03)
	if modo == Modo.CAPO:
		global_transform = t * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-3.0)), Vector3(0, 1.12, -0.62) + tremida * 0.4)
		global_position += _golpe * 0.4
		return
	# Aponta entre a frente do carro e a direção do movimento: mostra a derrapagem sem enjoar.
	var alvo := _angulo(-t.basis.z)
	if carro.velocidade > 4.0:
		alvo = lerp_angle(alvo, _angulo(v), 0.45)
	_guinada = lerp_angle(_guinada, alvo, 1.0 - exp(-7.5 * dt))
	_recuo = lerpf(_recuo, clampf(-carro.aceleracao_local.z * 0.045, -0.45, 0.4), 1.0 - exp(-3.5 * dt))
	_altura = lerpf(_altura, t.origin.y, 1.0 - exp(-14.0 * dt))
	var frente := Vector3(-sin(_guinada), 0, -cos(_guinada))
	var base := Vector3(t.origin.x, _altura, t.origin.z)
	var onde := base - frente * (DISTANCIA[modo] + _recuo) + Vector3.UP * ALTURA[modo]
	look_at_from_position(onde, base + frente * 4.5 + Vector3.UP * 0.95)
	global_position += global_basis * tremida + _golpe


func _bater(tranco: Vector3) -> void:
	_golpe_velocidade = (_golpe_velocidade - tranco * GOLPE).limit_length(6.0)
	_tremor = minf(_tremor + tranco.length() * 0.004, 0.03)


func _angulo(d: Vector3) -> float:
	return atan2(-d.x, -d.z)


func _tremor_alvo(rapidez: float) -> float:
	var alvo := 0.0035 * pow(rapidez / 48.0, 2.0)
	for r in carro.rodas:
		if r.no_chao and r.superficie != Superficie.Tipo.ASFALTO:
			alvo += 0.0035 * minf(rapidez / 20.0, 1.0)
	return alvo
