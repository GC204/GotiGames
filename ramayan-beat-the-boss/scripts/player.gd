extends CharacterBody2D

# How many pixels per second the player moves.
@export var speed: float = 300.0

# Current movement direction, set by input each frame.
var velocity_input: Vector2 = Vector2.ZERO

# Keep a reference to the active touch finger (for multi-touch safety).
var active_touch_id: int = -1

func _physics_process(delta: float) -> void:
	# Build the movement vector from input.
	velocity_input = _get_input_direction()

	# Apply speed and move.
	velocity = velocity_input * speed
	move_and_slide()

	# Clamp to the visible viewport so the player never leaves the screen.
	position = position.clamp(
		Vector2.ZERO,
		Vector2(get_viewport_rect().size.x - get_node("CollisionShape2D").shape.size.x,
				get_viewport_rect().size.y - get_node("CollisionShape2D").shape.size.y)
	)

func _get_input_direction() -> Vector2:
	var dir: Vector2 = Vector2.ZERO

	# --- Keyboard / gamepad (works on PC for testing) ---
	if Input.is_action_pressed("ui_up"):
		dir.y -= 1
	if Input.is_action_pressed("ui_down"):
		dir.y += 1
	if Input.is_action_pressed("ui_left"):
		dir.x -= 1
	if Input.is_action_pressed("ui_right"):
		dir.x += 1

	# --- Touch input (works on Android) ---
	# We track a single active touch so one finger drives the player.
	for event in Input.get_pressed_buttons():
		pass  # not used for touch; we use _input instead below

	# Normalize so diagonal movement isn't faster than axis movement.
	if dir.length() > 0:
		dir = dir.normalized()

	return dir

# Handle touch events directly so Android tap/drag moves the player.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch_id == -1:
			# A new finger touched the screen — claim it.
			active_touch_id = event.index
			position = event.position
		elif not event.pressed and event.index == active_touch_id:
			# The tracked finger was released — clear it.
			active_touch_id = -1

	if event is InputEventScreenDrag:
		if event.index == active_touch_id:
			# Drag moves the player directly under the finger.
			position = event.position

func die() -> void:
	# Called when the player is hit. Placeholder for game-over logic.
	queue_free()
