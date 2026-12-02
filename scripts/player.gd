extends CharacterBody2D

@export var move_speed: float = 210.0

var touch_directions: Dictionary = {
	"up": false,
	"down": false,
	"left": false,
	"right": false
}
var walk_clock: float = 0.0

func set_touch_direction(direction: String, pressed: bool) -> void:
	if touch_directions.has(direction):
		touch_directions[direction] = pressed

func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.y += 1.0
	if touch_directions["left"]:
		direction.x -= 1.0
	if touch_directions["right"]:
		direction.x += 1.0
	if touch_directions["up"]:
		direction.y -= 1.0
	if touch_directions["down"]:
		direction.y += 1.0
	direction = direction.normalized()
	velocity = direction * move_speed
	move_and_slide()
	if direction.length_squared() > 0.0:
		walk_clock += delta * 10.0
		queue_redraw()

func _draw() -> void:
	var bob := sin(walk_clock) * 1.5 if velocity.length_squared() > 0.0 else 0.0
	draw_circle(Vector2(0, 10), 14, Color("#000000", 0.16))
	draw_circle(Vector2(0, 1 + bob), 12, Color("#b76e50"))
	draw_circle(Vector2(0, -9 + bob), 9, Color("#e7bd91"))
	draw_arc(Vector2(0, -9 + bob), 9, PI * 0.12, PI * 0.88, 12, Color("#493b35"), 3.0)
	draw_circle(Vector2(-3, -10 + bob), 1.2, Color("#302d29"))
	draw_circle(Vector2(3, -10 + bob), 1.2, Color("#302d29"))
	draw_line(Vector2(0, 10 + bob), Vector2(0, 16 + bob), Color("#574f45"), 2.0)
