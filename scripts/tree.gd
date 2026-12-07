class_name MapTree
extends Node2D

## A pine of the lakeside forest (user decision: the game is 3D now -
## RunView3D shows it as a pine model, CampModel's; this is its place, its
## trunk's solid base and what a chop does, no picture). Which pine and how
## big are picked here, so the trunk's base is as wide as the model's
## (user request: nothing walks into anything). Only the pines whose
## lowest branches clear the character's head (KINDS).

## The pines (CampModel.tree_mesh) and their trunks' radius at the ground
## (m, at scale 1 - the root flare); the size range.
const KINDS := {"pine_b": 0.8, "pine_c": 0.94,
	"autumn_a": 0.47, "autumn_b": 0.49, "autumn_c": 0.47, "autumn_d": 0.42, "dead_a": 1.05, "dead_b": 1.41,
	"dead_c": 0.57, "dead_d": 0.67, "dead_e": 0.57,
	"palm_a": 0.47, "palm_b": 0.47, "palm_c": 0.47, "palm_d": 0.65,
	"coco_a": 0.42, "coco_b": 0.49, "coco_c": 0.37,
	"willow_a": 0.45, "willow_b": 0.42, "cherry_a": 0.32, "maple_a": 0.36, "gmaple_a": 0.36, "birch_a": 0.3,
	"fmaple_a": 0.4, "rmaple_a": 0.37, "rmaple_b": 0.37}
const SCALE := Vector2(0.78, 1.0)
## (pine_b's lowest branches are at 2.87 m: not under 0.9, so they clear
## the big ghost's 2.3 m; dead_b's at 2.39 m: not under 1.0; dead_d's 2.14 m: not under 1.1)
const SCALE_OF := {"pine_b": Vector2(0.9, 1.0), "pine_c": Vector2(0.78, 1.0),
	"autumn_a": Vector2(0.85, 1.05), "autumn_b": Vector2(0.85, 1.05), "autumn_c": Vector2(0.85, 1.0),
	"autumn_d": Vector2(0.8, 0.95), "dead_a": Vector2(0.85, 1.0), "dead_b": Vector2(1.0, 1.1),
	"dead_c": Vector2(0.85, 1.0), "dead_d": Vector2(1.1, 1.2), "dead_e": Vector2(0.85, 1.05),
	"palm_a": Vector2(0.85, 1.05), "palm_b": Vector2(0.9, 1.1), "palm_c": Vector2(0.8, 1.0), "palm_d": Vector2(0.9, 1.05),
	"coco_a": Vector2(0.85, 1.1), "coco_b": Vector2(0.85, 1.05), "coco_c": Vector2(0.9, 1.1),
	"willow_a": Vector2(0.85, 1.0), "willow_b": Vector2(0.9, 1.05), "cherry_a": Vector2(0.85, 1.05),
	"maple_a": Vector2(0.85, 1.05), "gmaple_a": Vector2(0.85, 1.05), "birch_a": Vector2(0.85, 1.0),
	# (rmaple_b's lowest leaves at 2.45 m: not under 0.95, so they clear the big ghost's 2.3 m)
	"fmaple_a": Vector2(0.85, 1.05), "rmaple_a": Vector2(0.85, 1.05), "rmaple_b": Vector2(0.95, 1.1)}
## Its branches' reach (m, at scale 1).
const CANOPY := {"pine_b": 3.44, "pine_c": 3.26,
	"autumn_a": 4.54, "autumn_b": 3.98, "autumn_c": 4.39, "autumn_d": 5.84, "dead_a": 2.47, "dead_b": 2.85,
	"dead_c": 4.1, "dead_d": 4.2, "dead_e": 3.78,
	"palm_a": 4.44, "palm_b": 5.42, "palm_c": 5.08, "palm_d": 5.0,
	"coco_a": 3.58, "coco_b": 2.69, "coco_c": 3.62,
	"willow_a": 3.9, "willow_b": 3.5, "cherry_a": 4.3, "maple_a": 3.7, "gmaple_a": 3.4, "birch_a": 4.3,
	"fmaple_a": 2.4, "rmaple_a": 2.8, "rmaple_b": 2.9}
