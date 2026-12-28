extends Node2D

# The packed Enemy scene, loaded at runtime.
@export var enemy_scene: PackedScene

# How often (in seconds) a new enemy spawns.
@export var spawn_interval: float = 1.5

# Score increases every second the player survives.
var score: int = 0
var game_over: bool = false

# Reference to the HUD node.
var hud: CanvasLayer

# Reference to the score sound.
var score_sound: AudioStreamPlayer

# Reference to progression node.
var progression: Progression

func _ready() -> void:
	# Instantiate the HUD scene from code.
	hud = hud_scene.instantiate()
	add_child(hud)

	# Get or create progression node.
	progression = get_node_or_null("Progression")
	if not progression:
		progression = Progression.new()
		add_child(progression)
		progression.name = "Progression"

	# Initialize HUD.
	hud.set_score(score)
	hud.set_level(progression.get_level())
	hud.set_xp(progression.get_xp(), progression.get_xp_required())

	# Connect progression signals.
	progression.level_up.connect(_on_level_up)
	progression.xp_changed.connect(_on_xp_changed)

	# Start spawning enemies.
	_spawn_enemy()

	# Start XP timer (1 XP per second while alive).
	await get_tree().create_timer(1.0).timeout
	if not game_over:
		_gain_xp(1)

# The packed HUD scene, loaded at runtime.
@export var hud_scene: PackedScene

func _gain_xp(amount: int) -> void:
	if game_over:
		return
	progression.add_xp(amount)
	score += amount
	hud.set_score(score)

func _score_increment() -> void:
	if game_over:
		return
	_gain_xp(1)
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
	enemy.add_to_group("enemies")
	add_child(enemy)

	# Connect the enemy's player_hit signal to game over.
	enemy.player_hit.connect(_on_player_hit)

	# Connect enemy death to XP award.
	enemy.enemy_died.connect(func(amount: int):
		_gain_xp(amount)
		score += amount * 2
		hud.set_score(score)
	)

	# Schedule the next spawn after a random interval.
	var next_spawn: float = randi_range(spawn_interval * 0.6, spawn_interval * 1.4)
	await get_tree().create_timer(next_spawn).timeout
	_spawn_enemy()

func _on_player_hit() -> void:
	game_over = true
	hud.show_game_over(score)
	print("Game Over! Final Score: ", score)

	# Wait for a short delay then reload the scene.
	await get_tree().create_timer(3.0).timeout
	get_tree().reload_current_scene()

func _on_level_up(new_level: int) -> void:
	hud.set_level(new_level)
	hud.set_xp(progression.get_xp(), progression.get_xp_required())
	print("Level up! Reached level: ", new_level)

func _on_xp_changed(current: int, required: int) -> void:
	hud.set_xp(current, required)
