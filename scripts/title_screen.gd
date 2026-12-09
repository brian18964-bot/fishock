class_name TitleScreen
extends Control

## The main screen. User request: like a mobile game's - the player's own
## character in 3D, the shop, the character's equipment, single player and
## multiplayer; the settings as a gear in the top-right corner; the fish
## log inside the fish tank.
## And (user request: an MMO look, everything out of the game in 3D as far
## as it goes) it's a camp at night, like an MMO's character select -
## CampStage. User request (the camp rebuilt): no list - the camp's things
## are the menu. Each has a faint gold rim; pressed (or hovered) it lights
## up with its name, and a tap opens its page over the camp while the
## camera glides to it:
##   the crate and the backpack by it 倉庫 (warehouse), the tent 角色
##   (equipment), the cut drum 魚缸 (fish tank), the merchant's
##   stall or his boat 商人 (shop)
##   the character: it lives there on its own (CampLife - by its
##                spirit); tap it and it waves (nods, talks...)
##   bottom:      出發夜釣 (a run), 多人連線 (not yet - says so)
##   top left:    the player's card - name, spirit
##   top right:   gold, the settings (a gear)
## 出發夜釣 sets out (user request): the character takes the lamp from the
## drum and heads off as the camp fades into the run; back from one it comes out of the stone (escaped) or wakes
## by the fire (lost). A tap skips either.
## Between runs, so the day timer is stopped here (GameState.reset_run).
## With the 3D camp off (settings; for weak phones) it's the old stage - the
## character on its stone before a dark wall - and the camp's list on the
## right stands in for the things.

## The camp's picture is drawn at this many times the screen's own size
## (user report, the camp's pages slow on a phone: there its own size, no MSAA -
## set when the camp's built).
static var RENDER_SCALE := 1.5
const ENTRIES := [
	["warehouse", "倉庫", "res://assets/sprites/icons/battery.png"],
	["equipment", "裝備", ""],
	["bag", "背包", ""],
	["fish_tank", "魚缸", ""],
	["shop", "商店", "res://assets/sprites/icons/lamp.png"],
	# (user request, 12/6: the records found on the maps, read back here)
	["clippings", "剪報冊", ""],
	# (user request, 12/8 "5A": the books found in the human world, on their shelf)
	["bookshelf", "書架", ""],
]

var _stage: CampStage
var _viewport: SubViewport
var _viewer: CharacterViewer
var _home: Control
var _page: Control
var _purse: PanelContainer
var _card: PanelContainer
var _entries := {}
var _drag := false
var _drag_moved := 0.0
## The camp's thing under the finger (or the mouse), lit, its name shown.
var _spot := ""
var _press_spot := ""
var _spot_label: Label
var _near_label: Label
var _croc_bubble: PanelContainer
var _near := ""
## The page a tap asked for, opened when the character's done its bit
## there (CampLife.act_on) - or at once, tapped again.
var _asked_page := ""
var _asked_tab := ""
## The card's name line (釣客・<the character>).
var _who: Label
## The new character's name shows over the fire this long (s).
const NAME_TIME := 1.6
var _name_time := 0.0
## A drag this long (px) is a swipe; the view moves this far a pixel (m,
## about the ground under the finger at the camp's middle).
const SWIPE_FROM := 12.0
const SWIPE_METRES := 0.012
## A set piece playing (setting out, coming home): a tap skips it.
var _scene_piece := ""
var _skip_hint: Label
var _fade: ColorRect
var _setting_off := false
var _crickets: CampCrickets
## A browser lets a page make sound once it has been touched: after the
## first tap (tap_to_start) the camp needn't ask again this session.
static var sound_unlocked := false


## A menu needn't draw at 60 frames a second: half that saves a phone's
## battery (and heat) while the camp's on screen.
const MENU_FPS := 30


