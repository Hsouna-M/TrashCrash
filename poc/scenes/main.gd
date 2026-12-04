extends Node2D
## Orchestration : entrées → Board (logique) → animations des événements.
## Écran de référence 1280 × 720 : jauge à gauche, grille au centre, fiche à droite.

const CELL := 78.0
const STEP := 83.0                       # case + 5 px d'espace
const ORIGIN := Vector2(200, 104)        # coin haut-gauche de la case (0, 0)
const FACTORY_POS := Vector2(664, 52)
const DIRS := {"ui_left": Vector2i.LEFT, "ui_right": Vector2i.RIGHT, "ui_up": Vector2i.UP, "ui_down": Vector2i.DOWN}

var content: Dictionary
var level: Dictionary
var board := Board.new()
var tiles := {}                          # Vector2i -> Tile
var phase := "title"                     # title | play | end
var busy := false
var cursor := Vector2i(0, 6)
var cursor_visible := false
var selected := Vector2i(-1, -1)
var seen := {}
var locks := {}                          # colonne -> nombre de résidus
var shown_moves := 0
var shown_score := 0

var world: Node2D
var grid_bg: Painter
var tile_layer: Node2D
var cursor_node: Painter
var factory: Painter
var gauge: Gauge
var hud: Painter
var card: Card
var fx: Node2D
var screens: Screens
var menu: MainMenu
var persist := true
var _fps_timer := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Art.PAPER)
	Art.setup()
	MenuStyle.setup()
	Profile.load_all()
	content = JSON.parse_string(FileAccess.get_file_as_string("res://data/cuisine.json"))
	level = content.level
	_build()
	menu.version = _read_version()
	_show_menu(true)
	var args := OS.get_cmdline_user_args()
	if "--autoshot" in args:
		persist = false
		_autoshot(args[args.find("--autoshot") + 1] if args.size() > args.find("--autoshot") + 1 else "user://")
	print("MATIERE | version=%s | arch=%s | driver=%s | gpu=%s" % [menu.version, Engine.get_architecture_name(),
			RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_name()])


## Version du build : fichier VERSION posé à côté de l'exécutable par la CI (« 3f2a1c9 2026-12-05 »).
## Absent (éditeur, export manuel) → « dev ».
func _read_version() -> String:
	var path := OS.get_executable_path().get_base_dir().path_join("VERSION")
	if not FileAccess.file_exists(path):
		return "dev"
	var parts := FileAccess.get_file_as_string(path).strip_edges().split(" ", false)
	if parts.is_empty():
		return "dev"
	return " · ".join(parts)


func _build() -> void:
	world = Node2D.new()
	add_child(world)
	grid_bg = Painter.new(_paint_grid)
	world.add_child(grid_bg)
	tile_layer = Node2D.new()
	world.add_child(tile_layer)
	cursor_node = Painter.new(_paint_cursor)
	world.add_child(cursor_node)
	factory = Painter.new(_paint_factory)
	factory.position = FACTORY_POS
	world.add_child(factory)
	gauge = Gauge.new()
	gauge.position = Vector2(64, 136)
	gauge.max_kg = float(level.co2_max)
	gauge.zones = level.co2_zones
	world.add_child(gauge)
	hud = Painter.new(_paint_hud)
	world.add_child(hud)
	card = Card.new()
	card.base_x = 740
	card.position = Vector2(740, 96)
	card.materials = content.materials
	world.add_child(card)
	fx = Node2D.new()
	world.add_child(fx)
	screens = Screens.new()
	screens.materials = content.materials
	add_child(screens)
	add_child(Sfx.new())
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	menu = MainMenu.new()
	menu.setup(level)
	menu.new_game.connect(_on_new_game)
	menu.continue_game.connect(_on_continue)
	menu.quit_game.connect(_on_quit)
	layer.add_child(menu)


