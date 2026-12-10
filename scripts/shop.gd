extends Control

## The shop (from the main screen's 商店 - user request: "商城改成商店"). User request: in sections -
## 釣具 (rods, lights and weapons), 魚餌 (live baits and lures), 道具
## (batteries, rounds, the potions, the eyeball and the binoculars, the
## merchant's food and tea), 升級 - each
## thing a card with its picture; tapping one shows what it is (and, for
## sale, how many and where it goes: equip, bag or warehouse).
## Dressed as an MMO vendor (user request): the vendor's window on the left
## - its sections listed down its left side (user request: "也用地圖這種清單方式，把分類放在視窗
## 左邊" - as the free night's maps are, each a row with its picture, the one shown ringed in gold),
## the wares beside them two to a row, each name in its rarity's colour with its price - and the
## chosen thing's tooltip on the right with the buying (how many, where to) under it.
## User request: 收購 - the merchant buys back everything but the rods and the
## base bait, fish included, at half the new price times the uses left; the
## bag is on the right to drag from onto the vendor's window.

const TABS := [["gear", "釣具"], ["bait", "魚餌"], ["item", "道具"], ["upgrade", "升級"], ["sell", "收購"]]
const UPGRADE_ICONS := {
	"fuel_capacity": "res://assets/sprites/items/oil_lamp.png",
	"bait_capacity": "res://assets/sprites/lure/worm_55deg_albedo.png",
	"flash_cooldown": "res://assets/sprites/items/flashlight.png",
	"fuel_station_charges": "res://assets/sprites/gas_can/gas_can_55deg_albedo.png",
	"rod_distance": "res://assets/sprites/items/rod_2.png",
	"reel_power": "res://assets/sprites/items/rod_4.png",
}
const UPGRADE_DESC := {
	"fuel_capacity": "提燈能裝更多燃料",
	"bait_capacity": "每輪開局多帶 5 份基礎餌料",
	"flash_cooldown": "閃光技能冷卻縮短 0.5 秒",
	"fuel_station_charges": "營地油桶能存更多燃油（營火燒得更久）",
	"rod_distance": "拋竿拋得更遠",
	"reel_power": "收線時魚的體力掉得更快",
}
const LAMP_ICON := "res://assets/sprites/items/oil_lamp.png"
## The sections' list down the vendor's window's left: its width, each row's height and the gap
## between rows, and between the list and the wares (px); each section's picture.
const LIST_W := 108.0
const ROW_H := 62.0
const ROW_GAP := 8
const LIST_GAP := 8
const TAB_ICONS := {"gear": "rod_2", "bait": "live_spider", "item": "battery", "upgrade": "up", "sell": "coin"}
## User request: the wares bigger to tap - and the list scrolled under a
## finger from anywhere on it (DragScroll).
const CARD := Vector2(262, 84)
## (beside the sections' list the wares two to a row are this wide; 收購's one to a row, CARD's)
const CARD_W := 204.0
## 收購: the bag's cells (big: it's what's dragged from).
const SELL_CELL := 57.0

var _tab := "gear"
var _tabs := {}
var _grid: GridContainer
var _purse: PanelContainer
## The right-hand pane: the chosen thing's tooltip and the buying.
var _pane: VBoxContainer
## The buy dialog's amount, total and where-to buttons: pinned under the
## (scrolling) description - user report: a long description pushed them
## out of reach.
var _actions: VBoxContainer
var _selected := ""
## The 收購 tab: the right pane showing the bag, the drag board and the zone
## to drop on, the hint, the sale's window.
var _detail_pane: PanelContainer
var _sell_pane: PanelContainer
var _board: SellBoard
var _zone: SellZone
var _sell_hint: Label
var _vendor: PanelContainer
var _ware_scroll: DragScroll
var _sale: Control
var _toast: Label
var _toast_tween: Tween


func _ready() -> void:
	_build()
	Profile.gold_updated.connect(func(_g): _refresh())
	Profile.profile_changed.connect(_refresh)
	_show_tab("gear")


func _build() -> void:
	_purse = UiKit.page_chrome(self, _on_back_pressed, "BackButton", "shop")
	var made := UiKit.window("漁具商人")
	var vendor: PanelContainer = made[0]
	var col: VBoxContainer = made[1]
	vendor.name = "VendorWindow"
	_vendor = vendor
	vendor.position = Vector2(14, 56)
	vendor.custom_minimum_size = Vector2(566, 474)
	vendor.size = vendor.custom_minimum_size
	var body := HBoxContainer.new()
	body.name = "ShopBody"
	body.add_theme_constant_override("separation", LIST_GAP)
	col.add_child(body)
	var list := VBoxContainer.new()
	list.name = "Categories"
	list.custom_minimum_size.x = LIST_W
	list.add_theme_constant_override("separation", ROW_GAP)
	body.add_child(list)
	for t in TABS:
		var key: String = t[0]
		var b := _category_row(key, t[1])
		b.pressed.connect(func(): _show_tab(key))
		list.add_child(b)
		_tabs[key] = b
	var wares := VBoxContainer.new()
	wares.name = "Wares"
	body.add_child(wares)
	_sell_hint = UiKit.label("把背包裡的東西拖過來賣；下面是倉庫和魚桶的，點一下賣。", 13, UiKit.DIM)
	_sell_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sell_hint.custom_minimum_size.x = 394 - LIST_W - LIST_GAP
	_sell_hint.visible = false
	wares.add_child(_sell_hint)
	var scroll := DragScroll.new()
	scroll.name = "WareScroll"
	_ware_scroll = scroll
	scroll.custom_minimum_size = Vector2(530 - LIST_W - LIST_GAP, 364)
	_grid = GridContainer.new()
	_grid.name = "Cards"
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_grid)
	wares.add_child(scroll)
	add_child(vendor)

	var detail := UiKit.tooltip_panel()
	detail.name = "Detail"
	detail.position = Vector2(590, 56)
	detail.custom_minimum_size = Vector2(356, 474)
	detail.size = detail.custom_minimum_size
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	detail.add_child(inner)
	var words := DragScroll.new()
	words.name = "DetailScroll"
	words.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	words.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_child(words)
	_pane = VBoxContainer.new()
	_pane.add_theme_constant_override("separation", 6)
	_pane.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(_pane)
	_actions = VBoxContainer.new()
	_actions.name = "Actions"
	_actions.add_theme_constant_override("separation", 6)
	inner.add_child(_actions)
	add_child(detail)
	_detail_pane = detail
	_build_sell_pane(vendor)

	_toast = UiKit.label("", 17, UiKit.GOLD_BRIGHT, true, 5)
	_toast.position = Vector2(180, 16)
	_toast.custom_minimum_size = Vector2(520, 0)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast)


