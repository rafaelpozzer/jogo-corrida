class_name EntradaCarro
extends RefCounted
## Comandos de um carro. Quem preenche pode ser o jogador, a IA, um replay ou a rede.

var acelerador := 0.0
var freio := 0.0
## -1 = esquerda, 1 = direita.
var direcao := 0.0
var freio_mao := false
## Pedidos de troca; o carro zera depois de atender.
var subir_marcha := false
var descer_marcha := false


func limpar() -> void:
	acelerador = 0.0
	freio = 0.0
	direcao = 0.0
	freio_mao = false
	subir_marcha = false
	descer_marcha = false
