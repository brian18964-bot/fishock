class_name NewsFind
extends Node2D

## User request (12/6, "開始執行" - docs/MAIN_STORY_OUTLINE.md): a written record lying on the map - a folded
## paper, a clay tablet, a stone, a bundle of slips (Newspapers.model, shown by RunView3D) - where the branch's
## country had it happen (Newspapers.in_branch; MapGenerator._place_news lays it). The player standing by it is
## offered 撿起 (Player.interaction()); picked up, it's the camp's for good (Profile.find_news) - read there, in
## the 剪報冊 (ClippingBook), not on the run.

const PICK_RANGE := 34.0

var news_id := ""
## One of the story's 40 (Newspapers.is_core): laid near the way between the camp corner, the altar and the stone.
var core := false


static func make(id: String) -> NewsFind:
	var n := NewsFind.new()
	n.news_id = id
	n.core = Newspapers.is_core(id)
	n.name = "News_" + id
	return n


func _ready() -> void:
	add_to_group("news_finds")


## What the prompt calls it.
func title() -> String:
	return "舊紀錄"


func pick_up() -> String:
	remove_from_group("news_finds")
	queue_free()
	return news_id
