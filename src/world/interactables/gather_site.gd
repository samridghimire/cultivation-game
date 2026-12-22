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


## GFX-480: the Corpse-Lily Bog floats pale lilies on its pond.
func _draw_art_overlay() -> void:
	if art_kind == "gather_bog":
		PlaceArt.draw_bog_lilies(self, size, region_id, season, _pulse_time, not highlighted or MotionFx.reduced())  # GFX-483: pulse only while highlighted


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
	var k := float(Sprites.scale())
	# GFX-349d: no flat green fill: the region's ground shows through; the bed is a few turned-earth patches
	# under pack tufts and herbs, kept inside the place
	for p: Rect2 in PlaceArt.bed_patches(rect, hash(display_name)):
		PlaceArt.ragged_ellipse(self, p.get_center(), p.size / 2.0, Color(0.3, 0.2, 0.1, 0.55) if not winter else Color(0.55, 0.57, 0.6, 0.5), hash(p))
	PlaceArt.draw_bed_tufts(self, rect.grow(-3.0 * k), region_id, season, hash(display_name), 8 if not winter else 4)
	return true
