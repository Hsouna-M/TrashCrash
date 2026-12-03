class_name Card
extends Node2D
## Fiche du dernier matériau obtenu (ou aide « Comment jouer » au début).

const W := 500.0
const H := 592.0
const WEIGHT := ["très léger", "léger", "moyen", "lourd", "très lourd"]
const PRICE := ["très bas", "bas", "moyen", "élevé", "très élevé"]

var base_x := 0.0
var materials := {}
var mat_id := ""
var mat := {}
var origin := ""
var is_new := false


func clear() -> void:
	mat_id = ""
	queue_redraw()


func show_material(id: String, m: Dictionary, origin_plural: String, new: bool) -> void:
	mat_id = id
	mat = m
	origin = origin_plural
	is_new = new
	queue_redraw()
	# La fiche glisse depuis la droite.
	position.x = base_x + 40
	modulate.a = 0.0
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position:x", base_x, 0.25)
	t.tween_property(self, "modulate:a", 1.0, 0.2)


func _draw() -> void:
	draw_style_box(Art.box(Art.SURFACE, Art.INK, 3, 22), Rect2(0, 0, W, H))
	if mat_id == "":
		_draw_help()
	else:
		_draw_material()


func _draw_help() -> void:
	Art.text(self, Art.title_font, Vector2(32, 58), "Comment jouer", 32, Art.INK)
	# La boucle du jeu, en image.
	Art.draw_object_tile(self, Rect2(40, 96, 96, 96), "canette")
	Art.draw_arrow(self, Vector2(150, 144), Vector2(196, 144))
	Art.draw_token(self, Vector2(250, 144), 40, materials["Al"], "Al")
	Art.draw_arrow(self, Vector2(306, 144), Vector2(352, 144))
	draw_texture_rect(Art.tex["usine"], Rect2(366, 100, 92, 92), false)
	Art.text(self, Art.text_font, Vector2(88, 222), "3 objets", 18, Art.INK_SOFT, 1)
	Art.text(self, Art.text_font, Vector2(250, 222), "1 matériau", 18, Art.INK_SOFT, 1)
	Art.text(self, Art.text_font, Vector2(412, 222), "l'usine", 18, Art.INK_SOFT, 1)

	var y := 270.0
	var lines := [
		["recyclable", "Aligne 3 objets identiques : ils se démontent en un jeton matériau."],
		["recyclable", "Aligne 3 jetons recyclables : ils partent à l'usine et rapportent des points."],
		["none", "Non recyclable : un bloc résidu bloque la colonne et la jauge monte."],
		["partial", "Atteins le score avant la fin des coups. Jauge dans le rouge : perdu !"],
	]
	for l in lines:
		Art.draw_badge(self, Vector2(50, y + 4), 14, l[0])
		draw_multiline_string(Art.text_font, Vector2(80, y + 11), l[1], HORIZONTAL_ALIGNMENT_LEFT, W - 112, 19, 2, Art.INK)
		y += 62
	draw_line(Vector2(32, y), Vector2(W - 32, y), Art.GRID, 2)
	Art.text(self, Art.bold_font, Vector2(32, y + 34), "Flèches + A : choisir, puis une direction", 19, Art.INK)
	Art.text(self, Art.text_font, Vector2(32, y + 62), "Souris : cliquer deux cases voisines", 19, Art.INK_SOFT)


func _draw_material() -> void:
	var y := 28.0
	if is_new:
		var label := "NOUVEAU MATÉRIAU"
		var tw := Art.text_width(Art.bold_font, label, 18)
		Art.pill(self, Rect2(28, y, tw + 36, 36), Art.YELLOW, label, Art.bold_font, 18)
		y += 52
	else:
		y += 8
	Art.draw_token(self, Vector2(80, y + 50), 48, mat, mat_id)
	Art.text(self, Art.title_font, Vector2(150, y + 44), mat.name, 30, Art.INK)
	Art.text(self, Art.text_font, Vector2(150, y + 76), "vient de 3 " + origin, 20, Art.INK_SOFT)
	y += 128
	draw_line(Vector2(28, y), Vector2(W - 28, y), Art.GRID, 2)
	y += 22

	var s: Dictionary = mat.stats
	var co2_level := int(s.co2)
	var co2_col: Color = Art.CO2_COLORS[0 if co2_level <= 2 else (1 if co2_level <= 3 else 2)]
	var rows := [
		["Résistance", int(s.resistance), 10, "%d / 10" % int(s.resistance), Art.INK],
		["Poids", int(s.weight), 5, WEIGHT[clampi(int(s.weight) - 1, 0, 4)], Art.INK],
		["Prix", int(s.price), 5, PRICE[clampi(int(s.price) - 1, 0, 4)], Art.INK],
		# Seule la ligne CO₂ utilise la couleur de la jauge : elle parle de la même chose.
		["CO₂", co2_level, 5, Art.kg(float(mat.co2_kg)), co2_col],
	]
	for row in rows:
		Art.text(self, Art.text_font, Vector2(28, y + 18), row[0], 20, Art.INK_SOFT)
		var n: int = row[2]
		var bw := 210.0
		var seg := (bw - (n - 1) * 4.0) / n
		for i in n:
			var r := Rect2(150 + i * (seg + 4), y, seg, 22)
			if i < row[1]:
				draw_style_box(Art.box(row[4], Art.INK, 2, 4), r)
			else:
				draw_style_box(Art.box(Art.SURFACE, Art.INK, 2, 4), r)
		Art.text(self, Art.bold_font, Vector2(W - 28, y + 18), row[3], 20, Art.INK, 2)
		y += 46

	y += 10
	var rule_title := ""
	var rule := ""
	match mat.recyclability:
		"recyclable":
			rule_title = "Recyclable"
			rule = "Aligne 3 jetons %s : ils partent à l'usine et rapportent des points." % mat_id
		"partial":
			rule_title = "Partiellement recyclable"
			rule = "Aligne 3 jetons %s : des points, mais la jauge monte un peu." % mat_id
		_:
			rule_title = "Non recyclable"
			rule = "Aligne 3 jetons %s : un bloc résidu bloque la colonne et la jauge monte beaucoup." % mat_id
	var box_h := 124.0
	draw_style_box(Art.box(Art.SURFACE, Art.INK, 3, 16), Rect2(28, y, W - 56, box_h))
	Art.draw_badge(self, Vector2(62, y + 36), 18, mat.recyclability)
	Art.text(self, Art.bold_font, Vector2(94, y + 43), rule_title, 22, Art.INK)
	draw_multiline_string(Art.text_font, Vector2(94, y + 74), rule, HORIZONTAL_ALIGNMENT_LEFT, W - 56 - 84, 19, 2, Art.INK)
	Art.text(self, Art.text_font, Vector2(28, H - 20), "Valeurs d'exemple, à remplacer par des sources.", 18, Art.INK_SOFT)
