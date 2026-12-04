class_name Screens
extends Node2D
## Écran titre et écran de fin (bilan CO₂), dessinés par-dessus le jeu.

var mode := ""          # "" | title | end
var button := Rect2()
var info := {}          # données de l'écran de fin
var materials := {}
var version := "dev"    # affiché en bas de l'écran titre (fichier VERSION à côté de l'exécutable)


func show_title() -> void:
	mode = "title"
	button = Rect2(100, 484, 300, 72)
	visible = true
	modulate.a = 1.0
	queue_redraw()


func show_end(data: Dictionary) -> void:
	mode = "end"
	info = data
	button = Rect2(490, 588, 300, 60)
	visible = true
	modulate.a = 0.0
	queue_redraw()
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


func hide_all() -> void:
	mode = ""
	visible = false


func _draw() -> void:
	if mode == "title":
		_draw_title()
	elif mode == "end":
		_draw_end()


func _draw_title() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Art.PAPER)
	Art.text(self, Art.title_font, Vector2(96, 236), "Matière", 96, Art.INK)
	Art.text(self, Art.title_font, Vector2(96, 336), "en boucle", 96, Art.INK)
	draw_style_box(Art.box(Art.YELLOW, Art.YELLOW, 0, 7), Rect2(100, 362, 430, 14))
	Art.text(self, Art.text_font, Vector2(100, 414), "Démonte les objets, recycle les matériaux,", 24, Art.INK)
	Art.text(self, Art.text_font, Vector2(100, 444), "atteins le score sans passer dans le rouge.", 24, Art.INK)
	Art.button(self, button, "Jouer")
	Art.text(self, Art.text_font, Vector2(100, 612), "Appuie sur Entrée ou sur A pour jouer", 20, Art.INK_SOFT)
	Art.text(self, Art.text_font, Vector2(100, 640), "Quitter : Échap ici, ou Select + Start à tout moment", 20, Art.INK_SOFT)
	Art.text(self, Art.text_font, Vector2(1210, 690), "version " + version, 18, Art.INK_SOFT, 2)

	# À droite : la boucle du jeu résumée pour qui passe devant le stand.
	draw_style_box(Art.box(Art.SURFACE, Art.INK, 3, 24), Rect2(690, 120, 520, 500))
	Art.draw_object_tile(self, Rect2(726, 170, 112, 112), "canette")
	Art.draw_arrow(self, Vector2(852, 226), Vector2(896, 226))
	Art.draw_token(self, Vector2(956, 226), 48, materials["Al"], "Al")
	Art.draw_arrow(self, Vector2(1016, 226), Vector2(1060, 226))
	draw_texture_rect(Art.tex["usine"], Rect2(1068, 172, 108, 108), false)
	Art.text(self, Art.text_font, Vector2(782, 316), "objet", 20, Art.INK_SOFT, 1)
	Art.text(self, Art.text_font, Vector2(956, 316), "matériau", 20, Art.INK_SOFT, 1)
	Art.text(self, Art.text_font, Vector2(1122, 316), "usine", 20, Art.INK_SOFT, 1)
	draw_line(Vector2(730, 352), Vector2(1170, 352), Art.GRID, 2)
	var rows := [
		["recyclable", "Recyclable", "des points, aucun CO₂"],
		["partial", "Partiellement", "des points, mais un peu de CO₂"],
		["none", "Non recyclable", "un bloc résidu bloque la colonne"],
	]
	var y := 404.0
	for r in rows:
		Art.draw_badge(self, Vector2(752, y - 7), 18, r[0])
		Art.text(self, Art.bold_font, Vector2(786, y), r[1], 20, Art.INK)
		Art.text(self, Art.text_font, Vector2(786, y + 26), r[2], 20, Art.INK_SOFT)
		y += 74


