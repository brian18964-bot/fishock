class_name StoryLines
extends RefCounted

## User request (12/8, "7A": the opening's and the chapters' last words put in as the outline has them,
## and shown to the user after - docs/MAIN_STORY_OUTLINE.md §3, §4, §9): what Willow says at the camp,
## once each. (The outline's speaker is the old turtle; Willow says it until the turtle's model is made.)
## The opening's other two lines - on reaching 1-1 and with the first offering made - are her words in
## 1-1's lesson (Campaign.TUTORIALS "first_cast").
##   the first morning   before the first night out, WAKE
##   the first return    back from any night, won or lost, HOME (the ending's own fire answers it)
##   a chapter through   the first time, back at the camp - CHAPTER_END; chapter 12's leads into the
##                       ending (the account by the fire, ENDING_FIRE, then ENDING), and Mr. Croc, still by the
##                       water, has his word (CROC_ENDING)
## Nothing waits on them and no fight, chase or countdown is broken into: they're said at the camp.

## (user request, 12/9 "老龜取代柳": the elder is the old turtle now - its name as it speaks)
const WILLOW := "老龜"
const CROC := "鱷魚先生"
const WAKE := "醒了？今天也去釣些魚吧。"
const HOME := "回來就好。火還在呢。"
const CHAPTER_END := {
	1: "魚釣得多，不如平安回來。",
	2: "別把一整趟的收穫賠進去。",
	3: "外頭再冷，回來還是有火。",
	4: "有些水，比我們的故事還老。",
	5: "這些字，寫它的人早已不在。",
	6: "再往前，便有他們住過的地方。",
	7: "他們叫人類。這些屋子曾是家。",
	8: "他們也等雨停，也盼家人回來。",
	9: "牠追的是你，還是你帶走的東西？",
	10: "異樣先來，龍才來。再想想吧。",
	11: "他們想多留住一些人，卻借了太多明天。",
	12: "他們留下了過去。明天，要由我們自己走。",
}
const LAST_CHAPTER := 12
## User request (12/8: the ending's fire-side explanation written by GPT from our brief, docs/ENDING_PROMPT.md - the
## user chose its version B, "現在就用 B"): the old one's account by the fire, between chapter 12's word and ENDING -
## pieced together from the records brought back, not seen (the outline's §9.5). Its first and eighth lines are the old
## turtle's own (the willow by the south bank's altar, an ordinary animal then); Willow says them till the turtle comes.
const ENDING_FIRE := [
	"從前，南岸那棵柳樹下，總有人來打水。",
	"林家的孩子長大了，又牽著自己的孩子來。",
	"後來，他們學會了向明天借時間。",
	"誰不想讓自己在乎的人，再多陪自己一些日子呢？",
	"可他們借的，早已不只是自己的明天。",
	"所有人的時間，都被算進了同一本帳。",
	"就連從沒用過渡石的人，也沒有例外。",
	"那時候，我還只是一隻不識字的普通動物。",
	"直到讀了你帶回的紀錄，我才慢慢想明白。",
	"全網再次啟動時，帳上的時間大概都被捲走了。",
	"我們和龍不在那本帳上，所以留了下來。",
	"林家那天還備好了米，等著隔天早上一起吃飯。",
]
const ENDING := ["我不知道他們去了哪裡。", "但我們還能記得他們。", "別把還沒到來的日子，先用完了。", "明天，還要回家。"]
## (outline §7: said by the water only while he hasn't joined - once he has, he's at the fire, not there)
const CROC_ENDING := "坐吧，火旁邊暖和。"

