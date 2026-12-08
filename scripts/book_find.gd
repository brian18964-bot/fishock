class_name BookFind
extends Node2D

## User request (12/8, "5A": the books only in the human world, kept on a shelf at the camp): one of the classics
## (Books) left lying by a house's wall on a branch of chapters 7-12 - the branch's next one not yet found
## (Campaign.book_for_run). Walked up to, picked up (撿起): the camp's for good (Profile.find_book), kept whatever
## becomes of the night, as the records are. Small and lying flat, it's found by going round the houses with the
## lamp - not shown the way to (RunView3D draws it, a faint glint off its pages).

## How near (px from its middle) it's picked up from.
const REACH := 40.0

var book_id := ""
var taken := false


static func make(id: String) -> BookFind:
	var b := BookFind.new()
	b.book_id = id
	b.name = "Book_" + id
	return b


func _ready() -> void:
	add_to_group("book_finds")


func title() -> String:
	return "舊書"


## Picked up: its book.
func take() -> String:
	taken = true
	return book_id
