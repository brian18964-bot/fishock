extends Node

## Autoload singleton. Source of truth for the day's quota, the fish a
## player is carrying but hasn't sacrificed yet (design doc §5.4 / §6), and
## the escape/offering flow (§7, simplified to a single player: "vote" is
## just your own choice to leave or keep pushing for better offerings).

signal quota_updated(progress: float, target: float)
signal inventory_updated(carried: Array)
## A carried fish died or rotted (or went in or out of the fish box).
signal fish_changed(fish: Dictionary)
signal day_cleared()
signal message_posted(text: String)
## User request: what's happening on the run - the bait taken, a long wait
## for nothing, a ghost meddling, a wolf on you - in a word or two under the
## character card (StatusCard). tone: "warn", "info" or "good".
signal event_reported(text: String, tone: String)
signal day_phase_changed(phase: String)
signal offering_pool_updated(pool: Array, evil_count: int)
signal run_ended(success: bool, message: String)
signal night_fell()
## User request (the night's own clock): at DRAGON_AT of the day the dragon comes down out of the
## sky and walks the map - the hunt only when the day's out (night_fell).
signal dragon_came()
## User request: three minutes into the hunt (DOOM_AFTER of the day) the dragon tears into the camp's
## oil drums - the camp's fire out for good, the whole map black but for the dragon's lamp and the
## traveller's own; the camp no shelter. Still out by the ferry after it: 「龍就只是個笑話!」.
signal camp_doused()
signal light_stage_changed(stage: int)
signal weather_changed(weather: String)

enum DayPhase { FISHING, ESCAPE, DONE }
## (user request - the maps' branches: more weathers - a drizzle; a thick fog; the desert's sandstorm;
## a sea fog lying on the coasts' water)
enum Weather { CLEAR, FOG, STORM, FISH_RUN, DRIZZLE, DENSE_FOG, SANDSTORM, SEA_FOG }

const OFFERING_ADD_THRESHOLD := 15.0
const RARITY_EVIL_CHANCE := {"common": 0.1, "rare": 0.25, "epic": 0.45}
const RARITY_VALUE := {"common": 10, "rare": 25, "epic": 60}
const BASELINE_REWARD := 8
## (the bone given when the altar's pool is empty at the crossing)
const BASELINE_BONE := "bone_broken_s"
const MAX_EVIL := 3
const MAX_STARTING_EVIL := 2
## User request: a five-minute day.
const DAY_DURATION := 300.0
## User feedback (the game's pace too quick): bites and fights take about
## twice as long as they did, and each level's day (Campaign rules.day)
## runs this much longer to leave time for them.
const DAY_PACE := 1.35
## User request (the night's own clock): a free run's seven minutes - five to fish and gather, then
## the dragon down out of the sky and about the map for two, then the night and its hunt. A level's
## day (rules.day; the free run's 300) runs HUNT_PACE times as long, so the free run's is 420 s and
## the story's keep their own lengths in proportion; the dragon comes at DRAGON_AT of it. A level
## whose night is its end (rules.night_fails - nothing deadly out in the dark) keeps its DAY_PACE.
const HUNT_PACE := 1.4
const DRAGON_AT := 5.0 / 7.0
## (the dragon's down - since DRAGON_AT of the day)
var dragon_out := false
const DOOM_AFTER := 3.0 / 7.0
const DOUSED_SAID := "龍一爪掀翻了營地的油桶……營火熄滅，四周只剩一片漆黑"
## (the night's been on this long; the camp's fire put out by the dragon)
var night_time := 0.0
var dark_fell := false
## User request: the day darkens in four stages (quarters of the day) - at
## first the lamp at its lowest setting is enough to see ahead; by the last
## you have to turn it right up. See light_stage(), DarknessController and
## Lantern.
const LIGHT_STAGES := 4
const LIGHT_STAGE_MESSAGES := [
	"",
	"天色暗了下來，燈光照得沒那麼遠了",
	"越來越暗了，把燈調亮一點吧（亮）",
	"快入夜了，燈要開到很亮才看得清楚",
]
var _light_stage := 0

## Design doc request: sacrificing a fully rotten fish doesn't add quota
## value - instead it gambles on one of three outcomes.
const ROTTEN_HOTSPOT_CHANCE := 0.5
const ROTTEN_FRENZY_CHANCE := 0.3
## remaining probability (1 - the two above) is the evil-offering outcome
const ROTTEN_FRENZY_DURATION := 12.0

## Design doc request: hitting quota shouldn't just be a reward moment -
## escaping should carry real risk too, and lingering for extra offerings
## should feel riskier than just leaving. Effectively "for the rest of the
## run" rather than a real countdown.
const ESCALATION_FRENZY_DURATION := 99999.0
const GHOST_SCENE := preload("res://scenes/ghost.tscn")
const GHOST_SPAWN_MARGIN := 200.0
const GHOST_SPAWN_MIN_PLAYER_DIST := 400.0

