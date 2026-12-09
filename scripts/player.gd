class_name Player
extends CharacterBody2D

signal state_changed(new_state: String)
signal cast_started(target_pos: Vector2, tier: String)
signal bite_started()
signal hook_success()
signal catch_success(fish: Dictionary)
signal catch_failed(reason: String)
signal line_cleared()
signal sacrifice_progress_updated(progress: float)
## A test nibble on the bait before the real bite (fake: a full-looking dunk
## meant to bait an early strike) - see the fishing difficulty plan.
signal nibble(fake: bool)
## Something happened in the fight (FishFight event: run, side_run, jump,
## dive, dive_saved, enrage).
signal fight_event(kind: String)
## User request: the character's own ability went off (Abilities): which,
## where (the thing found, the fish...), and what of (a find's name).
signal ability_triggered(kind: String, at: Vector2, note: String)

enum State { IDLE, CHARGING, WAITING, BITE, REELING }
enum FishingMode { BOBBER, LURE }

## User feedback: 20% slower (was 140).
const SPEED := 112.0
## User request: no wading at all any more - the player's feet stay on dry
## land, except out along docks, stairs and boardwalks (Dock walkways).
## Rare zones stay fully solid.
const FEET := Vector2(0, 8)
## User feedback: charging was too quick - 30% slower (was 1.2 s), then
## another 50% slower.
const MAX_CHARGE_TIME := 2.34
const MIN_CAST_DIST := 40.0
## User request: only cast from near the water - no further than this from
## its edge; and with a line out, walk further than REEL_IN_SHORE_RANGE
## from it and the line is reeled in (a fish on it gets away).
const CAST_SHORE_RANGE := 90.0
const REEL_IN_SHORE_RANGE := 150.0
const MAX_CAST_DIST := 340.0
const MOVE_REEL_PENALTY := 0.5
## The map's size: the full map, or a campaign level's smaller one
## (Campaign sets these before the run's scene loads).
static var WORLD_WIDTH := 2400.0
## How near the map's edge one may walk (px): further in in 3D, where the
## edge is a wall of tall pines (RunView3D.EDGE).
var edge := 16.0
static var WORLD_HEIGHT := 1350.0
const START_BAIT := 0
const START_LURES := 5

## Design doc request: carrying more fish weighs the player down; each
## fish drops speed a bit further, floored so it's slow, never frozen.
const WEIGHT_SPEED_PENALTY := 0.05
const MIN_SPEED_RATIO := 0.4

## Design doc request: reeling a lure in is player-paced, not an automatic
## countdown - holding retrieves steadily, each tap also nudges it a bit
## for fine, "點收" control when you want to go slower.
## User feedback: each tap reeled in far too much to feel like fishing -
## both cut to about a quarter.
const LURE_HOLD_RATE := 0.25
const LURE_CLICK_AMOUNT := 0.03
## (the retrieve's pace against LURE_HOLD_RATE: the stick held still; the
## fastest cranking)
const LURE_STILL_PACE := 0.3
const LURE_FAST_PACE := 1.8
## User feedback: lure bites all came right at the end, by the player -
## a fish strikes somewhere along the retrieve (this share of the way in).
const LURE_BITE_RANGE := Vector2(0.15, 0.85)
## User request: a lure's bite shows which way to strike, as the fight's
## sideways runs do (strike_dir: the rod swept across the fish's way, a
## little back toward the bank). Flicked the right stick (on a keyboard,
## Space with the way walked) how near it: under the first tier's degrees
## the fish is on and starts LURE_TRUE_WORN of its stamina down; then each
## tier's chance it's on (nothing off it); off by more, or a tap with no
## way at all, the last. Not struck in time, it's away.
## [degrees under, chance]
const LURE_STRIKE_TIERS := [[20.0, 1.0], [40.0, 0.8], [90.0, 0.7], [INF, 0.6]]
const LURE_TRUE_WORN := 0.1
## User request: struck without letting go of the stick - cranking the
## lure in, the bite comes, the thumb goes on to the way shown and stops
## there: the stick moved off where it was at the bite (LURE_MOVED), then
## held out (past LURE_FLICK) and still (turning under LURE_STILL rad/s)
## for LURE_DWELL s strikes that way. Let go mid-way, it strikes the way it
## last pointed. (The strike's time against a float's, the reading of the
## way taking a moment.)
const LURE_FLICK := 0.55
const LURE_MOVED := 0.35
const LURE_STILL := 3.0
const LURE_DWELL := 0.12
const LURE_STRIKE_TIME := 1.4
var strike_dir := Vector2.ZERO
var _strike_from := Vector2.ZERO
var _strike_last := Vector2.ZERO
var _strike_moved := false
var _strike_still := 0.0
## The last lure strike: how far off the way (deg; -1 none given), and
## whether it held.
var strike_off := -1.0
var _strike_press := false

## Design doc request: common water is easy to reach and cast into but
## pays worse; rare water pays much better for the precision (and risk -
## it's solid ground you can't stand on, see water_zone.gd) it takes to
## land a cast on it at all.
const COMMON_ZONE_VALUE_MULT := 0.7
const RARE_ZONE_VALUE_MULT := 2.2
const RARE_ZONE_RARE_CHANCE_BONUS := 0.25

## Design doc request: any cast can call up a "water ghost" that jumps a
## player standing too close to the water's edge - lost gear, a stolen
## fish, and a lingering status effect. Casting far from where you're
## standing doesn't save you; standing far from any water does.
const WATER_GHOST_CHANCE := 0.16
const WATER_GHOST_RANGE := 40.0
## ...and only when the cast lands this close in to the bank.
const WATER_GHOST_BOBBER_RANGE := 60.0
const WATER_GHOST_DEBUFF_DURATION := 4.0
## User decision: out on a dock (walkway over the water) the ghost has a
## harder time reaching you.
const DOCK_WATER_GHOST_MULT := 0.35
const ANIMAL_ATTACK_DEBUFF_DURATION := 2.5
const WATER_GHOST_SPEED_MULT := 0.55
## User request (the black spider): its bite sometimes poisons - a big
## slow-down for a while (no wobble, just heavy legs). Round 8: a snake's
## bite or a bee's sting too - how likely is the critter's (Critter.venom()).
const POISON_TIME := 8.0
const POISON_SPEED_MULT := 0.4
## A black spider caught is worth this many baits (the risk's reward).
const BLACK_SPIDER_BAIT := 2
## Round 8 (user request): the landing net in hand (worn in the off hand,
## held between casts - offhand_in_hand()) reaches a critter NET_REACH px
## off (bare-handed: standing on it) and halves the chance it bites or
## stings.
## User request: the net reaches further than a hand (px) - and holds on to
## the critter it was swept at a little past that as the net comes down.
## (user request: 30% less than it was - 80)
const NET_REACH := 56.0
const NET_HOLD := 1.4
## Caught bare-handed: a quick grab (no bending down - user request), this
## long (s) - RunView3D plays it.
const GRAB_TIME := 0.45
var grab_left := 0.0
var _scoop_target: Critter
const NET_VENOM_MULT := 0.5
## Round 8 (user request): what turns up under a rock or drops from a tree
## goes in the bag as a live bait (Profile.LIVE_BAITS) - by its flavor.
const FOUND_BAIT := {"蚯蚓": "worm", "蟲子": "cricket", "青蛙": "frog"}
## A weapon that defends (Profile.WEAPONS): the stagger it leaves.
const PARRY_DEBUFF_DURATION := 0.8
## Chopping: how close to a trunk.
const CHOP_REACH := 34.0

## User feedback: a cast shouldn't guarantee a bite - most of the time
## something takes it, but sometimes nothing's interested (a bobber just
## sits there) or, bobber-only, a fish nibbles the bait clean off early
## without ever giving a real bite to hook.
enum CastOutcome { BITE, TIMEOUT, BAIT_STOLEN }
const NO_BITE_CHANCE := 0.22
const HOTSPOT_NO_BITE_MULT := 0.4

## User decision (fishing difficulty plan): each species fights at a
## difficulty (FishData.DIFFICULTY) - test nibbles before the real bite,
## the strike window, and the whole fight (FishFight: stamina, runs
## straight or sideways, leaps, dashes for cover, berserk masters).
## Seconds between nibbles:
const NIBBLE_GAP := Vector2(0.9, 1.8)

## User feedback: rarity should go a step further than common/rare - a
## small chance for a rare catch to be upgraded to a legendary "epic" fish
## (see FishData.pool_for()'s "epic" pools), worth much more and fights harder
## still on top of the normal rare-catch difficulty bump.
const EPIC_CHANCE_OF_RARE := 0.18

## User feedback: bait flavor from roadside rummaging should actually do
## something, not just be a message string - each type biases the very
## next cast one way, then gets used up regardless of what happens.
const BAIT_FLAVOR_WORM := "蚯蚓"
const BAIT_FLAVOR_BUG := "蟲子"
const BAIT_FLAVOR_FROG := "青蛙"
## User request: critters (see Critter) can be caught as bait. Rats,
## snakes and the beach's crabs are "big bait": a rare catch is twice as
## likely to turn epic.
const BIG_BAIT_FLAVORS := ["老鼠", "蛇", "螃蟹", "小活魚", "活青蛙"]
## User request (the shop's live frog and spider): the frog is big bait that
## also draws rare fish like a caught frog; the spider halves empty casts
## (as bugs do) and fake bites.
const BAIT_FLAVOR_LIVE_FROG := "活青蛙"
const BAIT_FLAVOR_SPIDER := "蜘蛛"

## User feedback: weather (see GameState.Weather) should color the fishing
## odds too - a fish run is a reliably better window, a storm makes the
## water ghost more likely to actually catch someone standing too close.
const FISH_RUN_WEATHER_NO_BITE_MULT := 0.5
const FISH_RUN_WEATHER_RARE_BONUS := 0.08
const STORM_WATER_GHOST_MULT := 1.6

const DROPPED_FISH_SCENE := preload("res://scenes/dropped_fish.tscn")

var state: State = State.IDLE
var aim_dir: Vector2 = Vector2.DOWN
var charge_time: float = 0.0
var cast_target: Vector2 = Vector2.ZERO
var current_tier: String = "near"
var tier_data: Dictionary = {}
var wait_timer: float = 0.0
var bite_timer: float = 0.0
var progress: float = 0.0
var tension: float = 0.0
var in_altar_zone: bool = false
var in_escape_zone: bool = false
var in_fuel_zone: bool = false
var in_dropped_fish_zone: bool = false
var in_rock_zone: bool = false
var in_critter_zone: bool = false
var current_noise_radius: float = 0.0
var cast_jittered: bool = false
var retrieve_progress: float = 0.0
var cast_water_zone: WaterZone
var water_ghost_timer: float = 0.0
## Poisoned (a black spider's bite): seconds left, see POISON_SPEED_MULT.
var poison_timer: float = 0.0
## User request: the player's moves (the user's Mixamo clips, PlayerVisual's
## moves sheet) - what it's doing for a moment (perform()): the move, how
## long it lasts, how long it has left. Walking off cuts it short.
var move_kind := ""
var move_time := 0.0
var move_left := 0.0
## Down on a knee at the 渡石 before slipping away (s; -1 not escaping).
const ESCAPE_KNEEL := 1.1
var _escape_left := -1.0
## User request (round 7): things used from the bag (Profile.USABLES,
## use_item()). The increase potion: VIGOR_TIME s running VIGOR_SPEED
## times as fast, the line's tension building VIGOR_STRAIN as fast in a
## fight. The ghost-ward potion: WARD_TIME s that no ghost comes within
## WARD_RADIUS (the big one can't grab, the floating ones give up, the
## water ghost won't rise). The eyes and the binoculars: GuideArrow
## pointing for GUIDE_TIME s - round 8 (user request): the eyeball at the
## 渡石, the golden eye (eye_altar) at the altar, the ghost eye at the
## nearest ghost (following it), the binoculars at the nearest water; the
## binoculars aren't used up, but wait BINOCULARS_COOLDOWN s after.
## User request: an eye used opens a 'true eye' over the head for a moment
## (TrueEye), looking the way; the arrow lies faint on the ground.
const VIGOR_TIME := 45.0
const VIGOR_SPEED := 1.3
const VIGOR_STRAIN := 0.75
const WARD_TIME := 30.0
const WARD_RADIUS := 110.0
const GUIDE_TIME := 20.0
const BINOCULARS_COOLDOWN := 60.0
const ALTAR_GUIDE := Color(1.0, 0.5, 0.42)
const STONE_GUIDE := Color(0.45, 1.0, 0.85)
const GHOST_GUIDE := Color(0.72, 0.6, 1.0)
const WATER_GUIDE := Color(0.45, 0.75, 1.0)
## The binoculars look past the water you're standing at (this close) to
## the next, if there's another.
const BINOCULARS_SKIP := 60.0
var vigor_timer := 0.0
var ward_timer := 0.0
var binoculars_cooldown := 0.0
## User request: the glow mushroom (Profile.USABLES "glow_mushroom") rubbed
## to crumbs and sprinkled over oneself (CRUMBLE_TIME s, the "crumble"
## move): a faint blue light all round for GLOW_TIME s - GLOW_RADIUS px
## (2.4 m) every way, the lamp's fan only reaching ahead; fading in, and
## out over its last GLOW_FADE s. RunView3D lights it (and the falling
## sparks); _glow_light in a 2D run.
const GLOW_TIME := 30.0
const GLOW_RADIUS := 65.0
const GLOW_FADE := 4.0
const GLOW_COLOR := Color(0.45, 0.72, 1.0)
const CRUMBLE_TIME := 1.8
## (the light comes on as the crumbs fall: this far through the crumble)
const GLOW_FROM := 0.55
var glow_timer := 0.0
var _glow_light: PointLight2D
var guide: GuideArrow
## User request: the off hand (Profile.offhand() - a weapon or the net) is
## held while the rod's on the back - between casts (offhand_in_hand()) -
## and hangs at the hip while fishing. A tap of the right stick (Q on a
## keyboard) swings it (swing()): a blade slashes at the beasts close by
## (they run), the hatchet or the machete chops a tree in reach, the net
## scoops a critter, the pistol fires at a beast ahead (GUN_RANGE, within
## GUN_CONE of the aim). A swing takes SWING_TIME, its blow landing
## SWING_HIT in; each wears the thing (Profile.wear_out). A press on the
## stick held past SWING_TAP, or dragged, draws the rod and casts instead.
const SWING_TIME := 1.0
const SWING_HIT := 0.6
## User request (3D): the off hand's thing is drawn from the hip only to
## use it (SWING_DRAW s), and each use is played out at its clip's own
## pace - the net's scoop, two blows of the axe, a slash, a shot - long
## enough to be seen: [whole time, when the blow lands] (s). The traveller
## stands to it meanwhile.
const SWING_DRAW := 0.35
## (user request: a rock kicked over - the Kick clip, 0.57 s, played a
## little slower, the stone tipping as the foot meets it; then a moment
## looking down at what's under it)
const ROCK_HEAVE_TIME := 1.7
const ROCK_HEAVE_AT := 0.55
const PICK_TIME := 1.8
## (user report: the net's scoop took so long the bait was gone before it
## came down - a quick sweep now; again, quicker still, and the bait aimed
## at freezes as the net comes over it - Critter.pin)
const SWINGS := {"slash": [1.0, 0.6], "chop": [2.3, 1.3], "scoop": [0.6, 0.25], "shoot": [1.0, 0.55],
	"shoo": [1.3, 0.45]}
## User request: walking about, a tap of the right stick (Q) with a beast
## come for you this near (SHOO_REACH px) and nothing in hand to drive it
## off with (a blade, the pistol), shoos it - stood, arms waved at it
## ("shoo", a swing of no thing), and the beasts that near run.
const SHOO_REACH := 170.0
const SWING_TAP := 0.2
const SWING_DRAG := 0.3
const SWING_REACH := 46.0
const GUN_RANGE := 220.0
const GUN_CONE := 0.5
## The swing on ("slash", "chop", "scoop", "shoot"; "" for none) and its
## seconds left.
var swing_kind := ""
var swing_left := 0.0
## (the swing on's whole time)
var swing_total := SWING_TIME
var _swing_landed := false
## Seconds the right stick's been pressed while the off hand's held (a tap
## swings; -1: not deciding).
var _stick_press := -1.0
## What the HUD warning names while water_ghost_timer runs - the water
## ghost, or an animal that caught up with you (see animal_attack()).
var affliction_text: String = "水鬼異常狀態中"
## Set by TouchControls while the cast button is dragged; wins over the aim
## stick. Zero when not in use.
var touch_aim := Vector2.ZERO
var cast_outcome: int = CastOutcome.BITE
var stolen_timer: float = 0.0
## While a run is on (seconds left) - the rod and camera shake with it.
var fish_run_active_time: float = 0.0
var fight: FishFight
## User request: a fish is reeled in by turning the right stick round and
## round like a reel's handle - the faster, the faster the line comes in
## (FishFight). crank: 0..1, CRANK_FULL turns a second flat out; eased
## (CRANK_EASE) so a stroke reads as a steady turn. The stick must be
## pushed out at least CRANK_REACH to turn it. Space on a keyboard cranks
## at FishFight.CRANK_NORMAL (with Shift, flat out).
const CRANK_FULL := 1.6
const CRANK_EASE := 7.0
## The crank asked for this frame, before its easing (turning_reel).
var crank_input := 0.0
## User report (a phone: turning the stick, the character didn't reel at
## all): the stick only moves when a touch event comes, not every frame -
## frames between showed it still and the reel stopped and started each
## frame. The hand goes on turning this long after the stick last turned.
const TURN_HOLD := 0.2
var _turn_left := 0.0
const CRANK_REACH := 0.35
var crank := 0.0
var _crank_angle := 0.0
var _crank_had := false
## User request: the fish's pull on the line (FishFight.swim_out, m/s) -
## by how hard it fights (DIFFICULTY's pull), rare and legendary fish,
## wild ones, and big ones off the far water. User feedback (the longer
## fights): eased so the legends can be brought in - from the far water
## with a better rod's longer line.
const SWIM_OUT := 0.7
const SWIM_OUT_RARE := 1.25
const SWIM_OUT_EPIC := 1.3
const SWIM_OUT_TRAIT := {"calm": 0.8, "normal": 1.0, "wild": 1.15}
const SWIM_OUT_FAR := 1.05
## The line on the reel (m): LINE_BASE, LINE_PER_TIER more each better rod.
const LINE_BASE := 40.0
const LINE_PER_TIER := 5.0
## World px to a m of line (as GuideArrow shows distances).
const PX_PER_M := 16.0
## Why the line last went, said with the loss (see _fail_catch()).
var _snap_note := ""
var difficulty_key := "novice"
var fish_habit := ""
var nibbles_left := 0
## Chance each test nibble is a fake dunk (the difficulty's, times the lure's).
var fake_chance := 0.0
var _nibbled := false
var _lure_nibbles: Array = []
## Where along this retrieve the fish strikes (a share of the way in).
var _lure_bite_at := 1.0
var pending_bait_flavor: String = ""
var is_epic_catch: bool = false
var fish_trait: String = "normal"
var current_fish_color: Color = Color(1, 0.85, 0.2)
## The species on the line (FishData.FISH id; "" for the heart).
var fish_id := ""

## Design doc §9.1/§9.2: base cast distance / reel speed plus the
## rod_distance / reel_power Profile upgrades, recomputed in reset_gear()
## since upgrades only change between runs.
var max_cast_dist: float = MAX_CAST_DIST
var reel_power_mult: float = 1.0

const SACRIFICE_DURATION := 0.6
var sacrifice_progress: float = 0.0

## User request: the big ghost drags the player off to its cage. While
## held (carried, then caged) the player can't move or fish; whoever holds
## them places them (BigGhost).
var held: bool = false

var _fuel_station: FuelStation
var _dropped_fish: DroppedFish
var _rock: FlipRock
var _critter: Critter
var _critter_hint_shown: bool = false
var _wait_duration: float = 1.0

## Design doc §4.2/§9.2: bobber is quiet, free, consumable bait; lure is a
## noisier, hands-busy active jig using durable gear you can't restock
## mid-run and can lose to interference.
var fishing_mode: FishingMode = FishingMode.BOBBER
var bait_count: int = START_BAIT
var lure_count: int = START_LURES
## User request (shop linkage): lure id (Profile.LURES) -> how many this run
## carries, and which one is on the line in lure mode.
var lure_stock: Dictionary = {}
var current_lure: String = ""

## Design doc §5.2/§5.3: rolled at cast time, revealed at bite time.
const NORMAL_RARE_CHANCE := 0.03
const FAR_RARE_CHANCE := 0.06
const HOTSPOT_RARE_CHANCE := 0.35
const HOTSPOT_HEART_CHANCE_DAY := 0.08
const HOTSPOT_HEART_CHANCE_NIGHT := 0.16
var is_rare_catch: bool = false
var is_heart_catch: bool = false
var caught_in_hotspot: bool = false

var _prev_action_held: bool = false
var _prev_use_held: bool = false
var _prev_mode_toggle_held: bool = false
var _key_prev_held: Dictionary = {}

@onready var facing_indicator: ColorRect = $FacingIndicator
@onready var _move_joystick: TouchJoystick = get_tree().current_scene.get_node("HUD/Panel/MoveJoystick")
@onready var _aim_joystick: TouchJoystick = get_tree().current_scene.get_node("HUD/Panel/AimJoystick")
@onready var _hotspot: Hotspot = get_tree().current_scene.get_node("Hotspot")


