extends Node
## Preferências do jogador, salvas no aparelho.

signal mudou

enum Controle { BOTOES, VOLANTE, INCLINACAO }

const CAMINHO := "user://config.cfg"
const VERSAO := 1

var controle := Controle.BOTOES
## 0,5 a 1,5. O valor 1 é o recomendado.
var sensibilidade := 1.0
var zona_morta := 0.04
## Acima de 1 deixa o centro mais suave.
var curva := 1.3
var abs_ligado := true
var tracao := true
var estabilidade := true
var ajuda_direcao := true
var automatico := true
var vibracao := true
var volume := 0.8
var camera := 0
var recorde := 0.0


func _ready() -> void:
	var arquivo := ConfigFile.new()
	if arquivo.load(CAMINHO) != OK:
		return
	for nome in _campos():
		set(nome, arquivo.get_value("jogo", nome, get(nome)))


func salvar() -> void:
	var arquivo := ConfigFile.new()
	arquivo.set_value("arquivo", "versao", VERSAO)
	for nome in _campos():
		arquivo.set_value("jogo", nome, get(nome))
	arquivo.save(CAMINHO)
	mudou.emit()


func aplicar(carro: Carro) -> void:
	carro.assistencias.abs_ligado = abs_ligado
	carro.assistencias.tracao = tracao
	carro.assistencias.estabilidade = estabilidade
	carro.assistencias.direcao = 1.0 if ajuda_direcao else 0.35
	carro.transmissao.automatico = automatico
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))


func _campos() -> PackedStringArray:
	return ["controle", "sensibilidade", "zona_morta", "curva", "abs_ligado", "tracao", "estabilidade",
		"ajuda_direcao", "automatico", "vibracao", "volume", "camera", "recorde"]
