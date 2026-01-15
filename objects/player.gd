extends CharacterBody3D

@export_subgroup("Properties")
@export var movement_speed = 5
@export_range(0, 100) var number_of_jumps:int = 2
@export var jump_strength = 8

@export_subgroup("Weapons")
@export var weapons: Array[Weapon] = []

var weapon: Weapon
var weapon_index := 0

# Weapon slots: 1 = primary gun, 2 = grenade
var current_slot := 1
var grenade_count := 3
var grenade_throw_force := 15.0
var grenade_cooldown_time := 0.5
var can_throw_grenade := true

var mouse_sensitivity = 700
var gamepad_sensitivity := 0.075

var default_fov := 80.0
var zoom_fov := 40.0
var is_aiming := false

# Breathing sway
var breath_time := 0.0
var breath_intensity := 0.0008
var breath_speed := 0.8

# Aimed shot precision
var aim_max_distance := 100.0
var aim_spread := 0.05

var mouse_captured := true

var movement_velocity: Vector3
var rotation_target: Vector3

var input_mouse: Vector2

var health:int = 100
var gravity := 0.0

var previously_floored := false

var jumps_remaining:int

var container_offset = Vector3(1.2, -1.1, -2.75)

var tween:Tween

signal health_updated
signal weapon_slot_changed(slot: int, grenade_count: int)

@onready var camera = $Head/Camera
@onready var raycast = $Head/Camera/RayCast
@onready var muzzle = $Head/Camera/SubViewportContainer/SubViewport/CameraItem/Muzzle
@onready var container = $Head/Camera/SubViewportContainer/SubViewport/CameraItem/Container
@onready var sound_footsteps = $SoundFootsteps
@onready var blaster_cooldown = $Cooldown
@onready var grenade_cooldown = $GrenadeCooldown

@export var crosshair:TextureRect
@export var scope_overlay:ColorRect
@export var weapon_selector:Control

# Functions

func _ready():

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	weapon = weapons[weapon_index] # Weapon must never be nil
	initiate_change_weapon(weapon_index)

	# Initialize weapon slot
	weapon_slot_changed.emit(current_slot, grenade_count)

func _process(delta):
	
	# Handle functions
	
	handle_controls(delta)
	handle_gravity(delta)
	
	# Movement
	
	var applied_velocity: Vector3
	
	movement_velocity = transform.basis * movement_velocity # Move forward
	
	applied_velocity = velocity.lerp(movement_velocity, delta * 10)
	applied_velocity.y = -gravity
	
	velocity = applied_velocity
	move_and_slide()
	
	# Rotation 
	container.position = lerp(container.position, container_offset - (basis.inverse() * applied_velocity / 30), delta * 10)
	
	# Movement sound
	
	sound_footsteps.stream_paused = true
	
	if is_on_floor():
		if abs(velocity.x) > 1 or abs(velocity.z) > 1:
			sound_footsteps.stream_paused = false
	
	# Landing after jump or falling
	
	camera.position.y = lerp(camera.position.y, 0.0, delta * 5)
	
	if is_on_floor() and gravity > 1 and !previously_floored: # Landed
		Audio.play("sounds/land.ogg")
		camera.position.y = -0.1
	
	previously_floored = is_on_floor()

	# Zoom (aiming)

	var target_fov = zoom_fov if is_aiming else default_fov
	camera.fov = lerp(camera.fov, target_fov, delta * 10)

	# Scope overlay
	var target_opacity = 1.0 if is_aiming else 0.0
	var current_opacity = scope_overlay.material.get_shader_parameter("opacity")
	scope_overlay.material.set_shader_parameter("opacity", lerp(current_opacity, target_opacity, delta * 12))

	# Hide crosshair when using scope
	crosshair.modulate.a = 1.0 - scope_overlay.material.get_shader_parameter("opacity")

	# Breathing sway (only when aiming)

	if is_aiming:
		breath_time += delta * breath_speed
		var sway_x = sin(breath_time) * breath_intensity
		var sway_y = sin(breath_time * 0.7) * breath_intensity * 0.5
		camera.rotation.x += sway_x
		camera.rotation.z = sway_y
	else:
		breath_time = 0.0
		camera.rotation.z = lerp(camera.rotation.z, 0.0, delta * 10)

	# Falling/respawning

	if position.y < -10:
		get_tree().reload_current_scene()

