extends Node

## Verification (the 12/9 design review, docs/DESIGN_REVIEW.md): for each level, its bites rolled as Player
## rolls them (the cast's reach, dark water, rare and epic, the species, the size and length) - what a catch
## is worth before it's offered or sold, how many ask the gate (FishData.gate_for) and how many of those the
## starting cat can't land with each rod (short past Stats.CHALLENGE: no fish carried, no gear, no talent),
## and the same for the branch's own fish (the ★★ one) with what they ask. -> OUT/gates.tsv
## The review's tables come from here: run it again after GATE_BANDS, ROD_STATS or a level's fish change.
const N := 20000
const ROD_TIERS := 5


func _ready() -> void:
	_go.call_deferred()


## What the cat has of each stat with rod `tier` and nothing else.
func _have(tier: int) -> Dictionary:
	var out := {}
	for s in Stats.IDS:
		out[s] = Stats.rod_stat(s, tier) + int(Profile.START_STATS.get("cat", {}).get(s, 0))
	return out


## Past the challenge range on any stat the gate asks: it can't be landed.
func _blocked(need: Dictionary, have: Dictionary) -> bool:
	for s in need:
		if float(int(need[s]) - int(have[s])) / float(need[s]) > Stats.CHALLENGE:
			return true
	return false


func _go() -> void:
	var haves := []
	for k in ROD_TIERS:
		haves.append(_have(k))
	var lines := ["id\tname\tmean_value\tgated\tblocked_rod0..4\town_share\town_blocked_rod0..4\town_asks"]
	for l in Campaign.LEVELS:
		var r: Dictionary = Campaign.rules_for(l.id)
		var theme := str(r.theme) if str(r.theme) != "" else MapGenerator.THEME
		var waters := str(r.get("waters", FishData.waters_for_theme(theme)))
		FishData.branch_fish = r.get("fish", []).duplicate()
		FishData.branch_epic = r.get("fish_epic", []).duplicate()
		# (the design review's 1.2: a level's wall - its style's rarest, a share of the bites)
		FishData.wall_share = float(r.get("wall", 0.0))
		# (and its night of its own - the design review's 1.3 B: one kind everywhere, the rare ones the likelier)
		FishData.storm_fish = str(r.get("storm_fish", ""))
		FishData.rare_mult = float(r.get("rare_mult", 1.0))
		var own: Array = FishData.branch_fish + FishData.branch_epic
		var dark := int(r.ponds[1]) > 0
		var value := 0.0
		var gated := 0
		var own_n := 0
		var blocked := []
		var own_blocked := []
		for k in ROD_TIERS:
			blocked.append(0)
			own_blocked.append(0)
		var asks := {}
		for _i in N:
			var tier: String = ["near", "mid", "far"][randi() % 3]
			var zone := "rare" if dark and randf() < 0.3 else "common"
			var rare_chance := Player.FAR_RARE_CHANCE if tier == "far" else Player.NORMAL_RARE_CHANCE
			if zone == "rare":
				rare_chance += Player.RARE_ZONE_RARE_CHANCE_BONUS
			rare_chance *= FishData.rare_mult
			var rare := randf() < rare_chance
			var epic := rare and randf() < Player.EPIC_CHANCE_OF_RARE
			var rarity := "epic" if epic else ("rare" if rare else "common")
			var sp := FishData.pick_species(tier, zone, rarity, "", waters)
			var m := FishData.measure(sp.id, Inventory.size_for_catch(tier, epic))
			var v := float(FishData.TIERS[tier].value) * float(sp.value_mult)
			v *= Player.RARE_ZONE_VALUE_MULT if zone == "rare" else Player.COMMON_ZONE_VALUE_MULT
			value += FishData.value_for_length(sp.id, v, float(m.length))
			var is_own: bool = sp.id in own
			if is_own:
				own_n += 1
			var grade := UiKit.fish_rarity({"id": sp.id, "rarity": rarity})
			var need := FishData.gate_for(sp.id, grade, float(m.length))
			if need.is_empty():
				continue
			gated += 1
			for k in ROD_TIERS:
				if _blocked(need, haves[k]):
					blocked[k] += 1
					if is_own:
						own_blocked[k] += 1
			if is_own:
				var key := "%s(%s)" % [sp.name, UiKit.rarity_name(grade)]
				if not asks.has(key):
					asks[key] = {"stats": [], "needs": []}
				for s in need:
					if not s in asks[key].stats:
						asks[key].stats.append(s)
				asks[key].needs.append(int(need.values()[0]))
		var ask_text := []
		for key in asks:
			var a: Array = asks[key].needs
			a.sort()
			# (the stats it asks, and the number each asks: its lowest - middle - highest)
			ask_text.append("%s %s %d-%d-%d" % [key, "+".join(asks[key].stats.map(func(s): return Stats.NAMES[s])),
				a[0], a[a.size() / 2], a[a.size() - 1]])
		lines.append("%s\t%s\t%.2f\t%.3f\t%s\t%.3f\t%s\t%s" % [l.id, l.name, value / N, float(gated) / N,
			",".join(blocked.map(func(x): return "%.3f" % (float(x) / N))), float(own_n) / N,
			",".join(own_blocked.map(func(x): return "%.2f" % (0.0 if own_n == 0 else float(x) / own_n))), "; ".join(ask_text)])
		print("GATES ", lines.back())
	FishData.branch_fish = []
	FishData.branch_epic = []
	FishData.wall_share = 0.0
	FishData.storm_fish = ""
	FishData.rare_mult = 1.0
	var f := FileAccess.open(OS.get_environment("OUT") + "/gates.tsv", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	get_tree().quit()
