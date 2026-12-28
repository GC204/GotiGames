extends Node2D

# The packed Enemy scene, loaded at runtime.
@export var enemy_scene: PackedScene

# How often (in seconds) a new enemy spawns.
@export var spawn_interval: float = 1.5

# Score increases every second the player survives.
var score: int = 0
var game_over: bool = false

func _ready() -> void:
	# Connect the player's die signal to restart the game.
	var player: Node2D = get_node("Player")
	# We don't have a die signal yet; instead we listen via enemy player_hit.

	# Start spawning enemies.
	_spawn_enemy()

	# Start a timer to increase score every second.
	await get_tree().create_timer(1.0).timeout
	if not game_over:
		_score_increment()

func _process(delta: float) -> void:
	if game_over:
		return

	# Score ticks up slowly while alive.
	pass

func _score_increment() -> void:
	if game_over:
		return
	score += 1
	await get_tree().create_timer(1.0).timeout
	_score_increment()

func _spawn_enemy() -> void:
	if game_over:
		return

	# Pick a random spawn point outside the screen bounds.
	var viewport_size: Vector2 = get_viewport_rect().size
	var side: int = randi_range(0, 3)
	var spawn_pos: Vector2

	match side:
		0: # top
			spawn_pos = Vector2(randi_range(0, viewport_size.x), -50)
		1: # bottom
			spawn_pos = Vector2(randi_range(0, viewport_size.x), viewport_size.y + 50)
		2: # left
			spawn_pos = Vector2(-50, randi_range(0, viewport_size.y))
		3: # right
			spawn_pos = Vector2(viewport_size.x + 50, randi_range(0, viewport_size.y))

	# Instance the enemy and add it to the scene.
	var enemy: Node2D = enemy_scene.instantiate()
	enemy.position = spawn_pos
	add_child(enemy)

	# Connect the enemy's player_hit signal to game over.
	enemy.player_hit.connect(_on_player_hit)

	# Schedule the next spawn after a random interval.
	var next_spawn: float = randi_range(spawn_interval * 0.6, spawn_interval * 1.4)
	await get_tree().create_timer(next_spawn).timeout
	_spawn_enemy()

func _on_player_hit() -> void:
	game_over = true
	print("Game Over! Final Score: ", score)
	# Simple game over: reload the main scene after a short delay.
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()
