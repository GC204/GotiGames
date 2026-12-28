extends Node

# Base class for all player abilities.

@export var ability_name: String = "Ability"
@export var description: String = ""
@export var cooldown: float = 1.0
@export var icon_texture: Texture2D
@export var level: int = 1
@export var max_level: int = 3

# Internal cooldown tracker.
var cooldown_timer: float = 0.0

# Reference to the player node (set when equipped).
var player: Node2D

func _process(delta: float) -> void:
	if cooldown_timer > 0:
		cooldown_timer -= delta

func is_ready() -> bool:
	return cooldown_timer <= 0

func can_upgrade() -> bool:
	return level < max_level

func upgrade() -> bool:
	if can_upgrade():
		level += 1
		_on_upgraded()
		return true
	return false

func _on_upgraded() -> void:
	# Override in subclasses to apply level-up effects.
	pass

func activate() -> bool:
	# Override in subclasses. Returns true if ability was used.
	if not is_ready():
		return false
	cooldown_timer = cooldown
	_on_activated()
	return true

func _on_activated() -> void:
	# Override in subclasses.
	pass

func get_cooldown_remaining() -> float:
	return max(0, cooldown_timer)

func get_cooldown_progress() -> float:
	if cooldown <= 0:
		return 1.0
	return clamp(1.0 - (cooldown_timer / cooldown), 0.0, 1.0)
