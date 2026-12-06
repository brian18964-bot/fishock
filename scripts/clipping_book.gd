class_name ClippingBook
extends Control

## User request (12/6, "開始執行" - "撿到後：收進營地的剪報冊，依年代排；點開看整張頁面"): the camp's 剪報冊 - the
## written records picked up on the maps (Profile.news), oldest first under their stretch of years, each one's
## line its year, its headline and what it was written on, 未讀 till its page has been opened whole, 主線 on the
## story's 40 (docs/MAIN_STORY_OUTLINE.md section 11). Picked, its page beside the list; tapped, the page whole
## over the screen (read_page) - fitted, or tapped again as wide as the screen, dragged up and down - and it's
## read. Opened from the camp's menu, or the papers on the drum by the fire (CampStage "clippings"); the reminder
## after a chapter (TitleScreen._news_reminder) opens it on that chapter's core records (meta "tab": "chapter_<n>").

## The stretches of years the list is in (a record's chapter 7A..12C - its first number).
const ERAS := [[7, "西元前"], [8, "西元 1～1399 年"], [9, "西元 1400～1799 年"], [10, "西元 1800～1945 年"],
	[11, "西元 1946～2040 年"], [12, "西元 2041 年以後"]]
## The page's picture (px, as made: assets/ui/news/<id>.jpg).
const PAGE_SIZE := Vector2(896, 1184)
const UNREAD := Color(0.95, 0.45, 0.32)

var _list: VBoxContainer
var _count: Label
var _pic: TextureRect
var _title: Label
var _hint: Label
var _rows := {}
var _selected := ""
## The page open whole (null when it isn't), and whether it's as wide as the screen.
var viewer: Control = null
var _wide := false


func _ready() -> void:
	_build()
	_rebuild()
	var tab := str(get_meta("tab", ""))
	var first := ""
	if tab.begins_with("chapter_"):
		var core := Newspapers.core_of_chapter(int(tab.substr(8))).filter(func(i): return Profile.news_found(str(i)))
		first = str(core[0]) if not core.is_empty() else ""
	if first == "":
		var unread := found().filter(func(i): return not Profile.news_read(str(i)))
		first = str(unread[0]) if not unread.is_empty() else (str(found()[0]) if not found().is_empty() else "")
	if first != "":
		select(first)


## The records found, oldest first.
static func found() -> Array:
	var out := []
	for e: Dictionary in Newspapers.all():
		if Profile.news_found(str(e.id)):
			out.append(str(e.id))
	return out


func _build() -> void:
	UiKit.page_chrome(self, func(): UiKit.page_back(self), "BackButton")
	var made := UiKit.window("剪報冊")
	var book: PanelContainer = made[0]
	var col: VBoxContainer = made[1]
	book.name = "Book"
	book.position = Vector2(14, 56)
	book.custom_minimum_size = Vector2(932, 474)
	book.size = book.custom_minimum_size
	_count = UiKit.label("", 15, UiKit.DIM)
	_count.name = "Count"
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_count)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var scroll := DragScroll.new()
	scroll.name = "ListScroll"
	scroll.custom_minimum_size = Vector2(500, 386)
	_list = VBoxContainer.new()
	_list.name = "List"
	_list.add_theme_constant_override("separation", 3)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	row.add_child(scroll)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(380, 386)
	right.add_theme_constant_override("separation", 4)
	_title = UiKit.label("", 15, UiKit.GOLD, true)
	_title.name = "PageTitle"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.custom_minimum_size.x = 380
	right.add_child(_title)
	_pic = TextureRect.new()
	_pic.name = "Page"
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.custom_minimum_size = Vector2(380, 330)
	_pic.mouse_filter = Control.MOUSE_FILTER_STOP
	_pic.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_pic.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and _selected != "":
			read_page(_selected))
	right.add_child(_pic)
	_hint = UiKit.label("點頁面，看整張", 13, UiKit.DIM)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(_hint)
	row.add_child(right)
	col.add_child(row)
	add_child(book)


func _rebuild() -> void:
	for c in _list.get_children():
		c.queue_free()
	_rows.clear()
	var ids := found()
	_count.text = "已收進 %d 份紀錄（各地共 %d 份）%s" % [ids.size(), Newspapers.all().size(),
		"　未讀 %d 份" % Profile.news_unread() if Profile.news_unread() > 0 else ""]
	if ids.is_empty():
		var none := UiKit.label("還沒有收進任何紀錄。\n水邊、路旁，偶爾會有很久以前留下的紙張或石板，撿起來帶回營地吧。", 15, UiKit.TEXT)
		none.name = "Empty"
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size.x = 470
		_list.add_child(none)
		_title.text = ""
		_hint.visible = false
		return
	_hint.visible = true
	for era in ERAS:
		var mine := ids.filter(func(i): return int(str(Newspapers.find(str(i)).chapter).to_int()) == int(era[0]))
		if mine.is_empty():
			continue
		var head := UiKit.label("%s（%d）" % [era[1], mine.size()], 16, UiKit.GOLD, true)
		head.name = "Era_%d" % int(era[0])
		_list.add_child(head)
		for id in mine:
			_list.add_child(_row(str(id)))


