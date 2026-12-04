class_name MainMenu
extends Control
## Menu principal : fond à rayons, logo, boutons, classement et indications de commandes.

signal new_game
signal continue_game
signal quit_game

const LOGO_RECT := Rect2(101, 22, 426, 283)
const BOARD_RECT := Rect2(795, 77, 424, 502)
const FLOOR_Y := 674.0
const ROW_X := 101.0
const ROW_W := 465.0
const ROW_H := 47.0

var level: Dictionary = {}
var version := "dev"          # build affiché en bas à gauche (fichier VERSION posé par la CI, voir main._read_version)
var btn := {}
var panel: MenuPanel
var backdrop: Control
var board_canvas: Control
var controls_row: Control
var logo: TextureRect
var chip_ok: PillButton
var chip_back: PillButton
var vignette: GradientTexture2D
var ready_for_sound := false
var opener: Control
var logo_tween: Tween


func setup(p_level: Dictionary) -> void:
	level = p_level
	size = Vector2(1280, 720)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_backdrop()
	_build_logo()
	_build_buttons()
	_build_board()
	_build_chips()
	_wire_focus()
	refresh_controls()


func _build_backdrop() -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.5, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.28)])
	vignette = GradientTexture2D.new()
	vignette.gradient = g
	vignette.fill = GradientTexture2D.FILL_RADIAL
	vignette.fill_from = Vector2(0.5, 0.5)
	vignette.fill_to = Vector2(1.0, 0.5)
	vignette.width = 256
	vignette.height = 144
	backdrop = Control.new()
	backdrop.size = size
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.draw.connect(_paint_backdrop)
	add_child(backdrop)


func _paint_backdrop() -> void:
	var c := Vector2(640, 380)
	backdrop.draw_rect(Rect2(Vector2.ZERO, size), Color("#2a4422"))
	var n := 28
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var light := i % 2 == 0
		var inner := Color("#33522b") if light else Color("#2e4a26")
		var outer := Color("#294523") if light else Color("#233d1e")
		backdrop.draw_polygon(
			PackedVector2Array([c, c + Vector2(cos(a0), sin(a0)) * 1100.0, c + Vector2(cos(a1), sin(a1)) * 1100.0]),
			PackedColorArray([inner, outer, outer]))
	backdrop.draw_texture_rect(vignette, Rect2(Vector2.ZERO, size), false)
	backdrop.draw_rect(Rect2(0, FLOOR_Y, 1280, 720 - FLOOR_Y), Color("#211810"))
	backdrop.draw_rect(Rect2(0, FLOOR_Y, 1280, 6), Color("#4b402a"))
	backdrop.draw_rect(Rect2(0, FLOOR_Y + 6, 1280, 4), Color("#3a2d1d"))
	var x := 24.0
	var i := 0
	while x < 1280.0:
		backdrop.draw_line(Vector2(x, FLOOR_Y + 10), Vector2(x, 720), Color("#120b06"), 2.0)
		backdrop.draw_line(Vector2(x + 3.0, FLOOR_Y + 10), Vector2(x + 3.0, 720), Color("#2b2014"), 1.0)
		x += 52.0 + float((i * 7) % 5) * 6.0
		i += 1
	Art.text(backdrop, MenuStyle.bold, Vector2(24, 704), "version " + version, 18, Color(MenuStyle.CREAM, 0.55))


func _build_logo() -> void:
	logo = TextureRect.new()
	logo.texture = load("res://assets/ui/logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_SCALE
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.position = LOGO_RECT.position
	logo.size = LOGO_RECT.size
	logo.pivot_offset = LOGO_RECT.size / 2.0
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)


func _add_button(id: String, text: String, kind: PillButton.Kind, r: Rect2) -> PillButton:
	var b := PillButton.new(text, kind)
	b.position = r.position
	b.size = r.size
	b.pressed.connect(_on_pressed.bind(id))
	b.focus_entered.connect(_on_focus)
	b.mouse_entered.connect(_on_hover.bind(b))
	add_child(b)
	btn[id] = b
	return b