func _draw_end() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(Art.INK, 0.5))
	var card := Rect2(290, 52, 700, 616)
	draw_style_box(Art.box(Art.SURFACE, Art.INK, 3, 26), card)
	var cx := card.get_center().x
	Art.text(self, Art.title_font, Vector2(cx, 120), info.title, 44, Art.INK, 1)
	Art.text(self, Art.text_font, Vector2(cx, 154), info.subtitle, 20, Art.INK_SOFT, 1)
	var st: int = info.stars
	Art.draw_star(self, Vector2(cx - 66, 210), 28, st >= 1)
	Art.draw_star(self, Vector2(cx, 200), 34, st >= 2)
	Art.draw_star(self, Vector2(cx + 66, 210), 28, st >= 3)

	# Bilan CO₂ sur la même barre à 3 zones que la jauge, couchée.
	var bar := Rect2(340, 292, 600, 30)
	Art.text(self, Art.bold_font, Vector2(340, 278), "Ton CO₂", 20, Art.INK)
	Art.text(self, Art.bold_font, Vector2(940, 278), "%s sur %d" % [Art.kg(info.co2), int(info.co2_max)], 20, Art.INK, 2)
	var zones: Array = info.zones
	var edges := [0.0, zones[0], zones[1], info.co2_max]
	for z in 3:
		var x0: float = bar.position.x + bar.size.x * edges[z] / info.co2_max
		var x1: float = bar.position.x + bar.size.x * edges[z + 1] / info.co2_max
		draw_rect(Rect2(x0, bar.position.y, x1 - x0, bar.size.y), Art.CO2_COLORS[z].lerp(Art.PAPER, 0.78))
	var xv: float = bar.size.x * clamp(info.co2 / info.co2_max, 0.0, 1.0)
	if xv > 1:
		draw_rect(Rect2(bar.position, Vector2(xv, bar.size.y)), Art.CO2_COLORS[Art.co2_zone(info.co2, zones)])
	for s in info.star_limits:
		var xs: float = bar.position.x + bar.size.x * s / info.co2_max
		draw_dashed_line(Vector2(xs, bar.position.y - 6), Vector2(xs, bar.end.y + 6), Art.INK, 2.0, 5.0)
	draw_style_box(Art.box(Color(0, 0, 0, 0), Art.INK, 3, 8), bar.grow(1.5))
	Art.text(self, Art.text_font, Vector2(cx, 354), "3 étoiles sous %d kg · 2 étoiles sous %d kg" % [int(info.star_limits[0]), int(info.star_limits[1])], 18, Art.INK_SOFT, 1)

	# D'où vient ton CO₂ : relier ses choix à la pollution.
	Art.text(self, Art.bold_font, Vector2(340, 404), "D'où vient ton CO₂", 22, Art.INK)
	var y := 440.0
	if info.sources.is_empty():
		Art.text(self, Art.text_font, Vector2(340, y + 6), "De nulle part : tout a été recyclé !", 20, Art.INK)
	for src in info.sources:
		Art.draw_token(self, Vector2(358, y), 18, materials[src.mat], src.mat)
		Art.text(self, Art.text_font, Vector2(388, y + 7), "%s × %d" % [materials[src.mat].name, src.count], 20, Art.INK)
		Art.text(self, Art.bold_font, Vector2(640, y + 7), "+" + Art.kg(src.kg), 20, Art.INK, 2)
		y += 46

	Art.text(self, Art.bold_font, Vector2(680, 404), "Matériaux découverts", 22, Art.INK)
	var x := 704.0
	for m in info.discovered:
		Art.draw_token(self, Vector2(x, 444), 22, materials[m], m)
		x += 58
	draw_style_box(Art.box(Art.PAPER, Art.PAPER, 0, 14), Rect2(680, 482, 270, 88))
	draw_multiline_string(Art.text_font, Vector2(694, 508), info.fact, HORIZONTAL_ALIGNMENT_LEFT, 246, 18, 3, Art.INK)

	Art.button(self, button, info.button)