## User feedback: each run should feel different beat-to-beat, not just in
## its map layout - periodic weather that shifts visibility, ghost danger,
## and fishing odds. Weighted so CLEAR is still the most common state.
const WEATHER_MIN_DURATION := 40.0
const WEATHER_MAX_DURATION := 75.0
const WEATHER_FOG_WEIGHT := 0.2
const WEATHER_STORM_WEIGHT := 0.2
const WEATHER_FISH_RUN_WEIGHT := 0.2
## (a drizzle's turn - out of the clear's; the desert's sandstorm and the coasts' sea fog taking part
## of the fog's there)
const WEATHER_DRIZZLE_WEIGHT := 0.12
const WEATHER_SANDSTORM_WEIGHT := 0.14
const WEATHER_SEA_FOG_WEIGHT := 0.12

var quota_target: float = 30.0
var quota_progress: float = 0.0
var carried_fish: Array = []
## User request (the run's end shows what the run was): the fish landed this run (each as it was
## caught), how many were offered, and the bone taken home ("" none) - RunEnd / CampaignResults.
var run_catches: Array = []
var run_offered := 0
var run_bone := ""
## User request: the zodiac coin the altar gave besides the bone ("" none) - the night's results show it.
var run_coin := ""
## User request: the fish in the oxygenated fish box (Profile.OXY_SLOTS of
## them) - their vitality doesn't run down; the run's, like what's carried.
var oxy_fish: Array = []
## User request: stats from items drunk (stat -> [number, seconds left]) and an
## event's (stat -> number): Stats.total adds them.
var stat_buffs: Dictionary = {}
var stat_event: Dictionary = {}
var day_over: bool = false

var day_phase: DayPhase = DayPhase.FISHING
var offering_pool: Array = []
var evil_count: int = 0
var run_over: bool = false
var _quota_since_offering: float = 0.0

var time_remaining: float = DAY_DURATION
## This run's day (Campaign.rules.day); 0: no clock and no night (the
## first tutorial levels).
var day_duration: float = DAY_DURATION
var is_night: bool = false

var _extra_ghosts: Array = []

var weather: int = Weather.CLEAR
var weather_timer: float = 0.0

## Gates the day timer so it only runs once the player has actually
## pressed "Start" on the title screen - otherwise browsing the shop
## would silently burn down the clock before the run even begins.
var run_started: bool = false
## User request: only the fish caught in this run count at the altar - those brought from camp (in
## the bag, the fish box, on a clasp) show their worth but count 0. Each run its own id; a fish
## caught carries it (fish.run_id).
var run_id := ""
## How the last run ended, for the camp to show it coming home (user
## request, Camp v2): "escaped" (out of the 渡石) or "lost" (waking by the
## fire); "" once shown.
var last_return := ""

## Design doc §5.3: hotspot-only pickup. Solo use is a single automatic
## save from a night catch; multiplayer altar revival doesn't apply here.
var has_heart: bool = false

## User request: the floating ghosts only now and then get in the way - at
## least GHOST_INTERFERENCE_GAP s apart and GHOST_INTERFERENCE_MAX times a
## run between all of them; the rest of the time they drift about the map.
const GHOST_INTERFERENCE_GAP := 20.0
const GHOST_INTERFERENCE_MAX := 4
var ghost_interferences: int = 0
var _ghost_quiet: float = 0.0
## The one ghost currently on its way to the player, if any.
var ghost_haunter: Node = null


func ghost_may_interfere() -> bool:
	return run_started and not run_over and ghost_interferences < int(Campaign.rules.meddle) \
		and _ghost_quiet >= GHOST_INTERFERENCE_GAP


## A ghost has made its trouble (the traveller's doings are broken off).
signal interfered


func ghost_interfered() -> void:
	ghost_interferences += 1
	_ghost_quiet = 0.0
	interfered.emit()


func _process(delta: float) -> void:
	for s in stat_buffs:
		stat_buffs[s][1] = maxf(float(stat_buffs[s][1]) - delta, 0.0)
	if run_started and not run_over:
		# (the angel's keep the little ghosts off - the wraith's bring them sooner)
		_ghost_quiet += delta * FishLife.imp_rate(Stats.carried())
		_age_fish(delta)
	elif not run_started:
		# (the bucket, the bag and the warehouse at home)
		Profile.age_home(delta)
	if run_started and not run_over and is_night and not dark_fell and day_duration > 0.0 \
			and not Campaign.rules.get("night_fails", false) and Campaign.rules.get("big_ghost", true):
		night_time += delta
		if night_time >= day_duration * DOOM_AFTER:
			douse_camp()
	if not run_started or run_over or is_night or not ticking():
		return
	if day_duration > 0.0:
		time_remaining = max(time_remaining - delta, 0.0)
		var stage := light_stage()
		if stage != _light_stage:
			_light_stage = stage
			light_stage_changed.emit(stage)
			# (the last stage comes with the dragon - its own word says it)
			if stage < LIGHT_STAGES - 1:
				push_message(LIGHT_STAGE_MESSAGES[stage])
		if not dragon_out and day_progress() >= DRAGON_AT and not Campaign.rules.get("night_fails", false):
			dragon_out = true
			dragon_came.emit()
		if time_remaining <= 0.0:
			_trigger_night()
			return

	weather_timer -= delta
	if weather_timer <= 0.0:
		_next_weather()


## 0 at the start of the day ... LIGHT_STAGES - 1 in its last part (and through the night). User
## request (the night's own clock): the first stages share the day up to the dragon (DRAGON_AT) -
## the last, the darkest, is the dragon's walk to the night.
func light_stage() -> int:
	if is_night:
		return LIGHT_STAGES - 1
	if day_duration <= 0.0:
		return 0
	var p := day_progress()
	if p >= DRAGON_AT:
		return LIGHT_STAGES - 1
	return clampi(int(p / DRAGON_AT * (LIGHT_STAGES - 1)), 0, LIGHT_STAGES - 2)


