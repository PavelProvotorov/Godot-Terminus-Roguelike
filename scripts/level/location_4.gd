extends Node2D

onready var TILESET = load("res://resources/tilesets/tileset_deco_4.tres")
onready var _level = $Level

func _ready():
	Events.connect("level_generation_complete", self, "_on_level_generation_complete")
	_level.light_level = 4
	_level.furniture = [
		{
			"object": Resources.obj_placeholder,
			"solid": true,
			"cells": [
				Vector2(0, 0),
				Vector2(2, 0),
				Vector2(4, 0),
				Vector2(0, 2),
				Vector2(2, 2),
				Vector2(4, 2),
				Vector2(0, 4),
				Vector2(2, 4),
				Vector2(4, 4)
			]
		},
		{
			"object": Resources.obj_placeholder,
			"solid": true,
			"cells": [
				Vector2(0, 0),
				Vector2(2, 0),
				Vector2(0, 2),
				Vector2(2, 2),
			]
		},
		{
			"object": Resources.obj_pipe,
			"solid": false,
			"cells": [
				Vector2(0, 0),
				Vector2(0, 1),
				Vector2(0, 2),
				Vector2(1, 0),
				Vector2(1, 1),
				Vector2(1, 2),
			]
		},
		{
			"object": Resources.obj_observability,
			"solid": false,
			"cells": [
				Vector2(0, 0),
				Vector2(1, 0),
				Vector2(2, 0),
				Vector2(0, 1),
				Vector2(1, 1),
				Vector2(2, 1),
			]
		}
	]
	_level.set_tileset(TILESET)
	_level.generate_level(false)

func _on_level_generation_complete(level:Level) -> void:
	Events.emit_signal("change_music", Resources.music_2)
