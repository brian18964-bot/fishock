class_name CampTurtle
extends Node3D

## User request (12/9: the user chose "AC合併 也把放魚加進去" of our three ways for the old turtle at the camp): the old
## turtle (assets/models/characters/turtle.glb on the game's skeleton, its crook - as by the altars, RunView3D) at the
## camp, as StoryLines cues it through the words in the box (WillowSay):
##   "opening"  the first morning: sat on the log across the fire (seat SEAT), its crook leant by it; "to_stone" -
##              it gets up, walks off to the 渡石, raises its crook to the stone, and as the stone blazes it's gone
##              (it's at the altar before the traveller, 1-1)
##   "ending"   chapter 12 through: sat across the fire through the account; "release" - down to the water's edge
##              (SHORE_X along the shore), crouched there it lets a carp go into the lake (the south bank's old way of
##              seeing someone off), the box waiting till it has; "back" - to the fire and sat again; "join" - the
##              traveller comes and sits on the other log (CampLife act_on "sit", seat JOIN_SEAT)
##   "after"    the story over, it stays: sat by the fire, a word with it when it's tapped (TitleScreen._turtle_talk)
## While the box waits on it, a tap hurries it (hurry(): there at once). It speaks as each of its lines is said
## (Sitting_Talking, sat). Its own dice: nothing it does moves the game's.

const MODEL_ID := "turtle"
## (m: its height - the altars' turtle's, RunView3D.CREATURES "willow")
const TALL := 1.2
## The log it sits on (CampStage.SEATS) - across the fire from the camp's middle - and the one the traveller joins it on.
const SEAT := 1
const JOIN_SEAT := 0
## Its walk: Walk's own pace (full size, m/s, where it's not been measured - CharacterArt.walk_pace) and how much faster
## than that it goes here (an old turtle's amble, but not a crawl the box waits on).
const WALK_PACE := 0.45
const PACE := 1.3
const TURN := 6.0
## The fish let go: somewhere along the shore in front of the fire (x, m: SHORE_X, the place furthest from the shore's
## rocks - CampStage.shore_rocks), this far in from the water (m); the species and how long (m), how long it's held
## before it's lowered (s), how far out it goes in (m), how long it swims off under (s).
const SHORE_X := Vector2(-1.2, 1.4)
const SHORE_IN := 0.22
const FISH := "carp"
const FISH_LONG := 0.42
const HOLD := 1.4
const OUT := 0.6
const SWIM_OFF := 1.6
## At the 渡石: how far through raising its crook the stone blazes; how long after it's gone.
const RAISE_AT := 0.55
const GONE_AFTER := 0.3
## Its crook while it sits or crouches: stood at its right side (its own frame, m: +x its left, +z ahead), leant in
## a little (rad).
const CROOK_SIDE := Vector3(-0.42, 0.0, 0.14)
const CROOK_LEAN := 0.1
## Sat on a log its hips this much higher than Sitting_Idle puts them (m, the model's own - SeatFit: it's smaller than
## the logs were sized for). (All of these are mine for now - the user can change them.)
const SEAT_LIFT := 0.12

signal arrived(what: String)

var stage: CampStage
var mode := ""
var rig: CharacterRig
## What it's doing now: "settle" (just come), "sit", "walk", "raise", "gone", "crouch", "stand".
var doing := "settle"
var sat := false
var crook: Node3D
var fish: MeshInstance3D
var _crook_hand: BoneAttachment3D
var _crook_hold := Transform3D.IDENTITY
var _settle := 3
var _path: Array = []
var _then := Callable()
var _t := 0.0
var _talk := 0.0
var _say: WillowSay
var _want_join := false
var _fish_t := -1.0
var _fish_from := Vector3.ZERO
var _rings: Array = []
var _blocked: Array = []
## Hurried (a tap while the box waits): each step done at once till the box has its line.
var _hurrying := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 41
	rig = CharacterRig.new()
	rig.fixed = MODEL_ID
	rig.hold_gear = false
	rig.follow_profile = false
	rig.auto_idle = false
	add_child(rig)
	var box := RunView3D._aabb(rig)
	scale = Vector3.ONE * (TALL / maxf(box.size.y, 0.01))
	_seat_pose()
	# (stood a moment so its crook is fitted to its hand in Idle - RunView3D.crook_hold - then sat at once)
	_play("Idle", 0.0)
	_make_crook()


