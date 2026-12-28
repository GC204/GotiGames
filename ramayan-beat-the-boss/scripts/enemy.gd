extends Area2D

# Emitted when the enemy touches the player.
signal player_hit

# Emitted when the enemy dies (with XP amount).
signal enemy_died(xp_amount: int)

# How many pixels per second the enemy chases the player.
@export var speed: float = 100.0

# XP awarded when this enemy is defeated.
@export var xp_value: int = 10

# Health.
@export var health: float = 1.0

# Reference to the player node, set in _ready.
var player: Node2D

# Reference to sound nodes.
var spawn_sound: AudioStreamPlayer
var hit_sound: AudioStreamPlayer

func _ready() -> void:
	# Find the player in the scene tree.
	player = get_node_or_null("/root/Main/Player")

	# Find sound nodes.
	spawn_sound = get_node_or_null("SpawnSound")
	hit_sound = get_node_or_null("HitSound")

	# Play spawn sound when the enemy appears.
	if spawn_sound:
		spawn_sound.play()

	# Detect when something touches the enemy.
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if player:
		# Move directly toward the player.
		var direction = (player.position - position).normalized()
		position += direction * speed * delta

		# Flip sprite to face movement direction.
	var animated_sprite = get_node_or_null("AnimatedSprite2D")
	if animated_sprite:
		if direction.x < 0:
			animated_sprite.flip_h = true
		elif direction.x > 0:
			animated_sprite.flip_h = false

func _on_body_entered(body: Node2D) -> void:
	# If the player touched us, signal game over and remove this enemy.
	if body.name == "Player":
		if hit_sound:
			hit_sound.play()
		player_hit.emit()
		queue_free()

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		_die()

func _die() -> void:
	enemy_died.emit(xp_value)
	queue_free()
