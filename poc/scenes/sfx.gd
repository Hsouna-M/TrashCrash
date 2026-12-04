class_name Sfx
extends Node
## Effets sonores de l'interface : petit pool de lecteurs, sons chargés une fois.

const NAMES: Array[String] = ["ui_move", "ui_confirm", "ui_back", "ui_toggle", "ui_open", "ui_start", "ui_quit", "menu_intro"]
const VOICES := 6

static var instance: Sfx

var streams := {}
var players: Array[AudioStreamPlayer] = []
var played: Array[String] = []
var next := 0


func _ready() -> void:
	instance = self
	for n in NAMES:
		streams[n] = load("res://assets/audio/%s.wav" % n)
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)


static func play(sound: String) -> void:
	if instance != null and Profile.sfx_on:
		instance._play(sound)


func _play(sound: String) -> void:
	if not streams.has(sound):
		return
	played.append(sound)
	var p: AudioStreamPlayer = players[next]
	next = (next + 1) % VOICES
	p.stream = streams[sound]
	p.play()
