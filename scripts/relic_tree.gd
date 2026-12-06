class_name RelicTree
extends Node2D

## User request (12/6: "我打算製作一種植物 文物樹，找到他並採集才有機會獲得報紙文物"): the 文物樹 - an old tree that
## grew where people left things behind, the land of the time-domain keeping their shape: papers caught in its roots
## and its hollow. Searched (Player.interaction's 採集, once a run), it may hold one of the branch's paper records -
## paper, papyrus, parchment, slips (Campaign.relics_for_run: RELIC_CHANCE) - or only fallen leaves. A solid trunk
## like any tree's. Its look is ours to stand in (RunView3D._relic_tree) until the user's own model comes.

## The trunk's base (px: the 3D stand-in's roots, RunView3D.RELIC_KIND at RELIC_SCALE, about 0.5 m round - the
## solid no wider than what's seen) and how near (px from its middle) it's searched from.
const TRUNK := 14.0
const REACH := TRUNK + 30.0

## The record it holds ("" none - only leaves); whether it's been searched this run.
var news_id := ""
var searched := false


static func make(id: String) -> RelicTree:
	var t := RelicTree.new()
	t.news_id = id
	return t


func _ready() -> void:
	add_to_group("relic_trees")
	add_to_group("solids")
	var body := StaticBody2D.new()
	body.name = "TrunkBody"
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = TRUNK
	shape.shape = circle
	body.add_child(shape)
	add_child(body)


func solids() -> Array:
	return [[global_position, Vector2(TRUNK, TRUNK)]]


func title() -> String:
	return "文物樹"


## Searched: what it held ("" nothing).
func search() -> String:
	searched = true
	return news_id
