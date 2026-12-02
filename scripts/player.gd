extends CharacterBody2D

@export var move_speed: float = 210.0

var touch_directions: Dictionary = {
	"up": false,
	"down": false,
	"left": false,
	"right": false
}
var walk_clock: float = 0.0
var facing := Vector2.DOWN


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
		facing = direction
		walk_clock += delta * 10.0
	else:
		walk_clock = lerpf(walk_clock, roundf(walk_clock / TAU) * TAU, delta * 5.0)
	queue_redraw()


func _draw() -> void:
	var moving := velocity.length_squared() > 0.0
	var stride := sin(walk_clock) if moving else 0.0
	var bob := absf(stride) * 2.0 if moving else 0.0

	# Sombra, pernas e botas.
	draw_circle(Vector2(1, 16), 16, Color("#263e32", 0.24))
	draw_line(Vector2(-5, 8 + bob), Vector2(-7 + stride * 3.0, 19 + bob), Color("#6c4938"), 5.0)
	draw_line(Vector2(5, 8 + bob), Vector2(7 - stride * 3.0, 19 + bob), Color("#6c4938"), 5.0)
	draw_line(Vector2(-7 + stride * 3.0, 19 + bob), Vector2(-11 + stride * 3.0, 20 + bob), Color("#3c4038"), 4.0)
	draw_line(Vector2(7 - stride * 3.0, 19 + bob), Vector2(11 - stride * 3.0, 20 + bob), Color("#3c4038"), 4.0)

	# Mochila em couro e casaco de viajante.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -8 + bob), Vector2(-18, -4 + bob), Vector2(-16, 8 + bob),
		Vector2(-10, 12 + bob), Vector2(-7, 0 + bob)
	]), Color("#805a3f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9, -8 + bob), Vector2(0, -12 + bob), Vector2(10, -8 + bob),
		Vector2(13, 5 + bob), Vector2(8, 13 + bob), Vector2(-8, 13 + bob),
		Vector2(-13, 4 + bob)
	]), Color("#54735c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -4 + bob), Vector2(0, -8 + bob), Vector2(8, -4 + bob),
		Vector2(5, 7 + bob), Vector2(-5, 7 + bob)
	]), Color("#789276", 0.9))
	draw_line(Vector2(-11, -2 + bob), Vector2(-16 + stride * 2.0, 8 + bob), Color("#8d6248"), 4.0)
	draw_line(Vector2(11, -2 + bob), Vector2(16 - stride * 2.0, 8 + bob), Color("#8d6248"), 4.0)

	# Gola e lenço ocre.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6, -11 + bob), Vector2(0, -5 + bob), Vector2(7, -11 + bob),
		Vector2(4, -2 + bob), Vector2(-4, -2 + bob)
	]), Color("#d1a15d"))
	draw_line(Vector2(3, -5 + bob), Vector2(8, 2 + bob), Color("#d1a15d"), 3.0)

	# Cabeça, cabelo e rosto.
	draw_circle(Vector2(0, -17 + bob), 10.5, Color("#d6a77f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10, -19 + bob), Vector2(-9, -27 + bob), Vector2(-4, -30 + bob),
		Vector2(5, -29 + bob), Vector2(11, -22 + bob), Vector2(8, -17 + bob),
		Vector2(2, -21 + bob), Vector2(-3, -20 + bob)
	]), Color("#473b31"))
	draw_circle(Vector2(-3.5, -17 + bob), 1.2, Color("#302d29"))
	draw_circle(Vector2(3.5, -17 + bob), 1.2, Color("#302d29"))
	draw_arc(Vector2(0, -14 + bob), 3.0, 0.12, PI - 0.12, 12, Color("#8f5847"), 1.2)
	# Pequeno brilho para separar a silhueta do cenário.
	draw_arc(Vector2(0, -2 + bob), 15.0, PI * 1.08, PI * 1.92, 18, Color("#e7d5ad", 0.72), 1.4)
