class_name VisualAdversario
extends VisualCarro
## Carro dos adversários: completo de perto e, de longe, uma malha leve. A sombra é sempre a leve.
## As malhas leves vêm de ferramentas/gerar_adversario.gd e ficam na pasta do modelo.

## Distância da câmera em que troca para a malha leve.
const TROCA := 34.0
const FOLGA := 2.0

var cor := Color.WHITE


func _ready() -> void:
	super()
	var pasta := modelo.resource_path.get_base_dir()
	var pintura: StandardMaterial3D = load(pasta + "/pintura.tres").duplicate()
	pintura.albedo_color = cor
	for no: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.visibility_range_end = TROCA
		no.visibility_range_end_margin = FOLGA
		for i in no.mesh.get_surface_count():
			if no.mesh.surface_get_material(i).resource_name == "pintura":
				no.set_surface_override_material(i, pintura)
	_volante.hide()
	var longe := _criar_malha(load(pasta + "/longe.res"))
	longe.layers = Ambiente.CAMADA_CARRO
	longe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	longe.visibility_range_begin = TROCA
	longe.visibility_range_begin_margin = FOLGA
	longe.set_surface_override_material(0, pintura)
	longe.set_surface_override_material(1, preload("res://materiais/carro_longe.tres"))
	longe.set_surface_override_material(2, _luzes_freio[0])
	var sombra := _criar_malha(load(pasta + "/sombra.res"))
	sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


func _process(dt: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera and camera.global_position.distance_squared_to(global_position) > pow(TROCA + FOLGA * 2.0, 2.0):
		# De longe as rodas não aparecem girando: só a luz de freio importa.
		_acender_freio()
		return
	super(dt)


func _criar_malha(malha: Mesh) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = malha
	add_child(no)
	return no
