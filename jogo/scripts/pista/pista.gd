class_name Pista
extends Node3D
## Monta a pista a partir dos recursos gerados: malhas, colisões, materiais e decoração.

const CAMADA_CHAO := 1
const CAMADA_BARREIRA := 2

@export_dir var pasta := "res://pistas/cinza"

var dados: DadosPista


func _ready() -> void:
	dados = load(pasta + "/dados.tres")
	var ruido: Texture2D = load("res://materiais/ruido.res")
	_parte("asfalto", _sombreador("asfalto", ruido), Superficie.Tipo.ASFALTO, CAMADA_CHAO)
	_parte("zebra", _sombreador("zebra", ruido), Superficie.Tipo.ZEBRA, CAMADA_CHAO)
	var grama := _sombreador("grama", ruido)
	_parte("acostamento", grama, Superficie.Tipo.GRAMA, CAMADA_CHAO)
	_parte("terreno", grama, Superficie.Tipo.GRAMA, CAMADA_CHAO)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.46, 0.48, 0.5)
	metal.metallic = 0.4
	metal.roughness = 0.5
	_parte("mureta", metal, Superficie.Tipo.ASFALTO, CAMADA_BARREIRA)
	_espalhar(dados.arvores, _malha_arvore(), true)
	_espalhar(dados.postes, _malha_poste(), false)


func largada() -> Transform3D:
	return dados.posicao_em(dados.total() - 12, 0.0, 0.05)


func _sombreador(nome: String, ruido: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://materiais/%s.gdshader" % nome)
	m.set_shader_parameter("ruido", ruido)
	return m


func _parte(nome: String, material: Material, tipo: Superficie.Tipo, camada: int) -> void:
	var visual := MeshInstance3D.new()
	visual.name = nome
	visual.mesh = load("%s/%s.res" % [pasta, nome])
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = camada
	corpo.collision_mask = 0
	corpo.set_meta(&"superficie", tipo)
	var forma := CollisionShape3D.new()
	forma.shape = load("%s/%s_colisao.res" % [pasta, nome])
	corpo.add_child(forma)
	add_child(corpo)


func _espalhar(lugares: Array[Transform3D], malha: Mesh, sombra: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malha
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
	var no := MultiMeshInstance3D.new()
	no.multimesh = mm
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)


func _malha_arvore() -> Mesh:
	var m := MontadorMalha.new()
	m.cilindro(0.16, 0.2, 1.6, Vector3(0, 0.8, 0), Color(0.12, 0.085, 0.06), 6)
	m.cilindro(0.75, 1.75, 2.4, Vector3(0, 2.6, 0), Color(0.045, 0.085, 0.035), 8)
	m.cilindro(0.4, 1.35, 2.2, Vector3(0, 4.3, 0), Color(0.055, 0.1, 0.04), 8)
	m.cilindro(0.0, 0.95, 2.1, Vector3(0, 6.1, 0), Color(0.07, 0.12, 0.05), 8)
	return m.fechar(0.95)


func _malha_poste() -> Mesh:
	var m := MontadorMalha.new()
	m.caixa(Vector3(0.12, 0.75, 0.12), Vector3(0, 0.37, 0), Color(0.7, 0.7, 0.68))
	m.caixa(Vector3(0.13, 0.16, 0.13), Vector3(0, 0.82, 0), Color(0.55, 0.06, 0.03))
	return m.fechar(0.7)
