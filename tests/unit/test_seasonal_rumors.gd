extends TestCase
## C-558: every C-553/C-554/C-556 seasonal happening has exactly one rumor that falls quiet once it is met.

const IDS: Array[String] = [
	"azure_autumn_antler_shedding",
	"azure_autumn_red_leaf_ledger",
	"azure_winter_ice_ladder",
	"azure_winter_snowbound_hut",
	"ruin_spring_meltwater_gate",
	"ruin_summer_noon_shade",
	"ridge_spring_thunder_thaw",
	"ridge_spring_cairn_mending",
	"ridge_spring_buried_standard",
	"ridge_summer_heat_mirage",
	"ridge_autumn_lightning_glass",
	"ridge_winter_frost_sentinel",
	"marsh_spring_blood_pool_thaw",
	"marsh_spring_reed_shoots",
	"marsh_summer_rot_bloom",
	"marsh_autumn_bone_harvest",
	"marsh_autumn_fog_toll",
	"marsh_winter_frozen_battlefield",
]


func test_each_seasonal_happening_has_one_rumor() -> void:
	assert_eq(IDS.size(), 18, "18 happenings")
	for id: String in IDS:
		assert_true(data().encounters.has(id), "%s exists" % id)
		var n := 0
		for r: Dictionary in data().rumors.values():
			if String(r.get("blocked_by_flag", "")) == "met_" + id:
				n += 1
				assert_true(String(r.get("text", "")).length() <= 140, "%s rumor <= 140 chars" % id)
		assert_eq(n, 1, "%s has exactly one rumor" % id)
