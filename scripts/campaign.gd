extends Node

## User request: a single-player campaign (渡湖紀行, docs/CAMPAIGN.md) - from
## a small, safe map that teaches one thing at a time, up to the full map
## with everything in it - with a tutorial, objectives, stars and
## achievements; then the free run (自由夜釣) and, after the last chapter,
## curses (詛咒) to make it harder for more gold.
##
## Every run - a level, the free run, a cursed run - is played by one set of
## rules (`rules`: DEFAULT_RULES with the level's or the curses' changes),
## which the game reads where it decides things: the map's size and look
## (MapGenerator), the quota and the day (GameState), which threats there
## are (here, attach()), the lamp's drain (Lantern), the water ghost's odds
## and the bait (Player).
##
## While a run is on, `run` counts what happens in it (stat()): the game's
## own signals are listened to here, and the few things with no signal call
## Campaign.stat() where they happen. Stars, the tutorial's steps, the
## objectives shown and the achievements are all read off those counts.

signal stat_changed(key: String, value: float)
signal achievement_unlocked(id: String)
## (user request: the characters joining as the game goes - Profile.characters_joined)
signal character_joined(id: String)

## The map sizes (world px). L is the full map the free run has always had.
## (user request - the maps' branches, the later the bigger: an extra-large one too, "XL")
const MAP_SIZES := {"S": Vector2(1300, 760), "M": Vector2(1850, 1050), "L": Vector2(2400, 1350), "XL": Vector2(2900, 1630)}
const MAP_NAMES := {"S": "小", "M": "中", "L": "大", "XL": "特大"}

## The free run as it has always been. A level changes some of these.
## ponds: [common (-1: 3-4 at random), rare]; day: seconds (0: no clock, no
## night); fuel: the camp fire's oil (-1: as upgraded); drain: the lamp's
## oil use; ghosts: floating ghosts; meddle: how often they may make
## trouble; big_wake: the light stage the big ghost wakes at (-1: its own);
## water_ghost / heart: odds multipliers; weather: "random", "mild" (no
## storms), "stormy", "clear", or a schedule [[kind, seconds], ...] then
## "random"; rocks: flip rocks [min, max]; bait: the base bait (-1: as
## upgraded); escalate: another ghost and a frenzy once the quota's met;
## evil: evil offerings can turn up; night_fails: nightfall ends the run
## (levels with no big ghost to make the night deadly); safe: losing costs
## nothing (no found gear lost, no spirit); gift: items the bag is topped
## up to as the level starts (what its lesson needs); beasts: hunters added
## to the map's animals.
const DEFAULT_RULES := {
	"map": "L", "theme": "", "ponds": [-1, 1], "day": 300.0, "quota": 30.0,
	"fuel": -1.0, "drain": 1.0,
	"ghosts": 1, "meddle": 4, "big_ghost": true, "big_wake": -1, "water_ghost": 1.0, "heart": 1.0,
	"hunters": true, "beasts": {}, "weather": "random", "rocks": [8, 10], "critters": 6,
	"hotspot": true, "bait": -1, "escalate": true, "evil": true, "night_fails": false, "safe": false,
	"tutorial": "", "gift": {}, "hide": [], "wall": 0.0,
}

## User request (the human world's chapters put in the order of their times): which chapter each of
## chapters 7-12 was before - its levels' ids, its bonus and its achievement moved with it in a
## profile saved before (Profile's "era_order").
const ERA_MOVED := {7: 12, 8: 11, 9: 10, 10: 9, 11: 8, 12: 7}

