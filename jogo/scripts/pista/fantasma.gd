class_name Fantasma
extends Node3D
## Grava a volta em andamento e mostra a melhor como um carro transparente, sem colisão.

const MODELO := preload("res://carros/milano95/milano95.glb")
const RAIO_DO_MODELO := 0.277
## Some perto do carro do jogador e da câmera, para nunca atrapalhar a visão.
const PERTO := 3.5
const LONGE := 8.0

var carro: Carro
var relogio: Cronometro
var dados: DadosPista
var melhor: VoltaGravada
## Segundos atrás (positivo) ou à frente (negativo) do fantasma.
var diferenca := 0.0
## Falso na corrida: não grava nem aparece.
var ativo := true:
	set(valor):
		ativo = valor
		_atual = null
		_indice = -1
		if not ativo:
			hide()

var _atual: VoltaGravada
var _passos := 0
var _indice := -1
var _materiais: Array[ShaderMaterial] = []
var _demonstrando := false


func iniciar(c: Carro, r: Cronometro, d: DadosPista) -> void:
	carro = c
	relogio = r
	dados = d
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	melhor = VoltaGravada.ler(_caminho(), dados.total())
	relogio.volta_fechada.connect(_ao_fechar)
	_montar()
	hide()


func tem_diferenca() -> bool:
	return ativo and Config.fantasma and (_demonstrando or (melhor != null and relogio.em_volta and _indice > 0))


## Só para as capturas: um fantasma parado no ritmo do carro, sem gravar nada.
func demonstrar() -> void:
	_demonstrando = true
	diferenca = -0.312


func parar_demonstracao() -> void:
	_demonstrando = false


func _physics_process(_dt: float) -> void:
	if relogio == null or _demonstrando or not ativo:
		return
	if not relogio.em_volta:
		_atual = null
		_indice = -1
		return
	if relogio.tempo == 0.0:
		_atual = VoltaGravada.new(dados.total())
		_passos = 0
		_indice = -1
	if _atual:
		if _passos % VoltaGravada.PASSOS == 0:
			_atual.amostrar(carro.global_transform)
		_passos += 1
		_atual.passar(relogio.indice, relogio.tempo)
		if relogio.tempo > VoltaGravada.MAXIMO:
			_atual = null
	if relogio.indice != _indice:
		_indice = relogio.indice
		if melhor:
			diferenca = relogio.tempo - melhor.tempos[_indice]


func _process(_dt: float) -> void:
	if relogio == null or not ativo:
		return
	if _demonstrando:
		global_transform = dados.posicao_em(relogio.indice + 6, -2.4)
	else:
		visible = Config.fantasma and melhor != null and relogio.em_volta and relogio.tempo < melhor.tempo
		if not visible:
			return
		# A tela mostra o carro um passo atrás da física; o fantasma acompanha para não tremer.
		var atraso := (1.0 - Engine.get_physics_interpolation_fraction()) / Engine.physics_ticks_per_second
		global_transform = melhor.em(relogio.tempo - atraso)
	var do_carro := global_position.distance_to(carro.global_position)
	var camera := get_viewport().get_camera_3d()
	var da_camera := global_position.distance_to(camera.global_position) if camera else LONGE
	var forca := smoothstep(PERTO, LONGE, minf(do_carro, da_camera))
	visible = forca > 0.01
	for m in _materiais:
		m.set_shader_parameter("forca", forca)


func _ao_fechar(tempo: float, valida: bool, _recorde: bool) -> void:
	if _atual == null or not valida:
		return
	# Compara com o próprio fantasma: o recorde pode ser de uma versão que ainda não o gravava.
	if melhor and melhor.tempo <= tempo:
		return
	_atual.fechar(tempo)
	melhor = _atual
	_atual = null
	if not melhor.salvar(_caminho()):
		push_warning("Não foi possível salvar o fantasma")


## Um fantasma por pista e por carro. Os testes trocam Config.caminho e não mexem no do jogador.
func _caminho() -> String:
	return "%s_fantasma_%s_%s.dat" % [Config.caminho.get_basename(),
		dados.resource_path.get_file().get_basename(), carro.dados.resource_path.get_file().get_basename()]


## Junta o carro inteiro em uma malha só: duas chamadas de desenho no total.
func _montar() -> void:
	var raiz := MODELO.instantiate() as Node3D
	var junta := SurfaceTool.new()
	junta.begin(Mesh.PRIMITIVE_TRIANGLES)
	var meio := Transform3D(Basis.IDENTITY, Vector3(0, 0, (carro.rodas[0].posicao.z + carro.rodas[2].posicao.z) * 0.5))
	for nome in ["Carroceria", "Vidros"]:
		var no := raiz.get_node(nome) as MeshInstance3D
		_juntar(junta, no.mesh, meio * no.transform)
	var roda := raiz.get_node("Roda") as MeshInstance3D
	for r in carro.rodas:
		var escala := r.dados.raio / RAIO_DO_MODELO
		var b := Basis(Vector3.UP, PI if r.posicao.x > 0.0 else 0.0).scaled(Vector3(1.0, escala, escala))
		_juntar(junta, roda.mesh, Transform3D(b, r.posicao + Vector3.UP * r.dados.raio))
	raiz.free()
	var no := MeshInstance3D.new()
	no.mesh = junta.commit()
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A primeira passada só marca a profundidade: sem ela o interior apareceria embaralhado por dentro.
	var fundo := ShaderMaterial.new()
	fundo.shader = preload("res://materiais/fantasma_fundo.gdshader")
	fundo.render_priority = 1
	var brilho := ShaderMaterial.new()
	brilho.shader = preload("res://materiais/fantasma.gdshader")
	brilho.render_priority = 2
	fundo.next_pass = brilho
	no.material_override = fundo
	_materiais = [brilho]
	add_child(no)


func _juntar(junta: SurfaceTool, malha: Mesh, onde: Transform3D) -> void:
	for i in malha.get_surface_count():
		junta.append_from(malha, i, onde)
