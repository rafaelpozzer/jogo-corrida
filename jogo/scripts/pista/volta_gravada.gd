class_name VoltaGravada
extends RefCounted
## Uma volta guardada: onde o carro estava a cada instante e em que tempo passou por cada ponto da pista.

const MARCA := "VOLTA"
const VERSAO := 1
## Uma amostra a cada 8 passos da física (15 por segundo). Entre elas, a posição é interpolada.
const PASSOS := 8
const INTERVALO := PASSOS / 120.0
## Volta mais longa que isso não vale a pena guardar.
const MAXIMO := 600.0

var tempo := 0.0
var posicoes: PackedVector3Array = []
## Quatro números por amostra (quatérnio).
var giros: PackedFloat32Array = []
## Tempo de passagem por ponto da pista.
var tempos: PackedFloat32Array = []

var _ultimo := 0


func _init(pontos_da_pista := 0) -> void:
	tempos.resize(pontos_da_pista)


func amostrar(t: Transform3D) -> void:
	var q := t.basis.get_rotation_quaternion()
	posicoes.append(t.origin)
	giros.append_array([q.x, q.y, q.z, q.w])


## Só avança: quem volta de ré ou roda não reescreve os tempos. Pontos pulados são preenchidos.
func passar(indice: int, agora: float) -> void:
	if indice <= _ultimo:
		return
	var antes := tempos[_ultimo]
	for i in range(_ultimo + 1, indice + 1):
		tempos[i] = lerpf(antes, agora, float(i - _ultimo) / (indice - _ultimo))
	_ultimo = indice


func fechar(total: float) -> void:
	passar(tempos.size() - 1, total)
	tempo = total
	# Uma amostra além do fim, para o último trecho também ter entre o que interpolar.
	var n := posicoes.size()
	if n > 1:
		posicoes.append(posicoes[n - 1] * 2.0 - posicoes[n - 2])
		giros.append_array(giros.slice(-4))


func em(t: float) -> Transform3D:
	var ultimo := posicoes.size() - 1
	var x := clampf(t / INTERVALO, 0.0, ultimo)
	var i := mini(int(x), ultimo - 1)
	var f := x - i
	var p := posicoes[i].cubic_interpolate(posicoes[i + 1], posicoes[maxi(i - 1, 0)], posicoes[mini(i + 2, ultimo)], f)
	return Transform3D(Basis(_giro(i).slerp(_giro(i + 1), f)), p)


func salvar(caminho: String) -> bool:
	var a := FileAccess.open(caminho, FileAccess.WRITE)
	if a == null:
		return false
	a.store_var([MARCA, VERSAO, tempo, posicoes, giros, tempos])
	return a.get_error() == OK


## Devolve null se não houver arquivo, se estiver estragado ou se for de outro traçado.
static func ler(caminho: String, pontos_da_pista: int) -> VoltaGravada:
	if not FileAccess.file_exists(caminho):
		return null
	var a := FileAccess.open(caminho, FileAccess.READ)
	if a == null or a.get_length() < 16:
		return null
	var v: Variant = a.get_var()
	if not v is Array or v.size() != 6 or not v[0] is String or v[0] != MARCA or v[1] != VERSAO:
		return null
	var volta := VoltaGravada.new()
	volta.tempo = v[2]
	volta.posicoes = v[3]
	volta.giros = v[4]
	volta.tempos = v[5]
	if volta.tempos.size() != pontos_da_pista or volta.posicoes.size() < 2 or volta.giros.size() != volta.posicoes.size() * 4:
		return null
	return volta


func _giro(i: int) -> Quaternion:
	return Quaternion(giros[i * 4], giros[i * 4 + 1], giros[i * 4 + 2], giros[i * 4 + 3]).normalized()
