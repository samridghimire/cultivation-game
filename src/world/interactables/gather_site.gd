class_name GatherSite
extends Interactable
## A spot to gather herbs or ores. Its loot table comes from data/regions.json:
## gather_table = [{item, weight, min, max}] ("" item = nothing found).

@export var gather_table: Array = []
@export var gather_days := 5


## WU-502: "Village Herb Slope (n/3)" while the terrace project is unfinished, in the project's region.
func label_text() -> String:
	if not tags.has("terraces") or not GameState.has_session():
		return super()
	var idx := SeasonTasks.project_index(GameState.data, "terraces")
	if idx < 0 or String(SeasonTasks.project_list(GameState.data)[idx].get("region", "")) != GameState.current_region:
		return super()
	return FishingSpot.jetty_label(display_name, SeasonTasks.project_progress(GameState.player, GameState.data, "terraces"))


func get_options() -> Array[Dictionary]:
	var note := Exploration.seasonal_note(gather_table, Calendar.season_of(GameClock.total_days), GameState.data)
	var uses := Alchemy.recipe_uses(GameState.player, GameState.data, Exploration.gather_table_for(GameState.player, GameState.data, gather_table))
	if not uses.is_empty():
		note += "%sUsed in: %s." % [". " if note != "" else "", ", ".join(uses)]
	note += gather_weather_note(note)
	var terraces := SeasonTasks.gather_project_line(GameState.player, GameState.data, GameState.current_region)
	if terraces != "":
		note += (" " if note != "" else "") + terraces
	return [{"label": "Gather (%s)" % Calendar.format_duration(gather_days), "description": note, "action": GameState.gather.bind(gather_table, gather_days), "keep_open": true}]


## "(rain: herbs thrive)" on a rain day, as a sentence tail after `note`; "" otherwise (WU-403).
static func gather_weather_note(note: String) -> String:
	var weather := Weather.effect_note(GameState.data, Weather.of(GameState.data, GameState.current_region, GameClock.total_days), "gather")
	if weather == "":
		return ""
	return (" " if note != "" else "") + weather


## GFX-333: the rubble look (Old Quarry Tailings) is a seeded cluster of the region's pack grey stones, never the dark slab.
func draw_generated_art() -> bool:
	if art_kind == "gather":
		return _draw_herb_bed()
	if art_kind == "gather_crystal":
		return _draw_crystal_vein()
	if art_kind != "gather_rubble":
		return false
	var rects := PlaceArt.rubble_rects(size, region_id, season, hash(display_name))
	if rects.is_empty():
		return false
	var tex := Sprites.for_place("decor_stone", region_id, season)
	for m in rects:
		PlaceArt.contact_shadow(self, Vector2(m.get_center().x, m.end.y), m.size.x)
		draw_texture_rect(tex, m, false)
	return true


## GFX-349b: the crystal vein is a pack boulder cluster with pack gems set on the stones (false: procedural art).
func _draw_crystal_vein() -> bool:
	var lay := PlaceArt.crystal_vein_layout(size, region_id, season, hash(display_name))
	var stones: Array = lay["stones"]
	if stones.is_empty():
		return false
	var tex := Sprites.for_place("decor_stone", region_id, season)
	for m in stones:
		PlaceArt.contact_shadow(self, Vector2(m.get_center().x, m.end.y), m.size.x)
		draw_texture_rect(tex, m, false)
	for g in lay["gems"]:
		draw_texture_rect(Sprites.texture(g["key"]), g["rect"], false)
	return true


## GFX-347: a herb slope or patch is a bed of pack grass earth with pack tufts and blooms on it (false: procedural art).
func _draw_herb_bed() -> bool:
	var soil := PlaceArt.soil_texture("herb_soil", winter)
	if soil == null:
		return false
	var rect := Rect2(-size / 2.0, size)
	PlaceArt.draw_soil(self, rect, soil, winter, hash(display_name))
	# GFX-349b: a dark turned-earth rim (2 px, doubled on the near side) so the bed has a straight edge on the grass
	var k := float(Sprites.scale())
	var rim := Color(0.3, 0.2, 0.1, 0.8)
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, k)), rim)
	draw_rect(Rect2(Vector2(rect.position.x, rect.end.y - 2.0 * k), Vector2(rect.size.x, 2.0 * k)), rim)
	draw_rect(Rect2(rect.position, Vector2(k, rect.size.y)), rim)
	draw_rect(Rect2(Vector2(rect.end.x - k, rect.position.y), Vector2(k, rect.size.y)), rim)
	if not winter:
		PlaceArt.draw_bed_tufts(self, rect.grow(-3.0 * k), region_id, season, hash(display_name))
	return true