func _process(delta: float) -> void:
	# Trace FPS dans le journal (lisible via SSH sur le Pi).
	_fps_timer += delta
	if _fps_timer >= 5.0:
		_fps_timer = 0.0
		print("FPS %d" % Engine.get_frames_per_second())


# --- Partie ------------------------------------------------------------------

func start_game() -> void:
	board.setup(content)
	for t in tiles.values():
		t.queue_free()
	tiles.clear()
	locks.clear()
	seen.clear()
	selected = Vector2i(-1, -1)
	cursor = Vector2i(2, board.h - 1)
	shown_moves = board.moves
	shown_score = 0
	gauge.value = 0.0
	card.clear()
	for y in board.h:
		for x in board.w:
			var p := Vector2i(x, y)
			if board.k(p) == Board.OBJ:
				var t := Tile.new()
				t.set_object(board.key(p))
				t.position = cell_pos(p) - Vector2(0, 30)
				t.modulate.a = 0.0
				tile_layer.add_child(t)
				tiles[p] = t
				# Petite entrée en cascade.
				var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(t, "position", cell_pos(p), 0.3).set_delay(0.02 * (x + (board.h - y) * 2))
				tw.tween_property(t, "modulate:a", 1.0, 0.2).set_delay(0.02 * (x + (board.h - y) * 2))
	screens.hide_all()
	menu.close()
	phase = "play"
	_redraw_all()


func _show_menu(intro := false) -> void:
	phase = "title"
	cursor_visible = false
	cursor_node.queue_redraw()
	screens.hide_all()
	menu.open(intro)


func _on_new_game() -> void:
	Profile.clear_game()
	await _fade_menu()
	start_game()


func _on_continue() -> void:
	await _fade_menu()
	resume_game()


func _on_quit() -> void:
	await get_tree().create_timer(0.4).timeout
	get_tree().quit()


func _fade_menu() -> void:
	var t := create_tween()
	t.tween_property(menu, "modulate:a", 0.0, 0.2)
	await t.finished


func resume_game() -> void:
	var data := Profile.load_game()
	if data.is_empty() or not board.restore(content, data):
		start_game()
		return
	for t in tiles.values():
		t.queue_free()
	tiles.clear()
	locks.clear()
	seen.clear()
	for m in data.get("seen", []):
		seen[str(m)] = true
	selected = Vector2i(-1, -1)
	cursor = Vector2i(2, board.h - 1)
	shown_moves = board.moves
	shown_score = board.score
	for y in board.h:
		for x in board.w:
			var p := Vector2i(x, y)
			var t := Tile.new()
			match board.k(p):
				Board.OBJ:
					t.set_object(board.key(p))
				Board.TOK:
					t.set_token(board.key(p), content.materials[board.key(p)])
				Board.RES:
					t.set_residue()
					locks[x] = locks.get(x, 0) + 1
				_:
					t.free()
					continue
			t.position = cell_pos(p)
			tile_layer.add_child(t)
			tiles[p] = t
	gauge.value = board.co2
	card.clear()
	screens.hide_all()
	menu.close()
	phase = "play"
	_redraw_all()


func _save_progress() -> void:
	if persist and board.state == "playing":
		var data := board.snapshot()
		data["seen"] = seen.keys()
		Profile.save_game(data)


func _end_game() -> void:
	phase = "end"
	if persist:
		Profile.clear_game()
		Profile.add_score("Toi", board.score)
	var titles := {"won": "Objectif atteint !", "lost_co2": "Zone rouge : trop de CO₂ !",
			"lost_moves": "Score non atteint"}
	var won := board.state == "won"
	var sources := []
	for m in board.co2_log:
		sources.append({"mat": m, "count": board.co2_log[m].count, "kg": board.co2_log[m].kg})
	screens.show_end({
		"title": titles.get(board.state, "Partie terminée"),
		"subtitle": "Score %d / %d · %d coups restants" % [board.score, board.target, board.moves],
		"stars": board.stars() if won else 0,
		"co2": board.co2, "co2_max": float(level.co2_max), "zones": level.co2_zones,
		"star_limits": level.stars,
		"sources": sources,
		"discovered": seen.keys(),
		"fact": level.fact,
		"button": "Rejouer" if won else "Réessayer",
	})


