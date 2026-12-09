extends CanvasLayer

const STATE_TEXT := {
	"IDLE": "待機（移動／蓄力拋竿）",
	"CHARGING": "蓄力中...",
	"WAITING": "等待魚上鉤...",
	"BITE": "咬鉤了！快提竿！",
	"REELING": "收線中（按住收線／放開鬆線）",
}

@onready var state_label: Label = $Panel/StateLabel
@onready var quota_label: Label = $Panel/QuotaLabel
@onready var message_label: Label = $Panel/MessageLabel
@onready var fuel_bar: ProgressBar = $Panel/FuelBar
@onready var fuel_label: Label = $Panel/FuelLabel
@onready var phase_label: Label = $Panel/PhaseLabel
@onready var evil_label: Label = $Panel/EvilLabel
@onready var offering_label: Label = $Panel/OfferingLabel
@onready var run_end_label: Label = $Panel/RunEndLabel
@onready var time_label: Label = $Panel/TimeLabel
@onready var gear_label: Label = $Panel/GearLabel
@onready var heart_label: Label = $Panel/HeartLabel
@onready var gold_label: Label = $Panel/GoldLabel
@onready var back_to_title_button: Button = $Panel/BackToTitleButton
@onready var sacrifice_bar: ProgressBar = $Panel/SacrificeBar
@onready var relight_bar: ProgressBar = $Panel/RelightBar
@onready var affliction_label: Label = $Panel/AfflictionLabel
@onready var weather_label: Label = $Panel/WeatherLabel

const WEATHER_TEXT := {
	"CLEAR": "",
	"FOG": "🌫 起霧了（視野變差）",
	"STORM": "⛈ 暴風雨（鬼更活躍、水鬼更常出沒）",
	"FISH_RUN": "🐟 魚汛（上魚率提升）",
	"DRIZZLE": "🌦 小雨",
	"DENSE_FOG": "🌫 濃霧（視野很差）",
	"SANDSTORM": "🌪 沙塵暴（視野變差）",
	"SEA_FOG": "🌫 海霧（靠海處看不清）",
}

const PHASE_TEXT := {
	"FISHING": "階段：白天釣魚中",
	"ESCAPE": "階段：額度已滿！可逃離或繼續賭供品",
	"DONE": "階段：本輪結束",
}

var _message_timer: float = 0.0
var _quota_view: QuotaView
var _energy_view: EnergyView
var _sticks: Array = []
var _lantern: Lantern
var _player: Player


func _ready() -> void:
	var player: Player = get_tree().current_scene.get_node("Player")
	_player = player
	player.state_changed.connect(_on_state_changed)
	player.sacrifice_progress_updated.connect(_on_sacrifice_progress_updated)
	GameState.quota_updated.connect(_on_quota_updated)
	GameState.inventory_updated.connect(_on_inventory_updated)
	GameState.message_posted.connect(_on_message)
	GameState.day_phase_changed.connect(_on_day_phase_changed)
	GameState.offering_pool_updated.connect(_on_offering_pool_updated)
	GameState.run_ended.connect(_on_run_ended)
	GameState.night_fell.connect(_on_night_fell)
	GameState.weather_changed.connect(_on_weather_changed)
	_on_weather_changed("CLEAR")
	_on_quota_updated(GameState.quota_progress, GameState.quota_target)
	_on_inventory_updated(GameState.carried_fish)
	_on_state_changed("IDLE")
	_on_offering_pool_updated(GameState.offering_pool, GameState.evil_count)

	# User request (Camp v2): the big ghost's grip - the screen closes in.
	var grip := GripOverlay.new()
	grip.name = "Grip"
	$Panel.add_child(grip)

	_lantern = player.get_node("Lantern")
	_lantern.relight_progress_updated.connect(_on_relight_progress_updated)
	back_to_title_button.pressed.connect(_on_back_to_title_pressed)
	_build_top()


