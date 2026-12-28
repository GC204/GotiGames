extends Node2D

# Enemy variant scenes (weighted spawn).
@export var enemy_soldier: PackedScene
@export var enemy_archer: PackedScene
@export var enemy_brute: PackedScene
@export var enemy_boss: PackedScene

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

# Track how many enemies killed (for boss milestones).
var enemies_killed: int = 0

# Reference to LevelUpUI node.
var level_up_ui: Control

# Weighted spawn table: [scene, weight]
var spawn_table: Array = []

# The packed HUD scene, loaded at runtime.
@export var hud_scene: PackedScene

# The packed LevelUpUI scene, loaded at runtime.
@export var level_up_ui_scene: PackedScene

func _ready() -> void:
	# Instantiate the HUD scene from code.
	hud = hud_scene.instantiate()
	add_child(hud)

	# Instantiate LevelUpUI from code.
	level_up_ui = level_up_ui_scene.instantiate()
	add_child(level_up_ui)
	level_up_ui.ability_chosen.connect(_on_ability_chosen)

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

	# Build weighted spawn table.
	_build_spawn_table()

	# Start spawning enemies.
	_spawn_enemy()

	# Start XP timer (1 XP per second while alive).
	await get_tree().create_timer(1.0).timeout
	if not game_over:
		_score_increment()

func _build_spawn_table() -> void:
	spawn_table = []
	if enemy_soldier:
		spawn_array_append(enemy_soldier, 50)
	if enemy_archer:
		spawn_array_append(enemy_archer, 25)
	if enemy_brute:
		spawn_array_append(enemy_brute, 15)
	if enemy_boss:
		spawn_array_append(enemy_boss, 5)

func spawn_array_append(scene: PackedScene, weight: int) -> void:
	var entry = {}
	entry["scene"] = scene
	entry["weight"] = weight
	spawn_table.append(entry)

func _pick_enemy_scene() -> PackedScene:
	if spawn_table.is_empty():
		return enemy_soldier

	# Weighted random selection.
	var total_weight: int = 0
	for entry in spawn_table:
		total_weight += entry["weight"]

	var roll: int = randi_range(0, total_weight - 1)
	var running: int = 0
	for entry in spawn_table:
		running += entry["weight"]
		if roll < running:
			return entry["scene"]

	return enemy_soldier

func _should_spawn_boss() -> bool:
	# Boss spawns every 10 enemies killed.
	if enemy_boss and enemies_killed > 0 and enemies_killed % 10 == 0:
		return true
	return false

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

	# Pick enemy scene (boss every 10 kills).
	var scene: PackedScene = _pick_enemy_scene()
	if _should_spawn_boss() and enemy_boss:
		scene = enemy_boss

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
	var enemy: Node2D = scene.instantiate()
	enemy.position = spawn_pos
	enemy.add_to_group("enemies")
	add_child(enemy)

	# Connect the enemy's player_hit signal to game over.
	enemy.player_hit.connect(_on_player_hit)

	# Connect enemy death to XP award and kill tracking.
	enemy.enemy_died.connect(func(amount: int):
		enemies_killed += 1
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
	# Pause the game and show the level-up UI.
	get_tree().paused = true
	level_up_ui.show_level_up(new_level)
	hud.set_level(new_level)
	hud.set_xp(progression.get_xp(), progression.get_xp_required())
	print("Level up! Reached level: ", new_level)

func _on_xp_changed(current: int, required: int) -> void:
	hud.set_xp(current, required)

func _on_ability_chosen(ability_name: String) -> void:
	# Resume the game.
	get_tree().paused = false
	print("Ability chosen: ", ability_name)

	# Apply the ability upgrade.
	if ability_name == "Bow Shot":
		var bow = get_node_or_null("Player/BowShot")
		if bow:
			bow.upgrade()
	elif ability_name == "Fire Arrow":
		var fire = get_node_or_null("Player/FireArrow")
		if fire:
			fire.upgrade()
	elif ability_name == "Dash":
		print("Dash ability unlocked (placeholder)")
	elif ability_name == "Arrow Rain":
		print("Arrow Rain ability unlocked (placeholder)")
