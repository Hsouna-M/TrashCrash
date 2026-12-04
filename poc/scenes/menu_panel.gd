class_name MenuPanel
extends Control
## Fenêtres du menu : classement complet, réglages et règles du jeu.

signal closed
signal changed

const TITLES := {"board": "Leaderboard", "settings": "Paramètres", "how": "Comment jouer"}

var kind := ""
var level: Dictionary = {}
var rect := Rect2()
var canvas: Control
var back: PillButton
var minus: PillButton
var plus: PillButton
var sfx_toggle: PillButton
var full_toggle: PillButton


func setup(p_kind: String, p_level: Dictionary) -> void:
	kind = p_kind
	level = p_level
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	match kind:
		"board":
			rect = Rect2(290, 36, 700, 648)
		"settings":
			rect = Rect2(290, 150, 700, 420)
		_:
			rect = Rect2(290, 56, 700, 608)
	canvas = Control.new()
	canvas.size = size
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_paint)
	add_child(canvas)
	back = _button("Retour", Rect2(rect.get_center().x - 140.0, _back_y(), 280, 47), PillButton.Kind.NORMAL)
	back.marker = false
	back.centered = true
	back.pressed.connect(close)
	if kind == "settings":
		_build_settings()
	else:
		_nav(back, back, back, back, back)
	var first: Control = back if kind != "settings" else minus
	first.call_deferred("grab_focus")
	gui_input.connect(_on_background)


func close() -> void:
	Sfx.play("ui_back")
	closed.emit()
	queue_free()


func _back_y() -> float:
	match kind:
		"board":
			return rect.position.y + 584.0
		"settings":
			return rect.position.y + 345.0
	return rect.position.y + 549.0


func _button(text: String, r: Rect2, k: PillButton.Kind) -> PillButton:
	var b := PillButton.new(text, k)
	b.position = r.position
	b.size = r.size
	add_child(b)
	return b


func _on_background(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and not rect.has_point(event.position):
		close()


func _build_settings() -> void:
	var y0 := rect.position.y + 110.0
	minus = _button("−", Rect2(rect.position.x + 314.0, y0 + 5.0, 48, 47), PillButton.Kind.NORMAL)
	plus = _button("+", Rect2(rect.position.x + 510.0, y0 + 5.0, 48, 47), PillButton.Kind.NORMAL)
	sfx_toggle = _button("", Rect2(rect.position.x + 468.0, y0 + 79.0, 168, 47), PillButton.Kind.NORMAL)
	full_toggle = _button("", Rect2(rect.position.x + 468.0, y0 + 153.0, 168, 47), PillButton.Kind.NORMAL)
	for b in [minus, plus, sfx_toggle, full_toggle]:
		b.marker = false
		b.centered = true
	minus.pressed.connect(_volume.bind(-0.1))
	plus.pressed.connect(_volume.bind(0.1))
	sfx_toggle.pressed.connect(_toggle_sfx)
	full_toggle.pressed.connect(_toggle_fullscreen)
	_refresh_labels()
	_nav(minus, back, sfx_toggle, minus, plus)
	_nav(plus, back, sfx_toggle, minus, plus)
	_nav(sfx_toggle, minus, full_toggle, sfx_toggle, sfx_toggle)
	_nav(full_toggle, sfx_toggle, back, full_toggle, full_toggle)
	_nav(back, full_toggle, minus, back, back)


func _nav(a: Control, up: Control, down: Control, left: Control, right: Control) -> void:
	a.focus_neighbor_top = a.get_path_to(up)
	a.focus_neighbor_bottom = a.get_path_to(down)
	a.focus_neighbor_left = a.get_path_to(left)
	a.focus_neighbor_right = a.get_path_to(right)


func _refresh_labels() -> void:
	sfx_toggle.label = "Activés" if Profile.sfx_on else "Coupés"
	full_toggle.label = "Activé" if Profile.fullscreen else "Désactivé"
	sfx_toggle.queue_redraw()
	full_toggle.queue_redraw()
	canvas.queue_redraw()


func _volume(delta: float) -> void:
	Profile.volume = clampf(snappedf(Profile.volume + delta, 0.1), 0.0, 1.0)
	Profile.apply_audio()
	Profile.save_settings()
	Sfx.play("ui_move")
	canvas.queue_redraw()
	changed.emit()


func _toggle_sfx() -> void:
	if Profile.sfx_on:
		Sfx.play("ui_toggle")
	Profile.sfx_on = not Profile.sfx_on
	Profile.save_settings()
	if Profile.sfx_on:
		Sfx.play("ui_toggle")
	_refresh_labels()
	changed.emit()


func _toggle_fullscreen() -> void:
	Sfx.play("ui_toggle")
	Profile.fullscreen = not Profile.fullscreen
	Profile.apply_window()
	Profile.save_settings()
	_refresh_labels()
	changed.emit()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.58))


func _paint() -> void:
	MenuStyle.wood_panel(canvas, rect)
	var cx := rect.get_center().x
	MenuStyle.outlined_text(canvas, MenuStyle.bold, Vector2(cx, rect.position.y + 66.0), TITLES[kind], 34, Color.WHITE, MenuStyle.WOOD_EDGE)
	match kind:
		"board":
			_paint_board()
		"settings":
			_paint_settings()
		_:
			_paint_how()


