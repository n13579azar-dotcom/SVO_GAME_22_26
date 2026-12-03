extends Control
## Превью модели подразделения (медленно вращается): тот же рисунок, что и в бою.

const UnitModels := preload("res://scripts/units/unit_models.gd")

var model: String = ""
var radius: float = 20.0
var base_color: Color = Color(0.34, 0.37, 0.26)
var accent: Color = Color("#2f6fed")
var _angle: float = 0.0


func show_type(type_data: Dictionary) -> void:
	model = str(type_data.get("model", ""))
	radius = float(type_data.get("radius", 20.0))
	set_process(model != "")
	queue_redraw()


func _process(delta: float) -> void:
	_angle = fmod(_angle + delta * 0.6, TAU)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.22, 0.30, 0.20))
	if model == "":
		return
	var scale_f := minf(size.x, size.y) / (radius * 4.6)
	set_meta("model_origin", size * 0.5)
	UnitModels.draw_model(self, model, radius * scale_f, _angle, _angle, base_color.lerp(accent, 0.22), accent, 4242, true, float(Time.get_ticks_msec()) * 0.001)
