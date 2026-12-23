extends Node3D
## Gira no passo da física (120 Hz) para provar que a interpolação está ligada.

@export var graus_por_segundo := 45.0

const CORES: Array[Color] = [
	Color(0.8, 0.09, 0.02), Color(0.02, 0.16, 0.6), Color(0.85, 0.5, 0.02), Color(0.03, 0.4, 0.2),
]

var _cor := 0

@onready var _malha: MeshInstance3D = $Malha


func _physics_process(delta: float) -> void:
	rotate_y(deg_to_rad(graus_por_segundo) * delta)


func trocar_cor() -> void:
	_cor = (_cor + 1) % CORES.size()
	var material := _malha.material_override as StandardMaterial3D
	material.albedo_color = CORES[_cor]