func _paint_board() -> void:
	var cx := rect.get_center().x
	canvas.draw_style_box(Art.box(MenuStyle.PILL_GREEN, Color("#17400f"), 2, 15), Rect2(cx - 78.0, rect.position.y + 84.0, 156, 30))
	Art.text(canvas, MenuStyle.bold, Vector2(cx, rect.position.y + 105.0), "Meilleurs scores", 16, MenuStyle.PILL_TEXT, 1)
	var entries := Profile.top(10)
	for i in entries.size():
		var r := Rect2(rect.position.x + 40.0, rect.position.y + 134.0 + i * 44.0, rect.size.x - 80.0, 36)
		var fill: Color = MenuStyle.ROW_COLORS[i] if i < MenuStyle.ROW_COLORS.size() else MenuStyle.ROW_COLORS[0]
		if entries[i].name == "Toi":
			fill = MenuStyle.ROW_PLAYER
		MenuStyle.list_row(canvas, r, fill)
		var base := r.position.y + 18.0 + 20 * 0.36
		Art.text(canvas, MenuStyle.bold, Vector2(r.position.x + 22.0, base), str(i + 1), 20, MenuStyle.BROWN_INK)
		Art.text(canvas, MenuStyle.bold, Vector2(r.position.x + 70.0, base), str(entries[i].name), 20, MenuStyle.BROWN_INK)
		Art.text(canvas, MenuStyle.bold, Vector2(r.end.x - 22.0, base), MenuStyle.thousands(int(entries[i].score)), 20, MenuStyle.BROWN_INK, 2)


func _paint_settings() -> void:
	var y0 := rect.position.y + 110.0
	var labels := ["Volume", "Effets sonores", "Plein écran"]
	for i in 3:
		var r := Rect2(rect.position.x + 40.0, y0 + i * 74.0, rect.size.x - 80.0, 58)
		MenuStyle.list_row(canvas, r, MenuStyle.ROW_COLORS[0])
		Art.text(canvas, MenuStyle.bold, Vector2(r.position.x + 24.0, r.get_center().y + 8.0), labels[i], 21, MenuStyle.BROWN_INK)
	var bar := Rect2(rect.position.x + 372.0, y0 + 20.0, 128, 18)
	canvas.draw_style_box(Art.box(Color("#3a2410"), MenuStyle.WOOD_EDGE, 2, 9), bar)
	if Profile.volume > 0.001:
		canvas.draw_style_box(Art.box(MenuStyle.PILL_GREEN, MenuStyle.PILL_GREEN, 0, 7), Rect2(bar.position + Vector2(2, 2), Vector2((bar.size.x - 4.0) * Profile.volume, bar.size.y - 4.0)))
	Art.text(canvas, MenuStyle.bold, Vector2(rect.end.x - 62.0, y0 + 36.0), "%d %%" % roundi(Profile.volume * 100.0), 18, MenuStyle.BROWN_INK, 2)


func _paint_how() -> void:
	var steps := [
		"Échange deux cases voisines pour aligner 3 objets identiques.",
		"Les objets deviennent des jetons matériaux. 4 ou 5 alignés : points ×2 ou ×3 !",
		"3 jetons recyclables alignés repartent à l'usine, sans CO₂.",
		"Non recyclable : un résidu bloque la colonne et ajoute du CO₂.",
		"Atteins %s points en %d coups, sous %d kg de CO₂." % [MenuStyle.thousands(int(level.get("target_score", 0))), int(level.get("moves", 0)), int(level.get("co2_zones", [5, 8])[1])],
	]
	for i in steps.size():
		var r := Rect2(rect.position.x + 40.0, rect.position.y + 98.0 + i * 68.0, rect.size.x - 80.0, 60)
		MenuStyle.list_row(canvas, r, MenuStyle.ROW_COLORS[0])
		canvas.draw_circle(Vector2(r.position.x + 34.0, r.get_center().y), 18.0, MenuStyle.WOOD_EDGE, true, -1.0, true)
		Art.text(canvas, MenuStyle.bold, Vector2(r.position.x + 34.0, r.get_center().y + 7.0), str(i + 1), 19, Color.WHITE, 1)
		_wrapped(Vector2(r.position.x + 68.0, r.get_center().y - 5.0), steps[i], 17, MenuStyle.BROWN_INK, r.size.x - 90.0, 23.0, r.size.y)
	var pad := Profile.controls == "manette"
	var hint := "Manette : croix directionnelle pour bouger, A pour choisir." if pad else "Clavier : flèches pour bouger, Entrée pour choisir."
	var cx := rect.get_center().x
	Art.text(canvas, MenuStyle.semibold, Vector2(cx, rect.position.y + 478.0), hint, 17, Color.WHITE, 1)
	Art.text(canvas, MenuStyle.semibold, Vector2(cx, rect.position.y + 506.0), "Souris : clique une case, puis sa voisine.", 17, Color.WHITE, 1)


func _wrapped(pos: Vector2, s: String, font_size: int, color: Color, max_w: float, line_h: float, box_h: float) -> void:
	var lines: Array[String] = []
	var current := ""
	for word in s.split(" "):
		var trial := word if current == "" else current + " " + word
		if Art.text_width(MenuStyle.semibold, trial, font_size) > max_w and current != "":
			lines.append(current)
			current = word
		else:
			current = trial
	lines.append(current)
	var top := pos.y - (lines.size() - 1) * line_h * 0.5 + font_size * 0.36
	for i in lines.size():
		Art.text(canvas, MenuStyle.semibold, Vector2(pos.x, top + i * line_h), lines[i], font_size, color)
