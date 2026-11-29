class_name Newspapers
extends RefCounted
## User request ("報紙是要讓玩家可以知道這個世界發生了什麼事情，貼圖也要隨著講述的事件有所變化，可以把人類有報紙
## 之後，幾次重大的事件 ... 去把人類的歷史進程簡單地連接起來"; and the story as they settled it - "渡石依照故事去做，
## 他是一種礦石，後期被人類發掘使用，所以各地才會有對應的渡石可以傳送 ... 報紙也一起修正", docs/WORLD.md): the papers
## the world's left behind, one edition each for the turns of its history - the real history from the first
## weekly, the glowing ore in its corners; then the ferry stone's years ("story"), from time kept in the stone
## to the last day's words copied out by hand (assets/data/newspapers.json). Each edition's front page is a
## picture of its own (assets/ui/news/<id>.jpg) and the paper they're printed on one model
## (assets/models/news/newspaper.glb), made by tools/make_newspaper_assets.py from the folded newspaper the
## user gave. Where they're found and how they're read is still the user's to decide.

const DATA := "res://assets/data/newspapers.json"
const MODEL := "res://assets/models/news/newspaper.glb"
static var _all: Array = []


## Every edition, oldest first: {id, order, date, paper, issue, story? (the ferry stone's years), headline,
## sub, body [..], more [..], pic, age, rough?, hand?}.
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


## A folded copy of edition `id` lying on the ground, its front page's top half up, its underside on its
## origin.
static func model(id: String) -> Node3D:
	var scene := load(MODEL) as PackedScene
	var node: Node3D = scene.instantiate() if scene != null else Node3D.new()
	node.name = "Newspaper_" + id
	var page := load(page_path(id)) as Texture2D
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := (mi.mesh.surface_get_material(i) as StandardMaterial3D)
			mat = mat.duplicate() as StandardMaterial3D if mat != null else StandardMaterial3D.new()
			mat.albedo_texture = page
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mi.set_surface_override_material(i, mat)
	return node
