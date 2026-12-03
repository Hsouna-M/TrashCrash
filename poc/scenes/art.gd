class_name Art
extends RefCounted
## Charte graphique (cf. Direction artistique) + fonctions de dessin partagées.
## Tout est dessiné en vectoriel par Godot : léger pour le Raspberry Pi.

const INK := Color("#1E2A33")
const INK_SOFT := Color("#5B6770")
const PAPER := Color("#F4F1EA")
const SURFACE := Color("#FFFFFF")
const GRID := Color("#E7E2D7")
const CELL_BG := Color("#FBF8F1")
const CELL_BORDER := Color("#D6CEBF")
const CELL_EMPTY := Color("#CFC8BA")
const YELLOW := Color("#FFC83D")
const PALE_YELLOW := Color("#FFF0C4")
# Réservé à la jauge CO₂, jamais ailleurs (règle n°1).
const CO2_COLORS := [Color("#2E9E5B"), Color("#F08A24"), Color("#D93B3B")]
const RES_BODY := Color("#4B4541")
const RES_HATCH := Color("#2F2A27")
const SMOKE := Color("#A39A93")
const ICONS := ["canette", "bouteille_verre", "bouteille_eau", "pot_yaourt", "boite_carton", "usine"]

static var title_font: FontVariation
static var text_font: Font
static var bold_font: Font
static var tex := {}
static var _boxes := {}
static var _res_poly := PackedVector2Array([
	Vector2(-40, -33), Vector2(-18, -41), Vector2(6, -36), Vector2(30, -43),
	Vector2(42, -20), Vector2(37, 6), Vector2(43, 30), Vector2(21, 41),
	Vector2(-5, 37), Vector2(-29, 43), Vector2(-42, 19), Vector2(-37, -8)])
static var _res_hatch: Array = []


static func setup() -> void:
	title_font = FontVariation.new()
	title_font.base_font = load("res://assets/fonts/Fredoka.ttf")
	var ts := TextServerManager.get_primary_interface()
	title_font.variation_opentype = {ts.name_to_tag("weight"): 600}
	text_font = load("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf")
	bold_font = load("res://assets/fonts/AtkinsonHyperlegible-Bold.ttf")
	for n in ICONS:
		# SVG rastérisé à ×2 pour rester net pendant les zooms.
		var img := Image.new()
		img.load_svg_from_buffer(FileAccess.get_file_as_bytes("res://assets/icons/%s.svg" % n), 2.0)
		img.generate_mipmaps()
		tex[n] = ImageTexture.create_from_image(img)
	for i in range(-9, 10):
		var o := i * 11.0
		var seg := PackedVector2Array([Vector2(o - 50, 50), Vector2(o + 50, -50)])
		for piece in Geometry2D.intersect_polyline_with_polygon(seg, _res_poly):
			_res_hatch.append(piece)


