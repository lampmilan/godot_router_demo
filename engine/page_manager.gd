class_name CacheManager extends Node

signal new_scene_added(node: Node)
signal scene_deleted(node: Node)
signal scene_cached(node: Node)

@export var content_host: Node
@export var cached_host: Node

var cached_nodes: Array[Page] = []
var active_node: Page


func validate_scenes(scene_to_add: PackedScene, cache_policy: Route.CachePolicy) -> Page:
	if _is_active_the_same_scene(scene_to_add):
		return null

	var cached_instance := _find_cached_node(scene_to_add)
	if cached_instance != null:
		_switch_to_cached_scene(cached_instance)
		return active_node

	_release_active_node()

	active_node = scene_to_add.instantiate()
	active_node.cache_policy = cache_policy
	
	_connect_page_signals(active_node)
	
	var target_parent := content_host if content_host else self
	target_parent.add_child(active_node)
	
	new_scene_added.emit(active_node)
	return active_node


## Processes the current active node before switching away
func _release_active_node() -> void:
	if active_node == null:
		return

	var scene := active_node
	active_node = null # Clear reference before processing

	# 1. PRIORITY CHECK: If flagged for delayed destroy, free it immediately upon leaving!
	if scene.is_pending_destruction:
		_disconnect_page_signals(scene)
		scene_deleted.emit(scene)
		scene.queue_free()
		return

	# 2. Otherwise, fall back to normal cache policy evaluation
	match scene.cache_policy:
		Route.CachePolicy.ALWAYS_KEEP:
			_add_to_cache(scene)

		Route.CachePolicy.KEEP_IF_PROCESSING:
			if scene.is_page_processing:
				_add_to_cache(scene)
			else:
				_disconnect_page_signals(scene)
				scene_deleted.emit(scene)
				scene.queue_free()

		Route.CachePolicy.ALWAYS_FREE:
			_disconnect_page_signals(scene)
			scene_deleted.emit(scene)
			scene.queue_free()


func _add_to_cache(scene: Page) -> void:
	cached_nodes.append(scene)
	
	if cached_host:
		scene.reparent(cached_host)
		
	scene_cached.emit(scene)


func _switch_to_cached_scene(node_to_focus: Page) -> void:
	_release_active_node()
	
	active_node = node_to_focus
	cached_nodes.erase(node_to_focus)
	
	var target_parent := content_host if content_host else self
	node_to_focus.reparent(target_parent)


## Immediate destruction handler (destroy_request)
func _on_immediate_destroy_request(scene: Page) -> void:
	if scene == null or not is_instance_valid(scene):
		return

	_disconnect_page_signals(scene)
	cached_nodes.erase(scene)
	
	if scene == active_node:
		active_node = null

	scene_deleted.emit(scene)
	scene.queue_free()


## Delayed destruction handler (delayed_destroy)
func _on_delayed_destroy_request(scene: Page) -> void:
	if scene == null or not is_instance_valid(scene):
		return

	scene.is_pending_destruction = true

	# If it's already in the cache (not active), we can free it right away
	if scene != active_node:
		_on_immediate_destroy_request(scene)


## Signal connection helpers
func _connect_page_signals(scene: Page) -> void:
	if not is_instance_valid(scene):
		return

	# Connect WITHOUT .bind(scene) because the signal already emits 'self'
	if not scene.destroy_request.is_connected(_on_immediate_destroy_request):
		scene.destroy_request.connect(_on_immediate_destroy_request)
		
	if not scene.delayed_destroy.is_connected(_on_delayed_destroy_request):
		scene.delayed_destroy.connect(_on_delayed_destroy_request)


func _disconnect_page_signals(scene: Page) -> void:
	if not is_instance_valid(scene):
		return

	if scene.destroy_request.is_connected(_on_immediate_destroy_request):
		scene.destroy_request.disconnect(_on_immediate_destroy_request)
		
	if scene.delayed_destroy.is_connected(_on_delayed_destroy_request):
		scene.delayed_destroy.disconnect(_on_delayed_destroy_request)


func _is_active_the_same_scene(packed_scene: PackedScene) -> bool:
	return active_node != null and active_node.scene_file_path == packed_scene.resource_path


func _find_cached_node(packed_scene: PackedScene) -> Page:
	for scene in cached_nodes:
		if is_instance_valid(scene) and scene.scene_file_path == packed_scene.resource_path:
			return scene
	return null


func purge() -> void:
	for scene in cached_nodes:
		if is_instance_valid(scene):
			_disconnect_page_signals(scene)
			scene.queue_free()
			
	cached_nodes.clear()

	if is_instance_valid(active_node):
		_disconnect_page_signals(active_node)
		active_node.queue_free()
		active_node = null
