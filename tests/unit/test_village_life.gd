extends TestCase
## GFX-040: village ambient touches (smoke, ripples, fish, birds).


func test_smoke_is_small_and_thinner_in_summer() -> void:
	var spring := VillageLife.make_smoke(Vector2.ZERO, "Autumn", false)
	var summer := VillageLife.make_smoke(Vector2.ZERO, "Summer", false)
	assert_true(spring.amount <= VillageLife.MAX_SMOKE_AMOUNT)
	assert_true(summer.amount < spring.amount)
	assert_true(spring.emitting)
	spring.free()
	summer.free()


func test_reduce_motion_stops_emitting() -> void:
	var p := VillageLife.make_smoke(Vector2.ZERO, "Spring", true)
	assert_false(p.emitting)
	p.free()
	assert_false(VillageLife.birds_fly("clear", true))
	assert_false(VillageLife.birds_fly("rain", false))
	assert_true(VillageLife.birds_fly("clear", false))


func test_frozen_pond_has_no_ripples() -> void:
	assert_true(VillageLife.pond_frozen("Winter"))
	assert_false(VillageLife.pond_frozen("Summer"))
	var region := {"id": "t", "map": {"landmarks": [
		{"kind": "pond", "pos": [100, 100], "size": [80, 60]},
		{"kind": "house", "pos": [300, 100], "size": [100, 80]}]}}
	var life := VillageLife.new()
	life.setup(region, "Winter", "clear", false, Vector2(600, 400))
	assert_eq(life._ponds.size(), 0)
	life.setup(region, "Summer", "clear", false, Vector2(600, 400))
	assert_eq(life._ponds.size(), 1)
	life.setup(region, "Summer", "clear", true, Vector2(600, 400))
	assert_eq(life._ponds.size(), 0)
	life.free()


func test_ripple_point_is_inside_pond_and_deterministic() -> void:
	var rect := Rect2(100, 100, 150, 100)
	for n in 20:
		var p := VillageLife.point_in(rect, 5, n)
		assert_true(rect.has_point(p))
		assert_eq(p, VillageLife.point_in(rect, 5, n))


## GFX-067: the Heavenforge Smithy smokes; reduce_motion keeps the emitter silent.
func test_smithy_chimney_smokes() -> void:
	var region: Dictionary = data().regions["fallen_star_market"]
	for reduce in [false, true]:
		var vl := VillageLife.new()
		vl.setup(region, "Spring", "clear", reduce, Vector2(1600, 1000))
		var found := false
		for c in vl.get_children():
			if c.name == "SmithySmoke":
				found = true
				assert_eq((c as CPUParticles2D).emitting, not reduce)
		assert_true(found, "smithy emitter exists")
		vl.free()
	var off := PixelPlace.smithy_smoke_offset(Vector2(110, 80))
	assert_true(off.y < 0.0 and off.x > 0.0, "above and right of the shop centre")


## GFX-294: chimneys smoke only in Autumn and Winter; spring and summer emitters stay silent.
func test_smoke_only_in_cold_seasons() -> void:
	for season: String in ["Autumn", "Winter"]:
		var p := VillageLife.make_smoke(Vector2.ZERO, season, false)
		assert_true(p.emitting)
		p.free()
	for season: String in ["Spring", "Summer"]:
		var p := VillageLife.make_smoke(Vector2.ZERO, season, false)
		assert_false(p.emitting)
		p.free()


## GFX-294: breath puffs are Winter-only, off under reduced motion, 3-5 s apart per figure, and fade within 0.8 s.
func test_winter_breath_rules() -> void:
	assert_true(WinterBreath.active(true, false))
	assert_false(WinterBreath.active(true, true))
	assert_false(WinterBreath.active(false, false))
	for id in 30:
		var g := WinterBreath.gap_for(id, 3)
		assert_true(g >= 3.0 and g <= 5.0)
	assert_eq(WinterBreath.gap_for(7, 2), WinterBreath.gap_for(7, 2))
	assert_true(WinterBreath.alpha_at(0.0) > WinterBreath.alpha_at(0.6))
	assert_eq(WinterBreath.alpha_at(0.8), 0.0)
	var b := WinterBreath.new()
	b.setup(false, false)
	assert_false(b.is_processing())
	b.setup(true, false)
	assert_true(b.is_processing())
	b.free()


## WU-688: a breath puff starts at the figure's mouth (head top + the head's art rows), not above or beside the head.
func test_winter_breath_starts_at_the_mouth() -> void:
	for s in [1.0, 2.0, 3.0]:
		var off := WinterBreath.mouth_offset(s)
		var head_top: float = 12.0 - float(PixelFigure.SIZE.y) * s
		assert_true(off.y > head_top and off.y <= head_top + float(PixelFigure.HEAD["down"].size()) * s)
		assert_eq(off.y, 12.0 - 13.0 * s)  # unchanged from GFX-294
		assert_true(absf(off.x) <= float(PixelFigure.SIZE.x) * s * 0.5)