## The box's lines heard: its cues done, the box waited on (resume) or hurried.
func listen(say: WillowSay) -> void:
	_say = say
	say.cue.connect(on_cue)
	say.hurry.connect(hurry)
	say.said.connect(_on_said)


## A line said: if it's its own, it speaks it (Sitting_Talking, sat).
func _on_said(_i: int) -> void:
	if _say != null and is_instance_valid(_say) and _say.speaker() == StoryLines.WILLOW:
		_talk = rig.anim.get_animation("Sitting_Talking").length if rig.anim.has_animation("Sitting_Talking") else 2.0


func on_cue(name: String) -> void:
	match name:
		"to_stone":
			_rise(func(): _walk_to(stage.spots.stone.at, _raise_to_stone))
		"release":
			_rise(func(): _walk_to(shore(), _crouch))
		"back":
			_stand(func(): _walk_to(stage.spots["seat_%d" % SEAT].at, func(): _sit_down(_done)))
		"join":
			_want_join = true


## The water's edge where it lets the fish go: along SHORE_X, as far from the shore's rocks as it gets.
func shore() -> Vector3:
	var best := Vector3.ZERO
	var room := -INF
	for i in 27:
		var x := lerpf(SHORE_X.x, SHORE_X.y, i / 26.0)
		var r := CampStage.LAKE_RADIUS
		var p := Vector3(x, 0.0, CampStage.LAKE_CENTER.z + sqrt(maxf(r * r - x * x, 0.0)) + SHORE_IN)
		var near := INF
		for rock in (stage.shore_rocks if stage != null else []):
			near = minf(near, Vector2(p.x - rock[0].x, p.z - rock[0].z).length() - 0.45 * float(rock[1]))
		if near > room:
			room = near
			best = p
	return best


## A tap while the box waits: where it's going, at once - and what it went for, done (step after step, till the box
## has its line).
func hurry() -> void:
	_hurrying = true
	_hurry_step()


func _hurry_step() -> void:
	if doing == "walk" and not _path.is_empty():
		var end: Vector3 = _path.back()
		position = Vector3(end.x, 0.0, end.z)
		_path = []
	elif doing == "crouch" and fish != null:
		_let_go(true)
	elif doing in ["sit_down", "stand", "rise"]:
		_t = 99.0


func _process(delta: float) -> void:
	if _settle > 0:
		_settle -= 1
		if _settle == 0:
			_fit_crook()
			_sit_now()
		return
	_t += delta
	_talk = maxf(_talk - delta, 0.0)
	if _hurrying:
		_hurry_step()
	match doing:
		"walk":
			_walking(delta)
		"rise", "stand", "sit_down":
			var long := 0.5 if doing == "stand" else minf(rig.anim.current_animation_length, 5.0)
			if _t >= long:
				var then := _then
				_then = Callable()
				if doing == "sit_down":
					doing = "sit"
					_play("Sitting_Idle", 0.25)
				if then.is_valid():
					then.call()
		"raise":
			if _t >= rig.anim.current_animation_length * RAISE_AT and visible:
				stage.stone_flare()
				Sfx.play("escape", -8.0)
				_t = -99.0
				get_tree().create_timer(GONE_AFTER).timeout.connect(_vanish)
		"crouch":
			_fishing(delta)
		"sit":
			if _talk > 0.0:
				if rig.anim.current_animation != "Sitting_Talking":
					_play("Sitting_Talking", 0.3)
			elif rig.anim.current_animation != "Sitting_Idle":
				_play("Sitting_Idle", 0.4)
	if _want_join and stage.life != null and stage.life.busy == "":
		_want_join = false
		stage.life.act_on("sit", JOIN_SEAT)
	_ripple(delta)


