class_name RunView3D
extends Node3D

## User request (after the 3D trial, scenes/proto3d.tscn): a whole run in
## true 3D - the lakeside forest (MapGenerator "forest_pine"), playable from
## start to end, fishing and all. The run itself doesn't change: every rule
## still lives in the 2D world (main.tscn - the player, the water, the
## fish, the ghosts, the camera's framing). This only shows it in 3D, the
## 2D world hidden under it (the screen's layers - the buttons, the bag,
## the fight panel - stay as they are):
##   the land     one painted mesh over the map, down under the water where
##                each pond is (WaterZone.depth), mud along the shores, a
##                rise of forest round the edge
##   the water    each pond's own surface (rare ones purple)
##   the props    the map's pines, rocks, bushes, plants, the stones that
##                turn over, docks and steps and boats as 3D models, where
##                the map put them
##   the rest     everything else the map shows - the animals, the ghosts,
##                the altar, the rune pillar, splashes - stood up as the same
##                pictures, facing the camera
##   the light    the map's lights as lights, the night's dark as the sky's
##   the traveller the character's 3D model (CharacterRig) acting out what
##                the 2D one shows (PlayerVisual: walking, running, the cast
##                wound with the charge, waiting, the bite, reeling, the
##                fight, the catch, its moves), the rod in hand, the line
##                out to a float on the water
##   the camera   up and behind at the trial's angle, as close as the 2D
##                one's zoom says and framed where it frames (main.gd)
## 2D world px -> metres: PX (the pictures' own density, Art.DENSITY's).

const PROTO_MODELS := "res://assets/models/proto3d/"
const PX := 27.108
## The theme it's for.
const THEME := "forest_pine"
const CAMERA_PITCH := 46.0
## How far back at the 2D camera's walking zoom (main.gd WALK_ZOOM); out
## with it when the shot has to take in the line.
const CAMERA_DISTANCE := 9.5
const CAMERA_FOV := 42.0
## The run's ground and water heights (m).
const WATER_Y := -0.12
const LAND_Y := 0.05
const DECK_Y := 0.32
## The ground grid (m) and how far past the map's edge it goes.
const CELL := 0.5
## (the ground's chunks: this many cells a side)
const GROUND_CHUNK := 40
const MARGIN := 14.0
## Walking up to WALK_PACE m/s is the walk clip at its own pace; RUN_PACE
## the run's - for a character not measured: each one's own legs' stride
## (CharacterArt.walk_pace(), the run's in step with it), short legs
## stepping quicker.
const WALK_PACE := 0.8
const RUN_PACE := 3.0
## User report (the bear, the stick pushed right over: its arms and legs went
## far too quick - stiff): the run played no faster than this. The short-legged
## ones (the bears, the cat, the owl, the chihuahua: strides 0.6~0.7 m) had it
## at 1.6~1.8 at full speed, 2.4~2.75 steps a second; the sheep's 1.38 (2.1
## steps a second) is the one that looked right - the rest keep that, their
## feet a touch behind the ground going by rather than scrabbling.
const RUN_RATE_MAX := 1.4
## User request (the feet sliding on the beach): the walk played as fast as the stride needs at the
## top of a walk (a short-legged one's ~2.9 times) - at 2.4 its planted foot slid about an eighth
## of the way.
const WALK_RATE_MAX := 3.0
const TURN_RATE := 14.0
## Trees between the camera and the traveller: dithered out this close to
## the camera (m).
const FADE_NEAR := 5.5
const FADE_FAR := 8.6
## (user request: the trees' shadows were far too long - the moon was low,
## 27 degrees up; high now, about 57: a shadow two thirds of a tree's
## height)
## User requests: the moonlight half what it was, then the whole night's
## light (moon, ambient, fog) half again.
const MOON_DIM := 0.5
const NIGHT_DIM := 0.5
const MOON_DIR := Vector3(0.3, 1.2, -0.7)
## User request (phones were slow): how much there is to draw. Scattered
## things in CHUNK m squares (each drawn only on screen), plants none past
## COVER_REACH m.
const CHUNK := 12.0
const LOW_SCALE := 0.7
## On a phone, the grade pass's colour (shaders/grade.gdshader: saturation 1.22, contrast 1.12 about
## 0.25) as the 3D picture's adjustments - brightness, contrast (about 0.5), saturation:
## b*k = 1.12, 0.5 - 0.5k = -0.03.
const GRADE_LIFT := Vector3(1.057, 1.06, 1.22)
const COVER_REACH := 34.0
## User request: the map's edge a wall of tall pines, the traveller kept
## EDGE px in from it (so never seen walking up to it): how many, how
## tall (their scale), how deep a band out from the edge (m) - and a
## little in over it.
const BORDER_TREES := 520
## (user request: no dead trees in the desert - its edge only its tall dunes)
const BORDER_TREES_DESERT := 0
const BORDER_SCALE := Vector2(1.7, 2.6)
const BORDER_DEPTH := 9.0
const BORDER_IN := 1.2
## (the edge's trees this far back (px) from a river running out through it)
const RIVER_TREES_BACK := 70.0
const EDGE := 90.0
## User request: the map and its ponds 2-3 times as big as the 2D run's
## (each way: 1.6 - 2.56 times the area).
const MAP_SCALE := 1.6
## The lamp's light against the 2D one's reach and strength.
const LAMP_REACH := 1.7
const LAMP_POWER := 1.15
## The rod while fishing, as in the 2D pictures (tools/render_player.py
## ROD_ANGLES): per frame of the clip, degrees up from pointing straight
## ahead (90 straight up, 180 straight back), ROD_SIDE out to the side of
## the hand holding it. Other clips hold it as the hand has it.
const ROD_ANGLES := {
	PlayerVisual.CLIP_CAST: [30, 70, 115, 150, 115, 70, 30, 18],
	PlayerVisual.CLIP_CAST_SHORT: [30, 70, 115, 150, 115, 70, 30, 18],
	# (user request: the hands sat awkwardly round a rod held flat - it's
	# held up toward the water now, the hands in front of the waist)
	PlayerVisual.CLIP_HOLD: [34, 34.5, 35, 35.5, 36, 35.5, 35, 34.5],
	PlayerVisual.CLIP_REEL: [32, 33.5, 32, 30.5, 32, 33.5, 32, 30.5],
	PlayerVisual.CLIP_FIGHT: [50, 54, 56, 54, 50, 46, 44, 46],
	PlayerVisual.CLIP_HOLD_RUN: [25, 28, 25, 22, 25, 28, 25, 22],
	PlayerVisual.CLIP_BITE: [34, 29, 36, 28, 35, 32, 36, 34],
	PlayerVisual.CLIP_TUG: [20, 48, 72, 80, 78, 72, 64, 56],
	PlayerVisual.CLIP_CATCH: [56, 68, 78, 84, 82, 74, 60, 44],
}
const ROD_SIDE := 25.0
## User request (the fight stood stiff): the user's Mixamo fishing clips
## on the body - its arms still brought to the rod (RodArm). The cast
## (Fish_Throw): the cast's eight frames at these times (s) of it - wound
## back over the shoulder by 1.55, the whip through by 2.4. While the fish
## runs, hauling on it low and braced (Fish_Pull), quicker the harder it
## pulls; reeling, the reel's sway; held, still; walked backward away
## from the line, stepping back (Fish_Back); waiting for a bite, the
## angler's stance (Fish_Wait).
const THROW_KEYS := [0.5, 0.85, 1.2, 1.55, 1.75, 1.95, 2.15, 2.4]
const PULL_RATE := Vector2(0.7, 1.3)
## (the rod hand in toward the body's middle while fishing - CENTRED_CLIPS:
## this share of the way out to the shoulder kept; the rod's side angle
## then. User report: in to the middle, the camera behind saw no hand on
## the rod at all - it's kept out by the hip, where the arm shows.)
const CENTRE_KEEP := 0.45
const ROD_SIDE_CENTRED := 10.0
const CENTRED_CLIPS := [PlayerVisual.CLIP_HOLD, PlayerVisual.CLIP_BITE, PlayerVisual.CLIP_TUG,
	PlayerVisual.CLIP_REEL, PlayerVisual.CLIP_FIGHT]
## How fast the rod follows its angle (1/s), the arm comes in to hold it
## (s), and how fully the arm's brought after it.
const ROD_FOLLOW := 22.0
const ROD_EASE_IN := 0.15
const ARM_FOLLOW := 1.0
## The rod slung on the back (m behind the spine, its grip down from it),
## drawn or slung over STOW_TIME (s); the left hand up the rod from the
## grip (m), the reel and its crank (m along it, the crank's reach, turns
## a second); the hips' things out to the side (m).
const BACK_OUT := 0.22
const BACK_DOWN := 0.22
const STOW_TIME := 0.35
const FORE_GRIP := 0.3
const REEL_AT := 0.22
const CRANK_R := 0.07
const CRANK_TURNS := 1.4
const HIP_SIDE := 0.21
## The moves that take both hands (the lamp and the off hand's thing at
## the hips meanwhile).
const TWO_HANDED := ["pray", "pick", "kneel", "throw", "drink"]
## (the share of the rock's act the kick takes)
const KICK_SHARE := 0.55
## The moves (PlayerVisual) and the off hand's swings (Player.swing_kind)
## as the character's clips.
const MOVE_CLIPS := {"drink": "Drink", "look": "Look_Far", "eye": "Use_Eye", "pick": "Pick_Up", "lift": "Kick",
	"throw": "OverhandThrow", "cheer": "Victory", "fist": "Fist_Pump", "sad": "Disappointed", "scared": "Scared",
	"kneel": "Kneel"}
## (the net swept down at a critter - Sword_Regular_A's sweep; user report:
## no bending down for it)
const ACT_CLIPS := {"chop": "TreeChopping", "slash": "Sword_Regular_A", "scoop": "Sword_Regular_A", "shoot": "Pistol_Shoot"}
## The off hand's things, how long (m).
const OFFHAND_LENGTH := {"knife": 0.3, "hatchet": 0.48, "machete": 0.6, "glock": 0.2, "net": 0.7, "shovel": 0.85}
## (user request: the net's hoop smaller still - its breadth to its length)
const OFFHAND_GIRTH := {"net": 0.75}
## The camera's room round the traveller and the float when it frames
## them both (m).
const FRAME_ROOM := Vector2(3.6, 4.2)
const FRAME_EASE := 3.0
const MAX_DISTANCE := 30.0
## Dodging the buttons (_dodge_buttons): how far toward the hidden thing
## the view's aimed, how much further back, how fast.
const DODGE_SHIFT := 0.45
const DODGE_BACK := 0.25
const DODGE_RATE := 1.6
## (scripts whose nodes are shown here by models of their own; the rest of
## the map's pictures are stood up as they are)
const MODELLED := ["frost_flower.gd", "oxy_tree.gd", "tree.gd", "bush.gd", "obstacle.gd", "ground_cover.gd", "dock.gd", "water_zone.gd",
	"flip_rock.gd", "silhouette_shadow.gd", "player.gd", "map_generator.gd", "light_twin.gd", "day_vision.gd",
	"ripple.gd", "atmosphere.gd", "weather_fx.gd", "dropped_fish.gd", "glow_mushroom.gd", "dropped_item.gd"]

## Asked for by the way the run was set off (the journey's 3D button, the
## settings'): the run that's starting is in 3D, and the ones after it (a
## retry) - until back at the camp (leave()).
## The one showing now.
static var active: RunView3D
## (tests: "low" or "high" in place of the device's own)
static var quality := ""
## User request: a run opens (once it's loaded - main.gd) close behind the
## traveller, its back to us, taking the lamp down off a drum
## (FuelStation.LAMP_DRUM) as the fog clears; it turns round to face us,
## then the camera draws back out and the night begins. INTRO, s from when
## it's shown (show_intro): [the reach starting, its length, the hand on
## the lamp (share of the reach), the turn starting, its length, the
## pull-out from .. to]. (Off for the tests that play a run straight away.)
static var intro := true
## User request (the floating ghost, plan B): an airy ghost - its lower body and tail thinning
## out into mist, drifting as a thing in the air does, its arms moving with it, blinking
## (_mist_ghost / _drift_ghost). (User feedback on the first look: no mist round it.) False:
## the old one.
static var ghost_mist := true
## User request (round 2): the hand on the lamp before it leaves the drum
## (grabbed once the fingers are on its bail - by "grab" of the reach at the
## latest); then held up and lit - the right hand brought to its glass
## (light_from .. light_to), the flame catching at light_at - before the
## camera drawing out. (User request, round 3: no turning round to the
## camera after - straight out from the lit lamp, pull_from .. pull_to.)
const INTRO := {"reach_at": 0.8, "reach": 1.7, "grab": 0.36, "light_from": 2.6, "light_at": 3.25,
	"light_to": 3.75, "pull_from": 3.85, "pull_to": 5.9}
## (the fingers this near the bail (m) and it's in hand; held up to be lit:
## ahead, up, aside of the feet (m))
const INTRO_TOUCH := 0.06
const INTRO_TURN_IN := 0.5
## (where the hand takes it: by its bail, CharacterRig.LAMP_BAIL - lying
## folded over INTRO_FOLD toward it on the drum, lower and nearer than
## upright, in a short arm's reach, and coming up as it's lifted by it)
const INTRO_FOLD := 0.7
static var INTRO_TAKE_AT := CharacterRig.bail_top(INTRO_FOLD)
## (the hand held up, its lamp hung so from it that the glass is where
## the old lamp's was, by its knob LAMP_KNOB up it)
const LAMP_KNOB := 0.29
## (the hand brought in this far over the bail, then down onto it)
const INTRO_OVER := 0.15
const INTRO_HOLD := Vector3(0.05, 1.05, 0.34)
## (the turn's pace, 1/s, against TURN_RATE's; the close camera behind
## its left shoulder, where the reaching arm shows: aside, above the head,
## behind (m))
const INTRO_TURN_RATE := 3.2
const INTRO_CAMERA := Vector3(1.1, 0.45, 1.5)
const INTRO_CAMERA_LIGHT := Vector3(-1.2, 0.3, 1.0)


## User request (phones were slow): on a phone, lighter - one pass of the
## moon's shadows, none from the lamp, no glow, the 3D drawn at
## LOW_SCALE of the screen's resolution (the buttons stay sharp).
static func low_end() -> bool:
	if quality != "":
		return quality == "low"
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") \
		or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())

var main: Node2D
var player: Player
var camera: Camera3D
var rig: CharacterRig
var pivot: Node3D
var built := false
var _env: Environment
var _moon: DirectionalLight3D
var _visual: PlayerVisual
var _lamp: OmniLight3D
var _beam: SpotLight3D
var _float: Node3D
var _float_body: MeshInstance3D
var _line: MeshInstance3D
var _guide: MeshInstance3D
var _guide_label: Label3D
## The eye items in 3D (user report: their effect and their guide never
## showed): the guide's name and how far; the 'true eye' over the head -
## the 2D one drawn again into a small view of its own, shown as a
## picture over the character (_sync_true_eye).
var _eye_label: Label3D
var _eye_view: SubViewport
var _eye_sprite: Sprite3D
var _eye_of := 0
var _ring: MeshInstance3D
## 2D picture -> its stand-in; 2D light -> its 3D light.
var _sprites := {}
var _lights := {}
## New nodes to look at next frame.
var _pending: Array = []
var _walk: Array = []  # [Rect2 (2D), deck height(, a bridge's deck: _bridge)]
var _raised: Array = []
var _flip_rocks := {}
## User request: the glow mushrooms (GlowMushroom) - each its model, its
## glow's material and its little light: {node: [Node3D, material, light]}.
var _mushrooms := {}
## The oxygen algae's tufts: {node: Node3D}.
var _plants := {}
## The frost flowers' looks: {node: [holder, ground material, light, shards]}.
var _frosts := {}
## The glow mushroom rubbed over the traveller (Player.glow_strength()): its
## light, the crumbs falling from the hands, the faint motes off the body.
var _glow_light: OmniLight3D
var _crumbs: CPUParticles3D
var _motes: CPUParticles3D
const MUSHROOM_MODEL := "res://assets/models/items/glow_mushroom.glb"
## (the model's own 0.34 m made bigger to read from the camera; its light's
## reach, m)
const MUSHROOM_SCALE := 1.35
const MUSHROOM_LIGHT := 1.5
var _trees := []  # [MapTree, MeshInstance3D]
var _clip := ""
var _yaw := PI
var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _fade_mats: Array[StandardMaterial3D] = []
var _models := {}
var _low := false
var _scaled := false
var _dist := CAMERA_DISTANCE
## The opening (INTRO): its time (-1 once over), whether it's shown yet
## (the loading screen gone), whether the lamp's in hand yet, the lamp on
## the drum meanwhile, the drum, the way the traveller faced at first.
var _intro_t := -1.0
var _intro_shown := false
## User report: the opening stuttered, and the first bite of a run hitched. Behind the loading
## cover (main.gd waits for warmed()) the world is looked at once every way the run will look at
## it - the play view, the opening's close one, round about - and a fight's effects are played
## once out of sight (a splash, its ring, a leaping fish, a burst, a word), and the waters' fish
## made: every shader built, every model in hand, before the first frame that's seen.
const WARM_POSES := 9
const WARM_HOLD := 2
var _warm_step := -1
var _warm_species: Array = []
## (kept so they stay loaded)
var _warm_skins: Array = []
var _intro_grabbed := true
var _intro_lamp: Node3D
var _lamp_drum: Node3D
var _lamp_drum_top := 0.0
var _intro_ahead := Vector3.FORWARD
var _intro_bail := Vector3.ZERO
## (what's still between the fingers and the bail once the arm's reached -
## gathered frame on frame into the hand's aim, so a long hand, the cat's,
## gets there too)
var _intro_fix := Vector3.ZERO
## (how far the fingers are from it, as posed - measured once the arm's
## been brought to it: _hold_rod)
var _intro_gap := INF
## (the screen's buttons and bars put away for the close-up)
var _intro_hidden: Array = []
var _dodge := 0.0
var _dodge_at := Vector3.ZERO
var _blocked: Array = []
var _ik: TwoBoneIK3D
var _ik_target: Marker3D
var _ik_pole: Marker3D
var _arm_len := 0.5
var _hand_bone := -1
var _shoulder_bone := -1
var _rod_up := 0.3
var _rod_on := 0.0
## User request: the rod on the back while walking (1), in both hands to
## fish (0); the lamp and the off hand's thing in hand (1) or at the hips;
## the left hand let go of the rod (1).
var _stow := 1.0
var _lamp_in := 1.0
var _centred := 0.0
## (how much of the rod's angle the centred arm follows: a little holding,
## most of it on the strike so the arms come up with the rod)
var _arm_follow := 0.4
var _off_in := 1.0
## The oxygenated fish box (the off hand's, when it's that): 1 hanging from
## the hand, 0 set down on the ground beside the traveller (while fishing).
var _oxy_in := 1.0
const OXY_REST := 2.0
var _oxy_still := OXY_REST
## Its model's size in the game (the user's 0.35 m cooler, a little smaller
## for the traveller's size) and where its grip is (m up from its base).
const OXY_BOX_SCALE := 0.85
const OXY_BOX_GRIP := 0.443
var _left_free := 0.0
var _left_ik: TwoBoneIK3D
## (the opening's take: the left wrist straight, the hand on along the
## arm - a long hand, the cat's, held bent down, kept its fingers off the
## bail on the drum)
var _wrist: StraightWrist
var _left_target: Marker3D
var _left_pole: Marker3D
var _crank := 0.0
var _offhand: Node3D
var _offhand_id := ""
var _tool := Lantern.Tool.LAMP
## User request: the light carried sways as it's walked - the lamp swinging
## in the hand or from the belt, the flashlight bobbing with the arm - and
## its light with it. The lamp at the hip: a damped pendulum of its own
## (as CharacterRig's in the hand), pushed by the hips' moves and the
## stride (GAIT_SWING: radians of push at a full walk, across and along).
const GAIT_SWING := Vector2(0.16, 0.07)
const LIGHT_SWAY := 1.3
var _hip_swing := Vector2.ZERO
var _hip_swing_vel := Vector2.ZERO
var _hip_last := Vector3.ZERO
var _hip_vel := Vector3.ZERO
## 2D pictures shown by models here instead (the start camp's).
var _replaced := {}


## User decision: the game is 3D from now on - every run (free runs, the
## campaign's levels, the tutorial) is the lakeside forest shown here; the
## 2D world under it holds the rules only, its pictures gone.
static func wants(_theme := "") -> bool:
	return true


static func to3(p: Vector2, y := 0.0) -> Vector3:
	return Vector3(p.x / PX, y, p.y / PX)


static func to2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z) * PX


## Where on the screen a point of the 2D world is - in 3D when the run is
## shown in 3D (the screen's buttons over the things they're for), else
## the 2D camera's.
static func screen_point(vp: Viewport, world: Vector2, lift := 0.0) -> Vector2:
	if active == null or not is_instance_valid(active) or active.camera == null:
		return vp.get_canvas_transform() * world
	return active.camera.unproject_position(to3(world, active.ground_y(world) + lift))


## Is the 2D world point `world` behind the 3D camera (its screen point then meaningless)?
static func behind_camera(world: Vector2) -> bool:
	if active == null or not is_instance_valid(active) or active.camera == null:
		return false
	return active.camera.is_position_behind(to3(world, active.ground_y(world)))


## The 2D world point under the mouse (the ground it points at).
static func mouse_world(vp: Viewport, fallback: Vector2) -> Vector2:
	if active == null or not is_instance_valid(active) or active.camera == null:
		return fallback
	var m := vp.get_mouse_position()
	var from := active.camera.project_ray_origin(m)
	var dir := active.camera.project_ray_normal(m)
	if dir.y > -0.001:
		return fallback
	return to2(from + dir * ((LAND_Y - from.y) / dir.y))


static func attach(to: Node2D) -> RunView3D:
	var view := RunView3D.new()
	view.name = "RunView3D"
	view.main = to
	to.add_child(view)
	return view


## The snowy map (MapGenerator's "snow_pine"): the pines and rocks whitened, the ground white, ice
## round the water's edge, snow falling, the night a little paler and colder.
var _snow := false
## The autumn wood (MapGenerator's "autumn"): its own trees (MapTree.THEME_KINDS), its leaf litter
## and dry grass, a warmer haze, leaves falling (_leaf_fall).
var _autumn := false
## The desert (MapGenerator's "desert" - user request: water like an oasis, the oasis meeting the
## desert well, few animals, prints in the sand, blown sand): dunes rising away from the water
## (_dune), the pool ringed with damp sand and green that thins out into the dunes (_ground's
## paint), its own palms and dry shrubs, a dinosaur's bones half buried.
var _desert := false
## The seaside (MapGenerator's "coast" - user request: the sea along one side of the map, any side;
## a sand beach, cliffs, the sea, the waves; crabs and gulls, none of the forest's animals): one sea
## surface out past the map's edge (_sea_surface - the sea zones' depth all in one, WaterZone's
## sea_backing behind them), the seabed shelving away under it; the beach - its wet edge, the dry sand,
## a low dune with the grass on it and the grass behind (_coast_ground).
var _coast := false
## The sea cliff (MapGenerator's "coast_cliff" - user feedback: a beach and a sea cliff are two
## kinds of coast that don't meet, made apart): the land high over the sea, a grassy top falling
## sheer into the water (_cliff_ground), the cliff's rock face all along it (_cliff_face), the
## surf at its foot; no beach, no waves running up.
var _cliff := false
## User request (the ruined human world - MapGenerator's "city"): its buildings (CityBuild) and
## their shared material (its see-through kept round the traveller each frame).
var _city := false
## User request (the human world's countryside, and its other villages): its farms - FarmBuild.
var _farm := false
## User request (the adobe village - "換成土屋主題"): a village in dry land - its green (the meadow paint,
## its grass blades) only by the water, as the oasis's, the rest sand ("oasis_meadow").
var _dry_farm := false
var _ruin_mat: ShaderMaterial
## (the coast: the sea's depth (px, + out in the water) at each of the ground grid's points - the sea
## surface's depth texture and where the edge's pines may stand)
var _sea_grid := PackedFloat32Array()
var _sea_zones: Array = []
## User request (a river across the map - MapGenerator._generate_river): its stretches (one water,
## _river_surface), and whether it's the city's canal (walled - _canal_walls).
var _river_zones: Array = []
var _canal := false
var _sea_rect := Rect2()
## (the ground's material: its snow's paleness follows the evening's light - _update_light)
var _ground_mat: ShaderMaterial
## The ground grid as made (_ground): [its corner (m), its size (cells), heights, paint (r path, g stone,
## b mud, a grass)] - where the grass grows (GrassField) and how high the ground is under it.
var _ground_grid: Array = []
## The footprints in the snow (the snowy map's).
var _tracks: SnowTracks
const SNOW_WHITE := Color(0.9, 0.94, 1.0)


const SNOW_SHADER := preload("res://shaders/snow_cover.gdshader")
var _snow_shader_2s: Shader


## `src` as a ShaderMaterial under snow (shaders/snow_cover.gdshader): the boughs get snow on their
## tops and a dusting all over, bark and rocks on their tops only. `fade` keeps the plain
## materials' fading close to the camera (the trees').
func _snowed(src: StandardMaterial3D, boughs: bool, fade := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if boughs or src.cull_mode == BaseMaterial3D.CULL_DISABLED:
		if _snow_shader_2s == null:
			_snow_shader_2s = Shader.new()
			_snow_shader_2s.code = SNOW_SHADER.code.replace("render_mode specular_schlick_ggx;", "render_mode specular_schlick_ggx, cull_disabled;")
		m.shader = _snow_shader_2s
	else:
		m.shader = SNOW_SHADER
	m.set_shader_parameter("albedo_tex", src.albedo_texture)
	m.set_shader_parameter("tint", src.albedo_color)
	m.set_shader_parameter("scissor", src.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR)
	m.set_shader_parameter("scissor_cut", src.alpha_scissor_threshold)
	m.set_shader_parameter("cover", 0.95 if boughs else 0.85)
	m.set_shader_parameter("dust", 0.3 if boughs else 0.0)
	if fade:
		m.set_shader_parameter("fade_min", FADE_NEAR)
		m.set_shader_parameter("fade_max", FADE_FAR)
		_fade_shaders.append(m)
	return m


var _fade_shaders: Array[ShaderMaterial] = []


func _ready() -> void:
	active = self
	_snow = MapGenerator.current_theme.begins_with("snow")
	_autumn = MapGenerator.current_theme.begins_with("autumn")
	_desert = MapGenerator.current_theme.begins_with("desert")
	_coast = MapGenerator.current_theme.begins_with("coast")
	_cliff = MapGenerator.current_theme.begins_with("coast_cliff")
	_city = MapGenerator.current_theme.begins_with("city")
	# (and the other villages laid out the same way - the Japanese, the English: a style with "farm")
	_farm = MapGenerator.spec().has("farm")
	_dry_farm = bool(MapGenerator.spec().get("oasis_meadow", false))
	Foliage.set_wind(Foliage.WIND)
	_rng.seed = 11
	player = main.get_node("Player")
	player.edge = EDGE
	_visual = player.get_node("Body")
	_environment()
	# The map's docks and boats come in a frame after it's made.
	for _i in 2:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	await _build()
	# (the map left before it was all built - its next level already on its way)
	if not is_inside_tree() or not built:
		return
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	if active == self:
		active = null
	if _scaled:
		get_viewport().scaling_3d_scale = 1.0


func _build() -> void:
	# The 2D world goes; the screen's own layers stay.
	main.visible = false
	for layer in main.find_children("*", "CanvasLayer", true, false):
		# (layers drawn in the 2D world's place - the fireflies, the 誘惑
		# throw's arc - would sit wrong over the 3D one)
		if (layer as CanvasLayer).follow_viewport_enabled:
			(layer as CanvasLayer).visible = false
	var t0 := Time.get_ticks_msec()
	if intro:
		# (the opening: stood at the lamp's drum, facing it)
		var station := main.get_node_or_null("FuelStation") as Node2D
		if station != null:
			player.global_position = station.global_position + FuelStation.INTRO_SPOT
			player.velocity = Vector2.ZERO
		# (turned a little to its right, the left shoulder - the hand that
		# takes the lamp - toward the drum)
		player.aim_dir = Vector2.UP.rotated(INTRO_TURN_IN)
	_ground()
	_water()
	_docks()
	var t1 := Time.get_ticks_msec()
	# (user report: the desert stalled as it came up - built in three goes, not one long frame, so
	# the loading screen's bar keeps moving between them)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var t1b := Time.get_ticks_msec()
	# (the small birds: in the trees and bushes, up when startled - Flock)
	# (none of the forest's birds by the sea - its gulls to come)
	if not _coast:
		_flock = Flock.new()
		_flock.name = "Flock"
		add_child(_flock)
		_flock.setup(self, map_style())
	_trees_and_rocks()
	# (user request: the human world's buildings old, the ruined city's rusted - the style's "aged")
	# (the map's own - a level may weather its style harder: 12-3, the Chinese town in ruins)
	CityBuild.aged = MapGenerator.spec().get("aged", {})
	if _city:
		_ruin_mat = CityBuild.build(self, get_tree().get_nodes_in_group("ruins"), land_y)
		CityBuild.props(self, get_tree().get_nodes_in_group("street_props"), land_y)
		var sky: Array = MapGenerator.spec().get("ruins", {}).get("skyline", [])
		CityBuild.skyline(self, sky, _map_rect(), land_y, _rng,
			func(p: Vector2) -> bool: return _river_zones.is_empty() or _depth(p, _river_zones) < -RIVER_TREES_BACK * 2.0)
		_ruin_mat.set_shader_parameter("fade_min", FADE_NEAR)
		_ruin_mat.set_shader_parameter("fade_max", FADE_FAR)
	if _farm:
		# (the farmhouses and barns as the city's buildings are shown - seen through round the
		# traveller; what stands about, the fences and the crops: FarmBuild)
		_ruin_mat = CityBuild.build(self, get_tree().get_nodes_in_group("ruins"), land_y)
		FarmBuild.props(self, get_tree().get_nodes_in_group("street_props"), land_y)
		FarmBuild.fences(self, get_tree().get_nodes_in_group("fences"), land_y)
		FarmBuild.crops(self, get_tree().get_nodes_in_group("farm_fields"), land_y, low_end())
		# (user request, the walls with a purpose: the rice fields' ridges)
		FarmBuild.ridges(self, get_tree().get_nodes_in_group("farm_fields"), land_y)
		_ruin_mat.set_shader_parameter("fade_min", FADE_NEAR)
		_ruin_mat.set_shader_parameter("fade_max", FADE_FAR)
	if _cliff:
		_cliff_face()
	_start_camp()
	_landmarks()
	_cover()
	_surf_things()
	var t2 := Time.get_ticks_msec()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var t2b := Time.get_ticks_msec()
	_character()
	_build_glow()
	_line_and_float()
	_fireflies()
	if _autumn:
		_leaf_fall()
	_lay_leaves()
	_lay_grass()
	# (user request: the weathers seen - rain, thick fog, sandstorm, sea fog: Weather3D)
	_weather3d = Weather3D.new()
	_weather3d.name = "Weather3D"
	add_child(_weather3d)
	_weather3d.setup(MapGenerator.current_theme, low_end())
	if _snow:
		_snowfall()
		_weather3d.snow = _snow_fx
		_tracks = SnowTracks.new()
		_tracks.character = rig.character if rig != null else Profile.character
		add_child(_tracks)
	if _desert:
		# (prints in the sand - the sand's own: SnowTracks.sand - and the blown sand)
		_sand = SandDrift.new()
		_sand.name = "SandDrift"
		_sand.ground = _ground_at
		_sand.water_y = WATER_Y
		if low_end():
			_sand.count = SandDrift.STREAKS / 2
			_sand.puffs = SandDrift.PUFFS / 2
		add_child(_sand)
		_sand.setup(to3(player.global_position, ground_y(player.global_position)))
		_tracks = SnowTracks.new()
		_tracks.sand = true
		_tracks.wet = _wet_sand
		_tracks.character = rig.character if rig != null else Profile.character
		_tracks.printed.connect(_sand.kick)
		add_child(_tracks)
	if _coast and not _cliff:
		# (user report: no prints on the beach - the sand's, as the desert's: loose in the dry sand,
		# crisp and dark in the wet; and the waves wash away those they run over)
		_tracks = SnowTracks.new()
		_tracks.sand = true
		_tracks.wet = _beach_damp
		_tracks.washed = _beach_washed
		_tracks.character = rig.character if rig != null else Profile.character
		add_child(_tracks)
		# (user request: the feet and the sea's water as they really meet - each foot's step by how
		# deep the water is there and how fast it goes; the water over the feet)
		_wade = SurfWade.new()
		_wade.name = "SurfWade"
		_wade.ground_at = _ground_at
		_wade.shore_at = func(at: Vector3) -> float: return -_sea_at(to2(at))
		_wade.rig = rig
		_wade.body = pivot
		add_child(_wade)
		_wade.setup(_low)
		if _ground_mat != null:
			_wade.set_sea(_ground_mat.get_shader_parameter("sea_tex"), _ground_mat.get_shader_parameter("sea_box"), _ground_mat.get_shader_parameter("sea_range"))
		_tracks.landed.connect(_wade.landed)
		_tracks.lifted.connect(_wade.lifted)
	if _tracks == null:
		# (user request: wet feet's prints everywhere - grass, earth, a deck: SnowTracks.stain_only)
		_tracks = SnowTracks.new()
		_tracks.stain_only = true
		_tracks.character = rig.character if rig != null else Profile.character
		add_child(_tracks)
	_tracks.in_water = _foot_in_water
	_tracks.splashed.connect(_step_ripple)
	# (birds of prey circling high, their shadows wheeling: the desert's vultures, the others' hawk
	# or eagle)
	_sky_birds()
	_rest_2d_only(main)
	for n in main.get_children():
		_scan(n)
	print_verbose("RunView3D: land %d ms, props %d ms, the rest %d ms" % [t1 - t0, t2 - t1b, Time.get_ticks_msec() - t2b])
	player.cast_started.connect(func(at: Vector2, _t): _splash_ring(at))
	player.ability_triggered.connect(ability_fx)
	player.fight_event.connect(func(kind: String): if kind == "swipe_hit": _kick = 1.0)
	player.catch_success.connect(_show_landed)
	built = true
	if intro:
		_intro_t = 0.0
		_intro_grabbed = false


# ---------------------------------------------------------------- the land

func _zones() -> Array:
	return get_tree().get_nodes_in_group("water_zones")


## The map's own rect (2D px).
func _map_rect() -> Rect2:
	var cam: Camera2D = player.get_node("Camera2D")
	return Rect2(cam.limit_left, cam.limit_top, cam.limit_right - cam.limit_left, cam.limit_bottom - cam.limit_top)


## How deep under the shore `p` is (2D px, + in the water) - the deepest of
## the ponds near it.
func _depth(p: Vector2, zones: Array) -> float:
	var best := -1000.0
	for z in zones:
		var zone: WaterZone = z
		if not zone.has_meta("bounds"):
			continue
		var r: Rect2 = zone.get_meta("bounds")
		if not r.has_point(p):
			continue
		best = maxf(best, zone.depth(p))
	return best


func _height_at(depth: float) -> float:
	if depth > 0.0:
		return WATER_Y - 1.1 * smoothstep(0.0, 70.0, depth)
	return WATER_Y + (LAND_Y - WATER_Y) * smoothstep(0.0, 26.0, -depth)


## (for SnowTracks) the ground's height under a 3D point; whether it's open snow there - not a
## deck, the altar's stone or the water's edge.
func _ground_at(at: Vector3) -> float:
	return ground_y(to2(at))


## User request (wet feet - SnowTracks.in_water): a foot coming down in the water - within
## FOOT_WET px of a pond's edge (the bank there is at the water's own height; the traveller goes no
## further in), or where the sea's water is (a wave over the sand, or below the sea's line); never up
## on a deck or a bridge.
const FOOT_WET := 8.0


func _foot_in_water(at: Vector3) -> bool:
	var q := to2(at)
	if _on_walk(q):
		return false
	if _coast and not _cliff:
		return _beach_washed(at) or _sea_at(q) > 0.0
	return _depth(q, _zones()) > -FOOT_WET


## (a foot just came down in the water: a ripple round it - the beach's own wading does its own)
func _step_ripple(at: Vector3) -> void:
	if _wade != null:
		return
	_ring_at(Vector3(at.x, WATER_Y + 0.01, at.z))


func _open_snow(at: Vector3) -> bool:
	if _tracks != null and _tracks.stain_only:
		# (wet prints: anywhere up out of the water - a deck and a bridge too - but the altar's stone)
		var w := to2(at)
		for r in _raised:
			if (r[0] as Vector2).distance_to(w) < float(r[1]):
				return false
		return _on_walk(w) or ground_y(w) > WATER_Y + 0.02
	if _coast and not _cliff:
		# (the beach: on its sand - not its grass, a deck or the altar's stone - up out of the water)
		var q := to2(at)
		for r in _raised:
			if (r[0] as Vector2).distance_to(q) < float(r[1]):
				return false
		return not _on_walk(q) and _sea_at(q) < -2.0 and _paint_at(q).a < 0.45
	if _desert:
		# (the dunes stand above LAND_Y: open sand anywhere off the decks and the altar's stone, up
		# from the water)
		var p := to2(at)
		for r in _raised:
			if (r[0] as Vector2).distance_to(p) < float(r[1]):
				return false
		return not _on_walk(p) and ground_y(p) > WATER_Y + 0.07
	var gy := ground_y(to2(at))
	return gy < LAND_Y + 0.01 and gy > WATER_Y + 0.07


## The ground's height under `p` (2D): a deck's, else the land's.
func ground_y(p: Vector2) -> float:
	# (the altar stone - stepped up onto: [centre, radius px, top m])
	for r in _raised:
		if (r[0] as Vector2).distance_to(p) < float(r[1]):
			return LAND_Y + float(r[2])
	for w in _walk:
		if (w[0] as Rect2).has_point(p):
			# (a bridge's: up its arch - _bridge)
			return float(w[1]) + (_deck_rise(w[2], p) if w.size() > 2 else 0.0)
	if (_desert or _coast) and not _ground_grid.is_empty():
		# (the dunes - the desert's, the beach's: the ground as it was made - its grid - so who walks
		# them walks on them)
		return maxf(_grid_y(p.x / PX, p.y / PX), WATER_Y)
	if _canal:
		# (the canal's quay: flat to the wall)
		var dc := _depth(p, _river_zones)
		if dc > -CANAL_LIP and dc < 0.0:
			return LAND_Y
	return maxf(_height_at(_depth(p, _zones())), WATER_Y)


## Where a thing standing on the land at `p` (2D) stands: the land's height - up on a dune in the
## desert; LAND_Y everywhere else.
func land_y(p: Vector2) -> float:
	if (_desert or _coast) and not _ground_grid.is_empty():
		return maxf(_grid_y(p.x / PX, p.y / PX), LAND_Y)
	return LAND_Y


## The ground grid's height at (x, z) (m), between its corners.
func _grid_y(x: float, z: float) -> float:
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var heights: PackedFloat32Array = _ground_grid[2]
	var fx := clampf((x - lo.x) / CELL, 0.0, n.x - 1.001)
	var fz := clampf((z - lo.y) / CELL, 0.0, n.y - 1.001)
	var i := floori(fx)
	var j := floori(fz)
	var tx := fx - i
	var tz := fz - j
	return lerpf(lerpf(heights[j * n.x + i], heights[j * n.x + i + 1], tx),
		lerpf(heights[(j + 1) * n.x + i], heights[(j + 1) * n.x + i + 1], tx), tz)


## The desert's dunes. User request (the desert: like the picture - dunes, the oasis in a hollow
## among them): ridges square to the wind (Foliage.WIND_DIR), each crest wandering and rising and
## falling along its length, so they read as crescents; the windward slope long and gentle, the lee
## short and steep, DUNE_LEN m crest to crest. Flat by the water (DUNE_CLEAR, m from the shore -
## the oasis sits in the hollow) and round the camp, the altar, the way out and the big ghost's
## cage (_dune_clear); past the map's edge they rise taller (DUNE_EDGE_H), its frame.
const DUNE_H := 1.6
const DUNE_EDGE_H := 4.5
const DUNE_LEN := 17.0
const DUNE_CLEAR := Vector2(7.0, 17.0)
## (round each of these - [2D centre, px] - the ground flat, easing into the dunes over 8 m)
var _dune_clear: Array = []
## The dinosaur bones' 3D models (_trees_and_rocks).
var _fossil_models: Array = []
var _dune_noise: FastNoiseLite


func _dune(p: Vector2, depth: float, out: float) -> float:
	if _dune_noise == null:
		_dune_noise = FastNoiseLite.new()
		_dune_noise.seed = 17
		_dune_noise.frequency = 0.05
		for name in ["FuelStation", "Altar", "EscapePoint", "GhostCage"]:
			var spot := main.get_node_or_null(name) as Node2D
			if spot != null:
				_dune_clear.append([spot.global_position, 260.0 if name == "FuelStation" else 160.0])
		# (the big skeletons lie on flat sand - their drifts too)
		for bones in get_tree().get_nodes_in_group("fossils"):
			var f := bones as Fossil
			if f.big():
				_dune_clear.append([f.global_position, maxf(f.reach(), f.sand_reach_px()) + 30.0])
	# (how much of a dune it may have here first: none by the water, round the clear places and on
	# the decks - and then nothing more to work out, inside the map; the load's dearest part)
	var k := smoothstep(DUNE_CLEAR.x, DUNE_CLEAR.y, -depth / PX)
	if k > 0.0:
		for c in _dune_clear:
			var r: float = c[1]
			k *= smoothstep(r, r + 8.0 * PX, (c[0] as Vector2).distance_to(p))
			if k <= 0.0:
				break
	if k > 0.0:
		for wk in _walk:
			var box: Rect2 = (wk[0] as Rect2).grow(4.0 * PX)
			if box.has_point(p):
				k = 0.0
				break
	# (past the map's edge the dunes tall, a wall of sand)
	var edge := smoothstep(0.0, MARGIN * 0.6, out)
	if k <= 0.0 and edge <= 0.0:
		return 0.0
	var nz := _dune_noise
	var m := p / PX
	var w := Foliage.WIND_DIR.normalized()
	var u := m.dot(w)
	var v := m.dot(w.orthogonal())
	u += nz.get_noise_2d(v * 1.2, u * 0.3) * 6.0
	var t := fposmod(u / DUNE_LEN + nz.get_noise_2d(v * 0.5 + 100.0, 3.0) * 0.7, 1.0)
	var prof := smoothstep(0.0, 0.76, t) if t < 0.76 else 1.0 - smoothstep(0.76, 1.0, t)
	var amp := clampf(0.55 + nz.get_noise_2d(v * 0.45, u * 0.12 + 50.0) * 0.9, 0.15, 1.0)
	var h := prof * amp * DUNE_H
	return lerpf(h * k, (0.35 + 0.65 * prof) * DUNE_EDGE_H * (0.7 + 0.3 * amp), edge)


## The desert's ground paint `shore` px up from the water at (x, z) m: user request - the oasis
## meeting the desert well. From the water out: damp dark sand (b - the "mud" slot, wet_sand), the
## oasis's green on it (a - the "forest" slot, oasis_grass) thick near the water, then broken into
## patches and tongues that thin out into the dry dune sand (the "grass" slot, dune_sand) - its edge
## wandering, never a ring drawn round the pool.
const OASIS_WET := 44.0
const OASIS_GREEN := Vector2(50.0, 230.0)


## (this far up from the water (px) neither the damp nor the green reaches, however the noise
## falls; user request - no green out in the desert: none of the green's stray patches there, only
## sand)
const OASIS_FAR := 320.0
const OASIS_STRAY := 0.0


func _oasis_paint(shore: float, x: float, z: float, noise: FastNoiseLite) -> Color:
	if shore > OASIS_FAR:
		# (the same sums as below with the damp and the near green at nothing - one noise, not five)
		var stray := noise.get_noise_2d(x * 2.6 + 11.0, z * 2.6) * 0.5 + 0.5
		return Color(0.5, 0.0, 0.0, smoothstep(0.62, 0.72, stray) * OASIS_STRAY)
	var wob := noise.get_noise_2d(x, z)
	var wob2 := noise.get_noise_2d(x * 0.35 + 70.0, z * 0.35)
	var wet := 1.0 - smoothstep(0.0, OASIS_WET + wob * 24.0, shore)
	# (how far the green reaches here: further in some directions than others)
	var reach := OASIS_GREEN.y * (0.7 + 0.5 * wob2)
	var near := 1.0 - smoothstep(OASIS_GREEN.x, reach, shore + noise.get_noise_2d(x * 2.3, z * 2.3 + 9.0) * 40.0)
	# (patches - clumps of green with sand between, more sand toward the edge: a clump stands out on
	# the sand past where the green has thinned, rather than one ring drawn round the pool)
	var patch := noise.get_noise_2d(x * 2.6 + 11.0, z * 2.6) * 0.5 + 0.5
	var green := smoothstep(0.62 - 0.5 * near, 0.72 - 0.5 * near, patch) * smoothstep(0.0, 0.25, near + 0.08)
	green = maxf(green, smoothstep(0.55, 0.9, near))
	# (the very edge of the water bare and wet, the green from a step or so up the bank)
	green *= smoothstep(4.0, 22.0, shore)
	return Color(0.5, 0.0, wet * (1.0 - green * 0.6), green)


## The dunes' faces in the ground's paint (its r - no paths in the desert; GROUND_SHADER's
## `dunes`): the steep lee slopes, falling away downwind, darker; the long windward slopes up to the
## crests a little lighter - so the dunes read even in the night's faint light.
func _dune_shade(heights: PackedFloat32Array, colors: PackedColorArray, n: Vector2i) -> void:
	var w := Foliage.WIND_DIR.normalized()
	for j in n.y:
		for i in n.x:
			var ia := clampi(i + roundi(w.x), 0, n.x - 1)
			var ja := clampi(j + roundi(w.y), 0, n.y - 1)
			var ib := clampi(i - roundi(w.x), 0, n.x - 1)
			var jb := clampi(j - roundi(w.y), 0, n.y - 1)
			var rise := (heights[ja * n.x + ia] - heights[jb * n.x + ib]) / (2.0 * CELL)
			var c := colors[j * n.x + i]
			c.r = clampf(0.5 + rise * 1.6, 0.0, 1.0)
			colors[j * n.x + i] = c


## The sand drifted over the bones (user request: each skeleton covered by the sand to its own depth
## each game - Fossil.drift): each drift's heap added to the ground round it, sand there (no cracked
## clay on it).
func _drifts(lo: Vector2, n: Vector2i, heights: PackedFloat32Array, colors: PackedColorArray) -> void:
	for bones in get_tree().get_nodes_in_group("fossils"):
		var f := bones as Fossil
		var reach := f.sand_reach_px()
		if reach <= 0.0:
			continue
		var c := f.drift_centre()
		var r := (reach - c.distance_to(f.global_position)) / PX
		var i0 := clampi(floori((c.x / PX - r - lo.x) / CELL), 0, n.x - 1)
		var i1 := clampi(ceili((c.x / PX + r - lo.x) / CELL), 0, n.x - 1)
		var j0 := clampi(floori((c.y / PX - r - lo.y) / CELL), 0, n.y - 1)
		var j1 := clampi(ceili((c.y / PX + r - lo.y) / CELL), 0, n.y - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var heap := f.sand_at(Vector2(lo.x + i * CELL, lo.y + j * CELL) * PX)
				if heap <= 0.0:
					continue
				heights[j * n.x + i] += heap
				var paint := colors[j * n.x + i]
				paint.g *= 1.0 - smoothstep(0.02, 0.12, heap)
				colors[j * n.x + i] = paint


## How deep under the shore `p` is (2D px, + in the water) - the nearest pond's, however far (the
## desert's oasis ring and dunes reach further out than _depth's bounds).
func _shore_depth(p: Vector2, zones: Array) -> float:
	var best := -1e6
	for z in zones:
		var zone := z as WaterZone
		# (a pond whose every lobe is far: past what the dunes and the green care about - skipped,
		# the dear part being its shore's wander)
		if not zone.has_meta("reach"):
			var reach := 0.0
			for l in zone.world_lobes():
				reach = maxf(reach, (Vector2(l.x, l.y) - zone.global_position).length() + l.z)
			zone.set_meta("reach", reach + WaterZone.WARP_AMP_A + WaterZone.WARP_AMP_B)
		if p.distance_to(zone.global_position) - float(zone.get_meta("reach")) > SHORE_FAR:
			continue
		best = maxf(best, zone.depth(p))
	return best


## (a river through the land's frame past the map's edge: the frame's rise starts this far (px)
## from its bank; the canal's: the land flat to its wall this far out (px), the water this deep (m)
## at once under it, its quay paved this far out (px))
const RIVER_VALLEY := 220.0
const CANAL_LIP := 30.0
const CANAL_DROP := 0.6
const CANAL_PAVE := 70.0
## (past this far from a pond (px) its shore makes no difference to the desert's ground)
const SHORE_FAR := DUNE_CLEAR.y * 27.108 + 40.0
## (_ground: the shore's distance worked out every this many cells, read between; within this
## far of the water (px) worked out at each)
const SHORE_STEP := 2
const SHORE_EXACT := OASIS_FAR + 40.0


## The coast's sea: how deep (px, + out in the water) at `p` (2D) - the deepest of its zones' (each
## its lobes' smooth union, as WaterZone.depth works it out) and the open sea's behind them
## (WaterZone.sea_backing), the shore's wander added once; zones further than COAST_FAR off
## skipped (so a long way inland it says only that it's far).
const COAST_FAR := 700.0


func _sea_depth(p: Vector2) -> float:
	var best := -1e6
	# (the open sea only past the map's edge - on the map the zones are the sea, as the game has it:
	# near the camp they draw back, a bay, where the open sea's circle doesn't)
	if not WaterZone.sea_backing.is_empty():
		var side := MapGenerator.sea_side
		var rect := _sea_rect
		var past := (p.x - rect.end.x if side.x > 0.0 else rect.position.x - p.x) if side.x != 0.0 \
			else (p.y - rect.end.y if side.y > 0.0 else rect.position.y - p.y)
		for b in WaterZone.sea_backing:
			best = maxf(best, minf(b.z - p.distance_to(Vector2(b.x, b.y)), past * 4.0))
	for z in _sea_zones:
		var zone := z as WaterZone
		var c := zone.global_position
		if p.distance_to(c) - zone.radius > COAST_FAR:
			continue
		var d := -1e6
		for l in zone.lobes:
			d = WaterZone._smax(d, l.z - (c + Vector2(l.x, l.y)).distance_to(p), WaterZone.SHORE_BLEND)
		best = maxf(best, d)
	return best + WaterZone.shore_warp(p)


## The beach, from the water up (user request: the seaside - its sand beach): the seabed shelving
## away under the sea (COAST_SHELF: m down over px out - shallow a long way, so the sea's edge is
## pale over the sand); up out of the water the sand's face to the land's height (COAST_FACE px);
## the dry sand on up to a low dune with the grass on it - the beach COAST_BEACH px wide, wider and
## narrower along the shore; the dune COAST_DUNE m at its crest, and behind it the land.
const COAST_SHELF := Vector2(1.6, 340.0)
const COAST_FACE := 70.0
const COAST_BEACH := Vector2(250.0, 380.0)
const COAST_DUNE := 0.42
## (the pebbles' band)
const COAST_PEBBLES := Vector2(8.0, 110.0)
## (_ground: the sea's depth worked out exactly at each point this near the water's edge (px))
const COAST_EXACT := 140.0


## [the ground's height (m), its paint] `shore` px up from the sea at (x, z) m (2D `p`); `out` m past
## the map's edge. Paint: b the wet sand (the "mud" slot), a the grass (the "forest" slot - the
## dry sand the "grass" slot under it), g the pebbles.
func _coast_ground(p: Vector2, shore: float, x: float, z: float, out: float, noise: FastNoiseLite) -> Array:
	var wob := noise.get_noise_2d(x * 0.9, z * 0.9)
	var wide := noise.get_noise_2d(x * 0.12 + 200.0, z * 0.12) * 0.5 + 0.5
	var beach := lerpf(COAST_BEACH.x, COAST_BEACH.y, wide) + wob * 30.0
	var y := 0.0
	# (through the water's surface at a slant, not along it - a ground near level with the water
	# there meets it in a ragged line)
	if shore < 0.0:
		var d := -shore
		var t := 1.0 - clampf(d / 40.0, 0.0, 1.0)
		y = WATER_Y - 0.2 * (1.0 - t * t) - (COAST_SHELF.x - 0.2) * smoothstep(20.0, COAST_SHELF.y, d)
	else:
		var t := 1.0 - clampf(shore / COAST_FACE, 0.0, 1.0)
		y = WATER_Y + (LAND_Y - WATER_Y) * (1.0 - t * t)
		# (the dune: up over the beach's last stretch to its crest, down behind it to the land;
		# lower and higher along the shore; flat round the camp, the altar, the way out, the cage)
		var amp := clampf(0.6 + noise.get_noise_2d(x * 0.2 + 90.0, z * 0.2) * 0.8, 0.2, 1.0)
		var rise := smoothstep(beach - 130.0, beach + 10.0, shore) * (1.0 - smoothstep(beach + 30.0, beach + 230.0, shore))
		if rise > 0.0:
			rise *= _flat_k(p)
		y += COAST_DUNE * amp * rise
	# (the paint: wet only under the water - up the sand the waves wet it themselves, as far as each
	# runs (SurfWetness); the grass from the dune back - its edge wandering in and out, and before
	# it clumps of grass out on the sand, more of them nearer the edge)
	var wet := 1.0 - smoothstep(-Surf.LOW - 6.0, -Surf.LOW + 2.0, shore)
	var edge := beach + noise.get_noise_2d(x * 0.3 + 60.0, z * 0.3) * 90.0 + noise.get_noise_2d(x * 1.1, z * 1.1 + 9.0) * 35.0
	var grass := smoothstep(edge - 20.0, edge + 60.0, shore)
	var before := smoothstep(edge - 170.0, edge, shore)
	if before > 0.0 and grass < 1.0:
		var patch := noise.get_noise_2d(x * 3.2 + 31.0, z * 3.2) * 0.5 + 0.5
		var cut := lerpf(0.82, 0.5, before)
		grass = maxf(grass, smoothstep(cut, cut + 0.1, patch) * smoothstep(0.0, 0.2, before))
	# (past the map's edge inland the grass, where the edge's pines stand)
	grass = maxf(grass, smoothstep(0.0, 4.0, out) * smoothstep(beach, beach + 120.0, shore))
	var stones := smoothstep(0.58, 0.74, noise.get_noise_2d(x * 0.7 + 500.0, z * 0.7) * 0.5 + 0.5) \
		* smoothstep(COAST_PEBBLES.x, COAST_PEBBLES.x + 20.0, shore) * (1.0 - smoothstep(COAST_PEBBLES.y - 40.0, COAST_PEBBLES.y, shore))
	return [y, Color(0.0, stones * 0.85, wet * (1.0 - stones * 0.5), grass * (1.0 - wet))]


## The sea cliff (user request: a coast of its own, the cliff - not the beach): `shore` px up from the
## sea at (x, z) m - [the ground's height (m), its paint]. Its top CLIFF_TOP m over the sea (higher
## and lower along it), flat for CLIFF_FLAT px back from the edge, easing down to the land's height
## over CLIFF_SLOPE px; at the edge it falls sheer, a little out under the water, to the deep water
## at its foot. Paint: the grass of the top (a - the "forest" slot), bare earth in patches (the
## "grass" slot), rock at the edge and outcrops near it (g - the stone slot), rock under the sea.
const CLIFF_TOP := 2.7
const CLIFF_FLAT := 300.0
const CLIFF_SLOPE := 420.0
## (the drop: from this far out under the water (px) to this)
const CLIFF_DROP := Vector2(12.0, 20.0)


func _cliff_top(x: float, z: float, noise: FastNoiseLite) -> float:
	return CLIFF_TOP + 0.45 * noise.get_noise_2d(x * 0.11 + 400.0, z * 0.11)


func _cliff_ground(p: Vector2, shore: float, x: float, z: float, out: float, noise: FastNoiseLite) -> Array:
	var top := _cliff_top(x, z, noise)
	var y := 0.0
	if shore < 0.0:
		var d := -shore
		var deep := WATER_Y - 1.5 - 1.0 * smoothstep(0.0, 260.0, d)
		y = lerpf(top, deep, smoothstep(CLIFF_DROP.x, CLIFF_DROP.y, d))
	else:
		var rise := 1.0 - smoothstep(CLIFF_FLAT, CLIFF_FLAT + CLIFF_SLOPE, shore)
		y = LAND_Y + (top - LAND_Y) * rise
	var wob := noise.get_noise_2d(x * 0.9, z * 0.9)
	# (the bare rock at the edge: a wide shelf of it here, a narrow rim there)
	var rim := 0.5 + 0.5 * noise.get_noise_2d(x * 0.12 + 520.0, z * 0.12)
	var rock := 1.0 - smoothstep(8.0, 22.0 + 75.0 * rim + wob * 22.0, shore)
	var crop := smoothstep(0.62, 0.78, noise.get_noise_2d(x * 0.5 + 900.0, z * 0.5) * 0.5 + 0.5) * (1.0 - smoothstep(80.0, 220.0, shore))
	rock = maxf(rock, crop * 0.85)
	var bare := smoothstep(0.55, 0.75, noise.get_noise_2d(x * 0.8 + 300.0, z * 0.8) * 0.5 + 0.5) * 0.8
	var grass := (1.0 - bare) * (1.0 - rock)
	# (user request: from the grass to the bare rock at the edge, a band of wind-cut grass between -
	# thin and patchy, on stony soil - no tidy line between them)
	var exposed := 1.0 - smoothstep(40.0, 150.0 + wob * 50.0, shore)
	var patch := smoothstep(0.35, 0.7, noise.get_noise_2d(x * 1.9 + 50.0, z * 1.9) * 0.5 + 0.5)
	var soil := exposed * (1.0 - rock) * (0.3 + 0.6 * patch)
	grass *= 1.0 - soil
	return [y, Color(soil * 0.7, maxf(rock, soil * 0.35), 0.0, grass)]


## The sea cliff's face: one wall of rock all along the coast at its edge - out past the map's ends
## as far as the ground goes - from a lip of rock over the top's grass sheer down under the sea: rough
## (CLIFF_ROUGH m in and out), its strata standing out, leaning out a little toward its foot (so the
## ground's own drop is always behind it), dark and wet where the waves wash it; the cliff rock's
## picture on it (tools/make_coast_props.py's). Before it, every so often, a block fallen from it
## (the cliff pieces) at its foot. Only to see: the edge is the water's (the player stops at it).
const CLIFF_FACE := ["coast_cliff_a", "coast_cliff_b", "coast_cliff_c"]
## (how far out past the water's edge the wall stands (px), its columns' spacing along (m); its lip's
## reach in over the grass (m); how far it leans out per m down; its roughness (m))
const CLIFF_AT := 12.0
const CLIFF_STEP := 0.5
const CLIFF_LIP := 0.75
const CLIFF_LEAN := 0.26
const CLIFF_ROUGH := 0.32
## (its rows, top to foot, as shares of its height - from the top's grass to CLIFF_FOOT under the sea)
const CLIFF_ROWS := [0.0, 0.025, 0.06, 0.1, 0.15, 0.21, 0.27, 0.34, 0.41, 0.48, 0.53, 0.57, 0.61, 0.66, 0.72, 0.79, 0.87, 1.0]
## User request (the sea cliff's shape - not the ground's outline pulled down into a slab): its large
## shape along the coast, each stretch its own (CLIFF_BIG: how fast it changes along it, per m, in the
## noise's own scale): a shoulder of rock standing out (CLIFF_SHOULDER m), a gully cut back into it
## (CLIFF_GULLY m) - both below its lip, so its top edge stays where the walking stops; here and there
## a shelf part way down where a piece has fallen away (CLIFF_SHELF: from and to, as shares of its
## height; the face below it standing CLIFF_SHELF_OUT m further out); its foot worn back by the sea
## (CLIFF_NOTCH m, at the waterline); its beds of rock, CLIFF_BEDS a m, dipping CLIFF_DIP along it,
## each standing out CLIFF_BED_OUT m over the next - the same way all along.
const CLIFF_BIG := 0.19
const CLIFF_SHOULDER := 0.55
const CLIFF_GULLY := 0.45
const CLIFF_SHELF := Vector2(0.27, 0.41)
const CLIFF_SHELF_OUT := 0.4
const CLIFF_NOTCH := 0.32
const CLIFF_BEDS := 1.8
const CLIFF_DIP := 0.06
const CLIFF_BED_OUT := 0.11
## (where a stretch of wall ends - not a closed loop - it sinks into the ground over this many m)
const CLIFF_END := 3.0
const CLIFF_FOOT := WATER_Y - 2.2
## (a fallen block every this many m along, give or take)
const CLIFF_BLOCKS := 9.0
const CLIFF_SHADE := Color(0.58, 0.6, 0.64)
var _cliff_rocks: Array = []
var _cliff_wall: Array = []
## (the sea's edge along the cliff: [its points (2D), their ways out to sea] a line)
var _cliff_edges: Array = []
## (the wall's foot where the sea meets it, a column every CLIFF_STEP m: [3D point, way out to sea])
var _cliff_feet: Array = []


func _cliff_face() -> void:
	if _sea_grid.is_empty():
		return
	var found := _model_mesh(CLIFF_FACE[0])
	if found.is_empty():
		return
	var mat := ((found[0] as Mesh).surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
	mat.albedo_color = mat.albedo_color * CLIFF_SHADE
	mat.uv1_scale = Vector3.ONE * 0.42
	var noise := FastNoiseLite.new()
	noise.seed = _rng.randi()
	noise.frequency = 0.35
	# (the sea's edge, every CLIFF_STEP m along; its way out to sea at each point)
	_cliff_edges = _coast_lines()
	# (user request: at night the rock not one black mass - a faint cool light off the sea on it and a
	# little light at its edges; the lamp's warm light on what's near)
	mat.rim_enabled = true
	mat.rim = 0.25
	mat.rim_tint = 0.4
	for line in _cliff_edges:
		_cliff_line(line[0], line[1], noise, mat, line[2])
	_cliff_fill()
	_cliff_platform(mat)


## The cliff along one line of the sea's edge (`cols`, its ways out to sea `outs`).
func _cliff_line(cols: Array[Vector2], outs: Array[Vector2], noise: FastNoiseLite, mat: Material, closed := false) -> void:
	if cols.size() < 2:
		return
	var grid := _cliff_grid(cols, outs, noise, closed)
	# (in pieces of up to 40 columns, each its own mesh - drawn only where seen; its normals from
	# the whole wall's, so no seam between them)
	var start := 0
	while start < cols.size() - 1:
		var stop := mini(start + 40, cols.size() - 1)
		var mesh := _cliff_piece(grid, start, stop, outs)
		if mesh != null:
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.layers = 1 | CLIFF_LAYER
			add_child(mi)
			_cliff_wall.append(mi)
		start = stop
	# (the blocks fallen from it, at its foot)
	var along := 0.0
	var next := _rng.randf_range(0.4, 1.4) * CLIFF_BLOCKS
	for i in cols.size():
		along += CLIFF_STEP
		if along < next:
			continue
		along = 0.0
		next = _rng.randf_range(0.5, 1.5) * CLIFF_BLOCKS
		var piece := _model_mesh(CLIFF_FACE[_rng.randi() % CLIFF_FACE.size()])
		var side := outs[i]
		var top := _cliff_top_at(cols[i], side)
		var k := _rng.randf_range(0.45, 0.7)
		var mi := MeshInstance3D.new()
		mi.mesh = piece[0]
		mi.scale = Vector3(k, k * _rng.randf_range(0.8, 1.1), k)
		mi.rotation.y = _rng.randf() * TAU
		var drop := _rng.randf_range(1.3, 2.0)
		mi.position = to3(cols[i] + side * (CLIFF_AT + _rng.randf_range(0.9, 1.5) * PX), minf(top - drop, WATER_Y + 0.7) - float(piece[1]) * mi.scale.y)
		for sf in (piece[0] as Mesh).get_surface_count():
			mi.set_surface_override_material(sf, mat)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.layers = 1 | CLIFF_LAYER
		add_child(mi)
		_cliff_rocks.append(mi)


## User request (the sea cliff at night: its drop readable): a faint cool light as off the sea,
## from below and seaward, on the rock only (CLIFF_LAYER) - the face, its ledges and the rocks out
## in the water lit just enough to read against the dark; the lamp's warm light still the one near.
const CLIFF_LAYER := 1 << 9
const CLIFF_FILL := Color(0.55, 0.66, 0.85)
const CLIFF_FILL_ENERGY := 0.3


func _cliff_fill() -> void:
	var side := MapGenerator.sea_side if MapGenerator.sea_side != Vector2.ZERO else Vector2(0, 1)
	var fill := DirectionalLight3D.new()
	fill.name = "CliffFill"
	fill.light_color = CLIFF_FILL
	fill.light_energy = CLIFF_FILL_ENERGY
	fill.shadow_enabled = false
	fill.light_cull_mask = CLIFF_LAYER
	fill.light_specular = 0.2
	add_child(fill)
	# (travelling in from the sea and up - lighting what faces the sea, and the undersides)
	fill.look_at_from_position(Vector3.ZERO, Vector3(-side.x, 0.55, -side.y), Vector3.UP if absf(side.y) < 0.99 else Vector3.FORWARD)


## User request (the sea cliff: a way with a purpose): "the grass by the camp -> a gravel path -> a
## stretch along the cliff's edge -> the fishing platform at its tip". The tip: where the coast
## stands furthest out (most seaward of its own stretch, away from the map's ends). The path: worn
## bare earth ROUTE_W m wide either side, gravel at its margins, the grass thinned along it -
## from the camp, round to the edge some way along, then along it out to the tip, where a patch
## PLATFORM_R m across is worn bare by those who've stood there fishing.
const ROUTE_W := 0.85
const PLATFORM_R := 1.7
## (the platform's spot, 2D px - back from the tip's edge; the tip's own edge point; its way out)
var _cliff_tip := Vector2.INF
var _cliff_tip_edge := Vector2.INF
var _cliff_tip_out := Vector2.ZERO
var _cliff_route_pts: Array[Vector2] = []


func _cliff_route(colors: PackedColorArray) -> PackedColorArray:
	var side := MapGenerator.sea_side if MapGenerator.sea_side != Vector2.ZERO else Vector2(0, 1)
	var along := Vector2(-side.y, side.x).abs()
	var w := float(Player.WORLD_WIDTH)
	var h := float(Player.WORLD_HEIGHT)
	var length := w if side.y != 0.0 else h
	# (the edge every m along the coast, marched out to from the land's side)
	var edges: Array[Vector2] = []
	var t := 0.0
	while t <= length:
		var from := Vector2(t, 0.0) if side == Vector2.DOWN else (Vector2(t, h) if side == Vector2.UP else (Vector2(w, t) if side == Vector2.LEFT else Vector2(0.0, t)))
		var hit := Vector2.INF
		for k in int((h if side.y != 0.0 else w) / 8.0):
			var q := from + side * float(k) * 8.0
			if _sea_at(q) > 0.0:
				hit = q
				break
		edges.append(hit)
		t += PX
	var best := -INF
	var bi := -1
	for i in edges.size():
		if not edges[i].is_finite() or i < edges.size() * 0.22 or i > edges.size() * 0.78:
			continue
		var sum := 0.0
		var cnt := 0
		for j in range(maxi(i - 14, 0), mini(i + 15, edges.size())):
			if edges[j].is_finite():
				sum += edges[j].dot(side)
				cnt += 1
		var prot := edges[i].dot(side) - sum / maxf(cnt, 1.0) - absf(float(i) / edges.size() - 0.5) * 40.0
		if prot > best:
			best = prot
			bi = i
	if bi < 0:
		return colors
	_cliff_tip_edge = edges[bi]
	# (its way out: across the edge's own run there)
	var a := edges[maxi(bi - 3, 0)]
	var b := edges[mini(bi + 3, edges.size() - 1)]
	var run := (b - a).normalized() if a.is_finite() and b.is_finite() else along
	_cliff_tip_out = Vector2(-run.y, run.x)
	if _cliff_tip_out.dot(side) < 0.0:
		_cliff_tip_out = -_cliff_tip_out
	_cliff_tip = _cliff_tip_edge - _cliff_tip_out * PLATFORM_R * 0.75 * PX
	# (user request: no trodden way laid out to it - the land left for the player to find it; only
	# where they stand at the tip worn a little)
	_cliff_route_pts.clear()
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var noise := FastNoiseLite.new()
	noise.seed = _rng.randi()
	noise.frequency = 0.9
	# (the platform: worn bare round where they stand, gravel and broken rock about its edge)
	var pc := Vector2i(roundi((_cliff_tip.x / PX - lo.x) / CELL), roundi((_cliff_tip.y / PX - lo.y) / CELL))
	var pr := ceili(PLATFORM_R * 1.6 / CELL)
	for dj in range(-pr, pr + 1):
		for di in range(-pr, pr + 1):
			var gi := pc.x + di
			var gj := pc.y + dj
			if gi < 0 or gj < 0 or gi >= n.x or gj >= n.y:
				continue
			var gp := lo + Vector2(gi, gj) * CELL
			var dd := gp.distance_to(_cliff_tip / PX)
			var wob := noise.get_noise_2d(gp.x + 40.0, gp.y)
			var worn := (1.0 - smoothstep(PLATFORM_R * 0.3, PLATFORM_R * (0.75 + 0.3 * wob), dd)) * (0.6 + 0.4 * wob)
			var key := gj * n.x + gi
			var c: Color = colors[key]
			c.r = maxf(c.r, worn * 0.5)
			c.g = maxf(c.g, (1.0 - smoothstep(PLATFORM_R * 0.4, PLATFORM_R * 1.4, dd)) * (0.35 + 0.35 * wob))
			c.a *= 1.0 - smoothstep(PLATFORM_R * 1.5, PLATFORM_R * 0.8, dd)
			colors[key] = c
	return colors


## Whether the traveller could walk straight from `a` to `b` (2D) - nothing they bump into between.
func _clear_way(a: Vector2, b: Vector2) -> bool:
	if not is_instance_valid(player):
		return true
	var space := player.get_world_2d().direct_space_state
	for off in [Vector2.ZERO, (b - a).orthogonal().normalized() * 9.0, -(b - a).orthogonal().normalized() * 9.0]:
		var q := PhysicsRayQueryParameters2D.create(a + off, b + off, player.collision_mask, [player.get_rid()])
		if not space.intersect_ray(q).is_empty():
			return false
	return true


## User request (the sea cliff's tip: a fishing platform worth stopping at - and a landmark): on the
## platform, to its sides (the spot itself clear), an old rod rack, a coil of old rope and a crate;
## out in the sea off the tip, a lone stack of rock to steer by (the waves breaking on it too).
const STACK_OUT := Vector2(9.0, 4.5)
const STACK_HIGH := 3.4


func _cliff_platform(rock_mat: Material) -> void:
	if not _cliff_tip.is_finite():
		return
	var out := _cliff_tip_out
	var across := Vector2(-out.y, out.x)
	var base := _cliff_tip
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.3, 0.23, 0.16)
	wood.roughness = 0.95
	var rope := StandardMaterial3D.new()
	rope.albedo_color = Color(0.5, 0.44, 0.33)
	rope.roughness = 1.0
	var prop := Node3D.new()
	prop.name = "FishingPlatform"
	add_child(prop)
	# (the rod rack: two posts, a bar across, an old rod leaning on it)
	var rack_at := base + across * 1.15 * PX - out * 0.2 * PX
	var gy := ground_y(rack_at)
	for k in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.03
		cyl.bottom_radius = 0.04
		cyl.height = 0.85
		post.mesh = cyl
		post.material_override = wood
		var at2: Vector2 = rack_at + out * k * 0.32 * PX
		post.position = to3(at2, gy + 0.4)
		post.rotation = Vector3(0.08 * k, 0.0, 0.05)
		prop.add_child(post)
	var bar := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.022
	bm.bottom_radius = 0.022
	bm.height = 0.78
	bar.mesh = bm
	bar.material_override = wood
	bar.position = to3(rack_at, gy + 0.74)
	bar.basis = Basis.looking_at(Vector3(out.x, 0.0, out.y), Vector3.UP) * Basis(Vector3.RIGHT, PI / 2.0)
	prop.add_child(bar)
	var rod := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.008
	rm.bottom_radius = 0.016
	rm.height = 1.6
	rod.mesh = rm
	rod.material_override = wood
	rod.position = to3(rack_at - across * 0.12 * PX, gy + 0.7)
	rod.basis = Basis.looking_at(Vector3(across.x, 0.0, across.y), Vector3.UP) * Basis(Vector3.RIGHT, PI / 2.0 - 0.45)
	prop.add_child(rod)
	# (a coil of old rope)
	var coil_at := base - across * 1.0 * PX + out * 0.1 * PX
	var cy := ground_y(coil_at)
	for k in 3:
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.1 - 0.012 * k
		tm.outer_radius = 0.15 - 0.012 * k
		ring.mesh = tm
		ring.material_override = rope
		ring.position = to3(coil_at, cy + 0.025 + 0.04 * k)
		ring.scale = Vector3(1.0, 0.7, 1.0)
		prop.add_child(ring)
	var crate := CampModel.make("crate")
	if crate != null:
		var crate_at := base - across * 1.25 * PX - out * 0.9 * PX
		crate.position = to3(crate_at, ground_y(crate_at))
		crate.rotation.y = atan2(out.x, out.y) + 0.4
		crate.scale = Vector3.ONE * 0.55
		prop.add_child(crate)
	# (each set down on the ground: a soft dark patch under it, the grass worn round it)
	for at2 in [rack_at, coil_at, base - across * 1.25 * PX - out * 0.9 * PX]:
		var blot := MeshInstance3D.new()
		var sq := QuadMesh.new()
		sq.size = Vector2(0.9, 0.9)
		sq.orientation = PlaneMesh.FACE_Y
		blot.mesh = sq
		var sm := StandardMaterial3D.new()
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.render_priority = -1
		sm.albedo_color = Color(0, 0, 0, 0.45)
		var sg := GradientTexture2D.new()
		sg.fill = GradientTexture2D.FILL_RADIAL
		sg.fill_from = Vector2(0.5, 0.5)
		sg.fill_to = Vector2(1.0, 0.5)
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		sg.gradient = grad
		sm.albedo_texture = sg
		blot.material_override = sm
		blot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		blot.position = to3(at2, ground_y(at2) + 0.012)
		prop.add_child(blot)
	# (the stack out in the sea: one of the cliff's pieces stood up tall, from the seabed)
	var found := _model_mesh(CLIFF_FACE[1])
	if found.is_empty():
		return
	var at := _cliff_tip_edge + out * STACK_OUT.x * PX + across * STACK_OUT.y * PX
	var seabed := _grid_y(at.x / PX, at.y / PX)
	var tall: float = maxf(float(found[1]), 0.1)
	var stack := MeshInstance3D.new()
	stack.name = "SeaStack"
	stack.mesh = found[0]
	var ky := (WATER_Y + STACK_HIGH - seabed + 0.3) / tall
	stack.scale = Vector3(0.95, ky, 0.85)
	stack.rotation.y = atan2(out.x, out.y) + 0.7
	stack.position = to3(at, WATER_Y + STACK_HIGH - tall * ky)
	for sf in (found[0] as Mesh).get_surface_count():
		stack.set_surface_override_material(sf, rock_mat)
	stack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	stack.layers = 1 | CLIFF_LAYER
	add_child(stack)
	_cliff_rocks.append(stack)


## The top's height (m) just in from the edge at `edge` (2D).
func _cliff_top_at(edge: Vector2, side: Vector2) -> float:
	var q := edge - side * 14.0
	return _grid_y(q.x / PX, q.y / PX)


## The wall's points (3D), a column (top to foot) for each of `cols` (the edge's points; `outs`
## their ways out to sea).
func _cliff_grid(cols: Array[Vector2], outs: Array[Vector2], noise: FastNoiseLite, closed := false) -> Array:
	var grid := []
	# (the top's height along it, smoothed - no steps in its lip)
	var tops: Array[float] = []
	for i in cols.size():
		tops.append(_cliff_top_at(cols[i], outs[i]))
	for i in cols.size():
		var col: Array[Vector3] = []
		var side := outs[i]
		if cols[i].is_finite():
			var base: Vector2 = cols[i] + side * CLIFF_AT
			var top := 0.0
			var count := 0
			for k in range(maxi(i - 2, 0), mini(i + 3, cols.size())):
				top += tops[k]
				count += 1
			top /= count
			var u_along := float(i) * CLIFF_STEP
			# (its large shape here: shoulder or gully, a shelf, how far it leans, how ragged its lip)
			var big := noise.get_noise_2d(u_along * CLIFF_BIG, 610.0) * 1.6
			var shoulder := smoothstep(0.15, 0.55, big)
			var gully := smoothstep(0.2, 0.6, -big)
			var shelf := smoothstep(0.35, 0.7, noise.get_noise_2d(u_along * CLIFF_BIG * 1.6, 820.0) * 1.6)
			var lean := CLIFF_LEAN * (0.55 + 0.9 * (0.5 + 0.5 * noise.get_noise_2d(u_along * 0.12, 700.0)))
			var jag := 0.35 + 1.1 * (0.5 + 0.5 * noise.get_noise_2d(u_along * 0.25, 730.0))
			# (user report - a black, square opening at the end of a stretch of wall: the wall is one
			# skin with nothing behind it; where its line ends (not a closed loop) it now sinks into the
			# ground over its last CLIFF_END m - its foot rising to its lip, standing out less - so
			# there's no open side to see into)
			var endk := 1.0 if closed else clampf(minf(float(i), float(cols.size() - 1 - i)) * CLIFF_STEP / CLIFF_END, 0.0, 1.0)
			endk = endk * endk * (3.0 - 2.0 * endk)
			# (its lip's width over the grass, wide here and narrow there - no even kerb)
			var lip_w := CLIFF_LIP * (0.4 + 1.2 * (0.5 + 0.5 * noise.get_noise_2d(u_along * 0.15, 760.0)))
			# (the lip: in over the grass, then flat at the top's height over where the ground
			# begins to fall, rounding over the edge)
			var lip_in: Vector2 = base - side * lip_w * PX * (0.85 + 0.3 * jag * noise.get_noise_2d(u_along * 0.6, 40.0))
			col.append(to3(lip_in, _grid_y(lip_in.x / PX, lip_in.y / PX) + 0.015))
			var lip_mid: Vector2 = base - side * 0.12 * PX
			col.append(to3(lip_mid, top + 0.025))
			for r in CLIFF_ROWS:
				var f := float(r)
				var y := lerpf(top + 0.015, CLIFF_FOOT, f)
				# (a shelf: the rows across it raised nearly level with its top - a ledge)
				if shelf > 0.0 and f > CLIFF_SHELF.x and f <= CLIFF_SHELF.y:
					y = lerpf(y, lerpf(top + 0.015, CLIFF_FOOT, CLIFF_SHELF.x) - 0.08 * (f - CLIFF_SHELF.x) / (CLIFF_SHELF.y - CLIFF_SHELF.x), shelf)
				var down := top - y
				var rough := (0.5 + 0.5 * noise.get_noise_2d(u_along, y * 1.3)) * CLIFF_ROUGH * (0.6 + 0.4 * jag)
				# (its beds: steps dipping the same way all along, each standing out over the next)
				var bed := fposmod(y * CLIFF_BEDS + u_along * CLIFF_DIP + noise.get_noise_2d(u_along * 0.2, 90.0) * 0.35, 1.0)
				var strata := CLIFF_BED_OUT * smoothstep(0.0, 0.35, bed) * (1.0 - smoothstep(0.8, 1.0, bed))
				var out := lean * down + (rough + strata) * smoothstep(0.0, 0.35, down)
				out += shoulder * CLIFF_SHOULDER * smoothstep(0.08, 0.3, f) * (0.6 + 0.4 * f)
				out -= gully * CLIFF_GULLY * smoothstep(0.12, 0.35, f) * (1.0 - 0.5 * f)
				# (never cut back in behind its own lip up top - the face would fold through it)
				if f < 0.4:
					out = maxf(out, 0.04 + 0.4 * f)
				if f > CLIFF_SHELF.x:
					out += shelf * CLIFF_SHELF_OUT * smoothstep(CLIFF_SHELF.x, CLIFF_SHELF.y, f)
				# (worn back at the waterline by the sea)
				out -= CLIFF_NOTCH * (1.0 - smoothstep(0.0, 0.6, absf(y - (WATER_Y + 0.15))))
				if endk < 1.0:
					y = lerpf(top + 0.015, y, endk)
					out *= endk
				col.append(to3(base + side * out * PX, y))
				if col.size() >= 3 and (col[col.size() - 2] as Vector3).y >= WATER_Y and y < WATER_Y:
					var above: Vector3 = col[col.size() - 2]
					var k := (above.y - WATER_Y) / maxf(above.y - y, 0.001)
					_cliff_feet.append([above.lerp(col[col.size() - 1], k), side])
		grid.append(col)
	return grid


## One piece of the cliff's wall, columns `a`..`b` of `grid` (_cliff_grid's).
func _cliff_piece(grid: Array, a: int, b: int, outs: Array[Vector2]) -> ArrayMesh:
	var rows := CLIFF_ROWS.size() + 2
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var index := PackedInt32Array()
	var at := {}
	for c in range(a, b + 1):
		var col: Array[Vector3] = grid[c]
		if col.is_empty():
			continue
		for r in rows:
			at[Vector2i(c, r)] = verts.size()
			verts.append(col[r])
			# (smooth: from its neighbours along and down, the whole wall's)
			var l: Array[Vector3] = grid[c - 1] if c > 0 and not (grid[c - 1] as Array).is_empty() else col
			var rt: Array[Vector3] = grid[c + 1] if c + 1 < grid.size() and not (grid[c + 1] as Array).is_empty() else col
			var dc: Vector3 = rt[r] - l[r]
			var dr: Vector3 = col[mini(r + 1, rows - 1)] - col[maxi(r - 1, 0)]
			var nrm := dc.cross(dr).normalized()
			var s3 := Vector3(outs[c].x, 0.0, outs[c].y)
			if nrm.dot(s3) + nrm.y * 0.5 < 0.0:
				nrm = -nrm
			normals.append(nrm)
			# (the lip over the grass a little darker - earth in its cracks, not a kerb)
			colors.append(_cliff_wet(col[r].y, float(c) * CLIFF_STEP) * (0.72 if r < 2 else 1.0))
			uvs.append(Vector2(float(c) * CLIFF_STEP, col[r].y) * 0.4)
	for c in range(a, b):
		for r in rows - 1:
			var k := [Vector2i(c, r), Vector2i(c + 1, r), Vector2i(c + 1, r + 1), Vector2i(c, r + 1)]
			if not (at.has(k[0]) and at.has(k[1])):
				continue
			var q := [at[k[0]], at[k[1]], at[k[2]], at[k[3]]]
			# (each face turned out the way its normals are - Godot's front faces wound clockwise as
			# seen, their (b - a) x (c - a) away from the eye)
			for tri in [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]:
				var wound := (verts[tri[1]] - verts[tri[0]]).cross(verts[tri[2]] - verts[tri[0]])
				if wound.dot(normals[tri[0]] + normals[tri[1]] + normals[tri[2]]) > 0.0:
					tri = [tri[0], tri[2], tri[1]]
				index.append_array(PackedInt32Array(tri))
	if index.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## The wall's colour (on its picture) at `y` m: the dry rock; darker where the waves wash it; darker
## still and green-black under the sea.
## (the rock's shade by its height: dry above; dark and wet as far up as the spray reaches - higher
## here, lower there along it (`along` m); a band of weed at the waterline; dark under the water)
func _cliff_wet(y: float, along := 0.0) -> Color:
	var reach := 1.05 + 0.4 * sin(along * 0.37) + 0.22 * sin(along * 1.13 + 1.0)
	var wet := 1.0 - smoothstep(WATER_Y + 0.15, WATER_Y + reach, y)
	var weed := (1.0 - smoothstep(0.04, 0.28, absf(y - (WATER_Y + 0.02 + 0.05 * sin(along * 0.9))))) * (0.6 + 0.4 * sin(along * 0.53 + 2.0))
	var under := 1.0 - smoothstep(WATER_Y - 0.6, WATER_Y - 0.1, y)
	return Color(0.92, 0.92, 0.9).lerp(Color(0.5, 0.48, 0.45), wet * wet * (3.0 - 2.0 * wet)) \
		.lerp(Color(0.27, 0.31, 0.2), clampf(weed, 0.0, 1.0) * 0.75).lerp(Color(0.3, 0.34, 0.28), under)


## The sea's edge on the ground's grid (where its sea depth crosses 0 - marching squares), as
## lines of points every CLIFF_STEP m along, each with the way out to sea at each point (smoothed):
## [[points, ways], ...] - the coast's long run and any other stretch of it CLIFF_MIN_LINE m long.
const CLIFF_MIN_LINE := 6.0


func _coast_lines() -> Array:
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var links := {}
	var where := {}
	for j in n.y - 1:
		for i in n.x - 1:
			var va: float = _sea_grid[j * n.x + i]
			var vb: float = _sea_grid[j * n.x + i + 1]
			var vc: float = _sea_grid[(j + 1) * n.x + i + 1]
			var vd: float = _sea_grid[(j + 1) * n.x + i]
			var sa := va > 0.0
			if sa == (vb > 0.0) and sa == (vc > 0.0) and sa == (vd > 0.0):
				continue
			# (its sides that the edge crosses: top, right, bottom, left)
			var keys := [Vector3i(0, i, j), Vector3i(1, i + 1, j), Vector3i(0, i, j + 1), Vector3i(1, i, j)]
			var ends := [[va, vb, Vector2(i, j), Vector2(i + 1, j)], [vb, vc, Vector2(i + 1, j), Vector2(i + 1, j + 1)],
				[vd, vc, Vector2(i, j + 1), Vector2(i + 1, j + 1)], [va, vd, Vector2(i, j), Vector2(i, j + 1)]]
			var cut: Array[int] = []
			for e in 4:
				var e0: float = ends[e][0]
				var e1: float = ends[e][1]
				if (e0 > 0.0) != (e1 > 0.0):
					cut.append(e)
					if not where.has(keys[e]):
						var f := e0 / (e0 - e1)
						where[keys[e]] = (lo + (ends[e][2] as Vector2).lerp(ends[e][3], f) * CELL) * PX
			var pairs := []
			if cut.size() == 2:
				pairs.append([cut[0], cut[1]])
			elif cut.size() == 4:
				# (a saddle: which way round by the cell's middle)
				if ((va + vb + vc + vd) > 0.0) == sa:
					pairs = [[0, 1], [2, 3]]
				else:
					pairs = [[3, 0], [1, 2]]
			for pr in pairs:
				links.get_or_add(keys[pr[0]], []).append(keys[pr[1]])
				links.get_or_add(keys[pr[1]], []).append(keys[pr[0]])
	# (chained into lines - from their open ends first, then the closed ones)
	var used := {}
	var chains := []
	var starts: Array = links.keys().filter(func(k): return (links[k] as Array).size() == 1)
	starts.append_array(links.keys())
	for k0 in starts:
		if used.has(k0):
			continue
		var chain: Array[Vector2] = []
		var k = k0
		var prev = null
		while k != null and not used.has(k):
			used[k] = true
			chain.append(where[k])
			var next = null
			for m in links[k]:
				if m != prev and not used.has(m):
					next = m
					break
			prev = k
			k = next
		chains.append(chain)
	var lines := []
	var step := CLIFF_STEP * PX
	for chain in chains:
		var length := 0.0
		for i in range(1, chain.size()):
			length += (chain[i] as Vector2).distance_to(chain[i - 1])
		if length < CLIFF_MIN_LINE * PX:
			continue
		# (a loop of it closed - its two ends met, no gap left open in the wall there)
		var closed: bool = chain.size() > 3 and (chain[chain.size() - 1] as Vector2).distance_to(chain[0]) < 2.5 * CELL * PX
		if closed:
			chain.append(chain[0])
		# (every CLIFF_STEP m along it)
		var pts: Array[Vector2] = [chain[0]]
		var carry := 0.0
		for i in range(1, chain.size()):
			var a2: Vector2 = chain[i - 1]
			var b2: Vector2 = chain[i]
			var d := a2.distance_to(b2)
			var t := step - carry
			while t <= d:
				pts.append(a2.lerp(b2, t / d))
				t += step
			carry = d - (t - step)
		var outs: Array[Vector2] = []
		for i in pts.size():
			var sum := Vector2.ZERO
			for k2 in range(maxi(i - 3, 0), mini(i + 4, pts.size())):
				sum += _sea_grad(pts[k2]).normalized()
			outs.append(sum.normalized() if sum.length_squared() > 1e-6 else MapGenerator.sea_side)
		lines.append([pts, outs, closed])
	return lines


## The sea's depth's slope at `p` (2D) - toward the sea, about 1 a px.
func _sea_grad(p: Vector2) -> Vector2:
	var h := 4.0
	return Vector2(_sea_at(p + Vector2(h, 0)) - _sea_at(p - Vector2(h, 0)), _sea_at(p + Vector2(0, h)) - _sea_at(p - Vector2(0, h))) / (2.0 * h)


## How much of a rise the ground may have at `p` (2D): none round the camp, the altar, the way out
## and the big ghost's cage, nor on or by the decks - easing back over 8 m.
func _flat_k(p: Vector2) -> float:
	if _dune_noise == null:
		_dune_noise = FastNoiseLite.new()
		_dune_noise.seed = 17
		_dune_noise.frequency = 0.05
		for name in ["FuelStation", "Altar", "EscapePoint", "GhostCage"]:
			var spot := main.get_node_or_null(name) as Node2D
			if spot != null:
				_dune_clear.append([spot.global_position, 260.0 if name == "FuelStation" else 160.0])
		# (the decks - the 3D ones not made yet: the map's own)
		for w in get_tree().get_nodes_in_group("walkways"):
			var r: Rect2 = w.get("walk_rect") if w.get("walk_rect") != null else Rect2()
			if r.size != Vector2.ZERO:
				_flat_rects.append(r.grow(4.0 * PX))
	var k := 1.0
	for c in _dune_clear:
		var r: float = c[1]
		k *= smoothstep(r, r + 8.0 * PX, (c[0] as Vector2).distance_to(p))
		if k <= 0.0:
			return 0.0
	for r in _flat_rects:
		if (r as Rect2).has_point(p):
			return 0.0
	return k


var _flat_rects: Array = []


## The coast's sea depth (px) at `p` (2D) as the ground was made (its grid's, between its points).
func _sea_at(p: Vector2) -> float:
	if _sea_grid.is_empty():
		return -1e6
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var fx := clampf((p.x / PX - lo.x) / CELL, 0.0, n.x - 1.001)
	var fz := clampf((p.y / PX - lo.y) / CELL, 0.0, n.y - 1.001)
	var i := floori(fx)
	var j := floori(fz)
	var tx := fx - i
	var tz := fz - j
	return lerpf(lerpf(_sea_grid[j * n.x + i], _sea_grid[j * n.x + i + 1], tx),
		lerpf(_sea_grid[(j + 1) * n.x + i], _sea_grid[(j + 1) * n.x + i + 1], tx), tz)


func _ground() -> void:
	var zones := _zones()
	_river_zones = zones.filter(func(z): return (z as WaterZone).river)
	_canal = MapGenerator.river_canal and not _river_zones.is_empty()
	for z in zones:
		var zone: WaterZone = z
		var box := Rect2()
		var first := true
		for l in zone.world_lobes():
			var r := Rect2(l.x - l.z, l.y - l.z, l.z * 2.0, l.z * 2.0)
			box = r if first else box.merge(r)
			first = false
		zone.set_meta("bounds", box.grow(WaterZone.SHORE_BLEND + WaterZone.WARP_AMP_A + WaterZone.WARP_AMP_B + 40.0))
	var rect := _map_rect()
	var lo := Vector2(rect.position.x / PX - MARGIN, rect.position.y / PX - MARGIN)
	var hi := Vector2(rect.end.x / PX + MARGIN, rect.end.y / PX + MARGIN)
	var n := Vector2i(int((hi.x - lo.x) / CELL) + 1, int((hi.y - lo.y) / CELL) + 1)
	var noise := FastNoiseLite.new()
	noise.seed = 3
	noise.frequency = 0.08
	var share: float = 0.35
	var floor_spec = MapGenerator.THEMES[MapGenerator.current_theme].get("floor", [])
	if floor_spec is Array and floor_spec.size() > 2:
		share = float(floor_spec[2])
	# (the heights and colours over the whole grid first - each chunk's edge shares its neighbour's,
	# and its normals come from the heights round it, so the chunks meet without a seam)
	var heights := PackedFloat32Array()
	heights.resize(n.x * n.y)
	var colors := PackedColorArray()
	colors.resize(n.x * n.y)
	# (user report: the desert stalled as it came up - its ground the dearest part. How far up
	# from the water each spot is, worked out every SHORE_STEP cells and read between them; near
	# the water (SHORE_EXACT px) exactly, where the damp and the green's edge are)
	var shore_n := Vector2i(n.x / SHORE_STEP + 2, n.y / SHORE_STEP + 2)
	var shores := PackedFloat32Array()
	# (the coast: the sea's depth the same way - every SHORE_STEP cells, exact near the water's edge;
	# the ponds besides it (the rare pool) as everywhere)
	var pools := zones
	if _coast:
		_sea_rect = rect
		_sea_zones = zones.filter(func(z): return (z as WaterZone).sea)
		pools = zones.filter(func(z): return not (z as WaterZone).sea)
		_sea_grid.resize(n.x * n.y)
		shores.resize(shore_n.x * shore_n.y)
		for sj in shore_n.y:
			for si in shore_n.x:
				shores[sj * shore_n.x + si] = _sea_depth(Vector2(lo.x + si * SHORE_STEP * CELL, lo.y + sj * SHORE_STEP * CELL) * PX)
	# (the city: the pavement round its buildings)
	var walks := PackedFloat32Array()
	if _city:
		walks = CityBuild.walks(get_tree().get_nodes_in_group("ruins"), lo, n, CELL)
	elif _farm:
		# (the countryside: the ground worn bare round its farm buildings - narrower, its edge soft)
		walks = CityBuild.walks(get_tree().get_nodes_in_group("ruins"), lo, n, CELL, FarmBuild.YARD_WORN, FarmBuild.YARD_FADE)
	# (the countryside: its tracks and its fields)
	var tracks := FarmBuild.tracks_grid(MapGenerator.farm_tracks, MapGenerator.TRACK_HALF, lo, n, CELL) if _farm else PackedFloat32Array()
	var tilled: Array = FarmBuild.fields_grid(get_tree().get_nodes_in_group("farm_fields"), lo, n, CELL) if _farm else []
	if _desert:
		shores.resize(shore_n.x * shore_n.y)
		for sj in shore_n.y:
			for si in shore_n.x:
				shores[sj * shore_n.x + si] = _shore_depth(Vector2(lo.x + si * SHORE_STEP * CELL, lo.y + sj * SHORE_STEP * CELL) * PX, zones)
	for j in n.y:
		for i in n.x:
			var x := lo.x + i * CELL
			var z := lo.y + j * CELL
			var p2 := Vector2(x, z) * PX
			var d := _depth(p2, pools)
			var y := _height_at(d) + 0.025 * noise.get_noise_2d(x * 3.0, z * 3.0)
			# Past the map's edge the forest rises a little: a frame.
			var out := Vector2(maxf(maxf(rect.position.x - p2.x, p2.x - rect.end.x), 0.0),
				maxf(maxf(rect.position.y - p2.y, p2.y - rect.end.y), 0.0)).length() / PX
			# (the canal: its banks walled - the land flat right to the wall, the water deep at once)
			var dc := _depth(p2, _river_zones) if _canal else -1000.0
			if dc > -CANAL_LIP:
				y = LAND_Y if dc < 0.0 else WATER_Y - CANAL_DROP - 0.5 * smoothstep(0.0, 70.0, dc)
			# (a river runs on out through the frame: the land rises either side of it, not over it)
			if out > 0.0 and not _river_zones.is_empty():
				out *= smoothstep(0.0, RIVER_VALLEY, -_depth(p2, _river_zones))
			if _coast:
				var si := i / SHORE_STEP
				var sj := j / SHORE_STEP
				var tx := float(i % SHORE_STEP) / SHORE_STEP
				var tz := float(j % SHORE_STEP) / SHORE_STEP
				var ds := lerpf(lerpf(shores[sj * shore_n.x + si], shores[sj * shore_n.x + si + 1], tx),
					lerpf(shores[(sj + 1) * shore_n.x + si], shores[(sj + 1) * shore_n.x + si + 1], tx), tz)
				if absf(ds) < COAST_EXACT:
					ds = _sea_depth(p2)
				_sea_grid[j * n.x + i] = ds
				var made := _cliff_ground(p2, -ds, x, z, out, noise) if _cliff else _coast_ground(p2, -ds, x, z, out, noise)
				var cy: float = made[0] + 0.02 * noise.get_noise_2d(x * 3.0, z * 3.0) * smoothstep(50.0, 160.0, absf(ds))
				var paint: Color = made[1]
				# (the rare pool in its own hollow, as anywhere; the land's frame past the map's edge
				# only well back from the beach)
				var pool_k := 1.0 - smoothstep(20.0, 60.0, -d)
				if pool_k > 0.0:
					cy = lerpf(cy, minf(cy, y), pool_k)
					paint.b = maxf(paint.b, 1.0 - smoothstep(0.0, 70.0, -d))
					paint.a *= 1.0 - paint.b
				cy += 1.4 * smoothstep(0.0, MARGIN, out) * smoothstep(COAST_BEACH.y + 60.0, COAST_BEACH.y + 300.0, -ds)
				heights[j * n.x + i] = cy
				colors[j * n.x + i] = paint
				continue
			if _desert:
				var si := i / SHORE_STEP
				var sj := j / SHORE_STEP
				var tx := float(i % SHORE_STEP) / SHORE_STEP
				var tz := float(j % SHORE_STEP) / SHORE_STEP
				var far := lerpf(lerpf(shores[sj * shore_n.x + si], shores[sj * shore_n.x + si + 1], tx),
					lerpf(shores[(sj + 1) * shore_n.x + si], shores[(sj + 1) * shore_n.x + si + 1], tx), tz)
				if far > -SHORE_EXACT:
					far = _shore_depth(p2, zones)
				y += _dune(p2, far, out)
				heights[j * n.x + i] = y
				var paint := _oasis_paint(-far, x, z, noise)
				# (a crust of cracked clay in some of the dry hollows between the dunes - the "stone"
				# slot, cracked_mud - never near the water)
				var hollow := 1.0 - smoothstep(0.08, 0.4, y - LAND_Y)
				var dry := smoothstep(14.0, 22.0, -far / PX) * (1.0 - smoothstep(0.0, 2.0, out))
				paint.g = smoothstep(0.3, 0.55, noise.get_noise_2d(x * 0.11 + 300.0, z * 0.11)) * hollow * dry if hollow * dry > 0.0 else 0.0
				colors[j * n.x + i] = paint
				continue
			y += 1.4 * smoothstep(0.0, MARGIN, out)
			if _city:
				# r: the pavement round the buildings, g: soil broken through, b: the mud at the
				# water, a: weeds (their texture and their blades - patches of them breaking
				# through, fewer on the pavement; else the asphalt)
				var walk := walks[j * n.x + i]
				var mud_c := 1.0 - smoothstep(0.0, 60.0 + noise.get_noise_2d(x, z) * 25.0, -d)
				if dc > -CANAL_PAVE:
					# (along the canal its quay: paved to the wall, no mud)
					walk = maxf(walk, 1.0 - smoothstep(CANAL_PAVE * 0.6, CANAL_PAVE, -dc))
					mud_c = 0.0
				var weeds := smoothstep(0.3, 0.62, noise.get_noise_2d(x * 0.3 + 70.0, z * 0.3)) * (1.0 - walk * 0.8)
				weeds = maxf(weeds, smoothstep(0.0, 4.0, out))
				var soil := smoothstep(0.45, 0.75, noise.get_noise_2d(x * 0.5 + 140.0, z * 0.5)) * (1.0 - walk) * 0.8
				heights[j * n.x + i] = y
				colors[j * n.x + i] = Color(walk, soil, mud_c, weeds)
				continue
			if _farm:
				# r: the dirt of the tracks and the yards round the farm buildings (worn ragged at
				# its edge), g: the ploughed earth, b: the mud at the water, a: the meadow's grass
				# (its texture and its blades) - else the stubble: in the harvested fields, and in dry
				# patches about
				var wob := noise.get_noise_2d(x * 1.3, z * 1.3)
				var worn := walks[j * n.x + i] * clampf(0.75 + noise.get_noise_2d(x * 0.7 + 30.0, z * 0.7) * 0.9, 0.0, 1.0)
				var dirt := clampf(maxf(worn, tracks[j * n.x + i]) * (1.0 + wob * 0.35), 0.0, 1.0)
				var plough: float = (tilled[0] as PackedFloat32Array)[j * n.x + i]
				var stub: float = (tilled[1] as PackedFloat32Array)[j * n.x + i]
				var mud_f := 1.0 - smoothstep(0.0, 70.0 + wob * 30.0, -d)
				var dry := smoothstep(0.38, 0.72, noise.get_noise_2d(x * 0.25 + 90.0, z * 0.25)) * 0.6
				var meadow := maxf(clampf(1.0 - stub - dry, 0.0, 1.0), smoothstep(0.0, 4.0, out))
				if _dry_farm:
					# (dry land: green only near the water, thinning out in patches - the rest sand; none
					# at the map's edge)
					var green := 1.0 - smoothstep(OASIS_GREEN.x, OASIS_GREEN.y + wob * 70.0, -d)
					green *= clampf(0.75 + noise.get_noise_2d(x * 0.8 + 210.0, z * 0.8) * 1.2, 0.0, 1.0)
					meadow = clampf(green - stub, 0.0, 1.0) * (1.0 - smoothstep(0.0, 4.0, out))
				heights[j * n.x + i] = y
				colors[j * n.x + i] = Color(dirt * (1.0 - plough), plough, mud_f, meadow)
				continue
			var wob := noise.get_noise_2d(x, z)
			# r: (no paths here) g: (no stone) b: the mud shore, a: the
			# forest floor (else grass)
			var mud := 1.0 - smoothstep(0.0, 70.0 + wob * 30.0, -d)
			var forest := clampf(0.5 + (noise.get_noise_2d(x * 0.6 + 40.0, z * 0.6) - (share - 0.5)) * 1.6, 0.0, 1.0)
			forest = maxf(forest, smoothstep(0.0, 4.0, out))
			heights[j * n.x + i] = y
			colors[j * n.x + i] = Color(0.0, 0.0, mud, 1.0 - forest)
	if _desert:
		_drifts(lo, n, heights, colors)
		_dune_shade(heights, colors, n)
	var sh := Shader.new()
	# (the sandy beach's: its wet sand and the sheet of the waves gleam - Surf.SHEEN; the others'
	# ground has no gloss at all)
	sh.code = GROUND_SHADER.replace("render_mode specular_disabled;", "render_mode specular_schlick_ggx;") if _coast and not _cliff else GROUND_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	# (the theme's two floors: its forest floor under the trees, grass in
	# the open)
	# (a style may have its own two - the autumn wood's dry grass and leaf litter: "floor3d"; user request,
	# 12/7 - the human world's in its season: MapGenerator.floor3d_now)
	var own: Dictionary = MapGenerator.floor3d_now()
	for pair in [["grass", "grass"], ["forest", "forest_floor"], ["path", "dirt"], ["stone", "lp_stone"], ["mud", "mud"]]:
		var file: String = own.get(pair[0], pair[1])
		mat.set_shader_parameter(pair[0] + "_tex", load("res://assets/sprites/ground/%s_albedo.png" % file))
		mat.set_shader_parameter(pair[0] + "_nrm", load("res://assets/sprites/ground/%s_normal.png" % file))
	mat.set_shader_parameter("snow", 1.0 if _snow else 0.0)
	mat.set_shader_parameter("snow_bright", SNOW_GROUND)
	mat.set_shader_parameter("dunes", 1.0 if _desert else 0.0)
	_ground_mat = mat
	_ground_grid = [lo, n, heights, colors]
	if _cliff:
		# (the sea cliff's way: worn into the ground from the camp out to its tip)
		colors = _cliff_route(colors)
		_ground_grid = [lo, n, heights, colors]
	# User report (laggy at night, on a phone): the ground was one mesh of the whole map, drawn
	# whole every frame and drawn again into the moon's shadow - in chunks of GROUND_CHUNK cells now,
	# those off the screen not drawn, and none casting a shadow (it takes them; it has nothing
	# above it to shade).
	var ground := Node3D.new()
	ground.name = "Ground"
	add_child(ground)
	for cj in range(0, n.y - 1, GROUND_CHUNK):
		for ci in range(0, n.x - 1, GROUND_CHUNK):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var w := mini(GROUND_CHUNK, n.x - 1 - ci) + 1
			var h := mini(GROUND_CHUNK, n.y - 1 - cj) + 1
			for j in range(cj, cj + h):
				for i in range(ci, ci + w):
					var x := lo.x + i * CELL
					var z := lo.y + j * CELL
					var hx := heights[j * n.x + mini(i + 1, n.x - 1)] - heights[j * n.x + maxi(i - 1, 0)]
					var hz := heights[mini(j + 1, n.y - 1) * n.x + i] - heights[maxi(j - 1, 0) * n.x + i]
					st.set_normal(Vector3(-hx, 2.0 * CELL, -hz).normalized())
					st.set_color(colors[j * n.x + i])
					st.set_uv(Vector2(x, z))
					st.add_vertex(Vector3(x, heights[j * n.x + i], z))
			for j in h - 1:
				for i in w - 1:
					var a := j * w + i
					for k in [a, a + 1, a + w, a + 1, a + w + 1, a + w]:
						st.add_index(k)
			st.generate_tangents()
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ground.add_child(mi)


## User request: the water was hard to tell from the land (and to find).
## Each pond's own shader (WATER_SHADER): its depth baked into a texture
## (WaterZone.depth) - pale and see-through at the very edge, a wet line
## along the shore, darker out deep; glossy, so the lamp's light (and the
## moon's) shines off it: walk near with the light up and it gleams.
var _water_mats: Array = []
## (a phone's water: only so many grids of rain drops - a storm's a little sparser on it)
const RAIN_LAYERS_LOW := 2


func _water() -> void:
	var i := 0
	var sh := Shader.new()
	sh.code = WATER_SHADER
	var noise := FastNoiseLite.new()
	noise.seed = 17
	noise.frequency = 0.04
	var t := NoiseTexture2D.new()
	t.width = 256
	t.height = 256
	t.seamless = true
	t.noise = noise
	t.as_normal_map = true
	t.bump_strength = 6.0
	if _coast:
		_sea_surface(sh, t)
	if not _river_zones.is_empty():
		_river_surface(sh, t)
	for z in _zones():
		var zone: WaterZone = z
		# (the sea's zones drawn as one: _sea_surface; the river's: _river_surface)
		if (_coast and zone.sea) or zone.river:
			continue
		var box: Rect2 = zone.get_meta("bounds")
		var mat := ShaderMaterial.new()
		mat.shader = sh
		_water_mats.append(mat)
		mat.set_shader_parameter("wave_tex", t)
		mat.set_shader_parameter("moon_dir", MOON_DIR)
		mat.set_shader_parameter("ice", 1.0 if _snow else 0.0)
		mat.set_shader_parameter("rain_layers", RAIN_LAYERS_LOW if low_end() else 4)
		mat.set_shader_parameter("depth_tex", _depth_texture(zone, box))
		mat.set_shader_parameter("box", Vector4(box.position.x / PX, box.position.y / PX, box.size.x / PX, box.size.y / PX))
		if zone.is_rare():
			mat.set_shader_parameter("deep", Color(0.05, 0.012, 0.09))
			mat.set_shader_parameter("shallow", Color(0.2, 0.08, 0.3))
			mat.set_shader_parameter("edge_tint", Color(0.75, 0.55, 1.0))
		var q := PlaneMesh.new()
		q.size = box.size / PX
		var mi := MeshInstance3D.new()
		mi.name = "Water%d" % i
		mi.mesh = q
		mi.material_override = mat
		mi.position = to3(box.get_center(), WATER_Y + i * 0.002)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		i += 1


## User request (the river - MapGenerator._generate_river): its stretches drawn as one water - one
## surface over the whole of it, its depth at each texel (RIVER_TEXEL px) the deepest of theirs
## (each stretch's own box gone over alone) - not a surface each, overlapping, the shore's foam
## drawn across the water where one stretch ends inside the next. Out past the map's edges as far as
## it runs. The city's canal walled (_canal_walls).
const RIVER_TEXEL := 8.0


func _river_surface(sh: Shader, waves: Texture2D) -> void:
	var box := Rect2()
	for k in _river_zones.size():
		var b: Rect2 = (_river_zones[k] as WaterZone).get_meta("bounds")
		box = b if k == 0 else box.merge(b)
	var w := clampi(int(box.size.x / RIVER_TEXEL), 8, 2048)
	var h := clampi(int(box.size.y / RIVER_TEXEL), 8, 2048)
	var cell := box.size / Vector2(w, h)
	var vals := PackedByteArray()
	vals.resize(w * h)
	for z in _river_zones:
		var zone: WaterZone = z
		var b: Rect2 = zone.get_meta("bounds")
		var reach := zone.radius - DEPTH_RANGE.x
		var x0 := clampi(int((b.position.x - box.position.x) / cell.x), 0, w - 1)
		var x1 := clampi(int((b.end.x - box.position.x) / cell.x), 0, w - 1)
		var y0 := clampi(int((b.position.y - box.position.y) / cell.y), 0, h - 1)
		var y1 := clampi(int((b.end.y - box.position.y) / cell.y), 0, h - 1)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var p := box.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * cell
				if p.distance_squared_to(zone.global_position) > reach * reach:
					continue
				var v := int(clampf((zone.depth(p) - DEPTH_RANGE.x) / (DEPTH_RANGE.y - DEPTH_RANGE.x), 0.0, 1.0) * 255.0)
				if v > vals[y * w + x]:
					vals[y * w + x] = v
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_water_mats.append(mat)
	mat.set_shader_parameter("wave_tex", waves)
	mat.set_shader_parameter("moon_dir", MOON_DIR)
	mat.set_shader_parameter("ice", 1.0 if _snow else 0.0)
	mat.set_shader_parameter("rain_layers", RAIN_LAYERS_LOW if low_end() else 4)
	mat.set_shader_parameter("depth_tex", ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_L8, vals)))
	mat.set_shader_parameter("box", Vector4(box.position.x / PX, box.position.y / PX, box.size.x / PX, box.size.y / PX))
	var q := PlaneMesh.new()
	q.size = box.size / PX
	var mi := MeshInstance3D.new()
	mi.name = "RiverWater"
	mi.mesh = q
	mi.material_override = mat
	mi.position = to3(box.get_center(), WATER_Y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if _canal:
		_canal_walls()


## The canal's walls (user request - "人工運河"): along both its banks, as far as the ground goes, a
## concrete wall down into the water, its top a kerb CANAL_KERB wide just over the quay - one mesh.
const CANAL_KERB := 0.36
const CANAL_KERB_UP := 0.07
const CANAL_FOOT := 0.55


func _canal_walls() -> void:
	var line := MapGenerator.river_line
	if line.size() < 2:
		return
	var land: Rect2 = _map_rect().grow(MARGIN * PX)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := LAND_Y + CANAL_KERB_UP
	var foot := WATER_Y - CANAL_FOOT
	for side in [-1.0, 1.0]:
		# (the bank: out from the middle, square to it, to where the water ends)
		var bank := PackedVector2Array()
		var outs := PackedVector2Array()
		for i in line.size():
			var along := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
			var n: Vector2 = along.orthogonal() * side
			var p := line[i]
			for _k in 300:
				if _depth(p + n * 2.0, _river_zones) < 0.0:
					break
				p += n * 2.0
			bank.append(p)
			outs.append(n)
		for i in bank.size() - 1:
			if not land.has_point(bank[i]) and not land.has_point(bank[i + 1]):
				continue
			var a := bank[i]
			var b := bank[i + 1]
			var na := outs[i] * CANAL_KERB * PX
			var nb := outs[i + 1] * CANAL_KERB * PX
			# (its face down into the water, its kerb's top, its land side down to the quay)
			_quad(st, to3(a, top), to3(b, top), to3(b, foot), to3(a, foot))
			_quad(st, to3(a + na, top), to3(b + nb, top), to3(b, top), to3(a, top))
			_quad(st, to3(a + na, LAND_Y - 0.05), to3(b + nb, LAND_Y - 0.05), to3(b + nb, top), to3(a + na, top))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "CanalWalls"
	mi.mesh = st.commit()
	var concrete := StandardMaterial3D.new()
	concrete.albedo_texture = load("res://assets/sprites/ground/sidewalk_albedo.png")
	concrete.normal_enabled = true
	concrete.normal_texture = load("res://assets/sprites/ground/sidewalk_normal.png")
	concrete.uv1_triplanar = true
	concrete.uv1_world_triplanar = true
	concrete.uv1_scale = Vector3.ONE * 0.6
	concrete.albedo_color = Color(0.82, 0.82, 0.8)
	concrete.roughness = 0.92
	concrete.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = concrete
	add_child(mi)


## A quad a-b-c-d (its corners in turn) into `st`.
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, b, c, a, c, d]:
		st.add_vertex(v)


## User request (the seaside): the sea - one surface for all of it, out past the map's edge on its
## side as far as can be seen (SEA_OUT m; SEA_ALONG m on along the coast past the map's ends), its
## depth the ground's (_sea_grid: in SEA_RANGE px - out onto the sand as far as the waves run up
## (GROUND_SHADER), clamped past the grid - the open sea deep, the coast running on straight). Shallow and clear a long way out over the sand (its seabed shelves
## gently: COAST_SHELF), turning to the deep sea's blue (SEA_DEEP_AT px out).
const SEA_OUT := 70.0
const SEA_ALONG := 50.0
const SEA_RANGE := Vector2(-140.0, 620.0)
const SEA_DEEP_AT := 480.0
const SEA_SHALLOW := Color(0.07, 0.19, 0.2)
const SEA_DEEP := Color(0.008, 0.03, 0.06)
const SEA_EDGE := Color(0.7, 0.85, 0.88)
const SEA_QUAD := 2.0


func _sea_surface(sh: Shader, waves: Texture2D) -> void:
	if _sea_grid.is_empty():
		return
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var vals := PackedFloat32Array()
	vals.resize(n.x * n.y)
	for k in n.x * n.y:
		vals[k] = clampf((_sea_grid[k] - SEA_RANGE.x) / (SEA_RANGE.y - SEA_RANGE.x), 0.0, 1.0)
	var img := Image.create_from_data(n.x, n.y, false, Image.FORMAT_RF, vals.to_byte_array())
	img.convert(Image.FORMAT_RH)
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_water_mats.append(mat)
	mat.set_shader_parameter("wave_tex", waves)
	mat.set_shader_parameter("moon_dir", MOON_DIR)
	var depth := ImageTexture.create_from_image(img)
	mat.set_shader_parameter("depth_tex", depth)
	# (the texture's texels on the grid's points)
	var box := Vector4(lo.x - CELL * 0.5, lo.y - CELL * 0.5, n.x * CELL, n.y * CELL)
	mat.set_shader_parameter("box", box)
	_sea_mat = mat
	mat.set_shader_parameter("rain_layers", RAIN_LAYERS_LOW if low_end() else 4)
	Surf.uniforms(mat)
	# (the ground's the same depth: the waves running up the sand - not up a cliff - and the sand
	# wet where they've been: SurfWetness)
	if _ground_mat != null and not _cliff:
		_ground_mat.set_shader_parameter("coast", 1.0)
		_ground_mat.set_shader_parameter("sea_tex", depth)
		_ground_mat.set_shader_parameter("sea_box", box)
		_ground_mat.set_shader_parameter("sea_range", SEA_RANGE)
		_ground_mat.set_shader_parameter("sand_dry", Surf.SAND_DRY)
		_ground_mat.set_shader_parameter("wet_dark", Surf.WET_DARK)
		_ground_mat.set_shader_parameter("wet_tint", Surf.WET_TINT)
		_ground_mat.set_shader_parameter("sheen", Surf.SHEEN)
		_ground_mat.set_shader_parameter("sheet_sheen", Surf.SHEET_SHEEN)
		_ground_mat.set_shader_parameter("sheet_deep", Surf.SHEET_DEEP)
		_ground_mat.set_shader_parameter("sheet_tint", Surf.SHEET_TINT)
		Surf.uniforms(_ground_mat)
		mat.set_shader_parameter("edge_fade", 46.0)
		_wetness = SurfWetness.new()
		_wetness.name = "SurfWetness"
		add_child(_wetness)
		_wetness.setup(_beach_band(), WET_TEXEL * (2.0 if _low else 1.0), depth, box, SEA_RANGE)
		_ground_mat.set_shader_parameter("wet_rect", _wetness.rect4())
		_wetness.step(0.0)
		_ground_mat.set_shader_parameter("wet_tex", _wetness.texture())
	mat.set_shader_parameter("depth_range", SEA_RANGE)
	mat.set_shader_parameter("deep_at", SEA_DEEP_AT)
	mat.set_shader_parameter("alpha_edge", 0.42)
	mat.set_shader_parameter("clear", 0.0032)
	mat.set_shader_parameter("sea", 1.0)
	mat.set_shader_parameter("deep", SEA_DEEP)
	mat.set_shader_parameter("shallow", SEA_SHALLOW)
	mat.set_shader_parameter("edge_tint", SEA_EDGE)
	# (the plane: the grid's area, out past it on the sea's side and along the coast)
	var side := MapGenerator.sea_side
	var area := Rect2(lo, Vector2(n) * CELL)
	var along := Vector2(absf(side.y), absf(side.x)) * SEA_ALONG
	area = area.grow_individual(along.x, along.y, along.x, along.y)
	area = area.grow_individual(SEA_OUT if side.x < 0.0 else 0.0, SEA_OUT if side.y < 0.0 else 0.0,
		SEA_OUT if side.x > 0.0 else 0.0, SEA_OUT if side.y > 0.0 else 0.0)
	var q := PlaneMesh.new()
	q.size = area.size
	# (fine enough for the swell to lift it: SEA_QUAD m)
	q.subdivide_width = int(area.size.x / SEA_QUAD)
	q.subdivide_depth = int(area.size.y / SEA_QUAD)
	var mi := MeshInstance3D.new()
	mi.name = "Sea"
	mi.mesh = q
	mi.material_override = mat
	mi.position = Vector3(area.get_center().x, WATER_Y, area.get_center().y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## How deep the pond is across its box (r: 0 at DEPTH_RANGE.x px out of the
## water, 1 at DEPTH_RANGE.y in).
const DEPTH_RANGE := Vector2(-20.0, 120.0)
const DEPTH_TEXEL := 6.0


func _depth_texture(zone: WaterZone, box: Rect2) -> Texture2D:
	var w := clampi(int(box.size.x / DEPTH_TEXEL), 8, 512)
	var h := clampi(int(box.size.y / DEPTH_TEXEL), 8, 512)
	var img := Image.create(w, h, false, Image.FORMAT_L8)
	for y in h:
		for x in w:
			var p := box.position + Vector2((x + 0.5) / w * box.size.x, (y + 0.5) / h * box.size.y)
			var d := zone.depth(p)
			img.set_pixel(x, y, Color.from_hsv(0, 0, clampf((d - DEPTH_RANGE.x) / (DEPTH_RANGE.y - DEPTH_RANGE.x), 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


## The sand's wetness (SurfWetness): a texel every WET_TEXEL m (twice that on a phone), over the
## band of the beach the waves reach (_beach_band).
const WET_TEXEL := 0.125
var _weather3d: Weather3D
var _wetness: SurfWetness
var _sea_mat: ShaderMaterial
var _wade: SurfWade


## The band of the beach the waves reach and a little more (3D x, z m): where the sea's depth is
## between a little out in the water and past the furthest a wave runs up.
func _beach_band() -> Rect2:
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var band := Rect2()
	var any := false
	for j in n.y:
		for i in n.x:
			var d: float = _sea_grid[j * n.x + i]
			if d > 40.0 or d < -(Surf.RUN_UP.y * 1.3 + 30.0):
				continue
			var q := lo + Vector2(i, j) * CELL
			if not any:
				band = Rect2(q, Vector2.ZERO)
				any = true
			else:
				band = band.expand(q)
	return band.grow(1.5) if any else Rect2(lo, Vector2(n) * CELL)


## The surf's clock on, into the sea's and the sand's shaders; the sand's wetness drawn on; the
## things in the waves' way moved by them, the spray off the cliff's rocks.
func _surf(delta: float) -> void:
	if _sea_mat == null:
		return
	Surf.advance(delta)
	_sea_mat.set_shader_parameter("surf_time", Surf.time)
	if _wetness != null and _ground_mat != null:
		_ground_mat.set_shader_parameter("surf_time", Surf.time)
		if _wetness.step(delta):
			_ground_mat.set_shader_parameter("wet_tex", _wetness.texture())
	if not _floaters.is_empty():
		_float_things(delta)
	if _spray != null and is_instance_valid(player):
		var near := to3(player.global_position)
		_spray.update(near, delta)
		_rocks_since += delta
		if _rocks_since > 0.5:
			_rocks_since = 0.0
			_near_rocks(near)


## User request (the sea cliff): the waves breaking on the rocks out in the sea and on the cliff's
## foot, their water flung up white (SurfSplash) - the rocks also given to the sea's shader (the
## foam about each, the wave broken up behind it: the nearest SEA_ROCKS, `rocks`) and its foot
## (`wall`). (The sandy beach's driftwood: _floaters, from _cover.)
const SEA_ROCKS := 24
## (the cliff's foot: a place the waves strike every this many m along)
const SPLASH_STEP := 4.0
var _spray: SurfSplash
## (Vector4: x, z, radius m, how much it stands up to the waves)
var _sea_rocks: Array = []
var _rocks_since := 0.0


func _surf_things() -> void:
	if not _cliff or _sea_mat == null or _sea_grid.is_empty():
		return
	var out := MapGenerator.sea_side if MapGenerator.sea_side != Vector2.ZERO else Vector2(0, 1)
	_spray = SurfSplash.new()
	_spray.name = "SurfSplash"
	add_child(_spray)
	_spray.setup(_low, 1 | CLIFF_LAYER)
	# (the rocks fallen out into the sea, and the blocks at the cliff's foot)
	for model in _fossil_models:
		var at := to2(model.position)
		var d := _sea_at(at)
		if d < 2.0:
			continue
		var aabb := _model_box(model as Node3D)
		var r := clampf(maxf(aabb.size.x, aabb.size.z) * 0.42, 0.4, 3.5)
		_sea_rocks.append(Vector4(model.position.x, model.position.z, r, 1.0))
		for mi in (model as Node3D).find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).layers = 1 | CLIFF_LAYER
		_spray.add_rock(Vector3(model.position.x, WATER_Y, model.position.z), r, out, d, aabb.end.y - WATER_Y)
	for mi in _cliff_rocks:
		var at := to2((mi as Node3D).position)
		var d := _sea_at(at)
		if d < 2.0:
			continue
		var aabb := (mi as MeshInstance3D).get_aabb()
		var r := clampf(maxf(aabb.size.x * (mi as Node3D).scale.x, aabb.size.z * (mi as Node3D).scale.z) * 0.42, 0.3, 2.5)
		_sea_rocks.append(Vector4((mi as Node3D).position.x, (mi as Node3D).position.z, r, 0.8))
		var top := ((mi as Node3D).global_transform * (mi as MeshInstance3D).get_aabb()).end.y
		_spray.add_rock(Vector3((mi as Node3D).position.x, WATER_Y, (mi as Node3D).position.z), r, out, d, top - WATER_Y)
	# (the foot of the cliff all along, where the sea meets the wall as it's built - its shoulders,
	# gullies and notch - facing out to sea)
	var every := maxi(1, roundi(SPLASH_STEP / CLIFF_STEP))
	for k in range(every / 2, _cliff_feet.size(), every):
		var at: Vector3 = _cliff_feet[k][0]
		var o: Vector2 = _cliff_feet[k][1]
		var on := at + Vector3(o.x, 0.0, o.y) * 0.12
		_spray.add_wall(Vector3(on.x, WATER_Y, on.z), o, maxf(_sea_at(to2(on)), 4.0))
	_sea_mat.set_shader_parameter("wall", 1.0)
	_near_rocks(to3(player.global_position) if is_instance_valid(player) else Vector3.ZERO)


## (the sea cliff) the nearest SEA_ROCKS of the rocks out in the sea, to the sea's shader.
func _near_rocks(near: Vector3) -> void:
	var by := _sea_rocks.duplicate()
	if by.size() > SEA_ROCKS:
		by.sort_custom(func(a: Vector4, b: Vector4) -> bool:
			return Vector2(a.x - near.x, a.y - near.z).length_squared() < Vector2(b.x - near.x, b.y - near.z).length_squared())
		by.resize(SEA_ROCKS)
	var packed := PackedVector4Array()
	for v in by:
		packed.append(v)
	while packed.size() < SEA_ROCKS:
		packed.append(Vector4(0, 0, 0, 0))
	_sea_mat.set_shader_parameter("rocks", packed)
	_sea_mat.set_shader_parameter("rock_count", mini(by.size(), SEA_ROCKS))


## A model's box (its meshes', in the world - scaled and turned as it stands).
func _model_box(model: Node3D) -> AABB:
	var box := AABB(model.global_position, Vector3.ZERO)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		box = box.merge((mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb())
	return box


## User request (the sandy beach): what lies where the waves run (the driftwood) moves with them -
## lifted a little and rocked as the water runs over it, carried up the sand as the water runs up
## and drawn back as it drains, left where the water leaves it; never far from where it lay
## (FLOAT_ROAM px). Out past the waves' lowest, it rides the swell.
const FLOAT_ROAM := 22.0
const FLOAT_LIFT := 0.07
## (each: {node, home: 2D, off: px from home, edge: the water's edge last frame (px), lift: m,
## yaw, y: over the ground (m), ph: its own rocking's})
var _floaters: Array = []


func _float_things(delta: float) -> void:
	if delta <= 0.0:
		return
	var up2 := -(MapGenerator.sea_side if MapGenerator.sea_side != Vector2.ZERO else Vector2(0, 1))
	for f in _floaters:
		var node := f.node as Node3D
		if not is_instance_valid(node):
			continue
		var p2: Vector2 = f.home + f.off
		var w := p2 / PX
		var shore := -_sea_at(p2)
		var e := Surf.edge(w)
		var de := e - float(f.edge)
		f.edge = e
		# (how much the water holds it: none at the very edge, all a hand's depth in)
		var over := e - shore
		var held := clampf((over - 2.0) / 14.0, 0.0, 1.0)
		if shore < -Surf.LOW:
			held = 1.0
		# (carried as the water goes - as fast as its edge near it, slower deeper in; a jump in the
		# edge (a new wave's count) isn't a flow)
		if absf(de) < 300.0 * delta + 2.0 and shore >= -Surf.LOW:
			var flow := de * held * 0.7 * (1.0 - 0.6 * clampf(over / 50.0, 0.0, 1.0))
			f.off = (f.off + up2 * flow).limit_length(FLOAT_ROAM)
			f.yaw = float(f.yaw) + flow * 0.006 * (1.0 if sin(float(f.ph)) > 0.0 else -1.0)
		# (drifting back a little toward where it lay while afloat - it doesn't wander off)
		f.off = (f.off as Vector2) * (1.0 - minf(0.05 * delta * held, 1.0))
		f.lift = move_toward(float(f.lift), held * FLOAT_LIFT, delta * (0.3 if held > float(f.lift) / FLOAT_LIFT else 0.12))
		var t := Surf.time + float(f.ph)
		var bob := held * (0.012 * sin(t * 2.3) + (Surf.HEIGHT * 0.4 * sin(TAU * Surf.crest(w, -shore)) if shore < -Surf.LOW else 0.0))
		var at2: Vector2 = f.home + f.off
		node.position = to3(at2, ground_y(at2) + float(f.y) + float(f.lift) + bob)
		var rock := held * 0.06
		node.rotation = Vector3(rock * sin(t * 1.7), float(f.yaw), rock * 0.7 * sin(t * 1.3 + 0.8))


const WATER_SHADER := """
shader_type spatial;
render_mode specular_schlick_ggx, depth_draw_always;
uniform sampler2D wave_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : filter_linear, repeat_disable;
uniform vec4 box;
// (px in from the shore the depth texture spans; how far out it's deep; how fast it turns from
// see-through at the edge - the sea's: further, clearer)
uniform vec2 depth_range = vec2(-20.0, 120.0);
uniform float deep_at = 90.0;
uniform float alpha_edge = 0.55;
uniform float clear = 0.06;
uniform vec3 deep : source_color = vec3(0.012, 0.03, 0.05);
uniform vec3 shallow : source_color = vec3(0.07, 0.13, 0.16);
uniform vec3 edge_tint : source_color = vec3(0.62, 0.78, 0.85);
uniform vec3 moon_dir = vec3(0.25, 0.22, -1.0);
uniform float ice = 0.0;
// (user report: the water's flecks bright on a dark night - the sky in it and the moon's glints as
// strong as the moon is now: _update_light sets it, 1 the evening's first light)
uniform float moon = 1.0;
// (user request: the water's black from the camera - where the float is can't be told from the
// bank: the traveller's own lamp shows in it. A warm sheen and glints on the waves round where
// they stand, as strong as the lamp burns - the night away from them as dark as it was.)
uniform vec3 lamp_at = vec3(0.0);
uniform float lamp = 0.0;
// (the sea's waves - Surf's: rolling in toward the shore, each its own size, lifting the surface
// as they come, breaking white in the shallows - the bigger further out - and running on to the
// water's edge as a bore of foam, its froth left drifting and breaking up behind it)
uniform float sea = 0.0;
uniform vec3 foam_tint : source_color = vec3(0.8, 0.88, 0.9);
// (the beach's: the water thinning to nothing over this many px at its edge, where the sand's own
// sheet of water takes over - none against a cliff)
uniform float edge_fade = 0.0;
// (the sea cliff's: the waves breaking white on its foot - `wall`; and the rocks out in the water
// (x, z, radius m, how much they stand up to the waves): foam about each, flung wide as a crest
// breaks on it)
uniform float wall = 0.0;
uniform vec4 rocks[24];
uniform int rock_count = 0;
// (user request: in the rain the water's struck by it, as real water is - each drop a fleck where it
// lands and a ring spreading out from it and fading; a drizzle's few and far between, a storm's
// crowding the whole surface and roughening it: `rain` 0 dry .. 1 a storm, eased in and out with the
// weather - Weather3D.rain; `rain_layers` how many grids of drops there are at most, fewer on a phone)
uniform float rain = 0.0;
uniform int rain_layers = 4;
varying vec3 wpos;
""" + Surf.GLSL + """
// (a drop's cell, m; how often a drop falls in each, s; how far its ring spreads, m; the ring's
// ripples - their spacing (rad per m) and how wide the band of them is, m)
const float RAIN_CELL = 1.0;
const float RAIN_PERIOD = 1.05;
const float RAIN_SPREAD = 0.24;
const float RAIN_K = 105.0;
const float RAIN_W = 0.04;
vec3 rain_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.xxy + q.yzz) * q.zyx);
}
// The rain on the water at `xz` (m): its rings' slope (x, z - the way the surface leans) and how
// brightly their crests and the drops' flecks catch the light.
vec3 rain_rings(vec2 xz) {
	vec3 acc = vec3(0.0);
	// (as many drops as the rain's heavy: whole grids of them in a storm, a scatter in a drizzle)
	float dens = rain * 3.4;
	for (int l = 0; l < rain_layers; l++) {
		float fl = float(l);
		float on = clamp(dens - fl, 0.0, 1.0);
		if (on <= 0.0) { break; }
		// (each grid its own, turned and shifted - no rows of rings)
		float a = fl * 2.39996 + 0.4;
		mat2 rot = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		vec2 p = rot * xz / RAIN_CELL + vec2(fl * 0.37, fl * 0.61);
		vec2 id = floor(p);
		float ph = TIME / RAIN_PERIOD + rain_hash(id + fl * 19.7).z;
		float n = floor(ph);
		float t = ph - n;
		// (each fall its own drop somewhere new in the cell, or none)
		vec3 k = rain_hash(id * 1.7 + vec2(n * 0.613, n * 1.37) + fl * 3.1);
		if (k.z > on) { continue; }
		vec2 rel = (fract(p) - (0.3 + 0.4 * k.xy)) * RAIN_CELL;
		float dist = length(rel);
		float x = dist - RAIN_SPREAD * sqrt(t);
		float fade = (1.0 - t) * (1.0 - t);
		float env = exp(-x * x / (RAIN_W * RAIN_W)) * fade;
		// (the ring's slope across it - a ripple or two in a soft band, out from where it struck)
		float sl = (-sin(x * RAIN_K) - 2.0 * x / (RAIN_W * RAIN_W * RAIN_K) * cos(x * RAIN_K)) * env;
		vec2 dir = dist > 0.0001 ? rel / dist : vec2(0.0);
		acc.xy += (dir * sl) * rot;
		acc.z += max(cos(x * RAIN_K), 0.0) * env;
		// (the drop itself: a bright fleck where it struck, there and gone)
		acc.z += (1.0 - smoothstep(0.0, 0.03 + 0.03 * t, dist)) * (1.0 - smoothstep(0.0, 0.12, t)) * 1.6;
	}
	return acc;
}
float sea_d(vec2 xz) { return mix(depth_range.x, depth_range.y, textureLod(depth_tex, (xz - box.xy) / box.zw, 0.0).r); }
// (smoothly - its slope with no steps at the texels)
float sea_ds(vec2 xz) { return mix(depth_range.x, depth_range.y, surf_smooth(depth_tex, (xz - box.xy) / box.zw)); }
// The swell at `w` `d` px out: where in its wave (s: 0 its crest, the long back behind it, the face
// before it toward 1), that wave's size, how far out it breaks (px) - and how high it lifts the
// water here (m).
float surf_swell(vec2 w, float d, out float s, out float size, out float brk, out float dhds, out float amp) {
	float x = d / surf_len + surf_phase(w);
	s = fract(x);
	// (this wave's size behind its crest, the next one's on its face - eased between in the trough)
	size = mix(surf_size(floor(x)), surf_size(floor(x) + 1.0), smoothstep(0.35, 0.75, s));
	brk = mix(55.0, 165.0, size);
	// (its face - shoreward of the crest - steepening as it comes into the shallows: a quarter of it
	// out at sea, a tenth as it's about to break)
	float face = mix(0.16, 0.32, smoothstep(brk * 0.8, brk * 2.6, d));
	// (one smooth swell: a cosine, its face squeezed short and its back drawn long - the crest
	// peaked a little but rounded, no crease at the crest or in the trough (where a sharp profile
	// lit as hard lines and corners))
	float q = s > 1.0 - face ? 0.5 + 0.5 * (s - (1.0 - face)) / face : 0.5 * s / (1.0 - face);
	float dq = s > 1.0 - face ? 0.5 / face : 0.5 / (1.0 - face);
	float c = 0.5 + 0.5 * cos(6.2832 * q);
	float h = pow(c, 1.5);
	float dh = -1.5 * pow(c, 0.5) * 3.1416 * sin(6.2832 * q) * dq;
	// (higher as the water shallows, then down once broken - and none at the very edge, where it
	// runs up the sand instead)
	float shoal = smoothstep(22.0, 70.0, d) * (1.0 + 0.7 * (1.0 - smoothstep(brk, brk + 140.0, d))) * (1.0 - 0.6 * smoothstep(320.0, 620.0, d));
	shoal *= mix(0.4, 1.0, smoothstep(brk * 0.45, brk, d));
	amp = surf_height * (0.45 + 0.75 * size) * shoal;
	dhds = amp * dh;
	return amp * (h - 0.3);
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (sea > 0.5) {
		float s; float size; float brk; float dh; float amp;
		float lift = surf_swell(wpos.xz, sea_ds(wpos.xz), s, size, brk, dh, amp);
		VERTEX.y += lift;
		wpos.y += lift;
	}
}
void fragment() {
	vec2 buv = (wpos.xz - box.xy) / box.zw;
	// px in from the shore (DEPTH_RANGE) - the sea's smoothly: its edge with no corners
	float d = mix(depth_range.x, depth_range.y, sea > 0.5 ? surf_smooth(depth_tex, buv) : texture(depth_tex, buv).r);
	if (d < -2.0) { discard; }
	vec2 uv = wpos.xz * 0.05;
	vec3 nm;
	// (the rain's rings, frozen over where the ice is - none on it)
	vec3 rr = rain > 0.001 ? rain_rings(wpos.xz) * (1.0 - ice * (1.0 - smoothstep(14.0, 44.0, d))) : vec3(0.0);
	if (sea > 0.5) {
		// (the sea's surface: the swell's long tilt above all (below), then a weak middling ripple and a
		// weaker small one, each its own size, way and pace - no close, bright repeating streaks)
		vec3 m1 = texture(wave_tex, wpos.xz * 0.026 + vec2(TIME * 0.004, TIME * 0.0025)).rgb * 2.0 - 1.0;
		vec3 m2 = texture(wave_tex, mat2(vec2(0.8, -0.6), vec2(0.6, 0.8)) * wpos.xz * 0.083 - vec2(TIME * 0.012, -TIME * 0.008)).rgb * 2.0 - 1.0;
		vec3 m3 = texture(wave_tex, mat2(vec2(0.28, 0.96), vec2(-0.96, 0.28)) * wpos.xz * 0.26 + vec2(TIME * 0.031, TIME * 0.019)).rgb * 2.0 - 1.0;
		nm = normalize(vec3(m1.xy * 0.55 + m2.xy * 0.3 + m3.xy * 0.15, 1.0)) * 0.5 + 0.5;
		nm.xy -= rr.xy * 0.22;
		NORMAL_MAP = nm;
		NORMAL_MAP_DEPTH = 0.2;
	} else {
		vec3 a = texture(wave_tex, uv + vec2(TIME * 0.012, TIME * 0.006)).rgb;
		vec3 b = texture(wave_tex, uv * 1.7 - vec2(TIME * 0.009, -TIME * 0.011)).rgb;
		nm = normalize(mix(a, b, 0.5));
		nm.xy -= rr.xy * 0.16;
		NORMAL_MAP = nm;
		NORMAL_MAP_DEPTH = 0.3;
	}
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float deepness = smoothstep(4.0, deep_at, d);
	vec3 col = mix(shallow, deep, deepness);
	// the wet line along the shore, breathing a little (the ponds')
	float line = (1.0 - smoothstep(0.0, 7.0, abs(d - 3.0))) * (0.75 + 0.25 * sin(TIME * 1.3 + wpos.x * 0.7 + wpos.z * 0.5)) * (1.0 - sea);
	vec3 swell = vec3(0.0);
	float foam = 0.0;
	float fade = 1.0;
	if (sea > 0.5) {
		float s; float size; float brk;
		float dhds; float amp;
		float lift = surf_swell(wpos.xz, d, s, size, brk, dhds, amp);
		// (the surface's tilt from the swell: its own slope (no step across a crest into the next wave),
		// along the depth's smooth slope - its way out eased onto the map's where the depth is flat, not
		// flipped there)
		vec2 e = vec2(0.5, 0.0);
		vec2 grad = vec2(sea_ds(wpos.xz + e.xy) - d, sea_ds(wpos.xz + e.yx) - d) / 0.5;
		vec2 out_dir = normalize(grad + surf_out * 0.6);
		float slope = dhds * max(dot(grad, out_dir), 0.0) / surf_len;
		swell = vec3(-out_dir.x, 0.0, -out_dir.y) * slope * 2.0;
		// (lit as the surface leans: the moon and the lamp on the swell's own slopes)
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-out_dir.x * slope * 1.6, 1.0, -out_dir.y * slope * 1.6)), 0.0)).xyz);
		// its shape seen from above, gently: the crest's top catching a little light, the trough a
		// little darker - its slopes lit by the light itself (no painted dark band before the crest)
		float hn = lift / max(amp, 0.001);
		float ridge = smoothstep(0.35, 0.66, hn);
		float trough = smoothstep(-0.12, -0.3, hn);
		float vis = mix(1.0, 0.55, deepness);
		col *= 1.0 + (0.32 * ridge - 0.12 * trough) * vis;
		// breaking: past its breaking depth the crest turns white - the top of its face, thick and thin
		// with holes in it; behind it a lace of froth, drawn out and breaking up as the wave goes on,
		// thinning to nothing; on to the edge as the bore that runs up the sand
		float broke = 1.0 - smoothstep(brk * 0.85, brk * 1.05, d);
		// (the froth left behind the crest: a short way back, thinning fast - the water clear behind it,
		// the swell's own shape showing there; nothing on a wave that hasn't broken yet)
		float behind = s < 0.5 ? 1.0 - smoothstep(0.02, 0.22, s) : 0.0;
		float age = s < 0.5 ? s : 0.0;
		vec2 across = vec2(-surf_out.y, surf_out.x);
		// (its pattern on the water's own place, each wave's its own - the moving crest shows it)
		vec2 fq = vec2(dot(wpos.xz, across) * 1.1, -dot(wpos.xz, surf_out) * 1.1) + vec2(floor(d / surf_len + surf_phase(wpos.xz) + 0.5) * 3.7, 0.0);
		float froth = surf_froth(fq);
		float crest = smoothstep(0.95, 1.0, s) + (1.0 - smoothstep(0.0, 0.035 + 0.07 * (1.0 - d / max(brk, 1.0)), s));
		float body = crest * surf_lace(fq * 1.6, 0.0);
		float lace = behind * surf_lace(fq * 1.6 + vec2(2.1, 0.0), 0.3 + 2.5 * age);
		// (against a cliff the water's deep to its foot: the waves break on the rock, not before it)
		if (wall > 0.5) {
			broke *= 1.0 - smoothstep(16.0, 44.0, d);
		}
		// (thicker the shallower it's broken - the main wave in the surf)
		// (where it starts to break, thickest - the crest tumbling over)
		float onset = smoothstep(brk * 1.05, brk * 0.8, d) * (1.0 - smoothstep(brk * 0.5, brk * 0.8, d));
		foam = broke * max(body * (1.0 + 0.6 * onset), lace * 0.6) * (1.0 - 0.45 * smoothstep(0.0, max(brk, 1.0), d));
		// (what a wave leaves where it struck rock: froth lingering longer than in the open, swirling
		// back out)
		float resid = s < 0.6 ? 1.0 - smoothstep(0.03, 0.5, s) : 0.0;
		// (the cliff's foot: each crest breaking white on the rock, the froth drawn back out after,
		// thinning and breaking up)
		if (wall > 0.5) {
			float hit = (1.0 - smoothstep(6.0, 20.0 + 34.0 * age, d)) * (smoothstep(0.9, 1.0, s) + resid);
			foam = max(foam, hit * surf_lace(fq * 1.6 + vec2(7.7, 3.1), 0.15 + 0.9 * age));
		}
		// (the rocks out in it: foam about each, flung wide as a crest breaks on it, settling back)
		// (and in its lee the crest broken up: white water trailing in behind it as the wave passes,
		// spreading and thinning)
		for (int i = 0; i < rock_count; i++) {
			vec4 rk = rocks[i];
			vec2 rel = wpos.xz - rk.xy;
			float dist = length(rel) - rk.z;
			float ahead = -dot(rel, surf_out);
			float lee = step(0.0, ahead) * (1.0 - smoothstep(rk.z * 0.6, rk.z * 1.3 + ahead * 0.3, abs(dot(rel, across))))
				* (1.0 - smoothstep(0.0, 3.0 + rk.z * 3.0, ahead));
			if (dist < 3.5 || lee > 0.0) {
				float pulse = (smoothstep(0.92, 1.0, s) * 0.6 + resid) * rk.w;
				float collar = 1.0 - smoothstep(0.0, 0.45 + 2.4 * pulse, dist);
				// (round the rock, its froth swirling back off it as the wave goes on)
				vec2 pr = vec2(atan(rel.y, rel.x) * (rk.z + 1.0) * 1.3 + s * 2.2, dist * 1.8 - s * 1.5) + vec2(rk.x, rk.y) * 0.37;
				foam = max(foam, collar * surf_lace(pr, 0.2 + 0.7 * s) * (0.45 + 0.55 * pulse));
				foam = max(foam, lee * rk.w * (smoothstep(0.88, 1.0, s) + behind) * surf_lace(fq * 1.6 + vec2(5.3, 1.7), 0.25 + 0.8 * age));
			}
		}
		foam = clamp(foam * surf_foam, 0.0, 1.0);
		col += vec3(0.0, 0.012, 0.014) * ridge * vis;
		// (the edge: the water thinning onto the sand - the sand's own sheet takes it from there)
		// (over a long way, softly - the sea's green and the sheet's clear water meeting with no line)
		fade = edge_fade > 0.0 ? smoothstep(-1.0, edge_fade, d) * smoothstep(-1.0, edge_fade * 0.5, d) : 1.0;
	}
	ALBEDO = mix(col, edge_tint * 0.35, line * 0.6);
	ALBEDO = mix(ALBEDO, foam_tint * mix(0.42, 0.36, sea), foam * 0.75);
	vec3 wn = normalize(vec3((nm.x - 0.5) * mix(0.5, 0.22, sea), 1.0, (nm.y - 0.5) * mix(0.5, 0.22, sea)) + swell - vec3(rr.x, 0.0, rr.y) * 0.25);
	vec3 vn = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	vec3 r = reflect(-VIEW, vn);
	vec3 m = normalize((VIEW_MATRIX * vec4(normalize(moon_dir), 0.0)).xyz);
	// (the moon's glints - softer and fewer on the sea)
	float g = pow(max(dot(r, m), 0.0), mix(140.0, 60.0, sea)) * mix(0.35, 0.12, sea);
	// (a faint night sky in it, more at a glance)
	EMISSION = vec3(0.03, 0.045, 0.07) * fres * moon + vec3(0.6, 0.7, 0.85) * g * moon * moon + edge_tint * line * 0.035 * mix(0.35, 1.0, moon);
	// (user report: two reflections of the lamp, one spread and one sharp - this glint of its own
	// and the light's own highlight: only the light's highlight now, sharp where a reflection is,
	// and here just the lamp's warm light on the water round it, no spot of its own)
	vec3 to_lamp = lamp_at - wpos;
	float near = lamp * exp(-dot(to_lamp.xz, to_lamp.xz) / 70.0);
	EMISSION += vec3(1.0, 0.76, 0.42) * near * mix(0.05 + 0.12 * fres, 0.025 + 0.05 * fres, sea) + edge_tint * line * 0.16 * near;
	// (its foam the brightest thing on the night sea - its breaking crests seen away from the lamp too)
	EMISSION += foam_tint * foam * (mix(0.02, 0.06, sea) * mix(0.35, 1.0, moon) + mix(0.22, 0.1, sea) * near);
	// (the sea's a little less glassy than the ponds - the lamp a soft gleam on it, not a scatter of
	// sparks)
	ROUGHNESS = mix(mix(0.06, 0.26, sea), 0.5, foam);
	// (the lamp's gleam on the sea softer at its peak - warm, the water's own detail seen through it)
	SPECULAR = mix(0.75, 0.5, sea);
	METALLIC = 0.15;
	// (its foam faded with it at the beach's edge too - the sand's own foam takes over there: never
	// two layers of it)
	ALPHA = max(clamp(alpha_edge + d * clear, 0.0, 0.97), clamp(foam * 0.75, 0.0, 0.97)) * fade;
	// ice: a frozen fringe round the shore, its edge broken by the waves' pattern
	float fringe = (1.0 - smoothstep(14.0, 38.0 + nm.x * 24.0, d)) * ice;
	ALBEDO = mix(ALBEDO, vec3(0.74, 0.86, 0.94), fringe * 0.9);
	ALPHA = mix(ALPHA, 0.98, fringe);
	ROUGHNESS = mix(ROUGHNESS, 0.12, fringe);
	EMISSION += vec3(0.08, 0.1, 0.14) * fringe * mix(0.3, 1.0, moon);
	// (the rain: its rings' crests and the drops' flecks catching the sky's faint light and the lamp's,
	// the surface roughened by it - a storm's greyed, a drizzle's still glassy between the drops)
	float struck = clamp(rr.z, 0.0, 2.0) * (1.0 - foam) * (1.0 - fringe);
	EMISSION += vec3(0.52, 0.62, 0.78) * struck * (0.01 + 0.018 * moon + 0.14 * near);
	ROUGHNESS = mix(ROUGHNESS, 0.16, rain * 0.5 * (1.0 - fringe));
}
"""


# ---------------------------------------------------------------- the props

func _docks() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.3, 0.2, 0.12)
	wood.roughness = 0.9
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.16, 0.11, 0.07)
	for n in get_tree().get_nodes_in_group("walkways"):
		var dock := n as Dock
		if dock == null:
			continue
		if dock.bridge != "":
			_bridge(dock, wood, dark)
			continue
		if dock._is_boat:
			var boat := CampModel.make("boat")
			if boat != null:
				boat.position = to3(dock.global_position, WATER_Y - 0.5)
				boat.scale = Vector3.ONE * 0.6
				boat.rotation.y = {"up": 0.0, "down": PI, "left": PI * 0.5, "right": -PI * 0.5}.get(dock.bow, 0.0)
				add_child(boat)
			continue
		var r: Rect2 = dock.walk_rect
		if r.size == Vector2.ZERO:
			continue
		var stairs := dock.descend != ""
		var size := r.size / PX
		var centre := to3(r.get_center())
		var vertical := size.y > size.x
		if stairs:
			# (user report: the second flight was a thin strip - the steps,
			# nearly square, were laid the wrong way across; they run the way
			# they lead down)
			vertical = dock.descend == "up" or dock.descend == "down"
		var along := size.y if vertical else size.x
		var across := size.x if vertical else size.y
		if stairs:
			# Steps down to the water, the way they lead.
			var steps := 5
			var dir: Vector2 = {"up": Vector2(0, -1), "down": Vector2(0, 1), "left": Vector2(-1, 0), "right": Vector2(1, 0)}.get(dock.descend, Vector2.DOWN)
			for k in steps:
				var t := (k + 0.5) / steps
				var at := r.get_center() + dir * (t - 0.5) * (r.size.y if vertical else r.size.x)
				var step := MeshInstance3D.new()
				var b := BoxMesh.new()
				b.size = Vector3(across if vertical else along / steps, 0.08, along / steps if vertical else across)
				step.mesh = b
				step.material_override = wood
				step.position = to3(at, lerpf(DECK_Y, WATER_Y + 0.02, t) - 0.04)
				add_child(step)
			_walk.append([r, (DECK_Y + WATER_Y) * 0.5])
			continue
		var count := int(along / 0.32)
		for k in count:
			var plank := MeshInstance3D.new()
			var b := BoxMesh.new()
			var off := -along * 0.5 + (k + 0.5) * along / count
			b.size = Vector3(across, 0.06, 0.28) if vertical else Vector3(0.28, 0.06, across)
			plank.mesh = b
			plank.material_override = wood if k % 3 != 1 else dark
			plank.position = centre + (Vector3(0, 0, off) if vertical else Vector3(off, 0, 0)) + Vector3(0, DECK_Y - 0.03, 0)
			plank.rotation.y = _rng.randf_range(-0.02, 0.02)
			add_child(plank)
		for k in int(along / 1.6) + 1:
			for side in [-0.5, 0.5]:
				var post := MeshInstance3D.new()
				var c := CylinderMesh.new()
				c.top_radius = 0.07
				c.bottom_radius = 0.08
				c.height = 1.6
				post.mesh = c
				post.material_override = dark
				var a := -along * 0.5 + k * 1.6
				post.position = centre + (Vector3(side * across, -0.45, a) if vertical else Vector3(a, -0.45, side * across))
				add_child(post)
		_walk.append([r, DECK_Y])


## User request: "可以走上去的橋" - a bridge over the water, bank to bank (Dock.setup_bridge; the
## map's narrowest fitting crossing): the remade red arch ("jp_bridge" - its length and its deck's
## heights along it in jp_assets.json, stretched to the crossing, its arch with it up to
## BRIDGE_UP_MOST, as wide as BRIDGE_WIDE; arches end to end over a long one), or one of our own on
## an arch BRIDGE_RISE of its length high (at most BRIDGE_TOP): planks on two stringers, posts and a
## handrail each side, piles down into the water ("wood"); thick stone slabs between low parapets, a
## stone foot at each bank ("stone"). Walked as it's built: its _walk entry carries its deck's heights end to end, so
## ground_y takes whoever crosses up the arch and down again (the map's rails keep them on it).
const BRIDGE_WIDE := 2.6
const BRIDGE_UP_MOST := 1.25
const BRIDGE_ARCH_MOST := 1.6
const BRIDGE_RISE := 0.075
const BRIDGE_TOP := 1.1
## (our own bridges: how many deck heights are kept end to end; plank, slab and post spacing (m);
## the rail's and parapet's height (m))
const BRIDGE_STEPS := 21
const BRIDGE_PLANK := 0.3
const BRIDGE_SLAB := 0.6
const BRIDGE_POST := 1.5
const BRIDGE_RAIL := 0.95
const BRIDGE_PARAPET := 0.55


func _bridge(dock: Dock, wood: Material, dark: Material) -> void:
	var a: Vector2 = dock.bridge_ends[0]
	var b: Vector2 = dock.bridge_ends[1]
	var long := a.distance_to(b) / PX
	var vertical := absf(b.y - a.y) > absf(b.x - a.x)
	# (its own frame: along z, from the first end at -long/2 to the other at +long/2)
	var holder := Node3D.new()
	holder.name = "Bridge"
	holder.position = to3((a + b) * 0.5, LAND_Y)
	holder.rotation.y = 0.0 if vertical else PI * 0.5
	add_child(holder)
	var heights := PackedFloat32Array()
	if dock.bridge == "jp_bridge":
		# (a long crossing - a big pond's - two or more arches end to end, each about as long as made
		# up to BRIDGE_ARCH_MOST times, so its boards and rails aren't stretched past looking like them)
		var info := Ruin.info("jp_bridge")
		var deck: Dictionary = info.get("deck", {})
		var made: Array = deck.get("profile", [0.0, 0.0])
		var made_long := float(deck.get("long", 9.0))
		var arches := maxi(1, ceili(long / (made_long * BRIDGE_ARCH_MOST)))
		var each := long / arches
		var k := each / made_long
		var up := minf(k, BRIDGE_UP_MOST)
		for i in arches:
			var model: Node3D = (load(Ruin.path_of("jp_bridge")) as PackedScene).instantiate()
			model.scale = Vector3(BRIDGE_WIDE / float((info.get("size", [3.5]) as Array)[0]), up, k)
			model.position.z = -long * 0.5 + each * (i + 0.5)
			holder.add_child(model)
			for j in made.size():
				if i == 0 or j > 0:
					heights.append(float(made[j]) * up)
	else:
		var rise := minf(long * BRIDGE_RISE, BRIDGE_TOP)
		for i in BRIDGE_STEPS:
			var t := float(i) / (BRIDGE_STEPS - 1)
			heights.append(rise * 4.0 * t * (1.0 - t))
		if dock.bridge == "stone" or dock.bridge == "concrete":
			_stone_bridge(holder, long, heights, dock.bridge == "concrete")
		else:
			_wood_bridge(holder, long, heights, wood, dark)
	_walk.append([dock.walk_rect, LAND_Y, {"from": a, "to": b, "heights": heights}])


## The deck's height over its ends at `p` (2D) - along the bridge, between its kept heights.
static func _deck_rise(deck: Dictionary, p: Vector2) -> float:
	var a: Vector2 = deck.from
	var b: Vector2 = deck.to
	var h: PackedFloat32Array = deck.heights
	var t := clampf((p - a).dot(b - a) / maxf((b - a).length_squared(), 1.0), 0.0, 1.0)
	var f := t * (h.size() - 1)
	var i := mini(int(f), h.size() - 2)
	return lerpf(h[i], h[i + 1], f - i)


## A point on a bridge's deck in its own frame (`z` along it, m; `heights` end to end).
static func _deck_at(z: float, long: float, heights: PackedFloat32Array) -> float:
	var f := clampf(z / long + 0.5, 0.0, 1.0) * (heights.size() - 1)
	var i := mini(int(f), heights.size() - 2)
	return lerpf(heights[i], heights[i + 1], f - i)


## A box from `p` to `q` (the bridge's frame), `w` across and `h` thick below the line between them.
func _bridge_beam(holder: Node3D, p: Vector3, q: Vector3, w: float, h: float, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	var d := q - p
	box.size = Vector3(w, h, Vector2(d.z, d.y).length())
	mi.mesh = box
	mi.material_override = mat
	mi.position = (p + q) * 0.5 - Vector3(0, h * 0.5, 0)
	mi.rotation.x = -atan2(d.y, d.z)
	holder.add_child(mi)


func _wood_bridge(holder: Node3D, long: float, heights: PackedFloat32Array, wood: Material, dark: Material) -> void:
	var half := BRIDGE_WIDE * 0.5
	var n := maxi(int(long / BRIDGE_PLANK), 8)
	for k in n:
		var z0 := -long * 0.5 + long * k / n
		var z1 := z0 + long / n * 0.9
		_bridge_beam(holder, Vector3(0, _deck_at(z0, long, heights), z0), Vector3(0, _deck_at(z1, long, heights), z1),
				BRIDGE_WIDE - _rng.randf_range(0.0, 0.12), 0.06, wood if k % 3 != 1 else dark)
	var segs := maxi(int(long / BRIDGE_SLAB), 6)
	var posts := maxi(int(round(long / BRIDGE_POST)), 3)
	for side in [-1.0, 1.0]:
		var x: float = side * (half - 0.12)
		# (the stringers under the planks, the handrail on its posts)
		for k in segs:
			var z0 := -long * 0.5 + long * k / segs
			var z1 := z0 + long / segs
			_bridge_beam(holder, Vector3(x, _deck_at(z0, long, heights) - 0.06, z0),
					Vector3(x, _deck_at(z1, long, heights) - 0.06, z1), 0.14, 0.2, dark)
		for k in posts:
			var z0 := -long * 0.5 + 0.15 + (long - 0.3) * k / (posts - 1)
			var z1 := -long * 0.5 + 0.15 + (long - 0.3) * (k + 1) / (posts - 1)
			var y0 := _deck_at(z0, long, heights)
			var post := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.1, BRIDGE_RAIL, 0.1)
			post.mesh = box
			post.material_override = dark
			post.position = Vector3(x, y0 + BRIDGE_RAIL * 0.5, z0)
			holder.add_child(post)
			if k < posts - 1:
				_bridge_beam(holder, Vector3(x, y0 + BRIDGE_RAIL, z0), Vector3(x, _deck_at(z1, long, heights) + BRIDGE_RAIL, z1),
						0.08, 0.08, wood)
				var zm := (z0 + z1) * 0.5
				_bridge_beam(holder, Vector3(x, y0 + BRIDGE_RAIL * 0.5, z0), Vector3(x, _deck_at(z1, long, heights) + BRIDGE_RAIL * 0.5, z1),
						0.05, 0.05, dark)
				# (the piles: down into the water under the middle of the span, not on the banks)
				if absf(zm) < long * 0.32:
					var pile := MeshInstance3D.new()
					var c := CylinderMesh.new()
					c.top_radius = 0.08
					c.bottom_radius = 0.09
					var top := _deck_at(zm, long, heights) - 0.2
					c.height = top - (WATER_Y - LAND_Y) + 1.2
					pile.mesh = c
					pile.material_override = dark
					pile.position = Vector3(x, top - c.height * 0.5, zm)
					holder.add_child(pile)


func _stone_bridge(holder: Node3D, long: float, heights: PackedFloat32Array, concrete := false) -> void:
	# (the city canal's ("concrete"): the same shape in poured concrete - its deck the pavement's
	# slabs, its parapets plain and pale)
	var surface := "sidewalk" if concrete else "flagstone"
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = load("res://assets/sprites/ground/%s_albedo.png" % surface)
	stone.normal_enabled = true
	stone.normal_texture = load("res://assets/sprites/ground/%s_normal.png" % surface)
	stone.uv1_triplanar = true
	stone.uv1_world_triplanar = true
	stone.uv1_scale = Vector3.ONE * 0.5
	stone.roughness = 0.95
	var wall := stone.duplicate() as StandardMaterial3D
	wall.albedo_color = Color(0.86, 0.86, 0.84) if concrete else Color(0.78, 0.76, 0.72)
	var half := BRIDGE_WIDE * 0.5
	var n := maxi(int(long / BRIDGE_SLAB), 8)
	for k in n:
		var z0 := -long * 0.5 + long * k / n
		var z1 := z0 + long / n
		var y0 := _deck_at(z0, long, heights)
		var y1 := _deck_at(z1, long, heights)
		_bridge_beam(holder, Vector3(0, y0, z0), Vector3(0, y1, z1), BRIDGE_WIDE, 0.38, stone)
		for side in [-1.0, 1.0]:
			_bridge_beam(holder, Vector3(side * (half - 0.1), y0 + BRIDGE_PARAPET, z0),
					Vector3(side * (half - 0.1), y1 + BRIDGE_PARAPET, z1), 0.22, BRIDGE_PARAPET, wall)
	# (a stone foot on each bank, down into the ground and the water's edge)
	for end in [-1.0, 1.0]:
		var foot := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(BRIDGE_WIDE + 0.3, 1.2, 1.4)
		foot.mesh = box
		foot.material_override = wall
		foot.position = Vector3(0, -0.62, end * (long * 0.5 - 0.5))
		holder.add_child(foot)


## The map's trees as the camp's pines; its rocks, bushes and turning
## stones as the trial's nature models; and a wall of pines round the edge.
func _trees_and_rocks() -> void:
	# (the map style's trees - the pines, or its own: MapTree.kinds_for, the autumn wood's bare
	# ones; the edge's wall the same kinds, the pines' with the tallest, pine_a)
	var pines: Array = []
	for k in MapTree.kinds_for(MapGenerator.current_theme):
		if not k in pines:
			pines.append(k)
	if pines == MapTree.PINES:
		pines = ["pine_a", "pine_b", "pine_c"]
	if _desert or MapTree.OPEN_KINDS.has(MapGenerator.current_theme):
		# (out on the desert's edge, dead trees - its palms by the water; the Chinese village's edge its
		# maples and pines, its willows by the water)
		pines = MapTree.open_for(MapGenerator.current_theme).duplicate()
	var meshes := {}
	var spots := {}
	for p in pines:
		meshes[p] = _faded(CampModel.tree_mesh(p))
		spots[p] = []
	# (each the tree its 2D trunk was sized for - MapTree.kind, tree_scale:
	# the trunk's base as wide as its solid one, its branches over the head)
	for t in get_tree().get_nodes_in_group("trees"):
		var tree := t as Node2D
		if tree == null:
			continue
		var kind: String = str(tree.get("kind")) if tree.get("kind") != null else "pine_b"
		if not meshes.has(kind):
			meshes[kind] = _faded(CampModel.tree_mesh(kind))
		var mi := MeshInstance3D.new()
		mi.mesh = meshes[kind]
		var s: float = float(tree.get("tree_scale")) if tree.get("tree_scale") != null else 0.9
		mi.scale = Vector3(s, s, s)
		mi.rotation.y = _rng.randf() * TAU
		mi.position = to3(tree.global_position, land_y(tree.global_position) - (0.08 if _desert else 0.0))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mi)
		_trees.append([tree, mi])
		if tree.has_signal("chopped_by"):
			tree.connect("chopped_by", _shake_tree.bind(mi, kind))
			if _flock != null:
				tree.connect("chopped_by", _flock.chopped.bind(mi, tree))
	# The edge: a wall of tall pines, thick, from a little in over it out
	# past where the map ends (no shadows: the moon's are only near anyway).
	var rect := _map_rect()
	var inner := rect.grow(-BORDER_IN * PX)
	var made := 0
	# (the desert's edge is its tall dunes (_dune): only a few trees out on them)
	while made < (BORDER_TREES_DESERT if _desert else (BORDER_TREES * 7 / 10 if _coast else BORDER_TREES)):
		var p := Vector2(_rng.randf_range(rect.position.x - BORDER_DEPTH * PX, rect.end.x + BORDER_DEPTH * PX),
			_rng.randf_range(rect.position.y - BORDER_DEPTH * PX, rect.end.y + BORDER_DEPTH * PX))
		if inner.has_point(p):
			continue
		# (by the sea: none on the beach or in the water; on the cliff right to its edge)
		if _coast and _sea_at(p) > (-60.0 if _cliff else -(COAST_BEACH.y + 80.0)):
			continue
		# (none in the river running on out through the frame, nor right on its banks)
		if not _river_zones.is_empty() and _depth(p, _river_zones) > -RIVER_TREES_BACK:
			continue
		made += 1
		var out := Vector2(maxf(maxf(rect.position.x - p.x, p.x - rect.end.x), 0.0),
			maxf(maxf(rect.position.y - p.y, p.y - rect.end.y), 0.0)).length() / PX
		spots[pines[made % pines.size()]].append(to3(p, _grid_y(p.x / PX, p.y / PX) - 0.1 if _desert
			else (_grid_y(p.x / PX, p.y / PX) if _coast else LAND_Y + 1.4 * smoothstep(0.0, MARGIN, out))))
	for kind in pines:
		var xfs := []
		for at in spots[kind]:
			var s := _rng.randf_range(0.9, 1.3) if _desert or (_coast and not _cliff) else _rng.randf_range(BORDER_SCALE.x, BORDER_SCALE.y)
			xfs.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s, s)), at))
		_scatter(meshes[kind], xfs, false)
	# The desert's bones, cacti and skulls (Fossil), as the 2D one lies.
	for bones in get_tree().get_nodes_in_group("fossils"):
		var model_path := (bones as Fossil).model_path()
		var scene: PackedScene = load(model_path) if ResourceLoader.exists(model_path) else null
		if scene == null:
			continue
		var model := scene.instantiate() as Node3D
		model.name = "FossilModel"
		var at := (bones as Node2D).global_position
		# (as deep in the sand as this game has it: the ground under it less its drift, less its sink)
		model.position = to3(at, land_y(at) - (bones as Fossil).sand_at(at) - (bones as Fossil).sink())
		model.rotation.y = float(bones.get("yaw"))
		var coastal := (bones as Fossil).coastal()
		if coastal and not _ground_grid.is_empty():
			# (the seaside's rocks on the ground as it is - out in the shallows, on the seabed - their
			# lowest part under it)
			var low := INF
			for c in (bones as Fossil).data().get("circles", []):
				var q: Vector2 = at + Fossil.offset(float(c[0]), float(c[1]), (bones as Fossil).yaw)
				low = minf(low, _grid_y(q.x / PX, q.y / PX))
			model.position.y = minf(low, _grid_y(at.x / PX, at.y / PX)) - 0.05
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			if coastal:
				_coast_rock_look(mi as MeshInstance3D, (bones as Fossil).kind == "cliff")
		add_child(model)
		_fossil_models.append(model)
	# The rocks, bushes and turning stones: each exactly as big as its 2D
	# base (user request: nothing walks into anything).
	for n in main.get_children():
		var path := _script_name(n)
		var at: Vector2 = (n as Node2D).global_position if n is Node2D else Vector2.ZERO
		if path == "obstacle.gd":
			var r: Vector2 = n.get("radii")
			_fitted(_rock(str(n.get("model")), false), to3(at, land_y(at) - 0.05), r * 2.0 / PX, 0.0, true)
		elif path == "bush.gd":
			var d: float = float(n.get("radius")) * 2.0 / PX
			_fitted("palm_young" if _desert else ("beach_palm" if _coast and not _cliff else "fern"), to3(at, land_y(at)), Vector2(d, d), _rng.randf() * TAU, false)
		elif path == "flip_rock.gd":
			var d: float = float(n.get("radius")) * 2.0 / PX
			var rock := _fitted(_rock(str(n.get("model")), true), to3(at, land_y(at) - 0.03), Vector2(d, d), _rng.randf() * TAU, true)
			if rock != null:
				_flip_rocks[n] = rock
		elif path == "glow_mushroom.gd" and not _mushrooms.has(n):
			_mushroom(n, at)
		elif path == "oxy_tree.gd" and not _plants.has(n):
			_oxy_tree(n, at)
		elif path == "frost_flower.gd" and not _frosts.has(n):
			_frost_flower(n, at)


## The seaside's rocks' look: their wet feet and weed (the model's vertex colours) on their picture,
## laid on triplanar;
## the cliffs, tall, see-through near the camera as the trees are (FADE_NEAR..FADE_FAR m), so the
## traveller is never lost behind one.
func _coast_rock_look(mi: MeshInstance3D, tall: bool) -> void:
	for s in mi.mesh.get_surface_count():
		var src := mi.mesh.surface_get_material(s) as StandardMaterial3D
		if src == null:
			continue
		var m := src.duplicate() as StandardMaterial3D
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.9
		# (its picture laid on from all sides evenly - no stretching up the steep faces)
		m.uv1_triplanar = true
		m.uv1_world_triplanar = false
		m.uv1_scale = Vector3.ONE * (0.42 if tall else 0.6)
		m.uv1_triplanar_sharpness = 2.0
		if tall:
			m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
			m.distance_fade_min_distance = FADE_NEAR - 1.0
			m.distance_fade_max_distance = FADE_FAR
		mi.set_surface_override_material(s, m)


## The oxygen tree (OxyTree, our own model after the user's mushroom tree) at
## `at` (2D), in the shallows, its caps giving off little bubbles that float
## up into the air.
const OXY_TREE_MODEL := "res://assets/models/items/oxy_tree.glb"
## (40% smaller than first made: 0.85 x 0.6)
const OXY_TREE_SCALE := 0.51


func _oxy_tree(n: Node, at: Vector2) -> void:
	var scene: PackedScene = load(OXY_TREE_MODEL) if ResourceLoader.exists(OXY_TREE_MODEL) else null
	if scene == null:
		return
	var holder := Node3D.new()
	holder.name = "OxyTree"
	holder.position = to3(at, WATER_Y + 0.03)
	holder.rotation.y = _rng.randf() * TAU
	holder.scale = Vector3.ONE * OXY_TREE_SCALE
	add_child(holder)
	var model := scene.instantiate() as Node3D
	holder.add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(_bubbles())
	_plants[n] = holder


## The frost flower (FrostFlower - the user's clematis, its bud turned up),
## small, its few thin roots over the ground. No glow: a faint cold breath
## comes off the bud and sinks slowly down round the flower, so the ground
## about it lies in a cold haze that thins toward its edge (a soft pale patch,
## a few frost crystals in it; thinner as the patch is dug out).
const FROST_MODEL := "res://assets/models/items/frost_flower.glb"
const FROST_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform float level = 1.0;
uniform float t = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p) / mix(0.6, 1.0, level);
	// densest at the flower, thinning outward to nothing at the edge
	float haze = pow(clamp(1.0 - r, 0.0, 1.0), 1.7);
	float drift = noise(p * 3.5 + vec2(t * 0.03, -t * 0.02));
	float frost = noise(p * 14.0);
	vec3 col = mix(vec3(0.66, 0.8, 0.9), vec3(0.88, 0.95, 1.0), frost * 0.6 + drift * 0.4);
	ALBEDO = col;
	ALPHA = haze * (0.2 + 0.16 * drift + 0.1 * smoothstep(0.55, 0.9, frost));
}
"""
## The cold ground's size (m, its radius) and the flower's (the model's own
## 0.7 m, 40% smaller than first shown: 0.9 x 0.7).
const FROST_RADIUS := 0.75
const FROST_FLOWER_SCALE := 0.9


func _frost_flower(n: Node, at: Vector2) -> void:
	var holder := Node3D.new()
	holder.name = "FrostFlower"
	holder.position = to3(at, land_y(at))
	holder.rotation.y = _rng.randf() * TAU
	add_child(holder)
	# The cold haze on the ground.
	var disc := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * FROST_RADIUS * 2.0
	quad.orientation = PlaneMesh.FACE_Y
	disc.mesh = quad
	disc.position = Vector3(0, 0.012, 0)
	var sh := Shader.new()
	sh.code = FROST_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	disc.material_override = mat
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(disc)
	# The flower and its roots.
	var scene: PackedScene = load(FROST_MODEL) if ResourceLoader.exists(FROST_MODEL) else null
	if scene != null:
		var model := scene.instantiate() as Node3D
		model.scale = Vector3.ONE * FROST_FLOWER_SCALE
		holder.add_child(model)
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The cold breath: a few faint wisps off the bud, sinking slowly and
	# spreading out over the ground, gone before they land.
	var mist := CPUParticles3D.new()
	mist.position = Vector3(0, 0.6, 0)
	mist.amount = 7 if not _low else 4
	mist.lifetime = 5.5
	mist.preprocess = 5.5
	mist.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	mist.emission_sphere_radius = 0.05
	mist.direction = Vector3.DOWN
	mist.spread = 80.0
	mist.initial_velocity_min = 0.05
	mist.initial_velocity_max = 0.13
	mist.gravity = Vector3(0.0, -0.025, 0.0)
	mist.damping_min = 0.02
	mist.damping_max = 0.08
	mist.scale_amount_min = 0.7
	mist.scale_amount_max = 1.2
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.25))
	grow.add_point(Vector2(1.0, 1.0))
	mist.scale_amount_curve = grow
	var puff := QuadMesh.new()
	puff.size = Vector2(0.32, 0.32)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pm.vertex_color_use_as_albedo = true
	pm.albedo_color = Color(0.82, 0.92, 1.0, 0.16)
	pm.albedo_texture = LightTextureFactory.make_radial_texture(64)
	puff.material = pm
	mist.mesh = puff
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.85, 0.94, 1.0, 0.0))
	ramp.add_point(0.25, Color(0.85, 0.94, 1.0, 0.7))
	ramp.set_color(1, Color(0.85, 0.94, 1.0, 0.0))
	mist.color_ramp = ramp
	holder.add_child(mist)
	_frosts[n] = [holder, mat]


## The haze thins as the patch is dug out; a flower gone has its looks gone.
func _sync_frost() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for n in _frosts.keys():
		var parts: Array = _frosts[n]
		if not is_instance_valid(n):
			(parts[0] as Node).queue_free()
			_frosts.erase(n)
			continue
		var mat := parts[1] as ShaderMaterial
		mat.set_shader_parameter("level", n.frost())
		mat.set_shader_parameter("t", t)


## Three to five air bubbles at a time rising at random out of the oxygen
## tree's caps - each up to a height and there gone (popped).
func _bubbles() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Bubbles"
	p.position = Vector3(0.0, 0.7, 0.0)
	p.amount = 4
	p.lifetime = 2.6
	p.lifetime_randomness = 0.55
	p.preprocess = 2.6
	p.explosiveness = 0.0
	p.randomness = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.24
	p.direction = Vector3.UP
	p.spread = 20.0
	p.initial_velocity_min = 0.16
	p.initial_velocity_max = 0.3
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5
	var mesh := SphereMesh.new()
	# (in the tree's own scale, 0.51: about 2.5 cm in the world)
	mesh.radius = 0.05
	mesh.height = 0.1
	mesh.radial_segments = 8
	mesh.rings = 4
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.85, 0.97, 1.0, 0.85)
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	p.mesh = mesh
	# (there at once, gone at the end of its rise)
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.8))
	ramp.add_point(0.85, Color(1, 1, 1, 0.8))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	return p


## A glow mushroom's model at `at` (2D), glowing, a small blue light over
## it (not on a low-end phone: the glow alone).
func _mushroom(n: Node, at: Vector2) -> void:
	var scene: PackedScene = load(MUSHROOM_MODEL) if ResourceLoader.exists(MUSHROOM_MODEL) else null
	if scene == null:
		return
	var holder := Node3D.new()
	holder.name = "GlowMushroom"
	holder.position = to3(at, land_y(at))
	holder.rotation.y = _rng.randf() * TAU
	holder.scale = Vector3.ONE * MUSHROOM_SCALE
	add_child(holder)
	var model := scene.instantiate() as Node3D
	holder.add_child(model)
	var glow: StandardMaterial3D = null
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var src := m.mesh.surface_get_material(0) as StandardMaterial3D
		if src != null and glow == null:
			glow = src.duplicate() as StandardMaterial3D
			glow.emission_enabled = true
		if glow != null:
			m.set_surface_override_material(0, glow)
	var light: OmniLight3D = null
	if not _low:
		light = OmniLight3D.new()
		light.light_color = GlowMushroom.GLOW
		light.omni_range = MUSHROOM_LIGHT
		light.omni_attenuation = 1.4
		light.shadow_enabled = false
		light.light_specular = 0.2
		light.position = Vector3(0, 0.3, 0)
		holder.add_child(light)
	_spores(holder)
	_mushrooms[n] = [holder, glow, light]


## The mushrooms breathe (GlowMushroom.glow()); picked, they're gone.
func _sync_mushrooms() -> void:
	for n in _plants.keys():
		if not is_instance_valid(n):
			(_plants[n] as Node).queue_free()
			_plants.erase(n)
		else:
			# (swaying in the current)
			var t := Time.get_ticks_msec() / 1000.0
			(_plants[n] as Node3D).rotation.z = sin(t * 1.3 + float((n as Node2D).global_position.x)) * 0.05
	for n in _mushrooms.keys():
		var parts: Array = _mushrooms[n]
		if not is_instance_valid(n):
			(parts[0] as Node).queue_free()
			_mushrooms.erase(n)
			continue
		var k: float = n.glow()
		if parts[1] != null:
			(parts[1] as StandardMaterial3D).emission_energy_multiplier = 1.4 + 2.2 * k
		if parts[2] != null:
			(parts[2] as OmniLight3D).light_energy = 0.25 + 0.55 * k


## The view's exposure; the owl's sight eased in on top (_update_light).
const EXPOSURE := 1.05
var _owl_sight := 1.0


# ---------------------------------------------------------------- abilities

## User request: an ability going off is seen - its icon pops up over the
## head, and each its own show: the dog's "!" and the name of what it
## found there, the sheep's ×2 over the mushroom, the bear's blow and the
## croc's haul at the fish, the deer's leaves, the cat's and the owl's
## sparkle (Abilities' colours).
func ability_fx(kind: String, at: Vector2, note: String) -> void:
	var color: Color = Abilities.info(kind).get("color", Color.WHITE)
	var head := _head_height()
	if kind == "dog":
		# (the "!" first, on its own - the badge after it)
		get_tree().create_timer(0.9).timeout.connect(_pop_icon.bind(kind, head + 0.45))
	else:
		_pop_icon(kind, head + 0.45)
	match kind:
		"dog":
			_pop_text("!", pivot, Vector3(0, head + 0.15, 0), Color(1.0, 0.85, 0.2), 140, 1.2)
			_burst(to3(at, land_y(at) + 0.2), color, 18, 0.6)
			_name_tag(at, note)
		"sheep":
			_pop_text(note, self, to3(at, land_y(at) + 0.7), Color(1.0, 0.9, 0.3), 72, 1.6)
			_burst(to3(at, land_y(at) + 0.3), color, 22, 0.8)
		"bear":
			_burst(to3(at, WATER_Y + 0.2), color, 34, 1.2)
		"croc":
			_splash_ring(at)
			_burst(to3(at, WATER_Y + 0.2), color, 40, 1.6)
		"deer":
			_burst(pivot.global_position + Vector3(0, 1.0, 0), color, 30, 1.0)
		"cat":
			_burst(pivot.global_position + Vector3(0, 0.2, 0), color, 28, 0.9)
		"owl":
			_burst(pivot.global_position + Vector3(0, head - 0.1, 0), color, 20, 0.6)


## How high the character's head is (m, over its feet).
func _head_height() -> float:
	var sk := rig.skeleton if rig != null else null
	var b := sk.find_bone("Head") if sk != null else -1
	if b < 0:
		return 1.7
	return (sk.global_transform * sk.get_bone_global_pose(b).origin).y - pivot.global_position.y + 0.25


## The ability's icon up over the head: popping in, rising, fading.
func _pop_icon(kind: String, y: float) -> void:
	var tex := Abilities.icon(kind)
	if tex == null:
		return
	var spr := Sprite3D.new()
	spr.texture = tex
	spr.pixel_size = 0.0042
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spr.no_depth_test = true
	spr.shaded = false
	spr.render_priority = 10
	spr.position = Vector3(0, y, 0)
	spr.scale = Vector3.ONE * 0.01
	pivot.add_child(spr)
	var tw := spr.create_tween()
	tw.tween_property(spr, "scale", Vector3.ONE * 1.25, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(spr, "scale", Vector3.ONE, 0.12)
	tw.tween_property(spr, "position:y", y + 0.35, 1.3)
	tw.parallel().tween_property(spr, "modulate:a", 0.0, 0.5).set_delay(0.8)
	tw.tween_callback(spr.queue_free)


## A word up in the air (the dog's "!", the sheep's ×2), popping in and
## fading after `life` s.
func _pop_text(text: String, parent: Node3D, at: Vector3, color: Color, size: int, life: float) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.outline_size = 18
	l.modulate = color
	l.outline_modulate = Color(0.1, 0.05, 0.0)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = false
	l.pixel_size = 0.004
	l.position = at
	l.scale = Vector3.ONE * 0.01
	parent.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE * 1.2, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector3.ONE, 0.1)
	tw.tween_interval(maxf(life - 0.6, 0.1))
	tw.tween_property(l, "modulate:a", 0.0, 0.35)
	tw.tween_callback(l.queue_free)


## User request (the dragon's words, BigGhost.say): over its head as it walks the map, SAY_UP m
## above its head, fading in, held SAY_TIME s, fading out; a new line takes the old one's place.
const SAY_TIME := 3.0
const SAY_UP := 0.75
const SAY_RED := Color(1.0, 0.86, 0.78)
const SAY_BLACK := Color(0.88, 0.86, 0.96)
const SAY_FONT := 42
const SAY_PIXEL := 0.004
const SAY_PAD := Vector2(26.0, 14.0)
const SAY_TAIL := 9.0


## Is the dragon `n`'s body on the screen?
func dragon_on_screen(n: Node2D) -> bool:
	var c: Dictionary = _creatures.get(n, {})
	if c.is_empty() or camera == null or not (c.node as Node3D).visible:
		return false
	return camera.is_position_in_frustum((c.node as Node3D).global_position + Vector3.UP * 1.5)


func dragon_say(n: Node2D, text: String) -> void:
	var c: Dictionary = _creatures.get(n, {})
	if c.is_empty():
		return
	var holder: Node3D = c.node
	if c.has("said") and is_instance_valid(c.said):
		(c.said as Node).queue_free()
	var red := bool(n.call("is_red"))
	var said := Node3D.new()
	said.name = "Said"
	var l := Label3D.new()
	l.text = text
	l.font = UiKit.font()
	l.font_size = SAY_FONT
	l.outline_size = 10
	l.modulate = SAY_RED if red else SAY_BLACK
	l.outline_modulate = Color(0.06, 0.02, 0.02, 0.95)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 2
	l.outline_render_priority = 1
	l.pixel_size = SAY_PIXEL
	said.add_child(l)
	# (user request: in a frame - a dark rounded box, its edge the dragon's colour, a tail at its foot)
	var w := UiKit.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, SAY_FONT).x
	var frame := Sprite3D.new()
	# (user request: the frame the words' own colour - its edge theirs, its ground a deep shade of it)
	frame.texture = _say_frame(w + SAY_PAD.x * 2.0, SAY_FONT + SAY_PAD.y * 2.0, SAY_RED if red else SAY_BLACK)
	frame.pixel_size = SAY_PIXEL * 2.0
	frame.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	frame.no_depth_test = true
	frame.shaded = false
	frame.render_priority = 0
	frame.offset = Vector2(0, -SAY_TAIL * 0.5)
	frame.position = Vector3(0, 0, 0)
	said.add_child(frame)
	var up := 2.8
	var rig = c.get("rig")
	if rig is DragonRig:
		var sk: Skeleton3D = (rig as DragonRig).get_skeleton()
		var hb := sk.find_bone("Head")
		if hb >= 0:
			up = holder.to_local(sk.global_transform * sk.get_bone_global_pose(hb).origin).y
	said.position = Vector3(0, up + SAY_UP, 0)
	holder.add_child(said)
	c.said = said
	var full_text := l.modulate
	l.modulate.a = 0.0
	frame.modulate.a = 0.0
	var tw := said.create_tween()
	tw.tween_property(l, "modulate:a", full_text.a, 0.25)
	tw.parallel().tween_property(frame, "modulate:a", 1.0, 0.25)
	tw.tween_interval(SAY_TIME)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(frame, "modulate:a", 0.0, 0.5)
	tw.tween_callback(said.queue_free)


## The line's frame (w x h px of the line's own, drawn at half that): a dark rounded box, an edge in
## `edge`, a little tail down from its foot to the dragon.
func _say_frame(w: float, h: float, edge: Color) -> ImageTexture:
	var iw := int(ceil(w * 0.5))
	var ih := int(ceil(h * 0.5))
	var tail := int(SAY_TAIL)
	var img := Image.create(iw, ih + tail, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var r := 7.0
	var fill := Color(edge.darkened(0.88), 0.86)
	for y in ih:
		for x in iw:
			# (the distance in from the rounded edge)
			var cx := clampf(x + 0.5, r, iw - r)
			var cy := clampf(y + 0.5, r, ih - r)
			var d := r - Vector2(x + 0.5 - cx, y + 0.5 - cy).length()
			if d < 0.0:
				continue
			var a := clampf(d, 0.0, 1.0)
			var c := edge if d < 2.0 else fill
			img.set_pixel(x, y, Color(c, c.a * a))
	for t in tail:
		var half := int((tail - t) * 0.6)
		for x in range(iw / 2 - half, iw / 2 + half + 1):
			var side := absi(x - iw / 2) >= half - 1
			img.set_pixel(x, ih - 1 + t, edge if side else fill)
	return ImageTexture.create_from_image(img)


## What the dog found, named over it, until it's picked up (or a while).
const NAME_TAG_TIME := 15.0


func _name_tag(at: Vector2, text: String) -> void:
	if text == "":
		return
	var l := Label3D.new()
	l.text = text
	l.font_size = 40
	l.outline_size = 12
	l.modulate = Color(1.0, 0.95, 0.75)
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.004
	l.position = to3(at, land_y(at) + 0.75)
	add_child(l)
	var thing: Node2D = null
	var best := 6.0
	for n in get_tree().get_nodes_in_group("dropped_items") + get_tree().get_nodes_in_group("glow_mushrooms") \
			+ get_tree().get_nodes_in_group("oxy_tree"):
		var d := (n as Node2D).global_position.distance_to(at)
		if d < best:
			best = d
			thing = n
	_tags.append([l, thing, 0.0])


## The name tags up: [Label3D, what it names, how long it's been up].
var _tags: Array = []


func _sync_tags(delta: float) -> void:
	for i in range(_tags.size() - 1, -1, -1):
		var tag: Array = _tags[i]
		tag[2] += delta
		var thing = tag[1]
		var gone: bool = thing == null or not is_instance_valid(thing) \
			or not ((thing as Node).is_in_group("dropped_items") or (thing as Node).is_in_group("glow_mushrooms")
				or (thing as Node).is_in_group("oxy_tree"))
		if tag[2] > NAME_TAG_TIME or gone:
			(tag[0] as Label3D).queue_free()
			_tags.remove_at(i)


## A burst of `count` soft sparks at `at` (world), in `color`, flung out
## `speed` m/s, falling a little, gone within a second.
func _burst(at: Vector3, color: Color, count: int, speed: float) -> void:
	var p := CPUParticles3D.new()
	p.mesh = _glow_dot()
	p.amount = count
	p.lifetime = 1.0
	p.one_shot = true
	p.explosiveness = 0.9
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.15
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -1.2, 0)
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.8
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(color, 1.0), Color(color, 0.0)])
	p.color_ramp = ramp
	add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)


## A soft blue dot (unlit, added, facing the camera) for sparks and spores.
var _dot: QuadMesh


func _glow_dot() -> QuadMesh:
	if _dot == null:
		_dot = QuadMesh.new()
		_dot.size = Vector2(0.05, 0.05)
		var dm := StandardMaterial3D.new()
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		dm.vertex_color_use_as_albedo = true
		dm.albedo_texture = UiKit.glow()
		_dot.material = dm
	return _dot


## User request: a few spores off a glow mushroom on the map (3-5 about it
## at a time), each a faint blue twinkle - in, drifting up a little, out.
const SPORES := 4


func _spores(holder: Node3D) -> void:
	var p := CPUParticles3D.new()
	p.name = "Spores"
	p.mesh = _glow_dot()
	p.amount = SPORES
	p.lifetime = 2.6
	p.randomness = 0.6
	p.preprocess = 2.6
	p.local_coords = true
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.28
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 0.03
	p.initial_velocity_max = 0.09
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.7
	# (twinkling: from nothing up to bright and away again over its life)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.55, 1.0])
	ramp.colors = PackedColorArray([Color(0.5, 0.8, 1.0, 0.0), Color(0.6, 0.9, 1.0, 1.0), Color(0.5, 0.8, 1.0, 0.4),
		Color(0.5, 0.8, 1.0, 0.0)])
	p.color_ramp = ramp
	p.position = Vector3(0, 0.22, 0)
	holder.add_child(p)


## The glow mushroom's light on the traveller, and its crumbs and motes
## (soft blue dots, unlit, added).
func _build_glow() -> void:
	_glow_light = OmniLight3D.new()
	_glow_light.name = "MushroomGlow"
	_glow_light.light_cull_mask = ~LAMP_LAYER
	_glow_light.light_color = Player.GLOW_COLOR
	_glow_light.omni_range = Player.GLOW_RADIUS / PX
	_glow_light.omni_attenuation = 0.9
	_glow_light.shadow_enabled = false
	_glow_light.light_specular = 0.3
	_glow_light.position = Vector3(0, 1.0, 0)
	_glow_light.visible = false
	pivot.add_child(_glow_light)
	var dot := _glow_dot()
	# (the crumbs: rubbed off the hands, falling over the body)
	_crumbs = CPUParticles3D.new()
	_crumbs.name = "Crumbs"
	_crumbs.mesh = dot
	_crumbs.amount = 48
	_crumbs.lifetime = 1.1
	_crumbs.emitting = false
	_crumbs.local_coords = false
	_crumbs.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_crumbs.emission_sphere_radius = 0.18
	_crumbs.direction = Vector3.UP
	_crumbs.spread = 70.0
	_crumbs.initial_velocity_min = 0.3
	_crumbs.initial_velocity_max = 0.8
	_crumbs.gravity = Vector3(0, -2.2, 0)
	_crumbs.scale_amount_min = 0.6
	_crumbs.scale_amount_max = 1.4
	_crumbs.color = Color(0.6, 0.88, 1.0)
	_crumbs.position = Vector3(0, 1.25, 0.25)
	pivot.add_child(_crumbs)
	# (the motes: a few drifting up off it while it glows)
	_motes = CPUParticles3D.new()
	_motes.name = "Motes"
	_motes.mesh = dot
	_motes.amount = 14
	_motes.lifetime = 1.8
	_motes.emitting = false
	_motes.local_coords = false
	_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_motes.emission_box_extents = Vector3(0.25, 0.6, 0.2)
	_motes.direction = Vector3.UP
	_motes.spread = 20.0
	_motes.initial_velocity_min = 0.08
	_motes.initial_velocity_max = 0.2
	_motes.gravity = Vector3.ZERO
	_motes.scale_amount_min = 0.4
	_motes.scale_amount_max = 0.9
	_motes.color = Color(0.45, 0.75, 1.0, 0.7)
	_motes.position = Vector3(0, 0.8, 0)
	pivot.add_child(_motes)


func _sync_glow() -> void:
	if _glow_light == null:
		return
	var k := player.glow_strength()
	_glow_light.visible = k > 0.0
	# (a faint flicker, a light that's alive)
	_glow_light.light_energy = 2.0 * k * (0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.006))
	var t := 1.0 - player.move_left / maxf(player.move_time, 0.01) if player.move_left > 0.0 else -1.0
	_crumbs.emitting = player.move_kind == "crumble" and t > 0.35 and t < 0.85
	_motes.emitting = player.mushroom_strength() > 0.3


## A model of the trial's (`name`) at `at`, as wide and deep as `base` (m;
## across x, z before `yaw`), its height in proportion.
func _fitted(name: String, at: Vector3, base: Vector2, yaw: float, shadow: bool) -> Node3D:
	var found := _model_mesh(name, true)
	if found.is_empty():
		return null
	var mesh: Mesh = found[0]
	var box := mesh.get_aabb()
	var sx := base.x / maxf(box.size.x, 0.01)
	var sz := base.y / maxf(box.size.z, 0.01)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.scale = Vector3(sx, (sx + sz) * 0.5, sz)
	mi.rotation.y = yaw
	mi.position = at - Basis(Vector3.UP, yaw) * Vector3(box.get_center().x * sx, 0.0, box.get_center().z * sz)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow and not _low else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## The camp at the start (FuelStation): its fire, drums and tent as the
## camp's own models, where its picture has them.
func _start_camp() -> void:
	var station := main.get_node_or_null("FuelStation") as Node2D
	if station == null:
		return
	var at := station.global_position
	var fire := CampModel.make("campfire", 1.4)
	if fire != null:
		fire.position = to3(at + FuelStation.FLAME, LAND_Y)
		fire.scale = Vector3.ONE * 0.8
		add_child(fire)
	for i in FuelStation.DRUMS.size():
		var spec: Array = FuelStation.DRUMS[i]
		var drum := CampModel.make("drum")
		if drum == null:
			continue
		drum.position = to3(at + spec[0], LAND_Y + (0.32 if spec[2] else 0.0))
		drum.rotation = Vector3(0, spec[1], PI * 0.5 if spec[2] else 0.0)
		drum.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(drum)
		if i == FuelStation.LAMP_DRUM:
			_lamp_drum = drum
			_lamp_drum_top = drum.position.y + drum.get_aabb().end.y * drum.scale.y
	var tent := CampModel.make("tent_%d" % clampi(Profile.camp_tent, 1, 9))
	if tent != null:
		tent.position = to3(at + FuelStation.tent_spot(), LAND_Y)
		tent.rotation.y = PI
		tent.scale = Vector3.ONE * FuelStation.TENT_SCALE
		tent.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(tent)
	for name in ["Visual", "Tent"]:
		var n := station.get_node_or_null(name)
		if n != null:
			_replaced[n] = true


## The altar and the rune stones of the way out (the escape point) as
## their models (tools/build_run3d_models.py); the stones' runes glow
## as the 2D ones do once the offering's made.
func _landmarks() -> void:
	_ferry_stone()
	for spec in [["Altar", "altar", 2.3]]:
		var at := main.get_node_or_null(spec[0]) as Node2D
		var path: String = CREATURE_DIR + spec[1] + ".glb"
		if at == null or not ResourceLoader.exists(path):
			continue
		var model: Node3D = (load(path) as PackedScene).instantiate()
		add_child(model)
		var box := _aabb(model)
		var k: float = float(spec[2]) / maxf(maxf(box.size.x, box.size.z), 0.001)
		if spec[1] == "altar":
			# User request: the altar stone can be stood on (its top).
			_raised.append([at.global_position, float(spec[2]) * 0.5 * PX * 0.92, box.size.y * k])
		model.scale = Vector3.ONE * k
		model.position = to3(at.global_position, LAND_Y) - Vector3(box.get_center().x, box.position.y, box.get_center().z) * k
		_weather(model, spec[1])
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var visual := at.get_node_or_null("Visual")
		if visual != null:
			_replaced[visual] = true


## User request: the way out is the camp's own 渡石 (one stone,
## CampModel "ferry_stone", as big as at the camp) - its runes faint till
## the offering's made, then lit as the 2D glow is.
func _ferry_stone() -> void:
	var at := main.get_node_or_null("EscapePoint") as Node2D
	if at == null:
		return
	var stone := CampModel.make("ferry_stone")
	if stone == null:
		return
	stone.name = "FerryStone"
	stone.material_override = (stone.material_override as StandardMaterial3D).duplicate()
	var mat := stone.material_override as StandardMaterial3D
	mat.emission_enabled = true
	mat.emission = Color(0.4, 0.8, 1.0)
	mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	mat.emission_energy_multiplier = 0.4
	stone.scale = Vector3.ONE * CampStage.STONE_SCALE
	stone.position = to3(at.global_position, LAND_Y)
	stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(stone)
	var light := OmniLight3D.new()
	light.light_color = Color(0.45, 0.75, 1.0)
	light.omni_range = 3.0
	light.position = stone.position + Vector3(0, 0.6, 0.7)
	add_child(light)
	for name in ["Visual", "Glow"]:
		var n := at.get_node_or_null(name)
		if n != null:
			_replaced[n] = true
	_rune_glow = [at.get_node_or_null("Glow"), stone, light]


func _sync_runes() -> void:
	if _rune_glow.is_empty() or not is_instance_valid(_rune_glow[1]):
		return
	var glow: CanvasItem = _rune_glow[0]
	var lit := glow.modulate.a * glow.self_modulate.a if glow != null and is_instance_valid(glow) and _shown(glow) else 0.0
	var mat := (_rune_glow[1] as MeshInstance3D).material_override as StandardMaterial3D
	var breath := 0.5 + 0.5 * sin(_time * 1.3)
	mat.emission_energy_multiplier = 0.4 + 0.15 * breath + lit * 2.4
	(_rune_glow[2] as OmniLight3D).light_energy = 0.15 + lit * (1.2 + 0.3 * breath)


## Ferns, lily pads and washed-up logs where the map's ground cover is
## (GroundCover.kind). User request: not crowded - the map scatters few.
func _cover() -> void:
	var ferns := []
	var mesh := _model_mesh("fern", true)
	# (the shore's grass tufts and reeds - about each oxygen tree, and at the
	# waterline where a theme grows them)
	var tufts := []
	var reeds := []
	var tuft_mesh := _model_mesh("grass_wispy")
	var reed_mesh := _model_mesh("tall_grass")
	for n in main.get_children():
		if _script_name(n) != "ground_cover.gd":
			continue
		var p: Vector2 = (n as Node2D).global_position
		match str(n.get("kind")):
			"lilypad":
				var leaf := CampModel.make("lotus_leaf")
				if leaf != null:
					# (user report: bright green on the water when it's dark - the camp's leaf, a bright
					# picture laid flat to the moon: a darker, duller one out here)
					leaf.material_override = _night_leaf(leaf.material_override as StandardMaterial3D)
					leaf.position = to3(p, WATER_Y + 0.01)
					leaf.rotation.y = _rng.randf() * TAU
					leaf.scale = Vector3.ONE * _rng.randf_range(0.22, 0.34)
					add_child(leaf)
			"driftwood":
				var log := CampModel.make("log")
				if log != null:
					log.position = to3(p, WATER_Y + 0.05)
					log.rotation.y = _rng.randf() * TAU
					log.scale = Vector3.ONE * 0.6
					add_child(log)
					if _coast and not _cliff and not _sea_grid.is_empty():
						# (the beach's: where the waves run - moved by them (_float_things))
						log.position.y = ground_y(p) - 0.02
						_floaters.append({"node": log, "home": p, "off": Vector2.ZERO, "edge": Surf.edge(Vector2(p.x, p.y) / PX),
							"lift": 0.0, "yaw": log.rotation.y, "y": log.position.y - ground_y(p), "ph": _rng.randf() * TAU})
			"grass", "reeds":
				var grown: Array = tuft_mesh if str(n.get("kind")) == "grass" else reed_mesh
				if grown.is_empty():
					continue
				var tall: float = _rng.randf_range(0.34, 0.5) if str(n.get("kind")) == "grass" else _rng.randf_range(0.6, 0.85)
				var k: float = tall / maxf(grown[1], 0.01)
				(tufts if str(n.get("kind")) == "grass" else reeds).append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(k, k, k)),
					to3(p, maxf(_height_at(_depth(p, _zones())), WATER_Y))))
			"plant", "shrub":
				if _desert:
					# (the desert's: a dry bush out on the sand, a young palm by the water)
					var dry := str(n.get("kind")) == "plant"
					var grown_d: Array = _model_mesh("desert_rhazya" if dry else "palm_young")
					if grown_d.is_empty():
						continue
					var tall_d: float = _rng.randf_range(0.6, 1.0) if dry else _rng.randf_range(0.7, 1.1)
					var kd: float = tall_d / maxf(grown_d[1], 0.01)
					(_dry_bushes if dry else _young_palms).append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(kd, kd, kd)),
						to3(p, land_y(p))))
					continue
				if mesh.is_empty():
					continue
				var s: float = _rng.randf_range(0.55, 0.8) / maxf(mesh[1], 0.01)
				ferns.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s, s)),
					to3(p, maxf(_height_at(_depth(p, _zones())), WATER_Y))))
	if _desert:
		_desert_cover(tufts)
	if _coast and not _cliff:
		_beach_cover()
	if not mesh.is_empty():
		_scatter(mesh[0], ferns, false, COVER_REACH)
	if not tuft_mesh.is_empty():
		_scatter(tuft_mesh[0], tufts, false, COVER_REACH)
	if not reed_mesh.is_empty():
		_scatter(reed_mesh[0], reeds, false, COVER_REACH)


## User request (the desert: the oasis meeting the desert well; plants of our own): what the 3D
## view adds on its own - nothing to walk into, only to see. Out on the dunes, tufts of dry grass and
## dry bushes, few and scattered; in the oasis's green (the ground's paint) green tufts, thick where
## it's thick, and young palms; more of each toward the water, so the green thins out into the sand
## rather than stopping. Per DESERT_COVER_AREA m2 of map.
const DESERT_COVER_AREA := 2400.0
const DESERT_COVER := {"dry_grass": 26, "dry_bush": 4, "green_tuft": 60, "young_palm": 3}
var _dry_bushes: Array = []
var _young_palms: Array = []


## How far out from the water (px) the desert's dry grass and bushes grow thickest - its oasis's
## margin; (user request: a real desert has, away from the water, only the hardiest dry low plants,
## withered in colour - nothing green) out past it, on the open sand, the dry ones only, a
## DESERT_OPEN_SHARE as thick.
const DESERT_PLANT_REACH := 520.0
const DESERT_OPEN_SHARE := 0.35


func _desert_cover(tufts: Array) -> void:
	if _ground_grid.is_empty():
		return
	var rect := _map_rect()
	var k := rect.size.x * rect.size.y / (PX * PX) / DESERT_COVER_AREA
	var grass: Array = []
	var dry_grass := _model_mesh("desert_grass")
	var dry_bush := _model_mesh("desert_rhazya")
	var young := _model_mesh("palm_young")
	var tuft := _model_mesh("grass_wispy")
	var colors: PackedColorArray = _ground_grid[3]
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var want := {}
	for key in DESERT_COVER:
		want[key] = int(DESERT_COVER[key] * k)
	var tries := 0
	while tries < 20000 and (want.dry_grass > 0 or want.dry_bush > 0 or want.green_tuft > 0 or want.young_palm > 0):
		tries += 1
		var p := Vector2(_rng.randf_range(rect.position.x + 20.0, rect.end.x - 20.0), _rng.randf_range(rect.position.y + 20.0, rect.end.y - 20.0))
		if _on_walk(p) or _depth(p, _zones()) > -20.0:
			continue
		# (user request: green only near the water; out on the open dunes the dry ones, few)
		var open_sand := -_depth(p, _zones()) > DESERT_PLANT_REACH
		if open_sand and _rng.randf() > DESERT_OPEN_SHARE:
			continue
		var m := p / PX
		var i := clampi(int(roundf((m.x - lo.x) / CELL)), 0, n.x - 1)
		var j := clampi(int(roundf((m.y - lo.y) / CELL)), 0, n.y - 1)
		var c: Color = colors[j * n.x + i]
		var y := land_y(p)
		var yaw := Basis(Vector3.UP, _rng.randf() * TAU)
		if c.a > 0.3 and not open_sand:
			# (in the green: tufts, as thick as it is; a young palm now and then)
			if want.green_tuft > 0 and _rng.randf() < c.a and not tuft.is_empty():
				var s := _rng.randf_range(0.3, 0.48) / maxf(tuft[1], 0.01)
				tufts.append(Transform3D(yaw.scaled(Vector3(s, s, s)), to3(p, y)))
				want.green_tuft -= 1
			elif want.young_palm > 0 and _rng.randf() < 0.08 and not young.is_empty():
				var s := _rng.randf_range(0.8, 1.2) / maxf(young[1], 0.01)
				_young_palms.append(Transform3D(yaw.scaled(Vector3(s, s, s)), to3(p, y)))
				want.young_palm -= 1
		elif c.a < 0.05:
			# (out on the sand: dry grass, a dry bush - sparser up on the dunes than in their hollows)
			var crest := clampf((y - LAND_Y) / DUNE_H, 0.0, 1.0)
			if _rng.randf() < crest * 0.7:
				continue
			if want.dry_bush > 0 and _rng.randf() < 0.14 and not dry_bush.is_empty():
				var s := _rng.randf_range(0.55, 1.0) / maxf(dry_bush[1], 0.01)
				_dry_bushes.append(Transform3D(yaw.scaled(Vector3(s, s, s)), to3(p, y)))
				want.dry_bush -= 1
			elif want.dry_grass > 0 and not dry_grass.is_empty():
				var s := _rng.randf_range(0.35, 0.7) / maxf(dry_grass[1], 0.01)
				grass.append(Transform3D(yaw.scaled(Vector3(s, s, s)), to3(p, y)))
				want.dry_grass -= 1
	if not dry_grass.is_empty():
		_scatter(dry_grass[0], grass, false, COVER_REACH)
	if not dry_bush.is_empty():
		_scatter(dry_bush[0], _dry_bushes, false, COVER_REACH)
	if not young.is_empty():
		_scatter(young[0], _young_palms, false, COVER_REACH)


## User request (the sandy beach - its plants from the user's uploads, tools/make_coast_plants.py):
## clumps of beach grass on the dune and running down onto the sand before it, thickest where the
## dune's grass is, a few out on the bare sand; fallen coconuts under the palms (BEACH_COCONUTS each
## at most). Per BEACH_COVER_AREA m2 of map; only to see.
const BEACH_COVER_AREA := 2400.0
const BEACH_GRASS := 70
const BEACH_COCONUTS := 2
var _beach_grass: Array = []


func _beach_cover() -> void:
	if _ground_grid.is_empty():
		return
	var rect := _map_rect()
	var want := int(BEACH_GRASS * rect.size.x * rect.size.y / (PX * PX) / BEACH_COVER_AREA)
	var clump := _model_mesh("beach_grass")
	var nut := _model_mesh("coconut")
	var colors: PackedColorArray = _ground_grid[3]
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var tries := 0
	while not clump.is_empty() and want > 0 and tries < 30000:
		tries += 1
		var p := Vector2(_rng.randf_range(rect.position.x + 20.0, rect.end.x - 20.0), _rng.randf_range(rect.position.y + 20.0, rect.end.y - 20.0))
		var shore := -_sea_at(p)
		# (from up the beach - clear of where the waves reach - back over the dune)
		if shore < Surf.RUN_UP.y + 30.0 or shore > COAST_BEACH.y + 420.0 or _on_walk(p):
			continue
		var m := p / PX
		var c: Color = colors[clampi(int(roundf((m.y - lo.y) / CELL)), 0, n.y - 1) * n.x + clampi(int(roundf((m.x - lo.x) / CELL)), 0, n.x - 1)]
		if _rng.randf() > 0.12 + 0.88 * c.a:
			continue
		var s := _rng.randf_range(0.5, 0.9) / maxf(clump[1], 0.01)
		_beach_grass.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s, s)), to3(p, land_y(p))))
		want -= 1
	if not clump.is_empty():
		_scatter(clump[0], _beach_grass, false, COVER_REACH)
	if nut.is_empty():
		return
	var nuts := []
	for pair in _trees:
		var t := pair[0] as Node2D
		for k in _rng.randi_range(0, BEACH_COCONUTS):
			var at: Vector2 = t.global_position + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.7, 1.8) * PX
			if _sea_at(at) > -30.0:
				continue
			var s := _rng.randf_range(0.8, 1.1) * 0.24 / maxf(nut[1], 0.01)
			nuts.append(Transform3D(Basis(Vector3(_rng.randf(), 1.0, _rng.randf()).normalized(), _rng.randf() * TAU).scaled(Vector3(s, s, s)),
				to3(at, land_y(at) + 0.08)))
	_scatter(nut[0], nuts, false, COVER_REACH)


var _leaf_mat: StandardMaterial3D


## The lily pad's material out on the night's water: its picture darkened (LEAF_NIGHT), matte.
const LEAF_NIGHT := Color(0.42, 0.48, 0.42)


func _night_leaf(src: StandardMaterial3D) -> StandardMaterial3D:
	if _leaf_mat == null:
		_leaf_mat = (src.duplicate() if src != null else StandardMaterial3D.new()) as StandardMaterial3D
		_leaf_mat.albedo_color = LEAF_NIGHT
		_leaf_mat.roughness = 1.0
		_leaf_mat.metallic_specular = 0.15
		_leaf_mat.emission_enabled = false
	return _leaf_mat


## Many of one mesh, in square chunks of the map (CHUNK m) - each its own
## MultiMesh, so the ones off screen aren't drawn - and none past `reach`
## (m) from the camera (0: always).
func _scatter(mesh: Mesh, xfs: Array, shadow: bool, reach := 0.0) -> void:
	if mesh == null or xfs.is_empty():
		return
	var cells := {}
	for xf in xfs:
		var o: Vector3 = (xf as Transform3D).origin
		cells.get_or_add(Vector2i(floori(o.x / CHUNK), floori(o.z / CHUNK)), []).append(xf)
	for c in cells:
		var list: Array = cells[c]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if reach > 0.0:
			mmi.visibility_range_end = reach
		add_child(mmi)


func _on_walk(p: Vector2) -> bool:
	for w in _walk:
		if (w[0] as Rect2).grow(10.0).has_point(p):
			return true
	return false


## How wide a thing's collision is (2D px).
func _footprint(n: Node) -> float:
	for c in n.find_children("*", "CollisionPolygon2D", true, false):
		var poly: PackedVector2Array = (c as CollisionPolygon2D).polygon
		if poly.size() > 2:
			var lo := poly[0]
			var hi := poly[0]
			for v in poly:
				lo = lo.min(v)
				hi = hi.max(v)
			return (hi - lo).x * absf((c as Node2D).global_scale.x)
	for c in n.find_children("*", "CollisionShape2D", true, false):
		var sh: Shape2D = (c as CollisionShape2D).shape
		if sh is RectangleShape2D:
			return (sh as RectangleShape2D).size.x
		if sh is CircleShape2D:
			return (sh as CircleShape2D).radius * 2.0
	return PX


## A tree's mesh as the map shows it: swaying in the wind (Foliage - user request), dithered away
## close to the camera, under snow on the snowy map.
func _faded(mesh: Mesh) -> Mesh:
	if mesh == null:
		return null
	var m := Foliage.dress(mesh)
	for s in m.get_surface_count():
		var mat := m.surface_get_material(s) as ShaderMaterial
		if mat == null:
			continue
		var boughs := bool(mat.get_shader_parameter("scissor"))
		if _snow:
			# (snow on the boughs' tops and over them, on the trunks' tops)
			mat.set_shader_parameter("cover", 0.95 if boughs else 0.85)
			mat.set_shader_parameter("dust", 0.3 if boughs else 0.0)
		mat.set_shader_parameter("fade_min", FADE_NEAR)
		mat.set_shader_parameter("fade_max", FADE_FAR)
		_fade_shaders.append(mat)
	return m


## The desert's rocks: its own sandstone (tools/make_desert_props.py) - the boulders round or
## stacked, the stones you turn over the flat slab.
func _rock(model: String, turning: bool) -> String:
	if _coast:
		# (by the sea its own rocks - dark, worn, wet at the foot: the shore's)
		return "coast_reef_b" if turning else ("coast_reef_c" if model == "rock_medium_2" else "coast_reef_a")
	if not _desert:
		return model
	if turning:
		return "desert_rock_b"
	return "desert_rock_c" if model == "rock_medium_2" else "desert_rock_a"


## The desert's rocks' tint (their grey picture warmed to sandstone).
const SANDSTONE := Color(1.45, 1.08, 0.72)


## The proto models that sway in the wind (the ferns and bushes, the shore's grass and reeds).
const SWAYING := ["fern", "grass_wispy", "tall_grass", "palm_young", "desert_rhazya", "desert_grass", "beach_palm", "beach_grass"]
## Of those, the desert's flat cards, their leaves only their picture's (tools/make_desert_plants.py).
const CUT_OUT := ["palm_young", "desert_grass", "beach_palm", "beach_grass"]


func _model_mesh(name: String, wide := false) -> Array:
	var key := name + ("#wide" if wide else "")
	if _models.has(key):
		return _models[key]
	var path := (Fossil.COAST_DIR if name.begins_with("coast_") else PROTO_MODELS) + name + ".glb"
	if not ResourceLoader.exists(path):
		return []
	var inst: Node = (load(path) as PackedScene).instantiate()
	var found: Array = []
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = (mi as MeshInstance3D).mesh
		if name.begins_with("coast_"):
			# (the seaside's rocks: their wet feet on them, their picture even - _coast_rock_look's)
			m = m.duplicate()
			var tmp := MeshInstance3D.new()
			tmp.mesh = m
			_coast_rock_look(tmp, false)
			for s in m.get_surface_count():
				m.surface_set_material(s, tmp.get_surface_override_material(s))
			tmp.free()
		elif name in SWAYING:
			# (user request: the plants bend in the wind too - and bear snow on the snowy map)
			m = Foliage.dress(m, true)
			if name in CUT_OUT:
				# (cards cut out by their picture's alpha - imported as blended, which the sway
				# shader draws whole)
				for s in m.get_surface_count():
					var cut := m.surface_get_material(s) as ShaderMaterial
					cut.set_shader_parameter("scissor", true)
					cut.set_shader_parameter("scissor_cut", 0.5)
			if _snow:
				for s in m.get_surface_count():
					(m.surface_get_material(s) as ShaderMaterial).set_shader_parameter("cover", 0.85)
		elif _snow:
			# (rocks, ferns and grass under snow)
			m = m.duplicate()
			for s in m.get_surface_count():
				var src := m.surface_get_material(s)
				if src is StandardMaterial3D:
					m.surface_set_material(s, _snowed(src as StandardMaterial3D, false))
		elif _desert and name.begins_with("rock"):
			# (the desert's rocks sandstone: warm, pale, a little sand settled on them)
			m = m.duplicate()
			for s in m.get_surface_count():
				var src := m.surface_get_material(s)
				if src is StandardMaterial3D:
					var warm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
					warm.albedo_color = warm.albedo_color * SANDSTONE
					m.surface_set_material(s, warm)
		var box := m.get_aabb()
		found = [m, maxf(box.size.x, box.size.z) if wide else box.size.y]
		break
	inst.free()
	_models[key] = found
	return found


func _prop(name: String, at: Vector3, size: float, yaw: float, shadow := true, wide := false) -> Node3D:
	var mesh := _model_mesh(name, wide)
	if mesh.is_empty():
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = mesh[0]
	mi.scale = Vector3.ONE * (size / maxf(mesh[1], 0.01))
	mi.position = at
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


static func _script_name(n: Node) -> String:
	var s: Script = n.get_script()
	return s.resource_path.get_file() if s != null else ""


# ---------------------------------------------------------------- the rest

func _on_node_added(n: Node) -> void:
	if REST_2D.has(_script_name(n)):
		_rest_2d_only.call_deferred(n)
	if n is GlowMushroom and not n is OxyTree:
		# (one turned up mid-run - the dog's nose: its model too)
		(func():
			if is_instance_valid(n) and n.is_inside_tree() and not _mushrooms.has(n):
				_mushroom(n, (n as Node2D).global_position)).call_deferred()
	if n is SplashFx:
		_splash.call_deferred(n)
	elif n is Sprite2D or n is AnimatedSprite2D or n is PointLight2D:
		_pending.append(n)


## User request (a phone game - heat): what only the hidden 2D world draws -
## its light twins, silhouette shadows, the body's front layer, its rain
## and fireflies (CPU particles) - stops working away unseen; the 3D view
## has its own.
const REST_2D := ["light_twin.gd", "silhouette_shadow.gd", "body_front.gd", "weather_fx.gd"]


func _rest_2d_only(from: Node) -> void:
	if not is_instance_valid(from):
		return
	var all := [from]
	all.append_array(from.find_children("*", "", true, false))
	for n in all:
		if REST_2D.has(_script_name(n)):
			n.process_mode = Node.PROCESS_MODE_DISABLED
			if n is CanvasItem:
				(n as CanvasItem).visible = false


## A splash (SplashFx) in 3D: droplets thrown up and a ring on the water;
## a fish leaping clear in an arc and back in.
const JUMP_FISH := "res://assets/models/fish/rainbow_trout.glb"


func _splash(fx: SplashFx) -> void:
	if not is_instance_valid(fx) or not built:
		return
	var at: Vector2 = fx.global_position
	var y := WATER_Y + 0.02
	var drops := CPUParticles3D.new()
	_splash_drops(drops, to3(at, y), 2.2 if fx.kind != "splash_bite" else 1.4)
	add_child(drops)
	get_tree().create_timer(1.2).timeout.connect(drops.queue_free)
	_splash_ring(at)
	if fx.kind.begins_with("fish_jump") and ResourceLoader.exists(JUMP_FISH):
		var fish: Node3D = (load(JUMP_FISH) as PackedScene).instantiate()
		add_child(fish)
		var box := _aabb(fish)
		var k := 0.45 / maxf(maxf(box.size.x, box.size.z), 0.01)
		fish.scale = Vector3.ONE * k
		var dir := Vector3(1 if fx.kind.ends_with("right") else -1, 0, 0)
		var from := to3(at, WATER_Y) - dir * 0.4
		fish.position = from
		fish.look_at(fish.position + dir, Vector3.UP)
		var tw := create_tween()
		tw.tween_method(func(t: float):
			if is_instance_valid(fish):
				fish.position = from + dir * 0.8 * t + Vector3.UP * 0.55 * sin(t * PI)
				fish.rotation.z = (t - 0.5) * 1.6, 0.0, 1.0, 0.7)
		tw.tween_callback(fish.queue_free)


## User request (the catch's moment): a fish landed comes out of the water where the float was -
## a splash, the fish itself (its species' model, its own length) thrown up along the line in an
## arc and down to the traveller's hands, into the bag. No pose of the traveller's and no wait:
## they're free to walk off as it flies (there are ghosts about).
const LAND_TIME := 0.8
## (the last landed fish's scale, for the tests)
var _landed_k := 0.0
## Its length as shown (m), from its own (user report: every catch came out the same size - a
## floor of 0.35 m took in every fish under 23 cm, most of what the near water gives): a little
## over life size - it's seen from far above - kept in step with the real length, the smallest
## still to be seen (LAND_BASE + its length x LAND_SHOW, LAND_MAX at most).
const LAND_BASE := 0.1
const LAND_SHOW := 1.35
const LAND_MAX := 2.6


static func landed_length(cm: float) -> float:
	return minf(LAND_BASE + maxf(cm, 0.0) / 100.0 * LAND_SHOW, LAND_MAX)


func _show_landed(fish: Dictionary) -> void:
	if not built or str(fish.get("name", "")) == "心臟":
		return
	var id := str(fish.get("id", ""))
	var species := id if FishModel.has_model(id) else "carp"
	var mesh := FishModel.mesh(species)
	if mesh == null:
		return
	# (built here, not by FishModel.make: that rolls the game's dice, and a picture mustn't)
	var body := MeshInstance3D.new()
	body.name = "LandedFish"
	body.mesh = mesh
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = FishModel.SWIM
	var skin_path: String = FishModel.SKINS % species
	mat.set_shader_parameter("skin", load(skin_path) if ResourceLoader.exists(skin_path) else null)
	mat.set_shader_parameter("sway", 0.085)
	# (a golden one - free mode's storms - comes up in gold)
	mat.set_shader_parameter("gold", 1.0 if fish.get("golden", false) else 0.0)
	body.material_override = mat
	add_child(body)
	var box := mesh.get_aabb()
	var long := maxf(maxf(box.size.x, box.size.z), 0.01)
	var length := landed_length(float(fish.get("length", 40.0)))
	_landed_k = length / long
	var k := length / long
	var from := Vector3(_float.global_position.x, WATER_Y, _float.global_position.z)
	var start := pivot.global_position
	if Vector2(from.x - start.x, from.z - start.z).length() > 30.0:
		# (no float to speak of - a catch given, not fought for: from just in front)
		from = start - pivot.global_basis.z * 2.0
		from.y = WATER_Y
	var drops := CPUParticles3D.new()
	_splash_drops(drops, from + Vector3(0, 0.02, 0), 2.6)
	add_child(drops)
	get_tree().create_timer(1.2).timeout.connect(drops.queue_free)
	_ring_at(from + Vector3(0, 0.01, 0))
	var high := clampf(Vector2(from.x - start.x, from.z - start.z).length() * 0.35, 0.9, 2.2)
	var tw := create_tween()
	tw.tween_method(func(t: float):
		if not is_instance_valid(body) or not is_instance_valid(pivot):
			return
		# (to where the traveller is now, not where they were)
		var to := pivot.global_position + Vector3(0, 1.05, 0)
		var e := 1.0 - pow(1.0 - t, 1.6)
		var at := from.lerp(to, e) + Vector3.UP * high * sin(e * PI)
		var ahead := from.lerp(to, minf(e + 0.05, 1.0)) + Vector3.UP * high * sin(minf(e + 0.05, 1.0) * PI)
		var dir := ahead - at
		body.global_position = at
		if dir.length() > 0.001:
			# (the models lie along +x: head first up the line, thrashing as it comes)
			var yaw := atan2(-dir.z, dir.x)
			var pitch := atan2(dir.y, Vector2(dir.x, dir.z).length())
			body.global_basis = Basis.from_euler(Vector3(sin(t * 34.0) * 0.5, yaw, pitch))
		# (shrinking into the bag over the last of the way)
		body.scale = Vector3.ONE * k * clampf((1.0 - t) / 0.18, 0.0, 1.0)
		mat.set_shader_parameter("beat", t * 30.0), 0.0, 1.0, LAND_TIME)
	tw.tween_callback(body.queue_free)


## Stands up the pictures (and lights) under `n` that nothing else shows.
func _scan(n: Node) -> void:
	if n == self or n is CanvasLayer or n is SubViewport or MODELLED.has(_script_name(n)):
		return
	if n == player or n.name in ["Bobber", "Line", "GroundBackground", "Darkness"] and n.get_parent() == main:
		return
	if _creature_kind(n) != "":
		_add_creature(n)
	if (n is Sprite2D or n is AnimatedSprite2D) and not _replaced.has(n) and not _modelled(n):
		_stand_up(n)
	elif n is PointLight2D:
		_add_light(n)
	for c in n.get_children():
		_scan(c)


# ---------------------------------------------------------------- the creatures

## User request: the animals, the ghosts and the willow were the 2D
## pictures stood up - 3D models now (tools/build_run3d_models.py), each
## moving and turning as its 2D one does, its clip by how fast it goes
## (or what it's doing). kind: [size (m), sized by its height ("h") or its
## length ("l"), raised off the ground (m)]. The small ones are made a
## little larger than life, as the 2D pictures made them, to be seen.
## (the dragon: user request, 20% bigger than first made)
const CREATURES := {
	"deer": [1.5, "h", 0.0], "stag": [1.8, "h", 0.0], "fox": [0.62, "h", 0.0], "wolf": [0.9, "h", 0.0],
	"husky": [0.8, "h", 0.0], "shiba": [0.62, "h", 0.0], "horse": [1.9, "h", 0.0], "white_horse": [1.9, "h", 0.0],
	"cow": [1.5, "h", 0.0], "bull": [1.6, "h", 0.0], "donkey": [1.35, "h", 0.0], "alpaca": [1.6, "h", 0.0],
	"rat": [0.8, "l", 0.0], "frog": [0.5, "l", 0.0], "snake": [1.3, "l", 0.0], "spider": [0.65, "l", 0.0],
	"black_spider": [0.6, "l", 0.0], "wasp": [0.45, "l", 0.55], "grasshopper": [0.45, "l", 0.0],
	"ghost": [1.1, "h", 0.9], "dragon": [2.76, "h", 0.0], "water_ghost": [1.6, "h", 0.0], "willow": [1.5, "h", 0.0],
	# (the desert's: tools/make_desert_animals.py)
	"hyena": [1.05, "h", 0.0], "camel": [2.4, "h", 0.0], "iguana": [0.85, "l", 0.0], "scorpion": [0.5, "l", 0.0],
	# (the villages' farm animals and birds: tools/make_farm_animals.py - the crow's height its standing
	# one; it flies off low in its own Run clip)
	"sheep": [0.95, "h", 0.0], "calf": [1.15, "h", 0.0], "chicken": [0.42, "h", 0.0], "rooster": [0.55, "h", 0.0],
	"crow": [0.42, "h", 0.0],
}
const CREATURE_DIR := "res://assets/models/run3d/"
const BY_SCRIPT := {"ghost.gd": "ghost", "big_ghost.gd": "dragon", "water_ghost.gd": "water_ghost", "willow.gd": "willow"}
## User request (12/9, "老龜取代柳"): the elder by the altar is the old turtle now - the user's Meshy
## Peaceful Turtle Sage on the game's skeleton (assets/models/characters/turtle.glb, tools/
## build_meshy_character.py "turtle", its shell kept whole by tools/fix_turtle_shell.py), with every
## character's clips: Idle, Walk, and Pray as it tends the altar. In its right hand its crook (tools/
## make_crook.py), its foot on the ground where the turtle stands. (Its size - 1.5 m, a little shorter than
## the travellers - is mine for now; the user can change it.)
const CREATURE_MODEL := {"willow": "res://assets/models/characters/turtle.glb"}
const TURTLE_CROOK := "res://assets/models/run3d/turtle_crook.glb"
## (the hand it holds the crook in; how far from the wrist to the knuckles its palm is)
const CROOK_HAND := "hand_r"
const CROOK_PALM := 0.55
## Praying, its hands are at its chest: the crook's stood in the ground at its right side meanwhile (m, its
## own frame: +x its left, +z ahead), and taken up again after - held in the praying hands it lay across
## the air.
const CROOK_PLANT := Vector3(-0.45, 0.0, 0.12)
## node -> {node: Node3D (the holder), model, anim, clip, yaw, last (2D pos)}
var _creatures := {}
var _rune_glow: Array = []
## User request: the big ghost is a dragon now (tools/build_dragon_sage.py:
## the user's Meshy model, rigged) - and, as the ghost did, a lantern
## glowing green in its right hand, hung from its bail (CharacterRig.
## LAMP_BAIL), swinging as it moves; the 2D one's light (BigGhost.
## lamp_light) drawn from it - set a little off its body (DRAGON_LIGHT_OFF)
## and dimmer (user report: lit from that close it was a glare). User
## request: the lantern down at its side as it goes about; held up -
## Idle_Lamp stood, the arm raised (DragonRig.raise) on the move - when the
## traveller's within DRAGON_NOTICE or another creature within
## DRAGON_NOTICE_ANY (m).
const DRAGON_HAND := "hand_r"
const DRAGON_LAMP_SIZE := 1.3
const DRAGON_LIGHT_OFF := 0.35
const DRAGON_LIGHT_POWER := 0.65
const DRAGON_NOTICE := 7.0
const DRAGON_NOTICE_ANY := 4.0
## (user request: no clipping) It's drawn never nearer the traveller than
## this (m) - the 2D one catches from closer (BigGhost.CATCH_RADIUS) - so
## its body stays out of theirs, reaching for them; and its long tail is
## swung aside, up to TAIL_DODGE (rad), when it would sweep through a tree
## or a rock (checked at these shares of its length from the root).
const DRAGON_ROOM := 1.2
const TAIL_DODGE := 0.9
const TAIL_CHECK := [0.5, 1.0]
const DRAGON_LAMP_GREEN := Color(0.55, 1.0, 0.6)
## How closely (1/s) the dragon's body follows the 2D one by what it's doing - loosely about its
## business (it rounds a corner), closer after you, at once holding or eating - and how far
## behind (m) it may be before it hurries to keep up (DragonGait).
const DRAGON_FOLLOW := {BigGhost.Mode.WANDER: 8.0, BigGhost.Mode.SUSPICIOUS: 6.0, BigGhost.Mode.SEARCH: 8.0,
	BigGhost.Mode.REST: 8.0, BigGhost.Mode.CHASE: 6.0, BigGhost.Mode.GRAB: 16.0, BigGhost.Mode.EAT: 10.0}
const DRAGON_LAG := 0.8
## User request: the snowy map's big ghost is the black two-tailed dragon (dragon_black.glb -
## tools/build_dragon_warden.py: the first dragon, rigged as the red one is, two tails, red eyes),
## the forest lake's the red one; the same ghost, the same behaviour - only its model, a size
## DRAGON_BLACK_SIZE times the red one's, and its lantern red (DRAGON_LAMP_RED, its light too).
const DRAGON_BLACK := "dragon_black"
const DRAGON_BLACK_SIZE := 1.15
const DRAGON_LAMP_RED := Color(1.0, 0.36, 0.28)
## (user request: the glass's glow too bright, gone white - soft, the green
## of its light kept)
const DRAGON_LAMP_GLOW := 0.4
## (user request: the lantern stiff on the hand - it hangs from it, a
## pendulum swung by how the hand moves; its damping per second)
const DRAGON_LAMP_DAMP := 0.35
const DRAGON_LAMP_TILT := 0.9


## What 3D model `n` (a node of the 2D world) is shown as ("": none).
func _creature_kind(n: Node) -> String:
	var kind := ""
	if n is Critter:
		kind = (n as Critter).species
	else:
		kind = BY_SCRIPT.get(_script_name(n), "")
	if kind == "" or not CREATURES.has(kind) or not ResourceLoader.exists(_creature_path(kind)):
		return ""
	return kind


func _creature_path(kind: String) -> String:
	return CREATURE_MODEL.get(kind, CREATURE_DIR + kind + ".glb")


## Under something shown as a model (its own pictures not stood up; its
## glows - added on - still are).
func _modelled(n: Node) -> bool:
	var cm := (n as CanvasItem).material as CanvasItemMaterial if n is CanvasItem else null
	if cm != null and cm.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD:
		return false
	var p := n.get_parent()
	while p != null and p != main:
		if _creatures.has(p):
			return true
		p = p.get_parent()
	return false


func _add_creature(n: Node) -> void:
	if _creatures.has(n):
		return
	var kind := _creature_kind(n)
	# (user report: a green ball by the dragon's tail - the 2D ghost's lamp
	# glow stood up as a picture; its lantern's the light now)
	var glow := n.get_node_or_null("Glow")
	if glow != null and kind == "dragon":
		_replaced[glow] = true
	var holder := Node3D.new()
	holder.name = "Creature_" + kind
	add_child(holder)
	var black := kind == "dragon" and _snow and ResourceLoader.exists(CREATURE_DIR + DRAGON_BLACK + ".glb")
	var model: Node3D = (load(CREATURE_DIR + DRAGON_BLACK + ".glb" if black else _creature_path(kind)) as PackedScene).instantiate()
	holder.add_child(model)
	var box := _aabb(model)
	var spec: Array = CREATURES[kind]
	var along := box.size.y if spec[1] == "h" else maxf(box.size.x, box.size.z)
	var k := float(spec[0]) * (DRAGON_BLACK_SIZE if black else 1.0) / maxf(along, 0.001)
	model.scale = Vector3.ONE * k
	model.position = Vector3(-(box.position.x + box.size.x * 0.5) * k, -box.position.y * k + float(spec[2]),
		-(box.position.z + box.size.z * 0.5) * k)
	var small: bool = float(spec[0]) < 1.0 and spec[1] == "l"
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if small or _low \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_weather(model, kind)
	if _snow and WINTER_COAT.has(kind):
		_winter_coat(model, float(WINTER_COAT[kind]))
	elif _desert and DESERT_COAT.has(kind):
		# (the desert's: a pale, sandy coat - a fox of the sands)
		_winter_coat(model, float(DESERT_COAT[kind]), SAND_COAT)
	var anim: AnimationPlayer = null
	var aps := model.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		anim = aps[0]
		for a in anim.get_animation_list():
			if a != "Claw" and a != "Eat" and a != "Attack":
				anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	var at := (n as Node2D).global_position
	_creatures[n] = {"node": holder, "model": model, "anim": anim, "clip": "", "kind": kind, "yaw": 0.0,
		"last": at, "size": float(spec[0]) * (DRAGON_BLACK_SIZE if black else 1.0), "lift": float(spec[2]),
		"time": _rng.randf() * 10.0}
	if kind == "dragon":
		_creatures[n].black = black
		_creatures[n].lamp_color = DRAGON_LAMP_RED if black else DRAGON_LAMP_GREEN
		# (the 2D ghost's lamp light - the 3D one drawn from it - the same colour)
		var light := n.get_node_or_null("LampLight") as PointLight2D
		if light != null and black:
			light.color = DRAGON_LAMP_RED
	if kind == "dragon":
		_dragon_gear(_creatures[n], model)
		# (user request: its own moves - the user's clips - picked, timed and turned by its gait)
		var mv: Dictionary = DragonMoves.MOVES.get(DRAGON_BLACK if black else "dragon", {})
		if anim != null and not mv.is_empty() and anim.has_animation("Start"):
			_creatures[n].gait = DragonGait.new(anim, mv, model.scale.x, 0.0)
	if kind == "ghost" and ghost_mist:
		_mist_ghost(_creatures[n], model)
	if kind == "willow":
		_turtle_crook(_creatures[n], model)


const GHOST_MIST := preload("res://shaders/ghost_mist.gdshader")
## The airy ghost's drift: its spring (how quickly it follows where the game has it - rad/s - and
## how little it settles: under 1 it sways past and back), its weave as it goes (m, rad/s), its
## rise and fall (a slow change of height, m, and two bobs that don't keep time), how far it
## leans and banks (rad), how quickly it turns to face the way it's going (/s) - and, still and
## near, to look at the traveller (/s, m).
const MIST_SPRING := 4.2
const MIST_DAMP := 0.62
const MIST_WEAVE := Vector2(0.12, 1.3)
const MIST_HEIGHT := 0.2
const MIST_BOB := Vector2(0.09, 0.05)
const MIST_LEAN := 0.3
const MIST_BANK := 0.3
const MIST_TURN := 5.0
const MIST_LOOK := Vector2(2.0, 10.0)
## (the middle of its head, over its holder: m)
const MIST_HEAD := Vector3(-0.18, 1.6, 0.05)
## Its hands (user request: not stuck on stiffly) - on a spring of their own (rad/s, damping:
## they swing past and back) toward where its going leaves them: trailing behind (s of its
## speed, at most m) and lifted (m). The shader bends its arms to them and paws the air.
const HAND_SPRING := 4.5
const HAND_DAMP := 0.35
const HAND_TRAIL := Vector2(0.14, 0.22)
const HAND_LIFT := 0.08
## Its tail (user request: it went one way only - the model's own curl): straightened in the
## shader and hung where this spring has it (its tip, m in its holder's space) - behind its going
## (s of its speed, at most m), draped back TAIL_REST m at rest; slower than its hands, so it lags.
const TAIL_SPRING := 2.8
const TAIL_DAMP := 0.32
const TAIL_TRAIL := Vector2(0.32, 0.6)
const TAIL_REST := 0.22
## Its blinks (user request): every so often (s), quick (s), now and then twice over.
const BLINK_GAP := Vector2(1.5, 5.0)
const BLINK_TIME := 0.16
const BLINK_TWICE := 0.25


## The ghost made airy (ghost_mist): its body thins into mist from the waist down (the hard tail
## goes with it - shaders/ghost_mist.gdshader), its arms bending with its going; its eyes kept,
## and blinking; a soft shadow under it, smaller and fainter the higher it is.
func _mist_ghost(c: Dictionary, model: Node3D) -> void:
	var parts: Array = model.find_children("*", "MeshInstance3D", true, false)
	var body: MeshInstance3D = null
	for mi in parts:
		if body == null or _verts(mi) > _verts(body):
			body = mi
	var thin := ShaderMaterial.new()
	thin.shader = GHOST_MIST
	var whole := ShaderMaterial.new()
	whole.shader = GHOST_MIST
	whole.set_shader_parameter("waist", 0.0)
	whole.set_shader_parameter("gone", 0.0)
	whole.set_shader_parameter("core_alpha", 0.78)
	var eye := StandardMaterial3D.new()
	eye.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye.albedo_color = Color(0.05, 0.04, 0.09)
	var glint := StandardMaterial3D.new()
	glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glint.albedo_color = Color(0.92, 0.95, 1.0)
	var lit: Array = []
	var eyes: Array = []
	var glints: Array = []
	for mi in parts:
		var m := mi as MeshInstance3D
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count():
			m.set_surface_override_material(i, null)
		if m == body:
			m.material_override = thin
			lit.append(m)
		elif _verts(m) < 60:
			# (the glints in its eyes: the two least)
			m.material_override = glint
			glints.append(m)
		elif _verts(m) < 100:
			m.material_override = eye
			eyes.append(m)
		else:
			# (the claws: whole, bent along with its arms)
			m.material_override = whole
			lit.append(m)
	c.mist = lit
	c.mats = [thin, whole]
	# (each eye closes about its middle - up is up in the model - its glint with it)
	var lids: Array = []
	for e in eyes:
		lids.append([e, (e as Node3D).transform, (e as Node3D).transform * (e as MeshInstance3D).get_aabb().get_center()])
	for g in glints:
		var at: Vector3 = (g as Node3D).transform * (g as MeshInstance3D).get_aabb().get_center()
		var mid := at
		for l in lids:
			if (l[2] as Vector3).distance_to(at) < mid.distance_to(at) or mid == at:
				mid = l[2]
		lids.append([g, (g as Node3D).transform, mid])
	c.lids = lids
	c.phase = _rng.randf() * TAU
	c.blink_at = float(c.time) + _rng.randf_range(BLINK_GAP.x, BLINK_GAP.y)
	c.blink_t = -1.0
	c.twice = false
	c.hand = Vector3.ZERO
	c.hand_v = Vector3.ZERO
	c.tail = Vector3(0.0, 0.0, -TAIL_REST)
	c.tail_v = Vector3.ZERO
	var holder: Node3D = c.node
	var blob := MeshInstance3D.new()
	blob.name = "Shadow"
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.2, 1.2)
	blob.mesh = plane
	var shade := StandardMaterial3D.new()
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_texture = _soft_round()
	shade.albedo_color = Color(0.0, 0.0, 0.02, 0.45)
	blob.material_override = shade
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blob.top_level = true
	holder.add_child(blob)
	c.blob = blob
	c.shade = shade


static func _verts(m: MeshInstance3D) -> int:
	return m.mesh.surface_get_array_len(0) if m.mesh != null and m.mesh.get_surface_count() > 0 else 0


## A soft round spot, white in the middle fading out to its edge.
var _round_tex: GradientTexture2D


func _soft_round() -> GradientTexture2D:
	if _round_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		_round_tex = GradientTexture2D.new()
		_round_tex.gradient = g
		_round_tex.fill = GradientTexture2D.FILL_RADIAL
		_round_tex.fill_from = Vector2(0.5, 0.5)
		_round_tex.fill_to = Vector2(1.0, 0.5)
		_round_tex.width = 64
		_round_tex.height = 64
	return _round_tex


## The airy ghost where the game has it: following on a spring (eased off, swaying a little past
## where it stops), weaving as it goes, rising and falling; facing the way it really goes (and,
## stopped near the traveller, looking at them); leaning into its going and banking into its
## turns about the way it goes, not the way it faces; its hands trailing and swinging; blinking;
## its shadow under it.
func _drift_ghost(c: Dictionary, node: Node2D, delta: float) -> void:
	var holder: Node3D = c.node
	var at := node.global_position
	var goal3 := to3(at)
	var goal := Vector2(goal3.x, goal3.z)
	if not c.has("p") or (c.p as Vector2).distance_to(goal) > 4.0:
		c.p = goal
		c.v = Vector2.ZERO
		c.pitch = 0.0
		c.roll = 0.0
		c.erase("seen")
	var p: Vector2 = c.p
	var v: Vector2 = c.v
	var acc := (goal - p) * MIST_SPRING * MIST_SPRING - v * 2.0 * MIST_DAMP * MIST_SPRING
	v += acc * delta
	p += v * delta
	c.p = p
	c.v = v
	var speed := v.length()
	var going := clampf(speed / 1.6, 0.0, 1.0)
	var dir := v / speed if speed > 0.05 else Vector2.ZERO
	var t: float = c.time
	var shown := p + Vector2(-dir.y, dir.x) * MIST_WEAVE.x * sin(t * MIST_WEAVE.y) * going
	var y := ground_y(at)
	var rise := MIST_HEIGHT * sin(t * 0.5 + float(c.phase)) \
		+ (MIST_BOB.x * sin(t * 1.9) + MIST_BOB.y * sin(t * 0.83 + 1.1)) * (1.0 - 0.5 * going) + 0.12 * going
	holder.position = Vector3(shown.x, y + rise, shown.y)
	# Facing: the way it really goes (its weave too); stopped near the traveller, at them.
	var moved: Vector2 = (shown - (c.get("seen", shown) as Vector2)) / maxf(delta, 0.001)
	c.seen = shown
	var want := float(c.yaw)
	var rate := 0.0
	if moved.length() > 0.25:
		want = atan2(moved.x, moved.y)
		rate = MIST_TURN * clampf(moved.length() / 0.8, 0.3, 1.0)
	elif pivot != null:
		var to := Vector2(pivot.global_position.x, pivot.global_position.z) - shown
		if to.length() < MIST_LOOK.y and to.length() > 0.3:
			want = atan2(to.x, to.y)
			rate = MIST_LOOK.x
	var yaw := lerp_angle(float(c.yaw), want, minf(1.0, delta * rate))
	var turn := angle_difference(float(c.yaw), yaw) / maxf(delta, 0.001)
	c.yaw = yaw
	# Leaning into its going and banking into its turns - about the way it goes.
	var ahead := acc.dot(dir) if speed > 0.05 else 0.0
	c.pitch = lerpf(c.pitch, clampf(speed * 0.12 + ahead * 0.05, -0.18, MIST_LEAN), minf(1.0, delta * 3.0))
	c.roll = lerpf(c.roll, clampf(turn * 0.22, -MIST_BANK, MIST_BANK), minf(1.0, delta * 3.0))
	var go3 := Vector3(dir.x, 0.0, dir.y)
	var left := Vector3(cos(yaw), 0.0, -sin(yaw))
	var tilt := go3 * float(c.pitch) + left * (float(c.roll) + 0.05 * sin(t * 1.1))
	var lean := Basis.IDENTITY
	if tilt.length() > 0.0001:
		lean = Basis(Vector3.UP.cross(tilt).normalized(), tilt.length())
	var breath := sin(t * 2.4)
	holder.basis = lean * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(1.0 - 0.035 * breath, 1.0 + 0.045 * breath, 1.0 - 0.035 * breath))
	# Its hands: trailing behind its going, lifted, swinging past and back.
	var mine := holder.global_basis.orthonormalized().inverse() * Vector3(v.x, 0.0, v.y)
	var reach := (-mine * HAND_TRAIL.x).limit_length(HAND_TRAIL.y) + Vector3(0.0, HAND_LIFT * going, 0.0)
	var hand: Vector3 = c.hand
	var hand_v: Vector3 = c.hand_v
	hand_v += ((reach - hand) * HAND_SPRING * HAND_SPRING - hand_v * 2.0 * HAND_DAMP * HAND_SPRING) * delta
	hand += hand_v * delta
	c.hand = hand
	c.hand_v = hand_v
	# Its tail: behind its going, on a slower spring - lagging, swinging past and back.
	var trail := Vector3(-mine.x, 0.0, -mine.z) * TAIL_TRAIL.x
	var tail_want := (Vector3(0.0, 0.0, -TAIL_REST) + trail).limit_length(TAIL_TRAIL.y)
	var tail: Vector3 = c.tail
	var tail_v: Vector3 = c.tail_v
	tail_v += ((tail_want - tail) * TAIL_SPRING * TAIL_SPRING - tail_v * 2.0 * TAIL_DAMP * TAIL_SPRING) * delta
	tail += tail_v * delta
	c.tail = tail
	c.tail_v = tail_v
	var head := holder.transform * MIST_HEAD
	for m in c.mist:
		(m as GeometryInstance3D).set_instance_shader_parameter("base_y", holder.position.y)
		(m as GeometryInstance3D).set_instance_shader_parameter("center", head)
	for mat in c.mats:
		(mat as ShaderMaterial).set_shader_parameter("to_ghost", Projection(holder.global_transform.affine_inverse()))
		(mat as ShaderMaterial).set_shader_parameter("from_ghost", Projection(holder.global_transform))
		(mat as ShaderMaterial).set_shader_parameter("hand", hand)
		(mat as ShaderMaterial).set_shader_parameter("tail", tail)
		(mat as ShaderMaterial).set_shader_parameter("paw_t", t + float(c.phase))
	_blink(c, t, delta)
	var blob: MeshInstance3D = c.blob
	var high := clampf((rise + MIST_HEIGHT) / (2.0 * MIST_HEIGHT + 0.2), 0.0, 1.0)
	blob.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * lerpf(1.05, 0.75, high)),
		Vector3(shown.x, maxf(y, WATER_Y) + 0.03, shown.y))
	var shade: StandardMaterial3D = c.shade
	shade.albedo_color = Color(shade.albedo_color, lerpf(0.5, 0.25, high))


## The airy ghost's eyes (user request: blinking now and then): shut and open again quickly,
## every BLINK_GAP s or so, sometimes twice over.
func _blink(c: Dictionary, t: float, delta: float) -> void:
	if float(c.blink_t) < 0.0:
		if t >= float(c.blink_at):
			c.blink_t = 0.0
	else:
		c.blink_t = float(c.blink_t) + delta
	var shut := 0.0
	if float(c.blink_t) >= 0.0:
		var u := float(c.blink_t) / BLINK_TIME
		if u >= 1.0:
			c.blink_t = -1.0
			if c.twice:
				c.twice = false
				c.blink_at = t + 0.08
			else:
				c.twice = _rng.randf() < BLINK_TWICE
				c.blink_at = t + _rng.randf_range(BLINK_GAP.x, BLINK_GAP.y)
		else:
			shut = sin(PI * u)
	var squeeze := Vector3(1.0, 1.0 - 0.9 * shut, 1.0)
	for l in c.lids:
		var mid: Vector3 = l[2]
		(l[0] as Node3D).transform = Transform3D(Basis.from_scale(squeeze), mid - mid * squeeze) * (l[1] as Transform3D)


## An animal faded by `f` (0: as it is, 1: gone): each of its surfaces swapped for a see-through
## copy (a winter coat's snow shader dithered away instead - `vanish`), put back once it's whole.
func _fade_creature(c: Dictionary, f: float) -> void:
	if f <= 0.001 and not c.has("fading"):
		return
	if not c.has("fading"):
		var list: Array = []
		var model: Node = c.model
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if m.mesh == null:
				continue
			for s in m.mesh.get_surface_count():
				var had := m.get_surface_override_material(s)
				var src := m.get_active_material(s)
				var see: Material = null
				if src is StandardMaterial3D:
					var copy := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
					copy.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					copy.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
					see = copy
				list.append([m, s, had, src, see])
		c.fading = list
	for e in c.fading:
		var m: MeshInstance3D = e[0]
		var s: int = e[1]
		if e[4] is StandardMaterial3D:
			var see: StandardMaterial3D = e[4]
			see.albedo_color.a = (e[3] as StandardMaterial3D).albedo_color.a * (1.0 - f)
			m.set_surface_override_material(s, see if f > 0.001 else e[2])
		elif e[3] is ShaderMaterial:
			(e[3] as ShaderMaterial).set_shader_parameter("vanish", f)
	if f <= 0.001:
		c.erase("fading")


## The snowy map's animals in their winter coats: how white each goes (the fox an arctic fox,
## the wolf a white one, the deer only paler).
const WINTER_COAT := {"fox": 0.88, "wolf": 0.8, "husky": 0.6, "deer": 0.4, "stag": 0.4}
const DESERT_COAT := {"fox": 0.6, "wolf": 0.45, "deer": 0.3, "stag": 0.3}
const SAND_COAT := Color(0.86, 0.72, 0.52)


func _winter_coat(model: Node3D, share: float, coat := Color(0.9, 0.92, 0.96)) -> void:
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for s in m.mesh.get_surface_count():
			var src := m.get_active_material(s)
			if src is StandardMaterial3D:
				var mat := _snowed(src as StandardMaterial3D, false)
				mat.set_shader_parameter("cover", 0.0)
				mat.set_shader_parameter("whiten", share)
				mat.set_shader_parameter("snow_color", coat)
				m.set_surface_override_material(s, mat)


## The dragon's lantern on its hand, its tail and wings swaying
## (EarTailSway: the tail_* and wing_* bones).
func _dragon_gear(c: Dictionary, model: Node3D) -> void:
	var sks := model.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return
	var sk := sks[0] as Skeleton3D
	var rig := DragonRig.new()
	# (its takeoffs and landings its own: told when it means to fly - _dragon_flight)
	rig.auto_fly = true
	sk.add_child(rig)
	sk.add_child(EarTailSway.new())
	c.rig = rig
	# (its tail at rest, in the model: the root and the tip - the dodge)
	var root := sk.find_bone("tail_01")
	var last := -1
	var k := 1
	while sk.find_bone("tail_%02d" % k) >= 0:
		last = sk.find_bone("tail_%02d" % k)
		k += 1
	if root >= 0 and last >= 0:
		var to_model := model.global_transform.affine_inverse() * sk.global_transform
		var tip_rest := sk.get_bone_global_rest(last)
		c.tail_root = to_model * sk.get_bone_global_rest(root).origin
		c.tail_tip = to_model * (tip_rest.origin + tip_rest.basis.y * (tip_rest.origin - sk.get_bone_global_rest(sk.get_bone_parent(last)).origin).length())
	var hand := BoneAttachment3D.new()
	hand.bone_name = DRAGON_HAND
	sk.add_child(hand)
	var lamp: Node3D = CharacterRig.LAMP.instantiate()
	lamp.name = "GreenLantern"
	add_child(lamp)
	for mi in lamp.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (user request: green only where it burns, not the whole lantern)
	lamp_glow(lamp, c.get("lamp_color", DRAGON_LAMP_GREEN)).set_shader_parameter("glow", DRAGON_LAMP_GLOW)
	var glow := OmniLight3D.new()
	glow.name = "Flame"
	glow.light_cull_mask = ~LAMP_LAYER
	glow.light_color = c.get("lamp_color", DRAGON_LAMP_GREEN)
	glow.light_energy = 0.6
	glow.omni_range = 0.9
	glow.position = Vector3(0, 0.13, 0)
	lamp.add_child(glow)
	c.hand = hand
	c.lamp = lamp
	c.swing = Vector2.ZERO
	c.swing_vel = Vector2.ZERO
	c.hand_last = Vector3.ZERO
	# (hung once the skeleton's posed for the frame - the fist where it is now, not a frame behind)
	sk.skeleton_updated.connect(func(): _hang_dragon_lamp(c, get_process_delta_time()))


## Whether the dragon at `at` has someone near: the traveller within
## DRAGON_NOTICE, another creature within DRAGON_NOTICE_ANY.
func _dragon_notices(n: Node, at: Vector2) -> bool:
	if player != null and player.global_position.distance_to(at) < DRAGON_NOTICE * PX:
		return true
	for other in _creatures:
		if other != n and is_instance_valid(other) and (_creatures[other].node as Node3D).visible \
				and (other as Node2D).global_position.distance_to(at) < DRAGON_NOTICE_ANY * PX:
			return true
	return false


## User request: the dragon walked on the water - now it flies over it, taking off and landing as
## a dragon does (DragonRig.TAKEOFF, LANDING: about two seconds each way on its rounds). Seeing
## it'll cross - water ahead on its way, far enough off for all of its takeoff at the pace it's going
## (DRAGON_LOOK_STEP m at a time), and where it's going beyond that - it means to fly
## (DragonRig.want_fly); come to it late (turned toward it near the shore), it takes off the quicker
## (DragonRig.fly_rate). Over the water it keeps flying - unless the far shore is as near as its
## landing takes, and it's going on past it. Its height (DRAGON_FLY_LIFT m) as far as the rig has it
## up (DragonRig.airborne), bobbing with the beat. The lift (m).
## (m: how high on the traveller the dragon looks - DragonRig.look_at)
const DRAGON_LOOK_AT := 0.9
const DRAGON_LOOK_STEP := 0.4
const DRAGON_LOOK_MORE := 0.8
const DRAGON_FLY_LIFT := 0.45
## (its coming down out of the sky: from this high (m), down by this long (s) into it)
const DRAGON_DESCEND_FROM := 9.0
const DRAGON_DESCEND_DROP := 2.4


func _dragon_flight(c: Dictionary, n: Node, at: Vector2, vel: Vector2, _delta: float) -> float:
	var rig: DragonRig = c.get("rig")
	if rig == null:
		return 0.0
	# User request: it comes onto the map down out of the sky (BigGhost.descending): flying in high
	# (DRAGON_DESCEND_FROM m up), beating down to the ground (gone by DRAGON_DESCEND_DROP s), then
	# landing as it does (its flare, settling, folding) - begun DragonRig.LANDING's span from the end.
	var falling := float(n.get("descending")) if n.get("descending") != null else 0.0
	if falling > 0.0:
		var nth := int(n.get("descents"))
		if int(c.get("descent", -1)) != nth:
			c.descent = nth
			rig.arrive_flying()
		var t := BigGhost.DESCEND_TIME - falling
		var land: float = DragonRig.LANDING.flare + DragonRig.LANDING.settle
		rig.want_fly = falling > land + 0.25
		rig.fly_rate = 1.0
		c.fly = rig.fly
		var high := DRAGON_DESCEND_FROM * pow(1.0 - clampf(t / DRAGON_DESCEND_DROP, 0.0, 1.0), 2.0)
		var beat := 0.06 * sin(TAU * (rig.beat_phase - 0.55)) * smoothstep(0.5, 1.0, rig.airborne)
		return (DRAGON_FLY_LIFT + beat) * rig.airborne + high
	var zones := _zones()
	var over := _over_water(at, zones)
	var speed := vel.length() / PX
	var quick := 1.0 + clampf((speed - 0.3) / 2.2, 0.0, 1.0)
	var goal: Variant = n.get("_target")
	var reach: float = at.distance_to(goal) / PX if goal is Vector2 else 9999.0
	var dir := vel.normalized() if speed > 0.05 else Vector2.ZERO
	var want := over
	var rate := 1.0
	if not over and speed > 0.2:
		# (only water it'll really reach: not past where it's going)
		var takeoff: float = (DragonRig.TAKEOFF.unfold + DragonRig.TAKEOFF.power) / quick
		var look := minf(speed * takeoff + DRAGON_LOOK_MORE, reach + 0.7)
		var m := DRAGON_LOOK_STEP
		while m <= look:
			if _over_water(at + dir * m * PX, zones):
				want = true
				# (late: quicker, to be up by the shore)
				rate = maxf(1.0, speed * takeoff / maxf(m - 0.2, 0.3))
				break
			m += DRAGON_LOOK_STEP
	elif over and speed > 0.2:
		# (the far shore as near as its landing takes - and going on past it: down onto it)
		var flare: float = DragonRig.LANDING.flare / quick
		var m := DRAGON_LOOK_STEP * 0.5
		while m <= speed * flare + 0.3:
			if not _over_water(at + dir * m * PX, zones):
				if reach > m + 0.4:
					want = false
				break
			m += DRAGON_LOOK_STEP * 0.5
	if want and not rig.want_fly:
		c.fly_rate = rate
	elif not want and rig.want_fly:
		c.fly_rate = 1.0
	rig.want_fly = want
	# (over the water and not yet up - turned onto it, or set down on it: no time to lose)
	var hurried := 3.0 if over and rig.airborne < 0.4 else 1.0
	rig.fly_rate = maxf(float(c.get("fly_rate", 1.0)), hurried) if rig.air_state != DragonRig.Air.CRUISE else 1.0
	c.fly = rig.fly
	# (it rises as its wings come down, a little after: highest at the stroke's end)
	var bob := 0.06 * sin(TAU * (rig.beat_phase - 0.55)) * smoothstep(0.5, 1.0, rig.airborne)
	return (DRAGON_FLY_LIFT + bob) * rig.airborne


## (open water under `p`: past the shore's edge, and no deck over it)
func _over_water(p: Vector2, zones: Array) -> bool:
	if _depth(p, zones) < 3.0:
		return false
	for w in _walk:
		if (w[0] as Rect2).has_point(p):
			return false
	return true


## The dragon's wings open when it hunts or holds someone, folded calm; its
## tail swung clear of any tree or rock it would sweep through.
func _dragon_rig(c: Dictionary, n: Node, mode: int) -> void:
	var rig: DragonRig = c.get("rig")
	if rig == null:
		return
	match mode:
		BigGhost.Mode.GRAB:
			# (holding someone: its wings half raised over them - not freed in time, spread wide: its claim)
			rig.spread = 0.45
		BigGhost.Mode.SEARCH, BigGhost.Mode.SUSPICIOUS:
			rig.spread = 0.45
		_:
			# (user request: chasing on land, its wings stay folded)
			rig.spread = 0.0
	rig.display = 1.0 if mode == BigGhost.Mode.GRAB and bool(n.get("claiming")) else 0.0
	# (nightfall's roar: its maw wide open, shuddering - BigGhost.roar_left)
	var roar := float(n.get("roar_left")) if n.get("roar_left") != null else 0.0
	var total := float(n.get("roar_total")) if n.get("roar_total") != null else BigGhost.ROAR_TIME
	var opened := clampf((total - roar) / 0.25, 0.0, 1.0) * clampf(roar / 0.3, 0.0, 1.0)
	rig.mouth = (0.9 + 0.08 * sin(c.time * 31.0)) * opened if roar > 0.0 else 0.0
	# (its scream over whoever it's taken: its maw open too)
	if c.get("clip", "") == "Scream":
		rig.mouth = maxf(rig.mouth, 0.85 + 0.1 * sin(c.time * 27.0))
	if not c.has("tail_root"):
		return
	var holder: Node3D = c.node
	var model: Node3D = c.model
	var to_world := holder.global_transform * model.transform
	var root: Vector3 = to_world * (c.tail_root as Vector3)
	var tip: Vector3 = to_world * (c.tail_tip as Vector3)
	var best := 0.0
	for turn in [0.0, 0.45, -0.45, TAIL_DODGE, -TAIL_DODGE]:
		var clear := true
		for share in TAIL_CHECK:
			var at := root + (tip - root).rotated(Vector3.UP, turn) * float(share)
			if not Solids.is_free(get_tree(), to2(at), 6.0):
				clear = false
				break
		if clear:
			best = turn
			break
	rig.tail_turn = best


## Hung from the dragon's fist by its bail (user request: carried for real - its bail through the
## fist, DragonRig.grip - not floating at the wrist), upright, swinging as the hand moves (a
## pendulum, as the traveller's); its bail along the fist's knuckles.
func _hang_dragon_lamp(c: Dictionary, delta: float) -> void:
	if not is_instance_valid(c.get("lamp")) or not (c.model as Node3D).is_inside_tree():
		return
	var hand: Node3D = c.hand
	var lamp: Node3D = c.lamp
	lamp.visible = (c.node as Node3D).visible
	var model: Node3D = c.model
	var k := model.global_basis.get_scale().x * DRAGON_LAMP_SIZE
	var rig: DragonRig = c.get("rig")
	var fist := rig.grip_world() if rig != null else Transform3D(Basis(), hand.global_position)
	var grip := fist.origin
	# The lamp's weight hanging from the bail (verlet): the hand drags the
	# bail about, the weight swings after it under its own gravity.
	var arm := CharacterRig.LAMP_BAIL.length() * k
	var yaw := Basis(Vector3.UP, float(c.yaw))
	if not c.has("bob") or (c.bob as Vector3).distance_to(grip) > arm * 3.0 or delta <= 0.0:
		c.bob = grip + Vector3.DOWN * arm
		c.bob_last = c.bob
	var bob: Vector3 = c.bob
	var last: Vector3 = c.bob_last
	var step := minf(delta, 1.0 / 30.0)
	var next := bob + (bob - last) * pow(DRAGON_LAMP_DAMP, step) + Vector3.DOWN * 9.8 * step * step
	var hang := next - grip
	if hang.length() < 0.001:
		hang = Vector3.DOWN
	# (no further out than DRAGON_LAMP_TILT from straight down)
	var down := hang.normalized()
	var tilt := down.angle_to(Vector3.DOWN)
	if tilt > DRAGON_LAMP_TILT:
		var axis := Vector3.DOWN.cross(down).normalized()
		down = Vector3.DOWN.rotated(axis, DRAGON_LAMP_TILT) if axis.length() > 0.5 else Vector3.DOWN
	next = grip + down * arm
	c.bob_last = bob
	c.bob = next
	# Its up the way from the weight to the bail; its bail (its x) through the fist, along the
	# knuckles.
	var up := -down
	var along := fist.basis.x - up * fist.basis.x.dot(up)
	if along.length() < 0.05:
		along = yaw.x - up * yaw.x.dot(up)
	along = along.normalized()
	var b := Basis(along, up, along.cross(up).normalized())
	c.swing = Vector2(b.y.x, b.y.z)
	lamp.global_transform = Transform3D(b.scaled(Vector3.ONE * k), grip - (b.scaled(Vector3.ONE * k)) * CharacterRig.LAMP_BAIL)


static func _aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var b := m.get_aabb()
		var sk := m.get_node_or_null(m.skeleton) as Skeleton3D if m.skeleton != NodePath("") else null
		if sk != null and m.skin != null and m.skin.get_bind_count() > 1:
			# (a skinned mesh is drawn where its bones put it: its own space
			# mapped by how the bones' bind places (in it) sit in the model)
			b = _skinned_box(n, m, sk, b)
		else:
			b = m.transform * b
			var p := m.get_parent()
			while p != null and p != n and p is Node3D:
				b = (p as Node3D).transform * b
				p = p.get_parent()
		box = b if first else box.merge(b)
		first = false
	return box


static func _skinned_box(n: Node3D, m: MeshInstance3D, sk: Skeleton3D, b: AABB) -> AABB:
	# Where its vertices are drawn at rest, each by the bone weighing on it
	# most (every few: enough for the box).
	var to_model := n.global_transform.affine_inverse() * sk.global_transform
	var binds := []
	for i in m.skin.get_bind_count():
		var bone := m.skin.get_bind_bone(i)
		if bone < 0:
			bone = sk.find_bone(m.skin.get_bind_name(i))
		binds.append(to_model * sk.get_bone_global_rest(maxi(bone, 0)) * m.skin.get_bind_pose(i))
	var lo := Vector3.INF
	var hi := -Vector3.INF
	for s in m.mesh.get_surface_count():
		var arr := m.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones = arr[Mesh.ARRAY_BONES]
		var weights = arr[Mesh.ARRAY_WEIGHTS]
		if bones == null or weights == null or verts.is_empty():
			continue
		var per: int = bones.size() / verts.size()
		for v in range(0, verts.size(), 3):
			var best := 0
			for k in per:
				if weights[v * per + k] > weights[v * per + best]:
					best = k
			var bi: int = int(bones[v * per + best])
			if bi < 0 or bi >= binds.size():
				continue
			var p: Vector3 = (binds[bi] as Transform3D) * verts[v]
			lo = lo.min(p)
			hi = hi.max(p)
	if lo == Vector3.INF:
		return b
	return AABB(lo, hi - lo)


## The ghosts came without pictures (their paint was Blender's own):
## weathered here - their colours under a mottled grime - and a little
## see-through and lit from within. (The willow was too, until the old
## turtle, with its own picture, took its place.)
func _weather(model: Node3D, kind: String) -> void:
	if not kind in ["ghost", "big_ghost", "water_ghost", "altar", "runes"]:
		return
	var noise := FastNoiseLite.new()
	noise.frequency = 0.08
	noise.fractal_octaves = 3
	var tex := NoiseTexture2D.new()
	tex.seamless = true
	tex.width = 128
	tex.height = 128
	tex.noise = noise
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(0.45, 0.45, 0.45), Color(1, 1, 1)])
	tex.color_ramp = ramp
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i) as BaseMaterial3D
			var mat := StandardMaterial3D.new()
			mat.albedo_color = src.albedo_color if src != null else Color(0.5, 0.5, 0.5)
			if src != null and src.albedo_texture != null:
				mat.albedo_texture = src.albedo_texture
			else:
				mat.albedo_texture = tex
				mat.uv1_triplanar = true
				mat.uv1_scale = Vector3.ONE * 0.6
			mat.roughness = 0.85
			if kind in ["ghost", "big_ghost"]:
				mat.emission_enabled = true
				mat.emission = mat.albedo_color * 0.6 + Color(0.05, 0.12, 0.08)
				mat.emission_energy_multiplier = 0.5
				mat.rim_enabled = true
				mat.rim = 0.6
			m.set_surface_override_material(i, mat)


func _sync_creatures(delta: float) -> void:
	for n in _creatures.keys():
		var c: Dictionary = _creatures[n]
		var holder: Node3D = c.node
		if not is_instance_valid(n):
			holder.queue_free()
			if c.has("lamp"):
				(c.lamp as Node).queue_free()
			_creatures.erase(n)
			continue
		if n is Critter and (n as Critter).species != c.kind:
			# (user report: a frog caught gave a spider - a critter comes back (caught, or gone
			# into the edge's trees) as another kind, and its model was still the old one's)
			holder.queue_free()
			_creatures.erase(n)
			if _tracks != null:
				_tracks.forget(n.get_instance_id())
			if _creature_kind(n) != "":
				_add_creature(n)
			continue
		var node := n as Node2D
		var on := _shown(node)
		if n is Critter and not (n as Critter).active:
			on = false
		if not on and _warm_step >= 0 and _warm_step < WARM_POSES * WARM_HOLD:
			# User report (a hitch at five when it comes): asleep it's never drawn, so its skin's
			# shaders were built the moment it first came down - shown to the warm-up's camera
			# behind the loading cover instead, a little in front of the traveller. User report (the
			# desert stalled as it came up): so is every animal not yet in sight - the camel, the
			# hyena, the iguana... - each built the moment it first walked into view.
			holder.visible = true
			holder.position = pivot.global_position + (Vector3(0.0, 0.0, -2.5) if c.kind == "dragon" else Vector3(0.0, 0.0, -1.6))
			continue
		holder.visible = on
		# User report (laggy at night, on a phone): hidden - the dragon asleep till five, a critter
		# gone to come back - its clip and its springs (the dragon's tails, wings and skirt) wait too.
		var run_mode := Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
		if holder.process_mode != run_mode:
			holder.process_mode = run_mode
		if c.has("lamp"):
			# (user report: a lamp left standing by the traveller - the lantern isn't the dragon's
			# child, and its skeleton (which hid it with it) waits while it's hidden: hidden here too)
			(c.lamp as Node3D).visible = on
			# (asleep its lantern's out, as the 2D one's)
			var awake := int(n.get("mode")) != BigGhost.Mode.ASLEEP
			(c.lamp as Node).get_node("Flame").visible = awake
			lamp_glow(c.lamp, c.get("lamp_color", DRAGON_LAMP_GREEN)).set_shader_parameter("glow", DRAGON_LAMP_GLOW if awake else 0.0)
		if not on:
			continue
		c.time += delta
		if c.has("mist"):
			_drift_ghost(c, node, delta)
			continue
		var at := node.global_position
		var vel := (at - (c.last as Vector2)) / maxf(delta, 0.001)
		# (put somewhere else, not walked there - as the picture snaps to it past 3 m)
		var jumped := (at - (c.last as Vector2)).length() > 3.0 * PX
		if jumped:
			vel = Vector2.ZERO
		if n is CharacterBody2D:
			vel = (n as CharacterBody2D).velocity
		c.last = at
		var y := ground_y(at)
		var kind: String = c.kind
		var lift := 0.0
		match kind:
			"ghost":
				lift = 0.15 * sin(c.time * 2.2)
				holder.rotation.z = 0.08 * sin(c.time * 1.3)
			"wasp":
				lift = 0.06 * sin(c.time * 6.0)
			"water_ghost":
				# Sunk in the water as the 2D one is (its picture lowered).
				var v: Node2D = n.get("_visual")
				if v != null:
					lift = -v.position.y / PX
			"dragon":
				lift = _dragon_flight(c, n, at, vel, delta)
		# User request (3D: smooth, no "it was 2D"): the 2D world moves in
		# physics steps, the picture in frames - eased toward where it is,
		# so a step never shows as a hitch; its pace eased too, so a clip
		# doesn't flick between walking and standing.
		var target := to3(at, y + lift)
		if not c.has("shown") or (c.shown as Vector3).distance_to(target) > 3.0:
			c.shown = target
		var was_shown: Vector3 = c.shown
		var follow := 16.0
		if kind == "dragon" and c.has("gait"):
			# (user request: its walk natural - about its business the 2D one walks round its turns
			# (BigGhost._amble); after you it turns in a frame: the dragon's body follows it a touch
			# looser (DRAGON_FOLLOW by what it's doing), rounding the corner; never more than ~DRAGON_LAG behind)
			follow = float(DRAGON_FOLLOW.get(int(n.get("mode")), 16.0))
			var gap := Vector2(target.x - was_shown.x, target.z - was_shown.z).length()
			if gap > DRAGON_LAG:
				follow *= gap / DRAGON_LAG
		c.shown = (c.shown as Vector3).lerp(target, 1.0 - exp(-delta * follow))
		c.shown_vel = ((c.shown as Vector3) - was_shown) / maxf(delta, 0.001)
		if kind == "dragon" and player != null:
			# (never into the traveller: held off at DRAGON_ROOM)
			var me := Vector2(c.shown.x, c.shown.z)
			var them := Vector2(pivot.global_position.x, pivot.global_position.z)
			if me.distance_to(them) < DRAGON_ROOM:
				var away := (me - them).normalized() if me.distance_to(them) > 0.01 else Vector2.UP
				var held := them + away * DRAGON_ROOM
				c.shown = Vector3(held.x, (c.shown as Vector3).y, held.y)
		holder.position = c.shown
		if n is Critter:
			# (fading into the edge's trees - Critter.fade: user request, the whole of it fading
			# away, not shrinking)
			_fade_creature(c, (n as Critter).fade)
		# User report (laggy at night, on a phone): an animal off the screen isn't animated - its
		# clip held till it's back in view (the dragon always is: its gait keeps its own time).
		if kind != "dragon":
			var seen := _in_view(holder.global_position)
			var a0: AnimationPlayer = c.anim
			if a0 != null and a0.active != seen:
				a0.active = seen
			if not seen:
				continue
		if _tracks != null and SnowTracks.ANIMALS.has(kind) and float(c.get("air", 0.0)) < 0.3:
			# (user request: the animals and the big ghost leave prints in the snow too)
			if not c.has("skel"):
				var sks: Array = (c.model as Node).find_children("*", "Skeleton3D", true, false) if c.model != null else []
				c["skel"] = sks[0] if not sks.is_empty() else null
			_tracks.feel_animal(n.get_instance_id(), kind, c.skel, float(c.get("yaw", 0.0)), _ground_at, _open_snow)
		c.pace = lerpf(float(c.get("pace", 0.0)), vel.length() / PX, 1.0 - exp(-delta * 7.0))
		var speed: float = c.pace
		if kind == "ghost":
			# (it leans into where it drifts, and its sheet sways)
			var lean := clampf(speed * 0.12, 0.0, 0.3)
			holder.rotation.x = lerpf(holder.rotation.x, lean, minf(1.0, delta * 4.0))
			holder.scale = Vector3(1.0 - 0.04 * sin(c.time * 3.1), 1.0 + 0.05 * sin(c.time * 3.1), 1.0 - 0.04 * sin(c.time * 3.1))
		if speed > 0.08 or (vel.length() / PX > 0.2):
			var want := atan2(vel.x, vel.y)
			c.yaw = lerp_angle(float(c.yaw), want, minf(1.0, delta * 6.0))
		elif kind == "willow":
			# (turned the way the 2D one faces: the altar, or the traveller)
			var sector: int = Willow.SECTOR_TO_DIR.find(int(n.get("_dir")))
			if sector >= 0:
				var face := Vector2.RIGHT.rotated(sector * PI / 4.0)
				c.yaw = lerp_angle(float(c.yaw), atan2(face.x, face.y), minf(1.0, delta * 3.0))
		elif kind in ["water_ghost", "dragon"] and player != null:
			# (stood still: facing the traveller)
			var to := player.global_position - at
			if to.length() > 1.0:
				c.yaw = lerp_angle(float(c.yaw), atan2(to.x, to.y), minf(1.0, delta * 4.0))
		holder.rotation.y = c.yaw
		var anim: AnimationPlayer = c.anim
		if anim == null:
			continue
		var clip := "Idle"
		var rate := 1.0
		var size: float = c.size
		match kind:
			"dragon":
				var mode: int = n.get("mode")
				_dragon_rig(c, n, mode)
				var near := _dragon_notices(n, at)
				match mode:
					BigGhost.Mode.GRAB:
						clip = "Grab"
					BigGhost.Mode.EAT:
						clip = "Eat" if speed < 0.3 else "Chase"
					BigGhost.Mode.CHASE, BigGhost.Mode.SEARCH:
						clip = "Chase" if speed > 0.3 else "Walk"
						rate = clampf(speed / 2.2, 0.7, 1.4)
					_:
						var moving := speed > (0.05 if c.clip == "Walk" else 0.12)
						clip = "Walk" if moving else ("Idle_Lamp" if near else "Idle")
						if moving:
							rate = clampf(speed / 0.9, 0.5, 1.6)
				var rig: DragonRig = c.get("rig")
				var flying := rig != null and rig.airborne > 0.35 and mode != BigGhost.Mode.GRAB and mode != BigGhost.Mode.EAT
				if flying:
					# (over the water: off its feet - no walking in the air)
					clip = "Idle"
					rate = 1.0
				var gait: DragonGait = c.get("gait")
				if gait != null and jumped:
					gait.reset("Idle_Lamp" if near else "Idle")
				if gait != null:
					# (its gait picks the move, its pace and which way it faces - DragonGait)
					var how := "walk"
					match mode:
						BigGhost.Mode.GRAB:
							# (user request, the second lot: the swipe, then holding them down; not
							# freed in time, its scream over them, wings spread)
							how = "act:Scream" if bool(n.get("claiming")) else "act:Grab>Hold"
						BigGhost.Mode.EAT:
							# (picking the fish up off the ground, then crouched eating it)
							how = "act:Pick>Eat" if speed < 0.3 else "run"
						BigGhost.Mode.CHASE:
							how = "run"
						BigGhost.Mode.SEARCH, BigGhost.Mode.SUSPICIOUS:
							how = "prowl"
					if float(n.get("stun_timer")) > 0.0:
						# (dazzled by the light: dizzy where it stands)
						how = "act:Dizzy"
					if flying:
						how = "fly"
					# (come down at nightfall: its hard landing, then its roar - BigGhost.arriving)
					var landing := float(n.get("descending")) > 0.0 or float(n.get("arriving")) > 0.0
					if landing and not flying:
						var roared := str(n.get("roar_clip"))
						how = ("act:Land>" + roared) if c.get("landed_from", -1) == int(n.get("descents")) or float(n.get("descending")) > 0.0 \
							else "act:" + roared
						if float(n.get("descending")) > 0.0:
							c.landed_from = int(n.get("descents"))
					var face := NAN
					if player != null and (player.global_position - at).length() > 1.0 and (near or mode != BigGhost.Mode.WANDER):
						var to_p := player.global_position - at
						face = atan2(to_p.x, to_p.y)
					# (the way its body goes, as it's shown - following the 2D one round its corners)
					var sv: Vector3 = c.get("shown_vel", Vector3.ZERO)
					var walk_speed := Vector2(sv.x, sv.z).length()
					var heading := atan2(sv.x, sv.z) if walk_speed > 0.05 else gait.yaw
					# (stood turning round, it says where to - its body steps round with it)
					if bool(n.get("pivoting")):
						var pt: Vector2 = n.get("pivot_to")
						heading = atan2(pt.x, pt.y)
						face = heading
					gait.step(delta, walk_speed, heading, how, face, "Idle_Lamp" if near else "Idle")
					# (come to a stand, it'll set off the way its body faces then)
					if gait.state == "idle" and c.get("stood_as", "") != "idle" and n.has_method("face"):
						n.face(Vector2(sin(gait.yaw), cos(gait.yaw)))
					c.stood_as = gait.state
					c.yaw = gait.yaw
					holder.rotation.y = c.yaw
					clip = gait.clip
					c.clip = clip
					rate = anim.speed_scale
				if rig != null:
					c.air = rig.airborne
					# (user request: lured, it crouches to eat the fish)
					rig.crouch = 1.0 if clip == "Eat" else 0.0
					rig.hurry = clampf((speed - 0.3) / 2.2, 0.0, 1.0)
					# (the arm up on the move when someone's near - stood, the
					# clip holds it up; holding someone, the hands are busy)
					var on_foot := clip in ["Walk", "Chase"] or (gait != null and gait.state in ["start", "walk", "turn", "run", "stop", "halt"])
					rig.raise = 1.0 if near and on_foot else 0.0
					var model_yaw := Basis(Vector3.UP, float(c.yaw))
					var v3 := Vector3(vel.x, 0.0, vel.y) / PX
					rig.motion = model_yaw.inverse() * v3
					rig.pace = clampf(speed / 1.2, 0.0, 1.0) if on_foot else 0.0
					if anim.current_animation != "" and anim.has_animation(anim.current_animation):
						rig.stride = anim.current_animation_position / maxf(anim.get_animation(anim.current_animation).length, 0.01)
					# (user request: its head alive - it looks at the traveller near it, or that it's after)
					var after := mode in [BigGhost.Mode.CHASE, BigGhost.Mode.GRAB, BigGhost.Mode.SUSPICIOUS]
					rig.look_at = to3(player.global_position, DRAGON_LOOK_AT) if player != null \
						and (after or player.global_position.distance_to(at) < DRAGON_NOTICE * PX) else Vector3.INF
					# (its roar's and its scream's own head - thrown back, shaken - not turned to look too)
					if clip in BigGhost.ROARS or clip == "Scream":
						rig.look_at = Vector3.INF
			"water_ghost":
				clip = "Claw" if int(n.get("_phase")) == 2 else "Walk"
			"willow":
				# (the old turtle: walking where the 2D one goes; stood before the altar in its rite,
				# praying; otherwise standing, its crook in hand)
				var moving := speed > (0.05 if c.clip == "Walk" else 0.12)
				if moving:
					clip = "Walk"
					rate = clampf(speed / (CharacterArt.walk_pace("turtle", 0.45) * float(c.model.scale.x)), 0.5, 1.6)
				else:
					# (praying only once it's arrived before the altar - held up on its way there, it stands)
					clip = "Pray" if str(n.call("stage")) == "tend" and not bool(n.get("_walking")) else "Idle"
				if not bool(c.get("crook_fit", true)) and c.clip == "Idle" and anim.current_animation == "Idle" \
						and anim.current_animation_position > 0.05:
					_fit_crook(c)
				_plant_crook(c, clip == "Pray")
			_:
				# (hysteresis: it starts walking past 0.12 m/s, stops under 0.05)
				var moving := speed > (0.05 if c.clip in ["Walk", "Run"] else 0.12)
				if moving:
					var run := speed > size * (2.0 if c.clip == "Run" else 2.4) and anim.has_animation("Run")
					clip = "Run" if run else "Walk"
					rate = clampf(speed / (size * (2.6 if run else 0.9)), 0.5, 2.5)
		if not anim.has_animation(clip):
			clip = "Idle" if anim.has_animation("Idle") else anim.get_animation_list()[0]
		if clip != c.clip:
			c.clip = clip
			anim.play(clip, 0.25)
		anim.speed_scale = rate


## The old turtle's crook in its right hand (CREATURE_MODEL): hung on the hand's bone, set the first
## time it stands in Idle (_fit_crook) so that it's upright there, through its palm, its foot on the
## ground - and from then on it goes with the hand (a little back and forth as it walks, up to its
## chest as it prays). Its hook to the front.
func _turtle_crook(c: Dictionary, model: Node3D) -> void:
	if not ResourceLoader.exists(TURTLE_CROOK):
		return
	var sks := model.find_children("*", "Skeleton3D", true, false)
	if sks.is_empty():
		return
	var sk: Skeleton3D = sks[0]
	if sk.find_bone(CROOK_HAND) < 0:
		return
	var att := BoneAttachment3D.new()
	att.name = "CrookHand"
	att.bone_name = CROOK_HAND
	sk.add_child(att)
	var crook: Node3D = (load(TURTLE_CROOK) as PackedScene).instantiate()
	crook.name = "Crook"
	crook.visible = false
	att.add_child(crook)
	c.crook = crook
	c.crook_hand = att
	c.skel = sk
	c.crook_fit = false


func _fit_crook(c: Dictionary) -> void:
	var sk: Skeleton3D = c.get("skel")
	var crook: Node3D = c.get("crook")
	c.crook_fit = true
	if sk == null or crook == null:
		return
	var hand := sk.get_bone_global_pose(sk.find_bone(CROOK_HAND))
	var palm := hand.origin
	var knuckle := sk.find_bone("middle_01_r")
	if knuckle >= 0:
		palm = hand.origin.lerp(sk.get_bone_global_pose(knuckle).origin, CROOK_PALM)
	# (upright in the skeleton's frame, its foot on the ground under the palm, its hook ahead)
	var upright := Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(palm.x, 0.0, palm.z))
	crook.transform = hand.affine_inverse() * upright
	c.crook_hold = crook.transform
	crook.visible = true


## The crook stood in the ground at its side (planted) or back in its hand.
func _plant_crook(c: Dictionary, planted: bool) -> void:
	var crook: Node3D = c.get("crook")
	if crook == null or not bool(c.get("crook_fit", false)) or planted == bool(c.get("crook_planted", false)):
		return
	c.crook_planted = planted
	var k := float((c.model as Node3D).scale.x)
	if planted:
		crook.reparent(c.node, false)
		crook.transform = Transform3D(Basis(Vector3.UP, -PI / 2.0).scaled(Vector3.ONE * k), CROOK_PLANT * k)
	else:
		crook.reparent(c.crook_hand, false)
		crook.transform = c.crook_hold


## Is a point (a creature's feet) on the screen, or near enough its edge that what stands there
## shows (VIEW_PAD of the screen more, all round)?
const VIEW_PAD := 0.25


func _in_view(p: Vector3) -> bool:
	if camera == null:
		return true
	var up := p + Vector3(0.0, 0.6, 0.0)
	if camera.is_position_behind(up):
		return false
	var at := camera.unproject_position(up)
	var vp := get_viewport().get_visible_rect().size
	return Rect2(-vp * VIEW_PAD, vp * (1.0 + 2.0 * VIEW_PAD)).has_point(at)


## A fish dropped or thrown (DroppedFish; user decision: no pictures - its
## own 3D model, lying on its side, flapping a while, arcing when thrown;
## going grey as it spoils).
var _drops := {}


## User request (12/6: "我打算製作一種植物 文物樹 ... 石碑會被文物藤纏住"): our stand-ins until the user's own models
## come - the 文物樹 an old bare tree (RELIC_KIND, as wide at its foot as its solid trunk) with pale papers caught
## in its roots and its hollow, a faint glint at its foot; searched, the papers gone. A stone under 文物藤: the
## record's own stone (Newspapers.model) - a 石碑 stood half sunk, a 泥板 lying - plain mossy stone under a tangle
## of dark vines and leaves; cut, the vines gone and its carved page seen; a tablet picked up, gone.
const RELIC_KIND := "dead_a"
const RELIC_SCALE := 0.84
## (the model at RELIC_SCALE, m: its trunk's foot off its origin; the trunk's middle and girth a man's height up,
## from that foot - measured off its vertices)
const RELIC_FOOT := Vector3(0.4, 0.0, 0.07)
const RELIC_HOLLOW := Vector3(-0.05, 1.0, 0.05)
const RELIC_GIRTH := 0.28
const RELIC_GLINT := Color(1.0, 0.86, 0.6, 0.2)
const STELE_HIGH := 0.9
const TABLET_LONG := 0.4
const VINE_GREEN := Color(0.16, 0.24, 0.1)
var _relics := {}


func _sync_relics() -> void:
	for n in _relics.keys():
		if not is_instance_valid(n):
			(_relics[n].node as Node3D).queue_free()
			_relics.erase(n)
	for n in get_tree().get_nodes_in_group("relic_trees") + get_tree().get_nodes_in_group("vine_stones") \
			+ get_tree().get_nodes_in_group("book_finds"):
		if not _relics.has(n):
			_relics[n] = _relic_tree(n) if n is RelicTree else (_book_find(n) if n is BookFind else _vine_stone(n))
		var r: Dictionary = _relics[n]
		if n is BookFind:
			(r.node as Node3D).visible = not (n as BookFind).taken
		elif n is RelicTree:
			(r.papers as Node3D).visible = not (n as RelicTree).searched
		else:
			var v := n as VineStone
			(r.vines as Node3D).visible = not v.cut
			if v.cut and not r.get("open", false):
				r.open = true
				for mi: MeshInstance3D in r.meshes:
					mi.material_override = null
				_burst((r.node as Node3D).global_position + Vector3(0, 0.4, 0), Color(0.3, 0.45, 0.15), 14, 1.2)
			(r.node as Node3D).visible = not (v.taken and not v.stele)


## User request (12/8, "5A"): the night's book lying by a house's wall - its own model (Books.model), drawn a
## little over its size to be made out by the lamp (BOOK_SCALE), turned any way, a faint glint off its pages as
## the 文物樹's papers have.
const BOOK_SCALE := 1.6


func _book_find(n: BookFind) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "BookFind"
	add_child(holder)
	holder.position = to3(n.global_position, land_y(n.global_position))
	holder.rotation.y = _rng.randf() * TAU
	var model := Books.model(n.book_id)
	model.scale = Vector3.ONE * BOOK_SCALE
	model.position.y = 0.01
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	holder.add_child(model)
	var glow := MeshInstance3D.new()
	var gq := QuadMesh.new()
	gq.size = Vector2.ONE * 0.9
	gq.orientation = PlaneMesh.FACE_Y
	glow.mesh = gq
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.albedo_texture = UiKit.glow()
	gm.albedo_color = RELIC_GLINT
	glow.material_override = gm
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position.y = 0.015
	holder.add_child(glow)
	return {"node": holder}


func _relic_tree(n: RelicTree) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "RelicTree"
	add_child(holder)
	holder.position = to3(n.global_position, land_y(n.global_position))
	holder.rotation.y = _rng.randf() * TAU
	var mi := MeshInstance3D.new()
	# (dressed as every tree is: swaying in the wind, faded near the camera so the traveller behind it is seen,
	# snow on it in the snow)
	mi.mesh = _faded(CampModel.tree_mesh(RELIC_KIND))
	mi.scale = Vector3.ONE * RELIC_SCALE
	# (the model's trunk stands off its own origin: brought over the 2D trunk)
	mi.position = -RELIC_FOOT
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	holder.add_child(mi)
	var papers := Node3D.new()
	papers.name = "Papers"
	holder.add_child(papers)
	var paper_mat := StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.88, 0.82, 0.66)
	paper_mat.roughness = 0.95
	paper_mat.emission_enabled = true
	paper_mat.emission = Color(0.88, 0.82, 0.66)
	paper_mat.emission_energy_multiplier = 0.18
	paper_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var foot := RelicTree.TRUNK / PX
	# (caught among the roots, all round, just past the trunk's foot)
	for k in 5:
		var leaf := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(0.28, 0.005, 0.2) * _rng.randf_range(0.8, 1.15)
		leaf.mesh = q
		leaf.material_override = paper_mat
		var a := TAU * k / 5.0 + _rng.randf_range(-0.3, 0.3)
		leaf.position = Vector3(cos(a), 0, sin(a)) * foot * _rng.randf_range(1.15, 1.5) + Vector3(0, 0.06, 0)
		leaf.rotation = Vector3(_rng.randf_range(-0.35, 0.35), _rng.randf() * TAU, _rng.randf_range(-0.35, 0.35))
		papers.add_child(leaf)
	# (two in the hollow, flat to the trunk a man's height up: its middle there, its girth)
	for k in 2:
		var leaf := MeshInstance3D.new()
		var q := BoxMesh.new()
		q.size = Vector3(0.2, 0.15, 0.005)
		leaf.mesh = q
		leaf.material_override = paper_mat
		var a := 0.4 + k * 0.5
		var out := Vector3(sin(a), 0, cos(a))
		leaf.position = RELIC_HOLLOW + out * (RELIC_GIRTH + 0.01) + Vector3(0, k * 0.17, 0)
		leaf.rotation = Vector3(0.08, a, 0.15 - k * 0.3)
		papers.add_child(leaf)
	var glow := MeshInstance3D.new()
	var gq := QuadMesh.new()
	gq.size = Vector2.ONE * foot * 4.0
	gq.orientation = PlaneMesh.FACE_Y
	glow.mesh = gq
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.albedo_texture = UiKit.glow()
	gm.albedo_color = RELIC_GLINT
	glow.material_override = gm
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position.y = 0.02
	papers.add_child(glow)
	return {"node": holder, "papers": papers}


func _vine_stone(n: VineStone) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "VineStone"
	add_child(holder)
	holder.position = to3(n.global_position, land_y(n.global_position))
	holder.rotation.y = _rng.randf_range(-0.5, 0.5)
	var model := Newspapers.model(n.news_id)
	holder.add_child(model)
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	var box := AABB()
	var first := true
	for m: MeshInstance3D in meshes:
		var b: AABB = (model.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	var k := (STELE_HIGH if n.stele else TABLET_LONG) / maxf(box.size.z, 0.001)
	model.scale = model.scale * k
	var centre := Vector3(-box.get_center().x * model.scale.x, -box.position.y * model.scale.y, -box.get_center().z * model.scale.z)
	var mossy := StandardMaterial3D.new()
	mossy.albedo_color = Color(0.36, 0.38, 0.32)
	mossy.roughness = 1.0
	for m: MeshInstance3D in meshes:
		m.material_override = mossy
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var vines := Node3D.new()
	vines.name = "Vines"
	var vine_mat := StandardMaterial3D.new()
	vine_mat.albedo_color = VINE_GREEN
	vine_mat.roughness = 0.9
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = VINE_GREEN.lightened(0.4)
	leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if n.stele:
		# (stood up, its face to the south, sunk a little, leaning)
		var stand := Node3D.new()
		holder.add_child(stand)
		model.reparent(stand, false)
		model.position = centre
		stand.rotation = Vector3(-PI * 0.5 + 0.12, 0, _rng.randf_range(-0.08, 0.08))
		stand.position = Vector3(0, -0.12, 0)
	else:
		model.position = centre + Vector3(0, -0.01, 0)
		model.rotation.x = 0.06
	holder.add_child(vines)
	var high := STELE_HIGH - 0.12 if n.stele else 0.06
	var wide := box.size.x * k
	for j in 9:
		var strand := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.016
		c.bottom_radius = 0.02
		c.height = (high * 1.25 if n.stele else TABLET_LONG * 1.2)
		c.radial_segments = 5
		strand.mesh = c
		strand.material_override = vine_mat
		if n.stele:
			strand.position = Vector3(_rng.randf_range(-wide * 0.45, wide * 0.45), high * 0.5, 0.06 * (1 if j % 2 == 0 else -1))
			strand.rotation = Vector3(0.0, 0.0, _rng.randf_range(-0.7, 0.7))
		else:
			strand.position = Vector3(_rng.randf_range(-wide * 0.45, wide * 0.45), 0.05, 0.0)
			strand.rotation = Vector3(PI * 0.5, _rng.randf_range(-0.8, 0.8), 0.0)
		vines.add_child(strand)
	for j in 22:
		var leaf := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.12, 0.08)
		leaf.mesh = q
		leaf.material_override = leaf_mat
		var y := _rng.randf_range(0.0, high) if n.stele else 0.07
		leaf.position = Vector3(_rng.randf_range(-wide * 0.55, wide * 0.55), y,
			(0.09 if j % 2 == 0 else -0.09) if n.stele else _rng.randf_range(-TABLET_LONG * 0.5, TABLET_LONG * 0.5))
		leaf.rotation = Vector3(_rng.randf() * TAU, _rng.randf() * TAU, 0.0)
		vines.add_child(leaf)
	return {"node": holder, "vines": vines, "meshes": meshes}


## Things put down (DroppedItem - from the bag, or sniffed out by the dog):
## each its own model (Items.model_path), lying on the ground this long
## (m, its longest way; DROP_ROD for a rod), a faint warm glow under it so
## it's found in the dark - or its picture stood up, if it has no model.
const DROP_SIZE := 0.32
const DROP_ROD := 1.1
var _items := {}


func _sync_dropped_items() -> void:
	for n in _items.keys():
		if not is_instance_valid(n) or not (n as Node).is_in_group("dropped_items"):
			(_items[n] as Node3D).queue_free()
			_items.erase(n)
	for n in get_tree().get_nodes_in_group("dropped_items"):
		if not _items.has(n):
			_items[n] = _dropped_item(n)


func _dropped_item(n: Node2D) -> Node3D:
	var id: String = str(n.get("item_id"))
	var holder := Node3D.new()
	holder.name = "Item_" + id
	add_child(holder)
	holder.position = to3(n.global_position, land_y(n.global_position))
	holder.rotation.y = _rng.randf() * TAU
	var path := Items.model_path(id)
	var scene: PackedScene = load(path) if path != "" and ResourceLoader.exists(path) else null
	if scene != null:
		var model := scene.instantiate() as Node3D
		holder.add_child(model)
		var box := AABB()
		var first := true
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var b: AABB = (model.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
			box = b if first else box.merge(b)
			first = false
		var want := DROP_ROD if id.begins_with("rod_") else DROP_SIZE
		var k := want / maxf(maxf(box.size.x, maxf(box.size.y, box.size.z)), 0.001)
		model.scale = Vector3.ONE * k
		model.position = Vector3(-box.get_center().x, -box.position.y, -box.get_center().z) * k
	else:
		var spr := Sprite3D.new()
		spr.texture = Items.icon(id)
		spr.pixel_size = DROP_SIZE / 64.0
		spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spr.shaded = false
		spr.position.y = DROP_SIZE * 0.5
		holder.add_child(spr)
	var glow := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.8
	q.orientation = PlaneMesh.FACE_Y
	glow.mesh = q
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.albedo_texture = UiKit.glow()
	gm.albedo_color = Color(1.0, 0.8, 0.45, 0.35)
	glow.material_override = gm
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position.y = 0.02
	holder.add_child(glow)
	return holder


func _sync_dropped_fish(delta: float) -> void:
	for n in _drops.keys():
		if not is_instance_valid(n):
			(_drops[n] as Node3D).queue_free()
			_drops.erase(n)
	for n in get_tree().get_nodes_in_group("dropped_fish"):
		var d := n as Node2D
		if d == null:
			continue
		if not _drops.has(d):
			var id: String = str(d.get("fish_id"))
			var fish := FishModel.make(id)
			if fish == null:
				fish = FishModel.make(JUMP_FISH.get_file().get_basename())
			if fish == null:
				continue
			var holder := Node3D.new()
			holder.name = "Dropped_" + id
			add_child(holder)
			var pivot := Node3D.new()
			holder.add_child(pivot)
			pivot.add_child(fish)
			var box := fish.mesh.get_aabb()
			var lengthwise_x := box.size.x >= box.size.z
			var want: float = float(DroppedFish.LENGTH.get(str(d.get("size")), 26.0)) / PX
			var k := want / maxf(maxf(box.size.x, box.size.z), 0.001)
			fish.position = -box.get_center()
			pivot.scale = Vector3.ONE * k
			# (on its side: rolled about its length, its flank on the ground)
			if lengthwise_x:
				pivot.rotation.x = PI * 0.5
			else:
				pivot.rotation.z = PI * 0.5
			pivot.position.y = (box.size.z if lengthwise_x else box.size.x) * k * 0.5
			holder.rotation.y = randf() * TAU
			_drops[d] = holder
		var h: Node3D = _drops[d]
		h.visible = _shown(d)
		var visual := d.get_node_or_null("Visual") as Node2D
		var up := -visual.position.y / PX if visual != null else 0.0
		h.position = to3(d.global_position, ground_y(d.global_position) + 0.02 + up)
		var fresh: float = clampf(d.call("_freshness"), 0.0, 1.0) if d.has_method("_freshness") else 1.0
		var fishmi := h.get_child(0).get_child(0) as MeshInstance3D
		if fishmi != null:
			# (a fresh one flaps; up in the air it tumbles)
			FishModel.swim(fishmi, delta, 0.6 * fresh if up < 0.05 else 1.0)
			if up > 0.05:
				h.rotation.y += delta * 6.0


## Whether a new node is one to show (not under something modelled, a
## layer of the screen's, or a picture drawn into a texture).
func _wanted(n: Node) -> bool:
	if not is_instance_valid(n) or not n.is_inside_tree() or not main.is_ancestor_of(n):
		return false
	var p := n
	while p != main:
		if p is CanvasLayer or p is SubViewport or p == player or MODELLED.has(_script_name(p)):
			return false
		if p.get_parent() == main and p.name in ["Bobber", "Line", "GroundBackground"]:
			return false
		if _creature_kind(p) != "":
			_add_creature(p)
		p = p.get_parent()
	return not _replaced.has(n) and not _modelled(n)


func _stand_up(n: Node2D) -> void:
	if _sprites.has(n):
		return
	var s := Sprite3D.new()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.shaded = true
	s.double_sided = true
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (a glow drawn added on in 2D - the altar's halo, the pillar's, the
	# fire's embers: added on here too, unlit)
	var cm := n.material as CanvasItemMaterial
	if cm != null and cm.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD:
		var m := StandardMaterial3D.new()
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		s.material_override = m
	else:
		# (the 2D pictures keep their shading in a normal map, lit by the
		# 2D lights: lit here by the 3D ones the same way)
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.9
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.material_override = m
	add_child(s)
	_sprites[n] = s
	_sync_sprite(n, s)


## Shown as the 2D world would show it: the main scene's own visibility
## aside (it's hidden).
func _shown(n: CanvasItem) -> bool:
	var p: Node = n
	while p != null and p != main:
		if p is CanvasItem and not (p as CanvasItem).visible:
			return false
		p = p.get_parent()
	return true


func _sync_sprite(n: Node2D, s: Sprite3D) -> void:
	var on := _shown(n)
	s.visible = on
	if not on:
		return
	var tex: Texture2D
	if n is Sprite2D:
		var sp := n as Sprite2D
		tex = sp.texture
		s.hframes = sp.hframes
		s.vframes = sp.vframes
		s.frame = clampi(sp.frame, 0, sp.hframes * sp.vframes - 1)
		s.region_enabled = sp.region_enabled
		s.region_rect = sp.region_rect
		s.centered = sp.centered
		s.offset = Vector2(sp.offset.x, -sp.offset.y)
		s.flip_h = sp.flip_h
		s.flip_v = sp.flip_v
	else:
		var an := n as AnimatedSprite2D
		if an.sprite_frames != null and an.sprite_frames.has_animation(an.animation):
			tex = an.sprite_frames.get_frame_texture(an.animation, an.frame)
		s.hframes = 1
		s.vframes = 1
		s.frame = 0
		s.centered = an.centered
		s.offset = Vector2(an.offset.x, -an.offset.y)
		s.flip_h = an.flip_h
		s.flip_v = an.flip_v
	var nrm: Texture2D = null
	if tex is CanvasTexture:
		nrm = (tex as CanvasTexture).normal_texture
		tex = (tex as CanvasTexture).diffuse_texture
	if s.texture != tex:
		s.texture = tex
		var m := s.material_override as StandardMaterial3D
		if m != null:
			m.albedo_texture = tex
			if m.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
				m.normal_enabled = nrm != null
				m.normal_texture = nrm
	var sc := n.global_scale
	if sc.x < 0.0:
		s.flip_h = not s.flip_h
	s.pixel_size = absf(sc.x) / PX
	var c := Color.WHITE
	var p: Node = n
	while p != null and p != main:
		if p is CanvasItem:
			c *= (p as CanvasItem).modulate
		p = p.get_parent()
	s.modulate = c * n.self_modulate
	# (a shadow lies on the ground as it lies; so does a slab under
	# everything - the altar's - its 55-degree picture stretched back out)
	var flat := n.name == "Shadow" or n.z_index <= -3
	s.billboard = BaseMaterial3D.BILLBOARD_DISABLED if flat else BaseMaterial3D.BILLBOARD_ENABLED
	if s.material_override is StandardMaterial3D:
		var sm := s.material_override as StandardMaterial3D
		sm.albedo_color = s.modulate
		sm.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED if flat else BaseMaterial3D.BILLBOARD_ENABLED
	s.rotation = Vector3(-PI * 0.5, -n.global_rotation, 0.0) if flat else Vector3.ZERO
	s.scale = Vector3(1.0, 1.0 / sin(deg_to_rad(55.0)), 1.0) if flat else Vector3.ONE
	var at := n.global_position
	s.position = to3(at, ground_y(at) + (0.07 if flat else 0.0))


func _add_light(l: PointLight2D) -> void:
	if _lights.has(l) or l.get_parent() == player:
		return
	var o := OmniLight3D.new()
	o.light_cull_mask = ~LAMP_LAYER
	o.omni_attenuation = 1.3
	o.shadow_enabled = false
	add_child(o)
	_lights[l] = o
	_sync_light(l, o)


func _sync_light(l: PointLight2D, o: OmniLight3D) -> void:
	var on := l.enabled and _shown(l)
	o.visible = on
	if not on:
		return
	var half := 128.0
	if l.texture != null:
		half = l.texture.get_width() * 0.5
	o.omni_range = clampf(half * l.texture_scale / PX * 0.9, 1.0, 14.0)
	o.light_color = l.color
	o.light_energy = l.energy * 1.4
	o.position = to3(l.global_position, ground_y(l.global_position) + 1.2)
	# (the dragon's: from its lantern, a little off its body, dimmer. User
	# report: a green ball of light by its tail - its light's 2D twin
	# (LightTwin) was left at the 2D lamp's spot, low by the tail: none of it.)
	if l.get_parent() is PointLight2D and _creatures.get(l.get_parent().get_parent(), {}).has("lamp"):
		o.visible = false
		return
	var c: Dictionary = _creatures.get(l.get_parent(), {})
	if c.has("lamp"):
		var flame: Vector3 = (c.lamp as Node3D).get_node("Flame").global_position
		var body: Vector3 = (c.node as Node3D).global_position
		var off := Vector3(flame.x - body.x, 0.0, flame.z - body.z)
		o.global_position = flame + (off.normalized() * DRAGON_LIGHT_OFF if off.length() > 0.01 else Vector3.ZERO)
		o.light_energy *= DRAGON_LIGHT_POWER


# ---------------------------------------------------------------- the traveller

func _character() -> void:
	pivot = Node3D.new()
	pivot.name = "Traveller"
	add_child(pivot)
	rig = CharacterRig.new()
	rig.auto_idle = false
	pivot.add_child(rig)
	_arm_ik()
	# User report: no shadow under the character. A soft dark patch at its
	# feet always (sunk in the ground's bumps before - drawn over it now).
	# User report (only the rod had a shadow on a phone): the character and what it carries cast
	# the moon's shadow there too - the ground no longer draws itself into it, which costs far more.
	var blob := MeshInstance3D.new()
	blob.name = "FootShadow"
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	q.orientation = PlaneMesh.FACE_Y
	blob.mesh = q
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.render_priority = -1
	bm.albedo_color = Color(0, 0, 0, 0.5)
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	g.gradient = grad
	bm.albedo_texture = g
	blob.material_override = bm
	blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blob.position = Vector3(0, 0.05, 0)
	pivot.add_child(blob)
	_lamp = OmniLight3D.new()
	_lamp.light_cull_mask = ~LAMP_LAYER
	_lamp.light_color = Color(1.0, 0.72, 0.4)
	# (falling off gently: lighting the ground far round without burning
	# out the one holding it)
	_lamp.omni_attenuation = 0.65
	# (glinting off the water: how it shows where the water is)
	_lamp.light_specular = 0.9
	# (not on a phone: its shadow - every thing in its 11 m drawn twice more - cost a quarter of
	# the frame there; the moon's shadow is what shows there, the lamp out)
	_lamp.shadow_enabled = not _low
	add_child(_lamp)
	_beam = SpotLight3D.new()
	_beam.name = "Beam"
	_beam.spot_angle = 26.0
	_beam.spot_attenuation = 0.8
	_beam.light_specular = 0.9
	_beam.shadow_enabled = not _low
	_beam.visible = false
	add_child(_beam)
	_build_flash_aim()
	_place_traveller(0.0)


func _feet() -> Vector2:
	return player.global_position + Player.FEET


func _place_traveller(delta: float) -> void:
	var feet := _feet()
	# (eased up and down: stepping onto the altar stone, off a dock)
	var to_y := ground_y(feet)
	var y_now := pivot.position.y if absf(pivot.position.y - to_y) < 1.0 else to_y
	pivot.position = to3(feet, move_toward(y_now, to_y, get_process_delta_time() * 2.4))
	# Which way it faces: as the 2D one does (the way it runs; the aim
	# when it's fishing or still; the ghost holding it).
	var moving := player.velocity.length() > 8.0
	var face: Vector2 = player.aim_dir
	if _visual.struggling:
		face = player.grab_from - player.global_position
	elif moving and player.state == Player.State.REELING and not player.turned_away():
		# (fighting a fish: facing it, stepping about - turned round only
		# running off, and then the line goes - Player.turned_away)
		face = player.aim_dir
	elif moving and player.state != Player.State.CHARGING:
		face = player.velocity
	if face.length() > 0.01:
		var want := atan2(face.x, face.y)
		var rate := TURN_RATE if _intro_t < 0.0 else INTRO_TURN_RATE
		_yaw = want if delta <= 0.0 else lerp_angle(_yaw, want, minf(1.0, delta * rate))
	pivot.rotation.y = _yaw


## The clip the 2D picture shows, as the 3D model's: [name, speed, or a
## time to hold it at (>= 0: scrubbed, not played)]. User request: each
## thing done its own move (the library's - tools/build_menu_character.py):
## a tree chopped, a blade swung, a live bait scooped up, the pistol
## fired; a rock turned over, a thing picked up, the 誘惑 bait thrown; the
## offering's prayer; what went wrong - the line snapped, the bait taken,
## the water ghost's grab, the ghost's grip, dizzy - and the oil drum
## carried.
func _pick_clip() -> Array:
	var v := _visual
	var speed := player.velocity.length() / PX
	# (in the ghost's grip: terrified, struggling)
	if v.struggling:
		return ["Terrified", 1.4, -1.0]
	if _intro_t >= 0.0 and player.velocity.length() < 8.0 and player.state == Player.State.IDLE:
		# (the opening: the lamp taken off the drum, then turned round)
		var reach := (_intro_t - float(INTRO.reach_at)) / float(INTRO.reach)
		if reach >= 0.0 and reach < 1.0:
			return ["PickUp_Table", 1.0, reach]
	if player.grab_left > 0.0 and speed * PX < GRAB_STILL:
		# (a critter grabbed bare-handed: a quick reach and snatch - stood
		# still; user report: grabbed on the run, the whole body froze in it
		# and slid along - on the run the legs go on and only the body dips
		# for it: BodyLayer.snatch)
		return ["Interact", 1.0, (1.0 - player.grab_left / Player.GRAB_TIME) * 0.5]
	if player.swing_kind == "shoo" and player.swing_left > 0.0:
		# (a beast waved off - user request: no weapon needed)
		return ["Wave_Big", 1.0, minf(1.0 - player.swing_left / maxf(player.swing_total, 0.01), 0.999)]
	if player.move_left > 0.0 and player.move_kind == "dig" and player.velocity.length() < 8.0:
		# (digging: the user's Mixamo Digging, looped over the dig's time)
		return ["Digging", 1.0, -1.0]
	if player.move_left > 0.0 and player.move_kind == "gather" and player.velocity.length() < 8.0:
		# (a glow mushroom picked: crouched, gathered, up - the clip played
		# through over the gathering's time)
		return ["Gathering", 1.0, minf(1.0 - player.move_left / maxf(player.move_time, 0.01), 0.999)]
	if player.move_left > 0.0 and player.move_kind == "crumble" and player.velocity.length() < 8.0:
		# (the glow mushroom: rubbed to crumbs between the hands, then
		# sprinkled - the crumbs fall: _sync_glow)
		return ["Clap", 1.0, -1.0]
	if v.acting >= 0:
		# (user request: each use played out at its clip's own pace, after
		# the thing's drawn from the hip - Player.SWINGS; scrubbed smoothly
		# by the time, not the 2D sheet's frames)
		var act: String = ACT_CLIPS.get(player.swing_kind, "Interact")
		var since: float = player.swing_total - player.swing_left - Player.SWING_DRAW
		var play: float = player.swing_total - Player.SWING_DRAW
		var t := clampf(since / maxf(play, 0.01), 0.0, 1.0)
		match act:
			"TreeChopping":
				# (the loop's two blows, the second landing at the hit)
				return [act, 1.0, fposmod(t * 2.0, 1.0) if t < 0.999 else 0.999]
			"Sword_Regular_A":
				# (the slash in the first part, then held a moment)
				return [act, 1.0, clampf(t / 0.7, 0.0, 0.999)]
		return [act, 1.0, minf(t, 0.999)]
	if v.move != "":
		match v.move:
			"walk":
				return ["Walk", clampf(speed / _walk_pace(), 0.4, WALK_RATE_MAX), -1.0]
			"sad_walk":
				return ["Walk", clampf(speed / _walk_pace() * 0.8, 0.3, 1.5), -1.0]
			"sad_idle":
				return ["Sad", 1.0, -1.0]
			"dizzy":
				# (the ghosts' muddle: reeling about)
				return ["Dizzy", 1.0, -1.0]
			"pray":
				return ["Pray", 1.0, -1.0]
		var t: float = 1.0 - player.move_left / maxf(player.move_time, 0.01) if player.move_left > 0.0 else -1.0
		if v.move == "scared" and rig.anim.has_animation("Terrified"):
			# (user report: the fright looked like sitting down - Scared ends in
			# a squat; stood cowering instead, shaking on the spot: BodyLayer)
			var since := player.move_time - player.move_left
			if player.move_note == "stolen":
				# (the water ghost's grab: knocked staggering first)
				var knock := player.move_time * 0.4
				if since < knock:
					return ["Hit_Knockback", 1.0, since / knock * 0.3]
				since -= knock
			return ["Terrified", 1.0, _cower(since) / rig.anim.get_animation("Terrified").length]
		var name: String = MOVE_CLIPS.get(v.move, "Idle")
		t = clampf(t, 0.0, 1.0) if t >= 0.0 else -1.0
		if name == "Kick" and t >= 0.0:
			# (the kick in the first part - its foot on the stone at
			# Player.ROCK_HEAVE_AT - then stood looking down)
			var kick := Player.ROCK_HEAVE_TIME * KICK_SHARE
			return ["Kick", 1.0, minf(t * Player.ROCK_HEAVE_TIME / kick, 0.999)]
		match player.move_note:
			"stolen":
				# (the water ghost's grab: knocked staggering - not off its feet
				# - a fish gone, then the fright)
				if t >= 0.0 and t < 0.4:
					return ["Hit_Knockback", 1.0, t / 0.4 * 0.3]
				return ["Scared", 1.0, (t - 0.4) / 0.6 if t >= 0.0 else -1.0]
		return [name, 1.0, t]
	match v.clip:
		PlayerVisual.CLIP_RUN, PlayerVisual.CLIP_HOLD_RUN:
			# (user request: stepping back only when walked back during the
			# fight - away from the line)
			if player.state == Player.State.REELING and rig.anim.has_animation("Fish_Back") \
					and player.velocity.dot(player.cast_target - player.global_position) < 0.0 \
					and not player.turned_away():
				return ["Fish_Back", clampf(speed / _walk_pace() * 0.7, 0.4, 1.4), -1.0]
			if speed * PX < PlayerVisual.WALK_MAX:
				return ["Walk", clampf(speed / _walk_pace(), 0.4, WALK_RATE_MAX), -1.0]
			return ["Run", clampf(speed / (RUN_PACE * _walk_pace() / WALK_PACE), 0.6, RUN_RATE_MAX), -1.0]
		PlayerVisual.CLIP_CAST, PlayerVisual.CLIP_CAST_SHORT:
			# Wound back with the charge (frames 0-3), the whip (4-7).
			# (smoothly between the sheet's frames - v.cast_f)
			var f: float = v.cast_f if v.cast_f >= 0.0 else float(v.frame_in_clip)
			var keys := [0.0, 0.1, 0.2, 0.3, 0.4, 0.52, 0.68, 0.9]
			var lo := clampi(floori(f), 0, 7)
			var t: float = lerpf(keys[lo], keys[mini(lo + 1, 7)], f - lo)
			if rig.anim.has_animation("Fish_Throw"):
				var sec: float = lerpf(THROW_KEYS[lo], THROW_KEYS[mini(lo + 1, 7)], clampf(f - lo, 0.0, 1.0))
				return ["Fish_Throw", 1.0, sec / rig.anim.get_animation("Fish_Throw").length]
			return ["Fish_Cast", 1.0, t]
		PlayerVisual.CLIP_HOLD:
			# (the fight, not reeling: held still - user request: no swaying
			# the whole time; waiting for a bite: the angler's stance)
			if player.state != Player.State.REELING and rig.anim.has_animation("Fish_Wait"):
				return ["Fish_Wait", 1.0, -1.0]
			return ["Fish_Hold", 1.0, -1.0]
		PlayerVisual.CLIP_BITE:
			return ["Fish_Bite", 1.2, -1.0]
		PlayerVisual.CLIP_TUG:
			return ["Fish_Tug", 1.3, -1.0]
		PlayerVisual.CLIP_REEL:
			# (reeling in: the reel's own sway, at the crank's pace)
			var crank := clampf(player.crank / FishFight.CRANK_NORMAL, 0.4, 1.3) if player.state == Player.State.REELING else 1.0
			return ["Fish_Reel", crank, -1.0]
		PlayerVisual.CLIP_FIGHT:
			if rig.anim.has_animation("Fish_Pull"):
				return ["Fish_Pull", lerpf(PULL_RATE.x, PULL_RATE.y, clampf(player.tension, 0.0, 1.0)), -1.0]
			return ["Fish_Fight", 1.0, -1.0]
		PlayerVisual.CLIP_CATCH:
			return ["Fish_Catch", 1.0, -1.0]
		PlayerVisual.CLIP_BUSY:
			return ["Fixing_Kneeling", 1.0, -1.0]
	return ["Idle", 1.0, -1.0]


## A critter grabbed slower than this (px/s): the standing reach; faster, the
## legs go on and only the body snatches for it (BodyLayer.snatch).
const GRAB_STILL := 30.0
## The fright (user report: Scared sank into a squat - it looked like sitting
## down): Terrified's cower instead - from COWER_FROM s into it to COWER_AT
## over COWER_IN s, then held there swaying a little, shaking on top.
const COWER_FROM := 0.6
const COWER_AT := 2.0
const COWER_IN := 0.5
## User request: the fish pulling hard draws the body after it (BodyLayer.pull)
## - how hard each of its moves pulls (FishFight.mood()); a tension past
## PULL_TENSION pulls too. How fast it's drawn in, and let go.
const PULL_MOODS := {"run": 1.0, "side_run": 0.9, "surge": 1.0, "dive": 0.9, "rally": 1.0, "jump": 0.7,
	"enraged": 0.6, "swim_out": 0.55}
const PULL_TENSION := 0.75
const PULL_IN := 0.12
const PULL_OUT := 0.45
var _shiver := 0.0
var _pull := 0.0
var _snatch := 0.0


## Terrified's time (s) `since` s into a fright.
static func _cower(since: float) -> float:
	if since < COWER_IN:
		return lerpf(COWER_FROM, COWER_AT, smoothstep(0.0, 1.0, since / COWER_IN))
	return COWER_AT + 0.25 * sin((since - COWER_IN) * 1.3)


## The moves over the clips (BodyLayer): shaking while scared, drawn after
## the fish as it pulls, a snatch for a critter on the run.
func _layer(delta: float) -> void:
	if rig == null or rig.body_layer == null:
		return
	var scared := _visual.move == "scared" and player.move_left > 0.0
	if scared and player.move_note == "stolen" and player.move_time - player.move_left < player.move_time * 0.4:
		scared = false  # (still staggering from the grab)
	# (the arms tiring - a fish asking more endurance than there is - shake too)
	var shake := 1.0 if scared else player.arms_tired() * 0.7
	_shiver = move_toward(_shiver, shake, delta / (0.15 if shake > _shiver else 0.35))
	var want := 0.0
	var fight: FishFight = player.fight
	if player.state == Player.State.REELING and fight != null:
		want = float(PULL_MOODS.get(fight.mood(), 0.0))
		want = maxf(want, smoothstep(PULL_TENSION, 1.0, player.tension) * 0.7)
		if _clip == "Fish_Pull":
			want *= 0.5  # (the clip leans into a run of its own)
	_pull = move_toward(_pull, want, delta / (PULL_IN if want > _pull else PULL_OUT))
	var moving := player.velocity.length() >= GRAB_STILL
	if player.grab_left > 0.0 and moving:
		_snatch = sin(PI * (1.0 - player.grab_left / Player.GRAB_TIME))
	else:
		_snatch = move_toward(_snatch, 0.0, delta / 0.15)
	rig.body_layer.shiver = _shiver
	rig.body_layer.pull = _pull
	rig.body_layer.snatch = _snatch


func _animate() -> void:
	var anim := rig.anim
	if anim == null:
		return
	var pick := _pick_clip()
	var name: String = pick[0]
	if not anim.has_animation(name):
		name = "Idle"
	var a := anim.get_animation(name)
	var scrub: float = pick[2]
	if name != _clip:
		_clip = name
		if scrub < 0.0 and not name in ["Fish_Catch", "Interact", "PickUp_Table", "Hit_Knockback", "Scared"]:
			a.loop_mode = Animation.LOOP_LINEAR
		anim.play(name, 0.18)
	if scrub >= 0.0:
		# (bug: at speed 0 the player's crossfade into the clip never moved
		# on - the body stayed in the pose it came from and the act wasn't
		# seen at all. It runs at speed 1, the fade going on, and is put
		# where the act's time has it every frame.)
		anim.speed_scale = 1.0
		# (a clip shorter than its act runs off its end and stops on its
		# own - put back on, at the act's time)
		if anim.current_animation != name:
			anim.play(name, 0.0)
		anim.seek(scrub * a.length, true)
	else:
		anim.speed_scale = float(pick[1])


## User report: casting, the arm didn't move - the rod swung on its own.
## The fishing clips (KayKit's) keep the rod hand almost still (the
## rod's own bones did the work there), so while fishing the rod is
## pointed as the 2D pictures point it (ROD_ANGLES) and the right arm is
## brought after it (a two-bone IK on it, RodArm): low and forward
## holding, raised for the strike and the fight, up over the shoulder in
## the cast's backswing and down through the whip. The rod is held at the
## hand's grip, wherever the arm has it.
func _arm_ik() -> void:
	var sk := rig.skeleton
	if sk == null:
		return
	_ik_target = Marker3D.new()
	_ik_target.name = "RodHand"
	add_child(_ik_target)
	_ik_pole = Marker3D.new()
	_ik_pole.name = "RodElbow"
	add_child(_ik_pole)
	_ik = TwoBoneIK3D.new()
	_ik.name = "RodArm"
	sk.add_child(_ik)
	_ik.setting_count = 1
	_ik.set_root_bone_name(0, "upperarm_r")
	_ik.set_middle_bone_name(0, "lowerarm_r")
	_ik.set_end_bone_name(0, "hand_r")
	_ik.set_target_node(0, _ik.get_path_to(_ik_target))
	_ik.set_pole_node(0, _ik.get_path_to(_ik_pole))
	_ik.influence = 0.0
	var a := sk.find_bone("upperarm_r")
	var b := sk.find_bone("lowerarm_r")
	var c := sk.find_bone("hand_r")
	_arm_len = sk.get_bone_global_rest(a).origin.distance_to(sk.get_bone_global_rest(b).origin) \
		+ sk.get_bone_global_rest(b).origin.distance_to(sk.get_bone_global_rest(c).origin)
	_hand_bone = c
	_shoulder_bone = a
	_pelvis_bone = sk.find_bone("pelvis")
	# The left arm onto the rod (user request: fishing with both hands -
	# the left on the rod above the grip, cranking the reel as it reels).
	_left_target = Marker3D.new()
	_left_target.name = "ReelHand"
	add_child(_left_target)
	_left_pole = Marker3D.new()
	_left_pole.name = "ReelElbow"
	add_child(_left_pole)
	_left_ik = TwoBoneIK3D.new()
	_left_ik.name = "ReelArm"
	sk.add_child(_left_ik)
	_wrist = StraightWrist.new()
	_wrist.name = "StraightWrist"
	_wrist.influence = 0.0
	sk.add_child(_wrist)
	_left_ik.setting_count = 1
	_left_ik.set_root_bone_name(0, "upperarm_l")
	_left_ik.set_middle_bone_name(0, "lowerarm_l")
	_left_ik.set_end_bone_name(0, "hand_l")
	_left_ik.set_target_node(0, _left_ik.get_path_to(_left_target))
	_left_ik.set_pole_node(0, _left_ik.get_path_to(_left_pole))
	_left_ik.influence = 0.0
	var la := sk.find_bone("upperarm_l")
	var lb := sk.find_bone("lowerarm_l")
	var lc := sk.find_bone("hand_l")
	_left_len = sk.get_bone_global_rest(la).origin.distance_to(sk.get_bone_global_rest(lb).origin) \
		+ sk.get_bone_global_rest(lb).origin.distance_to(sk.get_bone_global_rest(lc).origin)
	# (after the arms': the hands turned to close on the rod)
	_hands = GripHands.new()
	_hands.name = "GripHands"
	sk.add_child(_hands)
	_hands.fingers(rig)
	sk.skeleton_updated.connect(_hold_rod)


func _rod() -> Node3D:
	var att: Node3D = rig.attachments.get("hand_r")
	if att == null or att.get_child_count() == 0:
		return null
	var rod := att.get_child(0) as Node3D
	if not rod.has_meta("rest"):
		rod.set_meta("rest", rod.transform)
		# (placed by hand each frame, after the arm's been posed)
		rod.top_level = true
		_bendable(rod)
	return rod


## User request: the rod bends as the fish pulls and struggles - more or
## less as it pulls (held_rod.gd's weights, the 2D rod's): a little with a
## fish on, more with the line's tension, pulsing through a run, a kick at
## each yank, tugs at a bite - toward the line, the butt stiff, the tip soft
## (the bend's angle along it as (distance / length) ^ BEND_GATHER). It
## eases to it within about 1 / BEND_EASE s; the body sways with it
## (BODY_LEAN rad toward the fish at the most, BODY_SWAY more through a run).
const BEND_FISH := 0.25
const BEND_TENSION := 1.0
const BEND_RUN := 0.4
const BEND_YANK := 0.45
const BEND_BITE := 0.35
const BEND_LURE := 0.1
const BEND_MAX := 1.6
const BEND_EASE := 10.0
const BEND_GATHER := 2.0
const BEND_DOWN := 0.35
const BODY_LEAN := 0.14
const BODY_SWAY := 0.07
const ROD_TIP := 6.0
const ROD_SHADER := """
shader_type spatial;
uniform vec4 albedo : source_color = vec4(1.0);
uniform float metallic = 0.0;
uniform float roughness = 0.8;
uniform float bend = 0.0;
uniform vec2 bend_dir = vec2(1.0, 0.0);
uniform float rod_len = 0.06;
uniform float gather = 2.0;
void vertex() {
	float s = clamp(VERTEX.z / rod_len, 0.0, 1.0);
	VERTEX.xy += bend_dir * rod_len * bend * pow(s, gather + 1.0) / (gather + 1.0);
	VERTEX.z -= rod_len * bend * bend * pow(s, 2.0 * gather + 1.0) / (2.0 * (2.0 * gather + 1.0));
}
void fragment() {
	ALBEDO = albedo.rgb;
	METALLIC = metallic;
	ROUGHNESS = roughness;
}
"""
## (the rod's bend now, rad at the tip, and the body's sway)
var bend := 0.0
var _bend_time := 0.0
var _lean := Vector2.ZERO


## User request (the fight's move area): where a camera stands to look as the angler does -
## from the chest, a little forward of it (only a bit of the hands in the picture's foot),
## looking out along the line and down to the water: the rod, the line, the float and the fish
## under the water. `shake` is how hard it trembles (the fish's pull).
func fight_cam_pose(shake := 0.0) -> Transform3D:
	var base := pivot.global_position
	var fwd := -pivot.global_basis.z
	var far := 6.0
	if _float.visible:
		fwd = _float.global_position - base
		far = Vector2(fwd.x, fwd.z).length()
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length() > 0.01 else Vector3.FORWARD
	var right := fwd.cross(Vector3.UP).normalized()
	var at := base + Vector3(0.0, 1.32, 0.0) + fwd * 0.85 + right * 0.2
	# (aimed at the float, a little above it, so the line runs up from the rod's tip to it and
	# the fish round it fills the picture's middle; a far one is looked at from further down)
	var look := base + fwd * clampf(far, 3.0, 14.0) + Vector3(0.0, WATER_Y + 0.15, 0.0)
	if _float.visible:
		# (a little to the left of it: it's the picture's right side, the arrow has the left)
		look = _float.global_position + Vector3(0.0, 0.1, 0.0) - fwd * 0.3 - right * 0.2 * clampf(far, 3.0, 14.0)
	if shake > 0.0:
		at += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * 0.025 * shake
	return Transform3D(Basis.IDENTITY, at).looking_at(look, Vector3.UP)


## User request (the fight's small picture): the fish on the line, seen through the water -
## its own model, tinted and see-through (shaders/fish_ghost.gdshader), round the float:
## cruising a ring while it's quiet, out the way it pulls with a move on (a dash's way, the
## dive down and in), up out of the water in a leap. On its own render layer, so only the
## small picture's camera sees it.
const FISH_GHOST := preload("res://shaders/fish_ghost.gdshader")
const FISH_LAYER := 2
var _fish3d: MeshInstance3D
var _fish_id := ""
var _fish_at := Vector3.ZERO
var _fish_yaw := 0.0
var _fish_ring := 0.0
var _fish_jump := 0.0
var _fish_off := Vector2.ZERO
var _fish_beat := 0.0


## Frames still to show the fish and the line in front of the small camera, unseen by the
## fight, so their shaders are built before they're wanted (FightPanel's prewarm).
var _fish_warm := 0


func warm_fight(frames: int) -> void:
	_fish_warm = frames


## The species' under-water fish (made once; the one on the line swapped for the next species).
func _ensure_fish(id: String) -> bool:
	if _fish3d != null and _fish_id == id:
		return true
	if _fish3d != null:
		_fish3d.queue_free()
		_fish3d = null
	_fish_id = id
	# (built here, not by FishModel.make: that rolls the game's dice, and a picture mustn't)
	var species := id if FishModel.has_model(id) else "carp"
	var mesh := FishModel.mesh(species)
	if mesh == null:
		return false
	_fish3d = MeshInstance3D.new()
	_fish3d.name = "Fish_" + species
	_fish3d.mesh = mesh
	_fish3d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = FISH_GHOST
	mat.render_priority = 10
	var skin_path: String = FishModel.SKINS % species
	mat.set_shader_parameter("skin", load(skin_path) if ResourceLoader.exists(skin_path) else null)
	_fish3d.material_override = mat
	_fish3d.layers = FISH_LAYER
	_fish3d.visible = false
	add_child(_fish3d)
	_fish_at = _float.global_position
	return true


func _update_fight_fish(delta: float) -> void:
	var fight: FishFight = player.fight if player.state == Player.State.REELING else null
	if fight == null or not _float.visible:
		_fish_jump = 0.0
		if _fish_warm > 0 and _ensure_fish("carp"):
			# (shown in front of the small camera for a few frames, unseen otherwise)
			_fish_warm -= 1
			var pose := fight_cam_pose()
			_fish3d.global_position = pose.origin - pose.basis.z * 3.0
			_fish3d.global_basis = pose.basis
			_fish3d.visible = true
			_update_fight_line(pose.origin - pose.basis.z * 3.0 + pose.basis.x * 0.5)
			return
		if _fish3d != null:
			_fish3d.visible = false
		if _line_fight != null:
			(_line_fight.mesh as ImmediateMesh).clear_surfaces()
		return
	if not _ensure_fish(player.fish_id):
		return
	# (only a leap shows the fish: out of the water; the other moves show in the rod and the line)
	if fight.jump_left <= 0.0:
		_fish3d.visible = false
		_fish_jump = 0.0
		_update_fight_line()
		return
	var mat := _fish3d.material_override as ShaderMaterial
	# (its length: a small one's a forearm, a big one a metre and more)
	var size := clampf(0.9 + sqrt(maxf(fight.max_hp, 0.0) / 1000.0) * 0.6, 1.0, 2.2)
	# Where it is round the float, and how it's heading.
	var way := Vector2.ZERO
	var off := Vector2.ZERO
	var pace := 0.6
	var down := clampf(fight.depth, 0.0, 7.0) * 0.1
	var lift := 0.0
	var see := lerpf(0.95, 0.45, clampf(fight.depth / 5.0, 0.0, 1.0))
	_fish_ring += delta * 0.7
	var ring := Vector2(cos(_fish_ring), sin(_fish_ring))
	off = ring * 0.4
	way = Vector2(-ring.y, ring.x)
	if fight.jump_left > 0.0:
		_fish_jump += delta
		var ph := clampf(_fish_jump / FishFight.JUMP_TIME, 0.0, 1.0)
		lift = sin(ph * PI) * 0.9 + 0.1
		down = 0.0
		way = fight.line_way()
		off = way * 0.2
		see = 1.0
		pace = 1.4
	else:
		_fish_jump = 0.0
		if fight.pull_dir != Vector2.ZERO:
			var pull := fight.pull_dir
			way = pull
			off = pull * 1.1 * fight.ramp
			pace = 1.2
			if fight.dive_active:
				down += 0.4 * fight.dive
				pace = 1.0
		elif fight.mood() in ["tired", "spent"]:
			pace = 0.25
			off = ring * 0.25
	_fish_off = _fish_off.lerp(off, minf(delta * 5.0, 1.0))
	var base := _float.global_position
	var want := Vector3(base.x + _fish_off.x, WATER_Y - 0.08 - down + lift, base.z + _fish_off.y)
	_fish_at = _fish_at.lerp(want, minf(delta * 8.0, 1.0))
	_fish3d.global_position = _fish_at
	var yaw_to := atan2(-way.y, way.x)
	_fish_yaw = lerp_angle(_fish_yaw, yaw_to, minf(delta * 6.0, 1.0))
	var pitch := 0.0
	if fight.jump_left > 0.0:
		pitch = cos(clampf(_fish_jump / FishFight.JUMP_TIME, 0.0, 1.0) * PI) * 0.7
	elif fight.dive_active:
		pitch = -0.6 * fight.dive
	_fish3d.global_basis = Basis.from_euler(Vector3(0.0, _fish_yaw, pitch)).scaled(Vector3.ONE * size)
	mat.set_shader_parameter("see", see)
	_fish_beat = fmod(_fish_beat + delta * lerpf(4.0, 13.0, clampf(pace, 0.0, 1.5) / 1.5), TAU * 64.0)
	mat.set_shader_parameter("beat", _fish_beat)
	mat.set_shader_parameter("sway", lerpf(0.035, 0.085, minf(pace, 1.0)))
	_fish3d.visible = true
	_update_fight_line()


## The line again, thicker, for the small picture only (the hair-line's too thin to see in it):
## from the rod's tip to the float, seen from where the small camera stands.
const FIGHT_LINE_WIDTH := 0.004
var _line_fight: MeshInstance3D


func _update_fight_line(float_at := Vector3.INF) -> void:
	if _line_fight == null:
		_line_fight = MeshInstance3D.new()
		_line_fight.mesh = ImmediateMesh.new()
		var lm := StandardMaterial3D.new()
		lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lm.albedo_color = Color(0.9, 0.93, 0.96)
		lm.cull_mode = BaseMaterial3D.CULL_DISABLED
		_line_fight.material_override = lm
		_line_fight.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_line_fight.layers = FISH_LAYER
		add_child(_line_fight)
	var im := _line_fight.mesh as ImmediateMesh
	im.clear_surfaces()
	var from := _rod_tip()
	var to := (_float.global_position if float_at == Vector3.INF else float_at) + Vector3(0, 0.06, 0)
	var eye := fight_cam_pose().origin
	var points: Array[Vector3] = []
	for i in 13:
		var t := i / 12.0
		var p := from.lerp(to, t)
		p.y -= 0.08 * 4.0 * t * (1.0 - t) * minf(from.distance_to(to) / 6.0, 1.5)
		if i < 12:
			p.y = maxf(p.y, WATER_Y + LINE_CLEAR)
		points.append(p)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var a := points[i]
		var b := points[i + 1]
		var along := (b - a).normalized()
		var wa := (along.cross(a - eye)).normalized() * a.distance_to(eye) * FIGHT_LINE_WIDTH * 0.5
		var wb := (along.cross(b - eye)).normalized() * b.distance_to(eye) * FIGHT_LINE_WIDTH * 0.5
		for v in [a - wa, a + wa, b + wb, a - wa, b + wb, b - wb]:
			im.surface_add_vertex(v)
	im.surface_end()


## The rod stabbed (a flick answered): a kick of bend that fades.
var _kick := 0.0


## The rod's meshes on the bending shader, its colours kept.
func _bendable(rod: Node3D) -> void:
	var shader := Shader.new()
	shader.code = ROD_SHADER
	var meshes := []
	for m in rod.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var top := maxf(mi.get_aabb().end.z, 0.001)
		for k in mi.mesh.get_surface_count():
			var was := mi.get_active_material(k) as BaseMaterial3D
			var mat := ShaderMaterial.new()
			mat.shader = shader
			if was != null:
				mat.set_shader_parameter("albedo", was.albedo_color)
				mat.set_shader_parameter("metallic", was.metallic)
				mat.set_shader_parameter("roughness", was.roughness)
			mat.set_shader_parameter("rod_len", top)
			mat.set_shader_parameter("gather", BEND_GATHER)
			mi.set_surface_override_material(k, mat)
		mi.extra_cull_margin = 2.0
		meshes.append(mi)
	rod.set_meta("bend_meshes", meshes)


## The body in a fight: leant back this much of BODY_LEAN as a pull's answered, forward this much
## more as one drags unanswered.
const BODY_BACK := 1.3
const BODY_DRAG := 1.6


## How hard the rod's bent this frame (the fish's pull, as the 2D rod).
func _bend_rod(delta: float) -> void:
	_bend_time += delta
	var want := 0.0
	var run := player.fish_run_active_time > 0.0
	match player.state:
		Player.State.BITE:
			want = pow(maxf(0.0, sin(_bend_time * 13.0)), 6.0) * BEND_BITE
		Player.State.REELING:
			want = BEND_FISH + BEND_TENSION * clampf(player.tension, 0.0, 1.0) + BEND_YANK * _visual.yank
			if run:
				want += BEND_RUN * (0.6 + 0.4 * sin(_bend_time * 7.0))
			# (the fish shaking its head on the line)
			want += sin(_bend_time * 23.0) * 0.03 * (1.0 + clampf(player.tension, 0.0, 1.0))
			# User feedback (the full bow wasn't convincing): while a move pulls the rod bows
			# to nearly its limit and the fish tugs at it, unanswered - held, it eases.
			var fight: FishFight = player.fight
			if fight != null and fight.pull_dir != Vector2.ZERO:
				var bow := 0.5 if fight.mood() == "rally" else 0.85
				want = maxf(want, BEND_MAX * bow * fight.ramp)
				if not fight.answering:
					want += (sin(_bend_time * 17.0) * 0.5 + sin(_bend_time * 31.0) * 0.3) * 0.12 * fight.ramp
				else:
					want *= 0.8
		Player.State.WAITING:
			if player.fishing_mode == Player.FishingMode.LURE and player._is_action_pressed():
				want = BEND_LURE
	_kick = maxf(_kick - delta * 3.0, 0.0)
	want += _kick * 0.6
	want = clampf(want, 0.0, BEND_MAX) * _rod_on * (1.0 - _stow)
	bend = lerpf(bend, want, 1.0 - exp(-BEND_EASE * delta))
	# The body with it: leant toward the line as it pulls, swaying through a
	# run and at a yank.
	var lean := Vector2.ZERO
	if bend > 0.02 and _float.visible:
		var to := pivot.global_basis.inverse() * (_float.global_position - pivot.global_position)
		var flat := Vector2(to.x, to.z).normalized()
		var share := bend / BEND_MAX
		lean = flat * BODY_LEAN * share
		# (user request: the fight in the body too - dragged forward as the fish pulls, thrown
		# back against it as the pull's answered or the fish is hauled in)
		var fight2: FishFight = player.fight if player.state == Player.State.REELING else null
		if fight2 != null and (fight2.answering or fight2.haul_left > 0.0):
			lean = -flat * BODY_LEAN * BODY_BACK * maxf(share, 0.6)
		elif fight2 != null and fight2.pull_dir != Vector2.ZERO:
			lean *= BODY_DRAG
		var sway := BODY_SWAY * (share * 0.5 + (1.0 if run else 0.0) * 0.6 + _visual.yank)
		lean += Vector2(-flat.y, flat.x) * sin(_bend_time * 5.3) * sway + flat * sin(_bend_time * 8.1) * sway * 0.5
	_lean = _lean.lerp(lean, 1.0 - exp(-8.0 * delta))
	rig.rotation.x = _lean.y
	rig.rotation.z = -_lean.x


## The bend onto the rod as it's placed (toward the line, a little down),
## its tip where the line leaves.
func _apply_bend(rod: Node3D) -> void:
	var meshes: Array = rod.get_meta("bend_meshes", [])
	if meshes.is_empty():
		return
	var axis := rod.global_basis.y.normalized()
	var tip := rod.global_transform * Vector3(0, ROD_TIP, 0)
	var pull := (_float.global_position - tip) if _float.visible else Vector3.DOWN
	pull = pull.normalized() + Vector3.DOWN * BEND_DOWN
	# User request: the slide in the move area turns the rod - it follows the finger.
	if FightPanel.pad_active and FightPanel.pad_vec.length() > 0.05:
		var w := FightPanel.pad_world()
		pull += Vector3(w.x, 0.0, w.y) * 1.6
	pull -= axis * pull.dot(axis)
	if pull.length() < 0.001:
		pull = -rod.global_basis.z
	for m in meshes:
		var mi := m as MeshInstance3D
		if not is_instance_valid(mi):
			continue
		var d := mi.global_basis.inverse() * pull
		var dir := Vector2(d.x, d.y).normalized()
		for k in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(k) as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter("bend", bend)
				mat.set_shader_parameter("bend_dir", dir)


## Where a point along the rod's mesh is drawn, bent (mesh-local z).
func _bent(mi: MeshInstance3D, z: float) -> Vector3:
	var mat := mi.get_surface_override_material(0) as ShaderMaterial
	var top: float = mat.get_shader_parameter("rod_len") if mat != null else 0.06
	var dir: Vector2 = mat.get_shader_parameter("bend_dir") if mat != null else Vector2.ZERO
	var g := BEND_GATHER
	var s := clampf(z / top, 0.0, 1.0)
	var over := maxf(z - top, 0.0)
	var off := top * bend * pow(s, g + 1.0) / (g + 1.0) + over * sin(bend)
	var back := top * bend * bend * pow(s, 2.0 * g + 1.0) / (2.0 * (2.0 * g + 1.0))
	return Vector3(dir.x * off, dir.y * off, z - back - over * (1.0 - cos(bend)))


## The hold on the rod (see _aim_rod): a wrist no further from its shoulder than this of the arm.
const REACH_MAX := 0.93
var _left_len := 0.4
var _grip_at := Vector3.ZERO
var _pelvis_bone := -1
var _hands: GripHands
var _grips := {}


## The way the rod points this frame: out ahead, a little to the rod hand's side, up by _rod_up.
func _rod_dir(b: Basis) -> Vector3:
	var side := deg_to_rad(lerpf(ROD_SIDE, ROD_SIDE_CENTRED, smoothstep(0.0, 1.0, _centred)))
	# (the model faces +z; its right hand's side is -x)
	return (b.z * cos(side) * cos(_rod_up) - b.x * sin(side) * cos(_rod_up) + Vector3.UP * sin(_rod_up)).normalized()


## A hand's own grip ("r" / "l"), in its bone's frame: where a thing held sits in the fist (`at`),
## the fist's axis (`axis`, toward the thumb), and the way from the wrist across to the thing
## (`across`, square to the axis). The left's is measured on each character (CharacterArt.fit:
## grip, grip_axis); the right's is that, mirrored through the body's middle.
func _hand_grip(which: String) -> Dictionary:
	if _grips.has(which):
		return _grips[which]
	var sk := rig.skeleton
	var fit := CharacterArt.fit(rig.character)
	var hl := sk.find_bone("hand_l")
	var hand := sk.find_bone("hand_" + which)
	var g: Array = fit.get("grip", [0.0, float(fit.get("hand_l", 0.07)) * 0.6, 0.0])
	var ax: Array = fit.get("grip_axis", [0.0, 0.0, -1.0])
	var rest_l := sk.get_bone_global_rest(hl)
	var at := rest_l * Vector3(g[0], g[1], g[2])
	var axis := rest_l.basis.orthonormalized() * Vector3(ax[0], ax[1], ax[2]).normalized()
	if which == "r":
		at.x = -at.x
		axis.x = -axis.x
	var rest := sk.get_bone_global_rest(hand)
	var local_at := rest.affine_inverse() * at
	var local_axis := (rest.basis.orthonormalized().inverse() * axis).normalized()
	# (toward the thumb: the thumb lies along the rod, toward its tip)
	var thumb := sk.find_bone("thumb_01_" + which)
	if thumb >= 0:
		var t := rest.affine_inverse() * sk.get_bone_global_rest(thumb).origin
		if t.dot(local_axis) < 0.0:
			local_axis = -local_axis
	var across := local_at - local_axis * local_at.dot(local_axis)
	if across.length() < 0.005:
		# (the grip on the wrist's own line: any way square to the fist will do - the palm's)
		across = local_axis.cross(Vector3.RIGHT)
		if across.length() < 0.1:
			across = local_axis.cross(Vector3.UP)
	_grips[which] = {"at": local_at, "axis": local_axis, "across": across.normalized()}
	return _grips[which]


## A hand closed on the rod at `at` (the rod along `dir`): the wrist's place and the hand's turn
## (world) - its fist's axis along the rod, the palm to the rod from `shoulder`'s side.
func _hand_hold(which: String, at: Vector3, dir: Vector3, shoulder: Vector3) -> Transform3D:
	var g := _hand_grip(which)
	var axis: Vector3 = g.axis
	var across: Vector3 = g.across
	var from := at - shoulder
	var u := from - dir * from.dot(dir)
	if u.length() < 0.01:
		u = Vector3.DOWN - dir * Vector3.DOWN.dot(dir)
	u = u.normalized()
	var local := Basis(axis, across, axis.cross(across))
	var world := Basis(dir, u, dir.cross(u))
	var turn := (world * local.inverse()).orthonormalized()
	return Transform3D(turn, at - turn * (g.at as Vector3) * _rig_scale())


## How this one holds the rod (CharacterArt.fit's `hold`, fitted by tools/fit_holds.gd; or
## `hold_try`, the fitting's own): `grip` - the right hand's place against the chest (across
## in half shoulder-widths, + its left; up and ahead in arm lengths, from between the
## shoulders); `left`, `left_reel` - the left hand's, by the reel's place under the rod, waiting
## and reeling (the same way); `out` - how wide the elbows are held (0 down by the ribs .. 1
## out to the sides, round a belly).
const HOLD_DEFAULT := {"grip": [-0.5, -0.55, 0.6], "left": [0.2, -0.6, 0.6], "left_reel": [0.2, -0.6, 0.6], "out": 0.0}
var hold_try := {}
## How far each arm's asked to reach, of what it can (over 1: its hold's cut short).
var strain_r := 0.0
var strain_l := 0.0


func _hold_fit() -> Dictionary:
	if not hold_try.is_empty():
		return hold_try
	var fit: Variant = CharacterArt.fit(rig.character).get("hold")
	return fit if fit is Dictionary and fit.has("grip") and fit.has("left") and fit.has("left_reel") else HOLD_DEFAULT


## How the rod's to be held this frame (ROD_ANGLES eased toward), and
## where the arm's to reach for it.
func _aim_rod(delta: float) -> void:
	if _ik == null:
		return
	var plain := _visual.move == "" and _visual.acting < 0 and not _visual.struggling
	var angles = ROD_ANGLES.get(_visual.clip) if plain else null
	var fishing := angles != null and not (_visual.clip == PlayerVisual.CLIP_HOLD_RUN and player.state == Player.State.IDLE)
	_rod_on = move_toward(_rod_on, 1.0 if fishing else 0.0, delta / ROD_EASE_IN)
	if fishing:
		var f: float = _visual.cast_f if _visual.cast_f >= 0.0 else float(_visual.frame_in_clip)
		var lo := clampi(floori(f), 0, 7)
		var want := deg_to_rad(lerpf(float(angles[lo]), float(angles[mini(lo + 1, 7)]), clampf(f - lo, 0.0, 1.0)))
		_rod_up = want if _rod_on < 0.05 else lerpf(_rod_up, want, minf(1.0, delta * ROD_FOLLOW))
	_ik.influence = _rod_on * ARM_FOLLOW
	_gear_state(delta)
	_bend_rod(delta)
	var sk := rig.skeleton
	var b := pivot.global_basis.orthonormalized()
	var shoulder := sk.global_transform * sk.get_bone_global_pose(_shoulder_bone).origin
	# (rod angle -> the arm's: holding low (18) the hand's at the waist,
	# forward; straight up (90) at the brow; back over the shoulder past it)
	var phi := deg_to_rad(-38.0) + (_rod_up - deg_to_rad(18.0)) * 0.95
	# (fishing: the hands low, in front of the waist, whatever the rod's
	# angle - it's the wrist that tips it up, not the arm)
	var settled_now := fishing and _visual.clip in CENTRED_CLIPS
	if settled_now or _centred > 0.0:
		_arm_follow = move_toward(_arm_follow, 1.5 if _visual.clip == PlayerVisual.CLIP_TUG else 0.4, delta / 0.15)
		var low := deg_to_rad(-58.0) + (_rod_up - deg_to_rad(35.0)) * _arm_follow
		phi = lerpf(phi, low, smoothstep(0.0, 1.0, _centred))
	var reach := b.z * cos(phi) + Vector3.UP * sin(phi)
	# User request: holding, waiting, reeling and fighting, the rod hand
	# comes in toward the middle of the body (the reeling hand meets it
	# there, not reaching across); out to its side only for the cast.
	var settled := fishing and _visual.clip in CENTRED_CLIPS
	_centred = move_toward(_centred, 1.0 if settled else 0.0, delta / 0.4)
	var shoulder_l := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("upperarm_l")).origin
	var middle := (shoulder + shoulder_l) * 0.5
	var from := (shoulder - b.x * 0.05).lerp(middle + (shoulder - middle) * CENTRE_KEEP, smoothstep(0.0, 1.0, _centred))
	# (reaching less far out while fishing: the elbow bent, the hands in
	# close in front of the waist)
	_ik_target.global_position = from + reach * _arm_len * lerpf(0.8, 0.58 + (_arm_follow - 0.4) * 0.2, smoothstep(0.0, 1.0, _centred))
	# User report (the fishing's hold didn't read as one: the rod went through the wrist, the fist
	# lay across it, the rod hand sat out past its shoulder and the reeling hand couldn't get to
	# the rod at all): the hold's worked out from the body each frame -
	#   - where the rod's grip goes (`grip`): in toward the middle, out in front of the body's
	#     own front (a belly), no further than the arm reaches;
	#   - each hand turned to close round the rod (the fist's own axis along it, thumb to the
	#     tip, the palm to it from the shoulder's side - _grip_basis), its wrist set back from
	#     the rod by the palm (CharacterArt's measured grip) - so the rod's in the fist;
	#   - the left hand's hold up the rod no further than its arm reaches: nearer the right
	#     hand on a short-armed one, and the whole hold brought across toward it if it must.
	var tuck := smoothstep(0.0, 1.0, _centred)
	var k := _rig_scale()
	var dir := _rod_dir(b)
	var arm_r := _arm_len * k
	var arm_l := _left_len * k
	var two := (1.0 - _stow) * (1.0 - _left_free)
	var reeling := _visual.clip in [PlayerVisual.CLIP_REEL, PlayerVisual.CLIP_FIGHT] or player.state == Player.State.REELING
	# User report: the hand went on cranking with the stick let go - the left
	# hand waits at the reel the whole fight, but turns it only as the stick's
	# turned (Player.is_cranking), as fast as it's turned.
	var turning := reeling and player.turning_reel()
	if player.line_running_out():
		# (user request: a fish too strong runs the line out - the reel spins back, fast)
		_crank -= delta * TAU * CRANK_TURNS * 2.6
	elif turning:
		var pace := clampf(player.crank / FishFight.CRANK_NORMAL, 0.4, 1.5) if player.state == Player.State.REELING else 1.0
		_crank += delta * TAU * CRANK_TURNS * pace
	# User report (the hold worked out as it went put a round one's forearm through its
	# chest): where each one holds the rod is its own, fitted to its body beforehand against
	# its real surface (tools/fit_holds.gd -> fit.json's `hold`), and set against its chest -
	# the shoulders and hips as they are now - so it goes with a lean or a turn:
	#   - the right hand's place: in front of the middle on a slim one, before the right
	#     side on a broad one, the forearm coming forward from an elbow at the ribs;
	#   - the left hand by the reel's place under the rod (it's not drawn), as near it as that
	#     arm gets clear of the body - going round by it as it reels.
	var fitted := _hold_fit()
	var chest_at := (shoulder + shoulder_l) * 0.5
	var chest_x := (shoulder_l - shoulder).normalized()
	var hips := sk.global_transform * sk.get_bone_global_pose(_pelvis_bone).origin
	var chest_y := chest_at - hips
	chest_y = (chest_y - chest_x * chest_y.dot(chest_x)).normalized()
	var chest_z := chest_x.cross(chest_y)
	var half := shoulder.distance_to(shoulder_l) * 0.5
	var g: Array = fitted.grip
	var grip_fit := chest_at + chest_x * float(g[0]) * half + (chest_y * float(g[1]) + chest_z * float(g[2])) * arm_r
	# (the strike: both hands thrown up with the rod, as far as it's tipped past its hold)
	var lift := chest_y * maxf(_rod_up - deg_to_rad(35.0), 0.0) * maxf(_arm_follow - 0.4, 0.0) * arm_r * 0.75
	grip_fit += lift
	var grip := _ik_target.global_position.lerp(grip_fit, tuck)
	# (the wrist to the rod from where the elbow hangs: the forearm forward, not across)
	var wide := float(fitted.get("out", 0.0))
	var elbow_r := shoulder - chest_y * arm_r * 0.5 * (1.0 - wide * 0.6) - chest_x * (0.04 * k + wide * 0.3 * arm_r)
	var hold_r := _hand_hold("r", grip, dir, shoulder.lerp(elbow_r, tuck))
	var far := hold_r.origin.distance_to(shoulder)
	strain_r = far / (arm_r * REACH_MAX)
	if strain_r > 1.0:
		grip = shoulder + (grip - shoulder) / strain_r
		hold_r = _hand_hold("r", grip, dir, shoulder.lerp(elbow_r, tuck))
	# (the left hand's place, by the reel's under the rod - as near it as that arm gets clear
	# of the body: its own fitted place, waiting and reeling; going round there as it reels)
	var across := dir.cross(Vector3.UP).normalized()
	var over := across.cross(dir).normalized()
	var lf: Array = fitted.left_reel if reeling else fitted.left
	var left_at := chest_at + chest_x * float(lf[0]) * half + (chest_y * float(lf[1]) + chest_z * float(lf[2])) * arm_l
	left_at += lift
	if reeling and _arm_follow < 0.6:
		# (round the crank's circle while it turns; let go, it rests where it stopped)
		left_at += (across * cos(_crank) + over * sin(_crank)) * CRANK_R * 0.7 * k
	var elbow_l := shoulder_l - chest_y * arm_l * 0.5 * (1.0 - wide * 0.6) + chest_x * (0.04 * k + wide * 0.3 * arm_l)
	var hold_l := _hand_hold("l", left_at, dir, elbow_l)
	var far_l := hold_l.origin.distance_to(shoulder_l)
	strain_l = far_l / (arm_l * REACH_MAX)
	if strain_l > 1.0:
		hold_l.origin = shoulder_l + (hold_l.origin - shoulder_l) / strain_l
	_ik_target.global_position = hold_r.origin
	_grip_at = grip
	# (the elbows down by the ribs and a little out and back - out wide, on one whose belly's
	# wider than its shoulders: its fit's `out`)
	_ik_pole.global_position = shoulder - b.x * lerpf(0.5, lerpf(0.3, 1.0, wide), tuck) + Vector3.DOWN * lerpf(0.35, lerpf(0.6, 0.2, wide), tuck) - b.z * lerpf(0.15, lerpf(0.35, 0.1, wide), tuck)
	# (the left arm's the clip's own through the cast, where there's no hold to go to)
	_left_ik.influence = two * tuck
	_left_target.global_position = hold_l.origin
	_left_pole.global_position = shoulder_l + b.x * lerpf(0.5, lerpf(0.3, 1.0, wide), tuck) + Vector3.DOWN * lerpf(0.4, lerpf(0.6, 0.2, wide), tuck) - b.z * lerpf(0.1, lerpf(0.35, 0.1, wide), tuck)
	if _hands != null:
		var to_sk := sk.global_basis.orthonormalized().inverse()
		_hands.right = to_sk * hold_r.basis
		_hands.left = to_sk * hold_l.basis
		_hands.right_w = _rod_on * (1.0 - _stow)
		_hands.left_w = _left_ik.influence * _rod_on
	# (the opening: the left hand onto the lamp's bail on the drum, as
	# PickUp_Table reaches out - and off again as it lifts it)
	var take := _intro_take()
	if _wrist != null:
		_wrist.influence = take
	if take > 0.0:
		if _intro_lamp != null:
			_intro_bail = _intro_lamp.global_transform * INTRO_TAKE_AT
		_left_ik.influence = maxf(_left_ik.influence, take)
		# (the fingers - where the bail's held - onto it, not the wrist)
		var wrist := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
		# (the wrist held straight: the fingers on out along the arm's
		# line from the shoulder to the bail)
		var toward := (_intro_bail - shoulder_l).normalized()
		_left_target.global_position = _intro_bail - toward * rig._grip().distance_to(wrist) + _intro_fix * take
		# (coming in over the drum's rim, then down onto the bail - from the
		# side a short one's hand went through the drum)
		if not _intro_grabbed:
			_left_target.global_position += Vector3.UP * INTRO_OVER * _rig_scale() * (1.0 - smoothstep(0.6, 1.0, take))
		# (the elbow out to the side, not down - a short one's reaching over
		# the drum dipped it into the rim)
		_left_pole.global_position = shoulder_l + b.x * 0.5 + Vector3.DOWN * 0.15 - b.z * 0.1
	# (lit: the lamp held up before the chest, the right hand to its glass,
	# striking the light)
	var lighting := _intro_lighting()
	if lighting > 0.0:
		var ahead := pivot.global_basis.z.normalized()
		var left := Vector3(ahead.z, 0.0, -ahead.x)
		var hold := pivot.global_position + ahead * INTRO_HOLD.z + left * INTRO_HOLD.x + Vector3.UP * INTRO_HOLD.y
		var held_l := _held_light()
		if held_l != null:
			var lsc := held_l.global_basis.get_scale().x
			hold += Vector3.UP * (CharacterRig.LAMP_BAIL.y - LAMP_KNOB) * lsc
			# (out past a round belly at the lamp's height - its own front)
			var low := (hold.y - pivot.global_position.y) / k - CharacterRig.LAMP_BAIL.y * lsc / k
			var front := CharacterArt.front_between(rig.character, low, low + 0.3 * lsc / k, 0.0) * k
			hold += ahead * maxf(front + (CharacterRig.LAMP_R + 0.03) * lsc - INTRO_HOLD.z, 0.0)
		var wrist_l := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
		_left_ik.influence = maxf(_left_ik.influence, lighting)
		_left_target.global_position = hold - (rig._grip() - wrist_l)
		_left_pole.global_position = shoulder_l + b.x * 0.4 + Vector3.DOWN * 0.5
		var held := _held_light()
		if held != null:
			var sc := held.global_basis.get_scale().x
			var glass := held.global_position + Vector3.UP * 0.17 * sc
			# (a strike or two before it catches)
			var strike := 0.0
			if _intro_t >= 0.0 and _intro_t < float(INTRO.light_at):
				strike = absf(sin((_intro_t - float(INTRO.light_from)) * 16.0)) * 0.035
			elif _intro_t < 0.0 and not lamp_lit():
				strike = absf(sin(_time * 16.0)) * 0.035
			_ik.influence = maxf(_ik.influence, lighting)
			# (the wrist out from the glass by the hand's own length - the
			# fingertips at it, not in it)
			var off := 0.012 + float(CharacterArt.fit(rig.character).get("hand_r", 0.06)) * _rig_scale()
			_ik_target.global_position = glass - left * (0.058 * sc + off) - ahead * 0.02 + Vector3.UP * strike
			_ik_pole.global_position = shoulder - b.x * 0.45 + Vector3.DOWN * 0.45


const RELIGHT_IN := 0.35
var _relight := 0.0


## How far into lighting the lamp the opening is (0..1, eased in and out) -
## or the lamp's being relit (_relight).
func _intro_lighting() -> float:
	if _intro_t < 0.0:
		return smoothstep(0.0, 1.0, _relight)
	var a: float = INTRO.light_from
	var c: float = INTRO.light_to
	return smoothstep(a - 0.1, a + 0.25, _intro_t) * (1.0 - smoothstep(c - 0.15, c + 0.2, _intro_t))


## How far the left hand's on the lamp in the opening's reach (0..1).
func _intro_take() -> float:
	if _intro_t < 0.0:
		return 0.0
	var s := (_intro_t - float(INTRO.reach_at)) / float(INTRO.reach)
	var grab: float = INTRO.grab
	if s <= 0.0 or s >= 1.0:
		return 0.0
	if not _intro_grabbed:
		# (from the start: the clip's own reach swings the hand forward low,
		# into the side of the drum by it)
		return smoothstep(0.0, grab * 0.75, s)
	return 1.0 - smoothstep(grab + 0.05, grab + 0.35, s)


## Once the arms are posed: the rod in the hand, pointed (ROD_ANGLES)
## while fishing, else as the hand holds it - or slung on the back; the
## lamp and the off hand's thing in hand, or hung at the hips.
func _hold_rod() -> void:
	# (the skeleton can still update as the run's being taken down)
	if not is_inside_tree():
		return
	if _intro_lamp != null:
		var miss := _intro_lamp.global_transform * INTRO_TAKE_AT - rig._grip()
		_intro_gap = miss.length()
		if _intro_take() > 0.95 and not _intro_grabbed:
			_intro_fix = (_intro_fix + miss * 0.25).limit_length(0.12)
	var rod := _rod()
	var sk := rig.skeleton
	var b := pivot.global_basis.orthonormalized()
	if rod != null:
		var hand := sk.global_transform * sk.get_bone_global_pose(_hand_bone)
		var rest: Transform3D = rod.get_meta("rest")
		var held := hand * rest
		if _rod_on > 0.0:
			var dir := _rod_dir(b)
			# (in the fist - the hand's own grip - not through the wrist)
			held.origin = hand * ((_hand_grip("r").at as Vector3))
			# (turned on its length so its guides - the rod's -z - hang under
			# it, toward the water; user report: they stood out to the side)
			var z := (Vector3.UP - dir * Vector3.UP.dot(dir))
			z = z.normalized() if z.length() > 0.01 else b.z
			var aimed := Transform3D(Basis(dir.cross(z), dir, z).scaled(Vector3.ONE * CharacterRig.ROD_SCALE), held.origin)
			held = held.interpolate_with(aimed, _rod_on)
		if _stow > 0.0:
			held = held.interpolate_with(_on_back(sk, b), smoothstep(0.0, 1.0, _stow))
		rod.global_transform = held
		_apply_bend(rod)
	_hang_gear(sk, b)


## The rod slung across the back: the grip down by the left hip, the tip
## up over the right shoulder.
func _on_back(sk: Skeleton3D, b: Basis) -> Transform3D:
	var spine := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("spine_03")).origin
	var dir := (Vector3.UP * 0.9 - b.x * 0.42).normalized()
	var z := (-b.z - dir * dir.dot(-b.z)).normalized()
	var x := dir.cross(z).normalized()
	var at := spine - b.z * BACK_OUT - dir * BACK_DOWN
	return Transform3D(Basis(x, dir, z).scaled(Vector3.ONE * CharacterRig.ROD_SCALE), at)


## The lamp (or flashlight) and the off hand's thing: in the hands
## (_lamp_in, _off_in 1), at the left and right hips (0).
func _hang_gear(sk: Skeleton3D, b: Basis) -> void:
	var pelvis := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("pelvis")).origin
	var lamp := rig._hang if rig._hang != null and is_instance_valid(rig._hang) else null
	if lamp == null:
		var att: Node3D = rig.attachments.get("hand_l")
		if att != null and att.get_child_count() > 0:
			lamp = att.get_child(0) as Node3D
	if lamp != null and lamp == rig._hang:
		# (the oil lamp: the rig hangs it from the fingers; down at the hip
		# here instead, upright)
		rig.gait_push = _gait() * 0.6
		if _lamp_in < 1.0:
			var sc := lamp.global_basis.get_scale().x
			# (hung from the belt by its bail, swinging)
			var hook := pelvis + b.x * HIP_SIDE + b.z * 0.03 + Vector3.DOWN * 0.12 + Vector3.UP * CharacterRig.LAMP_BAIL.y * sc
			_swing_hip_lamp(hook)
			var bs := Basis(Vector3.UP, pivot.global_rotation.y)
			if _hip_swing.length() > 0.001:
				bs = Basis(Vector3(_hip_swing.y, 0.0, -_hip_swing.x).normalized(), _hip_swing.length()) * bs
			bs = bs.scaled(Vector3.ONE * sc)
			bs = rig.off_legs(hook, bs) * bs
			var hip := Transform3D(bs, hook - bs * CharacterRig.LAMP_BAIL)
			lamp.global_transform = hip.interpolate_with(lamp.global_transform, smoothstep(0.0, 1.0, _lamp_in))
	elif lamp != null:
		# (the flashlight: clipped at the hip, pointed ahead)
		if not lamp.has_meta("rest"):
			lamp.set_meta("rest", lamp.transform)
			lamp.top_level = true
		var att: Node3D = rig.attachments.get("hand_l")
		var inhand: Transform3D = att.global_transform * (lamp.get_meta("rest") as Transform3D)
		var sc := inhand.basis.get_scale().x
		var hip := Transform3D(Basis(Vector3.UP, pivot.global_rotation.y - PI * 0.5).scaled(Vector3.ONE * sc),
			pelvis + b.x * HIP_SIDE + b.z * 0.08)
		lamp.global_transform = hip.interpolate_with(inhand, smoothstep(0.0, 1.0, _lamp_in))
	if _offhand != null:
		var hand := sk.global_transform * sk.get_bone_global_pose(_hand_bone)
		if _offhand_id == "oxy_box":
			# Hung by its handle from the hand; else set down by the feet.
			var s := OXY_BOX_SCALE
			# (carried with its long side to the body, the short side ahead)
			var carried_yaw := Basis(Vector3.UP, pivot.global_rotation.y + PI * 0.5).scaled(Vector3.ONE * s)
			var hung := Transform3D(carried_yaw, hand.origin - Vector3.UP * OXY_BOX_GRIP * s)
			var down := Transform3D(Basis(Vector3.UP, pivot.global_rotation.y + 0.5).scaled(Vector3.ONE * s),
				pivot.global_position + b.x * -0.42 + b.z * 0.12)
			_offhand.global_transform = down.interpolate_with(hung, smoothstep(0.0, 1.0, _oxy_in))
			return
		var len: float = _offhand.get_meta("length", 0.4)
		# In the hand: out ahead and up from the fist; at the hip: hung down
		# by the right thigh.
		var up := (b.z * 0.55 + Vector3.UP * 0.8).normalized()
		if _visual.acting >= 0:
			# (swung: along the forearm)
			var fore := hand.origin - sk.global_transform * sk.get_bone_global_pose(sk.find_bone("lowerarm_r")).origin
			up = fore.normalized() if fore.length() > 0.01 else up
		if _offhand_id == "shovel" and player.channel_kind == "dig":
			# (digging: the blade to the ground ahead, the hand near the top)
			up = (b.z * 0.3 + Vector3.DOWN).normalized()
		var in_hand := _along(up, hand.origin + up * len * 0.35, b)
		var at_hip := _along((Vector3.DOWN * 0.95 + b.z * 0.2).normalized(), pelvis - b.x * HIP_SIDE + Vector3.DOWN * 0.1, b)
		_offhand.global_transform = at_hip.interpolate_with(in_hand, smoothstep(0.0, 1.0, _off_in))


## The stride's push on a hanging light: side to side with each step,
## forward and back twice a stride, as hard as the walk is quick.
func _gait() -> Vector2:
	var speed := player.velocity.length() / PX
	if speed < 0.2 or rig == null or rig.anim == null or rig.anim.current_animation not in ["Walk", "Run", "Walk_Carry"]:
		return Vector2.ZERO
	var phase := rig.anim.current_animation_position / maxf(rig.anim.current_animation_length, 0.01) * TAU
	var k := clampf(speed / 1.6, 0.0, 1.3)
	var b := pivot.global_basis.orthonormalized()
	var across := sin(phase) * GAIT_SWING.x * k
	var along := cos(phase * 2.0) * GAIT_SWING.y * k
	var push := b.x * across + b.z * along
	return Vector2(push.x, push.z)


## The lamp at the hip as a pendulum from `hook` (world).
func _swing_hip_lamp(hook: Vector3) -> void:
	var delta := get_process_delta_time()
	if delta <= 0.0:
		return
	var vel := (hook - _hip_last) / delta
	var acc := (vel - _hip_vel) / delta
	if _hip_last == Vector3.ZERO:
		acc = Vector3.ZERO
	_hip_vel = vel
	_hip_last = hook
	var push := Vector2(-acc.x, -acc.z) * 0.012 + _gait()
	_hip_swing_vel += (push.limit_length(0.45) - _hip_swing) * 60.0 * delta - _hip_swing_vel * 5.0 * delta
	_hip_swing = (_hip_swing + _hip_swing_vel * delta).limit_length(0.5)


## How the light carried is swinging now (radians, the world's x and z),
## in the hand or at the hip.
func light_swing() -> Vector2:
	return rig.lamp_swing().lerp(_hip_swing, 1.0 - _lamp_in) if rig != null else Vector2.ZERO


## The off hand's thing placed along `dir`, its middle at `at`.
func _along(dir: Vector3, at: Vector3, b: Basis) -> Transform3D:
	var side := dir.cross(b.x if absf(dir.dot(b.x)) < 0.9 else b.z).normalized()
	var bs := Basis(side, dir, side.cross(dir))
	return Transform3D(bs, at)


## What's where this frame (eased): the rod in the hands or on the back,
## the lamp and the off hand's thing in hand or at the hips. As the 2D
## one has them (PlayerVisual.rod_on_back()): the rod drawn to fish, slung
## otherwise; both hands on it while it's drawn, and for the moves that
## take both (TWO_HANDED) - the things in them hung at the hips then.
func _gear_state(delta: float) -> void:
	var rod_out := not _visual.rod_on_back() and not (_visual.clip == PlayerVisual.CLIP_HOLD_RUN
		and player.state == Player.State.IDLE)
	_stow = move_toward(_stow, 0.0 if rod_out else 1.0, delta / STOW_TIME)
	var both := rod_out or _visual.move in TWO_HANDED or (_visual.acting >= 0 and player.swing_kind in ["chop", "scoop"]) \
		or (player.move_left > 0.0 and player.move_kind in ["crumble", "gather", "dig"])
	# (the left hand off the rod: the struggle in the ghost's grip)
	_left_free = move_toward(_left_free, 1.0 if _visual.struggling else 0.0, delta / STOW_TIME)
	# (user request: out - put out, or out of oil or charge - it's hung at
	# the hip, not carried about doing nothing; lit again, back in hand)
	var lantern := player.get_node_or_null("Lantern") as Lantern
	var dark := lantern != null and _intro_t < 0.0 and not (lantern.lit and lantern.power() > 0.0)
	# (user request, round 3: relighting it, it's taken up and lit by hand -
	# the opening's move; RELIGHT_IN to bring it up, out as it catches)
	var relighting := lantern != null and not lantern.lit and lantern.relight_progress > 0.0 \
		and lantern.tool == Lantern.Tool.LAMP and not both
	_relight = move_toward(_relight, 1.0 if relighting else 0.0, delta / RELIGHT_IN)
	if relighting:
		dark = false
	elif _relight > 0.0 and lantern != null and lantern.lit:
		dark = false
	_lamp_in = move_toward(_lamp_in, 0.0 if both or dark else 1.0, delta / STOW_TIME)
	var swinging := _visual.acting >= 0
	# User request: walking about, only the lamp in hand; the off hand's
	# thing stays at the hip till it's used (drawn for the swing, put back
	# after).
	var digging := player.move_left > 0.0 and player.move_kind == "dig"
	_off_in = move_toward(_off_in, 1.0 if (swinging or digging) else 0.0, delta / Player.SWING_DRAW)
	# (the fish box: carried by its handle when walking about, set down by
	# the feet while fishing)
	# User request: stood still OXY_REST s it's set down on the ground (and through the
	# opening, and while fishing, as if stood still already); the first push of the stick
	# picks it up again.
	if player.state != Player.State.IDLE or _intro_t >= 0.0 or player.held:
		_oxy_still = OXY_REST
	elif player.velocity.length() > 5.0:
		_oxy_still = 0.0
	else:
		_oxy_still += delta
	var carrying := player.state == Player.State.IDLE and not player.held \
		and _oxy_still < OXY_REST
	_oxy_in = move_toward(_oxy_in, 1.0 if carrying else 0.0, delta / 0.45)
	_sync_offhand()


## The off hand's thing (Profile.offhand()) as its model.
func _sync_offhand() -> void:
	var id := Profile.offhand()
	if id == _offhand_id:
		return
	_offhand_id = id
	if _offhand != null:
		_offhand.queue_free()
		_offhand = null
	var path := "res://assets/models/items/%s.glb" % id
	if id == "" or not ResourceLoader.exists(path):
		return
	var model: Node3D = (load(path) as PackedScene).instantiate()
	var holder := Node3D.new()
	holder.name = "Offhand"
	add_child(holder)
	holder.add_child(model)
	if id == "oxy_box":
		# (upright as it was made: placed with OXY_BOX_* below)
		holder.set_meta("length", 0.4)
		_offhand = holder
		return
	var box := _aabb(model)
	# (its longest side along the holder's y, its middle at the origin,
	# sized as OFFHAND_LENGTH has it; the heavier end - the head, the
	# blade, the hoop - up, away from the hand)
	var axis := 0
	for k in 3:
		if box.size[k] > box.size[axis]:
			axis = k
	var length: float = OFFHAND_LENGTH.get(id, 0.4)
	var k := length / maxf(box.size[axis], 0.001)
	var heavy := _heavy_end(model, axis, box)
	var rot := Basis.IDENTITY
	match axis:
		0:
			rot = Basis(Vector3.BACK, PI * 0.5 * (-1.0 if heavy > 0.0 else 1.0))
		1:
			rot = Basis.IDENTITY if heavy > 0.0 else Basis(Vector3.RIGHT, PI)
		2:
			rot = Basis(Vector3.RIGHT, PI * 0.5 * (-1.0 if heavy > 0.0 else 1.0))
	var sc := Vector3.ONE * k * float(OFFHAND_GIRTH.get(id, 1.0))
	sc[axis] = k
	model.transform = Transform3D(rot * Basis.from_scale(sc), rot * (-box.get_center() * sc))
	holder.set_meta("length", length)
	_offhand = holder


## Which end of `model` along `axis` is the heavier (+1 the far end): the
## side its vertices crowd to from the box's middle.
func _heavy_end(model: Node3D, axis: int, box: AABB) -> float:
	var sum := 0.0
	var n := 0
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var to_model := model.global_transform.affine_inverse() * m.global_transform
		for si in m.mesh.get_surface_count():
			var verts: PackedVector3Array = m.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for v in range(0, verts.size(), 4):
				sum += (to_model * verts[v])[axis] - box.get_center()[axis]
				n += 1
	return sum / maxf(n, 1)


func _line_and_float() -> void:
	_float = Node3D.new()
	_float.name = "Float"
	add_child(_float)
	_float_body = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.06
	s.height = 0.12
	_float_body.mesh = s
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.95, 0.25, 0.15)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.35, 0.2)
	# (user request: the float a point of light on the dark water - it was 0.5)
	fm.emission_energy_multiplier = 1.6
	_float_body.material_override = fm
	_float.add_child(_float_body)
	var tip := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.008
	c.bottom_radius = 0.012
	c.height = 0.14
	tip.mesh = c
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(1.0, 0.95, 0.8)
	tm.emission_enabled = true
	tm.emission = Color(1.0, 0.9, 0.6)
	tip.material_override = tm
	tip.position = Vector3(0, 0.1, 0)
	_float.add_child(tip)
	_float.visible = false
	_line = MeshInstance3D.new()
	_line.mesh = ImmediateMesh.new()
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# (user report: cast toward the camera, the line went missing - a
	# one-pixel line, see-through, sorted under the water. Drawn solid, as
	# a strip a pixel or two wide facing the camera.)
	lm.albedo_color = Color(0.82, 0.85, 0.88)
	lm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_line.material_override = lm
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_line)
	_guide = MeshInstance3D.new()
	_guide.mesh = ImmediateMesh.new()
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.vertex_color_use_as_albedo = true
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.no_depth_test = true
	gm.render_priority = 2
	# (seen from above whichever way its triangles wind)
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_guide.material_override = gm
	_guide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_guide)
	_guide_label = Label3D.new()
	_guide_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_guide_label.no_depth_test = true
	_guide_label.font_size = 40
	_guide_label.outline_size = 10
	_guide_label.pixel_size = 0.006
	_guide_label.visible = false
	add_child(_guide_label)
	_eye_label = _guide_label.duplicate() as Label3D
	_eye_label.font_size = 34
	add_child(_eye_label)


## Where the rod's tip would be unbent (read by the tests).
func rod_tip_straight() -> Vector3:
	var att: Node3D = rig.attachments.get("hand_r")
	if att != null and att.get_child_count() > 0:
		return (att.get_child(0) as Node3D).global_transform * Vector3(0, ROD_TIP, 0)
	return _rod_tip()


## The rod's tip (world), or the hand if there's no rod.
func _rod_tip() -> Vector3:
	var att: Node3D = rig.attachments.get("hand_r")
	if att != null and att.get_child_count() > 0:
		var rod := att.get_child(0) as Node3D
		var meshes: Array = rod.get_meta("bend_meshes", [])
		if bend > 0.001 and not meshes.is_empty() and is_instance_valid(meshes[0]):
			# (bent: the tip where the shader draws it)
			var mi := meshes[0] as MeshInstance3D
			var local := mi.global_transform.affine_inverse() * (rod.global_transform * Vector3(0, ROD_TIP, 0))
			var at := _bent(mi, local.z)
			return mi.global_transform * Vector3(local.x + at.x, local.y + at.y, at.z)
		return rod.global_transform * Vector3(0, ROD_TIP, 0)
	return pivot.global_position + Vector3(0, 1.2, 0)


## The line's width on screen (its breadth per metre off the camera: about
## a pixel and a half), and how far over the water it keeps.
const LINE_WIDTH := 0.0024
const LINE_CLEAR := 0.03


func _update_line() -> void:
	var bobber: Node2D = main.get_node("Bobber")
	var on := bobber.visible
	_float.visible = on
	var im := _line.mesh as ImmediateMesh
	im.clear_surfaces()
	if not on:
		return
	var at: Vector2 = bobber.global_position
	var y := WATER_Y + 0.02 if _depth(at, _zones()) > 0.0 else ground_y(at) + 0.05
	var bob := 0.0
	var lure: LureVisual = main.get_node_or_null("Bobber/Lure")
	if lure != null and lure.float_state == LureVisual.FloatState.BITING:
		bob = -0.05 * absf(sin(_time * 18.0))
	_float.position = to3(at, y + bob)
	(_float_body.material_override as StandardMaterial3D).albedo_color = bobber.modulate if bobber.modulate != Color.WHITE else Color(0.95, 0.25, 0.15)
	var from := _rod_tip()
	var to := _float.position + Vector3(0, 0.06, 0)
	# Slack when it's waiting, drawn tight on a fish.
	var sag := 0.45 if player.state == Player.State.WAITING else 0.08
	var points: Array[Vector3] = []
	for i in 17:
		var t := i / 16.0
		var p := from.lerp(to, t)
		p.y -= sag * 4.0 * t * (1.0 - t) * minf(from.distance_to(to) / 6.0, 1.5)
		if i < 16:
			# (never down into the water or the ground on its way out)
			var flat := to2(p)
			var under := WATER_Y if _depth(flat, _zones()) > 0.0 else ground_y(flat)
			p.y = maxf(p.y, under + LINE_CLEAR)
		points.append(p)
	var eye := camera.global_position
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var a := points[i]
		var b := points[i + 1]
		var along := (b - a).normalized()
		var wa := (along.cross(a - eye)).normalized() * a.distance_to(eye) * LINE_WIDTH * 0.5
		var wb := (along.cross(b - eye)).normalized() * b.distance_to(eye) * LINE_WIDTH * 0.5
		for v in [a - wa, a + wa, b + wb, a - wa, b + wb, b - wb]:
			im.surface_add_vertex(v)
	im.surface_end()


## While a cast is wound: dots out to where it'll land, a ring there, how
## far in 公尺 (cast_guide.gd's, in 3D); the 誘惑 throw's ring too.
func _update_guide() -> void:
	var im := _guide.mesh as ImmediateMesh
	im.clear_surfaces()
	_guide_label.visible = false
	_eye_guide(im)
	var target := Vector2.INF
	var color := Color(1.0, 0.92, 0.6, 0.7)
	if player.state == Player.State.CHARGING:
		var ratio: float = player.charge_time / Player.MAX_CHARGE_TIME
		target = player.landing_point(ratio)
		var water: bool = player._find_water_zone(target) != null
		color = Color(0.85, 0.95, 1.0, 0.9) if water else Color(1.0, 0.35, 0.3, 0.9)
		var meters := (target - player.global_position).length() / Player.PX_PER_M
		_guide_label.text = "%.1f 公尺" % meters
		_guide_label.modulate = color
		_guide_label.visible = true
	elif player._lure_charging:
		target = player.lure_target()
		color = Color(1.0, 0.75, 0.4, 0.85)
	if target == Vector2.INF:
		return
	var from := to3(_feet(), ground_y(_feet()) + 0.05)
	var land := to3(target, ground_y(target) + 0.05)
	_guide_label.position = land + Vector3(0, 0.55, 0)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var length := from.distance_to(land)
	var n := int(length / 0.35)
	for i in range(2, n):
		var p := from.lerp(land, float(i) / n)
		p.y = maxf(p.y, WATER_Y + 0.05)
		_disc(im, p, 0.05, Color(color, color.a * 0.85))
	for i in 32:
		var a0 := i * TAU / 32.0
		var a1 := (i + 1) * TAU / 32.0
		var r0 := 0.26
		var r1 := 0.32
		var p0 := land + Vector3(cos(a0), 0, sin(a0)) * r0
		var p1 := land + Vector3(cos(a0), 0, sin(a0)) * r1
		var p2 := land + Vector3(cos(a1), 0, sin(a1)) * r1
		var p3 := land + Vector3(cos(a1), 0, sin(a1)) * r0
		for p in [p0, p1, p2, p0, p2, p3]:
			im.surface_set_color(color)
			im.surface_add_vertex(p)
	im.surface_end()


## The eyes' and the binoculars' way (Player.guide - GuideArrow's, in 3D):
## a soft arrow on the ground from the feet toward the place, chevrons
## drifting out along it, the place's name and how far past its head, and
## a ring opening out on the place itself.
const EYE_ARROW := {"start": 0.55, "length": 1.25, "head": 0.55, "head_length": 0.45, "shaft": 0.17}


func _eye_guide(im: ImmediateMesh) -> void:
	var g: GuideArrow = player.guide
	_eye_label.visible = false
	if g == null or not g.active():
		return
	var fade := clampf(g.time_left / GuideArrow.FADE, 0.0, 1.0)
	var soft := g.color.lerp(Color(0.8, 0.8, 0.8), 1.0 - GuideArrow.SOFT)
	var feet := _feet()
	var y := ground_y(feet) + 0.04
	var from := to3(feet, y)
	var at := to3(g.target, ground_y(g.target) + 0.04)
	var flat := Vector3(at.x - from.x, 0, at.z - from.z)
	var dir := flat.normalized() if flat.length() > 0.01 else Vector3.FORWARD
	var side := Vector3(-dir.z, 0, dir.x)
	var a: Dictionary = EYE_ARROW
	var tip: float = a.start + a.length
	var neck: float = tip - float(a.head_length)
	var pt := func(along: float, across: float) -> Vector3: return from + dir * along + side * across
	var c := Color(soft, 0.55 * fade)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var shaft: float = a.shaft * 0.5
	for p in [pt.call(a.start, shaft), pt.call(neck, shaft), pt.call(neck, -shaft),
			pt.call(a.start, shaft), pt.call(neck, -shaft), pt.call(a.start, -shaft),
			pt.call(neck, float(a.head) * 0.5), pt.call(tip, 0.0), pt.call(neck, -float(a.head) * 0.5)]:
		im.surface_set_color(c)
		im.surface_add_vertex(p)
	# (chevrons drifting out ahead of it)
	for i in 2:
		var k := fmod(_time * 0.7 + i * 0.5, 1.0)
		var along := tip + 0.15 + 0.55 * k
		var ca := Color(soft, 0.5 * sin(k * PI) * fade)
		for seg in [[pt.call(along - 0.15, 0.17), pt.call(along, 0.0)], [pt.call(along, 0.0), pt.call(along - 0.15, -0.17)]]:
			var d: Vector3 = (seg[1] - seg[0]).normalized()
			var w := Vector3(-d.z, 0, d.x) * 0.025
			for p in [seg[0] + w, seg[1] + w, seg[1] - w, seg[0] + w, seg[1] - w, seg[0] - w]:
				im.surface_set_color(ca)
				im.surface_add_vertex(p)
	# (on the place: a faint ring opening out, a still one inside it)
	var k := fmod(_time * 0.6, 1.0)
	for ring in [[0.35 + 0.9 * k, 0.05, 0.5 * (1.0 - k)], [0.3, 0.04, 0.45]]:
		var r: float = ring[0]
		var cr := Color(soft, float(ring[2]) * fade)
		for i in 32:
			var a0 := i * TAU / 32.0
			var a1 := (i + 1) * TAU / 32.0
			var o0 := Vector3(cos(a0), 0, sin(a0))
			var o1 := Vector3(cos(a1), 0, sin(a1))
			for p in [at + o0 * r, at + o0 * (r + ring[1]), at + o1 * (r + ring[1]), at + o0 * r, at + o1 * (r + ring[1]), at + o1 * r]:
				im.surface_set_color(cr)
				im.surface_add_vertex(p)
	im.surface_end()
	var meters := roundi(g.target.distance_to(player.global_position) / GuideArrow.PX_PER_M)
	_eye_label.text = "%s %d 公尺" % [g.label, meters] if meters > 2 else g.label
	_eye_label.modulate = Color(soft.lerp(Color.WHITE, 0.3), 0.85 * fade)
	_eye_label.position = pt.call(tip + 0.9, 0.0) + Vector3(0, 0.25, 0)
	_eye_label.visible = true


## The 'true eye' over the head (TrueEye), while the 2D one's open.
func _sync_true_eye() -> void:
	var eye := player.get_node_or_null("TrueEye")
	var id := eye.get_instance_id() if eye != null else 0
	if id != _eye_of:
		_eye_of = id
		if _eye_view != null:
			_eye_view.queue_free()
			_eye_sprite.queue_free()
			_eye_view = null
			_eye_sprite = null
		if eye != null:
			_eye_view = SubViewport.new()
			_eye_view.size = Vector2i(320, 240)
			_eye_view.transparent_bg = true
			_eye_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			add_child(_eye_view)
			var holder := Node2D.new()
			holder.position = Vector2(160, 120) - TrueEye.LIFT * 2.0
			holder.scale = Vector2.ONE * 2.0
			_eye_view.add_child(holder)
			var copy := TrueEye.new()
			copy.kind = eye.kind
			copy.look_dir = eye.look_dir
			holder.add_child(copy)
			_eye_sprite = Sprite3D.new()
			_eye_sprite.texture = _eye_view.get_texture()
			_eye_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			_eye_sprite.shaded = false
			_eye_sprite.no_depth_test = true
			_eye_sprite.render_priority = 3
			_eye_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
			_eye_sprite.pixel_size = 0.011
			add_child(_eye_sprite)
	if _eye_sprite != null:
		# (well over the head - clear of a button over it)
		_eye_sprite.global_position = pivot.global_position + Vector3(0, 3.1, 0)


func _disc(im: ImmediateMesh, at: Vector3, r: float, color: Color) -> void:
	for i in 8:
		var a0 := i * TAU / 8.0
		var a1 := (i + 1) * TAU / 8.0
		for p in [at, at + Vector3(cos(a0), 0, sin(a0)) * r, at + Vector3(cos(a1), 0, sin(a1)) * r]:
			im.surface_set_color(color)
			im.surface_add_vertex(p)


## A splash's drops thrown up at `at` (3D).
func _splash_drops(drops: CPUParticles3D, at: Vector3, speed: float) -> void:
	drops.one_shot = true
	drops.emitting = true
	drops.amount = 14 if not _low else 8
	drops.lifetime = 0.7
	drops.explosiveness = 0.9
	drops.direction = Vector3.UP
	drops.spread = 35.0
	drops.initial_velocity_min = 1.0
	drops.initial_velocity_max = speed
	drops.gravity = Vector3(0, -6.0, 0)
	drops.scale_amount_min = 0.6
	drops.scale_amount_max = 1.2
	var q := SphereMesh.new()
	q.radius = 0.025
	q.height = 0.05
	q.radial_segments = 4
	q.rings = 2
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.8, 0.9, 1.0, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = m
	drops.mesh = q
	drops.position = at


## The small ring where a cast lands (main.gd's Ripple, in 3D).
func _splash_ring(at: Vector2) -> void:
	if _depth(at, _zones()) <= 0.0:
		return
	_ring_at(to3(at, WATER_Y + 0.01))


## A ring spreading out over the water at `at` (3D).
func _ring_at(at3: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.18
	t.outer_radius = 0.22
	ring.mesh = t
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.85, 0.92, 1.0, 0.6)
	ring.material_override = m
	ring.scale = Vector3(1, 0.05, 1)
	ring.position = at3
	add_child(ring)
	var tw := create_tween().set_parallel()
	tw.tween_property(ring, "scale", Vector3(4.0, 0.05, 4.0), 1.2).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, 1.2)
	tw.chain().tween_callback(ring.queue_free)


func _fireflies() -> void:
	var p := CPUParticles3D.new()
	p.name = "Fireflies"
	p.amount = 40
	p.lifetime = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(9.0, 1.0, 6.0)
	p.direction = Vector3(1, 0.2, 0)
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.4
	var q := SphereMesh.new()
	q.radius = 0.025
	q.height = 0.05
	q.radial_segments = 6
	q.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.85, 1.0, 0.45)
	q.material = m
	p.mesh = q
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	fade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	p.color_ramp = fade
	p.position = Vector3(0, 1.2, 0)
	pivot.add_child(p)
	p.top_level = true


## Snow falling round the traveller: flakes over a box that follows them (the snowy map).
var _snow_fx: CPUParticles3D


func _snowfall() -> void:
	var p := CPUParticles3D.new()
	p.name = "Snowfall"
	p.amount = 420
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(13.0, 0.5, 13.0)
	p.direction = Vector3(0.25, -1.0, 0.1)
	p.spread = 18.0
	p.gravity = Vector3(0.2, -0.9, 0.05)
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.1
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	var q := SphereMesh.new()
	q.radius = 0.008
	q.height = 0.016
	q.radial_segments = 4
	q.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.92, 0.96, 1.0)
	m.disable_fog = true
	q.material = m
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.top_level = true
	add_child(p)
	_snow_fx = p


## User request: the trees and plants in the wind (Foliage) - an ordinary night's, rising to a
## storm's while it storms (and easing back after), in the wind's own time.
var wind := Foliage.WIND
const WIND_EASE := 0.35


func _blow(delta: float) -> void:
	var want := Foliage.STORM_WIND if GameState.weather in [GameState.Weather.STORM, GameState.Weather.SANDSTORM] else Foliage.WIND
	if not is_equal_approx(wind, want):
		wind = move_toward(wind, want, delta * WIND_EASE)
		Foliage.set_wind(wind)


## User request: a chopped tree shakes - its top swings away from the blow and settles (a damped
## swing, SHAKE_TIME long; its own copy of its materials meanwhile), a few leaves shaken down from
## a tree in leaf.
const SHAKE_TOP := 0.8
const SHAKE_TIME := 2.4
const SHAKE_FREQ := 8.5
const SHAKE_DAMP := 2.1
var _shakes := {}


func _shake_tree(from: Vector2, mi: MeshInstance3D, kind: String) -> void:
	if not is_instance_valid(mi) or mi.mesh == null:
		return
	var mats := []
	var leafy := false
	for s in mi.mesh.get_surface_count():
		var src := mi.mesh.surface_get_material(s) as ShaderMaterial
		if src == null:
			continue
		var own := src.duplicate() as ShaderMaterial
		mi.set_surface_override_material(s, own)
		mats.append(own)
		leafy = leafy or bool(src.get_shader_parameter("scissor"))
	var at := mi.global_position
	var hit := to3(from, 0.0)
	var away := Vector2(at.x - hit.x, at.z - hit.z)
	if away.length() < 0.01:
		away = Vector2.RIGHT
	var dir := away.normalized()
	for m in mats:
		(m as ShaderMaterial).set_shader_parameter("shake_dir", dir)
	_shakes[mi] = {"t": 0.0, "mats": mats, "scale": mi.scale.y}
	if leafy:
		_shake_leaves(mi, kind)


func _settle_shakes(delta: float) -> void:
	for mi in _shakes.keys():
		var e: Dictionary = _shakes[mi]
		e.t += delta
		var done := float(e.t) >= SHAKE_TIME or not is_instance_valid(mi)
		var swing := SHAKE_TOP * exp(-float(e.t) * SHAKE_DAMP) * sin(float(e.t) * SHAKE_FREQ) * float(e.scale)
		for m in e.mats:
			(m as ShaderMaterial).set_shader_parameter("shake", 0.0 if done else swing)
		if done:
			if is_instance_valid(mi):
				for s in (mi as MeshInstance3D).get_surface_override_material_count():
					(mi as MeshInstance3D).set_surface_override_material(s, null)
			_shakes.erase(mi)


## A handful of leaves shaken down from a chopped tree's crown: the autumn wood's turned ones, a
## pine's needles dark.
func _shake_leaves(mi: MeshInstance3D, kind: String) -> void:
	var p := CPUParticles3D.new()
	p.name = "ShakenLeaves"
	p.one_shot = true
	p.amount = 16
	p.lifetime = 3.2
	p.explosiveness = 0.85
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 2.2 * mi.scale.y
	p.direction = Vector3(0, -1, 0)
	p.spread = 60.0
	p.gravity = Vector3(0.2, -1.4, 0.1)
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 1.2
	p.angle_max = 360.0
	p.angular_velocity_min = -200.0
	p.angular_velocity_max = 200.0
	var tints := Gradient.new()
	if kind.begins_with("pine"):
		tints.colors = PackedColorArray([Color(0.16, 0.24, 0.12), Color(0.24, 0.3, 0.14)])
	else:
		tints.colors = PackedColorArray([Color(0.85, 0.35, 0.1), Color(0.72, 0.18, 0.08), Color(0.9, 0.62, 0.15)])
	p.color_initial_ramp = tints
	var q := QuadMesh.new()
	q.size = Vector2(0.12, 0.08)
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _leaf_picture()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	p.global_position = mi.global_position + Vector3(0, 6.0 * mi.scale.y, 0)
	p.emitting = true
	get_tree().create_timer(p.lifetime + 0.5).timeout.connect(p.queue_free)


## User request (stage two of the wind): leaves on the ground, blown by the wind and kicked up by
## whoever walks through them (GroundLeaves) - the autumn wood's many, the lakeside forest's few
## and duller; none on the snow. Half on a phone.
const FOREST_LEAVES := 90
const FOREST_LEAF_COLORS := [Color(0.42, 0.3, 0.14), Color(0.5, 0.4, 0.18), Color(0.34, 0.26, 0.12), Color(0.4, 0.42, 0.18)]
var _ground_leaves: GroundLeaves
var _mover_last := {}


func _lay_leaves() -> void:
	# (no leaves on the snow or the sand - the desert's blown sand instead: _sand_drift; nor on the
	# beach)
	if _snow or _desert or _coast:
		return
	var gl := GroundLeaves.new()
	gl.name = "GroundLeaves"
	gl.count = GroundLeaves.COUNT if _autumn else FOREST_LEAVES
	if not _autumn:
		gl.colors = PackedColorArray(FOREST_LEAF_COLORS)
	if low_end():
		gl.count = gl.count / 2
	gl.ground = _ground_at
	gl.water_y = WATER_Y
	gl.movers = _leaf_movers
	add_child(gl)
	gl.setup(to3(player.global_position, LAND_Y), _leaf_picture())
	_ground_leaves = gl


## The desert's blown sand (SandDrift) round the traveller, in the night's wind; the prints in the
## sand filled in faster while it blows.
var _sand: SandDrift


func _drift_sand(delta: float) -> void:
	if _sand == null or delta <= 0.0:
		return
	_sand.follow(to3(player.global_position, 0.0))
	_sand.step(delta, wind, Foliage.WIND_DIR)
	if _tracks != null:
		_tracks.fill = 1.0 + 2.5 * _sand.blowing


## User request (the desert's animals, from the user's second batch): vultures - the bird figures'
## condor, rigged, given its moves and coloured a desert vulture's by tools/make_desert_animals.py -
## circling high over the desert on the night's air, soaring, now and then beating their wings to
## climb. Up there they're above the camera's view; what you see is their shadows wheeling over the
## sand round you - so each circle is set towards the moon from where you are, by its height, and
## drifts after you, slowly. VULTURE_SPAN wingtip to wingtip; VULTURE_HEIGHT above the ground,
## VULTURE_RADIUS its circle, VULTURE_SPEED along it (m, m/s), banked VULTURE_BANK into the turn;
## a few wingbeats (VULTURE_FLAP_FOR s) every VULTURE_FLAP_EVERY s.
const VULTURES := 2
const VULTURE_SPAN := 2.6
const VULTURE_HEIGHT := Vector2(13.0, 19.0)
const VULTURE_RADIUS := Vector2(6.0, 11.0)
const VULTURE_SPEED := 7.0
const VULTURE_BANK := 0.32
## (user request: a few wingbeats now and then while it circles, then on soaring - more often
## than it was, and the beats deeper: tools/make_desert_animals.py)
const VULTURE_FLAP_EVERY := Vector2(4.0, 9.0)
const VULTURE_FLAP_FOR := Vector2(1.6, 3.0)
## User request: not circling for ever over you - "deliberate". Each bird circles a while
## (SKY_CIRCLE_FOR s), then goes off on its way, a few wingbeats to get going, out of sight
## (SKY_GONE m off, its shadow too), and is gone a while (SKY_AWAY_FOR s) before one comes in
## from far off to circle again.
const SKY_CIRCLE_FOR := Vector2(14.0, 28.0)
const SKY_AWAY_FOR := Vector2(25.0, 60.0)
const SKY_GONE := 46.0
## How far from you each circle's middle may wander (m), and how slowly it follows you (/s).
const VULTURE_ROAM := 3.0
const VULTURE_FOLLOW := 0.08
var _vultures: Array = []


## User request: the vulture's way - circling, its shadow wheeling on the ground - suits the birds
## of prey: each map style's [model, wingspan (m), how many, its circle's radius (m), its shadow
## drawn] (tools/make_desert_animals.py: hawk, eagle, from the user's bird figures). The game's
## camera sees only some 12 m across round the traveller: the smaller birds' circles kept small
## and a little ahead (SKY_AHEAD), so the shadow sweeps through the picture each time round, not
## just past its edge. On the dark grounds - the forest's grass, the autumn's leaves - the moon's
## own shadow of a bird is too faint to see (little moonlight there to take away): there it's
## drawn as well (_sky_shadow: the bird pressed flat onto the ground along the moon's light, dark
## and see-through, beating its wings as the bird does).
const SKY_BIRDS := {"desert": ["vulture", VULTURE_SPAN, VULTURES, VULTURE_RADIUS, false],
	"snow": ["eagle", 2.1, 1, Vector2(4.0, 6.0), false], "autumn": ["hawk", 1.3, 2, Vector2(3.5, 5.5), true],
	"": ["hawk", 1.3, 1, Vector2(3.5, 5.5), true],
	# (user request: the seaside's gulls - wheeling over the beach, three of them, low: through the
	# picture now and then, not only their shadows - [5] how high (m))
	"coast": ["gull", 1.15, 3, Vector2(4.0, 7.0), true, Vector2(2.6, 4.0)]}
const SKY_AHEAD := 2.5
const SKY_SHADOW_DARK := 0.55
var _flock: Flock
var _flock_warm := false


## The map's style, as the birds know it: "desert", "snow", "autumn" or "" (the forest).
func map_style() -> String:
	if _desert:
		return "desert"
	if _coast:
		return "coast"
	if _snow:
		return "snow"
	if _autumn:
		return "autumn"
	return ""


func _sky_birds() -> void:
	if not SKY_BIRDS.has(map_style()):
		return
	var kind: Array = SKY_BIRDS[map_style()]
	var path := CREATURE_DIR + str(kind[0]) + ".glb"
	if not ResourceLoader.exists(path):
		return
	var me := to3(player.global_position, 0.0)
	for i in (1 if low_end() else int(kind[2])):
		var holder := Node3D.new()
		holder.name = "Vulture%d" % i
		add_child(holder)
		var model: Node3D = (load(path) as PackedScene).instantiate()
		holder.add_child(model)
		var box := _aabb(model)
		var k := float(kind[1]) / maxf(box.size.x, 0.001)
		model.scale = Vector3.ONE * k
		model.position = -box.get_center() * k
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var anim: AnimationPlayer = null
		var aps := model.find_children("*", "AnimationPlayer", true, false)
		if not aps.is_empty():
			anim = aps[0]
			for a in anim.get_animation_list():
				anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
			anim.play("Soar")
			anim.seek(_rng.randf() * 3.0, true)
		var radius: Vector2 = kind[3]
		var band: Vector2 = kind[5] if kind.size() > 5 else VULTURE_HEIGHT
		var v := {"node": holder, "anim": anim, "angle": _rng.randf() * TAU, "turn": 1.0 if i % 2 == 0 else -1.0,
			"radius": _rng.randf_range(radius.x, radius.y),
			"band": band,
			"height": _rng.randf_range(band.x, band.y),
			"roam": Vector3(_rng.randf_range(-1.0, 1.0), 0.0, _rng.randf_range(-1.0, 1.0)) * VULTURE_ROAM * radius.x / VULTURE_RADIUS.x,
			"ahead": 0.0 if _desert else SKY_AHEAD,
			"flap": 0.0, "next": _rng.randf_range(VULTURE_FLAP_EVERY.x, VULTURE_FLAP_EVERY.y), "phase": _rng.randf() * TAU}
		v.centre = _vulture_centre(v, me)
		if bool(kind[4]):
			v.shadow = _sky_shadow(path, model)
		# (the first circling as you come, the others off and coming in their own time)
		v.state = "circle" if i == 0 else "away"
		v.state_t = _rng.randf_range(8.0, SKY_CIRCLE_FOR.y) if i == 0 else _rng.randf_range(6.0, SKY_AWAY_FOR.x)
		v.pos = Vector3.ZERO
		v.vel = Vector3.ZERO
		_vultures.append(v)
		_circle_vulture(v, 0.0, me)
		if v.state == "away":
			_sky_show(v, false)


## A bird's drawn shadow (SKY_BIRDS): the same model again, sized and set as `like` is, dark and
## see-through, unlit; pressed flat onto the ground each frame (_lay_sky_shadow). [its holder, its
## AnimationPlayer].
func _sky_shadow(path: String, like: Node3D) -> Array:
	var holder := Node3D.new()
	holder.name = "SkyShadow"
	add_child(holder)
	var model: Node3D = (load(path) as PackedScene).instantiate()
	holder.add_child(model)
	model.scale = like.scale
	model.position = like.position
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.0, 0.0, 0.0, SKY_SHADOW_DARK)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = mat
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var anim: AnimationPlayer = null
	var aps := model.find_children("*", "AnimationPlayer", true, false)
	if not aps.is_empty():
		anim = aps[0]
		anim.speed_scale = 0.0
	return [holder, anim]


## The drawn shadow under its bird: the bird's own pose, its wings where they are, pressed along
## the moon's light onto the ground there.
func _lay_sky_shadow(v: Dictionary) -> void:
	var sh: Array = v.shadow
	var bird: Node3D = v.node
	var light := -_moon.global_basis.z if _moon != null else -MOON_DIR.normalized()
	if light.y > -0.2:
		light = Vector3(light.x, -0.2, light.z)
	var at := bird.global_position
	var g := ground_y(to2(at - light * ((at.y - LAND_Y) / -light.y))) + 0.05
	var m := Basis(Vector3(1.0, 0.0, 0.0), Vector3(-light.x / light.y, 0.001, -light.z / light.y), Vector3(0.0, 0.0, 1.0))
	(sh[0] as Node3D).global_transform = Transform3D(m, Vector3(0.0, g, 0.0) - m * Vector3(0.0, g, 0.0)) * bird.global_transform
	var anim: AnimationPlayer = v.anim
	var copy: AnimationPlayer = sh[1]
	if anim != null and copy != null and anim.current_animation != "":
		if copy.current_animation != anim.current_animation:
			copy.play(anim.current_animation)
		copy.seek(anim.current_animation_position, true)


## A bird of prey not circling (SKY_*): off on its way ("leave") till it's out of sight, gone a
## while ("away"), then coming in from far off ("come") to its circle round the traveller.
func _sky_travel(v: Dictionary, delta: float, me: Vector3) -> void:
	var holder: Node3D = v.node
	var anim: AnimationPlayer = v.anim
	if float(v.flap) > 0.0:
		v.flap = float(v.flap) - delta
		if float(v.flap) <= 0.0 and anim != null:
			anim.play("Soar", 0.6)
	match str(v.state):
		"leave":
			var vel: Vector3 = v.vel
			vel = vel.normalized() * move_toward(vel.length(), VULTURE_SPEED * 1.5, delta * 2.0)
			v.vel = vel
			var pos: Vector3 = v.pos + vel * delta
			pos.y += 0.6 * delta
			v.pos = pos
			_sky_fly(holder, pos, vel)
			if Vector2(pos.x - me.x, pos.z - me.z).length() > SKY_GONE:
				v.state = "away"
				v.state_t = _rng.randf_range(SKY_AWAY_FOR.x, SKY_AWAY_FOR.y)
				_sky_show(v, false)
		"away":
			if float(v.state_t) <= 0.0:
				# (another comes: from far off, any way, towards its circle round the traveller)
				var from := Vector2.RIGHT.rotated(_rng.randf() * TAU) * SKY_GONE
				v.height = _rng.randf_range((v.band as Vector2).x, (v.band as Vector2).y)
				v.centre = _vulture_centre(v, me)
				v.pos = Vector3(me.x + from.x, ground_y(to2(me)) + float(v.height) + 2.0, me.z + from.y)
				v.state = "come"
				_sky_show(v, true)
				if anim != null:
					anim.play("Soar", 0.0)
		"come":
			var c: Vector3 = v.centre
			var pos: Vector3 = v.pos
			var flat := Vector2(c.x - pos.x, c.z - pos.z)
			# (into its circle at the side it meets first, the way round it turns)
			var reach := flat.length() - float(v.radius)
			var vel := Vector3(flat.x, 0.0, flat.y).normalized() * VULTURE_SPEED * 1.2
			pos += vel * delta
			var want_y := ground_y(to2(pos)) + float(v.height)
			pos.y = move_toward(pos.y, want_y, delta * 0.5)
			v.pos = pos
			v.vel = vel
			_sky_fly(holder, pos, vel)
			if reach <= 0.5:
				v.state = "circle"
				v.state_t = _rng.randf_range(SKY_CIRCLE_FOR.x, SKY_CIRCLE_FOR.y)
				v.angle = atan2(pos.z - c.z, pos.x - c.x)
				v.next = _rng.randf_range(1.0, 3.0)
	if _warm_step >= 0 and _warm_step < WARM_POSES * WARM_HOLD:
		holder.position = pivot.global_position + Vector3(0.0, 1.4, -2.2)


## A bird flying straight: at `pos`, along `vel`, level (the model faces +Z).
func _sky_fly(holder: Node3D, pos: Vector3, vel: Vector3) -> void:
	holder.position = pos
	if vel.length() > 0.01:
		holder.basis = Basis.looking_at(-vel.normalized(), Vector3.UP)


## A bird of prey (and its drawn shadow) shown or put away.
func _sky_show(v: Dictionary, on: bool) -> void:
	(v.node as Node3D).visible = on
	if v.has("shadow"):
		((v.shadow as Array)[0] as Node3D).visible = on


## Where a vulture's circle centres for its shadow to fall round `me`: towards the moon, by its height.
func _vulture_centre(v: Dictionary, me: Vector3) -> Vector3:
	var dir := MOON_DIR.normalized()
	var reach := float(v.height) / maxf(dir.y, 0.25)
	return Vector3(me.x + dir.x * reach, 0.0, me.z + dir.z * reach - float(v.get("ahead", 0.0))) + (v.roam as Vector3)


func _circle_vultures(delta: float) -> void:
	if _flock != null and pivot != null:
		# (a small bird shown to the warm-up's camera behind the loading cover, then put away)
		if _warm_step >= 0 and _warm_step < WARM_POSES * WARM_HOLD:
			_flock.warm(pivot.global_position + Vector3(0.4, 1.2, -1.8))
			_flock_warm = true
		elif _flock_warm:
			_flock.cool()
			_flock_warm = false
	if _vultures.is_empty() or delta <= 0.0:
		return
	var me := to3(player.global_position, 0.0)
	for v in _vultures:
		v.centre = (v.centre as Vector3).lerp(_vulture_centre(v, me), 1.0 - exp(-delta * VULTURE_FOLLOW))
		var anim: AnimationPlayer = v.anim
		v.state_t = float(v.state_t) - delta
		if v.state != "circle":
			_sky_travel(v, delta, me)
			if v.has("shadow"):
				_lay_sky_shadow(v)
			continue
		if float(v.state_t) <= 0.0:
			# (off on its way: straight on from where its circle had it, beating its wings to go)
			var a := float(v.angle)
			v.state = "leave"
			v.pos = (v.node as Node3D).position
			v.vel = Vector3(-sin(a), 0.0, cos(a)) * float(v.turn) * VULTURE_SPEED
			v.flap = _rng.randf_range(VULTURE_FLAP_FOR.x, VULTURE_FLAP_FOR.y)
			if anim != null:
				anim.play("Flap", 0.4)
			continue
		# (a few wingbeats now and then, climbing a little on them, gliding down slowly after)
		if float(v.flap) > 0.0:
			v.flap = float(v.flap) - delta
			v.height = minf(float(v.height) + 0.7 * delta, (v.band as Vector2).y + 3.0 * (v.band as Vector2).y / VULTURE_HEIGHT.y)
			if float(v.flap) <= 0.0 and anim != null:
				anim.play("Soar", 0.6)
		else:
			v.next = float(v.next) - delta
			v.height = maxf(float(v.height) - 0.15 * delta, (v.band as Vector2).x)
			if float(v.next) <= 0.0:
				v.flap = _rng.randf_range(VULTURE_FLAP_FOR.x, VULTURE_FLAP_FOR.y)
				v.next = _rng.randf_range(VULTURE_FLAP_EVERY.x, VULTURE_FLAP_EVERY.y)
				if anim != null:
					anim.play("Flap", 0.4)
		_circle_vulture(v, delta, me)
		if _warm_step >= 0 and _warm_step < WARM_POSES * WARM_HOLD:
			# (high over the traveller, out of the warm-up's sight: shown it in front, behind the
			# loading cover, so its shaders aren't built the moment it first sails into view)
			(v.node as Node3D).position = pivot.global_position + Vector3(0.0, 1.4, -2.2)
		if v.has("shadow"):
			_lay_sky_shadow(v)


func _circle_vulture(v: Dictionary, delta: float, _me: Vector3) -> void:
	var speed := VULTURE_SPEED * (1.15 if float(v.flap) > 0.0 else 1.0)
	v.angle = float(v.angle) + float(v.turn) * speed / float(v.radius) * delta
	var a := float(v.angle)
	var c: Vector3 = v.centre
	var at := c + Vector3(cos(a), 0.0, sin(a)) * float(v.radius)
	v.phase = float(v.phase) + delta * 0.5
	at.y = ground_y(to2(at)) + float(v.height) + 0.5 * sin(float(v.phase))
	var ahead := Vector3(-sin(a), 0.0, cos(a)) * float(v.turn)
	var holder: Node3D = v.node
	holder.position = at
	# (the model faces +Z: turned to the way it's flying, banked - the inner wing down - into the turn)
	var b := Basis.looking_at(-ahead, Vector3.UP)
	holder.basis = b * Basis(Vector3(0, 0, 1), -float(v.turn) * VULTURE_BANK)


## (the desert's) whether `at` is in the damp sand by the water - a print there crisp and lasting.
## (the beach's footprints) the sand damp here: where the waves have been and it's not dried yet
## (Surf.wetness), or the feet just out of the water.
func _beach_damp(at: Vector3) -> bool:
	if _wade != null and _wade.wet() > 0.3:
		return true
	return Surf.wetness(Vector2(at.x, at.z), -_sea_at(to2(at))) > 0.2


## (the beach's footprints) a wave's water over here now.
func _beach_washed(at: Vector3) -> bool:
	var q := to2(at)
	return Surf.cover(Vector2(at.x, at.z), -_sea_at(q)) > 0.5


## The ground's paint at `p` (2D): r path, g stone, b mud, a grass - the nearest grid point's.
func _paint_at(p: Vector2) -> Color:
	if _ground_grid.is_empty():
		return Color(0, 0, 0, 1)
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var i := clampi(int(roundf((p.x / PX - lo.x) / CELL)), 0, n.x - 1)
	var j := clampi(int(roundf((p.y / PX - lo.y) / CELL)), 0, n.y - 1)
	return (_ground_grid[3] as PackedColorArray)[j * n.x + i]


func _wet_sand(at: Vector3) -> bool:
	var d := _depth(to2(at), _zones())
	return d < 0.0 and -d < OASIS_WET


func _stir_leaves(delta: float) -> void:
	if _ground_leaves == null or delta <= 0.0:
		return
	_ground_leaves.follow(to3(player.global_position, LAND_Y))
	_ground_leaves.step(delta, wind, Foliage.WIND_DIR)


## Who kicks the ground's leaves: the traveller and the animals and ghosts near, each with how
## fast it's going now (m/s - from where it was last frame).
func _leaf_movers() -> Array:
	var out := []
	var dt := maxf(get_process_delta_time(), 0.001)
	var centre := to3(player.global_position, 0.0)
	var near := GroundLeaves.HALF + 2.0
	var seen := {}
	var who: Array = [player]
	for n in _creatures:
		who.append(n)
	for n in who:
		if not is_instance_valid(n) or not n is Node2D:
			continue
		var at := to3((n as Node2D).global_position, 0.0)
		if Vector2(at.x - centre.x, at.z - centre.z).length() > near:
			continue
		var was: Vector3 = _mover_last.get(n, at)
		seen[n] = at
		out.append([at, (at - was) / dt])
	_mover_last = seen
	return out


## User request (stage three of the wind): real grass where the ground is grass (GrassField) -
## the forest's green, the autumn wood's dry straw and sparser, none on the snow; pushed aside by
## the traveller (its last steps too, fading - the grass springs back slowly behind it) and the
## animals and ghosts near. Fewer and nearer on a phone.
const GRASS_COLORS := {
	"": [Color(0.12, 0.2, 0.07), Color(0.42, 0.56, 0.2)],
	"autumn": [Color(0.24, 0.2, 0.09), Color(0.66, 0.56, 0.3)],
	# (the oasis's: green by the water - only where the ground's green is, its ring)
	"desert": [Color(0.22, 0.27, 0.11), Color(0.52, 0.56, 0.26)],
	# (the coast's: the dune's tough grass, paler and greyer)
	"coast": [Color(0.16, 0.2, 0.1), Color(0.52, 0.56, 0.3)],
	# (user request - the sea cliff's: wind-cut, a duller grey-green, dark at its roots - the bright
	# green toned down so it sits in with the rock)
	"cliff": [Color(0.08, 0.11, 0.06), Color(0.4, 0.46, 0.27)],
}
const GRASS_DENSITY := {"": 1.0, "autumn": 0.6, "desert": 0.6, "coast": 0.75, "cliff": 0.85}
## The traveller's reach through the grass (m), its trail's (a step every TRAIL_EVERY s, fading
## over TRAIL_LIFE s), and an animal's or a ghost's.
const GRASS_REACH := 0.55
const TRAIL_STEPS := 6
const TRAIL_EVERY := 0.12
const TRAIL_LIFE := 1.3
const BEAST_REACH := 0.6
const GHOST_REACH := 1.2
var _grass: GrassField
var _trail: Array = []
var _trail_t := 0.0


func _lay_grass() -> void:
	if _snow or _ground_grid.is_empty():
		return
	var style := "autumn" if _autumn else ("desert" if _desert or _dry_farm else ("cliff" if _cliff else ("coast" if _coast else "")))
	var g := GrassField.new()
	g.name = "Grass"
	g.grows = _grass_at
	g.density = GrassField.DENSITY * float(GRASS_DENSITY[style]) * (0.5 if low_end() else 1.0)
	g.range_chunks = GrassField.RANGE_LOW if low_end() else GrassField.RANGE
	var cols: Array = GRASS_COLORS[style]
	var reach := g.range_chunks * GrassField.CHUNK
	g.setup(cols[0], cols[1], Vector2(reach - 2.0, reach + 1.5))
	add_child(g)
	g.fill(to3(player.global_position, 0.0))
	_grass = g


## The grass at (x, z) (m): [its share 0..1 - the ground's grass paint, none on the shore's mud,
## the paths, the walkways or under water - and the ground's height there].
func _grass_at(x: float, z: float) -> Vector2:
	var lo: Vector2 = _ground_grid[0]
	var n: Vector2i = _ground_grid[1]
	var fx := (x - lo.x) / CELL
	var fz := (z - lo.y) / CELL
	var i := floori(fx)
	var j := floori(fz)
	if i < 0 or j < 0 or i >= n.x - 1 or j >= n.y - 1:
		return Vector2.ZERO
	var heights: PackedFloat32Array = _ground_grid[2]
	var colors: PackedColorArray = _ground_grid[3]
	var c: Color = colors[int(roundf(fz)) * n.x + int(roundf(fx))]
	var tx := fx - i
	var tz := fz - j
	var y := lerpf(lerpf(heights[j * n.x + i], heights[j * n.x + i + 1], tx),
		lerpf(heights[(j + 1) * n.x + i], heights[(j + 1) * n.x + i + 1], tx), tz)
	if y < LAND_Y - 0.02 or _on_walk(Vector2(x, z) * PX):
		return Vector2(0.0, y)
	# (the desert's r is its dunes' shading, not a path)
	var share := clampf(c.a * 1.6 - 0.2, 0.0, 1.0) * (1.0 - c.b) * (1.0 if _desert else 1.0 - c.r) * (1.0 - c.g)
	return Vector2(share, y)


func _part_grass(delta: float) -> void:
	if _grass == null:
		return
	var at := to3(player.global_position, LAND_Y)
	_grass.follow(at)
	_trail_t += delta
	for step in _trail:
		step[1] += delta
	if _trail_t >= TRAIL_EVERY:
		_trail_t = 0.0
		if _trail.is_empty() or (_trail.back()[0] as Vector3).distance_to(at) > 0.15:
			_trail.append([at, 0.0])
		while _trail.size() > TRAIL_STEPS:
			_trail.pop_front()
	var movers := [[at, GRASS_REACH]]
	for step in _trail:
		var fade := 1.0 - float(step[1]) / TRAIL_LIFE
		if fade > 0.0:
			movers.append([step[0], GRASS_REACH * fade])
	var near := GrassField.CHUNK * (_grass.range_chunks + 1)
	for n in _creatures:
		if movers.size() >= 12:
			break
		if not is_instance_valid(n) or not n is Node2D:
			continue
		var p := to3((n as Node2D).global_position, 0.0)
		if p.distance_to(Vector3(at.x, 0.0, at.z)) < near:
			movers.append([p, GHOST_REACH if n is BigGhost else BEAST_REACH])
	_grass.push(movers)


## User request (the autumn map): its turned leaves drifting down round the traveller, spinning as
## they go - lit like everything else (dark in the night, bright in the lamp's reach). A few dozen
## (fewer on a phone).
const LEAF_FALL := 48
const LEAF_FALL_LOW := 26
var _leaf_fx: CPUParticles3D


func _leaf_fall() -> void:
	var p := CPUParticles3D.new()
	p.name = "LeafFall"
	p.amount = LEAF_FALL_LOW if low_end() else LEAF_FALL
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14.0, 1.0, 14.0)
	p.direction = Vector3(0.4, -1.0, 0.15)
	p.spread = 35.0
	p.gravity = Vector3(0.25, -0.4, 0.1)
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.9
	p.angle_max = 360.0
	p.angular_velocity_min = -140.0
	p.angular_velocity_max = 140.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	var tints := Gradient.new()
	tints.colors = PackedColorArray([Color(0.85, 0.35, 0.1), Color(0.72, 0.18, 0.08), Color(0.9, 0.62, 0.15), Color(0.55, 0.32, 0.12)])
	tints.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	p.color_initial_ramp = tints
	var q := QuadMesh.new()
	q.size = Vector2(0.12, 0.08)
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _leaf_picture()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	q.material = m
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.top_level = true
	add_child(p)
	_leaf_fx = p


## One leaf, white (each falling one tinted its own colour): a pointed oval with its vein.
static func _leaf_picture() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var u := (x - 15.5) / 15.5
			var v := (y - 15.5) / 15.5
			var w := 0.55 * (1.0 - u * u) * (1.0 - 0.35 * maxf(u, 0.0))
			var col := Color(1, 1, 1, 0)
			if absf(v) < w:
				col = Color(0.72, 0.72, 0.72, 1.0) if absf(v) < 0.07 and absf(u) < 0.9 else Color(1, 1, 1, 1)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- the night

func _environment() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.02, 0.03, 0.05)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.2, 0.26, 0.38)
	_env.ambient_light_energy = 0.55
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = EXPOSURE
	_env.fog_enabled = true
	_env.fog_light_color = Color(0.05, 0.07, 0.11)
	_env.fog_density = 0.018
	_low = low_end()
	if _low:
		# (the 2D grade's saturation and contrast, on a phone done here - Atmosphere)
		_env.adjustment_enabled = true
		_env.adjustment_brightness = GRADE_LIFT.x
		_env.adjustment_contrast = GRADE_LIFT.y
		_env.adjustment_saturation = GRADE_LIFT.z
	_env.glow_enabled = not _low
	_env.glow_intensity = 0.6
	_env.glow_bloom = 0.08
	if _low:
		get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		get_viewport().scaling_3d_scale = LOW_SCALE
		_scaled = true
		RenderingServer.directional_shadow_atlas_set_size(1024, true)
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_moon = DirectionalLight3D.new()
	_moon.name = "Moon"
	_moon.light_color = Color(0.62, 0.72, 0.95)
	_moon.light_energy = 0.55 * MOON_DIM
	_moon.shadow_enabled = true
	# (the moon's glare off the water kept small)
	_moon.light_specular = 0.2
	_moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if _low else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_moon.directional_shadow_max_distance = 20.0 if _low else 28.0
	add_child(_moon)
	_moon.look_at(_moon.global_position - MOON_DIR.normalized(), Vector3.UP)
	camera = Camera3D.new()
	camera.fov = CAMERA_FOV
	camera.far = 140.0
	# (the under-water fish is the small picture's)
	camera.cull_mask &= ~FISH_LAYER
	add_child(camera)
	camera.current = true


## (the seaside's dusk: its sea mist's colour)
const COAST_HAZE := Color(0.17, 0.23, 0.3)
## (the desert's dusk: its haze's colour and the low sun's)
const DESERT_HAZE := Color(0.34, 0.24, 0.13)
const DESERT_DUSK_SUN := Color(1.0, 0.8, 0.56)


## (the snowy map's light: its white ground lit by this much of the forest's ambient and moon, its
## haze's light this much - user request: the snow too bright, the lamp no use - at night; then
## (user request: at the start too dark to tell it's snow - it should get darker as the night
## goes on) at the evening's first light SNOW_LIGHT_DUSK, going down to it with the day's dark)
const SNOW_LIGHT := 0.3
const SNOW_LIGHT_DUSK := 0.65
const DOUSED_DIM := 0.12
const SNOW_HAZE := 0.3
const SNOW_HAZE_DUSK := 0.65
## (and its snow on the ground this pale - night snow, grey-blue: white, it took even the lamp's
## faint edge and the whole view was lit; at dusk SNOW_GROUND_DUSK, still white)
const SNOW_GROUND := 0.45
const SNOW_GROUND_DUSK := 0.8


## (the snow's share of the forest's light at `k` - 1 the evening's first light, 0 the night)
static func snow_light(k: float) -> float:
	return lerpf(SNOW_LIGHT, SNOW_LIGHT_DUSK, clampf(k, 0.0, 1.0))


## The 2D night's dark (main's Darkness) as the 3D one's light: the
## ambient and the moon down with it.
func _update_light() -> void:
	var dark: CanvasModulate = main.get_node_or_null("Darkness")
	if dark == null:
		return
	var c := dark.color
	var level := maxf(c.r, maxf(c.g, c.b))
	# (0.26 the first of the day - dusk already; 0.035 the night)
	var k := clampf((level - 0.035) / (0.26 - 0.035), 0.0, 1.0)
	# (user request: too bright - finding the water is part of it; the
	# lamp's what shows it)
	# (user requests: the moonlight halved, then the whole night halved
	# again - NIGHT_DIM; the lamp as it was)
	_env.ambient_light_energy = lerpf(0.09, 0.3, k) * NIGHT_DIM
	_env.ambient_light_color = Color(0.2, 0.26, 0.38).lerp(Color(0.42, 0.45, 0.5), k)
	_moon.light_energy = lerpf(0.12, 0.34, k) * MOON_DIM * NIGHT_DIM
	# (user report: white flecks on the water in the dark - the moon's shine off the glossy water
	# stayed as bright as at dusk: with the dark it goes; the camp doused, all but gone)
	# (glossy water makes a pin of even a faint moon - so it eases out with the square of the light)
	_moon.light_specular = 0.2 * k * k * (0.0 if GameState.dark_fell else 1.0)
	_moon.light_color = Color(0.62, 0.72, 0.95).lerp(Color(0.9, 0.88, 0.85), k)
	_env.fog_light_color = (Color(0.05, 0.07, 0.11).lerp(Color(0.2, 0.22, 0.25), k) * NIGHT_DIM)
	_env.fog_density = 0.018
	if _snow:
		# (a colder dark, a thicker haze. User request: the snow far too bright - it gave the night
		# back so much light the lamp did nothing (its ground ~30x the forest's at night): the
		# white ground lit by far less - SNOW_LIGHT of the forest's ambient and moon, its haze dark)
		# (the evening measured from the night's own colour - its blue 0.06, breathing up to 0.064:
		# at night the snow as dark as it was made, not a shade over; eased: the snow keeps its
		# light through the evening's middle, then goes)
		var ks := sqrt(clampf((level - 0.066) / (0.26 - 0.066), 0.0, 1.0))
		var lit := snow_light(ks)
		_env.ambient_light_energy *= lit
		_env.ambient_light_color = _env.ambient_light_color.lerp(Color(0.55, 0.65, 0.85), 0.5)
		_moon.light_energy *= lit
		_env.fog_light_color = _env.fog_light_color.lerp(Color(0.16, 0.2, 0.28) * lerpf(SNOW_HAZE, SNOW_HAZE_DUSK, ks), 0.6)
		_env.fog_density = 0.024
		if _ground_mat != null:
			_ground_mat.set_shader_parameter("snow_bright", lerpf(SNOW_GROUND, SNOW_GROUND_DUSK, ks))
	if _autumn:
		# (the turned wood's haze and light a little warmer - a brown dusk; the night's dark as
		# deep as the forest's, only its colour moved)
		_env.fog_light_color = _env.fog_light_color.lerp(Color(0.24, 0.16, 0.08) * NIGHT_DIM, 0.1 + 0.3 * k)
		_env.ambient_light_color = _env.ambient_light_color.lerp(Color(0.56, 0.46, 0.36), 0.3 * k)
		_moon.light_color = _moon.light_color.lerp(Color(1.0, 0.88, 0.74), 0.2 * k)
	if _desert:
		# (the desert's air: a warm, sandy haze at dusk, the low sun's light gold on the dunes; the
		# night clear - the haze thinner, so the dunes show further off - and the moon silver-blue
		# on the sand; the night as dark as the forest's, so the lamp's still what shows the way)
		_env.fog_light_color = _env.fog_light_color.lerp(DESERT_HAZE * NIGHT_DIM, 0.15 + 0.4 * k)
		_env.fog_density = lerpf(0.012, 0.016, k)
		_env.ambient_light_color = _env.ambient_light_color.lerp(Color(0.6, 0.52, 0.42), 0.35 * k)
		_moon.light_color = _moon.light_color.lerp(DESERT_DUSK_SUN, 0.45 * k)
	if _coast:
		# (the sea's air: a cool blue-grey sea mist at dusk, the moon silver on the water and the wet
		# sand; the night as dark as the forest's - the lamp still what shows the way)
		_env.fog_light_color = _env.fog_light_color.lerp(COAST_HAZE * NIGHT_DIM, 0.15 + 0.35 * k)
		_env.fog_density = lerpf(0.014, 0.019, k)
		_env.ambient_light_color = _env.ambient_light_color.lerp(Color(0.5, 0.6, 0.72), 0.3 * k)
		_moon.light_color = _moon.light_color.lerp(Color(0.85, 0.9, 1.0), 0.25 * k)
	if _weather3d != null:
		# (the weather's haze over the map's own: thicker in fog, a dust-brown in a sandstorm, a fog
		# lying low on the sea)
		_env.fog_density *= _weather3d.fog_mult
		var tint := _weather3d.fog_tint
		_env.fog_light_color = _env.fog_light_color.lerp(Color(tint.r, tint.g, tint.b) * lerpf(NIGHT_DIM, 1.0, k * 0.5), tint.a)
		_env.fog_height = WATER_Y + 1.4
		_env.fog_height_density = 0.9 * _weather3d.sea_fog
	if GameState.dark_fell:
		# (user request: the camp doused, the whole map black - the lamps all that's left)
		_env.ambient_light_energy *= DOUSED_DIM
		_moon.light_energy *= DOUSED_DIM
		_env.fog_light_color *= DOUSED_DIM
	_env.background_color = _env.fog_light_color * 0.5
	# (the water's sky and moon glints as bright as the moon is now - WATER_SHADER's `moon`)
	var moon_k := clampf(_moon.light_energy / (0.34 * MOON_DIM * NIGHT_DIM), 0.0, 1.0)
	# (and struck by the rain as hard as it's falling - WATER_SHADER's `rain`)
	var rain_k := _weather3d.rain if _weather3d != null else 0.0
	for wm in _water_mats:
		(wm as ShaderMaterial).set_shader_parameter("moon", moon_k)
		(wm as ShaderMaterial).set_shader_parameter("rain", rain_k)
	# (the owl in the dark: the whole view brighter - Abilities 夜視)
	var sight := Abilities.OWL_DARK_SIGHT if Abilities.has("owl") and player.unlit() else 1.0
	_owl_sight = move_toward(_owl_sight, sight, get_process_delta_time() * 0.4)
	_env.tonemap_exposure = EXPOSURE * _owl_sight
	# The traveller's own light: the lamp's (or flashlight's) reach and
	# strength, at the hand.
	var lantern: PointLight2D = player.get_node_or_null("Lantern")
	if lantern != null:
		var on := lantern.enabled and lantern.visible
		_sync_tool(lantern)
		var beam := _tool == Lantern.Tool.FLASHLIGHT
		# (the oil lamp's glass glowing as it burns - lamp_glow; dark out,
		# and not yet lit in the opening)
		var lit_now := on and not beam and lamp_lit()
		var held_lamp := _held_light()
		if not beam and held_lamp != null:
			var catching := 1.0 if _intro_t < 0.0 else smoothstep(float(INTRO.light_at), float(INTRO.light_at) + 0.35, _intro_t)
			lamp_glow(held_lamp, LAMP_FLAME).set_shader_parameter("glow",
				clampf(lantern.energy / maxf(LAMP_GLOW_AT, 0.01), 0.3, 1.4) * LAMP_GLOW * catching if lit_now else 0.0)
		# (the warm-up has it lit already: the frame it first catches in the opening built every
		# shader that's lit by it, and its shadow - the opening's hitch)
		var warming := _warm_step >= 0 and _warm_step < WARM_POSES * WARM_HOLD
		on = on and (beam or lamp_lit() or warming)
		_lamp.visible = on and not beam
		_beam.visible = on and beam
		# (the lamp in the water round the traveller - WATER_SHADER's `lamp`)
		var sheen := clampf(lantern.energy, 0.0, 1.2) if on else 0.0
		var lamp_at := pivot.global_position + Vector3(0, 1.1, 0)
		if _lamp.visible:
			lamp_at = _lamp.global_position
		elif _beam.visible:
			lamp_at = _beam.global_position
		for wm in _water_mats:
			(wm as ShaderMaterial).set_shader_parameter("lamp", sheen)
			(wm as ShaderMaterial).set_shader_parameter("lamp_at", lamp_at)
		# (the waves' wet sand gleaming in it too)
		if _coast and _ground_mat != null:
			_ground_mat.set_shader_parameter("lamp", sheen)
			_ground_mat.set_shader_parameter("lamp_at", lamp_at)
		if on:
			var half := 128.0
			if lantern.texture != null:
				half = lantern.texture.get_width() * 0.5
			var reach := clampf(half * lantern.texture_scale / PX * LAMP_REACH, 2.5, 24.0)
			# (at the lamp, wherever it is - in the hand or at the hip - a
			# little out from the body, so it lights the ground round it more
			# than the one holding it)
			var at := pivot.global_position + Vector3(0, 1.0, 0)
			var held := _held_light()
			if held != null:
				at = held.global_position + Vector3(0, 0.1, 0)
			if beam:
				# (the flashlight's beam: where it's aimed, down a little)
				_beam.spot_range = reach * 1.3
				_beam.light_energy = lantern.energy * LAMP_POWER * 2.2
				_beam.light_color = lantern.color
				_beam.global_position = at + Vector3(0, 0.3, 0)
				var aim := Vector3(player.aim_dir.x, 0, player.aim_dir.y).normalized()
				if aim.length() < 0.5:
					aim = pivot.global_basis.z.normalized()
				var dir := (aim * 4.0 + Vector3.DOWN * 1.4).normalized()
				if held != null:
					# (where the flashlight itself points - bobbing with the
					# arm in the hand, with the hips at the belt - half of it)
					var points := held.global_basis.x.normalized()
					dir = dir.lerp(points, 0.45 if _lamp_in > 0.5 else 0.25).normalized()
				_beam.look_at(_beam.global_position + dir * 4.0, Vector3.UP)
			else:
				_lamp.omni_range = reach
				_lamp.light_energy = lantern.energy * LAMP_POWER \
					* (1.0 if _intro_t < 0.0 or warming else smoothstep(float(INTRO.light_at), float(INTRO.light_at) + 0.35, _intro_t))
				_lamp.light_color = lantern.color
				# (held up over the head, as a lantern lights the way: not glaring
				# off the one under it)
				# (swinging with the lamp - user request)
				var sw := light_swing() * LIGHT_SWAY
				_lamp.global_position = at + pivot.global_basis.z.normalized() * 0.45 + Vector3(0, 0.85, 0) \
					+ Vector3(sw.x, 0.0, sw.y)


## User request (round 3): aiming the flash shows its reach - a fan on the
## ground ahead (Lantern.flash_half_angle, out to flash_reach for the charge
## so far), filling from the feet out as it charges; let go, a flash bright
## for its charge (FLASH_BURST light, and the screen whitening by up to
## FLASH_WHITE), then fading over FLASH_FADE s.
const FLASH_AIM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float half_angle = 0.55;
uniform float charge = 0.0;
uniform float burst = 0.0;
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.5);
varying vec2 p;
void vertex() { p = VERTEX.xz; }
void fragment() {
	float r = length(p);
	float a = abs(atan(p.x, p.y));
	float inside = step(a, half_angle) * step(r, 1.0);
	float edge = smoothstep(half_angle - 0.05, half_angle, a) + smoothstep(0.95, 1.0, r);
	float fill = 1.0 - smoothstep(charge - 0.04, charge, r);
	float alpha = inside * (0.05 + 0.45 * edge + 0.14 * fill * (0.4 + 0.6 * charge) + 0.7 * burst * (1.0 - r * 0.6));
	ALBEDO = tint * 0.8;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
"""
const FLASH_BURST := Vector2(6.0, 26.0)
const FLASH_WHITE := Vector2(0.15, 0.42)
const FLASH_FADE := 0.45
var _flash_aim: MeshInstance3D
var _flash_light: SpotLight3D
var _flash_white: ColorRect
var _flash_left := 0.0
var _flash_power := 0.0
var _flash_reach := 0.0


func _build_flash_aim() -> void:
	_flash_aim = MeshInstance3D.new()
	_flash_aim.name = "FlashAim"
	var quad := PlaneMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_flash_aim.mesh = quad
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = FLASH_AIM_SHADER
	_flash_aim.material_override = mat
	_flash_aim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flash_aim.visible = false
	add_child(_flash_aim)
	_flash_light = SpotLight3D.new()
	_flash_light.name = "FlashBurst"
	_flash_light.spot_angle = 40.0
	_flash_light.light_color = Color(1.0, 0.95, 0.85)
	_flash_light.visible = false
	add_child(_flash_light)
	var layer := CanvasLayer.new()
	layer.name = "FlashWhite"
	layer.layer = 30
	add_child(layer)
	_flash_white = ColorRect.new()
	_flash_white.color = Color(1.0, 0.97, 0.9, 0.0)
	_flash_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_white.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_flash_white)
	var lantern := player.get_node_or_null("Lantern") as Lantern
	if lantern != null:
		lantern.flashed.connect(_on_flashed)


func _on_flashed(charged: float, reach: float) -> void:
	_flash_left = FLASH_FADE
	_flash_power = charged
	_flash_reach = reach / PX


## The walk clip's own pace for this character (m/s, as it's sized).
func _walk_pace() -> float:
	return CharacterArt.walk_pace(rig.character if rig != null else "", WALK_PACE) * _rig_scale()


func _rig_scale() -> float:
	return rig.global_basis.get_scale().x if rig != null else 1.0


## The fan while the flash is aimed, the burst after it's let go.
func _update_flash_aim(delta: float) -> void:
	var lantern := player.get_node_or_null("Lantern") as Lantern
	if lantern == null or _flash_aim == null:
		return
	var aiming: bool = (player.skill_held or player._mouse_aiming()) and lantern.lit and lantern.power() > 0.0
	_flash_left = maxf(_flash_left - delta, 0.0)
	var burst := _flash_left / FLASH_FADE
	var mat := _flash_aim.material_override as ShaderMaterial
	var dir := Vector3(player.aim_dir.x, 0.0, player.aim_dir.y)
	if dir.length() < 0.1:
		dir = pivot.global_basis.z
	dir = dir.normalized()
	var reach := lantern.flash_reach(lantern.boost) / PX if aiming else _flash_reach
	_flash_aim.visible = aiming or burst > 0.0
	if _flash_aim.visible:
		var feet := pivot.global_position
		_flash_aim.global_transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)).scaled(Vector3(reach, 1.0, reach)),
			Vector3(feet.x, ground_y(_feet()) + 0.06, feet.z))
		mat.set_shader_parameter("half_angle", deg_to_rad(lantern.flash_half_angle()))
		mat.set_shader_parameter("charge", lantern.boost if aiming else 1.0)
		mat.set_shader_parameter("burst", burst * burst)
	# The burst: a white-hot light thrown down the fan, and the screen
	# blanching - both by the charge.
	_flash_light.visible = burst > 0.0
	if burst > 0.0:
		var power := lerpf(FLASH_BURST.x, FLASH_BURST.y, _flash_power)
		_flash_light.light_energy = power * burst * burst
		_flash_light.spot_range = _flash_reach * 1.4
		_flash_light.spot_angle = lantern.flash_half_angle() + 8.0
		_flash_light.global_position = pivot.global_position + Vector3(0, 1.3, 0)
		_flash_light.look_at(_flash_light.global_position + dir * 4.0 + Vector3.DOWN * 0.9, Vector3.UP)
	_flash_white.color.a = lerpf(FLASH_WHITE.x, FLASH_WHITE.y, _flash_power) * pow(burst, 3.0)


## The opening (INTRO): the lamp on the drum before the traveller, taken
## down, then in the hand and lit there; turned round to face the camera;
## walked off, it's over at once.
func _update_intro(delta: float) -> void:
	if _intro_t < 0.0:
		return
	var held := _held_light()
	if _intro_lamp == null and held != null and not _intro_grabbed:
		_intro_ahead = Vector3(sin(_yaw - INTRO_TURN_IN), 0.0, cos(_yaw - INTRO_TURN_IN))
		if _lamp_drum != null:
			var to_drum := _lamp_drum.global_position - pivot.global_position
			to_drum.y = 0.0
			_intro_ahead = to_drum.normalized()
		_intro_lamp = held.duplicate() as Node3D
		_intro_lamp.top_level = true
		add_child(_intro_lamp)
		# (turned so its bail lies over toward the traveller)
		var rest := _lamp_rest()
		var to_me := pivot.global_position - rest
		_intro_lamp.global_transform = Transform3D(Basis(Vector3.UP, atan2(to_me.x, to_me.z)).scaled(held.global_basis.get_scale()),
			rest)
		CharacterRig.fold_bail(_intro_lamp, INTRO_FOLD)

	if _intro_shown:
		_intro_t += delta
	var grab := float(INTRO.reach_at) + float(INTRO.reach) * float(INTRO.grab)
	var walked := player.velocity.length() > 8.0 or player.state != Player.State.IDLE
	# (taken once the fingers are on its bail - not lifted off the drum
	# from a hand still away from it; at the latest a little past the grab)
	var touching := _intro_lamp != null and _intro_gap < INTRO_TOUCH
	var reach_share := (_intro_t - float(INTRO.reach_at)) / float(INTRO.reach)
	if not _intro_grabbed and ((touching and reach_share > float(INTRO.grab) * 0.7) or reach_share > float(INTRO.grab) + 0.15 or walked):
		_intro_grabbed = true
		if _intro_lamp != null:
			# (eased from the drum into the fingers)
			rig._hang_from = _intro_lamp.global_transform
			rig._hang_in = 0.0
			rig._fold_from = INTRO_FOLD
			_intro_lamp.queue_free()
			_intro_lamp = null
	if held != null:
		held.visible = _intro_grabbed
	if not _intro_grabbed and _intro_lamp != null:
		# (its light on the drum with it till then)
		_lamp.global_position = _intro_lamp.global_position + Vector3(0, 0.3, 0)
	if walked and _intro_t < float(INTRO.pull_from):
		_intro_t = float(INTRO.pull_from)
	_intro_screen(_intro_t < float(INTRO.pull_from))
	if _intro_t >= float(INTRO.pull_to):
		_intro_t = -1.0


## The close-up without the buttons and bars over it (user request: a
## scene, then the game) - back as the camera draws out.
func _intro_screen(hide: bool) -> void:
	if hide == not _intro_hidden.is_empty():
		return
	if not hide:
		for layer in _intro_hidden:
			if is_instance_valid(layer):
				(layer as CanvasLayer).visible = true
		_intro_hidden.clear()
		return
	for n in main.get_children():
		var layer := n as CanvasLayer
		if layer != null and layer.visible and not layer.follow_viewport_enabled \
				and not String(layer.name) in ["Loading", "ArrivalFog"]:
			layer.visible = false
			_intro_hidden.append(layer)


## Whether the lamp's lit now - the opening has it lit only once it's been
## lit (INTRO.light_at).
func lamp_lit() -> bool:
	var lantern := player.get_node_or_null("Lantern") as Lantern if player != null else null
	if lantern != null and not (lantern.lit and lantern.power() > 0.0):
		return false
	return _intro_t < 0.0 or _intro_t >= float(INTRO.get("light_at", 0.0))


## Starts the warm-up (main.gd, behind the loading cover).
func start_warm() -> void:
	if _warm_step >= 0:
		return
	_warm_step = 0
	_warm_species = FishData.species_in(FishData.waters).duplicate()
	_rehearse_fx()
	var fp := main.get_node_or_null("FightPanel")
	if fp != null and fp.has_method("prewarm"):
		fp.call("prewarm")


## Done warming: every pose looked through, the fish made, the fight's small view drawn.
func warmed() -> bool:
	if _warm_step < WARM_POSES * WARM_HOLD or not _warm_species.is_empty() or _fish_warm > 0:
		return false
	var fp := main.get_node_or_null("FightPanel")
	return fp == null or not fp.has_method("warming") or not bool(fp.call("warming"))


## The warm-up's camera `i`: the play view; the opening's - half way drawn back, then round in
## front at the lamp being lit (level, the far woods and the sky in it); round the traveller - the
## other three ways, from higher and further; and straight down over it.
func _warm_pose(i: int, play_pose: Transform3D, look: Vector3, dist: float) -> Transform3D:
	match i:
		0:
			return play_pose
		1:
			return play_pose.interpolate_with(_intro_camera(), 0.5)
		2, 3:
			var was := _intro_t
			_intro_t = float(INTRO.light_from) + (0.4 if i == 2 else 1.0)
			var pose := _intro_camera()
			_intro_t = was
			return pose
		8:
			var over := look + Vector3(0.01, dist * 1.8, 0)
			return Transform3D(Basis.looking_at(look - over, Vector3.FORWARD), over)
	var turn := (i - 3) * PI * 0.5
	var pitch := deg_to_rad(CAMERA_PITCH + 8.0)
	var back := Vector3(0, sin(pitch), cos(pitch)).rotated(Vector3.UP, turn) * dist * 1.5
	var at := look + back
	return Transform3D(Basis.looking_at(look - at, Vector3.UP), at)


## A fight's effects, played once in front of the camera behind the cover.
func _rehearse_fx() -> void:
	var ahead := pivot.global_position + Vector3(0, 0, -1.5)
	var y := WATER_Y + 0.02
	var drops := CPUParticles3D.new()
	_splash_drops(drops, ahead + Vector3(0, y - ahead.y, 0), 1.4)
	add_child(drops)
	get_tree().create_timer(1.0).timeout.connect(drops.queue_free)
	_ring_at(ahead + Vector3(0.5, 0.0, 0.0))
	if ResourceLoader.exists(JUMP_FISH):
		var fish: Node3D = (load(JUMP_FISH) as PackedScene).instantiate()
		add_child(fish)
		fish.position = ahead + Vector3(-0.5, 0.3, 0)
		fish.scale = Vector3.ONE * 0.2
		get_tree().create_timer(0.6).timeout.connect(fish.queue_free)
	_burst(ahead + Vector3(0, 0.5, 0), Color(1.0, 0.85, 0.2), 8, 0.6)
	_pop_text("!", pivot, Vector3(0, 2.0, 0), Color(1.0, 0.85, 0.2), 140, 0.4)
	# (the dragon's words in their frame - BigGhost.say: their first wasn't to hitch)
	var said := Sprite3D.new()
	said.texture = _say_frame(160.0, 70.0, SAY_RED)
	said.pixel_size = SAY_PIXEL * 2.0
	said.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	said.no_depth_test = true
	said.shaded = false
	said.position = ahead + Vector3(0.0, 1.6, 0.0)
	var words := Label3D.new()
	words.text = "龍"
	words.font = UiKit.font()
	words.font_size = SAY_FONT
	words.outline_size = 10
	words.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	words.no_depth_test = true
	words.render_priority = 2
	words.outline_render_priority = 1
	words.pixel_size = SAY_PIXEL
	said.add_child(words)
	add_child(said)
	get_tree().create_timer(0.6).timeout.connect(said.queue_free)
	# (the float: _update_line shows the real one only once it's cast)
	var bob := _float.duplicate() as Node3D
	add_child(bob)
	bob.visible = true
	bob.global_position = ahead + Vector3(0.3, 0, 0.3)
	get_tree().create_timer(0.5).timeout.connect(bob.queue_free)


## The opening goes on (main.gd: once the loading screen's gone).
func show_intro() -> void:
	_intro_shown = true
	# (the cover's up no longer: the warm-up's camera stops, done or not - main.gd's longest wait)
	_warm_step = maxi(_warm_step, WARM_POSES * WARM_HOLD)


## Where the lamp stands on its drum before it's taken: on the top, at the
## rim nearest the traveller.
func _lamp_rest() -> Vector3:
	if _lamp_drum == null:
		var b := pivot.global_basis.orthonormalized()
		var at := pivot.global_position + b.z * 0.42 + b.x * 0.12
		return Vector3(at.x, ground_y(_feet()), at.z)
	var top := Vector3(_lamp_drum.global_position.x, _lamp_drum_top, _lamp_drum.global_position.z)
	# (at the rim nearest the left shoulder - the hand that takes it)
	var facing := Vector3(sin(_yaw), 0.0, cos(_yaw))
	var to := pivot.global_position + Vector3(facing.z, 0.0, -facing.x) * 0.16 - top
	to.y = 0.0
	return top + to.normalized() * FuelStation.DRUM_RADIUS / PX * 0.85


## The close camera of the opening: over the left shoulder, looking past
## the traveller at the lamp; once it's turned round, at its face.
func _intro_camera() -> Transform3D:
	var ahead := _intro_ahead
	var left := Vector3(ahead.z, 0.0, -ahead.x)
	var head := pivot.global_position + Vector3(0, 1.0, 0)
	# (round to its left side while it lights the lamp - held up before it,
	# out of sight from behind)
	var side := smoothstep(float(INTRO.light_from) - 0.6, float(INTRO.light_from), _intro_t)
	var at := head - ahead * INTRO_CAMERA.z + left * INTRO_CAMERA.x + Vector3(0, INTRO_CAMERA.y, 0)
	if side > 0.0:
		# (out ahead at its right - the drums on its left - facing the lamp
		# it holds up)
		var facing := pivot.global_basis.z.normalized()
		var its_left := Vector3(facing.z, 0.0, -facing.x)
		var by_lamp := head + its_left * INTRO_CAMERA_LIGHT.x + facing * INTRO_CAMERA_LIGHT.z + Vector3(0, INTRO_CAMERA_LIGHT.y, 0)
		# (swung round it, not through it)
		var from_head := at - head
		var to_head := by_lamp - head
		at = head + from_head.normalized().slerp(to_head.normalized(), side) * lerpf(from_head.length(), to_head.length(), side)
	var lamp := _lamp_rest() + Vector3(0, 0.2, 0)
	var look := head.lerp(lamp, 0.55)
	var held := _held_light()
	if held != null and _intro_grabbed:
		look = look.lerp(head.lerp(held.global_position, 0.6), smoothstep(float(INTRO.light_from) - 0.4, float(INTRO.light_from), _intro_t))
	_intro_look = look
	return Transform3D(Basis.looking_at(look - at, Vector3.UP), at)


## User request (round 3: drawing out of the lighting shot, the traveller
## slid off to the bottom right - the camera's place and its aim were
## blended apart): out round the traveller instead - from the close shot
## to the game's view by angle round them (first), then distance (after),
## its aim eased from the lamp to the game's mark all along - so they stay
## near the middle of the frame the whole way.
var _intro_look := Vector3.ZERO


func _intro_blend(close: Transform3D, close_look: Vector3, far_at: Vector3, far_look: Vector3, k: float) -> Transform3D:
	if k <= 0.0:
		return close
	var centre := pivot.global_position + Vector3(0, 1.0, 0)
	var a := close.origin - centre
	var b := far_at - centre
	var turn := smoothstep(0.0, 0.7, k)
	var out := smoothstep(0.2, 1.0, k)
	var yaw := lerp_angle(atan2(a.x, a.z), atan2(b.x, b.z), turn)
	var pitch := lerpf(asin(clampf(a.y / maxf(a.length(), 0.001), -1.0, 1.0)), asin(clampf(b.y / maxf(b.length(), 0.001), -1.0, 1.0)), turn)
	var dist := lerpf(a.length(), b.length(), out)
	var at := centre + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
	var look := close_look.lerp(far_look, smoothstep(0.0, 0.75, k))
	return Transform3D(Basis.looking_at(look - at, Vector3.UP), at)



## User request: a lit lamp glows where it burns - the glass round its wick
## - not all over. The oil lamp drawn with LAMP_SHADER (its dark chimney
## glass lit from within, brightest at the flame, `glow` 0 unlit .. 1), and
## kept out of its own light (LAMP_LAYER: the light right by it washed the
## whole lamp out).
const LAMP_LAYER := 1 << 10
const LAMP_FLAME := Color(1.0, 0.62, 0.25)
## (the glass's glow at full: and the 2D lantern's energy it's full at)
const LAMP_GLOW := 1.4
const LAMP_GLOW_AT := 1.0
const LAMP_SHADER := """
shader_type spatial;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec3 flame_color : source_color = vec3(1.0, 0.62, 0.25);
uniform float glow = 0.0;
varying float h;
void vertex() {
	// (the lamp's mesh: 0.01 scale, its -z up - 0 at the base, 0.305 the top)
	h = -VERTEX.z * 0.01;
}
void fragment() {
	vec4 t = texture(albedo_tex, UV);
	ALBEDO = t.rgb;
	METALLIC = 0.3;
	ROUGHNESS = 0.55;
	float dark = 1.0 - smoothstep(0.05, 0.16, max(t.r, max(t.g, t.b)));
	float glass = smoothstep(0.128, 0.142, h) * (1.0 - smoothstep(0.24, 0.252, h));
	float core = exp(-pow((h - 0.172) / 0.032, 2.0));
	EMISSION = flame_color * glow * dark * glass * (0.25 + 2.2 * core);
}
"""


## The lamp drawn so (once); its ShaderMaterial (set `glow` on it).
static func lamp_glow(lamp: Node3D, flame: Color) -> ShaderMaterial:
	if lamp.has_meta("glow"):
		return lamp.get_meta("glow")
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = LAMP_SHADER
	mat.shader = sh
	mat.set_shader_parameter("flame_color", Vector3(flame.r, flame.g, flame.b))
	for mi in lamp.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var src := m.mesh.surface_get_material(0) as BaseMaterial3D
		if src != null and src.albedo_texture != null:
			mat.set_shader_parameter("albedo_tex", src.albedo_texture)
		m.material_override = mat
		m.layers = LAMP_LAYER
	lamp.set_meta("glow", mat)
	return mat


## The lamp (or flashlight) model the character has.
func _held_light() -> Node3D:
	if rig._hang != null and is_instance_valid(rig._hang):
		return rig._hang
	var att: Node3D = rig.attachments.get("hand_l")
	if att != null and att.get_child_count() > 0:
		return att.get_child(0) as Node3D
	return null


## The flashlight in hand when it's the one on (Lantern.tool), the lamp
## otherwise; its light a beam ahead, not the lamp's all round.
func _sync_tool(lantern: Node) -> void:
	var tool := int(lantern.get("tool"))
	if tool == _tool:
		return
	_tool = tool
	if tool == Lantern.Tool.FLASHLIGHT:
		rig._hang = null
		rig.equip_flashlight()
	else:
		rig.equip_lamp()


# ---------------------------------------------------------------- each frame

func _process(delta: float) -> void:
	_blow(delta)
	_settle_shakes(delta)
	_stir_leaves(delta)
	_part_grass(delta)
	_drift_sand(delta)
	_surf(delta)
	_circle_vultures(delta)
	# (the warm-up's fish: a few made each frame - their models and skins in hand)
	for _i in 4:
		if _warm_species.is_empty():
			break
		var id: String = _warm_species.pop_back()
		if FishModel.has_model(id):
			FishModel.mesh(id)
			var skin: String = FishModel.SKINS % id
			if ResourceLoader.exists(skin):
				_warm_skins.append(load(skin))
	if _snow_fx != null and pivot != null:
		_snow_fx.global_position = pivot.global_position + Vector3(0.0, 6.5, 0.0)
	if _leaf_fx != null and pivot != null:
		_leaf_fx.global_position = pivot.global_position + Vector3(0.0, 5.5, 0.0)
	if not built:
		return
	if _ruin_mat != null and pivot != null:
		CityBuild.update(_ruin_mat, pivot.global_position + Vector3(0.0, 1.0, 0.0))
	_time += delta
	# What came into the 2D world since (critters, splashes, drops).
	for n in _pending:
		if _wanted(n):
			if n is PointLight2D:
				_add_light(n)
			else:
				_stand_up(n)
	_pending.clear()
	for n in _sprites.keys():
		if not is_instance_valid(n):
			(_sprites[n] as Node).queue_free()
			_sprites.erase(n)
			continue
		_sync_sprite(n, _sprites[n])
	# (the creatures first: the dragon's light is from its lantern)
	_sync_creatures(delta)
	for l in _lights.keys():
		if not is_instance_valid(l):
			(_lights[l] as Node).queue_free()
			_lights.erase(l)
			continue
		_sync_light(l, _lights[l])
	_sync_dropped_fish(delta)
	_sync_dropped_items()
	_sync_relics()
	_sync_runes()
	_sync_mushrooms()
	_sync_frost()
	_sync_glow()
	_sync_tags(delta)
	# (a stone being turned over: where it's rolled to, tipped over)
	for n in _flip_rocks:
		if is_instance_valid(n) and float(n.get("turned")) > 0.0 and not n.has_meta("settled"):
			var roller = n.get("_roller")
			var r3: Node3D = _flip_rocks[n]
			if not r3.has_meta("home"):
				r3.set_meta("home", r3.position - to3((n as Node2D).global_position))
			r3.position = to3((roller as Node2D).global_position, 0.0) + (r3.get_meta("home") as Vector3) \
				+ Vector3(0, 0.08 * sin(float(n.get("turned")) * PI), 0)
			r3.rotation.z = (roller as Node2D).rotation
			if float(n.get("turned")) >= 1.0:
				n.set_meta("settled", true)
	for pair in _trees:
		if is_instance_valid(pair[0]):
			(pair[1] as Node3D).visible = (pair[0] as Node2D).visible
	_place_traveller(delta)
	if _tracks != null and rig != null:
		# (each foot of the model as it comes down; open ground only - not a deck, the altar's
		# stone or the water's edge)
		_tracks.feel(rig.skeleton, _ground_at, _open_snow, player.velocity.length() / PX)
	_animate()
	_layer(delta)
	_aim_rod(delta)
	_update_line()
	_update_fight_fish(delta)
	_update_guide()
	_sync_true_eye()
	if _weather3d != null and is_instance_valid(player):
		_weather3d.update(delta, to3(player.global_position, 0.0))
	_update_light()
	_update_flash_aim(delta)
	_update_intro(delta)
	_update_camera(delta)


## User request: the float, the cast's ring and its metres were hidden
## under the buttons at the bottom right (the lamp, 誘惑, the quick slots).
## While one would be, the camera eases toward it and back a little
## (_dodge 0..1), till it's clear; then eases home.
func _dodge_buttons(delta: float) -> void:
	if _blocked.is_empty():
		# (where TouchControls draws the light and 誘惑 buttons round the
		# right stick, and QuickSlots its three)
		for spec in [[TouchControls.SKILL_AT, TouchControls.SKILL_RADIUS], [TouchControls.LURE_AT, TouchControls.LURE_RADIUS],
				[BaitSlot.AT, BaitSlot.SIDE * 0.5]]:
			var c: Vector2 = spec[0]
			var r := float(spec[1]) + 16.0
			_blocked.append(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0))
		for c in QuickSlots.CENTERS:
			var h := QuickSlots.SIDE * 0.5 + 12.0
			_blocked.append(Rect2(c - Vector2(h, h), Vector2(h, h) * 2.0))
	var points := []
	var bobber: Node2D = main.get_node("Bobber")
	if bobber.visible:
		points.append(_float.position)
	if player.state == Player.State.CHARGING:
		var land := player.landing_point(player.charge_time / Player.MAX_CHARGE_TIME)
		points.append(to3(land, ground_y(land)))
		points.append(_guide_label.position)
	var hidden: Variant = null
	for p in points:
		var at := camera.unproject_position(p)
		for r in _blocked:
			if (r as Rect2).has_point(at):
				hidden = p
	if hidden != null:
		_dodge_at = hidden
		_dodge = move_toward(_dodge, 1.0, delta * DODGE_RATE)
	elif points.is_empty() or _dodge > 0.0:
		_dodge = move_toward(_dodge, 0.0 if points.is_empty() else _dodge, delta * DODGE_RATE * 0.5)


var _shake_rng := RandomNumberGenerator.new()

## User request (the traveller's too small to watch): the camera comes in to CLOSE of its usual
## distance while they're at something that holds them where they stand - the float out, a fish
## on, gathering or digging - so the fight and the hands show; back out as they walk on. It still
## draws back as far as the shot needs to hold the float. Not while the dragon's after them (or
## sniffing about): then they need the ground round them.
const CLOSE := 0.68
const CLOSE_EASE := 2.2
var _close := 1.0


func _close_to() -> float:
	if _intro_t >= 0.0 or GameState.run_over:
		return 1.0
	var dragon := main.get_node_or_null("BigGhost") as BigGhost
	if dragon != null and dragon.mode in [BigGhost.Mode.SUSPICIOUS, BigGhost.Mode.CHASE, BigGhost.Mode.SEARCH, BigGhost.Mode.GRAB]:
		return 1.0
	if player.state in [Player.State.WAITING, Player.State.BITE, Player.State.REELING] or player.channeling():
		return CLOSE
	return 1.0


## Up and behind it at CAMERA_PITCH: as far back as the 2D camera's zoom
## says, aimed where it frames (main.gd), and shaken when it is.
func _update_camera(delta: float) -> void:
	var frame: Vector2 = main.get("_frame_offset") if main.get("_frame_offset") != null else Vector2.ZERO
	var shake := 0.0
	if main.get("_shake") != null:
		shake = float(main.get("_shake"))
	var target := to3(_feet() + frame, ground_y(_feet()))
	# (eased toward what's under the buttons: see _dodge_buttons)
	target = target.lerp(_dodge_at, _dodge * DODGE_SHIFT)
	if shake > 0.05:
		# (up and down too - a big thing landing, a roar: the ground itself shaking)
		# (its own dice for the up and down: the game's seeded draws go on as they were)
		var sx := randf_range(-1, 1)
		var sz := randf_range(-1, 1)
		target += Vector3(sx, _shake_rng.randf_range(-0.7, 0.7), sz) * shake / PX
	# Back far enough to take in the frame (the traveller and the float,
	# main.gd's framing), in this camera's own view.
	var half := frame.abs() / PX
	var vp := get_viewport().get_visible_rect().size
	var tan_v := tan(deg_to_rad(CAMERA_FOV * 0.5))
	var tan_h := tan_v * vp.x / maxf(vp.y, 1.0)
	_close = lerpf(_close, _close_to(), minf(1.0, delta * CLOSE_EASE))
	var need := maxf((half.x + FRAME_ROOM.x * _close) / tan_h,
		(half.y + FRAME_ROOM.y * _close) * sin(deg_to_rad(CAMERA_PITCH)) / tan_v)
	var want := clampf(need, CAMERA_DISTANCE * _close, MAX_DISTANCE)
	_dist = lerpf(_dist, want, minf(1.0, delta * FRAME_EASE))
	var dist := _dist * (1.0 + _dodge * DODGE_BACK)
	var pitch := deg_to_rad(CAMERA_PITCH)
	var look := target + Vector3(0, 0.8, 0)
	var at := look + Vector3(0, sin(pitch), cos(pitch)) * dist
	camera.global_transform = Transform3D(Basis.looking_at(look - at, Vector3.UP), at)
	var play_pose := camera.global_transform
	if _intro_t >= 0.0:
		# (the opening: close behind the traveller, drawing back out to
		# the usual view)
		var k := smoothstep(float(INTRO.pull_from), float(INTRO.pull_to), _intro_t)
		camera.global_transform = _intro_blend(_intro_camera(), _intro_look, at, look, k)
	if _warm_step >= 0 and _warm_step < WARM_POSES * WARM_HOLD:
		camera.global_transform = _warm_pose(floori(_warm_step / float(WARM_HOLD)), play_pose, look, dist)
		_warm_step += 1
	_dodge_buttons(delta)
	# Further out, the trees near the camera stay solid longer.
	var k := dist / CAMERA_DISTANCE
	for m in _fade_mats:
		m.distance_fade_min_distance = FADE_NEAR * k
		m.distance_fade_max_distance = FADE_FAR * k
	for m in _fade_shaders:
		m.set_shader_parameter("fade_min", FADE_NEAR * k)
		m.set_shader_parameter("fade_max", FADE_FAR * k)


## The ground: grass in the open, forest floor under the trees, dirt
## paths, stone and mud by the water (from the first 3D trial).
const GROUND_SHADER := """
shader_type spatial;
render_mode specular_disabled;
uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D forest_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D path_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D stone_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D stone_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D mud_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D mud_nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float snow = 0.0;
uniform float snow_bright = 1.1;
// (the desert: paint.r the dunes' faces - 0 a lee slope's shade, 1 a windward slope's light - not paths)
uniform float dunes = 0.0;
// (the coast: the sea's depth (sea_tex - the sea surface's own) - each wave running up the sand
// and back (Surf's), a thin sheet of water with its foam; the sand wet where the water has been
// (wet_tex: SurfWetness - kept, drying), darker, cooler, gleaming a little: `sheen`)
uniform float coast = 0.0;
uniform sampler2D sea_tex : filter_linear, repeat_disable;
uniform vec4 sea_box;
uniform vec2 sea_range = vec2(-20.0, 620.0);
uniform sampler2D wet_tex : filter_linear, repeat_disable;
uniform vec4 wet_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 sand_dry : source_color = vec3(1.0);
uniform float wet_dark = 0.7;
uniform vec3 wet_tint : source_color = vec3(0.93, 0.97, 1.04);
uniform float sheen = 0.35;
uniform float sheet_sheen = 0.6;
uniform float sheet_deep = 46.0;
uniform vec3 sheet_tint : source_color = vec3(0.7, 0.85, 0.9);
uniform vec3 lamp_at = vec3(0.0);
uniform float lamp = 0.0;
varying vec4 paint;
varying vec3 gpos;
""" + Surf.GLSL + """
float vnoise(vec2 p) { return surf_noise(p); }
void vertex() { paint = COLOR; gpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = UV * 0.25;
	vec3 c = mix(texture(grass_tex, uv).rgb, texture(forest_tex, uv * 0.9).rgb, paint.a);
	vec3 n = mix(texture(grass_nrm, uv).rgb, texture(forest_nrm, uv * 0.9).rgb, paint.a);
	c = mix(c, texture(mud_tex, uv).rgb * 0.8, paint.b);
	n = mix(n, texture(mud_nrm, uv).rgb, paint.b);
	c = mix(c, texture(path_tex, uv * 1.2).rgb, paint.r * (1.0 - dunes));
	n = mix(n, texture(path_nrm, uv * 1.2).rgb, paint.r * (1.0 - dunes));
	c *= mix(1.0, mix(0.6, 1.14, paint.r), dunes);
	c = mix(c, texture(stone_tex, uv * 0.8).rgb * mix(0.6, 1.0, dunes), paint.g);
	n = mix(n, texture(stone_nrm, uv * 0.8).rgb, paint.g);
	// snow: the earth's detail kept faintly under it; the shore's mud and the stone paths icy
	float shade = dot(c, vec3(0.3, 0.5, 0.2));
	vec3 white = vec3(0.86, 0.9, 0.97) * (0.82 + 0.35 * shade);
	vec3 icy = vec3(0.55, 0.66, 0.76) * (0.8 + 0.4 * shade);
	vec3 sn = mix(white, icy, clamp(paint.b * 0.8 + paint.g * 0.5, 0.0, 1.0));
	c = mix(c, sn, snow * 0.92);
	float rough = mix(0.92, 0.8, snow);
	float gloss = 0.0;
	float smooth_k = 0.0;
	vec3 glow = vec3(0.0);
	if (coast > 0.5) {
		vec2 suv = (UV - sea_box.xy) / sea_box.zw;
		// (the sea's depth sampled smoothly - the water's edge with no corners)
		float shore = -mix(sea_range.x, sea_range.y, surf_smooth(sea_tex, suv));
		vec2 run_up = surf_run_up;
		// (the tide's line: weed and bits of shell left along the sand above where the waves reach -
		// broken, in clumps and strands)
		float tide = smoothstep(run_up.y + 4.0, run_up.y + 12.0, shore) * (1.0 - smoothstep(run_up.y + 22.0, run_up.y + 36.0, shore + 10.0 * sin(UV.x * 0.21 + UV.y * 0.17)));
		if (tide > 0.0) {
			float clump = smoothstep(0.5, 0.72, vnoise(UV * 0.9)) * smoothstep(0.35, 0.65, vnoise(UV * 1.9 + vec2(7.3, 2.1)));
			// (the wrack line: a few soft drifts of it, not a band of dark specks)
			c = mix(c, vec3(0.2, 0.18, 0.11), tide * clump * 0.4);
		}
		c *= sand_dry;
		if (shore < run_up.y * 1.3 + 30.0) {
			// the water here now (Surf's - the sea's and the wetness's own)
			float edge; float u; float wn; float reach;
			float cover = surf_at(UV, shore, edge, u, wn, reach);
			float in_px = edge - shore;
			float back = u < surf_up ? 0.0 : clamp((u - surf_up) / surf_back, 0.0, 1.0);
			float run = u < surf_up ? u / surf_up : 1.0;
			// --- the wet sand: the same sand, its grain and ripples kept - darker, a little cooler, less
			// rough, a quiet gleam; wet as far as the water has been (kept, drying), at once where it is
			// (the wetness picture read smoothly - no texel steps, no shimmer as it's redrawn: red the
			// sand's own wetness, slow to dry; green the film of water left on it, quick to run off)
			vec2 wuv = (UV - wet_rect.xy) / wet_rect.zw;
			vec2 kept2 = (wuv.x > 0.0 && wuv.y > 0.0 && wuv.x < 1.0 && wuv.y < 1.0) ? surf_smooth4(wet_tex, wuv).rg : vec2(shore < -surf_low ? 1.0 : 0.0, 0.0);
			float wet = max(kept2.x, cover);
			// (its edge soft and a little ragged - broad patches, no fine speckle)
			float rag = (vnoise(UV * 1.3) - 0.5) * 0.2 + (vnoise(UV * 3.1 + vec2(3.1, 7.7)) - 0.5) * 0.06;
			float damp = smoothstep(0.03, 0.8, wet + rag * (1.0 - cover));
			c = mix(c, c * wet_dark * wet_tint, damp);
			// (a broad, faint gleam - wet, not glazed: its grain mustn't catch the light in specks)
			rough = mix(0.92, mix(0.92, 0.6, sheen), damp);
			gloss = sheen * damp * 0.3;
			smooth_k = 0.3 * damp;
			// --- the sheet of water: clear - the sand seen through it, the sea's colour deepening behind
			// its front; thinner as it drains, the wet sand showing through again
			float deep = clamp(in_px / sheet_deep, 0.0, 1.0);
			float thick = cover * sqrt(deep) * (1.0 - 0.6 * back);
			c = mix(c, c * sheet_tint, thick * 0.8);
			// (the film of water: the sheet's over it now, or what it left as it drained - glassy, running
			// off over Surf.FILM_TIME: the gleam goes first, the dark of the wet sand much later)
			float sheet = cover * smoothstep(0.0, 16.0, in_px) * (1.0 - 0.35 * back);
			float film = max(sheet, kept2.y * 0.85);
			c = mix(c, c * sheet_tint, (film - sheet) * 0.25);
			rough = mix(rough, 0.42, film);
			gloss = mix(gloss, sheet_sheen, film);
			// (its surface the water's - smooth over the sand's grain, only its own ripples on it)
			smooth_k = max(smooth_k, film);
			// (its flow: up the beach as it runs up, down it as it drains - the sea's slope; fine
			// ripples carried with it, drawn out down the beach as it drains)
			// (laid along the map's way out to sea - the same everywhere, so no seams or shearing)
			vec2 upward = -surf_out;
			vec2 across = vec2(-upward.y, upward.x);
			// (how far up it the water has carried things this wave, 0..1 - as its edge goes, but the same
			// all through it: tied to the edge's own place, the patterns would smear where the next
			// stretch of the beach is a moment ahead or behind)
			// (patterns only ever at fixed scales of the world's place - a scale that changed from spot to
			// spot would smear them into streaks; the drawn-out look of the draining water is a second,
			// longer pattern blended in)
			float carried = u < surf_up ? 1.0 - (1.0 - run) * (1.0 - run) : max(1.0 - back * back, 0.0);
			float drain = smoothstep(0.0, 0.35, back);
			vec2 at = vec2(dot(UV, across), dot(UV, upward));
			vec2 rp1 = vec2(at.x * 1.5, at.y * 1.3 - carried * 0.6);
			vec2 rp2 = vec2(at.x * 1.5, at.y * 0.7 - carried * 0.35) + vec2(7.3, 2.9);
			float r0 = mix(vnoise(rp1), vnoise(rp2), drain);
			float rx = mix(vnoise(rp1 + vec2(0.25, 0.0)), vnoise(rp2 + vec2(0.25, 0.0)), drain);
			float rz = mix(vnoise(rp1 + vec2(0.0, 0.25)), vnoise(rp2 + vec2(0.0, 0.25)), drain);
			vec2 slope = (rx - r0) * across + (rz - r0) * upward;
			n = mix(n, vec3(0.5 - slope.x * 0.45, 0.5 - slope.y * 0.45, 1.0), sheet * 0.85);
			// (the film it leaves still and glassy - the sand's grain smoothed under it)
			n = mix(n, vec3(0.5, 0.5, 1.0), (film - sheet) * 0.6);
			// --- its foam: the bore's front as it runs up - thick here and thin there, gaps in it, threads
			// trailing back from it; carried up with the water, stretching and breaking up as it slows;
			// as the water drains a little of it is drawn back down with it, thinning and melting away
			float along = at.x;
			vec2 q = vec2(along * 3.6, at.y * 6.0 - carried * 2.4) + vec2(wn * 3.7, 0.0);
			vec2 q_back = vec2(along * 3.6, at.y * 2.6 - carried * 1.2) + vec2(wn * 3.7 + 11.0, 0.0);
			// (the bore's front: a broken line of it right at the edge, thicker and thinner along it,
			// lace behind - fresh as it comes, older and thinner as it slows; none once it turns back)
			float thick_f = mix(13.0, 4.0, run) * (0.5 + 0.9 * vnoise(vec2(along * 1.2, wn * 5.3)));
			float lace_f = surf_lace(q, run * 0.6);
			float lip = (1.0 - smoothstep(0.0, mix(3.5, 1.5, run), in_px)) * smoothstep(-1.0, 0.4, in_px)
				* smoothstep(0.3 + 0.3 * run, 0.6 + 0.25 * run, surf_noise(vec2(along * 2.3, wn * 1.9)));
			float body_f = (1.0 - smoothstep(0.0, thick_f, in_px)) * smoothstep(-1.0, 0.6, in_px) * lace_f;
			float front = max(lip * 0.6 * (1.0 - 0.5 * run), body_f) * (1.0 - smoothstep(0.0, 0.15, back));
			// (behind it: threads of it carried up with the water; as it drains, a little drawn back down
			// with it, longer and thinner, melting away)
			float band = u < surf_up ? cover * (1.0 - smoothstep(3.0, 16.0 + 14.0 * run, in_px))
				: cover * smoothstep(-2.0, 4.0, in_px) * (1.0 - smoothstep(6.0, 28.0, in_px));
			float lace = u < surf_up ? surf_lace(q + vec2(3.3, 0.0), 0.35 + 0.5 * run) : surf_lace(q_back, 0.5 + 0.5 * back);
			float trail = band * lace * (u < surf_up ? smoothstep(0.0, 0.3, run) : (1.0 - smoothstep(0.05, 0.6, back)) * 0.6);
			float foam = clamp(max(front, trail * 0.8) * surf_foam, 0.0, 1.0);
			c = mix(c, vec3(0.72, 0.77, 0.78), foam * 0.75);
			rough = mix(rough, 0.6, foam);
			gloss = mix(gloss, 0.1, foam);
			vec3 tl = lamp_at - gpos;
			float near = lamp * exp(-dot(tl.xz, tl.xz) / 70.0);
			glow = vec3(1.0, 0.76, 0.42) * near * film * 0.04 + vec3(0.7, 0.8, 0.85) * foam * (0.01 + 0.04 * near);
		}
	}
	ALBEDO = c * mix(0.85, snow_bright, snow);
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = mix(1.2, 0.5, snow) * (1.0 - 0.6 * smooth_k);
	ROUGHNESS = rough;
	SPECULAR = gloss;
	EMISSION = glow;
}
"""


## The left hand set straight on along the forearm, as it lies at rest
## (blended by `influence`).
## The hands turned to close on the rod (RunView3D._aim_rod works out how - `right`, `left`, in
## the skeleton's space - by `right_w`, `left_w`): after the arms have brought the wrists to it.
class GripHands extends SkeletonModifier3D:
	var right := Basis.IDENTITY
	var left := Basis.IDENTITY
	var right_w := 0.0
	var left_w := 0.0
	var _r := -1
	var _l := -1
	## Each hand's finger joints as Idle holds them - the loose fist the hold was measured in
	## (CharacterArt's grip: the hole it leaves is where the rod goes): [bone, its turn].
	var _curl := {"r": [], "l": []}

	func fingers(rig: CharacterRig) -> void:
		if rig.anim == null or not rig.anim.has_animation("Idle"):
			return
		var a := rig.anim.get_animation("Idle")
		var sk := rig.skeleton
		for ti in a.get_track_count():
			if a.track_get_type(ti) != Animation.TYPE_ROTATION_3D:
				continue
			var n := str(a.track_get_path(ti)).get_slice(":", 1)
			if not (n.begins_with("index") or n.begins_with("middle") or n.begins_with("ring")
					or n.begins_with("pinky") or n.begins_with("thumb")):
				continue
			var bone := sk.find_bone(n)
			if bone >= 0 and (n.ends_with("_r") or n.ends_with("_l")):
				_curl[n.right(1)].append([bone, a.rotation_track_interpolate(ti, 0.0)])

	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if _r < 0:
			_r = sk.find_bone("hand_r")
			_l = sk.find_bone("hand_l")
		for side in [["r", right_w], ["l", left_w]]:
			var cw := clampf(side[1], 0.0, 1.0)
			if cw <= 0.001:
				continue
			for c in _curl[side[0]]:
				var closed: Quaternion = c[1]
				sk.set_bone_pose_rotation(c[0], closed if cw >= 0.999 else sk.get_bone_pose_rotation(c[0]).slerp(closed, cw))
		for hand in [[_r, right, right_w], [_l, left, left_w]]:
			var bone: int = hand[0]
			var w: float = hand[2]
			if bone < 0 or w <= 0.001:
				continue
			var now := sk.get_bone_global_pose(bone)
			var size := now.basis.get_scale()
			var turned := now.basis.orthonormalized().slerp((hand[1] as Basis).orthonormalized(), clampf(w, 0.0, 1.0))
			sk.set_bone_global_pose(bone, Transform3D(turned.scaled(size), now.origin))


class StraightWrist extends SkeletonModifier3D:
	var _bone := -1

	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if _bone < 0:
			_bone = sk.find_bone("hand_l")
			if _bone < 0:
				return
		sk.set_bone_pose_rotation(_bone, sk.get_bone_rest(_bone).basis.get_rotation_quaternion())