func _ready() -> void:
	add_to_group("player")
	GameState.interfered.connect(func(): cancel_channel("被鬼干擾"))
	# (user request: on the ground at the feet, under the character)
	guide = GuideArrow.new()
	guide.name = "Guide"
	guide.follow = self
	guide.position = FEET
	guide.visible = false
	add_child(guide)
	var cam: Camera2D = get_node_or_null("Camera2D")
	if cam != null:
		cam.limit_right = int(WORLD_WIDTH)
		cam.limit_bottom = int(WORLD_HEIGHT)
	# User request: the off hand's thing, in the hand or at the hip.
	var prop := OffhandProp.new()
	prop.name = "Offhand"
	add_child(prop)
	reset_gear()
	_set_state(State.IDLE)
	Profile.gear_broke.connect(_on_gear_broke)


## User request: worn out, a thing breaks - said, and it's gone.
func _on_gear_broke(id: String, item_name: String) -> void:
	Sfx.play("swipe_hit", -4.0)
	if id.begins_with("rod_"):
		GameState.push_message("%s用壞了，斷成兩截！換上%s" % [item_name, Profile.rod().name])
	else:
		GameState.push_message("%s用壞了！要回營地的商店買新的" % item_name)
	GameState.report("%s壞掉了" % item_name, "warn")


func set_in_altar(value: bool) -> void:
	in_altar_zone = value
	if value and state != State.IDLE:
		_cancel_cast("altar_interrupt")


func set_in_escape(value: bool) -> void:
	in_escape_zone = value
	if value and state != State.IDLE:
		_cancel_cast("escape_interrupt")


func set_in_fuel_station(value: bool, station: FuelStation) -> void:
	in_fuel_zone = value
	_fuel_station = station if value else null
	if value and state != State.IDLE:
		_cancel_cast("fuel_interrupt")


func set_in_dropped_fish(value: bool, fish_node: DroppedFish) -> void:
	in_dropped_fish_zone = value
	_dropped_fish = fish_node if value else null
	if value and state != State.IDLE:
		_cancel_cast("dropped_fish_interrupt")


func set_in_critter(value: bool, critter: Critter) -> void:
	if value:
		in_critter_zone = true
		_critter = critter
		if not _critter_hint_shown:
			_critter_hint_shown = true
			GameState.push_message("可以抓%s當餌料（點牠旁邊的「抓餌」）" % critter.get_label())
	elif critter == _critter:
		in_critter_zone = false
		_critter = null


func set_in_rock(value: bool, rock: FlipRock) -> void:
	if value:
		in_rock_zone = true
		_rock = rock
	elif rock == _rock:
		in_rock_zone = false
		_rock = null


## Design doc request: heavier weight from carried fish, dropping some
## fish lightens the load - see _update_movement() for where this applies.
static func carry_speed_ratio(carried_count: int) -> float:
	var ratio: float = clamp(1.0 - carried_count * WEIGHT_SPEED_PENALTY, MIN_SPEED_RATIO, 1.0)
	return ratio


## Design doc §3.3: a ghost lurking near a charging player scrambles the
## cast, so the eventual distance stops tracking hold time reliably.
func apply_cast_jitter() -> void:
	if state == State.CHARGING:
		cast_jittered = true


func has_line_out() -> bool:
	return state == State.WAITING or state == State.BITE or state == State.REELING


## Design doc request: lure fishing should visibly retrieve toward the
## player as it's reeled in, with the bite happening mid-retrieve, rather
## than just sitting at the cast point. Bobber stays put (still water).
## Once hooked, _start_bite() freezes cast_target at this same point, so
## the fight starts where the bite happened, not back at the original cast.
func get_line_target_position() -> Vector2:
	if state == State.WAITING and fishing_mode == FishingMode.LURE:
		return cast_target.lerp(global_position, clamp(retrieve_progress, 0.0, 1.0))
	return cast_target


## Design doc §3.3: cutting the line always fails the catch; when it's a
## lure, the gear itself also gets knocked off and lost for good.
func cut_line() -> void:
	if not has_line_out():
		return
	if fishing_mode == FishingMode.LURE:
		_lose_lure()
		_fail_catch("lure_knocked")
	else:
		_fail_catch("line_cut")


## Design doc §3.3: bobber-only - the ghost reaching the resting bobber
## spoils that cast (bait already spent stays spent, nothing extra lost).
func spoil_bait() -> void:
	if state == State.WAITING and fishing_mode == FishingMode.BOBBER:
		_fail_catch("bait_stolen")


## Design doc §9.1/§9.2: starting bait scales with the bait_capacity
## upgrade; lures come from whatever the player bought into their loadout
## before this run started (consumed here, not reusable across runs).
func reset_gear() -> void:
	Profile.ensure_bait()
	bait_count = Profile.base_bait()
	lure_stock = Profile.consume_loadout_lures()
	_sync_lures()
	fishing_mode = FishingMode.BOBBER
	swing_kind = ""
	swing_left = 0.0
	_stick_press = -1.0
	max_cast_dist = MAX_CAST_DIST + Profile.get_upgrade_bonus("rod_distance")
	reel_power_mult = 1.0 + Profile.get_upgrade_bonus("reel_power")


## Grabbed by the big ghost: whatever was going on is dropped.
## User request (Camp v2): seized by the big ghost, the player struggles -
## a few seconds to get free (the heart, the strong light, a fish thrown;
## see BigGhost) - and staggers back when they do.
const KNOCK_TIME := 0.55
const KNOCK_SPEED := 120.0
var struggling := false
var grab_from := Vector2.ZERO
var _knock_time := 0.0
var _knock_dir := Vector2.ZERO


func seize(from := Vector2.ZERO) -> void:
	held = true
	struggling = true
	grab_from = from
	velocity = Vector2.ZERO
	charge_time = 0.0
	if state != State.IDLE:
		_reset_line(State.IDLE)


func release() -> void:
	held = false
	struggling = false


## Free of the big ghost's grip: thrown back a step, staggering.
func break_free(from: Vector2) -> void:
	release()
	var away := global_position - from
	_knock_dir = away.normalized() if away.length() > 0.5 else Vector2.DOWN
	_knock_time = KNOCK_TIME


func knocked() -> bool:
	return _knock_time > 0.0


## How far through the stagger (0..1), for the sprite.
func knock_progress() -> float:
	return 1.0 - _knock_time / KNOCK_TIME if _knock_time > 0.0 else 1.0


## The heart, spent by hand to break the big ghost's grip (H, or the HUD's
## button).
func use_heart_to_escape() -> bool:
	var big := get_tree().current_scene.get_node_or_null("BigGhost")
	return big != null and struggling and big.escape_with_heart()


## The live bait on the hook (Profile.LIVE_BAITS key; "" for the base
## bait): one is used per float cast while any are in the bag.
var live_bait := ""


func choose_live_bait(key: String) -> void:
	live_bait = key if key == "" or Profile.bag_count("live_" + key) > 0 else ""
	if live_bait != "":
		fishing_mode = FishingMode.BOBBER
		GameState.push_message("換上活餌：%s" % Profile.LIVE_BAITS[live_bait].name)


## A float cast takes a live bait (its flavor on the hook) while any of
## the one chosen are packed, else a base bait.
func use_bait_for_cast() -> void:
	if live_bait != "" and Profile.bag_take("live_" + live_bait, 1) == 1:
		pending_bait_flavor = Profile.LIVE_BAITS[live_bait].flavor
		if Profile.bag_count("live_" + live_bait) <= 0:
			live_bait = ""
	else:
		live_bait = ""
		bait_count = max(bait_count - 1, 0)


func _can_start_cast() -> bool:
	if fishing_mode == FishingMode.BOBBER:
		return bait_count > 0 or (live_bait != "" and Profile.bag_count("live_" + live_bait) > 0)
	return lure_count > 0


func _lose_lure() -> void:
	Campaign.stat("lure_lost")
	if current_lure != "":
		lure_stock[current_lure] = maxi(int(lure_stock.get(current_lure, 0)) - 1, 0)
		Profile.bag_take("lure_" + current_lure, 1)
	_sync_lures()
	if lure_count <= 0:
		fishing_mode = FishingMode.BOBBER
		GameState.push_message("假餌都用完了，只能用浮標了")
	elif fishing_mode == FishingMode.LURE and int(lure_stock.get(current_lure, 0)) <= 0:
		current_lure = _next_lure("")
		GameState.push_message("這款假餌沒了，換上%s" % lure_label(current_lure))


## Recounts lure_count, and keeps current_lure on a lure that's in stock.
func _sync_lures() -> void:
	lure_count = 0
	for id in lure_stock:
		lure_count += int(lure_stock[id])
	if current_lure == "" or int(lure_stock.get(current_lure, 0)) <= 0:
		current_lure = _next_lure("")


## The next lure in shop order after `after` that's in stock ("" for the
## first; "" back if there's none after it).
func _next_lure(after: String) -> String:
	var start := Profile.LURE_ORDER.find(after) + 1
	for i in range(start, Profile.LURE_ORDER.size()):
		var id: String = Profile.LURE_ORDER[i]
		if int(lure_stock.get(id, 0)) > 0:
			return id
	return ""


## The lure on the line, as its shop entry ({} in bobber mode).
func lure_def() -> Dictionary:
	if fishing_mode != FishingMode.LURE or current_lure == "":
		return {}
	return Profile.LURES[current_lure]


func lure_label(id: String) -> String:
	return "%s（x%d）" % [Profile.LURES[id].name, int(lure_stock.get(id, 0))] if id != "" else ""


## Design doc request: fishing only works if the cast actually lands in
## water - rare zones checked first since a rare zone can sit close to a
## common one and should win the value/odds bonus.
func _find_water_zone(point: Vector2) -> WaterZone:
	for zone in get_tree().get_nodes_in_group("water_zones_rare"):
		if zone.contains(point):
			return zone
	for zone in get_tree().get_nodes_in_group("water_zones_common"):
		if zone.contains(point):
			return zone
	return null


func _nearest_water_edge_distance() -> float:
	var best := INF
	for zone in get_tree().get_nodes_in_group("water_zones"):
		var d: float = zone.distance_to_edge(global_position)
		best = min(best, d)
	return best


## Design doc request: discourage cheesing quick, close-range casts by
## rolling a water-ghost attack on every cast. User request: stricter - it
## only lands on a player standing right at the water's edge whose cast
## also drops close in by the bank.
func _maybe_trigger_water_ghost() -> void:
	var chance := WATER_GHOST_CHANCE * float(Campaign.rules.water_ghost)
	if chance <= 0.0:
		return
	if GameState.weather == GameState.Weather.STORM:
		chance *= STORM_WATER_GHOST_MULT
	if Dock.on_walkway(get_tree(), global_position + FEET) and _find_water_zone(global_position + FEET) != null:
		chance *= DOCK_WATER_GHOST_MULT
	if randf() >= chance:
		return
	# User request: only for someone right at the water's edge whose float
	# lands close in by the bank too.
	if _nearest_water_edge_distance() > WATER_GHOST_RANGE:
		return
	if cast_water_zone == null or cast_water_zone.depth(cast_target) > WATER_GHOST_BOBBER_RANGE:
		return
	_apply_water_ghost_attack()


func _apply_water_ghost_attack(cause := "") -> void:
	cancel_channel("水鬼偷襲")
	if ward_timer > 0.0:
		# (the ghost-ward potion: it doesn't dare)
		GameState.report("水鬼探出頭，又被藥水的氣味逼回水裡")
		return
	perform("scared", 1.2)
	afflict(WATER_GHOST_DEBUFF_DURATION, "水鬼纏上了，方向亂掉", "被水鬼嚇到，動彈不得")
	cast_jittered = true
	if fishing_mode == FishingMode.BOBBER:
		bait_count = max(bait_count - 1, 0)
	else:
		_lose_lure()
	# User request: and it's seen doing it (WaterGhost).
	WaterGhost.summon(self)
	var stolen: Dictionary = GameState.steal_one_carried()
	Campaign.stat("water_ghost_hit")
	if not stolen.is_empty():
		move_note = "stolen"
		Campaign.stat("stolen")
	var msg := "水鬼從水裡冒出來偷襲！%s" % ("嚇得動彈不得" if fear_timer > 0.0 else "頭昏眼花，方向全亂了")
	if not stolen.is_empty():
		msg = "水鬼冒出來偷襲，還搶走了一條 %s！%s" % [stolen.get("name", "魚"), "嚇得動彈不得" if fear_timer > 0.0 else "頭昏眼花，方向全亂了"]
	GameState.push_message(cause + msg)
	GameState.report("水鬼偷襲！" if stolen.is_empty() else "水鬼偷襲，搶走了%s" % stolen.get("name", "魚"))


## User request: after a ghost's or a beast's blow, one of two at random - fear (stands
## where it is in the scared pose, the stick does nothing: FEAR_TIME s) or confusion (the stick
## still walks, but the way it goes is picked at random, a new one every CONFUSE_REDIRECT s,
## and slowly: `duration`). Both at once: fear first, the confusion carries on after it.
const FEAR_TIME := Vector2(1.5, 2.0)
const CONFUSE_REDIRECT := Vector2(0.4, 0.8)
var fear_timer := 0.0
var fear_text := ""
var _confuse_angle := 0.0
var _confuse_redirect := 0.0
## The parry's stagger (s): the steering wobbles a little, the feet are slow.
var stagger_timer := 0.0


## User request (the black dragon's red lamp): in its light the traveller is under 壓力 (stress) -
## RED_LAMP_SLOW the pace, and a count, one a second to STRESS_COUNT: there, muddled too
## (STRESS_MUDDLE s, the count stood still meanwhile); still in the light after it, it counts again.
## Out of the light, the stress is gone. BigGhost says when its light's on them (`red_lamp_on`).
const RED_LAMP_SLOW := 0.9
const STRESS_COUNT := 5.0
const STRESS_MUDDLE := 3.0
var stress := 0.0
var _red_lamp_frame := -10


## (BigGhost, each physics frame the black dragon's red light is on the traveller)
func red_lamp_on() -> void:
	_red_lamp_frame = Engine.get_physics_frames()


## In the black dragon's red light now?
func under_red_lamp() -> bool:
	return Engine.get_physics_frames() - _red_lamp_frame <= 1


func _tick_stress(delta: float) -> void:
	if not under_red_lamp() or held:
		stress = 0.0
		return
	# (muddled - by it or anything - the count waits)
	if water_ghost_timer > 0.0:
		return
	stress += delta
	if stress >= STRESS_COUNT:
		stress = 0.0
		afflict(STRESS_MUDDLE, "紅燈的壓力讓你方向亂掉", "", "confuse")
		GameState.push_message("紅燈的壓迫感讓你頭昏眼花，快離開紅光！")


func afflict(duration: float, confuse_text: String, fear_msg: String, force := "") -> void:
	var kind := force if force != "" else ("fear" if randf() < 0.5 else "confuse")
	if kind == "fear":
		fear_timer = maxf(fear_timer, randf_range(FEAR_TIME.x, FEAR_TIME.y))
		fear_text = fear_msg
		perform("scared", fear_timer)
	else:
		water_ghost_timer = maxf(water_ghost_timer, duration)
		affliction_text = confuse_text
		_confuse_redirect = 0.0


## What the move playing is for (the 3D run plays each its own: a fail's
## reason, "stolen" - the water ghost's grab).
var move_note := ""


## Plays a move (PlayerVisual: drink, look, eye, pick, lift, throw, cheer,
## fist, sad, scared, pray, kneel) over `seconds`, for `note` (move_note).
func perform(kind: String, seconds: float, note := "") -> void:
	move_note = note
	move_kind = kind
	move_time = seconds
	move_left = seconds


## User request (round 7): uses one of Profile.USABLES from the bag (see
## VIGOR_TIME...); false (and why, in the event feed) if it can't be.
func use_item(id: String) -> bool:
	if Profile.bag_count(id) < 1:
		return false
	# (using a thing breaks off a gathering)
	cancel_channel("改去用東西")
	match id:
		"potion_vigor":
			Profile.bag_take(id, 1)
			vigor_timer = VIGOR_TIME
			perform("drink", 1.8)
			GameState.report("喝下增強藥水：腳步輕快，手上更有力", "good")
		"potion_ward":
			Profile.bag_take(id, 1)
			ward_timer = WARD_TIME
			perform("drink", 1.8)
			for ghost in get_tree().get_nodes_in_group("ghosts"):
				if ghost.global_position.distance_to(global_position) < WARD_RADIUS * 1.5 and ghost.has_method("stun"):
					ghost.stun(1.5)
			for ghost in get_tree().get_nodes_in_group("water_ghosts"):
				ghost.repel()
			GameState.report("喝下驅鬼藥水：鬼魂近不了身", "good")
		"eyeball":
			var stone: Node2D = get_tree().current_scene.get_node_or_null("EscapePoint")
			if stone == null:
				return false
			Profile.bag_take(id, 1)
			guide.show_to(stone.global_position, "渡石", STONE_GUIDE, GUIDE_TIME)
			TrueEye.cast(self, id, stone.global_position)
			perform("eye", 1.4)
			GameState.report("眼球轉了過去，盯著渡石的方向", "info")
		"eye_altar":
			var altar: Node2D = get_tree().current_scene.get_node_or_null("Altar")
			if altar == null:
				return false
			Profile.bag_take(id, 1)
			guide.show_to(altar.global_position, "祭壇", ALTAR_GUIDE, GUIDE_TIME)
			TrueEye.cast(self, id, altar.global_position)
			perform("eye", 1.4)
			GameState.report("金色的眼睛亮了起來，盯著祭壇的方向", "info")
		"eye_ghost":
			var ghost := nearest_ghost()
			if ghost == null:
				GameState.report("眼睛四處張望……附近看不見鬼", "info")
				return false
			Profile.bag_take(id, 1)
			guide.show_to(ghost.global_position, "鬼", GHOST_GUIDE, GUIDE_TIME)
			TrueEye.cast(self, id, ghost.global_position)
			perform("eye", 1.4)
			guide.track = func():
				var g := nearest_ghost()
				return g.global_position if g != null else null
			GameState.report("眼裡浮出一縷白霧，看見了鬼的方向", "info")
		"glow_mushroom":
			Profile.bag_take(id, 1)
			# (a second one starts the time again, it isn't added on)
			glow_timer = GLOW_TIME + CRUMBLE_TIME * GLOW_FROM
			perform("crumble", CRUMBLE_TIME)
			GameState.report("揉碎發光蘑菇撒在身上：全身散發微弱的藍光", "good")
		"oxy_tree", "frozen_soil", "vigor_feed", "revive_needle", "affix_dropper", "salt":
			# (from a quick slot: the fish that needs it most)
			var pick := fish_for(id)
			if pick < 0:
				GameState.report("身上沒有用得上的魚", "warn")
				return false
			return use_on_fish(id, pick)
		"binoculars":
			if binoculars_cooldown > 0.0:
				GameState.report("望遠鏡的鏡片還起著霧（%d 秒）" % ceili(binoculars_cooldown), "warn")
				return false
			var water := nearest_water()
			if water.is_empty():
				return false
			binoculars_cooldown = GUIDE_TIME + BINOCULARS_COOLDOWN
			perform("look", 2.0)
			guide.show_to(water.at, water.name, WATER_GUIDE, GUIDE_TIME)
			GameState.report("用望遠鏡望見了%s" % water.name, "info")
		_:
			return false
	Sfx.play("ui_open", -8.0)
	return true


## How strong the glow mushroom's light is now (0..1): nothing until the
## crumbs fall, then on; easing out over its last GLOW_FADE s.
func glow_strength() -> float:
	# (and 微光 on a fish carried alive: a faint light of its own)
	return maxf(mushroom_strength(), FishLife.glow_level(Stats.carried()))


## The glow mushroom's own (its crumbs and motes follow this).
func mushroom_strength() -> float:
	if glow_timer <= 0.0:
		return 0.0
	var since := GLOW_TIME + CRUMBLE_TIME * GLOW_FROM - glow_timer
	if since < 0.0:
		return 0.0
	return minf(1.0, since / 0.8) * minf(1.0, glow_timer / GLOW_FADE)


## The glow's own light in a 2D run (none until it's wanted).
func _sync_glow_light() -> void:
	var k := glow_strength()
	if k <= 0.0 and _glow_light == null:
		return
	if _glow_light == null:
		_glow_light = PointLight2D.new()
		_glow_light.name = "GlowLight"
		var tex := LightTextureFactory.make_radial_texture(128)
		_glow_light.texture = tex
		_glow_light.texture_scale = GLOW_RADIUS * 2.0 / 128.0
		_glow_light.color = GLOW_COLOR
		add_child(_glow_light)
	_glow_light.enabled = k > 0.0
	_glow_light.energy = 0.55 * k


# ---------------------------------------------------------------- abilities

## (the dog's walk since it last sniffed, px; the owl's show not too often;
## what's been seen already this run)
var _sniff_walk := 0.0
var _was_night := false
## (starting dark - the opening, the lamp not yet taken up - isn't the owl's
## light going out)
var _was_unlit := true
var _owl_shown := -100.0
var _croc_rolled := false


## Whether it has no light of its own: the lamp (or the flashlight) out or
## spent, and no glow mushroom on (the owl's 夜視).
func unlit() -> bool:
	var lantern := get_node_or_null("Lantern") as Lantern
	var lamp_on := lantern != null and lantern.lit and lantern.power() > 0.0
	return not lamp_on and glow_strength() <= 0.0