## User request (HUD cleanup): the lists of numbers go - status, quota,
## weather, phase, evil offerings, the offering pool, gold, the fishing
## mode - leaving: the quota as a bar at the top middle with the time left
## under it, and the light's energy (as a percentage) with a brightness
## bar at the top right. The sticks are invisible till touched. Passing
## messages show under the time.
func _build_top() -> void:
	for n in [state_label, quota_label, gear_label, phase_label, evil_label, offering_label, gold_label,
			weather_label, heart_label, affliction_label, time_label, fuel_label, fuel_bar, sacrifice_bar]:
		n.visible = false
		n.process_mode = Node.PROCESS_MODE_DISABLED
	var help := get_node_or_null("Panel/HelpLabel")
	if help != null:
		help.visible = false
	_quota_view = QuotaView.new()
	_quota_view.name = "QuotaView"
	$Panel.add_child(_quota_view)
	_energy_view = EnergyView.new()
	_energy_view.name = "EnergyView"
	_energy_view.lantern = _lantern
	$Panel.add_child(_energy_view)
	# (user request: not in a level that hasn't come to the light's oil yet)
	_energy_view.visible = not Campaign.hud_hidden("energy")
	# User request: no narrating text lines.
	message_label.visible = false
	message_label.position = Vector2(180, 50)
	message_label.size = Vector2(600, 24)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 14)
	message_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	message_label.add_theme_constant_override("outline_size", 4)
	relight_bar.position = Vector2(762, 84)
	relight_bar.size = Vector2(190, 8)
	# User request: a menu, to leave the run for the camp - (round 3) a gear,
	# right of the light's box, the sound's switch in it too.
	var menu := GearButton.new()
	menu.name = "RunMenu"
	menu.position = GEAR_AT
	menu.size = Vector2(GEAR_SIZE, GEAR_SIZE)
	menu.pressed.connect(open_run_menu)
	$Panel.add_child(menu)
	_sticks = [$Panel/MoveJoystick, $Panel/AimJoystick]
	for stick in _sticks:
		stick.modulate.a = 0.0


func _process(delta: float) -> void:
	if _message_timer > 0.0:
		_message_timer -= delta
		if _message_timer <= 0.0:
			message_label.text = ""
	# The sticks show (faintly) only while they're held.
	for stick in _sticks:
		var want := 0.55 if stick.is_pressed else 0.0
		stick.modulate.a = move_toward(stick.modulate.a, want, delta * 4.0)
	_quota_view.queue_redraw()
	_energy_view.queue_redraw()
	# The fight panel takes the middle of the top while a fish is on.
	_quota_view.visible = _player.state != Player.State.REELING
	return

	if _lantern.tool == Lantern.Tool.LAMP:
		fuel_bar.max_value = _lantern.max_fuel
		fuel_bar.value = _lantern.fuel
		if DisplayServer.is_touchscreen_available():
			fuel_label.text = "煤燈燃油（已熄滅，長按燈鈕或畫面空白處點燃）" if not _lantern.lit else "煤燈燃油"
		else:
			fuel_label.text = "煤燈燃油（已熄滅，按住 L 點燃）" if not _lantern.lit else "煤燈燃油（L 熄滅）"
	else:
		fuel_bar.max_value = 100.0
		fuel_bar.value = _lantern.charge
		if _lantern.charge <= 0.0:
			var how := "長按燈鈕或畫面空白處換" if DisplayServer.is_touchscreen_available() else "按住 L 換"
			fuel_label.text = "手電筒沒電（電池 %d，%s）" % [Profile.batteries, how]
		else:
			fuel_label.text = "手電筒電量（電池 %d）" % Profile.batteries

	if GameState.is_night or not GameState.ticking():
		time_label.text = ""
	else:
		var total: int = int(GameState.time_remaining)
		time_label.text = "剩餘時間：%02d:%02d" % [total / 60, total % 60]

	if _player.fishing_mode == Player.FishingMode.BOBBER:
		gear_label.text = "釣法：浮標（餌 x%d）－背包裡切換" % _player.bait_count
	else:
		gear_label.text = "釣法：路亞 %s－背包裡切換" % _player.lure_label(_player.current_lure)

	heart_label.text = "❤ 已持有心臟" if GameState.has_heart else ""
	affliction_label.text = "⚠ " + _player.affliction_text if _player.water_ghost_timer > 0.0 else ""
	if _player.fear_timer > 0.0:
		affliction_label.text = "⚠ " + _player.fear_text
	if _player.poison_timer > 0.0:
		affliction_label.text = "⚠ 中毒了，腳步沉重"

	gold_label.text = "金幣：%d（庫存假餌 %d）" % [Profile.gold, Profile.loadout_lure_total()]

	if _player.pending_bait_flavor != "":
		# (the bait's own name: a flavor is what it does - the shrimp's is the frog's)
		var named: String = Profile.LIVE_BAITS[_player.live_bait].name if Profile.LIVE_BAITS.has(_player.live_bait) else _player.pending_bait_flavor
		gear_label.text += "（下竿餌料：%s）" % named