func _build_buttons() -> void:
	var start := _add_button("start", "Nouvelle partie", PillButton.Kind.PRIMARY, Rect2(114, 328, 472, 58))
	start.font_size = 22
	start.text_x = 67.0
	_add_button("cont", "Continuer", PillButton.Kind.NORMAL, Rect2(ROW_X, 392, ROW_W, ROW_H))
	_add_button("board", "Leaderboard", PillButton.Kind.NORMAL, Rect2(ROW_X, 445, ROW_W, ROW_H))
	_add_button("set", "Paramètres", PillButton.Kind.NORMAL, Rect2(ROW_X, 498, 209, ROW_H))
	_add_button("how", "Comment jouer", PillButton.Kind.NORMAL, Rect2(325, 498, 241, ROW_H))
	controls_row = Control.new()
	controls_row.position = Vector2(ROW_X, 552)
	controls_row.size = Vector2(ROW_W, ROW_H)
	controls_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls_row.draw.connect(_paint_controls_row)
	add_child(controls_row)
	_add_button("kb", "Clavier", PillButton.Kind.SEGMENT, Rect2(338, 557, 102, 32)).font_size = 16
	_add_button("pad", "Manette", PillButton.Kind.SEGMENT, Rect2(442, 557, 113, 32)).font_size = 16
	_add_button("quit", "Quitter", PillButton.Kind.DANGER, Rect2(ROW_X, 605, ROW_W, ROW_H))


func _paint_controls_row() -> void:
	var face := Rect2(0, 0, ROW_W, ROW_H - MenuStyle.DEPTH)
	MenuStyle.block(controls_row, face, MenuStyle.DEPTH, MenuStyle.GREEN_TOP, MenuStyle.GREEN_BOTTOM, MenuStyle.GREEN_EDGE)
	Art.text(controls_row, MenuStyle.bold, Vector2(21, face.size.y * 0.5 + 20 * 0.36 + 1.5), "Commandes", 20, MenuStyle.CREAM)
	controls_row.draw_style_box(Art.box(MenuStyle.SEGMENT_BG, MenuStyle.SEGMENT_BG, 0, 10), Rect2(233, 3, 228, 34))


func _build_board() -> void:
	board_canvas = Control.new()
	board_canvas.size = size
	board_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_canvas.draw.connect(_paint_board)
	add_child(board_canvas)


func _paint_board() -> void:
	MenuStyle.wood_panel(board_canvas, BOARD_RECT)
	var cx := BOARD_RECT.get_center().x
	MenuStyle.outlined_text(board_canvas, MenuStyle.bold, Vector2(cx, 135), "Leaderboard", 29, Color.WHITE, MenuStyle.WOOD_EDGE)
	board_canvas.draw_style_box(Art.box(MenuStyle.PILL_GREEN, Color("#17400f"), 2, 15), Rect2(930, 162, 155, 30))
	Art.text(board_canvas, MenuStyle.bold, Vector2(cx, 183), "Meilleurs scores", 16, MenuStyle.PILL_TEXT, 1)
	var entries := Profile.top(6)
	for i in entries.size():
		var r := Rect2(826, 206.0 + i * 57.6, 361, 46)
		MenuStyle.list_row(board_canvas, r, MenuStyle.ROW_PLAYER if entries[i].name == "Toi" else MenuStyle.ROW_COLORS[i])
		var base := r.position.y + 23.0 + 22 * 0.36
		Art.text(board_canvas, MenuStyle.bold, Vector2(846, base), str(i + 1), 22, MenuStyle.BROWN_INK)
		Art.text(board_canvas, MenuStyle.bold, Vector2(880, base), str(entries[i].name), 20, MenuStyle.BROWN_INK)
		Art.text(board_canvas, MenuStyle.bold, Vector2(1171, base), MenuStyle.thousands(int(entries[i].score)), 22, MenuStyle.BROWN_INK, 2)


func _build_chips() -> void:
	chip_back = PillButton.new("", PillButton.Kind.CHIP)
	chip_ok = PillButton.new("", PillButton.Kind.CHIP)
	for c in [chip_ok, chip_back]:
		c.font_size = 17
		add_child(c)
	chip_ok.pressed.connect(_press_focused)
	chip_back.pressed.connect(cancel)


func _wire_focus() -> void:
	_nav("start", "quit", "cont", "start", "start")
	_nav("cont", "start", "board", "cont", "cont")
	_nav("board", "cont", "set", "board", "board")
	_nav("set", "board", "kb", "set", "how")
	_nav("how", "board", "pad", "set", "how")
	_nav("kb", "set", "quit", "kb", "pad")
	_nav("pad", "how", "quit", "kb", "pad")
	_nav("quit", "kb", "start", "quit", "quit")