## One section's row in the list: its picture and its name in a slot's frame; picked, ringed in
## gold (its name bright) - _style_row.
func _category_row(key: String, title: String) -> Button:
	var b := Button.new()
	b.name = "Tab_" + key
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	b.custom_minimum_size = Vector2(LIST_W, ROW_H)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.slot_box())
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(frame)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 6)
	frame.add_child(line)
	var pic := TextureRect.new()
	pic.name = "Pic"
	var icon: String = TAB_ICONS.get(key, "")
	# (the wares' own square pictures, as on their cards; 升級 the lamp, 收購 a coin)
	pic.texture = UiKit.tex("coin") if icon == "coin" else (load(LAMP_ICON) if icon == "up" else Items.square_icon(icon))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(ROW_H - 18.0, ROW_H - 18.0)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(pic)
	var name_l := UiKit.label(title, 17, UiKit.TEXT, true)
	name_l.name = "Name"
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(name_l)
	var ring := ReferenceRect.new()
	ring.name = "Ring"
	ring.border_color = UiKit.GOLD_BRIGHT
	ring.border_width = 2.0
	ring.editor_only = false
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.visible = false
	b.add_child(ring)
	return b


func _style_row(b: Button, on: bool) -> void:
	(b.get_node("Ring") as ReferenceRect).visible = on
	var name_l := b.find_child("Name", true, false) as Label
	name_l.add_theme_color_override("font_color", UiKit.GOLD_BRIGHT if on else UiKit.TEXT)
	(b.find_child("Pic", true, false) as TextureRect).modulate = Color.WHITE if on else Color(0.62, 0.62, 0.66)


func _show_tab(key: String) -> void:
	_tab = key
	for k in _tabs:
		_style_row(_tabs[k], k == key)
	_selected = ""
	# (user report: the last tab's description lingered - the pane is emptied
	# on every change, and 收購 has the bag in its place)
	_clear_pane()
	_close_sale()
	_detail_pane.visible = key != "sell"
	_sell_pane.visible = key == "sell"
	_sell_hint.visible = false
	_sell_layout(key == "sell")
	_refresh()
	if key == "sell":
		return
	# The first thing on the tab, shown.
	var first := _grid.get_child(0) if _grid.get_child_count() > 0 else null
	if first != null:
		(first as Button).pressed.emit()


func _refresh() -> void:
	UiKit.set_purse(_purse, Profile.gold)
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	match _tab:
		"gear":
			for t in Profile.ROD_TIERS.size():
				var r: Dictionary = Profile.ROD_TIERS[t]
				var id: String = "rod_%d" % t
				if Profile.owned(id) > 0:
					_card(id, Items.icon(id), r.name, "使用中" if t == Profile.rod_tier else "已擁有", 0,
						func(): buy_dialog(id, 0, "已經擁有了（到裝備頁或倉庫換上）"))
				else:
					# (user request: any rod, any time - no need to buy the one before)
					_card(id, Items.icon(id), r.name, "", int(r.cost), func(): buy_dialog(id, int(r.cost)))
			# User request: the shovel (the off hand).
			if Profile.owned("shovel") > 0:
				_card("shovel", Items.icon("shovel"), "鏟子", "已擁有", 0, func(): buy_dialog("shovel", 0, "已經擁有了（到裝備頁或倉庫換上）"))
			else:
				_card("shovel", Items.icon("shovel"), "鏟子", "", Profile.SHOVEL_COST, func(): buy_dialog("shovel", Profile.SHOVEL_COST))
			# User request: the oxygenated fish box (the off hand).
			if Profile.owned("oxy_box") > 0:
				_card("oxy_box", Items.icon("oxy_box"), "打氧魚箱", "已擁有", 0, func(): buy_dialog("oxy_box", 0, "已經擁有了（到裝備頁或倉庫換上）"))
			else:
				_card("oxy_box", Items.icon("oxy_box"), "打氧魚箱", "", Profile.OXY_BOX_COST, func(): buy_dialog("oxy_box", Profile.OXY_BOX_COST))
			# User request: the live-fish clasp (hung with fish at the character page).
			if Profile.owned("fish_clasp") > 0:
				_card("fish_clasp", Items.icon("fish_clasp"), "活魚扣", "已擁有", 0, func(): buy_dialog("fish_clasp", 0, "已經擁有了（到角色頁的扣魚欄裝備）"))
			else:
				_card("fish_clasp", Items.icon("fish_clasp"), "活魚扣", "", Profile.CLASP_COST, func(): buy_dialog("fish_clasp", Profile.CLASP_COST))
			# Round 8 (user request): the landing net, for catching live bait.
			if Profile.owned("net") > 0:
				_card("net", Items.icon("net"), "撈網", "已擁有", 0, func(): buy_dialog("net", 0, "已經擁有了（到裝備頁或倉庫換上）"))
			else:
				_card("net", Items.icon("net"), "撈網", "", Profile.NET_COST, func(): buy_dialog("net", Profile.NET_COST))
		"bait":
			for key in Profile.LIVE_ORDER:
				var lb: Dictionary = Profile.LIVE_BAITS[key]
				# (round 8: some only caught on the map)
				if not lb.get("shop", true):
					continue
				var id: String = "live_" + key
				_card(id, Items.icon(id), lb.name, "擁有 %d" % Profile.owned(id), int(lb.cost),
					func(): buy_dialog(id, int(lb.cost)))
			for key in Profile.LURE_ORDER:
				var l: Dictionary = Profile.LURES[key]
				var id: String = "lure_" + key
				_card(id, Items.icon(id), l.name, "擁有 %d" % Profile.owned(id), int(l.cost),
					func(): buy_dialog(id, int(l.cost)))
		"item":
			# (user report "商店的釣具分類中，我有看到刀具燈具，這些應該算在道具": the lamps and the weapons here,
			# not with the rods - the lamps, the flashlight's batteries, the weapons, the gun's bullets)
			_card("lamp", load(LAMP_ICON), "煤燈", "隨身・免費", 0, func(): _lamp_card())
			if Profile.owned("flashlight") > 0:
				_card("flashlight", Items.icon("flashlight"), "手電筒", "已擁有", 0,
					func(): buy_dialog("flashlight", 0, "已經擁有了"))
			else:
				_card("flashlight", Items.icon("flashlight"), "手電筒", "", Profile.FLASHLIGHT_COST,
					func(): buy_dialog("flashlight", Profile.FLASHLIGHT_COST))
			_card("battery", Items.icon("battery"), "電池", "擁有 %d" % Profile.owned("battery"), Profile.BATTERY_COST,
				func(): buy_dialog("battery", Profile.BATTERY_COST))
			# User request: the weapons, each bought once.
			for key in Profile.WEAPON_ORDER:
				var w: Dictionary = Profile.WEAPONS[key]
				var wid: String = key
				if Profile.owned(wid) > 0:
					_card(wid, Items.icon(wid), w.name, "已擁有", 0, func(): buy_dialog(wid, 0, "已經擁有了（到裝備頁或倉庫換上）"))
				else:
					_card(wid, Items.icon(wid), w.name, "", int(w.cost), func(): buy_dialog(wid, int(w.cost)))
			_card("ammo", Items.icon("ammo"), "子彈", "擁有 %d" % Profile.owned("ammo"), Profile.AMMO_COST,
				func(): buy_dialog("ammo", Profile.AMMO_COST))
			# User request (round 7): the potions, the eyeball, the binoculars.
			for key in Profile.USABLE_ORDER:
				var u: Dictionary = Profile.USABLES[key]
				var uid: String = key
				if not u.get("sold", true):
					continue
				if u.keep and Profile.owned(uid) > 0:
					_card(uid, Items.icon(uid), u.name, "已擁有", 0, func(): buy_dialog(uid, 0, "已經擁有了"))
				else:
					_card(uid, Items.icon(uid), u.name, "擁有 %d" % Profile.owned(uid), int(u.cost),
						func(): buy_dialog(uid, int(u.cost)))
			for key in Profile.SNACK_ORDER:
				var sn: Dictionary = Profile.SNACKS[key]
				_card(key, Items.icon(key), sn.name, "精神 +%d" % int(sn.spirit), int(sn.cost), func(): _snack_card(key))
		"sell":
			_sell_cards()
		"upgrade":
			for key in Profile.UPGRADE_DEFS:
				var d: Dictionary = Profile.UPGRADE_DEFS[key]
				var lv: int = Profile.get_upgrade_level(key)
				var maxed: bool = lv >= int(d.max_level)
				_card("up_" + key, load(UPGRADE_ICONS[key]), d.label, "Lv.%d/%d%s" % [lv, d.max_level, "・已滿級" if maxed else ""],
					0 if maxed else int(d.costs[lv]), func(): _upgrade_dialog(key))


