class_name BotaoIcone
extends Button
## Botão pequeno do topo da tela, com o desenho feito em código.

enum Icone { PAUSA, CAMERA, VOLTAR }

const TRACO := Color(1, 1, 1, 0.92)

var icone: Icone


func _init(qual: Icone) -> void:
	icone = qual
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(76, 60)
	for estado: String in ["normal", "hover", "pressed"]:
		var c := StyleBoxFlat.new()
		c.bg_color = Color(0.95, 0.45, 0.05, 0.7) if estado == "pressed" else Color(0.03, 0.035, 0.045, 0.5)
		c.set_corner_radius_all(14)
		add_theme_stylebox_override(estado, c)


func _draw() -> void:
	var c := size * 0.5
	match icone:
		Icone.PAUSA:
			draw_rect(Rect2(c + Vector2(-10, -13), Vector2(7, 26)), TRACO)
			draw_rect(Rect2(c + Vector2(3, -13), Vector2(7, 26)), TRACO)
		Icone.CAMERA:
			draw_rect(Rect2(c + Vector2(-19, -10), Vector2(26, 20)), TRACO)
			draw_colored_polygon([c + Vector2(9, -2), c + Vector2(19, -10), c + Vector2(19, 10), c + Vector2(9, 2)], TRACO)
		Icone.VOLTAR:
			draw_arc(c + Vector2(0, 2), 12.0, -PI * 0.5, PI * 0.95, 24, TRACO, 4.0, true)
			draw_colored_polygon([c + Vector2(1, -18), c + Vector2(1, -2), c + Vector2(-11, -10)], TRACO)
