class_name VineStone
extends Node2D

## User request (12/6: "石碑會被文物藤纏住，必須用刀具劈開才能看見石碑"): a carved record - a stone (石碑) standing
## half sunk, or a clay tablet (泥板) on the ground - grown over with 文物藤, the words under it unseen. With a blade
## in the off hand (獵刀, 手斧, 開山刀 - Player.BLADES) it's cut open (劈開); then the stone's words are taken down
## (拓印), the tablet picked up (撿起) - the camp's for good (Profile.find_news). Without one, seen but not to be
## opened. Its look is ours to stand in (RunView3D._vine_stone) until the user's own model comes.

## Its base (px): a stone's, a tablet's; how near (px from its middle) it's worked from.
const STONE_BASE := 16.0
const TABLET_BASE := 10.0
const REACH := 46.0

var news_id := ""
## A standing stone (石碑), not a clay tablet.
var stele := true
var cut := false
var taken := false


static func make(id: String) -> VineStone:
	var v := VineStone.new()
	v.news_id = id
	v.stele = str(Newspapers.find(id).get("medium", "石碑")) == "石碑"
	return v


func _ready() -> void:
	add_to_group("vine_stones")
	add_to_group("solids")
	var body := StaticBody2D.new()
	body.name = "StoneBody"
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = base()
	shape.shape = circle
	body.add_child(shape)
	add_child(body)


func base() -> float:
	return STONE_BASE if stele else TABLET_BASE


func solids() -> Array:
	return [] if taken and not stele else [[global_position, Vector2(base(), base())]]


func title() -> String:
	if not cut:
		return "文物藤"
	return "石碑" if stele else "泥板"


## The vines cut off: the words seen.
func cut_open() -> void:
	cut = true


## Taken down (a stone: it stays, read) or picked up (a tablet: gone): its record.
func take() -> String:
	taken = true
	if not stele:
		remove_from_group("solids")
		var body := get_node_or_null("StoneBody")
		if body != null:
			body.queue_free()
	return news_id
