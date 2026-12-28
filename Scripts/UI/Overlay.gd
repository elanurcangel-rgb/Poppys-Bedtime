class_name Overlay
extends Control
## Panellerin ortak davranışı: yumuşak açılış, ilk butona odak, tek seçim.

@export var first_focus: NodePath
var busy := false
@onready var panel: Control = get_node_or_null("%Panel")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func reveal() -> void:
	busy = false
	modulate.a = 0.0
	show()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, 0.22)
	if panel:
		panel.pivot_offset = panel.size * 0.5
		panel.scale = Vector2(0.94, 0.94)
		tween.tween_property(panel, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var button := get_node_or_null(first_focus) as Control
	if button:
		button.grab_focus.call_deferred()

func conceal() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.14)
	tween.tween_callback(hide)

## Aynı anda iki sahne geçişi başlamasını önler.
func choose(action: Callable) -> void:
	if busy or SceneTransition.transitioning:
		return
	busy = true
	action.call()
