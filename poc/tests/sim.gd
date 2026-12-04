extends SceneTree
## Simulation sans graphismes : joue N parties « gloutonnes » et affiche les stats.
## godot --headless --path . -s tests/sim.gd

func _init() -> void:
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cuisine.json"))
	var stats := {}
	var co2_sum := 0.0
	var left_sum := 0
	var used := []
	var co2s := []
	var n := 120
	for g in n:
		var b := Board.new()
		b.setup(content)
		var guard := 0
		while b.state == "playing" and guard < 400:
			guard += 1
			var moves := b.valid_moves()
			if true:
				var slides := []
				for y in b.h:
					for x in b.w:
						var a := Vector2i(x, y)
						for d in [Vector2i.LEFT, Vector2i.RIGHT]:
							if b.swappable(a) and b.inside(a + d) and b.k(a + d) == Board.EMPTY:
								slides.append([a, a + d])
				moves.append_array(slides)
				if moves.is_empty():
					break
			# Glouton : le coup qui retire le plus de pièces (1 coup d'avance).
			moves.shuffle()
			var best: Array = moves[0]
			var best_score := -1
			for m in moves:
				var c := _clone(b)
				var before := _count(c)
				c.swap(m[0], m[1])
				var score := (c.score - b.score) + _pairs(c) - (1000 if c.state.begins_with("lost") else 0) + (1000 if c.state == "won" else 0)
				if score > best_score:
					best_score = score
					best = m
			b.swap(best[0], best[1])
		stats[b.state] = stats.get(b.state, 0) + 1
		left_sum += b.score
		if b.state == "won":
			used.append(int(content.level.moves) - b.moves)
		co2s.append(snappedf(b.co2, 0.1))
		co2_sum += b.co2
	used.sort()
	print("SIM %d parties : %s | CO2 moyen %.1f kg | score moyen %.0f | coups utilisés (victoires) : %s" % [n, stats, co2_sum / n, float(left_sum) / n, used])
	quit()


func _clone(b: Board) -> Board:
	var c := Board.new()
	c.w = b.w; c.h = b.h; c.kind = b.kind.duplicate(); c.id = b.id.duplicate()
	c.moves = b.moves; c.co2 = b.co2; c.co2_max = b.co2_max; c.co2_log = b.co2_log.duplicate(true)
	c.objects = b.objects; c.materials = b.materials; c.state = b.state
	c.spawn = b.spawn; c.points = b.points; c.length_bonus = b.length_bonus; c.target = b.target; c.co2_lose = b.co2_lose; c.score = b.score
	return c


func _pairs(b: Board) -> int:
	# Heuristique : pièces identiques voisines (prépare les prochains alignements).
	var n := 0
	for y in b.h:
		for x in b.w:
			var a := Vector2i(x, y)
			if not b.swappable(a):
				continue
			for d in [Vector2i.RIGHT, Vector2i.DOWN]:
				var q: Vector2i = a + d
				if b.inside(q) and b.k(q) == b.k(a) and b.key(q) == b.key(a):
					n += 3 if b.k(a) == Board.TOK else 1
	return n


func _count(b: Board) -> int:
	var n := 0
	for k in b.kind:
		if k == Board.OBJ or k == Board.TOK:
			n += 1
	return n