static func box(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var k := "%s|%s|%d|%d" % [bg.to_html(), border.to_html(), bw, radius]
	if not _boxes.has(k):
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = border
		sb.set_border_width_all(bw)
		sb.set_corner_radius_all(radius)
		sb.anti_aliasing = true
		_boxes[k] = sb
	return _boxes[k]


static func kg(v: float) -> String:
	return ("%.1f kg" % v).replace(".", ",")


# --- Texte (gère « CO₂ » : le 2 est dessiné en indice) -----------------------

static func text_width(font: Font, s: String, size: int) -> float:
	var parts := s.split("₂")
	var wsum := 0.0
	for i in parts.size():
		wsum += font.get_string_size(parts[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if i < parts.size() - 1:
			wsum += font.get_string_size("2", HORIZONTAL_ALIGNMENT_LEFT, -1, int(size * 0.62)).x + 1
	return wsum


static func text(ci: CanvasItem, font: Font, pos: Vector2, s: String, size: int, color: Color, align := 0) -> void:
	# align : 0 gauche, 1 centré, 2 droite (pos = point d'ancrage sur la ligne de base)
	var x := pos.x
	if align == 1:
		x -= text_width(font, s, size) / 2.0
	elif align == 2:
		x -= text_width(font, s, size)
	var parts := s.split("₂")
	for i in parts.size():
		ci.draw_string(font, Vector2(x, pos.y), parts[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
		x += font.get_string_size(parts[i], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		if i < parts.size() - 1:
			var sub := int(size * 0.62)
			ci.draw_string(font, Vector2(x + 1, pos.y + size * 0.22), "2", HORIZONTAL_ALIGNMENT_LEFT, -1, sub, color)
			x += font.get_string_size("2", HORIZONTAL_ALIGNMENT_LEFT, -1, sub).x + 1


static func pill(ci: CanvasItem, r: Rect2, bg: Color, label: String, font: Font, size: int, border := 3, fg := INK) -> void:
	ci.draw_style_box(box(bg, INK, border, int(r.size.y / 2)), r)
	text(ci, font, Vector2(r.get_center().x, r.get_center().y + size * 0.36), label, size, fg, 1)


static func button(ci: CanvasItem, r: Rect2, label: String, primary := true) -> void:
	# Bouton de la DA : cerné d'encre avec ombre pleine de 5 px.
	ci.draw_style_box(box(INK, INK, 0, int(r.size.y / 2)), Rect2(r.position + Vector2(0, 5), r.size))
	ci.draw_style_box(box(YELLOW if primary else SURFACE, INK, 3, int(r.size.y / 2)), r)
	text(ci, title_font, Vector2(r.get_center().x, r.get_center().y + 11), label, 30, INK, 1)


# --- Jeton matériau : rond + code + badge de recyclabilité --------------------

static func draw_token(ci: CanvasItem, c: Vector2, r: float, m: Dictionary, code: String) -> void:
	var col := Color(m.color)
	ci.draw_circle(c, r, col, true, -1.0, true)
	var detail := col.darkened(0.22)
	match m.get("texture", ""):
		"reflet":
			ci.draw_arc(c, r * 0.7, -2.5, -1.55, 12, Color(1, 1, 1, 0.95), r * 0.13, true)
		"ondulation":
			var pts := PackedVector2Array()
			for i in 13:
				var t := i / 12.0
				pts.append(c + Vector2((t - 0.5) * r * 1.5, r * 0.5 + sin(t * TAU * 2.0) * r * 0.08))
			ci.draw_polyline(pts, detail, 2.0, true)
		"granules":
			for p in [Vector2(-0.45, -0.5), Vector2(0.45, -0.52), Vector2(0.0, 0.62)]:
				ci.draw_arc(c + p * r, r * 0.1, 0, TAU, 10, detail, 2.0, true)
		"confettis":
			var cc := [Color("#E0559A"), Color("#3D7DD8"), Color("#FFC83D"), Color("#7B5CC4")]
			var ps := [Vector2(-0.55, -0.45), Vector2(0.5, -0.5), Vector2(-0.45, 0.55), Vector2(0.15, 0.62)]
			for i in 4:
				ci.draw_rect(Rect2(c + ps[i] * r - Vector2(3, 3), Vector2(6, 6)), cc[i])
	ci.draw_arc(c, r, 0, TAU, 48, INK, max(2.5, r * 0.1), true)
	var fs := int(r * 0.7)
	var fg := INK if col.get_luminance() > 0.45 else Color.WHITE
	text(ci, bold_font, c + Vector2(0, fs * 0.36), code, fs, fg, 1)
	draw_badge(ci, c + Vector2(r * 0.74, r * 0.74), max(9.0, r * 0.36), m.recyclability)


static func draw_badge(ci: CanvasItem, c: Vector2, r: float, rec: String) -> void:
	match rec:
		"none":
			# Carré noir barré : non recyclable.
			var half := r * 0.95
			ci.draw_style_box(box(INK, INK, 0, int(r * 0.25)), Rect2(c - Vector2(half, half), Vector2(half, half) * 2))
			var d := r * 0.45
			ci.draw_line(c + Vector2(-d, -d), c + Vector2(d, d), Color.WHITE, r * 0.25, true)
			ci.draw_line(c + Vector2(d, -d), c + Vector2(-d, d), Color.WHITE, r * 0.25, true)
		"partial":
			# Disque à moitié noir : partiellement recyclable.
			ci.draw_circle(c, r, Color.WHITE, true, -1.0, true)
			var pts := PackedVector2Array([c])
			for i in 17:
				var a := PI / 2 + PI * i / 16.0
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			ci.draw_colored_polygon(pts, INK)
			ci.draw_arc(c, r, 0, TAU, 32, INK, max(2.0, r * 0.16), true)
		_:
			# Boucle fléchée : recyclable.
			ci.draw_circle(c, r, Color.WHITE, true, -1.0, true)
			ci.draw_arc(c, r, 0, TAU, 32, INK, max(2.0, r * 0.16), true)
			var rr := r * 0.52
			var a0 := -PI / 2 + 0.5
			var a1 := a0 + TAU - 1.1
			ci.draw_arc(c, rr, a0, a1, 24, INK, r * 0.2, true)
			var p := c + Vector2(cos(a1), sin(a1)) * rr
			var tg := Vector2(-sin(a1), cos(a1))
			var nm := Vector2(cos(a1), sin(a1))
			ci.draw_colored_polygon(PackedVector2Array([
				p + tg * rr * 0.75, p + nm * rr * 0.55, p - nm * rr * 0.55]), INK)


# --- Bloc résidu : lourd, sale, déplacé ---------------------------------------

static func draw_residue(ci: CanvasItem, c: Vector2, cracked := false) -> void:
	var poly := PackedVector2Array()
	for p in _res_poly:
		poly.append(c + p)
	ci.draw_colored_polygon(poly, RES_BODY)
	for piece in _res_hatch:
		var pp := PackedVector2Array()
		for p in piece:
			pp.append(c + p)
		ci.draw_polyline(pp, RES_HATCH, 4.0, true)
	var crack := PackedVector2Array([c + Vector2(-8, -34), c + Vector2(2, -16), c + Vector2(-10, -2), c + Vector2(4, 14)])
	ci.draw_polyline(crack, YELLOW if cracked else SMOKE, 4.0 if cracked else 2.0, true)
	if cracked:
		ci.draw_polyline(PackedVector2Array([c + Vector2(18, -30), c + Vector2(10, -6), c + Vector2(26, 12)]), YELLOW, 4.0, true)
	var closed := poly.duplicate()
	closed.append(poly[0])
	ci.draw_polyline(closed, INK, 3.0, true)
	ci.draw_style_box(box(RES_HATCH, RES_HATCH, 0, 8), Rect2(c + Vector2(-24, 10), Vector2(48, 24)))
	text(ci, bold_font, c + Vector2(-2, 28), "CO₂", 18, Color.WHITE, 1)
	for s in [[Vector2(31, -44), 9.0], [Vector2(43, -55), 6.0]]:
		ci.draw_circle(c + s[0], s[1], SMOKE, true, -1.0, true)
		ci.draw_arc(c + s[0], s[1], 0, TAU, 20, INK, 2.0, true)


# --- Divers --------------------------------------------------------------------

static func draw_star(ci: CanvasItem, c: Vector2, r: float, filled: bool) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * PI / 5
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	ci.draw_colored_polygon(pts, YELLOW if filled else SURFACE)
	pts.append(pts[0])
	ci.draw_polyline(pts, INK, 3.0, true)


static func draw_arrow(ci: CanvasItem, a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x)
	ci.draw_line(a, b - d * 10, INK_SOFT, 3.0, true)
	ci.draw_colored_polygon(PackedVector2Array([b, b - d * 13 + n * 7, b - d * 13 - n * 7]), INK_SOFT)


static func draw_object_tile(ci: CanvasItem, r: Rect2, icon: String) -> void:
	ci.draw_style_box(box(CELL_BG, CELL_BORDER, 2, int(r.size.x * 0.18)), r)
	var s := r.size.x * 0.82
	ci.draw_texture_rect(tex[icon], Rect2(r.get_center() - Vector2(s, s) / 2, Vector2(s, s)), false)


static func co2_zone(v: float, zones: Array) -> int:
	if v < zones[0]: return 0
	if v < zones[1]: return 1
	return 2
