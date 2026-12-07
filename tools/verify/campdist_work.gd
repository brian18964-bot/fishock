extends "res://tests/scenarios.gd"
## Verification: how far the camp is from the water, the altar and the stones on foot, now the camp is put
## anywhere (MapGenerator._pick_camp()) - against the old camp in the middle. Each level is built N times with
## the camp at random and M with it in the middle (each its own seed); over a grid of the places the traveller
## can stand (12 px, 8 ways, no corner cut) it measures the walk from the camp to the nearest common water,
## to the altar, to the stones, and a night's round (to the water and back, the camp to the altar, the altar to
## the stones).
## Distances are in px: the traveller walks Player.SPEED (112 px/s). -> OUT/campdist.tsv
## env: LEVELS=1-1,2-3 (default all), N (default 4), M (default 2)
const CELL := 12.0
var lines := []


func _run() -> void:
	gs = get_tree().root.get_node("GameState")
	RunView3D.intro = false
	Campaign.free_events = false
	reset_progress()
	Campaign.dev_all_open = true
	var only := OS.get_environment("LEVELS")
	var n := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 4
	var m := int(OS.get_environment("M")) if OS.get_environment("M") != "" else 2
	var out := OS.get_environment("OUT") + "/campdist.tsv"
	for l in camp().LEVELS:
		var id := str(l.id)
		if only != "" and not id in only.split(","):
			continue
		for k in n + m:
			MapGenerator.random_camp = k < n
			seed(1000 + k * 37 + hash(id) % 997)
			await play_level(id)
			for _i in 600:
				if RunView3D.active != null and RunView3D.active.built:
					break
				await frames(1)
			await frames(4)
			var r := _measure()
			var line := "%s\t%s\t%d\t%s\t%.0f\t%.0f\t%.0f\t%.0f\t%.0f\t%.0f\t%.0f" % [id, "R" if k < n else "M", k,
				MapGenerator.current_season, gs.day_duration, r.water, r.altar, r.stones, r.loop, r.straight_altar, r.straight_stones]
			print("ROW " + line)
			lines.append(line)
			# (written after each map, so a run cut short keeps what it measured)
			var f := FileAccess.open(out, FileAccess.WRITE)
			f.store_string("id\tcamp\tk\tseason\tday_s\twater\taltar\tstones\tloop\tstraight_altar\tstraight_stones\n" + "\n".join(lines) + "\n")
			f.close()
	MapGenerator.random_camp = true
	print("CAMPDIST DONE %d" % lines.size())
	get_tree().quit()


func _measure() -> Dictionary:
	var p := player()
	var space := p.get_world_2d().direct_space_state
	var body := p.get_node("CollisionShape2D") as CollisionShape2D
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = body.shape
	q.collision_mask = p.collision_mask
	q.exclude = [p.get_rid()]
	var cols := int(Player.WORLD_WIDTH / CELL)
	var rows := int(Player.WORLD_HEIGHT / CELL)
	var walk := PackedByteArray()
	walk.resize(cols * rows)
	var deep := PackedByteArray()
	deep.resize(cols * rows)
	for r in rows:
		for c in cols:
			var at := Vector2((c + 0.5) * CELL, (r + 0.5) * CELL)
			if at.x < p.edge or at.y < p.edge or at.x > Player.WORLD_WIDTH - p.edge or at.y > Player.WORLD_HEIGHT - p.edge:
				continue
			if p._too_deep(at):
				deep[r * cols + c] = 1
				continue
			q.transform = Transform2D(0.0, at + body.position)
			if space.intersect_shape(q, 1).is_empty():
				walk[r * cols + c] = 1
	var start := _cell(p.position, cols, rows)
	var dist := _dijkstra(walk, cols, rows, _snap(walk, cols, rows, start))
	var common := {}
	for z in get_tree().get_nodes_in_group("water_zones_common"):
		common[z] = true
	# The water: the nearest place to stand within two cells of a too-deep cell of a common water (where the
	# rod reaches; the rare waters are out of the night's way).
	var water := INF
	for i in walk.size():
		if walk[i] == 0 or dist[i] == INF:
			continue
		var c := i % cols
		var r := i / cols
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
			var cc: int = c + d.x
			var rr: int = r + d.y
			if cc < 0 or rr < 0 or cc >= cols or rr >= rows or deep[rr * cols + cc] == 0:
				continue
			var at := Vector2((cc + 0.5) * CELL, (rr + 0.5) * CELL)
			var is_common := false
			for z in common:
				if (z as WaterZone).contains(at):
					is_common = true
					break
			if is_common:
				water = minf(water, dist[i])
				break
	var altar := main.get_node("Altar") as Node2D
	var stones := main.get_node("EscapePoint") as Node2D
	var da := _at(dist, walk, cols, rows, altar.global_position)
	var ds := _at(dist, walk, cols, rows, stones.global_position)
	# A night's round: the camp to the water and back, the camp to the altar, the altar to the stones.
	var loop := INF
	if da != INF and ds != INF:
		var from_altar := _dijkstra(walk, cols, rows, _snap(walk, cols, rows, _cell(altar.global_position, cols, rows)))
		var a_s := _at(from_altar, walk, cols, rows, stones.global_position)
		loop = water * 2.0 + da + a_s
	return {"water": water, "altar": da, "stones": ds, "loop": loop,
		"straight_altar": p.position.distance_to(altar.global_position), "straight_stones": p.position.distance_to(stones.global_position)}