## User request (12/9, "AC合併 也把放魚加進去"): the old turtle there at the camp for the opening and the ending, and
## staying on by the fire after it (CampTurtle). Each [speaker, line] may carry a cue - [speaker, line, cue] - for what
## the turtle does as it's said; [speaker, line, cue, true] waits ("……" in the box) till it's done it (WillowSay):
##   the opening   sat across the fire ("opening"); with OPENING_GO it gets up and goes off to the 渡石, raises its
##                 crook to it and is gone in its light ("to_stone": it's at the altar before you)
##   the ending    sat across the fire through the account ("ending"); then down to the water to let a fish go -
##                 the south bank's old way of seeing someone off (the records: 2069, the year no one died, the rite
##                 went undone) - RELEASE said there ("release"); back to the fire ("back") for the ending's lines;
##                 the invitation to sit (Mr. Croc's by the water, or the turtle's own once he's joined - INVITE),
##                 and the traveller comes and sits by it ("join"); the last word last
##   after it      it stays, sat by the fire; tapped, a word (AFTER) and the chapters' words to read again
## These new lines are the user's GPT batch (12/9, from our brief docs/TURTLE_CAMP_PROMPT.md - its two other takes on
## OPENING_GO kept there).
const OPENING_GO := "我先過去，在祭壇旁等你。"
const RELEASE := [
	"從前南岸有人過世，就把他用過的水倒回河裡，再放一條魚。",
	"今晚放這條魚，是想替那些沒被送別的人送行。",
]
const INVITE := "來，陪我坐一會兒吧。"
const AFTER := [
	"湖面這麼靜，坐著聽水聲也挺好的。",
	"林家的相簿裡，那棵柳總是在老地方。",
	"火還暖著，不急著出發。",
	"有些舊字我也認不得，改天再一起看看吧。",
	"魚在水裡游，我看上一整晚也不嫌膩。",
	"夜裡的龍還在，回程時多留點心。",
	"以前一到秋天，我就愛看柳葉順著水漂走。",
	"你若又找到什麼舊紀錄，帶來一起讀吧。",
]


## What's to be said at the camp now, as [speaker, line]s - each marked said (Profile.story) as it's
## taken. `returned`: just back from a night.
static func camp_words(returned: bool) -> Array:
	var out := []
	if not returned and (Profile.campaign.get("levels", {}) as Dictionary).is_empty() and not Profile.story_seen("wake"):
		out.append([WILLOW, WAKE, "opening"])
		out.append([WILLOW, OPENING_GO, "to_stone"])
		Profile.see_story("wake")
	if returned and not Profile.story_seen("home"):
		out.append([WILLOW, HOME])
		Profile.see_story("home")
	for ch in Profile.take_chapter_words():
		if not CHAPTER_END.has(int(ch)):
			continue
		out.append([WILLOW, str(CHAPTER_END[int(ch)])])
		if int(ch) == LAST_CHAPTER and not Profile.story_seen("ending"):
			out += ending_words()
			Profile.see_story("ending")
	return out


## The ending after chapter 12's word, cued for the turtle (above): the account by the fire, the fish let go, the
## ending's lines, the invitation (Mr. Croc's while he's by the water), the last word.
static func ending_words() -> Array:
	var out := []
	for i in ENDING_FIRE.size():
		out.append([WILLOW, ENDING_FIRE[i], "ending"] if i == 0 else [WILLOW, ENDING_FIRE[i]])
	out.append([WILLOW, RELEASE[0], "release", true])
	for i in range(1, RELEASE.size()):
		out.append([WILLOW, RELEASE[i]])
	out.append([WILLOW, ENDING[0], "back", true])
	for i in range(1, ENDING.size() - 1):
		out.append([WILLOW, ENDING[i]])
	if Profile.characters_joined.has(Campaign.HIDDEN_CHARACTER):
		out.append([WILLOW, INVITE, "join"])
	else:
		out.append([CROC, CROC_ENDING, "join"])
	out.append([WILLOW, ENDING.back()])
	return out


## Whether the turtle's at the camp for `words` (camp_words): "opening", "ending", "after" (the story's over: it
## stays), or "" (it's at the altars).
static func turtle_at_camp(words: Array) -> String:
	for w in words:
		var cue := str(w[2]) if (w as Array).size() > 2 else ""
		if cue == "opening":
			return "opening"
		if cue == "ending":
			return "ending"
	return "after" if Profile.story_seen("ending") else ""
