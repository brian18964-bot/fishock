class_name RavenTrade
extends CanvasLayer

## User request (12/9): the crow's trade (Raven; Player's 交換) - in the altar's speech box's dress (DialogBox:
## parchment, the speaker in dark red): what it says and what it has (the record's kind, not its words - read once
## it's the traveller's), then the user's three ways ("用漁獲跟他換(價值必須大於10)、祭壇給的魚骨頭(必須是完整的，不分
## 大小)、用高額金幣直接買(500以上)"): a fish from the bag worth more than Campaign.RAVEN_FISH_MIN, a whole bone, or
## Campaign.RAVEN_GOLD gold - each greyed with what's needed when there's none to give. A fish or a bone: the ones it
## takes listed to pick from. Traded: the record's, and the crow's thanks. Closed with 算了 / 再見 or a tap outside.
## User request (12/9: "使用三種方式交換報紙都會有各自說詞"): what it says is RavenLines' - its opening (HELLO) a
## different one each time, its thanks by what it was paid with (FISH, BONE, GOLD), and, closed with nothing traded, a
## grumble over its head (SNUB).

const PANEL_WIDTH := 540.0
const MARGIN := 16.0
const LIST_MAX := 220.0
var raven: Raven
var player: Player
## What it opened with (kept while the window's open: back from a list, it's said again, not a new one).
var hello := ""
var _backdrop: ColorRect
var _panel: PanelContainer
var _text: Label
var _choices: VBoxContainer


func _ready() -> void:
	layer = 7
	name = "RavenTrade"
	_backdrop = ColorRect.new()
	_backdrop.color = Color(0, 0, 0, 0.35)
	_backdrop.size = Vector2(960, 540)
	_backdrop.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			close())
	add_child(_backdrop)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiKit.parchment_box())
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = -PANEL_WIDTH * 0.5
	_panel.offset_right = PANEL_WIDTH * 0.5
	_panel.offset_bottom = -MARGIN
	_panel.offset_top = -MARGIN
	add_child(_panel)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	_panel.add_child(list)
	list.add_child(UiKit.label(raven.title() if raven != null else "烏鴉", 22, Color(0.45, 0.08, 0.04), true, 0))
	list.add_child(UiKit.divider(300))
	_text = UiKit.label("", 17, Color(0.23, 0.14, 0.06), false, 0)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = PANEL_WIDTH - 60.0
	list.add_child(_text)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	list.add_child(_choices)
	if raven != null:
		raven.trading = true
		hello = raven.line("hello")
		raven.say(hello, false)
	Backpack.set_sticks_enabled(get_tree(), false)
	_ways()


## The three ways (and 算了).
func _ways() -> void:
	var kind := str(Newspapers.find(raven.news_id).get("medium", "紀錄")) if raven != null else "紀錄"
	_text.text = "%s\n\n牠帶著：一份舊%s。" % [hello, kind]
	_clear()
	var fish := raven.fish_offers()
	var bones := raven.bone_offers()
	_choice("Fish", "用漁獲換" if not fish.is_empty() else "用漁獲換（要價值超過 %d 的魚）" % int(Campaign.RAVEN_FISH_MIN),
		not fish.is_empty(), _list_fish)
	_choice("Bone", "用完整的魚骨換" if not bones.is_empty() else "用完整的魚骨換（背包裡沒有）", not bones.is_empty(), _list_bones)
	_choice("Gold", "付 %d 金幣（你有 %d）" % [Campaign.RAVEN_GOLD, Profile.gold], raven.gold_ok(), pay_gold)
	_choice("Leave", "算了", true, close)
	_refit()


func _list_fish() -> void:
	_clear()
	_text.text = "挑一條魚給牠（價值要超過 %d）：" % int(Campaign.RAVEN_FISH_MIN)
	var box := _scroll_list()
	for i in raven.fish_offers():
		var f: Dictionary = GameState.carried_fish[i]
		var b := _choice("Fish_%d" % i, "%s（值 %d 金幣）" % [str(f.get("name", "魚")), roundi(FishLife.worth(f))], true,
			func(): give_fish(i), box)
		b.set_meta("index", i)
	_choice("Back", "返回", true, _ways)
	_refit()


func _list_bones() -> void:
	_clear()
	_text.text = "挑一塊完整的魚骨給牠："
	var box := _scroll_list()
	for i in raven.bone_offers():
		var id := str(Profile.bag[i].id)
		_choice("Bone_%d" % i, Bones.name_of(id), true, func(): give_bone(i), box)
	_choice("Back", "返回", true, _ways)
	_refit()


## The trades (the buttons' - and the tests').
func give_fish(index: int) -> void:
	if raven.trade_fish(index):
		_done("fish")


func give_bone(bag_index: int) -> void:
	if raven.trade_bone(bag_index):
		_done("bone")


func pay_gold() -> void:
	if raven.trade_gold():
		_done("gold")


func _done(paid: String) -> void:
	_clear()
	var thanks := raven.line(paid)
	raven.say(thanks, false)
	var head := str(Newspapers.find(raven.news_id).get("headline", ""))
	_text.text = "%s\n\n換到一份舊紀錄：〈%s〉\n回營地後可以在剪報冊裡讀。" % [thanks, head]
	if player != null:
		player.keep_raven_news(raven.news_id)
	_choice("Leave", "再見", true, close)
	_refit()


func close() -> void:
	if not is_open():
		return
	if raven != null and is_instance_valid(raven):
		raven.trading = false
		# (nothing traded: it grumbles after the traveller; traded, its say was in here - quiet a while)
		if raven.traded:
			raven.hush()
		else:
			raven.say(raven.line("snub"))
	Backpack.set_sticks_enabled(get_tree(), true)
	queue_free()


func is_open() -> bool:
	return is_inside_tree() and not is_queued_for_deletion()


## A choice's button by its name (for the tests); null if it's not there.
func choice(n: String) -> Button:
	return _panel.find_child(n, true, false) as Button


func _choice(n: String, text: String, ok: bool, act: Callable, into: Control = null) -> Button:
	var b := UiKit.button(text, 16)
	b.name = n
	b.custom_minimum_size = Vector2(PANEL_WIDTH - 80.0, 40)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.disabled = not ok
	b.pressed.connect(act)
	(into if into != null else _choices).add_child(b)
	return b


func _scroll_list() -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(PANEL_WIDTH - 60.0, 0.0)
	_choices.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	scroll.set_meta("box", box)
	return box


func _clear() -> void:
	for c in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()


## Its height to what it holds now (a long list scrolls, LIST_MAX high), its foot on the screen's.
func _refit() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	for c in _choices.get_children():
		if c is ScrollContainer:
			var box: Control = c.get_meta("box")
			(c as ScrollContainer).custom_minimum_size.y = minf(box.get_combined_minimum_size().y, LIST_MAX)
	_panel.offset_top = _panel.offset_bottom