# --- Entrées -----------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed \
			and Input.is_joy_button_pressed(event.device, JOY_BUTTON_BACK) \
			and Input.is_joy_button_pressed(event.device, JOY_BUTTON_START):
		get_tree().quit()
		return
	if phase == "title":
		return
	if phase != "play":
		var click: bool = event is InputEventMouseButton and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT and screens.button.has_point(get_global_mouse_position())
		if event.is_action_pressed("ui_accept") or click:
			start_game()
		elif event.is_action_pressed("ui_cancel"):
			_show_menu()
		return
	if busy:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		cursor_visible = false
		var p := cell_at(get_global_mouse_position())
		if board.inside(p):
			_pick(p)
		cursor_node.queue_redraw()
		return
	for action in DIRS:
		if event.is_action_pressed(action):
			cursor_visible = true
			if selected.x >= 0:
				_try_swap(selected, selected + DIRS[action])
			else:
				var c: Vector2i = cursor + DIRS[action]
				if board.inside(c):
					cursor = c
			cursor_node.queue_redraw()
			return
	if event.is_action_pressed("ui_accept"):
		cursor_visible = true
		_pick(cursor)
		cursor_node.queue_redraw()
	elif event.is_action_pressed("ui_cancel"):
		# Échap / B : annule la sélection ; sans sélection, retour à l'écran titre.
		if selected.x >= 0:
			_deselect()
		else:
			_show_menu()


func _pick(p: Vector2i) -> void:
	cursor = p
	if selected.x < 0:
		if board.swappable(p):
			selected = p
			tiles[p].highlight = true
	elif p == selected:
		_deselect()
	elif abs(p.x - selected.x) + abs(p.y - selected.y) == 1:
		_try_swap(selected, p)
	else:
		_deselect()
		_pick(p)


func _deselect() -> void:
	if selected.x >= 0 and tiles.has(selected):
		tiles[selected].highlight = false
	selected = Vector2i(-1, -1)


func _try_swap(a: Vector2i, b: Vector2i) -> void:
	_deselect()
	busy = true
	var events := board.swap(a, b)
	for e in events:
		await _play(e)
	if board.inside(b):
		cursor = b
	busy = false
	cursor_node.queue_redraw()
	_save_progress()
	if board.state != "playing":
		await get_tree().create_timer(0.5).timeout
		_end_game()


# --- Animations : chaque animation explique une règle ------------------------

func _play(e: Dictionary) -> void:
	match e.type:
		"rejected": await _anim_rejected(e)
		"swapped": await _anim_swapped(e)
		"slid": await _anim_slid(e)
		"token_created": await _anim_token(e)
		"recycled": await _anim_recycled(e)
		"partially_recycled": await _anim_partial(e)
		"residue_created": await _anim_residue(e)
		"residue_broken": await _anim_broken(e)
		"fell": await _anim_fell(e)
		"refilled": await _anim_refill(e)
		"scored": _anim_scored(e)
		"shuffled": await _anim_shuffled(e)


func _anim_rejected(e: Dictionary) -> void:
	var pa := cell_pos(e.a)
	var pb := cell_pos(e.b)
	var t := create_tween().set_parallel(true)
	var any := false
	for pair in [[e.a, pa, pb], [e.b, pb, pa]]:
		if tiles.has(pair[0]):
			any = true
			var tile: Tile = tiles[pair[0]]
			t.tween_property(tile, "position", pair[1].lerp(pair[2], 0.25), 0.08)
			t.chain().tween_property(tile, "position", pair[1], 0.12).set_trans(Tween.TRANS_BACK)
	if any:
		await t.finished
	else:
		t.kill()


