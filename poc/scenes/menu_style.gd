class_name MenuStyle
extends RefCounted
## Style du menu principal : couleurs de la maquette, polices Poppins, dessins partagés.

const DEPTH := 7.0
const GREEN_TOP := Color("#2f472f")
const GREEN_BOTTOM := Color("#263a27")
const GREEN_HOT_TOP := Color("#3d5e41")
const GREEN_HOT_BOTTOM := Color("#314d35")
const GREEN_EDGE := Color("#091b0c")
const RED_TOP := Color("#7a301f")
const RED_BOTTOM := Color("#68271a")
const RED_HOT_TOP := Color("#94402a")
const RED_HOT_BOTTOM := Color("#7e3321")
const RED_EDGE := Color("#2d0b09")
const ORANGE_TOP := Color("#ffd14c")
const ORANGE_BOTTOM := Color("#ffa304")
const ORANGE_EDGE := Color("#6b3d00")
const GLOW := Color("#8a7b2a")
const RING := Color("#ffd14c")
const BULLET_GREEN := Color("#69d63d")
const BULLET_GREEN_EDGE := Color("#214711")
const BULLET_RED := Color("#fe6a4a")
const BULLET_RED_EDGE := Color("#7a2018")
const CREAM := Color("#f6fff1")
const SEGMENT_TEXT := Color("#a3b5a0")
const SEGMENT_BG := Color("#0d1a0f")
const BROWN_INK := Color("#2b1608")
const WOOD := Color("#b4804b")
const WOOD_LIGHT := Color("#bd8d58")
const WOOD_EDGE := Color("#4b290b")
const WOOD_GRAIN := Color("#8f6232")
const CHIP_BG := Color("#1b1109")
const CHIP_EDGE := Color("#694f38")
const CHIP_KEY := Color("#f3d768")
const PILL_GREEN := Color("#6ed23c")
const PILL_TEXT := Color("#1c5a10")
const ROW_COLORS: Array[Color] = [
	Color("#f8e8c4"), Color("#ffd24d"), Color("#e8e8ea"),
	Color("#e0a56c"), Color("#f8e8c4"), Color("#f8e8c4"),
]
const ROW_PLAYER := Color("#d6f0b8")

static var bold: Font
static var semibold: Font


static func setup() -> void:
	bold = load("res://assets/fonts/Poppins-Bold.ttf")
	semibold = load("res://assets/fonts/Poppins-SemiBold.ttf")


static func rounded_points(r: Rect2, radius: float, segments := 7) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var rad := minf(radius, minf(r.size.x, r.size.y) * 0.5)
	var corners := [
		[Vector2(r.end.x - rad, r.position.y + rad), -PI / 2.0],
		[Vector2(r.end.x - rad, r.end.y - rad), 0.0],
		[Vector2(r.position.x + rad, r.end.y - rad), PI / 2.0],
		[Vector2(r.position.x + rad, r.position.y + rad), PI],
	]
	for c in corners:
		for i in segments + 1:
			var a: float = c[1] + (PI / 2.0) * i / segments
			pts.append((c[0] as Vector2) + Vector2(cos(a), sin(a)) * rad)
	return pts


static func fill_gradient(ci: CanvasItem, r: Rect2, radius: float, top: Color, bottom: Color) -> void:
	var pts := rounded_points(r, radius)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(bottom, clampf((p.y - r.position.y) / maxf(r.size.y, 1.0), 0.0, 1.0)))
	ci.draw_polygon(pts, cols)


static func outline(ci: CanvasItem, r: Rect2, radius: float, color: Color, width: float) -> void:
	var pts := rounded_points(r, radius)
	pts.append(pts[0])
	ci.draw_polyline(pts, color, width, true)


static func block(ci: CanvasItem, face: Rect2, depth: float, top: Color, bottom: Color, edge: Color, radius := 11.0) -> void:
	ci.draw_style_box(Art.box(edge, edge, 0, int(radius)), Rect2(face.position, face.size + Vector2(0, depth)))
	fill_gradient(ci, face, radius, top, bottom)
	outline(ci, face, radius, edge, 2.0)


static func triangle(ci: CanvasItem, x: float, cy: float, h: float, color: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([Vector2(x, cy - h / 2.0), Vector2(x + h * 0.9, cy), Vector2(x, cy + h / 2.0)]), color)


static func square_bullet(ci: CanvasItem, x: float, cy: float, fill: Color, edge: Color) -> void:
	var r := Rect2(x, cy - 11.0, 22, 22)
	ci.draw_style_box(Art.box(edge, edge, 0, 5), r)
	ci.draw_style_box(Art.box(fill, edge, 0, 4), r.grow(-2.5))


static func outlined_text(ci: CanvasItem, font: Font, pos: Vector2, s: String, size: int, fill: Color, edge: Color, align := 1) -> void:
	var x := pos.x
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if align == 1:
		x -= w / 2.0
	elif align == 2:
		x -= w
	ci.draw_string_outline(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 7, edge)
	ci.draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, fill)


static func wood_panel(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_style_box(Art.box(WOOD_EDGE, WOOD_EDGE, 0, 16), Rect2(r.position + Vector2(0, 7), r.size))
	fill_gradient(ci, r, 16.0, WOOD, WOOD_LIGHT)
	var y := r.position.y + 6.0
	var i := 0
	while y < r.end.y - 6.0:
		var inset := 14.0 + float((i * 37) % 23)
		ci.draw_line(Vector2(r.position.x + inset, y), Vector2(r.end.x - inset * 0.6, y), Color(WOOD_GRAIN, 0.22), 1.5)
		y += 6.0 + float((i * 5) % 3)
		i += 1
	outline(ci, r, 16.0, WOOD_EDGE, 3.0)


static func list_row(ci: CanvasItem, r: Rect2, fill: Color) -> void:
	ci.draw_style_box(Art.box(WOOD_EDGE, WOOD_EDGE, 0, 11), Rect2(r.position + Vector2(0, 3), r.size))
	ci.draw_style_box(Art.box(fill, WOOD_EDGE, 2, 11), r)


static func thousands(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = " " + out
	return ("-" if n < 0 else "") + out