## A ware: its picture in a slot, its name in its rarity's colour, and its
## price (or state) under it. Picking it shows it on the right.
func _card(id: String, tex: Texture2D, title: String, sub: String, price: int, open: Callable, into: Control = null) -> Button:
	var b := Button.new()
	b.name = "Card_" + id
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = (Vector2(CARD_W, CARD.y) if _tab != "sell" else CARD) if into == null else Vector2(228, 84)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var chosen := id == _selected
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.3, 0.22, 0.06, 0.55) if chosen else Color(0, 0, 0, 0.35)
	box.border_color = UiKit.GOLD if chosen else Color(0.3, 0.28, 0.25, 0.8)
	box.set_border_width_all(2 if chosen else 1)
	box.set_corner_radius_all(4)
	var hover := box.duplicate()
	hover.bg_color = Color(0.22, 0.17, 0.08, 0.6)
	b.add_theme_stylebox_override("normal", box)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.pressed.connect(func():
		_selected = id
		_mark_selected()
		open.call())
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 5
	row.offset_right = -6
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	var pic := WareIcon.new()
	pic.id = id
	pic.rarity = _rarity(id) if id.begins_with("fish_") else ""
	pic.texture = tex
	pic.custom_minimum_size = Vector2(72, 72)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	words.add_child(UiKit.label(title, 18, UiKit.rarity_color(_rarity(id)), true))
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if price > 0:
		var g := UiKit.gold_label(price, 15)
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bottom.add_child(g)
	if sub != "":
		bottom.add_child(UiKit.label(sub, 13, UiKit.DIM))
	words.add_child(bottom)
	row.add_child(words)
	b.add_child(row)
	(into if into != null else _grid).add_child(b)
	return b


func _rarity(id: String) -> String:
	if id.begins_with("up_") or id == "lamp":
		return "common"
	if id.begins_with("fish_"):
		var i := int(id.substr(5))
		return UiKit.fish_rarity(Profile.fish_box[i]) if i < Profile.fish_box.size() else "common"
	return UiKit.item_rarity(id)


func _mark_selected() -> void:
	for c in _grid.get_children():
		if not c is Button:
			continue
		var on: bool = c.name == "Card_" + _selected
		var box: StyleBoxFlat = (c as Button).get_theme_stylebox("normal")
		box.bg_color = Color(0.3, 0.22, 0.06, 0.55) if on else Color(0, 0, 0, 0.35)
		box.border_color = UiKit.GOLD if on else Color(0.3, 0.28, 0.25, 0.8)
		box.set_border_width_all(2 if on else 1)
		(c as Button).queue_redraw()


## Empties the right-hand pane (at once - its old buttons mustn't linger).
func _clear_pane() -> void:
	for c in _actions.get_children():
		_actions.remove_child(c)
		c.queue_free()
	for c in _pane.get_children():
		_pane.remove_child(c)
		c.queue_free()