## User request (the autumn map - bare, dead trees, few with their last leaves): its own trees
## (tools/make_autumn_trees.py; the camp's two dead ones and, user request, three more made from
## them - tools/make_dead_variants.py, two with the autumn trees' leaves), the bare ones likelier.
## A map style not here has the pines; one in SEASON_KINDS grows those instead (the human world's six since
## 12/7 - what they grew before is kept here).
const THEME_KINDS := {
	"autumn": ["autumn_a", "autumn_b", "autumn_b", "autumn_c", "autumn_d", "dead_a", "dead_b", "dead_c", "dead_c",
		"dead_d", "dead_e"],
	# User request (the desert: an oasis, its palms thick along the pool - "make the plants
	# yourself"): date palms (tools/make_desert_plants.py - three single, one with two trunks; the
	# lowest fronds over the big ghost's head: palm_d's at 2.79 m, not under 0.9) by the water.
	"desert": ["palm_a", "palm_a", "palm_b", "palm_c", "palm_d"],
	# User request (the sandy beach - its plants from the user's uploads, made ours by
	# tools/make_coast_plants.py): coconut palms, leaning their own ways.
	"coast": ["coco_a", "coco_b", "coco_c"],
	# User request (the ruined human world - the city): trees breaking through the empty city - bare
	# and dying most, one still in leaf now and then, a pine.
	"city": ["dead_c", "dead_d", "dead_e", "dead_c", "autumn_a", "pine_c"],
	# User request (the human world's countryside - an ordinary place): harvest time - the trees by
	# the fields and the ponds turning, pines among them (the orchard's fruit trees are the farm's own:
	# StreetProp "fruit").
	# User request ("歐洲田野"): the user's European field maples made ours (tools/make_village_trees.py)
	# - one in summer leaf, two turning red and gold - by the fields here and in the English village.
	# User report ("風格地圖的樹種不要混用"): harvest time all through (the chapter's own words, "正是秋收") -
	# the field maples turning red and gold, not the one in summer leaf among them.
	"countryside": ["autumn_a", "autumn_b", "autumn_c", "autumn_d", "pine_b", "pine_c", "pine_b",
		"rmaple_a", "rmaple_b"],
	# User request (the human world's other villages): the Japanese village's black pines and maples
	# turning; the English village's oaks turning and a few pines.
	# User request ("補強日式"): the user's tree pack made ours (tools/make_village_trees.py) - its red
	# maples and a cherry among the black pines.
	"japan": ["pine_b", "pine_c", "maple_a", "maple_a", "cherry_a", "autumn_c"],
	"england": ["autumn_a", "autumn_b", "autumn_c", "autumn_d", "pine_b", "pine_c", "birch_a",
		"fmaple_a", "rmaple_a", "rmaple_b"],
	# User request ("中國風第 11 章"): the Chinese village's willows - by the water (MapGenerator's
	# "oasis_trees", as the desert's palms); OPEN_KINDS its trees away from it.
	"china": ["willow_a", "willow_b"],
	# User request ("換成土屋主題"): the adobe village's date palms by the water (the desert's own).
	"adobe": ["palm_a", "palm_b", "palm_c", "palm_d"],
}
## User report ("風格地圖的樹種不要混用...人類系列是用建築物來區分風格，這時候就可以用樹的種類來豐富季節或是區域
##特色"): a style's trees by season where its trees tell one - a level's its own (its rules' "season"), a
## free night's at random (MapGenerator.current_season) - so a map never has spring's cherry blossom by
## autumn's red maples, or a summer field maple among oaks turned for autumn. (The rest: THEME_KINDS.)
const SEASON_KINDS := {
	"japan": {
		"spring": ["cherry_a", "cherry_a", "gmaple_a", "pine_b", "pine_c"],
		"summer": ["gmaple_a", "gmaple_a", "pine_b", "pine_c", "pine_b"],
		"autumn": ["maple_a", "maple_a", "maple_a", "pine_b", "pine_c"]},
	"england": {
		"summer": ["fmaple_a", "fmaple_a", "birch_a", "pine_b", "pine_c"],
		"autumn": ["autumn_a", "autumn_b", "autumn_c", "autumn_d", "rmaple_a", "rmaple_b", "birch_a", "pine_b"]},
	# User request (12/7: "天然風景是用氣候區分，但是人類風景是用佈景區分，所以在後面六種人類地圖可以加入秋夏之分，
	# 讓每次載進去變化性高一些"): every one of the human world's six in summer or in autumn, at random each time
	# its map is made. The countryside in summer leaf (the field maples green, birch, pines) or at harvest
	# time (its turning trees, the field maples red and gold); the Chinese town's willows by the water
	# either way (its trees away from it, SEASON_OPEN, green maples or red); the adobe village's palms by
	# the water either way (SEASON_OPEN); the emptied city overgrown in summer - green trees breaking
	# through among the dead - or bare and dying in autumn as it was. (Mine for now, to change.)
	# (measured, 12/7: a field maple's 5,800 triangles and a birch's 7,500 against a dead tree's or a pine's
	# 1,600 and a turning tree's 800 - the summer lists keep the green ones few enough that a summer map
	# draws about what an autumn one does: the city's one green maple among the pines and the bare dead
	# ones - not dead_d or dead_e, whose last leaves are autumn's - the countryside's two among the pines)
	"countryside": {
		"summer": ["fmaple_a", "fmaple_a", "birch_a", "pine_b", "pine_c", "pine_b", "pine_c"],
		"autumn": ["autumn_a", "autumn_b", "autumn_c", "autumn_d", "pine_b", "pine_c", "pine_b", "rmaple_a", "rmaple_b"]},
	"china": {"summer": ["willow_a", "willow_b"], "autumn": ["willow_a", "willow_b"]},
	"adobe": {"summer": ["palm_a", "palm_b", "palm_c", "palm_d"], "autumn": ["palm_a", "palm_b", "palm_c", "palm_d"]},
	"city": {
		"summer": ["fmaple_a", "dead_c", "pine_c", "dead_a", "pine_c", "dead_c"],
		"autumn": ["dead_c", "dead_d", "dead_e", "dead_c", "autumn_a", "pine_c"]},
}
## (user request, 12/7) A style's trees away from its water by season (OPEN_KINDS the year round else): the
## Chinese town's green maples and pines in summer, its red maples in autumn; the adobe village's palms out in
## the fields in summer, the dry season's dead trees among them in autumn.
const SEASON_OPEN := {
	"china": {"summer": ["gmaple_a", "pine_b", "gmaple_a", "pine_c"], "autumn": ["maple_a", "pine_b", "maple_a", "pine_c"]},
	"adobe": {"summer": ["palm_b", "palm_c", "palm_a", "palm_b"], "autumn": ["dead_c", "palm_b", "dead_a", "palm_c"]},
}
## A style whose THEME_KINDS grow by the water ("oasis_trees"): its trees out away from it, and along
## the map's edge (RunView3D) - the desert's dead trees, the Chinese village's green maples and pines.
const OPEN_KINDS := {"china": ["gmaple_a", "pine_b", "gmaple_a", "pine_c"], "adobe": ["dead_c", "palm_b", "dead_a", "palm_c"]}
## The desert's trees out on the dunes, away from the water (MapGenerator._place_tree): dead ones,
## bare (dead_d and dead_e keep a few autumn leaves - the autumn wood's, not the sand's).
const DESERT_OPEN := ["dead_c", "dead_a"]
const PINES := ["pine_b", "pine_c"]
const PX := 27.108