func _anim_swapped(e: Dictionary) -> void:
	var ta: Tile = tiles[e.a]
	var tb: Tile = tiles[e.b]
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(ta, "position", cell_pos(e.b), 0.15)
	t.tween_property(tb, "position", cell_pos(e.a), 0.15)
	await t.finished
	tiles[e.a] = tb
	tiles[e.b] = ta
	shown_moves = e.moves
	hud.queue_redraw()


func _anim_slid(e: Dictionary) -> void:
	var tile: Tile = tiles[e.from]
	tiles.erase(e.from)
	tiles[e.to] = tile
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(tile, "position", cell_pos(e.to), 0.15)
	await t.finished
	shown_moves = e.moves
	hud.queue_redraw()


func _pulse(cells: Array) -> void:
	# Alignement trouvé : cadre jaune, les cases grossissent à 110 % puis reviennent.
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	for c in cells:
		var tile: Tile = tiles[c]
		tile.highlight = true
		tile.z_index = 2
		t.tween_property(tile, "scale", Vector2(1.1, 1.1), 0.1)
	t.chain()
	for c in cells:
		t.tween_property(tiles[c], "scale", Vector2.ONE, 0.1)
	await t.finished


func _merge_into(cells: Array, center: Vector2i) -> void:
	# Décomposition : les objets latéraux glissent vers la case du milieu.
	var cp := cell_pos(center)
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for c in cells:
		if c != center:
			t.tween_property(tiles[c], "position", cp, 0.22)
			t.tween_property(tiles[c], "modulate:a", 0.0, 0.22)
			t.tween_property(tiles[c], "scale", Vector2(0.6, 0.6), 0.22)
	t.tween_property(tiles[center], "scale", Vector2(0.85, 0.85), 0.22)
	await t.finished
	for c in cells:
		if c != center:
			tiles[c].queue_free()
			tiles.erase(c)
	_spark(cp)


func _anim_token(e: Dictionary) -> void:
	await _pulse(e.cells)
	await _merge_into(e.cells, e.center)
	var ct: Tile = tiles[e.center]
	ct.highlight = false
	ct.z_index = 0
	ct.set_token(e.material, content.materials[e.material])
	ct.scale = Vector2(0.2, 0.2)
	var t := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(ct, "scale", Vector2.ONE, 0.25)
	var is_new := not seen.has(e.material)
	seen[e.material] = true
	card.show_material(e.material, content.materials[e.material], content.objects[e.object].plural, is_new)
	await t.finished


