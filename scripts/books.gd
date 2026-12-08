class_name Books
extends RefCounted
## User request ("書跟硬幣一樣之後會有功能 ... 這模板很多人使用，可以從古今以來，各種經典著作、神話故事、科學理論、
## 各種領域的經典都是可以衍生的 ... 封面依照經典著作去製作10-20款書籍"): the classics left lying about the
## world - their titles, authors and what they're about (assets/data/books.json), each one's model
## (assets/models/book/book_<id>.glb) and cover (assets/ui/books/<id>.jpg), all made by
## tools/make_book_assets.py from the two sets of books the user gave. What a book does in the game is
## still the user's to decide; this is what there is to find.

const DATA := "res://assets/data/books.json"
## User request (12/8, "5A": the books only in the human world - chapters 7 to 12 - kept on a shelf at the camp):
## the branch each lies in, by where and when it was written and read - the adobe village's the Arabian and the
## Mesopotamian tales, the Chinese town's the Chinese classics, the English village's the Greek and the European
## ones, the Japanese village's Einstein's (his 1922 visit, Kyushu its last stop), and on the Lin family's south bank
## in Fuzhou (12-3) a Ming novel. One a night, its branch's next not yet found (Campaign.book_for_run). Ours to change.
## User request (12/8: "書架先取消，待我想好書的功能後再新增"): the books are off until the user has decided what
## they do - none lie on the maps, the camp has no shelf and its menu no 書架. All of it stays (WHERE, BookFind,
## BookShelf, CampStage's shelf), to come back on when this is true again.
static var enabled := false
const WHERE := {
	"arabian": "7-1", "gilgamesh": "7-5",
	"lunyu": "8-1", "shijing": "8-2", "shanhai": "8-3", "daodejing": "8-4", "bencao": "8-4", "sunzi": "8-5",
	"comedy": "9-1", "aesop": "9-1", "origin": "9-2", "revolutionibus": "9-3", "principia": "9-3", "odyssey": "9-4",
	"republic": "9-5", "elements": "9-5",
	"relativity": "10-5", "xiyouji": "12-3",
}
## (each model's size, m, as made - tools/make_book_assets.py writes it)
const SIZES := "res://assets/models/book/books.json"
static var _all: Array = []
static var _sizes: Dictionary = {}


## Every book: {id, title, latin, author, field, bind ("thread": 線裝, "hard": 精裝), cover, ink, motif, blurb}.
static func all() -> Array:
	if _all.is_empty():
		var got = JSON.parse_string(FileAccess.get_file_as_string(DATA)) if FileAccess.file_exists(DATA) else null
		_all = got if got is Array else []
	return _all


## The branch the book `id` lies in ("" none).
static func where(id: String) -> String:
	return str(WHERE.get(id, ""))


## The books lying in `branch`, as all() has them.
static func in_branch(branch: String) -> Array:
	return all().filter(func(b): return where(str(b.id)) == branch).map(func(b): return str(b.id))


## Every book in the shelf's order: by the chapter it lies in, then as all() has them.
static func shelf_order() -> Array:
	var out := all().duplicate()
	var at := {}
	for i in out.size():
		at[str(out[i].id)] = i
	out.sort_custom(func(a, b): return [chapter_of(str(a.id)), at[str(a.id)]] < [chapter_of(str(b.id)), at[str(b.id)]])
	return out


## The chapter the book `id` lies in (0 none).
static func chapter_of(id: String) -> int:
	var at := where(id)
	return int(at.split("-")[0]) if at != "" else 0


static func find(id: String) -> Dictionary:
	for b: Dictionary in all():
		if str(b.id) == id:
			return b
	return {}


static func cover_path(id: String) -> String:
	return "res://assets/ui/books/%s.jpg" % id


static func model_path(id: String) -> String:
	return "res://assets/models/book/book_%s.glb" % id


## The book `id` lying front cover up, its underside on its origin (its spine on the right of a 線裝 book,
## on the left of a 精裝 one, as each is bound).
static func model(id: String) -> Node3D:
	var scene := load(model_path(id)) as PackedScene
	var node: Node3D = scene.instantiate() if scene != null else Node3D.new()
	node.name = "Book_" + id
	return node


## Its size lying down (m: across, thick, long).
static func size(id: String) -> Vector3:
	if _sizes.is_empty():
		var got = JSON.parse_string(FileAccess.get_file_as_string(SIZES)) if FileAccess.file_exists(SIZES) else null
		_sizes = got if got is Dictionary else {}
	var s: Array = (_sizes.get("book_" + id, {}) as Dictionary).get("size", [0, 0, 0])
	return Vector3(float(s[0]), float(s[2]), float(s[1]))
