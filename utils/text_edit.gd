extends LineEdit


func _on_router_navigated(url: StringName) -> void:
	text = String(url)