## The top of the pane: the thing's picture, name (rarity colour), what
## kind of thing, then its lines.
func _head(tex: Texture2D, title: String, rarity: String, kind: String, lines: Array) -> void:
	# User request (3D out of the game): the thing itself, turning, when
	# there's a model of it.
	if Items.model_path(_selected) != "":
		var stage := Control.new()
		stage.name = "Stage"
		stage.custom_minimum_size = Vector2(330, 150)
		var pv := ItemPreview.new()
		pv.name = "Preview"
		pv.set_anchors_preset(Control.PRESET_FULL_RECT)
		stage.add_child(pv)
		# User request (show the gear on the character): what's held can be
		# tried on - the character holding it, in 3D.
		if _selected.begins_with("rod_") or _selected in ["flashlight", "lamp"]:
			var tb := UiKit.button("試穿", 13)
			tb.name = "TryOn"
			tb.toggle_mode = true
			tb.custom_minimum_size = Vector2(58, 30)
			tb.position = Vector2(330 - 62, 2)
			var id := _selected
			tb.toggled.connect(func(on): _try_on(stage, pv, id, on))
			stage.add_child(tb)
		_pane.add_child(stage)
		pv.show_item(_selected)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var pic := WareIcon.new()
	pic.id = _selected
	pic.rarity = rarity if _selected.begins_with("fish_") else ""
	pic.texture = tex
	pic.custom_minimum_size = Vector2(76, 76)
	head.add_child(pic)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	var name_label := UiKit.label(title, 22, UiKit.rarity_color(rarity), true)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.custom_minimum_size.x = 230
	words.add_child(name_label)
	words.add_child(UiKit.label(kind, 14, UiKit.rarity_color(rarity)))
	head.add_child(words)
	_pane.add_child(head)
	_pane.add_child(UiKit.divider(300))
	for line in lines:
		var l := UiKit.label(line[0], 15, line[1])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 320
		_pane.add_child(l)


## The character holding `id` (a rod, the flashlight, the lamp) in place of
## the thing turning on its own; off puts the thing back.
func _try_on(stage: Control, preview: ItemPreview, id: String, on: bool) -> void:
	var old := stage.get_node_or_null("TryOnView")
	if old != null:
		old.queue_free()
	preview.visible = not on
	if not on:
		return
	var view := CharacterViewer.new()
	view.name = "TryOnView"
	view.zoom = 2.1
	view.look_height = 1.15
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.add_child(view)
	stage.move_child(view, 1)
	view.rig.follow_profile = false
	if id.begins_with("rod_"):
		view.rig.equip_rod(int(id.substr(4)))
	elif id == "flashlight":
		view.rig.equip_flashlight()


func _lamp_card() -> void:
	_clear_pane()
	_head(load(LAMP_ICON), "煤燈", "common", "普通 燈具", [
		["隨身的提燈，照亮身邊一圈。", UiKit.TEXT],
		["使用：燃料回營地的油桶補充，剩 30% 以下亮度會慢慢變暗。", UiKit.USE],
		["升級「提燈燃油容量」能裝更多燃料。", UiKit.DIM]])


## User request (Camp v2): the merchant's tea and food - had there and
## then, for spirit.
func _snack_card(key: String) -> void:
	_clear_pane()
	var sn: Dictionary = Profile.SNACKS[key]
	_head(Items.icon(key), sn.name, "common", "普通 補給", [
		[sn.desc, UiKit.TEXT],
		["使用：買了當場享用，精神 +%d" % int(sn.spirit), UiKit.USE],
		["目前精神 %d / %d" % [roundi(Profile.spirit), int(Profile.SPIRIT_MAX)], UiKit.DIM]])
	var price := HBoxContainer.new()
	price.add_child(UiKit.label("價格：", 15, UiKit.TEXT))
	price.add_child(UiKit.gold_label(int(sn.cost), 15))
	_pane.add_child(price)
	_spacer()
	if Profile.spirit >= Profile.SPIRIT_MAX:
		_pane.add_child(UiKit.label("精神飽滿，現在不需要", 15, UiKit.DIM))
		return
	if Profile.gold < int(sn.cost):
		_pane.add_child(UiKit.label("金幣不夠（要 %d，持有 %d）" % [sn.cost, Profile.gold], 15, Color(1.0, 0.7, 0.5)))
		return
	var b := UiKit.button("買下享用", 17, "red")
	b.name = "Have"
	b.custom_minimum_size = Vector2(0, 48)
	b.pressed.connect(func():
		if Profile.buy_snack(key):
			Sfx.play("coins", -4.0)
			_show_toast("%s：精神 %d / %d" % [sn.name, roundi(Profile.spirit), int(Profile.SPIRIT_MAX)])
		_reselect(key))
	_pane.add_child(b)


func _upgrade_dialog(key: String) -> void:
	_clear_pane()
	var d: Dictionary = Profile.UPGRADE_DEFS[key]
	var lv: int = Profile.get_upgrade_level(key)
	var lines := [["使用：" + UPGRADE_DESC[key], UiKit.USE], ["目前等級 Lv.%d / %d" % [lv, d.max_level], UiKit.TEXT]]
	_head(load(UPGRADE_ICONS[key]), d.label, "common", "升級", lines)
	if lv >= int(d.max_level):
		_pane.add_child(UiKit.label("已經升到滿級了", 16, UiKit.GOLD))
		return
	var cost: int = d.costs[lv]
	var price := HBoxContainer.new()
	price.add_child(UiKit.label("升一級：", 16, UiKit.TEXT))
	price.add_child(UiKit.gold_label(cost, 16))
	_pane.add_child(price)
	_spacer()
	var up := UiKit.button("升級", 18, "red")
	up.name = "Upgrade"
	up.custom_minimum_size = Vector2(0, 48)
	up.disabled = Profile.gold < cost
	up.pressed.connect(func():
		Profile.buy_upgrade(key)
		Sfx.play("coins", -4.0)
		_show_toast("%s 升到 Lv.%d" % [d.label, Profile.get_upgrade_level(key)])
		_upgrade_dialog(key))
	_pane.add_child(up)


