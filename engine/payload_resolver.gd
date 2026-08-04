class_name PayloadResolver extends Node

@export var router: Router
@export var cache_manager: CacheManager

func _ready() -> void:
	cache_manager.new_scene_added.connect(new_page_loaded)

func new_page_loaded(new_page: Page):
	new_page.new_page_request.connect(router.navigate)