func _on_state_changed(new_state: String) -> void:
	state_label.text = "狀態：%s" % STATE_TEXT.get(new_state, new_state)


func _on_sacrifice_progress_updated(progress: float) -> void:
	sacrifice_bar.visible = progress > 0.0
	sacrifice_bar.value = progress


## (user request, round 3: the relighting shown once - in the fuel box
## (EnergyView), not a second bar under it as well)
func _on_relight_progress_updated(progress: float) -> void:
	relight_bar.visible = false
	relight_bar.value = progress
	_energy_view.queue_redraw()


func _on_quota_updated(progress: float, target: float) -> void:
	quota_label.text = "獻祭額度：%.0f / %.0f" % [progress, target]


func _on_inventory_updated(_carried: Array) -> void:
	pass  # the fish carried and the speed are on the character card now (StatusCard)


func _on_message(text: String) -> void:
	message_label.text = text
	_message_timer = 2.5


func _on_day_phase_changed(phase: String) -> void:
	phase_label.text = PHASE_TEXT.get(phase, phase)


func _on_offering_pool_updated(pool: Array, evil_count: int) -> void:
	evil_label.text = "邪惡供品：%d / 3" % evil_count
	if pool.is_empty():
		offering_label.text = "供品池：尚無供品"
		return
	var text := "供品池："
	for o in pool:
		if o.taken:
			continue
		if o.is_evil:
			text += "[邪惡] "
		else:
			text += "[%s] " % GameState.offering_name(o)
	offering_label.text = text


