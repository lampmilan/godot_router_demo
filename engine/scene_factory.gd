@icon("res://assetlib/art/editor_icons/factory.svg")
extends Node
class_name SceneFactory

var _services: Dictionary[StringName, Node] = {}

@export var cache_manager: CacheManager
@export_category("Dependencies")


func _ready() -> void:
	pass


func open_scene(route: Route) -> Page:
	var new_ui_node: Page = cache_manager.validate_scenes(route.scene, route.cache_policy)
	
	# null = already active or restored from cache (no re-inject today)
	if new_ui_node == null or not is_instance_valid(new_ui_node):
		return null
	
	return new_ui_node


func _resolve_dependencies(keys: Array[StringName]) -> Dictionary:
	var out: Dictionary = {}
	for key in keys:
		var service: Node = _services.get(key)
		assert(
			service != null and is_instance_valid(service),
			"SceneFactory: missing service for dep '%s'" % key
		)
		out[key] = service
	return out


func _autostart(target_node: Node, content_id: String) -> void:
	target_node.autostart(content_id)