func _ready() -> void:
	# The camp plays by no level's rules (the journey page sets the next).
	Campaign.clear()
	GameState.reset_run()
	Engine.max_fps = MENU_FPS
	# The camp's sound (user request, the MMO feel): the fire and the night,
	# and a lute.
	Sfx.ambience("amb_camp")
	Sfx.music("music_camp")
	# Its crickets come and go on their own (user feedback).
	_crickets = CampCrickets.new()
	_crickets.name = "Crickets"
	add_child(_crickets)
	# User request (the characters join as the game goes): one not joined (a save from before)
	# travels no more - the black cat does.
	if not Campaign.character_open(Profile.character):
		Profile.choose_character(Campaign.FIRST_CHARACTER)
	# User request (the web build's size): the one travelling may be a
	# character whose pack isn't fetched yet (CharacterPacks) - that first,
	# behind a cover saying so; failing that (offline), the first character.
	if not CharacterPacks.has(Profile.character):
		var cover := CharacterPacks.cover(self, Profile.character)
		var got: bool = await CharacterPacks.wait_for(Profile.character)
		cover.queue_free()
		if not got:
			Profile.character = Profile.CHARACTERS[0][0]
	_build()
	# User report: on the web the camp was silent until something was
	# tapped - browsers keep a page quiet until it's touched. The first time
	# in, a tap anywhere lets the sound in.
	if OS.has_feature("web") and not sound_unlocked:
		tap_to_start()
	Profile.gold_updated.connect(func(_g): _refresh())
	Profile.profile_changed.connect(_refresh)
	_refresh()
	# The minutes rested here since last time (the game closed too).
	Profile.arrive_at_camp()
	var back := GameState.last_return
	GameState.last_return = ""
	if _stage != null and back != "":
		_come_home(back)
	if not Profile.weak_news.is_empty():
		_weak_alert()
	elif not Profile.tank_news.is_empty():
		_tank_news()
	# User request: the fortune fish in the tank have sent gold meanwhile.
	var sent := Profile.settle_fortune()
	if sent > 0:
		var note := MenuStyle.notice(self, "財神送來金幣", ["魚缸裡的財神魚送來了 %d 金幣" % sent])
		note.name = "FortuneNews"
	# (anyone who's earned their place since - joined, and said so)
	var joined := Campaign.check_characters()
	if not joined.is_empty():
		_joined_news(joined)
	# (a chapter through since: its core records pointed to - after Willow's words, if she has any: the
	# first morning's, the first return's, the chapter's last; StoryLines)
	var chapters := Profile.take_news_reminders()
	var words := StoryLines.camp_words(back != "")
	# (user request, 12/9 "AC合併 也把放魚加進去": the old turtle here for the opening and the ending - doing what its
	# words cue - and staying on by the fire after it; CampTurtle)
	var turtle: CampTurtle = _stage.add_turtle(StoryLines.turtle_at_camp(words)) if _stage != null else null
	if not words.is_empty():
		var say := WillowSay.open(self, words)
		if turtle != null:
			turtle.listen(say)
			say.finished.connect(func():
				if is_instance_valid(turtle) and turtle.mode == "ending":
					turtle.settle())
		if not chapters.is_empty():
			say.finished.connect(func(): _news_reminder(chapters))
	elif not chapters.is_empty():
		_news_reminder(chapters)


## User request (12/6, "整章通過後提醒你讀這章的核心紀錄，不會卡關"): a chapter through for the first time, the
## records its story is understood by (Newspapers.core_of_chapter) - the ones found, to read in the 剪報冊; the
## others only where they still lie (nothing's handed over, nothing waits on them).
func _news_reminder(chapters: Array) -> Control:
	var ch := int(chapters.max())
	var core := Newspapers.core_of_chapter(ch)
	var got := core.filter(func(i): return Profile.news_found(str(i)))
	var lines := ["第 %d 章「%s」走完了。這一章的事，下面這些紀錄能說得更清楚（已收進 %d / %d 份）：" % [ch,
		str(Campaign.chapter(ch).get("name", "")), got.size(), core.size()]]
	for id in core:
		var e := Newspapers.find(str(id))
		if Profile.news_found(str(id)):
			lines.append("・〈%s〉%s" % [str(e.headline), "" if Profile.news_read(str(id)) else "（未讀）"])
		else:
			var b := Newspapers.branch_of(str(id))
			lines.append("・還沒撿到：在 %s %s" % [b, str(Campaign.level(b).get("name", ""))])
	var note := MenuStyle.notice(self, "剪報冊", lines)
	note.name = "NewsReminder"
	if not got.is_empty():
		var go := UiKit.button("打開剪報冊", 16, "red")
		go.name = "OpenClippings"
		go.custom_minimum_size = Vector2(160, 42)
		go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		go.pressed.connect(func():
			note.queue_free()
			open_page("clippings", "chapter_%d" % ch))
		note.get_child(0).get_child(0).add_child(go)
	return note


## User request (12/9, "AC合併": after the story the old turtle stays by the fire): tapped, a word from it (one of
## StoryLines.AFTER), and the chapters' last words to read again, or the clippings book (the core records).
func _turtle_talk() -> Control:
	var t: CampTurtle = _stage.turtle if _stage != null else null
	var note := MenuStyle.notice(self, StoryLines.WILLOW, [t.word() if t != null else StoryLines.AFTER[0]])
	note.name = "TurtleTalk"
	var col: Control = note.get_child(0).get_child(0)
	var again := UiKit.button("回看章末的話", 16)
	again.name = "ChapterWords"
	again.custom_minimum_size = Vector2(180, 42)
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(func():
		note.queue_free()
		_chapter_words())
	col.add_child(again)
	var book := UiKit.button("打開剪報冊", 16, "red")
	book.name = "OpenClippings"
	book.custom_minimum_size = Vector2(180, 42)
	book.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	book.pressed.connect(func():
		note.queue_free()
		open_page("clippings"))
	col.add_child(book)
	return note


## The twelve chapters' last words (StoryLines.CHAPTER_END), to read again.
func _chapter_words() -> Control:
	var lines := []
	for ch in range(1, StoryLines.LAST_CHAPTER + 1):
		lines.append("第 %d 章　%s" % [ch, StoryLines.CHAPTER_END[ch]])
	var note := MenuStyle.notice(self, "章末的話", lines)
	note.name = "ChapterWordsList"
	return note


