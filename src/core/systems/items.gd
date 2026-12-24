class_name Items
extends RefCounted
## Buying, selling and using items. Item definitions live in data/items.json.

## Merchants buy items back at this fraction of their price (see sell_price).
const SELL_RATE := 0.5


## Human-readable summary of an effects dictionary (see Effects for the keys).
## Never prints raw ids.
## `c` (optional): shows qi as it lands in the character's realm (SIM-176 fixed_qi_scale).
static func describe_effects(effects: Dictionary, data: GameData, c: CharacterData = null) -> PackedStringArray:
	var lines: PackedStringArray = []
	if effects.has("qi"):
		lines.append("+%s qi" % Text.qi_amount(Cultivation.fixed_qi(c, data, float(effects["qi"])) if c != null else float(effects["qi"])))
	if effects.has("breakthrough_bonus"):
		lines.append("+%d%% to your next breakthrough" % int(float(effects["breakthrough_bonus"]) * 100))
	if effects.has("burn_lifespan"):
		lines.append("WARNING: burns %d years of your lifespan!" % int(effects["burn_lifespan"]))
	if effects.has("extend_lifespan"):
		lines.append("+%d years of lifespan" % int(effects["extend_lifespan"]))
	if effects.has("alignment"):
		lines.append("Alignment %+d" % int(effects["alignment"]))
	for sect_id in effects.get("reputation", {}):
		var sect: SectDef = data.sects.get(String(sect_id))
		lines.append("%+d standing with %s" % [int(effects["reputation"][sect_id]), sect.name if sect != null else "a sect"])
	for item_id in effects.get("items", {}):
		lines.append("%+d %s" % [int(effects["items"][item_id]), String(data.items.get(item_id, {}).get("name", "item"))])
	if effects.has("learn_technique"):
		var tech: TechniqueDef = data.techniques.get(String(effects["learn_technique"]))
		lines.append("Teaches the technique: %s" % (tech.name if tech != null else "a technique"))
	if effects.has("learn_recipe"):
		var recipe: Dictionary = data.recipes.get(String(effects["learn_recipe"]), {})
		lines.append("Teaches the recipe: %s" % String(recipe.get("name", "a recipe")))
	if effects.has("heal_injury"):
		var injury_id := String(effects["heal_injury"])
		lines.append("Heals every injury" if injury_id == "all" else "Heals: %s" % Injuries.injury_name(data, injury_id))
	if effects.has("shorten_injury"):
		lines.append("Eases injuries by %d days" % int(effects["shorten_injury"]))
	if effects.has("dao_insight"):
		lines.append("A glimpse of the %s" % String(Dao.def_of(data, String(effects["dao_insight"])).get("name", "Dao")))
	var attributes: Dictionary = effects.get("attributes", {})
	for attr_id in attributes:
		var attr_name := String(attr_id).capitalize()
		for a: Dictionary in data.attributes:
			if a.get("id", "") == attr_id:
				attr_name = String(a.get("name", attr_name))
		lines.append("%+d %s" % [int(attributes[attr_id]), attr_name])
	if effects.has("buff"):
		var buff: Dictionary = effects["buff"]
		var mults: Dictionary = buff.get("mults", {})
		var parts: PackedStringArray = []
		for stat in mults:
			parts.append("%+d%% %s" % [roundi(float(mults[stat]) * 100.0), String(stat).replace("_", " ")])
		var days := int(buff.get("days", 0))
		lines.append("%s for %d %s" % [", ".join(parts) if not parts.is_empty() else "A blessing", days, "day" if days == 1 else "days"])
	if effects.has("bloodline"):
		lines.append("Awakens the %s in your blood" % Bloodlines.bloodline_name(data, String(effects["bloodline"])))
	return lines


## What using `item_id` costs that cannot be undone ("" = nothing worth a
## confirmation): burned lifespan or a darkened heart (WU-032).
## WU-720: "Cures your Damaged Meridians (12 days left)" when `item_id` heals an injury `c` has, else "". An "all" cure names
## the longest injury. Read from the item's heal_injury effect, no ids hard-coded.
static func cure_tag(c: CharacterData, data: GameData, item_id: String) -> String:
	var cure := String(data.items.get(item_id, {}).get("effects", {}).get("heal_injury", ""))
	if cure == "" or c.injuries.is_empty():
		return ""
	var target := cure
	if cure == "all":
		target = ""
		for id in c.injuries:
			if target == "" or int(c.injuries[id]) > int(c.injuries[target]):
				target = String(id)
	if not c.injuries.has(target):
		return ""
	return "Cures your %s (%s left)" % [Injuries.injury_name(data, target), Calendar.format_duration(int(c.injuries[target]))]


