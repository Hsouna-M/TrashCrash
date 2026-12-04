extends SceneTree
## Vérifie les alignements de 3, 4 et 5 sur des grilles fixes (sans hasard pour le premier alignement).
## godot --headless --path poc -s tests/rules_check.gd   → lignes OK / FAIL, code de sortie 1 si échec.

var fails := 0
var content: Dictionary


func _init() -> void:
	content = JSON.parse_string(FileAccess.get_file_as_string("res://data/cuisine.json"))
	var pts: Dictionary = content.level.points
	var bonus: Dictionary = content.level.get("length_bonus", {})
	var b4 := int(bonus.get("4", 1))
	var b5 := int(bonus.get("5", b4))

	for n in [3, 4, 5]:
		var mult := 1 if n == 3 else (b4 if n == 4 else b5)
		var ev := _play_row(n, Board.OBJ, "canette")
		var made := _first(ev, "token_created")
		_check(made.get("cells", []).size() == n, "%d objets alignés : les %d sont consommés" % [n, n])
		_check(_first(ev, "scored").get("points", -1) == int(pts.object) * mult,
				"%d objets : %d × %d = %d points" % [n, int(pts.object), mult, int(pts.object) * mult])

	var ev4 := _play_row(4, Board.TOK, "Al")
	_check(_first(ev4, "recycled").get("cells", []).size() == 4, "4 jetons recyclables : les 4 partent à l'usine")
	_check(_first(ev4, "scored").get("points", -1) == int(pts.recycled) * b4,
			"4 jetons recyclables : %d points" % (int(pts.recycled) * b4))

	var b := Board.new()
	b.setup(content)
	_check(b.size_multiplier(3) == 1 and b.size_multiplier(4) == b4 and b.size_multiplier(6) == b5,
			"multiplicateurs 3 → 1, 4 → %d, 6 → %d" % [b4, b5])

	print("RULES %s (%d échec(s))" % ["OK" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)


## Grille sans aucun alignement, puis sur la ligne du bas : n−1 pièces identiques
## avec un trou en x = 2, la pièce manquante juste au-dessus. On l'échange vers le bas.
func _play_row(n: int, kk: int, kid: String) -> Array:
	var b := Board.new()
	b.setup(content)
	var objs: Array = content.level.objects
	var other := "pot_yaourt" if kid != "pot_yaourt" else "boite_carton"
	for y in b.h:
		for x in b.w:
			b.kind[y * b.w + x] = Board.OBJ
			b.id[y * b.w + x] = objs[(x + 2 * y) % objs.size()]   # jamais 3 pareils à la suite
	var y0 := b.h - 1
	for x in b.w:
		var i := y0 * b.w + x
		b.kind[i] = kk if x < n and x != 2 else Board.OBJ
		b.id[i] = kid if x < n and x != 2 else other
	# Colonne 2 : la pièce à faire descendre, et des voisins différents au-dessus.
	b.kind[(y0 - 1) * b.w + 2] = kk
	b.id[(y0 - 1) * b.w + 2] = kid
	for y in range(0, y0 - 1):
		b.kind[y * b.w + 2] = Board.OBJ
		b.id[y * b.w + 2] = other if y % 2 == 0 else "bouteille_verre"
	return b.swap(Vector2i(2, y0 - 1), Vector2i(2, y0))


func _first(ev: Array, type: String) -> Dictionary:
	for e in ev:
		if e.type == type:
			return e
	return {}


func _check(ok: bool, what: String) -> void:
	print(("OK    " if ok else "FAIL  ") + what)
	if not ok:
		fails += 1
