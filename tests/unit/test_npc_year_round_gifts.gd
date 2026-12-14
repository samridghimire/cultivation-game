## C-501: every named NPC in the four start regions likes at least one gift a newcomer can get year-round (<= 15 stones)
## in their own region or within 2 route hops of it (routes a Mortal can walk).
extends TestCase

const START_REGIONS: Array = ["qingshi_village", "azure_peak", "withered_bone_marsh", "fallen_star_market"]


func _regions() -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/regions.json"))
	var list: Array = raw["regions"] if raw is Dictionary and raw.has("regions") else raw
	var by_id: Dictionary = {}
	for r: Dictionary in list:
		by_id[String(r["id"])] = r
	return by_id


## Item ids obtainable in `region` in every season: always-stocked merchants (<= 15 stones), season- and weather-free
## catches, gathers and forage.
func _year_round(region: Dictionary, max_price: int = 15) -> Dictionary:
	var ids: Dictionary = {}
	for place: Dictionary in region.get("places", []):
		if place.get("festival_only", "") != "":
			continue
		if String(place.get("type", "")) == "merchant":
			for item_id: String in data().items:
				var item: Dictionary = data().items[item_id]
				if int(item.get("price", 0)) <= max_price and Items.merchant_sells(data(), item, place.get("stock_tags", []), int(place.get("max_price", 0))):
					ids[item_id] = true
		for table: String in ["catch_table", "gather_table"]:
			for e: Dictionary in place.get(table, []):
				if String(e["item"]) != "" and not e.has("seasons") and not e.has("weather") and not e.has("requires_flag"):
					ids[String(e["item"])] = true
	for e: Dictionary in region.get("forage", {}).get("items", []):
		if not e.has("seasons") and not e.has("weather"):
			ids[String(e["item"])] = true
	return ids


func _near(regions: Dictionary, start: String, hops: int = 2) -> Array:
	var seen: Array = [start]
	var frontier: Array = [start]
	for hop: int in hops:
		var next: Array = []
		for rid: String in frontier:
			for route: Dictionary in regions.get(rid, {}).get("routes", []):
				var to := String(route["to"])
				if not route.has("min_realm") and not seen.has(to):
					seen.append(to)
					next.append(to)
		frontier = next
	return seen


func test_every_start_npc_has_a_year_round_cheap_like() -> void:
	var regions := _regions()
	for npc_id: String in data().npcs:
		var def: Dictionary = data().npcs[npc_id]
		var rid := String(def.get("region", ""))
		if not START_REGIONS.has(rid) or (def.get("likes", []) as Array).is_empty():
			continue
		var ok := false
		for near: String in _near(regions, rid):
			for item_id: String in _year_round(regions[near]):
				if Family.gift_taste(data(), npc_id, item_id) == 1:
					ok = true
					break
			if ok:
				break
		assert_true(ok, "%s (%s) likes nothing a newcomer gets year-round for <= 15 stones" % [npc_id, rid])


const FOUNDATION_NPCS: Array = ["swordsman_yun", "hermit_gu", "disciple_bai", "patriarch_lin", "hermit_zhi", "alchemist_ye",
	"lord_xuan", "saint_lan", "sage_wen", "reed_warden_qiu"]


## C-507: the Foundation-tier named NPCs each like something gatherable year-round in their region or buyable
## (<= 60 stones) within one region hop.
func test_every_foundation_npc_has_a_year_round_like_within_one_hop() -> void:
	var regions := _regions()
	for npc_id: String in FOUNDATION_NPCS:
		var def: Dictionary = data().npcs[npc_id]
		var rid := String(def["region"])
		var ok := false
		for near: String in _near(regions, rid, 1):
			for item_id: String in _year_round(regions[near], 60):
				if Family.gift_taste(data(), npc_id, item_id) == 1:
					ok = true
					break
			if ok:
				break
		assert_true(ok, "%s (%s) likes nothing a Foundation player gets year-round within one hop for <= 60 stones" % [npc_id, rid])
