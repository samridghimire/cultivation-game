## SPOT-001: villagers spread over a region's places instead of crowding one clump.
extends TestCase


func _people(n: int) -> Array[CharacterData]:
	var out: Array[CharacterData] = []
	for i in n:
		var c := CharacterData.new()
		c.id = "npc_%d" % i
		c.name = c.id
		c.age_days = 30 * Calendar.DAYS_PER_YEAR
		out.append(c)
	return out


func test_no_place_has_more_than_two_adults() -> void:
	var bad: Array[String] = []
	for rid: String in data().regions:
		var region: Dictionary = data().regions[rid]
		for day in [1, 10, 40]:
			for weather in ["", "snow"]:
				var places := Npcs.haunt_places(_people(12), region, day, 16, weather)
				var counts := {}
				for id: String in places:
					var pl: Dictionary = places[id]
					if pl.is_empty():
						continue
					var k := Npcs._place_key(pl)
					counts[k] = int(counts.get(k, 0)) + 1
					if int(counts[k]) > Npcs.HAUNT_MAX_PER_PLACE:
						bad.append("%s day %d %s" % [rid, day, k])
	assert_eq(bad.size(), 0, "; ".join(bad.slice(0, 5)))


func test_villagers_keep_apart_and_off_the_entrance() -> void:
	var bad: Array[String] = []
	for rid: String in data().regions:
		var region: Dictionary = data().regions[rid]
		var arrivals := Npcs.arrival_points(region)
		for day in [1, 10, 40]:
			var stands := Npcs.haunt_positions(_people(10), region, day, 16)
			var list: Array[Vector2] = []
			for id: String in stands:
				list.append(Npcs.settle_stand(stands[id], region, false))
			list = Npcs.spread_stands(list, region)
			for i in list.size():
				for a in arrivals:
					if list[i].distance_to(a) < 120.0 - 0.01:
						bad.append("%s d%d #%d near entrance" % [rid, day, i])
				for j in i:
					if list[i].distance_to(list[j]) < 36.0:
						bad.append("%s d%d #%d/#%d crowd" % [rid, day, i, j])
	assert_eq(bad.size(), 0, "; ".join(bad.slice(0, 6)))


func test_spread_is_deterministic() -> void:
	var region: Dictionary = data().regions["withered_bone_marsh"]
	assert_eq(Npcs.haunt_positions(_people(10), region, 10, 16), Npcs.haunt_positions(_people(10), region, 10, 16))


func test_spot_positions_keep_56px() -> void:
	var out := Npcs.spot_positions(4, [[100, 100], [120, 100], [400, 400]], Vector2(300, 300), [Vector2(400, 410)])
	for i in out.size():
		for j in i:
			assert_true(out[i].distance_to(out[j]) >= Npcs.SPOT_MIN_GAP - 0.01, "%s %s" % [out[i], out[j]])
		assert_true(out[i].distance_to(Vector2(400, 410)) >= Npcs.SPOT_MIN_GAP - 0.01)


## [REVIEW] SPOT-001: an overflow villager's place (what their "browsing the stalls at X" line reads) is the capped one,
## and a shared (mediated) place is kept as given.
func test_haunt_places_report_the_overflow_place_and_keep_shared() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var people := _people(30)
	var moved := 0
	for day in [1, 10, 40]:
		var places := Npcs.haunt_places(people, region, day, 16)
		for c in people:
			var usual := Npcs.haunt_place(c, region, day, true)
			if not usual.is_empty() and places[c.id] != usual:
				moved += 1
	assert_true(moved > 0, "30 villagers in Qingshi should overflow at least one place")
	var shared_place: Dictionary = Npcs.haunt_place(people[0], region, 1, true)
	var got := Npcs.haunt_places(people, region, 1, 16, "", "", {}, {people[5].id: shared_place})
	assert_eq(got[people[5].id], shared_place)