func _fly_to_factory(cells: Array) -> void:
	# Départ à l'usine : les jetons s'envolent en arc, la case garde un pointillé.
	var t := create_tween().set_parallel(true)
	var flying := []
	var i := 0
	for c in cells:
		var tile: Tile = tiles[c]
		tiles.erase(c)
		flying.append(tile)
		tile.highlight = false
		tile.z_index = 10
		var p0 := tile.position
		var p1 := (p0 + FACTORY_POS) / 2 + Vector2(0, -140)
		t.tween_method(func(k: float): tile.position = _bez(p0, p1, FACTORY_POS, k), 0.0, 1.0, 0.5) \
				.set_delay(i * 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(tile, "scale", Vector2(0.35, 0.35), 0.5).set_delay(i * 0.06)
		i += 1
	await t.finished
	for tile in flying:
		tile.queue_free()
	var b := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	factory.scale = Vector2(1.25, 1.25)
	b.tween_property(factory, "scale", Vector2.ONE, 0.25)


func _anim_recycled(e: Dictionary) -> void:
	await _pulse(e.cells)
	await _fly_to_factory(e.cells)


func _anim_partial(e: Dictionary) -> void:
	await _pulse(e.cells)
	var from := cell_pos(e.cells[e.cells.size() / 2])
	await _fly_to_factory(e.cells)
	await _cloud(from, e.kg)
	await _set_co2(e.co2)


func _anim_residue(e: Dictionary) -> void:
	await _pulse(e.cells)
	await _merge_into(e.cells, e.center)
	var cp := cell_pos(e.center)
	var ct: Tile = tiles[e.center]
	ct.set_residue()
	ct.scale = Vector2.ONE
	ct.z_index = 5
	ct.position = cp + Vector2(0, -70)
	var t := create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_property(ct, "position", cp, 0.3)
	await t.finished
	ct.z_index = 0
	locks[e.center.x] = locks.get(e.center.x, 0) + 1
	grid_bg.queue_redraw()
	_shake(world, 4.0)
	# Le nuage de CO₂ vers la jauge : l'animation la plus importante du jeu.
	await _cloud(cp, e.kg)
	await _set_co2(e.co2)


func _anim_broken(e: Dictionary) -> void:
	var tile: Tile = tiles[e.pos]
	tiles.erase(e.pos)
	tile.cracked = true
	tile.z_index = 6
	await _shake(tile, 3.0)
	var cp := tile.position
	var t := create_tween().set_parallel(true)
	t.tween_property(tile, "scale", Vector2(1.25, 1.25), 0.15)
	t.tween_property(tile, "modulate:a", 0.0, 0.15)
	for i in 4:
		var shard := Painter.new(_paint_shard)
		shard.position = cp + Vector2(randf_range(-20, 20), randf_range(-20, 20))
		shard.rotation = randf() * TAU
		fx.add_child(shard)
		var p0 := shard.position
		var p1 := (p0 + FACTORY_POS) / 2 + Vector2(randf_range(-60, 60), -120)
		t.tween_method(func(k: float): shard.position = _bez(p0, p1, FACTORY_POS, k), 0.0, 1.0, 0.45).set_delay(0.05 * i)
		t.tween_property(shard, "rotation", shard.rotation + 4.0, 0.45).set_delay(0.05 * i)
		t.tween_callback(shard.queue_free).set_delay(0.45 + 0.05 * i)
	await t.finished
	tile.queue_free()
	locks[e.pos.x] = max(0, locks.get(e.pos.x, 1) - 1)
	grid_bg.queue_redraw()


func _anim_fell(e: Dictionary) -> void:
	var moving := []
	for m in e.moves:
		moving.append([tiles[m.from], m.from, m.to])
		tiles.erase(m.from)
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for mv in moving:
		tiles[mv[2]] = mv[0]
		t.tween_property(mv[0], "position", cell_pos(mv[2]), 0.1 + 0.04 * (mv[2].y - mv[1].y))
	await t.finished


func _anim_refill(e: Dictionary) -> void:
	# De nouveaux objets tombent du haut de la grille.
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for c in e.cells:
		var tile := Tile.new()
		tile.set_object(c.object)
		var dest := cell_pos(c.pos)
		tile.position = dest - Vector2(0, c.drop * STEP)
		tile.modulate.a = 0.0
		tile_layer.add_child(tile)
		tiles[c.pos] = tile
		var d: float = 0.12 + 0.04 * c.drop
		t.tween_property(tile, "position", dest, d)
		t.tween_property(tile, "modulate:a", 1.0, d * 0.5)
	await t.finished


func _anim_scored(e: Dictionary) -> void:
	var label := Painter.new(_paint_float_text)
	label.text = "+%d" % e.points
	if int(e.get("size", 3)) >= 4:
		label.text += "  %d alignés !" % int(e.size)     # bonus de longueur
	if e.chain > 1:
		label.text += " ×%d" % e.chain                    # réaction en chaîne
	label.color = Art.YELLOW
	label.position = cell_pos(e.at)
	label.z_index = 20
	fx.add_child(label)
	var lt := create_tween().set_parallel(true)
	lt.tween_property(label, "position:y", label.position.y - 46, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	lt.tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.45)
	lt.chain().tween_callback(label.queue_free)
	var st := create_tween()
	st.tween_method(_set_shown_score, shown_score, int(e.score), 0.35)


func _set_shown_score(v: int) -> void:
	shown_score = v
	hud.queue_redraw()


func _anim_shuffled(_e: Dictionary) -> void:
	# Plus aucun coup possible : la grille se mélange.
	var t := create_tween().set_parallel(true)
	for tile in tiles.values():
		t.tween_property(tile, "scale", Vector2(0.3, 0.3), 0.2)
		t.tween_property(tile, "modulate:a", 0.0, 0.2)
	await t.finished
	for p in tiles.keys():
		if tiles[p].kind != Board.RES:
			tiles[p].queue_free()
			tiles.erase(p)
		else:
			tiles[p].scale = Vector2.ONE
			tiles[p].modulate.a = 1.0
	t = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for y in board.h:
		for x in board.w:
			var p := Vector2i(x, y)
			if not board.swappable(p):
				continue
			var tile := Tile.new()
			if board.k(p) == Board.OBJ:
				tile.set_object(board.key(p))
			else:
				tile.set_token(board.key(p), content.materials[board.key(p)])
			tile.position = cell_pos(p)
			tile.scale = Vector2(0.3, 0.3)
			tile_layer.add_child(tile)
			tiles[p] = tile
			t.tween_property(tile, "scale", Vector2.ONE, 0.25)
	await t.finished


func _cloud(from: Vector2, kg: float) -> void:
	var c := Painter.new(_paint_cloud)
	c.position = from
	c.scale = Vector2(1.3, 1.3)
	fx.add_child(c)
	var label := Painter.new(_paint_float_text)
	label.text = "+" + Art.kg(kg)
	label.position = from + Vector2(0, -50)
	fx.add_child(label)
	var lt := create_tween().set_parallel(true)
	lt.tween_property(label, "position:y", label.position.y - 40, 0.8)
	lt.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.3)
	lt.chain().tween_callback(label.queue_free)
	var target := gauge.top_point()
	var p1 := (from + target) / 2 + Vector2(0, -120)
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(k: float): c.position = _bez(from, p1, target, k), 0.0, 1.0, 0.5)
	t.tween_property(c, "scale", Vector2(0.7, 0.7), 0.5)
	await t.finished
	c.queue_free()