## User request: Mr. Croc by the water talked to, as a game's quest giver is - his window (CrocTalk:
## his errands, each one's story, what it asks and pays; take it, hand over the fish, give it up).
## Closed, he's on his way along the shore again; his own errand done, he joins the characters.
func _croc_talk() -> Control:
	var talk := CrocTalk.new()
	add_child(talk)
	Sfx.play("ui_open", -6.0)
	# (user report: he wandered off with his window still open - he stays while it's up)
	if _stage != null and is_instance_valid(_stage.croc):
		_stage.croc.held = true
	talk.tree_exiting.connect(func():
		if _stage != null and is_instance_valid(_stage.croc):
			_stage.croc.release())
	talk.joined.connect(func(gold: int):
		# (he comes along from now on - and he's gone from the shore, to the fire)
		var note := MenuStyle.notice(self, "鱷魚先生", ["欸，釣客。下一趟夜釣……帶我一起去吧？",
			"鱷魚先生加入了！在營火旁就能換成牠。（+%d 金幣）" % gold])
		note.name = "CrocJoined"
		if _stage != null and _stage.croc != null:
			_stage.croc.visible = false
			_stage.croc.set_process(false)
			_stage.hotspots.erase("croc"))
	return talk


## User request (the characters join as the game goes): who's joined, and the way to them.
func _joined_news(ids: Array) -> void:
	var names := ids.map(func(c): return Profile.character_name(str(c)))
	var note := MenuStyle.notice(self, "新夥伴加入", ["%s 加入了營地！在營火旁就能換成牠。" % "、".join(names)])
	note.name = "JoinedNews"
	var go := UiKit.button("去看看", 16, "red")
	go.custom_minimum_size = Vector2(140, 42)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func():
		note.queue_free()
		open_page("character"))
	note.get_child(0).get_child(0).add_child(go)


## User request (fish tank): back from a run with fish, the main screen
## says they went in the tank - and offers to go and look.
func _tank_news() -> void:
	var names: Array = Profile.tank_news.duplicate()
	Profile.clear_tank_news()
	var shown := names.slice(0, 8)
	var line := "將 %s 放進魚缸" % "、".join(shown)
	if names.size() > shown.size():
		line += "（還有 %d 條）" % (names.size() - shown.size())
	var note := MenuStyle.notice(self, "漁獲入缸", [line])
	note.name = "TankNews"
	var go := UiKit.button("去魚缸看看", 16, "red")
	go.custom_minimum_size = Vector2(160, 42)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func():
		note.queue_free()
		open_page("fish_tank"))
	note.get_child(0).get_child(0).add_child(go)


## User request (weak fish): back from a lost night, the brought fish are weak
## - say so, and offer the tank. The countdown waits while this is open.
func _weak_alert() -> void:
	var names: Array = Profile.weak_news.duplicate()
	Profile.weak_news = []
	Profile.aging_paused = true
	var shown := names.slice(0, 8)
	var line := "%s 虛弱了！活性只剩一點，再不處理就會死亡" % "、".join(shown)
	if names.size() > shown.size():
		line += "（還有 %d 條）" % (names.size() - shown.size())
	var note := MenuStyle.notice(self, "魚虛弱了", [line, "快放進魚缸（缸裡不會再倒數），或餵活力飼料"])
	note.name = "WeakAlert"
	note.tree_exited.connect(func(): Profile.aging_paused = false)
	var go := UiKit.button("全部放進魚缸", 16, "red")
	go.custom_minimum_size = Vector2(180, 42)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(func():
		Profile.weak_to_tank()
		note.queue_free())
	note.get_child(0).get_child(0).add_child(go)


func camp_on() -> bool:
	return Profile.settings.get("camp_3d", true)


