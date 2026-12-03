extends Control
## Небольшой элемент интерфейса: рисует эмблему (и, если задан, флаг из двух цветов) по спецификации.

const Emblem := preload("res://scripts/units/emblem.gd")

var spec: Dictionary = {}
var flag_c1: String = ""
var flag_c2: String = ""


func set_spec(p_spec: Dictionary, p_flag1: String = "", p_flag2: String = "") -> void:
	spec = p_spec
	flag_c1 = p_flag1
	flag_c2 = p_flag2
	queue_redraw()


func _draw() -> void:
	if spec.is_empty():
		return
	var s := minf(size.x, size.y)
	var offset_x := 0.0
	if flag_c1 != "":
		var fh := s * 0.42
		var fr := Rect2(Vector2(0, size.y - fh), Vector2(size.x, fh))
		draw_rect(Rect2(fr.position, Vector2(fr.size.x, fr.size.y * 0.5)), Color(flag_c1))
		draw_rect(Rect2(fr.position + Vector2(0, fr.size.y * 0.5), Vector2(fr.size.x, fr.size.y * 0.5)), Color(flag_c2))
		draw_rect(fr, Color(0, 0, 0, 0.8), false, 1.5)
		s = size.y - fh - 4.0
		offset_x = 0.0
	Emblem.draw_emblem(self, spec, Vector2(size.x * 0.5 + offset_x, s * 0.5 + 2.0), s - 4.0)