## The cat at night: quicker on its feet (夜貓子).
func night_ratio() -> float:
	return Abilities.CAT_NIGHT_SPEED if GameState.is_night and Abilities.has("cat") else 1.0


## User request (塞滿要提醒): the bag watched as it fills - told once when a big fish (2 x 2) no
## longer fits in it, and again when nothing more does (the next fish caught left on the ground);
## told afresh if it fills again after room's been made. How often it's looked at, s.
const BAG_WATCH := 0.75
## (0 room for anything; 1 no room for a big fish; 2 no room at all - Inventory.fullness)
var bag_level := 0
var _bag_watch := 0.0


func _watch_bag(delta: float) -> void:
	_bag_watch -= delta
	if _bag_watch > 0.0:
		return
	_bag_watch = BAG_WATCH
	var now := Inventory.fullness(self)
	if now > bag_level:
		if now == 2:
			GameState.report("背包滿了！再釣到的魚只能放在地上——把用不到的東西丟掉，或先去獻祭", "warn")
		else:
			GameState.report("背包快滿了：大魚已經放不下，整理一下背包吧", "warn")
	bag_level = now


## The abilities that turn on with the run's state: shown going off as
## they do - the cat as night falls, the owl as its light goes out.
func _watch_abilities(_delta: float) -> void:
	var kind := Abilities.active_kind()
	if kind == "cat":
		if GameState.is_night and not _was_night:
			ability_triggered.emit("cat", global_position, "")
			GameState.report("夜貓子：夜裡腳步更輕快了（移動速度 +15%）", "good")
	elif kind == "owl":
		var dark := unlit()
		var now := Time.get_ticks_msec() / 1000.0
		if dark and not _was_unlit and now - _owl_shown > 20.0:
			_owl_shown = now
			ability_triggered.emit("owl", global_position, "")
			GameState.report("夜視：沒有光，眼睛反而看得更清楚（亮度 +20%）", "good")
		_was_unlit = dark
	_was_night = GameState.is_night


## The dog's nose (敏感嗅覺): something found close by - a live bait that
## won't run off, or a glow mushroom - left there to pick up or not.
func sniff() -> bool:
	var find: Array = Abilities.DOG_FINDS.pick_random()
	var at := Vector2(-1, -1)
	for _try in 10:
		var p := global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf_range(40.0, 70.0)
		if _too_deep(p - FEET) or p.x < 20.0 or p.y < 20.0 or p.x > WORLD_WIDTH - 20.0 or p.y > WORLD_HEIGHT - 20.0:
			continue
		var clear := true
		for t in get_tree().get_nodes_in_group("trees"):
			if p.distance_to(t.global_position) < float(t.get("trunk_radius")) + 10.0:
				clear = false
				break
		if clear:
			at = p
			break
	if at.x < 0.0:
		return false
	var id: String = find[0]
	var label := Items.name_of(id)
	if id == "glow_mushroom":
		var m := GlowMushroom.new()
		m.position = at
		get_parent().add_child(m)
	else:
		var d := DroppedItem.make(id, int(find[1]))
		d.found = d.count
		d.position = at
		get_parent().add_child(d)
		label = d.title()
	ability_triggered.emit("dog", at, label)
	GameState.report("敏感嗅覺：附近嗅到了%s！" % label, "good")
	return true


## The glow mushroom nearest, within reach to pick (or null).
func reachable_mushroom() -> GlowMushroom:
	var best: GlowMushroom = null
	var best_d := GlowMushroom.PICK_RANGE
	# (user request: each seen before its lesson, not picked - Campaign.taught)
	var groups: Array = []
	if Campaign.taught("mushroom"):
		groups += get_tree().get_nodes_in_group("glow_mushrooms")
	if Campaign.taught("oxy"):
		groups += get_tree().get_nodes_in_group("oxy_tree")
	for n in groups:
		var d := global_position.distance_to((n as Node2D).global_position)
		if d < best_d:
			best = n
			best_d = d
	return best


## Picking a glow mushroom: down on the haunches, gathering it, up again
## (user request: the user's Mixamo "Gathering Objects" - RunView3D's
## Gathering, played through over GATHER_TIME s).
const GATHER_TIME := 3.0
## (the hands at the ground, the mushroom taken: this far through)
const GATHER_TAKE := 0.45


## Starts gathering `m` (GATHER_TIME, a progress ring over the head - see
## start_channel): the plant is picked, into the bag, only once it's done.
func _pick_mushroom(m: GlowMushroom) -> void:
	if m == null or channeling():
		return
	if not Profile.bag_has_room(m.item_id):
		GameState.push_message("背包滿了，放不下%s" % m.label)
		return
	var at := m.global_position - global_position
	if at.length() > 1.0:
		aim_dir = at.normalized()
	start_channel("gather", "採集%s" % m.label, GATHER_TIME, "gather", func(): _finish_gather(m))


## The gathering done: the plant into the bag (and gone from the map).
func _finish_gather(m: GlowMushroom) -> void:
	if not is_instance_valid(m) or not m.is_in_group(m.group_name):
		return
	if Profile.bag_put(m.item_id, 1) <= 0:
		GameState.push_message("背包滿了，放不下%s" % m.label)
		return
	Profile.note_found(m.item_id, 1)
	m.pick(0.0)
	# (the sheep, a good gatherer: now and then two - 採集高手)
	if Abilities.has("sheep") and Abilities.roll(Abilities.SHEEP_CHANCE) and Profile.bag_put(m.item_id, 1) > 0:
		Profile.note_found(m.item_id, 1)
		ability_triggered.emit("sheep", m.global_position, "×2")
		GameState.report("採集高手：多採到一株%s！" % m.label, "good")
		return
	GameState.push_message("採到一株%s，放進背包" % m.label)


# ---------------------------------------------------------------- channels

## User request: gathering and digging take their time - a progress ring over
## the head - and are broken off (nothing gained) if the traveller moves,
## starts fishing, is pounced on by a beast, or a ghost makes its trouble.
var channel_kind := ""
var channel_label := ""
var channel_left := 0.0
var channel_total := 0.0
var _channel_done := Callable()
## How fast (px/s) counts as moving off.
const CHANNEL_MOVE := 8.0
signal channel_broken(label: String, why: String)


func channeling() -> bool:
	return channel_total > 0.0


## 0..1 how far the channel has got.
func channel_progress() -> float:
	return 1.0 - channel_left / channel_total if channel_total > 0.0 else 0.0


## Begins a channel: `anim` is the move played (perform) over `seconds`,
## `on_done` called when it's seen through.
func start_channel(kind: String, label: String, seconds: float, anim: String, on_done: Callable) -> void:
	channel_kind = kind
	channel_label = label
	channel_total = seconds
	channel_left = seconds
	_channel_done = on_done
	perform(anim, seconds)


## Broken off: nothing gained.
func cancel_channel(why := "") -> void:
	if not channeling():
		return
	var label := channel_label
	channel_kind = ""
	channel_label = ""
	channel_total = 0.0
	channel_left = 0.0
	_channel_done = Callable()
	move_left = 0.0
	if why != "":
		GameState.push_message("%s被打斷了（%s）" % [label, why])
	channel_broken.emit(label, why)


func _tick_channel(delta: float) -> void:
	if not channeling():
		return
	if velocity.length() > CHANNEL_MOVE or state != State.IDLE or held:
		cancel_channel("移動了")
		return
	channel_left -= delta
	if channel_left <= 0.0:
		var done := _channel_done
		channel_kind = ""
		channel_label = ""
		channel_total = 0.0
		channel_left = 0.0
		_channel_done = Callable()
		move_left = 0.0
		if done.is_valid():
			done.call()


## User request: 魚氧樹 / 冷凍土 used on the carried fish at `index`: it's
## taken from the bag and works on the fish (FishLife.use_oxy_tree/use_frozen).
func use_on_fish(id: String, index: int) -> bool:
	if Profile.bag_count(id) < 1 or index < 0 or index >= GameState.carried_fish.size():
		return false
	var fish: Dictionary = GameState.carried_fish[index]
	var lines := []
	var why := FishLife.apply_item(id, fish, lines)
	if why != "":
		GameState.report(why, "warn")
		return false
	Profile.bag_take(id, 1)
	perform("pick", PICK_TIME)
	GameState.report("%s用在 %s 身上%s" % [Items.name_of(id), fish.get("name", "魚"), "（%s）" % "、".join(lines) if not lines.is_empty() else ""], "good")
	GameState.fish_changed.emit(fish)
	return true


## Which carried fish `id` (oxy_tree / frozen_soil) helps most now: the one
## that would die (rot) soonest and isn't already helped; -1 for none.
func fish_for(id: String) -> int:
	var best := -1
	var best_left := INF
	for i in GameState.carried_fish.size():
		var f: Dictionary = GameState.carried_fish[i]
		if id == "revive_needle" or id == "affix_dropper" or id == "salt":
			# (the first that can have it)
			if FishLife.can_use(id, f) == "":
				return i
			continue
		if id == "vigor_feed":
			# (the weakest living one that isn't an immortal)
			if FishLife.state(f) == "alive" and not FishLife.has_trait(f, "immortal") and (f.get("weak", false) or float(f.get("vit", 1.0)) < 0.99):
				var v := float(f.get("vit", 1.0)) - (1.0 if f.get("weak", false) else 0.0)
				if v < best_left:
					best = i
					best_left = v
			continue
		var ok := FishLife.state(f) == "alive" if id == "oxy_tree" else FishLife.state(f) != "rotten"
		if not ok:
			continue
		var slowed := float(f.get("vit_slow" if id == "oxy_tree" else "fresh_slow", 0.0)) > 0.0
		var left := FishLife.lifespan_left(f, GameState.is_night) if id == "oxy_tree" else FishLife.freshness_left(f)
		if left == INF or slowed:
			continue
		if left < best_left:
			best = i
			best_left = left
	return best


## User request: digging the frost flower's cold soil with the shovel (the
## off hand's: Profile.has_shovel()). The flower whose cold ground the
## traveller stands on, or null.
func frost_flower_here() -> FrostFlower:
	# (user request: seen before its lesson, not dug - Campaign.taught)
	if not Campaign.taught("frost"):
		return null
	for n in get_tree().get_nodes_in_group("frost_flowers"):
		if (n as FrostFlower).reaches(global_position):
			return n
	return null


## How long a dig takes (a progress ring).
const DIG_TIME := 4.5


## Digs the cold soil of `f`: the shovel's wear one, a lump of 冷凍土 into the
## bag, the patch a little thinner - once the digging's seen through.
func dig(f: FrostFlower) -> void:
	if f == null or channeling() or not Profile.has_shovel():
		return
	if not Profile.bag_has_room("frozen_soil"):
		GameState.push_message("背包滿了，放不下冷凍土")
		return
	var at := f.global_position - global_position
	if at.length() > 1.0:
		aim_dir = at.normalized()
	start_channel("dig", "挖掘冷凍土", DIG_TIME, "dig", func(): _finish_dig(f))


func _finish_dig(f: FrostFlower) -> void:
	if not is_instance_valid(f) or f.digs <= 0 or not Profile.has_shovel():
		return
	if Profile.bag_put("frozen_soil", 1) <= 0:
		GameState.push_message("背包滿了，放不下冷凍土")
		return
	Profile.note_found("frozen_soil", 1)
	f.dug()
	Profile.wear_out("shovel")
	Campaign.stat("dig")
	GameState.push_message("挖到了冷凍土，放進背包")
	GameState.report("從冷凍花的根部挖出了冷凍土", "good")


## The nearest ghost about (a floating one or the big one), or null.
## (user request: the big ghost only - the small ones not shown)
func nearest_ghost() -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for group in ["big_ghost"]:
		for g in get_tree().get_nodes_in_group(group):
			var ghost := g as Node2D
			if ghost == null or not ghost.is_inside_tree() or not ghost.visible:
				continue
			var d := global_position.distance_to(ghost.global_position)
			if d < best_d:
				best = ghost
				best_d = d
	return best


## The binoculars' find: the nearest water's nearest shore {at, name} -
## past the water you're standing at when there's another; {} for none.
func nearest_water() -> Dictionary:
	var finds := []
	var river := {}
	for zone in get_tree().get_nodes_in_group("water_zones"):
		var best := Vector2.ZERO
		var best_d := INF
		for poly in zone.outline:
			for i in poly.size():
				var q := Geometry2D.get_closest_point_to_segment(global_position, poly[i], poly[(i + 1) % poly.size()])
				var d := global_position.distance_to(q)
				if d < best_d:
					# (a river's stretch: its outline's ends lie out in the next one's water - not a shore)
					if zone.river and zone.joined.any(func(z): return z.depth(q) > 2.0):
						continue
					best = q
					best_d = d
		if best_d == INF:
			continue
		if zone.river:
			# (the river one water, however many stretches: its nearest shore)
			if best_d < float(river.get("d", INF)):
				river = {"at": best, "d": best_d, "name": "水域"}
			continue
		finds.append({"at": best, "d": best_d, "name": "稀有水域" if zone.is_rare() else "水域"})
	if not river.is_empty():
		finds.append(river)
	if finds.is_empty():
		return {}
	finds.sort_custom(func(a, b): return a.d < b.d)
	if finds.size() > 1 and finds[0].d < BINOCULARS_SKIP:
		return finds[1]
	return finds[0]


## User request: a floating ghost passing through the player leaves them
## dizzy - the same muddled steering and slow feet as a water-ghost hit.
func ghost_confuse(duration: float) -> void:
	cancel_channel("被鬼纏上")
	afflict(duration, "被鬼纏過，方向亂掉", "被鬼嚇到，動彈不得")


## The off hand's thing is in hand: worn, and the rod on the back (not
## fishing, the hands not full of the oil drum, not in the big ghost's
## grip).
func offhand_in_hand() -> bool:
	# (the fish box hangs at the hip: nothing to swing)
	return Profile.offhand() != "" and not Profile.has_oxy_box() and state == State.IDLE and not held


## The weapon in hand (Profile.WEAPONS entry; {} with none in the off hand,
## or while fishing - it's at the hip then).
func held_weapon() -> Dictionary:
	return Profile.weapon if offhand_in_hand() else {}


## The landing net in hand.
func net_in_hand() -> bool:
	return Profile.has_net() and offhand_in_hand()


## What a swing of the off hand's thing does now: "chop" (a tree in reach
## and a chopping blade - the hatchet always), "slash" (a blade), "scoop"
## (the net), "shoot" (the pistol); "" with nothing to swing.
func swing_move() -> String:
	var id := Profile.offhand()
	if id == "" or not offhand_in_hand():
		return ""
	if id == "net":
		return "scoop"
	if id == "shovel":
		return ""
	var w: Dictionary = Profile.weapon
	if w.get("gun", false):
		return "shoot"
	if int(w.get("chop", 0)) > 0 and (choppable_tree() != null or not w.get("defend", false)):
		return "chop"
	return "slash"


static func swing_time(kind: String) -> float:
	return float(SWINGS.get(kind, [SWING_TIME, SWING_HIT])[0])


## User request: a beast coming for you this near (px), the blade in hand
## is swung at it by itself - no tap needed. (The pistol fires by itself
## already, as one starts after you - Critter.)
const AUTO_DEFEND_REACH := 110.0
## (user report: a wolf held at the camp's edge was swung at again and
## again, and the player, stood to each swing, couldn't get away) The
## blade's own swings don't stop the player, and come no oftener than this
## (s).
const AUTO_DEFEND_GAP := 1.2
var _auto_swing := false
var _auto_gap := 0.0


func _auto_defend() -> void:
	if swing_left <= 0.0:
		_auto_swing = false
	_auto_gap = maxf(_auto_gap - get_physics_process_delta_time(), 0.0)
	if swing_left > 0.0 or _auto_gap > 0.0 or not offhand_in_hand():
		return
	var kind := swing_move()
	if kind in ["", "scoop", "shoot"]:
		return
	for c in get_tree().get_nodes_in_group("hunters"):
		var beast := c as Critter
		if beast == null or not beast.is_hunting():
			continue
		var to := beast.global_position - global_position
		if to.length() < AUTO_DEFEND_REACH:
			aim_dir = to.normalized()
			swing("slash")
			_auto_swing = true
			_auto_gap = AUTO_DEFEND_GAP
			return


## The nearest beast come for you within SHOO_REACH (null: none).
func shoo_target() -> Critter:
	var best: Critter = null
	var near := SHOO_REACH
	for c in get_tree().get_nodes_in_group("hunters"):
		var beast := c as Critter
		if beast == null or not beast.active or not beast.is_hunter():
			continue
		var d := beast.global_position.distance_to(global_position)
		if d < near:
			near = d
			best = beast
	return best


## Whether a tap of the right stick shoos (a beast near, nothing in hand
## that drives one off) rather than swings.
func shoos() -> bool:
	return state == State.IDLE and not held and shoo_target() != null and swing_move() in ["", "scoop"]


## Waves a beast off (see SHOO_REACH); false if it can't now.
func shoo() -> bool:
	var beast := shoo_target()
	if beast == null or swing_left > 0.0 or state != State.IDLE or held:
		return false
	aim_dir = (beast.global_position - global_position).normalized()
	swing_kind = "shoo"
	swing_total = swing_time("shoo")
	swing_left = swing_total
	_swing_landed = false
	return true


## A tap of the right stick (Q) walking about: shoo a beast off, or swing
## the off hand's thing.
func tap_right() -> void:
	if not (shoos() and shoo()):
		swing()


## Swings the off hand's thing (see SWING_TIME); false if it can't now.
func swing(kind := "") -> bool:
	if kind == "":
		kind = swing_move()
	if kind == "" or swing_left > 0.0 or not offhand_in_hand():
		return false
	_auto_swing = false
	swing_kind = kind
	swing_total = swing_time(kind)
	swing_left = swing_total
	_swing_landed = false
	if kind == "scoop":
		# (the bait under the net held there till it comes down)
		var under := reachable_critter()
		if under != null:
			under.pin(swing_total)
	return true


func _update_swing(delta: float) -> void:
	grab_left = maxf(grab_left - delta, 0.0)
	if swing_left <= 0.0:
		return
	swing_left = maxf(swing_left - delta, 0.0)
	if not _swing_landed and swing_total - swing_left >= float(SWINGS.get(swing_kind, [SWING_TIME, SWING_HIT])[1]):
		_swing_landed = true
		_swing_lands()
	if swing_left <= 0.0:
		swing_kind = ""


## The swing's blow, as it lands.
func _swing_lands() -> void:
	if swing_kind == "shoo":
		var gone := []
		for c in get_tree().get_nodes_in_group("hunters"):
			var beast := c as Critter
			if beast != null and beast.is_hunter() and beast.global_position.distance_to(global_position) < SHOO_REACH:
				beast.scare()
				gone.append(beast.get_label())
		Sfx.play_at("swipe_hit", global_position, -14.0)
		if not gone.is_empty():
			GameState.report("揮手把%s趕走了" % gone[0], "good")
		return
	var id := Profile.offhand()
	if id == "":
		return
	match swing_kind:
		"chop":
			var tree := choppable_tree()
			if tree != null:
				_chop_tree(tree)
			else:
				_drive_off_beasts()
		"scoop":
			var target := _scoop_target
			_scoop_target = null
			if target != null and is_instance_valid(target) and target.active and target.visible \
					and target.global_position.distance_to(global_position) < NET_REACH * NET_HOLD:
				_catch_critter(target)
			elif reachable_critter() != null:
				_catch_critter()
		"slash":
			_drive_off_beasts()
		"shoot":
			_fire()
			return
	Sfx.play_at("swipe_hit", global_position, -10.0)
	Profile.wear_out(id)


## A blade swung: the beasts close by run.
func _drive_off_beasts() -> void:
	var hit := 0
	for c in get_tree().get_nodes_in_group("hunters"):
		var beast := c as Critter
		if beast != null and beast.is_hunter() and beast.global_position.distance_to(global_position) < SWING_REACH * 1.3:
			beast.scare()
			hit += 1
	if hit > 0:
		GameState.report("揮%s趕走了野獸" % Profile.weapon.get("name", "刀"), "good")


## The pistol fired (a tap): a round from the bag; the beasts ahead (or
## right by) run, and the big ghost hears it.
func _fire() -> void:
	if Profile.bag_take("ammo", 1) != 1:
		Sfx.play("ui_click", -6.0)
		GameState.report("沒有子彈了（子彈要放在背包）", "warn")
		return
	Profile.wear_out("glock")
	Sfx.play_at("gunshot", global_position, -2.0, 0.03)
	Campaign.stat("gunshot")
	var hit: Critter = null
	for c in get_tree().get_nodes_in_group("hunters"):
		var beast := c as Critter
		if beast == null or not beast.is_hunter():
			continue
		var to := beast.global_position - global_position
		if to.length() < GUN_RANGE and (to.length() < SWING_REACH or to.normalized().dot(aim_dir) > GUN_CONE):
			beast.scare()
			hit = beast
	if hit != null:
		GameState.report("開槍嚇跑了%s（子彈剩 %d）" % [hit.get_label(), Profile.bag_count("ammo")], "info")
	else:
		GameState.report("開了一槍（子彈剩 %d）" % Profile.bag_count("ammo"), "info")
	for ghost in get_tree().get_nodes_in_group("big_ghost"):
		ghost.hear(global_position)