## 收購, the vendor's window: nothing listed on its own (user report: the
## bucket's fish were put in it by themselves) - a place to drop things on,
## and what's been sold this visit. What can be sold is on the right, by
## where it is: 包包 / 倉庫 / 魚缸 / 魚桶.
func _sell_cards() -> void:
	# (as wide as the room beside the sections' list, wrapped)
	var room := 394.0 - LIST_W - LIST_GAP - 12.0
	var drop := UiKit.label("把東西拖到這裡，賣給商人", 20, UiKit.GOLD_BRIGHT, true)
	drop.name = "DropHere"
	drop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drop.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	drop.custom_minimum_size = Vector2(room, 70)
	_grid.add_child(drop)
	var how := UiKit.label("右邊先選東西在哪裡（包包、倉庫、魚缸、魚桶），再拖過來，或點一下它。魚的價錢跟魚缸裡的販售一樣。", 14, UiKit.DIM)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.custom_minimum_size = Vector2(room, 0)
	_grid.add_child(how)
	# User request: what's been sold shown as itself (its picture), not words -
	# and sold by mistake, bought back at what it fetched (Profile.sold_back).
	if not Profile.sold_back.is_empty():
		var head := UiKit.label("賣出的東西（點一下，用賣出的價錢買回）", 15, UiKit.TEXT)
		head.name = "SoldHead"
		_grid.add_child(head)
		for i in Profile.sold_back.size():
			var e: Dictionary = Profile.sold_back[i]
			var idx := i
			if e.kind == "item":
				var id: String = e.id
				_card("sold_%d" % i, Items.icon(id), Items.name_of(id), "×%d　買回" % int(e.count), int(e.gold),
					func(): _buy_back(idx), _grid)
			else:
				var f: Dictionary = e.fish
				_card("sold_%d" % i, FishData.icon_of(f), f.get("name", "魚"), "買回",
					int(e.gold), func(): _buy_back(idx), _grid)
	_fill_sell_pane()


## Buys sold thing `i` back (Profile.buy_back).
func _buy_back(i: int) -> void:
	if i < 0 or i >= Profile.sold_back.size():
		return
	var e: Dictionary = Profile.sold_back[i]
	var name: String = Items.name_of(e.id) if e.kind == "item" else (e.fish as Dictionary).get("name", "魚")
	var why := Profile.buy_back(i)
	if why != "":
		_show_toast(why)
		return
	Sfx.play("coins", -4.0)
	_show_toast("買回 %s" % name)
	_refresh()


## Which place the right pane lists.
var _sell_src := "pack"
var _sell_tabs := {}
var _sell_body: VBoxContainer
var _sell_bag: ItemBoard.BagGrid
## (the line over the 收購 pane naming the merchant's wanted kind of the day)
var _wanted_label: Label


## "今日收購：鯉魚　價格 ×5" ("" none).
static func wanted_text() -> String:
	if Profile.wanted == "" or not FishData.FISH.has(Profile.wanted):
		return ""
	return "今日收購：%s　價格 ×%d" % [FishData.FISH[Profile.wanted].name, roundi(Profile.WANTED_MULT)]


const SELL_PLACES := [["pack", "包包"], ["stash", "倉庫"], ["tank", "魚缸"], ["box", "魚桶"]]


## The right pane's list for the place chosen: the bag's grid, or cards of
## what's in the warehouse (things and fish), the tank, the bucket.
func _fill_sell_pane() -> void:
	if _sell_body == null:
		return
	if _wanted_label != null:
		_wanted_label.text = wanted_text()
	for k in _sell_tabs:
		UiKit.style_tab(_sell_tabs[k], k == _sell_src)
	_sell_bag.get_parent().visible = _sell_src == "pack"
	for c in _sell_body.get_children():
		_sell_body.remove_child(c)
		c.queue_free()
	if _sell_src == "pack":
		return
	var scroll := DragScroll.new()
	scroll.name = "SellScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	# (a sideways drag takes the thing out of the list, toward the merchant on the left)
	scroll.sideways_free = true
	scroll.custom_minimum_size = Vector2(470, 330)
	var cards := GridContainer.new()
	cards.name = "SellCards"
	cards.columns = 2
	cards.add_theme_constant_override("h_separation", 6)
	cards.add_theme_constant_override("v_separation", 6)
	scroll.add_child(cards)
	_sell_body.add_child(scroll)
	var any := false
	if _sell_src == "stash":
		for id in Profile.storage_ids(""):
			# (user request: what's locked isn't offered for sale at all)
			if not Profile.buyback_ok(id) or Locks.stored(id):
				continue
			any = true
			var sid: String = id
			var most := Profile.max_durability(sid)
			var sub := "×%d" % Profile.stored(sid)
			if most > 0:
				sub += "　耐久 %d/%d" % [Profile.durability(sid), most]
			_sell_drag(_card("sell_" + sid, Items.icon(sid), Items.name_of(sid), sub, Profile.buyback_price(sid),
				func(): _sell_modal({"from": "storage", "id": sid}), cards), {"from": "storage", "id": sid})
	var place: String = _sell_src if _sell_src != "pack" else "tank"
	var fish_here := Profile.fish_list(place) if _sell_src != "pack" else []
	for i in fish_here.size():
		var f: Dictionary = fish_here[i]
		if Locks.fish(f):
			continue
		any = true
		var idx := i
		var fb := FishLife.bar(f)
		var sub := "腐敗了" if FishLife.state(f) == "rotten" else "%s %d%%" % [fb.label, roundi(float(fb.share) * 100.0)]
		# (the wanted kind's card: said, its bar's share kept - the card's too narrow for its bar's name as well)
		if Profile.wanted_mult(f) > 1.0 and FishLife.state(f) != "rotten":
			sub = "今日收購 ×%d　%d%%" % [roundi(Profile.WANTED_MULT), roundi(float(fb.share) * 100.0)]
		_sell_drag(_card("fish_%s_%d" % [place, i], FishData.icon_of(f), f.get("name", "魚"), sub,
			FishLife.sale_value(f), func(): _sell_modal({"from": "fish", "list": place, "index": idx}), cards),
			{"from": "fish", "id": "", "list": place, "index": idx})
	if not any:
		var none := UiKit.label("這裡沒有可以賣的東西。", 16, UiKit.DIM)
		cards.add_child(none)


## User request: the warehouse's, the tank's and the bucket's things dragged onto the merchant's
## window to sell, as the bag's are - a card pressed is a press on the drag board too (SellBoard):
## let go on the merchant, its sale comes up (tapped, the card's own button brings it up).
func _sell_drag(card: Button, source: Dictionary) -> void:
	card.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_board.pressed(source, e.global_position))


## (a list scrolled under the finger: what was pressed in it is neither dragged nor tapped -
## DragScroll asks its ancestors)
func cancel_press() -> void:
	if _board != null:
		_board.cancel_press()


