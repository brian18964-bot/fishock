class_name WillowSay
extends Control

## User request (12/8, "7A"): Willow's words at the camp (StoryLines) - in the box her words have on the
## maps (CampaignHud._draw_box: the dark box, the gold rim, her medallion with her name), low over the camp.
## A tap on it (or Space, Enter) says the next line; after the last it fades and `finished` is sent.
## It holds nothing else up: there's no shade over the camp, and its things are still tapped round it.

## User request (12/9, "AC合併 也把放魚加進去"): a line may carry a cue for the old turtle at the camp - [speaker, line,
## cue] - sent (`cue`) as it's said; [speaker, line, cue, true] waits for it - "……" in the box (`waiting`) till the
## turtle's done what it's cued to (resume()); a tap meanwhile hurries it (`hurry`). Every line said is told
## (`said`), so the one speaking can move as it speaks. (Cued and waiting with no one to hear it, it doesn't wait;
## nor longer than WAIT_MOST in any case.)
signal finished
signal cue(name: String)
signal hurry
signal said(at: int)

const WAIT_TEXT := "……"
const WAIT_MOST := 45.0

const W := 580.0
const PAD := 12.0
const MEDAL := 44.0
const SIZE := 17
## How far its bottom stands off the screen's - over the camp's bottom buttons (出發夜釣).
const BOTTOM := 92.0
const FADE := 0.35

var lines: Array = []
var at := 0
var waiting := false
var _t := 0.0
var _wait_t := 0.0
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
	# (the first line's cue, once whoever's listening has had the chance to - open() returns first)
	_arrive.call_deferred()


## The line said now ("……" while it waits for its cue to be done).
func current() -> String:
	if waiting:
		return WAIT_TEXT
	return str(lines[at][1]) if at < lines.size() else ""


## Line `i`'s cue ("" none); whether it waits for it.
func cue_of(i: int) -> String:
	return str(lines[i][2]) if i < lines.size() and (lines[i] as Array).size() > 2 else ""


func waits(i: int) -> bool:
	return i < lines.size() and (lines[i] as Array).size() > 3 and bool(lines[i][3])


## The line come to: its cue sent (and waited on, if it waits and someone's there to do it); told it's said.
func _arrive() -> void:
	var c := cue_of(at)
	waiting = c != "" and waits(at) and not cue.get_connections().is_empty()
	_wait_t = 0.0
	if c != "":
		cue.emit(c)
	if not waiting:
		said.emit(at)
	_layout()
	queue_redraw()


## Its cue done: the line said.
func resume() -> void:
	if not waiting:
		return
	waiting = false
	Sfx.play("ui_click", -10.0)
	said.emit(at)
	_layout()
	queue_redraw()


func speaker() -> String:
	return str(lines[at][0]) if at < lines.size() else ""


## The next line - or, after the last, gone.
func advance() -> void:
	if _closing:
		return
	if waiting:
		hurry.emit()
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
	_arrive()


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
	if waiting:
		_wait_t += delta
		if _wait_t > WAIT_MOST:
			resume()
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
