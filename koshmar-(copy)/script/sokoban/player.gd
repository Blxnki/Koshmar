extends CharacterBody2D
class_name Player_sokoban

const tilesize = 32
const SWIPE_THRESHOLD = 10 # ← píxeles mínimos para considerar un swipe

@onready var ray: RayCast2D = $RayCast2D

signal moved

var inputs = {
	"up": Vector2.UP,
	"down": Vector2.DOWN,
	"right": Vector2.RIGHT,
	"left": Vector2.LEFT,
}

var swipe_start: Vector2 = Vector2.ZERO
var is_swiping: bool = false

func _unhandled_input(event: InputEvent) -> void:
	# Controles físicos — se mantienen igual
	for dir in inputs.keys():
		if event.is_action_pressed(dir):
			move(dir)

	# Swipe táctil
	if event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
			is_swiping = true
		else:
			is_swiping = false

	if event is InputEventScreenDrag and is_swiping:
		var swipe_delta = event.position - swipe_start
		if swipe_delta.length() >= SWIPE_THRESHOLD:
			is_swiping = false  # ← evita que se dispare varias veces
			var dir = _get_swipe_direction(swipe_delta)
			if dir != "":
				move(dir)

func _get_swipe_direction(delta: Vector2) -> String:
	if abs(delta.x) > abs(delta.y):
		return "right" if delta.x > 0 else "left"
	else:
		return "down" if delta.y > 0 else "up"

func move(dir):
	var vector_pos = inputs[dir] * tilesize
	ray.target_position = vector_pos
	ray.force_raycast_update()
	if not ray.is_colliding():
		position += vector_pos
		emit_signal("moved")
	else:
		var collider = ray.get_collider()
		if collider.is_in_group("box"):
			if collider.can_move(dir):
				position += vector_pos
				emit_signal("moved")
	animation()

func animation():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.8, 1.2), 0.05)
	tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
	tween.tween_property(self, "scale", Vector2(1, 1), 0.05)
