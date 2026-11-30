class_name Newspapers
extends RefCounted
## User request ("報紙是要讓玩家可以知道這個世界發生了什麼事情，貼圖也要隨著講述的事件有所變化，可以把人類有報紙
## 之後，幾次重大的事件 ... 去把人類的歷史進程簡單地連接起來"; and the story as they settled it - "渡石依照故事去做，
## 他是一種礦石，後期被人類發掘使用，所以各地才會有對應的渡石可以傳送 ... 報紙也一起修正", docs/WORLD.md): the papers
## the world's left behind, one edition each for the turns of its history - the real history from the first
## weekly, the glowing ore in its corners; then the ferry stone's years ("story"), from time kept in the stone
## to the last day's words copied out by hand (assets/data/newspapers.json) - and, written in batches by
## stretch of years (docs/NEWS_PROMPT.md, docs/NEWS_LEDGER.md), the records from the first clay tablets on. Each edition's front page is a
## picture of its own (assets/ui/news/<id>.jpg) and the paper they're printed on one model
## (assets/models/news/newspaper.glb), made by tools/make_newspaper_assets.py from the folded newspaper the
## user gave. Where they're found and how they're read is still the user's to decide.

const DATA := "res://assets/data/newspapers.json"
const MODEL := "res://assets/models/news/newspaper.glb"
## User request ("依照人類有文明紀錄開始依照年份 ..."): the records from before newspapers lie on what their
## age wrote on - a clay tablet, a stone, a bundle of bamboo slips - one slab, as thick as each (of the slab
## as made); the rest (parchment, papyrus, gazettes, letters, papers, handbills) on the folded paper.
const SLAB := "res://assets/models/news/slab.glb"
const SLAB_THICK := {"泥板": 1.0, "石碑": 1.6, "竹簡": 0.35}
## What a record may be written on (docs/NEWS_PROMPT.md).
const MEDIUMS := ["泥板", "石碑", "竹簡", "紙莎草", "羊皮紙", "邸報", "手抄新聞信", "報紙", "傳單", "手抄"]
## The kinds of picture a written record picked for one may name (pic_type) - tools/make_newspaper_assets.py draws each.
const PIC_TYPES := ["城市街景", "建築落成", "廢墟", "農田收成", "市集人群", "港口船隻", "航海探險", "戰後原野", "條約簽署",
	"儀式祭典", "石碑祭壇", "礦坑", "實驗室", "工廠", "機器發明", "交通工具", "天象", "自然災害", "醫院藥房", "書與學者", "地圖",
	"龍的遠影", "發光礦石", "時間異常", "動物", "河湖與魚", "夜景燈火", "通訊", "太空", "空無一人"]
static var _all: Array = []


## Every edition, oldest first: {id, chapter (the human world's stretch of years, 7A..12C), order (the year;
## BC below 0), year_label, date, medium, paper, issue, story? (the ferry stone's years), real (a real event's
## headline), headline, sub, body [..], more [..], scene (a picture drawn for it) or pic_type and pic (its
## picture's kind and description) - only a few have either, the rest are words only (user request: "不需要
## 每張都有圖示，可以挑選幾個重大事件有放圖即可") - age?, rough?, hand?, threads, reveal (how much of the truth
## it gives away, 1..5), clue (for us)}.
static func all() -> Array:
	if _all.is_empty():
		var got = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_all = got if got is Array else []
		_all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.order) < float(b.order))
	return _all


static func find(id: String) -> Dictionary:
	for e: Dictionary in all():
		if str(e.id) == id:
			return e
	return {}


static func page_path(id: String) -> String:
	return "res://assets/ui/news/%s.jpg" % id


## Edition `id` lying on the ground, its underside on its origin: a folded copy of a paper (its front page's
## top half up), or a tablet, a stone, a bundle of slips with its page over its face.
static func model(id: String) -> Node3D:
	var medium := str(find(id).get("medium", "報紙"))
	var slab := SLAB_THICK.has(medium)
	var scene := load(SLAB if slab else MODEL) as PackedScene
	var node: Node3D = scene.instantiate() if scene != null else Node3D.new()
	node.name = "Newspaper_" + id
	node.set_meta("shape", "slab" if slab else "paper")
	if slab:
		node.scale = Vector3(1.0, float(SLAB_THICK[medium]), 1.0)
	var page := load(page_path(id)) as Texture2D
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := (mi.mesh.surface_get_material(i) as StandardMaterial3D)
			mat = mat.duplicate() as StandardMaterial3D if mat != null else StandardMaterial3D.new()
			mat.albedo_texture = page
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED if not slab else BaseMaterial3D.CULL_BACK
			mi.set_surface_override_material(i, mat)
	return node
