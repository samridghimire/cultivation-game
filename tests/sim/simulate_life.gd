extends SceneTree
## Balance sim: runs N random lives headless and reports the average age at
## which each realm is reached and how many lives ended of old age.
## Profiles:
## - basic: meditates non-stop at a fixed `density` and breaks through whenever possible.
## - real (F-005c): plays like a sensible player. Meditates at the best spot its
##   realm can reach (Spirit Spring as a mortal, Cloud-Sea Cliff on Azure Peak
##   from Qi Refining), joins the Azure Cloud Sect as soon as it may (sect
##   cultivation bonus), works as an alchemist WORK_MONTHS_PER_YEAR and buys the
##   best breakthrough pill it can afford before a major breakthrough.
##   `density` is ignored.
## Heavenly-root lives are also reported separately.
## QA-280: a 5th argument forces the root grade (its element count, 1 = Heavenly ... 5 = Pseudo; 0 = any) and a 6th
## argument `pills` makes the "real" player spend every spirit stone on Superior Qi Gathering Pills.
## QA-283: a 7th argument `contribution` is the sect contribution a member earns a year (SIM-178 measured 610-1375 for the
## hints player); the member spends it at the sect treasury on the qi pill with the most qi per contribution it may claim.
## The output adds median/p25/p75 ages and the share of all qi that came from pills.
## Usage: tools/godot.sh --headless --path . -s res://tests/sim/simulate_life.gd -- [lives] [density] [seed] [basic|real] [roots] [pills] [contribution] [stop_realm_index] [pill_cap_per_month]
## (8th: stop each life on reaching that realm index, e.g. 4 = Nascent Soul, for a fast run.)

const START_AGE_YEARS := 16
const STEP_DAYS := 10
## "real" profile tuning (mirrors data/regions.json and data/sects.json; update if they change).
const MORTAL_DENSITY := 1.0 * 2.0  # qingshi_village x Spirit Spring
const CULTIVATOR_DENSITY := 2.5 * 2.0  # azure_peak x Cloud-Sea Cliff (route needs Qi Refining)
const SECT := "azure_cloud_sect"
const PROFESSION := "alchemist"
const WORK_MONTHS_PER_YEAR := 1
## Breakthrough pills a sensible player buys, best first, per target realm id.
const PILLS := {
	"foundation_establishment": ["flawless_foundation_establishment_pill", "foundation_establishment_pill"],
	"core_formation": ["core_forming_pill"],
	"nascent_soul": ["nascent_soul_pill"],
	"soul_formation": ["soul_formation_pill"],
	"void_refinement": ["void_refinement_pill"],
	"body_integration": ["body_integration_pill"],
	"mahayana": ["mahayana_pill"],
	"tribulation_transcendence": ["tribulation_transcendence_pill"],
}
const HEAVENLY_ELEMENTS := 1
## The qi share is counted up to and including Core Formation (realm index 3), the stretch the owner's caps cover.
const CORE_INDEX := 3
const QI_PILL := "superior_qi_gathering_pill"
var _spend_on_pills := false
var _contribution_per_year := 0
var _stop_realm := 1000
var _pill_cap_per_month := 0  # SIM-194: >0 limits treasury qi pills to this many a month (24 a year at 2)
var _pill_qi := 0.0
var _total_qi := 0.0


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var lives := int(args[0]) if args.size() > 0 else 200
	var density := float(args[1]) if args.size() > 1 else 1.0
	var seed_value := int(args[2]) if args.size() > 2 else 1
	var profile := String(args[3]) if args.size() > 3 else "basic"
	var forced_roots := int(args[4]) if args.size() > 4 else 0
	_spend_on_pills = args.size() > 5 and String(args[5]) == "pills"
	_contribution_per_year = int(args[6]) if args.size() > 6 else 0
	_stop_realm = int(args[7]) if args.size() > 7 else 1000
	_pill_cap_per_month = int(args[8]) if args.size() > 8 else 0
	var data := GameData.load_from_dir()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var all := _new_stats(data)
	var heavenly := _new_stats(data)
	for n in lives:
		var c := CharacterFactory.create("Sim%d" % n, data, rng)
		while forced_roots > 0 and c.spiritual_roots.size() != forced_roots:
			c.spiritual_roots = SpiritualRoots.roll(data, rng)
		c.age_days = START_AGE_YEARS * Calendar.DAYS_PER_YEAR
		var life := _live(c, data, rng, profile, density)
		_add(all, data, life)
		if c.spiritual_roots.size() == HEAVENLY_ELEMENTS:
			_add(heavenly, data, life)
	print("Qi from treasury qi pills: %.1f%% of the %d qi cultivated before Nascent (all lives)" % [100.0 * _pill_qi / maxf(_total_qi, 1.0), int(_total_qi)])
	print("Profile %s, density %s, seed %d." % [profile, "best reachable" if profile == "real" else "%.1f" % density, seed_value])
	_print(all, data, "All lives")
	_print(heavenly, data, "Heavenly Root lives")
	quit()


