extends Button

signal pressed_with_payload(payload: StringName)

@onready var page_url_text: LineEdit = $"../TextEdit"


func _pressed() -> void:
	var page_url = StringName(page_url_text.text)
	pressed_with_payload.emit(page_url)