## How far through the day (0 at the start, 1 at the night).
func day_progress() -> float:
	return 1.0 - time_remaining / day_duration if day_duration > 0.0 else 0.0


## How far from the dragon's coming to the night (0..1; 0 before it).
func patrol_progress() -> float:
	return clampf((day_progress() - DRAGON_AT) / (1.0 - DRAGON_AT), 0.0, 1.0)


## Is the day's clock running? Fishing, and (user request: the quota made early, the night still
## comes - the ferry open, what's next the traveller's to choose) once it's made too; not in a
## level whose night is its end (there the quota made, it's over).
func ticking() -> bool:
	if day_phase == DayPhase.FISHING:
		return true
	return day_phase == DayPhase.ESCAPE and not Campaign.rules.get("night_fails", false)


func start_run() -> void:
	run_started = true
	# (Mr. Croc by the camp's water, or not, rolled afresh for the next time back)
	CrocQuests.here_roll = -1
	run_id = "%d:%d" % [int(Time.get_unix_time_from_system()), Time.get_ticks_usec()]
	Profile.found_this_run.clear()
	# User request: the fish packed in the bag at home (taken out of the tank)
	# go on the run - those that fit; the rest back to the warehouse.
	for fish in Profile.pack_fish:
		if Inventory.fits_with(null, [Inventory.fish_item(fish)]):
			add_carried_fish(fish)
		else:
			Profile.stash_fish.append(fish)
	Profile.pack_fish = []
	# User request (活魚扣): the fish hung on the clasps go too - they take no bag room.
	for fish in Profile.clasp_fish:
		fish["clasped"] = true
		add_carried_fish(fish)
	Profile.clasp_fish = []
	# The fish box's (put in at camp): taken along if the box is - worn or in the bag (a box with
	# fish in it, left in the warehouse, into the bag if there's room - Profile.carry_oxy_box).
	if not Profile.oxy_stock.is_empty():
		Profile.carry_oxy_box()
	if Profile.box_goes():
		for fish in Profile.oxy_stock:
			fish["brought"] = true
			oxy_fish.append(fish)
		Profile.oxy_stock = []
	# (kept apart: a lost night, or leaving, gives these back)
	for fish in carried_fish:
		fish["brought"] = true
	Profile.note_run_brought(carried_fish + oxy_fish)
	_start_weather()


## The run's weather as Campaign.rules.weather says: a schedule first (a
## level's fog then fish run...), then "random", "mild" (no storms),
## "stormy" or "clear".
var _weather_plan: Array = []
## ("random", "mild", "stormy", "foggy", "clear" - or its own odds {KIND: share})
var _weather_mode: Variant = "random"


func _start_weather() -> void:
	_weather_plan = Campaign.weather_plan()
	_weather_mode = "random"
	_next_weather(true)


func _next_weather(first := false) -> void:
	while not _weather_plan.is_empty() and (_weather_plan[0] is String or _weather_plan[0] is Dictionary):
		_weather_mode = _weather_plan.pop_front()
	if not _weather_plan.is_empty():
		var step: Array = _weather_plan.pop_front()
		_set_weather(Weather[step[0]], float(step[1]), first)
	elif _weather_mode is String and _weather_mode == "clear":
		_set_weather(Weather.CLEAR, INF, first)
	elif first:
		_set_weather(Weather.CLEAR, randf_range(WEATHER_MIN_DURATION, WEATHER_MAX_DURATION), true)
	else:
		_roll_weather()


func _set_weather(kind: int, seconds: float, quiet: bool) -> void:
	weather = kind
	weather_timer = seconds
	weather_changed.emit(Weather.keys()[weather])
	if not quiet or kind != Weather.CLEAR:
		_announce_weather()


## The fish box's rules live in FishHoldings; these are its run-side doors (and what the tests
## and older callers use).
func oxy_items(list := oxy_fish) -> Array:
	return FishHoldings.box_items(list)


func oxy_placed(list := oxy_fish) -> Array:
	return FishHoldings.box_placed(list)


func _oxy_arrange(list: Array) -> bool:
	return FishHoldings.box_arrange(list)


func _oxy_holds(list: Array, placed: Array) -> bool:
	return FishHoldings.box_holds(list, placed)


## A carried fish into the box (in the bag or worn): "" if done, else why not. `cell` (-1: laid in
## by the system).
func oxy_put(index: int, cell := Vector2i(-1, -1)) -> String:
	return FishHoldings.in_run().put_in_box(carried_fish, index, cell)


func oxy_move(index: int, cell: Vector2i, turn := false, list := oxy_fish) -> String:
	return FishHoldings.box_move(list, index, cell, turn)


func oxy_rotate(index: int, list := oxy_fish) -> String:
	return FishHoldings.box_rotate(list, index)


## A fish out of the box, into what's carried (if it fits the bag).
func oxy_take(index: int) -> String:
	return FishHoldings.in_run().take_from_box(index)


