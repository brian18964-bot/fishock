class_name CampMerchant
extends Node3D

## The frog merchant pottering about his stall and down to his boat (user
## request: from the shop to the boat, now and then inside - in by the
## back, not through the walls): from place to place along `links`,
## walking, then a while standing, looking at what that place looks at.
##   places:  name -> [where (stage), what he looks at there]
##   links:   name -> the places he can go on to from there
##   through: places he only passes by (round the back)
##   meet_at: place -> where a visitor stands instead of in front of him
## And visited (CampLife "merchant"; user request: the two of them meet):
## visit() - he goes on to the next place he can be met at and stops there,
## turned to the visitor; talk() as they talk; release() and he goes on.
##
## User request (12/9, "青蛙取代商人"): he's the user's Dapper Frog Gentleman now
## (assets/models/characters/frog.glb - tools/build_meshy_character.py "frog",
## on the game's skeleton, so he moves with every character's clips: Idle,
## Walk, Idle_Talking), carried by a CharacterRig as Mr. Croc is - in place
## of the old sculpt (camp/frog_merchant.glb, its three clips of its own).

const MODEL_ID := "frog"
## (his clips by what he's doing)
const CLIPS := {"Walk": "Walk", "Talk": "Idle_Talking"}
const SPEED := 0.32
## Walk's own pace (full size, m/s) where his body's not been measured
## (CharacterArt.walk_pace - tools/measure_bodies.gd).
const WALK_PACE := 0.55
const STAY := Vector2(4.0, 10.0)
## A visit that never comes to talk (the visitor called away) ends itself.
const VISIT_TIMEOUT := 40.0

var places := {}
var links := {}
var through: Array = []
var meet_at := {}
var at := ""
## Being visited: the visitor (it faces it), or null.
var visitor: Node3D

var rig: CharacterRig
var _body: MeshInstance3D
var _to := ""
var _from := ""
var _meet := ""
var _wait := 0.0
var _visit_time := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 23
	rig = CharacterRig.new()
	rig.fixed = MODEL_ID
	rig.hold_gear = false
	rig.follow_profile = false
	add_child(rig)
	for mi in rig.find_children("*", "MeshInstance3D", true, false):
		_body = mi
		break
	if at == "" and not places.is_empty():
		at = places.keys()[0]
	if at != "":
		position = places[at][0]
		rotation.y = _yaw_to(places[at][1])
	_wait = _rng.randf_range(STAY.x * 0.5, STAY.y)
	_play("Idle")


## The model (for the shop's hotspot).
func body() -> MeshInstance3D:
	return _body


## Someone coming over: he goes on to where he was heading (or, if that's
## only a way by, to the next place on from it) and waits there for them.
func visit(who: Node3D) -> void:
	visitor = who
	_visit_time = 0.0
	_meet = _to if _to != "" else at
	if _meet in through:
		var on: Array = links.get(_meet, []).filter(func(n): return not n in through)
		if not on.is_empty():
			_meet = on[0]
	if _to == "":
		_play("Idle")


## Where a visitor stands to talk to him: in front of where he'll be met,
## on their side - or where that place says (the counter, him inside).
func visit_spot(from: Vector3) -> Vector3:
	var node := _meet if _meet != "" else at
	if meet_at.has(node) and places.has(meet_at[node]):
		var m: Vector3 = places[meet_at[node]][0]
		return Vector3(m.x, 0.0, m.z)
	var here: Vector3 = places[node][0] if places.has(node) else global_position
	var d := from - here
	d.y = 0.0
	d = d.normalized() if d.length() > 0.01 else Vector3.BACK
	var p := here + d * 1.1
	return Vector3(p.x, 0.0, p.z)


func talk() -> void:
	_play("Talk")


## The visit over: a moment, then on his way.
func release() -> void:
	visitor = null
	_meet = ""
	_wait = _rng.randf_range(2.0, 4.0)
	_play("Idle")


func _process(delta: float) -> void:
	if visitor != null:
		_visit_time += delta
		if not is_instance_valid(visitor) or _visit_time > VISIT_TIMEOUT:
			release()
			return
		if _to == "" and at != _meet and links.get(at, []).has(_meet):
			_go(_meet)
		if _to == "":
			var to := _yaw_to(visitor.global_position)
			rotation.y = lerp_angle(rotation.y, to, minf(delta * 5.0, 1.0))
			return
	elif _to == "":
		if at != "":
			rotation.y = lerp_angle(rotation.y, _yaw_to(places[at][1]), minf(delta * 3.0, 1.0))
		_wait -= delta
		if _wait <= 0.0 and links.has(at):
			# On somewhere new - not straight back the way he came, unless
			# that's the only way.
			var next: Array = links[at].filter(func(n): return n != _from)
			if next.is_empty():
				next = links[at]
			_go(next[_rng.randi() % next.size()])
		return
	var goal: Vector3 = places[_to][0]
	var way := goal - position
	# Up onto the stall's floor (or down) as he goes.
	var rise := way.y
	way.y = 0.0
	if way.length() < 0.02:
		position = goal
		_from = at
		at = _to
		_to = ""
		# Round the back he doesn't stop; inside he stays a good while.
		_wait = 0.0 if at in through else _rng.randf_range(STAY.x, STAY.y) * (1.6 if at == "inside" else 1.0)
		if _wait > 0.0 or visitor != null:
			_play("Idle")
		return
	var dir := way.normalized()
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), minf(delta * 6.0, 1.0))
	var stride := minf(SPEED * delta, way.length())
	position += dir * stride
	position.y += rise * stride / way.length()


func _go(place: String) -> void:
	_to = place
	_play("Walk")


func _play(clip: String) -> void:
	if rig == null or rig.anim == null:
		return
	var anim := rig.anim
	if clip == "Idle":
		anim.speed_scale = 1.0
		if not anim.current_animation.begins_with("Idle") or anim.current_animation == CLIPS.Talk:
			rig.play_idle()
		return
	var name: String = CLIPS.get(clip, clip)
	if not anim.has_animation(name):
		return
	anim.get_animation(name).loop_mode = Animation.LOOP_LINEAR
	if anim.current_animation != name:
		anim.play(name, 0.3)
	# The legs keep pace with the ground covered (his size counted).
	anim.speed_scale = SPEED / (CharacterArt.walk_pace(MODEL_ID, WALK_PACE) * scale.x) if clip == "Walk" else 1.0


func _yaw_to(target: Vector3) -> float:
	var d := target - global_position
	return atan2(d.x, d.z) if Vector2(d.x, d.z).length() > 0.01 else rotation.y