# ---------------------------------------------------------------- moving

## Sat on its log at once (as it's found there).
func _sit_now() -> void:
	var seat: Dictionary = stage.spots["seat_%d" % SEAT]
	position = seat.at
	rotation.y = _yaw(seat.face - seat.at)
	doing = "sit"
	_sat(true)
	_play("Sitting_Idle", 0.0)
	if mode == "after":
		_settle_in()


func _seat_pose() -> void:
	var seat: Dictionary = stage.spots["seat_%d" % SEAT]
	position = seat.at
	rotation.y = _yaw(seat.face - seat.at)


## Up off the log, then `then`.
func _rise(then: Callable) -> void:
	_sat(false)
	_then = then
	doing = "rise"
	_t = 0.0
	_play("Sitting_Exit", 0.2)


## Up from a crouch, then `then`.
func _stand(then: Callable) -> void:
	_then = then
	doing = "stand"
	_t = 0.0
	_crook_in_hand()
	_play("Idle", 0.4)


## Down onto its log (it's there, turned), then `then`.
func _sit_down(then: Callable) -> void:
	var seat: Dictionary = stage.spots["seat_%d" % SEAT]
	position = seat.at
	rotation.y = _yaw(seat.face - seat.at)
	_then = then
	doing = "sit_down"
	_t = 0.0
	_sat(true)
	_play("Sitting_Enter", 0.2)


func _walk_to(to: Vector3, then: Callable) -> void:
	_path = stage.route(position, to)
	_then = then
	doing = "walk"
	_crook_in_hand()
	_play("Walk", 0.25)
	rig.anim.speed_scale = PACE


func _walking(delta: float) -> void:
	if _path.is_empty():
		rig.anim.speed_scale = 1.0
		var then := _then
		_then = Callable()
		_play("Idle", 0.25)
		doing = "stand_by"
		if then.is_valid():
			then.call()
		return
	var target: Vector3 = _path[0]
	var to := target - position
	to.y = 0.0
	var speed := CharacterArt.walk_pace(MODEL_ID, WALK_PACE) * scale.x * PACE
	if to.length() <= speed * delta + 0.01:
		position = Vector3(target.x, 0.0, target.z)
		_path.pop_front()
		return
	rotation.y = lerp_angle(rotation.y, _yaw(to), minf(delta * TURN, 1.0))
	position += to.normalized() * speed * delta


## At the 渡石: turned to it, the crook raised to it - it blazes, and the turtle's gone.
func _raise_to_stone() -> void:
	rotation.y = _yaw(CampStage.STONE_AT - position)
	doing = "raise"
	_t = 0.0
	_play("Interact", 0.25)


func _vanish() -> void:
	visible = false
	doing = "gone"
	arrived.emit("gone")
	if stage != null and stage.turtle == self:
		stage.turtle = null
	queue_free()


## At the water: turned to the lake, crouched, the carp in its hands - held, lowered in, gone.
func _crouch() -> void:
	rotation.y = _yaw(Vector3(position.x, 0, position.z - 3.0) - position)
	doing = "crouch"
	_t = 0.0
	_crook_set_down()
	_play("Crouch_Idle", 0.4)
	_fish_t = 0.0
	fish = _make_fish()
	add_child(fish)
	fish.top_level = true
	fish.visible = false


func _fishing(delta: float) -> void:
	if fish == null:
		return
	_fish_t += delta
	FishModel.swim(fish, delta, 0.6 if _fish_t < HOLD else 1.0)
	if _fish_t < 0.5:
		return
	if _fish_t < HOLD:
		# (in its hands: between them, across them)
		fish.visible = true
		var l := _bone("hand_l")
		var r := _bone("hand_r")
		var across := (r - l)
		across.y = 0.0
		var side := across.normalized() if across.length() > 0.01 else global_basis.x.normalized()
		fish.global_transform = Transform3D(Basis(side, Vector3.UP, side.cross(Vector3.UP)).scaled(Vector3.ONE * FISH_LONG),
			(l + r) * 0.5 + global_basis.z.normalized() * 0.05)
		_fish_from = fish.global_position
		return
	_let_go(false)


