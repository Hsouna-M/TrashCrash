extends SceneTree
## Vérifie le menu : chaque bouton, le clavier, les sons et la reprise de partie.
## Lancer : godot --path poc -s tests/menu_check.gd -- /tmp/menu_check

var main: Node
var menu: MainMenu
var out_dir := "/tmp/menu_check"
var failures := 0
var quit_requested := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run()


func check(ok: bool, name: String) -> void:
	if not ok:
		failures += 1
	print("%s  %s" % ["OK  " if ok else "FAIL", name])


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out_dir.path_join(name + ".png"))


func wait(sec: float) -> void:
	await create_timer(sec).timeout


func click(c: Control) -> void:
	var pos := c.get_global_rect().get_center()
	var m := InputEventMouseMotion.new()
	m.position = pos
	m.global_position = pos
	root.push_input(m)
	await process_frame
	for pressed in [true, false]:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = pressed
		b.position = pos
		b.global_position = pos
		b.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		root.push_input(b)
		await process_frame
	await process_frame


func key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		root.push_input(e)
		await process_frame
	await process_frame


func focus_id() -> String:
	var f := root.gui_get_focus_owner()
	for k in menu.btn:
		if menu.btn[k] == f:
			return k
	return "?"


func _run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.SAVE_PATH))
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await wait(1.4)
	menu = main.menu
	await shot("menu")
	check(menu.visible and main.phase == "title", "le menu s'affiche avant la partie")
	check(Sfx.instance.played.has("menu_intro"), "son d'intro joué")
	var expected := ["start", "cont", "board", "set", "how", "kb", "pad", "quit"]
	for id in expected:
		var b: PillButton = menu.btn[id]
		check(b.is_visible_in_tree() and b.size.x > 50 and not b.disabled, "bouton %s visible et actif" % id)
	check(focus_id() == "start", "Nouvelle partie a le focus au départ")

	await click(menu.btn["kb"])
	check(Profile.controls == "clavier" and menu.chip_ok.label == "Entrée" and menu.chip_back.label == "Échap", "Commandes : Clavier")
	await shot("menu_clavier")
	await click(menu.btn["pad"])
	check(Profile.controls == "manette" and menu.chip_ok.label == "OK" and menu.chip_back.label == "Retour", "Commandes : Manette")

	await click(menu.btn["how"])
	await wait(0.2)
	check(menu.panel != null and menu.panel.kind == "how", "Comment jouer ouvre la fenêtre")
	await shot("panel_how")
	await click(menu.panel.back)
	await wait(0.2)
	check(menu.panel == null, "Retour ferme la fenêtre")

	await click(menu.btn["set"])
	await wait(0.2)
	check(menu.panel != null and menu.panel.kind == "settings", "Paramètres ouvre la fenêtre")
	var v0 := Profile.volume
	await click(menu.panel.minus)
	check(is_equal_approx(Profile.volume, v0 - 0.1), "volume diminue")
	await click(menu.panel.plus)
	check(is_equal_approx(Profile.volume, v0), "volume augmente")
	await click(menu.panel.sfx_toggle)
	check(not Profile.sfx_on and menu.panel.sfx_toggle.label == "Coupés", "effets sonores coupés")
	await click(menu.panel.sfx_toggle)
	check(Profile.sfx_on, "effets sonores rétablis")
	await click(menu.panel.full_toggle)
	check(Profile.fullscreen, "plein écran activé")
	await click(menu.panel.full_toggle)
	check(not Profile.fullscreen, "plein écran désactivé")
	await shot("panel_settings")
	await click(menu.chip_back)
	await wait(0.2)
	check(menu.panel == null, "la pastille Retour ferme la fenêtre")

	await click(menu.btn["board"])
	await wait(0.2)
	check(menu.panel != null and menu.panel.kind == "board", "Leaderboard ouvre la fenêtre")
	await shot("panel_board")
	await key(KEY_ESCAPE)
	await wait(0.2)
	check(menu.panel == null, "Échap ferme la fenêtre")

	menu.btn["start"].grab_focus()
	await process_frame
	var path := ["cont", "board", "set", "kb", "quit", "start"]
	var ok := true
	for id in path:
		await key(KEY_DOWN)
		if focus_id() != id:
			ok = false
			print("  attendu %s, obtenu %s" % [id, focus_id()])
	check(ok, "navigation clavier vers le bas")
	await key(KEY_UP)
	check(focus_id() == "quit", "navigation clavier vers le haut")
	await key(KEY_UP)
	await key(KEY_RIGHT)
	check(focus_id() == "pad", "navigation clavier à droite")
	await key(KEY_ENTER)
	check(Profile.controls == "manette", "Entrée active le bouton ciblé")
	await key(KEY_ESCAPE)
	check(focus_id() == "quit", "Échap sélectionne Quitter")

	await click(menu.btn["cont"])
	await wait(0.7)
	check(main.phase == "play" and main.board.moves == 25, "Continuer sans sauvegarde lance une nouvelle partie")
	await shot("game")
	var moves: Array = main.board.valid_moves()
	await main._try_swap(moves[0][0], moves[0][1])
	var snap_moves: int = main.board.moves
	var snap_score: int = main.board.score
	var snap_kind: Array = main.board.kind.duplicate()
	check(Profile.has_game() and snap_moves < 25, "la partie est sauvegardée après un coup")
	await key(KEY_ESCAPE)
	await wait(0.4)
	check(main.phase == "title" and menu.visible, "Échap en partie ramène au menu")
	await click(menu.btn["cont"])
	await wait(0.7)
	var same: bool = main.board.moves == snap_moves and main.board.score == snap_score and main.board.kind == snap_kind
	check(main.phase == "play" and same, "Continuer reprend la partie sauvegardée")
	check(main.tiles.size() == main.board.kind.count(Board.OBJ) + main.board.kind.count(Board.TOK) + main.board.kind.count(Board.RES), "les cases sont reconstruites")
	await key(KEY_ESCAPE)
	await wait(0.4)
	await click(menu.btn["start"])
	await wait(0.7)
	check(main.phase == "play" and main.board.moves == 25 and not Profile.has_game(), "Nouvelle partie repart de zéro")
	check(Sfx.instance.played.has("ui_start") and Sfx.instance.played.has("ui_open") and Sfx.instance.played.has("ui_toggle") and Sfx.instance.played.has("ui_move") and Sfx.instance.played.has("ui_back"), "sons joués : %s" % str(Sfx.instance.played.slice(0, 12)))

	await key(KEY_ESCAPE)
	await wait(0.4)
	var flag := [false]
	menu.quit_game.connect(func() -> void: flag[0] = true)
	await click(menu.btn["quit"])
	check(flag[0] and Sfx.instance.played.has("ui_quit"), "Quitter émet la demande de sortie")
	print("RESULT failures=%d" % failures)
	quit(failures)
