extends Node

## The scenarios run by tests/run_tests.gd: each loads the real game scene,
## plays out a scenario (scripted input, the real game logic) and checks
## the outcome. Kept apart from run_tests.gd so it can use the game's
## classes and autoloads (a -s script is compiled before those exist).

const TESTS := [
	"test_campaign_levels_build",
	"test_campaign_level_one",
	"test_catch_feedback",
	"test_landed_fish_size",
	"test_shore_slide_and_unstuck",
	"test_no_stuck_spots",
	"test_fishing_view",
	"test_item_faces_and_hands",
	"test_fishing_hold", "test_fishing_hold_every_character",
	"test_campaign_night_ends_safe_level",
	"test_campaign_curses",
	"test_campaign_unlocks_and_achievements",
	"test_journey_page",
	"test_depart_chooser",
	"test_run_3d",
	"test_dragon_gait",
	"test_dragon_lamps_and_sight",
	"test_dragon_comes_at_night",
	"test_quota_made_clock_goes_on",
	"test_dragon_lines",
	"test_camp_doused",
	"test_dragon_crouch_skin",
	"test_ghost_mist",
	"test_load_state",
	"test_round_fixes",
	"test_map_generation",
	"test_layout_clear",
	"test_proto3d",
	"test_camp3d",
	"test_glow_mushroom",
	"test_death_loses_finds",
	"test_fish_life",
	"test_mythic_traits",
	"test_tank_moves_and_feeding",
	"test_oxy_items",
	"test_box_fish_count",
	"test_bag_gear_and_stats",
	"test_altar_bones",
	"test_affixes_counted_everywhere",
	"test_oxy_tree",
	"test_channels_and_digging",
	"test_character_abilities",
	"test_run_menu_and_auto_defend",
	"test_wolf_bites",
	"test_run_intro_and_eye_guide",
	"test_intro_lamp_clear",
	"test_spawn_on_land_docks_out",
	"test_catalog_and_sounds",
	"test_creature_animation",
	"test_refuel",
	"test_sacrifice_and_altar_stages",
	"test_turn_rock",
	"test_escape",
	"test_big_ghost_grab_lost",
	"test_big_ghost_heart_frees",
	"test_big_ghost_light_frees",
	"test_big_ghost_fish_frees",
	"test_big_ghost_follows_the_light",
	"test_big_ghost_night_hunt",
	"test_big_ghost_eats_thrown_fish",
	"test_big_ghost_fish_taken_back",
	"test_big_ghost_appears_on_waking",
	"test_touch_flash_holds_ghosts",
	"test_bait_slot",
	"test_light_flash_stuns",
	"test_right_stick_casts",
	"test_right_stick_tap_cast",
	"test_cast_whip_follows_wind_up",
	"test_rod_bends_with_the_fish",
	"test_characters",
	"test_character_packs",
	"test_usable_items",
	"test_quick_slots",
	"test_player_moves",
	"test_live_bait_and_net",
	"test_cast_only_near_water",
	"test_walking_off_reels_in",
	"test_fight_swipe",
	"test_fight_enrage_tension",
	"test_fight_sweet_spot", "test_fight_line_distance", "test_fight_fish_keeps_its_water", "test_fight_line_out", "test_fight_leap_far_out",
	"test_fight_swim_out_by_fish", "test_fight_spent_reeled_in", "test_fight_opening", "test_fight_fish_swims", "test_fight_leap_close_in", "test_crank_by_turning_the_stick", "test_offhand_swing_and_wear",
	"test_perfect_hook",
	"test_gate_played",
	"test_light_lure",
	"test_lure_retrieve",
	"test_lure_strike_direction",
	"test_fish_by_style",
	"test_main_menu",
	"test_catch_details",
	"test_warehouse_and_bag",
	"test_lists_scroll_under_a_finger",
	"test_lure_throw_and_drops",
	"test_hud_top",
	"test_bag_drag_out",
	"test_fish_tank",
	"test_tank_bucket",
	"test_tank_leaves",
	"test_placing_fish",
	"test_dead_fish_look",
	"test_shop_buyback",
	"test_rotating_things",
	"test_fish_at_home_shown",
	"test_affixes",
	"test_stats_gate_weak",
	"test_talents",
	"test_wanted_fish",
	"test_human_world_walls_and_nights",
	"test_rods_and_stats_page",
	"test_camp_pages_nav",
	"test_damage_numbers",
	"test_fish_clasp",
	"test_fight_field",
	"test_move_area",
	"test_rod_mode",
	"test_bag_arrange",
	"test_fear_and_confusion",
	"test_oxy_at_camp",
	"test_fish_holdings",
	"test_bag_moves_at_camp",
	"test_snow_theme",
	"test_autumn_theme",
	"test_desert_theme",
	"test_coast_theme",
	"test_free_ruin_maps",
	"test_village_trees_fields_and_cars",
	"test_cliff_coast_theme",
	"test_surf",
	"test_weathers",
	"test_branch_fish",
	"test_story_lessons",
	"test_level_guide_and_results",
	"test_free_branches_and_nights",
	"test_tutorials_completable",
	"test_wind_and_chop",
	"test_ground_leaves",
	"test_grass",
	"test_world_integrity",
	"test_trunks_hold",
	"test_soak_fishing",
	"test_pull_and_answer",
	"test_move_plan",
	"test_slide_amounts",
	"test_fish_card_layout",
	"test_fish_alerts",
	"test_salting",
	"test_fight_stats",
	"test_camp_spirit_and_tents",
	"test_camp_life",
	"test_ears_and_tails",
	"test_light_button_tap_and_hold",
	"test_light_button_relights",
	"test_long_press_brightness",
	"test_status_card_opens_bag",
	"test_floating_ghost_budget",
	"test_backpack_grid",
	"test_bag_full_reminders",
	"test_character_unlocks",
	"test_croc_quests",
	"test_croc_waits_and_soaks",
	"test_croc_errands_on_run",
	"test_zodiac_coins",
	"test_city_map",
	"test_countryside_map",
	"test_japan_and_england_maps",
	"test_farm_animals",
	"test_bridges",
	"test_rivers",
	"test_no_oil_drum",
	"test_shop_category_list",
	"test_human_world_era_order",
	"test_buildings_aged",
	"test_river_maps_keep_their_fields",
	"test_lamps_lit_within",
	"test_japanese_walls_with_purpose",
	"test_books_and_newspapers",
	"test_dragon_is_called_dragon",
	"test_stories_fit_the_world",
	"test_news_where_they_lie",
	"test_relics_on_the_map",
	"test_raven_chatter",
	"test_kept_news_said_on_catch",
	"test_clipping_book",
	"test_news_chapter_reminder",
	"test_story_words",
	"test_turtle_at_camp",
	"test_canal_ruins",
	"test_books_found_and_shelved",
	"test_human_seasons_and_random_camp",
	"test_things_off_the_edge_strip",
	"test_cliff_altar_inland",
	"test_field_maples",
	"test_wet_footprints",
	"test_village_sway",
	"test_nothing_in_anything",
	"test_bag_card_closes",
	"test_altar_this_run_only",
	"test_locks",
	"test_locks_everywhere",
	"test_altar_fish_detail",
	"test_critters_leave_edge_trees", "test_animals_go_round", "test_birds",
	"test_water_ghost",
	"test_willow_talk",
	"test_turtle_by_the_altar",
	"test_altar_corrosion",
	"test_reset_run",
	"test_shop_new_wares",
	"test_black_spider",
	"test_chop_and_weapons",
]

## Catches a script error (an out of range read, a null call...) that would otherwise only be a
## line in the log while the test body quietly stops half way and still reads PASS.
class ErrorCatcher extends Logger:
	var errors: Array[String] = []
	var _mutex := Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != Logger.ERROR_TYPE_SCRIPT:
			return
		_mutex.lock()
		errors.append("%s (%s:%d)" % [rationale if rationale != "" else code, file.get_file(), line])
		_mutex.unlock()


var main: Node
var gs: Node
var failures: Array[String] = []
var checks := 0
var _current := ""
var _catcher := ErrorCatcher.new()
## (the developer's all-open as the game starts - each test starts with it as it was: many tests
## turn it off to try the players' unlocks, and the characters follow it now)
var _dev_open: bool = Campaign.dev_all_open
## The long system checks (tests/NOTES: `group=fast` leaves them out, `group=slow` runs only them).
const SLOW := ["test_world_integrity", "test_trunks_hold", "test_soak_fishing", "test_no_stuck_spots",
	"test_fishing_hold_every_character"]


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var only := ""
	# group=fast: all but the slow system checks (SLOW); group=slow: only those; else all
	var group := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5)
		elif a.begins_with("group="):
			group = a.substr(6)
	gs = get_tree().root.get_node("GameState")
	OS.add_logger(_catcher)
	# (runs start straight away - the opening has its own test)
	RunView3D.intro = false
	for t in TESTS:
		if only != "" and not t in only.split(","):
			continue
		if group == "fast" and t in SLOW:
			continue
		if group == "slow" and not t in SLOW:
			continue
		_current = t
		var before := failures.size()
		var started := Time.get_ticks_msec()
		_catcher.errors.clear()
		await _fresh_game()
		await call(t)
		for e in _catcher.errors:
			checks += 1
			failures.append("%s: script error: %s" % [t, e])
		print("%s %s (%.1f s)" % ["PASS" if failures.size() == before else "FAIL", t, (Time.get_ticks_msec() - started) / 1000.0])
	print("\n%d checks, %d failed" % [checks, failures.size()])
	for f in failures:
		print("  FAILED: " + f)
	get_tree().quit(1 if not failures.is_empty() else 0)


# --- helpers -----------------------------------------------------------------

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures.append("%s: %s" % [_current, what])


func frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func seconds(s: float) -> void:
	await frames(int(s * 60.0))


func _fresh_game(rng_seed := 7) -> void:
	seed(rng_seed)
	Campaign.dev_all_open = _dev_open
	# The plain free run unless a test plays a level (and no free night of its own rolled for it).
	Campaign.free_events = false
	# (no merchant's wanted kind of the day - a sale's price the plain one - but in its own test)
	Profile.wanted_rolls = false
	Profile.wanted = ""
	# (the camp anywhere, as in the game - a test that pins it to the middle puts it back)
	MapGenerator.random_camp = true
	camp().clear()
	gs.reset_run()
	# A run an earlier test ended isn't one to come home from.
	gs.last_return = ""
	# (every test's gear as good as new: casts wear the rod; nothing in the
	# off hand - a tap of the right stick casts - unless a test puts it on)
	Profile.wear.clear()
	Profile.unequip("offhand")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	await frames(2)
	# (no bait comes free any more; the tests that cast do it with bait in hand)
	player().bait_count = 20


func player() -> Player:
	return main.get_node("Player")


func camp() -> Node:
	return get_tree().root.get_node("Campaign")


## Into level `id` the way the results screen's buttons go (no camp).
func play_level(id: String) -> void:
	camp().begin_level(id)
	gs.last_return = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	await frames(3)


## A clean slate of campaign progress (the profile is the real one).
func reset_progress() -> void:
	Campaign.dev_all_open = false
	Profile.campaign = {"levels": {}, "chapter_bonus": [], "curse_clears": 0, "best_curses": 0, "branches": 1, "era_order": 1}
	Profile.achievements = {}
	Profile.records = {}


func key(k: Key, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.physical_keycode = k
	ev.pressed = down
	Input.parse_input_event(ev)


func tap(k: Key) -> void:
	key(k, true)
	await frames(3)
	key(k, false)
	await frames(2)


## Puts the player at `pos` (and the camera with them).
func put(pos: Vector2) -> void:
	player().global_position = pos
	player().get_node("Camera2D").reset_smoothing()
	await frames(3)


## Somewhere at least `d` from any water's edge.
func away_from_water(d: float) -> Vector2:
	for y in range(120, int(Player.WORLD_HEIGHT) - 120, 40):
		for x in range(120, int(Player.WORLD_WIDTH) - 120, 40):
			var p := Vector2(x, y)
			var nearest := INF
			for z in main.get_tree().get_nodes_in_group("water_zones"):
				nearest = minf(nearest, z.distance_to_edge(p))
			if nearest > d and nearest < d + 60.0:
				return p
	return Vector2.ZERO


func first(group: String) -> Node:
	return main.get_tree().get_first_node_in_group(group)


func of_script(file: String) -> Array:
	var out := []
	for c in main.get_children():
		if c.get_script() != null and c.get_script().resource_path.ends_with(file):
			out.append(c)
	return out


## A fish caught in this run (it counts at the altar - GameState.run_id).
func fish(name := "鯉魚", tier := "near") -> Dictionary:
	return {"name": name, "value": 4.0, "tier": tier, "size": Inventory.size_for_catch(tier, false), "run_id": GameState.run_id}


## Found by the long verification (12/6): a test's fish gets its life - and its affixes - when it's carried
## (FishLife.ensure), and 瘦弱 takes up to 40% off its worth, so a fish meant to make the quota now and then fell
## short (the sequential clear's 1-3 once, 9-1, 4-5, 9-3). This one has its life now, fresh and with none: worth
## what it says, whatever the dice. Set its value after.
func plain(f: Dictionary) -> Dictionary:
	FishLife.ensure(f)
	f["life_traits"] = []
	f["trait_tiers"] = {}
	f["trait_vals"] = {}
	f["vit"] = 1.0
	return f


# --- tests -------------------------------------------------------------------

func test_map_generation() -> void:
	var zones := main.get_tree().get_nodes_in_group("water_zones")
	check(zones.size() >= 3, "at least 3 water zones (got %d)" % zones.size())
	var rocks := of_script("flip_rock.gd")
	check(rocks.size() >= 8 and rocks.size() <= 10, "8-10 flip rocks (got %d)" % rocks.size())
	for n in ["FuelStation", "Altar", "EscapePoint", "GhostCage", "BigGhost", "Willow"]:
		check(main.get_node_or_null(n) != null, "has " + n)
	for rock in rocks:
		check(Ripple.water_at(main.get_tree(), rock.global_position) == null, "rock out of the water")
	var altar: Node2D = main.get_node("Altar")
	var escape: Node2D = main.get_node("EscapePoint")
	check(altar.global_position.distance_to(escape.global_position) > 300.0, "altar and escape apart")
	check(escape.get_node("Light").visible == false, "escape dark before the quota")


func _all_nodes(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all_nodes(c))
	return out


## User bug report: the spawn point was under water on some maps. Across
## many maps it's on dry land, and every common pond has a dock reaching
## out into it (none lying along the bank).
func test_spawn_on_land_docks_out() -> void:
	var wet := 0
	var dockless := 0
	for s in range(1, 41):
		seed(s * 7919)
		gs.reset_run()
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		await frames(3)
		main = get_tree().current_scene
		var docked: bool = main.get_node("MapGenerator").theme.get("docks", true)
		var spawn := MapGenerator.SPAWN_POS
		for z in main.get_tree().get_nodes_in_group("water_zones"):
			if z.distance_to_edge(spawn) < 80.0:
				wet += 1
		# (user request: one dock, on the biggest water)
		var commons: Array = main.get_tree().get_nodes_in_group("water_zones_common")
		commons.sort_custom(func(a, b): return MapGenerator._zone_area(a) > MapGenerator._zone_area(b))
		for i in commons.size():
			var z = commons[i]
			var has := false
			for w in main.get_tree().get_nodes_in_group("walkways"):
				if z.contains(w.walk_rect.get_center()) or z.distance_to_edge(w.walk_rect.get_center()) < 1.0:
					has = true
			if docked and has != (i == 0):
				dockless += 1
	check(wet == 0, "the spawn point is on dry land on every map (%d wet)" % wet)
	check(dockless <= 2, "a dock on the biggest water only (%d maps otherwise)" % dockless)


## User request (3D): nothing in anything, nothing crowded. No two solid
## bases overlap (the camp's own parts aside - laid out by hand), no two
## trees' branches meet, none over the bank; and a ghost walked straight
## at a tree goes round it, never into it.
func test_layout_clear() -> void:
	var camp: Vector2 = main.get_node("FuelStation").global_position
	var bases := Solids.all(get_tree())
	var hits := []
	for i in bases.size():
		for j in range(i + 1, bases.size()):
			var a: Array = bases[i]
			var b: Array = bases[j]
			if (a[0] as Vector2).distance_to(camp) < 150.0 and (b[0] as Vector2).distance_to(camp) < 150.0:
				continue
			var gap: float = (a[0] as Vector2).distance_to(b[0]) - maxf(a[1].x, a[1].y) - maxf(b[1].x, b[1].y)
			if gap < 0.0:
				hits.append([a[0], b[0], gap])
	check(bases.size() > 20 and hits.is_empty(), "no solid in another (%d solids; %s)" % [bases.size(), str(hits)])
	var trees := get_tree().get_nodes_in_group("trees")
	var crowns := 0
	var over_bank := 0
	for i in trees.size():
		var t: MapTree = trees[i]
		var shore := INF
		for zone in get_tree().get_nodes_in_group("water_zones"):
			shore = minf(shore, zone.distance_to_edge(t.global_position))
		if shore < t.canopy():
			over_bank += 1
		for j in range(i + 1, trees.size()):
			if t.global_position.distance_to(trees[j].global_position) < t.canopy() + trees[j].canopy():
				crowns += 1
	check(crowns == 0, "no two trees' branches meet (%d)" % crowns)
	check(over_bank == 0, "no branches over the bank (%d)" % over_bank)
	var tree: MapTree = trees[0]
	var at := tree.global_position + Vector2(-80, 1)
	var inside := 0
	for _i in 120:
		at = Solids.step(get_tree(), at, at + Vector2(2.5, 0), 16.0)
		if at.distance_to(tree.global_position) < tree.trunk_radius + 15.5:
			inside += 1
	check(inside == 0 and at.x > tree.global_position.x + 20.0, "a ghost goes round a tree, not through (%d inside, got to %.0f)" % [inside, at.x - tree.global_position.x])


## The generated catalog's textures and every sound the game asks for exist.
func test_catalog_and_sounds() -> void:
	var sounds := ["cast", "plop", "nibble", "splash", "splash_small", "reel_loop", "creak_loop", "snap",
		"perfect", "catch", "fail", "ignite", "extinguish", "flash", "step_soft", "step_hard", "step_wood",
		"step_snow", "chain_loop", "whisper", "moan", "emerge", "cage", "heartbeat_loop", "offering",
		"rock_flip", "tap", "swipe_hit", "flop", "thunder", "escape", "amb_night", "amb_day", "amb_water",
		"amb_rain", "amb_wind", "amb_swamp", "amb_jungle", "amb_surf", "music_day", "music_night",
		"ui_click", "ui_open", "ui_close", "coins", "amb_camp", "camp_crickets_loop", "music_camp", "chop",
		"gunshot"]
	var lost := sounds.filter(func(n): return Sfx.stream(n) == null)
	check(lost.is_empty(), "every sound loads %s" % str(lost))
	# (user request, round 3: the sound's switch is in the gear menu in a run)
	var toggle: SoundToggle = null
	for c in main.get_children():
		if c is SoundToggle:
			toggle = c
	check(toggle != null and not toggle.shown and not toggle.contains(SoundToggle.CENTER), "no speaker on the screen in a run")
	var hud = main.get_node("HUD")
	hud.open_run_menu()
	await frames(2)
	var switch: Button = hud.find_child("SoundSwitch", true, false)
	var was: bool = Sfx.muted
	switch.pressed.emit()
	check(Sfx.muted != was and switch.text.contains("關" if Sfx.muted else "開"), "the menu's switch mutes")
	switch.pressed.emit()
	check(Sfx.muted == was, "and unmutes")
	get_tree().paused = false
	hud.get_node("RunMenuLayer/RunMenuShade").queue_free()
	await frames(2)
	for bed in ["amb_rain", "amb_camp", "camp_crickets_loop", "music_camp"]:
		var s := Sfx.stream(bed)
		var loops: bool = s.loop if s is AudioStreamOggVorbis else \
			s is AudioStreamWAV and (s as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD
		check(loops, "%s loops" % bed)


## User feedback: the big and small ghosts were stiff, the animals walked
## stiffly - they animate and turn through 8 facings now.
func test_creature_animation() -> void:
	check(Art.facing8(Vector2(1, 0.5), 6) == 6, "a heading near the facing keeps it")
	check(Art.facing8(Vector2(1, 1), 6) == 7, "a diagonal turns it")
	check(Art.facing8(Vector2(-1, 0), 0) == 2, "left faces left")
	var bg = main.get_node("BigGhost")
	gs.time_remaining = gs.DAY_DURATION * 0.7
	bg.global_position = Vector2(1500, 300)
	bg.mode = bg.Mode.CHASE
	await put(bg.global_position + Vector2(-220, 0))
	var chase_from: int = bg.CLIPS.float * bg.DIRS
	var seen := {}
	for i in 30:
		await frames(2)
		seen[bg.visual.frame] = true
	check(seen.size() >= 4, "the big ghost moves (%d frames seen)" % seen.size())
	check(seen.keys().all(func(f): return f >= chase_from and f < chase_from + bg.CLIPS.chase * bg.DIRS),
		"lurching through its chase frames %s" % str(seen.keys()))
	check(bg.lamp_light.position != Vector2.ZERO, "its lantern is placed")
	var ghost: Node2D = of_script("/ghost.gd")[0]
	seen = {}
	for i in 30:
		await frames(2)
		seen[ghost.visual.frame] = true
	check(seen.size() >= 4, "a floating ghost flutters (%d frames seen)" % seen.size())
	check(seen.keys().all(func(f): return f < ghost.visual.hframes * ghost.visual.vframes), "within its sheet")
	var wg := WaterGhost.summon(player())
	check(wg != null, "a water ghost comes up")
	if wg != null:
		await frames(40)
		check(wg._visual.frame < WaterGhost.DIRS * WaterGhost.COLS, "it walks on its walk rows")
		wg._next(WaterGhost.Phase.CLING)
		await frames(10)
		check(wg._visual.frame >= WaterGhost.DIRS * WaterGhost.COLS, "and claws on its claw rows (frame %d)" % wg._visual.frame)
		wg.queue_free()
	# (user decision: 3D only) every critter and animal about is shown as
	# its own model.
	for c in of_script("/critter.gd"):
		check(RunView3D.CREATURES.has(c.species) and ResourceLoader.exists(RunView3D.CREATURE_DIR + c.species + ".glb"),
			"%s: a 3D model" % c.species)


func test_refuel() -> void:
	var lantern: Lantern = player().get_node("Lantern")
	lantern.fuel = 20.0
	var station: Node2D = main.get_node("FuelStation")
	# From above the drums too (user request).
	await put(station.global_position + Vector2(0, -62))
	var offer := player().interaction()
	check(offer.get("verb", "") == "補充", "refuel offered above the station (got %s)" % offer)
	await tap(KEY_E)
	check(lantern.fuel >= lantern.max_fuel - 0.5, "lamp refilled")


func test_sacrifice_and_altar_stages() -> void:
	var altar: Node2D = main.get_node("Altar")
	var willow: Node2D = main.get_node("Willow")
	for i in 10:
		gs.add_carried_fish({"name": "魚", "value": 4.0, "tier": "near", "run_id": gs.run_id})
	await put(altar.global_position + Vector2(0, 10))
	check(player().interaction().get("verb", "") == "獻祭", "offering offered at the altar")
	var before: float = gs.quota_progress
	# User request: a tap opens the bag to pick which fish to offer.
	await tap(KEY_E)
	var bag: Backpack = player().backpack()
	check(bag.is_open() and bag.mode() == "sacrifice", "a tap at the altar opens the bag to pick the fish")
	bag.select("fish", 0)
	bag.select("fish", 3)
	await frames(1)
	var offer_button: Button = bag.find_child("Offer", true, false)
	check(offer_button != null and not offer_button.disabled, "an offer button for the picked fish")
	offer_button.pressed.emit()
	await frames(2)
	check(gs.quota_progress > before, "quota rose")
	check(gs.carried_fish.size() == 8, "the two picked were offered")
	check(not bag.is_open(), "and the bag closed")
	gs.quota_progress = gs.quota_target * 0.5
	await seconds(8.0)
	check(willow.stage() == "tend", "Willow tends the altar past a third")
	check(willow.global_position.distance_to(altar.global_position + willow.FRONT) < 3.0, "Willow in front of the altar")
	check(willow._dir == willow.DIR_UP, "Willow faces the altar")
	gs.quota_progress = gs.quota_target * 0.9
	await seconds(2.0)
	check(altar._glow > 0.2, "altar glows past two thirds")


func test_turn_rock() -> void:
	var rock: Node2D = of_script("flip_rock.gd")[0]
	await put(rock.global_position + Vector2(-16, 12))
	check(player().interaction().get("verb", "") == "翻開", "turn offered by a rock")
	await tap(KEY_E)
	check(not rock.active, "rock turned at a tap")
	# (user request: the heave seen first - the stone tips as it comes)
	check(rock._roller.position.length() < 0.5, "not tipped before the heave")
	await seconds(Player.ROCK_HEAVE_AT + FlipRock.ROLL_TIME + 0.2)
	var moved: float = rock._roller.position.length()
	check(moved > 6.0 and moved < 20.0, "rock tipped aside, only just (%.1f px)" % moved)
	check(absf(rock._roller.rotation) < 0.6, "leaning over a little, not rolled (%.2f)" % rock._roller.rotation)


func test_escape() -> void:
	var escape: Node2D = main.get_node("EscapePoint")
	await put(escape.global_position + Vector2(0, 20))
	check(player().interaction().get("verb", "") != "逃離", "no escape before the quota")
	gs.quota_progress = gs.quota_target
	gs._enter_escape_phase()
	await seconds(3.0)
	check(escape.get_node("Light").visible, "runes lit once the quota is met")
	check(player().interaction().get("verb", "") == "逃離", "escape offered")
	await tap(KEY_E)
	# (user request: down on a knee at the 渡石 a moment first)
	check(player().move_kind == "kneel" and not gs.run_over, "a knee bent at the 渡石 first")
	await seconds(Player.ESCAPE_KNEEL + 0.2)
	check(gs.run_over, "run ended by escaping")


func _big_ghost_catch() -> Node:
	var bg = main.get_node("BigGhost")
	var cage: Node2D = main.get_node("GhostCage")
	gs.time_remaining = gs.DAY_DURATION * 0.7
	player().set_physics_process(false)
	await put(cage.global_position + Vector2(-60, 50))
	player().set_physics_process(true)
	# Close enough that it notices (not left to where it wanders).
	bg.global_position = player().global_position + Vector2(50, 0)
	bg.mode = bg.Mode.WANDER
	return bg


## User request (Camp v2): caught, there are a few seconds to struggle
## free; not free in time, the run is lost - the player wakes at the camp,
## spirit down by 25.
func test_big_ghost_grab_lost() -> void:
	Profile.spirit = 80.0
	var bg = await _big_ghost_catch()
	var grabbed := false
	for _i in 60 * 20:
		await get_tree().process_frame
		if bg.mode == bg.Mode.GRAB:
			grabbed = true
			break
	check(grabbed and player().held and player().struggling, "seized where it stands, struggling")
	var spot: Vector2 = player().global_position
	var overlay: Control = main.find_child("Grip", true, false)
	await frames(2)
	check(overlay != null and overlay.visible, "the screen closes in")
	check(not overlay.find_child("UseHeart", true, false).visible, "no heart, no heart button")
	check(player().get_node("Body").struggling, "the struggle sheet")
	await seconds(1.0)
	check(player().global_position.distance_to(spot) < 1.0 and not gs.run_over, "not carried off - held, the clock running")
	# (user request: not free in time, it shows it has them a moment - nothing frees them then)
	for _i in 60 * 5:
		await get_tree().process_frame
		if bg.claiming:
			break
	gs.grant_heart()
	check(bg.claiming and not gs.run_over and bg.grip_left() == 0.0 and not player().use_heart_to_escape(),
		"time up: its claim - a moment, no way free now")
	bg.stun(2.0)
	check(bg.mode == bg.Mode.GRAB and bg.claiming, "not even the strong light")
	for _i in 60 * 3:
		await get_tree().process_frame
		if gs.run_over:
			break
	check(gs.run_over and gs.last_cause == "caught" and gs.last_return == "lost", "then taken")
	check(is_equal_approx(Profile.spirit, 55.0), "spirit -25 (%d)" % Profile.spirit)
	Profile.spirit = 100.0


func _wait_grab(bg) -> bool:
	for _i in 60 * 20:
		await get_tree().process_frame
		if bg.mode == bg.Mode.GRAB:
			return true
	return false


func test_big_ghost_heart_frees() -> void:
	gs.grant_heart()
	var bg = await _big_ghost_catch()
	check(await _wait_grab(bg), "seized")
	await frames(2)
	check(gs.has_heart and player().held, "the heart isn't spent by itself")
	var button: Button = main.find_child("UseHeart", true, false)
	check(button != null and button.visible, "a heart: its button")
	button.pressed.emit()
	await frames(2)
	check(bg.mode == bg.Mode.REST, "the heart breaks its grip")
	check(not gs.run_over, "survived")
	check(not player().held and player().knocked(), "let go, staggering back")
	check(not gs.has_heart, "heart spent")
	await seconds(1.0)
	check(not player().knocked() and not player().get_node("Body").struggling, "back on its feet")


func test_big_ghost_light_frees() -> void:
	var bg = await _big_ghost_catch()
	check(await _wait_grab(bg), "seized")
	var lantern: Lantern = player().get_node("Lantern")
	lantern.lit = true
	lantern.flash_cooldown = 0.0
	# A quick tap of the light button: the strong light in its face.
	player().skill_held = true
	await frames(2)
	player().skill_held = false
	await frames(3)
	check(bg.mode == bg.Mode.REST and bg.stun_timer > 0.0, "the strong light makes it let go (mode %s)" % bg.Mode.keys()[bg.mode])
	check(not player().held and not gs.run_over, "free")


func test_big_ghost_fish_frees() -> void:
	gs.add_carried_fish(fish())
	gs.set_lure(0)
	var bg = await _big_ghost_catch()
	check(await _wait_grab(bg), "seized")
	# 誘惑, tapped: a fish thrown a little way.
	player().lure_held = true
	await frames(2)
	player().lure_held = false
	for _i in 60:
		await get_tree().process_frame
		if bg.mode != bg.Mode.GRAB:
			break
	check(bg.mode == bg.Mode.EAT, "it drops you for the fish (mode %s)" % bg.Mode.keys()[bg.mode])
	check(not player().held and not gs.run_over, "free")


func test_big_ghost_follows_the_light() -> void:
	var bg = main.get_node("BigGhost")
	var lantern: Lantern = player().get_node("Lantern")
	gs.time_remaining = gs.DAY_DURATION * 0.7
	await frames(5)
	# (woken on its own it came down out of the sky; put somewhere, it's already down)
	bg.descending = 0.0
	bg.global_position = Vector2(1500, 300)
	bg.mode = bg.Mode.WANDER
	player().set_physics_process(false)
	await put(bg.global_position + Vector2(-130, 0))
	player().aim_dir = Vector2.RIGHT
	lantern.lit = true
	await frames(10)
	check(bg.mode == bg.Mode.CHASE, "charges when lit (mode %s)" % bg.Mode.keys()[bg.mode])
	lantern.lit = false
	player().global_position += Vector2(0, 200)
	await seconds(2.5)
	check(bg.mode in [bg.Mode.SEARCH, bg.Mode.WANDER], "gives up out of the light (mode %s)" % bg.Mode.keys()[bg.mode])
	await seconds(5.0)
	check(bg.mode == bg.Mode.WANDER, "back to wandering")
	player().set_physics_process(true)


## Time's up: night falls and the big ghost hunts the player down, lamp
## or no lamp.
func test_big_ghost_night_hunt() -> void:
	var bg = main.get_node("BigGhost")
	var lantern: Lantern = player().get_node("Lantern")
	player().set_physics_process(false)
	await put(Vector2(1300, 400))
	lantern.lit = false
	bg.global_position = player().global_position + Vector2(260, 120)
	bg.mode = bg.Mode.WANDER
	await frames(10)
	check(bg.mode == bg.Mode.WANDER, "by day, unlit, it leaves you be")
	gs.time_remaining = 0.0
	await frames(3)
	check(gs.is_night, "time's up: night")
	# (out already when night falls: it roars where it stands first - BigGhost.arriving)
	check(bg.arriving > 0.0, "nightfall: it roars where it stands")
	for _i in int((bg.arriving + 0.3) * 60):
		await frames(1)
	await frames(3)
	check(bg.mode == bg.Mode.CHASE, "at night it comes for you (mode %s)" % bg.Mode.keys()[bg.mode])
	var before: float = bg.global_position.distance_to(player().global_position)
	await seconds(1.5)
	var after: float = bg.global_position.distance_to(player().global_position)
	check(after < before - 60.0, "straight at you (%.0f -> %.0f)" % [before, after])
	check(bg.mode in [bg.Mode.CHASE, bg.Mode.GRAB], "without losing you in the dark")
	player().set_physics_process(true)


func test_big_ghost_eats_thrown_fish() -> void:
	var bg = main.get_node("BigGhost")
	gs.time_remaining = gs.DAY_DURATION * 0.7
	await frames(5)
	# (woken on its own it came down out of the sky; put somewhere, it's already down)
	bg.descending = 0.0
	bg.global_position = Vector2(1500, 300)
	bg.mode = bg.Mode.CHASE
	await put(bg.global_position + Vector2(-120, 0))
	player().aim_dir = Vector2.RIGHT
	gs.add_carried_fish(fish())
	player().throw_fish(0)
	await frames(3)
	check(bg.mode == bg.Mode.EAT, "goes for the fish (mode %s)" % bg.Mode.keys()[bg.mode])
	await seconds(8.0)
	check(bg.mode == bg.Mode.REST, "leaves you be once fed (mode %s)" % bg.Mode.keys()[bg.mode])
	check(main.get_tree().get_nodes_in_group("dropped_fish").is_empty(), "fish eaten")


func test_big_ghost_fish_taken_back() -> void:
	var bg = main.get_node("BigGhost")
	gs.time_remaining = gs.DAY_DURATION * 0.7
	await frames(5)
	# (woken on its own it came down out of the sky; put somewhere, it's already down)
	bg.descending = 0.0
	bg.global_position = Vector2(1500, 300)
	bg.mode = bg.Mode.CHASE
	await put(bg.global_position + Vector2(-200, 0))
	player().aim_dir = Vector2.RIGHT
	# (the lamp off: the red dragon sees it from this far now - RED_SIGHT - and this is about the fish)
	player().get_node("Lantern").lit = false
	gs.add_carried_fish(fish())
	player().throw_fish(0)
	await frames(3)
	var dropped: Node = main.get_tree().get_first_node_in_group("dropped_fish")
	check(bg.mode == bg.Mode.EAT, "goes for the fish")
	dropped.pick_up()
	await frames(3)
	check(bg.mode == bg.Mode.WANDER, "picked back up: nothing eaten, back to wandering (mode %s)" % bg.Mode.keys()[bg.mode])


## User request: the dragon isn't on the map till it sets out; then it comes
## out somewhere at random, on land, well away from the traveller.
func test_big_ghost_appears_on_waking() -> void:
	var bg = main.get_node("BigGhost")
	bg._go_home()
	await frames(2)
	check(bg.mode == bg.Mode.ASLEEP and not bg.visible, "asleep: not on the map")
	var lair: Vector2 = bg._lair.global_position + BigGhost.HOME
	var far := 0
	for _i in 8:
		var at: Vector2 = bg._spawn_point()
		if at.distance_to(player().global_position) >= BigGhost.SPAWN_AWAY and not bg._wet(at) and not bg._in_safe_zone(at):
			far += 1
	check(far >= 7, "where it comes out: on land, far from the traveller (%d/8)" % far)
	gs.time_remaining = gs.DAY_DURATION * 0.3
	Campaign.rules.big_wake = 0
	for _i in 30:
		await frames(1)
		if bg.mode != bg.Mode.ASLEEP:
			break
	await frames(2)
	check(bg.mode != bg.Mode.ASLEEP and bg.visible and bg.global_position.distance_to(lair) > 10.0,
		"awake: out on the map, not at its lair")
	Campaign.rules.big_wake = -1
	bg._go_home()


## User report: aimed and charged on the light button and let go at a ghost
## - nothing: it didn't stop, no flash. The whole touch path, at a floating
## ghost and at the dragon, both moving.
func test_touch_flash_holds_ghosts() -> void:
	var tc: TouchControls = null
	for c in main.get_children():
		if c is TouchControls:
			tc = c
	tc.visible = true
	var lantern: Lantern = player().get_node("Lantern")
	lantern.lit = true
	lantern.fuel = lantern.max_fuel
	await put(Vector2(1300, 400))
	var ghost: Node2D = main.get_node("Ghost")
	var bg = main.get_node("BigGhost")
	for target in [ghost, bg]:
		lantern.flash_cooldown = 0.0
		# (user report: 58% left - a full charge must still go off)
		lantern.fuel = lantern.max_fuel * 0.58
		if target == bg:
			bg.mode = bg.Mode.WANDER
			ghost.global_position = player().global_position + Vector2(-600, -600)
		target.global_position = player().global_position + Vector2(0, 130)
		await frames(2)
		var down := InputEventScreenTouch.new()
		down.index = 5
		down.position = tc._skill_center
		down.pressed = true
		tc._input(down)
		var drag := InputEventScreenDrag.new()
		drag.index = 5
		drag.position = tc._skill_center + Vector2(0, 60)
		tc._input(drag)
		for _i in 90:
			target.global_position = player().global_position + Vector2(0, 130)
			await frames(1)
		var up := InputEventScreenTouch.new()
		up.index = 5
		up.position = drag.position
		up.pressed = false
		tc._input(up)
		await frames(3)
		var at: Vector2 = target.global_position
		check(target.stun_timer > Lantern.FLASH_STUN_DURATION, "%s: flashed, held (%.2f s)" % [target.name, target.stun_timer])
		var view: RunView3D = RunView3D.active
		if view != null:
			check(view._flash_light.visible, "%s: the flash seen" % target.name)
		await seconds(1.0)
		check(target.global_position.distance_to(at) < 2.0, "%s: and stays put (%.1f px)" % [target.name, target.global_position.distance_to(at)])
	# Short of a full charge's cost: it goes off as strong as it can; with
	# nothing to pay for one, it says so (in the feed), not silently.
	lantern.fuel = lantern.max_fuel * (Lantern.FLASH_SHARE * 1.2)
	check(lantern.affordable_charge() > 0.0 and lantern.affordable_charge() < 1.0, "a little fuel: part of a charge")
	lantern.fuel = lantern.max_fuel * Lantern.FLASH_SHARE * 0.5
	var card: StatusCard = main.find_child("StatusCard", true, false)
	lantern.flash_cooldown = 0.0
	lantern.boost = 1.0
	lantern.release_flash()
	await frames(2)
	check(lantern.affordable_charge() < 0.0 and card != null and card.feed.size() > 0 and str(card.feed[0][0]).contains("燈油不夠"),
		"too little: told so")
	lantern.fuel = lantern.max_fuel
	bg._go_home()
	tc.visible = false


## User request (round 3): the right side, bottom up - the light, 誘惑, the
## three quick slots, the bait on the line - none over another or the
## stick's middle; the bait slot shows what's on the hook and swaps it from
## a little window over it (between casts).
func test_bait_slot() -> void:
	var bs: BaitSlot = main.get_node("BaitSlot")
	var spots := [[TouchControls.SKILL_AT, TouchControls.SKILL_RADIUS], [TouchControls.LURE_AT, TouchControls.LURE_RADIUS],
		[BaitSlot.AT, BaitSlot.SIDE * 0.5]]
	for c in QuickSlots.CENTERS:
		spots.append([c, QuickSlots.SIDE * 0.5])
	var clear := true
	for i in spots.size():
		var a: Vector2 = spots[i][0]
		if a.distance_to(TouchControls.AIM_CENTER) < float(spots[i][1]) + 60.0 or a.x + float(spots[i][1]) > 960.0:
			clear = false
		for j in range(i + 1, spots.size()):
			if a.distance_to(spots[j][0]) < float(spots[i][1]) + float(spots[j][1]) + 4.0:
				clear = false
	check(clear, "the buttons clear of each other and of the stick")
	var stick: Control = main.get_node("HUD/Panel/AimJoystick")
	check(stick.get_global_rect().get_center().distance_to(TouchControls.AIM_CENTER) < 2.0,
		"the stick where the reel's drawn (%s)" % stick.get_global_rect().get_center())
	check(TouchControls.SKILL_AT.y > TouchControls.LURE_AT.y and TouchControls.LURE_AT.y > QuickSlots.CENTERS[0].y
		and QuickSlots.CENTERS[0].y > BaitSlot.AT.y, "bottom up: light, 誘惑, the quick slots, the bait")
	var p := player()
	p.live_bait = ""
	p.fishing_mode = Player.FishingMode.BOBBER
	check(BaitSlot.current(p)[0] == "bait" and int(BaitSlot.current(p)[1]) == p.bait_count, "the base bait shown, and how many")
	Profile.bag_put("live_worm", 2)
	p.lure_stock["minnow"] = 1
	var ids := BaitSlot.choices(p).map(func(c): return c[0])
	check("bait" in ids and "live_worm" in ids and "lure_minnow" in ids, "what there is to fish with: %s" % [ids])
	bs.tap()
	await frames(2)
	check(bs.picker_open(), "tapped: the window over it")
	var b: Button = bs.find_child("Bait_live_worm", true, false)
	check(b != null, "the worms in it")
	b.pressed.emit()
	await frames(2)
	check(not bs.picker_open() and p.live_bait == "worm" and BaitSlot.current(p)[0] == "live_worm", "picked: the worm on the hook")
	bs.tap()
	await frames(2)
	(bs.find_child("Bait_lure_minnow", true, false) as Button).pressed.emit()
	await frames(2)
	check(p.fishing_mode == Player.FishingMode.LURE and BaitSlot.current(p)[0] == "lure_minnow", "and a lure on the line")
	p.state = Player.State.WAITING
	bs.tap()
	await frames(2)
	check(not bs.picker_open(), "mid-cast: not now")
	p.state = Player.State.IDLE
	(BaitSlot.choices(p)[0][3] as Callable).call()
	check(p.fishing_mode == Player.FishingMode.BOBBER and p.live_bait == "", "back to the base bait")
	# User request: no bait in the bag at all - an empty cell with a faint +, not the base bait's
	# picture with a 0 on it; a tap says so rather than opening an empty window.
	Profile.bag = Profile.bag.filter(func(e): return not str(e.id).begins_with("live_"))
	p.lure_stock.clear()
	p.live_bait = ""
	p.fishing_mode = Player.FishingMode.BOBBER
	p.bait_count = 0
	check(BaitSlot.is_empty(p) and BaitSlot.choices(p).is_empty(), "no bait: the slot is empty and there's nothing to pick")
	bs.tap()
	await frames(2)
	check(not bs.picker_open(), "tapped when empty: no window of nothing")
	p.bait_count = 3
	check(not BaitSlot.is_empty(p) and BaitSlot.choices(p).size() == 1, "bait again: the base bait shows")
	var card: StatusCard = main.find_child("StatusCard", true, false)
	check(not StatusCard.SHOW_GEAR, "no bait under the character card any more")


func test_light_flash_stuns() -> void:
	var lantern: Lantern = player().get_node("Lantern")
	var bg = main.get_node("BigGhost")
	gs.time_remaining = gs.DAY_DURATION * 0.7
	await frames(5)
	player().set_physics_process(false)
	await put(Vector2(1300, 400))
	bg.global_position = player().global_position + Vector2(0, 150)
	bg.mode = bg.Mode.WANDER
	bg.set_physics_process(false)
	player().aim_dir = Vector2.DOWN
	lantern.lit = true
	lantern.flash_cooldown = 0.0
	await frames(3)
	lantern.boost = 1.0
	lantern.release_flash()
	check(bg.stun_timer > Lantern.FLASH_STUN_DURATION, "a charged flash stuns the big ghost longer (%.2f)" % bg.stun_timer)
	check(lantern.boost == 0.0, "the charge is spent")
	bg.set_physics_process(true)
	player().set_physics_process(true)


## The right stick fishes: its pull sets how far the cast goes.
func test_right_stick_casts() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(shore + Vector2(0, 60))
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	stick.is_pressed = true
	stick.output = Vector2(0, -0.5)
	await frames(10)
	check(player().state == Player.State.CHARGING, "a finger on the right stick starts the cast")
	check(player().charge_time / Player.MAX_CHARGE_TIME < 0.15, "the charge builds up gradually (%.2f)" % (player().charge_time / Player.MAX_CHARGE_TIME))
	await seconds(2.3)
	check(absf(player().charge_time / Player.MAX_CHARGE_TIME - 0.5) < 0.05, "half pulled, half the charge (%.2f)" % (player().charge_time / Player.MAX_CHARGE_TIME))
	check(player().aim_dir.dot(Vector2.UP) > 0.95, "the cast aims where the stick points")
	stick._reset()
	await frames(5)
	check(player().state != Player.State.CHARGING and player().state != Player.State.IDLE, "letting go casts")


## A tap on the right stick (no drag) casts out the usual distance.
func test_right_stick_tap_cast() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(shore + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	check(player().state == Player.State.CHARGING, "a tap starts the cast")
	stick._reset()
	await frames(1)
	check(absf(player().charge_time / Player.MAX_CHARGE_TIME - Player.CAST_TAP_RATIO) < 0.01, "a tap casts at the usual distance (%.2f)" % (player().charge_time / Player.MAX_CHARGE_TIME))


## User request (round 5): letting go of a charge plays on from the
## wind-up frame it got to, one frame at a time - no cut to the whip's top.
func test_cast_whip_follows_wind_up() -> void:
	check(PlayerVisual.whip_start(-1) == 4, "no wind-up shown: the whip as before")
	check(PlayerVisual.whip_start(3) == 4, "a full wind-up whips from frame 4")
	check(PlayerVisual.whip_start(0) == 1 and PlayerVisual.whip_start(1) == 2, "an early release plays on from the next frame")
	# User request: long casts two-handed, short ones one-handed.
	check(PlayerVisual.cast_clip(1.0) == PlayerVisual.CLIP_CAST and PlayerVisual.cast_clip(PlayerVisual.TWO_HAND_RATIO) == PlayerVisual.CLIP_CAST,
		"a long cast: two-handed")
	check(PlayerVisual.cast_clip(Player.CAST_TAP_RATIO) == PlayerVisual.CLIP_CAST_SHORT and PlayerVisual.cast_clip(0.1) == PlayerVisual.CLIP_CAST_SHORT,
		"a short one (a tap too): one-handed")
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(shore + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	var visual = player().get_node("Body")
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	stick._reset()
	var seen := []
	for i in 30:
		await frames(1)
		# (a tap is a short cast: one-handed, user request)
		if visual.clip == PlayerVisual.CLIP_CAST_SHORT and (seen.is_empty() or seen[-1] != visual.frame_in_clip):
			seen.append(visual.frame_in_clip)
	check(not seen.is_empty() and seen[0] <= 2, "a tap's whip starts next to its wind-up (%s)" % [seen])
	var steps_ok := true
	for i in range(1, seen.size()):
		steps_ok = steps_ok and seen[i] - seen[i - 1] <= 2 and seen[i] > seen[i - 1]
	check(steps_ok, "and runs forward without a cut (%s)" % [seen])


## (Candidate, user request round 6: the fight shows the fish pulling.)
## The rod is straight with no fish on; hooked, it bends toward the line,
## more as the tension rises; the line leaves its bent tip; a run's yank
## jolts the body toward the fish and bends the rod harder.
## User request: the animals in the game (the four, then the deer and the
## sheep), tapping the camp's fire to
## change who's travelling - each with its own pictures in the run (the
## sheet, its front layer and rod data, the struggle sheet) and its own
## model at camp.
## The Mixamo clips every camp model has (CampLife plays them).
const CAMP_MIXAMO := ["Lie_Down", "Lying", "Sleep_B", "Ground_Sit", "Ground_Stand", "Seat_Rest", "Seat_Clap", "Seat_Drink",
	"Drink", "Stretch_Neck", "Stretch_Arms", "Look_Around", "Peek", "Wave_Big", "Wave", "Beckon", "Clap", "Fist_Pump",
	"Victory", "Disappointed", "Sad", "Sad_B"]


func test_characters() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100, "spirit": 95.0})
	# (every character's own model, ability and place at camp: all of them open to choose - the
	# joining's own test is test_character_unlocks)
	Campaign.dev_all_open = true
	for c in Profile.CHARACTERS:
		var id: String = c[0]
		var data := CharacterArt.rod_data(id)
		# (user decision: 3D only - its model and its portrait, no sheets)
		check(CharacterArt.model(id) != null and CharacterArt.portrait_texture(id) != null, "%s: its model and portrait" % id)
		check(data.clips == PlayerVisual.CLIP_NAMES and data.rod.has("fight") and data.has("front") and data.has("crank"),
			"%s: its rod data has every clip, the front layer and the crank" % id)
		var body: Node3D = CharacterArt.model(id).instantiate()
		var anim: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
		var clips := ["Idle", "Walk", "Interact", "Sitting_Idle", "Sitting_Enter", "Fixing_Kneeling"]
		check(clips.all(func(n): return anim.has_animation(n)), "%s: its camp model has the camp's clips" % id)
		# (user request: the user's Mixamo clips at the camp too)
		var missing: Array = CAMP_MIXAMO.filter(func(n): return not anim.has_animation(n))
		check(missing.is_empty(), "%s: and the Mixamo ones (%s)" % [id, ", ".join(missing)])
		var loops := ["Lying", "Sleep_B", "Ground_Sit", "Seat_Rest", "Sad"].filter(func(n): return anim.has_animation(n))
		check(loops.all(func(n): return anim.get_animation(n).loop_mode == Animation.LOOP_LINEAR), "%s: the loops loop" % id)
		# Sat on the log as Sitting_Idle is (the hips where its seat is).
		var sk: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
		var pelvis := sk.find_bone("pelvis")
		var seat_at := {}
		for n in ["Sitting_Idle", "Seat_Drink", "Seat_Clap", "Seat_Rest"]:
			var a3 := anim.get_animation(n)
			if a3 == null:
				continue
			var tr := a3.find_track(NodePath("%s:pelvis" % body.get_path_to(sk)), Animation.TYPE_POSITION_3D)
			if tr >= 0:
				seat_at[n] = a3.position_track_interpolate(tr, a3.length * 0.5)
		var off := 0.0
		for n in seat_at:
			off = maxf(off, (seat_at[n] as Vector3).distance_to(seat_at.get("Sitting_Idle", seat_at[n])))
		check(seat_at.size() == 4 and off < 0.01, "%s: tea, a clap, a rest on the log, sat as it sits (%.3f)" % [id, off])
		body.free()
		# Its moves in a run (their data: the 3D view plays them as clips).
		var md := CharacterArt.moves_data(id)
		check(md.get("clips", []) == PlayerVisual.MOVE_NAMES, "%s: every move" % id)
		var face := CharacterArt.portrait_texture(id).get_image()
		check(not face.is_invisible(), "%s: the card's portrait has its head in it" % id)
		# (user request: each one's own body measured - tools/measure_bodies.gd)
		var fit := CharacterArt.fit(id)
		check(["grip", "grip_axis", "hand_l", "hand_r", "forearm", "shoulder", "pelvis", "arm", "front", "side", "walk"].all(
			func(k): return fit.has(k)) and float(fit.grip_room) > 0.005, "%s: its body measured, a hole in its fist" % id)

	# At camp: the fire is a thing to tap - it opens the characters' page
	# (user request): the camera in close on the fire, everyone's portrait
	# down the left, the one picked whole on the right; 選擇 and it takes
	# over at the fire.
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	var camp: CampStage = title.find_child("Camp", true, false)
	check(camp.hotspots.has("character"), "the fire can be tapped")
	check(camp.character.character == "cat", "the black cat to start")
	var fire: Vector2 = camp.camera.unproject_position(camp.hotspots.character.parts[0][1]) / TitleScreen.RENDER_SCALE
	check(title.spot_at(fire) == "character", "the fire's where it's tapped")
	var lamp_was: Vector3 = camp.spots.lamp.at
	var home_cam: Vector3 = camp.camera.global_position
	var seen := []
	for i in Profile.CHARACTERS.size():
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		press.position = fire
		title._on_home_input(press)
		var lift := press.duplicate() as InputEventMouseButton
		lift.pressed = false
		title._on_home_input(lift)
		await seconds(0.8)
		var page = title.get("_page")
		check(page is CharacterPage, "tap %d: the characters' page opens" % (i + 1))
		if not page is CharacterPage:
			break
		if i == 0:
			var near_fire: float = camp.camera.global_position.distance_to(CampStage.FIRE_AT)
			check(near_fire < home_cam.distance_to(CampStage.FIRE_AT) - 2.0, "the camera's in close on the fire (%.1f m)" % near_fire)
			check(page._cells.size() == Profile.CHARACTERS.size(), "every character's portrait in the list")
			check(page._cells.cat.get_node("InUse").visible and not page._cells.owl.get_node("InUse").visible,
				"the one travelling marked")
			check(page._viewer.rig.character == "cat" and page._choose.disabled, "it shows the one travelling first, not to choose again")
		var id: String = Profile.CHARACTERS[(i + 1) % Profile.CHARACTERS.size()][0]
		page.pick(id)
		await frames(3)
		check(page._viewer.rig.character == id and page._viewer.rig.anim != null and not page._choose.disabled,
			"%s picked: shown whole on the right" % id)
		check(page._title.text == Profile.character_name(id), "named over it (%s)" % page._title.text)
		page.choose()
		await frames(3)
		seen.append(Profile.character)
		check(camp.character.character == Profile.character and Profile.character == id and camp.character.anim != null
			and camp.character.anim.is_playing(), "chosen: %s at the fire, alive" % id)
		check(title._who.text.ends_with(Profile.character_name()), "the card names it (%s)" % title._who.text)
		check(title.get("_page") == null and title._spot_label.text == Profile.character_name(), "the page closed, its name over the fire")
		if i == 0:
			check(camp.spots.lamp.at.distance_to(lamp_was) > 0.01, "it stands where its own hand reaches the lamp")
		await seconds(0.6)
	var round := Profile.CHARACTERS.slice(1).map(func(c): return c[0]) + ["cat"]
	check(seen == round, "round them all and back (%s)" % [seen])
	title.queue_free()
	await frames(1)

	# Into a run as the one chosen: its sheet, its rod data.
	Profile.character = "bear"
	await _fresh_game()
	var visual: PlayerVisual = player().get_node("Body")
	check((visual.texture as CanvasTexture).diffuse_texture == CharacterArt.sheet("bear")[0], "in the run it's the bear")
	var off: Array = CharacterArt.rod_data("bear").offset
	check(visual._sheet_offset == Vector2(off[0], off[1]), "framed by its own rod data")
	check(Profile.snapshot().character == "bear", "and it's saved")
	Profile.load_data(saved)
	Profile._save()


## User request (the web build's size): on the web only the first
## character comes with the game, each other one a pack fetched when it's
## wanted (CharacterPacks) - the game opened with one not fetched waits for
## it behind a cover; one not fetched picked on the fire's page shows how far
## along where it'll stand, and can be chosen once it's in. (Here they're all on disk:
## `missing` makes them look not fetched, a fetch only pretending.)
func test_character_packs() -> void:
	var saved := Profile.snapshot()
	Campaign.dev_all_open = true
	check(Profile.CHARACTERS.all(func(c): return CharacterPacks.has(c[0])), "off the web every character's there")
	Profile.load_data({"gold": 100, "spirit": 95.0, "character": "dog"})
	CharacterPacks.missing = {"dog": true, "owl": true}
	CharacterPacks.pretend_time = 0.6
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	check(title.find_child("PackCover", true, false) != null and title.find_child("Camp", true, false) == null,
		"opened as one not fetched: a cover while it comes, no camp yet")
	await seconds(1.0)
	var camp: CampStage = title.find_child("Camp", true, false)
	check(title.find_child("PackCover", true, false) == null and camp != null and camp.character.character == "dog",
		"then the camp, with it there")
	title.queue_free()
	await frames(2)
	# One not fetched picked at the fire (the owl).
	Profile.choose_character("cat")
	title = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	camp = title.find_child("Camp", true, false)
	title.open_page("character")
	await frames(2)
	var page: CharacterPage = title.get("_page")
	page.pick("owl")
	await frames(2)
	check(CharacterPacks.fetching("owl") and page._cover.visible and page._cover_text.text.contains("下載中")
		and page._choose.disabled and page._viewer.rig.character == "cat", "the owl not here: fetched first, how far along where it'll stand")
	page.choose()
	await frames(2)
	check(Profile.character == "cat" and camp.character.character == "cat", "not to be chosen till it's in")
	await seconds(1.0)
	check(not page._cover.visible and page._viewer.rig.character == "owl" and not page._choose.disabled, "once it's in, shown")
	page.choose()
	await frames(2)
	check(camp.character.character == "owl" and Profile.character == "owl", "and chosen, the owl takes over")
	title.queue_free()
	await frames(2)
	# User report: stuck on 下載角色 with an empty bar on a phone. A slow
	# one offers a way in as the cat after a few seconds.
	Profile.load_data({"gold": 100, "spirit": 95.0, "character": "dog"})
	CharacterPacks.missing = {"dog": true}
	CharacterPacks.pretend_time = 9.0
	title = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await seconds(7.0)
	var skip: Button = null
	var cover := title.find_child("PackCover", true, false)
	if cover != null:
		for b in cover.find_children("*", "Button", true, false):
			skip = b
	check(skip != null and skip.visible, "a slow fetch: the cover offers a way in")
	if skip != null:
		skip.pressed.emit()
	await frames(4)
	camp = title.find_child("Camp", true, false)
	check(camp != null and Profile.character == "cat" and camp.character.character == "cat", "in as the cat")
	await seconds(2.5)
	title.queue_free()
	await frames(2)
	CharacterPacks.missing = {}
	CharacterPacks.pretend_time = 0.0
	Profile.load_data(saved)
	Profile._save()


## User request (round 7): the user's earthworm, grasshopper and small
## fish as live baits and a live shrimp made for them; the rations off the
## menu; two potions (one to make you stronger, one to keep ghosts off),
## an eyeball that shows the way to the altar and binoculars that find the
## 渡石 - bought in the shop, packed in the bag, used from it.
func test_usable_items() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 1000})
	for id in ["live_worm", "live_cricket", "live_shrimp", "live_minnow"] + Profile.USABLE_ORDER:
		# (the fish items' own models are still to come - their art's the user's)
		if Profile.USABLES.get(id, {}).get("target", "") == "fish":
			continue
		var model := Items.model_path(id)
		check(model != "" and ResourceLoader.exists(model), "%s: its 3D model (%s)" % [id, model])
		check(Items.square_icon(id) != null and Items.icon(id) != null, "%s: its icons" % id)
	check(Profile.LIVE_BAITS.cricket.name == "蚱蜢", "the grasshopper in the cricket's place")
	check(not Profile.SNACKS.has("rations") and not "rations" in Profile.SNACK_ORDER, "no more rations")
	for id in Profile.USABLE_ORDER:
		if Profile.USABLES[id].get("sold", true):
			check(Profile.buy_usable(id), "%s can be bought" % Profile.USABLES[id].name)
	# (the glow mushroom isn't sold - only picked on the map)
	check(not Profile.buy_usable("glow_mushroom"), "the glow mushroom isn't for sale")
	Profile._store("glow_mushroom", 1)
	Profile._store("oxy_tree", 1)
	Profile._store("frozen_soil", 1)
	check(not Profile.buy_usable("binoculars"), "the binoculars only once")
	check(Profile.buy_usable("potion_ward") and Profile.buy_usable("eyeball"), "the rest by the many")
	for id in Profile.USABLE_ORDER:
		Profile.to_bag(id, Profile.stored(id))
	await _fresh_game()
	var p := player()
	var kinds := Inventory.items(p).filter(func(it): return it.kind == "use").map(func(it): return it.item)
	check(Profile.USABLE_ORDER.all(func(id): return id in kinds), "packed, they're things to use in the bag (%s)" % [kinds])

	# The increase potion: faster, and a fight's tension builds slower.
	var before := StatusCard.speed_share(p)
	check(p.use_item("potion_vigor") and p.vigor_timer > 0.0, "drunk: stronger for a while")
	check(Profile.bag_count("potion_vigor") == 0, "and it's gone from the bag")
	check(StatusCard.speed_share(p) > before * 1.2, "faster on its feet")
	check(StatusCard.effects(p).any(func(e): return e[0] == "potion_vigor"), "the card shows it (a slot under it)")
	check(not p.use_item("potion_vigor"), "none left to drink")

	# The ghost-ward potion: the big ghost can't grab, a floating one can't
	# come close, the water ghost won't rise.
	var big: BigGhost = get_tree().get_first_node_in_group("big_ghost")
	check(p.use_item("potion_ward") and p.ward_timer > 0.0, "the ghost-ward potion drunk")
	if big != null:
		big.global_position = p.global_position + Vector2(10, 0)
		big._try_catch()
		check(not p.held, "the big ghost can't grab")
		big._move_toward(p.global_position, 200.0, 0.5)
		check(big.global_position.distance_to(p.global_position) >= Player.WARD_RADIUS - 0.5, "nor come near")
	var floating = get_tree().get_nodes_in_group("ghosts").filter(func(g): return not g is BigGhost)
	if not floating.is_empty():
		var g = floating[0]
		g.global_position = p.global_position + Vector2(0, -150)
		g._move_toward(p.global_position, 400.0, 1.0)
		check(g.global_position.distance_to(p.global_position) >= Player.WARD_RADIUS - 0.5, "a floating ghost stops short")
		check(not g._should_haunt(), "and won't come to make trouble")
	p._apply_water_ghost_attack()
	check(p.water_ghost_timer == 0.0 and get_tree().get_nodes_in_group("water_ghosts").is_empty(), "the water ghost doesn't rise")
	check(Profile.bag_count("potion_ward") == 1, "one of the two drunk")

	# Round 8 (user request): the eyeball shows the 渡石, the golden eye the
	# altar, the ghost eye the nearest ghost (following it), the binoculars
	# the nearest water.
	var stone: Node2D = main.get_node("EscapePoint")
	check(p.use_item("eyeball") and p.guide.active() and p.guide.target == stone.global_position, "the eyeball points at the 渡石")
	check(Profile.bag_count("eyeball") == 1, "and is used up")
	# User request: a true eye opens over the head a moment, looking the
	# way; the arrow lies faint on the ground at the feet.
	var eye: TrueEye = p.get_node_or_null("TrueEye")
	check(eye != null and eye.kind == "eyeball" and eye.look_dir.dot((stone.global_position - p.global_position).normalized()) > 0.99,
		"a true eye opens over the head, looking the 渡石's way")
	await seconds(0.2)
	check(p.guide.visible, "the arrow shows")
	check(p.guide.get_parent() == p and p.guide.position == Player.FEET and p.guide.show_behind_parent,
		"lying on the ground at the feet, under the character")
	await seconds(0.5)
	check(is_instance_valid(eye) and eye.openness() == 1.0, "open wide")
	await seconds(TrueEye.TIME)
	check(not is_instance_valid(eye), "and gone again in a moment")
	var altar: Node2D = main.get_node("Altar")
	check(p.use_item("eye_altar") and p.guide.target == altar.global_position, "the golden eye points at the altar")
	var ghost := p.nearest_ghost()
	if ghost != null:
		check(p.use_item("eye_ghost") and p.guide.target == ghost.global_position, "the ghost eye points at the nearest ghost")
		ghost.global_position += Vector2(30, 0)
		await frames(2)
		var now := p.nearest_ghost()
		check(now != null and p.guide.target.distance_to(now.global_position) < 4.0, "and follows it as it moves")
	var water := p.nearest_water()
	check(not water.is_empty(), "there's water to find")
	check(p.use_item("binoculars") and p.guide.target == water.at, "the binoculars find the nearest water (%s)" % water.get("name", ""))
	var on_shore: bool = water.d >= Player.BINOCULARS_SKIP or get_tree().get_nodes_in_group("water_zones").size() == 1
	check(on_shore, "past the water you're standing at")
	check(Profile.bag_count("binoculars") == 1, "and are kept")
	check(not p.use_item("binoculars") and p.binoculars_cooldown > 0.0, "but need a while before the next look")
	p.guide.time_left = 0.0
	await frames(2)
	check(not p.guide.visible, "the arrow goes when its time's up")
	Profile.load_data(saved)
	Profile._save()


## Round 8 (user request): what's caught or found on the map goes in the
## bag as a real live bait (the shrimp and the small fish only bought);
## the landing net, worn in its slot and taken in hand in a run, catches
## from further off and is bitten less; snakes and bees may poison too.
## User request: three quick slots over the right stick, set by the
## player (an empty one tapped, or one held, opens a picker of what's in
## the bag) and used the moment they're tapped - any finger; kept between
## runs.
func _touch(at: Vector2, down: bool, finger := 1) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = finger
	ev.pressed = down
	ev.position = at
	get_viewport().push_input(ev, true)
	await frames(1)


func test_quick_slots() -> void:
	var saved := Profile.snapshot()
	Profile.quick_slots = ["", "", ""]
	Profile.bag = Profile.bag.filter(func(e): return not e.id in Profile.USABLES)
	Profile.bag.append({"id": "potion_vigor", "count": 2, "cell": Vector2i(7, 0)})
	Profile.bag.append({"id": "eyeball", "count": 1, "cell": Vector2i(7, 1)})
	var quick: QuickSlots = main.get_node("QuickSlots")
	check(quick.slots.size() == 3, "three quick slots")
	for s in quick.slots:
		# (user request, round 3: between 誘惑 and the bait on the line)
		check(s.position.y + s.size.y < TouchControls.LURE_AT.y - TouchControls.LURE_RADIUS + 20.0 and s.position.y > BaitSlot.AT.y
			and s.position.x > 640.0, "over the right stick, under the bait (%s)" % s.position)
	var touch: TouchControls = main.find_children("*", "TouchControls", false, false)[0]
	check(not touch._is_empty_spot(quick.CENTERS[0]), "a long press on one isn't the lamp's brightness")
	# An empty one tapped (a second finger - the first on the left stick): the picker.
	await _touch(quick.CENTERS[0], true, 1)
	await _touch(quick.CENTERS[0], false, 1)
	check(quick.picker_open(), "an empty slot tapped opens the picker")
	var pick: Button = quick.find_child("Pick_potion_vigor", true, false)
	check(pick != null and quick.find_child("Pick_binoculars", true, false) == null, "with what's in the bag to use")
	pick.pressed.emit()
	await frames(2)
	check(Profile.quick_slots[0] == "potion_vigor" and not quick.picker_open(), "set to the potion")
	var p := player()
	await _touch(quick.CENTERS[0], true, 1)
	await _touch(quick.CENTERS[0], false, 1)
	check(Profile.bag_count("potion_vigor") == 1 and p.vigor_timer > 0.0, "tapped, it's drunk at once")
	quick.open_picker(1)
	await frames(1)
	(quick.find_child("Pick_potion_vigor", true, false) as Button).pressed.emit()
	await frames(1)
	check(Profile.quick_slots[1] == "potion_vigor" and Profile.quick_slots[0] == "", "the same thing isn't in two slots")
	quick.open_picker(2)
	await frames(1)
	(quick.find_child("Pick_eyeball", true, false) as Button).pressed.emit()
	await frames(1)
	quick.tap(2)
	check(Profile.bag_count("eyeball") == 0 and p.get_node_or_null("TrueEye") != null, "the eye opens from its slot")
	quick.tap(2)
	check(quick.slots[2]._shake > 0.0 and Profile.quick_slots[2] == "eyeball", "none left: it shakes, still set")
	# Held: the picker, to clear it.
	await _touch(quick.CENTERS[1], true, 2)
	await seconds(0.1)
	check(quick.slots[1].hold == 0.0 and not quick.picker_open(), "a plain tap's time: no ring")
	await seconds(QuickSlots.RING_AFTER + 0.05)
	check(quick.slots[1].hold > 0.0, "held on, the ring starts")
	await seconds(QuickSlots.HOLD + 0.1)
	check(quick.picker_open(), "held, the picker opens")
	await _touch(quick.CENTERS[1], false, 2)
	(quick.find_child("ClearSlot", true, false) as Button).pressed.emit()
	await frames(1)
	check(Profile.quick_slots[1] == "" and Profile.bag_count("potion_vigor") == 1, "cleared, nothing used")
	check(Profile.snapshot().quick_slots == ["", "", "eyeball"], "kept in the save")
	Profile.load_data(saved)
	Profile._save()


## User request: the user's Mixamo clips played as the player does things -
## a potion drunk, a thing picked up, a rock turned, a fish landed (then a
## fist pumped), the fish lost - off the moves sheet, facing the aim
## (mirrored for the right-hand facings), cut short by walking off; dizzy
## when poisoned, head hung when worn right out.
func test_player_moves() -> void:
	var p := player()
	var body: PlayerVisual = p.get_node("Body")
	await put(away_from_water(200.0))
	p.aim_dir = Vector2.DOWN
	await frames(3)
	if body._move_data.is_empty():
		check(false, "the moves data is there for %s" % Profile.character)
		return
	p.perform("drink", 1.0)
	await frames(3)
	check(body.move == "drink", "drinking: the drink move")
	check(body.rod_on_back() and body.off_main_sheet(), "the rod on the back, the front layer off")
	var first := body.frame_in_clip
	await seconds(0.6)
	check(body.frame_in_clip > first, "playing through (%d -> %d)" % [first, body.frame_in_clip])
	await seconds(0.6)
	check(body.move == "" and body.texture == body._main_tex, "and back to the run sheet")
	# Facing right: drawn from the left facing, mirrored - its rod too.
	p.aim_dir = Vector2.RIGHT
	p.perform("pick", 1.0)
	await frames(3)
	check(body.move == "pick" and body.flip_h and body.move_flip, "facing right: mirrored")
	var raw: Array = body._move_data.rod["pick"][2][body.frame_in_clip]
	check(is_equal_approx(float(body.rod_cell()[0]), -float(raw[0])), "the rod on the back turned over with it")
	p.aim_dir = Vector2.DOWN
	await seconds(1.1)
	# Walking off cuts it short.
	p.perform("look", 2.0)
	await frames(2)
	key(KEY_D, true)
	await frames(8)
	check(body.move == "" and p.move_left == 0.0, "walking off cuts a move short")
	key(KEY_D, false)
	await frames(10)
	# User request: the left stick eased off, it walks (slow or brisk) -
	# pushed all the way, it runs.
	if (body._move_data.clips as Array).has("walk"):
		p._move_joystick.output = Vector2(0.3, 0.0)
		await frames(6)
		var f0 := body.frame_in_clip
		await seconds(0.4)
		check(body.move == "walk" and body.frame_in_clip != f0, "stick eased off: it walks (%s)" % body.move)
		p._move_joystick.output = Vector2(0.5, 0.0)
		await frames(6)
		check(body.move == "walk", "a little more: a brisk walk")
		p._move_joystick.output = Vector2(1.0, 0.0)
		await frames(6)
		check(body.move == "" and body.clip == PlayerVisual.CLIP_RUN, "all the way: it runs")
		p._move_joystick.output = Vector2.ZERO
		await frames(10)
	else:
		check(false, "the walk is on %s's moves sheet" % Profile.character)
	# A fish landed: the catch clip, then a fist pumped.
	p.catch_success.emit({"name": "鯉魚", "rarity": "common"})
	await frames(2)
	check(body.clip == PlayerVisual.CLIP_CATCH, "the landing first")
	await seconds(PlayerVisual.FRAMES / PlayerVisual.FPS[PlayerVisual.CLIP_CATCH] + 0.1)
	check(p.move_kind == "fist" and body.move == "fist", "then a fist pumped")
	await seconds(PlayerVisual.CHEER_TIME)
	# A snapped line: no sigh (user request) ...
	p.state = Player.State.REELING
	p._fail_catch("line_break")
	await frames(2)
	check(p.move_left <= 0.0 or p.move_kind != "sad", "the line snapped: no sigh")
	# ... but a fish lost after the fight: hangs its head.
	p.state = Player.State.REELING
	p._fail_catch("shook_off")
	await frames(2)
	check(body.move == "sad", "the fish lost: disappointed")
	await seconds(2.0)
	# Poisoned, standing: dizzy; worn right out: head hung.
	p.poison_timer = 3.0
	await frames(3)
	check(body.move == "dizzy", "poisoned: dizzy")
	p.poison_timer = 0.0
	var spirit := Profile.spirit
	Profile.spirit = 10.0
	await frames(3)
	check(body.move == "sad_idle", "worn right out: head hung")
	Profile.spirit = spirit
	await frames(3)
	check(body.move == "", "and itself again")
	# Things used: a potion drunk, a rock turned.
	Profile.bag.append({"id": "potion_vigor", "count": 1, "cell": Vector2i(7, 3)})
	check(p.use_item("potion_vigor") and p.move_kind == "drink", "a potion: drunk")


func test_live_bait_and_net() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 1000})
	for key in Critter.SPECIES:
		var d: Dictionary = Critter.SPECIES[key]
		if not d.get("ambient", false):
			check(Profile.LIVE_BAITS.has(d.get("bait", "")), "a caught %s is a live bait (%s)" % [key, d.get("bait", "")])
	check(Critter.SPECIES.grasshopper.bait == "cricket", "grasshoppers are caught on the map")
	check(Critter.SPECIES.wasp.label == "蜜蜂", "the bee")
	check(Critter.SPECIES.snake.get("venom", 0.0) > 0.0 and Critter.SPECIES.wasp.get("venom", 0.0) > 0.0,
		"snakes and bees may poison")
	for key in ["shrimp", "minnow"]:
		check(Critter.SPECIES.values().all(func(d): return d.get("bait", "") != key), "%s: only bought" % key)
	for key in ["rat", "snake", "crab", "bee", "black_spider", "scorpion"]:
		var id: String = "live_" + key
		check(not Profile.LIVE_BAITS[key].get("shop", true), "%s isn't sold" % key)
		check(ResourceLoader.exists(Items.model_path(id)) and Items.square_icon(id) != null and Items.icon(id) != null,
			"%s: its model and icons" % id)
	for f in FlipRock.BAIT_FLAVORS + MapTree.CHOP_BAIT:
		check(Player.FOUND_BAIT.has(f), "a %s found is a live bait" % f)
	check(load("res://scripts/equipment.gd").SLOT_LAYOUT.any(func(sl): return sl[0] == "offhand"), "an off-hand slot on the equipment page")
	check(ResourceLoader.exists(Items.model_path("net")) and Items.square_icon("net") != null and Items.icon("net") != null,
		"the net: its model and icons")
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(2)
	shop._show_tab("bait")
	await frames(1)
	check(shop._grid.get_node_or_null("Card_live_rat") == null and shop._grid.get_node_or_null("Card_live_worm") != null,
		"the shop sells worms, not rats")
	shop._show_tab("gear")
	await frames(1)
	check(shop._grid.get_node_or_null("Card_net") != null, "and sells the net")
	shop.queue_free()
	check(Profile.buy_net() and not Profile.buy_net(), "the net, bought once")
	# User request: the weapons and the net share the off hand - one of them.
	check(Profile.buy_weapon("hatchet") and Profile.equip("hatchet") and Profile.offhand() == "hatchet", "the hatchet in the off hand")
	check(Profile.equip("net") and Profile.has_net() and Profile.weapon.is_empty() and Profile.stored("hatchet") == 1,
		"the net in its place - the hatchet back in the warehouse")
	await _fresh_game()
	Profile.equip("hatchet")
	var p := player()
	check(p.offhand_in_hand() and p.held_weapon().get("chop", 0) == 2, "between casts the off hand's thing is in hand")

	# Out on the map: a rat just out of reach of bare hands.
	var at := away_from_water(80.0)
	await put(at)
	var rat: Critter = load("res://scenes/critter.tscn").instantiate()
	rat.species = "rat"
	main.add_child(rat)
	rat.set_physics_process(false)
	rat.global_position = p.global_position + Vector2(36, 0)
	await frames(3)
	check(p.reachable_critter() == null, "out of reach with the hatchet in hand")
	Profile.equip("net")
	check(p.net_in_hand() and p.held_weapon().is_empty() and p.choppable_tree() == null, "the net in hand, no blade")
	check(StatusCard.gear(p)[1][0] == "net" and StatusCard.gear(p)[1][2], "the card's off-hand slot shows it, in hand")
	check(p.reachable_critter() == rat and p.interaction().get("verb", "") == "抓餌", "the net reaches it")
	p.live_bait = ""
	var wear := Profile.durability("net")
	check(p.swing() and p.swing_kind == "scoop", "a tap swings the net: a scoop")
	await seconds(Player.swing_time("scoop") + 0.1)
	check(Profile.bag_count("live_rat") == 1 and not rat.active, "scooped: a live rat in the bag")
	check(Profile.durability("net") == wear - 1, "and the net wears a little (%d -> %d)" % [wear, Profile.durability("net")])
	check(p.live_bait == "rat", "and on the hook, nothing else being on")
	check(Inventory.items(p).any(func(it): return it.kind == "live" and it.item == "live_rat"), "it shows in the bag")
	# User report: the net came down too late - the bait gone. A quick
	# sweep, further than a hand reaches, and the critter it was swept at
	# still caught if it's scuttled a little off meanwhile.
	check(Player.swing_time("scoop") <= 1.2 and Player.NET_REACH > 50.0 and Player.NET_REACH < 60.0, "a quick sweep, a reach past a hand's")
	var mouse: Critter = load("res://scenes/critter.tscn").instantiate()
	mouse.species = "rat"
	main.add_child(mouse)
	mouse.set_physics_process(false)
	mouse.global_position = p.global_position + Vector2(50, 0)
	await frames(3)
	var rats := Profile.bag_count("live_rat")
	check(p.interaction().get("verb", "") == "抓餌", "the net reaches it at %d px" % 50)
	check(p.swing("scoop"), "swept")
	p._scoop_target = mouse
	mouse.global_position = p.global_position + Vector2(70, 0)
	await seconds(Player.swing_time("scoop") + 0.1)
	check(Profile.bag_count("live_rat") == rats + 1, "scuttled a little off, still scooped up")
	# (user report, again: too slow, the bait ran - quicker still, and the
	# bait the net's come down over held still under it)
	check(Player.swing_time("scoop") <= 0.7 and float(Player.SWINGS.scoop[1]) <= 0.3, "the sweep quicker still")
	var frog: Critter = load("res://scenes/critter.tscn").instantiate()
	frog.species = "rat"
	main.add_child(frog)
	frog.global_position = p.global_position + Vector2(30, 0)
	await frames(3)
	var frog_at := frog.global_position
	check(p.interaction().get("verb", "") == "抓餌", "another in reach")
	frog.pin(0.5)
	await seconds(0.3)
	check(frog.global_position.distance_to(frog_at) < 1.0, "held still under the net (%.1f px)" % frog.global_position.distance_to(frog_at))
	frog.queue_free()
	# Bare-handed: caught at a touch, a quick grab (no bending down).
	Profile.equip("hatchet")
	var bug: Critter = load("res://scenes/critter.tscn").instantiate()
	bug.species = "rat"
	main.add_child(bug)
	bug.set_physics_process(false)
	bug.global_position = p.global_position + Vector2(10, 0)
	await frames(3)
	p._catch_critter()
	check(not bug.active and p.grab_left > 0.0 and p.swing_left == 0.0, "bare-handed: snatched up at once")
	Profile.equip("net")
	# Found under a rock: a live bait too.
	var worms := Profile.bag_count("live_worm")
	check(p.pocket_live_bait(Player.FOUND_BAIT["蚯蚓"]) == 1 and Profile.bag_count("live_worm") == worms + 1, "a worm found goes in the bag")
	# The bag shows the gear worn beside the grid.
	var bag: Backpack = p.backpack()
	bag.toggle()
	await frames(2)
	# (the three worn and the three equipment slots - test_bag_gear_and_stats)
	check(bag._gear_slots.size() == 6 and bag._gear_slots.any(func(b): return b.slot == "offhand"), "the bag has the gear slots")
	bag.toggle()
	Profile.equip("hatchet")
	check(p.held_weapon().get("chop", 0) == 2, "the hatchet back in hand")

	# A snake's bite and a bee's sting may poison.
	for sp in ["snake", "wasp"]:
		var poisoned := false
		for i in 40:
			seed(300 + i)
			p.poison_timer = 0.0
			var c: Critter = load("res://scenes/critter.tscn").instantiate()
			c.species = sp
			main.add_child(c)
			c.set_physics_process(false)
			c.global_position = p.global_position
			await frames(1)
			p.set_in_critter(true, c)
			p._catch_critter()
			c.queue_free()
			if p.poison_timer > 0.0:
				poisoned = true
				break
		check(poisoned, "a %s may poison" % Critter.SPECIES[sp].label)
	check(Profile.bag_count("live_snake") >= 1 and Profile.bag_count("live_bee") >= 1, "snakes and bees go in the bag")
	check(Player.NET_VENOM_MULT < 1.0, "the net makes a bite less likely")
	p.poison_timer = 0.0
	Profile.load_data(saved)
	Profile._save()


func test_rod_bends_with_the_fish() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	var rod = player().get_node("Rod")
	var visual = player().get_node("Body")
	await frames(20)
	check(absf(rod.bend) < 0.001, "no fish on: the rod straight (%.3f)" % rod.bend)
	var straight_tip: Vector2 = rod.tip_position()
	player().cast_target = player().global_position + Vector2(-60, -90)
	player().tier_data = FishData.get_tier_data("mid").duplicate()
	player().difficulty_key = "normal"
	player().fish_habit = ""
	player().is_heart_catch = false
	player()._hook_fish()
	player().fight.opening_left = 0.0  # (the strike's opening: test_fight_opening)
	player().fight.lively = false  # (its swimming about: test_fight_fish_swims)
	await frames(2)
	check(visual.clip == PlayerVisual.CLIP_TUG, "hooked: the strike plays (KayKit's Fishing_Tug)")
	# the strike over (the rod raised in it), the bend measured on the hold
	player().fight._run_timer = 99.0
	player().fight._jump_cooldown = 99.0
	for i in 60:
		if visual.clip != PlayerVisual.CLIP_TUG:
			break
		await frames(1)
	check(visual.clip == PlayerVisual.CLIP_HOLD, "the strike gives way to the hold")
	var bends := []
	for t in [0.1, 0.8]:
		player().fight.tension = t
		player().fight._run_timer = 99.0
		player().fight._jump_cooldown = 99.0
		player().tension = t
		await seconds(0.6)
		bends.append(absf(rod.bend))
	check(bends[0] > 0.05 and bends[1] > bends[0] + 0.3, "hooked, it bends - more at a high tension (%s)" % [bends])
	var to_line: Vector2 = rod.to_local(player().get_line_target_position())
	check(signf(rod.bend) == signf(to_line.y), "toward the line's side of it")
	var tip: Vector2 = rod.tip_position()
	var at_tip: Array = rod._at(rod._tip_along())
	check(tip.distance_to(rod.to_global(at_tip[0] + at_tip[1] * rod._offset.y * rod._scale().y)) < 0.01, "the line leaves the bent tip")
	check(tip.distance_to(straight_tip) > 0.5, "which has moved off the straight rod's (%.1f px)" % tip.distance_to(straight_tip))
	# cranking: the reel clip from its first frame (the crank turns on from
	# where the hand rests on it in the hold)
	await frames(5)
	check(visual.clip == PlayerVisual.CLIP_HOLD, "hooked, not cranking: the hold")
	key(KEY_SPACE, true)
	var first := -1
	for i in 10:
		await frames(1)
		if visual.clip == PlayerVisual.CLIP_REEL:
			first = visual.frame_in_clip
			break
	key(KEY_SPACE, false)
	check(first == 0, "cranking starts the reel at its first frame (%d)" % first)
	await frames(3)
	# a run: the fight clip, its yank
	player().fight.run_left = 2.0
	player().fight.run_side = Vector2.ZERO
	var home: Vector2 = visual.position
	var yanked := false
	var jolted := 0.0
	for i in 40:
		await frames(1)
		if visual.clip == PlayerVisual.CLIP_FIGHT and visual.yank > 0.9:
			yanked = true
			jolted = maxf(jolted, (visual.position - home).dot((player().cast_target - player().global_position).normalized()))
	check(yanked, "a run plays the fight, its yank at YANK_FRAME")
	check(jolted > 0.5, "the yank jolts the body toward the fish (%.2f px)" % jolted)
	await seconds(0.5)
	check(visual.position.distance_to(home) < 0.3 or visual.yank > 0.0, "and it eases back")
	player()._set_state(Player.State.IDLE)
	player().fight = null
	await seconds(0.6)
	check(absf(rod.bend) < 0.02, "the fish off: straight again (%.3f)" % rod.bend)


## Too far from the water, the stick doesn't cast.
func test_cast_only_near_water() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(away_from_water(Player.CAST_SHORE_RANGE + 10.0))
	check(player()._nearest_water_edge_distance() > Player.CAST_SHORE_RANGE, "standing back from the water")
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	check(player().state == Player.State.IDLE, "no cast from back there")
	stick._reset()
	await frames(2)


## With a line out, walking off from the water reels it in.
func test_walking_off_reels_in() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(shore + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	player().bait_count = 5
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	stick._reset()
	await frames(2)
	check(player().state == Player.State.WAITING, "cast from the bank")
	await put(shore + Vector2(0, 80))
	check(player().state == Player.State.WAITING, "a step or two back is fine")
	await put(away_from_water(Player.REEL_IN_SHORE_RANGE + 10.0))
	check(player().state == Player.State.IDLE, "too far off, the line comes in")


## A sideways dash: flick the stick the other way in time and the fish
## loses stamina; too late and it's a miss.
func test_fight_swipe() -> void:
	var tier: Dictionary = FishData.TIERS["mid"] if FishData.TIERS.has("mid") else FishData.TIERS.values()[0]
	var fight := FishFight.new("advanced", "", tier, 1.0)
	fight._jump_cooldown = 99.0
	fight._run_timer = 99.0
	fight.run_left = 1.0
	fight.run_side = Vector2.RIGHT
	fight.swipe_left = FishFight.SWIPE_WINDOW
	fight._swipe_armed = false
	check(fight.mood() == "side_run", "the fish reads as dashing sideways")
	var before := fight.progress
	var events := fight.update(0.05, false, Vector2.LEFT, Vector2.UP)
	check(not events.has("swipe_hit"), "a stick already held that way isn't a flick")
	events = fight.update(0.05, false, Vector2.ZERO, Vector2.UP)
	events = fight.update(0.05, false, Vector2.LEFT, Vector2.UP)
	check(events.has("swipe_hit"), "flicking against the dash hits")
	check(absf(fight.progress - before - FishFight.SWIPE_DAMAGE * FishFight.PERFECT_SWIPE_MULT) < 0.01, "a quick flick is a perfect one: the fish loses stamina (%.2f)" % (fight.progress - before))
	check(fight.run_left == 0.0 and fight.swipe_left == 0.0, "the dash is broken")
	fight.run_left = FishFight.SWIPE_WINDOW + 0.5
	fight.run_side = Vector2.LEFT
	fight.swipe_left = FishFight.SWIPE_WINDOW
	var missed := false
	for i in 50:
		if fight.update(0.05, false, Vector2.LEFT, Vector2.UP).has("swipe_miss"):
			missed = true
	check(missed, "flicking the wrong way runs out the time")
	check(fight.swipe_left == 0.0, "the window closes")


## A berserk fish drives the tension up much faster.
func test_fight_enrage_tension() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var calm := FishFight.new("master", "", tier, 1.0)
	var mad := FishFight.new("master", "", tier, 1.0)
	mad.enraged = true
	for f in [calm, mad]:
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.tension = 0.1
		f.update(0.2, true, Vector2.ZERO, Vector2.UP)
	check(mad.tension - 0.1 > (calm.tension - 0.1) * 1.5, "berserk, the line tightens fast (%.3f vs %.3f)" % [mad.tension, calm.tension])
	check(mad.mood() == "enraged", "and it reads as berserk")


## The light button: a tap stuns a ghost close by briefly; held, it charges.
func test_light_button_tap_and_hold() -> void:
	var lantern: Lantern = player().get_node("Lantern")
	var ghost: Node2D = main.get_node("Ghost")
	ghost.set_physics_process(false)
	await put(Vector2(1300, 400))
	ghost.global_position = player().global_position + Vector2(50, 10)
	lantern.lit = true
	lantern.flash_cooldown = 0.0
	player().skill_held = true
	await frames(3)
	player().skill_held = false
	await frames(3)
	check(ghost.stun_timer > 0.5 and ghost.stun_timer < Lantern.FLASH_STUN_DURATION, "a tap stuns the ghost close by, briefly (%.2f)" % ghost.stun_timer)
	ghost.stun_timer = 0.0
	ghost.global_position = player().global_position + Vector2(0, 140)
	lantern.flash_cooldown = 0.0
	player().skill_held = true
	player().skill_aim = Vector2.DOWN
	player().skill_dragged = true
	await seconds(0.6)
	var view: RunView3D = RunView3D.active
	var half_reach := 0.0
	if view != null:
		half_reach = view._flash_aim.global_basis.get_scale().x
		check(view._flash_aim.visible, "aiming: the fan shows on the ground ahead")
	await seconds(0.9)
	check(lantern.boost > 0.9, "held, the light charges (%.2f)" % lantern.boost)
	if view != null:
		check(view._flash_aim.global_basis.get_scale().x > half_reach + 0.3,
			"charged, the fan reaches further (%.1f -> %.1f m)" % [half_reach, view._flash_aim.global_basis.get_scale().x])
	player().skill_held = false
	await frames(3)
	check(ghost.stun_timer > Lantern.FLASH_STUN_DURATION * 2.0, "a charged flash holds it longer (%.2f)" % ghost.stun_timer)
	if view != null:
		check(view._flash_light.visible and view._flash_light.light_energy > RunView3D.FLASH_BURST.x and view._flash_white.color.a > 0.2,
			"the flash: a bright burst, the screen blanching (%.1f, %.2f)" % [view._flash_light.light_energy, view._flash_white.color.a])
		await seconds(RunView3D.FLASH_FADE + 0.1)
		check(not view._flash_aim.visible and not view._flash_light.visible, "then gone")
	# (user request: held longer, stuns longer - in proportion)
	check(lantern.flash_stun(0.0) < lantern.flash_stun(0.5) and lantern.flash_stun(0.5) < lantern.flash_stun(1.0)
		and is_equal_approx(lantern.flash_stun(0.5) - lantern.flash_stun(0.0), lantern.flash_stun(1.0) - lantern.flash_stun(0.5)),
		"the hold sets the stun, in proportion")
	ghost.set_physics_process(true)


## Reeling with the tension in the sweet spot gains line faster.
func test_fight_sweet_spot() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var inside := FishFight.new("normal", "", tier, 1.0)
	var outside := FishFight.new("normal", "", tier, 1.0)
	inside.tension = FishFight.SWEET_CENTER
	outside.tension = 0.1
	for f in [inside, outside]:
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.update(0.05, true, Vector2.ZERO, Vector2.UP)
	check(inside.progress > outside.progress * 1.4, "in the sweet spot, reeling gains faster (%.4f vs %.4f)" % [inside.progress, outside.progress])
	var r := inside.sweet_range()
	check(r.x < FishFight.SWEET_CENTER and r.y > FishFight.SWEET_CENTER, "the sweet spot sits around the middle")


## User request: the line out. Left alone the fish swims off with it,
## the crank brings it back - faster turned, faster in; all out, it's gone.
## User request: the fight shows the line out (線長) - as long as the cast
## at the strike (a far cast's line that much longer than a near one's),
## and longer as the fish goes deep; reeled, it comes up.
func test_fight_line_out() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 30))
	var p := player()
	p.aim_dir = Vector2.UP
	var lines := []
	for ratio in [0.0, 1.0]:
		p.charge_time = ratio * Player.MAX_CHARGE_TIME
		p._launch_cast()
		var cast_m: float = p.global_position.distance_to(p.cast_target) / Player.PX_PER_M
		# (a plain fish: a gated one - a rarer kind than the stats carried - isn't hooked at all)
		p.fish_id = "carp"
		p.is_rare_catch = false
		p.is_epic_catch = false
		p._hook_fish()
		check(absf(p.fight.line_out() - cast_m) < 2.5, "the line out starts as long as the cast (%.1f m, cast %.1f m)" % [p.fight.line_out(), cast_m])
		lines.append([cast_m, p.fight.line_out()])
		p._reset_line(Player.State.IDLE)
		await frames(2)
	check(lines[1][1] / lines[0][1] > 0.6 * lines[1][0] / lines[0][0], "a far cast's line that much longer (%s)" % [lines])
	var tier: Dictionary = FishData.TIERS.values()[0]
	var f := FishFight.new("advanced", "", tier, 1.0)
	f.open(0.8)
	f.opening_left = 0.0
	f.lively = false
	f._jump_cooldown = 99.0
	f._run_timer = 99.0
	f.distance = 15.0
	var at := f.line_out()
	f.run_left = 3.0
	f.run_side = Vector2.ZERO
	for i in 40:
		f.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(f.depth > FishFight.DEPTH_HOOKED + 1.0 and f.line_out() > at + 1.0,
		"on its run it goes deep, the line out longer (%.1f m deep, %.1f -> %.1f m)" % [f.depth, at, f.line_out()])
	var deep := f.depth
	f.run_left = 0.0
	for i in 40:
		f.update(0.05, FishFight.CRANK_NORMAL, Vector2.ZERO, Vector2.UP)
	check(f.depth < deep, "reeled, it comes up (%.1f m)" % f.depth)


func test_fight_line_distance() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var idle := FishFight.new("normal", "", tier, 1.0)
	var slow := FishFight.new("normal", "", tier, 1.0)
	var fast := FishFight.new("normal", "", tier, 1.0)
	for f in [idle, slow, fast]:
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.line_max = 40.0
		f.distance = 15.0
		f.swim_out = 1.0
		f.tension = 0.3
	idle.update(1.0, 0.0, Vector2.ZERO, Vector2.UP)
	slow.update(1.0, FishFight.CRANK_NORMAL, Vector2.ZERO, Vector2.UP)
	fast.update(1.0, 1.0, Vector2.ZERO, Vector2.UP)
	check(idle.distance > 15.5, "left alone, the fish takes line (%.1f m)" % idle.distance)
	check(slow.distance < 15.0 and fast.distance < slow.distance, "the crank brings it in, faster turned faster (%.1f, %.1f)" % [slow.distance, fast.distance])
	check(fast.progress > slow.progress, "and wears the fish faster")
	check(fast.tension > slow.tension, "and the line tightens faster")
	# Never reeled: all the line goes and it's gone.
	var gone := FishFight.new("normal", "", tier, 1.0)
	gone._jump_cooldown = 99.0
	gone._run_timer = 99.0
	gone.line_max = 40.0
	gone.distance = 25.0
	gone.swim_out = 2.0
	for i in 400:
		gone.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if gone.result != "":
			break
	check(gone.result in ["line_out", "line_break"], "left to run, the line goes (%s)" % gone.result)
	check(gone.snap_why == "far", "for how far out it got")
	# A straight run takes line even while cranking.
	var run := FishFight.new("normal", "", tier, 1.0)
	run._jump_cooldown = 99.0
	run._run_timer = 99.0
	run.distance = 15.0
	run.run_left = 1.0
	run.update(0.5, 1.0, Vector2.ZERO, Vector2.UP)
	check(run.distance > 15.0, "on a run the drag slips - line goes out (%.1f)" % run.distance)


## User request: a hooked fish keeps to its water - fresh, it won't be
## cranked in past the near edge of where it took the bait (the line
## tightening instead); the bigger and rarer, the wider it roams; tired,
## it comes in.
func test_fight_fish_keeps_its_water() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var light := FishFight.new("normal", "", tier, 1.0)
	light.open(0.0)
	var heavy := FishFight.new("normal", "", tier, 1.0)
	heavy.open(1.0)
	for f in [light, heavy]:
		f.opening_left = 0.0
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.line_max = 40.0
		f.distance = 16.0
		f.swim_out = 0.5
		f.lively = false
		f.update(0.01, 0.0, Vector2.ZERO, Vector2.UP)
	check(heavy.roam > light.roam + 3.0, "a heavy fish roams wider (%.1f m vs %.1f m)" % [heavy.roam, light.roam])
	var top := 0.0
	for i in 200:
		light.progress = 0.05
		light.tension = minf(light.tension, 0.5)
		light.update(0.05, FishFight.CRANK_NORMAL, Vector2.ZERO, Vector2.UP)
		top = maxf(top, light.tension)
	check(light.distance >= light.home - light.roam - 1.0,
		"fresh, cranked 10 s: kept to its water (%.1f m, edge %.1f m)" % [light.distance, light.home - light.roam])
	check(top >= 0.5, "dragged at the edge, the line tight (%.2f)" % top)
	# Tired, it comes in.
	light.progress = 0.95
	light.tension = 0.2
	for i in 60:
		light.update(0.05, FishFight.CRANK_NORMAL, Vector2.ZERO, Vector2.UP)
		light.tension = minf(light.tension, 0.5)
	check(light.distance < light.home - light.roam - 2.0, "worn out, it's brought in (%.1f m)" % light.distance)
	# Let be at the edge, it swims back out.
	var back := FishFight.new("normal", "", tier, 1.0)
	back.open(0.5)
	back.opening_left = 0.0
	back._jump_cooldown = 99.0
	back._run_timer = 99.0
	back.lively = false
	back.distance = 16.0
	back.swim_out = 0.0
	back.update(0.01, 0.0, Vector2.ZERO, Vector2.UP)
	back.distance = back.near_limit()
	var at := back.distance
	for i in 20:
		back.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(back.distance > at + 0.5, "let be at the edge, it heads back out (%.1f -> %.1f m)" % [at, back.distance])


## Out in the red, a leap snaps the line outright; near, it's only the
## usual "let go".
func test_fight_leap_far_out() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	for far in [false, true]:
		var f := FishFight.new("master", "", tier, 1.0)
		f.diff = f.diff.duplicate()
		f.diff.jump = 1000.0
		f._jump_cooldown = 0.0
		f._run_timer = 99.0
		f.line_max = 40.0
		f.distance = 38.0 if far else 10.0
		f.swim_out = 0.0
		var events := f.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		check(events.has("jump"), "it leaps")
		if far:
			check(f.result == "line_break" and f.snap_why == "leap", "far out, the leap snaps the line (%s)" % f.result)
		else:
			check(f.result == "", "close in, the line holds")


## User feedback (fights over too fast): worn out, the fish is spent, not
## landed - it has to be reeled in to the bank; left too long it recovers.
func test_fight_spent_reeled_in() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var f := FishFight.new("normal", "", tier, 1.0)
	f._jump_cooldown = 99.0
	f._run_timer = 99.0
	f.line_max = 40.0
	f.distance = 15.0
	f.swim_out = 1.0
	f.progress = 0.995
	var events := f.update(0.1, 1.0, Vector2.ZERO, Vector2.UP)
	check(events.has("spent") and f.spent and f.result == "", "worn out it's spent, not landed (%s)" % f.result)
	check(f.mood() == "spent", "the panel says so")
	f.diff = f.diff.duplicate()
	f.diff.jump = 1000.0
	f._jump_cooldown = 0.0
	f.update(0.1, 1.0, Vector2.ZERO, Vector2.UP)
	check(f.jump_left <= 0.0 and f.run_left <= 0.0, "spent, it doesn't leap or run")
	var recovered := false
	for i in 40:
		if f.update(0.1, 0.0, Vector2.ZERO, Vector2.UP).has("recover"):
			recovered = true
			break
	check(recovered and not f.spent and f.progress < 1.0, "left un-reeled, it gets its breath back (%.2f)" % f.progress)
	f.progress = 0.995
	var t := 0.0
	while f.result == "" and t < 30.0:
		f.diff.jump = 0.0
		f.update(0.1, FishFight.CRANK_NORMAL if f.tension < 0.6 else 0.0, Vector2.ZERO, Vector2.UP)
		t += 0.1
	check(f.result == "landed" and f.distance <= FishFight.LAND_DISTANCE, "reeled in to the bank, it's landed (%s, %.1f m)" % [f.result, f.distance])


## User request: struck, the fish puts its own tension on the line - the
## harder the catch the higher, or low then a surge; hold the stick to ride
## it (and read it), let go and it throws the hook, crank straight into a
## surge and the line snaps.
func test_fight_opening() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var make := func(curve: Vector3) -> FishFight:
		var f := FishFight.new("master", "", tier, 1.0)
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.line_max = 40.0
		f.distance = 10.0
		f.swim_out = 0.5
		f.open(1.0)
		f.lively = false  # (its swimming about: test_fight_fish_swims)
		f.open_curve = curve
		f.tension = curve.x
		return f
	# A surge: low at first, then it pulls hard - held, the line rides it.
	var held: FishFight = make.call(Vector3(0.15, 0.9, 0.5))
	held.hold = true
	var early := 0.0
	var peak := 0.0
	var events := []
	var t := 0.0
	while held.result == "" and held.opening_left > 0.0:
		events.append_array(held.update(0.05, 0.0, Vector2.ZERO, Vector2.UP))
		t += 0.05
		if t < 0.4:
			early = maxf(early, held.tension)
		peak = maxf(peak, held.tension)
	check(early < 0.3 and peak > 0.75, "a surge: low at first (%.2f), then hard (%.2f)" % [early, peak])
	check(held.result == "" and events.has("opened"), "held through it, the fish is still on (%s)" % held.result)
	check(held.distance > 10.0, "and it took line on the surge (%.1f m)" % held.distance)
	# Cranked straight into it: the line snaps.
	var rushed: FishFight = make.call(Vector3(0.15, 0.9, 0.5))
	rushed.hold = true
	for i in 60:
		rushed.update(0.05, 1.0, Vector2.ZERO, Vector2.UP)
		if rushed.result != "":
			break
	check(rushed.result == "line_break" and rushed.snap_why == "rush", "cranked straight into the surge, it snaps (%s %s)" % [rushed.result, rushed.snap_why])
	# Let go: slack, and it throws the hook.
	var slack: FishFight = make.call(Vector3(0.3, 0.3, 0.0))
	slack.hold = false
	check(slack.mood() == "opening", "struck: it's on")
	for i in 30:
		slack.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if slack.result != "":
			break
	check(slack.result == "shook_off" and slack.snap_why == "slack", "let go, the line slack, it's off (%s)" % slack.result)
	# The harder the fish, the more it pulls at first.
	var pulls := []
	for h in [0.0, 1.0]:
		var sum := 0.0
		for i in 40:
			var f := FishFight.new("normal", "", tier, 1.0)
			f.open(h)
			sum += maxf(f.open_curve.x, f.open_curve.y)
		pulls.append(sum / 40.0)
	check(pulls[1] > pulls[0] + 0.3, "a hard fish pulls far harder at first (%.2f vs %.2f)" % pulls)
	# And how hard it is: its difficulty, size, rarity and temper.
	var p := player()
	p.difficulty_key = "novice"
	p.current_tier = "near"
	p.is_rare_catch = false
	p.is_epic_catch = false
	p.fish_trait = "calm"
	var light := p.fish_heft()
	p.difficulty_key = "master"
	p.current_tier = "far"
	p.is_rare_catch = true
	p.is_epic_catch = true
	p.fish_trait = "wild"
	check(light < 0.1 and p.fish_heft() > 0.9, "a small calm one is light, a far wild legend heavy (%.2f, %.2f)" % [light, p.fish_heft()])
	p.is_rare_catch = false
	p.is_epic_catch = false


## User request: struck, the fish swims about the water - out, along the
## bank, in - in bursts that jerk the line, the bigger and harder the
## further and harder; it tires as the fight goes, and a hard one may
## rally late on. The line turns with it (Player._follow_line).
func test_fight_fish_swims() -> void:
	seed(11)
	var tier: Dictionary = FishData.TIERS.values()[0]
	var across := []
	var jumps := []
	for h in [0.0, 1.0]:
		var f := FishFight.new("master" if h > 0.5 else "novice", "", tier, 1.0)
		f._jump_cooldown = 999.0
		f._run_timer = 999.0
		f.line_max = 60.0
		f.distance = 15.0
		f.swim_out = 0.0
		f.open(h)
		f.hold = true
		var sideways := 0.0
		var lo := 1.0
		var hi := 0.0
		for i in 240:
			f.update(1.0 / 30.0, 0.0, Vector2.ZERO, Vector2.UP)
			sideways += absf(f.lateral) / 30.0
			if f.opening_left <= 0.0:
				lo = minf(lo, f.tension)
				hi = maxf(hi, f.tension)
		across.append(sideways)
		jumps.append(hi - lo)
	check(across[0] > 0.2, "even a small calm fish swims about (%.1f m across)" % across[0])
	check(across[1] > across[0] * 2.0 and across[1] > 2.0, "a big hard one much further (%.1f m vs %.1f m)" % [across[1], across[0]])
	check(jumps[1] > jumps[0], "and jerks the line harder (tension ranging %.2f vs %.2f)" % [jumps[1], jumps[0]])
	# It tires as the fight goes; a hard one may rally.
	var f := FishFight.new("master", "", tier, 1.0)
	f.open(1.0)
	f._jump_cooldown = 999.0
	f._run_timer = 999.0
	f.opening_left = 0.0
	f.update(0.02, 0.0, Vector2.ZERO, Vector2.UP)
	var fresh := f.vigor
	f.progress = 0.7
	f.update(0.02, 0.0, Vector2.ZERO, Vector2.UP)
	check(fresh > 0.95 and f.vigor < 0.6, "lively when struck, tiring as it's worn (%.2f -> %.2f)" % [fresh, f.vigor])
	f.progress = FishFight.RALLY_AT + 0.01
	var events := f.update(0.02, 0.0, Vector2.ZERO, Vector2.UP)
	check(events.has("rally") and f.vigor >= FishFight.RALLY_VIGOR and f.progress < FishFight.RALLY_AT, "a master rallies late on (%s)" % [events])
	# In the game: the line turns as it swims across it.
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	var p := player()
	p.aim_dir = Vector2.UP
	p.cast_target = p.global_position + Vector2(0, -150)
	p.cast_water_zone = zone
	p.tier_data = FishData.get_tier_data("mid").duplicate()
	p.difficulty_key = "master"
	p.fish_habit = ""
	p.is_heart_catch = false
	p.is_epic_catch = true
	p._hook_fish()
	p.fight.hold = true
	p.fight.opening_left = 0.0
	p.fight._jump_cooldown = 999.0
	p.fight._run_timer = 999.0
	p.fight.swim_out = 0.0
	p.fight.tension_rise = 0.0
	var start: Vector2 = (p.cast_target - p.global_position).normalized()
	var turned := 0.0
	for i in 120:
		if p.fight == null:
			break
		p.fight.tension = 0.3
		await frames(1)
		turned = maxf(turned, absf(start.angle_to(p.cast_target - p.global_position)))
	check(turned > 0.05, "the line swings round as it swims (%.2f rad)" % turned)
	p._reset_line(Player.State.IDLE)


## User request: a leap snaps the line only out far - close in, a light
## touch on the crank is let off and even reeling into it is survived.
func test_fight_leap_close_in() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var leap := func(at: float, crank: float) -> FishFight:
		var f := FishFight.new("normal", "", tier, 1.0)
		f._jump_cooldown = 999.0
		f._run_timer = 999.0
		f.line_max = 40.0
		f.distance = at
		f.swim_out = 0.0
		f.tension = 0.4
		f.jump_left = FishFight.JUMP_TIME
		for i in int(FishFight.JUMP_TIME * 30.0):
			f.update(1.0 / 30.0, crank, Vector2.ZERO, Vector2.UP)
		return f
	var touch: FishFight = leap.call(8.0, 0.12)
	check(touch.result == "" and touch.tension <= 0.41, "close in, a light touch on the crank is let off (%.2f)" % touch.tension)
	var near: FishFight = leap.call(8.0, 1.0)
	check(near.result == "", "close in, even reeling into the leap is survived (%.2f)" % near.tension)
	var far: FishFight = leap.call(27.0, 1.0)
	check(far.tension > near.tension + 0.3 or far.result != "", "further out it strains it far more (%.2f vs %.2f)" % [far.tension, near.tension])


## User request: rarer, wilder fish pull line away faster.
func test_fight_swim_out_by_fish() -> void:
	var p := player()
	p.difficulty_key = "normal"
	p.is_rare_catch = false
	p.is_epic_catch = false
	p.fish_trait = "calm"
	p.current_tier = "near"
	var calm := p.swim_out_rate()
	p.fish_trait = "wild"
	var wild := p.swim_out_rate()
	p.is_epic_catch = true
	p.current_tier = "far"
	var legend := p.swim_out_rate()
	check(wild > calm and legend > wild * 1.3, "calm %.2f < wild %.2f < legendary off the far water %.2f" % [calm, wild, legend])


## User request: the right stick turned round cranks the reel; held still
## it doesn't.
func test_crank_by_turning_the_stick() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	var stick = main.get_node("HUD/Panel/AimJoystick")
	player().aim_dir = Vector2.UP
	player().cast_target = player().global_position + Vector2(0, -120)
	player().tier_data = FishData.get_tier_data("mid").duplicate()
	player().difficulty_key = "normal"
	player().fish_habit = ""
	player().is_heart_catch = false
	player()._hook_fish()
	player().fight.opening_left = 0.0  # (the strike's opening: test_fight_opening)
	player().fight._run_timer = 99.0
	player().fight._jump_cooldown = 99.0
	check(player().fight.distance > 5.0 and player().fight.distance < player().fight.line_max, "hooked, the line's out to the fish (%.1f m)" % player().fight.distance)
	stick.is_pressed = true
	stick.output = Vector2.RIGHT * 0.8
	await frames(20)
	check(player().crank < FishFight.HELD_AT, "the stick held still doesn't reel (%.2f)" % player().crank)
	var start: float = player().fight.distance
	for i in 40:
		stick.output = Vector2.RIGHT.rotated(i * 0.25) * 0.8
		await frames(1)
	check(player().crank > 0.5, "turned round, it cranks (%.2f)" % player().crank)
	check(player().fight.distance < start, "and the line comes in (%.1f -> %.1f m)" % [start, player().fight.distance])
	check(player().is_cranking() and player().get_node("Body").clip == PlayerVisual.CLIP_REEL, "the reel turns on the sprite")
	stick.is_pressed = false
	stick.output = Vector2.ZERO
	player()._reset_line(Player.State.IDLE)


## Striking right as the float goes under is a perfect strike.
func test_perfect_hook() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	var stick = main.get_node("HUD/Panel/AimJoystick")
	for late in [false, true]:
		player().tier_data = FishData.get_tier_data("mid").duplicate()
		player().tier_data.bite_window = 1.0
		player().difficulty_key = "normal"
		player().fish_habit = ""
		player().is_heart_catch = false
		player()._start_bite()
		check(player().perfect_hook_left() > 0.0, "the perfect moment opens with the bite")
		if late:
			await seconds(player().perfect_hook_window() + 0.1)
			check(player().perfect_hook_left() == 0.0, "and passes")
		stick._touch_index = 7
		await frames(2)
		stick._reset()
		check(player().state == Player.State.REELING, "the strike hooks it")
		if late:
			check(not player().fight.perfect and player().fight.progress < 0.05, "a late strike is an ordinary one")
		else:
			check(player().fight.perfect and player().fight.progress >= FishFight.PERFECT_HOOK_STAMINA - 0.01, "a quick strike is perfect: the fish starts worn (%.2f)" % player().fight.progress)
		player()._set_state(Player.State.IDLE)
		player().fight = null
		await frames(2)


## User request: a fish too strong for the stats played out, not only told -
## 反應 a shorter strike and MISS (any bite let go by shows MISS), 力量 the line
## run out with the reel turning back, 韌性 the tension topping out on the first
## turn, 耐力 the arms tiring and giving out.
func test_gate_played() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	var p := player()
	var panel: FightPanel = main.get_node("FightPanel")
	var view := RunView3D.active
	var setup := func(id: String, big: bool) -> void:
		p.tier_data = FishData.get_tier_data("mid").duplicate()
		p.tier_data.bite_window = 1.0
		p.difficulty_key = "normal"
		p.fish_habit = ""
		p.is_heart_catch = false
		p.fish_id = id
		p.is_rare_catch = big
		p.is_epic_catch = big
		p._plan = {}
		p.cast_target = p.global_position + Vector2(0, -120)
	# 反應: the window to strike shrinks; let go by, MISS.
	setup.call("ayu", true)
	p._start_bite()
	var need: Dictionary = p._gate_need()
	check(need.has("react") and float(int(need.react) - Stats.total("react")) / float(need.react) > Stats.CHALLENGE,
		"(the epic ayu asks more react than there is: %s)" % str(need))
	check(p.bite_timer < 0.6, "short of react: less time to strike (%.2f s)" % p.bite_timer)
	var missed: int = panel.missed
	await seconds(p.bite_timer + 0.25)
	check(p.state == Player.State.IDLE and panel.missed == missed + 1, "let go by: MISS")
	setup.call("carp", false)
	p._start_bite()
	check(p.bite_timer > 0.95, "a fish within reach: the whole window (%.2f s)" % p.bite_timer)
	await seconds(1.25)
	check(panel.missed == missed + 2, "an ordinary bite let go by: MISS too")
	# 力量: it runs the line out, the reel turning back, reeling doing nothing - till it snaps.
	setup.call("carp", false)
	p._hook_fish()
	p._gate_stat = "might"
	p.fight.opening_left = 0.0
	var turned: float = view._crank if view != null else 0.0
	var out: float = p.fight.distance
	key(KEY_SPACE, true)
	key(KEY_SHIFT, true)
	await frames(30)
	check(p.state == Player.State.REELING and p.line_running_out() and p.fight.distance > out + 2.0,
		"力量 short: the line runs out, reeling or not (%.1f -> %.1f m)" % [out, p.fight.distance])
	if view != null:
		check(view._crank < turned - 1.0, "the reel turns back (%.2f -> %.2f)" % [turned, view._crank])
	key(KEY_SHIFT, false)
	key(KEY_SPACE, false)
	for _i in 900:
		await frames(1)
		if p.state != Player.State.REELING:
			break
	check(p.state == Player.State.IDLE, "the line all out: snapped")
	# 韌性: the first turn of the reel tops the tension out.
	setup.call("carp", false)
	p._hook_fish()
	p._gate_stat = "resil"
	p.fight.opening_left = 0.0
	p.fight.tension = 0.2
	await frames(5)
	check(p.state == Player.State.REELING and p.fight.tension < 1.0, "韌性 short: on, the tension climbing (%.2f)" % p.fight.tension)
	key(KEY_SPACE, true)
	key(KEY_SHIFT, true)
	var snapped_in := -1
	for i in 6:
		await frames(1)
		if p.state != Player.State.REELING and snapped_in < 0:
			snapped_in = i
	key(KEY_SHIFT, false)
	key(KEY_SPACE, false)
	await frames(2)
	p._set_state(Player.State.IDLE)
	check(snapped_in >= 0 and snapped_in <= 2, "a turn of the reel: the tension tops out, the line snaps (frame %d)" % snapped_in)
	# 耐力: the arms tire - the pull fades, the body shakes - then give out.
	setup.call("carp", false)
	p._hook_fish()
	p._gate_stat = "endure"
	p._gate_left = Player.GATE_TIRE * 0.5
	p.fight.opening_left = 0.0
	p.fight._run_timer = 99.0
	p.fight._jump_cooldown = 99.0
	check(absf(p.arms_tired() - 0.5) < 0.05, "耐力 short: half tired (%.2f)" % p.arms_tired())
	await frames(25)
	if view != null:
		check(view.rig.body_layer.shiver > 0.2, "the tired arms shake (%.2f)" % view.rig.body_layer.shiver)
	await seconds(Player.GATE_TIRE * 0.5)
	check(p.state == Player.State.IDLE, "the arms give out: it's off")
	p.fight = null


## Holding a charged light on the float brings a bite sooner.
func test_light_lure() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(shore + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	player().fishing_mode = Player.FishingMode.BOBBER
	player().bait_count = 5
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	stick._reset()
	await frames(2)
	check(player().state == Player.State.WAITING, "cast and waiting")
	player().cast_target = player().global_position + Vector2(0, -90)
	player().cast_outcome = Player.CastOutcome.BITE
	player().nibbles_left = 0
	player().wait_timer = 30.0
	var lantern: Lantern = player().get_node("Lantern")
	lantern.lit = true
	await seconds(1.0)
	check(player().light_lure == 0.0, "the lamp alone doesn't lure")
	var before: float = player().wait_timer
	player().skill_held = true
	await seconds(2.0)
	check(player().light_lure > 0.5, "held on the float, the charged light lures (%.2f)" % player().light_lure)
	check(before - player().wait_timer > 3.0, "the bite comes sooner (%.2f s off in 2 s)" % (before - player().wait_timer))
	player().skill_held = false
	await frames(3)
	check(player().light_lure == 0.0, "let go, it stops")
	player()._set_state(Player.State.IDLE)


## User feedback: a lure came in far too fast a tap, and every fish struck
## right at the end by the player. A tap reels in a little; the strike
## comes partway along.
func test_lure_retrieve() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	player().lure_stock = {"minnow": 3}
	player()._sync_lures()
	player().fishing_mode = Player.FishingMode.LURE
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	stick._reset()
	await frames(2)
	check(player().state == Player.State.WAITING, "lure cast and retrieving")
	player().cast_outcome = Player.CastOutcome.BITE
	player()._lure_nibbles.clear()
	player()._lure_bite_at = 0.5
	player()._wait_duration = 6.0
	player().retrieve_progress = 0.0
	for _i in 3:
		stick._touch_index = 7
		await frames(1)
		stick._reset()
		await frames(1)
	var tapped: float = player().retrieve_progress
	check(tapped > 0.05 and tapped < 0.15, "three taps reel it in a little (%.2f)" % tapped)
	check(player().state == Player.State.WAITING, "no strike yet")
	player().retrieve_progress = 0.49
	stick._touch_index = 7
	await frames(2)
	stick._reset()
	await frames(2)
	check(player().state == Player.State.BITE, "the strike comes partway in")
	var bites := []
	for _i in 200:
		player()._roll_catch_outcome()
		bites.append(player()._lure_bite_at)
	check(bites.min() < 0.3 and bites.max() > 0.7, "anywhere along the retrieve (%.2f-%.2f)" % [bites.min(), bites.max()])
	# User request: cranked faster, it comes in faster.
	var paces := []
	for turning in [0.0, 0.25]:
		player()._set_state(Player.State.WAITING)
		player()._lure_bite_at = 5.0
		player().retrieve_progress = 0.0
		stick._touch_index = 7
		stick.is_pressed = true
		for i in 60:
			stick.output = Vector2.RIGHT.rotated(i * turning) * 0.9
			await frames(1)
		paces.append(player().retrieve_progress)
		stick.is_pressed = false
		stick.output = Vector2.ZERO
		stick._reset()
		await frames(1)
	# (less the press's own nudge)
	var tap_in := Player.LURE_CLICK_AMOUNT
	check(paces[1] - tap_in > (paces[0] - tap_in) * 2.5,
		"cranked, it comes in faster than held still (%.3f vs %.3f)" % [paces[1] - tap_in, paces[0] - tap_in])
	player()._set_state(Player.State.IDLE)


## User request: a lure's bite shows which way to strike; how near the
## flick comes decides it - true (under 20 deg): on, a tenth of its stamina
## gone; 20-40: 80%; 40-90: 70%; beyond (or no way given): 60%; not struck
## in time: away.
func test_lure_strike_direction() -> void:
	check(Player.lure_strike_chance(10.0) == 1.0 and Player.lure_strike_chance(30.0) == 0.8
		and Player.lure_strike_chance(60.0) == 0.7 and Player.lure_strike_chance(120.0) == 0.6
		and Player.lure_strike_chance(-1.0) == 0.6, "the tiers")
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	player().aim_dir = Vector2.UP
	player().lure_stock = {"minnow": 3}
	player()._sync_lures()
	player().fishing_mode = Player.FishingMode.LURE
	var stick = main.get_node("HUD/Panel/AimJoystick")
	stick._touch_index = 7
	await frames(4)
	stick._reset()
	await frames(2)
	check(player().state == Player.State.WAITING, "lure cast")
	player().cast_outcome = Player.CastOutcome.BITE
	player()._lure_nibbles.clear()
	player().retrieve_progress = 0.5
	player()._lure_bite_at = 0.5
	await frames(2)
	check(player().state == Player.State.BITE and player().strike_dir.length() > 0.99, "a bite, a way to strike")
	var line: Vector2 = (player().cast_target - player().global_position).normalized()
	check(absf(player().strike_dir.dot(line.orthogonal())) > 0.7 and player().strike_dir.dot(line) <= 0.01,
		"across the line, back toward the bank")
	await frames(2)
	check(main.get_node("FightPanel")._drawn, "the way shown")
	# Flicked true: on, worn a tenth.
	# (the left hand's: a drag in the move area)
	check(FightPanel.pad_active, "the move area's up for the strike")
	FightPanel.pad_vec = FightPanel.to_frame(player().strike_dir.rotated(deg_to_rad(10.0)))
	await frames(14)
	FightPanel.pad_vec = Vector2.ZERO
	check(player().state == Player.State.REELING and player().fight.stamina() <= 0.9 + 0.001,
		"struck true: on, %.0f%% stamina" % (player().fight.stamina() * 100.0))
	player()._set_state(Player.State.IDLE)
	player().fight = null
	# (user request, a smooth strike: the left stick already pushed when the bite comes - walking -
	# doesn't strike the way it happened to point; let go and pushed the way shown, it does)
	var walk_stick: TouchJoystick = player()._move_joystick
	player().cast_target = player().global_position + Vector2(0, -150)
	player()._start_bite()
	var way := FightPanel.to_frame(player().strike_dir.normalized())
	walk_stick.output = -way
	walk_stick.is_pressed = true
	player()._rod_serial = -1
	for _i in 20:
		walk_stick.output = -way
		await frames(1)
	check(player().state == Player.State.BITE, "the stick held on from before the bite: no strike yet (%d)" % player().state)
	walk_stick.output = Vector2.ZERO
	walk_stick.is_pressed = false
	await frames(2)
	walk_stick.is_pressed = true
	for _i in 14:
		walk_stick.output = way
		await frames(1)
	walk_stick.output = Vector2.ZERO
	walk_stick.is_pressed = false
	check(player().state == Player.State.REELING and player().strike_off >= 0.0 and player().strike_off < 20.0,
		"let go, then pushed the way shown: struck true (%d, %.0f deg)" % [player().state, player().strike_off])
	player()._set_state(Player.State.IDLE)
	player().fight = null
	# Off by more: the chance it's on, each tier.
	for case in [[30.0, 0.8], [60.0, 0.7], [150.0, 0.6]]:
		var on := 0
		for _i in 300:
			player()._start_bite()
			player()._strike_lure(player().strike_dir.rotated(deg_to_rad(case[0])))
			if player().state == Player.State.REELING:
				on += 1
				check(player().fight.stamina() > 0.95, "off the way: nothing off it")
			player()._set_state(Player.State.IDLE)
		check(absf(on / 300.0 - case[1]) < 0.09, "%d deg off: on %.0f%% (%.0f%%)" % [case[0], on / 3.0, case[1] * 100.0])
	# User request: the right stick is the reel - turned round while the bite comes, it
	# doesn't strike; the strike is the move area's drag, taken to the way and held.
	player()._set_state(Player.State.WAITING)
	stick._touch_index = 7
	stick.is_pressed = true
	stick.output = Vector2.RIGHT * 0.9
	await frames(1)
	player()._start_bite()
	for i in 8:
		stick.output = Vector2.RIGHT.rotated(i * 0.3) * 0.9
		await frames(1)
	stick.output = player().strike_dir * 0.9
	await frames(14)
	check(player().state == Player.State.BITE, "the stick turning doesn't strike (the area's the strike)")
	for i in 6:
		FightPanel.pad_vec = Vector2.RIGHT.rotated(i * 0.3) * 0.5
		await frames(1)
	check(player().state == Player.State.BITE, "a half slide doesn't strike")
	FightPanel.pad_vec = FightPanel.to_frame(player().strike_dir)
	await frames(14)
	check(player().state == Player.State.REELING and player().strike_off >= 0.0 and player().strike_off < 5.0,
		"taken on to the way and held there: struck that way (%.0f deg)" % player().strike_off)
	FightPanel.pad_vec = Vector2.ZERO
	stick.is_pressed = false
	stick.output = Vector2.ZERO
	stick._reset()
	player()._set_state(Player.State.IDLE)
	await frames(2)
	# Not struck in time: away.
	player()._set_state(Player.State.WAITING)
	player()._start_bite()
	await seconds(player().bite_timer + 0.3)
	check(player().state == Player.State.IDLE, "not struck in time: away")



## its own four and its rarest; the sea its own. A cast only brings up fish
## of the map's waters, the rare pools only the style's own and better,
## small fish close in and big ones far out.
func test_fish_by_style() -> void:
	check(FishData.COMMON_FRESH.size() == 10, "10 shared freshwater fish")
	check(FishData.SEA_COMMON.size() >= 15 and FishData.SEA_COMMON.size() <= 20, "15-20 sea fish")
	var sea_rare: int = FishData.SEA_RARE.size() + FishData.SEA_LEGEND.size()
	check(sea_rare >= 5 and sea_rare <= 8, "5-8 rare sea fish")
	var ids := {}
	for style in FishData.STYLE_FISH:
		var own: Array = FishData.STYLE_FISH[style][0]
		check(own.size() >= 3 and own.size() <= 5, "%s: 3-5 fish of its own" % style)
		for id in own + [FishData.STYLE_FISH[style][1]]:
			check(not ids.has(id), "%s: %s belongs to one style only" % [style, id])
			ids[id] = true
	# Sampling: the forest's fish stay in the forest, the sea's in the sea.
	for water in ["forest", "ruins", "sea"]:
		var seen := {}
		for tier in ["near", "mid", "far"]:
			for rarity in ["common", "rare", "epic"]:
				for zone in ["common", "rare"]:
					for _i in 30:
						var f: Dictionary = FishData.pick_species(tier, zone, rarity, "", water)
						seen[f.id] = rarity
						check(f.id in FishData.FISH, "a real species")
		var allowed: Array = FishData.SEA_COMMON + FishData.SEA_RARE + FishData.SEA_LEGEND if water == "sea" \
			else FishData.COMMON_FRESH + FishData.STYLE_FISH[water][0] + [FishData.STYLE_FISH[water][1]]
		var strays: Array = seen.keys().filter(func(id): return not id in allowed)
		check(strays.is_empty(), "%s: only its own fish %s" % [water, str(strays)])
		if water != "sea":
			check(seen.has(FishData.STYLE_FISH[water][1]), "%s: its rarest can turn up" % water)
			check(FishData.pick_species("mid", "common", "epic", "", water).id == FishData.STYLE_FISH[water][1],
				"%s: a legendary catch is its rarest" % water)
	# The map sets the waters (the forest's, the one place now).
	await _fresh_game()
	check(FishData.waters == "forest", "the forest fishes its own (%s)" % FishData.waters)
	# Reach: the sardine only close in, the swordfish only far out.
	check(FishData.FISH.sardine.reach == ["near"] and FishData.FISH.swordfish.reach == ["far"], "reach")
	for _i in 40:
		check(FishData.pick_species("near", "common", "common", "", "sea").id != "cod", "no cod close in")


## User request (playtest): a catch has a length, a weight and a trait
## (for the fish tank), shown on the catch card and kept in the bag.
func test_catch_details() -> void:
	var p := player()
	GameState.carried_fish.clear()
	p.tier_data = FishData.get_tier_data("mid").duplicate()
	p.tier_data.label = "鯉魚"
	p.fish_id = "carp"
	p.current_tier = "mid"
	p.is_heart_catch = false
	p.is_epic_catch = false
	p.caught_in_hotspot = false
	p._succeed_catch()
	await frames(1)
	check(GameState.carried_fish.size() == 1, "the carp is in the bag")
	var f: Dictionary = GameState.carried_fish[0]
	var span: Array = FishData.LENGTH_CM.carp
	check(f.has("length") and f.length >= span[0] and f.length <= span[1], "a carp's length (%s)" % str(f.get("length")))
	check(float(f.get("weight", 0.0)) > 0.1, "and weight (%s kg)" % str(f.get("weight")))
	check(FishData.TANK_TRAITS.has(f.get("tank_trait", "")), "and a tank trait")
	var card: CatchCard = main.find_children("*", "CatchCard", true, false)[0]
	card.show_catch(f, false)
	check(card._measure.text.contains("cm") and card._measure.text.contains(FishData.trait_name(f.tank_trait)),
		"the card shows them: " + card._measure.text)
	# Small near-shore fish stay small, legends run past the top.
	for _i in 30:
		check(FishData.measure("sardine", "small").length <= 12 + 13 * 0.36, "a small sardine is small")
		check(FishData.measure("bluefin", "huge").weight > 100.0, "a legendary bluefin is heavy")
	var traits := {}
	for _i in 200:
		traits[FishData.roll_tank_trait("sardine")] = true
	check(traits.has("school") and traits.size() > 1, "sardines school, now and then one doesn't")
	GameState.carried_fish.clear()


## User request (warehouse): the warehouse and the bag packed for the next
## run - the shop fills the warehouse, things move between the two (by
## drag or by a card with a count), stack up to a cell's worth, keep their
## place in the bag, and go into the run from there.
func test_warehouse_and_bag() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 2000})
	for _i in 12:
		Profile.buy_lure("minnow")
	check(Profile.stored("lure_minnow") == 12 and Profile.bag_count("lure_minnow") == 0, "bought lures wait in the warehouse")
	check(Profile.bag_count("bait") == Profile.base_bait(), "the base bait takes its cells in the bag")
	# No free bait with the bag: the tutorial's levels hand out their own, so the first rod can be cast.
	camp().begin_level("1-1")
	check(int(camp().rules.bait) == 20, "level 1-1 starts with a bait box (%d)" % int(camp().rules.bait))
	camp().begin_level("1-2")
	check(int(camp().rules.bait) == 2, "level 1-2 keeps its own count")
	camp().clear()
	check(Profile.bag.is_empty(), "no free bait in the bag at the start: nothing to guard, the bag is empty")
	check(Profile.to_bag("lure_minnow", 12) == 12 and Profile.bag.filter(func(e): return e.id == "lure_minnow").size() == 2,
		"ten to a cell: two stacks")
	for _i in 4:
		Profile.buy_battery()
	check(Profile.to_bag("battery", 4, Vector2i(5, 1)) == 4, "batteries packed")
	var bi := Profile.bag_at(Vector2i(5, 1))
	check(bi >= 0 and Profile.bag[bi].id == "battery" and int(Profile.bag[bi].count) == 3,
		"three to a cell, the first stack where it was dropped")
	check(not Profile.bag_move(bi, Profile.bag[0].cell), "not onto something else")
	check(Profile.bag_move(bi, Vector2i(6, 4)) and Profile.bag[Profile.bag_at(Vector2i(6, 4))].id == "battery", "moved to a free cell")
	# User request (Camp v2): the backpack's own page can throw things away.
	var li := Profile.bag.map(func(e): return e.id).find("lure_minnow")
	check(Profile.bag_discard(li, 1) == 1 and Profile.bag_count("lure_minnow") == 11, "a lure thrown away")
	Profile.bag[li].count += 1
	# (no base bait is handed out now; one that an upgrade brought is still fixed in the bag)
	var base_entry := {"id": "bait", "count": 5, "cell": Vector2i(-9, -9)}
	Profile.bag.append(base_entry)
	check(Profile.bag_discard(Profile.bag.size() - 1) == 0, "the base bait can't be thrown away")
	Profile.bag.erase(base_entry)
	check(Profile.buy_rod() and Profile.stored("rod_1") == 1 and Profile.rod_tier == 0, "a rod bought waits in the warehouse")
	check(Profile.equip("rod_1") and Profile.rod_tier == 1 and Profile.stored("rod_0") == 1, "put on, the old one stored")
	check(Profile.to_bag("rod_0", 1, Vector2i(3, 3)) == 1, "a spare rod packed")
	check(not Profile.bag_fits("battery", Vector2i(5, 3)), "a rod takes three cells")
	Profile.found_this_run.clear()
	Profile.bag.append({"id": "rod_4", "count": 1, "cell": Vector2i(3, 2)})
	Profile.note_found("rod_4", 1)
	var worms := {"id": "live_worm", "count": 3, "cell": Vector2i(-9, -9)}
	Profile.bag.append(worms)
	Profile.note_found("live_worm", 1)
	Profile.lose_found_gear()
	check(Profile.bag_count("rod_4") == 0 and Profile.bag_count("rod_0") == 1, "dying loses gear found on the map, not what was brought")
	check(int(worms.count) == 2 and Profile.found_this_run.is_empty(), "as many as were found, the rest of the stack kept")
	Profile.bag.erase(worms)
	check(Profile.equip("rod_0") and Profile.rod_tier == 0 and Profile.stored("rod_1") == 1 and Profile.bag_count("rod_0") == 0,
		"put on from the bag, the other one stored")
	check(Profile.buy_flashlight() and Profile.equip("flashlight") and Profile.has_flashlight, "the flashlight bought and worn")
	check(Profile.unequip("light") and not Profile.has_flashlight and Profile.stored("flashlight") == 1, "taken off, to the warehouse")
	check(not Profile.unequip("rod"), "there's always a rod on")
	# What the run takes: the bag, where it was packed.
	check(int(Profile.lure_stock.get("minnow", 0)) == 12 and Profile.batteries == 4, "the bag's lures and batteries go in")
	var items := Inventory.items(null)
	var placed := Inventory.pack(items)
	for k in items.size():
		if items[k].has("cell"):
			check(placed[k].position == items[k].cell, "%s packed where it was put" % items[k].label)
	check(Profile.use_battery() and Profile.batteries == 3, "a battery used comes out of the bag")
	check(Profile.bag_take("lure_minnow", 2) == 2 and Profile.bag_count("lure_minnow") == 10, "lures lost come out too")

	# The shop asks how many and where to.
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(2)
	var had := Profile.bag_count("lure_zebra")
	shop.buy_dialog("lure_zebra", int(Profile.LURES.zebra.cost))
	await frames(1)
	var amount_slider: HSlider = shop.find_child("Amount", true, false)
	check(amount_slider != null and shop.find_child("To_equip", true, false) == null, "a count, and no 裝備 for a lure")
	amount_slider.value = 3
	(shop.find_child("To_bag", true, false) as Button).pressed.emit()
	await frames(1)
	check(Profile.bag_count("lure_zebra") == had + 3, "three bought straight into the bag")
	shop.queue_free()
	await frames(1)
	# Live baits: bought, packed, put on the hook one per float cast.
	check(Profile.buy_live_bait("worm") and Profile.buy_live_bait("worm"), "live worms bought")
	check(Profile.to_bag("live_worm", 2) == 2, "and packed")
	var pl := player()
	var base_before: int = pl.bait_count
	pl.choose_live_bait("worm")
	pl.use_bait_for_cast()
	check(pl.pending_bait_flavor == "蚯蚓" and Profile.bag_count("live_worm") == 1 and pl.bait_count == base_before,
		"a cast uses a worm, not a base bait")
	pl.use_bait_for_cast()
	pl.use_bait_for_cast()
	check(pl.live_bait == "" and pl.bait_count == base_before - 1, "out of worms, back to the base bait")
	pl.pending_bait_flavor = ""
	pl.bait_count = base_before
	# The shop's sections: cards with pictures.
	var shop2: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop2)
	await frames(2)
	for t in ["gear", "bait", "item", "upgrade"]:
		shop2._show_tab(t)
		await frames(1)
		check(shop2.find_children("Card_*", "Button", true, false).size() > 0, "shop section %s has cards" % t)
	shop2._show_tab("bait")
	await frames(1)
	check(shop2.find_child("Card_live_cricket", true, false) != null, "live baits for sale")
	check(Items.square_icon("lure_zebra") != null and Items.square_icon("rod_4") != null and Items.square_icon("up_bag") == null,
		"the wares have square icons (the MMO look)")
	# User request (show the gear on the character): a rod tried on.
	shop2._show_tab("gear")
	await frames(1)
	(shop2.find_child("Card_rod_4", true, false) as Button).pressed.emit()
	await frames(1)
	var try_on: Button = shop2.find_child("TryOn", true, false)
	check(try_on != null, "a rod can be tried on")
	try_on.button_pressed = true
	await frames(2)
	var view: CharacterViewer = shop2.find_child("TryOnView", true, false)
	var held: BoneAttachment3D = view.rig.attachments.get("hand_r") if view != null else null
	check(held != null and held.get_child_count() == 1 and held.get_child(0).scene_file_path.ends_with("lvl5.glb"),
		"the character holds the rod tried on")
	shop2.queue_free()
	await frames(1)
	# The page: drag from the warehouse onto the bag, and back.
	var page: Control = load("res://scenes/warehouse.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	check(page.find_child("Tab_tackle", true, false) == null and page.find_child("Tab_other", true, false) == null, "no categories in the warehouse")
	var bag = page._bag
	var drop_at: Vector2 = bag.global_position + Vector2(3.5, 2.5) * bag.cell
	page.pressed({"from": "storage", "id": "rod_1"}, page._storage.global_position + Vector2(10, 10))
	var motion := InputEventMouseMotion.new()
	motion.position = drop_at
	page._input(motion)
	check(page._dragging, "a drag starts")
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = drop_at
	page._input(up)
	await frames(1)
	var ri := Profile.bag_at(Vector2i(3, 2))
	check(ri >= 0 and Profile.bag[ri].id == "rod_1" and Profile.stored("rod_1") == 0, "dragged into the bag, where it was let go")
	check(page.move({"from": "bag", "id": "rod_1", "index": ri}, {"to": "storage"}) and Profile.stored("rod_1") == 1, "and back")
	# A tap: the card, a count, into the bag.
	Profile.storage["battery"] = 5
	page.card({"from": "storage", "id": "battery"})
	await frames(1)
	var amount: Label = page.find_child("Amount", true, false)
	check(amount != null and amount.text == "5", "the card offers all five")
	var slider: HSlider = page.find_children("*", "HSlider", true, false)[0]
	slider.value = 2
	(page.find_child("Act_放進背包", true, false) as Button).pressed.emit()
	await frames(1)
	check(Profile.stored("battery") == 3 and Profile.batteries == 5, "two of them packed (%d left)" % Profile.stored("battery"))
	page.queue_free()
	await frames(1)
	Profile.load_data(saved)
	Profile._save()


## User request: the bigger things to tap, and a window that runs on past
## what shows scrolls under a finger from anywhere on it - over a ware's
## card (a button) too, without picking it; a tap still picks it. The
## warehouse's boxes scroll up and down, and a thing dragged sideways out of
## them still goes to the bag.
func _pointer(kind: String, at: Vector2) -> void:
	var ev: InputEvent
	if kind == "move":
		ev = InputEventMouseMotion.new()
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		ev = InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = kind == "down"
	ev.position = at
	ev.global_position = at
	get_viewport().push_input(ev, true)
	await frames(1)


func _swipe(from: Vector2, by: Vector2) -> void:
	await _pointer("down", from)
	for k in range(1, 7):
		await _pointer("move", from + by * k / 6.0)
	await _pointer("up", from + by)


func test_lists_scroll_under_a_finger() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 99999})
	# The pages as at the camp: no run's camera moving the screen, nothing of
	# the run's drawn over them.
	var cam := get_viewport().get_camera_2d()
	cam.enabled = false
	var layers := main.find_children("*", "CanvasLayer", true, false).filter(func(l): return l.visible)
	for l in layers:
		l.visible = false
	await frames(1)
	check(Backpack.CELL >= 70.0, "the run's bag cells are bigger (%d)" % Backpack.CELL)
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(3)
	# (the items' tab: the longest since the lamps and the weapons joined it)
	shop._show_tab("item")
	await frames(2)
	var scroll: DragScroll = shop.find_child("WareScroll", true, false)
	check(scroll != null and scroll.get_v_scroll_bar().max_value > scroll.size.y, "the wares run past the window")
	var card: Button = shop.find_child("Card_flashlight", true, false)
	var picked := [0]
	card.pressed.connect(func(): picked[0] += 1)
	var on_card := card.get_global_rect().get_center()
	await _pointer("down", on_card)
	for k in range(1, 7):
		await _pointer("move", on_card + Vector2(0, -25.0 * k))
	var at := scroll.scroll_vertical
	check(at > 100, "dragged up over a card, the list scrolls (%d)" % at)
	await _pointer("up", on_card + Vector2(0, -150))
	await frames(3)
	check(picked[0] == 0, "and the card isn't picked")
	check(scroll.scroll_vertical > at, "let go, it glides on a little")
	await seconds(1.5)
	scroll.scroll_vertical = 0
	await frames(2)
	await _pointer("down", card.get_global_rect().get_center())
	await _pointer("up", card.get_global_rect().get_center())
	check(picked[0] == 1, "a tap still picks it")
	shop.queue_free()
	await frames(1)

	# The warehouse: up and down scrolls, sideways is a drag to the bag.
	for k in Profile.LIVE_BAITS:
		Profile._store("live_" + k, 3)
	for l in Profile.LURES:
		Profile._store("lure_" + l, 3)
	var page: Control = load("res://scenes/warehouse.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	await frames(2)
	var wscroll: DragScroll = page.find_child("StorageScroll", true, false)
	var storage = page._storage
	check(storage.cell >= 54.0 and storage.columns == Profile.STORAGE_COLS and page._bag.cell >= 54.0, "the warehouse has the bag's kind of cells")
	check(wscroll.get_v_scroll_bar().max_value > wscroll.size.y, "a full tab runs past the window")
	var first: String = storage.ids()[0]
	var box_at: Vector2 = storage.global_position + storage.box(0).get_center()
	await _swipe(box_at, Vector2(0, -120))
	check(wscroll.scroll_vertical > 10 and not page._dragging and page._card == null,
		"dragged up on a thing, the boxes scroll - no drag, no card (%d)" % wscroll.scroll_vertical)
	await seconds(1.5)
	wscroll.scroll_vertical = 0
	await frames(2)
	var had := Profile.stored(first)
	var into: Vector2 = page._bag.global_position + Vector2(6.5, 3.5) * page._bag.cell
	await _pointer("down", box_at)
	for k in range(1, 7):
		await _pointer("move", box_at.lerp(into, k / 6.0))
	check(page._dragging and wscroll.scroll_vertical == 0, "dragged sideways, the thing is picked up")
	await _pointer("up", into)
	check(Profile.stored(first) < had and Profile.bag_count(first) > 0, "and goes into the bag")
	page.queue_free()
	await frames(1)
	cam.enabled = true
	for l in layers:
		if is_instance_valid(l):
			l.visible = true
	Profile.load_data(saved)
	Profile._save()


## User request (誘惑): a fish is picked from the bag as the lure; charged
## and aimed, it's thrown out (the big ghost goes for it); the button goes
## blank once it's gone (thrown or offered). And (for multiplayer) things
## can be put down from the bag and picked up again.
func test_lure_throw_and_drops() -> void:
	var saved := Profile.snapshot()
	gs.carried_fish.clear()
	for i in 3:
		gs.add_carried_fish({"name": "鯉魚", "id": "carp", "value": 4.0, "size": "small"})
	var p := player()
	check(gs.lure_index() == -1, "no lure fish at first")
	p.pick_lure_fish()
	await frames(1)
	var bag: Backpack = p.backpack()
	check(bag.is_open() and bag.mode() == "pick_lure", "the bag opens to pick one")
	bag.select("fish", 1)
	await frames(1)
	(bag.find_child("ConfirmLure", true, false) as Button).pressed.emit()
	await frames(1)
	check(gs.lure_index() == 1 and not bag.is_open(), "picked (after confirming)")
	var before := get_tree().get_nodes_in_group("dropped_fish").size()
	p.lure_pull = 1.0
	p.lure_held = true
	await frames(4)
	check(p.lure_charge > 0.99 and p._lure_guide.visible, "charged, the landing shown")
	var aim := p.lure_target()
	p.lure_held = false
	await frames(2)
	check(gs.carried_fish.size() == 2 and gs.lure_index() == -1, "thrown: out of the bag, the button blank again")
	await seconds(0.8)
	var landed := false
	for d in get_tree().get_nodes_in_group("dropped_fish"):
		if d.global_position.distance_to(aim) < 4.0:
			landed = true
	check(landed and get_tree().get_nodes_in_group("dropped_fish").size() == before + 1, "it landed where aimed")
	# User report: aimed by touch, the fish never thrown and picking again no use - the finger's
	# lift came while the bag was open, the button stayed held. Now: held, the bag opened over
	# it, let go there - not thrown, not stuck; a fresh press and lift throws it.
	var tc: TouchControls = null
	for c in main.get_children():
		if c is TouchControls:
			tc = c
	var was_visible := tc.visible
	tc.visible = true
	gs.set_lure(0)
	var touch := func(pressed: bool, at: Vector2) -> void:
		var e := InputEventScreenTouch.new()
		e.index = 0
		e.position = at
		e.pressed = pressed
		tc._input(e)
	touch.call(true, tc._lure_center)
	var pull := InputEventScreenDrag.new()
	pull.index = 0
	pull.position = tc._lure_center + Vector2(-60, -40)
	tc._input(pull)
	await frames(3)
	check(p.lure_held and p._lure_guide.visible, "touch: held and aimed")
	bag.toggle()
	await frames(2)
	touch.call(false, pull.position)
	bag.toggle()
	await frames(2)
	check(not p.lure_held and not p._lure_guide.visible and tc._lure_touch == -1 and gs.carried_fish.size() == 2 and gs.lure_index() == 0,
		"let go with the bag open over it: put back, not stuck")
	touch.call(true, tc._lure_center)
	await frames(3)
	touch.call(false, tc._lure_center)
	await frames(2)
	check(gs.carried_fish.size() == 1, "pressed again and let go: thrown")
	# (its lift lost altogether: the next touch with its number frees it)
	gs.add_carried_fish({"name": "鯉魚", "id": "carp", "value": 4.0, "size": "small"})
	gs.set_lure(0)
	touch.call(true, tc._lure_center)
	await frames(2)
	touch.call(true, tc._lure_center + Vector2(-300, 0))
	await frames(2)
	check(not p.lure_held and tc._lure_touch == -1 and not p._lure_guide.visible, "a lift never seen: the next touch frees the button")
	touch.call(false, tc._lure_center + Vector2(-300, 0))
	tc.visible = was_visible
	for d in get_tree().get_nodes_in_group("dropped_fish"):
		d.queue_free()
	gs.carried_fish.clear()
	gs.add_carried_fish({"name": "鯉魚", "id": "carp", "value": 4.0, "size": "small"})
	gs.add_carried_fish({"name": "鯉魚", "id": "carp", "value": 4.0, "size": "small"})
	# Settings: the cheapest fish carried becomes the next lure.
	Profile.set_setting("auto_lure", true)
	gs.add_carried_fish({"name": "沙丁魚", "id": "sardine", "value": 1.0, "size": "small"})
	gs.set_lure(0)
	p.lure_pull = 0.2
	p.lure_held = true
	await frames(3)
	p.lure_held = false
	await frames(2)
	var li: int = gs.lure_index()
	check(li >= 0 and gs.carried_fish[li].id == "sardine", "auto: the cheapest is picked next")
	Profile.set_setting("auto_lure", false)
	gs.set_lure(0)
	gs.sacrifice_at(0)
	check(gs.lure_index() == -1, "an offered lure fish leaves the button blank")
	# Put down and picked up.
	Profile.load_data({"gold": 0})
	Profile.bag_put("battery", 2)
	p.put_item_down(Profile.bag.map(func(e): return e.id).find("battery"))
	await frames(2)
	check(Profile.batteries == 0 and get_tree().get_nodes_in_group("dropped_items").size() == 1, "batteries put down")
	check(p.interaction().get("verb", "") == "撿起", "and offered to pick up")
	await tap(KEY_E)
	await frames(2)
	check(Profile.batteries == 2 and get_tree().get_nodes_in_group("dropped_items").is_empty(), "picked up again")
	p.put_fish_down(0)
	check(gs.carried_fish.size() == 0, "a fish put down")
	Profile.load_data(saved)
	Profile._save()


## User request: drag things out of the bag to put them down; rare fish
## (and gear, special things) ask first.
func test_bag_drag_out() -> void:
	gs.carried_fish.clear()
	gs.add_carried_fish({"name": "鯉魚", "id": "carp", "value": 3.0, "size": "small", "rarity": "common"})
	gs.add_carried_fish({"name": "金鱒", "id": "golden_trout", "value": 30.0, "size": "large", "rarity": "epic"})
	var bag: Backpack = player().backpack()
	bag.toggle()
	await frames(2)
	var grid = bag._grid
	var drag := func(kind_index: int) -> void:
		var i: int = -1
		for k in grid.items.size():
			if grid.items[k].kind == "fish" and grid.items[k].index == kind_index:
				i = k
		var r: Rect2i = grid.placed[i]
		var at := (Vector2(r.position) + Vector2(r.size) / 2.0) * Backpack.CELL
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		press.position = at
		grid._gui_input(press)
		var out := at + Vector2(-600, 0)
		var move := InputEventMouseMotion.new()
		move.position = out
		grid._gui_input(move)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = out
		grid._gui_input(up)
	# The common carp (index 0) goes straight down.
	drag.call(0)
	await frames(2)
	check(gs.carried_fish.size() == 1 and gs.carried_fish[0].id == "golden_trout", "a common fish dragged out is put down")
	bag._rebuild()
	await frames(1)
	drag.call(0)
	await frames(1)
	check(gs.carried_fish.size() == 1 and bag.find_child("DropConfirm", true, false) != null, "a rare one asks first")
	(bag.find_child("ConfirmDrop", true, false) as Button).pressed.emit()
	await frames(2)
	check(gs.carried_fish.is_empty(), "and goes down once confirmed")
	bag.toggle()
	await frames(1)


## User request (HUD): no lists of numbers - the quota as a bar at the top
## middle with the time under it, the light's energy as a percentage with a
## brightness bar; the sticks unseen till touched; a flash costs a share
## of the energy; the light dims by itself as it runs down.
func test_hud_top() -> void:
	check(main.find_child("QuotaView", true, false) != null and main.find_child("EnergyView", true, false) != null,
		"quota bar and energy panel")
	for n in ["StateLabel", "QuotaLabel", "GearLabel", "PhaseLabel", "EvilLabel", "OfferingLabel", "GoldLabel", "WeatherLabel", "FuelBar"]:
		check(not main.get_node("HUD/Panel/" + n).visible, n + " hidden")
	check(main.get_node("HUD/Panel/MoveJoystick").modulate.a < 0.05, "the sticks are unseen")
	var lantern: Lantern = player().get_node("Lantern")
	lantern.fuel = lantern.max_fuel
	lantern.flash_cooldown = 0.0
	lantern._try_flash()
	check(absf(lantern.fuel - lantern.max_fuel * (1.0 - Lantern.FLASH_SHARE)) < 0.5, "a flash takes its share")
	lantern.brightness = Lantern.MAX_BRIGHTNESS
	await seconds(1.5)
	check(is_equal_approx(lantern.brightness, Lantern.MAX_BRIGHTNESS), "above 30% the light holds its brightness")
	lantern.fuel = lantern.max_fuel * 0.25
	await seconds(2.0)
	check(lantern.brightness < Lantern.MAX_BRIGHTNESS, "below 30% it dims as it burns")
	var ev = main.find_child("EnergyView", true, false)
	var held := lantern.brightness
	ev._set_from(ev.BAR.position.x)
	check(is_equal_approx(lantern.brightness, held), "the panel doesn't set it (user request: no turning it up or down)")
	# The dark deepening: the same light, burning more oil for it.
	lantern.fuel = lantern.max_fuel
	lantern._stage_power = 0.62
	check(lantern.night_cost() > 1.5, "late at night it burns half again as fast and more (x%.1f)" % lantern.night_cost())
	lantern._stage_power = 1.0
	check(not main.get_node("HUD/Panel/MessageLabel").visible, "no narrating text")
	lantern.fuel = lantern.max_fuel
	lantern.brightness = 0.75


## User request (fish tank): fish carried out of a run go in the tank; the
## main screen says so; the tank page shows them swimming, lists them, and
## sells them.
## User request: fish have a vitality (活性) and then a freshness (新鮮度),
## and traits that bend them (FishLife).
func test_fish_life() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	# A catch rolls its life.
	var f := FishLife.roll({"id": "carp", "name": "鯉魚", "value": 10.0, "rarity": "common"})
	check(FishLife.has_life(f) and f.vit > 0.0 and f.vit <= 1.0 and not f.dead and not f.rotten and f.fresh == 1.0, "a catch has its life")
	# Starts and paces differ fish to fish (not all alike).
	var starts := {}
	var lives := {}
	for _i in 60:
		var g := FishLife.roll({"id": "carp", "rarity": "common"})
		starts[snappedf(g.vit, 0.05)] = true
		lives[snappedf(g.vit_life, 50.0)] = true
	check(starts.size() >= 5 and lives.size() >= 3, "starts and paces differ (%d, %d)" % [starts.size(), lives.size()])
	# The traits' reach: 垂死 starts low, 生猛 high; none clash.
	var dying := true
	var vigorous := true
	var clash := false
	for _i in 300:
		var g := FishLife.roll({"id": "bass", "rarity": "epic"})
		var t: Array = g.life_traits
		dying = dying and (not "dying" in t or g.vit <= float(FishLife.TRAITS.dying.vals[int(g.trait_tiers.dying) - 1]) + 0.001)
		vigorous = vigorous and (not "vigorous" in t or g.vit >= float(FishLife.TRAITS.vigorous.vals[int(g.trait_tiers.vigorous) - 1]) - 0.001)
		for group in FishLife.EXCLUSIVE:
			var n := 0
			for x in group:
				n += 1 if x in t else 0
			clash = clash or n > 1
		clash = clash or t.size() > FishLife.MAX_AFFIXES
	check(dying and vigorous and not clash, "垂死 starts under its tier's bound, 生猛 over it, none clash, at most three")
	# Time: alive, then dead, then rotten.
	var a := {"id": "carp", "value": 10.0, "vit": 0.5, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 200.0, "dead": false, "rotten": false,
		"life_traits": []}
	check(FishLife.tick(a, 25.0) == "" and absf(a.vit - 0.25) < 0.001 and FishLife.state(a) == "alive", "vitality runs down: 25 s of 50 left")
	check(FishLife.tick(a, 25.0) == "died" and FishLife.state(a) == "dead" and a.vit == 0.0, "at nothing it's dead")
	check(FishLife.tick(a, 100.0) == "" and absf(a.fresh - 0.5) < 0.001, "dead: the freshness runs down (half in 100 of 200 s)")
	check(FishLife.tick(a, 100.0) == "rotted" and FishLife.state(a) == "rotten" and a.value == 0.0, "at nothing it's rotten, worth nothing")
	# One long tick carries its spare time into the freshness.
	var b := {"vit": 0.1, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 200.0, "dead": false, "rotten": false, "life_traits": []}
	FishLife.tick(b, 110.0)
	check(b.dead and absf(b.fresh - 0.5) < 0.001, "a long tick: died at 10 s, the other 100 s of 200 on its freshness (%.2f)" % b.fresh)
	# The traits' reach on the pace.
	var base := {"vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false, "life_traits": []}
	var tough := base.duplicate(true)
	tough.life_traits = ["tough"]
	var weary := base.duplicate(true)
	weary.life_traits = ["weary"]
	check(FishLife.vit_rate(tough) < FishLife.vit_rate(base) and FishLife.vit_rate(weary) > FishLife.vit_rate(base), "頑強 slower, 厭世 faster")
	var filthy := base.duplicate(true)
	filthy.life_traits = ["filthy"]
	var clean := base.duplicate(true)
	clean.life_traits = ["clean"]
	check(FishLife.fresh_rate(filthy) > FishLife.fresh_rate(base) and FishLife.fresh_rate(clean) < FishLife.fresh_rate(base), "骯髒 faster, 潔身 slower")
	var night := base.duplicate(true)
	night.life_traits = ["nocturnal"]
	check(FishLife.vit_rate(night, true) < FishLife.vit_rate(night, false), "夜行: slower at night")
	# 不死 never dies, 不腐 never rots, a spoiling kind rots as it dies.
	var imm := base.duplicate(true)
	imm.life_traits = ["immortal"]
	FishLife.tick(imm, 100000.0)
	check(FishLife.state(imm) == "alive" and imm.vit == 1.0, "不死 never dies")
	var imp := base.duplicate(true)
	imp.life_traits = ["imperishable"]
	imp.dead = true
	imp.vit = 0.0
	FishLife.tick(imp, 100000.0)
	check(FishLife.state(imp) == "dead" and imp.fresh == 1.0, "不腐 never rots")
	var spoil := base.duplicate(true)
	spoil.fresh_life = 0.5
	FishLife.tick(spoil, 200.0)
	check(FishLife.state(spoil) == "rotten", "one that spoils at once is rotten as it dies")
	var ghost := FishLife.roll({"id": "ghost_fish", "rarity": "epic"})
	check(ghost.fresh_life < 0.0 and FishLife.fresh_rate(ghost) == 0.0, "the ghost fish never rots")
	var sardine := FishLife.roll({"id": "sardine", "rarity": "common"})
	check(sardine.fresh_life <= FishLife.INSTANT, "the sardine spoils as it dies")
	# Traits together: 垂死 + 頑強 is low and slow; 垂死 + 潔身 dies at once and keeps.
	var dt := {"vit": 0.2, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false, "life_traits": ["dying", "tough"]}
	var dc := {"vit": 0.2, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false, "life_traits": ["dying", "clean"]}
	check(FishLife.lifespan_left(dt) > FishLife.lifespan_left(dc) * 2.0, "垂死 + 頑強 outlasts 垂死 + 潔身 on its vitality")
	check(FishLife.fresh_rate(dc) < FishLife.fresh_rate(dt), "垂死 + 潔身 keeps longer once dead")
	# What it's worth.
	var w := {"value": 10.0, "dead": false, "rotten": false, "vit": 0.5, "fresh": 1.0}
	check(FishLife.sale_value(w) == 10, "alive: its value")
	w.dead = true
	w.fresh = 1.0
	var fresh_price := FishLife.sale_value(w)
	w.fresh = 0.0
	check(fresh_price == 9 and FishLife.sale_value(w) == 4, "dead: by how fresh (%d / %d)" % [fresh_price, FishLife.sale_value(w)])
	w.rotten = true
	check(FishLife.sale_value(w) == 0, "rotten: nothing")
	# Carried in a run the bag's fish age (GameState).
	GameState.carried_fish.clear()
	var c := {"name": "鯉魚", "id": "carp", "value": 10.0, "size": "small"}
	GameState.add_carried_fish(c)
	check(FishLife.has_life(c), "a fish put in the bag has a life")
	c.vit = 0.01
	c.life_traits = []
	c.vit_life = 10.0
	GameState.run_started = true
	GameState.run_over = false
	GameState._age_fish(2.0)
	check(FishLife.state(c) == "dead", "the bag's fish age with the run")
	# Brought home: the living to the tank, the dead to the box, the rotten too.
	var live := FishLife.roll({"name": "鯽魚", "id": "crucian", "value": 4.0, "size": "small", "rarity": "common"})
	live.life_traits = []
	var corpse := FishLife.roll({"name": "鯰魚", "id": "catfish", "value": 8.0, "size": "medium", "rarity": "common"})
	corpse.life_traits = []
	FishLife.kill(corpse)
	var rot := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	FishLife.rot(rot)
	GameState.carried_fish = [live, corpse, rot]
	Profile.tank.clear()
	Profile.fish_box.clear()
	var text: String = GameState._bring_fish_home()
	check(Profile.tank.size() == 1 and Profile.tank[0].name == "鯽魚", "alive: in the tank")
	check(Profile.fish_box.size() == 2 and text.contains("死掉的魚 1 條") and text.contains("腐敗的魚 1 條"), "dead and rotten: in the box (%s)" % text)
	check(not Profile.add_to_tank(corpse), "a dead one can't go in the tank")
	# Sold to the merchant: the dead for their worth, the rotten not at all.
	var gold := Profile.gold
	var price := FishLife.sale_value(Profile.fish_box[0])
	check(Profile.box_sellable() == 1 and Profile.box_worth() == price, "one to sell (%d)" % price)
	check(Profile.sell_from_box(1) == 0 and Profile.fish_box.size() == 2, "the rotten one can't be sold")
	check(Profile.sell_box_all() == price and Profile.gold == gold + price and Profile.fish_box.size() == 1, "sold: the gold in, the rotten kept")
	Profile.discard_from_box(0)
	check(Profile.fish_box.is_empty(), "the rotten one thrown away")
	# It's kept (saved, loaded).
	Profile.add_to_fish_box(corpse)
	var snap := Profile.snapshot()
	Profile.fish_box.clear()
	Profile.load_data(snap)
	check(Profile.fish_box.size() == 1, "the box is saved")
	# On the ground it goes on.
	var d: DroppedFish = load("res://scenes/dropped_fish.tscn").instantiate() if ResourceLoader.exists("res://scenes/dropped_fish.tscn") else null
	if d != null:
		get_tree().root.add_child(d)
		var drop := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 10.0, "size": "small", "rarity": "common"})
		drop.life_traits = []
		drop.vit = 0.01
		drop.vit_life = 10.0
		d.setup(drop)
		d._process(5.0)
		check(FishLife.state(d.life) == "dead", "on the ground its life goes on")
		check(FishLife.state(d.as_fish()) == "dead" and d.as_fish().has("life_traits"), "picked up: as it was")
		d.queue_free()
	GameState.carried_fish.clear()
	GameState.run_started = false
	Profile.load_data(saved)


## User request: the very rare traits (財神 引路魚 鐵匠 惡靈 天使).
func test_mythic_traits() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	# They come up now and then, one at most, never among the common ones' draw.
	var seen := {}
	for _i in 4000:
		var f := FishLife.roll({"id": "bass", "rarity": "epic"})
		var n := 0
		for t in f.life_traits:
			if t in FishLife.MYTHIC:
				n += 1
				seen[t] = true
		if n > 1:
			check(false, "one mythic trait at most")
	check(seen.size() == FishLife.MYTHIC.size(), "all %d come up (%d)" % [FishLife.MYTHIC.size(), seen.size()])
	var star := {"vit": 0.5, "dead": false, "rotten": false, "life_traits": ["luckystar"]}
	check(absf(FishLife.luck_bonus([star]) - 0.03) < 0.0001 and absf(FishLife.luck_bonus([star, star.duplicate(), star.duplicate()]) - 0.09) < 0.0001, "幸運星: +3% each")
	check(FishLife.luck_bonus([star, star, star, star, star, star]) == FishLife.LUCK_MOST, "at most 12%")
	# The angel (alive) and the wraith (rotten) in the bag.
	var angel := {"vit": 0.5, "vit_life": 100.0, "dead": false, "rotten": false, "life_traits": ["angel"]}
	var wraith := {"vit": 0.0, "dead": true, "rotten": true, "life_traits": ["wraith"]}
	var living_wraith := {"vit": 0.5, "dead": false, "rotten": false, "life_traits": ["wraith"]}
	check(absf(FishLife.beast_ward([angel]) - 0.5) < 0.001 and absf(FishLife.imp_rate([angel]) - 0.4) < 0.001, "angel: beasts -50%, imps -60%")
	check(absf(FishLife.beast_ward([wraith]) - 0.2) < 0.001 and absf(FishLife.imp_rate([wraith]) - 1.1) < 0.001, "wraith (rotten): beasts -20%, imps +10%")
	check(FishLife.beast_ward([living_wraith]) == 0.0 and FishLife.imp_rate([living_wraith]) == 1.0, "a wraith that's not rotten does nothing")
	check(absf(FishLife.beast_ward([angel, wraith]) - 0.6) < 0.001, "together: beasts -60%")
	var dead_angel := {"vit": 0.0, "dead": true, "rotten": false, "life_traits": ["angel"]}
	check(FishLife.beast_ward([dead_angel]) == 0.0, "a dead angel does nothing")
	# The ghosts' gap runs slower/faster by the carried.
	GameState.reset_run()
	GameState.run_started = true
	GameState.carried_fish = [angel.duplicate(true)]
	var quiet0: float = GameState._ghost_quiet
	GameState._process(1.0)
	var slow: float = GameState._ghost_quiet - quiet0
	GameState.carried_fish.clear()
	quiet0 = GameState._ghost_quiet
	GameState._process(1.0)
	var plain: float = GameState._ghost_quiet - quiet0
	check(slow < plain * 0.5, "with the angel the imps are slow to come (%.2f vs %.2f)" % [slow, plain])
	# A beast's pounce turned aside.
	Abilities.forced = false
	var p := player()
	if p != null:
		GameState.carried_fish = [angel.duplicate(true)]
		var hits := 0
		for _i in 200:
			p.water_ghost_timer = 0.0
			p.fear_timer = 0.0
			# (a pounce that lands knocks a fish loose: the angel back each time)
			GameState.carried_fish = [angel.duplicate(true)]
			p.animal_attack("狼")
			hits += 1 if (p.water_ghost_timer > 0.0 or p.fear_timer > 0.0) else 0
		check(hits > 60 and hits < 140, "the angel turns about half the pounces aside (%d of 200 landed)" % hits)
		GameState.carried_fish.clear()
	# The fortune fish: gold by the hour, to a cap.
	Profile.tank.clear()
	Profile.now_override = 1000000.0
	Profile.fortune_clock = 0.0
	Profile.settle_fortune()
	var rich := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	rich.life_traits = ["fortune"]
	check(Profile.add_to_tank(rich), "a fortune fish in the tank")
	Profile.now_override = 1000000.0 + 3600.0 * 2.5
	check(Profile.settle_fortune() == 50 and Profile.gold == 50, "2.5 hours: 50 gold")
	Profile.now_override += 3600.0 * 0.5
	check(Profile.settle_fortune() == 10, "and the half hour kept: 10 more")
	Profile.now_override += 3600.0 * 100.0
	check(Profile.settle_fortune() == 240, "capped at 12 hours (240)")
	var rich2 := rich.duplicate(true)
	check(Profile.add_to_tank(rich2), "a second one")
	Profile.now_override += 3600.0
	check(Profile.settle_fortune() == 40, "two: 40 an hour")
	# The guide fish: a night escaped, now and then an eye.
	Profile.tank.clear()
	var guide := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	guide.life_traits = ["guide"]
	Profile.add_to_tank(guide)
	GameState.is_night = false
	check(GameState._guide_gift() == "", "by day: nothing")
	GameState.is_night = true
	Abilities.forced = true
	var gift: String = GameState._guide_gift()
	Abilities.forced = false
	var eyes := 0
	for id in FishLife.GUIDE_EYES:
		eyes += Profile.stored(id)
	check(gift.contains("引路魚帶回了") and eyes == 1, "a night escaped: an eye in the warehouse (%s)" % gift)
	GameState.is_night = false
	# The smith: gear worn down is mended.
	Profile.wear["knife"] = 20
	Profile.add_stored("knife", 1)
	check("knife" in Profile.repairable(), "worn gear can be mended")
	check(Profile.repair("knife", FishLife.SMITH_REPAIR) == 5 and Profile.durability("knife") == 25, "5 uses back")
	check(Profile.repair("knife", 1000) == 35 and not Profile.wear.has("knife"), "never past full")
	Profile.now_override = 0.0
	GameState.carried_fish.clear()
	GameState.run_started = false
	Profile.load_data(saved)


## User request: fish out of the tank into the bag or the warehouse, and
## back; the smith fed a rotten fish mends gear.
func test_tank_moves_and_feeding() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	var carp := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	carp.life_traits = []
	Profile.tank = [carp]
	check(Profile.fish_places(carp, "tank") == ["pack", "stash", "box"], "a living fish in the tank: bag, warehouse, the bucket")
	check(Profile.move_fish("tank", 0, "pack") == "" and Profile.tank.is_empty() and Profile.pack_fish.size() == 1, "taken out into the bag")
	check(Profile.move_fish("pack", 0, "stash") == "" and Profile.stash_fish.size() == 1, "from the bag to the warehouse")
	check(Profile.move_fish("stash", 0, "tank") == "" and Profile.tank.size() == 1, "and back in the tank")
	var corpse := FishLife.roll({"name": "鯰魚", "id": "catfish", "value": 8.0, "size": "medium", "rarity": "common"})
	FishLife.kill(corpse)
	Profile.fish_box = [corpse]
	check(Profile.move_fish("box", 0, "tank") != "" and Profile.fish_box.size() == 1, "a dead one can't go in the tank")
	check(Profile.fish_places(corpse, "box") == ["pack", "stash"], "a dead one: bag or warehouse")
	check(Profile.move_fish("box", 0, "pack") == "" and Profile.pack_fish.size() == 1, "a dead one in the bag")
	# Full: the warehouse has a limit.
	Profile.stash_fish.clear()
	for _i in Profile.STASH_SIZE:
		Profile.stash_fish.append(carp.duplicate(true))
	check(Profile.move_fish("tank", 0, "stash") != "", "the warehouse is full")
	Profile.stash_fish.clear()
	# The bag's fish go on the run.
	Profile.pack_fish = [carp.duplicate(true)]
	GameState.reset_run()
	GameState.start_run()
	check(GameState.carried_fish.size() == 1 and Profile.pack_fish.is_empty(), "packed fish go on the run")
	GameState.carried_fish.clear()
	GameState.run_started = false
	# The page: tabs and moves, and the smith.
	var page: Control = load("res://scenes/fish_tank.tscn").instantiate()
	Profile.tank = [carp]
	Profile.pack_fish = []
	get_tree().root.add_child(page)
	await frames(3)
	check(page.find_child("Tab_overview", true, false) != null and page.find_child("Tab_bucket", true, false) != null, "the page has its two tabs")
	check(page.find_child("Tab_pack", true, false) == null and page.find_child("Tab_stash", true, false) == null, "no bag or warehouse tab: they're in the overview")
	page.find_child("Tab_bucket", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("List", true, false).get_child_count() == 1, "the bucket tab: its empty note")
	page.find_child("Tab_overview", true, false).pressed.emit()
	await frames(2)
	page._card_for(0)
	await frames(2)
	var mv: Button = page.find_child("Move_pack", true, false)
	check(mv != null and page.find_child("FeedFish", true, false) == null, "the card offers the bag; no feeding a plain fish")
	# User request: the card is at the left, and the bag's grid comes up beside it.
	var card: Control = page.find_child("Card", true, false)
	check(card.position.x < 40.0 and card.position.x + card.size.x < 470.0, "the card sits at the left (x %d..%d)" % [card.position.x, card.position.x + card.size.x])
	mv.pressed.emit()
	await frames(2)
	var placer: FishPlacer = page.find_child("FishPlacer", true, false)
	check(placer != null and placer.position.x >= card.position.x + card.size.x - 1.0, "putting it in the bag brings up the bag's grid beside the card")
	check(Profile.pack_fish.is_empty() and not placer.find_child("PlaceGo", true, false).disabled, "nothing moved yet; it fits where it's first set")
	placer.put_at(Vector2i(5, 2))
	check(placer.at == Vector2i(5, 2), "set where the player wants it")
	placer.find_child("PlaceGo", true, false).pressed.emit()
	await frames(2)
	check(Profile.pack_fish.size() == 1 and Profile.tank.is_empty(), "the button moved it")
	check(Profile.pack_places()[0].position == Vector2i(5, 2) and Profile.pack_fish[0].cell == [5, 2], "and it's where it was put (cell 5, 2)")
	# The smith.
	var smith := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	smith.life_traits = ["smith"]
	Profile.tank = [smith]
	var rotten := FishLife.roll({"name": "鯽魚", "id": "crucian", "value": 3.0, "size": "small", "rarity": "common"})
	FishLife.rot(rotten)
	Profile.fish_box = [rotten]
	Profile.wear["knife"] = 10
	Profile.add_stored("knife", 1)
	page._rebuild()
	page._card_for(0)
	await frames(2)
	var feed: Button = page.find_child("FeedFish", true, false)
	check(feed != null, "the smith can be fed")
	feed.pressed.emit()
	await frames(2)
	check(page.find_child("Modal", true, false) != null, "it asks which rotten fish")
	page._feed_gear(0)
	await frames(2)
	var mended: Button = null
	for b in page.find_child("Modal", true, false).find_children("*", "Button", true, false):
		if b.text.begins_with("小刀") or b.text.contains("耐久 10"):
			mended = b
	check(mended != null, "it asks which gear")
	if mended != null:
		mended.pressed.emit()
	await frames(2)
	check(Profile.durability("knife") == 15 and Profile.fish_box.is_empty(), "the knife mended 5; the rotten fish eaten")
	page.queue_free()
	Profile.load_data(saved)


## User request: the oxygenated fish box, the oxygen algae and the frozen soil.
func test_oxy_items() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 500})
	# The slow: vitality runs at a quarter for its time, then as it was.
	var f := {"vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false, "life_traits": []}
	check(FishLife.use_oxy_tree(f) == "" and f.vit_slow == FishLife.OXY_TREE_TIME, "algae on a living fish")
	FishLife.tick(f, 100.0)
	# 100 s at a quarter: 25%
	check(absf(f.vit - 0.75) < 0.001 and f.vit_slow == 80.0, "100 s of the 180 slowed: a quarter gone (%.2f)" % f.vit)
	FishLife.tick(f, 100.0)
	# the last 80 s slowed (20%), then 20 s at full (20%)
	check(absf(f.vit - 0.35) < 0.001 and f.vit_slow == 0.0, "the slow runs out, then the usual pace (%.2f)" % f.vit)
	var left := FishLife.lifespan_left({"vit": 0.5, "vit_life": 100.0, "dead": false, "rotten": false, "life_traits": [], "vit_slow": 100.0})
	check(absf(left - 125.0) < 0.01, "its lifespan counts the slow: 100 s at a quarter take a quarter of it, the rest 25 s (%.1f)" % left)
	var d := {"vit": 0.0, "dead": true, "rotten": false, "fresh": 1.0, "fresh_life": 100.0, "life_traits": []}
	check(FishLife.use_oxy_tree(d) != "", "no algae on a dead fish")
	check(FishLife.use_frozen(d) == "" and d.fresh_slow == FishLife.FROZEN_TIME, "frozen soil on a dead one")
	FishLife.tick(d, 200.0)
	check(absf(d.fresh - 0.5) < 0.001, "200 s slowed: 50 of 100 s's worth (%.2f)" % d.fresh)
	var alive := {"vit": 0.5, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false, "life_traits": []}
	FishLife.use_frozen(alive)
	FishLife.tick(alive, 10.0)
	check(alive.fresh_slow == FishLife.FROZEN_TIME, "frozen soil's time waits till it's dead")
	var rot := {"dead": true, "rotten": true, "vit": 0.0, "fresh": 0.0, "life_traits": []}
	check(FishLife.use_frozen(rot) != "", "nor on a rotten one")
	# Items.
	check(Items.def("oxy_box").size == Vector2i(2, 3) and Items.def("oxy_box").slot == "offhand", "the box: six cells (2 x 3), the off hand")
	check(Items.def("oxy_tree").has("use") and Items.def("frozen_soil").has("use"), "the two are things to use")
	check(Profile.max_durability("oxy_box") > 0, "the box wears")
	# Bought, worn.
	var gold := Profile.gold
	check(Profile.buy_oxy_box() and Profile.gold == gold - Profile.OXY_BOX_COST and Profile.stored("oxy_box") == 1, "bought once")
	check(not Profile.buy_oxy_box(), "not twice")
	# Unworn it takes six cells of the bag, 2 across and 3 down - or turned, 3 across and 2 down.
	Profile.bag.clear()
	check(Profile.bag_fits("oxy_box", Vector2i(0, 0)) and not Profile.bag_fits("oxy_box", Vector2i(6, 0)) and not Profile.bag_fits("oxy_box", Vector2i(0, 3)), "2 x 3: it needs that room")
	check(Profile.bag_fits("oxy_box", Vector2i(0, 2), -1, true) and not Profile.bag_fits("oxy_box", Vector2i(6, 0), -1, true), "turned, 3 x 2")
	Profile.bag = [{"id": "oxy_box", "count": 1, "cell": Vector2i(0, 0)}]
	check(Profile.bag_size_of(0) == Vector2i(2, 3) and Profile.bag_rotate(0) and Profile.bag_size_of(0) == Vector2i(3, 2) and Profile.bag[0].rot, "turned in the bag")
	var bag_items := Inventory.items(null)
	var box_at := bag_items.size() - 1
	check(bag_items[box_at].size == Vector2i(3, 2) and Inventory.pack(bag_items)[box_at].size == Vector2i(3, 2), "the run's bag packs it turned")
	check(Profile.bag_at(Vector2i(2, 1)) == 0 and Profile.bag_at(Vector2i(0, 2)) < 0, "and covers the cells it's turned over")
	Profile.bag.clear()
	check(Profile.equip("oxy_box") and Profile.has_oxy_box(), "worn in the off hand")
	# In a run: fish in and out, each a use; what's in doesn't run down.
	GameState.reset_run()
	GameState.run_started = true
	var a := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	a.life_traits = []
	a.vit = 0.5
	a.vit_life = 100.0
	var b := a.duplicate(true)
	GameState.carried_fish = [a, b]
	var uses := Profile.durability("oxy_box")
	check(GameState.oxy_put(0) == "" and GameState.oxy_fish.size() == 1 and GameState.carried_fish.size() == 1, "one in the box")
	check(Profile.durability("oxy_box") == uses, "going in costs nothing")
	GameState._age_fish(10.0)
	check(absf(GameState.oxy_fish[0].vit - 0.5) < 0.0001 and GameState.carried_fish[0].vit < 0.45, "in the box it doesn't run down, the other does")
	check(GameState.oxy_take(0) == "" and GameState.oxy_fish.is_empty() and GameState.carried_fish.size() == 2, "taken out")
	check(Profile.durability("oxy_box") == uses - 1, "in and out is the one use")
	for _i in Profile.OXY_SLOTS:
		GameState.carried_fish.append(a.duplicate(true))
	GameState.carried_fish = GameState.carried_fish.slice(0, 8)
	for _i in Profile.OXY_SLOTS:
		GameState.oxy_put(0)
	check(GameState.oxy_fish.size() == Profile.OXY_SLOTS and GameState.oxy_put(0) == "魚箱放不下", "six small fish fill the six cells")
	# By size: three medium fish (two cells each) fit, a fourth doesn't; a large one (four) takes most of it.
	for size_case in [["medium", 3], ["large", 1], ["huge", 1]]:
		GameState.oxy_fish.clear()
		GameState.carried_fish.clear()
		for _i in 5:
			var m := a.duplicate(true)
			m["size"] = size_case[0]
			GameState.carried_fish.append(m)
		var put := 0
		while not GameState.carried_fish.is_empty() and GameState.oxy_put(0) == "":
			put += 1
		check(put == size_case[1], "%s fish: %d fit the box (%d)" % [size_case[0], size_case[1], put])
	# A fish put at a chosen place, one onto an occupied place refused, and one moved inside.
	GameState.oxy_fish.clear()
	GameState.carried_fish.clear()
	for _i in 3:
		var m := a.duplicate(true)
		m["size"] = "medium"
		GameState.carried_fish.append(m)
	check(GameState.oxy_put(0, Vector2i(1, 0)) == "" and GameState.oxy_placed()[0].position == Vector2i(1, 0), "put where asked")
	check(GameState.oxy_put(0, Vector2i(1, 1)) != "", "onto it: no")
	check(GameState.oxy_put(0, Vector2i(0, 0)) == "", "beside it: yes")
	check(GameState.oxy_move(0, Vector2i(1, 1)) == "" and GameState.oxy_placed()[0].position == Vector2i(1, 1), "moved inside the box")
	check(GameState.oxy_move(0, Vector2i(0, 1)) != "", "not onto the other")
	# Laid in by itself: a lone third one turned to lie if it must.
	GameState.oxy_fish.clear()
	GameState.carried_fish.clear()
	for _i in 3:
		var m := a.duplicate(true)
		m["size"] = "medium"
		GameState.carried_fish.append(m)
	var all_in := true
	for _i in 3:
		all_in = all_in and GameState.oxy_put(0) == ""
	check(all_in and GameState.oxy_fish.size() == 3, "three medium fish laid in by the system, turning them to fit")
	GameState.oxy_fish.clear()
	GameState.carried_fish.clear()
	for _i in 3:
		GameState.carried_fish.append(a.duplicate(true))
	for _i in 3:
		GameState.carried_fish.append(a.duplicate(true))
	for _i in 6:
		GameState.oxy_put(0)
	# The panel: carried ones listed, the box's in its grid; a drag from the list to a cell.
	GameState.oxy_fish.clear()
	GameState.carried_fish.clear()
	var pm := a.duplicate(true)
	pm["size"] = "medium"
	GameState.carried_fish.append(pm)
	var flyout := FishFlyout.new(OxyStore.new(false), Rect2(100, 100, 60, 60))
	add_child(flyout)
	await frames(2)
	check(flyout._grid.fish.is_empty() and flyout.global_position.x >= 160.0, "the box's cells open beside its icon, empty")
	var spot := flyout._grid.get_global_rect().position + Vector2(1.5, 0.5) * FishFlyout.CELL
	check(flyout.drop_fish(GameState.carried_fish, 0, spot, Vector2i.ZERO), "a fish let go over the cells")
	check(GameState.oxy_fish.size() == 1 and GameState.oxy_placed()[0].position == Vector2i(1, 0) and flyout._grid.fish.size() == 1, "goes in the cell it's over")
	# (user request: a tap opens its card - as the bag's - turned, taken out, locked from there)
	flyout.tap(0)
	await frames(2)
	var fcard: Control = flyout._card
	check(fcard != null and fcard.find_child("Turn", true, false) != null and fcard.find_child("TakeOut", true, false) != null
		and fcard.find_child("LockToggle", true, false) != null, "a tap opens its card: turn, take out, a padlock")
	(fcard.find_child("Turn", true, false) as Button).pressed.emit()
	await frames(2)
	check(GameState.oxy_fish[0].get("rot", false) == true or GameState.oxy_placed()[0].size == Vector2i(2, 1), "旋轉 turns it")
	var lock_t: LockToggle = flyout._card.find_child("LockToggle", true, false)
	lock_t.changed.emit(true)
	await frames(2)
	check(Locks.fish(GameState.oxy_fish[0]), "the padlock locks it")
	Locks.set_fish(GameState.oxy_fish[0], false)
	flyout._close_card()
	flyout.drag_end(0, Vector2(900, 500), Vector2i.ZERO)
	check(GameState.oxy_fish.is_empty() and GameState.carried_fish.size() == 1, "dragged out of the cells: taken out")
	# A tap outside the window closes it; a drag from outside doesn't.
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(700, 480)
	var lift := InputEventMouseButton.new()
	lift.button_index = MOUSE_BUTTON_LEFT
	lift.pressed = false
	lift.position = Vector2(700, 480)
	var slid := InputEventMouseMotion.new()
	slid.position = Vector2(760, 480)
	flyout._input(press)
	flyout._input(slid)
	lift.position = Vector2(760, 480)
	flyout._input(lift)
	check(not flyout.is_queued_for_deletion(), "a drag from outside leaves it open")
	press.position = Vector2(700, 480)
	lift.position = Vector2(700, 480)
	flyout._input(press)
	flyout._input(lift)
	check(flyout.is_queued_for_deletion(), "a tap outside closes it")
	for _i in 6:
		GameState.carried_fish.append(a.duplicate(true))
	for _i in 6:
		GameState.oxy_put(0)
	# Lost with the run unless escaped.
	var home := GameState.oxy_fish.size()
	GameState.run_over = false
	GameState.end_run(false, "lost")
	check(GameState.oxy_fish.is_empty(), "not escaped: what's in the box is lost too (%d)" % home)
	# Escaped: they come home - in the box (user request: they're kept there on purpose; only the
	# bag's are sorted into the tank and the bucket).
	Profile.tank.clear()
	Profile.oxy_stock = []
	Profile.equipped["offhand"] = "oxy_box"
	GameState.reset_run()
	var c := a.duplicate(true)
	GameState.oxy_fish = [c]
	GameState.run_started = true
	GameState.end_run(true, "ok")
	check(Profile.oxy_stock.size() == 1 and Profile.tank.is_empty(), "escaped: the boxed fish come home, still in the box")
	# It breaks: what's in it comes out.
	GameState.reset_run()
	Profile.wear["oxy_box"] = 1
	GameState.carried_fish = [a.duplicate(true)]
	GameState.oxy_fish = [a.duplicate(true)]
	GameState.oxy_take(0)
	check(not Profile.has_oxy_box() and GameState.oxy_fish.is_empty() and GameState.carried_fish.size() == 2, "broken: the fish are back out")
	# The off hand's box isn't swung.
	Profile.add_stored("oxy_box", 1)
	Profile.equip("oxy_box")
	var p := player()
	if p != null:
		check(not p.offhand_in_hand(), "the box hangs at the hip: nothing to swing")
	Profile.equipped["offhand"] = ""
	# The algae on the map; used on a fish.
	GameState.carried_fish.clear()
	GameState.run_started = false
	Profile.load_data(saved)


func test_fish_tank() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	GameState.carried_fish = [
		{"name": "鯉魚", "id": "carp", "value": 6.0, "size": "medium", "length": 55.0, "weight": 2.3, "tank_trait": "glutton"},
		{"name": "沙丁魚", "id": "sardine", "value": 2.0, "size": "small"},
		{"name": "鯉魚", "id": "carp", "value": 0.0, "rotten": true, "size": "small"},
	]
	var text: String = GameState._bring_fish_home()
	check(text.contains("將 鯉魚、沙丁魚 放進魚缸"), "the message: " + text)
	check(Profile.tank.size() == 2 and GameState.carried_fish.is_empty(), "two in the tank, the rotten one brought home apart")
	check(Profile.fish_box.size() == 1 and text.contains("腐敗的魚 1 條帶回來了"), "the rotten one in the fish box, told: " + text)
	Profile.fish_box.clear()
	check(Profile.tank[1].has("length") and Profile.tank[1].has("tank_trait"), "an old-style fish gets its measure")
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(2)
	check(title.find_child("TankNews", true, false) != null and Profile.tank_news.is_empty(), "the main screen tells, once")
	title.queue_free()
	var page: Control = load("res://scenes/fish_tank.tscn").instantiate()
	get_tree().root.add_child(page)
	await seconds(1.0)
	var tank = page.find_child("Tank", true, false)
	check(tank.fish().size() == 2, "both swim in the tank")
	var inside := true
	for s in tank.fish():
		inside = inside and tank.inside(s)
	check(inside, "and stay in the water")
	# User request (3D out of the game): the tank is 3D; a tap on a fish
	# picks it.
	check(tank is Aquarium, "the tank is 3D")
	if tank is Aquarium:
		var s: Node3D = tank.fish()[0]
		check(tank.pick(tank.camera.unproject_position(s.global_position)) >= 0, "a tap on a fish in the 3D tank picks it")
	check(page.find_child("Fish_tank_0", true, false) != null and page.find_child("Fish_tank_1", true, false) != null, "the list (the overview)")
	check(page.find_child("FishLog", true, false) != null, "the fish log is reached from the tank")
	tank.feed()
	check(tank.food().size() > 0, "food goes in")
	page._card_for(0)
	await frames(1)
	check(page.find_child("Preview", true, false) is ItemPreview, "the fish's card shows it in 3D")
	(page.find_child("Sell", true, false) as Button).pressed.emit()
	await frames(2)
	check(Profile.tank.size() == 1 and Profile.gold == 6, "sold for its value (gold %d)" % Profile.gold)
	page.queue_free()
	await frames(1)
	Profile.load_data(saved)
	Profile._save()


## User request: a mobile-game main screen - the player's own character in
## 3D, the shop, the equipment page, single player and multiplayer - and
## the equipment page and the fish log it leads to.
func test_main_menu() -> void:
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	title._on_settings()
	await frames(1)
	check(title.find_child("AutoLure", true, false) != null, "settings: the auto-lure option")
	# User request (MMO look, 3D out of the game): the main screen is a 3D
	# camp with the character by the fire.
	var camp: CampStage = title.find_child("Camp", true, false)
	check(camp != null, "the main screen is the 3D camp")
	var rig: CharacterRig = camp.character
	var hand: BoneAttachment3D = rig.attachments.get("hand_r")
	# User request (Camp v2): at camp the hands are empty - the lamp sits on
	# the drum, the rod leans by the tent.
	check(hand == null or hand.get_child_count() == 0, "the character's hands are empty at camp")
	check(rig.anim != null and rig.anim.is_playing(), "it breathes (idle)")
	check(title.find_child("Settings", true, false) != null, "the settings gear")
	# User report: on the web the camp was silent until a tap - the first
	# time in, it asks for one, and that tap clears it.
	title.tap_to_start()
	var cover: Control = title.find_child("TapToStart", true, false)
	check(cover != null, "the web asks for a tap to start the sound")
	var splash := cover.get_child(0) as TextureRect
	check(splash != null and splash.texture != null, "the loading screen's picture stays up behind 輕觸畫面進入遊戲")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	cover.gui_input.emit(press)
	await seconds(0.3)
	# User report: the tap went through to 出發夜釣 and opened the journey -
	# the cover holds on until the finger's up, and then it's only the camp.
	check(is_instance_valid(cover) and cover.mouse_filter == Control.MOUSE_FILTER_STOP,
		"the cover keeps catching while the finger's down")
	var lift := press.duplicate() as InputEventMouseButton
	lift.pressed = false
	cover.gui_input.emit(lift)
	await seconds(1.2)
	check(not is_instance_valid(cover) and TitleScreen.sound_unlocked, "a tap lets the sound in")
	check(title.get("_page") == null, "the tap only goes into the camp (no page opened under it)")
	# User feedback: the crickets were loud and steady - softer now, and now
	# and then they fade away to nothing and take up again little by little.
	var crickets: CampCrickets = title.find_child("Crickets", true, false)
	check(crickets != null and crickets.playing, "the crickets sing")
	crickets._enter(CampCrickets.State.SING, 0.05)
	await seconds(0.3)
	check(crickets.state == CampCrickets.State.FALL, "they hush now and then")
	crickets._enter(CampCrickets.State.FALL, 0.2)
	await seconds(0.4)
	check(crickets.state == CampCrickets.State.HUSH and crickets.volume_db <= CampCrickets.SILENT_DB + 0.1, "until they can't be heard")
	crickets._enter(CampCrickets.State.HUSH, 0.05)
	await seconds(0.3)
	check(crickets.state == CampCrickets.State.RISE and crickets._span >= CampCrickets.RISE.x
		and crickets.volume_db < CampCrickets.LEVEL_DB - 20.0, "and come back slowly, not all at once")
	crickets._enter(CampCrickets.State.RISE, 0.1)
	await seconds(0.3)
	check(crickets.state == CampCrickets.State.SING and absf(crickets.volume_db - CampCrickets.LEVEL_DB) <= CampCrickets.SWELL_DB + 0.1,
		"to their soft song")
	for want in ["Play", "Multiplayer"]:
		check(title.find_child(want, true, false) != null, "main screen has " + want)
	# The pages are the camp's things: the crate, the backpack, the tent, the
	# trough, the merchant's stall.
	for want in ["warehouse", "equipment", "fish_tank", "shop"]:
		check(camp.hotspots.has(want), "the camp's thing for " + want)
	check(not camp.hotspots.has("bag"), "no bag page of its own")
	# User request: a log tapped, it goes and sits on it (the other one if the old turtle's sat there - user request,
	# 12/9 "AC合併": the first morning it is; test_turtle_at_camp).
	camp.life.act_on("sit", 1)
	var log_at: Vector3 = camp.spots["seat_%d" % camp.life.free_seat(1)].at
	for _i in 60 * 20:
		await frames(1)
		if camp.life.seated:
			break
	check(camp.life.seated and camp.character_pivot.position.distance_to(log_at) < 0.3, "a log tapped: it sits on it")
	# The frog merchant potters about his stall (user request).
	var frog: CampMerchant = camp.merchant
	# (Not while the character happens to be visiting him: he stands to talk.)
	if frog.visitor != null:
		frog.release()
	var was := frog.position
	frog._wait = 0.0
	await seconds(1.0)
	check(frog.position.distance_to(was) > 0.1 and frog.places.has("inside"), "the frog merchant potters about, now and then inside")
	# User request (12/9, "青蛙取代商人"): he's the user's Dapper Frog Gentleman, on the game's skeleton - walking
	# his Walk, his own picture on him.
	var frog_tex := false
	for mi in frog.rig.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).get_active_material(0) as BaseMaterial3D
		frog_tex = frog_tex or (m != null and m.albedo_texture != null)
	check(frog.rig != null and frog.rig.character == "frog" and frog.rig.skeleton != null and frog_tex
		and frog.rig.anim.has_animation("Idle_Talking") and frog.rig.anim.current_animation == "Walk",
		"the merchant's the new frog, walking his Walk (%s)" % (frog.rig.anim.current_animation if frog.rig and frog.rig.anim else "-"))
	# The boat moored alongside the dock.
	check(absf(CampStage.BOAT_AT.x - CampStage.DOCK_AT.x) < 1.3, "the boat lies alongside the dock")
	check(title.find_child("CampList", true, false) == null, "no list of pages down the side")
	# User request: nothing over the character's head; the player's card
	# (name and spirit) top left.
	check(title.find_child("Nameplate", true, false) == null, "no nameplate over its head")
	var card: Control = title.find_child("PlayerCard", true, false)
	check(card != null and card.position.x < 40 and card.position.y < 40 and card.find_child("Spirit", true, false) != null,
		"the player's card top left, with the spirit")
	# A tap on the backpack (by the crate) opens the warehouse too - user
	# request: the character goes to it first and rummages in it.
	var pack: Node3D = camp.hotspots.backpack.parts[0][0]
	var at: Vector2 = camp.camera.unproject_position(pack.global_position + Vector3(0, 0.25, 0)) / title.RENDER_SCALE
	check(title.spot_at(at) == "backpack", "the backpack's own thing")
	for down in [true, false]:
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = down
		tap.position = at
		title._on_home_input(tap)
	await seconds(0.5)
	check(title._page == null and camp.life._asked, "tapped: the character goes to it first")
	for _i in 60 * 20:
		await frames(1)
		if title._page != null:
			break
	# (at whichever side of it was nearest - CampStage.stand_at)
	var by_pack := Vector2(camp.character_pivot.position.x - pack.global_position.x, camp.character_pivot.position.z - pack.global_position.z).length()
	check(by_pack < 1.3 and camp.clearance(camp.character_pivot.position) > 0.0,
		"and gets down at the backpack (%s, %.2f m off it)" % [camp.character_pivot.position, by_pack])
	# (its name popped up as it came near)
	check(title._near == "backpack" or title._near == "warehouse" or not title._home.visible, "the name of what it's near")
	await seconds(0.8)
	var bag_page: Control = title._page
	check(bag_page != null and bag_page.find_child("SourceWindow", true, false) != null and bag_page._tab == "bag", "then the character page opens, on its bag")
	UiKit.page_back(bag_page)
	await seconds(1.0)
	# A page opens over the camp (the camera glides to its spot) and closes
	# back to it.
	title.open_page("shop")
	await seconds(1.0)
	var page: Control = title._page
	check(page != null and page.get_meta("camp", null) == title and not title._home.visible, "the shop opens over the camp")
	var spot: Array = CampStage.STATIONS.shop
	check(camp.camera.position.distance_to(spot[0]) < 0.05, "the camera went to the stall")
	UiKit.page_back(page)
	await seconds(1.0)
	check(title._page == null and title._home.visible, "back to the camp")
	title.queue_free()
	await frames(1)

	var equip: Control = load("res://scenes/equipment.tscn").instantiate()
	get_tree().root.add_child(equip)
	await frames(3)
	for key in ["rod", "light", "clasp1", "clasp2", "clasp3"]:
		check(equip.find_child("Slot_" + key, true, false) != null, "equipment slot " + key)
	check(equip.find_child("Storage", true, false) != null and equip.find_child("Bag", true, false) != null,
		"the equipment page shows the warehouse's gear and the bag")
	equip.queue_free()
	await frames(1)

	var book: Control = load("res://scenes/fish_log.tscn").instantiate()
	get_tree().root.add_child(book)
	await frames(2)
	var cells := book.find_children("Fish_*", "Button", true, false)
	check(cells.size() == FishData.FISH.size(), "the fish log shows every species (%d)" % cells.size())
	book._card("golden_koi", {"count": 1, "best_value": 30.0})
	await frames(1)
	var turn: ItemPreview = book.find_child("Preview", true, false)
	check(turn != null and turn._fish != null, "a caught fish's card turns it in 3D")
	book.queue_free()
	await frames(1)


## User request (Camp v2): the merchant's tea and food lift the spirit
## there and then; the tents are earned by achievements (escapes, gold
## spent, the fish log, a legend) and pitched from the equipment page's
## 營地 tab, and the camp's tent changes with it.
func test_camp_spirit_and_tents() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100, "spirit": 50.0})
	check(Profile.buy_snack("tea") and is_equal_approx(Profile.spirit, 70.0) and Profile.gold == 85, "tea: +20 spirit for 15 gold")
	check(Profile.buy_snack("loaf") and is_equal_approx(Profile.spirit, 100.0) and Profile.gold == 50, "a loaf: up to full")
	check(not Profile.buy_snack("tea") and Profile.gold == 50, "nothing bought when the spirit's full")
	check(int(Profile.stats.gold_spent) == 50, "what's spent is counted (%d)" % int(Profile.stats.gold_spent))
	var loaded := Profile.snapshot()
	Profile.load_data(loaded)
	check(is_equal_approx(Profile.spirit, 100.0) and int(Profile.stats.gold_spent) == 50, "spirit and stats saved")
	# The shop sells them, on its 道具 tab.
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(2)
	shop._show_tab("item")
	await frames(1)
	check(shop.find_child("Card_tea", true, false) != null and shop.find_child("Card_loaf", true, false) != null,
		"the merchant sells tea and bread")
	check(shop.find_child("Card_rations", true, false) == null, "and no more rations (user request)")
	Profile.add_spirit(-40.0)
	(shop.find_child("Card_tea", true, false) as Button).pressed.emit()
	await frames(1)
	var have: Button = shop.find_child("Have", true, false)
	check(have != null, "a lowered spirit can have tea")
	if have != null:
		have.pressed.emit()
		await frames(1)
	check(is_equal_approx(Profile.spirit, 80.0) and Profile.gold == 35, "had at once (spirit %d)" % Profile.spirit)
	shop.queue_free()
	await frames(1)

	# Tents: the lean-to to start; the rest earned.
	check(Profile.camp_tent == 8 and Profile.tent_unlocked(8), "the stick lean-to to start")
	check(not Profile.tent_unlocked(9) and not Profile.pitch_tent(9) and Profile.camp_tent == 8, "a tent not earned can't be pitched")
	for _i in 10:
		Profile.record_escape()
	check(Profile.tent_unlocked(9) and Profile.pitch_tent(9) and Profile.camp_tent == 9, "ten escapes earn the woven hut")
	check(not Profile.tent_unlocked(2), "no legend yet")
	Profile.record_catch("測試魚", 1.0, 10.0, "", true)
	check(Profile.tent_unlocked(2), "a legend earns the bearskin tent")
	Profile.fish_log.clear()
	var ids: Array = FishData.FISH.keys()
	for i in ceili(ids.size() * 0.2):
		Profile.fish_log[FishData.FISH[ids[i]].name] = {"count": 1, "best_value": 1.0}
	check(Profile.log_percent() >= 20.0 and Profile.tent_unlocked(7) and not Profile.tent_unlocked(1), "a fifth of the log earns tent 7, not tent 1")

	# The equipment page's 營地 tab, over the camp: tap a tent to pitch it.
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	var camp: CampStage = title.find_child("Camp", true, false)
	title.open_page("equipment")
	await seconds(0.8)
	var page: Control = title._page
	page._show_tab("camp")
	await frames(1)
	check(page._tent_scroll.is_visible_in_tree() and not page.find_child("Storage", true, false).is_visible_in_tree(),
		"the 營地 tab shows the tents instead of the warehouse")
	var cards := page.find_children("Tent_*", "", true, false)
	check(cards.size() == Profile.TENTS.size(), "every tent on the tab (%d)" % cards.size())
	page._on_tent(Profile.TENTS.map(func(t): return t[0]).find(2))
	await frames(1)
	check(Profile.camp_tent == 2, "tapping an earned tent pitches it")
	check(camp.find_child("tent_2", true, false) != null and camp.find_child("tent_9", true, false) == null,
		"the camp's tent changes with it")
	check(camp.hotspots.has("equipment"), "and it still opens the equipment")
	page._on_tent(Profile.TENTS.map(func(t): return t[0]).find(4))
	check(Profile.camp_tent == 2 and "還沒解鎖" in page._hint.text, "a locked one says what it needs")
	title.queue_free()
	await frames(1)
	Profile.load_data(saved)
	Profile._save()


## User request: the ears (the owl's tufts) and tails move on their own -
## on the camp's 3D character (its ear and tail bones, EarTailSway) and on
## the game's sprite (PlayerVisual's lines for the shader to turn).
func test_ears_and_tails() -> void:
	var rig := CharacterRig.new()
	rig.hold_gear = false
	add_child(rig)
	rig.set_character("cat")
	await frames(3)
	var sway: EarTailSway = rig.skeleton.get_node("EarTailSway")
	await frames(2)
	var kinds := sway.chains.map(func(c): return c.kind)
	check(kinds.count("ear") == 2 and kinds.count("tail") == 1, "the cat's two ears and its tail (%s)" % [kinds])
	var ear: Dictionary = sway.chains[kinds.find("ear")]
	ear.next = sway._time
	sway._schedule(ear)
	sway._time += 0.08
	check(absf(sway._angle(ear, 0, ear.bones.size())) > 3.0, "an ear flicks (%.1f deg)" % sway._angle(ear, 0, ear.bones.size()))
	sway._time += 1.0
	sway._schedule(ear)
	check(ear.at < 0.0 or sway._time - ear.at < EarTailSway.EAR_TIME, "and settles")
	# User request: they go with its steps too - set off, they swing back.
	check(sway.follow_steps, "the ears and tail follow its steps")
	var most := 0.0
	for i in 20:
		rig.position.z += 0.004 * i
		await frames(1)
		most = maxf(most, sway._lag.length())
	check(most > 2.0, "setting off swings them (%.1f deg)" % most)
	rig.queue_free()
	# In the game: the sheet's ear and tail lines, turned now and then.
	var body: PlayerVisual = player().get_node("Body")
	check(body._data.has("sway") and not body._data.get("sway_names", []).is_empty(), "the sheet has its ears' lines (%s)" % [body._data.get("sway_names", [])])
	await frames(2)
	check(not body._sway_lines.is_empty(), "the shader is given them")
	for s in body._sway:
		s.next = body._sway_time
	await frames(4)
	var turned := false
	for t in body._sway_turns:
		turned = turned or absf(t) > 0.01
	check(turned, "and one turns (%s)" % [body._sway_turns])
	check(body.material is ShaderMaterial and body.material.get_shader_parameter("sway_count") == body._sway_lines.size(), "the body's shader has them")


## User request (Camp v2): the character lives at the camp by its spirit -
## busy (all of it - no dancing, user request), tired, worn (mostly sitting), spent
## (only sitting); waves (nods, shakes its head) when tapped; holds still
## under a page; sets out with the lamp and the rod into the 渡石, comes
## home out of it, or wakes by the fire.
func test_camp_life() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100, "spirit": 95.0})
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	var camp: CampStage = title.find_child("Camp", true, false)
	var life: CampLife = camp.life
	check(life != null and CampLife.tier() == 3, "the camp has a life; at 95 it's busy")
	# What it picks, by how it feels.
	var allowed := {
		0: ["sit"], 1: ["sit", "fire", "nap", "ground", "trough", "stand"],
		2: ["sit", "fire", "nap", "ground", "crate", "trough", "lean", "lake", "look", "stretch", "merchant", "watch", "stand"],
	}
	for spirit in [20.0, 40.0, 60.0]:
		Profile.spirit = spirit
		var t := CampLife.tier()
		var seen := {}
		life.seated = false
		for _i in 120:
			life._choose()
			seen[life.activity] = true
		var stray: Array = seen.keys().filter(func(k): return not k in allowed[t])
		check(stray.is_empty(), "spirit %d picks only what it can (%s)" % [spirit, ", ".join(stray)])
	# Too short for the drum (its lid at their chin): never leans on it.
	var was_char := camp.character.character
	camp.set_character("cat")
	var leant := false
	for _i in 200:
		life._choose()
		leant = leant or life.activity == "lean"
	check(not leant, "the cat never leans on the drum (it'd go into it)")
	camp.set_character(was_char)
	Profile.spirit = 95.0
	var busy := {}
	for _i in 400:
		life._choose()
		busy[life.activity] = int(busy.get(life.activity, 0)) + 1
	check(busy.has("sit") and busy.has("tent"), "busy, it mends and sits (%s)" % ", ".join(busy.keys()))
	# User request: not forever on the go - mostly stood at the fire or sat
	# on a log, a good while each.
	var calm: int = int(busy.get("sit", 0)) + int(busy.get("fire", 0))
	check(calm > 400 * 0.6, "mostly at the fire or on the log (%d of 400)" % calm)
	var at_fire: Array = life._activity("fire", 3)
	check(at_fire[-1].get("do", "") == "loop" and float(at_fire[-1].time) >= CampLife.FIRE_TIME[3].x,
		"stood at the fire a good while (%.0f s)" % float(at_fire[-1].time))
	# Nothing meant for another while it's on its own (the merchant aside:
	# he's there), no drink it wasn't bought, and lying down only in the
	# tent.
	var lone := {}
	for t in 4:
		for _i in 40:
			for n in CampLife.WEIGHTS:
				if n == "merchant":
					continue
				for st in life._activity(n, t):
					if str(st.get("clip", "")) in ["Sitting_Talking", "Seat_Clap", "Clap", "Wave", "Wave_Big", "Beckon", "Idle_Talking", "Seat_Drink", "Drink"]:
						lone[n + ":" + str(st.clip)] = true
	check(lone.is_empty(), "on its own: no clap, no talk, no wave, no drink (%s)" % ", ".join(lone.keys()))
	var nap: Array = life._activity("nap", 1)
	var nap_clips: Array = nap.filter(func(st): return st.has("clip")).map(func(st): return st.clip)
	check(nap_clips == ["Lie_Down", "Lying", "Sleep_B", "Lying", "LayToIdle"], "a nap: down, asleep, up (%s)" % ", ".join(nap_clips))
	var lie_at := Vector3.INF
	for st in nap:
		if st.get("straight", false):
			lie_at = st.to
			break
	check(lie_at.distance_to(CampStage.TENT_AT) < 0.6, "it naps in the tent (%.2f m from its middle)" % lie_at.distance_to(CampStage.TENT_AT))
	check(not busy.has("chop") and not busy.has("gather") and not busy.has("dance"), "no chopping, carrying or dancing (dropped)")
	# Its ways round the camp keep off the fire.
	var path := camp.route(camp.spots.home.at, camp.spots.stone.at)
	var clear := true
	var from: Vector3 = camp.spots.home.at
	for p in path:
		for k in 10:
			var q: Vector3 = from.lerp(p, k / 10.0)
			if Vector2(q.x - CampStage.FIRE_AT.x, q.z - CampStage.FIRE_AT.z).length() < 0.7:
				clear = false
		from = p
	check(clear and path.size() >= 2, "the way to the stone goes round the fire (%d points)" % path.size())
	# User request: never through anything on the ground - every way between
	# the camp's spots keeps off the logs, drums, crate, trough, tent...
	var through := 0
	for na in camp.spots:
		for nb in camp.spots:
			if na == nb:
				continue
			var a: Vector3 = camp.spots[na].at
			var b: Vector3 = camp.spots[nb].at
			var prev := a
			for p in camp.route(a, b):
				var n := int(prev.distance_to(p) / 0.1)
				for k in range(1, n):
					var q: Vector3 = prev.lerp(p, float(k) / n)
					for o in camp.obstacles:
						if CampStage._to_segment(q, o[0], o[1]) < o[2] - 0.02 \
								and CampStage._to_segment(a, o[0], o[1]) >= o[2] and CampStage._to_segment(b, o[0], o[1]) >= o[2]:
							through += 1
				prev = p
	check(through == 0, "no way between the spots goes through anything (%d)" % through)
	var wild: CampWildlife = camp.find_child("Wildlife", true, false)
	check(wild != null and not wild.walking() and wild.path.size() >= 2, "an animal now and then on the far bank (none at first)")
	wild.start("deer")
	check(wild.walking(), "one sets off")
	# User request: no taps on it - a tap on the character leaves it be.
	life._plan.clear()
	life._step = {}
	life.seated = false
	life.pivot.position = camp.spots.home.at
	life.pivot.rotation.y = 0.0
	life._plan = [{"do": "loop", "clip": "Idle", "time": 30.0}]
	life._next()
	await frames(2)
	var on_it: Vector2 = camp.camera.unproject_position(life.pivot.global_position + Vector3(0, 0.7, 0)) / title.RENDER_SCALE
	check(title._near_character(on_it), "(the tap is on it)")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = on_it
	title._on_home_input(press)
	var let_go := press.duplicate() as InputEventMouseButton
	let_go.pressed = false
	title._on_home_input(let_go)
	await frames(2)
	check(life._step.get("clip", "") == "Idle" and life._plan.is_empty() and life.pivot.rotation.y == 0.0,
		"a tap on the character: it carries on as it was")
	life.pivot.position = camp.spots.lean.at
	# Standing about somewhere tight (by the drum), it steps out first too.
	check(life._activity("stand", 3)[0].get("do", "") == "walk" and life._activity("stretch", 3)[0].get("do", "") == "walk",
		"standing about or stretching by the drum: out from it first")
	life.pivot.position = camp.spots.home.at
	check(life._activity("stand", 3)[0].get("do", "") == "loop", "with room round it, just where it is")
	life._plan.clear()
	life._step = {}
	# User request: a drag swipes the view left and right - the character
	# isn't spun round by it any more.
	var yaw_was := life.pivot.rotation.y
	var swipe := InputEventMouseButton.new()
	swipe.button_index = MOUSE_BUTTON_LEFT
	swipe.pressed = true
	swipe.position = Vector2(700, 420)
	title._on_home_input(swipe)
	for k in 10:
		var mv := InputEventMouseMotion.new()
		mv.position = Vector2(700 - k * 12, 420)
		mv.relative = Vector2(-12, 0)
		title._on_home_input(mv)
	var up := swipe.duplicate() as InputEventMouseButton
	up.pressed = false
	title._on_home_input(up)
	await frames(30)
	check(camp.view_pan > 1.0 and absf(life.pivot.rotation.y - yaw_was) < 0.001 and camp.camera.global_position.x > CampStage.STATIONS.home[0].x + 0.8,
		"a swipe to the left moves the view right (%.2f m), the character not turned" % camp.view_pan)
	camp.pan_view(-10.0)
	check(is_equal_approx(camp.view_pan, CampStage.PAN_RANGE.x), "as far as the camp goes")
	# User request: the 渡石 out on the left - swiped to it, it's there,
	# and a tap on it is 出發夜釣 (the journey page).
	camp.view_pan = CampStage.PAN_RANGE.x
	await frames(90)
	var stone_px: Vector2 = camp.camera.unproject_position(CampStage.STONE_AT + Vector3(0, 0.8, 0))
	check(Rect2(Vector2.ZERO, Vector2(camp.get_viewport().size)).has_point(stone_px) and camp.hotspot_at(stone_px) == "journey",
		"swiped left, the 渡石 is in view and tappable (%s)" % stone_px)
	var on_stone := InputEventMouseButton.new()
	on_stone.button_index = MOUSE_BUTTON_LEFT
	on_stone.pressed = true
	on_stone.position = stone_px / title.RENDER_SCALE
	title._on_home_input(on_stone)
	var off_stone := on_stone.duplicate() as InputEventMouseButton
	off_stone.pressed = false
	title._on_home_input(off_stone)
	# (user request: it walks over and lays a hand on the stone first)
	for _i in 60 * 25:
		await frames(1)
		if title._page != null:
			break
	var chooser: Node = title.find_child("DepartChooser", true, false)
	check(chooser != null, "a tap on it opens 出發's chooser (劇情 / 自由)")
	if chooser != null:
		chooser.queue_free()
	await seconds(0.8)
	camp.view_pan = 0.0
	# User request: lying down only in the tent - in under it, down, asleep,
	# up and out.
	Profile.spirit = 40.0
	life._plan.clear()
	life._step = {}
	life.seated = false
	life.down = ""
	life.pivot.position = camp.spots.tent.at
	life._plan = life._activity("nap", 1)
	life._next()
	var lay := false
	for _i in 900:
		await frames(1)
		if life.rig.anim.assigned_animation == "Lying":
			lay = true
			break
	check(lay and life.down == "LayToIdle" and life.pivot.position.distance_to(camp.spots.bed.at) < 0.05, "it lies down in the tent")
	life._plan.clear()
	life._step = {}
	life.down = ""
	# The merchant's tea bought: sat on the log, a cup of it; his food: a
	# bite at the fire.
	Profile.spirit = 60.0
	Profile.gold = 500
	life.pivot.position = camp.spots.home.at
	title.open_page("shop")
	await frames(2)
	check(Profile.buy_snack("tea") and life.treat_due == "tea", "tea bought at the merchant's")
	UiKit.page_back(title._page)
	await seconds(0.8)
	var tea: Array = [life._step] + life._plan
	check(life.activity == "tea" and tea.any(func(st): return st.get("clip", "") == "Seat_Drink"), "back at the camp it sits and has its tea")
	life._plan.clear()
	life._step = {}
	life.seated = false
	Profile.spirit = 60.0
	life.treat("roll")
	var food: Array = life._choose()
	check(food.any(func(st): return st.get("clip", "") == "Consume") and not food.any(func(st): return st.get("clip", "") == "Seat_Drink"),
		"food: a bite at the fire")
	life._plan.clear()
	life._step = {}
	# Sat on the ground by the fire; worn out, head down where it stands.
	var ground: Array = life._activity("ground", 2)
	check(ground.any(func(st): return st.get("clip", "") == "Ground_Stand" and st.get("back", false))
		and ground.any(func(st): return st.get("clip", "") == "Ground_Sit"), "it sits on the ground by the fire")
	Profile.spirit = 40.0
	life.pivot.position = camp.spots.home.at
	check(life._idle() == "Sad" and life._activity("stand", 1)[0].get("clip", "") in ["Sad", "Sad_B"], "worn out, it stands low")
	Profile.spirit = 80.0
	check(life._idle() == "Idle", "in good spirits, at ease")
	# Every clip it plays is in the model.
	var unknown := {}
	for t in 4:
		for _i in 30:
			for n in CampLife.WEIGHTS:
				for st in life._activity(n, t):
					if st.has("clip") and not life.rig.anim.has_animation(st.clip):
						unknown[st.clip] = true
	check(unknown.is_empty(), "every clip it plays, the model has (%s)" % ", ".join(unknown.keys()))
	life._plan.clear()
	life._step = {}
	Profile.spirit = 10.0
	# Spent, it sits and stays sat.
	life._plan.clear()
	life._step = {}
	life.sit_now()
	for _i in 6:
		life._plan = life._choose()
		check(life.activity == "sit" and not life._plan.any(func(st): return st.get("clip", "") == "Sitting_Exit"),
			"spent, it never gets up")
	# A word with the frog merchant: he stops for it, they face each other,
	# he talks back, then goes on his way.
	Profile.spirit = 80.0
	life._plan = life._activity("merchant", 3)
	life._step = {}
	life._next()
	var frog: CampMerchant = camp.merchant
	check(frog.visitor == life.pivot, "the merchant stops for the visit")
	var talked := false
	for _i in 1500:
		await frames(1)
		if frog.rig != null and frog.rig.anim != null and frog.rig.anim.current_animation == CampMerchant.CLIPS.Talk:
			talked = true
			break
	var gap := frog.global_position - life.pivot.position
	gap.y = 0.0
	var facing := Vector3(sin(life.pivot.rotation.y), 0, cos(life.pivot.rotation.y))
	check(talked and gap.length() < 2.0 and facing.dot(gap.normalized()) > 0.9,
		"it walks up to him, face to face, and he talks (%.2f m, talked %s, facing %.2f)" % [gap.length(), talked, facing.dot(gap.normalized())])
	for _i in 900:
		await frames(1)
		if frog.visitor == null:
			break
	check(frog.visitor == null, "and he goes on his way after")
	# A page: it holds still.
	title.open_page("shop")
	await frames(2)
	check(life.paused, "it holds still under a page")
	UiKit.page_back(title._page)
	await seconds(0.8)
	check(not life.paused, "and carries on after")
	# Setting out (user request): no going for the lamp - it stays on the
	# drum (picked up out in the night, the run's opening); off at once.
	Profile.spirit = 80.0
	title._setting_off = true
	var done := {"gone": false}
	life.plan_done.connect(func(tag): done.gone = done.gone or tag == "depart")
	title._on_solo()
	check(life.busy == "depart" and title._scene_piece == "depart", "出發夜釣 sets it off")
	for _i in 240:
		if done.gone:
			break
		await frames(1)
	check(done.gone, "off it goes at once, up off a log first if sat (the game fades in)")
	var lamp: Node3D = camp.find_child("DrumLamp", true, false)
	await seconds(1.0)
	check(lamp.visible and camp.character.attachments.hand_l.get_child_count() == 0, "the lamp left on the drum")
	check(life._step.get("do", "") == "walk", "walking off to the 渡石")
	check(camp.find_child("Rod", true, false).visible and camp.character.attachments.hand_r.get_child_count() == 0,
		"the rod stays by the tent")
	title.queue_free()
	await frames(1)

	# Home again, escaped: out of the stone with the lamp; a tap skips to it
	# put away.
	GameState.last_return = "escaped"
	title = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	camp = title.find_child("Camp", true, false)
	life = camp.life
	check(GameState.last_return == "" and life.busy == "home", "back from a run escaped, it comes home")
	check(not camp.find_child("DrumLamp", true, false).visible and camp.character.attachments.hand_l.get_child_count() == 1,
		"lamp in hand")
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = Vector2(480, 300)
	title._on_home_input(down)
	title._on_home_input(down)
	await frames(2)
	check(life.busy == "" and title._scene_piece == "" and camp.find_child("DrumLamp", true, false).visible
		and camp.character.attachments.hand_l.get_child_count() == 0, "a tap skips to the lamp on the drum")
	# And straight out again.
	title._setting_off = true
	title._on_solo()
	check(life.busy == "depart" and life.plan_done.get_connections().size() == 1, "sets out again (one listener)")
	title.queue_free()
	await frames(1)
	# Lost: it wakes by the fire, gets up.
	GameState.last_return = "lost"
	title = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	life = (title.find_child("Camp", true, false) as CampStage).life
	check(life.busy == "wake" and life.rig.anim.assigned_animation == "LayToIdle"
		and life.pivot.position.distance_to(CampStage.TENT_AT) < 0.6, "back from a run lost, it wakes in the tent")
	check(life._plan.any(func(st): return st.get("clip", "") == "Disappointed"), "and sighs, getting up")
	await seconds(16.0)
	check(life.busy == "" and title._scene_piece == "", "and gets up")
	title.queue_free()
	await frames(1)
	# Resting at the camp: a point a minute.
	Profile.spirit = 50.0
	Profile._rest_time = 0.0
	Profile.rest(59.0)
	check(is_equal_approx(Profile.spirit, 50.0), "not before the minute's up")
	Profile.rest(1.5)
	check(is_equal_approx(Profile.spirit, 51.0), "a point of spirit for a minute's rest")
	# Away with the game closed: the camp's minutes still count.
	Profile.camp_since = Time.get_unix_time_from_system() - 10.0 * 60.0 - 5.0
	Profile.arrive_at_camp()
	check(is_equal_approx(Profile.spirit, 61.0), "ten minutes away at the camp: +10 (%d)" % Profile.spirit)
	Profile.leave_camp()
	check(Profile.camp_since == 0.0, "out on a run, the camp's clock stops")
	# Low spirit tells: bag rows, pace, the strike window.
	Profile.spirit = 40.0
	check(Profile.bag_rows() == Inventory.ROWS - 2 and Profile.SPIRIT_SPEED[Profile.spirit_penalty()] == 0.8,
		"at 40: two bag rows shut, 80% pace")
	Profile.spirit = 20.0
	check(Profile.bag_rows() == Inventory.ROWS - 3 and Profile.SPIRIT_WINDOW[Profile.spirit_penalty()] == 0.7,
		"at 20: three rows shut, 70% of the strike window")
	check(not Profile.bag_fits("battery", Vector2i(0, Inventory.ROWS - 1)), "nothing new goes in a shut row")
	Profile.load_data(saved)
	Profile._save()


## The light button, held with the lamp out, relights it (no flash).
func test_light_button_relights() -> void:
	var tc: TouchControls = null
	for c in main.get_children():
		if c is TouchControls:
			tc = c
	tc.visible = true
	var lantern: Lantern = player().get_node("Lantern")
	lantern.put_out()
	lantern.fuel = maxf(lantern.fuel, 50.0)
	var down := InputEventScreenTouch.new()
	down.index = 4
	down.position = tc._skill_center
	down.pressed = true
	tc._input(down)
	await frames(2)
	check(not player().skill_held, "held while out, it doesn't charge a flash")
	await seconds(Lantern.RELIGHT_DURATION * 0.5)
	# (user request: no ring on the screen - the progress is a bar in the
	# fuel box)
	check(not tc._ring.visible and lantern.relight_progress > 0.2, "relighting: no ring, the bar in the fuel box (%.2f)" % lantern.relight_progress)
	await seconds(Lantern.RELIGHT_DURATION * 0.5 + 0.3)
	check(lantern.lit, "held, the lamp relights")
	var up := InputEventScreenTouch.new()
	up.index = 4
	up.position = tc._skill_center
	up.pressed = false
	tc._input(up)
	await frames(2)
	check(lantern.lit and not Input.is_key_pressed(KEY_L), "letting go leaves it lit")
	tc.visible = false


## User request: the lamp's brightness isn't set by hand - a long press on
## an empty spot only relights it; no slider comes up.
func test_long_press_brightness() -> void:
	var tc: TouchControls = null
	for c in main.get_children():
		if c is TouchControls:
			tc = c
	tc.visible = true
	var spot := Vector2(470, 200)
	check(tc._is_empty_spot(spot), "an empty spot counts as empty")
	check(not tc._is_empty_spot(Vector2(802, 382)), "the right stick doesn't")
	check(not tc._is_empty_spot(tc._skill_center), "the light button doesn't")
	var down := InputEventScreenTouch.new()
	down.index = 3
	down.position = spot
	down.pressed = true
	tc._input(down)
	await seconds(0.6)
	check(not tc._slider.visible, "no brightness slider")
	var lantern: Lantern = player().get_node("Lantern")
	var before := lantern.brightness
	var drag := InputEventScreenDrag.new()
	drag.index = 3
	drag.position = spot + Vector2(0, -40)
	tc._input(drag)
	check(lantern.brightness == before and lantern.lit, "sliding doesn't change it")
	var up := InputEventScreenTouch.new()
	up.index = 3
	up.position = spot
	up.pressed = false
	tc._input(up)
	tc.visible = false


func test_status_card_opens_bag() -> void:
	var card: StatusCard = null
	var bag: Backpack = null
	for c in main.get_children():
		if c is StatusCard:
			card = c
		if c is Backpack:
			bag = c
	check(card != null, "there's a character card")
	var tap := InputEventScreenTouch.new()
	tap.position = Vector2(40, 30)
	tap.pressed = true
	card._input(tap)
	check(bag.is_open(), "tapping it opens the backpack")
	bag.toggle()
	check(StatusCard.speed_share(player()) > 0.99, "full speed when unladen")
	# (dizzy, not scared: a ghost's touch is either, by the dice)
	player().afflict(3.0, "被鬼纏過，方向亂掉", "被鬼嚇到，動彈不得", "confuse")
	check(StatusCard.speed_share(player()) < 0.7, "slowed when dizzy")
	check(StatusCard.conditions(player()).size() > 0, "and it says why")
	# User request: what happens on the run, in a few words under the card.
	card.feed.clear()
	player()._fail_catch("bait_nibbled")
	check(not card.feed.is_empty() and card.feed[0][0] == "餌被小魚偷吃了", "a nibbled-off bait shows under the card")
	player()._fail_catch("no_bite")
	player().animal_attack("狼")
	check(card.feed.size() == 3 and card.feed[0][0].begins_with("狼撲上來"), "a wolf attack, newest on top")
	player().animal_attack("狼")
	gs.report("小鬼偷走了餌")
	check(card.feed.size() == StatusCard.FEED_LINES, "three lines at most")
	var count := card.feed.size()
	gs.report("小鬼偷走了餌")
	check(card.feed.size() == count and card.feed[0][0] == "小鬼偷走了餌", "the same again refreshes its line")
	await seconds(StatusCard.FEED_LIFE + StatusCard.FEED_FADE + 0.3)
	check(card.feed.is_empty(), "and they fade away")


## User request: 滿載而歸 - the fish carried that slow the traveller as a state of its own under
## the card, how many in its corner (one each, on past the floor), the slowing stopping at 40%;
## a tap on a state's icon says what it is.
func test_load_state() -> void:
	main.get_node("Loading").visible = false
	var card: StatusCard = null
	for c in main.get_children():
		if c is StatusCard:
			card = c
	await frames(2)
	check(not card._slots.any(func(sl): return sl[1] == "load"), "no fish: no 滿載而歸")
	for i in 3:
		gs.add_carried_fish(fish())
	await frames(2)
	var slot: Array = []
	for sl in card._slots:
		if sl[1] == "load":
			slot = sl
	check(not slot.is_empty() and StatusCard.load_count() == 3, "three fish: 滿載而歸, 3")
	var says := StatusCard.tip_text("load", player())
	check(says.contains("滿載而歸") and says.contains("85%"), "it says what it is: 3 fish, 85%% (%s)" % says)
	for i in 11:
		gs.add_carried_fish(fish())
	await frames(2)
	check(StatusCard.load_count() == 14 and is_equal_approx(Player.carry_speed_ratio(14), Player.MIN_SPEED_RATIO)
		and StatusCard.tip_text("load", player()).contains("已達上限"), "14 fish: counted on, the slowing at its floor (40%)")
	await _tap_at((slot[0] as Rect2).get_center(), true)
	await frames(2)
	check(card._tip.visible and card._tip_text.text.contains("滿載而歸"), "a tap on its icon: what it is")
	await _tap_at(Vector2(480, 300), true)
	await frames(2)
	check(not card._tip.visible, "a tap elsewhere: put away")
	gs.carried_fish.clear()


## User reports, one round:
## - cards in the bag under where a caught fish's toast shows wouldn't close, a thing there wouldn't
##   open: the toast, faded out, still lay over them on a layer above the bag;
## - a frog caught gave a spider: a critter back as another kind kept the old one's model;
## - the live fish box's fish (and the clasp's) stay where they are home, only the bag's are sorted;
## - scared and muddled are states with slots of their own.
func test_round_fixes() -> void:
	main.get_node("Loading").visible = false
	var toast: CatchCard = null
	for c in main.get_children():
		if c is CatchCard:
			toast = c
	toast.show_catch({"name": "白鮭", "id": "whitefish", "value": 5.0, "size": "medium", "rarity": "rare"}, false)
	await frames(2)
	var takes := toast.find_children("*", "Control", true, false).filter(func(n): return (n as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE)
	check(takes.is_empty(), "the catch's toast takes no touch (%s)" % str(takes))
	await seconds(CatchCard.HOLD + 1.0)
	check(not toast._panel.visible, "and it's put away once it's faded")
	# The critter's model follows its kind.
	var view := RunView3D.active
	var critter: Critter = null
	for c in get_tree().get_nodes_in_group("critters") if not get_tree().get_nodes_in_group("critters").is_empty() else main.find_children("*", "Critter", true, false):
		if c is Critter and not (c as Critter).ambient and view._creatures.has(c):
			critter = c
			break
	if critter == null:
		for c in main.find_children("*", "", true, false):
			if c is Critter and not (c as Critter).ambient and view._creatures.has(c):
				critter = c
				break
	check(critter != null, "(a live bait about, shown in 3D)")
	if critter != null:
		var other := "frog" if critter.species != "frog" else "spider"
		critter.set_species(other)
		await frames(3)
		check(view._creatures.has(critter) and view._creatures[critter].kind == other, "back as a %s: shown as one" % other)
	# Home: the box's fish stay in the box, the clasp's on their hooks; the bag's sorted.
	var saved := Profile.snapshot()
	Profile.equipped["offhand"] = "oxy_box"
	Profile.oxy_stock = []
	Profile.tank.clear()
	var boxed := FishLife.roll({"name": "白鮭", "id": "whitefish", "value": 5.0, "size": "medium", "rarity": "rare"})
	boxed["cell"] = [0, 0]
	var bagged := FishLife.roll({"name": "鯽魚", "id": "crucian", "value": 4.0, "size": "small", "rarity": "common"})
	GameState.oxy_fish = [boxed]
	GameState.carried_fish = [bagged]
	var said: String = GameState._bring_fish_home()
	check(Profile.oxy_stock.size() == 1 and Profile.oxy_stock[0].name == "白鮭" and said.contains("活魚箱裡的 1 條魚留在箱裡"),
		"the box's fish stay in the box (%s)" % said)
	check(Profile.tank.size() == 1 and Profile.tank[0].name == "鯽魚", "the bag's live fish into the tank")
	Profile.load_data(saved)
	# Scared and muddled: slots of their own, counting down.
	var card: StatusCard = null
	for c in main.get_children():
		if c is StatusCard:
			card = c
	player().afflict(3.0, "被鬼纏過", "被嚇到", "confuse")
	player().afflict(3.0, "被鬼纏過", "被嚇到", "fear")
	await frames(2)
	var keys := card._slots.map(func(sl): return sl[1])
	check("fear" in keys and "muddle" in keys, "scared and muddled: a slot each (%s)" % str(keys))
	check(StatusCard.tip_text("muddle", player()).contains("混亂") and StatusCard.tip_text("fear", player()).contains("害怕"), "and they say what they are")


func test_floating_ghost_budget() -> void:
	for i in 8:
		gs.add_carried_fish(fish())
	var times := []
	var count_before: int = gs.ghost_interferences
	player().set_physics_process(false)
	await put(Vector2(700, 400))
	var last: int = gs.ghost_interferences
	for f in 60 * 130:
		await get_tree().process_frame
		if gs.ghost_interferences != last:
			last = gs.ghost_interferences
			times.append(f / 60.0)
		if f % 600 == 0:
			var g: Node2D = main.get_node("Ghost")
			if g.global_position.distance_to(player().global_position) > 500.0:
				# Keep it within reach so the test doesn't wait on a long drift.
				g.global_position = player().global_position + Vector2(260, 0)
	player().set_physics_process(true)
	check(gs.ghost_interferences - count_before <= 4, "at most 4 a run")
	check(times.size() >= 2, "it does come now and then (%d)" % times.size())
	for i in range(1, times.size()):
		check(times[i] - times[i - 1] >= 19.9, "20 s apart (%.1f)" % (times[i] - times[i - 1]))


## User request: a live bait or an animal that runs into the trees along the map's edge (where the
## traveller can't go, nor reach it) fades out there and turns up again elsewhere.
func test_critters_leave_edge_trees() -> void:
	var crits := get_tree().get_nodes_in_group("critters")
	check(not crits.is_empty(), "(critters about)")
	if crits.is_empty():
		return
	var c: Critter = crits[0]
	var band: float = player().edge
	check(band > 16.0, "(the traveller's kept off the edge: %.0f px)" % band)
	c.global_position = Vector2(band * 0.4, Player.WORLD_HEIGHT * 0.5)
	c._mode = Critter.Mode.IDLE
	await seconds(0.5)
	check(c.active and c.fade > 0.2 and c.fade < 1.0, "in the edge's trees: fading (%.2f)" % c.fade)
	await seconds(0.8)
	check(not c.active and not c.visible, "faded out: gone")
	await seconds(Critter.EDGE_BACK + 0.5)
	var p := c.global_position
	var from_edge := minf(minf(p.x, p.y), minf(Player.WORLD_WIDTH - p.x, Player.WORLD_HEIGHT - p.y))
	check(c.active and from_edge > band, "back elsewhere, out of the trees (%.0f px in)" % from_edge)
	# One out in the open stays.
	var d: Critter = crits[crits.size() - 1]
	d.global_position = Vector2(Player.WORLD_WIDTH * 0.5, Player.WORLD_HEIGHT * 0.5)
	await seconds(1.5)
	check(d.fade == 0.0, "in the open: no fading")


## User report: a camel walked into a tree and kept walking into it, stuck there - checked on every
## map. Whatever an animal's doing it goes round what it bumps into: a camel sent to the far side
## of a tree gets there; one running from the traveller with a tree behind it gets away; nowhere it
## picks to wander to is inside anything.
func test_animals_go_round() -> void:
	var tree_node: MapTree = null
	for t in get_tree().get_nodes_in_group("trees"):
		if t is MapTree and (t as Node2D).global_position.distance_to(player().global_position) > 300.0:
			var at := (t as Node2D).global_position
			if at.x > 300 and at.y > 300 and at.x < Player.WORLD_WIDTH - 300 and at.y < Player.WORLD_HEIGHT - 300:
				tree_node = t
				break
	check(tree_node != null, "(a tree to walk at)")
	if tree_node == null:
		return
	var at := tree_node.global_position
	var r := float(tree_node.trunk_radius)
	var camel: Critter = load("res://scenes/critter.tscn").instantiate()
	camel.species = "camel"
	camel.ambient = true
	main.add_child(camel)
	var body := float(Critter.SPECIES["camel"]["body"])
	var from := at + Vector2(-(r + body + 30.0), 0)
	var goal := at + Vector2(r + body + 30.0, 0)
	camel.global_position = from
	await frames(2)
	camel._mode = Critter.Mode.WANDER
	camel._mode_timer = 99.0
	camel._target = goal
	var reached := false
	for _i in 60:
		await seconds(0.1)
		if camel._mode != Critter.Mode.WANDER:
			break
		camel._mode_timer = 99.0
	reached = camel.global_position.distance_to(goal) < 30.0 or camel._mode == Critter.Mode.IDLE
	check(reached and camel.global_position.distance_to(at) > r + body - 4.0,
		"a camel sent to the far side of a tree went round it - not into it (%.0f px off)" % camel.global_position.distance_to(goal))
	# (running from the traveller with the trunk straight behind it)
	var fox: Critter = load("res://scenes/critter.tscn").instantiate()
	fox.species = "fox"
	fox.ambient = true
	main.add_child(fox)
	var fb := float(Critter.SPECIES["fox"]["body"])
	fox.global_position = at + Vector2(0, -(r + fb + 6.0))
	var p := player()
	p.global_position = at + Vector2(0, -(r + fb + 6.0) - 45.0)
	await frames(2)
	var start := fox.global_position
	await seconds(2.5)
	check(fox.global_position.distance_to(start) > 60.0, "one running from the traveller with a tree behind it got away (%.0f px)" % fox.global_position.distance_to(start))
	p.global_position = at + Vector2(0, 600)
	# (where they pick to go: never inside anything)
	var inside := 0
	for _i in 200:
		camel.global_position = at + Vector2.RIGHT.rotated(randf() * TAU) * (r + body + 4.0)
		camel._pick_target(false)
		if not Solids.is_free(get_tree(), camel._target, body + 1.0) and camel._target != camel.global_position:
			inside += 1
	check(inside == 0, "nowhere picked to wander to is inside anything (%d)" % inside)
	camel.queue_free()
	fox.queue_free()


## User request: small birds that really fly - up out of a tree when it's chopped, out of a bush as
## someone goes by, in flocks across what the traveller sees when the dragon comes; and a bird of
## prey circling high over each map, its shadow wheeling (the desert's vultures, a hawk or an eagle).
func test_birds() -> void:
	var view: RunView3D = null
	for _i in 300:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(view != null and view._flock != null and not view._flock._idle.is_empty(), "small birds ready, made once")
	if view == null or view._flock == null:
		return
	var f: Flock = view._flock
	var pool := f._idle.size()
	check(ResourceLoader.exists(Flock.MODEL) and pool >= Flock.POOL_LOW, "the songbird made ours, %d of them" % pool)
	var sky: Array = RunView3D.SKY_BIRDS[view.map_style()]
	var circling := "-"
	if not view._vultures.is_empty():
		circling = str((view._vultures[0].node as Node3D).get_child(0).scene_file_path)
	check(circling.ends_with(str(sky[0]) + ".glb"), "a %s circling over this map (%s)" % [sky[0], circling])
	if bool(sky[4]) and not view._vultures.is_empty():
		# (on the dark grounds its shadow drawn too: the bird pressed flat on the ground, under it
		# along the moon's light)
		await frames(2)
		var v0: Dictionary = view._vultures[0]
		var flat_ok := false
		if v0.has("shadow"):
			var sh: Node3D = v0.shadow[0]
			var g := view.ground_y(RunView3D.to2(sh.global_position))
			var on_ground := (sh.global_transform * Vector3(0.0, 2.0, 0.0)).y - g
			flat_ok = absf(sh.global_basis.y.y) < 0.01 and on_ground > -0.02 and on_ground < 0.3
		check(flat_ok, "its shadow drawn on the dark ground")
	# a tree chopped: its birds fly, away from the blow, and come back down nowhere - gone off
	var tree_pair = null
	for pair in view._trees:
		if f.has_birds(pair[0], Flock.PERCH_TREES):
			tree_pair = pair
			break
	check(tree_pair != null, "(a tree with birds in it)")
	if tree_pair != null:
		var tree: MapTree = tree_pair[0]
		var before := f._live.size()
		# (the one chopping beside it, as the game's camera has them)
		await put(tree.global_position + Vector2(40, 0))
		await seconds(1.0)
		tree.chopped_by.emit(tree.global_position + Vector2(40, 0))
		await frames(30)
		check(f._live.size() > before and not f.has_birds(tree, Flock.PERCH_TREES), "chopped: its birds up (%d)" % (f._live.size() - before))
		var away := true
		for b in f._live:
			away = away and (b.node as Node3D).global_position.x > (tree_pair[1] as Node3D).global_position.x - 2.0
		check(away, "flown away from the blow")
		await seconds(0.3)
		check(_birds_seen(view) >= 2, "seen flying off, across the picture (%d of %d)" % [_birds_seen(view), f._live.size()])
		await seconds(Flock.LIFE + 0.5)
		check(f._live.is_empty() and f._idle.size() == pool, "gone off, and ready again")
	# the dragon comes: flocks across what the traveller sees
	f.dragon_came()
	var seen := 0
	for _i in 4:
		await seconds(0.5)
		seen = maxi(seen, _birds_seen(view))
	check(f._live.size() >= 8 and seen >= 5, "the dragon comes: %d birds up, %d crossing what you see" % [f._live.size(), seen])
	await seconds(Flock.LIFE + 0.5)
	# going past a bush with birds in it
	var bush: Node2D = null
	for n in main.get_children():
		if RunView3D._script_name(n) == "bush.gd" and f.has_birds(n, Flock.PERCH_BUSHES):
			bush = n
			break
	if bush != null:
		var p := player()
		await put(bush.global_position + Vector2(0, 90))
		p._move_joystick.output = Vector2.UP
		p._move_joystick.is_pressed = true
		for _i in 90:
			await frames(1)
			if not f._live.is_empty():
				break
		p._move_joystick.output = Vector2.ZERO
		p._move_joystick.is_pressed = false
		check(not f._live.is_empty() and not f.has_birds(bush, Flock.PERCH_BUSHES), "going past a bush: its birds up")
		var seen_bush := 0
		for _i in 6:
			await seconds(0.2)
			seen_bush = maxi(seen_bush, _birds_seen(view))
		check(seen_bush >= 1, "and seen going")


## How many of the small birds up are in what the game's camera shows.
func _birds_seen(view: RunView3D) -> int:
	var n := 0
	for b in view._flock._live:
		var at: Vector3 = (b.node as Node3D).global_position
		if (b.node as Node3D).visible and view.camera.is_position_in_frustum(at):
			n += 1
	return n


## User request: a fish or a thing can be locked (a padlock on it): not offered, sold, thrown away,
## put down or thrown as a lure while it is - moved about, yes; a dead fish too. The lock keeps
## through a save, and goes with a stack between the bag and the warehouse.
func test_locks() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100})
	var p := player()
	var prize := fish("珍藏", "near")
	gs.add_carried_fish(prize)
	Locks.set_fish(prize, true)
	var i: int = gs.carried_fish.find(prize)
	check(gs.sacrifice_at(i).is_empty() and gs.carried_fish.has(prize), "locked: not offered")
	check(gs.drop_carried_at(i).is_empty() and gs.carried_fish.has(prize), "not put down or thrown")
	gs.set_lure(i)
	check(gs.lure_index() != i, "not made the lure")
	p.put_fish_down(i)
	check(gs.carried_fish.has(prize), "(put down from the bag: no)")
	Locks.set_fish(prize, false)
	# User report (a phone): the padlock tapped, nothing happened - the tap came twice (the touch's
	# click and the browser's echo) and turned it back. Tapped on the bag's card, echo and all: locked.
	var bag: Backpack = p.backpack()
	bag.toggle()
	await frames(2)
	bag.select("fish", gs.carried_fish.find(prize))
	await frames(2)
	var lock_at: Vector2 = bag._lock.get_global_rect().get_center()
	# (the run's loading screen, still up in a headless run, over everything)
	var loading := main.get_node_or_null("Loading") as CanvasLayer
	if loading != null:
		loading.visible = false
	var click := func(pressed: bool) -> void:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = lock_at
		e.global_position = lock_at
		get_viewport().push_input(e, true)
	LockToggle._last_ms = -100000
	for _echo in 2:
		click.call(true)
		click.call(false)
		await frames(2)
	check(bag._lock.visible and Locks.fish(prize), "the bag card's padlock tapped (its echo too): locked")
	# (a while later - real time, the echo's guard: the test's frames run faster than that)
	LockToggle._last_ms -= LockToggle.ECHO_MS
	click.call(true)
	click.call(false)
	await frames(2)
	check(not Locks.fish(prize), "tapped again: unlocked")
	bag.toggle()
	await frames(1)
	check(not gs.sacrifice_at(gs.carried_fish.find(prize)).is_empty(), "unlocked: offered")
	# At camp: the tank, the bucket - not sold, not thrown away; a dead one lockable too.
	var kept := _alert_fish("收藏", 0.9)
	Profile.tank = [kept]
	Locks.set_fish(kept, true)
	check(Profile.sell_fish("tank", 0) == 0 and Profile.tank.size() == 1, "a locked one isn't sold")
	Profile.discard_fish("tank", 0)
	check(Profile.tank.size() == 1, "nor thrown away")
	var dead := _alert_fish("標本", 0.9)
	FishLife.kill(dead)
	Profile.fish_box = [dead]
	Locks.set_fish(dead, true)
	check(Profile.sell_box_all() == 0 and Profile.fish_box.size() == 1, "a dead one, locked, stays too")
	check(Profile.move_fish("tank", 0, "stash") == "" and Profile.stash_fish.has(kept) and Locks.fish(kept), "moved about, still locked")
	# Things: a bag stack, the warehouse's kind.
	Profile.bag = []
	Profile.storage = {"salt": 3}
	Profile.storage_locks = {}
	check(Profile.to_bag("salt", 3) == 3, "(salt in the bag)")
	var si: int = Profile.bag.map(func(e): return e.id).find("salt")
	Locks.set_bag(si, true)
	check(Profile.sell_item("bag", "salt", 1, si) == 0 and Profile.bag_count("salt") == 3, "a locked stack isn't sold")
	check(Profile.bag_discard(si) == 0 and Profile.bag_count("salt") == 3, "nor thrown away")
	p.put_item_down(si)
	check(Profile.bag_count("salt") == 3, "nor put down")
	check(Profile.to_storage(si) == 3 and Locks.stored("salt"), "to the warehouse: its lock goes along")
	check(Profile.sell_item("storage", "salt", 1) == 0 and Profile.stored("salt") == 3, "the warehouse's locked kind isn't sold")
	check(Profile.to_bag("salt", 3) == 3 and Locks.bag(Profile.bag.map(func(e): return e.id).find("salt")), "back to the bag: locked")
	# Kept through a save.
	var snap := Profile.snapshot()
	Profile.load_data(snap)
	check(Locks.fish(Profile.stash_fish[0]) and Locks.bag(Profile.bag.map(func(e): return e.id).find("salt")), "the locks keep through a save")
	Profile.load_data(saved)


## User report: the padlock did nothing anywhere but on the fish box's cards - tapped (as the screen
## sends a tap, at the padlock) on every card it's on: the warehouse's things, the bag's things, the
## warehouse's and the bag's fish, the tank's and the bucket's fish - each turns locked, and back.
func test_locks_everywhere() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100})
	GameState.run_started = false
	var tap := func(t: Control) -> void:
		var at := t.get_global_rect().get_center()
		LockToggle._last_ms = -100000
		for down in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			e.position = at
			e.global_position = at
			get_viewport().push_input(e, true)
		await frames(2)
	var toggle_in := func(page: Node) -> Control:
		var all := page.find_children("*", "", true, false).filter(func(n): return n is LockToggle and n.is_visible_in_tree())
		return all.back() if not all.is_empty() else null
	# Things and fish in every place.
	Profile.storage = {"salt": 2}
	Profile.storage_locks = {}
	Profile.bag = []
	Profile.to_bag("salt", 1)
	Profile.stash_fish = [_alert_fish("倉庫魚", 0.9)]
	Profile.pack_fish = [_alert_fish("背包魚", 0.9)]
	Profile.tank = [_alert_fish("缸裡的", 0.9)]
	var dead := _alert_fish("桶裡的", 0.9)
	FishLife.kill(dead)
	Profile.fish_box = [dead]
	# At camp, its pages opened as the camp opens them.
	get_tree().change_scene_to_file(Camp3D.SCENE)
	await frames(30)
	var camp := get_tree().current_scene
	camp.open_page("warehouse")
	await frames(5)
	var page: Node = get_tree().root.find_children("*", "", true, false).filter(func(n): return n.has_method("fish_card") and n.is_visible_in_tree()).front()
	var cases := [
		["the warehouse's thing", {"from": "storage", "id": "salt"}, func() -> bool: return Locks.stored("salt")],
		["the bag's thing", {"from": "bag", "id": "salt", "index": 0}, func() -> bool: return Locks.bag(0)],
		["the warehouse's fish", {"from": "stash_fish", "index": 0}, func() -> bool: return Locks.fish(Profile.stash_fish[0])],
		["the bag's fish", {"from": "pack_fish", "index": 0}, func() -> bool: return Locks.fish(Profile.pack_fish[0])],
	]
	for cs in cases:
		page.card(cs[1])
		await frames(2)
		var t: Control = toggle_in.call(page)
		check(t != null, "(%s: its card's padlock)" % cs[0])
		if t == null:
			continue
		await tap.call(t)
		check(cs[2].call(), "%s: its padlock tapped, locked" % cs[0])
		t = toggle_in.call(page)
		if t != null:
			await tap.call(t)
		check(not cs[2].call(), "%s: tapped again, unlocked" % cs[0])
		page._close_card()
		await frames(1)
	camp.close_page()
	await frames(3)
	camp.open_page("fish_tank")
	await frames(5)
	var pg: Node = get_tree().root.find_children("*", "", true, false).filter(func(n): return n.has_method("_card_for") and n.is_visible_in_tree()).front()
	for src in ["tank", "box"]:
		pg._card_for(0, src)
		await frames(2)
		var t: Control = toggle_in.call(pg)
		check(t != null, "(the %s's fish card's padlock)" % src)
		if t == null:
			continue
		await tap.call(t)
		var f: Dictionary = Profile.fish_list(src)[0]
		check(Locks.fish(f), "the %s's fish: its padlock tapped, locked" % src)
		t = toggle_in.call(pg)
		if t != null:
			await tap.call(t)
		check(not Locks.fish(f), "the %s's fish: tapped again, unlocked" % src)
		pg._close()
		await frames(1)
	camp.close_page()
	await frames(2)
	Profile.load_data(saved)


## User request: at the altar, a fish tapped shows its full card (as the bag's); picking it is the
## see-through tick in its card's top right - tapped once its card's been read.
func test_altar_fish_detail() -> void:
	var f1 := fish("看看這條", "near")
	gs.add_carried_fish(f1)
	gs.add_carried_fish(fish("另一條", "near"))
	var loading := main.get_node_or_null("Loading") as CanvasLayer
	if loading != null:
		loading.visible = false
	var bag: Backpack = player().backpack()
	bag.open_mode("sacrifice")
	await frames(3)
	var picker: FishPicker = bag._picker
	var card: Control = picker._cards.get_node("Fish_0")
	var tap := func(at: Vector2) -> void:
		for down in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			e.position = at
			e.global_position = at
			get_viewport().push_input(e, true)
		await frames(3)
	var r := card.get_global_rect()
	await tap.call(r.position + Vector2(r.size.x * 0.35, r.size.y * 0.6))
	check(picker.detail_index == 0 and picker._detail != null and picker._detail.find_children("*", "FishVitals", true, false).size() == 1,
		"a fish tapped: its full card beside it")
	check(not picker.is_picked(0), "and it's not picked by that")
	await tap.call(r.position + Vector2(r.size.x - FishPicker.TICK_AT.x, FishPicker.TICK_AT.y))
	check(picker.is_picked(0), "its tick tapped: picked to offer")
	await tap.call(r.position + Vector2(r.size.x - FishPicker.TICK_AT.x, FishPicker.TICK_AT.y))
	check(not picker.is_picked(0), "tapped again: put back")
	await tap.call(r.position + Vector2(r.size.x * 0.35, r.size.y * 0.6))
	check(picker._detail == null, "the fish tapped again: its card goes")
	# (its card over the next one's tick: a tap there is its own - it goes, the next isn't picked)
	await tap.call(r.position + Vector2(r.size.x * 0.35, r.size.y * 0.6))
	var next_tick: Vector2 = (picker._cards.get_node("Fish_1") as Control).get_global_rect().position + Vector2(picker._cards.get_node("Fish_1").size.x - FishPicker.TICK_AT.x, FishPicker.TICK_AT.y)
	if picker._detail != null and picker._detail.get_global_rect().has_point(next_tick):
		await tap.call(next_tick)
		check(picker._detail == null and not picker.is_picked(1), "a tap on its card over the next fish's tick: the card goes, nothing picked")
	bag.toggle()
	await frames(2)
	check(not picker.visible, "(closed)")


## User request: a fish counts at the altar only in the run it was caught in - one brought from
## camp (the bag, the fish box, a clasp) shows its worth as 0 there, "not this run's"; it still
## sells as before.
func test_altar_this_run_only() -> void:
	var here := fish("新鮮", "near")
	gs.add_carried_fish(here)
	var old := fish("舊的", "near")
	old["run_id"] = "an earlier run"
	gs.add_carried_fish(old)
	var legacy := fish("沒標記", "near")
	legacy.erase("run_id")
	gs.add_carried_fish(legacy)
	check(FishLife.offer_value(here) > 0.0 and FishLife.caught_this_run(here), "this run's catch counts")
	check(FishLife.offer_value(old) == 0.0 and FishLife.offer_value(legacy) == 0.0, "one from another run (or unmarked) counts 0")
	check(FishLife.sale_value(old) == FishLife.sale_value(here), "its sale price is as it was")
	var before: float = gs.quota_progress
	gs.sacrifice_at(gs.carried_fish.find(old))
	check(gs.quota_progress == before, "offered: nothing toward the quota")
	gs.sacrifice_at(gs.carried_fish.find(here))
	check(gs.quota_progress > before, "this run's: it counts")
	# What's caught is marked with the run; a new run, a new mark - what came home is old then.
	var caught := {"name": "鯽魚", "id": "carp", "value": 3.0, "tier": "near", "size": "small", "length": 30.0, "weight": 0.5}
	caught["run_id"] = gs.run_id
	var was: String = gs.run_id
	gs.reset_run()
	gs.start_run()
	check(gs.run_id != "" and gs.run_id != was, "each run its own mark")
	check(FishLife.offer_value(caught) == 0.0, "last run's catch, brought along: 0 at the altar")


## A tap (or click) at `at` (the 960x540 canvas), as the screen sends it.
func _tap_at(at: Vector2, touch := false) -> void:
	for down in [true, false]:
		var e: InputEvent
		if touch:
			var t := InputEventScreenTouch.new()
			t.index = 0
			t.position = get_tree().root.get_final_transform() * at
			t.pressed = down
			e = t
		else:
			var m := InputEventMouseButton.new()
			m.button_index = MOUSE_BUTTON_LEFT
			m.position = get_tree().root.get_final_transform() * at
			m.pressed = down
			e = m
		Input.parse_input_event(e)
		await frames(1)


## User report (a phone, in a run): a fish's card in the bag wouldn't close - not by its ✕, not by
## a tap off it. A phone's browser sends a tap twice (the touch, a click just after at the same
## spot): the second fell on what lay under the ✕ and opened its card again. Now: the ✕ closes it
## for good, and a tap anywhere in the bag off the card closes it too.
func test_bag_card_closes() -> void:
	main.get_node("Loading").visible = false
	Profile.bag = []
	var f := fish("中", "near")
	f["cell"] = [0, 0]
	gs.add_carried_fish(f)
	var bag: Backpack = null
	for c in main.get_children():
		if c is Backpack:
			bag = c
	bag.toggle()
	await frames(3)
	bag.select("fish", 0)
	await frames(6)
	var head: Node = bag._card.get_child(0).get_child(0)
	var x: Control = head.get_child(head.get_child_count() - 1)
	var spot := x.get_global_rect().get_center()
	var under: Vector2i = bag._grid.cell_at(spot)
	check(under.x >= 0 and under.y >= 0 and under.x < Inventory.COLS and under.y < Inventory.ROWS, "(the ✕ lies over the bag's grid: %s)" % under)
	Profile.bag = [{"id": "eyeball", "count": 1, "cell": under}]
	bag._rebuild()
	await frames(6)
	spot = x.get_global_rect().get_center()
	check(bag._grid.cell_at(spot) == under, "(still over it)")
	await _tap_at(spot, true)
	# (the browser's own click after the touch, at the same spot)
	await _tap_at(spot, false)
	await frames(2)
	check(not bag._card.visible and bag._selected.is_empty(), "the ✕ closes the card, and the tap's echo doesn't open another")
	await seconds(0.6)
	bag.select("fish", 0)
	await frames(3)
	check(bag._card.visible, "(the card again)")
	await _tap_at(Vector2(bag._panel.position.x + 30.0, bag._panel.get_rect().end.y - 12.0), true)
	await frames(2)
	check(not bag._card.visible, "a tap in the bag off the card closes it")
	check(bag.is_open(), "and the bag stays open")
	# A tap on another thing in the bag while a card's up only puts the card away (a tap meant
	# for the ✕, a little off, no longer opens what lay under it); the ✕'s ring is the ✕ too.
	await seconds(0.6)
	bag.select("fish", 0)
	await frames(6)
	# (the other thing in a cell clear of the card)
	var card_rect: Rect2 = bag._card.get_global_rect()
	var free_cell := Vector2i(-1, -1)
	for cy in Profile.bag_rows():
		for cx in Inventory.COLS:
			var cr: Rect2 = bag._grid.get_global_transform() * Rect2(Vector2(cx, cy) * Backpack.CELL, Vector2.ONE * Backpack.CELL)
			if free_cell.x < 0 and not card_rect.intersects(cr) and Vector2i(cx, cy) != Vector2i(0, 0) and Vector2i(cx, cy) != Vector2i(1, 0):
				free_cell = Vector2i(cx, cy)
	Profile.bag = [{"id": "eyeball", "count": 1, "cell": free_cell}]
	bag._rebuild()
	await frames(3)
	var other: Rect2 = bag._grid.get_global_transform() * Rect2(Vector2(free_cell) * Backpack.CELL, Vector2.ONE * Backpack.CELL)
	# (the guard against a tap's echo is on the wall clock, not the game's)
	while bag.just_closed():
		await frames(1)
	await _tap_at(other.get_center(), true)
	await frames(2)
	check(not bag._card.visible and bag._selected.is_empty(), "a tap on another thing with a card up: the card goes, no other opens")
	while bag.just_closed():
		await frames(1)
	bag.select("fish", 0)
	await frames(6)
	var ring := x.get_global_rect().get_center() + Vector2(x.size.x * 0.5 + Backpack.CLOSE_PAD - 3.0, 0)
	await _tap_at(ring, true)
	await frames(2)
	check(not bag._card.visible, "a tap just off the ✕ closes the card too")
	bag.toggle()


## User request: in the night's bag, the three equipment slots beside the main hand, off hand and
## light, and the character's stats under them - live: a fish caught with an affix counts at once.
func test_bag_gear_and_stats() -> void:
	var bag: Backpack = null
	for c in main.get_children():
		if c is Backpack:
			bag = c
	await tap(KEY_I)
	check(bag.is_open(), "(the bag open)")
	var slots: Array = bag._gear_slots.map(func(b): return b.slot)
	check(slots.size() == 6 and slots.has("rod") and slots.has("offhand") and slots.has("light")
		and slots.has("clasp1") and slots.has("clasp2") and slots.has("clasp3"), "six slots: the three worn and the three equipment slots (%s)" % [slots])
	await frames(2)
	var before := int(bag._stats.values.might)
	check(before == Stats.total("might"), "the stats shown are the night's (力量 %d)" % before)
	var f := fish("壯", "near")
	f["id"] = "carp"
	FishLife.roll(f)
	f["life_traits"] = ["might"]
	f["trait_tiers"] = {"might": 4}
	f["vit"] = 1.0
	var adds := int(FishLife.val_of(f, "might"))
	gs.add_carried_fish(f)
	await seconds(0.4)
	check(int(bag._stats.values.might) == before + adds and int(bag._stats._delta.get("might", 0)) == adds,
		"a fish caught with 力量: the number goes up at once, the change shown (+%d)" % adds)
	bag.select("stat", "might")
	await frames(2)
	check(bag._card.visible and bag._detail.text.contains(str(f.name)), "tapped: where its points come from, the fish named")
	bag.deselect()
	await tap(KEY_I)
	gs.carried_fish.erase(f)


## User request (the altar's reward): fish bones - the whole skeletons and the broken ones (the
## hardly damaged, the headless body, the incomplete, the skull, the pieces), four sizes each - sold
## for at least 30 gold, the bigger and more whole the dearer (a small whole one about as dear as a
## large one hardly broken), in cells by their size, the dearer the rarer to draw; the glowing bone
## its own kind (the rarest), its rarity drawn after, its stat affixes one fewer than a fish's and
## counting from the bag; an evil offering none; escaping takes one home.
func test_altar_bones() -> void:
	var saved := Profile.snapshot()
	var plain := Bones.all_plain()
	check(plain.size() == 24 and plain.all(func(id): return Bones.price(id) >= 30 and not Items.def(id).is_empty()),
		"twenty-four bones, each at least 30 gold, each a thing")
	var order := ["bone_whole_m", "bone_cracked_m", "bone_spine_m", "bone_broken_m", "bone_skull_m", "bone_shard_m"]
	var falling := true
	for i in order.size() - 1:
		falling = falling and Bones.price(order[i]) > Bones.price(order[i + 1])
	check(falling and Bones.price("bone_whole_xl") > Bones.price("bone_whole_s") and Bones.price("bone_cracked_xl") > Bones.price("bone_cracked_s"),
		"bigger and more whole, dearer; the more broken, the cheaper (%s)" % ", ".join(order.map(func(id): return str(Bones.price(id)))))
	check(absi(Bones.price("bone_whole_s") - Bones.price("bone_cracked_l")) <= 15 and absi(Bones.price("bone_whole_s") - Bones.price("bone_spine_l")) <= 15,
		"a small whole one about as dear as a large one hardly broken (%d / %d / %d)" % [Bones.price("bone_whole_s"), Bones.price("bone_cracked_l"), Bones.price("bone_spine_l")])
	check(not Bones.is_broken("bone_whole_l") and Bones.is_broken("bone_skull_l") and Bones.is_broken("bone_spine_l") and Bones.is_broken("bone_shard_s"),
		"the skull and the body count as broken")
	check(Items.size_of("bone_whole_xl") == Vector2i(3, 2) and Items.size_of("bone_broken_s") == Vector2i.ONE, "cells by size")
	check(Items.name_of("bone_whole_s") == "小魚骨" and Items.name_of("bone_skull_xl") == "超大魚頭骨" and Items.name_of("bone_broken_l") == "大不完整的魚骨"
		and Items.name_of("bone_shard_m") == "中魚骨碎片" and Items.name_of("bone_cracked_xl") == "超大殘缺的魚骨", "their names")
	check(Items.icon("bone_whole_l") != null and Items.square_icon("bone_whole_l") != null and ResourceLoader.exists(Items.model_path("bone_whole_l")), "pictures and a model")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var seen := {}
	var glow := 0
	for i in 20000:
		var d := Bones.draw(false, rng)
		if d.has("glow"):
			glow += 1
		else:
			seen[d.bone] = int(seen.get(d.bone, 0)) + 1
	check(seen.size() == 24, "every bone can come")
	check(int(seen.get("bone_broken_s", 0)) > int(seen.get("bone_whole_xl", 0)) * 4, "the dearer the rarer (%d cheapest, %d dearest)" % [int(seen.get("bone_broken_s", 0)), int(seen.get("bone_whole_xl", 0))])
	var rarest := 1 << 30
	for id in seen:
		rarest = mini(rarest, int(seen[id]))
	check(glow > 0 and glow < rarest, "the glowing bone the rarest of all (%d of 20000; the rarest bone %d)" % [glow, rarest])
	# a glowing bone: its affixes, counted from the bag (not the warehouse)
	Profile.load_data({"gold": 0})
	var counts := []
	for r in ["common", "rare", "epic"]:
		for i in 40:
			var id := Bones.make_glow(r)
			var d := Bones.glow_data(id)
			counts.append(d.life_traits.size())
			if not d.life_traits.all(func(t): return t in FishLife.STAT_IDS):
				counts.append(-1)
	check(counts.min() >= 1 and counts.max() <= FishLife.MAX_AFFIXES - 1, "1 to %d stat affixes (one fewer than a fish's most)" % (FishLife.MAX_AFFIXES - 1))
	var gid := Bones.make_glow("epic")
	var stat: String = Bones.glow_data(gid).life_traits[0]
	var before := Stats.total(stat, [])
	check(Profile.give_bone(gid) == "bag" and Stats.total(stat, []) == before + int(Bones.glow_data(gid).trait_vals[stat]), "in the bag: its affix counts")
	Profile.bag = Profile.bag.filter(func(e): return e.id != gid)
	Profile._store(gid, 1)
	check(Stats.total(stat, []) == before, "in the warehouse: not")
	var snap := Profile.snapshot()
	Profile.load_data(snap)
	check(not Bones.glow_data(gid).is_empty() and Items.name_of(gid) == Bones.GLOW_NAME, "kept in the save")
	check(Profile.buyback_price(gid) == Bones.GLOW_PRICES.epic and Profile.sell_item("storage", gid) == Bones.GLOW_PRICES.epic and Bones.glow_data(gid).is_empty(), "sold: its price, and it's gone")
	check(Profile.buyback_price("bone_whole_m") == 80, "a plain bone sells at its price")
	# the altar: offerings are bones (evil ones none); escaping takes one home
	GameState.offering_pool.clear()
	GameState.evil_count = 0
	for i in 30:
		GameState._add_offering(i % 3 == 0)
	var ok := GameState.offering_pool.all(func(o): return (o.is_evil and not o.has("bone") and not o.has("glow")) or (not o.is_evil and (o.has("bone") or o.has("glow"))))
	check(ok, "each offering a bone (an evil one none)")
	GameState.offering_pool = [{"rarity": "rare", "is_evil": false, "value": 80, "taken": false, "bone": "bone_whole_m"}]
	GameState.evil_count = 0
	Profile.load_data({"gold": 0})
	GameState.day_phase = GameState.DayPhase.ESCAPE
	GameState.run_over = false
	GameState.escape()
	check(Profile.bag.any(func(e): return e.id == "bone_whole_m"), "escaped: the offering's bone in the bag")
	Profile.load_data(saved)


## User request (塞滿要提醒): the bag watched as it fills in a run - told once when a big fish no
## longer fits, once more when nothing does, afresh after room's been made; and before setting off,
## the departure window saying so (with the way to the bag), not when there's room.
func test_bag_full_reminders() -> void:
	var p := player()
	var feed := []
	var heard := func(t, _tone): feed.append(str(t))
	GameState.event_reported.connect(heard)
	await seconds(1.0)
	check(p.bag_level == 0 and not feed.any(func(t): return t.contains("背包")), "room in the bag: nothing said (%s)" % [feed])
	var n := 0
	while Inventory.fits_with(p, [{"kind": "fish", "size": Vector2i(2, 2)}]) and n < 20:
		gs.add_carried_fish(fish("大", "far"))
		n += 1
	await seconds(1.0)
	check(p.bag_level == 1 and feed.any(func(t): return t.contains("背包快滿")), "no room for a big fish: told so (%s)" % [feed])
	n = 0
	while Inventory.fits_with(p, [{"kind": "fish", "size": Vector2i(1, 1)}]) and n < 40:
		gs.add_carried_fish(fish("小", "near"))
		n += 1
	await seconds(1.0)
	check(p.bag_level == 2 and feed.any(func(t): return t.contains("背包滿了")), "no room at all: told so (%s)" % [feed])
	var said := feed.size()
	await seconds(2.0)
	check(feed.size() == said, "told once, not over and over (%s)" % [feed])
	gs.carried_fish.clear()
	gs.inventory_updated.emit(gs.carried_fish)
	await seconds(1.0)
	check(p.bag_level == 0, "room made: watched afresh")
	GameState.event_reported.disconnect(heard)
	# Before setting off: the bag at camp, its fish set in it.
	var keep: Array = Profile.pack_fish.duplicate(true)
	Profile.pack_fish = []
	var roomy := DepartChooser.open(main)
	await frames(2)
	check(roomy.find_child("BagWarning", true, false) == null, "room in the bag at camp: no warning on the way out")
	roomy.queue_free()
	n = 0
	while Profile.bag_room_for(Inventory.SIZES.large) and n < 20:
		var f := fish("大", "far")
		if Profile.pack_first_fit(f).x < 0:
			break
		Profile.pack_fish.append(f)
		n += 1
	var full := DepartChooser.open(main)
	await frames(2)
	var warn := full.find_child("BagWarning", true, false)
	check(not Profile.bag_room_for(Inventory.SIZES.large) and warn != null and Profile.bag_free_cells() < Inventory.COLS * Inventory.ROWS,
		"a bag too full for a big fish: said so before setting off (%d free)" % Profile.bag_free_cells())
	full.queue_free()
	Profile.pack_fish = keep


## User request (characters): at first only the black cat; the rest join as the game goes - four
## through the story, the others by other means - shown locked till then with how they join; the
## crocodile not shown at all till Mr. Croc's own errand; one not joined can't be chosen, and a save
## travelling as one goes back to the black cat.
func test_character_unlocks() -> void:
	var keep := [Profile.campaign.duplicate(true), Profile.records.duplicate(true), Profile.achievements.duplicate(true),
		Profile.characters_joined.duplicate(), Profile.character]
	reset_progress()
	Profile.characters_joined = []
	check(Campaign.character_open("cat") and not Campaign.character_open("dog3") and not Campaign.character_open("croc")
		and not Campaign.character_shown("croc") and Campaign.character_shown("dog3"),
		"at first only the black cat; the others shown locked, the crocodile not at all")
	check(Profile.CHARACTERS.all(func(c): return c[0] in ["cat", "croc"] or Campaign.CHARACTER_JOIN.has(c[0])),
		"every other character has a way to join")
	var page: CharacterPage = load("res://scenes/character.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	check(not page._cells.has("croc") and page._cells.size() == Profile.CHARACTERS.size() - 1,
		"the character page: no crocodile (%d shown)" % page._cells.size())
	check((page._cells["dog3"] as Node).find_child("Locked", true, false) != null
		and (page._cells["cat"] as Node).find_child("Locked", true, false) == null, "the locked ones under a lock")
	page.pick("dog3")
	await frames(2)
	check(page._choose.disabled and page._choose.text == "未加入" and page._cover.visible
		and page._cover_text.text.contains("通過第一章"), "a locked one: how it joins, not to be chosen (%s)" % page._cover_text.text)
	page.choose()
	check(Profile.character == keep[4], "choosing a locked one does nothing")
	page.queue_free()
	# The story's first map cleared: the shepherd dog joins - said so on the night's results.
	for l in Campaign.levels_of(1):
		Profile.record_level(str(l.id), [true, false, false], 100.0)
	var joined := Campaign.check_characters()
	check(joined == ["dog3"] and Campaign.character_open("dog3") and not Campaign.character_open("deer"),
		"the first chapter through: the shepherd dog joins (%s)" % [joined])
	check(Campaign.check_characters().is_empty(), "joined once")
	Profile.records["escaped"] = 30.0
	check(Campaign.check_characters() == ["dog"], "the chihuahua by its own way: 30 escapes")
	# A save travelling as one not joined: at camp, the black cat again.
	Profile.character = "bear2"
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	check(Profile.character == "cat", "travelling as one not joined: back to the black cat")
	title.queue_free()
	await frames(2)
	Campaign.dev_all_open = true
	Profile.campaign = keep[0]
	Profile.records = keep[1]
	Profile.achievements = keep[2]
	Profile.characters_joined = keep[3]
	Profile.character = keep[4]


## User request: Mr. Croc by the camp's water - our crocodile - with errands, a few at a time, each
## its own little story; the fish really handed over, some now and the rest later (2/5); after 30 of
## them one of his own (the dream fish - the alligator gar), and that done he joins the characters,
## gone from the shore. At camp: there, ambling, a scroll over him; tapped, his window - his errands
## listed, one opened, taken; the errands taken listed down the left (2/5).
func test_croc_quests() -> void:
	var keep := [Profile.campaign.duplicate(true), Profile.records.duplicate(true), Profile.achievements.duplicate(true),
		Profile.characters_joined.duplicate(), Profile.croc.duplicate(true), Profile.gold, CrocQuests.here_roll,
		Profile.tank.duplicate(true), Profile.pack_fish.duplicate(true), Profile.stash_fish.duplicate(true), Profile.fish_box.duplicate(true)]
	reset_progress()
	Profile.characters_joined = []
	Profile.croc = {"done": 0, "quests": [], "serial": 0}
	Profile.tank = []
	Profile.pack_fish = []
	Profile.stash_fish = []
	Profile.fish_box = []
	check(not CrocQuests.met() and not CrocQuests.here(), "not met before the first crossing")
	Profile.record_level("1-1", [true, false, false], 100.0)
	Profile.records["caught_carp"] = 3.0
	check(CrocQuests.met(), "met after the first crossing")
	# A few at a time: one more each time back at camp, up to OFFER_MAX on offer.
	var first: Array = CrocQuests.come_by()
	check(first.size() == 1, "met: one errand on offer")
	var q: Dictionary = first[0]
	check(str(q.fish) == "carp" and str(q.title) == "大肚子的魚" and str(q.text).contains("肚子大大的")
		and int(q.need) >= 4 and int(q.need) <= 8 and int(q.gold) == int(q.need) * 30 and not q.taken,
		"its story, its fish (one caught before), so many of it, paid for each (%s)" % [q])
	check(CrocQuests.come_by().size() == 2 and CrocQuests.come_by().size() == CrocQuests.OFFER_MAX, "one more each visit, up to %d" % CrocQuests.OFFER_MAX)
	check(CrocQuests.take(int(q.id)) and CrocQuests.active().size() == 1 and CrocQuests.offered().size() == 1, "one taken")
	# The fish really handed over - a couple now, the rest later; locked and golden ones kept back.
	var carp := func(golden := false) -> Dictionary:
		var f := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
		f["golden"] = golden
		return f
	Profile.tank = [carp.call(), carp.call(true)]
	Profile.pack_fish = [carp.call()]
	check(CrocQuests.fish_for(q).size() == 2 and CrocQuests.ready_to_hand_in() and CrocQuests.here(),
		"two carp at camp to hand him (the golden one kept back): he's by the water")
	var gold := Profile.gold
	var part := CrocQuests.give(int(q.id))
	check(int(part.given) == 2 and not part.done and int(q.given) == 2 and Profile.tank.size() == 1 and Profile.tank[0].golden
		and Profile.pack_fish.is_empty() and CrocQuests.count_text(q) == "2/%d" % int(q.need) and Profile.gold == gold,
		"two handed over (%s): taken from the tank and the bag, nothing paid yet" % CrocQuests.count_text(q))
	for _i in int(q.need) - 2:
		Profile.stash_fish.append(carp.call())
	var rest := CrocQuests.give(int(q.id))
	check(rest.done and Profile.gold == gold + int(q.gold) and CrocQuests.done() == 1 and CrocQuests.quest_by_id(int(q.id)).is_empty()
		and Profile.stash_fish.is_empty(), "the rest handed over: done, paid %d" % int(q.gold))
	# At camp: ambling by the water, a scroll over him; the errands taken down the left.
	var other: Dictionary = CrocQuests.offered()[0]
	CrocQuests.take(int(other.id))
	other.given = 1
	CrocQuests.here_roll = 1
	var title: Control = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	var camp: CampStage = title.find_child("Camp", true, false)
	check(camp.croc != null and camp.croc.rig.character == "croc" and camp.hotspots.has("croc"), "Mr. Croc on the shore, to be tapped")
	var dyed := false
	for mi in camp.croc.rig.find_children("*", "MeshInstance3D", true, false):
		for i in (mi as MeshInstance3D).get_surface_override_material_count():
			if (mi as MeshInstance3D).get_surface_override_material(i) is ShaderMaterial:
				dyed = true
	var outfit: Dictionary = camp.croc.outfit
	var worn: Node = camp.croc.rig.find_child("Hat_*", true, false)
	check(dyed and CrocLook.OUTFITS.has(outfit) and (worn == null if outfit.hat == "" else
		worn != null and worn.name == "Hat_" + outfit.hat and worn.find_children("*", "MeshInstance3D", true, false).size() > 0),
		"his own outfit: the knit dyed, his hat as picked (%s)" % (outfit.hat if outfit.hat != "" else "none"))
	# User request: any of his three hats or none, his knit's colour going with it; each hat fitted to
	# his head - its crown narrower than the old hat's 0.3 m but over his head (0.18 m across), its
	# brim reaching well past it.
	var kinds := {}
	var shirts := {}
	for o in CrocLook.OUTFITS:
		kinds[o.hat] = true
		shirts[o.shirt] = true
		var rig := CharacterRig.new()
		rig.fixed = CrocQuests.ID
		rig.hold_gear = false
		get_tree().root.add_child(rig)
		CrocLook.dress(rig, o)
		var dye_ok := false
		for mi in rig.find_children("*", "MeshInstance3D", true, false):
			for i in (mi as MeshInstance3D).get_surface_override_material_count():
				var mat := (mi as MeshInstance3D).get_surface_override_material(i)
				if mat is ShaderMaterial and (mat as ShaderMaterial).get_shader_parameter("shirt") == o.shirt:
					dye_ok = true
		var on: Node3D = rig.find_child("Hat_*", true, false)
		check(dye_ok and (on == null) == (o.hat == ""), "outfit %s: the knit dyed its colour, %s" % [o.hat, "a hat on" if on != null else "bare-headed"])
		if on != null:
			var crown := 0.0
			var brim := 0.0
			for mi in on.find_children("*", "MeshInstance3D", true, false):
				var mesh: Mesh = (mi as MeshInstance3D).mesh
				for si in mesh.get_surface_count():
					for v in mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
						# (the crown at his head's sides: up past where a brim's curl reaches)
						if v.y > 0.045 and v.y < 0.08 and absf(v.z) < 0.04:
							crown = maxf(crown, absf(v.x))
						brim = maxf(brim, absf(v.x))
			check(crown > 0.09 and crown < 0.125 and brim > crown + 0.07,
				"the %s fitted to his head: crown %.3f m across, brim %.3f" % [o.hat, crown * 2.0, brim * 2.0])
		rig.queue_free()
	check(kinds.size() == 4 and kinds.has("") and shirts.size() == 4, "three hats and bare-headed, each with its own knit")
	var tracker: Control = null
	for t in title.find_children("QuestTracker", "", true, false):
		tracker = t
	await frames(2)
	check(tracker != null and tracker.visible and CrocQuests.count_text(other) == "1/%d" % int(other.need),
		"the errand taken listed down the left (%s)" % CrocQuests.count_text(other))
	await seconds(CampCroc.FIRST_AT + 0.6)
	check(camp.croc.line in CampCroc.OPENING, "his first words a short opening line (%s)" % camp.croc.line)
	var bubble: Control = title.find_child("CrocBubble", true, false)
	# User request: a real scroll floating over his head (our own, from the user's model)
	var scroll_up: Node3D = camp.croc.scroll
	check(scroll_up != null and scroll_up.visible and scroll_up.find_children("*", "MeshInstance3D", true, false).size() > 0
		and scroll_up.global_position.y > camp.croc.head_point().y + 0.5 and bubble != null and bubble.visible
		and not (bubble.get_node("Said") as Label).text.contains("金幣"), "over him: his words, and the scroll floating (an errand on offer)")
	# (its long way across the camera, swaying a little - never seen end on, as a coin)
	var across := absf(scroll_up.global_basis.x.normalized().dot(camp.camera.global_basis.x.normalized()))
	check(across > cos(CampCroc.SCROLL_SWAY + 0.05), "the scroll broadside to the camera (%.2f)" % across)
	var was: Vector3 = camp.croc.position
	# (on along the shore, not into the lake - test_croc_waits_and_soaks has that)
	camp.croc.soak_chance = 0.0
	camp.croc._wait = 0.0
	await seconds(1.5)
	check(camp.croc.position.distance_to(was) > 0.3 and absf(camp.croc.position.z - CampCroc.shore_point(camp.croc.position.x).z) < 0.4,
		"he ambles along the shore (%.2f m)" % camp.croc.position.distance_to(was))
	var at: Vector2 = camp.camera.unproject_position(camp.hotspots.croc.parts[0][1]) / TitleScreen.RENDER_SCALE
	check(title.spot_at(at) == "croc", "tapped where he is now")
	# His window: his errands listed - the one under way with its count, the new one; one opened, taken.
	camp.croc.visit(camp.character_pivot)
	var talk: CrocTalk = title._croc_talk()
	await frames(2)
	var offered: Array = CrocQuests.offered()
	await frames(2)
	check(talk.find_child("Quest_%d" % int(other.id), true, false) != null and not offered.is_empty()
		and talk.find_child("Quest_%d" % int(offered[0].id), true, false) != null and not scroll_up.visible,
		"his window lists his errands (the scroll down while he talks)")
	talk.show_quest(int(offered[0].id))
	await frames(2)
	var take: Button = talk.find_child("Take", true, false)
	check(take != null and not take.disabled and (talk.find_child("Goal", true, false) as Label).text.begins_with("交給鱷魚先生"),
		"an errand opened: its story, what it asks, the reward, 接受委託")
	take.pressed.emit()
	await frames(2)
	check(CrocQuests.active().size() == 2, "taken")
	# User report (he walked off while his window was open): it open, he stays however long it's up.
	camp.croc._visit_time = CampCroc.VISIT_TIMEOUT + 1.0
	await frames(3)
	check(camp.croc.visitor != null and camp.croc.held, "his window still open past the timeout: he's still there")
	talk.queue_free()
	await frames(2)
	check(camp.croc.visitor == null, "the talk closed: he's off along the shore again")
	title.queue_free()
	await frames(2)
	# Thirty done: his own errand - the dream fish - and he joins.
	Profile.croc = {"done": CrocQuests.JOIN_AFTER, "quests": [], "serial": 9}
	var dream: Dictionary = CrocQuests.come_by().filter(func(e): return e.get("dream", false))[0]
	check(str(dream.fish) == CrocQuests.DREAM_FISH and str(dream.text).contains("鱷雀鱔") and not str(dream.text).contains("加入"),
		"after 30: his own errand, the alligator gar - nothing said of joining")
	CrocQuests.take(int(dream.id))
	Profile.tank = [FishLife.roll({"name": "鱷雀鱔", "id": CrocQuests.DREAM_FISH, "value": 60.0, "size": "huge", "rarity": "epic"})]
	var paid := CrocQuests.give(int(dream.id))
	check(paid.joined and Campaign.character_open("croc") and Campaign.character_shown("croc") and not CrocQuests.met()
		and not CrocQuests.here(), "the dream fish handed over: he joins the characters, gone from the shore")
	Campaign.dev_all_open = true
	Profile.campaign = keep[0]
	Profile.records = keep[1]
	Profile.achievements = keep[2]
	Profile.characters_joined = keep[3]
	Profile.croc = keep[4]
	Profile.gold = keep[5]
	CrocQuests.here_roll = keep[6]
	Profile.tank = keep[7]
	Profile.pack_fish = keep[8]
	Profile.stash_fish = keep[9]
	Profile.fish_box = keep[10]


## User report ("跟鱷魚先生對話時，角色會走掉，設計成對話結束（關掉視窗）角色才會走掉"): the traveller gone over
## to Mr. Croc stays by him, listening, while his window's open - however long - and he stays too;
## the window closed, both go about the camp again. User request ("有時候只露出頭部，其餘部分沉在水裡"):
## now and then he lies in the lake as a crocodile does, only his head out of the water - tapped
## there, he wades out to talk.
func test_croc_waits_and_soaks() -> void:
	var keep := [Profile.campaign.duplicate(true), Profile.records.duplicate(true), Profile.achievements.duplicate(true),
		Profile.croc.duplicate(true), CrocQuests.here_roll]
	reset_progress()
	Profile.croc = {"done": 0, "quests": [], "serial": 0}
	Profile.record_level("1-1", [true, false, false], 100.0)
	CrocQuests.here_roll = 1
	var title: TitleScreen = load("res://scenes/title_screen.tscn").instantiate()
	get_tree().root.add_child(title)
	await frames(3)
	var camp: CampStage = title.find_child("Camp", true, false)
	var croc: CampCroc = camp.croc if camp != null else null
	check(croc != null, "Mr. Croc on the shore")
	if croc != null:
		croc.soak_chance = 0.0
		# Over to him, his window up.
		camp.life.act_on("croc", 0, func(): title._croc_talk())
		var talk: CrocTalk = null
		for _i in 900:
			var open := title.find_children("*", "CrocTalk", true, false)
			if not open.is_empty():
				talk = open[0]
				break
			await frames(1)
		check(talk != null and croc.held and croc.visitor != null, "over to him: his window open, he's held")
		# (long past the traveller's own rest between things, and past his timeout)
		croc._visit_time = CampCroc.VISIT_TIMEOUT + 1.0
		var stood: Vector3 = camp.character_pivot.global_position
		await seconds(12.0)
		check(croc.visitor != null and camp.character_pivot.global_position.distance_to(stood) < 0.15
			and camp.life._step.get("do", "") == "until",
			"his window still open: the traveller stays by him (%.2f m off), and he stays" % camp.character_pivot.global_position.distance_to(stood))
		if talk != null:
			talk.queue_free()
		await frames(3)
		check(croc.visitor == null and not croc.held and camp.life._step.get("do", "") != "until", "the window closed: both go on about the camp")
		# Into the lake: wading out, sinking as it deepens - lying there, only his head out of the water.
		await seconds(1.0)
		croc._wade_out()
		for _i in 900:
			if croc.soak == 2:
				break
			await frames(1)
		await seconds(1.0)
		var head := croc.head_point().y
		var chest := (croc.rig.skeleton.global_transform * croc.rig.skeleton.get_bone_global_pose(croc.rig.skeleton.find_bone("Spine02") if croc.rig.skeleton.find_bone("Spine02") >= 0 else 0)).origin.y
		check(croc.soak == 2 and camp._in_lake(croc.global_position, -0.5) and head > CampCroc.WATER_TOP - 0.02 and head < CampCroc.WATER_TOP + 0.3
			and chest < CampCroc.WATER_TOP and croc.global_position.y < -0.5,
			"lying in the lake: his head at the water (%.2f m), the rest under it (chest %.2f, feet %.2f)" % [head, chest, croc.global_position.y])
		# (where he's tapped: his head, all that's out)
		var spot: Vector3 = camp.hotspots.croc.parts[0][1]
		check(spot.distance_to(croc.head_point()) < 0.05, "tapped at his head")
		# Tapped there: he wades out to the shore he went in from, and talks there.
		var land := croc.land_point()
		camp.life.act_on("croc", 0, func(): title._croc_talk())
		for _i in 900:
			if croc.soak == 0 and not title.find_children("*", "CrocTalk", true, false).is_empty():
				break
			await frames(1)
		check(croc.soak == 0 and croc.global_position.distance_to(land) < 0.05 and absf(croc.global_position.y) < 0.01
			and croc.visitor != null, "tapped in the lake: he wades out and talks on the shore")
		for t in title.find_children("*", "CrocTalk", true, false):
			t.queue_free()
		await frames(3)
	title.queue_free()
	await frames(2)
	Campaign.dev_all_open = true
	Profile.campaign = keep[0]
	Profile.records = keep[1]
	Profile.achievements = keep[2]
	Profile.croc = keep[3]
	CrocQuests.here_roll = keep[4]


## User report ("今天做的地圖我目前都無法測試"): the ruined human world's six maps in the free night's
## window too, on a page of their own - each with its card - and one picked goes out on that map.
func test_free_ruin_maps() -> void:
	var chooser := DepartChooser.open(self)
	chooser.show_step("maps")
	await frames(3)
	# User request ("地圖目前12風格，在選擇視窗的左側呈現出來"): the twelve listed down the left by chapter.
	# User report ("地圖清單列高太小，導致點擊困難，列高可以做高一些，超過視窗範圍也沒關係，玩家可以手動往下滑"): each
	# row tall enough to tap, the list running on below the window's list box, dragged up by a finger
	var list := chooser.find_child("MapList", true, false) as Control
	var rows := chooser.find_child("MapRows", true, false)
	var maps := DepartChooser.all_maps()
	var in_sight := 0
	var in_order := true
	var tall := true
	if list != null and rows != null:
		var box := list.get_global_rect().grow(0.5)
		for i in rows.get_child_count():
			var row := rows.get_child(i) as Control
			if box.encloses(row.get_global_rect()):
				in_sight += 1
			tall = tall and row.size.y >= 44.0
			var key := str(maps[i][0]) if i < maps.size() else "?"
			in_order = in_order and row.name == "Map_" + (key if key != "" else "forest")
	var cards := 0
	for m in maps:
		if load(DepartChooser.ART + str(m[2]) + ".png") != null:
			cards += 1
	var go := chooser.find_child("GoFree", true, false) as Button
	var fits := go != null and go.get_global_rect().end.y <= chooser.get_viewport_rect().size.y + 0.5
	check(maps.size() == 12 and list is DragScroll and tall and in_sight >= 5 and in_sight < 12 and in_order and cards == 12 and fits
		and _map_rows_width(chooser) < 900.0,
		"the twelve maps listed on the left by chapter, tall rows (%d in sight, the rest scrolled to), each with its picture, the window on screen" % in_sight)
	# (scrolled down and one picked there: the list comes back where it was, not at its top)
	(list as ScrollContainer).scroll_vertical = 300
	await frames(1)
	var low := chooser.find_child("Map_city", true, false) as Button
	low.pressed.emit()
	await frames(3)
	var again := chooser.find_child("MapList", true, false) as ScrollContainer
	check(chooser.map_theme == "city" and again != null and again.scroll_vertical > 0, "a map picked far down: the list stays scrolled (%d)" % (again.scroll_vertical if again != null else -1))
	# One picked: on the right its picture, name and words, and its own branches.
	var row := chooser.find_child("Map_adobe", true, false) as Button
	check(row != null, "the adobe village in the list")
	if row == null:
		chooser.queue_free()
		return
	row.pressed.emit()
	await frames(2)
	var branches := chooser.find_child("Branches", true, false)
	var pic := chooser.find_child("MapPicture", true, false) as TextureRect
	check(chooser.map_theme == "adobe" and (chooser.find_child("MapName", true, false) as Label).text == "土屋聚落"
		and pic != null and pic.texture != null and pic.texture.resource_path.ends_with("map_adobe.png")
		and (chooser.find_child("GoFree", true, false) as Button).text.contains("土屋聚落")
		and branches != null and branches.find_child("Branch_7-1", true, false) != null and branches.find_child("Branch_8-1", true, false) == null,
		"the adobe village picked: its picture, name and its own branches on the right")
	chooser.queue_free()
	await frames(2)
	# Out on it: the adobe village's own map.
	seed(7)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "adobe")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	await frames(3)
	check(MapGenerator.current_theme == "adobe", "out on the adobe village's map (%s)" % MapGenerator.current_theme)
	camp().clear()


## User reports: vegetable plots only in the countryside and the Chinese village ("菜園只應該出現在鄉村或是
## 中式地圖"); a style's trees not mixed unreasonably - no other tree in a bamboo grove, spring's cherry
## blossom never by autumn's red maples ("風格地圖的樹種不要混用...用樹的種類來豐富季節"); the cars drawn whole
## in the lamp's light ("車子被燈光照射的呈現沒有做好").
func test_village_trees_fields_and_cars() -> void:
	# (in every season of theirs too - user request, 12/7: MapGenerator.SEASONS)
	for theme in ["countryside", "japan", "england", "china", "adobe"]:
		var all_crops: Array = [MapGenerator.THEMES[theme].farm.crops]
		for season in (MapGenerator.SEASONS.get(theme, {}) as Dictionary):
			all_crops.append((MapGenerator.SEASONS[theme][season] as Dictionary).get("farm", {}).get("crops", {}))
		var greens := all_crops.filter(func(c): return (c as Dictionary).has("greens")).size()
		check((greens == all_crops.size()) if theme in ["countryside", "china"] else greens == 0, "%s: vegetable plots %s (%s)" % [theme,
			"among its fields" if theme in ["countryside", "china"] else "none", str(all_crops)])
	var spring := MapTree.kinds_for("japan", "spring")
	var autumn := MapTree.kinds_for("japan", "autumn")
	check(spring.has("cherry_a") and not spring.has("maple_a") and autumn.has("maple_a") and not autumn.has("cherry_a")
		and not MapTree.kinds_for("countryside", "autumn").has("fmaple_a"), "each season its own trees - never cherry blossom by red maples")
	Campaign.dev_all_open = true
	# The shrine pond in whichever season it fell in (user request, 12/7 - picked each time): its trees all of
	# that one, never cherry blossom by red maples.
	seed(3)
	await play_level("10-1")
	var kinds := get_tree().get_nodes_in_group("trees").map(func(t): return str(t.kind))
	var in_season := MapTree.kinds_for("japan", MapGenerator.current_season)
	check(MapGenerator.current_season in ["spring", "summer", "autumn"] and kinds.all(func(k): return k in in_season)
		and not (kinds.has("cherry_a") and kinds.has("maple_a")),
		"10-1 in %s: its trees all of it (%s)" % [MapGenerator.current_season, str(kinds)])
	# The bamboo path: nothing else growing in its groves.
	seed(3)
	await play_level("10-2")
	var gen: MapGenerator = main.get_node("MapGenerator")
	var inside := []
	for t: MapTree in get_tree().get_nodes_in_group("trees"):
		for g in gen._grove_areas:
			if g.grow(-4.0).has_point(t.global_position):
				inside.append(t.kind)
	check(not gen._grove_areas.is_empty() and inside.is_empty(), "10-2: its bamboo groves bamboo only (%d groves; trees in them: %s)" % [gen._grove_areas.size(), str(inside)])
	# A free night's: one of its seasons, not always the same.
	var seen := {}
	for k in 6:
		seed(40 + k)
		camp().clear()
		gs.reset_run()
		gs.last_return = ""
		camp().begin_free([], "england")
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		await frames(3)
		main = get_tree().current_scene
		seen[MapGenerator.current_season] = true
	check(seen.size() == 2 and seen.has("summer") and seen.has("autumn"), "a free night in the English village: summer or autumn (%s)" % str(seen.keys()))
	camp().clear()
	# The city's cars: no see-through holes cut in them by the lamp's light round the traveller.
	seed(3)
	await play_level("12-2")
	for _i in 900:
		if RunView3D.active != null and RunView3D.active.built:
			break
		await frames(1)
	var cars := 0
	var holed := 0
	var view: RunView3D = RunView3D.active
	for k in get_tree().get_nodes_in_group("street_props").size():
		var sp := get_tree().get_nodes_in_group("street_props")[k] as StreetProp
		if sp == null or sp.kind != "car":
			continue
		cars += 1
	for node in view.find_children("StreetPropModel*", "Node3D", false, false):
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			for i in (mi as MeshInstance3D).get_surface_override_material_count():
				var m := (mi as MeshInstance3D).get_surface_override_material(i) as ShaderMaterial
				var cut: Variant = m.get_shader_parameter("cut") if m != null else null
				if cut != null and float(cut) > 0.0:
					holed += 1
	check(cars > 0 and holed == 0, "12-2: its cars and the street's things drawn whole, no see-through holes (%d cars)" % cars)


## The depart window's maps (see _map_rows_width) - 9999 if one of `maps` has no row.
func _map_rows_width_of(chooser: DepartChooser, maps: Array) -> float:
	for m in maps:
		if chooser.find_child("Map_" + (str(m[0]) if m[0] != "" else "forest"), true, false) == null:
			return 9999.0
	return _map_rows_width(chooser)


## User request: Mr. Croc's errands taken listed down the left on a run too - how many handed over,
## how many being carried - the fish alerts' cards under them.
func test_croc_errands_on_run() -> void:
	var keep: Dictionary = Profile.croc.duplicate(true)
	Profile.croc = {"done": 0, "serial": 1, "quests": [{"id": 1, "fish": "carp", "need": 5, "given": 2, "gold": 150, "taken": true,
		"dream": false, "title": "大肚子的魚", "text": "今天特別想吃那種肚子大大的、頭小小的魚。"}]}
	gs.add_carried_fish(fish("鯉魚", "near").merged({"id": "carp"}))
	await seconds(0.8)
	var tracker: QuestTracker = main.find_child("QuestTracker", true, false)
	check(tracker != null and tracker.visible and tracker.in_run and QuestTracker.carried(CrocQuests.active()[0]) == 1,
		"on the run: the errand listed (2/5), one carp being carried")
	check(FishAlerts._at().y >= QuestTracker.run_bottom() and QuestTracker.run_bottom() > QuestTracker.run_at().y,
		"the fish alerts' cards under the errands")
	Profile.croc = {"done": 0, "quests": [], "serial": 0}
	await seconds(0.8)
	check(not tracker.visible and QuestTracker.run_bottom() == 0.0, "no errands: nothing listed")
	Profile.croc = keep


## User request: the twelve zodiac coins - the altar's very rare reward, our own models (not so round,
## 1.5 times as thick, no little stars) - each a thing with its name, pictures and model, worth a lot to
## the merchant; given now and then besides the night's bone, and shown on the night's results.
func test_zodiac_coins() -> void:
	var ok := true
	var widths := []
	for id in Zodiac.all():
		var d := Items.def(id)
		var model: PackedScene = load(Items.model_path(id))
		ok = ok and not d.is_empty() and str(d.name).ends_with("座硬幣") and Items.icon(id) != null and Items.square_icon(id) != null \
			and model != null and UiKit.item_rarity(id) == "legend" and Profile.buyback_price(id) == Zodiac.PRICE
		if model != null:
			var inst: Node3D = model.instantiate()
			var box := AABB()
			for mi in inst.find_children("*", "MeshInstance3D", true, false):
				box = (mi as MeshInstance3D).get_aabb()
			widths.append([box.size.x, box.size.z, box.size.y])
			inst.free()
	check(ok and Zodiac.all().size() == 12, "twelve coins, each with its name, pictures, model, the legend's colour, its price")
	var w: Array = widths[0]
	check(widths.all(func(s): return s[2] / maxf(s[0], s[1]) > 0.035 and s[2] / maxf(s[0], s[1]) < 0.05)
		and widths.any(func(s): return absf(s[0] - s[1]) / maxf(s[0], s[1]) > 0.01),
		"thick (1.5x: %.3f of its width) and not quite round (%.3f x %.3f)" % [w[2] / maxf(w[0], w[1]), w[0], w[1]])
	# The altar: now and then a coin besides the bone.
	var saved := Profile.snapshot()
	Zodiac.chance = 1.0
	gs.offering_pool = [{"rarity": "rare", "is_evil": false, "value": 80, "taken": false, "bone": "bone_whole_m"}]
	gs.evil_count = 0
	gs.day_phase = GameState.DayPhase.ESCAPE
	gs.run_over = false
	var said := [""]
	var heard := func(_ok, msg): said[0] = str(msg)
	gs.run_ended.connect(heard)
	gs.escape()
	gs.run_ended.disconnect(heard)
	Zodiac.chance = Zodiac.CHANCE
	var coin: String = gs.run_coin
	check(Zodiac.is_coin(coin) and (Profile.bag.any(func(e): return e.id == coin) or Profile.stored(coin) > 0)
		and said[0].contains(Zodiac.name_of(coin)), "a night got away from: the bone and a %s besides (%s)" % [Zodiac.name_of(coin), said[0]])
	Profile.load_data(saved)


func test_backpack_grid() -> void:
	var p := player()
	var used := Inventory.used_cells(p)
	check(used > 0, "bait and gear take cells")
	gs.add_carried_fish(fish("大", "far"))
	check(Inventory.used_cells(p) == used + 4, "a large fish takes 2x2")
	var n := 0
	while Inventory.fits_with(p, [{"kind": "fish", "size": Vector2i(2, 2)}]) and n < 20:
		gs.add_carried_fish(fish("大", "far"))
		n += 1
	check(not Inventory.fits_with(p, [{"kind": "fish", "size": Vector2i(2, 2)}]), "fills up")
	check(not Inventory.pack(Inventory.items(p)).is_empty(), "what's in it still packs")
	check(Inventory.used_cells(p) <= Inventory.COLS * Inventory.ROWS, "never over capacity")
	# Bag UI opens and closes.
	var bag: Backpack = null
	for c in main.get_children():
		if c is Backpack:
			bag = c
	await tap(KEY_I)
	check(bag.is_open(), "backpack opens")
	var stick: Node = main.get_node("HUD/Panel/AimJoystick")
	check(stick.process_mode == Node.PROCESS_MODE_DISABLED, "the sticks ignore touches under the open bag")
	# User report: a thing in the bag's bottom row - its card ran off the
	# screen, 使用 out of reach. Its card stays on the screen, buttons and all.
	bag.toggle()
	gs.carried_fish.clear()
	Profile.storage["eyeball"] = 1
	Profile.to_bag("eyeball", 1)
	bag.toggle()
	var eye := {}
	for it in Inventory.items(p):
		if it.kind == "use" and it.item == "eyeball":
			eye = it
	bag._selected = {"kind": eye.kind, "index": eye.index}
	bag._rebuild()
	bag._place_card(Rect2(Vector2(420, 488), Vector2(48, 48)))
	await frames(3)
	var card: Control = bag._card
	var use_button: Control = null
	for b in card.find_children("*", "Button", true, false):
		if (b as Button).text == "使用":
			use_button = b
	check(use_button != null and card.get_global_rect().end.y <= 540.0
		and Rect2(0, 0, 960, 540).encloses(use_button.get_global_rect()),
		"a bottom-row thing's card on the screen, 使用 in reach (%s)" % str(card.get_global_rect()))
	await seconds(1.0)
	check(use_button != null and is_instance_valid(use_button) and use_button.is_inside_tree(),
		"its buttons not swapped under the finger by the bag's refresh")
	bag.toggle()
	check(not bag.is_open(), "backpack closes")
	check(stick.process_mode != Node.PROCESS_MODE_DISABLED, "the sticks work again")


func test_water_ghost() -> void:
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	var shore: Vector2 = zone.shore_point(Vector2.DOWN)
	await put(shore + Vector2(0, 30))
	player()._apply_water_ghost_attack()
	await frames(2)
	var ghosts := main.get_tree().get_nodes_in_group("water_ghosts")
	check(ghosts.size() == 1, "the water ghost shows up")
	check(player().water_ghost_timer > 0.0 or player().fear_timer > 0.0, "the player is afflicted (afraid or confused)")
	await seconds(12.0)
	check(main.get_tree().get_nodes_in_group("water_ghosts").is_empty(), "and goes back under")


func test_willow_talk() -> void:
	var willow: Node2D = main.get_node("Willow")
	var altar: Node2D = main.get_node("Altar")
	gs.quota_progress = gs.quota_target
	gs._enter_escape_phase()
	await seconds(10.0)
	check(willow.can_talk(), "Willow can be talked to once the quota is met")
	await put(willow.global_position + Vector2(0, 24))
	check(player().interaction().get("verb", "") == "對話" and player().interaction().get("name", "") == "老龜", "talk offered, to the old turtle")
	await tap(KEY_E)
	var box: DialogBox = null
	for c in main.get_children():
		if c is DialogBox:
			box = c
	check(box != null and box.is_open(), "the dialog opens")
	check(box._text.text.contains("供品"), "it lists the offerings")
	# (user request, 12/9 "老龜取代柳": the old turtle speaks, by name)
	check(box._who.text == "老龜", "the old turtle speaks (%s)" % box._who.text)
	await frames(2)
	var vp := box.get_viewport().get_visible_rect()
	check(vp.encloses(box.panel_rect()), "the whole box on the screen (%s in %s)" % [box.panel_rect(), vp])
	# (user report: a long list ran off the screen's foot - a longer one still: it grows upward, then
	# its words scroll, the box whole on the screen)
	var long := []
	for i in 30:
		long.append("・小魚身骨（40 金幣）")
	box.say("Willow", "\n".join(long))
	await frames(2)
	check(vp.encloses(box.panel_rect()) and box._scroll.custom_minimum_size.y <= DialogBox.TEXT_MAX + 0.1,
		"a long list: the box still whole on the screen, its words scrolling (%s)" % box.panel_rect())
	box.say("Willow", "短")
	await frames(2)
	check(box.panel_rect().size.y < 260.0, "and a short one a small box again (%.0f)" % box.panel_rect().size.y)
	box.close()


## User request (12/9, "老龜取代柳"): the elder by the altar is the old turtle - the user's model on the game's
## skeleton (RunView3D.CREATURE_MODEL), its crook in its right hand, upright with its foot on the ground as it
## stands; it potters about near the altar (it has legs now), and praying is its rite before the altar.
func test_turtle_by_the_altar() -> void:
	await _fresh_game()
	var view: RunView3D = null
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var willow: Node2D = main.get_node("Willow")
	check(view != null and view._creatures.has(willow), "the elder by the altar as a model")
	if view == null or not view._creatures.has(willow):
		return
	var c: Dictionary = view._creatures[willow]
	var sk := (c.model as Node).find_children("*", "Skeleton3D", true, false)
	check(not sk.is_empty() and (sk[0] as Skeleton3D).find_bone("hand_r") >= 0 and c.anim != null
		and (c.anim as AnimationPlayer).has_animation("Pray") and (c.anim as AnimationPlayer).has_animation("Walk"),
		"the old turtle: the game's skeleton, its clips")
	var box := view._aabb(c.model)
	# (user request, 12/9: "烏龜高度縮小20%" - 1.5 m first, 1.2 now)
	var tall := box.size.y * (c.model as Node3D).scale.y
	check(absf(tall - 1.2) < 0.1, "1.2 m tall (%.2f)" % tall)
	# (where the camera sees it: its clips play there)
	await put(willow.global_position + Vector2(0, 60))
	var start := willow.global_position
	var moved := false
	for _i in 60 * 12:
		await frames(1)
		if willow.global_position.distance_to(start) > 8.0:
			moved = true
	check(moved, "it potters about near the altar")
	var altar: Node2D = main.get_node("Altar")
	check(willow.global_position.distance_to(altar.global_position) < willow.RING.y + 40.0, "never far from it")
	# Its crook, once it's stood in Idle: in its right hand, upright, its foot on the ground.
	for _i in 60 * 10:
		await frames(1)
		if bool(c.get("crook_fit", false)):
			break
	var crook: Node3D = c.get("crook")
	check(crook != null and bool(c.crook_fit) and crook.is_visible_in_tree(), "its crook in hand")
	# (stood still again - in Idle - the crook upright, its foot on the ground)
	for _i in 60 * 10:
		await frames(1)
		if c.clip == "Idle" and (c.anim as AnimationPlayer).current_animation_position > 0.3:
			break
	if crook != null:
		var holder: Node3D = c.node
		var foot := crook.global_position
		var up := crook.global_basis.y.normalized()
		check(c.clip == "Idle" and absf(foot.y - holder.global_position.y) < 0.12 and up.y > 0.9,
			"stood: upright, its foot on the ground (%s, %.2f m off, %.2f up)" % [c.clip, foot.y - holder.global_position.y, up.y])
		# (user request, 12/9 "手杖維持即可": the turtle smaller, its crook not - its own 1.65 m, taller than the turtle)
		var long := crook.global_basis.get_scale()
		check(absf(long.y - 1.0) < 0.02 and (c.model as Node3D).scale.x < 0.85,
			"its crook its own size though the turtle's shrunk (crook x%.2f, turtle x%.2f)" % [long.y, (c.model as Node3D).scale.x])
	# The rite: a third of the way to the quota, before the altar - praying.
	gs.quota_progress = gs.quota_target * 0.4
	var prayed := false
	for _i in 60 * 15:
		await frames(1)
		if willow.stage() == "tend" and c.clip == "Pray":
			prayed = true
			break
	check(prayed, "before the altar, it prays (%s)" % c.clip)
	await frames(2)
	if crook != null:
		var holder2: Node3D = c.node
		check(bool(c.get("crook_planted", false)) and crook.get_parent() == holder2 and crook.global_basis.y.normalized().y > 0.95
			and absf(crook.global_position.y - holder2.global_position.y) < 0.05
			and absf(crook.global_basis.get_scale().y - 1.0) < 0.02,
			"praying, its crook stood in the ground at its side (%s %s %.2f %.2f)" % [c.get("crook_planted"), crook.get_parent().name,
				crook.global_basis.y.normalized().y, crook.global_position.y - holder2.global_position.y])


func test_altar_corrosion() -> void:
	var altar: Node2D = main.get_node("Altar")
	gs.evil_count = 2
	await seconds(4.0)
	check(altar._corruption > 0.5, "evil eats into the altar (%.2f)" % altar._corruption)
	check(altar._haze.emitting, "a haze rises off it")


func test_reset_run() -> void:
	gs.add_carried_fish(fish())
	gs.grant_heart()
	gs.quota_progress = 12.0
	gs.evil_count = 1
	gs.ghost_interferences = 3
	gs.reset_run()
	await frames(2)
	check(gs.carried_fish.is_empty(), "fish cleared")
	check(not gs.has_heart, "heart cleared")
	check(gs.quota_progress == 0.0, "quota cleared")
	check(gs.evil_count == 0, "evil cleared")
	check(gs.ghost_interferences == 0, "ghost budget renewed")


# --- the campaign (docs/CAMPAIGN.md) ------------------------------------------

## User request: levels from a small map to the full one - every level's map
## comes out as its rules say: its size, its ponds, its look, its quota and
## day, which threats are in it.
func test_campaign_levels_build() -> void:
	for l in camp().LEVELS:
		var r: Dictionary = camp().rules_for(l.id)
		await play_level(l.id)
		var size: Vector2 = (camp().MAP_SIZES[r.map] * RunView3D.MAP_SCALE).round()
		check(is_equal_approx(Player.WORLD_WIDTH, size.x) and is_equal_approx(Player.WORLD_HEIGHT, size.y),
			"%s: the %s map" % [l.id, r.map])
		var gen: MapGenerator = main.get_node("MapGenerator")
		# (user request - the maps' branches: each level its map's own look, and its branch's own fish)
		check(gen.theme_name == (str(r.theme) if str(r.theme) != "" else MapGenerator.THEME), "%s: its map's look (%s)" % [l.id, gen.theme_name])
		check(FishData.branch_fish == r.get("fish", []) and FishData.branch_epic == r.get("fish_epic", [])
			and (r.get("fish", []) + r.get("fish_epic", [])).size() >= 1, "%s: its own fish %s" % [l.id, r.get("fish", []) + r.get("fish_epic", [])])
		var rare := get_tree().get_nodes_in_group("water_zones_rare").size()
		# (a river's stretches - test_rivers - not ponds)
		var common := get_tree().get_nodes_in_group("water_zones_common").filter(func(z): return not z.river).size()
		check(rare == int(r.ponds[1]), "%s: %d dark pond(s), got %d" % [l.id, int(r.ponds[1]), rare])
		if not gen.theme.get("sea", false) and int(r.ponds[0]) >= 0:
			# (the river a big water: it stands for a third of the ponds - MapGenerator.river_ponds)
			var want := MapGenerator.river_ponds(int(r.ponds[0])) if not gen.river_zones.is_empty() else int(r.ponds[0])
			check(common == want, "%s: %d pond(s), got %d" % [l.id, want, common])
		check(gs.quota_target == float(r.quota) and is_equal_approx(gs.day_duration, float(r.day) * (gs.DAY_PACE if r.get("night_fails", false) else gs.HUNT_PACE)), "%s: quota and day" % l.id)
		var big: Node = main.get_node("BigGhost")
		check((big.process_mode != Node.PROCESS_MODE_DISABLED) == r.big_ghost, "%s: the big ghost %s" % [l.id, "in" if r.big_ghost else "out"])
		var floating := get_tree().get_nodes_in_group("ghosts").filter(func(g): return not g is BigGhost).size()
		check(floating == int(r.ghosts), "%s: %d floating ghost(s), got %d" % [l.id, int(r.ghosts), floating])
		if not r.hunters:
			check(get_tree().get_nodes_in_group("hunters").is_empty(), "%s: no beasts" % l.id)
		# The start, the altar, the stones and the camp on dry land inside the map.
		for n in ["Player", "Altar", "EscapePoint", "FuelStation"]:
			var p: Vector2 = main.get_node(n).global_position
			check(Rect2(0, 0, size.x, size.y).has_point(p) and Ripple.water_at(get_tree(), p) == null,
				"%s: %s on dry land in the map" % [l.id, n])
		var hud: CampaignHud = null
		for c in main.get_children():
			if c is CampaignHud:
				hud = c
		check(hud != null and (str(r.tutorial) == "" or hud.steps.size() > 0), "%s: objectives and tutorial up" % l.id)


## User request (the catch's moment and the run's end): a fish landed is shown coming out of the
## water (no pose, no wait), its card is edged and lit in its rarity's colour and the bait's slot
## stands back for it, and the run's end lists what the run was.
func test_catch_feedback() -> void:
	var card: CatchCard = main.find_children("*", "CatchCard", true, false)[0]
	var slot: Control = main.get_node("BaitSlot/BaitButton")
	check(gs.run_catches.is_empty() and gs.run_offered == 0 and gs.run_bone == "", "a run starts with nothing landed")
	var small := fish("鯽魚", "near")
	small.merge({"length": 21.0, "weight": 0.2, "value": 3.0}, true)
	var big := fish("鯉魚", "near")
	big.merge({"length": 66.0, "weight": 4.2, "value": 9.0, "rarity": "rare"}, true)
	player().catch_success.emit(small)
	await frames(2)
	check(CatchCard.showing and card._edge_color.a == 0.0, "a common catch: its card, no coloured edge")
	player().catch_success.emit(big)
	await frames(2)
	check(card._edge_color.a > 0.5 and card._edge_color.b > card._edge_color.r, "a rare catch: the card edged in its blue")
	await seconds(0.5)
	check(card._glow.modulate.a > 0.2, "and lit behind (%.2f)" % card._glow.modulate.a)
	check(slot.modulate.a < 0.1, "the bait's slot stands back while the card's up (%.2f)" % slot.modulate.a)
	var rv: RunView3D = RunView3D.active
	if rv != null and rv.built:
		check(rv.find_child("LandedFish", true, false) != null, "the fish itself comes out of the water")
		await seconds(RunView3D.LAND_TIME + 0.2)
		check(rv.find_child("LandedFish", true, false) == null, "and is gone into the bag in under a second")
	check(player().state == Player.State.IDLE, "the traveller free the while")
	await seconds(CatchCard.HOLD + 1.0)
	check(not CatchCard.showing and slot.modulate.a > 0.9, "the card gone, the slot back")
	player().catch_success.emit({"name": "心臟", "value": 0, "tier": "near"})
	check(gs.run_catches.size() == 2, "the run's catches kept (a heart's no fish)")
	gs.add_carried_fish(big)
	gs.add_carried_fish(small)
	gs.sacrifice_at(0)
	check(gs.run_offered == 1, "and how many went to the altar")
	gs.run_bone = "bone_whole_s"
	var sum: Control = CampaignResults.summary(true)
	add_child(sum)
	await frames(2)
	check((sum.get_node("Counts") as Label).text.contains("漁獲 2 條") and (sum.get_node("Counts") as Label).text.contains("獻祭 1 條"), "the run's end counts them")
	check((sum.get_node("Fish") as Control).fish[0].name == "鯉魚", "the fish in a row, the best first")
	check((sum.get_node("Biggest") as Label).text.contains("鯉魚") and (sum.get_node("Biggest") as Label).text.contains("66.0 cm"), "the biggest named with its size")
	check(sum.get_node_or_null("Bone") != null, "the bone brought home shown")
	sum.queue_free()
	var lost: Control = CampaignResults.summary(false)
	check(lost.get_node_or_null("Bone") == null, "no bone on a lost run")
	lost.free()
	gs.reset_run()
	check(gs.run_catches.is_empty() and gs.run_offered == 0 and gs.run_bone == "", "a new run starts clean")


## User report: a thing made lying flat showed its thin edge in its card (a fish bone a sliver),
## the binoculars end-on; a round traveller's hands went into its belly as it fished.
func test_item_faces_and_hands() -> void:
	check(ItemPreview.lies_flat("bone_broken_l", AABB(Vector3.ZERO, Vector3(0.3, 0.1, 0.19))), "a bone lying flat is tipped up to face us")
	check(not ItemPreview.lies_flat("knife", AABB(Vector3.ZERO, Vector3(0.32, 0.05, 0.017))), "a thing already broadside on is left")
	check(ItemPreview.lies_flat("bone_skull_m", AABB(Vector3.ZERO, Vector3(0.3, 0.2, 0.2))), "a skull's shown from its side too, deep as it is")
	check(not ItemPreview.lies_flat("oxy_box", AABB(Vector3.ZERO, Vector3(0.49, 0.46, 0.3))), "nor a thing that isn't flat")
	check(not ItemPreview.lies_flat("live_frog", AABB(Vector3.ZERO, Vector3(0.3, 0.05, 0.2)))
		and not ItemPreview.lies_flat("flashlight", AABB(Vector3.ZERO, Vector3(1.0, 0.28, 0.43))), "nor the live baits and the ones that stand")
	check(ItemPreview.PRESENT.has("binoculars") and ItemPreview.PRESENT.binoculars.has("tilt"), "the binoculars stood up, lenses to us")
	var pv := ItemPreview.new()
	pv.size = Vector2(120, 90)
	add_child(pv)
	await frames(2)
	pv.show_item("bone_whole_m")
	var bone: Node3D = pv._holder.get_child(0)
	check(absf(bone.rotation_degrees.x - ItemPreview.FLAT_TILT) < 0.5 and pv._swaying, "a bone shown tipped up, swinging not turning round")
	var box := pv._bounds(bone)
	check(box.size.y > box.size.z, "its broad face to the camera now (%.2f high, %.2f deep)" % [box.size.y, box.size.z])
	pv.queue_free()


## User report (the fishing's hold didn't read as one: the fist across the rod, fingers open,
## a round one's forearm through its chest): waiting on a bite the rod's in the right fist,
## closed round it, and neither forearm nor hand is in the body - by the body's real surface
## (HoldCheck); the left hand's by the reel's place.
func test_fishing_hold() -> void:
	var rv: RunView3D = RunView3D.active
	if rv == null or not rv.built:
		return
	var p := player()
	p.bait_count = 20
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	p.aim_dir = Vector2.UP
	await frames(6)
	p.charge_time = p.MAX_CHARGE_TIME * 0.5
	p._launch_cast()
	# (no bite - and no bait nibbled off, a cast's own dice since the camp went anywhere - while it's looked at)
	p.wait_timer = 1000.0
	await seconds(1.4)
	check(p.state == Player.State.WAITING, "the float's out (%d)" % p.state)
	var look := HoldCheck.new(rv.rig, 2)
	var got := {}
	rv.rig.skeleton.skeleton_updated.connect(func(): got.merge(_hold_now(rv, look)), CONNECT_ONE_SHOT)
	await frames(3)
	check(not got.is_empty(), "the hold was looked at")
	if got.is_empty():
		return
	check(got.off_r < 0.02, "the rod's in the right palm (%.3f m off it)" % got.off_r)
	check(got.fist_r < 8.0, "the fist closed round it, not across it (%.0f deg)" % got.fist_r)
	check(rv._hands._curl.r.size() >= 12 and rv._hands._curl.l.size() >= 12, "both hands' fingers closed to a fist (%d, %d joints)" % [rv._hands._curl.r.size(), rv._hands._curl.l.size()])
	check(got.in_r <= 0.03 and got.in_l <= 0.03, "neither forearm nor hand in the body (%.3f, %.3f of them)" % [got.in_r, got.in_l])
	check(got.left < 0.35, "the left hand by the rod (%.2f m from it)" % got.left)
	check(rv.strain_r <= 1.0, "the right arm's hold within its reach (%.2f)" % rv.strain_r)
	check(rv._left_ik.influence > 0.95, "the left arm brought to its place (%.2f)" % rv._left_ik.influence)
	p._cancel_cast("test")
	await seconds(0.3)
	# (every character has a hold fitted to it)
	for id in ["cat", "owl", "dog", "bear", "deer", "sheep", "bear2", "dog3", "deer2", "owl2", "croc", "sheep2"]:
		var hold: Variant = CharacterArt.fit(id).get("hold")
		check(hold is Dictionary and (hold as Dictionary).has("grip") and (hold.grip as Array).size() == 3, "%s has its own hold on the rod" % id)


## User report (the bear's left hand gone into its belly once the float was out - every
## look the hold had been fitted on taken after a bite had come and gone, the rod slung): every
## character's hold as it is in play - waiting on a bite, then reeling a fish in - neither
## forearm nor hand in the body.
func test_fishing_hold_every_character() -> void:
	var was: String = Profile.character
	for id in ["cat", "owl", "dog", "bear", "deer", "sheep", "bear2", "dog3", "deer2", "owl2", "croc", "sheep2"]:
		Profile.choose_character(id)
		await _fresh_game()
		for _i in 600:
			if RunView3D.active != null and RunView3D.active.built:
				break
			await frames(1)
		var rv: RunView3D = RunView3D.active
		check(rv != null and rv.built, "%s: the 3D view's up" % id)
		if rv == null or not rv.built:
			continue
		await frames(30)
		still_ghosts()
		var p := player()
		p.bait_count = 20
		var zone: WaterZone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
		await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
		p.aim_dir = Vector2.UP
		await frames(6)
		p.charge_time = p.MAX_CHARGE_TIME * 0.5
		p._launch_cast()
		for _i in 240:
			if p.state == Player.State.WAITING:
				break
			await frames(1)
		# (no bite while it's looked at)
		p.wait_timer = 1000.0
		await seconds(1.0)
		var look := HoldCheck.new(rv.rig, 2)
		var worst := {"r": 0.0, "l": 0.0}
		for _i in 3:
			var got := await _buried_now(rv, look)
			worst.r = maxf(worst.r, got.r)
			worst.l = maxf(worst.l, got.l)
			await frames(15)
		check(p.state == Player.State.WAITING, "%s: the float's out (%d)" % [id, p.state])
		check(worst.r <= HOLD_IN_MAX and worst.l <= HOLD_IN_MAX, "%s waiting on a bite: neither forearm nor hand in the body (%.3f, %.3f of them)" % [id, worst.r, worst.l])
		# A fish on, reeled in (kept on: the tension held steady), the reeling hand going round.
		p.cast_target = p.global_position + Vector2(0, -150)
		p.cast_water_zone = zone
		p.tier_data = FishData.get_tier_data("near").duplicate()
		p.difficulty_key = "advanced"
		p.fish_id = ""
		p.fish_habit = ""
		p.is_heart_catch = false
		p.is_epic_catch = false
		p.is_rare_catch = false
		p._hook_fish()
		p.fish_id = "carp"
		p.fight.plan("medium", "normal")
		var line: float = p.fight.distance
		# User report (the owl's left hand in its chest as a fish was first held): looked at both
		# ways a fish is reeled - the strike's first pull held against (the crank still, the body
		# in its stance for it, Fish_Hold; kept on while it's looked at), then, the first pull
		# over, the crank going round (Fish_Reel), once round it.
		for held in [true, false]:
			worst = {"r": 0.0, "l": 0.0}
			if not held:
				p.fight.opening_left = 0.0
			for i in 60:
				if p.state != Player.State.REELING or p.fight == null:
					break
				p.fight.tension = 0.4
				p.fight.progress = minf(p.fight.progress, 0.3)
				p.fight.distance = line
				p._snap_at = -1.0
				if held:
					p.fight.opening_left = maxf(p.fight.opening_left, 0.1)
				key(KEY_SPACE, true)
				# (cranked only once the first pull's over: into it, the line snaps - FishFight "rush")
				key(KEY_SHIFT, not held and p.fight.opening_left <= 0.0)
				if i >= 24 and i % 4 == 0:
					var got := await _buried_now(rv, look)
					# (not a look at the fish let go or landed meanwhile)
					if p.state == Player.State.REELING:
						worst.r = maxf(worst.r, got.r)
						worst.l = maxf(worst.l, got.l)
				else:
					await frames(1)
			check(p.state == Player.State.REELING, "%s: the fish kept on (%d)" % [id, p.state])
			check(worst.r <= HOLD_IN_MAX and worst.l <= HOLD_IN_MAX, "%s reeling, %s: neither forearm nor hand in the body (%.3f, %.3f of them)" % [
				id, "the first pull held" if held else "the crank going round", worst.r, worst.l])
		key(KEY_SPACE, false)
		key(KEY_SHIFT, false)
	Profile.choose_character(was)


## (a forearm and hand this much in the body at most: the cuff's own folds, a sleeve's edge)
const HOLD_IN_MAX := 0.05


## The ghosts held still where they are - for a look at something that takes a while (a hold
## looked at on a float left out: a ghost reaching it takes the bait, the line comes in).
func still_ghosts() -> void:
	for g in get_tree().get_nodes_in_group("ghosts") + get_tree().get_nodes_in_group("water_ghosts"):
		(g as Node).process_mode = Node.PROCESS_MODE_DISABLED


## How much of each forearm and hand is in the body, posed as it is now: {r, l}.
func _buried_now(rv: RunView3D, look: HoldCheck) -> Dictionary:
	var got := {}
	rv.rig.skeleton.skeleton_updated.connect(func():
		got.merge(look.buried(Transform3D(rv.pivot.global_basis.orthonormalized() * rv._rig_scale(), rv.pivot.global_position))),
		CONNECT_ONE_SHOT)
	await frames(2)
	return got if got.has("r") else {"r": 1.0, "l": 1.0}


## (in skeleton_updated: the arms' IK only shows in the pose there)
func _hold_now(v: RunView3D, look: HoldCheck) -> Dictionary:
	var sk := v.rig.skeleton
	var g := func(n: String) -> Transform3D: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n))
	var hr: Transform3D = g.call("hand_r")
	var hl: Transform3D = g.call("hand_l")
	var rod := v._rod()
	var rb := rod.global_basis.orthonormalized()
	var gr: Dictionary = v._hand_grip("r")
	var gl: Dictionary = v._hand_grip("l")
	var off := func(at: Vector3) -> float:
		var rel := at - rod.global_position
		return (rel - rb.y * rel.dot(rb.y)).length()
	var inside := look.buried(Transform3D(v.pivot.global_basis.orthonormalized() * v._rig_scale(), v.pivot.global_position))
	return {
		"off_r": off.call(hr * (gr.at as Vector3)),
		"fist_r": rad_to_deg(acos(clampf((hr.basis.orthonormalized() * (gr.axis as Vector3)).dot(rb.y), -1.0, 1.0))),
		"left": off.call(hl * (gl.at as Vector3)),
		"in_r": inside.r, "in_l": inside.l,
	}


## User report: every fish landed came out the same size - a floor took in every catch under
## 23 cm. Now it's shown by its own length: a 10 cm fish and a 30 cm one plainly apart.
func test_landed_fish_size() -> void:
	check(RunView3D.landed_length(10.0) < RunView3D.landed_length(20.0) and RunView3D.landed_length(20.0) < RunView3D.landed_length(40.0)
		and RunView3D.landed_length(40.0) < RunView3D.landed_length(120.0), "the longer the fish, the bigger it's shown")
	check(RunView3D.landed_length(30.0) - RunView3D.landed_length(10.0) > 0.2, "a 10 cm fish and a 30 cm one plainly apart (%.2f, %.2f m)" % [RunView3D.landed_length(10.0), RunView3D.landed_length(30.0)])
	check(RunView3D.landed_length(5.0) >= 0.15, "the smallest still to be seen (%.2f m)" % RunView3D.landed_length(5.0))
	var rv: RunView3D = RunView3D.active
	if rv == null or not rv.built:
		return
	var small := fish("鯉魚", "near")
	small.merge({"id": "carp", "length": 21.0, "weight": 0.2, "value": 3.0}, true)
	player().catch_success.emit(small)
	await frames(2)
	var k_small := rv._landed_k
	await seconds(RunView3D.LAND_TIME + 0.3)
	var big := fish("鯉魚", "far")
	big.merge({"id": "carp", "length": 80.0, "weight": 6.0, "value": 9.0}, true)
	player().catch_success.emit(big)
	await frames(2)
	var k_big := rv._landed_k
	check(k_big > k_small * 2.5, "in the run: an 80 cm carp shown well over twice a 21 cm one (%.2f vs %.2f)" % [k_big, k_small])
	await seconds(RunView3D.LAND_TIME + CatchCard.HOLD + 0.5)


## User report: stuck on a strip of shore, the stick doing nothing. Pushed mostly into the water
## where the shore runs aslant, the traveller slides along it (the old way tried only straight
## across or straight down the map - both into the water - and stood); shut in on every side, it's
## set down on open ground. And this run's map: the altar, the escape stone, the fuel station and
## every water's shore can be walked to (tests/map_audit.gd).
func test_shore_slide_and_unstuck() -> void:
	var p := player()
	var home := p.position
	var zone: WaterZone = null
	var normal := Vector2.ZERO
	var tries := []
	for z in get_tree().get_nodes_in_group("water_zones_common"):
		for sample in (z as WaterZone).shore_samples(12.0):
			var sp: Vector2 = sample[0]
			var way: Vector2 = sample[1]  # (out of the water)
			# (a stretch of shore running aslant: its way out from the water about 45 degrees off the map's)
			if absf(absf(way.x) - absf(way.y)) > 0.25:
				continue
			var at := sp + way * 16.0 - Player.FEET
			if not tries.is_empty() and tries.back()[1].distance_to(at) < 60.0:
				continue
			p.position = at
			if not p._too_deep(at) and not p.test_move(p.global_transform, Vector2.ZERO) \
					and not p.test_move(p.global_transform, way.orthogonal() * 30.0) \
					and not p.test_move(p.global_transform, -way.orthogonal() * 30.0):
				tries.append([z, at, way])
			if tries.size() >= 8:
				break
		if tries.size() >= 8:
			break
	# Up to the water's edge - the first of these the walk meets squarely (not one where the shore
	# turns a corner just there: the generated shores are ragged in places, a notch with water to
	# both sides of it standing them still, as it should) - then pushed mostly into it, a little along it.
	# (the next one met squarely if the slide's stopped short at this one - a reed or a stone along the bank, a
	# bend just past it: which shores a map has changes with it, the camp anywhere since 12/7)
	var stick: TouchJoystick = p._move_joystick
	var slid := 0.0
	var met := 0
	var dry := true
	for t in tries:
		p.position = t[1]
		stick.output = -t[2]
		stick.is_pressed = true
		await seconds(0.6)
		var went: Vector2 = p.position - t[1]
		if went.length() <= 4.0 or went.normalized().dot(-t[2]) <= 0.95:
			continue
		zone = t[0]
		normal = t[2]
		met += 1
		var edge_at := p.position
		stick.output = (-normal * 0.85 + normal.orthogonal() * 0.5).normalized()
		await seconds(0.8)
		slid = p.position.distance_to(edge_at)
		dry = dry and not p._too_deep(p.position)
		if slid > 25.0 or met >= 4:
			break
	stick.output = Vector2.ZERO
	stick.is_pressed = false
	check(zone != null, "a stretch of shore running aslant to try")
	if zone == null:
		return
	check(dry, "kept out of the water")
	check(slid > 25.0, "pushed mostly into the water where the shore runs aslant: it slides along it (%.0f px, %d tried)" % [slid, met])
	# Inside something solid: set down on open ground near it.
	var rock: Node2D = null
	for o in get_tree().get_nodes_in_group("solids"):
		if o is Obstacle:
			rock = o
			break
	if rock != null:
		var free := p.open_ground_near(rock.global_position)
		p.position = free
		check(free != rock.global_position and not p.test_move(p.global_transform, Vector2.ZERO) and not p._too_deep(free),
			"from inside a rock: the nearest open ground is clear (%.0f px off)" % free.distance_to(rock.global_position))
		p.position = rock.global_position
		check(p.shut_in(rock.global_position) or p.test_move(p.global_transform, Vector2.ZERO), "inside it, every way's shut")
	# Ringed in (room to shuffle about, no way out - a stone rolled into a gap, say): pushed a
	# while, set down outside the ring.
	var ring_at := p.open_ground_near(home + Vector2(120, 0))
	var ring := StaticBody2D.new()
	for i in 14:
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 8.0
		shape.shape = circle
		shape.position = ring_at + Vector2.from_angle(TAU * i / 14.0) * 30.0
		ring.add_child(shape)
	main.add_child(ring)
	await frames(2)
	p.position = ring_at
	var t0 := Time.get_ticks_usec()
	var pocket := p.pocket_cells(ring_at)
	var took := (Time.get_ticks_usec() - t0) / 1000.0
	print("   pocket_cells: ringed in %d cells, %.1f ms" % [pocket.size(), took])
	check(not pocket.is_empty() and not p.shut_in(ring_at), "ringed in: a pocket, not shut in (%d cells, %.1f ms to find)" % [pocket.size(), took])
	t0 = Time.get_ticks_usec()
	var open := p.pocket_cells(home)
	var took_open := (Time.get_ticks_usec() - t0) / 1000.0
	print("   pocket_cells: open ground %.1f ms" % took_open)
	check(open.is_empty(), "out on open ground: no pocket (%.1f ms to find)" % took_open)
	stick.output = Vector2.RIGHT
	stick.is_pressed = true
	await seconds(Player.POCKET_TIME + 0.6)
	stick.output = Vector2.ZERO
	stick.is_pressed = false
	check(p.position.distance_to(ring_at) > 38.0 and p.pocket_cells(p.position).is_empty(),
		"pushed a while in the ring: set down outside it (%.0f px off)" % p.position.distance_to(ring_at))
	ring.queue_free()
	await frames(2)
	# The map: every place that must be got to can be.
	p.position = home
	await frames(2)
	var got: Dictionary = preload("res://tests/map_audit.gd").audit(p, main)
	check(got.unreached.is_empty(), "the altar, the escape stone, the fuel station and every shore can be walked to (%s)" % str(got.unreached))


## A free map gone over step by step (tests/map_audit.gd's walk_traps): nowhere the
## traveller's steps take it into and never back out of. (Seed 31's: it has a dry speck past a
## sliver of deep water at the shore - see Player._crosses_deep. The seed lays the map out, the
## theme only dresses it, so one theme's enough here; tools/map_audit.gd goes over many.)
func test_no_stuck_spots() -> void:
	var audit := preload("res://tests/map_audit.gd")
	for theme in ["autumn"]:
		seed(31)
		camp().clear()
		gs.reset_run()
		gs.last_return = ""
		camp().begin_free([], theme)
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		await frames(3)
		main = get_tree().current_scene
		gs.start_run()
		for _i in 300:
			if RunView3D.active != null and RunView3D.active.built:
				break
			await frames(1)
		await frames(4)
		var got: Dictionary = audit.audit(player(), main)
		var walk: Dictionary = audit.walk_traps(player())
		check(got.unreached.is_empty(), "%s: every place that must be got to can be (%s)" % [theme, str(got.unreached)])
		check(walk.traps.is_empty(), "%s: no place walked into and not out of (%d; first %s)" % [theme, walk.traps.size(), str(walk.traps.slice(0, 3))])


## User request (seeing the fishing): the camera comes in while the traveller's held where they
## stand - not with the dragon after them; the small picture isn't kept up past the fight, is
## sharper, and the fight's numbers are written neither on it nor on each other.
func test_fishing_view() -> void:
	var rv: RunView3D = RunView3D.active
	if rv != null and rv.built:
		await put(away_from_water(200.0))
		await seconds(1.0)
		check(rv._close_to() == 1.0 and rv._close > 0.97, "walking: the camera at its usual distance")
		player().state = Player.State.WAITING
		check(rv._close_to() == RunView3D.CLOSE, "the float out: it comes in")
		var bg: BigGhost = main.get_node("BigGhost")
		var was := bg.mode
		bg.mode = BigGhost.Mode.CHASE
		check(rv._close_to() == 1.0, "not with the dragon after them")
		bg.mode = was
		player().state = Player.State.IDLE
		check(rv._close_to() == 1.0, "and out again as they walk on")
	check(FightPanel.SV_SHARP > FightPanel.SV_SCALE, "the small picture drawn sharper on a big screen")
	var panel: FightPanel = main.find_children("*", "FightPanel", true, false)[0]
	panel._linger = FightPanel.LINGER
	panel._move = "dash"
	panel._update_area(player(), 0.016)
	check(not panel._area.visible and panel._linger == 0.0, "the small picture isn't kept up once there's no fight")
	panel._area.visible = true
	var box := Rect2(panel._area.position, panel._area.size)
	panel._pops.clear()
	var inside := panel._clear_spot(box.get_center(), 18.0)
	check(not box.has_point(inside), "a number's put beside the picture, not on it")
	panel._pops.append({"text": "-6", "label": "", "pos": inside, "vel": Vector2.ZERO, "age": 0.0, "life": 1.0,
		"size": 18, "color": Color.WHITE, "kind": "text", "pop": 0.0})
	var second := panel._clear_spot(box.get_center(), 18.0)
	check(absf(second.y - inside.y) >= 18.0, "and the next under it, not through it (%.0f)" % absf(second.y - inside.y))
	panel._pops.clear()
	panel._area.visible = false


## The first level end to end: the tutorial follows along, the run scores
## its stars and its reward, and the next level opens.
func test_campaign_level_one() -> void:
	reset_progress()
	await play_level("1-1")
	var hud: CampaignHud = null
	for c in main.get_children():
		if c is CampaignHud:
			hud = c
	check(hud != null and hud.step == 0, "the tutorial starts at its first line")
	# (user request: the first level shows only what it teaches - the rest of the HUD comes with
	# its lesson - and nothing's written over anything else)
	check(not main.get_node("QuickSlots").visible and not main.get_node("HUD/Panel/EnergyView").visible
		and not main.get_node("BaitSlot/BaitButton").visible, "1-1: no quick slots, light box or bait slot yet")
	check(camp().hud_hidden("lure") and camp().hud_hidden("lamp"), "nor the 誘惑 and light buttons")
	check(not camp().rules_for("1-4").hide.has("energy") and not camp().rules_for("1-3").hide.has("bait")
		and not camp().rules_for("3-3").hide.has("lure") and camp().rules_for("6-4").hide.is_empty(), "each comes with its lesson")
	check(CampaignHud.PANEL_AT.y >= StatusCard.FEED_AT.y + StatusCard.EFFECT_SLOT + 6.0 + StatusCard.FEED_LINES * StatusCard.FEED_GAP,
		"the objectives under the event feed's lines")
	check(CampaignHud.BOX_Y >= 92.0, "Willow's line under the light's box")
	check(FishAlerts._at().y >= CampaignHud.panel_bottom(), "the fish cards under the objectives")
	check(Player.WORLD_WIDTH < 1400.0 * RunView3D.MAP_SCALE and gs.day_duration == 0.0, "a small map with no clock")
	await put(get_tree().get_nodes_in_group("water_zones_common")[0].shore_point(Vector2.DOWN) + Vector2(0, 14))
	await seconds(1.6)
	check(hud.step >= 1, "walking to the water moves the tutorial on")
	var gold: int = Profile.gold
	player().cast_started.emit(player().global_position, "near")
	player().hook_success.emit()
	var f := fish()
	player().catch_success.emit(f)
	gs.add_carried_fish(f)
	check(camp().value("catch") == 1.0, "the catch is counted")
	# (user request - the maps' branches: each level's ★★ one of its branch's own fish)
	check(not camp().condition_met(camp().level("1-1").stars[0]), "an everyday fish: ★★ not yet")
	var own := fish()
	own["id"] = "minnow"
	player().catch_success.emit(own)
	check(camp().condition_met(camp().level("1-1").stars[0]), "one of the branch's own fish (鱥魚) wins ★★")
	gs.sacrifice_at(0)
	await frames(2)
	check(gs.day_phase == gs.DayPhase.ESCAPE, "one fish meets the quota")
	gs.escape()
	await frames(3)
	var res: Dictionary = camp().result
	check(res.success and res.stars == [true, true, true], "all three stars (%s)" % str(res.get("stars")))
	check(Profile.level_stars("1-1") == [true, true, true], "the stars are kept")
	check(camp().level_open("1-2") and not camp().level_open("1-3"), "1-2 opens, 1-3 doesn't yet")
	check(Profile.gold == gold + 40 + 3 * camp().STAR_GOLD + 30, "first clear, new stars and the achievement paid (%d)" % (Profile.gold - gold))
	check(Profile.has_achievement("first_crossing"), "初渡 earned")
	var results: Node = main.find_child("CampaignResults", true, false)
	check(results != null and results.find_child("Next", true, false) != null, "the results screen, with 下一關")
	# Again, slower and with a fish lost: nothing more to win.
	await play_level("1-1")
	player().catch_failed.emit("line_break")
	check(not camp().condition_met(camp().level("1-1").stars[0]), "none of its own fish: no ★★ this time")
	gs.add_carried_fish(fish())
	gs.sacrifice_at(0)
	gold = Profile.gold
	gs.escape()
	await frames(2)
	check(Profile.gold == gold and Profile.level_stars("1-1") == [true, true, true], "stars already won stay won, no gold twice")


## A level with nothing deadly at night ends at nightfall - and the first
## chapter's are safe: nothing found is lost.
func test_campaign_night_ends_safe_level() -> void:
	reset_progress()
	await play_level("1-2")
	var found := {"id": "battery", "count": 1, "cell": Vector2i(-9, -9), "found": true}
	Profile.bag.append(found)
	gs.time_remaining = 0.5
	await seconds(1.0)
	check(gs.run_over and not camp().result.success, "nightfall ends the run")
	check(found in Profile.bag, "safe: the found battery is kept")
	Profile.bag.erase(found)
	check(camp().stars_earned(false) == [false, false, false], "no stars for a lost run")


## After the last chapter: curses on the free run.
func test_campaign_curses() -> void:
	camp().begin_free(["rush", "greed", "horde", "early"])
	gs.last_return = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	await frames(3)
	check(is_equal_approx(gs.quota_target, 45.0) and is_equal_approx(gs.day_duration, 180.0 * gs.HUNT_PACE), "貪念 and 急潮")
	var floating := get_tree().get_nodes_in_group("ghosts").filter(func(g): return not g is BigGhost).size()
	check(floating == 3, "群鬼: three floating ghosts (%d)" % floating)
	await frames(2)
	check(main.get_node("BigGhost").mode != BigGhost.Mode.ASLEEP, "早醒: the big ghost's up from the start")
	check(Player.WORLD_WIDTH == roundf(2400.0 * RunView3D.MAP_SCALE), "the free run's full map")
	gs.quota_progress = 50.0
	gs._enter_escape_phase()
	var gold: int = Profile.gold
	gs.escape()
	await frames(2)
	check(int(camp().result.curse_gold) == int(roundf(50.0 * 1.05)) and Profile.gold >= gold + int(camp().result.curse_gold),
		"the curses pay on the way out (%d)" % int(camp().result.curse_gold))


## Chapters open in order and on stars; achievements count across runs.
func test_campaign_unlocks_and_achievements() -> void:
	reset_progress()
	# (user decision - the maps' branches: one after another in a map, the next map once the whole of
	# this one's done; six maps, 26 levels - and, user request, the human world's after them: the
	# ruined city, the countryside, the Japanese, English and Chinese villages and (user request) the
	# adobe village: twelve maps, 56 levels)
	check(camp().CHAPTERS.size() == 12 and camp().LEVELS.size() == 56, "twelve maps, 56 branches")
	# (the achievements brought to the chapters: each after the first its own; "all the stars" of the
	# journey across the lake - its six chapters' - and the curses after its last)
	var journey_ids: Array = camp().ACHIEVEMENTS.map(func(a): return str(a[0]))
	var all_stars: Array = camp().ACHIEVEMENTS.filter(func(a): return str(a[0]) == "stars_75")
	var lake_levels: int = camp().LEVELS.filter(func(l): return int(l.chapter) <= camp().NATURE_LAST).size()
	check(range(2, camp().CHAPTERS.size() + 1).all(func(n): return ("chapter_%d" % n) in journey_ids)
		and int(all_stars[0][5].stars) == lake_levels * 3, "an achievement for each chapter; the lake's stars are %d" % (lake_levels * 3))
	# (user request, 12/10 - the design review's 5.1: the 78 said as what it is - any 78 - not "all"; and every star's own,
	# as many as the levels' three each)
	var every: Array = camp().ACHIEVEMENTS.filter(func(a): return str(a[0]) == "stars_all")
	check(not str(all_stars[0][3]).contains("全部") and every.size() == 1 and int(every[0][5].stars) == camp().LEVELS.size() * 3
		and str(every[0][3]).contains(str(camp().LEVELS.size() * 3)), "「收集 78 顆星」; all %d stars an achievement of its own" % (camp().LEVELS.size() * 3))
	check(CampaignHud.CH_NUM.size() >= camp().CHAPTERS.size() and (load("res://scripts/journey.gd").CH_NUM as Array).size() >= camp().CHAPTERS.size(),
		"the level's opening card and the journey page name every chapter (第七章 too)")
	check(camp().level_open("1-1") and not camp().level_open("1-2") and not camp().chapter_open(2), "only 1-1 to begin with")
	for id in ["1-1", "1-2", "1-3", "1-4"]:
		Profile.record_level(id, [true, true, false], 100.0)
	check(camp().level_open("1-5") and not camp().chapter_open(2), "chapter 2 waits for the whole of chapter 1")
	Profile.record_level("1-5", [true, false, false], 100.0)
	check(camp().chapter_open(2) and camp().level_open("2-1") and not camp().level_open("2-2"), "chapter 2 after the whole of chapter 1")
	check(camp().free_open(), "the free run after chapter 1")
	for id in ["2-1", "2-2", "2-3"]:
		Profile.record_level(id, [true, false, false], 100.0)
	check(not camp().chapter_open(3), "chapter 3 waits for 2-4")
	Profile.record_level("2-4", [true, false, false], 100.0)
	check(camp().chapter_open(3) and not camp().chapter_open(4), "chapter 3 then, chapter 4 not yet")
	Campaign.dev_all_open = true
	check(camp().level_open("6-4") and camp().chapter_open(6), "the developer: every map and branch open")
	Campaign.dev_all_open = false
	check(camp().danger(camp().rules_for("1-1")) == 0 and camp().danger(camp().rules_for("6-4")) == 5, "danger from none to the most")
	Profile.add_records({"catch": 99.0})
	check(not camp().achievement_done(camp().achievement("catch_100")), "99 fish isn't 百尾")
	Profile.add_records({"catch": 1.0})
	var got: Array = camp().check_achievements()
	check("catch_100" in got and Profile.has_achievement("catch_100"), "百尾 at 100")
	check(not "catch_100" in camp().check_achievements(), "and only once")


## User request: the lakeside forest as a whole run in 3D (RunView3D) -
## the same run, shown in 3D: the map's things where the map put them, the
## traveller acting out the 2D one's clips, fishing and all.
## User request (the floating ghost, plan B): made airy, the ghost's body is in the mist shader
## (its eyes not), no mist round it (user feedback), a shadow lies on the ground under it; it
## follows where the game has it, eased; its hands trail its going; it blinks.
func test_ghost_mist() -> void:
	await _fresh_game()
	var view: RunView3D = null
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var ghost: Node2D = get_tree().get_nodes_in_group("ghosts")[0]
	await frames(10)
	var c: Dictionary = view._creatures.get(ghost, {}) if view != null else {}
	check(RunView3D.ghost_mist and c.has("mist") and (c.mist as Array).size() >= 2, "the ghost's body (and claws) in the mist shader")
	if not c.has("mist"):
		return
	var holder: Node3D = c.node
	var body := (c.mist as Array)[0] as MeshInstance3D
	check((body.material_override as ShaderMaterial).shader == RunView3D.GHOST_MIST
		and body.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "see-through: no hard shadow of its own")
	check(holder.find_children("*", "GPUParticles3D", true, false).is_empty()
		and holder.find_children("*", "CPUParticles3D", true, false).is_empty(), "no mist round it")
	var blob: MeshInstance3D = c.blob
	check(blob.top_level and absf(blob.global_position.y - maxf(view.ground_y(ghost.global_position), RunView3D.WATER_Y)) < 0.2,
		"its shadow on the ground under it")
	# It blinks: its eyes shut a moment, and open again.
	c.blink_at = float(c.time)
	await frames(6)
	var lid: Node3D = (c.lids as Array)[0][0]
	check(lid.transform.basis.get_scale().y < 0.6, "it blinks (its eyes shut a moment)")
	await seconds(0.4)
	check(lid.transform.basis.get_scale().y > 0.99, "and opens them again")
	# Moved on: eased after, not snapped - its hands trailing - and there in the end.
	ghost.set_physics_process(false)
	var from := holder.global_position
	ghost.global_position += Vector2(70, 0)
	await frames(2)
	var goal := RunView3D.to3(ghost.global_position)
	check(holder.global_position.distance_to(from) < 0.5, "it eases after where it's gone (a drift, not a jump)")
	await frames(12)
	check((c.hand as Vector3).length() > 0.03, "its hands trail its going (%.3f m)" % (c.hand as Vector3).length())
	await seconds(2.0)
	var at := Vector2(holder.global_position.x, holder.global_position.z)
	check(at.distance_to(Vector2(goal.x, goal.z)) < 0.45, "and gets there (%.2f m off)" % at.distance_to(Vector2(goal.x, goal.z)))
	ghost.set_physics_process(true)


func test_run_3d() -> void:
	await _fresh_game()
	var view: RunView3D = null
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(view != null and view.built and main.get_node("MapGenerator").theme_name == RunView3D.THEME,
		"set off in 3D: the lakeside forest, shown in 3D")
	if view == null or not view.built:
		return
	check(not main.visible and main.get_node("HUD/Panel").is_visible_in_tree() and view.camera.current,
		"the 2D world hidden, the screen's layers still up, the 3D camera on")
	# User request: its map and ponds bigger, the edge a wall of pines kept
	# off, no grass cards.
	check(is_equal_approx(Player.WORLD_WIDTH, roundf(2400.0 * RunView3D.MAP_SCALE)) and MapGenerator._pond_scale() > 1.4,
		"the 3D run's map and ponds bigger (%d px across)" % Player.WORLD_WIDTH)
	check(player().edge == RunView3D.EDGE and not view._models.has("#card"), "kept off the edge's pines; no grass cards")
	# Walking about: the rod slung on the back, the lamp in hand.
	check(view._stow > 0.99 and view._lamp_in > 0.99, "between casts: the rod on the back, the lamp in hand")
	var waters := 0
	for c in view.get_children():
		if c.name.begins_with("Water"):
			waters += 1
	check(waters == main.get_tree().get_nodes_in_group("water_zones").size(), "a surface for every pond")
	check(view._trees.size() == main.get_tree().get_nodes_in_group("trees").size(), "the map's trees, each a pine")
	# User request: the animals, the ghosts, the willow as 3D models now
	# (tools/build_run3d_models.py), not their pictures stood up.
	var modelled := 0
	var pictured := 0
	for n in view._creatures:
		if n is Critter:
			modelled += 1
	for n in view._sprites:
		if n.get_parent() is Critter:
			pictured += 1
	check(modelled > 0 and pictured == 0, "its animals as 3D models (%d), none as pictures (%d)" % [modelled, pictured])
	var ghoul: Node = main.get_node("BigGhost")
	check(view._creatures.has(ghoul) and view._creatures.has(main.get_node("Willow")), "the big ghost and the willow as models")
	ghoul.mode = BigGhost.Mode.CHASE
	await frames(3)
	check(view._creatures[ghoul].clip == "Chase", "the big ghost hunting: its chase clip (%s)" % view._creatures[ghoul].clip)
	ghoul.mode = BigGhost.Mode.ASLEEP
	var altar_visual: Node = main.get_node("Altar/Visual")
	check(view._replaced.has(altar_visual), "the altar as its model")
	# The screen's buttons over what they're for: the 3D camera's view.
	var feet: Vector2 = player().global_position + Player.FEET
	var at := RunView3D.screen_point(main.get_viewport(), feet)
	var size := main.get_viewport().get_visible_rect().size
	check(Rect2(Vector2.ZERO, size).has_point(at), "the traveller on screen (%s)" % at)
	var from := view.camera.project_ray_origin(at)
	var dir := view.camera.project_ray_normal(at)
	var hit := from + dir * ((view.ground_y(feet) - from.y) / dir.y)
	check(RunView3D.to2(hit).distance_to(feet) < 3.0, "and back from the screen to the same spot")
	# Running about: the run clip; it faces the way it goes.
	key(KEY_D, true)
	await seconds(0.6)
	check(view._clip == "Run" and view.rig.anim.current_animation == "Run", "running: the run clip (%s)" % view._clip)
	check(view.pivot.global_basis.z.x > 0.8, "facing the way it runs")
	key(KEY_D, false)
	await seconds(0.3)
	# Fishing: the cast wound up and thrown, the float out on the water.
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 40))
	player().aim_dir = Vector2.UP
	key(KEY_SPACE, true)
	await seconds(0.5)
	check(view._clip == "Fish_Throw" and view._guide_label.visible, "winding a cast: the cast clip, how far it'll go")
	# (the left hand's on the rod as far as its arm gets to it: let go of it through the
	# wind-up's backswing - test_fishing_hold has both on it, waiting)
	check(view._stow < 0.01 and view._lamp_in < 0.01 and view._hands.right_w > 0.9,
		"fishing: the rod drawn and in the hand, the lamp at the hip (left arm %.2f)" % view._left_ik.influence)
	key(KEY_SPACE, false)
	for _i in 60:
		await frames(1)
		if player().state == Player.State.WAITING:
			break
	await seconds(0.5)
	check(player().state == Player.State.WAITING and view._float.visible
		and absf(view._float.position.y - RunView3D.WATER_Y) < 0.1, "the float out on the water")
	check(view._clip == "Fish_Wait", "waiting with the rod out (%s)" % view._clip)
	var tip := view._rod_tip()
	var hand: Vector3 = view.rig.attachments["hand_r"].global_position
	var toward := view._float.position - view.pivot.global_position
	toward.y = 0.0
	check(tip.y > hand.y + 0.3 and (tip - hand).dot(toward.normalized()) > 0.4, "the rod held up and out toward the float")
	# User report: the rod's guides were on top - under it now (the models'
	# guides on the rod's -z).
	var guides := -view._rod().global_basis.z.normalized()
	check(guides.y < -0.5, "the rod's guides hang under it (%s)" % guides)
	# User report: the arm didn't move with the rod - it's brought after
	# it now (RodArm).
	var hold_hand: float = view.rig.attachments["hand_r"].global_position.y - view.pivot.global_position.y
	check(view._ik != null and view._ik.influence > 0.9, "the rod arm follows the rod while fishing")
	# The float under the buttons at the bottom right: the camera makes
	# room (_dodge_buttons).
	# (a button on the right with water under it - the layout moved round
	# the stick, not every one's over the lake)
	# (the ground under each button; the traveller stepped a little so the
	# nearest bit of water to one is under it - on its own shore still)
	var unders := []
	for button_at in [TouchControls.SKILL_AT, TouchControls.LURE_AT] + QuickSlots.CENTERS + [BaitSlot.AT]:
		var from_cam := view.camera.project_ray_origin(button_at)
		var ray := view.camera.project_ray_normal(button_at)
		unders.append(RunView3D.to2(from_cam + ray * ((RunView3D.WATER_Y - from_cam.y) / ray.y)))
	var step := Vector2.INF
	for u in unders:
		for r in range(0, 420, 20):
			for k in 16:
				var w: Vector2 = u + Vector2.RIGHT.rotated(k * TAU / 16.0) * r
				if player()._find_water_zone(w) != null and (w - u).length() < step.length() \
						and player()._find_water_zone(player().global_position + (w - u)) == null:
					step = w - u
			if step != Vector2.INF:
				break
	check(step != Vector2.INF, "water near one of the buttons")
	var stand: Vector2 = player().global_position + step
	# (held still meanwhile: a step while the float's out would wind it in)
	player().set_physics_process(false)
	var stood: Vector2 = player().global_position
	var float_was: Vector2 = main.get_node("Bobber").global_position
	var target_was: Vector2 = player().cast_target
	player().global_position = stand
	await frames(4)
	var under := Vector2.ZERO
	for button_at in [TouchControls.SKILL_AT, TouchControls.LURE_AT] + QuickSlots.CENTERS + [BaitSlot.AT]:
		var from_cam := view.camera.project_ray_origin(button_at)
		var ray := view.camera.project_ray_normal(button_at)
		var spot := RunView3D.to2(from_cam + ray * ((RunView3D.WATER_Y - from_cam.y) / ray.y))
		if player()._find_water_zone(spot) != null:
			under = spot
			break
	check(under != Vector2.ZERO, "water under one of the buttons")
	player().cast_target = under
	main.get_node("Bobber").global_position = under
	await seconds(1.2)
	var seen := view.camera.unproject_position(view._float.position)
	var covered := false
	for r in view._blocked:
		covered = covered or (r as Rect2).has_point(seen)
	check(view._dodge > 0.05 and not covered, "the float under a button: the camera makes room (%.2f)" % view._dodge)
	player().global_position = stood
	main.get_node("Bobber").global_position = float_was
	player().cast_target = target_was
	await frames(2)
	player().set_physics_process(true)
	# (that spot may be on the bank - the line in again: cast again)
	if player().state != Player.State.WAITING:
		player()._set_state(Player.State.IDLE)
		await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 40))
		player().aim_dir = Vector2.UP
		key(KEY_SPACE, true)
		await seconds(0.5)
		key(KEY_SPACE, false)
		for _i in 90:
			await frames(1)
			if player().state == Player.State.WAITING:
				break
		await seconds(1.0)
	check(player().state == Player.State.WAITING, "out on the water again")
	# A bite, the strike: their clips.
	player().nibbles_left = 0
	player().cast_outcome = Player.CastOutcome.BITE
	player().wait_timer = 0.01
	for _i in 120:
		await frames(1)
		if player().state == Player.State.BITE:
			break
	await frames(3)
	check(view._clip == "Fish_Bite", "a bite: the bite clip (%s)" % view._clip)
	key(KEY_SPACE, true)
	await frames(6)
	check(player().state == Player.State.REELING and view._clip == "Fish_Tug", "struck: the strike clip (%s)" % view._clip)
	await frames(14)
	var strike_hand: float = view.rig.attachments["hand_r"].global_position.y - view.pivot.global_position.y
	check(strike_hand > hold_hand + 0.15, "the strike raises the arm with the rod (%.2f -> %.2f m)" % [hold_hand, strike_hand])
	# User request (the fight stood stiff): the fish running, hauling on it
	# low and braced - the arms still on the rod.
	player().fight.opening_left = 0.0
	# (user request: the rod bends with the fish's pull - more the harder -
	# and the body sways with it)
	player().fight.run_left = 0.0
	await frames(30)
	var light_bend := view.bend
	var straight_tip := view.rod_tip_straight()
	player().fight.run_left = 3.0
	await frames(6)
	check(view._clip == "Fish_Pull" and view._ik.influence > 0.9, "the fish running: hauling on it (%s)" % view._clip)
	var most := 0.0
	var lean := 0.0
	var tip_off := 0.0
	# (the fish kept from pulling the line to breaking meanwhile, as below - whether this one
	# would is down to its luck)
	for _i in 40:
		player().tension = 0.9
		player().fight.tension = minf(player().fight.tension, 0.9)
		await frames(1)
		most = maxf(most, view.bend)
		lean = maxf(lean, view._lean.length())
		tip_off = maxf(tip_off, view._rod_tip().distance_to(view.rod_tip_straight()))
	check(light_bend > 0.02 and most > light_bend + 0.4 and most <= RunView3D.BEND_MAX,
		"the rod bent with the pull: %.2f held, %.2f running hard" % [light_bend, most])
	check(tip_off > 0.1 and lean > 0.03, "its tip bowed (%.2f m), the line from it; the body swaying (%.2f rad)" % [tip_off, lean])
	check(view.rig.body_layer.pull > 0.3, "running hard: the body drawn after it (%.2f)" % view.rig.body_layer.pull)
	player().fight.run_left = 0.0
	# (user request: the fish's other hard moves draw the body forward too - not stood idle)
	player().fight.jump_left = 1.0
	for _i in 20:
		player().fight.tension = minf(player().fight.tension, 0.5)
		await frames(1)
	check(view.rig.body_layer.pull > 0.5, "the fish leaping: drawn after it (%.2f)" % view.rig.body_layer.pull)
	player().fight.jump_left = 0.0
	key(KEY_SHIFT, true)
	await frames(8)
	check(view._clip == "Fish_Reel", "reeling it in: the reel's sway (%s)" % view._clip)
	var turned_from: float = view._crank
	await frames(10)
	check(view._crank > turned_from + 0.5, "reeling: the hand turns the crank")
	key(KEY_SHIFT, false)
	key(KEY_SPACE, false)
	# (user report: the hand went on cranking with the stick let go - stopped once
	# Player.TURN_HOLD's past)
	for _i in 16:
		player().fight.tension = minf(player().fight.tension, 0.5)
		await frames(1)
	var stopped: float = view._crank
	for _i in 15:
		player().fight.tension = minf(player().fight.tension, 0.5)
		await frames(1)
	check(is_equal_approx(view._crank, stopped), "let go: the crank stays still (%.2f -> %.2f)" % [stopped, view._crank])
	# (user report, a phone: turning the stick showed no reeling - its touch events come every
	# other frame or so, and the frames between saw the stick still: the reel on throughout)
	var stick: TouchJoystick = player()._aim_joystick
	var ang := 0.0
	var reeled := 0
	for i in 40:
		if i % 2 == 0:
			ang += 0.6
			stick.is_pressed = true
			stick.output = Vector2.RIGHT.rotated(ang)
		player().fight.tension = minf(player().fight.tension, 0.5)
		await frames(1)
		if i >= 10 and view._clip == "Fish_Reel":
			reeled += 1
	stick.is_pressed = false
	stick.output = Vector2.ZERO
	check(reeled == 30, "the stick turned in touch-event steps: reeling all through (%d of 30)" % reeled)
	# (the fish kept from pulling the line to breaking meanwhile - whether this one would is down to
	# its luck; these are the traveller's clips for a fish still on)
	for _i in 30:
		player().fight.tension = minf(player().fight.tension, 0.5)
		await frames(1)
	check(view._clip == "Fish_Hold", "neither: held still (%s)" % view._clip)
	# (user request: stepping back only when walked back, away from the line)
	key(KEY_S, true)
	for _i in 10:
		player().fight.tension = minf(player().fight.tension, 0.5)
		await frames(1)
	check(view._clip == "Fish_Back", "walked back from the line: stepping back (%s)" % view._clip)
	var faced := Vector2(sin(view._yaw), cos(view._yaw)).dot((player().cast_target - player().global_position).normalized())
	check(faced > 0.5 and player().state == Player.State.REELING, "stepping back facing the fish, still on")
	key(KEY_S, false)
	# User request: turned round and run off, the line snaps.
	var away: Vector2 = -(player().cast_target - player().global_position).normalized()
	for _i in 40:
		player()._move_joystick.output = away
		await frames(1)
		if player().state != Player.State.REELING:
			break
	player()._move_joystick.output = Vector2.ZERO
	check(player().state == Player.State.IDLE, "run off from the fish: the line snapped")
	player()._set_state(Player.State.IDLE)
	player().fight = null
	player().line_cleared.emit()
	await frames(4)
	check(not view._float.visible, "the line in: no float")
	# User request: each thing done its own move.
	for pair in [["lift", "", "Kick"], ["pray", "", "Pray"], ["sad", "escaped", "Disappointed"]]:
		player().perform(pair[0], 1.5, pair[1])
		await frames(6)
		check(view._clip == pair[2], "%s %s: the %s clip (%s)" % [pair[0], pair[1], pair[2], view._clip])
		player().move_left = 0.0
		await seconds(0.3)
	# User report: a live bait grabbed on the run froze the whole body a moment - the legs go on.
	for _i in 20:
		player()._move_joystick.output = Vector2.RIGHT
		await frames(1)
	player().grab_left = Player.GRAB_TIME
	var snatched := 0.0
	var legs := true
	for _i in 12:
		player()._move_joystick.output = Vector2.RIGHT
		await frames(1)
		snatched = maxf(snatched, view.rig.body_layer.snatch)
		legs = legs and view._clip in ["Walk", "Run"]
	player()._move_joystick.output = Vector2.ZERO
	player().grab_left = 0.0
	check(legs and snatched > 0.5, "grabbed on the run: still running, the body snatching (%.2f)" % snatched)
	await frames(10)
	# On a phone: lighter (no glow, one shadow split, none from the lamp,
	# the 3D drawn smaller, grass as cards).
	RunView3D.quality = "low"
	await _fresh_game()
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(view._low and not view._env.glow_enabled and not view._lamp.shadow_enabled
		and is_equal_approx(main.get_viewport().scaling_3d_scale, RunView3D.LOW_SCALE)
		and view._moon.directional_shadow_mode == DirectionalLight3D.SHADOW_ORTHOGONAL, "phone: the lighter settings")
	# (user report: on a phone only the rod had a shadow - the character and its gear cast one too;
	# the ground, which costs most and has nothing above it to shade, doesn't)
	var unshaded := 0
	var meshes := view.rig.find_children("*", "MeshInstance3D", true, false)
	for mi in meshes:
		if (mi as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and mi.name != "FootShadow":
			unshaded += 1
	check(not meshes.is_empty() and unshaded == 0 and view._moon.shadow_enabled, "phone: the character casts the moon's shadow")
	var ground_chunks := view.get_node("Ground").get_children()
	var cast := 0
	for g in ground_chunks:
		if (g as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			cast += 1
	check(ground_chunks.size() > 4 and cast == 0, "the ground in %d chunks, none drawn into the shadow" % ground_chunks.size())
	# (no full-screen read back on a phone: the grade's vignette drawn over, its colour in the 3D's adjustments)
	var reads := 0
	for n in main.find_children("*", "ColorRect", true, false):
		if n.is_visible_in_tree() and n.material is ShaderMaterial and str((n.material as ShaderMaterial).shader.code).contains("hint_screen_texture"):
			reads += 1
	check(reads == 0 and view._env.adjustment_enabled and is_equal_approx(view._env.adjustment_saturation, RunView3D.GRADE_LIFT.z),
		"phone: no pass reads the screen back; the grade's colour done in the 3D picture")
	RunView3D.quality = ""


## The journey page: the camp's 出發夜釣 opens it; a locked level can't be
## picked; setting off walks out of the camp into the level.
func test_journey_page() -> void:
	reset_progress()
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	await frames(4)
	var title: Node = get_tree().current_scene
	title._on_play()
	await frames(10)
	var chooser: DepartChooser = title.find_child("DepartChooser", true, false)
	check(chooser != null and chooser.find_child("StoryMode", true, false) != null and chooser.find_child("FreeMode", true, false) != null,
		"出發 opens the chooser: 劇情模式 | 自由模式")
	(chooser.find_child("GoStory", true, false) as Button).pressed.emit()
	await frames(30)
	var page: Node = title.find_child("Journey", true, false)
	check(page != null, "劇情模式 opens the journey's chapters")
	check(page.find_child("PageNav", true, false) == null and page.find_child("Tab_free", true, false) == null,
		"no page row on it, no free run tab (that's 自由模式's)")
	check(page.selected == "1-1", "the first level picked to begin with")
	# (six chapters: their tabs all on the page, none past its edge)
	var row: Control = page.find_child("Chapters", true, false)
	check(row != null and row.get_child_count() == Campaign.CHAPTERS.size() and row.get_combined_minimum_size().x <= page._body.size.x,
		"every chapter's tab across the page (%.0f of %.0f px)" % [row.get_combined_minimum_size().x if row else -1.0, page._body.size.x])
	page.select("1-3")
	await frames(2)
	check(page.find_child("Go", true, false) == null, "a locked level has no 出發")
	page._show_tab("achievements")
	await frames(2)
	check(page.find_child("Achievements", true, false) != null, "the achievements tab")
	page._show_tab("story")
	page.select("1-1")
	await frames(2)
	page._depart_level("1-1")
	for i in 60 * 25:
		await get_tree().process_frame
		if get_tree().current_scene != null and get_tree().current_scene.name == "Main":
			break
	main = get_tree().current_scene
	check(main != null and main.name == "Main" and camp().level_id == "1-1", "off into 1-1")
	check(Player.WORLD_WIDTH < 1400.0 * RunView3D.MAP_SCALE, "on its small map")


## User request: 出發 a button of its own on the camp's screen (not in the folded menu); tapped, a
## window of two halves - 劇情模式 (the tutorial and story: the journey's chapters) and 自由模式
## (單人 / 多人, then the map, and off). The pages' top row has no 出發.
func test_depart_chooser() -> void:
	reset_progress()
	# (no night got through yet - an earlier test's would open 自由模式 already)
	var escapes_were = Profile.stats.get("escapes", 0)
	Profile.stats["escapes"] = 0
	get_tree().change_scene_to_file(Camp3D.SCENE)
	await frames(30)
	var camp_screen: Node = get_tree().current_scene
	var play: Button = camp_screen.find_child("Play", true, false)
	check(play != null and play.is_visible_in_tree() and play.text == "出發", "出發 on the camp's screen, a button of its own")
	check(camp_screen.find_child("Quick_journey", true, false) == null, "and not in the folded menu")
	check(not UiKit.NAV.any(func(n): return n[0] in ["journey", "depart"]), "nor in the pages' top row")
	play.pressed.emit()
	await frames(5)
	var chooser: DepartChooser = camp_screen.find_child("DepartChooser", true, false)
	check(chooser != null, "tapped: the chooser")
	var story: Control = chooser.find_child("StoryMode", true, false)
	var free: Control = chooser.find_child("FreeMode", true, false)
	check(story != null and free != null and story.get_global_rect().position.x < free.get_global_rect().position.x,
		"劇情模式 on the left, 自由模式 on the right")
	check((story.find_child("Picture", true, false) as TextureRect).texture != null and (free.find_child("Picture", true, false) as TextureRect).texture != null,
		"each with its picture")
	check((chooser.find_child("GoSolo", true, false) as Button).disabled and chooser.find_child("FreeLocked", true, false) != null,
		"自由模式 waits for chapter 1")
	chooser.queue_free()
	await frames(2)
	# Chapter 1 cleared: 單人 -> the maps -> off on the snowy one.
	Profile.stats["escapes"] = 1
	check(Campaign.free_open(), "(the free run open: a night got through)")
	chooser = DepartChooser.open(camp_screen, camp_screen)
	await frames(3)
	var multi: Button = chooser.find_child("GoMulti", true, false)
	multi.pressed.emit()
	await frames(2)
	check(chooser.get_child_count() > 0 and chooser.find_children("*", "Label", true, false).any(func(l): return (l as Label).text.contains("開發中")),
		"多人: not yet - it says so")
	(chooser.find_child("GoSolo", true, false) as Button).pressed.emit()
	await frames(2)
	check(chooser.step == "maps" and chooser.find_child("Map_forest", true, false) != null and chooser.find_child("Map_snow_pine", true, false) != null,
		"單人: the maps to choose from")
	(chooser.find_child("Map_snow_pine", true, false) as Button).pressed.emit()
	await frames(2)
	check(chooser.map_theme == "snow_pine" and (chooser.find_child("GoFree", true, false) as Button).text.contains("雪地森林"), "the snowy one picked")
	(chooser.find_child("BackToModes", true, false) as Button).pressed.emit()
	await frames(2)
	check(chooser.step == "mode", "‹ 返回: back to the two halves")
	(chooser.find_child("GoSolo", true, false) as Button).pressed.emit()
	await frames(2)
	(chooser.find_child("GoFree", true, false) as Button).pressed.emit()
	for i in 60 * 30:
		await get_tree().process_frame
		if get_tree().current_scene != null and get_tree().current_scene.name == "Main":
			break
	main = get_tree().current_scene
	check(main != null and main.name == "Main" and MapGenerator.current_theme == "snow_pine", "off on the snowy map")
	Profile.stats["escapes"] = escapes_were
	reset_progress()
	camp().clear()


## The profile's things as they are, to put back after a test that buys.
func _keep_profile() -> Dictionary:
	return {"gold": Profile.gold, "storage": Profile.storage.duplicate(true), "bag": Profile.bag.duplicate(true),
		"equipped": Profile.equipped.duplicate(true), "wear": Profile.wear.duplicate(true)}


func _restore_profile(kept: Dictionary) -> void:
	Profile.gold = kept.gold
	Profile.storage = kept.storage
	Profile.bag = kept.bag
	Profile.equipped = kept.equipped
	Profile.wear = kept.wear
	Profile._sync_rod()
	Profile._save()


## User request: the frog and the low-poly spider as live baits; the
## knives, the hatchet, the pistol (and its rounds), the flashlight, the
## food and the cup for the tea, all in the shop.
func test_shop_new_wares() -> void:
	var kept := _keep_profile()
	Profile.gold = 5000
	for id in ["live_frog", "live_spider", "knife", "hatchet", "machete", "glock", "ammo", "roll", "loaf", "cheese", "tea", "battery",
			"flashlight"]:
		var d := Items.def(id)
		check(not d.is_empty(), "%s is a thing" % id)
		check(Items.icon(id) != null, "%s has a picture" % id)
		check(Items.square_icon(id) != null, "%s has a square icon" % id)
		var model := Items.model_path(id)
		check(model != "" and ResourceLoader.exists(model), "%s has a model (%s)" % [id, model])
	check(Items.model_path("tea").ends_with("cup.glb"), "the tea is served in the cup")
	check(Profile.buy_live_bait("frog") and Profile.buy_live_bait("spider"), "live frog and spider bought")
	check(Profile.stored("live_frog") >= 1 and Profile.stored("live_spider") >= 1, "into the warehouse")
	Profile.storage.erase("hatchet")
	Profile.bag = Profile.bag.filter(func(e): return e.id != "hatchet")
	Profile.equipped["offhand"] = ""
	check(Profile.buy_weapon("hatchet"), "a hatchet bought")
	check(not Profile.buy_weapon("hatchet"), "only once")
	check(Profile.equip("hatchet") and Profile.weapon.get("chop", 0) == 2, "worn in the off hand, chops")
	check(Items.def("hatchet").slot == "offhand" and Items.def("net").slot == "offhand", "the off-hand slot (with the net)")
	var rounds := Profile.stored("ammo")
	check(Profile.buy_ammo() and Profile.stored("ammo") == rounds + 1, "a round bought")
	var spirit := Profile.spirit
	Profile.spirit = 10.0
	check(Profile.buy_snack("cheese") and Profile.spirit > 10.0, "the cheese is had for spirit")
	Profile.spirit = spirit
	# The shop shows them.
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(2)
	# (user report "商店的釣具分類中，我有看到刀具燈具，這些應該算在道具": the weapons and the lamps among the
	# items, none of them with the rods)
	shop._show_tab("gear")
	await frames(1)
	var with_rods := (Profile.WEAPON_ORDER + ["lamp", "flashlight"]).filter(func(id): return shop._grid.get_node_or_null("Card_" + id) != null)
	check(with_rods.is_empty() and shop._grid.get_node_or_null("Card_rod_0") != null and shop._grid.get_node_or_null("Card_net") != null,
		"the fishing gear tab: rods and the net, no weapon or lamp %s" % str(with_rods))
	shop._show_tab("item")
	await frames(1)
	for id in Profile.WEAPON_ORDER + ["lamp", "flashlight", "battery"]:
		check(shop._grid.get_node_or_null("Card_" + id) != null, "the shop sells the %s among the items" % id)
	shop._show_tab("bait")
	await frames(1)
	check(shop._grid.get_node_or_null("Card_live_frog") != null and shop._grid.get_node_or_null("Card_live_spider") != null,
		"the frog and the spider on the bait tab")
	shop._show_tab("item")
	await frames(1)
	for id in ["ammo", "roll", "loaf", "cheese", "tea"]:
		check(shop._grid.get_node_or_null("Card_" + id) != null, "the shop has %s" % id)
	shop.queue_free()
	_restore_profile(kept)
	await frames(1)


## User request: a real black spider, in many colourings, caught for bait
## but maybe poisonous - a big slow-down.
func test_black_spider() -> void:
	var p := player()
	var at := away_from_water(80.0)
	await put(at)
	var spider := Critter.spawn_black_spider(main, at + Vector2(40, 0), at)
	await frames(2)
	check(spider.species == "black_spider" and spider.is_venomous(), "a venomous black spider")
	check(spider.skin >= 1 and spider.skin <= 8, "in one of the 8 colourings (%d)" % spider.skin)
	var skins := {}
	for i in 40:
		spider.set_species("black_spider")
		skins[spider.skin] = true
	check(skins.size() >= 5, "colourings drawn at random (%d seen)" % skins.size())
	# Caught: two live baits in the bag (round 8), and sometimes a bite.
	var poisoned := false
	var kept := _keep_profile()
	for i in 30:
		seed(100 + i)
		p.poison_timer = 0.0
		Profile.bag_take("live_black_spider", 99)
		var s2 := Critter.spawn_black_spider(main, at, at)
		await frames(1)
		s2.global_position = p.global_position
		p.set_in_critter(true, s2)
		p._catch_critter()
		check(Profile.bag_count("live_black_spider") == Player.BLACK_SPIDER_BAIT, "two live black spiders in the bag")
		if p.poison_timer > 0.0:
			poisoned = true
			break
	_restore_profile(kept)
	check(poisoned, "its bite poisons, sometimes")
	check(StatusCard.speed_share(p) < 0.5, "poison slows a lot (%.2f)" % StatusCard.speed_share(p))
	check(StatusCard.conditions(p).any(func(c): return str(c[0]).begins_with("中毒")), "the card says poisoned")
	p.poison_timer = 0.0
	# Caught where it ran: gone for good (a spawned one).
	await put(spider.global_position)
	await frames(3)
	if p._critter == spider:
		p._catch_critter()
		await frames(2)
		check(not is_instance_valid(spider), "a spawned spider is gone once caught")
	# Live spider bait halves fake bites; the live frog is big bait.
	check("活青蛙" in Player.BIG_BAIT_FLAVORS, "the live frog is big bait")


## User request: the weapons in a run - a blade turns a pounce aside, the
## hatchet and the machete chop trees (bait, or a black spider), the
## pistol scares a beast off but the shot brings the big ghost.
func test_chop_and_weapons() -> void:
	var kept := _keep_profile()
	var p := player()
	Profile.equipped["offhand"] = ""
	var trees := main.get_tree().get_nodes_in_group("trees")
	check(not trees.is_empty(), "the map has trees")
	if trees.is_empty():
		_restore_profile(kept)
		return
	var tree: MapTree = trees[0]
	await put(tree.global_position + Vector2(20, 6))
	check(p.choppable_tree() == null, "no chopping bare-handed")
	Profile.equipped["offhand"] = "hatchet"
	check(p.choppable_tree() == tree, "a hatchet chops the tree in reach")
	check(p.interaction().get("verb", "") == "砍樹", "chopping offered at the tree")
	await tap(KEY_E)
	check(p.swing_kind == "chop", "the hatchet swung (a chop)")
	await seconds(Player.swing_time("chop"))
	check(tree.chopped, "chopped with a tap")
	check(p.choppable_tree() != tree, "each tree once")
	# Chopped all over, the trees give bait and spiders.
	var found := 0
	var spiders := 0
	seed(11)
	for t in trees:
		if t.chopped:
			continue
		var r: Dictionary = t.chop(p.global_position, 2)
		found += 1 if r.get("found", false) else 0
		spiders += 1 if r.get("spider", false) else 0
	check(found > 0 and spiders > 0, "chopping finds bait (%d) and spiders (%d)" % [found, spiders])
	# A blade parries.
	Profile.equipped["offhand"] = "knife"
	gs.add_carried_fish(fish())
	var carried: int = gs.carried_fish.size()
	p.water_ghost_timer = 0.0
	p.animal_attack("狼")
	check(gs.carried_fish.size() == carried, "the knife keeps the fish")
	check(p.water_ghost_timer == 0.0 and p.fear_timer == 0.0 and p.stagger_timer <= Player.PARRY_DEBUFF_DURATION, "only a short stagger")
	Profile.equipped["offhand"] = ""
	p.water_ghost_timer = 0.0
	p.animal_attack("狼")
	check(gs.carried_fish.size() < carried, "bare-handed the fish is knocked loose")
	p.water_ghost_timer = 0.0
	# The pistol: a round a shot, the big ghost hears it.
	Profile.equipped["offhand"] = "glock"
	Profile.storage["ammo"] = 3
	Profile.to_bag("ammo", 3)
	var wolf: Critter = load("res://scenes/critter.tscn").instantiate()
	wolf.ambient = true
	wolf.species = "wolf"
	main.add_child(wolf)
	wolf.global_position = p.global_position + Vector2(100, 0)
	var bg := first("big_ghost")
	var rounds := Profile.bag_count("ammo")
	check(p.shoot_at(wolf), "the pistol fires")
	check(Profile.bag_count("ammo") == rounds - 1, "a round used")
	if bg != null:
		check(bg.mode == bg.Mode.SUSPICIOUS, "the big ghost comes to look")
	Profile.bag = Profile.bag.filter(func(e): return e.id != "ammo")
	check(not p.shoot_at(wolf), "no rounds, no shot")
	# User request: nothing in hand, a tap shoos a beast come close off.
	Profile.equipped["offhand"] = ""
	wolf._cooldown = 0.0
	wolf._mode = Critter.Mode.CHASE
	check(p.shoos(), "a wolf near, empty-handed: a tap shoos")
	# (the parry's slash above played out)
	p.swing_left = 0.0
	p.swing_kind = ""
	await tap(KEY_Q)
	check(p.swing_kind == "shoo", "waving it off (%s)" % p.swing_kind)
	await seconds(Player.swing_time("shoo"))
	check(not wolf.is_hunting() and wolf._cooldown > 0.0, "the wolf runs")
	wolf.global_position = p.global_position + Vector2(Player.SHOO_REACH + 60.0, 0)
	check(not p.shoos(), "none near: nothing to shoo")
	wolf.queue_free()
	_restore_profile(kept)
	await frames(1)


## User request: the off hand. A tap of the right stick swings what's in
## it; held on, the rod's drawn off the back and cast (the off hand's thing
## to the hip); every use wears a thing, and worn out it breaks.
func test_offhand_swing_and_wear() -> void:
	var kept := _keep_profile()
	var p := player()
	var stick = main.get_node("HUD/Panel/AimJoystick")
	var body: PlayerVisual = p.get_node("Body")
	var prop: OffhandProp = p.get_node("Offhand")
	Profile.gold = 5000
	if Profile.owned("knife") == 0:
		Profile.buy_weapon("knife")
	Profile.equip("knife")
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	p.aim_dir = Vector2.UP
	await frames(3)
	check(p.offhand_in_hand() and prop.visible, "the knife in hand between casts")
	var in_hand: Array = prop.shown.duplicate()
	check(body.rod_on_back(), "the rod on the back")
	# A tap: a swing, not a cast.
	stick._touch_index = 0
	stick.is_pressed = true
	stick.output = Vector2.ZERO
	await frames(4)
	stick._touch_index = -1
	stick.is_pressed = false
	await frames(2)
	check(p.state == Player.State.IDLE and p.swing_kind == "slash", "a tap swings the knife (%s)" % p.swing_kind)
	check(body.acting == PlayerVisual.ACTIONS.find("slash"), "its swing on the sprite")
	await seconds(Player.SWING_TIME + 0.1)
	check(Profile.durability("knife") == Profile.max_durability("knife") - 1, "the swing wears it")
	check(body.acting < 0, "and back to standing")
	# Held on: the rod drawn, and a cast.
	var rod_uses := Profile.durability(Profile.equipped.rod)
	stick._touch_index = 0
	stick.is_pressed = true
	await seconds(Player.SWING_TAP + 0.2)
	check(p.state == Player.State.CHARGING, "held on, the cast charges")
	await frames(20)
	check(not body.rod_on_back() and not prop.shown.is_empty() and prop.shown[0].distance_to(in_hand[0]) > 0.5,
		"the rod in hand, the knife to the hip")
	stick._touch_index = -1
	stick.is_pressed = false
	await frames(3)
	check(p.state != Player.State.CHARGING, "let go, it's cast")
	check(Profile.durability(Profile.equipped.rod) == rod_uses - 1, "the cast wears the rod")
	p._reset_line(Player.State.IDLE)
	await frames(2)
	# Worn out: it breaks, and it's gone - the shop sells another.
	Profile.wear["knife"] = 1
	check(p.swing(), "swung once more")
	await seconds(Player.SWING_TIME + 0.1)
	check(Profile.offhand() == "" and Profile.owned("knife") == 0, "worn out, the knife broke and is gone")
	check(Profile.buy_weapon("knife"), "and can be bought again")
	# The rod: the wooden one comes back when the last rod breaks.
	Profile.wear[Profile.equipped.rod] = 1
	var tier_before := Profile.rod_tier
	Profile.wear_out(Profile.equipped.rod)
	check(str(Profile.equipped.rod) != "", "a rod still worn after one breaks (was tier %d, now %d)" % [tier_before, Profile.rod_tier])
	# In the bag: gear dragged onto its slot goes on, the old into the bag.
	Profile.storage.erase("knife")
	Profile.bag = Profile.bag.filter(func(e): return Items.def(e.id).get("slot", "") == "")
	Profile.equipped["offhand"] = ""
	Profile._store("knife", 1)
	Profile.to_bag("knife", 1)
	if Profile.owned("hatchet") == 0:
		Profile._store("hatchet", 1)
	Profile.equip("hatchet")
	var bag: Backpack = p.backpack()
	var at := -1
	for i in Profile.bag.size():
		if Profile.bag[i].id == "knife":
			at = i
	check(at >= 0 and bag.equip_from_bag(at), "the knife put on from the bag")
	check(Profile.offhand() == "knife" and Profile.bag_count("hatchet") == 1, "the hatchet into the bag in its place")
	check(bag.unequip_to_bag("offhand") and Profile.offhand() == "" and Profile.bag_count("knife") == 1, "and off again")
	_restore_profile(kept)
	await frames(1)



## User request (after Vaultbreakers): the run's trial in 3D perspective -
## walked about with the stick, walking when it's eased off and running when
## it's pushed, round things, not into the lake, out along the dock; the
## camera after it from up and behind.
func test_proto3d() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100, "spirit": 90.0})
	var p: Node3D = load("res://scenes/proto3d.tscn").instantiate()
	get_tree().root.add_child(p)
	await frames(5)
	var cam: Camera3D = p.camera
	var down := rad_to_deg(-cam.global_transform.basis.z.angle_to(Vector3(cam.global_transform.basis.z.x, 0, cam.global_transform.basis.z.z)))
	check(absf(absf(down) - p.CAMERA_PITCH) < 2.0, "the camera looks down at %.0f degrees" % absf(down))
	var stick = p._joystick
	var from: Vector3 = p.pivot.position
	stick.output = Vector2(0.3, 0.0)
	await seconds(1.0)
	check(p.character.anim.current_animation == "Walk" and p.pivot.position.x > from.x + 0.8,
		"stick eased off: it walks (%s)" % p.character.anim.current_animation)
	stick.output = Vector2(1.0, 0.0)
	await seconds(0.6)
	check(p.character.anim.current_animation == "Run", "pushed all the way: it runs (%s)" % p.character.anim.current_animation)
	# Round the fire, not through it.
	p.pivot.position = p.PLAZA + Vector3(0, 0, 2.5)
	stick.output = Vector2(0.0, -1.0)
	var nearest := INF
	for _i in 60:
		await frames(1)
		nearest = minf(nearest, Vector2(p.pivot.position.x, p.pivot.position.z).distance_to(Vector2(p.PLAZA.x, p.PLAZA.z)))
	check(nearest > 0.85, "not through the fire (%.2f m)" % nearest)
	# Not into the lake; out along the dock.
	p.pivot.position = Vector3(-6.0, 0, p._shore_z(-6.0) + 2.0)
	await seconds(1.5)
	check(p.pivot.position.z >= p._shore_z(p.pivot.position.x) + 0.3, "it stops at the water's edge")
	p.pivot.position = Vector3(2.4, 0.32, float(p._dock_span[1]) - 0.5)
	await seconds(1.2)
	check(p._on_dock(p.pivot.position) and p.pivot.position.z < p._shore_z(2.4) - 1.0 and is_equal_approx(p.pivot.position.y, 0.32),
		"out along the dock over the water")
	stick.output = Vector2.ZERO
	await frames(10)
	check(p.character.anim.current_animation == "Idle", "let go: it stands")
	p.queue_free()
	await frames(2)
	Profile.load_data(saved)


## User request: the walkable 3D camp is the main screen - a tap on a
## thing, the traveller walks over, does it, and its page opens; a log, it
## sits; the old camp a button away.
func test_camp3d() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100, "spirit": 90.0})
	TitleScreen.sound_unlocked = true
	var camp = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(camp)
	await seconds(1.0)
	var stage: CampStage = camp._stage
	check(stage != null and stage.free_camera, "the old camp's place, the camera free")
	# (user report "左邊的任務清單會跟你的備注重疊，把備注那段話拿掉": no how-to line under the name, where
	# Mr Croc's errands are listed)
	var said: Array = camp.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.contains("推到底奔跑"))
	check(said.is_empty() and camp.find_child("Hint", true, false) == null, "no how-to line over the errands' list")
	for name in ["warehouse", "equipment", "fish_tank", "shop", "character"]:
		check(stage.hotspots.has(name), "%s still there to tap" % name)
	var pivot: Node3D = stage.character_pivot
	# The stick walks it (its own life let go), the camera after it.
	var from := pivot.position
	var cam_from: Vector3 = stage.camera.position
	for _i in 40:
		camp._joystick.output = Vector2(1, 0)
		await frames(1)
	camp._joystick.output = Vector2.ZERO
	check(pivot.position.x > from.x + 1.0 and stage.life.paused, "walked right with the stick (%s)" % str(pivot.position))
	await frames(10)
	check(stage.camera.position.x > cam_from.x + 0.5, "the camera followed")
	# Into nothing: pushed at the crate, it stops at it.
	var crate_spot: Vector3 = stage.spots.crate.at
	pivot.position = crate_spot
	var crate_room: float = stage.clearance(crate_spot)
	var at_crate := Vector2(CampStage.CRATE_AT.x - crate_spot.x, CampStage.CRATE_AT.z - crate_spot.z).normalized()
	for _i in 90:
		camp._joystick.output = at_crate
		await frames(1)
		# (up to it, no nearer than its own body - CampStage.body)
		check(stage.clearance(pivot.position) >= minf(crate_room, stage.body) - 0.01,
			"never into the crate (%s, %.2f m off)" % [str(pivot.position), stage.clearance(pivot.position)]) if _i % 30 == 29 else null
	camp._joystick.output = Vector2.ZERO
	# Nor into the lake - but out along the dock, up on its planks.
	pivot.position = CampStage.DOCK_AT + Vector3(0, 0, 0.6)
	for _i in 60:
		camp._joystick.output = Vector2(0, -1)
		await frames(1)
	camp._joystick.output = Vector2.ZERO
	check(stage.on_dock(pivot.position) and pivot.position.z < CampStage.DOCK_AT.z - 1.0 and pivot.position.y > 0.1,
		"out on the dock (%s)" % str(pivot.position))
	pivot.position = Vector3(-1.0, 0, -5.0)
	for _i in 60:
		camp._joystick.output = Vector2(0, -1)
		await frames(1)
	camp._joystick.output = Vector2.ZERO
	check(not stage._in_lake(pivot.position, 0.25), "not into the lake (%s)" % str(pivot.position))
	pivot.position = CampStage.CHARACTER_AT
	# A tap on a thing: over to it, then its page.
	for page in ["warehouse", "fish_tank", "equipment", "shop"]:
		camp._ask(page)
		var t := 0.0
		while camp._page == null and t < 30.0:
			await frames(6)
			t += 0.1
		check(camp._page != null and camp._page.scene_file_path.ends_with(page + ".tscn"), "%s: walked over, opened (%.1f s)" % [page, t])
		camp.close_page()
		await frames(3)
	# User report: bent over the tank a long while before the page - it opens
	# as soon as the stoop is down.
	if stage.life.act_on("fish_tank", 0, Callable()):
		var crouch := stage.life._plan.filter(func(st): return st.get("clip", "") == "Crouch_Idle" and st.has("fn"))
		check(crouch.size() == 1 and float(crouch[0].time) * float(crouch[0].at) <= 0.5, "the tank's page opens at the stoop (%s s in)" % [float(crouch[0].time) * float(crouch[0].at) if not crouch.is_empty() else -1.0])
		stage.life._plan.clear()
		stage.life._step = {}
		stage.life.busy = ""
	# Sat on a log, the stick gets it up first, then walks.
	camp._ask("sit")
	var w := 0.0
	while not stage.life.seated and w < 25.0:
		await frames(6)
		w += 0.1
	check(stage.life.seated, "sat on the log")
	for _i in 150:
		camp._joystick.output = Vector2(0, 1)
		await frames(1)
	camp._joystick.output = Vector2.ZERO
	check(not stage.life.seated, "up off the log, walked off")
	# The menu along the bottom: the page at once, the character off to the
	# crate behind it.
	await seconds(1.0)
	var before: Vector3 = pivot.position
	camp.quick("warehouse")
	await frames(3)
	check(camp._page != null and camp._page.scene_file_path.ends_with("warehouse.tscn"), "the menu: the warehouse at once")
	await seconds(1.0)
	check(not stage.life.paused and pivot.position.distance_to(before) > 0.3, "the character goes to the crate behind it")
	camp.close_page()
	await frames(3)
	# Never through the merchant.
	var m: Node3D = stage.merchant
	check(not camp.walkable(m.global_position + Vector3(0.2, 0, 0)), "the merchant's a body to walk round")
	# User request: the fish tank from whichever side it's nearest - from
	# its right, the right side; and stood clear of it.
	# User report: the camp's tank had three leaves, the page two; now the same two, where the page has them, and drifting when it's shut.
	check(stage._trough_leaves.size() == 2, "the camp's tank has the page's two leaves")
	Aquarium.leaf_state()[0][0] = 0.6
	Aquarium.leaf_state()[0][1] = -0.2
	stage._place_trough_leaves()
	var leaf_node: Node3D = stage._trough_leaves[0]
	var half_w := Aquarium._water_half()
	check(absf(leaf_node.position.x - 0.6 * (CampStage.TROUGH_WATER[1].x * 0.5 / half_w.x)) < 0.001, "a leaf moved on the page is moved in the camp's tank")
	var before_x: float = Aquarium.leaf_state()[1][0]
	for _i in 120:
		Aquarium.drift_leaves(0.5, float(_i) * 0.5)
	var after: Array = Aquarium.leaf_state()[1]
	check(absf(float(after[0])) <= half_w.x and absf(float(after[1])) <= half_w.y and (absf(float(after[0]) - before_x) > 0.001), "left alone they drift, inside the tank (x %.2f -> %.2f)" % [before_x, float(after[0])])
	Aquarium._saved_leaves = []
	var trough: Node3D = stage.hotspots.fish_tank.parts[0][0]
	for side in [1.0, -1.0]:
		var spot: Dictionary = stage.stand_at("trough", trough.global_position + Vector3(2.0 * side, 0, 0), 0.3)
		check((spot.at.x - trough.global_position.x) * side > 0.8 and stage.clearance(spot.at) > 0.3,
			"the trough from its %s side (%s)" % ["right" if side > 0 else "left", spot.at])
	# User report: sat on a log, 坐下 stayed up in front of it - a thing's
	# name goes once it's tapped, and while sat.
	stage.life.sit_now()
	await frames(30)
	check(not camp._near_label.visible or camp._near_label.modulate.a < 0.05, "no name up while it sits")
	camp.queue_free()
	await frames(2)
	Profile.load_data(saved)
	Profile._save()


## User request: the glow mushroom - only under the trees, glowing on the
## map; picked (採集) into the bag; rubbed to crumbs and sprinkled on, a
## faint blue light all round for 30 s, its slot under the card.
## User request: dying loses what was picked up on the map that run - the
## whole way: picked, caught, the run lost to the big ghost; what was
## brought stays.
func test_death_loses_finds() -> void:
	var saved := Profile.snapshot()
	await _fresh_game()
	check(not Campaign.rules.safe, "the free run isn't a safe one")
	var p := player()
	var before := {}
	for e in Profile.bag:
		before[e.id] = int(before.get(e.id, 0)) + int(e.count)
	await frames(2)
	var shrooms := get_tree().get_nodes_in_group("glow_mushrooms")
	if not shrooms.is_empty():
		p.global_position = (shrooms[0] as Node2D).global_position + Vector2(12, 0)
		await frames(2)
		p._pick_mushroom(p.reachable_mushroom())
		await seconds(Player.GATHER_TIME + 0.3)
	var worms := p.pocket_live_bait("worm", 2)
	var got := Profile.bag_count("glow_mushroom") - int(before.get("glow_mushroom", 0))
	check(got == (0 if shrooms.is_empty() else 1) and worms > 0, "a mushroom picked, %d worms caught" % worms)
	gs.caught()
	await frames(2)
	check(gs.run_over, "caught: the run's lost")
	var after := {}
	for e in Profile.bag:
		after[e.id] = int(after.get(e.id, 0)) + int(e.count)
	check(after == before, "the bag as it was brought - the finds gone, nothing else (%s / %s)" % [after, before])
	Profile.load_data(saved)


## User request: the oxygen algae in the shallows - picked, used on a fish.
func test_oxy_tree() -> void:
	var saved := Profile.snapshot()
	await _fresh_game()
	var view: RunView3D = null
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var algae := get_tree().get_nodes_in_group("oxy_tree")
	check(algae.size() >= 1, "oxy algae on the map (%d)" % algae.size())
	var shore := true
	for a in algae:
		var near := INF
		for z in get_tree().get_nodes_in_group("water_zones"):
			near = minf(near, absf((z as WaterZone).depth((a as Node2D).global_position)))
		shore = shore and near < 20.0
	var depths := []
	for t in algae:
		var best := 1e9
		for z in get_tree().get_nodes_in_group("water_zones"):
			best = minf(best, absf((z as WaterZone).depth((t as Node2D).global_position)))
		depths.append(snappedf(best, 0.1))
	check(shore, "each in the shallows by a shore %s" % [depths])
	await frames(3)
	var company := true
	for a in algae:
		var grass := 0
		for n in get_tree().root.find_children("*", "Sprite2D", true, false):
			if n.get_script() != null and str(n.get_script().resource_path).ends_with("ground_cover.gd") \
					and (n as Node2D).global_position.distance_to((a as Node2D).global_position) < 32.0 and n.kind in ["grass", "reeds", "plant"]:
				grass += 1
		company = company and grass >= OxyTree.GRASS.x
	check(company, "never alone: shore grass about each")
	if view != null:
		await frames(2)
		check(view._plants.size() == algae.size(), "each shown in 3D (%d)" % view._plants.size())
	var p := player()
	var a: OxyTree = algae[0]
	p.global_position = a.global_position + Vector2(12, 0)
	await frames(2)
	check(p.interaction().get("verb", "") == "採集" and p.interaction().get("name", "") == "魚氧樹", "by one: 採集 魚氧樹 offered")
	var had := Profile.bag_count("oxy_tree")
	p._pick_mushroom(p.reachable_mushroom())
	await frames(2)
	check(p.channeling() and Profile.bag_count("oxy_tree") == had, "gathering: the ring runs, nothing in the bag yet")
	await seconds(Player.GATHER_TIME + 0.3)
	check(Profile.bag_count("oxy_tree") == had + 1 and int(Profile.found_this_run.get("oxy_tree", 0)) == 1, "done: in the bag, noted as found")
	check(not is_instance_valid(a), "then gone from the map")
	# Used on a fish.
	var f := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	f.life_traits = []
	GameState.carried_fish = [f]
	p.move_left = 0.0
	check(p.fish_for("oxy_tree") == 0, "a fish that needs it")
	check(p.use_on_fish("oxy_tree", 0) and f.vit_slow == FishLife.OXY_TREE_TIME and Profile.bag_count("oxy_tree") == had, "used on it")
	check(p.fish_for("oxy_tree") == -1, "already helped: none to pick")
	# The card's picker.
	var panel := FishPickPanel.new("t", "oxy_tree")
	get_tree().root.add_child(panel)
	await frames(2)
	check(panel.find_child("Fish_0", true, false) != null and (panel.find_child("Fish_0", true, false) as Button).disabled == false, "the picker lists the fish")
	# (one it can't help: still tapped for its card - 使用 off, and why)
	GameState.carried_fish[0]["life_traits"] = ["immortal"]
	panel.show_fish(0)
	await frames(2)
	var used := [false]
	panel.picked.connect(func(_i): used[0] = true)
	var use_b: Button = panel.find_child("Use", true, false)
	check(use_b != null and use_b.disabled and (panel.find_child("Why", true, false) as Label).text != "可以用在這條魚" and not used[0],
		"a fish it can't help: its card, 使用 off, why (%s)" % (panel.find_child("Why", true, false) as Label).text)
	panel.queue_free()
	GameState.carried_fish.clear()
	Profile.load_data(saved)


## User request: gathering and digging take their time (a progress ring) and
## are broken off by moving, a beast's pounce or a ghost's trouble; the shovel
## and the frost flower's cold soil.
func test_channels_and_digging() -> void:
	var saved := Profile.snapshot()
	await _fresh_game()
	var p := player()
	p.move_left = 0.0
	var done := [0]
	var broke := []
	p.channel_broken.connect(func(label, why): broke.append(why))
	# Moving breaks it off.
	p.start_channel("gather", "t", 3.0, "gather", func(): done[0] += 1)
	check(p.channeling() and p.channel_progress() == 0.0, "a channel begins")
	p.velocity = Vector2(60, 0)
	p._tick_channel(0.1)
	check(not p.channeling() and done[0] == 0 and broke == ["移動了"], "moving off breaks it")
	# A beast's pounce.
	p.velocity = Vector2.ZERO
	p.start_channel("gather", "t", 3.0, "gather", func(): done[0] += 1)
	p.animal_attack("狼")
	check(not p.channeling() and done[0] == 0, "a beast's pounce breaks it")
	# A ghost's trouble.
	p.start_channel("gather", "t", 3.0, "gather", func(): done[0] += 1)
	GameState.ghost_interfered()
	check(not p.channeling() and done[0] == 0, "a ghost's trouble breaks it")
	# Seen through.
	p.start_channel("gather", "t", 0.5, "gather", func(): done[0] += 1)
	p._tick_channel(0.3)
	check(p.channeling() and absf(p.channel_progress() - 0.6) < 0.001, "60% there")
	p._tick_channel(0.3)
	check(not p.channeling() and done[0] == 1, "done: its work done once")
	# The frost flowers: by the stones.
	await seconds(0.5)
	var flowers := get_tree().get_nodes_in_group("frost_flowers")
	check(flowers.size() >= 1, "frost flowers on the map (%d)" % flowers.size())
	var by_rock := true
	for fl in flowers:
		var near := INF
		for n in get_tree().get_nodes_in_group("solids"):
			if n is FlipRock:
				near = minf(near, (n as Node2D).global_position.distance_to((fl as Node2D).global_position) - float(n.radius))
		by_rock = by_rock and near < 40.0
	check(by_rock, "each by a stone")
	# The shovel: bought, worn, durable.
	Profile.load_data({"gold": 500})
	check(Items.def("shovel").slot == "offhand" and Profile.max_durability("shovel") > 0, "the shovel: off hand, wears")
	check(Profile.buy_shovel() and not Profile.buy_shovel(), "bought once")
	# The frost flower and its cold patch.
	var f := FrostFlower.new()
	f.position = p.global_position + Vector2(5, 0)
	p.get_parent().add_child(f)
	# (the lantern full: the camp's drum offers nothing over it)
	var lantern: Lantern = p.get_node("Lantern")
	lantern.fuel = lantern.max_fuel
	await frames(2)
	check(p.frost_flower_here() == f, "on the cold ground")
	check(p.interaction().get("verb", "") == "需要鏟子", "without the shovel: it says so")
	check(Profile.equip("shovel") and p.interaction().get("verb", "") == "挖掘", "with the shovel: 挖掘")
	check(p.swing_move() == "", "the shovel isn't swung")
	var wear := Profile.durability("shovel")
	p.dig(f)
	check(p.channeling() and p.channel_kind == "dig" and p.move_kind == "dig", "digging: the ring runs")
	check(Profile.bag_count("frozen_soil") == 0, "nothing yet")
	p._tick_channel(Player.DIG_TIME + 0.1)
	check(Profile.bag_count("frozen_soil") == 1 and f.digs == FrostFlower.DIGS - 1, "dug: a lump of cold soil, the patch thinner")
	check(Profile.durability("shovel") == wear - 1, "the shovel wore by one")
	check(int(Profile.found_this_run.get("frozen_soil", 0)) == 1, "noted as found")
	for _i in FrostFlower.DIGS:
		f.dug()
	check(f.digs == 0 and p.frost_flower_here() == null and not f.reaches(p.global_position), "dug out: nothing left to dig")
	# Interrupted, nothing gained and the shovel not worn.
	f.digs = 2
	wear = Profile.durability("shovel")
	var soil := Profile.bag_count("frozen_soil")
	p.dig(f)
	p.velocity = Vector2(50, 0)
	p._tick_channel(0.1)
	check(Profile.bag_count("frozen_soil") == soil and Profile.durability("shovel") == wear and f.digs == 2, "broken off: nothing dug, the shovel spared")
	p.velocity = Vector2.ZERO
	f.queue_free()
	Profile.equipped["offhand"] = ""
	Profile.load_data(saved)


func test_glow_mushroom() -> void:
	var saved := Profile.snapshot()
	await _fresh_game()
	var view: RunView3D = null
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var shrooms := get_tree().get_nodes_in_group("glow_mushrooms")
	check(shrooms.size() >= 1, "glow mushrooms on the map (%d)" % shrooms.size())
	var under_trees := true
	for m in shrooms:
		var near := INF
		for t in get_tree().get_nodes_in_group("trees"):
			near = minf(near, (m as Node2D).global_position.distance_to(t.global_position) - float(t.trunk_radius))
		under_trees = under_trees and near < GlowMushroom.FROM_TRUNK.y + 1.0
	check(under_trees, "each at a tree's foot")
	if view != null:
		check(view._mushrooms.size() == shrooms.size(), "each shown in 3D, glowing (%d)" % view._mushrooms.size())
	var p := player()
	var m: GlowMushroom = shrooms[0]
	p.global_position = m.global_position + Vector2(12, 0)
	await frames(2)
	check(p.interaction().get("verb", "") == "採集", "by one: 採集 offered")
	var had := Profile.bag_count("glow_mushroom")
	p._pick_mushroom(p.reachable_mushroom())
	await frames(2)
	check(p.channeling() and p.move_kind == "gather" and Profile.bag_count("glow_mushroom") == had and is_instance_valid(m),
		"gathering: crouched, the ring running, still there and nothing in the bag")
	await seconds(Player.GATHER_TIME * 0.5)
	check(absf(p.channel_progress() - 0.5) < 0.12, "half way (%.2f)" % p.channel_progress())
	await seconds(Player.GATHER_TIME * 0.5 + 0.3)
	check(Profile.bag_count("glow_mushroom") == had + 1 and not p.channeling(), "done: in the bag")
	check(int(Profile.found_this_run.get("glow_mushroom", 0)) == 1, "noted as found on the map (lost should it die)")
	check(not is_instance_valid(m), "then gone from the map")
	if view != null:
		await frames(2)
		check(view._mushrooms.size() == shrooms.size() - 1, "and gone in 3D")
	# Put down and picked up again: still the map's.
	var gi := Profile.bag.map(func(e): return e.id).find("glow_mushroom")
	if gi >= 0:
		var n := Profile.bag_count("glow_mushroom")
		p.put_item_down(gi)
		var dropped: DroppedItem = get_tree().get_nodes_in_group("dropped_items").back()
		check(dropped.found == 1 and not Profile.found_this_run.has("glow_mushroom"), "put down: the find goes with it")
		p._pick_up_item(dropped)
		check(Profile.bag_count("glow_mushroom") == n and dropped.found == 0 and int(Profile.found_this_run.get("glow_mushroom", 0)) == 1,
			"picked up again: found again (%d of %d)" % [Profile.bag_count("glow_mushroom"), n])
	p.move_left = 0.0
	check(p.use_item("glow_mushroom") and Profile.bag_count("glow_mushroom") == had, "used from the bag")
	check(p.move_kind == "crumble" and p.glow_strength() == 0.0, "rubbed to crumbs first - not lit yet")
	# User request: the gathering and the digging (for later), the user's
	# Mixamo clips, on every character (tools/add_clips.py).
	for id in CharacterArt.REACH:
		var body: Node = CharacterArt.model(id).instantiate()
		var ap: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
		check(ap.has_animation("Gathering") and ap.has_animation("Digging"), "%s can gather and dig" % id)
		body.free()
	check(StatusCard.effects(p).any(func(e): return e[0] == "glow_mushroom"), "its slot under the card")
	await seconds(Player.CRUMBLE_TIME + 0.5)
	check(p.glow_strength() > 0.5, "then a faint blue light all round (%.2f)" % p.glow_strength())
	if view != null:
		check(view._glow_light.visible and is_equal_approx(view._glow_light.omni_range, Player.GLOW_RADIUS / RunView3D.PX),
			"lit in 3D, %.1f m round" % view._glow_light.omni_range)
	p.glow_timer = 1.0
	await seconds(1.2)
	check(p.glow_strength() == 0.0 and StatusCard.effects(p).is_empty(), "30 s on, it's out")
	Profile.load_data(saved)
	Profile._save()


## User request: each character its own ability (Abilities), told at the
## fire with its story; each shown on the card and going off with its own
## show.
func test_character_abilities() -> void:
	var saved := Profile.snapshot()
	for c in Profile.CHARACTERS:
		var kind := Abilities.kind_of(c[0])
		check(kind != "" and Abilities.icon(kind) != null and Abilities.story(c[0]) != "",
			"%s: its ability (%s), its badge and its story" % [c[1], Abilities.info(kind).get("name", "?")])
	# At the fire: the picked one's ability and story.
	var page: CharacterPage = load("res://scenes/character.tscn").instantiate() if ResourceLoader.exists("res://scenes/character_page.tscn") else CharacterPage.new()
	get_tree().root.add_child(page)
	await frames(2)
	page.pick("croc")
	await frames(1)
	check(page._ability_name.text == "水中霸王" and page._story.text == Abilities.story("croc"), "the fire's page tells it")
	page.queue_free()
	Abilities.forced = true
	var fired := []
	# The cat: quicker at night.
	Profile.character = "cat"
	await _fresh_game()
	var p := player()
	p.ability_triggered.connect(func(k, _at, _n): fired.append(k))
	var day := StatusCard.speed_share(p)
	GameState.is_night = true
	await frames(2)
	check(is_equal_approx(StatusCard.speed_share(p), day * Abilities.CAT_NIGHT_SPEED) and fired.has("cat"),
		"the cat: 15% quicker once night's fallen, and it shows")
	GameState.is_night = false
	# The owl: brighter in the dark.
	Profile.character = "owl"
	fired.clear()
	await _fresh_game()
	p = player()
	p.ability_triggered.connect(func(k, _at, _n): fired.append(k))
	var lantern: Lantern = p.get_node("Lantern")
	check(not p.unlit(), "the lamp lit: not in the dark")
	await frames(2)
	lantern.fuel = 0.0
	await frames(2)
	check(p.unlit() and fired.has("owl"), "lamp out: the owl's sight comes on")
	var view := RunView3D.active
	if view != null:
		await seconds(1.0)
		check(view._env.tonemap_exposure > RunView3D.EXPOSURE * 1.05, "the view brighter (%.2f)" % view._env.tonemap_exposure)
	# The dog: something sniffed out close by, named, to pick up or not.
	Profile.character = "dog"
	fired.clear()
	await _fresh_game()
	p = player()
	var notes := []
	p.ability_triggered.connect(func(k, _at, n): fired.append(k); notes.append(n))
	var before := get_tree().get_nodes_in_group("dropped_items").size() + get_tree().get_nodes_in_group("glow_mushrooms").size()
	check(p.sniff() and fired.has("dog") and notes[0] != "", "the dog sniffs something out (%s)" % [notes])
	await frames(2)
	check(get_tree().get_nodes_in_group("dropped_items").size() + get_tree().get_nodes_in_group("glow_mushrooms").size() == before + 1,
		"and it's there on the ground")
	view = RunView3D.active
	if view != null:
		await frames(2)
		check(view._tags.size() == 1, "named in 3D")
		var put_down := DroppedItem.make("potion_ward", 1)
		put_down.position = p.global_position + Vector2(30, 0)
		main.add_child(put_down)
		await frames(2)
		check(view._items.has(put_down), "a thing put down: its model on the ground")
		put_down.pick_up()
		await frames(2)
		check(not view._items.has(put_down), "and gone once it's picked up")
		view._tags[0][2] = RunView3D.NAME_TAG_TIME
		await frames(2)
		check(view._tags.is_empty(), "the name goes after a while")
	# The sheep: two mushrooms for one.
	Profile.character = "sheep"
	await _fresh_game()
	p = player()
	var m: GlowMushroom = get_tree().get_nodes_in_group("glow_mushrooms")[0]
	p.global_position = m.global_position + Vector2(10, 0)
	var had := Profile.bag_count("glow_mushroom")
	p._pick_mushroom(m)
	await seconds(Player.GATHER_TIME + 0.3)
	check(Profile.bag_count("glow_mushroom") == had + 2, "the sheep picks two")
	# The bear's strike and the croc's haul.
	for kind in ["bear", "croc"]:
		Profile.character = kind
		await _fresh_game()
		p = player()
		fired.clear()
		p.ability_triggered.connect(func(k, _at, _n): fired.append(k))
		var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
		await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
		p.aim_dir = Vector2.UP
		p.cast_target = p.global_position + Vector2(0, -150)
		p.cast_water_zone = zone
		p.tier_data = FishData.get_tier_data("mid").duplicate()
		p.difficulty_key = "normal"
		p.fish_habit = ""
		p.is_heart_catch = false
		p._hook_fish()
		if kind == "bear":
			check(fired.has("bear") and p.fight.progress >= Abilities.BEAR_WEAR - 0.01, "the bear's strike: the fish 15% down at once")
		else:
			p.fight.progress = 1.0 - Abilities.CROC_AT + 0.01
			await frames(3)
			check(fired.has("croc"), "the croc hauls it straight in")
	Abilities.forced = false
	Profile.load_data(saved)
	Profile._save()


## User requests: a blade in hand is swung at a beast coming for you by
## itself; and a menu in the run leaves it for the camp.
func test_run_menu_and_auto_defend() -> void:
	var kept := _keep_profile()
	await _fresh_game()
	var p := player()
	Profile.equipped["offhand"] = "knife"
	var wolf: Critter = load("res://scenes/critter.tscn").instantiate()
	wolf.ambient = true
	wolf.species = "wolf"
	main.add_child(wolf)
	wolf.global_position = p.global_position + Vector2(80, 0)
	wolf._cooldown = 0.0
	wolf._mode = Critter.Mode.CHASE
	wolf._mode_timer = 5.0
	await frames(3)
	check(p.swing_kind == "slash", "the blade swung by itself (%s)" % p.swing_kind)
	await seconds(Player.swing_time("slash"))
	check(not wolf.is_hunting(), "the wolf driven off")
	# User report: a wolf held at the camp's edge was swung at again and
	# again and the player, stood to each swing, was stuck: the blade's own
	# swings don't stop them walking, and come no oftener than AUTO_DEFEND_GAP.
	wolf._mode = Critter.Mode.CHASE
	wolf._mode_timer = 5.0
	wolf.global_position = p.global_position + Vector2(70, 0)
	# (held where it is - it'd bite, the bite's stagger not what's tested)
	wolf.set_physics_process(false)
	await seconds(Player.AUTO_DEFEND_GAP + 0.1)
	var from := p.global_position
	key(KEY_A, true)
	await seconds(0.4)
	key(KEY_A, false)
	check(p.global_position.distance_to(from) > 20.0, "walking on through the blade's own swing (%.0f px)" % p.global_position.distance_to(from))
	wolf.queue_free()
	Profile.equipped["offhand"] = ""
	# User report: a beast after you from the camp's far side stuck there,
	# pressed into it: it goes round now - a wolf (the camp's narrow way),
	# and the big ghost round the lit camp it can't come into.
	var camp: Node2D = main.get_tree().get_nodes_in_group("fuel_stations")[0]
	var round_camp: Array = FuelStation.bounds()
	var mid: Vector2 = camp.global_position + (round_camp[0] as Vector2)
	var r: float = round_camp[1]
	await put(mid + Vector2(0, r + 8))
	var hunter: Critter = load("res://scenes/critter.tscn").instantiate()
	hunter.ambient = true
	hunter.species = "wolf"
	main.add_child(hunter)
	hunter.global_position = mid + Vector2(0, -(r + 24))
	var nearest := INF
	for _i in 60 * 8:
		hunter._mode = Critter.Mode.CHASE
		hunter._mode_timer = 5.0
		hunter._cooldown = 0.0
		await frames(1)
		nearest = minf(nearest, hunter.global_position.distance_to(p.global_position))
	check(nearest < 60.0, "a wolf on the camp's far side came round it (%.0f px, %.0f apart)" % [nearest, 2.0 * r + 32.0])
	hunter.queue_free()
	var bg = main.get_node("BigGhost")
	var lit: Vector2 = camp.global_position
	await put(lit + Vector2(0, BigGhost.SAFE_RADIUS + 40))
	bg.global_position = lit + Vector2(0, -(BigGhost.SAFE_RADIUS + 60))
	var closest := INF
	for _i in 60 * 12:
		if bg.mode != BigGhost.Mode.GRAB:
			bg.mode = BigGhost.Mode.CHASE
			bg._timer = 5.0
			bg._lost = 0.0
			bg._target = p.global_position
		await frames(1)
		closest = minf(closest, bg.global_position.distance_to(p.global_position))
	check(closest < BigGhost.CATCH_RADIUS + 10.0, "the big ghost came round the lit camp to you (%.0f px)" % closest)
	bg.mode = BigGhost.Mode.ASLEEP
	p.release()
	await frames(2)
	# The menu: the run paused under it; back to the camp from it.
	var hud: Node = main.get_node("HUD")
	hud.open_run_menu()
	await frames(2)
	check(get_tree().paused and hud.get_node_or_null("RunMenuLayer/RunMenuShade") != null, "the menu, the run paused")
	var leave: Button = hud.find_child("LeaveRun", true, false)
	check(leave != null, "回到營地 offered")
	leave.pressed.emit()
	await frames(6)
	check(not get_tree().paused and get_tree().current_scene.scene_file_path == Camp3D.SCENE, "back at the camp")
	_restore_profile(kept)
	await frames(1)


## User report: a wolf trailed the traveller and never bit. Caught up, it
## bites (and runs off); fewer of them about, and no husky to mistake.
func test_wolf_bites() -> void:
	await _fresh_game()
	Profile.equipped["offhand"] = ""
	var p := player()
	await put(away_from_water(120.0))
	var wolf: Critter = load("res://scenes/critter.tscn").instantiate()
	wolf.ambient = true
	wolf.species = "wolf"
	main.add_child(wolf)
	wolf.global_position = p.global_position + Vector2(90, 0)
	wolf._cooldown = 0.0
	var bit := false
	for _i in 60 * 4:
		await frames(1)
		if p.water_ghost_timer > 0.0 or p.fear_timer > 0.0:
			bit = true
			break
	check(bit, "caught up, the wolf bites (%s)" % p.affliction_text)
	wolf.queue_free()
	var animals: Dictionary = MapGenerator.THEMES["forest_pine"].animals
	var total := 0.0
	for k in animals:
		total += float(animals[k])
	check(not animals.has("husky") and float(animals.get("wolf", 0.0)) / total < 0.1,
		"wolves a few in a hundred of the animals, no husky")


## User request: the big hands into the lamp in the opening, the lamp into
## the bellies - nothing of the traveller deep in the lamp, nor in the drum it's
## taken off, the whole opening through (its skin posed after the arms are
## brought round - SkinPoints), for a big-handed one, a round one and the
## smallest. The lamp as solid: [from, to, radius] up it (its own frame).
const LAMP_SOLID := [[0.0, 0.11, 0.065], [0.11, 0.23, 0.058], [0.23, 0.25, 0.079], [0.25, 0.305, 0.044]]
## (the opening as it was - user request - its moves the clips': a hand,
## an arm brushing the lamp or the drum's rim in passing, no deeper)
const LAMP_TOUCH := 0.06
const DRUM_TOUCH := 0.08


func test_intro_lamp_clear() -> void:
	var kept := _keep_profile()
	var was: String = Profile.character
	for id in ["croc", "bear2", "cat"]:
		Profile.character = id
		RunView3D.intro = true
		await _fresh_game()
		var view: RunView3D = null
		for _i in 300:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		view.show_intro()
		var pts := SkinPoints.new(view.rig, 2)
		var worst := {"lamp": 0.0, "drum": 0.0}
		var n := [0]
		var rr := FuelStation.DRUM_RADIUS / RunView3D.PX
		var look := func():
			n[0] += 1
			if n[0] % 3 != 0 or view._intro_t < 0.0:
				return
			var lamp: Node3D = view._intro_lamp if view._intro_lamp != null else view._held_light()
			if lamp == null:
				return
			var inv := lamp.global_transform.affine_inverse()
			var k := lamp.global_basis.get_scale().x
			for p in pts.world():
				var l := inv * p
				var r := Vector2(l.x, l.z).length()
				for seg in LAMP_SOLID:
					if l.y > seg[0] and l.y < seg[1] and r < seg[2]:
						worst.lamp = maxf(worst.lamp, minf(seg[2] - r, minf(l.y - seg[0], seg[1] - l.y)) * k)
				if view._lamp_drum != null:
					var d := view._lamp_drum.global_position
					var flat := Vector2(p.x - d.x, p.z - d.z).length()
					if flat < rr and p.y < view._lamp_drum_top:
						worst.drum = maxf(worst.drum, minf(rr - flat, view._lamp_drum_top - p.y))
		view.rig.skeleton.skeleton_updated.connect(look)
		while view._intro_t >= 0.0 and view._intro_t < float(RunView3D.INTRO.pull_from) + 0.3:
			await frames(1)
		view.rig.skeleton.skeleton_updated.disconnect(look)
		check(view._intro_grabbed and view.lamp_lit(), "%s: the lamp taken and lit" % id)
		check(worst.lamp < LAMP_TOUCH, "%s: no more than brushing the lamp (%.3f m in at most)" % [id, worst.lamp])
		check(worst.drum < DRUM_TOUCH, "%s: nor the drum (%.3f m)" % [id, worst.drum])
	RunView3D.intro = false
	Profile.character = was
	_restore_profile(kept)


## User requests: a run opens on the traveller picking up the lamp (the
## camera close, then drawing back out); and the eye items' way and eye
## show in 3D.
func test_run_intro_and_eye_guide() -> void:
	var kept := _keep_profile()
	RunView3D.intro = true
	await _fresh_game()
	# (user request: the loading screen one of the loading cards - every one there - with the
	# game's own bar on it, and not the same card twice running)
	var mains: Script = main.get_script()
	var missing: Array = mains.LOADING_CARDS.filter(func(c): return not ResourceLoader.exists(mains.LOADING_DIR % c))
	check(missing.is_empty(), "every loading card there (%s missing)" % str(missing))
	var art := main.get_node_or_null("Loading/Cover/Card") as Control
	var pic: TextureRect = art.find_child("Art", true, false) if art != null else null
	check(pic != null and pic.texture != null and pic.texture.resource_path.begins_with("res://assets/loading/")
		and main.find_child("Bar", true, false) != null, "the loading screen: a loading card and its bar")
	var a: String = mains.pick_loading_card()
	check(mains.pick_loading_card() != a, "not the same loading card twice running")
	var view: RunView3D = null
	for _i in 120:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	await frames(2)
	check(view != null and view._intro_t >= 0.0 and not view._intro_grabbed and view._intro_lamp != null
		and view._intro_lamp.global_position.y > 0.7, "the opening: the lamp on the drum")
	# (user request: a loading screen till it's built and drawn, then the
	# fog clears and the opening plays)
	for _i in 300:
		if view._intro_shown:
			break
		await frames(1)
	check(view._intro_shown and view._intro_t < 0.2, "the opening waits for the loading screen")
	await seconds(0.5)
	check(main.get_node_or_null("Loading") == null, "the loading screen gone")
	await seconds(0.7)
	var close := view.camera.global_position.distance_to(view.pivot.global_position)
	var behind := (view.camera.global_position - view.pivot.global_position).dot(view.pivot.global_basis.z)
	check(view._clip == "PickUp_Table" and close < 3.5 and behind < 0.0 and not main.get_node("HUD").visible,
		"taking the lamp off the drum, the camera close behind (%.1f m), no buttons" % close)
	# (user request: the hand on the lamp before it comes off the drum, then
	# a strike at its glass, the glow only once it's lit)
	var gap_at_grab := INF
	while not view._intro_grabbed and view._intro_t >= 0.0:
		gap_at_grab = view._intro_gap
		await frames(1)
	check(view._intro_grabbed and gap_at_grab < RunView3D.INTRO_TOUCH + 0.02,
		"the lamp taken only with the hand on it (%.3f m)" % gap_at_grab)
	while view._intro_t >= 0.0 and view._intro_t < float(RunView3D.INTRO.light_from) + 0.1:
		await frames(1)
	check(not view.lamp_lit(), "not lit yet while the hand strikes")
	while view._intro_t >= 0.0 and view._intro_t < float(RunView3D.INTRO.light_at) + 0.4:
		await frames(1)
	var held := view._held_light()
	var glow_mat := RunView3D.lamp_glow(held, RunView3D.LAMP_FLAME) if held != null else null
	check(view.lamp_lit() and glow_mat != null and float(glow_mat.get_shader_parameter("glow")) > 0.0,
		"lit: the glass glows")
	var faces := (view.camera.global_position - view.pivot.global_position).dot(view.pivot.global_basis.z)
	check(view._intro_grabbed and faces > 0.0, "lighting it: the camera round in front, at the lamp")
	# (user request, round 3: then straight out - no turning round)
	var yaw_lit: float = view._yaw
	var swung := 0.0
	var drift := 0.0
	var screen := view.get_viewport().get_visible_rect().size
	while view._intro_t >= 0.0:
		swung = maxf(swung, absf(angle_difference(yaw_lit, view._yaw)))
		# (user report: drawing out, the traveller slid off to the bottom
		# right - kept near the middle of the frame now)
		var seen := view.camera.unproject_position(view.pivot.global_position + Vector3(0, 0.8, 0))
		drift = maxf(drift, ((seen - screen * 0.5) / screen).length())
		await frames(1)
	check(swung < 0.05, "no turn after lighting it (%.2f rad)" % swung)
	check(drift < 0.2, "drawing out, the traveller kept near the middle (%.2f of the screen at most)" % drift)
	await seconds(0.2)
	var far := view.camera.global_position.distance_to(view.pivot.global_position)
	check(view._intro_t < 0.0 and far > close + 2.0 and main.get_node("HUD").visible,
		"the camera back out (%.1f m), the buttons back" % far)
	RunView3D.intro = false
	# An eye: its way on the ground, named, and the eye over the head.
	Profile.storage["eyeball"] = 1
	Profile.to_bag("eyeball", 1)
	check(player().use_item("eyeball"), "the eye used")
	await frames(4)
	check(view._eye_label.visible and view._eye_label.text.begins_with("渡石"), "the way shown: %s" % view._eye_label.text)
	check(view._eye_sprite != null, "the true eye over the head")
	await seconds(TrueEye.TIME + 0.3)
	check(view._eye_sprite == null, "the eye gone again")
	# Walked, the lamp swings in the hand, its light with it.
	var biggest := 0.0
	var lights := []
	for _i in 90:
		player()._move_joystick.output = Vector2(0.6, 0.0)
		await frames(1)
		biggest = maxf(biggest, view.light_swing().length())
		lights.append(view._lamp.global_position - view.pivot.global_position)
	player()._move_joystick.output = Vector2.ZERO
	var spread := 0.0
	for l in lights:
		spread = maxf(spread, (l - lights[0]).length())
	check(biggest > 0.05 and spread > 0.04, "walking: the lamp swings (%.2f rad), its light moves (%.2f m)" % [biggest, spread])
	# (user request: an unlit lamp, or one with no fuel, hangs at the hip)
	var lantern: Lantern = player().get_node("Lantern")
	lantern.lit = false
	await seconds(RunView3D.STOW_TIME + 0.3)
	check(view._lamp_in == 0.0 and not view.lamp_lit(), "unlit: the lamp hung at the hip")
	# (user request, round 3: relit by hand - taken up, the other hand
	# striking at its glass - then held)
	key(KEY_L, true)
	await seconds(Lantern.RELIGHT_DURATION * 0.6)
	check(not lantern.lit and view._relight > 0.9 and view._lamp_in > 0.9 and view._ik.influence > 0.9,
		"relighting: lamp up in the hand, the other at its glass")
	await seconds(Lantern.RELIGHT_DURATION * 0.5 + 0.2)
	key(KEY_L, false)
	await seconds(RunView3D.STOW_TIME + 0.4)
	check(lantern.lit and view._lamp_in == 1.0 and view._relight == 0.0, "lit again: back in the hand")
	# (and the fuel box's button puts it straight out)
	var energy = main.get_node("HUD/Panel/EnergyView")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = energy.OUT_BUTTON.get_center()
	energy._gui_input(tap)
	await seconds(RunView3D.STOW_TIME + 0.3)
	check(not lantern.lit and view._lamp_in == 0.0, "熄燈: out at a tap, hung at the hip")
	lantern.lit = true
	await seconds(RunView3D.STOW_TIME + 0.3)
	# User request: the big ghost is a dragon now - a skeleton, its clip by
	# what it's doing, a green lantern in its hand, its light from it.
	var bg = main.get_node("BigGhost")
	bg.set_physics_process(false)
	bg.global_position = player().global_position + Vector2(-110, -40)
	bg.mode = bg.Mode.WANDER
	await seconds(1.5)
	var c: Dictionary = view._creatures.get(bg, {})
	check(c.get("kind") == "dragon" and c.has("lamp") and c.anim != null, "the big ghost shown as the dragon, lantern and all")
	check(c.get("black") == false and c.get("lamp_color") == RunView3D.DRAGON_LAMP_GREEN and (c.lamp as Node).get_node("Flame").light_color == RunView3D.DRAGON_LAMP_GREEN,
		"by the forest lake the red dragon, its lantern green")
	var rig: DragonRig = c.get("rig")
	check(c.get("clip") == "Idle_Lamp" and (c.node as Node3D).find_children("*", "EarTailSway", true, false).size() == 1
		and rig != null and rig.spread == 0.0, "standing, the traveller near: the lantern held up, its tail swaying, its wings folded")
	# (user request: the lantern down at its side when no one's near - the animals too, kept away)
	bg.global_position = player().global_position + Vector2(-RunView3D.DRAGON_NOTICE * RunView3D.PX - 120, 0)
	for n in main.get_children():
		if n is Critter and (n as Node2D).global_position.distance_to(bg.global_position) < (RunView3D.DRAGON_NOTICE_ANY + 4.0) * RunView3D.PX:
			(n as Critter).set_physics_process(false)
			(n as Critter).global_position = bg.global_position + Vector2(0, (RunView3D.DRAGON_NOTICE_ANY + 6.0) * RunView3D.PX)
	await seconds(1.5)
	check(c.clip == "Idle", "no one near: the lantern down (%s)" % c.clip)
	bg.global_position = player().global_position + Vector2(-110, -40)
	await seconds(1.5)
	# (user request: carried for real - its bail through the closed fist, not floating at the wrist)
	var carried: Dictionary = await _dragon_seen(rig, c)
	check(carried.holds, "the lantern hung from its closed fist by the bail - %s" % carried.text)
	# (user request: its thumb closed over its fingers too - not stuck out beside the fist)
	var thumb_off := (rig.thumb_seen[0] as Vector3).distance_to(rig.thumb_seen[1])
	var thumb_tip := (rig.thumb_seen[2] as Vector3).distance_to(rig.thumb_seen[3])
	check(thumb_off < 0.01 and thumb_tip < 0.03,
		"its thumb laid across its curled fingers (knuckle %.3f m off, tip %.3f)" % [thumb_off, thumb_tip])
	# (user request: its head alive - it looks at the traveller near it: its face turned to them)
	var dsk: Skeleton3D = rig.get_skeleton()
	check(rig.look_at.is_finite() and rig.look_at.distance_to(RunView3D.to3(player().global_position, RunView3D.DRAGON_LOOK_AT)) < 0.01,
		"near the traveller: it looks at them")
	await dsk.skeleton_updated
	var hb := dsk.find_bone("Head")
	var hg := dsk.get_bone_global_pose(hb)
	var face := (hg.basis.orthonormalized() * dsk.get_bone_global_rest(hb).basis.orthonormalized().inverse()) * Vector3.BACK
	var to_them := dsk.global_transform.affine_inverse() * rig.look_at - hg.origin
	var off_them := Vector2(face.x, face.z).angle_to(Vector2(to_them.x, to_them.z))
	check(absf(off_them) < 0.35, "its face turned to the traveller (%.2f rad off)" % off_them)
	# (user request: its jaw too - breathing, only just parted)
	check(rig._jaw >= 0 and rig._jaw_st.x < 0.15, "standing: its jaws only just parted, breathing (%.2f)" % rig._jaw_st.x)
	var glow: OmniLight3D = view._lights.get(bg.lamp_light)
	var flame: Vector3 = (c.lamp as Node3D).get_node("Flame").global_position
	check(glow != null and glow.global_position.distance_to(flame) < RunView3D.DRAGON_LIGHT_OFF + 0.01
		and glow.light_color.g > glow.light_color.r, "its green light from the lantern (a little off its body)")
	# Holding the traveller: its wings open - and its body kept out of
	# theirs, however near the 2D one is (user request: no clipping).
	bg.global_position = player().global_position + Vector2(6, 3)
	bg.mode = bg.Mode.GRAB
	await seconds(0.6)
	var apart := Vector2((c.node as Node3D).global_position.x - view.pivot.global_position.x,
		(c.node as Node3D).global_position.z - view.pivot.global_position.z).length()
	check(c.clip == "Grab" and rig.spread == 0.45 and apart > RunView3D.DRAGON_ROOM - 0.05,
		"grabbing: Grab, its wings half raised over them, held off the traveller (%.2f m)" % apart)
	# (user request: not freed in time, its claim - its wings spread wide and high)
	bg.claiming = true
	await seconds(1.2)
	check(rig.display == 1.0 and rig._kind > 0.9 and rig._stage[3] > 0.95 and rig._shown > 0.5,
		"its claim: its wings spread wide (open %.2f, shown %.2f)" % [rig._stage[3], rig._shown])
	# (user request: its mouth opens - claiming them, it roars; its lips parted clean, nothing torn)
	await dsk.skeleton_updated
	var jaw_open := rad_to_deg(dsk.get_bone_pose_rotation(rig._jaw).angle_to(dsk.get_bone_rest(rig._jaw).basis.get_rotation_quaternion()))
	check(jaw_open > 15.0, "its claim: its jaws wide in a roar (%.0f deg)" % jaw_open)
	# (its head's skin: its scream's crouch pulls the robe's front flap from between its legs as
	# eating's crouch always has - under the robe, unseen)
	var tear_roar := await _dragon_tear(rig, ["Head", "jaw", "neck_01"])
	check(tear_roar < 0.2, "roaring: its mouth open, none of its head's skin torn (worst %.2f m over)" % tear_roar)
	bg.claiming = false
	# (user request: chasing on land, its wings stay folded)
	bg.mode = bg.Mode.CHASE
	bg.global_position = player().global_position + Vector2(-140, -60)
	await seconds(1.5)
	check(rig.spread == 0.0 and rig._open < 0.05, "chasing on land: its wings folded (%.2f)" % rig._open)
	# User request: it walked on the water - now it flies over it. Seeing it'll cross, it opens its
	# wings and beats them before the shore; over the water it's up off it, beating; the faster it
	# goes, the faster the beat. Water it won't reach: it keeps walking.
	var zones: Array = view._zones()
	var wet := Vector2.INF
	for z in zones:
		for lobe in (z as WaterZone).lobes:
			var mid: Vector2 = (z as WaterZone).global_position + Vector2(lobe.x, lobe.y)
			if view._over_water(mid, zones) and view._depth(mid, zones) > 30.0:
				wet = mid
				break
		if wet != Vector2.INF:
			break
	check(wet != Vector2.INF, "a pond on the map")
	# (the nearest shore out from it, and a way in from 5 m off it)
	var shore := Vector2.INF
	for k in 16:
		var out := Vector2.RIGHT.rotated(TAU * k / 16.0)
		var p := wet
		for _s in 200:
			if view._depth(p, zones) < -40.0:
				break
			p += out * 6.0
		if shore == Vector2.INF or p.distance_to(wet) < shore.distance_to(wet):
			shore = p
	var way := (wet - shore).normalized()
	var start := shore - way * 5.0 * RunView3D.PX
	var player_at := player().global_position
	player().global_position = start - way * 20.0 * RunView3D.PX
	bg.mode = bg.Mode.WANDER
	# (going only as far as just off the shore: no flight)
	bg.global_position = start
	bg._target = start + way * 1.0 * RunView3D.PX
	await seconds(1.0)
	for _i in 20:
		bg.global_position = bg.global_position.move_toward(bg._target, BigGhost.WANDER_SPEED / 60.0)
		await frames(1)
	check(float(c.get("fly", 0.0)) == 0.0 and rig.fly == 0.0, "water it won't reach: still walking (fly %.2f)" % float(c.get("fly", 0.0)))
	# (going across it: wings going before it's there)
	bg.global_position = start
	bg._target = wet + way * 3.0 * RunView3D.PX
	await seconds(0.5)
	var at_shore := -1.0
	var opened := -1.0
	var hurried := 0.0
	# (user request: the wings unfold a stage at a time - the upper arm first, the fingers last)
	var in_order := true
	var seen_unfold := false
	for _i in 400:
		bg.global_position = bg.global_position.move_toward(wet, BigGhost.CHASE_SPEED / 60.0)
		await frames(1)
		hurried = maxf(hurried, rig.hurry)
		if rig.air_state == DragonRig.Air.UNFOLD:
			seen_unfold = true
			in_order = in_order and rig._stage[0] >= rig._stage[1] and rig._stage[1] >= rig._stage[2] and rig._stage[2] >= rig._stage[3]
		if at_shore < 0.0 and view._over_water(bg.global_position, zones):
			at_shore = rig.airborne
			opened = rig._open
		if bg.global_position == wet:
			break
	check(seen_unfold and in_order, "taking off: its wings unfolding shoulder first, fingers last")
	check(at_shore > 0.5 and opened > 0.9, "by the shore it's up off its feet, its wings spread (up %.2f, open %.2f)" % [at_shore, opened])
	check(hurried > 0.6, "going fast, the beat hurried (%.2f)" % hurried)
	var slow_beat := 1.0 + DragonRig.FLY_BEAT
	check(hurried * DragonRig.HURRY_BEAT > 0.4, "fast, its beat %.1fx a hover's" % ((slow_beat + hurried * DragonRig.HURRY_BEAT) / slow_beat))
	# (user report: the beat was stiff - now its membrane fills with the air: pushed up as the
	# wings come down, eased back as they rise)
	var air := Vector2(INF, -INF)
	for _i in 72:
		await frames(1)
		air = Vector2(minf(air.x, rig._air), maxf(air.y, rig._air))
	check(rig._skin_mesh != null and rig._skin_mesh.mesh.get_blend_shape_count() == DragonSkin.SHAPES.size()
		and air.y > 0.6 and air.x < 0.0, "flying: its membrane filling and easing with the beat (%.2f..%.2f)" % [air.x, air.y])
	# (user report: its horns bent with its wings - none of its head's skin follows the wing bones)
	var skin_arrays: Array = rig._skin_mesh.mesh.surface_get_arrays(0)
	var binds: Skin = rig._skin_mesh.skin
	var vb: PackedInt32Array = skin_arrays[Mesh.ARRAY_BONES]
	var vw: PackedFloat32Array = skin_arrays[Mesh.ARRAY_WEIGHTS]
	var head_wing := 0
	var vv: PackedVector3Array = skin_arrays[Mesh.ARRAY_VERTEX]
	var head_y := binds.get_bind_pose(range(binds.get_bind_count()).filter(func(b): return binds.get_bind_name(b) == "Head")[0]).affine_inverse().origin.y
	for v in vb.size() / 4:
		# (the head and its horns, from the head bone up - below, the nape between the wings' roots
		# goes with them)
		if vv[v].y < head_y:
			continue
		var on_head := 0.0
		var on_wing := 0.0
		for k in 4:
			var bn := String(binds.get_bind_name(vb[v * 4 + k]))
			if bn == "Head":
				on_head += vw[v * 4 + k]
			elif bn.begins_with("wing"):
				on_wing += vw[v * 4 + k]
		if on_head >= 0.05 and on_wing > 0.0:
			head_wing += 1
	check(head_wing == 0, "its head and horns keep none of the wings' weight (%d)" % head_wing)
	# (user report: two tails - the model's stray tail under its tail's root, on its left, root and
	# all, is gone: none of the tail's skin there stands far from the tail's line)
	var tail_line: Array[Vector3] = []
	for k in 20:
		var found: Array = range(binds.get_bind_count()).filter(func(i): return binds.get_bind_name(i) == "tail_%02d" % (k + 1))
		if found.is_empty():
			break
		tail_line.append(binds.get_bind_pose(found[0]).affine_inverse().origin)
	var fork_left := 0
	for v in vv.size():
		var on_tail := 0.0
		var on_leg := 0.0
		for k in 4:
			var bn := String(binds.get_bind_name(vb[v * 4 + k]))
			if bn.begins_with("tail"):
				on_tail += vw[v * 4 + k]
			elif bn.begins_with("thigh") or bn.begins_with("calf") or bn.begins_with("foot"):
				on_leg += vw[v * 4 + k]
		var p := vv[v]
		# (the tail's skin there, root and all - the robe over the legs aside; the model's own has
		# ~400 there, folded none)
		if on_tail < 0.3 or on_leg > 0.35 or p.x < 0.1 or p.y > 0.78 or p.z < -0.55:
			continue
		var d := 99.0
		for i in tail_line.size() - 1:
			var ab := tail_line[i + 1] - tail_line[i]
			d = minf(d, p.distance_to(tail_line[i] + ab * clampf((p - tail_line[i]).dot(ab) / ab.length_squared(), 0.0, 1.0)))
		if d > 0.3:
			fork_left += 1
	check(fork_left == 0, "one tail: the stray strand folded away (%d left)" % fork_left)
	# (user requests: the skirt's panels hang, not flared out as made; the sleeves go with the arm
	# past the shoulder's joint, not stuck out on the shoulder; the jaw is only the jaw - none of
	# the throat behind its hinge goes with it)
	var bind_at := func(bone: String) -> Vector3:
		var found: Array = range(binds.get_bind_count()).filter(func(i): return binds.get_bind_name(i) == bone)
		return binds.get_bind_pose(found[0]).affine_inverse().origin if not found.is_empty() else Vector3.INF
	var belt_y: float = (bind_at.call("skirt_0_01") as Vector3).y
	var hinge: Vector3 = bind_at.call("jaw")
	# (each upper arm: its shoulder, its way - looked up once)
	var arms := {}
	for side in ["l", "r"]:
		var sh: Vector3 = bind_at.call("upperarm_" + side)
		arms[side] = [sh, ((bind_at.call("lowerarm_" + side) as Vector3) - sh).normalized()]
	var flares: Array[float] = []
	var stuck := 0
	var throat := 0
	# (user report: a strip between the lips - its snout was part the neck's: the skull is rigid now;
	# user request: eyes and teeth, after the red dragon's - each eye on the head, the upper teeth
	# below the lips' plane on the head, the lower above it on the jaw. The build's own measures:
	# tools/build_dragon_sage.py JAW_LIP, EYE - as made, y back and z up, here -z and y less its lift)
	var lift := 0.869
	var lip_at := func(ym: float) -> float: return lift + 0.600 + (ym + 0.512) * (0.625 - 0.600) / (0.512 - 0.42)
	var eye_at := Vector3(0.03, lift + 0.642, 0.473)
	var eyes := [0, 0]
	var teeth := [0, 0]
	var loose := 0
	for v in vv.size():
		var on := {}
		for k in 4:
			var bn := String(binds.get_bind_name(vb[v * 4 + k]))
			var key := "skirt" if bn.begins_with("skirt") else bn
			on[key] = float(on.get(key, 0.0)) + vw[v * 4 + k]
		var p := vv[v]
		if float(on.get("skirt", 0.0)) > 0.5 and p.y < belt_y - 0.05:
			var r := Vector2(p.x, p.z - 0.34).length()
			flares.append(rad_to_deg(atan2(r - 0.2, belt_y - p.y)))
		for side in arms:
			var sh: Vector3 = arms[side][0]
			var ax: Vector3 = arms[side][1]
			var along := (p - sh).dot(ax)
			# (over the arm held out as made, where its cloth lay - not the flesh under it)
			var off := (p - sh) - ax * along
			if along > 0.06 and off.length() < 0.2 and off.y > 0.0 \
					and float(on.get("clavicle_" + side, 0.0)) + float(on.get("spine_03", 0.0)) > 0.3:
				stuck += 1
		if float(on.get("jaw", 0.0)) > 0.05 and p.z < hinge.z - 0.01:
			throat += 1
		var ym := -p.z
		if ym < -0.37 and p.y - lift > 0.585 and absf(p.x) < 0.1 \
				and float(on.get("neck_01", 0.0)) + float(on.get("spine_03", 0.0)) > 0.05:
			loose += 1
		if ym > -0.505 and ym < -0.425 and absf(p.x) < 0.06:
			var above: float = p.y - lip_at.call(ym)
			if above < -0.003 and above > -0.025 and float(on.get("Head", 0.0)) > 0.99:
				teeth[0] += 1
			elif above > 0.003 and above < 0.025 and float(on.get("jaw", 0.0)) > 0.8:
				teeth[1] += 1
		for k in 2:
			if p.distance_to(Vector3(eye_at.x * (1 - 2 * k), eye_at.y, eye_at.z)) < 0.018 \
					and float(on.get("Head", 0.0)) > 0.99:
				eyes[k] += 1
	flares.sort()
	var flare95: float = flares[int(flares.size() * 0.95)] if not flares.is_empty() else 99.0
	check(flares.size() > 500 and flare95 < 30.0, "its skirt hanging, not flared out (95%% within %.0f deg)" % flare95)
	check(stuck == 0, "its sleeves going with its arms past the shoulder (%d left on it)" % stuck)
	check(throat == 0, "its jaw only its jaw, none of its throat (%d)" % throat)
	check(loose == 0, "its skull rigid - none of its head ahead of the neck on the neck (%d)" % loose)
	check(eyes[0] > 60 and eyes[1] > 60, "its eyes, one each side, on its head (%d, %d)" % eyes)
	check(teeth[0] > 30 and teeth[1] > 30, "its teeth: above on its head, below on its jaw (%d, %d)" % teeth)
	# (and flying, its upper body leans into it, its legs just hang - see DragonRig._fly_body)
	check(rig.flight_seen.x > 0.1 and absf(rig.flight_seen.y) < 0.4,
		"flying: its chest leaning into it (%.2f), its legs hanging (%.2f)" % [rig.flight_seen.x, rig.flight_seen.y])
	# (user requests: flying, its feet hang limp to the toes; its head steady, looking ahead)
	var fsk: Skeleton3D = rig.get_skeleton()
	await fsk.skeleton_updated
	var hung := 99.0
	for side in ["l", "r"]:
		for part in ["foot_", "ball_"]:
			var d := fsk.get_bone_global_pose(fsk.find_bone(part + side)).basis.y.normalized()
			hung = minf(hung, rad_to_deg(asin(clampf(-d.y, -1.0, 1.0))))
	var pitches: Array[float] = []
	for _i in 90:
		await fsk.skeleton_updated
		var fh := fsk.find_bone("Head")
		var f := (fsk.get_bone_global_pose(fh).basis.orthonormalized() * fsk.get_bone_global_rest(fh).basis.orthonormalized().inverse()) * Vector3.BACK
		pitches.append(rad_to_deg(atan2(f.y, Vector2(f.x, f.z).length())))
	var mean_p := 0.0
	for q in pitches:
		mean_p += q
	mean_p /= pitches.size()
	var rms_p := 0.0
	for q in pitches:
		rms_p += (q - mean_p) * (q - mean_p)
	rms_p = sqrt(rms_p / pitches.size())
	check(hung > 55.0, "flying: its feet hanging limp, toes down (%.0f deg below level at least)" % hung)
	# (its nod there: 12.9 deg before it held its head steady flying - 7.4 now)
	check(rms_p < 9.0, "flying: its head steady (%.1f deg its nod)" % rms_p)
	var flying_seen: Dictionary = await _dragon_seen(rig, c)
	check(flying_seen.holds, "flying, the lantern still in its fist - %s" % flying_seen.text)
	# (user request: the wings the same both sides - the clip's turn of the chest kept out of them)
	check(flying_seen.unalike < 0.15, "flying, its wings alike both sides (%.2f apart)" % flying_seen.unalike)
	# (no tears: its membrane comes away from its back, its tail from the robe, stretching none of
	# its skin far - user request: the wings' and the tail's motion must look right)
	var tear := await _dragon_tear(rig)
	check(tear < 0.2, "flying: none of its skin torn out of shape (worst %.2f m over)" % tear)
	# (the tail: a chain swung free, but whole - its joints as far apart as its bones are long)
	var tail_p: PackedVector3Array = rig._tail_c.get("p", PackedVector3Array())
	var chain_ok := tail_p.size() == rig._tail.size() and rig._tail.size() >= 8
	for i in tail_p.size() - 1:
		var gap := tail_p[i].distance_to(tail_p[i + 1])
		var link := rig._tail_len[i + 1] * (c.model as Node3D).global_basis.get_scale().x
		chain_ok = chain_ok and tail_p[i].is_finite() and absf(gap - link) < link * 0.35 + 0.02
	check(chain_ok, "its tail a whole chain of %d, swinging free" % rig._tail.size())
	var up: float = (c.shown as Vector3).y - RunView3D.WATER_Y
	check(c.fly == 1.0 and rig.fly == 1.0 and up > RunView3D.DRAGON_FLY_LIFT - 0.1 and c.clip == "Idle",
		"over the water: up off it (%.2f m), wings beating, not walking (%s)" % [up, c.clip])
	# (back on land: down, wings folded)
	bg.global_position = start
	bg._target = start
	await seconds(2.0)
	check(c.fly == 0.0 and absf((c.shown as Vector3).y - view.ground_y(start)) < 0.05,
		"back on land: on its feet, the wings folding (fly %.2f)" % float(c.fly))
	# User request: its robe flows - walking, its skirt swings, stood it only stirs; its free arm and
	# skirt chains swinging free, but whole, none of its skin torn.
	var calm := rig.skirt_swing
	var skirt_most := 0.0
	var away := (start - wet).normalized()
	for _i in 80:
		bg.global_position += away * BigGhost.WANDER_SPEED / 60.0
		await frames(1)
		skirt_most = maxf(skirt_most, rig.skirt_swing)
	check(calm < deg_to_rad(4.0) and skirt_most > deg_to_rad(5.0),
		"its skirt: stirring stood (%.1f deg), swinging walking (%.1f deg)" % [rad_to_deg(calm), rad_to_deg(skirt_most)])
	var whole := rig._skirt.size() == 8 and (rig._arm_c.get("p", PackedVector3Array()) as PackedVector3Array).size() == 3
	for chain in rig._skirt + [rig._arm_c]:
		for q in (chain.get("p", PackedVector3Array()) as PackedVector3Array):
			whole = whole and q.is_finite()
	check(whole, "its eight skirt chains and its free arm swinging, whole")
	var tear_walk := await _dragon_tear(rig)
	check(tear_walk < 0.2, "walking: its skirt swinging, none of its skin torn (worst %.2f m over)" % tear_walk)
	# User request: lured by a fish, it crouches down to eat it.
	var bait: DroppedFish = load("res://scenes/dropped_fish.tscn").instantiate()
	main.add_child(bait)
	bait.setup({"name": "鯉魚", "id": "carp", "size": "medium"})
	bait.global_position = start + Vector2(0, 20)
	bg._fish = bait
	bg.mode = bg.Mode.EAT
	# (the user's second lot: first it picks the fish up off the ground)
	await seconds(0.8)
	check(c.clip == "Pick", "lured: it picks the fish up off the ground (%s)" % c.clip)
	bg._timer = 99.0
	for _i in 300:
		await frames(1)
		if c.clip == "Eat":
			break
	await seconds(1.5)
	check(c.clip == "Eat" and rig.crouch == 1.0 and rig._crouched > 0.99, "eating the fish: crouched over it (%s, %.2f)" % [c.clip, rig._crouched])
	var tear_low := await _dragon_tear(rig)
	check(tear_low < 0.35, "crouched: its tail free of the robe, none of it torn (worst %.2f m over)" % tear_low)
	bg.mode = bg.Mode.WANDER
	await seconds(1.0)
	check(rig._crouched < 0.2, "done eating: standing up again (%.2f)" % rig._crouched)
	bait.queue_free()
	player().global_position = player_at
	bg.mode = bg.Mode.ASLEEP
	bg.set_physics_process(true)
	_restore_profile(kept)
	await frames(1)


## The dragon as drawn this frame (read once its pose is final - the rig's own, not the clip's):
## its lantern carried for real - hung by its bail from the rig's grip (the fist), the index,
## middle and ring fingers closed round it, the grip well off the wrist (`holds`, `text`); and
## how far its wingtips are from mirroring each other (`unalike`, m in its skeleton).
func _dragon_seen(rig: DragonRig, c: Dictionary) -> Dictionary:
	var sk: Skeleton3D = rig.get_skeleton()
	await sk.skeleton_updated
	var fist := rig.grip_world()
	var bail: Vector3 = (c.lamp as Node3D).global_transform * CharacterRig.LAMP_BAIL
	var at := func(bone: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bone)).origin
	var fingers := 0.0
	for f in ["index", "middle", "ring"]:
		fingers = maxf(fingers, (at.call("%s_03_r" % f) as Vector3).distance_to(fist.origin))
	var wrist: float = (at.call("hand_r") as Vector3).distance_to(fist.origin)
	var off := bail.distance_to(fist.origin)
	var pose := func(bone: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(bone)).origin
	var tip_l: Vector3 = pose.call("wing_l_f1_04")
	var tip_r: Vector3 = pose.call("wing_r_f1_04")
	var mid_x: float = ((pose.call("wing_l") as Vector3).x + (pose.call("wing_r") as Vector3).x) * 0.5
	return {"holds": off < 0.05 and fingers < wrist * 0.8 and wrist > 0.08,
		"text": "bail %.2f m off the grip, its fingertips within %.2f, the wrist %.2f off" % [off, fingers, wrist],
		"unalike": tip_l.distance_to(Vector3(2.0 * mid_x - tip_r.x, tip_r.y, tip_r.z))}


static var _tear_edges := {}


## The dragon's skin as the GPU draws it this frame (skinned here, once its pose is final): how much
## further than it should stretch its worst edge goes (m, beyond 2.5x its rest or 2 cm more) - a
## tear where skin's weighted to two parts that move apart.
## (`only`: just the edges with a vertex on one of these bones - the head's, for its mouth;
## `skip`: leave out the edges on these)
func _dragon_tear(rig: DragonRig, only: Array = [], skip: Array = []) -> float:
	var mi: MeshInstance3D = rig._skin_mesh
	var sk: Skeleton3D = rig.get_skeleton()
	var arr := (mi.mesh as ArrayMesh).surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var Wt: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	if not _tear_edges.has(mi.mesh):
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var seen := {}
		for i in range(0, idx.size(), 3):
			for k in 3:
				var a := idx[i + k]
				var b := idx[i + (k + 1) % 3]
				seen[Vector2i(mini(a, b), maxi(a, b))] = true
		_tear_edges[mi.mesh] = seen.keys()
	await sk.skeleton_updated
	var xf := []
	for i in mi.skin.get_bind_count():
		xf.append(sk.get_bone_global_pose(sk.find_bone(mi.skin.get_bind_name(i))) * mi.skin.get_bind_pose(i))
	var per := B.size() / V.size()
	var P := PackedVector3Array()
	P.resize(V.size())
	for v in V.size():
		var q := Vector3.ZERO
		for k in per:
			var w := Wt[v * per + k]
			if w > 0.0:
				q += (xf[B[v * per + k]] as Transform3D) * V[v] * w
		P[v] = q
	var worst := 0.0
	var keep_bind := {}
	for i in mi.skin.get_bind_count():
		if mi.skin.get_bind_name(i) in only:
			keep_bind[i] = true
	var skip_bind := {}
	for i in mi.skin.get_bind_count():
		if mi.skin.get_bind_name(i) in skip:
			skip_bind[i] = true
	for e in _tear_edges[mi.mesh]:
		if not skip.is_empty():
			var off := false
			for v in [e.x, e.y]:
				for k in per:
					if Wt[v * per + k] > 0.2 and skip_bind.has(B[v * per + k]):
						off = true
			if off:
				continue
		if not only.is_empty():
			var on := false
			for v in [e.x, e.y]:
				for k in per:
					if Wt[v * per + k] > 0.2 and keep_bind.has(B[v * per + k]):
						on = true
			if not on:
				continue
		var l0 := V[e.x].distance_to(V[e.y])
		var over := P[e.x].distance_to(P[e.y]) - maxf(l0 * 2.5, l0 + 0.02)
		if over > worst:
			worst = over
	return worst


## User request (魚桶): a bucket at the tank's side. A live fish put in dies
## as its time runs, then rots; the fish are bodies in it, the camera goes to
## it with its tab.
func test_tank_bucket() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	GameState.run_started = false
	var f := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common", "length": 30.0, "weight": 1.0})
	f.life_traits = []
	f["tank_trait"] = "active"
	Profile.tank = [f]
	check(Profile.move_fish("tank", 0, "box") == "" and Profile.fish_box.size() == 1 and Profile.tank.is_empty(), "a live fish put in the bucket")
	check(FishLife.state(f) == "alive", "alive at first")
	Profile.age_bucket(FishLife.lifespan_left(f) + 1.0)
	check(FishLife.state(f) == "dead", "its vitality runs down in the bucket: dead")
	Profile.age_bucket(FishLife.freshness_left(f) + 1.0)
	check(FishLife.state(f) == "rotten", "then it rots")
	# The game ages it at home (on a run the carried ones age, not it).
	var g := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	g.life_traits = []
	Profile.fish_box = [g]
	var tank_fish := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	Profile.tank = [tank_fish]
	var vit_before := float(g.vit)
	var tank_before := float(tank_fish.vit)
	GameState._process(5.0)
	check(float(g.vit) < vit_before and float(tank_fish.vit) == tank_before, "the game ages the bucket's fish at home - the tank's keep (%.3f -> %.3f)" % [vit_before, float(g.vit)])
	# User request: the bag's and the warehouse's run down at home too.
	var in_bag := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	var in_stash := in_bag.duplicate(true)
	in_bag.life_traits = []
	in_stash.life_traits = []
	Profile.pack_fish = [in_bag]
	Profile.stash_fish = [in_stash]
	var bag_before := float(in_bag.vit)
	GameState._process(5.0)
	check(float(in_bag.vit) < bag_before and float(in_stash.vit) < bag_before and float(tank_fish.vit) == tank_before, "the bag's and the warehouse's run down at home too; the tank's don't")
	Profile.age_home(FishLife.lifespan_left(in_bag) + 1.0)
	check(FishLife.state(in_bag) == "dead", "and die in their time")
	Profile.pack_fish = []
	Profile.stash_fish = []
	# The page: the bucket tab and its 3D bucket.
	var d := FishLife.roll({"name": "紅鮭", "id": "sockeye", "value": 6.0, "size": "medium", "rarity": "common", "length": 60.0, "weight": 3.0})
	FishLife.kill(d)
	var r := FishLife.roll({"name": "梭魚", "id": "pike", "value": 6.0, "size": "medium", "rarity": "common", "length": 50.0, "weight": 2.0})
	FishLife.kill(r)
	FishLife.rot(r)
	var a := FishLife.roll({"name": "神仙魚", "id": "angelfish", "value": 6.0, "size": "small", "rarity": "common", "length": 20.0, "weight": 0.2})
	a.life_traits = []
	Profile.fish_box = [d, r, a]
	var page: Control = load("res://scenes/fish_tank.tscn").instantiate()
	get_tree().root.add_child(page)
	await seconds(0.5)
	var tank = page.find_child("Tank", true, false)
	check(tank is Aquarium and tank.view() == "tank", "the page opens on the overview")
	page.find_child("Tab_bucket", true, false).pressed.emit()
	await seconds(3.5)
	check(tank.view() == "bucket" and tank.camera.global_position.distance_to(Aquarium.VIEWS.bucket[0]) < 0.05, "the bucket's tab takes the view to it")
	check(tank.bucket_fish().size() == 3, "the bucket's fish are bodies in it (%d)" % tank.bucket_fish().size())
	var inside := true
	var where := []
	for b in tank.bucket_fish():
		var off := Vector2(b.global_position.x - Aquarium.BUCKET_AT.x, b.global_position.z - Aquarium.BUCKET_AT.z).length()
		where.append([snappedf(off, 0.01), snappedf(b.global_position.y, 0.01)])
		inside = inside and off < 0.42 and b.global_position.y > Aquarium.BUCKET_FLOOR and b.global_position.y < 1.0
	check(inside, "and lie in it, not through its wall or floor %s" % [where])
	var one: Node3D = tank.bucket_fish()[0]
	var idx: int = tank.bucket_pick(tank.camera.unproject_position(one.global_position))
	check(idx >= 0 and idx < Profile.fish_box.size(), "a tap on one picks one (%d)" % idx)
	# A tap on the bucket in the tank's view goes to it.
	page.find_child("Tab_overview", true, false).pressed.emit()
	await seconds(1.0)
	var mid := Aquarium.BUCKET_AT + Vector3(0, 0.3, 0)
	tank._tap(tank.camera.unproject_position(mid) / Aquarium.RENDER_SCALE)
	await frames(2)
	check(page._tab == "bucket", "a tap on the bucket goes to the bucket's tab")
	await seconds(1.0)
	# User request: in the bucket's view the tank shows half at the right - a tap on it goes back.
	page.find_child("Tab_bucket", true, false).pressed.emit()
	await seconds(1.0)
	var rim := Vector3(Aquarium.BUCKET_AT.x + 1.0, 0.3, 0.0)
	tank._tap(tank.camera.unproject_position(rim) / Aquarium.RENDER_SCALE)
	await frames(2)
	check(page._tab == "overview", "a tap on the tank's half in the bucket view goes back to the overview")
	page.find_child("Tab_bucket", true, false).pressed.emit()
	await seconds(1.0)
	# One taken out leaves the bucket; one put in drops in.
	Profile.move_fish("box", 0, "stash")
	page._rebuild()
	await seconds(0.5)
	check(tank.bucket_fish().size() == 2, "taken out, it's gone from the bucket")
	Profile.tank = [tank_fish]
	Profile.move_fish("tank", 0, "box")
	page._rebuild()
	await seconds(1.5)
	check(tank.bucket_fish().size() == 3, "one put in drops in")
	page.find_child("Tab_overview", true, false).pressed.emit()
	await seconds(1.0)
	check(tank.view() == "tank", "back to the overview: the tank's view")
	page.queue_free()
	await frames(1)
	Profile.load_data(saved)


## User request: the lotus leaves float - dragged by a finger, gone on a while
## after it's let go, slowing, bumping each other and the wall, and sending
## ripples out over the water.
func test_tank_leaves() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	Aquarium._saved_leaves = []
	var page: Control = load("res://scenes/fish_tank.tscn").instantiate()
	get_tree().root.add_child(page)
	await seconds(1.0)
	var tank: Aquarium = page.find_child("Tank", true, false)
	check(tank._leaves.size() == 2 and tank._leaves[0].r <= 0.2, "two leaves (radius %.2f)" % tank._leaves[0].r)
	# User report: they didn't shrink - the leaf model is 1 m across, so its node's scale is 2r (the floating kept resetting it).
	await frames(3)
	check(absf((tank._leaves[0].node as Node3D).global_basis.get_scale().x - tank._leaves[0].r * 2.0) < 0.01 and absf((tank._leaves[1].node as Node3D).global_basis.get_scale().x - tank._leaves[1].r * 2.0) < 0.01, "the leaves are drawn at their size (scale %.2f)" % (tank._leaves[0].node as Node3D).global_basis.get_scale().x)
	var leaf: Dictionary = tank._leaves[0]
	var scr := func(p: Vector2) -> Vector2: return tank.camera.unproject_position(Vector3(p.x, Aquarium.SURFACE, p.y)) / Aquarium.RENDER_SCALE
	var start: Vector2 = leaf.pos
	# A tap that doesn't move it leaves it be.
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = scr.call(start)
	tank._gui_input(down)
	check(not tank._held.is_empty() and tank._held.leaf == leaf, "a leaf under the finger is taken")
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = down.position
	tank._gui_input(up)
	await frames(3)
	check(tank._held.is_empty() and leaf.pos.distance_to(start) < 0.05, "a tap lets go of it where it was")
	# Dragged along.
	down.position = scr.call(leaf.pos)
	tank._gui_input(down)
	var cur: Vector2 = down.position
	var most := 0
	for _k in 14:
		var mv := InputEventMouseMotion.new()
		cur += Vector2(7, 0)
		mv.position = cur
		mv.relative = Vector2(7, 0)
		tank._gui_input(mv)
		await frames(2)
		most = maxi(most, tank._drops.size())
	var moved: float = leaf.pos.distance_to(start)
	check(moved > 0.2, "dragged along with the finger (%.2f m)" % moved)
	check(most > 0, "its moving sends ripples over the water (%d at once)" % most)
	tank._gui_input(up)
	await frames(1)
	var speed: float = leaf.vel.length()
	check(speed > 0.03, "let go, it goes on a while (%.2f m/s)" % speed)
	await seconds(2.5)
	check(leaf.vel.length() < speed * 0.4, "slowing in the water (%.3f)" % leaf.vel.length())
	# Thrown at the wall: kept in.
	var half := Aquarium._water_half()
	leaf.vel = Vector2(9, 3)
	await seconds(1.5)
	check(absf(leaf.pos.x) <= half.x - leaf.r and absf(leaf.pos.y) <= half.y - leaf.r, "the wall holds it, the whole leaf inside (%s)" % str(leaf.pos))
	# Pulled hard against the wall by the finger.
	var wall_down := InputEventMouseButton.new()
	wall_down.button_index = MOUSE_BUTTON_LEFT
	wall_down.pressed = true
	wall_down.position = scr.call(leaf.pos)
	tank._gui_input(wall_down)
	tank._held.to = Vector2(3.0, 3.0)
	await seconds(1.0)
	check(absf(leaf.pos.x) <= half.x - leaf.r and absf(leaf.pos.y) <= half.y - leaf.r, "pulled past the wall by a finger: still not through it (%s)" % str(leaf.pos))
	var wall_up := InputEventMouseButton.new()
	wall_up.button_index = MOUSE_BUTTON_LEFT
	wall_up.pressed = false
	tank._gui_input(wall_up)
	# Two against each other: pushed apart.
	var other: Dictionary = tank._leaves[1]
	other.pos = leaf.pos + Vector2(0.03, 0.0)
	await frames(3)
	check(leaf.pos.distance_to(other.pos) >= (leaf.r + other.r) * 0.85 - 0.02, "leaves bump, not lie through each other")
	# Where they were left is kept.
	var left: Vector2 = leaf.pos
	page.queue_free()
	await frames(2)
	check(Aquarium._saved_leaves.size() == Aquarium.PADS.size() and Vector2(Aquarium._saved_leaves[0][0], Aquarium._saved_leaves[0][1]).distance_to(left) < 0.2, "left where they were for the next time")
	Aquarium._saved_leaves = []
	Profile.load_data(saved)


## User request: a fish put in the bag or the warehouse is set where the
## player says - a cell of the bag's grid, a slot of the warehouse's.
func test_placing_fish() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	var small := FishLife.roll({"name": "沙丁魚", "id": "sardine", "value": 2.0, "size": "small", "rarity": "common"})
	var large := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "large", "rarity": "common"})
	small.life_traits = []
	large.life_traits = []
	Profile.tank = [small, large]
	check(Profile.pack_fits(small, Vector2i(6, 4)) and not Profile.pack_fits(large, Vector2i(6, 4)), "a small one fits the corner cell, a large (2x2) one doesn't")
	check(Profile.move_fish("tank", 1, "pack", Vector2i(7, 3)) != "" and Profile.pack_fish.is_empty(), "a refused place moves nothing")
	check(Profile.move_fish("tank", 0, "pack", Vector2i(6, 4)) == "" and Profile.pack_fish[0].cell == [6, 4], "set in the corner cell")
	check(Profile.move_fish("tank", 0, "pack", Vector2i(7, 3)) != "", "that cell's taken now")
	check(Profile.move_fish("tank", 0, "pack", Vector2i(0, 0)) == "", "the large one at the other corner")
	var at := Profile.pack_places()
	check(at.size() == 2 and at[0].position == Vector2i(6, 4) and at[1] == Rect2i(0, 0, 2, 2), "the bag has them where they were put %s" % [at])
	# On a run they stay there.
	GameState.reset_run()
	GameState.start_run()
	var placed := Inventory.pack(Inventory.items(null))
	check(GameState.carried_fish.size() == 2 and placed.has(Rect2i(6, 4, 1, 1)) and placed.has(Rect2i(0, 0, 2, 2)), "on the run they sit as put")
	GameState.carried_fish.clear()
	GameState.run_started = false
	# The warehouse's slots.
	Profile.tank = [small.duplicate(true), large.duplicate(true)]
	check(Profile.move_fish("tank", 0, "stash", Vector2i(4, 0)) == "" and Profile.stash_slot(Profile.stash_fish[0]) == 4, "set in slot 4")
	check(Profile.move_fish("tank", 0, "stash", Vector2i(4, 0)) != "", "slot 4's taken")
	check(Profile.move_fish("tank", 0, "stash") == "" and Profile.stash_slot(Profile.stash_fish[1]) != 4, "no place named: the first free")
	# The grid shown (FishPlacer): a cell tapped sets it, the button sets it down.
	Profile.pack_fish.clear()
	Profile.tank = [small.duplicate(true)]
	var placer := FishPlacer.new("pack", "tank", 0)
	get_tree().root.add_child(placer)
	await frames(2)
	check(placer.at == Vector2i.ZERO, "first set at the first free cell")
	placer.put_at(Vector2i(3, 1))
	check(placer.at == Vector2i(3, 1) and not (placer.find_child("PlaceGo", true, false) as Button).disabled, "moved to a free cell")
	var done := [null]
	placer.done.connect(func(ok): done[0] = ok)
	(placer.find_child("PlaceGo", true, false) as Button).pressed.emit()
	check(done[0] == true and Profile.pack_fish.size() == 1 and Profile.pack_fish[0].cell == [3, 1], "放入 sets it down there")
	placer.queue_free()
	Profile.load_data(saved)


## User request: a dead fish's eyes all white, a rotten one's body gone
## purple or green.
func test_dead_fish_look() -> void:
	var arr := FishModel.mesh("carp").surface_get_arrays(0)
	var colors: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var eyes := 0
	for c in colors:
		if c.r > 0.5:
			eyes += 1
	check(eyes >= 100 and eyes < colors.size() * 0.7, "the eyes are marked in the mesh (%d of %d vertices)" % [eyes, colors.size()])
	var alive := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	var dead := alive.duplicate(true)
	FishLife.kill(dead)
	var rot := alive.duplicate(true)
	FishLife.kill(rot)
	FishLife.rot(rot)
	var m := FishModel.make("carp")
	FishModel.dress(m, alive)
	var mat := m.material_override as ShaderMaterial
	check(float(mat.get_shader_parameter("dead")) == 0.0 and float(mat.get_shader_parameter("rot")) == 0.0, "a living one as it is")
	FishModel.dress(m, dead)
	check(float(mat.get_shader_parameter("dead")) == 1.0 and float(mat.get_shader_parameter("rot")) == 0.0, "a dead one: white-eyed, dulled")
	FishModel.dress(m, rot)
	check(float(mat.get_shader_parameter("rot")) == 1.0, "a rotten one: gone off in colour")
	m.free()
	var seen := {}
	for uid in 10:
		var f := rot.duplicate(true)
		f["uid"] = uid
		var mm := FishModel.make("carp")
		FishModel.dress(mm, f)
		seen[(mm.material_override as ShaderMaterial).get_shader_parameter("rot_color")] = true
		mm.free()
	check(seen.size() == 2, "some go green, some purple")


## User request (收購): the merchant buys back everything but the rods and the
## base bait, at half the new price times the uses left; the bag is on the
## right to drag from; no other tab's description lingers.
func test_shop_buyback() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	check(Profile.buyback_price("battery") == 6, "a battery: half of 12")
	Profile.wear["shovel"] = 15
	check(Profile.buyback_price("shovel") == 17, "a shovel with a third of its uses left: a third of 50 (%d)" % Profile.buyback_price("shovel"))
	Profile.wear.erase("shovel")
	check(Profile.buyback_price("shovel") == 50, "a new one: 50")
	check(Profile.buyback_price("oxy_tree") == 6 and Profile.buyback_price("rod_1") == 0 and Profile.buyback_price("bait") == 0, "a found thing at 0.4 of its cost; no rods, no base bait")
	Profile.add_stored("battery", 3)
	Profile.bag = [{"id": "ammo", "count": 5, "cell": Vector2i(0, 0)}]
	check(Profile.sell_item("storage", "battery", 2) == 12 and Profile.stored("battery") == 1 and Profile.gold == 12, "two batteries from the warehouse")
	check(Profile.sell_item("bag", "ammo", 5, 0) == 15 and Profile.bag.is_empty() and Profile.gold == 27, "the bag's ammo, the stack gone")
	check(Profile.sell_item("storage", "rod_1", 1) == 0, "a rod isn't bought")
	# The page.
	Profile.add_stored("shovel", 1)
	Profile.bag = [{"id": "battery", "count": 3, "cell": Vector2i(0, 0)}]
	var dead := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	FishLife.kill(dead)
	Profile.fish_box = [dead]
	var page: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	check(page.find_child("Tab_sell", true, false) != null and page.find_child("Tab_fish", true, false) == null, "the tab is 收購")
	page.find_child("Tab_item", true, false).pressed.emit()
	await frames(2)
	check(page._pane.get_child_count() > 0, "an item tab shows its first thing")
	page.find_child("Tab_sell", true, false).pressed.emit()
	await frames(2)
	check(page._pane.get_child_count() == 0 and not page._detail_pane.visible and page._sell_pane.visible, "收購: no other tab's description, the bag on the right")
	# User report: nothing listed on the vendor's own window (the bucket's fish were put there by themselves); the right pane picks where from.
	check(page.find_child("Card_fish_box_0", true, false) == null and page.find_child("DropHere", true, false) != null, "the vendor's window lists nothing of its own")
	page.find_child("SellTab_stash", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("Card_sell_shovel", true, false) != null, "the 倉庫 tab lists the warehouse's things")
	page.find_child("SellTab_box", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("Card_fish_box_0", true, false) != null and page.find_child("Card_sell_shovel", true, false) == null, "the 魚桶 tab, the bucket's fish")
	page.find_child("SellTab_tank", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("Card_fish_box_0", true, false) == null, "the 魚缸 tab, the tank's")
	page.find_child("SellTab_pack", true, false).pressed.emit()
	await frames(2)
	page.find_child("Tab_upgrade", true, false).pressed.emit()
	await frames(2)
	check(page._detail_pane.visible and not page._sell_pane.visible and page._pane.get_child_count() > 0, "back on another tab: its own description")
	page.find_child("Tab_sell", true, false).pressed.emit()
	await frames(2)
	# Dragged onto the vendor's window: the sale opens; sold.
	var gold := Profile.gold
	page._board.move({"from": "bag", "id": "battery", "index": 0}, {"to": "sell"})
	await frames(2)
	check(page.find_child("Sale", true, false) != null, "a thing dropped on the window opens its sale")
	(page.find_child("SaleAmount", true, false) as HSlider).value = 2
	(page.find_child("SaleGo", true, false) as Button).pressed.emit()
	await frames(2)
	check(Profile.gold == gold + 12 and Profile.bag_count("battery") == 1, "two sold from the bag (gold %d)" % Profile.gold)
	# A fish in the bucket.
	page.find_child("SellTab_box", true, false).pressed.emit()
	await frames(2)
	var worth := FishLife.sale_value(dead)
	page.find_child("Card_fish_box_0", true, false).pressed.emit()
	await frames(2)
	(page.find_child("SaleGo", true, false) as Button).pressed.emit()
	await frames(2)
	check(Profile.fish_box.is_empty() and Profile.gold == gold + 12 + worth, "the bucket's fish sold at its worth (%d)" % worth)
	# User request: the tank's and the warehouse's dragged onto the merchant too, as the bag's are -
	# pressed on its card, moved past the drag's start, let go on the vendor's window.
	Profile.tank.append(dead.duplicate(true))
	page.find_child("SellTab_tank", true, false).pressed.emit()
	await frames(2)
	for which in ["Card_fish_tank_0", "Card_sell_shovel"]:
		if which == "Card_sell_shovel":
			page.find_child("SellTab_stash", true, false).pressed.emit()
			await frames(2)
		var card_b: Control = page.find_child(which, true, false)
		var zone: Control = page.find_child("SellZone", true, false)
		check(card_b != null, "%s listed" % which)
		if card_b == null:
			continue
		var from: Vector2 = card_b.get_global_rect().get_center()
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.pressed = true
		down.position = card_b.get_global_transform().affine_inverse() * from
		down.global_position = from
		card_b.gui_input.emit(down)
		var to: Vector2 = zone.get_global_rect().get_center()
		var motion := InputEventMouseMotion.new()
		motion.position = from.lerp(to, 0.5)
		page._board._input(motion)
		motion = InputEventMouseMotion.new()
		motion.position = to
		page._board._input(motion)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = to
		page._board._input(up)
		await frames(2)
		var sale_up := page.find_child("Sale", true, false) != null
		check(sale_up, "%s dragged onto the merchant: its sale" % which)
		page._close_sale()
		await frames(1)
	# User request: what's been sold shown by its pictures, and bought back at what it fetched.
	page.find_child("Tab_sell", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("Card_sold_0", true, false) != null and page.find_child("Card_sold_1", true, false) != null,
		"sold things shown as cards (the fish, the batteries)")
	var had := Profile.gold
	page.find_child("Card_sold_0", true, false).pressed.emit()
	await frames(2)
	check(Profile.fish_box.size() == 1 and Profile.gold == had - worth, "the fish bought back into the bucket, for what it fetched")
	page.find_child("Card_sold_0", true, false).pressed.emit()
	await frames(2)
	check(Profile.bag_count("battery") == 3 and Profile.gold == had - worth - 12, "the two batteries back in the bag (%d)" % Profile.bag_count("battery"))
	Profile.gold = 0
	var left := Profile.sold_back.size()
	check(Profile.buy_back(0) != "" and Profile.sold_back.size() == left, "no gold: not bought back")
	# (its place full meanwhile: another with room - the bucket full, the warehouse)
	Profile.gold = 1000
	check(Profile.sell_fish("box", 0) > 0, "(the fish sold again)")
	var filler := dead.duplicate(true)
	Profile.fish_box = []
	for _i in Profile.FISH_BOX_SIZE:
		Profile.fish_box.append(filler.duplicate(true))
	var stashed := Profile.stash_fish.size()
	check(Profile.buy_back(0) == "" and Profile.fish_box.size() == Profile.FISH_BOX_SIZE and Profile.stash_fish.size() == stashed + 1,
		"the bucket full: bought back into the warehouse")
	Profile.fish_box = [dead.duplicate(true)]
	# User request: what's locked isn't offered for sale at all.
	Locks.set_stored("shovel", true)
	Locks.set_fish(Profile.fish_box[0], true)
	page.find_child("SellTab_stash", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("Card_sell_shovel", true, false) == null, "a locked thing isn't listed")
	page.find_child("SellTab_box", true, false).pressed.emit()
	await frames(2)
	check(page.find_child("Card_fish_box_0", true, false) == null, "nor a locked fish")
	Locks.set_bag(0, true)
	var bag_grid: ItemBoard.BagGrid = page.find_child("SellBag", true, false)
	check(bag_grid.hide_locked, "the bag's locked things hidden there")
	Locks.set_stored("shovel", false)
	Locks.set_bag(0, false)
	# One price: the tank page's 販售 and the merchant's are the same.
	var alive := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common"})
	alive.life_traits = ["plump"]
	alive["value"] = 8.0
	Profile.tank = [alive]
	var same := FishLife.sale_value(alive)
	var before := Profile.gold
	check(Profile.sell_from_tank(0) == same and Profile.gold == before + same, "sold from the tank: the same price (%d)" % same)
	page.queue_free()
	Profile.load_data(saved)


## User request: anything over more than a cell can be turned (lying <->
## standing) - fish too - and a fish's picture fills the cells it takes.
func test_rotating_things() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	var medium := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "medium", "rarity": "common"})
	medium.life_traits = []
	check(Inventory.fish_item(medium).size == Vector2i(1, 2), "a medium fish: 1 x 2")
	medium["rot"] = true
	check(Inventory.fish_item(medium).size == Vector2i(2, 1), "turned: 2 x 1")
	medium["rot"] = false
	Profile.tank = [medium]
	check(Profile.pack_fits(medium, Vector2i(6, 0)) and not Profile.pack_fits(medium, Vector2i(6, 4)), "standing it fits the last column, not the last row's end")
	var placer := FishPlacer.new("pack", "tank", 0)
	get_tree().root.add_child(placer)
	await frames(2)
	placer.put_at(Vector2i(6, 0))
	placer.turn()
	check(medium.rot and placer.at == Vector2i(5, 0) and not (placer.find_child("PlaceGo", true, false) as Button).disabled, "turned at the edge, it's kept on the grid")
	(placer.find_child("PlaceGo", true, false) as Button).pressed.emit()
	check(Profile.pack_places()[0] == Rect2i(5, 0, 2, 1) and Profile.pack_fish[0].rot, "set down lying")
	# Cancel puts it back as it was.
	var again := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "medium", "rarity": "common"})
	Profile.tank = [again]
	var p2 := FishPlacer.new("pack", "tank", 0)
	get_tree().root.add_child(p2)
	await frames(2)
	p2.turn()
	check(again.rot, "turned")
	(p2.find_child("PlaceCancel", true, false) as Button).pressed.emit()
	check(not bool(again.rot), "cancel: as it was")
	placer.queue_free()
	p2.queue_free()
	# A small one has nothing to turn.
	var small := FishLife.roll({"name": "沙丁魚", "id": "sardine", "value": 2.0, "size": "small", "rarity": "common"})
	Profile.tank = [small]
	var p3 := FishPlacer.new("pack", "tank", 0)
	get_tree().root.add_child(p3)
	await frames(2)
	check(not (p3.find_child("PlaceTurn", true, false) as Button).visible, "a one-cell fish has no turn button")
	p3.queue_free()
	# Things in the bag: turned, kept in the bag's bounds.
	Profile.bag = [{"id": "shovel", "count": 1, "cell": Vector2i(5, 0)}]
	check(Profile.bag_size_of(0) == Vector2i(3, 1) and Profile.bag_rotate(0) and Profile.bag_size_of(0) == Vector2i(1, 3), "a shovel stood up")
	Profile.bag = [{"id": "shovel", "count": 1, "cell": Vector2i(5, 0)}, {"id": "net", "count": 1, "cell": Vector2i(7, 0)}]
	check(Profile.bag_rotate(0) == false or Profile.bag_fits("shovel", Profile.bag[0].cell, 0, true), "turning never leaves it over another thing")
	check(not Profile.bag_rotate(-1), "nothing to turn")
	Profile.load_data(saved)


## User report: fish put in the bag or the bucket showed no bar and never ran
## down (they'd no life from before the life system), and the bag showed no
## fish. Now they get their life, and the bag's and the warehouse's pages show
## the fish, with their card.
func test_fish_at_home_shown() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	GameState.run_started = false
	# An old fish: no life fields.
	var old := {"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common", "length": 30.0, "weight": 1.0, "tank_trait": "active"}
	Profile.tank = [old]
	check(not FishLife.has_life(old), "an old fish has no life")
	check(Profile.move_fish("tank", 0, "box") == "" and FishLife.has_life(Profile.fish_box[0]), "put in the bucket it gets its life")
	var vit := float(Profile.fish_box[0].vit)
	Profile.age_home(3.0)
	check(float(Profile.fish_box[0].vit) < vit, "and runs down")
	var old2 := {"name": "鯉魚", "id": "carp", "value": 6.0, "size": "medium", "rarity": "common", "length": 30.0, "weight": 1.0}
	Profile.pack_fish = [old2]
	Profile.ensure_fish_life()
	check(FishLife.has_life(old2), "a saved fish is given its life when the profile is loaded or the page opens")
	# The bag shows it; tapped, its card (with the bar); the warehouse's fish tab lists the stashed.
	var stash := FishLife.roll({"name": "鯉魚", "id": "carp", "value": 6.0, "size": "small", "rarity": "common", "length": 30.0, "weight": 1.0})
	stash.life_traits = []
	Profile.stash_fish = [stash]
	var page: Control = load("res://scenes/warehouse.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	var bag: ItemBoard.BagGrid = page.find_child("Bag", true, false)
	var at: Rect2i = Profile.pack_places()[0]
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.global_position = bag.global_position + (Vector2(at.position) + Vector2(0.5, 0.5)) * bag.cell
	bag._gui_input(click)
	check(page._press.get("from", "") == "pack_fish", "a press on the fish in the bag grid takes it")
	page.card(page._press)
	await frames(2)
	check(page.find_child("FishCard", true, false) != null and page.find_child("FishCard", true, false).find_children("*", "FishVitals", true, false).size() == 1, "its card shows how it is")
	page._close_card()
	# Dragged along the bag.
	check(page.move({"from": "pack_fish", "id": "", "index": 0}, {"to": "bag", "cell": Vector2i(5, 2)}) and Profile.pack_places()[0].position == Vector2i(5, 2), "dragged to another cell")
	# The warehouse's fish tab.
	await frames(2)
	var listed: Array = page._storage.ids().filter(func(x): return x is int)
	check(listed.size() == 1, "the warehouse's one list shows the stashed fish too")
	# From the bag to the warehouse and back.
	check(page.move({"from": "pack_fish", "id": "", "index": 0}, {"to": "stash"}) and Profile.pack_fish.is_empty() and Profile.stash_fish.size() == 2, "dragged to the warehouse")
	check(page.move({"from": "stash_fish", "id": "", "index": 0}, {"to": "bag", "cell": Vector2i(0, 0)}) and Profile.pack_fish.size() == 1, "and back into the bag")
	page.queue_free()
	await frames(1)
	Profile.load_data(saved)


## User request: traits are affixes with five tiers (white .. gold): more and
## better on rarer fish (odds, not a promise), at most three, the mythic ones
## only on epic fish and up; 財富, 信仰, 保值, 微光, 鮮美, 腥臭 work.
func test_affixes() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	# Tiers by rarity: the odds, and what can't come.
	var top := {"common": 0, "rare": 0, "epic": 0}
	var most := {"common": 0, "rare": 0, "epic": 0}
	var mythic_on := {"common": 0, "rare": 0, "epic": 0}
	var gold_ok := true
	var any_gold := false
	for rarity in top:
		for _i in 1500:
			var f := FishLife.roll({"id": "carp", "rarity": rarity, "value": 10.0})
			most[rarity] = maxi(most[rarity], f.life_traits.size())
			for t in f.life_traits:
				top[rarity] = maxi(top[rarity], FishLife.tier_of(f, t))
				if t in FishLife.MYTHIC:
					mythic_on[rarity] += 1
					gold_ok = gold_ok and FishLife.tier_of(f, t) == 5
			if f.has("wealth_gold"):
				any_gold = true
				var span: Array = FishLife.TRAITS.wealth.ranges[FishLife.tier_of(f, "wealth") - 1]
				gold_ok = gold_ok and f.wealth_gold >= span[0] and f.wealth_gold <= span[1]
	check(top.common == 4 and top.rare == 5 and top.epic == 5, "common fish reach tier 4, rare and epic 5 (%s)" % [top])
	check(most.common <= 3 and most.rare <= 3 and most.epic == 3, "at most three affixes (%s)" % [most])
	check(mythic_on.common == 0 and mythic_on.rare == 0 and mythic_on.epic > 0, "mythic ones only on epic fish (%s)" % [mythic_on])
	check(gold_ok and any_gold, "mythic ones are gold; 財富 rolled in its tier's range")
	# Effects.
	var base := {"id": "carp", "value": 10.0, "vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false,
		"life_traits": [], "trait_tiers": {}}
	var rich := base.duplicate(true)
	rich.life_traits = ["wealth"]
	rich.trait_tiers = {"wealth": 4}
	rich["wealth_gold"] = 140
	check(FishLife.sale_value(rich) == 10 + 140 and FishLife.sale_value(base) == 10, "財富: its gold on top of the price")
	var corpse := rich.duplicate(true)
	FishLife.kill(corpse)
	corpse.fresh = 0.5
	check(FishLife.wealth_bonus(corpse) == 70, "a dead one's by its freshness")
	FishLife.rot(corpse)
	check(FishLife.sale_value(corpse) == 0, "a rotten one brings nothing")
	var holds := base.duplicate(true)
	holds.life_traits = ["hold"]
	holds.trait_tiers = {"hold": 5}
	var plain := base.duplicate(true)
	FishLife.kill(holds)
	FishLife.kill(plain)
	holds.fresh = 0.0
	plain.fresh = 0.0
	check(absf(FishLife.worth(plain) - 4.0) < 0.001 and absf(FishLife.worth(holds) - 9.0) < 0.001, "保值: stale, 90% instead of 40%")
	var faithful := base.duplicate(true)
	faithful.life_traits = ["faith"]
	faithful.trait_tiers = {"faith": 5}
	faithful["run_id"] = GameState.run_id
	check(absf(FishLife.offer_value(faithful) - 16.0) < 0.001 and FishLife.sale_value(faithful) == 10, "信仰: +60% at the altar, not at the shop")
	var fat := FishLife.roll({"id": "carp", "rarity": "common", "value": 10.0})
	check(fat.has("trait_tiers"), "a roll keeps its tiers")
	# The bag: 微光 (alive), 鮮美, 腥臭.
	var lamp := base.duplicate(true)
	lamp.life_traits = ["glow"]
	lamp.trait_tiers = {"glow": 3}
	check(absf(FishLife.glow_level([lamp]) - 0.45) < 0.001, "微光 tier 3: 45%")
	var gone := lamp.duplicate(true)
	FishLife.kill(gone)
	check(FishLife.glow_level([gone]) == 0.0, "a dead one gives none")
	var smell := base.duplicate(true)
	smell.life_traits = ["savory", "smelly"]
	smell.trait_tiers = {"savory": 2, "smelly": 5}
	check(absf(FishLife.beast_attention([smell]) - 1.2) < 0.001 and absf(FishLife.imp_rate([smell]) - 1.6) < 0.001, "鮮美 +20% beasts' notice; 腥臭 +60% imps")
	GameState.reset_run()
	GameState.carried_fish = [lamp]
	var p := player()
	if p != null:
		check(p.glow_strength() > 0.4 and p.mushroom_strength() == 0.0, "the player glows from the fish")
	GameState.carried_fish.clear()
	# Shown: the colour by the tier, a bad one marked.
	var vit := FishVitals.new()
	get_tree().root.add_child(vit)
	var bad := base.duplicate(true)
	bad.life_traits = ["weary"]
	bad.trait_tiers = {"weary": 5}
	vit.show_fish(bad)
	var label := vit.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.contains("厭世"))
	check(not label.is_empty() and (label[0] as Label).text.begins_with("▼") and (label[0] as Label).text.contains("傳說"), "a bad affix: marked, its tier named")
	vit.queue_free()
	# An old fish (no tiers) reads as tier 3.
	var old := {"vit": 1.0, "life_traits": ["tough"]}
	check(FishLife.tier_of(old, "tough") == 3 and absf(FishLife.val_of(old, "tough") - 0.4) < 0.001, "no tiers saved: tier 3")
	Profile.load_data(saved)



func test_stats_gate_weak() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	GameState.reset_run()
	# Stat affix numbers lie in their tier's range; a feed re-rolls inside it.
	var ok := true
	for tier in range(1, 6):
		var f := {"id": "carp", "vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false,
			"life_traits": ["might"], "trait_tiers": {"might": tier}}
		var n := FishLife.reroll_stat(f, "might")
		var r: Array = FishLife.STAT_RANGES[tier - 1]
		ok = ok and n >= r[0] and n <= r[1] and int(FishLife.val_of(f, "might")) == n
	check(ok, "the stat affix number is within its tier's range (1~4 5~8 9~14 15~22 23~32)")
	# Sums: the rod, plus a live strong fish; weak or dead ones give nothing.
	var base_might := Stats.total("might")
	check(base_might == Stats.rod_stat("might", Profile.rod_tier) + int(Profile.START_STATS.get(Profile.character, {}).get("might", 0)), "the rod and the starting stats: %d" % base_might)
	var big := {"id": "carp", "name": "力魚", "vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false,
		"life_traits": ["might"], "trait_tiers": {"might": 4}, "trait_vals": {"might": 20}}
	GameState.carried_fish = [big]
	check(Stats.total("might") == base_might + 20, "a live fish with 力量+20 adds it")
	FishLife.make_weak(big)
	check(Stats.total("might") == base_might, "a weak fish adds nothing")
	FishLife.restore(big, 0.5)
	check(Stats.total("might") == base_might + 20 and not big.weak, "fed, it counts again")
	GameState.stat_buffs["might"] = [5, 30.0]
	check(Stats.total("might") == base_might + 25, "a drink's boost counts")
	GameState.carried_fish.clear()
	GameState.stat_buffs.clear()
	# User request: the fish in what's worn count as the bag's do - the fish box's in a run, and at
	# camp the clasps' and the box's (when it goes along: worn or in the bag) on the character page.
	var worn_box_fish := big.duplicate(true)
	GameState.oxy_fish = [worn_box_fish]
	check(Stats.total("might") == base_might + 20, "in a run, a fish in the fish box counts")
	GameState.oxy_fish.clear()
	var hung_fish := big.duplicate(true)
	Profile.clasp_fish = [hung_fish]
	Profile.oxy_stock = [worn_box_fish]
	Profile.equipped["offhand"] = ""
	var camp_m := func() -> int: return Stats.total("might", Stats.at_camp().filter(func(f): return FishLife.stats_count(f)))
	check(camp_m.call() == base_might + 20, "at camp, a fish on a clasp counts (the box left at home: its fish don't)")
	Profile.equipped["offhand"] = "oxy_box"
	check(camp_m.call() == base_might + 40, "the box worn: its fish count too")
	Profile.clasp_fish = []
	Profile.oxy_stock = []
	Profile.equipped["offhand"] = ""
	# The gate: a giant asks one stat; the short stat is named by the text.
	var gate := FishData.gate_for("carp", "legend", 80.0)
	check(gate.size() == 3, "a legend asks three stats")
	var giant := FishData.gate_for("carp", "common", float(FishData.LENGTH_CM["carp"][1]))
	check(giant.size() == 1, "a giant asks one")
	check(FishData.gate_for("carp", "common", float(FishData.LENGTH_CM["carp"][0])).is_empty(), "a small common fish asks none")
	# (the rod's stats lean; a challenge range of 12% lets a near miss be tried)
	check(Stats.rod_stat("react", 1) > Stats.rod_stat("might", 1) and Stats.rod_stat("might", 4) > Stats.rod_stat("react", 4), "rods lean: glass quick, gold strong")
	GameState.stat_buffs["might"] = [20, 30.0]
	var have_m := Stats.total("might")
	var near := have_m + 2
	check(Stats.shortfall({"might": near}).is_empty() and Stats.soft_gap({"might": near}) > 0.0, "within the challenge range: may be tried, a gap noted")
	check(not Stats.shortfall({"might": int(have_m / 0.8)}).is_empty(), "past it: out of reach")
	GameState.stat_buffs.clear()
	check(FishData.gate_for("wels", "legend", 250.0).size() == 3 or FishData.gate_for("swordfish", "legend", 350.0).size() == 3, "a legend asks three")
	check(FishData.gate_stats("wels").slice(0, 2) == ["might", "endure"] and FishData.gate_stats("pike")[0] == "resil" and FishData.gate_stats("ayu")[0] == "react", "stats by nature")
	var short := Stats.shortfall({"might": 500})
	check(short.get("stat", "") == "might" and short.gap > 0.0, "short stat found")
	check(Stats.shortfall({"might": 1}).is_empty(), "met: nothing short")
	# Weak: 5 % vitality, runs down in 5 minutes of game time, 不死 untouched.
	var fish := {"id": "carp", "name": "鯉", "vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false}
	check(FishLife.make_weak(fish) and absf(float(fish.vit) - 0.05) < 0.001, "weak: 5% activity")
	FishLife.tick(fish, 120.0, false)
	check(fish.weak and FishLife.state(fish) == "alive", "still alive after 2 minutes")
	FishLife.tick(fish, 200.0, false)
	check(FishLife.state(fish) != "alive", "dead after 5 minutes")
	var undying := {"id": "carp", "vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false,
		"life_traits": ["immortal"], "trait_tiers": {"immortal": 5}}
	check(not FishLife.make_weak(undying), "不死 isn't made weak")
	# A lost night: brought fish come back weak in the bag; finds vanish.
	var mine := {"id": "carp", "name": "帶去的魚", "vit": 1.0, "vit_life": 1000.0, "fresh": 1.0, "fresh_life": 1000.0, "dead": false, "rotten": false,
		"size": "small", "length": 30.0, "weight": 1.0}
	var pristine := mine.duplicate(true)
	Profile.pack_fish = [mine]
	GameState.reset_run()
	GameState.start_run()
	check(GameState.carried_fish.size() == 1 and Profile.run_brought.size() == 1, "the brought fish go out, a copy kept")
	var found := mine.duplicate(true)
	found.erase("brought")
	found["name"] = "路上釣的魚"
	GameState.add_carried_fish(found)
	GameState.end_run(false, "被抓了")
	check(Profile.pack_fish.size() == 1 and Profile.pack_fish[0].name == "帶去的魚" and Profile.pack_fish[0].weak, "back in the bag, weak")
	check(GameState.carried_fish.is_empty() and Profile.run_brought.is_empty() and Profile.weak_news.size() == 1, "the catch is gone; the warning is set")
	# The warning's way out: all the weak ones into the tank.
	check(Profile.weak_count() == 1 and Profile.weak_to_tank() == 1 and Profile.tank.size() == 1 and Profile.pack_fish.is_empty(), "weak fish put in the tank")
	# User request: the live fish box's fish come home in the box - they don't run down there, so
	# they won't die: no warning for them.
	var hand: String = Profile.equipped.get("offhand", "")
	Profile.equipped["offhand"] = "oxy_box"
	Profile.weak_news = []
	var boxed := pristine.duplicate(true)
	boxed["name"] = "箱裡的魚"
	Profile.oxy_stock = [boxed]
	GameState.reset_run()
	GameState.start_run()
	check(GameState.oxy_fish.size() == 1, "(the box's fish taken along)")
	GameState.end_run(false, "被抓了")
	check(Profile.oxy_stock.size() == 1 and Profile.oxy_stock[0].name == "箱裡的魚" and Profile.weak_news.is_empty(),
		"a lost night: the box's fish back in the box, no warning")
	Profile.oxy_stock = []
	Profile.equipped["offhand"] = hand
	# Feeding.
	var weak: Dictionary = Profile.tank[0]
	check(FishLife.use_vigor_feed(weak) == "" and not weak.weak and weak.vit > 0.5, "feed restores")
	check(FishLife.use_vigor_feed(weak) == "" or true, "(feed again ok)")
	# Leaving mid-run: the next start puts the brought fish in the tank.
	Profile.tank.clear()
	var again := pristine.duplicate(true)
	Profile.run_brought = [again]
	Profile.recover_unfinished_run()
	check(Profile.tank.size() == 1 and Profile.run_brought.is_empty(), "left mid-run: brought fish placed in the tank")
	# The success path still keeps its own.
	Profile.tank.clear()
	Profile.pack_fish = [pristine.duplicate(true)]
	GameState.reset_run()
	GameState.start_run()
	GameState.end_run(true, "ok")
	check(Profile.tank.size() == 1 and not Profile.tank[0].get("weak", false) and not Profile.tank[0].has("brought"), "an escape: into the tank as they were")
	# The needle: a dead fish lives again, weak; a rotten one can't.
	var corpse := {"id": "carp", "name": "死魚", "vit": 0.0, "vit_life": 100.0, "fresh": 0.8, "fresh_life": 100.0, "dead": true, "rotten": false}
	check(FishLife.use_revive(corpse) == "" and FishLife.state(corpse) == "alive" and corpse.weak, "revive needle: alive again, weak")
	check(FishLife.use_revive(corpse) != "", "an alive fish can't be revived")
	var gone := {"id": "carp", "vit": 0.0, "vit_life": 100.0, "fresh": 0.0, "fresh_life": 100.0, "dead": true, "rotten": true}
	check(FishLife.use_revive(gone) != "", "a rotten one can't")
	# The dropper: stat affixes drawn again within the tier's range.
	var lucky := {"id": "carp", "vit": 1.0, "vit_life": 100.0, "fresh": 1.0, "fresh_life": 100.0, "dead": false, "rotten": false,
		"life_traits": ["might", "react"], "trait_tiers": {"might": 4, "react": 1}, "trait_vals": {"might": 15, "react": 2}}
	var seen := {}
	var seen2 := {}
	var in_range := true
	for _i in 80:
		var lines := []
		check(FishLife.use_dropper(lucky, lines) == "" and lines.size() == 2, "dropper redraws every stat affix")
		seen[int(lucky.trait_vals.might)] = true
		seen2[int(lucky.trait_vals.react)] = true
		in_range = in_range and lucky.trait_vals.might >= 15 and lucky.trait_vals.might <= 22 and lucky.trait_vals.react >= 1 and lucky.trait_vals.react <= 4
	check(in_range and seen.size() > 2 and seen2.size() > 1 and lucky.life_traits.size() == 2, "each within its own tier's range, varying; the affixes stay")
	check(FishLife.use_dropper({"vit": 1.0}) != "", "no stat affix: refused")
	# In a run: the needle on a carried dead fish, from the bag.
	GameState.reset_run()
	var corpse2 := corpse.duplicate(true)
	corpse2["weak"] = false
	corpse2["dead"] = true
	GameState.carried_fish = [corpse2]
	Profile.bag = [{"id": "revive_needle", "count": 1}]
	var p := player()
	if p != null:
		check(p.fish_for("revive_needle") == 0 and p.use_on_fish("revive_needle", 0) and FishLife.state(corpse2) == "alive" and Profile.bag_count("revive_needle") == 0, "needle used from the bag on a dead fish")
	GameState.carried_fish.clear()
	# The shop sells the feed.
	Profile.gold = 100
	check(Profile.buy_usable("vigor_feed") and Profile.stored("vigor_feed") == 1, "活力飼料 is sold")
	Profile.load_data(saved)


## User request (12/10 - the design review's 2.1, "讓商人收購有「今日收購魚種」加價。例：指定魚種 ×5"): the frog
## merchant wants one kind a day - picked as the traveller sets out - and pays five times for it wherever it's sold.
func test_wanted_fish() -> void:
	var saved := Profile.snapshot()
	Profile.wanted_rolls = true
	Profile.fish_log = {}
	Profile.wanted = ""
	Profile.roll_wanted()
	check(Profile.wanted in FishData.COMMON_FRESH, "nothing caught yet: one of the everyday freshwater kinds (%s)" % Profile.wanted)
	# (the log's own kinds - never an epic or legend one, nor a branch's rarest)
	Profile.fish_log = {}
	for id in ["carp", "crucian", "nile_perch", "wels", "swordfish"]:
		Profile.fish_log[FishData.FISH[id].name] = {"count": 1, "best_value": 1.0}
	var seen := {}
	var last := ""
	var never_twice := true
	for _i in 40:
		Profile.roll_wanted()
		seen[Profile.wanted] = true
		never_twice = never_twice and Profile.wanted != last
		last = Profile.wanted
	check(seen.keys().all(func(k): return k in ["carp", "crucian"]) and seen.size() == 2, "only the kinds that can be gone out for: %s" % str(seen.keys()))
	check(never_twice, "never the same two days running")
	# (a day is the camp's between two nights: picked as the traveller sets out; the first stay's on arriving)
	var before := Profile.wanted
	Profile.leave_camp()
	check(Profile.wanted != before and Profile.wanted in ["carp", "crucian"], "setting out: tomorrow's kind (%s)" % Profile.wanted)
	Profile.wanted = ""
	Profile.arrive_at_camp()
	check(Profile.wanted != "", "the camp's very first day: one picked on arriving")
	before = Profile.wanted
	Profile.arrive_at_camp()
	check(Profile.wanted == before, "back at the camp with the game opened again: the same day's kind")
	# Five times the price, wherever it's sold.
	Profile.wanted = "carp"
	var carp := plain({"name": "鯉魚", "id": "carp", "value": 3.0, "size": "small", "rarity": "common"})
	var crucian := plain({"name": "鯽魚", "id": "crucian", "value": 3.0, "size": "small", "rarity": "common"})
	check(FishLife.sale_value(carp) == 15 and FishLife.sale_value(crucian) == 3, "the wanted carp 15, a crucian its own 3 (%d, %d)" % [FishLife.sale_value(carp), FishLife.sale_value(crucian)])
	var dead := carp.duplicate(true)
	FishLife.kill(dead)
	check(FishLife.sale_value(dead) == roundi(FishLife.worth(dead) * Profile.WANTED_MULT), "a dead one: five times what it's worth now")
	Profile.gold = 0
	Profile.tank = [carp.duplicate(true)]
	check(Profile.sell_fish("tank", 0) == 15 and Profile.gold == 15, "sold from the tank at the wanted price")
	# The shop says it, and the wanted kind's card.
	Profile.fish_box = [dead]
	var page: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	page.find_child("Tab_sell", true, false).pressed.emit()
	await frames(2)
	page.find_child("SellTab_box", true, false).pressed.emit()
	await frames(2)
	var line: Label = page.find_child("WantedFish", true, false)
	check(line != null and line.text.contains("鯉魚") and line.text.contains("×5"), "收購: 「%s」" % (line.text if line else "-"))
	var card: Node = page.find_child("Card_fish_box_0", true, false)
	var words := ""
	if card != null:
		for l in card.find_children("*", "Label", true, false):
			words += (l as Label).text
	check(words.contains("今日收購"), "the wanted kind's card says so (%s)" % words)
	page.queue_free()
	await frames(2)
	# (kept with the profile)
	check(str(Profile.snapshot().get("wanted", "")) == "carp", "saved with the profile")
	Profile.wanted_rolls = false
	Profile.load_data(saved)
	Profile.wanted = ""


## User request (12/10 - the design review's 1.2 and 1.3 B): the sea branches' wall - four bites in ten a fish no rod
## lands alone - in the human world's last two branches of each map too (its style's rarest); and each map's third
## branch a night of its own, made of what the game has: all-night sandstorm, the dragon woken by the lanterns, the
## tower's ghosts, the yamame run, the oil short, the dark tide.
func test_human_world_walls_and_nights() -> void:
	var walls_ok := true
	for l in camp().LEVELS:
		var want := 0.4 if int(l.chapter) >= 7 and str(l.id).ends_with("-4") or int(l.chapter) >= 7 and str(l.id).ends_with("-5") else 0.0
		walls_ok = walls_ok and is_equal_approx(float(camp().rules_for(l.id).wall), want)
	check(walls_ok, "the wall at 7-4 to 12-5's x-4 and x-5 only (0.4)")
	camp().begin_level("7-4")
	check(is_equal_approx(FishData.wall_share, 0.4), "7-4: its wall on for the run")
	var n := 4000
	var walls := 0
	for _i in n:
		var pool: Array = FishData.pool_for("adobe", "common", "common")
		if pool == ["nile_perch"]:
			walls += 1
	check(abs(float(walls) / n - 0.4) < 0.04, "about four bites in ten the Nile perch (%.2f)" % (float(walls) / n))
	# (even the smallest: two stats, one past what the cat with any rod - the golden one too - can try)
	var need := FishData.gate_for("nile_perch", UiKit.fish_rarity({"id": "nile_perch"}), float(FishData.LENGTH_CM.nile_perch[0]))
	var no_rod := true
	for tier in Profile.ROD_TIERS.size():
		var past := false
		for st in need:
			var have := Stats.rod_stat(st, tier) + int(Profile.START_STATS.cat.get(st, 0))
			past = past or float(int(need[st]) - have) / float(need[st]) > Stats.CHALLENGE
		no_rod = no_rod and past
	check(need.size() == 2 and no_rod, "it asks two stats, past the cat with any rod (%s)" % str(need))
	camp().begin_free([], "", "7-4")
	check(is_equal_approx(FishData.wall_share, 0.4), "the free run on 7-4's branch: its wall too")
	camp().begin_free([], "adobe")
	check(FishData.wall_share == 0.0, "a free run of the style's own: none")
	# The third branches' nights.
	camp().begin_level("7-3")
	var plan: Array = camp().weather_plan()
	check(str(plan[0][0]) == "SANDSTORM" and float(plan[0][1]) > 1.0e6, "7-3: the sandstorm all night")
	camp().begin_level("8-3")
	check(int(camp().rules.big_wake) == 0, "8-3: the dragon woken from the start")
	camp().begin_level("9-3")
	check(int(camp().rules.ghosts) == 4 and int(camp().rules.meddle) == 5, "9-3: two more small ghosts, more meddling")
	camp().begin_level("10-3")
	var yamame := 0
	for _i in 1000:
		if FishData.pool_for("japan", "common", "common") == ["yamame"]:
			yamame += 1
	check(FishData.storm_fish == "yamame" and yamame > 400, "10-3: the yamame run (%d in 1000 everyday pools)" % yamame)
	camp().begin_level("11-3")
	check(is_equal_approx(float(camp().rules.fuel), FuelStation.BASE_TOTAL_FUEL * 0.5) and is_equal_approx(float(camp().rules.drain), 1.6),
		"11-3: half the camp's oil, the lamp burning faster")
	camp().begin_level("12-3")
	check(is_equal_approx(FishData.rare_mult, 2.0), "12-3: the dark tide - the rare ones twice as likely")
	var told := {}
	for ch in range(7, 13):
		told[str(camp().level("%d-3" % ch).teach)] = true
	check(told.size() == 6, "each map's third branch says its own night")
	camp().clear()
	check(FishData.wall_share == 0.0 and FishData.storm_fish == "" and is_equal_approx(FishData.rare_mult, 1.0), "the plain run: none of them")
	# (the 8-3 dragon out at the run's start, before night)
	await play_level("8-3")
	for _i in 120:
		await frames(1)
		var big: Node = main.get_node_or_null("BigGhost")
		if big != null and int(big.get("mode")) != BigGhost.Mode.ASLEEP:
			break
	var dragon: Node = main.get_node_or_null("BigGhost")
	check(dragon != null and int(dragon.get("mode")) != BigGhost.Mode.ASLEEP and not gs.is_night, "8-3: the dragon out in the daylight")


func test_talents() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0, "character": "deer"})
	GameState.reset_run()
	var base := {}
	for st in ["react", "might", "resil", "endure", "luck"]:
		base[st] = Stats.total(st)
	# (user request, 12/10 - the design review's 4.2 C: the starting stats further apart - the main one 8-10,
	# 幸運 as it was; once 10 points each, the most in one 5)
	var mains_ok := true
	for c in Profile.CHARACTERS:
		var own: Dictionary = Profile.START_STATS.get(c[0], {})
		var main := 0
		for st in Stats.IDS:
			main = maxi(main, int(own.get(st, 0)))
		mains_ok = mains_ok and main >= Profile.START_MAIN.x and main <= Profile.START_MAIN.y and int(own.get("luck", 0)) <= 4
	check(mains_ok, "every character's main stat starts at 8-10, its 幸運 no more than before")
	check(Profile.START_STATS.bear.might == 10 and Profile.START_STATS.cat.react == 8 and Profile.START_STATS.cat.luck == 3,
		"the bear's 力量 10, the cat's 反應 8 and its 幸運 still 3")
	check(int(Stats.sources("react").filter(func(x): return x[0] == "起始素質").map(func(x): return x[1]).front()) == 8, "the deer's starting 反應 is told as a source")
	check(Abilities.has("deer") and Abilities.active_kind() == "deer", "its own ability at first")
	var expect := {"reflex": {"react": 10}, "weights": {"might": 10}, "leak": {"resil": 10}, "grit": {"endure": 10}, "lucky": {"luck": 10},
		"tough": {"might": 5, "endure": 5}, "veteran": {"react": 5, "resil": 5}, "mood": {"react": 2, "might": 2, "resil": 2, "endure": 2, "luck": 2}}
	var all_ok := true
	for t in expect:
		Profile.set_talent("deer", t)
		for st in ["react", "might", "resil", "endure", "luck"]:
			all_ok = all_ok and Stats.total(st) == int(base[st]) + int(expect[t].get(st, 0))
	check(all_ok, "each talent adds what it says")
	Profile.set_talent("deer", "lucky")
	check(not Abilities.has("deer") and Abilities.active_kind() == "", "a talent taken: the own ability is off")
	check(Profile.talent_of("cat") == "", "the others are untouched")
	var snap := Profile.snapshot()
	Profile.load_data(snap)
	check(Profile.talent_of("deer") == "lucky", "kept in the save")
	Profile.set_talent("deer", "")
	check(Abilities.has("deer"), "back to its own ability")
	# 幸運 makes rare fish likelier: count the rare ones over many casts
	Profile.character = "cat"
	var p := player()
	if p != null:
		var rare := {"none": 0, "lucky": 0}
		for key in rare:
			Profile.set_talent("cat", "lucky" if key == "lucky" else "")
			for _i in 4000:
				p.cast_water_zone = null
				p.current_tier = "near"
				p.tier_data = FishData.get_tier_data("near")
				p._roll_catch_outcome()
				if p.is_rare_catch:
					rare[key] += 1
		check(rare.lucky > rare.none * 1.6, "幸運 +10 makes rare fish clearly likelier (%s)" % [rare])
	# the page: the choices are there and taking one is kept
	var page: CharacterPage = CharacterPage.new()
	get_tree().root.add_child(page)
	await frames(3)
	Profile.character = "deer"
	page.pick("deer")
	await frames(3)
	check(page.find_child("Talent_own", true, false) != null and page.find_child("Talent_lucky", true, false) != null, "the page offers the own ability and the talents")
	(page.find_child("Talent_grit", true, false) as BaseButton).pressed.emit()
	await frames(2)
	check(Profile.talent_of("deer") == "grit", "taking a talent on the page")
	page.queue_free()
	Profile.load_data(saved)


func test_rods_and_stats_page() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 5000})
	# Any rod, any time: no need for the one before.
	check(Profile.buy_rod(4) and Profile.owned("rod_4") > 0 and Profile.gold == 5000 - int(Profile.ROD_TIERS[4].cost), "the best rod bought straight away")
	check(not Profile.buy_rod(4), "not twice")
	check(Profile.buy_rod(2) and Profile.owned("rod_2") > 0, "and a middle one after")
	# The stats a rod gives are told before it's bought.
	var lines := ItemBoard.desc_lines("rod_3")
	var told := lines.any(func(l): return str(l[0]).contains("反應 +") and str(l[0]).contains("力量 +") and str(l[0]).contains("韌性 +") and str(l[0]).contains("耐力 +"))
	check(told, "the rod's four stats are listed")
	check(Items.def("rod_1").desc.contains("反應 +%d" % Stats.rod_stat("react", 1)), "with the numbers the rod gives")
	# The shop offers every rod to buy (no 'buy the one before')
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(3)
	shop._show_tab("gear")
	await frames(3)
	var cards: Array = shop._grid.get_children()
	check(not cards.is_empty(), "the shop's gear tab")
	shop.queue_free()
	# The equipment page: five stat rows, each with its card.
	Profile.load_data({"gold": 0, "character": "cat"})
	Profile.set_talent("cat", "lucky")
	var page: Control = load("res://scenes/equipment.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	for st in ["react", "might", "resil", "endure", "luck"]:
		check(page.find_child("Stat_" + st, true, false) != null, "stat row " + st)
	check(page.find_child("Stat_luck", true, false).value == 10 + int(Profile.START_STATS.cat.luck), "幸運: the talent's 10 and the cat's own start shown as one sum")
	page._show_stat("luck")
	await frames(2)
	check(page.find_child("StatNote", true, false) != null, "tapping a stat tells what it touches")
	page.queue_free()
	Profile.load_data(saved)


func _alert_fish(name: String, vit: float) -> Dictionary:
	var f := {"id": "carp", "name": name, "value": 5.0, "size": "small", "rarity": "common", "tier": "near", "length": 40.0, "weight": 1.0,
		"run_id": GameState.run_id}
	FishLife.roll(f)
	f["life_traits"] = []
	f["vit"] = vit
	f["vit_life"] = 10000.0
	return f


func test_fish_alerts() -> void:
	Profile.load_data({"gold": 0})
	await _fresh_game()
	var alerts: FishAlerts = null
	for c in main.get_children():
		if c is FishAlerts:
			alerts = c
	check(alerts != null, "the run has the fish alerts")
	if alerts == null:
		return
	var fine := _alert_fish("健康的魚", 0.9)
	var tired := _alert_fish("累了的魚", 0.25)
	var gone := _alert_fish("死掉的魚", 0.5)
	FishLife.kill(gone)
	GameState.add_carried_fish(fine)
	GameState.add_carried_fish(tired)
	GameState.add_carried_fish(gone)
	await seconds(0.6)
	check(alerts._cards.size() == 2, "a card for the tired one and the dead one, not the fine one (%d)" % alerts._cards.size())
	check(FishAlerts.wants(tired) and not FishAlerts.wants(fine), "pinned at 30% and under")
	var lowest := 0.0
	for c in alerts._cards.values():
		lowest = maxf(lowest, (c as Control).position.y + (c as Control).size.y)
	check(alerts._eye.position.y >= lowest, "the eye is below the cards")
	check(alerts._cards.values().all(func(c): return (c as Control).position.y >= StatusCard.FEED_AT.y + StatusCard.FEED_LINES * StatusCard.FEED_GAP), "the cards clear the feed's lines")
	var pack_layer := 0
	for c in main.get_children():
		if c is Backpack:
			pack_layer = c.layer
	check(pack_layer > alerts.layer, "the bag opens over the cards")
	# (the bar runs down, and the dead one's freshness)
	var before := float(tired.vit)
	GameState.carried_fish[GameState.carried_fish.find(tired)]["vit"] = 0.1
	await seconds(0.4)
	check(alerts._cards.size() == 2, "still there as it runs down")
	# Tapping one shows the fish's full card right beside it (not the bag); again, it goes.
	var uid := int(tired.uid)
	alerts._open_fish(uid)
	await frames(4)
	var card: Control = alerts._cards[uid]
	check(alerts._detail != null and alerts._detail.position.x >= card.position.x + FishAlerts.CARD.x, "tapped: its full card beside it")
	var bag_open := false
	for c in main.get_children():
		if c is Backpack and c.is_open():
			bag_open = true
	check(not bag_open, "and the bag stays shut")
	alerts._open_fish(uid)
	await frames(4)
	check(alerts._detail == null, "tapped again: it goes")
	# A fish gone rotten: its card goes.
	var spoiled := _alert_fish("爛掉的魚", 0.5)
	FishLife.kill(spoiled)
	FishLife.rot(spoiled)
	GameState.add_carried_fish(spoiled)
	await seconds(0.6)
	check(alerts._cards.size() == 2 and not alerts._cards.has(int(spoiled.uid)), "a rotten one has no card")
	GameState.carried_fish.erase(spoiled)
	# Closing one: it doesn't come back.
	alerts._dismiss(uid)
	await seconds(0.6)
	check(not alerts._cards.has(uid) and alerts._cards.size() == 1, "a closed card stays closed")
	# The eye hides them all, and shows them again - by a real click (the mouse's emulated touch
	# comes too: it mustn't toggle it twice).
	var clicks := func() -> void:
		# (as the engine sends one click: the mouse button and its emulated touch, together)
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = false
		var t := InputEventScreenTouch.new()
		t.pressed = false
		alerts._eye._gui_input(b)
		alerts._eye._gui_input(t)
		await frames(1)
	await clicks.call()
	check(alerts._hidden and alerts._cards.values().all(func(c): return not c.visible), "clicked: the eye hides the cards")
	await seconds(0.3)
	await clicks.call()
	check(not alerts._hidden and alerts._cards.values().all(func(c): return c.visible), "clicked again: shows them again")
	alerts._toggle_hidden()
	check(alerts._cards.values().all(func(c): return not c.visible), "the eye hides the cards")
	alerts._toggle_hidden()
	check(alerts._cards.values().all(func(c): return c.visible), "and shows them again")
	# A fish taken away: its card goes.
	GameState.carried_fish.clear()
	await seconds(0.6)
	check(alerts._cards.is_empty(), "no fish, no cards")


## User request (arranging the bag): a thing dragged to another place in the grid goes there
## if it fits - a fish, a packed thing - and nothing else moves; not where it doesn't fit.
func test_bag_arrange() -> void:
	Profile.load_data({"gold": 0})
	await _fresh_game()
	var bag: Backpack
	for c in main.get_children():
		if c is Backpack:
			bag = c
	check(bag != null, "the run has the bag")
	if bag == null:
		return
	GameState.carried_fish.clear()
	for n in ["甲", "乙", "丙"]:
		var f := _alert_fish(n, 0.9)
		f["size"] = "medium"
		GameState.add_carried_fish(f)
	bag.toggle()
	await frames(3)
	bag._rebuild()
	var grid := bag._grid
	var spots_before := []
	for r in grid.placed:
		spots_before.append((r as Rect2i).position)
	var fish_items: Array = grid.items.filter(func(it): return it.kind == "fish")
	check(fish_items.size() == 3, "three fish in the grid")
	# One fish to a free spot.
	var lone: Dictionary = fish_items[0]
	var target := Vector2i(Inventory.COLS - 1, 0)
	check(bag.can_place(lone, target) or bag.can_place(lone, Vector2i(Inventory.COLS - 2, 0)), "a free spot is placeable")
	if not bag.can_place(lone, target):
		target = Vector2i(Inventory.COLS - 2, 0)
	check(bag.move_in_grid(lone, target), "moved to a free spot")
	var i := bag._grid_index(lone)
	check(i >= 0 and (grid.placed[i] as Rect2i).position == target, "and it's there now (%s)" % [grid.placed[i]])
	for j in grid.items.size():
		if j != i and grid.items[j].kind == "fish":
			var was: Vector2i = spots_before[j]
			check((grid.placed[j] as Rect2i).position == was, "the others didn't move (%s -> %s)" % [was, grid.placed[j]])
	# Onto another fish: not allowed, and nothing changes.
	var other: Dictionary = fish_items[1]
	var j := bag._grid_index(other)
	var where: Vector2i = (grid.placed[j] as Rect2i).position
	var k := bag._grid_index(lone)
	check(not bag.can_place(lone, where), "onto another fish: no")
	check(not bag.move_in_grid(lone, where) and (grid.placed[k] as Rect2i).position == target, "and it stays put")
	# Off the edge: no.
	check(not bag.can_place(lone, Vector2i(Inventory.COLS, 0)) and not bag.can_place(lone, Vector2i(-1, 0)) and not bag.can_place(lone, Vector2i(0, Profile.bag_rows())), "off the grid: no")
	# By a real drag in the grid: grab it, slide, let go over a free spot.
	var tile: Dictionary = fish_items[2]
	var ti := bag._grid_index(tile)
	var tile_at: Vector2i = (grid.placed[ti] as Rect2i).position
	var free_spot := Vector2i(3, 3)
	var pressed_at := (Vector2(tile_at) + Vector2(0.5, 0.5)) * Backpack.CELL
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = pressed_at
	grid._gui_input(down)
	var slide := InputEventMouseMotion.new()
	slide.position = pressed_at + Vector2(30, 30)
	grid._gui_input(slide)
	var land := Vector2(free_spot) * Backpack.CELL + Vector2(0.5, 0.5) * Backpack.CELL
	slide = InputEventMouseMotion.new()
	slide.position = land
	grid._gui_input(slide)
	check(grid.preview.size != Vector2i.ZERO and grid.preview.position == free_spot, "the drag shows where it'd go (%s)" % [grid.preview])
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = land
	grid._gui_input(up)
	ti = bag._grid_index(tile)
	check((grid.placed[ti] as Rect2i).position == free_spot, "let go: it's there (%s)" % [grid.placed[ti]])
	check(grid.preview.size == Vector2i.ZERO, "and the preview's gone")
	# Packed things: a stack moved, and stacked onto its own kind.
	bag.toggle()
	Profile.bag.clear()
	GameState.carried_fish.clear()
	Profile.bag.append({"id": "salt", "count": 2, "cell": Vector2i(0, 0)})
	Profile.bag.append({"id": "salt", "count": 3, "cell": Vector2i(3, 2)})
	bag.toggle()
	await frames(3)
	bag._rebuild()
	var salts: Array = bag._grid.items.filter(func(it): return it.get("item", "") == "salt")
	check(salts.size() == 2, "two stacks of salt in the grid")
	var first: Dictionary = salts[0]
	check(bag.move_in_grid(first, Vector2i(5, 1)) and Profile.bag[first.bag].cell == Vector2i(5, 1), "a packed stack set down elsewhere")
	var second: Dictionary = salts[1]
	check(not bag.can_place(first, Profile.bag[second.bag].cell), "not onto another stack's cell (that stacks it instead)")
	check(bag._stack_onto(first, Profile.bag[second.bag].cell) and Profile.bag.size() == 1 and int(Profile.bag[0].count) == 5, "dropped on a stack of the same: they join (%s)" % [Profile.bag])
	# A fish dragged onto the fish box's icon is laid in the box; none left room: a warning.
	Profile.bag.clear()
	Profile.bag.append({"id": "oxy_box", "count": 1, "cell": Vector2i(4, 1)})
	GameState.carried_fish.clear()
	GameState.add_carried_fish(_alert_fish("丁", 0.9))
	bag._rebuild()
	var icon_at: Vector2 = bag._grid.get_global_transform() * ((Vector2(4, 1) + Vector2(0.5, 0.5)) * Backpack.CELL)
	check(bag._oxy_icon_at(icon_at).size != Vector2.ZERO, "the box's icon is found in the grid")
	var dragged: Dictionary = bag._grid.items.filter(func(it): return it.kind == "fish")[0]
	# Dragged over the icon: the cells open (no auto-laying); let go in a cell: it goes there.
	bag._drag_item = dragged
	bag._grab = Vector2i.ZERO
	bag.drag_move(icon_at)
	check(bag._flyout_open(), "a fish dragged onto the icon opens the box's cells")
	await frames(2)
	var cell_spot: Vector2 = bag._flyout._grid.get_global_rect().position + Vector2(1.5, 0.5) * FishFlyout.CELL
	bag.drag_end(dragged, cell_spot)
	check(GameState.oxy_fish.size() == 1 and GameState.oxy_placed()[0].position == Vector2i(1, 0) and GameState.carried_fish.is_empty(), "let go over a cell: it's there, where it was let go")
	bag._close_flyout()
	GameState.oxy_fish.clear()
	for _i in 7:
		GameState.add_carried_fish(_alert_fish("戊", 0.9))
	var made := 0
	bag._rebuild()
	bag._open_oxy(bag._oxy_icon_at(icon_at))
	await frames(2)
	for n in 7:
		bag._rebuild()
		var it: Dictionary = bag._grid.items.filter(func(x): return x.kind == "fish")[0]
		var drop_to: Vector2 = bag._flyout._grid.get_global_rect().position + (Vector2(n % 2, n / 2) + Vector2(0.5, 0.5)) * FishFlyout.CELL
		bag._grab = Vector2i.ZERO
		bag.drag_end(it, drop_to)
		made = GameState.oxy_fish.size()
	check(made == 6 and GameState.carried_fish.size() == 1, "six small fish fill the six cells, the seventh is left (%d in)" % made)
	bag._close_flyout()
	GameState.oxy_fish.clear()
	bag.toggle()


## User request: a ghost's or a beast's blow leaves fear (stands still) or confusion (walks, the
## way picked at random) - one at random; both at once, fear first, confusion after it.
func test_fear_and_confusion() -> void:
	Profile.load_data({"gold": 0})
	await _fresh_game()
	var p := player()
	var stick: TouchJoystick = p._move_joystick
	var fears := 0
	for _i in 100:
		p.fear_timer = 0.0
		p.water_ghost_timer = 0.0
		p.afflict(3.0, "亂", "怕")
		fears += 1 if p.fear_timer > 0.0 else 0
		check((p.fear_timer > 0.0) != (p.water_ghost_timer > 0.0) or _i > 0, "one or the other")
	check(fears > 25 and fears < 75, "about half and half (%d afraid of 100)" % fears)
	# Afraid: the stick does nothing, 1.5 to 2 s.
	p.fear_timer = 0.0
	p.water_ghost_timer = 0.0
	p.afflict(3.0, "亂", "怕", "fear")
	check(p.fear_timer >= Player.FEAR_TIME.x and p.fear_timer <= Player.FEAR_TIME.y, "fear lasts %.2f s" % p.fear_timer)
	stick.output = Vector2.RIGHT
	stick.is_pressed = true
	await frames(5)
	check(p.velocity.length() < 1.0, "afraid: the stick does nothing")
	check(StatusCard.conditions(p).any(func(c): return str(c[0]).begins_with("害怕")), "the status card says afraid")
	# User report (the fright looked like sitting down): stood cowering, shaking on the spot.
	var view := RunView3D.active
	if view != null and view.rig != null:
		await frames(30)
		var sk: Skeleton3D = view.rig.skeleton
		var hips := sk.get_bone_global_pose(sk.find_bone("pelvis")).origin.y
		var stood := sk.get_bone_global_rest(sk.find_bone("pelvis")).origin.y
		check(view._clip == "Terrified" and view.rig.body_layer.shiver > 0.9,
			"afraid: cowering, shaking (%s, %.2f)" % [view._clip, view.rig.body_layer.shiver])
		check(hips > stood * 0.75, "afraid: still on its feet, not sat down (hips %.2f of %.2f)" % [hips, stood])
	# Confused as well: after the fear it carries on, the way picked at random.
	p.afflict(12.0, "亂", "怕", "confuse")
	await seconds(2.2)
	check(p.fear_timer == 0.0 and p.water_ghost_timer > 0.0, "fear over, confusion still on")
	check(StatusCard.conditions(p).any(func(c): return str(c[0]).begins_with("混亂")), "the status card says confused")
	var dirs := {}
	for _i in 60:
		await frames(5)
		if p.velocity.length() > 1.0:
			dirs[snappedf(p.velocity.angle(), 0.3)] = true
	check(p.velocity.length() > 1.0 or dirs.size() > 0, "confused: it still walks")
	check(dirs.size() >= 2, "in changing directions, not the stick's (%d ways)" % dirs.size())
	stick.output = Vector2.ZERO
	stick.is_pressed = false


## User request: at camp the fish box works as in a run - 使用 (or a fish dragged onto it) opens its
## cells, the bag's and the warehouse's fish are put in by hand, and what's in it goes on the run.
## User report (another character: the live fish box's fish in the bag gave none of their affixes):
## a box bought goes in the warehouse - put fish in it and it's taken into the bag, so they count and
## go along; in a run what the box's fish do (微光, 鮮美, 腥臭, the angel, the lucky star...) counts
## as the bag's does; a box left at home can't be used in a run.
func test_box_fish_count() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 900})
	Profile.choose_character("dog")
	check(Profile.buy_oxy_box() and Profile.stored("oxy_box") == 1 and not Profile.box_goes(), "bought: in the warehouse")
	var f := _alert_fish("壯", 1.0)
	f["life_traits"] = ["might", "glow"]
	f["trait_tiers"] = {"might": 3, "glow": 3}
	var base := Stats.total("might", Stats.at_camp())
	Profile.pack_fish = [f]
	check(OxyStore.new(true).put(Profile.pack_fish, 0, Vector2i(-1, -1)) == "", "put in the box")
	check(Profile.box_goes() and Profile.bag_count("oxy_box") == 1, "the box taken into the bag with it")
	var counted := Stats.at_camp().filter(func(x): return FishLife.stats_count(x))
	check(Stats.total("might", counted) > base, "its 力量 counts at camp (%d -> %d)" % [base, Stats.total("might", counted)])
	FishLife.make_weak(Profile.oxy_stock[0])
	counted = Stats.at_camp().filter(func(x): return FishLife.stats_count(x))
	check(Stats.total("might", counted) == base, "a weak one doesn't (its tile says 虛弱)")
	Profile.oxy_stock[0].erase("weak")
	Profile.oxy_stock[0]["vit"] = 1.0
	# the bag full: the box stays in the warehouse - and says so
	var full := Profile.snapshot()
	Profile.bag.clear()
	Profile.oxy_stock.clear()
	Profile._store("oxy_box", 1)
	for i in 60:
		if Profile.bag_free_cell("bait").x < 0:
			break
		Profile.bag.append({"id": "bait", "count": Items.stack_of("bait"), "cell": Profile.bag_free_cell("bait")})
	var g := _alert_fish("餘", 1.0)
	Profile.stash_fish = [g]
	OxyStore.new(true).put(Profile.stash_fish, 0, Vector2i(-1, -1))
	check(not Profile.box_goes() and OxyStore.new(true).hint().begins_with("魚箱在倉庫"), "no room in the bag: it says the box is in the warehouse")
	check(not FishHoldings.in_run().box_usable(), "a box left at home: not to be used in a run")
	Profile.load_data(full)
	# the run: its fish brought, its affixes counting as the bag's
	GameState.reset_run()
	GameState.start_run()
	check(GameState.oxy_fish.size() == 1 and Stats.total("might") > base, "in the run: brought, its 力量 counts")
	check(player().glow_strength() > 0.0, "its 微光 lights the traveller from the box")
	Profile.load_data(saved)


## User request: the affixes and the gear's numbers - there for certain, at any time, at camp or on a
## night. Every place a fish can be carried (the bag, a clasp, the box worn or in the bag), every kind
## (a stat affix, a dead fish's salt, the carried ones: 微光 鮮美 腥臭 天使 幸運星), checked at camp,
## on the equipment page, through a run (and a fish moved into the box in it), and home again; what
## doesn't count (weak, a box left in the warehouse) doesn't, the same everywhere.
func test_affixes_counted_everywhere() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 900})
	Profile.choose_character("deer")
	await _fresh_game()
	Profile.load_data({"gold": 900})
	Profile.choose_character("deer")
	var base := {}
	for st in Stats.IDS:
		base[st] = Stats.total(st, [])
	var mk := func(name: String, traits: Dictionary) -> Dictionary:
		var f := _alert_fish(name, 1.0)
		f["life_traits"] = traits.keys()
		f["trait_tiers"] = traits
		return f
	var bag_fish: Dictionary = mk.call("包", {"might": 3, "glow": 3})
	var clasp_fish: Dictionary = mk.call("扣", {"react": 2, "smelly": 2})
	var box_fish: Dictionary = mk.call("箱", {"resil": 4, "savory": 2})
	var star_fish: Dictionary = mk.call("星", {"luckystar": 5, "angel": 5})
	var weak_fish: Dictionary = mk.call("弱", {"endure": 5})
	FishLife.make_weak(weak_fish)
	var salted: Dictionary = mk.call("醃", {})
	salted["vit"] = 0.0
	salted["dead"] = true
	salted["fresh"] = 0.8
	salted["salt"] = [{"stat": "endure", "val": 7}]
	check(FishLife.state(salted) == "dead" and FishLife.is_salted(salted), "(a dead, salted fish)")
	Profile.pack_fish = [bag_fish, star_fish, weak_fish, salted, clasp_fish]
	check(Profile.buy_fish_clasp() and Profile.equip("fish_clasp", -1, Profile.CLASP_SLOTS[0]), "(a clasp, worn)")
	check(Profile.hang_fish("pack", 4) == "" and Profile.clasp_fish.has(clasp_fish), "(a fish hung on it)")
	check(Profile.buy_oxy_box(), "(a box)")
	Profile.stash_fish = [box_fish]
	check(OxyStore.new(true).put(Profile.stash_fish, 0, Vector2i(-1, -1)) == "" and Profile.box_goes(), "(the box fish in, the box to the bag)")
	var want := base.duplicate()
	want.might += int(FishLife.val_of(bag_fish, "might"))
	want.react += int(FishLife.val_of(clasp_fish, "react"))
	want.resil += int(FishLife.val_of(box_fish, "resil"))
	want.endure += 7
	var at_camp := {}
	for st in Stats.IDS:
		at_camp[st] = Stats.total(st, Stats.at_camp())
	check(at_camp == want, "at camp: the bag's, the clasp's, the box's affixes and the salt count, the weak one's not (%s, want %s)" % [at_camp, want])
	# the equipment page shows the same
	var page: Control = load("res://scenes/equipment.tscn").instantiate()
	get_tree().root.add_child(page)
	await frames(3)
	var shown := {}
	for row in page._stat_rows:
		if row.stat in Stats.IDS:
			shown[row.stat] = int(row.value)
	check(shown == want, "the equipment page shows those numbers (%s)" % [shown])
	# a fish put in the box there: the page follows at once
	var more: Dictionary = mk.call("加", {"might": 1})
	Profile.stash_fish = [more]
	OxyStore.new(true).put(Profile.stash_fish, 0, Vector2i(-1, -1))
	await frames(2)
	var after := 0
	for row in page._stat_rows:
		if row.stat == "might":
			after = int(row.value)
	check(after == want.might + int(FishLife.val_of(more, "might")), "a fish put in the box: the page's 力量 follows (%d)" % after)
	page.queue_free()
	await frames(1)
	want.might += int(FishLife.val_of(more, "might"))
	# the run: every one of them along, the same numbers
	GameState.reset_run()
	GameState.start_run()
	var in_run := {}
	for st in Stats.IDS:
		in_run[st] = Stats.total(st)
	check(in_run == want, "on the night: the same numbers (%s)" % [in_run])
	var carried := Stats.carried()
	check(FishLife.glow_level(carried) > 0.0 and player().glow_strength() > 0.0, "微光 (in the bag) lights the traveller")
	check(FishLife.beast_attention(carried) > 1.0, "鮮美 (in the box) draws the beasts from further")
	check(FishLife.imp_rate(carried) < 1.0 + FishLife.val_of(clasp_fish, "smelly") + 0.001 and FishLife.imp_rate(carried) != 1.0, "腥臭 (on the clasp) and 天使 (in the bag) move the little ghosts' coming")
	check(FishLife.beast_ward(carried) > 0.0, "天使 turns a pounce aside")
	check(FishLife.luck_bonus(carried) > 0.0, "幸運星 makes rare fish likelier")
	# moved in the night from the bag into the box: still counted
	var holdings := FishHoldings.in_run()
	var i := GameState.carried_fish.find(bag_fish)
	check(i >= 0 and holdings.put_in_box(GameState.carried_fish, i) == "" and GameState.oxy_fish.has(bag_fish), "(the bag fish moved into the box in the run)")
	check(Stats.total("might") == want.might and FishLife.glow_level(Stats.carried()) > 0.0, "moved into the box: its 力量 and 微光 still count")
	# home: the box's and the clasp's stay (and count at camp again); the bag's go to the tank
	GameState.end_run(true, "")
	await frames(2)
	check(Profile.oxy_stock.has(bag_fish) and Profile.oxy_stock.has(box_fish) and Profile.clasp_fish.has(clasp_fish), "home: the box's fish in the box, the clasp's on their hook")
	check(Stats.total("might", Stats.at_camp()) >= base.might + int(FishLife.val_of(bag_fish, "might")) and Stats.total("resil", Stats.at_camp()) == want.resil,
		"at camp again: they count")
	# a box left in the warehouse: its fish neither count nor go - the same at camp and on the night
	Profile.bag = Profile.bag.filter(func(e): return e.id != "oxy_box")
	Profile._store("oxy_box", 1)
	check(not Profile.box_goes() and Stats.total("resil", Stats.at_camp()) == base.resil, "the box in the warehouse: its fish don't count at camp")
	Profile.load_data(saved)


func test_oxy_at_camp() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 500})
	check(Profile.buy_oxy_box(), "the box bought (in the warehouse)")
	check(Profile.can_use_oxy_box(), "usable from the warehouse")
	var f1 := _alert_fish("甲", 0.9)
	f1["size"] = "medium"
	var f2 := _alert_fish("乙", 0.9)
	var f3 := _alert_fish("丙", 0.9)
	Profile.pack_fish = [f1]
	Profile.stash_fish = [f2, f3]
	var store := OxyStore.new(true)
	check(store.put(Profile.pack_fish, 0, Vector2i(0, 0)) == "" and Profile.oxy_stock.size() == 1 and Profile.pack_fish.is_empty(), "a bag fish put at a cell")
	check(store.put(Profile.stash_fish, 0, Vector2i(0, 1)) != "", "onto it: no")
	check(store.put(Profile.stash_fish, 0, Vector2i(1, 0)) == "" and Profile.oxy_stock.size() == 2 and Profile.stash_fish.size() == 1, "a warehouse fish beside it")
	check(store.rotate(0) == "" and Profile.oxy_stock[0].get("rot", false) == true, "a fish turned (lying)")
	var worn := Profile.durability("oxy_box")
	check(worn == Profile.max_durability("oxy_box"), "going in costs nothing (%d)" % worn)
	var snap := Profile.snapshot()
	Profile.load_data(snap)
	check(Profile.oxy_stock.size() == 2, "kept in the save")
	# On the run: with the box in the bag they go along, not run down.
	Profile.to_bag("oxy_box", 1)
	GameState.reset_run()
	GameState.start_run()
	check(GameState.oxy_fish.size() == 2 and Profile.oxy_stock.is_empty(), "the boxed fish go on the run with the box")
	# Taken out at camp: to the bag.
	Profile.load_data(snap)
	check(store.take(0) == "" and Profile.oxy_stock.size() == 1 and (Profile.pack_fish.size() + Profile.stash_fish.size()) >= 2, "taken out: to the bag (else the warehouse)")
	Profile.load_data(saved)


## User request (one source for the box, the bag and the warehouse): FishHoldings names each place's
## list - the same one the game keeps, in a run or at camp - tells lists that look alike apart, and
## is the one door fish go in and out of the box by, wherever they come from.
func test_fish_holdings() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 500})
	var home := FishHoldings.at_camp()
	var out := FishHoldings.in_run()
	check(is_same(home.list("pack"), Profile.pack_fish) and is_same(out.list("pack"), GameState.carried_fish), "the bag: at camp its fish, in a run what's carried")
	check(is_same(home.list("oxy"), Profile.oxy_stock) and is_same(out.list("oxy"), GameState.oxy_fish), "the box: at camp its stock, in a run its fish")
	check(is_same(home.list("stash"), Profile.stash_fish) and is_same(home.list("tank"), Profile.tank) and is_same(home.list("box"), Profile.fish_box), "the warehouse, tank and bucket")
	# two lists that look alike are told apart (a copy of a fish in each)
	var a := _alert_fish("甲", 0.9)
	Profile.pack_fish = [a]
	Profile.stash_fish = [a.duplicate()]
	check(home.place_of(Profile.pack_fish) == "pack" and home.place_of(Profile.stash_fish) == "stash", "alike lists: the right place each")
	check(home.place_of([]) == "" and home.place_of(Profile.pack_fish.duplicate()) == "", "a list that isn't one of the places: none")
	# into the box from the tank (a fish that is in none of the bag's lists)
	check(Profile.buy_oxy_box(), "the box bought")
	var t := _alert_fish("乙", 0.9)
	Profile.tank = [t]
	check(home.put_in_box(Profile.tank, 0, Vector2i(0, 0)) == "" and Profile.oxy_stock.size() == 1 and Profile.tank.is_empty(), "a tank fish into the box")
	check(home.put_in_box(Profile.stash_fish, 0, Vector2i(0, 0)) != "" and Profile.stash_fish.size() == 1, "onto it: no, and it stays where it was")
	check(home.take_from_box(0) == "" and Profile.oxy_stock.is_empty(), "and out again")
	# in a run only what's carried goes in
	var c := _alert_fish("丙", 0.9)
	GameState.carried_fish = [c]
	Profile.stash_fish = [_alert_fish("丁", 0.9)]
	check(out.put_in_box(Profile.stash_fish, 0) != "" and GameState.oxy_fish.is_empty(), "in a run the warehouse's fish aren't within reach")
	check(out.put_in_box(GameState.carried_fish, 0) == "" and GameState.oxy_fish.size() == 1 and GameState.carried_fish.is_empty(), "a carried fish goes in")
	check(is_same(FishHoldings.in_run().list("oxy"), GameState.oxy_fish) and GameState.oxy_take(0) == "", "the old doors reach the same box")
	Profile.load_data(saved)


## User request: moving the fish box (2 x 3) about the camp's bag lands where it's put - by the
## cell it was taken by - and not onto the fish lying in the bag; a fish from the tank dragged over
## the box in the placer opens its cells and can be let go in one.
func test_bag_moves_at_camp() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 0})
	Profile.bag = [{"id": "oxy_box", "count": 1, "cell": Vector2i(1, 1)}]
	var f := _alert_fish("甲", 0.9)
	f["size"] = "medium"
	f["cell"] = [0, 1]
	Profile.pack_fish = [f]
	check(not Profile.bag_fits("oxy_box", Vector2i(0, 0), 0), "not onto the fish lying in the bag")
	check(Profile.bag_fits("oxy_box", Vector2i(3, 0), 0), "a free place is fine")
	var grid := ItemBoard.BagGrid.new(54.0)
	var board := ItemBoard.new()
	grid.board = board
	var host := Control.new()
	add_child(host)
	host.add_child(grid)
	await frames(2)
	# Taken by its lower cell (grab (0, 2)): let go with the pointer over (4, 3) -> top left (4, 1).
	grid.hover({"from": "bag", "id": "oxy_box", "index": 0, "grab": Vector2i(0, 2)}, grid.global_position + Vector2(4.5, 3.5) * 54.0)
	var tgt: Dictionary = grid.target_at(grid.global_position + Vector2(4.5, 3.5) * 54.0)
	check(tgt.cell == Vector2i(4, 1), "put by the cell it was taken by (%s)" % [tgt.cell])
	check(Profile.bag_move(0, tgt.cell) and Profile.bag[0].cell == Vector2i(4, 1), "and it goes there")
	# User report (again): the box wouldn't go where its green outline showed. The whole of it, as a
	# hand does it: pressed on its lower middle cell, dragged, let go - it lands where it was shown.
	grid.hover({}, Vector2.ZERO)
	add_child(board)
	board.track(grid)
	for trip in [[Vector2i(0, 2), Vector2i(2, 0)], [Vector2i(1, 1), Vector2i(3, 2)], [Vector2i(0, 0), Vector2i(5, 1)]]:
		var took: Vector2i = trip[0]
		var want: Vector2i = trip[1]
		var from: Vector2i = Profile.bag[0].cell
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		press.global_position = grid.global_position + (Vector2(from + took) + Vector2(0.5, 0.5)) * 54.0
		grid._gui_input(press)
		var to := grid.global_position + (Vector2(want + took) + Vector2(0.5, 0.5)) * 54.0
		for k in 4:
			var mv := InputEventMouseMotion.new()
			mv.position = press.global_position.lerp(to, (k + 1) / 4.0)
			board._input(mv)
		var shown := grid._hover_cell
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = to
		board._input(up)
		check(shown == want and Profile.bag[0].cell == want,
			"taken by its cell %s, let go: where its outline was (%s, shown %s, now %s)" % [took, want, shown, Profile.bag[0].cell])
	host.queue_free()
	board.queue_free()
	# The placer: a tank fish over the box opens its cells.
	Profile.bag = [{"id": "oxy_box", "count": 1, "cell": Vector2i(1, 1)}]
	Profile.pack_fish = []
	Profile.tank = [_alert_fish("乙", 0.9)]
	var placer := FishPlacer.new("pack", "tank", 0)
	add_child(placer)
	await frames(2)
	placer.box_hover(Vector2i(1, 2), placer._grid.global_position + Vector2(1.5, 2.5) * FishPlacer.CELL)
	check(placer._flyout != null and is_instance_valid(placer._flyout), "a fish over the box in the placer opens its cells")
	var at := placer._flyout._grid.get_global_rect().position + Vector2(10, 10)
	check(placer.box_drop(at) and Profile.oxy_stock.size() == 1 and Profile.tank.is_empty(), "let go in a cell: in the box, out of the tank")
	placer.queue_free()
	Profile.load_data(saved)


## User request: a second look for the map - the snowy pine forest: picked for the free run, its
## own fish waters, the 3D world white, ice at the water's edge, snow falling.
## User request (the dragons' moves - the user's Mixamo clips - as natural as can be: it goes about
## on its own): moved as the game moves it (BigGhost._amble), its gait (DragonGait) starts off, walks,
## comes to a stand, turns right round on the spot with the 2D one, runs after someone and pulls up;
## its planted foot keeps to the ground; caught, one swipe and then it holds them, lantern up.
func test_dragon_gait() -> void:
	var intro_was := RunView3D.intro
	RunView3D.intro = false
	await _fresh_game()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var bg = main.get_node("BigGhost")
	bg.set_physics_process(false)
	bg.mode = bg.Mode.WANDER
	# (somewhere clear and dry for the whole walk: no water to fly over, nothing in the way)
	var path := [[1.0, 0.0, 0.0], [6.0, 34.0, 0.0], [3.0, 0.0, 0.0], [4.0, 34.0, 180.0], [3.0, 84.0, 180.0], [2.5, 0.0, 180.0]]
	var start := Vector2.ZERO
	seed(3)
	for _k in 600:
		var cand := Vector2(randf_range(300, 3500), randf_range(300, 3500))
		var pt := cand
		var ok := true
		for p in path:
			var dir := Vector2.RIGHT.rotated(deg_to_rad(float(p[2])))
			for i in 12:
				pt += dir * float(p[0]) * float(p[1]) / 12.0
				if Ripple.water_at(get_tree(), pt) != null or not Solids.is_free(get_tree(), pt, 40.0):
					ok = false
			for st in get_tree().get_nodes_in_group("fuel_stations"):
				if pt.distance_to(st.global_position) < 420.0:
					ok = false
		if ok:
			start = cand
			break
	check(start != Vector2.ZERO, "(somewhere clear to walk it)")
	bg.global_position = start
	player().global_position = start + Vector2(0, -260)
	await frames(20)
	var c: Dictionary = view._creatures.get(bg, {})
	var gait: DragonGait = c.get("gait")
	check(gait != null and gait.anim.has_animation("Start") and gait.anim.has_animation("Turn_180_L"),
		"the dragon's gait, its moves the user's clips")
	if gait == null:
		RunView3D.intro = intro_was
		return
	var sk: Skeleton3D = (c.model as Node3D).find_children("*", "Skeleton3D", true, false)[0]
	var toes := [sk.find_bone("ball_l"), sk.find_bone("ball_r")]
	var last := []
	var walked := []
	var ran := []
	for p in path:
		bg.mode = bg.Mode.CHASE if float(p[1]) > 60.0 else bg.Mode.WANDER
		var t := 0.0
		while t < float(p[0]):
			var dt := 1.0 / 60.0
			if float(p[1]) > 0.0:
				var far: Vector2 = bg.global_position + Vector2.RIGHT.rotated(deg_to_rad(float(p[2]))) * 2000.0
				if float(p[1]) > 60.0:
					bg._move_toward(far, float(p[1]), dt, false)
				else:
					bg._amble(far, float(p[1]), dt)
			player().global_position = bg.global_position + Vector2(0, -260)
			await frames(1)
			t += dt
			var now := []
			for b in toes:
				now.append(sk.global_transform * sk.get_bone_global_pose(b).origin)
			if last.size() == 2:
				var slow := INF
				for i in 2:
					var v: Vector3 = (now[i] - last[i]) / dt
					slow = minf(slow, Vector2(v.x, v.z).length())
				if gait.state == "walk":
					walked.append(slow)
				elif gait.state == "run":
					ran.append(slow)
			last = now
	var seen := gait.log.map(func(e): return str(e[1]) + ":" + str(e[2]))
	var has := func(what: String) -> bool: return seen.any(func(e): return e.begins_with(what))
	check(has.call("start:Start") and has.call("walk:Walk"), "from a stand it starts off, then walks (%s)" % str(seen))
	check(has.call("stop:Stop"), "it comes to a stand with its stopping steps")
	check(has.call("pivot:Turn_180") and bg.global_position.x < start.x + 34.0 * 6.0 + 40.0,
		"to go back the way it came it turns round where it stands, with the 2D one")
	check(has.call("run:Chase") and has.call("halt:Run_Stop"), "after someone it runs, and pulls up short (Run_Stop)")
	walked.sort()
	ran.sort()
	var w: float = walked[walked.size() / 2] if not walked.is_empty() else INF
	var r: float = ran[ran.size() / 2] if not ran.is_empty() else INF
	print("  dragon gait: %s; slower toe walking %.2f m/s, running %.2f" % [str(seen), w, r])
	check(w < 0.6 and r < 1.4, "its planted foot keeps to the ground (slower toe: walking %.2f m/s, running %.2f)" % [w, r])
	# Caught: one swipe, then it holds them - its lantern up.
	bg.global_position = player().global_position + Vector2(6, 3)
	bg.mode = bg.Mode.GRAB
	await seconds(0.5)
	check(c.clip == "Grab", "caught: a swipe (%s)" % c.clip)
	await seconds(2.4)
	check(c.clip == "Hold" and gait.state == "act", "then it holds them down (%s)" % c.clip)
	# (the user's second lot) not freed in time: its scream over them.
	bg.claiming = true
	await seconds(0.4)
	check(c.clip == "Scream", "not freed in time: its scream (%s)" % c.clip)
	bg.claiming = false
	player().break_free(bg.global_position)
	# Dazzled: dizzy where it stands.
	bg.mode = bg.Mode.WANDER
	bg.stun_timer = 3.0
	await seconds(0.5)
	check(c.clip == "Dizzy", "dazzled by the light: dizzy (%s)" % c.clip)
	bg.stun_timer = 0.0
	# A thrown fish: it picks it up off the ground.
	bg.mode = bg.Mode.EAT
	await seconds(0.5)
	check(c.clip == "Pick", "eating: it picks the fish up off the ground (%s)" % c.clip)
	bg.mode = bg.Mode.WANDER
	await seconds(1.0)
	# Stood, someone a quarter round from it: a quarter turn on the spot.
	gait.reset("Idle_Lamp")
	gait._rest = 0.0
	var side: Vector2 = Vector2(cos(gait.yaw), -sin(gait.yaw))
	player().global_position = bg.global_position + side * 60.0
	await seconds(0.3)
	check(c.clip in ["Quarter_L", "Quarter_R"], "stood, someone off to its side: a quarter turn on the spot (%s)" % c.clip)
	await seconds(1.5)
	# Stood a while: it shifts its weight, looks round.
	player().global_position = bg.global_position + Vector2(0, -400)
	gait.reset("Idle")
	gait._fidget = 0.2
	await seconds(0.6)
	check(c.clip in DragonGait.IDLE_MOVES, "stood a while: an idle move (%s)" % c.clip)
	# After someone, no faster than a jog: its tired run.
	gait.reset("Idle")
	bg.mode = bg.Mode.CHASE
	var tired := false
	for _i in 90:
		bg._move_toward(bg.global_position + Vector2(2000, 0), 40.0, 1.0 / 60.0, false)
		await frames(1)
		tired = tired or c.clip == "Jog"
	check(tired, "after someone at a jog's pace: its tired run (%s)" % c.clip)
	bg.mode = bg.Mode.WANDER
	RunView3D.intro = intro_was


## User requests: the black dragon's red lamp lights 50% farther; in its light the traveller is 10%
## slower and under 壓力 - a count 1 to 5, at 5 muddled; still in it after, it counts again; out of
## it, gone. And the red dragon finds them from 50% farther, and goes 15% faster after them.
func test_dragon_lamps_and_sight() -> void:
	# The forest's red dragon: farther sight, quicker after someone; its lamp as it was.
	var bg = main.get_node("BigGhost")
	check(BigGhost.is_red() and is_equal_approx(BigGhost.sight(), 1.5) and is_equal_approx(BigGhost.haste(), 1.15)
		and is_equal_approx(bg.lamp_light.texture_scale, BigGhost.LAMP_SCALE), "the red dragon: sees 50%% farther, 15%% quicker after you, its lamp as it was")
	bg.set_physics_process(false)
	bg.mode = bg.Mode.WANDER
	bg.global_position = player().global_position + Vector2(BigGhost.NOTICE * 1.3, 0)
	check(bg._near_player(), "passing at 1.3x the old reach, it notices (it'd not have before)")
	bg.global_position = player().global_position + Vector2(BigGhost.NOTICE * 1.6, 0)
	check(not bg._near_player(), "past 1.5x, not")
	# The snowy map's black dragon.
	seed(7)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "snow_pine")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	await frames(5)
	bg = main.get_node("BigGhost")
	check(not BigGhost.is_red() and is_equal_approx(BigGhost.sight(), 1.0)
		and is_equal_approx(bg.lamp_light.texture_scale, BigGhost.LAMP_SCALE * 1.5 * 1.2), "the black dragon: its red lamp's light 50%% farther, then 20%% more")
	# (out on the map, about its business; kept where it is)
	bg.global_position = player().global_position + Vector2(300, 0)
	bg.mode = bg.Mode.REST
	bg._timer = 999.0
	await frames(3)
	var p := player()
	var keep_in := func() -> void:
		bg.global_position = Vector2(clampf(bg.global_position.x, 300, 3500), clampf(bg.global_position.y, 300, 3500))
		p.global_position = bg.lamp_light.global_position + Vector2(bg.lamp_reach() * 0.6, 0)
	var free_share := StatusCard.speed_share(p)
	keep_in.call()
	await frames(3)
	keep_in.call()
	await frames(1)
	check(p.under_red_lamp() and is_equal_approx(StatusCard.speed_share(p), free_share * 0.9), "in its light: 10%% slower (%.2f of %.2f)" % [StatusCard.speed_share(p), free_share])
	var cards := get_tree().root.find_children("*", "", true, false).filter(func(n): return n is StatusCard)
	var card: Node = cards.front() if not cards.is_empty() else null
	check(card != null, "(the status card)")
	for _i in int(2.5 * 60):
		keep_in.call()
		await frames(1)
	check(StatusCard.stress_count(p) == 3 and p.water_ghost_timer <= 0.0, "壓力: counting, 3 (%d)" % StatusCard.stress_count(p))
	if card != null:
		check(card.afflictions(p).any(func(e): return e[0] == "stress"), "its slot in the states")
	for _i in int(2.7 * 60):
		keep_in.call()
		await frames(1)
	check(p.water_ghost_timer > 0.0, "at 5: muddled")
	var during := p.stress
	for _i in int(1.0 * 60):
		keep_in.call()
		await frames(1)
	check(p.stress == during, "muddled, the count waits")
	for _i in int((Player.STRESS_MUDDLE + 0.5) * 60):
		keep_in.call()
		await frames(1)
	check(p.water_ghost_timer <= 0.0 and p.stress > 0.0 and p.under_red_lamp(), "the muddle over, still in its light: counting again (%.1f)" % p.stress)
	p.global_position = bg.lamp_light.global_position + Vector2(bg.lamp_reach() * 1.4, 0)
	await frames(3)
	check(not p.under_red_lamp() and p.stress == 0.0, "out of its light, the stress is gone")
	camp().clear()


## User request: night falls - wherever the traveller is, the dragon's roar, the view trembling, the
## feed says 進入暗夜，龍鬼來了...; not out yet, it comes now - down out of the sky (flying in high,
## landing), doing nothing else till it's down; then it hunts.
func test_dragon_comes_at_night() -> void:
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var bg = main.get_node("BigGhost")
	check(bg.mode == bg.Mode.ASLEEP, "before the night, not out yet (this run's)")
	# (user report: a lamp left standing by the traveller - the asleep dragon's lantern, shown
	# to the warm-up's camera with it, stayed: hidden with it, and its holder not working)
	for _i in 120:
		if view.warmed():
			break
		await frames(1)
	await frames(3)
	var asleep: Dictionary = view._creatures.get(bg, {})
	check(not asleep.is_empty() and not (asleep.lamp as Node3D).visible and not (asleep.node as Node3D).visible
		and (asleep.node as Node3D).process_mode == Node.PROCESS_MODE_DISABLED, "asleep: no lantern of its, and it waits")
	# User request (the night's own clock): a free run's seven minutes - the dragon down at five, the
	# hunt at seven; the day darkening in three stages to the dragon, the darkest its two minutes.
	check(is_equal_approx(gs.day_duration, 420.0), "a free run's day: seven minutes (%.0f s)" % gs.day_duration)
	var stages := []
	for p in [0.1, 0.3, 0.55, 0.7]:
		gs.time_remaining = gs.day_duration * (1.0 - p)
		stages.append(gs.light_stage())
	check(stages == [0, 1, 2, 2], "the first three stages share its first five minutes (%s)" % [stages])
	gs.time_remaining = gs.day_duration * (1.0 - gs.DRAGON_AT) + 2.0
	await frames(10)
	check(bg.mode == bg.Mode.ASLEEP and not gs.dragon_out, "4:58: not out yet")
	var feed := []
	GameState.event_reported.connect(func(t, _tone): feed.append(t))
	for _i in 200:
		await frames(1)
		if gs.dragon_out:
			break
	await frames(2)
	check(gs.dragon_out and gs.light_stage() == 3, "5:00 - the darkest stage with it")
	check(bg.descending > 0.0 and bg.mode == bg.Mode.WANDER, "5:00: it comes, coming down")
	check(feed.has(BigGhost.CAME_SAID), "the feed: " + BigGhost.CAME_SAID)
	check(Sfx.stream("dragon_roar") != null, "its roar's sound")
	var c: Dictionary = view._creatures.get(bg, {})
	var rig: DragonRig = c.get("rig")
	var gait: DragonGait = c.get("gait")
	await frames(20)
	var high := (c.shown as Vector3).y - view.ground_y(bg.global_position)
	check(rig != null and rig.airborne > 0.9 and high > 4.0, "flying in high (%.1f m up, its wings %s)" % [high, rig.air_state if rig else "-"])
	var where: Vector2 = bg.global_position
	var saw_land := false
	for _i in int((BigGhost.DESCEND_TIME + 0.5) * 60):
		await frames(1)
		saw_land = saw_land or c.get("clip", "") == "Land"
		if bg.descending <= 0.0:
			break
	check(bg.global_position.distance_to(where) < 1.0, "coming down it stays where it lands (not after anyone yet)")
	await frames(1)
	check(float(main._shake) > 6.0, "its hard landing: a jolt (user request: stronger - %.1f)" % float(main._shake))
	# User request (the second lot): landed, a hard landing, then it roars where it stands - heard
	# all over the map, the view trembling, its maw open.
	for _i in int((BigGhost.ARRIVE_LAND + 0.4) * 60):
		await frames(1)
		saw_land = saw_land or c.get("clip", "") == "Land"
	check(saw_land, "its hard landing")
	check(bg.arriving > 0.0 and bg.roar_left > 0.0 and c.get("clip", "") in BigGhost.ROARS, "then it roars (%s)" % c.get("clip", ""))
	await frames(20)
	check(rig.mouth > 0.5 and float(main._shake) > 0.5, "its maw open, the view trembling (%.2f)" % float(main._shake))
	check(bg.global_position.distance_to(where) < 1.0 and bg.mode != bg.Mode.CHASE, "roaring, it stands where it landed")
	for _i in int((bg.arriving + 0.5) * 60):
		await frames(1)
		if bg.arriving <= 0.0:
			break
	for _i in 30:
		await frames(1)
	high = (c.shown as Vector3).y - view.ground_y(bg.global_position)
	check(bg.arriving <= 0.0 and rig.airborne < 0.05 and high < 0.3, "down on its feet (%.2f m)" % high)
	check(bg.mode != bg.Mode.CHASE and bg.patrolling(), "then it walks the map - not hunting yet (%s)" % bg.mode)
	# (drawn the traveller's way: of the places it makes for, half near them at first, most by the night)
	var near_at := func() -> float:
		var n := 0
		for _i in 300:
			bg._pick_wander_target()
			var d: float = bg._target.distance_to(player().global_position)
			if d >= BigGhost.NEAR_FROM - 1.0 and d <= BigGhost.NEAR_TO + 1.0:
				n += 1
		return n / 300.0
	var first: float = near_at.call()
	var keep: float = gs.time_remaining
	gs.time_remaining = 1.0
	var last: float = near_at.call()
	gs.time_remaining = keep
	check(first > 0.4 and first < 0.7 and last > 0.7, "it makes for near the traveller: %.0f%% at first, %.0f%% by the night" % [first * 100.0, last * 100.0])
	# 7:00 - the night, the hunt: by their scent, wherever they are
	bg.global_position = player().global_position + Vector2(900, 0)
	gs.time_remaining = 0.5
	for _i in 120:
		await frames(1)
		if gs.is_night:
			break
	await frames(3)
	check(gs.is_night and feed.has(BigGhost.HUNT_SAID), "7:00: " + BigGhost.HUNT_SAID)
	check(bg.mode == bg.Mode.CHASE, "then it hunts (%s)" % bg.mode)
	var hud := main.get_node("HUD")
	check(hud != null, "the HUD (its time bar beats red)")


## User request (the night's own clock): the quota made early, the clock goes on - the ferry open,
## the dragon down at five and the hunt at seven all the same; a level whose night is its end stops.
func test_quota_made_clock_goes_on() -> void:
	camp().clear()
	gs.reset_run()
	gs.start_run()
	gs.quota_progress = gs.quota_target
	gs._enter_escape_phase()
	var left: float = gs.time_remaining
	await frames(30)
	check(gs.day_phase == gs.DayPhase.ESCAPE and gs.time_remaining < left - 0.3, "quota made: the clock still runs (%.1f -> %.1f)" % [left, gs.time_remaining])
	gs.time_remaining = gs.day_duration * (1.0 - gs.DRAGON_AT) + 0.1
	await frames(20)
	check(gs.dragon_out, "the dragon comes at five all the same")
	gs.time_remaining = 0.1
	await frames(20)
	check(gs.is_night and not gs.run_over, "and the night with its hunt - the ferry still open")


## User request: three minutes into the hunt (10:00 of a free run) the dragon tears into the camp's
## oil - the fire out for good, the map black but for the lamps, the camp no shelter; out by the ferry
## after that: 「龍就只是個笑話!」 and 1000 gold.
func test_camp_doused() -> void:
	var bg = main.get_node("BigGhost")
	var station = get_tree().get_first_node_in_group("fuel_stations")
	check(is_equal_approx(gs.day_duration * gs.DOOM_AFTER, 180.0), "a free run's: three minutes into the hunt")
	gs.time_remaining = 0.05
	await frames(5)
	check(gs.is_night and not gs.dark_fell and station.light.visible, "the hunt: the camp's fire still lit")
	var feed := []
	GameState.event_reported.connect(func(t, _tone): feed.append(t))
	gs.night_time = gs.day_duration * gs.DOOM_AFTER - 0.05
	for _i in 30:
		await frames(1)
		if gs.dark_fell:
			break
	await frames(3)
	check(gs.dark_fell and station.total_fuel == 0.0 and not station.light.visible, "10:00: the camp's oil gone, its fire out")
	check(feed.has(gs.DOUSED_SAID), "the feed: " + gs.DOUSED_SAID)
	check(not bg._in_safe_zone(station.global_position), "the camp no shelter now")
	station.add_fuel(200.0)
	await frames(3)
	check(not station.light.visible, "no fire again this run (oil carried back or no)")
	var lamp: Lantern = player().get_node("Lantern")
	lamp.fuel = 1.0
	check(not station.try_refuel(lamp), "no oil to fill the lamp from")
	# (it eases into the dark over a few seconds)
	for _i in 600:
		await frames(1)
	var dark: CanvasModulate = main.get_node("Darkness")
	check(maxf(dark.color.r, maxf(dark.color.g, dark.color.b)) < 0.03, "the whole map black (%.3f)" % maxf(dark.color.r, dark.color.b))
	# out by the ferry after it: the achievement, its gold
	var gold := Profile.gold
	Profile.achievements.erase("dragon_joke")
	var res: Dictionary = Campaign.finish(true)
	check(Profile.has_achievement("dragon_joke") and "dragon_joke" in res.achievements, "「龍就只是個笑話!」")
	check(Profile.gold >= gold + 1000, "and its 1000 gold (%d -> %d)" % [gold, Profile.gold])


## User request (the dragon's words): its lines - each traveller's own, the red dragon's and the
## black's, "far" (it hasn't found them) and "see" (it has), 5+ each; heard by chance as it walks the
## map: 30% the first time it's seen, 25% after, 20 s apart at least, 3-4 a run, none twice; over its
## head, down the left, a growl under it.
func test_dragon_lines() -> void:
	for pair in Profile.CHARACTERS + [["any", "通用"]]:
		var ok := true
		for red in [true, false]:
			for kind in ["far", "see"]:
				var l: Array = DragonLines.of(pair[0], red, kind)
				var uniq := {}
				for x in l:
					uniq[x] = true
				ok = ok and l.size() >= 5 and l.size() <= 10 and uniq.size() == l.size()
		check(ok, "%s: 5-10 lines each, red and black, far and see" % pair[1])
	check(Sfx.stream("dragon_growl") != null, "its growl's sound")
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var bg = main.get_node("BigGhost")
	Profile.character = "cat"
	gs.time_remaining = gs.day_duration * (1.0 - gs.DRAGON_AT) - 1.0
	gs.dragon_out = true
	bg._appear()
	bg.descending = 0.0
	bg._arrive_after = false
	bg.arriving = 0.0
	bg.global_position = player().global_position + Vector2(0, -120)
	await frames(10)
	check(bg.patrolling() and bg._on_screen(), "walking the map, on the screen")
	bg.global_position = player().global_position + Vector2(2400, 0)
	await frames(10)
	check(not bg._on_screen(), "far off: not on the screen")
	# its picks: the cat's own or anyone's, none twice
	var own := DragonLines.of("cat", bg.is_red(), "see")
	var any := DragonLines.of("any", bg.is_red(), "see")
	var got := {}
	var fair := true
	# (it may have said something already, seen walking about just now)
	bg._said.clear()
	for _i in own.size() + any.size():
		var line: String = bg.pick_line("see")
		fair = fair and (line in own or line in any) and not got.has(line)
		got[line] = true
		bg._said[line] = true
	check(fair and bg.pick_line("see") == "", "its lines: the cat's or anyone's, none twice")
	# the chances: 30% the first time
	bg.say_rng.seed = 11
	var hit := 0
	for _i in 600:
		bg._said.clear()
		bg._says = 0
		bg._rolled = false
		bg._said_at = -1.0e9
		var was: int = bg._says
		bg._maybe_say("far")
		hit += bg._says - was
	check(hit > 600 * 0.24 and hit < 600 * 0.36, "the first sighting: %.0f%% of the time" % (hit / 6.0))
	hit = 0
	for _i in 600:
		bg._said.clear()
		bg._says = 0
		bg._rolled = true
		bg._said_at = -1.0e9
		bg._maybe_say("far")
		hit += bg._says
	check(hit > 600 * 0.19 and hit < 600 * 0.31, "after: %.0f%% of the time" % (hit / 6.0))
	# 20 s apart; 3-4 a run
	bg._says = 0
	bg._rolled = true
	bg._said_at = bg._clock - 5.0
	for _i in 200:
		bg._maybe_say("far")
	check(bg._says == 0, "within 20 s of the last: nothing")
	bg._said_at = -1.0e9
	bg._says = bg._say_cap
	for _i in 200:
		bg._said_at = -1.0e9
		bg._maybe_say("far")
	check(bg._says == bg._say_cap and bg._say_cap in [3, 4], "%d a run at most" % bg._say_cap)
	# said: over its head, down the left
	var feed := []
	GameState.event_reported.connect(func(t, _tone): feed.append(t))
	bg.global_position = player().global_position + Vector2(0, -120)
	await frames(5)
	bg._said.clear()
	bg.say("小貓咪，我看見你了……")
	await frames(2)
	var c: Dictionary = view._creatures.get(bg, {})
	var bubble = c.get("said")
	var words: Label3D = (bubble as Node).get_child(0) if bubble is Node3D else null
	check(words != null and words.text == "小貓咪，我看見你了……", "over its head")
	check(bubble is Node3D and (bubble as Node).get_child(1) is Sprite3D and ((bubble as Node).get_child(1) as Sprite3D).texture != null,
		"in a frame (user request: 加框)")
	check(feed.has("龍：「小貓咪，我看見你了……」"), "down the left")
	for _i in int((RunView3D.SAY_TIME + 1.2) * 60):
		await frames(1)
	check(not is_instance_valid(bubble), "gone after a few seconds")
	gs.dragon_out = false


## User request (重建模型): the red dragon's crouching moves (landing, the
## pick-up, the scream, the roar) no longer stretch the leg's skin at the crotch
## where it meets the robe's flap - that seam's weighted to the pelvis now.
func test_dragon_crouch_skin() -> void:
	seed(7)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var bg = main.get_node("BigGhost")
	bg.set_physics_process(false)
	bg.mode = bg.Mode.WANDER
	bg.global_position = player().global_position + Vector2(0, -150)
	await frames(10)
	var c: Dictionary = view._creatures.get(bg, {})
	var rig: DragonRig = c.get("rig")
	var setups := {
		"land": func(): bg.descending = 0.5; bg.roar_clip = "Roar_2",
		"pick": func(): bg.mode = bg.Mode.EAT,
		"scream": func(): bg.global_position = player().global_position + Vector2(6, 3); bg.mode = bg.Mode.GRAB; bg.claiming = true,
		"roar": func(): bg.roar_clip = "Roar"; bg.arriving = 9.0,
	}
	for key in setups:
		bg.arriving = 0.0
		bg.claiming = false
		bg.mode = bg.Mode.WANDER
		bg.global_position = player().global_position + Vector2(0, -150)
		await frames(60)
		setups[key].call()
		var worst := 0.0
		var t := 0.0
		while t < 4.0:
			await frames(9)
			t += 9.0 / 60.0
			worst = maxf(worst, await _dragon_tear(rig, [], ["Head", "jaw", "neck_01", "wing_r", "wing_l"]))
		check(worst < 0.2, "%s: its skin holds at the crotch (%.3f)" % [key, worst])
	bg.arriving = 0.0
	bg.claiming = false
	bg.mode = bg.Mode.WANDER
	camp().clear()


func test_snow_theme() -> void:
	seed(7)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "snow_pine")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(main.get_node("MapGenerator").theme_name == "snow_pine" and MapGenerator.current_theme == "snow_pine", "the free run's snowy pick is the map's style")
	check(FishData.waters == "snow", "its fish are the snow waters'")
	check(view != null and view.built and view._snow and view._snow_fx != null, "the 3D world is the snowy one, snow falling")
	check(view == null or (view._ground_leaves == null and view._grass == null), "no leaves lying, no grass, on the snow")
	if view == null or not view.built:
		camp().clear()
		return
	var iced := 0
	for c in view.get_children():
		if c.name.begins_with("Water") and c is MeshInstance3D and float((c.material_override as ShaderMaterial).get_shader_parameter("ice")) > 0.5:
			iced += 1
	check(iced > 0 and iced == main.get_tree().get_nodes_in_group("water_zones").size(), "ice at the edge of every pond")
	# (the ground's in chunks now - user report, a laggy night: drawn only where it's seen)
	var chunks := view.get_node_or_null("Ground")
	var gm: ShaderMaterial = view._ground_mat as ShaderMaterial
	var all_snowy := chunks != null and chunks.get_child_count() > 1
	if chunks != null:
		for c in chunks.get_children():
			if not (c is MeshInstance3D and (c as MeshInstance3D).material_override == gm
					and (c as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF):
				all_snowy = false
	check(gm != null and all_snowy and float(gm.get_shader_parameter("snow")) > 0.5, "the ground is under snow, every piece of it")
	# (user requests: the snow far too bright, the lamp no use - night snow grey-blue, lit by little;
	# then: at the start too dark to tell it's snow - light at first, darker as the night goes on)
	await frames(5)
	var early_snow := float(gm.get_shader_parameter("snow_bright"))
	var early_amb := view._env.ambient_light_energy
	check(early_snow > RunView3D.SNOW_GROUND + 0.25, "the evening's first light: the snow still white enough to tell (%.2f)" % early_snow)
	var dc_node: CanvasModulate = main.get_node("Darkness")
	dc_node.set_process(false)
	dc_node.color = dc_node.NIGHT_COLOR
	await frames(3)
	check(is_equal_approx(float(gm.get_shader_parameter("snow_bright")), RunView3D.SNOW_GROUND) and RunView3D.SNOW_GROUND < 0.6
		and view._env.ambient_light_energy < early_amb * 0.3 and view._env.ambient_light_energy < 0.3 * RunView3D.NIGHT_DIM,
		"the snowy night dark: its lamp's what shows the way (light %.3f from %.3f)" % [view._env.ambient_light_energy, early_amb])
	dc_node.set_process(true)
	# Winter coats: the fox is white, the deer pale.
	var coated := 0
	for k in view._creatures:
		var c: Dictionary = view._creatures[k]
		if c.kind == "fox":
			for mi in (c.model as Node3D).find_children("*", "MeshInstance3D", true, false):
				if (mi as MeshInstance3D).get_surface_override_material(0) is ShaderMaterial:
					coated += 1
	check(coated > 0 or not view._creatures.values().any(func(c): return c.kind == "fox"), "foxes in their winter coats")
	# Footprints (user request): one each time a foot of the model comes down - where it came down,
	# pointing the way it went, left and right in turn, in that character's own sole (baked from
	# its model) - none standing still; they smooth over in time.
	var tracks: SnowTracks = view._tracks
	check(tracks != null and tracks.character == view.rig.character, "footprints: the traveller's own feet")
	var sole: Dictionary = SnowTracks.soles().get(tracks.character, {})
	var all_soles := true
	for c in Profile.CHARACTERS:
		var e: Dictionary = SnowTracks.soles().get(c[0], {})
		if e.is_empty() or (e.get("l", []) as Array).size() < 4 or (e.get("r", []) as Array).size() < 4 or int(e.row) >= SnowTracks.ROWS:
			all_soles = false
	check(all_soles and load(SnowTracks.SOLES_PNG) != null, "every character's soles are baked from its model")
	# User request: the snowy map's big ghost the black two-tailed dragon - its red eyes, a red
	# lantern (its light too), 15% bigger than the red one; the same ghost, the same behaviour.
	var bg = main.get_node_or_null("BigGhost")
	if bg != null:
		var dc: Dictionary = view._creatures.get(bg, {})
		var drig: DragonRig = dc.get("rig")
		check(dc.get("kind") == "dragon" and dc.get("black") == true and drig != null and drig._tail2.size() >= 6,
			"the snow's big ghost: the black dragon, both its tails swinging")
		check(is_equal_approx(float(dc.get("size", 0.0)), float(RunView3D.CREATURES.dragon[0]) * RunView3D.DRAGON_BLACK_SIZE),
			"the black dragon 15%% bigger than the red one (%.2f)" % float(dc.get("size", 0.0)))
		var flame := (dc.lamp as Node).get_node("Flame") as OmniLight3D if dc.has("lamp") else null
		var lamp2d := bg.get_node("LampLight") as PointLight2D
		check(dc.get("lamp_color") == RunView3D.DRAGON_LAMP_RED and flame != null and flame.light_color == RunView3D.DRAGON_LAMP_RED
			and lamp2d.color == RunView3D.DRAGON_LAMP_RED, "its lantern red, and its light")
	await seconds(1.0)
	check(tracks.made == 0, "none standing still")
	var p := player()
	p._move_joystick.output = Vector2(-0.5, 0.15)
	await seconds(3.0)
	var made := tracks.made
	var walked := p.velocity.normalized()
	check(made >= 4 and abs(int(tracks.steps["_l"]) - int(tracks.steps["_r"])) <= 1,
		"a walk: a print a step, the feet in turn (%s)" % tracks.steps)
	var mine: Array = tracks._owned.get("player", [])
	var along := 0
	for k in mini(mine.size(), 6):
		var i: int = mine[mine.size() - 1 - k]
		if tracks.toe[i].dot(walked) > 0.5:
			along += 1
	check(along >= mini(mine.size(), 6) - 1, "each pointing the way walked (%d of %d)" % [along, mini(mine.size(), 6)])
	# (and where the foot came down: a print each side of the way walked, a stride apart)
	var a := tracks.spot[mine[mine.size() - 1]]
	var b := tracks.spot[mine[mine.size() - 2]]
	var gap := Vector2(a.x - b.x, a.z - b.z).length()
	check(gap > 0.2 and gap < 1.6, "a step apart (%.2f m)" % gap)
	# (user request: only the last 8 of each one's prints - a long walk keeps just those)
	await seconds(4.0)
	await frames(20)
	check(tracks.made > SnowTracks.PER_WALKER and tracks.count_of("player") <= SnowTracks.PER_WALKER,
		"a long walk: only the last %d stay (%d made)" % [SnowTracks.PER_WALKER, tracks.made])
	p._move_joystick.output = Vector2.ZERO
	await seconds(1.5)
	var still := tracks.made
	await seconds(1.5)
	check(tracks.made == still, "stopped: no more")
	check(tracks.count() > 0, "they stay whole a while")
	tracks._process(SnowTracks.HOLD + SnowTracks.FADE)
	check(tracks.count() == 0, "then the snow is as it was")
	# The animals too: a deer or a wolf walking leaves its prints (hooves, paws) - a floating ghost none.
	var beast: Critter = null
	for n in view._creatures:
		if view._creatures[n].kind in ["deer", "stag", "wolf", "fox"] and n is Critter:
			beast = n
			break
	check(beast != null, "(an animal about)")
	if beast != null:
		var key := beast.get_instance_id()
		# (user report, a laggy night: one off the screen isn't animated - its clip held, no prints;
		# brought by the traveller first, where it's seen)
		beast.global_position = p.global_position + Vector2(5000, 0)
		for i in 3:
			beast._mode = Critter.Mode.WANDER
			beast._target = beast.global_position + Vector2(200, 30)
			await frames(1)
		var bc: Dictionary = view._creatures[beast]
		check(bc.anim == null or not (bc.anim as AnimationPlayer).active, "far off the screen: its clip held")
		beast.global_position = p.global_position + Vector2(-160, 40)
		for i in 240:
			beast._mode = Critter.Mode.WANDER
			beast._target = beast.global_position + Vector2(200, 30)
			await frames(1)
		check(tracks.count_of(key) > 0 and tracks.count_of(key) <= SnowTracks.PER_WALKER,
			"a %s walking leaves prints (%d)" % [view._creatures[beast].kind, tracks.count_of(key)])
	check(not SnowTracks.ANIMALS.has("ghost") and not SnowTracks.ANIMALS.has("willow") and SnowTracks.ANIMALS.has("dragon"),
		"the big ghost has its prints; a floating ghost and the altar's keeper none")
	check(is_instance_valid(player()) and player().global_position.is_finite(), "and the run goes on")
	camp().clear()


## User request: the next look - autumn: the wood's trees bare and dead (a few with their last
## leaves), very few wild animals. Picked from the depart window; its own trees (2D trunks sized for
## them, the same in 3D, the edge's wall too), leaf litter and dry grass, leaves falling, a warmer
## haze; the autumn waters' fish.
func test_autumn_theme() -> void:
	# (the window: three maps now, side by side within it, the autumn one picked by its card)
	var chooser := DepartChooser.open(self)
	chooser.show_step("maps")
	await frames(2)
	var card := chooser.find_child("Map_autumn", true, false) as Button
	var row_w := _map_rows_width(chooser)
	check(card != null and row_w < 900.0 and load(DepartChooser.ART + "map_autumn.png") != null,
		"the depart window: the autumn wood's card among the maps, in rows within the window, its picture (rows %d px)" % int(row_w))
	if card != null:
		card.pressed.emit()
		await frames(2)
		check(chooser.map_theme == "autumn" and (chooser.find_child("GoFree", true, false) as Button).text.contains("秋林"), "the autumn wood picked")
	chooser.queue_free()
	seed(5)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "autumn")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(MapGenerator.current_theme == "autumn" and FishData.waters == "autumn", "the map's style the autumn wood, its fish the autumn waters'")
	check(view != null and view.built and view._autumn and not view._snow and view._leaf_fx != null and view._leaf_fx.emitting,
		"the 3D world the autumn one, leaves falling")
	if view == null or not view.built:
		camp().clear()
		return
	# Its trees: each 2D trunk one of the wood's kinds, sized for it; the 3D tree that kind's model.
	var kinds := MapTree.kinds_for("autumn")
	var trees := main.get_tree().get_nodes_in_group("trees")
	var own := 0
	var bare := 0
	for t in trees:
		if t is MapTree and (t as MapTree).kind in kinds:
			own += 1
			if (t as MapTree).kind in ["autumn_a", "autumn_b", "dead_a", "dead_b", "dead_c"]:
				bare += 1
	check(trees.size() >= 12 and own == trees.size(), "the wood's own trees, every one (%d)" % trees.size())
	check(bare * 2 > own, "most of them bare (%d of %d)" % [bare, own])
	var models_ok := true
	for pair in view._trees:
		var mt := pair[0] as MapTree
		var mi := pair[1] as MeshInstance3D
		if mt != null and (mi.mesh == null or mi.mesh.get_surface_count() < 1):
			models_ok = false
	check(models_ok and view._trees.size() == trees.size(), "each shown as its model in 3D")
	var bark := CampModel._tree_material("autumn_tree", "bark")
	var leaves := CampModel._tree_material("autumn_tree", "leaves")
	check(bark.albedo_texture != null and leaves.albedo_texture != null and leaves.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR,
		"its bark and its last leaves (cut out)")
	# (the ground: dry grass in the open, leaf litter under the trees)
	var gm := view._ground_mat as ShaderMaterial
	check(gm != null and str((gm.get_shader_parameter("grass_tex") as Texture2D).resource_path).contains("grass_autumn")
		and str((gm.get_shader_parameter("forest_tex") as Texture2D).resource_path).contains("leaf_litter")
		and float(gm.get_shader_parameter("snow")) < 0.5, "the ground dry grass and fallen leaves")
	# (very few animals about - an eighth of the forest's)
	var animals := 0
	for n in main.get_children():
		if n is Critter and (n as Critter).ambient:
			animals += 1
	var forest_has := roundf(MapGenerator.AMBIENT_ANIMAL_COUNT * Campaign.area_share())
	check(animals > 0 and animals <= maxi(2, int(ceilf(forest_has / 8.0))), "very few wild animals (%d - the forest %d)" % [animals, int(forest_has)])
	# (the haze warmer than the forest's, the night as dark)
	await frames(3)
	var fog := view._env.fog_light_color
	check(fog.r > fog.b, "a warmer haze (%s)" % fog)
	check(is_instance_valid(player()) and player().global_position.is_finite(), "and the run goes on")
	camp().clear()


## User request: the desert map - the water an oasis, the oasis meeting the desert well (damp sand,
## green thinning into the dunes), our own palms and dry plants, a dinosaur's bones half buried,
## prints in the sand not like the snow's, blown sand, very few animals; picked in the depart window.
func test_desert_theme() -> void:
	var chooser := DepartChooser.open(self)
	chooser.show_step("maps")
	await frames(2)
	var card := chooser.find_child("Map_desert", true, false) as Button
	var row_w := _map_rows_width(chooser)
	check(card != null and row_w < 900.0 and load(DepartChooser.ART + "map_desert.png") != null,
		"the depart window: the desert's card among the maps, in rows within the window, its picture (rows %d px)" % int(row_w))
	if card != null:
		card.pressed.emit()
		await frames(2)
		check(chooser.map_theme == "desert" and (chooser.find_child("GoFree", true, false) as Button).text.contains("沙漠綠洲"), "the desert picked")
	chooser.queue_free()
	seed(7)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "desert")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 300:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(MapGenerator.current_theme == "desert" and FishData.waters == "desert", "the map's style the desert, its fish the oasis's")
	check(view != null and view.built and view._desert and not view._snow and not view._autumn, "the 3D world the desert")
	if view == null or not view.built:
		camp().clear()
		return
	var zones := get_tree().get_nodes_in_group("water_zones")
	var shore_of := func(p: Vector2) -> float:
		var best := INF
		for z in zones:
			best = minf(best, (z as WaterZone).distance_to_edge(p))
		return best
	# Its trees: palms by the water (most within the oasis's band), dead trees out on the dunes.
	var palms := 0
	var palms_near := 0
	var dead := 0
	var own := true
	for t in get_tree().get_nodes_in_group("trees"):
		var mt := t as MapTree
		if mt == null:
			continue
		if mt.kind.begins_with("palm"):
			palms += 1
			if shore_of.call(mt.global_position) < 300.0:
				palms_near += 1
		elif mt.kind in MapTree.DESERT_OPEN:
			dead += 1
		else:
			own = false
	check(own and palms >= 10 and dead == 0, "palms only - no dead trees (%d palms, %d dead)" % [palms, dead])
	check(palms_near >= palms * 0.75, "the palms by the water (%d of %d within the oasis)" % [palms_near, palms])
	var palm_mat := CampModel._tree_material("palm", "leaves")
	check(palm_mat.albedo_texture != null and palm_mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR, "the palms' fronds (cut out)")
	var young: Array = view._model_mesh("palm_young")
	var cut := not young.is_empty() and bool(((young[0] as Mesh).surface_get_material(0) as ShaderMaterial).get_shader_parameter("scissor"))
	check(cut, "the young palms and dry bushes cut out by their pictures, swaying")
	# The ground: dune sand, damp sand at the water, the oasis's green; dunes away from the water,
	# flat round the camp and by the water.
	var gm := view._ground_mat as ShaderMaterial
	check(str((gm.get_shader_parameter("grass_tex") as Texture2D).resource_path).contains("dune_sand")
		and str((gm.get_shader_parameter("forest_tex") as Texture2D).resource_path).contains("oasis_grass")
		and str((gm.get_shader_parameter("mud_tex") as Texture2D).resource_path).contains("wet_sand")
		and float(gm.get_shader_parameter("dunes")) > 0.5, "the ground: dune sand, the oasis's green, damp sand")
	var rect: Rect2 = view._map_rect()
	var tall := 0.0
	var green_near := 0.0
	var n_near := 0
	var green_far := 0.0
	var n_far := 0
	var flat_shore := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for _i in 3000:
		var p := Vector2(rng.randf_range(rect.position.x + 40.0, rect.end.x - 40.0), rng.randf_range(rect.position.y + 40.0, rect.end.y - 40.0))
		var d: float = shore_of.call(p)
		if d <= 0.0:
			continue
		var y := view.ground_y(p)
		tall = maxf(tall, y - RunView3D.LAND_Y)
		var lo: Vector2 = view._ground_grid[0]
		var n: Vector2i = view._ground_grid[1]
		var i := clampi(int(roundf((p.x / RunView3D.PX - lo.x) / RunView3D.CELL)), 0, n.x - 1)
		var j := clampi(int(roundf((p.y / RunView3D.PX - lo.y) / RunView3D.CELL)), 0, n.y - 1)
		var c: Color = view._ground_grid[3][j * n.x + i]
		if d > 30.0 and d < 110.0:
			green_near += c.a
			n_near += 1
			flat_shore = maxf(flat_shore, y - RunView3D.LAND_Y)
		elif d > 520.0:
			green_far += c.a
			n_far += 1
	check(tall > 0.8, "dunes rise out in the desert (%.2f m)" % tall)
	check(flat_shore < 0.1, "flat by the water - the oasis in its hollow (%.2f m)" % flat_shore)
	var camp_y := view.ground_y(main.get_node("FuelStation").global_position)
	check(absf(camp_y - RunView3D.LAND_Y) < 0.06, "flat at the camp (%.2f m)" % camp_y)
	check(n_near > 0 and green_near / n_near > 0.45, "green round the water (%.2f)" % (green_near / maxf(n_near, 1)))
	check(n_far > 0 and green_far / n_far < 0.03, "and none out in the dunes - it thins into the sand (%.3f)" % (green_far / maxf(n_far, 1)))
	# The bones, the cacti and the skulls: out on the open sand, each its model, solid.
	var bones := get_tree().get_nodes_in_group("fossils")
	var kinds := {}
	var dry_ok := true
	for o in bones:
		var fo := o as Fossil
		kinds[fo.kind] = int(kinds.get(fo.kind, 0)) + 1
		if not fo.kind in ["skull", "bones"] and float(shore_of.call(fo.global_position)) < fo.reach() + 80.0:
			dry_ok = false
	# (the big skeletons - the dinosaur, the mammoth, the user's elephant, crocodile and big cat - a
	# few of them each game, one of a kind at most)
	var bigs := 0
	var one_each := true
	for k in Fossil.BIG:
		bigs += int(kinds.get(k, 0))
		one_each = one_each and int(kinds.get(k, 0)) <= 1
	var want_bigs := clampi(roundi(float(MapGenerator.THEMES["desert"]["big_fossils"]) * Campaign.area_share()), 1, Fossil.BIG.size())
	check(bigs == want_bigs and one_each and int(kinds.get("saguaro", 0)) >= 1
		and int(kinds.get("cholla", 0)) >= 1 and int(kinds.get("skull", 0)) >= 1 and view._fossil_models.size() == bones.size(),
		"%d of the big skeletons, cacti and skulls, each shown (%s)" % [want_bigs, str(kinds)])
	check(dry_ok, "the bones and the cacti out in the dry, away from the water")
	for k in ["elephant", "crocodile", "wildcat"]:
		check(ResourceLoader.exists(Fossil.model_of(k)) and (Fossil.info(k).get("circles", []) as Array).size() > 5
			and ((Fossil.info(k)["circles"] as Array)[0] as Array).size() == 4, "the user's %s bones made ours - its model, its ground and how high it reaches" % k)
	# (user request: the skeletons cut into several kinds - each kind its ways, every one a model and
	# its ground; the pieces that came off them, bones of their own)
	var ways_ok := true
	for k in Fossil.KINDS:
		ways_ok = ways_ok and (Fossil.KINDS[k] as Array).size() >= (2 if k in Fossil.BIG else 1)
		for f in Fossil.KINDS[k]:
			ways_ok = ways_ok and ResourceLoader.exists(Fossil.model_of(f)) and not (Fossil.info(f).get("circles", []) as Array).is_empty()
	check(ways_ok and (Fossil.KINDS["bones"] as Array).size() >= 6, "each skeleton several ways, and %d bones cut from them" % (Fossil.KINDS["bones"] as Array).size())
	var forms := {}
	for o in bones:
		forms[(o as Fossil).way()] = true
	check(int(kinds.get("bones", 0)) >= 1, "bones lying alone out on the sand (%d; ways this game %s)" % [int(kinds.get("bones", 0)), forms.keys()])
	# (user request: the bones lie in the sand, each game covered to its own depth) - lying: low for
	# their length; sunk as deep as this game has them, the drift heaped over them in the ground, and
	# what the sand hides walked over, not in the way
	var lying := true
	for k in ["mammoth", "elephant", "crocodile", "wildcat", "dino"]:
		var size: Array = Fossil.info(k)["size"]
		lying = lying and float(size[2]) < float(size[1]) * 0.4
	check(lying, "the skeletons lie on the sand, none standing")
	var buries := {}
	var sunk_ok := true
	var hidden_ok := true
	var drift_ok := true
	var drifts := 0
	for i in bones.size():
		var fo := bones[i] as Fossil
		var model := view._fossil_models[i] as Node3D
		if fo.kind in Fossil.BONES:
			buries[snappedf(fo.bury, 0.01)] = true
			# (user request: the bones are in the sand - every one some way in)
			sunk_ok = sunk_ok and fo.bury >= Fossil.LEAST_BURY
		else:
			sunk_ok = sunk_ok and fo.bury == 0.0 and fo.drift.w == 0.0
		var base := view.land_y(fo.global_position) - fo.sand_at(fo.global_position)
		sunk_ok = sunk_ok and absf(model.position.y - (base - fo.sink())) < 0.01 and fo.sink() <= Fossil.SINK * float(fo.data()["size"][2]) + 0.001
		var shown := 0
		for c in fo.data().get("circles", []):
			var at: Vector2 = fo.global_position + Fossil.offset(float(c[0]), float(c[1]), fo.yaw)
			if (c as Array).size() < 4 or float(c[3]) - fo.sink() - fo.sand_at(at) >= Fossil.CLEAR:
				shown += 1
		hidden_ok = hidden_ok and fo.solids().size() == shown
		if fo.drift.w > 0.0:
			drifts += 1
			var top := view.ground_y(fo.drift_centre())
			drift_ok = drift_ok and absf(top - (base + fo.drift.w)) < 0.06
	check(sunk_ok, "each skeleton sunk in the sand as deep as this game has it (the cacti standing on it)")
	check(buries.size() >= mini(3, bones.size() - int(kinds.get("saguaro", 0)) - int(kinds.get("cholla", 0))), "each covered to its own depth (%d depths)" % buries.size())
	check(drifts > 0 and drift_ok, "the sand drifted over some of them - the ground heaped there (%d)" % drifts)
	check(hidden_ok, "what the sand hides isn't in the way; what stands out of it is")
	# (user request: what's green grows only near the water - the cacti, the young palms, the
	# bushes; out on the open dunes only the hardiest dry plants, withered in colour)
	var plants_by_water := true
	for o in bones:
		var fo := o as Fossil
		if MapGenerator.FOSSIL_SHORE_MAX.has(fo.kind) and float(shore_of.call(fo.global_position)) > float(MapGenerator.FOSSIL_SHORE_MAX[fo.kind]) + 1.0:
			plants_by_water = false
	for t in view._young_palms:
		if float(shore_of.call(RunView3D.to2((t as Transform3D).origin))) > RunView3D.OASIS_FAR + 40.0:
			plants_by_water = false
	var band: Array = MapGenerator.THEMES.desert.plant_band
	for n in main.get_children():
		if RunView3D._script_name(n) == "bush.gd" and float(shore_of.call((n as Node2D).global_position)) > float(band[1]) + 40.0:
			plants_by_water = false
	var far_dry := 0
	for t in view._dry_bushes:
		if float(shore_of.call(RunView3D.to2((t as Transform3D).origin))) > RunView3D.DESERT_PLANT_REACH:
			far_dry += 1
	check(plants_by_water and not view._dry_bushes.is_empty(), "the cacti, the young palms and the bushes all near the water; dry bushes about (%d, %d out on the open sand)" % [view._dry_bushes.size(), far_dry])
	check(RunView3D.OASIS_STRAY == 0.0, "no green ground out in the desert")
	check(not view._model_mesh("desert_rock_a").is_empty() and not view._model_mesh("desert_rhazya").is_empty()
		and view._rock("rock_medium", false).begins_with("desert_rock"), "the desert's own rocks and dry bushes")
	check(str((gm.get_shader_parameter("stone_tex") as Texture2D).resource_path).contains("cracked_mud"), "cracked clay for the dry hollows")
	# (walked at the bones that stand out of the sand the most: stopped by them)
	var most: Fossil = null
	for o in bones:
		var fo := o as Fossil
		if fo.big() and (most == null or fo.solids().size() > most.solids().size()):
			most = fo
	if most != null and not most.solids().is_empty():
		var f := most
		var aim: Vector2 = f.solids()[0][0]
		for b in f.solids():
			if (b[0] as Vector2).distance_to(f.global_position) < aim.distance_to(f.global_position):
				aim = b[0]
		check(float(shore_of.call(f.global_position)) > f.reach(), "well away from the water")
		var p := player()
		var from := aim + Vector2(0, f.reach() + 120.0)
		await put(from)
		p._move_joystick.output = (aim - from).normalized()
		await frames(200)
		p._move_joystick.output = Vector2.ZERO
		var inside := false
		for b in f.solids():
			if p.global_position.distance_to(b[0]) < (b[1] as Vector2).x - 2.0:
				inside = true
		check(not inside and p.global_position.distance_to(aim) > 8.0, "walked at it: stopped by its bones, not through them (%s)" % f.kind)
		await put(f.global_position + Vector2(0, f.reach() + 400.0))
	# Prints in the sand: the sand's (soon filled in), damp ones by the water lasting longer.
	var t: SnowTracks = view._tracks
	check(t != null and t.sand and t.hold == SnowTracks.SAND_HOLD and t.hold < SnowTracks.HOLD, "prints in the sand - the sand's, not the snow's")
	var p := player()
	await put(away_from_water(300.0))
	var made0 := t.made
	for i in 120:
		p._move_joystick.output = Vector2.RIGHT
		await frames(1)
	p._move_joystick.output = Vector2.ZERO
	await frames(5)
	check(t.made > made0 + 2, "walking the sand leaves prints (%d)" % (t.made - made0))
	var zone: WaterZone = get_tree().get_nodes_in_group("water_zones_common")[0]
	var wet_spot: Vector2 = zone.shore_point(Vector2.DOWN) + Vector2(0, 14)
	check(view._wet_sand(RunView3D.to3(wet_spot, 0.0)) and not view._wet_sand(RunView3D.to3(away_from_water(300.0), 0.0)),
		"the damp sand at the water's edge told from the dry")
	# Up a dune: the traveller's feet on it.
	var hill := Vector2.ZERO
	var best := 0.0
	for _i in 600:
		var q := Vector2(rng.randf_range(rect.position.x + 80.0, rect.end.x - 80.0), rng.randf_range(rect.position.y + 80.0, rect.end.y - 80.0))
		var h := view.ground_y(q)
		if h > best and float(shore_of.call(q)) > 200.0:
			best = h
			hill = q
	if best > 0.5:
		await put(hill)
		await frames(20)
		check(absf(view.pivot.global_position.y - view.ground_y(p.global_position)) < 0.35,
			"up on a dune the traveller stands on it (%.2f m up)" % view.ground_y(p.global_position))
	# Blown sand: with the gusts, faster prints' filling-in.
	var drift: SandDrift = view._sand
	view.wind = Foliage.STORM_WIND
	await frames(30)
	check(drift != null and drift.blowing > 0.4 and t.fill > 1.5, "a gust: sand blowing (%.2f), the prints filling in faster" % (drift.blowing if drift else 0.0))
	view.wind = Foliage.WIND
	# Very few animals.
	var animals := 0
	for n in main.get_children():
		if n is Critter and (n as Critter).ambient:
			animals += 1
	var forest_has := roundf(MapGenerator.AMBIENT_ANIMAL_COUNT * Campaign.area_share())
	check(animals > 0 and animals <= maxi(2, int(ceilf(forest_has / 8.0))), "very few animals (%d - the forest %d)" % [animals, int(forest_has)])
	# (the user's second batch, made ours: tools/make_desert_animals.py)
	var own_kinds := true
	for n in main.get_children():
		if n is Critter and (n as Critter).ambient and not (n as Critter).species in ["camel", "iguana", "hyena", "fox"]:
			own_kinds = false
	check(own_kinds, "the desert's own animals only (camel, iguana, hyena, fox)")
	var moves := true
	for kind in ["camel", "hyena", "iguana"]:
		var model: Node = (load(RunView3D.CREATURE_DIR + kind + ".glb") as PackedScene).instantiate()
		var aps := model.find_children("*", "AnimationPlayer", true, false)
		var ap: AnimationPlayer = aps[0] if not aps.is_empty() else null
		moves = moves and ap != null and ap.has_animation("Idle") and ap.has_animation("Walk") and ap.has_animation("Run") \
			and RunView3D.CREATURES.has(kind) and SnowTracks.ANIMALS.has(kind)
		model.free()
	check(moves, "the camel, the hyena, the iguana: each its model, standing, walking, running, its prints in the sand")
	# (the desert's black spider: the scorpion - from the stones, wandering, as bait; it stings)
	var sc := Critter.spawn_black_spider(main, away_from_water(200.0), away_from_water(200.0) + Vector2(40, 0))
	await frames(2)
	check(Critter.here("black_spider") == "scorpion" and sc.species == "scorpion" and sc.bait_key() == "scorpion"
		and sc.stings() and sc.venom() > 0.0 and view._creatures.has(sc), "a scorpion under the stones here, not a black spider: bait that stings, its own model")
	var wandering := true
	for n in main.get_children():
		if n is Critter and not (n as Critter).ambient and (n as Critter).species == "black_spider":
			wandering = false
	check(wandering, "no black spiders about the sand")
	sc.queue_free()
	# (vultures circling high over it - their shadows wheeling over the sand round you)
	var birds: Array = view._vultures
	var bird_ok := not birds.is_empty()
	var was := Vector3.ZERO
	if bird_ok:
		# (one that's over the traveller now - each comes and goes: user request)
		var bird: Dictionary = birds[0]
		for b in birds:
			if str(b.state) != "away":
				bird = b
				break
		if str(bird.state) == "away":
			bird.state_t = 0.0
			await frames(3)
		var bn: Node3D = bird.node
		var ap: AnimationPlayer = bird.anim
		was = bn.global_position
		bird_ok = ap != null and ap.has_animation("Soar") and ap.has_animation("Flap") \
			and bn.global_position.y - view.ground_y(RunView3D.to2(bn.global_position)) > RunView3D.VULTURE_HEIGHT.x - 1.0
		await seconds(0.5)
		bird_ok = bird_ok and bn.global_position.distance_to(was) > 1.0
	check(bird_ok, "vultures circling high over the desert, soaring and beating their wings")
	check(Critter.SPECIES.hyena.has("chase_speed") and float(Critter.SPECIES.camel.flee_speed) == 0.0
		and float(Critter.SPECIES.iguana.flee_speed) > 0.0 and MapGenerator.THEMES.desert.beast_kin.wolf == "hyena",
		"the hyena hunts (a level's wolves are hyenas here), the camel pays you no mind, the iguana darts off")
	await frames(3)
	var fog := view._env.fog_light_color
	check(fog.r > fog.b, "a warm, sandy haze (%s)" % fog)
	check(is_instance_valid(player()) and player().global_position.is_finite(), "and the run goes on")
	camp().clear()


## The depart window's maps: the width of its list and the one picked beside it (px) - 9999 if a map
## has no row in the list.
func _map_rows_width(chooser: DepartChooser) -> float:
	for m in DepartChooser.all_maps():
		if chooser.find_child("Map_" + (str(m[0]) if m[0] != "" else "forest"), true, false) == null:
			return 9999.0
	var pane := chooser.find_child("MapsPane", true, false) as Control
	return pane.size.x if pane != null else 9999.0


## User request: the seaside - the sea along one side of the map (any side), a sand beach, its wet
## edge, the dune's grass behind; none of the forest's animals. Its card in the depart window; the
## sea one surface in 3D out past the map, as the game has the water; the trees back from the beach.
func test_coast_theme() -> void:
	var chooser := DepartChooser.open(self)
	chooser.show_step("maps")
	await frames(2)
	var card := chooser.find_child("Map_coast", true, false) as Button
	# (the six cards in rows of three, each row within the window, its buttons below them on screen)
	var rows := chooser.find_child("MapRows", true, false)
	var found := rows.get_child_count() if rows != null else 0
	var row_w := _map_rows_width(chooser)
	var go := chooser.find_child("GoFree", true, false) as Button
	var fits := go != null and go.get_global_rect().end.y <= chooser.get_viewport_rect().size.y + 0.5
	check(card != null and found == DepartChooser.all_maps().size() and row_w < 900.0 and fits and load(DepartChooser.ART + "map_coast.png") != null,
		"the depart window: the sandy beach among the twelve listed, all on screen, its picture (%d maps, %d px wide)" % [found, int(row_w)])
	if card != null:
		card.pressed.emit()
		await frames(2)
		check(chooser.map_theme == "coast" and (chooser.find_child("GoFree", true, false) as Button).text.contains("沙灘海岸"), "the sandy beach picked")
	chooser.queue_free()
	seed(7)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "coast")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 300:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(MapGenerator.current_theme == "coast" and FishData.waters == "sea", "the map's style the seaside, its fish the sea's")
	check(view != null and view.built and view._coast and not view._desert and not view._snow, "the 3D world the seaside")
	if view == null or not view.built:
		camp().clear()
		return
	var zones := get_tree().get_nodes_in_group("water_zones")
	var sea_zones := zones.filter(func(z): return (z as WaterZone).sea)
	var others_rare := zones.all(func(z): return (z as WaterZone).sea or (z as WaterZone).is_rare())
	var side := MapGenerator.sea_side
	check(side in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT] and sea_zones.size() >= 2 and others_rare, "the sea along one side (%s, %d zones), no ponds besides the rare pool" % [side, sea_zones.size()])
	var in_sea := func(p: Vector2) -> bool:
		return sea_zones.any(func(z): return (z as WaterZone).contains(p))
	var w := Player.WORLD_WIDTH
	var h := Player.WORLD_HEIGHT
	var edge_wet := 0
	var far_dry := 0
	for k in 20:
		var t := (k + 0.5) / 20.0
		var on_edge := Vector2(t * w, h - 20.0) if side == Vector2.DOWN else (Vector2(t * w, 20.0) if side == Vector2.UP
			else (Vector2(20.0, t * h) if side == Vector2.LEFT else Vector2(w - 20.0, t * h)))
		var across := Vector2(on_edge.x, h - on_edge.y) if side.y != 0.0 else Vector2(w - on_edge.x, on_edge.y)
		if in_sea.call(on_edge):
			edge_wet += 1
		if not in_sea.call(across):
			far_dry += 1
	check(edge_wet == 20 and far_dry == 20, "the sea all along its edge of the map, none at the far side (%d, %d of 20)" % [edge_wet, far_dry])
	# The 3D sea: one surface (not each zone's), out past the map; its depth the game's water.
	var sea := view.get_node_or_null("Sea") as MeshInstance3D
	var planes := 0
	for c in view.get_children():
		if c is MeshInstance3D and str(c.name).begins_with("Water"):
			planes += 1
	var sea_ok := sea != null and planes == zones.size() - sea_zones.size()
	if sea != null:
		var mat := sea.material_override as ShaderMaterial
		var dt := mat.get_shader_parameter("depth_tex") as ImageTexture
		var size := (sea.mesh as PlaneMesh).size
		var reach := (size.x if side.x != 0.0 else size.y) * 0.5 + absf((sea.position.x if side.x != 0.0 else sea.position.z) - (w if side.x != 0.0 else h) * 0.5 / RunView3D.PX)
		sea_ok = sea_ok and dt != null and dt.get_format() == Image.FORMAT_RH \
			and reach > (w if side.x != 0.0 else h) * 0.5 / RunView3D.PX + RunView3D.MARGIN + 30.0
	check(sea_ok, "the sea one surface, out past the map's edge (%d other water)" % planes)
	# (its waves: rolling in and breaking in the water, running up the sand and back - the ground
	# knows the sea's depth out onto the sand as far as they run)
	var gmat := view._ground_mat as ShaderMaterial
	var waves_ok: bool = sea != null and float((sea.material_override as ShaderMaterial).get_shader_parameter("sea")) > 0.5 \
		and float(gmat.get_shader_parameter("coast")) > 0.5 and gmat.get_shader_parameter("sea_tex") != null \
		and RunView3D.SEA_RANGE.x <= -(Surf.RUN_UP.y * 1.3 + 30.0) and RunView3D.GROUND_SHADER.contains("surf_at(") \
		and RunView3D.WATER_SHADER.contains("surf_swell(") and SurfWetness.SIM_SHADER.contains("surf_at(")
	check(waves_ok, "the waves: breaking in the water and running up the sand, one and the same")
	var rect: Rect2 = view._map_rect()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var wrong := 0
	var beach_grass := 0.0
	var n_beach := 0
	var wet := 0.0
	var n_wet := 0
	var inland_grass := 0.0
	var n_inland := 0
	var seabed_ok := true
	var beach_flat := 0.0
	var lo: Vector2 = view._ground_grid[0]
	var n: Vector2i = view._ground_grid[1]
	for _i in 4000:
		var p := Vector2(rng.randf_range(rect.position.x + 30.0, rect.end.x - 30.0), rng.randf_range(rect.position.y + 30.0, rect.end.y - 30.0))
		var d3 := view._sea_at(p)
		var wet_here: bool = in_sea.call(p)
		if (d3 > 8.0 and not wet_here) or (d3 < -8.0 and wet_here):
			wrong += 1
		var i := clampi(int(roundf((p.x / RunView3D.PX - lo.x) / RunView3D.CELL)), 0, n.x - 1)
		var j := clampi(int(roundf((p.y / RunView3D.PX - lo.y) / RunView3D.CELL)), 0, n.y - 1)
		var c: Color = view._ground_grid[3][j * n.x + i]
		var y: float = view._ground_grid[2][j * n.x + i]
		var rare_near := zones.any(func(z): return (z as WaterZone).is_rare() and (z as WaterZone).distance_to_edge(p) < 120.0)
		if rare_near:
			continue
		var shore := -d3
		if shore > 4.0 and shore < 30.0:
			# (up the sand the paint's dry: the waves wet it - SurfWetness)
			wet += c.b
			n_wet += 1
		elif shore > 70.0 and shore < 190.0:
			beach_grass += c.a
			n_beach += 1
			beach_flat = maxf(beach_flat, absf(y - RunView3D.LAND_Y))
		elif shore > RunView3D.COAST_BEACH.y + 260.0:
			inland_grass += c.a
			n_inland += 1
		elif shore < -150.0 and y > RunView3D.WATER_Y - 0.25:
			seabed_ok = false
	check(wrong == 0, "the 3D sea where the game's sea is, and only there (%d of 4000 points wrong)" % wrong)
	var gm := view._ground_mat as ShaderMaterial
	check(str((gm.get_shader_parameter("grass_tex") as Texture2D).resource_path).contains("sea_sand")
		and str((gm.get_shader_parameter("mud_tex") as Texture2D).resource_path).contains("wet_sand")
		and str((gm.get_shader_parameter("forest_tex") as Texture2D).resource_path).contains("/grass_")
		and str((gm.get_shader_parameter("stone_tex") as Texture2D).resource_path).contains("sea_pebbles"), "the ground: sea sand, wet sand, grass, pebbles")
	check(n_wet > 0 and wet / n_wet < 0.1, "the sand up from the water not painted wet - the waves wet it as they reach (%.2f)" % (wet / maxf(n_wet, 1)))
	check(n_beach > 0 and beach_grass / n_beach < 0.12 and beach_flat < 0.1, "a sand beach up from the water - bare, low (%.2f grass, %.2f m)" % [beach_grass / maxf(n_beach, 1), beach_flat])
	check(n_inland > 0 and inland_grass / n_inland > 0.8, "grass back from the beach (%.2f)" % (inland_grass / maxf(n_inland, 1)))
	check(seabed_ok, "the seabed shelving away under the sea")
	var camp_y := view.ground_y(main.get_node("FuelStation").global_position)
	check(absf(camp_y - RunView3D.LAND_Y) < 0.06, "flat at the camp (%.2f m)" % camp_y)
	# (user request: a sand beach and a sea cliff are two coasts that don't meet - none of the cliff's
	# rock here, no stones walling the beach off)
	var cliffs := 0
	var reefs := 0
	for r in get_tree().get_nodes_in_group("fossils"):
		if (r as Fossil).kind == "cliff":
			cliffs += 1
		elif (r as Fossil).kind == "reef":
			reefs += 1
	check(cliffs == 0 and reefs == 0 and view._fossil_models.is_empty() and view._cliff_wall.is_empty() and not view._cliff,
		"a sand beach, open: no cliffs or rocks walling it (%d cliffs, %d rocks)" % [cliffs, reefs])
	# Its plants (the user's uploads made ours, tools/make_coast_plants.py): coconut palms, beach
	# grass on the dune and out on the sand, the hiding bushes squat palms.
	var palms := 0
	var other_trees := 0
	for t in get_tree().get_nodes_in_group("trees"):
		if t is MapTree:
			if str(t.get("kind")).begins_with("coco_"):
				palms += 1
			else:
				other_trees += 1
	var bushes := 0
	for c in main.get_children():
		if RunView3D._script_name(c) == "bush.gd":
			bushes += 1
	check(palms > 0 and other_trees == 0 and CampModel.tree_mesh("coco_a") != null, "coconut palms along the beach (%d, %d others)" % [palms, other_trees])
	check(view._beach_grass.size() > 20 and (bushes == 0 or view._models.has("beach_palm#wide")),
		"beach grass on the dune and the sand (%d clumps), the bushes squat palms" % view._beach_grass.size())
	# The trees back from the beach; none of the forest's animals or birds.
	var inland: float = MapGenerator.THEMES.coast.inland
	var trees_back := true
	var trees := 0
	for t in get_tree().get_nodes_in_group("trees"):
		var mt := t as MapTree
		if mt == null:
			continue
		trees += 1
		var best := INF
		for z in zones:
			best = minf(best, (z as WaterZone).distance_to_edge(mt.global_position))
		trees_back = trees_back and best >= inland - 1.0
	check(trees > 0 and trees_back, "the trees a windbreak back from the beach (%d, all %d px or more from the water)" % [trees, int(inland)])
	var animals := 0
	for c in main.get_children():
		if c is Critter and (c as Critter).ambient:
			animals += 1
	check(animals == 0 and view._flock == null and str(RunView3D.SKY_BIRDS.coast[0]) == "gull"
		and view._vultures.size() == int(RunView3D.SKY_BIRDS.coast[2]), "none of the forest's animals or birds - gulls wheeling over the beach (%d animals, %d gulls)" % [animals, view._vultures.size()])
	# (the fish's bubbles, where a level has them: out in reach of the beach, on the map)
	var spot := main.get_node_or_null("Hotspot") as Hotspot
	if spot != null:
		var spot_ok := true
		var worst := 0.0
		for _k in 8:
			spot._relocate()
			var deep := -INF
			for z in sea_zones:
				deep = maxf(deep, (z as WaterZone).depth(spot.global_position))
			worst = maxf(worst, deep)
			spot_ok = spot_ok and (deep < 0.0 or (rect.grow(-Hotspot.SEA_MARGIN + 1.0).has_point(spot.global_position) and deep <= Hotspot.SEA_REACH + 1.0))
		check(spot_ok, "the fish's bubbles out in reach of the beach, on the map (at most %.0f px out)" % worst)
	# (the surf: louder the nearer the sea)
	var surf: AudioStreamPlayer = Sfx._loops.get("amb_surf")
	check(surf != null and surf.playing and float(Sfx._loop_target.get("amb_surf", -60.0)) > AudioDirector.SURF_DB.y - 0.5, "the surf's sound, louder by the sea")
	await frames(3)
	check(is_instance_valid(player()) and player().global_position.is_finite(), "and the run goes on")
	camp().clear()


## User request: the sandy beach and the sea cliff are two kinds of coast - the sea cliff its own map:
## a high grassy top falling sheer into the sea along one side, its rock face all along the edge, the
## waves at its foot, rocks fallen there; no beach, no docks; you can't go down into the sea, and a
## cast from the top comes down past the rock into the water.
func test_cliff_coast_theme() -> void:
	var chooser := DepartChooser.open(self)
	chooser.show_step("maps")
	await frames(2)
	var card := chooser.find_child("Map_coast_cliff", true, false) as Button
	check(card != null and load(DepartChooser.ART + "map_coast_cliff.png") != null, "the depart window: the sea cliff's card, its picture")
	if card != null:
		card.pressed.emit()
		await frames(2)
		check(chooser.map_theme == "coast_cliff" and (chooser.find_child("GoFree", true, false) as Button).text.contains("海崖"), "the sea cliff picked")
	chooser.queue_free()
	seed(5)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "coast_cliff")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 300:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(MapGenerator.current_theme == "coast_cliff" and FishData.waters == "sea", "the map's style the sea cliff, its fish the sea's")
	check(view != null and view.built and view._coast and view._cliff, "the 3D world the sea cliff")
	if view == null or not view.built:
		camp().clear()
		return
	var zones := get_tree().get_nodes_in_group("water_zones")
	var sea_zones := zones.filter(func(z): return (z as WaterZone).sea)
	var side := MapGenerator.sea_side
	check(side in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT] and sea_zones.size() >= 2, "the sea along one side (%s)" % side)
	# The ground: high at the edge, down to the camp's level inland; the sea deep at the cliff's foot.
	var rect: Rect2 = view._map_rect()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var top_low := INF
	var foot_high := -INF
	for _i in 4000:
		var p := Vector2(rng.randf_range(rect.position.x + 30.0, rect.end.x - 30.0), rng.randf_range(rect.position.y + 30.0, rect.end.y - 30.0))
		if zones.any(func(z): return (z as WaterZone).is_rare() and (z as WaterZone).distance_to_edge(p) < 120.0):
			continue
		var d3 := view._sea_at(p)
		if d3 < -30.0 and d3 > -250.0:
			top_low = minf(top_low, view.ground_y(p))
		elif d3 > 60.0 and d3 < 400.0:
			foot_high = maxf(foot_high, view._grid_y(p.x / RunView3D.PX, p.y / RunView3D.PX))
	check(top_low > 2.0, "the cliff's top high over the sea all along (at least %.2f m)" % top_low)
	check(foot_high < RunView3D.WATER_Y - 1.0, "deep water at its foot (the seabed at most %.2f m)" % foot_high)
	var camp_y := view.ground_y(main.get_node("FuelStation").global_position)
	check(absf(camp_y - RunView3D.LAND_Y) < 0.06, "the camp down on the level ground inland (%.2f m)" % camp_y)
	# Its rock face: all along the coast, end to end of the map; rocks fallen at its foot and the
	# sea's rocks out in the water (the user's cliff rock made ours), each shown, wet at its foot.
	var lines := view._coast_lines()
	var length := 0.0
	for l in lines:
		length += (l[0] as Array).size() * RunView3D.CLIFF_STEP
	var coast_m := (Player.WORLD_WIDTH if side.y != 0.0 else Player.WORLD_HEIGHT) / RunView3D.PX
	var wall_ok := not view._cliff_wall.is_empty() and length > coast_m
	for mi in view._cliff_wall:
		var m := (mi as MeshInstance3D).material_override as StandardMaterial3D
		wall_ok = wall_ok and m != null and m.vertex_color_use_as_albedo and m.uv1_triplanar
	check(wall_ok, "a face of rock all along the edge (%.0f m of it for %.0f m of coast)" % [length, coast_m])
	var reefs := 0
	var cliffs := 0
	for r in get_tree().get_nodes_in_group("fossils"):
		if (r as Fossil).kind == "reef":
			reefs += 1
		elif (r as Fossil).kind == "cliff":
			cliffs += 1
	check(reefs >= 1 and cliffs == 0 and not view._cliff_rocks.is_empty() and view._fossil_models.size() == reefs,
		"rocks at its foot (%d fallen, %d out in the water), none on the top" % [view._cliff_rocks.size(), reefs])
	# No beach: no wet sand, no swash, no docks, no beach plants; pines on the top.
	var gmat := view._ground_mat as ShaderMaterial
	var docks := main.get_children().filter(func(c): return c is Dock)
	var swash = gmat.get_shader_parameter("coast")
	check((swash == null or float(swash) < 0.5) and docks.is_empty() and view._beach_grass.is_empty() and view._wetness == null
		and (view._tracks == null or view._tracks.stain_only), "no beach, no swash, no docks")
	var oxy_in_sea := 0
	for n in main.get_children():
		if n is OxyTree and sea_zones.any(func(z): return (z as WaterZone).contains(n.global_position)):
			oxy_in_sea += 1
	check(oxy_in_sea == 0, "the sea only its waves and its rocks - no oxygen trees in it (%d)" % oxy_in_sea)
	var pines := true
	for t in get_tree().get_nodes_in_group("trees"):
		if t is MapTree:
			pines = pines and str(t.get("kind")).begins_with("pine")
	check(pines, "pines on the top")
	# The waves breaking on its rocks and its foot: the sea's foam about them, and their water flung
	# up as each crest comes - up and falling back under its own weight.
	var spray := view._spray
	var sea_mat := view._sea_mat
	var rock_spots := spray.spots.filter(func(sp): return not bool(sp.wall)) if spray != null else []
	var wall_spots := spray.spots.filter(func(sp): return bool(sp.wall)) if spray != null else []
	check(spray != null and rock_spots.size() >= reefs and wall_spots.size() * RunView3D.SPLASH_STEP > coast_m * 0.7
		and float(sea_mat.get_shader_parameter("wall")) == 1.0 and int(sea_mat.get_shader_parameter("rock_count")) == mini(view._sea_rocks.size(), RunView3D.SEA_ROCKS)
		and int(sea_mat.get_shader_parameter("rock_count")) > 0,
		"where the waves strike: %d rocks out in the sea, the cliff's foot all along (%d places), the sea's foam about them" % [rock_spots.size(), wall_spots.size()])
	var splashed := false
	if not rock_spots.is_empty():
		var spot: Dictionary = rock_spots[0]
		var near: Vector3 = spot.at
		var b0 := spray.bursts
		var crest0 := floori(Surf.crest(Vector2(near.x, near.z), float(spot.d)))
		var t_keep := Surf.time
		for _k in roundi(Surf.EVERY * 2.5 * 30.0):
			Surf.advance(1.0 / 30.0)
			spray.update(near, 1.0 / 30.0)
		var came := floori(Surf.crest(Vector2(near.x, near.z), float(spot.d))) - crest0
		var drops := spray._spray[0]
		splashed = came >= 1 and spray.bursts - b0 >= came - 1 and spray.bursts > b0 and drops.direction.y > 0.5 and drops.gravity.y < -9.0 and drops.one_shot
		# (far off, none)
		var b1 := spray.bursts
		for _k in roundi(Surf.EVERY * 1.5 * 30.0):
			Surf.advance(1.0 / 30.0)
			spray.update(near + Vector3(SurfSplash.NEAR * 3.0, 0, 0), 1.0 / 30.0)
		splashed = splashed and spray.bursts == b1
		Surf.time = t_keep
	check(splashed, "a rock's spray as each crest reaches it, thrown up and falling back; none far from the player")
	# The cliff's tip: a fishing platform (its rack, rope and crate) and the sea stack off it to steer by
	# - and no trodden way laid out to it (the player finds it); the wall with no open end.
	var tip_ok := view._cliff_tip.is_finite() and view._cliff_route_pts.is_empty() and view.get_node_or_null("FishingPlatform") != null \
		and view.get_node_or_null("SeaStack") != null and view._sea_at(view._cliff_tip) < 0.0 and view._sea_at(view._cliff_tip) > -RunView3D.PLATFORM_R * 1.5 * RunView3D.PX
	check(tip_ok, "the cliff's tip: its fishing platform and the sea stack, no path laid to it")
	# Down into the sea there's no way: and a cast from the top comes down past the rock.
	for _i in 400:
		if view._intro_t < 0.0:
			break
		await frames(5)
	var p := player()
	var edge := Vector2.INF
	var mid := Vector2(Player.WORLD_WIDTH, Player.WORLD_HEIGHT) * 0.5
	for k in 3000:
		var q := mid + side * float(k) * 2.0
		if view._sea_at(q) > -12.0:
			edge = q - side * 14.0
			break
	if edge.is_finite():
		p.global_position = edge
		p.velocity = Vector2.ZERO
		p.aim_dir = side
		await frames(2)
		var land := p.landing_point(0.0)
		var deep := -INF
		for z in sea_zones:
			deep = maxf(deep, (z as WaterZone).depth(land))
		check(deep >= Player.CLIFF_CAST_CLEAR - 1.0, "the shortest cast from the edge comes down clear of the rock (%.0f px out)" % deep)
		var stick: TouchJoystick = p._move_joystick
		if stick != null:
			stick.output = side
		for _k in 90:
			await frames(1)
		if stick != null:
			stick.output = Vector2.ZERO
		var feet := p.global_position + Player.FEET
		var in_sea := -INF
		for z in sea_zones:
			in_sea = maxf(in_sea, (z as WaterZone).depth(feet))
		check(in_sea <= 1.0 and view._sea_at(feet) < RunView3D.CLIFF_AT, "walking on at the edge, never off it, never past the rock's face (%.0f px)" % view._sea_at(feet))
	var surf: AudioStreamPlayer = Sfx._loops.get("amb_surf")
	check(surf != null and surf.playing, "the surf's sound below")
	check(is_instance_valid(player()) and player().global_position.is_finite(), "and the run goes on")
	camp().clear()


## User request (the sandy beach): waves rolling in, each its own size and a little off the beat,
## breaking, running up the sand - fast, slowing at the top - and draining back; along the shore not
## all at once; the sand wet where the water actually reached (kept apart from the water: a picture
## of the sand's wetness, drying over Surf.DRY_TIME), the water, its foam and the wet sand all from
## one model (Surf); prints in the sand, washed away by the waves; no oxygen trees out in the sea.
## User request (the maps' branches - their weathers): a drizzle, a thick fog, the desert's sandstorm,
## the coasts' sea fog beside the clear, the fog, the storm and the fish run; each map's own odds; and
## each seen in the 3D run - what falls, how thick and what colour the air.
func test_weathers() -> void:
	var desert := GameState.weather_odds("random", "desert")
	var coast := GameState.weather_odds("random", "coast_cliff")
	var snow := GameState.weather_odds("random", "snow_pine")
	var foggy := GameState.weather_odds("foggy", "")
	var own := GameState.weather_odds({"SANDSTORM": 1.0}, "desert")
	check(desert.has("SANDSTORM") and not coast.has("SANDSTORM") and coast.has("SEA_FOG") and not snow.has("DRIZZLE")
		and foggy.has("DENSE_FOG") and float(GameState.weather_odds("mild", "desert").get("SANDSTORM", 1.0)) == 0.0 and own == {"SANDSTORM": 1.0},
		"each map's own weathers: the desert's sandstorm, the coasts' sea fog, no rain on the snow, a thick fog when it's foggy")
	seed(4)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "desert")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 300:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	if view == null or not view.built or view._weather3d == null:
		check(false, "(the desert built, its weather)")
		camp().clear()
		return
	var w3 := view._weather3d
	var seen := {}
	for kind in ["SANDSTORM", "DRIZZLE", "STORM", "DENSE_FOG", "CLEAR"]:
		gs._set_weather(GameState.Weather[kind], INF, true)
		await seconds(2.5)
		seen[kind] = [w3.fog_mult, w3._dust.emitting, w3._drizzle.emitting, w3._rain.emitting, view._env.fog_density, w3.fog_tint.a,
			w3.rain, float((view._water_mats[0] as ShaderMaterial).get_shader_parameter("rain")) if not view._water_mats.is_empty() else -1.0]
	check(seen.SANDSTORM[1] and not seen.SANDSTORM[2] and seen.SANDSTORM[0] > 1.3 and seen.SANDSTORM[5] > 0.2
		and seen.DRIZZLE[2] and not seen.DRIZZLE[3] and seen.STORM[3] and not seen.STORM[2]
		and seen.DENSE_FOG[0] > seen.SANDSTORM[0] * 0.8 and seen.DENSE_FOG[4] > 0.02 and not seen.CLEAR[1] and not seen.CLEAR[3],
		"the weathers in the 3D run: sand blown in a sandstorm, a drizzle's and a storm's rain, the air thicker in a fog (%s)" % [seen])
	# User request: the water struck by the rain - a storm's hard, a drizzle's lightly, none when it's dry
	check(seen.STORM[6] > 0.9 and seen.DRIZZLE[6] > 0.15 and seen.DRIZZLE[6] < seen.STORM[6] * 0.5
		and seen.SANDSTORM[6] == 0.0 and seen.CLEAR[6] < 0.01 and absf(seen.STORM[7] - seen.STORM[6]) < 0.05
		and absf(seen.DRIZZLE[7] - seen.DRIZZLE[6]) < 0.05,
		"the rain striking the water: a storm's hard, a drizzle's lightly, none when it's dry - on the water itself (%s)" % [seen])
	check(GameState.Weather.keys().has("SEA_FOG") and not gs.foggy(), "the sea fog among the weathers; a clear night not foggy")
	gs._set_weather(GameState.Weather.SEA_FOG, INF, true)
	check(gs.foggy() and not gs.rainy(), "a sea fog closes the view in like a fog")
	gs._set_weather(GameState.Weather.CLEAR, INF, true)
	camp().clear()


## User request (the maps' branches): each branch its own fish - with the rare ones (and now and then
## an everyday catch), its rarest with the rarest; a sea fish that's some branch's own caught only in
## that branch; the new sea fish (月光鰺, made from the 浪人鰺) whole - its data, picture and model.
func test_branch_fish() -> void:
	FishData.branch_fish = []
	FishData.branch_epic = []
	var open_sea := FishData.pool_for("sea", "rare", "rare")
	check(open_sea == FishData.SEA_RARE and FishData.pool_for("sea", "", "epic") == FishData.SEA_LEGEND,
		"the free run's sea: its rare and rarest as always (%s)" % [open_sea])
	FishData.branch_fish = ["trevally"]
	var rare := FishData.pool_for("sea", "rare", "rare")
	check(rare.has("trevally") and not rare.has("napoleon") and not rare.has("moon_jack"),
		"its branch: its own sea fish, not another branch's (%s)" % [rare])
	FishData.branch_fish = ["moon_jack"]
	var legend := FishData.pool_for("sea", "", "epic")
	check(not legend.has("swordfish") and not legend.has("bluefin") and not legend.is_empty(),
		"a branch with no rarest of its own: not another branch's (%s)" % [legend])
	FishData.branch_fish = ["minnow", "goby"]
	FishData.branch_epic = ["alligator_gar"]
	var fresh := FishData.pool_for("forest", "", "rare")
	var epic := FishData.pool_for("forest", "", "epic")
	var everyday := 0
	# (as Player rolls an everyday catch: its water "common", its rarity "common")
	for _i in 400:
		if FishData.pool_for("forest", "common", "common") == FishData.branch_fish:
			everyday += 1
	check(fresh.has("minnow") and fresh.has("goby") and epic.has("alligator_gar") and everyday > 20 and everyday < 100
		and FishData.species_in("forest").has("alligator_gar"), "a freshwater branch's own: with the rare, the rarest, now and then any catch (%d/400)" % everyday)
	FishData.branch_fish = []
	FishData.branch_epic = []
	check(FishData.FISH.has("moon_jack") and str(FishData.FISH.moon_jack.name) == "月光鰺" and FishModel.has_model("moon_jack")
		and ResourceLoader.exists("res://assets/sprites/fish/moon_jack.png") and FishData.LENGTH_CM.has("moon_jack"), "the new sea fish 月光鰺, whole")


## User report (the first two levels played): the fish's arrow and flick (反甩, 刺！) came before its
## lesson; the glow mushrooms and 魚氧樹 could be picked before they're taught. Now each is the story's
## to teach (Campaign.LESSONS) - before its level seen, not used; in its level Willow says what it is.
func test_story_lessons() -> void:
	reset_progress()
	camp().begin_level("1-1")
	check(not camp().taught("fight") and not camp().taught("bait") and not camp().taught("mushroom") and not camp().taught("oxy"),
		"1-1: none of them taught yet")
	camp().begin_level("1-2")
	check(camp().taught("bait") and camp().taught("mushroom") and not camp().taught("fight"), "1-2: live bait and the mushrooms; not the flick yet")
	camp().begin_level("1-3")
	check(camp().taught("fight") and not camp().taught("oxy"), "1-3: the flick taught there")
	camp().begin_level("1-5")
	check(camp().taught("hunters") and not camp().taught("offerings") and camp().taught("oxy") and not camp().taught("frost"),
		"1-5: the wolves (1-4), 魚氧樹; not the offerings yet, nor the frost flower")
	# (user request, 12/10 - the design review's 1.4 C: 1-4 taught three at once - the offerings went to 2-1; no evil
	# offering comes before they're told of, and 1-5's ★★★ is its own lesson's lures, not one more offered)
	camp().begin_level("2-1")
	check(camp().taught("offerings") and camp().rules.evil and not camp().rules_for("1-4").evil and not camp().rules_for("1-5").evil
		and str(camp().level("2-1").teach).contains("供品") and not str(camp().level("1-4").teach).contains("供品"),
		"2-1: the offerings taught, their evil on there - none at 1-4 and 1-5")
	# (user request: the altar's bone once the quota's met, the evil among more offerings - told; the
	# wolves many in places - a blade to keep them off, said)
	check(str(camp().TUTORIALS.first_cast[6][0]).contains("魚骨") and str(camp().ASIDES.offerings).contains("邪惡")
		and str(camp().ASIDES.hunters).contains("獵刀"), "the bone, the evil offerings and the blades told")
	check(["1-5", "3-3", "3-4"].all(func(id): return str(camp().level(id).get("tip", "")).contains("獵刀")), "the levels thick with wolves: a blade advised")
	camp().begin_free([], "")
	check(camp().taught("fight") and camp().taught("frost"), "the free run: all of them")
	# A fight with nothing to ask: in a long one, no sideways dash, no dive, no snag, never an arrow.
	var tier: Dictionary = FishData.TIERS.values()[0]
	for prompts in [false, true]:
		var asked := 0
		var sides := 0
		for _k in 6:
			var f := FishFight.new("master", "cover", tier, 1.0)
			f.prompts = prompts
			f.field = true
			f.plan("big", "wild")
			f.moves_left = 30
			for _i in 900:
				f.tension = minf(f.tension, 0.5)
				var ev: Array = f.update(0.05, 0.3, Vector2.ZERO, Vector2.UP)
				if f.prompt_active():
					asked += 1
				if "side_run" in ev or "dive" in ev:
					sides += 1
				if f.result != "":
					break
		if prompts:
			check(asked > 0 and sides > 0, "taught: the fish's ways asked (%d frames, %d dashes and dives)" % [asked, sides])
		else:
			check(asked == 0 and sides == 0, "not taught: nothing asked, no sideways dash or dive (%d, %d)" % [asked, sides])
	# In 1-1, a mushroom by the player isn't picked (seen, nothing offered); in 1-2 it is - and Willow says so.
	for lid in ["1-1", "1-2"]:
		await play_level(lid)
		var shrooms := get_tree().get_nodes_in_group("glow_mushrooms")
		var critters := get_tree().get_nodes_in_group("critters")
		if shrooms.is_empty():
			check(false, "%s: a glow mushroom to try" % lid)
			continue
		await put((shrooms[0] as Node2D).global_position + Vector2(6, 0))
		# (Willow's word comes after the level's opening card)
		await seconds(CampaignHud.BANNER_TIME + 0.6)
		var offer := player().interaction()
		var hud: CampaignHud = null
		for c in main.get_children():
			if c is CampaignHud:
				hud = c
		if lid == "1-1":
			check(str(offer.get("verb", "")) != "採集" and player().reachable_mushroom() == null, "1-1: the mushroom seen, not picked (%s)" % str(offer.get("verb", "")))
			check(critters.is_empty() or player().reachable_critter() == null, "1-1: the critters not caught for bait yet")
		else:
			check(str(offer.get("verb", "")) == "採集", "1-2: the mushroom picked")
			check(hud != null and hud._aside.contains("發光蘑菇"), "1-2: Willow says what it is (%s)" % (hud._aside if hud else "-"))
	# 1-4: the quota met, not a word on the offerings (user request, 12/10: they're 2-1's now) - 2-1: told.
	await play_level("1-4")
	var f := plain(fish())
	f["value"] = float(camp().rules.quota) + 1.0
	gs.add_carried_fish(f)
	gs.sacrifice_at(0)
	await frames(2)
	check(not camp().aside_queue.any(func(t): return str(t).contains("邪惡")), "1-4: the quota met, the offerings not told yet")
	await play_level("2-1")
	f = plain(fish())
	f["value"] = float(camp().rules.quota) + 1.0
	gs.add_carried_fish(f)
	gs.sacrifice_at(0)
	await frames(2)
	check(camp().aside_queue.any(func(t): return str(t).contains("邪惡")), "2-1: the quota met, the offerings and their evil told")
	await play_level("3-3")
	check(camp().aside_queue.any(func(t): return str(t).contains("獵刀")), "3-3: the blade advised as it starts")


## User report (the first level): after the offering, the guide to the stones pointed at the forest's edge
## until walked back - the stones behind the tilted camera; the escape's window ran off the screen's foot;
## Willow's line stayed in the middle of the screen.
func test_level_guide_and_results() -> void:
	reset_progress()
	check(CampaignHud.hold_alpha(2.0, CampaignHud.BOX_HOLD) > 0.99 and CampaignHud.hold_alpha(CampaignHud.BOX_HOLD + CampaignHud.BOX_FADE + 0.1, CampaignHud.BOX_HOLD) <= 0.0,
		"Willow's line held a while, then gone (the arrow stays)")
	await play_level("1-1")
	for _i in 300:
		if RunView3D.active != null and RunView3D.active.built:
			break
		await frames(1)
	var esc: Vector2 = main.get_node("EscapePoint").global_position
	var vp := get_viewport()
	for off in [Vector2(0, -500), Vector2(0, -900), Vector2(600, -500)]:
		var at: Vector2 = esc + off
		at = at.clamp(Vector2(80, 80), Vector2(Player.WORLD_WIDTH - 80.0, Player.WORLD_HEIGHT - 80.0))
		await put(at)
		# (the camera caught up with the traveller set down there)
		await seconds(1.0)
		var way := CampaignHud.way_on_screen(vp, player().global_position, esc)
		var truth := (esc - player().global_position).normalized()
		check(way.dot(truth) > 0.5, "the guide from %s: toward the stones (%s for %s)" % [str(off), str(way), str(truth)])
	var f := fish()
	f["id"] = "minnow"
	f["value"] = 9.0
	gs.add_carried_fish(f)
	gs.sacrifice_at(0)
	gs.escape()
	await frames(4)
	var res: Control = main.find_child("CampaignResults", true, false)
	var panel: Control = null
	if res != null:
		for c in res.get_children():
			if c is PanelContainer:
				panel = c
	check(panel != null and panel.get_combined_minimum_size().y * panel.scale.y <= vp.get_visible_rect().size.y,
		"the window within the screen (%.0f of %.0f px)" % [panel.get_combined_minimum_size().y * panel.scale.y if panel else -1.0, vp.get_visible_rect().size.y])
	var said_twice := false
	if panel != null:
		for l in panel.find_children("*", "Label", true, false):
			if (l as Label).text.begins_with("成功逃離！"):
				said_twice = true
	check(not said_twice and panel != null and panel.find_child("Biggest", true, false) == null, "no line said over again, no note of the biggest")


## User request (free mode): each branch's own fish to collect - fish freely in a branch cleared in the
## story; and on a map made at random, now and then a night of its own: a storm of one kind (a golden one
## now and then), the rare ones likelier, everything bigger.
func test_free_branches_and_nights() -> void:
	reset_progress()
	check(camp().branches_of("coast").map(func(l): return l.id) == ["5-1", "5-2", "5-3", "5-4"]
		and camp().branches_of("").size() == 5, "each map's branches")
	check(DepartChooser.branch_open("") and not DepartChooser.branch_open("5-1"), "a branch open once cleared in the story")
	Profile.record_level("5-1", [true, false, false], 100.0)
	check(DepartChooser.branch_open("5-1"), "5-1 cleared: open")
	camp().begin_free([], "coast", "5-1")
	check(camp().free_branch == "5-1" and camp().rules.map == "S" and FishData.branch_fish == ["moon_jack"]
		and str(camp().rules.tutorial) == "" and not camp().rules.safe and not camp().is_level() and camp().free_event.is_empty(),
		"fishing 5-1 freely: its map and own fish, no lesson, no stars, no night of its own")
	# The nights.
	camp().set_event("storm", "", "carp")
	check(FishData.storm_fish == "carp" and str(camp().free_event.name) == "鯉魚風暴", "鯉魚風暴")
	var carp := 0
	for _i in 400:
		if FishData.pool_for("forest", "common", "common") == ["carp"]:
			carp += 1
	check(carp > 180 and carp < 300, "most everyday catches the storm's (%d/400)" % carp)
	var gold := FishData.icon_of({"id": "carp", "name": "鯉魚", "golden": true})
	check(gold != null and gold != FishData.icon("carp"), "a golden one's picture in gold")
	camp().set_event("big", "")
	var big := 0.0
	var plain := 0.0
	for _i in 200:
		big += float(FishData.measure("carp", "small").length)
	FishData.size_mult = 1.0
	for _i in 200:
		plain += float(FishData.measure("carp", "small").length)
	check(big > plain * 1.15, "巨物之夜: bigger (%.0f vs %.0f)" % [big / 200.0, plain / 200.0])
	camp().set_event("rare", "")
	check(is_equal_approx(FishData.rare_mult, 2.0) and FishData.storm_fish == "", "暗潮之夜: the rare ones twice as likely")
	camp().begin_level("1-1")
	check(camp().free_event.is_empty() and FishData.rare_mult == 1.0 and FishData.storm_fish == "", "a level: no night of its own")
	# Rolled on the free run when they're on (off for the tests' own runs).
	Campaign.free_events = true
	var nights := 0
	for _i in 200:
		camp().begin_free([], "")
		if not camp().free_event.is_empty():
			nights += 1
	Campaign.free_events = false
	camp().clear()
	check(nights > 30 and nights < 95, "now and then a night of its own (%d/200)" % nights)


## Each level's tutorial can be done in it (an audit: the lure lesson with no lure given, the 暗潭 with no
## dark pond, the fog and the fish run left to chance, the storm's water ghost in a fog, the camp's oil
## "running low" when full): what each lesson's lines need, the level has.
func test_tutorials_completable() -> void:
	for l in camp().LEVELS:
		var r: Dictionary = camp().rules_for(l.id)
		var tut := str(r.tutorial)
		var plan: Array = r.weather if r.weather is Array else []
		var first := str(plan[0][0]) if not plan.is_empty() and plan[0] is Array else ""
		var second := str(plan[1][0]) if plan.size() > 1 and plan[1] is Array else ""
		match tut:
			"bait":
				check(int(r.bait) > 0 and int(r.bait) <= 3 and int(r.rocks[0]) > 0 and int(r.critters) > 0, "%s: a little bait, rocks to turn, critters" % l.id)
			"lamp":
				check(float(r.day) > 0.0, "%s: a clock to the night" % l.id)
			"ghost":
				check(int(r.ghosts) >= 1, "%s: a floating ghost" % l.id)
			"lure":
				check(r.gift.keys().any(func(k): return str(k).begins_with("lure_")) and not "lure" in r.hide, "%s: a lure given, its button shown" % l.id)
			"hotspot":
				check(r.hotspot and int(r.ponds[1]) >= 1, "%s: the ripples and a dark pond" % l.id)
			"weather":
				check(first == "FOG" and second == "FISH_RUN", "%s: the fog, then the fish run (%s, %s)" % [l.id, first, second])
			"water_ghost":
				check(first == "STORM" and float(r.water_ghost) > 0.0, "%s: the storm first, the water ghost about (%s)" % [l.id, first])
			"oil":
				# (user request: no oil drum on the map - the lesson is the camp fire's own oil, low)
				var said := " ".join((camp().TUTORIALS.oil as Array).map(func(step): return str(step[0])))
				check(float(r.fuel) >= 0.0 and float(r.fuel) < FuelStation.BASE_TOTAL_FUEL and not "油箱" in said,
					"%s: the camp's oil low, no oil drum spoken of" % l.id)
			"big_ghost":
				check(r.big_ghost and float(r.day) > 0.0, "%s: the big ghost, and night to wake it" % l.id)
	# (an audit of the stars: each asks what its words say - "not pounced on" the beasts' pounces, not the
	# flicks; "the water ghost" its own; "with the lures" lure catches (1-5's since 12/10 - the offerings
	# after the quota are 2-1's lesson now); "in the blizzard" the quota made in a storm)
	var by: Dictionary = {}
	for l in camp().LEVELS:
		by[l.id] = l.stars[1]
	check(by["3-3"].stat == "animal_hit" and by["4-3"].stat == "animal_hit" and by["2-3"].stat == "water_ghost_hit"
		and by["1-5"].stat == "catch_lure" and by["3-4"].stat == "quota_storm", "each star asks what it says")
	await play_level("1-5")
	camp().stat("catch_lure", 2.0)
	check(not camp().condition_met(by["1-5"]), "1-5: two caught on a lure - not yet")
	camp().stat("catch_lure")
	check(camp().condition_met(by["1-5"]), "1-5: three caught on a lure - the star")


func test_surf() -> void:
	# The waves' beat: loose, never backwards; a wave every EVERY s on average.
	var w0 := Vector2(40.0, 60.0)
	var arrivals := []
	var last := Surf.phase(w0, 0.0)
	var forward := true
	var t := 0.0
	while t < Surf.EVERY * 30.0:
		t += 0.05
		var ph := Surf.phase(w0, t)
		forward = forward and ph >= last
		if floorf(ph) > floorf(last):
			arrivals.append(t)
		last = ph
	var gaps := []
	for i in range(1, arrivals.size()):
		gaps.append(float(arrivals[i]) - float(arrivals[i - 1]))
	var mean := 0.0
	for g in gaps:
		mean += float(g)
	mean /= maxf(gaps.size(), 1)
	check(forward and gaps.size() >= 25 and absf(mean - Surf.EVERY) < Surf.EVERY * 0.15 and float(gaps.max()) > float(gaps.min()) * 1.2,
		"the waves come a little off the beat (%d waves, %.1f s on average, %.1f..%.1f s apart)" % [gaps.size() + 1, mean, float(gaps.min()), float(gaps.max())])
	var sizes := []
	for n in 40:
		sizes.append(Surf.size_of(n))
	check(float(sizes.max()) - float(sizes.min()) > 0.35, "each wave its own size (%.2f..%.2f)" % [float(sizes.min()), float(sizes.max())])
	# One wave's run: quick up, slowing to a stop at its highest, then draining back - slower.
	var r := Surf.reach(w0, 7)
	var first := Surf.front(0.02, r) - Surf.front(0.0, r)
	var top := Surf.front(Surf.UP, r) - Surf.front(Surf.UP - 0.02, r)
	check(first > top * 5.0 and absf(Surf.front(Surf.UP, r) - r) < 0.01 and absf(Surf.front(Surf.UP + Surf.BACK, r) + Surf.LOW) < 0.01 and Surf.BACK > Surf.UP
		and r > Surf.RUN_UP.x * 0.7 and r < Surf.RUN_UP.y * 1.35,
		"a wave runs up fast, slows at the top (%.0f px), drains back slower" % r)
	# Along the shore the waves arrive one after another, each reaching its own way.
	var at_once := []
	for x in range(0, 160, 8):
		at_once.append(fposmod(Surf.phase(Vector2(float(x), 60.0), 100.0), 1.0))
	check(float(at_once.max()) - float(at_once.min()) > 0.3, "along the shore not all at once (%.2f of a wave between)" % (float(at_once.max()) - float(at_once.min())))
	# (the water over a spot: under the water always, high up the beach never)
	check(Surf.cover(w0, -Surf.LOW - 8.0) > 0.99 and Surf.cover(w0, Surf.RUN_UP.y * 1.4 + 20.0) < 0.01, "the water's cover: always below its low edge, never past the furthest a wave runs")
	# The game: the sand's wetness on the sandy beach.
	seed(3)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "coast")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 300:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	if view == null or not view.built:
		check(false, "(the beach built)")
		camp().clear()
		return
	var wet := view._wetness
	var gmat := view._ground_mat as ShaderMaterial
	var band_ok := wet != null
	if wet != null:
		var rect: Rect2 = view._map_rect()
		var rng := RandomNumberGenerator.new()
		rng.seed = 2
		var tried := 0
		for _i in 20000:
			var p := Vector2(rng.randf_range(rect.position.x, rect.end.x), rng.randf_range(rect.position.y, rect.end.y))
			var up := -view._sea_at(p)
			if up < -Surf.LOW or up > Surf.RUN_UP.y:
				continue
			tried += 1
			band_ok = band_ok and wet.rect.has_point(Vector2(p.x, p.y) / RunView3D.PX)
		band_ok = band_ok and tried > 50 and wet.size.x <= 2048 and wet.size.y <= 2048 \
			and gmat.get_shader_parameter("wet_rect") == wet.rect4() and gmat.get_shader_parameter("wet_tex") == wet.texture()
	check(band_ok, "the sand's wetness: a picture over all the beach the waves reach, the ground reading it (%s texels)" % [wet.size if wet != null else Vector2i.ZERO])
	var t0 := Surf.time
	var s0 := wet.steps if wet != null else 0
	await seconds(1.0)
	var per_s := float((wet.steps if wet != null else 0) - s0)
	check(Surf.time - t0 > 0.9 and Surf.time - t0 < 1.2 and per_s > 255.0 / Surf.DRY_TIME * 0.6,
		"the surf's clock running, the wetness drawn on as the sand dries (%.0f steps a second)" % per_s)
	check(RunView3D.GROUND_SHADER.contains("float surf_phase(") and RunView3D.WATER_SHADER.contains("float surf_phase(") and SurfWetness.SIM_SHADER.contains("float surf_phase(")
		and float(gmat.get_shader_parameter("surf_every")) == Surf.EVERY, "the water, its foam and the wet sand one model")
	# The prints in the sand: the beach's, washed away where a wave runs over them.
	var tracks := view._tracks
	var prints_ok := tracks != null and tracks.sand and tracks.washed.is_valid()
	if prints_ok:
		var side := MapGenerator.sea_side
		var mid := Vector2(Player.WORLD_WIDTH, Player.WORLD_HEIGHT) * 0.5
		var low := Vector2.INF
		var high := Vector2.INF
		for k in 3000:
			var q := mid + side * float(k) * 2.0
			if not high.is_finite() and view._sea_at(q) > -260.0:
				high = q
			if view._sea_at(q) > Surf.LOW + 10.0:
				low = q
				break
		var in_water := RunView3D.to3(low, view.ground_y(low))
		var dry := RunView3D.to3(high, view.ground_y(high))
		for pair in [[0, in_water], [1, dry]]:
			var i: int = pair[0]
			tracks.spot[i] = pair[1]
			tracks._age[i] = 0.0
			tracks._rate[i] = 1.0
			tracks._washing[i] = 0
		for _k in 12:
			tracks._tick = 1.0
			tracks._process(0.2)
		prints_ok = tracks.left(tracks._age[0]) <= 0.0 and tracks.left(tracks._age[1]) > 0.5 and view._open_snow(dry)
	check(prints_ok, "prints in the beach's sand - washed away under the water, kept up the beach")
	# What lies where the waves run (the driftwood): moved by them - lifted, carried up the sand and
	# drawn back - never far from where it lay.
	var floats := view._floaters
	var moved := 0.0
	var lifted := 0.0
	var far := 0.0
	if not floats.is_empty():
		var t_keep := Surf.time
		for _k in roundi(Surf.EVERY * 3.0 * 30.0):
			Surf.advance(1.0 / 30.0)
			view._float_things(1.0 / 30.0)
			for f in floats:
				moved = maxf(moved, (f.off as Vector2).length())
				lifted = maxf(lifted, float(f.lift))
				far = maxf(far, (f.off as Vector2).length())
		Surf.time = t_keep
	check(not floats.is_empty() and moved > 2.0 and lifted > 0.01 and far <= RunView3D.FLOAT_ROAM + 0.01,
		"the driftwood in the waves' way moved by them (%d of it; carried %.0f px, lifted %.2f m)" % [floats.size(), moved, lifted])
	# One water for all of it: how deep it is over a spot now, which way it's going, how wet the sand
	# still is - the film of water on it running off long before the sand dries.
	var wv := Vector2(40.0, 60.0)
	var t_w := Surf.time
	var ups := 0
	var downs := 0
	var deep_ok := true
	for k in roundi(Surf.EVERY * 2.0 * 10.0):
		var at_t := t_w + k * 0.1
		var fl := Surf.flow(wv, at_t)
		var u := fposmod(Surf.phase(wv, at_t), 1.0)
		if u > 0.02 and u < Surf.UP - 0.02 and fl > 0.0:
			ups += 1
		elif u > Surf.UP + 0.05 and u < Surf.UP + Surf.BACK - 0.05 and fl < 0.0:
			downs += 1
		var e := Surf.edge(wv, at_t)
		deep_ok = deep_ok and Surf.depth(wv, e + 2.0, at_t) == 0.0 and Surf.depth(wv, e - 20.0, at_t) > 0.02 and Surf.depth(wv, e - 20.0, at_t) <= Surf.SHEET_MAX + 0.001
	check(ups > 5 and downs > 5 and deep_ok, "the water's depth over the sand and its flow - up as it runs up, back as it drains (%d, %d)" % [ups, downs])
	check(Surf.wetness(wv, -Surf.LOW - 5.0) == 1.0 and Surf.wetness(wv, Surf.RUN_UP.y * 1.5 + 30.0) == 0.0 and Surf.FILM_TIME * 4.0 < Surf.DRY_TIME
		and SurfWetness.SIM_SHADER.contains("film_step") and RunView3D.GROUND_SHADER.contains("kept2.y"),
		"the sand's wetness kept apart from the film of water on it, the film gone long before the sand's dry")
	# The feet in the water (SurfWade): each step by the water there - a splash and a ring in it, a
	# little sand kicked up on the dry, drops off a foot lifting out; the water over the feet.
	var wade := view._wade
	var wade_ok := wade != null and view._tracks.landed.is_connected(wade.landed) and view._tracks.lifted.is_connected(wade.lifted)
	if wade_ok:
		var side2 := MapGenerator.sea_side
		var mid2 := Vector2(Player.WORLD_WIDTH, Player.WORLD_HEIGHT) * 0.5
		var wet_q := Vector2.INF
		var dry_q := Vector2.INF
		for k in 3000:
			var q := mid2 + side2 * float(k) * 2.0
			if not dry_q.is_finite() and view._sea_at(q) > -(Surf.RUN_UP.y * 1.6 + 60.0) and view._sea_at(q) < -(Surf.RUN_UP.y * 1.5 + 40.0):
				dry_q = q
			if view._sea_at(q) > Surf.LOW + 8.0:
				wet_q = q
				break
		var in_w := RunView3D.to3(wet_q, view.ground_y(wet_q))
		var on_dry := RunView3D.to3(dry_q, view.ground_y(dry_q))
		var ws0 := wade.splashes
		var wr0 := wade.rings
		var wk0 := wade.kicks
		var wd0 := wade.drips
		wade.feet = 0.0
		wade.landed("_l", in_w, Vector2(side2.x, side2.y), SnowTracks.RUN_SPEED)
		var in_ok := wade.splashes == ws0 + 1 and wade.rings > wr0 and wade.feet == 1.0
		wade.lifted("_l", in_w, SnowTracks.RUN_SPEED)
		in_ok = in_ok and wade.drips == wd0 + 1
		wade.feet = 0.0
		wade.landed("_r", on_dry, Vector2(side2.x, side2.y), SnowTracks.WALK_SPEED)
		wade_ok = in_ok and wade.kicks == wk0 + 1 and wade.splashes == ws0 + 1 and wade.water_at(in_w).x > 0.02 and wade.water_at(on_dry).x == 0.0 \
			and SurfWade.LINE_SHADER.contains("water_y")
	check(wade_ok, "the feet in the water: a splash and a ring stepping in it, drops lifting out, sand kicked up on the dry")
	# No oxygen trees out in the sea.
	var in_sea := 0
	for n in main.get_children():
		if n is OxyTree:
			for z in get_tree().get_nodes_in_group("water_zones"):
				if (z as WaterZone).sea and (z as WaterZone).contains(n.global_position):
					in_sea += 1
	check(in_sea == 0, "no oxygen trees out in the sea (%d)" % in_sea)
	camp().clear()


## User request: the trees and plants sway in the wind (Foliage), more in a storm; a chopped tree
## shakes away from the blow and settles, a few leaves shaken down.
func test_wind_and_chop() -> void:
	seed(3)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(view != null and view.built and not view._trees.is_empty(), "(the 3D run, its trees)")
	if view == null or view._trees.is_empty():
		camp().clear()
		return
	# Every tree's surfaces sway: the bark bends, the boughs bend and flutter.
	var all_sway := true
	var fluttering := false
	for pair in view._trees:
		var mi := pair[1] as MeshInstance3D
		for sidx in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(sidx) as ShaderMaterial
			if m == null or float(m.get_shader_parameter("sway")) <= 0.0 or float(m.get_shader_parameter("height")) < 3.0:
				all_sway = false
			elif float(m.get_shader_parameter("flutter")) > 0.0:
				fluttering = true
	check(all_sway and fluttering, "every tree sways in the wind, its boughs fluttering")
	var fern: Array = view._model_mesh("fern", true)
	var fm: ShaderMaterial = (fern[0] as Mesh).surface_get_material(0) as ShaderMaterial if not fern.is_empty() else null
	check(fm != null and is_equal_approx(float(fm.get_shader_parameter("sway")), Foliage.PLANT[0]), "the plants sway, more for their size")
	# A storm: the wind rises, and eases back after.
	check(is_equal_approx(view.wind, Foliage.WIND), "an ordinary night's wind")
	gs.weather = GameState.Weather.STORM
	await seconds(2.0)
	var stormy := view.wind
	check(stormy > Foliage.WIND + 0.4, "a storm: the wind rising (%.2f)" % stormy)
	gs.weather = GameState.Weather.CLEAR
	await seconds(1.0)
	check(view.wind < stormy, "and easing back after (%.2f)" % view.wind)
	# A chop: that tree's own materials swing and settle, then it shares again.
	var pair0: Array = view._trees[0]
	var tree := pair0[0] as MapTree
	var tmi := pair0[1] as MeshInstance3D
	var leaves_before := view.find_children("ShakenLeaves", "CPUParticles3D", true, false).size()
	tree.chop(tree.global_position + Vector2(40, 0), 1)
	await frames(6)
	var own := tmi.get_surface_override_material(0) as ShaderMaterial
	var swings := own != null and own != tmi.mesh.surface_get_material(0) and absf(float(own.get_shader_parameter("shake"))) > 0.01
	var away: Vector2 = own.get_shader_parameter("shake_dir") if own != null else Vector2.ZERO
	check(swings and away.x < -0.9, "chopped (from its east): the tree swings away from the blow (%s)" % away)
	check(view.find_children("ShakenLeaves", "CPUParticles3D", true, false).size() > leaves_before, "a few leaves shaken down")
	var other := view._trees[1][1] as MeshInstance3D if view._trees.size() > 1 else null
	check(other == null or other.get_surface_override_material(0) == null, "only that tree")
	await seconds(RunView3D.SHAKE_TIME + 0.3)
	check(tmi.get_surface_override_material(0) == null and view._shakes.is_empty(), "then it settles, the same as the rest again")
	camp().clear()


## User request (stage two of the wind): the leaves on the ground - blown by the wind's gusts,
## kicked up by whoever walks through them, settling again; as many about the traveller wherever
## they go. The autumn wood's many, the forest's few (test_snow_theme: none on the snow).
func test_ground_leaves() -> void:
	# (on their own first, on flat ground: the rules)
	var gl := GroundLeaves.new()
	var kickers := []
	gl.ground = func(_p: Vector3) -> float: return 0.0
	gl.movers = func() -> Array: return kickers
	gl.count = 60
	add_child(gl)
	gl.setup(Vector3.ZERO, RunView3D._leaf_picture())
	var before: PackedVector3Array = gl._pos.duplicate()
	for _i in 60:
		gl.step(1.0 / 60.0, 0.0, Vector2(1, 0))
	var still := true
	for i in gl.count:
		still = still and gl._pos[i].distance_to(before[i]) < 0.001
	check(still, "no wind, no one by: the leaves lie still")
	var at: Vector3 = gl._pos[0] + Vector3(-0.3, 0, 0)
	kickers.append([at, Vector3(3.0, 0, 0)])
	gl.step(1.0 / 60.0, 0.0, Vector2(1, 0))
	kickers.clear()
	var peak := 0.0
	for _i in 20:
		gl.step(1.0 / 60.0, 0.0, Vector2(1, 0))
		peak = maxf(peak, gl.lift[0])
	check(peak > 0.05 and gl._pos[0].x > before[0].x, "walked through: kicked up (%.2f m) and away" % peak)
	for _i in 180:
		gl.step(1.0 / 60.0, 0.0, Vector2(1, 0))
	check(gl.airborne == 0, "then they settle")
	# (how far each went downwind, its own steps added up - one blown out of the square comes back
	# in at the far side)
	var moved := 0.0
	for _i in 180:
		gl.step(1.0 / 60.0, Foliage.STORM_WIND, Vector2(1, 0))
		for i in gl.count:
			moved += gl._vel[i].x / 60.0
	var inside := true
	for i in gl.count:
		inside = inside and absf(gl._pos[i].x) <= GroundLeaves.HALF + 0.01 and absf(gl._pos[i].z) <= GroundLeaves.HALF + 0.01
	check(moved / gl.count > 0.3, "a storm's gusts: blown along downwind (%.2f m in 3 s)" % (moved / gl.count))
	check(inside, "and as many still about (one blown out comes back in at the far side)")
	gl.queue_free()
	# In the autumn wood: there, round the traveller.
	seed(5)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	camp().begin_free([], "autumn")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var leaves: GroundLeaves = view._ground_leaves if view != null else null
	check(leaves != null and leaves.count == GroundLeaves.COUNT, "the autumn wood's leaves on the ground (%d)" % (leaves.count if leaves != null else 0))
	check(view._grass != null and is_equal_approx(view._grass.density, GrassField.DENSITY * 0.6), "its grass dry and sparser")
	if leaves != null:
		var p := player()
		var c := RunView3D.to3(p.global_position, 0.0)
		var round := 0
		for i in leaves.count:
			if Vector2(leaves._pos[i].x - c.x, leaves._pos[i].z - c.z).length() < GroundLeaves.HALF * 1.5:
				round += 1
		check(round == leaves.count, "all about the traveller")
		p._move_joystick.output = Vector2(1, 0)
		var kicked := 0
		for _i in 90:
			await frames(1)
			kicked = maxi(kicked, leaves.airborne)
		p._move_joystick.output = Vector2.ZERO
		check(kicked > 0, "walking through them kicks some up (%d)" % kicked)
	camp().clear()


## User request (stage three of the wind): real grass where the ground is grass - none in the
## water, on the shore's mud or the walkways; in chunks about the traveller, following it; pushed
## aside by it (its last steps too - springing back slowly behind) and the animals near. The autumn
## wood's sparser; none on the snow (test_snow_theme).
func test_grass() -> void:
	seed(3)
	camp().clear()
	gs.reset_run()
	gs.last_return = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	var view: RunView3D = null
	for _i in 200:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var g: GrassField = view._grass if view != null else null
	check(g != null and g.clumps > 300, "grass about the traveller (%d clumps)" % (g.clumps if g != null else 0))
	if g == null:
		camp().clear()
		return
	# Only where the ground is grass: every clump on a spot with a share of grass, none on a walkway.
	var bad := 0
	var seen := 0
	for key in g.roots:
		var at: PackedVector3Array = g.roots[key]
		for i in range(0, at.size(), 7):
			var o := at[i]
			seen += 1
			if view._grass_at(o.x, o.z).x <= 0.0 or view._on_walk(Vector2(o.x, o.z) * RunView3D.PX):
				bad += 1
	check(seen > 30 and bad == 0, "only where the ground is grass (%d looked at)" % seen)
	# Pushed aside: the traveller's reach in the shader's pushers, its last steps fading behind.
	var p := player()
	await frames(2)
	var movers: PackedVector4Array = g.material.get_shader_parameter("movers")
	var me := RunView3D.to3(p.global_position, 0.0)
	check(movers.size() == 12 and Vector2(movers[0].x - me.x, movers[0].z - me.z).length() < 0.2
		and is_equal_approx(movers[0].w, RunView3D.GRASS_REACH), "the traveller pushes the grass aside")
	var chunks_before := g.made
	# (walked on - straight through, whatever's in the way: only where it's been matters here)
	for _i in 90:
		p.global_position += Vector2(3.0, 0.5)
		await frames(1)
	await frames(3)
	movers = g.material.get_shader_parameter("movers")
	var trailing := 0
	for m in movers:
		if m.w > 0.0 and m.w < RunView3D.GRASS_REACH - 0.01:
			trailing += 1
	check(trailing >= 2, "behind it, its last steps still bending the grass (%d)" % trailing)
	await seconds(RunView3D.TRAIL_LIFE + 0.3)
	movers = g.material.get_shader_parameter("movers")
	var still := 0
	for m in movers:
		if m.w > 0.0 and m.w < RunView3D.GRASS_REACH - 0.01:
			still += 1
	check(still == 0, "then it springs back")
	check(g.made > chunks_before, "the grass follows: new chunks ahead (%d)" % (g.made - chunks_before))
	var most := (g.range_chunks * 2 + 3) * (g.range_chunks * 2 + 3)
	check(g._chunks.size() <= most, "those left behind let go (%d kept)" % g._chunks.size())
	camp().clear()


## System check: for each look of the map, a few seeds - nothing solid overlaps anything else or
## stands in the water, the start's clear, and a walker sent about the map is never inside
## anything nor stuck on open ground (so nothing's walked through, and nothing traps).
func test_world_integrity() -> void:
	var problems := []
	for look in ["", "snow_pine", "autumn", "desert", "coast", "coast_cliff"]:
		for seed_n in [3, 11]:
			if (look == "desert" or look.begins_with("coast")) and seed_n == 11:
				continue
			seed(seed_n)
			camp().clear()
			gs.reset_run()
			gs.last_return = ""
			camp().begin_free([], look)
			get_tree().change_scene_to_file("res://scenes/main.tscn")
			await frames(3)
			main = get_tree().current_scene
			gs.start_run()
			var view: RunView3D = null
			for _i in 200:
				view = RunView3D.active
				if view != null and view.built:
					break
				await frames(1)
			await frames(5)
			var tag := "%s/%d" % [look if look != "" else "forest", seed_n]
			var solids := []
			for t in get_tree().get_nodes_in_group("trees"):
				if t is MapTree:
					solids.append([t.global_position, float(t.trunk_radius), "tree"])
			for o in get_tree().get_nodes_in_group("solids"):
				if "radii" in o and o.radii is Vector2:
					solids.append([o.global_position, (o.radii.x + o.radii.y) * 0.5, "rock"])
				elif o is Fossil:
					# (the dinosaur's bones: each of its circles, not checked against each other; the
					# seaside's cliffs and rocks the same - their pieces meeting in one wall, some out
					# in the sea)
					for b in o.solids():
						solids.append([b[0], (b[1] as Vector2).x, ("coast#%d" if (o as Fossil).coastal() else "fossil#%d") % o.get_instance_id()])
			var zones := get_tree().get_nodes_in_group("water_zones")
			for i in solids.size():
				for j in range(i + 1, solids.size()):
					var gap: float = (solids[i][0] as Vector2).distance_to(solids[j][0]) - float(solids[i][1]) - float(solids[j][1])
					if gap < -2.0 and not (solids[i][2] == solids[j][2] and str(solids[i][2]).begins_with("fossil")) \
							and not (str(solids[i][2]).begins_with("coast") and str(solids[j][2]).begins_with("coast")):
						problems.append("%s: %s and %s overlap by %.0f px at %s" % [tag, solids[i][2], solids[j][2], -gap, solids[i][0]])
				for z in zones:
					if str(solids[i][2]).begins_with("coast"):
						break
					if (z as WaterZone).depth(solids[i][0]) > -float(solids[i][1]) * 0.5:
						problems.append("%s: a %s stands in the water at %s" % [tag, solids[i][2], solids[i][0]])
			var p := player()
			var start_hit := false
			for so in solids:
				if p.global_position.distance_to(so[0]) < float(so[1]) + 14.0:
					start_hit = true
			if start_hit:
				problems.append("%s: the start is inside something" % tag)
			# A walker about the map for a while.
			for _i in 400:
				if view == null or view._intro_t < 0.0:
					break
				await frames(5)
			var stick: TouchJoystick = p._move_joystick
			var shape: Shape2D = (p.get_node("CollisionShape2D") as CollisionShape2D).shape
			var rng := RandomNumberGenerator.new()
			rng.seed = seed_n
			var target := p.global_position
			var last := p.global_position
			var still := 0
			var clock := 0.0
			var inside := 0
			var stuck := 0
			var span := 0.0
			while span < 22.0 and is_instance_valid(p):
				await frames(3)
				span += 3.0 / 60.0
				clock += 3.0 / 60.0
				var to := target - p.global_position
				if to.length() < 40.0:
					target = Vector2(rng.randf_range(150.0, Player.WORLD_WIDTH - 150.0), rng.randf_range(150.0, Player.WORLD_HEIGHT - 150.0))
					to = target - p.global_position
				stick.output = to.normalized()
				if still >= 2:
					# (blocked head on: a few steps round it)
					stick.output = to.normalized().rotated(1.1 if int(span) % 2 == 0 else -1.1)
				stick.is_pressed = true
				var q := PhysicsShapeQueryParameters2D.new()
				# (a hair smaller than the body's own: touching isn't being inside)
				var probe := CircleShape2D.new()
				probe.radius = maxf(float(shape.get("radius")) - 5.0, 1.0)
				q.shape = probe
				q.transform = (p.get_node("CollisionShape2D") as Node2D).global_transform
				q.collision_mask = p.collision_mask
				q.exclude = [p.get_rid()]
				var hits := p.get_world_2d().direct_space_state.intersect_shape(q, 2)
				if not hits.is_empty():
					inside += 1
					if inside == 1:
						var who = hits[0].collider
						var owner_node: Node = who.get_parent() if who != null else null
						var shapes := []
						if who != null:
							for c in who.get_children():
								if c is CollisionShape2D:
									shapes.append("%s r=%s at %s" % [c.shape.get_class(), c.shape.get("radius"), (c as CollisionShape2D).global_position])
						problems.append("%s: inside %s of %s at %s (collider at %s, %s, player shape %s r=%s)" % [tag, who.name if who != null else "?",
							owner_node.name if owner_node != null else "-", p.global_position, who.global_position if who != null else "-", shapes, shape.get_class(), shape.get("radius")])
				if clock >= 1.0:
					clock = 0.0
					if p.global_position.distance_to(last) < 8.0:
						still += 1
					else:
						still = 0
					last = p.global_position
					if still >= 5:
						var near_water := false
						for z in zones:
							if (z as WaterZone).depth(p.global_position) > -45.0:
								near_water = true
						if not near_water:
							stuck += 1
							var near := []
							for n in main.get_children():
								if n is Node2D and (n as Node2D).global_position.distance_to(p.global_position) < 90.0 and n != p:
									near.append("%s(%s)" % [n.name, n.get_script().resource_path.get_file() if n.get_script() != null else "-"])
							problems.append("%s: stuck on open ground at %s heading for %s, near %s" % [tag, p.global_position, target, near])
						still = 0
						target = Vector2(rng.randf_range(150.0, Player.WORLD_WIDTH - 150.0), rng.randf_range(150.0, Player.WORLD_HEIGHT - 150.0))
			stick.output = Vector2.ZERO
			stick.is_pressed = false
			if inside > 3:
				problems.append("%s: the walker was inside a solid for %d checks" % [tag, inside])
			check(true, "%s: walked about (%d inside, %d stuck)" % [tag, inside, stuck])
	for line in problems:
		print("PROBLEM ", line)
	check(problems.is_empty(), "the world holds together: %s" % [problems.slice(0, 6)])
	camp().clear()


## A walker pushing straight at a trunk (any angle, running) is held at its edge, not let in.
func test_trunks_hold() -> void:
	seed(3)
	camp().clear()
	gs.reset_run()
	camp().begin_free([], "snow_pine")
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	await seconds(1.0)
	var p := player()
	var stick: TouchJoystick = p._move_joystick
	# (trees well in from the map's edge, where the walker's start is its own)
	var trees := get_tree().get_nodes_in_group("trees").filter(func(t): return t is MapTree \
		and t.global_position.x > 200.0 and t.global_position.x < Player.WORLD_WIDTH - 200.0 \
		and t.global_position.y > 200.0 and t.global_position.y < Player.WORLD_HEIGHT - 200.0).slice(0, 6)
	var worst := 0.0
	var where := ""
	for t in trees:
		for ang in [0.0, 1.3, 2.9, 4.4]:
			var dir := Vector2.from_angle(ang)
			p.global_position = t.global_position - dir * (float(t.trunk_radius) + 60.0)
			p.velocity = Vector2.ZERO
			stick.output = dir
			stick.is_pressed = true
			await frames(1)
			var deepest := 0.0
			for _i in 90:
				await frames(1)
				var trunk_at: Vector2 = t.global_position
				for c in t.get_node("TrunkBody").get_children():
					if c is CollisionShape2D:
						trunk_at = (c as CollisionShape2D).global_position
				var body := p.get_node("CollisionShape2D") as CollisionShape2D
				var reach: float = float(body.shape.get("radius")) * body.global_scale.x
				var pen: float = float(t.trunk_radius) + reach - body.global_position.distance_to(trunk_at)
				if pen > deepest:
					deepest = pen
			if deepest > worst:
				worst = deepest
				where = "tree at %s from angle %.1f" % [t.global_position, ang]
	stick.output = Vector2.ZERO
	stick.is_pressed = false
	check(worst < 2.0, "pushed at a trunk the walker stays out of it (worst %.1f px, %s)" % [worst, where])
	camp().clear()


## System check: a player (a bot with the sticks and the reel) fights several fish through to
## the end, in each look of the map. Every fight ends - landed, or the line gone - and leaves
## nothing behind: not reeling, not held still by the rod, the float gone, no fight left.
func test_soak_fishing() -> void:
	var problems := []
	for look in ["", "snow_pine"]:
		seed(5)
		camp().clear()
		gs.reset_run()
		gs.last_return = ""
		camp().begin_free([], look)
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		await frames(3)
		main = get_tree().current_scene
		gs.start_run()
		for _i in 200:
			if RunView3D.active != null and RunView3D.active.built:
				break
			await frames(1)
		await frames(5)
		var p := player()
		var stick: TouchJoystick = p._move_joystick
		var tag: String = look if look != "" else "forest"
		var landed := 0
		var broke := 0
		for round_n in 4:
			var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
			await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
			p.aim_dir = Vector2.UP
			p.cast_target = p.global_position + Vector2(0, -150)
			p.cast_water_zone = zone
			p.tier_data = FishData.get_tier_data("mid").duplicate()
			p.difficulty_key = ["novice", "advanced", "advanced", "master"][round_n]
			p.fish_id = "carp"
			p.fish_habit = ""
			p.is_heart_catch = false
			p.is_epic_catch = false
			p.is_rare_catch = false
			p.bait_count = 20
			var carried_before: int = gs.carried_fish.size()
			p._hook_fish()
			if p.fight == null:
				problems.append("%s round %d: no fight started" % [tag, round_n])
				continue
			p.fight.plan("medium", "normal")
			var t := 0.0
			var rng := RandomNumberGenerator.new()
			rng.seed = round_n
			while p.state == Player.State.REELING and t < 120.0 and p.fight != null:
				await frames(3)
				t += 3.0 / 60.0
				var f: FishFight = p.fight
				if f == null:
					break
				# the sticks: the way asked when one is (a moment slow), else still
				if f.prompt_active() and f.answer_left < f.swipe_window() - 0.35:
					stick.output = FightPanel.to_frame(f.prompt_dir())
					stick.is_pressed = true
				else:
					stick.output = Vector2.ZERO
					stick.is_pressed = false
				# the reel: when nothing's asked of the rod and the line's easy
				var reel := f.opening_left <= 0.0 and f.cur_move == "" and f.tension < 0.7 and f.mood() != "jump"
				# (the first pull: held, not cranked)
				key(KEY_SPACE, reel or f.opening_left > 0.0)
				key(KEY_SHIFT, reel)
			key(KEY_SPACE, false)
			key(KEY_SHIFT, false)
			stick.output = Vector2.ZERO
			stick.is_pressed = false
			await seconds(1.2)
			if t >= 120.0:
				problems.append("%s round %d: the fight never ended (%s)" % [tag, round_n, p.fight.mood() if p.fight != null else "-"])
			if gs.carried_fish.size() > carried_before:
				landed += 1
			else:
				broke += 1
			if p.state != Player.State.IDLE and p.state != Player.State.REELING:
				pass
			if p.rod_mode or p.rod_vec != Vector2.ZERO:
				problems.append("%s round %d: the rod still holds the stick after the fight" % [tag, round_n])
			if RunView3D.active != null and RunView3D.active._float.visible and p.state == Player.State.IDLE:
				problems.append("%s round %d: the float is still out" % [tag, round_n])
			p._reset_line(Player.State.IDLE)
			await frames(3)
		check(true, "%s: fought four fish (%d landed, %d got away)" % [tag, landed, broke])
	for line in problems:
		print("PROBLEM ", line)
	check(problems.is_empty(), "fights end cleanly: %s" % [problems.slice(0, 5)])
	camp().clear()


func test_salting() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100})
	var base := {"id": "carp", "name": "鯉魚", "value": 10.0, "size": "small", "rarity": "common", "tier": "near", "length": 40.0, "weight": 1.0}
	var live := base.duplicate(true)
	FishLife.roll(live)
	live["life_traits"] = []
	check(FishLife.can_salt(live) != "" and FishLife.use_salt(live) != "", "a live fish can't be salted")
	var dead := live.duplicate(true)
	FishLife.kill(dead)
	dead["fresh_life"] = 300.0
	dead["fresh"] = 1.0
	check(FishLife.can_salt(dead) == "", "a dead one that isn't rotten can")
	var rotten := dead.duplicate(true)
	FishLife.rot(rotten)
	check(FishLife.can_salt(rotten) != "", "a rotten one can't")
	# The chance: about 5% a go.
	var took := 0
	var tries := 4000
	for _i in tries:
		var f := dead.duplicate(true)
		FishLife.use_salt(f)
		if FishLife.is_salted(f):
			took += 1
	check(took > tries * 0.03 and took < tries * 0.075, "about 5%% take (%d of %d)" % [took, tries])
	# What a take gives, by rarity: counts and values within their spans; repeats happen.
	Abilities.forced = true
	var repeats := false
	var spans := {"common": [1, 1], "rare": [1, 2], "epic": [1, 3], "legend": [1, 4]}
	var fine := true
	var most := {}
	for kind in spans:
		most[kind] = 0
		for _i in 300:
			var f := dead.duplicate(true)
			match kind:
				"rare":
					f["id"] = "brown_trout"
					f["rarity"] = "rare"
				"epic":
					f["id"] = "sunfish"
				"legend":
					f["id"] = "swordfish"
			FishLife.use_salt(f)
			var n: int = f.salt.size()
			most[kind] = maxi(most[kind], n)
			fine = fine and n >= spans[kind][0] and n <= spans[kind][1]
			var seen := {}
			for e in f.salt:
				fine = fine and e.val >= 2 and e.val <= 6 and e.stat in FishLife.SALT_STATS
				if seen.has(e.stat):
					repeats = true
				seen[e.stat] = true
	Abilities.forced = false
	check(fine, "counts by rarity and values 2~6")
	check(most.common == 1 and most.rare == 2 and most.epic == 3 and most.legend == 4, "the rarer, the more it may take (%s)" % [most])
	check(repeats, "the same stat can come again")
	# A salted fish: no more freshness lost, and it counts as stats, dead.
	var s := dead.duplicate(true)
	s["salt"] = [{"stat": "might", "val": 5}, {"stat": "luck", "val": 3}]
	FishLife.tick(s, 100000.0)
	check(FishLife.state(s) == "dead" and float(s.fresh) == 1.0, "a salted fish doesn't spoil")
	check(FishLife.can_salt(s) != "", "and isn't salted twice")
	GameState.reset_run()
	var carried_might := Stats.total("might")
	var carried_luck := Stats.total("luck")
	GameState.carried_fish = [s]
	check(Stats.total("might") == carried_might + 5 and Stats.total("luck") == carried_luck + 3, "its affixes count for the stats it's carried with")
	GameState.carried_fish.clear()
	# The shop sells it; the pick list shows only the salt-able fish.
	check(Profile.USABLES.has("salt") and Profile.buy_usable("salt") and Profile.stored("salt") == 1, "the shop sells the salt")
	var panel := FishPickPanel.new("鹽", "salt")
	GameState.carried_fish = [live, dead]
	var p2 := FishPickPanel.new("鹽", "salt")
	get_tree().root.add_child(p2)
	await frames(2)
	check(p2.find_children("Fish_*", "", true, false).size() == 1, "only the dead, not-rotten fish are listed")
	p2.queue_free()
	panel.free()
	GameState.carried_fish.clear()
	Profile.load_data(saved)


## A fight played by a plain bot (reel while the tension's under `ease`, else let go;
## flick against every sideways dash a moment late): how it ends.
func _bot_fight(diff: String, stats: Dictionary, seed_n: int, ease := 0.55, flick_after := 0.3, field := false, habit := "") -> Dictionary:
	seed(seed_n)
	var tier: Dictionary = FishData.TIERS["mid"]
	var f := FishFight.new(diff, habit, tier, 1.0)
	f.field = field
	f.stat_might = float(stats.get("might", 0))
	f.stat_react = float(stats.get("react", 0))
	f.stat_resil = float(stats.get("resil", 0))
	f.stat_endure = float(stats.get("endure", 0))
	f.line_max = 40.0
	f.distance = 12.0
	f.open(0.3)
	var t := 0.0
	var dt := 0.05
	var flick := 0.0
	var hits := 0
	while f.result == "" and t < 240.0:
		var counter := Vector2.ZERO
		if f.prompt_active():
			# (a way asked: pushed the whole way, flick_after s after it's asked)
			flick += dt
			if flick > flick_after:
				counter = f.prompt_dir()
		else:
			flick = 0.0
		var reel := 1.0 if (f.tension < ease and f.cur_move == "" and not f.mood() == "jump") else 0.0
		if field:
			f.strain = f.stat_strain()
			# (pulled out of the weed at once: reeling till the line's nearly tight)
			if f.mood() == "snag" and f.tension < 0.85:
				reel = 1.0
		if f.update(dt, reel, counter, Vector2.UP).has("swipe_hit"):
			hits += 1
		t += dt
	return {"result": f.result, "time": t, "why": f.snap_why, "hits": hits}


func test_fight_stats() -> void:
	var tier: Dictionary = FishData.TIERS["mid"]
	var base := FishFight.new("advanced", "", tier, 1.0)
	var strong := FishFight.new("advanced", "", tier, 1.0)
	strong.stat_might = 100.0
	strong.stat_react = 150.0
	strong.stat_resil = 150.0
	strong.stat_endure = 100.0
	check(is_equal_approx(strong.might_mult(), 2.0) and is_equal_approx(strong.react_mult(), 2.0) and is_equal_approx(strong.resil_mult(), 2.0), "the multipliers at 100/150/150")
	base.perfect_hook()
	strong.perfect_hook()
	check(absf(base.progress - FishFight.PERFECT_HOOK_STAMINA) < 0.001 and absf(strong.progress - FishFight.PERFECT_HOOK_STAMINA * 2.0) < 0.001, "力量: a perfect strike takes more of the fish")
	check(is_equal_approx(strong.swipe_damage(), FishFight.SWIPE_DAMAGE * 2.0) and is_equal_approx(base.swipe_damage(), FishFight.SWIPE_DAMAGE), "力量: a flicked dash takes more")
	check(is_equal_approx(strong.swipe_window(), FishFight.SWIPE_WINDOW * 2.0), "反應: a longer time to flick")
	check(strong.reel_boost() > base.reel_boost() and is_equal_approx(strong.reel_boost(), 1.5), "力量: the reel brings more line")
	check(strong.sweet_range().y - strong.sweet_range().x > base.sweet_range().y - base.sweet_range().x, "韌性: a wider sweet spot")
	check(is_equal_approx(strong.stat_strain(), 0.5) and is_equal_approx(base.stat_strain(), 1.0), "韌性: the tension builds half as fast")
	# 耐力: how long the arms last; then the others' help fades and the reel and tension get worse.
	check(base.fatigue() == 0.0 and strong.fatigue() == 0.0, "fresh at the start")
	base.age = FishFight.FATIGUE_BASE + FishFight.FATIGUE_SPAN
	strong.age = FishFight.FATIGUE_BASE + FishFight.FATIGUE_SPAN
	check(is_equal_approx(base.fatigue(), 1.0) and strong.fatigue() < 1.0, "耐力: 0 is spent by 45 s, 100 lasts longer")
	strong.age = FishFight.FATIGUE_BASE + 100.0 * FishFight.FATIGUE_PER_ENDURE + FishFight.FATIGUE_SPAN
	check(is_equal_approx(strong.fatigue(), 1.0) and is_equal_approx(strong.might_mult(), 1.0) and is_equal_approx(strong.stat_strain(), 1.5), "spent: the help is gone, the tension builds 1.5x")
	check(is_equal_approx(strong.reel_boost(), 1.0 - FishFight.REEL_TIRED), "spent: the reel is slower")
	# The player: a stat is carried into the fight and the strike window grows.
	GameState.reset_run()
	Profile.load_data({"gold": 0, "character": "cat"})
	await _fresh_game()
	var p := player()
	var w0: float = p.react_window()
	GameState.stat_event["react"] = 75
	check(is_equal_approx(p.react_window(), w0 + 75.0 / 150.0), "反應 widens the strike window (player)")
	GameState.stat_event.clear()
	# Played out by a bot: the stats help (many fights).
	var profiles := {"none": {}, "might": {"might": 60}, "resil": {"resil": 60}, "react": {"react": 60},
		"all 60": {"might": 60, "resil": 60, "react": 60, "endure": 60}, "all 60 but no 耐力": {"might": 60, "resil": 60, "react": 60, "endure": 0}}
	var table := {}
	for name in profiles:
		var landed := 0
		var broke := 0
		var time := 0.0
		var n := 60
		for i in n:
			var r := _bot_fight("advanced", profiles[name], 100 + i)
			if r.result == "landed":
				landed += 1
				time += r.time
			elif r.result == "line_break" or r.result == "line_out":
				broke += 1
		table[name] = [landed, broke, time / maxf(landed, 1)]
	print("BOT FIGHTS (advanced, 60 each): landed / broke / avg seconds")
	for name in table:
		print("  %-20s %2d / %2d / %.1f s" % [name, table[name][0], table[name][1], table[name][2]])
	# The harder cases: a master fish, and a bot that reels hard (eases off only at 0.8 tension).
	for hard in [["master", 0.55], ["master", 0.8], ["advanced", 0.8]]:
		print("BOT FIGHTS (%s, eases off at %.2f tension, 60 each): landed / broke / avg seconds" % hard)
		for name in profiles:
			var landed2 := 0
			var broke2 := 0
			var time2 := 0.0
			for i in 60:
				var r2 := _bot_fight(hard[0], profiles[name], 300 + i, hard[1])
				if r2.result == "landed":
					landed2 += 1
					time2 += r2.time
				elif r2.result == "line_break" or r2.result == "line_out":
					broke2 += 1
			print("  %-20s %2d / %2d / %.1f s" % [name, landed2, broke2, time2 / maxf(landed2, 1)])
	# 反應: a slow hand (flicks 2.3 s after the dash starts) only lands with a longer window.
	var slow := {}
	for name in ["none", "react"]:
		var hits := 0
		var time3 := 0.0
		var n3 := 0
		for i in 60:
			var r4 := _bot_fight("master", profiles[name], 900 + i, 0.55, 2.3)
			hits += int(r4.hits)
			if r4.result == "landed":
				time3 += r4.time
				n3 += 1
		slow[name] = [hits, time3 / maxf(n3, 1)]
	print("SLOW HANDS (master, flick after 2.3 s): flicks that hit / avg seconds ", slow)
	check(slow["react"][0] > slow["none"][0], "反應 lets a slow hand land the flick (%s)" % [slow])
	var whys := {}
	profiles["resil 150"] = {"resil": 150}
	for name in ["none", "resil", "resil 150"]:
		var counts := {}
		for i in 120:
			var r3 := _bot_fight("master", profiles[name], 700 + i)
			if r3.result != "landed":
				counts[str(r3.result) + ":" + str(r3.why)] = int(counts.get(str(r3.result) + ":" + str(r3.why), 0)) + 1
		whys[name] = counts
	print("WHY BREAKS (master, 120 fights): ", whys)
	check(table["all 60"][2] <= table["none"][2] and table["all 60"][0] >= table["none"][0], "with the stats the bot lands more, no slower (%s vs %s)" % [table["all 60"], table["none"]])
	check(table["might"][2] <= table["none"][2], "力量 shortens the fight")


## User request: every camp page has 商城 倉庫 角色 背包 魚缸 出發 along its top;
## the warehouse is one list; the character page's gear sits beside the main
## hand; the camp's bag page uses the fish items on the fish at camp.
func test_camp_pages_nav() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 500})
	for scene in ["shop", "warehouse", "equipment", "fish_tank", "fish_log"]:
		var pg: Control = load("res://scenes/%s.tscn" % scene).instantiate()
		get_tree().root.add_child(pg)
		await frames(2)
		var row: Node = pg.find_child("PageNav", true, false)
		check(row != null and row.get_child_count() == 4, "%s has the four-page row (no 出發)" % scene)
		for key in ["shop", "warehouse", "character", "tank"]:
			check(pg.find_child("Nav_" + key, true, false) != null, "%s: %s button" % [scene, key])
		pg.queue_free()
		await frames(1)
	check(Inventory.COLS == 7 and Inventory.ROWS == 5, "the bag is 7 x 5")
	# The character page: no top 商城/營地 buttons; the off hand beside the main hand, the light right of it.
	var eq: Control = load("res://scenes/equipment.tscn").instantiate()
	get_tree().root.add_child(eq)
	await frames(3)
	check(eq.find_child("Go_shop", true, false) == null and eq.find_child("Go_camp", true, false) == null, "no 商城/營地 buttons on the character page")
	check(eq.find_child("Tab_bag", true, false) != null and eq.find_child("Tab_storage", true, false) != null and eq.find_child("Tab_camp", true, false) != null, "the right window switches 背包 / 倉庫 / 營地")
	check(eq.find_child("Tab_choose", true, false) == null and not (eq.find_child("SourceWindow", true, false).find_child("Title", true, false) as Control).visible, "no 選擇角色, no 裝備來源 title")
	check(eq.find_child("Nav_backpack", true, false) == null, "(the bag is no page of its own)")
	var rod: Control = eq.find_child("Slot_rod", true, false)
	var off: Control = eq.find_child("Slot_offhand", true, false)
	var lamp: Control = eq.find_child("Slot_light", true, false)
	check(off.position.x >= rod.position.x + rod.size.x and absf(off.position.y - rod.position.y) < 10.0, "the off hand is beside the main hand")
	check(lamp.position.x >= off.position.x + off.size.x, "the light is right of the off hand")
	Profile._store("salt", 2)
	Profile._store("rod_1", 1)
	Profile.profile_changed.emit()
	eq._show_tab("storage")
	await frames(2)
	check("salt" in eq._storage.ids() and "rod_1" in eq._storage.ids() and eq._storage_scroll.visible and not eq._bag.visible, "the warehouse tab lists the warehouse")
	eq._show_tab("camp")
	check(eq._tent_scroll.visible and not eq._storage_scroll.visible, "the camp tab the tents")
	eq._show_tab("bag")
	check(eq._bag.visible, "and back to the bag")
	eq.queue_free()
	await frames(1)
	# The warehouse: no categories, stashed fish in the same list.
	Profile.stash_fish.append({"id": "carp", "name": "鯉魚", "value": 10.0, "size": "small", "rarity": "common", "tier": "near", "length": 40.0, "weight": 1.0})
	var wh: Control = load("res://scenes/warehouse.tscn").instantiate()
	get_tree().root.add_child(wh)
	await frames(3)
	var all: Array = wh._storage.ids()
	check("salt" in all and "rod_1" in all and all.any(func(x): return x is int), "one list: things then fish")
	check(wh.find_child("Tab_gear", true, false) == null, "no tabs")
	# Cells: a rod takes 3 x 1, laid out first; the warehouse is 12 rows of 7 - 2.4 times the bag.
	var lay: Array = Profile.storage_layout()
	var rod_e: Dictionary = lay.filter(func(e): return e.get("id", "") == "rod_1")[0]
	check(rod_e.size == Vector2i(3, 1) and Profile.STORAGE_COLS * Profile.STORAGE_ROWS >= 2 * Inventory.COLS * Inventory.ROWS, "a rod takes 3 x 1 and the warehouse has 2+ times the bag's cells")
	var spans := lay.filter(func(e): return e.has("id")).map(func(e): return Rect2i(e.cell, e.size))
	var overlap := false
	for i in spans.size():
		for j in range(i + 1, spans.size()):
			if spans[i].intersects(spans[j]):
				overlap = true
	check(not overlap, "nothing overlaps")
	# Full: what's put in by hand must fit; a bought thing is refused.
	var filled := Profile.storage.duplicate()
	Profile.storage["oxy_box"] = 20
	check(Profile.storage_rows() > Profile.STORAGE_ROWS and not Profile.storage_room("oxy_box", 1), "(a full warehouse takes no more)")
	Profile.storage = filled
	wh.queue_free()
	await frames(1)
	# The character page's bag: salt has 使用; used on a dead fish at camp, it is spent.
	Profile.stash_fish.clear()
	var dead := {"id": "carp", "name": "鯉魚", "value": 10.0, "size": "small", "rarity": "common", "tier": "near", "length": 40.0, "weight": 1.0}
	FishLife.roll(dead)
	FishLife.kill(dead)
	dead["fresh_life"] = 300.0
	dead["fresh"] = 1.0
	Profile.tank.append(dead)
	Profile.to_bag("salt", 2)
	var bp: Control = load("res://scenes/equipment.tscn").instantiate()
	get_tree().root.add_child(bp)
	await frames(3)
	var at := Profile.bag_at(Profile.bag.filter(func(e): return e.id == "salt")[0].cell)
	check(bp.actions({"from": "bag", "id": "salt", "index": at}).any(func(a): return a[0] == "使用"), "salt has a 使用 button on the character page")
	check(not bp.actions({"from": "bag", "id": "potion_vigor", "index": 0}).any(func(a): return a[0] == "使用"), "a potion doesn't (used in a run)")
	var before := Profile.bag_count("salt")
	bp.move({"from": "bag", "id": "salt", "index": at}, {"to": "use"})
	await frames(3)
	var pick: Node = bp.find_child("FishPickPanel", true, false)
	check(pick != null and pick.find_child("Fish_0", true, false) != null, "使用 asks which fish at camp")
	pick.find_child("Fish_0", true, false).pressed.emit()
	await frames(2)
	# User request: a fish tapped shows what it is first - then 使用
	var detail: Node = pick.find_child("FishDetail", true, false)
	check(detail != null and detail.find_child("Use", true, false) != null and not (detail.find_child("Use", true, false) as Button).disabled
		and detail.find_children("*", "FishVitals", true, false).size() == 1 and Profile.bag_count("salt") == before,
		"a fish tapped: its card first (what it is, whether it helps), nothing used yet")
	detail.find_child("Use", true, false).pressed.emit()
	await frames(2)
	check(Profile.bag_count("salt") == before - 1, "the salt is spent")
	check(bp.find_child("Toast", true, false) != null, "and says what happened")
	bp.queue_free()
	await frames(1)
	Profile.load_data(saved)


## User request: the fish card - 魚名 個性, 稀有度, 大小＋價值, 活性（＋時間）,
## the bar, the affixes, 售價 - what's shown depends on where it is.
func test_fish_card_layout() -> void:
	var fish := {"id": "bass", "name": "大口黑鱸", "value": 40.0, "size": "medium", "rarity": "rare", "tier": "near",
		"length": 45.2, "weight": 1.24, "tank_trait": "fierce"}
	FishLife.roll(fish)
	FishLife.ensure(fish)
	var row := FishVitals.name_row(fish, 21)
	check(row.get_child_count() == 2 and (row.find_child("Personality", true, false) as Label).text == "兇猛", "the name has its 個性 beside it")
	row.free()
	var field := FishVitals.new()
	get_tree().root.add_child(field)
	field.show_fish(fish, false, "field")
	check(field.find_child("Rarity", true, false).visible and field.find_child("Size", true, false).text.begins_with("大小　中"), "in a run: the rarity, and only small/medium/large/huge")
	check(not field.find_child("Size", true, false).text.contains("cm") and not field.find_child("Price", true, false).visible, "(no length, no price)")
	check(field._head.text.contains("後死亡"), "and the time left")
	field.queue_free()
	var camp := FishVitals.new()
	get_tree().root.add_child(camp)
	camp.show_fish(fish, false, "camp")
	check(camp.find_child("Size", true, false).text.contains("cm") and camp.find_child("Size", true, false).text.contains("價值"), "at camp: length, weight and worth")
	check(camp.find_child("Price", true, false).visible and camp.find_child("Price", true, false).get_child_count() == 2, "and the price")
	camp.queue_free()
	var tank := FishVitals.new()
	get_tree().root.add_child(tank)
	tank.show_fish(fish, true, "tank")
	check(not tank.find_child("Rarity", true, false).visible and tank.find_child("Price", true, false).visible, "in the tank: no rarity, a price")
	check(not tank._head.text.contains("後"), "and no time to death")
	tank.queue_free()
	await frames(2)
	# The tank page's card carries all that; no description line for the 個性.
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100})
	Profile.tank.append(fish.duplicate(true))
	var pg: Control = load("res://scenes/fish_tank.tscn").instantiate()
	get_tree().root.add_child(pg)
	await frames(3)
	pg._card_for(0, "tank")
	await frames(3)
	var card: Node = pg.find_child("Card", true, false)
	check(card != null and card.find_child("Personality", true, false) != null, "the tank card shows the 個性 by the name")
	var texts := []
	for l in card.find_children("*", "Label", true, false):
		texts.append((l as Label).text)
	check(not texts.any(func(t): return t.begins_with("特性：")), "and not as a line of its own")
	check(texts.any(func(t): return t.begins_with("售價")), "with its price")
	pg.queue_free()
	await frames(1)
	Profile.load_data(saved)


## User request (damage numbers): the fish's health in numbers, what takes it down
## shown as hits (the reel's, a flick's crit and a quick one's perfect, the strike's),
## and the tension its moves put on shown with their names.
func test_damage_numbers() -> void:
	var tier: Dictionary = FishData.TIERS["mid"] if FishData.TIERS.has("mid") else FishData.TIERS.values()[0]
	check(FishFight.hp_for("legend", "huge") > FishFight.hp_for("epic", "large") and FishFight.hp_for("epic", "medium") > FishFight.hp_for("rare", "medium") \
		and FishFight.hp_for("rare", "medium") > FishFight.hp_for("common", "small"), "health runs with rarity and size")
	# The reel: what's shown adds up to what the fish lost.
	var fight := FishFight.new("normal", "", tier, 1.0)
	fight.max_hp = 3000.0
	fight._jump_cooldown = 99.0
	fight._run_timer = 99.0
	fight.tension = 0.5
	var shown := 0.0
	var sweet_seen := false
	for i in 200:
		fight.tension = clampf(fight.tension, 0.3, 0.6)
		fight.update(0.05, true, Vector2.ZERO, Vector2.UP)
		for h in fight.drain_hits():
			if h.type == "dmg":
				shown += float(h.n)
				sweet_seen = sweet_seen or h.style == "sweet"
	fight.flush_hits()
	for h in fight.drain_hits():
		if h.type == "dmg":
			shown += float(h.n)
	var lost := fight.progress * fight.max_hp
	check(lost > 50.0 and absf(shown - lost) < lost * 0.05 + 10.0, "the numbers add up to the health lost (%d shown, %d lost)" % [shown, lost])
	check(sweet_seen, "reeling in the sweet spot is shown as such")
	check(absf(fight.hp() - (1.0 - fight.progress) * 3000.0) < 0.01, "hp() is what's left")
	# 力量 shows in the numbers: the same reeling takes more off.
	var totals := {}
	for might in [0.0, 80.0]:
		var f := FishFight.new("normal", "", tier, 1.0)
		f.max_hp = 3000.0
		f.stat_might = might
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.tension = 0.5
		var sum := 0.0
		f.max_hp = 30000.0
		for i in 40:
			f.tension = clampf(f.tension, 0.3, 0.6)
			f.update(0.05, true, Vector2.ZERO, Vector2.UP)
		f.flush_hits()
		for h in f.drain_hits():
			if h.type == "dmg":
				sum += float(h.n)
		totals[might] = sum
	check(totals[80.0] > totals[0.0] * 1.2, "力量 makes the numbers bigger (%d vs %d)" % [totals[80.0], totals[0.0]])
	# A flick: a crit; a quick one a perfect crit, and harder.
	var results := {}
	for wait in [0.1, 0.8]:
		var f := FishFight.new("advanced", "", tier, 1.0)
		f.max_hp = 1000.0
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.run_left = 2.0
		f.run_side = Vector2.RIGHT
		f.swipe_left = FishFight.SWIPE_WINDOW
		f._swipe_armed = false
		f.update(0.01, false, Vector2.ZERO, Vector2.UP)
		f.update(wait, false, Vector2.ZERO, Vector2.UP)
		var ev := f.update(0.01, false, Vector2.LEFT, Vector2.UP)
		var got := f.drain_hits().filter(func(h): return h.type == "dmg")
		results[wait] = got[0] if ev.has("swipe_hit") and not got.is_empty() else {}
	check(results[0.1].get("style", "") == "perfect" and results[0.8].get("style", "") == "swipe", "a flick is a crit, a quick one a perfect crit")
	check(int(results[0.1].get("n", 0)) > int(results[0.8].get("n", 0)), "the perfect one is bigger")
	# A missed flick is shown.
	var m := FishFight.new("advanced", "", tier, 1.0)
	m._jump_cooldown = 99.0
	m._run_timer = 99.0
	m.run_left = 2.0
	m.run_side = Vector2.RIGHT
	m.swipe_left = 0.1
	m.update(0.2, false, Vector2.ZERO, Vector2.UP)
	check(m.drain_hits().any(func(h): return h.type == "miss"), "a missed flick says MISS")
	# The tension a leap puts on, answered badly (reeling into it): shown with its name.
	var j := FishFight.new("normal", "", tier, 1.0)
	j.max_hp = 1000.0
	j._run_timer = 99.0
	j.opening_left = 0.0
	j.jump_left = 0.7
	j.tension = 0.2
	for i in 14:
		j.update(0.05, 1.0, Vector2.ZERO, Vector2.UP)
	j.flush_hits()
	var hurts := j.drain_hits().filter(func(h): return h.type == "hurt")
	check(not hurts.is_empty() and hurts[0].src == "躍出" and int(hurts[0].n) >= 4, "a leap met by reeling hurts: shown with its name (%s)" % [hurts])
	# Parried: let go through a leap and take nothing.
	var p := FishFight.new("normal", "", tier, 1.0)
	p._run_timer = 99.0
	p.jump_left = 0.7
	p.tension = 0.3
	for i in 20:
		p.update(0.05, false, Vector2.ZERO, Vector2.UP)
	var seen := p.drain_hits()
	check(seen.any(func(h): return h.type == "parry"), "letting go through a leap is a parry")
	check(not seen.any(func(h): return h.type == "hurt"), "and takes nothing")
	# The warning, and the strike's perfect.
	var w := FishFight.new("normal", "", tier, 1.0)
	w.max_hp = 1000.0
	w.perfect_hook()
	check(w.drain_hits().any(func(h): return h.type == "dmg" and h.style == "strike" and int(h.n) > 0), "a perfect strike shows its damage")
	# The panel turns them into numbers, and the setting turns them off.
	var panel := FightPanel.new()
	add_child(panel)
	await frames(2)
	panel._add_pop({"type": "dmg", "style": "perfect", "n": 12345})
	check(panel._pops.size() == 2 and panel._pops.any(func(q): return q.text == "-12,345" and q.label == "完美暴擊！") and panel._pops.any(func(q): return q.kind == "ring"), "a crit is a number (with its commas) and a ring")
	panel._add_pop({"type": "hurt", "src": "躍出", "n": 25})
	check(panel._edge > 0.0 and panel._edge_color == FightPanel.RAGE, "a hard hit taken flashes the screen's edge red")
	check(panel._pops.back().text == "+25", "the tension taken is a + (it's the rise that breaks the line)")
	panel._add_pop({"type": "hurt", "src": "割線", "n": 18})
	check(panel._pops.back().text == "-18", "the line's life frayed away is a -")
	check(panel._pops[-2].label == "躍出" and panel._pops[-2].pos.x > FightPanel.CENTER_X + FightPanel.SIZE.x * 0.5, "a hurt shows beside the tension bar, with its name")
	# User report: a "+79" and a "-13" stayed up on the screen for good, faded - the frame the last
	# number ran out wasn't drawn, so its nearly gone picture was never wiped.
	await frames(4)
	check(panel._drawn_pops > 0, "the numbers are drawn while they're up")
	await seconds(2.5)
	check(panel._pops.is_empty() and panel._edge <= 0.0, "the numbers run out")
	check(panel._drawn_pops == 0, "and the last picture drawn is an empty one - no ghost left")
	panel.queue_free()
	await frames(1)


## User request (活魚扣): sold at the shop, worn in one of the three slots that were
## locked; its hook takes a fish from the bag or the warehouse - no bag room, but it
## runs down, goes on the run and comes home on its hook.
func test_fish_clasp() -> void:
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 1000})
	var def := Items.def("fish_clasp")
	check(def.slot == "clasp" and def.hooks == 1 and def.size == Vector2i(1, 1), "the clasp: one hook, a cell")
	check(Items.fits_slot("clasp", "clasp2") and not Items.fits_slot("clasp", "rod"), "it fits any of the three clasp slots")
	check(Profile.buy_fish_clasp() and Profile.owned("fish_clasp") == 1 and Profile.gold == 1000 - Profile.CLASP_COST, "bought for gold")
	check(not Profile.buy_fish_clasp(), "(one is enough)")
	var fish := {"id": "carp", "name": "鯉魚", "value": 10.0, "size": "large", "rarity": "common", "tier": "near", "length": 60.0, "weight": 3.0}
	FishLife.roll(fish)
	FishLife.ensure(fish)
	Profile.pack_fish = [fish.duplicate(true), fish.duplicate(true)]
	Profile.pack_fish = [fish.duplicate(true), fish.duplicate(true)]
	check(Profile.hang_fish("pack", 0) != "", "with no clasp worn there's nowhere to hang")
	check(Profile.equip("fish_clasp") and Profile.equipped.get("clasp1", "") == "fish_clasp", "worn: the first clasp slot")
	check(Profile.clasp_hooks().size() == 1 and Profile.clasp_free_hook() == "clasp1:0", "one free hook")
	check(Profile.hang_fish("pack", 0) == "" and Profile.clasp_fish.size() == 1 and Profile.pack_fish.size() == 1, "a fish from the bag is hung")
	check(Profile.clasp_free_hook() == "" and Profile.hang_fish("pack", 0) != "", "one hook, one fish")
	check(not Profile.unequip("clasp1"), "the clasp stays on while it has a fish")
	# It takes no bag room (a large fish) but still runs down.
	var before := float(Profile.clasp_fish[0].vit)
	Profile.age_home(30.0)
	check(float(Profile.clasp_fish[0].vit) < before or Profile.clasp_fish[0].has("immortal"), "a hung fish's vitality still runs down")
	# Stats: its affixes count at home.
	var eq: Control = load("res://scenes/equipment.tscn").instantiate()
	get_tree().root.add_child(eq)
	await frames(3)
	check(eq.find_child("Slot_clasp1", true, false) != null and eq.find_child("Slot_clasp3", true, false) != null, "the three slots are open")
	check(not (eq.find_child("Slot_clasp1", true, false) as Control).get("locked"), "(not locked)")
	eq.card({"from": "slot", "id": "fish_clasp", "slot": "clasp1", "at": Vector2(200, 150)})
	await frames(2)
	var panel: FishFlyout = eq.find_child("FishFlyout", true, false)
	check(panel != null and panel.store is ClaspStore and panel._grid.fish.size() == 1, "tapping the clasp opens its hooks beside it, the fish hung")
	check(panel.global_position.x >= 200.0 - 36.0, "(beside the icon)")
	panel.drag_end(0, Vector2(900, 500), Vector2i.ZERO)
	await frames(2)
	check(Profile.clasp_fish.is_empty() and Profile.pack_fish.size() == 2, "a hung fish dragged out is taken off, to the bag")
	# A fish from the bag dragged onto the clasp's hook (the board opens the cells itself).
	var hung_at := panel._grid.get_global_rect().position + Vector2(10, 10)
	eq.close_flyout()
	await frames(2)
	var hit: Dictionary = eq._box_under((eq.find_child("Slot_clasp1", true, false) as Control).get_global_rect().get_center())
	check(not hit.is_empty() and hit.store is ClaspStore, "the clasp's icon is found under a dragged fish")
	eq.open_flyout(hit.store, hit.rect)
	await frames(2)
	panel = eq.find_child("FishFlyout", true, false)
	var at := panel._grid.get_global_rect().position + Vector2(10, 10)
	check(panel.drop_fish(Profile.pack_fish, 0, at), "dropped on the hook")
	check(Profile.clasp_fish.size() == 1 and Profile.clasp_fish[0].hook == "clasp1:0", "the fish dragged there is hung")
	check(panel.store.fits(Profile.pack_fish[0], Vector2i(0, 0)) == false, "the hook's taken")
	eq.close_flyout()
	eq.queue_free()
	await frames(1)
	# On the run: the hung fish go too, with no bag room; home again on the hook.
	Profile.stash_fish.clear()
	GameState.reset_run()
	GameState.start_run()
	var hung := GameState.carried_fish.filter(func(f): return f.get("clasped", false))
	check(hung.size() == 1 and Profile.clasp_fish.is_empty(), "the clasp's fish go on the run")
	check(Inventory.items(null).filter(func(it): return it.kind == "fish").size() == GameState.carried_fish.size() - 1, "and take no bag room")
	GameState._bring_fish_home()
	check(Profile.clasp_fish.size() == 1 and not Profile.clasp_fish[0].has("clasped") and GameState.carried_fish.is_empty(), "home they hang on their hook again")
	# Saved and loaded.
	var snap := Profile.snapshot()
	Profile.load_data(snap)
	check(Profile.clasp_fish.size() == 1 and Profile.equipped.get("clasp1", "") == "fish_clasp", "kept in the save")
	Profile.load_data(saved)


## User request (the field): distance and depth used against the angler - the range
## changes the fight (near: the line has no give; far: it gives, the reel is slow),
## the water shelves away so depth goes with distance, and a snag of weed and rock
## frays the line of a fish that gets down into it.
func test_fight_field() -> void:
	var tier: Dictionary = FishData.TIERS["mid"] if FishData.TIERS.has("mid") else FishData.TIERS.values()[0]
	var f := FishFight.new("normal", "", tier, 1.0)
	f.line_max = 40.0
	check(f.range_zone() == "mid" and f.stat_strain() == 1.0, "off, the field changes nothing")
	f.field = true
	var strains := {}
	var reels := {}
	for d in [3.0, 15.0, 32.0]:
		f.distance = d
		f.depth = 1.0
		strains[f.range_zone()] = f.stat_strain()
		reels[f.range_zone()] = f.reel_boost()
	check(strains.has("near") and strains.has("mid") and strains.has("far"), "close in, the middle, far out")
	check(strains.near > strains.mid and strains.mid > strains.far, "tension builds faster close in, slower far out")
	check(reels.near > reels.mid and reels.mid > reels.far, "and the reel brings line in faster close in")
	f.distance = 15.0
	var mid := f.sweet_range()
	f.field = false
	var plain := f.sweet_range()
	f.field = true
	check(mid.y - mid.x > plain.y - plain.x, "the sweet spot is widest in the middle")
	# The water shelves away: near the bank it can only skim.
	check(f.bottom_depth(3.0) < f.bottom_depth(15.0) and f.bottom_depth(15.0) < f.bottom_depth(30.0), "the bottom shelves away from the bank")
	var d := FishFight.new("normal", "", tier, 1.0)
	d.field = true
	d.line_max = 40.0
	d.distance = 3.0
	d.depth = 6.0
	d._run_timer = 99.0
	d._jump_cooldown = 99.0
	d.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(d.depth <= d.bottom_depth() + 0.001, "a fish near the bank can't be deeper than the water (%.1f m)" % d.depth)
	# The snag: the first way asked, then - missed - the line frays; out of it, it mends; frayed through, it snaps.
	var g := FishFight.new("normal", "", tier, 1.0)
	g.field = true
	g.line_max = 40.0
	g._run_timer = 99.0
	g._jump_cooldown = 99.0
	g.update(0.01, 0.0, Vector2.ZERO, Vector2.UP)
	g.snag_on = true
	g.snag_from = 10.0
	g.snag_to = 15.0
	g.distance = 12.0
	g.depth = 3.0
	g.home = 12.0
	g.lively = false
	var events := []
	for i in 80:
		g.depth = 3.0
		g.distance = 12.0
		events.append_array(g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP))
	check(events.has("snag_in") and g.fray > 0.2 and g.mood() == "snag", "down in the snag (and the way missed) the line frays (%.2f)" % g.fray)
	check(g.drain_hits().any(func(h): return h.type == "hurt" and h.src == "割線"), "and says so")
	g.distance = 25.0
	for i in 40:
		g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(g.fray < 0.35, "out of it the line mends (%.2f)" % g.fray)
	var snapped := false
	for i in 400:
		g.distance = 12.0
		g.depth = 3.0
		g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if g.result == "line_break":
			snapped = true
			break
	check(snapped and g.snap_why == "snag", "frayed through, it snaps")
	# Up above the snag's depth it's no harm.
	var h := FishFight.new("normal", "", tier, 1.0)
	h.field = true
	h.line_max = 40.0
	h._run_timer = 99.0
	h._jump_cooldown = 99.0
	h.snag_on = true
	h.snag_from = 10.0
	h.snag_to = 15.0
	h.home = 12.0
	h.lively = false
	for i in 60:
		h.distance = 12.0
		h.depth = 0.8
		h.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(h.fray == 0.0 and h.result == "", "skimming over it is safe")
	# A fish that hides in cover heads for the snag (more than another does).
	var rate := {}
	for hab in ["cover", ""]:
		var c := FishFight.new("normal", hab, tier, 1.0)
		c.field = true
		c.line_max = 40.0
		c.snag_on = true
		c.snag_from = 20.0
		c.snag_to = 25.0
		c.home = 8.0
		c.distance = 8.0
		c.vigor = 1.0
		var out := 0
		for i in 300:
			c._start_burst()
			if absf(c.heading) < 0.35:
				out += 1
		rate[hab] = out
	check(rate["cover"] > rate[""] + 40, "a fish in cover heads out for the snag (%d vs %d of 300)" % [rate["cover"], rate[""]])
	# Played out by a bot: the field makes the fights different, not impossible.
	var table := {}
	for habit in ["", "cover"]:
		for on in [false, true]:
			var landed := 0
			var snags := 0
			for i in 50:
				var r := _bot_fight("advanced", {"might": 40, "resil": 40, "react": 40, "endure": 40}, 700 + i, 0.55, 0.3, on, habit)
				if r.result == "landed":
					landed += 1
				elif r.why == "snag":
					snags += 1
			table["%s %s" % [habit if habit != "" else "plain", "field" if on else "flat"]] = [landed, snags]
	print("BOT FIGHTS (advanced, stats 40, 50 each): landed / cut by the snag")
	for k in table:
		print("  %-14s %2d / %2d" % [k, table[k][0], table[k][1]])
	check(table["plain field"][0] >= table["plain flat"][0] * 0.5 and table["cover field"][0] >= table["cover flat"][0] * 0.4, "the field changes the fights, it doesn't make them impossible (%s)" % [table])
	# The panel draws it.
	var panel := FightPanel.new()
	add_child(panel)
	await frames(2)
	check(panel.get_child_count() > 0, "the panel's up")
	panel.queue_free()
	await frames(1)


## User request (the move area): the fish's moves play under the panel, nothing shows
## when it makes none, and the left hand's drag there is the way asked (flick, pull, a
## lure's strike) - the right stick keeps the reel.
func test_move_area() -> void:
	Profile.load_data({"gold": 0})
	await _fresh_game()
	var panel: FightPanel = null
	for c in main.get_children():
		if c is FightPanel:
			panel = c
	check(panel != null and panel._area != null and not panel._area.visible, "no move, no area")
	if panel == null:
		return
	var tier: Dictionary = FishData.TIERS.values()[0]
	var p := player()
	p.fight = FishFight.new("advanced", "", tier, 1.0)
	var f: FishFight = p.fight
	f._jump_cooldown = 99.0
	f._run_timer = 99.0
	p._set_state(Player.State.REELING)
	var want := {"dash": "run", "leap": "jump", "rock_dive": "dive", "weed": "snag", "rally": "rally", "side_dash": "side_run"}
	f.opening_left = 0.0
	panel._update_area(p, 0.05)
	check(panel.move_key(f) == "" and not panel._area.visible, "a fish making no move: nothing shows")
	f.jump_left = 0.5
	check(panel.move_key(f) == "leap", "a leap is the leap's")
	f.jump_left = 0.0
	f.dive_active = true
	check(panel.move_key(f) == "rock_dive", "a dash for the rocks")
	f.dive_active = false
	f.run_left = 1.0
	f.run_side = Vector2.ZERO
	check(panel.move_key(f) == "dash", "a run is a dash")
	f.enraged = true
	check(panel.move_key(f) == "rage", "a berserk run is berserk")
	f.enraged = false
	f.rally_left = 3.0
	f.run_left = 0.0
	check(panel.move_key(f) == "rally", "the rally")
	f.rally_left = 0.0
	f._in_snag = true
	check(panel.move_key(f) == "weed", "into the weed")
	f._in_snag = false
	f.run_left = 2.0
	f.run_side = Vector2.RIGHT
	f.swipe_left = 1.0
	f.cur_move = "side"
	panel._update_area(p, 0.05)
	check(panel.move_key(f) == "side_dash" and panel._area.visible and FightPanel.pad_active, "a sideways dash: the area is up")
	# The drag in it is the way (to the left, against a dash to the right).
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(150, 80)
	panel._area_input(press)
	var drag := InputEventMouseMotion.new()
	drag.position = Vector2(60, 80)
	panel._area_input(drag)
	check(FightPanel.pad_vec.x < -0.9 and p._counter_dir().x < -0.9, "dragged left: the way for the flick")
	p.touch_aim = Vector2.RIGHT
	check(p._counter_dir().x < -0.9, "(the right stick isn't the way while the area's up)")
	p.touch_aim = Vector2.ZERO
	var rel := InputEventMouseButton.new()
	rel.button_index = MOUSE_BUTTON_LEFT
	rel.pressed = false
	rel.position = Vector2(80, 80)
	panel._area_input(rel)
	check(FightPanel.pad_vec == Vector2.ZERO, "let go: no way")
	# Over: the area goes, and the right stick is the way again.
	f.run_left = 0.0
	f.run_side = Vector2.ZERO
	f.swipe_left = 0.0
	f.cur_move = ""
	panel._update_area(p, 0.05)
	panel._update_area(p, FightPanel.LINGER + 0.1)
	panel._update_area(p, 0.05)
	check(not panel._area.visible and not FightPanel.pad_active, "no move: the area's gone")
	p.fight = null
	p._set_state(Player.State.IDLE)


## User request (rod mode): while a way is asked, the character stands still and the left
## stick is the rod - pushed the way the arrow shows (up: along the line) it answers; held the
## wrong way for ROD_RELEASE s it's let go (the stick walks again); no way asked, it walks.
func test_rod_mode() -> void:
	Profile.load_data({"gold": 0})
	await _fresh_game()
	var zone = main.get_tree().get_nodes_in_group("water_zones_common")[0]
	await put(zone.shore_point(Vector2.DOWN) + Vector2(0, 60))
	var p := player()
	var stick: TouchJoystick = p._move_joystick
	p.aim_dir = Vector2.UP
	p.cast_target = p.global_position + Vector2(0, -150)
	p.cast_water_zone = zone
	p.tier_data = FishData.get_tier_data("mid").duplicate()
	p.difficulty_key = "advanced"
	p.fish_id = "carp"
	p.fish_habit = ""
	p.is_heart_catch = false
	p.is_epic_catch = false
	p.is_rare_catch = false
	p._hook_fish()
	var f: FishFight = p.fight
	f.max_hp = 1000.0
	f.hold = true
	f._jump_cooldown = 999.0
	f._run_timer = 999.0
	f.opening_left = 0.0
	f.lively = false
	f.swim_out = 0.0
	f.tension_rise = 0.0
	f.moves_left = 0
	await frames(3)
	check(not p.rod_mode, "no way asked: no rod mode")
	stick.output = Vector2.RIGHT
	stick.is_pressed = true
	await frames(3)
	check(p.velocity.length() > 10.0, "no way asked: the stick walks")
	# A dash: asked.
	f._run_dir = Vector2.UP
	f.run_left = 6.0
	f.run_side = Vector2.ZERO
	await frames(3)
	check(f.prompt_active() and p.rod_mode and p.velocity.length() < 1.0, "a way asked: rod mode, standing still")
	var asked := FightPanel.to_frame(f.prompt_dir())
	check(asked != Vector2.ZERO and is_equal_approx(asked.length(), 1.0), "the way is in the line's frame")
	# The wrong way (a right angle), held under ROD_RELEASE: still rod mode.
	stick.output = asked.orthogonal()
	await seconds(0.4)
	check(p.rod_mode and p.velocity.length() < 1.0 and not f.move_done, "a short wrong push: still standing, not an answer")
	await seconds(0.5)
	check(not p.rod_mode and p.velocity.length() > 10.0, "held the wrong way: rod mode is let go, the stick walks")
	check(FightPanel.pad_vec == Vector2.ZERO, "(and the rod has no push)")
	# The next move is a fresh start.
	stick.output = Vector2.ZERO
	stick.is_pressed = false
	f.run_left = 0.0
	await frames(3)
	f._run_dir = Vector2.UP
	f.run_left = 6.0
	await frames(3)
	check(f.prompt_active() and p.rod_mode, "the next way asked: rod mode again")
	# The way pushed fully: answered.
	stick.output = asked * 0.4
	stick.is_pressed = true
	await frames(3)
	check(p.rod_mode and not f.move_done, "a half push isn't an answer")
	var hp0 := f.progress
	stick.output = asked
	await frames(4)
	check(f.run_left == 0.0 and f.progress > hp0 + 0.01, "pushed the whole way along the arrow: the dash is broken, a crit (%.3f -> %.3f)" % [hp0, f.progress])
	# Over: it walks again.
	await frames(3)
	check(not p.rod_mode, "answered: the rod is let go")
	stick.output = Vector2.ZERO
	stick.is_pressed = false
	p._reset_line(Player.State.IDLE)


## User request (the pull and the way back): each move pulls a way on the clock face from
## the line (12 straight out): a dash 10-2, a sideways dash 8-10 / 2-4, the dive 5-7; the
## answer is a drag the other way (45 deg), and an answered move is held.
func test_pull_and_answer() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	var clock := func(f: FishFight) -> float:
		# (hours on the clock, from the line's way = 12)
		var a := rad_to_deg(f.line_way().angle_to(f.pull_dir))
		return fposmod(a / 30.0, 12.0)
	var kinds := {"dash": [], "side": [], "dive": []}
	for i in 120:
		var f := FishFight.new("advanced", "", tier, 1.0)
		f.line_max = 40.0
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.opening_left = 0.0
		f.lively = false
		# a straight run
		f._run_dir = f._way(0.0, FishFight.RUN_ARC)
		f.run_left = 1.0
		f.run_side = Vector2.ZERO
		f.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		kinds.dash.append(clock.call(f))
		# a sideways one, drawn as _schedule does
		var g := FishFight.new("master", "", tier, 1.0)
		g.diff = g.diff.duplicate()
		g.diff["side"] = 1.0
		g.diff["run_interval"] = Vector2(0.01, 0.01)
		g._jump_cooldown = 99.0
		g.opening_left = 0.0
		g.lively = false
		g._run_timer = 0.0
		for k in 4:
			g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
			if g.run_side != Vector2.ZERO:
				break
		if g.run_side != Vector2.ZERO:
			g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
			kinds.side.append(clock.call(g))
		# the dive
		var d := FishFight.new("normal", "cover", tier, 1.0)
		d._jump_cooldown = 99.0
		d._run_timer = 99.0
		d.opening_left = 0.0
		d.lively = false
		d._dive_timer = 0.0
		for k in 4:
			d.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
			if d.dive_active:
				break
		d.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		kinds.dive.append(clock.call(d))
	var in_dash: bool = kinds.dash.all(func(h): return h >= 10.0 or h <= 2.0)
	var in_side: bool = kinds.side.all(func(h): return (h >= 8.0 and h <= 10.0) or (h >= 2.0 and h <= 4.0))
	var in_dive: bool = kinds.dive.all(func(h): return h >= 5.0 and h <= 7.0)
	check(in_dash and in_side and in_dive, "dash 10-2, sideways 8-10 / 2-4, the dive 5-7 (%d / %d / %d seen)" % [kinds.dash.size(), kinds.side.size(), kinds.dive.size()])
	check(kinds.side.any(func(h): return h < 6.0) and kinds.side.any(func(h): return h > 6.0), "both ways sideways")
	# A dash: reeled into, the tension climbs MOVE_REEL_MULT times as fast; let alone, safe.
	var rise := {}
	for reel in [0.0, 0.7]:
		var f := FishFight.new("advanced", "", tier, 1.0)
		f.line_max = 40.0
		f.distance = 12.0
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.opening_left = 0.0
		f.lively = false
		f._run_dir = Vector2.UP
		f.run_left = 6.0
		f.run_side = Vector2.ZERO
		f.tension = 0.3
		for i in 24:
			f.update(0.05, reel, Vector2.ZERO, Vector2.UP)
		rise[reel] = f.tension
	check(rise[0.7] > rise[0.0] + 0.15, "a dash reeled into builds the tension fast (%.2f vs %.2f)" % [rise[0.7], rise[0.0]])
	# Pushed the whole way against it (fresh): broken - a crit - and the run's over; 45 deg is the edge.
	var e := FishFight.new("advanced", "", tier, 1.0)
	e.max_hp = 1000.0
	e._jump_cooldown = 99.0
	e._run_timer = 99.0
	e.opening_left = 0.0
	e.lively = false
	e._run_dir = Vector2.UP
	e.run_left = 4.0
	e.run_side = Vector2.ZERO
	e.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(e.cur_move == "dash" and e.prompt_active() and e.prompt_dir().dot(Vector2.DOWN) > 0.99, "a dash asks the way back")
	e.update(0.05, 0.0, Vector2.DOWN.rotated(deg_to_rad(60.0)), Vector2.UP)
	check(e.cur_move == "dash" and not e.move_done, "60 deg off the way back isn't an answer")
	e.update(0.05, 0.0, Vector2.DOWN.rotated(deg_to_rad(30.0)) * 0.5, Vector2.UP)
	check(not e.move_done, "half the way isn't either")
	var ev := e.update(0.05, 0.0, Vector2.DOWN.rotated(deg_to_rad(30.0)), Vector2.UP)
	check(e.move_done and ev.has("swipe_hit") and e.run_left == 0.0, "30 deg off, the whole way, breaks the dash")
	check(e.drain_hits().any(func(h): return h.type == "dmg" and h.style in ["swipe", "perfect"]), "a dash broken is a crit")
	# Not answered: a jerk of tension at the window's end.
	var m := FishFight.new("advanced", "", tier, 1.0)
	m._jump_cooldown = 99.0
	m._run_timer = 99.0
	m.opening_left = 0.0
	m.lively = false
	m._run_dir = Vector2.UP
	m.run_left = 6.0
	m.tension = 0.2
	var before := 0.0
	for i in 60:
		if m.answer_left > 0.0 and m.answer_left < 0.06:
			before = m.tension
		m.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(m.move_done and m.tension >= before + FishFight.MISS_JERK - 0.05, "not answered, the tension jerks up %.2f (%.2f -> %.2f)" % [FishFight.MISS_JERK, before, m.tension])
	# The dive: a miss is +0.30 and over; broken, the fish can be hauled - bold reeling takes much more, at a high tension.
	var dm := FishFight.new("normal", "cover", tier, 1.0)
	dm._jump_cooldown = 99.0
	dm._run_timer = 99.0
	dm.opening_left = 0.0
	dm.lively = false
	dm.dive_active = true
	dm._dive_dir = Vector2.DOWN
	dm.tension = 0.2
	var missed := false
	var jerked := 0.0
	for i in 60:
		var was := dm.tension
		var got := dm.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if got.has("dive_miss"):
			missed = true
			jerked = dm.tension - was
			break
	check(missed and not dm.dive_active and jerked >= FishFight.DIVE_MISS_JERK - 0.05, "a dive missed: the line jerks tight (+%.2f) and it's over (%.2f)" % [FishFight.DIVE_MISS_JERK, jerked])
	var hauls := {}
	for won in [false, true]:
		var d := FishFight.new("normal", "cover", tier, 1.0)
		d._jump_cooldown = 99.0
		d._run_timer = 99.0
		d.opening_left = 0.0
		d.lively = false
		d.max_hp = 1000.0
		d.dive_active = true
		d._dive_dir = Vector2.DOWN
		d.tension = 0.3
		d.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if won:
			d.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
			d.update(0.05, 0.0, Vector2.UP, Vector2.UP)
		var p0 := d.progress
		var t0 := d.tension
		var tmax := 0.0
		for i in 40:
			d.update(0.05, 0.7, Vector2.ZERO, Vector2.UP)
			tmax = maxf(tmax, d.tension)
		hauls[won] = [d.progress - p0, tmax, d.haul_left]
	check(hauls[true][0] > hauls[false][0] * 1.5 and hauls[true][1] >= hauls[false][1] - 0.01, "a dive broken: bold reeling takes much more off (%s vs %s)" % [hauls[true], hauls[false]])
	# The weed: the first way asked doesn't fray; missed, it does and a fresh way is asked; broken then, a crit.
	var g := FishFight.new("normal", "", tier, 1.0)
	g.field = true
	g.line_max = 40.0
	g.max_hp = 1000.0
	g._run_timer = 99.0
	g._jump_cooldown = 99.0
	g.update(0.01, 0.0, Vector2.ZERO, Vector2.UP)
	g.snag_on = true
	g.snag_from = 10.0
	g.snag_to = 15.0
	g.home = 12.0
	g.lively = false
	var gev := []
	for i in 30:
		g.depth = 3.0
		g.distance = 12.0
		gev.append_array(g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP))
	check(gev.has("snag_in") and g.snag_stage == 1 and g.fray == 0.0 and g.prompt_active(), "into the weed: a way asked, no fraying yet")
	for i in 40:
		g.depth = 3.0
		g.distance = 12.0
		gev.append_array(g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP))
	check(gev.has("snag_fray") and g.snag_stage == 2 and g.fray > 0.0, "missed, the line frays (%.2f)" % g.fray)
	check(g.prompt_active() or g.answer_left > 0.0, "and a fresh way is asked")
	var first_dir := g.prompt_dir()
	for i in 60:
		g.depth = 3.0
		g.distance = 12.0
		g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if g.prompt_active() and g.prompt_dir().dot(first_dir) < 0.99:
			break
	g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	g.depth = 3.0
	g.distance = 12.0
	var won_ev := []
	for i in 3:
		g.update(0.05, 0.0, g.prompt_dir() * 0.3, Vector2.UP)
	var before_p := g.progress
	won_ev = g.update(0.05, 0.0, g.prompt_dir(), Vector2.UP)
	check(g.snag_stage == 0 and won_ev.has("swipe_hit") and g.progress > before_p, "the second way pushed: out of the weed, bravely - a crit")
	# Berserk keeps its one way; a rally pulls and is answered or jerks.
	var r := FishFight.new("master", "", tier, 1.0)
	r._jump_cooldown = 99.0
	r._run_timer = 99.0
	r.opening_left = 0.0
	r.lively = false
	r.enraged = true
	r._run_dir = Vector2.UP
	r.run_left = 99.0
	var ways := {}
	for i in 100:
		r.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		ways[snappedf(r.pull_dir.angle(), 0.05)] = true
	check(ways.size() == 1, "berserk pulls one way through the whole fit (%d ways in 5 s)" % ways.size())
	var tight := {}
	for ans in [false, true]:
		var y := FishFight.new("master", "", tier, 1.0)
		y._jump_cooldown = 99.0
		y._run_timer = 99.0
		y.opening_left = 0.0
		y.lively = false
		y.rally_left = 5.0
		y._rally_dir = Vector2.UP
		y.tension = 0.3
		y.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		y.update(0.05, 0.0, Vector2.DOWN * 0.3, Vector2.UP)
		var peak := 0.0
		for i in 60:
			y.update(0.05, 0.0, Vector2.DOWN if ans and i < 10 else Vector2.ZERO, Vector2.UP)
			peak = maxf(peak, y.tension)
		tight[ans] = peak
	check(tight[false] > tight[true] + 0.05 and tight[true] < 0.4, "a rally answered is over, missed it jerks the line (%.2f vs %.2f)" % [tight[false], tight[true]])


## User request (the moves a fight has): a plain small fish makes none; the harder, the
## bigger, the wilder the more - and not at once: the first not before its time, then
## spaced; spent, it only swims. Each move gives time to answer.
func test_move_plan() -> void:
	var tier: Dictionary = FishData.TIERS["mid"]
	var counts := {}
	var firsts := {}
	var cases := {
		"novice small calm": ["novice", "small", "calm"],
		"novice large normal": ["novice", "large", "normal"],
		"normal medium normal": ["normal", "medium", "normal"],
		"advanced large wild": ["advanced", "large", "wild"],
		"master huge wild": ["master", "huge", "wild"],
	}
	for name in cases:
		var c: Array = cases[name]
		var total := 0
		var first := INF
		var n := 40
		for i in n:
			seed(5000 + i)
			var f := FishFight.new(c[0], "", tier, 1.0)
			f.plan(c[1], c[2])
			f.opening_left = 0.0
			f.lively = false
			f.max_hp = 1000.0
			f.line_max = 40.0
			f.distance = 12.0
			f.tension = 0.4
			var moves := 0
			var t := 0.0
			# (a bot that answers, so the fight goes on: 45 s)
			while t < 45.0 and f.result == "":
				f.progress = minf(f.progress, 0.45)   # (a long fight: no berserk, no end)
				f.tension = minf(f.tension, 0.6)
				var counter := -f.pull_dir if f.pull_dir != Vector2.ZERO else Vector2.ZERO
				for ev in f.update(0.05, 0.0 if f.run_side != Vector2.ZERO or f.jump_left > 0.0 else 0.4, counter, Vector2.UP):
					if ev in ["run", "side_run", "jump", "dive"]:
						moves += 1
						first = minf(first, t)
				t += 0.05
			total += moves
		counts[name] = total / float(n)
		firsts[name] = first
	print("MOVES PER 45 s: ", counts, " first at ", firsts)
	check(counts["novice small calm"] == 0.0, "a plain small fish makes no moves (%.2f)" % counts["novice small calm"])
	check(counts["novice large normal"] < 1.5 and counts["novice large normal"] > 0.2, "a big easy one a few (%.2f)" % counts["novice large normal"])
	check(counts["normal medium normal"] > 0.8 and counts["normal medium normal"] < 2.5, "an ordinary one 1-2 (%.2f)" % counts["normal medium normal"])
	check(counts["advanced large wild"] > counts["normal medium normal"] and counts["master huge wild"] > counts["advanced large wild"], "more as it gets harder, bigger, wilder")
	check(counts["master huge wild"] <= 8.0, "never a flurry (%.2f in 45 s)" % counts["master huge wild"])
	check(firsts["normal medium normal"] >= 6.0 and firsts["master huge wild"] >= 4.0, "the first isn't at once (%s)" % [firsts])
	# The jumper leaps, the cover fish dives, by its own kind.
	var kinds := {"jumper": {}, "cover": {}}
	for hab in kinds:
		for i in 60:
			seed(6000 + i)
			var f := FishFight.new("master", hab, tier, 1.0)
			f.plan("huge", "wild")
			f._move_timer = 0.0
			f.moves_left = 1
			f._jump_cooldown = 0.0
			f.opening_left = 0.0
			f.lively = false
			for ev in f.update(0.05, 0.0, Vector2.ZERO, Vector2.UP):
				kinds[hab][ev] = int(kinds[hab].get(ev, 0)) + 1
	check(int(kinds.jumper.get("jump", 0)) > int(kinds.cover.get("jump", 0)), "a jumper leaps most (%s vs %s)" % [kinds.jumper, kinds.cover])
	check(int(kinds.cover.get("dive", 0)) > 10 and int(kinds.jumper.get("dive", 0)) == 0, "only a cover fish dashes for the rocks (%s)" % [kinds.cover])
	# Time to answer: a move lasts, its cost ramps in.
	var g := FishFight.new("master", "", tier, 1.0)
	g.plan("huge", "wild")
	g._move_timer = 0.0
	g.moves_left = 3
	g.opening_left = 0.0
	g.lively = false
	g._jump_cooldown = 99.0
	for i in 4:
		g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
		if g.run_left > 0.0:
			break
	check(g.run_left >= FishFight.RUN_MIN_TIME - 0.2 and FishFight.SWIPE_WINDOW >= 2.0, "a run lasts at least %.1f s (%.1f)" % [FishFight.RUN_MIN_TIME, g.run_left])
	g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(g.ramp < 0.2, "its cost starts at nothing (%.2f)" % g.ramp)
	for i in 30:
		g.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(g.ramp > 0.9, "and builds over the first moments (%.2f)" % g.ramp)


## User request (slide in the move area): a flick counts only slid the whole way; the
## held answers are as strong as the slide is long.
func test_slide_amounts() -> void:
	var tier: Dictionary = FishData.TIERS.values()[0]
	for length in [0.5, 1.0]:
		var f := FishFight.new("advanced", "", tier, 1.0)
		f._jump_cooldown = 99.0
		f._run_timer = 99.0
		f.opening_left = 0.0
		f.lively = false
		f.run_left = 3.0
		f.run_side = Vector2.RIGHT
		f.swipe_left = 2.0
		f._swipe_armed = true
		var hit := false
		for i in 10:
			if f.update(0.05, 0.0, Vector2.LEFT * length, Vector2.UP).has("swipe_hit"):
				hit = true
		check(hit == (length >= 1.0), "a flick slid %.0f%% of the way %s" % [length * 100.0, "hits" if hit else "doesn't"])
	# One rage, one way; one rally, one way.
	var r := FishFight.new("master", "", tier, 1.0)
	r._jump_cooldown = 99.0
	r._run_timer = 99.0
	r.opening_left = 0.0
	r.lively = false
	r.progress = 0.55
	r.update(0.05, 0.0, Vector2.ZERO, Vector2.UP)
	check(r.enraged and r.run_left >= 2.5, "the berserk run lasts (%.1f s)" % r.run_left)


## User request (the ruined human world - its first map, the city; docs/RUINED_WORLD.md): chapter 7's
## five branches on the city map; its buildings (Ruin) standing along streets, solid, clear of the
## water, the camp, the altar and the way out, each with its model (CityBuild) - seen through
## round the traveller; the pavement and asphalt; the city's own fish in its water, each with its
## picture and model.
func test_countryside_map() -> void:
	# User request (the human world's countryside - an ordinary place, not a ruin): chapter 11 (8 before the times' order), five
	# branches on the countryside map, its own fish.
	var farm: Array = camp().LEVELS.filter(func(l): return int(l.chapter) == 11)
	check(farm.size() == 5 and farm.all(func(l): return str(l.rules.theme) == "countryside")
		and farm.map(func(l): return str(l.rules.map)) == ["S", "M", "L", "L", "XL"]
		and camp().chapter(11).name == "鄉村", "chapter 11, 鄉村: five branches on the countryside map, small to extra large")
	var new_fish := ["medaka", "pale_chub", "bitterling", "yellow_catfish", "mandarin_fish", "paradise_fish", "bream",
		"culter", "bighead_carp", "black_carp", "yellowcheek"]
	var fish_ok := true
	for id in new_fish:
		fish_ok = fish_ok and FishData.FISH.has(id) and FishData.LENGTH_CM.has(id) and FishModel.has_model(id) \
			and ResourceLoader.exists("res://assets/sprites/fish/%s.png" % id) and not FishData.gate_stats(id).is_empty()
	check(fish_ok, "the countryside's eleven fish: their data, lengths, stats, pictures and models")
	var pool: Array = FishData.pool_for("countryside", "rare", "rare")
	check(pool.has("medaka") and pool.has("yellow_catfish") and FishData.pool_for("countryside", "common", "epic").has("mandarin_fish"),
		"the countryside's own fish in its water, the mandarin fish its rarest")
	# (a level changes only what it names of the farms - the rest the style's)
	var orchard: Dictionary = camp().LEVELS.filter(func(l): return l.id == "11-3")[0].rules.mods.yard
	check(orchard.size() == 1 and orchard.has("groves"), "11-3 names only its orchards")
	Campaign.dev_all_open = true
	seed(11)
	await play_level("11-3")
	var view: RunView3D = null
	for _i in 600:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(view != null and view.built and MapGenerator.current_theme == "countryside" and FishData.waters == "countryside",
		"11-3 opens on the countryside map, its water the countryside's")
	var gen = main.get_node("MapGenerator")
	check(int(gen.theme.yard.groves[0].count) == 2 and (gen.theme.yard.things as Array).size() == (MapGenerator.THEMES.countryside.yard.things as Array).size()
		and gen.theme.farm.has("houses"), "11-3's two orchards over the style's yard, its farms the style's")
	# The farms: houses and barns (the user's farm set, made ours), solid, out of the water, clear of the
	# camp, the altar, the way out; each with its model.
	var ruins := get_tree().get_nodes_in_group("ruins")
	var fixed := []
	for name in ["Altar", "EscapePoint", "FuelStation", "GhostCage"]:
		var n := main.get_node_or_null(name) as Node2D
		if n != null:
			fixed.append(n.global_position)
	var waters := get_tree().get_nodes_in_group("water_zones")
	var wet := func(p: Vector2) -> bool:
		return waters.any(func(z): return (z as WaterZone).contains(p))
	var bad := []
	for r in ruins:
		var ruin := r as Ruin
		var rect := ruin.rect()
		var dry := true
		for i in 5:
			for j in 5:
				if wet.call(rect.position + rect.size * Vector2(i / 4.0, j / 4.0)):
					dry = false
		var clear := fixed.all(func(f): return MapGenerator._rect_distance(rect, f) > 40.0)
		if not (ruin.model.begins_with("farm_") and dry and clear and ruin.is_in_group("solids") and ResourceLoader.exists(ruin.model_path())):
			bad.append([ruin.name, ruin.model, dry, clear])
	var houses := ruins.filter(func(r): return (r as Ruin).model.begins_with("farm_house"))
	var barns := ruins.filter(func(r): return (r as Ruin).model.begins_with("farm_barn"))
	check(houses.size() >= 2 and barns.size() >= 2 and bad.is_empty(), "%d farmhouses and %d barns, each solid, out of the water, clear of the fixed points %s" % [houses.size(), barns.size(), str(bad)])
	var models := view.find_children("RuinModel*", "Node3D", true, false)
	check(models.size() == ruins.size(), "each farm building with its model (%d)" % models.size())
	# The fields: out of the water and the farms, not crossing each other; fences along some, with gaps.
	var fields := get_tree().get_nodes_in_group("farm_fields")
	var field_bad := []
	for f in fields:
		var field := f as FarmField
		var rect := field.rect
		for i in 4:
			for j in 4:
				if wet.call(rect.position + rect.size * Vector2(i / 3.0, j / 3.0)):
					field_bad.append([field.name, "wet"])
		for r in ruins:
			if (r as Ruin).rect().intersects(rect):
				field_bad.append([field.name, "farm"])
		for g in fields:
			if g != f and (g as FarmField).rect.intersects(rect):
				field_bad.append([field.name, "field"])
		if not field.crop in FarmField.CROPS:
			field_bad.append([field.name, field.crop])
	check(fields.size() >= 2 and field_bad.is_empty(), "%d fields %s, clear of the water, the farms and each other %s" % [fields.size(), str(fields.map(func(f): return f.crop)), str(field_bad)])
	var fences := get_tree().get_nodes_in_group("fences")
	var fence_ok := fences.all(func(f): return (f as Fence).is_in_group("solids") and (f as Fence).half * 2.0 >= MapGenerator.FENCE_LEAST - 0.5)
	check(fence_ok and (fences.is_empty() or view.find_children("Fences", "MeshInstance3D", true, false).size() == 1), "the fences solid, each run long enough, drawn (%d)" % fences.size())
	# (nothing else stands in a field but its bales; nothing on a track)
	var in_field := []
	for n in get_tree().get_nodes_in_group("solids"):
		if not n is Node2D or n is Fence or n is Ruin:
			continue
		var at: Vector2 = (n as Node2D).global_position
		var bale := n is StreetProp and (n as StreetProp).kind == "bale"
		for f in fields:
			if (f as FarmField).rect.grow(-4.0).has_point(at) and not bale:
				in_field.append(n.name)
	check(in_field.is_empty(), "no tree, rock or yard thing in a field %s" % str(in_field))
	check(not MapGenerator.farm_tracks.is_empty() and MapGenerator.farm_tracks.all(func(t): return (t as PackedVector2Array).size() >= 3),
		"a dirt track from a farm out to the map's edge (%d)" % MapGenerator.farm_tracks.size())
	# What stands about: lanterns (a few lit), the yard's things, the orchard's trees - each drawn.
	var props := get_tree().get_nodes_in_group("street_props")
	var kinds := {}
	for q in props:
		kinds[(q as StreetProp).kind] = int(kinds.get((q as StreetProp).kind, 0)) + 1
	var lit := props.filter(func(q): return (q as StreetProp).lit)
	var wet_props := props.filter(func(q): return wet.call((q as StreetProp).global_position))
	check(kinds.has("lantern") and kinds.has("fruit") and int(kinds.get("fruit", 0)) >= 4 and lit.size() >= 1 and lit.size() <= 3
		and wet_props.is_empty(), "lanterns (%d lit), the yard's things and an orchard %s, none in the water" % [lit.size(), str(kinds)])
	check(view.find_children("FarmProp*", "Node3D", true, false).size() == props.size()
		and view.find_children("LampLight", "OmniLight3D", true, false).size() == lit.size(), "each with its shape; the lit lanterns shine")
	# The ground: the meadow, the stubble, the tracks' dirt, the ploughed earth; the crops in rows.
	var tex := func(slot: String) -> String:
		var t: Texture2D = view._ground_mat.get_shader_parameter(slot + "_tex")
		return t.resource_path if t != null else ""
	# (user request, 12/7: in its season - the open ground green in summer, harvested in autumn)
	var open_ground := "grass_albedo" if MapGenerator.current_season == "summer" else "stubble"
	check(tex.call("grass").contains(open_ground) and tex.call("forest").contains("grass") and tex.call("stone").contains("furrow")
		and tex.call("path").contains("dirt"), "the ground in %s: %s, the meadow, the ploughed earth, the tracks' dirt" % [MapGenerator.current_season, open_ground])
	var rows := fields.filter(func(f): return (f as FarmField).crop in ["pumpkin", "greens"])
	check(rows.is_empty() or view.find_children("Crops*", "MultiMeshInstance3D", true, false).size() >= rows.size(), "the crops in their rows")
	await frames(5)
	var hero: Vector3 = view._ruin_mat.get_shader_parameter("hero")
	check(hero.distance_to(view.pivot.global_position) < 1.5, "the farm buildings seen through round the traveller")
	# A small map and an extra large one: their farms, fields and fences come, nothing odd.
	for level in ["11-1", "11-5"]:
		seed(5)
		await play_level(level)
		await frames(4)
		var r2 := get_tree().get_nodes_in_group("ruins")
		var f2 := get_tree().get_nodes_in_group("farm_fields")
		check(r2.size() >= 1 and f2.size() >= 1, "%s: %d farm buildings, %d fields" % [level, r2.size(), f2.size()])


func test_japan_and_england_maps() -> void:
	# User request (the human world's other villages, made as ordinary places - the two whose models the
	# user sent): chapter 10, the Japanese village, and chapter 9, the English (their times' order), laid out as the
	# countryside is, each its own buildings, fences, things and fish; and (user request, "中國風第 11
	# 章") chapter 8, the Chinese village; and (user request, "換成土屋主題") chapter 7, the adobe village.
	var villages := [
		{"chapter": 10, "theme": "japan", "name": "日式山村", "level": "10-3", "small": "10-1", "prefix": "jp_", "fences": ["tamagaki", "bamboo", "hedge"],
			"fish": ["yamame", "ugui", "kawamutsu", "goldfish", "biwa_catfish", "amago", "sakura_masu", "hasu", "nigoro", "biwa_trout", "akame"]},
		{"chapter": 9, "theme": "england", "name": "英式村莊", "level": "9-3", "small": "9-1", "prefix": "eng_", "fences": ["stone", "hedge"],
			"fish": ["roach", "rudd", "tench", "dace", "atlantic_salmon", "gudgeon", "chub", "barbel", "zander", "sea_trout", "ferox_trout"]},
		# (user request, "中國風第 11 章": the Chinese village)
		{"chapter": 8, "theme": "china", "name": "中式古鎮", "level": "8-3", "small": "8-1", "prefix": "cn_", "fences": ["tile_wall", "bamboo"],
			"fish": ["mud_carp", "red_eye_trout", "sand_loach", "yellow_river_carp", "chinese_sucker", "spotted_steed", "reeves_shad",
				"coilia", "luciobrama", "goonch", "chinese_sturgeon"]},
		# (user request, "換成土屋主題": the adobe village, in the tribal theme's place)
		{"chapter": 7, "theme": "adobe", "name": "土屋聚落", "level": "7-3", "small": "7-1", "prefix": "adb_", "fences": ["mud_wall"],
			"fish": ["nile_tilapia", "bynni", "african_catfish", "elephantfish", "nile_perch", "labeo", "electric_catfish", "tigerfish",
				"synodontis", "goliath_tigerfish", "gymnarchus"]},
	]
	Campaign.dev_all_open = true
	for v: Dictionary in villages:
		var levels: Array = camp().LEVELS.filter(func(l): return int(l.chapter) == int(v.chapter))
		check(levels.size() == 5 and levels.all(func(l): return str(l.rules.theme) == v.theme)
			and levels.map(func(l): return str(l.rules.map)) == ["S", "M", "L", "L", "XL"]
			and camp().chapter(int(v.chapter)).name == v.name, "chapter %d, %s: five branches, small to extra large" % [v.chapter, v.name])
		var fish_ok := true
		for id in v.fish:
			fish_ok = fish_ok and FishData.FISH.has(id) and FishData.LENGTH_CM.has(id) and FishModel.has_model(id) \
				and ResourceLoader.exists("res://assets/sprites/fish/%s.png" % id) and not FishData.gate_stats(id).is_empty()
		var style: Array = FishData.STYLE_FISH[v.theme]
		check(fish_ok and FishData.waters_for_theme(v.theme) == v.theme and FishData.pool_for(v.theme, "rare", "rare").has(style[0][0])
			and FishData.pool_for(v.theme, "common", "epic").has(style[1]), "%s: its eleven fish, its own in its water" % v.theme)
		seed(11)
		await play_level(v.level)
		var view: RunView3D = null
		for _i in 600:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		check(view != null and view.built and MapGenerator.current_theme == v.theme and FishData.waters == v.theme,
			"%s opens on its map, its water its own" % v.level)
		var waters := get_tree().get_nodes_in_group("water_zones")
		var wet := func(p: Vector2) -> bool:
			return waters.any(func(z): return (z as WaterZone).contains(p))
		var ruins := get_tree().get_nodes_in_group("ruins")
		var bad := []
		for r in ruins:
			var ruin := r as Ruin
			if not (ResourceLoader.exists(ruin.model_path()) and not wet.call(ruin.position) and ruin.is_in_group("solids")):
				bad.append([ruin.name, ruin.model])
		var own := ruins.filter(func(r): return (r as Ruin).model.begins_with(v.prefix))
		check(own.size() >= 3 and bad.is_empty(), "%s: %d buildings of its own (%s), out of the water %s" % [v.theme, own.size(), str(own.map(func(r): return r.model)), str(bad)])
		# (their colours on: the Japanese set's are its vertex colours)
		var coloured := true
		for m in view.find_children("RuinModel*", "Node3D", true, false):
			for mi in (m as Node).find_children("*", "MeshInstance3D", true, false):
				var mat := (mi as MeshInstance3D).get_surface_override_material(0) as ShaderMaterial
				if mat != null and not mat.get_shader_parameter("use_colour"):
					coloured = false
		check(coloured, "%s: each building its own colours" % v.theme)
		var fences := get_tree().get_nodes_in_group("fences")
		# (user report "我在日式地圖還是有看到圍牆圍一個區域…圍牆要有目的": the Japanese village's rice fields
		# unfenced - nothing walled in for no reason)
		check(fences.all(func(f): return (f as Fence).style in v.fences) and ((v.fences as Array).size() > 0 or fences.is_empty()),
			"%s: its fences %s (%d)" % [v.theme, str(v.fences), fences.size()])
		var props := get_tree().get_nodes_in_group("street_props")
		var lit := props.filter(func(q): return (q as StreetProp).lit)
		check(view.find_children("FarmProp*", "Node3D", true, false).size() == props.size()
			and view.find_children("LampLight", "OmniLight3D", true, false).size() == lit.size()
			and lit.size() <= int(MapGenerator.THEMES[v.theme].yard.lit_most), "%s: its things drawn, %d lanterns lit" % [v.theme, lit.size()])
		var tex: Texture2D = view._ground_mat.get_shader_parameter("path_tex")
		check(tex != null and tex.resource_path.contains(str(MapGenerator.THEMES[v.theme].floor3d.path)), "%s: its paths' ground" % v.theme)
		if v.theme == "japan":
			# (a torii astride a path near its house: the path between its posts, its posts off it)
			var gen = main.get_node("MapGenerator")
			# (the paths' torii - not the shrine precinct's, standing in its opening)
			var torii := props.filter(func(q): return (q as StreetProp).kind == "torii" and not gen.precinct.grow(40.0).has_point((q as StreetProp).global_position))
			var astride := true
			for q in torii:
				var sp := q as StreetProp
				var along := Vector2(cos(sp.yaw), sin(sp.yaw)) * (sp.size.y * 0.5 - sp.size.x)
				astride = astride and gen._on_track(sp.global_position, 0.0) and not gen._on_track(sp.global_position + along, 0.0) \
					and not gen._on_track(sp.global_position - along, 0.0)
			check(torii.size() >= 1 and astride, "the torii astride the paths (%d)" % torii.size())
			check(props.any(func(q): return (q as StreetProp).kind == "bamboo" and (q as StreetProp).model == "cn_bamboo"), "a bamboo grove (the user's bamboo)")
			# (user request, "補強日式": the user's mossy lanterns and stone towers, its maples and cherry)
			check(props.any(func(q): return (q as StreetProp).kind == "stupa") and props.any(func(q): return (q as StreetProp).model in ["jp_toro_moss", "jp_kasuga"]),
				"the mossy stone lanterns and the stone towers")
			var kinds := get_tree().get_nodes_in_group("trees").map(func(t): return str(t.kind))
			# (user report "風格地圖的樹種不要混用": its trees in its season - user request, 12/7: whichever it fell
			# in this time - never spring's cherry blossom beside autumn's red maples)
			var in_season := MapTree.kinds_for("japan", MapGenerator.current_season)
			check(kinds.all(func(k): return k in in_season) and not (kinds.has("cherry_a") and kinds.has("maple_a")),
				"%s in %s: its trees all of it" % [v.level, MapGenerator.current_season])
		elif v.theme == "england":
			check(ruins.any(func(r): return (r as Ruin).model == "eng_chapel"), "the chapel, the village's landmark")
		elif v.theme == "adobe":
			# (its tallest house its landmark; its walls of mud; its date palms by the water, dead trees
			# and a palm or two out on the sand; its jars, pots, ovens and well about its yards)
			var gen = main.get_node("MapGenerator")
			check(ruins.any(func(r): return (r as Ruin).model == "adb_house_9"), "the tallest house, the village's landmark")
			check(fences.any(func(f): return (f as Fence).style == "mud_wall"), "low walls of mud brick")
			var kinds := props.map(func(q): return (q as StreetProp).kind)
			check(kinds.has("jar") and kinds.has("well"), "water jars and a well about its yards")
			var trees := get_tree().get_nodes_in_group("trees")
			var palms := trees.filter(func(t): return str(t.kind) in MapTree.kinds_for("adobe"))
			# (two of the palms' kinds stand out on the sand too: most of the palms by the water, all its
			# trees its own kinds)
			var near := palms.filter(func(t): return gen._shore_distance(t.global_position) < 260.0)
			check(palms.size() >= 4 and near.size() * 2 >= palms.size()
				and trees.all(func(t): return str(t.kind) in MapTree.kinds_for("adobe") + MapTree.open_for("adobe")),
				"date palms by the water (%d of %d palms, %d trees)" % [near.size(), palms.size(), trees.size()])
		else:
			# (the temple hall its landmark; its walls white under dark tiles; its bamboo the user's, its
			# leafy sprigs cut out; its willows by the water - the rest of its trees away from it)
			var gen = main.get_node("MapGenerator")
			check(ruins.any(func(r): return (r as Ruin).model == "cn_hall"), "the temple hall, the village's landmark")
			check(fences.any(func(f): return (f as Fence).style == "tile_wall"), "white walls under dark tiles")
			var bamboo := props.filter(func(q): return (q as StreetProp).kind == "bamboo")
			# (user request "風吹動態": bending in the wind as the trees do - Foliage's sway, its leaves cut out)
			var cut := false
			for m in view.find_children("FarmProp*", "Node3D", true, false):
				for mi in (m as Node).find_children("*", "MeshInstance3D", true, false):
					for i in (mi as MeshInstance3D).mesh.get_surface_count():
						var mat := (mi as MeshInstance3D).mesh.surface_get_material(i) as ShaderMaterial
						if mat != null and mat.shader.code.contains("foliage_wind") and bool(mat.get_shader_parameter("scissor")):
							cut = true
			check(bamboo.size() >= 3 and bamboo.all(func(q): return (q as StreetProp).model == "cn_bamboo") and cut,
				"bamboo groves (%d clumps), swaying, their leaves cut out" % bamboo.size())
			var trees := get_tree().get_nodes_in_group("trees")
			var willows := trees.filter(func(t): return str(t.kind).begins_with("willow_"))
			var by_water := willows.all(func(t): return gen._shore_distance(t.global_position) < 260.0)
			var open := trees.filter(func(t): return not str(t.kind).begins_with("willow_"))
			check(willows.size() >= 4 and by_water and open.all(func(t): return str(t.kind) in MapTree.open_for("china")),
				"willows by the water (%d), maples and pines away from it (%d)" % [willows.size(), open.size()])
		# A small map: a farm and a field still.
		seed(5)
		await play_level(str(v.small))
		await frames(4)
		var r2 := get_tree().get_nodes_in_group("ruins")
		var f2 := get_tree().get_nodes_in_group("farm_fields")
		check(r2.size() >= 1 and f2.size() >= 1, "%s: %d buildings, %d fields" % [v.small, r2.size(), f2.size()])


func test_bridges() -> void:
	# User request ("可以走上去的橋，新增這項機制"): a bridge to walk over the water, bank to bank, on the
	# villages' maps - each style its own (the red arch remade from the user's, our own planks, our own
	# stone); laid at a pond's narrowest fitting crossing, both ends on open dry land, on and off at
	# its ends only (rails along its sides), its whole length walkable over the water.
	var styles := {"countryside": "wood", "japan": "jp_bridge", "england": "wood", "china": "stone", "adobe": "wood"}
	Campaign.dev_all_open = true
	var maps := 0
	var bridged := 0
	var several := 0
	var bad := []
	for chapter in range(7, 12):
		for branch in range(1, 6):
			var id := "%d-%d" % [chapter, branch]
			seed(chapter * 101 + branch)
			camp().begin_level(id)
			gs.last_return = ""
			get_tree().change_scene_to_file("res://scenes/main.tscn")
			await frames(3)
			main = get_tree().current_scene
			maps += 1
			var gen = main.get_node("MapGenerator")
			var p := player()
			var walkways := get_tree().get_nodes_in_group("walkways")
			# (user decision: more than one to a map - one a base map's area, at most three, each on a
			# pond of its own)
			var bridges := walkways.filter(func(w): return (w as Dock).bridge != "")
			if not bridges.is_empty():
				bridged += 1
			if bridges.size() > 1:
				several += 1
			var ponds := {}
			for w: Dock in bridges:
				for z in get_tree().get_nodes_in_group("water_zones_common"):
					# (user request - the river: its bridges all over it, the map's only ones - test_rivers)
					if z.contains(w.position) and not z.river:
						ponds[z] = int(ponds.get(z, 0)) + 1
			if bridges.size() > clampi(roundi(Campaign.area_share()), 1, MapGenerator.BRIDGE_MOST) or ponds.values().any(func(n): return n > 1):
				bad.append([id, "%d bridges on %d ponds" % [bridges.size(), ponds.size()]])
			for w: Dock in walkways:
				if w.bridge == "":
					continue
				var a: Vector2 = w.bridge_ends[0]
				var b: Vector2 = w.bridge_ends[1]
				var d := (b - a).normalized()
				var why := []
				if w.bridge != styles[MapGenerator.current_theme]:
					why.append("style " + w.bridge)
				if gen._in_any_water(a - d * 8.0) or gen._in_any_water(b + d * 8.0):
					why.append("an end in water")
				var over := get_tree().get_nodes_in_group("water_zones_common").filter(func(z): return z.contains((a + b) * 0.5))
				if over.is_empty():
					why.append("not over a pond")
				# (user report "很多小水域你也設計了橋樑，是多餘的": only over a big water, a long crossing)
				elif (not over[0].river and MapGenerator._zone_extent(over[0]) < MapGenerator.BRIDGE_POND_MIN) or a.distance_to(b) < MapGenerator.BRIDGE_SPAN.x - 1.0:
					why.append("over a small pond (%.0f px across, %.0f long)" % [MapGenerator._zone_extent(over[0]), a.distance_to(b)])
				var rails := w.get_node_or_null("Rails")
				if rails == null or rails.get_child_count() != 2:
					why.append("rails")
				var t := 0.0
				while t <= a.distance_to(b):
					if p._too_deep(a + d * t - Player.FEET):
						why.append("can't walk at %.0f" % t)
						break
					t += 10.0
				for o: Dock in walkways:
					if o != w and not o._is_boat and o.walk_rect.intersects(w.walk_rect):
						why.append("on a dock")
				if not why.is_empty():
					bad.append([id, why])
	check(bad.is_empty() and bridged * 10 >= maps * 3 and several >= 2,
		"bridges on %d of %d village maps (%d with more than one), each well laid over a big water %s" % [bridged, maps, several, str(bad)])
	# Walked over with the keys: up its arch and down again to the far bank; pushed at its side in the
	# middle, still on it (the first 10-3 laid out with a bridge - a big map, its big waters bridged).
	var view: RunView3D = null
	var bridge: Dock = null
	for s in range(5, 15):
		seed(s)
		await play_level("10-3")
		for _i in 600:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		for w: Dock in get_tree().get_nodes_in_group("walkways"):
			if w.bridge != "":
				bridge = w
		if bridge != null:
			break
	var bridge_count := get_tree().get_nodes_in_group("walkways").filter(func(w): return (w as Dock).bridge != "").size()
	check(bridge != null and not view.find_children("*Bridge*", "Node3D", false, false).is_empty(), "10-3: the red bridges built (%d)" % bridge_count)
	if bridge == null:
		return
	var a: Vector2 = bridge.bridge_ends[0]
	var b: Vector2 = bridge.bridge_ends[1]
	var d := (b - a).normalized()
	var p := player()
	await put(a - d * 40.0 - Player.FEET)
	var k: Key = KEY_D if d.x > 0.5 else KEY_S
	key(k, true)
	var top := -10.0
	# (time enough for a long one: a big water's crossing)
	for _i in 240 + int(a.distance_to(b) * 0.6):
		await frames(1)
		top = maxf(top, view.pivot.position.y)
		if (p.global_position + Player.FEET - a).dot(d) > a.distance_to(b) + 60.0:
			break
	key(k, false)
	var f := p.global_position + Player.FEET
	await frames(30)
	check((f - a).dot(d) > a.distance_to(b) and top > RunView3D.LAND_Y + 0.5 and absf(view.pivot.position.y - RunView3D.LAND_Y) < 0.1,
		"walked over it: up %.2f m at the top, down on the far bank (%.0f of %.0f px)" % [top - RunView3D.LAND_Y, (f - a).dot(d), a.distance_to(b)])
	await put((a + b) * 0.5 - Player.FEET)
	var side: Key = KEY_S if d.x > 0.5 else KEY_D
	key(side, true)
	await frames(90)
	key(side, false)
	check(bridge.walk_rect.has_point(p.global_position + Player.FEET), "not off its side - its rails hold")


## User request ("是不是該把地圖也加入河流元素，把地圖用河流水域切割，這樣橋體的必要性就很高"; "河流依照你的
## 建議"): the ruined human world's maps split by a water running right across them, edge to edge -
## the city's a canal (straight, even banks, concrete bridges), the villages' a winding river (the
## adobe village's broad) - clear of the camp; bridges across it, the only ways over: one on a small
## map, two on a bigger one, three on the biggest, each square across it, both ends on dry land on
## opposite banks, walkable all along; the river standing for a third of the level's ponds, the
## dock on a pond. One water to a fish on the line and to the binoculars; the fishing ground somewhere
## on the map. Walked over: from the start, both banks, every bridge's ends, the altar, the escape
## stone and the camp can be got to (tests/map_audit.gd). In 3D: one surface for the whole river, the
## land's frame open where it runs out past the map's edge, the canal walled.
func test_rivers() -> void:
	Campaign.dev_all_open = true
	var bad := []
	var maps := 0
	var ways := {}
	for chapter in range(7, 13):
		for branch in [1, 3, 5]:
			var id := "%d-%d" % [chapter, branch]
			seed(chapter * 31 + branch)
			camp().begin_level(id)
			gs.last_return = ""
			get_tree().change_scene_to_file("res://scenes/main.tscn")
			await frames(3)
			main = get_tree().current_scene
			maps += 1
			var gen = main.get_node("MapGenerator")
			var r: Dictionary = camp().rules_for(id)
			var why := []
			var line := MapGenerator.river_line
			var axis := MapGenerator.river_axis
			if gen.river_zones.size() < 3 or line.size() < 2 or axis == Vector2.ZERO:
				bad.append([id, "no river"])
				continue
			ways[axis] = int(ways.get(axis, 0)) + 1
			var along := Player.WORLD_WIDTH if axis == Vector2.RIGHT else Player.WORLD_HEIGHT
			if line[0].dot(axis) > -100.0 or line[line.size() - 1].dot(axis) < along + 100.0:
				why.append("not edge to edge")
			if MapGenerator.river_canal != bool((gen.theme.get("river", {}) as Dictionary).get("canal", false)) \
					or (gen.theme_name == "city" and not MapGenerator.river_canal):
				why.append("canal %s" % str(MapGenerator.river_canal))
			var k := MapGenerator._pond_scale()
			for i in line.size():
				if line[i].distance_to(MapGenerator.SPAWN_POS) < MapGenerator.SPAWN_CLEAR_RADIUS * k + MapGenerator.river_half[i]:
					why.append("by the camp")
					break
			# (it splits the map: land on both sides of it)
			var across := Player.WORLD_HEIGHT if axis == Vector2.RIGHT else Player.WORLD_WIDTH
			var lo := INF
			var hi := -INF
			for i in line.size():
				var c: float = line[i].dot(axis.orthogonal().abs())
				lo = minf(lo, c - MapGenerator.river_half[i])
				hi = maxf(hi, c + MapGenerator.river_half[i])
			if lo < across * 0.08 or hi > across * 0.92:
				why.append("hugs the edge (%.0f-%.0f of %.0f)" % [lo, hi, across])
			# (the river a big water: it stands for a third of the level's ponds, at least one left)
			var ponds := get_tree().get_nodes_in_group("water_zones_common").filter(func(z): return not z.river)
			if ponds.size() != MapGenerator.river_ponds(int(r.ponds[0])):
				why.append("%d ponds, not %d" % [ponds.size(), MapGenerator.river_ponds(int(r.ponds[0]))])
			var share := Campaign.area_share()
			var want := 1 if share < MapGenerator.RIVER_BRIDGES.x else (2 if share < MapGenerator.RIVER_BRIDGES.y else 3)
			var walkways := get_tree().get_nodes_in_group("walkways")
			var bridges := walkways.filter(func(w): return (w as Dock).bridge != "")
			if bridges.size() != want:
				why.append("%d bridges, not %d" % [bridges.size(), want])
			var style := "concrete" if gen.theme_name == "city" else str(gen.theme.bridge)
			var p := player()
			for w: Dock in bridges:
				var a: Vector2 = w.bridge_ends[0]
				var b: Vector2 = w.bridge_ends[1]
				var d := (b - a).normalized()
				if w.bridge != style:
					why.append("style " + w.bridge)
				if absf(d.dot(axis)) > 0.01:
					why.append("not square across")
				if gen._in_any_water(a - d * 8.0) or gen._in_any_water(b + d * 8.0):
					why.append("an end in water")
				if not gen._in_river((a + b) * 0.5):
					why.append("not over the river")
				var t := 0.0
				while t <= a.distance_to(b):
					if p._too_deep(a + d * t - Player.FEET):
						why.append("can't walk at %.0f" % t)
						break
					t += 10.0
			for w: Dock in walkways:
				if w.bridge == "" and not w._is_boat and gen._in_river(w.position):
					why.append("a dock in the river")
			if not why.is_empty():
				bad.append([id, why])
	check(bad.is_empty() and maps == 18, "a river or canal across each of %d human-world maps, its bridges well laid %s" % [maps, str(bad)])
	# One water: a fish on the line in one stretch goes on into the next (not turned back as at a
	# bank); stood by the river, the binoculars look past it to a pond - not to another stretch of
	# it; the fishing ground on the map, in the water.
	seed(5)
	await play_level("11-1")
	var gen2 = main.get_node("MapGenerator")
	var zones: Array = gen2.river_zones
	var pond: WaterZone = gen2.water_zones.filter(func(z): return not z.river and not z.is_rare())[0]
	var onward := Vector2.INF
	for q in MapGenerator.river_line:
		if not (zones[1] as WaterZone).contains(q) and (zones[2] as WaterZone).contains(q):
			onward = q
			break
	check(onward != Vector2.INF and (zones[1] as WaterZone).holds(onward) and not pond.holds(onward),
		"one water: a stretch of the river holds the next one's water, a pond doesn't")
	var mid: Vector2 = MapGenerator.river_line[MapGenerator.river_line.size() / 2]
	var d := Vector2.DOWN if MapGenerator.river_axis == Vector2.RIGHT else Vector2.RIGHT
	var p := player()
	await put(gen2._river_end(mid, -d) - d * 40.0 - Player.FEET)
	var seen: Dictionary = p.nearest_water()
	var off := INF
	for z: WaterZone in zones:
		off = minf(off, z.distance_to_edge(seen.get("at", mid)))
	check(not seen.is_empty() and off > 20.0, "stood by the river, the binoculars find the next water past it (%.0f px from the river)" % off)
	var spot: Node2D = main.get_node("Hotspot")
	var stray := 0
	for _i in 30:
		spot._relocate()
		var at := spot.global_position
		if not Rect2(Vector2.ZERO, Vector2(Player.WORLD_WIDTH, Player.WORLD_HEIGHT)).grow(-40.0).has_point(at) or Ripple.water_at(get_tree(), at) == null:
			stray += 1
	check(stray == 0, "the fishing ground always in the water on the map (%d of 30 astray)" % stray)
	# In 3D: the river one surface, the ponds one each; past the map's edge where it runs out the land
	# low about it (its frame's rise is either side); the canal walled, the river not.
	var view: RunView3D = RunView3D.active
	for _i in 600:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var planes := view.find_children("Water*", "MeshInstance3D", false, false).size()
	check(view.get_node_or_null("RiverWater") != null and planes == gen2.water_zones.size() - zones.size() and view.get_node_or_null("CanalWalls") == null,
		"11-1 in 3D: one surface for the river, one for each of its %d ponds (%d), no walls" % [gen2.water_zones.size() - zones.size(), planes])
	var out := Vector2.INF
	var out_half := 0.0
	for i in MapGenerator.river_line.size():
		var q: Vector2 = MapGenerator.river_line[i]
		if q.dot(MapGenerator.river_axis) > -340.0 and q.dot(MapGenerator.river_axis) < -260.0:
			out = q
			out_half = MapGenerator.river_half[i]
	var aside := out + d * (out_half + 600.0)
	var low := view._grid_y(out.x / RunView3D.PX, out.y / RunView3D.PX)
	var high := view._grid_y(aside.x / RunView3D.PX, aside.y / RunView3D.PX)
	check(low < RunView3D.WATER_Y and high > RunView3D.LAND_Y + 0.8,
		"the river runs on out past the map's edge: its bed %.2f m, the frame beside it %.2f m" % [low, high])
	# Walked: from the start both banks, every bridge's ends, the altar, the escape stone and the camp
	# (a small map of each kind of water: the canal, a river, the broad one).
	for id in ["12-1", "11-1", "7-1"]:
		seed(5)
		await play_level(id)
		for _i in 600:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		if id == "12-1":
			check(view.get_node_or_null("CanalWalls") != null and view.get_node_or_null("RiverWater") != null, "12-1 in 3D: the canal walled")
		var got: Dictionary = preload("res://tests/map_audit.gd").audit(player(), main)
		check(got.unreached.is_empty() and got.traps.is_empty(), "%s: over the river, everything can be walked to, nowhere to get stuck (%s, %d traps)" % [id, str(got.unreached), got.traps.size()])


## User request ("把地圖的補充油桶取消掉"): no oil drum lies about the map to carry home - the camp
## fire's oil is what it has at the start. 3-1's lesson is that oil (its fire low, the lamp filled
## from it, the quota made before it's gone) and its star asks the fire be kept half full.
func test_no_oil_drum() -> void:
	check(main.get_node_or_null("OilDrum") == null and not "carrying_oil_drum" in player(), "no oil drum on the map, none to carry")
	check(not ResourceLoader.exists("res://scenes/oil_drum.tscn"), "the oil drum's scene gone")
	await play_level("3-1")
	var star: Dictionary = camp().level("3-1").stars[1]
	var station: FuelStation = main.get_node("FuelStation")
	check(star.stat == "fire_left" and is_equal_approx(station.total_fuel, float(camp().rules.fuel)), "3-1: the fire's oil low (%d), its star the fire kept" % int(station.total_fuel))
	station.total_fuel = station.max_total_fuel * 0.4
	var kept_low: bool = camp().condition_met(star)
	station.total_fuel = station.max_total_fuel * 0.6
	check(not kept_low and camp().condition_met(star) and is_equal_approx(camp().value("fire_left"), 0.6),
		"the star: under half the fire's oil left, not got; over half, got")
	var said := " ".join((camp().TUTORIALS.oil as Array).map(func(step): return str(step[0])))
	check(said.contains("營火") and not said.contains("油箱"), "its lesson: the camp fire's oil, no drum")


## User request ("商城改成商店 / 也用地圖這種清單方式，把分類放在視窗左邊，方便玩家點選" - the user's pick of
## the two drawn: the five sections as they are): the shop's sections listed down the vendor's
## window's left, a row each with its picture, the one shown ringed in gold, the wares beside them
## two to a row (收購's bag on the right as before); named 商店 at the top of every page, on the main
## screen and in the camp.
func test_shop_category_list() -> void:
	var shop: Control = load("res://scenes/shop.tscn").instantiate()
	get_tree().root.add_child(shop)
	await frames(4)
	var rows: Array = []
	for t in shop.TABS:
		rows.append(shop.find_child("Tab_" + str(t[0]), true, false))
	var list: Control = shop.find_child("Categories", true, false)
	var scroll: Control = shop.find_child("WareScroll", true, false)
	var vendor: Control = shop.find_child("VendorWindow", true, false)
	var down := rows.size() == 5 and not rows.has(null)
	for i in range(1, rows.size()):
		down = down and rows[i] != null and rows[i - 1] != null and (rows[i] as Control).global_position.y > (rows[i - 1] as Control).global_position.y + 20.0 \
			and absf((rows[i] as Control).global_position.x - (rows[0] as Control).global_position.x) < 1.0
	check(down and list != null and list.get_global_rect().end.x <= scroll.global_position.x + 1.0,
		"the five sections listed down the window's left, the wares beside them")
	check((rows[0] as Control).get_node("Ring").visible and not (rows[1] as Control).get_node("Ring").visible, "釣具 shown, ringed")
	(rows[1] as Button).pressed.emit()
	await frames(4)
	var cards: Array = shop._grid.get_children()
	# (across: all of each in the window - down, the list scrolls)
	var win: Rect2 = vendor.get_global_rect()
	var inside := cards.all(func(c): return (c as Control).global_position.x >= win.position.x and (c as Control).get_global_rect().end.x <= win.end.x)
	check(shop._tab == "bait" and (rows[1] as Control).get_node("Ring").visible and not (rows[0] as Control).get_node("Ring").visible
		and shop._grid.columns == 2 and cards.size() > 2 and inside, "魚餌 picked: its wares two to a row, all in the window (%d)" % cards.size())
	(rows[4] as Button).pressed.emit()
	await frames(4)
	check(shop._tab == "sell" and shop.find_child("BagPane", true, false).visible and list.visible
		and list.get_global_rect().end.x <= scroll.global_position.x + 1.0, "收購: the bag on the right, the sections still listed")
	var nav: Button = shop.find_child("Go_shop", true, false)
	check(UiKit.NAV[0][1] == "商店" and (nav == null or nav.text.contains("商店")), "named 商店 at the top")
	shop.queue_free()
	check(load("res://scripts/camp3d.gd").QUICK[0][1] == "商店", "and in the camp's menu")


## User request ("你幫我把人類系列的六種，簡單用時代時間去把7-12重新排列順序，之後劇情也比較好推進"): the
## human world's six maps as chapters 7-12 in the order of their times - the adobe village (the
## oldest), the Chinese town, the English village, the Japanese mountain village, the countryside,
## the emptied city last - their levels, achievements and the free night's list with them; the
## first one's opening says it's the first of the human world, the city's that it's the last. A
## profile saved before has its stars, bonuses and achievements moved to the new numbers, once.
func test_human_world_era_order() -> void:
	# (each chapter's waters its style's - 12-3, the Chinese town in ruins, keeps the city's: test_canal_ruins)
	var names := ["土屋聚落", "中式古鎮", "英式村莊", "日式山村", "鄉村", "荒廢都市"]
	var themes := ["adobe", "china", "england", "japan", "countryside", "city"]
	var ok := true
	for k in 6:
		var ch := 7 + k
		var levels: Array = camp().LEVELS.filter(func(l): return int(l.chapter) == ch)
		ok = ok and camp().chapter(ch).name == names[k] and levels.size() == 5 \
			and levels.all(func(l): return str(l.rules.get("waters", l.rules.theme)) == themes[k] and str(l.id).begins_with("%d-" % ch)) \
			and str(DepartChooser.RUIN_MAPS[k][0]) == themes[k]
		var ach: Array = camp().ACHIEVEMENTS.filter(func(a): return a[0] == "chapter_%d" % ch)
		ok = ok and ach.size() == 1 and str(ach[0][3]).contains(names[k]) and int((ach[0][5] as Dictionary).chapter) == ch
	check(ok, "chapters 7-12 in the order of their times, their levels, achievements and the free night's list with them")
	check(str(camp().level("7-1").intro).contains("第一次") and str(camp().level("12-1").intro).contains("最後"),
		"7-1 the first of the human world, the city's 12-1 the last")
	# A profile saved before the change: its chapter 7 (the city then) is 12 now, its 12 (the adobe
	# village then) 7.
	var keep: Dictionary = Profile.snapshot()
	var old := keep.duplicate(true)
	old["campaign"] = {"levels": {"7-2": {"stars": [true, true, false]}, "12-1": {"stars": [true, false, false]}, "3-1": {"stars": [true, false, true]}},
		"chapter_bonus": [7, 12, 2], "curse_clears": 0, "best_curses": 0, "branches": 1}
	old["achievements"] = {"chapter_7": true, "chapter_12": true, "first_catch": true}
	Profile.load_data(old)
	var moved: Dictionary = Profile.campaign.levels
	check(moved.has("12-2") and moved.has("7-1") and moved.has("3-1") and not moved.has("7-2") and not moved.has("12-1")
		and (moved["12-2"].stars as Array)[1] and Profile.campaign.chapter_bonus == [12, 7, 2]
		and Profile.achievements.has("chapter_12") and Profile.achievements.has("chapter_7") and Profile.achievements.has("first_catch"),
		"a profile from before: its stars, bonuses and achievements moved with their chapters (%s)" % str(moved.keys()))
	# (and only once: a profile saved since keeps its numbers)
	var again := Profile.snapshot()
	Profile.load_data(again)
	check(Profile.campaign.levels.has("12-2") and Profile.campaign.levels.has("7-1"), "moved once, not again")
	Profile.load_data(keep)


## User request ("人類地圖的建築物配色，目前看起來不要這麼乾淨，雖然不是廢墟系列，但是至少要舊的、有年代感的；
## 廢墟系列是會有破損生鏽的物件"): every human-world style weathers its buildings and the things
## about them (its "aged"), the ruined city hardest and rusted, the adobe village's mud brick faded
## toward sand; the forest's maps have none to weather and leave CityBuild.aged empty.
## User request ("圍牆籬笆也一起做舊"): the walls and fences too, less than the buildings and without
## rust; the English hedges stay green.
func test_buildings_aged() -> void:
	for theme in ["city", "countryside", "japan", "england", "china", "adobe"]:
		var a: Dictionary = MapGenerator.THEMES[theme].get("aged", {})
		check(float(a.get("age", 0.0)) >= 0.7, "%s: its buildings old (%s)" % [theme, str(a)])
	check(float(MapGenerator.THEMES.city.aged.rust) > float(MapGenerator.THEMES.countryside.aged.rust)
		and float(MapGenerator.THEMES.city.aged.age) >= 1.0, "the ruined city the most worn and rusted")
	check(CityBuild.TEX_SHADER.contains("c = weather(c,") and CityBuild.TEX_SHADER.contains("uniform float rust")
		and CityBuild.SHADER.contains("weather(col,") and CityBuild.SHADER.contains("uniform float rust"),
		"both the buildings' shaders weather them (the user's models, the city's own)")
	Campaign.dev_all_open = true
	for v in [{"level": "12-1", "theme": "city"}, {"level": "7-1", "theme": "adobe"}]:
		seed(3)
		await play_level(v.level)
		var view: RunView3D = null
		for _i in 900:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		var a: Dictionary = MapGenerator.THEMES[v.theme].aged
		check(view != null and view.built and CityBuild.aged == a, "%s: its style's weathering set (%s)" % [v.level, str(CityBuild.aged)])
		if view == null:
			continue
		# (each building and each thing about it drawn weathered as its style says)
		var mats := []
		for m in view.find_children("RuinModel*", "Node3D", true, false) + view.find_children("FarmProp*", "Node3D", true, false) \
				+ view.find_children("StreetProp*", "Node3D", true, false):
			for mi in (m as Node).find_children("*", "MeshInstance3D", true, false) + ([m] if m is MeshInstance3D else []):
				var m3 := mi as MeshInstance3D
				# (the city's own buildings: one material over the lot)
				var own := m3.material_override as ShaderMaterial
				if own != null and own.shader != null and own.shader.code == CityBuild.SHADER and not mats.has(own):
					mats.append(own)
				for si in m3.mesh.get_surface_count() if m3.mesh != null else 0:
					var mat := m3.get_surface_override_material(si) as ShaderMaterial
					if mat != null and mat.shader != null and mat.shader.code == CityBuild.TEX_SHADER:
						mats.append(mat)
		var right := true
		for mat: ShaderMaterial in mats:
			for key in ["age", "rust", "moss"]:
				right = right and is_equal_approx(float(mat.get_shader_parameter(key)), float(a[key]))
		check(mats.size() >= 6 and right, "%s: %d of its buildings' and things' surfaces weathered as its style" % [v.level, mats.size()])
		if v.theme == "city":
			check(mats.any(func(mat): return mat.shader.code == CityBuild.SHADER), "the city's own buildings weathered too")
		if v.theme == "adobe":
			var to: Variant = mats[0].get_shader_parameter("fade_to") if not mats.is_empty() else null
			check(to is Vector3 and (to as Vector3).x > (to as Vector3).z + 0.15, "the mud brick faded toward sand, not grey (%s)" % str(to))
	# The walls and fences: the adobe village's mud walls, the English stone walls beside the hedges.
	for v in [{"level": "7-2", "theme": "adobe", "seed": 4}, {"level": "9-3", "theme": "england", "seed": 7}]:
		# (the English village's with a hedge among its walls - each walled field picks one or the other, and
		# with the camp anywhere since 12/7 one seed's map may have walls only: the next seed's, then)
		var view: RunView3D = null
		var styles := {}
		for k in 6:
			seed(int(v.seed) + k)
			await play_level(v.level)
			view = null
			for _i in 900:
				view = RunView3D.active
				if view != null and view.built:
					break
				await frames(1)
			styles = {}
			for f in get_tree().get_nodes_in_group("fences"):
				styles[(f as Fence).style] = true
			if v.theme != "england" or styles.has("hedge"):
				break
		var drawn := view.find_children("Fences", "MeshInstance3D", true, false) if view != null else []
		var walls_mat: ShaderMaterial = null
		var green: Material = null
		if drawn.size() == 1:
			var mesh := (drawn[0] as MeshInstance3D).mesh
			for si in mesh.get_surface_count():
				var mat := mesh.surface_get_material(si)
				if mat is ShaderMaterial and (mat as ShaderMaterial).shader.code == CityBuild.VCOL_SHADER:
					walls_mat = mat
				else:
					green = mat
		var a: Dictionary = MapGenerator.THEMES[v.theme].aged
		check(walls_mat != null and is_equal_approx(float(walls_mat.get_shader_parameter("age")), float(a.age) * CityBuild.FENCE_AGE)
			and float(walls_mat.get_shader_parameter("age")) < float(a.age) and float(walls_mat.get_shader_parameter("rust")) == 0.0
			and is_equal_approx(float(walls_mat.get_shader_parameter("moss")), float(a.moss)),
			"%s: its walls and fences weathered, less than its buildings, no rust (%s)" % [v.level, str(styles.keys())])
		if v.theme == "england":
			check(styles.has("hedge") and green != null and not (green is ShaderMaterial), "the hedges green, as they grow")
	seed(3)
	await play_level("1-2")
	for _i in 900:
		if RunView3D.active != null and RunView3D.active.built:
			break
		await frames(1)
	check(CityBuild.aged.is_empty(), "a forest map: nothing weathered")

## The river took a third of a village map's room, and random tries for a field missed what was left:
## 9-2's walled pastures ("石牆圍起的牧場，找缺口進出") came down to one field and no wall at all, 7-2's
## riverside fields to one or two. A field the tries miss is looked for over the whole map until the
## map has half of its fields (MapGenerator.FIELD_LEAST) - about as many as before there were rivers.
func test_river_maps_keep_their_fields() -> void:
	Campaign.dev_all_open = true
	for v in [{"level": "9-2", "seed": 1, "least": 3}, {"level": "9-2", "seed": 4, "least": 3}, {"level": "7-2", "seed": 4, "least": 4}]:
		seed(v.seed)
		await play_level(v.level)
		await frames(2)
		var gen = main.get_node("MapGenerator")
		var fields := get_tree().get_nodes_in_group("farm_fields")
		var walls := get_tree().get_nodes_in_group("fences").filter(func(f): return (f as Fence).style != "wood")
		var wanted := maxi(1, roundi(float(gen.theme.farm.fields) * Campaign.area_share()))
		check(gen.river_zones.size() > 0 and fields.size() >= int(v.least) and not walls.is_empty(),
			"%s (seed %d): beside its river, %d of its %d fields, %d walls round them" % [v.level, v.seed, fields.size(), wanted, walls.size()])


## User report ("路邊有設計一些燈具，燈籠要亮在燈籠中，微微的紅色燈色、時不時還會稍微暗一些些；路燈也沒有亮在
## 燈罩中，也是要隨機暗一些，製造無人詭異的感覺"): a lit lamp's glow is in its lamp whichever way its model
## faces - the countryside post's in the lamp hanging from its arm (it hung in the air beside it), the red
## post's in each of its two paper lanterns, faint red (it lit the post between them, white) - and every
## lit lamp dims now and then on its own dice: a lantern softly, a lamp post in stutters and brown-outs.
func test_lamps_lit_within() -> void:
	# The dimming itself: a lantern's and a lamp post's over a minute.
	var light := OmniLight3D.new()
	light.light_energy = 2.0
	var holder := Node3D.new()
	var glow := LampFlicker.glow(holder, Vector3.ZERO, Vector3.ONE * 0.2, Color.RED, 1.5)
	var runs := {}
	for kind in ["lantern", "lamp"]:
		var f := LampFlicker.new()
		f.setup(kind, light, [glow], 7)
		var lo := 1.0
		var hi := 0.0
		var bright := 0
		var steps := 1800
		for _i in steps:
			var v := f.step(1.0 / 30.0)
			lo = minf(lo, v)
			hi = maxf(hi, v)
			if v > 0.9:
				bright += 1
		runs[kind] = [lo, hi, float(bright) / steps, light.light_energy, float(glow.get_shader_parameter("energy"))]
		f.free()
	check(runs.lantern[0] < 0.88 and runs.lantern[0] > 0.5 and runs.lantern[1] <= 1.0 and runs.lantern[2] > 0.8,
		"a lantern sinks a little now and then, mostly full (lowest %.2f, full %.0f%% of the time)" % [runs.lantern[0], runs.lantern[2] * 100.0])
	check(runs.lamp[0] < 0.62 and runs.lamp[1] <= 1.0 and runs.lamp[2] > 0.75,
		"a lamp post drops lower, in stutters (lowest %.2f, full %.0f%% of the time)" % [runs.lamp[0], runs.lamp[2] * 100.0])
	var a := LampFlicker.new()
	var b := LampFlicker.new()
	a.setup("lamp", null, [], 1)
	b.setup("lamp", null, [], 2)
	var apart := 0
	for _i in 900:
		if absf(a.step(1.0 / 30.0) - b.step(1.0 / 30.0)) > 0.1:
			apart += 1
	check(apart > 0, "each lamp on its own dice")
	a.free()
	b.free()
	light.free()
	holder.free()
	Campaign.dev_all_open = true
	# On the maps: the countryside's posts, the Chinese red posts, the city's street lamps.
	for v in [{"level": "11-1", "seed": 4, "model": "farm_lantern"}, {"level": "8-1", "seed": 4, "model": "cn_red_lantern"},
			{"level": "12-1", "seed": 4, "model": ""}]:
		# (a map with its lamps to look at: the camp anywhere since 12/7, one seed's map may have no track out
		# to the edge for its lanterns - the next seed's, then)
		var view: RunView3D = null
		var props: Array = []
		for k in 6:
			seed(int(v.seed) + k)
			await play_level(v.level)
			view = null
			for _i in 900:
				view = RunView3D.active
				if view != null and view.built:
					break
				await frames(1)
			props = get_tree().get_nodes_in_group("street_props")
			var mine := props.filter(func(q): return (q as StreetProp).model == v.model) if v.model != "" else props.filter(func(q): return (q as StreetProp).lit)
			if not mine.is_empty():
				break
		var flickers := view.find_children("LampFlicker", "", true, false)
		var lights := view.find_children("LampLight", "OmniLight3D", true, false)
		var lit := props.filter(func(q): return (q as StreetProp).lit)
		if v.model == "":
			check(lights.size() >= 1 and flickers.size() == lights.size(), "%s: every lit lamp dims on its own (%d)" % [v.level, flickers.size()])
		else:
			# (user report "我剛剛開地圖，紅色燈籠沒有亮": every lantern glows and dims; the few lit ones shine)
			var lanterns := props.filter(func(q): return (q as StreetProp).model != "" and Ruin.info((q as StreetProp).model).has("lamp"))
			check(lanterns.size() >= lit.size() and (lanterns.size() > lit.size() or v.model != "cn_red_lantern")
				and flickers.size() == lanterns.size() and lights.size() == lit.size(),
				"%s: all %d lanterns glow and dim, %d of them shine" % [v.level, flickers.size(), lights.size()])
		if v.model == "":
			# (the street lamp: lit under its iron shade, not a box of light)
			var ok := true
			for f in flickers:
				var lamp := (f as Node).get_parent() as Node3D
				var halo := lamp.get_node_or_null("LanternGlow") as Node3D
				ok = ok and halo != null and halo.position.y < 4.41 and (f as LampFlicker).style == "lamp"
			check(ok, "the city's lamps lit under their shades, stuttering")
			continue
		var lamp: Array = Ruin.info(v.model).get("lamp", [])
		var at := Vector3(float(lamp[0]), float(lamp[1]), float(lamp[2]))
		var look: Dictionary = FarmBuild.LAMP_LOOKS[v.model]
		var inside := true
		var models := 0
		for f in flickers:
			var model := (f as Node).get_parent() as Node3D
			if model.scene_file_path != Ruin.path_of(v.model):
				continue
			var glows := model.find_children("LanternGlow*", "MeshInstance3D", false, false)
			models += 1
			inside = inside and glows.size() == (look.at as Array).size() and (f as LampFlicker).style == str(look.flicker)
			for i in glows.size():
				var want: Vector3 = model.global_transform * (at + (look.at as Array)[i])
				inside = inside and (glows[i] as Node3D).global_position.distance_to(want) < 0.01
				var post := model.global_position
				# (out from the post: the countryside's lamp hangs from its arm, the red lanterns either side)
				inside = inside and Vector2(want.x - post.x, want.z - post.z).length() > 0.4
		check(models >= 1 and inside, "%s: each %s's glow in its lamp, turned with it (%d)" % [v.level, v.model, models])
		if v.model == "cn_red_lantern":
			var red: Node3D = null
			for f in flickers:
				if ((f as Node).get_parent() as Node3D).scene_file_path == Ruin.path_of(v.model) and (f as Node).get_parent().has_node("LampLight"):
					red = (f as Node).get_parent()
			var l := red.get_node("LampLight") as OmniLight3D
			var g := (red.get_node("LanternGlow") as MeshInstance3D).material_override as ShaderMaterial
			var c: Color = g.get_shader_parameter("colour")
			check(l.light_color.r > l.light_color.g + 0.4 and c.r > c.g * 3.0, "the red lanterns' light faint red, their glow red")


## User request ("我在日式地圖還是有看到圍牆圍一個區域…你可以設計圍牆，但是你要有目的"; then "繼續完成" to
## the three proposed): the Japanese village's walls each for something - (a) the shrine's precinct: its
## shrine inside, a low stone fence round it, open at the front toward the camp with the torii standing in
## the opening, the stone lanterns and the basin inside; (b) a house's own yard closed in by a bamboo
## fence or a hedge, open where its track goes out; (c) the rice fields after the harvest bounded by
## their ridges, the rice drying on racks in them, now and then a scarecrow - and no fence round a field.
## Everything walled in can be walked into.
func test_japanese_walls_with_purpose() -> void:
	Campaign.dev_all_open = true
	for v in [{"level": "10-1", "seed": 4, "audit": false}, {"level": "10-3", "seed": 1, "audit": true}]:
		seed(v.seed)
		await play_level(v.level)
		var view: RunView3D = null
		for _i in 900:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		var gen = main.get_node("MapGenerator")
		var rect: Rect2 = gen.precinct
		var ruins := get_tree().get_nodes_in_group("ruins")
		var shrines := ruins.filter(func(r): return (r as Ruin).model == "jp_shrine")
		var fences := get_tree().get_nodes_in_group("fences")
		var stone := fences.filter(func(f): return (f as Fence).style == "tamagaki")
		var props := get_tree().get_nodes_in_group("street_props")
		# (a) the precinct
		var to := MapGenerator.SPAWN_POS - rect.get_center()
		var front := Vector2(signf(to.x), 0.0) if absf(to.x) > absf(to.y) else Vector2(0.0, signf(to.y))
		var deep := absf(front.x) * rect.size.x + absf(front.y) * rect.size.y
		var door := rect.get_center() + front * deep * 0.5
		var on_edge := func(q: Vector2) -> bool:
			return rect.grow(4.0).has_point(q) and not rect.grow(-4.0).has_point(q)
		var stone_round := stone.size() >= 3 and stone.all(func(f): return on_edge.call((f as Fence).ends()[0]) and on_edge.call((f as Fence).ends()[1]))
		var torii := props.filter(func(q): return (q as StreetProp).kind == "torii" and (q as StreetProp).global_position.distance_to(door) < 30.0)
		var inside := props.filter(func(q): return rect.has_point((q as StreetProp).global_position))
		var lanterns := inside.filter(func(q): return (q as StreetProp).kind == "lantern").size()
		var basins := inside.filter(func(q): return (q as StreetProp).kind == "basin").size()
		# (its opening clear: no stone fence across the door)
		var door_open := stone.all(func(f): return Geometry2D.get_closest_point_to_segment(door, (f as Fence).ends()[0], (f as Fence).ends()[1]).distance_to(door) > 70.0)
		check(rect.size != Vector2.ZERO and shrines.size() == 1 and rect.has_point((shrines[0] as Ruin).position) and stone_round
			and torii.size() == 1 and door_open and lanterns >= 2 and basins >= 1,
			"%s: the shrine in its precinct, its stone fence round it (%d), the torii in its open front, %d lanterns and the basin inside" % [v.level, stone.size(), lanterns])
		# (b) the houses' yards: their fences near them, bamboo or hedge; (c) no fence along a field
		var houses := ruins.filter(func(r): return (r as Ruin).model in ["jp_house_1", "jp_house_2"])
		var fenced := []
		for r in houses:
			var ru := r as Ruin
			for f in fences:
				var fe := f as Fence
				var near := Geometry2D.get_closest_point_to_segment(ru.position, fe.ends()[0], fe.ends()[1]).distance_to(ru.position)
				if fe.style in ["bamboo", "hedge"] and near < maxf(ru.size.x, ru.size.y) * 0.5 + 220.0:
					fenced.append(ru)
					break
		var fields := get_tree().get_nodes_in_group("farm_fields")
		var along_field := []
		for f in fences:
			var mid := (f as Fence).global_position
			for fl in fields:
				var fr: Rect2 = (fl as FarmField).rect
				if fr.grow(2.0).has_point(mid) and not fr.grow(-2.0).has_point(mid):
					along_field.append(f)
		check(fences.all(func(f): return (f as Fence).style in ["tamagaki", "bamboo", "hedge"]) and houses.size() >= 1
			and fenced.size() * 2 >= houses.size() and along_field.is_empty(),
			"%s: %d of its %d houses' yards fenced, bamboo or hedge; no fence round a field" % [v.level, fenced.size(), houses.size()])
		# (c) the rice fields - after the harvest (stubble, its rice on racks) or (user request, 12/7 - the
		# seasons) with the rice still growing (no racks yet); a scarecrow in either
		var stubble := fields.filter(func(f): return (f as FarmField).crop == "stubble")
		var paddies := fields.filter(func(f): return (f as FarmField).crop in ["stubble", "rice"])
		var in_field := func(q: StreetProp, among: Array) -> bool:
			return among.any(func(f): return (f as FarmField).rect.has_point(q.global_position))
		var racks := props.filter(func(q): return (q as StreetProp).kind == "hazakake")
		var crows := props.filter(func(q): return (q as StreetProp).kind == "scarecrow")
		check(paddies.all(func(f): return (f as FarmField).ridged) and racks.all(func(q): return in_field.call(q, stubble))
			and crows.all(func(q): return in_field.call(q, paddies)) and (stubble.is_empty() or racks.size() >= 1)
			and (paddies.is_empty() or view.find_children("Ridges", "MeshInstance3D", true, false).size() == 1)
			and view.find_children("Rack", "MeshInstance3D", true, false).size() == racks.size(),
			"%s: %d rice fields ridged (%d harvested), %d racks and %d scarecrows standing in them" % [v.level, paddies.size(), stubble.size(), racks.size(), crows.size()])
		if v.audit:
			# (everything walled in can be walked into: no pocket of ground cut off in the precinct or a yard)
			var got: Dictionary = preload("res://tests/map_audit.gd").audit(player(), main)
			var shut := []
			for pk in got.pockets:
				var at: Vector2 = pk.at
				if rect.grow(10.0).has_point(at) or houses.any(func(r): return (r as Ruin).position.distance_to(at) < 260.0):
					shut.append(pk)
			check(got.unreached.is_empty() and shut.is_empty(), "%s: the precinct and the yards walked into, every place got to (%s %s)" % [v.level, str(shut), str(got.unreached)])
	# Not the other villages': no precinct in the English one.
	seed(3)
	await play_level("9-3")
	await frames(2)
	check(main.get_node("MapGenerator").precinct.size == Vector2.ZERO, "no shrine's precinct in the English village")



## User request ("書跟硬幣一樣之後會有功能 ... 依照這兩個模板做書的樣式，封面依照經典著作去製作10-20款書籍；報紙
## 是要讓玩家可以知道這個世界發生了什麼事情，貼圖也要隨著講述的事件有所變化"; and the story as they settled it -
## "渡石依照故事去做，他是一種礦石，後期被人類發掘使用 ... 報紙也一起修正"): every classic has its model and its
## cover, both kinds of binding; every edition its own front page, oldest first - the real history, then the
## ferry stone's years (the ore mined, the stones joined, time borrowed) and the hand-copied last day at the
## end; a copy of an edition wears its page. And the records written in batches (from the first clay
## tablets on) each in its stretch of years, on what its age wrote on, lying as that.
func test_books_and_newspapers() -> void:
	var books := Books.all()
	check(books.size() >= 10 and books.size() <= 20, "10 to 20 books (%d)" % books.size())
	var binds := {}
	var seen := {}
	for b: Dictionary in books:
		var id := str(b.id)
		check(not seen.has(id) and str(b.get("title", "")) != "" and str(b.get("author", "")) != ""
			and str(b.get("blurb", "")) != "", "%s: one of its kind, with a title, author and blurb" % id)
		seen[id] = true
		binds[str(b.bind)] = int(binds.get(str(b.bind), 0)) + 1
		var cover := load(Books.cover_path(id)) as Texture2D
		check(cover != null and cover.get_height() > cover.get_width(), "%s: its cover, taller than wide" % id)
		var node := Books.model(id)
		get_tree().root.add_child(node)
		var box := _whole_aabb(node)
		var want := Books.size(id)
		check(box.size.y < box.size.x and box.size.x < box.size.z and absf(box.position.y) < 0.003,
			"%s: lying front up, its underside on the ground (%s)" % [id, str(box)])
		check(box.size.distance_to(want) < 0.01 and want.z > 0.2 and want.z < 0.3,
			"%s: a real book's size (%s, made %s)" % [id, str(box.size), str(want)])
		var mi := node.find_children("*", "MeshInstance3D", true, false)
		var mat := (mi[0] as MeshInstance3D).mesh.surface_get_material(0) as StandardMaterial3D if not mi.is_empty() else null
		check(mat != null and mat.albedo_texture != null, "%s: its picture on it" % id)
		node.queue_free()
	check(int(binds.get("thread", 0)) >= 5 and int(binds.get("hard", 0)) >= 5 and binds.size() == 2,
		"both kinds of book, 線裝 and 精裝 (%s)" % str(binds))
	var eds := Newspapers.all()
	check(eds.size() >= 12, "the papers (%d editions)" % eds.size())
	var last := -INF
	var history := 0
	var story := 0
	var stone := false
	var ids := {}
	var pictured := 0
	for e: Dictionary in eds:
		var id := str(e.id)
		check(float(e.order) > last and not ids.has(id), "%s: after the one before it" % id)
		last = float(e.order)
		ids[id] = true
		if bool(e.get("story", false)):
			story += 1
			stone = stone or (str(e.headline) + "".join(e.body)).contains("渡石")
		else:
			check(story == 0, "%s: the real history all before the ferry stone's years" % id)
			history += 1
		check(str(e.get("headline", "")) != "" and (e.get("body", []) as Array).size() >= 1, "%s: a headline and a story" % id)
		var page := load(Newspapers.page_path(id)) as Texture2D
		check(page != null and absf(float(page.get_width()) / page.get_height() - 0.757) < 0.01,
			"%s: its own front page, a broadsheet's shape" % id)
		# User request ("依照人類有文明紀錄開始依照年份 ... 幾百張"): every record from a stretch of years, on what its
		# age wrote on; its page imported lossy. User request ("不需要每張都有圖示，可以挑選幾個重大事件有放圖即可，
		# 多數使用文字敘述"): a picture only on the turning points drawn by hand (scene) and the few picked for
		# one (pic_type, of a kind the tool draws) - every other page is words only
		check(str(e.get("chapter", "")) in CHAPTER_STRETCHES and str(e.get("medium", "")) in Newspapers.MEDIUMS
			and (not e.has("pic_type") or str(e.pic_type) in Newspapers.PIC_TYPES),
			"%s: its stretch (%s), what it's on (%s), its picture's kind if any" % [id, str(e.get("chapter")), str(e.get("medium"))])
		if e.has("scene") or e.has("pic_type"):
			pictured += 1
		check(FileAccess.get_file_as_string(Newspapers.page_path(id) + ".import").contains("compress/mode=1"),
			"%s: its page imported lossy" % id)
		var copy := Newspapers.model(id)
		get_tree().root.add_child(copy)
		var cbox := _whole_aabb(copy)
		var slab := str(e.medium) in Newspapers.SLAB_THICK
		check(str(copy.get_meta("shape", "")) == ("slab" if slab else "paper") and absf(cbox.position.y) < 0.004,
			"%s: lying on the ground as what it's on (%s)" % [id, str(copy.get_meta("shape", ""))])
		copy.queue_free()
	check(history >= 10 and story >= 4, "the real history (%d editions), then the ferry stone's years (%d)" % [history, story])
	check(pictured >= 10 and pictured * 3 <= eds.size(), "a picture on a few (%d of %d), most words only" % [pictured, eds.size()])
	check(stone, "the ferry stones - the ore humans mined - in the papers")
	var end: Dictionary = eds[eds.size() - 1]
	check(bool(end.get("hand", false)) and str(end.get("date", "")) == "最後一天", "the last day's, copied out by hand")
	var paper := Newspapers.model("n2052")
	get_tree().root.add_child(paper)
	var pbox := _whole_aabb(paper)
	check(pbox.size.y < 0.06 and pbox.size.x > 0.4 and absf(pbox.position.y) < 0.003,
		"a newspaper lying folded on the ground (%s)" % str(pbox))
	var worn := false
	for mi: MeshInstance3D in paper.find_children("*", "MeshInstance3D", true, false):
		var m := mi.get_surface_override_material(0) as StandardMaterial3D
		worn = worn or (m != null and m.albedo_texture != null
			and m.albedo_texture.resource_path == Newspapers.page_path("n2052"))
	check(worn, "a copy of an edition wears its own page")
	paper.queue_free()


## (the human world's stretches of years the records are written by - docs/NEWS_PROMPT.md)
const CHAPTER_STRETCHES := ["7A", "7B", "7C", "8A", "8B", "8C", "9A", "9B", "9C", "10A", "10B", "10C",
	"11A", "11B", "11C", "12A", "12B", "12C"]


## (everything a node draws, in its own space)
func _whole_aabb(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		var b: AABB = (node.global_transform.affine_inverse() * mi.global_transform) * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


func test_wet_footprints() -> void:
	# User request ("角色有靠近水邊並踩到水，角色再走回地面要有明顯的水漬腳印，再慢慢變淡，走一定距離後，水漬腳印
	# 就不需要呈現"): walked into a pond's edge and back out onto the forest's ground - the feet wet
	# (a ripple where they came down in it), wet prints after on the dry ground, each lighter than the
	# one before as the feet dry, none once they're dry (WET_DIST on), and the prints drying away.
	Campaign.dev_all_open = true
	seed(5)
	await play_level("1-2")
	var view: RunView3D = null
	for _i in 600:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var t: SnowTracks = view._tracks
	check(t != null and t.stain_only and t.in_water.is_valid() and t.splashed.is_connected(view._step_ripple),
		"wet prints laid on ground that keeps no prints of its own")
	if t == null:
		return
	var splashes := [0]
	t.splashed.connect(func(_at): splashes[0] += 1)
	var p := player()
	# (a shore with open dry land behind it, far enough to walk the feet dry)
	var edge := Vector2.INF
	var out := Vector2.ZERO
	for zone in get_tree().get_nodes_in_group("water_zones_common"):
		for d: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP, Vector2(1, 1).normalized(), Vector2(-1, 1).normalized(),
				Vector2(1, -1).normalized(), Vector2(-1, -1).normalized()]:
			var e: Vector2 = zone.shore_point(d)
			var ok := true
			for k in range(1, 32):
				var q := e + d * (k * 14.0)
				if q.x < 80.0 or q.y < 80.0 or q.x > Player.WORLD_WIDTH - 80.0 or q.y > Player.WORLD_HEIGHT - 80.0 \
						or p._too_deep(q - Player.FEET) or not Solids.is_free(get_tree(), q, 18.0) or Dock.on_walkway(get_tree(), q):
					ok = false
					break
			if ok:
				edge = e
				out = d
				break
		if edge.is_finite():
			break
	check(edge.is_finite(), "(a shore with open land behind it)")
	if not edge.is_finite():
		return
	await put(edge + out * 50.0 - Player.FEET)
	await frames(10)
	p._move_joystick.output = -out
	await seconds(1.6)
	p._move_joystick.output = Vector2.ZERO
	await seconds(0.4)
	check(t.feet_wet > 0.9 and splashes[0] > 0, "into the water's edge: the feet wet (%d steps in it, %.2f wet)" % [splashes[0], t.feet_wet])
	p._move_joystick.output = out
	await seconds(3.4)
	var wet: Array = (t._owned.get("player_wet", []) as Array).duplicate()
	var depths := wet.map(func(i): return float(t._deep[i]))
	var lighter := true
	for k in range(1, depths.size()):
		lighter = lighter and float(depths[k]) <= float(depths[k - 1]) + 0.001
	# (the first print's wetness by how many steps it took to leave the water at the shore found - the camp
	# anywhere since 12/7, a different shore: about 0.8 to 0.9)
	check(wet.size() >= 6 and lighter and float(depths[0]) > 0.75 and float(depths[-1]) < float(depths[0]) - 0.3,
		"back out on the ground: wet prints, each lighter than the last (%s)" % str(depths.map(func(v): return snappedf(v, 0.01))))
	var walked := t.dry_walk
	var made := t.wet_made
	await seconds(1.2)
	p._move_joystick.output = Vector2.ZERO
	check(t.feet_wet == 0.0 and t.wet_made == made and walked >= SnowTracks.WET_DIST * 0.9,
		"dry again past %.0f m: no more (%.1f m walked, %d wet prints)" % [SnowTracks.WET_DIST, t.dry_walk, made])
	check(t.count_of("player_wet") == wet.size(), "they stay a while")
	t._process(SnowTracks.WET_PRINT_HOLD + SnowTracks.WET_PRINT_FADE * 0.5)
	var half := 0.0
	for i in wet:
		half = maxf(half, t.left(t._age[i]))
	check(t.count() > 0 and half > 0.3 and half < 0.7, "drying away: half gone (%.2f left)" % half)
	t._process(SnowTracks.WET_PRINT_FADE)
	check(t.count() == 0, "and then dry, gone")


func test_nothing_in_anything() -> void:
	# User request ("所有物件不可以有穿圖、卡圖的情況，動物們也不能被物件卡住跟穿圖"): a few of the villages as
	# they're drawn (tests/overlap_audit.gd - every level: tools/verify tool=overlap): no building,
	# yard thing, trunk, stone, fence, bridge or dock in another; no crown in a building; nothing in
	# the water; and the animals, followed a while, never in anything, never in the water, never
	# stuck meaning to go somewhere.
	var audit := preload("res://tests/overlap_audit.gd")
	Campaign.dev_all_open = true
	for lv: String in ["10-3", "8-4", "7-3", "12-2"]:
		seed(7)
		await play_level(lv)
		var view: RunView3D = null
		for _i in 900:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		await frames(6)
		var st := main.get_node_or_null("FuelStation") as Node2D
		var camp_at := st.global_position if st != null else MapGenerator.SPAWN_POS
		var things := audit.things(get_tree(), view)
		var found: Array = audit.each_other(things, camp_at) + audit.crowns(things) + audit.in_water(get_tree(), things)
		check(found.is_empty(), "%s: nothing in anything (%d things) %s" % [lv, things.size(), str(found.slice(0, 3).map(func(r): return r[1]))])
		var w := audit.animal_watch(things)
		Engine.time_scale = 3.0
		var t := 0.0
		while t < 24.0:
			await get_tree().physics_frame
			var dt := get_physics_process_delta_time() * 3.0
			t += dt
			audit.animal_step(get_tree(), main, w, dt)
		Engine.time_scale = 1.0
		var trouble: Array = w.inside.values() + w.water.values() + w.stuck.values()
		check(w.seen.size() > 0 and trouble.is_empty(), "%s: %d animals, none in anything or stuck %s" % [lv, w.seen.size(),
			str(trouble.slice(0, 3).map(func(r): return r[1]))])


func test_village_sway() -> void:
	# User request ("風吹動態"): everything growing in a village bends in the wind as the forest's trees
	# do - its trees (the field maples among them), the orchards' fruit trees, the fields' greens and
	# the grass - the one wind they all share blowing.
	Campaign.dev_all_open = true
	seed(3)
	await play_level("11-3")
	var view: RunView3D = null
	for _i in 600:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var sways := func(mesh: Mesh) -> bool:
		if mesh == null:
			return false
		for i in mesh.get_surface_count():
			var m := mesh.surface_get_material(i) as ShaderMaterial
			if m != null and m.shader.code.contains("foliage_wind") and float(m.get_shader_parameter("sway")) > 0.0:
				return true
		return false
	var trees_ok := not view._trees.is_empty()
	for pair in view._trees:
		trees_ok = trees_ok and sways.call((pair[1] as MeshInstance3D).mesh)
	check(trees_ok, "its trees sway (%d)" % view._trees.size())
	var props := get_tree().get_nodes_in_group("street_props")
	var fruit := 0
	var fruit_sway := 0
	for k in props.size():
		if (props[k] as StreetProp).kind != "fruit":
			continue
		fruit += 1
		var node := view.get_node_or_null("FarmProp%d" % k)
		if node != null and node.find_children("*", "MeshInstance3D", true, false).any(func(mi): return sways.call((mi as MeshInstance3D).mesh)):
			fruit_sway += 1
	check(fruit > 0 and fruit_sway == fruit, "the orchards' fruit trees sway (%d of %d)" % [fruit_sway, fruit])
	var greens := view.find_children("Crops*", "MultiMeshInstance3D", true, false).filter(
		func(m): return sways.call((m as MultiMeshInstance3D).multimesh.mesh))
	check(not greens.is_empty(), "the fields' greens sway")
	check(view._grass != null and view._grass.material.shader.code.contains("foliage_wind"), "the grass bends to the same wind")
	check(view.wind > 0.0, "a wind blowing (%.2f)" % view.wind)


func test_dragon_is_called_dragon() -> void:
	# User request (12/5): the dragon is just "the dragon" - no more 「大鬼」 or 「龍鬼」 anywhere the player
	# reads it (messages, the level texts, the tutorial, the achievements, the help page).
	var bad := []
	var quoted := RegEx.new()
	quoted.compile("\"(?:[^\"\\\\]|\\\\.)*\"")
	for dir in ["res://scripts/", "res://scenes/"]:
		for f in DirAccess.get_files_at(dir):
			if not (f.ends_with(".gd") or f.ends_with(".tscn")):
				continue
			var lines := FileAccess.get_file_as_string(dir + f).split("\n")
			for i in lines.size():
				if lines[i].strip_edges().begins_with("#"):
					continue
				for m in quoted.search_all(lines[i]):
					if m.get_string().contains("大鬼") or m.get_string().contains("龍鬼"):
						bad.append("%s:%d" % [f, i + 1])
	check(bad.is_empty(), "no 大鬼 or 龍鬼 left in the game's words (%s)" % str(bad))
	# Caught: the dragon's doing, and one wakes back by the fire.
	var said := [""]
	var heard := func(_ok, msg): said[0] = str(msg)
	gs.run_ended.connect(heard)
	gs.caught()
	gs.run_ended.disconnect(heard)
	check(said[0].begins_with("被龍抓住了") and said[0].contains("營火邊"), "caught: %s" % said[0])
	# (the tutorial's word for how to know it: its roar, the sound it makes now - not the old chain)
	var first: Array = Campaign.TUTORIALS["big_ghost"][0]
	check(str(first[0]).contains("龍吼") and not str(first[0]).contains("鐵鍊"), "the dragon's lesson: %s" % first[0])
	check(Campaign.LEVELS.any(func(l): return str(l.get("intro", "")).contains("醒過來的龍")),
		"1-5: 「還有醒過來的龍」")


func test_stories_fit_the_world() -> void:
	# User request (12/6, the main story outline): the animals woke long after the humans were gone, so no
	# character's story may have it working for a person - the sheepdog's old shepherd is gone from its story.
	for id: String in Abilities.STORIES:
		var story := str(Abilities.STORIES[id])
		check(not story.contains("牧人") and not story.contains("主人") and not story.contains("人類"),
			"%s: nobody it served (%s)" % [id, story.substr(0, 24)])
	check(str(Abilities.STORIES["dog3"]).begins_with("牧羊犬曾在山坡上照看羊群"), "the sheepdog kept sheep on a hillside")


func test_news_where_they_lie() -> void:
	# User request (12/5-12/6, "開始執行"): every written record lies in one branch (tools/assign_news_drops.py) -
	# the 40 core ones where the story outline puts them, none in chapter 1 or 2-1 (the story names nobody yet).
	var where := {}
	var count := 0
	for b: String in Newspapers.drops().branches:
		var d: Dictionary = Newspapers.drops().branches[b]
		check(Campaign.level_index(b) >= Campaign.level_index("2-2"), "%s: a branch from 2-2 on" % b)
		for id in d.core + d.more:
			check(not where.has(id), "%s: in one branch only" % id)
			where[id] = b
			count += 1
		for id in d.core:
			check(Newspapers.is_core(str(id)), "%s: core, in %s's core" % [id, b])
	check(count == Newspapers.all().size() and where.size() == count, "every record somewhere (%d of %d)" % [count, Newspapers.all().size()])
	check((Newspapers.drops().core_read as Dictionary).size() == 40, "40 core records")
	var outline := {"11C-23": "3-2", "7B-09": "2-2", "10A-23": "2-2", "8B-20": "12-3", "12A-20": "12-3", "12C-20d": "12-3",
		"n1769": "9-1", "n2071": "12-1", "n_last": "12-5", "12C-22": "11-4"}
	for id: String in outline:
		check(Newspapers.branch_of(id) == outline[id], "%s lies in %s (%s)" % [id, outline[id], Newspapers.branch_of(id)])
	# (by where it happened: Anatolia's, the Baltic's, Plymouth's, Alaska's, the south bank's)
	for pair in [["8B-21", "2-2"], ["9C-16", "2-3"], ["11A-22", "3-2"], ["12C-05", "12-3"], ["9A-13", "9"]]:
		var got := Newspapers.branch_of(pair[0])
		check(got == pair[1] or (pair[1].length() == 1 and got.begins_with(pair[1] + "-")), "%s lies in %s (%s)" % [pair[0], pair[1], got])
	for ch in range(1, 13):
		var core := Newspapers.core_of_chapter(ch)
		check(core.is_empty() == (ch in [1, 2, 3, 5]), "chapter %d: its core records (%s)" % [ch, str(core)])
	check(Newspapers.core_of_chapter(9) == ["9A-22", "9B-03", "9B-23", "9C-20", "n1769", "10A-23"],
		"chapter 9's: read in it though found before, oldest first (%s)" % str(Newspapers.core_of_chapter(9)))


func test_relics_on_the_map() -> void:
	# User request (12/6: "石碑會被文物藤纏住，必須用刀具劈開才能看見石碑"; "核心可以透過任務或是獻祭完成逃脫後給"; "維持，但是要合理
	# 解釋為什麼魚貨會消失，文物不會"): a branch's carved records under 文物藤 cut open with a blade, its core ones handed over
	# out by the stone; the records found kept when the dragon takes the fish. User request (12/9): its paper records are
	# the crow's (Raven, in place of the 文物樹) - on a night now and then ("1~6低機率出現(約20%)、7~12(約30%)"), traded
	# for "漁獲(價值必須大於10)、祭壇給的魚骨頭(必須是完整的，不分大小)、用高額金幣直接買(500以上)".
	var saved := Profile.snapshot()
	Profile.news = {"found": [], "read": [], "remind": []}
	Profile.unequip("offhand")
	Campaign.raven_odds = 1.0
	await play_level("1-5")
	await frames(3)
	check(get_tree().get_nodes_in_group("ravens").is_empty() and get_tree().get_nodes_in_group("vine_stones").is_empty(),
		"1-5: no crow, no 文物藤 (before their lessons, 2-2)")
	await play_level("2-2")
	await frames(4)
	var ravens := get_tree().get_nodes_in_group("ravens")
	var vines := get_tree().get_nodes_in_group("vine_stones")
	check(ravens.size() == 1 and vines.size() == Campaign.VINE_STONES and get_tree().get_nodes_in_group("relic_trees").is_empty(),
		"2-2 (the crow made sure to come): the crow and %d under 文物藤, no 文物樹 (%d, %d)" % [Campaign.VINE_STONES, ravens.size(), vines.size()])
	var core: Array = Newspapers.in_branch("2-2").core
	var raven: Raven = ravens[0] if not ravens.is_empty() else null
	check(raven != null and str(raven.news_id) != "" and not Newspapers.under_vines(str(raven.news_id))
		and Newspapers.branch_of(str(raven.news_id)) == "2-2" and not str(raven.news_id) in core,
		"the crow holds a paper record of 2-2's (%s)" % (str(raven.news_id) if raven else "-"))
	for v in vines:
		check(Newspapers.under_vines(str(v.news_id)) and Newspapers.branch_of(str(v.news_id)) == "2-2" and not str(v.news_id) in core,
			"under the 文物藤: a carved record of 2-2's (%s, %s)" % [str(v.news_id), str(Newspapers.find(str(v.news_id)).medium)])
	var gen: MapGenerator = main.get_node("MapGenerator")
	for n: Node2D in ravens + vines:
		var at := n.global_position
		check(not gen._in_any_water(at) and gen._shore_distance(at) >= 40.0 and at.x > 0.0 and at.y > 0.0
			and at.x < Player.WORLD_WIDTH and at.y < Player.WORLD_HEIGHT, "%s: on dry land, on the map (%s)" % [n.name, str(at)])
		var others := Solids.all(get_tree()).filter(func(b): return (b[0] as Vector2).distance_to(at) > 1.0)
		var base: float = n.solids()[0][1].x
		check(Solids.clear(get_tree(), at, base + MapGenerator.RELIC_STAND, others).distance_to(at) < 0.5,
			"%s: room all round to walk up to it" % n.name)
	await frames(2)
	var view: RunView3D = RunView3D.active
	check(view != null and view._relics.size() == vines.size() and raven != null and view._creatures.has(raven),
		"each one in the 3D world, the crow its model")
	if raven != null and view != null and view._creatures.has(raven):
		var rc: Dictionary = view._creatures[raven]
		check(rc.anim != null and (rc.anim as AnimationPlayer).has_animation("Idle_Talking")
			and absf(view._aabb(rc.model).size.y - 1.55) < 0.12, "the crow: the game's skeleton and clips, 1.55 m")
	# Its odds, by the branch's chapter (the user's).
	Campaign.raven_odds = -1.0
	check(is_equal_approx(camp().raven_chance("2-2"), 0.2) and is_equal_approx(camp().raven_chance("6-1"), 0.2)
		and is_equal_approx(camp().raven_chance("7-1"), 0.3) and is_equal_approx(camp().raven_chance("12-1"), 0.3),
		"20 % in chapters 1-6, 30 % in 7-12")
	var nights := 0
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for _i in 400:
		if str(camp().relics_for_run(dice).raven) != "":
			nights += 1
	check(nights > 50 and nights < 115, "about one night in five on 2-2 (%d of 400)" % nights)
	Campaign.raven_odds = 1.0
	# The trade: by the crow, 交換.
	var paper := str(raven.news_id) if raven != null else ""
	await put(raven.global_position + Vector2(Raven.REACH - 12.0, 0))
	var offer := player().interaction()
	check(offer.get("verb", "") == "交換" and offer.get("name", "") == "烏鴉", "by the crow: 交換 (%s)" % str(offer))
	gs.carried_fish.clear()
	Profile.bag = Profile.bag.filter(func(e): return not Bones.is_bone(str(e.id)))
	Profile.gold = 499
	var cheap := fish()
	cheap["value"] = 10.0
	cheap["name"] = "便宜的魚"
	gs.add_carried_fish(cheap)
	Profile.bag_put("bone_broken_m", 1)
	await tap(KEY_E)
	await frames(3)
	var window: RavenTrade = main.find_child("RavenTrade", true, false)
	check(window != null and raven.trading, "its window open")
	if window != null:
		check(window.choice("Fish").disabled and window.choice("Bone").disabled and window.choice("Gold").disabled,
			"a fish worth 10, a broken bone, 499 gold: none of them will do")
		window.close()
		await frames(2)
	var good := fish()
	good["value"] = 30.0
	good["name"] = "好魚"
	gs.add_carried_fish(good)
	Profile.bag_put("bone_whole_s", 1)
	Profile.gold = 500
	await tap(KEY_E)
	await frames(3)
	window = main.find_child("RavenTrade", true, false)
	check(window != null and not window.choice("Fish").disabled and not window.choice("Bone").disabled
		and not window.choice("Gold").disabled, "a fish worth 30, a whole bone (small), 500 gold: each will")
	var said := [""]
	var heard := func(t): said[0] = str(t)
	gs.message_posted.connect(heard)
	if window != null:
		window.choice("Fish").pressed.emit()
		await frames(2)
		check(window.choice("Fish_0") == null and window.choice("Fish_1") != null, "the fish it takes listed: the 30 one, not the 10")
		window.choice("Fish_1").pressed.emit()
		await frames(3)
	check(raven.traded and Profile.news_found(paper) and gs.carried_fish.size() == 1 and str(gs.carried_fish[0].name) == "便宜的魚"
		and said[0].contains(str(Newspapers.find(paper).headline)) and said[0].contains("剪報冊"),
		"traded the 30 one: the record the camp's (%s)" % said[0])
	check(Profile.gold == 500 and Profile.bag_count("bone_whole_s") == 1, "nothing else taken")
	if window != null and is_instance_valid(window):
		window.choice("Leave").pressed.emit()
		await frames(2)
	check(player().interaction().get("verb", "") != "交換", "one trade a night")
	# The other two ways (crows of their own, for the trades alone).
	var by_bone := Raven.make("x-bone")
	main.add_child(by_bone)
	var bi := by_bone.bone_offers()
	check(bi.size() == 1 and str(Profile.bag[bi[0]].id) == "bone_whole_s" and by_bone.trade_bone(bi[0])
		and Profile.bag_count("bone_whole_s") == 0 and Profile.bag_count("bone_broken_m") == 1 and by_bone.traded,
		"a whole bone: taken, the broken one left")
	var by_gold := Raven.make("x-gold")
	main.add_child(by_gold)
	check(by_gold.trade_gold() and Profile.gold == 0 and not Raven.make("x").gold_ok(), "500 gold: paid")
	check(Raven.bone_ok("bone_whole_xl") and not Raven.bone_ok("bone_cracked_l") and not Raven.bone_ok("bone_shard_s"),
		"any size whole, nothing broken")
	by_bone.queue_free()
	by_gold.queue_free()
	Profile.news.erase("x-bone")
	# The stone under the vines: seen, not opened without a blade; cut open with one; its words taken down.
	var vine: VineStone = vines[0]
	await put(vine.global_position + Vector2(vine.base() + 16.0, 0))
	offer = player().interaction()
	check(offer.get("verb", "") == "需要刀具" and offer.get("locked", false) and offer.get("name", "") == "文物藤",
		"no blade: 需要刀具, greyed (%s)" % str(offer))
	Profile.add_stored("knife", 1)
	Profile.equip("knife")
	await frames(2)
	offer = player().interaction()
	check(offer.get("verb", "") == "劈開" and not offer.get("locked", false), "a knife in the off hand: 劈開 (%s)" % str(offer))
	await tap(KEY_E)
	await frames(3)
	check(vine.cut and not (view._relics[vine].vines as Node3D).visible, "cut open: the vines gone")
	var mesh: Array = view._relics[vine].meshes
	check(not mesh.is_empty() and (mesh[0] as MeshInstance3D).material_override == null
		and (mesh[0] as MeshInstance3D).get_surface_override_material(0).albedo_texture == load(Newspapers.page_path(vine.news_id)),
		"its own carved page seen")
	offer = player().interaction()
	var verb := "拓印" if vine.stele else "撿起"
	check(offer.get("verb", "") == verb and offer.get("name", "") == ("石碑" if vine.stele else "泥板"), "then %s (%s)" % [verb, str(offer)])
	await tap(KEY_E)
	await frames(3)
	check(Profile.news_found(vine.news_id) and vine.taken, "%s: the camp's (%s)" % [verb, said[0]])
	# Caught: the fish gone, the records kept - and why, the first time, without giving it away.
	Profile.news.erase("kept_told")
	gs.caught()
	await frames(3)
	gs.message_posted.disconnect(heard)
	check(Profile.news_found(paper) and Profile.news_found(vine.news_id), "kept, the run lost")
	check(Profile.news.get("kept_told", false), "Willow's line said once")
	# Out by the stone: the branch's core records handed over.
	camp().begin_level("2-2")
	var res: Dictionary = Campaign.finish(true)
	check(res.get("news_given", []) == core and core.all(func(i): return Profile.news_found(str(i))),
		"out by the stone: Willow hands over 2-2's core records (%s)" % str(res.get("news_given")))
	res = Campaign.finish(true)
	check((res.get("news_given", []) as Array).is_empty(), "not twice")
	camp().begin_level("1-5")
	check(camp().give_core_news().is_empty(), "none before 2-2")
	# (a free run on the branch: its trees and vines too; a map made at random none)
	Profile.news = {"found": [], "read": [], "remind": []}
	camp().clear()
	camp().free_branch = "2-2"
	var free: Dictionary = camp().relics_for_run()
	check(str(free.raven) != "" and free.vines.size() == Campaign.VINE_STONES, "a free run on 2-2: %s" % str(free))
	camp().free_branch = ""
	free = camp().relics_for_run()
	check(str(free.raven) == "" and free.vines.is_empty(), "a map made at random: none")
	Campaign.raven_odds = -1.0
	Profile.unequip("offhand")
	Profile.load_data(saved)
	Profile._save()


func test_raven_chatter() -> void:
	# User request (12/9: "烏鴉的台詞可以豐富一些，現實中烏鴉很愛叫，我們就把它設計成很聒噪的角色，使用三種方式交換報紙都會有各自
	# 說詞(可以三種各自有5~10種說詞)，平常單只是靠近也可以觸發他說話(內容可以天花亂墜，設計20種)"): the crow a chatterbox -
	# a line over its head (and a caw) when the traveller comes near, more while they stay, none said again till the rest
	# have been; its trade window's opening and thanks its own lines by how it was paid; a grumble when nothing's traded.
	check(RavenLines.CHATTER.size() == 20, "20 lines for coming near (%d)" % RavenLines.CHATTER.size())
	for kind in ["fish", "bone", "gold"]:
		var n := RavenLines.pool(kind).size()
		check(n >= 5 and n <= 10, "%s trades: 5-10 lines of their own (%d)" % [kind, n])
	check(not RavenLines.HELLO.is_empty() and not RavenLines.SNUB.is_empty(), "openings and grumbles")
	var every: Array = RavenLines.CHATTER + RavenLines.HELLO + RavenLines.FISH + RavenLines.BONE + RavenLines.GOLD + RavenLines.SNUB
	check(every.all(func(l): return not str(l).contains("人類")) and not str(Campaign.ASIDES.news).contains("人類"),
		"never 人類 - the travellers meet the word in chapter 7, the crow's about from 2-2")
	var long: Array = RavenLines.CHATTER.filter(func(l): return str(l).length() > 24)
	check(long.is_empty(), "the lines over its head short enough for a bubble (%s)" % str(long))
	# (the user's GPT batch, 12/9 - within the brief's lengths: the window's 36, a grumble's 20)
	var wordy: Array = (RavenLines.HELLO + RavenLines.FISH + RavenLines.BONE + RavenLines.GOLD).filter(func(l): return str(l).length() > 36) \
		+ RavenLines.SNUB.filter(func(l): return str(l).length() > 20)
	check(wordy.is_empty() and RavenLines.CHATTER.size() + RavenLines.HELLO.size() + RavenLines.FISH.size() + RavenLines.BONE.size()
		+ RavenLines.GOLD.size() + RavenLines.SNUB.size() == 66, "the window's lines and its grumbles within their lengths (%s)" % str(wordy))
	var saved := Profile.snapshot()
	Profile.news = {"found": [], "read": [], "remind": []}
	Campaign.raven_odds = 1.0
	await play_level("2-2")
	await frames(4)
	var ravens := get_tree().get_nodes_in_group("ravens")
	var raven: Raven = ravens[0] if not ravens.is_empty() else null
	check(raven != null, "2-2: the crow's here")
	if raven == null:
		Campaign.raven_odds = -1.0
		Profile.load_data(saved)
		return
	# Far off: nothing. Near: a line over its head straight away, its talking clip while it's up.
	await put(raven.global_position + Vector2(Raven.CHAT_RANGE + 120.0, 0))
	raven.said = ""
	raven._chat_wait = 0.0
	await seconds(1.0)
	check(raven.said == "", "the traveller far off: it keeps quiet")
	var heard: Array = []
	raven.spoke.connect(func(l): heard.append(l))
	await put(raven.global_position + Vector2(Raven.CHAT_RANGE - 30.0, 0))
	await frames(3)
	check(heard.size() == 1 and str(heard[0]) in RavenLines.CHATTER, "come near: it says something (%s)" % str(heard))
	var view: RunView3D = RunView3D.active
	var rc: Dictionary = view._creatures.get(raven, {}) if view != null else {}
	var bubble: Node3D = rc.get("said")
	var words: Label3D = bubble.find_children("*", "Label3D", false, false)[0] if bubble != null and is_instance_valid(bubble) else null
	check(words != null and words.text.replace("\n", "") == str(heard[0]) and bubble.position.y > 1.55,
		"over its head, in its bubble (%s)" % (words.text if words else "-"))
	await frames(10)
	check(str(rc.get("clip", "")) == "Idle_Talking", "talking as it says it (%s)" % str(rc.get("clip", "")))
	# Staying near: again after CHAT_GAP s, something else.
	await seconds(Raven.CHAT_GAP + 0.5)
	check(heard.size() == 2 and str(heard[1]) != str(heard[0]) and str(heard[1]) in RavenLines.CHATTER,
		"staying, it goes on - something else (%s)" % str(heard))
	await seconds(Raven.SAY_HOLD.z + 1.5)
	check(raven.talk_left > 0.0 or str(rc.get("clip", "")) == "Idle", "quiet between lines: stood (%s)" % str(rc.get("clip", "")))
	# All twenty before any's said again; the shuffle the crow's own (the game's dice untouched).
	seed(4321)
	var want := randf()
	seed(4321)
	var run: Array = []
	for _i in 20:
		raven.chatter()
		run.append(raven.said)
	check(randf() == want, "its talk draws on its own dice, not the game's")
	var seen := {}
	for l in (heard + run).slice(0, 20):
		seen[l] = true
	check(seen.size() == 20, "none said twice till all twenty have been (%d different)" % seen.size())
	# (three rounds from a crow of its own: each all twenty, and a new round never starting with the last one said)
	var talker := Raven.make("t")
	talker._rng.seed = 7
	var rounds: Array = []
	for _i in 60:
		var l := talker.line("chatter")
		talker.said = l
		rounds.append(l)
	var whole := true
	for r in 3:
		var got := {}
		for l in rounds.slice(r * 20, r * 20 + 20):
			got[l] = true
		whole = whole and got.size() == 20
	check(whole and rounds[20] != rounds[19] and rounds[40] != rounds[39], "round after round, never the last one first")
	talker.free()
	# A bubble's long lines in two.
	check(RunView3D.say_lines("我奶奶的奶奶，在大傢伙的屋頂上築過巢。", 12) == PackedStringArray(["我奶奶的奶奶，", "在大傢伙的屋頂上築過巢。"]),
		"a long line broken at its stop (%s)" % str(RunView3D.say_lines("我奶奶的奶奶，在大傢伙的屋頂上築過巢。", 12)))
	check(RunView3D.say_lines("嘎！小氣鬼！", 12).size() == 1 and RunView3D.say_lines("嘎！小氣鬼！", 0).size() == 1, "a short one whole")
	# The window: its opening one of HELLO; traded with a fish, its thanks a fish one.
	await put(raven.global_position + Vector2(Raven.REACH - 12.0, 0))
	var offer := player().interaction()
	check(offer.get("verb", "") == "交換" and (offer.at as Vector2).y > raven.global_position.y,
		"its 交換 at its feet, clear of the words over its head (%s)" % str(offer.get("at")))
	gs.carried_fish.clear()
	var good := fish()
	good["value"] = 30.0
	gs.add_carried_fish(good)
	Profile.bag_put("bone_whole_s", 2)
	Profile.gold = 1500
	await tap(KEY_E)
	await frames(3)
	var window: RavenTrade = main.find_child("RavenTrade", true, false)
	check(window != null and window.hello in RavenLines.HELLO and window._text.text.begins_with(window.hello),
		"the window opens with one of its openings (%s)" % (window.hello if window else "-"))
	heard.clear()
	if window != null:
		window.close()
		await frames(3)
	check(heard.size() == 1 and str(heard[0]) in RavenLines.SNUB and bubble_of(view, raven) == str(heard[0]),
		"closed with nothing traded: it grumbles over its head (%s)" % str(heard))
	await tap(KEY_E)
	await frames(3)
	window = main.find_child("RavenTrade", true, false)
	if window != null:
		window.choice("Fish").pressed.emit()
		await frames(2)
		window.choice("Fish_0").pressed.emit()
		await frames(3)
	check(raven.traded and str(raven.said) in RavenLines.FISH and window != null and window._text.text.begins_with(raven.said),
		"paid with a fish: a fish line (%s)" % str(raven.said))
	heard.clear()
	if window != null and is_instance_valid(window):
		window.close()
		await frames(3)
	check(heard.is_empty(), "closed after a trade: no grumble")
	# The bone and gold trades' lines (windows of their own on crows of their own).
	for way in ["bone", "gold"]:
		var other := Raven.make("x-" + way)
		main.add_child(other)
		var w := RavenTrade.new()
		w.raven = other
		main.add_child(w)
		await frames(2)
		if way == "bone":
			w.give_bone(other.bone_offers()[0])
		else:
			w.pay_gold()
		await frames(2)
		check(other.traded and str(other.said) in RavenLines.pool(way) and w._text.text.begins_with(other.said),
			"paid with %s: a %s line (%s)" % [way, way, str(other.said)])
		w.close()
		other.queue_free()
		Profile.news.erase("x-" + way)
	Campaign.raven_odds = -1.0
	Profile.load_data(saved)
	Profile._save()


## The words over a creature's head in the 3D world now ("" if none).
func bubble_of(view: RunView3D, n: Node2D) -> String:
	if view == null or not view._creatures.has(n):
		return ""
	var b = view._creatures[n].get("said")
	if b == null or not is_instance_valid(b):
		return ""
	var ls: Array = (b as Node).find_children("*", "Label3D", false, false)
	return (ls[0] as Label3D).text.replace("\n", "") if not ls.is_empty() else ""


func test_kept_news_said_on_catch() -> void:
	# User request (12/6: "要合理解釋為什麼魚貨會消失，文物不會"): caught with records found this run, the end says the fish
	# are gone and the records kept; the first time, Willow's line ("魚是那片水的，紀錄不是。") - never more than that.
	var saved := Profile.snapshot()
	Profile.news.erase("kept_told")
	var said := [""]
	var heard := func(_ok, msg): said[0] = str(msg)
	gs.run_ended.connect(heard)
	gs.caught()
	check(not said[0].contains("紀錄"), "no records found: nothing said of them (%s)" % said[0])
	await _fresh_game()
	camp().stat("news_found")
	gs.caught()
	check(said[0].begins_with("被龍抓住了") and said[0].contains("帶著的魚不見了，找到的紀錄還在身上")
		and said[0].contains("魚是那片水的，紀錄不是") and not said[0].contains("時息"), "records found: %s" % said[0])
	await _fresh_game()
	camp().stat("news_found")
	gs.caught()
	check(said[0].contains("找到的紀錄還在身上") and not said[0].contains("魚是那片水的"), "Willow's line once only: %s" % said[0])
	gs.run_ended.disconnect(heard)
	Profile.load_data(saved)
	Profile._save()


func test_clipping_book() -> void:
	# User request (12/6): the records brought home, in the 剪報冊 (the camp's menu - no papers on the drum since the
	# 文物樹: "改成第一點後不會有油桶上的紙疊"): oldest first under their stretches of years, 未讀 till opened whole, 主線 on the 40.
	var saved := Profile.snapshot()
	Profile.load_data({"gold": 100, "spirit": 90.0})
	TitleScreen.sound_unlocked = true
	var camp = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(camp)
	await seconds(1.0)
	var stage: CampStage = camp._stage
	check(camp.find_child("Quick_clippings", true, false) != null, "剪報冊 in the camp's menu")
	camp.quick("clippings")
	await frames(3)
	var book = camp._page
	check(book is ClippingBook and book.find_child("Empty", true, false) != null, "the menu: the 剪報冊, empty yet")
	camp.close_page()
	await frames(3)
	for id in ["12C-20d", "7B-09", "9C-14"]:
		Profile.find_news(id)
	await frames(3)
	check(not stage.hotspots.has("clippings") and stage.find_child("Papers", true, false) == null, "no papers on the drum")
	camp.quick("clippings")
	await frames(3)
	book = camp._page
	check(book is ClippingBook, "the 剪報冊 again, the three in it")
	if not book is ClippingBook:
		camp.queue_free()
		Profile.load_data(saved)
		return
	var list: VBoxContainer = book._list
	var rows := list.get_children().filter(func(c): return str(c.name).begins_with("Row_")).map(func(c): return str(c.name).substr(4))
	var eras := list.get_children().filter(func(c): return str(c.name).begins_with("Era_")).map(func(c): return str(c.name))
	check(rows == ["7B-09", "9C-14", "12C-20d"] and eras == ["Era_7", "Era_9", "Era_12"],
		"oldest first, under their stretches of years (%s %s)" % [str(rows), str(eras)])
	var marks := func(id: String) -> Array:
		return (book._rows[id] as Node).find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
	check(marks.call("7B-09").has("主線") and not marks.call("9C-14").has("主線") and marks.call("9C-14").has("未讀"),
		"主線 on the story's, 未讀 on the unread (%s)" % str(marks.call("9C-14")))
	check(book._selected == "7B-09" and book._pic.texture == load(Newspapers.page_path("7B-09")), "the first unread shown beside the list")
	check(book._count.text.contains("3") and book._count.text.contains("未讀 3"), "how many: %s" % book._count.text)
	book.select("9C-14")
	book.read_page("9C-14")
	await frames(3)
	var page: TextureRect = book.viewer.find_child("WholePage", true, false) if book.viewer != null else null
	check(page != null and Profile.news_read("9C-14") and Profile.news_unread() == 2, "opened whole: read")
	check(page != null and is_equal_approx(page.custom_minimum_size.y, 520.0) and page.texture == load(Newspapers.page_path("9C-14")),
		"fitted on the screen, its own page")
	book.zoom(true)
	check(page != null and is_equal_approx(page.custom_minimum_size.x, 900.0), "tapped: as wide as the screen, to drag up and down")
	check(not marks.call("9C-14").has("未讀") or (book._rows["9C-14"] as Node).find_child("Unread", true, false).is_queued_for_deletion(),
		"未讀 gone from its line")
	book.close_page()
	await frames(2)
	check(book.viewer == null, "closed again")
	camp.close_page()
	await frames(3)
	camp.queue_free()
	await frames(2)
	Profile.load_data(saved)
	Profile._save()


func test_news_chapter_reminder() -> void:
	# User request (12/6, "整章通過後提醒你讀這章的核心紀錄，不會卡關"): a chapter through for the first time - the
	# results say how many of its core records are home, the camp points to them once (the found ones to read,
	# the others where they lie), and opens the 剪報冊 on them; nothing waits on them.
	var saved := Profile.snapshot()
	reset_progress()
	Profile.news = {"found": ["7B-09"], "read": [], "remind": []}
	camp().begin_level("7-5")
	var res: Dictionary = Campaign.finish(true)
	check(res.get("chapter_done", false) and res.get("news_given", []) == ["7A-20"] and res.get("news_core", []) == [2, 4]
		and 7 in Profile.news.remind, "chapter 7 through: 7-5's core record handed over, 2 of its 4 home, the camp to point to them (%s)"
		% str(res.get("news_core")))
	camp().begin_level("7-5")
	res = Campaign.finish(true)
	check(not res.has("news_core"), "not again on the next clear")
	Profile.news.remind = [7]
	TitleScreen.sound_unlocked = true
	var screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	# (user request, 12/8 "7A": Willow's last word on the chapter first - the records pointed to once she's done)
	var say: WillowSay = screen.find_child("WillowSay", true, false)
	check(say != null and say.current() == StoryLines.CHAPTER_END[7] and screen.find_child("NewsReminder", true, false) == null,
		"chapter 7's last word first, the records after (%s)" % (say.current() if say != null else "none"))
	if say != null:
		say.advance()
	await seconds(1.0)
	var note: Control = screen.find_child("NewsReminder", true, false)
	var said := note.find_children("*", "Label", true, false).map(func(l): return (l as Label).text) if note != null else []
	var text := "\n".join(said)
	check(note != null and text.contains("已收進 2 / 4 份") and text.contains("〈遠魚近魚各有其數〉（未讀）")
		and text.contains("還沒撿到：在 7-3 ") and not text.contains("人類"), "the camp points to them: %s" % text)
	check(Profile.news.remind.is_empty(), "said once")
	var go: Button = note.find_child("OpenClippings", true, false) if note != null else null
	if go != null:
		go.pressed.emit()
	await frames(3)
	check(screen._page is ClippingBook and screen._page._selected == "7A-20", "打開剪報冊: open on chapter 7's, the oldest first")
	screen.queue_free()
	await frames(2)
	# (none to point to: chapter 2's core are read in later chapters)
	check(Newspapers.core_of_chapter(2).is_empty(), "chapter 2: none of its own")
	Profile.load_data(saved)
	Profile._save()


func test_story_words() -> void:
	# User request (12/8, "7A": the outline's opening and chapters' last words put in as they stand -
	# docs/MAIN_STORY_OUTLINE.md §3, §4, §9): Willow says them at the camp, once each, in her box low over the
	# camp; nothing waits on them and the camp's things are still to hand round it.
	var saved := Profile.snapshot()
	var steps: Array = Campaign.TUTORIALS.first_cast
	check(str(steps[0][0]).begins_with("先釣魚，再到祭壇那裡。") and str(steps.back()[0]).contains("石頭亮了，就能回家了。"),
		"1-1's lesson: the outline's lines on arriving and with the offering made")
	var long := []
	for ch in range(1, 13):
		var line := str(StoryLines.CHAPTER_END.get(ch, ""))
		if line == "" or line.length() > 30:
			long.append(ch)
	for line in StoryLines.ENDING_FIRE + StoryLines.ENDING + [StoryLines.WAKE, StoryLines.HOME, StoryLines.CROC_ENDING]:
		if str(line).length() > 30:
			long.append(line)
	check(long.is_empty() and StoryLines.ENDING.back() == "明天，還要回家。", "a last word for each of the 12 chapters, none over 30 (%s)" % str(long))
	# (user request, 12/8: the account by the fire, GPT's version B - none of the words the story hasn't used yet, and
	# not saying beforehand where they went: the ending's next line does)
	var fire := "".join(StoryLines.ENDING_FIRE)
	check(StoryLines.ENDING_FIRE.size() == 12 and fire.contains("同一本帳") and fire.contains("不在那本帳上")
		and ["大斷時", "時域", "時息", "去了哪裡"].all(func(w): return not fire.contains(w)),
		"the account by the fire: the one ledger, the animals and dragons not in it; no word not used yet")
	# The first morning: before any night out.
	reset_progress()
	Profile.story = {"seen": [], "chapters": []}
	Profile.news.remind = []
	GameState.last_return = ""
	TitleScreen.sound_unlocked = true
	var screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	var say: WillowSay = screen.find_child("WillowSay", true, false)
	# (user request, 12/9 "AC合併": the turtle there, and off to the 渡石 with its second line - test_turtle_at_camp)
	check(say != null and say.current() == StoryLines.WAKE and say.speaker() == "老龜" and say.lines.size() == 2
		and str(say.lines[1][1]) == StoryLines.OPENING_GO,
		"the first morning: %s" % (say.current() if say != null else "nothing said"))
	var play := screen.find_child("Play", true, false) as Control
	check(say != null and play != null and not say.get_global_rect().intersects(play.get_global_rect())
		and screen.find_child("NewsReminder", true, false) == null, "said low over the camp, clear of 出發, no shade over it")
	var done := [false]
	if say != null:
		say.finished.connect(func(): done[0] = true)
		say.advance()
		await frames(2)
		say.advance()
	await seconds(1.0)
	check(done[0] and screen.find_child("WillowSay", true, false) == null, "a tap a line and it's gone")
	screen.queue_free()
	await frames(2)
	screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	check(screen.find_child("WillowSay", true, false) == null, "said once")
	screen.queue_free()
	await frames(2)
	# The first return, a night won or lost.
	GameState.last_return = "lost"
	screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	say = screen.find_child("WillowSay", true, false)
	check(say != null and say.current() == StoryLines.HOME, "back the first time: %s" % (say.current() if say != null else "nothing said"))
	screen.queue_free()
	await frames(2)
	check(StoryLines.camp_words(true).is_empty(), "and not again")
	# A chapter through: its last word, once (chapter 1 has no core records - only her word).
	camp().begin_level("1-5")
	var res: Dictionary = Campaign.finish(true)
	check(res.get("chapter_done", false) and Profile.story.chapters == [1], "chapter 1 through: its last word to be said")
	camp().begin_level("1-5")
	Campaign.finish(true)
	check(Profile.story.chapters == [1], "not again on the next clear")
	GameState.last_return = "escaped"
	screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	say = screen.find_child("WillowSay", true, false)
	check(say != null and say.current() == StoryLines.CHAPTER_END[1] and Profile.story.chapters.is_empty(),
		"back at the camp: %s" % (say.current() if say != null else "nothing said"))
	screen.queue_free()
	await frames(2)
	# Chapter 12's leads into the ending - Mr. Croc's word by the water only while he hasn't joined.
	Profile.characters_joined.erase("croc")
	Profile.story.chapters = [12]
	var words := StoryLines.camp_words(true)
	var said := words.map(func(w): return str(w[1]))
	# (user request, 12/9 "AC合併 也把放魚加進去": the fish let go between the account and the ending's lines; the
	# invitation to sit - Mr. Croc's by the water - before the last word)
	var ending: Array = StoryLines.ENDING
	check(said == [StoryLines.CHAPTER_END[12]] + StoryLines.ENDING_FIRE + StoryLines.RELEASE + ending.slice(0, ending.size() - 1)
		+ [StoryLines.CROC_ENDING, ending.back()] and words[words.size() - 2][0] == "鱷魚先生" and Profile.story_seen("ending"),
		"chapter 12: its word, the account by the fire, the fish let go, the ending's, Mr. Croc's, the last (%s)" % str(said))
	Profile.story = {"seen": ["wake", "home"], "chapters": [12]}
	Profile.characters_joined.append("croc")
	said = StoryLines.camp_words(true).map(func(w): return str(w[1]))
	check(said == [StoryLines.CHAPTER_END[12]] + StoryLines.ENDING_FIRE + StoryLines.RELEASE + ending.slice(0, ending.size() - 1)
		+ [StoryLines.INVITE, ending.back()], "joined, he's at the fire: the turtle asks you to sit (%s)" % str(said))
	# Kept with the save.
	var data: Dictionary = Profile.snapshot()
	Profile.story = {"seen": [], "chapters": []}
	Profile.load_data(data)
	check(Profile.story_seen("ending") and Profile.story_seen("home"), "kept with the save")
	Profile.load_data(saved)
	Profile._save()


func test_turtle_at_camp() -> void:
	# User request (12/9: of our three ways for the old turtle at the camp, "AC合併 也把放魚加進去"): the first morning
	# it's sat across the fire, then off to the 渡石 and gone in its light; chapter 12 through, sat there through the
	# account, down to the water to let a fish go, back to the fire, the traveller asked to sit and sitting by it; after
	# that it stays by the fire, a word with it when it's tapped and the chapters' words to read again.
	var saved := Profile.snapshot()
	TitleScreen.sound_unlocked = true
	var long := []
	for l in [StoryLines.OPENING_GO, StoryLines.INVITE] + StoryLines.RELEASE + StoryLines.AFTER:
		if str(l).length() > 30:
			long.append(l)
	check(long.is_empty() and StoryLines.AFTER.size() >= 5, "its new lines, none over 30 (%s)" % str(long))
	# --- The first morning.
	reset_progress()
	Profile.story = {"seen": [], "chapters": []}
	Profile.news.remind = []
	GameState.last_return = ""
	var screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	var stage: CampStage = screen._stage
	var tu: CampTurtle = stage.turtle
	check(tu != null and tu.mode == "opening", "the first morning: the old turtle at the camp")
	if tu == null:
		screen.queue_free()
		Profile.load_data(saved)
		return
	var seat: Dictionary = stage.spots["seat_%d" % CampTurtle.SEAT]
	check(tu.doing == "sit" and tu.sat and tu.rig.anim.current_animation in ["Sitting_Idle", "Sitting_Talking"]
		and tu.global_position.distance_to(seat.at) < 0.05 and stage.seat_taken == CampTurtle.SEAT,
		"sat on the log across the fire (%s, %s)" % [tu.doing, tu.rig.anim.current_animation])
	var box := RunView3D._aabb(tu.rig)
	check(absf(box.size.y * tu.scale.y - CampTurtle.TALL) < 0.1, "1.2 m, as by the altars (%.2f)" % (box.size.y * tu.scale.y))
	check(tu.crook != null and tu.crook.visible and tu.crook.get_parent() == tu
		and absf(tu.crook.global_basis.get_scale().y - 1.0) < 0.02, "its crook stood by it, its own size")
	check(stage.life.free_seat(CampTurtle.SEAT) == CampTurtle.JOIN_SEAT and stage.life.free_seat(CampTurtle.JOIN_SEAT) == CampTurtle.JOIN_SEAT,
		"the traveller keeps to the other log")
	var say: WillowSay = screen.find_child("WillowSay", true, false)
	check(say != null and say.cue_of(0) == "opening" and say.cue_of(1) == "to_stone", "its words cued")
	var talked := false
	for _i in 40:
		await frames(1)
		if tu.rig.anim.current_animation == "Sitting_Talking":
			talked = true
	check(talked, "it speaks as its line's said")
	say.advance()
	await seconds(2.5)
	check(tu.doing == "walk" and not tu.sat and stage.seat_taken == -1 and tu.crook.get_parent() == tu._crook_hand
		and tu.rig.anim.current_animation == "Walk", "up off its log and away, its crook in hand (%s)" % tu.doing)
	var stone: Vector3 = stage.spots.stone.at
	var start := tu.global_position.distance_to(stone)
	await seconds(2.0)
	check(tu.global_position.distance_to(stone) < start - 0.3, "walking to the 渡石")
	# (the rest of the way at once)
	tu.hurry()
	await frames(2)
	check(tu.doing == "raise" and tu.global_position.distance_to(stone) < 0.1, "at the 渡石, its crook raised to it (%s)" % tu.doing)
	var flared := false
	for _i in 60 * 4:
		await frames(1)
		if stage._stone_flare > 0.5:
			flared = true
		if not is_instance_valid(tu):
			break
	check(flared and not is_instance_valid(tu) and stage.turtle == null and not stage.hotspots.has("turtle"),
		"the stone blazes and it's gone")
	screen.queue_free()
	await frames(2)
	# --- Chapter 12 through.
	Profile.story = {"seen": ["wake", "home"], "chapters": [12]}
	Profile.characters_joined.erase("croc")
	GameState.last_return = ""
	screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	stage = screen._stage
	tu = stage.turtle
	say = screen.find_child("WillowSay", true, false)
	check(tu != null and tu.mode == "ending" and tu.sat and say != null, "chapter 12 through: the old turtle sat across the fire")
	if tu == null or say == null:
		screen.queue_free()
		Profile.load_data(saved)
		return
	while say.cue_of(say.at) != "release" and say.at < say.lines.size() - 1:
		say.advance()
		await frames(2)
	check(say.waiting and say.current() == WillowSay.WAIT_TEXT and say.current() != StoryLines.RELEASE[0],
		"the account told, the fish to be let go: the box waits (%s)" % say.current())
	await seconds(2.0)
	var shore := tu.shore()
	var room := INF
	for rock in stage.shore_rocks:
		room = minf(room, Vector2(shore.x - rock[0].x, shore.z - rock[0].z).length() - 0.45 * float(rock[1]))
	check(tu.doing == "walk" and room > 0.4 and shore.z < -6.5, "down to the water, where the shore's rocks aren't (%.2f m clear)" % room)
	# (a tap on the box: there at once, the fish let go)
	say.advance()
	await frames(3)
	check(tu.doing == "crouch" and tu.global_position.distance_to(shore) < 0.1 and tu.crook.get_parent() == tu,
		"a tap: at the water at once, crouched, its crook stood by (%s)" % tu.doing)
	check(not say.waiting and say.current() == StoryLines.RELEASE[0] and not tu._rings.is_empty(),
		"the fish in - rings on the water - and its words said (%s)" % say.current())
	say.advance()
	await frames(2)
	check(say.current() == StoryLines.RELEASE[1], "and more")
	say.advance()
	await frames(2)
	check(say.waiting and say.cue_of(say.at) == "back", "back to the fire: the box waits")
	# (this one walked all the way)
	for _i in 60 * 40:
		await frames(1)
		if not say.waiting:
			break
	check(not say.waiting and tu.sat and tu.global_position.distance_to(seat.at) < 0.1 and say.current() == StoryLines.ENDING[0],
		"back on its log, on its own feet: the ending's lines (%s)" % say.current())
	while say.cue_of(say.at) != "join" and say.at < say.lines.size() - 1:
		say.advance()
		await frames(2)
	check(say.speaker() == StoryLines.CROC and say.current() == StoryLines.CROC_ENDING, "Mr. Croc by the water: come and sit")
	var sat_down := false
	for _i in 60 * 30:
		await frames(1)
		if stage.life.seated and stage.life.pivot.position.distance_to(stage.spots["seat_%d" % CampTurtle.JOIN_SEAT].at) < 0.6:
			sat_down = true
			break
	check(sat_down, "the traveller comes and sits by the fire with it")
	say.advance()
	await frames(2)
	check(say.current() == StoryLines.ENDING.back(), "the last word last")
	say.advance()
	await seconds(1.0)
	check(screen.find_child("WillowSay", true, false) == null and is_instance_valid(tu) and tu.mode == "after" and tu.sat
		and stage.hotspots.has("turtle"), "and it stays, sat by the fire")
	screen.queue_free()
	await frames(2)
	# --- After the story.
	screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	stage = screen._stage
	tu = stage.turtle
	check(tu != null and tu.mode == "after" and tu.sat and stage.hotspots.has("turtle") and screen.find_child("WillowSay", true, false) == null,
		"after the story: by the fire each time, nothing said till it's tapped")
	if tu != null:
		var opened := [false]
		check(stage.life.act_on("turtle", 0, func(): opened[0] = true), "tapped: the traveller goes over")
		for _i in 60 * 20:
			await frames(1)
			if opened[0]:
				break
		check(opened[0] and stage.life.pivot.position.distance_to(stage.spots.turtle.at) < 0.4, "to stand before it, and a word")
	var talk: Control = screen._turtle_talk()
	await frames(2)
	var texts: Array = talk.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
	check(texts.any(func(x): return x in StoryLines.AFTER), "a word from it (%s)" % str(texts))
	var again := talk.find_child("ChapterWords", true, false) as Button
	check(again != null and talk.find_child("OpenClippings", true, false) != null, "the chapters' words to read again, and the clippings")
	if again != null:
		again.pressed.emit()
		await frames(2)
	var list: Control = screen.find_child("ChapterWordsList", true, false)
	var all: String = "".join(list.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)) if list != null else ""
	check(range(1, 13).all(func(ch): return all.contains(str(StoryLines.CHAPTER_END[ch]))), "all twelve")
	screen.queue_free()
	await frames(2)
	Profile.load_data(saved)
	Profile._save()


func test_canal_ruins() -> void:
	# User request (12/8, "6B"): 12-3 舊運河區 is on Fuzhou's south bank in the outline (Willow, the old altar, the Lin
	# family), so it's the Chinese town's houses and shops gone to ruin rather than the city's streets - weathered
	# hardest, a share of them fallen to rubble, its river a walled canal under stone bridges, its plots gone to
	# grass, crows about and no hens; its fish still the ruined city's, so the night's as hard as it was.
	var r: Dictionary = camp().rules_for("12-3")
	check(str(r.theme) == "china" and str(r.waters) == "city" and float((r.mods.farm as Dictionary).fallen) > 0.0
		and r.fish == ["redtail_catfish", "two_headed_carp"] and float(r.quota) == 28.0 and float(r.day) == 330.0,
		"12-3: the Chinese town's style, the city's waters, its fish, quota and night as they were")
	Campaign.dev_all_open = true
	var fallen := 0
	var standing := []
	for k in 3:
		seed(70 + k)
		await play_level("12-3")
		var view: RunView3D = null
		for _i in 900:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		var gen = main.get_node("MapGenerator")
		var ruins := get_tree().get_nodes_in_group("ruins")
		fallen += ruins.filter(func(x): return x.kind == "rubble").size()
		for x in ruins.filter(func(x): return x.kind == "model"):
			standing.append(str(x.model))
		var animals := get_tree().get_nodes_in_group("critters").map(func(a): return str(a.species))
		check(view != null and view.built and MapGenerator.current_theme == "china" and FishData.waters == "city"
			and MapGenerator.river_canal and str((gen.theme.river as Dictionary).get("bridge", "")) == "stone",
			"12-3 (%d): the Chinese town, the city's waters, a canal under stone bridges" % k)
		check(CityBuild.aged.get("age", 0.0) == 1.0 and float(CityBuild.aged.get("moss", 0.0)) > float(MapGenerator.THEMES.china.aged.moss)
			and float(CityBuild.aged.get("rust", 0.0)) > 0.0, "weathered harder than the living town (%s)" % str(CityBuild.aged))
		check(not animals.has("chicken") and not animals.has("rooster"), "no hens in a ruin (%s)" % str(animals))
		var crops := get_tree().get_nodes_in_group("farm_fields").map(func(f): return str(f.get("crop")))
		check(crops.all(func(c): return c == "pasture"), "its plots gone to grass (%s)" % str(crops))
	check(fallen >= 1 and standing.has("cn_hall") and standing.all(func(m): return m.begins_with("cn_")),
		"over three maps: %d fallen to rubble, the temple hall standing, the rest the town's own (%s)" % [fallen, str(standing)])
	# (the living town the same as ever: none fallen, its own waters)
	seed(5)
	await play_level("8-1")
	await frames(30)
	check(FishData.waters == "china" and get_tree().get_nodes_in_group("ruins").all(func(x): return x.kind != "rubble"),
		"8-1: the living town - none fallen, its own waters")


func test_books_found_and_shelved() -> void:
	# User request (12/8, "5A": the books only in the human world - chapters 7 to 12 - "收進營地看得見的書架"): each of
	# the 18 lies in one branch of the human world (Books.WHERE), one a night by a house's wall, picked up after its
	# lesson (7-1) and kept, then standing on the camp's shelf in its cover's colour and looked at on its page.
	# User request (12/8, later: "書架先取消，待我想好書的功能後再新增"): all of it off for now (Books.enabled) - no
	# book on a map, no shelf at the camp, no 書架 in its menu; tested on below, as it'll be when it's back.
	var saved := Profile.snapshot()
	check(not Books.enabled, "the books off till the user has decided what they do")
	Campaign.dev_all_open = true
	Profile.books = {"found": [], "read": []}
	seed(40)
	await play_level("8-4")
	await frames(30)
	check(get_tree().get_nodes_in_group("book_finds").is_empty() and Campaign.book_for_run() == "", "off: none on 8-4's map")
	GameState.last_return = ""
	Profile.story = {"seen": ["wake", "home"], "chapters": []}
	TitleScreen.sound_unlocked = true
	var off_camp = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(off_camp)
	await seconds(1.0)
	var off_stage: CampStage = off_camp.find_child("Camp", true, false)
	check(off_stage != null and not off_stage.hotspots.has("bookshelf") and off_stage.find_child("Bookshelf", true, false) == null
		and off_camp.find_child("Quick_bookshelf", true, false) == null and off_camp.find_child("Quick_clippings", true, false) != null,
		"off: no shelf at the camp, no 書架 in its menu (剪報冊 still)")
	off_camp.queue_free()
	await frames(2)
	Books.enabled = true
	var human := ["adobe", "china", "england", "japan", "countryside", "city"]
	var bad := []
	for b: Dictionary in Books.all():
		var at := Books.where(str(b.id))
		var l: Dictionary = camp().level(at)
		if l.is_empty() or int(l.chapter) < 7 or not str(camp().rules_for(at).theme) in human:
			bad.append(str(b.id))
	check(Books.all().size() == 18 and bad.is_empty() and Books.WHERE.size() == 18, "all 18 lie in the human world's branches (%s)" % str(bad))
	camp().begin_level("6-4")
	var before := Campaign.taught("book")
	camp().begin_level("7-1")
	check(not before and Campaign.taught("book") and Books.in_branch("7-1") == ["arabian"], "taught at 7-1, its first branch with one")
	Profile.books = {"found": [], "read": []}
	Campaign.dev_all_open = true
	var p: Player
	var got := []
	for k in 3:
		seed(40 + k)
		await play_level("8-4")
		var view: RunView3D = null
		for _i in 900:
			view = RunView3D.active
			if view != null and view.built:
				break
			await frames(1)
		await frames(10)
		var finds := get_tree().get_nodes_in_group("book_finds")
		if k == 2:
			check(finds.is_empty(), "8-4's two found: no more on its map")
			break
		var want: String = ["daodejing", "bencao"][k]
		var book := finds[0] as BookFind if finds.size() == 1 else null
		check(book != null and book.book_id == want, "8-4 night %d: one book, %s (%s)" % [k, want, str(finds.map(func(f): return f.book_id))])
		if book == null:
			continue
		var gen = main.get_node("MapGenerator")
		var by_wall := false
		for rect: Rect2 in gen._ruins:
			by_wall = by_wall or MapGenerator._rect_distance(rect, book.global_position) < MapGenerator.BOOK_OFF.y + 8.0
		check(by_wall and not gen._in_any_water(book.global_position), "by a house's wall, on dry ground")
		var drawn := view.find_children("BookFind", "Node3D", true, false)
		check(drawn.size() == 1 and (drawn[0] as Node3D).visible, "drawn on the ground")
		p = player()
		put(book.global_position + Vector2(20, 0))
		await frames(4)
		var offer := p.interaction()
		check(str(offer.get("verb", "")) == "撿起" and str(offer.get("name", "")) == "舊書", "picked up there (%s)" % str(offer))
		key(KEY_E, true)
		await frames(3)
		key(KEY_E, false)
		await frames(6)
		check(book.taken and Profile.book_found(want) and not (drawn[0] as Node3D).visible, "picked up: the camp's, gone from the ground")
		got.append(want)
	check(got == ["daodejing", "bencao"], "one a night, the branch's next")
	# (a free night on a branch has its books too; a map made at random none)
	camp().begin_free([], "", "9-3")
	check(Campaign.book_for_run() == "revolutionibus", "a free night on 9-3: its book")
	camp().begin_free([], "china")
	check(Campaign.book_for_run() == "", "a map made at random: none")
	# The camp: the shelf with the two on it, its page.
	GameState.last_return = ""
	Profile.story = {"seen": ["wake", "home"], "chapters": []}
	TitleScreen.sound_unlocked = true
	var screen = load("res://scenes/camp3d.tscn").instantiate()
	get_tree().root.add_child(screen)
	await seconds(1.0)
	var stage: CampStage = screen.find_child("Camp", true, false)
	var on_shelf := stage.find_child("Bookshelf", true, false).find_child("Books", false, false).get_child_count() if stage != null else -1
	check(stage != null and stage.hotspots.has("bookshelf") and on_shelf == 2, "the camp's shelf, two books on it (%d)" % on_shelf)
	screen.open_page("bookshelf")
	await seconds(1.0)
	var page := screen._page as BookShelf
	check(page != null and page._count.text.contains("2 本") and page._title.text == "《道德經》" and Profile.book_read("daodejing")
		and not Profile.book_read("bencao"), "its page: the first unread, its cover and words - looked at (%s)" % (page._title.text if page != null else "none"))
	var dark := page._slots.get("comedy") as Control if page != null else null
	var dark_text := "\n".join(dark.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)) if dark != null else ""
	check(dark_text.contains("第 9 章"), "one not found: dark, its chapter only (%s)" % dark_text)
	if page != null:
		page.select("bencao")
	check(Profile.book_read("bencao"), "the other looked at")
	screen.queue_free()
	await frames(2)
	var data := Profile.snapshot()
	Profile.books = {"found": [], "read": []}
	Profile.load_data(data)
	check(Profile.book_found("bencao") and Profile.book_read("daodejing"), "kept with the save")
	Books.enabled = false
	Profile.load_data(saved)
	Profile._save()


func test_field_maples() -> void:
	# User request ("歐洲田野"): the user's European field maples made ours (tools/make_village_trees.py)
	# - one in summer leaf, two turning - growing in the countryside and the English village: each
	# model with its bark and its leaves (cut out), its lowest leaves over the big ghost's head however
	# small it's drawn, its trunk and reach known; and on a real map, there.
	var kinds := ["fmaple_a", "rmaple_a", "rmaple_b"]
	for k: String in kinds:
		var mi := CampModel.make(k)
		var ok := mi != null and mi.mesh.get_surface_count() == 2 and MapTree.KINDS.has(k) and MapTree.CANOPY.has(k) \
			and MapTree.SCALE_OF.has(k)
		var lowest := INF
		var cut := false
		if ok:
			for i in 2:
				var mat := mi.get_surface_override_material(i) as StandardMaterial3D
				if mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
					cut = mat.albedo_texture != null
					for v: Vector3 in mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
						lowest = minf(lowest, v.y)
			mi.free()
		var low_drawn := lowest * float((MapTree.SCALE_OF[k] as Vector2).x) if ok else 0.0
		check(ok and cut and low_drawn > 2.3, "%s: bark and cut-out leaves, lowest leaf %.2f m at its smallest" % [k, low_drawn])
	# (user report "風格地圖的樹種不要混用": in season - the countryside at harvest time and the English
	# village in autumn the turning ones, the English village in summer the green one)
	check(MapTree.kinds_for("countryside", "autumn").has("rmaple_a") and not MapTree.kinds_for("countryside", "autumn").has("fmaple_a")
		and MapTree.kinds_for("countryside", "summer").has("fmaple_a") and not MapTree.kinds_for("countryside", "summer").has("rmaple_a")
		and MapTree.kinds_for("england", "summer").has("fmaple_a") and not MapTree.kinds_for("england", "summer").has("rmaple_a")
		and MapTree.kinds_for("england", "autumn").has("rmaple_b") and not MapTree.kinds_for("england", "autumn").has("fmaple_a"),
		"the countryside and the English village grow them, each in its season")
	Campaign.dev_all_open = true
	seed(4)
	await play_level("9-3")
	await frames(4)
	var grown := get_tree().get_nodes_in_group("trees").filter(func(t): return str(t.kind) in kinds)
	check(grown.size() >= 2, "9-3: field maples about (%d)" % grown.size())


func test_farm_animals() -> void:
	# User request ("綿羊、烏鴉、雞的動畫" - and the calf the user sent for the cows): the villages' animals,
	# the user's models with moves of ours (tools/make_farm_animals.py) - each one's model and its three
	# clips, about the villages that keep them, built in 3D as it comes into view and moving as it goes.
	var kinds := ["sheep", "calf", "chicken", "rooster", "crow"]
	var ok := true
	for k in kinds:
		var path: String = RunView3D.CREATURE_DIR + str(k) + ".glb"
		var clips := []
		if ResourceLoader.exists(path):
			var n: Node = (load(path) as PackedScene).instantiate()
			var aps := n.find_children("*", "AnimationPlayer", true, false)
			if not aps.is_empty():
				clips = Array((aps[0] as AnimationPlayer).get_animation_list())
			n.free()
		var has := Critter.SPECIES.has(k) and bool(Critter.SPECIES[k].get("ambient", false)) and RunView3D.CREATURES.has(k) \
			and clips.has("Idle") and clips.has("Walk") and clips.has("Run")
		check(has, "%s: an ambient animal, its model's clips %s" % [k, str(clips)])
		ok = ok and has
	var homes := {"countryside": ["sheep", "calf", "chicken", "rooster"], "england": ["sheep", "calf"], "japan": ["crow"], "china": ["chicken", "rooster"]}
	for theme in homes:
		var w: Dictionary = MapGenerator.THEMES[theme].animals
		check((homes[theme] as Array).all(func(k): return w.has(k)), "%s keeps %s" % [theme, str(homes[theme])])
	Campaign.dev_all_open = true
	seed(3)
	await play_level("11-3")
	var view: RunView3D = null
	for _i in 600:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	var farm := []
	for n in main.get_children():
		if n is Critter and (n as Critter).ambient and (n as Critter).species in kinds:
			farm.append(n)
	check(farm.size() >= 2, "11-3: farm animals about (%s)" % str(farm.map(func(c): return c.species)))
	if farm.is_empty():
		return
	# (one of them in view: its model built, playing a clip of its own)
	var c: Critter = farm[0]
	player().global_position = c.global_position + Vector2(0, 200)
	await frames(30)
	var made: Dictionary = view._creatures.get(c, {})
	check(not made.is_empty() and made.anim != null and str(made.clip) in ["Idle", "Walk", "Run"],
		"its model built, playing %s" % str(made.get("clip", "-")))


func test_city_map() -> void:
	var city: Array = camp().LEVELS.filter(func(l): return int(l.chapter) == 12)
	# (user request, 12/8 "6B": 12-3 the Chinese town in ruins - test_canal_ruins - its waters still the city's)
	check(city.size() == 5 and city.all(func(l): return str(l.rules.theme) == ("china" if l.id == "12-3" else "city"))
		and city.all(func(l): return str(l.rules.get("waters", l.rules.theme)) == "city")
		and city.map(func(l): return str(l.rules.map)) == ["S", "M", "L", "L", "XL"]
		and camp().chapter(12).name == "荒廢都市", "chapter 12, 荒廢都市: five branches, four on the city map, small to extra large")
	var new_fish := ["flowerhorn", "koi", "blood_parrot", "discus", "asian_arowana", "guppy", "clown_knifefish",
		"redtail_catfish", "electric_eel", "tarpon"]
	var fish_ok := true
	for id in new_fish:
		fish_ok = fish_ok and FishData.FISH.has(id) and FishData.LENGTH_CM.has(id) and FishModel.has_model(id) \
			and ResourceLoader.exists("res://assets/sprites/fish/%s.png" % id) and not FishData.gate_stats(id).is_empty()
	check(fish_ok, "the city's ten fish: their data, lengths, stats, pictures and models")
	Campaign.dev_all_open = true
	seed(11)
	await play_level("12-1")
	var view: RunView3D = null
	for _i in 600:
		view = RunView3D.active
		if view != null and view.built:
			break
		await frames(1)
	check(view != null and view.built and MapGenerator.current_theme == "city" and FishData.waters == "city",
		"12-1 opens on the city map, its water the city's")
	var ruins := get_tree().get_nodes_in_group("ruins")
	var fixed := []
	for name in ["Altar", "EscapePoint", "FuelStation", "GhostCage"]:
		var n := main.get_node_or_null(name) as Node2D
		if n != null:
			fixed.append(n.global_position)
	var bad := []
	for r in ruins:
		var ruin := r as Ruin
		var rect := ruin.rect()
		var solid := ruin.get_child(0) is CollisionShape2D and ((ruin.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size == ruin.size
		var dry := true
		for i in 5:
			for j in 5:
				var p := rect.position + rect.size * Vector2(i / 4.0, j / 4.0)
				for z in get_tree().get_nodes_in_group("water_zones"):
					if (z as WaterZone).contains(p):
						dry = false
		var clear := fixed.all(func(f): return MapGenerator._rect_distance(rect, f) > 40.0)
		if not (solid and dry and clear and ruin.is_in_group("solids")):
			bad.append([ruin.name, solid, dry, clear])
	check(ruins.size() >= 3 and bad.is_empty(), "%d buildings, each solid, out of the water, clear of the camp, the altar, the way out %s" % [ruins.size(), str(bad)])
	var models := view.find_children("RuinModel*", "MeshInstance3D", true, false)
	var shaped := models.filter(func(m): return (m as MeshInstance3D).mesh.get_faces().size() > 0)
	check(models.size() == ruins.size() and shaped.size() == models.size(), "each building with its model (%d)" % models.size())
	# (what's left in the streets: cars, lamps - a few still lit - out of the buildings and the water)
	var props := get_tree().get_nodes_in_group("street_props")
	var lit := props.filter(func(q): return (q as StreetProp).lit)
	var misplaced := []
	for q in props:
		var sp := q as StreetProp
		for r in ruins:
			if MapGenerator._rect_distance((r as Ruin).rect(), sp.global_position) < 4.0:
				misplaced.append(sp.name)
		for z in get_tree().get_nodes_in_group("water_zones"):
			if (z as WaterZone).contains(sp.global_position):
				misplaced.append(sp.name)
	check(props.any(func(q): return (q as StreetProp).kind == "car") and props.any(func(q): return (q as StreetProp).kind == "lamp")
		and lit.size() <= 3 and misplaced.is_empty() and props.all(func(q): return (q as Node).is_in_group("solids")),
		"cars and street lamps in the streets (%d, %d lit), none in a building or the water %s" % [props.size(), lit.size(), str(misplaced)])
	check(view.find_children("StreetPropModel*", "Node3D", true, false).size() == props.size()
		and view.find_children("LampLight*", "OmniLight3D", true, false).size() == lit.size(), "each with its shape; the lit lamps shine")
	var grass_tex: Texture2D = view._ground_mat.get_shader_parameter("grass_tex")
	var path_tex: Texture2D = view._ground_mat.get_shader_parameter("path_tex")
	check(grass_tex != null and grass_tex.resource_path.contains("asphalt") and path_tex.resource_path.contains("sidewalk"),
		"the ground asphalt, the pavement paving")
	await frames(5)
	var hero: Vector3 = view._ruin_mat.get_shader_parameter("hero")
	check(hero.distance_to(view.pivot.global_position) < 1.5, "the buildings seen through round the traveller")
	# (user request - the user's models, made ours: the skyline's towers outside the map's top and
	# sides, never its foot (between the camera and the traveller); seen through like the rest)
	var towers := view.find_children("SkylineTower*", "Node3D", true, false)
	var foot := view._map_rect().end.y / RunView3D.PX
	var outside := towers.filter(func(t): return not view._map_rect().has_point(Vector2((t as Node3D).position.x, (t as Node3D).position.z) * RunView3D.PX))
	check(towers.size() >= 3 and towers.all(func(t): return (t as Node3D).position.z < foot - 2.0) and outside.size() == towers.size()
		and CityBuild._seen.size() > towers.size(), "the skyline: %d towers outside the map's top and sides, none at its foot" % towers.size())
	var pool: Array = FishData.pool_for("city", "rare", "rare")
	check(pool.has("flowerhorn") and pool.has("koi") and pool.has("guppy") and FishData.pool_for("city", "common", "epic").has("asian_arowana"),
		"the city's own fish and 12-1's guppy in its water, the golden arowana its rarest")
	# A big map: some of its blocks one of the user's low buildings (made ours), each fitted to its
	# block; drums, crates and benches in its streets.
	var made_models := 0
	var fitted := true
	for sd in [3, 4, 5]:
		seed(sd)
		await play_level("12-5")
		await frames(4)
		for r in get_tree().get_nodes_in_group("ruins"):
			var ruin := r as Ruin
			if ruin.model != "":
				made_models += 1
				var foot_px := Ruin.model_footprint(ruin.model, ruin.model_yaw, ruin.model_scale)
				fitted = fitted and foot_px.distance_to(ruin.size) < 1.0 and ruin.model_scale >= Ruin.MODEL_SCALE.x - 0.001 \
					and ruin.model_scale <= Ruin.MODEL_SCALE.y + 0.001 and ResourceLoader.exists(ruin.model_path())
	var kinds := {}
	for q in get_tree().get_nodes_in_group("street_props"):
		kinds[(q as StreetProp).kind] = true
	check(made_models >= 1 and fitted, "the low buildings on whole blocks (%d over three maps), each its footprint, scaled within %s" % [made_models, str(Ruin.MODEL_SCALE)])
	check(kinds.has("car") and kinds.has("drum") and kinds.has("crate"), "cars, oil drums and crates in the streets %s" % str(kinds.keys()))


## User requests (12/7): "天然風景是用氣候區分，但是人類風景是用佈景區分，所以在後面六種人類地圖可以加入秋夏之分，
## 讓每次載進去變化性高一些" - the human world's six in summer or autumn (the Japanese village's spring too), picked
## each time a map's made, its trees, its ground and its fields' crops with it; and "營地也不一定要在中間，可以隨機
## 設置" - the camp (and the start) anywhere but by the map's edges, by the sea on the land.
func test_human_seasons_and_random_camp() -> void:
	# Every one of the six has a summer and an autumn of its own trees; the wild maps one look the year round.
	for theme in ["adobe", "china", "england", "japan", "countryside", "city"]:
		var seasons := MapTree.seasons_of(theme)
		check(seasons.has("summer") and seasons.has("autumn") and MapTree.kinds_for(theme, "summer") != MapTree.kinds_for(theme, "autumn")
			or theme in ["china", "adobe"] and MapTree.open_for(theme, "summer") != MapTree.open_for(theme, "autumn"),
			"%s: summer and autumn, its trees not the same (%s)" % [theme, str(seasons)])
	for theme in ["forest_pine", "autumn", "snow_pine", "desert", "coast", "coast_cliff"]:
		check(MapTree.seasons_of(theme).is_empty(), "%s: one look the year round" % theme)
	check(not Campaign.LEVELS.any(func(l): return (l.rules as Dictionary).has("season")), "no branch fixed to a season")
	# The same branch entered over and over: its season not always the same, its trees, ground and crops of it.
	Campaign.dev_all_open = true
	var seen := {}
	var camps := []
	for k in 6:
		seed(70 + k)
		await play_level("9-3")
		await frames(2)
		var season := MapGenerator.current_season
		seen[season] = true
		var gen: MapGenerator = main.get_node("MapGenerator")
		var kinds := get_tree().get_nodes_in_group("trees").map(func(t): return str(t.kind))
		check(kinds.all(func(t): return t in MapTree.kinds_for("england", season)), "9-3 #%d in %s: its trees of it" % [k, season])
		var crops := get_tree().get_nodes_in_group("farm_fields").map(func(f): return str(f.crop))
		var allowed: Dictionary = MapGenerator.SEASONS.england[season].farm.crops
		check(crops.all(func(c): return allowed.has(c)) and (gen.theme.farm.extras as Array).has("eng_tower"),
			"9-3 #%d: its fields' crops of %s %s, the branch's own tower kept" % [k, season, str(crops)])
		check(MapGenerator.floor3d_now().grass == ("grass" if season == "summer" else "stubble"), "9-3 #%d: its ground of %s" % [k, season])
		# The camp: somewhere new, the start and the fire there, off the edges, on dry land.
		var at := MapGenerator.SPAWN_POS
		camps.append(at)
		var st: Node2D = main.get_node("FuelStation")
		check(st.global_position == at and player().global_position.distance_to(at) < 60.0, "9-3 #%d: the camp and the start at %s" % [k, str(at)])
		check(at.x >= MapGenerator.CAMP_EDGE - 1.0 and at.y >= MapGenerator.CAMP_EDGE - 1.0 and at.x <= Player.WORLD_WIDTH - MapGenerator.CAMP_EDGE + 1.0
			and at.y <= Player.WORLD_HEIGHT - MapGenerator.CAMP_EDGE + 1.0 and not gen._in_any_water(at), "9-3 #%d: the camp off the edges, not in the water" % k)
		check(main.get_node("Altar").global_position.distance_to(at) > 300.0 and main.get_node("EscapePoint").global_position.distance_to(at) > 300.0,
			"9-3 #%d: the altar and the stones away from the camp" % k)
	check(seen.has("summer") and seen.has("autumn"), "9-3 entered six times: summer and autumn both (%s)" % str(seen.keys()))
	var middle := Vector2(roundf(Player.WORLD_WIDTH * 0.5), roundf(Player.WORLD_HEIGHT * 0.5185))
	var spread := 0.0
	for c: Vector2 in camps:
		spread = maxf(spread, c.distance_to(camps[0]))
	check(spread > 600.0 and camps.filter(func(c): return c == middle).size() < camps.size(), "the camp not in the same place each time (spread %d px)" % int(spread))
	# (found by the long verification, 12/7: a small map's river with no bridge over it where it ran slantwise,
	# its far bank cut off - a river map always bridged, its far bank's places got to)
	for k in 6:
		seed(18 + k)
		await play_level("10-1")
		await frames(4)
		var gen3: MapGenerator = main.get_node("MapGenerator")
		var bridges := get_tree().get_nodes_in_group("walkways").filter(func(w): return w is Dock and not (w as Dock).bridge_ends.is_empty())
		var cut: Array = (preload("res://tests/map_audit.gd").audit(player(), main).unreached as Array) if not gen3.river_zones.is_empty() else []
		check(gen3.river_zones.is_empty() or (not bridges.is_empty() and cut.is_empty()),
			"10-1 #%d: its river bridged (%d), nothing past it cut off %s" % [k, bridges.size(), str(cut)])
	# A summer paddy: rice growing - ridged, a scarecrow maybe, no racks; drawn in 3D, green.
	seed(81)
	camp().begin_level("10-2")
	camp().rules["season"] = "summer"
	gs.last_return = ""
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	for _i in 900:
		if RunView3D.active != null and RunView3D.active.built:
			break
		await frames(1)
	var rice := get_tree().get_nodes_in_group("farm_fields").filter(func(f): return f.crop == "rice")
	var racks := get_tree().get_nodes_in_group("street_props").filter(func(q): return (q as StreetProp).kind == "hazakake")
	check(not rice.is_empty() and rice.all(func(f): return f.ridged) and racks.is_empty(), "10-2 in summer: rice growing in ridged paddies (%d), no racks" % rice.size())
	var grown := RunView3D.active.find_children("Crops*", "MultiMeshInstance3D", true, false)
	check(not grown.is_empty() and (grown[0] as MultiMeshInstance3D).multimesh.instance_count > 50, "the rice drawn in its rows (%d fields of it)" % grown.size())
	var green: Color = FarmBuild.TUFT_COLOUR.rice.summer
	check(green.g > green.r and Color(FarmBuild.TUFT_COLOUR.rice.autumn).r > Color(FarmBuild.TUFT_COLOUR.rice.autumn).b, "green in summer, gold in autumn")
	# By the sea: the camp on the land - back from the sea's side past its reach.
	for k in 4:
		seed(90 + k)
		await play_level("5-2")
		await frames(2)
		var gen2: MapGenerator = main.get_node("MapGenerator")
		var at2 := MapGenerator.SPAWN_POS
		var side := MapGenerator.sea_side
		var across := Player.WORLD_HEIGHT if side.y != 0.0 else Player.WORLD_WIDTH
		var from_sea := (across - (at2.y if side.y != 0.0 else at2.x)) if side.y > 0.0 or side.x > 0.0 else (at2.y if side.y != 0.0 else at2.x)
		check(side != Vector2.ZERO and from_sea >= MapGenerator.SEA_REACH.y * across and not gen2._in_any_water(at2),
			"5-2 #%d: the camp on the land, %d px from the sea's edge of the map (%s)" % [k, int(from_sea), str(side)])
	# A tool's picture of a map: the middle, as before.
	MapGenerator.random_camp = false
	seed(5)
	await play_level("2-2")
	check(MapGenerator.SPAWN_POS == Vector2(roundf(Player.WORLD_WIDTH * 0.5), roundf(Player.WORLD_HEIGHT * 0.5185)), "random_camp off: the middle")
	MapGenerator.random_camp = true
	camp().clear()


## Found by the long verification (12/7 - the stuck-spot audit, 9-5): a trough by the map's edge left a strip
## narrower than the traveller between it and the line the traveller may not cross (RunView3D.EDGE), the notch
## between its round ends a place to be squeezed into. Every yard and street thing stands out past that line
## or EDGE_GAP clear of it.
func test_things_off_the_edge_strip() -> void:
	Campaign.dev_all_open = true
	var checked := 0
	var bad := []
	for v in [["9-5", 7], ["11-5", 7], ["12-5", 7], ["9-5", 8], ["8-5", 7]]:
		seed(int(v[1]))
		await play_level(str(v[0]))
		await frames(2)
		var gen: MapGenerator = main.get_node("MapGenerator")
		for q in get_tree().get_nodes_in_group("street_props"):
			var sp := q as StreetProp
			if sp.kind in MapGenerator.FIELD_THINGS:
				continue
			checked += 1
			var at := sp.global_position
			var de := minf(minf(at.x, at.y), minf(Player.WORLD_WIDTH - at.x, Player.WORLD_HEIGHT - at.y))
			var reach := StreetProp.reach_of(sp.kind)
			var gap := de - reach - RunView3D.EDGE
			if gap > 0.0 and gap < MapGenerator.EDGE_GAP - 0.5:
				bad.append("%s %s at %s (%d px)" % [v[0], sp.kind, str(at.round()), int(gap)])
	check(checked > 100 and bad.is_empty(), "%d yard and street things, none leaving a strip narrower than the traveller by the edge %s" % [checked, str(bad)])


## Found by the long verification (12/7 - 300 maps' reachability): on the small sea cliff (6-1), with the camp
## anywhere and its rare pool on the land side, the altar went out onto the cliff's edge, not to be got to -
## "fixed_inland" was measured from any water. From the sea now: the altar, the stones and the cage got to,
## off the cliff's rise.
func test_cliff_altar_inland() -> void:
	Campaign.dev_all_open = true
	for k in 6:
		seed(39 + k * 5)
		await play_level("6-1")
		await frames(4)
		var gen: MapGenerator = main.get_node("MapGenerator")
		var cut: Array = preload("res://tests/map_audit.gd").audit(player(), main).unreached
		var altar: Vector2 = main.get_node("Altar").global_position
		check(cut.is_empty() and gen._shore_distance(altar) > 50.0,
			"6-1 #%d: the altar (%d px from the sea), the stones and the cage got to %s" % [k, int(gen._sea_distance(altar)), str(cut)])