static func use_warning(data: GameData, item_id: String) -> String:
	var effects: Dictionary = data.items.get(item_id, {}).get("effects", {})
	var parts: PackedStringArray = []
	var burned := int(effects.get("burn_lifespan", 0))
	if burned > 0:
		parts.append("Burn %d %s of your life" % [burned, "year" if burned == 1 else "years"])
	var shift := int(effects.get("alignment", 0))
	if shift < 0:
		parts.append("stain your heart (alignment %d)" % shift)
	return ", ".join(parts)


## Buys at a merchant affiliated with sect `faction` ("" = none), whose
## prices follow the buyer's reputation (Reputation.buy_price).
## Returns {ok, reason, stones}.
## SIM-299: puts a weapon/armour you were handed or bought on, but only into an empty slot and only
## when equipping commits you to nothing (no life drain, no blood binding). Never swaps. Returns the slot filled, or "".
static func equip_if_empty(c: CharacterData, data: GameData, item_id: String) -> String:
	if not Equipment.is_equipment(data, item_id):
		return ""
	var slot := Equipment.slot_of(data, item_id)
	if slot == "" or String(c.equipment.get(slot, "")) != "":
		return ""
	if Equipment.check_equip(c, data, item_id) != "" or Equipment.equip_warning(c, data, item_id) != "":
		return ""
	Equipment.equip(c, data, item_id)
	return slot


static func buy(c: CharacterData, data: GameData, item_id: String, quantity: int = 1, faction: String = "", market_mult: float = 1.0, season: String = "") -> Dictionary:
	var item: Dictionary = data.items.get(item_id, {})
	var price := Reputation.buy_price(c, data, item_id, faction, market_mult, season) * quantity
	if item.is_empty() or price <= 0:
		return {"ok": false, "reason": "That is not for sale."}
	if c.item_count("spirit_stone") < price:
		return {"ok": false, "reason": "You need %d spirit stones." % price}
	c.add_item("spirit_stone", -price)
	c.add_item(item_id, quantity)
	return {"ok": true, "reason": "", "stones": price}


## Whether a merchant stocking `stock_tags` (empty = untagged goods) up to
## `max_price` (0 = no limit) sells `item`. Items with a restricted tag
## (items.json "restricted_tags", e.g. demonic artifacts) are only sold by
## merchants that list that tag in their stock_tags.
static func merchant_sells(data: GameData, item: Dictionary, stock_tags: Array, max_price: int = 0, today: int = -1) -> bool:
	var price := int(item.get("price", 0))
	if price <= 0 or (max_price > 0 and price > max_price):
		return false
	# SHOP-003: festival goods reach an untagged merchant only in their season (`today` < 0 = no check).
	if today >= 0 and (stock_tags.is_empty() or stock_tags.has("untagged")) and not festival_in_season(data, item, today):
		return false
	var tags: Array = item.get("tags", [])
	for tag in tags:
		if data.restricted_item_tags.has(tag) and not stock_tags.has(tag):
			return false
	if stock_tags.is_empty():
		return tags.is_empty()
	if stock_tags.has("untagged") and tags.is_empty():
		return true  # MARKET-010: reserved tag, also sells untagged items
	if stock_tags.has(item.get("id", "")):
		return true  # MARKET-002: stock_tags may also name single item ids
	for tag in tags:
		if stock_tags.has(tag):
			return true
	return false


## Why a merchant that only deals with alignments in [min_alignment, max_alignment]
## refuses `c`, or "" if they will trade.
static func check_merchant(c: CharacterData, min_alignment: int, max_alignment: int) -> String:
	if c.alignment > max_alignment:
		return "The merchant eyes your righteous aura and claims to have nothing for sale."
	if c.alignment < min_alignment:
		return "The merchant will not trade with someone of your evil reputation."
	return ""


## Inventory tab an item belongs to, one of CATEGORIES (minus "All").
static func category(item: Dictionary) -> String:
	var tags: Array = item.get("tags", [])
	var effects: Dictionary = item.get("effects", {})
	if item.has("equip"):
		return "Equipment"
	if tags.has("talisman") or item.has("combat"):
		return "Talismans"
	if tags.has("herb") or tags.has("ore"):
		return "Herbs & Ores"
	if effects.has("learn_recipe") or effects.has("learn_technique"):
		return "Manuals & Scrolls"
	if bool(item.get("usable", false)):
		return "Pills"
	return "Other"


const CATEGORIES: Array[String] = ["All", "Pills", "Herbs & Ores", "Equipment", "Talismans", "Manuals & Scrolls", "Other"]