## The carp lowered into the lake and swum off under it - eased over the next moments, or (hurried) at once; the box
## told its cue's done once it's in.
func _let_go(now: bool) -> void:
	if fish == null:
		return
	# (its front, unscaled - the node's drawn TALL high)
	var ahead := global_basis.z.normalized()
	if _fish_from == Vector3.ZERO:
		_fish_from = global_position + ahead * 0.3 + Vector3(0, 0.3, 0)
	var water := Vector3(_fish_from.x, CampCroc.WATER_TOP, _fish_from.z) + ahead * OUT
	var k := 1.0 if now else clampf((_fish_t - HOLD) / 0.5, 0.0, 1.0)
	if now:
		_fish_t = HOLD + 0.5
	if k < 1.0:
		fish.visible = true
		fish.global_position = _fish_from.lerp(water, k) + Vector3(0, sin(k * PI) * 0.08, 0)
		return
	if not fish.has_meta("in"):
		fish.set_meta("in", true)
		Sfx.play("splash_small", -8.0)
		_ring(water, 0.0)
		_ring(water, 0.5)
		_done()
	var swim := clampf((_fish_t - HOLD - 0.5) / SWIM_OFF, 0.0, 1.0)
	if now:
		swim = 1.0
	fish.global_position = water + ahead * swim * 1.6 + Vector3(0, -0.25 * swim, 0)
	if swim >= 1.0:
		fish.queue_free()
		fish = null


## The box's waiting line said (its cue done).
func _done() -> void:
	_hurrying = false
	if _say != null and is_instance_valid(_say):
		_say.resume()


# ---------------------------------------------------------------- after

## The story over: it stays here by the fire, tapped for a word (TitleScreen._turtle_talk).
func settle() -> void:
	mode = "after"
	_settle_in()


func _settle_in() -> void:
	if stage == null or stage.hotspots.has("turtle"):
		return
	stage.add_turtle_spot(self)


## Where the traveller stands to talk to it: in front of its log.
func visit_spot() -> Vector3:
	var seat: Dictionary = stage.spots["seat_%d" % SEAT]
	var face: Vector3 = (seat.face - seat.at).normalized()
	return seat.at + face * 0.95


## What it says when it's tapped (one of AFTER, never the same twice running).
var _last_word := -1


func word() -> String:
	var i := _rng.randi_range(0, StoryLines.AFTER.size() - 1)
	if i == _last_word:
		i = (i + 1) % StoryLines.AFTER.size()
	_last_word = i
	_talk = 2.5
	return StoryLines.AFTER[i]


# ---------------------------------------------------------------- the crook, the fish, the water

func _make_crook() -> void:
	if not ResourceLoader.exists(RunView3D.TURTLE_CROOK) or rig.skeleton == null:
		return
	_crook_hand = BoneAttachment3D.new()
	_crook_hand.name = "CrookHand"
	_crook_hand.bone_name = RunView3D.CROOK_HAND
	rig.skeleton.add_child(_crook_hand)
	crook = (load(RunView3D.TURTLE_CROOK) as PackedScene).instantiate()
	crook.name = "Crook"
	crook.visible = false
	_crook_hand.add_child(crook)


func _fit_crook() -> void:
	if crook == null:
		return
	_crook_hold = RunView3D.crook_hold(rig.skeleton, scale.x)
	crook.transform = _crook_hold
	crook.visible = true


func _crook_in_hand() -> void:
	if crook == null or crook.get_parent() == _crook_hand:
		return
	crook.reparent(_crook_hand, false)
	crook.transform = _crook_hold


## Stood at its side (sitting, crouching) - its own size whatever the turtle's.
func _crook_set_down() -> void:
	if crook == null:
		return
	crook.reparent(self, false)
	crook.transform = Transform3D(Basis(Vector3.UP, -PI / 2.0).rotated(Vector3.BACK, -CROOK_LEAN).scaled(Vector3.ONE / scale.x),
		CROOK_SIDE / scale.x)


