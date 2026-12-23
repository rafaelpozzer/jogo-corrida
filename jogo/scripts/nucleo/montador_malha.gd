class_name MontadorMalha
extends RefCounted
## Junta formas simples em uma única malha com cor por vértice: menos draw calls.

var _st := SurfaceTool.new()


func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


func caixa(tamanho: Vector3, centro: Vector3, cor: Color, giro := Basis.IDENTITY) -> void:
	var m := BoxMesh.new()
	m.size = tamanho
	_juntar(m, Transform3D(giro, centro), cor)


func cilindro(topo: float, fundo: float, altura: float, centro: Vector3, cor: Color,
		lados := 16, giro := Basis.IDENTITY) -> void:
	var m := CylinderMesh.new()
	m.top_radius = topo
	m.bottom_radius = fundo
	m.height = altura
	m.radial_segments = lados
	m.rings = 0
	_juntar(m, Transform3D(giro, centro), cor)


## Polígono convexo plano; a normal aponta para `fora`.
func poligono(pontos: PackedVector3Array, cor: Color, fora: Vector3) -> void:
	for i in range(1, pontos.size() - 1):
		triangulo(pontos[0], pontos[i], pontos[i + 1], cor, fora)


func triangulo(a: Vector3, b: Vector3, c: Vector3, cor: Color, fora: Vector3) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	if n.dot(fora) < 0.0:
		var t := b
		b = c
		c = t
		n = -n
	for v: Vector3 in [a, b, c]:
		_st.set_color(cor)
		_st.set_normal(n)
		_st.add_vertex(v)


func fechar(aspereza: float, metal := 0.0, verniz := false) -> ArrayMesh:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = aspereza
	material.metallic = metal
	material.clearcoat_enabled = verniz
	material.clearcoat_roughness = 0.08
	_st.set_material(material)
	return _st.commit()


func _juntar(m: PrimitiveMesh, onde: Transform3D, cor: Color) -> void:
	var dados := m.get_mesh_arrays()
	var v: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
	for i: int in dados[Mesh.ARRAY_INDEX]:
		_st.set_color(cor)
		_st.set_normal((onde.basis * n[i]).normalized())
		_st.add_vertex(onde * v[i])
