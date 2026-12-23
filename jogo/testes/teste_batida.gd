extends Node3D
## Batidas de propósito entre carros, num piso plano: ninguém voa, capota, gruda ou ganha velocidade do nada.
##
## Todas acontecem ao mesmo tempo, cada uma no seu canto do piso.

const CARRO := preload("res://cenas/carro.tscn")
const SEGUNDOS := 5
const LONGE := 400.0

## Cada carro: x, z, ângulo (graus; 0 = anda para -z), km/h, acelerador, freio, direção (positivo = direita).
const CASOS := {
	"traseira 120 contra 60": [[0, 14, 0, 120, 0, 0, 0], [0, 0, 0, 60, 0.3, 0, 0]],
	"traseira 100 contra parado": [[0, 14, 0, 100, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0]],
	"traseira meio carro 130 contra 70": [[0.8, 14, 0, 130, 0, 0, 0], [0, 0, 0, 70, 0.3, 0, 0]],
	"lado a lado, um fecha": [[0, 0, 0, 100, 0.5, 0, 0], [2.1, 0.5, 0, 100, 0.5, 0, -0.5]],
	"toque na quina traseira": [[1.35, 3.6, 0, 125, 0.6, 0, -0.9], [0, 0, 0, 90, 0.6, 0, 0]],
	"batida em T a 80": [[0, 14, 0, 80, 0, 0, 0], [0, 0, 90, 0, 0, 0, 0]],
	"batida em T a 130": [[0, 14, 0, 130, 0, 0, 0], [0, 0, 90, 0, 0, 0, 0]],
	"de frente 80 contra 80": [[0, 14, 0, 80, 0, 0, 0], [0, -14, 180, 80, 0, 0, 0]],
	"de frente pela metade 100 contra 100": [[0.8, 14, 0, 100, 0, 0, 0], [0, -14, 180, 100, 0, 0, 0]],
	"engavetamento de quatro": [[0, 24, 0, 120, 0, 0, 0], [0.2, 12, 0, 90, 0, 0.3, 0], [-0.2, 5, 0, 60, 0, 1, 0],
			[0, 0, 0, 20, 0, 1, 0]],
	"empurra quem está freado": [[0, 4.2, 0, 0, 1, 0, 0], [0, 0, 0, 0, 0, 1, 0]],
}

var _falhas := 0


func _ready() -> void:
	_executar.call_deferred()


func _executar() -> void:
	print("== batidas entre carros")
	_piso()
	var grupos := {}
	for nome: String in CASOS:
		grupos[nome] = _montar(CASOS[nome], Vector3(grupos.size() * LONGE, 0, 0))
	for passo in SEGUNDOS * 120:
		await get_tree().physics_frame
		for nome: String in grupos:
			_medir(grupos[nome], passo)
	for nome: String in grupos:
		_julgar(nome, grupos[nome])
	await _separar(grupos["empurra quem está freado"].carros)
	print("FALHAS: ", _falhas)
	get_tree().quit(1 if _falhas else 0)


func _piso() -> void:
	var corpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(LONGE * (CASOS.size() + 1), 2, 2000)
	forma.shape = caixa
	corpo.add_child(forma)
	corpo.position = Vector3(LONGE * CASOS.size() * 0.5, -1, 0)
	add_child(corpo)


func _montar(lista: Array, centro: Vector3) -> Dictionary:
	var g := {carros = [] as Array[Carro], alto = 0.0, inclina = 1.0, giro = 0.0, sobe = 0.0, ganho = 0.0, toques = 0,
			energia = 0.0, tranco = 0.0}
	for d: Array in lista:
		var c := CARRO.instantiate() as Carro
		add_child(c)
		var base := Basis(Vector3.UP, deg_to_rad(d[2]))
		c.reposicionar(Transform3D(base, centro + Vector3(d[0], 0.0, d[1])))
		c.linear_velocity = -base.z * d[3] / 3.6
		for r in c.rodas:
			r.velocidade_angular = d[3] / 3.6 / c.dados.raio
		c.entrada.acelerador = d[4]
		c.entrada.freio = d[5]
		c.entrada.direcao = d[6]
		c.contact_monitor = true
		c.max_contacts_reported = 4
		c.body_entered.connect(func(outro: Node) -> void: g.toques += int(outro is Carro))
		g.carros.append(c)
		g.energia += _energia(c)
	return g


func _energia(c: Carro) -> float:
	return 0.5 * c.mass * c.linear_velocity.length_squared()


func _medir(g: Dictionary, passo: int) -> void:
	var soma := 0.0
	for c: Carro in g.carros:
		soma += _energia(c)
		g.alto = maxf(g.alto, c.global_position.y)
		g.inclina = minf(g.inclina, c.global_basis.y.y)
		g.giro = maxf(g.giro, c.angular_velocity.length())
		g.sobe = maxf(g.sobe, c.linear_velocity.y)
		if passo > 1:
			g.tranco = maxf(g.tranco, c.aceleracao_local.length() / 9.8)
	g.ganho = maxf(g.ganho, soma / maxf(g.energia, 1.0) if g.energia > 1000.0 else 0.0)


func _julgar(nome: String, g: Dictionary) -> void:
	var fim: Array = g.carros.map(func(c: Carro) -> int: return roundi(c.linear_velocity.length() * 3.6))
	print("  %s: subiu %.2f m, inclinou %d°, girou %.1f rad/s, tranco %d g, energia x%.2f, toques %d, km/h no fim %s" % [nome,
			g.alto, rad_to_deg(acos(clampf(g.inclina, -1, 1))), g.giro, g.tranco, g.ganho, g.toques, fim])
	_checar(g.toques > 0, nome + ": os carros se tocam")
	_checar(g.alto < 0.5 and g.inclina > 0.8, nome + ": ninguém voa nem capota")
	_checar(g.giro < 6.0, nome + ": ninguém roda feito pião")
	_checar(g.ganho < 1.15, nome + ": a batida não cria velocidade")


## Quem empurrou engata a ré e precisa conseguir sair.
func _separar(carros: Array[Carro]) -> void:
	carros[0].entrada.acelerador = 0.0
	carros[0].entrada.freio = 1.0
	var antes := carros[0].global_position.distance_to(carros[1].global_position)
	for i in 4 * 120:
		await get_tree().physics_frame
	var depois := carros[0].global_position.distance_to(carros[1].global_position)
	_checar(depois > antes + 3.0, "quem empurrou sai de ré sem grudar (%.1f m para %.1f m)" % [antes, depois])


func _checar(ok: bool, texto: String) -> void:
	if not ok:
		_falhas += 1
		print("  FALHA ", texto)
	elif not ":" in texto:
		print("  ok    ", texto)
