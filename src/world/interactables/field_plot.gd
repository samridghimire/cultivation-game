extends Interactable
## A rentable village field (FARM-001): rent it, plant a carried herb, harvest when ripe.
## The rules and numbers live in FieldPlots and the place's regions.json entry.


func get_options() -> Array[Dictionary]:
	var data := GameState.data
	var place := FieldPlots.place_def(data, GameState.current_region)
	if place.is_empty():
		return []
	var plot_key := FieldPlots.key(GameState.current_region, place)
	var today := GameClock.total_days
	var info := "\n".join(FieldPlots.describe(GameState.player, data, place, plot_key, today))
	var weather := Weather.of(data, GameState.current_region, today)
	var dry := FieldPlots.dry_note(GameState.player, place, plot_key, today, weather)
	if dry != "":
		info = dry + "\n" + info
	var options: Array[Dictionary] = []
	var rent_reason := FieldPlots.check_rent(GameState.player, place, plot_key, today)
	var rent_label := "Rent the field (%d stones, %s)" % [int(place["rent"]), Calendar.format_duration(int(place["rent_days"]))]
	options.append({"label": rent_label, "description": info, "action": GameState.rent_field, "disabled": rent_reason != "", "reason": rent_reason, "keep_open": true})
	for item_id in FieldPlots.plantable(place):
		if GameState.player.item_count(item_id) < 1:
			continue
		var reason := FieldPlots.check_plant(GameState.player, data, place, plot_key, item_id, today)
		var name := String(data.items.get(item_id, {}).get("name", item_id))
		var note := FieldPlots.season_note(place, item_id)
		var label := "Plant %s" % name if FieldPlots.in_season(place, item_id, today) or note == "" else "Plant %s (%s)" % [name, note]
		options.append({"label": label, "description": info, "action": GameState.plant_field.bind(item_id), "disabled": reason != "", "reason": reason, "keep_open": true})
	var water_reason := FieldPlots.check_water(GameState.player, place, plot_key, today, weather)
	options.append({"label": "Water the field", "icon": HudIcons.tool_glyph("watering_can"), "description": info, "action": GameState.water_field, "disabled": water_reason != "", "reason": water_reason, "keep_open": true})
	var nourish_reason := FieldPlots.check_nourish(GameState.player, GameState.data, place, plot_key, today)
	options.append({"label": "Nourish with qi (%s qi)" % Text.qi_amount(FieldPlots.nourish_cost(place, GameState.player, GameState.data)), "description": info, "action": GameState.nourish_field, "disabled": nourish_reason != "", "reason": nourish_reason, "keep_open": true})
	if int(place.get("expand_cost", 0)) > 0 and not bool(GameState.player.field_plots.get(plot_key, {}).get("expanded", false)):
		var expand_reason := FieldPlots.check_expand(GameState.player, place, plot_key, today)
		options.append({"label": "Enlarge the field (%d stones, %d plots)" % [int(place["expand_cost"]), int(place["max_plots"])], "icon": HudIcons.tool_glyph("hoe"), "description": info, "action": GameState.expand_field, "disabled": expand_reason != "", "reason": expand_reason, "keep_open": true})
	for crop: Dictionary in GameState.player.field_plots.get(plot_key, {}).get("crops", []):
		if int(crop["days_left"]) <= 0:
			options.append({"label": "Harvest", "description": info, "action": GameState.harvest_field, "keep_open": true})
			break
	return options


func _on_days_advanced(_days: int) -> void:
	queue_redraw()


func _ready() -> void:
	super()
	EventBus.player_changed.connect(queue_redraw)
	GameClock.days_advanced.connect(_on_days_advanced)


## GFX-484: a woodcutter's clearing (`clearing: true` on the place) gets trodden earth, stumps, log piles and a chopping block round the bed.
func _draw_art_underlay() -> void:
	var place := FieldPlots.place_def(GameState.data, GameState.current_region)
	if place.is_empty() or not bool(place.get("clearing", false)):
		return
	var rect := Rect2(-size / 2.0, size)
	PlaceArt.draw_clearing_patch(self, rect, hash(display_name))
	var avoid: Array = []
	for p: Array in GameState.data.regions.get(GameState.current_region, {}).get("map", {}).get("paths", []):
		avoid.append(Rect2(float(p[0]) - position.x, float(p[1]) - position.y, float(p[2]), float(p[3])))
	var no_snow := bool(GameState.data.regions.get(GameState.current_region, {}).get("map", {}).get("no_snow", false))
	var snowy := not no_snow and Calendar.season_of(GameClock.total_days) == "Winter"
	for s: Dictionary in PlaceArt.clearing_spots(rect, avoid):
		var pos: Vector2 = s["pos"]
		PlaceArt.contact_shadow(self, pos, (s["px"] as Vector2).x * 0.6)
		draw_texture_rect(s["tex"], s["rect"], false, Color.WHITE if String(s["key"]).begins_with("clearing_stump") else PlaceArt.WOOD_TINT)
		if snowy and String(s["key"]).begins_with("clearing_stump"):  # GFX-486: a snow cap on the cut top
			var cap := PlaceArt.stump_snow_cap(s["rect"])
			var pts := PackedVector2Array()
			for i in 16:
				pts.append(cap.get_center() + Vector2.from_angle(TAU * i / 16.0) * cap.size / 2.0)
			draw_colored_polygon(pts, Color("e8eef2"))