## The fish carried: their vitality and freshness run down (FishLife); a
## word when one dies or rots.
func _age_fish(delta: float) -> void:
	for fish in carried_fish:
		var said := FishLife.tick(fish, delta, is_night)
		if said == "died":
			push_message("%s 死掉了" % fish.get("name", "魚"))
			fish_changed.emit(fish)
		elif said == "rotted":
			push_message("%s 腐敗了" % fish.get("name", "魚"))
			fish_changed.emit(fish)


func add_carried_fish(fish: Dictionary) -> void:
	FishLife.ensure(fish)
	if not fish.has("uid"):
		fish["uid"] = _next_uid
		_next_uid += 1
	carried_fish.append(fish)
	inventory_updated.emit(carried_fish)


## User request (誘惑): the fish picked to be thrown as a lure, by its uid;
## -1 when none (or once it's gone - sacrificed, dropped, taken).
var lure_uid := -1
var _next_uid := 1


func lure_index() -> int:
	if lure_uid < 0:
		return -1
	for i in carried_fish.size():
		if int(carried_fish[i].get("uid", -2)) == lure_uid:
			return i
	lure_uid = -1
	return -1


func set_lure(index: int) -> void:
	# (a locked fish isn't thrown: Locks)
	if index >= 0 and index < carried_fish.size() and Locks.fish(carried_fish[index]):
		report(Locks.SAID)
		return
	lure_uid = int(carried_fish[index].get("uid", -1)) if index >= 0 and index < carried_fish.size() else -1


func drop_carried_at(index: int) -> Dictionary:
	if index < 0 or index >= carried_fish.size():
		return {}
	var fish: Dictionary = carried_fish[index]
	# (user request: a locked one isn't put down, thrown or tossed - Locks)
	if Locks.fish(fish):
		report(Locks.SAID)
		return {}
	carried_fish.remove_at(index)
	inventory_updated.emit(carried_fish)
	return fish


func drop_one_carried() -> Dictionary:
	if carried_fish.is_empty():
		return {}
	var fish: Dictionary = carried_fish.pop_back()
	inventory_updated.emit(carried_fish)
	return fish


## Design doc request: sacrificing is per-fish (one small progress bar
## each), not an instant bulk dump - see Player._handle_sacrifice().
func sacrifice_one() -> Dictionary:
	return sacrifice_at(0)


## User request: at the altar the player picks which fish to offer from
## the bag (Backpack's offering mode) - these, highest index first.
func sacrifice_many(indices: Array) -> Array:
	var order := indices.duplicate()
	order.sort()
	order.reverse()
	var out := []
	for i in order:
		var fish := sacrifice_at(int(i))
		if not fish.is_empty():
			out.append(fish)
	return out


func sacrifice_at(index: int) -> Dictionary:
	if index < 0 or index >= carried_fish.size():
		return {}
	var fish: Dictionary = carried_fish[index]
	# (user request: a locked one is never offered - Locks)
	if Locks.fish(fish):
		report(Locks.SAID)
		return {}
	carried_fish.remove_at(index)
	inventory_updated.emit(carried_fish)

	if fish.get("rotten", false):
		Campaign.stat("rotten_sacrifice")
		_trigger_rotten_sacrifice()
		return fish

	# (its worth - a dead one's by its freshness - and 信仰's share more)
	var value := FishLife.offer_value(fish)
	run_offered += 1
	quota_progress += value
	quota_updated.emit(quota_progress, quota_target)

	if quota_progress >= quota_target and day_phase == DayPhase.FISHING:
		_enter_escape_phase()
	elif day_phase == DayPhase.ESCAPE:
		# (offered with the quota already made - staying on to gamble: a level's star)
		Campaign.stat("offer_after_quota")
		_quota_since_offering += value
		if _quota_since_offering >= OFFERING_ADD_THRESHOLD:
			_quota_since_offering -= OFFERING_ADD_THRESHOLD
			_add_offering(true)

	return fish


func drop_all_carried() -> int:
	if carried_fish.is_empty():
		return 0
	var count := carried_fish.size()
	carried_fish.clear()
	inventory_updated.emit(carried_fish)
	return count


func steal_one_carried() -> Dictionary:
	if carried_fish.is_empty():
		return {}
	var idx := randi() % carried_fish.size()
	var fish: Dictionary = carried_fish[idx]
	carried_fish.remove_at(idx)
	inventory_updated.emit(carried_fish)
	return fish


func escape() -> void:
	if day_phase != DayPhase.ESCAPE:
		return

	var safe_offerings: Array = offering_pool.filter(func(o): return not o.is_evil and not o.taken)
	var message: String
	if safe_offerings.is_empty():
		# (the pool empty: the smallest of bones, for the crossing)
		message = "成功逃離！供品池已空，祭壇只留下" + _take_bone(BASELINE_BONE)
	else:
		var picked: Dictionary = safe_offerings[randi() % safe_offerings.size()]
		picked.taken = true
		if picked.rarity in ["rare", "epic"]:
			Campaign.stat("offering_rare")
		if picked.rarity == "epic":
			Campaign.stat("offering_epic")
		# User request: the offering's bone, taken home (a glowing one's affixes rolled as it's taken)
		var id: String = Bones.make_glow(str(picked.glow)) if picked.has("glow") else str(picked.get("bone", BASELINE_BONE))
		message = "成功逃離！祭壇給了你" + _take_bone(id)
		offering_pool_updated.emit(offering_pool, evil_count)
	# User request: now and then - very seldom - one of the twelve zodiac coins besides (Zodiac).
	var coin := Zodiac.roll()
	if coin != "":
		run_coin = coin
		match Profile.give_bone(coin):
			"bag":
				message += "。祭壇深處還閃著一枚%s，放進了背包！" % Zodiac.name_of(coin)
			"storage":
				message += "。祭壇深處還閃著一枚%s，送回了倉庫！" % Zodiac.name_of(coin)
			_:
				message += "。祭壇深處還閃著一枚%s，背包和倉庫都滿了，直接賣了 %d 金幣" % [Zodiac.name_of(coin), Zodiac.PRICE]

	end_run(true, message)


