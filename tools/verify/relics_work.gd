extends "res://tests/scenarios.gd"
## Verification (user request, 12/6: the 文物樹 and the stones under 文物藤 - "執行長時間驗證，找出問題點"): every
## branch with records (2-2 on) built over SEEDS seeds (env, default 3) with nothing found yet, and each 文物樹 and
## stone gone over: as many as the branch should grow; on dry land inside the map, off the start; clear of every
## other solid, of the buildings and the fields; a tree's crown clear of the buildings and of the bank (where the
## rod swings, as MapGenerator keeps the trees' - BANK_CLEAR); got to on foot from the start (tests/map_audit.gd,
## within its own reach); drawn in 3D. Then, without the maps, how many runs each branch takes to give up all its
## records (Campaign.relics_for_run, every tree searched and every vine cut, the core handed over the first time
## out). -> OUT/relics.tsv, OUT/relic_runs.tsv; printed as it goes ("RELIC ...").

const Audit := preload("res://tests/map_audit.gd")
## (m-ish px: the stand-in dead tree's crown - RunView3D.RELIC_KIND at its scale - past which nothing tall should stand)
const CROWN := 52.0

var rows := []
var bad := 0


func _run() -> void:
	gs = get_tree().root.get_node("GameState")
	RunView3D.intro = false
	Campaign.free_events = false
	var seeds := int(OS.get_environment("SEEDS")) if OS.get_environment("SEEDS") != "" else 3
	var only := OS.get_environment("LEVELS")
	var saved := Profile.snapshot()
	var first := Campaign.level_index("2-2")
	for lv in Campaign.LEVELS:
		if Campaign.level_index(lv.id) < first or (only != "" and not str(lv.id) in only.split(",")):
			continue
		for s in seeds:
			await _check(str(lv.id), 11 + s * 7)
	_runs()
	Profile.load_data(saved)
	Profile._save()
	var f := FileAccess.open(OS.get_environment("OUT") + "/relics.tsv", FileAccess.WRITE)
	f.store_string("id\tseed\ttheme\ttrees\tvines\tproblems\n" + "\n".join(rows) + "\n")
	f.close()
	print("RELIC DONE %d maps, %d with problems" % [rows.size(), bad])
	get_tree().quit()


