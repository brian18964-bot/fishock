extends SceneTree
## The levels' verification tools (written while the maps' branches were checked over):
##   OUT=dir godot --headless --fixed-fps 60 -s res://tools/verify/verify.gd -- tool=bot [LEVELS=1-1,2-3 as env]
## tool=
##   bot        a bot plays each level with the game's own casting, strikes, fights, offerings and
##              escape (bot_work.gd) -> OUT/bot.tsv: outcome, time used of the day, quota, catches,
##              the branch's own fish caught, the fights' arrows seen (none before the 反甩 lesson),
##              why fights were lost (gate = too strong for the stats), the tutorial's step reached
##              (SEED=1000 as env plays them again with other seeds; each level's row is printed as
##              it ends, "BOT ...", so a run cut short still says what it played)
##   play       every level cleared in order with the developer's all-open off: each opens only
##              on its turn, ★/★★, the first clear's rewards, the next map after the whole of one, the
##              branch's core records handed over out by the stones and each chapter's pointed to at
##              its end (play_work.gd) -> OUT/play.tsv; a level short of its quota says why ("QUOTA")
##   relics     each branch with records (2-2 on) built over SEEDS seeds (env, default 3): its crow
##              (made sure to come) and 文物藤 as many as they should be, on dry land, clear of solids,
##              buildings, fields, the start, got to on foot, drawn in 3D;
##              then how many runs each branch takes to give up all its records (relics_work.gd) ->
##              OUT/relics.tsv, OUT/relic_runs.tsv; LEVELS=9-1,12-1 for some
##   catch_sim  each level's catches rolled as Player rolls them, 20000 casts: how often the
##              branch's own fish, catches to even odds (catch_sim_work.gd) -> OUT/catch_sim.tsv
##   gates      (12/9 design review) each level's bites rolled with their size and length, 20000: what a
##              catch is worth, how many ask the gate and how many the starting cat can't land with each
##              rod, the same for the branch's own fish and what they ask (gates_work.gd) -> OUT/gates.tsv
##   shots      every level drawn by the real renderer: the game camera at the nearest water in the
##              level's own weather, and from high over the map (shots_work.gd) - needs a display:
##              xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 ...
##              then tools/verify/sheet.py OUT lv_ sheet.png OUT/catch_sim.tsv 4 (contact sheets)
##   overlap    every level built in 3D and gone over for things drawn in one another (buildings',
##              yard things' outlines read from their models, trunks, crowns over buildings, stones,
##              fences, bridges, docks, things in the water) and its animals followed for a minute
##              (in anything, in the water, stuck) (overlap_work.gd, tests/overlap_audit.gd) ->
##              OUT/overlap.tsv, OUT/overlap.txt; LEVELS=9-3,12-3 for some; CAMERA=1 (with a display)
##              draws each trouble's place
##   campdist   each level built N times with the camp at random and M in the middle (env, 4 and 2): the
##              walk from the camp to the nearest water, the altar, the stones and a night's round, on a
##              grid of where the traveller can stand (campdist_work.gd) -> OUT/campdist.tsv
## The weathers' odds per level: tools/verify/weather_odds.py (no Godot).


## Found by the long verification (12/6): the tools play on the real profile (user://profile.save) - the one the tests
## run on too - and left it as they ended it: every level cleared, the bot's catch in the bag, so the tests after them
## failed (a first clear already won, a bag not empty). It's kept as it was here and put back when the tool is done;
## none there before, none after.
const SAVE := "user://profile.save"
var _kept: PackedByteArray = PackedByteArray()
var _had := false


func _initialize() -> void:
	_had = FileAccess.file_exists(SAVE)
	if _had:
		_kept = FileAccess.get_file_as_bytes(SAVE)
	_go.call_deferred()


func _finalize() -> void:
	if _had:
		var f := FileAccess.open(SAVE, FileAccess.WRITE)
		if f:
			f.store_buffer(_kept)
			f.close()
	elif FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))


func _go() -> void:
	var tool := "bot"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tool="):
			tool = a.substr(5)
	var script := load("res://tools/verify/%s_work.gd" % tool) as GDScript
	if script == null or not script.can_instantiate():
		printerr("no such verification tool: %s" % tool)
		quit(1)
		return
	root.add_child(script.new())
