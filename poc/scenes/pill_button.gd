class_name PillButton
extends Button
## Bouton du menu dessiné à la main, fidèle à la maquette : souris, clavier et manette.

enum Kind { PRIMARY, NORMAL, DANGER, SEGMENT, CHIP }

var kind: Kind = Kind.NORMAL
var label := ""
var extra := ""
var selected := false
var marker := true
var centered := false
var font_size := 20
var text_x := 56.0


func _init(p_label: String = "", p_kind: Kind = Kind.NORMAL) -> void:
	label = p_label
	kind = p_kind
	focus_mode = Control.FOCUS_NONE if p_kind == Kind.CHIP else Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for n in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(n, empty)


func _draw() -> void:
	var mode := get_draw_mode()
	var down := mode == BaseButton.DRAW_PRESSED or mode == BaseButton.DRAW_HOVER_PRESSED
	var hot := has_focus() or is_hovered()
	match kind:
		Kind.SEGMENT:
			_draw_segment(hot, down)
		Kind.CHIP:
			_draw_chip(down)
		_:
			_draw_block(hot, down)


func _draw_block(hot: bool, down: bool) -> void:
	var shift := 3.0 if down else 0.0
	var face := Rect2(0.0, shift, size.x, size.y - MenuStyle.DEPTH)
	var top: Color
	var bottom: Color
	var edge: Color
	match kind:
		Kind.PRIMARY:
			top = MenuStyle.ORANGE_TOP
			bottom = MenuStyle.ORANGE_BOTTOM
			edge = MenuStyle.ORANGE_EDGE
		Kind.DANGER:
			top = MenuStyle.RED_HOT_TOP if hot else MenuStyle.RED_TOP
			bottom = MenuStyle.RED_HOT_BOTTOM if hot else MenuStyle.RED_BOTTOM
			edge = MenuStyle.RED_EDGE
		_:
			top = MenuStyle.GREEN_HOT_TOP if hot else MenuStyle.GREEN_TOP
			bottom = MenuStyle.GREEN_HOT_BOTTOM if hot else MenuStyle.GREEN_BOTTOM
			edge = MenuStyle.GREEN_EDGE
	if hot:
		var ring := MenuStyle.GLOW if kind == Kind.PRIMARY else MenuStyle.RING
		MenuStyle.outline(self, face.grow(3.0), 14.0, ring, 4.0 if kind == Kind.PRIMARY else 3.0)
	MenuStyle.block(self, face, MenuStyle.DEPTH - shift, top, bottom, edge)
	var cy := face.position.y + face.size.y * 0.5
	var ink := MenuStyle.BROWN_INK if kind == Kind.PRIMARY else MenuStyle.CREAM
	var font := MenuStyle.bold
	if marker:
		if kind == Kind.PRIMARY or hot:
			MenuStyle.triangle(self, text_x - 39.0 if kind == Kind.PRIMARY else 27.0, cy, 18.0, Color("#fff3d0"))
		elif kind == Kind.DANGER:
			MenuStyle.square_bullet(self, 25.0, cy, MenuStyle.BULLET_RED, MenuStyle.BULLET_RED_EDGE)
		else:
			MenuStyle.square_bullet(self, 25.0, cy, MenuStyle.BULLET_GREEN, MenuStyle.BULLET_GREEN_EDGE)
	var baseline := cy + font_size * 0.36 + 1.5
	if centered:
		Art.text(self, font, Vector2(size.x * 0.5, baseline), label, font_size, ink, 1)
	else:
		Art.text(self, font, Vector2(text_x, baseline), label, font_size, ink)


func _draw_segment(hot: bool, down: bool) -> void:
	var r := Rect2(Vector2.ZERO, size)
	if selected:
		var pressed := Rect2(r.position + Vector2(0, 1 if down else 0), r.size)
		MenuStyle.fill_gradient(self, pressed, 10.0, MenuStyle.ORANGE_TOP, MenuStyle.ORANGE_BOTTOM)
		MenuStyle.outline(self, pressed, 10.0, MenuStyle.ORANGE_EDGE, 2.0)
	if hot:
		MenuStyle.outline(self, r.grow(2.0), 12.0, MenuStyle.RING, 3.0)
	var ink := MenuStyle.BROWN_INK if selected else (MenuStyle.CREAM if hot else MenuStyle.SEGMENT_TEXT)
	Art.text(self, MenuStyle.bold, Vector2(size.x * 0.5, size.y * 0.5 + font_size * 0.36), label, font_size, ink, 1)


func _draw_chip(down: bool) -> void:
	var r := Rect2(Vector2.ZERO, size)
	var edge := MenuStyle.CHIP_KEY if (is_hovered() or down) else MenuStyle.CHIP_EDGE
	draw_style_box(Art.box(MenuStyle.CHIP_BG, edge, 2, 9), r)
	var baseline := size.y * 0.5 + font_size * 0.36
	Art.text(self, MenuStyle.bold, Vector2(14.0, baseline), label, font_size, MenuStyle.CHIP_KEY)
	var kw := Art.text_width(MenuStyle.bold, label, font_size)
	Art.text(self, MenuStyle.bold, Vector2(14.0 + kw + 8.0, baseline), extra, font_size, Color.WHITE)


func chip_width() -> float:
	return 14.0 + Art.text_width(MenuStyle.bold, label, font_size) + 8.0 + Art.text_width(MenuStyle.bold, extra, font_size) + 14.0