func reset_run() -> void:
	last_cause = ""
	stat_buffs.clear()
	stat_event.clear()
	quota_progress = 0.0
	carried_fish.clear()
	run_catches.clear()
	run_offered = 0
	run_bone = ""
	run_coin = ""
	oxy_fish.clear()
	lure_uid = -1
	day_over = false
	day_phase = DayPhase.FISHING
	offering_pool.clear()
	evil_count = 0
	run_over = false
	_quota_since_offering = 0.0
	quota_target = float(Campaign.rules.quota)
	day_duration = float(Campaign.rules.day) * (DAY_PACE if Campaign.rules.get("night_fails", false) else HUNT_PACE)
	time_remaining = day_duration
	_light_stage = 0
	dragon_out = false
	night_time = 0.0
	dark_fell = false
	is_night = false
	run_started = false
	has_heart = false
	ghost_interferences = 0
	_ghost_quiet = 0.0
	ghost_haunter = null
	weather = Weather.CLEAR
	weather_timer = randf_range(WEATHER_MIN_DURATION, WEATHER_MAX_DURATION)
	weather_changed.emit("CLEAR")
	for ghost in _extra_ghosts:
		if is_instance_valid(ghost):
			ghost.queue_free()
	_extra_ghosts.clear()
	for ghost in get_tree().get_nodes_in_group("ghosts"):
		ghost.frenzy_timer = 0.0
	inventory_updated.emit(carried_fish)
	quota_updated.emit(quota_progress, quota_target)
	day_phase_changed.emit("FISHING")
	offering_pool_updated.emit(offering_pool, evil_count)
	push_message("重新開始新的一輪")


## Single place every ending path (escape, evil wipe, night catch) funnels
## through, so `run_over` only ever flips once and run_ended only fires once.
func end_run(success: bool, message: String) -> void:
	if run_over:
		return
	run_over = true
	Profile.clear_run_brought()
	day_phase = DayPhase.DONE
	day_phase_changed.emit("DONE")

	var final_message := message
	last_return = "escaped" if success else "lost"
	if last_cause != "caught":
		last_cause = "escaped" if success else "lost"
	if success:
		final_message += _bring_fish_home()
		final_message += _guide_gift()
		# User request (Camp v2): an escape counts toward the tents and
		# lifts the spirit.
		Profile.record_escape()
		Profile.add_spirit(10.0)
	else:
		# Design doc §8: on failure, carried fish are lost outright, never sold;
		# user request: so is gear found on the map - what was brought stays.
		# (The first chapter's levels are safe: nothing's lost there.)
		final_message += _return_brought_weak()
		carried_fish.clear()
		oxy_fish.clear()
		inventory_updated.emit(carried_fish)
		if not Campaign.rules.safe:
			Profile.lose_found_gear()

	run_ended.emit(success, final_message)


## User request: the guide fish in the tank, a night escaped: now and then
## it brings back an eye (an eye item, at random, to the warehouse).
func _guide_gift() -> String:
	if not is_night:
		return ""
	var text := ""
	for _i in FishLife.count_trait(Profile.tank, "guide"):
		if Abilities.roll(FishLife.GUIDE_CHANCE):
			var id: String = FishLife.GUIDE_EYES.pick_random()
			Profile.add_stored(id, 1)
			text += "\n引路魚帶回了一個%s" % Items.name_of(id)
	return text


## User request (weak fish): a lost night - the fish brought from the camp
## come back, weak (to the bag); what was found or caught is gone.
func _return_brought_weak() -> String:
	var back := 0
	# (user request: the live fish box's fish go back in the box - weak, but there they don't run
	# down, so they won't die: no warning for them)
	var home_box := Profile.box_goes()
	for fish in oxy_fish:
		if not fish.get("brought", false) or not home_box:
			continue
		fish.erase("brought")
		if FishLife.state(fish) == "alive":
			FishLife.make_weak(fish)
		Profile.oxy_stock.append(fish)
		back += 1
	for fish in carried_fish + oxy_fish:
		if not fish.get("brought", false):
			continue
		fish.erase("brought")
		if fish.get("clasped", false):
			# (back on its hook, weak if it was alive)
			if FishLife.state(fish) == "alive":
				FishLife.make_weak(fish)
			Profile.return_clasped(fish)
			back += 1
			continue
		if FishLife.state(fish) == "alive":
			FishLife.make_weak(fish)
			Profile.put_in_pack(fish)
			if fish.get("weak", false):
				Profile.weak_news.append(fish.get("name", "魚"))
			back += 1
		elif Profile.add_to_fish_box(fish):
			back += 1
	if back == 0:
		return ""
	return "\n帶出去的魚撿回了 %d 條" % back