func _cell(at: Vector2, cols: int, rows: int) -> int:
	return clampi(int(at.y / CELL), 0, rows - 1) * cols + clampi(int(at.x / CELL), 0, cols - 1)


func _snap(walk: PackedByteArray, cols: int, rows: int, i: int) -> int:
	if walk[i] == 1:
		return i
	var c := i % cols
	var r := i / cols
	for ring in range(1, 12):
		for dr in range(-ring, ring + 1):
			for dc in range(-ring, ring + 1):
				var cc := c + dc
				var rr := r + dr
				if cc >= 0 and rr >= 0 and cc < cols and rr < rows and walk[rr * cols + cc] == 1:
					return rr * cols + cc
	return i


func _at(dist: PackedFloat32Array, walk: PackedByteArray, cols: int, rows: int, at: Vector2) -> float:
	var c := int(at.x / CELL)
	var r := int(at.y / CELL)
	var best := INF
	for dr in range(-5, 6):
		for dc in range(-5, 6):
			var cc := c + dc
			var rr := r + dr
			if cc >= 0 and rr >= 0 and cc < cols and rr < rows and walk[rr * cols + cc] == 1 and dist[rr * cols + cc] != INF:
				best = minf(best, dist[rr * cols + cc] + Vector2(dc, dr).length() * CELL)
	return best


func _dijkstra(walk: PackedByteArray, cols: int, rows: int, from: int) -> PackedFloat32Array:
	# A bucketed queue: steps of 10 and 14 tenths of a cell (straight and diagonal), so each bucket is final
	# when it's reached - quicker in GDScript than a heap over 30,000 cells.
	var dist := PackedFloat32Array()
	dist.resize(walk.size())
	dist.fill(INF)
	if walk[from] == 0:
		return dist
	dist[from] = 0.0
	var buckets := {0: [from]}
	var keyq := [0]
	var ways := [[1, 0, 10], [-1, 0, 10], [0, 1, 10], [0, -1, 10], [1, 1, 14], [1, -1, 14], [-1, 1, 14], [-1, -1, 14]]
	var cur := 0
	var maxk := 0
	while cur <= maxk:
		var b: Array = buckets.get(cur, [])
		buckets.erase(cur)
		var j := 0
		while j < b.size():
			var i: int = b[j]
			j += 1
			if dist[i] < cur * CELL / 10.0 - 0.01:
				continue
			var c := i % cols
			var r := i / cols
			for w in ways:
				var cc: int = c + w[0]
				var rr: int = r + w[1]
				if cc < 0 or rr < 0 or cc >= cols or rr >= rows:
					continue
				var ni := rr * cols + cc
				if walk[ni] == 0:
					continue
				if w[2] == 14 and (walk[r * cols + cc] == 0 or walk[rr * cols + c] == 0):
					continue
				var nk: int = cur + w[2]
				var nd := nk * CELL / 10.0
				if nd < dist[ni] - 0.01:
					dist[ni] = nd
					if not buckets.has(nk):
						buckets[nk] = []
					buckets[nk].append(ni)
					maxk = maxi(maxk, nk)
		cur += 1
	return dist