func _build() -> void:
	if camp_on():
		var low := RunView3D.low_end()
		RENDER_SCALE = 1.0 if low else 1.5
		_viewport = SubViewport.new()
		_viewport.size = Vector2i(Vector2(960, 540) * RENDER_SCALE)
		_viewport.own_world_3d = true
		_viewport.msaa_3d = Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X
		_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(_viewport)
		_stage = CampStage.new()
		_stage.name = "Camp"
		_viewport.add_child(_stage)
		# (the tank page's bucket read while the camp idles, not as the page opens - kept after;
		# then the tank's and the equipment page's pictures drawn once off the screen)
		get_tree().create_timer(3.0).timeout.connect(func():
			if is_inside_tree() and _page == null:
				Aquarium.bucket_scene())
		get_tree().create_timer(5.0).timeout.connect(_prewarm_pages)
		_stage.life.plan_done.connect(_on_piece_done)
		var view := TextureRect.new()
		view.name = "CampView"
		view.texture = _viewport.get_texture()
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		view.stretch_mode = TextureRect.STRETCH_SCALE
		view.set_anchors_preset(Control.PRESET_FULL_RECT)
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(view)
		add_child(UiKit.vignette(0.6))
	else:
		UiKit.backdrop(self)
		_viewer = CharacterViewer.new()
		_viewer.set_anchors_preset(Control.PRESET_FULL_RECT)
		_viewer.frame_x = -0.32
		add_child(_viewer)

	_home = Control.new()
	_home.name = "Home"
	_home.set_anchors_preset(Control.PRESET_FULL_RECT)
	_home.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_home)
	_home.gui_input.connect(_on_home_input)

	# Top left: the player's card - the name, the spirit under it (user
	# request: nothing over the character's head).
	_card = PanelContainer.new()
	_card.name = "PlayerCard"
	_card.add_theme_stylebox_override("panel", UiKit.plate_box())
	_card.position = Vector2(12, 12)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card_col := VBoxContainer.new()
	card_col.add_theme_constant_override("separation", 0)
	card_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var who := UiKit.label("釣客・" + Profile.character_name(), 18, UiKit.GOLD_BRIGHT, true, 4)
	_who = who
	who.name = "Name"
	card_col.add_child(who)
	var spirit := SpiritBar.new()
	spirit.name = "Spirit"
	spirit.custom_minimum_size = Vector2(190, 16)
	card_col.add_child(spirit)
	_card.add_child(card_col)
	_home.add_child(_card)

	# Top right: gold, the settings.
	# User request: the settings as an icon, in the top right corner.
	_purse = UiKit.purse()
	_purse.position = Vector2(764, 12)
	_purse.custom_minimum_size = Vector2(126, 36)
	_home.add_child(_purse)
	var gear := GearButton.new()
	gear.name = "Settings"
	gear.position = Vector2(900, 10)
	gear.size = Vector2(44, 44)
	gear.pressed.connect(_on_settings)
	_home.add_child(gear)

	if _stage == null:
		# Right: the camp's list (only without the 3D camp - with it, the
		# camp's things are tapped).
		var made := UiKit.window("營地")
		var list: PanelContainer = made[0]
		var col: VBoxContainer = made[1]
		list.name = "CampList"
		list.position = Vector2(672, 64)
		list.custom_minimum_size = Vector2(274, 0)
		col.add_theme_constant_override("separation", 4)
		for e in ENTRIES:
			# (user request, 12/8: no 書架 till the books do something - Books.enabled)
			if e[0] == "bookshelf" and not Books.enabled:
				continue
			var b := _entry(e[0], e[1], e[2])
			b.custom_minimum_size.y = 60
			col.add_child(b)
		_home.add_child(list)
	# The name of the camp's thing under the finger.
	_spot_label = UiKit.label("", 20, UiKit.GOLD_BRIGHT, true, 5)
	_spot_label.name = "SpotLabel"
	_spot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_spot_label.custom_minimum_size = Vector2(160, 0)
	_spot_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spot_label.visible = false
	_home.add_child(_spot_label)
	# User request: the name of what the character's come near, popped up
	# over it.
	_near_label = UiKit.label("", 17, UiKit.GOLD, true, 4)
	_near_label.name = "NearLabel"
	_near_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_near_label.custom_minimum_size = Vector2(140, 0)
	_near_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_near_label.visible = false
	_home.add_child(_near_label)
	# User request: Mr. Croc's words over his head as he says them (the scroll over him that says
	# he's something to talk about is in the 3D - CampCroc); what it is only told when he's talked to.
	_croc_bubble = PanelContainer.new()
	_croc_bubble.name = "CrocBubble"
	_croc_bubble.add_theme_stylebox_override("panel", UiKit.tooltip_box())
	_croc_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_croc_bubble.visible = false
	var said := UiKit.label("", 15, UiKit.TEXT, false, 0)
	said.name = "Said"
	said.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_croc_bubble.add_child(said)
	_home.add_child(_croc_bubble)
	# User request: the errands taken listed down the left (QuestTracker), under the traveller's card.
	var errands := QuestTracker.new(false)
	errands.position = Vector2(12, 74)
	_home.add_child(errands)

	# Bottom: play, and multiplayer (not yet).
	var play := UiKit.button("出發夜釣", 24, "red")
	play.name = "Play"
	play.custom_minimum_size = Vector2(250, 58)
	play.position = Vector2(355, 466)
	play.pressed.connect(_on_play)
	_home.add_child(play)
	# User request: the bag button, bottom right (the character page on its bag) -
	# with no 3D camp the list has it.
	if _stage != null:
		var bag := UiKit.button("背包", 18)
		bag.name = "BagButton"
		bag.custom_minimum_size = Vector2(110, 48)
		bag.position = Vector2(836, 482)
		bag.pressed.connect(func(): open_page("equipment", "bag"))
		_home.add_child(bag)
	var multi := UiKit.button("多人連線", 16)
	multi.name = "Multiplayer"
	multi.custom_minimum_size = Vector2(140, 42)
	multi.position = Vector2(14, 484)
	multi.pressed.connect(_on_multiplayer)
	_home.add_child(multi)
	var soon := UiKit.label("即將開放", 11, Color(0.6, 0.85, 1.0))
	# (under the button, clear of its words and of the button over it - it sat on them)
	soon.name = "Soon"
	soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	soon.custom_minimum_size = Vector2(140, 0)
	soon.position = Vector2(0, 43)
	multi.add_child(soon)

	_skip_hint = UiKit.label("點一下畫面跳過", 15, UiKit.DIM)
	_skip_hint.name = "SkipHint"
	_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skip_hint.custom_minimum_size = Vector2(300, 0)
	_skip_hint.position = Vector2(330, 500)
	_skip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skip_hint.visible = false
	add_child(_skip_hint)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


## An entry in the camp's list, like a character in an MMO's list: a
## picture in a slot, a gold name, a line about it under.
func _entry(page: String, title: String, icon_path: String) -> Button:
	var b := Button.new()
	b.name = "Go_" + page
	b.text = ""
	b.tooltip_text = title
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(238, 66)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.35)
	box.border_color = Color(0.32, 0.29, 0.25, 0.9)
	box.set_border_width_all(1)
	box.set_corner_radius_all(4)
	var hover := box.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.5, 0.36, 0.08, 0.5)
	hover.border_color = UiKit.GOLD
	hover.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", box)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.pressed.connect(func(): open_page("equipment", "bag") if page == "bag" else open_page(page))
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	var pic := EntryIcon.new()
	pic.page = page
	pic.icon_path = icon_path
	pic.custom_minimum_size = Vector2(48, 48)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var words := VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(UiKit.label(title, 18, UiKit.GOLD, true))
	var sub := UiKit.label("", 13, UiKit.TEXT)
	sub.name = "Sub"
	words.add_child(sub)
	row.add_child(words)
	b.add_child(row)
	_entries[page] = b
	return b


