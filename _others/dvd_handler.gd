extends Control

@onready var dvd_logo: TextureRect = $DVDLogo

# Speed in pixels per second
@export var speed: float = 200.0

# Movement direction (diagonal normalized vector)
var velocity: Vector2 = Vector2(1, 1).normalized()

# Colors to cycle through on bounce
var colors: Array[Color] = [
	Color.RED,
	Color.GREEN,
	Color.CYAN,
	Color.MAGENTA,
	Color.YELLOW,
	Color.ORANGE
]

func _ready() -> void:
	# Set an initial random color
	dvd_logo.modulate = colors.pick_random()

func _process(delta: float) -> void:
	# 1. Update position based on velocity and delta time
	dvd_logo.position += velocity * speed * delta
	
	# 2. Get the available screen/container boundaries
	var screen_size = size
	var logo_size = dvd_logo.size
	
	var bounced = false
	
	# 3. Check Left / Right boundary collision
	if dvd_logo.position.x <= 0:
		dvd_logo.position.x = 0
		velocity.x *= -1
		bounced = true
	elif dvd_logo.position.x + logo_size.x >= screen_size.x:
		dvd_logo.position.x = screen_size.x - logo_size.x
		velocity.x *= -1
		bounced = true

	# 4. Check Top / Bottom boundary collision
	if dvd_logo.position.y <= 0:
		dvd_logo.position.y = 0
		velocity.y *= -1
		bounced = true
	elif dvd_logo.position.y + logo_size.y >= screen_size.y:
		dvd_logo.position.y = screen_size.y - logo_size.y
		velocity.y *= -1
		bounced = true

	# 5. Change color whenever a bounce occurs
	if bounced:
		change_color()

func change_color() -> void:
	var current_color = dvd_logo.modulate
	var new_color = colors.pick_random()
	
	# Pick a different color than the current one
	while new_color == current_color:
		new_color = colors.pick_random()
		
	dvd_logo.modulate = new_color