## WU-625: a stand whose label would cover another figure's head moves clear; a clear layout is unchanged.
func test_clear_label_overlaps_separates_colliding_labels() -> void:
	var sz: Array[Vector2] = [Vector2(100, 20), Vector2(100, 20)]
	# stand 0's label (above it) covers stand 1's head, which is straight above it
	var stands: Array[Vector2] = [Vector2(500, 500), Vector2(500, 470)]
	var none: Array[Vector2] = []
	var out := Npcs.clear_label_overlaps(stands, none, sz)
	assert_true(not Npcs.label_collides(out[0], sz[0], [out[0], out[1]] as Array[Vector2], Vector2.ZERO))
	assert_true(not Npcs.label_collides(out[1], sz[1], [out[0], out[1]] as Array[Vector2], Vector2.ZERO))
	var far: Array[Vector2] = [Vector2(100, 100), Vector2(600, 600)]
	assert_eq(Npcs.clear_label_overlaps(far, none, sz), far)


func test_clear_label_overlaps_keeps_off_the_player() -> void:
	var sz: Array[Vector2] = [Vector2(100, 20)]
	var stands: Array[Vector2] = [Vector2(500, 500)]
	var player := Vector2(500, 470)  # body sits under the label
	var out := Npcs.clear_label_overlaps(stands, [] as Array[Vector2], sz, player)
	assert_true(out[0] != stands[0])
	assert_true(not Npcs.label_collides(out[0], sz[0], out, player))


## GFX-304: nobody's haunt (not even Fisher Pei's by the Village Pond Jetty) lands inside a pond landmark.
func test_no_haunt_inside_a_pond() -> void:
	var bad: Array[String] = []
	for rid: String in data().regions:
		var region: Dictionary = data().regions[rid]
		for lm: Dictionary in region.get("map", {}).get("landmarks", []):
			if str(lm.get("kind", "")) != "pond":
				continue
			var sz: Array = lm["size"]
			var rect := Rect2(Vector2(float(lm["pos"][0]), float(lm["pos"][1])) - Vector2(float(sz[0]), float(sz[1])) / 2.0, Vector2(float(sz[0]), float(sz[1])))
			for day in [1, 7, 10, 40]:
				var stands := Npcs.haunt_positions(_people(12), region, day, 16)
				for id: String in stands:
					if rect.has_point(stands[id]):
						bad.append("%s d%d %s" % [rid, day, id])
	assert_eq(bad.size(), 0, "; ".join(bad.slice(0, 6)))


## WORLD-008: adding one place moves few villagers (rendezvous hash), and nobody whose top picks lack the new place changes.
func test_new_place_leaves_most_haunts_alone() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var more: Dictionary = region.duplicate(true)
	var places: Array = more["places"]
	places.append({"id": "extra_stall", "type": "merchant", "display_name": "Extra Stall", "pos": [100, 100], "size": [64, 64]})
	var people := _people(40)
	var changed := 0
	for c in people:
		var differs := false
		var n := mini(Npcs._haunt_anchors(more, true).size(), 2 + absi(hash(c.id)) % 2)
		var gets_new := false
		for a: Dictionary in Npcs._top_anchors(c.id, Npcs._haunt_anchors(more, true), n):
			gets_new = gets_new or String(a.get("id", "")) == "extra_stall"
		for day in [1, 2, 3, 4, 5, 6, 7]:
			if Npcs.haunt_place(c, region, day, true) != Npcs.haunt_place(c, more, day, true):
				differs = true
		if differs:
			changed += 1
			assert_true(gets_new, "%s changed without the new place in their top picks" % c.id)
	assert_true(changed * 2 < people.size(), "fewer than half the villagers change any haunt (%d of 40)" % changed)


