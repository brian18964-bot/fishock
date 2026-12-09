class_name CampaignResults
extends ColorRect

## User request (the campaign): a level's end - its three stars (the new
## ones flare up), what each one asked and whether it was done, what was
## earned (gold, items, achievements), what happened to the fish, and the
## way on: try again, the next level, or back to the camp. Read off
## Campaign.result (Campaign.finish(), run on the same signal first).

const STAR_ON := Color(1.0, 0.82, 0.3)
const STAR_OFF := Color(0.3, 0.27, 0.23)
const INK := Color(0.23, 0.14, 0.06)
const INK_DIM := Color(0.4, 0.3, 0.2)

var success := false
var message := ""
var _stars: Control
var _t := 0.0


## Over everything else on screen (the character card, the sticks...).
const LAYER := 8


static func show_for(parent: Node, won: bool, text: String) -> CampaignResults:
	var layer := CanvasLayer.new()
	layer.name = "ResultsLayer"
	layer.layer = LAYER
	var r := CampaignResults.new()
	r.name = "CampaignResults"
	r.success = won
	r.message = text
	r.color = Color(0, 0, 0, 0.6)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(r)
	parent.add_child(layer)
	return r


func _ready() -> void:
	var res: Dictionary = Campaign.result
	var lv := Campaign.level(str(res.get("level", Campaign.level_id)))
	var scroll := PanelContainer.new()
	scroll.add_theme_stylebox_override("panel", UiKit.parchment_box())
	scroll.custom_minimum_size = Vector2(560, 0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	var head := UiKit.label("%s　%s" % [lv.get("id", ""), lv.get("name", "")], 15, INK_DIM, false, 0)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	var title := UiKit.label("通關！" if success else "失敗了", 28, Color(0.36, 0.1, 0.04) if success else Color(0.45, 0.06, 0.04), true, 0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	_stars = Control.new()
	_stars.name = "Stars"
	_stars.custom_minimum_size = Vector2(500, 58)
	_stars.draw.connect(_draw_stars)
	col.add_child(_stars)
	# Each star's condition, done or not.
	var conds: Array = [{"text": "從渡石成功離開"}]
	conds.append_array(lv.get("stars", []))
	var got: Array = res.get("stars", [false, false, false])
	var before: Array = Profile.level_stars(str(lv.get("id", "")))
	for i in conds.size():
		var done: bool = bool(got[i]) if i < got.size() else false
		var kept: bool = bool(before[i])
		var mark := "✓" if done else ("（已取得）" if kept else "✗")
		var line := UiKit.label("★%s　%s　%s" % ["★".repeat(i), str(conds[i].text), mark], 15,
			Color(0.2, 0.4, 0.1) if done or kept else INK_DIM, false, 0)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(line)
	col.add_child(UiKit.divider(420))
	# What was earned.
	var earned := []
	if int(res.get("gold", 0)) > 0:
		earned.append("金幣 +%d" % int(res.gold))
	var items: Dictionary = res.get("items", {})
	for id in items:
		earned.append("%s ×%d" % [Items.name_of(id), int(items[id])])
	if not earned.is_empty():
		var reward := UiKit.label(("首次通關獎勵：" if res.get("first_clear", false) else "獎勵：") + "、".join(earned), 16,
			Color(0.45, 0.3, 0.02), true, 0)
		reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(reward)
	if res.get("chapter_full", false):
		var full := UiKit.label("這一章全部三星！額外 +%d 金幣" % Campaign.CHAPTER_GOLD, 15, Color(0.45, 0.3, 0.02), true, 0)
		full.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(full)
	for id in res.get("achievements", []):
		var a := Campaign.achievement(id)
		var ach := UiKit.label("成就達成：%s（+%d 金幣）" % [a[2], int(a[4])], 15, Color(0.3, 0.2, 0.5), true, 0)
		ach.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(ach)
	# (user request: the characters joining as the game goes - who joined with this night)
	var joined: Array = res.get("characters", [])
	if not joined.is_empty():
		var names := joined.map(func(c): return Profile.character_name(str(c)))
		var mate := UiKit.label("新夥伴加入：%s（回營地在營火旁換角色）" % "、".join(names), 15, Color(0.12, 0.35, 0.18), true, 0)
		mate.name = "Joined"
		mate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(mate)
	if res.get("chapter_done", false):
		var nxt := Campaign.next_level(str(lv.id))
		var words := "第%d章完成！" % int(lv.chapter)
		if not nxt.is_empty():
			words += "下一章「%s」" % Campaign.chapter(int(nxt.chapter)).get("name", "")
			if not Campaign.chapter_open(int(nxt.chapter)):
				words += "需要 %d 顆星" % int(Campaign.chapter(int(nxt.chapter)).stars)
		if lv.id == "1-5":
			words += "　自由夜釣已開放"
		var done_l := UiKit.label(words, 15, INK, true, 0)
		done_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(done_l)
	# (user request, 12/6: "核心可以透過任務或是獻祭完成逃脫後給" - out by the stone, Willow hands over the branch's
	# core records)
	var given: Array = res.get("news_given", [])
	if not given.is_empty():
		var heads := given.map(func(i): return "〈%s〉" % str(Newspapers.find(str(i)).get("headline", "")))
		var given_l := UiKit.label("老龜交給你%s舊紀錄：%s（回營地在剪報冊讀）" % ["一份" if given.size() == 1 else "%d 份" % given.size(), "、".join(heads)], 14, Color(0.3, 0.22, 0.08), true, 0)
		given_l.name = "NewsGiven"
		given_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		given_l.custom_minimum_size.x = 500
		given_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(given_l)
	# (user request, 12/6: the chapter through, how many of the records its story is understood by are home -
	# the camp points to them; nothing waits on them)
	if res.has("news_core"):
		var nc: Array = res.news_core
		var news_l := UiKit.label("這一章的主線紀錄：已收進 %d / %d 份（回營地在剪報冊讀）" % [int(nc[0]), int(nc[1])], 14,
			Color(0.3, 0.22, 0.08), false, 0)
		news_l.name = "NewsCore"
		news_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(news_l)
	# (user report: the window ran off the screen's foot - the bone's line said twice, the escape's
	# words over again: on a win, only what the summary shows; a loss still says what happened)
	col.add_child(summary(success, true))
	if not success:
		var body := UiKit.label(message.strip_edges(), 14, INK_DIM, false, 0)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size.x = 500
		body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(body)
	if not success:
		var tip := UiKit.label("這一關教的是：" + str(lv.get("teach", "")), 14, INK, false, 0)
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.custom_minimum_size.x = 500
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(tip)
	# The way on.
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var retry := UiKit.button("再試一次", 17)
	retry.name = "Retry"
	retry.custom_minimum_size = Vector2(140, 46)
	retry.pressed.connect(func(): _play(str(lv.id)))
	row.add_child(retry)
	var nxt_level := Campaign.next_level(str(lv.id))
	if success and not nxt_level.is_empty() and Campaign.level_open(str(nxt_level.id)):
		var go := UiKit.button("下一關 ▶", 17, "red")
		go.name = "Next"
		go.custom_minimum_size = Vector2(150, 46)
		go.pressed.connect(func(): _play(str(nxt_level.id)))
		row.add_child(go)
	var home := UiKit.button("回營地", 17)
	home.name = "BackHome"
	home.custom_minimum_size = Vector2(130, 46)
	home.pressed.connect(func(): get_tree().change_scene_to_file(Camp3D.SCENE))
	row.add_child(home)
	col.add_child(row)
	scroll.add_child(col)
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	scroll.grow_horizontal = Control.GROW_DIRECTION_BOTH
	scroll.grow_vertical = Control.GROW_DIRECTION_BOTH
	scroll.modulate.a = 0.0
	create_tween().tween_property(scroll, "modulate:a", 1.0, 0.4)
	fit.call_deferred(scroll)


## Kept within the screen (a small one, a long list of what was earned): scaled down about its middle
## to leave FIT_MARGIN px above and below.
const FIT_MARGIN := 14.0


static func fit(panel: Control) -> void:
	if not is_instance_valid(panel) or not panel.is_inside_tree():
		return
	var room := panel.get_viewport_rect().size.y - FIT_MARGIN * 2.0
	var h := panel.get_combined_minimum_size().y
	if h > room and h > 0.0:
		panel.pivot_offset = panel.size * 0.5
		panel.scale = Vector2.ONE * (room / h)


## User request (the run's end): what the run was, for the scroll - a level's or a free run's -
## the fish landed (the best first, each in its rarity's ring), the biggest of them, how many went
## to the altar and the quota they made, the bone brought home, and the gold of it all.
const SUMMARY_SLOT := 42.0
const SUMMARY_SHOWN := 9


static func summary(won: bool, short := false) -> Control:
	var col := VBoxContainer.new()
	col.name = "RunSummary"
	col.add_theme_constant_override("separation", 5)
	var fish: Array = GameState.run_catches.duplicate()
	fish.sort_custom(func(a, b): return float(a.get("value", 0.0)) > float(b.get("value", 0.0)))
	var head := UiKit.label("本場漁獲 %d 條　獻祭 %d 條　額度 %d / %d" % [fish.size(), GameState.run_offered,
		int(GameState.quota_progress), int(GameState.quota_target)], 15, INK, true, 0)
	head.name = "Counts"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(head)
	if not fish.is_empty():
		var row := FishRow.new()
		row.name = "Fish"
		row.fish = fish
		var shown := mini(fish.size(), SUMMARY_SHOWN)
		row.custom_minimum_size = Vector2(shown * (SUMMARY_SLOT + 4.0) + (40.0 if fish.size() > shown else 0.0), SUMMARY_SLOT)
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(row)
		var big: Dictionary = fish[0]
		for f in fish:
			if float(f.get("length", 0.0)) > float(big.get("length", 0.0)):
				big = f
		var words := "最大的一條：%s" % str(big.get("name", "魚"))
		if FishData.size_text(big) != "":
			words += "　" + FishData.size_text(big)
		# (a level's window, short: the fish themselves are shown just above)
		if not short:
			var best := UiKit.label(words, 14, INK_DIM, false, 0)
			best.name = "Biggest"
			best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col.add_child(best)
	if won and GameState.run_bone != "":
		var id := GameState.run_bone
		var bone := HBoxContainer.new()
		bone.name = "Bone"
		bone.alignment = BoxContainer.ALIGNMENT_CENTER
		bone.add_theme_constant_override("separation", 8)
		var pic := TextureRect.new()
		pic.texture = Items.square_icon(id)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(SUMMARY_SLOT + 6.0, SUMMARY_SLOT + 6.0)
		bone.add_child(pic)
		var name := Items.name_of(id)
		if Bones.is_glow(id):
			name += "（%s）" % UiKit.rarity_name(Bones.rarity(id))
		bone.add_child(UiKit.label("帶回：%s（%d 金幣）" % [name, Bones.price(id)], 15, Color(0.45, 0.3, 0.02), true, 0))
		col.add_child(bone)
	# (user request: the zodiac coin the altar gave besides, if it did - its own line, in the legend's colour)
	if won and GameState.run_coin != "":
		var cid := GameState.run_coin
		var coin := HBoxContainer.new()
		coin.name = "Coin"
		coin.alignment = BoxContainer.ALIGNMENT_CENTER
		coin.add_theme_constant_override("separation", 8)
		var cpic := TextureRect.new()
		cpic.texture = Items.square_icon(cid)
		cpic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cpic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cpic.custom_minimum_size = Vector2(SUMMARY_SLOT + 6.0, SUMMARY_SLOT + 6.0)
		coin.add_child(cpic)
		coin.add_child(UiKit.label("祭壇深處還有：%s！" % Zodiac.name_of(cid), 15, UiKit.rarity_color("legend").darkened(0.35), true, 0))
		col.add_child(coin)
	var res: Dictionary = Campaign.result
	var gold := int(res.get("gold", 0)) + int(res.get("curse_gold", 0))
	for a in res.get("achievements", []):
		gold += int(Campaign.achievement(a)[4])
	if gold > 0:
		var g := UiKit.label("本場金幣 +%d" % gold, 16, Color(0.45, 0.3, 0.02), true, 0)
		g.name = "Gold"
		g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(g)
	return col


## The run's fish in a row of slots (summary()).
class FishRow extends Control:
	var fish: Array = []

	func _draw() -> void:
		var shown := mini(fish.size(), CampaignResults.SUMMARY_SHOWN)
		for i in shown:
			var f: Dictionary = fish[i]
			var r := Rect2(Vector2(i * (CampaignResults.SUMMARY_SLOT + 4.0), 0), Vector2.ONE * CampaignResults.SUMMARY_SLOT)
			UiKit.draw_slot(self, r, UiKit.fish_rarity(f))
			var tex := FishData.icon_of(f)
			if tex != null:
				var room := r.grow(-4.0)
				var k := minf(room.size.x / tex.get_width(), room.size.y / tex.get_height())
				var sz := Vector2(tex.get_size()) * k
				draw_texture_rect(tex, Rect2(room.get_center() - sz / 2.0, sz), false)
		if fish.size() > shown:
			UiKit.draw_text(self, Vector2(shown * (CampaignResults.SUMMARY_SLOT + 4.0) + 4.0, CampaignResults.SUMMARY_SLOT * 0.5 + 6.0),
				"+%d" % (fish.size() - shown), 16, CampaignResults.INK, HORIZONTAL_ALIGNMENT_LEFT, -1, true)


## Straight into level `id` (no walk back through the camp).
func _play(id: String) -> void:
	Campaign.begin_level(id)
	GameState.start_run()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _process(delta: float) -> void:
	_t += delta
	if _stars != null:
		_stars.queue_redraw()


func _draw_stars() -> void:
	var res: Dictionary = Campaign.result
	var got: Array = res.get("stars", [false, false, false])
	var new_ones: Array = res.get("new_stars", [])
	var before: Array = Profile.level_stars(Campaign.level_id)
	var w := _stars.size.x
	for i in 3:
		var c := Vector2(w / 2.0 + (i - 1) * 70.0, 34.0 - (6.0 if i == 1 else 0.0))
		# One after another.
		var appear := clampf((_t - 0.3 - i * 0.35) / 0.3, 0.0, 1.0)
		var lit: bool = bool(got[i]) or bool(before[i])
		var r := (24.0 if i == 1 else 20.0) * (1.0 + (1.0 - appear) * 0.6 if lit else 1.0)
		_star(c, r + 3.0, Color(0.15, 0.1, 0.05, 0.8))
		_star(c, r, STAR_ON if lit and appear > 0.0 else STAR_OFF)
		if i in new_ones and appear >= 1.0:
			var glow := 0.5 + 0.5 * sin(_t * 5.0)
			_stars.draw_arc(c, r + 8.0, 0.0, TAU, 32, Color(1.0, 0.9, 0.5, 0.5 * glow), 2.0)


func _star(c: Vector2, r: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var a := -PI / 2.0 + k * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
	_stars.draw_colored_polygon(pts, color)