## The run's end (user request: the MMO look): a parchment scroll - how it
## went, what came home - and the way back to the main screen.
func _on_run_ended(success: bool, message: String) -> void:
	run_end_label.text = message
	run_end_label.visible = false
	back_to_title_button.visible = false
	# User request (the campaign): a level ends on its stars.
	if Campaign.is_level():
		var delay := 1.6 if GameState.last_cause == "caught" else 0.0
		if delay > 0.0:
			var black := ColorRect.new()
			black.color = Color(0, 0, 0, 1)
			black.set_anchors_preset(Control.PRESET_FULL_RECT)
			$Panel.add_child(black)
			get_tree().create_timer(delay).timeout.connect(func():
				black.queue_free()
				CampaignResults.show_for(get_parent(), success, message))
		else:
			CampaignResults.show_for(get_parent(), success, message)
		return
	# The free run: what the curses paid, the achievements earned.
	var extra := ""
	if int(Campaign.result.get("curse_gold", 0)) > 0:
		extra += "\n詛咒加成：金幣 +%d" % int(Campaign.result.curse_gold)
	for id in Campaign.result.get("achievements", []):
		var a := Campaign.achievement(id)
		extra += "\n成就達成：%s（+%d 金幣）" % [a[2], int(a[4])]
	# (user request, 12/6: a free run on a branch hands over its core records too, out by the stone)
	for id in Campaign.result.get("news_given", []):
		extra += "\n老龜交給你一份舊紀錄：〈%s〉" % str(Newspapers.find(str(id)).get("headline", ""))
	message += extra
	# (User request: on a layer of its own over the touch buttons and the
	# cards - the light and 誘惑 buttons were drawn over it.)
	var layer := CanvasLayer.new()
	layer.name = "RunEndLayer"
	layer.layer = CampaignResults.LAYER
	get_parent().add_child(layer)
	var shade := ColorRect.new()
	shade.name = "RunEnd"
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	var scroll := PanelContainer.new()
	scroll.add_theme_stylebox_override("panel", UiKit.parchment_box())
	scroll.custom_minimum_size = Vector2(520, 0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	var title := UiKit.label("成功逃離" if success else "本輪失敗", 28, Color(0.36, 0.1, 0.04) if success else Color(0.45, 0.06, 0.04), true, 0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	col.add_child(UiKit.divider(360))
	var body := UiKit.label(message, 17, Color(0.23, 0.14, 0.06), false, 0)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 460
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(body)
	# (user request: what the run was - its fish, the biggest, the bone, the gold)
	col.add_child(UiKit.divider(360))
	col.add_child(CampaignResults.summary(success))
	var home := UiKit.button("回主畫面", 18, "red")
	home.name = "BackHome"
	home.custom_minimum_size = Vector2(200, 48)
	home.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	home.pressed.connect(_on_back_to_title_pressed)
	col.add_child(home)
	scroll.add_child(col)
	shade.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	scroll.grow_horizontal = Control.GROW_DIRECTION_BOTH
	scroll.grow_vertical = Control.GROW_DIRECTION_BOTH
	# (within the screen however much it says - CampaignResults.fit)
	CampaignResults.fit.call_deferred(scroll)
	if GameState.last_cause == "caught":
		# Taken by the big ghost: it all goes black, then the scroll.
		shade.color = Color(0, 0, 0, 1)
		scroll.modulate.a = 0.0
		var t := shade.create_tween()
		t.tween_interval(0.9)
		t.tween_property(shade, "color:a", 0.75, 0.8)
		t.parallel().tween_property(scroll, "modulate:a", 1.0, 0.6)


## The run paused under a menu: carry on, or back to the camp - the run
## given up (what's carried stays here, as when it's lost).
func open_run_menu() -> void:
	if GameState.run_over or get_node_or_null("RunMenuLayer/RunMenuShade") != null:
		return
	get_tree().paused = true
	# (user report: the game's own buttons - 補充, the quick slots, the
	# brightness bar - showed through over the menu: it's on a layer above
	# them all, its shade taking every touch)
	var layer := get_node_or_null("RunMenuLayer") as CanvasLayer
	if layer == null:
		layer = CanvasLayer.new()
		layer.name = "RunMenuLayer"
		layer.layer = 40
		layer.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(layer)
	var shade := MenuStyle.notice(layer, "選單", ["回到營地會放棄這趟夜釣：身上的魚和這趟撿到的裝備都會留在這裡。"])
	shade.name = "RunMenuShade"
	shade.process_mode = Node.PROCESS_MODE_ALWAYS
	var ok: Button = null
	for b in shade.find_children("*", "Button", true, false):
		ok = b
	var col := ok.get_parent()
	ok.text = "繼續夜釣"
	ok.pressed.connect(func(): get_tree().paused = false)
	# (closed by a press outside it: the run carries on)
	shade.tree_exiting.connect(func(): get_tree().paused = false)
	var home := UiKit.button("回到營地", 16, "red")
	home.name = "LeaveRun"
	home.custom_minimum_size = Vector2(140, 42)
	home.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	home.pressed.connect(leave_run)
	col.add_child(home)
	# (user request: the sound switched here)
	var sound := UiKit.button("音效：關" if Sfx.muted else "音效：開", 15, "gray")
	sound.name = "SoundSwitch"
	sound.custom_minimum_size = Vector2(140, 38)
	sound.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sound.pressed.connect(func():
		Sfx.muted = not Sfx.muted
		sound.text = "音效：關" if Sfx.muted else "音效：開")
	col.add_child(sound)


func leave_run() -> void:
	get_tree().paused = false
	GameState.end_run(false, "中途返回營地")
	# (home by the path, not waking in the tent as after a loss)
	GameState.last_return = ""
	get_tree().change_scene_to_file(Camp3D.SCENE)


func _on_back_to_title_pressed() -> void:
	get_tree().change_scene_to_file(Camp3D.SCENE)


func _on_night_fell() -> void:
	phase_label.text = "階段：☠ 夜晚降臨！鬼已進入獵殺模式"


func _on_weather_changed(weather: String) -> void:
	weather_label.text = WEATHER_TEXT.get(weather, "")


func _rarity_label(rarity: String) -> String:
	match rarity:
		"common":
			return "普通"
		"rare":
			return "稀有"
		"epic":
			return "史詩"
		_:
			return rarity


## The quota, top middle: an ornate bar filling toward the target (gold
## once it's full), the time left (or the phase) under it.
class QuotaView extends Control:
	const W := 300.0
	const H := 20.0
	const FILL := Color(0.78, 0.5, 0.2)
	const FULL := Color(1.0, 0.8, 0.3)

	func _ready() -> void:
		position = Vector2(480.0 - W / 2.0, 6)
		size = Vector2(W, 48)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var share := clampf(GameState.quota_progress / maxf(GameState.quota_target, 1.0), 0.0, 1.0)
		var bar := Rect2(0, 0, W, H)
		UiKit.draw_bar(self, bar, share, FULL if share >= 1.0 else FILL)
		for x in [-2.0, W + 2.0]:
			_gem(Vector2(x, H * 0.5))
		var text := "獻祭  %d / %d" % [int(GameState.quota_progress), int(GameState.quota_target)]
		UiKit.draw_text(self, Vector2(0, 15), text, 13, Color(1, 0.96, 0.86), HORIZONTAL_ALIGNMENT_CENTER, W, true)
		var under := ""
		var col := UiKit.TEXT
		var timed := GameState.day_duration > 0.0 and GameState.ticking()
		if timed or GameState.is_night:
			_time_bar()
		var total: int = int(GameState.time_remaining)
		var clock := "%02d:%02d" % [total / 60, total % 60]
		if GameState.is_night and GameState.dark_fell:
			under = "營火已滅"
			col = HUNT
		elif GameState.is_night:
			var fire: int = ceili(GameState.doom_left())
			under = "龍在狩獵　營火 %02d:%02d" % [fire / 60, fire % 60] if GameState.day_duration > 0.0 else "龍在狩獵"
			col = HUNT
		elif GameState.day_phase == GameState.DayPhase.ESCAPE:
			under = ("渡石已開  " + clock) if timed else "額度已滿！去發光的渡石逃離"
			col = FULL
		elif GameState.day_phase == GameState.DayPhase.FISHING and GameState.day_duration <= 0.0:
			under = "不限時"
			col = UiKit.DIM
		elif GameState.day_phase == GameState.DayPhase.FISHING:
			under = clock
			if GameState.dragon_out:
				col = PATROL
		# (user request - free mode's nights: tonight's, kept under the clock)
		var night := str(Campaign.free_event.get("name", ""))
		if night != "" and GameState.day_phase == GameState.DayPhase.FISHING and not GameState.is_night:
			under = (under + "　" if under != "" else "") + night
		if under != "":
			UiKit.draw_text(self, Vector2(0, 42), under, 18, col, HORIZONTAL_ALIGNMENT_CENTER, W, true)

	## User request (the night's own clock): the day's time under the quota - a thin bar filling
	## as it goes, its last part (the dragon about the map, GameState.DRAGON_AT on) another
	## colour; the night's hunt, all of it a third, beating.
	const TIME_Y := 23.0
	const TIME_H := 4.0
	const CALM := Color(0.86, 0.78, 0.55)
	const PATROL := Color(1.0, 0.5, 0.25)
	const HUNT := Color(0.9, 0.16, 0.12)

	func _time_bar() -> void:
		var r := Rect2(0, TIME_Y, W, TIME_H)
		draw_rect(r.grow(1.0), Color(0.04, 0.03, 0.03, 0.85))
		if GameState.is_night:
			# (the hunt: deep red, beating - what's left of it till the camp's doused)
			var beat := 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.008)
			draw_rect(r, Color(HUNT, 0.22))
			var left := GameState.doom_left() / maxf(GameState.day_duration * GameState.DOOM_AFTER, 1.0)
			draw_rect(Rect2(0, TIME_Y, W * clampf(left, 0.0, 1.0), TIME_H), Color(HUNT, beat))
			return
		var cut := W * GameState.DRAGON_AT
		draw_rect(Rect2(0, TIME_Y, cut, TIME_H), Color(CALM, 0.18))
		draw_rect(Rect2(cut, TIME_Y, W - cut, TIME_H), Color(PATROL, 0.22))
		var done := W * clampf(GameState.day_progress(), 0.0, 1.0)
		draw_rect(Rect2(0, TIME_Y, minf(done, cut), TIME_H), CALM)
		if done > cut:
			draw_rect(Rect2(cut, TIME_Y, done - cut, TIME_H), PATROL)

	## A small gold diamond capping the bar's end.
	func _gem(c: Vector2) -> void:
		var pts := PackedVector2Array([c + Vector2(0, -8), c + Vector2(7, 0), c + Vector2(0, 8), c + Vector2(-7, 0)])
		draw_colored_polygon(pts, Color(0.05, 0.03, 0.02))
		var inner := PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 0), c + Vector2(0, 6), c + Vector2(-5, 0)])
		draw_polygon(inner, PackedColorArray([Color(1.0, 0.9, 0.55), Color(0.8, 0.6, 0.2), Color(0.45, 0.3, 0.08), Color(0.8, 0.6, 0.2)]))


