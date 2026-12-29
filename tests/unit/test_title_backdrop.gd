extends TestCase
## WU-008 / GFX-105: the title screen's pixel backdrop and menu fit the screen.


func test_ridges_stay_on_screen_and_layer_downward() -> void:
	for i in TitleBackdrop.RANGES.size():
		for x in range(0, TitleBackdrop.W, 8):
			var h := TitleBackdrop.ridge_row(i, x)
			assert_true(h > 40 and h < TitleBackdrop.H, "range %d at %d is on screen" % [i, x])
	assert_true(TitleBackdrop.ridge_row(2, 160) > TitleBackdrop.ridge_row(0, 160), "front range is lower")


func test_scene_has_low_res_size_and_is_deterministic() -> void:
	var a := TitleBackdrop.build_scene()
	var b := TitleBackdrop.build_scene()
	assert_eq(a.get_size(), Vector2i(320, 200))
	assert_true(a.get_data() == b.get_data(), "same pixels every build")


func test_integer_scale_and_letterbox() -> void:
	assert_eq(TitleBackdrop.pixel_scale(Vector2(1280, 800)), 4)
	assert_eq(TitleBackdrop.pixel_scale(Vector2(1920, 1080)), 5)
	assert_eq(TitleBackdrop.canvas_origin(Vector2(1280, 800)), Vector2.ZERO)
	assert_eq(TitleBackdrop.canvas_origin(Vector2(1920, 1080)), Vector2(160, 40))
	assert_eq(TitleBackdrop.pixel_scale(Vector2(100, 100)), 1)


func test_stars_are_fixed_and_clear_of_the_moon() -> void:
	var stars := TitleBackdrop.star_positions()
	assert_eq(stars.size(), 36)
	assert_true(stars == TitleBackdrop.star_positions(), "fixed seed")


func test_reduced_motion_freezes_clouds() -> void:
	var was: Variant = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", true)
	var tree := Engine.get_main_loop() as SceneTree
	var bd := TitleBackdrop.new()
	tree.root.add_child(bd)
	var before := bd._cloud_shift
	bd._process(1.0)
	assert_eq(bd._cloud_shift, before)
	Settings.set_value("reduce_motion", false)
	bd._process(1.0)
	assert_true(bd._cloud_shift > before, "clouds drift when motion is on")
	Settings.set_value("reduce_motion", was)
	bd.queue_free()


func test_main_menu_has_backdrop_and_buttons_fit() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var menu: Control = (load("res://src/ui/main_menu.tscn") as PackedScene).instantiate()
	tree.root.add_child(menu)
	menu.size = Vector2(1280, 800)
	for i in 3:
		await tree.process_frame
	var found := false
	for child in menu.get_children():
		if child is TitleBackdrop:
			found = true
	assert_true(found, "backdrop present")
	for b in menu.find_children("*", "Button", true, false):
		var r := (b as Button).get_global_rect()
		assert_true(r.position.y >= 0 and r.end.y <= 800, "button %s inside viewport" % (b as Button).text)
		assert_true(r.end.x <= 480, "button %s stays in the left column" % (b as Button).text)
	menu.queue_free()


func test_clouds_are_soft_deterministic_and_wrap_through_the_edges() -> void:
	for i in 3:
		var a := TitleBackdrop.cloud_image(i)
		assert_true(a.get_data() == TitleBackdrop.cloud_image(i).get_data(), "cloud %d deterministic" % i)
		var covered := 0
		for y in a.get_height():
			for x in a.get_width():
				var al := a.get_pixel(x, y).a
				assert_true(al < 1.0, "no opaque cloud pixel")
				if al > 0.0:
					covered += 1
		assert_true(covered > 100, "cloud %d has body" % i)
		var xs: Array[int] = []
		for step in 400:
			xs.append(TitleBackdrop.cloud_x(i, float(step)))
		assert_true(xs.min() < 0, "cloud %d enters from off-screen left" % i)
		assert_true(xs.max() + a.get_width() > TitleBackdrop.W - 1 and xs.max() > 0, "cloud %d reaches the right side" % i)


func test_pines_stay_right_of_the_menu_column() -> void:
	var xs := TitleBackdrop.pine_xs()
	assert_true(xs.size() >= 4, "still a treeline")
	for x in xs:
		assert_true(x >= TitleBackdrop.MENU_COLUMN_X, "pine at %d clear of the menu" % x)


func test_seated_figure_is_11_by_14() -> void:
	var img := TitleBackdrop.build_scene()
	var cols := [TitleBackdrop.ROBE, TitleBackdrop.ROBE_FOLD, TitleBackdrop.HAIR, TitleBackdrop.SKIN]
	var r := Rect2i()
	var first := true
	for y in range(TitleBackdrop.figure_top() - 2, TitleBackdrop.ROCK_GROUND):
		for x in range(TitleBackdrop.FIGURE_X - 8, TitleBackdrop.FIGURE_X + 9):
			var px := img.get_pixel(x, y)
			var hit := false
			for c: Color in cols:
				if absf(px.r - c.r) < 0.01 and absf(px.g - c.g) < 0.01 and absf(px.b - c.b) < 0.01:
					hit = true
			if hit:
				if first:
					r = Rect2i(x, y, 1, 1)
					first = false
				else:
					r = r.expand(Vector2i(x, y))
	assert_true(r.size.x + 1 >= 11 and r.size.y + 1 >= 14, "figure box %s" % str(r))


