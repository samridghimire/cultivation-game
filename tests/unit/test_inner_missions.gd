## C-538: every sect offers a rank-1 mission a Qi Refining 7 inner disciple can finish.
extends TestCase


func _qr7_inner(sect_id: String) -> CharacterData:
	var c := new_character()
	c.realm_index = data().realm_index_of("qi_refining")
	c.stage = 6
	c.sect = {"id": sect_id, "rank": 1, "contribution": 0, "spent": 0}
	return c


func _forage_items(region_id: String) -> Array:
	var out: Array = []
	var forage: Dictionary = data().regions[region_id].get("forage", {})
	out.append(String(forage.get("signature", "")))
	for e: Dictionary in forage.get("items", []):
		out.append(String(e.get("item", "")))
	return out


func _doable(sect_id: String, m: Dictionary) -> bool:
	var d := data()
	var qr := d.realm_index_of("qi_refining")
	if int(m.get("min_rank", 0)) != 1 or not (m.get("sects", []) as Array).has(sect_id):
		return false
	if d.realm_index_of(String(m.get("min_realm", "mortal"))) > qr or int(m.get("min_stage", 0)) > 6:
		return false
	if m.has("max_realm") and d.realm_index_of(String(m["max_realm"])) < qr:
		return false
	var kind := String(m.get("kind", ""))
	if kind == "hunt" or kind == "guard":
		return Combat.win_chance(_qr7_inner(sect_id), d, d.enemies[String(m["enemy"])]) >= 0.6
	var source := _forage_items(d.sects[sect_id].home_region)
	for item_id: String in (m.get("requires", {}).get("items", {}) as Dictionary):
		if not source.has(item_id):
			return false
	return true


func test_each_sect_has_a_rank_one_mission_a_late_qr_member_can_do() -> void:
	var d := data()
	for sect_id: String in d.sects:
		var found := ""
		for id: String in d.sect_missions:
			if _doable(sect_id, d.sect_missions[id]):
				found = id
				break
		assert_true(found != "", "%s has a doable rank-1 mission for QR7" % sect_id)