var kind := "pine_b"
var tree_scale := 0.9
## The trunk's base (px).
var trunk_radius := 20.0
## Kind and size already chosen (map_generator picks them first, to space
## the trees by their branches).
var picked := false


## User request (the hatchet and the machete): chopped once a run (see
## chop()).
var chopped := false
## What a chop turns up, by the weapon's chop power (Profile.WEAPONS):
## [black spider, bait].
const CHOP_ODDS := {1: [0.22, 0.3], 2: [0.28, 0.45]}
const CHOP_BAIT := ["蟲子", "蟲子", "蚯蚓"]


func _ready() -> void:
	add_to_group("trees")
	add_to_group("solids")
	if not picked:
		pick(absi(hash(name + str(global_position))))
	trunk_radius = float(KINDS[kind]) * tree_scale * PX
	var trunk := CircleShape2D.new()
	trunk.radius = trunk_radius
	$TrunkBody.position = Vector2.ZERO
	$TrunkBody/CollisionShape2D.shape = trunk
	for n in [$TrunkBody/LightOccluder2D, $Canopy/Visual]:
		n.queue_free()


## The trees a map style grows (the pines, but for THEME_KINDS's) - in its season, if its trees tell
## one (SEASON_KINDS; `season` "" - the map's own, MapGenerator.current_season).
static func kinds_for(theme: String, season := "") -> Array:
	if SEASON_KINDS.has(theme):
		var by: Dictionary = SEASON_KINDS[theme]
		var s := season if season != "" else MapGenerator.current_season
		return by.get(s, by.values()[0])
	return THEME_KINDS.get(theme, PINES)