# Mouse movement

func _input(event):
	if event is InputEventMouseMotion and mouse_captured:
		input_mouse = event.relative / mouse_sensitivity
		handle_rotation(event.relative.x, event.relative.y, false)

func handle_controls(delta):

	# Mouse capture

	if Input.is_action_just_pressed("mouse_capture_exit"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		mouse_captured = false
		input_mouse = Vector2.ZERO

	if Input.is_action_just_pressed("mouse_capture") and !mouse_captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		mouse_captured = true
		return # Don't shoot on the click that captures mouse

	# Movement
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	movement_velocity = Vector3(input.x, 0, input.y).normalized() * movement_speed

	# Handle Controller Rotation
	var rotation_input := Input.get_vector("camera_right", "camera_left", "camera_down", "camera_up")
	if rotation_input:
		handle_rotation(rotation_input.x, rotation_input.y, true, delta)

	# Shooting or throwing grenade (only when mouse is captured)

	if mouse_captured:
		if current_slot == 1:
			action_shoot()
		elif current_slot == 2:
			action_throw_grenade()

	# Jumping

	if Input.is_action_just_pressed("jump"):

		if jumps_remaining:
			action_jump()

	# Weapon slot switching (1 = gun, 2 = grenade)

	if Input.is_action_just_pressed("weapon_slot_1") and current_slot != 1:
		current_slot = 1
		weapon_slot_changed.emit(current_slot, grenade_count)
		Audio.play("sounds/weapon_change.ogg")

	if Input.is_action_just_pressed("weapon_slot_2") and current_slot != 2:
		current_slot = 2
		weapon_slot_changed.emit(current_slot, grenade_count)
		Audio.play("sounds/weapon_change.ogg")

	# Weapon toggle (E key) - only toggles between guns
	action_weapon_toggle()

	# Aiming (zoom) - only for guns
	is_aiming = Input.is_action_pressed("aim") and current_slot == 1

# Camera rotation

func handle_rotation(xRot: float, yRot: float, isController: bool, delta: float = 0.0):
	if isController:
		rotation_target -= Vector3(-yRot, -xRot, 0).limit_length(1.0) * gamepad_sensitivity
		rotation_target.x = clamp(rotation_target.x, deg_to_rad(-90), deg_to_rad(90))
		camera.rotation.x = lerp_angle(camera.rotation.x, rotation_target.x, delta * 25)
		rotation.y = lerp_angle(rotation.y, rotation_target.y, delta * 25)
	else:
		rotation_target += (Vector3(-yRot, -xRot, 0) / mouse_sensitivity)
		rotation_target.x = clamp(rotation_target.x, deg_to_rad(-90), deg_to_rad(90))
		camera.rotation.x = rotation_target.x;
		rotation.y = rotation_target.y;
	
# Handle gravity

func handle_gravity(delta):
	gravity += 20 * delta
	
	if gravity > 0 and is_on_floor():
		
		jumps_remaining = number_of_jumps
		gravity = 0

# Jumping

func action_jump():	
	Audio.play("sounds/jump_a.ogg, sounds/jump_b.ogg, sounds/jump_c.ogg")
	gravity = -jump_strength	
	jumps_remaining -= 1

# Shooting

func action_shoot():
	
	if Input.is_action_pressed("shoot"):
	
		if !blaster_cooldown.is_stopped(): return # Cooldown for shooting
		
		Audio.play(weapon.sound_shoot)
		
		# Set muzzle flash position, play animation
		
		muzzle.play("default")
		
		muzzle.rotation_degrees.z = randf_range(-45, 45)
		muzzle.scale = Vector3.ONE * randf_range(0.40, 0.75)
		muzzle.position = container.position - weapon.muzzle_position
		
		blaster_cooldown.start(weapon.cooldown)
		
		# Shoot the weapon, amount based on shot count
		# When aiming: precision shot with longer range and minimal spread

		var current_spread = aim_spread if is_aiming else weapon.spread
		var current_distance = aim_max_distance if is_aiming else weapon.max_distance

		for n in weapon.shot_count:

			raycast.target_position.x = randf_range(-current_spread, current_spread)
			raycast.target_position.y = randf_range(-current_spread, current_spread)
			raycast.target_position.z = -current_distance

			raycast.force_raycast_update()
			
			if !raycast.is_colliding(): continue # Don't create impact when raycast didn't hit
			
			var collider = raycast.get_collider()
			
			# Hitting an enemy
			
			if collider.has_method("damage"):
				collider.damage(weapon.damage)
			
			# Creating an impact animation
			
			var impact = preload("res://objects/impact.tscn")
			var impact_instance = impact.instantiate()
			
			impact_instance.play("shot")
			
			get_tree().root.add_child(impact_instance)
			
			impact_instance.position = raycast.get_collision_point() + (raycast.get_collision_normal() / 10)
			impact_instance.look_at(camera.global_transform.origin, Vector3.UP, true)
			
		container.position.z += 0.25 # Knockback of weapon visual
		camera.rotation.x += 0.025 # Knockback of camera
		movement_velocity += Vector3(0, 0, weapon.knockback) # Knockback

# Throw grenade

func action_throw_grenade():

	if Input.is_action_just_pressed("shoot"):

		if grenade_count <= 0:
			return

		if !can_throw_grenade:
			return

		can_throw_grenade = false
		grenade_cooldown.start(grenade_cooldown_time)

		grenade_count -= 1
		weapon_slot_changed.emit(current_slot, grenade_count)

		# Spawn grenade
		var grenade = preload("res://objects/grenade.tscn")
		var grenade_instance = grenade.instantiate()

		get_tree().root.add_child(grenade_instance)

		# Position grenade in front of camera
		grenade_instance.global_position = camera.global_position + (-camera.global_transform.basis.z * 1.0)

		# Apply throw force in camera direction with slight upward arc
		var throw_direction = -camera.global_transform.basis.z + Vector3(0, 0.3, 0)
		grenade_instance.linear_velocity = throw_direction.normalized() * grenade_throw_force

		Audio.play("sounds/weapon_change.ogg")

func _on_grenade_cooldown_timeout():
	can_throw_grenade = true

# Toggle between available weapons (listed in 'weapons')

func action_weapon_toggle():
	
	if Input.is_action_just_pressed("weapon_toggle"):
		
		weapon_index = wrap(weapon_index + 1, 0, weapons.size())
		initiate_change_weapon(weapon_index)
		
		Audio.play("sounds/weapon_change.ogg")

# Initiates the weapon changing animation (tween)

func initiate_change_weapon(index):
	
	weapon_index = index
	
	tween = get_tree().create_tween()
	tween.set_ease(Tween.EASE_OUT_IN)
	tween.tween_property(container, "position", container_offset - Vector3(0, 1, 0), 0.1)
	tween.tween_callback(change_weapon) # Changes the model

# Switches the weapon model (off-screen)

func change_weapon():
	
	weapon = weapons[weapon_index]

	# Step 1. Remove previous weapon model(s) from container
	
	for n in container.get_children():
		container.remove_child(n)
	
	# Step 2. Place new weapon model in container
	
	var weapon_model = weapon.model.instantiate()
	container.add_child(weapon_model)
	
	weapon_model.position = weapon.position
	weapon_model.rotation_degrees = weapon.rotation
	
	# Step 3. Set model to only render on layer 2 (the weapon camera)
	
	for child in weapon_model.find_children("*", "MeshInstance3D"):
		child.layers = 2
		
	# Set weapon data
	
	raycast.target_position = Vector3(0, 0, -1) * weapon.max_distance
	crosshair.texture = weapon.crosshair

func damage(amount):
	
	health -= amount
	health_updated.emit(health) # Update health on HUD
	
	if health < 0:
		get_tree().reload_current_scene() # Reset when out of health
