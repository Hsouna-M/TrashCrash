class_name Board
extends RefCounted
## Logique pure du plateau : aucune image, aucun nœud.
## Une action du joueur renvoie la liste des événements qui se sont produits ;
## l'affichage les rejoue ensuite dans l'ordre.
##
## Règles : atteindre le score objectif avant la fin des coups.
## Perdu si les coups s'épuisent, ou si la jauge CO₂ atteint la zone rouge.

const EMPTY := 0
const OBJ := 1   # objet usé (case carrée)
const TOK := 2   # jeton matériau (rond)
const RES := 3   # bloc résidu

var w := 6
var h := 7
var kind: Array = []
var id: Array = []
var moves := 0
var score := 0
var target := 0
var co2 := 0.0
var co2_max := 10.0
var co2_lose := 8.0      # entrée de la zone rouge = défaite
var co2_log := {}        # matériau -> {count, kg}
var points := {}
var length_bonus := {}   # taille d'alignement (« 4 », « 5 ») -> multiplicateur de points
var spawn: Array = []    # objets qui peuvent tomber du haut
var objects := {}
var materials := {}
var state := "playing"   # playing | won | lost_co2 | lost_moves
var _chain := 1


func setup(content: Dictionary) -> void:
	var level: Dictionary = content.level
	objects = content.objects
	materials = content.materials
	w = int(level.width)
	h = int(level.height)
	moves = int(level.moves)
	target = int(level.target_score)
	points = level.points
	length_bonus = level.get("length_bonus", {})
	spawn = level.objects
	co2_max = float(level.co2_max)
	co2_lose = float(level.co2_zones[1])
	score = 0
	co2 = 0.0
	co2_log = {}
	state = "playing"
	_generate()


func snapshot() -> Dictionary:
	return {
		"kind": kind.duplicate(), "id": id.duplicate(), "moves": moves, "score": score,
		"co2": co2, "co2_log": co2_log.duplicate(true),
	}


func restore(content: Dictionary, data: Dictionary) -> bool:
	setup(content)
	var expected := w * h
	if not (data.get("kind") is Array and data.get("id") is Array):
		return false
	if (data.kind as Array).size() != expected or (data.id as Array).size() != expected:
		return false
	for i in expected:
		var kk := int(data.kind[i])
		var kid := str(data.id[i])
		if kk < EMPTY or kk > RES or (kk != EMPTY and not (objects.has(kid) or materials.has(kid) or kk == RES)):
			return false
		kind[i] = kk
		id[i] = kid
	moves = int(data.get("moves", moves))
	score = int(data.get("score", 0))
	co2 = float(data.get("co2", 0.0))
	co2_log = data.get("co2_log", {})
	state = "playing"
	return true


# --- Accès -------------------------------------------------------------------

func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < w and p.y < h

func k(p: Vector2i) -> int:
	return kind[p.y * w + p.x]

func key(p: Vector2i) -> String:
	return id[p.y * w + p.x]

func _put(p: Vector2i, kk: int, kid: String) -> void:
	kind[p.y * w + p.x] = kk
	id[p.y * w + p.x] = kid

func swappable(p: Vector2i) -> bool:
	return inside(p) and (k(p) == OBJ or k(p) == TOK)

func stars() -> int:
	if co2 < 3.0: return 3
	if co2 < 6.0: return 2
	return 1


# --- Génération : grille pleine, sans alignement tout fait --------------------

func _generate() -> void:
	kind.resize(w * h)
	id.resize(w * h)
	for attempt in 2000:
		for y in h:
			for x in w:
				_put(Vector2i(x, y), OBJ, spawn.pick_random())
		if _find_runs().is_empty() and has_valid_move():
			return


# --- Action du joueur --------------------------------------------------------

func swap(a: Vector2i, b: Vector2i) -> Array:
	var ev: Array = []
	if state != "playing":
		return ev
	var adjacent: bool = inside(a) and inside(b) and abs(a.x - b.x) + abs(a.y - b.y) == 1
	# Glisser une pièce sur le côté, dans une case vide (sous un résidu).
	if adjacent and a.y == b.y:
		if k(b) == EMPTY and swappable(a):
			return _slide(a, b)
		if k(a) == EMPTY and swappable(b):
			return _slide(b, a)
	if not (adjacent and swappable(a) and swappable(b)):
		ev.append({"type": "rejected", "a": a, "b": b})
		return ev
	_swap_cells(a, b)
	if _find_runs().is_empty():
		_swap_cells(a, b)
		ev.append({"type": "rejected", "a": a, "b": b})
		return ev
	moves -= 1
	ev.append({"type": "swapped", "a": a, "b": b, "moves": moves})
	_resolve_all(ev, [a, b])
	return ev