## On its log or not: the crook set down by it, the log's place kept from the traveller, its hips lifted onto the log.
func _sat(on: bool) -> void:
	sat = on
	if on:
		_crook_set_down()
		if stage != null:
			stage.seat_taken = SEAT
			_block(true)
	else:
		if stage != null and stage.seat_taken == SEAT:
			stage.seat_taken = -1
		_block(false)
	if rig.seat_fit != null:
		rig.seat_fit.lift = SEAT_LIFT if on else 0.0
		rig.seat_fit.on = on
		rig.seat_fit.weight = 1.0 if on else rig.seat_fit.weight


## Where it sits kept clear of the traveller's ways (CampStage's ground grid) - or not.
func _block(on: bool) -> void:
	if stage == null:
		return
	if on and _blocked.is_empty():
		_blocked = CampStage._round(global_position, 0.3)
		stage.obstacles.append(_blocked)
		stage._build_grid()
	elif not on and not _blocked.is_empty():
		stage.obstacles.erase(_blocked)
		_blocked = []
		stage._build_grid()


func _make_fish() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Fish_" + FISH
	mi.mesh = FishModel.mesh(FISH)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = FishModel.SWIM
	mat.set_shader_parameter("skin", load(FishModel.SKINS % FISH) if ResourceLoader.exists(FishModel.SKINS % FISH) else null)
	mat.set_shader_parameter("beat", 0.0)
	mi.material_override = mat
	mi.set_meta("beat", _rng.randf() * TAU)
	return mi


## Rings going out on the water where the fish went in (as round Mr. Croc in the lake - CampCroc).
func _ring(at: Vector3, delay: float) -> void:
	_rings.append([null, -delay, at])


func _ripple(delta: float) -> void:
	for r in _rings.duplicate():
		r[1] += delta
		if r[1] < 0.0:
			continue
		if r[0] == null:
			var ring := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 0.47
			torus.outer_radius = 0.5
			torus.rings = 32
			torus.ring_segments = 4
			ring.mesh = torus
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color = Color(0.7, 0.78, 0.9, CampCroc.RING_ALPHA)
			ring.material_override = mat
			ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ring.top_level = true
			add_child(ring)
			ring.global_position = Vector3(r[2].x, CampCroc.WATER_TOP + 0.01, r[2].z)
			r[0] = ring
		var k: float = r[1] / CampCroc.RING_LIFE
		var node: MeshInstance3D = r[0]
		if k >= 1.0:
			node.queue_free()
			_rings.erase(r)
			continue
		var across := lerpf(CampCroc.RING_FROM, CampCroc.RING_TO, 1.0 - (1.0 - k) * (1.0 - k))
		node.scale = Vector3(across, 0.15, across)
		(node.material_override as StandardMaterial3D).albedo_color.a = CampCroc.RING_ALPHA * (1.0 - k)


# ---------------------------------------------------------------- helpers

func _bone(name: String) -> Vector3:
	var b := rig.skeleton.find_bone(name) if rig.skeleton != null else -1
	if b < 0:
		return global_position + Vector3(0, 0.4, 0)
	return rig.skeleton.global_transform * rig.skeleton.get_bone_global_pose(b).origin


func _play(clip: String, blend: float) -> void:
	if rig == null or rig.anim == null or not rig.anim.has_animation(clip):
		return
	rig.anim.speed_scale = 1.0
	var a := rig.anim.get_animation(clip)
	a.loop_mode = Animation.LOOP_LINEAR if clip in ["Idle", "Walk", "Sitting_Idle", "Sitting_Talking", "Crouch_Idle"] \
		else Animation.LOOP_NONE
	rig.anim.play(clip, blend)


static func _yaw(dir: Vector3) -> float:
	return atan2(dir.x, dir.z)


## Where the words over it would go (world): over its head.
func head_point() -> Vector3:
	return _bone("Head") + Vector3(0, 0.3, 0)