## The light, top right (user request): above all, how much fuel is left -
## a big bar with the percentage - and under it, small, how bright the
## light is (its real output: the dimmest setting still gives 35%; drag
## across the panel to turn it up or down). The light dims by itself once
## the fuel's low (Lantern.AUTO_DIM_BELOW); brighter burns faster.
## The gear (the run's menu), top right.
const GEAR_SIZE := 40.0
const GEAR_AT := Vector2(960.0 - 8.0 - GEAR_SIZE, 8.0)


## A round button with a gear drawn on it.
class GearButton extends Button:
	func _ready() -> void:
		flat = true
		focus_mode = Control.FOCUS_NONE
		add_to_group("hud_block")

	func _draw() -> void:
		var c := size * 0.5
		var r := size.x * 0.5
		draw_circle(c, r, Color(0.08, 0.06, 0.04, 0.6 if not is_pressed() else 0.85))
		draw_arc(c, r - 1.0, 0.0, TAU, 40, Color(UiKit.GOLD, 0.8), 2.0, true)
		var ink := Color(1.0, 0.92, 0.75, 0.92)
		var teeth := 8
		var pts := PackedVector2Array()
		for i in teeth * 4:
			var a := TAU * i / (teeth * 4.0)
			var out := (i % 4) in [0, 1]
			pts.append(c + Vector2.RIGHT.rotated(a - TAU / (teeth * 8.0)) * (r * (0.66 if out else 0.5)))
		draw_colored_polygon(pts, ink)
		draw_circle(c, r * 0.22, Color(0.08, 0.06, 0.04, 1.0))


