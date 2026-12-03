class_name Painter
extends Node2D
## Nœud de dessin générique : appelle `paint(self)` dans _draw().

var paint: Callable
var text := ""
var color := Color.WHITE

func _init(p: Callable = Callable()) -> void:
	paint = p

func _draw() -> void:
	if paint.is_valid():
		paint.call(self)
