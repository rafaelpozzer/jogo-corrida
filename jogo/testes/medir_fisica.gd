extends Node
## Quanto custa um passo da física com um e com oito carros. Fora do tools/testar.sh de propósito.
## Uso: godot --headless --path jogo --fixed-fps 120 res://testes/medir_fisica.tscn

func _ready() -> void:
	_executar.call_deferred()


func _executar() -> void:
	Config.caminho = "user://medir.cfg"
	var jogo: Node = load("res://cenas/principal.tscn").instantiate()
	add_child(jogo)
	process_mode = Node.PROCESS_MODE_ALWAYS
	jogo._entrada.ativa = false
	var piloto := PilotoAutomatico.new(jogo.carro, jogo.pista.dados)
	piloto.outros = jogo._adversarios.carros
	jogo.add_child(piloto)
	for corrida: bool in [false, true]:
		jogo.trocar_modo(corrida)
		jogo._continuar()
		for i in 600:
			await get_tree().physics_frame
		var inicio := Time.get_ticks_usec()
		for i in 1200:
			await get_tree().physics_frame
		print("MEDIDA %d carro(s): %.2f ms por passo" % [8 if corrida else 1, (Time.get_ticks_usec() - inicio) / 1200000.0])
	if jogo._adversarios.carros.size() > 0:
		var c: Carro = jogo._adversarios.carros[0]
		var p: PilotoAutomatico = jogo._adversarios._pilotos[0]
		var r := c.rodas[0]
		var t := Time.get_ticks_usec()
		for i in 500:
			c._physics_process(1.0 / 120.0)
		var carro := Time.get_ticks_usec() - t
		t = Time.get_ticks_usec()
		for i in 500:
			r.calcular_pneu(c.global_basis, c.linear_velocity, 10.0, 0.0, 1.0, 1.0 / 120.0)
		var pneu := Time.get_ticks_usec() - t
		t = Time.get_ticks_usec()
		p.a_cada = 1
		for i in 500:
			p._physics_process(1.0 / 120.0)
		print("MEDIDA carro %.0f us, pneu (x4) %.0f us, piloto (1 a cada 4) %.0f us" % [
			carro / 500.0, pneu / 500.0, (Time.get_ticks_usec() - t) / 500.0])
	get_tree().quit()
