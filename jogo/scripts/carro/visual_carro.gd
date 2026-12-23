class_name VisualCarro
extends Node3D
## Monta o modelo do carro e move rodas, volante e luzes. Só lê o estado da simulação.
##
## O modelo vem de tools/blender com estas peças: Carroceria, Vidros, Luzes, Lentes, Volante e Roda.
## Origem no chão, no meio dos eixos, frente em -Z. Cada material do modelo tem um .tres de mesmo nome.

## Quanto o volante gira para cada grau das rodas.
const RELACAO_VOLANTE := 4.0
const LANTERNA := 0.35
const FREIO := 3.0

@export var carro: Carro
@export var modelo: PackedScene
## Raio da roda no modelo; a malha é ajustada ao raio usado pela física.
@export var raio_do_modelo := 0.277

var _rodas: Array[Node3D] = []
var _volante: Node3D
var _volante_base: Basis
var _luzes_freio: Array[StandardMaterial3D] = []


func _ready() -> void:
	var raiz := modelo.instantiate() as Node3D
	raiz.position.z = (carro.rodas[0].posicao.z + carro.rodas[2].posicao.z) * 0.5
	add_child(raiz)
	for no: MeshInstance3D in raiz.find_children("*", "MeshInstance3D"):
		_aplicar_materiais(no)
		no.layers = Ambiente.CAMADA_CARRO
	_volante = raiz.get_node("Volante")
	_volante_base = _volante.basis
	var roda := raiz.get_node("Roda") as MeshInstance3D
	raiz.remove_child(roda)
	for r in carro.rodas:
		_criar_roda(roda, r)
	roda.free()


func _process(_dt: float) -> void:
	for i in 4:
		var r := carro.rodas[i]
		var no := _rodas[i]
		no.position = r.posicao + Vector3.UP * (minf(r.deflexao, 0.2) - r.dados.curso_retorno + r.dados.raio)
		no.rotation = Vector3(0, -r.esterco, 0)
		(no.get_child(0) as Node3D).rotation.x = -r.giro
	_volante.basis = _volante_base * Basis(Vector3.UP, -carro.rodas[0].esterco * RELACAO_VOLANTE)
	_acender_freio()


func _acender_freio() -> void:
	var freando := carro.entrada.freio > 0.05 and carro.transmissao.marcha >= 0
	for m in _luzes_freio:
		m.emission_energy_multiplier = FREIO if freando else LANTERNA


func _criar_roda(modelo_roda: MeshInstance3D, r: Roda) -> void:
	var cubo := Node3D.new()
	cubo.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var eixo := Node3D.new()
	var malha := modelo_roda.duplicate() as MeshInstance3D
	# O modelo é o da roda esquerda; a direita é a mesma, virada para fora.
	malha.transform = Transform3D(Basis(Vector3.UP, PI if r.posicao.x > 0.0 else 0.0), Vector3.ZERO)
	malha.scale = Vector3(1.0, r.dados.raio / raio_do_modelo, r.dados.raio / raio_do_modelo)
	eixo.add_child(malha)
	cubo.add_child(eixo)
	add_child(cubo)
	_rodas.append(cubo)


func _aplicar_materiais(no: MeshInstance3D) -> void:
	var pasta := modelo.resource_path.get_base_dir()
	for i in no.mesh.get_surface_count():
		var nome := no.mesh.surface_get_material(i).resource_name
		var material: StandardMaterial3D = load("%s/%s.tres" % [pasta, nome])
		if nome in ["luz_freio", "lente_traseira"]:
			# Cópia: cada carro acende o próprio freio.
			material = material.duplicate()
			_luzes_freio.append(material)
		no.set_surface_override_material(i, material)