## User decision: wolves and the meat-eating dinosaurs chase the player
## (see Critter); one that catches up knocks a carried fish to the ground
## (it can be picked back up, like a G-dropped one), snaps the line if
## you're fishing, and leaves you slowed for a moment.
func animal_attack(attacker: String) -> void:
	cancel_channel("被%s攻擊" % attacker)
	# User request: the angel (alive) and the wraith (rotten) carried turn
	# a pounce aside now and then.
	if randf() < FishLife.beast_ward(Stats.carried()):
		GameState.push_message("%s撲上來，卻被身上的魚的力量擋開了" % attacker)
		GameState.report("%s被擋開了" % attacker)
		return
	# User request (weapons): a blade worn turns the pounce aside - a short
	# stagger, nothing knocked loose, the line kept.
	if held_weapon().get("defend", false):
		Profile.wear_out(Profile.offhand())
		# (the parry seen as a slash - its blow already struck)
		if swing("slash"):
			_swing_landed = true
		stagger_timer = maxf(stagger_timer, PARRY_DEBUFF_DURATION)
		Sfx.play_at("swipe_hit", global_position, -4.0)
		Campaign.stat("parry")
		GameState.push_message("%s撲上來，你揮出%s擋開了牠！" % [attacker, held_weapon().name])
		GameState.report("揮刀擋開了%s" % attacker)
		return
	afflict(ANIMAL_ATTACK_DEBUFF_DURATION, "被%s攻擊，方向亂掉" % attacker, "被%s嚇到，動彈不得" % attacker)
	Campaign.stat("animal_hit")
	if state != State.IDLE:
		_cancel_cast("animal_attack")
	var fish: Dictionary = GameState.drop_one_carried()
	if fish.is_empty():
		GameState.push_message("%s撲了上來！" % attacker)
		GameState.report("%s撲上來了！" % attacker)
		return
	var dropped: DroppedFish = DROPPED_FISH_SCENE.instantiate()
	get_tree().current_scene.add_child(dropped)
	dropped.global_position = global_position + Vector2.RIGHT.rotated(randf() * TAU) * 40.0
	dropped.setup(fish)
	GameState.push_message("%s撲了上來，%s 掉在地上了！" % [attacker, fish.get("name", "魚")])
	GameState.report("%s撲上來，%s掉了" % [attacker, fish.get("name", "魚")])


func _handle_mode_toggle() -> void:
	if state != State.IDLE:
		return
	var held := Input.is_key_pressed(KEY_TAB)
	var just_pressed := held and not _prev_mode_toggle_held
	_prev_mode_toggle_held = held
	if not just_pressed:
		return

	# Bobber -> each lure in stock, in shop order -> back to the bobber.
	var next := _next_lure("" if fishing_mode == FishingMode.BOBBER else current_lure)
	if next == "":
		if fishing_mode == FishingMode.BOBBER:
			GameState.push_message("沒有假餌了，只能用浮標（假餌在商店買）")
			return
		choose_bobber()
	else:
		choose_lure(next)


## User request: picked straight from the backpack (Backpack), or stepped
## through with Tab. Only between casts.
func choose_bobber() -> void:
	if state != State.IDLE or fishing_mode == FishingMode.BOBBER:
		return
	fishing_mode = FishingMode.BOBBER
	GameState.push_message("切換成浮標")


func choose_lure(id: String) -> void:
	if state != State.IDLE or int(lure_stock.get(id, 0)) <= 0:
		return
	if fishing_mode == FishingMode.LURE and current_lure == id:
		return
	fishing_mode = FishingMode.LURE
	current_lure = id
	GameState.push_message("切換成路亞：%s－%s" % [lure_label(id), Profile.LURES[id].desc])


## Legacy debug-key path to the same purchases the title screen's shop UI
## now offers - kept working since it's harmless (nothing here takes
## effect until the next reset_gear()), just no longer the primary way in.
func _handle_shop_input() -> void:
	if _key_just_pressed(KEY_B):
		if Profile.buy_lure("minnow"):
			GameState.push_message("買了一個假餌（放進倉庫），這輪不會生效")
		else:
			GameState.push_message("金幣不夠，買不起假餌（需要 %d）" % Profile.LURES.minnow.cost)
	if _key_just_pressed(KEY_1):
		_try_buy_upgrade("fuel_capacity")
	if _key_just_pressed(KEY_2):
		_try_buy_upgrade("bait_capacity")
	if _key_just_pressed(KEY_3):
		_try_buy_upgrade("flash_cooldown")
	if _key_just_pressed(KEY_4):
		_try_buy_upgrade("rod_distance")
	if _key_just_pressed(KEY_5):
		_try_buy_upgrade("reel_power")


## Design doc request: dropping carried fish lightens the load (see
## carry_speed_ratio()) and leaves a pickup-able, decaying pile behind -
## for someone else, or for yourself once a ghost stops watching this spot.
const FISH_TOSS := 36.0


func _handle_drop_input() -> void:
	# G (keyboard): the 誘惑 throw - held to charge, let go to throw; with no
	# fish picked yet it opens the bag to pick one.
	var g := Input.is_key_pressed(KEY_G)
	var pressed: bool = g and not _key_prev_held.get(KEY_G, false)
	_key_prev_held[KEY_G] = g
	if pressed and GameState.lure_index() < 0:
		pick_lure_fish()
		return
	if g and GameState.lure_index() >= 0:
		lure_held = true
	elif _g_throwing:
		lure_held = false
	_g_throwing = g and GameState.lure_index() >= 0


## User request (誘惑): the fish picked as a lure is thrown - charged like a
## cast (held longer, thrown further; dragged, aimed) - far off to draw the
## big ghost away, or close by to save your skin (and, later, a teammate).
## lure_held: the button / G is held (TouchControls sets it); lure_aim: the
## direction dragged (ZERO: the way you face).
const LURE_THROW_MIN := 30.0
const LURE_THROW_MAX := 260.0
const LURE_CHARGE_TIME := 1.2
var lure_held := false
var lure_aim := Vector2.ZERO
## Set by the touch button: how far it's dragged (0..1) - the throw's
## length; -1 (keyboard): it charges by holding instead.
var lure_pull := -1.0
var lure_charge := 0.0
var _lure_charging := false
var _g_throwing := false
var _lure_guide: LureGuide


## Opens the bag to pick the 誘惑 fish.
func pick_lure_fish() -> void:
	if GameState.carried_fish.is_empty():
		GameState.push_message("身上沒有魚可以當誘餌")
		return
	var bag := backpack()
	if bag != null:
		bag.open_mode("pick_lure")


func backpack() -> Backpack:
	for c in get_tree().current_scene.get_children():
		if c is Backpack:
			return c
	return null


func _update_lure_throw(delta: float) -> void:
	if _lure_guide == null:
		# On a layer of its own that follows the camera: out of reach of the
		# night's darkening (CanvasModulate), so it shows in the dark.
		var layer := CanvasLayer.new()
		layer.layer = 2
		layer.follow_viewport_enabled = true
		add_child(layer)
		_lure_guide = LureGuide.new()
		layer.add_child(_lure_guide)
	if lure_held and GameState.lure_index() >= 0 and state == State.IDLE and (not held or struggling):
		if not _lure_charging:
			_lure_charging = true
			lure_charge = 0.0
		if lure_pull >= 0.0:
			lure_charge = lure_pull
		else:
			lure_charge = minf(lure_charge + delta / LURE_CHARGE_TIME, 1.0)
		_lure_guide.show_throw(global_position, lure_target())
	elif _lure_charging:
		_lure_charging = false
		_lure_guide.hide_throw()
		if not lure_held:
			throw_lure()
		lure_charge = 0.0
		lure_aim = Vector2.ZERO
		lure_pull = -1.0


## The 誘惑 throw called off (its button's touch lost, the bag opened over it): not thrown, the
## aim put away.
func cancel_lure() -> void:
	lure_held = false
	_lure_charging = false
	if _lure_guide != null:
		_lure_guide.hide_throw()
	lure_charge = 0.0
	lure_aim = Vector2.ZERO
	lure_pull = -1.0


## Where the lure fish would land now: out along the aim (dragged, or the
## way you face) by the charge, short of any water.
func lure_target() -> Vector2:
	var dir := lure_aim.normalized() if lure_aim != Vector2.ZERO else aim_dir.normalized()
	var dist := lerpf(LURE_THROW_MIN, LURE_THROW_MAX, lure_charge)
	var to := global_position + dir * dist
	var step := 0
	while step < 20 and Ripple.water_at(get_tree(), to + FEET) != null:
		dist -= 16.0
		to = global_position + dir * maxf(dist, 0.0)
		step += 1
	return to


func throw_lure() -> void:
	var i := GameState.lure_index()
	if i < 0:
		return
	var to := lure_target()
	var fish: Dictionary = GameState.drop_carried_at(i)
	if fish.is_empty():
		return
	var dropped: DroppedFish = DROPPED_FISH_SCENE.instantiate()
	get_tree().current_scene.add_child(dropped)
	dropped.global_position = global_position
	dropped.setup(fish)
	dropped.fly_to(to)
	perform("throw", 0.8)
	GameState.push_message("丟出誘餌 %s（龍會被引過去）" % fish.get("name", "魚"))
	if Profile.settings.get("auto_lure", false):
		# Settings: the cheapest fish carried is the next lure.
		var best := -1
		for j in GameState.carried_fish.size():
			var f: Dictionary = GameState.carried_fish[j]
			if Locks.fish(f):
				continue
			if best < 0 or float(f.get("value", 0.0)) < float(GameState.carried_fish[best].get("value", 0.0)):
				best = j
		GameState.set_lure(best)


## Puts carried fish `index` down at your feet (from the bag).
func put_fish_down(index: int) -> void:
	var fish: Dictionary = GameState.drop_carried_at(index)
	if not fish.is_empty():
		_put_fish_down(fish, global_position + Vector2(randf_range(-10, 10), 10))
		GameState.push_message("把 %s 放在地上" % fish.get("name", "魚"))


## User request (for multiplayer): puts the bag stack at `index` (Profile.bag)
## down on the ground, to be picked up again (DroppedItem).
func put_item_down(index: int) -> void:
	if Locks.bag(index):
		GameState.report(Locks.SAID)
		return
	var e := Profile.bag_remove(index)
	if e.is_empty():
		return
	var key: String = Items.def(e.id).get("lure", "")
	if key != "":
		lure_stock[key] = maxi(int(lure_stock.get(key, 0)) - int(e.count), 0)
		_sync_lures()
		if lure_count <= 0 and fishing_mode == FishingMode.LURE:
			fishing_mode = FishingMode.BOBBER
	var item := DroppedItem.make(e.id, int(e.count))
	item.found = Profile.unnote_found(e.id, int(e.count))
	get_tree().current_scene.add_child(item)
	item.global_position = global_position + Vector2(randf_range(-12, 12), 12)
	GameState.push_message("把 %s 放在地上" % item.title())


func _nearest_dropped_item() -> DroppedItem:
	var best: DroppedItem = null
	var best_d := DroppedItem.PICK_RANGE
	for n in get_tree().get_nodes_in_group("dropped_items"):
		var d := global_position.distance_to(n.global_position)
		if d < best_d:
			best = n
			best_d = d
	return best


## User request (12/6: "石碑會被文物藤纏住，必須用刀具劈開"): what cuts the 文物藤 - the blades, in the off hand.
const BLADES := ["knife", "hatchet", "machete"]


func blade_in_hand() -> bool:
	return Profile.offhand() in BLADES and offhand_in_hand()


## User request (12/9): the crow within reach not yet traded with this night, the nearest; null if none (Raven).
func reachable_raven() -> Raven:
	var best: Raven = null
	var best_d := Raven.REACH
	for n in get_tree().get_nodes_in_group("ravens"):
		var r := n as Raven
		var d := global_position.distance_to(r.global_position)
		if not r.traded and d < best_d:
			best = r
			best_d = d
	return best


## The stone under 文物藤 within reach with something still to do (cut open, or taken down), the nearest.
func reachable_vine_stone() -> VineStone:
	var best: VineStone = null
	var best_d := VineStone.REACH
	for n in get_tree().get_nodes_in_group("vine_stones"):
		var v := n as VineStone
		var d := global_position.distance_to(v.global_position)
		if not v.taken and d < best_d:
			best = v
			best_d = d
	return best


## User request (12/8, "5A"): the book by a house within reach not yet picked up, the nearest; null if none.
func reachable_book() -> BookFind:
	var best: BookFind = null
	var best_d := BookFind.REACH
	for n in get_tree().get_nodes_in_group("book_finds"):
		var b := n as BookFind
		var d := global_position.distance_to(b.global_position)
		if not b.taken and d < best_d:
			best = b
			best_d = d
	return best


## The book picked up: the camp's at once, for its shelf (kept whatever becomes of the night, as the records are).
func take_book(b: BookFind) -> void:
	if b == null or b.taken:
		return
	var id := b.take()
	perform("pick", PICK_TIME)
	Profile.find_book(id)
	Campaign.stat("books_found")
	Sfx.play("ui_open", -8.0)
	GameState.push_message("撿起一本書：《%s》\n回營地後可以放上書架。" % str(Books.find(id).get("title", "")))


## The crow's trade window opened (RavenTrade: what it takes, and the record handed over).
func trade_with_raven(r: Raven) -> void:
	if r == null or r.traded:
		return
	var window := RavenTrade.new()
	window.raven = r
	window.player = self
	get_parent().add_child(window)


## The crow's record taken (RavenTrade, once a trade's made): the camp's, said as every record found is.
func keep_raven_news(id: String) -> void:
	if id != "":
		Sfx.play("ui_open", -8.0)
		GameState.push_message("跟烏鴉換到一份舊紀錄：〈%s〉\n回營地後可以在剪報冊裡讀。" % str(Newspapers.find(id).get("headline", "")))


## The 文物藤 cut off the stone with the blade in hand (a swing): its words seen.
func cut_vines(v: VineStone) -> void:
	if v == null or v.cut or not blade_in_hand():
		return
	swing("slash")
	v.cut_open()
	Campaign.stat("vines_cut")
	Sfx.play_at("swipe_hit", global_position, -8.0)
	GameState.push_message("劈開了文物藤，底下是一塊%s。" % ("石碑" if v.stele else "泥板"))


## The stone's words taken down, the tablet picked up.
func take_vine_record(v: VineStone) -> void:
	if v == null or not v.cut or v.taken:
		return
	var stele := v.stele
	var id := v.take()
	perform("pick", PICK_TIME)
	_keep_news(id, "把石碑上的字拓了下來" if stele else "撿起一塊泥板")


## User request (12/6): a record found is the camp's at once - not in the bag, so kept whatever becomes of the run
## (the dragon takes back the fish, not the words: GameState.caught); read there, in the 剪報冊, not out here.
func _keep_news(id: String, how: String) -> void:
	Profile.find_news(id)
	Campaign.stat("news_found")
	Sfx.play("ui_open", -8.0)
	GameState.push_message("%s：〈%s〉\n回營地後可以在剪報冊裡讀。" % [how, str(Newspapers.find(id).get("headline", ""))])


func _pick_up_item(item: DroppedItem) -> void:
	if item == null:
		return
	var n := Profile.bag_put(item.item_id, item.count)
	if n <= 0:
		GameState.push_message("背包滿了，放不下")
		return
	# (the map's finds, the ones of them picked up, lost again should it die)
	var found := mini(n, item.found)
	Profile.note_found(item.item_id, found)
	item.found -= found
	perform("pick", PICK_TIME)
	var key: String = Items.def(item.item_id).get("lure", "")
	if key != "":
		lure_stock[key] = int(lure_stock.get(key, 0)) + n
		_sync_lures()
	if n < item.count:
		item.count -= n
		GameState.push_message("撿起了一部分（背包滿了）")
		return
	GameState.push_message("撿起了 %s" % item.title())
	item.pick_up()


## Tosses carried fish `index` a little way ahead (also from the backpack):
## thrown to the big ghost, it stops to eat it (BigGhost). Into the water
## it isn't - then at your feet.
func throw_fish(index: int) -> void:
	var fish: Dictionary = GameState.drop_carried_at(index)
	if fish.is_empty():
		return
	var toss := global_position + aim_dir.normalized() * FISH_TOSS
	_put_fish_down(fish, global_position if Ripple.water_at(get_tree(), toss + FEET) != null else toss)
	GameState.push_message("丟出了一條 %s，跑得更快了（龍會被魚引開）" % fish.get("name", "魚"))


func _put_fish_down(fish: Dictionary, at: Vector2) -> void:
	var dropped: DroppedFish = DROPPED_FISH_SCENE.instantiate()
	get_tree().current_scene.add_child(dropped)
	dropped.global_position = at
	dropped.setup(fish)


func _key_just_pressed(key: int) -> bool:
	var held := Input.is_key_pressed(key)
	var was_held: bool = _key_prev_held.get(key, false)
	_key_prev_held[key] = held
	return held and not was_held


func _try_buy_upgrade(upgrade_key: String) -> void:
	var def: Dictionary = Profile.UPGRADE_DEFS[upgrade_key]
	if Profile.buy_upgrade(upgrade_key):
		GameState.push_message("升級了%s！（Lv.%d）" % [def.label, Profile.get_upgrade_level(upgrade_key)])
	else:
		GameState.push_message("升不了級（金幣不夠或已滿級）")


## User request (rod mode): while a way is asked - a fish's move, a lure's bite - you
## stand still and the left stick (or WASD) is the rod: push it the way shown (FightPanel's
## arrow; up is along the line). Hold it ROD_RELEASE s the wrong way and it's let go for that
## move - you want to run, and the stick walks you again.
const ROD_RELEASE := 0.6
## "The wrong way": further than 45 deg from the way asked.
const ROD_WRONG_DOT := 0.7071
## Rod mode is on (the character stands still), and the stick's push while it is (its own
## frame: up is along the line; ZERO otherwise).
var rod_mode := false
var rod_vec := Vector2.ZERO
var _rod_serial := -1
var _rod_wrong := 0.0
var _rod_released := false
## User request (the lure's strike, smooth): the stick already pushed when a lure's bite
## comes (walking, retrieving on the move) doesn't strike the way it happened to point -
## it counts once let go of or turned off that way (ROD_FRESH_DOT); stood still meanwhile.
const ROD_FRESH_DOT := 0.9
var _rod_stale := Vector2.ZERO


## The left stick's push, or the keys' (full), whichever is held.
func _rod_input() -> Vector2:
	var v := _move_joystick.output
	if v.length() >= 0.05:
		return v.limit_length(1.0)
	v = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	return v.normalized()


func _update_rod(delta: float) -> void:
	var asked := Vector2.ZERO
	var serial := -1
	if state == State.REELING and fight != null and fight.prompt_active():
		asked = FightPanel.to_frame(fight.prompt_dir())
		serial = fight.move_serial
		# (the lesson's level: the first way asked, Willow says what it is)
		Campaign.aside("fight")
	elif state == State.BITE and fishing_mode == FishingMode.LURE and strike_dir != Vector2.ZERO:
		asked = FightPanel.to_frame(strike_dir.normalized())
		serial = -2
	var stick := _rod_input()
	if serial != _rod_serial:
		_rod_serial = serial
		_rod_wrong = 0.0
		_rod_released = false
		_rod_stale = stick if serial == -2 and stick.length() >= 0.5 else Vector2.ZERO
	if asked == Vector2.ZERO:
		rod_mode = false
		rod_vec = Vector2.ZERO
		return
	if _rod_stale != Vector2.ZERO:
		# (held on from before the bite: not a strike till it's let go or turned)
		if stick.length() < 0.3 or stick.normalized().dot(_rod_stale.normalized()) < ROD_FRESH_DOT:
			_rod_stale = Vector2.ZERO
		else:
			rod_mode = true
			rod_vec = Vector2.ZERO
			return
	if not _rod_released:
		if stick.length() >= 0.5 and stick.normalized().dot(asked.normalized()) < ROD_WRONG_DOT:
			_rod_wrong += delta
			if _rod_wrong >= ROD_RELEASE:
				_rod_released = true
		else:
			_rod_wrong = 0.0
	rod_mode = not _rod_released
	rod_vec = stick if rod_mode else Vector2.ZERO


func _physics_process(delta: float) -> void:
	_update_rod(delta)
	water_ghost_timer = max(water_ghost_timer - delta, 0.0)
	fear_timer = maxf(fear_timer - delta, 0.0)
	stagger_timer = maxf(stagger_timer - delta, 0.0)
	_confuse_redirect -= delta
	poison_timer = maxf(poison_timer - delta, 0.0)
	_tick_stress(delta)
	move_left = maxf(move_left - delta, 0.0)
	if _escape_left >= 0.0:
		_escape_left -= delta
		if struggling:
			_escape_left = -1.0
		elif _escape_left < 0.0:
			GameState.escape()
	vigor_timer = maxf(vigor_timer - delta, 0.0)
	ward_timer = maxf(ward_timer - delta, 0.0)
	glow_timer = maxf(glow_timer - delta, 0.0)
	_sync_glow_light()
	_watch_abilities(delta)
	_watch_bag(delta)
	binoculars_cooldown = maxf(binoculars_cooldown - delta, 0.0)
	if _knock_time > 0.0:
		# Staggering back, free. (Not into deep water, though - out there anywhere's walkable,
		# and the shore can lead somewhere the land doesn't.)
		_knock_time = maxf(_knock_time - delta, 0.0)
		velocity = _knock_dir * KNOCK_SPEED * (_knock_time / KNOCK_TIME)
		var from := position
		move_and_slide()
		if not _too_deep(from) and _crosses_deep(from, position):
			position = from
			_knock_time = 0.0
		return
	if held:
		velocity = Vector2.ZERO
		if struggling:
			# Seconds to get loose: the light, a fish thrown, the heart.
			_update_aim()
			_update_lure_throw(get_physics_process_delta_time())
			if _key_just_pressed(KEY_H):
				use_heart_to_escape()
		return
	_update_aim()
	_update_movement()
	_tick_channel(delta)
	_update_noise()
	_update_fishing(delta)
	_handle_mode_toggle()
	_handle_shop_input()
	_handle_drop_input()
	_update_swing(delta)
	_auto_defend()
	# Q swings the off hand's thing (a tap of the right stick on a phone).
	if _key_just_pressed(KEY_Q):
		tap_right()
	_update_lure_throw(get_physics_process_delta_time())
	_handle_action_input(delta)