## Plays one life to its end. Returns {ages: realm index -> age reached,
## final_realm, old_age, pills}.
func _live(c: CharacterData, data: GameData, rng: RandomNumberGenerator, profile: String, density: float) -> Dictionary:
	var reached := {c.realm_index: c.age_years()}
	var pills := 0
	var real := profile == "real"
	var last_work_year := -1
	while true:
		if c.realm_index >= _stop_realm:
			return {"ages": reached, "final_realm": c.realm_index, "old_age": false, "pills": pills}
		if Cultivation.years_left(c, data) <= 0:
			return {"ages": reached, "final_realm": c.realm_index, "old_age": true, "pills": pills}
		if real:
			if c.is_rogue() and Sects.check_join(c, data, SECT)["ok"]:
				Sects.join(c, data, SECT)
			if c.age_years() != last_work_year:
				last_work_year = c.age_years()
				var work_days := WORK_MONTHS_PER_YEAR * Calendar.DAYS_PER_MONTH
				Professions.work(c, data, PROFESSION, work_days)
				if _contribution_per_year > 0 and not c.is_rogue():
					Sects.add_contribution(c, data, _contribution_per_year)
					_spend_contribution(c, data)
				_pass(c, work_days)
				continue
		if Cultivation.can_attempt_breakthrough(c, data):
			if real and c.breakthrough_bonus <= 0.0 and _buy_pill(c, data):
				pills += 1
			# No techniques or gear are modelled here, so tribulations strike
			# at the NPC strength tuned for such cultivators (QA-010).
			if Cultivation.attempt_breakthrough(c, data, rng, true)["success"]:
				reached[c.realm_index] = c.age_years()
		elif c.realm_index >= data.realms.size() - 1 and Cultivation.is_at_bottleneck(c, data):
			return {"ages": reached, "final_realm": c.realm_index, "old_age": false, "pills": pills}
		else:
			if real and _spend_on_pills:
				while Items.buy(c, data, QI_PILL)["ok"]:
					Items.use(c, data, QI_PILL, {})
			var d := density
			if real:
				d = (MORTAL_DENSITY if c.realm_index == 0 else CULTIVATOR_DENSITY) * Sects.cultivation_bonus(c, data)
			var before := c.qi
			Cultivation.cultivate(c, data, STEP_DAYS, d)
			if c.realm_index <= CORE_INDEX:
				_total_qi += maxf(c.qi - before, 0.0)
		_pass(c, STEP_DAYS)
	return {}


## QA-283: spends the contribution balance on the treasury qi pill with the most qi per contribution, best first.
func _spend_contribution(c: CharacterData, data: GameData) -> void:
	var bought := 0
	while true:
		if _pill_cap_per_month > 0 and bought >= _pill_cap_per_month * 12:
			return
		var best := ""
		var best_ratio := 0.0
		for entry: Dictionary in Sects.shop_items(c, data):
			var id := String(entry["item_id"])
			var qi := float(data.items.get(id, {}).get("effects", {}).get("qi", 0))
			if qi <= 0.0 or Sects.check_purchase(c, data, id) != "":
				continue
			var ratio := qi / float(entry["contribution"])
			if ratio > best_ratio:
				best_ratio = ratio
				best = id
		if best == "" or not Sects.buy_with_contribution(c, data, best)["ok"]:
			return
		bought += 1
		var before := c.qi
		var used := Items.use(c, data, best, {})
		if not used["ok"]:
			return
		if c.realm_index <= CORE_INDEX:
			_pill_qi += maxf(c.qi - before, 0.0)
			_total_qi += maxf(c.qi - before, 0.0)


func _pass(c: CharacterData, days: int) -> void:
	c.age_days += days
	Injuries.pass_days(c, days)


## Buys and takes the best affordable pill for the next major breakthrough.
func _buy_pill(c: CharacterData, data: GameData) -> bool:
	var target: String = data.realms[c.realm_index + 1].id
	for item_id: String in PILLS.get(target, []):
		if Items.buy(c, data, item_id)["ok"]:
			Items.use(c, data, item_id, {})
			return true
	return false


func _new_stats(data: GameData) -> Dictionary:
	var ages: Array = []
	var deaths: Array = []
	for i in data.realms.size():
		ages.append([])
		deaths.append(0)
	return {"lives": 0, "ages": ages, "deaths_in": deaths, "old_age": 0, "final_total": 0, "pills": 0}


func _add(stats: Dictionary, data: GameData, life: Dictionary) -> void:
	stats["lives"] += 1
	for realm_index: int in life["ages"]:
		stats["ages"][realm_index].append(life["ages"][realm_index])
	if life["old_age"]:
		stats["old_age"] += 1
		stats["deaths_in"][life["final_realm"]] += 1
	stats["final_total"] += life["final_realm"]
	stats["pills"] += life["pills"]


func _print(stats: Dictionary, data: GameData, title: String) -> void:
	var lives: int = stats["lives"]
	if lives == 0:
		print("%s: none." % title)
		return
	print("%s: %d. Died of old age: %d. Avg final realm index: %.2f. Breakthrough pills taken: %d" % [title, lives, stats["old_age"], float(stats["final_total"]) / lives, stats["pills"]])
	for i in data.realms.size():
		var list: Array = stats["ages"][i]
		if list.is_empty():
			print("  %-28s reached by 0/%d" % [data.realms[i].name, lives])
			continue
		var sum := 0
		for a: int in list:
			sum += a
		var sorted := list.duplicate()
		sorted.sort()
		print("  %-28s reached by %3d/%d, avg age %d (p25 %d, median %d, p75 %d), lifespan %d, old-age deaths here %d" % [data.realms[i].name, list.size(), lives, sum / list.size(), sorted[sorted.size() / 4], sorted[sorted.size() / 2], sorted[sorted.size() * 3 / 4], data.realms[i].lifespan_years, stats["deaths_in"][i]])
