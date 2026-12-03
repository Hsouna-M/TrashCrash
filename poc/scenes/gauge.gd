class_name Gauge
extends Node2D
## Jauge CO₂ verticale : se remplit par le bas, 3 zones, 2 seuils, valeur chiffrée.
## Trois indices hors couleur pour les joueurs daltoniens : hauteur, seuils, chiffre.

const W := 46.0
const H := 500.0

var max_kg := 10.0
var zones := [5.0, 8.0]
var value := 0.0:
	set(v):
		value = v
		queue_redraw()


func top_point() -> Vector2:
	return position + Vector2(W / 2, _y(value))


func _y(kg: float) -> float:
	return H - H * clamp(kg / max_kg, 0.0, 1.0)


func _rbox(color: Color, top: int, bottom: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left = top
	sb.corner_radius_top_right = top
	sb.corner_radius_bottom_left = bottom
	sb.corner_radius_bottom_right = bottom
	sb.anti_aliasing = true
	return sb


func _draw() -> void:
	Art.text(self, Art.bold_font, Vector2(0, -16), "CO₂", 22, Art.INK)
	var bounds := [0.0, zones[0], zones[1], max_kg]
	for z in 3:
		var y0 := _y(bounds[z + 1])
		var y1 := _y(bounds[z])
		var tint: Color = Art.CO2_COLORS[z].lerp(Art.PAPER, 0.78)
		draw_style_box(_rbox(tint, 12 if z == 2 else 0, 12 if z == 0 else 0), Rect2(0, y0, W, y1 - y0))
	if value > 0.01:
		var yv := _y(value)
		var full := value >= max_kg * 0.97
		draw_style_box(_rbox(Art.CO2_COLORS[Art.co2_zone(value, zones)], 12 if full else 2, 12),
				Rect2(0, yv, W, H - yv))
	for z in zones:
		var y := _y(z)
		draw_dashed_line(Vector2(0, y), Vector2(W, y), Art.INK, 2.0, 6.0)
		Art.text(self, Art.text_font, Vector2(W + 8, y + 7), str(int(z)), 18, Art.INK_SOFT)
	Art.text(self, Art.text_font, Vector2(W + 8, 8), "%d kg" % int(max_kg), 18, Art.INK_SOFT)
	Art.text(self, Art.text_font, Vector2(W + 8, H + 6), "0", 18, Art.INK_SOFT)
	draw_style_box(Art.box(Color(0, 0, 0, 0), Art.INK, 3, 13), Rect2(-1.5, -1.5, W + 3, H + 3))
	Art.pill(self, Rect2(W / 2 - 46, H + 16, 92, 40), Art.SURFACE, Art.kg(value), Art.bold_font, 22)
