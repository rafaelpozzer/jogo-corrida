class_name Painel
extends Control
## Velocidade, marcha, giro, tempos e avisos.

const LARANJA := Color(1.0, 0.5, 0.08)
const FRACO := Color(1, 1, 1, 0.62)

var carro: Carro
var relogio: Cronometro

var _aviso := ""
var _tempo_aviso := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func avisar(texto: String, segundos := 4.0) -> void:
	_aviso = texto
	_tempo_aviso = segundos


func _process(dt: float) -> void:
	_tempo_aviso -= dt
	queue_redraw()


func _draw() -> void:
	if carro == null:
		return
	_tempos()
	_giro_e_velocidade(Vector2(size.x - 170, 142))
	if _tempo_aviso > 0.0:
		_escrever(Vector2(size.x * 0.5, 190), _aviso, 40, Color(1, 1, 1, minf(_tempo_aviso, 1.0)), 0.5)


func _tempos() -> void:
	var x := 56.0
	_escrever(Vector2(x, 66), Cronometro.formatar(relogio.tempo), 44, Color.WHITE if relogio.valida else Color(1, 0.35, 0.25))
	_escrever(Vector2(x, 100), "Última   " + Cronometro.formatar(relogio.ultima), 22, FRACO)
	_escrever(Vector2(x, 130), "Melhor  " + Cronometro.formatar(relogio.melhor), 22, FRACO)
	if not relogio.valida:
		_escrever(Vector2(x, 162), "Cortou a pista: volta não conta", 20, Color(1, 0.45, 0.3))
	_escrever(Vector2(x, 24), "%d fps" % roundi(Engine.get_frames_per_second()), 16, Color(1, 1, 1, 0.45))


func _giro_e_velocidade(c: Vector2) -> void:
	var raio := 104.0
	var inicio := PI * 0.8
	var arco := PI * 1.4
	var corte := carro.dados.rpm_corte
	var fracao := clampf(carro.transmissao.rpm / corte, 0.0, 1.0)
	var vermelho := 0.92
	draw_circle(c, raio + 14, Color(0, 0, 0, 0.22))
	draw_arc(c, raio, inicio, inicio + arco, 48, Color(1, 1, 1, 0.2), 10, true)
	draw_arc(c, raio, inicio + arco * vermelho, inicio + arco, 12, Color(0.9, 0.12, 0.08, 0.8), 10, true)
	if fracao > 0.01:
		var cor := LARANJA if fracao < vermelho else Color(1, 0.15, 0.1)
		draw_arc(c, raio, inicio, inicio + arco * fracao, 48, cor, 10, true)
	_escrever(c + Vector2(0, 14), "%d" % absi(roundi(carro.velocidade * 3.6)), 66, Color.WHITE, 0.5)
	_escrever(c + Vector2(0, 40), "km/h", 19, FRACO, 0.5)
	var m := carro.transmissao.marcha
	_escrever(c + Vector2(0, 86), "R" if m < 0 else ("N" if m == 0 else str(m)), 38, LARANJA, 0.5)
	var a := carro.assistencias
	_luz(c + Vector2(-66, 132), "ABS", a.abs_atuando)
	_luz(c + Vector2(0, 132), "TRAÇÃO", a.tracao_atuando)
	_luz(c + Vector2(70, 132), "ESTAB", a.estabilidade_atuando)


func _luz(p: Vector2, texto: String, acesa: bool) -> void:
	_escrever(p, texto, 15, LARANJA if acesa else Color(1, 1, 1, 0.25), 0.5)


func _escrever(p: Vector2, texto: String, tamanho: int, cor: Color, ancora := 0.0) -> void:
	var fonte := get_theme_default_font()
	if ancora > 0.0:
		p.x -= fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x * ancora
	draw_string_outline(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, 5, Color(0, 0, 0, cor.a * 0.45))
	draw_string(fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
