extends ProgressBar

signal started
signal finished

@export var duration: float = 15.0

var tween: Tween

func start() -> void:
	started.emit()
	
	value = 0.0
	tween = create_tween()
	
	tween.tween_property(self, "value", 100.0, duration)
	await tween.finished
	print("The progress bar has finished, and the page will now be removed")
	finished.emit()

func stop():
	tween.pause()
	finished.emit()