## One record's line: a button, its year, headline, what it's written on, and its marks.
func _row(id: String) -> Button:
	var e := Newspapers.find(id)
	var b := Button.new()
	b.name = "Row_" + id
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(480, 40)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.3)
	box.set_corner_radius_all(3)
	var lit := box.duplicate() as StyleBoxFlat
	lit.bg_color = Color(0.5, 0.36, 0.08, 0.5)
	lit.border_color = UiKit.GOLD
	lit.set_border_width_all(1)
	b.add_theme_stylebox_override("normal", box)
	b.add_theme_stylebox_override("hover", lit)
	b.add_theme_stylebox_override("pressed", lit)
	b.set_meta("boxes", [box, lit])
	b.pressed.connect(func(): select(id))
	var line := HBoxContainer.new()
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 8
	line.offset_right = -6
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 8)
	var year := UiKit.label(str(e.get("year_label", "")), 13, UiKit.DIM)
	year.custom_minimum_size.x = 132
	year.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	year.clip_text = true
	line.add_child(year)
	var words := UiKit.label(str(e.get("headline", "")), 15, UiKit.TEXT)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	words.clip_text = true
	line.add_child(words)
	if Newspapers.is_core(id):
		line.add_child(UiKit.label("主線", 12, UiKit.GOLD_BRIGHT, true))
	if not Profile.news_read(id):
		var dot := UiKit.label("未讀", 12, UNREAD, true)
		dot.name = "Unread"
		line.add_child(dot)
	for c in line.get_children():
		(c as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(line)
	_rows[id] = b
	return b


## Shows `id`'s page beside the list.
func select(id: String) -> void:
	if not Profile.news_found(id):
		return
	_selected = id
	var e := Newspapers.find(id)
	_title.text = "%s　〈%s〉　%s" % [str(e.get("year_label", "")), str(e.get("headline", "")), str(e.get("medium", ""))]
	_pic.texture = load(Newspapers.page_path(id)) as Texture2D
	for k: String in _rows:
		var boxes: Array = (_rows[k] as Button).get_meta("boxes")
		(_rows[k] as Button).add_theme_stylebox_override("normal", boxes[1] if k == id else boxes[0])


## The page `id` whole over the screen - read now.
func read_page(id: String) -> void:
	if viewer != null or not Profile.news_found(id):
		return
	Profile.read_news(id)
	var unread: Node = (_rows[id] as Node).find_child("Unread", true, false) if _rows.has(id) else null
	if unread != null:
		unread.queue_free()
	_count.text = "已收進 %d 份紀錄（各地共 %d 份）%s" % [found().size(), Newspapers.all().size(),
		"　未讀 %d 份" % Profile.news_unread() if Profile.news_unread() > 0 else ""]
	Sfx.play("ui_open", -8.0)
	viewer = ColorRect.new()
	viewer.name = "PageViewer"
	(viewer as ColorRect).color = Color(0, 0, 0, 0.88)
	viewer.set_anchors_preset(Control.PRESET_FULL_RECT)
	viewer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(viewer)
	var scroll := DragScroll.new()
	scroll.name = "PageScroll"
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	viewer.add_child(scroll)
	var holder := CenterContainer.new()
	holder.name = "Holder"
	holder.custom_minimum_size = Vector2(960, 540)
	scroll.add_child(holder)
	var page := TextureRect.new()
	page.name = "WholePage"
	page.texture = load(Newspapers.page_path(id)) as Texture2D
	page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page.stretch_mode = TextureRect.STRETCH_SCALE
	page.mouse_filter = Control.MOUSE_FILTER_STOP
	page.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and not scroll.is_scrolling():
			zoom(not _wide))
	holder.add_child(page)
	var close := UiKit.button("關閉", 15)
	close.name = "ClosePage"
	close.custom_minimum_size = Vector2(80, 36)
	close.position = Vector2(866, 10)
	close.pressed.connect(close_page)
	viewer.add_child(close)
	var tip := UiKit.label("點頁面放大／縮小，放大後上下拖動", 13, UiKit.DIM)
	tip.position = Vector2(14, 16)
	viewer.add_child(tip)
	zoom(false)


## The open page fitted on the screen, or (`wide`) as wide as it, to be dragged up and down.
func zoom(wide: bool) -> void:
	if viewer == null:
		return
	_wide = wide
	var page := viewer.find_child("WholePage", true, false) as TextureRect
	var holder := viewer.find_child("Holder", true, false) as Control
	var size := Vector2(900.0, 900.0 * PAGE_SIZE.y / PAGE_SIZE.x) if wide else Vector2(520.0 * PAGE_SIZE.x / PAGE_SIZE.y, 520.0)
	page.custom_minimum_size = size
	holder.custom_minimum_size = Vector2(960, maxf(540.0, size.y + 20.0))
	(viewer.find_child("PageScroll", true, false) as ScrollContainer).scroll_vertical = 0


func close_page() -> void:
	if viewer != null:
		viewer.queue_free()
		viewer = null
		Sfx.play("ui_close", -8.0)


## (Esc on a keyboard closes the page open whole)
func _unhandled_input(event: InputEvent) -> void:
	if viewer != null and event.is_action_pressed("ui_cancel"):
		close_page()
		get_viewport().set_input_as_handled()