const CHAPTERS := [
	{"id": 1, "name": "湖畔森林", "stars": 0, "blurb": "森林中的湖泊與池塘，熟悉的夜晚。從小池開始，走進深林的大湖。"},
	{"id": 2, "name": "秋林", "stars": 0, "blurb": "枯樹與落葉，荒田、舊水庫、枯沼，林間只剩零星的野獸——和越來越多的鬼火。"},
	{"id": 3, "name": "雪地森林", "stars": 0, "blurb": "覆雪的松林與結冰的池緣，冷冽的夜，最後是暴風雪裡的冰洞。"},
	{"id": 4, "name": "沙漠綠洲", "stars": 0, "blurb": "沙丘間的綠洲與泉眼，遠古白骨半埋沙中，沙塵暴說來就來。"},
	{"id": 5, "name": "沙灘海岸", "stars": 0, "blurb": "一側是大海，椰子樹下的沙灘與浪花，越往後浪越大。"},
	{"id": 6, "name": "海崖", "stars": 0, "blurb": "草原台地的盡頭是斷崖，崖下浪花拍打礁石，霧與風暴守著深海的大魚。"},
	# User request (the human world - docs/RUINED_WORLD.md): the travellers going on through the ferry
	# stones into the human world. User request ("把人類系列的六種，簡單用時代時間去把7-12重新排列順序，
	# 之後劇情也比較好推進"): its six maps in the order of their times - the adobe village by its oasis
	# (the oldest), the old Chinese town, the English village of timber and stone, the Japanese mountain
	# village, the countryside's farms (our own times) and last the city, emptied (after them).
	{"id": 7, "name": "土屋聚落", "stars": 0, "blurb": "泥磚砌的土屋和矮土牆，椰棗樹沿著水邊長。綠洲的池塘和大河裡，游著尼羅河的魚。"},
	{"id": 8, "name": "中式古鎮", "stars": 0, "blurb": "灰瓦石屋、紅柱涼亭和古殿的小鎮。柳樹垂在水邊，池塘和大河裡游著中國的魚。"},
	{"id": 9, "name": "英式村莊", "stars": 0, "blurb": "木構屋、石牆和小教堂的村莊。牧場邊的池塘和河灣裡，游著英國的魚。"},
	{"id": 10, "name": "日式山村", "stars": 0, "blurb": "竹林、鳥居和石燈籠之間的山村。神社的池子和山溪裡，游著日本的魚。"},
	{"id": 11, "name": "鄉村", "stars": 0, "blurb": "安靜的農村。夏天田裡一片綠，秋天忙著收割；穀倉和果園之間，灌溉水塘裡游著田間的魚。"},
	{"id": 12, "name": "荒廢都市", "stars": 0, "blurb": "人類的城市空了。龜裂的街道、空蕩的大樓，積水裡游著人類留下的魚。"},
]
## The levels: each map's branches, in order (user request - one level a branch; a map's
## branches open one after another, the next map once the whole of this one's done). stars:
## the ★★ (one of the branch's own fish - its rules' fish / fish_epic) and ★★★ conditions (★ is
## getting out). reward: the first clear's gold and items (into the warehouse).
const LEVELS := [
	{"id": "1-1", "chapter": 1, "name": "林間淺池", "teach": "走路、拋竿、收線、獻祭、離開",
		"intro": "林間有兩個小池，魚很多。先釣一條交給祭壇，再從亮起來的渡石回去。",
		"rules": {"theme": "forest_pine", "map": "S", "ponds": [2, 0], "day": 0.0, "quota": 3.0, "drain": 0.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "rocks": [0, 0], "critters": 8, "hotspot": false, "escalate": false, "evil": false, "safe": true, "tutorial": "first_cast", "hide": ["lure", "quick", "energy", "lamp", "bait"], "mods": {"animal_count": 2, "animals": {"deer": 1.0}}, "fish": ["minnow", "goby"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鱥魚或鰕虎"}, {"stat": "elapsed", "text": "3 分鐘內離開", "max": 180}],
		"reward": {"gold": 40}},
	{"id": "1-2", "chapter": 1, "name": "苔石溪潭", "teach": "活餌：翻石頭找蟲、發光蘑菇",
		"intro": "石頭多、樹少的溪邊，一串小潭。翻開石頭，底下有蟲可以當餌。",
		"rules": {"bait": 2, "night_fails": true, "safe": true, "theme": "forest_pine", "map": "M", "ponds": [4, 0], "day": 240.0, "quota": 10.0, "drain": 0.5, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": [["CLEAR", 90.0], ["FOG", 60.0], "mild"], "rocks": [14, 18], "critters": 4, "hotspot": false, "escalate": false, "evil": false, "tutorial": "bait", "hide": ["lure", "quick", "energy", "lamp"], "mods": {"rocks": 6, "trees": 16, "animals": {"fox": 1.0, "deer": 1.0}}, "fish": ["char"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到紅點鮭"}, {"stat": "flip_rock", "text": "翻開 3 塊石頭找活餌", "min": 3}],
		"reward": {"gold": 100}},
	{"id": "1-3", "chapter": 1, "name": "霧沼林緣", "teach": "煤燈與夜晚、反甩（搏魚時往箭頭方向甩）",
		"intro": "林緣的沼澤，水窪一個接一個，蘆葦和睡蓮長滿水面。霧常常湧上來。",
		"rules": {"night_fails": true, "safe": true, "theme": "forest_pine", "map": "L", "ponds": [6, 1], "day": 300.0, "quota": 18.0, "ghosts": 1, "meddle": 2, "big_ghost": false, "water_ghost": 1.6, "hunters": false, "weather": "foggy", "critters": 10, "escalate": false, "evil": false, "tutorial": "lamp", "hide": ["lure", "quick"], "mods": {"shore_extras": {"reeds": 0.3, "lilypad": 0.12, "driftwood": 0.05}, "trees": 22}, "fish": ["swamp_eel", "betta"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到黃鱔或鬥魚"}, {"stat": "water_ghost_hit", "text": "不被水鬼拉到", "max": 0}],
		"reward": {"gold": 130, "items": {"battery": 2}}},
	{"id": "1-4", "chapter": 1, "name": "雙子湖", "teach": "小鬼、狼",
		"intro": "兩座深湖之間的林地。鹿群在湖邊，狼在林子裡。魚群湧現時要把握。",
		"rules": {"night_fails": true, "theme": "forest_pine", "map": "L", "ponds": [2, 1], "day": 300.0, "quota": 26.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": {"FISH_RUN": 0.35, "FOG": 0.12, "DRIZZLE": 0.12}, "critters": 6, "escalate": false, "evil": false, "tutorial": "ghost", "hide": ["lure"], "mods": {"animals": {"deer": 2.5, "stag": 1.5, "wolf": 0.8}}, "fish": [], "fish_epic": ["wels"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到巨型鯰魚"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 170}},
	{"id": "1-5", "chapter": 1, "name": "深林大湖", "teach": "路亞與龍、魚氧樹",
		"intro": "森林最深處的一座巨湖，四周散著小池。暴雨、狼群，還有醒過來的龍。",
		"tip": "這裡狼很多：營地青蛙商人賣的獵刀、開山刀拿在副手上，能擋開撲擊、揮刀把狼趕走；強光也能嚇跑牠。",
		"rules": {"theme": "forest_pine", "map": "XL", "ponds": [4, 1], "day": 360.0, "quota": 35.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": "stormy", "critters": 4, "evil": false, "tutorial": "lure", "gift": {"lure_minnow": 6}, "hide": [], "mods": {"animals": {"deer": 1.5, "wolf": 1.6, "fox": 1.0}}, "fish": [], "fish_epic": ["alligator_gar"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鱷雀鱔"}, {"stat": "catch_lure", "text": "用路亞釣到 3 條魚", "min": 3}],
		"reward": {"gold": 260, "items": {"lure_redhead": 3}}},
	{"id": "2-1", "chapter": 2, "name": "荒田魚塭", "teach": "熱點、額度滿後的供品",
		"intro": "荒廢田地裡的方正小塘，水淺魚多，田埂上蟲很多。",
		"rules": {"night_fails": true, "theme": "autumn", "map": "S", "ponds": [3, 1], "day": 240.0, "quota": 12.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 10, "escalate": false, "tutorial": "hotspot", "mods": {"trees": 10, "animal_count": 1}, "fish": ["crayfish", "giant_goldfish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到螯蝦或巨型金魚"}, {"stat": "stolen", "text": "魚獲沒被偷走", "max": 0}],
		"reward": {"gold": 120}},
	{"id": "2-2", "chapter": 2, "name": "舊水庫", "teach": "天氣",
		"intro": "廢棄的水庫，一大片水面加一個小池。水邊有東西會跳出來。",
		"rules": {"night_fails": true, "theme": "autumn", "map": "M", "ponds": [2, 0], "day": 300.0, "quota": 18.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": [["FOG", 55.0], ["FISH_RUN", 55.0], {"FOG": 0.25, "DRIZZLE": 0.2, "FISH_RUN": 0.15}], "critters": 6, "escalate": false, "tutorial": "weather", "fish": ["silver_carp", "pleco"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到飛躍鯉或清道夫"}, {"stat": "oil_left", "text": "燈油剩一半以上離開", "min": 0.5}],
		"reward": {"gold": 160}},
	{"id": "2-3", "chapter": 2, "name": "枯沼", "teach": "水鬼",
		"intro": "枯樹圍著的暗色水窪。一場暴雨過後，霧就散不掉了。水鬼在水邊等著。",
		"rules": {"night_fails": true, "theme": "autumn", "map": "L", "ponds": [6, 1], "day": 300.0, "quota": 26.0, "ghosts": 2, "meddle": 3, "big_ghost": false, "water_ghost": 1.8, "weather": [["STORM", 90.0], "foggy"], "critters": 6, "tutorial": "water_ghost", "mods": {"shore_critters": ["snake", "snake", "frog", "spider"]}, "fish": ["snakehead", "black_catfish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到烏鱧或黑鯰"}, {"stat": "water_ghost_hit", "text": "沒被水鬼拉到", "max": 0}],
		"reward": {"gold": 220, "items": {"battery": 3}}},
	{"id": "2-4", "chapter": 2, "name": "鬼火林", "teach": "龍",
		"intro": "鬼火飄在分散的深潭之間。小鬼很多，龍也很早就醒。",
		"rules": {"theme": "autumn", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 34.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "big_wake": 1, "weather": "stormy", "critters": 4, "tutorial": "big_ghost", "fish": ["bowfin"], "fish_epic": ["ghost_fish"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到弓鰭魚或幽靈魚"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 280, "items": {"lure_rainbow": 2}}},
	{"id": "3-1", "chapter": 3, "name": "冰緣小潭", "teach": "營火的燈油、冷凍花",
		"intro": "兩個小池，冰緣很寬，能下竿的水面不多。冷，但很安靜。",
		"rules": {"night_fails": true, "theme": "snow_pine", "map": "S", "ponds": [2, 0], "day": 240.0, "quota": 12.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 2, "rocks": [10, 12], "escalate": false, "evil": false, "tutorial": "oil", "fuel": 260.0, "fish": ["sculpin"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到杜父魚"}, {"stat": "fire_left", "text": "營火的油剩一半以上離開", "min": 0.5}],
		"reward": {"gold": 140}},
	{"id": "3-2", "chapter": 3, "name": "雪松河灣", "teach": "",
		"intro": "細長的河灣穿過雪松林，偶爾飄雪，狐狸在岸邊。",
		"rules": {"night_fails": true, "theme": "snow_pine", "map": "M", "ponds": [3, 0], "day": 300.0, "quota": 18.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 2, "escalate": false, "mods": {"animals": {"fox": 2.0, "deer": 1.0}}, "fish": ["paddlefish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到匙吻鱘"}, {"stat": "flip_rock", "text": "不翻石頭也完成", "max": 0}],
		"reward": {"gold": 180}},
	{"id": "3-3", "chapter": 3, "name": "凍原深湖", "teach": "",
		"intro": "凍原上的一座大湖，霧和雪交替。狼比平常多。",
		"tip": "這裡狼很多：營地青蛙商人賣的獵刀、開山刀拿在副手上，能擋開撲擊、揮刀把狼趕走；強光也能嚇跑牠。",
		"rules": {"theme": "snow_pine", "map": "L", "ponds": [1, 1], "day": 330.0, "quota": 26.0, "ghosts": 1, "meddle": 3, "big_ghost": true, "weather": "foggy", "critters": 1, "mods": {"animals": {"wolf": 1.5, "deer": 1.0, "stag": 1.0}}, "fish": ["sturgeon"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鱘魚"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 230}},
	{"id": "3-4", "chapter": 3, "name": "暴雪冰洞", "teach": "",
		"intro": "冰面上鑿開的一個個小冰洞。暴風雪不停，燈油燒得特別快。",
		"tip": "這裡狼很多：營地青蛙商人賣的獵刀、開山刀拿在副手上，能擋開撲擊、揮刀把狼趕走；強光也能嚇跑牠。",
		"rules": {"theme": "snow_pine", "map": "XL", "ponds": [7, 1], "day": 360.0, "quota": 32.0, "drain": 1.4, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": [["STORM", 120.0], "stormy"], "critters": 1, "mods": {"animals": {"wolf": 2.0, "fox": 1.0}}, "fish": [], "fish_epic": ["cavefish"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到洞穴盲魚"}, {"stat": "quota_storm", "text": "暴風雪中達標", "min": 1}],
		"reward": {"gold": 300, "items": {"battery": 3}}},
	{"id": "4-1", "chapter": 4, "name": "旱季水窪", "teach": "",
		"intro": "兩個快乾掉的小水窪，魚擠在一起。天氣晴，很熱。",
		"rules": {"night_fails": true, "theme": "desert", "map": "S", "ponds": [2, 0], "day": 210.0, "quota": 12.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 6, "escalate": false, "evil": false, "fish": ["climbing_perch", "walking_catfish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到攀鱸或胡子鯰"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 150}},
	{"id": "4-2", "chapter": 4, "name": "椰棗泉", "teach": "",
		"intro": "椰棗樹下的綠洲泉，旁邊一個小池。駱駝在泉邊喝水。",
		"rules": {"night_fails": true, "theme": "desert", "map": "M", "ponds": [2, 1], "day": 300.0, "quota": 18.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false, "mods": {"animals": {"camel": 1.0, "iguana": 0.5}}, "fish": ["angelfish", "oscar"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到神仙魚或地圖魚"}, {"stat": "catch_far", "text": "釣到一條遠處的魚", "min": 1}],
		"reward": {"gold": 190}},
	{"id": "4-3", "chapter": 4, "name": "白骨乾湖", "teach": "",
		"intro": "乾掉的湖床上只剩幾個水潭，化石半埋在沙裡。沙塵偶爾捲起。",
		"rules": {"theme": "desert", "map": "L", "ponds": [4, 1], "day": 330.0, "quota": 26.0, "ghosts": 1, "meddle": 3, "big_ghost": true, "weather": {"SANDSTORM": 0.25, "FISH_RUN": 0.12}, "critters": 3, "mods": {"big_fossils": 5, "animals": {"hyena": 1.0, "camel": 0.3}}, "fish": ["lungfish", "bichir"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到肺魚或恐龍魚"}, {"stat": "animal_hit", "text": "沒被鬣狗撲到", "max": 0}],
		"reward": {"gold": 240}},
	{"id": "4-4", "chapter": 4, "name": "大綠洲湖", "teach": "",
		"intro": "沙漠中央的大湖，魚群會湧現，鬣狗在暗處。",
		"rules": {"theme": "desert", "map": "L", "ponds": [1, 1], "day": 330.0, "quota": 30.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "weather": {"FISH_RUN": 0.3, "SANDSTORM": 0.15}, "critters": 4, "mods": {"animals": {"hyena": 1.5, "camel": 0.5}}, "fish": ["arowana", "piranha"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到銀龍魚或食人魚"}, {"stat": "catch_rare", "text": "一晚釣到 3 條稀有魚", "min": 3}],
		"reward": {"gold": 270}},
	{"id": "4-5", "chapter": 4, "name": "地底湧泉", "teach": "",
		"intro": "沙丘之間散著深泉眼，地底的水裡住著遠古的魚。沙塵暴一次比一次大。",
		"rules": {"theme": "desert", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 38.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": [["SANDSTORM", 90.0], {"SANDSTORM": 0.35, "FISH_RUN": 0.1}], "critters": 2, "fish": ["arapaima"], "fish_epic": ["coelacanth"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到巨骨舌魚或腔棘魚"}, {"stat": "catch_legend", "text": "釣到傳說魚", "min": 1}],
		"reward": {"gold": 320, "items": {"lure_rainbow": 2}}},
	{"id": "5-1", "chapter": 5, "name": "椰林小灣", "teach": "",
		"intro": "椰林圍著的小海灣，海面窄、浪小，適合第一次在海邊下竿。",
		"rules": {"night_fails": true, "theme": "coast", "map": "S", "day": 270.0, "quota": 14.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 8, "escalate": false, "evil": false, "fish": ["moon_jack"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到月光鰺"}, {"stat": "catch_far", "text": "釣到一條遠海的魚", "min": 1}],
		"reward": {"gold": 170}},
	{"id": "5-2", "chapter": 5, "name": "長灘", "teach": "",
		"intro": "長長的沙灘，海面開闊，偶爾起霧。",
		"rules": {"night_fails": true, "theme": "coast", "map": "M", "day": 300.0, "quota": 20.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 5, "escalate": false, "fish": ["trevally"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到浪人鰺"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 210}},
	{"id": "5-3", "chapter": 5, "name": "潟湖灘", "teach": "",
		"intro": "沙灘後方多了一座鹹水潟湖，海霧常從海上漫過來。",
		"rules": {"theme": "coast", "map": "L", "ponds": [1, 1], "day": 330.0, "quota": 28.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "weather": "foggy", "critters": 4, "fish": ["napoleon"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到蘇眉"}, {"stat": "grabbed", "text": "沒被龍抓到", "max": 0}],
		"reward": {"gold": 260}},
	{"id": "5-4", "chapter": 5, "name": "大浪灘", "teach": "",
		"intro": "海面最寬、浪最大的沙灘。暴雨一來，浪沖得很遠。",
		"rules": {"theme": "coast", "map": "XL", "day": 360.0, "quota": 36.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": "stormy", "critters": 3, "fish": ["sunfish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到翻車魚"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 300, "items": {"battery": 3}}},
	{"id": "6-1", "chapter": 6, "name": "低崖灣", "teach": "",
		"intro": "崖比較矮、礁石少的海灣，從崖邊往下拋竿。",
		"rules": {"night_fails": true, "theme": "coast_cliff", "map": "S", "day": 270.0, "quota": 14.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 3, "escalate": false, "evil": false, "fish": ["sailfish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到雨傘旗魚"}, {"stat": "catch_far", "text": "釣到一條遠海的魚", "min": 1}],
		"reward": {"gold": 190}},
	{"id": "6-2", "chapter": 6, "name": "礁柱群", "teach": "",
		"intro": "海裡立著許多礁石，浪一波波拍上去。",
		"rules": {"night_fails": true, "theme": "coast_cliff", "map": "M", "day": 300.0, "quota": 22.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 2, "escalate": false, "fish": ["hammerhead"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鎚頭鯊"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 230}},
	{"id": "6-3", "chapter": 6, "name": "霧崖", "teach": "",
		"intro": "海霧終年籠罩的高崖，看不清的海面下有大魚。",
		"rules": {"theme": "coast_cliff", "map": "L", "day": 330.0, "quota": 30.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "weather": {"SEA_FOG": 0.45, "FOG": 0.15, "FISH_RUN": 0.1}, "critters": 1, "fish": [], "fish_epic": ["swordfish"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到劍旗魚"}, {"stat": "fog", "text": "在霧中撐過去", "min": 1}],
		"reward": {"gold": 280}},
	{"id": "6-4", "chapter": 6, "name": "暴風岬角", "teach": "終章",
		"intro": "風暴最大的岬角，浪擊最強。深海之王在這裡。",
		"rules": {"theme": "coast_cliff", "map": "XL", "day": 360.0, "quota": 40.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 1, "fish": [], "fish_epic": ["bluefin"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到藍鰭鮪"}, {"stat": "catch_legend", "text": "釣到傳說魚", "min": 1}],
		"reward": {"gold": 500, "items": {"lure_rainbow": 3}}},
	# User request ("換成土屋主題"): the adobe village's five branches (the numbers mine for now, to change).
	{"id": "7-1", "chapter": 7, "name": "綠洲土屋", "teach": "第一次到土屋聚落：土屋、矮土牆和椰棗樹",
		"intro": "渡石第一次把你帶到人類的世界——很久很久以前。綠洲邊上幾戶土屋，椰棗樹沿著池塘長，水裡游著尼羅野鯪。",
		"rules": {"night_fails": true, "theme": "adobe", "map": "S", "ponds": [2, 0], "day": 270.0, "quota": 17.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 8, "escalate": false, "evil": false, "fish": ["labeo"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到尼羅野鯪"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 320}},
	{"id": "7-2", "chapter": 7, "name": "河畔田園", "teach": "土牆圍起的田，找缺口進出",
		"intro": "河邊的田都圍著矮土牆，只留著小小的缺口。灌溉水塘裡，電鯰在泥底埋伏。",
		"rules": {"night_fails": true, "theme": "adobe", "map": "M", "ponds": [3, 0], "day": 300.0, "quota": 25.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false,
			"mods": {"farm": {"fenced": 0.95, "fields": 6}}, "fish": ["electric_catfish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到電鯰"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 360}},
	{"id": "7-3", "chapter": 7, "name": "沙霧水渠", "teach": "整晚的沙塵暴：看不遠，水鬼也在",
		"intro": "風一起，沙塵就蓋過了土屋的屋頂——今晚的沙塵暴一整夜都不會停。水渠深處，虎魚咬著倒游鯰的群。",
		# (user request, 12/10 - the design review's 1.3 B: chapters 7-12 played the same five nights; each map's third
		# branch has a rule of its own now, made of what the game already has - the free run's curses and nights)
		"rules": {"theme": "adobe", "map": "L", "ponds": [5, 1], "day": 330.0, "quota": 31.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "water_ghost": 1.6, "weather": [["SANDSTORM", 1.0e9]], "critters": 5,
			"fish": ["tigerfish", "synodontis"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到虎魚或倒游鯰"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 400}},
	{"id": "7-4", "chapter": 7, "name": "鬣狗出沒", "teach": "鬣狗從沙地那頭過來",
		"intro": "聚落外的沙地上，天黑以後鬣狗結群出沒。大湖深處住著巨虎魚。",
		"rules": {"wall": 0.4, "theme": "adobe", "map": "L", "ponds": [3, 1], "day": 330.0, "quota": 33.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": {"SANDSTORM": 0.2, "FOG": 0.15}, "critters": 4,
			"mods": {"animals": {"hyena": 1.5, "camel": 0.8, "fox": 0.5}}, "fish": [], "fish_epic": ["goliath_tigerfish"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到巨虎魚"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 440}},
	{"id": "7-5", "chapter": 7, "name": "大河雷雨", "teach": "土屋聚落的終點",
		"intro": "雷雨打在土屋的平屋頂上，大河暴漲。裸臀魚從河底游進了聚落旁的深潭。",
		"rules": {"wall": 0.4, "theme": "adobe", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 41.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 4,
			"fish": [], "fish_epic": ["gymnarchus"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到裸臀魚"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 600, "items": {"lure_rainbow": 2}}},
	# User request ("開始做中國風第 11 章"): the Chinese village's five branches (the numbers mine for now,
	# to change).
	{"id": "8-1", "chapter": 8, "name": "柳岸池塘", "teach": "第一次到中式古鎮：石屋、涼亭和柳樹",
		"intro": "古殿前的池塘邊，柳條垂到水面。石屋的院子裡擺著水缸，紅燈籠沿著石板路一路亮到林邊。",
		"rules": {"night_fails": true, "theme": "china", "map": "S", "ponds": [2, 0], "day": 270.0, "quota": 16.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 8, "escalate": false, "evil": false, "fish": ["spotted_steed"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到花䱻"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 300}},
	{"id": "8-2", "chapter": 8, "name": "涼亭水榭", "teach": "白牆圍起的菜園，找門進出",
		"intro": "池塘邊一座接一座的涼亭，菜園都圍著白牆，只開著小小的門。鰣魚游進了池子。",
		"rules": {"night_fails": true, "theme": "china", "map": "M", "ponds": [3, 0], "day": 300.0, "quota": 24.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false,
			"mods": {"farm": {"fenced": 0.95, "fields": 5}}, "fish": ["reeves_shad"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鰣魚"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 340}},
	{"id": "8-3", "chapter": 8, "name": "霧鎖樓閣", "teach": "樓閣的燈籠整夜亮著：龍一開始就醒了",
		"intro": "雙層的樓閣在霧裡只看得到屋簷，簷下的燈籠整夜亮著，龍一開始就被引來了。河灣深處，刀鱭成群游過，還有長嘴的鯮魚在追。",
		# (user request, 12/10 - the design review's 1.3 B: chapters 7-12 played the same five nights; each map's third
		# branch has a rule of its own now, made of what the game already has - the free run's curses and nights)
		"rules": {"theme": "china", "map": "L", "ponds": [5, 1], "day": 330.0, "quota": 30.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "big_wake": 0, "water_ghost": 1.6, "weather": "foggy", "critters": 5,
			"mods": {"farm": {"extras": ["cn_tower"], "extra": Vector2i(1, 1)}}, "fish": ["coilia", "luciobrama"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到刀鱭或鯮魚"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 380}},
	{"id": "8-4", "chapter": 8, "name": "竹林狼影", "teach": "狼群穿過竹林",
		"intro": "鎮外的竹林越來越密。天黑以後，狼從竹林裡出來。深潭裡住著巨魾。",
		"rules": {"wall": 0.4, "theme": "china", "map": "L", "ponds": [3, 1], "day": 330.0, "quota": 32.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": {"FOG": 0.25, "DRIZZLE": 0.3}, "critters": 4,
			"mods": {"animals": {"wolf": 1.5, "deer": 0.8, "fox": 1.0}, "yard": {"groves": [{"kind": "bamboo", "models": ["cn_bamboo"], "count": 5,
				"rows": Vector2i(2, 3), "cols": Vector2i(3, 5), "gap": 120.0, "jitter": 30.0, "fill": 0.55, "size": Vector2(40, 0)}]}}, "fish": [], "fish_epic": ["goonch"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到巨魾"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 420}},
	{"id": "8-5", "chapter": 8, "name": "古鎮雷雨", "teach": "中式古鎮的終點",
		"intro": "雷雨的晚上，大河漲水，鎮上的新街也泡在雨裡。中華鱘從大河游進了鎮外的深潭。",
		"rules": {"wall": 0.4, "theme": "china", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 40.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 4,
			"mods": {"farm": {"houses": ["cn_house", "cn_shop_1", "cn_shop_2", "cn_shop_3", "cn_shop_4"],
				"barns": ["cn_shop_1", "cn_shop_2", "cn_shop_3", "cn_shop_4", "cn_house"]}}, "fish": [], "fish_epic": ["chinese_sturgeon"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到中華鱘"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 580, "items": {"lure_rainbow": 2}}},
	# (the English village's branches: their trees in a season - MapTree.SEASON_KINDS; user request, 12/7: no
	# longer one for each branch, summer or autumn at random each time a map is made - MapGenerator.SEASONS)
	{"id": "9-1", "chapter": 9, "name": "教堂池塘", "teach": "第一次到英式村莊：石牆、樹籬和教堂",
		"intro": "小教堂的尖塔下有一座池塘。石牆圍起來的牧場一路延伸到林邊。",
		"rules": {"night_fails": true, "theme": "england", "map": "S", "ponds": [2, 0], "day": 270.0, "quota": 15.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 8, "escalate": false, "evil": false, "fish": ["gudgeon"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鮈魚"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 280}},
	{"id": "9-2", "chapter": 9, "name": "石牆牧場", "teach": "石牆圍起的牧場，找缺口進出",
		"intro": "一塊塊牧場都圍著乾砌石牆和樹籬，只留著小小的缺口。牧場邊的池塘有圓鰭雅羅魚。",
		"rules": {"night_fails": true, "theme": "england", "map": "M", "ponds": [3, 0], "day": 300.0, "quota": 23.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false,
			"mods": {"farm": {"fenced": 0.95, "fields": 6}}, "fish": ["chub"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到圓鰭雅羅魚"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 320}},
	{"id": "9-3", "chapter": 9, "name": "霧中古塔", "teach": "古塔的鬼：小鬼多兩隻，也更愛搗亂",
		"intro": "古塔孤零零地站在霧裡，塔裡住著不肯走的鬼，今晚特別多。河灣的深處，有東西在水底游動。",
		# (user request, 12/10 - the design review's 1.3 B: chapters 7-12 played the same five nights; each map's third
		# branch has a rule of its own now, made of what the game already has - the free run's curses and nights)
		"rules": {"theme": "england", "map": "L", "ponds": [5, 1], "day": 330.0, "quota": 29.0, "ghosts": 4, "meddle": 5, "big_ghost": true, "water_ghost": 1.6, "weather": "foggy", "critters": 5,
			"mods": {"farm": {"extras": ["eng_tower"], "extra": Vector2i(1, 1)}}, "fish": ["barbel", "zander"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到歐洲鲃或白梭吻鱸"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 360}},
	{"id": "9-4", "chapter": 9, "name": "荒原狼嚎", "teach": "狼群越過荒原",
		"intro": "村莊外的荒原，石牆越來越少。天黑以後，狼群從荒原那頭過來。",
		"rules": {"wall": 0.4, "theme": "england", "map": "L", "ponds": [3, 1], "day": 330.0, "quota": 31.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": {"FOG": 0.25, "DRIZZLE": 0.3}, "critters": 4,
			"mods": {"animals": {"wolf": 1.5, "deer": 0.8, "fox": 1.0}, "farm": {"fenced": 0.5}}, "fish": [], "fish_epic": ["sea_trout"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到海鱒"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 400}},
	{"id": "9-5", "chapter": 9, "name": "河谷暴風雨", "teach": "英式村莊的終點",
		"intro": "暴風雨的晚上，河谷裡的湖水翻騰。深湖的巨型褐鱒浮上來覓食。",
		"rules": {"wall": 0.4, "theme": "england", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 39.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 4, "fish": [], "fish_epic": ["ferox_trout"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到巨型褐鱒"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 560, "items": {"lure_rainbow": 2}}},
	# User request (the human world's other villages, made as ordinary places - the two whose models the
	# user has sent): the Japanese village's branches - the shrine pond, the bamboo path, the torii in the
	# fog, the forest the wolves roam, the typhoon night - and the English village's - the chapel pond,
	# the walled pastures, the old tower in the fog, the moor the wolves cross, the storm in the valley -
	# each with its own fish. All of the numbers mine for now, the user's to change.
	# User report ("風格地圖的樹種不要混用"): the trees in one season at a time (MapTree.SEASON_KINDS) - spring's
	# cherry blossom, summer green or autumn's red maples, never mixed. User request (12/7, "讓每次載進去變化性
	# 高一些"): no longer a season for each branch - picked at random each time a map is made (a level's
	# "season" would still hold one; none does).
	{"id": "10-1", "chapter": 10, "name": "神社池", "teach": "第一次到日式山村：鳥居、石燈籠、竹籬",
		"intro": "渡石把你帶到一座小神社前。鳥居後面的池子很清，山上流下來的魚在裡面。",
		"rules": {"night_fails": true, "theme": "japan", "map": "S", "ponds": [2, 0], "day": 270.0, "quota": 15.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 8, "escalate": false, "evil": false, "fish": ["amago"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到天魚"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 260}},
	{"id": "10-2", "chapter": 10, "name": "竹林小徑", "teach": "竹林擋住視線，沿著小徑找水",
		"intro": "竹林一片接著一片，風吹過沙沙作響。竹林深處的水塘有櫻鱒。",
		"rules": {"night_fails": true, "theme": "japan", "map": "M", "ponds": [3, 0], "day": 300.0, "quota": 23.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false,
			"mods": {"yard": {"groves": [{"kind": "bamboo", "models": ["cn_bamboo"], "count": 5, "rows": Vector2i(2, 3), "cols": Vector2i(3, 5), "gap": 120.0, "jitter": 30.0, "fill": 0.5, "size": Vector2(40, 0)}]}},
			"fish": ["sakura_masu"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到櫻鱒"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 300}},
	{"id": "10-3", "chapter": 10, "name": "霧中鳥居", "teach": "山女魚溯溪：今晚到處都是山女魚",
		"intro": "一座接一座的鳥居消失在霧裡。今晚山女魚成群溯溪，到處都是，運氣好還會遇到金色的。起霧的晚上，水裡也有別的東西在動。",
		# (user request, 12/10 - the design review's 1.3 B: chapters 7-12 played the same five nights; each map's third
		# branch has a rule of its own now, made of what the game already has - the free run's curses and nights)
		"rules": {"theme": "japan", "map": "L", "ponds": [5, 1], "day": 330.0, "quota": 29.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "water_ghost": 1.6, "weather": "foggy", "critters": 5, "storm_fish": "yamame",
			"fish": ["hasu", "nigoro"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到馬口魚或似五郎鮒"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 340}},
	{"id": "10-4", "chapter": 10, "name": "山犬之森", "teach": "山犬出沒",
		"intro": "山村後面的森林，鹿和狐狸很多。天黑以後，山犬從林子裡出來。",
		"rules": {"wall": 0.4, "theme": "japan", "map": "L", "ponds": [3, 1], "day": 330.0, "quota": 31.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": {"FOG": 0.2, "DRIZZLE": 0.25}, "critters": 4,
			"mods": {"animals": {"wolf": 1.4, "deer": 1.2, "fox": 1.0}}, "fish": [], "fish_epic": ["biwa_trout"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到琵琶鱒"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 380}},
	{"id": "10-5", "chapter": 10, "name": "颱風之夜", "teach": "日式山村的終點",
		"intro": "颱風來的晚上，河水暴漲。大魚從河口游進了村裡的池塘。",
		"rules": {"wall": 0.4, "theme": "japan", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 39.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 4, "fish": [], "fish_epic": ["akame"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到日本尖吻鱸"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 540, "items": {"lure_rainbow": 2}}},
	# User request (the human world's countryside - an ordinary place, not a ruin: user decision): its
	# branches - the paddies' pond, the farm with its barns, the orchard in the fog, the pasture the
	# wolves come down to, the village by the big river - each with its own fish. All of the numbers
	# mine for now, the user's to change.
	{"id": "11-1", "chapter": 11, "name": "稻田水塘", "teach": "第一次到鄉村：田、籬笆和農舍，繞過去找水",
		"intro": "渡石把你帶到一片農田邊。田邊挖了灌溉用的水塘，田裡的小魚游進了塘裡。",
		"rules": {"night_fails": true, "theme": "countryside", "map": "S", "ponds": [2, 0], "day": 270.0, "quota": 14.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 8, "escalate": false, "evil": false, "fish": ["paradise_fish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到蓋斑鬥魚"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 240}},
	{"id": "11-2", "chapter": 11, "name": "穀倉與魚塭", "teach": "收割過的田、乾草捆擋路",
		"intro": "幾戶農家和穀倉，田剛收割完，乾草捆成一卷一卷躺在田裡。農家的魚塭還有魚。",
		"rules": {"night_fails": true, "theme": "countryside", "map": "M", "ponds": [3, 0], "day": 300.0, "quota": 22.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false,
			"mods": {"farm": {"crops": {"plough": 0.4, "stubble": 3.0, "pumpkin": 0.4, "greens": 0.2}}},
			"fish": ["bream"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到武昌魚"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 280}},
	{"id": "11-3", "chapter": 11, "name": "霧中果園", "teach": "油不夠：營火的油只有一半，燈也燒得快",
		"intro": "果園裡的果子沒人摘，落了一地。營地帶來的油只剩一半，燈油也燒得特別快。起霧的晚上，池塘裡有東西在動。",
		# (user request, 12/10 - the design review's 1.3 B: chapters 7-12 played the same five nights; each map's third
		# branch has a rule of its own now, made of what the game already has - the free run's curses and nights)
		"rules": {"theme": "countryside", "map": "L", "ponds": [5, 1], "day": 330.0, "quota": 28.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "water_ghost": 1.6, "weather": "foggy", "critters": 5, "fuel": 250.0, "drain": 1.6,
			"mods": {"yard": {"groves": [{"kind": "fruit", "models": ["farm_fruit_1", "farm_fruit_2", "farm_fruit_3"], "count": 2,
				"rows": Vector2i(2, 3), "cols": Vector2i(3, 4), "gap": 105.0, "jitter": 8.0}]}},
			"fish": ["culter", "bighead_carp"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到翹嘴鮊或鱅魚"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 320}},
	{"id": "11-4", "chapter": 11, "name": "山腳牧場", "teach": "狼群下山",
		"intro": "靠山的牧場，柵欄圍著空蕩的草地。天黑以後，狼從山上下來。",
		"rules": {"wall": 0.4, "theme": "countryside", "map": "L", "ponds": [3, 1], "day": 330.0, "quota": 30.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": {"FOG": 0.2, "DRIZZLE": 0.25}, "critters": 4,
			"mods": {"animals": {"wolf": 1.5, "deer": 0.6}, "farm": {"fenced": 0.9}}, "fish": [], "fish_epic": ["black_carp"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到青魚"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 360}},
	{"id": "11-5", "chapter": 11, "name": "大河村落", "teach": "鄉村的終點",
		"intro": "大河邊的村落，田一路種到河岸。暴風雨的晚上，河裡的大魚游進了溝渠和池塘。",
		"rules": {"wall": 0.4, "theme": "countryside", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 38.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 4, "fish": [], "fish_epic": ["yellowcheek"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到鱤魚"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 520, "items": {"lure_minnow": 4}}},
	# User request (the ruined human world - the human world's last map now, the city; docs/RUINED_WORLD.md): five
	# branches, small to extra large - the flooded crossing, the overgrown park, the old canals, the
	# sunken metro, the river mouth's harbour - each with its own fish (the fish people kept, living
	# on). All of the numbers mine for now, the user's to change.
	{"id": "12-1", "chapter": 12, "name": "積水街口", "teach": "第一次進城：建築擋路、繞路找水",
		"intro": "渡石最後把你帶到人類的城市，人已經不在了。路口塌陷積了水，水裡有人類留下的魚。",
		"rules": {"night_fails": true, "theme": "city", "map": "S", "ponds": [2, 0], "day": 270.0, "quota": 14.0, "ghosts": 0, "big_ghost": false, "water_ghost": 0.0, "hunters": false, "weather": "clear", "critters": 6, "escalate": false, "evil": false, "fish": ["guppy"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到孔雀魚"}, {"stat": "time_left", "text": "還剩 60 秒以上就達標離開", "min": 60}],
		"reward": {"gold": 220}},
	{"id": "12-2", "chapter": 12, "name": "荒廢公園", "teach": "長滿雜草的公園與人工湖",
		"intro": "長滿雜草的公園，人工湖還在。以前的人在這裡餵錦鯉。",
		"rules": {"night_fails": true, "theme": "city", "map": "M", "ponds": [2, 1], "day": 300.0, "quota": 22.0, "ghosts": 1, "meddle": 3, "big_ghost": false, "weather": "mild", "critters": 6, "escalate": false,
			"mods": {"trees": 18, "ruins": {"road": 180.0, "block_min": Vector2(380, 340), "block_max": Vector2(600, 520), "lots": Vector2i(1, 3), "alley": 60.0, "setback": 20.0, "vacant": 0.45, "fallen": 0.1, "water_gap": 60.0, "towers": 0, "few": 3.0}},
			"fish": ["clown_knifefish"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到小丑刀"}, {"stat": "catch_rare", "text": "一晚釣到 2 條稀有魚", "min": 2}],
		"reward": {"gold": 260}},
	{"id": "12-3", "chapter": 12, "name": "舊運河區", "teach": "暗潮：稀有的魚上鉤的機會加倍",
		"intro": "運河兩岸的老屋都空了，有幾間已經塌成瓦礫。今晚運河裡暗潮湧動，稀有的魚特別多；起霧的晚上，水裡也有別的東西在動。",
		# User request (12/8, "6B"): the outline puts 12-3 in Fuzhou, on the south bank (Willow, the old altar, the Lin
		# family - docs/MAIN_STORY_OUTLINE.md §12), so it's the Chinese town's houses and shops gone to ruin, not the
		# city's streets: weathered hardest, mossy and rust-streaked, a share of them fallen to rubble; its river the
		# canal, walled, under stone bridges; its plots gone to grass behind broken tile walls; its lanterns mostly
		# dark; crows, no hens. Its waters stay the ruined city's (the chapter's fish, the night as hard as it was).
		# (user request, 12/10 - the design review's 1.3 B: chapters 7-12 played the same five nights; each map's third
		# branch has a rule of its own now, made of what the game already has - the free run's curses and nights)
		"rules": {"theme": "china", "waters": "city", "map": "L", "ponds": [5, 1], "day": 330.0, "quota": 28.0, "ghosts": 2, "meddle": 3, "big_ghost": true, "water_ghost": 1.6, "weather": "foggy", "critters": 4, "rare_mult": 2.0,
			"mods": {"aged": {"age": 1.0, "moss": 0.75, "rust": 0.35},
				"river": {"half": Vector2(85.0, 85.0), "canal": true, "bridge": "stone"},
				"trees": 22,
				"farm": {"houses": ["cn_house", "cn_shop_1", "cn_shop_2", "cn_shop_3", "cn_shop_4"],
					"barns": ["cn_shop_1", "cn_shop_2", "cn_shop_3", "cn_shop_4", "cn_house"], "extras": ["cn_tower"], "extra": Vector2i(0, 1),
					"fallen": 0.3, "fields": 2, "crops": {"pasture": 1.0}, "fenced": 0.6},
				"yard": {"lit_most": 2, "things": [
					{"kind": "lantern", "models": ["cn_red_lantern"], "count": 6, "where": "track", "lit": 0.15, "size": Vector2(8, 0)},
					{"kind": "lamp", "models": ["cn_lamp_1", "cn_lamp_2", "cn_lamp_3", "cn_lamp_4"], "count": 3, "lit": 0.15, "size": Vector2(14, 0)},
					{"kind": "jar", "models": ["cn_jar"], "count": 3, "where": "building", "size": Vector2(15, 0)},
					{"kind": "well", "models": ["cn_well"], "count": 1, "size": Vector2(20, 0)}]},
				"animal_count": 1, "animals": {"crow": 1.0},
				"shore_extras": {"reeds": 0.22, "lilypad": 0.06, "driftwood": 0.04}},
			"fish": ["redtail_catfish", "two_headed_carp"], "fish_epic": []},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到紅尾鯰或雙頭變異鯉"}, {"stat": "species_both", "text": "兩種獨有魚都釣到", "min": 2}],
		"reward": {"gold": 300}},
	{"id": "12-4", "chapter": 12, "name": "塌陷地鐵坑", "teach": "野狗出沒",
		"intro": "路面整片塌下去，露出淹水的地鐵隧道。野狗在附近遊蕩。",
		"rules": {"wall": 0.4, "theme": "city", "map": "L", "ponds": [2, 1], "day": 330.0, "quota": 30.0, "ghosts": 2, "meddle": 4, "big_ghost": true, "weather": {"FOG": 0.25, "DRIZZLE": 0.2}, "critters": 3, "mods": {"animals": {"wolf": 1.5}}, "fish": [], "fish_epic": ["electric_eel"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到電鰻"}, {"stat": "animal_hit", "text": "沒被野獸撲到", "max": 0}],
		"reward": {"gold": 340}},
	{"id": "12-5", "chapter": 12, "name": "河口港區", "teach": "城市的終點",
		"intro": "河流出海的地方，碼頭和倉庫都荒了。暴風雨中，大魚從海裡游上來。",
		"rules": {"wall": 0.4, "theme": "city", "map": "XL", "ponds": [5, 1], "day": 360.0, "quota": 38.0, "ghosts": 3, "meddle": 5, "big_ghost": true, "weather": "stormy", "critters": 3, "fish": [], "fish_epic": ["tarpon"]},
		"stars": [{"stat": "branch_fish", "min": 1, "text": "釣到大海鰱"}, {"stat": "storm", "text": "在暴風雨中撐過去", "min": 1}],
		"reward": {"gold": 500, "items": {"lure_rainbow": 2}}},
]


## User design (post-game): the free run with curses, each paying a share
## more gold on the way out.
const CURSES := {
	"fog": {"name": "濃霧", "desc": "整輪都是霧", "bonus": 0.2},
	"early": {"name": "早醒", "desc": "龍一開始就醒", "bonus": 0.3},
	"dry": {"name": "枯油", "desc": "營火和燈油只有一半", "bonus": 0.25},
	"rush": {"name": "急潮", "desc": "時間少 40%", "bonus": 0.25},
	"greed": {"name": "貪念", "desc": "額度多 50%", "bonus": 0.3},
	"horde": {"name": "群鬼", "desc": "多 2 隻小鬼", "bonus": 0.2},
}
const CURSE_ORDER := ["fog", "early", "dry", "rush", "greed", "horde"]

## Gold for each new star, and for a chapter's every star.
const STAR_GOLD := 15
const CHAPTER_GOLD := 200

## The run stats that are a run's own (not added up into Profile.records).
const RUN_ONLY := ["elapsed", "time_left", "evil", "species", "species_both", "branch_fish", "oil_left", "streak", "streak_best", "near_water",
	"light_stage", "quota_met", "big_awake", "mode_lure", "brightness_changed", "fire_left",
	"first_cast_far", "casts", "night", "fish_run", "storm", "fog", "escape_phase"]

## User request: achievements - [id, category, name, what it takes, gold,
## check]. check: {"life": stat, "min": n} (lifetime, Profile.records),
## {"run": stat, "min"/"max": n, "won": true} (one run), {"stars": n},
## {"chapter": n} (cleared), {"level": id}, {"log": percent},
## {"all": [checks]}.
const ACHIEVEMENTS := [
	["first_crossing", "旅程", "初渡", "通過 1-1「林間淺池」", 30, {"level": "1-1"}],
	["chapter_2", "旅程", "秋沼行者", "通過第二章", 100, {"chapter": 2}],
	["chapter_3", "旅程", "鐵鍊聽者", "通過第三章", 150, {"chapter": 3}],
	["chapter_4", "旅程", "荒野旅人", "通過第四章", 200, {"chapter": 4}],
	["chapter_5", "旅程", "邪祭見證", "通過第五章", 300, {"chapter": 5}],
	# (six maps, six chapters: the story ends with the sixth, 海崖)
	["chapter_6", "旅程", "崖頂夜釣客", "通過第六章，渡湖紀行完結", 300, {"chapter": 6}],
	# (user request - the ruined human world: its maps' chapters, each its own)
	["chapter_7", "旅程", "綠洲釣客", "通過第七章「土屋聚落」", 300, {"chapter": 7}],
	["chapter_8", "旅程", "古鎮釣客", "通過第八章「中式古鎮」", 300, {"chapter": 8}],
	["chapter_9", "旅程", "村莊釣客", "通過第九章「英式村莊」", 300, {"chapter": 9}],
	["chapter_10", "旅程", "竹林釣客", "通過第十章「日式山村」", 300, {"chapter": 10}],
	["chapter_11", "旅程", "田園釣客", "通過第十一章「鄉村」", 300, {"chapter": 11}],
	["chapter_12", "旅程", "城市拾荒者", "通過第十二章「荒廢都市」", 300, {"chapter": 12}],
	["stars_45", "旅程", "滿天星", "收集 45 顆星", 200, {"stars": 45}],
	# (user request, 12/10 - the design review's 5.1 B: it said "all 78" - the lake's six chapters' - but any 78 of
	# the twelve chapters' count, so it says what it is now; C: all the stars, its own)
	["stars_75", "旅程", "渡湖紀行", "收集 78 顆星", 500, {"stars": 78}],
	["stars_all", "旅程", "滿天星河", "收集全部 168 顆星", 1000, {"stars": 168}],
	["catch_100", "釣技", "百尾", "總共釣到 100 條魚", 100, {"life": "catch", "min": 100}],
	["catch_1000", "釣技", "千尾", "總共釣到 1000 條魚", 500, {"life": "catch", "min": 1000}],
	["far_50", "釣技", "遠方的回應", "釣到 50 條遠海大魚", 120, {"life": "catch_far", "min": 50}],
	["swipe_30", "釣技", "反甩大師", "反甩成功 30 次", 120, {"life": "swipe_hit", "min": 30}],
	["streak_10", "釣技", "一線不斷", "一輪裡連續釣到 10 條，中間沒跑掉任何一條", 150, {"run": "streak_best", "min": 10}],
	["lure_50", "釣技", "路亞手", "用路亞釣到 50 條", 120, {"life": "catch_lure", "min": 50}],
	["legend", "收集", "傳說", "釣到第一條傳說魚", 150, {"life": "catch_legend", "min": 1}],
	["log_50", "收集", "圖鑑半滿", "圖鑑收集 50%", 200, {"log": 50}],
	["stun_20", "生存", "光之盾", "用強光定住龍 20 次", 150, {"life": "big_ghost_stun", "min": 20}],
	["free_10", "生存", "九死一生", "從龍爪下掙脫 10 次", 150, {"life": "grab_escaped", "min": 10}],
	["night_5", "生存", "夜行者", "入夜後成功離開 5 次", 150, {"life": "escaped_night", "min": 5}],
	["one_lamp", "生存", "一盞到底", "有天黑的一輪，沒回營火補油就成功離開", 80,
		{"all": [{"run": "refuel", "max": 0, "won": true}, {"run": "timed", "min": 1}]}],
	["untouched", "生存", "毫髮無傷", "一輪裡沒被抓、沒被偷、沒被撲倒、沒被水鬼抓，成功離開（大地圖）", 150,
		{"all": [{"run": "grabbed", "max": 0, "won": true}, {"run": "stolen", "max": 0}, {"run": "animal_hit", "max": 0},
			{"run": "water_ghost_hit", "max": 0}, {"run": "big_map", "min": 1}]}],
	["gambler", "邪祭", "賭徒", "額度滿後繼續獻祭，帶回史詩供品", 150, {"run": "offering_epic", "min": 1, "won": true}],
	["pure_20", "邪祭", "純淨之手", "沒有邪惡供品成功離開 20 次", 150, {"life": "pure_escape", "min": 20}],
	["rotten_10", "邪祭", "腐敗的饋贈", "獻祭 10 條腐魚", 100, {"life": "rotten_sacrifice", "min": 10}],
	["regular", "營地", "老主顧", "跟青蛙商人買東西 20 次", 100, {"life": "purchases", "min": 20}],
	["willow_10", "營地", "老龜之友", "跟老龜說話 10 次", 80, {"life": "willow_talk", "min": 10}],
	["dancer", "隱藏", "水鬼的舞伴", "一輪裡被水鬼抓 3 次還成功離開", 100, {"run": "water_ghost_hit", "min": 3, "won": true}],
	["feeder", "隱藏", "餵龍人", "一輪裡用魚引開龍 3 次", 100, {"run": "big_ghost_lured", "min": 3}],
	["one_cast", "隱藏", "一竿入魂", "一輪的第一竿就釣到遠海大魚", 80, {"run": "first_cast_far", "min": 1}],
	["dragon_joke", "隱藏", "龍就只是個笑話!", "龍熄滅營火之後，還從渡石逃了出去", 1000, {"run": "escaped_doused", "min": 1, "won": true}],
]

## The tutorials: steps of [what Willow says, until (a stat reaching "min"
## or "after" seconds), target (where the guide arrow points, or "")].
## Words in braces are the controls, put for a touchscreen or a keyboard
## (CONTROLS).
const TUTORIALS := {
	"first_cast": [
		# (User request, 12/8 "7A": the outline's opening lines on reaching 1-1 and with the offering made - StoryLines)
		["先釣魚，再到祭壇那裡。走到水邊吧（{move}）。", {"stat": "near_water", "min": 1}, "water"],
		["{cast}，就能把浮標拋出去。", {"stat": "casts", "min": 1}, ""],
		["等浮標整個沉下去、水花濺起來再{strike}！太早拉會把魚嚇跑。", {"stat": "hook", "min": 1}, ""],
		["上鉤了！{reel}收線；張力條變紅就先放手。", {"stat": "catch", "min": 1}, ""],
		["釣到了！魚放進背包裡了。把牠帶去祭壇。", {"stat": "near_altar", "min": 1}, "altar"],
		["在祭壇旁{act}「獻祭」，選魚交出去。", {"stat": "quota_met", "min": 1}, "altar"],
		["額度滿了，石頭亮了，就能回家了。走進渡石的光裡；祭壇送的魚骨，回營地能換錢。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"reach": [
		["{far}，拋得越遠。遠處的魚比較大，也值得比較多。", {"after": 7.0}, ""],
		["試試把浮標拋到池塘中間，釣一條遠海大魚。", {"stat": "catch_far", "min": 1}, "water"],
		["大魚拉力強。張力條太紅就放手，讓牠跑一下再收。", {"after": 7.0}, ""],
		["湊滿額度，就能回去了。", {"stat": "quota_met", "min": 1}, "altar"],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"bait": [
		["餌只剩兩份。用完就不能用浮標釣了。", {"after": 6.0}, ""],
		["有些石頭可以翻開，底下常有蟲子。走過去{act}「翻開」。", {"stat": "flip_rock", "min": 1}, "rock"],
		["草地上的小動物也能抓來當活餌，比普通的餌好用。", {"stat": "grab_bait", "min": 1}, "critter"],
		["好，餌夠了。繼續釣吧。", {"stat": "quota_met", "min": 1}, ""],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"lamp": [
		["上方是剩下的時間。時間到天就黑了，這裡天黑前一定要離開。", {"after": 7.0}, ""],
		["天會一點一點暗下來。燈會自己維持一樣亮，但越晚越耗油。", {"after": 7.0}, ""],
		["右上角是燈油。", {"after": 6.0}, ""],
		["油不夠時回營火，就能把燈加滿。", {"stat": "refuel", "min": 1}, "camp"],
		["記得時間。湊滿額度就離開。", {"stat": "quota_met", "min": 1}, ""],
		["快，渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"ghost": [
		["看到那個飄來飄去的影子了嗎？小鬼會偷餌、剪線、偷魚。", {"after": 7.0}, ""],
		["牠靠過來時，{flash}，用強光照牠，就會定住一陣子。", {"stat": "ghost_stun", "min": 1}, ""],
		["做得好。小鬼不會殺人，但很煩人。別讓牠偷走你的魚。", {"stat": "quota_met", "min": 1}, ""],
		["走吧。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"hotspot": [
		["水面那一圈圈的漣漪，是魚群。在那裡下竿，好魚比較多。", {"stat": "catch_hotspot", "min": 1}, "hotspot"],
		["顏色特別深的小潭是暗潭，稀有的魚住在那裡。", {"stat": "catch_rare", "min": 1}, "rare"],
		["漣漪釣過一次就會換地方。跟著牠走。", {"stat": "quota_met", "min": 1}, ""],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"lure": [
		["商人給的假餌在背包裡。{mode}，換成路亞。", {"stat": "mode_lure", "min": 1}, ""],
		["路亞要邊收線，魚才會追上來咬。拋出去以後{reel}慢慢收。", {"stat": "catch_lure", "min": 1}, "water"],
		["假餌被扯斷就沒了。張力太紅時一定要放手。", {"stat": "quota_met", "min": 1}, ""],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"weather": [
		["起霧了，燈照不遠。慢慢走，別迷路。", {"stat": "fish_run", "min": 1}, ""],
		["魚汛來了！這段時間魚特別容易上鉤，把握機會。", {"stat": "catch_fishrun", "min": 3}, "water"],
		["天氣還會再變。湊滿額度就走。", {"stat": "quota_met", "min": 1}, ""],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"water_ghost": [
		["暴風雨會讓水鬼更活躍。", {"after": 6.0}, ""],
		["站在岸邊、浮標又落在很近的地方，水鬼就可能冒出來拖住你。拋遠一點。", {"after": 8.0}, ""],
		["站在棧橋上釣，水鬼比較難抓到你。", {"stat": "catch_dock", "min": 1}, "dock"],
		["湊滿額度就離開。", {"stat": "quota_met", "min": 1}, ""],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	# (user request: no oil drums on the map any more - the lesson is the camp fire's oil, all there is)
	"oil": [
		["營火的油不多了，地圖上也找不到油可以補。營火熄了，營地就不再安全。", {"after": 7.0}, "camp"],
		["煤燈的油是從營火補的：補一次，營火就少一些。燈夠亮就好，省著點用。", {"after": 9.0}, ""],
		["湊滿額度就走，別等營火燒完。", {"stat": "quota_met", "min": 1}, ""],
		["渡石亮了。", {"stat": "escaped", "min": 1}, "escape"],
	],
	# (User request, 12/5: the dragon is called the dragon; it roars as it comes now, so that is how to know it.)
	"big_ghost": [
		["天色暗了以後，龍會醒來。聽到龍吼就是牠。", {"stat": "big_awake", "min": 1}, ""],
		["牠會被燈光吸引：燈照到牠，牠就會衝過來。", {"after": 7.0}, ""],
		["被盯上就把燈調暗、離開牠的視線，或躲回營火的光圈裡。", {"after": 8.0}, "camp"],
		["牠進不了營火的光圈。小心地釣，湊滿額度。", {"stat": "quota_met", "min": 1}, ""],
		["額度滿了，鬼群會更兇。快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
	"flash_big": [
		["強光也能定住龍。牠靠近時，{flash}，照牠的臉。", {"stat": "big_ghost_stun", "min": 1}, ""],
		["被抓住的時候，強光照牠也能掙脫。", {"stat": "quota_met", "min": 1}, ""],
		["快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
	"lure_throw": [
		["龍很貪吃。先選一條魚當誘餌：{lure}。", {"stat": "big_ghost_lured", "min": 1}, ""],
		["牠在吃的時候不會管你。趁現在。", {"stat": "quota_met", "min": 1}, ""],
		["快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
	"heart": [
		["這一趟時間很緊，夜一定會來。入夜後龍會直接追你。", {"after": 7.0}, ""],
		["漣漪裡偶爾會釣到一顆還在跳的心臟。帶著牠，被抓時能救你一命。", {"stat": "heart_got", "min": 1}, "hotspot"],
		["有心臟了。被抓住的時候，按畫面上的心臟就能掙脫。", {"stat": "quota_met", "min": 1}, ""],
		["快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
	"hunters": [
		["雪地上的狼靠太近，就會盯上你。", {"stat": "beast_seen", "min": 1}, ""],
		["被撲倒時，身上的魚會掉在地上。用強光照牠，牠會嚇跑。", {"stat": "beast_scare", "min": 1}, ""],
		["掉在地上的魚可以撿回來。湊滿額度就走。", {"stat": "quota_met", "min": 1}, ""],
		["快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
	"fight": [
		["這裡的魚很會掙扎。魚往外衝時，先放手，讓牠跑。", {"stat": "fight_run", "min": 1}, ""],
		["往旁邊衝時，{swipe}，就是反甩。", {"stat": "swipe_hit", "min": 1}, ""],
		["魚跳出水面時一定要放手，不然會被甩掉。", {"stat": "quota_met", "min": 1}, ""],
		["快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
	"offerings": [
		["這次額度滿了先別急著走。", {"stat": "quota_met", "min": 1}, ""],
		["繼續獻祭，供品池會多出更好的供品。跟老龜說話，可以知道有哪些。", {"stat": "willow_talk", "min": 1}, "willow"],
		["但供品裡可能藏著邪惡的東西，滿三個就全部泡湯。見好就收。", {"stat": "escaped", "min": 1}, "escape"],
	],
	"rotten": [
		["放在地上的魚，過一陣子就會腐敗。", {"after": 7.0}, ""],
		["把腐魚獻祭，可能引來好漁場，也可能讓鬼發狂，或招來邪惡供品。", {"stat": "rotten_sacrifice", "min": 1}, "altar"],
		["賭完了。湊滿額度就走。", {"stat": "quota_met", "min": 1}, ""],
		["快去渡石！", {"stat": "escaped", "min": 1}, "escape"],
	],
}

## User request (the story's lessons): what the story teaches isn't there to use before its lesson -
## seen, not used. The level each is taught in: bait - catching critters, turning rocks (the bait
## tutorial); fight - the arrow and the flick in a fight (反甩, its 刺！; FishFight.prompts); mushroom -
## picking the glow mushrooms; oxy - picking 魚氧樹; frost - digging under a frost flower. Before
## its level, a level has it not; the free run (after the story's first map) has them all. news - trading the
## crow for the record it has (Raven; the 文物樹 before it); vine - cutting the 文物藤 off a stone with a blade (VineStone):
## none before 2-2, the first branch with records (Newspapers.in_branch). book - picking up a book by a house
## (BookFind; user request, 12/8 "5A": the books only in the human world): 7-1, the first with one (Books.WHERE).
## User request (12/10 - the design review's 1.4 C, "把 1-4 的三樣拆開"): 1-4 taught the small ghosts, the wolves and
## what more offerings bring all at once; the offerings went to 2-1 (only the ripples there before), with its evil
## offerings on, and 1-4 and 1-5 have none till then - 1-5's ★★★ (one more offered after the quota) now asks its
## own lesson's lures.
const LESSONS := {"bait": "1-2", "mushroom": "1-2", "fight": "1-3", "hunters": "1-4", "offerings": "2-1", "oxy": "1-5",
	"frost": "3-1", "news": "2-2", "vine": "2-2", "book": "7-1"}
## What Willow says of each, the first time it comes up in its lesson's level (aside()): a fight's
## first arrow; one of the things near enough (ASIDE_NEAR px) to see.
const ASIDES := {
	"fight": "魚猛衝時會出現箭頭：{swipe}，就能刺中牠，扣牠一大截體力！來不及也沒關係，先放手讓牠跑。",
	"mushroom": "樹下發藍光的是發光蘑菇，走過去{act}「採集」。撒在身上會發光一陣子，照亮身邊。",
	"oxy": "水邊冒著小氣泡的是魚氧樹，走過去{act}「採集」。塗在背包裡魚的鰓上，魚能活得久一點。",
	"frost": "冷凍花根部的土很冰。帶著鏟子{act}「挖掘」，用在背包裡的魚身上，能保鮮更久。",
	# (user request: wolves are many in places - say a blade keeps them off)
	"hunters": "狼靠太近就會盯上你，被撲倒時身上的魚會掉在地上。用強光照牠會嚇跑；營地商店的獵刀、開山刀拿在副手上，能擋開撲擊、揮刀把牠趕走。",
	# (user request: what the altar gives once the quota's met, and the evil in it, told)
	"offerings": "額度滿了！還能繼續獻祭：每多獻一些，供品池就多一份更好的魚骨，逃離時祭壇從裡面挑一塊給你。但供品裡可能藏著邪惡的東西，湊滿三個就全部泡湯，見好就收。",
	# (user request, 12/6: the 文物樹 and the 文物藤, the records in them read back at the camp - who wrote them
	# isn't said yet: the story names people only in chapter 7)
	# (user request, 12/9: the crow in place of the 文物樹 - what it takes, the user's terms)
	"news": "那隻烏鴉愛撿舊東西，身上帶著一份舊紀錄。走過去{act}「交換」：價值超過 10 的魚、完整的魚骨，或 500 金幣都行。帶回營地在剪報冊裡讀。",
	"vine": "那塊石頭被藤纏住了。副手拿著獵刀、手斧或開山刀，走過去{act}「劈開」，就看得到上面刻的字。",
	# (user request, 12/8 "5A": the books, chapter 7 on - the first chapter that names the people who lived here)
	"book": "牆邊那本是書，住在這裡的人留下的。走過去{act}「撿起」，帶回營地，放上書架。",
}
const ASIDE_GROUP := {"mushroom": "glow_mushrooms", "oxy": "oxy_tree", "frost": "frost_flowers", "hunters": "hunters",
	"news": "ravens", "vine": "vine_stones", "book": "book_finds"}
const ASIDE_NEAR := 150.0
## (a beast is spoken of from further off: seen coming)
const ASIDE_NEAR_BEAST := 320.0

## User request (free mode's nights, "you can dream them up"): a free run on a map made at random is
## now and then (FREE_EVENT_CHANCE) a night of its own, by weight - a storm of one everyday kind (most
## of what bites is it, now and then a golden one: FishData.storm_fish), 暗潮之夜 (the rare ones twice
## as likely: FishData.rare_mult), 巨物之夜 (everything bigger: FishData.size_mult). Said as the run
## starts and kept under the clock.
const FREE_EVENT_CHANCE := 0.3
## (off, no night of its own is rolled - the tests, whose runs are their own)
static var free_events := true
const FREE_EVENTS := {
	"storm": {"weight": 0.5, "say": "今晚是「%s」：到處都是%s，運氣好還會釣到金色的！"},
	"rare": {"weight": 0.25, "name": "暗潮之夜", "rare": 2.0, "say": "今晚暗潮湧動：稀有的魚上鉤的機會加倍！"},
	"big": {"weight": 0.25, "name": "巨物之夜", "size": 1.25, "say": "今晚水裡的魚都特別大！"},
}
## User request (12/6: "...石碑會被文物藤纏住，必須用刀具劈開才能看見石碑"): a run on a branch with records still to
## find in it has VINE_STONES stones under 文物藤 (if any of its carved ones, 石碑 and 泥板, are left), each holding
## one. User request (12/9, the crow in place of the 文物樹 - Raven): its paper ones (paper, papyrus, parchment,
## slips) are the crow's - on a night now and then, RAVEN_CHANCE by the branch's chapter (user's: "1~6低機率出現
## (約20%)、7~12(約30%)"), it's on the map with one of them, to trade for a fish worth more than RAVEN_FISH_MIN
## ("價值必須大於10"), a whole bone from the altar ("必須是完整的，不分大小") or RAVEN_GOLD gold ("500以上"). The core
## records are in neither: they're handed over when the run gets out (give_core_news).
const VINE_STONES := 1
const RAVEN_CHANCE := {"early": 0.2, "late": 0.3}
## (the chapters from which it's RAVEN_CHANCE.late)
const RAVEN_LATE_FROM := 7
const RAVEN_FISH_MIN := 10.0
const RAVEN_GOLD := 500
## (a test's own odds for the crow: >= 0 in place of RAVEN_CHANCE)
static var raven_odds := -1.0


## The branch whose records lie on this map: the level's, or a free run's branch ("" - a map made at random -
## none).
func news_branch() -> String:
	return level_id if is_level() else free_branch


## User request (12/8, "5A"): this run's book - its branch's next not yet found (Books.WHERE; one a night), none
## before its lesson (LESSONS "book") nor on a map made at random.
func book_for_run() -> String:
	var branch := news_branch()
	if branch == "" or not taught("book") or not Books.enabled:
		return ""
	for id in Books.in_branch(branch):
		if not Profile.book_found(str(id)):
			return str(id)
	return ""


## The crow's odds on a night on `branch` (a level's id), by its chapter (RAVEN_CHANCE).
func raven_chance(branch: String) -> float:
	if raven_odds >= 0.0:
		return raven_odds
	var ch := int(level(branch).get("chapter", 1)) if branch != "" else 1
	return float(RAVEN_CHANCE.late if ch >= RAVEN_LATE_FROM else RAVEN_CHANCE.early)


## This run's crow and 文物藤: {"raven": the record the crow has tonight ("" - no crow), "vines": [the record under
## each]} - none before their lessons (LESSONS "news", "vine"), nor on a map made at random, nor once the branch's
## papers are all found; picked with `dice` (their own: the game's dice left as they'd have been).
func relics_for_run(dice: RandomNumberGenerator = null) -> Dictionary:
	var out := {"raven": "", "vines": []}
	var branch := news_branch()
	if branch == "":
		return out
	if dice == null:
		dice = RandomNumberGenerator.new()
	var left: Array = (Newspapers.in_branch(branch).more as Array).filter(func(i): return not Profile.news_found(str(i)))
	for i in range(left.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var keep = left[i]
		left[i] = left[j]
		left[j] = keep
	var papers := left.filter(func(i): return not Newspapers.under_vines(str(i)))
	var carved := left.filter(func(i): return Newspapers.under_vines(str(i)))
	if taught("news") and not papers.is_empty() and dice.randf() < raven_chance(branch):
		out.raven = str(papers[0])
	if taught("vine"):
		for k in mini(VINE_STONES, carved.size()):
			out.vines.append(str(carved[k]))
	return out


## User request (12/6: "核心可以透過任務或是獻祭完成逃脫後給"): a run out by the stone - the offering made, the way home
## open - and Willow hands over the branch's core records not yet found (from 2-2, the lesson's level, on). Another
## way of handing one over (an errand's) can call Profile.find_news as this does.
func give_core_news() -> Array:
	var branch := news_branch()
	if branch == "" or not taught("news"):
		return []
	var given := []
	for id in Newspapers.in_branch(branch).core:
		if not Profile.news_found(str(id)):
			Profile.find_news(str(id))
			given.append(str(id))
	return given


## This free run's branch (a level's id; "" a map made at random) and its night (FREE_EVENTS: kind,
## name, what's said, the storm's fish; {} none).
var free_branch := ""
var free_event: Dictionary = {}

## The controls' words: [touchscreen, keyboard].
const CONTROLS := {
	"move": ["左搖桿", "WASD"],
	"cast": ["把右搖桿往要拋的方向拉，放開", "滑鼠指向水面，按住空白鍵、放開"],
	"far": ["右搖桿拉得越遠", "空白鍵按得越久"],
	"strike": ["點右搖桿", "按空白鍵"],
	"reel": ["按住右搖桿", "按住空白鍵"],
	"act": ["點旁邊的按鈕", "按 E"],
	"bright": ["長按畫面空白處再上下滑", "按 [ 或 ]"],
	"flash": ["按住燈的按鈕蓄力、放開", "按住 F 蓄力、放開"],
	"mode": ["點左上角的人物卡打開背包，在背包裡切換", "按 Tab"],
	"lure": ["點「誘惑」選魚，再按住往遠處拖、放開", "按 G 選魚，再按住 G、放開"],
	"swipe": ["往箭頭的方向甩一下右搖桿", "往箭頭的方向按方向鍵（WASD）"],
}

## What's being played: a level's id, or "" (the free run).
var level_id := ""
var rules: Dictionary = DEFAULT_RULES.duplicate(true)
var curses: Array = []
## This run's counts (see stat()).
var run: Dictionary = {}
## The last finished run's outcome, for the end screen (finish()).
var result: Dictionary = {}
var _main: Node = null
var _player: Player = null
var _first_cast_pending := false
var _species := {}
var _weather_plan: Array = []
var _brightness0 := -1.0
## Willow's words on lessons just come up (ASIDES) and the level's advice, in turn (CampaignHud shows
## each a while), and the lessons spoken of this run.
var aside_queue: Array = []
var _asides_said := {}
var _aside_poll := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.run_ended.connect(_on_run_ended)
	GameState.weather_changed.connect(_on_weather_changed)
	GameState.quota_updated.connect(func(_p, _t): _poll_quota())
	GameState.day_phase_changed.connect(func(phase):
		if phase == "ESCAPE":
			stat("quota_met")
			# (made in a storm - a blizzard on the snow: 3-4's ★★★)
			if GameState.weather == GameState.Weather.STORM:
				stat("quota_storm")
			# (the lesson's level: what more offerings bring, and the evil among them)
			aside("offerings"))


# ---------------------------------------------------------------- data

static func level(id: String) -> Dictionary:
	for l in LEVELS:
		if l.id == id:
			return l
	return {}


static func levels_of(chapter: int) -> Array:
	return LEVELS.filter(func(l): return l.chapter == chapter)


static func chapter(n: int) -> Dictionary:
	for c in CHAPTERS:
		if c.id == n:
			return c
	return {}


## The level after `id`, or {} after the last.
static func next_level(id: String) -> Dictionary:
	for i in LEVELS.size():
		if LEVELS[i].id == id and i + 1 < LEVELS.size():
			return LEVELS[i + 1]
	return {}


## A level's rules: the free run's with the level's changes.
static func rules_for(id: String) -> Dictionary:
	var r: Dictionary = DEFAULT_RULES.duplicate(true)
	var l := level(id)
	if not l.is_empty():
		r.merge(l.rules.duplicate(true), true)
	return r


## How dangerous a run under `r` is: a skull for each of the night, the
## floating ghosts, the big ghost, the water ghost, beasts, storms and
## evil offerings (0-5 shown).
static func danger(r: Dictionary) -> int:
	var n := 0
	if float(r.day) > 0.0:
		n += 1
	if int(r.ghosts) > 0:
		n += 1
	if r.big_ghost:
		n += 1
	if float(r.water_ghost) > 0.0:
		n += 1
	if r.hunters and (not r.beasts.is_empty() or true):
		n += 1
	var w = r.weather
	if (w is String and w in ["random", "stormy"]) or (w is Array and str(w).contains("STORM")):
		n += 1
	if r.evil:
		n += 1
	return mini(n, 5)


# ---------------------------------------------------------------- setting up a run

## Plays level `id` next.
func begin_level(id: String) -> void:
	level_id = id
	curses = []
	free_branch = ""
	_clear_event()
	rules = rules_for(id)
	# (no bait comes free with the bag any more: a level without its own count hands out a
	# full bait box, so the first rod of the tutorial can be cast)
	if int(rules.bait) < 0:
		rules.bait = 20
	FishData.branch_fish = rules.get("fish", []).duplicate()
	FishData.branch_epic = rules.get("fish_epic", []).duplicate()
	_apply_world()
	GameState.reset_run()


## Plays the free run next, with these curses (CURSES keys) - on a map of style `theme` made at random
## (now and then a night of its own: FREE_EVENTS), or (user request: the branches' own fish to be
## collected) in the story's branch `branch`: its map, its waters, its weather, its dangers and its own
## fish, but no stars, no lesson, nothing kept back.
func begin_free(chosen: Array = [], theme := "", branch := "") -> void:
	level_id = ""
	curses = chosen.duplicate()
	rules = DEFAULT_RULES.duplicate(true)
	rules.theme = theme
	FishData.branch_fish = []
	FishData.branch_epic = []
	_clear_event()
	free_branch = branch if not level(branch).is_empty() else ""
	if free_branch != "":
		var own := rules_for(free_branch)
		for k in own:
			if not k in ["tutorial", "hide", "safe", "gift", "bait"]:
				rules[k] = own[k]
		FishData.branch_fish = own.get("fish", []).duplicate()
		FishData.branch_epic = own.get("fish_epic", []).duplicate()
	elif free_events and randf() < FREE_EVENT_CHANCE:
		_roll_event(theme)
	for c in curses:
		match c:
			"fog":
				rules.weather = [["FOG", 1.0e9]]
			"early":
				rules.big_wake = 0
			"dry":
				rules.fuel = FuelStation.BASE_TOTAL_FUEL * 0.5
				rules.drain = 1.6
			"rush":
				rules.day = float(rules.day) * 0.6
			"greed":
				rules.quota = float(rules.quota) * 1.5
			"horde":
				rules.ghosts = int(rules.ghosts) + 2
				rules.meddle = int(rules.meddle) + 2
	_apply_world()
	GameState.reset_run()


## Back to the plain free run's rules (the camp, the tests).
func clear() -> void:
	level_id = ""
	curses = []
	free_branch = ""
	_clear_event()
	FishData.branch_fish = []
	FishData.branch_epic = []
	rules = DEFAULT_RULES.duplicate(true)
	_apply_world()


func is_level() -> bool:
	return level_id != ""


## A night of its own for this free run (FREE_EVENTS), by weight; a storm's kind from the map's
## everyday fish.
func _roll_event(theme: String) -> void:
	var total := 0.0
	for k in FREE_EVENTS:
		total += float(FREE_EVENTS[k].weight)
	var roll := randf() * total
	var kind := "storm"
	for k in FREE_EVENTS:
		roll -= float(FREE_EVENTS[k].weight)
		if roll <= 0.0:
			kind = k
			break
	set_event(kind, theme)


## Sets this run's night to `kind` (FREE_EVENTS) on a map of style `theme`; `fish` the storm's kind
## (else one picked from the map's everyday fish).
func set_event(kind: String, theme: String, fish := "") -> void:
	_clear_event()
	var e: Dictionary = FREE_EVENTS.get(kind, {})
	if e.is_empty():
		return
	free_event = {"kind": kind}
	match kind:
		"storm":
			var waters := FishData.waters_for_theme(theme if theme != "" else MapGenerator.THEME)
			var pool: Array = FishData.SEA_COMMON if waters == "sea" else FishData.COMMON_FRESH + FishData.STYLE_FISH.get(waters, FishData.STYLE_FISH.forest)[0]
			if fish == "":
				fish = str(pool.pick_random())
			var fish_name: String = FishData.FISH[fish].name
			FishData.storm_fish = fish
			free_event["fish"] = fish
			free_event["name"] = "%s風暴" % fish_name
			free_event["say"] = str(e.say) % [free_event.name, fish_name]
		_:
			free_event["name"] = e.name
			free_event["say"] = e.say
			FishData.rare_mult = float(e.get("rare", 1.0))
			FishData.size_mult = float(e.get("size", 1.0))


func _clear_event() -> void:
	free_event = {}
	FishData.storm_fish = ""
	FishData.rare_mult = 1.0
	FishData.size_mult = 1.0


## Has the story taught `lesson` (LESSONS) by now: in a level, at its level or after; the free run, yes.
func taught(lesson: String) -> bool:
	var at := str(LESSONS.get(lesson, ""))
	if at == "" or not is_level():
		return true
	return level_index(level_id) >= level_index(at)


## The story's branches on maps of style `theme` ("" the lakeside forest's): its levels, in order.
func branches_of(theme: String) -> Array:
	var t := theme if theme != "" else MapGenerator.THEME
	return LEVELS.filter(func(l): return str(l.rules.get("theme", "")) == t)


## A level's place in the story (LEVELS), -1 if it's none.
func level_index(id: String) -> int:
	for i in LEVELS.size():
		if LEVELS[i].id == id:
			return i
	return -1


## The lesson `lesson` has come up: in the level that teaches it, the first time, Willow says what it
## is (ASIDES - with the tutorial's lines off, nothing).
func aside(lesson: String) -> void:
	if not is_level() or str(LESSONS.get(lesson, "")) != level_id or _asides_said.has(lesson) or not ASIDES.has(lesson):
		return
	_asides_said[lesson] = true
	if Profile.settings.get("hints", true):
		aside_queue.append(str(ASIDES[lesson]))


## User request (the first levels' screen): a level shows only the parts of the HUD it has taught so
## far - rules.hide names the ones still to come: "lure" (the 誘惑 button), "quick" (the quick
## slots), "energy" (the light's box), "lamp" (the light's button), "bait" (the bait on the line).
## A free run hides none.
func hud_hidden(what: String) -> bool:
	return is_level() and what in rules.get("hide", [])


func _apply_world() -> void:
	# (the design review's 1.2: the share of the bites that are the style's rarest, the wall - FishData.pool_for)
	FishData.wall_share = float(rules.get("wall", 0.0))
	# (the design review's 1.3 B: a level's night of its own, as the free run's - one kind everywhere, storm_fish;
	# the rare ones the likelier, rare_mult)
	if str(rules.get("storm_fish", "")) != "":
		FishData.storm_fish = str(rules.storm_fish)
	if float(rules.get("rare_mult", 1.0)) != 1.0:
		FishData.rare_mult = float(rules.rare_mult)
	var size: Vector2 = MAP_SIZES.get(rules.map, MAP_SIZES.L)
	# User request: the 3D run's map (and its ponds) bigger - the 2D one's
	# was made for a closer camera.
	size = (size * RunView3D.MAP_SCALE).round()
	Player.WORLD_WIDTH = size.x
	Player.WORLD_HEIGHT = size.y
	MapGenerator.SPAWN_POS = Vector2(roundf(size.x * 0.5), roundf(size.y * 0.5185))


## The share of the full map's area this run's map has (props and animals
## are scattered to match).
static func area_share() -> float:
	return Player.WORLD_WIDTH * Player.WORLD_HEIGHT / (2400.0 * 1350.0)


## The weather for the run's start, and what comes after (GameState).
func weather_plan() -> Array:
	var w = rules.weather
	if w is Array:
		return w.duplicate(true)
	return [w]


## Main is up: set the threats as the rules say, listen in, put up the
## objectives and the tutorial.
func attach(main: Node) -> void:
	_main = main
	_player = main.get_node("Player")
	run = {}
	result = {}
	_species = {}
	_first_cast_pending = true
	_brightness0 = -1.0
	aside_queue = []
	_asides_said = {}
	if not free_event.is_empty():
		GameState.push_message(str(free_event.say))
		GameState.report(str(free_event.name), "good")
	# (user request: a level's word of advice - the wolves many, a blade to keep them off - on its card
	# and from Willow as it starts)
	if is_level() and str(level(level_id).get("tip", "")) != "" and Profile.settings.get("hints", true):
		aside_queue.append(str(level(level_id).tip))
	if rules.map in ["L", "XL"]:
		run["big_map"] = 1.0
	if float(rules.day) > 0.0:
		run["timed"] = 1.0
	_player.cast_started.connect(_on_cast)
	_player.bite_started.connect(func(): stat("bite"))
	_player.hook_success.connect(func(): stat("hook"))
	_player.catch_success.connect(_on_catch)
	_player.catch_failed.connect(_on_failed)
	_player.fight_event.connect(_on_fight_event)
	_set_threats()
	_give_gifts()
	if rules.bait >= 0:
		_player.bait_count = int(rules.bait)
	if is_level():
		main.add_child(CampaignHud.new())


func _set_threats() -> void:
	var ghost: Node = _main.get_node_or_null("Ghost")
	if int(rules.ghosts) <= 0:
		_retire(ghost)
	else:
		for i in int(rules.ghosts) - 1:
			GameState._spawn_extra_ghost()
	if not rules.big_ghost:
		_retire(_main.get_node_or_null("BigGhost"))
	if not rules.hotspot:
		var hotspot: Node = _main.get_node_or_null("Hotspot")
		if hotspot != null:
			hotspot.active = false
			_retire(hotspot)
	if float(rules.fuel) >= 0.0:
		var station: FuelStation = _main.get_node_or_null("FuelStation")
		if station != null:
			station.max_total_fuel = float(rules.fuel)
			station.total_fuel = float(rules.fuel)


## Out of the run: off the map, unseen, still (other scripts may still hold
## it, so it stays in the tree).
func _retire(node: Node) -> void:
	if node == null:
		return
	for g in node.get_groups():
		if not str(g).begins_with("_"):
			node.remove_from_group(g)
	node.process_mode = Node.PROCESS_MODE_DISABLED
	if node is CanvasItem:
		node.visible = false
	if node is Node2D:
		node.global_position = Vector2(-5000, -5000)


## The level's lesson's tools: the bag topped up to the gift's counts.
func _give_gifts() -> void:
	var gift: Dictionary = rules.gift
	for id in gift:
		var need := int(gift[id]) - Profile.bag_count(id)
		if need > 0:
			Profile._store(id, need)
			Profile.to_bag(id, need)
	if not gift.is_empty():
		_player.reset_gear()


# ---------------------------------------------------------------- counting

## Adds `amount` to this run's count `key` (no-op with no run on).
func stat(key: String, amount := 1.0) -> void:
	if _main == null:
		return
	run[key] = float(run.get(key, 0.0)) + amount
	stat_changed.emit(key, run[key])


## Sets a count outright (for the states polled each frame).
func set_stat(key: String, value: float) -> void:
	if _main == null or float(run.get(key, -1.0)) == value:
		return
	run[key] = value
	stat_changed.emit(key, value)


func value(key: String) -> float:
	match key:
		"elapsed":
			return float(run.get("elapsed", 0.0))
		"time_left":
			return GameState.time_remaining if float(rules.day) > 0.0 else 9999.0
		"evil":
			return float(GameState.evil_count)
		"species":
			return float(_species.size())
		"oil_left":
			# (the lamp's oil left, of a full one)
			var lamp: Lantern = _player.get_node_or_null("Lantern") as Lantern if _player != null else null
			return lamp.fuel / Lantern.MAX_FUEL if lamp != null else 1.0
		"fire_left":
			# (the camp fire's oil left, of what it had at the start - user request: no oil drums to
			# fill it on the map, 3-1's star asks it be kept)
			var station: FuelStation = _main.get_node_or_null("FuelStation") as FuelStation if _main != null else null
			return station.total_fuel / maxf(station.max_total_fuel, 1.0) if station != null else 1.0
	return float(run.get(key, 0.0))


func _process(delta: float) -> void:
	if _main == null:
		return
	if not is_instance_valid(_main) or not _main.is_inside_tree():
		_main = null
		_player = null
		return
	if GameState.run_started and not GameState.run_over:
		run["elapsed"] = float(run.get("elapsed", 0.0)) + delta
	if _player == null:
		return
	set_stat("near_water", 1.0 if _player._nearest_water_edge_distance() <= Player.CAST_SHORE_RANGE else float(run.get("near_water", 0.0)))
	var altar: Node2D = _main.get_node_or_null("Altar")
	if altar != null and _player.global_position.distance_to(altar.global_position) < 90.0:
		set_stat("near_altar", 1.0)
	# (this level's lessons of things on the map: one near enough to see, Willow speaks of it)
	_aside_poll -= delta
	if _aside_poll <= 0.0 and is_level():
		_aside_poll = 0.4
		for lesson in ASIDE_GROUP:
			if str(LESSONS[lesson]) != level_id or _asides_said.has(lesson):
				continue
			var near := ASIDE_NEAR_BEAST if lesson == "hunters" else ASIDE_NEAR
			for n in _main.get_tree().get_nodes_in_group(ASIDE_GROUP[lesson]):
				if (n as Node2D).global_position.distance_to(_player.global_position) < near:
					aside(lesson)
					break
	set_stat("light_stage", float(GameState.light_stage()))
	if GameState.is_night:
		set_stat("night", 1.0)
	if _player.fishing_mode == Player.FishingMode.LURE:
		set_stat("mode_lure", 1.0)
	var big: Node = _main.get_node_or_null("BigGhost")
	if big != null and big.process_mode != Node.PROCESS_MODE_DISABLED and big.mode != BigGhost.Mode.ASLEEP:
		set_stat("big_awake", 1.0)
	var lantern: Lantern = _player.get_node_or_null("Lantern")
	if lantern != null:
		if _brightness0 < 0.0:
			_brightness0 = lantern.brightness
		elif absf(lantern.brightness - _brightness0) > 0.05:
			set_stat("brightness_changed", 1.0)


func _poll_quota() -> void:
	if GameState.day_phase == GameState.DayPhase.ESCAPE:
		set_stat("quota_met", 1.0)


func _on_cast(_target: Vector2, tier: String) -> void:
	stat("casts")
	if tier == "far":
		stat("cast_far")


func _on_catch(fish: Dictionary) -> void:
	if fish.get("name", "") == "心臟":
		stat("heart_got")
		_first_cast_pending = false
		return
	stat("catch")
	stat("streak")
	set_stat("streak_best", maxf(value("streak_best"), value("streak")))
	var tier := str(fish.get("tier", ""))
	if tier == "far":
		stat("catch_far")
		if _first_cast_pending:
			stat("first_cast_far")
	_first_cast_pending = false
	var rarity := UiKit.fish_rarity(fish)
	if rarity in ["rare", "epic", "legend"] or str(fish.get("rarity", "")) in ["rare", "epic"]:
		stat("catch_rare")
	if rarity == "legend":
		stat("catch_legend")
	if _player.fishing_mode == Player.FishingMode.LURE:
		stat("catch_lure")
	if _player.caught_in_hotspot:
		stat("catch_hotspot")
	if GameState.weather == GameState.Weather.FISH_RUN:
		stat("catch_fishrun")
	if Dock.on_walkway(_player.get_tree(), _player.global_position + Player.FEET):
		stat("catch_dock")
	var id := str(fish.get("id", ""))
	if id != "":
		_species[id] = true
		# (the branch's own fish, each counted - the ★★; and how many of them caught at all)
		stat("caught_" + id)
		var own: Array = rules.get("fish", []) + rules.get("fish_epic", [])
		if id in own:
			stat("branch_fish")
			var kinds := 0
			for f in own:
				if value("caught_" + str(f)) > 0.0:
					kinds += 1
			set_stat("species_both", float(kinds))
		if FishData.habit_for(str(fish.get("name", ""))) == "jumper":
			stat("catch_jumper")


const LOSSES := ["line_break", "shook_off", "cover", "missed_bite", "bad_strike", "spooked", "walked_off", "line_cut", "lure_knocked"]


func _on_failed(reason: String) -> void:
	if reason in ["no_bite", "bait_nibbled", "bait_stolen"] or not reason in LOSSES:
		_first_cast_pending = false
		return
	_first_cast_pending = false
	stat("lost_fish")
	set_stat("streak", 0.0)
	if reason == "line_break":
		stat("line_break")


func _on_fight_event(kind: String) -> void:
	match kind:
		"swipe_hit":
			stat("swipe_hit")
		"run", "side_run":
			stat("fight_run")
		"jump":
			stat("fish_jump")


func _on_weather_changed(kind: String) -> void:
	match kind:
		"FISH_RUN":
			stat("fish_run")
		"STORM":
			stat("storm")
		"FOG", "DENSE_FOG", "SEA_FOG":
			stat("fog")
		"SANDSTORM":
			stat("sandstorm")
		"DRIZZLE":
			stat("drizzle")


# ---------------------------------------------------------------- guiding

## Where the tutorial's arrow points for `what` (Vector2.INF: nowhere).
func target(what: String) -> Vector2:
	if _main == null or _player == null:
		return Vector2.INF
	var me := _player.global_position
	match what:
		"water", "rare":
			var group := "water_zones_rare" if what == "rare" else "water_zones_common"
			var best := Vector2.INF
			for zone in _player.get_tree().get_nodes_in_group(group):
				var p: Vector2 = zone.shore_point((me - zone.global_position).normalized())
				if what == "rare":
					p = zone.global_position
				if p.distance_to(me) < best.distance_to(me):
					best = p
			return best
		"altar":
			return _node_at("Altar")
		"escape":
			return _node_at("EscapePoint")
		"camp":
			return _node_at("FuelStation")
		"willow":
			return _node_at("Willow")
		"hotspot":
			var spot: Node2D = _main.get_node_or_null("Hotspot")
			if spot == null or not spot.active or not spot.visible:
				return Vector2.INF
			return spot.global_position
		"rock", "critter", "dock":
			var best := Vector2.INF
			for c in _main.get_children():
				var ok := false
				if what == "rock":
					ok = c is FlipRock and c.active
				elif what == "critter":
					ok = c is Critter and not c.ambient and c.active and c.visible
				else:
					ok = c is Dock
				if ok and c.global_position.distance_to(me) < best.distance_to(me):
					best = c.global_position
			return best
	return Vector2.INF


func _node_at(node_name: String) -> Vector2:
	var n: Node2D = _main.get_node_or_null(node_name)
	return n.global_position if n != null else Vector2.INF


func tutorial_steps() -> Array:
	if not Profile.settings.get("hints", true):
		return []
	return TUTORIALS.get(str(rules.tutorial), [])


# ---------------------------------------------------------------- the end

## The stars a finished run earns: [out, ★★, ★★★].
func stars_earned(success: bool) -> Array:
	var out := [success, false, false]
	if not success or not is_level():
		return out
	var conds: Array = level(level_id).stars
	for i in conds.size():
		out[i + 1] = condition_met(conds[i])
	return out


## Whether a star's condition holds now.
func condition_met(c: Dictionary) -> bool:
	if c.has("any"):
		# (one of several: the branch's own fish - any of them caught)
		for k in c.any:
			if value(str(k)) >= float(c.get("min", 1)):
				return true
		return false
	var v := value(str(c.stat))
	if c.has("min") and v < float(c.min):
		return false
	if c.has("max") and v > float(c.max):
		return false
	return true


func _on_run_ended(success: bool, _message: String) -> void:
	if _main == null:
		return
	finish(success)


## Scores the run: its stars and rewards (a level), the lifetime records,
## the achievements. The end screen reads `result`.
func finish(success: bool) -> Dictionary:
	if success:
		run["won"] = 1.0
		if GameState.is_night:
			stat("escaped_night")
		if GameState.dark_fell:
			stat("escaped_doused")
		if GameState.evil_count == 0:
			stat("pure_escape")
		stat("escaped")
	var stars := stars_earned(success)
	result = {"success": success, "level": level_id, "stars": stars, "new_stars": [], "gold": 0,
		"items": {}, "achievements": [], "characters": [], "first_clear": false, "chapter_done": false, "curse_gold": 0}
	# (out by the stone: the branch's core records handed over - before the chapter's are counted)
	result.news_given = give_core_news() if success else []
	if is_level() and success:
		_score_level(stars)
	elif success and not curses.is_empty():
		var bonus := 0.0
		for c in curses:
			bonus += float(CURSES[c].bonus)
		var gold := int(roundf(GameState.quota_progress * bonus))
		if gold > 0:
			Profile.add_gold(gold)
			result.curse_gold = gold
		if level_done(LEVELS.back().id):
			Profile.record_curse_clear(curses)
	elif is_level():
		Profile.record_level_try(level_id)
	_record_life()
	result.achievements = check_achievements()
	result.characters = check_characters()
	return result


func _score_level(stars: Array) -> void:
	var before: Array = Profile.level_stars(level_id)
	var first := not bool(before[0])
	var merged := []
	var new_stars := []
	for i in 3:
		var got: bool = bool(before[i]) or bool(stars[i])
		merged.append(got)
		if got and not bool(before[i]):
			new_stars.append(i)
	Profile.record_level(level_id, merged, value("elapsed"))
	var gold := STAR_GOLD * new_stars.size()
	var items := {}
	if first:
		var reward: Dictionary = level(level_id).reward
		gold += int(reward.get("gold", 0))
		items = reward.get("items", {}).duplicate()
		for id in items:
			Profile._store(id, int(items[id]))
	var ch: int = level(level_id).chapter
	var chapter_full := true
	for l in levels_of(ch):
		var s: Array = Profile.level_stars(l.id)
		if not (bool(s[0]) and bool(s[1]) and bool(s[2])):
			chapter_full = false
	if chapter_full and not Profile.chapter_bonus_paid(ch):
		gold += CHAPTER_GOLD
		Profile.pay_chapter_bonus(ch)
		result.chapter_full = true
	if gold > 0:
		Profile.add_gold(gold)
	result.first_clear = first
	result.new_stars = new_stars
	result.gold = gold
	result.items = items
	var last: Dictionary = levels_of(ch).back()
	result.chapter_done = first and last.id == level_id
	# User request (12/6): a chapter through for the first time, the camp points to the records its story is
	# understood by - how many found of them; none's withheld for it, nothing's handed over.
	# User request (12/8, "7A"): and Willow has the chapter's last word to say, back at the camp (StoryLines).
	if result.chapter_done:
		Profile.queue_chapter_words(ch)
	var core := Newspapers.core_of_chapter(ch)
	if result.chapter_done and not core.is_empty():
		Profile.remind_news(ch)
		result.news_core = [core.filter(func(i): return Profile.news_found(str(i))).size(), core.size()]


## The run's counts added into the lifetime records.
func _record_life() -> void:
	var add := {}
	for key in run:
		if not key in RUN_ONLY:
			add[key] = run[key]
	Profile.add_records(add)


# ---------------------------------------------------------------- progress

func level_done(id: String) -> bool:
	return bool(Profile.level_stars(id)[0])


func stars_total() -> int:
	var n := 0
	for l in LEVELS:
		for s in Profile.level_stars(l.id):
			if s:
				n += 1
	return n


func chapter_stars(ch: int) -> int:
	var n := 0
	for l in levels_of(ch):
		for s in Profile.level_stars(l.id):
			if s:
				n += 1
	return n


## A chapter opens once the one before is through and enough stars are in.
## User request (the developer testing every map): every chapter and level open. Set false for the
## players' release - then a map's branches open one after another, the next map once the whole of
## this one's done.
static var dev_all_open := true


func chapter_open(ch: int) -> bool:
	if ch <= 1 or dev_all_open:
		return true
	var before := levels_of(ch - 1)
	return level_done(before.back().id) and stars_total() >= int(chapter(ch).stars)


func chapter_done(ch: int) -> bool:
	return level_done(levels_of(ch).back().id)


func level_open(id: String) -> bool:
	var l := level(id)
	if l.is_empty() or not chapter_open(l.chapter):
		return false
	if dev_all_open:
		return true
	var mine := levels_of(l.chapter)
	var i := mine.find(l)
	return i <= 0 or level_done(mine[i - 1].id)


## The free run: after chapter 1, or straight away on a save that's
## already been out (from before the campaign).
func free_open() -> bool:
	return chapter_done(1) or int(Profile.stats.get("escapes", 0)) > 0


func curses_open() -> bool:
	return chapter_done(NATURE_LAST)


## The journey across the lake ends with this chapter (海崖) - the curses open after it, as always;
## the ruined human world's chapters come after (user request).
const NATURE_LAST := 6


## The level to suggest: the first not yet cleared that's open.
func next_to_play() -> String:
	for l in LEVELS:
		if level_open(l.id) and not level_done(l.id):
			return l.id
	return LEVELS.back().id


# ---------------------------------------------------------------- achievements

func achievement_done(a: Array) -> bool:
	return _check(a[5])


func _check(c: Dictionary) -> bool:
	if c.has("all"):
		for part in c.all:
			if not _check(part):
				return false
		return true
	if c.has("level"):
		return level_done(c.level)
	if c.has("chapter"):
		return chapter_done(int(c.chapter))
	if c.has("stars"):
		return stars_total() >= int(c.stars)
	if c.has("log"):
		return Profile.log_percent() >= float(c.log)
	if c.has("life"):
		return Profile.record(str(c.life)) >= float(c.min)
	if c.has("run"):
		if c.get("won", false) and not run.has("won"):
			return false
		if _main == null and run.is_empty():
			return false
		var v := value(str(c.run))
		if c.has("min") and v < float(c.min):
			return false
		if c.has("max") and v > float(c.max):
			return false
		return true
	return false


# ---------------------------------------------------------------- characters

## User request (characters): at first only the black cat travels; the others join as the game
## goes - four through the story (the shepherd dog, the red deer - the user's 棕鹿 - the brown bear
## and the sheep: a map cleared each), the rest by other means - {id: [how it's told on its locked
## card, the check (an achievement's: _check)]}. The crocodile isn't among them: it's the camp's
## Mr. Croc, and joins only through his own errand (CrocQuests) - not shown at all till then, so
## no one knows it might. (Which character joins how, and the numbers: mine for now - the user's
## to change. Later, user request: a character met in a map, getting out together, joining that
## way in a game with others.)
const CHARACTER_JOIN := {
	"dog3": ["通過第一章「湖畔森林」", {"chapter": 1}],
	"deer": ["通過第二章「秋林」", {"chapter": 2}],
	"bear": ["通過第三章「雪地森林」", {"chapter": 3}],
	"sheep": ["通過第四章「沙漠綠洲」", {"chapter": 4}],
	"dog": ["成功逃離 30 次", {"life": "escaped", "min": 30}],
	"sheep2": ["圖鑑收集 30%", {"log": 30}],
	"deer2": ["收集 45 顆星", {"stars": 45}],
	"bear2": ["釣到 3 條傳說魚", {"life": "catch_legend", "min": 3}],
	"owl": ["入夜後成功離開 10 次", {"life": "escaped_night", "min": 10}],
	"owl2": ["用強光定住龍 20 次", {"life": "big_ghost_stun", "min": 20}],
}
## (the one there from the start; the one only Mr. Croc's errand brings)
const FIRST_CHARACTER := "cat"
const HIDDEN_CHARACTER := "croc"


## Whether `id` can travel: the black cat always; the others once joined (the developer's all-open:
## everyone).
func character_open(id: String) -> bool:
	return id == FIRST_CHARACTER or dev_all_open or Profile.characters_joined.has(id)


## Whether `id` is shown in the character list at all - the crocodile only once it's joined.
func character_shown(id: String) -> bool:
	return id != HIDDEN_CHARACTER or character_open(id)


## How `id` joins, for its locked card ("" - none told).
static func character_join_text(id: String) -> String:
	return str(CHARACTER_JOIN[id][0]) if CHARACTER_JOIN.has(id) else ""


## Whoever's newly earned their place joins; returns their ids.
func check_characters() -> Array:
	var got := []
	for id in CHARACTER_JOIN:
		if Profile.characters_joined.has(id):
			continue
		if _check(CHARACTER_JOIN[id][1]):
			Profile.join_character(id)
			got.append(id)
			character_joined.emit(id)
	return got


## Unlocks what's newly done and pays for it; returns their ids.
func check_achievements() -> Array:
	var got := []
	for a in ACHIEVEMENTS:
		if Profile.has_achievement(a[0]):
			continue
		if achievement_done(a):
			Profile.grant_achievement(a[0], int(a[4]))
			got.append(a[0])
			achievement_unlocked.emit(a[0])
	return got


static func achievement(id: String) -> Array:
	for a in ACHIEVEMENTS:
		if a[0] == id:
			return a
	return []


## How far along an achievement is, [now, needed] (needed 0: yes/no).
func achievement_progress(a: Array) -> Array:
	var c: Dictionary = a[5]
	if c.has("life"):
		return [Profile.record(str(c.life)), float(c.min)]
	if c.has("stars"):
		return [float(stars_total()), float(c.stars)]
	if c.has("log"):
		return [Profile.log_percent(), float(c.log)]
	return [1.0 if Profile.has_achievement(a[0]) else 0.0, 0.0]


# ---------------------------------------------------------------- words

## Willow's words with the controls put in for this device.
static func say(text: String) -> String:
	var touch := DisplayServer.is_touchscreen_available()
	for key in CONTROLS:
		text = text.replace("{%s}" % key, CONTROLS[key][0 if touch else 1])
	return text


static func star_text(cond: Dictionary) -> String:
	return str(cond.text)
