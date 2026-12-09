class_name RavenLines
extends RefCounted

## User request (12/9: "烏鴉的台詞可以豐富一些，現實中烏鴉很愛叫，我們就把它設計成很聒噪的角色，使用三種方式交換報紙都會
## 有各自說詞(可以三種各自有5~10種說詞，給出指令我請GPT幫忙)，平常單只是靠近也可以觸發他說話(內容可以天花亂墜，設計20種)"):
## everything the crow (Raven) says, kept here on its own so the user's GPT-written lines can be pasted over these -
## the brief for them is docs/RAVEN_LINES_PROMPT.md. These are our first drafts, in its voice: a bragging, gossiping,
## haggling collector of shiny things whose kind picked through the old ones' rubbish long ago.
##   CHATTER  over its head when the traveller comes near (Raven.CHAT_RANGE), one after another while they stay
##   HELLO    the trade window's opening (RavenTrade)
##   FISH, BONE, GOLD   its word once a trade's made, by what it was paid with
##   SNUB     over its head when the window's closed with nothing traded
## (The word 人類 isn't the crow's: the travellers meet that word only in chapter 7 - docs/MAIN_STORY_OUTLINE.md §4 -
## and the crow is about from 2-2; to it they're 大傢伙們. The lines over its head are short - a speech bubble's - and
## a line from one list isn't said again until the rest of that list has been.)

const CHATTER := [
	"嘎！嘎！看什麼看？沒見過這麼帥的鳥？",
	"我認得三百種亮晶晶的東西，你認得幾種？",
	"那條河？我叼著一條魚飛過去七次！",
	"上次那隻龍？哼，牠看到我就跑了。",
	"噓……我剛藏了一顆鈕扣，別告訴別人。",
	"大傢伙們丟掉的東西，比你釣過的魚還多！",
	"我會數到十二，十三以後就不算數了。",
	"嘎！你身上有魚味，好香——我才沒有想吃。",
	"這片林子的八卦，全都歸我管。",
	"營地那隻青蛙穿西裝？嘎，比我還愛漂亮。",
	"我的翅膀擦過月亮，你看，還有點亮。",
	"嘎嘎！今天天氣好，最適合討價還價。",
	"我奶奶的奶奶，在大傢伙的屋頂上築過巢。",
	"別靠太近，我的寶貝會害羞。",
	"會說話的烏鴉很稀有，聽一句要收錢的。嘎！",
	"有東西閃了一下？那一定是我的眼睛。",
	"我記得每一張臉，包括你上次那張苦瓜臉。",
	"老龜？牠講一個故事要講一整季。",
	"嘎——我才不怕黑，是黑怕我。",
	"魚骨頭泡在水裡會變成——算了，你又不付錢。",
]

const HELLO := [
	"嘎——這可是我從很遠的地方叼來的。拿點像樣的東西來換吧。",
	"嘎！識貨的來了。看看我今天帶了什麼好東西。",
	"別光看，這是寶貝。魚、骨頭、金幣，總得有一樣吧？",
	"嘎嘎，這份東西比老龜的殼還老。想要？拿東西來換。",
	"我的收藏不賣朋友……你不是朋友，所以可以賣。",
]

const FISH := [
	"嘎！這條夠肥！你的眼光還不算太差。",
	"魚鱗閃閃發亮，跟我的收藏很配。成交！",
	"新鮮的！先說好，這條不分你吃。",
	"這尾我收了，下次記得挑更大的。",
	"好魚換好紙，公平得連老龜都挑不出毛病。",
	"嘎嘎！今晚有大餐了，紀錄拿去，別囉嗦。",
	"我會跟大家說是我自己抓的。你不准說出去。",
]

const BONE := [
	"完整的骨頭！一根都沒少，你是怎麼辦到的？",
	"嘎——有祭壇的味道。這種好東西我最喜歡藏起來。",
	"一節一節排得整整齊齊，可以放進我的寶物堆了。",
	"骨頭不會壞，紀錄也不會。我們都是收藏家。",
	"嘿，這副骨架拿來嚇唬那隻狐狸剛剛好。",
	"完整的才算數，碎的我可不要。你懂規矩！",
	"嘎！我要把它掛在巢口，大家都會羨慕死。",
]

const GOLD := [
	"嘎嘎嘎！五百枚！叮叮噹噹的聲音真好聽！",
	"金幣！又圓又亮又沉，世上最好的東西！",
	"爽快！有錢的釣客我最喜歡了，下次再來。",
	"我數一下……一、二……算了，我相信你。嘎！",
	"這些金幣我要一枚一枚藏在不同的地方。",
	"付現金的客人有特別待遇：我多說一句謝謝。謝謝。",
	"嘎——青蛙那傢伙要是知道你這麼大方，會哭的。",
]

const SNUB := [
	"嘎！小氣鬼！",
	"不換？你會後悔的，嘎嘎！",
	"看看又不用錢……哼，下次要收錢。",
	"好啦好啦，我等你回心轉意。",
	"嘎——走吧走吧，我的寶貝不給小氣的人看。",
]


static func pool(kind: String) -> Array:
	match kind:
		"chatter":
			return CHATTER
		"hello":
			return HELLO
		"fish":
			return FISH
		"bone":
			return BONE
		"gold":
			return GOLD
		"snub":
			return SNUB
	return []
