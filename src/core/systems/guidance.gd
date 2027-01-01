class_name Guidance
extends RefCounted
## "Next steps" hints so a player always knows what to do. Hints are plain
## strings built from existing system queries, most urgent first; no rules
## live here. Shown on the character sheet and as a HUD hint line.

## Years of life left at which the lifespan warning appears.
const LIFESPAN_WARNING_YEARS := 10
const DUE_URGENT_DAYS := 3  ## GUIDE-194: an order due this soon takes a slot right after the sect duty.
## Artifact lives at or below which recharging is suggested.
const LOW_ARTIFACT_LIVES := 1
## Highest realm index (Qi Refining) that still gets newcomer hints.
const NEWCOMER_MAX_REALM := 1
const TECHNIQUE_HINT := "Learn a technique from a manual. Merchants sell them."
const ELDER_MO_FLAG := "talked_elder_mo"
const BETTER_QI_RATIO := 1.5
## GUIDE-128: days a far meditation spot must save, net of the round trip, to lead the Gather line with the trip.
const FAR_QI_LEAD_DAYS := 30
## GUIDE-277: an easy fight more road days away than this is not listed.
const FAR_FIGHT_MAX_DAYS := 3
const FAIR_FIGHTS_MAX := 3
const FAIR_FIGHT_MAX_RATED := 8
## GUIDE-250: ratings the away search may always spend when home has no Fair entry (each rating is 40 simulated fights).
const FAIR_FIGHT_AWAY_RESERVE := 8
const FAIR_FIGHT_EXPLORE_MAX := 2
const OUTGROWN_RATED_MAX := 4  # foes rated per region by outgrown_hint (hints() runs every HUD refresh)
const OUTGROWN_SURE_CHANCE := 0.95
const OUTGROWN_FAIR_MIN := 0.4
const OUTGROWN_FAIR_MAX := 0.85
## GUIDE-259: a foe whose first 40 fights win this far below FAIR_FIGHT_MIN_CHANCE is dropped without the full rating.
static var fair_quick_margin: float = 0.15  # tests set 2.0 to switch the quick stage off
const FAIR_FROM_MAX_STEPS := 12  # SIM-197
static var _fair_from_cache: Dictionary = {}
const FAIR_FIGHT_MIN_CHANCE := 0.7  # "Even" or better (Combat.label_for_chance)
const FASTER_SPOT_MIN_SAVED := 90  ## GUIDE-197: days a faster qi spot must save (or a third of the wait, if more) to be named.
const MISSION_HINT_RICH := 2000  ## GUIDE-197: a duty-met member holding this much contribution gets no mission hint.
const ARRIVAL_MAX_ITEMS := 3  ## GUIDE-209
const SEASON_DIGEST_MAX := 4  ## SEASON-001
const SEASON_ENDING_DAYS := 3  ## SEASON-003: days before a season ends that its leaving line is posted.
const SEASON_ENDING_MAX := 5
const TODAY_MAX := 8  ## TODAY-001
const CHORE_REGION := "qingshi_village"
## GUIDE-251: a far market's pills must beat the local ones by this factor after paying for the round trip in meditation qi.
const FAR_PILL_MARGIN := 1.25
const QI_BUY_KEEP := 20  ## Stones the qi-pill hint leaves for the clinic (GUIDE-126).
const HEADLINE_CHARS := 120  ## The HUD shows this many characters of a hint (HUD.HINT_MAX_CHARS, WU-305).
## GUIDE-054: game days a Mortal crafter plays before hearing where to begin cultivating.
const MORTAL_CRAFTER_NUDGE_DAY := 30
const NEAREST_HOPS := 2  # GUIDE-072: how many routes away a hint may send the player
const THIN_DEFENCE_REALM := 2  # GUIDE-065: Foundation Establishment, where foes first outclass a bare-handed fighter
const ARMOR_HINT_MIN_STAGE := 1  # GUIDE-069: Qi Refining stage from which an unarmored fighter (SIM-339: 1, was 3; first armor at day 89 not 329) is nudged to buy armor
const IDLE_CULTIVATION_DAYS := 30  # GUIDE-057: days without cultivating before a Qi Refining crafter is nudged


const FORECAST_PREFIX := "Expect mostly "  # LOG-004


## LOG-004: the weather kind of a forecast line ("Expect mostly rain weather in X." -> "rain").
static func forecast_kind(line: String) -> String:
	var rest := line.trim_prefix(FORECAST_PREFIX)
	var i := rest.find(" weather")
	return rest.substr(0, i) if i >= 0 else ""


## LOG-004: forecasts of these always reach the log.
static func is_bad_weather(kind: String) -> bool:
	return kind in ["rain", "snow", "storm", "thunderstorm", "blizzard"]


## SEASON-001: up to SEASON_DIGEST_MAX short lines for the season `day` falls in, from what the player could know:
## seasonal forage and season-bound roamers in explored regions, festivals this season, the region's usual weather.
## The current region's lines come first, then festivals, then other explored regions. Pure.
static func season_digest(c: CharacterData, data: GameData, _flags: Dictionary, day: int, region_id: String) -> PackedStringArray:
	var season := Calendar.season_of(day)
	var key := season.to_lower()
	var out: PackedStringArray = []
	var here: Array = [region_id] if c.visited_regions.has(region_id) else []
	var others: Array = []
	for rid: String in c.visited_regions:
		if rid != region_id:
			others.append(rid)
	for rid: String in here:
		out.append_array(_season_region_lines(data, rid, key, true))
	var first_month := ((Calendar.month_of(day) - 1) / 3) * 3 + 1
	var fests: PackedStringArray = []
	for eid: String in data.world_events:
		var def: Dictionary = data.world_events[eid]
		if not bool(def.get("festival", false)):
			continue
		for m in range(first_month, first_month + 3):
			if VillageCalendar._in_month(def, m):
				fests.append(String(def.get("name", eid)))
				break
	if not fests.is_empty():
		out.append("Festivals this %s: %s." % [key, ", ".join(fests)])
	for rid: String in others:
		out.append_array(_season_region_lines(data, rid, key, false))
	if out.size() > SEASON_DIGEST_MAX:
		out.resize(SEASON_DIGEST_MAX)
	return out


## SEASON-003: "Autumn ends in 3 days: Purple Cloud Mushrooms and Mist Fox go with it." What leaves with the season
## (seasonal forage and season-bound roamers in explored regions that the next season lacks). "" when it is not within
## SEASON_ENDING_DAYS of the season's end or nothing leaves. Pure.
static func season_ending(c: CharacterData, data: GameData, day: int, flags: Dictionary = {}, region_id: String = "") -> String:
	var left := Calendar.days_left_in_season(day)
	if left > SEASON_ENDING_DAYS:
		return ""
	var key := Calendar.season_of(day).to_lower()
	var next_key := Calendar.season_of(day + left + 1).to_lower()
	var names: PackedStringArray = []
	var thin: PackedStringArray = []
	for rid: String in c.visited_regions:
		var region: Dictionary = data.regions.get(rid, {})
		for e: Dictionary in region.get("forage", {}).get("items", []):
			var seasons: Array = e.get("seasons", [])
			if seasons.has(key) and not seasons.has(next_key):
				var nm := Items.item_plural(data, String(e["item"]), 2)
				if not names.has(nm):
					names.append(nm)
		for e: Dictionary in region.get("roamers", {}).get("enemies", []):
			var seasons: Array = e.get("seasons", [])
			var fat: Array = e.get("in_season", [])
			var bn := Combat.enemy_plural(data, String(e["enemy"]), 2)
			if seasons.has(key) and not seasons.has(next_key):
				if not names.has(bn):
					names.append(bn)
			elif fat.has(key) and not fat.has(next_key) and not thin.has(bn):
				thin.append(bn)
	var missed := _missed_festivals(data, flags, day, key, c, region_id)
	if names.is_empty() and thin.is_empty() and missed.is_empty():
		return ""
	if names.size() > SEASON_ENDING_MAX:
		names.resize(SEASON_ENDING_MAX)
	if thin.size() > SEASON_ENDING_MAX:
		thin.resize(SEASON_ENDING_MAX)
	var when := "today" if left == 0 else ("tomorrow" if left == 1 else "in %d days" % left)
	var parts: PackedStringArray = []
	if not names.is_empty():
		parts.append("%s go with them." % Text.join_and(names))
	if not thin.is_empty():
		parts.append("The fat %s thin out." % Text.join_and(thin))
	for f in missed:
		parts.append("You missed the %s this year." % f)
	return "%s ends %s: %s" % [Calendar.season_of(day), when, " ".join(parts)]


## SEASON-004: names of festivals of the ending season (their month already behind us) that the player did not attend this year.
## FEST-014: with `region_id` set, a festival counts only if one of its regions is the current one or reachable now.
static func _missed_festivals(data: GameData, flags: Dictionary, day: int, season_key: String, c: CharacterData = null, region_id: String = "") -> PackedStringArray:
	var out: PackedStringArray = []
	var year := Calendar.year_of(day)
	var month := Calendar.month_of(day)
	for eid: String in data.world_events:
		var def: Dictionary = data.world_events[eid]
		if not bool(def.get("festival", false)):
			continue
		if c != null and region_id != "" and not _festival_reachable(c, data, def, region_id):
			continue
		for m in def.get("months", []):
			var probe := (year * Calendar.MONTHS_PER_YEAR + int(m) - 1) * Calendar.DAYS_PER_MONTH
			# <= month: festivals roll on the month's first day and last at most 10 days, so one in this (the season's
			# last) month is over by the time the ending line posts (Qingming is in month 3, C-307).
			if Calendar.season_of(probe).to_lower() == season_key and int(m) <= month and int(flags.get(seen_key(eid), -1)) != year:
				out.append(String(def.get("name", eid)))
				break
	return out


static func _festival_reachable(c: CharacterData, data: GameData, def: Dictionary, region_id: String) -> bool:
	for rid: Variant in def.get("regions", []):
		if String(rid) == region_id or route_days(c, data, region_id, String(rid)) >= 0:
			return true
	return false


static func seen_key(event_id: String) -> String:
	return "festival_seen_%s" % event_id


static func _season_region_lines(data: GameData, rid: String, key: String, with_weather: bool) -> PackedStringArray:
	var out: PackedStringArray = []
	var region: Dictionary = data.regions.get(rid, {})
	var rname := Exploration.region_name(data, rid)
	var names: PackedStringArray = []
	for e: Dictionary in region.get("forage", {}).get("items", []):
		if (e.get("seasons", []) as Array).has(key):
			var nm := String(data.items.get(String(e["item"]), {}).get("name", e["item"]))
			if not names.has(nm):
				names.append(nm)
	if not names.is_empty():
		out.append("In season in %s: %s." % [rname, ", ".join(names)])
	var beasts: PackedStringArray = []
	for e: Dictionary in region.get("roamers", {}).get("enemies", []):
		var seasons: Array = e.get("seasons", [])
		if (not seasons.is_empty() and seasons.has(key)) or (e.get("in_season", []) as Array).has(key):
			var bn := String(data.enemies.get(String(e["enemy"]), {}).get("name", e["enemy"]))
			if not beasts.has(bn):
				beasts.append(bn)
	if not beasts.is_empty():
		out.append("Roaming %s this %s: %s." % [rname, key, ", ".join(beasts)])
	if with_weather:
		var table: Dictionary = region.get("weather", {})
		var weights: Dictionary = table.get(key, table.get("any", {}))
		var best := ""
		var best_w := 0.0
		for kind: String in weights:
			if float(weights[kind]) > best_w:
				best_w = float(weights[kind])
				best = kind
		if best != "":
			out.append("%s%s weather in %s." % [FORECAST_PREFIX, best, rname])
	return out


## GUIDE-209: "Today in Misty Forest: the Old Tusker roams, 3 things by the path, an open stall, rain-fish biting."
## Up to three short items from what already exists; "" when nothing is notable. Pure.
static func arrival_line(c: CharacterData, data: GameData, region_id: String, day: int, flags: Dictionary, weather: String = "", events: Array = []) -> String:
	var items: PackedStringArray = []
	# GUIDE-210: a festival running here today comes first.
	var fest := _festival_today(data, events, region_id, day)
	if fest != "":
		items.append("the %s is on" % fest)
	var great := Wildlife.great_roamer(c, data, region_id, day, flags)
	if not great.is_empty():
		items.append("the %s roams" % String(data.enemies.get(String(great["enemy"]), {}).get("name", "great beast")))
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if place.has("open_days") and Places.is_open(place, day):
			items.append("%s is open" % String(place.get("display_name", "a stall")))
			break
	var forage := _forage_phrase(c, data, region_id, day, flags)
	if forage != "":
		items.append(forage)
	var fish := _fish_phrase(data, region_id, weather, Calendar.season_of(day))
	if fish != "":
		items.append(fish)
	if items.is_empty():
		return ""
	if items.size() > ARRIVAL_MAX_ITEMS:
		items.resize(ARRIVAL_MAX_ITEMS)
	return "Today in %s: %s." % [Exploration.region_name(data, region_id), ", ".join(items)]


## Name of the festival running in `region_id` today, "" when none.
static func _festival_today(data: GameData, events: Array, region_id: String, day: int) -> String:
	for instance: Dictionary in WorldEvents.active_in(events, region_id):
		var event_id := String(instance.get("id", ""))
		if WorldEvents.is_festival(data, event_id) and int(instance.get("end_day", -1)) >= day:
			return WorldEvents.event_name(data, event_id)
	return ""


## CAL-007: " (day 3 of 8)" on days 2..N of a festival running in `region_id`, "" on day 1.
static func _festival_day_note(data: GameData, events: Array, region_id: String, day: int) -> String:
	for instance: Dictionary in WorldEvents.active_in(events, region_id):
		if not WorldEvents.is_festival(data, String(instance.get("id", ""))) or int(instance.get("end_day", -1)) < day:
			continue
		var first := int(instance.get("start_day", day))
		var total := int(instance.get("end_day", day)) - first
		if day > first and total > 1:
			return " (day %d of %d)" % [day - first + 1, total]
		return ""
	return ""


## GUIDE-217: the shared "ends today" / "last day tomorrow" wording for a festival on its last two days, else "".
static func _festival_ends_note(data: GameData, events: Array, region_id: String, day: int) -> String:
	for instance: Dictionary in WorldEvents.active_in(events, region_id):
		if WorldEvents.is_festival(data, String(instance.get("id", ""))) and int(instance.get("end_day", -1)) >= day:
			var end_day := int(instance["end_day"])
			return ends_phrase(end_day, day) if end_day - day <= 2 else ""
	return ""


## GUIDE-217: "Hen's Egg by the coop (2 left)" while today's hens' eggs here are unpicked, else "".
static func _egg_line(data: GameData, region_id: String, day: int, flags: Dictionary) -> String:
	var entries: Array = data.regions.get(region_id, {}).get("map", {}).get("ambient_critters", [])
	var left := Critters.eggs_left(region_id, entries, day, flags, Calendar.season_of(day).to_lower())
	if left.is_empty():
		return ""
	var nm := String(data.items.get(String(left[0]["item"]), {}).get("name", "Egg"))
	return "%s by the coop (%d left)" % [nm, left.size()]


## TODAY-002: what lies by the path, by name: "Village Mugwort and Dew Grass by the path", "" when nothing is unpicked.
## Names are distinct, rarest (lowest forage weight in the region) first; 3+ names give "A, B and N more".
static func _forage_phrase(c: CharacterData, data: GameData, region_id: String, day: int, flags: Dictionary) -> String:
	var nodes := Foraging.unpicked(data, region_id, day, c.realm_index, flags)
	if nodes.is_empty():
		return ""
	var weights := {}
	for entry: Dictionary in data.regions.get(region_id, {}).get("forage", {}).get("items", []):
		var id := String(entry.get("item", ""))
		weights[id] = minf(float(weights.get(id, 1e9)), float(entry.get("weight", 1.0)))
	var names: Array[String] = []
	for n: Dictionary in nodes:
		var nm := String(data.items.get(String(n["item"]), {}).get("name", n["item"]))
		if not names.has(nm):
			names.append(nm)
	var rank := {}
	for n: Dictionary in nodes:
		var nm2 := String(data.items.get(String(n["item"]), {}).get("name", n["item"]))
		rank[nm2] = float(weights.get(String(n["item"]), 1e9))
	var sig_id := String(data.regions.get(region_id, {}).get("forage", {}).get("signature", ""))
	if sig_id != "":
		rank[String(data.items.get(sig_id, {}).get("name", sig_id))] = -1.0  # FORAGE-006: the path's own find first
	names.sort_custom(func(a: String, b: String) -> bool:
		if rank[a] != rank[b]:
			return rank[a] < rank[b]
		return a < b)
	var more := nodes.size() - mini(names.size(), 2) if names.size() > 2 else 0
	var phrase: String
	if names.size() == 1:
		phrase = names[0]
	elif names.size() == 2:
		phrase = "%s and %s" % [names[0], names[1]]
	else:
		phrase = "%s, %s and %d more" % [names[0], names[1], more]
	if phrase.length() + 12 > 60:
		phrase = "%s and %d more" % [names[0], nodes.size() - 1] if nodes.size() > 1 else names[0]
	return phrase + " by the path"


## "rain-fish biting" when the weather helps the region's fishing place, else "".
static func _fish_phrase(data: GameData, region_id: String, weather: String, season: String = "") -> String:
	if season != "" and Fishing.is_iced(data, region_id, season):
		for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
			if String(place.get("type", "")) == "fishing":
				return "ice-fishing at %s" % String(place.get("display_name", "the pond"))
		return ""
	if weather != "" and Fishing.extra_draws(data, weather) > 0 and not Fishing.too_wild(weather):
		for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
			if String(place.get("type", "")) == "fishing":
				return "%s-fish biting" % weather
	return ""


## WU-504: the friends' lines of today_lines: a birthday today, and a lesson waiting. Pure.
static func people_today_lines(c: CharacterData, data: GameData, active_events: Array, day: int, region_id: String,
		npcs: Dictionary = {}, favor: Dictionary = {}, flags: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	var guests := festival_guest_line(data, active_events, day, region_id, npcs, favor, flags)
	if guests != "":
		out.append(guests)
	for b: Dictionary in Folk.birthdays_soon(npcs, data, region_id, day, favor, 0):
		if data.npcs.has(b["npc"].id):
			out.append("It is %s's birthday (find them at %s): a gift counts double." % [b["npc"].name, Folk.stand_phrase(data, b["npc"].id, day, active_events)])
	for w: Dictionary in Folk.lessons_waiting(npcs, data, region_id, favor, c.lessons_taught, day):
		out.append("%s has something to show you (find them at %s)." % [w["npc"].name, Folk.stand_phrase(data, w["npc"].id, day, active_events)])
	var friend := friend_unlock_line(c, data, flags, npcs, favor, region_id, day)
	if friend != "":
		out.append(friend)
	return out


const MET_FLAG := "npc_met_"  # GUIDE-270: world flag per NPC holding the day the player first talked to them


## GUIDE-270: at most one line for a met person in this region whose dialogue holds an option that waits only on
## more favor ("Elder Mo will tell you more as a friend (favor 2/5)."); the smallest gap wins. People met today
## are skipped. "" when none. Pure.
static func friend_unlock_line(c: CharacterData, data: GameData, flags: Dictionary, npcs: Dictionary,
		favor: Dictionary, region_id: String, day: int) -> String:
	var best_gap := 1 << 30
	var best := ""
	var best_name := ""
	for npc in Npcs.in_region(npcs, data, region_id):
		if not data.npcs.has(npc.id) or not npc.alive or not flags.has(MET_FLAG + npc.id) or int(flags[MET_FLAG + npc.id]) >= day:
			continue
		var dialogue: Dictionary = data.dialogues.get(String(data.npcs[npc.id].get("dialogue", "")), {})
		if dialogue.is_empty():
			continue
		var ctx := {"player": c, "npc": npc, "data": data, "flags": flags, "favor": int(favor.get(npc.id, 0)), "today": day}
		var unlock := Dialogue.next_unlock(dialogue, ctx)
		if unlock.is_empty():
			continue
		var gap := int(unlock["favor"]) - int(unlock["have"])
		if gap < best_gap or (gap == best_gap and npc.name < best_name):
			best_name = npc.name
			best_gap = gap
			best = "%s will tell you more as a friend (favor %d/%d)." % [npc.name, int(unlock["have"]), int(unlock["favor"])]
	return best


const FESTIVAL_LINE_MAX := 160
const GUEST_LINE_DEFAULT := "At the {festival}: {names} will cheer for you; last year's champion {champion} is back."
const GUEST_NAMES_MAX := 3


## FOLK-031: who is at today's festival here: friends who will cheer (at most 3 names, "and N more") and last year's
## champion. "" off festival days, in other regions, or with neither. Optional world_events.json `guest_line`
## ({festival}, {names}, {champion}) is used when both are present. Pure.
static func festival_guest_line(data: GameData, active_events: Array, day: int, region_id: String,
		npcs: Dictionary, favor: Dictionary, flags: Dictionary) -> String:
	for instance: Dictionary in WorldEvents.active_in(active_events, region_id):
		var eid := String(instance.get("id", ""))
		if not WorldEvents.is_festival(data, eid) or int(instance.get("end_day", -1)) < day:
			continue
		var festival := WorldEvents.event_name(data, eid)
		var friends := FestivalContest.friends_of(npcs, data, favor, region_id, 1)
		var names: Array[String] = []
		for f in friends.slice(0, GUEST_NAMES_MAX):
			names.append(f.name)
		var name_text := ""
		if not names.is_empty():
			name_text = names[0] if names.size() == 1 else ", ".join(names.slice(0, names.size() - 1)) + " and " + names[names.size() - 1]
			if friends.size() > GUEST_NAMES_MAX:
				name_text = ", ".join(names) + " and %d more" % (friends.size() - GUEST_NAMES_MAX)
		var champion := FestivalContest.champion_rival(flags, eid, Calendar.year_of(day))
		if name_text == "" and champion == "":
			return ""
		var template := String(WorldEvents.def_of(data, eid).get("guest_line", GUEST_LINE_DEFAULT))
		if name_text != "" and champion != "":
			return template.format({"festival": festival, "names": name_text, "champion": champion})
		if name_text != "":
			return "At the %s: %s will cheer for you." % [festival, name_text]
		return "At the %s: last year's champion %s is back." % [festival, champion]
	return ""


## TODAY-001: up to TODAY_MAX short lines on what today holds here, in a fixed order, each only when true: a festival
## and its contest, a great beast (tracks, baited), market day now or within 3 days, a stall's wanted item, in-season
## beasts and forage/fishing, today's and tomorrow's calendar reminders, the season's ending. Pure.
static func today_lines(c: CharacterData, data: GameData, flags: Dictionary, active_events: Array, day: int, region_id: String,
		npcs: Dictionary = {}, favor: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	var rname := Exploration.region_name(data, region_id)
	var year := Calendar.year_of(day)
	# 0. The days the player marked on the calendar (CAL-006): today's and tomorrow's.
	# TODAY-004: a marked market day folds into the market line when they name the same stall.
	var market_stall := _market_stall(data, region_id, day)
	var mark_today := String(c.marked_days.get(day, ""))
	var mark_tomorrow := String(c.marked_days.get(day + 1, ""))
	var stall_name := String(market_stall.get("name", ""))
	var merged_marks := {}
	if stall_name != "":
		var off := int(market_stall["offset"])
		if off == 0 and mark_today.contains(stall_name):
			merged_marks[0] = true
		elif off == 1 and mark_tomorrow.contains(stall_name):
			merged_marks[1] = true
	if not merged_marks.has(0) and c.marked_days.has(day):
		out.append("Today: %s (you marked it)." % mark_today)
	if not merged_marks.has(1) and c.marked_days.has(day + 1):
		out.append("Tomorrow: %s." % mark_tomorrow)
	# 1. Festival and its contest.
	var fest := _festival_today(data, active_events, region_id, day)
	if fest != "":
		var line := "The %s%s is on in %s" % [fest, _festival_day_note(data, active_events, region_id, day), rname]
		for instance: Dictionary in WorldEvents.active_in(active_events, region_id):
			var eid := String(instance.get("id", ""))
			if not WorldEvents.is_festival(data, eid):
				continue
			var contest := FestivalContest.contest_of(data, eid)
			if not contest.is_empty():
				if FestivalContest.check(data, active_events, c, eid, region_id, flags, year) == "":
					line += "; contest open today: %s" % String(contest["name"])
				var champ := FestivalContest.champion_text(flags, eid, year)
				if champ != "":
					line += " (%s)" % champ
			break
		var stalls := Places.festival_stalls_open(data, active_events, region_id, day)  # FEST-012
		if not stalls.is_empty():
			line += "; festival stall open"
		var ends := _festival_ends_note(data, active_events, region_id, day)
		if ends != "":
			line += "; " + ends
		# GUIDE-230: the stall's wares join the festival's one line when it fits, else they get their own.
		var wares := Places.festival_wares_line(data, active_events, region_id, day)  # GUIDE-221
		if wares != "" and (line + "; " + wares + ".").length() <= FESTIVAL_LINE_MAX:
			out.append(line + "; " + wares + ".")
		else:
			out.append(line + ".")
			if wares != "":
				out.append(wares + ".")
	else:
		var eve := Places.festival_eve_line(data, active_events, region_id, day)  # GUIDE-221
		if eve != "":
			out.append(eve + ".")
	if Folk.player_birthday_today(c, data, day):  # FOLK-027
		out.append("Today is your birthday.")
	# 1b. Named friends (GUIDE-218): a birthday today, and a lesson waiting.
	out.append_array(people_today_lines(c, data, active_events, day, region_id, npcs, favor))
	var named_birthday := {}
	for b: Dictionary in Folk.birthdays_soon(npcs, data, region_id, day, favor, 0):
		if data.npcs.has(b["npc"].id):
			named_birthday[b["npc"].id] = true
	# 2. A great beast walking here today, or its tracks.
	var great := Wildlife.great_roamer(c, data, region_id, day, flags)
	if not great.is_empty():
		var bn := String(data.enemies.get(String(great["enemy"]), {}).get("name", "great beast"))
		out.append("The %s walks %s today%s." % [bn, rname, " (you baited its trail)" if int(flags.get(Wildlife.bait_flag(region_id), -1)) == day else ""])
	elif Wildlife.tracks_today(data, region_id, day, c.realm_index, c):
		out.append("Fresh tracks in %s: a great beast walks tomorrow%s." % [rname, " (you baited the trail)" if int(flags.get(Wildlife.bait_flag(region_id), -1)) == day + 1 else ""])
	# 3. Market day here, or the next within 3 days.
	var market := _market_today_line(data, region_id, day)
	var market_merged := false
	# 4. A stall's wanted item (folded into the market line when it is the same stall, TODAY-004).
	var wanted_line := ""
	var wanted_buyer := ""  # GUIDE-265: stall + item name, to fold into the forage line
	var wanted_item := ""
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		var wanted := Places.wanted_phrase(place, day, data)
		if wanted != "":
			var w := Places.wanted_today(place, day)
			wanted_item = String(data.items.get(w["item"], {}).get("name", w["item"]))
			wanted_buyer = String(place.get("display_name", "A stall"))
			if market != "" and stall_name == String(place.get("display_name", "")) and int(market_stall["offset"]) == 0:
				market = "Market day today at %s: wants %s" % [stall_name, wanted]
				market_merged = true
			else:
				wanted_line = "%s wants %s today." % [String(place.get("display_name", "A stall")), wanted]
			break
	if market != "":
		if merged_marks.size() > 0:
			market = (market.trim_suffix(".") + "; you marked it.") if not market_merged else market + "; you marked it."
		elif market_merged:
			market += "."
		out.append(market)
	# 5. In-season beasts, seasonal or weather forage, fishing.
	var season := Wildlife.season_clause(data, region_id, day)
	if season != "":
		out.append(season)
	var bits: PackedStringArray = []
	var forage := _forage_phrase(c, data, region_id, day, flags)
	if forage != "" and wanted_item != "" and wanted_line != "" and _has_whole_name(forage, wanted_item):
		# GUIDE-265: the buyer folds into the forage line instead of a second line about the same item.
		var what := "it" if forage.begins_with(wanted_item + " by the path") else wanted_item
		forage = forage.trim_suffix(" by the path") + " by the path (%s buys %s today)" % [wanted_buyer, what]
		wanted_line = ""
	if wanted_line != "":
		out.append(wanted_line)
	if forage != "":
		bits.append(forage)
	var fish := _fish_phrase(data, region_id, Weather.of(data, region_id, day), Calendar.season_of(day))
	if fish != "":
		bits.append(fish)
	if not bits.is_empty():
		out.append("%s: %s." % [rname, ", ".join(bits)])
	# 6. Calendar reminders for today and tomorrow.
	for e: Dictionary in VillageCalendar.upcoming(data, npcs, favor, active_events, region_id, day, 1, c, flags):
		if String(e["kind"]) == "hunt":
			if int(e["day"]) == day:
				var q := String(data.enemies.get(VillageHunt.quarry(data, region_id, day), {}).get("name", "beast"))
				out.append("The village hunt rides out after the %s today (bounty board)." % q)
			continue
		if ["market", "great_beast", "festival_active", "festival_month", "forage", "season"].has(String(e["kind"])):
			continue
		if String(e["kind"]) == "birthday" and named_birthday.has(String(e.get("npc_id", ""))) and int(e["day"]) == day:
			continue
		var rem := VillageCalendar.reminder_line(data, npcs, flags, e)
		if rem != "":
			out.append(rem.replace("Tomorrow: ", "Today: "))
	for rem in VillageCalendar.reminders(data, npcs, favor, active_events, region_id, day, c, flags):
		if not rem.begins_with("Tomorrow: market") and not rem.contains("great beast"):
			out.append(rem)
	# 6b. The shrine's repair (SEASON-006), while this season's set is still open.
	if region_id == SeasonTasks.REGION and not bool(c.season_tasks.get("done", false) and String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(day)):
		var shrine := SeasonTasks.restoration_line(c, data)
		if shrine != "":
			out.append(shrine)
	if region_id == SeasonTasks.REGION:
		var incense_text := SeasonTasks.incense_line(c, data, flags, day)
		if incense_text != "":
			out.append(incense_text)
	if region_id == SeasonTasks.REGION:
		var project_text := SeasonTasks.project_line(c, data, flags, day)
		if project_text != "":
			out.append(project_text)
	# 7. The season ending.
	var ending := season_ending(c, data, day, flags, region_id)
	if ending != "":
		out.append(ending)
	if region_id == SeasonTasks.REGION or not c.seasons_completed.is_empty():  # SEASON-020
		var preview := SeasonTasks.preview_line(c, data, day)
		if preview != "":
			out.append(preview)
	# 8. Eggs by the coop: lowest priority, cut first when the list is full.
	var egg := _egg_line(data, region_id, day, flags)
	if egg != "":
		out.append(egg)
	if Critters.fed_today(flags, region_id, day):  # CRIT-002
		out.append("The hens are fed")
	if out.size() > TODAY_MAX:
		out.resize(TODAY_MAX)
	return out


## "Market day today at X." or "Market day at X in 2 days."; "" when none within 3 days.
static func _market_today_line(data: GameData, region_id: String, day: int) -> String:
	var m := _market_stall(data, region_id, day)
	if m.is_empty():
		return ""
	var nm := String(m["name"])
	var off := int(m["offset"])
	if off == 0:
		return "Market day today at %s." % nm
	return "Market day at %s %s." % [nm, "tomorrow" if off == 1 else "in %d days" % off]


## TODAY-004: {name, offset} of the first market stall open within 3 days of `day`; {} when none.
static func _market_stall(data: GameData, region_id: String, day: int) -> Dictionary:
	for d in range(day, day + 4):
		for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
			if place.has("open_days") and Places.is_open(place, d):
				return {"name": String(place.get("display_name", "the market")), "offset": d - day}
	return {}


const SHORT_HINT_CHARS := 42  ## GUIDE-220: a short hint plus the HUD's " (J)" fits 46 characters.

## GUIDE-220: `line` squeezed to SHORT_HINT_CHARS keeping the verb and the target: known long forms are
## rewritten, others fall back to their first sentence, then a word-boundary cut (never "...").
static func short_hint(line: String, data: GameData = null) -> String:
	return _keep_realm_whole(line, _with_route_days(line, _short_hint_base(line, data), data), data)


## SIM-378: a word cut ("...to Qi…") never ends inside a realm display name: cut before the name instead.
static func _keep_realm_whole(line: String, short: String, data: GameData) -> String:
	if data == null or not short.ends_with("…"):
		return short
	var stem := short.trim_suffix("…")
	for r: RealmDef in data.realms:
		if r.name == "" or not line.contains(r.name) or stem.ends_with(r.name):
			continue
		var words := r.name.split(" ")
		for k in range(words.size() - 1, 0, -1):
			var part := " ".join(words.slice(0, k))
			if stem.ends_with(" " + part):
				stem = stem.substr(0, stem.length() - part.length()).strip_edges()
				var danglers := ["a", "an", "the", "to", "of", "for", "from", "at", "in", "on", "and", "or", "with", "by"]
				var w := Array(stem.split(" ", false))
				while w.size() > 1 and String(w[-1]).to_lower().rstrip(",;:.-") in danglers:
					w.remove_at(w.size() - 1)
				return " ".join(w).rstrip(",;:.-") + "…"
	return short


## GUIDE-248: a short form of a long line that names another region and its route ("in Withered Bone Marsh (9 days"
## / "(1 month and 3 days") ends with " · 9d" (the goal line's form). Forms that already carry days, lines about the
## current region and lines without a route are unchanged. Over SHORT_FAR_CHARS the region word goes first, then the days.
static func _with_route_days(line: String, short: String, data: GameData) -> String:
	var re := RegEx.new()
	re.compile(" in ([A-Z][^()]*?) \\((\\d+ (?:day|month|year)s?)")
	var m := re.search(line)
	if m == null or short == line:
		return short
	var days := _short_days(m.get_string(2))
	if days == "":
		return short
	var done := RegEx.new()
	done.compile("( · |\\()\\d+(d|mo|y)\\b")
	if done.search(short) != null:
		return short
	var full := m.get_string(1)
	var region_short := full
	if data != null:
		for id: String in data.regions:
			if String(data.regions[id].get("name", "")) == full:
				region_short = Places.short_region_name(data, id)
				break
	var open := short.rfind(" (")  # a cut can leave "(7" of the route clause: drop the fragment
	if open > 0 and short.find(")", open) < 0:
		short = short.substr(0, open)
	var with_days := short + " · " + days
	if with_days.length() <= SHORT_FAR_CHARS:
		return with_days
	for word in [", " + region_short, " in " + region_short, ", " + full, " in " + full]:
		var at := short.find(word)
		if at > 0:
			var bare := short.substr(0, at) + short.substr(at + word.length()) + " · " + days
			if bare.length() <= SHORT_FAR_CHARS:
				return bare
	return short


static func _short_hint_base(line: String, data: GameData = null) -> String:
	# GUIDE-244: the arrival line is shortened by the HUD (short_today) with the whole first name; the 42-character cut
	# below used to run first and left "Today: Blank (J)". Keep the first item whole; "+N" counts extra forage names only.
	if line.begins_with("Today in "):
		var colon := line.find(": ")
		if colon > 0:
			return line.substr(0, colon + 2) + short_today_item(line.substr(colon + 2))
	if line.begins_with(FAR_EXPLORE_PREFIX) and line.ends_with(FAR_EXPLORE_TAIL):  # SIM-274: "Far stories: <Place> (Nd)"
		var far_head := line.trim_prefix(FAR_EXPLORE_PREFIX).trim_suffix(FAR_EXPLORE_TAIL)
		var far_days := far_head.rfind(" (")
		var far_tail := far_head.substr(far_days) if far_days > 0 else ""
		var far_name := far_head.substr(0, far_days) if far_days > 0 else far_head
		far_name = far_name.substr(far_name.find("'s ") + 3) if far_name.contains("'s ") else far_name  # region names hold no "'s"; place names may
		return FAR_EXPLORE_PREFIX + cut_at_word(far_name, SHORT_HINT_CHARS - FAR_EXPLORE_PREFIX.length() - far_tail.length()) + far_tail
	if line.ends_with(FRESH_EXPLORE_TAIL) and line.begins_with("Explore "):  # SIM-263: "Explore <Place>: new stories"
		var head := line.trim_suffix(FRESH_EXPLORE_TAIL)
		var days_at := head.rfind(" (")
		if days_at > 0:  # only the other-region form "Explore <Region>'s <Place> (Nd)" has a region prefix
			head = head.substr(0, days_at)
			head = "Explore " + head.substr(head.find("'s ") + 3) if head.contains("'s ") else head
		return "Explore %s: new stories" % cut_at_word(head.trim_prefix("Explore "), SHORT_HINT_CHARS - 2 - 8 - 13)
	if line.length() <= SHORT_HINT_CHARS:
		return line
	if line.begins_with("You are ready to break through to "):  # SIM-378: keep the realm whole: "Break through to Qi Refining (98%)"
		var bm := RegEx.create_from_string("^You are ready to break through to (.+?) \\((\\d+%) chance\\)").search(line)
		if bm != null:
			var named := "Break through to %s (%s)" % [bm.get_string(1), bm.get_string(2)]
			for t: String in [named + " at a meditation spot", named, "Break through to " + bm.get_string(1)]:
				if t.length() <= SHORT_HINT_CHARS:
					return t
			return "Break through to " + bm.get_string(1)
	if line.begins_with("Your ") and line.contains(" usually holds Lv "):  # SIM-259: the art-lag line keeps its action: "Practise Stone Skin Tempering (Lv 1/3)"
		var am := RegEx.create_from_string("^Your (.+?) is Lv (\\d+); a .+? cultivator usually holds Lv (\\d+)").search(line)
		if am != null:
			var atail := " (Lv %s/%s)" % [am.get_string(2), am.get_string(3)]
			return cut_at_word("Practise " + am.get_string(1), SHORT_HINT_CHARS - atail.length()) + atail
	if line.begins_with("Equip the ") and line.contains(" from your bag"):  # SIM-145
		var eq_name := line.trim_prefix("Equip the ").split(" from your bag")[0]
		return cut_at_word("Equip %s" % eq_name, SHORT_HINT_CHARS - " (bag)".length()) + " (bag)"
	if line.begins_with("Lost the ") and line.contains(". Next one in "):  # SIM-146
		var lost := RegEx.new()
		lost.compile("^Lost the .*?\\. Next one in (\\w+) \\(~\\d+ days\\): (.*?)\\.?$")
		var lm := lost.search(line)
		if lm != null:
			var head := "Next contest in %s: " % lm.get_string(1)
			var clause := lm.get_string(2)
			clause = clause.substr(0, 1).to_upper() + clause.substr(1)
			var tight := head + short_hint(clause, data)
			return tight if tight.length() <= SHORT_HINT_CHARS else cut_at_word(tight, SHORT_HINT_CHARS)
	if line.begins_with("Rank ") and line.contains(" contribution") and line.contains(" pays "):  # SIM-227
		var rm := RegEx.create_from_string("^Rank \\d+ needs \\d+ contribution.*?: (.+?) pays (\\d+)").search(line)
		if rm != null:
			var rtail := " (+%s)" % rm.get_string(2)
			return cut_at_word("Mission: " + rm.get_string(1), SHORT_HINT_CHARS - rtail.length()) + rtail
	if line.begins_with("Sect mission: ") and line.contains(" contribution toward "):  # SIM-133
		var mm := RegEx.create_from_string("^Sect mission: (.+?) \\(\\+(\\d+) contribution toward (.+)\\)$").search(line)
		if mm != null:
			var full := "Mission: %s (+%s for %s)" % [mm.get_string(1), mm.get_string(2), mm.get_string(3)]
			if full.length() <= SHORT_HINT_CHARS:
				return full
			var tail := " (+%s)" % mm.get_string(2)
			return cut_at_word("Mission: " + mm.get_string(1), SHORT_HINT_CHARS - tail.length()) + tail
	if line.begins_with("Your sect treasury hands out the "):  # SIM-224: the plain cut dropped the manual and the claim ("...hands out the Azure")
		var om := RegEx.create_from_string("^Your sect treasury hands out the (.+?) \\(qi x[\\d.]+, yours x[\\d.]+\\) for (\\d+) contribution \\(you have (\\d+)\\)\\.( Claim it at the sect treasury.*)?$").search(line)
		if om != null:
			var cost := om.get_string(2)
			var lead := "Claim: " if om.get_string(4) != "" else "Save for "
			var tail := " (%s)" % cost
			return cut_at_word(lead + om.get_string(1), SHORT_HINT_CHARS - tail.length()) + tail
	if line.begins_with("You hold the ") and line.contains(" manual: learn it from the Inventory"):  # SIM-224
		var hm := RegEx.create_from_string("^You hold the (.+?) manual: learn it").search(line)
		if hm != null:
			return cut_at_word("Learn method: " + hm.get_string(1), SHORT_HINT_CHARS)
	var fight := _short_fight(line, data)
	if fight != "":
		return fight
	# GUIDE-348: the home line's reason is the point ("Home to Qingshi (10d): Winter task: Ice Perch"); the 42-char cut
	# dropped the item after the second ": ". Keep the item: the whole line, else without "task", else "Home (10d): ...", else the item cut once.
	if line.begins_with("Home to Qingshi ("):
		var compact := "Home " + line.trim_prefix("Home to Qingshi ")
		# SIM-105: a season-task reason names the place, not "Home" (it read as a task): "Qingshi (10d): season task, Peach-Blossom Bream".
		var task_at := line.find(" task: ")
		var lead_end := line.find("): ")
		if task_at > lead_end and lead_end > 0:
			var place_days := line.substr("Home to ".length(), lead_end + 1 - "Home to ".length())
			var item := line.substr(task_at + " task: ".length())
			for t: String in [line, line.replace(" task: ", ": "), "%s: season task, %s" % [place_days, item], "%s: task, %s" % [place_days, item]]:
				if t.length() <= SHORT_HINT_CHARS:
					return t
			var lead := "%s: season task, " % place_days
			return lead + cut_at_word(item, SHORT_HINT_CHARS - lead.length())
		for t: String in [line, line.replace(" task: ", ": "), compact.replace(" task: ", ": ")]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
		var colon2 := compact.replace(" task: ", ": ").find(": ")
		if colon2 > 0:
			var tight := compact.replace(" task: ", ": ")
			var head := tight.substr(0, colon2 + 2)
			return head + cut_at_word(tight.substr(colon2 + 2), SHORT_HINT_CHARS - head.length())
	var re := RegEx.new()
	# GUIDE-294: friend lines keep the whole name.
	re.compile("^Congratulate (.+?) on .+ \\(\\d+ days? left\\)$")
	var congrats := re.search(line)
	if congrats != null:
		return "Congratulate %s" % congrats.get_string(1)
	# GUIDE-308: "Season task for Qingshi: Catch a summer bass at the Cloud Pond (0/1), ..." -> "Season (Qingshi): Catch a summer bass 0/1"
	re.compile("^Season task for Qingshi: (.+?) at the (.+?) \\((\\d+/\\d+)\\)")
	var away := re.search(line)
	if away != null:
		for t: String in ["Season (Qingshi): %s at %s %s" % [away.get_string(1), away.get_string(2), away.get_string(3)], "Season (Qingshi): %s %s" % [away.get_string(1), away.get_string(3)]]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
		# GFX-302: a long item name ("Gather 2 Qi Condensing Grass") was cut to "Gather 2 Qi…": drop the "for the ..." tail and the
		# home place before cutting words out of the item.
		var core_task := away.get_string(1)
		for tail: String in [" for ", " from "]:
			var at := core_task.find(tail)
			if at > 0:
				core_task = core_task.substr(0, at)
		var compact := "Season: %s %s" % [core_task.rstrip("."), away.get_string(3)]
		if compact.length() <= SHORT_HINT_CHARS and core_task.length() > SHORT_HINT_CHARS - "Season (Qingshi):  ".length() - away.get_string(3).length():
			return compact
		# GUIDE-338: never the bare count; keep the task cut at a word and the n/m.
		var away_budget := SHORT_HINT_CHARS - "Season (Qingshi):  ".length() - away.get_string(3).length()
		return "Season (Qingshi): %s %s" % [cut_at_word(away.get_string(1), away_budget), away.get_string(3)]
	# GUIDE-343/352: "Season task: Land a Lotus Bass at Misty Pond Jetty in Misty Forest (3d)" keeps the item, the region and the
	# road days; the place goes first when the line is too long.
	re.compile("^Season task: (.+?) at ([^(,]+?) in ([A-Z][A-Za-z ]+?)(?: \\((\\d+d)\\))?(?: \\(\\d+/\\d+\\))?(?:, \\d+ days? left.*)?$")
	var far_task := re.search(line)
	if far_task == null:
		re.compile("^Season task: (.+?) at ([^(,]+?) \\(([A-Z][A-Za-z ]+?), (\\d+d)\\)(?: \\(\\d+/\\d+\\))?(?:, \\d+ days? left.*)?$")
		far_task = re.search(line)
	if far_task != null:
		var days_txt := " (%s)" % far_task.get_string(4) if far_task.get_string(4) != "" else ""
		for t: String in ["%s: %s, %s%s" % [far_task.get_string(1), far_task.get_string(2), far_task.get_string(3), days_txt], "%s: %s%s" % [far_task.get_string(1), far_task.get_string(3), days_txt]]:
			if t.length() <= SHORT_FAR_CHARS:
				return t
		return "%s: %s%s" % [cut_at_word(far_task.get_string(1), maxi(10, SHORT_FAR_CHARS - far_task.get_string(3).length() - days_txt.length() - 2)), far_task.get_string(3), days_txt]
	re.compile("^Season task: (.+?) (at [^(,]+?)(?: \\(\\d+/\\d+\\))?(?:, \\d+ days? left.*)?$")
	var task_line := re.search(line)
	if task_line != null:
		for t: String in ["Season task: %s %s" % [task_line.get_string(1), task_line.get_string(2)], "%s %s" % [task_line.get_string(1), task_line.get_string(2)]]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
	# GUIDE-311: "Invite <name> into the <sect>[ in <region>]: you would train together" -> "Invite <name> to your sect"
	re.compile("^Invite (.+?) into the .+?: you would train together")
	var invite := re.search(line)
	if invite != null:
		return "Invite %s to your sect" % invite.get_string(1)
	# SIM-050: "<Name> (<realm>) here would spar with you: ..." was cut to "<Name> (<realm>) here", the same as the pointers line.
	re.compile("^(.+?) \\(.+?\\) here would spar with you")
	var spar := re.search(line)
	if spar != null:
		return "Spar with %s" % spar.get_string(1)
	re.compile("^(.+?) \\(.+?\\) here could point out flaws in your (.+?)\\.")
	var flaws := re.search(line)
	if flaws != null:
		for t: String in ["Pointers: %s on %s" % [flaws.get_string(1), flaws.get_string(2)], "Pointers from %s" % flaws.get_string(1)]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
	re.compile("^Meditate beside (.+?) at ")
	var sit := re.search(line)
	if sit != null:
		return "Sit with %s" % sit.get_string(1)
	re.compile("^Cultivate with (.+?) at ")  # SIM-314
	var dual := re.search(line)
	if dual != null:
		return "Cultivate with %s%s" % [dual.get_string(1), ", try for a child" if line.contains("try for a child") else ""]  # SIM-323
	# GUIDE-284: "Ask Elder Mo in Qingshi Village where to begin; he also teaches ..." -> "Ask Elder Mo in Qingshi where to begin"
	re.compile("^Ask (.+?) in (.+?) where to begin[.;]")
	var begin := re.search(line)
	if begin != null:
		var town := begin.get_string(2)
		if data != null:
			for id: String in data.regions:
				if String(data.regions[id].get("name", "")) == town:
					town = Places.short_region_name(data, id)
					break
		var begin_short := "Ask %s in %s where to begin" % [begin.get_string(1), town]
		if begin_short.length() <= SHORT_HINT_CHARS:
			return begin_short
	# GUIDE-283: GUIDE-278's friendship lines keep the whole item and villager name.
	# SIM-105: friend-progress lines keep their "n/goal" favor figure (cut the verb clause, never the figure). SIM-113: the figure
	# counts inside the SHORT_HINT_CHARS budget; a name too long for it is cut at a word.
	re.compile("^(Make a friend|Become friends): lend (.+?) a hand(?: tomorrow)? \\(.*favor (\\d+)/(\\d+)\\)")
	var lend := re.search(line)
	if lend != null:
		var fig := " %s/%s" % [lend.get_string(3), lend.get_string(4)]
		for t: String in ["%s: lend %s a hand" % [lend.get_string(1), lend.get_string(2)], "%s: lend %s" % [lend.get_string(1), lend.get_string(2)], "Lend %s a hand" % lend.get_string(2)]:
			if t.length() + fig.length() <= SHORT_HINT_CHARS:
				return t + fig
		return cut_at_word("Lend %s" % lend.get_string(2), SHORT_HINT_CHARS - fig.length()) + fig
	re.compile("^(?:Grow closer|Become friends): give (.+?) the (.+?) they like(?:, on sale here)? \\(favor (\\d+)/(\\d+)\\)")
	var gift := re.search(line)
	if gift != null:
		var gfig := " %s/%s" % [gift.get_string(3), gift.get_string(4)]
		for t: String in ["Grow closer: %s for %s" % [gift.get_string(2), gift.get_string(1)], "Gift for %s: %s" % [gift.get_string(1), gift.get_string(2)], "Gift %s: %s" % [gift.get_string(1), gift.get_string(2)]]:
			if t.length() + gfig.length() <= SHORT_HINT_CHARS:
				return t + gfig
		# Villager and item together are too long: the item alone beats a cut name; SIM-113: the figure counts in the budget.
		var item_only := "Gift: %s" % gift.get_string(2)
		# GUIDE-283 keeps the whole item name even when it alone overruns (test_short_hint_names).
		return (item_only if item_only.length() + gfig.length() <= SHORT_HINT_CHARS else gift.get_string(2)) + gfig
	re.compile("^Become friends: buy (.+?)(?: at .+? \\(\\d+ stones\\))? for (.+?)(?:, who likes it)? \\(favor (\\d+)/(\\d+)\\)")
	var buy := re.search(line)
	if buy != null:
		var bfig := " %s/%s" % [buy.get_string(3), buy.get_string(4)]
		for t: String in ["Buy %s for %s" % [buy.get_string(1), buy.get_string(2)], "Buy %s" % buy.get_string(1)]:
			if t.length() + bfig.length() <= SHORT_HINT_CHARS:
				return t + bfig
		return cut_at_word("Buy %s" % buy.get_string(1), SHORT_HINT_CHARS - bfig.length()) + bfig
	re.compile("^Grow closer: (.+?)'s birthday (?:in (\\d+) days?|is today); a (.+?) would mean a lot\\.|^Grow closer: (.+?)'s birthday is today: give the (.+?)\\.")
	var bday := re.search(line)
	if bday != null:
		var who := bday.get_string(1) if bday.get_string(1) != "" else bday.get_string(4)
		var what := bday.get_string(3) if bday.get_string(3) != "" else bday.get_string(5)
		var days := ("%sd" % bday.get_string(2)) if bday.get_string(2) != "" else "today"
		for t: String in ["Birthday: %s for %s (%s)" % [what, who, days], "Birthday: %s for %s" % [what, who], "Birthday gift: %s" % what, what]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
	# FOLK-044: never cut the friend's name; _with_route_days adds the days.
	re.compile("^Rest with (.+?) in (.+?) \\(\\d+ (?:day|month|year)s?\\): a sworn friend")
	var rest := re.search(line)
	if rest != null:
		for t: String in ["Rest with %s in %s" % [rest.get_string(1), rest.get_string(2)], "Rest with %s" % rest.get_string(1)]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
	re.compile("^Grow closer: share tea at (.+?)'s \\(favor (\\d+)/(\\d+)\\)")
	var tea := re.search(line)
	if tea != null:
		for t: String in ["Tea at %s's (%s/%s)" % [tea.get_string(1), tea.get_string(2), tea.get_string(3)], "Tea at %s's" % tea.get_string(1), "Tea: %s" % tea.get_string(1)]:
			if t.length() <= SHORT_HINT_CHARS:
				return t
	# GUIDE-229: "Short on stones: fish at Village Pond Jetty, about 2 a day." -> "Fish at Village Pond Jetty: ~2 a day"
	re.compile("^Short on stones: (\\w+) at (.+?), about (\\d+) a day")
	var purse := re.search(line)
	if purse != null:
		var tight := "%s at %s: ~%s a day" % [purse.get_string(1).capitalize(), purse.get_string(2), purse.get_string(3)]
		return tight if tight.length() <= SHORT_HINT_CHARS else "%s: ~%s stones a day" % [purse.get_string(1).capitalize(), purse.get_string(3)]
	# GUIDE-228: "Eat an Eel Congee before you fight the Mist Fox: Even 55 -> 63." -> "Eat Eel Congee: 55 -> 63"
	re.compile("^(Eat|Cook) (?:an? )?(.+?)(?: at .+?)? before you fight the .+?[:(] ?\\w+ (\\d+) -> (\\d+)")
	var meal := re.search(line)
	if meal != null:
		var meal_short := "%s %s: %s -> %s" % [meal.get_string(1), meal.get_string(2), meal.get_string(3), meal.get_string(4)]
		if meal_short.length() <= SHORT_HINT_CHARS:
			return meal_short
		return "%s: %s -> %s" % [meal.get_string(1), meal.get_string(3), meal.get_string(4)]
	# GUIDE-245: "Hunter Ma in Qingshi Village can teach you Iron Fist (12 days away)." -> "No fighting style: Hunter Ma, Qingshi"
	# GUIDE-246: only the first sentence counts (a realm clause may follow); region by short name, days when they fit.
	re.compile("^(.+?) in (.+?) can teach you .+? \\((\\d+) days? away\\)\\.")
	var far_teach := re.search(line)
	if far_teach != null:
		var place := far_teach.get_string(2)
		if data != null:
			for id: String in data.regions:
				if String(data.regions[id].get("name", "")) == place:
					place = Places.short_region_name(data, id)
					break
		else:
			place = place.split(" ")[0]
		for lead in ["No fighting style: ", "No style: "]:
			var far_named: String = lead + "%s, %s" % [far_teach.get_string(1), place]
			var days := " (%sd)" % far_teach.get_string(3)  # the days suffix may overrun the cap (the HUD cap is 84)
			if far_named.length() <= SHORT_HINT_CHARS:
				return far_named + days
	# GUIDE-238: "Hunter Ma can teach you Iron Fist (favor 12/15); Hunter Ma likes Venison." -> "Hunter Ma teaches Iron Fist (favor 12/15)"
	re.compile("^(.+?) can teach you (.+?)( \\(favor \\d+/\\d+\\))?(?:;.*?)?(?: in .+?)?\\.$")
	var teach := re.search(line)
	if teach != null:
		var taught := "%s teaches %s%s" % [teach.get_string(1), teach.get_string(2), teach.get_string(3)]
		for lead in ["No fighting style: ", "No style: "]:  # GUIDE-239: say what is missing, the teacher named
			for tail in [teach.get_string(3), ""]:
				var named: String = lead + "%s teaches %s%s" % [teach.get_string(1), teach.get_string(2), tail]
				if named.length() <= SHORT_HINT_CHARS + (4 if tail == "" else 0) * int(lead == "No fighting style: "):
					return named
		if taught.length() <= SHORT_HINT_CHARS:
			return taught
	# "You know no fighting style. Manual: Iron Fist at the Merchant Sun teaches ..." -> "No fighting style: Iron Fist at the merchant"
	re.compile("^You know no fighting style\\. (?:Manual|Look for the Manual): (.+?)(?: at (?:the )?(.+?))? (?:teaches|is sold|sells)\\b")
	var m := re.search(line)
	if m != null:
		var style := m.get_string(1)
		var where := m.get_string(2)
		if where != "":
			if where.begins_with("Merchant "):
				where = "the merchant"
			var tried := "No fighting style: %s at %s" % [style, where]
			if tried.length() <= SHORT_HINT_CHARS:
				return tried
			var brief := "No style: %s at %s" % [style, where]  # GUIDE-246: say where, even when the long lead will not fit
			if brief.length() <= SHORT_HINT_CHARS:
				return brief
		var plain := "No fighting style: " + style
		if plain.length() <= SHORT_HINT_CHARS:
			return plain
	# "Chore: ..." style hints keep the head up to the first colon-led target.
	var first := line
	for sep in [". ", "; "]:
		var at := first.find(sep)
		if at > 0:
			first = first.substr(0, at)
	first = first.rstrip(".:;, ")
	if first.length() <= SHORT_HINT_CHARS:
		return first
	# Drop a trailing parenthetical or "for/to ..." tail, then cut at a word boundary.
	var cut := first.substr(0, SHORT_HINT_CHARS + 1)
	var space := cut.rfind(" ")
	cut = cut.substr(0, space) if space > 0 else cut.substr(0, SHORT_HINT_CHARS)
	var open := cut.rfind(" (")  # SIM-123: a cut inside a parenthetical leaves "(the": drop the fragment
	if open > 0 and cut.find(")", open) < 0:
		cut = cut.substr(0, open)
	return _guard_names(first, drop_trailing_stop_words(cut.rstrip(" .:;,-(")), data)


## GUIDE-283: verbs a cut must not end on besides STOP_WORDS.
## GUIDE-284: also interrogatives and prepositions ("Ask Elder Mo in Qingshi Village where").
const DANGLING_WORDS: PackedStringArray = ["give", "grow", "ask", "buy", "sell", "visit", "talk", "see", "where", "what", "how", "who", "when", "why", "on", "from", "into", "about", "your", "his", "her", "their"]

## GUIDE-283: `cut` (a prefix of `full`) never ends inside an item or villager name: if it does, drop the partial
## name and any dangling words; under ~20 chars, fall back to the first clause up to ':' plus the whole name.
static func _guard_names(full: String, cut: String, data: GameData) -> String:
	if data == null or cut.length() >= full.length():
		return cut
	var names: Array[String] = []
	for id: String in data.items:
		names.append(String(data.items[id].get("name", id)))
	for id: String in data.npcs:
		names.append(String(data.npcs[id].get("name", id)))
	for n in names:
		if n.length() < 3:
			continue
		var at := full.find(n)
		while at >= 0:
			if cut.length() > at and cut.length() < at + n.length():
				var before := drop_trailing_stop_words(full.substr(0, at).rstrip(" .:;,-("))
				while true:
					var sp := before.rfind(" ")
					if sp <= 0 or not DANGLING_WORDS.has(before.substr(sp + 1).to_lower()):
						break
					before = drop_trailing_stop_words(before.substr(0, sp))
				if before.length() >= 20:
					return before
				var colon := full.find(":")
				var alone := (full.substr(0, colon + 1) + " " + n) if colon > 0 else n
				return alone if alone.length() <= SHORT_HINT_CHARS else n
			at = full.find(n, at + 1)
	return cut


## GUIDE-223: words a shortened line must not end on.
const STOP_WORDS: PackedStringArray = ["a", "an", "the", "and", "or", "by", "to", "of", "in", "at", "for", "with"]

## GUIDE-223: `text` without trailing stop words ("Mugwort by the" -> "Mugwort"), and without trailing punctuation.
static func drop_trailing_stop_words(text: String) -> String:
	var t := text.rstrip(" .:;,-(")
	while true:
		var space := t.rfind(" ")
		if space <= 0 or not STOP_WORDS.has(t.substr(space + 1).to_lower()):
			break
		t = t.substr(0, space).rstrip(" .:;,-(")
	return t


## GUIDE-223: `text` without a trailing place phrase as a whole ("Mugwort by the path" -> "Mugwort",
## "Hen's Egg by the coop (2 left)" -> "Hen's Egg (2 left)"); unchanged when nothing would be left.
static func short_today_phrase(text: String) -> String:
	var re := RegEx.new()
	re.compile("^(.+?) (?:by|in|at|near) (?:the )?[^()]+?( \\(.*\\))?$")
	var m := re.search(text)
	if m == null:
		return text
	return drop_trailing_stop_words(m.get_string(1)) + m.get_string(2)


## GUIDE-243: the HUD Today chip's text for the body of an arrival line ("Willow Branch and Mugwort by the path, rain."
## -> "Willow Branch +1"): the first thing's whole name, plus "+N" when the forage phrase names N more.
static func short_today_item(body: String) -> String:
	body = body.rstrip(".")
	var re := RegEx.new()
	re.compile("^(.+?) by the path(?: \\(.*?\\))?(?:,|$)")
	var m := re.search(body)
	if m != null:
		var names := m.get_string(1)
		var forms: Array = [
			["^([^,]+), ([^,]+) and (\\d+) more$", 1],
			["^([^,]+) and (\\d+) more$", 0],
			["^([^,]+) and ([^,]+)$", 1],
			["^([^,]+)$", 0],
		]
		for form: Array in forms:
			var f := RegEx.new()
			f.compile(String(form[0]))
			var fm := f.search(names)
			if fm == null:
				continue
			var extra := int(form[1])
			if fm.get_group_count() == 3:
				extra += int(fm.get_string(3))
			elif fm.get_group_count() == 2 and String(form[0]).contains("\\d+"):
				extra += int(fm.get_string(2))
			return fm.get_string(1) + (" +%d" % extra if extra > 0 else "")
	var comma := body.find(", ")
	return short_today_phrase(body.substr(0, comma) if comma >= 0 else body)


## GUIDE-223: the short form of a HUD fight line: "Easy fight: Wild Boar in Withered Bone Marsh (9 days, 99 in 100)" ->
## "Easy fight: Wild Boar, Bone Marsh · 99%"; "Hunting: Blood-Eyed Wolf in Withered Bone Marsh (3 days left)" ->
## "Hunting: Blood-Eyed Wolf, Bone Marsh". Other lines are returned unchanged.
static func short_fight_line(line: String, data: GameData) -> String:
	var fight := _short_fight(line, data)
	if fight != "":
		return fight
	var re := RegEx.new()
	re.compile("^Hunting: (.+?)(?: in (.+?))? \\(\\d+ days? left\\)$")
	var m := re.search(line)
	if m == null:
		return line
	var foe := m.get_string(1)
	var where := m.get_string(2)
	if where == "":
		return "Hunting: " + foe
	if data != null:
		for id: String in data.regions:
			if String(data.regions[id].get("name", "")) == where:
				where = Places.short_region_name(data, id)
	var tried := "Hunting: %s, %s" % [foe, where]
	return tried if tried.length() <= SHORT_HINT_CHARS else "Hunting: " + foe


## GUIDE-247: a short hint that names another region may run this long once it carries the route days.
const SHORT_FAR_CHARS := 50

## GUIDE-247: "9 days" -> "9d", "1 month" -> "1mo", "" for anything else (the goal line's "· Nd" form).
static func _short_days(duration: String) -> String:
	var re := RegEx.new()
	re.compile("^(\\d+) (day|month|year)s?$")
	var m := re.search(duration.strip_edges())
	if m == null:
		return ""
	return "%sd" % m.get_string(1) if m.get_string(2) == "day" else ("%smo" % m.get_string(1) if m.get_string(2) == "month" else "%sy" % m.get_string(1))


## GUIDE-222: "Easy fight: Wild Boar, Bone Marsh · 99%" from "Easy fight: Chore for Headman Zhou: Wild Boar in
## Withered Bone Marsh (9 days, 99 in 100)". Drops the chore giver, then the region, until it fits; "" when `line` is no fight line.
static func _short_fight(line: String, data: GameData) -> String:
	var re := RegEx.new()
	re.compile("^Sect trial for (.+?): (.+) \\((\\d+) in 100\\)$")  # SIM-395
	var tm := re.search(line)
	if tm != null:
		return "Sect trial for %s: %s · %s%%" % [tm.get_string(1), tm.get_string(2), tm.get_string(3)]
	re.compile("^(Easy fight|Fair fight): (.+) \\((?:(.+), )?(\\d+) in 100\\)$")
	var m := re.search(line)
	if m == null:
		return ""
	var rest := m.get_string(2)
	var tail := " · %s%%" % m.get_string(4)
	var head := m.get_string(1) + ": "
	var route := _short_days(m.get_string(3))  # GUIDE-247: how far, in the goal line's "Nd" form
	var chore := rest.find(": ")
	var is_chore := rest.begins_with("Chore for ") and chore > 0
	var no_chore := rest.substr(chore + 2) if is_chore else rest
	var giver := rest.substr(10, chore - 10) if is_chore else ""  # GUIDE-267: who has the job
	# GUIDE-269: a trailing "(Bounty Board)" / "(mission board, Hall)" / "(explore Place)" says where to start the fight.
	var place_re := RegEx.new()
	place_re.compile("^(.+?) \\((Bounty Board|Hunters' Bounty Board[^)]*|mission board[^)]*|explore [^)]*)\\)$")
	var pm := place_re.search(no_chore)
	var place_clause := ""
	if pm != null:
		no_chore = pm.get_string(1)
		place_clause = pm.get_string(2)
	var foe := no_chore
	var where := ""
	var at := no_chore.find(" in ")
	if at > 0:
		foe = no_chore.substr(0, at)
		where = no_chore.substr(at + 4)
		if data != null:
			for id: String in data.regions:
				if String(data.regions[id].get("name", "")) == where:
					where = Places.short_region_name(data, id)
	if place_clause != "":  # GUIDE-269: the clause says what kind of fight it is and where; the prefix and region go
		where = ""
		for prefix in ["Bounty: ", "Sect mission: ", "Explore here: "]:
			if foe.begins_with(prefix):
				foe = foe.substr(prefix.length())
	# GUIDE-267: a chore keeps "(ask <giver>)"; the region goes first, then the giver shrinks to its last word, then goes.
	var asks: Array[String] = []
	if giver != "":
		asks.append(" (ask %s)" % giver)
		var words := giver.split(" ")
		for i in range(1, words.size()):  # SECT-034: drop leading words one at a time, keeping the title longest
			asks.append(" (ask %s)" % " ".join(words.slice(i)))
	if place_clause != "":
		asks.append(" (%s)" % place_clause)
		var lead := place_clause.get_slice(" · ", 0)
		if lead != place_clause:
			asks.append(" (%s)" % lead)
		var first := lead.get_slice(", ", 0)
		if first != lead:
			asks.append(" (%s)" % first)
	asks.append("")
	var tries: Array[String] = []
	if where != "":
		if route != "":
			var far := head + foe + ", " + where + " · " + route + tail
			if far.length() <= SHORT_FAR_CHARS:
				return far
		tries.append(head + foe + ", " + where + tail)
	for ask in asks:
		var t := head + foe + ask + tail
		if ask != "" and t.length() <= SHORT_ASK_CHARS:
			return t
		tries.append(t)
	for t in tries:
		if t.length() <= SHORT_HINT_CHARS:
			return t
	return tries[tries.size() - 1]


## GUIDE-269: the place type each easy-fight kind starts at, and the clause naming it: " (Bounty Board)",
## " (Hunters' Bounty Board, Fallen Star · 10d)" when the board is in another region, " (mission board, <Hall>)", " (explore <place>)".
const FIGHT_PLACE_TYPES := {"bounty": "bounty_board", "mission": "sect_hall", "explore": "explore"}
static func _fight_place_name(c: CharacterData, data: GameData, region_id: String, kind: String) -> String:
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("type", "")) != String(FIGHT_PLACE_TYPES.get(kind, "")):
			continue
		if kind == "mission":
			if Sects.hall_serves(c, p):
				return String(p.get("display_name", ""))
			continue
		return String(p.get("display_name", ""))
	return ""


static func _place_clause(c: CharacterData, data: GameData, region_id: String, kind: String) -> String:
	if region_id == "" or not FIGHT_PLACE_TYPES.has(kind):
		return ""
	var here := _fight_place_name(c, data, region_id, kind)
	if kind == "explore":
		return " (explore %s)" % GameData.plain_name(here) if here != "" else ""
	var lead := "mission board, " if kind == "mission" else ""
	if here != "":
		return " (%s%s)" % [lead, here] if kind == "mission" else " (Bounty Board)"
	var pick := func(r: String) -> String: return _fight_place_name(c, data, r, kind)
	var far := nearest_selling(c, data, region_id, pick)
	if far.is_empty():
		return ""
	var days := _short_days(Calendar.format_duration(int(far["days"])))
	return " (%s%s, %s · %s)" % [lead, far["result"], Places.short_region_name(data, String(far["region_id"])), days]


## GUIDE-267: a chore's "(ask Qiu)" may run this long: a beast name alone leaves the newcomer with no one to ask.
const SHORT_ASK_CHARS := 56


## GUIDE-267: the first Easy/Fair fight the HUD shows, when it is a chore given in `region_id`: {"place": the giver's
## display_name}, else {} (explore fights and chores elsewhere are not targeted yet). The giver is found by its display
## name in the line's label.
static func fight_target(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int = 0, people: Dictionary = {}, favor: Dictionary = {}) -> Dictionary:
	var fights := fair_fights(c, data, flags, today, region_id, people, favor)
	var order := hud_fight_order(fights)
	if order.is_empty():
		return {}
	var top: Dictionary = order[0]
	var kind := String(top.get("kind", ""))
	if kind != "deed":
		# GUIDE-269: bounty boards, mission halls and explore sites in this region.
		if FIGHT_PLACE_TYPES.has(kind) and (kind != "explore" or int(top.get("days", 0)) == 0):
			var name := _fight_place_name(c, data, region_id, kind)
			return {"place": name} if name != "" else {}
		return {}
	var label := String(top.get("short", top.get("label", "")))
	var places: Array = data.regions.get(region_id, {}).get("places", [])
	for place: Dictionary in places:
		if String(place.get("type", "")) == "deed_giver" and label.begins_with("Chore for %s:" % place.get("display_name", "")):
			return {"place": String(place.get("display_name", ""))}
	return {}


## GUIDE-222: the HUD goal line in <= SHORT_GOAL_CHARS: "(N days)" -> "· Nd", full region names -> short names,
## "Talk to X in R" -> "See X in R", then the word-boundary cut of short_hint.
const SHORT_GOAL_CHARS := 46
static func short_goal(goal_line: String, data: GameData) -> String:
	var line := compact_goal(goal_line, data)
	if line.length() <= SHORT_GOAL_CHARS or _goal_keeps_whole(line):
		return line
	var cut := line.substr(0, SHORT_GOAL_CHARS)  # one char short of the limit's end: the ellipsis takes the last
	var space := cut.rfind(" ")
	cut = cut.substr(0, space) if space > 0 else cut.substr(0, SHORT_GOAL_CHARS - 1)
	return drop_trailing_stop_words(cut.rstrip(" .:;,-(")) + "\u2026"


## WU-767: "Goal: Finish a mission for an Inner Disciple at the Azure Hall mission board: <note>" without " at the ...
## mission board" (also the "... in Azure Peak (2d)" form), so the tier mission note fits the HUD's two rows. Pure.
static func drop_mission_board(line: String) -> String:
	if not line.contains("Finish a mission for ") or not line.contains(" mission board"):
		return line
	var a := line.find(" at the ")
	var b := line.find(" mission board")
	if a < 0 or b < a:
		return line
	var end := b + " mission board".length()
	var rest := line.substr(end)
	var paren := rest.find(": ")
	if paren > 0:  # " in Azure Peak (2d)" between the board and the note
		rest = rest.substr(paren)
	return line.substr(0, a) + rest


## WU-626: a closed road's "(opens at ...)" line up to 14 chars over the limit is kept whole (GUIDE-284).
static func _goal_keeps_whole(line: String) -> bool:
	return line.length() <= SHORT_GOAL_CHARS + 14 and line.ends_with(")") and line.contains(" (opens at ")


## WU-626: the goal line with every shortening except the word cut: "(N days)" -> "· Nd", short region names,
## "Talk to" -> "See", the manual step dropped. The HUD shows this whole when it fits its two rows.
static func compact_goal(goal_line: String, data: GameData) -> String:
	var line := goal_line
	if line.length() <= SHORT_GOAL_CHARS:
		return line
	# WU-739: the report goal's "why" tail and its doubled day count ("(10d): ... there. (10 days)") live in the hints.
	line = line.replace(": new disciples get their issue there.", "")
	var dup := RegEx.new()
	dup.compile(" \\(\\d+d\\) (\\(\\d+ days?\\))$")
	var dm := dup.search(line)
	if dm != null:
		line = line.substr(0, dm.get_start()) + " " + dm.get_string(1)
	var re := RegEx.new()
	re.compile(" \\((\\d+) days?\\)$")
	var m := re.search(line)
	if m != null:
		line = line.substr(0, m.get_start()) + " · %sd" % m.get_string(1)
	for id: String in data.regions:
		var full := String(data.regions[id].get("name", ""))
		if full != "" and line.contains(full):
			line = line.replace(full, Places.short_region_name(data, id))
	line = line.replace("Goal: Talk to ", "Goal: See ")
	if line.length() <= SHORT_GOAL_CHARS:
		return line
	# SIM-111: a locked teacher's favor figure outranks the place name.
	var gap_re := RegEx.new()
	gap_re.compile(" in [^(:]+ (\\(favor \\d+/\\d+\\))$")
	var gm := gap_re.search(line)
	if gm != null:
		line = line.substr(0, gm.get_start()) + " " + gm.get_string(1)
		if line.length() <= SHORT_GOAL_CHARS:
			return line
	# GUIDE-285: the manual step ("...: buy Cloud-Parting Palm at the Pedlar, 40 stones") lives in the hints; the row keeps the goal whole.
	if line.contains("Learn your first technique: "):
		return line.get_slice("Learn your first technique", 0) + "Learn your first technique"
	return line


## SIM-260: days of qi pace history needed before the pace warning may use the recent pace.
const LIFESPAN_PACE_MIN_HISTORY_DAYS := 120


## LIFE-003: urgent line when the next realm is out of reach before old age (past Qi Refining 1).
## SIM-257: with `today` >= 0 the years needed use the recent real qi pace when it is faster than the nominal
## meditation rate, the same rule as the character sheet's "at your recent pace" line (pills, spirit stones and
## seclusion are not in the nominal rate, so it called a ~11-year climb 570 years).
static func lifespan_pace_hint(c: CharacterData, data: GameData, density: float = 1.0, region_id: String = "", today: int = -1) -> String:
	if c.realm_index == 0 and c.stage == 0:
		return ""
	if region_id != "":
		density = maxf(density, Cultivation.pace_density(c, data, region_id))  # LIFE-004
	var need := Cultivation.years_to_next_realm(c, data, density)
	if today >= 0:
		# SIM-260: the first months have no pace yet, and a standstill (waiting for a pill, no qi gained recently) is the pill
		# line's business, not a verdict on the pace: the warning stays quiet there.
		if Cultivation.pace_history_days(c, today) < LIFESPAN_PACE_MIN_HISTORY_DAYS:
			return ""
		var recent := Cultivation.years_to_next_realm_recent(c, data, today)
		if recent < 0.0:
			return ""
		if recent >= 0.0 and recent < need:
			need = recent
	if need < 0.0 or need <= float(Cultivation.years_left(c, data)):
		return ""
	var next_name: String = data.realms[c.realm_index + 1].name
	return "At this pace you die before %s: ~%d yrs needed, %d left" % [next_name, ceili(need), Cultivation.years_left(c, data)]


## LIFE-005: the one best remedy for the urgent pace line ("" when the pace line is silent or nothing fits).
## First match wins: a richer-qi region within LIFE_REMEDY_REGION_DAYS road days whose density brings the next
## realm within the years left; a lifespan art still to level; a lifespan manual a merchant within BEST_BUY_DAYS
## sells at a price the player can pay; a longevity pill in the bag. <= 84 chars.
const LIFE_REMEDY_REGION_DAYS := 3
static func lifespan_remedy(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1) -> String:
	if region_id == "" or not data.regions.has(region_id) or lifespan_pace_hint(c, data, 1.0, region_id, today) == "":
		return ""
	var line := _remedy_region(c, data, region_id)
	if line == "":
		line = _remedy_practise(c, data)
	if line == "":
		line = _remedy_manual(c, data, region_id, flags)
	if line == "":
		line = _remedy_pill(c, data)
	return line


static func _remedy_region(c: CharacterData, data: GameData, region_id: String) -> String:
	var map := _route_day_map(c, data, region_id, -1)
	var days_map: Dictionary = map["days"]
	var here := Cultivation.pace_density(c, data, region_id)
	var left := float(Cultivation.years_left(c, data))
	var best_id := ""
	var best_key: Array = []
	for r: String in map["order"]:
		var d := int(days_map[r])
		if r == region_id or d > LIFE_REMEDY_REGION_DAYS:
			continue
		var dens := Exploration.qi_density(data, r, {}, -1, c)
		if dens <= here:
			continue
		var need := Cultivation.years_to_next_realm(c, data, dens)
		if need < 0.0 or need > left:
			continue
		var key: Array = [d, -dens, r]
		if best_key.is_empty() or key < best_key:
			best_key = key
			best_id = r
	if best_id == "":
		return ""
	var years := ceili(Cultivation.years_to_next_realm(c, data, Exploration.qi_density(data, best_id, {}, -1, c)))
	return "Cultivate in %s (qi x%s): ~%d yrs" % [Exploration.region_name(data, best_id), String.num(Exploration.qi_density(data, best_id, {}, -1, c), 2), years]


static func _remedy_practise(c: CharacterData, data: GameData) -> String:
	var best_id := ""
	var best_gain := 0.0
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or Techniques.level(c, tech_id) >= def.max_level:
			continue
		if def.kind == "method" and c.main_method != tech_id:
			continue
		var gain := float(def.bonuses.get("lifespan_years", 0.0))
		if gain > best_gain or (gain == best_gain and gain > 0.0 and tech_id < best_id):
			best_gain = gain
			best_id = tech_id
	if best_id == "":
		return ""
	return "Practise %s: +%s yr per level" % [data.techniques[best_id].name, _yrs_text(best_gain)]


static func _remedy_manual(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> String:
	var stones := c.item_count("spirit_stone")
	var map := _route_day_map(c, data, region_id, BEST_BUY_DAYS)
	var days_map: Dictionary = map["days"]
	var today := int(flags.get("_today", -1))
	var best_key: Array = []
	var best: Dictionary = {}
	for item_id: String in data.items:
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or c.item_count(item_id) > 0 or Techniques.knows(c, tech_id):
			continue
		var def: TechniqueDef = data.techniques[tech_id]
		var gain := float(def.bonuses.get("lifespan_years", 0.0))
		if gain <= 0.0 or def.kind == "method" or Items.realm_block(c, data, item_id) != "":
			continue
		for r: String in map["order"]:
			if int(days_map[r]) > BEST_BUY_DAYS:
				continue
			for place: Dictionary in data.regions.get(r, {}).get("places", []):
				if String(place.get("type", "")) != "merchant":
					continue
				if c.alignment < int(place.get("min_alignment", -1000000)) or c.alignment > int(place.get("max_alignment", 1000000)):
					continue
				if not Items.merchant_sells(data, data.items[item_id], place.get("stock_tags", []), int(place.get("max_price", 0)), today):
					continue
				var price := _place_price(c, data, r, item_id, place, _season_in(flags))
				if price > stones:
					continue
				var key: Array = [int(days_map[r]), -gain, price, item_id]
				if best_key.is_empty() or key < best_key:
					best_key = key
					best = {"name": String(data.items[item_id]["name"]), "merchant": String(place.get("display_name", "a merchant")), "keeper": String(place.get("keeper", "")), "region": r, "days": int(days_map[r]), "price": price, "gain": gain}
	if best.is_empty():
		return ""
	var where := String(best["merchant"])
	if int(best["days"]) > 0:
		where += ", %s (%dd)" % [Exploration.region_name(data, String(best["region"])), int(best["days"])]
	var verb := "at"
	var keeper := String(best["keeper"])
	if keeper != "":  # GUIDE-357: the card names the keeper; the place name is dropped first when long.
		verb = "from"
		where = "%s (%s)" % [keeper, where]
	var line := "Buy %s %s %s (%d stones): +%s yr per level" % [best["name"], verb, where, int(best["price"]), _yrs_text(float(best["gain"]))]
	if line.length() > 84:
		line = "Buy %s %s %s: +%s yr per level" % [best["name"], verb, where, _yrs_text(float(best["gain"]))]
	if line.length() > 84:
		line = "Buy %s %s %s (%d stones)" % [best["name"], verb, where, int(best["price"])]
	if line.length() > 84 and keeper != "":
		line = "Buy %s from %s (%d stones)" % [best["name"], keeper, int(best["price"])]
	return line


## SIM-283: the one line about the biggest qi lever, the main method. (1) a known method that beats the main one and is not
## set: "Set <Method> as your main method on the Techniques screen (xA.B qi)"; (2) a sect member's treasury method: "Learn
## <Method> at <sect> treasury (N contribution): xA.B qi"; (3) a rogue's: a faster method manual a merchant in a visited region
## sells within MAIN_METHOD_BUY_DAYS and the stones cover: "Learn <Method> from <Place>, <Region> (Nd, P stones): xA.B qi".
## SIM-341: a sect member with nothing to claim yet takes the same merchant search.
## "" before Qi Refining or when nothing beats the main method.
const MAIN_METHOD_BUY_DAYS := 12  # SIM-341: the only 300-stone seller (the Pavilion) is 12 days from the sect mountain


static func main_method_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int = -1) -> String:
	if c.realm_index < 1:
		return ""
	var main_id := Techniques.main_method(c, data)
	var cur := Techniques.method_rate_of(c, data, main_id)
	var best_id := ""
	var best_rate := cur
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or not def.is_method() or tech_id == main_id or Techniques.is_outgrown(c, data, tech_id):
			continue
		var rate := Techniques.method_rate_of(c, data, tech_id)
		if rate > best_rate or (is_equal_approx(rate, best_rate) and best_id != "" and tech_id < best_id):
			if rate > cur + 0.001:
				best_id = tech_id
				best_rate = rate
	if best_id != "":
		return "Set %s as your main method on the Techniques screen (x%s qi)" % [data.techniques[best_id].name, String.num(best_rate, 1)]
	if not c.is_rogue():
		var offer := sect_method_offer(c, data)
		if bool(offer.get("held", false)):
			return ""
		if not offer.is_empty():
			var sect_name := String(data.sects[c.sect["id"]].name) if data.sects.has(c.sect.get("id", "")) else "sect"
			return "Learn %s at the %s treasury (%d contribution): x%s qi" % [data.techniques[offer["tech_id"]].name, sect_name, int(offer["cost"]), String.num(float(offer["rate"]), 1)]
		# SIM-341: the treasury has nothing to claim yet (rank or contribution): a member may buy a merchant's manual like a rogue.
	if region_id == "" or not data.regions.has(region_id):
		return ""
	var stones := c.item_count("spirit_stone")
	var map := _route_day_map(c, data, region_id, MAIN_METHOD_BUY_DAYS)
	var days_map: Dictionary = map["days"]
	var best_key: Array = []
	var best := {}
	for item_id: String in data.items:
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or c.item_count(item_id) > 0 or not Techniques.is_faster_method(c, data, tech_id) or Items.realm_block(c, data, item_id) != "":
			continue
		var rate := Techniques.method_rate_of(c, data, tech_id)
		for r: String in map["order"]:
			if not c.visited_regions.has(r) or int(days_map[r]) > MAIN_METHOD_BUY_DAYS:
				continue
			for place: Dictionary in data.regions.get(r, {}).get("places", []):
				if String(place.get("type", "")) != "merchant":
					continue
				if c.alignment < int(place.get("min_alignment", -1000000)) or c.alignment > int(place.get("max_alignment", 1000000)):
					continue
				if not Items.merchant_sells(data, data.items[item_id], place.get("stock_tags", []), int(place.get("max_price", 0)), today):
					continue
				var price := _place_price(c, data, r, item_id, place, _season_in(flags))
				if price > stones:
					continue
				var key: Array = [int(days_map[r]), -rate, price, item_id]
				if best_key.is_empty() or key < best_key:
					best_key = key
					best = {"tech": String(data.techniques[tech_id].name), "place": String(place.get("display_name", "a merchant")), "region": r, "days": int(days_map[r]), "price": price, "rate": rate}
	if best.is_empty():
		return ""
	var where := String(best["place"])
	if int(best["days"]) > 0:
		where += ", %s (%dd)" % [Exploration.region_name(data, String(best["region"])), int(best["days"])]
	return "Learn %s from %s (%d stones): x%s qi" % [best["tech"], where, int(best["price"]), String.num(float(best["rate"]), 1)]


static func _yrs_text(years: float) -> String:
	return "%d" % int(years) if years == floorf(years) else String.num(years, 1)


static func _remedy_pill(c: CharacterData, data: GameData) -> String:
	var best_id := ""
	var best_years := 0
	for item_id: String in data.items:
		var years := int(data.items[item_id].get("effects", {}).get("extend_lifespan", 0))
		if years > best_years and c.item_count(item_id) > 0 and Items.realm_block(c, data, item_id) == "":
			best_years = years
			best_id = item_id
	if best_id == "":
		return ""
	return "Eat your %s: +%d yrs" % [data.items[best_id]["name"], best_years]


## Up to `limit` hints for `c`. `density` is the qi density where the player
## stands (region x sect bonus), used for the days-to-next-stage estimate.
## `people` (the NPCs, optional) enables the family hints. `flags` (world flags)
## and `region_id` drive the newcomer hints shown while Mortal or Qi Refining.
static func hints(c: CharacterData, data: GameData, density: float = 1.0, limit: int = 5, people: Dictionary = {}, flags: Dictionary = {}, region_id: String = "", today: int = -1, favor: Dictionary = {}, short: bool = false, events: Array = []) -> PackedStringArray:
	if short:
		# GUIDE-220: the HUD's Next steps panel is narrow; ask for a few extra so duplicates after shortening can go.
		var shorts: PackedStringArray = []
		for line in hints(c, data, density, limit + 2, people, flags, region_id, today, favor, false, events):
			var one := short_hint(line, data)
			if one != "" and not shorts.has(one):
				shorts.append(one)
		if shorts.size() > limit:
			shorts.resize(limit)
		return shorts
	var out: PackedStringArray = []
	flags = with_season(flags, today)
	if not events.is_empty():  # SIM-120: festival likes and stalls for the gift lines
		flags = flags.duplicate()
		flags["_events"] = events
	# GUIDE-209: the arrival line leads for the day it was posted; GUIDE-210: only in the region it was posted for.
	if today >= 0 and int(flags.get("arrival_day", -1)) == today and String(flags.get("arrival_line", "")) != "" \
			and String(flags.get("arrival_region", "")) == region_id:
		out.append(String(flags["arrival_line"]))
	# GUIDE-147: a nearly empty Creation Artifact leads, so the HUD headline shows it.
	var lives_hint := artifact_lives_hint(c, data)
	if lives_hint != "":
		out.append(lives_hint)
	var years := Cultivation.years_left(c, data)
	if years <= LIFESPAN_WARNING_YEARS:
		out.append("Only %d %s of life remain. Break through to a higher realm or find a longevity treasure." % [years, "year" if years == 1 else "years"])
	var pace := lifespan_pace_hint(c, data, density, region_id, today)
	if pace != "":
		out.append(pace)
		var remedy := lifespan_remedy(c, data, region_id, flags, today)  # LIFE-005
		if remedy != "":
			out.append(remedy)
	if Injuries.has_any(c):
		var heal := heal_source(c, data, region_id, flags)
		# GUIDE-275: no healer to name: say how long rest takes (meditating passes the days) instead of a bare "see a doctor".
		heal = heal + "." if heal != "" else "rest or meditate: healed in %s, or use a healing item." % Calendar.format_duration(Injuries.days_to_heal(c))
		# SIM-098: a cure the purse cannot pay still leaves the free one: the days pass and heal it.
		if heal.contains(" (you have "):
			heal += " Or rest: healed in %s." % Calendar.format_duration(Injuries.days_to_heal(c))
		var lost := Injuries.qi_days_lost(c, data)
		var cost := ""
		if lost >= 3:
			cost = " Left alone they cost about %s of cultivation%s." % [Calendar.format_duration(lost), " and weaken you in fights" if Injuries.combat_multiplier(c, data) < 1.0 else ""]
		var injuries := Injuries.describe(c, data)
		out.append("Treat your injuries: %s %s %s your cultivation to x%s.%s" % [heal, ", ".join(injuries), "slows" if injuries.size() == 1 else "slow", String.num(Injuries.cultivation_multiplier(c, data), 2), cost])
		var earn_cure := cure_earning_hint(c, data, region_id, today, flags)  # SIM-103
		if earn_cure != "":
			out.append(earn_cure)
		var sworn := sworn_tend_hint(c, data, region_id, people, favor, flags, today)  # FOLK-044
		if sworn != "":
			out.append(sworn)
	# SECT-034: the report line leads the sect's next steps.
	var report := report_hint(c, data, region_id)
	if report != "":
		out.append(report)
	var contest_today := contest_day_hint(c, data, region_id, today) if today >= 0 else ""  # SECT-051
	if contest_today != "":
		out.append(contest_today)
	var duty_shown := false
	if duty_line_due(c, data, region_id):
		var duty := duty_hint(c, data, flags, region_id, today)
		if duty != "":
			out.append(duty)
			duty_shown = true
	if today >= 0 and not duty_shown:
		var wait_mission := contest_wait_mission_hint(c, data, flags, region_id, today)  # SIM-312
		if wait_mission != "":
			out.append(wait_mission)
	var home_hint := sect_home_hint(c, data, region_id)
	# GUIDE-264: a home behind a closed road is not something to do today; it goes after every actionable line.
	var home_gated := home_hint.contains("the road opens at")
	if home_hint != "" and not home_gated:
		out.append(home_hint)
	var unseal := ArtifactFunctions.ready_to_unseal(c, data, flags)
	if not unseal.is_empty():
		out.append("Unseal %s in the artifact (O)" % ArtifactFunctions.function_name(data, unseal[0]))
	var due := ""
	var due_urgent := false
	if today >= 0:
		var due_order := Commissions.due_soon_order(c, data, region_id, today)
		if not due_order.is_empty():
			due = String(due_order["line"])
			due_urgent = Commissions.days_left(due_order["order"], today) <= DUE_URGENT_DAYS
	if due_urgent:
		out.append(due)
	if Children.is_pregnant(c):
		var days := int(c.pregnancy.get("days_left", 0))
		out.append("A child is due in %s." % Calendar.format_duration(days))
	# SECT-039: an open lecture leads for a member standing in the hall's region (it costs 2 days and pays 6 days of qi).
	var lecture_here := _lecture_hint(c, data, today) if today >= 0 and not c.is_rogue() and region_id == Sects.home_region(data, String(c.sect["id"])) else ""
	var lecture_lead := lecture_here  # GUIDE-297: the lecture line that must stay in the first 2 (here, or in reach)
	if lecture_here != "":
		out.append(lecture_here)
	var outing_line := Sects.outing_line(c, data, today) if today >= 0 else ""  # SECT-055
	if outing_line != "":
		out.append(outing_line)
	var year_end_line := Sects.year_end_line(c, data, today) if today >= 0 else ""  # SECT-058
	if year_end_line != "":
		out.append(year_end_line)
	var thin := thin_defence_hint(c, data, region_id, flags)
	var method_offer := sect_method_hint(c, data)
	var method_ahead := sect_method_ahead_hint(c, data) if method_offer == "" and _next_rank_near(c, data, flags, today) and _method_ahead_in_reach(c, data) else ""  # SIM-205; SIM-240/SIM-261: far-off teasers stay in the journal
	# GUIDE-196: a claimable method that nearly doubles qi leads the thin-defence line.
	var method_leads := method_offer != "" and _method_offer_leads(c, data)
	if method_leads:
		out.append(method_offer)
	if thin != "":
		out.append(thin)
	if method_offer != "" and not method_leads:
		out.append(method_offer)
	if method_ahead != "":
		out.append(method_ahead)
	if method_offer == "" and c.realm_index >= 1:  # SIM-283: a known faster method to set, or a rogue's manual to buy
		var main_line := main_method_hint(c, data, region_id, flags, today)
		if main_line != "" and not out.has(main_line):
			out.append(main_line)
	var art_lag := art_lag_hint(c, data)  # SIM-199: above friend, easy-fight and season lines
	# SIM-207: only in even weeks; in odd weeks it waits below the season and friend lines (never dropped).
	var art_lag_later := art_lag != "" and today >= 0 and art_lag_odd_week(today)
	if art_lag != "" and not art_lag_later:
		out.append(art_lag)
	var armour_line := armour_saving_line(c, data, region_id, today, flags)  # SIM-201/SIM-223: below the art-lag line
	if armour_line != "":
		out.append(armour_line)
	var step_memo: Dictionary = {}  # SIM-270: lines has_in_region_step computed; later builders reuse them
	var home_call := ""
	var hall_season := ""  # GUIDE-345
	var sit := ""
	var letter := ""
	var congrats := ""
	var home_pre: PackedStringArray = []
	if today >= 0:
		# GUIDE-294: friends in the Next steps, below the sect/breakthrough lines and above the gathering/work lines.
		home_call = home_call_hint(c, data, people, flags, region_id, today, step_memo)  # GUIDE-299
		home_pre = out.duplicate()
		if home_call != "":
			out.append(home_call)
		var away_task := season_task_away_hint(c, data, region_id, today) if far_season_call_ok(c, data, people, flags, region_id, today, step_memo) else ""  # GUIDE-308, SIM-251
		if away_task != "" and (home_call == "" or not home_call.contains("task")) and not (home_call != "" and away_task.contains(" days' travel")):  # SEASON-028: one reason to go home
			out.append(away_task)
			hall_season = away_task if _hall_season_lead(c, data, region_id, today) else ""
		congrats = congratulate_hint(c, data, people, region_id, today)
		if congrats != "":
			out.append(congrats)
		letter = congratulate_letter_hint(c, data, people, region_id, today)
		if letter != "":
			out.append(letter)
		sit = dual_cultivation_hint(c, data, people, region_id)  # SIM-314: dual cultivation beats sitting beside a friend
		if sit == "":
			sit = friend_meditation_hint(c, data, people, favor, flags, region_id, today)
		if sit != "":
			out.append(sit)
		var along := Folk.outing_hint(c, data, people, flags, region_id, today)  # FOLK-061
		if along != "":
			out.append(along)
		var bout := first_spar_hint(c, data, people, favor, region_id, today, flags)  # GUIDE-306
		if bout != "":
			out.append(bout)
		var invite: String = String(step_memo["invite"]) if favor.is_empty() and step_memo.has("invite") else friend_invite_hint(c, data, people, favor, flags, region_id, today)  # GUIDE-311, SIM-276
		if invite != "":
			out.append(invite)
		var quiet_first := quiet_first_hint(c, data, region_id, today, flags, people, favor)  # GUIDE-309
		if quiet_first != "" and not out.has(quiet_first):
			out.append(quiet_first)
		if art_lag_later and not out.has(art_lag):
			out.append(art_lag)
	var stage_goal_line := ""
	var rank_mission := rank_mission_line(c, data, flags)  # SIM-227: above the weekly goal lines
	if rank_mission != "" and today >= 0:
		out.append(rank_mission)
	var mortal_nudge := mortal_crafter_hint(c, data, region_id, today, flags)
	if mortal_nudge != "":
		out.append(mortal_nudge)
	var idle_nudge := idle_crafter_hint(c, data, region_id, today, flags)
	if idle_nudge != "":
		out.append(idle_nudge)
	elif today >= 0:
		var stage_goal := stage_goal_hint(c, data, region_id, flags)
		if stage_goal == "":
			stage_goal = sect_rank_goal_hint(c, data, flags, region_id) if _next_rank_near(c, data, flags, today) else ""  # GUIDE-305; SIM-240: the second half-year's goal
		if stage_goal != "" and not out.has(stage_goal):
			out.append(stage_goal)
			stage_goal_line = stage_goal
	var buy := buy_ingredient_hint(c, data, region_id, Calendar.season_of(today) if today >= 0 else "", today)
	if buy != "":
		out.append(buy)
	var newcomer := _newcomer_hints(c, data, flags, region_id, today, people, favor) if c.realm_index <= NEWCOMER_MAX_REALM else PackedStringArray()
	out.append_array(newcomer)
	out = _gear_before_goal(out, stage_goal_line)  # SIM-148
	if c.realm_index > NEWCOMER_MAX_REALM:  # SIM-145: the equip line at every realm
		var equip_late := equip_hint(c, data)
		if equip_late != "" and not out.has(equip_late):
			out.append(equip_late)
	var treasury_claim := sect_treasury_hint(c, data)  # SIM-156
	if treasury_claim != "" and not out.has(treasury_claim):
		out.append(treasury_claim)
	var sect_work: String = String(step_memo["sect_work"]) if favor.is_empty() and step_memo.has("sect_work") else sect_work_hint(c, data, flags, region_id, today, people, favor)  # SIM-170
	# SIM-205: the method line already names the manual a next-rank mission line would; one line only.
	if method_ahead != "" and sect_work != "" and sect_work.contains(String(data.items[String(sect_method_ahead(c, data)["item_id"])].get("name", ""))):
		sect_work = ""
	if sect_work != "" and not out.has(sect_work):
		out.append(sect_work)
	var omen_hint := almanac_hint(c, data, flags, region_id, today, people, favor)
	if omen_hint != "":
		out.append(omen_hint)
	var sell := _sell_hint(c, data, region_id, flags)
	if sell != "":
		out.append(sell)
	var pointers := _pointers_hint(c, data, people, favor, region_id, today, flags)
	if pointers != "":
		out.append(pointers)
	var untried := _untried_hint(c, data, today, people, favor, region_id, flags)
	if untried != "" and not out.has(untried):
		out.append(untried)
	var herb: String = String(step_memo["herb"]) if step_memo.has("herb") else herb_here_hint(c, data, region_id, today)
	if herb != "" and not out.has(herb):
		out.append(herb)
	elif herb == "":
		var odd_jobs: String = String(step_memo["odd_jobs"]) if step_memo.has("odd_jobs") else _odd_jobs_hint(c, data, region_id, flags, today)
		if odd_jobs != "":
			out.append(odd_jobs)
	if today >= 0 and not _has_work_hint(out):
		var rogue_earn := rogue_earning_hint(c, data, flags, region_id, today)  # SIM-363: below the card's goals, so no ranking test moves
		if rogue_earn != "" and not out.has(rogue_earn) and not rogue_earn.begins_with("Headman Zhou"):
			out.append(rogue_earn)
	if today >= 0 and c.is_rogue() and out.size() < ROGUE_BOUNTY_MAX_LINES:
		var paid := rogue_bounty_hint(c, data, region_id, today)  # SIM-387
		if paid != "" and not out.has(paid):
			out.append(paid)
	if today >= 0 and not _has_work_hint(out):
		var purse := empty_purse_hint(c, data, region_id, today, flags)
		if purse != "":
			out.append(purse)
	if due != "" and not due_urgent:
		out.append(due)
	var paying_craft := paying_craft_hint(c, data, region_id, flags, today)  # SIM-264
	if paying_craft != "":
		out.append(paying_craft)
	var bitter := _bitter_rival_hint(c, data, people, flags, favor)
	if bitter != "":
		out.append(bitter)
	if idle_nudge == "":
		out.append(_cultivation_hint(c, data, density))
	var method := _method_hint(c, data)
	if method != "":
		out.append(method)
	var better_qi := _better_qi_hint(c, data, region_id, flags)
	if better_qi != "":
		out.append(better_qi)
	var outgrown := outgrown_hint(c, data, region_id, today, flags)
	if outgrown != "":
		out.append(outgrown)
	else:
		var explored := explored_out_hint(c, data, region_id, flags)
		if explored == "":
			explored = unvisited_region_hint(c, data, region_id)  # GUIDE-280
		if explored != "":
			out.append(explored)
	if c.realm_index > NEWCOMER_MAX_REALM:
		var sect := _sect_hint(c, data, region_id, today, flags, people)
		if sect != "":
			out.append(sect)
	var missions := "" if _mission_hint_rich(c, data) else _mission_hint(c, data, flags, region_id, today)
	if missions != "":
		var earn := -1
		for i in out.size():
			if out[i].begins_with("Earn "):
				earn = i
				break
		if earn >= 0:
			# GUIDE-121: the action first (the HUD shows only HEADLINE_CHARS), the rank goal last.
			out[earn] = missions + " " + out[earn].replace(" (missions, duties)", "")
		else:
			out.append(missions)
	if today >= 0:
		var preview := trial_preview_hint(c, data, today, flags)  # SECT-051
		if preview != "":
			out.append(preview)
		var lecture := _lecture_hint(c, data, today)
		if lecture != "" and lecture_here == "":
			# GUIDE-292: an open lecture within the days left leads the friend / lend lines (the rarer chance); out of reach it trails.
			var hall_days := route_days(c, data, region_id, Sects.home_region(data, String(c.sect["id"]))) if region_id != "" else 0
			var lecture_days := int(Sects.lecture_def(c, data).get("days", 2))
			if hall_days >= 0 and hall_days + lecture_days <= Sects.days_left_in_month(today):
				out.insert(mini(1, out.size()), lecture)
				lecture_lead = lecture
			else:
				out.append(lecture)
		var contest_hint := _contest_hint(c, data, today, region_id) if contest_today == "" else ""  # the opening-day line already says it
		if contest_hint != "":
			out.append(contest_hint)
		var contest_odds := contest_odds_hint(c, data, today, flags, region_id, people)  # SECT-051, GUIDE-358
		if contest_odds != "":
			out.append(contest_odds)
			var contest_prep := contest_prep_hint(c, data, today, flags, region_id, people)
			if contest_prep != "":
				out.append(contest_prep)
		var delivery := Commissions.delivery_hint(c, data, today)
		if delivery != "":
			out.append(delivery)
	if c.professions.is_empty():
		out.append(_workshop_hint(c, data))
	if today >= 0:
		var practice_day := practice_day_hint(c, people, data, region_id, favor, today, flags)
		if practice_day != "":
			out.append(practice_day)
	if c.realm_index > NEWCOMER_MAX_REALM:
		var fighting: String = String(step_memo["fighting"]) if favor.is_empty() and step_memo.has("fighting") else fighting_hint(c, data, region_id, people, favor, flags, today)  # SIM-276
		if fighting != "":
			out.append(fighting)
		elif c.techniques.is_empty():
			out.append(TECHNIQUE_HINT)
		elif today >= 0:
			var next_teacher: String = String(step_memo["teacher"]) if favor.is_empty() and step_memo.has("teacher") else next_teacher_hint(c, people, data, region_id, favor, today, flags)  # SIM-276
			if next_teacher != "":
				out.append(next_teacher)
	var court_line := ""
	for hint in [_dao_hint(c, data), _abode_hint(c, data, region_id, flags), _family_hint(c, data, people, region_id, favor, flags, today), child_training_hint(c, data, people, flags, today, favor)]:
		if hint.begins_with("Court ") or hint.begins_with("Propose to ") or hint.begins_with("Get to know ") or hint.begins_with("You could try for a child"):
			court_line = hint  # SIM-307: inserted last, as a card line (2nd), so no later insert pushes it off
		elif hint != "":
			out.append(hint)
	# FOLK-036: the friend line sits in the first 4, after the leading goal/fight lines.
	var friend := make_friend_hint(c, data, people, flags, region_id, today, favor)
	if friend != "":
		out.insert(mini(2, out.size()), friend)
	else:
		var closer := grow_closer_hint(c, data, people, region_id, favor, flags, today)  # GUIDE-278
		if closer != "":
			out.insert(mini(2, out.size()), closer)
	var aid_line := friend_aid_hint(c, data, people, region_id, today)  # GUIDE-330
	if aid_line != "":
		out.insert(mini(2, out.size()), aid_line)
	var birthday := birthday_gift_hint(c, data, people, region_id, favor, flags, today)  # FOLK-040
	if birthday != "":
		out.insert(mini(2, out.size()), birthday)
	var stay_lead := ""
	var season_line := season_task_hint(c, data, region_id, today)  # GUIDE-296: 4th, after the goal, friend and order lines pinned to the first 3
	if season_line != "":
		# GUIDE-313: until a first season task of the year is done, the line leads (2nd); after, it returns to 4th.
		var season_at := 1 if no_season_task_this_year(c, data, today) else 3
		if home_stay_active(flags, region_id, today):
			season_at = 0  # GUIDE-320: stay until the task is done
			stay_lead = season_line
		out.insert(mini(season_at, out.size()), season_line)
	var errand_line := realm_errand_hint(c, data, flags, region_id, today)  # SIM-154: below the friend lines, above season tasks
	if errand_line != "":
		var doubled := false
		var errand_npc := String(_realm_errand_pick(c, data, flags, region_id, today).get("npc_id", ""))
		var clause := _errand_clause(c, data, errand_npc, flags, today) if errand_npc != "" else ""  # SIM-158: the exact clause the friend line carries
		for line in out:
			if clause != "" and line.contains(clause):
				doubled = true
		if not doubled:
			var at := out.find(season_line) if season_line != "" else -1
			out.insert((at + (1 if stay_lead != "" else 0)) if at >= 0 else mini(3, out.size()), errand_line)
	out = _merge_better_qi(out, c, data, density, region_id, flags)
	out = _merge_practise_advice(out)
	out = _merge_sell_advice(out, sell)
	out = _fight_before_friend(out, c)
	if today >= 0 and not Techniques.knows_kind(c, data, "combat") and _fight_matters_soon(c, data, today):
		# GUIDE-328: no style and a fight the card rates is under FIGHT_MATTERS_BELOW: the style line comes early.
		var style_line := fighting_hint(c, data, region_id, people, favor, flags, today)
		if style_line != "":
			var old_at := out.find(style_line)
			if old_at >= 0:
				out.remove_at(old_at)
			var floor_at := 0
			for i in mini(out.size(), 3):
				if out[i].begins_with("Treat your injuries") or out[i].begins_with("Only ") or out[i] == lives_hint:
					floor_at = i + 1
			out.insert(mini(maxi(2, floor_at), out.size()), style_line)
	if today >= 0:
		# GUIDE-335: a fair next floor of an open, delved realm leads the card (second at most, after an injury line)
		var floor_line := open_next_floor_line(c, data, today)
		if floor_line != "":
			var old_floor := out.find(floor_line)
			if old_floor >= 0:
				out.remove_at(old_floor)
			var floor_pos := 0
			for i in mini(out.size(), 2):
				if out[i].begins_with("Treat your injuries") or out[i].begins_with("Only "):
					floor_pos = i + 1
			out.insert(mini(floor_pos, out.size()), floor_line)
	# GUIDE-297: the friend, goal and fight lines inserted above pushed the hall's open lecture to 5th (the hints player
	# never attended one in 6 months); standing in the hall, it leads (second behind a report line).
	if lecture_lead != "":
		var lecture_at := out.find(lecture_lead)
		if lecture_at > 1:
			out.remove_at(lecture_at)
			out.insert(mini(1 if (report != "" or stay_lead != "") else 0, out.size()), lecture_lead)
	# GUIDE-303/307: the friend, season and lecture inserts above pushed the home call, the sect-mate sitting line and a
	# nearly-closed "Write to" line below the tea and lend lines; while they fire they sit right after the urgent block
	# (the lines that were above them) and any breakthrough line, so they show in the first 2 whenever no urgent line does.
	var leaders: PackedStringArray = []
	if home_call != "":
		leaders.append(home_call)
	if hall_season != "" and home_call == "":
		leaders.append(hall_season)  # GUIDE-345: right after the duties and the breakthrough line
	for line in out:  # GUIDE-315/319: the candidate's tea or in-bag gift line (never the "on sale here" one), before the sitting line
		if line.begins_with("Grow closer:") and line.ends_with("so they would join your sect.") and not line.contains("on sale here"):
			leaders.append(line)
	if congrats != "":  # SIM-066: a free, once-only act the home trip promised; it leads on arrival instead of sitting at rank 6
		leaders.append(congrats)
	if sit != "":
		leaders.append(sit)
	if letter != "" and _letter_days_left(letter) <= LETTER_LEAD_DAYS:
		leaders.append(letter)
	var placed := 0
	for lead: String in leaders:
		var lead_at := out.find(lead)
		if lead_at < 0:
			# _merge_better_qi adds "(5x qi)" to the sitting line: match it by its head ("Meditate beside <name> at <spot>").
			var head := lead.get_slice(":", 0)
			for i in out.size():
				if out[i].begins_with(head):
					lead_at = i
					break
		if lead_at < 0:
			continue
		var moved := out[lead_at]
		out.remove_at(lead_at)
		var at := 0
		for i in out.size():
			# GUIDE-307: the unseal line never expires, so the time-bound friend lines go before it.
			if (home_pre.has(out[i]) and not out[i].begins_with("Unseal ")) or out[i] == lecture_lead or out[i].begins_with("You are ready to break through"):
				at = i + 1
		out.insert(mini(at + placed, out.size()), moved)
		placed += 1
	out = _lift_company_line(out, c, today)  # GUIDE-339
	if home_gated:
		out.append(home_hint)
	out = _firsts_over_repeats(out, c, today, lecture_lead)
	out = _breakthrough_leads(out, report)  # SIM-073
	out = _pill_buy_leads(out, report, pill_buy_line(c, data, region_id, flags))  # SIM-076
	var best_buy := best_buy_line(c, data, region_id, flags) if today >= 0 else ""  # SIM-085: below the urgent and season lines
	if best_buy != "":
		var buy_name := best_buy.get_slice(" at ", 0).get_slice(" from ", 0).trim_prefix("Buy ")
		var dup := false
		for line in out:
			if line.contains(buy_name):
				dup = true
		if not dup:
			out.append(best_buy)
	var coming := coming_up_hint(c, data, people, flags, region_id, today, favor, _quiet_card(out))  # SECT-059: last
	if coming != "":
		out.append(coming)
	out = _friend_card_slot(out, c, data, favor)  # GUIDE-349
	if today >= 0 and not c.is_rogue() and int(c.sect.get("rank", 0)) >= 1:
		# SIM-101: a rank 1+ disciple short of the next rank's contribution sees that goal second (it used to trail the
		# sell, pointer and lecture lines and the card's two-hint cut hid it for years); the friend slot (GUIDE-349) keeps its place.
		var rank_goal := sect_rank_goal_hint(c, data, flags, region_id) if _next_rank_near(c, data, flags, today) else ""  # SIM-240
		if rank_goal != "":
			var had := out.find(rank_goal)
			if had >= 0:
				out.remove_at(had)
			var friend_at := -1
			for i in mini(3, out.size()):
				if out[i].begins_with("Grow closer") or out[i].begins_with("Become friends") or out[i].begins_with("Make a friend"):
					friend_at = i
					break
			out.insert(mini(maxi(1, friend_at + 1), out.size()), rank_goal)  # a friend line in the first three keeps its slot
	if today >= 0:
		var training := contest_training_hint(c, data, today, flags, region_id, people, favor)  # SIM-133
		var after := contest_after_hint(c, data, today, flags, region_id, people, favor)  # SIM-146: replaces the training line
		if after != "":
			if training != "" and out.has(training):  # REVIEW: the after line already carries the training clause
				out.remove_at(out.find(training))
			training = after
		if training != "":
			var tr_at := out.find(training)
			if tr_at >= 0:
				out.remove_at(tr_at)
			var crowded := false  # friend lines and urgent lines keep their slots: the training line fills a quiet card only
			for i in mini(2, out.size()):
				if _friend_slot_protected(out[i]) or out[i].begins_with("Grow closer") or out[i].begins_with("Become friends") or out[i].begins_with("Make a friend") or out[i].begins_with("Sit with") or out[i].contains(" would join "):
					crowded = true
			if not crowded:
				out.insert(mini(1, out.size()), training)
	if sect_work != "" and out.has(sect_work) and out.find(sect_work) > 1:  # SIM-173: the work line fills a quiet card's second slot (it sat below the fold behind a lecture and a tea line)
		var work_crowded := out.size() >= 2  # one friend line keeps slot 0; the work line takes slot 1 unless both slots are friend/urgent lines
		for i in mini(2, out.size()):
			if not (_friend_slot_protected(out[i]) or out[i].begins_with("Grow closer") or out[i].begins_with("Become friends") or out[i].begins_with("Make a friend") or out[i].begins_with("Sit with") or out[i].contains(" would join ")):
				work_crowded = false
		if not work_crowded:
			out.remove_at(out.find(sect_work))
			out.insert(mini(1, out.size()), sect_work)
	# SIM-231: one line per mission id. The rank line names the mission first; a later "Sect mission:" work/training line
	# for the same mission is dropped (a work line that comes first stays, and the rank line then goes).
	if rank_mission != "" and rank_mission_id(c, data, flags) == best_mission(c, data, flags):
		var rank_at := out.find(rank_mission)
		var work_at := -1
		for k in out.size():
			if out[k].begins_with("Sect mission:"):
				work_at = k
				break
		if rank_at >= 0 and work_at >= 0:
			out.remove_at(maxi(rank_at, work_at))
	var fresh := fresh_explore_hint(c, data, region_id, flags, today, func(e: Dictionary, r: String) -> bool: return Folk.available(e, people, data, c, r)) if today >= 0 else ""  # SIM-263: a free slot only
	if fresh != "" and not out.has(fresh):
		var has_rogue_line := false
		for line in out:
			if line.begins_with("Goal: Explore the wilds as a rogue"):
				has_rogue_line = true
		if not has_rogue_line:
			# After the lines card-order tests and players rely on (first 3 hints); the Journal's Today tab lists it.
			out.insert(_fresh_insert_at(out), fresh)
	out = _sit_beats_meditation(out)  # SIM-309
	if court_line != "":
		var court_at := 1
		if court_line.begins_with("Get to know "):
			# SIM-322: before a first Friend, the courting line sits no higher than the slot below the friend line.
			for i in out.size():
				if out[i].begins_with("Make a friend:") or out[i].begins_with("Become friends:"):
					court_at = i + 1
					break
		out.insert(mini(maxi(court_at, 1), out.size()), court_line)
	out = _far_lines_last(out, c, data, region_id, flags, today, people, favor)  # SIM-370
	if out.size() > limit:
		out.resize(limit)
	return out


## SIM-370: person lines (courting, gifts, visits) that name someone more than FAR_LINE_DAYS route days away rank below
## every line the player can act on where they stand. When nothing else actionable is left, the nearest new thing in
## reach (an explore place with unmet stories, a sect mission) is added above them. Pure.
const FAR_LINE_DAYS := 3
const FAR_LINE_PREFIXES: PackedStringArray = ["Court ", "Propose to ", "Get to know ", "Congratulate", "Grow closer", "Become friends", "Make a friend", "Write to "]
const IDLE_LINE_PREFIXES: PackedStringArray = ["Meditate", "Cultivate", "Goal:"]


## Route days from `from_id` to `to_id` as the player's gates allow; -1 when there is no road. Pure.
static func _route_days(c: CharacterData, data: GameData, from_id: String, to_id: String) -> int:
	if from_id == to_id:
		return 0
	return route_days(c, data, from_id, to_id)


## Route days to the region a person line names (" in <Region name>"), or 0 when the line names no other region. Pure.
static func _far_line_days(c: CharacterData, data: GameData, line: String, region_id: String) -> int:
	var named := false
	for p: String in FAR_LINE_PREFIXES:
		if line.begins_with(p):
			named = true
			break
	if not named or region_id == "":
		return 0
	for rid: String in data.regions:
		if rid == region_id:
			continue
		if line.contains(" in %s" % Exploration.region_name(data, rid)):
			var d := _route_days(c, data, region_id, rid)
			return d if d >= 0 else FAR_LINE_DAYS + 1
	return 0


static func _far_lines_last(out: PackedStringArray, c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int, people: Dictionary, favor: Dictionary) -> PackedStringArray:
	if region_id == "":
		return out
	var near: PackedStringArray = []
	var far: PackedStringArray = []
	for line in out:
		if _far_line_days(c, data, line, region_id) > FAR_LINE_DAYS:
			far.append(line)
		else:
			near.append(line)
	if far.is_empty():
		return out
	var actionable := false
	for line in near:
		var idle := false
		for p: String in IDLE_LINE_PREFIXES:
			if line.begins_with(p):
				idle = true
		if not idle:
			actionable = true
			break
	if not actionable and today >= 0:
		var add := fresh_explore_hint(c, data, region_id, flags, today, func(e: Dictionary, r: String) -> bool: return Folk.available(e, people, data, c, r))
		if add == "":
			add = sect_work_hint(c, data, flags, region_id, today, people, favor)
		if add != "" and not near.has(add):
			near.append(add)
	near.append_array(far)
	return near


## SIM-309: the free "Meditate beside <friend>" line is not buried. When the card's top action is a plain meditation line
## the sit line replaces it in place; otherwise the sit line ranks directly below the first line.
static func _sit_beats_meditation(out: PackedStringArray) -> PackedStringArray:
	var sit_at := -1
	for prefix: String in ["Cultivate with ", "Meditate beside"]:  # SIM-314: the spouse line first
		for i in out.size():
			if out[i].begins_with(prefix):
				sit_at = i
				break
		if sit_at >= 0:
			break
	if sit_at <= 0:
		return out
	var med_at := -1
	for i in mini(2, out.size()):
		if out[i].begins_with("Meditate") and not out[i].begins_with("Meditate beside"):
			med_at = i
			break
	var target := med_at if med_at >= 0 else 1
	if sit_at <= target:
		return out
	var moved := out.duplicate()
	var sit := moved[sit_at]
	moved.remove_at(sit_at)
	if med_at >= 0:
		moved[med_at] = sit  # replaces the meditation line
	else:
		var grow_in_three := false
		for i in mini(3, moved.size()):
			if moved[i].begins_with("Grow closer"):
				grow_in_three = true
		moved.insert(target, sit)
		if grow_in_three and moved.size() > 3:  # GUIDE-349: a friend line in the first three keeps its place
			for i in range(3, moved.size()):
				if moved[i].begins_with("Grow closer"):
					var grow := moved[i]
					moved.remove_at(i)
					moved.insert(2, grow)
					break
	return moved


## SIM-263: a Qi Refining or Foundation disciple who has never met 2+ of an explore place's happenings is told where to
## look: "Explore <Place>: stories you haven't met yet." (with "<Region>'s " and "(Nd)" for a visited region nearby).
## "" when injured, outside those realms, or when no region within
## FRESH_EXPLORE_DAYS route days has FRESH_EXPLORE_MIN unmet happenings. Pure.
const FRESH_EXPLORE_MIN := 2
const FRESH_EXPLORE_DAYS := 3
const FRESH_EXPLORE_TAIL := ": stories you haven't met yet."
## SIM-274: when nothing near is left, visited regions up to FAR_EXPLORE_DAYS route days away: "Far stories: <Region>'s <Place> (Nd) holds tales you haven't met."
const FAR_EXPLORE_DAYS := 8
const FAR_EXPLORE_HOPS := 4
## SIM-367: a place with a happening for the character's trade is worth a longer walk than ordinary stories (a sect alchemist's
## craft happenings are all 10+ route days from the mountain).
const CRAFT_EXPLORE_DAYS := 14
const FAR_EXPLORE_PREFIX := "Far stories: "
const FAR_EXPLORE_TAIL := " holds tales you haven't met."
## SIM-281: when every place with stories left is resting after dry explores, the first DRY_WAIT_DAYS of each month say so.
const DRY_WAIT_DAYS := 3
const DRY_WAIT_LINE := "%s is quiet for now: the rest of its stories wait for another season or stage."
## SIM-272: the HUD card shows the Goal plus up to FRESH_CARD_SLOTS hints (Settings hud_hints max 3). A fresh-explore line
## goes just before the first pastime line in those slots; urgent lines (FRESH_URGENT_PREFIXES) never move down.
const FRESH_CARD_SLOTS := 3
const PASTIME_PREFIXES: PackedStringArray = ["Make a friend", "Today", "Season task", "Easy fight:"]
const FRESH_URGENT_PREFIXES: PackedStringArray = ["Treat your", "You are ready to break through", "Goal:", "Sect duty", "Report at", "Take the mission", "Take a mission", "Sect mission", "Contest", "Only "]


static func _starts_with_any(line: String, prefixes: PackedStringArray) -> bool:
	for pre in prefixes:
		if line.begins_with(pre):
			return true
	return false


## Index where the fresh-explore line goes: before the first pastime line in the card's slots that has no urgent line
## below it in those slots; else 3 (after the lines card-order tests rely on).
static func _fresh_insert_at(out: PackedStringArray) -> int:
	var n := mini(FRESH_CARD_SLOTS, out.size())
	for i in n:
		if not _starts_with_any(out[i], PASTIME_PREFIXES):
			continue
		var urgent_below := false
		for j in range(i + 1, n):
			if _starts_with_any(out[j], FRESH_URGENT_PREFIXES) or out[j].contains(" can teach you "):  # GUIDE-328 style line
				urgent_below = true
		if not urgent_below:
			return i
		break
	return mini(3, out.size())

static func fresh_explore_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int, folk_ok: Callable = Callable()) -> String:
	if region_id == "" or c.realm_index < 1 or c.realm_index > 3 or Injuries.has_any(c):
		return ""
	var season := Calendar.season_of(today)
	var map := _route_day_map(c, data, region_id, FAR_EXPLORE_HOPS)
	var best_days: Dictionary = map["days"]
	# SIM-274: near pass (<= FRESH_EXPLORE_DAYS): a place with an unmet craft happening for the character's trade first,
	# then the most unmet (ties: nearer, then data order). Far pass: visited regions up to FAR_EXPLORE_DAYS, same ranking.
	var near_pick := {}
	var far_pick := {}
	var dry_here := ""
	for r: String in map["order"]:
		var days := 0 if r == region_id else Exploration.travel_days(c, data, int(best_days[r]))
		if days > CRAFT_EXPLORE_DAYS or (r != region_id and not c.visited_regions.has(r)):
			continue
		var near := days <= FRESH_EXPLORE_DAYS
		# REVIEW: a two-argument folk_ok checks the villagers of the region `r` the place is in, not the current one.
		var ok_r: Callable = folk_ok.bind(r) if folk_ok.is_valid() and folk_ok.get_argument_count() == 2 else folk_ok
		for pl: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(pl.get("type", "")) != "explore":
				continue
			var unmet := Exploration.unmet_at_place(c, data, r, pl, flags, season, today, ok_r)
			if unmet > 0 and Exploration.is_dry(flags, pl, today):  # SIM-281: rests 30 days after 3 dry explores
				if r == region_id and dry_here == "":
					dry_here = String(pl.get("display_name", pl.get("name", "")))
				continue
			var craft := unmet > 0 and Exploration.has_unmet_craft_at_place(c, data, r, pl, flags, season, today, ok_r)
			if unmet < (1 if craft else FRESH_EXPLORE_MIN) or (days > FAR_EXPLORE_DAYS and not craft):
				continue
			var cand := {"region": r, "place": String(pl.get("display_name", pl.get("name", ""))), "days": days, "craft": craft, "unmet": unmet}
			var cur: Dictionary = near_pick if near else far_pick
			if cur.is_empty() or (craft and not bool(cur["craft"])) or (craft == bool(cur["craft"]) and unmet > int(cur["unmet"])):
				if near:
					near_pick = cand
				else:
					far_pick = cand
	# SIM-367: a far place holding a craft happening for the character's trade beats a near place with only ordinary stories
	# (the hints alchemist met 0 of the 8 craft happenings in a year, always sent to Beast Ridge).
	if not far_pick.is_empty() and bool(far_pick["craft"]) and not (not near_pick.is_empty() and bool(near_pick["craft"])):
		near_pick = {}
	if not near_pick.is_empty():
		if String(near_pick["region"]) == region_id:
			return "Explore %s%s" % [near_pick["place"], FRESH_EXPLORE_TAIL]
		return "Explore %s's %s (%s)%s" % [Exploration.region_name(data, String(near_pick["region"])), near_pick["place"], Calendar.format_duration(int(near_pick["days"])), FRESH_EXPLORE_TAIL]
	if not far_pick.is_empty():
		return "%s%s's %s (%s)%s" % [FAR_EXPLORE_PREFIX, Exploration.region_name(data, String(far_pick["region"])), far_pick["place"], Calendar.format_duration(int(far_pick["days"])), FAR_EXPLORE_TAIL]
	if dry_here != "" and Calendar.day_of(today) <= DRY_WAIT_DAYS:  # SIM-281: only resting places are left here
		return DRY_WAIT_LINE % dry_here
	return ""


## SIM-133: months before an outer-sect contest the card still offers one concrete way to raise the odds: a sect mission
## toward a treasury item the contribution cannot yet buy, else a spar here, else a better qi spot. "" for rogues, members
## whose next rank is not by contest, a contest 30 days away or less (the odds lines take over), or when nothing applies.
const CONTEST_TRAINING_MIN_DAYS := 30
## SIM-296: a training spar moves no contest odds (it only practises techniques, --trace-spar: 0 gained in 86 of 86 spars),
## so the card offers one with the same partner at most once a month instead of every week the cooldown allows.
const CONTEST_SPAR_GAP_DAYS := 28

static func contest_training_hint(c: CharacterData, data: GameData, today: int, flags: Dictionary = {}, region_id: String = "", people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])) or not Sects.next_by_contest(c, data):
		return ""
	if Sects.days_until_contest(c, data, today) <= CONTEST_TRAINING_MIN_DAYS:
		return ""
	# 1. A mission that pays contribution toward the cheapest treasury item not yet affordable.
	var goal := _treasury_goal(c, data)
	var goal_item := String(goal.get("item_id", ""))
	var best := best_mission(c, data, flags)
	if goal_item != "" and best != "":
		var m: Dictionary = data.sect_missions[best]
		return "Sect mission: %s (+%d contribution toward %s)" % [String(m.get("name", best)), int(m.get("contribution", 0)), String(data.items[goal_item].get("name", goal_item))]
	# 2. A spar with someone here.
	for npc in _region_people(c, data, people, favor, region_id, today, "spar", flags):
		if today - int(c.npc_action_days.get("spar:" + npc.id, -CONTEST_SPAR_GAP_DAYS)) >= CONTEST_SPAR_GAP_DAYS:
			return "Spar with %s here to train for the contest" % npc.name
	# 3. A better place to cultivate.
	if region_id != "":
		var here := best_qi_in_region(c, data, region_id, flags)
		var spot := best_qi_reachable(c, data, region_id, flags)
		if not spot.is_empty() and float(spot["density"]) > float(here["density"]) * 1.2 and String(spot.get("name", "")) != "":
			var there := "" if String(spot["region"]) == region_id else " in " + Exploration.region_name(data, String(spot["region"]))
			return "Train for the contest: meditate at %s%s" % [String(spot["name"]), there]
	# 4. SIM-393: nothing else applies, so name the art to practise (the card never leaves the contest goal without a step).
	var art := Techniques.practice_target(c, data)
	if art != "" and Techniques.knows(c, art) and data.techniques.has(art):
		var art_days := Techniques.days_to_next(c, data, art)
		if art_days > 0:
			return "Train for the contest: %s (%s)" % [data.techniques[art].name, Calendar.format_duration(art_days)]
	return ""


## SIM-133/SIM-170: the cheapest treasury item `c` may claim at their rank but cannot yet afford: {item_id, cost, balance}, {} if none.
static func _treasury_goal(c: CharacterData, data: GameData, with_locked: bool = false) -> Dictionary:
	var balance := Sects.contribution_balance(c)
	var rank := int(c.sect.get("rank", 0))
	var goal_item := ""
	var goal_cost := 0
	for entry: Dictionary in Sects.shop_items(c, data):
		var cost := int(entry["contribution"])
		if cost <= balance or int(entry.get("min_rank", 0)) > rank:
			continue
		if goal_item == "" or cost < goal_cost:
			goal_item = String(entry["item_id"])
			goal_cost = cost
	var locked_rank := 0
	if goal_item == "" and with_locked:
		# SIM-179: every row this rank may claim is paid for; name the cheapest unaffordable row of the next rank that has one.
		for entry: Dictionary in Sects.shop_items(c, data):
			var cost := int(entry["contribution"])
			var need_rank := int(entry.get("min_rank", 0))
			if cost <= balance or need_rank <= rank:
				continue
			if goal_item == "" or need_rank < locked_rank or (need_rank == locked_rank and cost < goal_cost):
				goal_item = String(entry["item_id"])
				goal_cost = cost
				locked_rank = need_rank
	if goal_item == "":
		return {}
	return {"item_id": goal_item, "cost": goal_cost, "balance": balance, "rank": locked_rank}


## SIM-170: a Foundation+ sect member short of a treasury row hears of the board mission that pays toward it:
## "Sect mission: <name> (+N contribution; <item> at <cost>, you have <balance>)" plus " (Nd)" when the hall is in another
## region. "" for rogues, mortal-realm members, a member who can afford every claimable row, no safe mission, or while
## contest_training_hint already speaks (no double). Pure.
static func sect_work_hint(c: CharacterData, data: GameData, flags: Dictionary = {}, region_id: String = "", today: int = -1, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect.get("id", ""))) or c.realm_index < 2:
		return ""
	var goal := _treasury_goal(c, data, true)
	if goal.is_empty():
		return ""
	var best := best_mission(c, data, flags)
	if best == "":
		return ""
	if today >= 0 and contest_training_hint(c, data, today, flags, region_id, people, favor) != "":
		return ""
	var m: Dictionary = data.sect_missions[best]
	var rank_tag := " (Rank %d)" % int(goal["rank"]) if int(goal.get("rank", 0)) > 0 else ""  # SIM-179; same numbering as sect_rank_goal_hint ("Rank 2 (Core Disciple)")
	var line := "Sect mission: %s (+%d contribution; %s%s at %d, you have %d)" % [String(m.get("name", best)), int(m.get("contribution", 0)), String(data.items[String(goal["item_id"])].get("name", "")), rank_tag, int(goal["cost"]), int(goal["balance"])]
	if region_id != "":
		var pick := func(r: String) -> String: return Sects.hall_name(data, r, c)
		var far := nearest_selling(c, data, region_id, pick)
		if not far.is_empty() and int(far["days"]) > 0:
			line += " (%dd)" % int(far["days"])
	return line


## SIM-146: within 30 days after a lost contest of the current kind: where it ended, when the next one is and the
## training clause that still applies. "" for a win, a rogue, or later than 30 days after.
const CONTEST_AFTER_DAYS := 30

static func contest_after_hint(c: CharacterData, data: GameData, today: int, flags: Dictionary = {}, region_id: String = "", people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect.get("id", ""))):
		return ""
	var kind := Sects.contest_kind(c, data)
	var rec: Dictionary = c.contest_record.get(kind, {})
	var last_day := int(rec.get("last_day", -1))
	if last_day < 0 or today < last_day or today - last_day > CONTEST_AFTER_DAYS:
		return ""
	var foe := String(rec.get("last_foe", ""))
	if foe == "":
		return ""  # a full win
	var contest := Sects.contest_def(c, data)
	var month := int(contest.get("month", 0))
	if month < 1 or month > 12:
		return ""
	var names := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
	var days := Sects.days_until_contest(c, data, today)
	if days < 0:
		return ""
	var clause := contest_training_hint(c, data, today, flags, region_id, people, favor)
	clause = clause.substr(0, 1).to_lower() + clause.substr(1) if clause != "" else "train your qi"
	return "Lost the %s contest in round %d to %s. Next one in %s (~%d days): %s." % [kind, int(rec.get("last_rounds_won", 0)) + 1, foe, names[month - 1], days, clause]


## GUIDE-349: hint slots the HUD card shows.
const CARD_VISIBLE_HINTS := 2


## GUIDE-349: a line the friend pass never displaces (urgent or time-bound).
static func _friend_slot_protected(line: String) -> bool:
	for lead: String in ["Treat your injuries", "Only ", "Season task", "Home to ", "No fighting style", "No style", "You know no fighting style"]:
		if line.begins_with(lead):
			return true
	if line.contains(" is open in "):
		return true
	return line.begins_with("Write to") and _letter_days_left(line) <= LETTER_LEAD_DAYS


## GUIDE-349: until the first Friend (favor tier 1) and after a first fight win, a make-a-friend line hidden below the
## card's visible hints moves into its last visible slot, unless the line there is urgent (never the first hint).
static func _friend_card_slot(out: PackedStringArray, c: CharacterData, data: GameData, favor: Dictionary) -> PackedStringArray:
	if LifeStats.get_stat(c, "fights_won") < 1:
		return out
	for id: String in favor:
		if Folk.tier_index(data, int(favor[id])) >= 1:
			return out
	var at := -1
	for i in out.size():
		if out[i].begins_with("Make a friend:") or out[i].begins_with("Become friends:"):
			at = i
			break
	if at < CARD_VISIBLE_HINTS:
		return out  # absent, or already visible
	var slot := CARD_VISIBLE_HINTS - 1
	while slot >= 1 and _friend_slot_protected(out[slot]):
		slot -= 1
	if slot < 1:
		return out
	var moved := out.duplicate()
	moved.remove_at(at)
	moved.insert(slot, out[at])
	return moved


## SIM-073: a breakthrough you can attempt now outranks season tasks, home calls, friend, lecture and practice lines: it sits
## right below the urgent block (arrival, lifespan, injuries, the sect report line).
static func _breakthrough_leads(out: PackedStringArray, report: String) -> PackedStringArray:
	var at := -1
	for i in out.size():
		if out[i].begins_with("You are ready to break through"):
			at = i
			break
	if at <= 0:
		return out
	var line := out[at]
	out.remove_at(at)
	var pos := 0
	for i in out.size():
		if i < at and (out[i].begins_with("Treat your injuries") or out[i].begins_with("Only ") or out[i] == report or out[i].begins_with("Your Creation Artifact")):
			pos = i + 1
	out.insert(pos, line)
	return out


## SIM-076: puts the pill line `buy` (when not "") right below the urgent block, ahead of a "ready to break through" line.
static func _pill_buy_leads(out: PackedStringArray, report: String, buy: String) -> PackedStringArray:
	if buy == "":
		return out
	var pos := 0
	for i in out.size():
		if out[i].begins_with("Treat your injuries") or out[i].begins_with("Only ") or out[i] == report or out[i].begins_with("Your Creation Artifact"):
			pos = i + 1
	out.insert(pos, buy)
	return out


const PILL_LINE_MAX := 84
## SIM-076: "Buy a Foundation Establishment Pill at Merchant Sun in Qingshi Village (3 days, 300 stones): +25 percent
## to break through." when the last three stages ask for a pill, none is held, the sect treasury will not give one now and
## the purse covers the nearest merchant's price; "" otherwise.
static func pill_buy_line(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	if not _pill_goal_applies(c, data):
		return ""
	if sect_pill_claimable(c, data):
		return sect_pill_claim(c, data)  # the treasury gives it now: that line takes the slot
	var pill := next_realm_pill(c, data)
	if pill.is_empty() or not Items.sources(data, String(pill["id"]))[0].begins_with("Sold at"):
		return ""
	var pill_id := String(pill["id"])
	var stones := c.item_count("spirit_stone")
	var today := int(flags.get("_today", -1))
	var near := nearest_selling(c, data, region_id, func(r: String) -> String:
		var place := merchant_place(data, r, pill_id, false, today)
		return String(place.get("display_name", "")) if not place.is_empty() and merchant_price(c, data, r, pill_id) <= stones else "")
	if near.is_empty():
		return ""
	var price := merchant_price(c, data, String(near["region_id"]), pill_id)
	var where := "at %s" % String(near["result"])
	if String(near["region_id"]) != region_id:
		where += " in %s (%s, %d stones)" % [near["region_name"], Calendar.format_duration(int(near["days"])), price]
	else:
		where += " (%d stones)" % price
	var pct := roundi(float(pill["effects"]["breakthrough_bonus"]) * 100)
	# <= 84 chars: drop "a" first, then the "+N percent" tail, then "Establishment"; never the place, days or price.
	var name := String(pill["name"])
	var forms: Array[String] = [
		"Buy %s %s: +%d percent to break through." % [Text.a(name), where, pct],
		"Buy %s %s: +%d percent to break through." % [name, where, pct],
		"Buy %s %s: +%d percent." % [name, where, pct],
		"Buy %s %s." % [name, where],
		"Buy %s %s." % [name.replace(" Establishment", ""), where],
	]
	for line in forms:
		if line.length() <= PILL_LINE_MAX:
			return line
	return forms[forms.size() - 1]


## GUIDE-339: life stats that show the player did something besides meditate (the derived "quiet stretch" check).
const QUIET_ACTIVITY_STATS: Array[String] = ["fights_won", "fights_lost", "items_crafted", "missions_done", "commissions_done", "harvests", "foraged", "beasts_hunted", "lectures_attended", "festival_activities", "discoveries", "encounters", "realm_floors_cleared", "regions_visited", "breakthroughs", "bounties_done"]
## GUIDE-339: a quiet stretch needs this many days into the season (the stats baseline is the season start).
const QUIET_STRETCH_DAYS := 20
## GUIDE-339: a meditation this recent (days) counts as "still meditating".
const QUIET_RECENT_MEDITATION := 3


## GUIDE-339: true when the player has done nothing but meditate since the season began (>= QUIET_STRETCH_DAYS in) and
## meditated within QUIET_RECENT_MEDITATION days. Derived from last_meditated_day and the season-start stats: no new saved state.
static func quiet_meditating(c: CharacterData, today: int) -> bool:
	if today < 0 or c.last_meditated_day < today - QUIET_RECENT_MEDITATION:
		return false
	var into_season := 3 * Calendar.DAYS_PER_MONTH - 1 - Calendar.days_left_in_season(today)
	if into_season < QUIET_STRETCH_DAYS or c.season_start_stats.is_empty():
		return false
	for key: String in QUIET_ACTIVITY_STATS:
		if LifeStats.get_stat(c, key) != int(c.season_start_stats.get(key, 0)):
			return false
	return true


## GUIDE-339: true when a line is a leader (urgent, season task, mission, floor, breakthrough, congratulate).
static func _is_leader_line(line: String) -> bool:
	for p: String in ["Treat your", "Only ", "You are ready to break through", "Season task", "Congratulate", "Take the mission", "Take a mission", "Report at", "Finish ", "Claim "]:
		if line.begins_with(p):
			return true
	return line.contains(" task here") or line.contains(" tasks ") or line.contains("floor")


## GUIDE-339: in a quiet meditating stretch with no leader line, lifts the best company line (Meditate beside > Grow closer
## > Invite) to rank 2 (index 1). Never above rank 2, never when a leader line exists.
static func _lift_company_line(out: PackedStringArray, c: CharacterData, today: int) -> PackedStringArray:
	if out.size() < 3 or not quiet_meditating(c, today):
		return out
	for line in out:
		if _is_leader_line(line):
			return out
	for prefix: String in ["Meditate beside", "Grow closer", "Invite "]:
		for i in range(2, out.size()):
			if out[i].begins_with(prefix):
				var moved := out[i]
				out.remove_at(i)
				out.insert(1, moved)
				return out
	return out


## GUIDE-328: a fight the card rates at or under this (in 100) makes a missing fighting style urgent.
const FIGHT_MATTERS_BELOW := 0.6


## GUIDE-328: true when the open season hunt task, the taken Hunters' bounty or the open sect trial is rated below
## FIGHT_MATTERS_BELOW. Read-only.
static func _fight_matters_soon(c: CharacterData, data: GameData, today: int) -> bool:
	var rating := open_hunt_rating(c, data, today)
	if not rating.is_empty() and float(rating["chance"]) < FIGHT_MATTERS_BELOW:
		return true
	var hunt := Bounties.active(c, data, today)
	if not hunt.is_empty():
		var foe: Dictionary = data.enemies.get(String(hunt.get("enemy", "")), {})
		if not foe.is_empty() and Combat.win_chance(c, data, foe) < FIGHT_MATTERS_BELOW:
			return true
	var trial := trial_odds(c, data)
	return trial >= 0.0 and trial < FIGHT_MATTERS_BELOW


## GUIDE-310: once a routine line (the lecture after 2 visits) holds one of the card's first 2 slots, a never-done "first"
## line further down (friend, first spar, home call, first practice) takes its place, rotating weekly between the firsts.
static func _firsts_over_repeats(out: PackedStringArray, c: CharacterData, today: int, lecture_lead: String) -> PackedStringArray:
	if today < 0 or lecture_lead == "" or LifeStats.get_stat(c, "lectures_attended") < 2:
		return out
	var rep := out.find(lecture_lead)
	if rep < 0 or rep > 1:
		return out
	var practice_open := true
	for tech_id: String in c.techniques:
		if Techniques.level(c, tech_id) >= 2:
			practice_open = false
	var candidates: Array[int] = []
	for kind: String in ["friend", "spar", "invite", "home", "practice"]:
		for i in range(2, out.size()):
			var line := out[i]
			var hit := false
			match kind:
				"friend":
					hit = line.begins_with("Make a friend: lend ") or line.begins_with("Become friends: lend ")
				"spar":
					hit = line.contains(" here would spar with you")
				"invite":
					hit = line.begins_with("Invite ") and line.contains(": you would train together")
				"home":
					hit = line.begins_with("Home to ")
				"practice":
					hit = practice_open and (line.begins_with("Good for practice: work on ") or (line.begins_with("Practise ") and line.contains(" on the Techniques screen")))
			if hit:
				candidates.append(i)
				break
	if candidates.is_empty():
		return out
	var pick := candidates[(today / 7) % candidates.size()]
	var res := out.duplicate()
	var moved := res[pick]
	res.remove_at(pick)
	res.insert(rep, moved)
	return res


## GUIDE-307: a "Write to <name>: ... (N days left)" line leads once N is at most this.
const LETTER_LEAD_DAYS := 5


## GUIDE-307: the N of "(N days left)" in a congratulation letter line, 999 when absent.
static func _letter_days_left(line: String) -> int:
	var m := RegEx.create_from_string("\\((\\d+) days? left\\)").search(line)
	return int(m.get_string(1)) if m != null else 999


## GUIDE-279: until the first fight is won, an Easy fight line in reach outranks the make-friend / grow-closer lines (the
## hints player and a new player alike took the friend line every week and won their first fight on day 90). After the first
## win the FOLK-036 order is unchanged.
static func _fight_before_friend(out: PackedStringArray, c: CharacterData) -> PackedStringArray:
	if LifeStats.get_stat(c, "fights_won") >= 1:
		return out
	var friend := -1
	var fight := -1
	for i in out.size():
		if friend < 0 and (out[i].begins_with("Make a friend:") or out[i].begins_with("Become friends:") or out[i].begins_with("Grow closer")):
			friend = i
		elif fight < 0 and out[i].begins_with("Easy fight:"):
			fight = i
	if friend < 0 or fight < friend:
		return out
	var moved := out.duplicate()
	moved.remove_at(fight)
	moved.insert(friend, out[fight])
	return moved


## CAL-012: what today's almanac omen is good for and where, "" on a plain day or when nothing here fits.
static func almanac_hint(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if today < 0 or region_id == "" or not data.regions.has(region_id):
		return ""
	var omen := Almanac.omen_for(data, today, Almanac.salt_of(c))
	if omen.is_empty() or Almanac.is_plain(omen):
		return ""
	var what := ""
	match Almanac.boost_key(omen):
		"fishing_mult":
			what = _omen_place_line(c, data, region_id, "fishing", "fishing")
		"gather_bonus":
			what = _omen_place_line(c, data, region_id, "gather", "gathering")
		"gift_favor":
			var friend := _gift_friend(c, data, people, favor, region_id, flags)
			if friend != "":
				what = "Good for gifts: give %s something today." % friend
		"sell_mult":
			what = _omen_sell_line(c, data, flags, region_id)
		"practice_mult":
			var tech := _lowest_mastery_technique(c, data)
			if tech != "":
				what = "Good for practice: work on %s." % tech
	return what


static func _omen_place_line(c: CharacterData, data: GameData, region_id: String, place_type: String, label: String) -> String:
	var found := nearest_selling(c, data, region_id, func(r: String) -> String:
		for place: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(place.get("type", "")) == place_type and not place.has("festival_only"):
				return String(place.get("display_name", place.get("name", "")))
		return "")
	if found.is_empty() or String(found["result"]) == "":
		return ""
	var where := "here" if int(found["days"]) == 0 else "%d %s" % [int(found["days"]), "road" if int(found["days"]) == 1 else "roads"]
	return "Good for %s: %s, %s." % [label, found["result"], where]


static func _omen_sell_line(c: CharacterData, data: GameData, flags: Dictionary, region_id: String) -> String:
	var found := nearest_selling(c, data, region_id, func(r: String) -> String:
		return String(sell_offer(c, data, r, flags).get("merchant", "")))
	if found.is_empty():
		return ""
	var where := "here" if int(found["days"]) == 0 else "%d %s" % [int(found["days"]), "road" if int(found["days"]) == 1 else "roads"]
	return "Good for trade: sell to the %s, %s." % [found["result"], where]


## GUIDE-292: a usable item that adds qi or breakthrough odds (the items file has no `pill` tag).
static func _is_cultivation_pill(data: GameData, item_id: String) -> bool:
	var item: Dictionary = data.items.get(item_id, {})
	var effects: Dictionary = item.get("effects", {})
	return bool(item.get("usable", false)) and (effects.has("qi") or effects.has("breakthrough_bonus"))


## SIM-120: festival ids running in `npc_id`'s region, from the world events hints() put in flags ("_events").
static func _festivals(data: GameData, flags: Dictionary, npc_id: String) -> Array:
	var events: Array = flags.get("_events", [])
	if events.is_empty():
		return []
	return Family.festivals_for(data, events, npc_id)


## SIM-120: ", on sale here", or ", from the <stall>" when only a festival stall sells it.
static func _on_sale_note(data: GameData, flags: Dictionary, region_id: String, item_id: String) -> String:
	if not merchant_place(data, region_id, item_id).is_empty():
		return ", on sale here"
	var stall := _festival_stall_for(data, flags, region_id, item_id)
	return ", from the %s" % stall if stall != "" else ", on sale here"


## SIM-120: the name of an open festival stall in `region_id` that sells `item_id` today, "" when none.
static func _festival_stall_for(data: GameData, flags: Dictionary, region_id: String, item_id: String) -> String:
	var events: Array = flags.get("_events", [])
	if events.is_empty() or not flags.has("_today"):
		return ""
	return Places.festival_stall_selling(data, events, region_id, int(flags["_today"]), item_id)


## The name of the friend here with the highest favor who would take a gift from your pack, else "".
static func _gift_friend(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, region_id: String, flags: Dictionary = {}) -> String:
	if people.is_empty():
		return ""
	var best_name := ""
	var best_favor := -1
	for npc in Npcs.in_region(people, data, region_id):
		var f := int(favor.get(npc.id, 0))
		if f <= best_favor or f <= 0:
			continue
		for item_id: String in c.inventory:
			if Family.check_gift(c, npc, f, item_id, data, false, _festivals(data, flags, npc.id)) == "":
				best_name = npc.name
				best_favor = f
				break
	return best_name


static func _lowest_mastery_technique(c: CharacterData, data: GameData) -> String:
	var best := ""
	for tech_id: String in c.techniques:
		if not data.techniques.has(tech_id) or Techniques.is_mastered(c, data, tech_id):
			continue
		if best == "" or Techniques.level(c, tech_id) < Techniques.level(c, best) or (Techniques.level(c, tech_id) == Techniques.level(c, best) and tech_id < best):
			best = tech_id
	return String(data.techniques[best].name) if best != "" else ""


## GUIDE-065: a Foundation cultivator with no body technique or no armor equipped hears that their defence is
## thin (QA-114: the curious player reaches Foundation with neither and wins 0-2% against its foes). "" otherwise.
## GUIDE-068: with a `region_id`, it also says where to get what is missing (affordable_armor, body_manual_source).
static func thin_defence_hint(c: CharacterData, data: GameData, region_id: String = "", flags: Dictionary = {}) -> String:
	if c.realm_index != THIN_DEFENCE_REALM:
		return ""
	var has_body := Techniques.knows_kind(c, data, "body")
	var has_armor: bool = c.equipment.get("armor", "") != ""
	if has_body and has_armor:
		return ""
	# GUIDE-125: the shop first (the HUD shows only HEADLINE_CHARS), then the body art, the reason last.
	var line := "Your defence is thin."
	var offer := sell_offer(c, data, region_id, flags) if region_id != "" else {}
	# GUIDE-157: a body art the sect treasury can pay for now leads, before the (possibly far) armor shop.
	var treasury := _body_manual_treasury(c, data) if not has_body else {}
	if not treasury.is_empty():
		line += " Claim %s from your sect treasury (%d contribution, you have %d)." % [data.items[treasury["item_id"]]["name"], int(treasury["contribution"]), Sects.contribution_balance(c)]
	# GUIDE-185: a body art sold right here for the stones in hand leads, before the armor shop.
	var buy_here := ""
	var budget := -1  # GUIDE-188: stones left for armor once the manual named above is bought; -1 = all in hand
	if not has_body and treasury.is_empty() and region_id != "":
		var here := _body_manual_merchant(c, data, region_id)
		if not here.is_empty() and merchant_price(c, data, region_id, String(here["item_id"]), _season_in(flags)) <= c.item_count("spirit_stone"):
			var here_id := String(here["item_id"])
			buy_here = " Buy %s from the %s here for %d stones and learn it." % [data.items[here_id]["name"], here["merchant"], merchant_price(c, data, region_id, here_id, _season_in(flags))]
			line += buy_here
			budget = c.item_count("spirit_stone") - merchant_price(c, data, region_id, here_id, _season_in(flags))
	if not has_armor:
		var armor_start := line.length()
		if region_id != "":
			var armor_id := affordable_armor(c, data, region_id, budget)
			if armor_id != "":
				line += " The %s sells %s for %d stones." % [merchant_selling(data, region_id, armor_id, int(flags.get("_today", -1))), data.items[armor_id]["name"], merchant_price(c, data, region_id, armor_id, _season_in(flags))]
			else:
				var far_clause := _far_armor_clause(c, data, region_id, budget)
				line += far_clause
				if far_clause == "":
					# GUIDE-090: not affordable with stones, but the loot would pay for it.
					var loot_armor := affordable_armor(c, data, region_id, (c.item_count("spirit_stone") if budget < 0 else budget) + int(offer.get("total", 0)))
					if loot_armor != "" and not offer.is_empty():
						line += " The %s sells %s for %d stones.%s" % [merchant_selling(data, region_id, loot_armor, int(flags.get("_today", -1))), data.items[loot_armor]["name"], merchant_price(c, data, region_id, loot_armor, _season_in(flags)), _sell_first_clause(offer)]
		if line.length() == armor_start:
			line += " Wear armor."
	if not has_body and treasury.is_empty() and buy_here == "":
		line += " Learn a body technique such as Stone Skin Tempering."
		if region_id != "":
			var source := body_manual_source(c, data, region_id)
			if source != "":
				var manual := _body_manual_merchant(c, data, region_id)
				if not manual.is_empty():
					source = "%s (%s here, %d stones)" % [data.items[manual["item_id"]]["name"], manual["merchant"], merchant_price(c, data, region_id, String(manual["item_id"]), _season_in(flags))]
				line += " %s teaches one." % source
				# GUIDE-144: the sell-first clause belongs to the merchant source only, not the sect treasury.
				if not manual.is_empty() and not offer.is_empty() and _body_manual_treasury(c, data).is_empty():
					# GUIDE-090: the manual costs more than the stones in hand but the loot would cover it.
					var cost := merchant_price(c, data, region_id, String(manual["item_id"]), _season_in(flags))
					var stones := c.item_count("spirit_stone")
					if cost > stones and cost <= stones + int(offer["total"]):
						line += _sell_first_clause(offer)
			else:
				# GUIDE-337: a far market is named only when its manual is usable now and paid for by stones plus sellable loot.
				var manual_budget := c.item_count("spirit_stone") + int(offer.get("total", 0))
				var far := nearest_selling(c, data, region_id, func(r: String) -> String: return _usable_far_manual(c, data, r, manual_budget))
				if not far.is_empty():
					var manual: String = far["result"]
					line += " %s (%s, %s, %s%s) teaches one." % [data.items[manual]["name"], merchant_selling_when(data, far["region_id"], manual, int(flags.get("_today", -1))), far["region_name"], Calendar.format_duration(int(far["days"])), _by_way_of(c, data, region_id, far)]
	line += " Foundation foes hit hard."
	if Injuries.has_any(c):
		line += " Heal your injuries before you fight."
	return line


## GUIDE-088/090: " Sell your <goods> to the <Merchant> (about N stones) first." from a sell_offer; `here` adds "here".
static func _sell_first_clause(offer: Dictionary, here: bool = false) -> String:
	return " Sell your %s to the %s%s (about %d stones) first." % [offer["goods"], offer["merchant"], " here" if here else "", offer["total"]]


## What a thin-defence Foundation cultivator lacks, named only for what is missing: a cultivator who already knows a
## body art is told to wear armor, and vice versa. "" when the defence is not thin.
static func _thin_defence_missing(c: CharacterData, data: GameData) -> String:
	if c.realm_index != THIN_DEFENCE_REALM:
		return ""
	var has_body := Techniques.knows_kind(c, data, "body")
	var has_armor: bool = c.equipment.get("armor", "") != ""
	if has_body and has_armor:
		return ""
	if has_body:
		return "wear armor"
	return "learn a body technique such as Stone Skin Tempering" + ("" if has_armor else " and wear armor")


## GUIDE-074: why "Fights you can win" is empty for a fighter: thin defence first, else the combat technique to
## practise (mastered ones skipped; only "grow a stage" when all are mastered). "" when no combat technique is known (first_combat_hint covers that) or nothing useful applies.
## GUIDE-099: with `region_id`, an injured fighter who would win something healed is told to heal first.
static func empty_fair_fights_note(c: CharacterData, data: GameData, region_id: String = "", today: int = -1, flags: Dictionary = {}) -> String:
	if not Techniques.knows_kind(c, data, "combat"):
		return ""
	var lead := "Nothing here is in your favour yet: "
	var missing := _thin_defence_missing(c, data)
	if missing != "":
		return lead + missing + "."
	if region_id != "" and not c.injuries.is_empty():
		var could: Array = _with_probe(c, "injuries", {}, func() -> Variant: return fair_fights(c, data, flags, today, region_id))
		if not could.is_empty():
			return lead + "heal your injuries first (healed, you could win: %s)." % String(could[0]["text"])
	var best := _best_unmastered_combat(c, data)
	var can_grow := _can_grow_stage(c, data)
	var body := _body_art_below_typical(c, data)
	if body != "" and (best == "" or _practice_target_text(c, data, best) == ""):
		return lead + "practise %s%s%s." % [data.techniques[body].name, _practice_target_text(c, data, body), "" if not can_grow else " or grow a stage"]
	if best == "":
		if can_grow:
			return lead + "grow a stage."
		if c.realm_index + 1 < data.realms.size():
			return lead + "break through to %s." % data.realms[c.realm_index + 1].name
		return ""
	var target := _practice_target_text(c, data, best)
	if target != "":
		return lead + "practise %s%s%s." % [data.techniques[best].name, target, "" if not can_grow else " or grow a stage"]
	if not can_grow:
		return lead + "practise %s past level %d." % [data.techniques[best].name, Techniques.level(c, best) + 1]
	return lead + "practise %s past level %d or grow a stage." % [data.techniques[best].name, Techniques.level(c, best) + 1]


## GUIDE-162: " to level N (now M)" when a Foundation-or-higher fighter's `tech_id` is below the level a typical
## player has reached by this realm; "" otherwise (today's bare advice stands).
static func _practice_target_text(c: CharacterData, data: GameData, tech_id: String) -> String:
	if tech_id == "" or c.realm_index < 2:
		return ""
	var typical := Techniques.typical_level(data, c.realm_index, tech_id)
	var now := Techniques.level(c, tech_id)
	if now >= typical:
		return ""
	return " to level %d (now %d)" % [typical, now]


## GUIDE-164: the known, unmastered body art furthest worth practising: highest level below the typical level for
## this realm (ties: id). "" below Foundation or when none is below it.
static func _body_art_below_typical(c: CharacterData, data: GameData) -> String:
	if c.realm_index < 2:
		return ""
	var best := ""
	var best_level := -1
	var ids: Array = c.techniques.keys()
	ids.sort()
	for tech_id: String in ids:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or def.kind != "body" or Techniques.is_mastered(c, data, tech_id):
			continue
		var lvl := Techniques.level(c, tech_id)
		if lvl >= Techniques.typical_level(data, c.realm_index, tech_id):
			continue
		if lvl > best_level:
			best = tech_id
			best_level = lvl
	return best


## GUIDE-152: whether `c` has a stage left to grow in the current realm (false at its last stage).
static func _can_grow_stage(c: CharacterData, data: GameData) -> bool:
	var realm: RealmDef = data.realms[c.realm_index]
	return c.stage < realm.stage_count() - 1


## The highest-level combat technique `c` knows and has not mastered (ties: lowest id); "" when none.
static func _best_unmastered_combat(c: CharacterData, data: GameData) -> String:
	var best := ""
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or def.kind != "combat" or Techniques.is_mastered(c, data, tech_id):
			continue
		var lvl := Techniques.level(c, tech_id)
		if best == "" or lvl > Techniques.level(c, best) or (lvl == Techniques.level(c, best) and tech_id < best):
			best = tech_id
	return best


## GUIDE-068: the armor item a merchant in `region_id` sells that beats what `c` wears (most defense, then
## cheapest) and that `c` can pay for in spirit stones; "" when none.
static func affordable_armor(c: CharacterData, data: GameData, region_id: String, budget: int = -1) -> String:
	var worn := Equipment.defense_of(data, String(c.equipment.get("armor", "")))
	var stones := c.item_count("spirit_stone") if budget < 0 else budget
	var best := ""
	for item_id: String in data.items:
		if Equipment.slot_of(data, item_id) != "armor":
			continue
		var defense := Equipment.defense_of(data, item_id)
		if defense <= worn or merchant_selling(data, region_id, item_id) == "":
			continue
		var price := merchant_price(c, data, region_id, item_id)
		if price > stones:
			continue
		if best == "" or defense > Equipment.defense_of(data, best) or (defense == Equipment.defense_of(data, best) and price < merchant_price(c, data, region_id, best)):
			best = item_id
	return best


## GUIDE-158: {item_id, tech_id, cost, rate, current, held} of the sect treasury's fastest cultivation method that `c` can
## claim by rank, does not know, and that beats the main method; {} if none. A method that would eat the
## contribution reserved for the breakthrough pill still to claim is not offered yet.
static func sect_method_offer(c: CharacterData, data: GameData) -> Dictionary:
	if c.is_rogue():
		return {}
	var reserve := 0
	if c.breakthrough_pill == "" and breakthrough_items(c, data).is_empty():
		var pill := sect_pill_entry(c, data)
		if not pill.is_empty():
			reserve = int(pill["cost"])
	var balance := Sects.contribution_balance(c)
	var best := {}
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or not Techniques.is_faster_method(c, data, tech_id):
			continue
		var cost := int(entry["contribution"])
		# A manual already claimed but not yet read is offered whatever the balance (the hint says to read it).
		var held := c.item_count(item_id) > 0
		if not held and (int(c.sect["rank"]) < int(entry.get("min_rank", 0)) or (reserve > 0 and balance - cost < reserve)):
			continue
		var rate := Techniques.method_rate_of(c, data, tech_id)
		if best.is_empty() or rate > float(best["rate"]) or (is_equal_approx(rate, float(best["rate"])) and (cost < int(best["cost"]) or (cost == int(best["cost"]) and item_id < String(best["item_id"])))):
			best = {"item_id": item_id, "tech_id": tech_id, "cost": cost, "rate": rate, "current": Techniques.method_rate(c, data), "held": held}
	return best


## SIM-205: {item_id, tech_id, cost, rate, current, rank, rank_name} of the best faster method manual the treasury sells
## exactly one rank above `c`'s, not held and not known; {} for rogues, when sect_method_offer already speaks, or without one.
static func sect_method_ahead(c: CharacterData, data: GameData) -> Dictionary:
	if c.is_rogue() or not data.sects.has(String(c.sect.get("id", ""))) or not sect_method_offer(c, data).is_empty():
		return {}
	var sect: SectDef = data.sects[String(c.sect["id"])]
	var best := {}
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or int(entry.get("min_rank", 0)) != int(c.sect["rank"]) + 1 or c.item_count(item_id) > 0:
			continue
		if Techniques.knows(c, tech_id) or not Techniques.is_faster_method(c, data, tech_id):
			continue
		var cost := int(entry["contribution"])
		var rate := Techniques.method_rate_of(c, data, tech_id)
		if best.is_empty() or rate > float(best["rate"]) or (is_equal_approx(rate, float(best["rate"])) and (cost < int(best["cost"]) or (cost == int(best["cost"]) and item_id < String(best["item_id"])))):
			best = {"item_id": item_id, "tech_id": tech_id, "cost": cost, "rate": rate, "current": Techniques.method_rate(c, data), "rank": int(entry["min_rank"]), "rank_name": sect.rank_name(int(entry["min_rank"]))}
	return best


## SIM-240: days of missions the next rank's contribution still needs that the HUD teasers may show (further off, the
## teaser lives in the journal's Sect page only).
const RANK_TEASER_DAYS := 60


## SIM-240: true when the next rank is within ~RANK_TEASER_DAYS of mission work (or the contribution is already there and
## something else gates it, or the rank is not contribution-bound). Rogues and the top rank: true (nothing to hide).
static func _next_rank_near(c: CharacterData, data: GameData, flags: Dictionary, today: int = -1) -> bool:
	if c.is_rogue() or not data.sects.has(c.sect["id"]):
		return true
	var sect: SectDef = data.sects[c.sect["id"]]
	var rank := int(c.sect["rank"])
	if rank + 1 >= sect.ranks.size():
		return true
	if today >= 0 and Sects.next_by_contest(c, data):  # a contest rank comes when the contest is held
		var until := Sects.days_until_contest(c, data, today)
		return until >= 0 and until <= RANK_TEASER_DAYS
	var need := int(sect.ranks[rank + 1].get("contribution", 0)) - int(c.sect["contribution"])
	if need <= 0:
		return true
	var rate := 0.0
	for id: String in Sects.available_missions(c, data, flags):
		var m: Dictionary = data.sect_missions[id]
		rate = maxf(rate, float(m.get("contribution", 0)) / float(maxi(int(m.get("days", 1)), 1)))
	return rate > 0.0 and ceili(float(need) / (rate * 0.5)) <= RANK_TEASER_DAYS  # half the best mission pay: travel and duty days


## SIM-261: the treasury teaser shows on the card only once the member holds at least half the manual's contribution cost.
static func _method_ahead_in_reach(c: CharacterData, data: GameData) -> bool:
	var a := sect_method_ahead(c, data)
	return not a.is_empty() and int(c.sect.get("contribution", 0)) * 2 >= int(a["cost"])


## SIM-205: "At Rank 1 (Inner Disciple) the treasury hands out the Azure Cloud Heart Sutra (qi x1.3, yours x1.0) for 700 contribution."
static func sect_method_ahead_hint(c: CharacterData, data: GameData) -> String:
	var a := sect_method_ahead(c, data)
	if a.is_empty():
		return ""
	return "At Rank %d (%s) the treasury hands out the %s (qi x%s, yours x%s) for %d contribution." % [int(a["rank"]), a["rank_name"], String(data.techniques[a["tech_id"]].name), String.num(float(a["rate"]), 1), String.num(float(a["current"]), 1), int(a["cost"])]


## GUIDE-196: true when the treasury method can be claimed (or is held) and gathers qi at 1.5x or more of `c`'s own.
static func _method_offer_leads(c: CharacterData, data: GameData) -> bool:
	var offer := sect_method_offer(c, data)
	if offer.is_empty():
		return false
	if not bool(offer.get("held", false)) and Sects.contribution_balance(c) < int(offer["cost"]):
		return false
	return float(offer["rate"]) >= 1.5 * float(offer["current"])


## GUIDE-158: points at the sect treasury's faster cultivation method; "" without an offer.
static func sect_method_hint(c: CharacterData, data: GameData) -> String:
	var offer := sect_method_offer(c, data)
	if offer.is_empty():
		return ""
	if bool(offer.get("held", false)):
		return "You hold the %s manual: learn it from the Inventory and set it as your main method on the Techniques screen (it gathers qi x%s, your method x%s)." % [data.techniques[offer["tech_id"]].name, String.num(float(offer["rate"]), 1), String.num(float(offer["current"]), 1)]
	var balance := Sects.contribution_balance(c)
	var line := "Your sect treasury hands out the %s (qi x%s, yours x%s) for %d contribution (you have %d)." % [data.techniques[offer["tech_id"]].name, String.num(float(offer["rate"]), 1), String.num(float(offer["current"]), 1), int(offer["cost"]), balance]
	if balance >= int(offer["cost"]):
		line += " Claim it at the sect treasury and learn it there."
	return line


## GUIDE-068: "<Manual> (<Merchant>)" for a body-art manual `c` lacks that a merchant in `region_id` sells,
## else "<Manual> (sect shop, N contribution)" from `c`'s sect shop; "" when neither exists.
static func body_manual_source(c: CharacterData, data: GameData, region_id: String) -> String:
	# GUIDE-144: a manual the sect treasury sells and `c` can claim now beats the merchant.
	var claim := _body_manual_treasury(c, data)
	if not claim.is_empty():
		return "%s (your sect treasury, %d contribution)" % [data.items[claim["item_id"]]["name"], int(claim["contribution"])]
	var found := _body_manual_merchant(c, data, region_id)
	if not found.is_empty():
		return "%s (%s)" % [data.items[found["item_id"]]["name"], found["merchant"]]
	for entry: Dictionary in Sects.shop_items(c, data):
		var tech_id := Items.manual_technique(data, String(entry["item_id"]))
		if tech_id != "" and data.techniques[tech_id].kind == "body" and not Techniques.knows(c, tech_id):
			return "%s (sect shop, %d contribution)" % [data.items[entry["item_id"]]["name"], int(entry["contribution"])]
	return ""


## GUIDE-337: the id of a body-art manual sold in `region_id` that `c` may learn now and can pay for with `budget` stones, else "".
static func _usable_far_manual(c: CharacterData, data: GameData, region_id: String, budget: int) -> String:
	var found := _body_manual_merchant(c, data, region_id, true)
	if found.is_empty():
		return ""
	var item_id := String(found["item_id"])
	if Techniques.can_learn(c, data, Items.manual_technique(data, item_id)) != "" or merchant_price(c, data, region_id, item_id) > budget:
		return ""
	return item_id


## GUIDE-144: the sect shop entry for a body-art manual `c` lacks and can buy right now ({} if none).
static func _body_manual_treasury(c: CharacterData, data: GameData) -> Dictionary:
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id != "" and data.techniques[tech_id].kind == "body" and not Techniques.knows(c, tech_id) and c.item_count(item_id) == 0 and Sects.check_purchase(c, data, item_id) == "":
			return entry
	return {}


## GUIDE-072: {item_id, merchant} for the first body-art manual `c` lacks that a merchant in `region_id` sells; {} if none.
static func _body_manual_merchant(c: CharacterData, data: GameData, region_id: String, with_stalls: bool = false) -> Dictionary:
	for item_id: String in data.items:
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or data.techniques[tech_id].kind != "body" or Techniques.knows(c, tech_id):
			continue
		var merchant := merchant_selling(data, region_id, item_id)
		if merchant == "" and with_stalls:
			merchant = String(timed_stall(data, region_id, item_id).get("display_name", ""))  # GUIDE-208
		if merchant != "":
			return {"item_id": item_id, "merchant": merchant}
	return {}


## GUIDE-075: " The <Merchant> in <Region> (<duration>) sells <Armor> for N stones." for the nearest market that
## sells armor `c` can afford (GUIDE-072), or "" when none is in reach.
static func _far_armor_clause(c: CharacterData, data: GameData, region_id: String, budget: int = -1) -> String:
	var found := _far_armor(c, data, region_id, budget)
	if found.is_empty():
		return ""
	var far: Dictionary = found["far"]
	return " The %s %s sells %s for %d stones." % [merchant_selling(data, far["region_id"], found["armor_id"]), _far_where(c, data, region_id, far), data.items[found["armor_id"]]["name"], found["price"]]


## GUIDE-150: {armor_id, price, far} for the nearest market's affordable armor (see _far_armor_clause), {} when none.
static func _far_armor(c: CharacterData, data: GameData, region_id: String, budget: int = -1) -> Dictionary:
	var far := nearest_selling(c, data, region_id, func(r: String) -> String: return affordable_armor(c, data, r, budget))
	if far.is_empty():
		return {}
	var armor_id: String = far["result"]
	return {"armor_id": armor_id, "price": merchant_price(c, data, far["region_id"], armor_id), "far": far}


## GUIDE-150: the stone price of the armor `armor_hint` names for `c` in `region_id` (including its loot-selling and
## far-market variants), 0 when the hint is silent.
static func armor_hint_price(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> int:
	if armor_hint(c, data, region_id, flags) == "":
		return 0
	var armor_id := affordable_armor(c, data, region_id)
	if armor_id != "":
		return merchant_price(c, data, region_id, armor_id)
	var far := _far_armor(c, data, region_id)
	if not far.is_empty():
		return int(far["price"])
	var offer := sell_offer(c, data, region_id, flags)
	if offer.is_empty():
		return 0
	var budget := c.item_count("spirit_stone") + int(offer["total"])
	armor_id = affordable_armor(c, data, region_id, budget)
	if armor_id != "":
		return merchant_price(c, data, region_id, armor_id)
	far = _far_armor(c, data, region_id, budget)
	return int(far.get("price", 0))


## GUIDE-100: ", by way of <Region>" when the first stop towards `far` (a nearest_selling result) is not `far` itself, else "".
static func _by_way_of(c: CharacterData, data: GameData, region_id: String, far: Dictionary) -> String:
	var hop := first_hop(c, data, region_id, String(far["region_id"]))
	if hop == "" or hop == String(far["region_id"]):
		return ""
	return ", by way of " + Exploration.region_name(data, hop)


## GUIDE-100: "in <Region> (<duration>[, by way of <Region>])" for a nearest_selling result.
static func _far_where(c: CharacterData, data: GameData, region_id: String, far: Dictionary) -> String:
	return "in %s (%s%s)" % [far["region_name"], Calendar.format_duration(int(far["days"])), _by_way_of(c, data, region_id, far)]


## GUIDE-072: the nearest region (at most NEAREST_HOPS routes away, nearest by total route days, routes gated
## above `c`'s realm skipped) where `pick.call(region_id) -> String` is non-empty. Returns
## {region_id, region_name, days, result}, or {} when none; `region_id` itself counts with days 0.
static func nearest_selling(c: CharacterData, data: GameData, region_id: String, pick: Callable) -> Dictionary:
	var map := _route_day_map(c, data, region_id, NEAREST_HOPS)
	var best_days: Dictionary = map["days"]
	for r: String in map["order"]:
		var result: String = pick.call(r)
		if result != "":
			return {"region_id": r, "region_name": Exploration.region_name(data, r), "days": int(best_days[r]), "result": result}
	return {}


## GUIDE-225: runs `f` with `c.<field>` temporarily set to `value`, restores it and returns f's result (no character copy).
static func _with_probe(c: CharacterData, field: String, value: Variant, f: Callable) -> Variant:
	var saved: Variant = c.get(field)
	c.set(field, value)
	var result: Variant = f.call()
	c.set(field, saved)
	return result


## GUIDE-083: shortest total base route days from `from_id` to `to_id` (no hop limit, routes failing
## Exploration.check_travel skipped). 0 when equal, -1 when unreachable or unknown.
## GUIDE-224: `ignore_realm_gates` also walks roads closed by a route's min_realm (the length only, no copy of `c`).
static func route_days(c: CharacterData, data: GameData, from_id: String, to_id: String, ignore_realm_gates: bool = false) -> int:
	if not data.regions.has(from_id) or not data.regions.has(to_id):
		return -1
	var days: Dictionary = _route_day_map(c, data, from_id, -1, ignore_realm_gates)["days"]
	return int(days[to_id]) if days.has(to_id) else -1


## SECT-031: the joining card for `sect_id` as seen from `region_id`:
## {name, rank_name, home_region_name, home_days (0 at home, -1 closed), duty (never empty), perks (max 3), first_step}.
static func sect_welcome(c: CharacterData, data: GameData, sect_id: String, region_id: String) -> Dictionary:
	var sect: SectDef = data.sects[sect_id]
	var home := Sects.home_region(data, sect_id)
	var home_name := String(data.regions[home].name) if data.regions.has(home) else ""
	var days := route_days(c, data, region_id, home) if home != "" else -1
	var duty := Sects.monthly_duty(c, data)
	var perks := PackedStringArray()
	for perk in Sects.membership_perks(c, data, sect_id):
		if perks.size() < 3:
			perks.append(perk)
	var step := ""
	if days > 0:
		step = "Walk to %s (%dd) and report at the hall" % [home_name, days]
	elif days == 0:
		var missions := Sects.available_missions(c, data)
		step = "Take the mission '%s' at the hall" % String(data.sect_missions[missions[0]].get("name", missions[0])) if not missions.is_empty() else "Take a mission at the hall"
	else:
		step = "Find the road to %s and report at the hall" % home_name
	return {"name": sect.name, "rank_name": sect.rank_name(int(c.sect["rank"])), "home_region_name": home_name,
		"home_days": days, "duty": "Monthly duty: %d contribution" % duty if duty > 0 else "No monthly duty at this rank", "perks": perks, "first_step": step}


## WU-604: up to 4 short rows on what the hall offers `c` ("Mission board: 3 open now", "Lecture: ...", "Treasury: ...",
## "Next rank: ..."); rows that do not apply are left out. Empty for rogues.
static func hall_services(c: CharacterData, data: GameData, _region_id: String, total_days: int, flags: Dictionary = {}) -> PackedStringArray:
	var out := PackedStringArray()
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])):
		return out
	var ready := 0
	for id in Sects.available_missions(c, data, flags):
		if Sects.check_mission(c, data, id, flags) == "":
			ready += 1
	if ready > 0:
		out.append("Mission board: %d open now" % ready)
	var lecture := Sects.lecture_def(c, data)
	if not lecture.is_empty():
		var lname := String(lecture.get("name", "the elder's lecture"))
		if Sects.check_lecture(c, data, total_days) == "":
			out.append("Lecture: %s: open this month (%dd left)" % [lname, Sects.days_left_in_month(total_days)])
		else:
			out.append("Lecture: %s, next month" % lname)
	var cheapest := {}
	for entry in Sects.shop_items(c, data):
		if cheapest.is_empty() or int(entry["contribution"]) < int(cheapest["contribution"]):
			cheapest = entry
	if not cheapest.is_empty() and data.items.has(String(cheapest["item_id"])):
		out.append("Treasury: %s for %d contribution" % [String(data.items[String(cheapest["item_id"])].name), int(cheapest["contribution"])])
	var needs := Sects.rank_needs(c, data)
	if not needs.is_empty():
		out.append("Next rank: %s" % ", ".join(needs))
	while out.size() > 4:
		out.remove_at(out.size() - 1)
	return out


## SECT-032: the hint for a new disciple who has not reported at the hall yet ("" otherwise).
static func report_hint(c: CharacterData, data: GameData, region_id: String) -> String:
	if not Sects.needs_report(c):
		return ""
	var home := Sects.home_region(data, String(c.sect["id"]))
	var hall := Sects.hall_name(data, home if home != "" else region_id, c)
	if hall == "":
		hall = "sect hall"
	if home == "" or home == region_id:
		return "Report at the %s: new disciples get their issue there." % hall
	var home_name := String(data.regions[home].name)
	var days := route_days(c, data, region_id, home)
	if days < 0:
		return "Find the road to %s and report at the %s: new disciples get their issue there." % [home_name, hall]
	return "Report at the %s in %s (%dd): new disciples get their issue there." % [hall, home_name, days]


## GUIDE-264: what closes the road `from_id` -> `to_id` for `c`: {} when it is walkable now (or never), else
## {"realm_index", "realm_name", "days"} for the lowest realm at which it opens.
static func route_gate(c: CharacterData, data: GameData, from_id: String, to_id: String) -> Dictionary:
	if route_days(c, data, from_id, to_id) >= 0 or route_days(c, data, from_id, to_id, true) < 0:
		return {}
	for i in range(c.realm_index + 1, data.realms.size()):
		var d := int(_with_probe(c, "realm_index", i, func() -> int: return route_days(c, data, from_id, to_id)))
		if d >= 0:
			return {"realm_index": i, "realm_name": data.realms[i].name, "days": d}
	return {}


## GUIDE-098: the first region on the shortest-days route from `from_id` to `to_id`; "" when equal, unknown or unreachable.
static func first_hop(c: CharacterData, data: GameData, from_id: String, to_id: String) -> String:
	if from_id == to_id or not data.regions.has(from_id) or not data.regions.has(to_id):
		return ""
	var prev: Dictionary = _route_day_map(c, data, from_id, -1)["prev"]
	if not prev.has(to_id):
		return ""
	var cur: String = to_id
	while prev[cur] != from_id:
		cur = prev[cur]
	return cur


## SHOP-005: true when `hint` sends the player to buy something ("Buy ..." or "... sells ..."), not to sell, gather or craft.
static func is_buy_hint(hint: String) -> bool:
	return hint.contains("Buy ") or hint.contains(" sells ")


## SHOP-002: the id of the item whose name appears in `hint` (longest name wins); "" when none.
static func hinted_item_id(data: GameData, hint: String) -> String:
	var all := hinted_item_ids(data, hint)
	return all[0] if not all.is_empty() else ""


## SHOP-004: every item whose name appears in `hint`, longest name first (a name inside a longer hinted name is dropped).
static func hinted_item_ids(data: GameData, hint: String) -> Array:
	var found: Array = []
	for id: String in data.items:
		var n := String(data.items[id].get("name", ""))
		if n != "" and hint.contains(n):
			found.append(id)
	found.sort_custom(func(a: String, b: String) -> bool:
		var la := String(data.items[a].get("name", "")).length()
		var lb := String(data.items[b].get("name", "")).length()
		return la > lb or (la == lb and a < b))
	var out: Array = []
	for id: String in found:
		var n := String(data.items[id].get("name", ""))
		var inside := false
		for kept: String in out:
			if String(data.items[kept].get("name", "")).contains(n):
				inside = true
				break
		if not inside:
			out.append(id)
	return out


## GFX-274: the display name of the first place of `region_id` (regions.json places have no ids) that `line` names, longest
## name first so "Village Clinic" beats "Clinic"; "" when it names none there.
static func hint_place(line: String, data: GameData, region_id: String) -> String:
	var names: Array = []
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		var n := String(place.get("display_name", ""))
		if n != "" and not names.has(n):
			names.append(n)
	names.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	for n: String in names:
		if line.contains(n):
			return n
	return ""


## GUIDE-098: the id of the region whose name appears in `hint` (longest name first), skipping `current_id`; "" when none.
static func hinted_region(data: GameData, hint: String, current_id: String) -> String:
	var ids: Array = data.regions.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return Exploration.region_name(data, a).length() > Exploration.region_name(data, b).length())
	for id: String in ids:
		var n := Exploration.region_name(data, id)
		if id != current_id and n != "" and hint.contains(n):
			return id
	return ""


## Dijkstra over region routes: {"days": region_id -> total days, "order": regions in settle order, "prev": region_id -> region it was reached from}.
## `max_hops` < 0 means unlimited.
static func _route_day_map(c: CharacterData, data: GameData, region_id: String, max_hops: int, ignore_realm_gates: bool = false) -> Dictionary:
	var best_days := {region_id: 0}
	var prev := {}
	var hops := {region_id: 0}
	var frontier: Array[String] = [region_id]
	var order: Array[String] = []
	while not frontier.is_empty():
		var cur: String = frontier[0]
		for f: String in frontier:
			if int(best_days[f]) < int(best_days[cur]):
				cur = f
		frontier.erase(cur)
		order.append(cur)
		if max_hops >= 0 and int(hops[cur]) >= max_hops:
			continue
		for route: Dictionary in data.regions.get(cur, {}).get("routes", []):
			var to: String = route["to"]
			if not data.regions.has(to) or order.has(to):
				continue
			if not ignore_realm_gates and not Exploration.check_travel(c, data, cur, to)["ok"]:
				continue
			var d := int(best_days[cur]) + Exploration.travel_days(c, data, int(route.get("days", 1)))
			if not best_days.has(to) or d < int(best_days[to]):
				best_days[to] = d
				prev[to] = cur
				hops[to] = int(hops[cur]) + 1
				if not frontier.has(to):
					frontier.append(to)
	return {"days": best_days, "order": order, "prev": prev}


## GUIDE-054: a Mortal who practises a craft and has played MORTAL_CRAFTER_NUDGE_DAY days hears where to begin
## cultivating. "" otherwise (not Mortal, no profession, too early, `today` unknown, or already able to
## break through: the breakthrough hint covers that).
static func mortal_crafter_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}) -> String:
	if c.realm_index != 0 or c.professions.is_empty() or today < MORTAL_CRAFTER_NUDGE_DAY:
		return ""
	if Cultivation.can_attempt_breakthrough(c, data):
		return ""
	var best := _meditation_spot(c, data, region_id, flags)
	var eta := ""
	if float(best["rate"]) > 0.0:
		eta = " (about %s)" % Calendar.format_duration(ceili(float(best["needed"]) / float(best["rate"])))
	var spot := String(best["spot"])
	return "You are still a mortal. Meditate at %s to begin cultivating%s; your craft will keep." % [spot, eta]


## GUIDE-057: a Qi Refining crafter who has not cultivated for IDLE_CULTIVATION_DAYS hears where to
## carry on. "" otherwise (other realm, no profession, `today` unknown, recently meditated, or at a bottleneck).
static func idle_crafter_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}) -> String:
	if c.realm_index != 1 or c.professions.is_empty() or today < 0:
		return ""
	var idle := today - maxi(c.last_meditated_day, 0)
	if idle < IDLE_CULTIVATION_DAYS or Cultivation.is_at_bottleneck(c, data):
		return ""
	var best := _meditation_spot(c, data, region_id, flags)
	# -1: older saves never stamped the day, so don't claim how long it has been.
	var since := "lately" if c.last_meditated_day < 0 else "in %s" % Calendar.format_duration(idle)
	if float(best["rate"]) > 0.0:
		# GUIDE-125: the spot first (the HUD shows only HEADLINE_CHARS), the idle time last.
		var days := ceili(Cultivation.days_to_next_stage(c, data, float(best["density"])))
		return "Meditate at %s: about %s to %s (you have not cultivated %s)." % [String(best["spot"]), Calendar.format_duration(days), _next_step_name(c, data), since]
	return "You have not cultivated %s." % since


## GUIDE-301: days of meditation from which a stage is "far" and worth a goal line.
const STAGE_GOAL_MIN_DAYS := 30


## GUIDE-301: "Goal: Qi Refining 5th Layer in about 3 months at Cloud-Sea Cliff (x5.0)" for a cultivator whose next
## stage is STAGE_GOAL_MIN_DAYS+ days of meditation away, so a long stretch shows progress. When a clearly denser
## spot is reachable the line names that one. "" for a mortal, at a bottleneck, with a near stage, or no region. Pure.
static func stage_goal_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	if c.realm_index < 1 or region_id == "" or Cultivation.is_at_bottleneck(c, data):
		return ""
	var here := best_qi_in_region(c, data, region_id, flags)
	var far := best_qi_reachable(c, data, region_id, flags)
	var best := far if float(far["density"]) > float(here["density"]) * 1.25 else here
	var days := Cultivation.days_to_next_stage(c, data, float(best["density"]))
	if days < STAGE_GOAL_MIN_DAYS:
		return ""
	var realm: RealmDef = data.realms[c.realm_index]
	var target := "%s %s" % [realm.name, realm.stage_names[c.stage + 1]] if c.stage + 1 < realm.stage_count() else _next_step_name(c, data)
	var place := String(best["name"])
	if place == "":
		place = String(data.regions.get(String(best["region"]), {}).get("name", "a meditation spot"))
	return "Goal: %s in about %s at %s" % [target, Calendar.format_duration_rough(days), _place_with_density(place, float(best["density"]))]


## SIM-184: "Cloud-Sea Cliff (x5.0)", or the name alone when it already ends in "(5x qi)".
static func _place_with_density(place: String, density: float) -> String:
	if place.contains("x qi)"):
		return place
	return "%s (x%s)" % [place, String.num(density, 1)]


## SIM-227: "Rank 2 needs 2000 contribution (you have 180): Drive Off the Fog-Antler Stag pays 100 (Easy)." for a member of
## rank 0/1 still short of the next rank's contribution (not when the next rank is won at the contest, SECT-050): the doable board mission with the most contribution (odds >= 60 in
## 100 or no fight; ties by fewer days). <= 110 chars: drops "(Easy)", then the "you have" clause. "" otherwise. Pure.
const RANK_MISSION_MIN_ODDS := 0.6
const RANK_MISSION_MAX_LEN := 110

## SIM-231: the mission id rank_mission_line names ("" when none).
static func rank_mission_id(c: CharacterData, data: GameData, flags: Dictionary = {}) -> String:
	var best := ""
	for id: String in Sects.available_missions(c, data, flags):
		if Sects.check_mission(c, data, id, flags) != "":
			continue
		var enemy_id := String(data.sect_missions[id].get("enemy", ""))
		if enemy_id != "" and data.enemies.has(enemy_id) and Combat.win_chance(c, data, data.enemies[enemy_id]) < RANK_MISSION_MIN_ODDS:
			continue
		if best == "" or _mission_beats(data.sect_missions[id], data.sect_missions[best]):
			best = id
	return best


static func rank_mission_line(c: CharacterData, data: GameData, flags: Dictionary = {}) -> String:
	if c.is_rogue() or c.realm_index < 1 or not data.sects.has(String(c.sect["id"])):
		return ""
	var sect: SectDef = data.sects[c.sect["id"]]
	var rank := int(c.sect["rank"])
	if rank > 1 or rank + 1 >= sect.ranks.size():
		return ""
	if Sects.next_by_contest(c, data):  # REVIEW: a by_contest rank is won at the contest only; its contribution does not gate it (SECT-050)
		return ""
	var need := int(sect.ranks[rank + 1].get("contribution", 0))
	var have := int(c.sect.get("contribution", 0))
	if need <= have:
		return ""
	var best := rank_mission_id(c, data, flags)
	if best == "":
		return ""
	var m: Dictionary = data.sect_missions[best]
	var danger := Sects.mission_danger(c, data, best)
	var tag := " (%s)" % danger if danger != "" else ""
	var head := "Rank %d needs %d contribution" % [rank + 1, need]
	var tail := "%s pays %d" % [String(m.get("name", best)), int(m.get("contribution", 0))]
	var line := "%s (you have %d): %s%s." % [head, have, tail, tag]
	if line.length() > RANK_MISSION_MAX_LEN:
		line = "%s (you have %d): %s." % [head, have, tail]
	if line.length() > RANK_MISSION_MAX_LEN:
		line = "%s: %s." % [head, tail]
	return line


## GUIDE-305: "Goal: Rank 2 (Inner Disciple) in the Azure Cloud Sect: 140/300 contribution, ~40 days of missions" for a
## sect member short of the next rank's contribution; the days assume the best contribution-per-day mission the
## sect offers at this rank. "" for rogues, the top rank, or when the contribution is already there. Pure.
static func sect_rank_goal_hint(c: CharacterData, data: GameData, flags: Dictionary = {}, region_id: String = "") -> String:
	if c.is_rogue() or c.realm_index < 1:
		return ""
	var sect: SectDef = data.sects[c.sect["id"]]
	var rank := int(c.sect["rank"])
	if rank + 1 >= sect.ranks.size():
		return ""
	var need := int(sect.ranks[rank + 1].get("contribution", 0))
	var have := int(c.sect["contribution"])
	if need <= have:
		# SIM-179: the contribution is there but something else gates the rank: say what.
		if _rank_realm_gate(c, data, sect.ranks[rank + 1]) != "":
			return ""  # SIM-304: the realm goal already covers it
		var needs := Sects.rank_needs(c, data)
		if Sects.next_by_contest(c, data):  # a contest rank has its own contest lines
			return ""
		if needs.is_empty():
			return _trial_goal_line(c, data, sect, rank, region_id)
		return "Sect: %s for Rank %d (%s)" % [" and ".join(needs), rank + 1, sect.rank_name(rank + 1)]
	var rate := 0.0
	for id: String in Sects.available_missions(c, data, flags):
		var m: Dictionary = data.sect_missions[id]
		rate = maxf(rate, float(m.get("contribution", 0)) / float(maxi(int(m.get("days", 1)), 1)))
	var line := "Goal: Rank %d (%s) in %s: %d/%d contribution" % [rank + 1, sect.rank_name(rank + 1), sect.name, have, need]
	if rate > 0.0:
		line += ", ~%s of missions" % Calendar.format_duration(ceili(float(need - have) / rate))
	var gate := _rank_realm_gate(c, data, sect.ranks[rank + 1])
	if gate != "":
		line += ", opens at %s" % gate  # SIM-304: a realm the player lacks is named, not left to look doable
	return line


## SIM-304: the realm (or stage) label the next rank needs when the character has not reached it yet, else "".
static func _rank_realm_gate(c: CharacterData, data: GameData, def: Dictionary) -> String:
	var min_realm := data.realm_index_of(String(def.get("min_realm", "mortal")))
	var min_stage := int(def.get("min_stage", 0))
	if min_realm <= 0 or c.realm_index > min_realm or (c.realm_index == min_realm and c.stage >= min_stage):
		return ""
	return data.realms[min_realm].stage_label(min_stage) if min_stage > 0 else data.realms[min_realm].name


## SIM-304 (review): meditation days until `c` stands at the gate `min_realm`/`min_stage`, only when that is the next
## step (the next stage of this realm, or the next realm's start: days to this realm's bottleneck); else -1, since
## days_to_next_stage alone would undercount a gate several stages away.
static func _days_to_realm_gate(c: CharacterData, data: GameData, min_realm: int, min_stage: int) -> int:
	if min_realm == c.realm_index and min_stage == c.stage + 1:
		return Cultivation.days_to_next_stage(c, data)
	if min_realm == c.realm_index + 1 and min_stage == 0:
		return Cultivation.days_to_bottleneck(c, data)
	return -1


## SIM-189: "Sect: win the <rank> trial at the <Hall> (55 in 100)" for a member who holds the next rank's contribution
## and realm while a trial gates it; hopeless odds name the lever instead. "" when no trial is open.
const TRIAL_GOAL_MAX_LEN := 96

static func _trial_goal_line(c: CharacterData, data: GameData, sect: SectDef, rank: int, region_id: String) -> String:
	if not Sects.needs_trial(c, data):
		return ""
	var odds := trial_odds(c, data)
	if odds < 0.0:
		return ""
	var pct := roundi(odds * 20.0) * 5  # nearest 5, like Appraisal
	var rank_name := sect.rank_name(rank + 1)
	if _trial_hopeless(c, data):
		var head := "Sect: %s trial at %d in 100: " % [rank_name, pct]
		var lever := _trial_lever(c, data, region_id)
		if lever == "":
			return head.trim_suffix(": ")
		var room := TRIAL_GOAL_MAX_LEN - head.length() - " first".length()
		if lever.length() > room:
			lever = lever.substr(0, maxi(room - 3, 1)).strip_edges() + "..."
		return head + lever + " first"
	var hall := ""
	if region_id != "":
		var far := nearest_selling(c, data, region_id, func(r: String) -> String: return Sects.hall_name(data, r, c))
		if not far.is_empty():
			hall = " at the %s" % far["result"]
	return "Sect: win the %s trial%s (%d in 100)" % [rank_name, hall, pct]


## GUIDE-103: what the next qi goal is called: "the next layer" (or `plain`), or at a realm's last
## stage "the <next realm> breakthrough".
static func _next_step_name(c: CharacterData, data: GameData, plain: String = "the next layer") -> String:
	if c.realm_index + 1 < data.realms.size() and c.stage == data.realms[c.realm_index].stage_count() - 1:
		return "the %s breakthrough" % data.realms[c.realm_index + 1].name
	return plain


## GUIDE-066: a crafter who can craft nothing right now, and whose first in-rank recipe is short only of
## bought-only ingredients (no gather place yields them, a merchant in `region_id` sells them), hears
## where to buy. "" for a non-crafter, one who can craft something, or when no merchant here sells it.
static func buy_ingredient_hint(c: CharacterData, data: GameData, region_id: String, season: String = "", today: int = -1) -> String:
	if c.professions.is_empty() or region_id == "" or not craftable_now(c, data).is_empty():
		return ""
	for prof_id: String in data.professions:
		if not c.professions.has(prof_id):
			continue
		for recipe_id: String in Alchemy.known_recipes(c, data, prof_id):
			var recipe: Dictionary = data.recipes[recipe_id]
			if int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
				continue
			var item_id := ""
			var bought_only := true
			var seller := {}
			for ing: String in recipe["ingredients"]:
				if ing == "spirit_stone" or c.item_count(ing) >= int(recipe["ingredients"][ing]):
					continue
				if herb_place(c, data, ing, region_id) != "" or Exploration.best_gather_place(c, data, ing, region_id) != "":
					bought_only = false
					break
				var found := nearest_selling(c, data, region_id, func(r: String) -> String: return merchant_selling(data, r, ing, today))
				if found.is_empty():
					var stall := timed_stall(data, region_id, ing, today)
					if today >= 0 and not stall.is_empty() and item_id == "":
						return _stall_ingredient_line(c, data, recipe, ing, stall, today)
					bought_only = false
					break
				if item_id == "":
					item_id = ing
					seller = found
			if not bought_only or item_id == "":
				continue
			var line := ""
			if int(seller["days"]) == 0:
				line = "Your %s needs %s: the %s sells them for %d stones each." % [recipe["name"], Items.item_plural(data, item_id, 2), merchant_selling(data, region_id, item_id, today), merchant_price(c, data, region_id, item_id, season)]
			else:
				line = "Your %s needs %s: the %s %s sells them for %d stones each." % [recipe["name"], Items.item_plural(data, item_id, 2), seller["result"], _far_where(c, data, region_id, seller), merchant_price(c, data, seller["region_id"], item_id, season)]
			if c.item_count("spirit_stone") < Alchemy.shortfall_cost(c, data, recipe_id):
				line += " Sell gathered herbs or take odd jobs first."
			var unit_price: int = merchant_price(c, data, String(seller["region_id"]) if int(seller["days"]) > 0 else region_id, item_id, season)
			# GUIDE-078: bought paper plus the recipe's stones (the rest is gathered) against what the output sells for.
			var spend := int(recipe["ingredients"][item_id]) * unit_price + int(recipe["ingredients"].get("spirit_stone", 0))
			if spend >= int(Alchemy.recipe_margin(data, recipe_id)["value"]):
				line += " It barely pays: sell what you craft before buying more."
			return line
	return ""


## SIM-264: the most batches the Next steps craft line asks for (SIM-276: fewer when the pack and shops supply fewer).
const PAYING_CRAFT_BATCHES := 3
## SIM-264: the output must sell for at least this many times the ingredients' shop price.
const PAYING_CRAFT_MIN_RATIO := 1.3
## The craft verb per profession (the crafting screen's buttons use the same words).
const CRAFT_VERBS := {"alchemist": "Refine", "blacksmith": "Forge", "talisman_master": "Inscribe", "array_master": "Refine", "beast_tamer": "Mix"}


## SIM-276: how many batches (0..PAYING_CRAFT_BATCHES) of `recipe_id` the pack plus the shops of `region_id` can supply.
## An ingredient a merchant sells here is unlimited; one that is not limits the count to held / needed. Spirit stones are ignored.
static func craft_batches(c: CharacterData, data: GameData, region_id: String, recipe_id: String, today: int = -1) -> int:
	var n := PAYING_CRAFT_BATCHES
	var ingredients: Dictionary = data.recipes[recipe_id]["ingredients"]
	for ing: String in ingredients:
		var need := int(ingredients[ing])
		if ing == "spirit_stone" or need <= 0 or merchant_selling(data, region_id, ing, today) != "":
			continue
		n = mini(n, c.item_count(ing) / need)
	return n


## SIM-264: "Refine 3 Qi Gathering Pills at Alchemy Furnace in Qingshi Village (sells ~30, ingredients ~9)" for a
## character holding a profession (verb from CRAFT_VERBS: "Forge 3 ..." for a Blacksmith) with a known, in-rank recipe whose ingredients they hold (one batch) or a merchant in
## `region_id` sells, and whose output sells for >= PAYING_CRAFT_MIN_RATIO x the ingredients (Alchemy.recipe_margin, the
## same prices the crafting screen shows). The best net recipe wins. <= 90 chars: the short form "Refine <item>: +N net".
## "" for no profession, nothing paying, or no region. Pure.
static func paying_craft_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1) -> String:
	if c.professions.is_empty() or region_id == "":
		return ""
	var best_id := ""
	var best_net := 0
	for recipe_id: String in data.recipes:
		var recipe: Dictionary = data.recipes[recipe_id]
		var prof_id := String(recipe["profession"])
		if not c.professions.has(prof_id) or not Alchemy.knows(c, data, recipe_id) or int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
			continue
		if craft_batches(c, data, region_id, recipe_id, today) <= 0:
			continue
		var margin := Alchemy.recipe_margin(data, recipe_id)
		var cost := int(margin["cost"])
		var value := int(margin["value"])
		if float(value) < PAYING_CRAFT_MIN_RATIO * float(cost) or value <= cost:
			continue
		if value - cost > best_net:
			best_net = value - cost
			best_id = recipe_id
	if best_id == "":
		return ""
	var batches := craft_batches(c, data, region_id, best_id, today)
	var recipe: Dictionary = data.recipes[best_id]
	var margin := Alchemy.recipe_margin(data, best_id)
	var out_item := String(recipe["output"]["item"])
	var count := int(recipe["output"].get("count", 1)) * batches
	var place := workshop_place(data, region_id)
	var name := Items.item_plural(data, out_item, count)
	var verb := String(CRAFT_VERBS.get(String(recipe["profession"]), "Craft"))
	var line := "%s %d %s at %s (sells ~%d, ingredients ~%d)" % [verb, count, name, place if place != "" else "a workshop", int(margin["value"]) * batches, int(margin["cost"]) * batches]
	if line.length() > 90:
		line = "%s %s: +%d net" % [verb, name, best_net * batches]
	return line


## GUIDE-066: display name of the first merchant place in `region_id` that stocks `item_id`; "" if none.
static func merchant_selling(data: GameData, region_id: String, item_id: String, today: int = -1) -> String:
	var place := merchant_place(data, region_id, item_id, false, today)
	return String(place.get("display_name", "merchant")) if not place.is_empty() else ""


## GUIDE-208: like `merchant_selling`, but a market-day stall that is the only seller also counts, with its next market
## day when `today` >= 0: "Herb Stall, next market day in 3 days" / "Herb Stall, open today". "" if none.
static func merchant_selling_when(data: GameData, region_id: String, item_id: String, today: int = -1) -> String:
	var name := merchant_selling(data, region_id, item_id, today)
	if name != "":
		return name
	var stall := timed_stall(data, region_id, item_id, today)
	if stall.is_empty():
		return ""
	return String(stall.get("display_name", "market stall")) + _market_when(stall, today)


## MARKET-003: the market-day stall (a merchant place with `open_days`) in `region_id` that stocks `item_id`, or {}.
static func timed_stall(data: GameData, region_id: String, item_id: String, today: int = -1) -> Dictionary:
	var item: Dictionary = data.items.get(item_id, {})
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("type", "")) == "merchant" and p.has("open_days") and Items.merchant_sells(data, item, p.get("stock_tags", []), int(p.get("max_price", 0)), today):
			return p
	return {}


static func _stall_ingredient_line(c: CharacterData, data: GameData, recipe: Dictionary, item_id: String, stall: Dictionary, today: int) -> String:
	var ahead := Places.days_until_open(stall, today)
	var when := "open today" if ahead == 0 else "next market day in %s" % Calendar.format_duration(ahead)
	return "Your %s needs %s: the %s sells them (%s; %s)." % [recipe["name"], Items.item_plural(data, item_id, 2), stall.get("display_name", "market stall"), Places.days_phrase(stall), when]


## GUIDE-073: the first merchant place in `region_id` that stocks `item_id`, or {}. Market-day stalls are skipped
## (MARKET-003: a closed stall is never pointed at as if it were open; see `timed_stall`).
## MARKET-006: with `with_stall`, a stall that is the only seller comes back as a copy flagged `stall: true`.
static func merchant_place(data: GameData, region_id: String, item_id: String, with_stall: bool = false, today: int = -1) -> Dictionary:
	var item: Dictionary = data.items.get(item_id, {})
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("type", "")) == "merchant" and not p.has("open_days") and not p.has("festival_only") and Items.merchant_sells(data, item, p.get("stock_tags", []), int(p.get("max_price", 0)), today):  # QA-269: a festival stall is only open in its festival
			return p
	if with_stall:
		var stall := timed_stall(data, region_id, item_id, today)
		if not stall.is_empty():
			var flagged := stall.duplicate()
			flagged["stall"] = true
			return flagged
	return {}


## GUIDE-073: what the merchant selling `item_id` in `region_id` charges `c`: base price with the merchant's
## sect reputation and the region's renown applied. World-event prices need GameState and are left out.
## GUIDE-203/204: with a `season` the seasonal herb price applies. Hint lines that take `flags`
## read the season from it (`with_season`, set once in `hints`).
static func with_season(flags: Dictionary, today: int) -> Dictionary:
	if today < 0:
		return flags
	var out := flags.duplicate()
	out["_season"] = Calendar.season_of(today)
	out["_today"] = today
	return out


## MARKET-004: true when the merchant `place` is a seller `flags` can count on today. Always-open merchants are;
## a market-day stall (`open_days`) only on its days, and never when today is unknown (flags carry `_today`).
static func seller_open(place: Dictionary, flags: Dictionary) -> bool:
	if not place.has("open_days"):
		return true
	return flags.has("_today") and Places.is_open(place, int(flags["_today"]))


static func _season_in(flags: Dictionary) -> String:
	return String(flags.get("_season", ""))


static func merchant_price(c: CharacterData, data: GameData, region_id: String, item_id: String, season: String = "") -> int:
	return _place_price(c, data, region_id, item_id, merchant_place(data, region_id, item_id, true), season)


static func _place_price(c: CharacterData, data: GameData, region_id: String, item_id: String, place: Dictionary, season: String = "") -> int:
	return maxi(1, roundi(Reputation.buy_price(c, data, item_id, String(place.get("faction", "")), 1.0, season) * Renown.buy_multiplier(c, data, region_id)))


## WU-253: plain-words description of what a merchant place sells, from its `stock_tags`.
static func merchant_goods(place: Dictionary) -> String:
	var words := merchant_goods_list(place)
	var text := ", ".join(words) if not words.is_empty() else "pills and sundries"
	if int(place.get("max_price", 0)) > 0:
		text += " (cheap goods)"
	return text


## WU-528: the goods words of a merchant as a list (merchant_goods joins them).
static func merchant_goods_list(place: Dictionary) -> PackedStringArray:
	var words: PackedStringArray = []
	for tag: Variant in place.get("stock_tags", []):
		var word := ""
		match String(tag):
			"equipment": word = "weapons and armor"
			"scripture": word = "technique manuals"
			"herb": word = "herbs"
			"ore": word = "ore"
			"talisman", "inscription", "formation": word = "talismans and array materials"
			"smithing": word = "smithing materials"
			"demonic": word = "demonic goods"
			"blood_art": word = "blood arts"
			_: word = String(tag).replace("_", " ")
		if not words.has(word):
			words.append(word)
	return words


## WU-260: "No weapons or armor here. The <Merchant> in <Region> (<duration>) sells them." when no merchant in
## `region_id` sells equipment and one within reach does; "" otherwise.
static func gear_elsewhere_line(c: CharacterData, data: GameData, region_id: String, today: int = -1, stock_ids: Array = []) -> String:
	for sid: Variant in stock_ids:  # WU-533: this stock already has gear
		if data.items.get(String(sid), {}).has("equip"):
			return ""
	var sells_gear := func(p: Dictionary) -> bool:
		for item_id: String in data.items:
			if Equipment.slot_of(data, item_id) != "" and Items.merchant_sells(data, data.items[item_id], p.get("stock_tags", []), int(p.get("max_price", 0))):
				return true
		return false
	var pick := func(r: String) -> String:
		for p: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(p.get("type", "")) == "merchant" and not p.has("open_days") and sells_gear.call(p):
				return String(p.get("display_name", "merchant"))
		return ""
	if pick.call(region_id) != "":
		return ""
	var far := nearest_selling(c, data, region_id, pick)
	if far.is_empty():
		# MARKET-005: a market-day stall as the only seller; name its next market day.
		if today < 0:
			return ""
		var stall_pick := func(r: String) -> String:
			for p: Dictionary in data.regions.get(r, {}).get("places", []):
				if String(p.get("type", "")) == "merchant" and p.has("open_days") and sells_gear.call(p):
					return String(p.get("display_name", "merchant"))
			return ""
		var stall := nearest_selling(c, data, region_id, stall_pick)
		if stall.is_empty():
			return ""
		var place := _place_named(data, String(stall["region_id"]), String(stall["result"]))
		return "No weapons or armor here. The %s %s sells them%s." % [stall["result"], _far_where(c, data, region_id, stall), _market_when(place, today)]
	return "No weapons or armor here. The %s %s sells them." % [far["result"], _far_where(c, data, region_id, far)]


## MARKET-005: the place of `region_id` with display name `name`, or {}.
static func _place_named(data: GameData, region_id: String, name: String) -> Dictionary:
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("display_name", "")) == name:
			return p
	return {}


## MARKET-005: ", next market day in 3 days" / ", open today" for a stall `place`; "" for an always-open place.
static func _market_when(place: Dictionary, today: int) -> String:
	if not place.has("open_days") or today < 0:
		return ""
	var ahead := Places.days_until_open(place, today)
	if ahead < 0:
		return ""
	return ", open today" if ahead == 0 else ", next market day in %s" % Calendar.format_duration(ahead)


## WU-253: one "<Merchant>: <goods>" line per merchant place in `region_id`.
static func market_lines(data: GameData, region_id: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("type", "")) == "merchant":
			out.append("%s: %s" % [p.get("display_name", "Merchant"), merchant_goods(p)])
	return out


## GUIDE-071/077: where one of c's injuries can be healed, as a clause ("use your X", "the Y treats it for N
## stones"); the first source found for any injury (dictionary order), naming the injury when c has two or more
## ("treats your <injury>" for a clinic, else a "for your <injury>" suffix).
## "" when no source is known or region_id is empty.
static func heal_source(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	if region_id == "" or not Injuries.has_any(c):
		return ""
	# GUIDE-183/190: a source you can use now beats one you cannot.
	for affordable_only: bool in [true, false]:
		for injury_id: String in c.injuries:
			var entry := _heal_source_entry(c, data, region_id, injury_id, flags)
			var clause := String(entry["text"])
			if clause == "" or (affordable_only and not bool(entry["affordable"])):
				continue
			if c.injuries.size() > 1:
				var injury_name := Injuries.injury_name(data, injury_id)
				if clause.contains(" treats it "):
					clause = clause.replace(" treats it ", " treats your %s " % injury_name)
				else:
					clause += " for your %s" % injury_name
			return clause
	return ""


## INJ-001: what a fresh injury costs, e.g. "Qi Deviation: cultivation x0.5, combat x0.9 for about 6 months.
## The Village Clinic treats it for 80 stones (you have 19)." Multipliers of 1.0 are left out; the heal
## source clause (GUIDE-071/138) follows when there is one. "" for an unknown injury.
static func injury_news(c: CharacterData, data: GameData, injury_id: String, region_id: String, flags: Dictionary = {}) -> String:
	var def: Dictionary = data.injuries.get(injury_id, {})
	if def.is_empty():
		return ""
	var effects: PackedStringArray = []
	for pair: Array in [["cultivation", "cultivation_mult"], ["combat", "combat_mult"]]:
		var mult := float(def.get(pair[1], 1.0))
		if not is_equal_approx(mult, 1.0):
			effects.append("%s x%s" % [pair[0], String.num(mult, 2)])
	var days := int(c.injuries.get(injury_id, def.get("heal_days", 0)))
	var line := Injuries.injury_name(data, injury_id)
	if not effects.is_empty():
		line += ": " + ", ".join(effects)
	line += " for about %s." % Calendar.format_duration(days)
	if region_id != "":
		var clause := _heal_source_for(c, data, region_id, injury_id, flags)
		if clause != "":
			line += " " + clause.substr(0, 1).to_upper() + clause.substr(1) + "."
	return line


## GUIDE-190: the clause text of `_heal_source_entry` (the String every caller wants).
static func _heal_source_for(c: CharacterData, data: GameData, region_id: String, injury_id: String, flags: Dictionary = {}) -> String:
	return String(_heal_source_entry(c, data, region_id, injury_id, flags)["text"])


## GUIDE-190: {text, affordable} for the source of one injury; affordable = usable now (an item held, a
## treasury claim within the balance, a clinic or merchant whose price is within the stones in hand).
static func _heal_source_entry(c: CharacterData, data: GameData, region_id: String, injury_id: String, flags: Dictionary = {}) -> Dictionary:
	var stones := c.item_count("spirit_stone")
	for item_id: String in c.inventory:
		if c.item_count(item_id) > 0 and _heals(data, item_id, injury_id):
			return {"text": "use your %s" % String(data.items[item_id].get("name", item_id)), "affordable": true}
	# GUIDE-161: a member's treasury pays in contribution, not stones, so it beats the clinic.
	var claim := _heal_treasury(c, data, injury_id)
	if not claim.is_empty():
		return {"text": "claim %s from your sect treasury (%d contribution, you have %d)" % [Text.a(String(data.items[claim["item_id"]].get("name", claim["item_id"]))), int(claim["contribution"]), Sects.contribution_balance(c)], "affordable": true}
	var places: Array = data.regions.get(region_id, {}).get("places", [])
	var cost := Medicine.clinic_cost(c, data, injury_id)
	for p: Dictionary in places:
		if String(p.get("type", "")) == "clinic" and cost <= stones:
			return {"text": "%s treats it for %d stones" % [keeper_at(p), cost], "affordable": true}
	for p: Dictionary in places:
		if String(p.get("type", "")) != "merchant" or not seller_open(p, flags):
			continue
		for item_id: String in data.items:
			var item: Dictionary = data.items[item_id]
			if not _heals(data, item_id, injury_id) or not Items.merchant_sells(data, item, p.get("stock_tags", []), int(p.get("max_price", 0))):
				continue
			var heal_price := _place_price(c, data, region_id, item_id, p, _season_in(flags))
			if heal_price <= stones:
				return {"text": "the %s sells %s for %d stones" % [p.get("display_name", "merchant"), item.get("name", item_id), heal_price], "affordable": true}
	var far := nearest_selling(c, data, region_id, func(r: String) -> String:
		if cost > stones:
			return ""
		for q: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(q.get("type", "")) == "clinic":
				return String(q.get("display_name", "clinic"))
		return "")
	if not far.is_empty() and int(far["days"]) > 0:
		return {"text": "the %s %s treats it for %d stones" % [far["result"], _far_where(c, data, region_id, far), cost], "affordable": true}
	for p: Dictionary in places:
		if String(p.get("type", "")) == "clinic" and cost > stones:
			var line := "%s treats it for %d stones (you have %d)" % [keeper_at(p), cost, stones]
			# GUIDE-149: say when selling loot would cover the gap.
			return {"text": line + _sell_gap_clause(c, data, region_id, flags, cost), "affordable": false}
	# GUIDE-183: no clinic here and the nearest one costs more than the stones in hand: still name it.
	var far_any := nearest_selling(c, data, region_id, func(r: String) -> String:
		for q: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(q.get("type", "")) == "clinic":
				return String(q.get("display_name", "clinic"))
		return "")
	if not far_any.is_empty() and int(far_any["days"]) > 0:
		var far_line := "the %s %s treats it for %d stones (you have %d)" % [far_any["result"], _far_where(c, data, region_id, far_any), cost, stones]
		return {"text": far_line + _sell_gap_clause(c, data, region_id, flags, cost), "affordable": false}
	return {"text": _heal_stall_clause(c, data, region_id, injury_id, flags), "affordable": false}


const CURE_EARN_MIN_DAYS := 60  ## SIM-103: an injury with this many days or fewer left is just rested off.

## SIM-103: "Earn 245 stones for the clinic: fish at Village Pond Jetty, about 2 a day (~120 days)." when a
## cultivation-slowing injury (x0.5 or worse) has over CURE_EARN_MIN_DAYS left, the clinic price exceeds the purse
## and earning the gap beats resting (days under half the days left). "" otherwise.
static func cure_earning_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}) -> String:
	if today < 0 or region_id == "":
		return ""
	var stones := c.item_count("spirit_stone")
	var pick := ""
	var gap := 0
	var left := 0
	for injury_id: String in c.injuries:
		var def: Dictionary = data.injuries.get(injury_id, {})
		var days := int(c.injuries[injury_id])
		if def.is_empty() or float(def.get("cultivation_mult", 1.0)) > 0.5 or days <= CURE_EARN_MIN_DAYS:
			continue
		var cost := Medicine.clinic_cost(c, data, injury_id)
		if cost > stones and days > left:
			pick = injury_id
			gap = cost - stones
			left = days
	if pick == "":
		return ""
	var rows := Earnings.earning_options(c, data, flags, region_id, today)
	var row: Dictionary = {}
	for r: Dictionary in rows:
		if not String(r["kind"]) in ["job", "mission", "bounty"] and float(r["per_day"]) > 0.0:
			row = r
			break
	if row.is_empty():
		var far := Earnings.far_row(c, data, flags, region_id, today)
		if far.is_empty() or float(far.get("per_day", 0.0)) <= 0.0:
			return ""
		row = far
	var days_needed := ceili(float(gap) / float(row["per_day"]))
	if days_needed * 2 > left:
		return ""
	var line: String = Earnings.lines([row] as Array[Dictionary], data)[0]
	return "Earn %d stones for the clinic: %s (~%d days)" % [gap, line.trim_suffix("."), days_needed]


## MARKET-006: a market-day stall (here or on a nearby route) as the only seller of a cure: "the <stall> in <region>
## sells <item> for N stones, next market day in N days" (", open today" on its day); "" without a known day.
static func _heal_stall_clause(c: CharacterData, data: GameData, region_id: String, injury_id: String, flags: Dictionary) -> String:
	var today := int(flags.get("_today", -1))
	if today < 0:
		return ""
	var stones := c.item_count("spirit_stone")
	var pick := func(r: String) -> String:
		for p: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(p.get("type", "")) != "merchant" or not p.has("open_days"):
				continue
			for item_id: String in data.items:
				if _heals(data, item_id, injury_id) and Items.merchant_sells(data, data.items[item_id], p.get("stock_tags", []), int(p.get("max_price", 0))) and _place_price(c, data, r, item_id, p, _season_in(flags)) <= stones:
					return "%s|%s" % [p.get("display_name", "market stall"), item_id]
		return ""
	var far := nearest_selling(c, data, region_id, pick)
	if far.is_empty():
		return ""
	var parts := String(far["result"]).split("|")
	var place := _place_named(data, String(far["region_id"]), parts[0])
	var price := _place_price(c, data, String(far["region_id"]), parts[1], place, _season_in(flags))
	var where := "here" if int(far["days"]) == 0 else _far_where(c, data, region_id, far)
	return "the %s %s sells %s for %d stones%s" % [parts[0], where, data.items[parts[1]].get("name", parts[1]), price, _market_when(place, today)]


## GUIDE-187: " Heal first: <Region> has no healer." when `c` is injured and `region_id` has neither a clinic
## nor a merchant selling a cure for any of the injuries, else "".
static func _no_healer_warning(c: CharacterData, data: GameData, region_id: String) -> String:
	if not Injuries.has_any(c):
		return ""
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		var type := String(p.get("type", ""))
		if type == "clinic":
			return ""
		if type != "merchant" or p.has("open_days"):
			continue
		for injury_id: String in c.injuries:
			for item_id: String in data.items:
				if _heals(data, item_id, injury_id) and Items.merchant_sells(data, data.items[item_id], p.get("stock_tags", []), int(p.get("max_price", 0))):
					return ""
	return " Heal first: %s has no healer." % Exploration.region_name(data, region_id)


## GUIDE-149: "; sell your <goods> to the <merchant> (about N stones) first" when selling loot would cover the gap to `cost`, else "".
static func _sell_gap_clause(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, cost: int) -> String:
	var offer := sell_offer(c, data, region_id, flags)
	if not offer.is_empty() and c.item_count("spirit_stone") + int(offer["total"]) >= cost:
		return "; sell your %s to the %s (about %d stones) first" % [offer["goods"], offer["merchant"], offer["total"]]
	return ""


## GUIDE-161: the cheapest sect-treasury entry that heals `injury_id` and `c` can claim now ({} if none).
static func _heal_treasury(c: CharacterData, data: GameData, injury_id: String) -> Dictionary:
	var best := {}
	# GUIDE-165: while the breakthrough pill is still to claim, a heal must leave its price in the balance.
	var pill := sect_pill_entry(c, data) if sect_pill_claim(c, data) != "" else {}
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		if not _heals(data, item_id, injury_id) or Sects.check_purchase(c, data, item_id) != "":
			continue
		if not pill.is_empty() and Sects.contribution_balance(c) - int(entry["contribution"]) < int(pill["cost"]):
			continue
		if best.is_empty() or int(entry["contribution"]) < int(best["contribution"]):
			best = entry
	return best


static func _heals(data: GameData, item_id: String, injury_id: String) -> bool:
	var heals := String(data.items.get(item_id, {}).get("effects", {}).get("heal_injury", ""))
	return heals != "" and (heals == "all" or heals == injury_id)


## Shared by the Mortal and idle-crafter hints: the region's best qi spot (or a generic one), the qi still
## needed for the next stage, and the daily rate there.
static func _meditation_spot(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> Dictionary:
	var out := {"spot": "a meditation spot", "density": 1.0, "rate": 0.0, "needed": 0.0}
	if region_id == "":
		return out
	var best := best_qi_in_region(c, data, region_id, flags)
	if String(best["name"]) != "":
		out["spot"] = String(best["name"])
	out["density"] = float(best["density"])
	out["needed"] = maxf(Cultivation.qi_required(c, data) - c.qi, 0.0)
	out["rate"] = Cultivation.qi_per_day(c, data, float(best["density"]))
	return out


## GUIDE-294: "Congratulate <name> on <realm> (<N> days left)" for the friend in `region_id` with the fewest days left.
static func congratulate_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, today: int) -> String:
	if region_id == "" or today < 0:
		return ""
	for row: Dictionary in FolkNews.journal_rows(c, data, people, today):  # sorted, fewest days left first
		if String(row["region"]) != region_id or not FolkNews.can_congratulate(c, data, String(row["npc_id"]), today):
			continue
		var entry: Dictionary = c.friend_news[String(row["npc_id"])]
		var realm := String(entry.get("realm", ""))
		if realm == "":
			realm = "Qi Refining"
		return "Congratulate %s on %s (%d days left)" % [row["name"], realm, int(row["days_left"])]
	return ""


## FOLK-059: "Write to <name>: congratulations on <realm> (N days left)" for a friend elsewhere whose news ends within
## 10 days, unless the home call would already name them. "" otherwise. Pure.
static func congratulate_letter_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, today: int) -> String:
	if c == null or region_id == "" or today < 0:
		return ""
	var cfg: Dictionary = data.family.get("home_call", {})
	for row: Dictionary in FolkNews.letter_rows(c, data, people, region_id, today):
		var left := int(row["days_left"])
		if left > 10 or not FolkNews.can_congratulate(c, data, String(row["npc_id"]), today):
			continue
		if region_id != SeasonTasks.REGION and String(row["region"]) == SeasonTasks.REGION:
			var days := route_days(c, data, region_id, SeasonTasks.REGION)
			if days >= 1 and days <= int(cfg.get("max_route_days", 12)) and left >= days + 2:
				continue  # the home call names this friend
		var realm := String(c.friend_news[String(row["npc_id"])].get("realm", ""))
		return "Write to %s: congratulations on %s (%d days left)" % [row["name"], realm if realm != "" else "Qi Refining", left]
	return ""


## GUIDE-299: "Home to Qingshi (5 days): congratulate Xiao Ling on Qi Refining; 1 spring task left (14 days)" when the
## player is away from Qingshi (within family.json home_call.max_route_days) and home has news: a friend's fresh news
## with time to spare, an open catch/gather season task late in the season, or an open visit invite. "" otherwise. Pure.
static func home_call_hint(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, precomputed: Dictionary = {}) -> String:
	if c == null or region_id == "" or region_id == SeasonTasks.REGION or today < 0:
		return ""
	var cfg: Dictionary = data.family.get("home_call", {})
	var days := route_days(c, data, region_id, SeasonTasks.REGION)
	if days < 1 or days > int(cfg.get("max_route_days", 12)):
		return ""
	var reasons := PackedStringArray()
	for row: Dictionary in FolkNews.journal_rows(c, data, people, today):
		if String(row["region"]) != SeasonTasks.REGION or int(row["days_left"]) < days + 2 or not FolkNews.can_congratulate(c, data, String(row["npc_id"]), today):
			continue
		var realm := String(c.friend_news[String(row["npc_id"])].get("realm", ""))
		reasons.append("congratulate %s on %s" % [row["name"], realm if realm != "" else "Qi Refining"])
		break
	var left := Calendar.days_left_in_season(today)
	# GUIDE-318: with no task done this year, the season reason shows whenever the season outlasts the road by 2 days.
	# GUIDE-320: and only once per season (home_visited_this_season).
	var in_window: bool = left <= int(cfg.get("season_days_left", 21)) and left >= days + 2  # GUIDE-344: the season must outlast the road
	var visited := home_visited_this_season(flags, today)
	var first_year_call := no_season_task_this_year(c, data, today) and left >= days + 2 and not visited
	# SIM-244: the far first-year season call waits until the season is nearly over, Qingshi is close, or nothing else is to do here.
	var season_call_ok := left <= SEASON_CALL_DAYS or days <= SEASON_CALL_NEAR_DAYS or not has_in_region_step(c, data, people, flags, region_id, today, precomputed)
	if (in_window and not visited) or (first_year_call and season_call_ok):
		var open := 0
		var first_text := ""
		var progress: Dictionary = c.season_tasks.get("progress", {}) if String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today) else {}
		for t: Dictionary in SeasonTasks.tasks_for(data, today):
			if ["catch", "gather"].has(String(t["kind"])) and int(progress.get(String(t["id"]), 0)) < int(t["count"]):
				# GUIDE-336: a task done in another region is no reason to go home.
				var task_region := SeasonTasks.where_region(t, c, data, today)
				if task_region != "" and task_region != SeasonTasks.REGION:
					continue
				open += 1
				if first_text == "":
					first_text = String(t.get("text", "")).trim_suffix(".")
		if open > 0 and first_year_call and season_call_ok and first_text != "":
			# GUIDE-344: the item must survive the card's 84-char cut (HINT_MAX_CHARS), which cuts at ": ".
			var label := "%s task: " % SeasonTasks.season_name(today).capitalize()
			var budget := HOME_LINE_MAX - ("Home to Qingshi (%dd): " % days).length() - label.length()
			reasons.append(label + cut_at_word(home_task_item(first_text), maxi(budget, SEASON_TEXT_MIN)))
		elif open > 0 and left <= int(cfg.get("season_days_left", 21)) and left >= days + 2:
			reasons.append("%d %s task%s left (%d days)" % [open, SeasonTasks.season_name(today), "" if open == 1 else "s", left])
		elif in_window:
			# GUIDE-302: only a fair-odds hunt task is left (GUIDE-320: inside the 21-day window only).
			var rating := open_hunt_rating(c, data, today)
			# GUIDE-344: a hunt is only a reason to go home when the foe is met in Qingshi (season_task_hint names the rest).
			if not rating.is_empty() and float(rating["chance"]) >= HUNT_TASK_MIN_CHANCE and SeasonTasks.where_region(rating["task"], c, data, today) == SeasonTasks.REGION:
				var hunt_task: Dictionary = rating["task"]
				reasons.append("hunt %d %s (%s)" % [int(hunt_task["count"]) - int(rating["done"]), String(rating["enemy"].get("name", "")), Combat.label_for_chance(float(rating["chance"]))])
	if reasons.size() < 2:
		var ids: Array = flags.keys()
		ids.sort()
		for key: String in ids:
			if not key.begins_with("letter_visit_") or not bool(flags[key]):
				continue
			if key.begins_with("letter_visit_day_"):
				continue
			var npc_id := key.substr("letter_visit_".length())
			if not Letters.visit_fresh(npc_id, data, flags, today):  # SIM-300
				continue
			var npc: CharacterData = people.get(npc_id)
			if npc != null and npc.alive and Npcs.region_of(npc, data) == SeasonTasks.REGION:
				reasons.append("%s invited you to visit" % npc.name)
				break
	if reasons.is_empty():
		return ""
	return "Home to Qingshi (%dd): %s" % [days, "; ".join(reasons.slice(0, 2))]


## SIM-251: the far 'Season task for Qingshi' bullet obeys SIM-244's gate: in a first year with no season task done it shows
## only in the season's last SEASON_CALL_DAYS days, when Qingshi is within SEASON_CALL_NEAR_DAYS, or with nothing else to do here.
static func far_season_call_ok(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, precomputed: Dictionary = {}) -> bool:
	if region_id == "" or region_id == SeasonTasks.REGION or not no_season_task_this_year(c, data, today):
		return true
	var days := route_days(c, data, region_id, SeasonTasks.REGION)
	return Calendar.days_left_in_season(today) <= SEASON_CALL_DAYS or (days >= 1 and days <= SEASON_CALL_NEAR_DAYS) or not has_in_region_step(c, data, people, flags, region_id, today, precomputed)


## SIM-244: true when the player has something to do in `region_id` besides the far season call: an Easy/Fair fight, a
## teacher or fighting-style line, a sect work line, a friend invite, an earning (odd jobs) line or a herb to gather.
## Stops at the first hit.
static func has_in_region_step(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, precomputed: Dictionary = {}) -> bool:
	if not fair_fights(c, data, flags, today, region_id, people, {}).is_empty():
		return true
	if _step_line(precomputed, "fighting", func() -> String: return fighting_hint(c, data, region_id, people, {}, flags, today)) != "":
		return true
	if _step_line(precomputed, "teacher", func() -> String: return next_teacher_hint(c, people, data, region_id, {}, today, flags)) != "":
		return true
	if _step_line(precomputed, "sect_work", func() -> String: return sect_work_hint(c, data, flags, region_id, today, people, {})) != "":
		return true
	if _step_line(precomputed, "invite", func() -> String: return friend_invite_hint(c, data, people, {}, flags, region_id, today)) != "":
		return true
	if _step_line(precomputed, "herb", func() -> String: return herb_here_hint(c, data, region_id, today)) != "":
		return true
	return _step_line(precomputed, "odd_jobs", func() -> String: return _odd_jobs_hint(c, data, region_id, flags, today)) != ""


## SIM-270: one hint line of the in-region check, read from `memo` when `hints()` already computed it (keys: fighting,
## teacher, sect_work, invite = built with an empty favor; herb, odd_jobs = favor-free), else computed and stored.
static func _step_line(memo: Dictionary, key: String, build: Callable) -> String:
	if memo.has(key):
		return String(memo[key])
	var line := String(build.call())
	memo[key] = line
	return line


## GUIDE-347: a season task sentence cut down to its item for the home line: "Land a Peach-Blossom Bream at Village
## Pond Jetty" -> "Peach-Blossom Bream" (leading verb + article and a trailing " at/from/in <place>" go; counts stay:
## "Gather 3 Spirit Herbs" is unchanged). Never empty.
static func home_task_item(text: String) -> String:
	var t := text.trim_suffix(".")
	var lead := RegEx.create_from_string("^[A-Z][a-z]+ (?:an?|the) ")
	var m := lead.search(t)
	if m != null:
		t = t.substr(m.get_end())
	var tail := RegEx.create_from_string(" (?:at|from|in) [A-Z].*$")
	var m2 := tail.search(t)
	if m2 != null and m2.get_start() >= SEASON_TEXT_MIN:
		t = t.left(m2.get_start())
	return t if t != "" else text


const HUNT_TASK_MIN_CHANCE := 0.4
const SEASON_CALL_DAYS := 20  ## SIM-244: the far first-year season call shows only in the last 20 days of the season
const SEASON_CALL_NEAR_DAYS := 3  ## SIM-244: ... or when Qingshi is at most this many travel days away
const HOME_LINE_MAX := 84  ## GUIDE-344: the card cuts a hint past this (HUD.HINT_MAX_CHARS).
const HOME_STAY_DAYS := 21


## GUIDE-320: true when the player already arrived in Qingshi this season (world flag home_call_season). Pure.
static func home_visited_this_season(flags: Dictionary, today: int) -> bool:
	return today >= 0 and String(flags.get("home_call_season", "")) == SeasonTasks.season_key(today)


## GUIDE-320: true in Qingshi during the first 21 days after arriving from another region.
static func home_stay_active(flags: Dictionary, region_id: String, today: int) -> bool:
	if region_id != SeasonTasks.REGION or not flags.has("home_call_arrived"):
		return false
	var since := today - int(flags["home_call_arrived"])
	return since >= 0 and since <= HOME_STAY_DAYS

## GUIDE-302: the first open hunt season task with its foe and the player's odds: {task, enemy, chance, done}, or {}
## when none is open or its foe is unknown. Read-only; shared by season_task_hint and home_call_hint.
static func open_hunt_rating(c: CharacterData, data: GameData, today: int) -> Dictionary:
	var progress: Dictionary = c.season_tasks.get("progress", {}) if String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today) else {}
	for t: Dictionary in SeasonTasks.tasks_for(data, today):
		var done := int(progress.get(String(t["id"]), 0))
		if String(t["kind"]) != "hunt" or done >= int(t["count"]):
			continue
		var enemy: Dictionary = data.enemies.get(String(t.get("target", "")), {})
		if enemy.is_empty():
			return {}
		return {"task": t, "enemy": enemy, "chance": Combat.win_chance(c, data, enemy), "done": done}
	return {}


## GUIDE-313: true when no season task is finished yet in the year of `today` (a completed set earlier this year, or
## a task of the current season at its count). Read-only.
static func no_season_task_this_year(c: CharacterData, data: GameData, today: int) -> bool:
	if c == null or today < 0:
		return false
	var year := str(Calendar.year_of(today)) + "-"
	for key: String in c.seasons_completed:
		if key.begins_with(year):
			return false
	if String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today):
		var prog: Dictionary = c.season_tasks.get("progress", {})
		for t: Dictionary in SeasonTasks.tasks_for(data, today):
			if int(prog.get(String(t["id"]), 0)) >= int(t["count"]):
				return false
	return true


## GUIDE-296: "Season task: <text> at <place> (0/1)" for the first open catch/gather task of the season that a place in
## Qingshi itself serves in season (nothing to carry, no fight to rate). "" elsewhere or when none is open. Pure.
## GUIDE-300: once no catch/gather task is open, an open hunt task shows with the fight's odds ("Season task: hunt 2
## boars in Misty Forest, Even (75 in 100) (0/2)") when they are >= 40 in 100, else "(too strong for now: Deadly)".
## Within 21 days of the season's end the line adds ", N days left in <season>".
static func season_task_hint(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	var line := _season_task_hint_base(c, data, region_id, today)
	if line == "":
		return ""
	var suffix := season_reward_suffix(c, data, today)
	if suffix == "" or line.length() + suffix.length() <= SEASON_LINE_MAX:
		return line + suffix
	# GUIDE-334: shorten the task text first (word boundary, "..."), so the payout and the (n/m) progress still show.
	var cut := line.length() + suffix.length() - SEASON_LINE_MAX
	var short := _season_task_hint_base(c, data, region_id, today, cut)
	return short + suffix if short.length() + suffix.length() <= SEASON_LINE_MAX else line


## GUIDE-342: `text` shortened by about `cut` characters with `cut_at_word` ("…"). Unchanged when `cut` <= 0 or the
## result would be under SEASON_TEXT_MIN characters.
static func _fit_item(text: String, cut: int) -> String:
	var limit := text.length() - cut
	if cut <= 0 or limit < SEASON_TEXT_MIN:
		return text
	var out := cut_at_word(text, limit)
	# GUIDE-343: never a lone verb + "…": keep the whole item when the cut would eat the noun.
	if not out.trim_suffix("…").contains(" "):
		return text
	return out


## GUIDE-343: a season task sentence shortened for a line that also names its place: "Land a Lotus Bass from the forest pond."
## with where "at Misty Pond Jetty in Misty Forest" -> "Land a Lotus Bass at Misty Pond Jetty" (the trailing " from the <words>"
## clause only repeats the place; " in <here_region_name>" is dropped when the player stands there). A parenthesised or empty
## `where` keeps the text. No trailing period. Pure.
static func season_task_short(text: String, where: String, here_region_name: String = "") -> String:
	var t := text.trim_suffix(".")
	if where == "":
		return t
	if where.begins_with("("):
		return "%s %s" % [t, where]
	var rx := RegEx.create_from_string(" (from|at|in) the [a-z' -]+$")
	var m := rx.search(t)
	if m != null and t.length() - m.get_string().length() >= SEASON_TEXT_MIN:
		t = t.left(m.get_start())
	var w := where
	if here_region_name != "" and w.ends_with(" in " + here_region_name):
		w = w.left(w.length() - here_region_name.length() - 4)
	return "%s %s" % [t, w]


## GUIDE-342: " (n/count)" only when the task itself needs more than one; a one-step task shows the set count instead.
static func _task_count(n: int, count: int) -> String:
	return "" if count <= 1 else " (%d/%d)" % [n, count]


## GUIDE-342: "at Misty Pond Jetty in Misty Forest" as "at Misty Pond Jetty (Misty Forest)" when the line must be cut,
## so the place overflowing does not eat the item.
static func _compact_where(where: String, cut: int) -> String:
	if cut <= 0 or not where.contains(" in "):
		return where
	var i := where.rfind(" in ")
	return "%s (%s)" % [where.left(i), where.substr(i + 4)]


const SEASON_TEXT_MIN := 12  ## GUIDE-334


const SEASON_LINE_MAX := 150  ## GUIDE-331: longest season line (with reward suffix) the HUD shows without wrapping.
const SEASON_SUFFIX_MAX := 30  ## GUIDE-331


## GUIDE-331: " (set pays 120 stones + Osmanthus Wine)" shortened to <= 30 chars (stones + item, else item, else stones).
## "" unless the season's set is open with 1 task left or <= 20 days left in the season. Pure.
static func season_reward_suffix(c: CharacterData, data: GameData, today: int) -> String:
	if c == null or today < 0:
		return ""
	# Read-only (SeasonTasks.list would reset a stale season record on the character).
	var tasks := SeasonTasks.tasks_for(data, today)
	if tasks.is_empty():
		return ""
	var progress: Dictionary = c.season_tasks.get("progress", {}) if String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today) else {}
	var open := 0
	for t: Dictionary in tasks:
		if int(progress.get(String(t["id"]), 0)) < int(t["count"]):
			open += 1
	if open == 0 or (open > 1 and Calendar.days_left_in_season(today) > 20):
		return ""
	var r: Dictionary = SeasonTasks.def(data, today).get("payout", {})
	var stones := "%d stones" % int(r.get("stones", 0)) if int(r.get("stones", 0)) > 0 else ""
	var item := String(data.items.get(String(r.get("item", "")), {}).get("name", "")) if r.has("item") else ""
	var options: Array[String] = []
	if stones != "" and item != "":
		options.append("%s + %s" % [stones, item])
	for o: String in [item, stones]:
		if o != "":
			options.append(o)
	for o: String in options:
		var text := " (set pays %s)" % o
		if text.length() <= SEASON_SUFFIX_MAX:
			return text
	return ""


static func _season_task_hint_base(c: CharacterData, data: GameData, region_id: String, today: int, cut: int = 0) -> String:
	if region_id != SeasonTasks.REGION or today < 0 or c == null:
		return ""
	var left := Calendar.days_left_in_season(today)
	var tail := "" if left > 21 else ", %d day%s left in %s" % [left, "" if left == 1 else "s", Calendar.season_of(today).to_lower()]
	# Read-only (SeasonTasks.list would reset a stale season record on the character).
	var progress: Dictionary = c.season_tasks.get("progress", {}) if String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today) else {}
	var hunt: Dictionary = {}
	var far_line := ""
	var far_rank := 1000000
	var nearest := SeasonTasks.regions_nearest(data)
	for t: Dictionary in SeasonTasks.tasks_for(data, today):
		var n := int(progress.get(String(t["id"]), 0))
		if n >= int(t["count"]):
			continue
		if String(t["kind"]) == "hunt" and hunt.is_empty():
			hunt = t
		if not ["catch", "gather"].has(String(t["kind"])):
			continue
		var where := SeasonTasks.where(t, c, data, today)
		if where.begins_with("at ") and not where.contains(" in "):
			return "Season task: %s%s%s" % [_fit_item(season_task_short(String(t["text"]), where), cut), _task_count(n, int(t["count"])), tail]
		# GUIDE-313: no local place serves it: remember the one fewest road days away (ties keep the list order).
		var rank := _region_rank_in(where, data, nearest)
		if rank >= 0 and rank < far_rank:
			far_rank = rank
			var shown_where := _compact_where(where, cut)
			var days := SeasonTasks.road_days(data, nearest[rank])  # GUIDE-352: the road is part of the line
			if days > 0:
				shown_where = (shown_where.trim_suffix(")") + ", %dd)" % days) if shown_where.ends_with(")") else "%s (%dd)" % [shown_where, days]
			var item_cut := 0 if cut <= 0 else maxi(0, cut - (where.length() - shown_where.length()))
			var item_only := season_task_short(String(t["text"]), where).trim_suffix(" " + where)
			far_line = "Season task: %s %s%s%s" % [_fit_item(item_only, item_cut), shown_where, _task_count(n, int(t["count"])), tail]
	if far_line != "":
		return far_line
	if SeasonTasks.has_open(c, data, today, "catch") or SeasonTasks.has_open(c, data, today, "gather"):
		return ""
	if hunt.is_empty():
		return _season_other_hint(c, data, today, progress, tail)
	var rating := open_hunt_rating(c, data, today)
	if rating.is_empty():
		return ""
	var chance := float(rating["chance"])
	var text := _fit_item(String(hunt["text"]).trim_suffix("."), cut)
	var done := int(progress.get(String(hunt["id"]), 0))
	if chance < HUNT_TASK_MIN_CHANCE:
		return "Season task: %s (too strong for now: %s)%s%s" % [text, Combat.label_for_chance(chance), _task_count(done, int(hunt["count"])), tail]
	var where := SeasonTasks.where(hunt, c, data, today)
	var place := "" if where == "" else " " + where
	return "Season task: %s%s, %s (%d in 100)%s%s" % [text, place, Combat.odds_word(chance), roundi(chance * 100.0), _task_count(done, int(hunt["count"])), tail]


## WU-681: "Season task (0/3 this winter): Land an Ice Perch at ..." from "Season task: Land an Ice Perch at ...". Other
## lines, or a season with no tasks, come back unchanged. Pure.
static func tag_season_line(line: String, c: CharacterData, data: GameData, today: int) -> String:
	if not line.begins_with("Season task: ") or c == null:
		return line
	var tasks := SeasonTasks.list(c, data, today)
	if tasks.is_empty():
		return line
	var done := 0
	for t: Dictionary in tasks:
		if bool(t["done"]):
			done += 1
	# GUIDE-342: one count per line: a task needing several steps carries its own (n/m); the set count goes.
	var own := RegEx.create_from_string("\\(\\d+/(\\d+)\\)")
	for m in own.search_all(line):
		if int(m.get_string(1)) > 1:
			return line
	return "Season task (%d/%d this %s): %s" % [done, tasks.size(), Calendar.season_of(today).to_lower(), line.trim_prefix("Season task: ")]


## GUIDE-313: index in `nearest` (regions by road days from Qingshi) of the region a `where` text names ("at X in Misty
## Forest", "by the paths of Misty Forest"), -1 when it names none.
static func _region_rank_in(where: String, data: GameData, nearest: Array[String]) -> int:
	for i in nearest.size():
		var rname := String(data.regions[nearest[i]].get("name", ""))
		if rname != "" and (where.ends_with(" in " + rname) or where.ends_with("paths of " + rname)):
			return i
	return -1


## GUIDE-308: away from Qingshi, "Season task for Qingshi: Catch a summer bass at the Cloud Pond (0/1)" for the first open
## catch/gather season task that a place in this region serves in season. "" in Qingshi, with no such place, or when done. Pure.
static func season_task_away_hint(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	if region_id == "" or region_id == SeasonTasks.REGION or today < 0 or c == null:
		return ""
	var left := Calendar.days_left_in_season(today)
	var tail := "" if left > 21 else ", %d day%s left in %s" % [left, "" if left == 1 else "s", Calendar.season_of(today).to_lower()]
	var progress: Dictionary = c.season_tasks.get("progress", {}) if String(c.season_tasks.get("season_key", "")) == SeasonTasks.season_key(today) else {}
	var season := Calendar.season_of(today).to_lower()
	var places: Array = data.regions.get(region_id, {}).get("places", [])
	for t: Dictionary in SeasonTasks.tasks_for(data, today):
		var kind := String(t.get("kind", ""))
		var n := int(progress.get(String(t["id"]), 0))
		if n >= int(t["count"]) or not ["catch", "gather"].has(kind):
			continue
		var table_key := "catch_table" if kind == "catch" else "gather_table"
		for pl: Dictionary in places:
			for e: Dictionary in pl.get(table_key, []):
				if String(e.get("item", "")) == String(t.get("target", "")) and Exploration.in_season(e, season):
					return "Season task for Qingshi: %s at the %s (%d/%d)%s" % [String(t["text"]).trim_suffix("."), pl["display_name"], n, int(t["count"]), tail]
	return _season_task_trip_hint(c, data, region_id, today, progress, left, tail)


## GUIDE-345: a sect member standing in their sect hall's region, with 20+ days of the season left and Qingshi within
## family.json home_call.max_route_days, lifts the season-task line above friend and outing lines. Pure.
static func _hall_season_lead(c: CharacterData, data: GameData, region_id: String, today: int) -> bool:
	if c.is_rogue() or region_id == "" or region_id == SeasonTasks.REGION:
		return false
	if Sects.home_region(data, String(c.sect.get("id", ""))) != region_id or Calendar.days_left_in_season(today) < 20:
		return false
	var cfg: Dictionary = data.family.get("home_call", {})
	var days := route_days(c, data, region_id, SeasonTasks.REGION)
	return days >= 1 and days <= int(cfg.get("max_route_days", 12))


## SEASON-028: no place here serves an open season task, but Qingshi does and the trip fits the season
## ("Season task for Qingshi: Land an Ice Perch at the Village Pond Jetty (4 days' travel) (0/1)"), or an open contest's
## festival is on in Qingshi or opens within the road days + 7 ("... Join the Lantern Festival contest, month 10 (6 days' travel)"). Pure.
static func _season_task_trip_hint(c: CharacterData, data: GameData, region_id: String, today: int, progress: Dictionary, left: int, tail: String) -> String:
	var days := route_days(c, data, region_id, SeasonTasks.REGION)
	if days < 1 or days + 2 > left:
		return ""
	for t: Dictionary in SeasonTasks.tasks_for(data, today):
		var kind := String(t.get("kind", ""))
		var n := int(progress.get(String(t["id"]), 0))
		if n >= int(t["count"]):
			continue
		var text := String(t["text"]).trim_suffix(".")
		if ["catch", "gather"].has(kind):
			var where := SeasonTasks.where(t, c, data, today)
			if where.begins_with("at ") and not where.contains(" in "):
				return "Season task for Qingshi: %s at the %s (%d days' travel) (%d/%d)%s" % [text, where.trim_prefix("at "), days, n, int(t["count"]), tail]
		elif kind == "contest":
			var ev: Dictionary = data.world_events.get(String(t.get("target", "")), {})
			var months: Array = ev.get("months", [])
			if months.is_empty() or not (ev.get("regions", []) as Array).has(SeasonTasks.REGION):
				continue
			var into := (today % Calendar.DAYS_PER_YEAR) - (int(months[0]) - 1) * Calendar.DAYS_PER_MONTH
			var until := -into  # days to the festival's first day (negative: it is on)
			if until < 0:
				if -until >= int(ev.get("min_days", 7)) - days:
					continue  # over before you could arrive
				until = 0
			if until <= days + 7:
				return "Season task for Qingshi: %s, month %d (%d days' travel) (%d/%d)%s" % [text, int(months[0]), days, n, int(t["count"]), tail]
	return ""


## SIM-047: the first open contest or sell_wanted season task with where it is served ("Season task: Join the Qingming
## Festival contest at the Qingming Festival in Qingshi Village, month 3 (0/1)"), "" when neither is open or nowhere serves it.
static func _season_other_hint(c: CharacterData, data: GameData, today: int, progress: Dictionary, tail: String) -> String:
	for t: Dictionary in SeasonTasks.tasks_for(data, today):
		var n := int(progress.get(String(t["id"]), 0))
		if n >= int(t["count"]) or not ["contest", "sell_wanted"].has(String(t["kind"])):
			continue
		var where := SeasonTasks.where(t, c, data, today)
		if where == "":
			continue
		return "Season task: %s %s (%d/%d)%s" % [String(t["text"]).trim_suffix("."), where, n, int(t["count"]), tail]
	return ""


## GUIDE-294: "Meditate beside <name> at <spot>: +N% qi for D days" when a friend here can sit with you.
static func friend_meditation_hint(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, flags: Dictionary, region_id: String, today: int) -> String:
	if region_id == "" or today < 0:
		return ""
	var spot := _meditation_spot(c, data, region_id, flags)
	if best_qi_in_region(c, data, region_id, flags)["name"] == "":
		return ""
	var ids := Folk.meditation_friends(c, data, people, favor, flags, region_id, today)
	if ids.is_empty():
		return ""
	var rules := Folk.meditation_rules(data)
	return "Meditate beside %s at %s: +%d%% qi for %d days" % [people[ids[0]].name, spot["spot"], roundi((float(rules.get("qi_mult", 1.1)) - 1.0) * 100.0), int(rules.get("days", 7))]


## SIM-314: "Cultivate with <spouse> at <spot>: +N% qi for a month" when a living spouse can share your cultivation
## (Family.check_dual_cultivation) and you are not at a bottleneck. Names the spouse's region when it is not yours.
static func dual_cultivation_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String) -> String:
	if region_id == "" or c.spouses.is_empty():
		return ""
	for sid: String in Family.living_spouses(c, people):
		var spouse: CharacterData = people.get(sid)
		if spouse == null or Family.check_dual_cultivation(c, spouse, data) != "":
			continue
		var home := Npcs.region_of(spouse, data)
		if home == "":
			continue
		var best := best_qi_in_region(c, data, home, {})
		var spot := String(best["name"]) if String(best["name"]) != "" else "a meditation spot"
		var where := ""
		if home != region_id:
			var days := route_days(c, data, region_id, home)  # SIM-337: say how far the spouse waits
			where = " in %s%s" % [Exploration.region_name(data, home), " (%d days)" % days if days > 0 else ""]
		var line := "Cultivate with %s at %s%s: +%d%% qi for a month" % [spouse.name, spot, where, roundi((Family.dual_multiplier(c, spouse, data) - 1.0) * 100.0)]
		if _can_try_for_child(c, spouse, data):
			line += "; you could also try for a child"  # SIM-323: one family line, not two competing for the card
		return line
	return ""


## SIM-323: childless, not pregnant, and this spouse can conceive.
static func _can_try_for_child(c: CharacterData, spouse: CharacterData, data: GameData) -> bool:
	return c.children.is_empty() and not Children.is_pregnant(c) and Children.check_conception(c, spouse, data) == ""


## GUIDE-229: true when an earlier hint already sends the player to earn stones.
static func _has_work_hint(out: PackedStringArray) -> bool:
	for line in out:
		if line.begins_with("Short of stones?") or line.begins_with("Short on stones:"):
			return true
	return false


const EMPTY_PURSE_FLOOR := 15
const ROGUE_EARN_STONES := 20  ## SIM-363: a rogue holding fewer stones than this is told how to earn them.


## SIM-363: a sect-less player under ROGUE_EARN_STONES is told the best way to earn here, chores included (empty_purse_hint
## stays silent when a free chore pays best, and the headman's line sat below the card, so a hints rogue held ~5 stones for 90 days).
## "Headman Zhou has work today: ..." when the best row is his errand and one is open, else "Short on stones: <verb> at <place>,
## about N a day." (gathering, fishing, crafting) or the far row. "" for a sect member, a purse of ROGUE_EARN_STONES+, or no row.
static func rogue_earning_hint(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int) -> String:
	if today < 0 or not c.is_rogue():
		return ""
	var stones := c.item_count("spirit_stone")
	var goal := rogue_savings_goal(c, data, region_id, flags, today)
	if rogue_saving_rests(c, data, flags, region_id, today, stones, goal):
		return ""  # SIM-376: a far goal rests on odd days, so the explore and friend lines lead
	if stones >= ROGUE_EARN_STONES and not goal.is_empty() and stones >= int(goal["price"]):
		# SIM-369: the purse reaches the goal: say so once, then rest the line.
		var key := "rogue_goal_day_" + String(goal["id"])
		var stamp := int(flags.get(key, -1))
		if stamp >= 0 and stamp != today and today - stamp < ROGUE_GOAL_REST:
			return ""
		flags[key] = today if stamp < 0 or today - stamp >= ROGUE_GOAL_REST else stamp
		return "You can afford %s at %s." % [goal["name"], goal["where"]]
	if stones >= maxi(ROGUE_EARN_STONES, int(goal.get("price", 0))):
		return ""
	var earn := _rogue_earning_row(c, data, flags, region_id, today)
	if earn == "" or stones < ROGUE_EARN_STONES or goal.is_empty() or not earn.begins_with("Short on stones: "):
		return earn  # the headman line stays whole (the sim and the player follow it as is)
	var tail := earn.trim_prefix("Short on stones: ")
	return "Saving for %s (%d stones at %s, you have %d): %s" % [goal["name"], goal["price"], goal["where"], stones, tail]


const ROGUE_BOUNTY_MAX_LINES := 3  ## SIM-387: the paid-work line joins a card holding fewer lines than this.


## SIM-387: a sect-less player's paid work: the nearest posted bounty (this region first, then neighbours) that Combat rates
## at BOUNTY_LEVER_FLOOR or better: "Bounty board (Qingshi Village): Wolf, 35 stones." "" for a sect member, no posting, or
## only Deadly postings. Pure.
static func rogue_bounty_hint(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	if today < 0 or not c.is_rogue() or not c.bounty.is_empty():
		return ""
	for b: Dictionary in Bounties.offers(c, data, today, region_id):
		var where := String(b["region"])
		if not (where == region_id or Exploration.is_nearby(data, region_id, where)) or Bounties.check_take(c, data, String(b["id"]), today) != "":
			continue
		var enemy: Dictionary = data.enemies.get(String(b.get("enemy", "")), {})
		if enemy.is_empty() or Combat.win_chance(c, data, enemy) < BOUNTY_LEVER_FLOOR:
			continue
		return "Bounty board (%s): %s, %d stones." % [_region_name(data, where), enemy.get("name", b["enemy"]), Bounties.paid_stones(c, data, b)]
	return ""


const ROGUE_GOAL_REST := 14  ## SIM-369: days the "You can afford" line rests after it shows.
const ROGUE_GOAL_DAYS := 3  ## SIM-369: the goal's seller is at most this many route days away.


## SIM-369: whether a rogue should be earning now (the card shows a saving or earning line): fewer stones than
## ROGUE_EARN_STONES or than the price of the savings goal. Shared with the hints sim.
static func rogue_should_earn(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1) -> bool:
	if not c.is_rogue():
		return false
	var stones := c.item_count("spirit_stone")
	var goal := rogue_savings_goal(c, data, region_id, flags, today)
	if rogue_saving_rests(c, data, flags, region_id, today, stones, goal):
		return false
	if stones < ROGUE_EARN_STONES:
		return true
	return not goal.is_empty() and stones < int(goal["price"])


const ROGUE_FAR_DAYS := 14  ## SIM-376: a goal more than this many days of earning away is "far".
const ROGUE_PILL_REST := 30  ## SIM-376: a consumable goal (qi pill) is bought at most once per this many days.


## SIM-376: true on odd days while the rogue's savings goal is far (the shortfall is over ROGUE_FAR_DAYS of the best earning row),
## so the explore-new-stories and friend lines lead the card on those days instead of 'Saving for ...' and the headman's errand.
static func rogue_saving_rests(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int, stones: int, goal: Dictionary) -> bool:
	if today < 0 or today % 2 == 0 or goal.is_empty() or stones < ROGUE_EARN_STONES:
		return false
	var short := int(goal["price"]) - stones
	if short <= 0:
		return false
	var per_day := 1.0
	for r: Dictionary in Earnings.earning_options(c, data, flags, region_id, today):
		if String(r["kind"]) != "bounty":
			per_day = maxf(per_day, float(r["per_day"]))
			break
	return float(short) > per_day * ROGUE_FAR_DAYS


## SIM-369: {id, name, price, where, region_id} of the cheapest useful purchase a rogue lacks, within ROGUE_GOAL_DAYS route days:
## a first weapon or armor piece when none is equipped, else a qi pill fit for the realm, else a technique manual. {} when none.
static func rogue_savings_goal(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1) -> Dictionary:
	if not c.is_rogue() or not data.regions.has(region_id):
		return {}
	# SIM-376: a pill was named (and so bought) within ROGUE_PILL_REST days: no pill goal now, the next category instead.
	var pill_rests := false
	if today >= 0:
		for key: String in flags:
			if key.begins_with("rogue_goal_day_") and key.ends_with("_pill") and int(flags[key]) >= 0 and today - int(flags[key]) < ROGUE_PILL_REST:
				pill_rests = true
	var map := _route_day_map(c, data, region_id, -1)
	var days: Dictionary = map["days"]
	var gear_missing := true
	for slot: String in Equipment.SLOTS:
		if String(c.equipment.get(slot, "")) != "":
			gear_missing = false
	for kind: String in ["gear", "pill", "manual"]:
		if kind == "gear" and not gear_missing:
			continue
		if kind == "pill" and pill_rests:
			continue
		var best := {}
		for r: String in map["order"]:
			if int(days[r]) > ROGUE_GOAL_DAYS:
				continue
			for place: Dictionary in data.regions[r].get("places", []):
				if String(place.get("type", "")) != "merchant" or place.has("open_days"):
					continue
				for item_id: String in data.items:
					if not _goal_item_fits(c, data, item_id, kind) or not Items.merchant_sells(data, data.items[item_id], place.get("stock_tags", []), int(place.get("max_price", 0))):
						continue
					var price := _place_price(c, data, r, item_id, place)
					if best.is_empty() or price < int(best["price"]) or (price == int(best["price"]) and int(days[r]) < int(best["days"])):
						var at := String(place.get("display_name", "the merchant"))
						if r != region_id:
							at += " in %s" % Exploration.region_name(data, r)
						best = {"id": item_id, "name": String(data.items[item_id]["name"]), "price": price, "where": at, "region_id": r, "days": int(days[r])}
		if not best.is_empty():
			best.erase("days")
			return best
	return {}


static func _goal_item_fits(c: CharacterData, data: GameData, item_id: String, kind: String) -> bool:
	var item: Dictionary = data.items[item_id]
	match kind:
		"gear":
			return Equipment.slot_of(data, item_id) != "" and Items.realm_block(c, data, item_id) == ""
		"pill":
			return c.realm_index >= 1 and item_id.ends_with("_pill") and Items.feeds_cultivation(data, item_id) and Items.realm_block(c, data, item_id) == "" and Cultivation.fixed_qi(c, data, float(item.get("effects", {}).get("qi", 0.0))) > 0.0
		_:
			var tech_id := Items.manual_technique(data, item_id)
			return tech_id != "" and not Techniques.knows(c, tech_id) and c.item_count(item_id) == 0 and Sects.check_purchase(c, data, item_id) == ""
	return false


static func _rogue_earning_row(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int) -> String:
	var rows: Array[Dictionary] = []
	for r: Dictionary in Earnings.earning_options(c, data, flags, region_id, today):
		if String(r["kind"]) != "bounty":
			rows.append(r)
	if rows.is_empty() or float(rows[0]["per_day"]) < 1.0:
		var far := Earnings.far_row(c, data, flags, region_id, today)
		if not far.is_empty():
			return "Short on stones: %s" % Earnings.lines([far] as Array[Dictionary])[0]
	for r: Dictionary in rows:
		if String(r["kind"]) == "chore":
			var work := headman_work_hint(c, data, flags, today) if region_id == CHORE_REGION else ""
			if work != "":
				return work
			continue
		var verb: String = {"gather": "gather", "fishing": "fish", "craft": "craft"}.get(String(r["kind"]), "work")
		return "Short on stones: %s at %s, about %d a day." % [verb, r["place"], maxi(1, roundi(float(r["per_day"])))]
	return ""

## GUIDE-229: stones held below the price of the next wanted manual (or below EMPTY_PURSE_FLOOR): name the best
## way to earn here ("Short on stones: fish at Village Pond Jetty, about 2 a day."). "" when a free chore pays best.
static func empty_purse_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}) -> String:
	var wanted := EMPTY_PURSE_FLOOR
	var manual := _body_manual_merchant(c, data, region_id)
	if not manual.is_empty():
		wanted = maxi(wanted, merchant_price(c, data, region_id, String(manual["item_id"]), _season_in(flags)))
	if c.item_count("spirit_stone") >= wanted:
		return ""
	var rows: Array[Dictionary] = []
	for r: Dictionary in Earnings.earning_options(c, data, flags, region_id, today):
		if String(r["kind"]) != "bounty":  # SIM-160: a once-per-cooldown hunt is not the daily "short on stones" line
			rows.append(r)
	# GUIDE-232: only when nothing here pays 2 a day, a better road away may be named.
	if rows.is_empty() or float(rows[0]["per_day"]) < 2.0:
		var far := Earnings.far_row(c, data, flags, region_id, today)
		if not far.is_empty():
			return "Short on stones: %s" % Earnings.lines([far] as Array[Dictionary])[0]
	if rows.is_empty() or String(rows[0]["kind"]) == "chore":
		return ""
	var best: Dictionary = rows[0]
	var verb: String = {"gather": "gather", "fishing": "fish", "craft": "craft"}.get(String(best["kind"]), "work")
	var n := maxi(1, roundi(float(best["per_day"])))
	return "Short on stones: %s at %s, about %d a day." % [verb, best["place"], n]


const ODD_JOBS_POOR_STONES := 30  ## SIM-372: a recipe-less profession hears its work income below this many stones


## SIM-372: does any recipe in the data belong to `prof_id`?
static func _prof_has_recipes(data: GameData, prof_id: String) -> bool:
	for recipe: Dictionary in data.recipes.values():
		if String(recipe.get("profession", "")) == prof_id:
			return true
	return false


## GUIDE-047: a broke crafter (nothing craftable, too few stones for any recipe in rank) hears
## what odd jobs in their craft pay a month. "" when they hold enough stones or practise no craft.
static func _odd_jobs_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1) -> String:
	if not craftable_now(c, data).is_empty():
		return ""
	for prof_id: String in data.professions:
		if not c.professions.has(prof_id):
			continue
		var cheapest := -1
		var known_none := Alchemy.known_recipes(c, data, prof_id).is_empty() and not _prof_has_recipes(data, prof_id)
		for recipe_id: String in Alchemy.known_recipes(c, data, prof_id):
			if int(data.recipes[recipe_id].get("min_rank", 0)) > Professions.rank_of(c, prof_id):
				continue
			var cost := Alchemy.shortfall_cost(c, data, recipe_id)
			if cheapest < 0 or cost < cheapest:
				cheapest = cost
		if cheapest < 0:
			## SIM-372: a craft with no recipe in rank (the Doctor heals, it does not refine) lives on its work income:
			## name it, so a new Doctor does not sit on 10 stones with an empty card.
			if known_none and today >= 0:
				var call := _house_call_line(c, data, prof_id, region_id, flags, today)
				if call != "":
					return call
			if known_none and today >= 0 and c.item_count("spirit_stone") < _doctor_saving_target(c, data, region_id, flags):
				var job := _best_work_job(c, data, region_id, flags, today)
				if job != "":
					return job
			if known_none and c.item_count("spirit_stone") < ODD_JOBS_POOR_STONES:
				return "Short of stones? Odd jobs as %s at the %s pay about %d a month." % [data.professions[prof_id].name, workshop_place(data, region_id), Professions.work_preview(c, data, prof_id, Calendar.DAYS_PER_MONTH)["income"]]
			continue
		if c.item_count("spirit_stone") >= cheapest:
			return ""
		var income: int = Professions.work_preview(c, data, prof_id, Calendar.DAYS_PER_MONTH)["income"]
		return "Short of stones? Odd jobs as %s at the %s pay about %d a month." % [data.professions[prof_id].name, workshop_place(data, region_id), income]
	return ""


## SIM-400: "House call: <deed> (2 days, 8 stones)" for a deed of this region's places that asks for `prof_id`
## and can be done now, else "".
static func _house_call_line(c: CharacterData, data: GameData, prof_id: String, region_id: String, flags: Dictionary, today: int) -> String:
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		var context := String(place.get("deed_context", ""))
		if context == "":
			continue
		for deed: Dictionary in Deeds.available(data, context, flags):
			var need: Variant = deed.get("requires", {}).get("profession", {})
			if not need is Dictionary or String(need.get("id", "")) != prof_id or Deeds.check(c, data, deed, flags, today) != "":
				continue
			var days := int(deed.get("days", 0))
			var stones := int(deed.get("effects", {}).get("items", {}).get("spirit_stone", 0))
			var tail := "%d day%s" % [days, "" if days == 1 else "s"]
			if stones > 0:
				tail += ", %d stones" % stones
			return "House call: %s (%s)" % [String(deed.get("name", "")), tail]
	return ""


const DOCTOR_DEFAULT_TARGET := 100  ## SIM-390: stones a Doctor works towards when no pill or manual is in view
const DOCTOR_JOB_DAYS := 3  ## SIM-390: farthest route days a named job may lie


## SIM-390: the stones a recipe-less crafter saves towards: the next realm pill's price, else the next body manual's, else 100.
static func _doctor_saving_target(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> int:
	if _pill_goal_applies(c, data):
		var pill := next_realm_pill(c, data)
		if not pill.is_empty() and int(pill.get("price", 0)) > 0:
			return int(pill["price"])
	var manual := _body_manual_merchant(c, data, region_id)
	if not manual.is_empty():
		return merchant_price(c, data, region_id, String(manual["item_id"]), _season_in(flags))
	return DOCTOR_DEFAULT_TARGET


## SIM-390: "Short of stones? Best pay within 3 days: <job>, about N a day." naming the best paying row here or on a
## near route (a far row names its days). "" when nothing pays.
static func _best_work_job(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int) -> String:
	var best := {}
	for r: Dictionary in Earnings.earning_options(c, data, flags, region_id, today):
		if String(r["kind"]) in ["bounty", "craft"]:
			continue
		best = r
		break
	var far := Earnings.far_row(c, data, flags, region_id, today)
	if not far.is_empty() and int(far["days"]) <= DOCTOR_JOB_DAYS and (best.is_empty() or float(far["per_day"]) > float(best["per_day"])):
		best = far
	if best.is_empty():
		return ""
	var n := maxi(1, roundi(float(best["per_day"])))
	var days := " (%d days away)" % int(best["days"]) if String(best["kind"]) == "far" else ""
	return "Short of stones? Best pay within %d days: %s at %s%s, about %d a day." % [DOCTOR_JOB_DAYS, String(best["note"]), String(best["place"]), days, n]


## GUIDE-044: the newcomer's workshop hint names a month's pay when a Doctor profession exists.
static func _workshop_hint(c: CharacterData, data: GameData) -> String:
	if not data.professions.has("doctor"):
		return "Work at a workshop to learn a profession and earn spirit stones."
	var income: int = Professions.work_preview(c, data, "doctor", Calendar.DAYS_PER_MONTH)["income"]
	return "Work at a workshop: about %d spirit stones a month as a Doctor, or learn a craft there." % income


## FOLK-035/FOLK-036: lead the player to a first Acquaintance ("Make a friend"), then to the Friend tier ("Become friends").
static func make_friend_hint(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, favor: Dictionary) -> String:
	if today < 0 or region_id == "" or data.family.get("lend_a_hand", {}).is_empty():
		return ""
	var acq_goal := int(data.family.get("acquaintance", {}).get("taste_hint_favor", 20))
	var tiers: Array = data.family.get("folk_tiers", [])
	var friend_goal := int(tiers[1]["min"]) if tiers.size() > 1 else acq_goal
	var any_acq := false
	for id: String in data.npcs:
		var f := int(favor.get(id, 0))
		if f >= friend_goal and friend_goal > acq_goal:
			return ""
		if f >= acq_goal:
			any_acq = true
	if friend_goal <= acq_goal:
		if any_acq:
			return ""
		friend_goal = acq_goal
	var goal := friend_goal if any_acq else acq_goal
	var best := ""
	var best_favor := -1
	var gift_best := ""
	var gift_best_favor := -1
	var gift_item := ""
	var soon := ""  # GUIDE-341: the villager whose weekly lend cooldown ends tomorrow
	var soon_favor := -1
	var buy_best := ""  # SIM-126: a liked gift the region sells, for a villager here who cannot be helped today
	var buy_favor := -1
	var buy_line := ""
	for id: String in data.npcs:
		var f := int(favor.get(id, 0))
		var npc: CharacterData = people.get(id)
		if npc == null or f >= goal:
			continue
		var lend_why := Folk.lend_check(c, npc, data, flags, today, f, region_id)
		if lend_why == "":
			if f > best_favor:
				best = id
				best_favor = f
		elif Folk.lend_days_left(npc, data, flags, today) == 1 and Folk.lend_check(c, npc, data, flags, today + 1, f, region_id) == "" and f > soon_favor:  # review: only the cooldown blocks today
			soon = id
			soon_favor = f
		if lend_why != "" and any_acq and f > gift_best_favor and Npcs.region_of(npc, data) == region_id:  # FOLK-057: a gift needs them here
			for item_id: String in c.inventory:
				# GUIDE-292: never suggest giving away the only pill held (it may be the next breakthrough's).
				if _is_cultivation_pill(data, item_id) and c.item_count(item_id) <= 1:
					continue
				if Family.gift_taste(data, id, item_id, _festivals(data, flags, id)) == 1 and Family.check_gift(c, npc, f, item_id, data, false, _festivals(data, flags, id)) == "":
					gift_best = id
					gift_best_favor = f
					gift_item = item_id
					break
		if lend_why != "" and any_acq and f > buy_favor and Npcs.region_of(npc, data) == region_id:
			var offer := _buy_gift_offer(c, data, flags, region_id, npc, f)
			if offer != "":
				buy_best = id
				buy_favor = f
				buy_line = "Become friends: buy %s for %s, who likes it (favor %d/%d)." % [offer, npc.name, f, goal]
				if buy_line.length() > 84:  # the card stays one short paragraph: drop the reason, then the shop
					buy_line = "Become friends: buy %s for %s (favor %d/%d)." % [offer, npc.name, f, goal]
				if buy_line.length() > 84:
					buy_line = "Become friends: buy %s for %s (favor %d/%d)." % [offer.get_slice(" at ", 0), npc.name, f, goal]
	if best != "" and (not any_acq or best_favor >= gift_best_favor):
		var days := int(data.family["lend_a_hand"].get("days", 1))
		return "%s: lend %s a hand (%s, %s, favor %d/%d)." % ["Become friends" if any_acq else "Make a friend", people[best].name, Folk.lend_verb(data, best), Calendar.format_duration(days), best_favor, goal]
	if gift_best != "":
		return "Become friends: give %s the %s they like (favor %d/%d)." % [people[gift_best].name, String(data.items[gift_item].get("name", gift_item)), gift_best_favor, goal]
	if gift_best == "" and buy_best != "" and soon == "":
		return buy_line
	if soon != "":
		var days_soon := int(data.family["lend_a_hand"].get("days", 1))
		return "%s: lend %s a hand tomorrow (%s, %s, favor %d/%d)." % ["Become friends" if any_acq else "Make a friend", people[soon].name, Folk.lend_verb(data, soon), Calendar.format_duration(days_soon), soon_favor, goal]
	if any_acq and _hall_member_with_villager_waiting(c, data, people, flags, region_id, today, favor, goal):
		return ""  # SIM-123: a hall member's own region has a villager to help within the week: no nine-day road to Qingshi
	if any_acq:
		# GUIDE-349: nobody here can be helped: name the closest-to-friend villager elsewhere, with the trip.
		var far := ""
		var far_favor := -1
		for id: String in data.npcs:
			var f := int(favor.get(id, 0))
			var npc: CharacterData = people.get(id)
			if npc == null or f >= goal or f <= far_favor or Folk.lend_check(c, npc, data, flags, today, f) != "":
				continue
			if route_days(c, data, region_id, Npcs.region_of(npc, data)) < 0:
				continue
			far = id
			far_favor = f
		if far != "":
			var far_region := Npcs.region_of(people[far], data)
			return "Become friends: %s in %s (%dd), favor %d/%d." % [people[far].name, String(data.regions[far_region].get("name", far_region)), route_days(c, data, region_id, far_region), far_favor, goal]
	return ""


## SIM-123: true when `c` is a sect member standing in a region with their hall and a villager of this region below `goal`
## can be helped again within 7 days (so the friend line waits for them instead of naming a far region).
static func _hall_member_with_villager_waiting(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, favor: Dictionary, goal: int) -> bool:
	if c.is_rogue() or Sects.hall_name(data, region_id, c) == "":
		return false
	for id: String in data.npcs:
		var npc: CharacterData = people.get(id)
		var f := int(favor.get(id, 0))
		if npc == null or f >= goal or Npcs.region_of(npc, data) != region_id:
			continue
		if Folk.lend_check(c, npc, data, flags, today + 7, f, region_id) == "":
			return true
	return false


## SIM-126: "Peach Blossom Cake at Pedlar Feng (8 stones)": a liked gift (not the only cultivation pill) that this region's
## merchant or an open festival stall sells and `c` can afford and `npc` would take; "" when none.
static func _buy_gift_offer(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, npc: CharacterData, f: int) -> String:
	var fest := _festivals(data, flags, npc.id)
	var stones := c.item_count("spirit_stone")
	if f >= Family.gift_cap(data, false) or not npc.alive:
		return ""
	for item_id: String in data.items:
		if Family.gift_taste(data, npc.id, item_id, fest) != 1 or Family.gift_value(data, item_id) <= 0:
			continue
		var place := merchant_place(data, region_id, item_id)
		var where := ""
		if not place.is_empty():
			where = String(place.get("display_name", "the merchant"))
		else:
			where = _festival_stall_for(data, flags, region_id, item_id)
		if where == "":
			continue
		var price := _place_price(c, data, region_id, item_id, place, String(flags.get("_season", "")))
		if price > stones:
			continue
		return "%s at %s (%d stones)" % [String(data.items[item_id].get("name", item_id)), where, price]
	return ""


## FOLK-044: an injured player with a ready Sworn friend living within 3 route days of here:
## "Rest with Mo in Qingshi Village (2 days): a sworn friend tends your wounds". "" when uninjured, the friend is in
## this region (arriving already ran the tend), family, dead, on cooldown, below the tend favor, or too far.
static func sworn_tend_hint(c: CharacterData, data: GameData, region_id: String, people: Dictionary, favor: Dictionary, flags: Dictionary, today: int) -> String:
	var rules: Dictionary = Folk.visit_rules(data).get("tend", {})
	if rules.is_empty() or c.injuries.is_empty() or region_id == "" or today < 0:
		return ""
	var best_id := ""
	var best_days := 4
	for id: String in data.npcs:
		var npc: CharacterData = people.get(id)
		if npc == null or not npc.alive or int(favor.get(id, 0)) < int(rules.get("min_favor", 85)) or Folk._is_player_family(c, id):
			continue
		if today - int(flags.get("tended_" + id, -100000)) < int(rules.get("cooldown_days", 90)):
			continue
		var home := Npcs.region_of(npc, data)
		if home == "" or home == region_id:
			continue
		var days := route_days(c, data, region_id, home)
		if days >= 1 and days < best_days:
			best_days = days
			best_id = id
	if best_id == "":
		return ""
	var friend: CharacterData = people[best_id]
	return "Rest with %s in %s (%s): a sworn friend tends your wounds" % [friend.name, String(data.regions[Npcs.region_of(friend, data)].get("name", "")), Calendar.format_duration(best_days)]


## GUIDE-278: once a villager is a Friend and nobody is a Close friend yet, "Grow closer: give X the Y they like (favor a/60)."
## Names the highest-favor Friend (lending stops at lend_a_hand.max_favor) and a liked gift in the bag, else one the region's
## merchant sells ("on sale here"). "" when no one is a Friend, someone is already Close, or no such gift is in reach.
static func grow_closer_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, favor: Dictionary, flags: Dictionary = {}, today: int = 0) -> String:
	var tiers: Array = data.family.get("folk_tiers", [])
	if tiers.size() < 3 or region_id == "":
		return ""
	var friend_min := int(tiers[1]["min"])
	var close_min := int(tiers[2]["min"])
	var tea_max := int(data.family.get("folk_visits", {}).get("call_on", {}).get("max_favor", close_min))
	var best := ""
	var best_favor := -1
	var has_close := false
	for id: String in data.npcs:
		if int(favor.get(id, 0)) >= close_min:
			has_close = true
	# FOLK-042: tea goes on to the call_on cap once someone is a Close friend (still worth a cup); gifts stop at Close friend.
	var limit := maxi(close_min, tea_max) if has_close else close_min
	var lowest := close_min if has_close else friend_min
	for id: String in data.npcs:
		var f := int(favor.get(id, 0))
		var npc: CharacterData = people.get(id)
		if npc != null and npc.alive and f >= lowest and f < limit and f > best_favor:
			best = id
			best_favor = f
	# GUIDE-315: the friend the sect would take once favor reaches min_favor is the one to grow closer to.
	var candidate := FriendInvite.invite_candidate(c, data, flags, people, favor)
	var cand_limit := int(FriendInvite.rules(data).get("min_favor", 60))
	if candidate != "" and int(favor.get(candidate, 0)) >= lowest and not (has_close and int(favor.get(candidate, 0)) < close_min):
		best = candidate
		best_favor = int(favor.get(candidate, 0))
		limit = cand_limit
	else:
		candidate = ""
	if best == "":
		return ""
	var npc: CharacterData = people[best]
	var suffix := " so they would join your sect"
	# FOLK-037: a weekly cup of tea at their door comes first.
	if Folk.call_on_check(c, npc, data, flags, today, best_favor, region_id) == "":
		var tea := "Grow closer: share tea at %s's (favor %d/%d)." % [npc.name, best_favor, limit]
		if candidate != "" and (tea + suffix).length() <= 96:
			return tea.trim_suffix(".") + suffix + "."
		return tea
	if has_close and candidate == "":
		return ""
	var bag := ""
	var shop := ""
	for item_id: String in data.items:
		if Family.gift_taste(data, best, item_id, _festivals(data, flags, best)) != 1 or Family.gift_value(data, item_id) <= 0:
			continue
		if bag == "" and c.item_count(item_id) > 0 and Family.check_gift(c, npc, best_favor, item_id, data, false, _festivals(data, flags, best)) == "":
			bag = item_id
		elif shop == "" and (not merchant_place(data, region_id, item_id).is_empty() or _festival_stall_for(data, flags, region_id, item_id) != ""):
			shop = item_id
	var item_id := bag if bag != "" else shop
	if item_id == "":
		return ""
	var gift := "Grow closer: give %s the %s they like%s (favor %d/%d)." % [npc.name, String(data.items[item_id].get("name", item_id)), "" if bag != "" else _on_sale_note(data, flags, region_id, item_id), best_favor, close_min if candidate == "" else limit]
	if candidate != "" and (gift + suffix).length() <= 96:
		return gift.trim_suffix(".") + suffix + "."
	return gift


## FOLK-040: a named villager past the gift cap but not yet a Sworn friend has a birthday within 14 days (or today) and a liked
## item is in the bag or on sale here: "Grow closer: Mo's birthday in 5 days; a Dew Grass would mean a lot." "" otherwise.
## Off once the year's birthday gift is given. Family members are skipped.
static func birthday_gift_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, favor: Dictionary, flags: Dictionary, today: int) -> String:
	var tiers: Array = data.family.get("folk_tiers", [])
	if tiers.is_empty() or region_id == "" or today < 0:
		return ""
	var cap := Family.gift_cap(data, false)
	var sworn := int(tiers.back()["min"])
	var best := ""
	var best_days := 15
	for id: String in data.npcs:
		var f := int(favor.get(id, 0))
		var npc: CharacterData = people.get(id)
		if npc == null or not npc.alive or f < cap or f >= sworn or c.spouses.has(id) or c.children.has(id) or c.parents.has(id):
			continue
		var n := Folk.days_to_birthday(npc, data, today)
		if n < 0 or n >= best_days or Folk.birthday_gift_multiplier(flags, npc, data, today + n, false) < 2:
			continue
		best = id
		best_days = n
	if best == "":
		return ""
	var item_id := ""
	for iid: String in data.items:
		if Family.gift_taste(data, best, iid, _festivals(data, flags, best)) != 1 or Family.gift_value(data, iid) <= 0:
			continue
		if c.item_count(iid) > 0:
			item_id = iid
			break
		if item_id == "" and (not merchant_place(data, region_id, iid).is_empty() or _festival_stall_for(data, flags, region_id, iid) != ""):
			item_id = iid
	if item_id == "":
		return ""
	var item_name := String(data.items[item_id].get("name", item_id))
	if best_days == 0:
		return "Grow closer: %s's birthday is today: give the %s." % [people[best].name, item_name]
	return "Grow closer: %s's birthday in %d day%s; a %s would mean a lot." % [people[best].name, best_days, "" if best_days == 1 else "s", item_name]


## RIVAL-015: a met, living, bitter rival refuses bouts; point at the amends in the NPC menu.
static func _bitter_rival_hint(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, favor: Dictionary) -> String:
	if c.rival == "" or not flags.get(Rivals.FIRST_MEETING_FLAG, false):
		return ""
	var rival: CharacterData = people.get(c.rival)
	if rival == null or not rival.alive:
		return ""
	if Rivals.attitude(c, rival, int(favor.get(rival.id, 0)), data) != "bitter":
		return ""
	var cost := Karma.amends_cost(c, rival.id, data)
	if c.item_count("spirit_stone") >= cost:
		return "%s holds a grudge and will not cross hands with you. Make amends (%d stones) to spar again." % [rival.name, cost]
	return "%s holds a grudge and will not cross hands with you. Amends would cost %d stones." % [rival.name, cost]


## Spirit stones a merchant's buyback must reach before the "your loot is worth money" hint.
const SELL_HINT_MIN := 50
const SELL_GOODS_NAMES := {"herb": "herbs", "ore": "ore", "beast_material": "beast materials"}


## "A merchant here would pay about N spirit stones for your herbs": the best
## buyer in the region for what "sell all loot" would sell (nothing worn).
static func _sell_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	var offer := sell_offer(c, data, region_id, flags)
	if offer.is_empty():
		return ""
	return "The %s here would pay about %d spirit stones for your %s." % [offer["merchant"], offer["total"], offer["goods"]]


## GUIDE-200: item id -> quantity that selling should leave: sect deliver missions plus open orders.
static func sell_keep(c: CharacterData, data: GameData, flags: Dictionary = {}) -> Dictionary:
	var keep := Sects.deliver_needs(c, data, flags)
	var orders := Commissions.order_needs(c, data)
	for id: String in orders:
		keep[id] = int(keep.get(id, 0)) + int(orders[id])
	return keep


## GUIDE-088: {merchant, total, goods} for the best buyer in `region_id` of what "sell all loot" would sell
## (nothing worn); {} when the best total is below SELL_HINT_MIN.
static func sell_offer(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> Dictionary:
	if region_id == "" or not data.regions.has(region_id):
		return {}
	var keep := sell_keep(c, data, flags)
	var best_total := 0
	var best_name := ""
	var best_goods := ""
	for place: Dictionary in data.regions[region_id].get("places", []):
		if String(place.get("type", "")) != "merchant":
			continue
		var stock: Array = place.get("stock_tags", [])
		var buy: Array = place.get("buy_tags", [])
		var ids := Items.bulk_sell_ids(c, data, stock, buy, keep)
		var total := Items.bulk_sell_total(c, data, ids)
		if total <= best_total:
			continue
		var names: PackedStringArray = []
		for tag: String in stock + buy:
			if SELL_GOODS_NAMES.has(tag) and ids.any(func(id: String) -> bool: return Items.has_tag(data, id, [tag])):
				names.append(SELL_GOODS_NAMES[tag])
		best_total = total
		best_name = String(place.get("display_name", "A merchant"))
		best_goods = " and ".join(names.slice(0, 2)) if not names.is_empty() else "goods"
	if best_total < SELL_HINT_MIN:
		return {}
	return {"merchant": best_name, "total": best_total, "goods": best_goods}


## Most letters listed in the journal (WU-081).
const LETTERS_JOURNAL_MAX := 5
## Most "Ask <Name> for pointers" journal lines (GUIDE-012).
const POINTER_JOURNAL_MAX := 3
## Game days that must pass (GameClock) before "try something new" is suggested (GUIDE-007; GUIDE-041 after QA-086).
const UNTRIED_MIN_DAYS := 60
## Game days before an unvisited neighbouring region is suggested (GUIDE-014).
const UNEXPLORED_MIN_DAYS := 10
## Most "Unexplored:" journal lines (GUIDE-014).
const UNEXPLORED_JOURNAL_MAX := 2
## The herb and craft-now hints stay while the craft is below this rank (GUIDE-017, GUIDE-049).
const CRAFT_HINT_MAX_RANK := 2


## "Try something new" for a cultivator stuck in one loop: the first feature never
## used, judged from the life record. Not for Mortals or the first six months.
## The profession and sect nudges already exist as their own hints, so they are
## not repeated here.
static func _untried_hint(c: CharacterData, data: GameData, today: int, people: Dictionary = {}, favor: Dictionary = {}, region_id: String = "", flags: Dictionary = {}) -> String:
	# PERF-044: cheap gate first (the line needs a region; a feature line needs a Qi Refining character), then a one-entry memo.
	if region_id == "" and c.realm_index < 1:
		return ""
	var sig := _memo_signature(c, data, region_id, flags, today, people, favor)
	if _untried_cache_sig == sig:
		return _untried_cache_line
	var line := _untried_scan(c, data, today, people, favor, region_id, flags)
	_untried_cache_sig = sig
	_untried_cache_line = line
	return line


static var _untried_cache_sig: String = ""
static var _untried_cache_line: String = ""


static func _untried_scan(c: CharacterData, data: GameData, today: int, people: Dictionary, favor: Dictionary, region_id: String, flags: Dictionary) -> String:
	var feature := _untried_feature_hint(c, data, today, people, favor, region_id, flags)
	if feature != "":
		return feature
	if today < UNEXPLORED_MIN_DAYS or region_id == "":
		return ""
	var roads := unexplored_routes(c, data, region_id)
	if roads.is_empty():
		return ""
	var text := "You have never been to %s (%s); the road from here is open." % [String(roads[0]["name"]), Calendar.format_duration(int(roads[0]["days"]))]
	for fight: Dictionary in fair_fights(c, data, {}, today, String(roads[0]["to"])):
		if String(fight.get("kind", "")) == "explore":
			return text + " You could win fights there."
	return text


## Open roads from `region_id` to regions the character has never visited,
## nearest first (GUIDE-014). Realm-gated routes never appear.
static func unexplored_routes(c: CharacterData, data: GameData, region_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for route: Dictionary in Exploration.routes(c, data, region_id):
		if bool(route["ok"]) and not Exploration.visited(c, String(route["to"])):
			out.append(route)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["days"] != b["days"]:
			return int(a["days"]) < int(b["days"])
		return String(a["name"]) < String(b["name"]))
	return out


## GUIDE-145: "<Realm> is open here (entry N stones, open D more): delve for treasure." (or "... in <Region> (<trip> away)")
## for an open realm `c` can pay for; "" when the entry item or stones are missing or the trip outlasts the opening.
## Without a `region_id` it keeps the bare "<Realm> is open: delve for treasure."
static func _secret_realm_line(c: CharacterData, data: GameData, def: Dictionary, region_id: String, today: int) -> String:
	var name := String(def.get("name", def.get("id", "")))
	if region_id == "":
		return "%s is open: delve for treasure." % name
	# Entry is paid once per opening: after a lost first fight the stones and item are no longer due.
	var stones := SecretRealms.entry_cost(c, def, today)
	if SecretRealms.entry_item_needed(c, data, def, today) != "" or stones > c.item_count("spirit_stone"):
		return ""
	var left := SecretRealms.days_until_close(def, today)
	var cost := " stones, open %s more" % Calendar.format_duration(left)
	if String(def.get("region", "")) == region_id:
		var here := _first_floor_line(c, data, def, "%s is open here" % name, stones, left, region_id, today)
		if here != "":
			return here
		return "%s is open here (entry %d%s): delve for treasure." % [name, stones, cost]
	var trip := route_days(c, data, region_id, String(def.get("region", "")))
	if trip < 0 or trip > left:
		return ""
	var far := _first_floor_line(c, data, def, "%s is open in %s (%s)" % [name, Exploration.region_name(data, String(def.get("region", ""))), Calendar.format_duration(trip)], stones, left, region_id, today)
	if far != "":
		return far
	return "%s is open in %s (%s away): delve for treasure (entry %d%s)." % [name, Exploration.region_name(data, String(def.get("region", ""))), Calendar.format_duration(trip), stones, cost]


## GUIDE-350: a realm's first-floor odds (in 100) below which the line gives a tip instead of the walk; matches the test
## player's gate (`FirstHour.DELVE_MIN_ODDS`).
const FIRST_FLOOR_FAIR_CHANCE := 0.5


## GUIDE-350: "<head>: floor 1 Remnant Wolf (Even 64), entry 6, 41 days left" for a realm whose floor 1 is still to claim,
## so the player knows the guardian before the walk. Below FIRST_FLOOR_FAIR_CHANCE the entry and days give way to the quickest
## tip ("...(Risky 25): learn a style first"). Always <= HOME_LINE_MAX: the head sheds its trip/region wording, then the days. The rating is never cut.
## "" when floor 1 has no known guardian or is already cleared this opening (GUIDE-326's next-floor line speaks then).
static func _first_floor_line(c: CharacterData, data: GameData, def: Dictionary, head: String, stones: int, left: int, region_id: String, today: int) -> String:
	if SecretRealms.floors_cleared(c, def, today) > 0:
		return ""
	var floor_def := SecretRealms.next_floor(c, def, today)
	var foe: Dictionary = data.enemies.get(String(floor_def.get("guardian", "")), {})
	if foe.is_empty():
		return ""
	var chance := Combat.win_chance(c, data, foe)
	var who := "floor %d %s (%s %d)" % [SecretRealms.floors_cleared(c, def, today) + 1, Combat.foe_name(foe).trim_prefix("the "), Combat.odds_word(chance), roundi(chance * 100.0)]
	var entry := "entry %d stones" % stones
	var tip := ""
	if chance < FIRST_FLOOR_FAIR_CHANCE:
		tip = even_prep_clause(c, data, String(foe.get("id", "")), region_id, today, {})
	var short_head := head
	if head.contains(" ("):  # the trip stays, the region goes
		short_head = "%s open%s" % [head.get_slice(" is open", 0), head.substr(head.rfind(" ("))]
	var candidates: Array[String] = []
	for h: String in [head, short_head]:
		if tip != "":
			for t: String in _tip_forms(tip):  # GUIDE-354: "(Hunter Ma)" goes first when the line is too long
				candidates.append("%s: %s, %s: %s" % [h, who, entry, t])
				candidates.append("%s: %s: %s" % [h, who, t])
		elif chance < FIRST_FLOOR_FAIR_CHANCE:
			candidates.append("%s: %s, %s" % [h, who, entry])
		else:
			candidates.append("%s: %s, %s, %s left" % [h, who, entry, Calendar.format_rough(left)])
			candidates.append("%s: %s, %s" % [h, who, entry])
	candidates.append("%s: %s, %s" % [short_head, who, entry])  # too long even without the tip: keep the rating and the cost
	candidates.append("%s: %s" % [short_head, who])
	for line: String in candidates:
		if line.length() <= HOME_LINE_MAX:
			return line
	return candidates[candidates.size() - 1]


## GUIDE-354: a prep tip as is, then without its "(Teacher)" part.
static func _tip_forms(tip: String) -> Array[String]:
	var forms: Array[String] = [tip]
	var open := tip.find(" (")
	var close := tip.find(")")
	if open >= 0 and close > open:
		forms.append(tip.substr(0, open) + tip.substr(close + 1))
	return forms


static func _untried_feature_hint(c: CharacterData, data: GameData, today: int, people: Dictionary = {}, favor: Dictionary = {}, region_id: String = "", flags: Dictionary = {}) -> String:
	if c.realm_index < 1 or today < UNTRIED_MIN_DAYS:
		return ""
	if LifeStats.get_stat(c, "encounters") == 0:
		return "Explore the wilds (an explore site): fortunes, foes and strangers wait there."
	var hinted := ""
	for recipe_id: String in craftable_now(c, data):
		if Professions.rank_of(c, String(data.recipes[recipe_id]["profession"])) < CRAFT_HINT_MAX_RANK:
			hinted = recipe_id
			break
	if hinted != "":
		var place := workshop_place(data, region_id)
		var recipe_name := String(data.recipes[hinted].get("name", hinted))
		if place != "":
			return "You have what %s needs: craft it at %s." % [recipe_name, place]
		return "You have what %s needs: craft it at a workshop." % recipe_name
	if LifeStats.get_stat(c, "items_crafted") == 0 and not c.known_recipes.is_empty():
		return "You know a recipe: craft it at a workshop."
	if LifeStats.get_stat(c, "realm_floors_cleared") == 0:
		var realm_ids: Array = data.secret_realms.keys()
		realm_ids.sort()
		for realm_id: String in realm_ids:
			var def: Dictionary = data.secret_realms[realm_id]
			if SecretRealms.admits(c, data, def) and SecretRealms.is_open(def, today):
				var line := _secret_realm_line(c, data, def, region_id, today)
				if line != "":
					return line
	return first_spar_hint(c, data, people, favor, region_id, today, flags)


## GUIDE-323: a practising crafter with a known, in-rank recipe short of ingredients hears where to get the first
## missing one that a gather place yields: "Gather 2 Spirit Herb at the Village Herb Slope to make <recipe>." "" otherwise. Pure.
static func first_craft_gather_hint(c: CharacterData, data: GameData, region_id: String, today: int = -1) -> String:
	for prof_id: String in data.professions:
		if not c.professions.has(prof_id):
			continue
		for recipe_id: String in Alchemy.known_recipes(c, data, prof_id):
			var recipe: Dictionary = data.recipes[recipe_id]
			if int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
				continue
			for ing: String in recipe["ingredients"]:
				var lack := int(recipe["ingredients"][ing]) - c.item_count(ing)
				if ing == "spirit_stone" or lack <= 0:
					continue
				var place := herb_place(c, data, ing, region_id, today)
				if place != "":
					return "Gather %s at %s to make %s." % [Items.item_plural(data, ing, lack), place, String(recipe.get("name", recipe_id))]
	return ""


## GUIDE-330: while a friend's FriendAid request is open, a line each day (not on the day of the ask, which has its own
## card): "Bring <item> to <Name> in <region> (d days left)" when held, else where it is sold or gathered, else the
## days left. The soonest-expiring open request. "" when none is open. Pure.
static func friend_aid_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, today: int) -> String:
	if today < 0 or region_id == "" or c.friend_aid.is_empty():
		return ""
	var life := int(FriendAid.rules(data).get("expire_days", 60))
	var best_id := ""
	var best_left := 1000000
	for id: String in c.friend_aid:
		var npc: CharacterData = people.get(id)
		var e: Dictionary = c.friend_aid[id]
		if npc == null or not npc.alive or not Cultivation.can_attempt_breakthrough(npc, data):
			continue
		var left := life - (today - int(e.get("day", 0)))
		if left < 0 or int(e.get("day", 0)) == today:
			continue
		if left < best_left or (left == best_left and id < best_id):
			best_left = left
			best_id = id
	if best_id == "":
		return ""
	var npc: CharacterData = people[best_id]
	var item_id := String(c.friend_aid[best_id].get("item", ""))
	var item_name := String(data.items.get(item_id, {}).get("name", item_id))
	var days := maxi(1, best_left)
	var left_text := "%d day%s left" % [days, "" if days == 1 else "s"]
	var where := _region_name(data, Npcs.region_of(npc, data))
	if c.item_count(item_id) > 0:
		return "Bring %s to %s in %s (%s)." % [item_name, npc.name, where, left_text]
	var item: Dictionary = data.items.get(item_id, {})
	var sold := func(r: String) -> String:
		return String(merchant_place(data, r, item_id).get("display_name", ""))
	var far := nearest_selling(c, data, region_id, sold)
	if not far.is_empty():
		return "%s needs %s: sold by the %s %s (%d stones), %s." % [npc.name, Text.a(item_name), far["result"], _far_where(c, data, region_id, far), int(item.get("price", 0)), left_text]
	var place := herb_place(c, data, item_id, region_id, today)
	if place != "":
		return "%s needs %s: gather it at %s, %s." % [npc.name, Text.a(item_name), place, left_text]
	return "%s needs %s: %s." % [npc.name, Text.a(item_name), left_text]


## WU-685: the journal's "Asked of you" rows, soonest deadline first: one per open friend request (FriendAid) and open
## commission. Each {"text": "<Name>: <item> (d days left)", "sub": where to get it (may be ""), "held": bool}.
## Requests whose friend is gone or lapsed are skipped. Pure; empty when nothing is asked.
static func asked_of_you(c: CharacterData, data: GameData, people: Dictionary, region_id: String, today: int) -> Array[Dictionary]:
	var keyed: Array = []
	var life := int(FriendAid.rules(data).get("expire_days", 60))
	for id: String in c.friend_aid:
		var npc: CharacterData = people.get(id)
		if npc == null or not npc.alive:
			continue
		var e: Dictionary = c.friend_aid[id]
		var left := life - (today - int(e.get("day", 0)))
		if left < 0:
			continue
		var item_id := String(e.get("item", ""))
		var held := c.item_count(item_id) > 0
		var sub := ""
		if not held:
			sub = source_phrase(c, data, item_id, region_id, today)
			if sub != "":
				sub = sub.substr(0, 1).to_upper() + sub.substr(1) + "."
		keyed.append([left, id, {"text": "%s: %s (%s)" % [npc.name, String(data.items.get(item_id, {}).get("name", item_id)), _days_left_text(left)], "sub": sub, "held": held}])
	for i in c.commissions.size():
		var order: Dictionary = c.commissions[i]
		var item_id := String(order.get("item", ""))
		var count := int(order.get("count", 1))
		var left := Commissions.days_left(order, today)
		var held := c.item_count(item_id) >= count
		keyed.append([left, "~%03d" % i, {"text": "Order: %d %s (%s)" % [count, Items.item_plural(data, item_id, count), _days_left_text(left)],
			"sub": "" if held else Commissions.missing_line(c, data, order, region_id, today), "held": held}])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out: Array[Dictionary] = []
	for k: Array in keyed:
		out.append(k[2])
	return out


static func _days_left_text(days: int) -> String:
	var d := maxi(1, days)
	return "%d day%s left" % [d, "" if d == 1 else "s"]


## GUIDE-327: a practising crafter (nothing crafted yet) who knows no recipe of rank to make hears the nearest way to
## get one: a merchant selling a recipe scroll (this region, then the sect's region, then the nearest by travel days),
## or a friend whose lesson teaches one. "Learn a first recipe: <recipe> from <seller> in <region> (<N> stones)."
## "" when a known recipe is within rank, a craft was made, nothing is on offer, or no profession is practised. Pure.
static func first_recipe_hint(c: CharacterData, data: GameData, region_id: String, favor: Dictionary = {}) -> String:
	if region_id == "" or c.professions.is_empty() or LifeStats.get_stat(c, "items_crafted") > 0:
		return ""
	for prof_id: String in c.professions:
		for recipe_id: String in Alchemy.known_recipes(c, data, prof_id):
			if int(data.recipes[recipe_id].get("min_rank", 0)) <= Professions.rank_of(c, prof_id):
				return ""
	var days_map: Dictionary = _route_day_map(c, data, region_id, -1)["days"]
	var sect_region := Sects.home_region(data, String(c.sect.get("id", ""))) if not c.sect.is_empty() else ""
	var best: Dictionary = {}
	var best_key: Array = []
	var scrolls: Array = data.items.keys()
	scrolls.sort()
	for item_id: String in scrolls:
		var item: Dictionary = data.items[item_id]
		var recipe_id := String(item.get("effects", {}).get("learn_recipe", ""))
		if recipe_id == "" or not data.recipes.has(recipe_id) or Alchemy.knows(c, data, recipe_id):
			continue
		var recipe: Dictionary = data.recipes[recipe_id]
		var prof_id := String(recipe["profession"])
		if not c.professions.has(prof_id) or int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
			continue
		for rid: String in days_map:
			var place := merchant_place(data, rid, item_id)
			if place.is_empty():
				continue
			var key := [0 if rid == region_id else (1 if rid == sect_region else 2), int(days_map[rid]), int(item.get("price", 0)), item_id]
			if best.is_empty() or key < best_key:
				best_key = key
				best = {"text": "%s from %s in %s (%d stones)" % [recipe.get("name", recipe_id), place.get("display_name", "a merchant"), _region_name(data, rid), int(item.get("price", 0))]}
	for npc_id: String in data.npcs:
		var def: Dictionary = data.npcs[npc_id]
		var rid := String(def.get("region", ""))
		if not days_map.has(rid):
			continue
		for lesson: Dictionary in def.get("lessons", []):
			var recipe_id := String(lesson.get("effects", {}).get("learn_recipe", ""))
			if recipe_id == "" or not data.recipes.has(recipe_id) or Alchemy.knows(c, data, recipe_id):
				continue
			var recipe: Dictionary = data.recipes[recipe_id]
			var prof_id := String(recipe["profession"])
			if not c.professions.has(prof_id) or int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id):
				continue
			var need := int(data.family.get("folk_tiers", [])[int(lesson.get("tier", 1))]["min"])
			var key := [0 if rid == region_id else (1 if rid == sect_region else 2), int(days_map[rid]), 1000000 + need, npc_id]
			if best.is_empty() or key < best_key:
				best_key = key
				best = {"text": "%s from %s in %s (favor %d/%d)" % [recipe.get("name", recipe_id), def.get("name", npc_id), _region_name(data, rid), int(favor.get(npc_id, 0)), need]}
	if best.is_empty():
		return ""
	return "Learn a first recipe: %s." % best["text"]


## GUIDE-329: a grade-1 piece must cost at most this share of the stones in hand, and be sold within this many travel days.
const FIRST_GEAR_BUDGET_SHARE := 0.6
const FIRST_GEAR_MAX_DAYS := 2
## GUIDE-329: the odds gain (in 100) some rated fight must show before a first piece of gear is named.
const FIRST_GEAR_MIN_GAIN := 10


## SIM-141: a bag item that fills an empty slot, or beats what the slot holds (higher grade, else a higher stat sum; ties -> lowest id),
## and carries no equip warning (alignment-locked pieces are skipped). Returns {"slot", "item"} per slot, "" item when none. Pure.
static func _equip_pick(c: CharacterData, data: GameData, slot: String) -> String:
	var held := String(c.equipment.get(slot, ""))
	var best := ""
	var ids: Array = data.items.keys()
	ids.sort()
	for item_id: String in ids:
		if Equipment.slot_of(data, item_id) != slot or Equipment.check_equip(c, data, item_id) != "" or Equipment.equip_warning(c, data, item_id) != "" or Items.realm_block(c, data, item_id) != "":
			continue
		if held != "" and _equip_rank(data, item_id) <= _equip_rank(data, held):
			continue
		if best == "" or _equip_rank(data, item_id) > _equip_rank(data, best):
			best = item_id
	return best


static func _equip_rank(data: GameData, item_id: String) -> int:
	var eq: Dictionary = data.items.get(item_id, {}).get("equip", {})
	var total := 0
	for v: Variant in eq.get("stats", {}).values():
		total += int(v)
	return int(eq.get("grade", 1)) * 100000 + total


## SIM-141: "Equip the Wooden Practice Sword from your bag: +3 attack." for the best bag piece (weapon slot first), "" when none.
static func equip_hint(c: CharacterData, data: GameData) -> String:
	for slot: String in Equipment.SLOTS:
		var item_id := _equip_pick(c, data, slot)
		if item_id == "":
			continue
		var stats: Dictionary = data.items[item_id].get("equip", {}).get("stats", {})
		var stat := "defense" if slot == "armor" else "attack"
		if not stats.has(stat) or stats.is_empty():
			stat = ""
			var top := -1
			var keys: Array = stats.keys()
			keys.sort()
			for k: String in keys:
				if int(stats[k]) > top:
					top = int(stats[k])
					stat = k
		var name := String(data.items[item_id].get("name", item_id))
		var line := "Equip the %s from your bag." % name
		if stat != "":
			var full := "Equip the %s from your bag: +%d %s." % [name, int(stats[stat]), stat.replace("_", " ")]
			if full.length() <= SHORT_HINT_CHARS:
				line = full
		return line
	return ""


## SIM-156: "Claim the Cold Iron Saber from the sect treasury (200 contribution): +15 attack." for the best treasury piece
## `c` can claim now that beats the slot's worn piece (same compare as equip_hint), else "Claim the <Manual> from the sect
## treasury (N contribution): it teaches <Art>." for an art `c` lacks (not a faster method: sect_method_hint owns that).
## Keeps the breakthrough pill's contribution in reserve while it is still to claim. "" for rogues or when nothing fits. Pure.
static func sect_treasury_hint(c: CharacterData, data: GameData) -> String:
	if c.is_rogue():
		return ""
	var reserve := 0
	if c.breakthrough_pill == "" and breakthrough_items(c, data).is_empty():
		var pill := sect_pill_entry(c, data)
		if not pill.is_empty():
			reserve = int(pill["cost"])
	var balance := Sects.contribution_balance(c)
	var best_gear := ""
	var manual := ""
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		var cost := int(entry["contribution"])
		if Sects.check_purchase(c, data, item_id) != "" or (reserve > 0 and balance - cost < reserve):
			continue
		var slot := Equipment.slot_of(data, item_id)
		if slot != "":
			if c.item_count(item_id) > 0 or Equipment.equip_warning(c, data, item_id) != "" or Items.realm_block(c, data, item_id) != "":
				continue
			var held := String(c.equipment.get(slot, ""))
			if held != "" and _equip_rank(data, item_id) <= _equip_rank(data, held):
				continue
			if best_gear == "" or _equip_rank(data, item_id) > _equip_rank(data, best_gear):
				best_gear = item_id
			continue
		var tech_id := Items.manual_technique(data, item_id)
		if manual == "" and tech_id != "" and not Techniques.knows(c, tech_id) and c.item_count(item_id) == 0 and not Techniques.is_faster_method(c, data, tech_id):
			manual = item_id
	if best_gear != "":
		var stats: Dictionary = data.items[best_gear].get("equip", {}).get("stats", {})
		var stat := "defense" if Equipment.slot_of(data, best_gear) == "armor" else "attack"
		var line := "Claim the %s from the sect treasury (%d contribution)" % [data.items[best_gear].name, int(Sects.shop_entry(c, data, best_gear)["contribution"])]
		return line + (": +%d %s." % [int(stats[stat]), stat] if stats.has(stat) else ".")
	if manual != "":
		return "Claim the %s from the sect treasury (%d contribution): it teaches %s." % [data.items[manual].name, int(Sects.shop_entry(c, data, manual)["contribution"]), data.techniques[Items.manual_technique(data, manual)].name]
	return ""


const GEAR_BEFORE_GOAL_BELOW := 50  ## SIM-148: a first-gear line whose fight starts under this (in 100) leads the stage goal.


## SIM-148: when a rated gear line ("Buy ... (N stones): Fight 40 -> 60 in 100.") starts a fight below GEAR_BEFORE_GOAL_BELOW
## and sits after the stage goal (the meditate line), it moves to just before it. Pure; `out` unchanged otherwise.
static func _gear_before_goal(out: PackedStringArray, goal: String) -> PackedStringArray:
	var goal_at := out.find(goal) if goal != "" else -1
	if goal_at < 0:
		return out
	var rx := RegEx.create_from_string("^Buy .* stones\\): .* (\\d+) -> (\\d+) in 100\\.$")
	for i in range(goal_at + 1, out.size()):
		var m := rx.search(out[i])
		if m != null and int(m.get_string(1)) < GEAR_BEFORE_GOAL_BELOW:
			var line := out[i]
			out.remove_at(i)
			out.insert(goal_at, line)
			break
	return out


## GUIDE-329: a player with an empty weapon or armour slot hears of a grade-1 piece sold within FIRST_GEAR_MAX_DAYS for
## <= FIRST_GEAR_BUDGET_SHARE of their stones, with a fight the card rates before -> after (in 100), e.g.
## "Buy a Cloth Armor at the Pedlar (20 stones): Bounty: Wolf 35 -> 52 in 100." The odds come from a probe with the piece
## equipped (the player is restored). "" when no slot is empty, nothing is affordable, or no rated fight gains
## FIRST_GEAR_MIN_GAIN. Pure.
static func first_gear_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if region_id == "" or today < 0:
		return ""
	var sig := _memo_signature(c, data, region_id, flags, today, people, favor)
	if _gear_cache_sig == sig:
		return _gear_cache_line
	var line := _first_gear_scan(c, data, region_id, flags, today, people, favor)
	_gear_cache_sig = sig
	_gear_cache_line = line
	return line


## PERF-040: one-entry memos of the two costliest card builders (core stays Node-free; each is a pure memo of a pure function).
static var _gear_cache_sig: String = ""
static var _gear_cache_line: String = ""
static var _pill_near_cache_sig: String = ""
static var _pill_near_cache: Dictionary = {}


## PERF-040: forget every memo (best buy, first gear, near qi pill, fighting hint). Tests that edit `data` in place call it.
static func clear_memos() -> void:
	_best_buy_cache_sig = ""
	_gear_cache_sig = ""
	_pill_near_cache_sig = ""
	_fight_cache_sig = ""
	_untried_cache_sig = ""


## PERF-040: everything a memoised card builder reads: the data instance, region, day, season, the whole character, the
## friends and favour maps and the flags. Any change misses the cache.
static func _memo_signature(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int, people: Dictionary, favor: Dictionary) -> String:
	return "%d|%s|%d|%d|%s|%d|%d|%d" % [data.get_instance_id(), region_id, today, int(flags.get("_today", -1)), _season_in(flags), c.to_dict().hash(), flags.hash() ^ (people.hash() * 31), favor.hash()]


## PERF-045: `shortlist` false is the old full scan (every offer rated with a full fair_fights), kept for the test.
static func _first_gear_scan(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int, people: Dictionary, favor: Dictionary, shortlist: bool = true) -> String:
	var stones := c.item_count("spirit_stone")
	var days_map: Dictionary = _route_day_map(c, data, region_id, -1)["days"]
	var season := _season_in(flags)
	var offers: Array[Dictionary] = []
	for item_id: String in data.items:
		var slot := Equipment.slot_of(data, item_id)
		if slot == "" or String(c.equipment.get(slot, "")) != "" or _equip_pick(c, data, slot) != "":  # SIM-141
			continue
		if int(data.items[item_id].get("equip", {}).get("grade", 1)) != 1:
			continue
		var best: Dictionary = {}
		for rid: String in days_map:
			if int(days_map[rid]) > FIRST_GEAR_MAX_DAYS:
				continue
			var place := merchant_place(data, rid, item_id)
			if place.is_empty() or not seller_open(place, flags):
				continue
			var price := _place_price(c, data, rid, item_id, place, season)
			if float(price) > float(stones) * FIRST_GEAR_BUDGET_SHARE:
				continue
			if best.is_empty() or [int(days_map[rid]), price] < [int(best["days"]), int(best["price"])]:
				best = {"item": item_id, "slot": slot, "region": rid, "days": int(days_map[rid]), "price": price, "seller": String(place.get("display_name", "a merchant"))}
		if not best.is_empty():
			offers.append(best)
	if offers.is_empty():
		return ""
	var base := fair_fights(c, data, flags, today, region_id, people, favor)
	if shortlist:
		offers = _first_gear_shortlist(c, data, offers, base)  # PERF-045
	var winner: Dictionary = {}
	# PERF-043: offers whose piece gives the same combat stats rate the same fights, so each stat block is rated once.
	var rated_by_stats: Dictionary = {}
	for offer: Dictionary in offers:
		var probe: Dictionary = c.equipment.duplicate()
		probe[offer["slot"]] = offer["item"]
		var stats_key := String(_with_probe(c, "equipment", probe, func() -> Variant: return Combat.rating_key(c, data)))
		if not rated_by_stats.has(stats_key):
			rated_by_stats[stats_key] = _with_probe(c, "equipment", probe, func() -> Variant: return fair_fights(c, data, flags, today, region_id, people, favor))
		var after: Array = rated_by_stats[stats_key]
		for f: Dictionary in after:
			var foe: Dictionary = data.enemies.get(String(f.get("enemy_id", "")), {})
			if foe.is_empty():
				continue
			var before := -1.0
			for b: Dictionary in base:
				if String(b.get("enemy_id", "")) == String(f["enemy_id"]) and String(b.get("kind", "")) == String(f.get("kind", "")):
					before = float(b["chance"])
			if before < 0.0:
				before = float(Combat.win_chance(c, data, foe))
			var gain := roundi(float(f["chance"]) * 100.0) - roundi(before * 100.0)
			if gain >= FIRST_GEAR_MIN_GAIN and (winner.is_empty() or gain > int(winner["gain"])):
				winner = {"offer": offer, "fight": String(f.get("short", "")) if String(f.get("short", "")) != "" else String(f.get("label", "")), "before": roundi(before * 100.0), "after": roundi(float(f["chance"]) * 100.0), "gain": gain}
	if winner.is_empty():
		return ""
	var o: Dictionary = winner["offer"]
	var where := "" if String(o["region"]) == region_id else " in %s" % _region_name(data, String(o["region"]))
	return "Buy %s at %s%s (%d stones): %s %d -> %d in 100." % [Text.a(String(data.items[o["item"]].get("name", o["item"]))), o["seller"], where, int(o["price"]), winner["fight"], winner["before"], winner["after"]]


## SIM-130: a rogue (no sect armoury, no stipend; SIM-288: sect members too, see below) with an empty weapon slot hears of the cheapest grade-1 weapon a merchant within
## FIRST_GEAR_MAX_DAYS sells for at most STARTER_GEAR_MAX_PRICE stones, once they hold that many: the rated first-gear line when it
## exists, else "Buy a Wooden Practice Sword at Village Smithy (25 stones): it adds 3 attack." "" otherwise. Pure.
const STARTER_GEAR_MAX_PRICE := 30
## SIM-288: a sect member (no rogue shopping trips) hears only of a weapon sold in the current region (0 route days) that costs
## at most SECT_GEAR_STONE_SHARE of their stones and at most SECT_GEAR_MAX_PRICE stones.
const SECT_GEAR_STONE_SHARE := 0.75
const SECT_GEAR_MAX_PRICE := 80
static func starter_gear_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, today: int = -1, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if region_id == "" or today < 0 or String(c.equipment.get("weapon", "")) != "" or _equip_pick(c, data, "weapon") != "":  # SIM-141
		return ""
	var rogue := c.is_rogue()
	var rated := first_gear_hint(c, data, region_id, flags, today, people, favor)
	if rated != "":
		return rated
	var stones := c.item_count("spirit_stone")
	var days_map: Dictionary = _route_day_map(c, data, region_id, -1)["days"]
	var season := _season_in(flags)
	var best: Dictionary = {}
	var ids: Array = data.items.keys()
	ids.sort()
	for item_id: String in ids:
		if Equipment.slot_of(data, item_id) != "weapon" or int(data.items[item_id].get("equip", {}).get("grade", 1)) != 1:
			continue
		for rid: String in days_map:
			if int(days_map[rid]) > (FIRST_GEAR_MAX_DAYS if rogue else 0):
				continue
			var place := merchant_place(data, rid, item_id)
			if place.is_empty() or not seller_open(place, flags):
				continue
			var price := _place_price(c, data, rid, item_id, place, season)
			if rogue and (price > stones or price > STARTER_GEAR_MAX_PRICE):
				continue
			if not rogue and (float(price) > float(stones) * SECT_GEAR_STONE_SHARE or price > SECT_GEAR_MAX_PRICE):
				continue
			if best.is_empty() or [price, int(days_map[rid])] < [int(best["price"]), int(best["days"])]:
				best = {"item": item_id, "region": rid, "days": int(days_map[rid]), "price": price, "seller": String(place.get("display_name", "a merchant"))}
	if best.is_empty():
		return ""
	var o_item: Dictionary = data.items[best["item"]]
	var where := "" if String(best["region"]) == region_id else " in %s" % _region_name(data, String(best["region"]))
	var attack := int(o_item.get("equip", {}).get("stats", {}).get("attack", 0))
	return "Buy %s at %s%s (%d stones): it adds %d attack." % [Text.a(String(o_item.get("name", best["item"]))), best["seller"], where, int(best["price"]), attack]


## PERF-045: the pre-PERF-045 full scan, uncached; only tests call it.
static func _first_gear_full(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, today: int, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	return _first_gear_scan(c, data, region_id, flags, today, people, favor, false)


## PERF-045: offers the full rating still has to look at. Each offer's probe is rated against only the foes already in `base`
## with Combat.QUICK_SAMPLES (a prefix of the full rating's rng stream); offers whose quick gain on some foe is within
## FIRST_GEAR_QUICK_SLACK of FIRST_GEAR_MIN_GAIN are kept, best first, at most FIRST_GEAR_FULL_RATE of them, back in offer order.
const FIRST_GEAR_QUICK_SLACK := 10
const FIRST_GEAR_FULL_RATE := 4
## SIM-122: the shortlist rates only the foes already in `base` (the fair fights without the piece). A piece that only helps
## against a foe the piece itself makes fair is not shortlisted; the card ignores it on purpose, because the line must name a
## fight the player already sees on the card, and the shortlist stays cheap (PERF-045). A test pins this.
static func _first_gear_shortlist(c: CharacterData, data: GameData, offers: Array[Dictionary], base: Array[Dictionary]) -> Array[Dictionary]:
	var foes: Array[Dictionary] = []
	var before_quick: Array[float] = []
	for b: Dictionary in base:
		var foe: Dictionary = data.enemies.get(String(b.get("enemy_id", "")), {})
		if foe.is_empty():
			continue
		foes.append(foe)
		before_quick.append(Combat.win_chance(c, data, foe, Combat.QUICK_SAMPLES))
	var scored: Array = []
	var by_stats: Dictionary = {}
	for i in offers.size():
		var probe: Dictionary = c.equipment.duplicate()
		probe[offers[i]["slot"]] = offers[i]["item"]
		var stats_key := String(_with_probe(c, "equipment", probe, func() -> Variant: return Combat.rating_key(c, data)))
		if not by_stats.has(stats_key):
			by_stats[stats_key] = _with_probe(c, "equipment", probe, func() -> Variant:
				var best_gain := -100
				for j in foes.size():
					var after_q := Combat.win_chance(c, data, foes[j], Combat.QUICK_SAMPLES)
					best_gain = maxi(best_gain, roundi(after_q * 100.0) - roundi(before_quick[j] * 100.0))
				return best_gain)
		var gain: int = by_stats[stats_key]
		if gain >= FIRST_GEAR_MIN_GAIN - FIRST_GEAR_QUICK_SLACK:
			scored.append([gain, i])
	scored.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	var keep: Array[int] = []
	for k in mini(FIRST_GEAR_FULL_RATE, scored.size()):
		keep.append(int(scored[k][1]))
	keep.sort()
	var out: Array[Dictionary] = []
	for idx: int in keep:
		out.append(offers[idx])
	return out


## GUIDE-309: while the next stage is STAGE_GOAL_MIN_DAYS+ days of meditation away (the quiet half-year), the best never-done
## activity gets a slot right after the friends block: a craft with ingredients in the bag first, then a secret realm that
## is open now and affordable. "" once both are done, with a near stage, a mortal, or when nothing qualifies. Pure.
static func quiet_first_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	if c.realm_index < 1 or today < 0 or stage_goal_hint(c, data, region_id, flags) == "":
		return ""
	if LifeStats.get_stat(c, "items_crafted") == 0:
		for recipe_id: String in craftable_now(c, data):
			var place := workshop_place(data, region_id)
			var recipe_name := String(data.recipes[recipe_id].get("name", recipe_id))
			return "You have what %s needs: craft it at %s." % [recipe_name, place if place != "" else "a workshop"]
		var gather := first_craft_gather_hint(c, data, region_id, today)  # GUIDE-323
		if gather != "":
			return gather
		var first_recipe := first_recipe_hint(c, data, region_id, favor)  # GUIDE-327
		if first_recipe != "":
			return first_recipe
	if LifeStats.get_stat(c, "realm_floors_cleared") == 0:
		var realm_ids: Array = data.secret_realms.keys()
		realm_ids.sort()
		for realm_id: String in realm_ids:
			var def: Dictionary = data.secret_realms[realm_id]
			if SecretRealms.admits(c, data, def) and SecretRealms.is_open(def, today):
				var line := _secret_realm_line(c, data, def, region_id, today)
				if line != "":
					return line
	var first_gear := first_gear_hint(c, data, region_id, flags, today, people, favor)  # GUIDE-329
	if first_gear != "":
		return first_gear
	if not Techniques.knows_kind(c, data, "combat"):  # GUIDE-321: no style learned in year 1: point to the cheapest teacher or manual
		var teacher := style_teacher(c, people, data, region_id, favor, today, flags)
		if teacher.is_empty() or int(teacher.get("days", 0)) <= QUIET_TEACHER_MAX_DAYS:  # GUIDE-332: a far teacher yields to the next candidate
			var style_line := fighting_hint(c, data, region_id, people, favor, flags, today)
			if style_line != "":
				return style_line
	elif not _any_practised(c, data):  # GUIDE-314: then the first practice level, for any learned fighting style
		return practice_hint(c, data, region_id, today, flags, true)
	var sell_line := quiet_sell_hint(c, data, region_id, people, flags, today)  # GUIDE-332
	if sell_line != "":
		return sell_line
	var sit := friend_meditation_hint(c, data, people, favor, flags, region_id, today)
	if sit != "":
		return sit
	return friend_invite_hint(c, data, people, favor, flags, region_id, today)


## GUIDE-332: a quiet-year sell line needs crafted goods worth at least this many stones.
const QUIET_SELL_MIN := 20
## GUIDE-332: a quiet-year style teacher further than this many days away is skipped.
const QUIET_TEACHER_MAX_DAYS := 6


## GUIDE-332: ids of items some crafting recipe makes (its output or great output).
static func crafted_item_ids(data: GameData) -> Dictionary:
	var out := {}
	for rid: String in data.recipes:
		for key: String in ["output", "great_output"]:
			var item_id := String(data.recipes[rid].get(key, {}).get("item", ""))
			if item_id != "":
				out[item_id] = true
	return out


## GUIDE-332: "Sell your 3 Qi Gathering Pills at Herb Stall for about 45 stones." Crafted goods (items some recipe makes) in
## the bag, minus what an open order, friend request or sect mission needs, sold at the best merchant here or one road away;
## "" until something was crafted or when the total is under QUIET_SELL_MIN stones. Pure.
static func quiet_sell_hint(c: CharacterData, data: GameData, region_id: String, people: Dictionary, flags: Dictionary, today: int) -> String:
	if region_id == "" or not data.regions.has(region_id) or LifeStats.get_stat(c, "items_crafted") < 1:
		return ""
	var keep := sell_keep(c, data, flags)
	var crafted := crafted_item_ids(data)
	for id: String in c.friend_aid:
		var item_id := String(c.friend_aid[id].get("item", ""))
		if item_id != "":
			keep[item_id] = int(keep.get(item_id, 0)) + 1
	var regions: Array = [region_id]
	var near: Dictionary = _route_day_map(c, data, region_id, 1)["days"]
	var near_ids: Array = near.keys()
	near_ids.sort()
	for rid: String in near_ids:
		if rid != region_id and int(near[rid]) <= 1 and data.regions.has(rid):
			regions.append(rid)
	var season := Calendar.season_of(today) if today >= 0 else ""
	var best_total := 0
	var best_line := ""
	for rid: String in regions:
		for place: Dictionary in data.regions[rid].get("places", []):
			if String(place.get("type", "")) != "merchant":
				continue
			var ids: Array = Items.buyback_ids(c, data, place.get("stock_tags", []), place.get("buy_tags", []))
			ids = ids.filter(func(id: String) -> bool:
				return crafted.has(id) and Items.material_value(data, id) >= 0.0 and not c.equipment.values().has(id) and not c.readied_talismans.has(id) \
					and float(data.items[id].get("effects", {}).get("breakthrough_bonus", 0.0)) <= 0.0)
			var total := 0
			var count := 0
			var top := ""
			var kinds := 0
			for id: String in ids:
				var held := c.item_count(id) - int(keep.get(id, 0))
				if held <= 0:
					continue
				kinds += 1
				total += Items.sell_price(data, id, season) * held
				count += held
				if top == "" or Items.sell_price(data, id, season) * held > Items.sell_price(data, top, season) * (c.item_count(top) - int(keep.get(top, 0))):
					top = id
			if total < QUIET_SELL_MIN or total <= best_total:
				continue
			var what := "crafted goods"
			if kinds == 1 and top != "":
				what = "%d %s" % [count, Items.item_plural(data, top, count)]
			var where := String(place.get("display_name", "a merchant"))
			if rid != region_id:
				where += " in %s" % _region_name(data, rid)
			best_total = total
			best_line = "Sell your %s at %s for about %d stones." % [what, where, total]
	return best_line


## SECT-059: days within which an event is named by `coming_up_hint`.
const COMING_UP_DAYS := 60
## SECT-061: the monthly lecture is named only this close, and not when a year-end/outing/contest is within COMING_UP_BIG_DAYS.
const COMING_UP_LECTURE_DAYS := 7
const COMING_UP_BIG_DAYS := 30
const COMING_UP_MAX_CHARS := 80
## GUIDE-322: a secret realm is named in the coming-up line this many days before it opens.
## GUIDE-325: an open realm closing within this many days leads the coming-up line.
const CLOSING_SOON_DAYS := 7
const SECRET_REALM_NAMED_DAYS := SecretRealms.NOTICE_DAYS


## SECT-059: "Coming up: the year-end gathering at Azure Cloud Hall in 12 days." The nearest dated event within
## COMING_UP_DAYS the player can take part in (lecture day, outing, contest month, year-end gathering, the next season's
## tasks, a Friend+ birthday, a secret realm opening). "" when `quiet_card` is false (a stronger line is already on the card)
## or nothing is near. Every date comes from the event's own system. Pure.
static func coming_up_hint(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, favor: Dictionary = {}, quiet_card: bool = true) -> String:
	if not quiet_card:
		return ""
	var ev := coming_up_event(c, data, people, flags, region_id, today, favor)
	return String(ev.get("line", ""))


## WU-671: the nearest event `coming_up_hint` names, as {"day", "days", "text", "line"} (`text` = the event, `line` = the
## card line), or {} when nothing is near. The calendar opens on `day`. Pure.
static func coming_up_event(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, favor: Dictionary = {}) -> Dictionary:
	if today < 0:
		return {}
	var best_days := COMING_UP_DAYS + 1
	var best := ""
	var best_full := false  # GUIDE-322: the event text already carries its own "in N days"
	var hall := ""
	if not c.is_rogue() and data.sects.has(String(c.sect["id"])):
		var hall_name := Sects.hall_name(data, Sects.home_region(data, String(c.sect["id"])), c)
		hall = " at " + hall_name if hall_name != "" else ""
	var d_year := Sects.days_until_year_end(c, data, today)
	var d_outing := Sects.days_until_outing(c, data, today)
	var d_contest := Sects.days_until_contest(c, data, today)
	var d_lecture := Sects.days_until_lecture(c, data, today)
	var big_soon := false
	for d: int in [d_year, d_outing, d_contest]:
		if d >= 1 and d <= COMING_UP_BIG_DAYS:
			big_soon = true
	var events: Array[Array] = [
		[d_year, "the year-end gathering" + hall],
		[d_outing, "the autumn outing" + hall],
		[d_contest, "the %s%s" % [Sects.contest_name(c, data), hall]],
		[Calendar.days_left_in_season(today), "the next season's tasks at the elder"],
	]
	# GUIDE-322: a secret realm that admits the player (opens within 14 days, or open now with nothing cleared) ranks above the lecture
	var realm_ids: Array = data.secret_realms.keys()
	realm_ids.sort()
	var realm_open_line := ""
	var realm_open_left := 0
	for realm_id: String in realm_ids:
		var def: Dictionary = data.secret_realms[realm_id]
		if not SecretRealms.admits(c, data, def):
			continue
		var rname := "the %s" % String(def.get("name", realm_id))
		var rid := String(def.get("region", ""))
		var where := " in " + Exploration.region_name(data, rid) if rid != "" else ""
		var d_open := SecretRealms.days_until_open(def, today)
		if d_open == 0 and SecretRealms.floors_cleared(c, def, today) > 0:
			# GUIDE-326: back for the next floor of a realm already delved
			var back := _next_floor_line(c, data, def, today)
			if back != "":
				events.append([SecretRealms.days_until_close(def, today), back, true])
		elif d_open == 0:
			if big_soon or realm_open_line != "" or realm_open_left > 0:
				continue
			var left := SecretRealms.days_until_close(def, today)
			realm_open_line = "Coming up: %s is open%s for %d more days." % [rname, where, left]
			realm_open_left = left
			if left > CLOSING_SOON_DAYS:  # GUIDE-325: ranked by days left like any event
				events.append([left, realm_open_line.trim_prefix("Coming up: ").trim_suffix("."), true])
				realm_open_line = ""
		elif d_open <= SECRET_REALM_NAMED_DAYS:
			var walk := ""
			if rid != "" and region_id != "" and rid != region_id:
				var w := route_days(c, data, region_id, rid)
				if w > 0:
					walk = " (%d day%s' walk)" % [w, "" if w == 1 else "s"]
			events.append([d_open, "%s opens%s in %s%s" % [rname, where, Calendar.format_rough(d_open), walk], true])
	if d_lecture <= COMING_UP_LECTURE_DAYS and not big_soon:
		events.append([d_lecture, "the sect lecture" + hall])
	var tiers: Array = data.family.get("folk_tiers", [])
	var friend_min := int(tiers[1]["min"]) if tiers.size() > 1 else 40
	for id: String in data.npcs:
		var npc: CharacterData = people.get(id)
		if npc == null or not npc.alive or int(favor.get(id, 0)) < friend_min:
			continue
		events.append([Folk.days_to_birthday(npc, data, today), "%s's birthday" % npc.name])
	for event: Array in events:
		var days := int(event[0])
		if days < 1 or days >= best_days:
			continue
		best_days = days
		best = String(event[1])
		best_full = event.size() > 2
	if realm_open_line != "" and (best == "" or best_days > 1):
		return {"day": today + 1, "days": maxi(realm_open_left, 1), "text": realm_open_line.trim_prefix("Coming up: ").trim_suffix("."), "line": realm_open_line}
	if best == "":
		return {}
	var line := "Coming up: %s in %s." % [best, Calendar.format_rough(best_days)]
	if best_full:
		line = "Coming up: %s." % best
	if line.length() > COMING_UP_MAX_CHARS and best.contains(" at "):
		line = "Coming up: %s in %s." % [best.get_slice(" at ", 0), Calendar.format_rough(best_days)]
	return {"day": today + best_days, "days": best_days, "text": best, "line": line}


## GUIDE-335: the next-floor line of the first open realm `c` has already delved, only when its guardian is fair. "" otherwise. Pure.
static func open_next_floor_line(c: CharacterData, data: GameData, today: int) -> String:
	var realm_ids: Array = data.secret_realms.keys()
	realm_ids.sort()
	for realm_id: String in realm_ids:
		var def: Dictionary = data.secret_realms[realm_id]
		if not (SecretRealms.admits(c, data, def) and SecretRealms.is_open(def, today)) or SecretRealms.floors_cleared(c, def, today) == 0:
			continue
		var back := _next_floor_line(c, data, def, today)
		if back != "" and not back.contains(" is beyond you"):
			return back
	return ""


## GUIDE-326: the guardian odds (in 100) at which the next-floor line names the fight, and the stage window it suggests.
const SECRET_FLOOR_FAIR_PERCENT := 40
const SECRET_FLOOR_STAGE_DAYS := 20


## GUIDE-326: "Floor 2 of the Verdant Remnant: the Remnant Poacher (Risky 52), 12 days left" for an open realm whose next
## floor is unclaimed and the guardian is rated >= SECRET_FLOOR_FAIR_PERCENT in 100; below that, the cheapest way to raise
## the odds (a stage within SECRET_FLOOR_STAGE_DAYS of qi, else a fighting style to practise) or when it comes back. "" when
## the realm is closed, every floor is cleared or `c` is not admitted. Pure.
static func _next_floor_line(c: CharacterData, data: GameData, def: Dictionary, today: int) -> String:
	if not SecretRealms.is_open(def, today) or not SecretRealms.admits(c, data, def):
		return ""
	var floor_def := SecretRealms.next_floor(c, def, today)
	if floor_def.is_empty():
		return ""
	var left := SecretRealms.days_until_close(def, today)
	var rname := "the %s" % String(def.get("name", ""))
	var floor_no := SecretRealms.floors_cleared(c, def, today) + 1
	var gid := String(floor_def.get("guardian", ""))
	var foe: Dictionary = data.enemies.get(gid, {})
	var chance := Combat.win_chance(c, data, foe) if not foe.is_empty() else 1.0
	var pct := roundi(chance * 100.0)
	if pct >= SECRET_FLOOR_FAIR_PERCENT:
		var who := "%s (%s %d), " % [Combat.foe_name(foe), Combat.odds_word(chance), pct] if not foe.is_empty() else ""
		return "Floor %d of %s: %s%s left" % [floor_no, rname, who, Calendar.format_duration(left)]
	var head := "Floor %d of %s is beyond you (%s %d)" % [floor_no, rname, Combat.odds_word(chance), pct]
	var stage_days := Cultivation.days_to_next_stage(c, data)
	if stage_days > 0 and stage_days <= SECRET_FLOOR_STAGE_DAYS and _can_grow_stage(c, data):
		return "%s: grow a stage first" % head
	var best := _best_unmastered_combat(c, data)
	if best != "":
		return "%s: practise %s" % [head, data.techniques[best].name]
	return "%s; it comes back in %d years" % [head, int(def.get("period_years", 0))]


## SECT-059: true when every line is a goal, meditation or fight line (nothing stronger for the player to do).
static func _quiet_card(out: PackedStringArray) -> bool:
	for line in out:
		if not (line.begins_with("Gather ") or line.begins_with("You are ready to break through") or line.begins_with("You stand at the peak") \
				or line.begins_with("Easy fight") or line.begins_with("Fair fight") or line.begins_with("Hunting:")):
			return false
	return true


## GUIDE-314/316: true once any known fighting style (kind "combat", as `Techniques.practice_pick` considers) has reached level 2.
static func _any_practised(c: CharacterData, data: GameData) -> bool:
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def != null and def.kind == "combat" and Techniques.level(c, tech_id) >= 2:
			return true
	return false


## GUIDE-311: "Invite <name> into the <sect>[ in <region>]: you would train together" for the first named friend
## (npcs.json order) FriendInvite offers and the sect would accept, else (GUIDE-312) the waiting line of the friend with the
## highest favor. "" for rogues or nobody. Pure.
static func friend_invite_hint(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, flags: Dictionary, region_id: String, today: int = 0) -> String:
	if c.is_rogue() or people.is_empty():
		return ""
	for id: String in data.npcs:
		var npc: CharacterData = people.get(id)
		if npc == null or not FriendInvite.offered(c, data, flags, npc, int(favor.get(id, 0))):
			continue
		if FriendInvite.decline_reason(c, data, npc) != "":
			continue
		var sect_name := String(data.sects[String(c.sect["id"])].name)
		var where := Npcs.region_of(npc, data)
		var at := "" if where == "" or where == region_id else " in " + Exploration.region_name(data, where)
		return "Invite %s into the %s%s: you would train together" % [npc.name, sect_name, at]
	var best := ""
	var best_favor := -1
	var cand := FriendInvite.invite_candidate(c, data, flags, people, favor)  # GUIDE-315: the grow-closer line speaks for them
	var cand_line := grow_closer_hint(c, data, people, region_id, favor, flags, today) if cand != "" else ""
	if not cand_line.contains("so they would join"):
		cand_line = ""
	for id: String in data.npcs:  # GUIDE-312: nobody can be invited yet: say what the best friend waits for
		var friend: CharacterData = people.get(id)
		var f := int(favor.get(id, 0))
		if friend == null or f <= best_favor or (id == cand and cand_line.contains(friend.name)):
			continue
		var wait := FriendInvite.waiting_reason(c, data, flags, friend, f)
		if wait != "":
			best = wait
			best_favor = f
	return best


## GUIDE-306: "<Name> (<realm>) here would spar with you: ..." for the first bout, when someone here (a friend or sect-mate at
## the hall, within a realm of you) passes Mentorship.check_spar. "" once the player has sparred, or with nobody here.
static func first_spar_hint(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, region_id: String, today: int, flags: Dictionary = {}) -> String:
	if _has_sparred(c):
		return ""
	var partner := _region_people(c, data, people, favor, region_id, today, "spar", flags)
	if partner.is_empty():
		return ""
	var npc: CharacterData = partner[0]
	var style := _best_unmastered_combat(c, data)
	var terms := Mentorship.spar_terms(data)
	if style != "" and int(terms["practice_days"]) > 0:
		var again := ", every %s" % Calendar.format_duration(int(terms["cooldown_days"]))
		if int(terms["cooldown_days"]) == 7:
			again = ", once a week"
		return "%s (%s) here would spar with you: a %s bout trains %s like %s of practice%s." % [npc.name, data.realms[npc.realm_index].name, Calendar.format_duration(int(terms["days"])), data.techniques[style].name, Calendar.format_duration(int(terms["practice_days"])), again]
	return "%s (%s) here would spar with you: a friendly bout trains your techniques." % [npc.name, data.realms[npc.realm_index].name]


## Recipe ids (data order) the character could refine this moment (GUIDE-017).
static func craftable_now(c: CharacterData, data: GameData) -> PackedStringArray:
	var out: PackedStringArray = []
	for recipe_id: String in data.recipes:
		if Alchemy.check(c, data, recipe_id) == "":
			out.append(recipe_id)
	return out


## A crafter hears an ingredient grows in this region (GUIDE-042): the first
## recipe (data order) of a profession taken up, known and within rank but not
## craftable now, with an ingredient short in the pack that a gather place here
## offers. When nothing here does, the same look at the regions a short walk away
## (GUIDE-046, data order). Any realm and day (a crafter can start as a Mortal).
## Recipes of a craft at CRAFT_HINT_MAX_RANK or above are skipped (GUIDE-049).
## "" otherwise.
## `today >= 0` skips herbs that are out of season that day (GUIDE-048).
static func herb_here_hint(c: CharacterData, data: GameData, region_id: String, today: int = -1) -> String:
	if region_id == "":
		return ""
	if not craftable_now(c, data).is_empty():
		return ""
	var season := Calendar.season_of(today) if today >= 0 else ""
	var text := _herb_hint_in(c, data, region_id, false, season)
	if text != "":
		return text
	for other: String in data.regions:
		if other != region_id and Exploration.is_nearby(data, region_id, other):
			text = _herb_hint_in(c, data, other, true, season)
			if text != "":
				return text
	return ""


## The herb hint for the gather places of `grow_region`; `away` adds where it is.
static func _herb_hint_in(c: CharacterData, data: GameData, grow_region: String, away: bool, season: String = "") -> String:
	var here := _gatherable_items(c, data, grow_region, season)
	if here.is_empty():
		return ""
	for recipe_id: String in data.recipes:
		var recipe: Dictionary = data.recipes[recipe_id]
		var prof_id := String(recipe["profession"])
		if not c.professions.has(prof_id) or not Alchemy.knows(c, data, recipe_id):
			continue
		if int(recipe.get("min_rank", 0)) > Professions.rank_of(c, prof_id) or Professions.rank_of(c, prof_id) >= CRAFT_HINT_MAX_RANK:
			continue
		for item_id: String in recipe["ingredients"]:
			if not here.has(item_id) or c.item_count(item_id) >= int(recipe["ingredients"][item_id]):
				continue
			var item_name := String(data.items[item_id].get("name", item_id))
			var text := ""
			if away:
				text = "%s grows at %s in %s, a short walk away: gather it to refine %s" % [item_name, here[item_id], _region_name(data, grow_region), String(recipe.get("name", recipe_id))]
			else:
				text = "%s grows at %s: gather it to refine %s" % [item_name, here[item_id], String(recipe.get("name", recipe_id))]
			var margin := Alchemy.recipe_margin(data, recipe_id)
			if int(margin["value"]) > int(margin["cost"]):
				return text + " (it sells for more than the ingredients cost)."
			return text + "."
	return ""


## {item_id: place display_name} for what the gather places of `region_id` can yield
## for `c` (the first place in data order wins). `season` ("" = any) skips entries
## that do not grow in it.
static func _gatherable_items(c: CharacterData, data: GameData, region_id: String, season: String = "") -> Dictionary:
	var out := {}
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(place.get("type", "")) != "gather":
			continue
		for entry: Dictionary in Exploration.gather_table_for(c, data, place.get("gather_table", [])):
			var item_id := String(entry.get("item", ""))
			if item_id != "" and not out.has(item_id) and Exploration.in_season(entry, season):
				out[item_id] = String(place.get("display_name", "a gather site"))
	return out


## The display name of the gather place in `region_id` that yields `item_id` for `c` (in season
## today when `today >= 0`), "" when none does (WU-306).
static func gather_place_for(c: CharacterData, data: GameData, region_id: String, item_id: String, today: int = -1) -> String:
	var season := Calendar.season_of(today) if today >= 0 else ""
	return String(_gatherable_items(c, data, region_id, season).get(item_id, ""))


## Where `item_id` can be gathered (WU-206): the display name of the first gather
## place offering it, the current region first, then the rest in data order; a place
## in another region reads "<place> in <Region>". With `today >= 0` in-season places
## win; one that only grows it out of season reads "<place> (in <Season>)" (GUIDE-048).
## "" if no gather place yields it for `c`.
static func herb_place(c: CharacterData, data: GameData, item_id: String, region_id: String, today: int = -1) -> String:
	var order: Array = []
	if region_id != "":
		order.append(region_id)
	order.append_array(data.regions.keys())
	var season := Calendar.season_of(today) if today >= 0 else ""
	for rid: String in order:
		var here := _gatherable_items(c, data, rid, season)
		if here.has(item_id):
			return _place_in(data, String(here[item_id]), rid, region_id, "")
	if season == "":
		return ""
	var best_text := ""
	var best_wait := 99
	for rid: String in order:
		for place: Dictionary in data.regions.get(rid, {}).get("places", []):
			if String(place.get("type", "")) != "gather":
				continue
			for entry: Dictionary in Exploration.gather_table_for(c, data, place.get("gather_table", [])):
				if String(entry.get("item", "")) != item_id:
					continue
				var wait := 98
				var when := ""
				for s: Variant in entry.get("seasons", []):
					var w := _seasons_until(season, String(s))
					if w < wait:
						wait = w
						when = String(s).capitalize()
				if wait < best_wait:
					best_wait = wait
					best_text = _place_in(data, String(place.get("display_name", "a gather site")), rid, region_id, when)
	return best_text


## Seasons from `from` (Calendar.season_of's capitalised name) until `to` (data's lowercase name);
## 0 when it is that season now, 99 for an unknown name (GUIDE-051).
static func _seasons_until(from: String, to: String) -> int:
	var names := ["spring", "summer", "autumn", "winter"]
	var a := names.find(from.to_lower())
	var b := names.find(to.to_lower())
	if a < 0 or b < 0:
		return 99
	return (b - a + 4) % 4


## True when `item_id` can be had near `region_id` (PROF-009): a gather place there yields it
## in season (`today >= 0`; any season otherwise), or a merchant in `region_id` or a region one
## route away stocks it (PROF-011); with `region_id` "" a merchant in any region counts.
static func available_nearby(c: CharacterData, data: GameData, item_id: String, region_id: String, today: int = -1, local_only: bool = false) -> bool:
	var season := Calendar.season_of(today) if today >= 0 else ""
	if _gatherable_items(c, data, region_id, season).has(item_id):
		return true
	return merchant_sells_nearby(data, item_id, region_id, local_only, today)


## True when a merchant in `region_id` or a region one route away stocks `item_id` (any region when "").
## With `local_only` (GUIDE-178) only `region_id` itself counts.
static func merchant_sells_nearby(data: GameData, item_id: String, region_id: String, local_only: bool = false, today: int = -1) -> bool:
	var item: Dictionary = data.items.get(item_id, {})
	for rid: String in data.regions:
		if region_id != "" and (rid != region_id if local_only else not Exploration.is_nearby(data, region_id, rid)):
			continue
		for p: Dictionary in data.regions[rid].get("places", []):
			# MARKET-002: a stall that is only open some days is not a dependable local source.
			if String(p.get("type", "")) == "merchant" and not p.has("open_days") and Items.merchant_sells(data, item, p.get("stock_tags", []), int(p.get("max_price", 0)), today):
				return true
	return false


## "grows at <place>" for herbs, "found at <place>" for other gatherables (WU-201, WU-206),
## "sold by merchants" when nothing is gathered but some merchant stocks it (GUIDE-052); "" otherwise.
static func source_phrase(c: CharacterData, data: GameData, item_id: String, region_id: String, today: int = -1) -> String:
	var place := herb_place(c, data, item_id, region_id, today)
	if place != "":
		var verb := "grows at" if (data.items.get(item_id, {}).get("tags", []) as Array).has("herb") else "found at"
		return "%s %s" % [verb, place]
	var item: Dictionary = data.items.get(item_id, {})
	for rid: String in data.regions:
		if region_id != "" and not Exploration.is_nearby(data, region_id, rid):
			continue
		for p: Dictionary in data.regions[rid].get("places", []):
			if String(p.get("type", "")) == "merchant" and not p.has("open_days") and Items.merchant_sells(data, item, p.get("stock_tags", []), int(p.get("max_price", 0))):
				return "sold by merchants"
	return ""


static func _place_in(data: GameData, place: String, rid: String, region_id: String, when: String) -> String:
	var text := place
	if rid != region_id:
		text += " in " + _region_name(data, rid)
	if when != "":
		text += " (in %s)" % when
	return text


## "<Workshop> in <Region>": the current region's first workshop, else the first
## region (data order) with one; "" if none (GUIDE-017).
static func workshop_place(data: GameData, region_id: String) -> String:
	var order: Array = []
	if region_id != "":
		order.append(region_id)
	order.append_array(data.regions.keys())
	for rid: String in order:
		for place: Dictionary in data.regions.get(rid, {}).get("places", []):
			if String(place.get("type", "")) == "workshop":
				return "%s in %s" % [place.get("display_name", "the workshop"), _region_name(data, rid)]
	return ""


static func _has_sparred(c: CharacterData) -> bool:
	for key: String in c.npc_action_days:
		if key.begins_with("spar:"):
			return true
	return false


## NPCs in `region_id` who pass Mentorship.check_pointers ("pointers") or
## check_spar ("spar") right now, highest favor first (then id).
static func _region_people(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, region_id: String, today: int, kind: String, flags: Dictionary = {}) -> Array[CharacterData]:
	var out: Array[CharacterData] = []
	if region_id == "" or today < 0 or people.is_empty():
		return out
	for npc in Npcs.in_region(people, data, region_id):
		var f := int(favor.get(npc.id, 0))
		var reason := Mentorship.check_pointers(c, npc, f, data, today, region_id, flags) if kind == "pointers" else Mentorship.check_spar(c, npc, f, data, today, flags)
		if reason == "":
			out.append(npc)
	out.sort_custom(func(a: CharacterData, b: CharacterData) -> bool:
		var fa := int(favor.get(a.id, 0))
		var fb := int(favor.get(b.id, 0))
		return fa > fb if fa != fb else a.id < b.id)
	return out


## "<Name> (<realm>) here could point out flaws in your <Tech>." (GUIDE-012).
static func _pointers_hint(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary, region_id: String, today: int, flags: Dictionary = {}) -> String:
	var mentors := _region_people(c, data, people, favor, region_id, today, "pointers", flags)
	if mentors.is_empty():
		return ""
	var npc: CharacterData = mentors[0]
	var tech: TechniqueDef = data.techniques[Mentorship.pointer_technique(c, npc, data)]
	return "%s (%s) here could point out flaws in your %s." % [npc.name, data.realms[npc.realm_index].name, tech.name]


## Breakthrough odds (and pills that help) at a bottleneck, else qi and days to the next stage.
static func _cultivation_hint(c: CharacterData, data: GameData, density: float) -> String:
	if Cultivation.can_attempt_breakthrough(c, data):
		var next: RealmDef = data.realms[c.realm_index + 1]
		var text := "You are ready to break through to %s (%d%% chance). Attempt it at a meditation spot." % [next.name, roundi(Cultivation.breakthrough_chance(c, data) * 100)]
		var pills := breakthrough_items(c, data)
		if not pills.is_empty():
			text += " Using %s first raises the odds." % ", ".join(pills)
		elif c.breakthrough_bonus <= 0.0:
			var source := pill_source_hint(c, data)
			text += " " + source if source != "" else " Breakthrough pills raise the odds."
		if Tribulation.has_tribulation(data, c.realm_index + 1):
			text += " Success calls down a Heavenly Tribulation: ready shield talismans"
			text += ", and steel yourself against a heart demon." if Tribulation.faces_heart_demon(c, data) else "."
		return text
	if Cultivation.is_at_bottleneck(c, data):
		return "You stand at the peak of the highest realm known."
	var needed := maxf(Cultivation.qi_required(c, data) - c.qi, 0.0)
	var rate := Cultivation.qi_per_day(c, data, density)
	var eta := " (about %s of meditation here)" % Calendar.format_duration(ceili(needed / rate)) if rate > 0.0 else ""
	return "Gather %d more qi to reach %s%s." % [ceili(needed), _next_step_name(c, data, "the next stage"), eta]


## Qi density multiplier of the best place to meditate in `region_id`: the region's
## own density times its best meditation spot, or the player's abode there (seclusion).
static func best_qi_in_region(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> Dictionary:
	var region: Dictionary = data.regions.get(region_id, {})
	var base := Exploration.qi_density(data, region_id, flags, -1, c)
	var best := {"region": region_id, "name": "", "density": base}
	for place: Dictionary in region.get("places", []):
		if place.get("type", "") != "meditation":
			continue
		var value := base * float(place.get("qi_density", 1.0))
		if value > float(best["density"]):
			best = {"region": region_id, "name": String(place.get("display_name", "")), "density": value}
	var seclusion := Abodes.seclusion_density(c, data, region_id)
	if seclusion > 0.0 and base * seclusion > float(best["density"]):
		best = {"region": region_id, "name": Abodes.abode_name(data, c.abode), "density": base * seclusion}
	return best


## The best meditation place in any region the player can travel to now (following
## routes whose realm requirement they meet), as {region, name, density}.
static func best_qi_reachable(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> Dictionary:
	var seen := {region_id: true}
	var queue: Array[String] = [region_id]
	var best := {}
	while not queue.is_empty():
		var here: String = queue.pop_front()
		var candidate := best_qi_in_region(c, data, here, flags)
		if best.is_empty() or float(candidate["density"]) > float(best["density"]):
			best = candidate
		for route: Dictionary in Exploration.routes(c, data, here):
			var to: String = route["to"]
			if route["ok"] and not seen.has(to):
				seen[to] = true
				queue.append(to)
	return best


## Warns when the main cultivation method is outgrown (qi gathering has fallen)
## or will be at the next breakthrough, and points at a better one.
static func _method_hint(c: CharacterData, data: GameData) -> String:
	var main_id := Techniques.main_method(c, data)
	var main_def: TechniqueDef = data.techniques.get(main_id)
	if main_def == null or main_def.max_realm == "":
		return ""
	var cap_name: String = data.realms[data.realm_index_of(main_def.max_realm)].name
	if Techniques.is_outgrown(c, data, main_id):
		var text := "Your %s teaches nothing past %s: qi gathering has fallen to x%s. Switch to a better method (techniques screen)" % [main_def.name, cap_name, String.num(data.method_over_cap_rate, 2)]
		var best := ""
		var best_rate := data.method_over_cap_rate
		for tech_id in c.techniques:
			var def: TechniqueDef = data.techniques.get(tech_id)
			if def == null or not def.is_method() or Techniques.is_outgrown(c, data, tech_id):
				continue
			var rate := Techniques.method_rate_of(c, data, tech_id)
			if rate > best_rate:
				best_rate = rate
				best = def.name
		if best != "":
			return text + " - you know the %s." % best
		text += "."
		var manual := _better_manual(c, data)
		if manual != "":
			text += " " + manual
		return text
	if Cultivation.is_at_bottleneck(c, data) and c.realm_index + 1 > data.realm_index_of(main_def.max_realm):
		return "Your %s stops at %s; find a new one before you break through." % [main_def.name, cap_name]
	return ""


## "Look for the <manual> (<source>)." for a method manual that reaches past the player's realm.
static func _better_manual(c: CharacterData, data: GameData) -> String:
	var ids: Array = data.items.keys()
	ids.sort()
	for item_id in ids:
		for tech: TechniqueDef in data.techniques.values():
			if not tech.is_method() or tech.manual_item != item_id or Techniques.knows(c, tech.id):
				continue
			if tech.max_realm != "" and data.realm_index_of(tech.max_realm) <= c.realm_index:
				continue
			var sources := Items.sources(data, item_id)
			if sources.is_empty():
				continue
			return "Look for the %s (%s)." % [String(data.items[item_id].get("name", item_id)), sources[0]]
	return ""


## A pointer to much better qi elsewhere (>= BETTER_QI_RATIO x the best spot here).
static func _better_qi_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	if region_id == "" or not data.regions.has(region_id):
		return ""
	if Cultivation.is_at_bottleneck(c, data) or Cultivation.can_attempt_breakthrough(c, data):
		return ""
	var here := float(best_qi_in_region(c, data, region_id, flags)["density"])
	var best := best_qi_reachable(c, data, region_id, flags)
	if here <= 0.0 or float(best["density"]) < here * BETTER_QI_RATIO:
		return ""
	var place := String(best["name"])
	if place == "":
		place = "the grounds"
	var where := Exploration.region_name(data, String(best["region"]))
	if String(best["region"]) != region_id:
		var days := route_days(c, data, region_id, String(best["region"]))
		if days > 0:
			where += " (%s away)" % Calendar.format_duration(days)
	return "Meditation at %s in %s gathers qi x%s faster than here." % [place, where, String.num(float(best["density"]) / here, 1)]


## "Base 30% + Foundation Establishment Pill 25% + Fortune 4% = 59%." (percent rounded;
## "(capped at 99%)" when clamped). "" in the final realm.
static func chance_text(c: CharacterData, data: GameData) -> String:
	var terms := Cultivation.chance_breakdown(c, data)
	if terms.is_empty():
		return ""
	var parts: PackedStringArray = []
	var raw := 0.0
	for term in terms:
		var value := float(term["value"])
		raw += value
		var label := String(term["label"]).get_slice(" (", 0) if String(term["label"]).begins_with("Base") else String(term["label"])
		var pct := "%d%%" % roundi(absf(value) * 100)
		parts.append(("%s %s" % [label, pct]) if parts.is_empty() else ("%s %s %s" % ["+" if value >= 0.0 else "-", label, pct]))
	var text := " ".join(parts)
	text += " = %d%%." % roundi(Cultivation.breakthrough_chance(c, data) * 100)
	if raw > 0.99:
		text = text.trim_suffix(".") + " (capped at 99%)."
	elif raw < 0.01:
		text = text.trim_suffix(".") + " (at least 1%)."
	return text


## What a failed breakthrough costs, e.g. "If it fails, you lose 30 percent of
## your qi (about 1,200) and have a 12 in 100 chance of an injury." "" when not
## at the bottleneck, in the final realm, or when the next realm has a
## tribulation (the tribulation screen covers that).
static func breakthrough_risk_text(c: CharacterData, data: GameData) -> String:
	if not Cultivation.can_attempt_breakthrough(c, data) or Tribulation.has_tribulation(data, c.realm_index + 1):
		return ""
	var loss: float = data.realms[c.realm_index + 1].failure_qi_loss
	var text := "If it fails, you lose %d percent of your qi (about %s)" % [roundi(loss * 100), _commas(roundi(c.qi * loss))]
	var injury := roundi(Injuries.chance(c, data, "breakthrough_failure", 1.0, Cultivation.failure_injury_chance(c, data)) * 100)
	if injury > 0:
		text += " and have a %d in 100 chance of an injury" % injury
		var likely := _likeliest_breakthrough_injury(c, data)
		if likely != "":
			text += ", likeliest " + likely
	return text + "."


## SIM-238: odds below this (in 100) at a realm gate are "a long shot" and get a patience line.
const LONG_SHOT_PERCENT := 40


## SIM-238: "A long shot at 24 in 100. A Foundation Establishment Pill (300 stones, you have 79) would make it 49."
## "" unless the next realm is a plain breakthrough with odds under LONG_SHOT_PERCENT and no pill held. With no
## merchant selling a pill: "A long shot at 24 in 100: each failure costs about 180 days."
static func breakthrough_patience_line(c: CharacterData, data: GameData) -> String:
	if not Cultivation.can_attempt_breakthrough(c, data) or Tribulation.has_tribulation(data, c.realm_index + 1):
		return ""
	if c.breakthrough_pill != "" or not breakthrough_items(c, data).is_empty():
		return ""
	var odds := roundi(Cultivation.breakthrough_chance(c, data) * 100)
	if odds >= LONG_SHOT_PERCENT:
		return ""
	var text := "A long shot at %d in 100." % odds
	var pill := next_realm_pill(c, data)
	# SIM-250: a sect member's treasury sells the pill for contribution, which a disciple can actually save.
	var treasury := _treasury_patience_line(c, data, text)
	if treasury != "":
		return treasury
	if not pill.is_empty() and _foundation_pill_region(c, data) != "":
		var bonus := float(pill["effects"]["breakthrough_bonus"])
		c.breakthrough_bonus += bonus
		var better := roundi(Cultivation.breakthrough_chance(c, data) * 100)
		c.breakthrough_bonus -= bonus
		var article := Text.a(String(pill["name"]))
		return "%s %s (%d stones, you have %d) would make it %d." % [text, article.left(1).to_upper() + article.substr(1), int(pill.get("price", 0)), c.item_count("spirit_stone"), better]
	var days := _likeliest_injury_days(c, data)
	if days > 0:
		return "%s: each failure costs about %d days." % [text.trim_suffix("."), days]
	return text


## SIM-250: the treasury variant of the patience line ("" for rogues or when the sect does not sell the pill).
## Rank-gated: "Inner Disciples buy the pill for 250 contribution; it would make it 49." Falls back to the stones line
## (returns "") when that would not be the more useful text.
static func _treasury_patience_line(c: CharacterData, data: GameData, head: String) -> String:
	if c.is_rogue() or Cultivation.is_final_realm(c, data):
		return ""
	var sect: SectDef = data.sects[c.sect["id"]]
	var entry := Sects.best_breakthrough_entry(data, sect.shop, data.realms[c.realm_index + 1].id)
	if entry.is_empty():
		return ""
	var bonus := float(entry["bonus"])
	c.breakthrough_bonus += bonus
	var better := roundi(Cultivation.breakthrough_chance(c, data) * 100)
	c.breakthrough_bonus -= bonus
	var cost := int(entry["cost"])
	var min_rank := int(entry["min_rank"])
	if int(c.sect["rank"]) >= min_rank:
		var line := "%s The treasury's %s (%d contribution, you have %d) would make it %d." % [head, entry["name"], cost, Sects.contribution_balance(c), better]
		if line.length() > 120:
			line = "%s A treasury %s (%d contribution, you have %d) would make it %d." % [head, entry["name"], cost, Sects.contribution_balance(c), better]
		return line
	var rank_name := sect.rank_name(min_rank)
	if not rank_name.ends_with("s"):
		rank_name += "s"
	return "%s %s buy the pill for %d contribution; it would make it %d." % [head, rank_name, cost, better]


## SIM-238: heal days of the heaviest breakthrough_failure injury `c` can roll (0 when none).
static func _likeliest_injury_days(c: CharacterData, data: GameData) -> int:
	var best_id := String(Injuries.likeliest(data, c, "breakthrough_failure").get("id", ""))
	return int(data.injuries.get(best_id, {}).get("heal_days", 0))


## SIM-230: "Qi Deviation (half qi for 180 days)" for the heaviest breakthrough_failure injury `c`'s
## realm can roll (the same min_realm filter as Injuries.roll). "" when it has no qi factor.
static func _likeliest_breakthrough_injury(c: CharacterData, data: GameData) -> String:
	var best_id := String(Injuries.likeliest(data, c, "breakthrough_failure").get("id", ""))
	var def: Dictionary = data.injuries.get(best_id, {})
	var mult := float(def.get("cultivation_mult", 1.0))
	if def.is_empty() or mult >= 1.0:
		return ""
	var factor := "half" if is_equal_approx(mult, 0.5) else ("a quarter of" if is_equal_approx(mult, 0.25) else "%d%% of" % roundi(mult * 100))
	return "%s (%s qi, %d days)" % [def["name"], factor, int(def["heal_days"])]


## Where to get a pill for the NEXT realm that the player is not holding, e.g.
## "A Core Forming Pill (+25%): Sold at Pill Pavilion (Fallen Star Market)." "" when
## one is held or already taken, or none has a known source.
static func pill_source_hint(c: CharacterData, data: GameData) -> String:
	if c.breakthrough_pill != "" or not breakthrough_items(c, data).is_empty():
		return ""
	var best := next_realm_pill(c, data)
	if best.is_empty():
		return ""
	var source := Items.sources(data, String(best["id"]))[0]
	var article := Text.a(String(best["name"]))  # capitalize() turns "Nine-Turn" into "Nine Turn"
	return "%s (+%d%%): %s." % [article.left(1).to_upper() + article.substr(1), roundi(float(best["effects"]["breakthrough_bonus"]) * 100), source]


## The cheapest breakthrough item (with a known buyable source) for the next
## realm, or {} in the final realm or when there is none.
static func next_realm_pill(c: CharacterData, data: GameData) -> Dictionary:
	if Cultivation.is_final_realm(c, data):
		return {}
	var next_id: String = data.realms[c.realm_index + 1].id
	var best: Dictionary = {}
	for item: Dictionary in data.items.values():
		var effects: Dictionary = item.get("effects", {})
		if String(effects.get("breakthrough_realm", "")) != next_id or float(effects.get("breakthrough_bonus", 0.0)) <= 0.0:
			continue
		if Items.sources(data, String(item["id"]))[0] == "Found exploring":
			continue
		if best.is_empty() or int(item.get("price", 0)) < int(best.get("price", 0)):
			best = item
	return best


## GUIDE-126: the qi pill `c` could buy with spare stones in `region_id`: {item_id, name, merchant, price, count, days}
## (days of meditation per pill here), or {} when nothing fits. Keeps the next realm pill's price and QI_BUY_KEEP.
static func qi_pill_offer(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, rate_region: String = "") -> Dictionary:
	if not data.regions.has(region_id) or c.realm_index < 1 or Cultivation.is_at_bottleneck(c, data):
		return {}
	var reserve := next_realm_pill_price(c, data) if _pill_goal_applies(c, data) and not sect_pill_claimable(c, data) else 0
	if c.artifact_lives >= 0 and c.artifact_lives <= LOW_ARTIFACT_LIVES:
		reserve += CreationArtifact.recharge_cost(c, data)  # GUIDE-147
	reserve += armor_hint_price(c, data, region_id, flags)  # GUIDE-150
	var spare := c.item_count("spirit_stone") - reserve - QI_BUY_KEEP
	if spare <= 0:
		return {}
	var room := Cultivation.qi_to_bottleneck(c, data)
	var best := {}
	var best_ratio := 0.0
	var stall_best := {}
	var stall_ratio := 0.0
	var today := int(flags.get("_today", -1))
	# SHOP-004: festival goods must still be in season on the day the player would arrive.
	var arrival := today
	if today >= 0 and rate_region != "" and rate_region != region_id:
		arrival = today + maxi(0, route_days(c, data, rate_region, region_id))
	for place: Dictionary in data.regions[region_id].get("places", []):
		if String(place.get("type", "")) != "merchant":
			continue
		var open := seller_open(place, flags)
		if not open and today < 0:
			continue
		for item_id: String in data.items:
			var item: Dictionary = data.items[item_id]
			var qi := Cultivation.fixed_qi(c, data, float(item.get("effects", {}).get("qi", 0.0)))
			if qi <= 0.0 or qi > room or not item_id.ends_with("_pill") or not Items.feeds_cultivation(data, item_id) or Items.realm_block(c, data, item_id) != "" or not Items.merchant_sells(data, item, place.get("stock_tags", []), int(place.get("max_price", 0)), arrival):
				continue
			var price := _place_price(c, data, region_id, item_id, place, _season_in(flags))
			if price > spare:
				continue
			if open and qi / price > best_ratio:
				best_ratio = qi / price
				best = {"item_id": item_id, "name": String(item["name"]), "merchant": String(place.get("display_name", "merchant")), "keeper": String(place.get("keeper", "")), "price": price, "qi": qi}
			elif not open and qi / price > stall_ratio:
				stall_ratio = qi / price
				stall_best = {"item_id": item_id, "name": String(item["name"]), "merchant": String(place.get("display_name", "merchant")), "keeper": String(place.get("keeper", "")), "price": price, "qi": qi, "when": _market_when(place, today)}
	# MARKET-006: a closed market-day stall as the only seller: still named, with its next market day.
	if best.is_empty():
		best = stall_best
	if best.is_empty():
		return {}
	var count := mini(spare / int(best["price"]), int(room / float(best["qi"])))
	var rate := Cultivation.qi_per_day(c, data, float(best_qi_in_region(c, data, region_id if rate_region == "" else rate_region, flags)["density"]))
	if count < 1 or rate <= 0.0:
		return {}
	best["count"] = count
	best["days"] = maxi(1, ceili(float(best["qi"]) / rate))
	best["qi_per_stone"] = float(best["qi"]) / float(best["price"])  # GUIDE-251
	best["qi_total"] = float(best["qi"]) * count
	best.erase("qi")
	return best


## GUIDE-208: `qi_pill_offer` for `region_id`, else for the nearest region within reach (like the heal hint). The offer
## gains `region_id`, `region_name` and `where` (" in <Region> (<days>...)") for a far one; meditation days stay those of `region_id`.
static func qi_pill_offer_near(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> Dictionary:
	var sig := _memo_signature(c, data, region_id, flags, -1, {}, {})  # PERF-040
	if _pill_near_cache_sig == sig:
		return _pill_near_cache.duplicate(true)
	var offer := _qi_pill_offer_near_scan(c, data, region_id, flags)
	_pill_near_cache_sig = sig
	_pill_near_cache = offer.duplicate(true)
	return offer


static func _qi_pill_offer_near_scan(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> Dictionary:
	var here := qi_pill_offer(c, data, region_id, flags)
	var far_list := best_selling_within(c, data, region_id, func(r: String) -> String:
		return "x" if r != region_id and not qi_pill_offer(c, data, r, flags, region_id).is_empty() else "")
	if far_list.is_empty():
		return here
	# GUIDE-253: every market in reach competes; the best qi after the round trip's lost meditation wins.
	var rate := Cultivation.qi_per_day(c, data, float(best_qi_in_region(c, data, region_id, flags)["density"]))
	var offer := {}
	var far := {}
	var best_net := -INF
	for cand: Dictionary in far_list:
		var o := qi_pill_offer(c, data, String(cand["region_id"]), flags, region_id)
		var net := float(o["qi_total"]) - 2.0 * float(cand["days"]) * rate
		if net > best_net:
			best_net = net
			offer = o
			far = cand
	# GUIDE-251: the far market wins only when its net qi beats the local pill by a margin.
	if not here.is_empty() and best_net < float(here["qi_total"]) * FAR_PILL_MARGIN:
		return here
	offer["region_id"] = far["region_id"]
	offer["where"] = _far_where(c, data, region_id, far)
	return offer


## GUIDE-253: every region within `max_hops` routes (`region_id` included) where `pick.call(region_id) -> String` is non-empty,
## nearest first, each {region_id, region_name, days, result} like `nearest_selling`.
static func best_selling_within(c: CharacterData, data: GameData, region_id: String, pick: Callable, max_hops: int = NEAREST_HOPS) -> Array[Dictionary]:
	var map := _route_day_map(c, data, region_id, max_hops)
	var best_days: Dictionary = map["days"]
	var out: Array[Dictionary] = []
	for r: String in map["order"]:
		var result: String = pick.call(r)
		if result != "":
			out.append({"region_id": r, "region_name": Exploration.region_name(data, r), "days": int(best_days[r]), "result": result})
	return out


## GUIDE-131: the qi `count` of `item_id` can add before the realm's bottleneck stops qi.
static func usable_qi(c: CharacterData, data: GameData, item_id: String, count: int = 1) -> float:
	var qi := Cultivation.fixed_qi(c, data, float(data.items.get(item_id, {}).get("effects", {}).get("qi", 0.0)))
	return minf(qi * count, Cultivation.qi_to_bottleneck(c, data))


## Shop price of the next realm's breakthrough pill, 0 when there is none.
static func next_realm_pill_price(c: CharacterData, data: GameData) -> int:
	return int(next_realm_pill(c, data).get("price", 0))


## "Save for a Foundation Establishment Pill (+25 percent): ..." in the last three stages of
## any cultivation realm while no pill is held or taken; "" otherwise.
## GUIDE-155: when c cannot afford the pill and `region_id` has a buyer, adds what selling loot there would bring.
## REVIEW: `today` is the world day (GameClock.total_days); the months-of-work clause needs it (seasons, omens and bounty
## cooldowns are keyed on it, not on c.age_days) and is left out when it is unknown (-1).
static func pill_saving_goal(c: CharacterData, data: GameData, region_id: String = "", flags: Dictionary = {}, today: int = -1) -> String:
	if not _pill_goal_applies(c, data):
		return ""
	var pill := next_realm_pill(c, data)
	if pill.is_empty() or not Items.sources(data, String(pill["id"]))[0].begins_with("Sold at"):
		return ""
	var price := int(pill.get("price", 0))
	var stones := c.item_count("spirit_stone")
	var have := "you can afford it now" if stones >= price else "you have %d" % stones
	var line := "Save for %s (+%d percent): %d stones, %s. %s." % [Text.a(String(pill["name"])), roundi(float(pill["effects"]["breakthrough_bonus"]) * 100), price, have, Items.sources(data, String(pill["id"]))[0]]
	if stones < price:
		var offer := sell_offer(c, data, region_id, flags)
		if not offer.is_empty():
			line += " Selling your materials would bring about %d." % int(offer["total"])
		line += _pill_months_clause(c, data, region_id, flags, price - stones, today)
	return line + sect_pill_rank_clause(c, data)


## SIM-159: " At the best pay here (Headman Zhou, 4.5 stones a day) that is about 22 months of work." for the stones
## still missing; "" with no region or no paying row here. Months are 30 days.
static func _pill_months_clause(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, missing: int, today: int) -> String:
	if region_id == "" or missing <= 0 or today < 0:
		return ""
	var wages: Array[Dictionary] = []
	for r: Dictionary in Earnings.earning_options(c, data, flags, region_id, today):
		if String(r["kind"]) != "bounty":
			wages.append(r)
	var board := Earnings.bounty_cooldown_rate(c, data, region_id, today)
	if wages.is_empty() or float(wages[0]["per_day"]) <= 0.0:
		if board <= 0.5:
			return ""
		var only := maxi(1, ceili(float(missing) / (board * 30.0)))
		return " At the bounty board (about %d a day) that is about %d month%s of work." % [roundi(board), only, "" if only == 1 else "s"]
	var per_day := float(wages[0]["per_day"])
	var total := per_day + (board if board > 0.5 else 0.0)
	var months := maxi(1, ceili(float(missing) / (total * 30.0)))
	var board_part := " plus the bounty board (about %d a day)" % roundi(board) if board > 0.5 else ""
	return " At the best pay here (%s, %.1f stones a day)%s that is about %d month%s of work." % [String(wages[0]["place"]), per_day, board_part, months, "" if months == 1 else "s"]


## " As Inner Disciple you could claim it for 250 contribution." when the sect treasury sells the next
## realm's pill but c's rank is too low; "" otherwise.
static func sect_pill_rank_clause(c: CharacterData, data: GameData) -> String:
	var entry := sect_pill_entry(c, data)
	if entry.is_empty() or int(c.sect.get("rank", 0)) >= int(entry["min_rank"]):
		return ""
	var rank_def: Dictionary = (data.sects[c.sect["id"]] as SectDef).ranks[int(entry["min_rank"])]
	var gate := String(rank_def.get("min_realm", ""))
	if gate != "" and data.realm_index_of(gate) > c.realm_index:
		return ""
	var claim := " As %s you could claim it for %d contribution" % [(data.sects[c.sect["id"]] as SectDef).rank_name(int(entry["min_rank"])), int(entry["cost"])]
	# GUIDE-197: the next rank's trial is hopeless, so the claim is not near.
	if int(entry["min_rank"]) == Sects.next_rank(c, data) and _trial_hopeless(c, data):
		return claim + ", once you can pass the rank's trial."
	return claim + "."


## GUIDE-197: true when the next rank asks a trial and the odds of passing it are below 20 percent.
static func _trial_hopeless(c: CharacterData, data: GameData) -> bool:
	if c.is_rogue() or not Sects.needs_trial(c, data):
		return false
	var odds := trial_odds(c, data)
	return odds >= 0.0 and odds < 0.2


## GUIDE-197: a sect member whose duty is met, with contribution to spare and the next rank's contribution reached
## (or no next rank), needs no mission nudge.
static func _mission_hint_rich(c: CharacterData, data: GameData) -> bool:
	if c.is_rogue() or Sects.duty_progress(c) < Sects.monthly_duty(c, data):
		return false
	var balance := Sects.contribution_balance(c)
	if balance < MISSION_HINT_RICH:
		return false
	var rank := Sects.next_rank(c, data)
	if rank < 0:
		return true
	var need := int((data.sects[c.sect["id"]] as SectDef).ranks[rank].get("contribution", 0))
	return balance >= need


## GUIDE-132: {item_id, name, bonus, cost, min_rank} of the best breakthrough pill for the next realm in `c`'s sect
## shop (highest breakthrough_bonus, then cheapest), whatever c's rank; {} for rogues or when the shop has none.
static func sect_pill_entry(c: CharacterData, data: GameData) -> Dictionary:
	if c.is_rogue() or Cultivation.is_final_realm(c, data):
		return {}
	return Sects.best_breakthrough_entry(data, Sects.shop_items(c, data), data.realms[c.realm_index + 1].id)


## "Claim a Foundation Establishment Pill (+25 percent) from the sect treasury: 250 contribution, you have 1730."
## when `_pill_goal_applies` and c's rank reaches the entry's min_rank; "" otherwise.
static func sect_pill_claim(c: CharacterData, data: GameData) -> String:
	if not _pill_goal_applies(c, data):
		return ""
	var entry := sect_pill_entry(c, data)
	if entry.is_empty() or int(c.sect.get("rank", 0)) < int(entry["min_rank"]):
		return ""
	var balance := Sects.contribution_balance(c)
	var have := "you can claim it now" if balance >= int(entry["cost"]) else "you have %d" % balance
	return "Claim %s (+%d percent) from the sect treasury: %d contribution, %s." % [Text.a(String(entry["name"])), roundi(float(entry["bonus"]) * 100), int(entry["cost"]), have]


## GUIDE-137: true when `sect_pill_claim` shows a claim and the contribution balance already covers its cost.
static func sect_pill_claimable(c: CharacterData, data: GameData) -> bool:
	if sect_pill_claim(c, data) == "":
		return false
	return Sects.contribution_balance(c) >= int(sect_pill_entry(c, data)["cost"])


## True in the last three stages of a cultivation realm while no breakthrough pill is held or taken.
static func _pill_goal_applies(c: CharacterData, data: GameData) -> bool:
	if c.realm_index < 1 or Cultivation.is_final_realm(c, data):
		return false
	return c.stage >= data.realms[c.realm_index].stage_count() - 3 and c.breakthrough_pill == "" and breakthrough_items(c, data).is_empty()


## GUIDE-036: where to get the next realm's pill when no shop sells one (so "Save for" is silent):
## a recipe that makes it, else an auction lot, else "". One line.
static func pill_source_goal(c: CharacterData, data: GameData) -> String:
	if not _pill_goal_applies(c, data) or pill_saving_goal(c, data) != "":
		return ""
	var next_id: String = data.realms[c.realm_index + 1].id
	var pills: Array = []
	for item: Dictionary in data.items.values():
		var effects: Dictionary = item.get("effects", {})
		if String(effects.get("breakthrough_realm", "")) == next_id and float(effects.get("breakthrough_bonus", 0.0)) > 0.0:
			pills.append(item)
	pills.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["id"]) < String(b["id"]))
	var realm_name: String = data.realms[c.realm_index + 1].name
	for item: Dictionary in pills:
		for recipe: Dictionary in data.recipes.values():
			if String(recipe.get("output", {}).get("item", "")) != String(item["id"]):
				continue
			if c.professions.has(String(recipe.get("profession", ""))):
				return "Brew %s for %s (Alchemist)." % [Text.a(String(item["name"])), realm_name]
			return "Find an alchemist to brew %s for %s." % [Text.a(String(item["name"])), realm_name]
	for item: Dictionary in pills:
		for house: Dictionary in data.auction_houses.values():
			for lot: Dictionary in house.get("lot_table", []):
				if String(lot.get("item", "")) == String(item["id"]):
					var region: Dictionary = data.regions.get(String(house.get("region", "")), {})
					return "Bid for %s at the %s auction." % [Text.a(String(item["name"])), String(region.get("name", house.get("name", "")))]
	return ""


## Names of held items whose effects add a breakthrough bonus and can be used
## now (a realm-tied pill only before its own breakthrough, one per attempt).
static func breakthrough_items(c: CharacterData, data: GameData) -> PackedStringArray:
	var names: PackedStringArray = []
	for item_id in c.inventory:
		if _usable_breakthrough_item(c, data, item_id):
			names.append(String(data.items[item_id]["name"]))
	names.sort()
	return names


## Ids of the same items as `breakthrough_items`, sorted by name.
static func breakthrough_item_ids(c: CharacterData, data: GameData) -> PackedStringArray:
	var ids: Array = []
	for item_id in c.inventory:
		if _usable_breakthrough_item(c, data, item_id):
			ids.append(String(item_id))
	ids.sort_custom(func(a: String, b: String) -> bool: return String(data.items[a]["name"]) < String(data.items[b]["name"]))
	return PackedStringArray(ids)


static func _usable_breakthrough_item(c: CharacterData, data: GameData, item_id: String) -> bool:
	var effects: Dictionary = data.items.get(item_id, {}).get("effects", {})
	return c.item_count(item_id) > 0 and float(effects.get("breakthrough_bonus", 0.0)) > 0.0 and Effects.check(c, data, effects) == ""


## GUIDE-107: where the nearest sect hall is: "at the <Hall> here", "at the <Hall> in <Region> (...)", or "at a sect hall".
static func _hall_where(c: CharacterData, data: GameData, region_id: String) -> String:
	if region_id == "":
		return "at a sect hall"
	var pick := func(r: String) -> String: return Sects.hall_name(data, r, c)
	var far := nearest_selling(c, data, region_id, pick)
	if far.is_empty():
		return "at a sect hall"
	if int(far["days"]) == 0:
		return "at the %s here" % far["result"]
	return "at the %s %s" % [far["result"], _far_where(c, data, region_id, far)]


## Rogues: which sects would take them. Members: contribution to the next rank.
static func _sect_hint(c: CharacterData, data: GameData, region_id: String = "", today: int = 0, flags: Dictionary = {}, people: Dictionary = {}) -> String:
	if c.is_rogue():
		var open: PackedStringArray = []
		for sect: SectDef in data.sects.values():
			if Sects.check_join(c, data, sect.id)["ok"]:
				open.append(sect.name)
		if c.realm_index == 0:
			return _mortal_sect_hint(c, data, open)
		if open.is_empty():
			return ""
		var where := _hall_where(c, data, region_id)
		# GUIDE-175: say what the most generous open sect gives its members.
		var best: SectDef = null
		for sect: SectDef in data.sects.values():
			if sect.name in open and (best == null or sect.cultivation_bonus > best.cultivation_bonus):
				best = sect
		var perks := Sects.membership_perks(c, data, best.id)
		if perks.is_empty():
			return "As a rogue cultivator you could join %s %s." % [" or ".join(open), where]
		# GUIDE-182: lead with the perks so the HUD's hint cap keeps them.
		var line := "Join %s %s: members %s." % [best.name, where, Text.join_and(perks)]
		var others: PackedStringArray = []
		for n: String in open:
			if n != best.name:
				others.append(n)
		if not others.is_empty():
			line += " %s would also take you." % " or ".join(others)
		return line
	var sect: SectDef = data.sects[c.sect["id"]]
	var rank := int(c.sect["rank"])
	if rank + 1 >= sect.ranks.size():
		return ""
	var pays := _stipend_clause(data, sect.ranks[rank + 1].get("stipend", {}))
	if Sects.check_promotion(c, data) == "":
		# GUIDE-121: the odds come early; what the rank pays comes last.
		var pays_sentence := ""
		if pays != "":
			pays_sentence = " The rank pays %s." % pays.trim_prefix(" (it pays ").trim_suffix(")")
		var face := _trial_face(c, data)
		if face == "":
			return "The trial for %s is open. Attempt it %s.%s" % [sect.rank_name(rank + 1), _hall_where(c, data, region_id), pays_sentence]
		var lever := _trial_lever(c, data, region_id)
		if lever != "":
			# GUIDE-169: lead with what to do, so the HUD's hint cap keeps the advice.
			var source := _trial_lever_source(c, data, region_id) if _thin_defence_missing(c, data) != "" else ""
			return "The %s trial is too hard for now: %s first%s. It is open %s; you face %s, and a loss only injures you.%s" % [sect.rank_name(rank + 1), lever, source, _hall_where(c, data, region_id), _trial_foe(c, data), pays_sentence]
		return "The trial for %s is open %s: %s.%s%s" % [sect.rank_name(rank + 1), _hall_where(c, data, region_id), face, _trial_advice(c, data, region_id), pays_sentence]
	var realm_label := _rank_realm_gap(c, data, sect.ranks[rank + 1])
	if Sects.next_by_contest(c, data):  # SECT-050: contribution does not matter, the outer contest decides
		var first_foe := ""
		var foes: Array = sect.contest.get("foes", [])
		if not foes.is_empty() and data.enemies.has(String(foes[0])):
			first_foe = " It opens against %s." % String(data.enemies[String(foes[0])]["name"])
		var realm_first := "Reach %s, then w" % realm_label if realm_label != "" else "W"
		return "%sin the outer-sect contest (%s) to become %s%s.%s%s" % [realm_first, Sects.contest_month_name(c, data), sect.rank_name(rank + 1), pays, first_foe, contest_reach_clause(c, data, region_id, today, flags, people)]
	var need := int(sect.ranks[rank + 1].get("contribution", 0)) - int(c.sect["contribution"])
	if need <= 0 and realm_label != "":
		return "Reach %s to become %s (you have the contribution)%s." % [realm_label, sect.rank_name(rank + 1), pays]
	var realm_clause := " and reach %s" % realm_label if realm_label != "" else ""
	return "Earn %d more sect contribution (missions, duties)%s to become %s%s." % [maxi(need, 0), realm_clause, sect.rank_name(rank + 1), pays]


## GUIDE-141: the realm (with stage when the rank asks for one) a rank needs that `c` has not reached, or "".
static func _rank_realm_gap(c: CharacterData, data: GameData, rank_def: Dictionary) -> String:
	var min_realm := data.realm_index_of(String(rank_def.get("min_realm", "mortal")))
	var min_stage := int(rank_def.get("min_stage", 0)) if min_realm > 0 else 0
	if c.realm_index > min_realm or (c.realm_index == min_realm and c.stage >= min_stage):
		return ""
	return data.realms[min_realm].stage_label(min_stage) if min_stage > 0 else data.realms[min_realm].name


## GUIDE-085: the chance of winning the open sect trial, or -1.0 when no trial is open to `c`.
## Sects.trial_opponent is a non-lethal spar, so a loss only injures.
static func trial_odds(c: CharacterData, data: GameData) -> float:
	if Sects.check_promotion(c, data) != "":
		return -1.0
	var enemy_id := Sects.trial_enemy(c, data)
	if enemy_id == "":
		return -1.0
	return Combat.win_chance(c, data, Sects.trial_foe(c, data))


## GUIDE-092: the chance of winning `enemy` with `c`'s injuries healed, or -1.0 when `c` has none.
static func odds_unhurt(c: CharacterData, data: GameData, enemy: Dictionary) -> float:
	if c.injuries.is_empty():
		return -1.0
	return float(_with_probe(c, "injuries", {}, func() -> Variant: return Combat.win_chance(c, data, enemy)))


## GUIDE-121: "you face the X (Even, 80 in 100)", or "" when no trial is open.
static func _trial_face(c: CharacterData, data: GameData) -> String:
	var who := _trial_foe(c, data)
	return "" if who == "" else "you face " + who


## GUIDE-154: "the X (Even, 80 in 100)", or "" when no trial is open.
static func _trial_foe(c: CharacterData, data: GameData) -> String:
	var chance := trial_odds(c, data)
	if chance < 0.0:
		return ""
	var enemy: Dictionary = data.enemies[Sects.trial_enemy(c, data)]
	return "the %s (%s, %d in 100)" % [enemy.get("name", ""), Combat.label_for_chance(chance), roundi(chance * 100.0)]


## GUIDE-169: the action that would improve a too-hard trial ("practise Iron Fist to level 5 (now 2) or grow a stage"),
## without "first" or the thin-defence source (`_trial_lever_source`). "" when the odds are >= 0.5, an injury or a
## practice payoff explains them, or nothing is left to do.
static func _trial_lever(c: CharacterData, data: GameData, region_id: String = "") -> String:
	var chance := trial_odds(c, data)
	if chance < 0.0 or chance >= 0.5:
		return ""
	if odds_unhurt(c, data, Sects.trial_foe(c, data)) >= 0.5:
		return ""
	if not trial_practice_payoff(c, data).is_empty():
		return ""
	if _thin_defence_missing(c, data) != "":
		# GUIDE-152: the real lever is the missing defence, not another stage.
		return _thin_defence_missing(c, data)
	var can_practise := Techniques.knows_kind(c, data, "combat") and _best_unmastered_combat(c, data) != ""
	var can_grow := _can_grow_stage(c, data)
	var target := _practice_target_text(c, data, _best_unmastered_combat(c, data)) if can_practise else ""
	var practise_name := "practise"
	if target != "":
		practise_name = "practise %s%s" % [data.techniques[_best_unmastered_combat(c, data)].name, target]
	elif Techniques.knows_kind(c, data, "combat") and _body_art_below_typical(c, data) != "":
		# GUIDE-164: the combat style is at its typical level; the body art is the lever.
		var body_id := _body_art_below_typical(c, data)
		practise_name = "practise %s%s" % [data.techniques[body_id].name, _practice_target_text(c, data, body_id)]
		can_practise = true
	if not Techniques.knows_kind(c, data, "combat"):
		# GUIDE-159: nothing to practise; the lever is learning a combat technique.
		var manual := first_combat_manual(c, data, region_id)
		var lever := "learn a combat technique"
		if not manual.is_empty():
			lever += " such as %s" % data.techniques[manual["technique"]].name
		return lever + " or grow a stage" if can_grow else lever
	if can_practise and can_grow:
		return practise_name + " or grow a stage"
	if can_grow:
		return "grow a stage"
	if can_practise:
		return practise_name
	return ""


## SIM-207: true in odd weeks of the year (day index / 7), when the art-lag line sits below the season and friend lines.
static func art_lag_odd_week(today: int) -> bool:
	return (today / Calendar.DAYS_PER_WEEK) % 2 == 1


## SIM-199: "Your Stone Skin Tempering is Lv 1; a Foundation cultivator usually holds Lv 3 (about 40 days of practice)."
## for the quickest-to-fix lagging art (see Techniques.lagging_arts); " Iron Fist lags too." when a second lags. "" for mortals.
static func art_lag_hint(c: CharacterData, data: GameData) -> String:
	if c.realm_index <= 0:
		return ""
	var rows := Techniques.lagging_arts(c, data)
	if rows.is_empty():
		return ""
	var row: Dictionary = rows[0]
	var realm_name: String = data.realms[c.realm_index].name
	var line := "Your %s is Lv %d; a %s cultivator usually holds Lv %d (about %s of practice)." % [
		data.techniques[String(row["id"])].name, int(row["level"]), realm_name, int(row["target"]),
		Calendar.format_duration_rough(int(row["days"]))]
	line += " Practise it on the Techniques screen."  # SIM-259: the line names its action
	if rows.size() > 1:
		var tail := " %s lags too." % data.techniques[String(rows[1]["id"])].name
		if line.length() + tail.length() <= 140:
			line += tail
	return line


## SIM-201: in the last two Qi Refining layers with no armour worn, "Before Foundation: save for an Iron Scale Armor
## (80 stones here; you have 37)." (or "buy" once affordable), naming the cheapest armour sold in `region_id`. "" otherwise.
static func armour_before_foundation_hint(c: CharacterData, data: GameData, region_id: String) -> String:
	if c.realm_index != THIN_DEFENCE_REALM - 1 or region_id == "":
		return ""
	if c.stage < data.realms[c.realm_index].stage_names.size() - 2 or String(c.equipment.get("armor", "")) != "":
		return ""
	var best := ""
	var best_price := 0
	for item_id: String in data.items:
		if Equipment.slot_of(data, item_id) != "armor" or merchant_selling(data, region_id, item_id) == "":
			continue
		var price := merchant_price(c, data, region_id, item_id)
		if best == "" or price < best_price or (price == best_price and Equipment.defense_of(data, item_id) > Equipment.defense_of(data, best)):
			best = item_id
			best_price = price
	if best == "":
		return ""
	var name := String(data.items[best].name)
	var stones := c.item_count("spirit_stone")
	return "Before Foundation: %s %s %s (%d stones here; you have %d)." % ["buy" if stones >= best_price else "save for", "an" if name.substr(0, 1).to_lower() in "aeiou" else "a", name, best_price, stones]


## SIM-223: `armour_before_foundation_hint`, and when the piece is out of reach how far off it is and the best earning
## step here (Earnings' top row): "Before Foundation: save for a Padded Jacket (60 stones, short 25; errands
## for Headman Zhou pay ~5 a day)." No earning row known -> no clause. Longer than 110 chars -> no clause. Affordable ->
## the SIM-201 text unchanged.
static func armour_saving_line(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}) -> String:
	var base := armour_before_foundation_hint(c, data, region_id)
	if not base.contains("save for") or today < 0:
		return base
	var rows := Earnings.earning_options(c, data, flags, region_id, today)
	var step := ""
	for r: Dictionary in rows:
		if float(r["per_day"]) <= 0.0 or bool(r.get("once", false)):
			continue
		var n := maxi(1, roundi(float(r["per_day"])))
		match String(r["kind"]):
			"chore":
				step = "errands for %s pay ~%d a day" % [String(r["place"]), n]
			"gather":
				step = "gathering pays ~%d a day" % n
			"fishing":
				step = "fishing pays ~%d a day" % n
			"mission":
				step = "a sect mission pays ~%d a day" % n
			_:
				continue
		break
	if step == "":
		return base
	# "(80 stones here; you have 37)." -> "(80 stones, short 43; <step>)."
	var open := base.rfind(" stones here; you have ")
	var paren := base.rfind("(")
	if open < 0 or paren < 0:
		return base
	var price := int(base.substr(paren + 1, open - paren - 1))
	var have := c.item_count("spirit_stone")
	var line := base.substr(0, paren) + "(%d stones, short %d; %s)." % [price, price - have, step]
	return line if line.length() <= 110 else base


## SIM-190: the bounty win chance a hunt must reach for `bounty_lever` to count it "suits you" (Risky or better).
const BOUNTY_LEVER_FLOOR := 0.45


## SIM-190: when no bounty posted in `region_id` suits `c` (none at >= 45 in 100), the cheapest affordable weapon or
## armour from a shop in the region that lifts one to that line: "An Iron Sword (Village Smithy, 41 stones) puts the
## Salt Road Captain at 55 in 100". Tries one item, then a weapon plus an armour ("An X and a Y (Shop, 88 stones) ...").
## "" when a bounty already suits, nothing is posted, or no gear within the purse is enough. Pure.
static func bounty_lever(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	var foes: Array[Dictionary] = []
	for b: Dictionary in Bounties.offers(c, data, today, region_id):
		var enemy: Dictionary = data.enemies.get(String(b["enemy"]), {})
		if enemy.is_empty():
			continue
		if Combat.win_chance(c, data, enemy) >= BOUNTY_LEVER_FLOOR:
			return ""
		foes.append(enemy)
	if foes.is_empty():
		return ""
	var stones := c.item_count("spirit_stone")
	var by_slot := {"weapon": [], "armor": []}
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("type", "")) != "merchant" or p.has("open_days") or p.has("festival_only"):
			continue
		for item_id: String in data.items:
			var slot := Equipment.slot_of(data, item_id)
			if not by_slot.has(slot) or not Items.merchant_sells(data, data.items[item_id], p.get("stock_tags", []), int(p.get("max_price", 0)), today):
				continue
			var price := _place_price(c, data, region_id, item_id, p)
			if price > stones or not _bounty_gear_upgrade(c, data, item_id):
				continue
			var known := false
			for e: Dictionary in by_slot[slot]:
				known = known or e["id"] == item_id
			if not known:
				by_slot[slot].append({"id": item_id, "price": price, "shop": String(p.get("display_name", "merchant")), "score": _bounty_gear_score(data, item_id)})
	# Keep only the useful ladder per slot: cheaper first, each step must add stats.
	var ladders := {}
	for slot: String in by_slot:
		var rows: Array = by_slot[slot]
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["price"]) < int(b["price"]) or (int(a["price"]) == int(b["price"]) and int(a["score"]) > int(b["score"])))
		var kept: Array[Dictionary] = []
		for r: Dictionary in rows:
			if kept.is_empty() or int(r["score"]) > int(kept[-1]["score"]):
				kept.append(r)
		ladders[slot] = kept
	var singles: Array[Dictionary] = []
	for slot: String in ladders:
		singles.append_array(ladders[slot])
	singles.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["price"]) < int(b["price"]))
	for r: Dictionary in singles:
		var line := _bounty_lever_line(c, data, foes, [r])
		if line != "":
			return line
	var combos: Array[Array] = []
	for w: Dictionary in ladders["weapon"]:
		for a: Dictionary in ladders["armor"]:
			if int(w["price"]) + int(a["price"]) <= stones and w["shop"] == a["shop"]:
				combos.append([w, a])
	combos.sort_custom(func(x: Array, y: Array) -> bool: return int(x[0]["price"]) + int(x[1]["price"]) < int(y[0]["price"]) + int(y[1]["price"]))
	for pair: Array in combos:
		var line := _bounty_lever_line(c, data, foes, pair)
		if line != "":
			return line
	var art_line := _bounty_art_lever(c, data, foes)
	if art_line != "":
		return art_line
	return _bounty_art_lever(c, data, foes, singles)  # SIM-199: one art plus the cheapest piece of gear


## SIM-196: when no gear lifts a posted bounty to the floor, the art to train: a known fighting or body art below the
## level a typical player holds at this realm, raised to it ("Training Stone Skin to Lv 3 puts the X at 55 in 100").
## One art first (cheapest gap first), then all of them together ("Training Iron Fist and Stone Skin to Lv 3 ..."). "" if none.
static func _bounty_art_lever(c: CharacterData, data: GameData, foes: Array[Dictionary], gear_rows: Array[Dictionary] = []) -> String:
	var arts: Array[Dictionary] = []
	for tech_id: String in c.techniques:
		var def: TechniqueDef = data.techniques.get(tech_id)
		if def == null or (def.kind != "combat" and def.kind != "body"):
			continue
		var target := Techniques.typical_level(data, c.realm_index, tech_id)
		if Techniques.level(c, tech_id) < target:
			arts.append({"id": tech_id, "target": target, "gap": target - Techniques.level(c, tech_id)})
	if arts.is_empty():
		return ""
	arts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["gap"]) < int(b["gap"]) or (int(a["gap"]) == int(b["gap"]) and String(a["id"]) < String(b["id"])))
	var tries: Array = []
	for a: Dictionary in arts:
		tries.append([a])
	if arts.size() > 1:
		tries.append(arts)
	var gear_options: Array = gear_rows if not gear_rows.is_empty() else [{}]
	for group: Array in tries:
		for gear: Dictionary in gear_options:
			if not gear_rows.is_empty() and group.size() > 1:
				continue
			var copy := CharacterData.from_dict(c.to_dict())
			var names := PackedStringArray()
			var top := 0
			var days := 0
			for a: Dictionary in group:
				days += Techniques.days_to_level(copy, data, String(a["id"]), int(a["target"]))
				copy.techniques[String(a["id"])]["level"] = int(a["target"])
				names.append(data.techniques[String(a["id"])].name)
				top = maxi(top, int(a["target"]))
			var gear_text := ""
			if not gear.is_empty():
				copy.add_item(String(gear["id"]), 1)
				Equipment.equip(copy, data, String(gear["id"]))
				var gear_name := String(data.items[gear["id"]]["name"])
				var article := "an" if gear_name.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"] else "a"
				gear_text = " and buying %s %s (%d stones)" % [article, gear_name, int(gear["price"])]
			var best := 0.0
			var best_foe := ""
			for enemy: Dictionary in foes:
				var chance := Combat.win_chance(copy, data, enemy)
				if chance > best:
					best = chance
					best_foe = String(enemy.get("name", enemy.get("id", "")))
			if best >= BOUNTY_LEVER_FLOOR:
				var when := "" if gear_text != "" else " (about %s)" % Calendar.format_duration_rough(days)
				return "Training %s to Lv %d%s%s puts the %s at %d in 100" % [" and ".join(names), top, when, gear_text, best_foe, roundi(best * 100.0 / 5.0) * 5]
	return ""


## SIM-190: "<gear> (<shop>, N stones) puts the <foe> at P in 100" when wearing `gear` lifts a foe to the floor, else "".
static func _bounty_lever_line(c: CharacterData, data: GameData, foes: Array[Dictionary], gear: Array) -> String:
	var copy := CharacterData.from_dict(c.to_dict())
	var names := PackedStringArray()
	var total := 0
	for g: Dictionary in gear:
		copy.add_item(String(g["id"]), 1)
		Equipment.equip(copy, data, String(g["id"]))
		names.append(String(data.items[g["id"]]["name"]))
		total += int(g["price"])
	var best := 0.0
	var best_foe := ""
	for enemy: Dictionary in foes:
		var chance := Combat.win_chance(copy, data, enemy)
		if chance > best:
			best = chance
			best_foe = String(enemy.get("name", enemy.get("id", "")))
	if best < BOUNTY_LEVER_FLOOR:
		return ""
	var gear_text := names[0] if names.size() == 1 else "%s and %s" % [names[0], names[1]]
	var article := "An" if gear_text.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"] else "A"
	return "%s %s (%s, %d stones) puts the %s at %d in 100" % [article, gear_text, String(gear[0]["shop"]), total, best_foe, roundi(best * 100.0 / 5.0) * 5]


## SIM-190: the sum of an item's stat bonuses, a crude "how much better" for ladder pruning.
static func _bounty_gear_score(data: GameData, item_id: String) -> int:
	var total := 0
	var stats: Dictionary = data.items.get(item_id, {}).get("equip", {}).get("stats", {})
	for stat: String in stats:
		total += int(stats[stat]) / 10 if stat == "max_hp" else int(stats[stat])
	return total


## SIM-190: true when `item_id` beats what `c` wears in its slot on no stat lower and at least one higher (the shop's rule).
static func _bounty_gear_upgrade(c: CharacterData, data: GameData, item_id: String) -> bool:
	var worn := String(c.equipment.get(Equipment.slot_of(data, item_id), ""))
	var worn_stats: Dictionary = {} if worn == "" else data.items[worn].get("equip", {}).get("stats", {})
	var stats: Dictionary = data.items[item_id].get("equip", {}).get("stats", {})
	var higher := false
	var equip: Dictionary = data.items[item_id].get("equip", {})
	if equip.has("lifespan_drain") or equip.has("alignment_on_first_equip"):
		return false  # a cursed blade is not a shop-counter fix
	for stat: String in ["attack", "defense", "max_hp", "speed"]:
		if int(stats.get(stat, 0)) < int(worn_stats.get(stat, 0)):
			return false
		if int(stats.get(stat, 0)) > int(worn_stats.get(stat, 0)):
			higher = true
	return higher


## GUIDE-152: ": <where to learn the body art>" after the thin-defence lever, "" when it is known or has no source.
static func _trial_lever_source(c: CharacterData, data: GameData, region_id: String = "") -> String:
	if Techniques.knows_kind(c, data, "body"):
		return ""
	# GUIDE-172: at Foundation the thin-defence hint (always shown) already names the treasury manual.
	if c.realm_index == THIN_DEFENCE_REALM and not _body_manual_treasury(c, data).is_empty():
		return ""
	var source := body_manual_source(c, data, region_id)
	return ": " + source if source != "" else ""


## GUIDE-085: a warning when the odds are under even, and what practice would change (starts with a space, "" if none).
static func _trial_advice(c: CharacterData, data: GameData, region_id: String = "") -> String:
	var chance := trial_odds(c, data)
	var line := ""
	if chance < 0.0:
		return line
	if chance < 0.5:
		var unhurt := odds_unhurt(c, data, Sects.trial_foe(c, data))
		if unhurt >= 0.5:
			line += " Your injuries hold you back: healed, you would win about %d in 100." % roundi(unhurt * 100.0)
		else:
			var payoff := trial_practice_payoff(c, data)
			var lever := _trial_lever(c, data, region_id)
			if not payoff.is_empty():
				line += " A loss only injures you." + _payoff_sentence(payoff, not c.injuries.is_empty())
			elif lever == "":
				line += " A loss only injures you. %s" % Sects.trial_advice(c, data)  # SECT-040
			elif _thin_defence_missing(c, data) != "":
				line += " A loss only injures you; %s first%s." % [lever, _trial_lever_source(c, data, region_id)]
			else:
				line += " A loss only injures you; %s first." % lever
	elif chance < 0.7:
		var payoff := trial_practice_payoff(c, data)
		if not payoff.is_empty():
			line += _payoff_sentence(payoff, not c.injuries.is_empty())
	return line


## GUIDE-117: what one more level of the best unmastered combat style would do for the open trial:
## {style, level, days, next} (level = the level reached, next = the win chance then), or {} when there is no such
## style, the trial is not open, or the gain over the unhurt odds is under 0.1.
static func trial_practice_payoff(c: CharacterData, data: GameData) -> Dictionary:
	if trial_odds(c, data) < 0.0:
		return {}
	var style := _best_unmastered_combat(c, data)
	if style == "":
		return {}
	var opponent := Sects.trial_foe(c, data)
	var level_now := Techniques.level(c, style)
	var saved_injuries: Dictionary = c.injuries
	var had_entry := c.techniques.has(style)
	var saved_entry: Variant = c.techniques.get(style)
	c.injuries = {}
	var base := Combat.win_chance(c, data, opponent)
	c.techniques[style] = {"level": level_now + 1, "xp": 0.0}
	var next := Combat.win_chance(c, data, opponent)
	if had_entry:
		c.techniques[style] = saved_entry
	else:
		c.techniques.erase(style)
	c.injuries = saved_injuries
	if next - base < 0.1:
		return {}
	return {"style": style, "style_name": data.techniques[style].name, "level": Techniques.level(c, style) + 1, "days": Techniques.days_to_next(c, data, style), "next": next}


## `injured`: the payoff is rated unhurt (GUIDE-095), so the sentence says "healed" rather than overstate today's odds.
static func _payoff_sentence(payoff: Dictionary, injured: bool = false) -> String:
	var lead := " Healed, " if injured else " "
	return lead + "%s level %d (about %s of practice) would make it about %d in 100." % [payoff["style_name"], payoff["level"], Calendar.format_duration(maxi(1, int(payoff["days"]))), roundi(float(payoff["next"]) * 100.0)]


## GUIDE-084: " (it pays 6 stones and a Qi Gathering Pill a month)" for a rank's stipend, "" when it pays nothing.
static func _stipend_clause(data: GameData, stipend: Dictionary) -> String:
	var parts: PackedStringArray = []
	var stones := int(stipend.get("spirit_stones", 0))
	if stones > 0:
		parts.append("%d stones" % stones)
	var items: Dictionary = stipend.get("items", {})
	for id: String in items:
		var count := int(items[id])
		var name: String = data.items[id]["name"] if data.items.has(id) else id
		parts.append(Text.a(name) if count == 1 else "%d %s" % [count, name])
	if parts.is_empty():
		return ""
	return " (it pays %s a month)" % " and ".join(parts)


## Mortals: sects that wait for Qi Refining, and the ones that take mortals now.
## Uses a copy of the character raised to each sect's minimum realm.
static func _mortal_sect_hint(c: CharacterData, data: GameData, open: PackedStringArray) -> String:
	var later: PackedStringArray = []
	for sect: SectDef in data.sects.values():
		if Sects.check_join(c, data, sect.id)["ok"]:
			continue
		var probed: Dictionary = _with_probe(c, "realm_index", maxi(c.realm_index, data.realm_index_of(sect.min_realm)),
				func() -> Variant: return Sects.check_join(c, data, sect.id))
		if probed["ok"]:
			later.append(sect.name)
	if later.is_empty():
		return "" if open.is_empty() else "As a rogue cultivator you could join %s at a sect hall." % " or ".join(open)
	var text := "Reach Qi Refining and %s will take you." % " or ".join(later)
	for sect: SectDef in data.sects.values():
		if open.has(sect.name):
			text += " %s takes mortals now%s." % [sect.name, ", but walks a demonic path" if sect.max_alignment <= 0 else ""]
	return text


## Members: how many sect missions they can take right now.
## GUIDE-105: when all are too dangerous, says whether to heal, practise a style, or grow a stage.
static func _mission_hint(c: CharacterData, data: GameData, flags: Dictionary = {}, region_id: String = "", today: int = -1) -> String:
	if c.is_rogue():
		return ""
	var ready := 0
	var too_dangerous := 0
	var dangerous_foes: Array[Dictionary] = []
	var cooling := ""
	var deliver := ""
	for id: String in Sects.available_missions(c, data, flags):
		if Sects.check_mission(c, data, id, flags) != "":
			var left := Sects.mission_cooldown_left(c, id)
			if left == 0 and Sects.mission_rank_realm_reason(c, data, data.sect_missions[id]) == "" and _deliver_close(c, data, id, region_id):
				if deliver == "":
					deliver = id
				else:
					var gap := _deliver_missing_elsewhere(c, data, id, region_id)
					var best_gap := _deliver_missing_elsewhere(c, data, deliver, region_id)
					if gap < best_gap or (gap == best_gap and _mission_beats(data.sect_missions[id], data.sect_missions[deliver])):
						deliver = id
			if left > 0 and Sects.mission_rank_realm_reason(c, data, data.sect_missions[id]) == "" and not _mission_too_dangerous(c, data, id):
				if cooling == "" or left < Sects.mission_cooldown_left(c, cooling) \
						or (left == Sects.mission_cooldown_left(c, cooling) and _mission_beats(data.sect_missions[id], data.sect_missions[cooling])):
					cooling = id
			continue
		if _mission_too_dangerous(c, data, id):
			too_dangerous += 1
			dangerous_foes.append(data.enemies[String(data.sect_missions[id]["enemy"])])
		else:
			ready += 1
	var text := ""
	if ready > 0:
		var too_dangerous_text := ""
		if too_dangerous > 0:
			too_dangerous_text = " %d more %s too dangerous for you yet." % [too_dangerous, "is" if too_dangerous == 1 else "are"]
		var best := best_mission(c, data, flags)
		if best == "":
			text = "%d sect %s ready on the mission board %s." % [ready, "mission is" if ready == 1 else "missions are", _hall_where(c, data, region_id)]
			if too_dangerous > 0:
				text = text.trim_suffix(".") + " (%d more %s too dangerous for you yet)." % [too_dangerous, "mission is" if too_dangerous == 1 else "missions are"]
		else:
			var m: Dictionary = data.sect_missions[best]
			var name := String(m.get("name", best))
			var contribution := int(m.get("contribution", 0))
			var duration := Calendar.format_duration(int(m.get("days", 1)))
			if ready == 1:
				text = "Sect mission ready: %s (%d contribution%s, %s) %s." % [name, contribution, _mission_extra_pay(m, c, data), duration, _hall_where(c, data, region_id)]
			else:
				text = "The best pays %d contribution%s: %s (%s), one of %d missions ready %s." % [contribution, _mission_extra_pay(m, c, data), name, duration, ready, _hall_where(c, data, region_id)]
			text += too_dangerous_text
	elif cooling != "":
		var cm: Dictionary = data.sect_missions[cooling]
		text = "%s (%d contribution) is ready again in %s." % [String(cm.get("name", cooling)), int(cm.get("contribution", 0)), Calendar.format_duration(Sects.mission_cooldown_left(c, cooling))]
		if too_dangerous > 0:
			text += " The other %d %s too dangerous for you yet." % [too_dangerous, "mission is" if too_dangerous == 1 else "missions are"]
	elif too_dangerous > 0:
		text = "The sect's missions are too dangerous for you yet; "
		# PERF-007: the unhurt ratings only matter here, so only this branch pays for them.
		var healed_wins := false
		for foe in dangerous_foes:
			if odds_unhurt(c, data, foe) >= fight_floor(c, foe):
				healed_wins = true
				break
		var best_style := _best_unmastered_combat(c, data)
		var body_style := _body_art_below_typical(c, data)
		if healed_wins:
			text += "heal your injuries first."
		elif body_style != "" and (best_style == "" or _practice_target_text(c, data, best_style) == ""):
			text += "practise %s%s first." % [data.techniques[body_style].name, _practice_target_text(c, data, body_style)]
		elif best_style == "":
			if _can_grow_stage(c, data):
				text += "grow a stage first."
			elif c.realm_index + 1 < data.realms.size():
				# GUIDE-160: at a last stage the lever is the breakthrough.
				text += "break through to %s first." % data.realms[c.realm_index + 1].name
			else:
				text = text.trim_suffix("; ") + "."
		else:
			text += "practise %s%s first." % [data.techniques[best_style].name, _practice_target_text(c, data, best_style)]
	if ready == 0 and deliver != "":
		var clause := _deliver_clause(c, data, deliver, region_id, today)
		text = clause if text == "" else clause + " " + text
	return text


## GUIDE-111: a mission that hands in items (relieve_fevered_village) the player is close to: holds at
## least one of what it needs, or can gather one in this region. Missions failing for any other reason are not close.
static func _deliver_close(c: CharacterData, data: GameData, mission_id: String, region_id: String) -> bool:
	var needed: Dictionary = data.sect_missions[mission_id].get("requires", {}).get("items", {})
	if needed.is_empty():
		return false
	var here := _gatherable_items(c, data, region_id) if region_id != "" else {}
	for item_id: String in needed:
		var held := c.item_count(item_id)
		# REV-030: a spirit-stone tithe is not "close" until you hold half of it.
		var enough := held * 2 >= int(needed[item_id]) if item_id == "spirit_stone" else held > 0
		if enough or here.has(item_id):
			return true
	return false


## GUIDE-120: units a deliver mission still needs of items that are neither held nor gatherable in `region_id`.
static func _deliver_missing_elsewhere(c: CharacterData, data: GameData, mission_id: String, region_id: String) -> int:
	var needed: Dictionary = data.sect_missions[mission_id].get("requires", {}).get("items", {})
	var here := _gatherable_items(c, data, region_id) if region_id != "" else {}
	var missing := 0
	for item_id: String in needed:
		if not here.has(item_id):
			missing += maxi(0, int(needed[item_id]) - c.item_count(item_id))
	return missing


## "<name> (N contribution) needs A, B: you have x of y." plus where a missing item grows in `region_id`.
static func _deliver_clause(c: CharacterData, data: GameData, mission_id: String, region_id: String = "", today: int = -1) -> String:
	var m: Dictionary = data.sect_missions[mission_id]
	var needed: Dictionary = m.get("requires", {}).get("items", {})
	var names: PackedStringArray = []
	var have := 0
	var total := 0
	for item_id: String in needed:
		var n := int(needed[item_id])
		names.append("%d %s" % [n, Items.item_plural(data, item_id, n)])
		total += n
		have += mini(c.item_count(item_id), n)
	var text := "%s (%d contribution) needs %s: you have %d of %d." % [String(m.get("name", mission_id)), int(m.get("contribution", 0)), ", ".join(names), have, total]
	var season := Calendar.season_of(today) if today >= 0 else ""
	var here := _gatherable_items(c, data, region_id, season) if region_id != "" else {}
	for item_id: String in needed:
		if c.item_count(item_id) < int(needed[item_id]) and here.has(item_id):
			var plural := Items.item_plural(data, item_id, 2)
			var verb := "grow at" if (data.items.get(item_id, {}).get("tags", []) as Array).has("herb") else "can be found at"
			return text + " %s %s %s here." % [plural, verb, here[item_id]]
	if today >= 0:
		for item_id: String in needed:
			var short := int(needed[item_id]) - c.item_count(item_id)
			if short > 0:
				var source := errand_source(c, data, item_id, region_id, today)
				if source != "":
					return "%s Bring %d %s: %s." % [text, short, Items.item_plural(data, item_id, short), source]
	return text


## SECT-062: where an errand item can be had outside the region the player stands in: "gathered at <place> in
## <region>", else "sold at <seller> in <region>" (a seller with open days adds its next open day). "" when unknown.
static func errand_source(c: CharacterData, data: GameData, item_id: String, region_id: String, today: int) -> String:
	var order: Array[String] = []
	if region_id != "":
		order.append(region_id)
	for rid: String in data.regions:
		if rid != region_id:
			order.append(rid)
	var season := Calendar.season_of(today)
	for rid: String in order:
		var spot := String(_gatherable_items(c, data, rid, season).get(item_id, ""))
		if spot != "":
			return "gathered at %s in %s" % [spot, Exploration.region_name(data, rid)]
	for rid: String in order:
		var stall := merchant_place(data, rid, item_id, false, today)
		var when := ""
		if stall.is_empty():
			stall = timed_stall(data, rid, item_id, today)
			if stall.is_empty():
				continue
			var ahead := Places.days_until_open(stall, today)
			if ahead == 0:
				when = " (open today)"
			elif ahead > 0:
				when = " (next open day %d, in %s)" % [Calendar.day_of(today + ahead), Calendar.format_duration(ahead)]
		return "sold at %s in %s%s" % [String(stall.get("display_name", "a merchant")), Exploration.region_name(data, rid), when]
	return ""


## GUIDE-128: the faster spot outside the player's best spot here, as {region, region_name, place, away, days_far, days_here},
## or {} when none is worth the trip. `days_here` is the days at the best spot in `region_id` (or where you stand,
## at `density`, when there is none); a spot is offered only when it saves more than the round trip.
static func far_qi_offer(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, density: float = 1.0) -> Dictionary:
	var needed := maxf(Cultivation.qi_required(c, data) - c.qi, 0.0)
	var rate_here := Cultivation.qi_per_day(c, data, density)
	if rate_here <= 0.0:
		return {}
	var days_base := ceili(needed / rate_here)
	var local := best_qi_in_region(c, data, region_id, flags) if region_id != "" else {}
	var has_local := not local.is_empty() and String(local["name"]) != "" and float(local["density"]) > density + 0.001
	if has_local:
		days_base = ceili(needed / Cultivation.qi_per_day(c, data, float(local["density"])))
	var best := best_qi_reachable(c, data, region_id, flags)
	var rate_best := Cultivation.qi_per_day(c, data, float(best["density"]))
	var best_region := String(best["region"])
	if rate_best <= 0.0 or (best_region == region_id and has_local):
		return {}
	var away := 0 if best_region == region_id else route_days(c, data, region_id, best_region)
	var days_best := ceili(needed / rate_best)
	if days_base - days_best <= 2 * away:
		return {}
	var place := String(best["name"])
	if place == "":
		place = "the grounds"
	return {"region": best_region, "region_name": Exploration.region_name(data, best_region), "place": place, "away": away, "days_far": days_best, "days_here": days_base}


## A slow stage names the faster spot in the same line (GUIDE-113): the "Gather N more qi" line gains
## ": about <T> at <place> in <region> (<D> away), <T_here> here." and the standalone better-qi line goes.
## GUIDE-124: a better spot in the region the player stands in is named first ("about <T> at <spot> here, ...").
## The clause is added only when the days saved exceed the round trip; a trip that costs more than it
## saves is not advice, so then the better-qi line is just dropped. Without a Gather line nothing changes.
static func _merge_better_qi(out: PackedStringArray, c: CharacterData, data: GameData, density: float, region_id: String, flags: Dictionary = {}) -> PackedStringArray:
	var better := _better_qi_hint(c, data, region_id, flags)
	var gather := -1
	var standalone := -1
	for i in out.size():
		if gather < 0 and out[i].begins_with("Gather ") and out[i].contains(" more qi to reach "):
			gather = i
		if better != "" and out[i] == better:
			standalone = i
	if gather < 0:
		return out
	if standalone >= 0:
		out.remove_at(standalone)
		if standalone < gather:
			gather -= 1
	var needed := maxf(Cultivation.qi_required(c, data) - c.qi, 0.0)
	var rate_here := Cultivation.qi_per_day(c, data, density)
	if rate_here <= 0.0:
		return out
	var days_here := ceili(needed / rate_here)
	# GUIDE-124: the better spot in the region the player stands in comes first.
	var local := best_qi_in_region(c, data, region_id, flags) if region_id != "" else {}
	var local_clause := ""
	var days_base := days_here
	if not local.is_empty() and String(local["name"]) != "" and float(local["density"]) > density + 0.001:
		days_base = ceili(needed / Cultivation.qi_per_day(c, data, float(local["density"])))
		local_clause = "%s at %s here" % [Calendar.format_duration(days_base), String(local["name"])]
	var far_clause := ""
	if standalone >= 0:
		var offer := far_qi_offer(c, data, region_id, flags, density)
		if not offer.is_empty():
			var where := String(offer["region_name"])
			if int(offer["away"]) > 0:
				where += " (%s away)" % Calendar.format_duration(int(offer["away"]))
			far_clause = "%s at %s in %s" % [Calendar.format_duration(int(offer["days_far"])), String(offer["place"]), where]
			if local_clause == "":
				far_clause += ", %s here" % Calendar.format_duration(days_here)
			# GUIDE-128: a far spot that saves a month or more leads the line with the trip.
			if int(offer["days_here"]) - int(offer["days_far"]) - 2 * int(offer["away"]) >= FAR_QI_LEAD_DAYS and int(offer["away"]) > 0:
				var base_where := "at %s here" % GameData.plain_name(String(local["name"])) if local_clause != "" else "where you stand"
				# GUIDE-193: the no-healer warning leads the line so the capped HUD line keeps it.
				var warn := _no_healer_warning(c, data, String(offer["region"]))
				var opener := "Heal first, then travel to %s (%s), which has no healer:" if warn != "" else "Travel to %s (%s):"
				out[gather] = (opener + " %s gathers %s in about %s, against %s %s.") % [
					String(offer["region_name"]), Calendar.format_duration(int(offer["away"])), GameData.plain_name(String(offer["place"])),
					_next_step_name(c, data, "the next stage"), Calendar.format_duration(int(offer["days_far"])),
					Calendar.format_duration(int(offer["days_here"])), base_where]
				return out
	var clauses: PackedStringArray = []
	for clause: String in [local_clause, far_clause]:
		if clause != "":
			clauses.append(clause)
	var advice := ", ".join(clauses)
	if advice == "":
		return out
	if far_clause == "":
		advice += ", %s where you stand" % Calendar.format_duration(days_here)
	var line := out[gather]
	var idx := line.find(" (about ")
	var close := line.find(").", idx) if idx >= 0 else -1
	if close < 0:
		out[gather] = line + " About " + advice + "."
	else:
		out[gather] = "%s: about %s.%s" % [line.substr(0, idx), advice, line.substr(close + 2)]
	return out


## One practise advice, not two (GUIDE-108): when a "Practise <style> on the Techniques screen" hint is
## present, a mission line ending "practise <style> first." points at it instead of repeating it.
static func _merge_practise_advice(out: PackedStringArray) -> PackedStringArray:
	for line in out:
		if not line.begins_with("Practise ") or not line.contains(" on the Techniques screen"):
			continue
		var style := line.substr("Practise ".length(), line.find(" on the Techniques screen") - "Practise ".length())
		var tail := "practise %s first." % style
		for i in out.size():
			if out[i] != line and out[i].ends_with(tail):
				out[i] = out[i].trim_suffix(tail) + "the practice above would open them."
		return out
	return out


## GUIDE-114: the standalone "<Merchant> here would pay about N stones" line is dropped when another line already
## says "Sell your <goods> to the <Merchant> (about N stones) first." (the armor and thin-defence clauses).
static func _merge_sell_advice(out: PackedStringArray, sell_line: String) -> PackedStringArray:
	if sell_line == "" or not out.has(sell_line):
		return out
	for line in out:
		if line != sell_line and line.to_lower().contains(" sell your "):
			out.remove_at(out.find(sell_line))
			break
	return out


## GUIDE-236: a sect member who has never visited their sect's home region is told where it is, how far, and
## what really waits there ("" for rogues, sects without a home, or once visited).
static func sect_home_hint(c: CharacterData, data: GameData, region_id: String = "") -> String:
	if c.is_rogue():
		return ""
	var sect_id := String(c.sect["id"])
	var home := Sects.home_region(data, sect_id)
	if home == "" or not data.regions.has(home) or c.visited_regions.has(home) or region_id == home:
		return ""
	var hall := Sects.hall_name(data, home, c)
	if hall == "":
		return ""
	var what: PackedStringArray = []
	for m: Dictionary in data.sect_missions.values():
		if (m.get("sects", []) as Array).has(sect_id):
			what.append("your sect's own missions")
			break
	if not Sects.lecture_def(c, data).is_empty():
		what.append("the monthly lecture")
	var tail := ""
	if not what.is_empty():
		tail = ": " + " and ".join(what)
	var gate := route_gate(c, data, region_id, home) if region_id != "" else {}
	if not gate.is_empty():
		return "Your sect's home is %s in %s; the road opens at %s." % [hall, Exploration.region_name(data, home), gate["realm_name"]]
	var days := route_days(c, data, region_id, home) if region_id != "" else 0
	var road := " (%s by road)" % Calendar.format_duration(days) if days > 0 else ""
	return "Your sect's home is %s in %s%s%s." % [hall, Exploration.region_name(data, home), road, tail]


## SIM-104: whether the duty line shows today: the last DUTY_REMINDER_DAYS of the sect month, or earlier when the walk
## home takes the rest of the month (route days + 1 >= days left), so a member on the road still has time to turn back.
static func duty_line_due(c: CharacterData, data: GameData, region_id: String) -> bool:
	var left := Sects.duty_days_left(c)
	if left <= Sects.DUTY_REMINDER_DAYS:
		return true
	if c.is_rogue() or region_id == "":
		return false
	var home := Sects.home_region(data, String(c.sect["id"]))
	if home == "" or home == region_id:
		return false
	var days := route_days(c, data, region_id, home)
	return days > 0 and days + 1 >= left


## GUIDE-167: the duty reminder plus the quickest ready mission that covers what is owed, else what missing it costs.
static func duty_hint(c: CharacterData, data: GameData, flags: Dictionary = {}, region_id: String = "", today: int = 0) -> String:
	var line := Sects.duty_reminder(c, data)
	if line == "":
		return ""
	var owed := Sects.monthly_duty(c, data) - Sects.duty_progress(c)
	var left := Sects.duty_days_left(c)
	var pick := ""
	for id: String in Sects.available_missions(c, data, flags):
		var m: Dictionary = data.sect_missions[id]
		if int(m.get("contribution", 0)) < owed or int(m.get("days", 1)) > left:
			continue
		if Sects.check_mission(c, data, id, flags) != "" or _mission_too_dangerous(c, data, id):
			continue
		if pick == "" or _duty_mission_beats(m, data.sect_missions[pick]):
			pick = id
	if pick != "":
		var m: Dictionary = data.sect_missions[pick]
		return "%s %s (%d contribution, %s) covers it." % [line, m["name"], int(m.get("contribution", 0)), Calendar.format_duration(int(m.get("days", 1)))]
	# SIM-308: no single mission covers the duty (a Core disciple owes 80, the board pays 40): name the best ready one that
	# fits the days left, so the duty line still points at the board.
	var part := ""
	for id: String in Sects.available_missions(c, data, flags):
		var pm: Dictionary = data.sect_missions[id]
		if int(pm.get("contribution", 0)) <= 0 or int(pm.get("days", 1)) > left:
			continue
		if Sects.check_mission(c, data, id, flags) != "" or _mission_too_dangerous(c, data, id):
			continue
		if part == "" or _mission_beats(pm, data.sect_missions[part]):
			part = id
	var part_text := ""
	if part != "":
		var pmd: Dictionary = data.sect_missions[part]
		part_text = "%s (%d contribution, %s) pays part of it." % [pmd["name"], int(pmd.get("contribution", 0)), Calendar.format_duration(int(pmd.get("days", 1)))]
	var chore := _steward_chore_line(c, data, flags, region_id, today)
	if part_text != "":
		return "%s %s%s" % [line, part_text, (" " + chore) if chore != "" else ""]
	if chore != "":
		return "%s %s" % [line, chore]
	var pay := Sects.stipend(c, data)
	var parts: PackedStringArray = []
	var stones := int(pay.get("spirit_stones", 0))
	if stones > 0:
		parts.append("%d spirit stones" % stones)
	var items: Dictionary = pay.get("items", {})
	for id: String in items:
		var count := int(items[id])
		var name: String = data.items[id]["name"] if data.items.has(id) else id
		parts.append(Text.a(name) if count == 1 else "%d %s" % [count, name])
	if parts.is_empty():
		return line
	return "%s Missing it skips this month's stipend (%s)." % [line, " and ".join(parts)]


const CONTEST_WAIT_MISSION_GAP_DAYS := 14  ## SIM-312: the wait-line shows once the last mission is this many days back.
const CONTEST_WAIT_HINT_MAX := 110

## SIM-312: the day the latest mission was taken, derived from the cooldown table (until - cooldown_days); -100000 if none.
static func _last_mission_day(c: CharacterData, data: GameData) -> int:
	var last := -100000
	for id: String in c.mission_cooldowns:
		if not data.sect_missions.has(id):
			continue
		last = maxi(last, int(c.mission_cooldowns[id]) - int(data.sect_missions[id].get("cooldown_days", 0)))
	return last


## SIM-312: a member whose next rank has its contribution but waits on a contest or realm gate still has board work worth
## taking (contribution buys treasury goods). "Take <mission> (N contribution, D days): toward <item> at the treasury (X of Y)."
## "" for rogues, a rank still short of contribution, no ready mission, or a mission taken in the last 14 days. Pure.
static func contest_wait_mission_hint(c: CharacterData, data: GameData, flags: Dictionary = {}, _region_id: String = "", today: int = 0) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect.get("id", ""))):
		return ""
	var sect: SectDef = data.sects[c.sect["id"]]
	var rank := int(c.sect["rank"])
	if rank + 1 >= sect.ranks.size():
		return ""
	if int(sect.ranks[rank + 1].get("contribution", 0)) > int(c.sect["contribution"]):
		return ""
	if not Sects.next_by_contest(c, data) and _rank_realm_gate(c, data, sect.ranks[rank + 1]) == "":
		return ""
	if today - _last_mission_day(c, data) < CONTEST_WAIT_MISSION_GAP_DAYS:
		return ""
	var best := best_mission(c, data, flags)
	if best == "":
		return ""
	var m: Dictionary = data.sect_missions[best]
	var head := "Take %s (%d contribution, %s)" % [String(m.get("name", best)), int(m.get("contribution", 0)), Calendar.format_duration(int(m.get("days", 1)))]
	var goal := _treasury_goal(c, data)
	if not goal.is_empty():
		var long_line := "%s: toward %s at the treasury (%d of %d)." % [head, String(data.items[String(goal["item_id"])].get("name", "")), int(goal["balance"]), int(goal["cost"])]
		if long_line.length() <= CONTEST_WAIT_HINT_MAX:
			return long_line
	return head + ": the sect remembers who works."


## SECT-006: "<Steward> has chores (N contribution a day)." when a sect-only deed giver stands in `region_id` and a chore passes Deeds.check.
static func _steward_chore_line(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int) -> String:
	if region_id == "" or c.is_rogue():
		return ""
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(place.get("type", "")) != "deed_giver" or String(place.get("deed_context", "")) == "":
			continue
		var best := 0.0
		for deed in Deeds.available(data, String(place["deed_context"]), flags):
			var req: Dictionary = deed.get("requires", {})
			var gain := int(deed.get("effects", {}).get("contribution", 0))
			if not req.has("sect") or gain <= 0 or Deeds.check(c, data, deed, flags, today) != "":
				continue
			best = maxf(best, float(gain) / float(maxi(1, int(deed.get("days", 1)))))
		if best > 0.0:
			return "%s has chores (%d contribution a day)." % [place.get("display_name", "The steward"), roundi(best)]
	return ""


static func _duty_mission_beats(a: Dictionary, b: Dictionary) -> bool:
	var da := int(a.get("days", 1))
	var db := int(b.get("days", 1))
	if da != db:
		return da < db
	var ca := int(a.get("contribution", 0))
	var cb := int(b.get("contribution", 0))
	if ca != cb:
		return ca > cb
	return String(a["id"]) < String(b["id"])


## The ready mission paying the most contribution (ties: fewer days, then id); "" when none.
static func best_mission(c: CharacterData, data: GameData, flags: Dictionary = {}) -> String:
	var best := ""
	for id: String in Sects.available_missions(c, data, flags):
		if Sects.check_mission(c, data, id, flags) != "" or _mission_too_dangerous(c, data, id):
			continue
		if best == "" or _mission_beats(data.sect_missions[id], data.sect_missions[best]):
			best = id
	return best


## " and 75 spirit stones" / " and 100 qi" / both: what a mission pays besides contribution.
static func _mission_extra_pay(m: Dictionary, c: CharacterData, data: GameData) -> String:
	var rewards: Dictionary = m.get("rewards", {})
	var parts: Array[String] = []
	var stones := int(rewards.get("items", {}).get("spirit_stone", 0))
	if stones > 0:
		parts.append("%d spirit stones" % stones)
	var qi := Cultivation.fixed_qi(c, data, float(rewards.get("qi", 0)))
	if qi > 0.04:
		parts.append("%s qi" % Text.qi_amount(qi))
	return "" if parts.is_empty() else " and " + " and ".join(parts)


static func _mission_beats(a: Dictionary, b: Dictionary) -> bool:
	var ca := int(a.get("contribution", 0))
	var cb := int(b.get("contribution", 0))
	if ca != cb:
		return ca > cb
	var da := int(a.get("days", 1))
	var db := int(b.get("days", 1))
	if da != db:
		return da < db
	return String(a["id"]) < String(b["id"])


## A mission with an enemy you would more likely lose to than beat (below Risky).
static func _mission_too_dangerous(c: CharacterData, data: GameData, mission_id: String) -> bool:
	var enemy_id := String(data.sect_missions.get(mission_id, {}).get("enemy", ""))
	if enemy_id == "" or not data.enemies.has(enemy_id):
		return false
	return mission_too_dangerous(c, data, enemy_id)


## True when the fight is below Risky at the shared rating sample count.
static func mission_too_dangerous(c: CharacterData, data: GameData, enemy_id: String) -> bool:
	if not data.enemies.has(enemy_id):
		return false
	return Combat.win_chance(c, data, data.enemies[enemy_id]) < fight_floor(c, data.enemies[enemy_id])


## GUIDE-148: the lowest win chance a hint will steer `c` into: 0.5 for a non-lethal foe, 0.7 ("Even") for a lethal
## one, 0.9 ("Weak") for a lethal one while the Creation Artifact is nearly out of lives.
static func fight_floor(c: CharacterData, enemy: Dictionary) -> float:
	if not bool(enemy.get("lethal", false)):
		return 0.5
	if c.artifact_lives >= 0 and c.artifact_lives <= LOW_ARTIFACT_LIVES:
		return 0.9
	return 0.7


## SIM-197: the first stage (up to the next realm's peak, at most FAIR_FROM_MAX_STEPS steps) at which `c`, keeping
## its gear, arts and attributes, would rate `enemy` at `fight_floor` or better: {realm_index, stage, label}, or {}
## when none (or when `enemy` is empty). Uses Combat.win_chance's fixed seed, so it draws nothing from GameState.rng.
static func fair_from(c: CharacterData, data: GameData, enemy: Dictionary) -> Dictionary:
	if c == null or enemy.is_empty() or c.realm_index >= data.realms.size():
		return {}
	var floor_chance := fight_floor(c, enemy)
	var probe: CharacterData = CharacterData.from_dict(c.to_dict())
	var last_realm := mini(c.realm_index + 1, data.realms.size() - 1)
	for step in FAIR_FROM_MAX_STEPS + 1:
		if step > 0:
			var realm: RealmDef = data.realms[probe.realm_index]
			if probe.stage + 1 < realm.stage_count():
				probe.stage += 1
			elif probe.realm_index < last_realm:
				probe.realm_index += 1
				probe.stage = 0
			else:
				return {}
		if Combat.win_chance(probe, data, enemy) >= floor_chance:
			return {"realm_index": probe.realm_index, "stage": probe.stage, "label": short_stage_label(probe.realm_index, probe.stage, data)}
	return {}


## SIM-197: "Foundation Middle", "Qi Refining 6th Layer" (the realm card's stage name without "Establishment").
static func short_stage_label(realm_index: int, stage: int, data: GameData) -> String:
	var realm: RealmDef = data.realms[realm_index]
	var name := realm.name.replace(" Establishment", "")
	if stage < 0 or stage >= realm.stage_count() or realm.stage_names[stage] == "":
		return name
	return "%s %s" % [name, realm.stage_names[stage]]


## SIM-197: " · fair at <Stage>" for a Deadly row's foe, "" when no step up to the next realm's peak makes it fair.
## Cached per (foe, character rating, fight floor) so a board open rates each foe once.
static func fair_from_suffix(c: CharacterData, data: GameData, enemy: Dictionary) -> String:
	var key := "%d|%s|%d|%d|%s|%s" % [data.get_instance_id(), enemy.get("id", ""), c.realm_index, c.stage, fight_floor(c, enemy), Combat.rating_key(c, data)]  # floor: low artifact lives raise it
	if not _fair_from_cache.has(key):
		_fair_from_cache[key] = String(fair_from(c, data, enemy).get("label", ""))
	var label: String = _fair_from_cache[key]
	return "" if label == "" else " · fair at %s" % label


## Announcements for features that just became available and whose flag
## `notice_<id>` is not yet set in `flags`: [{id, text}]. The caller posts each
## once and sets the flag. `people` is the NPC table (for the rival's name);
## `clan` is the player's clan, if any (GUIDE-011).
static func unlock_notices(c: CharacterData, data: GameData, flags: Dictionary, people: Dictionary = {}, clan: ClanData = null) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if c == null or not c.alive:
		return out
	var stage := BodyTempering.next_stage(c, data)
	# Mortals are not yet "strong enough": the notice waits for Qi Refining.
	if not stage.is_empty() and c.realm_index >= 1:
		var realm_id := String(stage.get("min_realm", ""))
		if realm_id == "" or c.realm_index >= data.realm_index_of(realm_id):
			_add_notice(out, flags, "body_tempering", "You are strong enough to temper your body at a meditation spot.")
	if not Dao.known_ids(c, data).is_empty():
		_add_notice(out, flags, "dao", "Contemplate your glimpsed insight at a meditation spot.")
	for function_id in ["inner_world", "spirit_garden"]:
		if ArtifactFunctions.check_unlock(c, data, function_id, flags) == "":
			_add_notice(out, flags, function_id, "The Creation Artifact can unseal %s on the Artifact screen." % ArtifactFunctions.function_name(data, function_id))
	var rival := Rivals.rival_of(c, people)
	if rival != null:
		_add_notice(out, flags, "rival", "%s has named you a rival." % rival.name)
	for region_id: String in data.regions:
		if Exploration.visited(c, region_id):
			continue
		var route := _shortest_gated_route(data, region_id)
		if route.is_empty() or c.realm_index < data.realm_index_of(String(route["min_realm"])):
			continue
		_add_notice(out, flags, "road_" + region_id, "You are strong enough to travel to %s (the road from %s takes %d days)." % [Exploration.region_name(data, region_id), Exploration.region_name(data, String(route["from"])), int(route["days"])])
	if not c.is_rogue():
		var promo_rank := Sects.next_rank(c, data)
		if promo_rank >= 0 and Sects.needs_trial(c, data) and Sects.check_promotion(c, data) == "":
			var sect: SectDef = data.sects[c.sect["id"]]
			_add_notice(out, flags, "promotion_%s_%d" % [sect.id, promo_rank], "You may challenge the %s trial at the %s hall." % [sect.rank_name(promo_rank), sect.name])
	if clan == null and Clans.check_found(c, null, data) == "":
		_add_notice(out, flags, "clan", "You can found a clan of your own at your cave abode.")
	for region_id: String in data.regions:
		if not Exploration.visited(c, region_id):
			continue
		for path_id: String in Exploration.open_deep_paths(c, data, region_id, flags):
			if String(data.encounters[path_id].get("blocked_by_flag", "")) != "":
				_add_notice(out, flags, "deep_path_" + path_id, "Your days in %s have shown you a path you had missed. Explore there again." % Exploration.region_name(data, region_id))
	for realm_id: String in data.secret_realms:
		var def: Dictionary = data.secret_realms[realm_id]
		var low := data.realm_index_of(String(def.get("min_realm", "")))
		var high := data.realm_index_of(String(def.get("max_realm", "")))
		if c.realm_index < low or c.realm_index > high or not data.regions.has(String(def.get("region", ""))):
			continue
		_add_notice(out, flags, "secret_realm_" + realm_id, "The %s admits cultivators of your realm (%s; opens every %d years)." % [def["name"], Exploration.region_name(data, String(def["region"])), int(def.get("period_years", 0))])
	return out


## The quickest route into a region that has a min_realm gate ({} when none is gated).
static func _shortest_gated_route(data: GameData, region_id: String) -> Dictionary:
	var best: Dictionary = {}
	for from_id: String in data.regions:
		for route: Dictionary in data.regions[from_id].get("routes", []):
			if route.get("to", "") != region_id or String(route.get("min_realm", "")) == "":
				continue
			if best.is_empty() or int(route.get("days", 0)) < int(best["days"]):
				best = {"from": from_id, "days": int(route.get("days", 0)), "min_realm": String(route["min_realm"])}
	return best


static func _add_notice(out: Array[Dictionary], flags: Dictionary, id: String, text: String) -> void:
	if not flags.get("notice_" + id, false):
		out.append({"id": id, "text": text})


## The first glimpsed Dao insight that can still be deepened.
static func _dao_hint(c: CharacterData, data: GameData) -> String:
	for insight_id in Dao.known_ids(c, data):
		if Dao.check_contemplate(c, data, insight_id) == "":
			return "Contemplate the %s at a meditation spot to deepen it (%s)." % [Dao.def_of(data, insight_id)["name"], Dao.progress_text(c, data, insight_id)]
	return ""


## The densest abode `c` can enter and afford, else the cheapest one they can enter ("" when none).
static func _abode_pick(c: CharacterData, data: GameData) -> String:
	var stones := c.item_count("spirit_stone")
	var pick := ""
	for abode_id: String in data.abodes:
		var def: Dictionary = data.abodes[abode_id]
		var realm_id := String(def.get("min_realm", ""))
		if realm_id != "" and c.realm_index < data.realm_index_of(realm_id):
			continue
		if pick == "":
			pick = abode_id
			continue
		var best: Dictionary = data.abodes[pick]
		var affordable := int(def.get("cost", 0)) <= stones
		var best_affordable := int(best.get("cost", 0)) <= stones
		if affordable and not best_affordable:
			pick = abode_id
		elif affordable == best_affordable:
			if affordable and float(def.get("qi_density", 1.0)) > float(best.get("qi_density", 1.0)):
				pick = abode_id
			elif not affordable and int(def.get("cost", 0)) < int(best.get("cost", 0)):
				pick = abode_id
	return pick


## " (<Abode> in <Region>, <days>, N stones)" for the abode `_abode_hint` would name.
static func _abode_seat_clause(c: CharacterData, data: GameData, region_id: String) -> String:
	var pick := _abode_pick(c, data)
	if pick == "":
		return ""
	var abode: Dictionary = data.abodes[pick]
	var abode_region := String(abode.get("region", ""))
	var parts: Array[String] = [Abodes.abode_name(data, pick) + " in " + Exploration.region_name(data, abode_region)]
	if region_id != "":
		if abode_region == region_id:
			parts.append("here")
		else:
			var days := route_days(c, data, region_id, abode_region)
			if days > 0:
				parts.append(Calendar.format_duration(days))
			elif days < 0:
				var gate := route_gate(c, data, region_id, abode_region)
				if not gate.is_empty():
					parts.append("opens at %s" % gate["realm_name"])
	var stones := c.item_count("spirit_stone")
	var cost := int(abode.get("cost", 0))
	parts.append("%d stones%s" % [cost, "" if stones >= cost else " (you have %d)" % stones])
	return " (%s)" % ", ".join(parts)


## Seclusion at the player's abode, or claiming one once they cultivate.
## GUIDE-153: the claim names the abode, where it is, what it costs and what it gives.
static func _abode_hint(c: CharacterData, data: GameData, region_id: String = "", flags: Dictionary = {}) -> String:
	if c.abode != "":
		var density := float(Abodes.get_def(data, c.abode).get("qi_density", 1.0)) * (1.0 + Abodes.array_bonus(c, data))
		return "Cultivate in seclusion at %s (qi x%s)." % [Abodes.abode_name(data, c.abode), Exploration.format_density(density)]
	if c.realm_index < 1 or data.abodes.is_empty():
		return ""
	var stones := c.item_count("spirit_stone")
	var pick := _abode_pick(c, data)
	if pick == "":
		return "Claim a cave abode to cultivate in seclusion and store your treasures."
	var abode: Dictionary = data.abodes[pick]
	var abode_region := String(abode.get("region", ""))
	var where := Exploration.region_name(data, abode_region)
	var travel := ""
	if region_id != "":
		var days := 0 if abode_region == region_id else route_days(c, data, region_id, abode_region)
		travel = " (here)" if abode_region == region_id else (" (%s)" % Calendar.format_duration(days) if days > 0 else "")
		if days < 0:
			var gate := route_gate(c, data, region_id, abode_region)
			if not gate.is_empty():
				travel = " (opens at %s)" % gate["realm_name"]
	var cost := int(abode.get("cost", 0))
	var short := "" if stones >= cost else " (you have %d)" % stones
	var seclusion := float(abode.get("qi_density", 1.0))
	var qi_clause := "qi x%s in seclusion" % Exploration.format_density(seclusion)
	var has_anchor := String(abode.get("anchor_id", "")) != ""
	if region_id != "" and data.regions.has(region_id):
		var here := best_qi_in_region(c, data, region_id, flags)
		if String(here["name"]) != "" and Exploration.qi_density(data, abode_region, flags) * seclusion <= float(here["density"]):
			# an abode without an anchor offers its storage instead
			var gives := "an anchor" if has_anchor else "room for %d items" % int(abode.get("storage_slots", 0))
			return "Claim %s in %s%s for %d stones%s: %s, though %s here gathers qi faster." % [Abodes.abode_name(data, pick), where, travel, cost, short, gives, here["name"]]
	var anchor := "a Creation Artifact anchor, " if has_anchor else ""
	var room := "room for %d items and " % int(abode.get("storage_slots", 0))
	return "Claim %s in %s%s for %d stones%s: %s%s%s." % [Abodes.abode_name(data, pick), where, travel, cost, short, anchor, room, qi_clause]


## Trying for a child with a spouse, or courting someone when unmarried.
static func _family_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String = "", favor: Dictionary = {}, flags: Dictionary = {}, today: int = -1) -> String:
	if people.is_empty() or Children.is_pregnant(c):
		return ""
	var spouses := Family.living_spouses(c, people)
	if spouses.is_empty():
		if c.age_years() >= int(data.family.get("adult_age", 16)):
			var named := _courtship_hint(c, data, people, region_id, favor, flags, today)
			if named != "":
				return named
			return "Win someone's favor with chats and gifts, then court them to start a family."
		return ""
	if not c.children.is_empty():
		return ""
	for spouse_id in spouses:
		var spouse: CharacterData = people[spouse_id]
		if region_id != "" and today >= 0 and Family.check_dual_cultivation(c, spouse, data) == "" and Npcs.region_of(spouse, data) != "":
			continue  # SIM-323: the "Cultivate with" line (shown only when today >= 0) carries the child clause
		if Children.check_conception(c, spouse, data) == "":
			return "You could try for a child with %s at a meditation spot." % spouse.name
	return ""


## SIM-307: names the person to court or propose to: the proposable villager with the most favor ("Propose to X ..."), else the
## courtable one ("Court X ..."). "" when nobody qualifies. Far-away people are named with their region.
static func _courtship_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, favor: Dictionary, flags: Dictionary = {}, today: int = -1) -> String:
	var court_min := int(data.family.get("courtship", {}).get("min_favor", 20))
	var propose_min := int(data.family.get("proposal", {}).get("min_favor", 60))
	var best_propose := ""
	var best_court := ""
	var best_rank := ""
	for id: String in favor:
		var npc: CharacterData = people.get(id)
		var f := int(favor.get(id, 0))
		if npc == null or f < court_min or Family.check_court(c, npc, f, data, people) != "":
			continue
		var rank := ""
		if f >= propose_min:
			for r: String in Family.ranks(data, c.gender):
				if Family.check_proposal(c, npc, f, r, data, people) == "":
					rank = r
					break
			if rank == "":
				continue  # SIM-373: favor is past the proposal bar yet no station fits (realm or alignment gap): more courting cannot open it
		if rank != "" and (best_propose == "" or f > int(favor.get(best_propose, 0))):
			best_propose = id
			best_rank = rank
		elif best_court == "" or f > int(favor.get(best_court, 0)):
			best_court = id
	var id := best_propose if best_propose != "" else best_court
	if id == "":
		return _candidate_hint(c, data, people, region_id, favor, flags, today)
	var npc2: CharacterData = people[id]
	var home := Npcs.region_of(npc2, data)
	var where := "" if home == region_id or home == "" else " in %s" % Exploration.region_name(data, home)
	var f2 := int(favor.get(id, 0))
	if best_propose != "":
		return "Propose to %s%s: favor %d, they would become your %s." % [npc2.name, where, f2, Family.rank_name(data, c.gender, best_rank).to_lower()]
	return "Court %s%s: favor %d, %d more opens a proposal." % [npc2.name, where, f2, maxi(0, propose_min - f2)]


## SIM-313: nobody is courtable yet, so name the best candidate to get to know: a living, unmarried person `c` could court
## (Family.check_partner) aged `eligible_npcs` age_min..age_max, preferring `region_id`, then favor, then the closest age. "" when none.
static func _candidate_hint(c: CharacterData, data: GameData, people: Dictionary, region_id: String, favor: Dictionary, flags: Dictionary = {}, today: int = -1) -> String:
	var rules: Dictionary = data.family.get("eligible_npcs", {})
	var age_min := int(rules.get("age_min", 17))
	var age_max := int(rules.get("age_max", 30))
	if c.age_years() < age_min:
		return ""
	var court_min := int(data.family.get("courtship", {}).get("min_favor", 20))
	var best := ""
	var best_key: Array = []
	for id: String in people:
		var npc: CharacterData = people[id]
		if npc == null or npc == c:
			continue
		var age := npc.age_years()
		if age < age_min or age > age_max or Family.check_partner(c, npc, data, people) != "":
			continue
		var here := 0 if Npcs.region_of(npc, data) == region_id else 1
		var key: Array = [here, -int(favor.get(id, 0)), absi(age - c.age_years()), id]
		if best == "" or _key_less(key, best_key):
			best = id
			best_key = key
	if best == "":
		return ""
	var pick: CharacterData = people[best]
	var home := Npcs.region_of(pick, data)
	var where := "" if home == region_id or home == "" else " in %s" % Exploration.region_name(data, home)
	if court_favor_stuck(flags, best, int(favor.get(best, 0)), today):
		return "Get to know %s%s: favor %d of %d, stuck a month; lend a hand or bring a liked gift." % [pick.name, where, int(favor.get(best, 0)), court_min]
	return "Get to know %s%s: favor %d, courting opens at %d (chat, gifts, a hand)." % [pick.name, where, int(favor.get(best, 0)), court_min]


const CHILD_HINT_COOLDOWN := 30  ## SIM-325: days between the training line for one child.
const CHILD_HINT_SHOWN := 10  ## SIM-325: days the line stays on the card after it starts.


static func child_hint_key(child_id: String) -> String:
	return "child_hint_day_" + child_id


## SIM-353: stamp key for one (child, kind) family line; kind is teach, train, sect or match.
static func child_hint_kind_key(child_id: String, kind: String) -> String:
	return "child_hint_day_%s_%s" % [child_id, kind]


## SIM-353: every candidate family line in order (teach/train per child, then sect, then match), each with its "kind".
static func _child_family_picks(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary = {}) -> Array[Dictionary]:
	var picks: Array[Dictionary] = []
	var stones := c.item_count("spirit_stone")
	for child_id in Children.kin_ids(c, people):  # SIM-352: own children first, then grandchildren
		var child: CharacterData = people.get(child_id)
		if child == null or Training.check_child(c, child, people) != "":
			continue
		var cname := Children.kin_prefix(c, child_id).to_lower() + child.name
		if child.age_years() >= int(Training.rules(data).get("teach_min_age", 8)):
			var ids: Array = c.techniques.keys()
			ids.sort()
			var taught := false
			for tech_id: String in ids:
				if Training.check_teach(c, child, tech_id, data, people) == "":
					picks.append({"kind": "teach", "child": child, "line": "Teach %s %s (%d days)" % [cname, (data.techniques[tech_id] as TechniqueDef).name, int(Training.rules(data).get("teach_days", 30))]})
					taught = true
					break
			if taught:
				continue
		if Training.current(child) != "" or not Children.can_cultivate_yet(child, data):
			continue
		var best := ""
		for id in Training.assignments(data):
			if String(Training.assignment(data, id).get("kind", "")) == "profession":
				continue
			if Training.check_assign(c, child, id, "", data, people) != "":
				continue
			if best == "" or Training.monthly_cost(data, id) < Training.monthly_cost(data, best):
				best = id
		if best != "":
			# SIM-359: shown even when the player cannot pay yet (it names the shortfall), so a poor elder still sees the grandchild.
			var short := "" if Training.monthly_cost(data, best) <= stones else ", you hold %d" % stones
			picks.append({"kind": "train", "child": child, "line": "%s%s is old enough to train: set them to %s (%d stones a month%s) on the Family screen [F]." % [Children.kin_prefix(c, child_id), child.name, Training.assignment_name(data, best), Training.monthly_cost(data, best), short]})
	var sect_pick := _child_sect_pick(c, data, people)
	if not sect_pick.is_empty():
		sect_pick["kind"] = "sect"
		picks.append(sect_pick)
	var match_pick := _child_match_pick(c, data, people, favor)
	if not match_pick.is_empty():
		match_pick["kind"] = "match"
		picks.append(match_pick)
	return picks


## SIM-353: the day a pick's line was last stamped, or -1. An old-save per-child stamp counts for that child's first pick.
static func _pick_stamp(pick: Dictionary, first_of_child: bool, flags: Dictionary) -> int:
	var id := (pick["child"] as CharacterData).id
	var key := child_hint_kind_key(id, String(pick["kind"]))
	if flags.has(key):
		return int(flags[key])
	if first_of_child and flags.has(child_hint_key(id)):
		return int(flags[child_hint_key(id)])
	return -1


## SIM-325/353: the family line to show: the first pick that is unstamped, still showing, or past its cooldown.
## With today < 0 (no clock) the first pick. {child, kind, line}, or {}.
static func _child_training_pick(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary = {}, flags: Dictionary = {}, today: int = -1) -> Dictionary:
	var picks := _child_family_picks(c, data, people, favor)
	if today < 0:
		return picks[0] if not picks.is_empty() else {}
	var seen := {}
	for pick in picks:
		var id := (pick["child"] as CharacterData).id
		var first := not seen.has(id)
		seen[id] = true
		var stamp := _pick_stamp(pick, first, flags)
		pick["first"] = first
		if stamp < 0 or today - stamp < CHILD_HINT_SHOWN or today - stamp >= int(pick.get("cooldown", CHILD_HINT_COOLDOWN)):
			return pick
	return {}


## SIM-344: the oldest living own child of age with no living spouse and match candidates: {child, line, cooldown}, or {}.
const CHILD_MATCH_COOLDOWN := 90


static func _child_match_pick(c: CharacterData, data: GameData, people: Dictionary, favor: Dictionary = {}) -> Dictionary:
	var rules := Family.child_match_rules(data)
	if rules.is_empty():
		return {}
	var gens: Array = [c.children.duplicate()]  # SIM-349: own children first, then grandchildren
	var grand: Array[String] = []
	for child_id in c.children:
		var own: CharacterData = people.get(child_id)
		if own != null:
			grand.append_array(own.children)
	gens.append(grand)
	var best: CharacterData = null
	var best_n := 0
	var best_gen := 0
	for gi in gens.size():
		for child_id in gens[gi]:
			var child: CharacterData = people.get(child_id)
			if child == null or not child.alive or child.age_years() < int(data.family.get("coming_of_age", 16)):
				continue
			if not Family.living_spouses(child, people).is_empty() or (best != null and child.age_days <= best.age_days):
				continue
			if int(favor.get(child_id, 0)) < int(rules.get("min_child_favor", 0)):
				continue
			var n := Family.child_match_candidates(c, child, people, data, favor).size()
			if n > 0:
				best = child
				best_n = n
				best_gen = gi
		if best != null:
			break
	if best == null:
		return {}
	var gift := int(rules.get("gift_stones", 0))
	var where := Exploration.region_name(data, Npcs.region_of(best, data))
	var who := best.name if best_gen == 0 else "%s, your grandchild," % best.name
	var line := "%s is of age and unmarried: arrange a match on the Family screen [F] (%d candidates in %s, gift %d stones)." % [who, best_n, where, gift]
	if c.item_count("spirit_stone") < gift:
		line = "%s is of age and unmarried: arrange a match on the Family screen [F] (%d candidates in %s) once you hold %d spirit stones." % [who, best_n, where, gift]
	return {"child": best, "line": line, "cooldown": CHILD_MATCH_COOLDOWN}


## SIM-336: the oldest living rogue child a sect would take: {child, sect_id, line}, or {}. The player's own sect first,
## else the sect nearest the child's home (route days, ties by id).
static func _child_sect_pick(c: CharacterData, data: GameData, people: Dictionary) -> Dictionary:
	var best_child: CharacterData = null
	var best_sect := ""
	var best_gen := 0
	for child_id in Children.kin_ids(c, people):  # SIM-357: own children first, then grandchildren
		var child: CharacterData = people.get(child_id)
		if child == null or not child.alive or not child.is_rogue() or child.spiritual_roots.is_empty():
			continue
		var gen := 1 if c.children.has(child_id) else 2
		if best_child != null and gen == best_gen and child.age_days <= best_child.age_days:
			continue
		if best_child != null and gen > best_gen:
			continue
		var sect_id := ""
		var days := 0
		var ids: Array = data.sects.keys()
		ids.sort()
		if not c.is_rogue():
			ids.push_front(String(c.sect["id"]))
		for id: String in ids:
			if Sects.check_send_child(c, child, data, id, people) != "":
				continue
			if not c.is_rogue() and id == String(c.sect["id"]):
				sect_id = id
				break
			var from_id := Npcs.region_of(child, data)
			var d := route_days(c, data, from_id, Sects.home_region(data, id)) if from_id != "" else 0
			if d < 0:
				d = 9999
			if sect_id == "" or d < days:
				sect_id = id
				days = d
		if sect_id != "":
			best_child = child
			best_sect = sect_id
			best_gen = gen
	if best_child == null:
		return {}
	return {"child": best_child, "sect_id": best_sect, "line": "%s%s (%d) could join the %s: send them from the Family screen [F]." % [best_child.name, "" if best_gen == 1 else ", your grandchild", best_child.age_years(), (data.sects[best_sect] as SectDef).name]}


## SIM-325/353: names the one family line to show (teach, train, sect or match). Each (child, kind) is shown for
## CHILD_HINT_SHOWN days from the day note_child_hint stamps it, then quiet for its cooldown, and the next line gets the card.
static func child_training_hint(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, today: int, favor: Dictionary = {}) -> String:
	if c.children.is_empty() or people.is_empty():
		return ""
	var pick := _child_training_pick(c, data, people, favor, flags, today)
	return "" if pick.is_empty() else String(pick["line"])


## SIM-325/353: stamp the day the shown family line starts (once per cooldown). Called once per time step.
static func note_child_hint(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, today: int, favor: Dictionary = {}) -> void:
	if c.children.is_empty():
		return
	var pick := _child_training_pick(c, data, people, favor, flags, today)
	if pick.is_empty():
		return
	var key := child_hint_kind_key((pick["child"] as CharacterData).id, String(pick["kind"]))
	var stamp := _pick_stamp(pick, bool(pick.get("first", false)), flags)
	if stamp < 0 or today - stamp >= int(pick.get("cooldown", CHILD_HINT_COOLDOWN)):
		flags[key] = today


## SIM-322: days a courted person's favor may sit unchanged before the card names the quickest step.
const COURT_STUCK_DAYS := 30


## SIM-322: record when each person's favor last moved (flags["court_watch"]: id -> [favor, day]). Called once per time step.
static func note_court_watch(flags: Dictionary, favor: Dictionary, today: int) -> void:
	var watch: Dictionary = flags.get("court_watch", {})
	for id: String in favor:
		var f := int(favor[id])
		var rec: Array = watch.get(id, [])
		if rec.size() < 2 or int(rec[0]) != f:
			watch[id] = [f, today]
	flags["court_watch"] = watch


## SIM-322: true when `id`'s favor has sat at `f` for COURT_STUCK_DAYS or more.
static func court_favor_stuck(flags: Dictionary, id: String, f: int, today: int) -> bool:
	if today < 0:
		return false
	var rec: Array = flags.get("court_watch", {}).get(id, [])
	return rec.size() >= 2 and int(rec[0]) == f and today - int(rec[1]) >= COURT_STUCK_DAYS


static func _key_less(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] != b[i]:
			return a[i] < b[i]
	return false


## The cheapest combat-technique manual `c` could learn (GUIDE-019), or {} when
## they already know a combat technique. Prefers a merchant in `region_id`
## ({item, technique, merchant, price}); else the cheapest manual with any known
## source ({item, technique, merchant: "", price, source}).
static func first_combat_manual(c: CharacterData, data: GameData, region_id: String) -> Dictionary:
	if Techniques.knows_kind(c, data, "combat"):
		return {}
	# PERF-001: the scan (merchant stock, item sources) cost ~300 ms and every NPC menu asked for it.
	var key := "%d|%s|%d|%d" % [data.get_instance_id(), region_id, c.realm_index, c.alignment]
	if _manual_cache.has(key):
		return (_manual_cache[key] as Dictionary).duplicate()
	var found := _scan_first_combat_manual(c, data, region_id)
	if _manual_cache.size() >= MANUAL_CACHE_MAX:
		_manual_cache.clear()
	_manual_cache[key] = found
	return found.duplicate()


## Memo for first_combat_manual, keyed by (data, region, realm, alignment); cleared when it grows past the cap.
static var _manual_cache: Dictionary = {}
const MANUAL_CACHE_MAX := 64


static func _scan_first_combat_manual(c: CharacterData, data: GameData, region_id: String) -> Dictionary:
	var best: Dictionary = {}
	var places: Array = data.regions.get(region_id, {}).get("places", [])
	var anywhere: Dictionary = {}
	for tech: TechniqueDef in data.techniques.values():
		if tech.kind != "combat" or tech.manual_item == "" or not data.items.has(tech.manual_item):
			continue
		if not tech.activation.is_empty():
			continue
		if data.realm_index_of(tech.min_realm) > c.realm_index:
			continue
		var item: Dictionary = data.items[tech.manual_item]
		var price := int(item.get("price", 0))
		for place: Dictionary in places:
			if place.get("type", "") != "merchant":
				continue
			if c.alignment < int(place.get("min_alignment", -1000000)) or c.alignment > int(place.get("max_alignment", 1000000)):
				continue
			if not Items.merchant_sells(data, item, place.get("stock_tags", []), int(place.get("max_price", 0))):
				continue
			if best.is_empty() or price < int(best["price"]) or (price == int(best["price"]) and tech.manual_item < String(best["item"])):
				best = {"item": tech.manual_item, "technique": tech.id, "merchant": String(place.get("display_name", "a merchant")), "price": price}
		if Items.has_known_source(data, tech.manual_item):
			if anywhere.is_empty() or price < int(anywhere["price"]) or (price == int(anywhere["price"]) and tech.manual_item < String(anywhere["item"])):
				anywhere = {"item": tech.manual_item, "technique": tech.id, "merchant": "", "price": price, "source": Items.sources(data, tech.manual_item)[0]}
	return best if not best.is_empty() else anywhere


## GUIDE-238: a villager in `region_id` (or one route away) who can teach `c` a combat style they lack, whose
## favor requirement the player meets or is within STYLE_FAVOR_SLACK of. {} when none. Entry: {npc_id, name,
## technique, tech_name, need, favor, region_id, region_name, days, liked}; `liked` is the first liked item
## the player holds or the merchant here sells ("" if none). `favor` is GameState.npc_favor.
const STYLE_FAVOR_SLACK := 10
static func style_teacher(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String, favor: Dictionary = {}, today: int = -1, flags: Dictionary = {}) -> Dictionary:
	if region_id == "" or Techniques.knows_kind(c, data, "combat"):
		return {}
	var best := _nearest_style_teacher(c, npcs, data, region_id, favor, _route_day_map(c, data, region_id, 1), false)
	if best.is_empty():
		# GUIDE-245: nobody within one route: the nearest teacher at any distance (never a dead-end hint).
		best = _nearest_style_teacher(c, npcs, data, region_id, favor, _route_day_map(c, data, region_id, -1), true)
		if best.is_empty():
			best = _nearest_style_teacher(c, npcs, data, region_id, favor, _route_day_map(c, data, region_id, -1, true), true)
	if best.is_empty():
		return {}
	best.erase("_key")
	if int(best["favor"]) < int(best["need"]) and not bool(best.get("far", false)):
		best["liked"] = _liked_item(c, data, String(best["npc_id"]), region_id)
		best["close"] = _errand_clause(c, data, String(best["npc_id"]), flags, today)
		if best["close"] == "":
			best["close"] = _close_clause(c, data, String(best["npc_id"]), region_id, today)
	return best


## The nearest teacher on `map` (see style_teacher). `far` lifts the favor slack: GUIDE-245's fallback names whoever is nearest.
static func _nearest_style_teacher(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String, favor: Dictionary, map: Dictionary, far: bool) -> Dictionary:
	var best: Dictionary = {}
	for npc_id: String in data.npcs:
		var def: Dictionary = data.npcs[npc_id]
		var npc: CharacterData = npcs.get(npc_id)
		if npc == null or not npc.alive or not data.dialogues.has(String(def.get("dialogue", ""))):
			continue
		var at := Npcs.region_of(npc, data)
		if not (map["days"] as Dictionary).has(at):
			continue
		var have := int(favor.get(npc_id, 0))
		# GUIDE-239: a teacher in the current region is named whatever the favor gap; one route away keeps the slack.
		var slack := 1000000 if (at == region_id or far) else STYLE_FAVOR_SLACK
		var lesson := _style_lesson(c, npc, data, data.dialogues[String(def["dialogue"])], have, slack)
		if lesson.is_empty():
			continue
		var days := int(map["days"][at])
		var key := [days, int(lesson["need"]), npc_id]
		if not best.is_empty() and key >= (best["_key"] as Array):
			continue
		best = {"npc_id": npc_id, "name": npc.name, "technique": lesson["technique"], "tech_name": data.techniques[lesson["technique"]].name,
			"need": int(lesson["need"]), "favor": have, "region_id": at, "region_name": Exploration.region_name(data, at), "days": days, "liked": "", "far": far, "_key": key}
	return best


## GUIDE-242: "<Name> will practise <Style> with you today (N day)" for the first villager in this region whose
## weekly teacher bout is allowed now (Mentorship.check_spar clear, an unmastered taught style). "" when none.
static func practice_day_hint(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String, favor: Dictionary, today: int, flags: Dictionary = {}) -> String:
	if region_id == "" or today < 0:
		return ""
	var ids: Array = data.npcs.keys()
	ids.sort()
	for npc_id: String in ids:
		var npc: CharacterData = npcs.get(npc_id)
		if npc == null or not npc.alive or Npcs.region_of(npc, data) != region_id:
			continue
		var style := Mentorship.teacher_bout_style(c, npc_id, data, flags)
		if style == "" or Mentorship.check_spar(c, npc, int(favor.get(npc_id, 0)), data, today, flags) != "":
			continue
		var days := int(Mentorship.teacher_bout_terms(data)["days"])
		return "%s will practise %s with you today (%d day%s)" % [npc.name, (data.techniques[style] as TechniqueDef).name, days, "" if days == 1 else "s"]
	return ""


const TEACH_HINT_FLAG := "teach_hint_seen_"  # SKIP-003: timed world flag per teacher
const TEACH_HINT_DAYS := 21


## GUIDE-241: a low-priority line once a fighting style is known: the nearest villager (this region, then one route
## away) with a not-yet-known teaching (never practice-only) within STYLE_FAVOR_SLACK favor of the player, worded
## "<Name> could teach you <Thing> (favor N/M)". SKIP-003: a teacher is skipped for TEACH_HINT_DAYS after the player
## chats with them (timed world flag `teach_hint_seen_<id>` in `flags`). "" when none or `today` < 0.
static func next_teacher_hint(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String, favor: Dictionary, today: int, flags: Dictionary = {}) -> String:
	var pick := _next_teacher_pick(c, npcs, data, region_id, favor, today, flags)
	if pick.is_empty():
		return ""
	var line := "%s could teach you %s (favor %d/%d)" % [pick["name"], pick["thing"], pick["have"], pick["favor_needed"]]
	if int(pick["days"]) > 0:
		line += " in %s" % Exploration.region_name(data, String(pick["region_id"]))
	return line + "."


## SIM-285: the teaching behind `next_teacher_hint`: {npc_id, name, thing, technique_id ("" for a lesson), region_id, days,
## have, favor_needed}, {} when none. `techniques_only` skips lessons and techniques `c` may not learn yet.
static func _next_teacher_pick(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String, favor: Dictionary, today: int, flags: Dictionary = {}, techniques_only: bool = false) -> Dictionary:
	if region_id == "" or today < 0:
		return {}
	var map := _route_day_map(c, data, region_id, 1)
	var best_key: Array = []
	var pick: Dictionary = {}
	for npc_id: String in data.npcs:
		var npc: CharacterData = npcs.get(npc_id)
		if npc == null or not npc.alive:
			continue
		var at := Npcs.region_of(npc, data)
		if not (map["days"] as Dictionary).has(at):
			continue
		if Effects.flag_active(flags, TEACH_HINT_FLAG + npc_id, today):
			continue
		var have := int(favor.get(npc_id, 0))
		for t in Npcs.teachings(npc_id, c, data, have):
			var need := int(t["need_favor"])
			if bool(t["known"]) or bool(t.get("practice_only", false)) or need > have + STYLE_FAVOR_SLACK:
				continue
			if techniques_only and (String(t.get("kind", "")) != "technique" or Techniques.can_learn(c, data, String(t.get("tech_id", ""))) != ""):
				continue
			var key := [int(map["days"][at]), need, npc_id]
			if not best_key.is_empty() and key >= best_key:
				continue
			best_key = key
			pick = {"npc_id": npc_id, "name": npc.name, "thing": t["name"], "technique_id": String(t.get("tech_id", "")),
				"region_id": at, "days": int(map["days"][at]), "have": have, "favor_needed": need}
			break
	return pick


## SIM-154: a copy of `c` that holds the items `deed` takes, so a missing item does not hide the errand (the line names the source).
static func _with_errand_items(c: CharacterData, deed: Dictionary) -> CharacterData:
	var items: Dictionary = deed.get("effects", {}).get("items", {})
	var need: Dictionary = {}
	for item_id: String in items:
		if int(items[item_id]) < 0 and c.item_count(item_id) < -int(items[item_id]):
			need[item_id] = -int(items[item_id]) - c.item_count(item_id)
	if need.is_empty():
		return c
	var copy := CharacterData.from_dict(c.to_dict())
	for item_id: String in need:
		copy.add_item(item_id, int(need[item_id]))
	return copy


## SIM-154: one card line for the nearest realm-gated NPC errand the player can do now ("Elder Mo has a task for a
## Foundation Establishment cultivator: fetch herbs for his tea (Qingshi Village, 2d away); Qi Condensing Grass from ..."), or "".
## Only deeds of a named NPC's own deed_context with `requires.min_realm` set (<= the player's realm) and `favor` > 0.
static func realm_errand_hint(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int) -> String:
	var best := _realm_errand_pick(c, data, flags, region_id, today)
	if best.is_empty():
		return ""
	var npc_id: String = best["npc_id"]
	var deed: Dictionary = best["deed"]
	var line := "%s has a task for a %s cultivator: %s" % [String(data.npcs[npc_id].get("name", npc_id)), data.realms[c.realm_index].name, String(deed["hint"])]
	if int(best["days"]) > 0:
		line += " (%s, %s away)" % [Exploration.region_name(data, String(best["home"])), Calendar.format_duration(int(best["days"]))]
	var items: Dictionary = deed.get("effects", {}).get("items", {})
	for item_id: String in items:
		var short := -int(items[item_id]) - c.item_count(item_id)
		if int(items[item_id]) < 0 and short > 0 and data.items.has(item_id):
			var source := errand_source(c, data, item_id, region_id, today)
			if source != "":
				line += "; %s from %s" % [String(data.items[item_id].get("name", item_id)), source.replace("gathered at ", "").replace("sold at ", "")]
	return line + "."


## SIM-158: the nearest realm-gated errand {npc_id, deed, home, days} behind `realm_errand_hint`, {} when none.
static func _realm_errand_pick(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int) -> Dictionary:
	if today < 0 or region_id == "":
		return {}
	var best: Dictionary = {}
	for npc_id: String in data.npcs:
		var def: Dictionary = data.npcs[npc_id]
		var context := String(def.get("deed_context", ""))
		var home := String(def.get("region", ""))
		if context == "" or home == "" or not data.regions.has(home):
			continue
		for deed: Dictionary in Deeds.available(data, context, flags):
			var gate := String(deed.get("requires", {}).get("min_realm", ""))
			if gate == "" or int(deed.get("favor", {}).get(npc_id, 0)) <= 0 or String(deed.get("hint", "")) == "":
				continue
			if data.realm_index_of(gate) > c.realm_index or Deeds.check(_with_errand_items(c, deed), data, deed, flags, today) != "":
				continue
			var days := 0 if home == region_id else route_days(c, data, region_id, home)
			if days < 0:
				continue
			if best.is_empty() or days < int(best["days"]):
				best = {"npc_id": npc_id, "deed": deed, "home": home, "days": days}
	return best


## GUIDE-254: "check his snare line (2 days, +12 favor)" for an available deed whose `favor` names `npc_id`
## (the NPC's own deed_context; not done, not blocked, requirements met), else "". Needs `today` >= 0.
static func _errand_clause(c: CharacterData, data: GameData, npc_id: String, flags: Dictionary, today: int) -> String:
	var context := String(data.npcs.get(npc_id, {}).get("deed_context", ""))
	if context == "" or today < 0:
		return ""
	var npc_name := String(data.npcs[npc_id].get("name", ""))
	for deed: Dictionary in Deeds.available(data, context, flags):
		var gain := int(deed.get("favor", {}).get(npc_id, 0))
		if gain <= 0 or Deeds.check(c, data, deed, flags, today) != "":
			continue
		var gender := String(data.npcs[npc_id].get("gender", ""))
		var his := "her" if gender == "female" else ("his" if gender == "male" else "their")
		var him := "her" if gender == "female" else ("him" if gender == "male" else "them")
		var days := int(deed.get("days", 0))
		var tail := " (%d day%s, +%d favor)" % [days, "" if days == 1 else "s", gain]
		var phrase := String(deed.get("hint", ""))  # GUIDE-256: authored imperative phrase, used verbatim
		var authored := phrase != ""
		if not authored:
			var name := String(deed.get("name", ""))
			var stripped := false
			for lead in ["Help %s with " % npc_name, "Help %s " % npc_name]:
				if name.begins_with(lead):
					name = name.trim_prefix(lead)
					stripped = true
					break
			name = name.replace(npc_name + "'s", his).replace(npc_name, him)
			phrase = name.substr(0, 1).to_lower() + name.substr(1)
			# "Help X on her rounds" leaves a bare preposition: put the helper verb back.
			if stripped and phrase.split(" ")[0] in ["on", "with", "in", "at", "for", "to", "from", "by"]:
				phrase = "help %s %s" % [him, phrase]
		var clause := phrase + tail
		if not authored and clause.length() > 46:
			clause = "an errand for %s, +%d favor" % [him, gain]
		return clause
	return ""


## GUIDE-239: one clause on how to close a favor gap with `npc_id`: a liked item held, one sold here, one a foe
## here drops, else "talk with him daily" (pronoun from the NPC's gender).
static func _close_clause(c: CharacterData, data: GameData, npc_id: String, region_id: String, today: int) -> String:
	var likes: Array = data.npcs.get(npc_id, {}).get("likes", [])
	var gender := String(data.npcs.get(npc_id, {}).get("gender", ""))
	var he_likes := "she likes" if gender == "female" else ("he likes" if gender == "male" else "they like")
	var him := "her" if gender == "female" else ("him" if gender == "male" else "them")
	for item_id: String in likes:
		if data.items.has(item_id) and c.item_count(item_id) > 0:
			return he_likes + " %s: you have %d" % [data.items[item_id].get("name", item_id), c.item_count(item_id)]
	for item_id: String in likes:
		if data.items.has(item_id):
			var seller := merchant_selling(data, region_id, item_id, today)
			if seller != "":
				return he_likes + " %s, sold by %s" % [data.items[item_id].get("name", item_id), seller]
	for item_id: String in likes:
		if not data.items.has(item_id):
			continue
		for enemy_id in Items.dropped_by(data, item_id):
			if not Exploration.sites_with_foe(c, data, region_id, enemy_id).is_empty():
				return he_likes + " %s: hunt %s in %s" % [data.items[item_id].get("name", item_id), data.enemies[enemy_id].get("name", enemy_id), Exploration.region_name(data, region_id)]
	return "talk with %s daily" % him


## The cheapest-favor combat lesson in `dialogue` that `c` could take with favor raised to its need: {technique, need}, or {}.
static func _style_lesson(c: CharacterData, npc: CharacterData, data: GameData, dialogue: Dictionary, have: int, slack: int = STYLE_FAVOR_SLACK) -> Dictionary:
	var nodes: Dictionary = dialogue.get("nodes", {})
	var found: Dictionary = {}
	for node_id: String in nodes:
		for choice: Dictionary in nodes[node_id].get("choices", []):
			var tech_id := String(choice.get("effects", {}).get("learn_technique", ""))
			if tech_id == "" or not data.techniques.has(tech_id) or c.techniques.has(tech_id):
				continue
			var tech: TechniqueDef = data.techniques[tech_id]
			if tech.kind != "combat" or data.realm_index_of(tech.min_realm) > c.realm_index:
				continue
			var conds: Array[Dictionary] = []
			if choice.has("if"):
				conds.append(choice["if"])
			for other_id: String in nodes:
				for other: Dictionary in nodes[other_id].get("choices", []):
					if String(other.get("next", "")) == node_id and other.has("if"):
						conds.append(other["if"])
			var need := 0
			for cond in conds:
				need = maxi(need, int(cond.get("min_favor", 0)))
			if need > have + slack:
				continue
			var ctx := {"player": c, "npc": npc, "data": data, "flags": {}, "favor": maxi(have, need), "today": -1}
			var blocked := false
			for cond in conds:
				if Dialogue.unmet_reason(cond, ctx) != "":
					blocked = true
			if blocked:
				continue
			if found.is_empty() or need < int(found["need"]):
				found = {"technique": tech_id, "need": need}
	return found


static func _liked_item(c: CharacterData, data: GameData, npc_id: String, region_id: String) -> String:
	for item_id: String in data.npcs.get(npc_id, {}).get("likes", []):
		if not data.items.has(item_id):
			continue
		if c.item_count(item_id) > 0 or not merchant_place(data, region_id, item_id, true).is_empty():
			return String(data.items[item_id].get("name", item_id))
	return ""


## GUIDE-324: a near teacher's favor gap above this also offers the manual sold in the same region.
const TEACHER_FAVOR_PATIENCE := 6


## GUIDE-238: the no-fighting-style hint: a teacher first (style_teacher), else the manual with any stones gap. "" when a combat technique is known.
static func fighting_hint(c: CharacterData, data: GameData, region_id: String, people: Dictionary = {}, favor: Dictionary = {}, flags: Dictionary = {}, today: int = -1) -> String:
	var sig := _memo_signature(c, data, region_id, flags, today, people, favor)  # PERF-040
	if _fight_cache_sig == sig:
		return _fight_cache_line
	var line := _fighting_hint_scan(c, data, region_id, people, favor, flags, today)
	_fight_cache_sig = sig
	_fight_cache_line = line
	return line


static var _fight_cache_sig: String = ""
static var _fight_cache_line: String = ""


static func _fighting_hint_scan(c: CharacterData, data: GameData, region_id: String, people: Dictionary, favor: Dictionary, flags: Dictionary, today: int) -> String:
	var teacher := style_teacher(c, people, data, region_id, favor, today, flags)
	var locked := _realm_locked_clause(c, people, data, region_id)
	if not teacher.is_empty() and not (bool(teacher.get("far", false)) and String(first_combat_manual(c, data, region_id).get("merchant", "")) != ""):
		# GUIDE-324: a near teacher whose favor is far off also hears about the manual sold here (it leads when affordable).
		var found := first_combat_manual(c, data, region_id)
		var gap := int(teacher["need"]) - int(teacher["favor"])
		if not bool(teacher.get("far", false)) and gap > TEACHER_FAVOR_PATIENCE and String(found.get("merchant", "")) != "":
			var manual_name := String(data.items[found["item"]]["name"])
			var more := _manual_gap(c, data, region_id)
			var teacher_line := style_teacher_hint(teacher)
			if more == "":
				return "Buy the %s at %s for %d stones, or %s" % [manual_name, found["merchant"], int(found["price"]), teacher_line] + locked
			return teacher_line.trim_suffix(".") + ", or buy the %s at %s for %d stones%s." % [manual_name, found["merchant"], int(found["price"]), more] + locked
		return style_teacher_hint(teacher) + locked  # a far teacher yields to a manual sold right here
	# GUIDE-351: the manual line names a place and a price the player can pay, or there is no line at all.
	var src := style_source(c, data, region_id, people, favor, flags, today)
	if not src.is_empty():
		return style_source_line(src, data, region_id) + locked
	return ""  # GUIDE-353: nothing payable and reachable: no impossible goal on the card


## GUIDE-245: " Ye Zhuoran here teaches Immovable Mountain Stance once you reach Qi Refining." for the first villager in
## `region_id` (by id) who teaches a combat or body art whose realm the player has not reached. "" when none.
static func _realm_locked_clause(c: CharacterData, npcs: Dictionary, data: GameData, region_id: String) -> String:
	var ids: Array = data.npcs.keys()
	ids.sort()
	for npc_id: String in ids:
		var npc: CharacterData = npcs.get(npc_id)
		var def: Dictionary = data.npcs[npc_id]
		if npc == null or not npc.alive or Npcs.region_of(npc, data) != region_id or not data.dialogues.has(String(def.get("dialogue", ""))):
			continue
		var nodes: Dictionary = data.dialogues[String(def["dialogue"])].get("nodes", {})
		for node_id: String in nodes:
			for choice: Dictionary in nodes[node_id].get("choices", []):
				var tech_id := String(choice.get("effects", {}).get("learn_technique", ""))
				if tech_id == "" or not data.techniques.has(tech_id) or c.techniques.has(tech_id):
					continue
				var tech: TechniqueDef = data.techniques[tech_id]
				if (tech.kind != "combat" and tech.kind != "body") or data.realm_index_of(tech.min_realm) <= c.realm_index:
					continue
				return " %s here teaches %s once you reach %s." % [npc.name, tech.name, data.realms[data.realm_index_of(tech.min_realm)].name]
	return ""


## " (N more stones)" when the cheapest manual costs more than the player has, else "".
static func _manual_gap(c: CharacterData, data: GameData, region_id: String) -> String:
	var found := first_combat_manual(c, data, region_id)
	var short := int(found.get("price", 0)) - c.item_count("spirit_stone") if not found.is_empty() else 0
	return " (%d more stones)" % short if short > 0 else ""


## The teacher line for `style_teacher`'s entry: "Hunter Ma can teach you Iron Fist (favor 12/15)." plus what he likes.
static func style_teacher_hint(t: Dictionary) -> String:
	if bool(t.get("far", false)):  # GUIDE-245: "Hunter Ma in Qingshi Village can teach you Iron Fist (12 days away)."
		return "%s in %s can teach you %s (%d day%s away)." % [t["name"], t["region_name"], t["tech_name"], int(t["days"]), "" if int(t["days"]) == 1 else "s"]
	var line := "%s can teach you %s" % [t["name"], t["tech_name"]]
	var where := " in %s" % t["region_name"] if int(t["days"]) > 0 else ""
	if int(t["favor"]) < int(t["need"]):
		line += " (favor %d/%d)" % [int(t["favor"]), int(t["need"])]
		var close := String(t.get("close", ""))
		if close == "" and String(t["liked"]) != "":
			close = "%s likes %s" % [t["name"], t["liked"]]
		if close != "":
			if line.length() + close.length() + where.length() + 3 > TEACHER_HINT_CHARS:
				where = ""  # drop the region part first when long
			if line.length() + close.length() + 3 > TEACHER_HINT_CHARS and close.contains(", sold by "):
				close = close.substr(0, close.find(", sold by ")) + ", sold here"
			line += "; " + close
	return line + where + "."


const TEACHER_HINT_CHARS := 90


## GUIDE-351: the cheapest way to a first fighting style `c` can use now, as {kind: "owned"|"teacher"|"shop", style_id,
## style_name, who, region_id, days, price}, or {} when nothing reachable (<= 2 road days) and payable exists.
## Order: owned manual, teacher whose favor is met (here first), shop here, then the nearest shop.
static func style_source(c: CharacterData, data: GameData, region_id: String, people: Dictionary = {}, favor: Dictionary = {}, flags: Dictionary = {}, today: int = -1) -> Dictionary:
	if Techniques.knows_kind(c, data, "combat") or region_id == "":
		return {}
	for tech: TechniqueDef in data.techniques.values():
		if tech.kind == "combat" and tech.manual_item != "" and tech.activation.is_empty() and c.item_count(tech.manual_item) > 0 and data.realm_index_of(tech.min_realm) <= c.realm_index:
			return {"kind": "owned", "style_id": tech.id, "style_name": tech.name, "who": String(data.items.get(tech.manual_item, {}).get("name", tech.name)), "region_id": region_id, "days": 0, "price": 0}
	var teacher := style_teacher(c, people, data, region_id, favor, today, flags)
	if not teacher.is_empty() and int(teacher["favor"]) >= int(teacher["need"]) and int(teacher["days"]) <= 2:
		return {"kind": "teacher", "style_id": String(teacher["technique"]), "style_name": String(teacher["tech_name"]), "who": String(teacher["name"]), "region_id": String(teacher["region_id"]), "days": int(teacher["days"]), "price": 0}
	var stones := c.item_count("spirit_stone")
	var map := _route_day_map(c, data, region_id, 2)
	var best: Dictionary = {}
	var best_key: Array = []
	for r: String in (map["days"] as Dictionary):
		for place: Dictionary in data.regions.get(r, {}).get("places", []):
			if place.get("type", "") != "merchant":
				continue
			if c.alignment < int(place.get("min_alignment", -1000000)) or c.alignment > int(place.get("max_alignment", 1000000)):
				continue
			for tech: TechniqueDef in data.techniques.values():
				if tech.kind != "combat" or tech.manual_item == "" or not tech.activation.is_empty() or not data.items.has(tech.manual_item):
					continue
				if data.realm_index_of(tech.min_realm) > c.realm_index:
					continue
				var item: Dictionary = data.items[tech.manual_item]
				if not Items.merchant_sells(data, item, place.get("stock_tags", []), int(place.get("max_price", 0))):
					continue
				var price := _place_price(c, data, r, tech.manual_item, place, _season_in(flags))  # [REVIEW] the price the shop asks (reputation, renown)
				if price > stones:
					continue
				var key := [int(map["days"][r]), price, String(place.get("display_name", "")), tech.id]
				if best_key.is_empty() or key < best_key:
					best_key = key
					best = {"kind": "shop", "style_id": tech.id, "style_name": tech.name, "who": String(place.get("display_name", "a merchant")), "region_id": r, "days": int(map["days"][r]), "price": price}
	return best


## GUIDE-351: the card line for a `style_source` entry, <= 84 chars; the price and the days are never cut.
static func style_source_line(src: Dictionary, data: GameData, region_id: String) -> String:
	var here := String(src["region_id"]) == region_id
	var region := Places.short_region_name(data, String(src["region_id"]))
	var days := int(src["days"])
	var style := String(src["style_name"])
	match String(src["kind"]):
		"owned":
			return "Read your %s manual (bag)" % style
		"teacher":
			if here:
				return "Learn %s from %s (%d day%s)" % [style, src["who"], maxi(days, 1), "" if maxi(days, 1) == 1 else "s"]
			return "Learn %s: %s, %s (%dd)" % [style, src["who"], region, days]
	var price := int(src["price"])
	if here:
		return "Buy %s manual: %s, %d stones" % [style, src["who"], price]
	var line := "Buy %s manual: %s, %s (%dd), %d stones" % [style, src["who"], region, days, price]
	if line.length() > 84:
		line = "Buy %s manual: %s (%dd), %d stones" % [style, region, days, price]
	return line


## "You know no fighting style..." naming where to get one, or "" (GUIDE-019).
static func first_combat_hint(c: CharacterData, data: GameData, region_id: String) -> String:
	var found := first_combat_manual(c, data, region_id)
	if found.is_empty():
		return ""
	var manual: String = data.items[found["item"]]["name"]
	var lead := "Your body art guards you, but you know no fighting style." if Techniques.knows_kind(c, data, "body") else "You know no fighting style."
	if String(found["merchant"]) != "":
		return "%s %s at the %s teaches %s for %d spirit stones." % [lead, manual, found["merchant"], data.techniques[found["technique"]].name, int(found["price"])]
	return "%s Look for the %s (%s)." % [lead, manual, found["source"]]


## GUIDE-069: a Qi Refining fighter (stage >= ARMOR_HINT_MIN_STAGE, knows a combat technique) with no armor
## equipped hears about armor a merchant here sells that they can afford. "" otherwise.
static func armor_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	if c.realm_index != 1 or c.stage < ARMOR_HINT_MIN_STAGE or region_id == "":
		return ""
	if c.equipment.get("armor", "") != "" or not Techniques.knows_kind(c, data, "combat"):
		return ""
	var armor_id := affordable_armor(c, data, region_id)
	if armor_id == "":
		var far := _far_armor_clause(c, data, region_id)
		if far != "":
			return "Armor keeps you standing." + far
		return _loot_armor_hint(c, data, region_id, flags)
	return "Armor keeps you standing: the %s sells %s for %d stones." % [merchant_selling(data, region_id, armor_id, int(flags.get("_today", -1))), data.items[armor_id]["name"], merchant_price(c, data, region_id, armor_id, _season_in(flags))]


## SIM-085: stones from which the card names the single best buy.
const BEST_BUY_MIN_STONES := 150
## SIM-085: a merchant must be at most this many road days away.
const BEST_BUY_DAYS := 2


## SIM-085: the single best thing a merchant within BEST_BUY_DAYS sells that `c` can pay for and use, as
## {kind: "armor"|"pill"|"style", item_id, name, merchant, region_id, days, price, gain (defence or qi), gain_text}, or {}.
## Needs BEST_BUY_MIN_STONES. Armor leads after a lost fight, else a qi pill while qi is short of the bottleneck, else
## a style manual, else armor. Nothing already owned (or worn better) is offered.
static func best_buy_offer(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> Dictionary:
	var stones := c.item_count("spirit_stone")
	if stones < BEST_BUY_MIN_STONES or region_id == "" or not data.regions.has(region_id) or c.realm_index < 1:
		return {}
	var sig := _best_buy_signature(c, data, region_id, flags)
	if _best_buy_cache_sig == sig:
		return _best_buy_cache_offer.duplicate(true)
	var offer := _best_buy_scan(c, data, region_id, flags)
	_best_buy_cache_sig = sig
	_best_buy_cache_offer = offer.duplicate(true)
	return offer


## PERF-039: one-entry cache of the last `best_buy_offer` (core stays Node-free; the cache is a pure memo of a pure function).
static var _best_buy_cache_sig: String = ""
static var _best_buy_cache_offer: Dictionary = {}


## PERF-039: everything `_best_buy_scan` reads: the whole character (stones, realm, armor, items, techniques, reputation,
## renown, alignment, fights lost, qi), the region, the day, the season and the data instance. Any change misses the cache.
static func _best_buy_signature(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> String:
	return "%d|%s|%d|%s|%d" % [data.get_instance_id(), region_id, int(flags.get("_today", -1)), _season_in(flags), c.to_dict().hash()]


static func _best_buy_scan(c: CharacterData, data: GameData, region_id: String, flags: Dictionary) -> Dictionary:
	var stones := c.item_count("spirit_stone")
	var map := _route_day_map(c, data, region_id, BEST_BUY_DAYS)
	var days_map: Dictionary = map["days"]
	var today := int(flags.get("_today", -1))
	var worn := Equipment.defense_of(data, String(c.equipment.get("armor", "")))
	var room := Cultivation.qi_to_bottleneck(c, data)
	var knows_style := Techniques.knows_kind(c, data, "combat")
	var best: Dictionary = {"armor": {}, "pill": {}, "style": {}}
	var keys: Dictionary = {"armor": [], "pill": [], "style": []}
	for r: String in map["order"]:
		if int(days_map[r]) > BEST_BUY_DAYS:
			continue
		for place: Dictionary in data.regions.get(r, {}).get("places", []):
			if String(place.get("type", "")) != "merchant":
				continue
			if c.alignment < int(place.get("min_alignment", -1000000)) or c.alignment > int(place.get("max_alignment", 1000000)):
				continue
			var tags: Array = place.get("stock_tags", [])
			var max_price := int(place.get("max_price", 0))
			for item_id: String in data.items:
				var item: Dictionary = data.items[item_id]
				if not Items.merchant_sells(data, item, tags, max_price, today):
					continue
				var price := _place_price(c, data, r, item_id, place, _season_in(flags))
				if price > stones or Items.realm_block(c, data, item_id) != "":
					continue
				var kind := ""
				var gain := 0.0
				if Equipment.slot_of(data, item_id) == "armor":
					var defense := Equipment.defense_of(data, item_id)
					if defense <= worn or c.item_count(item_id) > 0:
						continue
					kind = "armor"
					gain = float(defense - worn)
				elif float(item.get("effects", {}).get("qi", 0.0)) > 0.0 and Cultivation.fixed_qi(c, data, float(item["effects"]["qi"])) <= room and item_id.ends_with("_pill") and Items.feeds_cultivation(data, item_id) and stones - price >= QI_BUY_KEEP:
					kind = "pill"
					gain = Cultivation.fixed_qi(c, data, float(item["effects"]["qi"]))
				elif not knows_style and Items.manual_technique(data, item_id) != "" and data.techniques[Items.manual_technique(data, item_id)].kind == "combat" and data.realm_index_of(data.techniques[Items.manual_technique(data, item_id)].min_realm) <= c.realm_index and c.item_count(item_id) == 0:
					kind = "style"
				if kind == "":
					continue
				var key: Array = [int(days_map[r]), -gain if kind != "style" else 0.0, price, String(place.get("display_name", "")), item_id]
				if (keys[kind] as Array).is_empty() or key < (keys[kind] as Array):
					keys[kind] = key
					best[kind] = {"kind": kind, "item_id": item_id, "name": String(item["name"]), "merchant": String(place.get("display_name", "a merchant")), "keeper": String(place.get("keeper", "")), "region_id": r, "days": int(days_map[r]), "price": price, "gain": gain}
	var order: Array[String] = ["pill", "style", "armor"]
	if LifeStats.get_stat(c, "fights_lost") > 0:
		order = ["armor", "pill", "style"]
	for kind: String in order:
		if not (best[kind] as Dictionary).is_empty():
			var offer: Dictionary = best[kind]
			offer["gain_text"] = ("+%d defence" % int(offer["gain"])) if kind == "armor" else (("+%s qi" % Text.qi_amount(float(offer["gain"]))) if kind == "pill" else "a fighting style")
			return offer
	return {}


## SIM-085: the card line for `best_buy_offer`, <= 84 chars ("" when none).
static func best_buy_line(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	var o := best_buy_offer(c, data, region_id, flags)
	if o.is_empty():
		return ""
	var keeper := String(o.get("keeper", ""))
	var region := Exploration.region_name(data, String(o["region_id"])) if int(o["days"]) > 0 else ""
	var days := " (%dd)" % int(o["days"]) if int(o["days"]) > 0 else ""
	var where := String(o["merchant"]) + (", " + region if region != "" else "") + days
	var verb := "at"
	if keeper != "":  # GUIDE-356: the card names the keeper; the place name is the first thing dropped when long.
		verb = "from"
		var inner := String(o["merchant"]) + (", " + region if region != "" else "") + (", %dd" % int(o["days"]) if days != "" else "")
		where = "%s (%s)" % [keeper, inner]
	var line := "Buy %s %s %s (%d of your %d stones): %s" % [o["name"], verb, where, int(o["price"]), c.item_count("spirit_stone"), o["gain_text"]]
	if line.length() > 84:
		line = "Buy %s %s %s (%d stones): %s" % [o["name"], verb, where, int(o["price"]), o["gain_text"]]
	if line.length() > 84:
		line = "Buy %s %s %s (%d stones)" % [o["name"], verb, where, int(o["price"])]
	if line.length() > 84 and keeper != "":
		line = "Buy %s from %s%s (%d stones)" % [o["name"], keeper, days, int(o["price"])]
	return line


## GUIDE-356: how a card line names a place that has a `keeper`: "Hawker Qiu (Herb & Ore Stall)"; without one, the
## bare display name.
static func place_with_keeper(place: Dictionary) -> String:
	var name := String(place.get("display_name", ""))
	var keeper := String(place.get("keeper", ""))
	return "%s (%s)" % [keeper, name] if keeper != "" else name


## GUIDE-356: "<keeper> at the <place>" for a clinic or shop with a keeper, else "the <place>".
static func keeper_at(place: Dictionary) -> String:
	var keeper := String(place.get("keeper", ""))
	return ("%s at the %s" % [keeper, place.get("display_name", "")]) if keeper != "" else "the %s" % place.get("display_name", "clinic")


## GUIDE-143: a sect member in Qi Refining (stage >= ARMOR_HINT_MIN_STAGE) with no body art hears about a
## body-art manual the sect treasury sells that they can claim now. "" for rogues, other realms or no such manual.
static func treasury_body_art_hint(c: CharacterData, data: GameData) -> String:
	if c.is_rogue() or c.realm_index != 1 or c.stage < ARMOR_HINT_MIN_STAGE or Techniques.knows_kind(c, data, "body"):
		return ""
	for entry: Dictionary in Sects.shop_items(c, data):
		var item_id := String(entry["item_id"])
		var tech_id := Items.manual_technique(data, item_id)
		if tech_id == "" or data.techniques[tech_id].kind != "body":
			continue
		# GUIDE-288: a manual already in the bag is studied, not bought again.
		if c.item_count(item_id) > 0:
			return "Study %s from your bag: a body art makes you harder to hurt." % data.items[item_id]["name"]
		if Sects.check_purchase(c, data, item_id) != "":
			continue
		return "Your sect treasury sells %s for %d contribution (you have %d): a body art makes you harder to hurt." % [data.items[item_id]["name"], int(entry["contribution"]), Sects.contribution_balance(c)]
	return ""


## GUIDE-088: armor_hint when stones alone fall short but stones + what the local buyer pays for your loot would do.
static func _loot_armor_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	var offer := sell_offer(c, data, region_id, flags)
	if offer.is_empty():
		return ""
	var budget := c.item_count("spirit_stone") + int(offer["total"])
	var armor_id := affordable_armor(c, data, region_id, budget)
	if armor_id != "":
		return "Armor keeps you standing: sell your %s to the %s (about %d stones), then the %s sells %s for %d stones." % [offer["goods"], offer["merchant"], offer["total"], merchant_selling(data, region_id, armor_id, int(flags.get("_today", -1))), data.items[armor_id]["name"], merchant_price(c, data, region_id, armor_id, _season_in(flags))]
	var far := _far_armor_clause(c, data, region_id, budget)
	if far == "":
		return ""
	return "Armor keeps you standing." + _sell_first_clause(offer, true) + far


## GUIDE-146: the foes of `region_id` that `c` could meet, rated unhurt like practice_payoff, as [{name, chance}]
## (at most OUTGROWN_RATED_MAX of them; empty with no region/day).
static func _rated_region_fights(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary) -> Array[Dictionary]:
	var rated: Array[Dictionary] = []
	if region_id == "" or today < 0 or not data.regions.has(region_id):
		return rated
	var tags: Array = data.regions[region_id].get("encounter_tags", [])
	for enemy_id in Exploration.eligible_fights(c, data, tags, flags, Calendar.season_of(today), region_id, today):
		if rated.size() >= OUTGROWN_RATED_MAX:
			break
		var foe: Dictionary = data.enemies[enemy_id]
		rated.append({"name": String(foe.get("name", enemy_id)), "chance": 0.0, "floor": fight_floor(c, foe)})
		rated[rated.size() - 1]["foe"] = foe
	_with_probe(c, "injuries", {}, func() -> Variant:
		for r: Dictionary in rated:
			r["chance"] = Combat.win_chance(c, data, r["foe"])
		return null)
	for r: Dictionary in rated:
		r.erase("foe")
	return rated


## GUIDE-191: a player who has met everything in `region_id` is pointed at the nearest region (within 2 hops)
## that still holds happenings they have not met. "" for a Mortal, an unknown region, a region not yet mastered, or no such region.
static func explored_out_hint(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}) -> String:
	if c.realm_index < 1 or region_id == "" or not data.regions.has(region_id):
		return ""
	if not Exploration.mastered(c, data, region_id, flags):
		return ""
	var map := _route_day_map(c, data, region_id, 2)
	var best_days: Dictionary = map["days"]
	for r: String in map["order"]:
		if r == region_id:
			continue
		var progress := Exploration.region_progress(c, data, r, flags)
		if int(progress["met"]) < int(progress["total"]):
			return "You know %s through and through: %s (%s) holds %d %s you have not met." % [_region_name(data, region_id), _region_name(data, r), Calendar.format_duration(int(best_days[r])), int(progress["total"]) - int(progress["met"]), Text.plural("happening", int(progress["total"]) - int(progress["met"]))]
	return ""


## GUIDE-280: a Qi Refining player or better who has never set foot in a region within 3 hops (realm gates respected) is told
## where the nearest one is, so a long stretch of cultivating has a place to go. "" when every region in reach was visited.
static func unvisited_region_hint(c: CharacterData, data: GameData, region_id: String) -> String:
	if c.realm_index < 1 or region_id == "" or not data.regions.has(region_id):
		return ""
	var map := _route_day_map(c, data, region_id, 3)
	var best_days: Dictionary = map["days"]
	for r: String in map["order"]:
		if r != region_id and not c.visited_regions.has(r):
			return "You have never been to %s (%s): see what it holds." % [_region_name(data, r), Calendar.format_duration(int(best_days[r]))]
	return ""


## GUIDE-146: when every fight in `region_id` is a sure win (>= OUTGROWN_SURE_CHANCE) and a region one route away
## holds a fair one (OUTGROWN_FAIR_MIN..OUTGROWN_FAIR_MAX), say where it is. "" otherwise.
static func outgrown_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary = {}) -> String:
	if c.realm_index <= NEWCOMER_MAX_REALM:
		return ""
	if region_id == "" or today < 0 or not data.regions.has(region_id):
		return ""
	var home := _rated_region_fights(c, data, region_id, today, flags)
	# GUIDE-174: a home with no fight left for you is outgrown too.
	for f in home:
		if float(f["chance"]) < OUTGROWN_SURE_CHANCE:
			return ""
	var map := _route_day_map(c, data, region_id, 1)
	var best_days: Dictionary = map["days"]
	for r: String in map["order"]:
		if r == region_id:
			continue
		var best: Dictionary = {}
		for f in _rated_region_fights(c, data, r, today, flags):
			var chance := float(f["chance"])
			if chance >= maxf(OUTGROWN_FAIR_MIN, float(f["floor"])) and chance <= OUTGROWN_FAIR_MAX and (best.is_empty() or chance > float(best["chance"])):
				best = f
		if not best.is_empty():
			return "Nothing here tests you any more: %s in %s (%s) is a fair fight (%d in 100)." % [best["name"], Exploration.region_name(data, r), Calendar.format_duration(int(best_days[r])), roundi(float(best["chance"]) * 100.0)]
	return ""


## GUIDE-086: the fight (in `region_id`) that practising `tech_id` one more level turns from a loss into a
## fair one, as {enemy, now, next, level}, or {} when none does (or no region/day, or the style is mastered).
static func practice_payoff(c: CharacterData, data: GameData, tech_id: String, region_id: String, today: int, flags: Dictionary = {}) -> Dictionary:
	if region_id == "" or today < 0 or not Techniques.knows(c, tech_id) or Techniques.is_mastered(c, data, tech_id):
		return {}
	# GUIDE-095: rated unhurt, so an injury the clinic fixes is not credited to practice.
	var tags: Array = data.regions.get(region_id, {}).get("encounter_tags", [])
	var best: Dictionary = {}
	var rated := 0
	var level_now := Techniques.level(c, tech_id)
	var saved_injuries: Dictionary = c.injuries
	var had_entry := c.techniques.has(tech_id)
	var saved_entry: Variant = c.techniques.get(tech_id)
	var fights: Array = Exploration.eligible_fights(c, data, tags, flags, Calendar.season_of(today), region_id, today)
	for enemy_id in fights:
		if rated >= FAIR_FIGHT_EXPLORE_MAX:
			break
		rated += 1
		var foe: Dictionary = data.enemies[enemy_id]
		c.injuries = {}
		var now := Combat.win_chance(c, data, foe)
		c.techniques[tech_id] = {"level": level_now + 1, "xp": 0.0}
		var next := Combat.win_chance(c, data, foe)
		if had_entry:
			c.techniques[tech_id] = saved_entry
		else:
			c.techniques.erase(tech_id)
		c.injuries = saved_injuries
		if now < FAIR_FIGHT_MIN_CHANCE and next >= 0.5 and next - now >= 0.1 and next > float(best.get("next", 0.0)):
			best = {"enemy": String(foe.get("name", enemy_id)), "now": now, "next": next, "level": Techniques.level(c, tech_id) + 1}
	return best


## "Practise <style> on the Techniques screen..." for a newcomer with a low-level fighting style, or "" (GUIDE-020).
## GUIDE-354: true when a dated card line is due within DATED_DUE_DAYS: the season task of this region in the last days of
## its season, or the sect duty month ending. Pure; false when `today` is unknown.
const DATED_DUE_DAYS := 3
static func dated_line_due(c: CharacterData, data: GameData, region_id: String, today: int) -> bool:
	if today < 0 or c == null:
		return false
	if not c.is_rogue() and Sects.duty_days_left(c) <= DATED_DUE_DAYS and Sects.duty_reminder(c, data) != "":  # owed, not met
		return true
	return Calendar.days_left_in_season(today) <= DATED_DUE_DAYS and _season_task_hint_base(c, data, region_id, today) != ""


static func practice_hint(c: CharacterData, data: GameData, region_id: String = "", today: int = -1, flags: Dictionary = {}, fallback: bool = false) -> String:
	var id := Techniques.practice_pick(c, data) if fallback else Techniques.practice_target(c, data)
	if id == "" or not Techniques.knows(c, id):  # GUIDE-351: only an art the player has learnt
		return ""
	if dated_line_due(c, data, region_id, today):  # GUIDE-354: no free day, no "practise" line
		return ""
	var days := Techniques.days_to_next(c, data, id)
	var lvl := Techniques.level(c, id)
	# GUIDE-125: the next level and its time first (the HUD shows only HEADLINE_CHARS), the reason last.
	var line := "Practise %s on the Techniques screen: " % data.techniques[id].name
	if days > 0:
		line += "level %d in about %s (level %d now)" % [lvl + 1, Calendar.format_duration(days), lvl]
	else:
		line += "level %d now" % lvl
	var payoff := practice_payoff(c, data, id, region_id, today, flags)
	if not payoff.is_empty():
		line += "; at level %d you would beat %s about %d times in 100, now %d" % [payoff["level"], Text.a(String(payoff["enemy"])), roundi(float(payoff["next"]) * 100.0), roundi(float(payoff["now"]) * 100.0)]
	return line + ". Each level raises your odds in a fight."


## True when a sect mission blocked only by items (or ready now) needs `item_id`, so a partial stack is not eaten (GUIDE-118, GUIDE-140).
static func _ready_mission_wants(c: CharacterData, data: GameData, item_id: String, flags: Dictionary) -> bool:
	return Sects.deliver_needs(c, data, flags).has(item_id)


## GUIDE-261: "Headman Zhou has work today: <deed> (<days>d, <stones> stones)." naming the best paying
## headman chore that passes Deeds.check right now; "" when every one is done or on cooldown.
static func headman_work_hint(c: CharacterData, data: GameData, flags: Dictionary, today: int) -> String:
	var best: Dictionary = {}
	var best_stones := -1
	for deed: Dictionary in Deeds.available(data, "headman", flags):
		if not String(deed["id"]).begins_with("chore_"):
			continue
		if Deeds.check(c, data, deed, flags, maxi(today, 0)) != "":
			continue
		var stones := int(deed.get("effects", {}).get("items", {}).get("spirit_stone", 0))
		if stones > best_stones:
			best_stones = stones
			best = deed
	if best.is_empty():
		return ""
	var terms := "%dd" % int(best.get("days", 0))
	if best_stones > 0:
		terms += ", %d stones" % best_stones
	return "Headman Zhou has work today: %s (%s)." % [String(best["name"]), terms]


## GUIDE-287: the Elder Mo goal and hint are over once you talked to him, reached Qi Refining or joined a sect. Pure.
static func past_elder_mo(c: CharacterData, flags: Dictionary) -> bool:
	# SIM-378: opening his dialogue (met flag) or knowing Basic Breathing also counts, not only the "where to begin" choice.
	return bool(flags.get(ELDER_MO_FLAG, false)) or flags.has(MET_FLAG + "elder_mo") or c.techniques.has("basic_breathing") \
		or c.realm_index >= 1 or not c.is_rogue()


## First-steps pointers for Mortal and Qi Refining players, most useful first.
static func _newcomer_hints(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int = -1, people: Dictionary = {}, favor: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	var breathing := c.techniques.is_empty() and data.techniques.has("basic_breathing")
	var technique_done := false
	var mo_near := elder_mo_walkable(c, data, region_id)
	if not past_elder_mo(c, flags) and mo_near:
		if breathing:
			out.append("Ask Elder Mo in Qingshi Village where to begin; he also teaches a breathing technique.")
			technique_done = true
		else:
			out.append("Ask Elder Mo in Qingshi Village where to begin.")
	if not Cultivation.is_at_bottleneck(c, data):
		for item_id in c.inventory:
			var item: Dictionary = data.items.get(item_id, {})
			var fx: Dictionary = item.get("effects", {})
			# Never steer a newcomer toward pills that burn lifespan or taint the heart.
			if c.item_count(item_id) > 0 and Items.feeds_cultivation(data, item_id) and Items.realm_block(c, data, item_id) == "" and not _ready_mission_wants(c, data, item_id, flags):
				var count := c.item_count(item_id)
				# GUIDE-131: qi past the bottleneck is lost; never steer a player to waste a pill.
				if Cultivation.fixed_qi(c, data, float(fx["qi"])) > 2.0 * Cultivation.qi_to_bottleneck(c, data):
					continue
				var qi := usable_qi(c, data, item_id, count)
				var rate := Cultivation.qi_per_day(c, data, float(best_qi_in_region(c, data, region_id, flags)["density"]))
				if rate <= 0.0:
					out.append("Use your %s (Inventory, I) to gather qi at once." % item["name"])
				else:
					var label: String = String(item["name"]) if count == 1 else "%d %s" % [count, Items.item_plural(data, item_id, count)]
					out.append("Use your %s (Inventory, I): %s qi at once, about %s of meditation here." % [label, Text.qi_amount(qi), Calendar.format_duration(maxi(1, ceili(qi / rate)))])
				break
		if out.is_empty() or not String(out[out.size() - 1]).begins_with("Use your"):
			var offer := qi_pill_offer_near(c, data, region_id, flags)
			if not offer.is_empty():
				var stall_when := String(offer.get("when", ""))
				var at := String(offer.get("where", "here"))
				var seller := "the %s" % offer["merchant"]
				if String(offer.get("keeper", "")) != "":  # GUIDE-357
					seller = place_with_keeper({"display_name": offer["merchant"], "keeper": offer["keeper"]})
				out.append("Buy %s with spare stones: %s %s sells them for %d stones%s, about %s of meditation each." % [Items.item_plural(data, String(offer["item_id"]), 2), seller, at, offer["price"], (" (" + stall_when.trim_prefix(", ") + ")") if stall_when != "" else "", Calendar.format_duration(int(offer["days"]))])
	var fighting := fighting_hint(c, data, region_id, people, favor, flags, today)
	if fighting != "":
		out.append(fighting)
	var practise := practice_hint(c, data, region_id, today, flags)
	if practise != "":
		out.append(practise)
	var armor := armor_hint(c, data, region_id, flags)
	if armor != "":
		out.append(armor)
	var equip_line := equip_hint(c, data)  # SIM-141
	if equip_line != "":
		out.append(equip_line)
	var starter_gear := starter_gear_hint(c, data, region_id, flags, today, people, favor)  # SIM-130
	if starter_gear != "":
		out.append(starter_gear)
	var body_art := treasury_body_art_hint(c, data)
	if body_art != "":
		out.append(body_art)
	if region_id == CHORE_REGION:
		var work := headman_work_hint(c, data, flags, today)
		if work != "":
			out.append(work)
	if c.techniques.is_empty() and not technique_done:
		out.append("Elder Mo in Qingshi Village teaches a breathing technique for free." if breathing and mo_near else TECHNIQUE_HINT)
	var sect := _sect_hint(c, data, region_id, today, flags, people)
	if sect != "":
		out.append(sect)
	return out


## SIM-198: a step's action, lower-cased: no "Goal: ", no ": reason" tail, no "(3d)", no trailing punctuation and no
## trailing " in <place>" / second " at <place>" clause ("Report at the Azure Cloud Hall in Azure Cloud Sect (2d): ..." -> "report at the azure cloud hall").
static func action_key(text: String) -> String:
	var t := text.trim_prefix("Goal: ").strip_edges().to_lower()
	var colon := t.find(": ")
	if colon > 0:
		t = t.substr(0, colon)
	var paren := t.find(" (")
	if paren > 0:
		t = t.substr(0, paren)
	t = t.rstrip(".,;:!…")
	if t.ends_with("..."):
		t = t.trim_suffix("...")
	var at_in := t.rfind(" in ")
	if at_in > 0:
		t = t.substr(0, at_in)
	var first_at := t.find(" at ")
	var last_at := t.rfind(" at ")
	if last_at > first_at and last_at > 0:
		t = t.substr(0, last_at)
	return t.strip_edges()


## SIM-198: two action keys are the same step when equal, or when one is the other cut short (at least 3 words).
static func same_action(a: String, b: String) -> bool:
	if a == "" or b == "":
		return false
	if a == b:
		return true
	var shorter := a if a.length() <= b.length() else b
	var longer := b if shorter == a else a
	return shorter.split(" ", false).size() >= 3 and longer.begins_with(shorter + " ")


## GUIDE-031: `hints` without the ones that only repeat the goal. The goal's capitalized words after
## its first word ("Talk to Elder Mo" -> Elder, Mo) name its subject; a hint containing all of them
## as whole words is dropped. A goal without such words drops nothing.
static func drop_goal_echoes(goal: String, hints: PackedStringArray, data: GameData = null) -> PackedStringArray:
	if goal.contains("Learn your first technique"):  # GUIDE-354: the generic technique tip repeats this goal
		var rest: PackedStringArray = []
		for h in hints:
			if h != TECHNIQUE_HINT and not h.begins_with("Learn a technique from a manual"):
				rest.append(h)
		hints = rest
	var goal_key := action_key(goal)
	if goal_key != "":  # SIM-198: a hint that is the goal's own step (same action, any trailing place) goes
		var rest2: PackedStringArray = []
		for h in hints:
			if not same_action(goal_key, action_key(h)):
				rest2.append(h)
		hints = rest2
	var text := goal.trim_prefix("Goal: ")
	if data != null:  # SIM-417: a region's full name and its short form are one word group ("Qingshi Village" -> "Qingshi")
		for rid: String in data.regions:
			var rname := String(data.regions[rid].get("name", ""))
			if rname != "" and text.contains(rname):
				text = text.replace(rname, Places.short_region_name(data, rid))
	var key_words: PackedStringArray = []
	var words := text.split(" ", false)
	for i in range(1, words.size()):
		var w := words[i].strip_edges()
		if w != "" and w[0] == w[0].to_upper() and w[0] != w[0].to_lower():
			key_words.append(w)
	if key_words.is_empty():
		return hints
	var kept: PackedStringArray = []
	for h in hints:
		var hint_words := h.split(" ", false)
		var echo := true
		for k in key_words:
			var found := false
			for hw in hint_words:
				if hw.trim_suffix(".").trim_suffix(",") == k:
					found = true
					break
			if not found:
				echo = false
				break
		if not echo:
			kept.append(h)
	return kept


## GUIDE-034: true when `line` repeats one of the journal's Goals lines, or is the breakthrough
## hint for the realm a "Reach <realm>" goal already names.
static func _echoes_goal(line: String, goal_lines: PackedStringArray) -> bool:
	for goal in goal_lines:
		if line == goal:
			return true
		if goal.begins_with("Reach ") and line.begins_with("You are ready to break through"):
			var subject := goal.get_slice(":", 0)
			if drop_goal_echoes(subject, PackedStringArray([line])).is_empty():
				return true
	return false


## The newcomer ladder: {text, done} in order.
static func first_goals(c: CharacterData, data: GameData, flags: Dictionary, region_id: String = "") -> Array[Dictionary]:
	var stage_3 := c.realm_index > 1 or (c.realm_index == 1 and c.stage >= 2)
	# GOAL-007: the village-life goals; a veteran (3rd Layer or beyond) is not dragged back to them.
	# SIM-123: a sect member standing at their own hall in another region (a Blood Lotus joiner in Withered Bone Marsh) is pointed
	# at what this region offers before a nine-day road back to Qingshi; a rogue who wandered off still learns Qingshi's goals.
	var fish_where := _first_place_of_type(data, "qingshi_village", "fishing")
	var field_where := _first_place_of_type(data, "qingshi_village", "field_plot")
	var cook_where := workshop_place(data, "qingshi_village")
	var forage_text := "Pick something by the path (herbs grow along the Qingshi roads)"
	var skip_cook := false
	if region_id != "" and region_id != "qingshi_village" and not c.is_rogue() and Sects.hall_name(data, region_id, c) != "":
		var here_fish := _first_place_of_type(data, region_id, "fishing")
		var here_field := _first_place_of_type(data, region_id, "field_plot")
		if here_fish != "" or here_field != "":
			fish_where = here_fish
			field_where = here_field
		if _first_place_of_type(data, region_id, "workshop") != "":
			cook_where = workshop_place(data, region_id)
		else:
			skip_cook = true  # no workshop here: a nine-day road for one meal is not a first goal
		if not (data.regions.get(region_id, {}).get("forage", {}).get("items", []) as Array).is_empty():
			forage_text = "Pick something by the path (herbs grow along the roads here)"
	var fish_or_farm := "Catch a fish" + (" at %s" % fish_where if fish_where != "" else "") + ", or bring in a harvest" + (" at %s" % field_where if field_where != "" else "")
	var rows: Array = [
		["Talk to Elder Mo in Qingshi Village", past_elder_mo(c, flags)],
		["Learn your first technique", not c.techniques.is_empty()],
		[forage_text, stage_3 or LifeStats.get_stat(c, "foraged") >= 1],
		[fish_or_farm, stage_3 or not c.catch_log.is_empty() or LifeStats.get_stat(c, "harvests") >= 1],
		["Cook a meal" + (" at %s" % cook_where if cook_where != "" else ""), stage_3 or skip_cook or not c.cooked_meals.is_empty()],
		["Learn a fighting style", Techniques.knows_kind(c, data, "combat")],
		["Reach Qi Refining", c.realm_index >= 1],
		[_rogue_goal_text(c, data, region_id), not c.is_rogue() or LifeStats.get_stat(c, "encounters") >= 5],
		["Win your first fight", LifeStats.get_stat(c, "fights_won") >= 1],
		["Reach the 3rd Layer of Qi Refining", stage_3],
	]
	var out: Array[Dictionary] = []
	for row: Array in rows:
		out.append({"text": row[0], "done": row[1]})
	return out


## SIM-125: the rogue's goal row. A rogue with an accepting sect's hall in this region keeps "Join a sect, or ...";
## otherwise it names where to explore and how far along: "Explore the wilds as a rogue: Village Outskirts or Misty Forest (2/5 outings)".
static func _rogue_goal_text(c: CharacterData, data: GameData, region_id: String) -> String:
	var plain := "Join a sect, or explore the wilds as a rogue"
	# Review: a done row keeps one text everywhere; hud.gd's "Goal done" banner compares done texts, so a region-dependent
	# done text would re-announce the goal on every trip.
	if not c.is_rogue() or LifeStats.get_stat(c, "encounters") >= 5:
		return plain
	for sect_id: String in Sects.accepting_sects(c, data):
		if region_id != "" and Sects.home_region(data, sect_id) == region_id:
			return plain
	var places := rogue_explore_places(c, data, region_id if region_id != "" else String(data.start_region))
	if places.is_empty():
		return plain
	return "Explore the wilds as a rogue: %s (%d/5 outings)" % [" or ".join(places), mini(5, LifeStats.get_stat(c, "encounters"))]


## SIM-125: up to two explore places to try: the first one in `region_id`, then the first one in the nearest
## other region (fewest route days) that has one. [] when no region has any.
static func rogue_explore_places(c: CharacterData, data: GameData, region_id: String) -> Array[String]:
	var out: Array[String] = []
	var here := _first_place_of_type(data, region_id, "explore")
	if here != "":
		out.append(here)
	var map := _route_day_map(c, data, region_id, NEAREST_HOPS)
	for r: String in map["order"]:
		if r == region_id:
			continue
		var there := _first_place_of_type(data, r, "explore")
		if there != "":
			out.append(there)
			break
	return out


## WU-567: who or where the first unfinished first goal points at: {"npc": id} or {"place": display name}, `{}` when
## it has no target or the ladder is done. The fighting-style row names the teacher `style_teacher` finds (needs `npcs`).
static func goal_target(c: CharacterData, data: GameData, flags: Dictionary, npcs: Dictionary = {}, region_id: String = "", favor: Dictionary = {}) -> Dictionary:
	if goal_ladder_id(c, data, flags) == "sect":  # SECT-035: report and mission rows point at the hall
		var rows := sect_goals(c, data, flags)
		var home := String(data.sects[c.sect["id"]].home_region)
		for i in rows.size():
			if bool(rows[i]["done"]):
				continue
			var text := String(rows[i]["text"])
			if (text.begins_with("Report") or text.begins_with("Finish") or text.begins_with("Claim")) and home != "" and region_id == home:
				var hall := Sects.hall_name(data, home, c)
				return {"place": hall} if hall != "" else {}
			return {}
		return {}
	var goals := first_goals(c, data, flags, region_id)
	for i in goals.size():
		if bool(goals[i]["done"]):
			continue
		match i:
			0:
				return {"npc": "elder_mo"}
			3:
				var fish := _first_place_of_type(data, data.start_region, "fishing")
				var field := _first_place_of_type(data, data.start_region, "field_plot")
				return {"place": fish if fish != "" else field} if (fish != "" or field != "") else {}
			4:
				var cook := _first_place_of_type(data, data.start_region, "workshop")
				return {"place": cook} if cook != "" else {}
			7:
				if c.is_rogue():
					var wild := rogue_explore_places(c, data, region_id if region_id != "" else String(data.start_region))
					return {"place": wild[0]} if not wild.is_empty() else {}
				return {}
			5:
				var t := style_teacher(c, npcs, data, region_id if region_id != "" else data.start_region, favor)
				return {"npc": String(t["npc_id"])} if not t.is_empty() else {}
			_:
				return {}
	return {}


## World flag set when the player opens a sect hall's menu (GOAL-009).
const SECT_HALL_FLAG := "visited_sect_hall"


## GUIDE-273: a "Reach the Nth Layer" goal with its first step: meditate, and about how long it takes at ordinary qi.
## `target_stage` is 0-based. Qi Refining only; otherwise (or once reached) `label` unchanged.
static func _layer_goal_text(c: CharacterData, data: GameData, label: String, target_stage: int) -> String:
	if c.realm_index != 1 or c.stage >= target_stage:
		return label
	var per_day := Cultivation.qi_per_day(c, data, 1.0)
	if per_day <= 0.0:
		return label
	var realm: RealmDef = data.realms[c.realm_index]
	var remaining := realm.qi_required(c.stage) - c.qi
	for stage in range(c.stage + 1, target_stage):
		remaining += realm.qi_required(stage)
	var days := maxi(1, ceili(remaining / per_day - 0.000001))
	return "%s: meditate (Cultivate on the action menu), about %s at ordinary qi" % [label, Calendar.format_duration(days)]


## SIM-150: the post-Qi-Refining twin of `_layer_goal_text`: "Reach <realm> Middle: meditate, about N at ordinary qi (clause)".
## `target_stage` is 0-based; any other realm, or a stage already reached, gets `label` unchanged.
static func _stage_goal_text(c: CharacterData, data: GameData, label: String, realm_index: int, target_stage: int, density: float = 1.0, region_id: String = "", flags: Dictionary = {}) -> String:
	if c.realm_index != realm_index or c.stage >= target_stage:
		return label
	var per_day := Cultivation.qi_per_day(c, data, 1.0)
	if per_day <= 0.0:
		return label
	var realm: RealmDef = data.realms[c.realm_index]
	var remaining := realm.qi_required(c.stage) - c.qi
	for stage in range(c.stage + 1, target_stage):
		remaining += realm.qi_required(stage)
	var days := maxi(1, ceili(remaining / per_day - 0.000001))
	var clause := ""
	if region_id != "":
		clause = _goal_speedup_clause(c, data, density, region_id, flags, days)
		if clause == "" and days > LONG_GOAL_DAYS:
			clause = _long_goal_speedup(c, data, density, region_id, flags, days)
	return "%s: meditate, about %s at ordinary qi%s" % [label, Calendar.format_duration_rough(days), clause]


## GOAL-008: goals that lead out of the village, shown one at a time once the first ladder is done.
## A veteran (Foundation or above) sees them done. Day counts and names come from data.
static func road_goals(c: CharacterData, data: GameData, flags: Dictionary, today: int = 0) -> Array[Dictionary]:
	var vet := c.realm_index >= 2
	var start: String = data.start_region
	var rows: Array = []
	var first_hop := _first_route_from(data, start, "misty_forest")
	if first_hop != "":
		var days := route_days(c, data, start, first_hop)
		rows.append(["Walk to %s (%d days from %s)" % [_region_name(data, first_hop), days, _region_name(data, start)], vet or c.visited_regions.has(first_hop)])
	if data.regions.has("fallen_star_market"):
		rows.append(["Visit %s: armor, weapons and manuals are sold there" % _region_name(data, "fallen_star_market"), vet or c.visited_regions.has("fallen_star_market")])
	var great_text := "Beat a great beast"
	var best := _best_great(c, data, today)
	var skip_great := false
	var rate_note := ""
	var no_beast_yet := false
	if best.is_empty():
		best = _next_great(c, data, today)
		best["chance"] = -1.0
		# GUIDE-277: no great beast of this realm yet (before Foundation): a goal nobody can act on waits.
		no_beast_yet = not vet and c.great_beasts.is_empty()
	var best_rid: String = best["region"]
	var best_day: int = best["day"]
	if best_rid != "":
		var away := best_day - today
		var when := "today" if away == 0 else ("tomorrow" if away == 1 else "in %d days" % away)
		var chance := float(best["chance"])
		var odds := ""
		if chance >= 0.0:
			odds = "; %s, %d in 100" % [Combat.label_for_chance(chance), roundi(chance * 100.0)]
			if chance < 0.5:
				skip_great = true
				var prep := prep_step(c, data, Wildlife.active_great_enemy(c, data, best_rid), start, today, flags)
				rate_note = " (%s)" % String(prep["text"]) if String(prep["text"]) != "" else " (%s now; come back stronger)" % Combat.label_for_chance(chance)
				odds = ""
		great_text += " (the next one: %s in %s, %s, %s%s)" % [Wildlife.display_name(data, Wildlife.active_great_enemy(c, data, best_rid), true), _region_name(data, best_rid), Calendar.weekday_name(best_day), when, odds]
		var rumor := Wildlife.rumor_of(data, best_rid, c)
		if rumor != "":
			great_text += ". Hunters say: " + rumor
		great_text += rate_note
	if no_beast_yet:
		skip_great = true
		if best_rid == "":  # REVIEW: only when no great beast meets this realm; a Qi Refining beast that is just far off keeps its name
			great_text = "Later: beat a great beast once you reach %s" % data.realms[2].name
	rows.append([great_text, vet or not c.great_beasts.is_empty(), skip_great and not vet and c.great_beasts.is_empty()])
	rows.append(["Finish a bounty", vet or LifeStats.get_stat(c, "bounties_done") >= 1])
	var found := false
	for key: String in flags:
		if key.begins_with("discovered_") and bool(flags[key]):
			found = true
			break
	rows.append(["Find a region's hidden discovery", vet or found])
	# GOAL-009: the sect road. A rogue who has stood in a sect hall and walked away has chosen too.
	rows.append(["Join a sect, or stay free (a sect hall takes recruits)", vet or not c.is_rogue() or bool(flags.get(SECT_HALL_FLAG, false))])
	rows.append(["Take a sect mission or a bounty", vet or LifeStats.get_stat(c, "missions_done") >= 1 or LifeStats.get_stat(c, "bounties_done") >= 1 or not c.bounty.is_empty()])
	rows.append([_layer_goal_text(c, data, "Reach the 6th Layer of Qi Refining", 5), vet or (c.realm_index == 1 and c.stage >= 5)])  # stage is 0-based: 5 = 6th Layer
	# GOAL-010: the last stretch of Qi Refining.
	rows.append([_layer_goal_text(c, data, "Reach the 9th Layer of Qi Refining", 8), vet or (c.realm_index == 1 and c.stage >= 8)])  # 8 = 9th Layer, the last
	var pill_text := "Get a %s pill" % data.realms[mini(c.realm_index + 1, data.realms.size() - 1)].name
	var where := _foundation_pill_where(c, data)
	if where != "":
		pill_text += ": " + where
	rows.append([pill_text, vet or c.breakthrough_pill != "" or not breakthrough_items(c, data).is_empty()])
	rows.append(["Attempt %s (now %d%%)" % [data.realms[mini(c.realm_index + 1, data.realms.size() - 1)].name, roundi(Cultivation.breakthrough_chance(c, data) * 100)],
		vet or LifeStats.get_stat(c, "breakthroughs") + LifeStats.get_stat(c, "breakthroughs_failed") >= 1 or c.breakthrough_failures >= 1])
	if c.realm_index >= 2:
		for extra: Dictionary in _core_road_rows(c, data, today):
			rows.append([extra["text"], extra["done"]])
	var out: Array[Dictionary] = []
	for row: Array in rows:
		var entry := {"text": row[0], "done": row[1]}
		if row.size() > 2 and bool(row[2]):
			entry["skip"] = true  # GUIDE-271: unfinished, but the HUD goal passes it by
		out.append(entry)
	return out


## GOAL-011: the four Foundation road goals as {text, done, region} (region "" = none). Only built from
## Foundation on; a veteran (Core Formation or beyond) sees them done. The great-beast row is left out
## when no unbeaten beast of this realm is left.
static func _core_road_rows(c: CharacterData, data: GameData, today: int) -> Array[Dictionary]:
	var vet := c.realm_index >= 3
	var rows: Array[Dictionary] = []
	var next_name: String = data.realms[mini(c.realm_index + 1, data.realms.size() - 1)].name
	rows.append({"text": _stage_goal_text(c, data, "Reach %s Middle" % data.realms[2].name, 2, 1), "done": vet or (c.realm_index == 2 and c.stage >= 1), "region": ""})
	# GOAL-012: the realm each win happened in is recorded; the soonest beast not yet beaten in Foundation is named (return beasts too).
	var next_great := _next_great(c, data, today, "", true)
	var beast_rid: String = next_great["region"]
	if beast_rid != "":
		var away: int = int(next_great["day"]) - today
		var when := "today" if away == 0 else ("tomorrow" if away == 1 else "in %d days" % away)
		var enemy := Wildlife.active_great_enemy(c, data, beast_rid)
		var rumor := Wildlife.rumor_of(data, beast_rid, c)
		var line := "Beat a great beast of your realm: %s walks %s on %s" % [Wildlife.display_name(data, enemy, true), _region_name(data, beast_rid), Calendar.weekday_name(int(next_great["day"]))] + (" (%s)" % when)
		if rumor != "":
			line += ". Hunters say: " + rumor
		rows.append({"text": line, "done": vet or _won_great_in_foundation(c), "region": beast_rid})
	var pill_text := "Get %s pill" % Text.a(next_name)
	var where := _foundation_pill_where(c, data)
	if where != "":
		pill_text += ": " + where
	var pill_region := "" if where.begins_with("the sect treasury") else _foundation_pill_region(c, data)
	rows.append({"text": pill_text, "done": vet or c.breakthrough_pill != "" or not breakthrough_items(c, data).is_empty(), "region": pill_region})
	rows.append({"text": "Reach %s Peak, then attempt %s (now %d%%)" % [data.realms[2].name, next_name, roundi(Cultivation.breakthrough_chance(c, data) * 100)], "done": vet or c.breakthrough_failures >= 1, "region": ""})
	return rows


## GOAL-012: true when any great beast fell while the player was in Foundation or above.
static func _won_great_in_foundation(c: CharacterData) -> bool:
	for enemy_id: String in c.great_beast_realms:
		if int(c.great_beast_realms[enemy_id]) >= 2:
			return true
	return false


## GOAL-010: where to get the next realm's pill: the sect treasury when `c`'s rank reaches it, else the
## cheapest known seller ("" when none is known).
static func _foundation_pill_where(c: CharacterData, data: GameData) -> String:
	var entry := sect_pill_entry(c, data)
	if not entry.is_empty() and int(c.sect.get("rank", 0)) >= int(entry["min_rank"]):
		return "the sect treasury for %d contribution" % int(entry["cost"])
	var pill := next_realm_pill(c, data)
	if pill.is_empty():
		return ""
	var source := Items.sources(data, String(pill["id"]))[0]
	if source.begins_with("Sold at "):
		return source.substr(0, 1).to_lower() + source.substr(1) + " for %d" % int(pill.get("price", 0))
	return source


## GOAL-010: the region of the cheapest seller of the next realm's pill ("" when none).
static func _foundation_pill_region(c: CharacterData, data: GameData) -> String:
	var pill := next_realm_pill(c, data)
	if pill.is_empty():
		return ""
	for rid: String in data.regions:
		for place: Dictionary in data.regions[rid].get("places", []):
			if String(place.get("type", "")) == "merchant" and Items.merchant_sells(data, pill, place.get("stock_tags", []), int(place.get("max_price", 0))):
				return rid
	return ""


## CAL-005: the region of the soonest great-beast walk this realm can meet and has not won ({"region": "", "day": -1} when none; ties: region order).
## `min_realm` (REVIEW of GOAL-011): when set, only great beasts gated at that realm id count.
## `foundation_goal` (GOAL-012): count a kind as unbeaten until it fell in Foundation or above, and name a region's return beast.
static func _next_great(c: CharacterData, data: GameData, today: int, min_realm: String = "", foundation_goal: bool = false) -> Dictionary:
	var best_rid := ""
	var best_day := -1
	for rid: String in data.regions:
		var def: Dictionary = data.regions[rid].get("roamers", {}).get("great", {})
		if def.is_empty():
			continue
		if foundation_goal:
			if int(c.great_beast_realms.get(Wildlife.active_great_enemy(c, data, rid), -1)) >= 2:
				continue
		elif c.great_beasts.has(String(def.get("enemy", ""))):
			continue
		if min_realm != "" and String(def.get("min_realm", "")) != min_realm:
			continue
		var nd := Wildlife.next_great_day(data, rid, today, c.realm_index, c)
		if nd < 0:
			continue  # REVIEW: never name a great beast this realm cannot meet (the Ridge's ram needs Foundation)
		if best_day < 0 or nd < best_day:
			best_day = nd
			best_rid = rid
	return {"region": best_rid, "day": best_day}


## GUIDE-271: the great beast worth walking to: of the open-road regions whose next great day is within 30 days, the one
## with the highest win chance >= FAIR_FIGHT_MIN_CHANCE (ties: soonest), else the soonest. {region, day, enemy, chance}, {} when none.
const GREAT_GOAL_DAYS := 30
static var _great_cache: Dictionary = {}
static func _best_great(c: CharacterData, data: GameData, today: int) -> Dictionary:
	# The win chance moves with gear, techniques and stats within a day (Combat.fight_fingerprint), and a beaten beast drops out.
	var key := "%d|%d|%d|%d|%d|%s" % [data.get_instance_id(), c.get_instance_id(), today, c.realm_index, c.stage, Combat.fight_fingerprint(c)] + "|" + ",".join(PackedStringArray(c.great_beasts.keys()))
	if _great_cache.has(key):
		return _great_cache[key]
	if _great_cache.size() > 16:
		_great_cache.clear()
	var best := {}
	for rid: String in data.regions:
		var def: Dictionary = data.regions[rid].get("roamers", {}).get("great", {})
		if def.is_empty() or c.great_beasts.has(String(def.get("enemy", ""))):
			continue
		var nd := Wildlife.next_great_day(data, rid, today, c.realm_index, c)
		if nd < 0 or nd - today > GREAT_GOAL_DAYS or route_days(c, data, data.start_region, rid) < 0:
			continue
		var enemy_id := Wildlife.active_great_enemy(c, data, rid)
		if not data.enemies.has(enemy_id):
			continue
		var foe: Dictionary = data.enemies[enemy_id]
		var chance := float(_with_probe(c, "injuries", {}, func() -> Variant: return Combat.win_chance(c, data, foe)))
		var cand := {"region": rid, "day": nd, "enemy": enemy_id, "chance": chance}
		if best.is_empty() or _great_better(cand, best):
			best = cand
	_great_cache[key] = best
	return best


static func _great_better(a: Dictionary, b: Dictionary) -> bool:
	var a_ok := float(a["chance"]) >= FAIR_FIGHT_MIN_CHANCE
	var b_ok := float(b["chance"]) >= FAIR_FIGHT_MIN_CHANCE
	if a_ok != b_ok:
		return a_ok
	if a_ok and not is_equal_approx(float(a["chance"]), float(b["chance"])):
		return float(a["chance"]) > float(b["chance"])
	return int(a["day"]) < int(b["day"])


## WU-439: the region the first unfinished road goal points at ("" when all done or that goal has no region).
static func road_goal_region(c: CharacterData, data: GameData, flags: Dictionary, today: int = 0) -> String:
	var regions: Array[String] = []
	var first_hop := _first_route_from(data, data.start_region, "misty_forest")
	if first_hop != "":
		regions.append(first_hop)
	if data.regions.has("fallen_star_market"):
		regions.append("fallen_star_market")
	var bg := _best_great(c, data, today)
	regions.append(String(bg["region"]) if not bg.is_empty() else String(_next_great(c, data, today)["region"]))
	regions.append_array(["", "", "", "", "", ""])  # bounty, discovery, sect, mission, 6th layer, 9th layer
	var sect_pill := _foundation_pill_where(c, data).begins_with("the sect treasury")
	regions.append("" if sect_pill else _foundation_pill_region(c, data))
	regions.append("")  # attempt Foundation
	if c.realm_index >= 2:
		for extra: Dictionary in _core_road_rows(c, data, today):
			regions.append(String(extra["region"]))
	var goals := road_goals(c, data, flags, today)
	for i in goals.size():
		if not bool(goals[i]["done"]) and not bool(goals[i].get("skip", false)):
			return regions[i] if i < regions.size() else ""
	return ""


## SIM-240: the contest steps back from the HUD Goal line until it is this many days away.
const CONTEST_GOAL_DAYS := 30


## SECT-035: the new disciple's first goals (report, lecture, mission, first promotion). [] for rogues.
static func sect_goals(c: CharacterData, data: GameData, flags: Dictionary, today: int = -1, region_id: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if c.is_rogue() or not data.sects.has(c.sect["id"]):
		return out
	var sect: SectDef = data.sects[c.sect["id"]]
	if int(c.sect["rank"]) >= 1:
		return _rank_goals(c, data, sect)
	var home := String(sect.home_region)
	var hall := Sects.hall_name(data, home, c) if home != "" else ""
	var where := "the sect hall"
	if hall != "":
		where = hall
	if home != "":
		where += " in " + _region_name(data, home)
	out.append({"text": "Report at %s" % where, "done": not Sects.needs_report(c)})
	var lecture := Sects.lecture_def(c, data)
	if not lecture.is_empty():
		out.append({"text": "Attend %s" % String(lecture.get("name", "the lecture")), "done": LifeStats.get_stat(c, "lectures_attended") >= 1})
	var board := "the sect hall" if hall == "" else hall
	var mission_done := LifeStats.get_stat(c, "missions_done") >= 1 or int(c.sect.get("contribution", 0)) > 0
	out.append({"text": "Finish a sect mission (board at %s)" % board, "done": mission_done})
	if sect.ranks.size() > 1:
		var summary := Sects.promotion_summary(c, data)
		var text := "Rise to %s" % sect.rank_name(1)
		var far_contest := false
		if String(summary["next_needs"]) != "" and int(c.sect["rank"]) == 0:
			var needs := String(summary["next_needs"])
			if today >= 0 and Sects.next_by_contest(c, data):  # SIM-216: the days left, and one step until then
				needs = needs.replace(Sects.contest_need(c, data), Sects.contest_need(c, data, today))
				text += ": " + needs
				text = _contest_goal_with_step(c, data, text, today, flags, region_id)
				far_contest = Sects.days_until_contest(c, data, today) > CONTEST_GOAL_DAYS
			else:
				text += ": " + needs
		var row := {"text": text, "done": int(c.sect["rank"]) >= 1}
		if far_contest:
			row["skip"] = true  # SIM-240: the HUD passes a contest more than 30 days off; the journal (no `today`) still lists it
			row["far_contest"] = true
		out.append(row)
	return out


## SIM-216: ends the contest goal with "; until then: <training step>" when the contest is over 30 days off and the
## whole line stays within the HUD hint budget (84 characters); otherwise the goal unchanged.
static func _contest_goal_with_step(c: CharacterData, data: GameData, text: String, today: int, flags: Dictionary, region_id: String) -> String:
	var step := contest_training_hint(c, data, today, flags, region_id)
	if step == "":
		return text
	var clause := step.substr(0, 1).to_lower() + step.substr(1)
	var cut := clause.find(" (")
	if cut > 0:
		clause = clause.substr(0, cut)
	var line := "%s; until then: %s" % [text, clause]
	return line if line.length() <= 84 else text


## GUIDE-346: the treasury goal with the balance ("Claim X from the treasury (64/200)"); under half the cost it names where
## contribution comes from ("...: sect missions at Azure Cloud Hall"); at full balance it reads "Claim X now (200/200)".
## Never longer than 84 characters (the HUD hint budget): the place, then the mission clause, is dropped first.
static func perk_goal_text(c: CharacterData, data: GameData, sect: SectDef, item_name: String, cost: int) -> String:
	var have := Sects.contribution_balance(c)
	if have >= cost:
		return "Claim %s now (%d/%d)" % [item_name, have, cost]
	var base := "Claim %s from the treasury (%d/%d)" % [item_name, have, cost]
	if have * 2 >= cost:
		return base
	var home := String(sect.home_region)
	var hall := Sects.hall_name(data, home, c) if home != "" else ""
	for tail: String in ["sect missions at %s" % hall if hall != "" else "", "sect missions"]:
		var compact := "Claim %s (%d/%d)" % [item_name, have, cost]  # "from the treasury" goes first when the line is long
		for head: String in [base, compact]:
			if tail != "" and head.length() + 2 + tail.length() <= 84:
				return "%s: %s" % [head, tail]
	return base


## SIM-249: what follows "Finish a mission for an Inner Disciple" on the rank goal: the best tier mission and what it
## lacks (": Replenish the Mountain Array needs 2 Azure Crystal, 1 Earth Vein Jade"). "" at other ranks or once done. <= 70 chars. Pure.
const RANK_NOTE_MAX_LEN := 70

static func rank_tier_mission_note(c: CharacterData, data: GameData, flags: Dictionary = {}) -> String:
	if c.is_rogue() or int(c.sect["rank"]) != 1 or LifeStats.get_stat(c, "rank_missions_done") >= 1:
		return ""
	var doable := ""
	var delivery := ""
	var fight := ""
	var fight_odds := -1.0
	for id: String in Sects.available_missions(c, data, flags):
		var m: Dictionary = data.sect_missions[id]
		if int(m.get("min_rank", 0)) != 1 or data.realm_index_of(String(m.get("min_realm", "mortal"))) > c.realm_index:
			continue
		var enemy_id := String(m.get("enemy", ""))
		var is_fight := enemy_id != "" and data.enemies.has(enemy_id)
		var odds := Combat.win_chance(c, data, data.enemies[enemy_id]) if is_fight else 1.0
		if Sects.check_mission(c, data, id, flags) == "" and odds >= RANK_MISSION_MIN_ODDS:
			if doable == "" or id < doable:
				doable = id
		elif not is_fight and not m.get("requires", {}).get("items", {}).is_empty() and Sects.only_items_missing(c, data, id):
			if delivery == "" or id < delivery:
				delivery = id
		elif is_fight and odds > fight_odds:
			fight = id
			fight_odds = odds
	if doable != "":
		var m: Dictionary = data.sect_missions[doable]
		var d := Sects.mission_danger(c, data, doable)
		if String(m.get("enemy", "")) != "":
			return _fit_note(": %s%s" % [String(m["name"]), " (%s)" % d if d != "" else ""])
		return _fit_note(": %s is ready at the hall" % String(m["name"]))
	if delivery != "":
		var m: Dictionary = data.sect_missions[delivery]
		var needed: Dictionary = m["requires"]["items"]
		var parts: Array[String] = []
		var counted: Array[String] = []
		for item_id: String in needed:
			var n := int(needed[item_id])
			var nm := String(data.items.get(item_id, {}).get("name", item_id))
			var own := c.item_count(item_id)
			parts.append("%d %s" % [n, nm] + (" (%d)" % own if own > 0 else ""))
			counted.append("%d %s" % [n, nm])
		var plain: Array[String] = []
		for item_id: String in needed:
			plain.append(String(data.items.get(item_id, {}).get("name", item_id)))
		var head := ": %s needs " % String(m["name"])
		for forms: Array in [parts, counted, plain, plain.slice(0, 1)]:
			var t := head + ", ".join(PackedStringArray(forms))
			if t.length() <= RANK_NOTE_MAX_LEN:
				return t
		return _fit_note(head + plain[0])
	if fight != "":
		var m: Dictionary = data.sect_missions[fight]
		return _fit_note(": %s, %d in 100 now" % [String(m["name"]), int(round(fight_odds * 100.0))])
	return ""


static func _fit_note(t: String) -> String:
	return t if t.length() <= RANK_NOTE_MAX_LEN else t.substr(0, RANK_NOTE_MAX_LEN - 3) + "..."


## SECT-042: the goals after the first rank, read from sects.json: the rank's treasury item, a mission of the
## rank's tier, the realm and the contribution the next rank asks. Rows the sect's data does not have are skipped.
static func _rank_goals(c: CharacterData, data: GameData, sect: SectDef) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rank := int(c.sect["rank"])
	var cheapest: Dictionary = {}
	# perk_buys / rank_missions_done are lifetime counts, so the perk and tier-mission rows only fit the first rank
	# after rank 0 (at rank 2+ they would read done from the rank-1 purchase/mission).
	for entry: Dictionary in sect.shop:
		if rank == 1 and int(entry.get("min_rank", 0)) == rank and (cheapest.is_empty() or int(entry["contribution"]) < int(cheapest["contribution"])):
			cheapest = entry
	if not cheapest.is_empty():
		var item_name := String(data.items.get(String(cheapest["item_id"]), {}).get("name", cheapest["item_id"]))
		out.append({"key": "perk", "text": perk_goal_text(c, data, sect, item_name, int(cheapest["contribution"])), "done": LifeStats.get_stat(c, "perk_buys") >= 1})
	var tier_mission := false
	for mission: Dictionary in data.sect_missions.values():
		if rank == 1 and int(mission.get("min_rank", 0)) == rank and Sects.mission_offered(c, data, mission, {}) and data.realm_index_of(String(mission.get("min_realm", "mortal"))) <= c.realm_index:
			tier_mission = true
			break
	if tier_mission:
		var head := "Finish a mission for %s" % SeasonTasks.a_or_an(sect.rank_name(rank))
		var done_m := LifeStats.get_stat(c, "rank_missions_done") >= 1
		out.append({"key": "rank_mission", "text": head if done_m else head + rank_tier_mission_note(c, data), "done": LifeStats.get_stat(c, "rank_missions_done") >= 1})
	if rank + 1 < sect.ranks.size():
		var def: Dictionary = sect.ranks[rank + 1]
		var min_realm := data.realm_index_of(String(def.get("min_realm", "mortal")))
		if String(def.get("trial", "")) != "" and min_realm > 0:
			var label: String = data.realms[min_realm].stage_label(int(def.get("min_stage", 0))) if int(def.get("min_stage", 0)) > 0 else data.realms[min_realm].name
			var realm_done: bool = c.realm_index > min_realm or (c.realm_index == min_realm and c.stage >= int(def.get("min_stage", 0)))
			var days := -1 if realm_done else _days_to_realm_gate(c, data, min_realm, int(def.get("min_stage", 0)))
			var when := " (~%d day%s)" % [days, "" if days == 1 else "s"] if days > 0 else ""
			out.append({"key": "realm", "text": "Cultivate to %s%s for the %s trial" % [label, when, sect.rank_name(rank + 1)], "done": realm_done})
		var need := int(def.get("contribution", 0))
		if need > 0:
			out.append({"key": "contribution", "text": "Earn %d contribution for %s" % [need, sect.rank_name(rank + 1)], "done": int(c.sect.get("contribution", 0)) >= need})
	return out


## SECT-035: a sect member before Foundation with a sect goal still open.
static func sect_goals_active(c: CharacterData, data: GameData, flags: Dictionary) -> bool:
	if c.is_rogue() or c.realm_index > 1:
		return false
	for goal in sect_goals(c, data, flags):
		if not goal["done"] and String(goal.get("key", "")) != "realm":  # SECT-042: the realm row never holds the ladder open
			return true
	return false


static func _first_route_from(data: GameData, from_id: String, to_id: String) -> String:
	for r: Dictionary in data.regions.get(from_id, {}).get("routes", []):
		if String(r.get("to", "")) == to_id:
			return to_id
	return ""


static func road_goals_active(c: CharacterData, data: GameData, flags: Dictionary) -> bool:
	if c.realm_index >= 3 or not first_goals_done(c, data, flags):
		return false
	for goal in road_goals(c, data, flags):
		if not goal["done"]:
			return true
	return false


## The display name of the first place of `type` in a region ("" when none).
static func _first_place_of_type(data: GameData, region_id: String, type: String) -> String:
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(place.get("type", "")) == type:
			return String(place.get("display_name", place.get("name", "")))
	return ""


static func first_goals_done(c: CharacterData, data: GameData, flags: Dictionary) -> bool:
	for goal in first_goals(c, data, flags):
		if not goal["done"]:
			return false
	return true


const BEAT_REALM_FLAG := "beat_realm_"


## World flag set when the player wins a real fight against a foe of this realm.
static func beat_realm_flag(realm_id: String) -> String:
	return BEAT_REALM_FLAG + realm_id


## The Foundation Establishment ladder (FOUND-004): {text, done} in order.
static func foundation_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	var rows: Array = [
		[_stage_goal_text(c, data, "Reach Foundation Establishment Middle", 2, 1, density, region_id, flags), c.realm_index > 2 or (c.realm_index == 2 and c.stage >= 1)],
		["Learn a body art and wear armor", Techniques.knows_kind(c, data, "body") and String(c.equipment.get("armor", "")) != ""],
		["Win a fight against a Foundation foe", bool(flags.get(beat_realm_flag("foundation_establishment"), false))],
		["Claim a cave abode" + ("" if c.abode != "" else _abode_seat_clause(c, data, region_id)), c.abode != ""],
		["Temper your body to its first stage", c.body_stage >= 1],
		["Found a clan or rise to Inner Disciple", clan != null or (not c.is_rogue() and int(c.sect["rank"]) >= 2)],
	]
	var out: Array[Dictionary] = []
	for row: Array in rows:
		out.append({"text": row[0], "done": row[1]})
	return out


## True while the player is in Foundation Establishment with goals left.
static func foundation_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	if c.realm_index != 2:
		return false
	for goal in foundation_goals(c, data, flags, clan):
		if not goal["done"]:
			return true
	return false


## The Core Formation ladder (CORE-001): {text, done} in order.
static func core_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	var core := data.realm_index_of("core_formation")
	var rows: Array = [
		[_stage_goal_text(c, data, "Reach Core Formation Middle", core, 1, density, region_id, flags), c.realm_index > core or (c.realm_index == core and c.stage >= 1)],
		["Win a fight against a Core Formation foe", bool(flags.get(beat_realm_flag("core_formation"), false))],
		["Clear a secret realm floor", LifeStats.get_stat(c, "realm_floors_cleared") >= 1],
		["Temper your body to Golden Body", c.body_stage >= 4],
	]
	var out: Array[Dictionary] = []
	for row: Array in rows:
		out.append({"text": row[0], "done": row[1]})
	return out


## True while the player is in Core Formation with goals left.
static func core_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	if c.realm_index != data.realm_index_of("core_formation"):
		return false
	for goal in core_goals(c, data, flags, clan):
		if not goal["done"]:
			return true
	return false


## The Nascent Soul ladder (NS-007): {text, done} in order.
static func nascent_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	var nascent := data.realm_index_of("nascent_soul")
	var rows: Array = [
		[_stage_goal_text(c, data, "Reach Nascent Soul Middle", nascent, 1, density, region_id, flags), c.realm_index > nascent or (c.realm_index == nascent and c.stage >= 1)],
		["Win a fight against a Nascent Soul foe", bool(flags.get(beat_realm_flag("nascent_soul"), false))],
		["Claim an inheritance", LifeStats.get_stat(c, "inheritances_claimed") >= 1],
	]
	var body_stages := BodyTempering.stages(data)
	if body_stages.size() > 4:
		rows.append(["Temper your body to %s" % String(body_stages[4].get("name", "its next stage")), c.body_stage >= 5])
	var out: Array[Dictionary] = []
	for row: Array in rows:
		out.append({"text": row[0], "done": row[1]})
	return out


## True while the player is in Nascent Soul with goals left.
static func nascent_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	if c.realm_index != data.realm_index_of("nascent_soul"):
		return false
	for goal in nascent_goals(c, data, flags, clan):
		if not goal["done"]:
			return true
	return false


## True when some inheritance has a stage that needs `realm_id` (SOUL-002).
static func _has_realm_inheritance(data: GameData, realm_id: String) -> bool:
	return not _realm_inheritance_ids(data, realm_id).is_empty()


static func _realm_inheritance_ids(data: GameData, realm_id: String) -> Array[String]:
	var out: Array[String] = []
	var ids: Array = data.inheritances.keys()
	ids.sort()
	for id: String in ids:
		for stage: Dictionary in data.inheritances[id].get("stages", []):
			if String(stage.get("min_realm", "")) == realm_id:
				out.append(id)
				break
	return out


## True when the player has claimed any inheritance with a stage needing `realm_id`.
static func _claimed_realm_inheritance(data: GameData, flags: Dictionary, realm_id: String) -> bool:
	for id in _realm_inheritance_ids(data, realm_id):
		if Inheritances.is_claimed(id, flags):
			return true
	return false


## GUIDE-062: the late-realm goal ladders share one shape. realm id -> {index, ladder, body}: `index` is
## the realm's index (goal_ladder_id has no GameData), `ladder` is the id goal_ladder_id gives, `body` is true when the ladder ends with a "Temper your body" row (the body
## stage at index realm_index, done once body_stage passes it).
const REALM_GOAL_TABLE := {
	"soul_formation": {"index": 5, "ladder": "soul", "body": true},
	"void_refinement": {"index": 6, "ladder": "void", "body": true},
	"body_integration": {"index": 7, "ladder": "body", "body": true},
	"mahayana": {"index": 8, "ladder": "mahayana", "body": false},
	"tribulation_transcendence": {"index": 9, "ladder": "tribulation", "body": false},
}


## The goal ladder of `realm_id` (a REALM_GOAL_TABLE key): reach Middle, beat a foe of the realm, claim
## its inheritance once data has one, and temper the body where the table says so. {text, done} in order.
static func realm_goals(c: CharacterData, data: GameData, flags: Dictionary, realm_id: String, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	var index := data.realm_index_of(realm_id)
	var realm_name: String = data.realms[index].name
	var rows: Array = [
		[_stage_goal_text(c, data, "Reach %s Middle" % realm_name, index, 1, density, region_id, flags), c.realm_index > index or (c.realm_index == index and c.stage >= 1)],
		["Win a fight against a %s foe" % realm_name, bool(flags.get(beat_realm_flag(realm_id), false))],
	]
	if _has_realm_inheritance(data, realm_id):
		rows.append(["Claim a %s inheritance" % realm_name, _claimed_realm_inheritance(data, flags, realm_id)])
	if REALM_GOAL_TABLE[realm_id]["body"]:
		var body_stages := BodyTempering.stages(data)
		if body_stages.size() > index:
			rows.append(["Temper your body to %s" % String(body_stages[index].get("name", "its next stage")), c.body_stage >= index + 1])
	var out: Array[Dictionary] = []
	for row: Array in rows:
		out.append({"text": row[0], "done": row[1]})
	return out


## True while the player is in `realm_id` with goals left.
static func realm_goals_active(c: CharacterData, data: GameData, flags: Dictionary, realm_id: String) -> bool:
	if c.realm_index != data.realm_index_of(realm_id):
		return false
	for goal in realm_goals(c, data, flags, realm_id):
		if not goal["done"]:
			return true
	return false


## The Soul Formation ladder (SOUL-001).
static func soul_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	return realm_goals(c, data, flags, "soul_formation", density, region_id)


static func soul_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	return realm_goals_active(c, data, flags, "soul_formation")


## The Void Refinement ladder (VOID-001).
static func void_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	return realm_goals(c, data, flags, "void_refinement", density, region_id)


static func void_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	return realm_goals_active(c, data, flags, "void_refinement")


## The Body Integration ladder (BI-001).
static func body_integration_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	return realm_goals(c, data, flags, "body_integration", density, region_id)


static func body_integration_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	return realm_goals_active(c, data, flags, "body_integration")


## The Mahayana ladder (MAHA-001).
static func mahayana_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	return realm_goals(c, data, flags, "mahayana", density, region_id)


static func mahayana_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	return realm_goals_active(c, data, flags, "mahayana")


## The Tribulation Transcendence ladder (TT-001). No ascension goal yet (END-001 is blocked).
static func tribulation_goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "") -> Array[Dictionary]:
	return realm_goals(c, data, flags, "tribulation_transcendence", density, region_id)


static func tribulation_goals_active(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null) -> bool:
	return realm_goals_active(c, data, flags, "tribulation_transcendence")


## The goal ladder the HUD announces from: "first" up to Qi Refining, "foundation" in Foundation
## Establishment, "core" in Core Formation, "nascent" in Nascent Soul, "soul" in Soul Formation, "void" in Void Refinement, "body" in Body Integration, "mahayana" in Mahayana, "tribulation" in Tribulation Transcendence, else "". Unlike active_goal_ladder it stays put once every goal is done, so the
## last goal ticked off is still announced.
static func goal_ladder_id(c: CharacterData, data: GameData = null, flags: Dictionary = {}) -> String:
	if data != null and c.realm_index <= 1 and first_goals_done(c, data, flags) and sect_goals_active(c, data, flags):
		return "sect"  # SECT-035
	if c.realm_index <= 1:
		return "first"
	if c.realm_index == 2:
		return "foundation"
	if c.realm_index == 3:
		return "core"
	if c.realm_index == 4:
		return "nascent"
	for row: Dictionary in REALM_GOAL_TABLE.values():
		if c.realm_index == int(row["index"]):
			return String(row["ladder"])
	return ""


## The goals of ladder `id` (goal_ladder_id), done or not; [] for "".
static func goal_ladder(id: String, c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, today: int = 0, region_id: String = "", density: float = 1.0) -> Array[Dictionary]:
	if id == "first":
		return first_goals(c, data, flags, region_id)
	if id == "road":
		return road_goals(c, data, flags, today)
	if id == "sect":
		return sect_goals(c, data, flags, today, region_id)
	if id == "foundation":
		return foundation_goals(c, data, flags, clan, density, region_id)
	if id == "core":
		return core_goals(c, data, flags, clan, density, region_id)
	if id == "nascent":
		return nascent_goals(c, data, flags, clan, density, region_id)
	for realm_id: String in REALM_GOAL_TABLE:
		if REALM_GOAL_TABLE[realm_id]["ladder"] == id:
			return realm_goals(c, data, flags, realm_id, density, region_id)
	for realm_id: String in REALM_GOAL_TABLE:
		if realm_goals_active(c, data, flags, realm_id):
			return realm_goals(c, data, flags, realm_id, density, region_id)
	var none: Array[Dictionary] = []
	return none


## The goal ladder currently shown (first, Foundation, then Core Formation goals), [] when none.
static func active_goal_ladder(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, today: int = 0, region_id: String = "", density: float = 1.0) -> Array[Dictionary]:
	if c.realm_index <= 1 and not first_goals_done(c, data, flags):
		return first_goals(c, data, flags, region_id)
	if sect_goals_active(c, data, flags) and first_goals_done(c, data, flags):
		return sect_goals(c, data, flags, today, region_id)
	if foundation_goals_active(c, data, flags, clan):
		return foundation_goals(c, data, flags, clan, density, region_id)
	if road_goals_active(c, data, flags):
		return road_goals(c, data, flags, today)
	if core_goals_active(c, data, flags, clan):
		return core_goals(c, data, flags, clan, density, region_id)
	if nascent_goals_active(c, data, flags, clan):
		return nascent_goals(c, data, flags, clan, density, region_id)
	if soul_goals_active(c, data, flags, clan):
		return soul_goals(c, data, flags, clan, density, region_id)
	if void_goals_active(c, data, flags, clan):
		return void_goals(c, data, flags, clan, density, region_id)
	if body_integration_goals_active(c, data, flags, clan):
		return body_integration_goals(c, data, flags, clan, density, region_id)
	if mahayana_goals_active(c, data, flags, clan):
		return mahayana_goals(c, data, flags, clan, density, region_id)
	if tribulation_goals_active(c, data, flags, clan):
		return tribulation_goals(c, data, flags, clan, density, region_id)
	var none: Array[Dictionary] = []
	return none


## GUIDE-168: {saved, clause} of the best reachable qi spot when it cuts the days to the realm's bottleneck by
## FASTER_SPOT_MIN_SAVED days or a third (whichever is more) net of the round trip, e.g. " (about 5 years at
## Cloud-Sea Cliff in Azure Peak)"; {} otherwise. `days` is the time at the current `density`.
static func _faster_spot(c: CharacterData, data: GameData, density: float, region_id: String, flags: Dictionary, days: int) -> Dictionary:
	if region_id == "":
		return {}
	var best := best_qi_reachable(c, data, region_id, flags)
	if best.is_empty() or float(best["density"]) <= density + 0.001 or String(best["name"]) == "":
		return {}
	var days_best := Cultivation.days_to_bottleneck(c, data, float(best["density"]))
	if days_best < 0:
		return {}
	var best_region := String(best["region"])
	var away := 0 if best_region == region_id else route_days(c, data, region_id, best_region)
	var saved := days - days_best - 2 * away
	if not _rogue_spot_worth(c, density, float(best["density"]), away, saved) and saved < maxi(FASTER_SPOT_MIN_SAVED, days / 3):
		return {}
	return {"saved": saved, "clause": " (about %s at %s in %s)" % [Calendar.format_rough(days_best + 2 * away), GameData.plain_name(String(best["name"])), Exploration.region_name(data, best_region)]}


## SIM-365: a sect-less cultivator has no hall line to cover a better spot, so the card names it when the spot is at
## least ROGUE_SPOT_RATIO times the current qi rate and within ROGUE_SPOT_MAX_AWAY route days, or saves 20+ days.
const ROGUE_SPOT_RATIO := 1.3
const ROGUE_SPOT_MAX_AWAY := 3
const ROGUE_SPOT_MIN_SAVED := 20


static func _rogue_spot_worth(c: CharacterData, density: float, best_density: float, away: int, saved: int) -> bool:
	if not c.is_rogue() or saved <= 0:
		return false
	if away > ROGUE_SPOT_MAX_AWAY:
		return false
	return best_density >= density * ROGUE_SPOT_RATIO or saved >= ROGUE_SPOT_MIN_SAVED


static func _faster_spot_clause(c: CharacterData, data: GameData, density: float, region_id: String, flags: Dictionary, days: int) -> String:
	return String(_faster_spot(c, data, density, region_id, flags, days).get("clause", ""))


## SIM-167: a goal further off than this many days gets one clause naming the biggest speed-up when GUIDE-201's has none.
const LONG_GOAL_DAYS := 5 * 365


## SIM-167: " (<the single biggest speed-up>)" for a long meditation goal, in this order: (a) the best reachable qi spot,
## (b) a faster cultivation method not yet known, (c) an abode, (d) an affordable qi pill. "" when nothing applies.
static func _long_goal_speedup(c: CharacterData, data: GameData, density: float, region_id: String, flags: Dictionary, days: int) -> String:
	var best := best_qi_reachable(c, data, region_id, flags)
	if not best.is_empty() and float(best["density"]) > density + 0.001 and String(best["name"]) != "":
		var days_best := Cultivation.days_to_bottleneck(c, data, float(best["density"]))
		if days_best > 0 and days_best < days:
			return " (%s in %s meditates x%s: about %s from there)" % [GameData.plain_name(String(best["name"])), Exploration.region_name(data, String(best["region"])), Exploration.format_density(float(best["density"]) / maxf(density, 0.001)), Calendar.format_rough(days_best)]
	var main_rate := Techniques.method_rate_of(c, data, Techniques.main_method(c, data))
	var ids: Array = data.techniques.keys()
	ids.sort()
	var pick := ""
	var pick_rate := main_rate
	for tech_id: String in ids:
		if Techniques.is_faster_method(c, data, tech_id) and Techniques.method_rate_of(c, data, tech_id) > pick_rate:
			pick = tech_id
			pick_rate = Techniques.method_rate_of(c, data, tech_id)
	if pick != "" and main_rate > 0.0:
		return " (the %s method is faster: about %s)" % [data.techniques[pick].name, Calendar.format_rough(ceili(days * main_rate / pick_rate))]
	if c.abode == "" and not data.abodes.is_empty():
		var abode_id := _abode_pick(c, data)
		if abode_id != "":
			var seclusion := float(data.abodes[abode_id].get("qi_density", 1.0))
			if seclusion > 1.001:
				return " (%s gathers qi x%s in seclusion: about %s)" % [Abodes.abode_name(data, abode_id), Exploration.format_density(seclusion), Calendar.format_rough(ceili(days / seclusion))]
	if region_id != "":
		var offer := qi_pill_offer(c, data, region_id, flags)
		if not offer.is_empty():
			return " (a %s from %s is about %s of meditation each)" % [offer["name"], offer["merchant"], Calendar.format_rough(int(offer["days"]))]
	return ""


## SIM-237: "Qi Refining at this pace: ~3 months", the next realm named and the wait in the same rough units as the HUD.
## `verb` is the phrase after the realm name ("at this pace", "at your recent pace").
static func pace_text(c: CharacterData, data: GameData, pace_years: float, verb: String = "at this pace") -> String:
	var realm_name := "Next realm"
	if c.realm_index + 1 < data.realms.size():
		realm_name = data.realms[c.realm_index + 1].name
	var days := roundi(pace_years * Calendar.DAYS_PER_YEAR)
	var span := "~" + Calendar.format_rough(days) if days >= 1 else "ready now"  # WU-831: never "~0 days" at the bottleneck
	return "%s%s: %s" % [realm_name, "" if verb == "" else " " + verb, span]


## SIM-380: the pace text with the lifespan clause. At the bottleneck ("ready now") it names the breakthrough chance and says
## nothing of years left; elsewhere "(N years left)" stays.
static func pace_with_left(c: CharacterData, data: GameData, pace_years: float, years_left: int, verb: String = "at this pace") -> String:
	if roundi(pace_years * Calendar.DAYS_PER_YEAR) < 1 and c.realm_index + 1 < data.realms.size():
		return "%s: ready to break through (%d%%)" % [data.realms[c.realm_index + 1].name, roundi(Cultivation.breakthrough_chance(c, data) * 100)]
	return "%s (%s left)" % [pace_text(c, data, pace_years, verb), Text.count_of(years_left, "year")]


## SIM-183: the sheet's "next realm at this pace" text as lines. Within the lifespan: the plain line. Beyond it: the line says
## so, and a second line names the single biggest speed-up (SIM-167's helper, so the card and the sheet agree).
static func pace_lines(c: CharacterData, data: GameData, pace_years: float, years_left: int, density: float, region_id: String, flags: Dictionary) -> PackedStringArray:
	var left_text := Text.count_of(years_left, "year")
	if pace_years <= float(years_left):
		return PackedStringArray([pace_with_left(c, data, pace_years, years_left)])
	var out := PackedStringArray(["%s: longer than your %s left" % [pace_text(c, data, pace_years), left_text]])
	var days := Cultivation.days_to_bottleneck(c, data, density)
	var clause := ""
	if days > 0:
		clause = _long_goal_speedup(c, data, density, region_id, flags, days)
	if clause == "":
		out.append("No faster way known yet")
	else:
		out.append("Biggest speed-up: " + clause.strip_edges().trim_prefix("(").trim_suffix(")"))
	return out


## GUIDE-201: the one parenthesis after the realm goal's meditation time: the sect method (when
## `_method_offer_leads`) or the faster qi spot, whichever saves more days; ties go to the method (no travel).
static func _goal_speedup_clause(c: CharacterData, data: GameData, density: float, region_id: String, flags: Dictionary, days: int) -> String:
	var spot := _faster_spot(c, data, density, region_id, flags, days)
	if _method_offer_leads(c, data):
		var offer := sect_method_offer(c, data)
		var with_method := ceili(days * float(offer["current"]) / float(offer["rate"]))
		if days - with_method >= int(spot.get("saved", 0)):
			var source := "you hold" if bool(offer.get("held", false)) else "from your sect treasury"
			var tech_name: String = data.techniques[offer["tech_id"]].name
			return " (about %s with the %s %s)" % [Calendar.format_rough(with_method), tech_name, source]
	return String(spot.get("clause", ""))


## Mid-game goals (GOAL-003): the next realm, the next sect
## rank (or founding a clan for a rogue), each craft's next rank and next recipe (GUIDE-053),
## and the nearest unearned milestone.
static func goals(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData = null, density: float = 1.0, region_id: String = "", today: int = -1, people: Dictionary = {}, favor: Dictionary = {}) -> PackedStringArray:
	var out: PackedStringArray = []
	if not Cultivation.is_final_realm(c, data):
		var next_name: String = data.realms[c.realm_index + 1].name
		var chance := Cultivation.breakthrough_chance(c, data)
		var odds := "%d percent" % roundi(chance * 100)
		# GUIDE-192: a breakthrough pill held but not yet taken adds to the odds.
		if c.breakthrough_pill == "":
			var held := ""
			for item_id in breakthrough_item_ids(c, data):
				if held == "" or float(data.items[item_id]["effects"]["breakthrough_bonus"]) > float(data.items[held]["effects"]["breakthrough_bonus"]):
					held = item_id
			if held != "":
				var boosted := minf(chance + float(data.items[held]["effects"]["breakthrough_bonus"]), 0.99)
				odds += ", %d with your %s" % [roundi(boosted * 100), data.items[held]["name"]]
		var days := Cultivation.days_to_bottleneck(c, data, density)
		if days == 0:
			out.append("Reach %s: attempt the breakthrough (%s)." % [next_name, odds])
		elif days > 0:
			out.append("Reach %s: about %s of meditation%s, then a breakthrough (%s)." % [next_name, Calendar.format_rough(days), _goal_speedup_clause(c, data, density, region_id, flags, days), odds])
		else:
			out.append("Reach %s: gather qi, then attempt a breakthrough (%s)." % [next_name, odds])
		if days > REALM_UNLOCK_MIN_DAYS:
			var unlock := realm_unlock_goal(c, data, flags, region_id, people, favor, today)
			if unlock != "":
				out.append(unlock)
		var saving := sect_pill_claim(c, data)
		if saving == "":
			saving = pill_saving_goal(c, data, region_id, flags, today)
		if saving == "":
			saving = pill_source_goal(c, data)
		if saving != "":
			out.append(saving)
	if not c.is_rogue():
		var rank := Sects.next_rank(c, data)
		if rank >= 0:
			var rank_name: String = (data.sects[c.sect["id"]] as SectDef).rank_name(rank)
			var needs := Sects.rank_needs(c, data)
			if not needs.is_empty():
				out.append("Become %s: %s." % [rank_name, Text.join_and(needs)])
			elif Sects.needs_trial(c, data):
				var foe := _trial_foe(c, data)
				if _trial_hopeless(c, data):
					# GUIDE-171: the requirements are met but the trial is hopeless; don't invite the attempt.
					out.append("Become %s: you have what the rank asks, but the trial (%s) is beyond you yet." % [rank_name, foe.replace(" (", ", ").trim_suffix(")")])
				else:
					out.append("Become %s: you can seek promotion at the sect hall.%s" % [rank_name, (" The trial: %s." % foe) if foe != "" else ""])
	elif clan == null:
		var needs := Clans.found_needs(c, clan, data)
		if not needs.is_empty():
			var seat := _abode_seat_clause(c, data, region_id)
			if seat != "":
				for i in needs.size():
					if needs[i] == "claim an abode as its seat":
						needs[i] += seat
			out.append("Found a clan: " + Text.join_and(needs) + ".")
	var craft := _profession_goal(c, data)
	if craft != "":
		out.append(craft)
	for prof_id: String in c.professions:
		if data.professions.has(prof_id):
			var recipe_line := next_recipe_line(c, data, prof_id, region_id, today)
			if recipe_line != "":
				out.append(recipe_line)
	var best := ""
	var best_frac := -1.0
	for def: Dictionary in data.milestones:
		var id := String(def["id"])
		if c.milestones.has(id):
			continue
		var p := Milestones.progress(c, data, flags, clan, id)
		var frac := float(p["current"]) / float(p["target"])
		if frac > best_frac:
			best_frac = frac
			var count := Milestones.progress_text(c, data, flags, clan, id)
			best = String(def["name"]) + ((" (%s)" % count) if count != "" else "")
	if best != "":
		out.append(best)
	return out


## SIM-278: the realm line is further off than this many days of meditation: a nearer goal is worth a second line.
const REALM_UNLOCK_MIN_DAYS := 365


## SIM-278: one concrete goal for a stretch when the realm line is years away: a technique manual a merchant in a
## visited region sells that `c` may learn and lacks ("Learn <Technique> at <Place> (<price> stones)"; nearest by route
## days, then cheapest), else an unvisited region whose danger now fits the realm ("Travel to <Region>: safe at your
## realm now"). "" when nothing is left or `region_id` is unknown. Pure; teachers are left to `next_teacher_hint`.
static func realm_unlock_goal(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, people: Dictionary = {}, favor: Dictionary = {}, today: int = -1) -> String:
	if region_id == "" or not data.regions.has(region_id):
		return ""
	# SIM-285: a teacher whose technique `c` may learn comes before a manual for sale.
	var teacher := _next_teacher_pick(c, people, data, region_id, favor, today, flags, true)
	if not teacher.is_empty():
		var line := "Learn %s from %s" % [data.techniques[String(teacher["technique_id"])].name, teacher["name"]]
		if int(teacher["days"]) > 0:
			line += " in %s (%s)" % [Exploration.region_name(data, String(teacher["region_id"])), Calendar.format_duration(int(teacher["days"]))]
		return line + " (favor %d/%d)." % [teacher["have"], teacher["favor_needed"]]
	var picked: Dictionary = {}
	var far := nearest_selling(c, data, region_id, func(r: String) -> String:
		if not c.visited_regions.has(r) and r != region_id:
			return ""
		var best_item := ""
		var best_price := 0
		var ids: Array = data.items.keys()
		ids.sort()
		for item_id: String in ids:
			var tech_id := Items.manual_technique(data, item_id)
			if tech_id == "" or Techniques.can_learn(c, data, tech_id) != "" or c.item_count(item_id) > 0:
				continue
			if merchant_selling(data, r, item_id) == "":
				continue
			var price := merchant_price(c, data, r, item_id)
			if best_item == "" or price < best_price:
				best_item = item_id
				best_price = price
		if best_item == "":
			return ""
		picked["price"] = best_price  # mutate: a lambda captures `picked` by value
		return best_item)
	if not far.is_empty():
		var tech: TechniqueDef = data.techniques[Items.manual_technique(data, String(far["result"]))]
		var where := Exploration.region_name(data, String(far["region_id"])) if int(far["days"]) == 0 else _far_where(c, data, region_id, far).substr(3)
		return "Learn %s at %s (%d stones)." % [tech.name, where, int(picked["price"])]
	var map := _route_day_map(c, data, region_id, NEAREST_HOPS)
	for r: String in map["order"]:
		if r == region_id or c.visited_regions.has(r):
			continue
		if int(data.regions[r].get("danger", 0)) <= c.realm_index:
			return "Travel to %s (%s): safe at your realm now." % [Exploration.region_name(data, r), Calendar.format_duration(int(map["days"][r]))]
	return ""


## "Next recipe: <name> (rank N). Its scroll: <source>." for the craft's next
## recipe the player does not know (GUIDE-053); "" when none, or for the Doctor.
static func next_recipe_line(c: CharacterData, data: GameData, prof_id: String, region_id: String, today: int) -> String:
	var recipe_id := Professions.next_unknown_recipe(c, data, prof_id)
	if recipe_id == "":
		return ""
	var recipe: Dictionary = data.recipes[recipe_id]
	var scroll_id := data.scroll_for_recipe(recipe_id)
	var source := ""
	if scroll_id != "":
		source = source_phrase(c, data, scroll_id, region_id, today)
		if source == "sold by merchants" and region_id != "":
			source = _scroll_merchant_phrase(c, data, region_id, scroll_id, source, today)
		if source == "":
			var found := Items.sources(data, scroll_id)
			source = String(found[0]).to_lower() if not found.is_empty() else ""
		source = _scroll_treasury_phrase(c, data, scroll_id, source)
	if source == "":
		source = "found in the wider world"
	return "Next recipe: %s (rank %d). Its scroll: %s." % [recipe.get("name", recipe_id), int(recipe.get("min_rank", 0)), source]


## GUIDE-189: the sect treasury as the scroll's source. A rank that reaches it replaces `source` with "claim it from
## your sect treasury for N contribution" (" (you have M)" when short); a lower rank keeps `source` and adds what the
## rank that does reach it gets, unless that rank's realm gate is beyond c. Rogues and other sects: `source`.
static func _scroll_treasury_phrase(c: CharacterData, data: GameData, scroll_id: String, source: String) -> String:
	var entry := Sects.shop_entry(c, data, scroll_id)
	if entry.is_empty():
		return source
	var cost := int(entry["contribution"])
	var min_rank := int(entry.get("min_rank", 0))
	if int(c.sect.get("rank", 0)) >= min_rank:
		var balance := Sects.contribution_balance(c)
		var phrase := "claim it from your sect treasury for %d contribution" % cost
		return phrase if balance >= cost else "%s (you have %d)" % [phrase, balance]
	var sect: SectDef = data.sects[c.sect["id"]]
	var gate := String(sect.ranks[min_rank].get("min_realm", ""))
	if gate != "" and data.realm_index_of(gate) > c.realm_index:
		return source
	return "%s; your sect treasury hands it to %s for %d contribution" % [source, sect.rank_name(min_rank), cost]


## GUIDE-184: "sold by the <Merchant> here for N stones" / "... in <Region> (<days>) for N stones" for the
## nearest merchant stocking `scroll_id`; `fallback` when none is in reach.
static func _scroll_merchant_phrase(c: CharacterData, data: GameData, region_id: String, scroll_id: String, fallback: String, today: int = -1) -> String:
	var far := nearest_selling(c, data, region_id, func(r: String) -> String: return merchant_selling(data, r, scroll_id))
	if far.is_empty():
		# MARKET-005: a market-day stall as the only seller.
		var stall := nearest_selling(c, data, region_id, func(r: String) -> String: return String(timed_stall(data, r, scroll_id).get("display_name", "")))
		if today < 0 or stall.is_empty():
			return fallback
		var place := _place_named(data, String(stall["region_id"]), String(stall["result"]))
		var where := "here" if stall["region_id"] == region_id else _far_where(c, data, region_id, stall)
		return "sold by the %s %s for %d stones%s" % [stall["result"], where, merchant_price(c, data, String(stall["region_id"]), scroll_id), _market_when(place, today)]
	var rid: String = far["region_id"]
	var price := merchant_price(c, data, rid, scroll_id)
	if rid == region_id:
		return "sold by the %s here for %d stones" % [far["result"], price]
	return "sold by the %s %s for %d stones" % [far["result"], _far_where(c, data, region_id, far), price]


## The next rank of the player's highest-ranked unmaxed profession (GOAL-004), or "".
static func _profession_goal(c: CharacterData, data: GameData) -> String:
	var best_id := ""
	for id: String in c.professions:
		if not data.professions.has(id) or Professions.rank_of(c, id) >= Professions.max_rank(data):
			continue
		if best_id == "" or Professions.rank_of(c, id) > Professions.rank_of(c, best_id) \
				or (Professions.rank_of(c, id) == Professions.rank_of(c, best_id) and Professions.xp_of(c, id) > Professions.xp_of(c, best_id)):
			best_id = id
	if best_id == "":
		return ""
	var def: ProfessionDef = data.professions[best_id]
	var rank := Professions.rank_of(c, best_id)
	var more := ceili(def.xp_to_next(rank) - Professions.xp_of(c, best_id))
	var how := "treat patients at a clinic" if best_id == Medicine.DOCTOR else "craft or work at a workshop"
	return "Become %s %s: %d more xp (%s)." % [data.profession_rank_names[rank + 1], def.name, more, how]


## "Where you left off" lines for a freshly loaded save (RECAP-001): who and where
## the player is, the first "Next steps" line and the first warning line if different.
static func recap(c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, density: float = 1.0, people: Dictionary = {}, events: Array = [], clan: ClanData = null) -> PackedStringArray:
	var out: PackedStringArray = []
	out.append("%s, %s, age %d, in %s." % [c.name, Cultivation.realm_label(c, data), c.age_years(), Exploration.region_name(data, region_id)])
	var next_step := ""
	var warning := ""
	for entry in journal(c, data, flags, today, region_id, density, people, events, clan):
		if next_step == "" and entry["section"] == "Next steps":
			next_step = String(entry["text"])
		if warning == "" and entry["tone"] == "warning":
			warning = String(entry["text"])
	if next_step != "":
		out.append(next_step)
	if warning != "" and warning != next_step:
		out.append(warning)
	# What is waiting (GUIDE-018): at most two of hunt, letter, renown.
	var waiting: PackedStringArray = []
	var hunt := Bounties.active(c, data, today)
	if not hunt.is_empty():
		var enemy: Dictionary = data.enemies.get(String(hunt.get("enemy", "")), {})
		waiting.append("You are hunting %s in %s (%d days left)." % [
			String(enemy.get("name", hunt.get("name", "your quarry"))),
			Exploration.region_name(data, String(hunt.get("region", region_id))),
			maxi(0, int(hunt["until_day"]) - today)])
	var letter := Letters.recent_line(c, today)
	if letter != "":
		waiting.append(letter)
	var best_region := ""
	for id: String in c.renown:
		if Renown.title(c, data, id) != "" and (best_region == "" or Renown.value(c, id) > Renown.value(c, best_region)):
			best_region = id
	if best_region != "":
		waiting.append("Your name is %s in %s." % [Renown.title(c, data, best_region), Exploration.region_name(data, best_region)])
	out.append_array(waiting.slice(0, 2))
	return out


## Journal entries {section, text, tone} answering "what can I do now?", in
## display order (WU-007 renders them). tone is "normal", "warning" (urgent) or
## "dim" (waiting / on cooldown). `today` is the GameClock day, `events` the live
## world events. Pure: nothing is mutated.
static func journal(c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, density: float = 1.0, people: Dictionary = {}, events: Array = [], clan: ClanData = null, favor: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var hint_lines := hints(c, data, density, 99, people, flags, region_id, today, favor)
	var urgent := 0
	if Cultivation.years_left(c, data) <= LIFESPAN_WARNING_YEARS:
		urgent += 1
	if Injuries.has_any(c):
		urgent += 1
	# The duty reminder lives in the Sect section; keep it out of Next steps.
	var duty_line := duty_hint(c, data, flags, region_id, today) if duty_line_due(c, data, region_id) else ""
	var method_line := _method_hint(c, data)
	# Newcomers only: past Qi Refining (or on saves from before the Elder Mo flag
	# and life stats) the ladder would otherwise never go away.
	if c.realm_index <= 1 and not first_goals_done(c, data, flags):
		var flagged := false
		for goal in first_goals(c, data, flags, region_id):
			var tone := "dim"
			if not goal["done"]:
				tone = "normal" if flagged else "warning"
				flagged = true
			_add(out, "First goals", ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), tone)
	var sect_block := sect_goals_active(c, data, flags) and first_goals_done(c, data, flags)
	if sect_block:
		var sect_flagged := false
		for goal in sect_goals(c, data, flags, today, region_id):
			var sect_tone := "dim"
			if not goal["done"]:
				sect_tone = "normal" if sect_flagged else "warning"
				sect_flagged = true
			_add(out, "Sect goals", ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), sect_tone)
	if road_goals_active(c, data, flags) and not foundation_goals_active(c, data, flags, clan) and not sect_block:
		var road_flagged := false
		for goal in road_goals(c, data, flags, today):
			var road_tone := "dim"
			if not goal["done"] and not goal.get("skip", false):
				road_tone = "normal" if road_flagged else "warning"
				road_flagged = true
			_add(out, "Road goals", ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), road_tone)
	if foundation_goals_active(c, data, flags, clan):
		var found_flagged := false
		for goal in foundation_goals(c, data, flags, clan, density, region_id):
			var found_tone := "dim"
			if not goal["done"]:
				found_tone = "normal" if found_flagged else "warning"
				found_flagged = true
			_add(out, "Foundation goals", ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), found_tone)
	if core_goals_active(c, data, flags, clan):
		var core_flagged := false
		for goal in core_goals(c, data, flags, clan, density, region_id):
			var core_tone := "dim"
			if not goal["done"]:
				core_tone = "normal" if core_flagged else "warning"
				core_flagged = true
			_add(out, "Core Formation goals", ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), core_tone)
	if nascent_goals_active(c, data, flags, clan):
		var nascent_flagged := false
		for goal in nascent_goals(c, data, flags, clan, density, region_id):
			var nascent_tone := "dim"
			if not goal["done"]:
				nascent_tone = "normal" if nascent_flagged else "warning"
				nascent_flagged = true
			_add(out, "Nascent Soul goals", ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), nascent_tone)
	for realm_id: String in REALM_GOAL_TABLE:
		if not realm_goals_active(c, data, flags, realm_id):
			continue
		var flagged := false
		for goal in realm_goals(c, data, flags, realm_id, density, region_id):
			var tone := "dim"
			if not goal["done"]:
				tone = "normal" if flagged else "warning"
				flagged = true
			_add(out, "%s goals" % data.realms[data.realm_index_of(realm_id)].name, ("[x] " if goal["done"] else "[ ] ") + String(goal["text"]), tone)
	var fights := fair_fights(c, data, flags, today, region_id, people, favor)
	var goal_lines: PackedStringArray = []
	if c.realm_index >= 2 or first_goals_done(c, data, flags):
		for line in goals(c, data, flags, clan, density, region_id, today, people, favor):
			_add(out, "Goals", line, "normal")
			goal_lines.append(line)
		var gap := pill_gap_note(c, data, fights)
		if gap != "":
			_add(out, "Goals", gap, "normal")
			goal_lines.append(gap)
	var shown := 0
	for line in hint_lines:
		if duty_line != "" and line == duty_line:
			continue
		if _echoes_goal(line, goal_lines):
			continue
		_add(out, "Next steps", line, "warning" if shown < urgent or (method_line != "" and line == method_line) else "normal")
		shown += 1
	_breakthrough_entries(out, c, data, density)
	if not c.is_rogue():
		_sect_entries(out, c, data, flags, today)
	for id: String in c.deed_days:
		var deed: Dictionary = data.deeds.get(id, {})
		var left := Deeds.cooldown_left(c, deed, today)
		if left > 0:
			_add(out, "Deeds", "%s: again in %d days" % [String(deed.get("name", id)), left], "dim")
	for instance in WorldEvents.active_in(events, region_id):
		var event_id := String(instance["id"])
		var def := WorldEvents.def_of(data, event_id)
		_add(out, "World events", "%s here (%s)" % [WorldEvents.event_name(data, event_id), ends_phrase(int(instance["end_day"]), today)], "normal")
		for kind in ["tournament", "defence"]:
			if def.has(kind):
				var reason := WorldEvents.check_join(data, events, c, event_id, kind, region_id)
				_add(out, "World events", "%s: %s" % [kind.capitalize(), "you can enter" if reason == "" else reason], "normal" if reason == "" else "dim")
	_other_region_event_entries(out, c, data, today, region_id, events)
	_festival_entries(out, data, today, region_id, events, flags)
	_opportunity_entries(out, c, data, flags, today, region_id)
	for row in FriendAid.journal_rows(c, data, people, today):  # FOLK-054
		_add(out, "Opportunities", "%s (%s)" % [row["text"], _region_name(data, String(row["region"]))], "normal")
	for row in FolkNews.journal_rows(c, data, people, today):  # GUIDE-293
		_add(out, "Opportunities", "%s (%s)" % [row["text"], _region_name(data, String(row["region"]))], "normal")
		out[-1]["face"] = String(row["npc_id"])  # WU-657: the journal draws their face
		if String(row["region"]) != region_id and FolkNews.can_congratulate(c, data, String(row["npc_id"]), today):
			out[-1]["write_to"] = String(row["npc_id"])  # WU-653: the journal offers "Send congratulations"
	_fair_fight_entries(out, fights, c, data, region_id, today, flags)
	for npc in _region_people(c, data, people, favor, region_id, today, "pointers", flags).slice(0, POINTER_JOURNAL_MAX):
		_add(out, "Opportunities", "Ask %s for pointers (%s)" % [npc.name, _region_name(data, region_id)], "normal")
	for line in Letters.request_lines(c, data, people, today):
		_add(out, "Errands", line, "normal")
	_errand_entries(out, data, flags)
	_teacher_errand_entries(out, c, data, flags, today, region_id, people, favor)
	_household_entries(out, c, data, people)
	_rival_entry(out, c, data, flags, people, favor, region_id)
	_karma_entries(out, c, data, people)
	for line in Letters.journal_lines(c, LETTERS_JOURNAL_MAX):
		_add(out, "Letters", line, "normal")
	_family_entry(out, flags, today)
	for order in c.commissions:
		var missing := Commissions.missing_line(c, data, order, region_id, today)
		_add(out, "Commissions", Commissions.describe(c, data, order, today) + (". " + missing if missing != "" else ""), "warning" if Commissions.days_left(order, today) <= 7 else "normal")
	_renown_entry(out, c, data, region_id)
	_milestone_entries(out, c, data, flags, clan)
	var village := village_lines(c, data, people, flags, region_id, today, favor, fights)
	if village.size() > 1:
		for line in village:
			_add(out, "Around the village", line, "normal")
	# GUIDE-226: what a day is worth here.
	for line in Earnings.lines(Earnings.rows_with_far(c, data, flags, region_id, today)):
		_add(out, "Earning here", line, "normal")
	return out


## Journal section "Around the village" (WU-407): today's weather and what it does, the friend's tip, open requests,
## an open celebration and the nearest fishing spot. Only reads; the weather line is always first.
static func village_lines(c: CharacterData, data: GameData, people: Dictionary, flags: Dictionary, region_id: String, today: int, favor: Dictionary = {}, fights: Array = []) -> PackedStringArray:
	var out: PackedStringArray = []
	var kind := Weather.of(data, region_id, today)
	var effects := Weather.effects_text(data, kind)
	out.append("%s today%s" % [Weather.label(kind), ": " + effects if effects != "" else ""])
	var tomorrow: String = Weather.forecast(data, region_id, today, 1)[0]
	var tomorrow_effects := Weather.effects_text(data, tomorrow)
	if tomorrow != kind and tomorrow_effects != "":
		out.append("Tomorrow looks like %s: %s" % [tomorrow, tomorrow_effects])
	_field_line(out, c, data, region_id, today)
	if c.gather_xp > 0 and not data.herb_lore.is_empty():
		out.append(HerbLore.status_line(data.herb_lore, c.gather_xp))
	_meal_line(out, c, data, people, region_id, today, fights)
	var herb_line := HerbLore.log_summary(c, data)
	if herb_line != "":
		out.append(herb_line)
		var herb_missing := HerbLore.missing_hint(c, data, region_id, Calendar.season_of(today))
		if herb_missing != "":
			out.append(herb_missing)
	var pond_line := Fishing.weather_line(data, kind)
	if pond_line != "" and _has_fishing_place(data, region_id):
		out.append(pond_line)
	var log_line := Fishing.log_summary(c, data)
	if log_line != "":
		out.append(log_line)
		var missing := Fishing.missing_hint(c, data, region_id, Calendar.season_of(today), Weather.of(data, region_id, today))
		if missing != "":
			out.append(missing)
	var market_line := Places.hint_line(data.regions.get(region_id, {}), today, 5, data, c.market_regular)
	if market_line != "":
		out.append(market_line)
	var sell_line := seasonal_sell_line(c, data, region_id, today)
	if sell_line != "":
		out.append(sell_line)
	var visitor := Folk.visitor(people, favor, data, c, region_id, today, kind, c.folk_visit_day)
	if visitor != "" and people.has(visitor):
		var home := FamilyHome.has_home(c, people, data, region_id)
		var spot := Npcs.visit_place_of(data.regions.get(region_id, {}), home)
		out.append("%s has come to see you%s." % [people[visitor].name, " by the " + String(spot["display_name"]) if not spot.is_empty() and not home else ""])
	var tip := Folk.active_tip(flags, today)
	if not tip.is_empty():
		var friend: CharacterData = people.get(String(tip.get("npc_id", "")))
		out.append("%s's tip: %s in %s, %s left" % [friend.name if friend != null else "A friend", String(data.items.get(String(tip["item"]), {}).get("name", tip["item"])), _region_name(data, String(tip["region"])), Calendar.format_duration(int(tip["until"]) - today + 1)])
	for req in Letters.requests_in_region(c, data, people, region_id, today):
		out.append("%s wants %d %s, %s left" % [req["name"], req["count"], req["item"], Calendar.format_duration(int(req["days_left"]) + 1)])
	for npc in Npcs.in_region(people, data, region_id):
		if Folk.celebration_open(flags, npc.id, today) and Folk.check_attend(flags, npc.id, today) == "":
			out.append("%s: %s" % [npc.name, Folk.celebration_label(flags, npc.id, data)])
	for b: Dictionary in Folk.birthdays_soon(people, data, region_id, today, favor):
		out.append("%s's birthday is today: a gift counts double." % b["npc"].name if int(b["in_days"]) == 0 else "%s's birthday in %s." % [b["npc"].name, Calendar.format_duration(int(b["in_days"]))])
	for w: Dictionary in Folk.lessons_waiting(people, data, region_id, favor, c.lessons_taught, today):  # GUIDE-218
		out.append("%s has something to show you (find them at %s)." % [w["npc"].name, Folk.stand_phrase(data, w["npc"].id, maxi(today, 0), [])])
	var friends := Folk.friends_line(people, data, region_id, favor)
	if friends != "":
		out.append(friends)
	var season := Calendar.season_of(today)
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if place.get("type", "") != "fishing":
			continue
		var best := ""
		var best_weight := INF
		for entry: Dictionary in Exploration.gather_table_for(c, data, place.get("catch_table", []), season):
			if String(entry.get("item", "")) != "" and float(entry.get("weight", 1)) <= best_weight:
				best = String(entry["item"])
				best_weight = float(entry.get("weight", 1))
		if best != "":
			out.append("Fishing at %s: best catch this %s is %s" % [place.get("display_name", "the pond"), season.to_lower(), data.items.get(best, {}).get("name", best)])
			break
	return out


static func _has_fishing_place(data: GameData, region_id: String) -> bool:
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(place.get("type", "")) == "fishing":
			return true
	return false


## GUIDE-204: "Herbs fetch more in winter: sell your 4 Dew Grass at the Herb Seller Lin for 3 each."
## for the carried item with a +1 sell trend today and the highest total (>= SEASON_SELL_MIN stones) that a
## merchant in `region_id` buys. "" when none.
const SEASON_SELL_MIN := 5
static func seasonal_sell_line(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	if today < 0 or not data.regions.has(region_id):
		return ""
	var season := Calendar.season_of(today)
	var best_id := ""
	var best_total := 0
	var best_place := ""
	var ids: Array = c.inventory.keys()
	ids.sort()
	for item_id: String in ids:
		var count := c.item_count(item_id)
		if count <= 0 or not data.items.has(item_id) or Items.season_trend(data, item_id, season) != 1:
			continue
		var each := Items.sell_price(data, item_id, season)
		if each * count < SEASON_SELL_MIN or each * count <= best_total:
			continue
		for place: Dictionary in data.regions[region_id].get("places", []):
			if String(place.get("type", "")) == "merchant" and Items.merchant_buys(data, item_id, place.get("stock_tags", []), place.get("buy_tags", [])):
				best_id = item_id
				best_total = each * count
				best_place = String(place.get("display_name", "the merchant"))
				break
	if best_id == "":
		return ""
	return "Herbs fetch more in %s: sell your %d %s at the %s for %d each." % [season.to_lower(), c.item_count(best_id), Items.item_plural(data, best_id, c.item_count(best_id)), best_place, Items.sell_price(data, best_id, season)]


## GUIDE-202: a ripe crop to harvest, else a carried plantable and a free plot.
static func _field_line(out: PackedStringArray, c: CharacterData, data: GameData, region_id: String, today: int) -> void:
	var place := FieldPlots.place_def(data, region_id)
	if place.is_empty():
		return
	var plot_key := FieldPlots.key(region_id, place)
	var name := String(place.get("display_name", "the field"))
	for crop: Dictionary in c.field_plots.get(plot_key, {}).get("crops", []):
		if int(crop["days_left"]) <= 0:
			out.append("Your %s is ready to harvest at %s." % [data.items.get(String(crop["item"]), {}).get("name", crop["item"]), name])
			return
	for crop: Dictionary in c.field_plots.get(plot_key, {}).get("crops", []):
		out.append("Your field: %s, ready in %s" % [data.items.get(String(crop["item"]), {}).get("name", crop["item"]), Calendar.format_duration(int(crop["days_left"]))])
		return
	var carried := ""
	for item_id in FieldPlots.plantable(place, today):
		if c.item_count(item_id) > 0:
			carried = item_id
			break
	var rented := FieldPlots.rented(c, plot_key, today)
	if carried != "" and (not rented or FieldPlots.check_plant(c, data, place, plot_key, carried, today) == ""):
		var rent := "" if rented else " (%d stones a season)" % int(place.get("rent", 0))
		out.append("Plant your %s in %s%s." % [data.items.get(carried, {}).get("name", carried), name, rent])


## GUIDE-202: an injured player holding a home meal's ingredients is told to cook it.
## GUIDE-203: before a foe rated Even or harder (a taken bounty, else a fair fight) a buff dish is held or cookable.
static func _meal_line(out: PackedStringArray, c: CharacterData, data: GameData, people: Dictionary, region_id: String, today: int, fights: Array) -> void:
	if Injuries.has_any(c):
		for m: Dictionary in Cooking.known_meals(c, data):
			var days := int(data.items.get(String(m["output"]["item"]), {}).get("effects", {}).get("shorten_injury", 0))
			if days > 0 and Cooking.check(c, data, String(m["id"])) == "":
				out.append("Cook %s at a workshop: it eases your injury by %d days." % [m["name"], days])
				return
	var line := meal_before_fight(c, data, region_id, today, fights, people)
	if line != "":
		out.append(line)


const MEAL_FIGHT_BELOW := 0.75  ## COOK-001: a meal is suggested only for a fight rated below this.
const MEAL_MIN_GAIN := 0.05  ## COOK-001: ... and only when it raises the win chance by this much.
const MEAL_STATS: Array[String] = ["attack", "defense", "max_hp"]


## COOK-001: "Eat a Boar Roast before you fight the Mist Fox: Even 55 -> 63." for the held cooked meal whose buff
## lifts the win chance most against the taken bounty's quarry (else the top fair fight) when that is rated below
## MEAL_FIGHT_BELOW; "Cook X at <workshop> before ..." when none is held but one can be cooked here. "" when the
## buff is active, the fight is easy, or no meal gains MEAL_MIN_GAIN. Deterministic (Combat.win_chance is seeded).
static func meal_before_fight(c: CharacterData, data: GameData, region_id: String, today: int, fights: Array = [], people: Dictionary = {}) -> String:
	var foe := _meal_foe(c, data, today, fights)
	if foe.is_empty():
		return ""
	var base := Combat.win_chance(c, data, foe)
	if base >= MEAL_FIGHT_BELOW:
		return ""
	var workshop := ""
	for p: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(p.get("type", "")) == "workshop":
			workshop = String(p.get("display_name", "the workshop"))
			break
	var can_cook_here := workshop != "" or FamilyHome.has_home(c, people, data, region_id)
	var best_held := {}
	var best_cook := {}
	for m: Dictionary in Cooking.known_meals(c, data):
		var item_id := String(m["output"]["item"])
		var item: Dictionary = data.items.get(item_id, {})
		var buff: Dictionary = item.get("effects", {}).get("buff", {})
		if buff.is_empty() or c.buffs.has(String(buff.get("id", ""))):
			continue
		var useful := false
		for stat in MEAL_STATS:
			useful = useful or buff.get("mults", {}).has(stat)
		if not useful:
			continue
		var held := c.item_count(item_id) > 0
		if not held and not (can_cook_here and Cooking.check(c, data, String(m["id"])) == ""):
			continue
		var saved_buffs: Dictionary = c.buffs.duplicate(true)
		Buffs.add_from_effect(c, buff)
		var after := Combat.win_chance(c, data, foe)
		c.buffs = saved_buffs
		if after - base < MEAL_MIN_GAIN - 0.0001:
			continue
		var entry := {"item": item_id, "meal": m, "after": after, "price": int(item.get("price", 0))}
		var slot: Dictionary = best_held if held else best_cook
		if slot.is_empty() or after > float(slot["after"]) or (is_equal_approx(after, float(slot["after"])) and int(entry["price"]) < int(slot["price"])):
			if held:
				best_held = entry
			else:
				best_cook = entry
	if not best_held.is_empty():
		var nm := String(data.items[best_held["item"]]["name"])
		return "Eat %s before you fight the %s: %s %d -> %d." % [Text.a(nm), String(foe.get("name", "")), Combat.label_for_chance(base), roundi(base * 100.0), roundi(float(best_held["after"]) * 100.0)]
	if not best_cook.is_empty():
		var nm2 := String(best_cook["meal"]["name"])
		var where := workshop if workshop != "" else "the Family Home"
		return "Cook %s at %s before you fight the %s (%s %d -> %d)." % [nm2, where, String(foe.get("name", "")), Combat.label_for_chance(base), roundi(base * 100.0), roundi(float(best_cook["after"]) * 100.0)]
	return ""


## The enemy of the taken bounty, else of the first fair fight (matched by name), when its win chance is below MEAL_FIGHT_BELOW.
static func _meal_foe(c: CharacterData, data: GameData, today: int, fights: Array) -> Dictionary:
	var hunt := Bounties.active(c, data, today)
	if not hunt.is_empty():
		return data.enemies.get(String(hunt.get("enemy", "")), {})
	for f: Dictionary in fights:
		var foe_name := String(f.get("enemy", ""))
		if foe_name == "":
			continue
		for id: String in data.enemies:
			if String(data.enemies[id].get("name", "")) == foe_name:
				return data.enemies[id]
		return {}
	return {}


## Journal section "Fights you can win" (GUIDE-021): fair fights, or the first-fighting-style hint when
## there are none and no combat technique is known; GUIDE-074: a fighter with none is told why.
static func _fair_fight_entries(out: Array[Dictionary], fights: Array[Dictionary], c: CharacterData, data: GameData, region_id: String, today: int = -1, flags: Dictionary = {}) -> void:
	for fight in fights:
		_add(out, "Fights you can win", String(fight["text"]), "normal")
	if fights.is_empty() and Techniques.knows_kind(c, data, "combat"):
		_add(out, "Fights you can win", empty_fair_fights_note(c, data, region_id, today, flags), "dim")
	if fights.is_empty() and not Techniques.knows_kind(c, data, "combat"):
		var hint := first_combat_hint(c, data, region_id)
		var shown := false
		for e in out:
			shown = shown or e["text"] == hint
		if hint != "" and not shown:
			_add(out, "Fights you can win", hint, "dim")


## Up to FAIR_FIGHTS_MAX fights `c` can take now with a win chance >= FAIR_FIGHT_MIN_CHANCE, best
## chance first: [{text, chance, kind}] with kind "mission" | "deed" | "bounty" | "rival" | "explore" | "trial". Rates at most
## FAIR_FIGHT_MAX_RATED candidates (each rating is 40 simulated fights): missions, open chores, then bounties.
## GUIDE-033: with `people` (and `favor`) the living, met rival of this region is rated too (kind "rival").
## An open trial is always kept (GUIDE-096).
static func fair_fights(c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, people: Dictionary = {}, favor: Dictionary = {}) -> Array[Dictionary]:
	# GUIDE-255: the whole result is memoised. An empty win-chance cache means "cold" (stage-up, tests, profiles), so the memo goes too.
	if Combat._chance_cache.is_empty():
		_fair_memo.clear()
	var rival_key := ""
	if c.rival != "" and people.has(c.rival):
		rival_key = "%s|%s|%s" % [str(people[c.rival].to_dict()), str(favor.get(c.rival, 0)), str(Npcs.region_of(people[c.rival], data))]
	var key := "%d|%s|%d|%s|%s|%s|%s" % [data.get_instance_id(), region_id, today, str(flags), rival_key, Combat.fight_fingerprint(c), str(c.to_dict())]
	if _fair_memo.has(key):
		var hit: Array[Dictionary] = []
		for f: Dictionary in _fair_memo[key]:
			hit.append(f.duplicate(true))
		return hit
	if _goal_pass_off:  # SIM-153: a goal_region lookup inside fair_fights: no goal pass, and nothing memoised
		return _fair_fights_uncached(c, data, flags, today, region_id, people, favor)
	var result := _fair_fights_uncached(c, data, flags, today, region_id, people, favor)
	if _fair_memo.size() >= FAIR_MEMO_MAX:
		_fair_memo.erase(_fair_memo.keys()[0])
	var stored: Array[Dictionary] = []
	for f: Dictionary in result:
		stored.append(f.duplicate(true))
	_fair_memo[key] = stored
	return result


## GUIDE-255: fair_fights results by (data, region, day, flags, rival, player), oldest entry dropped past FAIR_MEMO_MAX.
static var _fair_memo: Dictionary = {}
## SIM-153: true while `_win_fight_goal_region` rates fights; `_goal_way_fight` then skips (it calls goal_region: no recursion).
static var _goal_pass_off := false
const FAIR_MEMO_MAX := 8


static func _fair_fights_uncached(c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, people: Dictionary, favor: Dictionary) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var rated := 0
	# GUIDE-087: the promotion trial is the one fight that raises your rank.
	var trial_id := Sects.trial_enemy(c, data)
	if trial_id != "" and Sects.check_promotion(c, data) == "":
		rated += 1
		var sect: SectDef = data.sects[c.sect["id"]]
		_rate_fight(found, c, data, Sects.trial_foe(c, data), "trial", "Sect trial: %s" % sect.rank_name(Sects.next_rank(c, data)), 0, "%s, sect trial" % String(data.enemies.get(trial_id, {}).get("name", trial_id)))
	for id in Sects.available_missions(c, data, flags):
		if rated >= FAIR_FIGHT_MAX_RATED:
			break
		var mission: Dictionary = data.sect_missions[id]
		var enemy: Dictionary = data.enemies.get(String(mission.get("enemy", "")), {})
		if enemy.is_empty() or Sects.mission_cooldown_left(c, id) > 0 or Sects.check_mission(c, data, id, flags) != "":
			continue
		rated += 1
		_rate_fight(found, c, data, enemy, "mission", "Sect mission: %s%s" % [mission["name"], _place_clause(c, data, region_id, "mission")], _item_stones(mission.get("rewards", {})), "Mission: %s" % mission["name"])
	for place: Dictionary in data.regions.get(region_id, {}).get("places", []):
		if String(place.get("type", "")) != "deed_giver" or String(place.get("deed_context", "")) == "":
			continue
		var hidden := String(place.get("hidden_by_flag", ""))
		if hidden != "" and Effects.flag_active(flags, hidden, today):
			continue
		for deed in Deeds.available(data, String(place["deed_context"]), flags):
			if rated >= FAIR_FIGHT_MAX_RATED:
				break
			var deed_enemy: Dictionary = data.enemies.get(String(deed.get("enemy", "")), {})
			if deed_enemy.is_empty() or Deeds.check(c, data, deed, flags, today) != "":
				continue
			rated += 1
			_rate_fight(found, c, data, deed_enemy, "deed", "%s: %s" % [place.get("display_name", "Chore"), deed["name"]], _item_stones(deed.get("effects", {})), "Chore for %s: %s" % [place.get("display_name", "the village"), deed_enemy.get("name", "Foe")], 0, _deed_phrase(String(deed["name"]), String(place.get("display_name", "the village"))))
	# GUIDE-215: chores one route away, so a nearer chore beats a far roamer.
	for route: Dictionary in data.regions.get(region_id, {}).get("routes", []):
		var away := String(route.get("to", ""))
		var away_days := int(route.get("days", 1))
		for place: Dictionary in data.regions.get(away, {}).get("places", []):
			if String(place.get("type", "")) != "deed_giver" or String(place.get("deed_context", "")) == "":
				continue
			var away_hidden := String(place.get("hidden_by_flag", ""))
			if away_hidden != "" and Effects.flag_active(flags, away_hidden, today):
				continue
			for deed in Deeds.available(data, String(place["deed_context"]), flags):
				if rated >= FAIR_FIGHT_MAX_RATED:
					break
				var far_enemy: Dictionary = data.enemies.get(String(deed.get("enemy", "")), {})
				if far_enemy.is_empty() or Deeds.check(c, data, deed, flags, today) != "":
					continue
				rated += 1
				var trip := Calendar.format_duration(away_days)
				_rate_fight(found, c, data, far_enemy, "deed", "%s in %s, %s away: %s" % [place.get("display_name", "Chore"), _region_name(data, away), trip, deed["name"]], _item_stones(deed.get("effects", {})), "%s in %s (%s)" % [far_enemy.get("name", "Foe"), _region_name(data, away), trip], away_days, "%s for %s in %s, %s away" % [_lower_first(String(deed["name"])), place.get("display_name", "the village"), _region_name(data, away), trip])
	var candidates: Array[Dictionary] = []
	var hunt := Bounties.active(c, data, today)
	if not hunt.is_empty():
		candidates.append({"bounty": hunt, "label": "Your hunt"})
	else:
		for b in Bounties.offers(c, data, today, region_id):
			var where := String(b["region"])
			if (where == region_id or Exploration.is_nearby(data, region_id, where)) and Bounties.check_take(c, data, String(b["id"]), today) == "":
				candidates.append({"bounty": b, "label": "Bounty"})
	var board_clause := _place_clause(c, data, region_id, "bounty") if not candidates.is_empty() else ""
	for cand in candidates:
		if rated >= FAIR_FIGHT_MAX_RATED:
			break
		var b: Dictionary = cand["bounty"]
		var enemy: Dictionary = data.enemies.get(String(b.get("enemy", "")), {})
		if enemy.is_empty():
			continue
		rated += 1
		_rate_fight(found, c, data, enemy, "bounty", "%s: %s in %s%s" % [cand["label"], enemy.get("name", b["enemy"]), _region_name(data, String(b["region"])), board_clause], Bounties.paid_stones(c, data, b), "Bounty: %s%s" % [enemy.get("name", b["enemy"]), "" if String(b["region"]) == region_id else " in " + _region_name(data, String(b["region"]))])
	if rated < FAIR_FIGHT_MAX_RATED and c.rival != "" and flags.get(Rivals.FIRST_MEETING_FLAG, false):
		var rival: CharacterData = people.get(c.rival)
		if rival != null and rival.alive and region_id != "" and Npcs.region_of(rival, data) == region_id \
				and Rivals.attitude(c, rival, int(favor.get(rival.id, 0)), data) != "bitter" \
				and Mentorship.check_spar(c, rival, int(favor.get(rival.id, 0)), data, today, flags) == "":
			rated += 1
			_rate_fight(found, c, data, Mentorship.spar_enemy(rival, data, c), "rival", "Challenge %s" % rival.name, 0, "Spar %s" % rival.name)
	var roaming: Dictionary = {}
	if region_id != "" and rated < FAIR_FIGHT_MAX_RATED:
		# SIM-187: with the list already full, only the season's beast here (double spoils) may still join it
		roaming = _roamer_fight(found, c, data, flags, today, region_id, found.size() >= FAIR_FIGHTS_MAX)
		if not roaming.is_empty():
			rated += 1
	if found.size() < FAIR_FIGHTS_MAX and region_id != "":
		var explore_rated := 0
		var tags: Array = data.regions.get(region_id, {}).get("encounter_tags", [])
		for enemy_id in Exploration.eligible_fights(c, data, tags, flags, Calendar.season_of(today), region_id, today):
			if rated >= FAIR_FIGHT_MAX_RATED or explore_rated >= FAIR_FIGHT_EXPLORE_MAX:
				break
			var foe: Dictionary = data.enemies[enemy_id]
			if roaming.has(enemy_id):
				continue
			rated += 1
			explore_rated += 1
			_rate_fight(found, c, data, foe, "explore", "Explore here: %s%s" % [foe.get("name", enemy_id), _place_clause(c, data, region_id, "explore")], 0, "%s, explore here" % foe.get("name", enemy_id), 0, "%s here" % foe.get("name", enemy_id))
	# GUIDE-249: nothing but easy fights here: the next fair fight one road away.
	if region_id != "" and not _has_fair_entry(found):
		rated += _away_explore_fights(found, c, data, flags, today, region_id, maxi(FAIR_FIGHT_MAX_RATED - rated, FAIR_FIGHT_AWAY_RESERVE))
	# GUIDE-277: a fight farther than a far deed's road is not offered while a nearer non-chore one is (nothing else: the list stays non-empty).
	var near_left := false
	for e: Dictionary in found:
		if int(e.get("days", 0)) <= FAR_FIGHT_MAX_DAYS and String(e.get("kind", "")) != "deed":
			near_left = true
	if near_left:
		for i in range(found.size() - 1, -1, -1):
			if int(found[i].get("days", 0)) > FAR_FIGHT_MAX_DAYS:
				found.remove_at(i)
	found.sort_custom(fair_fight_before)
	prefer_fresh_foe(found, c)
	_lift_away_fair(found)
	_goal_way_fight(found, c, data, flags, today, region_id, rated < FAIR_FIGHT_MAX_RATED)
	var kept := _keep_trial(found, FAIR_FIGHTS_MAX)
	_add_even_prep(kept, c, data, region_id, today, flags)
	_add_tactic_clause(kept, c, data)
	return kept


## GUIDE-271: true when `name` occurs in `text` as a whole name (not inside a longer word-name like "Mugwort Root").
static func _has_whole_name(text: String, name: String) -> bool:
	var from := 0
	while true:
		var i := text.find(name, from)
		if i < 0:
			return false
		var before := i == 0 or not _is_name_char(text[i - 1])
		if before and i >= 2 and text[i - 1] == " " and _is_name_char(text[i - 2]) and _is_upper(text[text.rfind(" ", i - 2) + 1]):
			before = false  # "Wild Mugwort": a longer capitalised name
		var end := i + name.length()
		var after := end >= text.length() or not _is_name_char(text[end])
		if after and end + 1 < text.length() and text[end] == " " and _is_upper(text[end + 1]):
			after = false  # "Mugwort Root"
		if before and after:
			return true
		from = i + 1
	return false


static func _is_upper(ch: String) -> bool:
	return ch != ch.to_lower()


static func _is_name_char(ch: String) -> bool:
	return ch.to_lower() != ch.to_upper() or ch == "'" or ch == "-"


## GUIDE-262: the text of the first unfinished goal on the ladder the HUD's Goal line reads ("" when none).
static func current_goal_text(c: CharacterData, data: GameData, flags: Dictionary, today: int = 0) -> String:
	for row in active_goal_ladder(c, data, flags, null, today):
		if not row["done"] and not row.get("skip", false):
			return String(row["text"])
	return ""


## GUIDE-266: exactly the text the HUD's Goal line shows after "Goal: " ("" = none): the first unfinished first goal,
## then the realm ladder's next step, then the first generic goal. The HUD calls this; the goal-way fight reads it too.
static func hud_goal_text(c: CharacterData, data: GameData, flags: Dictionary, region_id: String = "", today: int = -1, clan: ClanData = null, density: float = 1.0, people: Dictionary = {}, favor: Dictionary = {}, name_foe: bool = true) -> String:
	# SECT-036: a new disciple's first step is the report at the hall; it leads the Goal row, ahead of every routine goal.
	var report := report_hint(c, data, region_id)
	if report != "":
		return report
	if first_goals_done(c, data, flags) or c.realm_index >= 2:
		for row in active_goal_ladder(c, data, flags, clan, maxi(today, 0), region_id, density):
			if not row["done"] and not row.get("skip", false) and not _walk_goal_blocked(c, data, region_id, String(row["text"])):
				var body := _mission_goal_text(c, data, region_id, _body_art_goal_text(c, data, region_id, flags, String(row["text"])))
				return _foe_goal_text(c, data, flags, region_id, today, people, favor, body) if name_foe else body
		var lines := goals(c, data, flags, clan, density, region_id, today, people, favor)
		if lines.is_empty():  # SIM-240: nothing else to do: keep the far-off contest goal rather than an empty line
			for row2 in active_goal_ladder(c, data, flags, clan, maxi(today, 0), region_id, density):
				if not row2["done"] and row2.get("far_contest", false):
					return String(row2["text"])
		return lines[0] if not lines.is_empty() else ""
	var goal_rows := first_goals(c, data, flags, region_id)
	for i in goal_rows.size():
		if goal_rows[i]["done"]:
			continue
		# GUIDE-285: never send a Mortal to Elder Mo when the road there is closed or long; show the next reachable goal.
		if i == 0 and not elder_mo_walkable(c, data, region_id):
			continue
		var row_text := String(goal_rows[i]["text"])
		# SIM-129: after an outing the rogue's explore row yields the top spot for a week to a friend line.
		if row_text.begins_with("Explore the wilds as a rogue:") and explore_yields_to_friend(c, data, flags, region_id, today, people, favor):
			continue
		if row_text == "Learn a fighting style":
			return row_text + style_goal_step(c, data, flags, region_id, people, favor, today)
		return _with_manual_step(c, data, flags, region_id, row_text, favor)
	return ""


## SIM-129: how many days after an outing the rogue's explore goal gives way to a friend line.
const EXPLORE_YIELD_DAYS := 7


## SIM-129: true when the last outing (latest `encounter_last_day`) was fewer than EXPLORE_YIELD_DAYS ago and a friend
## line exists, so the explore goal should not top the card. Pure.
static func explore_yields_to_friend(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int, people: Dictionary, favor: Dictionary) -> bool:
	if today < 0 or people.is_empty() or c.encounter_last_day.is_empty():
		return false
	var last := -1
	for id: Variant in c.encounter_last_day:
		last = maxi(last, int(c.encounter_last_day[id]))
	if last < 0 or today - last >= EXPLORE_YIELD_DAYS:
		return false
	return make_friend_hint(c, data, people, with_season(flags, today), region_id, today, favor) != ""


## SIM-107: what to append to the goal "Learn a fighting style": ": Hunter Ma in Qingshi (5 stones)" for the nearest
## source the player can use now (a teacher, or an affordable manual), ": Hunter Ma in Qingshi (3d)" with the travel
## days elsewhere, ": N more stones" when only a manual is out of reach. "" without `people` (nobody to name) or a source.
static func style_goal_step(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, people: Dictionary, favor: Dictionary, today: int) -> String:
	if region_id == "" or people.is_empty() or Techniques.knows_kind(c, data, "combat"):
		return ""
	var src := style_source(c, data, region_id, people, favor, flags, today)
	var who := ""
	var at := ""
	var days := 0
	var price := 0
	var gap := ""
	if not src.is_empty():
		who = String(src["who"])
		at = String(src["region_id"])
		days = int(src["days"])
		price = int(src["price"])
		if String(src["kind"]) == "owned":
			return ": read your manual"
	else:
		var t := style_teacher(c, people, data, region_id, favor, today, flags)
		if not t.is_empty():
			who = String(t["name"])
			at = String(t["region_id"])
			days = int(t["days"])
			if int(t["favor"]) < int(t["need"]):  # SIM-111: the gap, not just the name
				gap = " (favor %d/%d)" % [int(t["favor"]), int(t["need"])]
	if who == "":
		var found := first_combat_manual(c, data, region_id)
		var short := int(found.get("price", 0)) - c.item_count("spirit_stone") if not found.is_empty() else 0
		return ": %d more stones" % short if short > 0 else ""
	var place := Places.short_region_name(data, at)
	var out := ": %s in %s" % [who, place]
	if gap != "":
		return out + gap
	if days > 0:
		out += " (%dd%s)" % [days, ", %d stones" % price if price > 0 else ""]
	elif price > 0:
		out += " (%d stones)" % price
	return out


## SIM-078: the Foundation goal "Learn a body art and wear armor" names where to learn it when the sect treasury or a
## merchant here can sell it now ("Claim Manual: Stone Skin Tempering from your sect treasury (45 contribution)"); any
## other goal text, and a goal with no source in reach, comes back unchanged.
## SIM-149: "Win a fight against a Foundation foe" names the best-rated foe of that realm among the fair fights
## ("...: Iron Wolf, 55 in 100", plus " (Nd)" when it is a trip away); the bare text when none is rated or `today` is unknown.
static func _foe_goal_text(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int, people: Dictionary, favor: Dictionary, text: String) -> String:
	if today < 0 or not text.begins_with("Win a fight against a ") or not text.ends_with(" foe"):
		return text
	var best := {}
	for f: Dictionary in fair_fights(c, data, flags, today, region_id, people, favor):
		var foe: Dictionary = data.enemies.get(String(f.get("enemy_id", "")), {})
		if foe.is_empty() or int(data.realm_index_of(String(foe.get("realm", "")))) != c.realm_index:
			continue
		if best.is_empty() or float(f["chance"]) > float(best["chance"]):
			best = f
	if best.is_empty():
		var hint := _foe_region_hint(c, data, region_id, today, flags)
		return text + (hint if hint != "" else _explore_here_hint(c, data, region_id, today, flags))
	var line := "%s: %s, %d in 100" % [text, String(best["enemy"]), roundi(float(best["chance"]) * 100.0)]
	if int(best.get("days", 0)) > 0:
		line += " (%s)" % Calendar.format_duration(int(best["days"]))
	return line


## SIM-151: when no foe of the goal's realm is rated fair here, name the nearest reachable region of danger 2+ to hunt in:
## ": hunt in Withered Bone Marsh (3d)". "" when the player is already in such a region or none is reachable.
## SIM-152: already in such a region with no foe of the goal's realm rated here, it names the nearest other region that rates one
## (when `today` is known): ": hunt in Myriad Peaks Ridge (5d)".
static func _foe_region_hint(c: CharacterData, data: GameData, region_id: String, today: int = -1, flags: Dictionary = {}) -> String:
	if region_id == "":
		return ""
	if int(data.regions.get(region_id, {}).get("danger", 0)) >= FOE_REGION_MIN_DANGER:
		return _rated_foe_region_hint(c, data, region_id, today, flags)
	var best_id := ""
	var best_days := 0
	for id: String in data.regions:
		if int(data.regions[id].get("danger", 0)) < FOE_REGION_MIN_DANGER:
			continue
		var days := route_days(c, data, region_id, id)
		if days > 0 and (best_id == "" or days < best_days):
			best_id = id
			best_days = days
	if best_id == "":
		return ""
	return ": hunt in %s (%s)" % [String(data.regions[best_id].get("name", best_id)), Calendar.format_duration(best_days)]


const FOE_REGION_MIN_DANGER := 2


## SIM-168: standing in a hunt region that rates no foe of the player's realm fair, name the likeliest one to explore for
## and its odds, with the GUIDE-276 clause for tipping them: ": explore here for the Iron Wolf (30 in 100), eat Stew first".
## "" outside a danger-2+ region, without a day, or when the region has no foe of the realm.
static func _explore_here_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary) -> String:
	if region_id == "" or today < 0 or int(data.regions.get(region_id, {}).get("danger", 0)) < FOE_REGION_MIN_DANGER:
		return ""
	var tags: Array = data.regions.get(region_id, {}).get("encounter_tags", [])
	var best_id := ""
	var best_chance := -1.0
	for enemy_id: String in Exploration.eligible_fights(c, data, tags, flags, Calendar.season_of(today), region_id, today):
		var foe: Dictionary = data.enemies[enemy_id]
		if int(data.realm_index_of(String(foe.get("realm", "")))) != c.realm_index:
			continue
		var chance := Combat.win_chance(c, data, foe)
		if chance > best_chance:
			best_id = enemy_id
			best_chance = chance
	if best_id == "":
		return ""
	var home := _roam_home_hint(c, data, best_id, region_id, today)
	if home != "":
		return ": " + home + " (%d in 100)" % roundi(best_chance * 100.0)
	var out := ": explore here for the %s (%d in 100)" % [String(data.enemies[best_id].get("name", best_id)), roundi(best_chance * 100.0)]
	var prep := even_prep_clause(c, data, best_id, region_id, today, flags)
	return out + (", " + prep if prep != "" else "")


## SIM-315: where a beast really roams: "the Moon-Ridge Elk roams Myriad Peaks Ridge (2d)" or, when its season is not now,
## "... Azure Peak in spring (3d)". "" when this region is a home of the beast in season (explore here) or no region lists it for the player's realm.
static func _roam_home_hint(c: CharacterData, data: GameData, enemy_id: String, region_id: String, today: int) -> String:
	var season := Calendar.season_of(today)
	var best_id := ""
	var best_days := 0
	var best_when := ""
	for id: String in data.regions:
		for e: Dictionary in data.regions[id].get("roamers", {}).get("enemies", []):
			if String(e.get("enemy", "")) != enemy_id:
				continue
			if e.has("min_realm") and c.realm_index < data.realm_index_of(String(e["min_realm"])):
				continue
			if e.has("max_realm") and c.realm_index > data.realm_index_of(String(e["max_realm"])):
				continue
			var now := Exploration.in_season(e, season)
			if id == region_id:
				if now:
					return ""
			var days := 0 if id == region_id else route_days(c, data, region_id, id)
			if days < 0:
				continue
			var when := "" if now else " in " + String((e["seasons"] as Array)[0])
			# prefer a home in season now, then the nearest
			if best_id == "" or (best_when != "" and when == "") or ((best_when == "") == (when == "") and days < best_days):
				best_id = id
				best_days = days
				best_when = when
	if best_id == "":
		return ""
	var name := String(data.enemies.get(enemy_id, {}).get("name", enemy_id))
	return "the %s roams %s%s%s" % [name, _region_name(data, best_id), best_when, " (%s)" % Calendar.format_duration(best_days) if best_days > 0 else ""]


## SIM-152: ": hunt in <region> (Nd)" for the nearest other region where a foe of the player's realm is rated fair; "" when none.
static func _rated_foe_region_hint(c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary) -> String:
	if today < 0:
		return ""
	var best_id := ""
	var best_days := 0
	var was := _goal_pass_off
	_goal_pass_off = true
	for id: String in data.regions:
		var days := route_days(c, data, region_id, id)
		if id == region_id or days <= 0 or (best_id != "" and days >= best_days):
			continue
		for f: Dictionary in fair_fights(c, data, flags, today, id):
			var foe: Dictionary = data.enemies.get(String(f.get("enemy_id", "")), {})
			if not foe.is_empty() and int(data.realm_index_of(String(foe.get("realm", "")))) == c.realm_index:
				best_id = id
				best_days = days
				break
	_goal_pass_off = was
	if best_id == "":
		return ""
	return ": hunt in %s (%s)" % [String(data.regions[best_id].get("name", best_id)), Calendar.format_duration(best_days)]


## SIM-153: the region the "Win a fight against a <realm> foe" goal names: the best rated foe's region (here -> ""),
## else the nearest danger-2+ region of the ": hunt in X" suffix. Never calls goal_region through fair_fights' goal pass.
static func _win_fight_goal_region(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int) -> String:
	if region_id == "":
		return ""
	var best := {}
	var was := _goal_pass_off
	_goal_pass_off = true
	var fights := fair_fights(c, data, flags, today, region_id)
	_goal_pass_off = was
	for f: Dictionary in fights:
		var foe: Dictionary = data.enemies.get(String(f.get("enemy_id", "")), {})
		if foe.is_empty() or int(data.realm_index_of(String(foe.get("realm", "")))) != c.realm_index:
			continue
		if best.is_empty() or float(f["chance"]) > float(best["chance"]):
			best = f
	if not best.is_empty():
		return hinted_region(data, "%s %s" % [best.get("text", ""), best.get("label", "")], region_id) if int(best.get("days", 0)) > 0 else ""
	return hinted_region(data, _foe_region_hint(c, data, region_id, today, flags), region_id)


## SIM-168: "Finish a mission for an Inner Disciple" names the board: "... at the Azure Hall mission board" here, or
## "... at the Azure Hall mission board in Azure Peak (2d)" when away. Other goals, and no known hall, come back unchanged.
static func _mission_goal_text(c: CharacterData, data: GameData, region_id: String, text: String) -> String:
	if region_id == "" or not text.begins_with("Finish a mission for "):
		return text
	var where := _hall_where(c, data, region_id)
	if where == "at a sect hall":
		return text
	var note := ""  # SIM-249: the tier-mission note stays at the end
	var split := text.find(": ")
	if split > 0:
		note = text.substr(split)
		text = text.substr(0, split)
	if where.ends_with(" here"):
		return "%s %s mission board%s" % [text, where.trim_suffix(" here"), note]
	var i := where.find(" in ")
	return "%s %s mission board%s%s" % [text, where.substr(0, i), where.substr(i), note] if i > 0 else text + note


static func _body_art_goal_text(c: CharacterData, data: GameData, region_id: String, flags: Dictionary, text: String) -> String:
	if text != "Learn a body art and wear armor" or Techniques.knows_kind(c, data, "body"):
		return text
	var treasury := _body_manual_treasury(c, data)
	if not treasury.is_empty():
		return "Claim %s from your sect treasury (%d contribution)" % [data.items[treasury["item_id"]]["name"], int(treasury["contribution"])]
	if region_id != "":
		var here := _body_manual_merchant(c, data, region_id)
		if not here.is_empty():
			var price := merchant_price(c, data, region_id, String(here["item_id"]), _season_in(flags))
			if price <= c.item_count("spirit_stone"):
				return "Buy %s from the %s here (%d stones)" % [data.items[here["item_id"]]["name"], here["merchant"], price]
		# SIM-168: no manual in reach to buy now: name the nearest seller, its price, and the shortfall when there is one.
		var pick := func(r: String) -> String: return String(_body_manual_merchant(c, data, r).get("item_id", ""))
		var far := nearest_selling(c, data, region_id, pick)
		if not far.is_empty():
			var item_id := String(far["result"])
			var cost := merchant_price(c, data, String(far["region_id"]), item_id, _season_in(flags))
			var seller := merchant_selling(data, String(far["region_id"]), item_id)
			var short := cost - c.item_count("spirit_stone")
			var where := "here" if int(far["days"]) == 0 else _far_where(c, data, region_id, far)
			return "%s: %s at the %s %s, %d stones%s" % [text, data.items[item_id]["name"], seller, where, cost, ", earn %d more first" % short if short > 0 else ""]
	return text


## GUIDE-285: how many travel days away Elder Mo's region may be for goals and hints to send the player to him.
const ELDER_MO_MAX_DAYS := 3


## GUIDE-285: true when the player can walk from `region_id` to Elder Mo's region now, in at most ELDER_MO_MAX_DAYS
## (always true at home, or when no region is known).
static func elder_mo_walkable(c: CharacterData, data: GameData, region_id: String) -> bool:
	if region_id == "" or region_id == data.start_region or not data.regions.has(region_id):
		return true
	var days := route_days(c, data, region_id, data.start_region)
	return days >= 0 and days <= ELDER_MO_MAX_DAYS


## GUIDE-275: the road goal "Walk to Misty Forest" is skipped for a wanderer away from the start region whose first hop toward it is
## closed to them (a mortal on the ridge cannot take the perilous pass): a goal nobody can act on is not shown.
static func _walk_goal_blocked(c: CharacterData, data: GameData, region_id: String, text: String) -> bool:
	var target := "misty_forest" if text.begins_with("Walk to ") else ("fallen_star_market" if text.begins_with("Visit Fallen Star") else "")
	if target == "" or region_id == "" or region_id == data.start_region or not data.regions.has(target):
		return false
	var hop := first_hop(c, data, region_id, target)
	return hop == "" or not bool(Exploration.check_travel(c, data, region_id, hop)["ok"])


## GUIDE-286: the name of the first named NPC (by id) in `region_id` whose dialogue teaches a technique the player lacks
## through a choice whose own `if` passes (and whose entry choice's `if` passes), "" when none. Scans data.dialogues.
static func local_first_teacher(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, favor: Dictionary = {}) -> String:
	if region_id == "":
		return ""
	var ctx := {"player": c, "npc": null, "data": data, "flags": flags, "favor": 0, "today": -1}
	var ids: Array = data.npcs.keys()
	ids.sort()
	for npc_id: String in ids:
		var def: Dictionary = data.npcs[npc_id]
		if String(def.get("region", "")) != region_id or not data.dialogues.has(String(def.get("dialogue", ""))):
			continue
		ctx["favor"] = int(favor.get(npc_id, 0))  # SIM-169: the player's favor with this NPC opens favor-gated lessons
		var nodes: Dictionary = data.dialogues[String(def["dialogue"])].get("nodes", {})
		for node_id: String in nodes:
			for choice: Dictionary in nodes[node_id].get("choices", []):
				var tech_id := String(choice.get("effects", {}).get("learn_technique", ""))
				if tech_id == "" or c.techniques.has(tech_id) or not data.techniques.has(tech_id):
					continue
				if Dialogue.unmet_reason(choice.get("if", {}), ctx) != "" or not _entry_choice_open(nodes, node_id, ctx):
					continue
				return String(def.get("name", npc_id))
	return ""


## SIM-169: the first teacher in `region_id` whose lesson is closed only by favor: {name, npc_id, need} (need = the favor the
## gating `if`s ask for), {} when none. A lesson the player's favor already opens is local_first_teacher's.
static func local_first_teacher_gated(c: CharacterData, data: GameData, region_id: String, flags: Dictionary = {}, favor: Dictionary = {}) -> Dictionary:
	if region_id == "":
		return {}
	var ids: Array = data.npcs.keys()
	ids.sort()
	for npc_id: String in ids:
		var def: Dictionary = data.npcs[npc_id]
		if String(def.get("region", "")) != region_id or not data.dialogues.has(String(def.get("dialogue", ""))):
			continue
		var have := int(favor.get(npc_id, 0))
		var now := {"player": c, "npc": null, "data": data, "flags": flags, "favor": have, "today": -1}
		var open := {"player": c, "npc": null, "data": data, "flags": flags, "favor": 1000000, "today": -1}
		var nodes: Dictionary = data.dialogues[String(def["dialogue"])].get("nodes", {})
		for node_id: String in nodes:
			for choice: Dictionary in nodes[node_id].get("choices", []):
				var tech_id := String(choice.get("effects", {}).get("learn_technique", ""))
				if tech_id == "" or c.techniques.has(tech_id) or not data.techniques.has(tech_id):
					continue
				if Dialogue.unmet_reason(choice.get("if", {}), open) != "" or not _entry_choice_open(nodes, node_id, open):
					continue
				if Dialogue.unmet_reason(choice.get("if", {}), now) == "" and _entry_choice_open(nodes, node_id, now):
					continue
				var need := int(choice.get("if", {}).get("min_favor", 0))
				for other_id: String in nodes:
					for link: Dictionary in nodes[other_id].get("choices", []):
						if String(link.get("next", "")) == node_id:
							need = maxi(need, int(link.get("if", {}).get("min_favor", 0)))
				if need > have:
					return {"name": String(def.get("name", npc_id)), "npc_id": npc_id, "need": need}
	return {}


## SIM-169: the nearest other region (by route days) with a free teacher or a buyable combat manual, as
## {region, days, text} ("" text = none); the start region's Elder Mo counts.
static func _nearest_first_technique(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, favor: Dictionary) -> Dictionary:
	var best := {}
	var ids: Array = data.regions.keys()
	ids.sort()
	for id: String in ids:
		if id == region_id:
			continue
		var days := route_days(c, data, region_id, id)
		if days < 0 or (not best.is_empty() and days >= int(best["days"])):
			continue
		var text := ""
		if id == data.start_region:
			text = "ask Elder Mo (free)"
		else:
			var teacher := local_first_teacher(c, data, id, flags, favor)
			if teacher != "":
				text = "ask %s (free)" % teacher
			else:
				var found := first_combat_manual(c, data, id)
				if not found.is_empty() and String(found["merchant"]) != "":
					text = "buy %s at the %s" % [data.items[found["item"]]["name"], found["merchant"]]
		if text != "":
			best = {"region": id, "days": days, "text": text}
	return best


## GUIDE-286: true when `node_id` is reachable: a choice elsewhere links to it with passing `if`, (an entry node with no incoming link does not count).
static func _entry_choice_open(nodes: Dictionary, node_id: String, ctx: Dictionary) -> bool:
	for other_id: String in nodes:
		if other_id == node_id:
			continue
		for choice: Dictionary in nodes[other_id].get("choices", []):
			if String(choice.get("next", "")) == node_id and Dialogue.unmet_reason(choice.get("if", {}), ctx) == "":
				return true
	return false


## GUIDE-275: "Learn your first technique" away from the start region, where a merchant sells a combat manual: the goal
## names the step ("Buy Cloud-Parting Palm at the Pedlar Kong, 40 stones", or how many stones to earn first).
## `text` unchanged otherwise (the start region's Elder Mo teaches for free).
static func _with_manual_step(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, text: String, favor: Dictionary = {}) -> String:
	if text != "Learn your first technique" or region_id == "" or region_id == data.start_region:
		return text
	var teacher := local_first_teacher(c, data, region_id, flags, favor)
	if teacher != "":
		return "%s: ask %s (free)" % [text, teacher]
	var found := first_combat_manual(c, data, region_id)
	if found.is_empty() or String(found["merchant"]) == "":
		var gated := local_first_teacher_gated(c, data, region_id, flags, favor)
		if not gated.is_empty():
			return "%s: %s teaches at favor %d (you have %d; lend a hand)" % [text, gated["name"], gated["need"], int(favor.get(gated["npc_id"], 0))]
		var near := _nearest_first_technique(c, data, flags, region_id, favor)
		if not near.is_empty():
			return "%s: %s in %s (%dd)" % [text, near["text"], _region_name(data, near["region"]), int(near["days"])]
		return text
	var price := merchant_price(c, data, region_id, String(found["item"]), _season_in(flags))
	var name: String = data.items[found["item"]]["name"]
	var short := price - c.item_count("spirit_stone")
	if short > 0:
		return "%s: %s at the %s costs %d stones, earn %d more first" % [text, name, found["merchant"], price, short]
	return "%s: buy %s at the %s, %d stones" % [text, name, found["merchant"], price]


## GUIDE-260/262: the region the current goal names (e.g. Qingshi for "Talk to Elder Mo in Qingshi Village"),
## "" when the goal names no other region or without a region_id. Same ladder as the HUD's Goal line.
static func goal_region(c: CharacterData, data: GameData, flags: Dictionary, region_id: String, today: int = 0) -> String:
	if region_id == "":
		return ""
	var text := hud_goal_text(c, data, flags, region_id, today, null, 1.0, {}, {}, false)  # SIM-149: fair_fights calls this; no foe naming (recursion)
	if text.begins_with("Win a fight against a ") and text.ends_with(" foe"):
		return _win_fight_goal_region(c, data, flags, region_id, today)  # SIM-153: where the card's named foe / hunt suffix points
	return hinted_region(data, text, region_id) if text != "" else ""


## GUIDE-260: a fight in the goal's region that costs at most FAIR_FIGHT_GOAL_EXTRA_DAYS more travel than the nearest
## fight found, put first, so one trip serves both. Never swaps an easy first entry for a lower-odds one.
const FAIR_FIGHT_GOAL_EXTRA_DAYS := 2
static func _goal_way_fight(found: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, may_rate: bool) -> void:
	if not may_rate or _goal_pass_off:
		return
	var goal := goal_region(c, data, flags, region_id, today)
	if goal == "":
		return
	var days := route_days(c, data, region_id, goal)
	if days <= 0:
		return
	var nearest := 1000000
	var first_easy := false
	for f in found:
		if String(f.get("kind", "")) != "trial" and int(f.get("days", 0)) < nearest:
			nearest = int(f.get("days", 0))
			first_easy = float(f["chance"]) >= EASY_FIGHT_CHANCE
	if days > nearest + FAIR_FIGHT_GOAL_EXTRA_DAYS:
		return
	var tags: Array = data.regions.get(goal, {}).get("encounter_tags", [])
	# SIM-284: rating inside this text must not start another goal pass (hud_goal_text -> fair_fights -> here loops).
	var was_off := _goal_pass_off
	_goal_pass_off = true
	var goal_text := hud_goal_text(c, data, flags, region_id, today)
	_goal_pass_off = was_off
	var who := RegEx.new()
	who.compile("^Talk to (.+?) in ")
	var m := who.search(goal_text)
	var way := "on the way to %s" % (m.get_string(1) if m != null else _region_name(data, goal))
	var trip := Calendar.format_duration(days)
	for enemy_id in Exploration.eligible_fights(c, data, tags, flags, Calendar.season_of(today), goal, today):
		var foe: Dictionary = data.enemies[enemy_id]
		if Combat.odds_kind(c, data, foe) == "far":
			continue
		var mine: Array[Dictionary] = []
		var name := String(foe.get("name", enemy_id))
		_rate_fight(mine, c, data, foe, "explore", "%s in %s, %s" % [name, _region_name(data, goal), way], 0, "%s in %s (%s)" % [name, _region_name(data, goal), trip], days, "%s in %s, %s, %s away" % [name, _region_name(data, goal), way, trip])
		if mine.is_empty():
			continue
		var e := mine[0]
		e["kind"] = "goal_way"
		var easy := fair_fight_prefix(e) == "Easy fight"
		if first_easy and not easy:
			continue
		e["text"] = "%s: %s (%s, %d in 100)" % [fair_fight_prefix(e), e["label"], trip, roundi(float(e["chance"]) * 100.0)]
		# REVIEW (GUIDE-260): the one-road-away pass may already list this foe in the goal's region; keep only the goal line.
		for i in range(found.size() - 1, -1, -1):
			if String(found[i].get("kind", "")) == "explore" and String(found[i].get("enemy_id", "")) == String(e["enemy_id"]) and int(found[i].get("days", 0)) == days:
				found.remove_at(i)
		found.insert(0, e)
		return


## REVIEW (GUIDE-249): away entries sort after every days-0 home entry, so with 3+ easy home fights the cap dropped them
## and the HUD never saw one. When the shown slice holds no Fair entry, the first Fair one below it moves to the second slot.
static func _lift_away_fair(found: Array[Dictionary]) -> void:
	if found.size() <= FAIR_FIGHTS_MAX or _has_fair_entry(found.slice(0, FAIR_FIGHTS_MAX)):
		return
	for i in range(FAIR_FIGHTS_MAX, found.size()):
		var f := found[i]
		if float(f["chance"]) < EASY_FIGHT_CHANCE and String(f.get("kind", "")) != "trial":
			found.remove_at(i)
			found.insert(1, f)
			return


## GUIDE-249: true when `found` holds an entry below EASY_FIGHT_CHANCE.
static func _has_fair_entry(found: Array[Dictionary]) -> bool:
	for f in found:
		if float(f["chance"]) < EASY_FIGHT_CHANCE:
			return true
	return false


## GUIDE-249: rates up to FAIR_FIGHT_EXPLORE_MAX explore fights of regions one open route away (nearest first),
## keeping only Fair ones (FAIR_FIGHT_MIN_CHANCE <= chance < EASY_FIGHT_CHANCE). Returns how many were rated (<= `budget`).
static func _away_explore_fights(found: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, budget: int) -> int:
	var roads: Array[Dictionary] = []
	for route: Dictionary in Exploration.routes(c, data, region_id):
		if bool(route["ok"]):
			roads.append(route)
	roads.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["days"]) != int(b["days"]):
			return int(a["days"]) < int(b["days"])
		return String(a["to"]) < String(b["to"]))
	var rated := 0
	var kept := 0  # REVIEW: only Fair entries count toward FAIR_FIGHT_EXPLORE_MAX; easy ones skipped used to end the search
	for route in roads:
		var where := String(route["to"])
		var tags: Array = data.regions.get(where, {}).get("encounter_tags", [])
		for enemy_id in Exploration.eligible_fights(c, data, tags, flags, Calendar.season_of(today), where, today):
			if rated >= budget or kept >= FAIR_FIGHT_EXPLORE_MAX:
				return rated
			var foe: Dictionary = data.enemies[enemy_id]
			# GUIDE-250: hopeless foes are skipped by a cheap stat check, without using budget. (Foes of a lower realm are
			# NOT skipped: a Foundation player still finds a 40% Qi Refining wolf, so the spec's "always Easy" does not hold.)
			if Combat.odds_kind(c, data, foe) == "far":
				continue
			rated += 1
			var chance := Combat.win_chance_in_band(c, data, foe, FAIR_FIGHT_MIN_CHANCE, EASY_FIGHT_CHANCE, fair_quick_margin)
			if chance >= EASY_FIGHT_CHANCE or chance < FAIR_FIGHT_MIN_CHANCE:
				continue
			kept += 1
			var short_region := String(data.regions.get(where, {}).get("short_name", _region_name(data, where)))
			_rate_fight(found, c, data, foe, "explore", "Explore %s: %s" % [_region_name(data, where), foe.get("name", enemy_id)], 0, "%s, %s" % [foe.get("name", enemy_id), short_region], int(route["days"]), "%s in %s, %s away" % [foe.get("name", enemy_id), _region_name(data, where), Calendar.format_duration(int(route["days"]))])
	return rated


## GUIDE-249: the order the HUD line uses: when the first entry is an easy fight and a Fair one lies within
## FAIR_FIGHT_HUD_DAYS route days, that Fair entry comes first. Returns a new array.
const FAIR_FIGHT_HUD_DAYS := 3
static func hud_fight_order(entries: Array) -> Array:
	var out := entries.duplicate()
	if out.is_empty() or float(out[0].get("chance", 0.0)) < EASY_FIGHT_CHANCE:
		return out
	for i in range(1, out.size()):
		var f: Dictionary = out[i]
		if float(f.get("chance", 1.0)) < EASY_FIGHT_CHANCE and int(f.get("days", 0)) <= FAIR_FIGHT_HUD_DAYS and String(f.get("kind", "")) != "trial":
			out.remove_at(i)
			out.insert(0, f)
			break
	return out


## GUIDE-205: a beast that roams the current region today (walk up to it), else one that roams a region one
## route away, rated like any fair fight. Adds at most one "roamer" entry to `found` and returns {enemy_id: true}
## for the beast it names ({} when none). Wildlife.roamers is deterministic (no game rng).
static func _roamer_fight(found: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, season_only: bool = false) -> Dictionary:
	var spots: Array[Dictionary] = [{"region": region_id, "days": 0}]
	for route: Dictionary in data.regions.get(region_id, {}).get("routes", []):
		spots.append({"region": String(route.get("to", "")), "days": int(route.get("days", 1))})
	for spot in spots:
		var where := String(spot["region"])
		if not data.regions.has(where):
			continue
		var beasts := Wildlife.roamers(data, where, today, c.realm_index, flags)
		if int(spot["days"]) == 0:  # SIM-187: the season's beast (double spoils) is offered before the rest
			beasts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				return Wildlife.in_season_now(data, where, String(a["enemy"]), today) and not Wildlife.in_season_now(data, where, String(b["enemy"]), today))
		for r in beasts:
			var enemy_id := String(r["enemy"])
			if season_only and not (int(spot["days"]) == 0 and Wildlife.in_season_now(data, where, enemy_id, today)):
				continue
			var enemy: Dictionary = data.enemies.get(enemy_id, {})
			if enemy.is_empty() or Combat.win_chance(c, data, enemy) < FAIR_FIGHT_MIN_CHANCE:
				continue
			var name := String(enemy.get("name", enemy_id))
			var label := "A %s roams here today, walk up to it" % name
			var short := "%s roams here" % name
			if int(spot["days"]) > 0:
				label = "A %s roams %s today, %s away" % [name, _region_name(data, where), Calendar.format_duration(int(spot["days"]))]
				short = "%s in %s (%s)" % [name, _region_name(data, where), Calendar.format_duration(int(spot["days"]))]
			var in_season := int(spot["days"]) == 0 and Wildlife.in_season_now(data, where, enemy_id, today)
			if in_season:
				var why := "double %s this %s" % [Wildlife.spoils_noun(data, enemy_id), Calendar.season_of(today).to_lower()]
				label = "A %s roams here today (%s), walk up to it" % [name, why]
				short = "%s (%s)" % [name, why]
			var before := found.size()
			_rate_fight(found, c, data, enemy, "roamer", label, 0, short, int(spot["days"]), name + (" roams here today" if int(spot["days"]) == 0 else " in %s, %s away" % [_region_name(data, where), Calendar.format_duration(int(spot["days"]))]))
			if in_season and found.size() > before:
				found[before]["season"] = true
			return {enemy_id: true}
	return {}


## The first `n` of the sorted `found`, but an open sect trial (kind "trial") is never dropped: when it
## falls outside the first `n` it replaces the last shown entry (GUIDE-096).
static func _keep_trial(found: Array[Dictionary], n: int) -> Array[Dictionary]:
	var shown: Array[Dictionary] = found.slice(0, n)
	for f in shown:
		if f.get("kind", "") == "trial":
			return shown
	for f in found:
		if f.get("kind", "") == "trial":
			if not shown.is_empty():
				shown[shown.size() - 1] = f
			return shown
	return shown


## GUIDE-212: win chance from which a fight is "Easy" (label "Weak") rather than a fair one.
const EASY_FIGHT_CHANCE := 0.9


## GUIDE-215: " (N days)" when goal text names a region (e.g. "in Qingshi Village") other than `region_id`, else "".
static func goal_trip_note(c: CharacterData, data: GameData, goal: String, region_id: String) -> String:
	if region_id == "":
		return ""
	var target := hinted_region(data, goal, region_id)
	if target == "":
		return ""
	# GUIDE-268: a road closed by min_realm says when it opens instead of a days tail that cannot be walked yet.
	var days := route_days(c, data, region_id, target)
	if days < 0:
		var gate := route_gate(c, data, region_id, target)
		if not gate.is_empty():
			return " (opens at %s)" % gate["realm_name"]
		days = route_days(c, data, region_id, target, true)
	return " (%s)" % Calendar.format_duration(days) if days > 0 else ""


## "Fair fight" when the entry's chance is below EASY_FIGHT_CHANCE (or it has none) or SIM-381: its expected hp left
## ('hp_left', when present) is below Combat.COSTLY_HP_LEFT, "Easy fight" otherwise.
static func fair_fight_prefix(entry: Dictionary) -> String:
	if entry.has("chance") and float(entry["chance"]) >= EASY_FIGHT_CHANCE and Combat.odds_label_for(float(entry["chance"]), Combat.cost_clause_for(float(entry.get("hp_left", 1.0)), 50)) == "Easy":  # WU-841: one rule
		return "Easy fight"
	return "Fair fight"


## GUIDE-216: "Fair fight: <label> (80 in 100)": the one wording for the journal text, so HUD and journal agree.
static func fight_text(entry: Dictionary, label: String) -> String:
	if String(entry.get("kind", "")) == "trial" and label.begins_with("Sect trial: "):  # SIM-395: a promotion, not a chore fight
		return "Sect trial for %s: %s (%d in 100)" % [label.trim_prefix("Sect trial: "), String(entry.get("enemy", "")), roundi(float(entry.get("chance", 0.0)) * 100.0)]
	return "%s: %s (%d in 100)" % [fair_fight_prefix(entry), label, roundi(float(entry.get("chance", 0.0)) * 100.0)]


## GUIDE-216: how long an event lasts from `end_day` (first day after it): "ends today" on its last day,
## "last day tomorrow", else "N days left". Never "0 days left".
static func ends_phrase(end_day: int, today: int) -> String:
	var n := end_day - today
	if n <= 1:
		return "ends today"
	if n == 2:
		return "last day tomorrow"
	return "%d days left" % n


## fair_fights order: an even fight (chance below EASY_FIGHT_CHANCE) before an easy one, then within each band
## stones paid (most first), then win chance, then text.
static func fair_fight_before(a: Dictionary, b: Dictionary) -> bool:
	# GUIDE-215: the nearest fight first (travel days from here).
	if int(a.get("days", 0)) != int(b.get("days", 0)):
		return int(a.get("days", 0)) < int(b.get("days", 0))
	# SIM-187: the in-season beast here (double spoils) leads the same-distance fights.
	if bool(a.get("season", false)) != bool(b.get("season", false)):
		return bool(a.get("season", false))
	var a_easy := float(a["chance"]) >= EASY_FIGHT_CHANCE
	var b_easy := float(b["chance"]) >= EASY_FIGHT_CHANCE
	if a_easy != b_easy:
		return not a_easy
	if int(a["stones"]) != int(b["stones"]):
		return int(a["stones"]) > int(b["stones"])
	if not is_equal_approx(float(a["chance"]), float(b["chance"])):
		return float(a["chance"]) > float(b["chance"])
	# GUIDE-206: the same foe walking up to you here costs no day, so it leads explore/away.
	if a.get("enemy", "") == b.get("enemy", "") and bool(a.get("walkup", false)) != bool(b.get("walkup", false)):
		return bool(a.get("walkup", false))
	return String(a["text"]) < String(b["text"])


static func _rate_fight(found: Array[Dictionary], c: CharacterData, data: GameData, enemy: Dictionary, kind: String, label: String, stones: int = 0, short: String = "", days: int = 0, phrase: String = "") -> void:
	# SIM-385: a wander-in foe two realms below the player (a mortal beast for a Foundation cultivator; Qi Refining still hunts it) is no fight worth a line; an open season hunt
	# names it through the season-task line instead. SIM-388: the same rule covers a village chore or a bounty against such a foe.
	if (kind == "explore" or kind == "roamer" or kind == "deed" or kind == "bounty") and not label.begins_with("Your hunt") and data.realm_index_of(String(enemy.get("realm", "mortal"))) + 2 <= c.realm_index:
		return
	var chance := Combat.win_chance_at_least(c, data, enemy, FAIR_FIGHT_MIN_CHANCE, Combat.RATING_SAMPLES, fair_quick_margin)
	if chance < FAIR_FIGHT_MIN_CHANCE:
		return
	var hp_left := Combat.expected_hp_left(c, data, enemy)
	found.append({"text": fight_text({"chance": chance, "hp_left": hp_left, "kind": kind, "enemy": String(enemy.get("name", ""))}, label), "chance": chance, "hp_left": hp_left, "kind": kind, "enemy": String(enemy.get("name", "")), "stones": stones, "short": short, "days": days, "walkup": kind == "roamer" and days == 0, "enemy_id": String(enemy.get("id", "")), "worth": spoils_worth(data, enemy), "label": label, "phrase": phrase})


## SIM-397: the first fight line rated below Easy (EASY_FIGHT_CHANCE) and not Deadly (0.15) whose best tactic beats
## the player's by TACTIC_HINT_GAIN gets "tactic": "(Guard: 84 in 100)", appended to its text. Once per card;
## best_tactic runs for that one line only.
const TACTIC_HINT_GAIN := 0.1

static func _add_tactic_clause(entries: Array[Dictionary], c: CharacterData, data: GameData) -> void:
	for e: Dictionary in entries:
		var chance := float(e.get("chance", 0.0))
		var foe: Dictionary = data.enemies.get(String(e.get("enemy_id", "")), {})
		if foe.is_empty() or chance < 0.15 or chance >= EASY_FIGHT_CHANCE:
			continue
		if String(foe.get("style", "")) != "" and not Combat.style_seen(c, data, String(e.get("enemy_id", ""))):
			continue  # SIM-404: an unknown style must not leak through the clause
		var best := Combat.best_tactic(c, data, foe)
		if c.combat_tactic == "auto" and best == Combat.effective_tactic(c, data, foe):
			return  # SIM-411: auto already picks the best
		if best != c.combat_tactic:
			var now := Combat.win_chance_with(c, data, foe, c.combat_tactic)
			var then := Combat.win_chance_with(c, data, foe, best)
			if then - now >= TACTIC_HINT_GAIN:
				var clause := "(%s: %d in 100)" % [String(data.combat_tactics.get(best, {}).get("name", best)), roundi(then * 100.0)]
				e["tactic"] = clause
				e["text"] = "%s %s" % [e["text"], clause]
		return


## GUIDE-276: an Even fight (FAIR_FIGHT_MIN_CHANCE <= chance < EASY_FIGHT_CHANCE) gets "prep", one short clause
## naming the quickest way to tip it ("eat Boar Meat Stew first"), appended to its journal text; Easy fights and
## fights with no step stay plain. The HUD appends "prep" to its short line (`with_worth`).
static func _add_even_prep(entries: Array[Dictionary], c: CharacterData, data: GameData, region_id: String, today: int, flags: Dictionary) -> void:
	for e: Dictionary in entries:
		var chance := float(e.get("chance", 0.0))
		if chance < FAIR_FIGHT_MIN_CHANCE or chance >= EASY_FIGHT_CHANCE or String(e.get("enemy_id", "")) == "":
			continue
		var clause := even_prep_clause(c, data, String(e["enemy_id"]), region_id, today, flags)
		if clause != "":
			e["prep"] = clause
			e["text"] = "%s, %s" % [e["text"], clause]


## GUIDE-276: "eat Boar Meat Stew first" | "buy Cloth Armor first" | "practise X first" | "learn a style first" for the
## best step that tips a fight against `enemy_id`, "" when there is none (or the foe is unknown). At most 6 words.
static func even_prep_clause(c: CharacterData, data: GameData, enemy_id: String, region_id: String, today: int, flags: Dictionary) -> String:
	var foe: Dictionary = data.enemies.get(enemy_id, {})
	if foe.is_empty():
		return ""
	if fighting_hint(c, data, region_id, {}, {}, flags, today) != "":
		var src := style_source(c, data, region_id, {}, {}, flags, today)  # GUIDE-351: name the style
		if src.is_empty():
			return "learn a style first"
		var who := String(src.get("who", ""))
		return "learn %s%s first" % [String(src["style_name"]), " (%s)" % who if who != "" and String(src.get("kind", "")) == "teacher" else ""]
	var base := Combat.win_chance(c, data, foe)
	var ids: Array = []
	for m: Dictionary in Cooking.known_meals(c, data):
		ids.append(String(m["output"]["item"]))
	for item_id: String in ids:
		if c.item_count(item_id) <= 0:
			continue
		var buff: Dictionary = data.items.get(item_id, {}).get("effects", {}).get("buff", {})
		if buff.is_empty() or c.buffs.has(String(buff.get("id", ""))):
			continue
		var saved: Dictionary = c.buffs.duplicate(true)
		Buffs.add_from_effect(c, buff)
		var after := Combat.win_chance(c, data, foe)
		c.buffs = saved
		if after - base >= 0.02:
			return "eat %s first" % data.items[item_id].get("name", item_id)
	if c.realm_index == 1 and c.equipment.get("armor", "") == "":
		var armor_id := affordable_armor(c, data, region_id)
		if armor_id != "":
			return "buy %s first" % data.items[armor_id]["name"]
	var tech_id := Techniques.practice_target(c, data)
	if tech_id != "" and Techniques.days_to_next(c, data, tech_id) > 0:
		return "practise %s first" % data.techniques[tech_id].name
	return ""


## GUIDE-274: a fight rated under this is told how to be won: the odds and the best next step (`prep_step`).
const PREP_BELOW := 0.7


## GUIDE-274: the single best next step that raises the odds against `enemy_id`, as {kind, text, days}; kind "" (and no
## text) when the odds are already >= PREP_BELOW or the foe is unknown. In order of preference: "style" (a fighting
## style to learn here), "meal" (a buffing meal held or cookable now), "armor" (affordable here), "practise" (N days
## to the next level of the combat style), "meditate" (N days to the next stage), else "wait" (an Easy fight to take
## instead). `today` and `flags` (optional) let it see a bounty and today's wanderers. No side effects.
static func prep_step(c: CharacterData, data: GameData, enemy_id: String, region_id: String, today: int = -1, flags: Dictionary = {}, foe_override: Dictionary = {}) -> Dictionary:
	var foe: Dictionary = foe_override if not foe_override.is_empty() else data.enemies.get(enemy_id, {})  # GUIDE-358: a scaled foe
	if foe.is_empty():
		return {"kind": "", "text": "", "days": 0}
	var odds := Combat.win_chance(c, data, foe)
	if odds >= PREP_BELOW:
		return {"kind": "", "text": "", "days": 0}
	var head := "%s %d" % [Combat.label_for_chance(odds), roundi(odds * 100.0)]
	var style := fighting_hint(c, data, region_id, {}, {}, flags, today)
	if style != "":
		return {"kind": "style", "text": "%s: %s" % [head, style.trim_suffix(".")], "days": 0}
	var meal := meal_before_fight(c, data, region_id, today, [{"enemy": String(foe.get("name", ""))}])
	if meal != "":
		return {"kind": "meal", "text": "%s: %s" % [head, meal.trim_suffix(".")], "days": 0}
	if c.realm_index == 1 and c.equipment.get("armor", "") == "":
		var armor_id := affordable_armor(c, data, region_id)
		if armor_id != "":
			return {"kind": "armor", "text": "%s: buy %s here for %d stones" % [head, data.items[armor_id]["name"], merchant_price(c, data, region_id, armor_id, _season_in(flags))], "days": 0}
	var tech_id := Techniques.practice_target(c, data)
	if tech_id != "":
		var days := Techniques.days_to_next(c, data, tech_id)
		if days > 0:
			return {"kind": "practise", "text": "%s: practise %s for about %s" % [head, data.techniques[tech_id].name, Calendar.format_duration(days)], "days": days}
	var stage_days := Cultivation.days_to_next_stage(c, data)
	if stage_days > 0:
		return {"kind": "meditate", "text": "%s: meditate to the next stage, about %s" % [head, Calendar.format_duration(stage_days)], "days": stage_days}
	var easy := ""
	if region_id != "" and today >= 0:
		for f: Dictionary in fair_fights(c, data, flags, today, region_id):
			if float(f.get("chance", 0.0)) >= EASY_FIGHT_CHANCE:
				easy = String(f.get("short", "")) if String(f.get("short", "")) != "" else String(f.get("label", ""))
				break
	return {"kind": "wait", "text": "%s. Wait: an Easy fight is %s" % [head, easy] if easy != "" else "%s. Wait: come back stronger" % head, "days": 0}


## GUIDE-240: wins against one foe after which the HUD fight line looks for a fairer one.
const FIGHT_REPEAT_WINS := 3


## GUIDE-240: when the first entry is an easy fight against a foe beaten FIGHT_REPEAT_WINS+ times, moves the best
## fair (not easy) fight against a fresher foe to the front and marks it "fresh". The list is sorted nearest first
## and holds only fights within one route; with no such fight it stays as it is.
static func prefer_fresh_foe(found: Array[Dictionary], c: CharacterData) -> void:
	if found.is_empty() or float(found[0]["chance"]) < EASY_FIGHT_CHANCE or not _worn_foe(found[0], c):
		return
	for i in range(1, found.size()):
		var f := found[i]
		if float(f["chance"]) < EASY_FIGHT_CHANCE and not _worn_foe(f, c) and String(f.get("kind", "")) != "trial":
			f["fresh"] = true
			found.remove_at(i)
			found.insert(0, f)
			return


static func _worn_foe(entry: Dictionary, c: CharacterData) -> bool:
	var key := String(entry.get("enemy_id", ""))
	return key != "" and int(c.wins_by_foe.get(key, 0)) >= FIGHT_REPEAT_WINS


## GUIDE-240: "hide 6": the best-selling spoil of a foe and its sell price, "" when it drops nothing sellable.
static func spoils_worth(data: GameData, enemy: Dictionary) -> String:
	var best_id := ""
	var best := 0
	for id: String in enemy.get("rewards", {}).get("items", {}):
		var price := Items.sell_price(data, id)
		if price > best:
			best = price
			best_id = id
	if best_id == "":
		return ""
	var name := String(data.items.get(best_id, {}).get("name", best_id)).to_lower()
	return "%s %d" % [name.get_slice(" ", name.get_slice_count(" ") - 1), best]


## GUIDE-240: the short HUD line plus " · hide 6" for a promoted fresh foe, when it stays within 60 characters.
static func with_worth(short_line: String, entry: Dictionary) -> String:
	var worth := String(entry.get("worth", ""))
	var line := short_line
	if bool(entry.get("fresh", false)) and worth != "":
		var full := "%s · %s" % [short_line, worth]
		line = full if full.length() <= 60 else short_line
	var prep := String(entry.get("prep", ""))
	if prep != "" and short_line.begins_with("Fair fight"):
		line = "%s, %s" % [line, prep]
	var tactic := String(entry.get("tactic", ""))
	return "%s %s" % [line, tactic] if tactic != "" and short_line.begins_with("Fair fight") else line


## Spirit stones in a reward/effects dict's `items`, 0 when none.
static func _item_stones(block: Dictionary) -> int:
	return int(block.get("items", {}).get("spirit_stone", 0))


## GUIDE-029: how to close the stone gap to the next realm's pill, "" unless the "Save for" goal is
## showing and the stones fall short. Names the fair fight (`fights`, from fair_fights) that pays most.
static func pill_gap_note(c: CharacterData, data: GameData, fights: Array) -> String:
	var price := next_realm_pill_price(c, data)
	var short := price - c.item_count("spirit_stone")
	if pill_saving_goal(c, data) == "" or short <= 0 or sect_pill_claim(c, data) != "":
		return ""
	var best: Dictionary = {}
	for f: Dictionary in fights:
		if int(f.get("stones", 0)) > int(best.get("stones", 0)):
			best = f
	if best.is_empty():
		return "%d stones short. Bounties, sect missions and selling herbs and ore pay best." % short
	return "%d stones short. %s pays %d." % [short, String(best["text"]).get_slice(" (", 0).trim_prefix("Fair fight: ").trim_prefix("Easy fight: "), int(best["stones"])]


## " A fairer fight: <text>." for the best fair fight, "" when there is none or it is the foe just lost to.
static func fairer_fight_note(entries: Array, lost_enemy_name: String) -> String:
	if entries.is_empty():
		return ""
	var best: Dictionary = entries[0]
	if String(best.get("enemy", "")) == lost_enemy_name:
		return ""
	return " A fairer fight: %s." % fight_phrase(best)


## GUIDE-258: the entry's wording without its "Easy fight"/"Fair fight" label: "drive off the wild boar for Headman Zhou
## (96 in 100)". Entries without a `phrase` (missions, bounties, trials, rivals) use their label.
static func fight_phrase(entry: Dictionary) -> String:
	var body := String(entry.get("phrase", ""))
	if body == "":
		body = String(entry.get("label", ""))
	if body == "":
		return String(entry.get("text", "")).trim_prefix("Fair fight: ").trim_prefix("Easy fight: ")
	return "%s (%d in 100)" % [body, roundi(float(entry.get("chance", 0.0)) * 100.0)]


static func _lower_first(t: String) -> String:
	return t.substr(0, 1).to_lower() + t.substr(1)


static func _deed_phrase(task: String, giver: String) -> String:
	return "%s for %s" % [_lower_first(task), giver]


## SIM-335: the last five child milestones, newest first; dim once older than 60 days. Pure.
static func _family_entry(out: Array[Dictionary], flags: Dictionary, today: int) -> void:
	var notes := Children.notes(flags)
	notes.reverse()
	for note in notes.slice(0, 5):
		var day := int(note["day"])
		var text := String(note["text"])
		if day >= 0:
			text = "%s: %s" % [Calendar.format_date(day), text]
		_add(out, "Family", text, "normal" if day < 0 or today - day <= 60 else "dim")


static func _add(out: Array[Dictionary], section: String, text: String, tone: String) -> void:
	out.append({"section": section, "text": text, "tone": tone})


static func _region_name(data: GameData, region_id: String) -> String:
	return String(data.regions.get(region_id, {}).get("name", region_id))


## Joinable events in regions other than the current one (dim when the check fails).
static func _other_region_event_entries(out: Array[Dictionary], c: CharacterData, data: GameData, today: int, region_id: String, events: Array) -> void:
	for instance: Dictionary in events:
		var where := String(instance.get("region", ""))
		if where == region_id:
			continue
		var event_id := String(instance["id"])
		var def := WorldEvents.def_of(data, event_id)
		var label := "%s in %s" % [WorldEvents.event_name(data, event_id), _region_name(data, where)]
		for kind in ["tournament", "defence"]:
			if not def.has(kind):
				continue
			var reason := WorldEvents.check_join(data, events, c, event_id, kind, where)
			_add(out, "World events", "%s: you can enter, %s" % [label, ends_phrase(int(instance["end_day"]), today)] if reason == "" else "%s: %s" % [label, reason], "normal" if reason == "" else "dim")


## Festivals in this region or a neighbouring one.
static func _festival_entries(out: Array[Dictionary], data: GameData, today: int, region_id: String, events: Array, flags: Dictionary = {}) -> void:
	for instance: Dictionary in events:
		var event_id := String(instance["id"])
		var where := String(instance.get("region", ""))
		if WorldEvents.is_festival(data, event_id) and Exploration.is_nearby(data, region_id, where):
			_add(out, "Opportunities", "%s in %s: %s" % [WorldEvents.event_name(data, event_id), _region_name(data, where), ends_phrase(int(instance["end_day"]), today)], "normal")
		var activity := WorldEvents.activity_of(data, event_id)
		if where == region_id and not activity.is_empty() and not bool(instance.get("activity_done", false)):
			_add(out, "Opportunities", "Festival: %s at %s (ask a merchant; once this festival)." % [activity["name"], _region_name(data, where)], "normal")
		# FEST-006: one low-priority line while the contest is open to the player this year.
		var contest := FestivalContest.contest_of(data, event_id)
		if where == region_id and not contest.is_empty() and not flags.has(FestivalContest.flag_key(event_id, Calendar.year_of(today))):
			_add(out, "Next steps", "The %s are on at the festival stall today." % String(contest["name"]), "dim")


## Children to teach, garden plots, companion beasts and pregnancies.
static func _household_entries(out: Array[Dictionary], c: CharacterData, data: GameData, people: Dictionary) -> void:
	for child_id in Children.kin_ids(c, people):  # SIM-355: grandchildren too
		var child: CharacterData = people.get(child_id)
		if child == null or Training.check_child(c, child, people) != "":
			continue
		if Children.can_cultivate_yet(child, data) and Training.current(child) == "" and Training.has_options(c, child, data, people):
			var who := child.name if c.children.has(child_id) else "%s, your grandchild" % child.name
			_add(out, "Household", "%s (age %d) can be trained or taught now." % [who, child.age_years()], "normal")
	var ready := 0
	for plot: Dictionary in c.garden:
		if int(plot.get("days_left", 1)) <= 0:
			ready += 1
	if ready > 0:
		_add(out, "Household", "%d spirit garden plot%s ready to harvest." % [ready, "" if ready == 1 else "s"], "normal")
	var food := Beasts.best_food(c, data)
	for beast_id in c.companions:
		var beast := Beasts.beast_name(data, beast_id)
		if Beasts.outgrown_by(c, data, beast_id) >= 1.0:
			_add(out, "Household", "You have outgrown your %s; its help is fading." % beast, "dim")
		if food != "" and Beasts.check_feed(c, data, beast_id, food) == "":
			_add(out, "Household", "Your %s can be fed." % beast, "normal")
	for line in Children.describe_pregnancies(c, people):
		_add(out, "Household", line, "dim")


## "Rival: <name>, <realm> (<relation>)" once the rival has been met (RIVAL-004).
static func _rival_entry(out: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary, people: Dictionary, favor: Dictionary = {}, region_id: String = "") -> void:
	if c.rival == "" or not flags.get(Rivals.FIRST_MEETING_FLAG, false):
		return
	var rival: CharacterData = people.get(c.rival)
	if rival == null:
		return
	if not rival.alive:
		var fallen_record := Rivals.bout_record_text(flags)
		_add(out, "Household", "Rival: %s (fallen%s)" % [rival.name, "; " + fallen_record if fallen_record != "" else ""], "dim")
		return
	var tone := "dim"
	if rival.realm_index > c.realm_index or (rival.realm_index == c.realm_index and rival.stage > c.stage):
		tone = "warning"
	elif rival.realm_index < c.realm_index or rival.stage < c.stage:
		tone = "normal"
	var feeling := Rivals.attitude_text(Rivals.attitude(c, rival, int(favor.get(rival.id, 0)), data), rival.gender)
	var relation := Rivals.relation_text(c, rival)
	if feeling != "":
		relation += "; " + feeling
	var record := Rivals.bout_record_text(flags)
	if record != "":
		relation += "; " + record
	# GUIDE-035: say where they are when it is not here.
	var where := Rivals.where_text(rival, data, region_id)
	_add(out, "Household", "Rival: %s, %s%s (%s)" % [rival.name, Cultivation.realm_label(rival, data), where, relation], tone)
	# RIVAL-018: say what it takes to stand against a rival a realm ahead.
	if Rivals.relation(c, rival) == "stronger":
		var realm_name := data.realms[rival.realm_index].name
		if Rivals.attitude(c, rival, int(favor.get(rival.id, 0)), data) == "bitter":
			_add(out, "Household", "Reach %s before %s comes looking for you." % [realm_name, rival.name], "dim")
		else:
			_add(out, "Household", "Reach %s to stand a chance against %s." % [realm_name, rival.name], "dim")


const KARMA_JOURNAL_MAX := 3


## GRAT-001: who owes you and who holds a grudge (section "Debts and grudges").
## The named rival's grudge is left to the rival entry.
static func _karma_entries(out: Array[Dictionary], c: CharacterData, data: GameData, people: Dictionary) -> void:
	if people.is_empty():
		return
	var ally_min := int(data.karma.get("gratitude", {}).get("ally_strike", {}).get("min_gratitude", 60))
	var repay_min := int(data.karma.get("gratitude", {}).get("repay", {}).get("min_gratitude", 40))
	var hunt_min := int(data.karma.get("hunt", {}).get("min_grudge", 40))
	for npc in _ledger_top(c.gratitude, c, people, ""):
		var value := Karma.gratitude(c, npc.id)
		var text := "%s owes you a debt of gratitude" % npc.name
		if value >= ally_min:
			var where := Npcs.region_of(npc, data)
			text += " and would join a fight at your side" + (" in " + Exploration.region_name(data, where) if where != "" else "")
		elif value >= repay_min:
			text += " and may send you gifts"
		_add(out, "Debts and grudges", text, "normal")
	for npc in _ledger_top(c.grudges, c, people, c.rival):
		var value := Karma.grudge(c, npc.id)
		var text := "%s holds %s against you" % [npc.name, Karma.grudge_word(value, data)]
		if value >= hunt_min:
			text += ". They may ambush you on the road; amends cost %d stones" % Karma.amends_cost(c, npc.id, data)
			var where := Npcs.region_of(npc, data)
			if where != "":
				text += " (in %s)" % Exploration.region_name(data, where)
			_add(out, "Debts and grudges", text, "warning")
		else:
			_add(out, "Debts and grudges", text, "dim")


## Up to KARMA_JOURNAL_MAX living NPCs with a positive `ledger` value, highest first (ties by name).
static func _ledger_top(ledger: Dictionary, c: CharacterData, people: Dictionary, skip_id: String) -> Array[CharacterData]:
	var found: Array[CharacterData] = []
	for id: String in ledger:
		var npc: CharacterData = people.get(id)
		if npc == null or not npc.alive or id == skip_id or int(ledger[id]) <= 0:
			continue
		found.append(npc)
	found.sort_custom(func(a: CharacterData, b: CharacterData) -> bool:
		var va := int(ledger[a.id])
		var vb := int(ledger[b.id])
		return a.name < b.name if va == vb else va > vb)
	return found.slice(0, KARMA_JOURNAL_MAX)


## SIM-033: "Lecture at the <hall>: this month (N days left)." with the hall named; only while it can be attended.
static func _lecture_hint(c: CharacterData, data: GameData, today: int) -> String:
	if Sects.check_lecture(c, data, today) != "":
		return ""
	var hall := Sects.hall_name(data, Sects.home_region(data, String(c.sect["id"])), c)
	var gift := " (the elder gives a lesson note)" if Sects.lecture_gift_pending(c, data) else ""
	return "Lecture at the %s%s: this month (%d days left)." % [hall if hall != "" else "sect hall", gift, Sects.days_left_in_month(today)]


## SECT-038: "The <sect> contest is open this month" while a member can enter it.
## SECT-051: the next rank's trial before it opens. {} unless `c` is in a sect whose next rank asks a trial, has at least
## TRIAL_PREVIEW_SHARE of that rank's contribution, the odds against the examiner are below even and the examiner's advice
## is not empty (an open trial is covered by the trial lines). Else {rank_name, odds, word, advice}.
const TRIAL_PREVIEW_SHARE := 0.5
const TRIAL_PREVIEW_DAYS := 7


static func trial_preview(c: CharacterData, data: GameData) -> Dictionary:
	if c.is_rogue() or not Sects.needs_trial(c, data) or trial_odds(c, data) >= 0.0:
		return {}
	var rank := Sects.next_rank(c, data)
	var sect: SectDef = data.sects[c.sect["id"]]
	var need := int(sect.ranks[rank].get("contribution", 0))
	if need <= 0 or float(int(c.sect.get("contribution", 0))) < float(need) * TRIAL_PREVIEW_SHARE:
		return {}
	var odds := Combat.win_chance(c, data, Sects.trial_foe(c, data))
	var advice := Sects.trial_advice(c, data)
	if odds >= 0.5 or advice == "":
		return {}
	return {"rank_name": sect.rank_name(rank), "odds": odds, "word": Combat.label_for_chance(odds), "advice": advice}


## SECT-053: the world flag holding the day the Prepare hint was last due for the next rank.
static func trial_prep_key(c: CharacterData, data: GameData) -> String:
	return "trial_prep_seen_%d" % Sects.next_rank(c, data)


## SECT-053: true when the Prepare hint for the next rank has not been shown, or last showed TRIAL_PREVIEW_DAYS ago or more.
static func trial_prep_due(c: CharacterData, data: GameData, today: int, flags: Dictionary) -> bool:
	var seen := int(flags.get(trial_prep_key(c, data), -1))
	return seen < 0 or today < seen or today - seen >= TRIAL_PREVIEW_DAYS


## SECT-053: "Prepare for the Inner Disciple trial (now Hard, 12 in 100): Learn an attack technique; ...", shown on the first
## day it applies (`trial_prep_due`) and on that day only, then again every TRIAL_PREVIEW_DAYS days. `flags` are the world flags;
## `note_trial_prep` writes the day. "" when `trial_preview` is empty.
static func trial_preview_hint(c: CharacterData, data: GameData, today: int, flags: Dictionary = {}) -> String:
	if today < 0:
		return ""
	var p := trial_preview(c, data)
	if p.is_empty():
		return ""
	if int(flags.get(trial_prep_key(c, data), -1)) != today and not trial_prep_due(c, data, today, flags):
		return ""
	return "Prepare for the %s trial (now %s, %d in 100): %s" % [p["rank_name"], String(p["word"]), roundi(float(p["odds"]) * 100.0), p["advice"]]


## SECT-053: records `today` as the day the Prepare hint shows, when it is due and there is a preview. GameState calls it once
## per day advance.
static func note_trial_prep(c: CharacterData, data: GameData, today: int, flags: Dictionary) -> void:
	if c.is_rogue() or not Sects.needs_trial(c, data) or trial_preview(c, data).is_empty():
		return
	if trial_prep_due(c, data, today, flags):
		flags[trial_prep_key(c, data)] = today


## SECT-051: days before the contest month within which an outer disciple sees the odds line.
const CONTEST_ODDS_DAYS := 20


## GUIDE-358: the contest round with the lowest win chance, as {round, foe_id, foe_name, foe, odds}; {} when it has no foes.
## SIM-110: the last round is the player's rival when they sit in the same sect (`people` holds the rival), the way
## GameState._contest_foe fills it, so the odds name the foe the player really faces.
static func _worst_contest_round(c: CharacterData, data: GameData, today: int = 0, people: Dictionary = {}) -> Dictionary:
	var worst := {}
	var rival := Rivals.rival_of(c, people)
	var rounds := int(Sects.contest_def(c, data).get("rounds", 0))
	var index := 0
	while true:
		var round_def := Sects.contest_round(c, data, index)
		if round_def.is_empty():
			break
		index += 1
		var foe_id := String(round_def["foe"])
		if not data.enemies.has(foe_id):
			continue
		var foe := Sects.contest_opponent(c, data, index - 1, today)
		if index == rounds and Rivals.contest_rival(c, rival, data):
			foe = Karma.npc_enemy(rival, data, c)
			foe["spar"] = true
		var chance := Combat.win_chance(c, data, foe)
		if worst.is_empty() or chance < float(worst["odds"]):
			worst = {"round": index, "foe_id": foe_id, "foe_name": Sects.contest_foe_short(foe), "foe": foe, "odds": chance}
	return worst


## SIM-131: below this chance the contest is out of reach for now and the card says what would raise it.
const CONTEST_OUT_OF_REACH := 0.10


## SIM-131: " Out of reach for now (odds N in 100): foes are <stage>. Fastest: <qi source>." when the outer contest's worst
## round is won under CONTEST_OUT_OF_REACH and `c` is below that foe's realm/stage; else "". Odds that round to 0 read "under 1".
static func contest_reach_clause(c: CharacterData, data: GameData, region_id: String = "", today: int = 0, flags: Dictionary = {}, people: Dictionary = {}) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])) or not Sects.next_by_contest(c, data):
		return ""
	var worst := _worst_contest_round(c, data, maxi(today, 0), people)
	if worst.is_empty() or float(worst["odds"]) >= CONTEST_OUT_OF_REACH:
		return ""
	var foe: Dictionary = worst["foe"]
	var foe_realm := data.realm_index_of(String(foe.get("realm", "mortal")))
	var foe_stage := int(foe.get("stage", 0))
	if c.realm_index > foe_realm or (c.realm_index == foe_realm and c.stage >= foe_stage):
		return ""
	var label: String = (data.realms[foe_realm] as RealmDef).stage_label(foe_stage) if foe_stage > 0 else (data.realms[foe_realm] as RealmDef).name
	var source := ""
	if region_id != "":
		var offer := qi_pill_offer_near(c, data, region_id, flags)
		if not offer.is_empty():
			source = " Fastest: buy %s from %s." % [offer["name"], offer["merchant"]]
		else:
			var spot := best_qi_reachable(c, data, region_id, flags)
			if not spot.is_empty() and String(spot.get("name", "")) != "":
				source = " Fastest: meditate at %s." % spot["name"]
	var pct := roundi(float(worst["odds"]) * 100.0)
	var odds_text := "under 1" if pct < 1 else str(pct)  # REVIEW: never "odds 0 in 100"
	return " Out of reach for now (odds %s in 100): foes are %s.%s" % [odds_text, label, source]


## SECT-051: the chance of beating the strongest entrant of `c`'s contest (lowest win chance over its rounds), or -1.0.
static func contest_odds(c: CharacterData, data: GameData, today: int = 0, people: Dictionary = {}) -> float:
	var worst := _worst_contest_round(c, data, maxi(today, 0), people)
	return -1.0 if worst.is_empty() else float(worst["odds"])


## GUIDE-358: how to prepare for the outer contest, like `trial_preview`: {round, foe_name, odds, word, advice} when `c` is an
## outer disciple whose next rank is won at the contest and the worst round's odds are under 0.5 (advice from `prep_step`
## against that round's scaled foe), else {}.
static func contest_preview(c: CharacterData, data: GameData, region_id: String = "", today: int = -1, flags: Dictionary = {}, people: Dictionary = {}) -> Dictionary:
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])) or not Sects.next_by_contest(c, data):
		return {}
	var worst := _worst_contest_round(c, data, maxi(today, 0), people)
	if worst.is_empty() or float(worst["odds"]) >= 0.5:
		return {}
	var step := prep_step(c, data, String(worst["foe_id"]), region_id, today, flags, worst["foe"])
	var advice := String(step.get("text", ""))
	if advice == "":
		return {}
	return {"round": worst["round"], "foe_name": worst["foe_name"], "odds": worst["odds"], "word": Combat.label_for_chance(float(worst["odds"])), "advice": advice}


## GUIDE-358: the world flag holding the day the contest advice was last due, per contest year.
static func contest_prep_key(c: CharacterData, data: GameData, today: int) -> String:
	return "contest_prep_seen_%d" % ((today + Sects.days_until_contest(c, data, today)) / Calendar.DAYS_PER_YEAR)


## GUIDE-358: true when the contest advice has not shown this window, or last showed TRIAL_PREVIEW_DAYS ago or more.
static func contest_prep_due(c: CharacterData, data: GameData, today: int, flags: Dictionary) -> bool:
	var seen := int(flags.get(contest_prep_key(c, data, today), -1))
	return seen < 0 or today < seen or today - seen >= TRIAL_PREVIEW_DAYS


## GUIDE-358: the advice text to show today ("" when there is none or it was shown and acted on lately).
static func _contest_advice_today(c: CharacterData, data: GameData, today: int, region_id: String, flags: Dictionary, people: Dictionary = {}) -> String:
	var days := Sects.days_until_contest(c, data, today)
	if days < 1 or days > CONTEST_ODDS_DAYS:
		return ""
	if int(flags.get(contest_prep_key(c, data, today), -1)) != today and not contest_prep_due(c, data, today, flags):
		return ""
	return String(contest_preview(c, data, region_id, today, flags, people).get("advice", ""))


## GUIDE-358: records `today` as the day the contest advice shows, when it is due. GameState calls it once per day advance.
static func note_contest_prep(c: CharacterData, data: GameData, today: int, region_id: String, flags: Dictionary, people: Dictionary = {}) -> void:
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])) or not Sects.next_by_contest(c, data):
		return
	var days := Sects.days_until_contest(c, data, today)
	if days < 1 or days > CONTEST_ODDS_DAYS or contest_preview(c, data, region_id, today, flags, people).is_empty():
		return
	if contest_prep_due(c, data, today, flags):
		flags[contest_prep_key(c, data, today)] = today


## SECT-051: "Outer contest in 12d at Azure Cloud Hall: your odds Even" from CONTEST_ODDS_DAYS before the contest month,
## only for a member whose next rank is won at the contest (hidden once rank 1 is held, for rogues and when the report is owed).
## GUIDE-358: the advice is appended when the whole line stays <= 84 characters (else `contest_prep_hint` is a second line).
static func contest_odds_hint(c: CharacterData, data: GameData, today: int, flags: Dictionary = {}, region_id: String = "", people: Dictionary = {}) -> String:
	var line := _contest_odds_line(c, data, today, people)
	if line == "":
		return ""
	var advice := _contest_advice_today(c, data, today, region_id, flags, people)
	if advice != "" and (line + ": " + advice).length() <= 84:
		return line + ": " + advice
	return line


## GUIDE-358: "Before the contest: <advice>" when the advice did not fit on the odds line.
static func contest_prep_hint(c: CharacterData, data: GameData, today: int, flags: Dictionary = {}, region_id: String = "", people: Dictionary = {}) -> String:
	var line := _contest_odds_line(c, data, today, people)
	if line == "":
		return ""
	var advice := _contest_advice_today(c, data, today, region_id, flags, people)
	if advice == "" or (line + ": " + advice).length() <= 84:
		return ""
	return "Before the contest: " + advice


static func _contest_odds_line(c: CharacterData, data: GameData, today: int, people: Dictionary = {}) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])) or not Sects.next_by_contest(c, data):
		return ""
	var days := Sects.days_until_contest(c, data, today)
	if days < 1 or days > CONTEST_ODDS_DAYS:
		return ""
	var chance := contest_odds(c, data, 0, people)
	if chance < 0.0:
		return ""
	var hall := Sects.hall_name(data, Sects.home_region(data, String(c.sect["id"])), c)
	var line := "Outer contest in %dd at %s: your odds %s" % [days, hall if hall != "" else "the sect hall", Combat.label_for_chance(chance)]
	if line.length() > 84:
		line = "Outer contest in %dd: your odds %s" % [days, Combat.label_for_chance(chance)]
	return line


## SECT-051: the day the contest opens for an outer disciple chasing rank 1: where to go.
static func contest_day_hint(c: CharacterData, data: GameData, region_id: String, today: int) -> String:
	if c.is_rogue() or not data.sects.has(String(c.sect["id"])) or not Sects.next_by_contest(c, data):
		return ""
	if not Sects.contest_open(c, data, today) or today % Calendar.DAYS_PER_MONTH != 0:
		return ""
	return "Outer contest opens today: enter %s." % _hall_where(c, data, region_id)


## SIM-315: names the hall ("at the Azure Hall in Azure Peak (2d)") and stays hidden while the walk there takes longer
## than the month has left, so the line is never one the player cannot act on.
static func _contest_hint(c: CharacterData, data: GameData, today: int, region_id: String = "") -> String:
	if not Sects.contest_open(c, data, today):
		return ""
	if region_id != "":
		var hall_days := route_days(c, data, region_id, Sects.home_region(data, String(c.sect["id"])))
		if hall_days > Sects.days_left_in_month(today):
			return ""
	return "The %s %s is open this month; enter %s." % [(data.sects[c.sect["id"]] as SectDef).name, "inner-sect contest" if Sects.is_inner_contest(c, data) else "contest", _hall_where(c, data, region_id)]


const SEASONAL_JOURNAL_MAX := 2


static func _opportunity_entries(out: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String = "") -> void:
	var ready := craftable_now(c, data)
	if not ready.is_empty():
		var more := "" if ready.size() == 1 else " (and %d more)" % (ready.size() - 1)
		var place := workshop_place(data, region_id)
		_add(out, "Opportunities", "You have everything to make %s%s: craft it at %s." % [data.recipes[ready[0]].get("name", ready[0]), more, place if place != "" else "a workshop"], "normal")
	if region_id != "":
		var rumors := discovery_rumors(c, data, flags, region_id)
		if not rumors.is_empty():
			_add(out, "Opportunities", "Rumor: %s" % rumors[0], "normal")
	if region_id != "":
		var roads := unexplored_routes(c, data, region_id)
		for i in mini(roads.size(), UNEXPLORED_JOURNAL_MAX):
			_add(out, "Opportunities", "Unexplored: %s (%d days' road)" % [roads[i]["name"], roads[i]["days"]], "normal")
	if region_id != "":
		var progress := Exploration.region_progress(c, data, region_id, flags)
		if int(progress["met"]) < int(progress["total"]):
			_add(out, "Opportunities", "%s: you have seen %d of %d happenings here." % [_region_name(data, region_id), progress["met"], progress["total"]], "dim")
		else:
			var explored := explored_out_hint(c, data, region_id, flags)
			if explored != "":
				_add(out, "Opportunities", explored, "dim")
	if region_id != "":
		var fame := Renown.title(c, data, region_id)
		if fame != "":
			var off := roundi((1.0 - Renown.buy_multiplier(c, data, region_id)) * 100.0)
			_add(out, "Opportunities", "Your name in %s: %s (merchants give you %d%% off)." % [_region_name(data, region_id), fame, off], "normal")
		var deeper := Exploration.next_deep_path(c, data, region_id)
		if deeper >= 0:
			_add(out, "Opportunities", "%s: explored %d days. Something deeper waits after %d." % [_region_name(data, region_id), Exploration.familiarity(c, region_id), deeper], "normal")
	if today >= 0:
		var hunt := Bounties.active(c, data, today)
		if not hunt.is_empty():
			var prey: String = data.enemies.get(String(hunt["enemy"]), {}).get("name", hunt["enemy"])
			var roams := " (it roams the %s map today)" % _region_name(data, String(hunt["region"])) if not Wildlife.bounty_roamer(c, data, String(hunt["region"]), today, flags).is_empty() else ""
			_add(out, "Opportunities", "Bounty: %s in %s (%d days left, %d stones)%s." % [prey, _region_name(data, String(hunt["region"])), int(hunt["until_day"]) - today, int(hunt["reward_stones"]), roams], "normal")
		var shown_herbs := 0
		for h in Exploration.seasonal_highlights(data, Calendar.season_of(today)):
			if shown_herbs >= SEASONAL_JOURNAL_MAX:
				break
			if Exploration.visited(c, h["region"]):
				_add(out, "Opportunities", "In season: %s at %s (%s)" % [h["item_name"], h["place"], h["region_name"]], "normal")
				shown_herbs += 1
	if Sects.check_lecture(c, data, today) == "":
		var sect: SectDef = data.sects[c.sect["id"]]
		_add(out, "Opportunities", "Attend %s at the %s hall (once a month)" % [Sects.lecture_def(c, data).get("name", "the lecture"), sect.name], "normal")
	var realm_ids: Array = data.secret_realms.keys()
	realm_ids.sort()
	for realm_id: String in realm_ids:
		var def: Dictionary = data.secret_realms[realm_id]
		if not SecretRealms.admits(c, data, def) or SecretRealms.has_inherited(c, realm_id):
			continue
		var label := "%s (%s)" % [String(def.get("name", realm_id)), _region_name(data, String(def.get("region", "")))]
		if String(def.get("entry_item", "")) != "" and SecretRealms.entry_item_needed(c, data, def, today) != "":
			label += " (needs %s)" % SecretRealms.entry_item_needed(c, data, def, today)
		if SecretRealms.is_open(def, today):
			var left := SecretRealms.days_until_close(def, today)
			_add(out, "Opportunities", "%s is open: %d days left, %d/%d floors cleared" % [label, left, SecretRealms.floors_cleared(c, def, today), (def.get("floors", []) as Array).size()], "warning" if left <= 7 else "normal")
		elif SecretRealms.days_until_open(def, today) <= 60:
			_add(out, "Opportunities", "%s opens in %d days" % [label, SecretRealms.days_until_open(def, today)], "dim")
	var legacy_ids: Array = data.inheritances.keys()
	legacy_ids.sort()
	for id: String in legacy_ids:
		var def: Dictionary = data.inheritances[id]
		if Inheritances.is_claimed(id, flags) or Inheritances.is_lost(def, today, flags) or today < Inheritances.appears_day(def):
			continue
		var stage_count := (def.get("stages", []) as Array).size()
		var cleared := Inheritances.stages_cleared(c, id)
		if cleared >= stage_count:
			continue
		var text := "%s (%s): %d/%d trials passed (%s)" % [String(def.get("name", id)), _region_name(data, String(def.get("region", ""))), cleared, stage_count, Inheritances.time_left_text(def, today)]
		var reason := Inheritances.check_attempt(c, data, id, String(def.get("region", "")), today, flags)
		var tone := "dim"
		if reason == "":
			tone = "warning" if Inheritances.deadline_day(def) - today < Calendar.DAYS_PER_YEAR else "normal"
		_add(out, "Opportunities", text if reason == "" else "%s. %s" % [text, reason], tone)


static func _errand_entries(out: Array[Dictionary], data: GameData, flags: Dictionary) -> void:
	for errand: Dictionary in data.errands:
		if bool(flags.get(String(errand["asked_flag"]), false)) and not bool(flags.get(String(errand["done_flag"]), false)):
			_add(out, "Errands", String(errand["text"]), "normal")


## GUIDE-257: one "Errands" line per open teacher favor errand (a deed with `favor` in the deed_context of an NPC the
## player has met, who still has an unlearned lesson): "<Teacher> (<Region>, <N>d away|here): <hint>, <days> day(s), +<F> favor toward <lesson>."
static func _teacher_errand_entries(out: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary, today: int, region_id: String, people: Dictionary, favor: Dictionary) -> void:
	if today < 0 or region_id == "":
		return
	var map := _route_day_map(c, data, region_id, -1, true)
	for npc_id: String in data.npcs:
		var npc: CharacterData = people.get(npc_id)
		var context := String(data.npcs[npc_id].get("deed_context", ""))
		if npc == null or not npc.alive or context == "" or not favor.has(npc_id):
			continue
		var lesson := ""
		var lesson_need := 1000000
		for t in Npcs.teachings(npc_id, c, data, int(favor[npc_id])):
			if not bool(t["known"]) and int(t["need_favor"]) < lesson_need:
				lesson = String(t["name"])
				lesson_need = int(t["need_favor"])
		if lesson == "":
			continue
		for deed: Dictionary in Deeds.available(data, context, flags):
			var gain := int(deed.get("favor", {}).get(npc_id, 0))
			if gain <= 0 or Deeds.check(c, data, deed, flags, today) != "":
				continue
			var at := Npcs.region_of(npc, data)
			var days := int(map["days"].get(at, -1))
			var rdef: Dictionary = data.regions.get(at, {})
			var where := String(rdef.get("short_name", rdef.get("name", at)))
			where += ", here" if at == region_id else (", %dd away" % days if days >= 0 else "")
			var phrase := String(deed.get("hint", deed.get("name", "")))
			var n := int(deed.get("days", 0))
			_add(out, "Errands", "%s (%s): %s, %d day%s, +%d favor toward %s." % [npc.name, where, phrase, n, "" if n == 1 else "s", gain, lesson], "normal" if at == region_id else "dim")
			break


## Expected tribulation damage at or above this share of hp + shield reads "close" (FOUND-007).
const CLOSE_CALL_SHARE := 0.9


## What the next breakthrough's Heavenly Tribulation would do to you (FOUND-005):
## {text, tone}, or {} when you are not on the last stage or the next realm has none.
static func tribulation_note(c: CharacterData, data: GameData) -> Dictionary:
	if c.realm_index + 1 >= data.realms.size() or not Tribulation.has_tribulation(data, c.realm_index + 1):
		return {}
	if c.stage + 1 < data.realms[c.realm_index].stage_count():
		return {}
	var p := Tribulation.preview(c, data, c.realm_index + 1)
	var shield := int(p["shield"])
	var text := "Heavenly Tribulation ahead: %d waves%s, likely %d damage against your %d hp%s." % [
		int(p["waves"]),
		" and a heart demon" if p["heart_demon"] else "",
		int(p["expected_damage"]),
		int(p["max_hp"]),
		" and a %d-point shield" % shield if shield > 0 else "",
	]
	var tone := "normal"
	if int(p["expected_damage"]) >= int(p["max_hp"]) + shield:
		text += " You would not survive it yet: ready a shield talisman, train a defense technique or wear better armor."
		tone = "warning"
	elif float(p["expected_damage"]) >= CLOSE_CALL_SHARE * float(int(p["max_hp"]) + shield):
		text += " It will be close: a shield talisman or better armor would make it safer."
		tone = "warning"
	return {"text": text, "tone": tone}


static func _breakthrough_entries(out: Array[Dictionary], c: CharacterData, data: GameData, density: float) -> void:
	var realm: RealmDef = data.realms[c.realm_index]
	var next_label := ""
	if c.stage + 1 < realm.stage_count():
		next_label = realm.stage_label(c.stage + 1)
	elif c.realm_index + 1 < data.realms.size():
		next_label = data.realms[c.realm_index + 1].name
	if next_label != "":
		_add(out, "Breakthrough", "Qi: %s / %s for %s" % [_commas(int(c.qi)), _commas(int(Cultivation.qi_required(c, data))), next_label], "normal")
	var trib := tribulation_note(c, data)
	if not trib.is_empty():
		_add(out, "Breakthrough", String(trib["text"]), String(trib["tone"]))
	if Cultivation.can_attempt_breakthrough(c, data):
		_add(out, "Breakthrough", "You are at a bottleneck: break through to go further.", "warning")
		var odds := chance_text(c, data)
		if odds != "":
			_add(out, "Breakthrough", "Odds now: " + odds, "normal")
		var raise := pill_source_hint(c, data)
		if raise != "":
			_add(out, "Breakthrough", "To raise them: " + raise, "normal")
	elif Cultivation.is_at_bottleneck(c, data):
		_add(out, "Breakthrough", "You stand at the peak of the highest realm known.", "normal")
	else:
		var days := Cultivation.days_to_bottleneck(c, data, density)
		if days > 0:
			_add(out, "Breakthrough", "About %s of meditation here." % Calendar.format_rough(days), "normal")
		if days >= 1 and days <= 30:
			var prepare := pill_source_hint(c, data)
			if prepare != "":
				_add(out, "Breakthrough", "Prepare: " + prepare, "dim")
	var pills: PackedStringArray = []
	for item_id in c.inventory:
		if _usable_breakthrough_item(c, data, item_id):
			pills.append("%s (held %d)" % [String(data.items[item_id]["name"]), c.item_count(item_id)])
	pills.sort()
	if not pills.is_empty():
		_add(out, "Breakthrough", "Pills that help: %s" % ", ".join(pills), "normal")
	if c.breakthrough_bonus > 0.0:
		_add(out, "Breakthrough", "Pill bonus active: +%d%%" % roundi(c.breakthrough_bonus * 100), "normal")


static func _sect_entries(out: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary = {}, today: int = 0) -> void:
	var member := Sects.member_text(c, data)
	if member != "":
		_add(out, "Sect", "%s: %d contribution." % [member.substr(0, 1).to_upper() + member.substr(1), int(c.sect.get("contribution", 0))], "normal")
	var duty := Sects.monthly_duty(c, data)
	if duty > 0:
		var days_left := Calendar.DAYS_PER_MONTH - c.age_days % Calendar.DAYS_PER_MONTH
		_add(out, "Sect", "Monthly duty: %d / %d contribution, %d %s left this month." % [Sects.duty_progress(c), duty, days_left, "day" if days_left == 1 else "days"], "warning" if Sects.duty_reminder(c, data) != "" and days_left <= 7 else "normal")
	var call_left := SectFactions.call_days_left(flags, String(c.sect.get("id", "")), today)
	if call_left >= 0:
		_add(out, "Sect", "The sect's call: %d days left" % call_left, "warning" if call_left <= 7 else "normal")
	for id in Sects.available_missions(c, data, flags):
		var name := String(data.sect_missions[id].get("name", id))
		var reason := Sects.check_mission(c, data, id, flags)
		if reason == "":
			var danger := Sects.mission_danger_text(c, data, id)
			var tail := "%d days" % int(data.sect_missions[id].get("days", 1))
			if danger != "":
				tail += ", danger: %s" % danger
			_add(out, "Sect", "Ready: %s (%s)" % [name, tail], "normal")
		elif Sects.mission_cooldown_left(c, id) > 0 and reason.begins_with("This mission is not offered again"):
			_add(out, "Sect", "%s: again in %d days" % [name, Sects.mission_cooldown_left(c, id)], "dim")


## Journal line (RENOWN-006): your renown in the current region and how far the next title is.
static func _renown_entry(out: Array[Dictionary], c: CharacterData, data: GameData, region_id: String) -> void:
	var tiers: Array = data.renown.get("tiers", [])
	if tiers.is_empty() or region_id == "":
		return
	var amount := Renown.value(c, region_id)
	var idx := Renown.tier_index(data, amount)
	var where := _region_name(data, region_id)
	if idx + 1 >= tiers.size():
		_add(out, "Milestones", "Renown in %s: %s, the highest name there is." % [where, Renown.title(c, data, region_id)], "dim")
		return
	var next: Dictionary = tiers[idx + 1]
	var current := Renown.title(c, data, region_id)
	var line := "Renown in %s: %d (%s). %d more for %s." % [where, amount, "unknown" if current == "" else current, int(next["min"]) - amount, String(next["title"])]
	var buy := float(next.get("buy_mult", 1.0))
	if buy < 1.0:
		line += " As %s, merchants there take %d percent off." % [String(next["title"]), roundi((1.0 - buy) * 100)]
	_add(out, "Milestones", line, "dim")


static func _milestone_entries(out: Array[Dictionary], c: CharacterData, data: GameData, flags: Dictionary = {}, clan: ClanData = null) -> void:
	if data.milestones.is_empty():
		return
	var earned := 0
	var pending: Array[Dictionary] = []
	for def: Dictionary in data.milestones:
		if c.milestones.has(String(def["id"])):
			earned += 1
		else:
			pending.append(def)
	_add(out, "Milestones", "Milestones: %d of %d" % [earned, data.milestones.size()], "normal")
	for def in pending.slice(0, 3):
		var count := Milestones.progress_text(c, data, flags, clan, String(def["id"]))
		_add(out, "Milestones", "%s%s: %s" % [String(def.get("name", def["id"])), "" if count == "" else " (%s)" % count, String(def.get("description", ""))], "dim")


## WU-559: "Mostly quiet" from 50%, "Sometimes quiet" from 20%, else "Rarely quiet".
static func quiet_word(percent: int) -> String:
	if percent >= 50:
		return "Mostly quiet"
	return "Sometimes quiet" if percent >= 20 else "Rarely quiet"


## GUIDE-263: a mortal or Qi Refining 1-3 player reads the outlook in plain words (see `outlook_plain`).
static func outlook_is_plain(c: CharacterData) -> bool:
	return c.realm_index == 0 or (c.realm_index == 1 and c.stage <= 3)


## GUIDE-263: the outlook for a newcomer: "Most trips: nothing happens (60 in 100). Otherwise: a fight (25 in 100) with
## Mist Wolf (Even); a fortune (10 in 100)." Likeliest first, at most two foes, categories under 5 in 100 dropped.
static func outlook_plain(outlook: Dictionary) -> String:
	var cats: Array[Dictionary] = []
	var evade := false
	for entry: Array in [["other", "nothing happens"], ["fight", "a fight"], ["choice", "a crossroads"], ["fortune", "a fortune"], ["misfortune", "a mishap"]]:
		var pct := roundi(float(outlook.get(entry[0], 0.0)) * 100)
		if pct < 5:
			continue
		var text := "%s (%d in 100)" % [entry[1], pct]
		if entry[0] == "fight":
			var foes := PackedStringArray()
			for foe: Dictionary in (outlook.get("foes", []) as Array).slice(0, 2):
				foes.append("%s (%s)" % [foe["name"], foe["danger"]])
				if foe["danger"] == "Deadly" and bool(foe.get("lethal", false)):
					evade = true
			if not foes.is_empty():
				text += " with " + ", ".join(foes)
		cats.append({"pct": pct, "text": text})
	if cats.is_empty():
		return ""
	cats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["pct"] > b["pct"])
	var line := "Most trips: %s." % cats[0]["text"]
	if cats.size() > 1:
		var rest := PackedStringArray()
		for i in range(1, cats.size()):
			rest.append(cats[i]["text"])
		line += " Otherwise: %s." % "; ".join(rest)
	if evade:
		line += " You would sense the deadliest foe and slip away."
	return line


## One line describing an Exploration.outlook(): "Mostly quiet 60%. Fights 25%: Mist Wolf (Even). Fortunes 10%."
static func outlook_text(outlook: Dictionary) -> String:
	var parts := PackedStringArray()
	var quiet := roundi(float(outlook.get("other", 0.0)) * 100)
	if quiet > 0:
		parts.append("%s %d%%." % [quiet_word(quiet), quiet])
	var fight := roundi(float(outlook.get("fight", 0.0)) * 100)
	if fight > 0:
		var foes := PackedStringArray()
		var evade := false
		for foe: Dictionary in outlook.get("foes", []):
			var why := String(foe.get("reason", ""))
			foes.append("%s (%s)" % [foe["name"], foe["danger"]] + (" (%s)" % why if foe["danger"] == "Deadly" and why != "" else ""))
			if foe["danger"] == "Deadly" and bool(foe.get("lethal", false)):
				evade = true
		var line := "Fights %d%%" % fight
		if not foes.is_empty():
			line += ": " + ", ".join(foes)
		if evade:
			line += " - you would sense the deadliest and slip away"
		parts.append(line + ".")
	for entry: Array in [["choice", "Crossroads"], ["fortune", "Fortunes"], ["misfortune", "Mishaps"]]:
		var pct := roundi(float(outlook.get(entry[0], 0.0)) * 100)
		if pct > 0:
			parts.append("%s %d%%." % [entry[1], pct])
	return " ".join(parts)


## One line for a meditation menu entry: expected qi, the stage reached, or the bottleneck.
static func meditation_preview(c: CharacterData, data: GameData, days: int, density: float) -> String:
	if SpiritualRoots.cultivation_multiplier(c.spiritual_roots, data) <= 0.0:
		return "Without a spiritual root, qi slips through you."
	var p := Cultivation.preview(c, data, days, density)
	if int(p["days"]) <= 0:
		return "You are at a bottleneck: meditation will not help. Attempt a breakthrough."
	if bool(p["stops_at_bottleneck"]) and int(p["days"]) < days:
		return "Your qi reaches the bottleneck after %s; then attempt a breakthrough." % Calendar.format_duration(int(p["days"]))
	var text := "About +%s qi (x%s qi here)" % [_commas(int(p["qi_gain"])), String.num(density, 1)]
	if int(p["stages_gained"]) > 0:
		text += "; you would reach %s" % p["realm_label"]
	return text + "."


static func _commas(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## GUIDE-015: rumor texts of undiscovered regions that can be reached now (the
## current region, or one with a travel route that passes check_travel), the
## current region first, then data order.
static func discovery_rumors(c: CharacterData, data: GameData, flags: Dictionary, region_id: String) -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array = data.regions.keys()
	ids.sort_custom(func(a, b): return a == region_id and b != region_id)
	for id in ids:
		var region: Dictionary = data.regions[id]
		if not region.has("discovery_rumor") or flags.get("discovered_" + String(id), false):
			continue
		if id != region_id and not Exploration.check_travel(c, data, region_id, id).get("ok", false):
			continue
		out.append(String(region["discovery_rumor"]))
	return out


## Safety line for a Creation Artifact that is nearly empty ("" when it is not).
static func artifact_lives_hint(c: CharacterData, data: GameData) -> String:
	if c.artifact_lives < 0 or c.artifact_lives > LOW_ARTIFACT_LIVES:
		return ""
	var cost: int = CreationArtifact.recharge_cost(c, data)
	var text: String
	if c.artifact_lives == 0:
		text = "Your Creation Artifact is empty: your next death is final. Recharge it for %d spirit stones." % cost
	else:
		text = "Your Creation Artifact holds %d %s. Recharge it for %d spirit stones before you take risks." % [c.artifact_lives, "life" if c.artifact_lives == 1 else "lives", cost]
	var held: int = c.item_count("spirit_stone")
	if held < cost:
		text += " You hold %d." % held
	return text


## GUIDE-211: what a picked find is good for, one sentence tail: "Used in Fish Stew (cook at the Village Workshop); sells for about 2."
## Home meals first (with the nearest workshop, `region_id` first), then profession recipes; at most two uses.
## GUIDE-219: taught dishes show only once `c` knows them (c == null hides them all).
## Items with no use give only the sell note; items that cannot be sold give "".
static func find_note(data: GameData, item_id: String, region_id: String, c: CharacterData = null) -> String:
	var uses: PackedStringArray = []
	var workshop := _workshop_name(data, region_id)
	for meal: Dictionary in data.home_meals:
		if meal.get("ingredients", {}).has(item_id) and uses.size() < 2:
			if bool(meal.get("taught", false)) and (c == null or not Cooking.is_known(c, data, String(meal["id"]))):
				continue  # GUIDE-219: never promise a dish the player was not taught
			uses.append("%s (cook at %s)" % [String(meal.get("name", meal["id"])), workshop] if workshop != "" else String(meal.get("name", meal["id"])))
	for recipe_name in Items.recipes_using(data, item_id):
		if uses.size() < 2 and not uses.has(recipe_name):
			uses.append(recipe_name)
	var parts: PackedStringArray = []
	if not uses.is_empty():
		parts.append("Used in " + ", ".join(uses))
	var price := Items.sell_price(data, item_id)
	if price > 0:
		parts.append("sells for about %d" % price)
	return "; ".join(parts)


static func _workshop_name(data: GameData, region_id: String) -> String:
	var found := ""
	for rid: String in [region_id] + data.regions.keys():
		for place: Dictionary in data.regions.get(rid, {}).get("places", []):
			if String(place.get("type", "")) == "workshop":
				return String(place.get("display_name", "the workshop"))
	return found


## WU-644: days away from Qingshi before the arrival banner lists what waits there.
const HOME_AWAY_MIN_DAYS := 30
const HOME_LINES_MAX := 3


## WU-644: up to three short lines of what waits in Qingshi after `away_days` away (friends with news, open
## season tasks, ripe field plots). Empty after a short trip or when nothing waits.
static func home_waiting_lines(c: CharacterData, data: GameData, people: Dictionary, today: int, away_days: int) -> PackedStringArray:
	if c == null or away_days < HOME_AWAY_MIN_DAYS:
		return PackedStringArray()
	return home_waiting(c, data, people, today)


## WU-678: the arrival lines for Qingshi: an open season task leads them (whatever the absence), then what waits
## after a long one. `lines` are the WU-644 lines; the result holds at most HOME_LINES_MAX.
static func home_arrival_lines(c: CharacterData, data: GameData, today: int, lines: PackedStringArray) -> PackedStringArray:
	var out := lines.duplicate()
	var task := tag_season_line(season_task_hint(c, data, SeasonTasks.REGION, today), c, data, today)
	if task != "":
		for i in range(out.size() - 1, -1, -1):  # WU-681: the task line already carries the count
			if out[i].begins_with("Season tasks "):
				out.remove_at(i)
		out.insert(0, task)
	while out.size() > HOME_LINES_MAX:
		out.remove_at(out.size() - 1)
	return out


## WU-645: what waits in Qingshi right now, whatever the absence (shared by the arrival banner and the world map).
static func home_waiting(c: CharacterData, data: GameData, people: Dictionary, today: int) -> PackedStringArray:
	var out := PackedStringArray()
	if c == null:
		return out
	var news: Array[Dictionary] = []
	for row: Dictionary in FolkNews.journal_rows(c, data, people, today):
		if String(row["region"]) == SeasonTasks.REGION and FolkNews.can_congratulate(c, data, String(row["npc_id"]), today):
			news.append(row)
	if not news.is_empty():
		out.append("%s has news (%d days left to congratulate)" % [news[0]["name"], int(news[0]["days_left"])] if news.size() == 1
			else "%d friends have news to congratulate" % news.size())
	var open := 0
	var total := 0
	for t: Dictionary in SeasonTasks.list(c, data, today):
		total += 1
		if not bool(t["done"]):
			open += 1
	if open > 0:
		var left := Calendar.days_left_in_season(today)
		out.append("Season tasks %d/%d done (%d %s left)" % [total - open, total, left, "day" if left == 1 else "days"])
	var ripe := 0
	for key: String in c.field_plots:
		if not key.begins_with(SeasonTasks.REGION + ":"):
			continue
		for crop: Dictionary in c.field_plots[key].get("crops", []):
			if int(crop.get("days_left", 1)) <= 0:
				ripe += 1
	if ripe > 0:
		out.append("%d %s ripe in your field" % [ripe, "crop" if ripe == 1 else "crops"])
	while out.size() > HOME_LINES_MAX:
		out.remove_at(out.size() - 1)
	return out



## WU-645: short badge text for Qingshi on the world map: "n tasks" for open season tasks, "news" when a friend has
## news, "" when nothing waits or when the player is already there.
static func home_badge(c: CharacterData, data: GameData, people: Dictionary, today: int, current_region: String) -> String:
	if c == null or current_region == SeasonTasks.REGION:
		return ""
	var open := 0
	for t: Dictionary in SeasonTasks.list(c, data, today):
		if not bool(t["done"]):
			open += 1
	var news := false
	for row: Dictionary in FolkNews.journal_rows(c, data, people, today):
		if String(row["region"]) == SeasonTasks.REGION and FolkNews.can_congratulate(c, data, String(row["npc_id"]), today):
			news = true
	var parts := PackedStringArray()
	if open > 0:
		parts.append("%d %s" % [open, "task" if open == 1 else "tasks"])
	if news:
		parts.append("news")
	return " · ".join(parts)


## SIM-048: the HUD's "Goal: ..." line (hud.gd goal_text delegates here so the sim can read the same text).
static func goal_line(c: CharacterData, data: GameData, flags: Dictionary, clan: ClanData, density: float, region_id: String = "", today: int = -1, people: Dictionary = {}, favor: Dictionary = {}) -> String:
	var text := hud_goal_text(c, data, flags, region_id, today, clan, density, people, favor)
	if text == "":
		return ""
	var note := ""
	if not (first_goals_done(c, data, flags) or c.realm_index >= 2):
		note = goal_trip_note(c, data, text, region_id)
	return "Goal: " + text + note


## SIM-048: "Hunting: <foe> in <region> (N days left)" for the active bounty ("" when none); hud.gd hunt_line delegates here.
static func hunt_status_line(c: CharacterData, data: GameData, today: int) -> String:
	var b := Bounties.active(c, data, today)
	if b.is_empty():
		return ""
	var left := int(b["until_day"]) - today
	var enemy: String = data.enemies.get(String(b["enemy"]), {}).get("name", String(b["enemy"]))
	return "Hunting: %s in %s (%d day%s left)" % [enemy, Exploration.region_name(data, String(b["region"])), left, "" if left == 1 else "s"]


## GFX-299: `text` cut at a word boundary to at most `limit` characters (including the "…"), never mid-word and never
## ending on a dangling "for/the/to/of..." ("Land an Ice Perch for the winter feast." -> "Land an Ice Perch…"). Unchanged when it fits.
static func cut_at_word(text: String, limit: int) -> String:
	if text.length() <= limit:
		return text
	var words := Array(text.substr(0, limit - 1).split(" ", false))
	if text[limit - 1] != " " and words.size() > 1:
		words.remove_at(words.size() - 1)  # the last word was cut open
	var danglers := ["a", "an", "the", "to", "of", "for", "from", "at", "in", "on", "and", "or", "with", "by"]
	while words.size() > 1 and String(words[-1]).to_lower().rstrip(",;:.-") in danglers:
		words.remove_at(words.size() - 1)
	return " ".join(words).rstrip(",;:.-") + "…"


## GUIDE-352: " (3d)" after the region of a far season task's place ("... in Misty Forest." -> "... in Misty Forest (3d)."); other text unchanged.
static func with_road_days(text: String, task: Dictionary) -> String:
	var days := int(task.get("days", -1))
	var where := String(task.get("where", ""))
	if days < 1 or not where.contains(" in "):
		return text
	var region := where.substr(where.rfind(" in ") + 4)
	if not text.trim_suffix(".").ends_with(region):
		return text
	return "%s (%dd)%s" % [text.trim_suffix("."), days, "." if text.ends_with(".") else ""]


## SIM-048: the season line the HUD shows near the village: "One more for <season>: ..." or "<Season> tasks n/N: ..." ("" otherwise).
static func season_status_line(data: GameData, region_id: String, tasks: Array, season_name: String) -> String:
	if not (region_id == SeasonTasks.REGION or Exploration.is_nearby(data, region_id, SeasonTasks.REGION)):
		return ""
	var left: Array = tasks.filter(func(t: Dictionary) -> bool: return not bool(t["done"]))
	if tasks.is_empty() or left.is_empty():
		return ""
	# GUIDE-336: a task whose place is in this very region says so.
	if region_id != SeasonTasks.REGION:
		for t: Dictionary in left:
			if String(t.get("region", "")) == region_id:
				var here_name := String(data.regions.get(region_id, {}).get("name", ""))
				var here_text := season_task_short(String(t["text"]), String(t.get("where", "")), here_name)
				return "%s task here: %s." % [season_name.substr(0, 1).to_upper() + season_name.substr(1), here_text]
	if left.size() == 1:
		var text := with_road_days(SeasonTasks.with_where(String(left[0]["text"]), String(left[0].get("where", ""))), left[0])
		return "One more for %s: %s" % [season_name, text]
	var done := tasks.size() - left.size()
	var head := "%s tasks %d/%d: " % [season_name.substr(0, 1).to_upper() + season_name.substr(1), done, tasks.size()]
	var short := cut_at_word(String(left[0]["text"]), 28)
	# GUIDE-338: name the place when the task has one; the place survives before the item does.
	var where := String(left[0].get("where", ""))
	if where != "" and not where.begins_with("("):
		var place := with_road_days(where.trim_prefix("at the ").trim_prefix("at "), left[0])
		# SIM-118: a place that carries its own preposition ("by the village paths") reads "Gather petals by the village paths", not "at by".
		var prep := "" if place.begins_with("by ") or place.begins_with("on ") or place.begins_with("in ") or place.begins_with("near ") else "at "
		var full := "%s%s %s%s" % [head, String(left[0]["text"]).trim_suffix("."), prep, place]
		if full.length() <= 84:  # GUIDE-352: was 70; the road days need the room
			return full
		var item := cut_at_word(String(left[0]["text"]).trim_suffix("."), maxi(10, 84 - head.length() - place.length() - 4))
		return "%s%s %s%s" % [head, item, prep, place]
	return head + short


## SIM-048: what the HUD's Next steps card shows with `hint_count` lines (default 2): the goal, the hunt, the season line, then the
## first hints without goal echoes. Mirrors hud.gd `_refresh`; the hints-policy sim acts only on these lines.
static func visible_next_steps(c: CharacterData, data: GameData, clan: ClanData, density: float, people: Dictionary, flags: Dictionary, region_id: String, today: int, favor: Dictionary, season_tasks: Array, hint_count: int = 2, events: Array = []) -> PackedStringArray:
	var out := PackedStringArray()
	if hint_count <= 0:
		return out
	var goal := goal_line(c, data, flags, clan, density, region_id, today, people, favor)
	if goal != "":
		out.append(goal)
	var hunt := hunt_status_line(c, data, today)
	if hunt != "":
		out.append(hunt)
	var season := season_status_line(data, region_id, season_tasks, SeasonTasks.season_name(today))
	var hints := hints(c, data, density, hint_count + 2, people, flags, region_id, today, favor, true, events)
	var shown: PackedStringArray = drop_goal_echoes(goal, hints, data).slice(0, hint_count)
	var one := one_season_line(season, shown)
	if String(one["season"]) != "":
		out.append(String(one["season"]))
	out.append_array(one["hints"] as PackedStringArray)
	return out


## GUIDE-338 ([REVIEW]: shared by the HUD and visible_next_steps): at most one season line on the card. The soft
## "<Season> tasks n/m" status line yields to a visible season hint ("Season task..." / "Season (Qingshi)..."), and a
## "<Season> task here: ..." line drops those hints instead (GUIDE-336). Returns {"season": String, "hints": PackedStringArray}.
static func one_season_line(season: String, shown: PackedStringArray) -> Dictionary:
	var is_season := func(h: String) -> bool: return h.begins_with("Season task") or h.begins_with("Season (") or h.begins_with("Season: ")
	if season.contains(" task here: "):
		var kept := PackedStringArray()
		for h in shown:
			if not is_season.call(h):
				kept.append(h)
		return {"season": season, "hints": kept}
	if season != "" and " tasks " in season:
		for h in shown:
			if is_season.call(h):
				return {"season": "", "hints": shown}
	return {"season": season, "hints": shown}