func _slide(from: Vector2i, to: Vector2i) -> Array:
	var ev: Array = []
	_swap_cells(from, to)
	moves -= 1
	ev.append({"type": "slid", "from": from, "to": to, "moves": moves})
	_settle(ev)
	_resolve_all(ev, [to])
	return ev


func _swap_cells(a: Vector2i, b: Vector2i) -> void:
	var ka := k(a); var ia := key(a)
	_put(a, k(b), key(b))
	_put(b, ka, ia)


func _resolve_all(ev: Array, first_prefer: Array) -> void:
	var prefer := first_prefer
	_chain = 1
	while true:
		var runs := _find_runs()
		if runs.is_empty():
			break
		for run in runs:
			_resolve_run(run, ev, prefer)
		prefer = []
		_settle(ev)
		_chain += 1      # les réactions en chaîne rapportent plus
	_check_end(ev)


func _settle(ev: Array) -> void:
	var falls := _apply_gravity()
	if not falls.is_empty():
		ev.append({"type": "fell", "moves": falls})
	var spawned := _refill()
	if not spawned.is_empty():
		ev.append({"type": "refilled", "cells": spawned})


# --- Alignements -------------------------------------------------------------

func _find_runs() -> Array:
	var runs: Array = []
	for horizontal in [true, false]:
		var outer := h if horizontal else w
		var inner := w if horizontal else h
		for o in outer:
			var i := 0
			while i < inner:
				var p := Vector2i(i, o) if horizontal else Vector2i(o, i)
				var kk := k(p)
				if kk != OBJ and kk != TOK:
					i += 1
					continue
				var e := i + 1
				while e < inner:
					var q := Vector2i(e, o) if horizontal else Vector2i(o, e)
					if k(q) != kk or key(q) != key(p):
						break
					e += 1
				if e - i >= 3:
					var run: Array = []
					for j in range(i, e):
						run.append(Vector2i(j, o) if horizontal else Vector2i(o, j))
					runs.append(run)
				i = e
	return runs


func _resolve_run(run: Array, ev: Array, prefer: Array) -> void:
	# Un alignement en L/T partage une case : si elle a déjà été traitée, on ignore.
	var kk := k(run[0]); var kid := key(run[0])
	for c in run:
		if k(c) != kk or key(c) != kid:
			return
	var center: Vector2i = run[run.size() / 2]
	for c in prefer:
		if c in run:
			center = c
	# Un alignement de 4 ou 5 consomme toutes ses pièces et rapporte plus
	# (multiplicateur « length_bonus » du JSON). Il ne produit qu'un jeton,
	# un résidu ou une dose de CO₂, comme un alignement de 3.
	var mult := size_multiplier(run.size())

	if kk == OBJ:
		var mat: String = objects[kid].material
		for c in run:
			_put(c, EMPTY, "")
		_put(center, TOK, mat)
		ev.append({"type": "token_created", "cells": run, "center": center,
				"material": mat, "object": kid})
		_score(ev, "object", center, mult, run.size())
		return

	var m: Dictionary = materials[kid]
	var kg := float(m.co2_kg)
	match m.recyclability:
		"recyclable":
			for c in run:
				_put(c, EMPTY, "")
			ev.append({"type": "recycled", "cells": run, "material": kid})
			_score(ev, "recycled", center, mult, run.size())
			# Un recyclage à côté d'un résidu le casse (le CO₂ déjà émis reste).
			var broken := {}
			for c in run:
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var n: Vector2i = c + d
					if inside(n) and k(n) == RES and not broken.has(n):
						broken[n] = true
			for n in broken:
				_put(n, EMPTY, "")
				ev.append({"type": "residue_broken", "pos": n})
				_score(ev, "residue_broken", n)
		"partial":
			for c in run:
				_put(c, EMPTY, "")
			_add_co2(kid, kg)
			ev.append({"type": "partially_recycled", "cells": run, "material": kid,
					"kg": kg, "co2": co2})
			_score(ev, "partial", center, mult, run.size())
		_:
			for c in run:
				_put(c, EMPTY, "")
			_put(center, RES, kid)
			_add_co2(kid, kg)
			ev.append({"type": "residue_created", "cells": run, "center": center,
					"material": kid, "kg": kg, "co2": co2})


