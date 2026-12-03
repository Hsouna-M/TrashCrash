extends Node2D
## Hello Pi – scène de validation (pas le jeu).
## Teste : rendu, 42 cases animées (taille de la grille), FPS, clavier / manette, sortie.

const COLS := 6
const ROWS := 7
const CELL := 78
const GAP := 5
const INK := Color("#1E2A33")
const PAPER := Color("#F4F1EA")
const GRID_BG := Color("#E7E2D7")
const YELLOW := Color("#FFC83D")
const COLORS := [
	Color("#7B5CC4"), Color("#3D7DD8"), Color("#6EC3D4"),
	Color("#E0559A"), Color("#B98552"), Color("#B9C3CC"),
]

var fps_label: Label
var input_label: Label
var pads_label: Label
var fps_min := 9999.0
var elapsed := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(PAPER)
	_print_system_info()
	_build_ui()
	_build_grid()
	Input.joy_connection_changed.connect(func(_id, _connected): _refresh_pads())


func _print_system_info() -> void:
	# Visible dans le terminal / log.txt : utile pour diagnostiquer sur le Pi.
	print("HELLO PI | OS=%s | arch=%s | display=%s | renderer=%s | driver=%s | gpu=%s" % [
		OS.get_name(),
		Engine.get_architecture_name(),
		DisplayServer.get_name(),
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(),
		RenderingServer.get_video_adapter_name(),
	])


func _make_label(text: String, size: int, pos: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", INK)
	add_child(l)
	return l


func _build_ui() -> void:
	_make_label("Hello Pi", 48, Vector2(40, 30))
	_make_label("Échap ou Select + Start pour quitter", 20, Vector2(40, 100))
	_make_label("%s · %s · %s" % [
		Engine.get_architecture_name(),
		RenderingServer.get_current_rendering_driver_name(),
		RenderingServer.get_video_adapter_name(),
	], 18, Vector2(40, 650))
	fps_label = _make_label("FPS : –", 30, Vector2(880, 160))
	input_label = _make_label("Dernière entrée : aucune", 22, Vector2(880, 220))
	pads_label = _make_label("", 20, Vector2(880, 270))
	input_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	input_label.size = Vector2(360, 0)
	pads_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	pads_label.size = Vector2(360, 0)
	_refresh_pads()


func _build_grid() -> void:
	var origin := Vector2(360, 90)
	var bg := ColorRect.new()
	bg.color = GRID_BG
	bg.position = origin - Vector2(GAP, GAP)
	bg.size = Vector2(COLS * (CELL + GAP) + GAP, ROWS * (CELL + GAP) + GAP)
	add_child(bg)

	for y in ROWS:
		for x in COLS:
			var i := y * COLS + x
			# Contour encre (3 px) + aplat de couleur : même principe que les icônes.
			var cell := ColorRect.new()
			cell.color = INK
			cell.size = Vector2(CELL, CELL)
			cell.position = origin + Vector2(x * (CELL + GAP), y * (CELL + GAP))
			cell.pivot_offset = cell.size / 2
			var fill := ColorRect.new()
			fill.color = COLORS[i % COLORS.size()]
			fill.position = Vector2(3, 3)
			fill.size = cell.size - Vector2(6, 6)
			cell.add_child(fill)
			add_child(cell)
			_animate(cell, i)


func _animate(cell: Control, i: int) -> void:
	# Décalage pour une vague, puis boucle infinie : échelle + légère rotation.
	await get_tree().create_timer(i * 0.04).timeout
	var t := create_tween().set_loops()
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(cell, "scale", Vector2(1.1, 1.1), 0.4)
	t.parallel().tween_property(cell, "rotation", 0.12, 0.4)
	t.tween_property(cell, "scale", Vector2.ONE, 0.4)
	t.parallel().tween_property(cell, "rotation", 0.0, 0.4)


func _process(delta: float) -> void:
	elapsed += delta
	var fps := Engine.get_frames_per_second()
	if elapsed > 3.0 and fps > 0:   # ignorer le démarrage
		fps_min = min(fps_min, fps)
	fps_label.text = "FPS : %d   (min %s)" % [fps, "–" if fps_min > 9000 else str(int(fps_min))]
	# Trace FPS dans le journal toutes les 2 s (lisible sans voir l'écran, ex. via SSH).
	if int(elapsed / 2.0) != int((elapsed - delta) / 2.0):
		print("FPS t=%ds fps=%d min=%s" % [int(elapsed), fps, "-" if fps_min > 9000 else str(int(fps_min))])


func _refresh_pads() -> void:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		pads_label.text = "Manette : aucune détectée"
	else:
		var names := []
		for id in pads:
			names.append("%d: %s" % [id, Input.get_joy_name(id)])
		pads_label.text = "Manette(s) :\n" + "\n".join(names)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		input_label.text = "Clavier : " + OS.get_keycode_string(event.keycode)
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
	elif event is InputEventJoypadButton and event.pressed:
		input_label.text = "Manette %d : bouton %d" % [event.device, event.button_index]
		if Input.is_joy_button_pressed(event.device, JOY_BUTTON_BACK) \
				and Input.is_joy_button_pressed(event.device, JOY_BUTTON_START):
			get_tree().quit()
	elif event is InputEventJoypadMotion and abs(event.axis_value) > 0.5:
		input_label.text = "Manette %d : axe %d = %.1f" % [event.device, event.axis, event.axis_value]
	elif event is InputEventMouseButton and event.pressed:
		input_label.text = "Souris : bouton %d" % event.button_index
