class_name BookShelf
extends Control

## User request (12/8, "5A": the books only in the human world, "收進營地看得見的書架"): the camp's 書架 page - the
## 18 classics (Books) in their slots, the found ones in their covers, the rest dark with the chapter they lie in
## (no more than that: they're found by going round the houses); a found one picked, its cover large beside them,
## its title, author, field and what it's about - and it's been looked at (Profile.read_book). Opened from the shelf
## by the camp's tent (CampStage "bookshelf") or the camp's menu. What a book does is still the user's to decide.

const COLS := 6
const SLOT := Vector2(70, 96)
const UNREAD := Color(0.95, 0.45, 0.32)

var _grid: GridContainer
var _count: Label
var _cover: TextureRect
var _title: Label
var _meta: Label
var _blurb: Label
var _slots := {}
var _selected := ""


func _ready() -> void:
	_build()
	_rebuild()
	var found := found_ids()
	var unread := found.filter(func(i): return not Profile.book_read(str(i)))
	if not found.is_empty():
		select(str(unread[0]) if not unread.is_empty() else str(found[0]))


## The books found, in the shelf's order (by chapter).
static func found_ids() -> Array:
	return Books.shelf_order().filter(func(b): return Profile.book_found(str(b.id))).map(func(b): return str(b.id))


func _build() -> void:
	UiKit.page_chrome(self, func(): UiKit.page_back(self), "BackButton")
	var made := UiKit.window("書架")
	var win: PanelContainer = made[0]
	var col: VBoxContainer = made[1]
	win.name = "Shelf"
	win.position = Vector2(14, 56)
	win.custom_minimum_size = Vector2(932, 474)
	win.size = win.custom_minimum_size
	_count = UiKit.label("", 15, UiKit.DIM)
	_count.name = "Count"
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_count)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	_grid = GridContainer.new()
	_grid.name = "Grid"
	_grid.columns = COLS
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 10)
	row.add_child(_grid)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(420, 386)
	right.add_theme_constant_override("separation", 6)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	_cover = TextureRect.new()
	_cover.name = "Cover"
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cover.custom_minimum_size = Vector2(190, 260)
	top.add_child(_cover)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 6)
	words.custom_minimum_size.x = 214
	_title = UiKit.label("", 22, UiKit.GOLD, true)
	_title.name = "Title"
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.custom_minimum_size.x = 214
	words.add_child(_title)
	_meta = UiKit.label("", 14, UiKit.DIM)
	_meta.name = "Meta"
	_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_meta.custom_minimum_size.x = 214
	words.add_child(_meta)
	top.add_child(words)
	right.add_child(top)
	_blurb = UiKit.label("", 15, UiKit.TEXT)
	_blurb.name = "Blurb"
	_blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_blurb.custom_minimum_size.x = 410
	right.add_child(_blurb)
	row.add_child(right)
	col.add_child(row)
	add_child(win)


func _rebuild() -> void:
	for c in _grid.get_children():
		c.queue_free()
	_slots.clear()
	var found := found_ids()
	_count.text = "書架上有 %d 本書（共 %d 本）" % [found.size(), Books.all().size()]
	for b: Dictionary in Books.shelf_order():
		_grid.add_child(_slot(str(b.id)))
	if found.is_empty():
		_title.text = ""
		_meta.text = ""
		_blurb.text = "書架還是空的。\n第 7 章起，人類住過的地方，屋子牆邊偶爾會有他們留下的書，撿起來帶回營地吧。"


## One book's slot: its cover if found (未讀 till looked at), else dark with the chapter it lies in.
func _slot(id: String) -> Control:
	var b := Button.new()
	b.name = "Slot_" + id
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = SLOT
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.35)
	box.border_color = Color(0.4, 0.32, 0.18)
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	var lit := box.duplicate() as StyleBoxFlat
	lit.border_color = UiKit.GOLD_BRIGHT
	lit.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", box)
	b.add_theme_stylebox_override("hover", lit)
	b.add_theme_stylebox_override("pressed", lit)
	b.set_meta("boxes", [box, lit])
	if Profile.book_found(id):
		var pic := TextureRect.new()
		pic.texture = load(Books.cover_path(id)) as Texture2D
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		pic.offset_left = 3
		pic.offset_top = 3
		pic.offset_right = -3
		pic.offset_bottom = -3
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(pic)
		if not Profile.book_read(id):
			var dot := UiKit.label("未讀", 11, UNREAD, true)
			dot.name = "Unread"
			dot.position = Vector2(4, SLOT.y - 20)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(dot)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.pressed.connect(func(): select(id))
	else:
		var q := UiKit.label("？\n第 %d 章" % Books.chapter_of(id), 13, Color(UiKit.DIM, 0.7))
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.set_anchors_preset(Control.PRESET_FULL_RECT)
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(q)
	_slots[id] = b
	return b


## The book `id` beside the shelf - looked at now.
func select(id: String) -> void:
	if not Profile.book_found(id):
		return
	_selected = id
	var b := Books.find(id)
	_cover.texture = load(Books.cover_path(id)) as Texture2D
	_title.text = "《%s》" % str(b.get("title", ""))
	var latin := str(b.get("latin", ""))
	_meta.text = "%s\n%s%s" % [str(b.get("author", "")), str(b.get("field", "")), ("\n" + latin) if latin != "" else ""]
	_blurb.text = str(b.get("blurb", ""))
	Profile.read_book(id)
	for k: String in _slots:
		var boxes: Array = (_slots[k] as Button).get_meta("boxes")
		(_slots[k] as Button).add_theme_stylebox_override("normal", boxes[1] if k == id else boxes[0])
	var dot := (_slots[id] as Node).get_node_or_null("Unread") if _slots.has(id) else null
	if dot != null:
		dot.queue_free()