## User request (fish tank): the fish carried out of a run go into the
## fish tank at home (Profile.tank) - the living ones, to be looked at, sold
## or traded there; any the tank has no room for are sold. User request
## (vitality): the dead ones can only be sold to the merchant (Profile.fish_box),
## and the rotten ones are brought home too (no use yet). What to tell the
## player.
func _bring_fish_home() -> String:
	var kept := []
	var sold := 0
	var dead := 0
	var rotten := 0
	var lost := 0
	# User request: the live fish box's fish are kept on purpose (or were taken along in it) -
	# home they stay in the box, as the clasp's stay on their hooks; only the bag's are sorted out
	# (the living to the tank, the dead to the bucket). (The box gone - none home: sorted too.)
	var boxed := 0
	var home_box := Profile.box_goes()
	var sort := carried_fish.duplicate()
	for fish in oxy_fish:
		fish.erase("brought")
		if home_box:
			Profile.oxy_stock.append(fish)
			boxed += 1
		else:
			sort.append(fish)
	for fish in sort:
		fish.erase("brought")
		if fish.get("clasped", false):
			# (the clasp's fish go home on their hook, alive or not)
			Profile.return_clasped(fish)
			continue
		match FishLife.state(fish):
			"alive":
				if Profile.add_to_tank(fish):
					kept.append(fish.get("name", "魚"))
				else:
					sold += FishLife.sale_value(fish)
			"dead":
				if Profile.add_to_fish_box(fish):
					dead += 1
				else:
					sold += FishLife.sale_value(fish)
			_:
				if Profile.add_to_fish_box(fish):
					rotten += 1
				else:
					lost += 1
	carried_fish.clear()
	oxy_fish.clear()
	inventory_updated.emit(carried_fish)
	if sold > 0:
		Profile.add_gold(sold)
	var text := ""
	if not kept.is_empty():
		text += "\n將 %s 放進魚缸" % "、".join(kept)
	if sold > 0:
		text += "\n魚缸或魚桶滿了，其餘的漁獲賣了 %d 金幣" % sold
	if dead > 0:
		text += "\n死掉的魚 %d 條放進魚桶" % dead
	if boxed > 0:
		text += "\n活魚箱裡的 %d 條魚留在箱裡" % boxed
	if rotten > 0:
		text += "\n腐敗的魚 %d 條帶回來了（目前沒有用處）" % rotten
	if lost > 0:
		text += "\n腐敗的魚丟掉了 %d 條" % lost
	return text


## User feedback: periodic weather - mostly clear, but fog (dims/shrinks
## visibility), storms (ghosts more dangerous, water ghost more likely) and
## fish runs (better odds map-wide) each take a turn for a while.
func _roll_weather() -> void:
	var odds := weather_odds(_weather_mode, MapGenerator.current_theme)
	var roll := randf()
	var new_weather := Weather.CLEAR
	var acc := 0.0
	for kind in odds:
		acc += float(odds[kind])
		if roll < acc:
			new_weather = Weather[kind]
			break

	weather = new_weather
	weather_timer = randf_range(WEATHER_MIN_DURATION, WEATHER_MAX_DURATION)
	weather_changed.emit(Weather.keys()[weather])
	_announce_weather()


## Each weather's odds of being the next (the rest clear) - by the run's weather mode ("random",
## "mild" no storms, "stormy", "foggy", or its own odds {KIND: share}) and the map's style (the
## desert's sandstorms, the coasts' sea fog; no rain on the snow - its storm's a blizzard).
static func weather_odds(mode: Variant, theme: String) -> Dictionary:
	if mode is Dictionary:
		return mode
	var odds := {"FOG": WEATHER_FOG_WEIGHT, "STORM": WEATHER_STORM_WEIGHT, "FISH_RUN": WEATHER_FISH_RUN_WEIGHT,
		"DRIZZLE": WEATHER_DRIZZLE_WEIGHT}
	if mode == "mild":
		odds.STORM = 0.0
	elif mode == "stormy":
		odds = {"FOG": 0.12, "STORM": 0.45, "FISH_RUN": 0.13, "DRIZZLE": 0.1}
	elif mode == "foggy":
		odds = {"FOG": 0.3, "DENSE_FOG": 0.18, "STORM": 0.08, "FISH_RUN": 0.12, "DRIZZLE": 0.1}
	if theme == "desert":
		odds.FOG = float(odds.get("FOG", 0.0)) * 0.4
		odds.DRIZZLE = float(odds.get("DRIZZLE", 0.0)) * 0.3
		odds.SANDSTORM = WEATHER_SANDSTORM_WEIGHT * (1.6 if mode == "stormy" else (0.0 if mode == "mild" else 1.0))
	elif theme.begins_with("coast"):
		odds.FOG = float(odds.get("FOG", 0.0)) * 0.5
		odds.SEA_FOG = WEATHER_SEA_FOG_WEIGHT * (1.8 if mode == "foggy" else 1.0)
	if theme.begins_with("snow"):
		odds.erase("DRIZZLE")
	return odds


## Fog of one kind or another (the view closes in); rain falling (a drizzle or a storm).
func foggy() -> bool:
	return weather in [Weather.FOG, Weather.DENSE_FOG, Weather.SEA_FOG]


