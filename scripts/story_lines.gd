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
##                       ending (ENDING), and Mr. Croc, still by the water, has his word (CROC_ENDING)
## Nothing waits on them and no fight, chase or countdown is broken into: they're said at the camp.

const WILLOW := "柳"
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
const ENDING := ["我不知道他們去了哪裡。", "但我們還能記得他們。", "別把還沒到來的日子，先用完了。", "明天，還要回家。"]
## (outline §7: said by the water only while he hasn't joined - once he has, he's at the fire, not there)
const CROC_ENDING := "坐吧，火旁邊暖和。"


## What's to be said at the camp now, as [speaker, line]s - each marked said (Profile.story) as it's
## taken. `returned`: just back from a night.
static func camp_words(returned: bool) -> Array:
	var out := []
	if not returned and (Profile.campaign.get("levels", {}) as Dictionary).is_empty() and not Profile.story_seen("wake"):
		out.append([WILLOW, WAKE])
		Profile.see_story("wake")
	if returned and not Profile.story_seen("home"):
		out.append([WILLOW, HOME])
		Profile.see_story("home")
	for ch in Profile.take_chapter_words():
		if not CHAPTER_END.has(int(ch)):
			continue
		out.append([WILLOW, str(CHAPTER_END[int(ch)])])
		if int(ch) == LAST_CHAPTER and not Profile.story_seen("ending"):
			for line in ENDING:
				out.append([WILLOW, line])
			if not Profile.characters_joined.has(Campaign.HIDDEN_CHARACTER):
				out.append([CROC, CROC_ENDING])
			Profile.see_story("ending")
	return out
