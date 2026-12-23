class_name Painel
extends Control
## Tempos, diferença para o fantasma, velocidade, marcha, giro e avisos.

const LARANJA := Color(1.0, 0.5, 0.08)
const FRACO := Color(1, 1, 1, 0.72)
const VERDE := Color(0.35, 0.95, 0.5)
const VERMELHO := Color(1.0, 0.38, 0.3)
const FUNDO := Color(0.03, 0.035, 0.045, 0.55)
## Canto do quadro da esquerda; a folga evita o canto arredondado e o furo da câmera do celular.
const CANTO := Vector2(44, 18)
const LARGURA := 236.0
const RAIO := 104.0
const INICIO := PI * 0.8
const ARCO := PI * 1.4
## A partir daqui o giro fica vermelho.
const VERMELHO_EM := 0.92

var carro: Carro
var relogio: Cronometro
var fantasma: Fantasma
var adversarios: Adversarios

var _aviso := ""
var _tempo_aviso := 0.0
var _caixa := StyleBoxFlat.new()
var _fonte := FontVariation.new()
## O que não muda a cada quadro fica aqui e só é redesenhado quando precisa.
var _parado := Control.new()
var _valida := true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa.bg_color = FUNDO
	_caixa.set_corner_radius_all(16)
	_fonte.base_font = get_theme_default_font()
	_fonte.variation_embolden = 0.7
	_parado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_parado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_parado.show_behind_parent = true
	_parado.draw.connect(_desenhar_parado)
	add_child(_parado)


func criar_mapa(dados: DadosPista) -> void:
	var mapa := MiniMapa.new()
	mapa.position = CANTO + Vector2(22, 170)
	mapa.size = Vector2(LARGURA - 44, 112)
	add_child(mapa)
	mapa.iniciar(dados, carro, fantasma, adversarios)


func avisar(texto: String, segundos := 4.0) -> void:
	_aviso = texto
	_tempo_aviso = segundos


func _process(dt: float) -> void:
	_tempo_aviso -= dt
	if relogio and relogio.valida != _valida:
		_valida = relogio.valida
		_parado.queue_redraw()
	queue_redraw()


func _draw() -> void:
	if carro == null:
		return
	_tempos()
	_diferenca(Vector2(size.x * 0.5, 92))
	_giro_e_velocidade(_centro())
	if _tempo_aviso > 0.0:
		var forca := minf(_tempo_aviso, 1.0)
		_faixa(Vector2(size.x * 0.5, 176), _aviso, 36, Color(1, 1, 1, forca), forca)


func _centro() -> Vector2:
	return Vector2(size.x - 170, 140)


## Primeiro todas as formas, depois todos os textos: menos trocas para a placa de vídeo.
func _desenhar_parado() -> void:
	if carro == null:
		return
	var c := _centro()
	var corte := carro.dados.rpm_corte
	_parado.draw_style_box(_caixa, Rect2(CANTO, Vector2(LARGURA, 300)))
	_parado.draw_style_box(_caixa, Rect2(c + Vector2(-112, 126), Vector2(224, 28)))
	_parado.draw_circle(c, RAIO + 18, FUNDO, true, -1.0, true)
	_parado.draw_arc(c, RAIO, INICIO, INICIO + ARCO, 48, Color(1, 1, 1, 0.16), 12, true)
	_parado.draw_arc(c, RAIO, INICIO + ARCO * VERMELHO_EM, INICIO + ARCO, 12, Color(0.9, 0.12, 0.08, 0.8), 12, true)
	# Um risco e um número a cada mil giros.
	var mil_giros := range(0, int(corte / 1000.0) + 1)
	for mil: int in mil_giros:
		var para := Vector2.from_angle(INICIO + ARCO * mil * 1000.0 / corte)
		_parado.draw_line(c + para * (RAIO - 12), c + para * (RAIO - 5), Color(1, 1, 1, 0.7), 2.0, true)
	for mil: int in mil_giros:
		var para := Vector2.from_angle(INICIO + ARCO * mil * 1000.0 / corte)
		_escrever(c + para * (RAIO - 23) + Vector2(0, 5), str(mil), 14, Color(1, 1, 1, 0.6), 0.5, _parado)
	_escrever(c + Vector2(0, 38), "km/h", 18, FRACO, 0.5, _parado)
	var esquerda := CANTO.x + 18
	if _valida:
		_escrever(Vector2(esquerda, CANTO.y + 107), "Melhor", 20, FRACO, 0.0, _parado)
	else:
		_escrever(Vector2(esquerda, CANTO.y + 107), "Cortou: não conta", 20, VERMELHO, 0.0, _parado)
	_escrever(Vector2(esquerda, CANTO.y + 136), "Última", 20, FRACO, 0.0, _parado)


