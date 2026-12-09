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

## User request (12/9: "現實中烏鴉很愛叫，我們就把它設計成很聒噪的角色...平常單只是靠近也可以觸發他說話(內容可以天花亂墜)"):
## a chatterbox. The traveller within CHAT_RANGE, it says something (RavenLines.CHATTER) over its head with a caw, and
## again every CHAT_GAP s while they stay; nothing while its window's open. Each line shown a while by its length
## (SAY_HOLD: s, and s a character, at most). (Mine for now, all of them; the user can change them.)
const CHAT_RANGE := 110.0
const CHAT_GAP := 7.0
const SAY_HOLD := Vector3(1.6, 0.11, 4.5)
## (its words' colour over its head - a pale gold, the shine it collects - and at most how many characters a line
## there; its caw's loudness, dB, and pitch spread)
const SAY_TINT := Color(1.0, 0.92, 0.66)
const SAY_WRAP := 12
const CAW_DB := -5.0
const CAW_PITCH := Vector2(0.92, 1.1)

## The record it holds; whether it's been traded this night; whether its window's open now.
var news_id := ""
var traded := false
var trading := false
## What it said last; how much longer it's talking (its talking clip, RunView3D); till it may speak again (s).
var said := ""
var talk_left := 0.0
var _chat_wait := 0.0
## Its own dice (who it is and where - drawing from the game's would change every roll after it) and, for each list
## of lines, the ones not said yet, in the order they'll come.
var _rng := RandomNumberGenerator.new()
var _left := {}

signal spoke(line: String)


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
	_rng.seed = hash(news_id + str(global_position.round()))


func _process(delta: float) -> void:
	talk_left = maxf(talk_left - delta, 0.0)
	_chat_wait = maxf(_chat_wait - delta, 0.0)
	if trading or _chat_wait > 0.0:
		return
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p != null and global_position.distance_to(p.global_position) <= CHAT_RANGE:
		chatter()


## Something said, because the traveller's near.
func chatter() -> void:
	say(line("chatter"))


## The next line of a list (RavenLines.pool): its lines shuffled and said in turn, and shuffled again once all are -
## never the one just said first.
func line(kind: String) -> String:
	var all := RavenLines.pool(kind)
	if all.is_empty():
		return ""
	var left: Array = _left.get(kind, [])
	if left.is_empty():
		left = all.duplicate()
		for i in range(left.size() - 1, 0, -1):
			var j := _rng.randi_range(0, i)
			var keep = left[i]
			left[i] = left[j]
			left[j] = keep
		if left.size() > 1 and str(left[0]) == said:
			left.push_back(left.pop_front())
		_left[kind] = left
	return str(left.pop_front())


## `text` said over its head, a caw with it (the window's lines - `bubble` false - are in the window).
func say(text: String, bubble := true) -> void:
	if text == "":
		return
	said = text
	talk_left = minf(SAY_HOLD.x + SAY_HOLD.y * text.length(), SAY_HOLD.z)
	_chat_wait = CHAT_GAP
	spoke.emit(text)
	Sfx.play_at_pitch("caw", global_position, CAW_DB, _rng.randf_range(CAW_PITCH.x, CAW_PITCH.y))
	if bubble and RunView3D.active != null and is_instance_valid(RunView3D.active):
		RunView3D.active.creature_say(self, text, SAY_TINT, talk_left, SAY_WRAP)


## Quiet a while (the window just closed after a trade: its say was in the window).
func hush() -> void:
	_chat_wait = CHAT_GAP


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