func _update_aim() -> void:
	if state == State.REELING:
		# Design doc §4.4: while reeling, facing/light lock onto the fish
		# instead of free aim, so the player isn't fighting two things.
		var to_fish := cast_target - global_position
		if to_fish.length() > 1.0:
			aim_dir = to_fish.normalized()
	elif fishing_mode == FishingMode.LURE and state == State.WAITING and _is_action_pressed():
		# Design doc §4.2 "視野弱點": hands are busy jigging the lure, so
		# aim just holds still instead of tracking mouse/stick input.
		pass
	elif _lure_charging and lure_aim != Vector2.ZERO:
		aim_dir = lure_aim.normalized()
	elif touch_aim != Vector2.ZERO:
		aim_dir = touch_aim
	elif skill_held and skill_aim != Vector2.ZERO:
		# The light skill being aimed (TouchControls).
		aim_dir = skill_aim
	elif _aim_joystick.is_pressed and _aim_joystick.output.length() > 0.15:
		# The right stick aims the cast (and the light with it).
		aim_dir = _aim_joystick.output.normalized()
	elif _mouse_aiming():
		var to_mouse := RunView3D.mouse_world(get_viewport(), get_global_mouse_position()) - global_position
		if to_mouse.length() > 4.0:
			aim_dir = to_mouse.normalized()
	elif state == State.IDLE and velocity.length() > 5.0:
		# User request: left alone, the light points the way you walk.
		aim_dir = velocity.normalized()
	_update_light_skill()
	facing_indicator.position = aim_dir * 18.0 - Vector2(3.0, 3.0)


## User request: the light is a skill, Brawl Stars' super as the model -
## its own button (TouchControls) next to the right stick, which fishes.
## Drag the button to aim the light (left alone it follows your walk), hold
## it to charge the light up - brighter, further, a longer stun - and let
## go: a ghost in the light is flashed. A quick tap flashes the nearest
## ghost close by for a short stun - for when one's about to grab you.
## (Desktop: hold the right mouse button to aim; F flashes.)
const AIM_TAP_TIME := 0.22
const LIGHT_CHARGE_TIME := 1.2
## A tap only reaches a ghost this close, and holds it this much less long.
const TAP_FLASH_REACH := 90.0
const TAP_STUN_SCALE := 0.6
## Set by TouchControls while the light button is held / dragged.
var skill_held := false
var skill_aim := Vector2.ZERO
var skill_dragged := false
var _was_aiming := false
var _aim_time := 0.0


func _mouse_aiming() -> bool:
	return not DisplayServer.is_touchscreen_available() and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)


func _update_light_skill() -> void:
	var aiming: bool = skill_held or _mouse_aiming()
	var lantern: Lantern = get_node("Lantern")
	if aiming:
		_aim_time = 0.0 if not _was_aiming else _aim_time + get_physics_process_delta_time()
		# User request: held on, the light charges up - brighter and brighter.
		lantern.boost = clampf((_aim_time - AIM_TAP_TIME) / LIGHT_CHARGE_TIME, 0.0, 1.0) if lantern.lit else 0.0
	elif _was_aiming and (not held or struggling):
		if _aim_time < AIM_TAP_TIME and not skill_dragged:
			_tap_flash(lantern)
		else:
			lantern.release_flash()
		skill_aim = Vector2.ZERO
		skill_dragged = false
	_was_aiming = aiming


## A quick tap: the nearest ghost close by, if any, gets a short flash.
func _tap_flash(lantern: Lantern) -> void:
	lantern.boost = 0.0
	var ghost := lantern.nearest_ghost()
	if ghost == null or ghost.global_position.distance_to(global_position) > TAP_FLASH_REACH:
		GameState.push_message("身邊沒有鬼")
		return
	aim_dir = (ghost.global_position - global_position).normalized()
	lantern.release_flash(TAP_STUN_SCALE)


func _update_movement() -> void:
	var input_dir := _move_joystick.output
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	elif input_dir.length() < 0.05:
		# Keyboard is a desktop-testing fallback for the left stick.
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			input_dir.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			input_dir.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			input_dir.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			input_dir.y += 1.0
		input_dir = input_dir.normalized()
		# (a fish on, the keys walk - there's no half-push on a key, and at
		# a run off from the fish the line goes: turned_away)
		if state == State.REELING:
			input_dir *= KEY_FIGHT_WALK

	# Design doc request: a water ghost hit scrambles steering for a bit -
	# the input direction wobbles randomly instead of going where aimed.
	if fear_timer > 0.0:
		input_dir = Vector2.ZERO
	elif water_ghost_timer > 0.0 and input_dir.length() > 0.05:
		# (confused: the stick says walk, the way's picked at random, a new one now and again)
		if _confuse_redirect <= 0.0:
			_confuse_angle = randf() * TAU
			_confuse_redirect = randf_range(CONFUSE_REDIRECT.x, CONFUSE_REDIRECT.y)
		input_dir = Vector2.from_angle(_confuse_angle) * input_dir.length()
	elif stagger_timer > 0.0 and input_dir.length() > 0.05:
		input_dir = input_dir.rotated(randf_range(-1.2, 1.2))

	var carry_ratio: float = carry_speed_ratio(GameState.carried_fish.size())
	var affliction_ratio: float = WATER_GHOST_SPEED_MULT if (water_ghost_timer > 0.0 or stagger_timer > 0.0) else 1.0
	if poison_timer > 0.0:
		affliction_ratio *= POISON_SPEED_MULT
	if under_red_lamp():
		affliction_ratio *= RED_LAMP_SLOW
	# Low spirit: heavier on their feet (Profile.SPIRIT_SPEED).
	var spirit_ratio: float = Profile.SPIRIT_SPEED[Profile.spirit_penalty()]
	var vigor_ratio: float = VIGOR_SPEED if vigor_timer > 0.0 else 1.0
	# (a swing of the off hand's thing is stood to - SWINGS; so is a way asked of the rod)
	if (swing_left > 0.0 and not _auto_swing) or rod_mode:
		input_dir = Vector2.ZERO
	velocity = input_dir * SPEED * carry_ratio * affliction_ratio * spirit_ratio * vigor_ratio * night_ratio()
	var before := position
	move_and_slide()
	position.x = clamp(position.x, edge, WORLD_WIDTH - edge)
	position.y = clamp(position.y, edge, WORLD_HEIGHT - edge)
	if state == State.IDLE and Abilities.has("dog"):
		_sniff_walk += (position - before).length()
		if _sniff_walk >= Abilities.DOG_SNIFF_STEP:
			_sniff_walk = 0.0
			if Abilities.roll(Abilities.DOG_SNIFF_CHANCE):
				sniff()
	# Keep out of deep water, sliding along the shallows' edge. (Only
	# blocks stepping deeper - never traps someone already out there.)
	# User report (stuck on a strip of shore): the step that went too deep was tried again only
	# straight across or straight down the map - on a shore running aslant both go into the
	# water, and the traveller couldn't move at all. Now the nearest way to the one asked that's
	# neither deep nor into anything is taken (SHORE_TURNS), slower the further it's turned.
	# User report (stuck by the water, every way refused): the step was judged by where it
	# ended - walking the shore it could hop a sliver of deep water a step wide onto a dry speck
	# past it, and from there every step went into the sliver. The whole step's looked along now
	# (_crosses_deep), so a sliver's never hopped.
	if not _too_deep(before) and _crosses_deep(before, position):
		var want := velocity * get_physics_process_delta_time()
		position = before
		_step_along(want)
	_watch_stuck(input_dir, position - before)


## The ways tried, turned from the one asked (degrees, nearest first), when it's blocked.
const SHORE_TURNS := [20.0, -20.0, 40.0, -40.0, 60.0, -60.0, 80.0, -80.0]
## A step turned this far still goes at least this share of the way.
const SHORE_SLOW := 0.35


## `want` (a step) taken the nearest way to it that's neither into deep water nor into
## anything solid; false if every way's shut.
func _step_along(want: Vector2) -> bool:
	if want.length() < 0.01:
		return false
	for turn in SHORE_TURNS:
		var a := deg_to_rad(float(turn))
		var step := want.rotated(a) * maxf(cos(a), SHORE_SLOW)
		if _crosses_deep(position, position + step) or test_move(global_transform, step):
			continue
		position += step
		return true
	return false


## Whether the way from `a` to `b` goes into deep water anywhere along it (looked at every
## DEEP_LOOK px - finer than a step, so no sliver of it is stepped over).
const DEEP_LOOK := 1.0


func _crosses_deep(a: Vector2, b: Vector2, look := DEEP_LOOK) -> bool:
	var n := maxi(ceili(a.distance_to(b) / look), 1)
	for i in range(1, n + 1):
		if _too_deep(a.lerp(b, float(i) / n)):
			return true
	return false


## User report: stuck where the stick did nothing. A safety net under the movement: pushed
## STUCK_TIME s without getting anywhere, and every way shut (not just the one pushed - a wall
## or the map's edge stays a wall), the traveller's set down on the nearest open ground.
const STUCK_TIME := 1.2
const STUCK_MOVE := 3.0
const STUCK_REACH := 260.0
var _stuck_for := 0.0
var _stuck_moved := 0.0


func _watch_stuck(input_dir: Vector2, moved: Vector2) -> void:
	var pushing := input_dir.length() > 0.3 and fear_timer <= 0.0 and not rod_mode and swing_left <= 0.0 \
		and not held and not struggling and SPEED > 0.0
	if not pushing:
		_stuck_for = 0.0
		_stuck_moved = 0.0
		_pocket_for = 0.0
		_pocket_from = position
		return
	var dt := get_physics_process_delta_time()
	_watch_pocket(dt)
	_stuck_for += dt
	_stuck_moved += moved.length()
	if _stuck_for < STUCK_TIME:
		return
	var went := _stuck_moved
	_stuck_for = 0.0
	_stuck_moved = 0.0
	if went >= STUCK_MOVE or not shut_in(position):
		return
	_set_down_outside(pocket_cells(position))


## Moved to open ground near by - not in `pocket` (see pocket_cells), nor in another one (an
## island across the water, say) - and told so.
func _set_down_outside(pocket: Dictionary) -> void:
	var avoid := pocket.duplicate()
	for _try in 4:
		var free := open_ground_near(position, avoid)
		if free == position:
			return
		var more := pocket_cells(free)
		if more.is_empty():
			position = free
			_pocket_from = free
			_pocket_for = 0.0
			GameState.push_message("被卡住了，幫你移到旁邊的空地")
			return
		avoid.merge(more)


## User report (stuck by the water - not every way shut, just none that led anywhere): a
## second net, for a pocket. Pushed POCKET_TIME s without once getting POCKET_SPAN from where
## it began, the ground about is gone over (pocket_cells); if nothing in POCKET_REACH leads on
## out, the traveller's set down on open ground outside it.
const POCKET_TIME := 3.0
const POCKET_SPAN := 40.0
const POCKET_CELL := 8.0
const POCKET_REACH := 160.0
var _pocket_from := Vector2.ZERO
var _pocket_for := 0.0


func _watch_pocket(dt: float) -> void:
	if position.distance_to(_pocket_from) > POCKET_SPAN:
		_pocket_from = position
		_pocket_for = 0.0
		return
	_pocket_for += dt
	if _pocket_for < POCKET_TIME:
		return
	_pocket_for = 0.0
	var pocket := pocket_cells(position)
	if not pocket.is_empty():
		_set_down_outside(pocket)


## Where the traveller can get to from `at`, walking (cells POCKET_CELL apart, 4 ways, each
## step tried as it'd be walked: not into deep water, not into anything solid) - if it's all
## within POCKET_REACH of `at`: {Vector2i cell (the map's, POCKET_CELL square): true}. Empty if
## it leads further - or `at` is out in deep water, where every way's open.
func pocket_cells(at: Vector2) -> Dictionary:
	if _too_deep(at):
		return {}
	var was := position
	var seen := {Vector2i.ZERO: true}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var reach_cells := POCKET_REACH / POCKET_CELL
	var ways: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
	var out := false
	while not queue.is_empty() and not out:
		var c: Vector2i = queue.pop_front()
		position = at + Vector2(c) * POCKET_CELL
		for w in ways:
			var n: Vector2i = c + w
			if seen.has(n):
				continue
			var step := Vector2(w) * POCKET_CELL
			var p := position + step
			if p.x < edge or p.y < edge or p.x > WORLD_WIDTH - edge or p.y > WORLD_HEIGHT - edge \
					or _crosses_deep(position, p, 2.0) or test_move(global_transform, step):
				continue
			if Vector2(n).length() > reach_cells:
				out = true
				break
			seen[n] = true
			queue.append(n)
	position = was
	if out:
		return {}
	var cells := {}
	for c in seen:
		cells[_pocket_key(at + Vector2(c) * POCKET_CELL)] = true
	return cells


static func _pocket_key(p: Vector2) -> Vector2i:
	return Vector2i((p / POCKET_CELL).round())


## Is there no way at all out of `at` (each of 16 ways, a step long: deep water or something solid)?
func shut_in(at: Vector2) -> bool:
	var was := position
	position = at
	var shut := true
	for i in 16:
		var step := Vector2.from_angle(TAU * i / 16.0) * 6.0
		if not _crosses_deep(at, at + step) and not test_move(global_transform, step):
			shut = false
			break
	position = was
	return shut


## The nearest place to `at` the traveller stands clear on, out of deep water, with room to walk
## off it every way (spiralling out to STUCK_REACH) - and, given a pocket (pocket_cells), not in
## it or right by it; `at` itself if there's none.
func open_ground_near(at: Vector2, pocket := {}) -> Vector2:
	var was := position
	var found := at
	var r := 8.0
	while r <= STUCK_REACH and found == at:
		var n := maxi(int(TAU * r / 8.0), 8)
		for i in n:
			var p := at + Vector2.from_angle(TAU * i / n) * r
			if p.x < edge or p.y < edge or p.x > WORLD_WIDTH - edge or p.y > WORLD_HEIGHT - edge or _too_deep(p):
				continue
			if not pocket.is_empty() and _in_pocket(pocket, p):
				continue
			position = p
			if test_move(global_transform, Vector2.ZERO):
				continue
			var open := 0
			for j in 8:
				var step := Vector2.from_angle(TAU * j / 8.0) * 10.0
				if not _crosses_deep(p, p + step) and not test_move(global_transform, step):
					open += 1
			if open == 8:
				found = p
				break
		r += 8.0
	position = was
	return found


## Whether `p` is in a pocket (pocket_cells) or right by it.
static func _in_pocket(pocket: Dictionary, p: Vector2) -> bool:
	var c := _pocket_key(p)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			if pocket.has(c + Vector2i(dx, dy)):
				return true
	return false


func _too_deep(pos: Vector2) -> bool:
	if Dock.on_walkway(get_tree(), pos + FEET):
		return false
	for zone in get_tree().get_nodes_in_group("water_zones_common"):
		if zone.contains(pos + FEET):
			return true
	return false


func _update_noise() -> void:
	# Design doc §3.1: casting/reeling/running are heard, not just seen.
	# §4.2: lure is "捲線聲持續" (constant reel sound) while bobber is quiet.
	var noise := 0.0
	if velocity.length() > 1.0:
		noise = max(noise, 90.0)
	if state == State.REELING:
		noise = max(noise, 110.0)
	elif state == State.WAITING:
		if fishing_mode == FishingMode.LURE and _is_action_pressed():
			noise = max(noise, 110.0)
		else:
			noise = max(noise, 40.0)
	elif state == State.BITE:
		noise = max(noise, 40.0)
	current_noise_radius = noise


## User request: the right stick fishes (Brawl Stars' attack stick as the
## model): a finger on it is the fishing action held - so it casts, strikes
## and reels - its direction aims the cast (and answers a fish's sideways
## run) and, while casting, how far it's pulled sets how far the cast goes
## (the landing mark shows where). A tap casts ahead at CAST_TAP_RATIO -
## or, with the off hand's thing held (user request), swings it (SWING_TAP);
## held still, the cast goes out at CAST_TAP_RATIO. Space on a keyboard
## (held to charge).
const CAST_TAP_RATIO := 0.55
## User request: the cast charges 40% slower than it used to (full charge
## took MAX_CHARGE_TIME seconds) so it's easier to stop where you want.
## The stick's pull sets where the charge is heading; it gets there at this
## pace (and backs off twice as fast).
const CHARGE_RATE := 0.6
var _cast_dragged := false
var _cast_by_stick := false

## User request: a perfect strike - right as the float goes under, the
## first part of the bite window (this share of it, within these bounds)
## - starts the fight with the fish already worn (FishFight.perfect_hook).
const PERFECT_HOOK_SHARE := 0.45
const PERFECT_HOOK_TIME := Vector2(0.2, 0.35)
## User request: shine the light on the float and fish come to it. Hold
## the light button aimed at the float (charging the light - the lamp
## already points at the float after a cast, so it's the focused beam that
## lures): the wait for a bite runs up to LIGHT_LURE_MULT times as fast
## with the charge. Letting go with no ghost in the light flashes nothing.
## But the light on the water can draw the water ghost up too, for someone
## standing at the edge (a chance per second, at most once a cast).
const LIGHT_LURE_MULT := 2.2
const LIGHT_LURE_GHOST_CHANCE := 0.04
## How strongly the light is luring (0 = not): the charge, on the float.
var light_lure := 0.0
var _lured_this_cast := false
var _lure_ghost_came := false


func _cast_stick_touched() -> bool:
	return _aim_joystick._touch_index != -1


func _is_action_pressed() -> bool:
	return Input.is_key_pressed(KEY_SPACE) or _cast_stick_touched()


## User request: the action button only fishes. Everything else - offering
## fish at the altar, refuelling, the oil drum, picking a dropped fish back
## up, catching a critter for bait, turning a rock, escaping - is offered
## by a button at the thing itself whenever it can be done (ActionPrompt,
## from interaction() below), held or tapped like before; E on a keyboard.
func interaction() -> Dictionary:
	if held or state != State.IDLE or GameState.run_over or channeling():
		return {}
	if in_altar_zone and not GameState.carried_fish.is_empty():
		return _offer(get_parent().get_node("Altar"), "祭壇", "獻祭", false, -34.0)
	if in_escape_zone and GameState.day_phase == GameState.DayPhase.ESCAPE:
		return _offer(get_parent().get_node("EscapePoint"), "渡石", "逃離", false, -30.0)
	# (user request, 12/9: the crow traded with - in place of the 文物樹; 12/6: the 文物藤 cut off a stone with a blade -
	# before, seen but not opened)
	var raven := reachable_raven()
	if raven != null and Campaign.taught("news"):
		# (at its feet, not over its head - user request, 12/9: its chatter's over its head)
		return _offer(raven, raven.title(), "交換", false, 30.0)
	var vine := reachable_vine_stone()
	if vine != null and Campaign.taught("vine"):
		if not vine.cut:
			var cut_offer := _offer(vine, vine.title(), "劈開" if blade_in_hand() else "需要刀具", false, -36.0)
			cut_offer["locked"] = not blade_in_hand()
			return cut_offer
		return _offer(vine, vine.title(), "拓印" if vine.stele else "撿起", false, -36.0)
	# (user request, 12/8 "5A": a book by a house, chapter 7 on)
	var book := reachable_book()
	if book != null and Campaign.taught("book"):
		return _offer(book, book.title(), "撿起", false, -20.0)
	var item := _nearest_dropped_item()
	if item != null:
		return _offer(item, item.title(), "撿起", false, -22.0)
	if in_fuel_zone and _fuel_station != null:
		var station := "營地油桶 %d/%d" % [int(_fuel_station.total_fuel), int(_fuel_station.max_total_fuel)]
		var lantern: Lantern = get_node("Lantern")
		if _fuel_station.total_fuel > 0.0 and lantern.fuel < lantern.max_fuel - 0.5:
			return _offer(_fuel_station, station, "補充", false, -42.0)
	if in_dropped_fish_zone and is_instance_valid(_dropped_fish):
		return _offer(_dropped_fish, _dropped_fish.label.text, "撿回", false, -22.0)
	var critter := reachable_critter()
	if critter != null:
		return _offer(critter, critter.get_label(), "抓餌", false, -20.0)
	# User request: once the quota's met, Willow (before the altar) can be
	# talked to - it tells what offerings turned up.
	var willow := get_tree().get_first_node_in_group("willow") as Node2D
	if willow != null and willow.can_talk() and global_position.distance_to(willow.global_position) < TALK_RANGE:
		# (its name as shown - the old turtle now: user request, 12/9 "老龜取代柳")
		return _offer(willow, StoryLines.WILLOW, "對話", false, -34.0)
	var mushroom := reachable_mushroom()
	if mushroom != null:
		return _offer(mushroom, mushroom.label, "採集", false, -24.0)
	var frost_bloom := frost_flower_here()
	if frost_bloom != null:
		# (the cold soil: dug with the shovel in the off hand)
		var dig_offer := _offer(frost_bloom, "冷凍花", "挖掘" if Profile.has_shovel() else "需要鏟子", false, -34.0)
		# (not to be done as things are: shown greyed, not as a button to press - ActionPrompt)
		dig_offer["locked"] = not Profile.has_shovel()
		return dig_offer
	if in_rock_zone and _rock != null and _rock.active and Campaign.taught("bait"):
		return {"at": _rock.prompt_anchor(), "name": "石頭", "verb": "翻開", "hold": false}
	var tree := choppable_tree()
	if tree != null:
		return {"at": tree.global_position + Vector2(0, -30), "name": "樹", "verb": "砍樹", "hold": false}
	return {}