static func has_tag(data: GameData, item_id: String, tags: Array) -> bool:
	for tag in data.items.get(item_id, {}).get("tags", []):
		if tags.has(tag):
			return true
	return false


## Where `item_id` can be had, as "Sold at <merchant> (<region>)" /
## "Gathered at <place> (<region>)" lines, then one line per other kind of
## source ("Crafted", "Dropped by creatures", ...); "Found exploring" when
## nothing known gives it.
static func sources(data: GameData, item_id: String) -> Array[String]:
	var lines := _scan_sources(data, item_id)
	if lines.is_empty():
		lines.append("Found exploring")
	return lines


## GUIDE-239: ids of the enemies whose rewards give `item_id` (data order).
static func dropped_by(data: GameData, item_id: String) -> Array[String]:
	var out: Array[String] = []
	for enemy_id: String in data.enemies:
		if _gives(data.enemies[enemy_id], item_id):
			out.append(enemy_id)
	return out


## True when something in the data really gives `item_id` (ITEM-002): a
## merchant, gather table, recipe, enemy drop, encounter or choice, mission,
## inheritance, secret realm, sect shop or stipend, auction lot, deed, world
## event or dialogue reward.
static func has_known_source(data: GameData, item_id: String) -> bool:
	return not _scan_sources(data, item_id).is_empty()


static func _scan_sources(data: GameData, item_id: String) -> Array[String]:
	if data.source_cache.has(item_id):
		var cached: Array[String] = []
		cached.assign(data.source_cache[item_id])
		return cached
	if data.source_cache.is_empty():
		data.gives_index.clear()  # PERF-045: an emptied sources cache (injected content in tests) drops the index too
	var lines := _compute_sources(data, item_id)
	data.source_cache[item_id] = lines.duplicate()
	return lines


static func _compute_sources(data: GameData, item_id: String) -> Array[String]:
	var lines: Array[String] = []
	var item: Dictionary = data.items.get(item_id, {})
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			var kind: String = place.get("type", "")
			var where := "%s (%s)" % [place.get("display_name", kind), region.get("name", region["id"])]
			if place.has("open_days"):
				where = "%s (%s), %s" % [place.get("display_name", kind), Places.days_phrase(place), region.get("name", region["id"])]
			if kind == "merchant" and merchant_sells(data, item, place.get("stock_tags", []), int(place.get("max_price", 0))):
				lines.append("Sold at " + where)
			elif kind == "fishing":
				for entry: Dictionary in place.get("catch_table", []):
					if entry.get("item", "") == item_id:
						lines.append("Caught at " + where)
						break
			elif kind == "gather":
				var found := false
				var year_round := false
				var seasons: Array = []
				for entry: Dictionary in place.get("gather_table", []):
					if entry.get("item", "") != item_id:
						continue
					found = true
					if entry.has("seasons"):
						for season: String in entry["seasons"]:
							if not seasons.has(season):
								seasons.append(season)
					else:
						year_round = true
				if found:
					lines.append("Gathered at %s%s" % [where, "" if year_round else " (%s)" % ", ".join(seasons)])
	if not _recipe_makers(data, item_id).is_empty():
		lines.append("Crafted")
	# PERF-045: which items each reward source gives is indexed once per GameData (same answer as `_gives` per item).
	var index := _gives_index(data)
	var other := ["Dropped by creatures", "Reward from encounters", "Reward from sect missions", "Reward from inheritances",
		"Found in secret realms", "Offered at auction", "Reward for deeds", "Reward from world events", "Reward from conversations",
		"Given as a gratitude gift"]
	for label: String in other:
		if (index[label] as Dictionary).has(item_id):
			lines.append(label)
	for event: Dictionary in data.world_events.values():
		if (event.get("shop_items", []) as Array).has(item_id):
			lines.append("Festival stall: " + String(event.get("name", event["id"])))
	for sect: SectDef in data.sects.values():
		if (index["sect:" + sect.id] as Dictionary).has(item_id):
			lines.append("Sect reward (%s)" % sect.name)
	return lines


## PERF-045: label -> {item id: true} for every reward source `_compute_sources` reports ("sect:<id>" for a sect's shop and
## ranks), built once and held on the GameData (a reload makes a new instance).
static func _gives_index(data: GameData) -> Dictionary:
	if not data.gives_index.is_empty():
		return data.gives_index
	var index: Dictionary = {}
	var sources := {
		"Dropped by creatures": data.enemies, "Reward from encounters": data.encounters, "Reward from sect missions": data.sect_missions,
		"Reward from inheritances": data.inheritances, "Found in secret realms": data.secret_realms, "Offered at auction": data.auction_houses,
		"Reward for deeds": data.deeds, "Reward from world events": data.world_events, "Reward from conversations": data.dialogues,
		"Given as a gratitude gift": data.karma,
	}
	for label: String in sources:
		var given: Dictionary = {}
		_collect_gives(sources[label], given)
		index[label] = given
	for sect: SectDef in data.sects.values():
		var given: Dictionary = {}
		_collect_gives(sect.shop, given)
		_collect_gives(sect.ranks, given)
		index["sect:" + sect.id] = given
	data.gives_index = index
	return index


