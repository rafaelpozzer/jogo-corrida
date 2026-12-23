class_name Ambiente
extends Node3D
## Céu, sol e reflexos de uma hora do dia. Os ajustes ficam na cena (cenas/fim_de_tarde.tscn).

## Camada de desenho só do carro: os pontos de reflexo não o fotografam e só ele os usa.
const CAMADA_CARRO := 2
const PONTOS_DE_REFLEXO := 10

## A web usa outro renderizador, que soma as luzes de outro jeito; estes valores aproximam as imagens.
@export_group("Correção da web")
@export var web_exposicao := 1.0
@export var web_contraste := 1.0
@export var web_saturacao := 1.0
@export var web_sol := 1.0
@export var web_ambiente := 1.0

@onready var _mundo: WorldEnvironment = $Mundo
@onready var _sol: DirectionalLight3D = $Sol


func _ready() -> void:
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		return
	var a := _mundo.environment
	a.tonemap_exposure *= web_exposicao
	a.adjustment_contrast *= web_contraste
	a.adjustment_saturation *= web_saturacao
	a.ambient_light_energy *= web_ambiente
	a.glow_enabled = false
	_sol.light_energy *= web_sol


## Fotografa o entorno em pontos ao longo da pista, uma vez, para a lataria refletir árvores e arquibancadas.
func criar_reflexos(dados: DadosPista) -> void:
	var passo := dados.total() / float(PONTOS_DE_REFLEXO)
	for i in PONTOS_DE_REFLEXO:
		var ponto := ReflectionProbe.new()
		ponto.update_mode = ReflectionProbe.UPDATE_ONCE
		ponto.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		ponto.cull_mask = 1
		ponto.reflection_mask = CAMADA_CARRO
		ponto.max_distance = 250.0
		ponto.size = Vector3(260, 60, 260)
		ponto.blend_distance = 40.0
		add_child(ponto)
		ponto.global_position = dados.posicao_em(roundi(i * passo), 0.0, 1.6).origin
