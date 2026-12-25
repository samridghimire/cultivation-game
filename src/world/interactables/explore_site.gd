extends Interactable
## A wild place to search for herbs, treasures and trouble. Encounters come
## from data/encounters.json, chosen by tag.

## Encounter tags for this spot. Empty = the region's encounter_tags.
@export var explore_tags: Array = []
## GFX-095: which picture the site draws (regions.json `look`); the world sets art_kind from it.
@export var look := "cave"


## WU-796: plate colours: gold while unmet stories remain, dim while resting or when none are left.
const PLATE_DIM := Color(0.68, 0.68, 0.64)
var _plate := "quiet"  ## cached plate_state (label_text runs many times per frame in the layout)


## WU-796: "new" (unmet stories, open), "resting" (SIM-281 dry counters) or "quiet" (nothing left).
static func plate_state(unmet: int, rest_left: int) -> String:
	if rest_left > 0:
		return "resting"
	return "new" if unmet > 0 else "quiet"


func _refresh() -> void:
	if GameState.has_session() and GameState.current_region != "":
		var today := GameClock.total_days
		_plate = plate_state(_unmet_here(today), _resting_days_left(today))
	super()


func label_text() -> String:
	return "%s (resting)" % display_name if _plate == "resting" else display_name


func label_color() -> Color:
	return UIStyle.ACCENT if _plate == "new" else PLATE_DIM


## WU-582: the look the menu's picture strip draws (the place's own look).
func menu_scene_look() -> String:
	return look if EncounterScene.backdrop_for_look(look) != "" else ""


## GFX-334: the ridge look is a small outcrop of pack rocks (one boulder behind a row of stones), not the brown placeholder spires.
func draw_generated_art() -> bool:
	if look == "glade":
		return PlaceArt.draw_glade(self, size, region_id, season, hash(display_name))
	if look == "woods" and not explore_tags.has("herbs"):
		return PlaceArt.draw_deep_woods(self, size, region_id, season, hash(display_name))
	if look != "ridge":
		return false
	var big: Texture2D = Sprites.for_place("place_ridge", region_id, "")  # GFX-487: a region may swap the rock (Azure: a cleft den mouth)
	if big == null:
		big = Sprites.texture("place_ridge")
	var small := Sprites.texture("place_ridge_alt")
	if big == null or small == null:
		return false
	var sd := hash(display_name)
	var back := Rect2(-big.get_size().x / 2.0, -size.y / 2.0, big.get_size().x, size.y * 0.55)
	var front := Rect2(-size.x / 2.0, 0.0, size.x, size.y / 2.0)
	var den := region_id == "azure_peak"  # GFX-488: Beast Ridge is a den
	if den:
		PlaceArt.draw_den_ground(self, size, season, sd)
	for m in Scenery.rock_cluster(back, big.get_size(), Sprites.scale(), sd):
		PlaceArt.contact_shadow(self, Vector2(m.get_center().x, m.end.y), m.size.x)
		draw_texture_rect(big, m, false)
	if den:
		PlaceArt.draw_den_mouth(self, size, season, sd)
	var alt := Sprites.for_place("decor_stone_alt", region_id, season)
	for st: Dictionary in Scenery.ridge_front_stones(front, small.get_size(), Sprites.scale(), sd):  # GFX-377: staggered, two stones
		var m: Rect2 = st["rect"]
		var tex: Texture2D = alt if (bool(st["alt"]) and alt != null) else small
		if tex == alt:  # the second stone at its own integer scale, never stretched into the slot
			var asz := alt.get_size() * float(maxi(1, int(minf(m.size.x / alt.get_size().x, m.size.y / alt.get_size().y))))
			m = Rect2(Vector2(m.get_center().x - asz.x / 2.0, m.end.y - asz.y), asz)
		PlaceArt.contact_shadow(self, Vector2(m.get_center().x, m.end.y), m.size.x)
		draw_texture_rect(tex, m, false)
	return true


## GFX-480: the marsh's Drowned Battlefield gets spear poles, a torn banner, buried shields (two-frame flutter).
func _draw_art_overlay() -> void:
	if look == "ruins" and explore_tags.has("marsh"):
		PlaceArt.draw_battlefield(self, size, 0.0 if MotionFx.reduced() else _pulse_time, winter)
	elif look == "ruins" and region_id == "myriad_peaks_ridge":  # GFX-504: the ridge's weapons-and-banners field round the ruin
		PlaceArt.draw_battlefield(self, PlaceArt.ridge_battlefield_field(size), 0.0 if MotionFx.reduced() else _pulse_time, winter, "ridge_battlefield")


## SIM-273: unmet stories at this very site (its own roll tags), not the whole region's.
func _unmet_here(today: int) -> int:
	var place: Dictionary = {"explore_tags": explore_tags}
	return Exploration.unmet_at_place(GameState.player, GameState.data, GameState.current_region, place, GameState.world_flags, Calendar.season_of(today), today, GameState.folk_ok_callable())


