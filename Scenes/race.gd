extends Node2D

@export var horse_scene: PackedScene
@export var horse_count: int = 6
@export var wall_thickness: float = 32.0   # thickness of the walls

var horses: Array = []

enum RaceState {
	READY,
	RUNNING,
	FINISHED
}

var race_state := RaceState.READY


func _ready() -> void:
	_setup_walls()
	_spawn_horses()
	# Don't start yet. Press Space/Enter to begin.


func _input(event: InputEvent) -> void:
	if race_state == RaceState.READY and event.is_action_pressed("ui_accept"):
		start_race()


func start_race() -> void:
	race_state = RaceState.RUNNING
	_start_all_horses()
	print("Race started")


func _setup_walls() -> void:
	var rect = get_viewport_rect()
	var w = rect.size.x
	var h = rect.size.y
	var t = wall_thickness

	var wall_top   = $Walls/WallTop
	var wall_bottom = $Walls/WallBottom
	var wall_left  = $Walls/WallLeft
	var wall_right = $Walls/WallRight

	# --- TOP WALL ---
	wall_top.position = Vector2(w / 2.0, t / 2.0)
	_setup_wall_rect(wall_top, w, t)

	# --- BOTTOM WALL ---
	wall_bottom.position = Vector2(w / 2.0, h - t / 2.0)
	_setup_wall_rect(wall_bottom, w, t)

	# --- LEFT WALL ---
	wall_left.position = Vector2(t / 2.0, h / 2.0)
	_setup_wall_rect(wall_left, t, h)

	# --- RIGHT WALL ---
	wall_right.position = Vector2(w - t / 2.0, h / 2.0)
	_setup_wall_rect(wall_right, t, h)


func _setup_wall_rect(wall: Node2D, width: float, height: float) -> void:
	# Collision
	var cs := wall.get_node("CollisionShape2D") as CollisionShape2D
	var shape := cs.shape as RectangleShape2D
	cs.position = Vector2.ZERO
	shape.extents = Vector2(width / 2.0, height / 2.0)

	# Visual sprite
	var sprite := wall.get_node("Visual") as Sprite2D
	sprite.position = Vector2.ZERO

	if sprite.texture:
		var tex_size: Vector2 = sprite.texture.get_size()
		# Scale so the sprite fills the collision rectangle
		sprite.scale = Vector2(width / tex_size.x, height / tex_size.y)


func _spawn_horses() -> void:
	var horses_parent = $Horses

	var rect = get_viewport_rect()
	var w = rect.size.x
	var h = rect.size.y

	var start_pos = Vector2(w * 0.25, h / 2.0)
	var spacing = 50.0

	horses.clear()

	for i in horse_count:
		var h_node = horse_scene.instantiate()
		h_node.position = start_pos + Vector2(0, (i - horse_count / 2.0) * spacing)
		horses_parent.add_child(h_node)
		horses.append(h_node)


func _start_all_horses() -> void:
	for h_node in horses:
		if h_node.has_method("start"):
			h_node.start()
