class_name Pista
extends Node3D
## Monta a pista a partir dos recursos gerados: malhas, colisões, materiais e decoração.

const CAMADA_CHAO := 1
const CAMADA_BARREIRA := 2
const TEXTURAS := "res://materiais/texturas/"

@export_dir var pasta := "res://pistas/cinza"

var dados: DadosPista


func _ready() -> void:
	dados = load(pasta + "/dados.tres")
	var asfalto := {"tom_foto": "asfalto_tom.jpg", "relevo": "asfalto_relevo.jpg"}
	var grama := {"foto": "grama_cor.jpg", "relevo": "grama_relevo.jpg"}
	_parte("asfalto", _sombreador("asfalto", asfalto), Superficie.Tipo.ASFALTO, CAMADA_CHAO)
	_parte("zebra", _sombreador("zebra", asfalto), Superficie.Tipo.ZEBRA, CAMADA_CHAO)
	var beira := _sombreador("grama", grama)
	beira.set_shader_parameter("beira", 1.0)
	_parte("acostamento", beira, Superficie.Tipo.GRAMA, CAMADA_CHAO)
	_parte("terreno", _sombreador("grama", grama), Superficie.Tipo.GRAMA, CAMADA_CHAO)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.36, 0.37, 0.38)
	metal.metallic = 0.55
	metal.roughness = 0.48
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	_parte("mureta", metal, Superficie.Tipo.ASFALTO, CAMADA_BARREIRA)
	_visual("estruturas", null, true)
	var letras := StandardMaterial3D.new()
	letras.albedo_texture = load(TEXTURAS + "letreiros.png")
	letras.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	letras.albedo_color = Color(0.8, 0.8, 0.8)
	letras.roughness = 0.6
	_visual("letreiros", letras, false)
	_floresta()
	_espalhar(dados.postes, _malha_poste(), false)
	_espalhar(dados.estacas, _malha_estaca(), false)
	_espalhar(dados.publico, _malha_pessoa(), false, dados.publico_cor)


func largada() -> Transform3D:
	return dados.posicao_em(dados.total() - 12, 0.0, 0.05)


func _sombreador(nome: String, texturas: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://materiais/%s.gdshader" % nome)
	m.set_shader_parameter("ruido", load("res://materiais/ruido.res"))
	for uso: String in texturas:
		m.set_shader_parameter(uso, load(TEXTURAS + texturas[uso]))
	return m


func _visual(nome: String, material: Material, sombra: bool) -> void:
	var visual := MeshInstance3D.new()
	visual.name = nome
	visual.mesh = load("%s/%s.res" % [pasta, nome])
	visual.material_override = material
	visual.cast_shadow = _sombra(sombra)
	add_child(visual)


func _parte(nome: String, material: Material, tipo: Superficie.Tipo, camada: int) -> void:
	_visual(nome, material, false)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = camada
	corpo.collision_mask = 0
	corpo.set_meta(&"superficie", tipo)
	var forma := CollisionShape3D.new()
	forma.shape = load("%s/%s_colisao.res" % [pasta, nome])
	corpo.add_child(forma)
	add_child(corpo)


func _sombra(ligada: bool) -> GeometryInstance3D.ShadowCastingSetting:
	return GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ligada else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _espalhar(lugares: Array[Transform3D], malha: Mesh, sombra: bool, extras := PackedColorArray()) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = not extras.is_empty()
	# Na web, sem cor por instância, a cor dos vértices chega zerada ao material.
	mm.use_colors = mm.use_custom_data
	mm.mesh = malha
	mm.instance_count = lugares.size()
	for i in lugares.size():
		mm.set_instance_transform(i, lugares[i])
		if mm.use_custom_data:
			mm.set_instance_custom_data(i, extras[i])
			mm.set_instance_color(i, Color.WHITE)
	var no := MultiMeshInstance3D.new()
	no.multimesh = mm
	no.cast_shadow = _sombra(sombra)
	add_child(no)


func _floresta() -> void:
	var extras := PackedColorArray()
	for i in dados.arvores.size():
		extras.append(Color(dados.arvores_tipo[i], fposmod(i * 0.618, 1.0), 0, 0))
	var material := ShaderMaterial.new()
	material.shader = load("res://materiais/arvore.gdshader")
	material.set_shader_parameter("cor", load("res://materiais/arvores/arvores_cor.png"))
	material.set_shader_parameter("relevo", load("res://materiais/arvores/arvores_relevo.png"))
	_espalhar(dados.arvores, _malha_arvore(material), true, extras)


## Duas fotos cruzadas, no mesmo ângulo em que tools/blender/fotografar_arvores.py fotografou.
func _malha_arvore(material: Material) -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	for foto in 2:
		var giro := Basis(Vector3.UP, deg_to_rad(110.0) * foto)
		for c: Vector2 in [Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]:
			st.set_normal(giro.z)
			st.set_uv(Vector2(lerpf(0.01, 0.99, c.x), (1 - foto + lerpf(0.003, 0.999, 1.0 - c.y)) * 0.5))
			st.add_vertex(giro * Vector3((c.x - 0.5) * 0.5, c.y, 0))
	return st.commit()


func _malha_pessoa() -> Mesh:
	var m := MontadorMalha.new()
	m.cilindro(0.2, 0.15, 0.55, Vector3(0, 0.27, 0), Color.RED, 6)
	m.cilindro(0.08, 0.1, 0.24, Vector3(0, 0.68, 0), Color.BLACK, 6)
	m.caixa(Vector3(0.4, 0.12, 0.3), Vector3(-0.2, 0.08, 0), Color.BLACK)
	var malha := m.fechar(0.9)
	var material := ShaderMaterial.new()
	material.shader = load("res://materiais/publico.gdshader")
	malha.surface_set_material(0, material)
	return malha


func _malha_estaca() -> Mesh:
	var m := MontadorMalha.new()
	m.caixa(Vector3(0.12, 1.45, 0.1), Vector3(0, 0.1, 0), Color(0.24, 0.24, 0.24))
	return m.fechar(0.6, 0.3)


func _malha_poste() -> Mesh:
	var m := MontadorMalha.new()
	m.caixa(Vector3(0.12, 0.75, 0.12), Vector3(0, 0.37, 0), Color(0.7, 0.7, 0.68))
	m.caixa(Vector3(0.13, 0.16, 0.13), Vector3(0, 0.82, 0), Color(0.55, 0.06, 0.03))
	return m.fechar(0.7)