## PERF-045: every item id `_gives` would report true for inside `node` (same keys, same skipped branches).
static func _collect_gives(node: Variant, out: Dictionary) -> void:
	if node is Dictionary:
		var dict: Dictionary = node
		for key: Variant in dict:
			var value: Variant = dict[key]
			match String(key):
				"requires", "if", "has_items", "ingredients", "cost", "consume":
					continue
				"items", "herbs":
					if value is Dictionary:
						for id: Variant in value:
							var amount: Variant = (value as Dictionary)[id]
							if (amount is int or amount is float) and int(amount) > 0:
								out[String(id)] = true
				"manuals":
					if value is Array:
						for id: Variant in value:
							out[id] = true
				"item", "item_id":
					if value is String:
						out[value] = true
			_collect_gives(value, out)
	elif node is Array:
		for entry: Variant in node:
			_collect_gives(entry, out)


## Recipe ids whose output (or great_output) is `item_id`.
static func _recipe_makers(data: GameData, item_id: String) -> Array[String]:
	var out: Array[String] = []
	for recipe: Dictionary in data.recipes.values():
		if recipe.get("output", {}).get("item", "") == item_id or recipe.get("great_output", {}).get("item", "") == item_id:
			out.append(String(recipe["id"]))
	return out


## True when a reward-shaped value in `node` hands out `item_id`: an `items` /
## `herbs` map keyed by it, a `manuals` list, or an `item` / `item_id` field.
## Requirements and costs (`requires`, `if`, `ingredients`, ...) do not count.
static func _gives(node: Variant, item_id: String) -> bool:
	if node is Dictionary:
		var dict: Dictionary = node
		for key: Variant in dict:
			var value: Variant = dict[key]
			match String(key):
				"requires", "if", "has_items", "ingredients", "cost", "consume":
					continue
				"items", "herbs":
					if value is Dictionary and int((value as Dictionary).get(item_id, 0)) > 0:
						return true
				"manuals":
					if value is Array and (value as Array).has(item_id):
						return true
				"item", "item_id":
					if value is String and value == item_id:
						return true
			if _gives(value, item_id):
				return true
	elif node is Array:
		for entry: Variant in node:
			if _gives(entry, item_id):
				return true
	return false


## SHOP-003: "" or what is wrong with an item's `festival` (must name a world event with `festival: true`).
static func festival_problem(data: GameData, item: Dictionary) -> String:
	if not item.has("festival"):
		return ""
	var id := String(item["festival"])
	if not data.world_events.has(id) or not bool(data.world_events[id].get("festival", false)):
		return "Item '%s': festival '%s' is not a festival in world_events.json" % [item.get("id", "?"), id]
	return ""


## SHOP-005: true when the item `item_id` is not a festival good, or `day` is inside its window (day < 0 = no check).
static func in_season(data: GameData, item_id: String, day: int) -> bool:
	return day < 0 or festival_in_season(data, data.items.get(item_id, {}), day)


## SHOP-003: true when `item` has no `festival`, or `today` lies from 30 days before that festival's start (day 1 of
## each of its `months`) through its last day (start + max_days), in this, the previous or the next year.
static func festival_in_season(data: GameData, item: Dictionary, today: int) -> bool:
	var festival := String(item.get("festival", ""))
	if festival == "" or not data.world_events.has(festival):
		return true
	var def: Dictionary = data.world_events[festival]
	var year_start := today - (today % Calendar.DAYS_PER_YEAR)
	for month: Variant in def.get("months", []):
		for offset in [-1, 0, 1]:
			var start: int = year_start + offset * Calendar.DAYS_PER_YEAR + (int(month) - 1) * Calendar.DAYS_PER_MONTH
			if today >= start - Calendar.DAYS_PER_MONTH and today <= start + int(def.get("max_days", 1)):
				return true
	return false


## Item ids a merchant stocking `stock_tags` up to `max_price` sells
## (merchant_sells), cheapest first. `today` (total days, -1 = ignore) hides out-of-season festival goods.
static func shop_stock(data: GameData, max_price: int, stock_tags: Array, today: int = -1) -> Array:
	var ids: Array = []
	for item: Dictionary in data.items.values():
		if merchant_sells(data, item, stock_tags, max_price, today):
			ids.append(item["id"])
	ids.sort_custom(func(a, b): return _price_then_name(data, a, b))
	return ids


