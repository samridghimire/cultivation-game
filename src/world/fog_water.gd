class_name FogWater
extends Node2D
## GFX-509: dark pool rims and a faint dark fill drawn above the fog sheets, so a bog's water keeps its contrast in fog.

const RIM_COLOR := Color(0.1, 0.17, 0.13, 0.75)
const FILL_COLOR := Color(0.1, 0.2, 0.17, 0.3)

var polys: Array[PackedVector2Array] = []


## The pool outlines to draw (closed polygons in world coordinates); redraws.
func setup(outlines: Array[PackedVector2Array]) -> void:
	polys = outlines
	queue_redraw()


func _draw() -> void:
	for p in polys:
		if p.size() < 3:
			continue
		draw_colored_polygon(p, FILL_COLOR)
		var closed := p.duplicate()
		closed.append(p[0])
		draw_polyline(closed, RIM_COLOR, 2.0)
