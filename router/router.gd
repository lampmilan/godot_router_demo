class_name Router extends Node

signal navigated(url: StringName)

@export var scene_factory: SceneFactory

var _by_id: Dictionary = {}  # StringName -> Route


func _ready() -> void:
	var _routes_group: ResourceGroup = load("res://router/routes.tres")
	var _routes: Array[Route] = []
	
	_routes_group.load_all_into(_routes)
	for r in _routes:
		_by_id[r.id] = r
		for a in r.aliases:
			_by_id[a] = r


func navigate(payload: StringName) -> void:
	var route: Route = _by_id.get(payload)
	if route == null:
		push_warning("UiRouter: unknown payload '%s'" % payload)
		route = _by_id.get(&"missing_page")
	if not route.scene:
		var def_route = _by_id.get(&"default")
		def_route.id = route.id
		route = def_route

	scene_factory.open_scene(route)
	
	navigated.emit(route.id)