## The right pane of 收購: where the things are, by tabs, and the list or
## the bag's grid to drag from.
func _build_sell_pane(vendor: Control) -> void:
	_sell_pane = UiKit.tooltip_panel()
	_sell_pane.name = "BagPane"
	_sell_pane.position = Vector2(14.0 + 430.0 + 8.0, 56)
	_sell_pane.custom_minimum_size = Vector2(946.0 - _sell_pane.position.x, 474)
	_sell_pane.size = _sell_pane.custom_minimum_size
	_sell_pane.visible = false
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	for pl in SELL_PLACES:
		var b := UiKit.button(pl[1], 15)
		b.name = "SellTab_" + pl[0]
		b.custom_minimum_size = Vector2(100, 38)
		var key: String = pl[0]
		b.pressed.connect(func():
			_sell_src = key
			_fill_sell_pane())
		tabs.add_child(b)
		_sell_tabs[key] = b
	inner.add_child(tabs)
	# (user request, 12/10 - the design review's 2.1: the merchant's wanted kind of the day, said over the lists)
	_wanted_label = UiKit.label("", 15, UiKit.GOLD)
	_wanted_label.name = "WantedFish"
	inner.add_child(_wanted_label)
	_sell_bag = ItemBoard.BagGrid.new(SELL_CELL)
	_sell_bag.name = "SellBag"
	_sell_bag.hide_locked = true
	var holder := Control.new()
	holder.custom_minimum_size = _sell_bag.custom_minimum_size
	holder.add_child(_sell_bag)
	inner.add_child(holder)
	_sell_body = VBoxContainer.new()
	_sell_body.name = "SellBody"
	inner.add_child(_sell_body)
	_sell_pane.add_child(inner)
	add_child(_sell_pane)
	_board = SellBoard.new()
	_board.name = "SellBoard"
	_board.shop = self
	_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_board)
	_board.track(_sell_bag)
	_zone = SellZone.new()
	_zone.name = "SellZone"
	_zone.position = vendor.position
	_zone.size = vendor.custom_minimum_size
	add_child(_zone)
	_board.track(_zone)


## 收購 gives the bag the room: the vendor's window narrower (the wares one
## to a row), the bag's pane wider with big cells.
func _sell_layout(on: bool) -> void:
	var wide := 394.0 if on else 530.0
	_vendor.custom_minimum_size.x = wide + 36.0
	# (the window shrinks to what it holds once the contents have reflowed)
	_vendor.set_deferred("size", Vector2(wide + 36.0, 474.0))
	# (the wares beside the sections' list)
	var beside := wide - LIST_W - LIST_GAP
	_ware_scroll.custom_minimum_size = Vector2(beside, 326.0 if on else 364.0)
	_grid.columns = 1 if on else 2
	_sell_hint.custom_minimum_size.x = beside
	_zone.size = Vector2(wide + 36.0, 474.0)


func _close_sale() -> void:
	if _sale != null:
		_sale.queue_free()
		_sale = null


## The sale's window: what's sold (`source`: {from: storage / bag / fish, id,
## index}), what it brings, how many; 賣出 / 取消.
func _sell_modal(source: Dictionary) -> void:
	_close_sale()
	var shade := ColorRect.new()
	shade.name = "SaleShade"
	shade.color = Color(0, 0, 0, 0.5)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			_close_sale())
	add_child(shade)
	_sale = shade
	var panel := UiKit.tooltip_panel()
	panel.name = "Sale"
	panel.custom_minimum_size = Vector2(400, 0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	var cancel := UiKit.button("取消", 15)
	cancel.name = "SaleCancel"
	cancel.custom_minimum_size = Vector2(80, 44)
	cancel.pressed.connect(_close_sale)
	if source.from == "fish":
		_fish_sale(source, col, buttons)
	else:
		_item_sale(source, col, buttons)
	buttons.add_child(cancel)
	col.add_child(buttons)
	panel.add_child(col)
	shade.add_child(panel)
	panel.reset_size()
	panel.position = (size - panel.size) / 2.0


func _item_sale(source: Dictionary, col: VBoxContainer, buttons: HBoxContainer) -> void:
	var id: String = source.id
	var def := Items.def(id)
	var rarity := UiKit.item_rarity(id)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.add_child(ItemBoard.icon_box(id, 64.0))
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.add_child(UiKit.label(def.get("name", id), 21, UiKit.rarity_color(rarity), true))
	words.add_child(UiKit.label("%s %s" % [UiKit.rarity_name(rarity), Items.TABS.get(def.get("tab", ""), "")], 14, UiKit.rarity_color(rarity)))
	head.add_child(words)
	col.add_child(head)
	for line in ItemBoard.desc_lines(id):
		var l := UiKit.label(line[0], 14, line[1])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 370
		col.add_child(l)
	if not Profile.buyback_ok(id):
		var why := "釣竿不能賣。" if id.begins_with("rod_") else "商人不收這個。"
		col.add_child(UiKit.label(why, 16, Color(1.0, 0.6, 0.45)))
		return
	var have: int = Profile.stored(id) if source.from == "storage" else int(Profile.bag[source.index].count)
	var unit := Profile.buyback_price(id)
	var most := Profile.max_durability(id)
	var how := "新品 %d 的一半" % Profile.shop_cost(id)
	if most > 0:
		how += "，耐久 %d/%d 再打折" % [Profile.durability(id), most]
	col.add_child(UiKit.label("一個 %d 金幣（%s）" % [unit, how], 14, UiKit.DIM))
	var amount := [have]
	var total := HBoxContainer.new()
	total.add_child(UiKit.label("共：", 16))
	var sum := UiKit.gold_label(unit * have, 16)
	total.add_child(sum)
	if have > 1:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(UiKit.label("數量", 15, UiKit.DIM))
		var less := UiKit.button("－", 18)
		var more := UiKit.button("＋", 18)
		var slider := HSlider.new()
		slider.name = "SaleAmount"
		slider.min_value = 1
		slider.max_value = have
		slider.step = 1
		slider.value = have
		slider.custom_minimum_size = Vector2(150, 30)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var shown := UiKit.label(str(have), 18, UiKit.GOLD_BRIGHT)
		shown.custom_minimum_size.x = 36
		slider.value_changed.connect(func(v):
			amount[0] = int(v)
			shown.text = str(int(v))
			total.remove_child(sum)
			sum.queue_free()
			sum = UiKit.gold_label(unit * int(v), 16)
			total.add_child(sum))
		less.pressed.connect(func(): slider.value -= 1)
		more.pressed.connect(func(): slider.value += 1)
		for c in [less, slider, more, shown]:
			row.add_child(c)
		col.add_child(row)
	col.add_child(total)
	var sell := UiKit.button("賣出", 16, "red")
	sell.name = "SaleGo"
	sell.custom_minimum_size = Vector2(110, 44)
	sell.pressed.connect(func():
		var got := Profile.sell_item(source.from, id, amount[0], int(source.get("index", -1)))
		_close_sale()
		if got > 0:
			Sfx.play("coins", -4.0)
			_show_toast("賣出 %s +%d" % [def.get("name", id), got])
			_refresh())
	buttons.add_child(sell)


func _fish_sale(source: Dictionary, col: VBoxContainer, buttons: HBoxContainer) -> void:
	var place: String = source.get("list", "box")
	var i: int = source.index
	var list := Profile.fish_list(place)
	if i >= list.size():
		return
	var f: Dictionary = list[i]
	FishLife.ensure(f)
	var rotten := FishLife.state(f) == "rotten"
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var pic := WareIcon.new()
	pic.rarity = UiKit.fish_rarity(f)
	pic.texture = FishData.icon_of(f)
	pic.custom_minimum_size = Vector2(76, 76)
	head.add_child(pic)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 0)
	words.add_child(UiKit.label(f.get("name", "魚"), 21, UiKit.rarity_color(pic.rarity), true))
	words.add_child(UiKit.label("魚・" + {"tank": "在魚缸", "box": "在魚桶", "pack": "在包包", "stash": "在倉庫", "clasp": "掛在活魚扣上"}[place], 14, UiKit.DIM))
	if FishData.size_text(f) != "":
		words.add_child(UiKit.label(FishData.size_text(f), 14, UiKit.DIM))
	head.add_child(words)
	col.add_child(head)
	var vitals := FishVitals.new()
	vitals.custom_minimum_size.x = 370
	col.add_child(vitals)
	vitals.show_fish(f, place == "tank")
	col.add_child(UiKit.label("活著賣原價；死了越不新鮮賣得越少；腐敗的沒有用處，只能丟掉。", 14, UiKit.TEXT))
	if rotten:
		var drop := UiKit.button("丟掉", 16)
		drop.name = "Discard"
		drop.custom_minimum_size = Vector2(100, 44)
		drop.pressed.connect(func():
			Profile.discard_fish(place, i)
			_close_sale()
			_show_toast("丟掉了腐敗的%s" % f.get("name", "魚"))
			_refresh())
		buttons.add_child(drop)
		return
	var price := HBoxContainer.new()
	price.add_child(UiKit.label("賣價：", 16, UiKit.TEXT))
	price.add_child(UiKit.gold_label(FishLife.sale_value(f), 16))
	col.add_child(price)
	var sell := UiKit.button("賣出", 16, "red")
	sell.name = "SaleGo"
	sell.custom_minimum_size = Vector2(110, 44)
	sell.pressed.connect(func():
		var got := Profile.sell_from_tank(i) if place == "tank" else Profile.sell_fish(place, i)
		Sfx.play("coins", -4.0)
		_close_sale()
		_show_toast("賣出 %s +%d" % [f.get("name", "魚"), got])
		_refresh())
	buttons.add_child(sell)
	if place == "box" and Profile.fish_box.size() > 1 and Profile.box_sellable() > 1:
		var all := UiKit.button("魚桶全部賣出 +%d" % Profile.box_worth(), 15)
		all.name = "SellAll"
		all.custom_minimum_size = Vector2(180, 44)
		all.pressed.connect(func():
			var got := Profile.sell_box_all()
			Sfx.play("coins", -4.0)
			_close_sale()
			_show_toast("全部賣出 +%d" % got)
			_refresh())
		buttons.add_child(all)


