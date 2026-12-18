extends TestCase
## WU-441: the first screen is clear: the prompt chip sits with its target, Elder Mo is outside the arrival card.

const HUD := preload("res://src/ui/hud.gd")
const NPC_SCRIPT := preload("res://src/world/interactables/npc.gd")


func test_prompt_rect_above_label_when_free() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(500, 300, 100, 18)
	var r: Rect2 = HUD.prompt_rect(label, screen, [], Vector2(180, 30))
	assert_true(r.end.y <= label.position.y, "chip above the label")
	assert_eq(r.get_center().x, label.get_center().x)


func test_prompt_rect_clamped_and_clear_of_avoid() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var edge: Rect2 = HUD.prompt_rect(Rect2(1250, 5, 60, 18), screen, [], Vector2(180, 30))
	assert_true(screen.encloses(edge), "clamped to the screen")
	var label := Rect2(500, 300, 100, 18)
	var above := Rect2(400, 260, 300, 40)
	var avoid: Array[Rect2] = [above]
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, Vector2(180, 30))
	assert_false(r.intersects(above), "moves clear of a card")
	assert_true(screen.encloses(r))


func test_elder_mo_label_clear_of_arrival_card() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	var world: Node = load("res://src/world/world.tscn").instantiate()
	root.add_child(world)
	await (Engine.get_main_loop() as SceneTree).process_frame
	await (Engine.get_main_loop() as SceneTree).process_frame
	var view := world.get_viewport().get_visible_rect().size
	var found := false
	for node in world.get_children():
		if node is Interactable and (node as Interactable).display_name.begins_with("Elder Mo"):
			found = true
			var inter := node as Interactable
			var label: Rect2 = world.get_global_transform_with_canvas() * inter.label_rect()
			# Banner holder: x 12.5%..87.5%, top 3%, ribbon up to ~140 px tall (title + two lines).
			var card := Rect2(view.x * 0.125, view.y * 0.03, view.x * 0.75, 140.0)
			assert_false(label.intersects(card), "Elder Mo's label %s is clear of the arrival card %s" % [label, card])
	assert_true(found, "Elder Mo is in Qingshi Village")
	world.queue_free()
	gs.end_session()


func test_chip_replaces_bottom_prompt_for_a_labelled_target() -> void:
	var root := (Engine.get_main_loop() as SceneTree).root
	var gs := root.get_node("GameState")
	gs.start_session(CharacterFactory.create("Wanderer", gs.data, seeded_rng(3)))
	var hud: CanvasLayer = load("res://src/ui/hud.tscn").instantiate()
	root.add_child(hud)
	assert_false(hud.get("_prompt_floating"), "bottom-centre fallback with no target")
	hud.free()
	gs.end_session()


## WU-474: a target near the bottom edge still gets a chip of its own width, inside the screen.
func test_prompt_rect_near_bottom_keeps_chip_width() -> void:
	var screen := Rect2(0, 0, 1280, 800)
	var chip := Vector2(310, 30)
	var r: Rect2 = HUD.prompt_rect(Rect2(600, 780, 120, 18), screen, [], chip)
	assert_eq(r.size.x, 310.0, "chip width tracks its text")
	assert_true(screen.encloses(r), "chip inside the screen")


## WU-475: with every spot blocked the chip still sits within 120 px of the figure.
func test_prompt_rect_blocked_stays_near_figure() -> void:
	var screen := Rect2(0, 0, 1280, 800)
	var figure := Vector2(640, 600)
	var label := Rect2(600, 560, 80, 14)
	var avoid: Array[Rect2] = [Rect2(0, 400, 1280, 400)]
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, Vector2(180, 30), figure)
	assert_true(r.get_center().distance_to(figure) < 120.0)


## WU-478: with every nearby spot occupied the chip is within 120 px of the figure (never the screen top).
func test_prompt_rect_stays_near_figure_in_a_crowd() -> void:
	var screen := Rect2(0, 0, 1280, 800)
	var figure := Vector2(640, 610)
	var label := Rect2(560, 520, 160, 20)
	var avoid: Array[Rect2] = [Rect2(0, 0, 1280, 400), Rect2(400, 400, 500, 280)]
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, Vector2(300, 30), figure)
	assert_true(r.get_center().distance_to(figure) <= HUD.PROMPT_MAX_FROM_FIGURE + 1.0, "near the figure")
	assert_true(r.position.y > 100.0, "not at the top")


## GFX-240: a sprite rect in the avoid list sends the chip to the slot below the label.
func test_prompt_rect_keeps_off_a_sprite_rect() -> void:
	var label := Rect2(Vector2(300, 300), Vector2(120, 20))
	var screen := Rect2(0, 0, 1280, 800)
	var chip := Vector2(180, 30)
	var free: Rect2 = HUD.prompt_rect(label, screen, [], chip)
	var sprite := Rect2(free.position + Vector2(10, 5), Vector2(60, 40))
	var r: Rect2 = HUD.prompt_rect(label, screen, [sprite], chip)
	assert_false(r.intersects(sprite), "chip clear of the sprite")
	assert_true(r.position.y > label.position.y, "uses the slot below the label")


func test_prompt_rect_keeps_off_the_player_figure() -> void:  # GFX-281
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(500, 300, 100, 18)
	var first: Rect2 = HUD.prompt_rect(label, screen, [], Vector2(180, 30))
	var player: Rect2 = HUD.figure_rect(first.get_center())
	var avoid: Array[Rect2] = [player]
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, Vector2(180, 30))
	assert_false(r.intersects(player), "the next free spot is chosen")
	# every spot blocked: falls back above the target, not over the player
	var blocked: Array[Rect2] = [Rect2(0, 0, 1280, 720)]
	var target := Vector2(550, 340)
	var f: Rect2 = HUD.prompt_rect(label, screen, blocked, Vector2(180, 30), target)
	assert_true(f.end.y <= target.y, "fallback sits above the target")


