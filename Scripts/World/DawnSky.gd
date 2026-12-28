extends CanvasLayer
## Son bölüm: Poppy yatağına yaklaştıkça gökyüzü geceden sabaha doğru aydınlanır.

@export var start_x := 600.0
@export var end_x := 6000.0
@export var dawn_top := Color("4a4951")
@export var dawn_bottom := Color("a9a6a4")
@export var sun: NodePath
@export var sun_rise := 210.0

var night_top: Color
var night_bottom: Color
var gradient: Gradient
var sun_node: Node2D
var sun_y := 0.0
var amount := 0.0

func _ready() -> void:
	var texture := ($Sky as TextureRect).texture.duplicate() as GradientTexture2D
	gradient = texture.gradient.duplicate()
	texture.gradient = gradient
	($Sky as TextureRect).texture = texture
	night_top = gradient.get_color(0)
	night_bottom = gradient.get_color(gradient.get_point_count() - 1)
	sun_node = get_node_or_null(sun)
	if sun_node:
		sun_y = sun_node.position.y

func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("Player") as Node2D
	if player == null:
		return
	var target := smoothstep(start_x, end_x, player.global_position.x)
	amount = lerpf(amount, target, 1.0 - exp(-delta * 1.5))
	gradient.set_color(0, night_top.lerp(dawn_top, amount * 0.75))
	gradient.set_color(gradient.get_point_count() - 1, night_bottom.lerp(dawn_bottom, amount * 0.6))
	if sun_node:
		sun_node.position.y = sun_y - sun_rise * amount
		sun_node.modulate.a = minf(amount * 1.4, 1.0)