func _refresh() -> void:
	UiKit.set_purse(_purse, Profile.gold)
	var things := 0
	for id in Profile.storage:
		things += Profile.stored(id)
	_set_sub("warehouse", "倉庫裡 %d 件" % things)
	var light := "手電筒" if Profile.has_flashlight else "煤燈"
	_set_sub("equipment", "%s・%s" % [Profile.rod().name, light])
	_set_sub("bag", "裝備、道具、使用")
	_set_sub("fish_tank", "%d / %d 條魚" % [Profile.tank.size(), Profile.TANK_SIZE])
	_set_sub("shop", "釣具、魚餌、升級")
	_set_sub("clippings", ("%d 份，未讀 %d" % [(Profile.news.found as Array).size(), Profile.news_unread()])
		if Profile.news_unread() > 0 else "%d 份紀錄" % (Profile.news.found as Array).size())


	_set_sub("bookshelf", "%d / %d 本書" % [(Profile.books.found as Array).size(), Books.all().size()])


func _set_sub(page: String, text: String) -> void:
	var b: Button = _entries.get(page)
	if b != null:
		(b.find_child("Sub", true, false) as Label).text = text


## The character's head (world), standing or sat.
func _head_point() -> Vector3:
	var rig := _stage.character
	var bone := rig.skeleton.find_bone("Head") if rig.skeleton != null else -1
	if bone < 0:
		return _stage.character_pivot.global_position + Vector3(0, 1.55, 0)
	return (rig.skeleton.global_transform * rig.skeleton.get_bone_global_pose(bone)).origin


func _process(_delta: float) -> void:
	# The lit thing's name over it. Resting at the camp (3D or not).
	Profile.rest(_delta)
	if _name_time > 0.0:
		# (the new character's name over the fire, then gone)
		_name_time -= _delta
		if _name_time <= 0.0 and _spot == "character" and _press_spot == "":
			_light("")
	if _stage != null and _home.visible:
		if _spot != "":
			var over := _stage.camera.unproject_position(_stage.label_point(_spot)) / RENDER_SCALE
			_spot_label.position = over - Vector2(_spot_label.size.x * 0.5, _spot_label.size.y)
		_near_name(_delta)
	_croc_over()


## Mr. Croc's words over him (over his scroll while it's up - CampCroc), none while a page or a
## window's open, nor while he's off screen.
func _croc_over() -> void:
	if _croc_bubble == null:
		return
	var croc: CampCroc = _stage.croc if _stage != null else null
	var shown := croc != null and is_instance_valid(croc) and croc.is_visible_in_tree() and _home.visible and _page == null \
		and find_child("CrocTalk", false, false) == null and not _stage.camera.is_position_behind(croc.words_point())
	_croc_bubble.visible = shown and croc.line != "" and croc.line_alpha > 0.0
	if not _croc_bubble.visible:
		return
	var at := _stage.camera.unproject_position(croc.words_point()) / RENDER_SCALE
	(_croc_bubble.get_node("Said") as Label).text = croc.line
	_croc_bubble.reset_size()
	_croc_bubble.modulate.a = croc.line_alpha
	_croc_bubble.position = Vector2(at.x - _croc_bubble.size.x * 0.5, at.y - _croc_bubble.size.y - 2.0)


## What the character's near (NEAR_REACH): its name popped up over it,
## fading in and out (not while that thing's lit anyway).
const NEAR_REACH := 1.1


## What was tapped (or opened) while near it: its name kept down until the
## character's away from it (user report: sat on the log, 坐下 stayed up
## over it, in front of the character).
var _near_used := ""
var _near_reached := false


func _near_name(delta: float) -> void:
	var near := _stage.near_spot(_stage.character_pivot.global_position, NEAR_REACH)
	var page: String = near[0] if not near.is_empty() else ""
	if page == _near_used:
		_near_reached = true
	elif _near_reached:
		_near_used = ""
		_near_reached = false
	var life := _stage.life
	# (nor while it's sat or down on the ground, or the page is open)
	if page == _near_used or _page != null or (life != null and (life.seated or life.down != "")):
		page = ""
	if page != "" and page != _spot:
		if page != _near:
			_near_label.modulate.a = 0.0
		_near = page
		_near_label.text = _stage.hotspots[page].label
		_near_label.visible = true
		_near_label.modulate.a = minf(_near_label.modulate.a + delta * 3.0, 1.0)
		var over := _stage.camera.unproject_position(near[2]) / RENDER_SCALE
		_near_label.position = over - Vector2(_near_label.size.x * 0.5, _near_label.size.y)
	else:
		_near_label.modulate.a = maxf(_near_label.modulate.a - delta * 3.0, 0.0)
		if _near_label.modulate.a <= 0.0:
			_near_label.visible = false
			_near = ""


## User request: a tap on a camp thing, the character goes to it and does
## what it's for (CampLife.act_on); then its page opens. Tapped again
## meanwhile (or anything else that opens a page), it opens at once.
const PAGE_OF := {"backpack": "equipment", "sit": ""}


