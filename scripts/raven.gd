class_name Raven
extends Node2D

## User request (12/9: "烏鴉會是進入遊戲後隨機出現的角色，用來取代文物樹，文物出現在樹中不好解釋，但是有隻聰明的烏鴉會在人類
## 時期就經常翻垃圾找食物的動物來說，他習慣去收集人類文物比較解釋的通"): the clever crow who gathers what the humans left - in
## place of the 文物樹. Now and then on a night (Campaign.raven_chance: user's, 20 % in chapters 1-6, 30 % in 7-12) it's
## somewhere on the map with one of the branch's paper records (Campaign.relics_for_run), and trades it (Player's 交換,
## RavenTrade) - user's terms: "用漁獲跟他換(價值必須大於10)、祭壇給的魚骨頭(必須是完整的，不分大小)、用高額金幣直接買
## (500以上)": a fish from the bag worth more than RAVEN_FISH_MIN, a whole fish bone from the altar of any size (not a
## broken one, nor a glowing one - those aren't plain bones), or RAVEN_GOLD gold. One trade a night; then it has
## nothing more to give. Its model the user's (RunView3D.CREATURE_MODEL "raven": characters/raven.glb); a small solid
## where it stands.

## (px: its feet's room, a solid; how near it's traded with from)
const BODY := 12.0
const REACH := BODY + 34.0

## The record it holds; whether it's been traded this night; whether its window's open now.
var news_id := ""
var traded := false
var trading := false


static func make(id: String) -> Raven:
	var r := Raven.new()
	r.news_id = id
	return r


func _ready() -> void:
	add_to_group("ravens")
	add_to_group("solids")
	var body := StaticBody2D.new()
	body.name = "FeetBody"
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = BODY
	shape.shape = circle
	body.add_child(shape)
	add_child(body)


func solids() -> Array:
	return [[global_position, Vector2(BODY, BODY)]]


func title() -> String:
	return "烏鴉"


## A fish it takes: not rotten, not locked, worth more than RAVEN_FISH_MIN now (FishLife.worth - what it'd sell for).
static func fish_ok(f: Dictionary) -> bool:
	return not bool(f.get("rotten", false)) and not Locks.fish(f) and FishLife.worth(f) > Campaign.RAVEN_FISH_MIN


## A bone it takes: one of the altar's whole skeletons, any size (Bones "whole").
static func bone_ok(id: String) -> bool:
	var p := Bones.parts(id)
	return not Bones.is_glow(id) and not p.is_empty() and str(p[0]) == "whole"


## The bag's fish it would take (their indices in GameState.carried_fish).
func fish_offers() -> Array:
	var out := []
	for i in GameState.carried_fish.size():
		if fish_ok(GameState.carried_fish[i]):
			out.append(i)
	return out


## The bag's whole bones it would take (their indices in Profile.bag; a locked stack not).
func bone_offers() -> Array:
	var out := []
	for i in Profile.bag.size():
		if bone_ok(str(Profile.bag[i].id)) and not Locks.bag(i):
			out.append(i)
	return out


func gold_ok() -> bool:
	return Profile.gold >= Campaign.RAVEN_GOLD


## The trades: what's given goes, the record's the traveller's (the camp's, kept whatever becomes of the night, as
## every record is). False when it can't be (already traded, or not something it takes).
func trade_fish(index: int) -> bool:
	if traded or not index in fish_offers():
		return false
	GameState.carried_fish.remove_at(index)
	GameState.inventory_updated.emit(GameState.carried_fish)
	return _give()


func trade_bone(bag_index: int) -> bool:
	if traded or not bag_index in bone_offers():
		return false
	var e: Dictionary = Profile.bag[bag_index]
	e.count = int(e.count) - 1
	if int(e.count) <= 0:
		Profile.bag.remove_at(bag_index)
	Profile._changed()
	return _give()


func trade_gold() -> bool:
	if traded or not gold_ok():
		return false
	Profile.gold -= Campaign.RAVEN_GOLD
	Profile.gold_updated.emit(Profile.gold)
	Profile._changed()
	return _give()


func _give() -> bool:
	traded = true
	if news_id != "":
		Profile.find_news(news_id)
		Campaign.stat("news_found")
	Campaign.stat("raven_trades")
	return true
