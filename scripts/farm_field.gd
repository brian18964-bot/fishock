class_name FarmField
extends Node2D

## User request (the countryside): a field - ploughed ("plough"), its stubble after the harvest with
## round bales lying on it ("stubble"), or in rows of pumpkins ("pumpkin") or leafy greens
## ("greens"); (the English village) a pasture walled in, its grass the meadow's ("pasture"); (user request,
## 12/7 - the human world's summer and autumn) rice in a paddy ("rice") or grain ("grain") still standing,
## green in summer, ripe gold in autumn (MapGenerator.current_season - FarmBuild.crops).
## Nothing solid: walked across freely (only its fences and bales are in the way). This is its place
## (`rect`, px, square to the map); RunView3D paints its ground and grows its rows (FarmBuild).

const CROPS := ["plough", "stubble", "pumpkin", "greens", "pasture", "rice", "grain"]

var rect := Rect2()
var crop := "plough"
var seed_value := 0
## User request (the walls with a purpose - the Japanese rice fields): bounded by low earth ridges (畦)
## round it (FarmBuild.ridges) - walked over.
var ridged := false


func _ready() -> void:
	add_to_group("farm_fields")