func rainy() -> bool:
	return weather in [Weather.STORM, Weather.DRIZZLE]


func _announce_weather() -> void:
	match weather:
		Weather.DRIZZLE:
			push_message("下起了小雨...")
			report("小雨", "info")
		Weather.DENSE_FOG:
			push_message("濃霧湧來，幾乎看不見前方...")
			report("濃霧，視野很差", "info")
		Weather.SANDSTORM:
			push_message("沙塵暴來了！風沙遮住了視線")
			report("沙塵暴，視野變差")
		Weather.SEA_FOG:
			push_message("海霧從海面漫上來...")
			report("海霧，靠海處看不清", "info")
		Weather.FOG:
			push_message("起霧了，視野變差...")
			report("起霧了，視野變差", "info")
		Weather.STORM:
			push_message("風雨變大，水鬼變得更加活躍！")
			report("暴風雨，水鬼更活躍了")
		Weather.FISH_RUN:
			push_message("魚汛來了！這段時間更容易釣到魚")
			report("魚汛來了！更容易上鉤", "good")
		Weather.CLEAR:
			push_message("天氣恢復平靜")
			report("天氣恢復平靜", "info")


## The dragon at the camp's oil: every fire out (and none lit again this run - FuelStation).
func douse_camp() -> void:
	if dark_fell:
		return
	dark_fell = true
	for station in get_tree().get_nodes_in_group("fuel_stations"):
		station.total_fuel = 0.0
		station._refresh_label()
	camp_doused.emit()
	push_message(DOUSED_SAID)
	report(DOUSED_SAID)


## How long the hunt has till the camp's doused (s; 0 once it is).
func doom_left() -> float:
	return maxf(day_duration * DOOM_AFTER - night_time, 0.0) if not dark_fell else 0.0


func _trigger_night() -> void:
	is_night = true
	if Campaign.rules.night_fails:
		# A level with nothing deadly in the dark: the night is the end.
		report("天黑了，渡石沒有亮起來")
		end_run(false, "天黑了，額度沒有補滿，渡石沒有亮起來……\n下次早一點開始獻祭吧。")
		return
	night_fell.emit()
	# (the dragon's own word, if it's out on this map - BigGhost)
	if not Campaign.rules.get("big_ghost", true):
		push_message("時間到了...夜晚降臨，鬼進入獵殺模式！")
		report("夜晚降臨，鬼開始獵殺！")


func grant_heart() -> void:
	has_heart = true
	push_message("拿到心臟了！關鍵時刻能救你一命")


## User request (Camp v2): not free of the big ghost's grip in time - the
## run is lost and the traveller wakes back at the camp, shaken.
const CAUGHT_SPIRIT := 25.0
## Why the last run ended ("caught": taken by the big ghost), for the end
## screen.
var last_cause := ""


func caught() -> void:
	if run_over:
		return
	last_cause = "caught"
	# User request (12/5): it is the dragon that catches you - called the dragon everywhere the player reads
	# it, no longer the big ghost or the dragon-ghost (the little ghosts and water ghosts stay ghosts).
	if Campaign.rules.safe:
		end_run(false, "被龍抓住了……眼前一黑。\n醒來時已經躺在營火邊。" + _kept_news_words())
		return
	Profile.add_spirit(-CAUGHT_SPIRIT)
	end_run(false, "被龍抓住了……眼前一黑。\n醒來時已經躺在營火邊，精神 -%d" % int(CAUGHT_SPIRIT) + _kept_news_words())


## User request (12/6: "維持，但是要合理解釋為什麼魚貨會消失，文物不會"): records found this run are kept, the fish
## gone - the dragon puts back only what holds the place's time (the fish's to its water; the traveller to the
## camp they set out from - docs/WORLD.md), and words hold none. Said as it is; the first time, Willow's one line
## that doesn't give it away (the why is the reader's in chapter 9: 10A-23, 9B-23).
func _kept_news_words() -> String:
	if Campaign.value("news_found") <= 0.0:
		return ""
	var words := "\n帶著的魚不見了，找到的紀錄還在身上。"
	if not Profile.news.get("kept_told", false):
		Profile.news["kept_told"] = true
		Profile._save()
		words += "\n老龜說過：「魚是那片水的，紀錄不是。」"
	return words


func use_heart() -> bool:
	if not has_heart:
		return false
	has_heart = false
	Campaign.stat("heart_used")
	return true


func push_message(text: String) -> void:
	message_posted.emit(text)


func report(text: String, tone := "warn") -> void:
	event_reported.emit(text, tone)


func _enter_escape_phase() -> void:
	day_over = true
	day_phase = DayPhase.ESCAPE
	day_phase_changed.emit("ESCAPE")
	day_cleared.emit()
	var count := randi_range(3, 5)
	for _i in range(count):
		_add_offering(false)
	if Campaign.rules.escalate:
		_escalate_threat()
	push_message("額度已滿！鬼群警覺起來了 - 前往逃離點離開，或繼續釣魚賭更好的供品")
	report("額度滿了！可以去渡石離開", "good")


## Design doc request: meeting quota also raises the stakes of staying -
## another ghost joins the hunt and every ghost goes into a lasting
## frenzy, so escaping isn't a formality and farming more offerings is a
## real gamble, not a free lunch.
func _escalate_threat() -> void:
	_spawn_extra_ghost()
	for ghost in get_tree().get_nodes_in_group("ghosts"):
		ghost.enter_frenzy(ESCALATION_FRENZY_DURATION)


