extends CanvasLayer
## Contador de fps, dados do aparelho e botão que testa toque e vibração.

@export var objeto: Node3D

var _toques := 0
var _espera := 0.0

@onready var _fps: Label = %Fps
@onready var _info: Label = %Info
@onready var _botao: Button = %Botao


func _ready() -> void:
	_botao.pressed.connect(_ao_tocar)
	_info.text = "v%s | %s | %s" % [
		ProjectSettings.get_setting("application/config/version"),
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(),
	]


func _process(delta: float) -> void:
	_espera -= delta
	if _espera <= 0.0:
		_espera = 0.25
		_fps.text = "%d fps" % roundi(Engine.get_frames_per_second())


func _ao_tocar() -> void:
	_toques += 1
	_botao.text = "Toques: %d" % _toques
	Input.vibrate_handheld(40)
	objeto.trocar_cor()
