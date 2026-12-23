extends SceneTree
## Gera as malhas leves do carro para os adversários: `longe` (3 materiais, com LODs) e `sombra`.
## Uso: tools/preparar_carro.sh (chama este script no fim).

const PASTA := "res://carros/milano95/"
const DADOS := "res://dados/carros/hatch_iniciante.tres"
const RAIO_DO_MODELO := 0.277
## Abaixo de uns 4000 o carro se desmancha e a sombra some do chão.
const TRIANGULOS_DA_SOMBRA := 4500
## De longe, tudo o que não é pintura nem lanterna vira uma cor só por peça.
const CORES := {
	"capo": Color(0.09, 0.09, 0.095), "plastico": Color(0.05, 0.05, 0.05), "interior": Color(0.03, 0.03, 0.03),
	"vidro": Color(0.035, 0.04, 0.045), "roda": Color(0.13, 0.13, 0.13), "luz_farol": Color(0.75, 0.75, 0.7),
	"luzes": Color(0.45, 0.2, 0.05),
}

## Por grupo: vértices, normais, cores e índices.
var _grupos := {}


func _init() -> void:
	var d: DadosCarro = load(DADOS)
	var raiz := (load(PASTA + "milano95.glb") as PackedScene).instantiate() as Node3D
	var frente := Roda.new(d, true, 1.0).posicao.z
	var tras := Roda.new(d, false, 1.0).posicao.z
	var meio := Transform3D(Basis.IDENTITY, Vector3(0, 0, (frente + tras) * 0.5))
	for nome in ["Carroceria", "Vidros", "Luzes"]:
		var no := raiz.get_node(nome) as MeshInstance3D
		_juntar(no.mesh, meio * no.transform)
	var roda := raiz.get_node("Roda") as MeshInstance3D
	for e: bool in [true, false]:
		for lado: float in [-1.0, 1.0]:
			var r := Roda.new(d, e, lado)
			var escala := d.raio / RAIO_DO_MODELO
			var b := Basis(Vector3.UP, PI if lado > 0.0 else 0.0).scaled(Vector3(1.0, escala, escala))
			_juntar(roda.mesh, Transform3D(b, r.posicao + Vector3.UP * d.raio))
	raiz.free()
	var erro := _salvar_longe() + _salvar_sombra()
	quit(1 if erro else 0)


func _juntar(malha: Mesh, onde: Transform3D) -> void:
	for i in malha.get_surface_count():
		var nome := malha.surface_get_material(i).resource_name
		var grupo := nome if nome in ["pintura", "luz_freio"] else "resto"
		if grupo not in _grupos:
			_grupos[grupo] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedInt32Array()]
		var g: Array = _grupos[grupo]
		var partes := malha.surface_get_arrays(i)
		var pontos: PackedVector3Array = partes[Mesh.ARRAY_VERTEX]
		var normais: PackedVector3Array = partes[Mesh.ARRAY_NORMAL]
		var inicio: int = g[0].size()
		for k in pontos.size():
			g[0].append(onde * pontos[k])
			g[1].append((onde.basis * normais[k]).normalized())
			g[2].append(CORES.get(nome, Color.WHITE))
		for k: int in partes[Mesh.ARRAY_INDEX]:
			g[3].append(inicio + k)


func _salvar_longe() -> int:
	var malha := ImporterMesh.new()
	for grupo: String in ["pintura", "resto", "luz_freio"]:
		malha.add_surface(Mesh.PRIMITIVE_TRIANGLES, _montar(_grupos[grupo]), [], {}, null, grupo)
	malha.generate_lods(60.0, 25.0, [])
	for i in malha.get_surface_count():
		var niveis: Array[int] = []
		for k in malha.get_surface_lod_count(i):
			niveis.append(malha.get_surface_lod_indices(i, k).size() / 3)
		print("longe ", malha.get_surface_name(i), " ", _grupos[malha.get_surface_name(i)][3].size() / 3, " -> ", niveis)
	return ResourceSaver.save(malha.get_mesh(), PASTA + "longe.res", ResourceSaver.FLAG_COMPRESS)


func _salvar_sombra() -> int:
	var tudo := [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedInt32Array()]
	for g: Array in _grupos.values():
		var inicio: int = tudo[0].size()
		tudo[0].append_array(g[0])
		tudo[1].append_array(g[1])
		for k: int in g[3]:
			tudo[3].append(inicio + k)
	var malha := ImporterMesh.new()
	malha.add_surface(Mesh.PRIMITIVE_TRIANGLES, _montar(tudo))
	malha.generate_lods(180.0, 180.0, [])
	# O nível mais detalhado que caiba no limite; se nenhum couber, o mais leve.
	var indices: PackedInt32Array = tudo[3]
	for k in malha.get_surface_lod_count(0):
		indices = malha.get_surface_lod_indices(0, k)
		if indices.size() / 3 <= TRIANGULOS_DA_SOMBRA:
			break
	var novo := {}
	var pontos := PackedVector3Array()
	var usados := PackedInt32Array()
	for k in indices:
		if k not in novo:
			novo[k] = pontos.size()
			pontos.append(tudo[0][k])
		usados.append(novo[k])
	var partes := []
	partes.resize(Mesh.ARRAY_MAX)
	partes[Mesh.ARRAY_VERTEX] = pontos
	partes[Mesh.ARRAY_INDEX] = usados
	var pronta := ArrayMesh.new()
	pronta.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
	print("sombra ", usados.size() / 3)
	var falta := absf(pronta.get_aabb().size.y - _caixa(tudo[0]).size.y)
	if falta > 0.1:
		push_error("A malha de sombra perdeu %.2f m de altura" % falta)
		return ERR_INVALID_DATA
	return ResourceSaver.save(pronta, PASTA + "sombra.res", ResourceSaver.FLAG_COMPRESS)


func _caixa(pontos: PackedVector3Array) -> AABB:
	var caixa := AABB(pontos[0], Vector3.ZERO)
	for p in pontos:
		caixa = caixa.expand(p)
	return caixa


func _montar(g: Array) -> Array:
	var partes := []
	partes.resize(Mesh.ARRAY_MAX)
	partes[Mesh.ARRAY_VERTEX] = g[0]
	partes[Mesh.ARRAY_NORMAL] = g[1]
	if not g[2].is_empty():
		partes[Mesh.ARRAY_COLOR] = g[2]
	partes[Mesh.ARRAY_INDEX] = g[3]
	return partes
