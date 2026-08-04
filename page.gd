class_name Page extends Control

signal new_page_request(payload: StringName)
signal destroy_request(page: Page)
signal delayed_destroy(page: Page)

var cache_policy: Route.CachePolicy
var is_pending_destruction: bool = false

var is_page_processing: bool = false:
	set(value):
		var was_processing := is_page_processing
		is_page_processing = value
		
		if was_processing and not is_page_processing:
			request_delayed_destory()


func _ready() -> void:
	_locate_buttons()


func _locate_buttons() -> void:
	for node in get_children():
		if node is PayloadButton:
			node.pressed_with_payload.connect(payload_pressed_on_page)


## Explicit method for child nodes/scripts to mark this page as active/busy
func start_processing() -> void:
	is_page_processing = true


## Explicit method for child nodes/scripts to mark processing complete
func finish_processing() -> void:
	is_page_processing = false


func payload_pressed_on_page(payload: StringName) -> void:
	new_page_request.emit(payload)


func request_destory() -> void:
	destroy_request.emit(self)


func request_delayed_destory() -> void:
	delayed_destroy.emit(self)


func _on_button_2_pressed() -> void:
	pass # Replace with function body.
