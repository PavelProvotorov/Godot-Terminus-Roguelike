extends Node
class_name SpriteAnimations2D

onready var level setget set_level, get_level

const TYPE = {
	TARGET = 'target',
	SHIELD = 'shield',
	SELECTED = 'selected',
	STUN = 'stun',
	EXPLOSION = 'explosion',
	TELEPORT = 'teleport',
	SPARK = 'spark',
	BURST = 'burst',
	REGENERATION = 'regeneration',
	STRENGTH = 'strength',
	SPEED = 'speed',
	SLASH = 'slash',
	SKULL = 'skull',
	BULWARK = 'bulwark'
}

var ANIMATIONS: Dictionary = {
	TYPE.TARGET: load("res://resources/animations/AnimationTarget.tscn"),
	TYPE.SHIELD: load("res://resources/animations/AnimationShield.tscn"),
	TYPE.SELECTED: load("res://resources/animations/AnimationSelected.tscn"),
	TYPE.STUN: load("res://resources/animations/AnimationStun.tscn"),
	TYPE.EXPLOSION: load("res://resources/animations/AnimationExplosion.tscn"),
	TYPE.TELEPORT: load("res://resources/animations/AnimationTeleport.tscn"),
	TYPE.SPARK: load("res://resources/animations/AnimationSpark.tscn"),
	TYPE.BURST: load("res://resources/animations/AnimationBurst.tscn"),
	TYPE.REGENERATION: load("res://resources/animations/AnimationRegeneration.tscn"),
	TYPE.STRENGTH: load("res://resources/animations/AnimationStrength.tscn"),
	TYPE.SPEED: load("res://resources/animations/AnimationSpeed.tscn"),
	TYPE.SLASH: load("res://resources/animations/AnimationSlash.tscn"),
	TYPE.SKULL: load("res://resources/animations/AnimationSkull.tscn"),
	TYPE.BULWARK: load("res://resources/animations/AnimationBulwark.tscn")
}
var storage: Dictionary = {}

func add_animation(animation_name: String, node:Node, pos:Vector2 = Vector2.ZERO) -> void:
	if ANIMATIONS.has(animation_name):
		
		var resource = ANIMATIONS.get(animation_name)
		var instance = resource.instance()
		instance.position = pos
		
		if instance is OneOffAnimation:
			self.level.add_decorative_sprite(instance, pos)
			return

		if storage.has(animation_name):
			remove_animation(animation_name, self)
		
		storage[animation_name] = instance
		node.add_child(instance)
		
	else:
		push_error("Animation not found, failed to add: " + animation_name)

func remove_animation(animation_name: String, node:Node) -> void:
	if ANIMATIONS.has(animation_name):
		var child = storage.get(animation_name)
		if child and is_instance_valid(child) and not child.is_queued_for_deletion():
			storage.erase(animation_name)
			child.queue_free()
	else:
		push_error("Animation not found, failed to remove: " + animation_name)

func set_level(level):
	return level

func get_level():
	return Global.get_level()
