extends Area2D

# Base enemy class with stats for different types.

# Emitted when the enemy touches the player.
signal player_hit

# Emitted when the enemy dies (with XP amount).
signal enemy_died(xp_amount: int)

# Enemy type: "soldier", "archer", "brute", "boss"
@export var enemy_type: String = "soldier"

# Stats (overridden by subtype scenes).
@export var speed: float = 100.0
@export var health: float = 1.0
@export var max_health: float = 1.0
@export var damage: float = 10.0
@export var xp_value: int = 10
@export var score_value: int = 10
@export var attack_cooldown: float = 1.0
@export var attack_range: float = 30.0

# Internal timers.
var attack_timer: float = 0.0

# Reference to the player node.
var player: Node2D

# Sound nodes.
var spawn_sound: AudioStreamPlayer
var hit_sound: AudioStreamPlayer

func _ready() -> void:
	player = get_node_or_null("/root/Main/Player")
	spawn_sound = get_node_or_null("SpawnSound")
	hit_sound = get_node_or_null("HitSound")

	if spawn_sound:
		spawn_sound.play()

	body_entered.connect(_on_body_entered)

	max_health = health

func _physics_process(delta: float) -> void:
	if player:
		var direction = (player.position - position).normalized()
		position += direction * speed * delta

		# Flip sprite to face player.
	var animated_sprite = get_node_or_null("AnimatedSprite2D")
	if animated_sprite:
		var dir = player.position - position
		if dir.x < 0:
			animated_sprite.flip_h = true
		elif dir.x > 0:
			animated_sprite.flip_h = false

	# Attack cooldown.
	if attack_timer > 0:
		attack_timer -= delta

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and attack_timer <= 0:
		if hit_sound:
			hit_sound.play()
		# Deal damage to player via take_damage if available.
		if body.has_method("take_damage"):
			body.take_damage(damage)
		attack_timer = attack_cooldown
		player_hit.emit()

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		_die()

func _die() -> void:
	enemy_died.emit(xp_value)
	queue_free()

func get_type() -> String:
	return enemy_type