func _set_co2(v: float) -> void:
	var z0 := Art.co2_zone(gauge.value, gauge.zones)
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(gauge, "value", v, 0.35)
	await t.finished
	if Art.co2_zone(v, gauge.zones) != z0:
		await _shake(gauge, 5.0)   # Changement de zone : attention.


func _shake(node: Node2D, amp: float) -> void:
	var base := node.position
	var t := create_tween()
	for o in [amp, -amp, amp * 0.6, -amp * 0.4, 0.0]:
		t.tween_property(node, "position", base + Vector2(o, 0), 0.04)
	await t.finished


func _spark(p: Vector2) -> void:
	var s := Painter.new(_paint_spark)
	s.position = p
	fx.add_child(s)
	var t := create_tween().set_parallel(true)
	t.tween_property(s, "scale", Vector2(1.6, 1.6), 0.25)
	t.tween_property(s, "modulate:a", 0.0, 0.25)
	t.chain().tween_callback(s.queue_free)


# --- Dessin --------------------------------------------------------------------

func cell_pos(p: Vector2i) -> Vector2:
	return ORIGIN + Vector2(p.x * STEP + CELL / 2, p.y * STEP + CELL / 2)


func cell_at(pos: Vector2) -> Vector2i:
	var rel := pos - ORIGIN
	if rel.x < 0 or rel.y < 0:
		return Vector2i(-1, -1)
	var p := Vector2i(int(rel.x / STEP), int(rel.y / STEP))
	if fmod(rel.x, STEP) > CELL or fmod(rel.y, STEP) > CELL:
		return Vector2i(-1, -1)
	return p


func _bez(a: Vector2, b: Vector2, c: Vector2, k: float) -> Vector2:
	return a.lerp(b, k).lerp(b.lerp(c, k), k)