func _spawn_extra_ghost() -> void:
	var main: Node = get_tree().current_scene
	if main == null:
		return
	var ghost: Node2D = GHOST_SCENE.instantiate()
	var player: Node2D = main.get_node_or_null("Player")
	var pos := Vector2(
		randf_range(GHOST_SPAWN_MARGIN, Player.WORLD_WIDTH - GHOST_SPAWN_MARGIN),
		randf_range(GHOST_SPAWN_MARGIN, Player.WORLD_HEIGHT - GHOST_SPAWN_MARGIN)
	)
	if player:
		var tries := 0
		while pos.distance_to(player.global_position) < GHOST_SPAWN_MIN_PLAYER_DIST and tries < 10:
			pos = Vector2(
				randf_range(GHOST_SPAWN_MARGIN, Player.WORLD_WIDTH - GHOST_SPAWN_MARGIN),
				randf_range(GHOST_SPAWN_MARGIN, Player.WORLD_HEIGHT - GHOST_SPAWN_MARGIN)
			)
			tries += 1
	ghost.position = pos
	main.add_child(ghost)
	_extra_ghosts.append(ghost)


## Design doc request: a rotten fish sacrificed at the altar gambles on one
## of three outcomes instead of normal quota value - an exclusive hotspot,
## the ghosts turning more dangerous for a while, or a forced evil offering
## dropped straight into the pool.
func _trigger_rotten_sacrifice() -> void:
	var roll := randf()
	if roll < ROTTEN_HOTSPOT_CHANCE:
		var hotspot: Node = get_tree().current_scene.get_node_or_null("Hotspot")
		if hotspot:
			hotspot.force_relocate()
		push_message("腐敗供品引來了魚群，附近浮現一處限定漁場！")
	elif roll < ROTTEN_HOTSPOT_CHANCE + ROTTEN_FRENZY_CHANCE:
		for ghost in get_tree().get_nodes_in_group("ghosts"):
			ghost.enter_frenzy(ROTTEN_FRENZY_DURATION)
		push_message("腐敗供品讓鬼變得更加活躍、更快了...")
	else:
		_add_offering(false, true)
		push_message("腐敗供品召喚出了一份邪惡供品...")


func _add_offering(is_bonus: bool, force_evil: bool = false) -> void:
	# User request (the altar's reward): each offering is a bone, drawn - the dearer the rarer
	# (Bones.draw; the extra ones after the quota draw the dear ones likelier); the glowing bone the
	# rarest of all. Its colour by its price (a glowing one's own rarity); an evil one gives none.
	var drawn := Bones.draw(is_bonus)
	var rarity: String = str(drawn.glow) if drawn.has("glow") else Bones.rarity(str(drawn.bone))
	if drawn.has("glow"):
		# (a glowing one is never in the commonest band: its evil odds a rare's, an epic one's an epic's)
		rarity = "epic" if rarity == "epic" else "rare"

	var evil_chance: float = RARITY_EVIL_CHANCE[rarity]
	var is_evil := force_evil or randf() < evil_chance
	if not Campaign.rules.evil:
		is_evil = false
	if is_evil and not is_bonus and not force_evil and evil_count >= MAX_STARTING_EVIL:
		is_evil = false

	var offering := {"rarity": rarity, "is_evil": is_evil, "value": 0 if is_evil else Bones.price(str(drawn.get("bone", ""))), "taken": false}
	if not is_evil:
		if drawn.has("glow"):
			offering["glow"] = str(drawn.glow)
			offering["value"] = int(Bones.GLOW_PRICES[str(drawn.glow)])
		else:
			offering["bone"] = str(drawn.bone)
	offering_pool.append(offering)
	if is_evil:
		evil_count += 1

	offering_pool_updated.emit(offering_pool, evil_count)

	if evil_count >= MAX_EVIL and not run_over:
		_fail_run()


func _fail_run() -> void:
	end_run(false, "邪惡供品累積到 3 個，你沒能逃出去，一無所獲")


## A bone given (Profile.give_bone) - its name, worth and where it went, for the message.
func _take_bone(id: String) -> String:
	var name := Items.name_of(id)
	if Bones.is_glow(id):
		name += "（%s）" % UiKit.rarity_name(Bones.rarity(id))
	var gold := Bones.price(id)
	run_bone = id
	match Profile.give_bone(id):
		"bag":
			return "%s（%d 金幣），放進了背包" % [name, gold]
		"storage":
			return "%s（%d 金幣），背包滿了，送回倉庫" % [name, gold]
	return "%s，背包和倉庫都滿了，直接賣了 %d 金幣" % [name, gold]


## An offering's name in the pool (its bone's; a glowing one by its rarity).
func offering_name(o: Dictionary) -> String:
	if o.get("is_evil", false):
		return "邪惡供品"
	if o.has("glow"):
		return "%s（%s）" % [Bones.GLOW_NAME, UiKit.rarity_name(str(o.glow))]
	return Bones.name_of(str(o.get("bone", BASELINE_BONE)))


func _rarity_label(rarity: String) -> String:
	match rarity:
		"common":
			return "普通"
		"rare":
			return "稀有"
		"epic":
			return "史詩"
		_:
			return rarity