## User request (the hatchet and the machete): the nearest tree in reach
## that can be chopped, with a chopping weapon worn; null otherwise.
func choppable_tree() -> MapTree:
	if int(held_weapon().get("chop", 0)) <= 0:
		return null
	var best: MapTree = null
	var best_d := CHOP_REACH
	for t in get_tree().get_nodes_in_group("trees"):
		var tree := t as MapTree
		if tree == null or tree.chopped:
			continue
		var d := global_position.distance_to(tree.global_position)
		if d < best_d:
			best_d = d
			best = tree
	return best


const TALK_RANGE := 40.0


func _talk_to_willow() -> void:
	var box: DialogBox = null
	for c in get_parent().get_children():
		if c is DialogBox:
			box = c
	if box == null:
		return
	var lines := ["「祭品我都收下了。這次祭壇回應的供品有這些……」", ""]
	for o in GameState.offering_pool:
		var label: String = GameState.offering_name(o)
		if o.is_evil:
			lines.append("・邪惡供品——散發著不祥的氣息，什麼都不會給你")
		elif o.taken:
			lines.append("・%s（%d 金幣）——已經被拿走了" % [label, o.value])
		else:
			lines.append("・%s（%d 金幣）" % [label, o.value])
	if GameState.offering_pool.is_empty():
		lines.append("・（什麼都沒有）")
	lines.append("")
	lines.append("「去渡石吧，離開時會帶走其中一份不是邪惡的供品——魚骨可以賣給商人。」")
	box.say(StoryLines.WILLOW, "\n".join(lines))


func _offer(node: Node2D, title: String, verb: String, hold: bool, lift: float) -> Dictionary:
	return {"at": node.global_position + Vector2(0, lift), "name": title, "verb": verb, "hold": hold}


func _is_use_pressed() -> bool:
	return Input.is_key_pressed(KEY_E)


func _handle_interaction(delta: float) -> void:
	var use_held := _is_use_pressed()
	var use_pressed := use_held and not _prev_use_held
	_prev_use_held = use_held
	var offer := interaction()
	var verb: String = offer.get("verb", "")
	if verb != "獻祭" and sacrifice_progress > 0.0:
		sacrifice_progress = 0.0
		sacrifice_progress_updated.emit(0.0)
	match verb:
		"獻祭":
			# User request: a tap opens the bag to pick the fish to offer.
			if use_pressed:
				var bag := backpack()
				if bag != null:
					bag.open_mode("sacrifice")
		"撿起":
			if use_pressed:
				var tablet := reachable_vine_stone()
				var book := reachable_book()
				if book != null and Campaign.taught("book") and not (tablet != null and tablet.cut and not tablet.stele):
					take_book(book)
				elif tablet != null and tablet.cut and not tablet.stele:
					take_vine_record(tablet)
				else:
					_pick_up_item(_nearest_dropped_item())
		"劈開":
			if use_pressed:
				cut_vines(reachable_vine_stone())
		"需要刀具":
			if use_pressed:
				GameState.push_message("要把獵刀、手斧或開山刀拿在副手，才劈得開文物藤（商店有賣）")
		"拓印":
			if use_pressed:
				take_vine_record(reachable_vine_stone())
		"翻開":
			if use_pressed:
				_turn_rock()
		"採集":
			if use_pressed:
				_pick_mushroom(reachable_mushroom())
		"交換":
			if use_pressed:
				var raven := reachable_raven()
				if raven != null and Campaign.taught("news") and not raven.trading:
					trade_with_raven(raven)
		"挖掘":
			if use_pressed:
				dig(frost_flower_here())
		"需要鏟子":
			if use_pressed:
				GameState.push_message("要把鏟子裝備在副手，才挖得動冷凍花下的土（商店有賣）")
		"砍樹":
			if use_pressed:
				swing("chop")
		"逃離":
			# (The user's Kneeling clip) down on a knee at the 渡石 a moment,
			# then away - struggling free of a ghost calls it off.
			if use_pressed and _escape_left < 0.0:
				perform("kneel", ESCAPE_KNEEL + 0.4)
				_escape_left = ESCAPE_KNEEL
		"補充":
			if use_pressed:
				var lantern: Lantern = get_node("Lantern")
				if _fuel_station.try_refuel(lantern):
					Campaign.stat("refuel")
					GameState.push_message("煤油加滿了！（營地油桶剩 %d/%d）" % [int(_fuel_station.total_fuel), int(_fuel_station.max_total_fuel)])
		"撿回":
			if use_pressed:
				_pick_up_dropped_fish()
		"抓餌":
			if use_pressed:
				var target := reachable_critter()
				if net_in_hand() and swing("scoop"):
					_scoop_target = target
				else:
					_catch_critter()
		"對話":
			if use_pressed:
				Campaign.stat("willow_talk")
				_talk_to_willow()


func _handle_action_input(delta: float) -> void:
	var held := _is_action_pressed()
	var just_pressed := held and not _prev_action_held
	var just_released := (not held) and _prev_action_held

	_handle_interaction(delta)

	match state:
		State.IDLE:
			if swing_left > 0.0:
				pass
			elif _stick_press >= 0.0:
				# A press on the stick with the off hand held: a tap swings it,
				# held on (or dragged) it's the rod - a cast.
				_stick_press += delta
				var dragged: bool = _aim_joystick.is_pressed and _aim_joystick.output.length() > SWING_DRAG
				if not held:
					_stick_press = -1.0
					tap_right()
				elif dragged or _stick_press > SWING_TAP:
					_stick_press = -1.0
					_try_start_charge()
			elif just_pressed and _cast_stick_touched() and (offhand_in_hand() or shoos()):
				_stick_press = 0.0
			elif just_pressed:
				_try_start_charge()
		State.CHARGING:
			if held and _cast_stick_touched():
				# Pulled this far: heading this far out.
				_cast_by_stick = true
				if _aim_joystick.is_pressed:
					_cast_dragged = true
				var pull: float = _aim_joystick.output.length() if _aim_joystick.is_pressed else CAST_TAP_RATIO
				var target := clampf(pull, 0.0, 1.0) * MAX_CHARGE_TIME
				var rate := CHARGE_RATE * (1.0 if target > charge_time else 2.0)
				charge_time = move_toward(charge_time, target, rate * delta)
			elif held:
				charge_time = min(charge_time + delta * CHARGE_RATE, MAX_CHARGE_TIME)
			elif just_released:
				if _cast_by_stick and not _cast_dragged:
					# A tap: out ahead at the usual distance.
					charge_time = CAST_TAP_RATIO * MAX_CHARGE_TIME
				_launch_cast()
		State.BITE:
			if fishing_mode == FishingMode.LURE:
				_lure_strike_input(just_pressed, just_released, delta)
			elif just_pressed:
				_hook_fish(perfect_hook_left() > 0.0)
		State.WAITING:
			# Design doc request: each tap nudges the retrieve forward a bit
			# on top of the steady per-delta rate in _update_fishing(), so
			# quick taps give slow, precise "點收" control.
			if fishing_mode == FishingMode.LURE and just_pressed:
				retrieve_progress = min(retrieve_progress + LURE_CLICK_AMOUNT, 1.0)
			elif fishing_mode == FishingMode.BOBBER and just_pressed and _nibbled:
				# Struck at a nibble (or a fake dunk): the fish is gone.
				_fail_catch("spooked")
		State.REELING:
			pass

	_prev_action_held = held


## Pressed to fish: the cast starts charging - if it can.
func _try_start_charge() -> void:
	if _nearest_water_edge_distance() > CAST_SHORE_RANGE:
		GameState.push_message("離水邊太遠了，走近岸邊再拋竿")
		GameState.report("離水邊太遠，靠近再拋竿", "info")
	elif _can_start_cast():
		_set_state(State.CHARGING)
		charge_time = 0.0
		_cast_dragged = false
		_cast_by_stick = _cast_stick_touched()
	else:
		var out_of := "餌" if fishing_mode == FishingMode.BOBBER else "假餌"
		GameState.push_message("沒有%s了，按 Tab 換釣法" % out_of)
		GameState.report("沒有%s了" % out_of)


## Design doc request: sacrificing is no longer instant-bulk - each fish
## takes a short held progress bar, one at a time.
func _handle_sacrifice(held: bool, delta: float) -> void:
	if held and not GameState.carried_fish.is_empty():
		sacrifice_progress += delta / SACRIFICE_DURATION
		if sacrifice_progress >= 1.0:
			sacrifice_progress = 0.0
			var fish: Dictionary = GameState.sacrifice_one()
			if not fish.is_empty():
				GameState.push_message("獻祭了一條 %s" % fish.get("name", "魚"))
	else:
		sacrifice_progress = 0.0
	sacrifice_progress_updated.emit(sacrifice_progress)


func _pick_up_dropped_fish() -> void:
	if not Inventory.fits_with(self, [Inventory.fish_item(_dropped_fish.as_fish())]):
		GameState.push_message("背包滿了，放不下這條魚")
		return
	var fish: Dictionary = _dropped_fish.pick_up()
	perform("pick", PICK_TIME)
	_dropped_fish = null
	in_dropped_fish_zone = false
	GameState.add_carried_fish(fish)
	if fish.get("rotten", false):
		GameState.push_message("撿回了一份腐敗的%s（獻祭它可能引發異變）" % fish.get("name", "魚獲"))
	else:
		GameState.push_message("撿回了%s（新鮮度打折，價值 %.0f）" % [fish.get("name", "魚"), fish.value])


## The critter a catch would take: the one stood on, or with the net in
## hand the nearest within NET_REACH; null if none.
func reachable_critter() -> Critter:
	# (user request: the critters seen before the lesson on live bait, not caught - Campaign.taught)
	if not Campaign.taught("bait"):
		return null
	if in_critter_zone and _critter != null and is_instance_valid(_critter) and _critter.active:
		return _critter
	if not net_in_hand():
		return null
	var best: Critter = null
	var best_d := NET_REACH
	for c in get_tree().get_nodes_in_group("critters"):
		var critter := c as Critter
		if critter == null or not critter.active or not critter.visible:
			continue
		var d := global_position.distance_to(critter.global_position)
		if d < best_d:
			best = critter
			best_d = d
	return best


## Room in the bag for `count` more of live bait `key`: topping up its
## stacks, or a new cell.
func _room_for_live(key: String, count := 1) -> bool:
	var id := "live_" + key
	var room := 0
	for e in Profile.bag:
		if e.id == id:
			room += Items.stack_of(id) - int(e.count)
	if room >= count:
		return true
	return Inventory.fits_with(self, [{"kind": "live", "size": Items.size_of(id)}])


## Puts `count` of live bait `key` in the bag (round 8, user request: what's
## caught or found on the map is a real live bait); how many went in. Hooked
## at once if it's a float with no live bait on.
func pocket_live_bait(key: String, count := 1) -> int:
	var n := 0
	for i in count:
		if not _room_for_live(key):
			break
		n += Profile.bag_put("live_" + key, 1)
	Profile.note_found("live_" + key, n)
	if n > 0 and live_bait == "" and fishing_mode == FishingMode.BOBBER and state == State.IDLE:
		live_bait = key
	return n


## Catches the critter in reach (reachable_critter()) into the bag as a
## live bait - BLACK_SPIDER_BAIT of a black spider. One that bites or
## stings (Critter.venom(); halved with the net) may poison.
func _catch_critter(critter: Critter = null) -> void:
	if critter == null:
		critter = reachable_critter()
	if critter == null:
		return
	if not net_in_hand():
		grab_left = GRAB_TIME
	var key := critter.bait_key()
	if not _room_for_live(key):
		GameState.push_message("背包滿了，放不下%s" % critter.get_label())
		return
	var label: String = critter.get_label()
	var venom: float = critter.venom() * (NET_VENOM_MULT if net_in_hand() else 1.0)
	var stings: bool = critter.stings()
	var many := BLACK_SPIDER_BAIT if critter.species in ["black_spider", "scorpion"] else 1
	critter.catch()
	if critter == _critter:
		_critter = null
		in_critter_zone = false
	var got := pocket_live_bait(key, many)
	Campaign.stat("grab_bait")
	if critter.species == "black_spider":
		Campaign.stat("black_spider")
	var bait_name: String = Profile.LIVE_BAITS[key].name
	var how := "用網子撈到了" if net_in_hand() else "抓到了"
	if venom > 0.0 and randf() < venom:
		poison_timer = POISON_TIME
		Campaign.stat("poisoned")
		Sfx.play("swipe_hit", -8.0)
		var hurt := "螫了一下" if stings else "咬了一口"
		GameState.push_message("%s%s，卻被牠%s——中毒了，腳步變得好沉重！（%s +%d）" % [how, label, hurt, bait_name, got])
		GameState.report("被%s%s，中毒變慢" % [label, hurt.substr(0, 1)])
	else:
		GameState.push_message("%s%s，放進背包當活餌（%s +%d）" % [how, label, bait_name, got])


## Turning a rock over (was: rummaging a roadside pile) only sometimes
## turns up bait. User request: at once - no progress bar.
func _turn_rock() -> void:
	if _rock == null or not _rock.active:
		return
	# User request: kicked over (not heaved), long enough to see.
	# (facing the stone to kick it)
	var at_rock := _rock.global_position - global_position
	if at_rock.length() > 1.0:
		aim_dir = at_rock.normalized()
	var result: Dictionary = _rock.turn_over(global_position, ROCK_HEAVE_AT)
	perform("lift", ROCK_HEAVE_TIME)
	Campaign.stat("flip_rock")
	if result.get("spider", false):
		var out := Critter.spawn_black_spider(get_parent(), _rock.global_position + Vector2(0, -4), global_position)
		GameState.push_message("石頭底下爬出一隻%s！抓不抓？牠可能會%s" % [out.get_label(), "螫人" if out.stings() else "咬人"])
	var key: String = FOUND_BAIT.get(result.get("flavor", ""), "worm")
	if result.get("found", false) and not _room_for_live(key):
		GameState.push_message("石頭底下有%s，但背包滿了放不下" % Profile.LIVE_BAITS[key].name)
	elif result.get("found", false):
		pocket_live_bait(key)
		GameState.push_message("石頭底下有%s，放進背包當活餌！" % Profile.LIVE_BAITS[key].name)
	else:
		GameState.push_message("石頭底下什麼都沒有")


## Chops `tree` (once a run each): it shakes, and bait may drop out of it,
## or a black spider (Profile.WEAPONS chop: the hatchet finds more).
func _chop_tree(tree: MapTree) -> void:
	if tree == null:
		return
	var result: Dictionary = tree.chop(global_position, int(held_weapon().get("chop", 1)))
	Campaign.stat("chop_tree")
	if result.get("spider", false):
		var out := Critter.spawn_black_spider(get_parent(), tree.global_position + Vector2(randf_range(-10, 10), 6), global_position)
		GameState.push_message("樹上掉下一隻%s！" % out.get_label())
	elif result.get("found", false) and not _room_for_live(FOUND_BAIT.get(result.get("flavor", ""), "cricket")):
		GameState.push_message("樹上掉下了%s，但背包滿了放不下" % Profile.LIVE_BAITS[FOUND_BAIT.get(result.get("flavor", ""), "cricket")].name)
	elif result.get("found", false):
		var key: String = FOUND_BAIT.get(result.get("flavor", ""), "cricket")
		pocket_live_bait(key)
		GameState.push_message("樹上掉下了%s，放進背包當活餌！" % Profile.LIVE_BAITS[key].name)
	else:
		GameState.push_message("砍了幾下，什麼也沒掉下來")


## User request (the pistol): fires at `beast` as it starts a chase - it
## bolts - using a round from the bag. The shot carries: the big ghost
## comes to look (BigGhost.hear). False with no pistol worn or no rounds.
func shoot_at(beast: Node2D) -> bool:
	if not held_weapon().get("gun", false) or Profile.bag_take("ammo", 1) != 1:
		return false
	swing("shoot")
	_swing_landed = true
	Profile.wear_out("glock")
	Sfx.play_at("gunshot", global_position, -2.0, 0.03)
	Campaign.stat("gunshot")
	GameState.report("開槍嚇跑了%s（子彈剩 %d）" % [beast.get_label(), Profile.bag_count("ammo")])
	for ghost in get_tree().get_nodes_in_group("big_ghost"):
		ghost.hear(global_position)
	return true


func _update_fishing(delta: float) -> void:
	if state in [State.WAITING, State.BITE, State.REELING] \
			and _nearest_water_edge_distance() > REEL_IN_SHORE_RANGE:
		_fail_catch("walked_off")
		return
	match state:
		State.WAITING:
			if fishing_mode == FishingMode.BOBBER:
				# Design doc §4.2: bobber waits passively for a bite.
				_update_light_lure(delta)
				wait_timer -= delta * (1.0 + (LIGHT_LURE_MULT - 1.0) * light_lure)
				# User feedback: a bobber cast isn't guaranteed to land a
				# bite - it can come up empty at the end of the wait, or
				# have its bait nibbled off early with no bite at all.
				if cast_outcome == CastOutcome.BAIT_STOLEN and wait_timer <= stolen_timer:
					_fail_catch("bait_nibbled")
				elif wait_timer <= 0.0:
					if cast_outcome == CastOutcome.TIMEOUT:
						_fail_catch("no_bite")
					elif nibbles_left > 0:
						# Test nibbles first - the float twitches (or, on
						# harder fish, dunks right under without the splash)
						# and striking now scares the fish off.
						nibbles_left -= 1
						_nibbled = true
						nibble.emit(randf() < fake_chance)
						GameState.report("有魚在碰餌…先別拉", "info")
						wait_timer = randf_range(NIBBLE_GAP.x, NIBBLE_GAP.y)
					else:
						_start_bite()
			else:
				# Design doc request: lure retrieval speed is player-paced -
				# steady while held, plus click bumps from
				# _handle_action_input() - rather than an automatic timer.
				# User request: cranked faster, it comes in faster (the stick
				# turned as in a fight - _update_crank; held still, slowly;
				# Space reels at the usual pace, Shift+Space faster).
				_update_crank(delta)
				if _is_action_pressed():
					retrieve_progress += LURE_HOLD_RATE * lure_reel_pace() * delta / max(_wait_duration, 0.1)
				# Nibbles on a lure are just a tell (taps on the line).
				if not _lure_nibbles.is_empty() and retrieve_progress >= _lure_nibbles[0]:
					_lure_nibbles.pop_front()
					nibble.emit(false)
				# Design doc request: reeled out of a rare zone's boundary
				# counts as fully retrieved outright - you don't have to
				# drag it all the way back to shore.
				var exited_rare_zone := false
				if cast_water_zone != null and cast_water_zone.is_rare():
					exited_rare_zone = not cast_water_zone.contains(get_line_target_position())
				if cast_outcome != CastOutcome.TIMEOUT and retrieve_progress >= _lure_bite_at:
					# The strike, wherever along the retrieve it comes.
					_start_bite()
				elif retrieve_progress >= 1.0 or exited_rare_zone:
					retrieve_progress = minf(retrieve_progress, 1.0)
					# User feedback: a lure retrieve isn't guaranteed a bite
					# either - sometimes it just comes back empty.
					if cast_outcome == CastOutcome.TIMEOUT:
						_fail_catch("no_bite")
					else:
						_start_bite()
		State.BITE:
			bite_timer -= delta
			if bite_timer <= 0.0:
				# (user request: MISS shown - too slow, or not watching - and, short of the
				# react this fish asks, told so)
				bite_missed.emit()
				if _react_short > 0.0:
					_gate_stat = "react"
					Profile.note_shadow(fish_id, tier_data.label)
					_fail_catch("gate")
				else:
					_fail_catch("missed_bite")
		State.REELING:
			# The fight itself lives in FishFight (see its rules).
			_update_crank(delta)
			var moving := velocity.length() > 1.0
			var reel_mult := MOVE_REEL_PENALTY if moving and fight.run_side == Vector2.ZERO else 1.0
			var line_dir := (cast_target - global_position).normalized()
			fight.strain = (VIGOR_STRAIN if vigor_timer > 0.0 else 1.0) * (1.0 + _gate_soft * 4.0) * fight.stat_strain()
			fight.hold = _is_action_pressed()
			# (the fish too strong: reeling does nothing while it runs the line out;
			# the arms tiring, the reel's pull fades)
			var reel_in := crank
			if _gate_stat == "might":
				reel_in = 0.0
			elif arms_tired() > 0.0:
				reel_in = crank * (1.0 - arms_tired())
			for ev in fight.update(delta, reel_in, _counter_dir(), line_dir, reel_mult):
				_on_fight_event(ev)
			if _gate_stat == "might" and fight.result in ["", "line_out", "line_break"]:
				# (it runs straight out, the line paying off the reel, till it's all gone)
				fight.distance += GATE_RUN * delta
				fight.run_left = maxf(fight.run_left, 0.5)
				fight.tension = clampf(fight.tension, 0.75, 0.95)
				if fight.distance >= fight.line_max or fight.result != "":
					_fail_catch("gate")
					return
			elif _gate_stat == "resil" and fight.result in ["", "line_break"]:
				# (the tension climbs by itself; the first turn of the reel, to the top)
				fight.tension = minf(fight.tension + GATE_RESIL_RISE * delta, 1.0)
				if turning_reel():
					fight.tension = 1.0
				if fight.tension >= 1.0 or fight.result != "":
					fight.tension = 1.0
					tension = 1.0
					_fail_catch("gate")
					return
			progress = fight.progress
			tension = fight.tension
			fish_run_active_time = fight.run_left
			# (the croc: the fish all but spent, once a fight it may just haul
			# it in - 水中霸王)
			if not _croc_rolled and fight.result == "" and fight.stamina() <= Abilities.CROC_AT and Abilities.has("croc"):
				_croc_rolled = true
				if Abilities.roll(Abilities.CROC_CHANCE):
					fight.progress = 1.0
					fight.result = "landed"
					ability_triggered.emit("croc", cast_target, "")
					GameState.report("水中霸王！一口氣把魚拉上岸", "good")
			_follow_line(line_dir, delta)
			# User request: turned round and run off mid-fight, the line
			# snaps (stepping back at a walk, facing the fish, is fine).
			if turned_away():
				_turned_for += delta
				if _turned_for >= TURN_SNAP_TIME and fight.result == "":
					_snap_note = "turned"
					_fail_catch("line_break")
					return
			else:
				_turned_for = maxf(_turned_for - delta, 0.0)
			if _gate_left >= 0.0:
				_gate_left -= delta
				if _gate_left < GATE_TIRE and not _tire_said:
					_tire_said = true
					GameState.push_message("手臂開始發酸，越捲越沒力……")
				if _gate_left <= 0.0 and fight.result == "":
					_gate_left = -1.0
					_fail_catch("gate")
					return
			if _snap_at >= 0.0 and progress >= _snap_at and fight.result == "":
				_snap_at = -1.0
				GameState.push_message("精神恍惚，手一抖——線斷了")
				_fail_catch("line_break")
				return
			match fight.result:
				"landed":
					_succeed_catch()
				"line_break", "line_out":
					if fight.result == "line_out":
						_snap_note = "out"
					elif fight.snap_why != "":
						_snap_note = fight.snap_why
					_fail_catch("line_break")
				"shook_off", "cover":
					if fight.snap_why == "slack":
						_snap_note = "slack"
					_fail_catch(fight.result)
		_:
			pass