func _redraw_all() -> void:
	grid_bg.queue_redraw()
	hud.queue_redraw()
	cursor_node.queue_redraw()
	gauge.queue_redraw()


func _paint_grid(ci: Painter) -> void:
	var r := Rect2(ORIGIN - Vector2(8, 8), Vector2(6 * STEP - 5 + 16, 7 * STEP - 5 + 16))
	ci.draw_style_box(Art.box(Art.GRID, Art.GRID, 0, 18), r)
	for y in 7:
		for x in 6:
			var c := cell_pos(Vector2i(x, y))
			var q := Rect2(c - Vector2(36, 36), Vector2(72, 72))
			for side in [[q.position, Vector2(q.end.x, q.position.y)], [Vector2(q.end.x, q.position.y), q.end],
					[q.end, Vector2(q.position.x, q.end.y)], [Vector2(q.position.x, q.end.y), q.position]]:
				ci.draw_dashed_line(side[0], side[1], Art.CELL_EMPTY, 2.0, 6.0)
	# Cadenas sous chaque colonne bloquée par un résidu.
	for col in locks:
		if locks[col] > 0:
			var p := Vector2(cell_pos(Vector2i(col, 0)).x, r.end.y + 15)
			ci.draw_arc(p + Vector2(0, -2), 6, PI, TAU, 12, Art.INK, 3.0, true)
			ci.draw_style_box(Art.box(Art.INK, Art.INK, 0, 3), Rect2(p + Vector2(-9, -2), Vector2(18, 13)))


func _paint_cursor(ci: Painter) -> void:
	if not cursor_visible or phase != "play":
		return
	var c := cell_pos(cursor)
	var h := 45.0
	var l := 16.0
	for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var corner: Vector2 = c + s * h
		var pts := PackedVector2Array([corner - Vector2(0, s.y * l), corner, corner - Vector2(s.x * l, 0)])
		ci.draw_polyline(pts, Art.INK, 9.0, true)
		ci.draw_polyline(pts, Art.YELLOW, 5.0, true)


func _paint_hud(ci: Painter) -> void:
	Art.pill(ci, Rect2(200, 30, 250, 48), Art.SURFACE, "Niveau %d · %s" % [int(level.number), level.name], Art.title_font, 22)
	# Compteur de coups : passe en jaune signal à 3 coups (pas en rouge, réservé au CO₂).
	var warn := phase == "play" and shown_moves <= 3
	var r := Rect2(466, 26, 160, 56)
	ci.draw_style_box(Art.box(Art.YELLOW if warn else Art.SURFACE, Art.INK, 3, 28), r)
	var n := str(shown_moves)
	var nw := Art.text_width(Art.title_font, n, 36)
	var total := nw + 8 + Art.text_width(Art.text_font, "coups", 20)
	var x0 := r.get_center().x - total / 2
	Art.text(ci, Art.title_font, Vector2(x0, r.get_center().y + 13), n, 36, Art.INK)
	Art.text(ci, Art.text_font, Vector2(x0 + nw + 8, r.get_center().y + 8), "coups", 20, Art.INK)


	# Score et objectif (barre de progression en jaune signal, jamais en vert).
	var sr := Rect2(740, 26, 500, 56)
	ci.draw_style_box(Art.box(Art.SURFACE, Art.INK, 3, 28), sr)
	Art.text(ci, Art.text_font, Vector2(sr.position.x + 26, sr.get_center().y + 8), "Score", 20, Art.INK_SOFT)
	Art.text(ci, Art.title_font, Vector2(sr.position.x + 92, sr.get_center().y + 13), str(shown_score), 36, Art.INK)
	var goal := "/ %d" % board.target
	Art.text(ci, Art.text_font, Vector2(sr.position.x + 92 + Art.text_width(Art.title_font, str(shown_score), 36) + 8, sr.get_center().y + 8), goal, 20, Art.INK_SOFT)
	var bar := Rect2(sr.position.x + 280, sr.get_center().y - 9, 192, 18)
	ci.draw_style_box(Art.box(Art.GRID, Art.GRID, 0, 9), bar)
	var ratio: float = clamp(float(shown_score) / max(1, board.target), 0.0, 1.0)
	if ratio > 0.02:
		ci.draw_style_box(Art.box(Art.YELLOW, Art.YELLOW, 0, 9), Rect2(bar.position, Vector2(max(18.0, bar.size.x * ratio), bar.size.y)))
	ci.draw_style_box(Art.box(Color(0, 0, 0, 0), Art.INK, 2, 9), bar.grow(1))


