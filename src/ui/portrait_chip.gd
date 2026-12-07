class_name PortraitChip
extends Control
## GFX-292: a 40x40 framed head-and-shoulders of the player for the HUD status card, cut from the same generated
## figure the world draws (PixelFigure), nearest filter, robe and sash as in the world.

const SIZE := 40
const ZOOM := 3
## The crop of the 16x20 figure frame kept: head and shoulders.
const CROP := Rect2(2, 0, 12, 13)

var _look: Dictionary = {}
var _face: Texture2D  ## GFX-342: the pack face, drawn 1:1 (null = the generated figure)


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Re-reads the player's look (robe, sash, hair) and redraws.
func refresh(c: CharacterData, data: GameData, tint: Color) -> void:
	_look = PlayerLook.of(c, data)
	_face = PlayerLook.face(c)
	set_meta("tint", tint)
	queue_redraw()


func _draw() -> void:
	var tint: Color = get_meta("tint", UIStyle.ACCENT)
	draw_rect(Rect2(0, 0, SIZE, SIZE), Color(0.07, 0.09, 0.13))
	draw_rect(Rect2(1, 1, SIZE - 2, SIZE - 2), tint.darkened(0.55))
	if _face != null:  # GFX-342: the middle 36x36 of the 38x38 face at 1:1, inside the frame
		var fs := _face.get_size()
		draw_texture_rect_region(_face, Rect2(2, 2, SIZE - 4, SIZE - 4), Rect2((fs - Vector2(SIZE - 4, SIZE - 4)) / 2.0, Vector2(SIZE - 4, SIZE - 4)))
	elif not _look.is_empty():
		var tex := PixelFigure.frame(_look, "down", 0)
		var dst := Rect2(CROP.size * -0.5 * ZOOM + Vector2(SIZE, SIZE) * 0.5 + Vector2(0, 1), CROP.size * ZOOM)
		draw_texture_rect_region(tex, dst, CROP)
	draw_rect(Rect2(0, 0, SIZE, SIZE), tint, false, 2.0)
