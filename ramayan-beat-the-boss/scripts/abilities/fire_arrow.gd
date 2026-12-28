extends Ability

@export var duration: float = 3.0       # How long the burn lasts
@export var damage_per_tick: float = 5.0
@export var tick_interval: float = 0.5

func _on_upgraded() -> void:
	damage_per_tick *= 1.5
	duration += 1.0

func _on_activated() -> void:
	# Fire the next bow shot as a fire arrow.
	if player and player.has_method("set_next_shot_fire"):
		player.set_next_shot_fire(true)
