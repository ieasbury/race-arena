extends CharacterBody2D

@export var speed: float = 250.0
var direction := Vector2.ZERO
var active := false

func _ready():
	randomize()
	# Give a random starting direction
	direction = Vector2.RIGHT.rotated(randf() * TAU)

func start():
	active = true

func stop():
	active = false
	velocity = Vector2.ZERO

func _physics_process(delta):
	if not active:
		return

	velocity = direction * speed
	var collision = move_and_collide(velocity * delta)

	if collision:
		# Bounce off the wall
		direction = direction.bounce(collision.get_normal())
		# Add a little randomness so patterns don’t repeat
		direction = direction.rotated(randf_range(-0.25, 0.25))
