extends TestCase
## GFX-539: pack FX frames for duel strikes and breakthroughs; reduced motion holds the middle frame; a missing key draws nothing.


func _settings() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("Settings")


func test_fx_keys_have_frames() -> void:
	for k in ["fx_slash", "fx_slash_heavy", "fx_aura", "fx_smoke"]:
		assert_true(Sprites.texture(k) != null, k)
		assert_true(Sprites.frame_count(k) >= 4, k)


func test_fx_frame_animates_then_ends() -> void:
	var a := MotionFx.fx_frame("fx_slash", 0.0, 0.3, false)
	var b := MotionFx.fx_frame("fx_slash", 0.28, 0.3, false)
	assert_true(a != null and b != null and a != b)
	assert_true(MotionFx.fx_frame("fx_slash", 0.3, 0.3, false) == null)
	assert_true(MotionFx.fx_frame("fx_slash", -1.0, 0.3, false) == null)
	assert_true(MotionFx.fx_frame("fx_missing", 0.1, 0.3, false) == null)


func test_reduced_motion_holds_middle_frame() -> void:
	var a := MotionFx.fx_frame("fx_aura", 0.01, 0.9, true)
	var b := MotionFx.fx_frame("fx_aura", 0.8, 0.9, true)
	assert_true(a != null and a == b)
	assert_true(a == Sprites.frame("fx_aura", Sprites.frame_count("fx_aura") / 2))


func test_duel_blow_plays_slash_and_heavy_variant() -> void:
	for reduce in [false, true]:
		_settings().set_value("reduce_motion", reduce)
		var st := DuelStage.new()
		st.size = Vector2(620, 200)
		(Engine.get_main_loop() as SceneTree).root.add_child(st)
		st.setup("wild_boar", ["beast"])
		st.blow(1)
		assert_true(st.fx_texture(1, 0.01) != null, "foe struck, reduce=%s" % reduce)
		assert_true(st.fx_texture(0, 0.01) == null)
		st.blow(-1, false, true)
		assert_true(st.fx_texture(0, 0.01) != null)
		assert_true(st._fx_heavy[0])
		await (Engine.get_main_loop() as SceneTree).process_frame  # draws with the FX playing
		st.queue_free()
	_settings().set_value("reduce_motion", false)


func test_duel_without_fx_sprite_still_strikes() -> void:
	Sprites._set_entry_for_test("fx_slash", {}, null)
	var st := DuelStage.new()
	st.size = Vector2(620, 200)
	(Engine.get_main_loop() as SceneTree).root.add_child(st)
	st.setup("wild_boar", ["beast"])
	st.blow(1)
	assert_true(st.fx_texture(1, 0.01) == null)
	Sprites.clear_overrides()
	st.queue_free()


func test_breakthrough_aura_on_success_smoke_on_failure() -> void:
	var stage := BreakthroughStage.new()
	stage.setup({}, 2, false)
	stage.play_attempt(true)
	stage._process(0.3)
	assert_true(stage.fx_texture() == null, "nothing during the gather")
	stage._process(0.6)
	assert_true(stage.fx_texture() == MotionFx.fx_frame("fx_aura", stage.fx_elapsed(), BreakthroughStage.FX_SECONDS, false))
	assert_true(stage.fx_texture() != null)
	stage.play_attempt(false)
	stage._process(0.9)
	assert_true(stage.fx_texture() == MotionFx.fx_frame("fx_smoke", stage.fx_elapsed(), BreakthroughStage.FX_SECONDS, false))
	stage._process(1.0)
	assert_true(stage.fx_texture() == null, "over once the attempt ends")
	stage.free()