## WU-792: days this place still rests after several dry explores (0 when open).
func _resting_days_left(today: int) -> int:
	var pl := Exploration.place_for_explore(GameState.data, GameState.current_region, explore_tags, look)
	if pl.is_empty():
		return 0
	return Exploration.dry_days_left(GameState.world_flags, pl, today)


func get_options() -> Array[Dictionary]:
	var outlook := GameState.explore_outlook(explore_tags)
	var known := familiarity_line(GameState.player, GameState.data, GameState.current_region)
	if known != "":
		outlook += "\n" + known
	var today := GameClock.total_days
	var unmet := _unmet_here(today)
	var rest_left := _resting_days_left(today)
	outlook += quarry_note(GameState.player, GameState.data, GameState.current_region, GameClock.total_days)
	var options: Array[Dictionary] = [{"label": "Explore", "description": outlook, "action": GameState.explore.bind(explore_tags, look), "keep_open": true}]
	options[0].merge(story_note(unmet, rest_left))
	options.append({"label": "Explore for a week (stops when something happens)", "description": outlook, "action": GameState.explore_many.bind(7, explore_tags, look), "keep_open": true})
	options[1].merge(story_note(unmet, rest_left))
	options.append_array(bait_options())
	options.append_array(event_options())
	return options


## WU-785: the story line as its own note: dim when none is left, with a tooltip saying what counts.
static func story_note(unmet: int, rest_left: int = 0) -> Dictionary:
	if rest_left > 0 and unmet > 0:  # WU-792: a resting place says so
		return {"note": Exploration.resting_line(rest_left), "note_dim": true, "note_tip": Exploration.RESTING_TIP}
	return {"note": Exploration.new_stories_line(unmet), "note_dim": unmet <= 0, "note_tip": Exploration.NEW_STORIES_TIP}


## WU-456: the "Set bait on the trail" row on a great beast's tracks day (disabled while no bait is held).
static func bait_options() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var region := GameState.current_region
	var item_id := GameState.bait_offer()
	if item_id != "":
		out.append({"label": "Set bait on the trail", "description": Wildlife.bait_line(GameState.data, region, item_id, GameState.player), "action": GameState.set_bait, "keep_open": true})
	elif Wildlife.tracks_today(GameState.data, region, GameClock.total_days, GameState.player.realm_index, GameState.player) \
			and int(GameState.world_flags.get(Wildlife.bait_flag(region), -1)) != GameClock.total_days + 1:
		var reason := Wildlife.bait_line(GameState.data, region, "", GameState.player)
		if reason != "":
			out.append({"label": "Set bait on the trail", "description": reason, "action": GameState.set_bait, "disabled": true, "reason": reason, "keep_open": true})
	return out


## Ends the Explore descriptions when the active bounty's quarry roams this region (WU-082).
static func quarry_note(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	var b := Bounties.active(c, data, today)
	if b.is_empty() or String(b["region"]) != region_id:
		return ""
	return "\nYour quarry's trail may be found here."


## How well you know this region's paths, and when a deeper one may open (WU-078).
static func familiarity_line(c: CharacterData, data: GameData, region_id: String) -> String:
	var days := Exploration.familiarity(c, region_id)
	var deeper := Exploration.next_deep_path(c, data, region_id)
	var line := ""
	if days >= 1:
		line = "You know these paths well (%d day%s explored)." % [days, "" if days == 1 else "s"]
	if deeper >= 0:
		line += " Something deeper may open after %d days." % deeper
	return line.strip_edges()


## Entries to join the world events under way in this region (LW-003).
static func event_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var data := GameState.data
	for event_id in data.world_events:
		var def: Dictionary = data.world_events[event_id]
		for kind in ["tournament", "defence"]:
			if not def.has(kind) or WorldEvents.instance_in(GameState.world_events, event_id, GameState.current_region).is_empty():
				continue
			var reason := WorldEvents.check_join(data, GameState.world_events, GameState.player, event_id, kind, GameState.current_region)
			var label := ("Enter the %s" if kind == "tournament" else "Defend against the %s") % String(def["name"]).to_lower()
			if reason == "":
				var foe := WorldEvents.opponent(data, event_id, kind, GameState.player, 0, RandomNumberGenerator.new())
				label += " (%s)" % UIStyle.odds_text(GameState.player, data, foe, bool(foe.get("lethal", false)))
			var action: Callable = GameState.enter_tournament.bind(event_id) if kind == "tournament" else GameState.defend_against_incursion.bind(event_id)
			options.append({"label": label, "action": action, "disabled": reason != "", "reason": reason, "keep_open": true})
	return options