## WU-532: true when `item_id` is useful to `c` right now: a manual they can learn and do not know, a pill their realm
## accepts (`realm_block` and `Effects.check` clear), or gear that beats what they wear (no stat lower, one higher).
static func useful_now(c: CharacterData, data: GameData, item_id: String) -> bool:
	var item: Dictionary = data.items.get(item_id, {})
	if item.is_empty():
		return false
	var tech_id := manual_technique(data, item_id)
	if tech_id != "":
		return not Techniques.knows(c, tech_id) and realm_block(c, data, item_id) == ""
	if item.has("equip"):
		var slot := Equipment.slot_of(data, item_id)
		var worn := String(c.equipment.get(slot, ""))
		var worn_stats: Dictionary = {} if worn == "" else data.items[worn].get("equip", {}).get("stats", {})
		var higher := false
		for stat in ["attack", "defense", "max_hp", "speed"]:
			var val := int(item["equip"].get("stats", {}).get(stat, 0))
			var worn_val := int(worn_stats.get(stat, 0))
			if val < worn_val:
				return false
			if val > worn_val:
				higher = true
		return higher
	if category(item) == "Pills":
		return pill_useful_now(c, data, item)
	return false


## WU-533: a usable pill is "for you" only when it is a breakthrough aid this realm accepts, treats an injury the
## player has, or brings at least a tenth of the qi still needed for the current stage. Snacks and buffs never are.
static func pill_useful_now(c: CharacterData, data: GameData, item: Dictionary) -> bool:
	var effects: Dictionary = item.get("effects", {})
	if realm_block(c, data, String(item.get("id", ""))) != "" or Effects.check(c, data, effects) != "":
		return false
	if float(effects.get("breakthrough_bonus", 0.0)) > 0.0:
		return true
	if effects.has("heal_injury") or effects.has("shorten_injury"):
		return true  # Effects.check already refused these without a matching injury
	var need := maxf(Cultivation.qi_required(c, data) - c.qi, 0.0)
	var qi := Cultivation.fixed_qi(c, data, float(effects.get("qi", 0.0)))
	return qi >= 0.1 * need and qi > 0.0


## WU-532: the Buy tab's order: the `hinted` item first, then items useful now (see useful_now), then the rest in
## the given (today's) order. Stable within each group.
## SHOP-004: `remembered` (item ids, newest first) float to the top ahead of the rest, in that order.
static func shop_order(c: CharacterData, data: GameData, ids: Array, hinted: String, remembered: Array = [], prices: Dictionary = {}) -> Array:
	var first: Array = []
	var best_gear: Array = []  # SIM-193: the best affordable upgrade per slot leads
	var gear_upgrades: Array = []  # other upgrades, biggest gain first, after the other useful rows
	var best_ids: Array = Equipment.best_for_you(c, data, ids, c.item_count("spirit_stone"), prices).values()
	var useful: Array = []
	var rest: Array = []
	var pinned: Array = []
	for r: Variant in remembered:
		if ids.has(r) and String(r) != hinted and not pinned.has(r):
			pinned.append(r)
	for id: Variant in ids:
		if pinned.has(id):
			continue
		if hinted != "" and String(id) == hinted:
			first.append(id)
		elif best_ids.has(id):
			best_gear.append(id)
		elif useful_now(c, data, String(id)):
			if Equipment.is_equipment(data, String(id)):
				gear_upgrades.append(id)
			else:
				useful.append(id)
		else:
			rest.append(id)
	gear_upgrades.sort_custom(func(a: Variant, b: Variant) -> bool: return Equipment.gain_of(c, data, String(a)) > Equipment.gain_of(c, data, String(b)))
	return first + pinned + best_gear + useful + gear_upgrades + rest


## WU-533: at most `MAX_FOR_YOU` rows carry the "(for you)" tag: the first ones after the hinted item.
const MAX_FOR_YOU := 4
static func for_you_ids(c: CharacterData, data: GameData, ordered: Array, hinted: String, prices: Dictionary = {}) -> Array:
	var out: Array = []
	var best_ids: Array = Equipment.best_for_you(c, data, ordered, c.item_count("spirit_stone"), prices).values()
	for id: Variant in ordered:
		if out.size() >= MAX_FOR_YOU:
			break
		if Equipment.is_equipment(data, String(id)) and not best_ids.has(id):
			continue  # SIM-193: only the best upgrade per slot is "for you"
		if String(id) != hinted and useful_now(c, data, String(id)):
			out.append(id)
	return out


