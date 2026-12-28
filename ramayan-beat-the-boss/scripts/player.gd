extends CharacterBody2D

# Movement
@export var speed: float = 300.0
var velocity_input: Vector2 = Vector2.ZERO

# Combat
@export var health: float = 100.0
var max_health: float = 100.0
@export var damage: float = 10.0

# Aim direction (toward nearest enemy or move direction)
var aim_direction: Vector2 = Vector2(1, 0)

# Ability references
var bow_shot: BowShot
var fire_arrow: FireArrow
var next_shot_fire: bool = false

# Progression reference
var progression: Progression

# Touch/click target for movement
var move_target: Vector2 = Vector2.ZERO
var is_touch_moving: bool = false

# Sound
var shoot_sound: AudioStreamPlayer
var hit_sound: AudioStreamPlayer
var level_up_sound: AudioStreamPlayer

# AnimatedSprite2D reference
var animated_sprite: AnimatedSprite2D

func _ready() -> void:
	# Find progression node.
	progression = get_node_or_null("/root/Main/Progression")
	if progression:
		progression.level_up.connect(_on_level_up)
		progression.xp_changed.connect(_on_xp_changed)
		_apply_stats(progression.get_level())

	# Find ability nodes.
	bow_shot = get_node_or_null("BowShot")
	fire_arrow = get_node_or_null("FireArrow")
	if bow_shot:
		bow_shot.player = self
	if fire_arrow:
		fire_arrow.player = self

	# Find sound nodes.
	shoot_sound = get_node_or_null("ShootSound")
	hit_sound = get_node_or_null("HitSound")
	level_up_sound = get_node_or_null("LevelUpSound")

	# Find animated sprite for animation control.
	animated_sprite = get_node_or_null("AnimatedSprite2D")

	max_health = health

func _physics_process(delta: float) -> void:
	# Build movement direction.
	var move_dir: Vector2 = Vector2.ZERO

	# Keyboard input (PC testing).
	if Input.is_action_pressed("ui_up"):
		move_dir.y -= 1
	if Input.is_action_pressed("ui_down"):
		move_dir.y += 1
	if Input.is_action_pressed("ui_left"):
		move_dir.x -= 1
	if Input.is_action_pressed("ui_right"):
		move_dir.x += 1

	# Touch/drag movement target.
	if is_touch_moving:
		var to_target = move_target - position
		if to_target.length() > 10:
			move_dir = to_target.normalized()

	# Normalize diagonal movement.
	if move_dir.length() > 0:
		move_dir = move_dir.normalized()

	velocity_input = move_dir
	velocity = move_dir * speed
	move_and_slide()

	# Clamp to screen bounds.
	position = position.clamp(
		Vector2.ZERO,
		Vector2(get_viewport_rect().size.x - 32, get_viewport_rect().size.y - 32)
	)

	# Auto-aim: aim toward nearest enemy or last move direction.
	_aim_at_nearest_enemy()

	# Auto-shoot with bow.
	if bow_shot and bow_shot.is_ready():
		if bow_shot.try_shoot(aim_direction):
			if shoot_sound:
				shoot_sound.play()

	# Update animation state.
	_update_animation()

func _update_animation() -> void:
	if not animated_sprite:
		return

	# Determine animation based on movement.
	if velocity_input.length() > 0:
		if not animated_sprite.playing or animated_sprite.animation != "run":
			animated_sprite.play("run")
		# Flip sprite based on movement direction.
		if velocity_input.x < 0:
			animated_sprite.flip_h = true
		elif velocity_input.x > 0:
			animated_sprite.flip_h = false
	else:
		if not animated_sprite.playing or animated_sprite.animation != "idle":
			animated_sprite.play("idle")

	# Flip based on aim direction for aiming.
	if aim_direction.x < 0:
		animated_sprite.flip_h = true
	elif aim_direction.x > 0:
		animated_sprite.flip_h = false

func _aim_at_nearest_enemy() -> void:
	# Find nearest enemy to aim at.
	var nearest: Node2D = null
	var nearest_dist: float = 10000.0

	for child in get_tree().get_root().get_children():
		if child.name == "Enemy" and child.is_inside_tree():
			var dist = position.distance_to(child.global_position)
			if dist < nearest_dist:
				nearest_dist = dist
				nearest = child

	if nearest:
		aim_direction = (nearest.global_position - position).normalized()
	elif velocity_input.length() > 0:
		aim_direction = velocity_input

func _input(event: InputEvent) -> void:
	# Touch controls.
	if event is InputEventScreenTouch:
		if event.pressed:
			move_target = event.position
			is_touch_moving = true
		else:
			is_touch_moving = false

	if event is InputEventScreenDrag:
		if is_touch_moving:
			move_target = event.position

	# Mouse click for movement (PC testing).
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			move_target = event.position
			is_touch_moving = true
		else:
			is_touch_moving = false

func set_next_shot_fire(enabled: bool) -> void:
	next_shot_fire = enabled

func take_damage(amount: float) -> void:
	health -= amount
	if hit_sound:
		hit_sound.play()
	if health <= 0:
		_die()

func _die() -> void:
	# Emit player hit via group.
	get_tree().call_group("enemies", "player_hit")
	queue_free()

func _on_level_up(new_level: int) -> void:
	_apply_stats(new_level)
	if level_up_sound:
		level_up_sound.play()
	print("Level up! New level: ", new_level)

func _on_xp_changed(current: int, required: int) -> void:
	# XP bar update handled by HUD.
	pass

func _apply_stats(level: int) -> void:
	speed = 300.0 * (1.0 + 0.05 * (level - 1))
	damage = 10.0 * (1.0 + 0.10 * (level - 1))
	max_health = 100.0 * (1.0 + 0.10 * (level - 1))
	health = max_health

func get_health() -> float:
	return health

func get_max_health() -> float:
	return max_health
