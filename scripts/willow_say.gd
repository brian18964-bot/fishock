class_name WillowSay
extends Control

## User request (12/8, "7A"): Willow's words at the camp (StoryLines) - in the box her words have on the
## maps (CampaignHud._draw_box: the dark box, the gold rim, her medallion with her name), low over the camp.
## A tap on it (or Space, Enter) says the next line; after the last it fades and `finished` is sent.
## It holds nothing else up: there's no shade over the camp, and its things are still tapped round it.

signal finished

const W := 580.0
const PAD := 12.0
const MEDAL := 44.0
const SIZE := 17
## How far its bottom stands off the screen's - over the camp's bottom buttons (出發夜釣).
const BOTTOM := 92.0
const FADE := 0.35

var lines: Array = []
var at := 0
var _t := 0.0
var _closing := false


## Opens it on `parent` (a full-screen Control) saying `words` ([speaker, line]s).
static func open(parent: Control, words: Array) -> WillowSay:
	var say := WillowSay.new()
	say.name = "WillowSay"
	say.lines = words.duplicate()
	parent.add_child(say)
	return say


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	_layout()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, FADE)


## The line said now.
func current() -> String:
	return str(lines[at][1]) if at < lines.size() else ""


func speaker() -> String:
	return str(lines[at][0]) if at < lines.size() else ""


## The next line - or, after the last, gone.
func advance() -> void:
	if _closing:
		return
	at += 1
	if at >= lines.size():
		_closing = true
		at = lines.size() - 1
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, FADE)
		tw.tween_callback(func():
			finished.emit()
			queue_free())
		return
	Sfx.play("ui_click", -10.0)
	_layout()
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
			or (e is InputEventScreenTouch and e.pressed):
		accept_event()
		advance()


func _unhandled_key_input(e: InputEvent) -> void:
	var k := e as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		advance()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## As tall as the line wraps to.
func _layout() -> void:
	var font := UiKit.font()
	var width := W - PAD * 2.0 - MEDAL - 12.0
	var lh := font.get_height(SIZE)
	var n := clampi(roundi(font.get_multiline_string_size(current(), HORIZONTAL_ALIGNMENT_LEFT, width, SIZE).y / lh), 1, 4)
	var h := maxf(MEDAL + 16.0, 22.0 + n * lh) + 14.0
	offset_left = -W / 2.0
	offset_right = W / 2.0
	offset_bottom = -BOTTOM
	offset_top = -BOTTOM - h


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.05, 0.04, 0.03, 0.86))
	draw_rect(r, Color(0.62, 0.46, 0.17, 0.9), false, 1.5)
	var font := UiKit.font()
	var medal_c := Vector2(PAD + MEDAL / 2.0, (size.y - 14.0) / 2.0)
	draw_circle(medal_c, MEDAL * 0.38, Color(0.12, 0.2, 0.12))
	draw_texture_rect(UiKit.tex("medallion"), Rect2(medal_c - Vector2.ONE * MEDAL / 2.0, Vector2.ONE * MEDAL), false)
	# (her name in the medallion as on the maps; another speaker's - Mr. Croc at the end - its first word
	# there and the whole of it under, smaller)
	var who := speaker()
	UiKit.draw_text(self, medal_c + Vector2(-8, 6), who.substr(0, 1), 16, UiKit.GOLD_BRIGHT, HORIZONTAL_ALIGNMENT_LEFT, -1, true)
	if who.length() > 1:
		UiKit.draw_text(self, Vector2(PAD - 6.0, medal_c.y + MEDAL / 2.0 + 12.0), who, 11, UiKit.GOLD_BRIGHT,
			HORIZONTAL_ALIGNMENT_CENTER, MEDAL + 12.0, true)
	var width := W - PAD * 2.0 - MEDAL - 12.0
	var lh := font.get_height(SIZE)
	var text := current()
	var n := clampi(roundi(font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, SIZE).y / lh), 1, 4)
	var tx := PAD + MEDAL + 12.0
	var top := (size.y - 14.0 - n * lh) / 2.0 + font.get_ascent(SIZE)
	draw_multiline_string_outline(font, Vector2(tx, top), text, HORIZONTAL_ALIGNMENT_LEFT, width, SIZE, n, 4, Color(0, 0, 0, 0.85))
	draw_multiline_string(font, Vector2(tx, top), text, HORIZONTAL_ALIGNMENT_LEFT, width, SIZE, n, UiKit.TEXT)
	# Which line of how many, and (blinking) that a tap goes on.
	var foot := size.y - 7.0
	if lines.size() > 1:
		UiKit.draw_text(self, Vector2(0, foot), "%d / %d" % [at + 1, lines.size()], 11, UiKit.DIM, HORIZONTAL_ALIGNMENT_RIGHT, W - 30.0)
	var blink := 0.45 + 0.45 * sin(_t * 4.0)
	var tip := Vector2(W - 16.0, foot - 4.0)
	draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, -4), tip + Vector2(5, -4), tip + Vector2(0, 3)]),
		Color(UiKit.GOLD_BRIGHT, blink))
