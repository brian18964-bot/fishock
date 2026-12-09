class_name Willow
extends Node2D

## User request: Willow, a harmless NPC by the altar (first the user's little
## horned creature with its staff - tools/render_characters.py, 8 facings;
## user request, 12/9, "老龜取代柳": the old turtle with its crook now, in 3D -
## RunView3D's CREATURE_MODEL; it's still called Willow in the code).
## It potters about near the altar at random, stopping now and then; when
## the player comes close while it's standing still it turns to watch
## them.
##
## User request: it follows the offering. A third of the way to the quota,
## it goes and stands right in front of the altar, facing it; once the
## quota's met it turns round, and the player can talk to it - it tells
## them what offerings turned up this run (Player.interaction(): 對話).

const SPRITE_SCALE := 0.5
## (0, -center_y) * 27.108 for the render's camera.
const OFFSET := Vector2(0.0, -14.36)
const DIRS := 8
const SECTOR_TO_DIR := [6, 7, 0, 1, 2, 3, 4, 5]
const WATCH_RANGE := 170.0
## Its stroll: this far out from the altar's middle, at this pace.
const RING := Vector2(52.0, 100.0)
const SPEED := 20.0
const PAUSE := Vector2(1.5, 4.5)
## (s: a stroll given up after this long)
const STROLL_MAX := 6.0
## Where it stands to tend the altar: just in front of it.
const FRONT := Vector2(0.0, 50.0)
const TEND_FROM := 1.0 / 3.0
const DIR_UP := 4
const DIR_DOWN := 0

var _time := randf() * 5.0
## Its own dice for its strolls (seeded off its breathing's start, no draw of its own): the game's
## shared random numbers left as they were, so what else is rolled in a night rolls as before.
var _rng := _dice(_time)
var _target := Vector2.ZERO
var _pause := 1.0
var _walking := false
var _dir := 0
var _rite := 0.0  # 0..1, easing into and out of the rite
var _stroll_time := 0.0

@onready var visual: Sprite2D = $Visual


static func _dice(from: float) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int(from * 1000003.0)
	return r


func _ready() -> void:
	add_to_group("willow")
	var tex := CanvasTexture.new()
	visual.texture = tex
	visual.hframes = DIRS
	Art.place(visual, OFFSET, SPRITE_SCALE)


## "free" (strolling), "tend" (before the altar, facing it) or "done" (the
## quota's met: turned round, and there to talk to).
func stage() -> String:
	if GameState.day_phase == GameState.DayPhase.ESCAPE:
		return "done"
	if GameState.quota_target > 0.0 and GameState.quota_progress / GameState.quota_target >= TEND_FROM:
		return "tend"
	return "free"


func can_talk() -> bool:
	return stage() == "done" and not _walking


func _process(delta: float) -> void:
	_time += delta
	var altar := get_tree().current_scene.get_node_or_null("Altar") as Node2D
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var mode := stage()
	if mode != "free" and altar != null:
		# To its place before the altar.
		var spot := altar.global_position + FRONT
		if global_position.distance_to(spot) > 1.5:
			_walking = true
			_step_to(spot, delta)
		else:
			_walking = false
			if mode == "tend":
				_dir = DIR_UP
			else:
				_dir = DIR_DOWN
				_watch(player)
	elif altar != null:
		# User request (12/9, "老龜取代柳"): the old turtle has legs that walk (the game's
		# skeleton and clips - RunView3D), so it potters about near the altar again as first
		# asked, stopping now and then and watching the traveller when they're near (the
		# willow before it had no rig and kept its place, a figure gliding about being a
		# statue sliding). A stroll that gets nowhere (round a rock) is given up after STROLL_MAX s.
		if _walking:
			_stroll_time += delta
			var was := global_position
			_step_to(_target, delta)
			if global_position.distance_to(_target) < 2.0 or _stroll_time > STROLL_MAX or global_position.distance_to(was) < 0.01:
				_walking = false
				_pause = _rng.randf_range(PAUSE.x, PAUSE.y)
		else:
			_pause -= delta
			_watch(player)
			if _pause <= 0.0:
				var a := _rng.randf_range(0.15, PI - 0.15)
				_target = altar.global_position + Vector2(cos(a), sin(a)) * _rng.randf_range(RING.x, RING.y)
				_stroll_time = 0.0
				_walking = true
	visual.frame = _dir
	# A little hop in its step; breathing when it stands.
	var hop := absf(sin(_time * 9.0)) * 1.5 if _walking else 0.0
	visual.position.y = -hop
	var s := 1.0 + sin(_time * 2.1) * 0.02
	# User request: tending the altar it performs a rite - swaying side to
	# side as if chanting, with a bow every few beats.
	var rite := 0.0
	if mode == "tend" and not _walking:
		_rite = minf(_rite + delta * 1.5, 1.0)
	else:
		_rite = maxf(_rite - delta * 3.0, 0.0)
	if _rite > 0.0:
		rite = sin(_time * 2.6) * 0.09 + sin(_time * 5.2 + 0.7) * 0.025
		var bow := pow(maxf(0.0, sin(_time * 0.9)), 8.0)
		s -= bow * 0.12 * _rite
		visual.position.y -= absf(sin(_time * 2.6)) * 0.8 * _rite
	visual.rotation = rite * _rite
	visual.scale = Vector2(SPRITE_SCALE / Art.DENSITY, SPRITE_SCALE / Art.DENSITY * s)


func _step_to(target: Vector2, delta: float) -> void:
	var to := target - global_position
	# User request (3D): round the altar, not through it.
	global_position = Solids.step(get_tree(), global_position, global_position + to.limit_length(SPEED * delta), 15.0)
	_dir = SECTOR_TO_DIR[posmod(roundi(to.angle() / (PI / 4.0)), 8)]


## Turns to watch the player if they're near.
func _watch(player: Node2D) -> void:
	if player == null:
		return
	var seen := player.global_position - global_position
	if seen.length() < WATCH_RANGE and seen.length() > 1.0:
		_dir = SECTOR_TO_DIR[posmod(roundi(seen.angle() / (PI / 4.0)), 8)]
