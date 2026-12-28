extends Area2D

# Emitted when the projectile hits something.
signal hit(target: Node2D, damage: float)

# Movement speed (set by bow_shot.gd).
var velocity: Vector2 = Vector2.ZERO

# Damage dealt on hit (set by bow_shot.gd).
var damage: float = 10.0

# Max range before the projectile despawns (set by bow_shot.gd).
var range: float = 500.0

# Starting position (set by bow_shot.gd).
var start_pos: Vector2 = Vector2.ZERO

# Lifetime safety timer.
var lifetime: float = 0.0

func _ready() -> void:
	# Detect body collisions (player, enemies).
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	# Move the projectile.
	position += velocity * delta
	lifetime += delta

	# Despawn if out of range.
	if start_pos.distance_to(position) > range:
		queue_free()
		return

	# Despawn if off-screen.
	var rect = get_viewport_rect()
	if not rect.has_point(position):
		queue_free()
		return

func _on_body_entered(body: Node2D) -> void:
	# Hit something — emit signal and despawn.
	hit.emit(body, damage)
	queue_free()
