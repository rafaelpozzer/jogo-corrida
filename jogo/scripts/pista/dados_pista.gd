class_name DadosPista
extends Resource
## Traçado amostrado a cada `passo` metros. Gerado por ferramentas/gerar_pista.gd.

@export var nome := ""
@export var passo := 2.0
@export var largura := 11.0
@export var comprimento := 0.0
@export var pontos: PackedVector3Array
## Curvatura com sinal (1/raio): positiva vira para a direita.
@export var curvatura: PackedFloat32Array
@export var arvores: Array[Transform3D]
## Coluna do atlas de cada árvore.
@export var arvores_tipo: PackedByteArray
@export var estacas: Array[Transform3D]
@export var publico: Array[Transform3D]
## rgb = roupa, a = tom de pele e ritmo.
@export var publico_cor: PackedColorArray
@export var postes: Array[Transform3D]


func total() -> int:
	return pontos.size()


func direcao(i: int) -> Vector3:
	return (pontos[posmod(i + 1, total())] - pontos[posmod(i - 1, total())]).normalized()


func posicao_em(i: int, lateral := 0.0, altura := 0.0) -> Transform3D:
	var d := direcao(i)
	var base := Basis.looking_at(d, Vector3.UP)
	return Transform3D(base, pontos[posmod(i, total())] + base.x * lateral + Vector3.UP * altura)


## Amostra mais próxima. Com palpite, procura só na vizinhança (barato para chamar sempre).
func mais_proximo(p: Vector3, palpite := -1, alcance := 25) -> int:
	var melhor := 0
	var menor := INF
	var inicio := 0 if palpite < 0 else palpite - alcance
	var fim := total() if palpite < 0 else palpite + alcance + 1
	for j in range(inicio, fim):
		var i := posmod(j, total())
		var d := pontos[i].distance_squared_to(p)
		if d < menor:
			menor = d
			melhor = i
	return melhor
