class_name Tile
extends Node2D
## Une case affichée : objet (carré), jeton (rond) ou résidu (bloc).

const S := 78.0

var kind := Board.EMPTY
var key := ""
var mat: Dictionary = {}
var highlight := false:
	set(v):
		highlight = v
		queue_redraw()
var cracked := false:
	set(v):
		cracked = v
		queue_redraw()


func set_object(id: String) -> void:
	kind = Board.OBJ
	key = id
	queue_redraw()


func set_token(id: String, m: Dictionary) -> void:
	kind = Board.TOK
	key = id
	mat = m
	queue_redraw()


func set_residue() -> void:
	kind = Board.RES
	highlight = false
	queue_redraw()


func _draw() -> void:
	var r := Rect2(-S / 2, -S / 2, S, S)
	match kind:
		Board.OBJ:
			if highlight:
				draw_style_box(Art.box(Art.PALE_YELLOW, Art.YELLOW, 4, 14), r)
			else:
				draw_style_box(Art.box(Art.CELL_BG, Art.CELL_BORDER, 2, 14), r)
			draw_texture_rect(Art.tex[key], Rect2(-32, -32, 64, 64), false)
		Board.TOK:
			if highlight:
				draw_style_box(Art.box(Art.PALE_YELLOW, Art.YELLOW, 4, 14), r)
			else:
				draw_style_box(Art.box(Art.GRID, Art.GRID, 0, 14), r)
			Art.draw_token(self, Vector2.ZERO, 28.0, mat, key)
		Board.RES:
			Art.draw_residue(self, Vector2.ZERO, cracked)
