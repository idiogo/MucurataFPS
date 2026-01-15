extends Node3D

@onready var particles = $GPUParticles3D
@onready var light = $OmniLight3D

var lifetime := 1.5
var time := 0.0

func _ready():
	particles.emitting = true

func _process(delta):
	time += delta

	# Fade out light
	if light:
		light.light_energy = lerp(8.0, 0.0, time / lifetime)

	if time >= lifetime:
		queue_free()