## Soil by state (bare tilled / rented with a rope marker), a plant per crop by growth stage, frost in a frozen season.
func draw_generated_art() -> bool:
	var rect := Rect2(-size / 2.0, size)
	var place := FieldPlots.place_def(GameState.data, GameState.current_region)
	var plot_key := FieldPlots.key(GameState.current_region, place) if not place.is_empty() else ""
	var today := GameClock.total_days
	var rented := not place.is_empty() and GameState.player != null and FieldPlots.rented(GameState.player, plot_key, today)
	var crops_now: Array = GameState.player.field_plots.get(plot_key, {}).get("crops", []) if not place.is_empty() and GameState.player != null else []
	var stage := -1  # GFX-143: the plot's most advanced crop (empty = bare furrows)
	for crop: Dictionary in crops_now:
		stage = maxi(stage, FieldPlots.growth_stage(int(crop["days_left"]), FieldPlots.crop_total_days(place, String(crop["item"]))))
	var no_snow := bool(GameState.data.regions.get(GameState.current_region, {}).get("map", {}).get("no_snow", false))
	var season := Calendar.season_of(GameClock.total_days)
	var lay := Scenery.plot_layout(rect, hash("%s|%s" % [plot_key, size]), season, stage, no_snow)
	var soil := color if rented else color.lightened(0.12)
	var outline: PackedVector2Array = lay["outline"]
	var hoe_drawn := false  # GFX-389b: the hoe leans on the bed in either branch, once
	var pack_soil := PlaceArt.soil_texture("field_soil", bool(lay["snow"]))  # GFX-347: pack earth; rented plots get darker furrows
	if pack_soil != null:
		PlaceArt.draw_soil(self, rect, pack_soil, bool(lay["snow"]), hash(plot_key), "field_soil")
		if rented:
			draw_rect(rect, Color(0.3, 0.18, 0.08, 0.18))
		if not PlaceArt.soil_rim_fits(rect, pack_soil):  # GFX-360/371: a small bed gets no soil rim, so it shows its own dark rows
			_draw_tilled_marks(rect, hash(plot_key), bool(lay["snow"]))
			_draw_hoe(rect)
			hoe_drawn = true
	else:
		draw_colored_polygon(outline, soil.darkened(0.15))
	var vertical: bool = lay["vertical"]
	for row: Dictionary in lay["rows"]:
		var band: Rect2 = row["rect"]
		if pack_soil != null:
			pass  # GFX-352: the dirt tile carries its own furrows
		else:
			draw_rect(band, soil.darkened(0.4) if bool(row["dark"]) else soil.lightened(0.05))
		if pack_soil == null and bool(row["dark"]) and bool(lay["snow"]):  # GFX-354: pack soil draws its own short drifts
			draw_rect(band.grow_individual(0, -1, 0, -1) if not vertical else band.grow_individual(-1, 0, -1, 0), Color(0.92, 0.96, 1.0, 0.8))
	var closed := outline.duplicate()
	closed.append(outline[0])
	if pack_soil != null:
		closed = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y), rect.position])
	if pack_soil == null:  # GFX-371: pack soil has its own edge, no dark outline round it
		draw_polyline(closed, Color(0.16, 0.11, 0.07), 2.0)
	for strip: Rect2 in lay["border"]:  # a low wattle fence on one or two sides only
		draw_rect(strip, Color("7a5a38"))
		draw_rect(Rect2(strip.position, Vector2(strip.size.x, 1.0)) if strip.size.x > strip.size.y else Rect2(strip.position, Vector2(1.0, strip.size.y)), Color("a8814e"))
		if bool(lay["snow"]):
			draw_rect(Rect2(strip.position, Vector2(strip.size.x, 1.0)) if strip.size.x > strip.size.y else Rect2(strip.position, Vector2(1.0, strip.size.y)), Color(0.94, 0.97, 1.0))
	if bool(GameState.data.regions.get(GameState.current_region, {}).get("map", {}).get("yards", false)) and size.x <= 100.0:
		_draw_fence(rect, bool(lay["snow"]))  # GFX-383: a village's small bed is fenced round
		if not hoe_drawn:
			_draw_hoe(rect)
	var cstyle: String = lay["crop_style"]
	var ccolor: Color = lay["crop_color"]
	var ch := {"sprout": 3.0, "young": 5.0, "leafy": 7.0, "ripe": 8.0}.get(cstyle, 0.0) as float
	var cn := 0
	for p: Vector2 in lay["crops"]:
		cn += 1
		if PlaceArt.crop_sprite(cstyle)["tex"] != null:  # GFX-352: pack plants per growth stage, one per tile column
			if PlaceArt.crop_kept(p, rect.position, cn):
				PlaceArt.draw_crop(self, p + Vector2(0, 3), cstyle)
			continue
		draw_rect(Rect2(p + Vector2(-1.5, -ch), Vector2(3, ch)), ccolor)
		draw_rect(Rect2(p + Vector2(-1.5, -ch), Vector2(3, 1.5)), ccolor.lightened(0.25))
	if rented:  # rope marker at the corners
		var rope := Color("c9b27a")
		for corner in [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]:
			draw_rect(Rect2(corner - Vector2(2, 2), Vector2(4, 4)), rope)
	if pack_soil == null and (FieldPlots.is_frozen(place, GameClock.total_days) if not place.is_empty() else false):
		draw_rect(rect, Color(0.8, 0.9, 1.0, 0.2))
	return true


