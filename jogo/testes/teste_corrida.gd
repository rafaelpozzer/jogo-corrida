extends Node
## Oito carros correm sozinhos: ninguém voa, some ou fica preso, e trocar de modo limpa a pista.

const SEGUNDOS := 85
## Do centro da pista ao guard-rail: quem apanha pode chegar até ele, nunca passar.
const PAREDE := 15.0

## O carro do jogador não freia por causa de ninguém e bate em quem estiver na frente.
@export var agressivo := false

var _falhas := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_executar.call_deferred()


func _executar() -> void:
	print("== corrida com oito carros", " e um batendo em todos" if agressivo else "")
	Config.caminho = "user://teste_corrida%d.cfg" % int(agressivo)
	Config.restaurar_padrao()
	Config.recorde = 99.0
	var jogo: Node = load("res://cenas/principal.tscn").instantiate()
	add_child(jogo)
	var rivais: Adversarios = jogo._adversarios
	_checar(rivais.carros.is_empty(), "contrarrelógio começa sozinho na pista")
	jogo._entrada.ativa = false
	jogo._menu.correr.emit()
	_checar(rivais.carros.size() == 7 and not get_tree().paused, "corrida tem 7 adversários")
	var piloto := PilotoAutomatico.new(jogo.carro, jogo.pista.dados)
	if agressivo:
		piloto.confianca = 0.95
	else:
		piloto.outros = rivais.carros
	jogo.add_child(piloto)

	var todos: Array[Carro] = rivais.carros.duplicate()
	todos.append(jogo.carro)
	var dados: DadosPista = jogo.pista.dados
	var indices: Array[int] = []
	var andado: Array[int] = []
	var recolocados := 0
	var batidas := 0
	var perto := []
	for c in todos:
		indices.append(dados.mais_proximo(c.global_position))
		andado.append(0)
		c.contact_monitor = true
		c.max_contacts_reported = 4
		c.body_entered.connect(func(corpo: Node) -> void:
			if corpo is Carro:
				perto.append(corpo))
	var mais_alto := 0.0
	var mais_longe := 0.0
	var inicio := Time.get_ticks_usec()
	for passo in SEGUNDOS * 120:
		await get_tree().physics_frame
		if passo % 12:
			continue
		for i in todos.size():
			var p := todos[i].global_position
			var novo := dados.mais_proximo(p, indices[i])
			var avanco := wrapi(novo - indices[i], -dados.total() / 2, dados.total() / 2)
			andado[i] += avanco
			indices[i] = novo
			mais_alto = maxf(mais_alto, p.y - dados.pontos[novo].y)
			mais_longe = maxf(mais_longe, Vector2(p.x - dados.pontos[novo].x, p.z - dados.pontos[novo].z).length())
	var gasto := (Time.get_ticks_usec() - inicio) / 1000.0 / (SEGUNDOS * 120)
	batidas = perto.size() / 2
	recolocados = rivais.recolocados
	print("  voltas de cada um: ", andado.map(func(a: int) -> float: return snappedf(a / float(dados.total()), 0.01)))
	print("  batidas entre carros: %d, recolocados: %d, %.2f ms por passo" % [batidas, recolocados, gasto])
	_checar(andado.min() > dados.total() * 0.9, "todos completam quase uma volta em %d s" % SEGUNDOS)
	_checar(mais_alto < 1.2, "ninguém voa (máximo %.2f m)" % mais_alto)
	_checar(mais_longe < (PAREDE if agressivo else dados.largura), "ninguém sai da área da pista (máximo %.1f m)" % mais_longe)
	_checar(recolocados == 0, "ninguém fica preso")
	_checar(Config.recorde == 99.0 and jogo._fantasma.melhor == null, "volta de corrida não vira recorde nem fantasma")
	jogo._menu.contrarrelogio.emit()
	await get_tree().physics_frame
	await get_tree().process_frame
	_checar(rivais.carros.is_empty() and rivais.get_child_count() == 0, "contrarrelógio recolhe os adversários")
	print("FALHAS: ", _falhas)
	get_tree().quit(1 if _falhas else 0)


func _checar(ok: bool, texto: String) -> void:
	print("  ", "ok   " if ok else "FALHA", " ", texto)
	if not ok:
		_falhas += 1