func _check(id: String, s: int) -> void:
	Profile.news = {"found": [], "read": [], "remind": []}
	reset_progress()
	seed(s)
	camp().begin_level(id)
	gs.last_return = ""
	var t0 := Time.get_ticks_msec()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	await frames(3)
	main = get_tree().current_scene
	gs.start_run()
	for _i in 400:
		if RunView3D.active != null and RunView3D.active.built:
			break
		await frames(1)
	await frames(6)
	var gen: MapGenerator = main.get_node("MapGenerator")
	var lying := Newspapers.in_branch(id)
	var papers := (lying.more as Array).filter(func(i): return not Newspapers.under_vines(str(i))).size()
	var carved := (lying.more as Array).filter(func(i): return Newspapers.under_vines(str(i))).size()
	var want_t := Campaign.RELIC_TREES if papers > 0 else 0
	var want_v := mini(Campaign.VINE_STONES, carved)
	var trees := get_tree().get_nodes_in_group("relic_trees")
	var vines := get_tree().get_nodes_in_group("vine_stones")
	var problems := []
	if trees.size() != want_t:
		problems.append("trees %d of %d" % [trees.size(), want_t])
	if vines.size() != want_v:
		problems.append("vines %d of %d" % [vines.size(), want_v])
	var start: Vector2 = main.get_node("FuelStation").global_position
	var solids := Solids.all(get_tree())
	for n: Node2D in trees + vines:
		var at := n.global_position
		var tag := "%s@%s" % ["tree" if n is RelicTree else "vine", str(at.round())]
		var base: float = RelicTree.TRUNK if n is RelicTree else (n as VineStone).base()
		if gen._in_any_water(at):
			problems.append(tag + " in water")
		if at.x < 60 or at.y < 60 or at.x > Player.WORLD_WIDTH - 60 or at.y > Player.WORLD_HEIGHT - 60:
			problems.append(tag + " at the edge")
		if at.distance_to(start) < MapGenerator.PROP_AVOID_SPAWN_RADIUS:
			problems.append(tag + " by the start")
		for b in solids:
			var c: Vector2 = b[0]
			var r: Vector2 = b[1]
			if c.distance_to(at) > 1.0 and c.distance_to(at) < base + minf(r.x, r.y):
				problems.append(tag + " in a solid at %s" % str(c.round()))
		if gen._in_ruin(at, base):
			problems.append(tag + " in a building")
		for fld in gen._fields:
			if gen._rect_distance(fld, at) < base:
				problems.append(tag + " in a field")
		if n is RelicTree:
			if gen._in_ruin(at, CROWN):
				problems.append(tag + " crown over a building")
			if gen._shore_distance(at) < CROWN + MapGenerator.BANK_CLEAR:
				problems.append(tag + " crown over the bank (%d px)" % int(gen._shore_distance(at)))
		var view: RunView3D = RunView3D.active
		if view == null or not view._relics.has(n):
			problems.append(tag + " not drawn")
	var got: Dictionary = Audit.audit(player(), main)
	for u in got.unreached:
		if str(u[0]).begins_with("文物"):
			problems.append("unreached " + str(u[0]))
	var others: Array = (got.unreached as Array).filter(func(u): return not str(u[0]).begins_with("文物"))
	if not others.is_empty():
		# (were they got to with the 文物 gone? if so, it's ours in the way)
		var names := others.map(func(u): return str(u[0]))
		for n in trees + vines:
			n.remove_from_group("solids")
			for c in n.get_children():
				if c is StaticBody2D:
					c.process_mode = Node.PROCESS_MODE_DISABLED
					(c as StaticBody2D).collision_layer = 0
		await frames(2)
		var without: Dictionary = Audit.audit(player(), main)
		var still := (without.unreached as Array).filter(func(u): return not str(u[0]).begins_with("文物")).map(func(u): return str(u[0]))
		problems.append("unreached %s%s" % [", ".join(names), " - got to with the 文物 gone: theirs" if still.is_empty() else
			" - unreached without them too (the map's own)"])
	var line := "%s\t%d\t%s\t%d/%d\t%d/%d\t%s" % [id, s, MapGenerator.current_theme, trees.size(), want_t, vines.size(), want_v,
		"; ".join(problems)]
	rows.append(line)
	if not problems.is_empty():
		bad += 1
	print("RELIC %s (%d ms)" % [line.replace("\t", "  "), Time.get_ticks_msec() - t0])


## How many runs each branch takes to give up all its records, every tree searched and every vine cut.
func _runs() -> void:
	var out := ["id\trecords\truns\tcore_first_out"]
	var total := 0
	var first := Campaign.level_index("2-2")
	for lv in Campaign.LEVELS:
		if Campaign.level_index(lv.id) < first:
			continue
		Profile.news = {"found": [], "read": [], "remind": []}
		camp().begin_level(lv.id)
		var dice := RandomNumberGenerator.new()
		dice.seed = hash(lv.id)
		var lying := Newspapers.in_branch(lv.id)
		var all: Array = lying.core + lying.more
		var core_given: int = (camp().give_core_news() as Array).size()
		var runs := 0
		while runs < 200 and not all.all(func(i): return Profile.news_found(str(i))):
			runs += 1
			var r: Dictionary = camp().relics_for_run(dice)
			for id in r.trees + r.vines:
				if str(id) != "":
					Profile.find_news(str(id))
		out.append("%s\t%d\t%d\t%d" % [lv.id, all.size(), runs, core_given])
		total += runs
		print("RELIC RUNS %s: %d records, %d runs (core %d first time out)" % [lv.id, all.size(), runs, core_given])
	out.append("all\t\t%d\t" % total)
	print("RELIC RUNS all branches: %d runs" % total)
	var f := FileAccess.open(OS.get_environment("OUT") + "/relic_runs.tsv", FileAccess.WRITE)
	f.store_string("\n".join(out) + "\n")
	f.close()