func _ask(spot: String) -> void:
	_near_used = spot
	_near_reached = false
	var page: String = PAGE_OF.get(spot, spot)
	# (the backpack opens the character page on its bag)
	_asked_tab = "bag" if spot == "backpack" else ""
	if _asked_page != "" and _asked_page == page:
		_open_asked()
		return
	_asked_page = page
	var acted := _stage.life.act_on(spot, _stage.hit_part, _open_asked)
	if not acted:
		_open_asked()


func _open_asked() -> void:
	var page := _asked_page
	_asked_page = ""
	if page == "journey" and _page == null and _home.visible:
		# (the 渡石: the way out - the chooser, as 出發)
		_on_play()
		return
	if page == "croc" and _page == null and _home.visible:
		_croc_talk()
		return
	if page == "turtle" and _page == null and _home.visible:
		_turtle_talk()
		return
	if page != "" and _page == null and _home.visible:
		open_page(page, _asked_tab)


## The camp's thing at `at` (screen), "" if none.
func spot_at(at: Vector2) -> String:
	return _stage.hotspot_at(at * RENDER_SCALE) if _stage != null else ""


func _light(page: String) -> void:
	_spot = page
	if _stage != null:
		_stage.highlight(page)
	_spot_label.visible = page != ""
	if page != "":
		_spot_label.text = _stage.hotspots[page].label


## A press on one of the camp's things lights it; let go on it, it opens.
## A drag anywhere swipes the view left and right (user request; it used
## to spin the character round, whatever it was doing). A tap on the
## character does nothing for now (user request: a greeting broke into
## whatever it was doing - to come back as a proper word with it).
func _on_home_input(event: InputEvent) -> void:
	if _scene_piece != "":
		# Setting out or coming home: a tap skips it.
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_stage.life.finish()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag = true
			_drag_moved = 0.0
			# The character itself before what's behind it.
			_press_spot = "" if _near_character(event.position) else spot_at(event.position)
			_light(_press_spot)
		else:
			_drag = false
			var under := spot_at(event.position)
			if _press_spot != "" and under == _press_spot and _drag_moved < 12.0:
				var page := _press_spot
				_press_spot = ""
				_light("")
				_ask(page)
				return
			_press_spot = ""
			_light(under)
	elif event is InputEventMouseMotion:
		if _drag:
			_drag_moved += absf(event.relative.x) + absf(event.relative.y)
			if _stage != null and _drag_moved >= SWIPE_FROM:
				if _press_spot != "":
					# (a swipe, not a press on that thing after all)
					_press_spot = ""
					_light("")
				_stage.pan_view(-event.relative.x * SWIPE_METRES)
		else:
			# Hovered (a mouse): lit, named.
			_light(spot_at(event.position))


## On the character: between its feet and its head, about its width.
func _near_character(at: Vector2) -> bool:
	if _stage == null:
		return false
	var feet := _stage.camera.unproject_position(_stage.character_pivot.global_position) / RENDER_SCALE
	var head := _stage.camera.unproject_position(_head_point() + Vector3(0, 0.15, 0)) / RENDER_SCALE
	var tall := maxf(feet.y - head.y, 40.0)
	var r := Rect2(Vector2((feet.x + head.x) * 0.5 - tall * 0.22, head.y), Vector2(tall * 0.44, tall))
	return r.has_point(at)


## User request: the fire opens the characters' page (CharacterPage); the
## one chosen there takes over at the fire - in the same place, doing what
## it was (sat, it stays sat), the fire flaring up - the page closes and its
## name shows over the fire a moment.
func choose_character(id: String) -> void:
	Profile.choose_character(id)
	if _stage != null:
		_stage.set_character(id)
	elif _viewer != null:
		_viewer.rig.set_character(id)
	_who.text = "釣客・" + Profile.character_name()
	close_page()
	if _stage != null:
		_spot = "character"
		_spot_label.visible = true
		_spot_label.text = Profile.character_name()
		_name_time = NAME_TIME


## User report (the camp's pages hitched the first time): the tank page's water, sand and fish,
## and the equipment page's lit character, built their shaders as the page first opened (~1.2 s
## and ~0.6 s on a phone) - drawn once, small and off the screen, while the camp idles instead.
static var _pages_warmed := false


func _prewarm_pages() -> void:
	if _pages_warmed or not is_inside_tree() or _page != null or _stage == null:
		return
	_pages_warmed = true
	var holder := Control.new()
	holder.name = "PageWarm"
	holder.position = Vector2(-4000, -4000)
	holder.size = Vector2(96, 54)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	var tank := Aquarium.new()
	tank.warm_only = true
	tank.size = Vector2(96, 54)
	holder.add_child(tank)
	tank.stock()
	var viewer := CharacterViewer.new()
	viewer.size = Vector2(54, 54)
	holder.add_child(viewer)
	for _i in 3:
		await get_tree().process_frame
	if is_instance_valid(holder):
		holder.queue_free()


## Opens a menu page over the camp: the list goes, the camera glides to the
## page's spot, the page fades in; the camp holds still under it (one
## frame drawn - cheaper on a phone) till it closes.
func open_page(page: String, tab := "") -> void:
	_asked_page = ""
	if _page != null:
		_page.queue_free()
		_page = null
	_home.visible = false
	_light("")
	Sfx.play("ui_open", -6.0)
	var p: Control = load("res://scenes/%s.tscn" % page).instantiate()
	p.set_meta("over_camp", _stage != null)
	p.set_meta("camp", self)
	if tab != "":
		p.set_meta("tab", tab)
	p.modulate.a = 0.0
	_page = p
	add_child(p)
	if _stage != null:
		_stage.life.hold(true)
		_live(true)
		_stage.go_to("warehouse" if tab == "bag" else page, true, func(): _live(false))
	var t := p.create_tween()
	t.tween_interval(0.35 if _stage != null else 0.0)
	t.tween_property(p, "modulate:a", 1.0, 0.25)