class EnergyView extends Control:
	## (user request, round 3: bigger, the 熄燈 button inside its frame;
	## left of the gear)
	const W := 236.0
	const H := 88.0
	const BAR := Rect2(16, 30, W - 32.0, 20)
	var lantern: Lantern
	var _dragging := false
	var _drag_x := 0.0

	func _ready() -> void:
		position = Vector2(GEAR_AT.x - W - 6.0, 4)
		size = Vector2(W, H)
		mouse_filter = Control.MOUSE_FILTER_STOP
		add_to_group("hud_block")

	## (user request, round 3: a button here puts the light out at once -
	## the lamp then hung at the hip)
	const OUT_BUTTON := Rect2(W - 72.0, 56.0, 56.0, 22.0)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and lantern != null and lantern.lit and OUT_BUTTON.grow(6.0).has_point(event.position):
				lantern.put_out()
				Sfx.play("ui_click", -6.0)
				queue_redraw()
				accept_event()
				return
			_dragging = event.pressed
			_drag_x = event.position.x
			accept_event()
		elif event is InputEventMouseMotion and _dragging:
			# (user request: the lamp's brightness isn't set by hand any more)
			accept_event()

	func _set_from(_x: float) -> void:
		pass

	## The light's output as shown: its brightness (0.35..1) as a percentage.
	func output_percent() -> int:
		return roundi(lantern.brightness * 100.0) if lantern.lit else 0

	func _draw() -> void:
		if lantern == null:
			return
		UiKit.frame_box(true).draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
		var ink := UiKit.TEXT
		var low := UiKit.DANGER
		var share := lantern.energy_share()
		var name := "煤燈燃料" if lantern.tool == Lantern.Tool.LAMP else "手電筒電量"
		UiKit.draw_text(self, Vector2(16, 23), name, 14, UiKit.GOLD, HORIZONTAL_ALIGNMENT_LEFT, -1, true)
		if lantern.tool == Lantern.Tool.FLASHLIGHT:
			UiKit.draw_text(self, Vector2(0, 21), "電池 ×%d" % Profile.batteries, 12, UiKit.DIM, HORIZONTAL_ALIGNMENT_RIGHT, W - 16.0)
		# The fuel: the main thing.
		var col := Color(1.0, 0.68, 0.22)
		if share < Lantern.AUTO_DIM_BELOW:
			col = Color(1.0, 0.45, 0.15) if share >= 0.12 else low
		UiKit.draw_bar(self, BAR, share, col)
		var pct := "%d%%" % roundi(share * 100.0)
		UiKit.draw_text(self, BAR.position + Vector2(0, 15), pct, 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, BAR.size.x, true)
		# The light's output, small.
		var cost := lantern.night_cost()
		var out := "熄滅（長按燈鈕點燃）" if not lantern.lit else ("夜深了，耗油 ×%.1f" % cost if cost > 1.05 else "亮度自動維持")
		if not lantern.lit and lantern.relight_progress > 0.0:
			# (relighting: its progress here, a thin bar under the fuel)
			out = "點燃中…" if lantern.tool == Lantern.Tool.LAMP else "換電池中…"
			UiKit.draw_bar(self, Rect2(BAR.position.x + 70.0, 60.0, BAR.size.x - 70.0, 11.0), lantern.relight_progress, Color(1.0, 0.85, 0.45))
		UiKit.draw_text(self, Vector2(16, 72), out, 12, low if not lantern.lit else UiKit.DIM)
		if lantern.lit:
			UiKit.button_box("gray", "normal").draw(get_canvas_item(), OUT_BUTTON)
			UiKit.draw_text(self, OUT_BUTTON.position + Vector2(0, 15), "熄燈", 12, UiKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER, OUT_BUTTON.size.x, true)