func _spacer() -> void:
	var s := Control.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pane.add_child(s)


## User request: buying asks where the thing goes - put it on (gear), in
## the bag, or in the warehouse - and, for what stacks, how many.
var _dialog: Control


## Shows a thing on the right (user request: tapping one shows what it
## is): its tooltip; and, when it's for sale and affordable, how many and
## where to (`note` explains when it isn't).
func buy_dialog(id: String, cost: int, note := "") -> void:
	_clear_pane()
	_selected = id
	_dialog = _pane
	var def := Items.def(id)
	var rarity := UiKit.item_rarity(id)
	var stackable := Items.stack_of(id) > 1
	var most := mini(20, Profile.gold / maxi(cost, 1)) if stackable else (1 if Profile.gold >= cost else 0)
	var can_buy := note == "" and most >= 1
	if note == "" and most < 1:
		note = "金幣不夠（要 %d，持有 %d）" % [cost, Profile.gold]
	var kind := "%s %s" % [UiKit.rarity_name(rarity), Items.TABS.get(def.get("tab", ""), "")]
	_head(Items.icon(id), def.get("name", id), rarity, kind, ItemBoard.desc_lines(id))
	if cost > 0:
		var price := HBoxContainer.new()
		price.add_child(UiKit.label("價格：", 15, UiKit.TEXT))
		price.add_child(UiKit.gold_label(cost, 15))
		if stackable:
			price.add_child(UiKit.label("（擁有 %d）" % Profile.owned(id), 14, UiKit.DIM))
		_pane.add_child(price)
	_spacer()
	if not can_buy:
		var why := UiKit.label(note, 15, Color(1.0, 0.7, 0.5))
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		why.custom_minimum_size.x = 320
		_pane.add_child(why)
		return
	var amount := [1]
	var total := UiKit.label("", 16, UiKit.GOLD_BRIGHT)
	var show_total := func(): total.text = "共 %d 金幣（持有 %d）" % [cost * amount[0], Profile.gold]
	if stackable and most > 1:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.add_child(UiKit.label("數量", 15, UiKit.DIM))
		var slider := HSlider.new()
		slider.name = "Amount"
		slider.min_value = 1
		slider.max_value = most
		slider.step = 1
		slider.value = 1
		slider.custom_minimum_size = Vector2(150, 30)
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var shown := UiKit.label("1", 18, UiKit.GOLD_BRIGHT)
		shown.custom_minimum_size.x = 28
		slider.value_changed.connect(func(v):
			amount[0] = int(v)
			shown.text = str(int(v))
			show_total.call())
		var less := UiKit.button("－", 18)
		less.custom_minimum_size = Vector2(40, 38)
		less.pressed.connect(func(): slider.value -= 1)
		var more := UiKit.button("＋", 18)
		more.custom_minimum_size = Vector2(40, 38)
		more.pressed.connect(func(): slider.value += 1)
		for c in [less, slider, more, shown]:
			row.add_child(c)
		_actions.add_child(row)
	show_total.call()
	_actions.add_child(total)
	_actions.add_child(UiKit.label("買了要放到哪裡？", 15, UiKit.TEXT))
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 6)
	var places := []
	if def.get("slot", "") != "":
		places.append(["直接裝備", "equip"])
	places.append(["放進背包", "bag"])
	places.append(["放進倉庫", "storage"])
	for p in places:
		var b := UiKit.button(p[0], 15, "red")
		b.name = "To_" + p[1]
		b.custom_minimum_size = Vector2(0, 46)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var where: String = p[1]
		b.pressed.connect(func():
			buy(id, amount[0], where)
			_reselect(id))
		acts.add_child(b)
	_actions.add_child(acts)