func _nav(id: String, up: String, down: String, left: String, right: String) -> void:
	var b: Control = btn[id]
	b.focus_neighbor_top = b.get_path_to(btn[up])
	b.focus_neighbor_bottom = b.get_path_to(btn[down])
	b.focus_neighbor_left = b.get_path_to(btn[left])
	b.focus_neighbor_right = b.get_path_to(btn[right])


func refresh_controls() -> void:
	var pad := Profile.controls == "manette"
	btn["kb"].selected = not pad
	btn["pad"].selected = pad
	btn["kb"].queue_redraw()
	btn["pad"].queue_redraw()
	chip_ok.label = "OK" if pad else "Entrée"
	chip_ok.extra = "Sélectionner"
	chip_back.label = "Retour" if pad else "Échap"
	chip_back.extra = "Annuler"
	chip_back.size = Vector2(chip_back.chip_width(), 40)
	chip_ok.size = Vector2(chip_ok.chip_width(), 40)
	chip_back.position = Vector2(1221.0 - chip_back.size.x, 658)
	chip_ok.position = Vector2(chip_back.position.x - 24.0 - chip_ok.size.x, 658)
	chip_ok.queue_redraw()
	chip_back.queue_redraw()
	if panel != null:
		panel.canvas.queue_redraw()


func open(intro := false) -> void:
	ready_for_sound = false
	visible = true
	modulate.a = 0.0
	board_canvas.queue_redraw()
	refresh_controls()
	btn["start"].grab_focus()
	var t := create_tween()
	t.tween_property(self, "modulate:a", 1.0, 0.25)
	if logo_tween != null:
		logo_tween.kill()
	logo.scale = Vector2(0.88, 0.88) if intro else Vector2.ONE
	logo.position = LOGO_RECT.position
	logo_tween = create_tween()
	if intro:
		logo_tween.tween_property(logo, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	logo_tween.tween_property(logo, "position:y", LOGO_RECT.position.y + 4.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	logo_tween.tween_property(logo, "position:y", LOGO_RECT.position.y - 2.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	logo_tween.set_loops()
	if intro:
		Sfx.play("menu_intro")
	await get_tree().process_frame
	ready_for_sound = true


func close() -> void:
	if panel != null:
		panel.queue_free()
		panel = null
	if logo_tween != null:
		logo_tween.kill()
	visible = false
	ready_for_sound = false


func cancel() -> void:
	if panel != null:
		panel.close()
	else:
		btn["quit"].grab_focus()
		Sfx.play("ui_back")


func _press_focused() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f is BaseButton:
		(f as BaseButton).pressed.emit()
	else:
		(btn["start"] as BaseButton).pressed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		cancel()
		get_viewport().set_input_as_handled()


func _on_hover(b: Control) -> void:
	if panel == null and visible:
		b.grab_focus()


func _on_focus() -> void:
	if ready_for_sound:
		Sfx.play("ui_move")


func _on_pressed(id: String) -> void:
	match id:
		"start":
			Sfx.play("ui_start")
			new_game.emit()
		"cont":
			Sfx.play("ui_start")
			continue_game.emit()
		"board":
			_open_panel("board", btn[id])
		"set":
			_open_panel("settings", btn[id])
		"how":
			_open_panel("how", btn[id])
		"kb":
			_set_controls("clavier")
		"pad":
			_set_controls("manette")
		"quit":
			Sfx.play("ui_quit")
			quit_game.emit()


func _set_controls(mode: String) -> void:
	Sfx.play("ui_toggle")
	Profile.controls = mode
	Profile.save_settings()
	refresh_controls()


func _open_panel(kind: String, from: Control) -> void:
	if panel != null:
		return
	Sfx.play("ui_open")
	opener = from
	panel = MenuPanel.new()
	panel.setup(kind, level)
	panel.tree_exited.connect(_on_panel_gone)
	panel.changed.connect(refresh_controls)
	add_child(panel)
	move_child(chip_ok, -1)
	move_child(chip_back, -1)


func _on_panel_gone() -> void:
	panel = null
	if opener != null and is_inside_tree() and visible:
		opener.grab_focus()
	board_canvas.queue_redraw()
