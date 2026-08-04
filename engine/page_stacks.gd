class_name PageStack extends Node

signal page_changed(page_name: StringName)

@export var undo_button: Button

var _undo_stack: Array[StringName] = []
var _current_page: StringName = &""


func _ready() -> void:
	if undo_button:
		undo_button.pressed.connect(go_back)
		_update_button_state()


func visit_page(new_page: StringName) -> void:
	if new_page == _current_page or new_page.is_empty():
		return # Don't record visiting the page you are already on
	
	# Only store the previous page if we were actually on one
	if not _current_page.is_empty():
		_undo_stack.push_back(_current_page)
	
	_current_page = new_page
	_update_button_state()
	
	# Notify the rest of your app/router to load the view
	page_changed.emit(_current_page)


## BACK BUTTON ENTRY POINT: Call this to retreat in history.
func go_back() -> void:
	if _undo_stack.is_empty():
		return
	
	# Pop the history entry
	_current_page = _undo_stack.pop_back()
	_update_button_state()
	
	# Transition without calling visit_page() again!
	page_changed.emit(_current_page)


func _update_button_state() -> void:
	if undo_button:
		undo_button.disabled = _undo_stack.is_empty()
