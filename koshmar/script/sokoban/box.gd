extends CharacterBody2D
class_name box

const tilesize = 32
@onready var ray: RayCast2D = $RayCast2D

var inputs = {
	"up": Vector2.UP,
	"down": Vector2.DOWN,
	"right": Vector2.RIGHT,
	"left": Vector2.LEFT,
}

func can_move(dir):
	var vector_pos = inputs[dir] * tilesize
	
	ray.target_position = vector_pos
	ray.force_raycast_update()
	if not ray.is_colliding():
		position += vector_pos
		return true
	animation()
	return false

func animation():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.8, 1.2), 0.05)
	tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
	tween.tween_property(self, "scale", Vector2(1, 1), 0.05)