## True when a merchant with these tags would buy `item_id` back (tagged
## merchants only, and the item must have a sell price).
static func merchant_buys(data: GameData, item_id: String, stock_tags: Array, buy_tags: Array = []) -> bool:
	var tags: Array = stock_tags + buy_tags
	return not tags.is_empty() and (has_tag(data, item_id, tags) or buy_tags.has(item_id)) and sell_price(data, item_id) > 0


## Merchant places that buy `item_id`, sorted by region name:
## {region_id, region_name, place_name}.
static func buyers(data: GameData, item_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for region: Dictionary in data.regions.values():
		for place: Dictionary in region.get("places", []):
			if place.get("type", "") == "merchant" and merchant_buys(data, item_id, place.get("stock_tags", []), place.get("buy_tags", [])):
				out.append({"region_id": region["id"], "region_name": region.get("name", region["id"]), "place_name": place.get("display_name", "Merchant")})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["region_name"]).naturalnocasecmp_to(String(b["region_name"])) < 0)
	return out


## Names of the recipes that use `item_id` as an ingredient, sorted.
static func recipes_using(data: GameData, item_id: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for recipe: Dictionary in data.recipes.values():
		if recipe.get("ingredients", {}).has(item_id):
			out.append(String(recipe.get("name", recipe["id"])))
	out.sort()
	return out


## Item ids `c` holds that a merchant with `stock_tags` buys back. Only
## specialist (tagged) merchants buy, and only goods matching their tags
## (plus `buy_tags`, which a merchant buys without selling).
static func buyback_ids(c: CharacterData, data: GameData, stock_tags: Array, buy_tags: Array = []) -> Array:
	var ids: Array = []
	for item_id in c.inventory:
		if c.item_count(item_id) > 0 and merchant_buys(data, item_id, stock_tags, buy_tags):
			ids.append(item_id)
	ids.sort_custom(func(a, b): return _price_then_name(data, a, b))
	return ids


## Why the item cannot be used at this realm (items.json `min_realm`); "" when it can.
static func realm_block(c: CharacterData, data: GameData, item_id: String) -> String:
	var item: Dictionary = data.items.get(item_id, {})
	var min_index := data.realm_index_of(String(item.get("min_realm", "")))
	if min_index < 0 or c.realm_index >= min_index:
		return ""
	return "Only a cultivator of the %s realm can draw on the %s." % [data.realms[min_index].name, item.get("name", item_id)]


## True when using the item feeds cultivation: it gives qi and is not harmful
## (no burn_lifespan, no negative alignment). Sell-all keeps these.
static func feeds_cultivation(data: GameData, item_id: String) -> bool:
	var fx: Dictionary = data.items.get(item_id, {}).get("effects", {})
	var harmful := fx.has("burn_lifespan") or int(fx.get("alignment", 0)) < 0
	return float(fx.get("qi", 0.0)) > 0.0 and not harmful


## Ids `sell all loot` may sell: buyback_ids minus anything worn, manuals and
## scrolls, qi items that feed cultivation, readied combat talismans, breakthrough pills, items in `keep` (item id -> count, e.g. Sects.deliver_needs) and items whose use/equip carries a warning.
static func bulk_sell_ids(c: CharacterData, data: GameData, stock_tags: Array, buy_tags: Array = [], keep: Dictionary = {}) -> Array:
	var worn: Array = c.equipment.values()
	return buyback_ids(c, data, stock_tags, buy_tags).filter(func(id: String) -> bool:
		var item: Dictionary = data.items[id]
		if keep.has(id) or worn.has(id) or c.readied_talismans.has(id) or category(item) == "Manuals & Scrolls":
			return false
		if float(item.get("effects", {}).get("breakthrough_bonus", 0.0)) > 0.0:
			return false
		if feeds_cultivation(data, id):
			return false
		return use_warning(data, id) == "" and Equipment.equip_warning(c, data, id) == "")


## Spirit stones selling every full stack of `ids` would pay.
static func bulk_sell_total(c: CharacterData, data: GameData, ids: Array, season: String = "") -> int:
	var total := 0
	for id in ids:
		total += sell_price(data, id, season) * c.item_count(id)
	return total


static func _price_then_name(data: GameData, a: String, b: String) -> bool:
	var pa := int(data.items[a].get("price", 0))
	var pb := int(data.items[b].get("price", 0))
	if pa != pb:
		return pa < pb
	return String(data.items[a]["name"]).naturalnocasecmp_to(String(data.items[b]["name"])) < 0


## The seasons in which some gather place yields `item_id` (only entries that carry
## `seasons`); empty = not a seasonal item.
static func harvest_seasons(data: GameData, item_id: String) -> Array:
	var seasons: Array = []
	for source: Dictionary in Exploration.seasonal_sources(data, item_id):
		for s: String in source["seasons"]:
			if not seasons.has(s):
				seasons.append(s)
	return seasons


## MARKET-001: price factor for `item_id` in `season`: seasonal_prices.in_season_mult
## while it is harvested, out_of_season_mult otherwise; 1.0 for other items, an
## empty season or absent data.
static func seasonal_mult(data: GameData, item_id: String, season: String) -> float:
	if season == "" or data.seasonal_prices.is_empty():
		return 1.0
	var seasons := harvest_seasons(data, item_id)
	if seasons.is_empty():
		return 1.0
	return float(data.seasonal_prices["in_season_mult" if seasons.has(season.to_lower()) else "out_of_season_mult"])


## GUIDE-204: +1 when `item_id` is dearer in `season` (seasonal_mult > 1), -1 when cheaper, 0 otherwise or for no season.
## Selling pays more when buying costs more, so +1 is a good season to sell.
static func season_trend(data: GameData, item_id: String, season: String) -> int:
	return signi(roundi((seasonal_mult(data, item_id, season) - 1.0) * 1000.0))


## "In season: cheaper now" / "Out of season: dearer" for the inventory, or "".
static func seasonal_note(data: GameData, item_id: String, season: String) -> String:
	var mult := seasonal_mult(data, item_id, season)
	if mult < 1.0:
		return "In season: cheaper now"
	if mult > 1.0:
		return "Out of season: dearer"
	return ""


static func validate_seasonal_prices(block: Dictionary, errors: Array[String]) -> void:
	for key: String in block:
		var v: Variant = block[key]
		if not ["in_season_mult", "out_of_season_mult"].has(key) or not (v is float or v is int) or float(v) < 0.5 or float(v) > 2.0:
			errors.append("seasonal_prices '%s' must be in_season_mult or out_of_season_mult with a value in 0.5..2.0" % key)
	if not block.is_empty() and (not block.has("in_season_mult") or not block.has("out_of_season_mult")):
		errors.append("seasonal_prices needs both in_season_mult and out_of_season_mult")


## MARKET-011: a merchant takes this many units of one item in FLOOD_DAYS before the price drops.
const FLOOD_DAYS := 7
const FLOOD_STEP := 0.1
const FLOOD_FLOOR := 0.5


static func validate_merchants(block: Dictionary, errors: Array[String]) -> void:
	for key: String in block:
		var v: Variant = block[key]
		if key != "flood_after" or not (v is float or v is int) or float(v) != floorf(float(v)) or int(v) < 1 or int(v) > 50:
			errors.append("merchants '%s' must be flood_after, an int 1..50" % key)


static func flood_after(data: GameData) -> int:
	return int(data.merchants.get("flood_after", 5))


## MARKET-011: units still counted against a merchant on `today`: `entry` is {day, count}; one step recovers per
## day since the last sale and nothing counts after FLOOD_DAYS.
static func flood_count(entry: Variant, today: int) -> int:
	if not entry is Dictionary:
		return 0
	var age := today - int((entry as Dictionary).get("day", today))
	if age >= FLOOD_DAYS:
		return 0
	return maxi(0, int((entry as Dictionary).get("count", 0)) - maxi(0, age))


## MARKET-011: sell-price factor for the next unit when `count` units already count: 1.0 up to flood_after, then
## -10% per extra unit, never below 50%.
static func flood_mult(data: GameData, count: int) -> float:
	var extra := count + 1 - flood_after(data)
	return 1.0 if extra <= 0 else maxf(FLOOD_FLOOR, 1.0 - FLOOD_STEP * extra)


## MARKET-011: drops tally entries that no longer count on `today`.
static func flood_prune(tally: Dictionary, today: int) -> void:
	for key: String in tally.keys():
		if flood_count(tally[key], today) <= 0:
			tally.erase(key)


static func _seasonal_round(price: int, mult: float) -> int:
	if price <= 0 or mult == 1.0:
		return price
	return maxi(1, roundi(price * mult))


## Merchants buy items back at SELL_RATE of their price. Crafted goods (the
## output of any recipe) are also capped at their material cost per unit times
## recipes.json alchemy.crafted_sell_markup, so crafting cheap materials into
## pricey talismans or gear is a modest trade, not a money press.
static func sell_price(data: GameData, item_id: String, season: String = "") -> int:
	var price := _seasonal_round(int(int(data.items.get(item_id, {}).get("price", 0)) * SELL_RATE), seasonal_mult(data, item_id, season))
	var material := material_value(data, item_id)
	if price <= 0 or material < 0.0:
		return price
	var markup := float(data.alchemy.get("crafted_sell_markup", 1.3))
	return clampi(ceili(material * markup), 1, price)


## Spirit-stone value of the ingredients behind one unit of a crafted item
## (cheapest recipe that outputs it), or -1.0 if no
## recipe makes it. Ingredients use their shop price.
## Memoised per item on GameData (the recipe scan is costly for shop and
## commission lists); content is immutable after load.
static func material_value(data: GameData, item_id: String) -> float:
	if not data.material_value_cache.has(item_id):
		data.material_value_cache[item_id] = compute_material_value(data, item_id)
	return data.material_value_cache[item_id]


## Spirit stones spent by a recipe count 1 each in material value (their item price is 0).
const STONE_VALUE := 1


## Uncached scan behind material_value.
static func compute_material_value(data: GameData, item_id: String) -> float:
	var best := -1.0
	for recipe: Dictionary in data.recipes.values():
		# The normal output sets the yield; great_output only counts for an item
		# made solely by great successes (e.g. a higher-grade pill).
		var count := 0
		for key in ["great_output", "output"]:
			var output: Dictionary = recipe.get(key, {})
			if output.get("item", "") == item_id:
				count = int(output.get("count", 1))
		if count <= 0:
			continue
		var cost := 0
		var ingredients: Dictionary = recipe.get("ingredients", {})
		for ingredient in ingredients:
			var unit := STONE_VALUE if ingredient == "spirit_stone" else int(data.items.get(ingredient, {}).get("price", 0))
			cost += unit * int(ingredients[ingredient])
		var per_unit := float(cost) / count
		if best < 0.0 or per_unit < best:
			best = per_unit
	return best


## Returns {ok, reason, stones}.
## `mult` (MARKET-008, a stall's wanted item) scales the unit price.
static func sell(c: CharacterData, data: GameData, item_id: String, quantity: int = 1, season: String = "", mult: float = 1.0, omen_mult: float = 1.0) -> Dictionary:
	var price := roundi(sell_price(data, item_id, season) * mult * omen_mult) * quantity
	if price <= 0 or item_id == "spirit_stone":
		return {"ok": false, "reason": "No one will buy that.", "stones": 0}
	if c.item_count(item_id) < quantity:
		return {"ok": false, "reason": "You do not have enough.", "stones": 0}
	c.add_item(item_id, -quantity)
	c.add_item("spirit_stone", price)
	LifeStats.record_stones(c, price)
	if crafted_by_own_profession(c, data, item_id):
		LifeStats.add(c, "profession_stones", price)
	return {"ok": true, "reason": "", "stones": price}


## True if a recipe of a profession `c` practises outputs `item_id` (YEAR-009:
## only those sales count as craft income, not a looted sword or a resold pill
## sold by someone without the craft).
static func crafted_by_own_profession(c: CharacterData, data: GameData, item_id: String) -> bool:
	for recipe: Dictionary in data.recipes.values():
		if not c.professions.has(String(recipe.get("profession", ""))):
			continue
		for key in ["output", "great_output"]:
			if String(recipe.get(key, {}).get("item", "")) == item_id:
				return true
	return false


## Returns {ok, reason, notes}.
static func use(c: CharacterData, data: GameData, item_id: String, flags: Dictionary) -> Dictionary:
	var item: Dictionary = data.items.get(item_id, {})
	if item.is_empty() or not item.get("usable", false):
		return {"ok": false, "reason": "That cannot be used.", "notes": PackedStringArray()}
	if c.item_count(item_id) <= 0:
		return {"ok": false, "reason": "You have none left.", "notes": PackedStringArray()}
	var blocked := realm_block(c, data, item_id)
	if blocked != "":
		return {"ok": false, "reason": blocked, "notes": PackedStringArray()}
	var reason := Effects.check(c, data, item.get("effects", {}))
	if reason != "":
		return {"ok": false, "reason": reason, "notes": PackedStringArray()}
	c.add_item(item_id, -1)
	return {"ok": true, "reason": "", "notes": Effects.apply(c, data, item.get("effects", {}), flags)}


## The item's name for `count` of them ("3 Spirit Herbs"); items.json `plural` overrides the rule.
static func item_plural(data: GameData, item_id: String, count: int) -> String:
	var item: Dictionary = data.items.get(item_id, {})
	var name := String(item.get("name", item_id))
	if count != 1 and item.has("plural"):
		return String(item["plural"])
	return Text.plural(name, count)


## The technique a manual item teaches ("" for any other item).
static func manual_technique(data: GameData, item_id: String) -> String:
	var id := String(data.items.get(item_id, {}).get("effects", {}).get("learn_technique", ""))
	return id if data.techniques.has(id) else ""