## WORLD-009: adding one shelter moves fewer than half the villagers' storm spots, and only to the new shelter.
func test_new_shelter_leaves_storm_spots_alone() -> void:
	var region: Dictionary = data().regions["qingshi_village"]
	var more: Dictionary = region.duplicate(true)
	var places: Array = more["places"]
	places.append({"id": "extra_clinic", "type": "clinic", "display_name": "Extra Clinic", "pos": [100, 100], "size": [64, 64]})
	var people := _people(40)
	var moved := 0
	for c in people:
		for day in range(1, 15):
			var a := Npcs._top_anchors("%s|storm%d" % [c.id, day], Npcs._shelters(region), 1)[0]
			var b := Npcs._top_anchors("%s|storm%d" % [c.id, day], Npcs._shelters(more), 1)[0]
			if a != b:
				moved += 1
				assert_eq(String(b.get("id", "")), "extra_clinic", "moved only to the new shelter")
	assert_true(moved * 2 < people.size() * 14, "fewer than half move (%d of 560 spots)" % moved)


## QA-279: a generated body never stands under a named NPC's plate, whatever the ids or layout.
func test_clear_label_overlaps_keeps_bodies_off_plates() -> void:
	var plate := Rect2(90, 40, 120, 14)
	var stands: Array[Vector2] = [Vector2(150, 50)]  # body right under the plate
	var none: Array[Vector2] = []
	var sz: Array[Vector2] = [Vector2(60, 14)]
	var plates: Array[Rect2] = [plate]
	var out := Npcs.clear_label_overlaps(stands, none, sz, Vector2.ZERO, Callable(), [] as Array[Rect2], plates)
	assert_false(Npcs.body_under_plate(out[0], plates), "moved off the plate")
	assert_true(out[0] != stands[0])
	var clear: Array[Vector2] = [Vector2(400, 400)]
	assert_eq(Npcs.clear_label_overlaps(clear, none, sz, Vector2.ZERO, Callable(), [] as Array[Rect2], plates), clear)


## GFX-439: a stand whose figure (head to feet) sits under a place label moves clear of it.
func test_figure_under_label_moves() -> void:
	var label := Rect2(100, 100, 150, 18)
	assert_true(Npcs.figure_under_label(Vector2(150, 130), [label] as Array[Rect2]), "head under the label")
	assert_false(Npcs.figure_under_label(Vector2(150, 170), [label] as Array[Rect2]), "clear below it")
	var stands: Array[Vector2] = [Vector2(150, 130)]
	var sizes: Array[Vector2] = [Vector2(80, 14)]
	var out := Npcs.clear_label_overlaps(stands, [] as Array[Vector2], sizes, Vector2.ZERO, Callable(), [label] as Array[Rect2])
	assert_false(Npcs.figure_under_label(out[0], [label] as Array[Rect2]), "moved off the label")


## GFX-530: a spot inside a pond moves below it; spots elsewhere stay.
func test_off_water_moves_pond_spots() -> void:
	var ponds: Array[Rect2] = [Rect2(100, 100, 80, 60)]
	var spots: Array[Vector2] = [Vector2(140, 130), Vector2(400, 400)]
	var out := Npcs.off_water(spots, ponds)
	assert_eq(out[1], Vector2(400, 400))
	assert_true(out[0].y > 160.0 and out[0].x == 140.0, "moved below the pond")


## WU-829: a wider margin moves a spot that only sits near the pond to 60 px clear of it.
func test_off_water_margin_keeps_a_plate_reach_clear() -> void:
	var ponds: Array[Rect2] = [Rect2(100, 100, 80, 60)]
	var spots: Array[Vector2] = [Vector2(140, 170), Vector2(400, 400)]
	assert_eq(Npcs.off_water(spots, ponds)[0], Vector2(140, 170), "default margin leaves a spot 10 px off the pond")
	var out := Npcs.off_water(spots, ponds, 60.0)
	assert_false(ponds[0].grow(59.0).has_point(out[0]), "60 px clear of the pond")
	assert_eq(out[1], Vector2(400, 400))
