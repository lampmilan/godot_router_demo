class_name PayloadButton extends Button

signal pressed_with_payload(payload: StringName)

@export var payload: StringName

func _pressed() -> void:
	pressed_with_payload.emit(payload)