## Multiplicateur de points d'un alignement de n pièces : la plus grande entrée
## de length_bonus ≤ n (ex. {"4": 2, "5": 3} → 3 pièces ×1, 4 ×2, 5 et plus ×3).
func size_multiplier(n: int) -> int:
	var best := 1
	var best_len := 0
	for key_len in length_bonus:
		var l := int(key_len)
		if l <= n and l > best_len:
			best_len = l
			best = int(length_bonus[key_len])
	return best


func _score(ev: Array, what: String, at: Vector2i, mult := 1, size := 3) -> void:
	var pts := int(points.get(what, 0)) * _chain * mult
	if pts <= 0:
		return
	score += pts
	ev.append({"type": "scored", "points": pts, "score": score, "at": at, "chain": _chain,
			"size": size, "mult": mult})


func _add_co2(mat: String, kg: float) -> void:
	co2 += kg
	var entry: Dictionary = co2_log.get(mat, {"count": 0, "kg": 0.0})
	entry.count += 1
	entry.kg += kg
	co2_log[mat] = entry


# --- Gravité et remplissage ----------------------------------------------------
# Les pièces tombent ; un résidu fait office de sol. De nouveaux objets tombent
# du haut, mais pas sous un résidu : la colonne reste bloquée tant qu'il est là.

func _apply_gravity() -> Array:
	var falls: Array = []
	for x in w:
		var target_y := h - 1
		for y in range(h - 1, -1, -1):
			var p := Vector2i(x, y)
			match k(p):
				RES:
					target_y = y - 1
				OBJ, TOK:
					if y != target_y:
						var to := Vector2i(x, target_y)
						_put(to, k(p), key(p))
						_put(p, EMPTY, "")
						falls.append({"from": p, "to": to})
					target_y -= 1
	return falls


func _refill() -> Array:
	var spawned: Array = []
	for x in w:
		var count := 0
		for y in h:
			var p := Vector2i(x, y)
			if k(p) != EMPTY:
				break
			count += 1
		for y in count:
			var p := Vector2i(x, y)
			var o: String = spawn.pick_random()
			_put(p, OBJ, o)
			spawned.append({"pos": p, "object": o, "drop": count})
	return spawned


# --- Fin de partie -----------------------------------------------------------

func valid_moves() -> Array:
	var out: Array = []
	for y in h:
		for x in w:
			var a := Vector2i(x, y)
			for b in [a + Vector2i.RIGHT, a + Vector2i.DOWN]:
				if swappable(a) and swappable(b):
					_swap_cells(a, b)
					if not _find_runs().is_empty():
						out.append([a, b])
					_swap_cells(a, b)
	return out


func has_valid_move() -> bool:
	for y in h:
		for x in w:
			var a := Vector2i(x, y)
			if swappable(a):
				for d in [Vector2i.LEFT, Vector2i.RIGHT]:
					if inside(a + d) and k(a + d) == EMPTY:
						return true
	return not valid_moves().is_empty()


func _shuffle() -> void:
	# Plus aucun coup possible : on mélange les pièces mobiles (les résidus restent).
	var cells: Array = []
	var pieces: Array = []
	for y in h:
		for x in w:
			var p := Vector2i(x, y)
			if swappable(p):
				cells.append(p)
				pieces.append([k(p), key(p)])
	for attempt in 500:
		pieces.shuffle()
		for i in cells.size():
			_put(cells[i], pieces[i][0], pieces[i][1])
		if _find_runs().is_empty() and has_valid_move():
			return


func _check_end(ev: Array) -> void:
	if co2 >= co2_lose:
		state = "lost_co2"          # la pollution l'emporte, même si le score est atteint
	elif score >= target:
		state = "won"
	elif moves <= 0:
		state = "lost_moves"
	elif not has_valid_move():
		_shuffle()
		ev.append({"type": "shuffled"})
	if state != "playing":
		ev.append({"type": "game_over", "state": state})
