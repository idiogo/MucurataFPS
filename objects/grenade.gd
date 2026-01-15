extends RigidBody3D

var explosion_radius := 8.0
var max_damage := 100.0
var min_damage := 10.0
var fuse_time := 2.5
var has_exploded := false

@onready var timer = $FuseTimer
@onready var mesh = $MeshInstance3D

func _ready():
	timer.wait_time = fuse_time
	timer.start()

func _on_fuse_timer_timeout():
	explode()

func explode():
	if has_exploded:
		return
	has_exploded = true

	# Find all enemies in range
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy.has_method("damage"):
			var distance = global_position.distance_to(enemy.global_position)
			if distance <= explosion_radius:
				# Calculate damage based on distance (closer = more damage)
				var damage_factor = 1.0 - (distance / explosion_radius)
				var damage = lerp(min_damage, max_damage, damage_factor)
				enemy.damage(int(damage))

	# Spawn explosion effect
	var explosion = preload("res://objects/explosion.tscn")
	var explosion_instance = explosion.instantiate()
	get_tree().root.add_child(explosion_instance)
	explosion_instance.global_position = global_position

	# Play explosion sound (using enemy_destroy as placeholder)
	Audio.play("sounds/enemy_destroy.ogg")

	queue_free()