## After buying: the wares again (prices, counts, what's owned) and the
## same thing shown.
func _reselect(id: String) -> void:
	_refresh()
	var card: Button = _grid.get_node_or_null("Card_" + id)
	if card != null:
		card.pressed.emit()


## Buys `n` of `id` and puts them `where` ("equip", "bag" or "storage").
func buy(id: String, n: int, where: String) -> int:
	var bought := 0
	for i in n:
		var ok := false
		if id.begins_with("lure_"):
			ok = Profile.buy_lure(id.substr(5))
		elif id.begins_with("live_"):
			ok = Profile.buy_live_bait(id.substr(5))
		elif id == "battery":
			ok = Profile.buy_battery()
		elif id == "flashlight":
			ok = Profile.buy_flashlight()
		elif Profile.WEAPONS.has(id):
			ok = Profile.buy_weapon(id)
		elif id == "net":
			ok = Profile.buy_net()
		elif id == "oxy_box":
			ok = Profile.buy_oxy_box()
		elif id == "fish_clasp":
			ok = Profile.buy_fish_clasp()
		elif id == "shovel":
			ok = Profile.buy_shovel()
		elif id == "ammo":
			ok = Profile.buy_ammo()
		elif Profile.USABLES.has(id):
			ok = Profile.buy_usable(id)
		elif id.begins_with("rod_"):
			var tier := int(id.substr(4))
			ok = Profile.buy_rod(tier)
		if not ok:
			break
		bought += 1
	if bought == 0:
		if not Profile.storage_room(id):
			_show_toast("倉庫滿了，先整理一下再買")
		return 0
	Sfx.play("coins", -4.0)
	var note := ""
	match where:
		"equip":
			Profile.equip(id)
			note = "已裝備"
		"bag":
			var packed := Profile.to_bag(id, bought)
			note = "放進背包 %d 個" % packed
			if packed < bought:
				note += "，放不下的 %d 個放進倉庫" % (bought - packed)
		_:
			note = "放進倉庫"
	_show_toast("購得 %s ×%d：%s" % [Items.name_of(id), bought, note])
	return bought


## A line along the top that fades (an MMO's "you receive" message).
func _show_toast(text: String) -> void:
	_toast.text = text
	if _toast_tween != null:
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.6)


func _close_dialog() -> void:
	_clear_pane()
	_dialog = null


func _on_back_pressed() -> void:
	UiKit.page_back(self)


## A ware's picture in a slot, ringed by its rarity.
class WareIcon extends Control:
	var id := ""
	var texture: Texture2D
	## A fish's (not worked out from its id).
	var rarity := ""

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var rarity := self.rarity if self.rarity != "" else \
			("common" if id.begins_with("up_") or id == "lamp" or id == "" else UiKit.item_rarity(id))
		# Its square icon (the MMO look) where it has one.
		var square := Items.square_icon(id)
		UiKit.draw_slot(self, r, rarity, false, square)
		if texture == null or square != null:
			return
		var room := r.grow(-7.0)
		var long := float(texture.get_width()) / texture.get_height()
		if long > 2.2:
			var diag := room.size.length() * 0.95
			var sz := Vector2(diag, diag / long)
			draw_set_transform(room.get_center(), -atan2(room.size.y, room.size.x))
			draw_texture_rect(texture, Rect2(-sz / 2.0, sz), false)
			draw_set_transform(Vector2.ZERO)
		else:
			var k := minf(room.size.x / texture.get_width(), room.size.y / texture.get_height())
			var sz := Vector2(texture.get_size()) * k
			draw_texture_rect(texture, Rect2(room.get_center() - sz / 2.0, sz), false)


## The drag board of 收購: a tap on a thing in the bag opens its sale; let go
## on the vendor's window and it's offered.
class SellBoard extends ItemBoard:
	var shop

	func card(source: Dictionary) -> void:
		# (the lists' cards are buttons: a tap on one is its own - _fill_sell_pane)
		if source.get("from", "") in ["storage", "fish"]:
			return
		var sale := _sale_of(source)
		if not sale.is_empty():
			shop._sell_modal(sale)
		else:
			super.card(source)

	func move(source: Dictionary, target: Dictionary, count := -1) -> bool:
		if target.get("to", "") == "sell":
			var sale := _sale_of(source)
			if sale.is_empty():
				return false
			shop._sell_modal(sale)
			return true
		return super.move(source, target, count)

	## What's held, as a sale (_sell_modal's source): the bag's things and fish, the warehouse's
	## things, the tank's, the bucket's and the warehouse's fish - {} for anything else.
	static func _sale_of(source: Dictionary) -> Dictionary:
		match source.get("from", ""):
			"bag", "storage":
				return source
			"pack_fish":
				return {"from": "fish", "list": "pack", "index": source.index}
			"fish":
				return {"from": "fish", "list": source.list, "index": source.index}
		return {}


## The vendor's window as a place to drop on (a green frame when a thing's
## held over it).
class SellZone extends Control:
	var _lit := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func target_at(_global: Vector2) -> Dictionary:
		return {"to": "sell"}

	func hover(source: Dictionary, at: Vector2) -> void:
		var lit: bool = not source.is_empty() and source.get("from", "") in ["bag", "pack_fish", "storage", "fish"] and get_global_rect().has_point(at)
		if lit != _lit:
			_lit = lit
			queue_redraw()

	func _draw() -> void:
		if _lit:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.4, 1.0, 0.5, 0.1))
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.4, 1.0, 0.5, 0.7), false, 3.0)
