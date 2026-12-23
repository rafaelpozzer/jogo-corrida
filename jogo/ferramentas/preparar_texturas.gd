extends SceneTree
## Adapta as fotos do Poly Haven ao jogo e desenha os letreiros. Uso: tools/preparar_texturas.sh
## Precisa de janela, porque os letreiros são desenhados pela placa de vídeo.

const DESTINO := "res://materiais/texturas/"
## Empresas inventadas: fundo, letra.
const MARCAS := [
	["PNEUS CAPIVARA", Color("f2b705"), Color("1a1a1a")], ["ÓLEO JABUTI", Color("0b6b3a"), Color("ffffff")],
	["FREIOS TATU", Color("b3161b"), Color("ffffff")], ["POSTO SERIEMA", Color("f4f4f0"), Color("0a3d91")],
	["RÁDIO CURVA", Color("16181d"), Color("35d0e6")], ["CAFÉ PÉ NA TÁBUA", Color("5a2d14"), Color("ffe3b0")],
	["OFICINA DO ZÉ", Color("0a3d91"), Color("ffd21f")], ["BATERIAS POROROCA", Color("e8590c"), Color("ffffff")],
]


func _init() -> void:
	_preparar.call_deferred()


func _preparar() -> void:
	var origem := ProjectSettings.globalize_path("res://").path_join("../arte/polyhaven/")
	_asfalto(Image.load_from_file(origem + "asphalt_track/asphalt_track_diff_1k.jpg"))
	Image.load_from_file(origem + "asphalt_track/asphalt_track_nor_gl_1k.jpg").save_jpg(DESTINO + "asfalto_relevo.jpg", 0.92)
	Image.load_from_file(origem + "leafy_grass/leafy_grass_diff_1k.jpg").save_jpg(DESTINO + "grama_cor.jpg", 0.9)
	Image.load_from_file(origem + "leafy_grass/leafy_grass_nor_gl_1k.jpg").save_jpg(DESTINO + "grama_relevo.jpg", 0.9)
	await _letreiros()
	print("PRONTO")
	quit()


## A foto é quase preta e perderia os detalhes na compressão: vira cinza médio, e o tom vem do shader.
func _asfalto(foto: Image) -> void:
	foto.convert(Image.FORMAT_L8)
	var bytes := foto.get_data()
	var soma := 0.0
	for b in bytes:
		soma += b
	var ganho := 118.0 / (soma / bytes.size())
	for i in bytes.size():
		bytes[i] = mini(roundi(bytes[i] * ganho), 255)
	Image.create_from_data(foto.get_width(), foto.get_height(), false, Image.FORMAT_L8, bytes) \
			.save_jpg(DESTINO + "asfalto_tom.jpg", 0.92)


## Atlas 1024x1024: 8 marcas (512x128), pórtico (1024x128) e placas de distância (256x256).
func _letreiros() -> void:
	var tela := SubViewport.new()
	tela.size = Vector2i(1024, 1024)
	tela.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(tela)
	for i in MARCAS.size():
		var m: Array = MARCAS[i]
		_texto(tela, Rect2((i % 2) * 512, (i / 2) * 128, 512, 128), m[0], m[1], m[2], 60)
	_texto(tela, Rect2(0, 512, 1024, 128), "LARGADA   •   CHEGADA", Color("16181d"), Color.WHITE, 78)
	for i in 3:
		_texto(tela, Rect2(i * 256, 640, 256, 256), ["150", "100", "50"][i], Color.WHITE, Color("16181d"), 118)
	for quadro in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var imagem := tela.get_texture().get_image()
	imagem.convert(Image.FORMAT_RGB8)
	imagem.save_png(DESTINO + "letreiros.png")


func _texto(pai: Node, lugar: Rect2, texto: String, fundo: Color, cor: Color, tamanho: int) -> void:
	var caixa := ColorRect.new()
	caixa.color = fundo
	caixa.position = lugar.position
	caixa.size = lugar.size
	pai.add_child(caixa)
	var fonte := FontVariation.new()
	fonte.base_font = ThemeDB.fallback_font
	fonte.variation_embolden = 1.1
	while fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x > lugar.size.x - 36.0:
		tamanho -= 2
	var letra := Label.new()
	letra.text = texto
	letra.size = lugar.size
	letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letra.add_theme_font_override("font", fonte)
	letra.add_theme_font_size_override("font_size", tamanho)
	letra.add_theme_color_override("font_color", cor)
	caixa.add_child(letra)
