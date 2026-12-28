extends Ability

@export var projectile_scene: PackedScene
@export var projectile_speed: float = 600.0
@export var projectile_damage: float = 10.0
@export var projectile_range: float = 500.0
@export var shot_cooldown: float = 0.5

var last_shot_time: float = 0.0

func _on_upgraded() -> void:
	projectile_damage *= 1.5
	shot_cooldown *= 0.8

func _on_activated() -> void:
	# Bow shot is auto-fired by the player, not manually activated.
	pass

func try_shoot(aim_direction: Vector2) -> bool:
	if not player:
		return false
	var now = Time.get_ticks_msec() / 1000.0
	if now - last_shot_time < shot_cooldown:
		return false
	last_shot_time = now

	# Spawn projectile.
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		projectile.position = player.position
		projectile.global_position = player.global_position
		var dir = aim_direction.normalized()
		# Store data on projectile for movement.
		projectile.set("velocity", dir * projectile_speed)
		projectile.set("damage", projectile_damage * (1.0 + 0.5 * (level - 1)))
		projectile.set("range", projectile_range)
		projectile.set("start_pos", player.global_position)
		get_tree().get_root().add_child(projectile)
		return true
	return false