func _tempos() -> void:
	var esquerda := CANTO.x + 18
	var direita := CANTO.x + LARGURA - 18
	_escrever(Vector2(esquerda, CANTO.y + 28), "VOLTA %d" % (relogio.voltas + 1), 17, FRACO)
	_escrever(Vector2(direita, CANTO.y + 28), "%d fps" % roundi(Engine.get_frames_per_second()), 15, Color(1, 1, 1, 0.5), 1.0)
	_escrever(Vector2(esquerda, CANTO.y + 73), Cronometro.formatar(relogio.tempo), 42, Color.WHITE if _valida else VERMELHO)
	if _valida:
		_escrever(Vector2(direita, CANTO.y + 107), Cronometro.formatar(relogio.melhor), 20, Color.WHITE, 1.0)
	_escrever(Vector2(direita, CANTO.y + 136), Cronometro.formatar(relogio.ultima), 20, Color.WHITE, 1.0)


## No meio do topo: dá para ler sem tirar os olhos da pista.
func _diferenca(p: Vector2) -> void:
	if fantasma == null or not fantasma.tem_diferenca():
		return
	var d := fantasma.diferenca
	_faixa(p, "%+.2f" % d, 30, VERDE if d <= 0.0 else VERMELHO, 1.0)


## Texto centralizado sobre um fundo do tamanho dele. `p` é o meio do topo.
func _faixa(p: Vector2, texto: String, tamanho: int, cor: Color, forca: float) -> void:
	var largura := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x + 36
	_caixa.bg_color.a = FUNDO.a * forca
	draw_style_box(_caixa, Rect2(p.x - largura * 0.5, p.y, largura, tamanho * 1.5))
	_caixa.bg_color.a = FUNDO.a
	_escrever(p + Vector2(0, tamanho * 1.1), texto, tamanho, cor, 0.5)


func _giro_e_velocidade(c: Vector2) -> void:
	var fracao := clampf(carro.transmissao.rpm / carro.dados.rpm_corte, 0.0, 1.0)
	if fracao > 0.01:
		var cor := LARANJA if fracao < VERMELHO_EM else Color(1, 0.15, 0.1)
		draw_arc(c, RAIO, INICIO, INICIO + ARCO * fracao, maxi(4, int(48 * fracao)), cor, 12, true)
	_escrever(c + Vector2(0, 14), "%d" % absi(roundi(carro.velocidade * 3.6)), 62, Color.WHITE, 0.5)
	var m := carro.transmissao.marcha
	_escrever(c + Vector2(0, 86), "R" if m < 0 else ("N" if m == 0 else str(m)), 42, LARANJA, 0.5)
	var a := carro.assistencias
	_luz(c + Vector2(-78, 146), "ABS", a.abs_atuando)
	_luz(c + Vector2(-5, 146), "TRAÇÃO", a.tracao_atuando)
	_luz(c + Vector2(74, 146), "ESTAB", a.estabilidade_atuando)


func _luz(p: Vector2, texto: String, acesa: bool) -> void:
	_escrever(p, texto, 15, LARANJA if acesa else Color(1, 1, 1, 0.4), 0.5)


## `ancora`: 0 = começa em p, 0,5 = centro, 1 = termina em p.
func _escrever(p: Vector2, texto: String, tamanho: int, cor: Color, ancora := 0.0, onde: Control = self) -> void:
	if ancora > 0.0:
		p.x -= _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x * ancora
	onde.draw_string(_fonte, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
