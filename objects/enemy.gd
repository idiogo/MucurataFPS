extends Node3D

@export var player: Node3D

@onready var raycast = $RayCast
@onready var muzzle_a = $MuzzleA
@onready var muzzle_b = $MuzzleB

var health := 100
var time := 0.0
var target_position: Vector3
var destroyed := false

# When ready, save the initial position

func _ready():
	add_to_group("enemies")
	target_position = position


func _process(delta):
	self.look_at(player.position + Vector3(0, 0.5, 0), Vector3.UP, true)  # Look at player
	target_position.y += (cos(time * 5) * 1) * delta  # Sine movement (up and down)

	time += delta

	position = target_position

# Take damage from player

func damage(amount):
	Audio.play("sounds/enemy_hurt.ogg")
	spawn_blood()

	health -= amount

	if health <= 0 and !destroyed:
		destroy()

# Spawn blood splash effect

func spawn_blood():
	var blood = preload("res://objects/blood.tscn")
	var blood_instance = blood.instantiate()

	blood_instance.play("splash")
	blood_instance.rotation_degrees.z = randf_range(-180, 180)
	blood_instance.scale = Vector3.ONE * randf_range(0.8, 1.5)

	get_tree().root.add_child(blood_instance)
	blood_instance.global_position = global_position + Vector3(
		randf_range(-0.3, 0.3),
		randf_range(-0.2, 0.3),
		randf_range(-0.3, 0.3)
	)

# Destroy the enemy when out of health

func destroy():
	Audio.play("sounds/enemy_destroy.ogg")

	destroyed = true
	queue_free()

# Shoot when timer hits 0

func _on_timer_timeout():
	raycast.force_raycast_update()

	if raycast.is_colliding():
		var collider = raycast.get_collider()

		if collider.has_method("damage"):  # Raycast collides with player
			
			# Play muzzle flash animation(s)

			muzzle_a.frame = 0
			muzzle_a.play("default")
			muzzle_a.rotation_degrees.z = randf_range(-45, 45)

			muzzle_b.frame = 0
			muzzle_b.play("default")
			muzzle_b.rotation_degrees.z = randf_range(-45, 45)

			Audio.play("sounds/enemy_attack.ogg")

			collider.damage(5)  # Apply damage to player