func _paint_factory(ci: Painter) -> void:
	ci.draw_texture_rect(Art.tex["usine"], Rect2(-30, -30, 60, 60), false)


func _paint_cloud(ci: Painter) -> void:
	for s in [[Vector2(-12, 3), 11.0], [Vector2(3, -5), 14.0], [Vector2(15, 4), 9.0]]:
		ci.draw_circle(s[0], s[1], Art.SMOKE, true, -1.0, true)
	for s in [[Vector2(-12, 3), 11.0], [Vector2(3, -5), 14.0], [Vector2(15, 4), 9.0]]:
		ci.draw_arc(s[0], s[1], 0, TAU, 20, Art.INK, 2.5, true)


func _paint_float_text(ci: Painter) -> void:
	var w := Art.text_width(Art.bold_font, ci.text, 22) + 24
	Art.pill(ci, Rect2(-w / 2, -18, w, 36), ci.color, ci.text, Art.bold_font, 22, 2)


func _paint_shard(ci: Painter) -> void:
	var pts := PackedVector2Array([Vector2(-9, -6), Vector2(8, -9), Vector2(10, 7), Vector2(-6, 9)])
	ci.draw_colored_polygon(pts, Art.RES_BODY)
	pts.append(pts[0])
	ci.draw_polyline(pts, Art.INK, 2.0, true)


func _paint_spark(ci: Painter) -> void:
	for i in 8:
		var a := i * TAU / 8
		var d := Vector2(cos(a), sin(a))
		ci.draw_line(d * 30, d * 44, Art.YELLOW, 4.0, true)


# --- Mode développeur : joue tout seul et prend des captures -------------------
# godot --path . -- --autoshot /chemin/dossier

func _autoshot(dir: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await _shot(dir, "1-titre")
	start_game()
	await get_tree().create_timer(1.2).timeout
	await _shot(dir, "2-debut")
	for i in 40:
		var moves := board.valid_moves()
		if moves.is_empty():
			for y in board.h:
				for x in board.w:
					var a := Vector2i(x, y)
					for d in [Vector2i.LEFT, Vector2i.RIGHT]:
						if board.swappable(a) and board.inside(a + d) and board.k(a + d) == Board.EMPTY:
							moves.append([a, a + d])
		if moves.is_empty() or board.state != "playing":
			break
		# Priorité aux jetons pour montrer recyclage et résidus.
		var pick: Array = moves.pick_random()
		for m in moves:
			if board.k(m[0]) == Board.TOK or board.k(m[1]) == Board.TOK:
				pick = m
				break
		await _try_swap(pick[0], pick[1])
		if i == 6:
			await _shot(dir, "3-partie")
	await _shot(dir, "4-milieu")
	# Montre un résidu, son nuage et son cadenas (aperçu visuel uniquement).
	for p in tiles:
		if tiles[p].kind == Board.TOK:
			await _anim_residue({"cells": [p], "center": p, "kg": 2.8, "co2": 2.8})
			break
	await _shot(dir, "4b-residu")
	if phase != "end":
		_end_game()
	await get_tree().create_timer(0.8).timeout
	await _shot(dir, "5-fin")
	print("AUTOSHOT state=%s co2=%.1f moves=%d" % [board.state, board.co2, board.moves])
	get_tree().quit()


func _shot(dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))