## Back from a page to the camp.
func close_page() -> void:
	if _page != null:
		_page.queue_free()
		_page = null
		Sfx.play("ui_close", -8.0)
	_home.visible = true
	_refresh()
	if _stage != null:
		_stage.life.hold(false)
		_live(true)
		_stage.go_to("home")


func _live(on: bool) -> void:
	if _viewport != null:
		_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_ONCE


func _exit_tree() -> void:
	Engine.max_fps = 0


## User request: 出發 opens the chooser - 劇情模式 (the journey page's chapters) or 自由模式
## (alone or with others, then the map) - and the run picked there sets off.
func _on_play() -> void:
	if find_child("DepartChooser", false, false) != null:
		return
	DepartChooser.open(self, self)


func depart_level(id: String) -> void:
	close_page()
	Campaign.begin_level(id)
	_on_solo()


func depart_free(curses: Array = [], theme := "", branch := "") -> void:
	close_page()
	Campaign.begin_free(curses, theme, branch)
	_on_solo()


func _on_solo() -> void:
	if _stage == null or _scene_piece != "":
		_start_run()
		return
	# User request: it sets out - the lamp from the drum, and off.
	_scene_piece = "depart"
	_light("")
	for n in ["Play", "Multiplayer", "Settings", "PlayerCard"]:
		var c := _home.get_node_or_null(n)
		if c != null:
			c.visible = false
	_skip_hint.visible = true
	_stage.life.depart()


func _on_piece_done(tag: String) -> void:
	if tag == "depart":
		_start_run()
		return
	_scene_piece = ""
	_skip_hint.visible = false