## GFX-284: a target right beside the player gets a chip off the player (beside the label or bottom-centre).
func test_prompt_rect_beside_when_target_adjacent_to_player() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(600, 300, 100, 18)
	var target := Vector2(650, 340)
	var player := HUD.figure_rect(target + Vector2(30, 0))
	var figs: Array[Rect2] = [player]
	var blocked: Array[Rect2] = [Rect2(560, 240, 200, 120), player]  # above and below the label are taken
	var r: Rect2 = HUD.prompt_rect(label, screen, blocked, Vector2(180, 30), target, figs)
	assert_false(r.intersects(player), "chip clear of the player")
	assert_true(screen.encloses(r), "inside the screen")


## GFX-284: a crowded label set falls to a side or the bottom-centre spot, off the figures.
func test_prompt_rect_crowded_falls_to_side_or_bottom() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(600, 300, 100, 18)
	var target := Vector2(650, 340)
	var player := HUD.figure_rect(target)
	var figs: Array[Rect2] = [player]
	var avoid: Array[Rect2] = [Rect2(0, 0, 1280, 400), player]  # everything near the label is occupied
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, Vector2(180, 30), target, figs)
	assert_false(r.intersects(player), "chip clear of the player")
	assert_true(screen.encloses(r), "inside the screen")


## GFX-287: with every spot beside the label taken, the spot just above the target figure beats the bottom centre.
func test_prompt_rect_prefers_above_figure_over_bottom_centre() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(600, 300, 100, 18)
	var target := Vector2(650, 340)
	var player := HUD.figure_rect(target + Vector2(0, 60))
	var figs: Array[Rect2] = [player]
	var avoid: Array[Rect2] = [Rect2(500, 200, 300, 200), player]  # label slots and both sides taken
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, Vector2(180, 30), target, figs)
	assert_false(r.intersects(player), "chip clear of the player")
	assert_true(r.position.y < 400, "stays near the target, not at the bottom centre")


## GFX-287: when every near spot touches a figure, the bottom centre is used.
func test_prompt_rect_bottom_centre_when_near_spots_touch_figures() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(600, 300, 100, 18)
	var target := Vector2(650, 340)
	var figs: Array[Rect2] = [Rect2(380, 150, 540, 300)]
	var blocked: Array[Rect2] = [Rect2(0, 0, 1280, 450)]
	var r: Rect2 = HUD.prompt_rect(label, screen, blocked, Vector2(180, 30), target, figs)
	assert_true(r.position.y > 450, "bottom centre")
	for f in figs:
		assert_false(r.intersects(f), "chip never on a figure")


## WU-686: a place label over a villager's figure or prop drops below the place; a free one stays.
func test_place_label_below_when_on_villager() -> void:
	var place := Rect2(500, 320, 80, 60)
	var label := Rect2(520, 290, 90, 18)
	var obstacles: Array[Rect2] = [Rect2(510, 280, 84, 60)]
	var dy: float = LabelLayout.below_place_if_blocked(label, place, obstacles)
	assert_eq(label.position.y + dy, place.end.y + 2.0, "label moved below its place")
	var free: Array[Rect2] = [Rect2(900, 100, 84, 60)]
	assert_eq(LabelLayout.below_place_if_blocked(label, place, free), 0.0, "free label stays")


func test_place_label_stays_when_below_is_blocked_too() -> void:
	var place := Rect2(500, 320, 80, 60)
	var label := Rect2(520, 290, 90, 18)
	var obstacles: Array[Rect2] = [Rect2(510, 280, 84, 60), Rect2(500, 380, 120, 40)]
	assert_eq(LabelLayout.below_place_if_blocked(label, place, obstacles), 0.0)


## WU-686: the [E] chip keeps off a villager's name label.
func test_prompt_rect_avoids_villager_label() -> void:
	var screen := Rect2(0, 0, 1280, 720)
	var label := Rect2(600, 300, 100, 18)
	var villager: Array[Rect2] = [Rect2(590, 266, 120, 32)]
	var r: Rect2 = HUD.prompt_rect(label, screen, villager, Vector2(180, 30))
	assert_false(r.intersects(villager[0]), "chip off the villager label")


## WU-692: a merchant is a stall (its roof blocks other labels); a plain place is not.
func test_merchant_is_a_stall() -> void:
	var m: Interactable = load("res://src/world/interactables/merchant.gd").new()
	var plain := Interactable.new()
	assert_true(m.is_stall(), "merchant is a stall")
	assert_false(plain.is_stall(), "plain place is not")
	m.free()
	plain.free()


## WU-735: label above blocked by a person's label, below by the board sprite, left by a rock: the chip is clear of the rock.
func test_prompt_rect_crowded_keeps_off_a_landmark() -> void:
	var screen := Rect2(0, 0, 1280, 800)
	var chip := Vector2(220, 30)
	var label := Rect2(600, 400, 120, 18)
	var figure := Vector2(660, 440)
	var person_label := Rect2(560, 340, 200, 26)
	var board := Rect2(600, 420, 120, 60)
	var rock := Rect2(330, 380, 260, 60)
	var player := HUD.figure_rect(figure + Vector2(40, 20))
	var avoid: Array[Rect2] = [person_label, board, rock, player]
	var sprites: Array[Rect2] = [board, rock]
	var figs: Array[Rect2] = [player]
	var r: Rect2 = HUD.prompt_rect(label, screen, avoid, chip, figure, figs, sprites)
	assert_false(r.intersects(rock), "chip clear of the rock")
	assert_false(r.intersects(board), "chip clear of the board")
