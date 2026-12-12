class_name PortraitBox
extends PanelContainer
## Framed pixel portrait of the speaker (WU-408); hidden while it has no texture.

## Portrait scale over the 16x20 figure frame.
const SCALE := 3
## Width the box takes: portrait + frame margins (12 each side) + gap to the text column.
const COLUMN_WIDTH := PixelFigure.SIZE.x * SCALE + 24 + 12

var _rect: TextureRect


func _init(zoom: int = SCALE) -> void:
	var style := UIStyle.panel_style()
	if zoom < SCALE:  # WU-413: a small chip portrait gets a thin frame
		style.set_content_margin_all(3)
	add_theme_stylebox_override("panel", style)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER  # GFX-378: centred beside the name and text
	_zoom = zoom
	_rect = TextureRect.new()
	_rect.custom_minimum_size = Vector2(PixelFigure.SIZE * zoom)
	_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_rect)
	visible = false


## GFX-321: a pack faceset (38x38) draws at integer scale 2 (1 in a small chip), not squeezed into the figure's slot.
const FACE_MIN := 30
const FACE_SCALE := 2

var _zoom := SCALE


func set_portrait(tex: Texture2D) -> void:
	_rect.texture = tex
	visible = tex != null
	var face := is_face(tex)
	if face:  # GFX-378/GFX-391: every pack face sits in the pack's faceset frame at its integer scale
		var frame := face_frame(FACE_SCALE if _zoom >= SCALE else 1)
		if frame != null:
			add_theme_stylebox_override("panel", frame)
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE if face else TextureRect.EXPAND_KEEP_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_SCALE if face else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if face:
		_rect.custom_minimum_size = tex.get_size() * (FACE_SCALE if _zoom >= SCALE else 1)
	else:
		_rect.custom_minimum_size = Vector2(PixelFigure.SIZE * _zoom)


## GFX-384: the pack faceset frame with its 9-slice margins scaled by the face's integer scale.
static func face_frame(scale: int) -> StyleBoxTexture:
	return UIStyle.wood_box("ui_faceset_box", 6.0, 6.0, scale)


static func is_face(tex: Texture2D) -> bool:
	return tex != null and tex.get_size().x >= FACE_MIN


## Width this box takes with its current picture (frame margins and the gap to the text included).
func column_width() -> int:
	return int(_rect.custom_minimum_size.x) + 24 + 12