## User request: the web build's loading screen carries straight on - once
## the game's loaded, the same picture stays up with the loading bar gone
## and 輕觸畫面進入遊戲 where it was; a tap fades it away onto the camp. That
## tap is also the one the browser waits for before letting sound play.
func tap_to_start() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TapToStartLayer"
	layer.layer = 20
	add_child(layer)
	var cover := ColorRect.new()
	cover.name = "TapToStart"
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	# The loading screen's own colour and picture (project.godot's boot
	# splash, shown whole and centred as the web page shows it).
	cover.color = ProjectSettings.get_setting("application/boot_splash/bg_color", Color(0.02, 0.027, 0.043))
	cover.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(cover)
	var splash := TextureRect.new()
	splash.texture = load(ProjectSettings.get_setting("application/boot_splash/image", "res://assets/boot_splash.png"))
	splash.set_anchors_preset(Control.PRESET_FULL_RECT)
	splash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	splash.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	splash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(splash)
	# Where the loading bar was (11% up from the bottom).
	var words := UiKit.label("輕觸畫面進入遊戲", 24, Color(0.91, 0.76, 0.35), true, 5)
	words.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	words.offset_top = -86.0
	words.offset_bottom = -50.0
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.add_child(words)
	var pulse := words.create_tween().set_loops()
	pulse.tween_property(words, "modulate:a", 0.35, 1.1).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(words, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	# User report: the tap went on through to 出發夜釣 below the words (a
	# phone's touch comes again as a mouse click, and the cover had already
	# stopped catching) and opened the journey. The cover now keeps every
	# touch and click until it's gone, and goes only once the finger's up.
	var gone := [false]
	cover.gui_input.connect(func(e: InputEvent):
		if not (e is InputEventMouseButton or e is InputEventScreenTouch):
			return
		cover.accept_event()
		if e.pressed or gone[0]:
			return
		gone[0] = true
		sound_unlocked = true
		Sfx.play("ui_open", -6.0)
		var t := cover.create_tween()
		t.tween_property(cover, "modulate:a", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_callback(layer.queue_free))


## Into the run: the camp fades into the night as the character goes off
## with its lamp, then the run starts.
func _start_run() -> void:
	if _setting_off:
		return
	_setting_off = true
	_fade.color = Color(0.02, 0.03, 0.05, 0.0)
	var t := create_tween()
	t.tween_property(_fade, "color:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_crickets.set_process(false)
	t.parallel().tween_property(_crickets, "volume_db", CampCrickets.SILENT_DB, 1.1)
	t.tween_callback(func():
		Profile.leave_camp()
		GameState.start_run()
		get_tree().change_scene_to_file("res://scenes/main.tscn"))


## Back from a run (GameState.last_return): out of the stone's light, or
## waking by the fire (out of the dark).
func _come_home(how: String) -> void:
	_scene_piece = how
	_skip_hint.visible = true
	_stage.life.come_home(how)
	_fade.color = Color(0, 0, 0, 1) if how == "lost" else Color(0.75, 0.92, 1.0, 0.9)
	create_tween().tween_property(_fade, "color:a", 0.0, 1.2 if how == "lost" else 0.6)


func _on_multiplayer() -> void:
	MenuStyle.notice(self, "多人連線", ["正在開發中，敬請期待！",
		"規劃：和朋友組隊夜釣、一起湊獻祭額度、互相照亮躲避鬼魂，也能比賽誰的漁獲最值錢。"])


func _on_shop() -> void:
	open_page("shop")


func _on_equipment() -> void:
	open_page("equipment")


## User request: game settings.
func _on_settings() -> void:
	var note := MenuStyle.notice(self, "設定", ["調整遊戲中的輔助功能與畫面。"])
	note.name = "SettingsPanel"
	var col: VBoxContainer = note.get_child(0).get_child(0)
	var auto := CheckButton.new()
	auto.name = "AutoLure"
	auto.text = "丟出誘餌後，自動選最便宜的魚當下一個誘餌"
	auto.button_pressed = Profile.settings.get("auto_lure", false)
	auto.add_theme_font_size_override("font_size", 15)
	auto.focus_mode = Control.FOCUS_NONE
	auto.toggled.connect(func(on): Profile.set_setting("auto_lure", on))
	col.add_child(auto)
	col.move_child(auto, col.get_child_count() - 2)
	# User request (damage numbers): the numbers that jump up in a fight, on or off.
	var dmg := CheckButton.new()
	dmg.name = "DamageNumbers"
	dmg.text = "搏魚時顯示傷害數字"
	dmg.button_pressed = Profile.settings.get("damage_numbers", true)
	dmg.add_theme_font_size_override("font_size", 15)
	dmg.focus_mode = Control.FOCUS_NONE
	dmg.toggled.connect(func(on): Profile.set_setting("damage_numbers", on))
	col.add_child(dmg)
	col.move_child(dmg, col.get_child_count() - 2)
	var camp := CheckButton.new()
	camp.name = "Camp3D"
	camp.text = "主畫面的 3D 營地（關掉比較省電）"
	camp.button_pressed = camp_on()
	camp.add_theme_font_size_override("font_size", 15)
	camp.focus_mode = Control.FOCUS_NONE
	camp.toggled.connect(func(on):
		Profile.set_setting("camp_3d", on)
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn"))
	col.add_child(camp)
	col.move_child(camp, col.get_child_count() - 2)


func _go(page: String) -> void:
	open_page(page)


func _on_fish_log() -> void:
	open_page("fish_log")


## A round button with a gear drawn on it (the settings), in gold.
class GearButton extends Button:
	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		flat = true
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _draw() -> void:
		var c := size / 2.0
		var r := minf(size.x, size.y) / 2.0
		draw_circle(c, r, Color(0.07, 0.065, 0.06, 0.92))
		draw_arc(c, r - 1.5, 0.0, TAU, 40, Color(0.62, 0.46, 0.17), 3.0)
		draw_arc(c, r - 0.5, 0.0, TAU, 40, Color(0, 0, 0), 1.0)
		var ink := UiKit.GOLD_BRIGHT if is_hovered() or button_pressed else UiKit.GOLD
		# Teeth, ring, hole.
		var teeth := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			var rr := r * (0.62 if i % 2 == 0 else 0.48)
			teeth.append(c + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(teeth, ink)
		draw_circle(c, r * 0.4, ink)
		draw_circle(c, r * 0.18, Color(0.07, 0.065, 0.06))


## An entry's picture: its page's thing in a slot (the rod worn for 裝備,
## a fish from the tank for 魚缸).
class EntryIcon extends Control:
	var page := ""
	var icon_path := ""
	## Held here: a texture loaded only inside _draw is freed before the
	## frame's drawn (and shows white).
	var _tex: Texture2D

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		match page:
			"equipment":
				var id := "rod_%d" % Profile.rod_tier
				ItemBoard.draw_item(self, r, id, 1, null)
				return
			"bag":
				ItemBoard.draw_item(self, r, "salt", 1, null)
				return
			"clippings":
				# (the first record found, its page in the slot - or an empty slot)
				UiKit.draw_slot(self, r, "")
				var found := ClippingBook.found()
				if not found.is_empty():
					if _tex == null:
						_tex = load(Newspapers.page_path(str(found[0])))
					_pic(r, _tex)
				return
			"bookshelf":
				# (the first book found, its cover in the slot - or an empty slot)
				UiKit.draw_slot(self, r, "")
				var books := Books.all().filter(func(b): return Profile.book_found(str(b.id)))
				if not books.is_empty():
					if _tex == null:
						_tex = load(Books.cover_path(str(books[0].id)))
					_pic(r, _tex)
				return
			"fish_tank":
				var fish: Dictionary = Profile.tank[0] if not Profile.tank.is_empty() else {"id": "carp", "name": "鯉魚"}
				UiKit.draw_slot(self, r, UiKit.fish_rarity(fish))
				var ft := FishData.icon_of(fish)
				_pic(r, ft)
				return
		if _tex == null and icon_path != "":
			_tex = load(icon_path)
		# A square icon fills the slot.
		var square := _tex != null and _tex.get_width() == _tex.get_height()
		UiKit.draw_slot(self, r, "", false, _tex if square else null)
		if not square:
			_pic(r, _tex)

	func _pic(r: Rect2, tex: Texture2D) -> void:
		if tex == null:
			return
		var room := r.grow(-6.0)
		var k := minf(room.size.x / tex.get_width(), room.size.y / tex.get_height())
		var sz := Vector2(tex.get_size()) * k
		draw_texture_rect(tex, Rect2(room.get_center() - sz / 2.0, sz), false)