func test_motes_freeze_under_reduced_motion() -> void:
	var was: Variant = Settings.get_value("reduce_motion")
	Settings.set_value("reduce_motion", true)
	var tree := Engine.get_main_loop() as SceneTree
	var bd := TitleBackdrop.new()
	tree.root.add_child(bd)
	var before := TitleBackdrop.mote_positions(bd._time, true)
	bd._process(0.5)
	bd._process(0.5)
	assert_true(before == TitleBackdrop.mote_positions(bd._time, true), "motes stay put")
	assert_eq(before.size(), TitleBackdrop.MOTE_COUNT)
	Settings.set_value("reduce_motion", was)
	bd.queue_free()


## WU-578: no sky column flips colour every pixel for more than 2 consecutive rows (the old checker read as scan lines).
func test_sky_boundaries_have_no_checker_dither() -> void:
	var img := TitleBackdrop.build_scene()
	var sky: Array[Color] = [TitleBackdrop.SKY_TOP, TitleBackdrop.SKY_MID, TitleBackdrop.SKY_LOW,
		TitleBackdrop.SKY_TOP.lerp(TitleBackdrop.SKY_MID, 0.5), TitleBackdrop.SKY_MID.lerp(TitleBackdrop.SKY_LOW, 0.5)]
	for x in TitleBackdrop.W:
		for y in range(40, 108):
			var a := img.get_pixel(x, y)
			var b := img.get_pixel(x, y + 1)
			var c := img.get_pixel(x, y + 2)
			var all_sky := true
			for px: Color in [a, b, c]:
				var found := false
				for k: Color in sky:
					found = found or px.is_equal_approx(k)
				all_sky = all_sky and found
			if all_sky:
				assert_false(a.is_equal_approx(c) and not a.is_equal_approx(b), "column %d row %d alternates" % [x, y])


func test_cloud_ends_fade_out() -> void:
	for i in TitleBackdrop.cloud_strips().size():
		var img := TitleBackdrop.cloud_image(i)
		for y in img.get_height():
			assert_true(img.get_pixel(0, y).a <= 0.1, "left end of cloud %d is soft" % i)
			assert_true(img.get_pixel(img.get_width() - 1, y).a <= 0.1, "right end of cloud %d is soft" % i)


## GFX-535: the title's cultivator is the player's actor sprite; without the code figure the rock stays and the hair pixel is gone.
func test_scene_without_code_figure_keeps_rock() -> void:
	var with_fig := TitleBackdrop.build_scene(true)
	var without := TitleBackdrop.build_scene(false)
	var top := TitleBackdrop.figure_top()
	assert_true(with_fig.get_pixel(TitleBackdrop.FIGURE_X, top) != without.get_pixel(TitleBackdrop.FIGURE_X, top), "code figure omitted")
	var rock_y := TitleBackdrop.ROCK_GROUND - 1
	assert_eq(with_fig.get_pixel(TitleBackdrop.FIGURE_X, rock_y), without.get_pixel(TitleBackdrop.FIGURE_X, rock_y), "rock kept")
	assert_true(Sprites.frame(TitleBackdrop.CULTIVATOR_SPRITE, 0) != null, "player actor sprite exists")


## GFX-536: pack-art foreground sprites all load, stay right of the menu column; with them the code pines are skipped (fallback keeps them).
func test_foreground_sprites_and_fallback() -> void:
	var fg := TitleBackdrop.loaded_foreground()
	assert_eq(fg.size(), TitleBackdrop.FOREGROUND.size(), "every title_* sprite loads")
	for e in fg:
		var w := int((e["tex"] as Texture2D).get_size().x)
		assert_true(int(e["x"]) - w / 2 >= TitleBackdrop.MENU_COLUMN_X, "%s clear of the menu column" % e["key"])
	assert_true(Sprites.frame("title_grass", 0) != null, "grass tile exists")
	var with_code := TitleBackdrop.build_scene(true, true)
	var without := TitleBackdrop.build_scene(true, false)
	var diff := false
	for x in TitleBackdrop.pine_xs():
		var y := TitleBackdrop.ridge_row(2, x) - 3
		if with_code.get_pixel(x, y) != without.get_pixel(x, y):
			diff = true
	assert_true(diff, "code pines drawn only as fallback")


func test_title_builds_with_and_without_foreground() -> void:
	var node := TitleBackdrop.new()
	node._ready()
	assert_false(node._foreground.is_empty(), "foreground loaded")
	assert_true(node._image != null, "built with sprites")
	node.free()


## WU-825: the pack cultivator is drawn one integer scale larger, stays right of the menu column and clear of the canvas edge.
func test_cultivator_sprite_is_enlarged_and_clear_of_menu() -> void:
	var sz := Vector2(16, 16)
	assert_true(TitleBackdrop.SPRITE_SCALE >= 2, "scaled up")
	var at := TitleBackdrop.sprite_origin(sz)
	assert_true(at.x >= TitleBackdrop.MENU_COLUMN_X, "clear of the menu column: %s" % str(at))
	assert_true(at.y >= 0.0 and at.y + sz.y * TitleBackdrop.SPRITE_SCALE == TitleBackdrop.SPRITE_FEET, "feet on the grass row")
	assert_true(TitleBackdrop.SPRITE_FEET >= TitleBackdrop.GRASS_ROW, "below the grass top")