## The crank this frame (see CRANK_FULL): the right stick's turning, else
## Space.
func _update_crank(delta: float) -> void:
	var want := 0.0
	var stick: Vector2 = _aim_joystick.output if _aim_joystick.is_pressed else Vector2.ZERO
	if stick.length() >= CRANK_REACH:
		var a := stick.angle()
		if _crank_had and delta > 0.0:
			var turns := absf(angle_difference(_crank_angle, a)) / TAU / delta
			want = clampf(turns / CRANK_FULL, 0.0, 1.0)
		_crank_angle = a
		_crank_had = true
	else:
		_crank_had = false
		if Input.is_key_pressed(KEY_SPACE):
			want = 1.0 if Input.is_key_pressed(KEY_SHIFT) else FishFight.CRANK_NORMAL
			# Struck: Space held is the stick held - it holds the line
			# through the fish's first pull (Shift cranks).
			if fight != null and fight.opening_left > 0.0 and not Input.is_key_pressed(KEY_SHIFT):
				want = 0.0
	crank_input = want
	_turn_left = TURN_HOLD if want >= FishFight.HELD_AT else maxf(_turn_left - delta, 0.0)
	crank = lerpf(crank, want, 1.0 - exp(-CRANK_EASE * delta)) if want < crank else want
	if crank < 0.01:
		crank = 0.0


## How fast the lure's coming in against LURE_HOLD_RATE (the crank's pace).
func lure_reel_pace() -> float:
	return clampf(maxf(crank / FishFight.CRANK_NORMAL, LURE_STILL_PACE), LURE_STILL_PACE, LURE_FAST_PACE)


## The reel turning (a fish on: the crank; else the action held - a lure
## retrieved).
func is_cranking() -> bool:
	if state == State.REELING:
		return crank >= FishFight.HELD_AT
	return _is_action_pressed()


## The hand on the reel turning it this very frame (user report: the
## character went on reeling with the stick let go - the crank's own easing
## down, CRANK_EASE, is the fight's, not the hand's).
func turning_reel() -> bool:
	if state == State.REELING:
		return _turn_left > 0.0
	return _is_action_pressed()


## The fish out where the line says it is (FishFight.distance), along the
## line - turned as it swims across it (FishFight.lateral) - while that's
## still in the water it was hooked in; the bank in the way, it turns back.
func _follow_line(line_dir: Vector2, delta: float) -> void:
	if line_dir == Vector2.ZERO:
		return
	var dir := line_dir
	if fight.lateral != 0.0 and fight.distance > 0.5:
		# (orthogonal() is a quarter turn back: across it, the other way round)
		dir = line_dir.rotated(-fight.lateral * delta / fight.distance)
	var at := global_position + dir * fight.distance * PX_PER_M
	# (a river's other stretches the same water - WaterZone.holds)
	if cast_water_zone == null or cast_water_zone.holds(at):
		cast_target = at
	else:
		fight.turn_back()


## Where a cast at `ratio` of full charge lands. User feedback: overshooting
## the water used to fail the cast - now it drops in at the far edge of the
## last water it flew over (a line that crosses no water still misses).
func landing_point(ratio: float) -> Vector2:
	var dist: float = lerp(MIN_CAST_DIST, max_cast_dist, ratio)
	var target := global_position + aim_dir * dist
	if _find_water_zone(target) != null:
		return _past_cliff(target)
	var step := 6.0
	var d := dist - step
	while d > MIN_CAST_DIST * 0.5:
		var p := global_position + aim_dir * d
		var zone := _find_water_zone(p)
		if zone != null:
			# A little way in from that far bank.
			return _past_cliff(global_position + aim_dir * maxf(d - 6.0, MIN_CAST_DIST * 0.5))
		d -= step
	return target


## The sea cliff (a theme with "cliff"): its rock face stands a little out over the water at its
## foot - a cast from the top comes down past it, CLIFF_CAST_CLEAR px out from the sea's edge at
## least (on along the cast's line), never into the rock.
const CLIFF_CAST_CLEAR := 48.0


func _past_cliff(p: Vector2) -> Vector2:
	if not MapGenerator.THEMES.get(MapGenerator.current_theme, {}).get("cliff", false):
		return p
	var q := p
	for i in 24:
		var zone := _find_water_zone(q)
		if zone == null or not zone.sea or zone.depth(q) >= CLIFF_CAST_CLEAR:
			return q
		q += aim_dir * 4.0
	return q


func _launch_cast() -> void:
	if fishing_mode == FishingMode.BOBBER:
		use_bait_for_cast()
	# User request: the rod wears with each cast (Profile.wear_out).
	Profile.wear_out(str(Profile.equipped.get("rod", "")))

	var ratio: float = charge_time / MAX_CHARGE_TIME
	if cast_jittered or water_ghost_timer > 0.0:
		ratio = clamp(ratio * randf_range(0.3, 1.4), 0.0, 1.0)
		cast_jittered = false
		GameState.push_message("蓄力被干擾了，拋竿距離變得不可靠")
		GameState.report("被干擾，拋竿失準")
	cast_target = landing_point(ratio)

	# Design doc request: a cast that doesn't land in any water zone just
	# comes up empty - fishing only works where there's actually water now.
	cast_water_zone = _find_water_zone(cast_target)
	if cast_water_zone == null:
		GameState.push_message("這個方向沒有水，這竿撲空了")
		GameState.report("這方向沒有水", "info")
		_reset_line(State.IDLE)
		return

	# Design doc request: a cast can call up a water ghost - see
	# _maybe_trigger_water_ghost() for when.
	_maybe_trigger_water_ghost()

	current_tier = FishData.tier_for_ratio(ratio)
	tier_data = FishData.get_tier_data(current_tier)
	wait_timer = randf_range(tier_data.wait_min, tier_data.wait_max)
	# User feedback: worm bait bites faster - trims the wait down.
	if pending_bait_flavor == BAIT_FLAVOR_WORM:
		wait_timer *= 0.7
	wait_timer *= float(lure_def().get("wait", 1.0))
	_wait_duration = wait_timer
	retrieve_progress = 0.0
	light_lure = 0.0
	_lured_this_cast = false
	_lure_ghost_came = false
	_roll_catch_outcome()
	_set_state(State.WAITING)
	cast_started.emit(cast_target, current_tier)


## Design doc §5.2/§5.3: decides now (revealed only at bite time) whether
## this cast lands a rare fish or, hotspot-only, a heart. Hotspots also
## boost rare odds far above open water's "surprise" chance. Design doc
## request: which water zone the cast landed in also scales the catch's
## value on its own, on top of any rare-fish roll.
func _roll_catch_outcome() -> void:
	is_rare_catch = false
	is_heart_catch = false
	is_epic_catch = false
	cast_outcome = CastOutcome.BITE
	caught_in_hotspot = _hotspot.active and cast_target.distance_to(_hotspot.global_position) <= Hotspot.RADIUS
	var in_rare_zone: bool = cast_water_zone != null and cast_water_zone.is_rare()
	var flavor := pending_bait_flavor
	var lure := lure_def()
	pending_bait_flavor = ""

	# User feedback: not every cast should land a fish. Roll this first and
	# skip the rare/heart rolls entirely on a dud, so they're never wasted
	# on a cast that was never going to bite anyway. A hotspot or rare zone
	# is supposed to be a reliably good spot, so it's much less likely here;
	# a fish-run weather window and "蟲子" bait both cut it further.
	var no_bite_chance := NO_BITE_CHANCE
	if caught_in_hotspot or in_rare_zone:
		no_bite_chance *= HOTSPOT_NO_BITE_MULT
	if GameState.weather == GameState.Weather.FISH_RUN:
		no_bite_chance *= FISH_RUN_WEATHER_NO_BITE_MULT
	if flavor == BAIT_FLAVOR_BUG or flavor == BAIT_FLAVOR_SPIDER:
		no_bite_chance *= 0.5
	no_bite_chance *= float(lure.get("no_bite", 1.0))
	if randf() < no_bite_chance:
		if fishing_mode == FishingMode.BOBBER and randf() < 0.5:
			cast_outcome = CastOutcome.BAIT_STOLEN
			stolen_timer = randf_range(_wait_duration * 0.2, _wait_duration * 0.7)
		else:
			cast_outcome = CastOutcome.TIMEOUT
		return

	var rare_chance := FAR_RARE_CHANCE if current_tier == "far" else NORMAL_RARE_CHANCE
	if in_rare_zone:
		rare_chance += RARE_ZONE_RARE_CHANCE_BONUS
	if GameState.weather == GameState.Weather.FISH_RUN:
		rare_chance += FISH_RUN_WEATHER_RARE_BONUS
	if flavor == BAIT_FLAVOR_FROG or flavor == BAIT_FLAVOR_LIVE_FROG:
		rare_chance *= 2.0
	rare_chance *= float(lure.get("rare", 1.0))
	# (free mode's 暗潮之夜: the rare ones the likelier - Campaign.FREE_EVENTS)
	rare_chance *= FishData.rare_mult
	# (the deer, the forest's friend - 森林友好)
	var deer_more := Abilities.DEER_RARE if Abilities.has("deer") else 0.0
	# (the lucky star carried - 幸運星)
	deer_more += FishLife.luck_bonus(Stats.carried())
	# (幸運: each point more rare fish, and rare ones upgraded the likelier)
	var luck := float(Stats.total(Stats.LUCK))
	deer_more += luck * Stats.LUCK_RARE
	rare_chance += deer_more

	if caught_in_hotspot:
		var heart_chance := HOTSPOT_HEART_CHANCE_NIGHT if GameState.is_night else HOTSPOT_HEART_CHANCE_DAY
		heart_chance *= float(Campaign.rules.heart)
		if randf() < heart_chance:
			is_heart_catch = true
		elif randf() < HOTSPOT_RARE_CHANCE + deer_more:
			is_rare_catch = true
	elif randf() < rare_chance:
		is_rare_catch = true

	# User feedback: rarity goes a step further - a rare catch has a small
	# chance to be upgraded again into a legendary "epic" fish.
	var epic_chance := EPIC_CHANCE_OF_RARE
	if flavor in BIG_BAIT_FLAVORS:
		epic_chance *= 2.0
	epic_chance *= float(lure.get("epic", 1.0))
	epic_chance *= 1.0 + luck * Stats.LUCK_EPIC
	if is_rare_catch and randf() < epic_chance:
		is_epic_catch = true

	# User feedback: named species (FishData.FISH) replace the old
	# generic "稀有" + label - which zone type and rarity tier decide the
	# pool this cast draws from.
	tier_data = tier_data.duplicate()
	fish_id = ""
	if is_heart_catch:
		# Not a real species - keep the fight gentle and give it its own
		# color rather than reusing whatever the last real fish rolled.
		fish_trait = "calm"
		current_fish_color = Color(1, 0.4, 0.5)
		difficulty_key = "novice"
		fish_habit = ""
	else:
		var zone_key := "rare" if in_rare_zone else "common"
		var rarity_key := "epic" if is_epic_catch else ("rare" if is_rare_catch else "common")
		var species: Dictionary = FishData.pick_species(current_tier, zone_key, rarity_key, lure.get("prefer", ""))
		tier_data.label = species.name
		fish_id = species.id
		tier_data.value = tier_data.value * float(species.value_mult)
		fish_trait = species.trait
		current_fish_color = species.color
		difficulty_key = FishData.difficulty_for(rarity_key, fish_trait)
		fish_habit = species.habit

	# How long you get to strike: the difficulty's window, a little longer
	# close in and shorter far out (the cast tier's own window, 0.7 = mid).
	var diff: Dictionary = FishData.DIFFICULTY[difficulty_key]
	# A better rod (Profile.ROD_TIERS) gives a little longer.
	tier_data.bite_window = clampf(diff.window * tier_data.bite_window / 0.7 * float(Profile.rod().window) * react_window(), 0.3, 1.5)
	nibbles_left = maxi(randi_range(diff.nibbles.x, diff.nibbles.y) - int(lure.get("nibbles", 0)), 0)
	fake_chance = diff.fake * float(lure.get("fake", 1.0))
	if flavor == BAIT_FLAVOR_SPIDER:
		fake_chance *= 0.5
	# Low spirit (Profile.spirit_penalty): less time to strike, and the
	# float fools you more.
	var worn := Profile.spirit_penalty()
	tier_data.bite_window *= Profile.SPIRIT_WINDOW[worn]
	nibbles_left += Profile.SPIRIT_NIBBLES[worn]
	fake_chance = minf(fake_chance + Profile.SPIRIT_FAKE[worn], 0.9)
	_nibbled = false
	_lure_bite_at = randf_range(LURE_BITE_RANGE.x, LURE_BITE_RANGE.y)
	_lure_nibbles.clear()
	for _i in nibbles_left:
		# The tells come before the strike.
		_lure_nibbles.append(randf_range(0.05, maxf(_lure_bite_at - 0.04, 0.06)))
	_lure_nibbles.sort()

	var zone_mult: float = RARE_ZONE_VALUE_MULT if in_rare_zone else COMMON_ZONE_VALUE_MULT
	tier_data.value = tier_data.value * zone_mult


## Design doc request: the fight should start from wherever the lure had
## actually been retrieved to when it got bit, not snap back to the
## original far-off cast point - freeze cast_target there before the
## state change (get_line_target_position() still reads the old state).
func _start_bite() -> void:
	if fishing_mode == FishingMode.LURE:
		cast_target = get_line_target_position()
	bite_timer = tier_data.bite_window
	if fishing_mode == FishingMode.LURE:
		# (which way to strike: across the line, a little back to the bank)
		var line := (cast_target - global_position).normalized()
		if line == Vector2.ZERO:
			line = aim_dir
		var side := 1.0 if randf() < 0.5 else -1.0
		strike_dir = (line.orthogonal() * side - line * randf_range(0.0, 0.8)).normalized()
		bite_timer *= LURE_STRIKE_TIME
		_strike_press = false
		_strike_from = _aim_joystick.output if _aim_joystick.is_pressed else Vector2.ZERO
		_strike_last = _strike_from
		_strike_moved = false
		_strike_still = 0.0
		# (keys already down don't count as pressed for the strike)
		for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
			_key_just_pressed(k)
	# (short of the react this fish asks: less time to strike)
	_react_gate()
	_set_state(State.BITE)
	bite_started.emit()
	GameState.report("咬鉤了！快揚竿", "good")
	if is_heart_catch:
		GameState.push_message("水花特別亮、震動特別強...是心臟！")
	# (User request: what's on isn't said - it's read from the line once
	# struck, FishFight.open().)


## A lure's bite: on a touch screen, the stick taken on to a way and held
## there (or let go of after it moved); on a keyboard, Space or a way key
## (W/A/S/D) pressed - the way the keys point.
func _lure_strike_input(just_pressed: bool, just_released: bool, delta: float) -> void:
	# (the move area: slid the whole way along the arrow's - a way slid that far strikes)
	if FightPanel.pad_active:
		var q := FightPanel.pad_world()
		if q.length() >= FishFight.SWIPE_FULL:
			_strike_lure(q.normalized())
			return
	if touch_aim != Vector2.ZERO and not FightPanel.pad_active:
		_strike_lure(touch_aim.normalized())
		return
	if _aim_joystick.is_pressed and not FightPanel.pad_active:
		var p: Vector2 = _aim_joystick.output
		if p.distance_to(_strike_from) > LURE_MOVED:
			_strike_moved = true
		var turning := 0.0
		if p.length() > 0.3 and _strike_last.length() > 0.3 and delta > 0.0:
			turning = absf(angle_difference(_strike_last.angle(), p.angle())) / delta
		if _strike_moved and p.length() > LURE_FLICK and turning < LURE_STILL:
			_strike_still += delta
		else:
			_strike_still = 0.0
		_strike_last = p
		if _strike_still >= LURE_DWELL:
			_strike_lure(p.normalized())
		return
	if just_released and not FightPanel.pad_active and _cast_stick_touched() == false and _strike_last.length() > 0.3:
		# (let go of the stick: the way it last pointed, if it had moved)
		_strike_lure(_strike_last.normalized() if _strike_moved else Vector2.ZERO)
		return
	var keys := _way_keys()
	var key_pressed := false
	for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		if _key_just_pressed(k):
			key_pressed = true
	if just_pressed or (key_pressed and keys != Vector2.ZERO):
		_strike_lure(keys)


## The way the keyboard's way keys point (ZERO: none held).
func _way_keys() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	return v.normalized()


## The strike's chance by how far off strike_dir it went (deg; -1: no way
## given at all).
static func lure_strike_chance(off: float) -> float:
	var deg := INF if off < 0.0 else off
	for tier in LURE_STRIKE_TIERS:
		if deg < float(tier[0]):
			return float(tier[1])
	return float(LURE_STRIKE_TIERS[-1][1])


func _strike_lure(dir: Vector2) -> void:
	_strike_press = false
	strike_off = rad_to_deg(absf(dir.angle_to(strike_dir))) if dir != Vector2.ZERO else -1.0
	var true_strike := strike_off >= 0.0 and strike_off < float(LURE_STRIKE_TIERS[0][0])
	if not true_strike and randf() >= lure_strike_chance(strike_off):
		_fail_catch("bad_strike")
		return
	_hook_fish()
	if true_strike:
		fight.wear(LURE_TRUE_WORN)
		GameState.push_message("刺得正！魚一開始就少了一成體力")


## How long the perfect strike lasts on this bite.
func perfect_hook_window() -> float:
	var window: float = tier_data.get("bite_window", 1.0)
	return minf(clampf(window * PERFECT_HOOK_SHARE, PERFECT_HOOK_TIME.x, PERFECT_HOOK_TIME.y) * react_window(), window * 0.7)


## 反應: the time to strike (and the perfect strike's) x (1 + react/150).
func react_window() -> float:
	return 1.0 + float(Stats.total("react")) / 150.0


## Time left for a perfect strike (0 once it's passed, or not biting).
func perfect_hook_left() -> float:
	if state != State.BITE:
		return 0.0
	var window: float = tier_data.get("bite_window", 1.0)
	return maxf(perfect_hook_window() - (window - bite_timer), 0.0)


