extends CharacterBody2D
class_name Player_sokoban

const tilesize = 32
@onready var ray: RayCast2D = $RayCast2D

var inputs = {
	"up": Vector2.UP,
	"down": Vector2.DOWN,
	"right": Vector2.RIGHT,
	"left": Vector2.LEFT,
}

func _unhandled_input(event: InputEvent) -> void:
	for dir in inputs.keys():
		if event.is_action_pressed(dir):
			move(dir)

func move(dir):
	var vector_pos = inputs[dir] * tilesize
	
	ray.target_position = vector_pos
	ray.force_raycast_update()
	if not ray.is_colliding():
		position += vector_pos
	else:
		var collider = ray.get_collider()
		if collider.is_in_group("box"):
			if collider.can_move(dir):
				position += vector_pos
	animation()
func animation():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.8, 1.2), 0.05)
	tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
	tween.tween_property(self, "scale", Vector2(1, 1), 0.05)
