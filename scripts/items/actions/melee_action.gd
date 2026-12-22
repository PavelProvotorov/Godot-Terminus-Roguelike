extends ItemAction
class_name MeleeItem

func _init(item:Item, config:Dictionary).(item, config):
	pass
	
func check() -> bool:
	var _entity:Entity2D = _item._entity
	if not _entity:
		return false
	return true
	
func _handler():
	var _entity:Entity2D = _item._entity
	_entity.connect("melee_successful", self, "_callback", [], CONNECT_ONESHOT)

func _callback(success:bool, collider:Entity2D) -> void:
	if not success:
		return
	
	var _entity:Entity2D = _item._entity
	var origin_pos:Vector2 = _entity.position
	var impact_pos:Vector2 = collider.position
	
	var on_use_hook = Utility.call_funcref(_config.get("on_use", null), [
		origin_pos, 
		impact_pos
	])
	if on_use_hook is GDScriptFunctionState: yield(on_use_hook, "completed")
	
	var targets = Utility.call_funcref(_config.get("get_targets", null), [
		origin_pos,
		impact_pos
	])
	
	for target in targets:
		
		if not _entity.is_entity_hostile(target):
			continue
			
		var weapon_damage = Utility.call_funcref(_config.get("get_damage", null), [
			origin_pos.distance_to(impact_pos) / 8,
			target.position.distance_to(impact_pos) / 8,
		])
		var modified_damage = weapon_damage + _entity.melee_damage
		
		_audio.play_sound(_entity.position, _config.get("sfx", Resources.SOUNDS.hit_0))
		_sprite_animations.add_animation(SpriteAnimations2D.TYPE.SLASH, _entity.level, target.position)
		var received_damage:int = target.receive_damage(_entity, modified_damage)
		
		var on_damage_hook = Utility.call_funcref(_config.get("on_damage", null), [
			target,
			target.get_health() > 0,
			received_damage,
		])
		if on_damage_hook is GDScriptFunctionState: yield(on_damage_hook, "completed")
	
	yield(_entity.play_melee_animation(origin_pos, impact_pos), 'completed')
		
	_entity.end_turn()