## Is a charged light on the float? (bobber fishing, waiting for a bite)
func _update_light_lure(delta: float) -> void:
	var lantern: Lantern = get_node("Lantern")
	var on_float := lantern.lit and lantern.illuminates(cast_target)
	light_lure = lantern.boost if on_float else 0.0
	if light_lure <= 0.0:
		return
	if not _lured_this_cast:
		_lured_this_cast = true
		GameState.push_message("燈光照在浮標上，魚被吸引過來了…水裡好像也有東西在看")
	if not _lure_ghost_came and water_ghost_timer <= 0.0 \
			and _nearest_water_edge_distance() <= WATER_GHOST_RANGE \
			and randf() < LIGHT_LURE_GHOST_CHANCE * light_lure * delta:
		_lure_ghost_came = true
		_apply_water_ghost_attack("水面的燈光把水鬼引來了！")


## Running away from the fish on the line (faster than a walk, more than
## TURN_AWAY degrees off the line): the body turns round - for this long,
## and the line snaps.
const TURN_AWAY := 120.0
const KEY_FIGHT_WALK := 0.5
const TURN_SNAP_TIME := 0.35
var _turned_for := 0.0


func turned_away() -> bool:
	if state != State.REELING or velocity.length() <= PlayerVisual.WALK_MAX + PlayerVisual.WALK_SLACK:
		return false
	var line := cast_target - global_position
	return line.length() > 1.0 and absf(rad_to_deg(velocity.angle_to(line))) > TURN_AWAY


## Worn right out (spirit under 30), now and then the hand slips mid-fight
## and the line snaps: where in the fight (progress), or -1.
const SPENT_SNAP_CHANCE := 0.15
var _snap_at := -1.0


## User request (the gate): the fish's measure rolled at the strike (kept for
## the catch), and, short of the stats it asks, which stat fails it and when
## in the fight (seconds in; -1: none).
var _plan := {}
var _gate_stat := ""
var _gate_gap := 0.0
## Short of the gate but within the challenge range: how far (the fight's harder).
var _gate_soft := 0.0
var _gate_left := -1.0
## User request (a fish too strong was only words - it's played out now), short
## of the stat a fish asks:
##   react   the strike's window shrinks by how far short (REACT_WINDOW, from the
##           challenge range's edge to past it; no less than REACT_WINDOW_MIN) -
##           struck in time, it's on; too slow, MISS (as any bite let go by -
##           FightPanel.miss) and it's gone
##   might   hooked, it runs straight out: the line pays out GATE_RUN m/s, the
##           reel turning back (RunView3D), reeling doing nothing - till the line's
##           all out and snaps
##   resil   the tension climbs by itself (GATE_RESIL_RISE /s) and the first turn
##           of the reel sends it to the top - the line snaps
##   endure  a fight like any other at first; from GATE_TIRE_AT s the arms tire:
##           the reel's pull fades to nothing over GATE_TIRE s, the body shaking
##           (arms_tired, BodyLayer) - then the hand gives and it's off
const REACT_WINDOW := Vector2(0.55, 0.2)
const REACT_WINDOW_MIN := 0.2
const GATE_RUN := 7.0
const GATE_RESIL_RISE := 0.4
const GATE_TIRE_AT := 5.0
const GATE_TIRE := 5.0
## Short of the react a biting fish asks (0 none .. 1 far), and by what share.
var _react_short := 0.0
var _react_gap := 0.0
var _tire_said := false
signal bite_missed


## What the fish on the line asks of the stats ({stat: number}) - measured once
## (at the bite, kept for the catch).
func _gate_need() -> Dictionary:
	if _plan.is_empty():
		_plan = FishData.measure(fish_id, Inventory.size_for_catch(current_tier, is_epic_catch))
	var rarity := UiKit.fish_rarity({"id": fish_id, "rarity": "epic" if is_epic_catch else ("rare" if is_rare_catch else "common")})
	return FishData.gate_for(fish_id, rarity, float(_plan.length))


## At the bite: short of the react it asks, the window to strike in shrinks.
func _react_gate() -> void:
	_react_short = 0.0
	_react_gap = 0.0
	if fish_id == "" or is_heart_catch:
		return
	var need := _gate_need()
	if not need.has("react"):
		return
	var gap := float(int(need.react) - Stats.total("react")) / float(need.react)
	if gap <= Stats.CHALLENGE:
		return
	_react_gap = gap
	_react_short = clampf((gap - Stats.CHALLENGE) / 0.5, 0.0, 1.0)
	bite_timer = maxf(bite_timer * lerpf(REACT_WINDOW.x, REACT_WINDOW.y, _react_short), REACT_WINDOW_MIN)


## The fish too strong (力量) running the line out, the reel turning back.
func line_running_out() -> bool:
	return state == State.REELING and _gate_stat == "might"


## How tired the arms are (耐力 short: 0 .. 1 given out).
func arms_tired() -> float:
	if state != State.REELING or _gate_stat != "endure" or _gate_left < 0.0:
		return 0.0
	return clampf(1.0 - _gate_left / GATE_TIRE, 0.0, 1.0)


## Sets the fight's failing for the stats carried (react was the strike's: met
## by striking in time); false always - the failing's played out in the fight.
func _gate_check() -> bool:
	_gate_stat = ""
	_gate_left = -1.0
	_gate_soft = 0.0
	_tire_said = false
	if fish_id == "" or is_heart_catch:
		return false
	var need := _gate_need()
	need.erase("react")
	var short := Stats.shortfall(need)
	if short.is_empty():
		_gate_soft = Stats.soft_gap(need)
		return false
	_gate_stat = short.stat
	_gate_gap = float(short.gap)
	# (a kind never landed: seen, a shadow in the fish log)
	Profile.note_shadow(fish_id, tier_data.label)
	if _gate_stat == "endure":
		_gate_left = GATE_TIRE_AT + GATE_TIRE
	return false


func _hook_fish(perfect := false) -> void:
	if _gate_check():
		return
	fight = FishFight.new(difficulty_key, fish_habit, tier_data, reel_power_mult, Profile.rod())
	# (user request: the fish's ways asked of the angler - the arrow, the flick - only from the story's
	# lesson for them on)
	fight.prompts = Campaign.taught("fight")
	# (the damage numbers' scale: its health, by rarity and size)
	fight.max_hp = FishFight.hp_for(UiKit.fish_rarity({"id": fish_id, "rarity": "epic" if is_epic_catch else ("rare" if is_rare_catch else "common")}),
		Inventory.size_for_catch(current_tier, is_epic_catch))
	# (the stats carried count in the fight: see FishFight)
	fight.stat_might = float(Stats.total("might"))
	fight.stat_react = float(Stats.total("react"))
	fight.stat_resil = float(Stats.total("resil"))
	fight.stat_endure = float(Stats.total("endure"))
	_snap_at = randf_range(0.3, 0.8) if Profile.spirit_penalty() >= 3 and randf() < SPENT_SNAP_CHANCE else -1.0
	_turned_for = 0.0
	fight.open(fish_heft())
	if perfect:
		fight.perfect_hook()
	# The line out to the fish, all there is on the reel, and how hard this
	# one pulls it away.
	fight.line_max = LINE_BASE + LINE_PER_TIER * Profile.rod_tier
	# (user request: the line out starts as long as the cast - all the way
	# out to the longest cast the best rod_distance makes)
	fight.distance = clampf(global_position.distance_to(cast_target) / PX_PER_M, FishFight.MIN_DISTANCE, fight.line_max * 0.72)
	fight.swim_out = swim_out_rate()
	# (the water's shelving, the line's give and its snags count; and the fish's moves
	# are planned by its kind: how many, how soon)
	fight.field = true
	fight.plan(Inventory.size_for_catch(current_tier, is_epic_catch), fish_trait)
	crank = 0.0
	_crank_had = false
	_snap_note = ""
	progress = fight.progress
	tension = fight.tension
	fish_run_active_time = 0.0
	var hold := "按住右搖桿" if DisplayServer.is_touchscreen_available() else "按住空白鍵"
	if _gate_soft > 0.0:
		GameState.push_message("這條魚有點超出你的能耐……勉強撐住，張力會升得更快")
	if perfect:
		GameState.push_message("完美揚竿！魚掉了一截體力——先%s頂住，看張力再收線" % hold)
	else:
		GameState.push_message("上鉤了！先%s頂住，看張力再收線" % hold)
	_croc_rolled = false
	# (the bear's strike: now and then it tears a share of the fish's
	# strength away at once - 展現力量)
	if Abilities.has("bear") and Abilities.roll(Abilities.BEAR_CHANCE):
		fight.wear(Abilities.BEAR_WEAR)
		progress = fight.progress
		ability_triggered.emit("bear", cast_target, "")
		GameState.report("展現力量！這一刺讓魚多掉了 15% 體力", "good")
	_set_state(State.REELING)
	hook_success.emit()


## User request: how hard the fish on the line is to land, for the strike's
## opening (FishFight.open: 0 easy .. 1 the hardest) - its difficulty, its
## size, its rarity and its temper.
const HEFT_DIFFICULTY := {"novice": 0.0, "normal": 0.25, "advanced": 0.5, "master": 0.75}
const HEFT_SIZE := {"small": 0.0, "medium": 0.05, "large": 0.1, "huge": 0.15}
const HEFT_TRAIT := {"calm": -0.05, "normal": 0.0, "wild": 0.08}
const HEFT_RARE := 0.07
const HEFT_EPIC := 0.15


func fish_heft() -> float:
	var h: float = HEFT_DIFFICULTY.get(difficulty_key, 0.0) + _gate_soft * 1.5
	h += float(HEFT_SIZE.get(Inventory.size_for_catch(current_tier, is_epic_catch), 0.0))
	h += float(HEFT_TRAIT.get(fish_trait, 0.0))
	if is_epic_catch:
		h += HEFT_EPIC
	elif is_rare_catch:
		h += HEFT_RARE
	return clampf(h, 0.0, 1.0)


## How fast the fish on the line swims off with it (m/s, FishFight.swim_out):
## by how hard its kind fights, rarer, wilder and (off the far water)
## bigger ones faster.
func swim_out_rate() -> float:
	var pull: float = FishData.DIFFICULTY[difficulty_key].pull
	var rate := SWIM_OUT * pull * pull
	if is_epic_catch:
		rate *= SWIM_OUT_EPIC
	elif is_rare_catch:
		rate *= SWIM_OUT_RARE
	rate *= float(SWIM_OUT_TRAIT.get(fish_trait, 1.0))
	if current_tier == "far":
		rate *= SWIM_OUT_FAR
	return rate


## Which way the rod is being pulled, for answering a sideways run: the
## right stick, else the way you walk.
func _counter_dir() -> Vector2:
	# (the move area is the left hand's: drag in it - the right stick keeps the reel)
	if FightPanel.pad_active:
		if FightPanel.pad_vec != Vector2.ZERO:
			return FightPanel.pad_world()
		if velocity.length() > 1.0:
			return velocity.normalized()
		return Vector2.ZERO
	if touch_aim != Vector2.ZERO:
		return touch_aim
	if _aim_joystick.is_pressed:
		return _aim_joystick.output.normalized()
	if velocity.length() > 1.0:
		return velocity.normalized()
	return Vector2.ZERO


func _on_fight_event(kind: String) -> void:
	match kind:
		"run":
			GameState.push_message("魚往外衝！先停手放線，別讓線被拉光")
			GameState.report("魚往外衝，放線！", "info")
		"side_run":
			GameState.push_message("魚往%s邊衝！快把右搖桿往%s一甩" % [FishFight.describe(fight.run_side), FishFight.describe(-fight.run_side)])
		"swipe_hit":
			GameState.push_message("反甩成功！魚掉了一截體力")
		"swipe_miss":
			GameState.push_message("沒來得及反甩，往%s拉竿頂住！" % FishFight.describe(-fight.run_side))
		"jump":
			GameState.push_message("魚跳出水面！快停手！")
			GameState.report("魚跳起來了，停手！", "info")
		"dive":
			GameState.push_message("魚往岸邊石縫鑽！快轉右搖桿收線把牠拉回來！")
		"snag_in":
			GameState.push_message("魚鑽進水草堆了！線在被割，快轉右搖桿把牠拉出來！")
		"snag_out":
			GameState.push_message("把魚從水草堆拉出來了")
		"dive_saved":
			GameState.push_message("把魚從石縫邊拉回來了！現在敢收線，就狠狠扣牠的血（張力會很高）")
		"dive_miss":
			GameState.push_message("魚鑽進石縫，線被扯得死緊！")
		"snag_fray":
			GameState.push_message("線被水草割到了！再往反方向用力拉，把魚拉出來")
		"answered":
			pass
		"enrage":
			GameState.push_message("魚暴走了！先放線撐住！")
		"rally":
			GameState.push_message("魚突然又有了力氣，猛地掙扎起來！")
		"spent":
			GameState.push_message("魚沒力了！繼續轉右搖桿，把牠拉上岸")
			GameState.report("魚沒力了，收線拉上岸！", "info")
		"recover":
			GameState.push_message("停太久，魚緩過氣來了！")
	fight_event.emit(kind)


func _succeed_catch() -> void:
	if caught_in_hotspot:
		_hotspot.consume()
	if is_rare_catch and not is_heart_catch and Abilities.has("deer"):
		ability_triggered.emit("deer", global_position, "")
		GameState.report("森林友好：森林把稀有的魚送到了你身邊", "good")

	if is_heart_catch:
		if GameState.has_heart or Inventory.fits_with(self, [{"kind": "heart", "size": Vector2i(1, 1)}]):
			GameState.grant_heart()
			catch_success.emit({"name": "心臟", "value": 0, "tier": current_tier})
			Profile.record_catch("心臟", 0.0)
		else:
			GameState.push_message("背包滿了，放不下心臟，眼睜睜看它沉回水裡...")
	else:
		var fish := {"name": tier_data.label, "id": fish_id, "value": tier_data.value, "tier": current_tier,
			"size": Inventory.size_for_catch(current_tier, is_epic_catch)}
		fish.merge(_plan if not _plan.is_empty() else FishData.measure(fish_id, fish.size))
		fish.value = FishData.value_for_length(fish_id, float(fish.value), fish.length)
		fish["tank_trait"] = FishData.roll_tank_trait(fish_id)
		fish["rarity"] = "epic" if is_epic_catch else ("rare" if is_rare_catch else "common")
		# (user request - free mode's storms: of tonight's kind, now and then a golden one)
		if fish_id != "" and fish_id == FishData.storm_fish and randf() < FishData.GOLDEN_CHANCE:
			fish["golden"] = true
			fish.value = float(fish.value) * FishData.GOLDEN_VALUE
			GameState.report("釣到金色的%s！" % fish.name, "good")
		# User request: its vitality and freshness, and what traits bend
		# them (FishLife).
		FishLife.roll(fish)
		# (caught in this run: it counts at the altar - GameState.run_id)
		fish["run_id"] = GameState.run_id
		# User request: the catch card calls out a first catch of a kind
		# (NEW), a trait not seen on it before, and a record size (BIGGER).
		var seen: Dictionary = Profile.fish_log.get(fish.name, {})
		fish["is_new"] = seen.is_empty()
		fish["new_trait"] = not seen.is_empty() and not fish.tank_trait in seen.get("traits", [])
		fish["bigger"] = not seen.is_empty() and fish.length > float(seen.get("longest", 0.0))
		catch_success.emit(fish)
		Profile.record_catch(fish.name, fish.value, fish.length, fish.tank_trait, UiKit.fish_rarity(fish) == "legend")
		if Inventory.fits_with(self, [Inventory.fish_item(fish)]):
			GameState.add_carried_fish(fish)
			GameState.push_message("釣到了 %s（%s型）！" % [tier_data.label, Inventory.SIZE_NAMES[fish.size]])
		else:
			# User request: a full backpack takes nothing more - it's left
			# at your feet.
			_put_fish_down(fish, global_position)
			GameState.push_message("釣到了 %s，但背包滿了，只好放在地上" % tier_data.label)

	_reset_line(State.IDLE)


## What a lost cast or fish says under the character card (user request),
## in a few words.
const FAIL_REPORTS := {
	"bait_nibbled": "餌被小魚偷吃了", "no_bite": "等了很久，沒魚咬餌", "missed_bite": "沒及時揚竿，魚跑了", "bad_strike": "揚竿方向不對，魚跑了",
	"spooked": "太早揚竿，魚嚇跑了", "line_break": "線斷了，魚跑了", "shook_off": "魚甩掉了鉤",
	"cover": "魚鑽進石縫，線磨斷了", "walked_off": "離岸太遠，魚脫鉤了", "line_cut": "小鬼剪斷了釣線",
	"lure_knocked": "小鬼弄掉了假餌", "bait_stolen": "小鬼偷走了餌", "gate": "這條魚太強了",
}


## User request: what a fish too much for the stats says - by which stat fell
## short (not the number) and how far: a few words, so the player knows what
## to look for (the affixes and gear say the same words).
const GATE_LINES := {
	"react": ["MISS！這條魚盜餌太快，差一點就來得及了", "MISS！這條魚盜餌也太快，根本來不及反應，餌就沒了"],
	"might": ["魚一路往外衝，線被拉光了——差一點就拉住了", "魚一咬就往外狂衝，根本拉不住，線全被拉光了"],
	"resil": ["一收線張力就爆表，線斷了——魚線差一點就撐住", "一收線張力瞬間爆表，線一下就被扯斷了"],
	"endure": ["手快撐不住了，魚趁機掙脫了", "手臂酸得抬不起來，魚輕易就掙脫了"],
}


func _gate_text() -> String:
	var lines: Array = GATE_LINES.get(_gate_stat, ["這條魚太強了"])
	var gap := _react_gap if _gate_stat == "react" else _gate_gap
	return str(lines[0] if gap < 0.3 else lines[1])


func _fail_catch(reason: String) -> void:
	catch_failed.emit(reason)
	# User request: the sigh for a fish lost after a fight (off the hook,
	# into cover, walked off with) - not a snapped line or bait gone.
	if state == State.REELING and not reason in ["line_break", "line_cut", "lure_knocked"]:
		perform("sad", 1.8, "escaped")
	var msg := "魚跑掉了"
	# A snapped or frayed line takes the lure with it.
	var lure_gone: bool = reason in ["line_break", "cover"] and fishing_mode == FishingMode.LURE
	if lure_gone:
		_lose_lure()
	if reason == "line_break":
		match _snap_note:
			"out":
				msg = "線被魚拉光了，斷了（魚越跑越遠時要轉右搖桿收線）"
			"far":
				msg = "魚跑得太遠，線撐不住斷了（線長變紅時要快收線）"
			"leap":
				msg = "魚在遠處跳出水面，線一下就斷了"
			"rush":
				msg = "刺魚後馬上收線，正好撞上魚猛拉，線斷了（先按住頂住，看張力再收）"
			"snag":
				msg = "魚鑽在水草堆裡，線被割斷了（魚往水草區游時，要趕快把牠拉出來）"
			"turned":
				msg = "博魚時轉身跑開，線一下就被扯斷了（要退後就慢慢走，面向魚）"
			"tension":
				msg = "張力拉滿，線斷了（張力變紅時先放線卸力，別硬收）"
			_:
				msg = "線斷了，魚跑了"
		_snap_note = ""
	elif reason == "gate":
		msg = _gate_text()
	elif reason == "missed_bite":
		msg = "MISS！沒來得及揚竿，魚跑走了"
	elif reason == "line_cut":
		msg = "線被鬼剪斷了！"
	elif reason == "lure_knocked":
		msg = "假餌被鬼弄掉了！"
	elif reason == "bait_stolen":
		msg = "餌被鬼偷走了！"
	elif reason == "bait_nibbled":
		msg = "餌被小魚偷吃掉了，什麼都沒釣到"
	elif reason == "no_bite":
		msg = "等了老半天，這裡沒魚咬餌"
	elif reason == "bad_strike":
		msg = "揚竿方向不對，魚吐鉤跑了（照著箭頭的方向甩右搖桿）"
	elif reason == "spooked":
		msg = "太早揚竿，把魚嚇跑了（等浮標整個沉下去、水花濺起再拉）"
	elif reason == "shook_off" and _snap_note == "slack":
		msg = "刺魚後放了手，線一鬆魚就脫鉤了（刺魚後要按住頂住）"
		_snap_note = ""
	elif reason == "shook_off":
		msg = "魚在空中甩掉了魚鉤（跳起來時要放手）"
	elif reason == "cover":
		msg = "魚鑽進石縫，線被磨斷了"
	elif reason == "walked_off":
		msg = "拉著魚走離岸邊太遠，魚脫鉤跑了" if state == State.REELING else "離岸邊太遠，自動收竿了"
	if lure_gone:
		msg += "，假餌也沒了"
	GameState.push_message(msg)
	if FAIL_REPORTS.has(reason):
		var short: String = FAIL_REPORTS[reason]
		if reason == "walked_off" and state != State.REELING:
			short = "離岸太遠，收竿了"
		GameState.report(short + ("，假餌沒了" if lure_gone else ""))
	_reset_line(State.IDLE)


func _cancel_cast(reason: String) -> void:
	catch_failed.emit(reason)
	_reset_line(State.IDLE)


func _reset_line(next_state: State) -> void:
	_gate_left = -1.0
	_plan = {}
	line_cleared.emit()
	_set_state(next_state)


func _set_state(new_state: State) -> void:
	state = new_state
	if new_state != State.WAITING:
		light_lure = 0.0
	state_changed.emit(State.keys()[state])