## GFX-375: a small bed's hand-tilled look: short uneven furrows that stop short of the edges, clods, weed tufts and a
## hoe leaning on the fence corner (a procedural hoe: the pack has no tool sprite).
func _draw_tilled_marks(rect: Rect2, seed: int, snow: bool) -> void:
	var marks := PlaceArt.tilled_marks(rect, seed)
	for r: Rect2 in marks["rows"]:
		draw_rect(r, Color(0.25, 0.15, 0.07, 0.5))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 1.0)), Color(0.62, 0.46, 0.3, 0.35))
	for c: Rect2 in marks["clods"]:
		draw_rect(c, Color(0.4, 0.28, 0.16))
		draw_rect(Rect2(c.position, Vector2(c.size.x, 1.0)), Color(0.58, 0.44, 0.28))
	for w: Vector2 in marks["weeds"]:
		var wc := Color(0.7, 0.78, 0.8) if snow else Color(0.36, 0.55, 0.24)
		draw_line(w, w + Vector2(-2, -4), wc, 1.0)
		draw_line(w, w + Vector2(0, -5), wc, 1.0)
		draw_line(w, w + Vector2(2, -4), wc, 1.0)


## GFX-383: the hoe leans against the right fence post, blade on top (foot from PlaceArt.tilled_marks).
func _draw_hoe(rect: Rect2) -> void:
	var hb: Vector2 = PlaceArt.tilled_marks(rect, 0)["hoe"]
	draw_line(hb, hb + Vector2(-4, -20), Color("6b4a2a"), 2.0)
	draw_rect(Rect2(hb + Vector2(-9, -23), Vector2(7, 3)), Color("8d949b"))


## GFX-383: the fence round the bed's top and sides (PlaceArt.fence_segments); the bottom is open for the path.
func _draw_fence(rect: Rect2, snow: bool) -> void:
	var segs := PlaceArt.fence_segments(rect)
	var top := segs[0]
	var tex := PixelLandmark.texture("fence", top.size)
	var tpx := Vector2(tex.get_size()) * float(Sprites.scale())
	draw_texture_rect(tex, Rect2(top.get_center() - tpx / 2.0, tpx), false)
	for i in [1, 2]:
		var r := segs[i]
		draw_rect(r, Color("6b4a2a"))
		draw_rect(Rect2(r.position.x + (0.0 if i == 1 else r.size.x - 2.0), r.position.y, 2.0, r.size.y), Color("a8814e"))
		for y in range(int(r.position.y), int(r.end.y), 12):  # post caps every 12 px
			draw_rect(Rect2(r.position.x - 1.0, float(y), r.size.x + 2.0, 3.0), Color("8a6a40"))
	if snow:
		draw_rect(Rect2(top.position.x, top.position.y + 2.0, top.size.x, 2.0), Color(0.94, 0.97, 1.0))


## World-pixel height of a crop by growth stage 0..3: sprouts 4-6 px, ripe about a villager's head (16).
static func crop_height(stage: int) -> float:
	return [5.0, 9.0, 14.0, 16.0][clampi(stage, 0, 3)]
