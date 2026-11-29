class_name Books
extends RefCounted
## User request ("書跟硬幣一樣之後會有功能 ... 這模板很多人使用，可以從古今以來，各種經典著作、神話故事、科學理論、
## 各種領域的經典都是可以衍生的 ... 封面依照經典著作去製作10-20款書籍"): the classics left lying about the
## world - their titles, authors and what they're about (assets/data/books.json), each one's model
## (assets/models/book/book_<id>.glb) and cover (assets/ui/books/<id>.jpg), all made by
## tools/make_book_assets.py from the two sets of books the user gave. What a book does in the game is
## still the user's to decide; this is what there is to find.

const DATA := "res://assets/data/books.json"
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