## The seasons a style's trees may be in ([] - one look the year round).
static func seasons_of(theme: String) -> Array:
	return (SEASON_KINDS[theme] as Dictionary).keys() if SEASON_KINDS.has(theme) else []


## A style's trees away from the water, if its own grow by it (the desert's dead ones by default) - in its
## season if they tell one (SEASON_OPEN; `season` "" - the map's own).
static func open_for(theme: String, season := "") -> Array:
	if SEASON_OPEN.has(theme):
		var by: Dictionary = SEASON_OPEN[theme]
		return by.get(season if season != "" else MapGenerator.current_season, by.values()[0])
	return OPEN_KINDS.get(theme, DESERT_OPEN)


## Which tree and how big (from `roll`, any number) - one of this map's (kinds_for).
func pick(roll: int) -> void:
	pick_from(roll, kinds_for(MapGenerator.current_theme))


## Which tree of `kinds` and how big (from `roll`).
func pick_from(roll: int, kinds: Array) -> void:
	kind = kinds[roll % kinds.size()]
	var lo: Vector2 = SCALE_OF.get(kind, SCALE)
	tree_scale = lo.x + (lo.y - lo.x) * float((roll / 7) % 1000) / 999.0
	picked = true


## How far its branches reach (px) - for spacing them (no two trees'
## branches through each other; none over the fishing bank).
static func canopy_of(which: String, s: float) -> float:
	return float(CANOPY.get(which, 3.44)) * s * PX


func canopy() -> float:
	return canopy_of(kind, tree_scale)


func solids() -> Array:
	return [[global_position, Vector2(trunk_radius, trunk_radius)]]


## A chop (Player._chop_tree): the tree shudders and says what fell out -
## {"spider": true}, {"found": true, "flavor": ...} or {"found": false}.
## A chop landed (from where - RunView3D shakes the tree's model away from it).
signal chopped_by(from: Vector2)


func chop(_from: Vector2, power: int) -> Dictionary:
	chopped = true
	chopped_by.emit(_from)
	Sfx.play_at("chop", global_position, -2.0)
	var canopy: Node2D = $Canopy
	var t := create_tween()
	for a in [0.05, -0.04, 0.025, -0.012, 0.0]:
		t.tween_property(canopy, "rotation", a, 0.09).set_trans(Tween.TRANS_SINE)
	var odds: Array = CHOP_ODDS.get(clampi(power, 1, 2))
	if randf() < float(odds[0]):
		return {"found": false, "spider": true}
	if randf() < float(odds[1]):
		return {"found": true, "flavor": CHOP_BAIT.pick_random()}
	return {"found": false}
